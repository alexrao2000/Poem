extends RefCounted
const MapSurface=preload("res://scripts/map_surface.gd")
const WOOD=Color("77523d")
const BRASS=Color("c8a65e")
const IRON=Color("45545a")

const FLOOD_DIRECTIONS={"east":Vector2i.RIGHT,"south":Vector2i.DOWN,"west":Vector2i.LEFT,"north":Vector2i.UP}
const INK_PIGMENTS={"Crimson":Color("ad5245"),"Blue":Color("496c9a"),"Copper":Color("a2673c")}
const MIN_SPAN=2
const MAX_SPAN=6
const MAX_INK_TURNS=9
const BLOT_PREFIX="ink_blotted_"
const RAISED_PREFIX="deck_raised_"
const RAISED_ANGLE=1.39
const TWO_SIDED_DOOR="two_sided_door"
const REWRITE="rewrite_ink"
const SCOUT_LANDING="scout_landing"
const PRESS="press_ink"
const PRESSED_PREFIX="ink_pressed_"
const DISCOVER_FROM="discover_from"
const ENEMY_OPERATOR="enemy_operator"
const LANDING_IN_FOG="Scout the landing with a Ranger or lantern before painting."

static func point(coords: Array) -> Vector2i:
 return Vector2i(coords[0],coords[1])

static func paper_door(level: Dictionary,site: Dictionary) -> bool:
 if level.get("field_setting","")!="storybook" or not site.has("opens_tile"):return false
 var origin=point(site.position)
 var wall=point(site.opens_tile)
 var step=wall-origin
 var far=wall+step
 var bounds=Rect2i(0,0,level.map[0].length(),level.map.size())
 return absi(step.x)+absi(step.y)==1 and bounds.has_point(wall) and bounds.has_point(far) and level.map[wall.y][wall.x]=="#" and level.map[far.y][far.x] not in ["#","~"]

static func paper_control(game,unit: Dictionary) -> Dictionary:
 if game.phase!="player" or unit.team!="player" or not game.can_act(unit) or unit.get("airborne",false) or game.at(game.pos(unit))!=unit:return {}
 return paper_door_at(game,game.pos(unit))

static func door_end(site: Dictionary) -> Vector2i:
 return point(site.opens_tile)*2-point(site.position)

static func reverse_door(site: Dictionary) -> Dictionary:
 var opposite=door_end(site)
 return site.merged({"position":[opposite.x,opposite.y]},true)

static func paper_door_at(game,tile: Vector2i) -> Dictionary:
 if not game.trials.flags.engineering or game.info().get("field_setting","")!="storybook":return {}
 for site in game.available_site_scenes():
  if not paper_door(game.info(),site):continue
  if tile==point(site.position):return site
  if site.get(TWO_SIDED_DOOR,false) and tile==door_end(site):return reverse_door(site)
 return {}

static func draw_door(game,unit: Dictionary) -> Dictionary:
 var site=paper_control(game,unit)
 if site.is_empty() or not game.wait_unit(unit):return {}
 game.record_site_scene(site,unit)
 return site

static func water_span(site: Dictionary) -> Array[Vector2i]:
 var result:Array[Vector2i]=[]
 var tile=point(site.position)
 var step:Vector2i=FLOOD_DIRECTIONS[site.floodgate.direction]
 var length=int(site.floodgate.length)
 var jog=int(site.floodgate.get("jog",0))
 for distance in range(1,length+1):
  tile+=step
  result.append(tile)
  if jog!=0 and distance==ceili(length*.5):
   tile+=Vector2i(-step.y,step.x)*jog
   result.append(tile)
 return result

static func lifted_span(site: Dictionary) -> Array[Vector2i]:
 var result: Array[Vector2i]=[]
 var gate=site.get("floodgate",{})
 if not gate.has("raises"):return result
 var first=point(gate.raises)
 var step: Vector2i=FLOOD_DIRECTIONS[gate.direction]
 for offset in int(gate.length):result.append(first+step*offset)
 return result

static func raised_token(index: int,site_id: String) -> String:
 return "%s%d_%s"%[RAISED_PREFIX,index,site_id]

