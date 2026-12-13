extends Control
# The forecast compares both units over the battlefield. Values come directly
# from Rules; the card does not resolve hits, predict RNG, or own confirmation.
# Fall warnings use the displayed strike order and take earlier hits as ordinary.
const Rules=preload("res://scripts/rules.gd")
const MatchupMarker=preload("res://scripts/weapon_matchup.gd")
const Icons=preload("res://scripts/weapon_icons.gd")
const HUD=preload("res://scripts/combat_hud.gd")
const InterfaceSkin=preload("res://scripts/interface_skin.gd")
const FALL_LABEL_WIDTH=144.0
const COMPACT_WIDTH=960.0
const ORDER_RESERVE=372.0
var records=[]
var strike_order: OrderStrip
var last_use_steps: Array[int]=[]
var target_anchor: Callable
var target_cue: Control
var exchange_anchors: Callable
var exchange_trace: ExchangeTrace
var cue_clock=0.0

class ExchangeTrace extends Control:
 var points=PackedVector2Array()
 var counter=false

 func show_between(anchors: PackedVector2Array,field: Rect2):
  visible=anchors.size()==2 and anchors[0].distance_to(anchors[1])>=32.0 and field.grow(-8).has_point(anchors[0]) and field.grow(-8).has_point(anchors[1])
  if not visible or points==anchors:return
  points=anchors;queue_redraw()

 func _draw():
  if points.size()!=2:return
  stroke(points[0],points[1],Color("ffd993"),false)
  if counter:stroke(points[1],points[0],Color("e88f8e"),true)

 func stroke(source: Vector2,target: Vector2,tint: Color,dashed: bool):
  var direction=source.direction_to(target)
  var start=source+direction*7.0
  var end=target-direction*8.0
  var bow=direction.orthogonal()*minf(12.0,source.distance_to(target)*.18)
  var ink=Color("48343c")
  var path=PackedVector2Array()
  for index in 9:
   var along=float(index)/8.0
   path.append(start.lerp(end,along)+bow*sin(PI*along))
  if dashed:
   for index in range(0,8,2):
    draw_line(path[index],path[index+1],ink,4.0,true)
    draw_line(path[index],path[index+1],tint,1.8,true)
  else:
   draw_polyline(path,ink,4.0,true)
   draw_polyline(path,tint,1.8,true)
  var head=path[7].direction_to(end)
  var shoulder=end-head*7.0
  var side=head.orthogonal()*3.4
  var point=PackedVector2Array([end,shoulder+side,shoulder-side])
  draw_colored_polygon(point,tint)
  point.append(end);draw_polyline(point,ink,1.0,true)

class TargetCue extends Control:
 func _draw():
  var edge=Color("e6ca8f")
  var frame=PackedVector2Array([Vector2(4,0),Vector2(32,0),Vector2(36,4),Vector2(36,28),Vector2(32,32),Vector2(22,32),Vector2(18,39),Vector2(14,32),Vector2(4,32),Vector2(0,28),Vector2(0,4)])
  draw_colored_polygon(frame,Color("243744"));frame.append(frame[0]);draw_polyline(frame,edge,1.5,true)
  for side in [-1,1]:
   var start=Vector2(18+side*8,24);var tip=Vector2(18-side*9,7)
   draw_line(start,tip,Color("fff3d6"),2.8,true)
   var guard=start.lerp(tip,.25);var cross=(tip-start).orthogonal().normalized()*4
   draw_line(guard-cross,guard+cross,edge,2,true)

func track_target(anchor: Callable):
 target_anchor=anchor;target_cue=TargetCue.new();target_cue.name="AttackTarget"
 target_cue.size=Vector2(36,40);target_cue.mouse_filter=Control.MOUSE_FILTER_IGNORE;add_child(target_cue)
 _process(0)

func track_exchange(anchors: Callable,counter: bool):
 exchange_anchors=anchors;exchange_trace=ExchangeTrace.new();exchange_trace.name="ExchangeTrace"
 exchange_trace.counter=counter;exchange_trace.mouse_filter=Control.MOUSE_FILTER_IGNORE
 add_child(exchange_trace);move_child(exchange_trace,0)
 _process(0)

func _process(dt):
 if not is_visible_in_tree():return
 var field=Rect2(Vector2(22,112),Vector2(size.x-365,size.y-222))
 if exchange_trace!=null:exchange_trace.show_between(exchange_anchors.call(),field)
 if target_cue==null or not target_anchor.is_valid():return
 cue_clock+=dt
 target_cue.position=target_anchor.call()-Vector2(18,46+sin(cue_clock*4)*1.5)
 var bounds=target_cue.get_rect()
 target_cue.visible=field.encloses(bounds)
 for record in records:
  if bounds.intersects(record.card.get_rect()) or bounds.intersects(record.portrait.get_rect()):target_cue.hide()


