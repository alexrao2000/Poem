extends RefCounted
# Shared original spell colors and simple airborne shapes keep folio identity
# consistent from launch to contact without adding simulation dependencies.
const INK_THUNDER="ink_thunder"
const LAMPLIGHT="lamplight_blade"
const MOTHLIGHT="mothlight"
static var crescent_geometry: ArrayMesh
static var bolt_geometry: ArrayMesh
static var paper_geometry: ArrayMesh
static var lamplight_geometry: ArrayMesh
static var moth_geometry: ArrayMesh

static func is_thunder(id: String) -> bool:
 return id=="thunder" or id==INK_THUNDER

static func palette(id: String) -> Dictionary:
 match id:
  "ember":return {"core":Color("fff0b5"),"accent":Color("ffae4d"),"wake":Color("d86737")}
  "gale":return {"core":Color("e3fff1"),"accent":Color("8fe0c4"),"wake":Color("559ca9")}
  "thunder":return {"core":Color("f4eaff"),"accent":Color("c8a2ff"),"wake":Color("8577ca")}
  INK_THUNDER:return {"core":Color("fff2d3"),"accent":Color("f4a898"),"wake":Color("b65b71")}
  LAMPLIGHT:return {"core":Color("fff5bc"),"accent":Color("afffe0"),"wake":Color("53adae")}
  MOTHLIGHT:return {"core":Color("fff3ca"),"accent":Color("efd189"),"wake":Color("7faeac")}
 return {"core":Color("b7f2ed"),"accent":Color("6fbfdf"),"wake":Color("66b4d3")}

static func crescent() -> ArrayMesh:
 if crescent_geometry!=null:return crescent_geometry
 var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 for i in range(18):
  var a=i/18.0*PI*1.55;var b=(i+1)/18.0*PI*1.55
  var inner_a=.22-.055*sin(i/18.0*PI);var inner_b=.22-.055*sin((i+1)/18.0*PI)
  var points=[Vector3(cos(a)*.22,sin(a)*.22,0),Vector3(cos(b)*.22,sin(b)*.22,0),Vector3(cos(b)*inner_b,sin(b)*inner_b,0),Vector3(cos(a)*inner_a,sin(a)*inner_a,0)]
  for index in [0,1,2,0,2,3]:surface.add_vertex(points[index])
 crescent_geometry=surface.commit()
 return crescent_geometry

static func lamplight_edge() -> ArrayMesh:
 if lamplight_geometry!=null:return lamplight_geometry
 var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 for step in range(16):
  var a=step/16.0;var b=(step+1)/16.0
  var rim_a=lamplight_rim(a);var rim_b=lamplight_rim(b)
  var inner_a=rim_a+Vector3.BACK*(sin(a*PI)*.16+.006)
  var inner_b=rim_b+Vector3.BACK*(sin(b*PI)*.16+.006)
  for point in [rim_a,inner_a,rim_b,rim_b,inner_a,inner_b]:surface.add_vertex(point)
 lamplight_geometry=surface.commit()
 return lamplight_geometry

static func lamplight_rim(point: float) -> Vector3:
 var height=point*2.0-1.0
 return Vector3(height*.16,height*.43,(1.0-sin(PI*point))*.31)

static func bolt() -> ArrayMesh:
 if bolt_geometry!=null:return bolt_geometry
 var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 var path=[Vector3(0,0,.42),Vector3(.09,0,.22),Vector3(-.08,0,.08),Vector3(.06,0,-.12),Vector3(-.07,0,-.25),Vector3(0,0,-.45)]
 for i in range(path.size()-1):
  var a=path[i];var b=path[i+1];var width=Vector3.UP*.024
  for point in [a-width,a+width,b+width,a-width,b+width,b-width]:surface.add_vertex(point)
 bolt_geometry=surface.commit()
 return bolt_geometry

static func folded_leaf() -> ArrayMesh:
 if paper_geometry!=null:return paper_geometry
 var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 var a=Vector3(-.12,-.09,0);var b=Vector3(.10,-.12,.016)
 var c=Vector3(.15,.10,0);var d=Vector3(-.08,.12,-.013)
 var crease=Vector3(.018,.01,.047)
 for point in [a,b,crease,b,c,crease,c,d,crease,d,a,crease]:surface.add_vertex(point)
 paper_geometry=surface.commit()
 return paper_geometry

static func moth_wing() -> ArrayMesh:
 if moth_geometry!=null:return moth_geometry
 var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 var crease=Vector3(.14,.041,.028)
 var rim=[Vector3.ZERO,Vector3(.26,.155,0),Vector3(.34,.126,0),Vector3(.30,.049,0),
  Vector3(.215,.008,0),Vector3(.238,-.043,0),Vector3(.167,-.092,0)]
 for index in rim.size():
  for point in [crease,rim[index],rim[(index+1)%rim.size()]]:surface.add_vertex(point)
 moth_geometry=surface.commit()
 return moth_geometry
