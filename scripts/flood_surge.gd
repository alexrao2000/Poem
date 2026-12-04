extends RefCounted
## Authored water and steam hazards deal predictable, nonlethal damage.
## The schedule follows battle turns, so resuming a committed phase needs no separate clock.

static func is_steam(level: Dictionary) -> bool:
 return level.get("flood",{}).get("kind","water")=="steam"

static func is_ink(level: Dictionary) -> bool:
 return level.has("flood") and level.get("field_setting","")=="storybook" and not is_steam(level)

static func enabled(game,level: Dictionary) -> bool:
 return level.has("flood") and game.trials.flags.get("steam_vents" if is_steam(level) else "flood_surges",false)

static func warning_name(level: Dictionary) -> String:
 if is_ink(level):return "Ink tide"
 return "Steam discharge" if is_steam(level) else "High water"

static func active(game) -> bool:
 if not enabled(game,game.info()):return false
 var stop=stop_scene(game.info())
 return stop.is_empty() or game.site_scene_token({"id":stop}) not in game.story_seen

static func stop_scene(level: Dictionary) -> String:
 return level.get("flood",{}).get("stop_scene","")

static func stop_position(level: Dictionary) -> Vector2i:
 var stop=stop_scene(level)
 if not stop.is_empty():
  for scene in level.get("site_scenes",[]):
   if scene.id==stop:return Vector2i(scene.position[0],scene.position[1])
 return Vector2i(-1,-1)

static func points(flood: Dictionary) -> Array[Vector2i]:
 var tiles: Array[Vector2i]=[]
 for pair in flood.tiles:tiles.append(Vector2i(pair[0],pair[1]))
 return tiles

static func known_points(game) -> Array[Vector2i]:
 var tiles=points(game.info().flood)
 if is_ink(game.info()) and game.Fog.active(game):
  var sight=game.Fog.sight(game)
  tiles.assign(tiles.filter(func(tile):return sight.has(tile)))
 return tiles

static func next_surge(flood: Dictionary,turn: int) -> int:
 var first=int(flood.first)
 if turn<=first:return first
 return turn+posmod(first-turn,int(flood.interval))

static func forecast(game) -> String:
 var due=next_surge(game.info().flood,game.turn)
 var timing="this enemy phase" if due==game.turn else "enemy phase %d"%due
 return warning_name(game.info())+" after "+timing

static func imminent(game) -> bool:
 return active(game) and next_surge(game.info().flood,game.turn)==game.turn

static func damage(unit: Dictionary,flood: Dictionary) -> int:
 return mini(int(flood.damage),maxi(0,int(unit.hp)-1)) if unit.get("carried_by","").is_empty() and not unit.get("airborne",false) else 0

static func risk(game,unit: Dictionary) -> Dictionary:
 var costs={}
 if imminent(game):
  var cost=.4*damage(unit,game.info().flood)
  for tile in points(game.info().flood):costs[tile]=cost
 return costs

static func apply(game) -> Dictionary:
 if game.phase!="enemy" or not imminent(game):return {}
 var flood=game.info().flood
 var tiles=points(flood);var losses={}
 for unit in game.units:
  if game.pos(unit) not in tiles:continue
  var harm=damage(unit,flood)
  if harm>0:
   unit.hp-=harm;losses[unit.id]=harm
 return {"tiles":tiles,"losses":losses}
