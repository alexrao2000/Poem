extends RefCounted
## Each deliberate attack replaces the entire initiating strike sequence.
const FieldAssists=preload("res://scripts/field_assists.gd")
const Workshop=preload("res://scripts/weapon_workshop.gd")
const NO_LANDING=Vector2i(-1,-1)
const DRIVE_BACK={"name":"Drive Back","cost":4,"might":2,"hit":10,"crit":0,"drive_back":true}
const DISARM={"name":"Disarming Blow","cost":4,"might":0,"hit":15,"crit":0,"disarm":true}
const PINNING_SHOT={"name":"Pinning Shot","cost":4,"might":-1,"hit":15,"crit":0,"pin":true}
const CHECK_BLADE={"name":"Check the Blade","cost":2,"might":0,"hit":12,"crit":0,"spare":true}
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
 elif unit.team!="player":return {}
 var weapon_art=game.item_for(unit).get("combat_art","")
 if weapon_art=="disarm" and game.trials.flags.disarming_blows:return DISARM
 if unit.team=="player":
  if not game.trials.flags.combat_arts:return {}
  if weapon_art=="drive_back":return DRIVE_BACK
  if weapon_art=="pinning_shot":return PINNING_SHOT
  if weapon_art=="check_blade" and game.trials.flags.surrender:return CHECK_BLADE
 return FORMS.get(unit.weapon,{})

static func ready(game,unit: Dictionary,foe: Dictionary={}) -> bool:
 var form=for_unit(game,unit)
 if form.get("spare",false) and not foe.is_empty() and (not game.Surrender.eligible(foe) or foe.hp<2):return false
 return not form.is_empty() and Workshop.rank(unit)>=required_rank(game,unit,form) and game.can_act(unit) and unit.hp>form.cost+game.casting_cost(game.item_for(unit)) and game.Wear.usable(game,unit) and not game.Conditions.disarmed(game,unit)

static func required_rank(game,unit: Dictionary,form: Dictionary) -> int:
 if not game.trials.flags.art_training or unit.team!="player" or form.is_empty():return 0
 return 1 if form==FORMS.get(unit.weapon,{}) else 2

static func drive_landing(game,actor: Dictionary,foe: Dictionary) -> Vector2i:
 if actor.hp<=0 or foe.hp<=0 or actor.team!="player" or foe.team!="enemy" or game.distance(actor,foe)!=1:return NO_LANDING
 if foe.get("boss",false) or foe.has("press_role") or foe.get("pinned",false) or foe.get("airborne",false) or game.Conditions.immobile(game,foe):return NO_LANDING
 var from: Vector2i=game.pos(foe)
 var landing: Vector2i=from*2-game.pos(actor)
 if game.occupants(from)!=[foe] or not game.Fog.known(game,landing) or game.travel_cost(foe,game.terrain(landing))<=0:return NO_LANDING
 if not game.occupants(landing).is_empty() or game.Civilians.outside_shelter(game).any(func(site):return game.Civilians.position(game,site)==landing):return NO_LANDING
 return landing

static func displace(game,actor: Dictionary,foe: Dictionary,landing: Vector2i,events: Array) -> Dictionary:
 if landing==NO_LANDING or landing!=drive_landing(game,actor,foe):return {}
 if not events.any(func(event):return event.actor==actor.id and event.target==foe.id and event.damage>0):return {}
 var from: Vector2i=game.pos(foe)
 FieldAssists.place(game,foe,landing)
 return {"id":foe.id,"from":from,"to":landing}
