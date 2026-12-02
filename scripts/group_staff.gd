extends RefCounted
## A short blessing covers injured allies who are still standing.
const ITEM="commons_staff"
const ART="Gather light"
const RADIUS=3
const USES=2

static func forecast(game,caster: Dictionary) -> Array:
 if not game.trials.flags.staff_arts or caster.team!="player" or caster.weapon!="staff" or caster not in game.units:return []
 if not game.can_act(caster) or game.Conditions.muted(game,caster) or game.item_for(caster).id!=ITEM or not game.Wear.usable(game,caster,USES):return []
 var power=ceili(game.healing_power(caster)*.5)
 var rows=[]
 for ally in game.living(caster.team):
  if ally.id==caster.id or ally.hp>=ally.max_hp or game.distance(caster,ally)>RADIUS:continue
  rows.append({"unit":ally,"before":int(ally.hp),"after":mini(int(ally.hp)+power,int(ally.max_hp))})
 return rows

static func cast(game,caster: Dictionary) -> Array:
 var rows=forecast(game,caster)
 if rows.is_empty():return []
 for row in rows:row.unit.hp=row.after
 caster.acted=true
 game.Wear.spend(game,caster,USES);game.Workshop.practice(game,caster);game.Fatigue.exert(game,caster,2)
 game.award_xp(caster,30);game.supports.earn(game,caster)
 return rows
