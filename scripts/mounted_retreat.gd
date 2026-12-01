extends RefCounted
## A mounted attacker can spend unused movement once after a player-initiated
## exchange. Movement already spent includes terrain costs and traveling allies.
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
 return game.phase=="player" and game.trials.flags.canto and rider.team=="player" and Riding.mounted(rider) and rider.hp>0 and rider.acted and rider.get("carried_by","").is_empty() and rider.get("canto_steps",0)>0

static func destinations(game,rider: Dictionary) -> Dictionary:
 if not eligible(game,rider):return {}
 var costs=game.reachable(rider,null,mini(rider.canto_steps,game.movement_allowance(rider)))
 for point in costs.keys():
  if point!=game.pos(rider) and game.at(point)!=null:costs.erase(point)
 return costs

static func finish(game,rider: Dictionary,tile: Vector2i) -> bool:
 if not destinations(game,rider).has(tile):return false
 rider.x=tile.x;rider.y=tile.y;rider.moved=true;rider.erase("move_origin");rider.erase("canto_steps")
 game.DeathDoor.synchronize(game,rider)
 return true