# This is a conditional plan, never a rolled outcome. A fallen combatant can
# end the exchange before the later steps; misses still occupy their step.
class OrderStrip extends Control:
 var order: Array[String]=[]
 var chips: Array[Label]=[]
 var arrows: Array[Label]=[]
 var caption: Label
 var condition: Label
 func text_node(text: String,color: Color) -> Label:
  var node=Label.new();node.text=text;node.add_theme_font_size_override("font_size",13)
  node.add_theme_color_override("font_color",color);node.mouse_filter=Control.MOUSE_FILTER_IGNORE
  node.vertical_alignment=VERTICAL_ALIGNMENT_CENTER;add_child(node);return node
 func configure(a: Dictionary,b: Dictionary,attack: Dictionary,counter: Dictionary):
  name="StrikeOrder";mouse_filter=Control.MOUSE_FILTER_IGNORE
  caption=text_node("ORDER",Color("685b43"))
  var planned=[]
  var first_draw=attack.get("first_draw",false)
  var quick=attack.get("quick_volley",false)
  if first_draw:planned.append(b)
  for i in attack.get("opening_hits",1):planned.append(a)
  if attack.has("support"):planned.append(attack.support)
  var counter_after_opening=not first_draw and attack.counter and not attack.get("break_on_hit",false)
  if counter_after_opening and not quick:planned.append(b)
  var followup_start=planned.size()
  for i in attack.get("followup_hits",1 if attack.double else 0):planned.append(a)
  if counter_after_opening and quick:planned.append(b)
  if attack.counter and not attack.get("break_on_hit",false) and counter.double:planned.append(b)
  var exertion=attack.has("cast_cost") or counter.has("cast_cost") or attack.get("support",{}).has("cast_cost")
  var contingency="If able" if exertion else "If both survive"
  var opener_breaks=attack.get("break_on_hit",false) and attack.counter and not first_draw
  condition=text_node("No counter" if opener_breaks and attack.has("encircle") else "If opener hits" if opener_breaks else contingency if planned.size()>1 else "No counter",Color("685b43"))
  for i in range(planned.size()):
   var unit=planned[i];order.append(unit.id)
   var chip=text_node("%d · %s"%[i+1,unit.name],Color("fff2d3"))
   if i==0 and first_draw:chip.tooltip_text="%s counters before the attack with First draw."%unit.name
   if quick and i==followup_start:chip.tooltip_text="Quick volley brings the follow-ups before the counter."
   if unit.has("range"):chip.tooltip_text="%s assists · %d damage · %d%% hit"%[unit.name,unit.damage,unit.hit]
   chip.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
   chip.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
   var style=StyleBoxFlat.new();style.bg_color=Color("773d46") if unit.team=="enemy" else Color("304f6a")
   style.set_corner_radius_all(3);style.content_margin_left=7;style.content_margin_right=7
   chip.add_theme_stylebox_override("normal",style);chips.append(chip)
   if i<planned.size()-1:
    var arrow=text_node("→",Color("685b43"));arrow.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;arrows.append(arrow)
  resized.connect(arrange);arrange()
 func fall_if_hits_land(a: Dictionary,b: Dictionary,attack: Dictionary,counter: Dictionary,critical_strike=-1) -> Dictionary:
  var hp={a.id:int(a.hp)-int(attack.get("art_cost",0)),b.id:int(b.hp)}
  var maximum_hp={a.id:int(a.get("max_hp",a.hp)),b.id:int(b.get("max_hp",b.hp))}
  var protected={a.id:counter.get("first_guard",false),b.id:attack.get("first_guard",false)}
  var wards={a.id:counter.get("last_ward",false),b.id:attack.get("last_ward",false)}
  var reserves={a.id:counter.get("target_reserve",0),b.id:attack.get("target_reserve",0)}
  var lead_struck=false
  for index in order.size():
   var actor=order[index]
   var target=a.id if actor==b.id else b.id
   var form=attack if actor==a.id else counter if actor==b.id else attack.support
   var cost=int(form.get("cast_cost",0))
   if hp.has(actor):
    if hp[actor]<=cost:continue
    hp[actor]-=cost
   elif not lead_struck:continue
   if actor==a.id:lead_struck=true
   if protected[target]:protected[target]=false;continue
   var previous_hp=hp[target]
   var damage=int(form.damage)*(Rules.CRITICAL_MULTIPLIER if index==critical_strike else 1)
   if wards[target] and hp[target]>1 and damage>=hp[target]:
    wards[target]=false;hp[target]=1
   else:hp[target]-=damage
   if hp.has(actor) and form.has("drain"):
    var lost=previous_hp-maxi(0,hp[target])
    hp[actor]=mini(maximum_hp[actor],hp[actor]+lost/2)
   if hp[target]<=0:
    if reserves[target]<=0:return {"target":target,"strike":index+1}
    hp[target]=reserves[target];reserves[target]=0
  return {}
 func critical_hit_falls(a: Dictionary,b: Dictionary,attack: Dictionary,counter: Dictionary) -> Dictionary:
  var falls={}
  for index in order.size():
   var actor=order[index]
   if actor not in [a.id,b.id]:continue
   var target=b.id if actor==a.id else a.id
   var form=attack if actor==a.id else counter
   if falls.has(target) or int(form.get("crit",0))<=0 or int(form.get("hit",0))<=0:continue
   var outcome=fall_if_hits_land(a,b,attack,counter,index)
   if outcome.get("strike")==index+1 and outcome.get("target")==target:falls[target]=index+1
  return falls
 func final_use_steps(rules,a: Dictionary,b: Dictionary,assist: Dictionary) -> Array[int]:
  var steps: Array[int]=[]
  if not rules.trials.flags.durability:return steps
  var fighters=[a,b]
  if not assist.is_empty():
   for ally in rules.units:
    if ally.id==assist.id:
     fighters.append(ally)
     break
  var uses={}
  for unit in fighters:
   var remaining: int=rules.Wear.remaining(rules,unit,rules.item_for(unit))
   if remaining>0:uses[unit.id]=remaining
  for index in order.size():
   var fighter=order[index]
   if not uses.has(fighter):continue
   uses[fighter]-=1
   if uses[fighter]==0:steps.append(index+1)
  return steps
 func mark_deciding_strike(number: int):
  var chip=chips[number-1]
  var style=chip.get_theme_stylebox("normal") as StyleBoxFlat
  style.border_color=Color("f1d38c")
  style.set_border_width_all(2)
  chip.add_theme_color_override("font_color",Color("ffe6ac"))
 func arrange():
  if caption==null:return
  var compact=size.x<COMPACT_WIDTH-ORDER_RESERVE
  caption.visible=not compact
  caption.position=Vector2(9,3);caption.size=Vector2(50,26)
  var condition_width=94.0 if compact else 108.0
  condition.position=Vector2(size.x-condition_width,3);condition.size=Vector2(condition_width-6,26)
  var left=8.0 if compact else 62.0
  var gap=16.0 if compact else 22.0
  var available=maxf(1,size.x-left-condition_width-10)
  var width=minf(145,(available-(chips.size()-1)*gap)/maxi(1,chips.size()))
  var extent=width*chips.size()+gap*(chips.size()-1)
  var start=left+(available-extent)*.5
  for i in range(chips.size()):
   chips[i].add_theme_font_size_override("font_size",12 if compact else 13)
   chips[i].position=Vector2(start+i*(width+gap),4);chips[i].size=Vector2(width,24)
   if i<arrows.size():arrows[i].position=Vector2(chips[i].get_rect().end.x,4);arrows[i].size=Vector2(gap,24)
  queue_redraw()
 func _draw():
  draw_rect(Rect2(Vector2.ZERO,size),Color(.94,.89,.78,.97))
  draw_line(Vector2.ZERO,Vector2(size.x,0),Color("bca36a"),1)

