extends Control
## A north-up chart of the battle with the camera's ground footprint.
signal tile_pressed(tile: Vector2i)

const GROUND={".":Color("a29576"),"p":Color("c9af82"),"f":Color("6b8067"),
 "h":Color("a48e80"),"#":Color("615b69"),"~":Color("3f6276"),
 "=":Color("c48768"),"+":Color("c3a354"),"o":Color("9d6858")}
const DARK=Color("293947")
const UNSCOUTED=Color("242937")
const ALLY=Color("c1e4df")
const ENEMY=Color("efad91")
const CHEST=Color("ffe2a6")
const RAID_EXIT=Color("f6a566")
const REPORT=Color("d7ad78")
const OBJECTIVE=Color("ffd278")
const INK_STROKE=Color("ffe6a4")
const STEPS={KEY_UP:Vector2i.UP,KEY_RIGHT:Vector2i.RIGHT,KEY_DOWN:Vector2i.DOWN,KEY_LEFT:Vector2i.LEFT}
const SITE_COLORS={"visit":Color("cbd2ab"),"crossing":Color("88d8d1"),
 "signal":Color("e8bb66"),"lit_signal":Color("fff1ad"),"holding":Color("f0aa68"),
 "ink_well":Color("d6beec"),"dry_well":Color("9f95a3"),"paper_door":Color("f5cf9b"),"ink_press":Color("96ded4")}

var navigation
var dimensions=Vector2i.ZERO
var terrain: ImageTexture
var allies: Array[Vector2i]=[]
var watch: Array[Vector2i]=[]
var enemies: Array[Vector2i]=[]
var chest_carriers: Dictionary={}
var raid_exits: Dictionary={}
var withdrawal: Dictionary={}
var reports: Dictionary={}
var objectives: Array[Vector2i]=[]
var sites: Dictionary={}
var ink_paths: Dictionary={}
var remembered_ink: Dictionary={}
var hover_tile=Vector2i(-1,-1)
var focus_tile=Vector2i.ZERO
var reserve_approaches: Array=[]
var view: Dictionary={}

func arrange(navigator):
 navigation=navigator
 name="FieldMapChart"
 custom_minimum_size=Vector2(190,132)
 mouse_filter=Control.MOUSE_FILTER_STOP
 focus_mode=Control.FOCUS_ALL
 texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
 resized.connect(queue_redraw)
 mouse_exited.connect(clear_hover)
 focus_entered.connect(start_navigation)
 focus_exited.connect(queue_redraw)

func start_navigation():
 if navigation==null or dimensions==Vector2i.ZERO:return
 var center=navigation.ground_at(navigation.camera.get_viewport().get_visible_rect().get_center())
 if center!=null:focus_tile=Vector2i(roundi(center.x),roundi(center.z)).clamp(Vector2i.ZERO,dimensions-Vector2i.ONE)
 queue_redraw()

func navigate(key: int,repeating=false) -> bool:
 if not has_focus() or not is_visible_in_tree() or dimensions==Vector2i.ZERO:return false
 if STEPS.has(key):
  focus_tile=(focus_tile+STEPS[key]).clamp(Vector2i.ZERO,dimensions-Vector2i.ONE)
  queue_redraw()
  return true
 if key in [KEY_ENTER,KEY_KP_ENTER]:
  if not repeating:tile_pressed.emit(focus_tile)
  return true
 if key==KEY_ESCAPE:
  if not repeating:release_focus()
  return true
 return false