static func far_bank(site: Dictionary) -> Vector2i:
 var step:Vector2i=FLOOD_DIRECTIONS[site.floodgate.direction]
 var sideways=Vector2i(-step.y,step.x)*int(site.floodgate.get("jog",0))
 return point(site.position)+step*(int(site.floodgate.length)+1)+sideways

static func has_return_well(site: Dictionary) -> bool:
 return site.get("floodgate",{}).get("return_well",false)

static func site_discovered(game,site: Dictionary) -> bool:
 return not site.has(DISCOVER_FROM) or game.site_scene_token({"id":site[DISCOVER_FROM]}) in game.story_seen

static func reveals_ink(level: Dictionary,site: Dictionary) -> bool:
 return level.get("site_scenes",[]).any(func(well):return well.has("floodgate") and well.get(DISCOVER_FROM,"")==site.id)

static func clue_sites(level: Dictionary,site: Dictionary) -> Array:
 return level.get("site_scenes",[]).filter(func(clue):
  return clue.id!=site.id and point(clue.position)!=point(site.position) and not clue.lines.is_empty() and clue.keys().all(func(field):return field in ["id","position","name","action_label","lines"]))

static func ink_landmarks(game) -> Dictionary:
 var landmarks={}
 var level: Dictionary=game.info()
 if level.get("field_setting","")!="storybook":return landmarks
 for site in level.get("site_scenes",[]):
  if not site_discovered(game,site):continue
  if site.has("floodgate"):
   landmarks[point(site.position)]="ink_well"
   if has_return_well(site):landmarks[far_bank(site)]="ink_well"
  elif paper_door(level,site):
   landmarks[point(site.position)]="paper_door"
   if site.get(TWO_SIDED_DOOR,false):landmarks[door_end(site)]="paper_door"
 for site in press_sites(game):
  var bank=far_bank(site)
  if not landmarks.has(bank):landmarks[bank]="ink_press"
 return landmarks

static func return_wells_at(game,tile: Vector2i) -> Array:
 return ready_return_wells(game).filter(func(site):return far_bank(site)==tile)

static func ready_return_wells(game) -> Array:
 if game.info().get("field_setting","")!="storybook" or not game.trials.flags.engineering:return []
 return game.info().get("site_scenes",[]).filter(func(site):
  return has_return_well(site) and game.unread_site_scene(site))

static func crossings_at(game,tile: Vector2i) -> Array:
 var local=game.site_events_at(tile).filter(func(site):return site.has("floodgate"))
 local.append_array(return_wells_at(game,tile))
 return local

static func spans_tile(site: Dictionary,tile: Vector2i) -> bool:
 if site.floodgate.has("jog"):return tile in water_span(site)
 var offset=tile-point(site.position)
 var step:Vector2i=FLOOD_DIRECTIONS[site.floodgate.direction]
 var distance=offset.x*step.x+offset.y*step.y
 return distance>=1 and distance<=int(site.floodgate.length) and offset==step*distance

static func blot_token(index: int,site: Dictionary) -> String:
 return "%s%d_%s"%[BLOT_PREFIX,index,site.id]

static func deck_open(index: int,site: Dictionary,seen: Array) -> bool:
 return "site_scene_%d_%s"%[index,site.id] in seen and blot_token(index,site) not in seen

static func ink_was_blotted(game,site: Dictionary) -> bool:
 return blot_token(game.chapter,site) in game.story_seen

static func blotted_ink_at(game,tile: Vector2i) -> bool:
 return game.info().get("site_scenes",[]).any(func(site):
  return site.has("floodgate") and ink_was_blotted(game,site) and spans_tile(site,tile))

static func pressed_token(index: int,site: Dictionary) -> String:
 return "%s%d_%s"%[PRESSED_PREFIX,index,site.id]

static func ink_pressed(index: int,site: Dictionary,seen: Array) -> bool:
 return pressed_token(index,site) in seen

static func press_sites(game) -> Array:
 if not game.trials.flags.engineering or game.info().get("field_setting","")!="storybook":return []
 return game.info().get("site_scenes",[]).filter(func(site):return site.get("floodgate",{}).get(PRESS,false) and site_discovered(game,site))

static func presses_at(game,tile: Vector2i) -> Array:
 return press_sites(game).filter(func(site):return far_bank(site)==tile)

