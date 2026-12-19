extends RefCounted
## Civilians travel alongside military pieces, which can share and guard their square.
const STEPS=[Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]
const WALKER={"team":"player","job":"Civilian"}
const Tactics=preload("res://scripts/tactics.gd")
const REFUGE_EVENT="@refuge_"
const FREED_EVENT="@freed_"
const GUIDED_PREFIX="civilian_guided_"
const REFUGE_PREFIX="civilian_refuge_"
const HELD_PREFIX="civilian_held_"
const FREED_PREFIX="civilian_freed_"
const FERRY_EVENT="@ferried_"
const FERRY_PASSAGE_PREFIX="civilian_boat_"
const FERRY_SHELTER_PREFIX="civilian_landed_"

static func point(pair: Array) -> Vector2i:
 return Vector2i(int(pair[0]),int(pair[1]))

static func taken(chapter: int,id: String) -> String:
 return "civilian_taken_%d_%s"%[chapter,id]

static func guided(chapter: int,id: String) -> String:
 return "%s%d_%s"%[GUIDED_PREFIX,chapter,id]

static func sheltered_elsewhere(chapter: int,id: String) -> String:
 return "%s%d_%s"%[REFUGE_PREFIX,chapter,id]

static func held(chapter: int,id: String) -> String:
 return "%s%d_%s"%[HELD_PREFIX,chapter,id]

static func freed(chapter: int,id: String) -> String:
 return "%s%d_%s"%[FREED_PREFIX,chapter,id]

static func ferry_passage(chapter: int,id: String) -> String:
 return "%s%d_%s"%[FERRY_PASSAGE_PREFIX,chapter,id]

static func ferry_shelter(chapter: int,id: String) -> String:
 return "%s%d_%s"%[FERRY_SHELTER_PREFIX,chapter,id]

static func ferry_to(game,site: Dictionary,landing: Vector2i):
 var passage=ferry_passage(game.chapter,site.id)
 if passage not in game.story_seen:game.story_seen.append(passage)
 game.civilian_tiles[site.id]=[landing.x,landing.y]
 game.trials.log_event("%s crossed on the skiff."%site.escort.name)

static func holding_sites(level: Dictionary) -> Array:
 return level.get("site_scenes",[]).filter(func(site):return site.get("escort",{}).has("holding"))

static func begin_detentions(game):
 if not game.trials.flags.civilians:return
 for site in holding_sites(game.info()):
  if not site.has("opening_detention") or not detention_matches(site,game.story_seen):continue
  game.story_seen.append(taken(game.chapter,site.id))
  game.story_seen.append(held(game.chapter,site.id))

static func detention_matches(site: Dictionary,seen: Array) -> bool:
 if not site.has("opening_detention"):return true
 var condition: Dictionary=site.opening_detention
 return (condition.token in seen)==condition.seen

static func is_held(game,site: Dictionary) -> bool:
 return held(game.chapter,site.id) in game.story_seen

static func detained(game) -> Array:
 if not game.trials.flags.civilians:return []
 return holding_sites(game.info()).filter(func(site):return is_held(game,site))

static func outside_shelter(game) -> Array:
 return active(game)+detained(game)

static func active(game) -> Array:
 if not game.trials.flags.civilians:return []
 return game.info().get("site_scenes",[]).filter(func(site):
  if not site.has("escort") or (site.has("opening_detention") and freed(game.chapter,site.id) not in game.story_seen):return false
  return game.site_scene_token(site) not in game.story_seen and taken(game.chapter,site.id) not in game.story_seen and sheltered_elsewhere(game.chapter,site.id) not in game.story_seen)

static func position(game,site: Dictionary) -> Vector2i:
 if is_held(game,site):return point(site.escort.holding.position)
 return point(game.civilian_tiles.get(site.id,site.position))

static func destination(game,site: Dictionary) -> Vector2i:
 var escort=site.escort
 return point(escort.refuge.position if guided(game.chapter,site.id) in game.story_seen else escort.shelter)

static func guide_orders(game,unit: Dictionary) -> Array:
 if unit.team!="player" or game.phase!="player" or not game.can_act(unit):return []
 return active(game).filter(func(site):
  if not site.escort.has("refuge") or guided(game.chapter,site.id) in game.story_seen:return false
  var here=position(game,site)
  var delta=game.pos(unit)-here
  return absi(delta.x)+absi(delta.y)<=1 and game.Fog.known(game,here))

