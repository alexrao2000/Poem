extends RefCounted
## The commander and three separately targetable sections share a stationary
## four-square carriage. Ordinary combat handles range, weapon wear and HP.
## An intact section braces the commander even across a suspend or rule change.

const FACINGS={"Northwest":Vector2i(-1,-1),"Northeast":Vector2i(1,-1),"Southwest":Vector2i(-1,1),"Southeast":Vector2i(1,1)}
const PARTS={
	"wheel":{"name":"Feed wheel","weak":"axe"},
	"bed":{"name":"Type bed","weak":"magic"},
	"latch":{"name":"Return latch","weak":"lance"}
}
const CORE="captain"
const ARMOR=4
const WEAK_BONUS=6

static func tiles(level: Dictionary) -> Dictionary:
	var direction=FACINGS[level.press_facing]
	var first=level.enemies[0].position
	var core=Vector2i(int(first[0]),int(first[1]))
	return {CORE:core,"wheel":core+Vector2i(direction.x,0),"bed":core+Vector2i(0,direction.y),"latch":core+direction}

static func part(unit: Dictionary) -> bool:
	return PARTS.has(unit.get("press_role",""))

static func token(chapter: int) -> String:
	return "press_broken_%d"%chapter

static func deploy(game):
	game.story_seen.erase(token(game.chapter))
	if not game.trials.flags.armored_press or not game.info().has("press_facing"):return
	var positions=tiles(game.info())
	var core=game.at(positions[CORE])
	if core==null or not core.get("boss",false):return
	for id in PARTS:
		if game.at(positions[id])!=null:return
	core.press_role=CORE
	for id in PARTS:
		var tile=positions[id]
		var plate=game.build_enemy({"job":"Knight","ai":"guard","position":[tile.x,tile.y],"level":core.level},1)
		plate.acted=true;plate.id="press_"+id;plate.name=PARTS[id].name;plate.press_role=id
		plate.max_hp=12+floori(core.level*.5);plate.hp=plate.max_hp
		plate.defense=floori(core.defense*.5);plate.resistance=floori(core.resistance*.5);plate.speed=0
		game.units.append(plate)

static func remaining(units: Array) -> int:
	var count=0
	for unit in units:
		if part(unit) and unit.hp>0:count+=1
	return count

static func armor(game,unit: Dictionary) -> int:
	return ARMOR*remaining(game.units) if unit.get("press_role","")==CORE else 0

static func settle(game):
	var core=game.units.filter(func(u):return u.get("press_role","")==CORE)
	if core.is_empty():return
	if core[0].hp<=0:
		for unit in game.units:
			if part(unit):unit.hp=0
	elif remaining(game.units)==0:
		var mark=token(game.chapter)
		if mark not in game.story_seen:
			game.story_seen.append(mark)
			game.trials.log_event("The last iron shoe comes free. The commander can no longer counter from the carriage.")

static func valid(game,data: Dictionary) -> bool:
	var pieces={}
	for unit in data.units:
		if not unit.has("press_role"):
			if str(unit.id).begins_with("press_"):return false
			continue
		var id=unit.press_role
		if not id is String or (id!=CORE and not PARTS.has(id)) or pieces.has(id) or unit.team!="enemy":return false
		if unit.id!=("enemy_0" if id==CORE else "press_"+id) or unit.get("boss",false)!=(id==CORE):return false
		if id!=CORE and (unit.job!="Knight" or unit.name!=PARTS[id].name or unit.has("parley_id")):return false
		pieces[id]=unit
	if pieces.is_empty():return true
	var level=game.content.chapters[int(data.chapter)]
	if pieces.size()!=4 or not FACINGS.has(level.get("press_facing","")):return false
	var positions=tiles(level)
	for id in pieces:
		if game.pos(pieces[id])!=positions[id]:return false
	var left=remaining(pieces.values())
	if pieces[CORE].hp<=0:return left==0
	return (token(int(data.chapter)) in data.get("story_seen",[]))==(left==0)
