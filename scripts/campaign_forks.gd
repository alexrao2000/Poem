extends RefCounted
## One company leads one of two operations. The other road belongs to the local
## crews. A sealed choice survives option changes, suspends and the reunion.
const EVENTS=["@first_road","@second_road"]

static func token(source: int,road: int) -> String:
 return "march_%d_%d"%[source,road]

static func chosen(seen: Array,source: int) -> int:
 for road in 2:
  if token(source,road) in seen:return road
 return -1

static func offered(game) -> bool:
 return game.trials.flags.route_choices and game.info().has("march_fork") and chosen(game.story_seen,game.chapter)<0

static func next_chapter(game) -> int:
 for offset in 3:
  var source=int(game.chapter)-offset
  if source<0 or not game.content.chapters[source].has("march_fork"):continue
  var road=chosen(game.story_seen,source)
  if road<0:continue
  if offset==0:return source+1+road
  if offset==road+1:return source+3
 return game.chapter+1

static func local_fronts(game) -> Array:
 var result=[]
 for source in game.content.chapters.size():
  if not game.content.chapters[source].has("march_fork"):continue
  var road=chosen(game.story_seen,source)
  if road>=0:result.append(source+2-road)
 return result

static func intercepted(chapters: Array,chapter: int,seen: Array) -> String:
 var source=chapter-3
 if source<0 or not chapters[source].has("march_fork"):return ""
 var road=chosen(seen,source)
 return chapters[source].march_fork.roads[road].get("stop_reserve","") if road>=0 else ""

static func valid_history(chapters: Array,chapter: int,seen: Array) -> bool:
 var allowed={}
 for source in chapters.size():
  if not chapters[source].has("march_fork"):continue
  var used=false
  for road in 2:
   var mark=token(source,road)
   if mark not in seen:continue
   if used or chapter<source+1+road or chapter==source+2-road:return false
   used=true;allowed[mark]=true
 for mark in seen:
  if str(mark).begins_with("march_") and not allowed.has(mark):return false
 return true
