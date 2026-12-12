extends RefCounted
## The detached gate opens onto the ascending road below the hill city.

const Fortification=preload("res://scripts/fortification.gd")
const SkylineShader=preload("res://assets/shaders/arena-panorama.gdshader")
const ApronShader=preload("res://assets/shaders/kingsroad-pasture.gdshader")
const FieldSight=preload("res://scripts/field_scenery_sight.gd")
const GATE_DEPTH=-9.0
const RADIUS=49.0
const COURT_SCALE=3.0
const GARDEN_WICKET=Vector2(6.0,8.5)
const GARDEN_ARENA_RADIUS=3.25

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

static func has_garden_walk(level: Dictionary) -> bool:
 if not uses_road(level):return false
 var rows: Array=level.map
 return rows.size()>10 and rows[8].substr(6,4)=="pppp" and rows[9].substr(6,4)=="pp#p" and rows[10].substr(6,4)=="pp~#"

static func garden_context(level: Dictionary,midpoint: Vector2,axis: Vector2) -> Dictionary:
 var offset=GARDEN_WICKET-midpoint
 if offset.length_squared()>GARDEN_ARENA_RADIUS*GARDEN_ARENA_RADIUS or not has_garden_walk(level):return {}
 var depth=Vector2(-axis.y,axis.x)
 return {"x":clampf(offset.dot(axis)*1.73,-4.5,4.5),"z":-4.55-absf(offset.dot(depth))*.40,"yaw":.43*axis.x}

static func map_garden(scenery,parent: Node3D,game):
 if not has_garden_walk(game.info()):return
 garden_wicket(scenery,parent,Vector3(GARDEN_WICKET.x,0,GARDEN_WICKET.y))

static func arena_garden(scenery,parent: Node3D,center: Vector3,context: Dictionary):
 if context.is_empty():return
 var wicket=garden_wicket(scenery,parent,center+Vector3(context.x,0,context.z))
 wicket.rotation.y=context.yaw
 wicket.scale=Vector3.ONE*2.12

static func garden_wicket(scenery,parent: Node3D,position: Vector3) -> Node3D:
 var wicket=Node3D.new()
 wicket.name="GardenersWicket";wicket.position=position;parent.add_child(wicket)
 var sight=parent.get_meta(FieldSight.FIELD_META,null) if parent.has_meta(FieldSight.FIELD_META) else null
 var stone=scenery.detail_material(3)
 var oak=scenery.building_material(scenery.BuildingFinish.OAK)
 var clay=scenery.building_material(scenery.BuildingFinish.OCHRE_PLASTER).duplicate()
 clay.set_shader_parameter("base_color",Color("9c573d"))
 var foliage=scenery.foliage_material(0)
 if sight!=null:
  stone=sight.paint(stone);oak=sight.paint(oak);clay=sight.paint(clay);foliage=sight.paint(foliage)
 for side in [-1.0,1.0]:
  var x=side*.53
  scenery.block(wicket,Vector3(x,.045,0),Vector3(.23,.09,.34),stone).name="PierFoot"
  for course in range(4):
   var depth=.286 if course%2==0 else .254
   scenery.block(wicket,Vector3(x,.152+course*.134,0),Vector3(.166,.126,depth),stone).name="PierCourse"
  scenery.block(wicket,Vector3(x,.634,0),Vector3(.225,.063,.32),stone).name="Impost"
  var pot=Vector3(side*.81,0,side*.12)
  scenery.cylinder(wicket,pot+Vector3.UP*.092,.184,.092,Color.WHITE,.131).material_override=clay
  scenery.cylinder(wicket,pot+Vector3.UP*.186,.048,.132,Color.WHITE,.139).material_override=clay
  var bed=Vector3(side*.92,0,-.32)
  scenery.block(wicket,bed+Vector3.UP*.079,Vector3(.59,.158,.26),stone).name="GardenBed"
  var crowns=[pot+Vector3(0,.28,0),bed+Vector3.UP*.25,bed+Vector3(side*.18,.23,0),Vector3(side*.573,.66,-.09),Vector3(side*.44,.99+side*.055,.035)]
  for crown in crowns:
   for heading in [0.22,1.83]:
    var card=scenery.mesh(wicket,scenery.leaf_card,crown,Vector3(.39,.352,1),foliage)
    card.name="Hawthorn"
    card.rotation=Vector3(.19,heading,side*.28)
 var curve=scenery.arch_span(wicket,Vector3(0,.641,0),.461,.151,.258)
 curve.material_override=stone
 var tiles=scenery.arch_span(wicket,Vector3(0,.641,0),.609,.069,.37)
 tiles.name="ClayCoping";tiles.material_override=clay
 scenery.block(wicket,Vector3(0,.009,0),Vector3(.92,.018,.28),stone).name="WornThreshold"
 var leaf=Node3D.new()
 leaf.name="GardenGateLeaf";leaf.position=Vector3(.435,0,0);leaf.rotation.y=-PI*.5;wicket.add_child(leaf)
 for bar in range(6):
  var top=.505-.04*float(bar)/5.0
  scenery.block(leaf,Vector3(-.035-bar*.11,top*.5,0),Vector3(.041,top,.043),oak).name="GatePicket"
 for height in [.146,.369]:
  scenery.block(leaf,Vector3(-.31,height,-.022),Vector3(.644,.038,.055),oak).name="GateRail"
 scenery.timber_span(leaf,Vector3(-.58,.12,.017),Vector3(-.045,.44,.017),Vector2(.033,.029),oak).name="GateBrace"
 return wicket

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
