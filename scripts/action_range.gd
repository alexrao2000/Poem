extends RefCounted

static func offsets(minimum: int, maximum: int, bounds: int) -> Array[Vector2i]:
 var result: Array[Vector2i]=[]
 var extent=mini(bounds,maximum)
 for y in range(-extent,extent+1):
  for x in range(-extent,extent+1):
   var distance=absi(x)+absi(y)
   if distance>=minimum and distance<=maximum:result.append(Vector2i(x,y))
 return result

# Project equipped action range from legal stopping cells. This is a read-only
# preview: it never moves a unit or resolves an attack/heal to discover reach.
static func tiles(game,unit: Dictionary,origins: Dictionary) -> Dictionary:
 var result={}
 var item=game.item_for(unit)
 if game.Press.part(unit) or not game.weapon_ready(unit,item):return result
 var reach=int(item.max_range)
 var steps=offsets(int(item.min_range),reach,reach)
 var aim=game.pos(unit)
 var extended=game.long_sight_range(unit)
 var distant_step=offsets(extended,extended,extended) if extended>reach else []
 var water=game.Flight.water_targets(game)
 var occupants=game.occupied_tiles()
 for origin in origins:
  var occupied=occupants.get(origin)
  if occupied!=null and occupied.id!=unit.id:continue
  if game.travel_cost(unit,game.terrain(origin))==0:continue
  for step in (steps+distant_step if origin==aim and not distant_step.is_empty() else steps):
   var point=origin+step
   var terrain=game.terrain(point)
   if not result.has(point) and terrain!="#" and (terrain!="~" or water):result[point]=true
 return result
