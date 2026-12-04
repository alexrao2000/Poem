extends RefCounted
## An anchor feeds a named network until a fighter spends an action releasing
## it. Battlefield event tokens carry the state into later battles and recalls.

const MIGHT=3
const FIELD="engine_anchor"

static func sites(level: Dictionary) -> Array:
 return level.get("site_scenes",[]).filter(func(scene):return scene.has(FIELD))

static func state(game) -> Dictionary:
 var network: String=game.info().get("anchor_network","")
 var feeds={"total":0,"live":0}
 if not game.trials.flags.engine_anchors or network.is_empty():return feeds
 for chapter in range(game.chapter+1):
  for site in sites(game.content.chapters[chapter]):
   if site.engine_anchor.network!=network:continue
   feeds.total+=1
   if not released(game,site,chapter):feeds.live+=1
 return feeds

static func bonus(game,unit: Dictionary) -> int:
 if unit.get("team","")!="enemy" or not unit.get("boss",false) or unit.get("co_commander",false) or unit.weapon!="magic":return 0
 return state(game).live*MIGHT

static func feed_ratio(game) -> float:
 var feeds=state(game)
 return float(feeds.live)/feeds.total if feeds.total>0 else 1.0

static func released(game,site: Dictionary,chapter=-1) -> bool:
 return game.site_scene_token(site,chapter) in game.story_seen

static func control(game,unit: Dictionary) -> Dictionary:
 if not game.trials.flags.engine_anchors or unit.team!="player" or not game.can_act(unit) or unit not in game.units:return {}
 for site in sites(game.info()):
  if game.pos(unit)==game.Winch.point(site.position) and not released(game,site):return site
 return {}

static func release(game,unit: Dictionary) -> Dictionary:
 var site=control(game,unit)
 if site.is_empty() or not game.wait_unit(unit):return {}
 game.story_seen.append(game.site_scene_token(site))
 return site