static func press_controls(game,unit: Dictionary) -> Array:
 if game.phase!="player" or unit.team!="player" or not game.can_act(unit) or unit.get("airborne",false) or game.at(game.pos(unit))!=unit:return []
 return presses_at(game,game.pos(unit)).filter(func(site):return game.ink_deadlines.has(site.id))

static func press(game,unit: Dictionary,site: Dictionary) -> bool:
 if site not in press_controls(game,unit) or not game.wait_unit(unit):return false
 game.story_seen.append(pressed_token(game.chapter,site))
 game.ink_deadlines.erase(site.id)
 game.bank_light_deadlines.erase(site.id)
 return true

static func sheltered_road_at(game,tile: Vector2i) -> bool:
 if game.info().get("field_setting","")!="storybook":return false
 return game.info().get("site_scenes",[]).any(func(site):
  return site.get("floodgate",{}).get("sheltered",false) and deck_open(game.chapter,site,game.story_seen) and spans_tile(site,tile))

static func ink_deadline_at(game,tile: Vector2i) -> int:
 if game.ink_deadlines.is_empty():return 0
 for site in game.info().get("site_scenes",[]):
  if game.ink_deadlines.has(site.id) and (tile==point(site.position) or spans_tile(site,tile) or tile==far_bank(site)):
   return int(game.ink_deadlines[site.id])
 return 0

static func ink_roads_due(game,turn: int) -> Array:
 if game.ink_deadlines.is_empty():return []
 return game.info().get("site_scenes",[]).filter(func(site):
  var deadline=int(game.ink_deadlines.get(site.id,0))
  return deadline>0 and deadline<=turn)

static func fade_ink_roads(game) -> Array:
 var faded=[]
 for site in ink_roads_due(game,game.turn):
  if ink_can_fade(game,site):
   close_ink_road(game,site)
   faded.append(site)
  else:game.ink_deadlines[site.id]=game.turn+1
 return faded

static func valid_ink_deadlines(data: Dictionary,level: Dictionary) -> bool:
 var deadlines=data.get("ink_deadlines",{})
 if not deadlines is Dictionary:return false
 if deadlines.is_empty():return true
 if data.stage!="battle" or level.get("field_setting","")!="storybook":return false
 var permitted={}
 for site in level.get("site_scenes",[]):
  var duration=int(site.get("floodgate",{}).get("ink_turns",0))
  var seen: Array=data.get("story_seen",[])
  if duration>0 and deck_open(int(data.chapter),site,seen) and not ink_pressed(int(data.chapter),site,seen):permitted[site.id]=duration
 for id in deadlines:
  var deadline=deadlines[id]
  if not permitted.has(id) or not (deadline is int or deadline is float) or not is_finite(deadline):return false
  if deadline!=floorf(deadline) or deadline<=data.turn or deadline>data.turn+permitted[id]:return false
 return true

static func ink_banks(game,tile: Vector2i) -> Array:
 if not game.trials.flags.ink_blotting or not game.trials.flags.engineering or game.info().get("field_setting","")!="storybook":return []
 return game.info().get("site_scenes",[]).filter(func(site):
  return site.has("floodgate") and deck_open(game.chapter,site,game.story_seen) and tile in [point(site.position),far_bank(site)])

static func blot_controls(game,unit: Dictionary) -> Array:
 if unit.team!="player" or not game.can_act(unit) or unit.get("airborne",false) or game.at(game.pos(unit))!=unit:return []
 return ink_banks(game,game.pos(unit))

static func blot_problem(game,site: Dictionary,require_sight=true) -> String:
 return crossing_clearance(game,water_span(site),require_sight)

static func raising_problem(game,site: Dictionary) -> String:
 var span=lifted_span(site)
 return "" if span.is_empty() else crossing_clearance(game,span,true)

static func ink_spent_elsewhere(game,site: Dictionary) -> bool:
 var supply=site.floodgate.get("ink_supply","")
 if supply.is_empty() or rewritable(game.info(),site):return false
 return game.info().get("site_scenes",[]).any(func(other):
  return other.id!=site.id and other.get("floodgate",{}).get("ink_supply","")==supply and game.site_scene_token(other) in game.story_seen)

static func landing_in_fog(game,site: Dictionary,from: Vector2i) -> bool:
 if not site.floodgate.get(SCOUT_LANDING,false) or not game.Fog.active(game):return false
 var bank=far_bank(site)
 var landing=point(site.position) if from==bank else bank
 return not game.Fog.known(game,landing)

