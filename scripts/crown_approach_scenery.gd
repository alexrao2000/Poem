extends RefCounted
## The detached gate opens onto the ascending road below the hill city.

const Fortification=preload("res://scripts/fortification.gd")
const SkylineShader=preload("res://assets/shaders/arena-panorama.gdshader")
const ApronShader=preload("res://assets/shaders/kingsroad-pasture.gdshader")
const GATE_DEPTH=-9.0
const RADIUS=49.0
const COURT_SCALE=3.0

static func uses_road(level: Dictionary) -> bool:
 return level.get("environment")=="castle" and level.get("place")=="Crown Approach" and level.get("field_setting","standard")=="standard"

static func paint_road(material: ShaderMaterial,map_origin: Vector2,world_origin: Vector3,axis: Vector2,scale: float) -> ShaderMaterial:
 material.set_shader_parameter("crown_road",true)
 material.set_shader_parameter("crown_map_origin",map_origin)
 material.set_shader_parameter("crown_world_origin",Vector2(world_origin.x,world_origin.z))
 material.set_shader_parameter("crown_axis",axis)
 material.set_shader_parameter("crown_scale",scale)
 return material

static func arena_road(material: ShaderMaterial,road: Dictionary,world_center: Vector3) -> ShaderMaterial:
 return paint_road(material.duplicate(),road.midpoint,world_center,road.axis,COURT_SCALE)

static func build(scenery,parent: Node3D,center: Vector3,projection: Dictionary):
 var skyline=ShaderMaterial.new()
 skyline.shader=SkylineShader
 var apron=ShaderMaterial.new()
 apron.shader=ApronShader
 var painting=load("res://assets/art/crown-approach-skyline.webp")
 for paint in [skyline,apron]:
  paint.set_shader_parameter("skyline",painting)
  paint.set_shader_parameter("horizon",.673)
  paint.set_shader_parameter("vertical_span",.57)
  paint.set_shader_parameter("panorama_offset",-.13)
 scenery.painted_horizon(parent,center,skyline,RADIUS,63.0,-12.0).name="CrownApproachSkyline"
 apron.set_shader_parameter("atlas",scenery.atlas)
 apron.set_shader_parameter("arena_center",parent.to_global(center))
 apron.set_shader_parameter("radius",RADIUS)
 apron.set_shader_parameter("grass_tint",Vector3(.70,.75,.80))
 apron.set_shader_parameter("fade_depth",Vector2(15.0,31.0))
 scenery.ground(parent,center+Vector3(0,-.045,-35.35),Vector2(112,51),0,apron).name="CityApron"
 var road=Node3D.new();road.name="InnerGateRoad";road.position=center
 parent.add_child(road)
 var inner_paint=arena_road(scenery.ground_material(3),projection,parent.to_global(center)) if not projection.is_empty() else null
 var paving=scenery.ground(road,Vector3(0,.006,-8.65),Vector2(2.72,11.3),3,inner_paint)
 paving.name="InnerGatePaving"
 paving.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var riser=Fortification.wall_paint(Color("777c74"))
 var coping=Fortification.wall_paint(Color("919387"))
 for step in range(5):
  var surface_height=(step+1)*.115
  var depth=-14.3-(step+.5)*1.08
  scenery.block(road,Vector3(0,(surface_height-.1)*.5,depth),Vector3(2.72,surface_height+.10,1.08),riser).name="StreetRiser"
  scenery.ground(road,Vector3(0,surface_height+.003,depth),Vector2(2.70,1.079),3).name="StreetTread"
  for side in [-1.0,1.0]:
   scenery.block(road,Vector3(side*1.45,surface_height-.07,depth),Vector3(.21,.30,1.08),riser).name="StreetKerb"
   scenery.block(road,Vector3(side*1.45,surface_height+.09,depth),Vector3(.28,.078,1.08),coping).name="StreetKerbCap"
 for side in [-1.0,1.0]:
  var depth=GATE_DEPTH-2.65
  scenery.block(road,Vector3(side*2.48,.23,depth-.36),Vector3(1.66,.57,2.44),riser).name="StreetRetainingWall"
  scenery.block(road,Vector3(side*2.48,.53,depth-.36),Vector3(1.72,.15,2.50),coping).name="StreetWallCap"
  post_lamp(scenery,road,Vector3(side*1.63,0,depth))

static func post_lamp(scenery,parent: Node3D,position: Vector3):
 var iron=Color("45433e")
 var brass=Color("927447")
 var glass=scenery.material(Color("dfa66c"))
 glass.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 scenery.block(parent,position+Vector3.UP*.065,Vector3(.27,.13,.25),iron).name="StreetLampFoot"
 scenery.cylinder(parent,position+Vector3.UP*.63,1.1,.037,iron,.027).name="StreetLampStand"
 scenery.block(parent,position+Vector3.UP*1.20,Vector3(.186,.064,.186),brass).name="StreetLampTray"
 scenery.block(parent,position+Vector3.UP*1.325,Vector3(.131,.20,.131),glass).name="StreetLampGlass"
 for corner in [Vector2(-1,-1),Vector2(-1,1),Vector2(1,-1),Vector2(1,1)]:
  scenery.block(parent,position+Vector3(corner.x*.071,1.325,corner.y*.071),Vector3(.018,.21,.018),iron).name="StreetLampFrame"
 scenery.cylinder(parent,position+Vector3.UP*1.50,.14,.128,iron,.027).name="StreetLampRoof"
