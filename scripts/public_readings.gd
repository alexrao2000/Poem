extends RefCounted
## Each reading uses the normal tile-scene visit and save token. The public
## record survives into later chapters only after the defense is secured.
const EVENT="@public_record"
const LATE_ESCORT="@covered_after_record_"
const Civilians=preload("res://scripts/civilian_escort.gd")
const MARCH="@march_with_record"

static func stations(level: Dictionary) -> Array:
	return level.get("site_scenes",[]).filter(func(site):return site.has("reading"))

static func token(index: int) -> String:
	return "public_record_%d"%index

static func order_token(index: int,hold: bool) -> String:
	return "public_record_%d_%s"%[index,"hold" if hold else "march"]

static func covered_token(index: int,id: String) -> String:
	return "covered_after_record_%d_%s"%[index,id]

static func holding(game) -> bool:
	return order_token(game.chapter,true) in game.story_seen

static func victory_secured(game) -> bool:
	return token(game.chapter) in game.story_seen and (not holding(game) or game.Civilians.outside_shelter(game).is_empty())

static func choice_available(game) -> bool:
	return game.phase=="player" and game.info().objective=="defend" and token(game.chapter) in game.story_seen \
		and not holding(game) and order_token(game.chapter,false) not in game.story_seen \
		and not game.defense_clock_complete() and not game.Civilians.outside_shelter(game).is_empty()

static func valid_orders(chapters: Array,seen: Array) -> bool:
	for index in chapters.size():
		var hold=order_token(index,true) in seen
		var march=order_token(index,false) in seen
		if (hold or march) and (hold==march or token(index) not in seen or stations(chapters[index]).is_empty()):return false
		for site in chapters[index].get("site_scenes",[]):
			if site.has("escort") and covered_token(index,site.id) in seen:
				var sheltered="site_scene_%d_%s"%[index,site.id] in seen or Civilians.sheltered_elsewhere(index,site.id) in seen
				if not hold or not sheltered:return false
	return true

static func heard(game,sites: Array) -> int:
	return sites.filter(func(site):return game.site_scene_token(site) in game.story_seen).size()

static func secure(game):
	if game.phase!="enemy" or game.info().objective!="defend":return
	var sites=stations(game.info())
	if sites.is_empty() or token(game.chapter) in game.story_seen or heard(game,sites)!=sites.size():return
	var guard=game.at(game.objective_position())
	if guard!=null and guard.team=="player" and guard.hp>0:
		game.story_seen.append(token(game.chapter))