static func landings_losing_sight(game,seen: Dictionary,shadow: Array) -> int:
 if not game.trials.flags.engineering or shadow.is_empty():return 0
 var landings={}
 for site in game.available_site_scenes():
  if not site.get("floodgate",{}).get(SCOUT_LANDING,false) or ink_spent_elsewhere(game,site):continue
  var near=point(site.position)
  var far=far_bank(site)
  if seen.has(near) and far in shadow:landings[far]=true
  if has_return_well(site) and seen.has(far) and near in shadow:landings[near]=true
 return landings.size()

static func opening_problem(game,site: Dictionary,from: Vector2i) -> String:
 if ink_spent_elsewhere(game,site):
  if branches_at(game.info(),site).any(func(branch):return game.site_scene_token(branch) in game.story_seen):
   return "This well’s ink has already been used on the other road."
  return "%s went to another well."%site.floodgate.ink_supply
 if landing_in_fog(game,site,from):return LANDING_IN_FOG
 var source=rewrite_source(game,site)
 if not source.is_empty():return crossing_clearance(game,water_span(source),true)
 return raising_problem(game,site)

static func branches_at(level: Dictionary,site: Dictionary) -> Array:
 var supply=site.floodgate.get("ink_supply","")
 if supply.is_empty():return []
 var origin=point(site.position)
 return level.get("site_scenes",[]).filter(func(other):
  return other.id!=site.id and other.get("floodgate",{}).get("ink_supply","")==supply and point(other.position)==origin)

static func rewritable(level: Dictionary,site: Dictionary) -> bool:
 if level.get("field_setting","")!="storybook":return false
 var branches=branches_at(level,site)
 return not branches.is_empty() and (site.floodgate.get(REWRITE,false) or branches.any(func(branch):return branch.floodgate.get(REWRITE,false)))

static func rewrite_source(game,site: Dictionary) -> Dictionary:
 if rewritable(game.info(),site):
  for branch in branches_at(game.info(),site):
   if deck_open(game.chapter,branch,game.story_seen):return branch
 return {}

static func ink_can_fade(game,site: Dictionary) -> bool:
 # The next player turn has already committed departures from the span.
 return crossing_clearance(game,water_span(site),false,false).is_empty()

static func crossing_clearance(game,span: Array[Vector2i],require_sight: bool,protect_undo=true) -> String:
 if require_sight and game.Fog.active(game):
  var seen=game.Fog.sight(game)
  if span.any(func(tile):return not seen.has(tile)):return "Scout the entire crossing first."
 var occupants=game.occupied_tiles()
 if span.any(func(tile):return occupants.has(tile)):return "Someone is still on the crossing."
 for coords in game.civilian_tiles.values():
  if point(coords) in span:return "A civilian is still on the crossing."
 if game.info().has("dispatch") and not game.dispatch.get("delivered",false) and game.Courier.position(game) in span:
  return "Collect the dispatch on the crossing first."
 if protect_undo and not game.action_saves and game.units.any(func(unit):
  return game.can_act(unit) and unit.has("move_origin") and point(unit.move_origin) in span):
  return "Finish moving off the crossing first."
 return ""

static func blot(game,unit: Dictionary,site: Dictionary) -> bool:
 if site not in blot_controls(game,unit) or not blot_problem(game,site).is_empty() or not game.wait_unit(unit):return false
 close_ink_road(game,site)
 return true

static func close_ink_road(game,site: Dictionary):
 game.story_seen.append(blot_token(game.chapter,site))
 if site.floodgate.get(PRESS,false):game.story_seen.erase(pressed_token(game.chapter,site))
 game.ink_deadlines.erase(site.id)
 game.bank_light_deadlines.erase(site.id)

static func mobile_operators(level: Dictionary) -> Array:
 var roster=level.enemies+level.get("hard_enemies",[])
 var unique={}
 for foe in roster:unique[foe.get("name","")]=unique.get(foe.get("name",""),0)+1
 return roster.slice(1).filter(func(foe):
  var name=foe.get("name","")
  return not name.is_empty() and unique[name]==1 and not foe.get("co_commander",false) and foe.get("ai","pursue") in ["pursue","sentry"]
 ).map(func(foe):return foe.name)

