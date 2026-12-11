extends RefCounted
## The receiving wall frames the basin's rear edge and leaves the core afloat.

const Fortification=preload("res://scripts/fortification.gd")
const SPANS=10
const RADIUS=7.7
const DEPTH=2.65
const MAP_SCALE=Vector3(.81,.66,.43)
const GALLERY_PAINTING=preload("res://assets/art/sun-engine-gallery.webp")
static var pressure_shell: CylinderMesh

static func painted_gallery(scenery,parent: Node3D,center: Vector3):
 var paint=ShaderMaterial.new()
 paint.shader=preload("res://assets/shaders/arena-panorama.gdshader")
 paint.set_shader_parameter("skyline",GALLERY_PAINTING)
 paint.set_shader_parameter("horizon",.72)
 paint.set_shader_parameter("vertical_span",.66)
 scenery.painted_horizon(parent,center,paint,51.0,56.0,-12.0).name="SunEngineLowerGalleries"

static func build(scenery,parent: Node3D,anchor: Vector3,size: Vector3):
 var vault=Node3D.new();vault.name="SunEngineVault";vault.position=anchor;vault.scale=size
 parent.add_child(vault)
 var slate=Fortification.wall_paint(Color("565b60"))
 var edge=Fortification.wall_paint(Color("73716a"))
 var bronze=scenery.material(Color("a18560"))
 for index in SPANS:
  var start=point(index)
  var finish=point(index+1)
  var shoulder=absf(float(index)-(SPANS-1)*.5)/((SPANS-1)*.5)
  var height=.78+shoulder*.96
  wall_piece(scenery,vault,start,finish,.13,.26,1.04,edge).name="VaultFooting"
  wall_piece(scenery,vault,start,finish,height*.5,height,.82,slate).name="VaultWall"
  wall_piece(scenery,vault,start,finish,height+.04,.15,.96,edge).name="VaultCoping"
  if index%2!=0:continue
  # Bronze joints pick out the face toward the basin.
  var span=finish-start
  var opening=(start+finish)*.5
  var face=Vector3(-span.z,0,span.x).normalized()
  var rib=scenery.block(vault,opening+face*.463+Vector3.UP*.58,Vector3(.10,.76,.10),bronze)
  rib.name="VaultBronzeJoint";rib.rotation.y=atan2(-span.z,span.x)
 for slot in [0,2,8,SPANS]:
  var site=point(slot)
  var facing=Vector3(cos(float(slot)/SPANS*PI)*.24,0,-.25)
  var footing=scenery.block(vault,site+facing+Vector3.UP*.12,Vector3(1.22,.26,1.1),edge)
  footing.name="VaultButtressFoot"
  var shaft=scenery.block(vault,site+facing+Vector3.UP*1.09,Vector3(.66,1.86,.84),slate)
  shaft.name="VaultButtress"
  var crown=scenery.block(vault,site+facing+Vector3.UP*2.02,Vector3(.85,.19,.96),edge)
  crown.name="VaultButtressCap"

static func point(index: int) -> Vector3:
 var angle=PI*(1.0-float(index)/SPANS)
 return Vector3(cos(angle)*RADIUS,0,-sin(angle)*DEPTH)

static func wall_piece(scenery,parent: Node3D,start: Vector3,finish: Vector3,y: float,height: float,depth: float,paint: Material) -> MeshInstance3D:
 var span=finish-start
 var piece=scenery.block(parent,(start+finish)*.5+Vector3.UP*y,Vector3(span.length()+.035,height,depth),paint)
 piece.rotation.y=atan2(-span.z,span.x)
 return piece

static func add_upper_gallery(scenery, parent: Node3D, origin: Vector3):
 var gallery=Node3D.new()
 gallery.name="SunEngineUpperGallery"
 gallery.position=origin
 parent.add_child(gallery)
 var slate=Fortification.wall_paint(Color("514e52"))
 var coping=Fortification.wall_paint(Color("656269"))
 var iron=scenery.material(Color("454049"))
 var brass=scenery.material(Color("9a795b"))
 for side in [-1.0,1.0]:
  var arcade=Node3D.new()
  arcade.name="GalleryArcade"
  arcade.position=Vector3(side*9.10,0,-.15)
  arcade.rotation.y=side*.18
  gallery.add_child(arcade)
  scenery.block(arcade,Vector3(0,.14,0),Vector3(7.5,.30,1.5),coping).name="GalleryPlinth"
  for center in [-1.83,1.83]:
   var arch=scenery.arch_span(arcade,Vector3(center,2.82,0),1.35,.37,1.16)
   arch.name="GalleryStoneArch"
   arch.material_override=slate
  for center in [-3.68,0.0,3.68]:
   scenery.block(arcade,Vector3(center,1.56,0),Vector3(.48,2.52,1.10),slate).name="GalleryPier"
   scenery.block(arcade,Vector3(center,2.73,0),Vector3(.63,.22,1.25),coping).name="GalleryImpost"
   scenery.block(arcade,Vector3(center,.42,0),Vector3(.73,.22,1.28),coping).name="GalleryFoot"
  scenery.block(arcade,Vector3(0,4.68,0),Vector3(7.63,.27,1.27),slate).name="GalleryLintel"
  scenery.block(arcade,Vector3(0,4.88,0),Vector3(7.71,.13,1.41),coping).name="GalleryCoping"
  for index in range(9):
   var x=-3.56+.89*index
   scenery.block(arcade,Vector3(x,5.15,.47),Vector3(.08,.45,.08),iron).name="GalleryRailingPost"
  scenery.block(arcade,Vector3(0,5.37,.47),Vector3(7.16,.076,.091),iron).name="GalleryRailing"
  for x in [-.24,.24]:
   var pipe=scenery.cylinder(arcade,Vector3(x,1.53,-.74),2.6,.10,Color("827061"))
   pipe.name="GalleryIntakePipe"
  var cross_pipe=scenery.cylinder(arcade,Vector3(0,2.81,-.74),.61,.11,Color("826753"))
  cross_pipe.name="GalleryPipeJunction"
  cross_pipe.rotation.z=PI*.5
  scenery.block(arcade,Vector3(0,2.02,.61),Vector3(.24,.29,.14),brass).name="GalleryInspectionPlate"

