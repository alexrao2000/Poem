extends RefCounted
## Match the authored enemy name and class. Field characters have a visual
## identity of their own while commander mechanics still require the boss flag.
const FIELD_LINE="first_exchange"
const FIELD_LINE_LIMIT=144
const APPEARANCE="appearance_preset"
static var profiles=JSON.parse_string(FileAccess.get_file_as_string("res://data/commanders.json"))
static var charter_portraits=JSON.parse_string(FileAccess.get_file_as_string("res://data/charter_commanders.json"))
static var storybook_profiles=JSON.parse_string(FileAccess.get_file_as_string("res://data/storybook_commanders.json"))
static var speaker_profiles=charter_portraits.merged(storybook_profiles)
static var appearance_presets=build_appearance_presets()

static func portrait_profile(unit: Dictionary) -> Dictionary:
 var assigned=assigned_appearance(unit)
 return assigned if not assigned.is_empty() else named_portrait_profile(unit)

static func named_portrait_profile(unit: Dictionary) -> Dictionary:
 if unit.get("team","")!="enemy":return {}
 if not unit.get("boss",false):return field_profile(unit)
 var entry=charter_portraits.get(unit.get("name",""),{})
 if not entry.is_empty() and entry.job==unit.get("job",""):return entry
 return profile(unit)

static func speaker_name(id: String) -> String:
 for name in speaker_profiles:
  if speaker_profiles[name].id==id:return name
 return ""


static func profile(unit: Dictionary) -> Dictionary:
 if unit.get("team","")!="enemy" or not unit.get("boss",false):return {}
 var name_value=unit.get("name","")
 var entry=charter_portraits.get(name_value,{})
 if not entry.has("appearance"):entry=profiles.get(name_value,storybook_profiles.get(name_value,{}))
 return entry if not entry.get("field_character",false) and entry.get("job","")==unit.get("job","") else {}

static func field_profile(unit: Dictionary) -> Dictionary:
 if unit.get("team","")!="enemy" or unit.get("boss",false):return {}
 var entry=storybook_profiles.get(unit.get("name",""),{})
 return entry if entry.get("field_character",false) and entry.get("job","")==unit.get("job","") else {}

static func model_profile(unit: Dictionary) -> Dictionary:
 var assigned=assigned_appearance(unit)
 if not assigned.is_empty():return assigned
 return profile(unit) if unit.get("boss",false) else field_profile(unit)

static func build_appearance_presets() -> Dictionary:
 var fittings=JSON.parse_string(FileAccess.get_file_as_string("res://assets/models/company/looks.json"))
 var records=profiles.merged(speaker_profiles,true)
 var result={}
 for name in records:
  var record=records[name]
  if fittings.has(record.id) and record.has("appearance"):
   result[record.id]=record.merged({"label":name})
 return result

static func appearance_for(id: String,job: String) -> Dictionary:
 var spec=appearance_presets.get(id,{})
 return spec if spec.get("job","")==job else {}

static func assigned_appearance(unit: Dictionary) -> Dictionary:
 if unit.get("team","")!="enemy" or unit.has("parley_id") or not unit.has(APPEARANCE):return {}
 return appearance_for(unit[APPEARANCE],unit.job)

static func take_challenge(attacker: Dictionary,defender: Dictionary,chapter_boss: String,seen: Array) -> Dictionary:
 var commander=attacker if attacker.get("team","")=="enemy" else defender
 var opponent=defender if commander==attacker else attacker
 if commander.get("name","")!=chapter_boss or commander.get("co_commander",false) or opponent.get("team","")!="player":return {}
 var entry=named_portrait_profile(commander)
 if not entry.has("challenge"):return {}
 var key="challenge_"+entry.id
 if key in seen:return {}
 var lines=entry.challenge
 seen.append(key)
 return {"unit":commander,"line":lines.opponents.get(opponent.get("id",""),lines.default)}

static func field_challenge_token(chapter: int,index: int) -> String:
 return "field_challenge_%d_%d"%[chapter,index]

static func field_challenge_tokens(chapter: int,level: Dictionary) -> Array[String]:
 var tokens: Array[String]=[]
 var formation=level.get("enemies",[])+level.get("hard_enemies",[])
 for index in formation.size():
  if formation[index].has(FIELD_LINE):tokens.append(field_challenge_token(chapter,index))
 return tokens

static func field_challenge(game,attacker: Dictionary,defender: Dictionary) -> Dictionary:
 var enemy=attacker if attacker.team=="enemy" else defender
 var ally=defender if attacker.team=="enemy" else attacker
 if enemy.team!="enemy" or ally.team!="player" or not enemy.id.begins_with("enemy_"):return {}
 var slot=enemy.id.trim_prefix("enemy_")
 if not slot.is_valid_int():return {}
 var index=int(slot)
 var level=game.info()
 var formation=level.enemies+level.get("hard_enemies",[])
 if index<0 or index>=formation.size() or enemy.id!="enemy_%d"%index:return {}
 var line=formation[index].get(FIELD_LINE,"")
 if line.is_empty():return {}
 return {"unit":enemy,"line":line,"token":field_challenge_token(game.chapter,index)}

static func exchange_token(chapter: int,kind: String,recruit: String) -> String:
 return "exchange_%d_%s_%s"%[chapter,kind,recruit]

static func take_exchange(game,kind: String,first: Dictionary,second: Dictionary) -> Dictionary:
 var recruit=second if first.team=="enemy" else first
 var counterpart=first if first.team=="enemy" else second
 if recruit.team!="player":return {}
 if kind=="commander" and (counterpart.team!="enemy" or not counterpart.get("boss",false) or counterpart.get("co_commander",false) or counterpart.name!=game.info().boss):
  return {}
 if kind=="heal" and (first.team!="player" or second.team!="player" or first.id==second.id):
  return {}
 for exchange in game.info().get("exchanges",[]):
  if exchange.kind!=kind or exchange.recruit!=recruit.id or exchange.line.strip_edges().is_empty():continue
  var token=exchange_token(game.chapter,kind,recruit.id)
  if token in game.story_seen:return {}
  game.story_seen.append(token)
  var entries=[{"unit":recruit,"line":exchange.line,"expression":exchange.get("expression","")}]
  if not exchange.reply.strip_edges().is_empty():entries.append({"unit":counterpart,"line":exchange.reply})
  return {"lines":entries}
 return {}
