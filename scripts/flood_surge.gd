extends RefCounted
## Authored water and steam hazards deal predictable, nonlethal damage.
## The schedule follows battle turns, so resuming a committed phase needs no separate clock.

const CURRENTS={"north":Vector2i.UP,"east":Vector2i.RIGHT,"south":Vector2i.DOWN,"west":Vector2i.LEFT}

static func current(level: Dictionary) -> Vector2i:
 if is_steam(level) or is_ink(level):return Vector2i.ZERO
 return CURRENTS.get(level.get("flood",{}).get("current",""),Vector2i.ZERO)

static func is_steam(level: Dictionary) -> bool:
 return level.get("flood",{}).get("kind","water")=="steam"

static func is_ink(level: Dictionary) -> bool:
 return level.has("flood") and level.get("field_setting","")=="storybook" and not is_steam(level)

static func enabled(game,level: Dictionary) -> bool:
 return level.has("flood") and game.trials.flags.get("steam_vents" if is_steam(level) else "flood_surges",false)

static func warning_name(level: Dictionary) -> String:
 if is_ink(level):return "Ink tide"
 return "Steam discharge" if is_steam(level) else "High water"

static func active(game) -> bool:
 if not enabled(game,game.info()):return false
 var stop=stop_scene(game.info())
 return stop.is_empty() or game.site_scene_token({"id":stop}) not in game.story_seen

static func stop_scene(level: Dictionary) -> String:
 return level.get("flood",{}).get("stop_scene","")

static func stop_position(level: Dictionary) -> Vector2i:
 var stop=stop_scene(level)
 if not stop.is_empty():
  for scene in level.get("site_scenes",[]):
   if scene.id==stop:return Vector2i(scene.position[0],scene.position[1])
 return Vector2i(-1,-1)

static func points(flood: Dictionary) -> Array[Vector2i]:
 var tiles: Array[Vector2i]=[]
 for pair in flood.tiles:tiles.append(Vector2i(pair[0],pair[1]))
 return tiles

static func known_points(game) -> Array[Vector2i]:
 var tiles=points(game.info().flood)
 if is_ink(game.info()) and game.Fog.active(game):
  var sight=game.Fog.sight(game)
  tiles.assign(tiles.filter(func(tile):return sight.has(tile)))
 return tiles

static func add_alternate_opening(level: Dictionary,beat: Dictionary,token: String):
 level.opening_hazard={"first":int(beat.hazard_turn),"token":token,"seen":beat.seen}

static func first_phase(game,level: Dictionary) -> int:
 var opening=level.get("opening_hazard",{})
 if not opening.is_empty() and (opening.token in game.story_seen)==opening.seen:return opening.first
 return int(level.flood.first)

static func next_surge(flood: Dictionary,turn: int,first=0) -> int:
 if first==0:first=int(flood.first)
 if turn<=first:return first
 return turn+posmod(first-turn,int(flood.interval))

static func due_phase(game) -> int:
 var level: Dictionary=game.info()
 return next_surge(level.flood,game.turn,first_phase(game,level))

static func forecast(game) -> String:
 var due=due_phase(game)
 var timing="this enemy phase" if due==game.turn else "enemy phase %d"%due
 return warning_name(game.info())+" after "+timing

static func imminent(game) -> bool:
 return active(game) and due_phase(game)==game.turn

static func damage(unit: Dictionary,flood: Dictionary) -> int:
 return mini(int(flood.damage),maxi(0,int(unit.hp)-1)) if unit.get("carried_by","").is_empty() and not unit.get("airborne",false) else 0

static func can_drift(game,unit: Dictionary) -> bool:
 return unit.hp>0 and not unit.get("airborne",false) and unit.get("carried_by","").is_empty() and not game.Press.part(unit)

static func risk(game,unit: Dictionary) -> Dictionary:
 var costs={}
 if imminent(game):
  var cost=.4*damage(unit,game.info().flood)
  var step=current(game.info())
  var can_move=step!=Vector2i.ZERO and can_drift(game,unit)
  for tile in points(game.info().flood):
   var drift=can_move and game.travel_cost(unit,game.terrain(tile+step))>0
   costs[tile]=cost+(1.4 if drift else 0.0)
 return costs

static func drift_plan(game,tiles: Array[Vector2i],step: Vector2i,visible=null) -> Array:
 if step==Vector2i.ZERO:return []
 var counts={}
 var candidates=[]
 var wet={}
 for tile in tiles:wet[tile]=true
 for unit in game.units:
  if not unit.get("carried_by","").is_empty() or (unit.hp<=0 and not game.DeathDoor.downed(unit)):continue
  var spot: Vector2i=game.pos(unit)
  if visible!=null and not visible.has(spot):continue
  counts[spot]=counts.get(spot,0)+1
  if wet.has(spot) and can_drift(game,unit):candidates.append(unit)
 for escort in game.Civilians.outside_shelter(game):
  var spot=game.Civilians.position(game,escort)
  if visible!=null and not visible.has(spot):continue
  counts[spot]=counts.get(spot,0)+1
 # A clear landing opens space for the upstream fighter. Each move is
 # based on the initial occupants, so no fighter drifts twice.
 candidates.sort_custom(func(a,b):
  var first: Vector2i=game.pos(a)
  var second: Vector2i=game.pos(b)
  return (first.x-second.x)*step.x+(first.y-second.y)*step.y>0)
 var shifts=[]
 for fighter in candidates:
  var origin: Vector2i=game.pos(fighter)
  var landing=origin+step
  if visible!=null and not visible.has(landing):continue
  if counts.get(landing,0)>0 or game.travel_cost(fighter,game.terrain(landing))<=0:continue
  counts[origin]-=1
  counts[landing]=1
  shifts.append({"unit":fighter,"from":origin,"to":landing})
 return shifts

static func forecast_landings(game) -> Array:
 if not imminent(game):return []
 var step=current(game.info())
 if step==Vector2i.ZERO:return []
 var visible=game.Fog.sight(game) if game.Fog.active(game) else null
 return drift_plan(game,points(game.info().flood),step,visible).filter(func(shift):return shift.unit.team=="player")

static func drift(game,tiles: Array[Vector2i],step: Vector2i) -> Array:
 var shifts=[]
 for move in drift_plan(game,tiles,step):
  var fighter=move.unit
  fighter.x=move.to.x;fighter.y=move.to.y
  game.DeathDoor.synchronize(game,fighter)
  shifts.append({"id":fighter.id,"from":move.from,"to":move.to})
 return shifts

static func apply(game) -> Dictionary:
 if game.phase!="enemy" or not imminent(game):return {}
 var flood=game.info().flood
 var tiles=points(flood);var losses={}
 for unit in game.units:
  if game.pos(unit) not in tiles:continue
  var harm=damage(unit,flood)
  if harm>0:
   unit.hp-=harm;losses[unit.id]=harm
 var shifts=drift(game,tiles,current(game.info()))
 return {"tiles":tiles,"losses":losses,"shifts":shifts}
