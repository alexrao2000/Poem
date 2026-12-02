extends RefCounted
## The quay signal is built from one baked frame and one warm lantern insert.

const LanternParts=preload("res://scripts/trail_lanterns.gd")
const Flame=preload("res://scripts/hearth_fire.gd")
const MAP_SITE=Vector3(9.35,0,4.17)
const ARENA_SITE=Vector3(-3.40,0,-4.35)
const BRAZIER_ARENA_SITE=Vector3(3.45,0,-4.35)
const MAP_SCALE=.64
const ARENA_SCALE=1.32
const LENS_CENTER=Vector3(0,1.54,0)
const BRAZIER_LIGHT_CENTER=Vector3(0,2.32,0)
const OAK=Color("67503a")
const IRON=Color("424644")
const COPPER=Color("61776c")
const BRASS=Color("b18b59")

static var frame_mesh: ArrayMesh
static var brazier_mesh: ArrayMesh
static var lens_mesh: BoxMesh
static var lens_material: StandardMaterial3D
static var hood_material: StandardMaterial3D

static func build(scenery,parent: Node3D,point: Vector3,size: float,brazier=false,open=true):
 var beacon=Node3D.new()
 beacon.name="HarborSignal";beacon.position=point;beacon.scale=Vector3.ONE*size
 beacon.set_meta("static_batch",not brazier)
 parent.add_child(beacon)
 if brazier:
  scenery.mesh(beacon,brazier_shape(),Vector3.ZERO,Vector3.ONE,LanternParts.paint()).name="SignalFrame"
  var flame=Flame.new();beacon.add_child(flame);flame.configure(Vector2(point.x,point.z))
  flame.name="QuayBeaconFlame";flame.position=Vector3(0,2.09,0)
  var light=OmniLight3D.new();light.name="BeaconLight";beacon.add_child(light)
  light.position=BRAZIER_LIGHT_CENTER;light.light_color=Color("ffa45d")
  light.light_energy=.83;light.omni_range=3.5*size
  return
 scenery.mesh(beacon,frame_shape(),Vector3.ZERO,Vector3.ONE,LanternParts.paint()).name="SignalFrame"
 if lens_mesh==null:
  lens_mesh=BoxMesh.new();lens_mesh.size=Vector3(.30,.32,.30)
  lens_material=StandardMaterial3D.new()
  lens_material.albedo_color=Color("ffd88d");lens_material.roughness=.78
  lens_material.emission_enabled=true;lens_material.emission=Color("f3ad5d");lens_material.emission_energy_multiplier=.54
  hood_material=StandardMaterial3D.new();hood_material.albedo_color=Color("554949");hood_material.roughness=.88
 var lens=scenery.mesh(beacon,lens_mesh,LENS_CENTER,Vector3.ONE,lens_material if open else hood_material)
 lens.name="SignalLens";lens.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 beacon.set_meta("signal_open",open)

static func twilight_water(point: Vector3,scale_value: float,strength=1.0) -> ShaderMaterial:
 var water=ShaderMaterial.new()
 water.shader=preload("res://assets/shaders/quay-water.gdshader")
 water.set_shader_parameter("beacon_position",point+BRAZIER_LIGHT_CENTER*scale_value)
 water.set_shader_parameter("beacon_strength",strength)
 return water

static func frame_shape() -> ArrayMesh:
 if frame_mesh!=null:return frame_mesh
 var tool=SurfaceTool.new();tool.begin(Mesh.PRIMITIVE_TRIANGLES)
 var cube=BoxMesh.new()
 LanternParts.add_part(tool,cube,Vector3(0,.035,0),Vector3(.55,.12,.48),Color("7c7b6b"))
 LanternParts.add_part(tool,cube,Vector3(0,.73,0),Vector3(.138,1.27,.14),OAK)
 for direction in [-1,1]:
  LanternParts.add_part(tool,cube,Vector3(direction*.16,.53,0),Vector3(.088,.91,.10),OAK.darkened(.12),direction*.20)
  for depth in [-1,1]:
   LanternParts.add_part(tool,cube,Vector3(direction*.146,1.54,depth*.146),Vector3(.041,.36,.041),IRON)
  LanternParts.add_part(tool,cube,Vector3(direction*.169,1.49,0),Vector3(.023,.042,.315),BRASS)
  LanternParts.add_part(tool,cube,Vector3(0,1.49,direction*.169),Vector3(.315,.042,.023),BRASS)
 LanternParts.add_part(tool,cube,Vector3(0,1.22,0),Vector3(.24,.15,.24),IRON)
 LanternParts.add_part(tool,cube,Vector3(0,1.351,0),Vector3(.399,.065,.399),IRON)
 LanternParts.add_part(tool,cube,Vector3(0,1.715,0),Vector3(.417,.059,.417),BRASS)
 var roof=CylinderMesh.new()
 roof.bottom_radius=.30;roof.top_radius=.08;roof.height=.205
 roof.radial_segments=8;roof.rings=0
 LanternParts.add_part(tool,roof,Vector3(0,1.844,0),Vector3.ONE,COPPER)
 LanternParts.add_part(tool,cube,Vector3(0,1.97,0),Vector3(.105,.08,.105),IRON)
 frame_mesh=tool.commit()
 return frame_mesh

static func brazier_shape() -> ArrayMesh:
 if brazier_mesh!=null:return brazier_mesh
 var tool=SurfaceTool.new();tool.begin(Mesh.PRIMITIVE_TRIANGLES)
 var cube=BoxMesh.new()
 LanternParts.add_part(tool,cube,Vector3(0,.11,0),Vector3(.67,.22,.61),Color("82796f"))
 LanternParts.add_part(tool,cube,Vector3(0,.25,0),Vector3(.46,.10,.43),Color("968b7d"))
 for side in [-1,1]:
  for depth in [-1,1]:
   LanternParts.add_part(tool,cube,Vector3(side*.19,1.12,depth*.18),Vector3(.058,1.80,.052),IRON,side*.042)
  for height in [.63,1.40]:
   LanternParts.add_part(tool,cube,Vector3(0,height,side*.18),Vector3(.46,.045,.047),IRON)
   LanternParts.add_part(tool,cube,Vector3(side*.18,height,0),Vector3(.047,.045,.40),IRON)
  LanternParts.add_part(tool,cube,Vector3(0,1.01,side*.187),Vector3(.035,.84,.035),COPPER,side*.42)
 var base=CylinderMesh.new()
 base.bottom_radius=.245;base.top_radius=.32;base.height=.13;base.radial_segments=10;base.rings=0
 LanternParts.add_part(tool,base,Vector3(0,2.03,0),Vector3.ONE,IRON)
 for index in 10:
  var angle=TAU*index/10
  LanternParts.add_part(tool,cube,Vector3(cos(angle)*.286,2.22,sin(angle)*.286),Vector3(.042,.33,.042),BRASS)
 var rim=TorusMesh.new()
 rim.inner_radius=.277;rim.outer_radius=.334;rim.rings=12;rim.ring_segments=6
 LanternParts.add_part(tool,rim,Vector3(0,2.38,0),Vector3.ONE,IRON)
 brazier_mesh=tool.commit()
 return brazier_mesh