static func bakehouse_stair(scenery, parent: Node3D):
 # This masonry stands beyond the tactical grid. The route reaches tiles 8 and 9 without changing them.
 var stair=Node3D.new()
 stair.name="BakehouseStair"
 stair.position=Vector3(8.5,-.12,-1.13)
 parent.add_child(stair)
 var stone=Fortification.wall_paint(Color("5f5c5d"))
 var coping=Fortification.wall_paint(Color("827975"))
 for index in range(7):
  var height=.15+.125*index
  var z=1.08-.26*index
  scenery.block(stair,Vector3(0,height*.5,z),Vector3(1.42,height,.271),stone).name="BakehouseTread"
 for side in [-1,1]:
  scenery.block(stair,Vector3(side*.89,.43,-.08),Vector3(.25,.86,2.32),stone).name="BakehouseStringer"
  var coping_span=scenery.block(stair,Vector3(side*.89,.89,-.08),Vector3(.33,.13,2.34),coping)
  coping_span.name="BakehouseCoping"
  coping_span.rotation.x=-.20
 var arch=scenery.arch_span(stair,Vector3(0,1.95,-.92),.73,.28,.55)
 arch.name="BakehouseArch"
 arch.material_override=stone
 for side in [-1,1]:
  scenery.block(stair,Vector3(side*.877,1.37,-.92),Vector3(.27,1.16,.63),stone).name="BakehousePier"

static func boiler_wheel(level: Dictionary) -> Vector2:
 for site in level.get("site_scenes",[]):
  if site.id=="bleeder_wheel":return Vector2(site.position[0],site.position[1])
 return Vector2.INF

static func near_boilers(level: Dictionary,midpoint: Vector2) -> bool:
 var wheel=boiler_wheel(level)
 return wheel.is_finite() and midpoint.x>=wheel.x-1.0 and midpoint.distance_squared_to(wheel)<=36.0

static func boiler_yard(scenery,parent: Node3D,anchor: Vector3,size: Vector3):
 var yard=Node3D.new()
 yard.name="SunEngineBoilerYard"
 yard.position=anchor;yard.scale=size
 parent.add_child(yard)
 if pressure_shell==null:
  pressure_shell=CylinderMesh.new()
  pressure_shell.radial_segments=32
 var iron=scenery.material(Color("53515a"))
 var copper=scenery.material(Color("9a7359"))
 var soot=Fortification.wall_paint(Color("544d50"))
 for center in [-5.30,0.0,5.30]:
  var boiler=Node3D.new()
  boiler.name="Boiler"
  boiler.position=Vector3(center,0,-absf(center)*.22)
  yard.add_child(boiler)
  for x in [-1.16,1.16]:
   scenery.block(boiler,Vector3(x,.58,0),Vector3(.51,1.16,2.60),soot).name="BoilerFooting"
  var tank=scenery.mesh(boiler,pressure_shell,Vector3(0,2.04,0),Vector3(2.70,2.09,2.70),iron)
  tank.name="BoilerShell";tank.rotation.z=PI*.5
  for x in [-1.89,-1.19,0.0,1.19,1.89]:
   var band=scenery.mesh(boiler,pressure_shell,Vector3(x,2.04,0),Vector3(2.77,.064,2.77),copper)
   band.name="BoilerBand";band.rotation.z=PI*.5
  var cap=scenery.mesh(boiler,pressure_shell,Vector3(0,2.04,1.33),Vector3(1.12,.096,1.12),soot)
  cap.name="BoilerServiceDoor";cap.rotation.x=PI*.5
  for index in range(12):
   var angle=index*TAU/12.0
   var point=Vector3(.49*cos(angle),2.04+.49*sin(angle),1.392)
   var stud=scenery.cylinder(boiler,point,.092,.042,Color("b19075"))
   stud.name="ServiceRivet";stud.rotation.x=PI*.5
  var stack=scenery.mesh(boiler,pressure_shell,Vector3(-1.20,4.00,-.41),Vector3(.45,.80,.45),iron)
  stack.name="BoilerStack"
  scenery.mesh(boiler,pressure_shell,Vector3(-1.20,4.81,-.41),Vector3(.49,.07,.49),copper).name="StackCollar"
