extends RefCounted
## A marked floodplain takes a predictable, nonlethal surge after the enemy phase.
## The schedule follows battle turns, so resuming a committed phase needs no separate clock.

static func active(game) -> bool:
 if not game.trials.flags.flood_surges or not game.info().has("flood"):return false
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

static func next_surge(flood: Dictionary,turn: int) -> int:
 var first=int(flood.first)
 if turn<=first:return first
 return turn+posmod(first-turn,int(flood.interval))

static func forecast(game) -> String:
 var due=next_surge(game.info().flood,game.turn)
 return "High water after this enemy phase" if due==game.turn else "High water after enemy phase %d"%due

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
