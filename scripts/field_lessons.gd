extends RefCounted
## One lesson per teacher and deployment. Only the student's current lesson
## lasts through enemy phase. Deploying again restores the teacher's use.
const BY_CLASS={
	"Knight":"brace", "Warden":"ward", "Arcanist":"ward", "Ranger":"sight",
	"Rider":"footwork", "Duelist":"footwork", "Vanguard":"opening", "Corsair":"opening"
}
const LESSONS={
	"brace":{"name":"Set your feet","text":"+4 defense while holding position."},
	"ward":{"name":"Read the signs","text":"+4 resistance against magic."},
	"sight":{"name":"Pick a seam","text":"+15 weapon accuracy against foes in terrain with an avoid bonus."},
	"footwork":{"name":"Slip the line","text":"+12 avoid on enemy phase."},
	"opening":{"name":"Find the opening","text":"+3 weapon damage on player phase."}
}

static func can_teach(game,teacher: Dictionary,student: Dictionary) -> bool:
	if not game.trials.flags.field_lessons or teacher.get("lesson_spent",false) or student.has("field_lesson"):return false
	if teacher not in game.units or student not in game.units:return false
	var lesson=BY_CLASS.get(teacher.job,"")
	if lesson.is_empty() or (student.weapon=="staff" and lesson in ["sight","opening"]):return false
	for bond in game.supports.for_unit(teacher.id):
		if student.id in bond.members and int(game.supports.progress(bond.id).rank)>0:return true
	return false

static func holding_ground(unit: Dictionary) -> bool:
	if not unit.get("moved",false):return true
	return unit.get("move_origin",[])==[unit.x,unit.y]

static func valid(unit: Dictionary,in_battle: bool) -> bool:
	if not unit.has("lesson_spent") and not unit.has("field_lesson"):return true
	if not in_battle or unit.get("team")!="player":return false
	if unit.has("lesson_spent") and (not unit.lesson_spent is bool or not unit.lesson_spent):return false
	return not unit.has("field_lesson") or (unit.field_lesson is String and LESSONS.has(unit.field_lesson))
