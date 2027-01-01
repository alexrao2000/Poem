extends Control
# A preparation-only map uses copied chapter data and a private slot draft.
# Numbered buttons swap occupied or empty starting tiles; only Apply commits it.

signal changed
signal contact_button_added(button: Button)
const Icons=preload("res://scripts/terrain_icons.gd")
const Rules=preload("res://scripts/rules.gd")
const GROUND={
 ".":Color("b2b18b"),"p":Color("b9b188"),"f":Color("768762"),"h":Color("ac9a76"),
 "o":Color("93826f"),"+":Color("bbbf9b"),"#":Color("706d66"),"~":Color("527a84"),"=":Color("527a84")
}
const DIRECTIONS=[Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]
const PATH_EDGE=Color("a38a5c")
const PATH_FILL=Color("dfbf83")
const DECK_DARK=Color("524435")
const DECK_FILL=Color("c39c63")
const INK_WATER=Color("665876")
const INK_STROKE=Color("dfad7f")
const PATROL_EDGE=Color("4e2b21")
const PATROL_GOLD=Color("ffda89")
var chapter={}
var draft=[]
var defaults=[]
var start_tiles=[]
var forward_deployment=false
var forward_approach_token=""
var units={}
var map_sprites: RefCounted
var preview_rules
var preview_order=[]
var fog_active=false
var opening_sight: Dictionary
var diverted_reserves: Dictionary
var contacts: Array
var enemy_markers=[]
var foes: Array[Button]=[]
var inspected_id=""
var inspected_objective=Vector2i(-1,-1)
var objective_labels={}
var danger={}
var patrol_stops={}
var show_all_reach=false
var all_danger={}
var opening_moves={}
var opening_sites={}
var site_effects={}
var hazard_tiles: Array[Vector2i]=[]
var hazard_text=""
var show_hazard=true
var tactics=preload("res://scripts/tactics.gd").new()
var slots: Array[Button]=[]
var selected=-1
var focus_starts=false
var map_area=Rect2i()
var map_rect=Rect2()
var cell_size=0.0
var terrain_rows: Array[String]=[]
var folio=false

func configure(game,catalog: RefCounted):
 name="FormationBoard";chapter=game.info().duplicate(true);map_sprites=catalog
 folio=chapter.get("field_setting")=="storybook"
 draft=game.deployment_slots();defaults=game.deployment_slots(false)
 forward_deployment=game.forward_deployment
 forward_approach_token=game.forward_approach_token
 preview_rules=game.get_script().new(game.content)
 if preview_rules.restore_save(game.save_data("camp"))!="camp":
  push_error("Formation preview could not restore the preparation state");return
 for unit in game.deployment_units():units[unit.id]=unit.duplicate(true)
 mouse_filter=Control.MOUSE_FILTER_STOP;size_flags_horizontal=Control.SIZE_EXPAND_FILL;size_flags_vertical=Control.SIZE_EXPAND_FILL
 custom_minimum_size=Vector2(360,300)
 for index in range(draft.size()):
  var button=Button.new();button.name="StartingSlot"+str(index+1);button.z_index=1;button.toggle_mode=true;button.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
  for state in ["normal","hover","pressed","focus"]:
   var style=StyleBoxFlat.new();style.bg_color=Color("284b61");style.bg_color.a=.84 if state=="normal" else .96
   style.border_color=Color("f0ce7c") if state in ["pressed","focus"] else Color("a7d0dc");style.set_border_width_all(2);style.set_corner_radius_all(3)
   button.add_theme_stylebox_override(state,style)
  var sprite=TextureRect.new();sprite.name="AllySprite";sprite.mouse_filter=Control.MOUSE_FILTER_IGNORE;sprite.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;sprite.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
  button.add_child(sprite);sprite.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);sprite.offset_left=5;sprite.offset_right=-2;sprite.offset_top=2;sprite.offset_bottom=-2
  var number=Label.new();number.name="SlotNumber";number.text=str(index+1);number.mouse_filter=Control.MOUSE_FILTER_IGNORE;number.position=Vector2(2,0);number.add_theme_color_override("font_color",Color("fff0c4"));number.add_theme_color_override("font_outline_color",Color("233643"));number.add_theme_constant_override("outline_size",3);button.add_child(number)
  var warning=Label.new();warning.name="ThreatBadge";warning.text="!";warning.mouse_filter=Control.MOUSE_FILTER_IGNORE;warning.add_theme_font_size_override("font_size",16);warning.add_theme_color_override("font_color",Color("fff0c4"));warning.add_theme_color_override("font_outline_color",Color("8c263b"));warning.add_theme_constant_override("outline_size",4);button.add_child(warning)
  button.pressed.connect(func():choose(index));add_child(button);slots.append(button)
 resized.connect(arrange);refresh();arrange()

