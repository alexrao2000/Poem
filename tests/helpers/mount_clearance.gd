extends RefCounted

const Body=preload("res://scripts/mount_body.gd")
const CELL=.05
static var cells={}

static func surface_width(point: Vector3) -> float:
 if cells.is_empty():index_surface()
 var direction=Vector3.RIGHT if point.x>=0 else Vector3.LEFT
 var origin=Vector3(direction.x*2,point.y,point.z)
 var width=-INF
 for triangle in cells.get(Vector2i(floori(point.y/CELL),floori(point.z/CELL)),[]):
  var hit=Geometry3D.ray_intersects_triangle(origin,-direction,triangle[0],triangle[1],triangle[2])
  if hit!=null:width=maxf(width,hit.x*direction.x)
 return width

static func inside(point: Vector3) -> bool:
 return absf(point.x)+.007<surface_width(point)

static func index_surface():
 var arrays=Body.mesh().surface_get_arrays(0)
 var vertices=arrays[Mesh.ARRAY_VERTEX];var indices=arrays[Mesh.ARRAY_INDEX]
 for index in range(0,indices.size(),3):
  var a=vertices[indices[index]];var b=vertices[indices[index+1]];var c=vertices[indices[index+2]]
  var low=a.min(b).min(c)/CELL;var high=a.max(b).max(c)/CELL
  var triangle=[a,b,c]
  for y in range(floori(low.y),floori(high.y)+1):
   for z in range(floori(low.z),floori(high.z)+1):
    var cell=Vector2i(y,z)
    if not cells.has(cell):cells[cell]=[]
    cells[cell].append(triangle)
