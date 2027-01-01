extends RefCounted
## Several interception sites can draw on the same signed order. Visiting
## one commits the order for the chapter, even after suspending a battle.
const BLOCK_DECK="block_deck"
const BLOCK_PREFIX="deck_blockaded_"
const LATE_DIALOGUE="late_lines"
const LATE_EVENT="@late_visit_"
const LATE_PREFIX="reserve_late_visit_"

static func blockade_token(index: int,scene: Dictionary) -> String:
	return "%s%d_%s"%[BLOCK_PREFIX,index,scene.id]

static func late_token(index: int,id: String) -> String:
	return "%s%d_%s"%[LATE_PREFIX,index,id]

static func late_visit_available(game,scene: Dictionary) -> bool:
	if scene.get(LATE_DIALOGUE,[]).is_empty():return false
	var level=game.info()
	var formation=level.enemies+level.get("hard_enemies",[])
	var index=formation.find_custom(func(entry):return entry.get("name","")==scene.stop_reserve and game.delayed_enemy(entry))
	if index<0:return false
	var id="enemy_%d"%index
	if game.surrenders.has(id) or game.units.any(func(unit):return unit.id==id):return true
	var recruit=formation[index].get("parley",{}).get("recruit","")
	return not recruit.is_empty() and "parley_%d_%s"%[game.chapter,recruit] in game.story_seen

static func bridge_blockaded(level: Dictionary,tile: Vector2i,index: int,history: Array) -> bool:
	for scene in level.get("site_scenes",[]):
		if scene.has(BLOCK_DECK) and tile==Vector2i(int(scene[BLOCK_DECK][0]),int(scene[BLOCK_DECK][1])):
			if blockade_token(index,scene) in history:return true
	return false

static func deck_clear(game,scene: Dictionary) -> bool:
	return not scene.has(BLOCK_DECK) or game.at(game.Winch.point(scene[BLOCK_DECK]))==null

static func spent(game,scene: Dictionary) -> bool:
	return not committed_site(game,scene).is_empty()

static func committed_site(game,scene: Dictionary) -> Dictionary:
	if not scene.has("shared_order"):return {}
	for site in game.info().get("site_scenes",[]):
		if site.get("shared_order")==scene.shared_order and game.site_scene_token(site) in game.story_seen:return site
	return {}

static func state(game,scene: Dictionary) -> String:
	var committed=committed_site(game,scene)
	if not committed.is_empty():return "delivered" if committed.id==scene.id else "assigned_elsewhere"
	return "available" if game.unread_site_scene(scene) else "expired"

static func valid_orders(level: Dictionary) -> bool:
	var groups={}
	for site in level.get("site_scenes",[]):
		if not site.has("shared_order"):continue
		if site.get("stop_reserve","").is_empty():return false
		var others=groups.get(site.shared_order,[])
		for other in others:
			if site.position==other.position or site.stop_reserve==other.stop_reserve:return false
		others.append(site);groups[site.shared_order]=others
	return groups.values().all(func(group):return group.size()>=2)

static func valid_history(chapters: Array,chapter: int,history: Array) -> bool:
	var blockades={}
	var late_visits={}
	for index in chapters.size():
		var committed={}
		for site in chapters[index].get("site_scenes",[]):
			var visited="site_scene_%d_%s"%[index,site.id] in history
			if not visited and index<=chapter and not site.get(LATE_DIALOGUE,[]).is_empty():
				late_visits[late_token(index,site.id)]=true
			if not site.has("shared_order") or not visited:continue
			if committed.has(site.shared_order):return false
			committed[site.shared_order]=true
			if site.has(BLOCK_DECK):blockades[blockade_token(index,site)]=true
	for entry in history:
		if entry.begins_with(BLOCK_PREFIX) and (not blockades.has(entry) or history.count(entry)!=1):return false
		if entry.begins_with(LATE_PREFIX) and (not late_visits.has(entry) or history.count(entry)!=1):return false
	return true

