extends RefCounted
## A recruit left out of the starting formation can come through a marked landing.
const LIMIT=4
const OCCUPIED="Landing occupied"
const IMPASSABLE="Landing impassable"

static func pending(game) -> Array:
 if not game.trials.flags.ally_reserves or game.completed:return []
 var company=game.available()
 var sent=game.units+game.evacuated
 var result=[]
 for order in game.info().get("ally_reserves",[]):
  if order.recruit in game.deployed or sent.any(func(unit):return unit.id==order.recruit):continue
  for recruit in company:
   if recruit.id!=order.recruit or game.Fatigue.resting(game,recruit):continue
   result.append({"recruit":recruit,"order":order,"tile":game.Winch.point(order.position)})
   break
 return result

static func signal_ready(game,order: Dictionary) -> bool:
 return order.get("signal","").is_empty() or game.site_scene_token({"id":order.signal}) in game.story_seen

static func landing_occupants(game) -> Dictionary:
 var occupied=game.occupied_tiles()
 for site in game.Civilians.active(game):
  var tile=game.Civilians.position(game,site)
  if not occupied.has(tile):occupied[tile]={"name":site.escort.name}
 return occupied

static func landing_issue(game,tile: Vector2i,occupied: Dictionary) -> String:
 if game.terrain_profile(tile).move<=0:return IMPASSABLE
 if occupied.has(tile):return OCCUPIED
 return ""

static func arrive(game) -> Array:
 var orders=pending(game)
 if orders.is_empty() or game.result()!="":return []
 var result=[]
 var occupied=landing_occupants(game)
 for entry in orders:
  if game.units.size()+game.evacuated.size()>=64:break
  if game.turn<int(entry.order.turn) or not signal_ready(game,entry.order):continue
  if not landing_issue(game,entry.tile,occupied).is_empty():continue
  var unit=game.battle_copy(entry.recruit,entry.tile)
  game.trials.prepare_player(game,unit)
  game.units.append(unit);occupied[entry.tile]=true
  result.append(unit)
 return result

static func status(game,entry: Dictionary) -> String:
 if not signal_ready(game,entry.order):return "Awaiting signal"
 if game.Fog.known(game,entry.tile):
  var issue=landing_issue(game,entry.tile,landing_occupants(game))
  if not issue.is_empty():return issue
 if game.turn>=int(entry.order.turn):return "Next clear phase"
 return "Player phase %d"%int(entry.order.turn)