static func guide(game,unit: Dictionary,site: Dictionary) -> bool:
 if site not in guide_orders(game,unit) or not game.wait_unit(unit):return false
 game.story_seen.append(guided(game.chapter,site.id))
 game.trials.log_event("%s guided %s to %s."%[unit.name,site.escort.name,site.escort.refuge.name])
 return true

static func release_orders(game,unit: Dictionary) -> Array:
 if unit.team!="player" or game.phase!="player" or not game.can_act(unit) or game.Paper.is_runner(unit):return []
 var tile=game.pos(unit)
 if game.at(tile)!=unit:return []
 return detained(game).filter(func(site):return position(game,site)==tile)

static func release(game,unit: Dictionary,site: Dictionary) -> bool:
 if site not in release_orders(game,unit) or not game.wait_unit(unit):return false
 var tile=position(game,site)
 game.civilian_tiles[site.id]=[tile.x,tile.y]
 game.story_seen.erase(held(game.chapter,site.id))
 game.story_seen.erase(taken(game.chapter,site.id))
 var mark=freed(game.chapter,site.id)
 if mark not in game.story_seen:game.story_seen.append(mark)
 game.trials.log_event("%s freed %s from %s."%[unit.name,site.escort.name,site.escort.holding.name])
 return true

static func settle(game):
 for site in holding_sites(game.info()):game.story_seen.erase(held(game.chapter,site.id))
 for site in game.info().get("site_scenes",[]):
  if site.has("escort"):game.story_seen.erase(ferry_passage(game.chapter,site.id))

static func near(game,team: String,tile: Vector2i,visible=null) -> bool:
 for unit in game.living(team):
  if team=="enemy" and unit.weapon=="staff":continue
  var position=game.pos(unit)
  if visible!=null and not visible.has(position):continue
  var delta=position-tile
  if absi(delta.x)+absi(delta.y)<=1:return true
 return false

static func step_preview(game,site: Dictionary) -> Array[Vector2i]:
 var here=position(game,site)
 var visible=game.Fog.sight(game) if game.Fog.active(game) else null
 if visible!=null and not visible.has(here):return []
 if near(game,"enemy",here,visible) and not near(game,"player",here):return []
 var next=next_tile(game,site,visible)
 if next==here:return []
 return [here,next]

static func shelter_guard(game,site: Dictionary,visible=null):
 var goal=destination(game,site)
 if visible!=null and not visible.has(goal):return null
 var occupant=game.at(goal)
 return occupant if occupant!=null and occupant.team=="enemy" and occupant.hp>0 else null

static func next_tile(game,site: Dictionary,visible=null) -> Vector2i:
 var here=position(game,site);var goal=destination(game,site)
 if here==goal or (visible!=null and not visible.has(goal)):return here
 var blocked=shelter_guard(game,site,visible)!=null
 if blocked and not site.escort.get("approach_occupied_shelter",false):return here
 var costs=Tactics.new().distance_field(game,WALKER,[goal],visible)
 var least=INF;var next=here
 for step in STEPS:
  var candidate=here+step
  if not costs.has(candidate) or (blocked and candidate==goal):continue
  var distance=float(costs[candidate])+game.travel_cost(WALKER,game.terrain(candidate),candidate)
  if distance<least:least=distance;next=candidate
 if costs.has(here) and least>costs[here]:return here
 return next

static func advance(game) -> Array:
 var updates=[]
 for site in active(game):
  var here=position(game,site);var next=next_tile(game,site)
  var alternate=guided(game.chapter,site.id) in game.story_seen
  var status="moving"
  if near(game,"enemy",here) and not near(game,"player",here):
   game.story_seen.erase(ferry_passage(game.chapter,site.id))
   game.story_seen.append(taken(game.chapter,site.id))
   if site.escort.has("holding"):
    game.story_seen.append(held(game.chapter,site.id));status="held"
   else:status="taken"
  elif next==destination(game,site):
   game.story_seen.append(sheltered_elsewhere(game.chapter,site.id) if alternate else game.site_scene_token(site));status="safe"
   var passage=ferry_passage(game.chapter,site.id)
   if passage in game.story_seen:
    game.story_seen.erase(passage)
    game.story_seen.append(ferry_shelter(game.chapter,site.id))
   if game.Readings.holding(game):game.story_seen.append(game.Readings.covered_token(game.chapter,site.id))
  elif next==here:status="waiting"
  if status in ["safe","taken","held"]:game.civilian_tiles.erase(site.id)
  else:game.civilian_tiles[site.id]=[next.x,next.y]
  var text=site.escort.name+" reached "+(site.escort.refuge.name if alternate else "shelter")+"." if status=="safe" else site.escort.name+" fell into enemy hands." if status=="taken" else ""
  if status=="held":text="%s was taken to %s."%[site.escort.name,site.escort.holding.name]
  if not text.is_empty():game.trials.log_event(text)
  if status=="waiting":
   var visible=game.Fog.sight(game) if game.Fog.active(game) else null
   var guard=shelter_guard(game,site,visible)
   if guard!=null and (visible==null or visible.has(here)):
    text="%s waits. %s holds the shelter."%[site.escort.name,guard.name]
  var lines=[]
  if status=="safe":lines=site.escort.refuge.get("lines",[]) if alternate else site.lines
  updates.append({"id":site.id,"lines":lines,"name":site.escort.name,"status":status,"from":here,"to":here if status in ["taken","held"] else next,"notice":text})
 return updates

