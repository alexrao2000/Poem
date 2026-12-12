extends RefCounted

const MapSurface=preload("res://scripts/map_surface.gd")
const RIM_STEPS=14
static var patch: ArrayMesh
static var paint: ShaderMaterial

static func build_map(parent: Node3D,game):
 if not game.Snow.active(game):return
 for cell in game.info().snow.tiles:
  var point=Vector2i(cell[0],cell[1])
  if game.terrain(point) not in game.Snow.DRIFT_GROUND:continue
  var position=Vector3(point.x,MapSurface.height_at(game,point)+.009,point.y)
  add_patch(parent,position,.98,point.x+point.y*3)

static func arena_patches(game,midpoint: Vector2,axis: Vector2) -> Array:
 var patches=[]
 for cell in game.info().snow.tiles:
  var point=Vector2i(cell[0],cell[1])
  if game.terrain(point) not in game.Snow.DRIFT_GROUND:continue
  var offset=Vector2(point)-midpoint
  if offset.length_squared()>10.25:continue
  patches.append({"tile":point,"across":offset.dot(axis),"depth":offset.dot(axis.orthogonal())})
 return patches

static func build_arena(parent: Node3D,center: Vector3,patches: Array):
 for sample in patches:
  var point: Vector2i=sample.tile
  var depth: float=sample.depth
  # Keep the ground under the fighters flat and show the same drift at the lane's edge.
  var z=-1.85 if absf(depth)<.35 else clampf(depth*1.45,-4.6,3.0)
  var position=center+Vector3(sample.across*2.15,.012,z)
  add_patch(parent,position,1.48,point.x+point.y*3)

static func add_patch(parent: Node3D,position: Vector3,width: float,seed_value: int):
 if patch==null:make_resources()
 var drift=MeshInstance3D.new();drift.name="Snowdrift";drift.mesh=patch;drift.material_override=paint
 drift.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 parent.add_child(drift,true)
 drift.position=position;drift.rotation.y=.8+fposmod(seed_value*.38,1.5)
 drift.scale=Vector3(width*(1.04+fposmod(seed_value*.13,.19)),minf(1.12,width),width*(.81+fposmod(seed_value*.17,.15)))

static func make_resources():
 var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 var rings=[]
 for ring in 3:
  var edge=[]
  for index in RIM_STEPS:
   var angle=TAU*index/RIM_STEPS
   var extent=.44+.047*sin(angle*3+.8)+.035*sin(angle*5)
   var radius=extent*[.34,.72,1.0][ring]
   var height=[.063,.036,.002][ring]
   edge.append(Vector3(cos(angle)*radius,height,sin(angle)*radius*.82))
  rings.append(edge)
 var colors=[Color(1,1,1,1),Color(.75,.75,.75,.77),Color(.0,.0,.0,.0)]
 for index in RIM_STEPS:
  var next=(index+1)%RIM_STEPS
  vertex(surface,Vector3(-.04,.072,-.02),colors[0]);vertex(surface,rings[0][index],colors[0]);vertex(surface,rings[0][next],colors[0])
  for ring in 2:
   vertex(surface,rings[ring][index],colors[ring]);vertex(surface,rings[ring+1][index],colors[ring+1]);vertex(surface,rings[ring+1][next],colors[ring+1])
   vertex(surface,rings[ring][index],colors[ring]);vertex(surface,rings[ring+1][next],colors[ring+1]);vertex(surface,rings[ring][next],colors[ring])
 surface.generate_normals();patch=surface.commit()
 paint=ShaderMaterial.new();paint.shader=preload("res://assets/shaders/snowdrift.gdshader")

static func vertex(surface: SurfaceTool,position: Vector3,color: Color):
 surface.set_color(color);surface.add_vertex(position)
