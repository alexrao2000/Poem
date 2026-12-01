extends RefCounted
## Each reading uses the normal tile-scene visit and save token. The public
## record survives into later chapters only after the defense is secured.
const EVENT="@public_record"

static func stations(level: Dictionary) -> Array:
	return level.get("site_scenes",[]).filter(func(site):return site.has("reading"))

static func token(index: int) -> String:
	return "public_record_%d"%index

static func heard(game,sites: Array) -> int:
	return sites.filter(func(site):return game.site_scene_token(site) in game.story_seen).size()

static func secure(game):
	if game.phase!="enemy" or game.info().objective!="defend":return
	var sites=stations(game.info())
	if sites.is_empty() or token(game.chapter) in game.story_seen or heard(game,sites)!=sites.size():return
	var guard=game.at(game.objective_position())
	if guard!=null and guard.team=="player" and guard.hp>0:
		game.story_seen.append(token(game.chapter))
