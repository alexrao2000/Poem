extends RefCounted
## Orders apply to nearby standing allies through the following enemy phase.

const DISTANCE=2
const BY_CLASS={"Vanguard":"ranks","Ranger":"sight","Warden":"ward"}
const ORDERS={
 "ranks":{"name":"Close ranks","stat":"DEF","amount":2,"color":Color("d6b872")},
 "sight":{"name":"Sight the line","stat":"HIT","amount":12,"color":Color("8ad3b9")},
 "ward":{"name":"Ward in step","stat":"RES","amount":3,"color":Color("b3b9ef")},
}

static func for_unit(game,actor: Dictionary) -> Dictionary:
 if not game.trials.flags.field_rallies or actor.get("team","")!="player":return {}
 return ORDERS.get(BY_CLASS.get(actor.job,""),{})

static func targets(game,actor: Dictionary) -> Array:
 var order=for_unit(game,actor)
 if order.is_empty() or actor not in game.units or not game.can_act(actor):return []
 return game.living("player").filter(func(ally):
  var reach=game.distance(actor,ally)
  return reach>=1 and reach<=DISTANCE and ally.get("carried_by","").is_empty() and not ally.has("field_rally") \
   and (order.stat!="HIT" or ally.weapon!="staff"))

static func issue(game,actor: Dictionary) -> Array:
 var recipients=targets(game,actor)
 if recipients.is_empty() or not game.wait_unit(actor):return []
 for ally in recipients:ally.field_rally=BY_CLASS[actor.job]
 game.supports.earn(game,actor)
 return recipients

static func active_order(game,unit: Dictionary) -> Dictionary:
 return ORDERS.get(unit.get("field_rally",""),{}) if game.trials.flags.field_rallies else {}

static func bonus(game,unit: Dictionary,stat: String) -> int:
 var order=active_order(game,unit)
 return int(order.amount) if order.get("stat") == stat else 0

static func valid(unit: Dictionary,in_battle: bool) -> bool:
 if not unit.has("field_rally"):return true
 return in_battle and unit.get("team")=="player" and unit.field_rally is String and ORDERS.has(unit.field_rally)
