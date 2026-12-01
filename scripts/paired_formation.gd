extends RefCounted
## Only the lead occupies a grid cell. A healthy partner shares movement
## and lends a class stat until the pair separates or the lead falls.
const CLASS_STATS={"Knight":"DEF","Warden":"RES","Arcanist":"RES","Rider":"SPD","Duelist":"SPD","Ranger":"SPD","Vanguard":"ATK","Corsair":"ATK"}

static func can_join(game,unit: Dictionary,lead: Dictionary) -> bool:
 return game.trials.flags.pair_up and game.can_act(unit) and unit.team=="player" and lead.team==unit.team and lead.hp>0 and lead.get("carried_by","").is_empty() and game.distance(unit,lead)==1 and game.DeathDoor.passenger(game,unit)==null and game.DeathDoor.passenger(game,lead)==null and not game.Courier.carrying(game,unit)

static func join(game,unit: Dictionary,lead: Dictionary) -> bool:
 if not can_join(game,unit,lead):return false
 unit.carried_by=lead.id;unit.paired=true;unit.acted=true
 unit.erase("move_origin");lead.erase("move_origin")
 game.DeathDoor.synchronize(game,lead)
 return true

static func partner(game,lead: Dictionary):
 if lead.get("team","")!="player" or not lead.has("id"):return null
 var unit=game.DeathDoor.passenger(game,lead)
 return unit if unit!=null and unit.get("paired",false) else null

static func bonus(game,lead: Dictionary,stat: String) -> int:
 if not game.trials.flags.pair_up:return 0
 var unit=partner(game,lead)
 return 2 if unit!=null and CLASS_STATS.get(unit.job,"")==stat else 0

static func ready_guard(game,lead: Dictionary):
 if not game.trials.flags.partner_guard or not game.trials.flags.pair_up:return null
 var unit=partner(game,lead)
 return unit if unit!=null and unit.get("braced",false) else null

static func brace(game,lead: Dictionary) -> bool:
 if not game.can_act(lead) or not game.trials.flags.partner_guard or not game.trials.flags.pair_up:return false
 var unit=partner(game,lead)
 if unit==null or unit.get("braced",false):return false
 unit.braced=true;lead.acted=true
 game.supports.earn(game,lead)
 return true

static func switch_lead(game,lead: Dictionary) -> bool:
 var next=partner(game,lead)
 if next==null or not game.can_act(lead) or not game.trials.flags.pair_up:return false
 if game.travel_cost(next,game.terrain(game.pos(lead)))==0:return false
 next.erase("carried_by");next.erase("paired");next.erase("braced")
 lead.paired=true;lead.carried_by=next.id
 for unit in [next,lead]:
  unit.acted=true;unit.moved=true;unit.erase("move_origin")
 if game.Courier.carrying(game,lead):game.dispatch={"carrier":next.id}
 return true
