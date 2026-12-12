extends RefCounted
## One transfer before promotion. Class base differences preserve the
## recruit's individual stat growth. Their current level never resets.
const STATS={"max_hp":"hp","pow":"pow","defense":"defense","resistance":"resistance","speed":"speed","move":"move"}
const STAT_NAMES={"max_hp":"HP","pow":"Power","defense":"Defense","resistance":"Resistance","speed":"Speed","move":"Move"}
# Each entry names a fitted class skeleton. Portrait and identity meshes
# still come from the recruit after the uniform changes.
const RIGS={"Vanguard":["rhea","cassian"],"Knight":["petra","oren"],"Ranger":["sera","ari"],"Arcanist":["vela","tarin"],
	"Warden":["esme","ivo"],"Rider":["una","bram"],"Corsair":["mara","dax"],"Duelist":["nell","silas"]}
const LIGHT_RIGS=["lyra","rhea","petra","sera","faye","vela","noor","esme","maelin","una","mara","nell","yuna"]

static func rig(unit: Dictionary) -> String:
	var original=unit.get("art_id",unit.id)
	return RIGS[unit.job][0 if original in LIGHT_RIGS else 1]

static func ready(game,unit: Dictionary) -> bool:
	return game.trials.flags.class_transfer and not game.completed and unit in game.available() and not unit.has("class_transfer") and unit.get("promotion","").is_empty()

static func preview(game,unit: Dictionary,job: String) -> Dictionary:
	if job==unit.job or not game.content.classes.has(job):return {}
	var former=game.content.classes[unit.job];var target=game.content.classes[job]
	var stats={}
	for key in STATS:
		var field=STATS[key]
		var minimum=1 if key in ["max_hp","move"] else 0
		stats[key]=clampi(int(unit[key])+int(target[field])-int(former[field]),minimum,game.STAT_CAPS[key])
	return stats

static func transfer(game,unit: Dictionary,job: String) -> bool:
	if not ready(game,unit):return false
	var stats=preview(game,unit,job)
	if stats.is_empty():return false
	var old=unit.job;var weapon=game.content.classes[job].weapon
	unit.class_transfer={"from":old,"former_practice":int(unit.get("weapon_exp",0))}
	if weapon!=unit.weapon:
		unit.class_transfer.changed_weapon=true
		var gear=game.Supply.pack(game,unit)
		if not gear.is_empty():unit.pack=gear
		unit.weapon=weapon;unit.item=game.DEFAULT_ITEMS[weapon]
		unit.erase("weapon_exp")
	unit.hp=clampi(int(unit.hp)+int(stats.max_hp)-int(unit.max_hp),1,stats.max_hp)
	unit.merge(stats,true);unit.job=job
	unit.erase("wing_mount")
	if unit.has("assigned_skills"):
		unit.assigned_skills=unit.assigned_skills.filter(func(skill):return game.Skills.eligible(unit,skill))
		if unit.assigned_skills.is_empty():unit.erase("assigned_skills")
	game.normalize_equipment(unit)
	return true

static func valid(game,unit: Dictionary) -> bool:
	if not unit.has("class_transfer"):return true
	var record=unit.class_transfer
	if unit.get("team","player")!="player" or not record is Dictionary:return false
	var original=game.recruit_templates.get(unit.id,{})
	return not original.is_empty() and record.get("from")==original.job and unit.job!=original.job and record.get("changed_weapon",false)==(original.weapon!=game.primary_weapon(unit)) and game.trials.integer(record.get("former_practice"),0,55)