class Card extends Control:
 const ORNAMENT=preload("res://assets/ui/river-scroll.svg")
 var enemy=false
 var sheet=InterfaceSkin.sheet(false,0,0)
 func _draw():
  draw_style_box(sheet,Rect2(Vector2.ZERO,size))
  var band=PackedVector2Array([Vector2(16,5),Vector2(size.x-20,5),Vector2(size.x-5,20),
   Vector2(size.x-5,31),Vector2(size.x-12,38),Vector2(5,38),Vector2(5,16)])
  var uv=PackedVector2Array()
  for point in band:uv.append(point/114.0)
  texture_repeat=CanvasItem.TEXTURE_REPEAT_ENABLED
  draw_colored_polygon(band,Color("643542") if enemy else Color("263e50"))
  draw_colored_polygon(band,Color(1,.9,.7,.13),uv,ORNAMENT)
  draw_line(Vector2(14,size.y-56),Vector2(size.x-14,size.y-56),Color("baa779"),1)

static func counter_limit(rules,defender: Dictionary,attacker: Dictionary) -> Dictionary:
 if rules.Press.part(defender):return {"label":"Armor section","detail":"Armor sections cannot counter."}
 if defender.get("press_role","")==rules.Press.CORE and rules.Press.remaining(rules.units)==0:
  return {"label":"Armor broken","detail":"Breaking the last armor section stops the counter."}
 if defender.weapon=="staff":return {"label":"Staff only","detail":"The foe’s staff cannot counter a weapon."}
 if rules.Conditions.has(rules,defender,"asleep"):return {"label":"Asleep","detail":"The sleeping foe cannot counter."}
 if rules.Conditions.muted(rules,defender):return {"label":"Silenced","detail":"Silence prevents the foe from casting a counter."}
 if rules.Conditions.disarmed(rules,defender):return {"label":"Disarmed","detail":"The disarmed foe cannot counter."}
 var item=rules.item_for(defender)
 var cost=rules.casting_cost(item)
 if cost>0 and defender.hp<=cost:
  return {"label":"Too weak to cast","detail":"The foe needs %d HP to cast a counter."%(cost+1)}
 if not rules.Wear.usable(rules,defender):return {"label":"No uses left","detail":"The foe’s equipped weapon has no uses left."}
 var distance=rules.distance(attacker,defender)
 if distance<int(item.min_range):return {"label":"Too close","detail":"The foe’s weapon needs at least %d tiles of distance."%int(item.min_range)}
 if distance>int(item.max_range) and distance!=rules.long_sight_range(defender):
  return {"label":"Out of reach","detail":"The foe’s weapon cannot reach %d tiles."%distance}
 return {"label":"No counter","detail":"The foe cannot counter."}

