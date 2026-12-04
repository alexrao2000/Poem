extends RefCounted
## Dispatches can start apart from the objective. Their holder and drop persist
## independently of the switch, so toggling the experiment cannot teleport it.
static func active(game) -> bool:
 return game.trials.flags.courier and game.info().has("dispatch")

static func required(level: Dictionary) -> bool:
 return level.has("dispatch") and not level.dispatch.get("optional",false)

static func pending(game) -> bool:
 return active(game) and not game.dispatch.get("delivered",false)

static func pickup(level: Dictionary) -> Vector2i:
 var tile=level.dispatch.get("pickup",level.objective_position)
 return Vector2i(tile[0],tile[1])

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
 return pickup(game.info())

static func carrying(game,unit: Dictionary) -> bool:
 return game.dispatch.get("carrier","")==unit.id

static func action(game,unit: Dictionary) -> String:
 if not pending(game) or not game.can_act(unit) or unit.team!="player" or game.Paper.is_runner(unit):return ""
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
 if not carrying(game,unit):return
 var point=game.pos(unit)
 if game.terrain(point)=="~":
  var start=pickup(game.info());var nearest=start
  var cells=[start];var seen={start:true};var index=0
  while index<cells.size():
   var tile=cells[index];index+=1
   if tile.distance_squared_to(point)<nearest.distance_squared_to(point):nearest=tile
   for direction in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
    var neighbor=tile+direction
    if not seen.has(neighbor) and game.terrain(neighbor) not in ["~","#"]:
     seen[neighbor]=true;cells.append(neighbor)
  point=nearest
 game.dispatch={"ground":[point.x,point.y]}

static func valid(game,save: Dictionary) -> bool:
 if not save.has("dispatch"):return true
 var state=save.dispatch
 var level=game.content.chapters[int(save.chapter)]
 if save.stage!="battle" or not level.has("dispatch") or not state is Dictionary or state.size()!=1:return false
 if state.has("delivered"):return state.delivered is bool and state.delivered
 if state.has("carrier"):
  return save.units.any(func(unit):return unit.team=="player" and not game.Paper.is_runner(unit) and unit.hp>0 and unit.id==state.carrier and unit.get("carried_by","").is_empty())
 var tile=state.get("ground")
 if not tile is Array or tile.size()!=2:return false
 if not game.trials.integer(tile[0],0,level.map[0].length()-1) or not game.trials.integer(tile[1],0,level.map.size()-1):return false
 return game.field_terrain(level,Vector2i(tile[0],tile[1]),int(save.chapter),save.get("story_seen",[])) not in ["#","~"]