func choose(index: int):
 if index<0 or index>=draft.size():return
 inspected_id="";danger.clear()
 if selected<0:selected=index
 elif selected==index:selected=-1
 else:
  var previous=draft[selected];draft[selected]=draft[index];draft[index]=previous;selected=-1
 refresh();changed.emit()

func restore_defaults():
 draft=defaults.duplicate();inspected_id="";danger.clear()
 set_forward_deployment(false)

func set_forward_deployment(enabled: bool,token=""):
 if enabled and preview_rules.forward_approach(preview_rules.info(),preview_rules.story_seen,token).is_empty():return
 forward_deployment=enabled;forward_approach_token=token if enabled else ""
 selected=-1;refresh();changed.emit()

func inspected_unit() -> Dictionary:
 for unit in contacts:
  if unit.id==inspected_id:return unit
 return {}

func inspect_enemy(id: String):
 inspected_id=id;selected=-1
 var enemy=inspected_unit()
 if enemy.is_empty():inspected_id=""
 elif focus_starts and not map_area.has_point(preview_rules.pos(enemy)):focus_starts=false
 refresh();changed.emit()

func set_all_reach(enabled: bool):
 show_all_reach=enabled;all_danger.clear();refresh();changed.emit()

func set_focus_starts(enabled: bool):
 focus_starts=enabled
 arrange()

func inspect_objective(tile: Vector2i):
 inspected_objective=tile
 queue_redraw()

func deployment_area(dimensions: Vector2i) -> Rect2i:
 if not focus_starts:return Rect2i(Vector2i.ZERO,dimensions)
 var first=dimensions-Vector2i.ONE
 var last=Vector2i.ZERO
 for point in start_tiles:
  var tile=Vector2i(point[0],point[1]);first=first.min(tile);last=last.max(tile)
 var extent=(last-first+Vector2i(9,9)).max(Vector2i(12,9)).min(dimensions)
 var origin=(first+last-extent+Vector2i.ONE)/2
 return Rect2i(origin.clamp(Vector2i.ZERO,dimensions-extent),extent)

func refresh_contacts():
 fog_active=preview_rules.Fog.active(preview_rules)
 opening_sight=preview_rules.Fog.sight(preview_rules)
 diverted_reserves=preview_rules.ReserveOrders.diverted_approaches(preview_rules)
 var previous_ids=contacts.map(func(unit):return unit.id)
 contacts=preview_rules.living("enemy")
 if fog_active:contacts=contacts.filter(func(unit):return opening_sight.has(preview_rules.pos(unit)))
 enemy_markers=contacts.map(func(unit):return {"position":[unit.x,unit.y],"name":unit.name,"job":unit.job})
 if inspected_unit().is_empty():inspected_id=""
 if previous_ids==contacts.map(func(unit):return unit.id):return
 for button in foes:
  remove_child(button)
  button.queue_free()
 foes.clear()
 for unit in contacts:
  var id=unit.id;var button=Button.new();button.name="PlanEnemy_"+id;button.toggle_mode=true;button.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
  for state in ["normal","hover","pressed","focus"]:
   var style=StyleBoxFlat.new();style.bg_color=Color(0,0,0,0);style.border_color=Color("f5d386") if state in ["pressed","focus"] else Color("ca8580");style.set_border_width_all(0 if state=="normal" else 2);style.set_corner_radius_all(3);button.add_theme_stylebox_override(state,style)
  button.pressed.connect(func():inspect_enemy(id));add_child(button);foes.append(button)
  contact_button_added.emit(button)

