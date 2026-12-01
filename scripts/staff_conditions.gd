extends RefCounted
const FORMS={"beacon_staff":"Silence","vigil_staff":"Freeze","mend_staff":"Restore"}
const HELP={
 "Silence":"Silence an enemy caster within three tiles. Their spells and staff commands return after their next friendly phase.",
 "Freeze":"Root an enemy within two tiles until their next friendly phase ends. They can still fight from their square.",
 "Restore":"Remove both Silence and Freeze from an ally within two tiles, even at full health.",
}
static func has(game,unit: Dictionary,condition: String) -> bool:
 return game.trials.flags.status_staves and unit.get(condition,false)

static func muted(game,unit: Dictionary) -> bool:
 return has(game,unit,"silenced") and unit.weapon in ["magic","staff"]

static func clear(unit: Dictionary):
 unit.erase("frozen");unit.erase("silenced")

static func can_cast(game,actor: Dictionary,recipient: Dictionary,art: String) -> bool:
 if not game.trials.flags.status_staves or art not in HELP or not game.can_act(actor) or muted(game,actor) or not game.Wear.usable(game,actor):return false
 if game.Press.part(recipient) or recipient.hp<=0 or recipient.id==actor.id or not recipient.get("carried_by","").is_empty():return false
 var distance=game.distance(actor,recipient)
 if distance<1 or distance>(3 if art=="Silence" else 2):return false
 if art=="Restore":return actor.team==recipient.team and (has(game,recipient,"frozen") or has(game,recipient,"silenced"))
 if actor.team==recipient.team or (actor.team=="player" and not game.Fog.known(game,game.pos(recipient))):return false
 if art=="Freeze":return not has(game,recipient,"frozen")
 return recipient.weapon in ["magic","staff"] and not has(game,recipient,"silenced")

static func apply(recipient: Dictionary,art: String):
 match art:
  "Silence":recipient.silenced=true
  "Freeze":recipient.frozen=true;recipient.erase("canto_steps");recipient.erase("move_origin")
  "Restore":clear(recipient)

static func valid(unit: Dictionary,in_battle: bool) -> bool:
 for key in ["silenced","frozen"]:
  if unit.has(key) and (not in_battle or not unit[key] is bool or not unit[key]):return false
 return true
