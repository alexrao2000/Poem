extends RefCounted
## Commands follow the standing leader's current tile. Rebuilding them from
## battle positions keeps the rule consistent across saves and phase recall.

const DISTANCE=3
const HIT=10
const Overlay=preload("res://scripts/map_overlay.gd")
const SIDES=[Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]

static func is_leader(unit: Dictionary) -> bool:
 return unit.get("id","")=="lyra" if unit.get("team","")=="player" else unit.get("boss",false)

static func available(game,unit: Dictionary) -> bool:
 return unit.hp>0 and unit.get("carried_by","").is_empty() and not game.Press.part(unit) and not game.Conditions.has(game,unit,"asleep") and not game.Conditions.has(game,unit,"disoriented")

static func leads(game,unit: Dictionary) -> bool:
 return game.trials.flags.command_range and is_leader(unit) and available(game,unit)

static func receives(game,unit: Dictionary) -> bool:
 return not is_leader(unit) and unit.weapon!="staff" and available(game,unit)

static func source_for(game,unit: Dictionary,position=null) -> Dictionary:
 if not game.trials.flags.command_range or not receives(game,unit):return {}
 var point: Vector2i=game.pos(unit) if position==null else position
 var nearest=DISTANCE+1
 var source={}
 for leader in game.units:
  if leader.team!=unit.team or not leads(game,leader):continue
  var delta=game.pos(leader)-point
  var steps=absi(delta.x)+absi(delta.y)
  if steps>=nearest:continue
  nearest=steps;source=leader
 return source

static func in_range(point: Vector2i,center: Vector2i) -> bool:
 var offset=(point-center).abs()
 return offset.x+offset.y<=DISTANCE

static func describe(game,unit: Dictionary) -> String:
 if leads(game,unit):return "Nearby troops gain +%d HIT within %d tiles."%[HIT,DISTANCE]
 var source=source_for(game,unit)
 if source.is_empty():return ""
 if source.team=="enemy" and not game.Fog.known(game,game.pos(source)):return "Field orders · +%d HIT"%HIT
 return "%s’s orders · +%d HIT"%[source.name,HIT]

static func move_note(game,unit: Dictionary,destination: Vector2i,uncertain: bool) -> String:
 if not game.trials.flags.command_range:return ""
 var opening="If reached" if uncertain else "After moving"
 if leads(game,unit):
  var gained=[];var lost=[]
  for ally in game.living(unit.team):
   if not receives(game,ally):continue
   var was=in_range(game.pos(ally),game.pos(unit));var will=in_range(game.pos(ally),destination)
   if will and not was:gained.append(ally.name)
   if was and not will:lost.append(ally.name)
  var changes=PackedStringArray()
  if gained.size()==1:changes.append(gained[0]+" gains orders")
  elif gained.size()>1:changes.append("%d allies gain orders"%gained.size())
  if lost.size()==1:changes.append(lost[0]+" loses orders")
  elif lost.size()>1:changes.append("%d allies lose orders"%lost.size())
  return "" if changes.is_empty() else opening+" · "+", ".join(changes)
 var was=not source_for(game,unit).is_empty()
 var will=not source_for(game,unit,destination).is_empty()
 if was==will:return ""
 return opening+" · "+("Gains +%d HIT"%HIT if will else "Leaves command range")

static func draw(parent: Node3D,game,source: Dictionary,center: Vector2i,elevation: Callable,projected=false):
 var bounds=Rect2i(Vector2i.ZERO,game.board_size())
 var limited=game.Fog.active(game)
 var sight=game.Fog.sight(game) if limited else {}
 var seen=func(point: Vector2i):return bounds.has_point(point) and (not limited or sight.has(point))
 if not seen.call(center):return
 var ink=Color("9be3cf") if source.team=="player" else Color("f4aa87")
 ink.a=.89 if projected else .72
 var edge=SurfaceTool.new();edge.begin(Mesh.PRIMITIVE_TRIANGLES)
 var marked=false
 for y in range(-DISTANCE,DISTANCE+1):
  for x in range(-DISTANCE,DISTANCE+1):
   var tile=center+Vector2i(x,y)
   if not in_range(tile,center) or not seen.call(tile):continue
   for side in SIDES:
    if in_range(tile+side,center):continue
    var width=.29 if projected else .45
    var half=Vector2(.023,width) if side.x!=0 else Vector2(width,.023)
    Overlay.rectangle(edge,Vector2(tile)+Vector2(side)*.47,half,elevation.call(tile)+.085,ink)
    marked=true
 for ally in game.living(source.team):
  var tile: Vector2i=game.pos(ally)
  if receives(game,ally) and in_range(tile,center) and seen.call(tile):
   Overlay.rectangle(edge,Vector2(tile)+Vector2(0,.30),Vector2(.28,.053),elevation.call(tile)+.088,ink)
   marked=true
 if marked:
  Overlay.finish(parent,edge,"ProjectedCommand" if projected else "CommandRange")
