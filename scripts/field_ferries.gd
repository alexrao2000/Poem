extends RefCounted
## The boat has one berth at a time. Movement and docking commit together,
## before presentation, and use the chapter's ordinary event history.

const FIELD="ferry"
const MAX_SPAN=12

static func sites(level: Dictionary) -> Array:
 return level.get("site_scenes",[]).filter(func(site):return site.has(FIELD))

static func escort_sites(level: Dictionary) -> Array:
 return sites(level).filter(func(site):return site.ferry.get("escort",false))

static func available_sites(game,level: Dictionary) -> Array:
 if not game.trials.flags.field_ferries:return []
 return sites(level).filter(func(site):
  var launch=site.ferry.get("launch",{})
  return launch.is_empty() or (launch.token in game.story_seen)==launch.seen)

static func berths(site: Dictionary) -> Array[Vector2i]:
 return [point(site.position),point(site.ferry.other_berth)]

static func point(tile: Array) -> Vector2i:
 return Vector2i(tile[0],tile[1])

static func token(chapter: int,site: Dictionary) -> String:
 return "ferry_docked_%d_%s"%[chapter,site.id]

static func dock(game,site: Dictionary) -> Vector2i:
 return berths(site)[int(token(game.chapter,site) in game.story_seen)]

static func reset(game):
 for site in sites(game.info()):
  game.story_seen.erase(token(game.chapter,site))
  game.story_seen.erase(game.site_scene_token(site))

static func marks(game) -> Dictionary:
 var result={}
 if not game.trials.flags.field_ferries:return result
 var limited=game.Fog.active(game)
 var seen=game.Fog.sight(game) if limited else {}
 for site in available_sites(game,game.info()):
  var here=dock(game,site)
  for tile in berths(site):
   if not limited or seen.has(tile):result[tile]={"site":site,"moored":tile==here}
 return result

static func order(game,unit: Dictionary) -> Dictionary:
 if unit.team!="player" or unit not in game.units or not game.can_act(unit):return {}
 var origin=game.pos(unit)
 for site in available_sites(game,game.info()):
  var ends=berths(site)
  if origin not in ends:continue
  var other: Vector2i=ends[1-ends.find(origin)]
  var crossing=origin==dock(game,site)
  var reason=""
  if not game.Fog.known(game,other):reason="Scout the far berth first."
  elif crossing and (game.at(other)!=null or game.travel_cost(unit,game.terrain(other))<=0):reason="The far berth is blocked."
  return {"site":site,"from":origin,"to":other,"crossing":crossing,"reason":reason}
 return {}

static func boarders(game,trip: Dictionary) -> Array:
 if trip.is_empty() or not trip.crossing or not trip.site.ferry.get("escort",false):return []
 return game.Civilians.active(game).filter(func(site):
  var tile=game.Civilians.position(game,site)
  var offset: Vector2i=tile-trip.from
  return offset.abs().x+offset.abs().y<=1 and game.Fog.known(game,tile))

static func travel(game,unit: Dictionary,escort_id="") -> Dictionary:
 var trip=order(game,unit)
 if trip.is_empty() or not trip.reason.is_empty():return {}
 if not escort_id.is_empty():
  if game.Paper.is_runner(unit):return {}
  var candidates=boarders(game,trip)
  var index=candidates.find_custom(func(site):return site.id==escort_id)
  if index<0:return {}
  var passenger: Dictionary=candidates[index]
  trip.civilian=passenger
  trip.civilian_from=game.Civilians.position(game,passenger)
 if not game.wait_unit(unit):return {}
 var key=token(game.chapter,trip.site)
 var ends=berths(trip.site)
 var landing: Vector2i=trip.to if trip.crossing else trip.from
 if landing==ends[1]:game.story_seen.append(key)
 else:game.story_seen.erase(key)
 trip.first=false
 if trip.crossing:
  unit.x=landing.x;unit.y=landing.y;unit.moved=true
  unit.erase("move_origin");unit.erase("ride_cost")
  game.DeathDoor.synchronize(game,unit)
  if trip.has("civilian"):game.Civilians.ferry_to(game,trip.civilian,landing)
  var crossed=game.site_scene_token(trip.site)
  if not crossed in game.story_seen:
   game.story_seen.append(crossed)
   trip.first=true
 return trip
