extends RefCounted
## Each deliberate attack replaces the entire initiating strike sequence.
const FORMS={
 "sword":{"name":"Slip the Guard","cost":3,"might":1,"hit":20,"crit":10},
 "lance":{"name":"Set the Point","cost":4,"might":4,"hit":15,"crit":0},
 "axe":{"name":"Split the Beam","cost":5,"might":7,"hit":-10,"crit":0},
 "bow":{"name":"Still the String","cost":3,"might":2,"hit":30,"crit":0},
 "magic":{"name":"Draw the Ember","cost":4,"might":4,"hit":0,"crit":10},
}

static func for_unit(game,unit: Dictionary) -> Dictionary:
 if unit.team=="enemy":
  if not game.trials.flags.commander_arts or not unit.get("boss",false):return {}
 elif unit.team!="player" or not game.trials.flags.combat_arts:return {}
 return FORMS.get(unit.weapon,{})

static func ready(game,unit: Dictionary) -> bool:
 var form=for_unit(game,unit)
 return not form.is_empty() and game.can_act(unit) and unit.hp>form.cost+game.casting_cost(game.item_for(unit)) and game.Wear.usable(game,unit)
