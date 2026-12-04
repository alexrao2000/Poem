extends RefCounted
## Civilians travel alongside military pieces, which can share and guard their square.
const STEPS=[Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]
const WALKER={"team":"player","job":"Civilian"}
const Tactics=preload("res://scripts/tactics.gd")

static func point(pair: Array) -> Vector2i:
 return Vector2i(int(pair[0]),int(pair[1]))

static func taken(chapter: int,id: String) -> String:
 return "civilian_taken_%d_%s"%[chapter,id]

static func active(game) -> Array:
 if not game.trials.flags.civilians:return []
 return game.info().get("site_scenes",[]).filter(func(site):
  return site.has("escort") and game.site_scene_token(site) not in game.story_seen and taken(game.chapter,site.id) not in game.story_seen)

static func position(game,site: Dictionary) -> Vector2i:
 return point(game.civilian_tiles.get(site.id,site.position))

static func near(game,team: String,tile: Vector2i) -> bool:
 for unit in game.living(team):
  if team=="enemy" and unit.weapon=="staff":continue
  var delta=game.pos(unit)-tile
  if absi(delta.x)+absi(delta.y)<=1:return true
 return false

static func next_tile(game,site: Dictionary) -> Vector2i:
 var here=position(game,site);var goal=point(site.escort.shelter)
 if here==goal:return here
 var occupant=game.at(goal)
 if occupant!=null and occupant.team=="enemy" and occupant.hp>0:return here
 var costs=Tactics.new().distance_field(game,WALKER,[goal])
 var least=INF;var next=here
 for step in STEPS:
  var candidate=here+step
  if not costs.has(candidate):continue
  var distance=float(costs[candidate])+game.travel_cost(WALKER,game.terrain(candidate))
  if distance<least:least=distance;next=candidate
 if costs.has(here) and least>costs[here]:return here
 return next

static func advance(game) -> Array:
 var updates=[]
 for site in active(game):
  var here=position(game,site);var next=next_tile(game,site)
  var status="moving"
  if near(game,"enemy",here) and not near(game,"player",here):
   game.story_seen.append(taken(game.chapter,site.id));status="taken"
  elif next==point(site.escort.shelter):
   game.story_seen.append(game.site_scene_token(site));status="safe"
   if game.Readings.holding(game):game.story_seen.append(game.Readings.covered_token(game.chapter,site.id))
  elif next==here:status="waiting"
  if status in ["safe","taken"]:game.civilian_tiles.erase(site.id)
  else:game.civilian_tiles[site.id]=[next.x,next.y]
  var text=site.escort.name+" reached shelter." if status=="safe" else site.escort.name+" was detained." if status=="taken" else ""
  if not text.is_empty():game.trials.log_event(text)
  updates.append({"id":site.id,"lines":site.lines if status=="safe" else [],"name":site.escort.name,"status":status,"from":here,"to":here if status=="taken" else next,"notice":text})
 return updates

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
  if game.field_terrain(level,point(coords),int(data.chapter),seen) in ["#","~"] or "site_scene_%d_%s"%[int(data.chapter),id] in seen or taken(int(data.chapter),id) in seen:return false
 return true