func refresh():
 var positions_changed=draft!=preview_order or preview_rules.forward_deployment!=forward_deployment or preview_rules.forward_approach_token!=forward_approach_token
 if positions_changed:
  if not preview_rules.set_formation_order(draft):return
  preview_rules.forward_deployment=forward_deployment
  preview_rules.forward_approach_token=forward_approach_token
  start_tiles=preview_rules.deployment_tiles()
  preview_rules.start_battle();preview_order=draft.duplicate()
  if terrain_rows.is_empty():cache_terrain()
  refresh_contacts()
  hazard_tiles.clear()
  hazard_text=""
  if preview_rules.Flood.active(preview_rules):
   hazard_tiles=preview_rules.Flood.known_points(preview_rules)
   hazard_text=preview_rules.Flood.forecast(preview_rules)+" · Up to %d HP"%chapter.flood.damage
  objective_labels.clear()
  if preview_rules.Evac.active(preview_rules):
   for gate in chapter.exits:objective_labels[Rules.Winch.point(gate.position)]=gate.name
  elif preview_rules.Courier.pending(preview_rules):
   objective_labels[preview_rules.Courier.position(preview_rules)]="Packet pickup"
   objective_labels[preview_rules.Courier.destination(preview_rules)]="Receiving station"
 for index in range(foes.size()):
  var unit=contacts[index]
  foes[index].tooltip_text=unit.name+" · "+preview_rules.class_name_for(unit);foes[index].set_pressed_no_signal(unit.id==inspected_id)
 if not show_all_reach:all_danger.clear()
 elif positions_changed or all_danger.is_empty():
  all_danger.clear()
  for enemy in contacts:all_danger.merge(tactics.threatened_tiles(preview_rules,enemy))
 var inspected=inspected_unit()
 danger=tactics.threatened_tiles(preview_rules,inspected) if not inspected.is_empty() else {}
 patrol_stops=tactics.scouted_patrol_stops(preview_rules,inspected,opening_sight) if not inspected.is_empty() else {}
 refresh_opening_moves()
 for index in range(slots.size()):
  var unit=units.get(draft[index],{})
  slots[index].set_pressed_no_signal(index==selected)
  var tile=start_tiles[index];var threatened=danger.has(Vector2i(tile[0],tile[1])) or all_danger.has(Vector2i(tile[0],tile[1]))
  slots[index].get_node("ThreatBadge").visible=threatened
  slots[index].tooltip_text="Slot %d · %s"%[index+1,unit.get("name","Empty")]+("\nInside possible enemy attack reach" if threatened else "")
  if objective_labels.has(Rules.Winch.point(tile)):
   slots[index].tooltip_text+="\n"+objective_labels[Rules.Winch.point(tile)]
  slots[index].get_node("AllySprite").texture=map_sprites.preview_sprite(unit) if not unit.is_empty() else null
 arrange()

# Use the private deployment, including the blockers and sight of this exact draft.
func refresh_opening_moves():
 opening_moves.clear()
 opening_sites.clear()
 site_effects.clear()
 if selected<0 or draft[selected].is_empty():return
 var actor=preview_rules.at(Rules.Winch.point(start_tiles[selected]))
 if actor==null or not preview_rules.can_act(actor):return
 var occupied=preview_rules.occupied_tiles()
 var costs=preview_rules.reachable(actor,occupied)
 for tile in costs:
  if tile==preview_rules.pos(actor) or not occupied.has(tile):opening_moves[tile]=costs[tile]
 if preview_rules.Courier.pending(preview_rules):
  var pickup=preview_rules.Courier.position(preview_rules)
  if opening_moves.has(pickup):opening_sites[pickup]="Collect "+chapter.dispatch.name
 for site in preview_rules.available_site_scenes():
  var tile=Rules.Winch.point(site.position)
  if not opening_moves.has(tile):continue
  var label=site.get("name","").strip_edges()
  if label.is_empty() and site.has(preview_rules.Anchors.FIELD):label=site.engine_anchor.name.capitalize()
  if label.is_empty() and site.get("signal_light",false) and fog_active:label="Signal lamp"
  if label.is_empty():continue
  if not opening_sites.has(tile):opening_sites[tile]=label
  if site.has(preview_rules.Anchors.FIELD):
   site_effects[tile]="Release for −%d commander attack"%preview_rules.Anchors.MIGHT
  elif site.has("stop_reserve"):
   for wave in preview_rules.enemy_waves:
    if wave.unit.name==site.stop_reserve:
     site_effects[tile]=preview_rules.ReserveOrders.interception_text(preview_rules,wave)
     break

