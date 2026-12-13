extends RefCounted
## Marked keyholders have an order to take a chest and carry it off the field.

static func token(chapter: int,id: String,outcome: String) -> String:
 return "raid_%s_%d_%s"%[outcome,chapter,id]

static func state(game,site: Dictionary) -> String:
 if token(game.chapter,site.id,"escaped") in game.story_seen:return "escaped"
 if token(game.chapter,site.id,"carried") in game.story_seen:return "carried"
 return ""

static func sites(level: Dictionary) -> Array:
 return level.get("site_scenes",[]).filter(func(site):return site.get("chest",{}).has("raid"))

static func pending(game,site: Dictionary) -> bool:
 return game.Treasure.stocked(site,game.story_seen) and game.site_scene_token(site) not in game.story_seen and game.Treasure.key_token(game,site) not in game.story_seen and state(game,site)!="escaped"

static func holder_order(game,foe: Dictionary) -> Dictionary:
 if foe.team!="enemy" or not game.trials.flags.treasure or not game.trials.flags.chest_raids:return {}
 for site in sites(game.info()):
  if foe.name==site.chest.keeper and pending(game,site):return site
 return {}

static func exit_point(site: Dictionary) -> Vector2i:
 var coords=site.chest.raid.exit
 return Vector2i(int(coords[0]),int(coords[1]))

static func visible_exits(game,sight=null) -> Dictionary:
 var exits={}
 if not game.trials.flags.treasure or not game.trials.flags.chest_raids:return exits
 var limited=game.Fog.active(game)
 var seen=game.Fog.sight(game) if limited and sight==null else sight
 for site in sites(game.info()):
  var tile=exit_point(site)
  if not pending(game,site) or (limited and not seen.has(tile)):continue
  if not exits.has(tile):exits[tile]=[]
  exits[tile].append(site.chest.name)
 return exits

static func destination(game,site: Dictionary) -> Vector2i:
 if state(game,site)=="carried":return exit_point(site)
 var coords=site.position
 return Vector2i(int(coords[0]),int(coords[1]))

static func raid_turn(game,site: Dictionary,from_camp=false) -> int:
 return game.raid_order_turn(int(site.chest.raid.turn),from_camp)

static func execute(game,foe: Dictionary) -> String:
 var site=holder_order(game,foe)
 if site.is_empty() or not game.can_act(foe) or game.turn<raid_turn(game,site) or game.pos(foe)!=destination(game,site):return ""
 if state(game,site)=="carried":
  mark_escape(game,site)
  game.units.erase(foe)
  game.DeathDoor.release_passenger(game,foe)
  return foe.name+" escaped with the "+site.chest.name+"."
 game.story_seen.append(token(game.chapter,site.id,"carried"))
 foe.acted=true
 var report=foe.name+" took the "+site.chest.name+"."
 game.trials.log_event(report)
 return report

static func mark_escape(game,site: Dictionary):
 game.story_seen.erase(token(game.chapter,site.id,"carried"))
 game.story_seen.erase(game.Treasure.key_token(game,site))
 game.story_seen.append(token(game.chapter,site.id,"escaped"))
 game.trials.log_event(site.chest.keeper+" escaped with the "+site.chest.name+".")

static func carried_chest(game,foe: Dictionary) -> Dictionary:
 if foe.team!="enemy":return {}
 for site in sites(game.info()):
  if site.chest.keeper==foe.name and state(game,site)=="carried":return site
 return {}

static func recover(game,foe: Dictionary) -> bool:
 var site=carried_chest(game,foe)
 if site.is_empty():return false
 game.story_seen.erase(token(game.chapter,site.id,"carried"))
 game.story_seen.erase(game.Treasure.key_token(game,site))
 game.story_seen.append(game.site_scene_token(site))
 var ingots=int(site.chest.ingots)
 game.trials.log_event("Recovered the %s and %d %s."%[site.chest.name,ingots,"ingot" if ingots==1 else "ingots"])
 return true

static func settle(game):
 for site in sites(game.info()):
  if state(game,site)=="carried":mark_escape(game,site)

static func reset_transit(game):
 for site in sites(game.info()):game.story_seen.erase(token(game.chapter,site.id,"carried"))

static func valid(game,data: Dictionary) -> bool:
 var seen=data.get("story_seen",[])
 for chapter in game.content.chapters.size():
  for site in sites(game.content.chapters[chapter]):
   var carried=token(chapter,site.id,"carried") in seen
   var escaped=token(chapter,site.id,"escaped") in seen
   if not carried and not escaped:continue
   if chapter>int(data.chapter) or (carried and escaped) or not game.Treasure.stocked(site,seen) or "site_scene_%d_%s"%[chapter,site.id] in seen:return false
   if carried:
    if data.stage!="battle" or int(data.chapter)!=chapter:return false
    if not data.units.any(func(unit):return unit.team=="enemy" and unit.hp>0 and unit.name==site.chest.keeper):return false
 return true
