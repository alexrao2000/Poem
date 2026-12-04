extends RefCounted
## A recruit left out of the starting formation can come through a marked landing.
const LIMIT=4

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

static func arrive(game) -> Array:
 var orders=pending(game)
 if orders.is_empty() or game.result()!="":return []
 var result=[]
 var occupied=game.occupied_tiles()
 for site in game.Civilians.active(game):occupied[game.Civilians.position(game,site)]=true
 for entry in orders:
  if game.units.size()+game.evacuated.size()>=64:break
  if game.turn<int(entry.order.turn) or not signal_ready(game,entry.order):continue
  if occupied.has(entry.tile) or game.terrain_profile(entry.tile).move<=0:continue
  var unit=game.battle_copy(entry.recruit,entry.tile)
  game.trials.prepare_player(game,unit)
  game.units.append(unit);occupied[entry.tile]=true
  result.append(unit)
 return result

static func status(game,entry: Dictionary) -> String:
 if not signal_ready(game,entry.order):return "Awaiting signal"
 if game.turn>=int(entry.order.turn):return "Next clear phase"
 return "Player phase %d"%int(entry.order.turn)
