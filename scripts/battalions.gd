extends RefCounted
## A company has one captain on the roster. The deployed copy records its order
## for this battle, so losses, evacuation, saves and phase recalls keep one ledger.

const COMPANIES={
	"wardens":{"name":"Bridge Wardens","order":"Hold the line","brief":"Choose a facing. The Wardens catch the three squares across your front. Visible enemies lose up to 4 HP, with 1 HP left standing. Ordinary soldiers must hold their ground for their next phase. Commanders can withdraw."},
	"runners":{"name":"Post Runners","order":"Mark the road","brief":"Fresh allies within two tiles gain two movement for this player phase. Each must still have their move and action. Terrain and carried patients keep their usual costs."},
	"cooks":{"name":"Field Kitchens","order":"Pass the bowls","brief":"Every standing ally within two tiles, including the captain, recovers up to 8 HP. Wounded fighters on death’s door still need a healer."},
}
const FACINGS={"North":Vector2i.UP,"East":Vector2i.RIGHT,"South":Vector2i.DOWN,"West":Vector2i.LEFT}
const MOVE_BONUS=2

static func captain(roster: Array,key: String) -> Dictionary:
	for unit in roster:
		if unit.get("battalion","")==key:return unit
	return {}

static func assign(game,unit: Dictionary,key: String) -> bool:
	if not game.trials.flags.battalions or game.completed or unit not in game.available():return false
	if key!="" and not COMPANIES.has(key):return false
	if unit.get("battalion","")==key:return false
	if key=="":
		unit.erase("battalion")
	else:
		var former=captain(game.roster,key)
		former.erase("battalion")
		unit.battalion=key
	return true

static func ready(game,unit: Dictionary) -> bool:
	return game.trials.flags.battalions and COMPANIES.has(unit.get("battalion","")) and unit in game.units and unit.team=="player" and game.can_act(unit) and not unit.get("gambit_spent",false)

static func forecast(game,unit: Dictionary,facing="") -> Array:
	if not ready(game,unit):return []
	var affected=[]
	match unit.battalion:
		"wardens":
			if not FACINGS.has(facing):return []
			var step=FACINGS[facing]
			var front=game.pos(unit)+step
			if game.travel_cost(unit,game.terrain(front))==0:return []
			var flank=Vector2i(-step.y,step.x)
			for enemy in game.Fog.enemies(game):
				if game.pos(enemy) not in [front-flank,front,front+flank]:continue
				var hp=maxi(1,int(enemy.hp)-4)
				var pin=can_pin(enemy)
				if hp!=enemy.hp or pin:affected.append({"unit":enemy,"hp":hp,"pin":pin})
		"cooks","runners":
			if facing!="":return []
			for ally in game.living("player"):
				if game.distance(unit,ally)>2:continue
				if unit.battalion=="cooks" and ally.hp<ally.max_hp:
					affected.append({"unit":ally,"hp":mini(ally.max_hp,ally.hp+8)})
				elif unit.battalion=="runners" and ally.id!=unit.id and not ally.moved and not ally.acted and not ally.get("guided",false) and not game.Conditions.has(game,ally,"frozen"):
					affected.append({"unit":ally,"guide":true})
	return affected

static func can_pin(target: Dictionary) -> bool:
	return target.team=="enemy" and not (target.has("press_role") or target.get("boss",false) or target.get("pinned",false))

static func order(game,unit: Dictionary,facing="") -> bool:
	var rows=forecast(game,unit,facing)
	if rows.is_empty():return false
	for row in rows:
		if row.has("hp"):row.unit.hp=row.hp
		if row.get("pin",false):row.unit.pinned=true
		if row.has("guide"):row.unit.guided=true
	unit.gambit_spent=true
	unit.acted=true
	game.supports.earn(game,unit)
	return true

static func valid(unit: Dictionary,in_battle: bool) -> bool:
	var team=unit.get("team","player")
	if unit.has("battalion") and (team!="player" or not COMPANIES.has(unit.battalion)):return false
	for flag in ["gambit_spent","guided","pinned"]:
		if not unit.has(flag):continue
		if not in_battle or not unit[flag] is bool or not unit[flag]:return false
		if (flag=="pinned")!=(team=="enemy"):return false
		if flag=="gambit_spent" and not unit.has("battalion"):return false
		if flag=="pinned" and unit.get("boss",false):return false
	return true
