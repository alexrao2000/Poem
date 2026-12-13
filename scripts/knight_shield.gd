extends RefCounted
## Original bowed heater shield, with a separate metal rim and river crest.

const OUTLINE=[Vector2(-.19,.36),Vector2(.19,.36),Vector2(.232,.30),Vector2(.228,.03),Vector2(.18,-.19),Vector2(0,-.377),Vector2(-.18,-.19),Vector2(-.228,.03),Vector2(-.232,.30)]
const HERON=[
 [Vector2(-.143,-.027),Vector2(-.100,-.017),Vector2(-.068,.020),Vector2(-.032,.058),
  Vector2(.008,.061),Vector2(.027,.081),Vector2(.026,.105),Vector2(.005,.140),
  Vector2(.008,.173),Vector2(.041,.194),Vector2(.068,.188),Vector2(.081,.173),
  Vector2(.154,.159),Vector2(.079,.150),Vector2(.056,.159),Vector2(.041,.148),
  Vector2(.058,.112),Vector2(.065,.076),Vector2(.051,.045),Vector2(.021,.016),
  Vector2(-.022,-.029),Vector2(-.067,-.046),Vector2(-.111,-.044)],
 [Vector2(-.066,-.026),Vector2(-.049,-.025),Vector2(-.059,-.090),Vector2(-.035,-.148),
  Vector2(.000,-.148),Vector2(.010,-.158),Vector2(-.044,-.158),Vector2(-.075,-.093)],
 [Vector2(-.030,-.022),Vector2(-.014,-.019),Vector2(-.012,-.073),Vector2(.023,-.113),
  Vector2(.058,-.108),Vector2(.068,-.118),Vector2(.014,-.126),Vector2(-.028,-.083)],
 [Vector2(.037,-.181),Vector2(.054,-.180),Vector2(.086,-.066),Vector2(.061,-.095)],
 [Vector2(.059,-.182),Vector2(.078,-.184),Vector2(.127,-.108),Vector2(.093,-.125)],
 [Vector2(-.141,-.131),Vector2(-.100,-.148),Vector2(-.098,-.159),Vector2(-.134,-.147)],
]
static var cached_body: ArrayMesh
static var cached_trim: ArrayMesh
static var cached_promotion_trim: ArrayMesh
static var heron_trims={}

static func triangle(surface: SurfaceTool,a: Vector3,b: Vector3,c: Vector3):
 var normal=(b-a).cross(c-a).normalized()
 for point in [a,c,b]:
  surface.set_normal(normal);surface.set_uv(Vector2(point.x+.25,.4-point.y));surface.add_vertex(point)

static func front(point: Vector2,radius=1.0,offset=0.0) -> Vector3:
 return Vector3(point.x*radius,point.y*radius,-.05+.032*radius-offset)

static func body_mesh() -> ArrayMesh:
 if cached_body!=null:return cached_body
 var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 for i in range(OUTLINE.size()):
  var a=front(OUTLINE[i]);var b=front(OUTLINE[(i+1)%OUTLINE.size()])
  var back_a=Vector3(a.x,a.y,.025);var back_b=Vector3(b.x,b.y,.025)
  triangle(surface,Vector3(0,0,-.05),a,b)
  triangle(surface,Vector3(0,0,.025),back_b,back_a)
  triangle(surface,a,back_a,back_b);triangle(surface,a,back_b,b)
 cached_body=surface.commit();return cached_body

static func trim_mesh() -> ArrayMesh:
 if cached_trim==null:cached_trim=ornament_mesh(.87,.985,.0015)
 return cached_trim

static func promotion_trim_mesh() -> ArrayMesh:
 if cached_promotion_trim==null:cached_promotion_trim=ornament_mesh(.76,.99,.002)
 return cached_promotion_trim

static func ornament_mesh(inner: float,outer: float,offset: float) -> ArrayMesh:
 var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 rim(surface,inner,outer,offset)
 polygon(surface,[Vector2(0,.20),Vector2(.045,.145),Vector2(0,.09),Vector2(-.045,.145)])
 for y in [.02,-.085]:
  polygon(surface,[Vector2(-.12,y+.045),Vector2(0,y-.015),Vector2(.12,y+.045),Vector2(.10,y-.005),Vector2(0,y-.055),Vector2(-.10,y-.005)])
 return surface.commit()

static func rim(surface: SurfaceTool,inner: float,outer: float,offset: float):
 for i in range(OUTLINE.size()):
  var a=OUTLINE[i];var b=OUTLINE[(i+1)%OUTLINE.size()]
  var outer_a=front(a,outer,offset);var outer_b=front(b,outer,offset)
  var inner_a=front(a,inner,offset);var inner_b=front(b,inner,offset)
  triangle(surface,outer_a,outer_b,inner_b);triangle(surface,outer_a,inner_b,inner_a)

static func heron_trim(promoted: bool) -> ArrayMesh:
 if heron_trims.has(promoted):return heron_trims[promoted]
 var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 rim(surface,.76 if promoted else .87,.99 if promoted else .985,.002 if promoted else .0015)
 # Clip the engraving to each face of the bow so its offset stays constant.
 for index in OUTLINE.size():
  var a=OUTLINE[index];var b=OUTLINE[(index+1)%OUTLINE.size()]
  var axis=(b-a).orthogonal()
  var plane=axis*(.032/axis.dot(a))
  var facet=PackedVector2Array([Vector2.ZERO,a,b])
  for mark in HERON:
   for piece in Geometry2D.intersect_polygons(PackedVector2Array(mark),facet):
    polygon(surface,piece,plane)
 heron_trims[promoted]=surface.commit()
 return heron_trims[promoted]

static func polygon(surface: SurfaceTool,points: PackedVector2Array,plane=Vector2.ZERO):
 var indices=Geometry2D.triangulate_polygon(points)
 for i in range(0,indices.size(),3):
  var a=points[indices[i]];var b=points[indices[i+1]];var c=points[indices[i+2]]
  if (b-a).cross(c-a)>0:
   var swap=b;b=c;c=swap
  triangle(surface,Vector3(a.x,a.y,-.053+a.dot(plane)),Vector3(b.x,b.y,-.053+b.dot(plane)),Vector3(c.x,c.y,-.053+c.dot(plane)))
