extends RefCounted
## Departed units remain in the battle save for training, rescue and roster
## reconciliation, while the live board contains only people still on the road.

static func active(game) -> bool:
 return game.info().has("exits") and (game.trials.flags.evacuation or not game.evacuated.is_empty())

static func points(game) -> Array[Vector2i]:
 var result: Array[Vector2i]=[]
 for gate in game.info().get("exits",[]):result.append(Vector2i(gate.position[0],gate.position[1]))
 return result

static func gate_at(game,unit: Dictionary) -> Dictionary:
 if not active(game) or not game.can_act(unit) or unit.team!="player" or unit not in game.units:return {}
 for gate in game.info().exits:
  if game.pos(unit)==Vector2i(gate.position[0],gate.position[1]):return gate
 return {}

static func last_patient(game,carrier: Dictionary) -> bool:
 if game.living("player").size()!=1:return false
 return game.units.any(func(unit):return unit.team=="player" and game.DeathDoor.downed(unit) and unit.get("carried_by","")!=carrier.id)

static func token(chapter: int,gate: String) -> String:
 return "withdrawn_%d_%s"%[chapter,gate]

static func depart(game,unit: Dictionary) -> bool:
 var gate=gate_at(game,unit)
 if gate.is_empty() or last_patient(game,unit):return false
 var party=[unit];var passenger=game.DeathDoor.passenger(game,unit)
 if passenger!=null:party.append(passenger)
 for member in party:
  member.acted=true;member.moved=true;member.escaped_via=gate.id
  member.erase("move_origin");member.erase("canto_steps")
  game.units.erase(member);game.evacuated.append(member)
 if game.living("player").is_empty():
  var key=token(game.chapter,gate.id)
  if key not in game.story_seen:game.story_seen.append(key)
 return true

static func completed(game) -> bool:
 if game.evacuated.is_empty() or not game.living("player").is_empty():return false
 return game.info().get("exits",[]).any(func(gate):return token(game.chapter,gate.id) in game.story_seen)

static func valid(game,data: Dictionary,unit: Dictionary) -> bool:
 if not unit.has("escaped_via"):return true
 if unit.team!="player" or not unit.acted or not unit.escaped_via is String:return false
 if unit.hp<=0 and (not game.DeathDoor.downed(unit) or unit.get("carried_by","").is_empty()):return false
 var level=game.content.chapters[int(data.chapter)]
 return level.get("exits",[]).any(func(gate):return gate.id==unit.escaped_via and int(unit.x)==int(gate.position[0]) and int(unit.y)==int(gate.position[1]))