func _get_tooltip(point: Vector2) -> String:
 if cell_size<=0 or not map_rect.has_point(point):return ""
 var tile=map_area.position+Vector2i((point-map_rect.position)/cell_size)
 var text=objective_labels.get(tile,"")
 if opening_moves.has(tile):
  text="Movement cost %d"%opening_moves[tile]
  if opening_sites.has(tile):text=opening_sites[tile]+" · "+text
 if site_effects.has(tile):text+="\n"+site_effects[tile]
 if diverted_reserves.has(tile):
  if not text.is_empty():text+="\n"
  var wave=diverted_reserves[tile]
  text+=wave.unit.name+" · "+preview_rules.ReserveOrders.arrival_forecast(preview_rules,wave.unit.name,wave)
 if show_hazard and tile in hazard_tiles:
  if not text.is_empty():text+="\n"
  text+=hazard_text
 return text

func set_hazard_visible(enabled: bool):
 show_hazard=enabled
 queue_redraw();changed.emit()

func arrange():
 if chapter.is_empty():return
 map_area=deployment_area(Vector2i(chapter.map[0].length(),chapter.map.size()))
 var dimensions=Vector2(map_area.size)
 var compact=size.x<420.0
 var inset=4.0 if compact else 12.0
 cell_size=minf((size.x-2*inset)/dimensions.x,(size.y-2*inset)/dimensions.y)
 var gutter=minf(.5 if compact else 1.0,maxf(0.0,(cell_size-10.0)*.5))
 map_rect=Rect2((size-dimensions*cell_size)*.5,dimensions*cell_size)
 for index in range(slots.size()):
  var point=start_tiles[index]
  var button=slots[index]
  button.position=map_position(Vector2i(point[0],point[1]))+Vector2.ONE*gutter
  button.size=Vector2.ONE*(cell_size-2*gutter)
  var number=button.get_node("SlotNumber")
  var small=button.size.x<24
  number.position.x=1 if small else 2
  number.add_theme_constant_override("outline_size",clampi(roundi(button.size.x*.16),1,3))
  fit_marker(number,button.size-Vector2(number.position.x,.5),clampi(floori(button.size.x*.62),3,12))
  var warning=button.get_node("ThreatBadge")
  warning.add_theme_constant_override("outline_size",clampi(roundi(button.size.x*.18),1,4))
  fit_marker(warning,button.size-Vector2(2,.5),clampi(floori(button.size.x*.61),3,16) if small else 16)
  warning.position=Vector2(maxf(0,button.size.x-warning.size.x-2),maxf(0,button.size.y-warning.size.y) if small else 0.0)
 for index in range(foes.size()):
  var point=enemy_markers[index].position
  var tile=Vector2i(point[0],point[1])
  foes[index].visible=map_area.has_point(tile)
  foes[index].position=map_position(tile)+Vector2.ONE*gutter
  foes[index].size=Vector2.ONE*(cell_size-2*gutter)
 queue_redraw()

func map_position(tile: Vector2i) -> Vector2:
 return map_rect.position+Vector2(tile-map_area.position)*cell_size

func fit_marker(label: Label,bounds: Vector2,font_size: int):
 var font=label.get_theme_font("font")
 while font_size>3 and (font.get_height(font_size)>bounds.y or font.get_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x>bounds.x):
  font_size-=1
 label.add_theme_font_size_override("font_size",font_size)
 label.reset_size()

