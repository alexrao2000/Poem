extends RefCounted
## Dressed stone courses and forged details sit over the shared beacon footing.

const Slate=preload("res://scripts/pass_escarpment.gd")

## Each course gives the lower and upper heights, then their radii.
const STONE_COURSES=[Vector4(-.245,-.075,.577,.548),Vector4(-.072,.101,.548,.520),
 Vector4(.104,.274,.519,.493),Vector4(.248,.411,.421,.395),
 Vector4(.414,.581,.393,.367),Vector4(.584,.746,.366,.336)]
const STONE_PAINTS=[Color("777c73"),Color("646c69"),Color("898c7f"),Color("727675"),Color("777a70")]
static var masonry_mesh: ArrayMesh
static var lip_mesh: TorusMesh

static func mesh() -> ArrayMesh:
 if masonry_mesh!=null:return masonry_mesh
 var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 for index in STONE_COURSES.size():
  var course: Vector4=STONE_COURSES[index]
  var stones=9 if index<3 else 8
  var angle_width=TAU/stones
  for stone in stones:
   var angle=angle_width*(stone+(.5 if index%2 else 0))
   var gap=.035+.013*sin(stone*1.73+index*.51)
   var edge_a=angle+gap
   var edge_b=angle+angle_width-gap
   var swell=.005+.031*(.5+.5*cos(stone*2.48-index*1.81))
   var tint: Color=STONE_PAINTS[(stone*3+index*2)%STONE_PAINTS.size()]
   add_stone(surface,course,edge_a,edge_b,swell,tint)
 masonry_mesh=surface.commit()
 return masonry_mesh

static func ring(angle: float,height: float,radius: float) -> Vector3:
 return Vector3(cos(angle)*radius,height,sin(angle)*radius)

static func add_stone(surface: SurfaceTool,course: Vector4,a: float,b: float,swell: float,tint: Color):
 var foot=course.z+swell
 var crown=course.w+swell
 var chamfer=.011
 var mid=(a+b)*.5
 var layers=[
  [ring(a,course.x,foot-chamfer),ring(mid,course.x,foot),ring(b,course.x,foot-chamfer)],
  [ring(a,course.x+.018,foot),ring(mid,course.x+.018,foot+.019),ring(b,course.x+.018,foot)],
  [ring(a,course.y-.016,crown),ring(mid,course.y-.016,crown+.027),ring(b,course.y-.016,crown)],
  [ring(a,course.y,crown-chamfer),ring(mid,course.y,crown),ring(b,course.y,crown-chamfer)],
 ]
 for layer in range(layers.size()-1):
  for column in 2:
   var low_a=layers[layer][column]
   var low_b=layers[layer][column+1]
   var high_a=layers[layer+1][column]
   var high_b=layers[layer+1][column+1]
   face(surface,low_a,high_b,low_b,tint)
   face(surface,low_a,high_a,high_b,tint.lightened(.024 if layer==2 else 0.0))

static func face(surface: SurfaceTool,a: Vector3,b: Vector3,c: Vector3,paint: Color):
 var normal=(b-a).cross(c-a).normalized()
 for point in [a,c,b]:
  surface.set_normal(normal);surface.set_color(paint);surface.add_vertex(point)

static func add_to(scenery,beacon: Node3D,frost: bool):
 var stone=scenery.mesh(beacon,mesh(),Vector3.ZERO,Vector3.ONE,Slate.cliff_finish(scenery.atlas,frost))
 stone.name="CairnMasonry"
 stone.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 if lip_mesh==null:
  lip_mesh=TorusMesh.new()
  lip_mesh.inner_radius=.445;lip_mesh.outer_radius=.488
  lip_mesh.rings=24;lip_mesh.ring_segments=6
 var black_iron=scenery.material(Color("48413a"))
 var lip=scenery.mesh(beacon,lip_mesh,Vector3(0,.895,0),Vector3(1,.65,1),black_iron)
 lip.name="BrazierLip"
 for index in 4:
  var angle=TAU*float(index)/4.0+PI*.25
  var lower=ring(angle,.697,.360)
  var upper=ring(angle,.864,.471)
  scenery.timber_span(beacon,lower,upper,Vector2(.046,.055),black_iron).name="BrazierStrap"
 var fuel=scenery.material(Color("43312a"))
 scenery.timber_span(beacon,Vector3(-.21,.93,-.10),Vector3(.19,.945,.13),Vector2(.095,.075),fuel).name="BrazierFuel"
 scenery.timber_span(beacon,Vector3(-.18,.956,.12),Vector3(.16,.946,-.09),Vector2(.092,.074),fuel).name="BrazierFuel"