func configure(parent: Control,rules,a: Dictionary,b: Dictionary,faces: Array,use_art=false,use_encircle=false):
 name="BattleForecast";mouse_filter=Control.MOUSE_FILTER_IGNORE
 parent.add_child(self);set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 var attack=rules.forecast(a,b,use_art,true,false,use_encircle);var counter=rules.counter_forecast(a,b,attack)
 for index in range(2):
  var unit=a if index==0 else b;var result=attack if index==0 else counter
  var available=index==0 or attack.counter
  var card=Card.new();card.enemy=unit.team=="enemy";card.mouse_filter=Control.MOUSE_FILTER_STOP;add_child(card)
  var heading=label(card,unit.name,26,Color("fff2d3"));heading.add_theme_font_override("font",InterfaceSkin.display())
  var art=rules.CombatArts.for_unit(rules,a) if index==0 and attack.art_cost>0 else {}
  var weapon=label(card,rules.Encircle.NAME if result.has("encircle") else art.get("name",rules.item_for(unit).name),16)
  var icon=TextureRect.new();icon.name="WeaponIcon";icon.texture=Icons.get_item_icon(rules.item_for(unit).id,unit.weapon);icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;icon.mouse_filter=Control.MOUSE_FILTER_IGNORE;card.add_child(icon)
  var matchup=MatchupMarker.new();matchup.advantage=result.triangle;matchup.visible=available and result.triangle!=0
  var matchup_kind="Elemental" if result.get("elemental_matchup",false) else "Weapon"
  matchup.tooltip_text=matchup_kind+(" advantage" if result.triangle>0 else " disadvantage")
  if result.get("triangle_reversed",false):matchup.tooltip_text+=" · Reversed weapon triangle"
  card.add_child(matchup)
  var portrait=TextureRect.new();portrait.texture=faces[index];portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;portrait.mouse_filter=Control.MOUSE_FILTER_IGNORE;add_child(portrait);move_child(portrait,0)
  if portrait.texture!=null and portrait.texture.get_meta("forecast_cutout",false):
   var material=ShaderMaterial.new();material.shader=preload("res://assets/shaders/dialogue-cutout.gdshader")
   portrait.material=material
  portrait.flip_h=index==1
  var starting_hp=unit.hp-int(result.art_cost)
  var hp=label(card,"%d / %d"%[starting_hp,unit.max_hp],29)
  var caption=label(card,"HP",13,Color("766546"))
  var cast_cost=int(result.get("cast_cost",0))
  var cast_note=null
  if cast_cost>0:
   cast_note=label(card,"−%d HP / cast"%cast_cost if available else "Needs %d HP"%[cast_cost+1] if unit.hp<=cast_cost else "",15,Color("8d4942"))
   cast_note.name="CastCost";cast_note.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
   var explanation="Each release costs %d HP. A caster needs at least %d HP when their turn to strike arrives."%[cast_cost,cast_cost+1]
   cast_note.tooltip_text=explanation;cast_note.mouse_filter=Control.MOUSE_FILTER_PASS
  var meter=HUD.HealthMeter.new();meter.maximum=unit.max_hp;meter.accent=Color("b96268") if card.enemy else Color("5f9d91");card.add_child(meter);meter.change_to(starting_hp,true)
  var note_text="No counter" if not available else "Effective!" if result.effective else rules.class_name_for(unit)
  var note_color=Color("8d4942") if result.effective else Color("766546")
  var opponent=b if index==0 else a
  if available and unit.team=="player" and unit.get("resolve_until",-1)>=rules.turn and rules.can_attack(unit,opponent):
   var ordinary=unit.duplicate();ordinary.erase("resolve_until")
   var added_damage=int(result.damage)-int(rules.forecast(ordinary,opponent,index==0 and use_art,true,false,index==0 and use_encircle).damage)
   if added_damage>0:
    note_text=("Effective · +%d" if result.effective else "Opening +%d")%added_damage
    if not result.effective:note_color=Color("375f4b")
    card.tooltip_text="The forecast includes %d extra damage from the sacrifice opening."%added_damage
  if available and result.get("first_guard",false):
   note_text="First hit guarded"
   card.tooltip_text="The paired defender blocks Encircle." if result.has("encircle") else "The paired defender blocks the first hit. A second hit can deal normal damage."
   if result.has("interpose"):
    card.tooltip_text="%s pays %d HP to block the first enemy hit."%[result.interpose.name,result.interpose.cost]
  elif index==1 and attack.get("break_on_hit",false) and available and not attack.get("first_draw",false):
   note_text="Broken on hit" if attack.has("encircle") else "If no Break" if attack.get("opening_hits",1)>1 else "If opener misses"
  elif index==0 and result.get("break_on_hit",false) and attack.counter:
   note_text="Break on hit"
  if index==1 and attack.get("first_draw",false):
   if note_text!="First hit guarded":note_text="First draw"
   var explanation="This Duelist counters before the attack. Break can stop a later counter."
   card.tooltip_text=explanation if card.tooltip_text.is_empty() else card.tooltip_text+"\n"+explanation
  if index==0 and attack.get("quick_volley",false):
   if note_text==rules.class_name_for(unit):note_text="Quick volley";note_color=Color("375f4b")
   var explanation="This Ranger shoots their follow-up arrows before the counter."
   card.tooltip_text=explanation if card.tooltip_text.is_empty() else card.tooltip_text+"\n"+explanation
  if available and result.get("stand_fast",false):
   if note_text==rules.class_name_for(unit):
    note_text="Stand fast";note_color=Color("375f4b")
   var explanation="Stand fast gives this Knight a second counter if both fighters survive."
   card.tooltip_text=explanation if card.tooltip_text.is_empty() else card.tooltip_text+"\n"+explanation
  if attack.get("measured_guard","")==unit.id:
   if note_text in [rules.class_name_for(unit),"No counter"]:
    note_text="Measured guard";note_color=Color("375f4b")
   var explanation="Both fighters lose their follow-up strikes. Opening consecutive strikes still apply."
   card.tooltip_text=explanation if card.tooltip_text.is_empty() else card.tooltip_text+"\n"+explanation
  if available and result.has("vengeance"):
   if note_text==rules.class_name_for(unit):
    note_text="Vengeance +%d"%result.vengeance;note_color=Color("8d4942")
   var explanation="Vengeance adds %d attack at the HP shown here. The bonus holds through the exchange."%result.vengeance
   card.tooltip_text=explanation if card.tooltip_text.is_empty() else card.tooltip_text+"\n"+explanation
  if available and result.has("seam_damage") and (not result.get("first_guard",false) or result.get("hit_count",1)>1):
   if note_text==rules.class_name_for(unit):
    note_text="Find the seam · %d%% for %d damage"%[result.seam_chance,result.seam_damage];note_color=Color("375f4b")
   var explanation="Find the seam changes %d damage to %d on %d%% of landed hits."%[result.damage,result.seam_damage,result.seam_chance]
   card.tooltip_text=explanation if card.tooltip_text.is_empty() else card.tooltip_text+"\n"+explanation
  if available and result.has("charge_speed"):
   if note_text==rules.class_name_for(unit):
    note_text="Cavalry charge";note_color=Color("375f4b")
   var explanation="Cavalry charge adds %d speed for deciding both fighters’ follow-ups."%result.charge_speed
   card.tooltip_text=explanation if card.tooltip_text.is_empty() else card.tooltip_text+"\n"+explanation
  var incoming=counter if index==0 else attack
  if incoming.get("far_guard",false) and (index==1 or attack.counter):
   if note_text in ["No counter",rules.class_name_for(unit)]:
    note_text="Far guard";note_color=Color("375f4b")
   var explanation="Far guard halves the incoming bow or magic damage while this Bastion holds position."
   card.tooltip_text=explanation if card.tooltip_text.is_empty() else card.tooltip_text+"\n"+explanation
  if incoming.get("last_ward",false) and (index==1 or attack.counter):
   var explanation="Last ward keeps this Warden at 1 HP after one lethal weapon hit if they had at least 2 HP. Later hits can take them down."
   if note_text in ["No counter",rules.class_name_for(unit)]:
    note_text="Last ward ready";note_color=Color("375f4b")
   card.tooltip_text=explanation if card.tooltip_text.is_empty() else card.tooltip_text+"\n"+explanation
  var elevation=int(result.get("elevation",0))
  var incline=""
  if available and elevation!=0:
   incline="Downhill · +%d hit · +%d damage"%[rules.RIDGE_HIT,rules.RIDGE_DAMAGE] if elevation>0 else "Uphill · −%d hit"%rules.RIDGE_HIT
   if note_text==rules.class_name_for(unit):
    note_text="Downhill" if elevation>0 else "Uphill"
    note_color=Color("375f4b") if elevation>0 else Color("8d4942")
   card.tooltip_text=incline if card.tooltip_text.is_empty() else card.tooltip_text+"\n"+incline
  if available and result.has("edge_spell"):
   if note_text==rules.class_name_for(unit):note_text="Magic edge · tests RES";note_color=Color("375f4b")
   var explanation="At two tiles the edge tests resistance, loses 2 might and 12 hit, and ignores the weapon triangle."
   card.tooltip_text=explanation if card.tooltip_text.is_empty() else card.tooltip_text+"\n"+explanation
  if available and result.has("backfire"):
   note_text="Backfire %d%% · −%d HP"%[result.backfire,result.backfire_hp]
   note_color=Color("8d4942")
   var explanation="Each hit can turn back on the wielder and cost %d HP. The opponent takes no damage on a backfire."%result.backfire_hp
   card.tooltip_text=explanation if card.tooltip_text.is_empty() else card.tooltip_text+"\n"+explanation
  var command_hint=""
  if available and result.has("command_hit"):
   command_hint="Command range adds %d Hit before caps."%result.command_hit
   if note_text==rules.class_name_for(unit):
    note_text="Orders · +%d HIT"%result.command_hit;note_color=Color("375f4b")
  var rhythm_hint=""
  if available and result.has("rhythm_hit"):
   rhythm_hint="Battle rhythm changes Hit by %+d before caps."%result.rhythm_hit
   if note_text==rules.class_name_for(unit):
    note_text="Rhythm · %+d HIT"%result.rhythm_hit
    note_color=Color("375f4b") if result.rhythm_hit>0 else Color("8d4942")
  if not available:
   var limitation=counter_limit(rules,unit,opponent)
   if note_text=="No counter":note_text=limitation.label
   card.tooltip_text=limitation.detail if card.tooltip_text.is_empty() else limitation.detail+"\n"+card.tooltip_text
  var note=label(card,note_text,14,note_color)
  var stats=[]
  var values=["0 → %d"%int(result.damage) if result.get("first_guard",false) and result.get("hit_count",2 if result.double else 1)>1 else "0" if result.get("first_guard",false) else str(result.damage),str(result.hit)+"%",str(result.crit)+"%"] if available else ["—","—","—"]
  for i in range(3):
   var title=label(card,["DAMAGE","HIT","CRIT"][i],12,Color("766546"));title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
   var value=label(card,values[i],23);value.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
   if i<2 and not incline.is_empty():value.tooltip_text=incline
   if i==1 and available:
    var chance=rules.weapon_hit_probability(int(result.hit))*100.0
    var accuracy="Hit per strike · %d%% (one roll)"%int(result.hit) if rules.trials.flags.single_roll_hits else "Hit per strike · %.2f%% (two rolls)"%chance
    value.tooltip_text=accuracy if incline.is_empty() else accuracy+"\n"+incline
    if not command_hint.is_empty():value.tooltip_text+="\n"+command_hint
    if not rhythm_hint.is_empty():value.tooltip_text+="\n"+rhythm_hint
    value.mouse_filter=Control.MOUSE_FILTER_PASS
   stats.append({"title":title,"value":value})
  var repeat=PanelContainer.new();repeat.name="FollowUp";repeat.mouse_filter=Control.MOUSE_FILTER_IGNORE
  var strikes=result.get("hit_count",2 if result.double else 1)
  repeat.visible=available and strikes>1
  var repeat_style=StyleBoxFlat.new();repeat_style.bg_color=Color("427b59");repeat_style.border_color=Color("a3c58a")
  repeat_style.set_border_width_all(1);repeat_style.set_corner_radius_all(3)
  repeat_style.content_margin_left=3;repeat_style.content_margin_right=3;repeat_style.content_margin_top=1;repeat_style.content_margin_bottom=1
  repeat.add_theme_stylebox_override("panel",repeat_style);card.add_child(repeat)
  var multiplier=label(repeat,"×%d"%strikes,14,Color("f5f3d8"));multiplier.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
  stats[0].repeat=repeat;stats[0].multiplier=multiplier
  records.append({"unit":unit.id,"card":card,"name":heading,"weapon":weapon,"icon":icon,"matchup":matchup,"portrait":portrait,"hp":hp,"caption":caption,"cast_note":cast_note,"meter":meter,"note":note,"fall":null,"stats":stats})
 strike_order=OrderStrip.new();add_child(strike_order)
 strike_order.configure(a,b,attack,counter);strike_order.visible=rules.can_attack(a,b)
 if strike_order.visible:
  last_use_steps=strike_order.final_use_steps(rules,a,b,attack.get("support",{}))
  var fallen=strike_order.fall_if_hits_land(a,b,attack,counter)
  var critical=strike_order.critical_hit_falls(a,b,attack,counter)
  if not fallen.is_empty():strike_order.mark_deciding_strike(fallen.strike)
  for record in records:
   var lead=record.unit==a.id
   var fighter=a if lead else b
   var strike=attack if lead else counter
   var fatal_backfire=(lead or attack.counter) and strike.get("backfire_hp",0)>=fighter.hp-int(strike.art_cost) and not rules.Skills.last_ward_ready(rules,fighter) and rules.commander_reserve(fighter)==0
   var ordinary=record.unit==fallen.get("target")
   if ordinary or fatal_backfire or critical.has(record.unit):
    var critical_only=not ordinary and not fatal_backfire
    var suffix=" on backfire"
    if not fatal_backfire:
     suffix=" if #%d crits"%critical[record.unit] if critical_only else " on %d if all hit"%fallen.strike
    var consequence="Falls"
    match rules.forecast_fall(fighter):
     &"defeat":consequence="Defeat"
     &"downed":consequence="Downed"
     &"permanent":consequence="Lost"
    var notice=consequence+suffix
    record.fall=label(record.card,notice,14,Color("8b3a40"))
    record.fall.name="CriticalFallForecast" if critical_only else "FallForecast"
    if critical_only:record.fall.tooltip_text="Earlier strikes land as ordinary hits. Critical strike %d would cause this outcome."%critical[record.unit]
    record.fall.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
 resized.connect(arrange);arrange()