static func enemy_erasers_active(game) -> bool:
 return game.trials.flags.enemy_ink_erasers and game.trials.flags.engineering and game.info().get("field_setting","")=="storybook"

static func eraser_warning(game,site: Dictionary) -> String:
 if not enemy_erasers_active(game) or not site_discovered(game,site):return ""
 var name=site.floodgate.get("eraser","")
 if name.is_empty():return ""
 if not game.living("enemy").any(func(foe):return foe.name==name) and not game.enemy_waves.any(func(wave):return wave.unit.name==name):return ""
 return "%s can erase this road from the far bank."%name

static func enemy_winches_active(game) -> bool:
 return game.trials.flags.enemy_winches and game.trials.flags.engineering and game.info().get("field_setting","")!="storybook"

static func enemy_winch_warning(game,site: Dictionary) -> String:
 if not enemy_winches_active(game) or deck_open(game.chapter,site,game.story_seen):return ""
 var name=site.get("floodgate",{}).get(ENEMY_OPERATOR,"")
 if name.is_empty():return ""
 if not game.living("enemy").any(func(foe):return foe.name==name) and not game.enemy_waves.any(func(wave):return wave.unit.name==name):return ""
 return "%s can work the winch from the far bank."%name

static func enemy_order(game) -> Array:
 var enemies=game.living("enemy")
 var ink=enemy_erasers_active(game)
 if not ink and not enemy_winches_active(game):return enemies
 var assignment="eraser" if ink else ENEMY_OPERATOR
 var operators={}
 for site in game.info().get("site_scenes",[]):
  if not site.get("floodgate",{}).has(assignment):continue
  if deck_open(game.chapter,site,game.story_seen)==ink:
   operators[site.floodgate[assignment]]=true
 if operators.is_empty():return enemies
 var ordered=enemies.filter(func(foe):return operators.has(foe.name))
 ordered.append_array(enemies.filter(func(foe):return not operators.has(foe.name)))
 return ordered

static func enemy_gate(game,unit: Dictionary,options: Dictionary,free: Array) -> Dictionary:
 if not enemy_winches_active(game) or game.phase!="enemy" or unit.team!="enemy" or not game.can_act(unit):return {}
 if unit.get("boss",false) or unit.get("airborne",false) or game.Conditions.has(game,unit,"disoriented"):return {}
 var best={}
 var cost=INF
 for site in game.info().get("site_scenes",[]):
  if site.get("floodgate",{}).get(ENEMY_OPERATOR,"")!=unit.name or not game.unread_site_scene(site):continue
  var bank=far_bank(site)
  if bank not in free or options[bank]>=cost:continue
  if not crossing_clearance(game,lifted_span(site),false,false).is_empty():continue
  best=site;cost=options[bank]
 return best

static func enemy_lower(game,unit: Dictionary,site: Dictionary) -> bool:
 var tile=game.pos(unit)
 if game.at(tile)!=unit or enemy_gate(game,unit,{tile:0},[tile])!=site or not game.wait_unit(unit):return false
 open_deck(game,site)
 game.Fog.record_scouting(game)
 return true

static func open_deck(game,site: Dictionary):
 game.story_seen.append(game.site_scene_token(site))
 if site.floodgate.has("raises"):game.story_seen.append(raised_token(game.chapter,site.id))

static func enemy_ink_road(game,unit: Dictionary,options: Dictionary,free: Array) -> Dictionary:
 if not enemy_erasers_active(game):return {}
 if unit.team!="enemy" or unit.name.is_empty() or not game.can_act(unit) or unit.get("boss",false) or unit.get("airborne",false) or game.Conditions.has(game,unit,"disoriented"):return {}
 var best={}
 var cost=INF
 for site in game.info().get("site_scenes",[]):
  if site.get("floodgate",{}).get("eraser","")!=unit.name or not deck_open(game.chapter,site,game.story_seen):continue
  var bank=far_bank(site)
  if bank not in free or options[bank]>=cost or not blot_problem(game,site,false).is_empty():continue
  best=site;cost=options[bank]
 return best

static func enemy_blot(game,unit: Dictionary,site: Dictionary) -> bool:
 var tile: Vector2i=game.pos(unit)
 if game.at(tile)!=unit or enemy_ink_road(game,unit,{tile:0},[tile])!=site or not game.wait_unit(unit):return false
 close_ink_road(game,site)
 return true