func cache_terrain():
 var dimensions: Vector2i=preview_rules.board_size()
 for y in dimensions.y:
  var row=""
  for x in dimensions.x:row+=preview_rules.terrain(Vector2i(x,y))
  terrain_rows.append(row)

func terrain_at(tile: Vector2i) -> String:
 if tile.y<0 or tile.y>=terrain_rows.size() or tile.x<0 or tile.x>=terrain_rows[tile.y].length():return "#"
 return terrain_rows[tile.y][tile.x]

func bridge_axis(tile: Vector2i) -> Vector2i:
 var horizontal=bridge_connection(terrain_at(tile+Vector2i.LEFT))+bridge_connection(terrain_at(tile+Vector2i.RIGHT))
 var vertical=bridge_connection(terrain_at(tile+Vector2i.UP))+bridge_connection(terrain_at(tile+Vector2i.DOWN))
 return Vector2i.DOWN if vertical>horizontal else Vector2i.RIGHT

func bridge_connection(symbol: String) -> int:
 if symbol=="=":return 3
 if symbol in ["~","#"]:return 0
 return 1

func draw_route(tile: Vector2i,center: Vector2,symbol: String):
 if symbol=="=":
  var axis=Vector2(bridge_axis(tile))
  var cross=axis.orthogonal()
  var end=axis*cell_size*.5
  draw_line(center-end,center+end,DECK_DARK,cell_size*.66)
  draw_line(center-end,center+end,INK_STROKE if folio else DECK_FILL,cell_size*.48)
  for offset in [-.28,0.0,.28]:
   var joint=center+axis*cell_size*offset
   draw_line(joint-cross*cell_size*.24,joint+cross*cell_size*.24,DECK_DARK,maxf(.55,cell_size*.043),true)
  return
 var width=maxf(1.0,cell_size*.32)
 draw_circle(center,width*.5,PATH_EDGE)
 draw_circle(center,width*.35,PATH_FILL)
 for direction in DIRECTIONS:
  var neighbor=tile+direction
  var terrain=terrain_at(neighbor)
  if terrain!="p" and (terrain!="=" or bridge_axis(neighbor).abs()!=direction.abs()):continue
  var edge=center+Vector2(direction)*cell_size*.5
  draw_line(center,edge,PATH_EDGE,width)
  draw_line(center,edge,PATH_FILL,width*.7)

func draw_ground(tile: Vector2i,rect: Rect2):
 var symbol=terrain_at(tile)
 var color: Color=GROUND.get(symbol,GROUND["."])
 if folio and symbol in ["~","="]:color=INK_WATER
 draw_rect(rect,color)
 if symbol in ["p","="]:draw_route(tile,rect.get_center(),symbol)
 elif symbol=="~":
  # Leave continuous channels clear between small chart marks.
  if (tile.x+tile.y*2)%3==0:
   var span=Vector2(cell_size*.25,0)
   draw_line(rect.get_center()-span,rect.get_center()+span,color.lightened(.23),maxf(.6,cell_size*.06),true)
 elif symbol!=".":
  draw_texture_rect(Icons.get_icon(symbol),rect.grow(-cell_size*.12),false,Color(1,1,1,.77))

