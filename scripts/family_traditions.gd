extends RefCounted
## A company record names the elder. The heir keeps their choice even if
## the elder falls or changes their prepared skills later.
const FAMILY_SKILL={
	"Knight":"pavise","Warden":"field_dressing","Ranger":"steady_hand","Rider":"wrath",
	"Vanguard":"sol","Corsair":"wrath","Duelist":"steady_hand","Arcanist":"sol"
}

static func elder(game,heir: Dictionary) -> Dictionary:
	var id=game.recruit_templates.get(heir.id,{}).get("family_elder","")
	for relative in game.roster:
		if relative.id==id:return relative
	return {}

static func options(game,heir: Dictionary,relative: Dictionary) -> Array:
	var possible=["light_step",FAMILY_SKILL.get(relative.job,"steady_hand")]
	if game.trials.flags.skill_assignment:possible.append_array(relative.get("assigned_skills",[]))
	# Cross-class families always have a second technique the heir can use.
	if not game.Skills.learnable(game,heir,possible[1]):
		possible.append("field_dressing" if heir.weapon=="staff" else "steady_hand")
	var result=[]
	for key in possible:
		if key not in result and game.Skills.learnable(game,heir,key):result.append(key)
	return result

static func practice(game,heir: Dictionary,relative: Dictionary) -> int:
	if game.primary_weapon(relative)!=game.primary_weapon(heir):return 0
	return mini(8,int(relative.get("weapon_exp",0))/2)

static func ready(game,heir: Dictionary,relative: Dictionary) -> bool:
	return game.trials.flags.family_traditions and not game.completed and heir in game.available() and not relative.is_empty() and game.trials.joined(game,relative) and not heir.has("inheritance")

static func claim(game,heir: Dictionary,key: String) -> bool:
	var relative=elder(game,heir)
	if not ready(game,heir,relative) or key not in options(game,heir,relative):return false
	var credit=mini(practice(game,heir,relative),55-game.Workshop.points(heir,game.primary_weapon(heir)))
	heir.inheritance={"elder":relative.id,"skill":key,"practice":credit}
	if credit>0:heir.weapon_exp=int(heir.get("weapon_exp",0))+credit
	return true

static func valid(game,unit: Dictionary) -> bool:
	if not unit.has("inheritance"):return true
	var record=unit.inheritance
	if unit.get("team","player")!="player" or not record is Dictionary:return false
	var source=game.recruit_templates.get(unit.id,{}).get("family_elder","")
	if source.is_empty() or record.get("elder")!=source or not record.get("skill") is String or not game.trials.integer(record.get("practice"),0,8):return false
	var former=game.recruit_templates[unit.id]
	if game.Skills.learnable(game,unit,record.skill) and int(unit.get("weapon_exp",0))>=record.practice:return true
	return unit.has("class_transfer") and game.Skills.eligible(former,record.skill) and int(unit.class_transfer.former_practice)>=record.practice
