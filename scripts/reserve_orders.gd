extends RefCounted
## Several interception sites can draw on the same signed order. Visiting
## one commits the order for the chapter, even after suspending a battle.
const BLOCK_DECK="block_deck"
const BLOCK_PREFIX="deck_blockaded_"

static func blockade_token(index: int,scene: Dictionary) -> String:
	return "%s%d_%s"%[BLOCK_PREFIX,index,scene.id]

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

static func valid_history(chapters: Array,history: Array) -> bool:
	var blockades={}
	for index in chapters.size():
		var committed={}
		for site in chapters[index].get("site_scenes",[]):
			if not site.has("shared_order") or "site_scene_%d_%s"%[index,site.id] not in history:continue
			if committed.has(site.shared_order):return false
			committed[site.shared_order]=true
			if site.has(BLOCK_DECK):blockades[blockade_token(index,site)]=true
	for entry in history:
		if entry.begins_with(BLOCK_PREFIX) and (not blockades.has(entry) or history.count(entry)!=1):return false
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
