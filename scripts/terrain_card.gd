extends PanelContainer
# A compact map readout uses the same terrain profile as movement and combat.
const Icons=preload("res://scripts/terrain_icons.gd")
const InterfaceSkin=preload("res://scripts/interface_skin.gd")
const Valley=preload("res://scripts/world_map_battle.gd")
const STANDARD_STATUS={"local":"Standard held by local defenders","player":"Standard held by your company","enemy":"Standard occupied by enemy","unheld":"Standard unheld"}
const DEFENSE_STATUS={"player":"Defense position held by your company","enemy":"Defense position captured","unheld":"Defense position unguarded"}
var heading: Label
var icon: TextureRect
var values: Label
var detail: Label
var place: Label
var standard: Label
var dialogue: Label
var survey: Label
var scouting: Label
var returning_fog: Label
var route_cost: Label
var command: Label
var attack_warning: Label
var staff_warning: Label
var recovery: Label
var last_sighting: Label
var staff_reach: Dictionary={}
var attack_reach: Dictionary={}
var show_survey=false
var places: Dictionary={}
var crossing_names: Dictionary={}
var tile=Vector2i(-1,-1)
var signal_preview: Array
var reserve_preview: Array

func configure(parent: Control):
 name="TerrainCard";mouse_filter=Control.MOUSE_FILTER_IGNORE;parent.add_child(self)
 position=Vector2(22,118);custom_minimum_size=Vector2(238,80)
 add_theme_stylebox_override("panel",InterfaceSkin.sheet(false,15,10))
 var column=VBoxContainer.new();column.mouse_filter=Control.MOUSE_FILTER_IGNORE;column.add_theme_constant_override("separation",2);add_child(column)
 var identity=HBoxContainer.new();identity.mouse_filter=Control.MOUSE_FILTER_IGNORE;identity.add_theme_constant_override("separation",8);column.add_child(identity)
 icon=TextureRect.new();icon.name="TerrainIcon";icon.custom_minimum_size=Vector2(32,32);icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 icon.mouse_filter=Control.MOUSE_FILTER_IGNORE;identity.add_child(icon)
 heading=Label.new();heading.add_theme_font_override("font",InterfaceSkin.display());heading.add_theme_font_size_override("font_size",22)
 heading.add_theme_color_override("font_color",Color("63543a"));heading.size_flags_vertical=Control.SIZE_SHRINK_CENTER;identity.add_child(heading)
 heading.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 survey=Label.new();survey.name="TerrainSurveyMark";survey.hide()
 survey.add_theme_font_size_override("font_size",13);survey.add_theme_color_override("font_color",Color("63543a"))
 survey.size_flags_vertical=Control.SIZE_SHRINK_CENTER;identity.add_child(survey)
 values=Label.new();values.add_theme_font_size_override("font_size",14);column.add_child(values)
 detail=Label.new();detail.add_theme_font_size_override("font_size",13);detail.add_theme_color_override("font_color",Color("777163"));column.add_child(detail)
 place=Label.new();place.name="TerrainLocation";place.hide()
 place.add_theme_font_override("font",InterfaceSkin.display());place.add_theme_font_size_override("font_size",17)
 place.add_theme_color_override("font_color",Color("63543a"));place.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
 column.add_child(place)
 standard=Label.new();standard.name="TerrainStandard";standard.hide()
 standard.add_theme_font_size_override("font_size",13);standard.add_theme_color_override("font_color",Color("63543a"))
 column.add_child(standard)
 dialogue=Label.new();dialogue.name="TerrainDialogue";dialogue.hide()
 dialogue.add_theme_font_size_override("font_size",13);dialogue.add_theme_color_override("font_color",Color("35655b"))
 column.add_child(dialogue)
 scouting=Label.new();scouting.name="TerrainScoutingPreview";scouting.hide()
 scouting.add_theme_font_size_override("font_size",13);scouting.add_theme_color_override("font_color",Color("335f81"))
 column.add_child(scouting)
 returning_fog=Label.new();returning_fog.name="TerrainReturningFog";returning_fog.hide()
 returning_fog.add_theme_font_size_override("font_size",13);returning_fog.add_theme_color_override("font_color",Color("623f77"))
 column.add_child(returning_fog)
 route_cost=Label.new();route_cost.name="TerrainRouteCost";route_cost.hide()
 route_cost.add_theme_font_size_override("font_size",13);route_cost.add_theme_color_override("font_color",Color("335f81"))
 column.add_child(route_cost)
 command=Label.new();command.name="TerrainCommandPreview";command.hide()
 command.add_theme_font_size_override("font_size",13);command.add_theme_color_override("font_color",Color("35655b"))
 column.add_child(command)
 attack_warning=Label.new();attack_warning.name="TerrainAttackWarning";attack_warning.hide()
 attack_warning.add_theme_font_size_override("font_size",13);attack_warning.add_theme_color_override("font_color",Color("7d3947"))
 column.add_child(attack_warning)
 staff_warning=Label.new();staff_warning.name="TerrainStaffWarning";staff_warning.hide()
 staff_warning.add_theme_font_size_override("font_size",13);staff_warning.add_theme_color_override("font_color",Color("315775"))
 column.add_child(staff_warning)
 recovery=Label.new();recovery.name="TerrainRecoveryPreview";recovery.hide()
 recovery.add_theme_font_size_override("font_size",14);recovery.add_theme_color_override("font_color",Color("31584e"))
 recovery.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;column.add_child(recovery)
 # Hidden labels have no container layout until they are shown.
 recovery.size.x=custom_minimum_size.x-get_theme_stylebox("panel").get_minimum_size().x
 last_sighting=Label.new();last_sighting.name="TerrainLastSighting";last_sighting.hide()
 last_sighting.add_theme_font_size_override("font_size",14);last_sighting.add_theme_color_override("font_color",Color("76522f"))
 last_sighting.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;column.add_child(last_sighting)
 last_sighting.size.x=recovery.size.x
 for label in [heading,values,detail,place,standard,dialogue,survey,scouting,returning_fog,route_cost,command,attack_warning,staff_warning,recovery,last_sighting]:label.mouse_filter=Control.MOUSE_FILTER_IGNORE