static func add_alternate_arrival(level: Dictionary,beat: Dictionary,token: String):
	if not level.has("reserve_routes"):level.reserve_routes={}
	var order: Dictionary=beat.reserve_route
	var route={"token":token,"seen":beat.seen,"position":order.position.duplicate()}
	if order.has("turn"):route.turn=int(order.turn)
	level.reserve_routes[order.name]=route

static func alternate_arrival(level: Dictionary,name: String,history: Array) -> Dictionary:
	var route=level.get("reserve_routes",{}).get(name,{})
	if route.is_empty() or (route.token in history)!=route.seen:return {}
	return route

static func diverted_approaches(game) -> Dictionary:
	var landings={}
	var level=game.info()
	if not level.has("reserve_routes"):return landings
	var limited=game.Fog.active(game)
	var visible=game.Fog.sight(game) if limited else {}
	for wave in game.enemy_waves:
		var alternate=alternate_arrival(level,wave.unit.name,game.story_seen)
		var tile=game.pos(wave.unit)
		if not alternate.is_empty() and tile==game.Winch.point(alternate.position) and wave.turn==alternate.get("turn",wave.turn) and (not limited or visible.has(tile)):
			landings[tile]=wave
	return landings

static func arrival_text(schedule: Dictionary) -> String:
	return "%s phase %d"%[schedule.phase.capitalize(),schedule.turn]

static func arrival_forecast(game,reserve_name: String,schedule: Dictionary,position: Array=[]) -> String:
	var timing=arrival_text(schedule)
	if not position.is_empty():timing+=" at (%d, %d)"%[position[0],position[1]]
	var level=game.info()
	for entry in level.enemies+level.get("hard_enemies",[]):
		if entry.get("name","")!=reserve_name:continue
		var original=int(entry.get("arrival_turn",1))
		if original!=schedule.turn:
			var change="Delayed" if original<schedule.turn else "Advanced"
			timing+=" · %s from phase %d"%[change,original]
		break
	return timing

static func interception_text(game,wave: Dictionary) -> String:
	var arrival="Before the crossing response arrives" if wave.has("arrival_site") else "Before the standards are held" if wave.get("arrive_on_defense",false) else "Before %s phase %d"%[wave.phase,wave.turn]
	if wave.get("arrival_on_schedule",false):
		var trigger="signal response" if game.reserve_signal(game.info(),wave.arrival_site) else "crossing response"
		arrival="Before the next enemy phase" if game.reserve_site_triggered(wave) else "Before the %s or enemy phase %d"%[trigger,wave.turn]
	return "Stop "+wave.unit.name+"\n"+arrival

static func site_deadline(game,scene: Dictionary) -> float:
	var next_enemy: int=2*game.turn+1
	if scene.has("supply_post") and game.SupplyPosts.pending(game,scene) and game.SupplyPosts.threat_available(game,scene):
		return maxf(next_enemy,2*game.SupplyPosts.raid_turn(game,scene)+1)
	if game.trials.flags.treasure and game.trials.flags.chest_raids and scene.get("chest",{}).has("raid") and game.Raids.pending(game,scene):
		var keeper=scene.chest.keeper
		if game.living("enemy").any(func(foe):return foe.name==keeper) or game.enemy_waves.any(func(wave):return wave.unit.name==keeper):
			return maxf(next_enemy,2*game.Raids.raid_turn(game,scene)+1)
	var reserve=scene.get("stop_reserve","")
	if reserve.is_empty():return INF
	for wave in game.enemy_waves:
		if wave.unit.name!=reserve:continue
		if game.reserve_site_triggered(wave):return next_enemy
		if wave.get("arrive_on_defense",false):
			var holding=not game.dispatch_is_objective() and game.capture_tiles().all(game.ally_holds_standard)
			return next_enemy if holding else INF
		if wave.has("arrival_site") and not wave.get("arrival_on_schedule",false):return INF
		return maxf(next_enemy,2*wave.turn+int(wave.phase=="enemy"))
	return INF
