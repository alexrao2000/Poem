extends RefCounted
## A primary commander can withdraw through a marked edge square.
const EVENT="@commander_escaped"
const PREFIX="commander_escape_"
const ID="enemy_0"

static func order(game) -> Dictionary:
 return game.info().get("commander_withdrawal",{})

static func token(chapter: int) -> String:
 return PREFIX+str(chapter)

static func escaped(game) -> bool:
 return token(game.chapter) in game.story_seen

static func commander(game) -> Dictionary:
 for unit in game.units:
  if unit.id==ID and unit.team=="enemy" and unit.get("boss",false) and unit.hp>0:return unit
 return {}

static func pending(game) -> bool:
 return game.trials.flags.commander_withdrawal and not order(game).is_empty() and not commander(game).is_empty()

static func ready(game,unit: Dictionary) -> bool:
 return unit.id==ID and unit.team=="enemy" and unit.get("boss",false) and game.trials.flags.commander_withdrawal and not order(game).is_empty() and game.turn>=int(order(game).turn)

static func exit_tile(game) -> Vector2i:
 return game.Winch.point(order(game).exit)

static func depart(game,unit: Dictionary) -> bool:
 if not ready(game,unit) or game.phase!="enemy" or game.pos(unit)!=exit_tile(game):return false
 if not game.wait_unit(unit):return false
 game.units.erase(unit)
 game.story_seen.append(token(game.chapter))
 return true

static func lost(game) -> bool:
 return order(game).get("failure",false) and escaped(game)

static func valid_history(game,data: Dictionary) -> bool:
 var seen=data.get("story_seen",[])
 var chapter=int(data.chapter)
 for entry in seen:
  if not entry.begins_with(PREFIX):continue
  var number=entry.trim_prefix(PREFIX)
  if not number.is_valid_int():return false
  var index=int(number)
  if index<0 or index>chapter or entry!=token(index) or seen.count(entry)!=1:return false
  var route=game.content.chapters[index].get("commander_withdrawal",{})
  if route.is_empty():return false
  if index==chapter and data.stage=="battle":
   if data.turn<int(route.turn) or data.units.any(func(unit):return unit is Dictionary and unit.get("id")==ID):return false
 return true