func set_route_preview(cost: int,allowance: int,retreating=false):
 var message="" if cost<=0 else "%s · %d/%d movement"%["Canto" if retreating else "Route",cost,allowance]
 var changed=route_cost.text!=message
 route_cost.text=message
 route_cost.visible=cost>0
 if changed:reset_size()

func set_command_preview(message: String):
 var changed=command.text!=message
 command.text=message
 command.visible=not message.is_empty()
 if changed:reset_size()

func set_staff_reach(ranges: Dictionary):
 staff_reach=ranges
 update_staff_warning()

func set_attack_reach(ranges: Dictionary):
 attack_reach=ranges
 update_attack_warning()

func update_attack_warning():
 var count=int(attack_reach.get(tile,0))
 var message="" if count==0 else "Attack reach · %d %s"%[count,"foe" if count==1 else "foes"]
 var changed=attack_warning.text!=message
 attack_warning.text=message
 attack_warning.visible=count>0
 if changed:reset_size()

func update_staff_warning():
 var forms=staff_reach.get(tile,[])
 var message="" if forms.is_empty() else "Staff reach · "+", ".join(forms)
 var changed=staff_warning.text!=message
 staff_warning.text=message
 staff_warning.visible=not message.is_empty()
 if changed:reset_size()

func set_recovery_preview(game,point: Vector2i,healer,known: bool):
 var lines=PackedStringArray()
 if known and healer!=null and healer.get("team","")=="player" and healer.get("weapon","")=="staff" and game.can_act(healer):
  var patients=game.occupants(point)
  var carrier=game.at(point)
  var passenger=game.DeathDoor.passenger(game,carrier) if carrier!=null and carrier.team=="player" else null
  if passenger!=null:patients.append(passenger)
  for patient in patients:
   if not game.can_heal(healer,patient):continue
   var healed=game.healing_amount(healer,patient)
   if game.DeathDoor.downed(patient):lines.append("Revive %s · %d HP"%[patient.name,healed])
   else:lines.append("%s · %d → %d HP"%[patient.name,patient.hp,patient.hp+healed])
 var message="\n".join(lines)
 var changed=recovery.text!=message
 recovery.text=message
 recovery.visible=not message.is_empty()
 if changed:reset_size()

func set_last_sighting(report: Array):
 var message=""
 if report.size()==5:message="%s\n%s"%[report[3],report[4]]
 var changed=last_sighting.text!=message
 last_sighting.text=message
 last_sighting.visible=not message.is_empty()
 if changed:reset_size()

func set_scouting_preview(lit: int,shadow=0,uncertain=false,landings=0):
 var opening="If reached" if uncertain else "After moving"
 var gained="%s · %d new %s in sight"%[opening,lit,"tile" if lit==1 else "tiles"] if lit>0 else ""
 var obscured=""
 if shadow>0:
  obscured="Fog returns · %d %s"%[shadow,"tile" if shadow==1 else "tiles"]
  if lit==0:obscured=opening+"\n"+obscured
  if landings==1:obscured+="\nScout the ink-road landing again"
  elif landings>1:obscured+="\nScout %d ink-road landings again"%landings
 var changed=scouting.text!=gained or returning_fog.text!=obscured
 scouting.text=gained;scouting.visible=lit>0
 returning_fog.text=obscured;returning_fog.visible=shadow>0
 if changed:reset_size()