static func valid_ferry_history(chapters: Array,chapter: int,stage: String,seen: Array,tiles: Dictionary) -> bool:
 var marks=seen.filter(func(mark):return mark.begins_with(FERRY_PASSAGE_PREFIX) or mark.begins_with(FERRY_SHELTER_PREFIX))
 if marks.is_empty():return true
 var allowed={}
 for index in range(chapter+1):
  var sites=chapters[index].get("site_scenes",[])
  if not sites.any(func(site):return site.get("ferry",{}).get("escort",false)):continue
  for site in sites:
   if not site.has("escort"):continue
   var safe="site_scene_%d_%s"%[index,site.id] in seen or sheltered_elsewhere(index,site.id) in seen
   var detained=taken(index,site.id) in seen
   if safe and not detained:allowed[ferry_shelter(index,site.id)]=true
   if index==chapter and stage=="battle" and tiles.has(site.id) and not safe and not detained:
    allowed[ferry_passage(index,site.id)]=true
 for mark in marks:
  if not allowed.erase(mark):return false
 return true

static func valid_detentions(chapters: Array,chapter: int,stage: String,seen: Array) -> bool:
 var allowed={}
 for index in range(chapter+1):
  for site in holding_sites(chapters[index]):
   var mark=held(index,site.id)
   if not detention_matches(site,seen):
    if taken(index,site.id) in seen or "site_scene_%d_%s"%[index,site.id] in seen:return false
    continue
   allowed[freed(index,site.id)]=true
   if index==chapter and stage=="battle" and taken(index,site.id) in seen:
    var arrived="site_scene_%d_%s"%[index,site.id] in seen or sheltered_elsewhere(index,site.id) in seen
    if not arrived:allowed[mark]=true
 for mark in seen:
  if (mark.begins_with(HELD_PREFIX) or mark.begins_with(FREED_PREFIX)) and (not allowed.has(mark) or seen.count(mark)!=1):return false
 return true

static func valid_refuges(chapters: Array,chapter: int,seen: Array) -> bool:
 var allowed={}
 for index in range(chapter+1):
  for site in chapters[index].get("site_scenes",[]):
   if not site.get("escort",{}).has("refuge"):continue
   var order=guided(index,site.id);var arrival=sheltered_elsewhere(index,site.id);var ordinary="site_scene_%d_%s"%[index,site.id]
   allowed[order]=true;allowed[arrival]=true
   if arrival in seen and (order not in seen or taken(index,site.id) in seen):return false
   if order in seen and ordinary in seen:return false
 return not seen.any(func(mark):return (mark.begins_with(GUIDED_PREFIX) or mark.begins_with(REFUGE_PREFIX)) and not allowed.has(mark))

static func valid(game,data: Dictionary) -> bool:
 var tiles=data.get("civilian_tiles",{})
 if not tiles is Dictionary:return false
 if tiles.is_empty():return true
 if data.stage!="battle":return false
 var level=game.content.chapters[int(data.chapter)]
 for id in tiles:
  var sites=level.get("site_scenes",[]).filter(func(site):return site.id==id and site.has("escort"))
  if sites.is_empty():return false
  var coords=tiles[id]
  if not coords is Array or coords.size()!=2 or not game.trials.integer(coords[1],0,level.map.size()-1) or not game.trials.integer(coords[0],0,level.map[0].length()-1):return false
  var seen=data.get("story_seen",[])
  if sites[0].has("opening_detention") and freed(int(data.chapter),id) not in seen:return false
  if game.field_terrain(level,point(coords),int(data.chapter),seen) in ["#","~"] or "site_scene_%d_%s"%[int(data.chapter),id] in seen or taken(int(data.chapter),id) in seen or sheltered_elsewhere(int(data.chapter),id) in seen:return false
 return true