func refresh(game):
 dimensions=game.board_size()
 var image=Image.create_empty(dimensions.x,dimensions.y,false,Image.FORMAT_RGB8)
 var limited=game.Fog.active(game)
 var seen=game.Fog.sight(game) if limited else {}
 var level: Dictionary=game.info()
 var folio=level.get("field_setting","")=="storybook"
 for y in dimensions.y:
  for x in dimensions.x:
   var tile=Vector2i(x,y)
   var in_sight=not limited or seen.has(tile)
   var symbol: String=game.terrain(tile) if in_sight else game.scouted_ground.get(tile,"")
   if symbol.is_empty():
    image.set_pixel(x,y,UNSCOUTED)
    continue
   var color: Color=GROUND.get(symbol,GROUND["."])
   if folio and symbol=="~":color=Color("514665")
   if folio and symbol=="=":color=Color("e3ac74")
   if not in_sight:color=color.lerp(DARK,.56)
   image.set_pixel(x,y,color)
 terrain=ImageTexture.create_from_image(image)
 objectives.assign(game.mission_tiles())
 objectives.append_array(game.Fog.relay_points(game))
 objectives.append_array(game.commander_tiles())
 allies.assign(game.living("player").map(game.pos))
 watch.assign(game.living(game.Watch.TEAM).map(game.pos))
 enemies.clear()
 chest_carriers.clear()
 raid_exits=game.Raids.visible_exits(game,seen)
 withdrawal.clear()
 if game.Withdrawal.pending(game):
  var exit=game.Withdrawal.exit_tile(game)
  if not limited or seen.has(exit):
   var order=game.Withdrawal.order(game)
   withdrawal={"exit":exit,"name":order.name,"turn":int(order.turn)}
   var commander=game.Withdrawal.commander(game)
   var position=game.pos(commander)
   if not limited or seen.has(position):withdrawal.commander=position
 var raids=game.trials.flags.treasure and game.trials.flags.chest_raids
 for unit in game.Fog.enemies(game,seen):
  var tile: Vector2i=game.pos(unit)
  enemies.append(tile)
  if raids:
   var chest=game.Raids.carried_chest(game,unit)
   if chest.is_empty():continue
   var exit=game.Raids.exit_point(chest)
   chest_carriers[tile]={"chest":chest.chest.name}
   if raid_exits.has(exit):chest_carriers[tile].exit=exit
 reports=game.Fog.unconfirmed_reports(game,seen)
 reserve_approaches=game.ReserveOrders.diverted_approaches(game).keys()
 tooltip_text="Circles show allies, diamonds show visible enemies and squares show scouted sites. Gold pennants mark objectives. Click to center, or press Shift+I to use the keyboard."
 if limited:tooltip_text+="\nDim terrain was scouted earlier. Blank terrain is unexplored."
 if not watch.is_empty():tooltip_text+=" Green circles show local companies."
 if game.Fog.reports_active(game):
  tooltip_text+=" Hollow amber diamonds show last sightings."
 if not reserve_approaches.is_empty():tooltip_text+=" Amber triangles mark approaching reserves."
 if not chest_carriers.is_empty():tooltip_text+=" Gold diamonds mark chest carriers."
 if not raid_exits.is_empty():tooltip_text+=" Orange outlines mark raid exits."
 if not withdrawal.is_empty():tooltip_text+=" An orange arch marks the commander's exit."
 sites.clear()
 ink_paths.clear()
 remembered_ink.clear()
 if limited and folio:
  var landmarks=game.Winch.ink_landmarks(game)
  for tile in landmarks:
   if game.scouted_ground.has(tile) and not seen.has(tile):remembered_ink[tile]=landmarks[tile]
 if not remembered_ink.is_empty():tooltip_text+="\nHollow squares mark ink tools outside current sight."
 for event in level.get("site_scenes",[]):
  var tile=Vector2i(event.position[0],event.position[1])
  if limited and not seen.has(tile):continue
  var signal_event=limited and event.get("signal_light",false)
  if signal_event and game.Fog.signal_lit(game,event):
   sites[tile]="lit_signal"
  elif game.unread_site_scene(event):
   if signal_event:sites[tile]="signal"
   elif folio and event.has("floodgate"):
    var dry=game.Winch.ink_spent_elsewhere(game,event)
    if not dry:
     sites[tile]="ink_well"
     if not ink_paths.has(tile):ink_paths[tile]=[]
     ink_paths[tile].append([tile]+game.Winch.water_span(event)+[game.Winch.far_bank(event)])
    elif not sites.has(tile):sites[tile]="dry_well"
   elif folio and game.Winch.paper_door(level,event):
    var wall: Vector2i=game.Winch.point(event.opens_tile)
    sites[tile]="paper_door"
    ink_paths[tile]=[[tile,wall,game.Winch.door_end(event)]]
   elif event.has("floodgate"):sites[tile]="crossing"
   elif not sites.has(tile):sites[tile]="visit"
 if folio:
  for event in level.get("site_scenes",[]):
   if event.get(game.Winch.TWO_SIDED_DOOR,false) and game.Winch.paper_door(level,event) and game.unread_site_scene(event):
    var approach=game.Winch.door_end(event)
    if not limited or seen.has(approach):
     sites[approach]="paper_door"
     ink_paths[approach]=[[approach,game.Winch.point(event.opens_tile),game.Winch.point(event.position)]]
   if not game.Winch.has_return_well(event) or not game.unread_site_scene(event):continue
   var bank=game.Winch.far_bank(event)
   if limited and not seen.has(bank):continue
   sites[bank]="dry_well" if game.Winch.ink_spent_elsewhere(game,event) else "ink_well"
   if sites[bank]=="dry_well":continue
   var span=game.Winch.water_span(event)
   span.reverse()
   ink_paths[bank]=[[bank]+span+[game.Winch.point(event.position)]]
  for press in game.Winch.press_sites(game):
   var bank=game.Winch.far_bank(press)
   if limited and not seen.has(bank):continue
   var drawn=game.Winch.deck_open(game.chapter,press,game.story_seen)
   if drawn or not sites.has(bank):sites[bank]="ink_press"
   if drawn:
    var span=game.Winch.water_span(press)
    span.reverse()
    if not ink_paths.has(bank):ink_paths[bank]=[]
    ink_paths[bank].append([bank]+span+[game.Winch.point(press.position)])
 if not ink_paths.is_empty():tooltip_text+="\nPoint at an ink tool to trace its path."
 if "ink_press" in sites.values() or "ink_press" in remembered_ink.values():tooltip_text+=" Teal marks an ink press."
 for site in game.Civilians.detained(game):
  var tile=game.Civilians.position(game,site)
  if not limited or seen.has(tile):sites[tile]="holding"
 queue_redraw()

