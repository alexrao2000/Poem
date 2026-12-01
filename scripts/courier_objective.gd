extends RefCounted
## A dispatch starts at the objective tile. Its holder and any drop persist
## independently of the switch, so toggling the experiment cannot teleport it.
static func active(game) -> bool:
 return game.trials.flags.courier and game.info().has("dispatch")

static func destination(game) -> Vector2i:
 var point=game.info().dispatch.destination
 return Vector2i(point[0],point[1])

static func position(game) -> Vector2i:
 if game.dispatch.has("carrier"):
  for unit in game.units:
   if unit.id==game.dispatch.carrier:return game.pos(unit)
 if game.dispatch.has("ground"):
  var point=game.dispatch.ground
  return Vector2i(point[0],point[1])
 return game.objective_position()

static func carrying(game,unit: Dictionary) -> bool:
 return game.dispatch.get("carrier","")==unit.id

static func action(game,unit: Dictionary) -> String:
 if not active(game) or not game.can_act(unit) or unit.team!="player" or game.dispatch.has("delivered"):return ""
 if carrying(game,unit):return "deliver" if game.pos(unit)==destination(game) else ""
 if game.dispatch.has("carrier"):return ""
 var tile=position(game)
 var distance=game.pos(unit)-tile
 if game.pos(unit)==tile:return "collect"
 if game.dispatch.has("ground") and absi(distance.x)+absi(distance.y)==1:
  var occupant=game.at(tile)
  if occupant==null or occupant.team=="player":return "collect"
 return ""

static func take_action(game,unit: Dictionary) -> bool:
 var command=action(game,unit)
 if command.is_empty():return false
 game.dispatch={"delivered":true} if command=="deliver" else {"carrier":unit.id}
 if command=="deliver":record_delivery(game)
 unit.acted=true
 return true

static func record_delivery(game):
 var outcomes=preload("res://scripts/story_outcomes.gd")
 var key=outcomes.token(game.chapter,outcomes.DISPATCH)
 if key not in game.story_seen:game.story_seen.append(key)

static func drop_on_fall(game,unit: Dictionary):
 if carrying(game,unit):game.dispatch={"ground":[unit.x,unit.y]}

static func valid(game,save: Dictionary) -> bool:
 if not save.has("dispatch"):return true
 var state=save.dispatch
 var level=game.content.chapters[int(save.chapter)]
 if save.stage!="battle" or not level.has("dispatch") or not state is Dictionary or state.size()!=1:return false
 if state.has("delivered"):return state.delivered is bool and state.delivered
 if state.has("carrier"):
  return save.units.any(func(unit):return unit.team=="player" and unit.hp>0 and unit.id==state.carrier and unit.get("carried_by","").is_empty())
 var tile=state.get("ground")
 if not tile is Array or tile.size()!=2:return false
 if not game.trials.integer(tile[0],0,level.map[0].length()-1) or not game.trials.integer(tile[1],0,level.map.size()-1):return false
 return game.field_terrain(level,Vector2i(tile[0],tile[1]),int(save.chapter),save.get("story_seen",[])) not in ["#","~"]
