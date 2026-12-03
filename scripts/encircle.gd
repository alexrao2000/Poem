extends RefCounted

const NAME="Encircle"
const DAMAGE=6
const WEAPONS=["sword","lance","axe"]
const SIDES=[Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT]

static func ready(game,unit: Dictionary) -> bool:
 return unit.team=="player" and unit.weapon in WEAPONS and not unit.get("airborne",false) and game.can_act(unit) and game.in_weapon_range(unit,1)

static func flankers(game,lead: Dictionary,target: Dictionary) -> Array:
 if not game.trials.flags.encircle or target.team!="enemy" or game.Press.part(target) or target.get("airborne",false):return []
 if not ready(game,lead) or game.distance(lead,target)!=1 or not game.can_attack(lead,target):return []
 var helpers=[]
 for side in SIDES:
  var ally=game.at(game.pos(target)+side)
  if ally==null or ally.id==lead.id or not ready(game,ally):continue
  helpers.append(ally)
  if helpers.size()==2:return helpers
 return []

static func prepare(form: Dictionary,helpers: Array):
 form.merge({"damage":int(form.damage)+DAMAGE,"hit":100,"crit":0,"opening_hits":1,"followup_hits":0,"hit_count":1,"double":false},true)
 if form.first_guard:form.break_on_hit=false
 form.encircle=helpers.map(func(unit):return {"id":unit.id,"name":unit.name})