static func valid_history(chapters: Array,seen: Array) -> bool:
 var allowed={}
 for index in chapters.size():
  var level=chapters[index]
  var spent={}
  for site in level.get("site_scenes",[]):
   if not site.has("floodgate") or "site_scene_%d_%s"%[index,site.id] not in seen:continue
   if site.has(DISCOVER_FROM) and "site_scene_%d_%s"%[index,site[DISCOVER_FROM]] not in seen:return false
   var supply=site.floodgate.get("ink_supply","")
   if not supply.is_empty() and (not rewritable(level,site) or deck_open(index,site,seen)):
    if spent.has(supply):return false
    spent[supply]=true
   if level.get("field_setting","")=="storybook":allowed[blot_token(index,site)]=true
   if site.floodgate.has("raises"):allowed[raised_token(index,site.id)]=true
   if site.floodgate.get(PRESS,false) and deck_open(index,site,seen):allowed[pressed_token(index,site)]=true
 return not seen.any(func(token):
  return not allowed.has(token) and (token.begins_with(BLOT_PREFIX) or token.begins_with(RAISED_PREFIX) or token.begins_with(PRESSED_PREFIX)))

static func deck_lifted(level: Dictionary,tile: Vector2i,index: int,seen: Array) -> bool:
 for site in level.get("site_scenes",[]):
  if site.get("floodgate",{}).has("raises") and raised_token(index,site.id) in seen and tile in lifted_span(site):return true
 return false

static func lowered_decks(game) -> Dictionary:
 var tiles={}
 for site in game.info().get("site_scenes",[]):
  if not site.has("floodgate") or not deck_open(game.chapter,site,game.story_seen):continue
  var vertical=site.floodgate.direction in ["north","south"]
  for tile in water_span(site):tiles[tile]=vertical
 return tiles

static func deck(scenery,parent,at: Vector3,vertical: bool):
 var section=Node3D.new();section.name="FloodgateDeck_%d_%d"%[int(at.x),int(at.z)];parent.add_child(section)
 section.position=at
 if vertical:section.rotation.y=PI/2
 var height=MapSurface.BRIDGE_HEIGHT
 for index in 5:
  scenery.block(section,Vector3((index-2)*.19,height-.04,0),Vector3(.184,.08,.83),WOOD)
 for z in [-.35,.35]:
  scenery.block(section,Vector3(0,height+.018,z),Vector3(.98,.036,.06),IRON)
  for x in [-.38,.38]:
   scenery.block(section,Vector3(x,height+.044,z),Vector3(.064,.04,.07),BRASS)

static func control(game,unit: Dictionary,route_id="") -> Dictionary:
 var options=controls(game,unit)
 if not route_id.is_empty():options=options.filter(func(site):return site.id==route_id)
 return options[0] if options.size()==1 else {}

static func controls(game,unit: Dictionary) -> Array:
 if unit.team!="player" or not game.can_act(unit) or unit.get("airborne",false) or game.at(game.pos(unit))!=unit:return []
 return crossings_at(game,game.pos(unit))

static func lower(game,unit: Dictionary,route_id="") -> Dictionary:
 var site=control(game,unit,route_id)
 if site.is_empty() or not opening_problem(game,site,game.pos(unit)).is_empty():return {}
 var source=rewrite_source(game,site)
 if not source.is_empty():
  close_ink_road(game,source)
  if game.Fog.active(game):
   for tile in water_span(source):game.scouted_ground[tile]=game.terrain(tile)
 var blotted=blot_token(game.chapter,site)
 if blotted in game.story_seen:game.story_seen.erase(blotted)
 else:
  open_deck(game,site)
  game.supports.earn(game,unit)
 if site.floodgate.has("ink_turns"):game.ink_deadlines[site.id]=game.turn+int(site.floodgate.ink_turns)
 if site.floodgate.has("light_turns"):game.bank_light_deadlines[site.id]=game.turn+int(site.floodgate.light_turns)
 unit.acted=true
 return site