func label(parent: Control,text: String,font_size: int,color=Color("303c48")) -> Label:
 var node=Label.new();node.text=text;node.add_theme_font_size_override("font_size",font_size);node.add_theme_color_override("font_color",color)
 node.autowrap_mode=TextServer.AUTOWRAP_OFF;node.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS;node.tooltip_text=text;node.mouse_filter=Control.MOUSE_FILTER_IGNORE;parent.add_child(node);return node

func map_opening(terrain_bottom: float) -> Rect2:
 var first=records[0];var second=records[1]
 var minimum=Vector2(first.portrait.position.x+first.portrait.size.x+8,terrain_bottom+8)
 var maximum=Vector2(second.portrait.position.x-8,first.card.position.y-8)
 return Rect2(minimum,(maximum-minimum).max(Vector2.ZERO))

func arrange():
 if strike_order!=null:
  strike_order.position=Vector2(22,size.y-104);strike_order.size=Vector2(size.x-ORDER_RESERVE,32)
 var width=(size.x-386)*.5
 var compact=size.x<COMPACT_WIDTH
 var inset=10.0 if compact else 14.0
 var height=234.0 if compact else 214.0
 var content_width=width-inset*2
 var number_size=19 if compact else 23
 for i in range(records.size()):
  var r=records[i];var card=r.card
  card.position=Vector2(22+i*(width+14),size.y-110-height);card.size=Vector2(width,height)
  r.name.add_theme_font_size_override("font_size",22 if compact else 26)
  r.name.position=Vector2(inset,3);r.name.size=Vector2(content_width,34)
  r.icon.position=Vector2(inset,49 if compact else 43);r.icon.size=Vector2(24,24)
  r.weapon.add_theme_font_size_override("font_size",14 if compact else 16)
  r.weapon.max_lines_visible=2 if compact else 1
  r.weapon.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART if compact else TextServer.AUTOWRAP_OFF
  r.weapon.text_overrun_behavior=TextServer.OVERRUN_NO_TRIMMING if compact else TextServer.OVERRUN_TRIM_ELLIPSIS
  r.weapon.vertical_alignment=VERTICAL_ALIGNMENT_CENTER if compact else VERTICAL_ALIGNMENT_TOP
  r.weapon.position=Vector2(inset+30,41 if compact else 43)
  r.weapon.size=Vector2(content_width-(56 if r.matchup.visible else 30),40 if compact else 24)
  r.matchup.position=Vector2(width-inset-20,51 if compact else 45);r.matchup.size=Vector2(20,20);r.matchup.queue_redraw()
  var face_width=minf(220,width*.68);var face_height=minf(260,card.position.y-112)
  r.portrait.size=Vector2(face_width,face_height)
  r.portrait.position=card.position+Vector2(0 if i==0 else width-face_width,-face_height)
  r.caption.position=Vector2(inset,88 if compact else 84);r.caption.size=Vector2(28,22)
  r.hp.add_theme_font_size_override("font_size",22 if compact else 29)
  r.hp.position=Vector2(inset+34,85 if compact else 74);r.hp.size=Vector2(content_width-34,38)
  r.meter.position=Vector2(inset,127 if compact else 117);r.meter.size=Vector2(content_width,8 if compact else 10)
  if r.cast_note!=null and not r.cast_note.text.is_empty():
   var price_width=98.0
   r.cast_note.position=Vector2(width-inset-price_width,121 if compact else 111);r.cast_note.size=Vector2(price_width,20)
   r.meter.size.x-=price_width+5
   r.cast_note.add_theme_font_size_override("font_size",13 if compact else 15)
  r.note.position=Vector2(inset,136 if compact else 132);r.note.size=Vector2(content_width,20 if compact else 25)
  if r.fall!=null:
   r.fall.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT if compact else HORIZONTAL_ALIGNMENT_RIGHT
   if compact:
    r.fall.position=Vector2(inset,157);r.fall.size=Vector2(content_width,20)
   else:
    r.note.size.x-=FALL_LABEL_WIDTH+8
    r.fall.position=Vector2(width-inset-FALL_LABEL_WIDTH,132);r.fall.size=Vector2(FALL_LABEL_WIDTH,25)
  for j in range(3):
   var stat=r.stats[j];var column=content_width/3
   stat.title.add_theme_font_size_override("font_size",11 if compact else 12)
   stat.value.add_theme_font_size_override("font_size",number_size)
   stat.title.position=Vector2(inset+j*column,height-50);stat.title.size=Vector2(column,18)
   stat.value.position=Vector2(inset+j*column,height-32);stat.value.size=Vector2(column,28)
   if j==0:arrange_follow_up(stat,column,compact,number_size)
  card.queue_redraw()

func arrange_follow_up(stat: Dictionary,column: float,compact: bool,number_size: int):
 var badge_width=24 if compact else 28
 var gap=3 if compact else 4
 stat.multiplier.add_theme_font_size_override("font_size",12 if compact else 14)
 if stat.repeat.visible:
  var font=stat.value.get_theme_font("font")
  var number_width=font.get_string_size(stat.value.text,HORIZONTAL_ALIGNMENT_LEFT,-1,number_size).x
  var available=maxf(1,column-badge_width-gap)
  if compact and number_width>available:
   number_size=maxi(12,floori(number_size*available/number_width))
   stat.value.add_theme_font_size_override("font_size",number_size)
   number_width=font.get_string_size(stat.value.text,HORIZONTAL_ALIGNMENT_LEFT,-1,number_size).x
  var group_width=number_width+badge_width+gap
  stat.value.position.x+=maxf(0,(column-group_width)*.5);stat.value.size.x=number_width
  stat.repeat.position=stat.value.position+Vector2(number_width+gap,3)
 else:
  stat.repeat.position=stat.value.position+Vector2(0,3)
 stat.repeat.size=Vector2(badge_width,22)
