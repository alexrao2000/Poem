extends RefCounted
## Departed units remain in the battle save for training, rescue and roster
## reconciliation, while the live board contains only people still on the road.
const LEFT_WOUNDED_EVENT="@left_wounded"
const LEFT_WOUNDED_PREFIX="evac_left_wounded_"

static func active(game) -> bool:
 return game.info().has("exits") and (game.trials.flags.evacuation or not game.evacuated.is_empty())

static func points(game) -> Array[Vector2i]:
 var result: Array[Vector2i]=[]
 for gate in game.info().get("exits",[]):result.append(Vector2i(gate.position[0],gate.position[1]))
 return result

static func gate_at(game,unit: Dictionary) -> Dictionary:
 if not active(game) or game.Paper.is_runner(unit) or not game.can_act(unit) or unit.team!="player" or unit not in game.units:return {}
 for gate in game.info().exits:
  if game.pos(unit)==Vector2i(gate.position[0],gate.position[1]):return gate
 return {}

static func stranded_patients(game,carrier: Dictionary) -> Array:
 if game.standing_company().size()!=1:return []
 return game.units.filter(func(unit):return unit.team=="player" and game.DeathDoor.downed(unit) and unit.get("carried_by","")!=carrier.id)

static func last_patient(game,carrier: Dictionary) -> bool:
 return not stranded_patients(game,carrier).is_empty()

static func can_leave_wounded(game,carrier: Dictionary,patients: Array) -> bool:
 return game.trials.flags.emergency_evacuation and not gate_at(game,carrier).is_empty() and not patients.is_empty() and patients.all(func(unit):return unit.id!="lyra")

static func token(chapter: int,gate: String) -> String:
 return "withdrawn_%d_%s"%[chapter,gate]

static func left_wounded_token(chapter: int) -> String:
 return LEFT_WOUNDED_PREFIX+str(chapter)

static func depart(game,unit: Dictionary,leave_wounded=false) -> bool:
 var gate=gate_at(game,unit)
 if gate.is_empty():return false
 var stranded=stranded_patients(game,unit)
 if leave_wounded:
  if not can_leave_wounded(game,unit,stranded):return false
  for patient in stranded:
   patient.erase("downed");patient.erase("bleed_turns");patient.left_behind=true
  game.story_seen.append(left_wounded_token(game.chapter))
  game.commit_casualties()
  game.trials.log_event("The company left %s behind during the withdrawal."%", ".join(stranded.map(func(patient):return patient.name)))
 elif not stranded.is_empty():return false
 var party=[unit];var passenger=game.DeathDoor.passenger(game,unit)
 if passenger!=null:party.append(passenger)
 for member in party:
  game.FieldGuard.clear(game,member)
  member.acted=true;member.moved=true;member.escaped_via=gate.id
  member.erase("move_origin");member.erase("canto_steps")
  game.units.erase(member);game.evacuated.append(member)
 if game.standing_company().is_empty():
  var key=token(game.chapter,gate.id)
  if key not in game.story_seen:game.story_seen.append(key)
 return true

static func completed(game) -> bool:
 if game.evacuated.is_empty() or not game.standing_company().is_empty():return false
 return game.info().get("exits",[]).any(func(gate):return token(game.chapter,gate.id) in game.story_seen)

static func valid(game,data: Dictionary,unit: Dictionary) -> bool:
 if unit.has("left_behind"):
  if not unit.left_behind is bool or not unit.left_behind or unit.team!="player" or unit.id=="lyra" or unit.hp!=0 or not unit.acted:return false
  if game.DeathDoor.downed(unit) or unit.has("carried_by") or unit.has("escaped_via"):return false
 if not unit.has("escaped_via"):return true
 if unit.team!="player" or not unit.acted or not unit.escaped_via is String:return false
 if unit.hp<=0 and (not game.DeathDoor.downed(unit) or unit.get("carried_by","").is_empty()):return false
 var level=game.content.chapters[int(data.chapter)]
 return level.get("exits",[]).any(func(gate):return gate.id==unit.escaped_via and int(unit.x)==int(gate.position[0]) and int(unit.y)==int(gate.position[1]))

static func valid_history(game,data: Dictionary) -> bool:
 var seen=data.get("story_seen",[])
 var chapter=int(data.chapter)
 var allowed={}
 for index in range(chapter+1):
  var exits=game.content.chapters[index].get("exits",[])
  if exits.any(func(gate):return token(index,gate.id) in seen):allowed[left_wounded_token(index)]=true
 if seen.any(func(event):return event.begins_with(LEFT_WOUNDED_PREFIX) and not allowed.has(event)):return false
 var recorded=left_wounded_token(chapter) in seen
 var stranded=data.units.any(func(unit):return unit.has("left_behind"))
 if stranded!=recorded:return false
 if not stranded:return true
 return data.stage in ["battle","ending"] and data.units.any(func(unit):return unit.has("escaped_via")) and not data.units.any(func(unit):return unit.team=="player" and unit.hp>0 and not game.Paper.is_runner(unit) and not unit.has("escaped_via"))
