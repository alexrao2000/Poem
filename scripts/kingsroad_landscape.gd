extends RefCounted

const ARENA_LIGHT={"sun":"f0dab7","energy":.81,"ambient":.61,"top":"8297b0","horizon":"c8c5ac","haze":.29}
const TREES=[
 Vector3(-24,-12,2.4),Vector3(-20,-14,2.2),Vector3(-16,-10,2.6),
 Vector3(-11,-13,2.25),Vector3(-8,-16,1.85),
 Vector3(9,-15,1.85),Vector3(13,-11,2.35),Vector3(17,-13,2.65),
 Vector3(20,-15,2.19),Vector3(25,-11,2.45),
]
const FAR_EDGE=-47.0
const SKYLINE=preload("res://assets/art/kingsroad-river-valley.webp")
const RADIUS=49.0
const HORIZON=.57
const VERTICAL_SPAN=.68
const PANORAMA_OFFSET=.11
static var banks={}

static func bank_height(x: float,z: float,near: float) -> float:
 var reach=1.0-smoothstep(FAR_EDGE,near,z)
 var west=exp(-pow((x+18.0)/17.0,2.0))
 var east=exp(-pow((x-16.0)/14.0,2.0))
 var crest=1.42*west+1.13*east
 var undulations=.20*sin(x*.15+z*.12)+.15*cos(x*.31-z*.15)
 return .013+reach*(.39+crest+undulations)

static func bank_mesh(near: float) -> ArrayMesh:
 if banks.has(near):return banks[near]
 var surface=SurfaceTool.new()
 surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 var width=32
 var depth=18
 for row in depth+1:
  var z=lerpf(near,FAR_EDGE,float(row)/depth)
  for column in width+1:
   var x=lerpf(-38.0,38.0,float(column)/width)
   surface.set_uv(Vector2(x,z))
   surface.add_vertex(Vector3(x,bank_height(x,z,near),z))
 for row in depth:
  for column in width:
   var first=row*(width+1)+column
   for index in [first,first+width+1,first+1,first+1,first+width+1,first+width+2]:
    surface.add_index(index)
 surface.generate_normals()
 banks[near]=surface.commit()
 return banks[near]

static func arena(scenery,parent: Node3D,center: Vector3,canal: bool):
 var paint=ShaderMaterial.new()
 paint.shader=preload("res://assets/shaders/arena-panorama.gdshader")
 var pasture=ShaderMaterial.new()
 pasture.shader=preload("res://assets/shaders/kingsroad-pasture.gdshader")
 for material in [paint,pasture]:
  material.set_shader_parameter("skyline",SKYLINE)
  material.set_shader_parameter("horizon",HORIZON)
  material.set_shader_parameter("vertical_span",VERTICAL_SPAN)
  material.set_shader_parameter("panorama_offset",PANORAMA_OFFSET)
 scenery.painted_horizon(parent,center,paint,RADIUS,58.0,-8.0).name="KingsroadRiverValley"
 pasture.set_shader_parameter("atlas",scenery.atlas)
 pasture.set_shader_parameter("arena_center",parent.to_global(center))
 pasture.set_shader_parameter("radius",RADIUS)
 var near=-19.0 if canal else -15.0
 scenery.mesh(parent,bank_mesh(near),center,Vector3.ONE,pasture).name="KingsroadPasture"
 var grove=[]
 for index in TREES.size():
  var tree=TREES[index]
  var depth=tree.y-6.4 if canal else tree.y
  var height=bank_height(tree.x,depth,near) if depth<near else 0.0
  grove.append([center+Vector3(tree.x,height,depth),83*index+67,tree.z])
 scenery.arena_grove(parent,grove,"road")