func chart_rect() -> Rect2:
 if dimensions==Vector2i.ZERO:return Rect2()
 var available=size-Vector2(4,4)
 var bounds=Vector2(dimensions)
 var span=bounds*minf(available.x/bounds.x,available.y/bounds.y)
 return Rect2((size-span)*.5,span)

func chart_point(tile: Vector2,area: Rect2) -> Vector2:
 return area.position+(tile+Vector2(.5,.5))*area.size/Vector2(dimensions)

func _process(_delta):
 if not is_visible_in_tree() or navigation==null:return
 var current: Dictionary=navigation.capture_view()
 current["viewport"]=navigation.camera.get_viewport().get_visible_rect()
 if current==view:return
 view=current
 queue_redraw()

func _gui_input(event):
 if event is InputEventMouseMotion:
  var tile=tile_at(event.position)
  if tile!=hover_tile:
   hover_tile=tile
   queue_redraw()
  return
 if not event is InputEventMouseButton or event.button_index!=MOUSE_BUTTON_LEFT or not event.pressed:return
 var tile=tile_at(event.position)
 if tile.x<0:return
 release_focus()
 tile_pressed.emit(tile)
 accept_event()

func tile_at(point: Vector2) -> Vector2i:
 var area=chart_rect()
 if not area.has_point(point):return Vector2i(-1,-1)
 return Vector2i(((point-area.position)*Vector2(dimensions)/area.size).floor())

func _get_tooltip(point: Vector2) -> String:
 var tile=tile_at(point)
 if not withdrawal.is_empty():
  if tile==withdrawal.exit:return "%s · From enemy phase %d\nHold this square to block withdrawal."%[withdrawal.name,withdrawal.turn]
  if withdrawal.has("commander") and tile==withdrawal.commander:
   return "Withdraws through %s from enemy phase %d."%[withdrawal.name,withdrawal.turn]
 if chest_carriers.has(tile):
  var carrier=chest_carriers[tile]
  var label="Carrying the %s · Click to center"%carrier.chest
  return label+"\nDotted line marks the escape point." if carrier.has("exit") else label
 if raid_exits.has(tile):return "Raid exit · "+" / ".join(raid_exits[tile])
 if sites.get(tile)=="ink_press":return "Ink press · Click to inspect the landing"
 if remembered_ink.get(tile)=="ink_press":return "Ink press · Last surveyed position"
 return tooltip_text

func clear_hover():
 hover_tile=Vector2i(-1,-1)
 queue_redraw()

