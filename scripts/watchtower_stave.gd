extends RefCounted
## Continuous laminated wood for the Watchtower bow, with the original nocks
## and grip dimensions preserved for the fitted hand and string.
const SIDES=12
const LENGTH_SAMPLES=64
static var cached_stave: ArrayMesh
static var painted_wood: StandardMaterial3D

static func center(look: Dictionary,angle: float) -> Vector3:
 return Vector3(0,cos(angle)*look.height,.22-sin(angle)*.22+sin(angle*4.0)*look.curve)

static func direction(look: Dictionary,angle: float) -> Vector3:
 return Vector3(0,-sin(angle)*look.height,-cos(angle)*.22+cos(angle*4.0)*look.curve*4.0).normalized()

static func build(painter,hand: Node3D,look: Dictionary):
 if cached_stave==null:
  cached_stave=stave_mesh(look)
  painted_wood=StandardMaterial3D.new()
  painted_wood.vertex_color_use_as_albedo=true
  painted_wood.vertex_color_is_srgb=true
  painted_wood.roughness=.77
 var stave=painter.geo.mesh(hand,cached_stave,Vector3.ZERO,Vector3.ONE,painted_wood)
 stave.name="WatchtowerStave"

static func stave_mesh(look: Dictionary) -> ArrayMesh:
 var surface=SurfaceTool.new()
 surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 var rings: Array[PackedVector3Array]=[]
 var normals: Array[PackedVector3Array]=[]
 var dyes: Array[PackedColorArray]=[]
 var amber=Color(look.lamination)
 var walnut=Color(look.grip)
 var horn=Color(look.horn)
 var binding=Color(look.accent)

 for row in range(LENGTH_SAMPLES+1):
  var t=float(row)/LENGTH_SAMPLES
  var angle=t*PI
  var location=center(look,angle)
  var tangent=direction(look,angle)
  var back=tangent.cross(Vector3.RIGHT)
  var toward_grip=sin(angle)
  var at_grip=1.0-smoothstep(.027,.061,absf(t-.5))
  var width=lerpf(look.thickness*lerpf(.34,.82,pow(toward_grip,.65)),.0135,at_grip)
  var depth=lerpf(look.thickness*lerpf(.42,.77,pow(toward_grip,.8)),.0135,at_grip)
  var distance_from_tip=minf(t,1.0-t)
  var shoulder=smoothstep(.070,.14,toward_grip)*(1.0-smoothstep(.19,.31,toward_grip))
  var ring=PackedVector3Array()
  var normal_ring=PackedVector3Array()
  var dye_ring=PackedColorArray()
  for side in range(SIDES):
   var a=float(side)*TAU/SIDES
   var x=cos(a)
   var z=sin(a)
   var radial=Vector3.RIGHT*(x*width)+back*(z*depth)
   var rim=1.0+.10*shoulder
   ring.append(location+radial*rim)
   normal_ring.append((Vector3.RIGHT*(x/width)+back*(z/depth)).normalized())
   var shade=walnut.lerp(amber,smoothstep(-.17,.40,z))
   var grain=.94+.07*sin(t*38.0+x*1.7)+.055*sin(t*83.0+z*3.8)
   if distance_from_tip<.036:shade=horn
   elif distance_from_tip<.051:shade=binding
   dye_ring.append(shade*Color(grain,grain,grain,1.0))
  rings.append(ring)
  normals.append(normal_ring)
  dyes.append(dye_ring)

 for row in range(LENGTH_SAMPLES):
  for side in range(SIDES):
   var next=(side+1)%SIDES
   for corner in [Vector2i(row,side),Vector2i(row+1,next),Vector2i(row,next),
                  Vector2i(row,side),Vector2i(row+1,side),Vector2i(row+1,next)]:
    surface.set_normal(normals[corner.x][corner.y])
    surface.set_color(dyes[corner.x][corner.y])
    surface.add_vertex(rings[corner.x][corner.y])
 for row in [0,LENGTH_SAMPLES]:
  var angle=0.0 if row==0 else PI
  var cap_center=center(look,angle)
  var outside=direction(look,angle)*(-1.0 if row==0 else 1.0)
  for side in range(SIDES):
   var next=(side+1)%SIDES
   var perimeter=[rings[row][side],rings[row][next]]
   if row!=0:perimeter.reverse()
   for point in [cap_center,perimeter[0],perimeter[1]]:
    surface.set_normal(outside)
    surface.set_color(horn)
    surface.add_vertex(point)
 surface.index()
 return surface.commit()