func _draw():
 if terrain_rows.is_empty() or cell_size<=0:return
 draw_rect(map_rect.grow(4),Color("69573e"))
 draw_rect(map_rect.grow(3),Color("c2a172"))
 draw_rect(map_rect.grow(1.5),Color("3c3a35"))
 for y in range(map_area.position.y,map_area.end.y):
  for x in range(map_area.position.x,map_area.end.x):
   var tile=Vector2i(x,y)
   var rect=Rect2(map_position(tile),Vector2.ONE*cell_size)
   draw_ground(tile,rect)
   if fog_active and not opening_sight.has(tile):
    draw_rect(rect,Color("301d3ab8" if folio else "142739b8"))
   draw_rect(rect,Color(1,1,.9,.085),false,1)
 for tile in opening_moves:
  if not map_area.has_point(tile):continue
  var rect=Rect2(map_position(tile),Vector2.ONE*cell_size).grow(-1)
  draw_rect(rect,Color("247eb578"))
  draw_rect(rect,Color("a7e1ffba"),false,1)
 for point in all_danger:
  if map_area.has_point(point) and not danger.has(point):draw_rect(Rect2(map_position(point),Vector2.ONE*cell_size).grow(-1),Color(.65,.12,.19,.18))
 for point in danger:
  if map_area.has_point(point):draw_rect(Rect2(map_position(point),Vector2.ONE*cell_size).grow(-1),Color(.65,.12,.19,.34))
 if show_hazard:
  for tile in hazard_tiles:
   if map_area.has_point(tile):draw_hazard(tile)
 for tile in opening_sites:
  if not map_area.has_point(tile):continue
  var center=map_position(tile)+Vector2.ONE*cell_size*.5
  var size_value=Vector2.ONE*cell_size*.46
  var badge=Rect2(center-size_value*.5,size_value)
  draw_rect(badge,Color("143e52"))
  draw_rect(badge,Color("e4fff4"),false,1.5)
 for tile in diverted_reserves:
  if not map_area.has_point(tile):continue
  var center=map_position(tile)+Vector2.ONE*cell_size*.5
  var radius=cell_size*.36
  var pennant=PackedVector2Array([center+Vector2.UP*radius,center+Vector2(radius,radius*.75),center+Vector2(-radius,radius*.75)])
  draw_colored_polygon(pennant,PATROL_GOLD)
  pennant.append(pennant[0])
  draw_polyline(pennant,PATROL_EDGE,1.4,true)
 for tile in patrol_stops:
  if map_area.has_point(tile):draw_patrol_stop(tile,patrol_stops[tile])
 for enemy in enemy_markers:
  var tile=Vector2i(enemy.position[0],enemy.position[1])
  if not map_area.has_point(tile):continue
  var point=map_position(tile)+Vector2.ONE*cell_size*.5
  draw_circle(point,cell_size*.15,Color("8c3c3e"));draw_arc(point,cell_size*.15,0,TAU,16,Color("f2c9a4"),1,true)
 var objective_color=Color("63cca9") if preview_rules.Evac.active(preview_rules) else Color("f0d180")
 var objectives=preview_rules.mission_tiles()
 for tile in objective_labels:
  if tile not in objectives:objectives.append(tile)
 for objective in objectives:
  if not map_area.has_point(objective):continue
  var center=map_position(objective)+Vector2.ONE*cell_size*.5
  var radius=cell_size*.30
  draw_colored_polygon(PackedVector2Array([center+Vector2(0,-radius),center+Vector2(radius,0),center+Vector2(0,radius),center+Vector2(-radius,0)]),objective_color)
  if objective==inspected_objective:
   draw_arc(center,cell_size*.66,0,TAU,24,Color("1b3438"),4,true)
   draw_arc(center,cell_size*.66,0,TAU,24,Color("fff2bf"),2,true)

func draw_hazard(tile: Vector2i):
 var center=map_position(tile)+Vector2.ONE*cell_size*.5
 var color=Color("ffcb86") if preview_rules.Flood.is_steam(chapter) else Color("ffd29e") if folio else Color("d5fff6")
 var outline=Color("5d3459") if folio else Color("28445c")
 var path=PackedVector2Array()
 for index in range(5):
  path.append(center+Vector2(-.36+index*.18,.18 if index%2==0 else .05)*cell_size)
 draw_polyline(path,outline,3.5,true)
 draw_polyline(path,color,1.5,true)

func draw_patrol_stop(tile: Vector2i,next: bool):
 var center=map_position(tile)+Vector2.ONE*cell_size*.71
 var radius=maxf(2.3,cell_size*.20)
 var outline=PackedVector2Array([center+Vector2.UP*radius,center+Vector2.RIGHT*radius,center+Vector2.DOWN*radius,center+Vector2.LEFT*radius])
 if next:draw_colored_polygon(outline,PATROL_GOLD)
 outline.append(outline[0])
 draw_polyline(outline,PATROL_EDGE,2.4,true)
 draw_polyline(outline,PATROL_GOLD,1.15,true)
