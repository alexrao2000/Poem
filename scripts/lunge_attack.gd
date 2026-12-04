extends RefCounted
## A melee exchange resolves on its original squares. Only surviving fighters
## trade places, and their passengers and orders travel with them.

const WEAPONS=["sword","lance","axe"]
const FieldAssists=preload("res://scripts/field_assists.gd")

static func available(game,actor: Dictionary,foe: Dictionary) -> bool:
 if not game.trials.flags.lunge or actor==foe or actor.team==foe.team or actor.weapon not in WEAPONS:return false
 if not game.can_act(actor) or not game.can_attack(actor,foe) or game.distance(actor,foe)!=1:return false
 var from=game.pos(actor);var to=game.pos(foe)
 if game.occupants(from)!=[actor] or game.occupants(to)!=[foe]:return false
 for unit in [actor,foe]:
  if unit.get("boss",false) or unit.has("press_role") or unit.get("pinned",false) or game.Conditions.immobile(game,unit):return false
 return game.travel_cost(actor,game.terrain(to))>0 and game.travel_cost(foe,game.terrain(from))>0

static func enemy_wants(game,actor: Dictionary,foe: Dictionary) -> bool:
 if not enemy_may_lunge(game,actor) or foe.team!="player" or not available(game,actor,foe):return false
 var from=game.pos(actor);var to=game.pos(foe)
 if game.is_defense_tile(to) and not game.is_defense_tile(from):return true
 var old_footing=game.defensive_terrain(actor,from)
 var new_footing=game.defensive_terrain(actor,to)
 return new_footing.cover>old_footing.cover or game.high_ground(to) and not game.high_ground(from)

static func enemy_may_lunge(game,unit: Dictionary) -> bool:
 return game.trials.flags.lunge and unit.team=="enemy" and unit.get("ai","") in ["pursue","sentry"] and unit.weapon in WEAPONS and not unit.get("boss",false) and not unit.has("press_role") and game.in_weapon_range(unit,1)

static func exchange(game,actor: Dictionary,foe: Dictionary,events: Array) -> Dictionary:
 if actor.hp<=0 or foe.hp<=0:return {}
 if not events.any(func(event):return event.actor==actor.id and event.target==foe.id and event.damage>0):return {}
 var from=game.pos(actor);var to=game.pos(foe)
 if game.occupants(from)!=[actor] or game.occupants(to)!=[foe]:return {}
 FieldAssists.place(game,actor,to)
 FieldAssists.place(game,foe,from)
 for unit in [actor,foe]:
  unit.moved=true
  unit.erase("canto_steps")
 return {actor.id:from,foe.id:to}
