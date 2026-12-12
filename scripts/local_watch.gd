extends RefCounted
## Local companies defend their own post during a separate phase.
const TEAM="local"
const JOBS=["Ranger","Knight","Vanguard"]
const GREEN="76bf9c"
const PATROL=2
const STATE=["x","y","hp","acted","moved","alerted","move_origin","frozen","asleep","silenced","exposed","overextended","venom_turns"]

static func unit_id(index: int) -> String:
 return "watch_%d"%index

static func represented(game,index: int) -> bool:
 return game.units.any(func(unit):return unit.team==TEAM and unit.id==unit_id(index))

static func profile(game,level: Dictionary,chapter: int,index: int) -> Dictionary:
 var aid=level.local_companies[index]
 var job=aid.get("job",JOBS[0])
 var unit=game.content.classes[job].duplicate(true)
 var experience=int(level.get("enemy_level",0))
 if experience<=0:experience=chapter+1
 var growth=maxi(0,experience-3)
 unit.hp+=growth*2;unit.pow+=growth
 unit.defense+=growth/2;unit.resistance+=growth/2;unit.max_hp=unit.hp
 unit.merge({"id":unit_id(index),"name":aid.company,"job":job,"team":TEAM,
  "item":game.DEFAULT_ITEMS[unit.weapon],"level":growth+1,"xp":0,"color":GREEN,
  "watch_post":index})
 game.normalize_equipment(unit)
 return unit

static func deploy(game):
 if not game.trials.flags.local_watch:return
 var level=game.info()
 var occupied=game.occupied_tiles()
 for index in level.get("local_companies",[]).size():
  var aid=level.local_companies[index]
  if (aid.token in game.story_seen)!=aid.seen:continue
  var post=game.Winch.point(aid.position)
  for offset in [Vector2i.ZERO,Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT]:
   var tile=post+offset
   if occupied.has(tile) or not Rect2i(Vector2i.ZERO,game.board_size()).has_point(tile) or game.terrain_profile(tile).move<=0:continue
   var unit=profile(game,level,game.chapter,index)
   unit.merge({"x":tile.x,"y":tile.y,"acted":false,"moved":false})
   occupied[tile]=unit;game.units.append(unit)
   break

static func plan(game,unit: Dictionary,tactics,free: Array,moves: Dictionary) -> Dictionary:
 var post=game.Winch.point(game.info().local_companies[int(unit.watch_post)].position)
 var here=game.pos(unit)
 var standards=game.mission_tiles()
 var foes=game.Fog.enemies(game)
 var best={"position":post if post in free else here,"action":"wait","target":"","alert":true}
 var best_value=0.0
 var probe=unit.duplicate()
 for point in free:
  var delta=(point-post).abs()
  if delta.x+delta.y>PATROL or (point!=post and point in standards):continue
  probe.x=point.x;probe.y=point.y
  for enemy in foes:
   if not game.can_attack(probe,enemy):continue
   var value=tactics.exchange_value(game,probe,enemy,game.forecast(probe,enemy))
   value-=float(moves[point])*.25
   if point==post:value+=8.0
   if value<=best_value:continue
   best_value=value
   best={"position":point,"action":"attack","target":enemy.id,"alert":true}
 return best

static func valid(game,data: Dictionary,level: Dictionary,unit: Dictionary) -> bool:
 if data.stage!="battle":return false
 var aid=level.get("local_companies",[])
 if not game.trials.integer(unit.get("watch_post"),0,aid.size()-1):return false
 var index=int(unit.watch_post)
 var order=aid[index]
 if (order.token in data.get("story_seen",[]))!=order.seen:return false
 var expected=profile(game,level,int(data.chapter),index)
 if not expected.keys().all(func(key):return key=="hp" or expected[key]==unit.get(key)):return false
 return unit.keys().all(func(key):return key in expected or key in STATE)
