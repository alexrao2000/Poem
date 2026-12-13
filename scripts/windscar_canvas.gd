extends RefCounted
## The guides hang the salvaged cloth beside the opening bend.

const Cloth=preload("res://scripts/wind_cloth.gd")
const Surface=preload("res://scripts/map_surface.gd")
const NAME=&"WindscarCanvas"
const FABRIC=Vector2(1.64,.79)
const CENTER_HEIGHT=.81
const APPROACH_EVENT="_salt_pier_windbreak"

static func approach(game) -> Array:
 if game.info().get("place","")!="Windscar Pass":return []
 for route in game.forward_approaches(game.info(),game.story_seen):
  if route.token.ends_with(APPROACH_EVENT):return route.positions
 return []

static func map_anchor(positions: Array) -> Vector2:
 var midpoint=Vector2.ZERO
 for point in positions:midpoint+=Vector2(point[0],point[1])
 return midpoint/positions.size()+Vector2(0,-.53)

static func map(scenery,parent: Node3D,game):
 var positions=approach(game)
 if positions.is_empty():return
 var anchor=map_anchor(positions)
 var at=Vector2i(anchor.round())
 var canvas=build(scenery,parent,Vector3(anchor.x,Surface.height_at(game,at),anchor.y),.10,1.0)
 canvas.set_meta("approach_tiles",positions.map(func(tile):return game.Winch.point(tile)))

static func refresh_sight(parent: Node3D,limited: bool,seen: Dictionary):
 var canvas=parent.get_node_or_null(NodePath(NAME))
 if canvas!=null:canvas.visible=not limited or canvas.get_meta("approach_tiles").any(func(tile):return seen.has(tile))

static func arena_context(game,midpoint: Vector2,axis: Vector2) -> Dictionary:
 var positions=approach(game)
 if positions.is_empty():return {}
 var offset=map_anchor(positions)-midpoint
 if offset.length_squared()>8.0:return {}
 if game.Fog.active(game):
  var seen=game.Fog.sight(game)
  if not positions.any(func(tile):return seen.has(game.Winch.point(tile))):return {}
 var horizontal=offset.dot(axis)
 if is_zero_approx(horizontal):horizontal=offset.cross(axis)
 var side=-1.0 if horizontal<0.0 else 1.0
 return {"x":side*clampf(absf(horizontal)*1.35+2.55,2.55,4.3)}

static func arena(scenery,parent: Node3D,center: Vector3,context: Dictionary):
 build(scenery,parent,center+Vector3(context.x,0,-3.26),.16,1.48)

static func transfer(source: Node3D,destination: Node3D):
 var path=NodePath("WindscarCanvas/Canvas")
 var original=source.get_node_or_null(path)
 var counterpart=destination.get_node_or_null(path)
 if original!=null and counterpart!=null:counterpart.seek_phase(original.phase)

static func build(scenery,parent: Node3D,position: Vector3,heading: float,size: float) -> Node3D:
 var frame=Node3D.new();frame.name=NAME
 frame.position=position;frame.rotation.y=heading;frame.scale=Vector3.ONE*size
 frame.set_meta("dynamic",true);parent.add_child(frame)
 var wood=Color("70604a");var rope=Color("b39867")
 var stone=scenery.detail_material(3)
 for side in [-1.0,1.0]:
  var edge=side*FABRIC.x*.5
  var crag=scenery.boulder(frame,Vector3(edge+side*.17,.17,-.09),.38,stone)
  crag.scale*=Vector3(.77,1.23,.87);crag.rotation.y=side*.80;crag.name="CanvasAnchor"
  scenery.cylinder(frame,Vector3(edge,.68,0),1.31,.027,wood,.018).name="CanvasPole"
  for y in [CENTER_HEIGHT-FABRIC.y*.45,CENTER_HEIGHT+FABRIC.y*.49]:
   var knot=scenery.cylinder(frame,Vector3(edge,y,0),.032,.048,rope)
   knot.rotation.x=PI*.5;knot.name="CanvasTie"
 var cloth=Cloth.new();frame.add_child(cloth)
 cloth.configure(FABRIC,Color("dec690"),false,1.8)
 cloth.material.set_shader_parameter("tied_ends",true)
 cloth.position=Vector3(-FABRIC.x*.5,CENTER_HEIGHT,0);cloth.name="Canvas"
 return frame