func _draw():
 if terrain==null:return
 var area=chart_rect()
 draw_rect(area.grow(1),Color("ac9365"),false,1)
 draw_texture_rect(terrain,area,false)
 draw_camera(area)
 for path in ink_paths.get(hover_tile,[]):
  for index in range(1,path.size()):
   var first=chart_point(Vector2(path[index-1]),area)
   var last=chart_point(Vector2(path[index]),area)
   draw_line(first,last,DARK,3.25,true)
   draw_line(first,last,INK_STROKE,1.5,true)
  var landing=chart_point(Vector2(path[-1]),area)
  draw_arc(landing,3.1,0,TAU,16,DARK,2.7,true)
  draw_arc(landing,3.1,0,TAU,16,INK_STROKE,1.25,true)
 var raid=chest_carriers.get(hover_tile,{})
 if raid.has("exit"):
  draw_destination(hover_tile,raid.exit,area,CHEST)
 if withdrawal.has("commander"):
  var inspected=focus_tile if has_focus() else hover_tile
  if inspected==withdrawal.commander or inspected==withdrawal.exit:
   draw_destination(withdrawal.commander,withdrawal.exit,area,RAID_EXIT)
 var radius=clampf(area.size.x/float(dimensions.x)*.53,2.8,3.6)
 for point in remembered_ink:
  var center=chart_point(Vector2(point),area)
  var square=Rect2(center-Vector2.ONE*radius,Vector2.ONE*radius*2)
  draw_rect(square,DARK,false,2.6)
  draw_rect(square,SITE_COLORS[remembered_ink[point]],false,1.15)
 for point in sites:
  var center=chart_point(Vector2(point),area)
  var extent=4.2 if point in allies or point in watch or point in enemies else radius
  var square=Rect2(center-Vector2.ONE*extent,Vector2.ONE*extent*2)
  draw_rect(square,DARK)
  draw_rect(square.grow(-.65),SITE_COLORS[sites[point]])
 for point in allies:
  var center=chart_point(Vector2(point),area)
  draw_circle(center,3.3,DARK)
  draw_circle(center,2.25,ALLY)
 for point in watch:
  var center=chart_point(Vector2(point),area)
  draw_circle(center,3.3,DARK)
  draw_circle(center,2.25,Color("90db9f"))
 for point in raid_exits:
  var center=chart_point(Vector2(point),area)
  var gate=Rect2(center-Vector2.ONE*3.6,Vector2.ONE*7.2)
  draw_rect(gate,DARK,false,2.4)
  draw_rect(gate,RAID_EXIT,false,1.15)
 if not withdrawal.is_empty():
  var center=chart_point(Vector2(withdrawal.exit),area)
  var arch=PackedVector2Array([center+Vector2(-4,4),center+Vector2(-4,-1),center+Vector2(0,-5),center+Vector2(4,-1),center+Vector2(4,4)])
  draw_polyline(arch,DARK,2.85,true)
  draw_polyline(arch,RAID_EXIT,1.35,true)
 for point in enemies:
  var center=chart_point(Vector2(point),area)
  for layer in [3.8,2.6]:
   var corners=PackedVector2Array()
   for direction in [Vector2.UP,Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT]:corners.append(center+direction*layer)
   draw_colored_polygon(corners,DARK if layer>3 else CHEST if chest_carriers.has(point) else ENEMY)
 for point in reports:
  var center=chart_point(Vector2(point),area)
  var outline=PackedVector2Array([center+Vector2.UP*3.5,center+Vector2.RIGHT*3.5,center+Vector2.DOWN*3.5,center+Vector2.LEFT*3.5,center+Vector2.UP*3.5])
  draw_polyline(outline,DARK,2.9,true)
  draw_polyline(outline,REPORT,1.15,true)
 for point in reserve_approaches:
  var center=chart_point(Vector2(point),area)
  var pennant=PackedVector2Array([center+Vector2(0,-4),center+Vector2(4,3),center+Vector2(-4,3),center+Vector2(0,-4)])
  draw_colored_polygon(pennant.slice(0,3),REPORT)
  draw_polyline(pennant,DARK,1.15,true)
 for point in objectives:
  var base=chart_point(Vector2(point),area)+Vector2(-1.8,1.7)
  var top=base+Vector2.UP*6
  draw_line(base,top,DARK,2.6)
  draw_line(base,top,OBJECTIVE,1.0)
  var banner=PackedVector2Array([top,top+Vector2(6,0),top+Vector2(4.2,2.2),top+Vector2(6,4.4),top+Vector2(0,4.4)])
  draw_colored_polygon(banner,OBJECTIVE)
  banner.append(top)
  draw_polyline(banner,DARK,.8,true)
 if has_focus():
  var span=(area.size/Vector2(dimensions)).max(Vector2(8,8))
  var focus=Rect2(chart_point(Vector2(focus_tile),area)-span*.5,span)
  draw_rect(focus,DARK,false,2.8)
  draw_rect(focus,INK_STROKE,false,1.3)

func draw_destination(start: Vector2i,finish: Vector2i,area: Rect2,color: Color):
 if start==finish:return
 var origin=chart_point(Vector2(start),area)
 var landing=chart_point(Vector2(finish),area)
 draw_dashed_line(origin,landing,DARK,3.0,4.0)
 draw_dashed_line(origin,landing,color,1.25,4.0)

func draw_camera(area: Rect2):
 var frame: Rect2=navigation.camera.get_viewport().get_visible_rect()
 var outline=PackedVector2Array()
 for corner in [frame.position,Vector2(frame.end.x,frame.position.y),frame.end,Vector2(frame.position.x,frame.end.y)]:
  var point=navigation.ground_at(corner)
  if point==null:return
  outline.append(chart_point(Vector2(point.x,point.z),area))
 var boundary=PackedVector2Array([area.position,Vector2(area.end.x,area.position.y),area.end,Vector2(area.position.x,area.end.y)])
 for visible_part in Geometry2D.intersect_polygons(outline,boundary):
  draw_colored_polygon(visible_part,Color(1,.95,.80,.09))
  visible_part.append(visible_part[0])
  draw_polyline(visible_part,Color("f8e6b4"),1,true)
