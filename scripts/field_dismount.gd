extends RefCounted
## A Rider can spend an action changing stance. The horse stays with the unit
## across movement and saves. Each fresh deployment starts mounted.
const MOVEMENT_LOSS=2
const INDOOR_STANCE="dismounted_indoors"

static func restricted(game) -> bool:
 return game.trials.flags.indoor_dismount and game.info().get("force_dismount",false) and game.info().get("presentation","")!="valley_table"

static func clear_indoor_stance(unit: Dictionary):
 if unit.has(INDOOR_STANCE):
  unit.erase(INDOOR_STANCE)
  unit.erase("dismounted")

static func apply_field(unit: Dictionary,require_footing: bool):
 if not require_footing:
  clear_indoor_stance(unit)
  return
 if unit.get("team","") not in ["player","enemy"] or not mounted(unit) or unit.get("airborne",false):return
 unit.dismounted=true
 unit[INDOOR_STANCE]=true
 unit.erase("ride_cost")
 unit.erase("canto_steps")

static func refresh_field(game):
 var require_footing=restricted(game)
 for unit in game.units+game.evacuated:apply_field(unit,require_footing)
 for wave in game.enemy_waves:apply_field(wave.unit,require_footing)

static func mounted(unit: Dictionary) -> bool:
 return unit.get("job","")=="Rider" and not unit.get("dismounted",false)

static func can_change(game,unit: Dictionary) -> bool:
 if unit.get("job","")!="Rider" or unit.get("team","")!="player" or unit.get("airborne",false) or restricted(game):return false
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
 var indoor=unit.get(INDOOR_STANCE,false)
 if unit.has(INDOOR_STANCE) and (not indoor is bool or not indoor or not unit.get("dismounted",false)):return false
 if not unit.has("dismounted"):return true
 if unit.get("team","")!="player" and (not indoor or unit.get("team","")!="enemy"):return false
 return in_battle and unit.dismounted is bool and unit.dismounted and unit.get("job","")=="Rider" and not unit.get("airborne",false) and not unit.has("ride_cost") and not unit.has("canto_steps")