static func fixtures(scenery,parent,game) -> Dictionary:
 var gates={}
 var linked_tiles={}
 for scene in game.info().get("site_scenes",[]):
  var floodgate=scene.has("floodgate")
  if not scene.has("opens_tile") and not floodgate:continue
  if floodgate:
   if not game.trials.flags.engineering and game.site_scene_token(scene) not in game.story_seen:continue
  else:
   var tile=point(scene.opens_tile)
   if game.terrain(tile) in ["#","~"]:gates[tile]=true
  crank(scenery,parent,game,point(scene.position),"FloodgateCrank" if floodgate else "FieldWinch")
  if floodgate and enemy_winches_active(game) and scene.floodgate.has(ENEMY_OPERATOR):
   crank(scenery,parent,game,far_bank(scene),"EnemyWinch_"+scene.id)
  if floodgate and scene.floodgate.has("raises") and raised_token(game.chapter,scene.id) in game.story_seen:
   hinged_deck(scenery,parent,scene,true)
   hinged_deck(scenery,parent,scene,false)
   for square in water_span(scene):linked_tiles[square]=true
 return {"gates":gates,"linked_tiles":linked_tiles}

static func crank(scenery,parent,game,tile: Vector2i,fixture_name: String):
 var winch=Node3D.new();winch.name=fixture_name;parent.add_child(winch)
 winch.position=Vector3(tile.x-.32,MapSurface.height_at(game,tile),tile.y-.27)
 winch.scale=Vector3.ONE*.65
 for x in [-.22,.22]:
  scenery.block(winch,Vector3(x,.27,0),Vector3(.08,.54,.25),WOOD)
 scenery.cylinder(winch,Vector3(0,.36,0),.48,.125,BRASS).rotation.z=PI/2
 scenery.block(winch,Vector3(.29,.47,0),Vector3(.047,.26,.055),IRON)
 scenery.block(winch,Vector3(.35,.59,0),Vector3(.16,.05,.06),BRASS)

static func hinged_deck(scenery,parent,site: Dictionary,raised: bool):
 var origin=point(site.floodgate.raises) if raised else water_span(site)[0]
 var step: Vector2i=FLOOD_DIRECTIONS[site.floodgate.direction]
 var rack=Node3D.new();rack.name=("RaisedDeck_" if raised else "LoweredDeck_")+site.id
 rack.set_meta("dynamic",true);parent.add_child(rack)
 rack.position=Vector3(origin.x-step.x*.52,MapSurface.BRIDGE_HEIGHT,origin.y-step.y*.52)
 rack.rotation.y=-atan2(step.y,step.x)
 var leaf=Node3D.new();leaf.name="DeckLeaf";rack.add_child(leaf)
 leaf.rotation.z=RAISED_ANGLE if raised else 0.0
 var length: int=site.floodgate.length
 for i in length*5:
  scenery.block(leaf,Vector3((i+.5)*.2,0,0),Vector3(.185,.085,.83),WOOD)
 for edge in [-.35,.35]:
  scenery.block(leaf,Vector3(length*.5,.041,edge),Vector3(length,.05,.07),IRON)
  scenery.block(rack,Vector3(-.04,.20,edge),Vector3(.12,.54,.12),WOOD)
  scenery.cylinder(rack,Vector3(.012,.014,edge),.12,.076,BRASS).rotation.x=PI*.5

static func gate(scenery,parent,point: Vector3,bridge: bool) -> Node3D:
 var root=Node3D.new();root.name="RaisedDrawbridge" if bridge else "KilnGate";parent.add_child(root)
 root.position=point
 if bridge:
  root.position.x-=.42
  var leaf=Node3D.new();root.add_child(leaf);leaf.rotation.z=deg_to_rad(71)
  for n in 6:
   scenery.block(leaf,Vector3(.08+n*.14,.12,0),Vector3(.136,.085,.72),WOOD)
  for z in [-.26,.26]:
   scenery.block(leaf,Vector3(.44,.07,z),Vector3(.88,.07,.06),IRON)
 else:
  for z in [-.43,.43]:scenery.block(root,Vector3(0,.39,z),Vector3(.22,.78,.14),WOOD)
  for z in [-.28,-.14,0,.14,.28]:scenery.block(root,Vector3(0,.32,z),Vector3(.055,.64,.045),IRON)
  for y in [.22,.49,.73]:scenery.block(root,Vector3(0,y,0),Vector3(.1,.07,.84),BRASS if y>.7 else IRON)
 return root
