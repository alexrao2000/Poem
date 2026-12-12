extends RefCounted

const LIMIT=2
const DeathDoor=preload("res://scripts/death_door.gd")
const Paper=preload("res://scripts/paper_runner.gd")
var spent=0
var sealed=false
var opening: Dictionary={}

func reset():
	spent=0
	close_phase()

func close_phase():
	opening={}
	sealed=false

func begin_phase(game):
	close_phase()
	if game.trials.flags.tactical_rewind and spent<LIMIT:
		opening=game.save_data("battle",false).duplicate(true)
		opening.trials.checkpoint={}

static func losses(record: Dictionary) -> Dictionary:
	var lost=record.get("trials",{}).get("losses",{}).duplicate()
	for recruit in record.roster:
		if recruit.get("fallen",false):lost[recruit.id]=true
	if record.get("permadeath",false):
		for unit in record.units:
			if unit.hp>0 or DeathDoor.downed(unit) or Paper.is_runner(unit):continue
			if unit.team=="player":lost[unit.id]=true
			elif unit.has("parley_id"):lost[unit.parley_id]=true
	return lost

func protect(game):
	if opening.is_empty():return
	var prior=losses(opening)
	for id in game.lost_ids(true)+game.trials.losses.keys():
		if not prior.has(id):
			sealed=true
			opening={}
			return

func reason(game) -> String:
	if not game.trials.flags.tactical_rewind:return "Phase recall is disabled."
	if game.phase!="player" or game.result()!="":return "This player phase has ended."
	if spent>=LIMIT:return "Both recalls have been spent."
	protect(game)
	if sealed:return "A permanent loss closed this phase."
	if opening.is_empty():return "Available from the next player phase."
	# The save puts previously evacuated allies after those still on the board.
	var active_count=opening.units.size()-opening.units.filter(func(u):return u.has("escaped_via")).size()
	if game.units.size()!=active_count:return ""
	for index in game.units.size():
		var before=opening.units[index]
		var now=game.units[index]
		for field in ["id","x","y","hp","acted","moved","team","item"]:
			if before.get(field)!=now.get(field):return ""
	return "Issue an order first."

func use(game) -> bool:
	if not reason(game).is_empty():return false
	var point=opening
	var next_spent=spent+1
	var saved=point.duplicate(true)
	saved.trials.checkpoint=game.trials.checkpoint
	saved.trials.flags=game.trials.flags
	for key in ["permadeath","death_door","action_saves"]:saved[key]=game.get(key)
	if game.restore_save(saved)!="battle":return false
	spent=next_spent
	if spent<LIMIT:opening=point
	return true

func to_data() -> Dictionary:
	if spent==0 and not sealed and opening.is_empty():return {}
	var state={"spent":spent,"sealed":sealed}
	if not opening.is_empty():state.opening=opening
	return state

func from_data(data: Dictionary):
	spent=int(data.get("spent",0))
	sealed=data.get("sealed",false)
	opening=data.get("opening",{})

static func valid(game,data: Dictionary) -> bool:
	if not data.has("rewind"):return true
	var state=data.rewind
	if data.stage!="battle" or not state is Dictionary:return false
	if not game.trials.integer(state.get("spent"),0,LIMIT) or not state.get("sealed") is bool:return false
	if not state.has("opening"):return true
	var point=state.opening
	if state.sealed or state.spent>=LIMIT or data.phase!="player" or not point is Dictionary:return false
	if point.has("rewind") or not point.get("trials") is Dictionary or point.trials.get("checkpoint")!={}:return false
	for key in ["version","stage","chapter","turn","phase","run_id","campaign_id","layout_signature"]:
		if point.get(key)!=data.get(key):return false
	if point.get("camp_experience",0)!=data.get("camp_experience",0):return false
	if point.get("version")!=game.SAVE_VERSION or not game.valid_current_save(point):return false
	var prior=losses(point)
	return losses(data).keys().all(func(id):return prior.has(id))
