extends RefCounted
## A Rider can spend an action changing stance. The horse stays with the unit
## across movement and saves. Each fresh deployment starts mounted.
const MOVEMENT_LOSS=2

static func mounted(unit: Dictionary) -> bool:
 return unit.get("job","")=="Rider" and not unit.get("dismounted",false)

static func can_change(game,unit: Dictionary) -> bool:
 if unit.get("job","")!="Rider" or unit.get("team","")!="player" or unit.get("airborne",false):return false
 if not game.trials.flags.dismount and not unit.get("dismounted",false):return false
 return unit in game.units and game.can_act(unit) and game.DeathDoor.passenger(game,unit)==null

static func change(game,unit: Dictionary) -> bool:
 if not can_change(game,unit):return false
 if mounted(unit):unit.dismounted=true
 else:unit.erase("dismounted")
 unit.erase("ride_cost");unit.erase("canto_steps")
 unit.acted=true
 return true

static func valid(unit: Dictionary,in_battle: bool) -> bool:
 if not unit.has("dismounted"):return true
 return in_battle and unit.dismounted is bool and unit.dismounted and unit.get("job","")=="Rider" and unit.get("team","")=="player" and not unit.get("airborne",false) and not unit.has("ride_cost") and not unit.has("canto_steps")
