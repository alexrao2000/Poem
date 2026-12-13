extends RefCounted
# A downed recruit occupies a tile but cannot act, counter or be attacked.
# The campaign sets how many player-phase endings remain. Carrying pauses it,
# staff healing revives them spent, and dropping requires a free adjacent tile.
const DEFAULT_RESCUE_WINDOW=2
const MAX_RESCUE_WINDOW=4
const BASE_CARRY_COST=2
const STABILIZED="stabilized"

static func downed(unit: Dictionary) -> bool:
 return unit.get("downed",false)

static func fall(game,unit: Dictionary):
 if unit.team=="enemy":
  release_passenger(game,unit)
  return
 if unit.team!="player" or game.Paper.is_runner(unit):return
 game.FieldGuard.clear(game,unit)
 if unit.get("paired",false):unit.erase("paired");unit.erase("braced");unit.erase("guard_marks");unit.erase("carried_by")
 game.Courier.drop_on_fall(game,unit)
 release_passenger(game,unit)
 if not game.death_door:return
 unit.erase(STABILIZED)
 unit.downed=true;unit.bleed_turns=game.rescue_window;unit.acted=true

static func passenger(game,carrier: Dictionary):
 for unit in game.units:
  if unit.get("carried_by","")==carrier.id:return unit
 return null

static func carry_cost(game,carrier: Dictionary,patient) -> int:
 if patient==null or patient.get("paired",false):return 0
 if not game.trials.flags.rescue_load:return BASE_CARRY_COST
 return BASE_CARRY_COST+int(patient.job=="Knight")-int(game.Riding.mounted(carrier))

static func release_passenger(game,carrier: Dictionary):
 var unit=passenger(game,carrier)
 if unit!=null:
  if unit.get("paired",false):unit.erase("paired");unit.erase("braced");unit.erase("guard_marks");unit.acted=true
  unit.erase("carried_by");unit.x=carrier.x;unit.y=carrier.y
  var free=drop_positions(game,carrier,unit)
  if not free.is_empty():unit.x=free[0].x;unit.y=free[0].y

static func can_rescue(game,carrier: Dictionary,unit: Dictionary) -> bool:
 return not game.Paper.is_runner(carrier) and game.can_act(carrier) and carrier.team=="player" and downed(unit) and unit.get("carried_by","").is_empty() and carrier.id!=unit.id and game.distance(carrier,unit)<=1 and passenger(game,carrier)==null

static func rescue(game,carrier: Dictionary,unit: Dictionary) -> bool:
 if not can_rescue(game,carrier,unit):return false
 unit.carried_by=carrier.id;unit.x=carrier.x;unit.y=carrier.y;carrier.acted=true
 return true

static func can_stabilize(game,helper: Dictionary,patient: Dictionary) -> bool:
 return game.trials.flags.field_stabilize and helper.get("potions",0)>0 and can_rescue(game,helper,patient) and patient.bleed_turns==1 and not patient.get(STABILIZED,false)

static func stabilize(game,helper: Dictionary,patient: Dictionary) -> bool:
 if not can_stabilize(game,helper,patient):return false
 helper.potions-=1
 helper.acted=true
 patient.bleed_turns+=1
 patient[STABILIZED]=true
 return true

static func drop_positions(game,carrier: Dictionary,landing=null) -> Array:
 if landing==null:landing=passenger(game,carrier)
 if landing==null:landing=carrier
 var positions=[]
 for direction in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
  var tile=game.pos(carrier)+direction
  if game.travel_cost(landing,game.terrain(tile))>0 and game.at(tile)==null:positions.append(tile)
 return positions

static func drop(game,carrier: Dictionary,tile: Vector2i) -> bool:
 var unit=passenger(game,carrier)
 if not game.can_act(carrier) or unit==null or tile not in drop_positions(game,carrier):return false
 if unit.get("paired",false):unit.erase("paired");unit.erase("braced");unit.erase("guard_marks");unit.acted=true;unit.erase("move_origin")
 unit.erase("carried_by");unit.x=tile.x;unit.y=tile.y;carrier.acted=true
 return true

static func synchronize(game,carrier: Dictionary):
 var unit=passenger(game,carrier)
 if unit!=null:unit.x=carrier.x;unit.y=carrier.y

static func revival_position(game,unit: Dictionary):
 var occupied=game.units.any(func(other):return other.id!=unit.id and other.hp>0 and other.get("carried_by","").is_empty() and game.pos(other)==game.pos(unit))
 if not occupied:return game.pos(unit)
 var free=drop_positions(game,unit)
 return null if free.is_empty() else free[0]

static func can_recover(game,unit: Dictionary) -> bool:
 return not downed(unit) or not unit.get("carried_by","").is_empty() or revival_position(game,unit)!=null

static func recover(game,unit: Dictionary):
 if not downed(unit):return
 var standing=revival_position(game,unit)
 if unit.get("carried_by","").is_empty():
  if standing==null:return
  unit.x=standing.x;unit.y=standing.y
 unit.erase("downed");unit.erase("bleed_turns");unit.erase(STABILIZED);unit.acted=true
 if not unit.get("carried_by","").is_empty():
  var free=drop_positions(game,unit)
  if not free.is_empty():unit.x=free[0].x;unit.y=free[0].y;unit.erase("carried_by")

static func end_player_phase(game):
 for unit in game.units:
  if not downed(unit) or not unit.get("carried_by","").is_empty():continue
  unit.bleed_turns-=1
  if unit.bleed_turns<=0:unit.erase("downed");unit.erase("bleed_turns");unit.erase(STABILIZED)

static func valid(unit: Dictionary,rescue_window=DEFAULT_RESCUE_WINDOW) -> bool:
 if unit.has("braced") and (not unit.braced is bool or not unit.braced or not unit.get("paired",false)):return false
 if unit.has("paired") and (not unit.paired is bool or not unit.paired or not unit.has("carried_by") or unit.get("hp",0)<=0):return false
 if unit.has("downed") and not unit.downed is bool:return false
 if unit.has(STABILIZED) and (not unit[STABILIZED] is bool or not unit[STABILIZED] or not downed(unit)):return false
 if unit.has("carried_by") and (not unit.carried_by is String or unit.carried_by.is_empty()):return false
 if downed(unit):
  var turns=unit.get("bleed_turns",0)
  if unit.get(STABILIZED,false):rescue_window=maxi(rescue_window,2)
  if not (turns is int or turns is float) or turns<1 or turns>rescue_window or turns!=int(turns):return false
  if unit.get("hp",-1)!=0 or unit.get("team","")!="player" or not unit.get("acted",false):return false
 elif unit.has("bleed_turns"):return false
 return true
