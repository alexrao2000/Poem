extends RefCounted
## A neighbor can join an attack from their own square or the lead fighter's range.
static func partner_shot(game,lead: Dictionary,foe: Dictionary) -> Dictionary:
 if not game.trials.flags.support_strikes or lead.team!=game.phase or lead.acted or not game.can_attack(lead,foe):return {}
 if not lead.get("carried_by","").is_empty() or game.DeathDoor.passenger(game,lead)!=null:return {}
 var best={};var best_score=-1
 for helper in game.living(lead.team):
  if game.Press.part(helper) or game.reserve_waiting(helper) or helper.id==lead.id or helper.weapon=="staff" or helper.get("assisted_strike",false) or game.distance(lead,helper)!=1 or game.DeathDoor.passenger(game,helper)!=null:continue
  var distance=game.distance(helper,foe)
  if not game.in_weapon_range(helper,distance):distance=game.distance(lead,foe)
  if not game.in_weapon_range(helper,distance):continue
  var form=game.forecast(helper,foe,false,false,false,false,distance,0)
  if form.has("backfire"):continue
  var hit=int(form.hit)+(game.Skills.LONG_SIGHT_HIT_PENALTY if form.has("long_sight") else 0)
  var damage=maxi(1,int(form.damage)/2);var score=damage*hit
  if score<=best_score:continue
  best_score=score
  best={"id":helper.id,"name":helper.name,"team":helper.team,"range":distance,"damage":damage,"hit":hit,"crit":0}
  if form.get("cast_cost",0)>0:best.cast_cost=form.cast_cost
  if form.get("venom",false):best.venom=true
  if form.has("edge_spell"):best.edge_spell=form.edge_spell
  if form.get("far_guard",false):best.far_guard=true
  if form.has("ward_protection"):
   var blocked=maxi(1,(int(form.damage)+int(form.ward_protection))/2)-damage
   if blocked>0:best.ward_protection=blocked
 return best

static func resolve(game,shot: Dictionary,defender: Dictionary) -> Dictionary:
 var helper=game.units.filter(func(unit):return unit.id==shot.id)[0]
 var event=game.strike(helper,defender,shot)
 helper.assisted_strike=true
 event.support_strike=true;event.support_name=helper.name;event.support_range=shot.range
 game.supports.earn(game,helper)
 if helper.team=="player":game.award_xp(helper,10)
 return event