static func standard_text(game,point: Vector2i,defense=false) -> String:
 var claim=game.standard_claim(point)
 if game.primary_requires_leader(point) and claim!="enemy":
  return "Held by "+game.leader_name() if game.ally_holds_standard(point) else game.leader_name()+" must claim this standard"
 if claim=="local":return "Held by "+str(game.local_companies().get(point,""))
 return (DEFENSE_STATUS if defense else STANDARD_STATUS)[claim]

func inspect(game,point: Vector2i,selected=null):
 tile=point
 update_attack_warning()
 update_staff_warning()
 set_scouting_preview(0)
 set_command_preview("")
 set_route_preview(0,0)
 signal_preview.clear()
 reserve_preview.clear()
 var bounds=game.board_size();visible=point.x>=0 and point.y>=0 and point.x<bounds.x and point.y<bounds.y
 if not visible:
  set_recovery_preview(game,point,null,false)
  set_last_sighting([])
  return
 var limited=game.Fog.active(game)
 var seen=game.Fog.sight(game) if limited else {}
 var known=not limited or seen.has(point)
 set_recovery_preview(game,point,selected,known)
 var charted=game.scouted_ground.has(point)
 var symbol: String=game.terrain(point) if known else game.scouted_ground.get(point,game.info().map[point.y][point.x])
 var terrain: Dictionary=game.terrain_profile(point) if known else game.TERRAIN_PROFILES.get(symbol,game.TERRAIN_PROFILES["."])
 var folio=game.info().get("field_setting","")=="storybook"
 icon.texture=Icons.get_icon("#" if terrain.name=="Wagon blockade" else symbol)
 if known and point==game.field_briar:icon.texture=Icons.get_icon("f")
 heading.text=terrain.name.to_upper()
 if folio and symbol=="~":heading.text="INK POOL"
 if folio and symbol=="=" and terrain.cover==0:heading.text="INK ROAD"
 survey.visible=show_survey
 if show_survey:survey.text=Valley.survey_mark(point)
 var move_cost=game.travel_cost(selected if selected!=null else {},symbol,point if known else Vector2i(-1,-1))
 var protection=game.defensive_terrain(selected,point) if known and selected!=null else terrain
 values.text="Move %d   Cover %d   Avoid +%d"%[move_cost,protection.cover,protection.avoid] if move_cost>0 else "Cannot enter"
 detail.text="Air route" if selected!=null and selected.get("airborne",false) and move_cost>0 else "Restores %d HP each turn"%protection.heal if protection.heal>0 else "Slows movement" if move_cost>1 else "Passable ground" if terrain.move>0 else "Find a route around"
 if known and protection.heal>0 and game.trials.flags.scaled_terrain_recovery:
  detail.text="Restores %d%% max HP each turn"%game.TERRAIN_RECOVERY_PERCENT
  if selected!=null and selected.team=="player":
   var healed=game.terrain_recovery(selected,point)
   if healed>0:detail.text+="\n%d → %d HP"%[selected.hp,selected.hp+healed]
 if game.terrain(point)=="." and move_cost==2 and game.Rain.active(game) and (selected==null or not selected.get("airborne",false)):detail.text="Rain-softened ground · +1 move"
 if known and symbol in game.Snow.DRIFT_GROUND and (selected==null or not selected.get("airborne",false)) and game.Snow.drifts(game,point):
  detail.text="Snowdrift · +1 move"
 if known and symbol!="#" and game.Crosswinds.forecast_area(game).has_point(point):
  if detail.text=="Air route":detail.text=""
  var wind="Crosswinds · +1 air move" if game.Crosswinds.active(game) else "Crosswinds on turn %d"%game.info().crosswinds.first
  detail.text=wind if detail.text.is_empty() else detail.text+"\n"+wind
 if known and point==game.field_briar:detail.text+="\nWithers at the next player phase"
 if game.high_ground(point) and (selected==null or not selected.get("airborne",false)):
  detail.text+="\nHigh ground · +%d hit and +%d damage downhill"%[game.RIDGE_HIT,game.RIDGE_DAMAGE]
  if limited:detail.text+="\nScouts one tile farther"
 if not known:detail.text="Unscouted · advance or raise a lantern"
 if not known and selected!=null and game.Fog.can_probe(game,selected):detail.text="Unscouted · movement can be interrupted"
 if symbol=="#" and game.Fog.walls_block_sight(game):
  if folio:heading.text="PAPER WALL"
  detail.text="Blocks ground sight" if known else "Unscouted · blocks ground sight"
 if not known and charted:
  values.text="Last surveyed terrain"
  detail.text="Charted · outside current sight"
  var landmark=game.Winch.ink_landmarks(game).get(point,"") if folio else ""
  if landmark=="ink_well":detail.text+="\nInk well · Scout to check the crossing"
  if landmark=="paper_door":detail.text+="\nDoor brush · Scout to check the passage"
  if landmark=="ink_press":detail.text+="\nInk press · Scout to check the crossing"
  if selected!=null and game.Fog.can_probe(game,selected):detail.text+="\nMovement can be interrupted"
 if limited and point in game.staff_lights:detail.text+="\nStaff light · Until next player phase"
 if known and point==game.field_decoy:detail.text+="\nDecoy · Draws one pursuer’s attack"
 if known and move_cost>0 and selected!=null and selected.team=="player" and point!=game.pos(selected):
  var guard=game.visible_guard_lines(selected).get(point,"")
  if not guard.is_empty():detail.text+="\n%s · Movement ends here"%guard
 var ink_tide=game.Flood.is_ink(game.info())
 if (known or not ink_tide) and (selected==null or not selected.get("airborne",false)) and game.Flood.active(game) and point in game.Flood.points(game.info().flood):
  var region="Steam vent" if game.Flood.is_steam(game.info()) else "Ink-stained ground" if ink_tide else "Floodplain"
  detail.text="%s · up to %d HP"%[region,game.info().flood.damage]+"\n"+game.Flood.forecast(game)
 var ink_seal=game.InkSeals.site_at(game,point) if known else {}
 if not ink_seal.is_empty():
  detail.text+="\nInk seal · Binds a grounded fighter left here after enemy phase" if game.InkSeals.armed(game,ink_seal) else "\nInk seal spent"
 var report=game.Fog.unconfirmed_reports(game,seen).get(point,[]) if not known else []
 if not report.is_empty():detail.text+="\nEnemy last seen · Turn %d"%int(report[2])
 set_last_sighting(report)
 if limited:
  for site in game.Fog.relay_sites(game.info()):
   if point==Vector2i(site.position[0],site.position[1]):
    var state="Lit" if game.Fog.signal_lit(game,site) else "Extinguished" if game.Fog.signal_snuffed(game,site) else "Unlit"
    detail.text+="\nRelay signal · "+state
 var had_place=place.visible
 var had_standard=standard.visible
 var had_dialogue=dialogue.visible
 var reserves=game.Surrender.reports(game).filter(func(wave):return game.pos(wave.unit)==point)
 var labels: Array=places.get(point,[]).duplicate()
 if symbol=="=":
  for title in crossing_names.get(point,[]):
   if title not in labels:labels.append(title)
 if known:
  for site in game.info().get("site_scenes",[]):
   if site.has(game.Treasure.BURIED_CACHE):continue
   var name=site.get("name","").strip_edges()
   if name.is_empty() or name in labels or game.Winch.point(site.position)!=point:continue
   if game.Winch.site_discovered(game,site):labels.append(name)
 place.text=" · ".join(labels)
 if game.Evac.active(game):
  for gate in game.info().exits:
   if point==Vector2i(gate.position[0],gate.position[1]):place.text="Exit · "+gate.name
 var withdrawal={}
 if known and game.Withdrawal.pending(game) and point==game.Withdrawal.exit_tile(game):
  withdrawal=game.Withdrawal.order(game)
  place.text="%s · Exit"%withdrawal.name
 if known:
  for site in game.Civilians.active(game):
   var goal=game.Civilians.destination(game,site)
   if point!=goal and point!=game.Civilians.position(game,site):continue
   if point==goal and place.text.is_empty():place.text="Civilian shelter"
   var guard=game.Civilians.shelter_guard(game,site,seen if limited else null)
   if guard!=null:detail.text+="\nShelter occupied by "+guard.name
   elif point==goal:detail.text+="\nShelter for "+site.escort.name
  for site in game.Civilians.detained(game):
   if point!=game.Civilians.position(game,site):continue
   place.text=site.escort.holding.name.capitalize()
   detail.text+="\n%s is held here"%site.escort.name
  for meeting in game.Parley.visible_rendezvous(game,game.Parley.ally_talks(game)):
   if point!=meeting.tile:continue
   detail.text+="\n%s · %s and %s meet here"%[meeting.name,meeting.people[0],meeting.people[1]]
 place.visible=not place.text.is_empty()
 var defense=game.is_defense_tile(point)
 var occupant=game.at(point) if known and game.commander_is_objective() else null
 var commander=occupant!=null and occupant.team=="enemy" and occupant.get("boss",false)
 standard.visible=defense or point in game.capture_tiles() or commander
 if commander:standard.text=occupant.name+" · Commander"
 elif standard.visible and not known:standard.text="Position unscouted" if defense else "Standard · Unscouted"
 elif standard.visible:
  standard.text=standard_text(game,point,defense)
 var events=game.site_events_at(point) if known else []
 var can_refill=events.any(func(scene):return scene.get("refill_tonics",false))
 var has_dialogue=events.any(func(scene):return not scene.lines.is_empty())
 var can_recruit=events.any(func(scene):return not game.site_recruit(scene).is_empty())
 dialogue.text="Dialogue · Tonic refill" if has_dialogue and can_refill else "Dialogue on action" if has_dialogue else "Field tonic refill"
 if can_recruit:
  var benefits=PackedStringArray(["Recruit"])
  if has_dialogue:benefits.append("Dialogue")
  if can_refill:benefits.append("Tonic refill")
  dialogue.text=" · ".join(benefits) if benefits.size()>1 else "Recruit on action"
 for site in events:
  var action_label=site.get("action_label","").strip_edges()
  if action_label.is_empty() or site.has("stop_reserve") or site.has("opens_tile") or site.get("signal_light",false):continue
  dialogue.text=action_label
  if action_label.begins_with("Read ") and not site.get("name","").is_empty():dialogue.text="Read on action"
  break
 var readings=events.filter(func(site):return site.has("reading"))
 if not readings.is_empty():dialogue.text=readings[0].reading+" · Read on action"
 if events.any(func(site):return site.id==game.Crosswinds.stop_scene(game.info())):
  dialogue.text="Raise the windbreak\nFinish an action on foot"
 if game.trials.flags.engineering and events.any(func(site):return game.Winch.reveals_ink(game.info(),site)):
  dialogue.text="Clue to an ink well · Read on action"
 if events.any(func(site):return not game.Armory.revealed_by(game,site).is_empty()):
  dialogue.text="Clue to an armory · Read on action"
 var deadline=events.filter(func(scene):return not scene.get("stop_reserve","").is_empty())
 if not deadline.is_empty():
  var reserve=deadline[0].stop_reserve
  var waves=game.enemy_waves.filter(func(wave):return wave.unit.name==reserve)
  if not waves.is_empty():
   var wave=waves[0]
   var arrival="Before the crossing response arrives" if wave.has("arrival_site") else "Before the standards are held" if wave.get("arrive_on_defense",false) else "Before %s phase %d"%[wave.phase,wave.turn]
   if wave.get("arrival_on_schedule",false):
    var trigger="signal response" if game.reserve_signal(game.info(),wave.arrival_site) else "crossing response"
    arrival="Before the next enemy phase" if game.reserve_site_triggered(wave) else "Before the %s or enemy phase %d"%[trigger,wave.turn]
   dialogue.text="Stop "+reserve+"\n"+arrival
   if deadline[0].has("shared_order"):dialogue.text+="\nSpend "+deadline[0].shared_order
   var deck_field=game.ReserveOrders.BLOCK_DECK
   if deadline[0].has(deck_field):
    var deck=deadline[0][deck_field]
    dialogue.text+="\nCloses bridge (%d, %d)"%deck if game.ReserveOrders.deck_clear(game,deadline[0]) else "\nClear the bridge (%d, %d) first"%deck
  elif game.ReserveOrders.late_visit_available(game,deadline[0]):
   var late_action=deadline[0].get("late_action_label","").strip_edges()
   dialogue.text=reserve+" has arrived\n"+(late_action if not late_action.is_empty() else "Read on action")
 var signals=events.filter(func(scene):return scene.get("signal_light",false))
 if limited and not signals.is_empty():
  var radius=int(signals.map(game.Fog.signal_radius).max())
  signal_preview=game.Fog.newly_lit(point,bounds,seen,radius)
  var count=signal_preview.size()
  var coverage="All tiles already in sight" if count==0 else "%d %s outside current sight"%[count,"tile" if count==1 else "tiles"]
  var action="Relight signal" if signals.any(func(site):return game.Fog.signal_snuffed(game,site)) else "Light signal"
  if game.info().get("field_setting","")=="print_room":
   action="Reopen shutter lamp" if signals.any(func(site):return game.Fog.signal_snuffed(game,site)) else "Open shutter lamp"
  var signal_note="%s · Range %d\n%s"%[action,radius,coverage]
  dialogue.text=signal_note if deadline.is_empty() else dialogue.text+"\n"+signal_note
 var reflector=game.Fog.reflector_at(game,point) if known else {}
 if not reflector.is_empty():
  var lit=game.Fog.signal_lit(game,reflector)
  var turned=game.Fog.turned(game,reflector)
  var state="Lighting the "+game.Fog.beam_name(reflector,turned) if lit else "Lamp closed"
  var change=game.Fog.reflector_preview(game,reflector)
  signal_preview=change.lit
  dialogue.text="Signal reflector · "+state+"\nLight the %s · %d new tiles"%[game.Fog.beam_name(reflector,lit and not turned),change.lit.size()]
 var chests=events.filter(func(site):return site.has("chest"))
 if not chests.is_empty():
  var chest=chests[0]
  var key_ready=game.Treasure.key_token(game,chest) in game.story_seen
  dialogue.text=chest.chest.name.capitalize()+" · "+("key recovered" if key_ready else "key held by "+chest.chest.keeper)
 var bells=events.filter(func(site):return site.has("siege"))
 if not bells.is_empty():
  var site=bells[0]
  var reach=game.Bells.range_for(site)
  var supply="bolts" if game.Bells.is_windlass(site) else "charges"
  dialogue.text="%s · %d/%d %s · range %d–%d"%[site.siege.name,game.Bells.remaining(game,site),site.siege.charges,supply,reach.x,reach.y]
  if game.Bells.is_windlass(site):dialogue.text+="\nBow wielder required"
 var barriers=events.filter(func(site):return site.has("barrier"))
 if not barriers.is_empty():
  var site=barriers[0]
  dialogue.text="%s · %d/%d strength"%[site.barrier.name,game.Barriers.remaining(game,site),site.barrier.strength]
  if game.Barriers.is_bridge(site):dialogue.text+="\nBlocked for both armies if broken"
 var controls=events.filter(func(scene):return scene.has("opens_tile"))
 var paper_passage=game.Winch.paper_door_at(game,point) if known else {}
 if not paper_passage.is_empty():controls=[paper_passage]
 if not controls.is_empty():
  var control=controls[0]
  var gate=control.opens_tile
  var operation="Lower footbridge" if game.info().map[int(gate[1])][int(gate[0])]=="~" else "Open gate"
  dialogue.text=operation+" at (%d, %d)"%gate
  if game.Winch.paper_door(game.info(),control):
   dialogue.text="Draw a door · Costs one action\nBoth armies can pass"
   if control.get(game.Winch.TWO_SIDED_DOOR,false):dialogue.text="Draw from either side · Costs one action\nBoth armies can pass"
   if limited and game.Fog.walls_block_sight(game):
    signal_preview=game.Fog.paper_door_preview(game,control,seen)
    var count=signal_preview.size()
    dialogue.text+="\n%d newly scouted %s"%[count,"tile" if count==1 else "tiles"]
 var gates=game.Winch.crossings_at(game,point) if known else []
 if gates.size()>1 and folio:
  var ready=gates.filter(func(site):return not game.Winch.ink_spent_elsewhere(game,site))
  dialogue.text="Forked inkwell · One road at a time\nRedirect the ink when the crossing is clear" if game.Winch.rewritable(game.info(),gates[0]) else "Forked inkwell · One stroke\nChoose which bank to reach"
  for site in ready:
   var label=site.floodgate.direction.capitalize()
   var traits=PackedStringArray()
   if site.floodgate.get("sheltered",false):traits.append("Cover")
   if limited and game.Winch.landing_in_fog(game,site,point):traits.append("Scout landing first")
   elif limited:
    var reveal=game.Fog.ink_road_preview(game,site,bounds,seen)
    traits.append("%d newly scouted"%reveal.size())
   if not traits.is_empty():dialogue.text+="\n%s · %s"%[label," · ".join(traits)]
 elif not gates.is_empty():
  var crossing=gates[0]
  var gate=crossing.floodgate
  var shape="with a bend" if gate.has("jog") else gate.direction
  var ink_spent=folio and game.Winch.ink_spent_elsewhere(game,crossing)
  dialogue.text="%s · %d tiles %s\nCosts one action · both armies can cross"%["Ink road" if folio else "Floodgate deck",game.Winch.water_span(crossing).size(),shape]
  if game.Winch.has_return_well(crossing):
   dialogue.text="Paired inkwells · %d-tile road\nPaint from either bank · Costs one action"%game.Winch.water_span(crossing).size()
  if gate.has("raises"):
   var obstruction=game.Winch.raising_problem(game,crossing)
   dialogue.text+="\n"+("Lifts the copper-marked deck" if obstruction.is_empty() else obstruction)
  if folio and not game.Winch.rewrite_source(game,crossing).is_empty():
   var obstruction=game.Winch.opening_problem(game,crossing,point)
   dialogue.text="Redirect ink "+gate.direction+" · Costs one action\n"+("Closes the current road" if obstruction.is_empty() else obstruction)
  var landing_in_fog=game.Winch.landing_in_fog(game,crossing,point)
  var ink_radius=int(gate.get("light_radius",0))
  if landing_in_fog and game.Winch.rewrite_source(game,crossing).is_empty():
   dialogue.text+="\n"+game.Winch.LANDING_IN_FOG
  if limited and folio and not ink_spent and not landing_in_fog:
   signal_preview=game.Fog.ink_road_preview(game,crossing,bounds,seen)
   var reach="Lights both banks" if game.Winch.has_return_well(crossing) else "Lights far bank" if ink_radius>0 else "Lights road and landing"
   var count=signal_preview.size()
   dialogue.text+="\n%s · %d new %s"%[reach,count,"tile" if count==1 else "tiles"]
  if folio and gate.has("ink_turns"):dialogue.text+="\nInk fades on turn %d if clear"%(game.turn+int(gate.ink_turns))
  if limited and folio and gate.has("light_turns"):dialogue.text+="\nExtra light fades on turn %d"%(game.turn+int(gate.light_turns))
  if folio and gate.get("sheltered",false):dialogue.text+="\nCover for grounded units"
  if gate.has("ink_supply"):
   if ink_spent:dialogue.text=game.Winch.opening_problem(game,crossing,point)
   elif game.site_scene_token(crossing) not in game.story_seen:dialogue.text+="\n"+gate.ink_supply+" · One road from these wells"
 var read_cache_clue=known and point in game.Treasure.visible_search_clues(game,seen)
 if read_cache_clue:dialogue.text="Clue read · Search nearby ground"
 dialogue.visible=read_cache_clue or not events.is_empty() or not gates.is_empty() or not reflector.is_empty() or not paper_passage.is_empty()
 if known:
  if folio and symbol=="~" and game.Winch.blotted_ink_at(game,point):
   detail.text+="\nThe painted road washed away"
  var ink_deadline=game.Winch.ink_deadline_at(game,point)
  if ink_deadline>0:detail.text+="\nInk fades on turn %d if clear"%ink_deadline
  var bank_deadline=game.Fog.bank_light_at(game,point)
  if bank_deadline>0:
   detail.text+="\nBank light fades on turn %d"%bank_deadline if bank_deadline>game.turn else "\nBank light spent · Road open"
  var ink_banks=game.Winch.ink_banks(game,point)
  if not ink_banks.is_empty():
   var problem=game.Winch.blot_problem(game,ink_banks[0])
   dialogue.text="Ink crossing · "+(problem if not problem.is_empty() else "Blot out for one action")
   dialogue.show()
  var presses=game.Winch.presses_at(game,point)
  if not presses.is_empty():
   var press=presses[0]
   if game.Winch.ink_pressed(game.chapter,press,game.story_seen):dialogue.text="Ink press · Road fixed\nBoth armies can cross"
   elif game.ink_deadlines.has(press.id):dialogue.text="Ink press · Spends one action\nKeeps the road and dims the bank"
   else:dialogue.text="Ink press · Needs a painted road"
   dialogue.show()
  var berths=game.Ferries.marks(game)
  if berths.has(point):
   var berth=berths[point]
   dialogue.text=berth.site.ferry.name.capitalize()+"\n"+("Boat moored here" if berth.moored else "Call boat from here")
   dialogue.show()
  if game.trials.flags.engine_anchors:
   for anchor in game.Anchors.sites(game.info()):
    if game.Winch.point(anchor.position)!=point:continue
    dialogue.text=anchor.engine_anchor.name.capitalize()+"\n"+("Released" if game.Anchors.released(game,anchor) else "Release on tile · Spends one action")
    dialogue.show()
  for control in game.reserve_controls(game.info()):
   if game.Winch.point(control.position)!=point:continue
   reserve_preview=game.site_reserve_approaches(control,seen)
   var warning=game.site_reserve_warning(control,reserve_preview)
   if warning.is_empty():continue
   dialogue.text=(dialogue.text+"\n" if dialogue.visible else "")+warning.replace(" · ","\n")
   dialogue.show()
  for site in game.info().get("site_scenes",[]):
   if not site.has("floodgate"):continue
   var at_well=point==game.Winch.point(site.position)
   var at_landing=point==game.Winch.far_bank(site)
   if not at_well and not at_landing:continue
   var opened=game.Winch.deck_open(game.chapter,site,game.story_seen)
   var warning=game.Winch.eraser_warning(game,site) if at_well or opened else ""
   if warning.is_empty():warning=game.Winch.enemy_winch_warning(game,site)
   if warning.is_empty():continue
   dialogue.text=(dialogue.text+"\n" if dialogue.visible else "")+warning
   dialogue.show()
  var approaching=game.reserve_landings().get(point,"")
  if not approaching.is_empty() and reserves.is_empty():
   dialogue.text=(dialogue.text+"\n" if dialogue.visible else "")+approaching+"\nReinforcement approach"
   dialogue.show()
  var diversion=game.ReserveOrders.diverted_approaches(game).get(point,{})
  if not diversion.is_empty():
   dialogue.text=(dialogue.text+"\n" if dialogue.visible else "")+diversion.unit.name+"\n"+game.ReserveOrders.arrival_text(diversion)
   dialogue.text+="\nWaits on arrival" if game.trials.flags.reserve_pause else "\nCan act on arrival"
   dialogue.show()
  var marks=game.Summons.marks(game)
  if marks.has(point):
   var seal=marks[point]
   dialogue.text=(dialogue.text+"\n" if dialogue.visible else "")+"%s summons %s\n%s"%[seal.caster.name,seal.reserve,seal.when]
   dialogue.show()
  else:
   var caster=game.at(point)
   if caster!=null and game.Summons.is_preparing(game,caster):
    dialogue.text=(dialogue.text+"\n" if dialogue.visible else "")+"Summoning caster · defeat to stop the ritual"
    dialogue.show()
 if point==game.Flood.stop_position(game.info()) and known:
  var stop=game.Flood.stop_scene(game.info())
  if game.site_scene_token({"id":stop}) in game.story_seen:
   dialogue.text=stop.capitalize()+(" · Pressure released" if game.Flood.is_steam(game.info()) else " · Ink diverted" if ink_tide else " · Water diverted");dialogue.show()
  elif game.Flood.active(game):
   dialogue.text=stop.capitalize()+(" · Stop steam here" if game.Flood.is_steam(game.info()) else " · Finish an action to stop the tide" if ink_tide else " · Stop surges here");dialogue.show()
 if limited and known and game.trials.flags.contested_signals:
  for lamp in game.Fog.contestable_sites(game.info()):
   if game.Winch.point(lamp.position)!=point:continue
   if game.Fog.signal_lit(game,lamp) and not dialogue.visible:
    dialogue.text="Signal lit"
   var guard=game.at(point)
   var warning="Held by an ally" if guard!=null and guard.team=="player" else "Enemy pursuers can darken it"
   dialogue.text+=("\n" if not dialogue.text.is_empty() else "")+warning
   dialogue.show()
   break
 if show_survey and deadline.is_empty():
  var order=Valley.Orders.tile_caption(game,point)
  if not order.is_empty():dialogue.text=order;dialogue.show()
 if game.info().get("field_setting","")=="scribe_close" and known:
  for site in game.Readings.stations(game.info()):
   if point!=Vector2i(site.position[0],site.position[1]) or game.unread_site_scene(site):continue
   dialogue.text=site.reading+" · Copy filed";dialogue.show();break
 var armory=game.Armory.nearby(game,point)
 if not armory.is_empty():
  if known:
   var price=int(armory.armory.price)
   dialogue.text=armory.armory.name+" · "+("%d ingot%s"%[price,"" if price==1 else "s"] if game.Armory.pending(game,armory) else "sold out")
   dialogue.show()
  else:dialogue.hide()
 if game.trials.flags.supply_raids and known:
  for site in game.SupplyPosts.sites(game.info()):
   if point!=game.SupplyPosts.point(site):continue
   dialogue.show()
   var supply=site.supply_post
   match game.SupplyPosts.state(game,site):
    "secured":dialogue.text=supply.name+" · secured"
    "raided":dialogue.text=supply.name+" · supplies taken"
    _:
     dialogue.text=supply.name+" · finish an action here"
     if game.SupplyPosts.threat_available(game,site):dialogue.text+="\n%s approaches from enemy phase %d"%[supply.raider,game.SupplyPosts.raid_turn(game,site)]
 if game.trials.flags.treasure and known:
  var raid_exits=game.Raids.visible_exits(game,seen).get(point,[])
  if not raid_exits.is_empty():
   dialogue.text="Raid exit · "+" / ".join(raid_exits);dialogue.show()
  for raid in game.Raids.sites(game.info()):
   var state=game.Raids.state(game,raid)
   if point==Vector2i(raid.position[0],raid.position[1]) and not state.is_empty():
    dialogue.text=raid.chest.name.capitalize()+(" · contents stolen" if state=="carried" else " · taken off the field");dialogue.show()
   elif game.trials.flags.chest_raids and point==Vector2i(raid.position[0],raid.position[1]) and game.Raids.pending(game,raid):
    dialogue.text="%s · raid from enemy phase %d"%[raid.chest.name.capitalize(),game.Raids.raid_turn(game,raid)];dialogue.show()
 if not withdrawal.is_empty():
  var guard=game.at(point)
  dialogue.text="From enemy phase %d\n%s"%[int(withdrawal.turn),"Held by "+guard.name if guard!=null and guard.team=="player" else "Hold the exit to block withdrawal"]
  dialogue.show()
 if game.Courier.pending(game):
  if point==game.Courier.destination(game):
   standard.text="Receiving station · "+game.info().dispatch.name;standard.show()
  elif point==game.Courier.position(game):
   standard.text="Dispatch · "+game.info().dispatch.name;standard.show()
 if known:
  for entry in game.AllyReserves.pending(game):
   if entry.tile!=point:continue
   dialogue.text=(dialogue.text+"\n" if dialogue.visible else "")+"%s · %s"%[entry.recruit.name,game.AllyReserves.status(game,entry)]
   dialogue.show()
 if not reserves.is_empty():
  var notes=PackedStringArray([dialogue.text]) if dialogue.visible else PackedStringArray()
  for wave in reserves:
   var arrival=game.Surrender.report_arrival(wave,game)
   notes.append("Reserve · %s\n%s"%[wave.unit.name,arrival.left(1).to_upper()+arrival.substr(1)])
  dialogue.text="\n".join(notes);dialogue.show()
 if had_place!=place.visible or had_standard!=standard.visible or had_dialogue!=dialogue.visible:reset_size()
