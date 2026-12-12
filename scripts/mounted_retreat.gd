extends RefCounted
## A mounted attacker can spend unused movement once after initiating an
## exchange. Terrain costs count on both legs.
const Riding=preload("res://scripts/field_dismount.gd")

static func budget_after_attack(game,rider: Dictionary):
 if not game.trials.flags.canto or game.phase!="player" or rider.team!="player" or not Riding.mounted(rider) or rider.hp<=0 or not rider.get("carried_by","").is_empty():return
 var allowance=game.movement_allowance(rider)
 # Older saves have no receipt for the movement leading to this attack.
 var paid=int(rider.get("ride_cost",allowance if rider.get("moved",false) else 0))
 if paid>=allowance:return
 rider.canto_steps=allowance-paid
 if destinations(game,rider).size()<=1:rider.erase("canto_steps")

static func eligible(game,rider: Dictionary) -> bool:
 return game.phase=="player" and game.trials.flags.canto and rider.team=="player" and Riding.mounted(rider) and rider.hp>0 and rider.acted and rider.get("carried_by","").is_empty() and remaining_budget(game,rider)>0

static func remaining_budget(game,rider: Dictionary) -> int:
 var budget=int(rider.get("canto_steps",0))
 if budget>0 and game.wounded_movement_loss(rider)>0:
  budget=mini(budget,maxi(0,game.movement_allowance(rider)-int(rider.get("ride_cost",0))))
 return budget

static func destinations(game,rider: Dictionary) -> Dictionary:
 if not eligible(game,rider):return {}
 return free_destinations(game,rider,remaining_budget(game,rider))

static func free_destinations(game,rider: Dictionary,budget: int) -> Dictionary:
 var costs=game.reachable(rider,null,mini(budget,game.movement_allowance(rider)))
 for point in costs.keys():
  if point!=game.pos(rider) and game.at(point)!=null:costs.erase(point)
 return costs

static func finish(game,rider: Dictionary,tile: Vector2i) -> bool:
 if not destinations(game,rider).has(tile):return false
 if game.Fog.active(game) and game.checks_guard_lines(rider):
  var occupied=game.occupied_tiles()
  var lines=game.guard_lines(rider,occupied)
  var path=game.movement_path(rider,tile)
  for index in range(1,path.size()-1):
   if not lines.has(path[index]):continue
   while index>0 and occupied.has(path[index]):index-=1
   tile=path[index]
   break
 ride_to(game,rider,tile)
 return true

static func ride_to(game,rider: Dictionary,tile: Vector2i):
 rider.x=tile.x;rider.y=tile.y;rider.moved=true;rider.erase("move_origin");rider.erase("canto_steps")
 game.DeathDoor.synchronize(game,rider)

static func enemy_budget(game,rider: Dictionary,attack_from: Vector2i) -> int:
 if game.phase!="enemy" or not enemy_can_retreat(game,rider) or rider.get("moved",false) or game.Conditions.has(game,rider,"disoriented"):return 0
 var allowance=game.movement_allowance(rider)
 if attack_from!=game.pos(rider) and game.visible_guard_lines(rider).has(attack_from):return 0
 return allowance if attack_from==game.pos(rider) else allowance-int(game.reachable(rider).get(attack_from,allowance))

static func enemy_can_retreat(game,rider: Dictionary) -> bool:
 return game.trials.flags.enemy_canto and rider.team=="enemy" and Riding.mounted(rider) and not rider.get("boss",false) and rider.get("ai","") in ["pursue","sentry"]
