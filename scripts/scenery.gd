extends RefCounted
const MapSurface=preload("res://scripts/map_surface.gd")
const RiverBank=preload("res://scripts/river_bank.gd")
const RiverChain=preload("res://scripts/river_chain.gd")
const MapGround=preload("res://scripts/map_ground.gd")
const WindCloth=preload("res://scripts/wind_cloth.gd")
const Architecture=preload("res://scripts/architecture.gd")
const Fortification=preload("res://scripts/fortification.gd")
const Fountain=preload("res://scripts/fountain.gd")
const AmbientDrift=preload("res://scripts/ambient_drift.gd")
const CROSSWIND_DIRECTION=Vector2(.94,-.34)
const Snowdrifts=preload("res://scripts/snowdrift_scenery.gd")
const ChimneySmoke=preload("res://scripts/chimney_smoke.gd")
const GroundCover=preload("res://scripts/ground_cover.gd")
const ConiferCrowns=preload("res://scripts/conifer_crowns.gd")
const BarrelVisuals=preload("res://scripts/barrel_visuals.gd")
const HarborBoat=preload("res://scripts/harbor_boat.gd")
const HarborNet=preload("res://scripts/harbor_net.gd")
const HarborSignal=preload("res://scripts/harbor_signal.gd")
const HarborBreakwater=preload("res://scripts/harbor_breakwater.gd")
const HarborCargoCrane=preload("res://scripts/harbor_cargo_crane.gd")
const HarborCoast=preload("res://scripts/harbor_coast.gd")
const WindbreakFixture=preload("res://scripts/windbreak_fixture.gd")
const HarborGulls=preload("res://scripts/harbor_gulls.gd")
const ArenaRidges=preload("res://scripts/arena_ridges.gd")
const PassEscarpment=preload("res://scripts/pass_escarpment.gd")
const WindscarCanvas=preload("res://scripts/windscar_canvas.gd")
const PassBeaconDetails=preload("res://scripts/pass_beacon_details.gd")
const RuinedColumns=preload("res://scripts/ruined_columns.gd")
const SanctuaryPlinth=preload("res://scripts/sanctuary_plinth.gd")
const TrailLanterns=preload("res://scripts/trail_lanterns.gd")
const GreywoodShelter=preload("res://scripts/greywood_shelter.gd")
const GreywoodCrossing=preload("res://scripts/greywood_crossing.gd")
const CinderfordMarket=preload("res://scripts/cinderford_market.gd")
const CinderfordStream=preload("res://scripts/cinderford_stream.gd")
const LowwaterCamp=preload("res://scripts/lowwater_camp.gd")
const BentMileRoad=preload("res://scripts/bent_mile_road.gd")
const MeasuresCourt=preload("res://scripts/measures_court.gd")
const CharterLandscape=preload("res://scripts/charter_landscape.gd")
const NightSignal=preload("res://scripts/night_signal.gd")
const ReadingDesks=preload("res://scripts/reading_desks.gd")
const UnlockedMill=preload("res://scripts/unlocked_mill.gd")
const CharterSteps=preload("res://scripts/charter_steps.gd")
const ReedTollhouse=preload("res://scripts/reed_tollhouse.gd")
const AbbeyMosaic=preload("res://scripts/abbey_mosaic.gd")
const AbbeyVigil=preload("res://scripts/abbey_vigil.gd")
const AbbeyInfirmary=preload("res://scripts/abbey_infirmary.gd")
const AbbeyFanlight=preload("res://scripts/abbey_fanlight.gd")
const ABBEY_HORIZON=preload("res://assets/art/hallow-abbey-horizon.webp")
const CrownApproach=preload("res://scripts/crown_approach_scenery.gd")
const Valley=preload("res://scripts/world_map_battle.gd")
const Storybook=preload("res://scripts/storybook_field.gd")
const ABBEY_COURT_BACK_ROW=1
const ABBEY_ALCOVE_RADIUS=.39
static var abbey_alcove_mesh: ArrayMesh
const ABBEY_GROVE_SITES=[
 Vector2(-7.9,-1.54),Vector2(-5.4,-.60),Vector2(-2.7,-1.70),Vector2(-1.05,-.43),
 Vector2(1.65,-1.50),Vector2(4.65,-.85),Vector2(6.85,-1.50),Vector2(8.15,-.55),
]
const KingsroadHoist=preload("res://scripts/kingsroad_hoist.gd")
const KingsroadLandscape=preload("res://scripts/kingsroad_landscape.gd")
const StarfallChart=preload("res://scripts/starfall_chart.gd")
const KilnYard=preload("res://scripts/kiln_yard.gd")
const Workrooms=preload("res://scripts/charter_workrooms.gd")
const ArchiveCabinetSight=preload("res://scripts/archive_cabinet_sight.gd")
const FieldScenerySight=preload("res://scripts/field_scenery_sight.gd")
const StarfallTerrain=preload("res://scripts/starfall_terrain.gd")
const AqueductWheel=preload("res://scripts/aqueduct_waterwheel.gd")
const AqueductReservoir=preload("res://scripts/aqueduct_reservoir.gd")
const ReddeepCart=preload("res://scripts/reddeep_slag_cart.gd")
const HearthFire=preload("res://scripts/hearth_fire.gd")
const ReddeepWorks=preload("res://scripts/reddeep_works.gd")
const ARENA_GROVE_CACHE_LIMIT=4
const ARENA_DECK_WIDTH=21.0
const ARENA_DECK_DEPTH=4.98
const HARBOR_PIER_WIDTH=11.0
const HARBOR_PIER_OFFSET=6.6
const EngineConduits=preload("res://scripts/sun_engine_conduits.gd")
const EngineVault=preload("res://scripts/sun_engine_vault.gd")
const MAX_CACHED_CYLINDERS=256
const HOUSE_SCALE=1.2
const VILLAGE_HOUSE_BACKDROP_SCALE=1.7
const ROAD_CANAL_NEAR=-5.0
const ROAD_CANAL_FAR=-13.0
const MAP_WATER_LEVEL=-.07
const ROAD_CANAL_LEVEL=-.11
const HARBOR_QUAY_EDGE=-5.4
const HARBOR_QUAY_LEVEL=-.11
const MILL_MAP_SITE=Vector3(8.25,-.15,-2.85)
const MILL_ARENA_SITE=Vector3(-9,0,-13)
const MILL_ALTERNATE_SITE=Vector3(-2,0,-15)
const MILL_DISTANT_SITE=Vector3(-9,0,-21)
const PASS_BEACON_SITES={
 "PassBeaconWest":{"field":Vector2(-8.13,-.35),"arena":Vector2(-3.1,-4.25)},
 "PassBeaconEast":{"field":Vector2(12.57,-.98),"arena":Vector2(8.2,-4.68)},
}
# Left and right roadside groves lead into a lower, more distant orchard.
const VILLAGE_TREES=[
 {"position":Vector2(-15.7,-8.8),"scale":2.3},
 {"position":Vector2(-17.4,-13.1),"scale":2.55},
 {"position":Vector2(-12.0,-14.4),"scale":2.4},
 {"position":Vector2(15.5,-9.1),"scale":2.37},
 {"position":Vector2(18.6,-11.8),"scale":2.65},
 {"position":Vector2(11.7,-15.1),"scale":2.4},
 {"position":Vector2(-18.9,-22.3),"scale":2.95},
 {"position":Vector2(-13.7,-24.8),"scale":2.7},
 {"position":Vector2(-9.9,-22.6),"scale":2.45},
 {"position":Vector2(-5.2,-24.3),"scale":2.68},
 {"position":Vector2(.2,-25.0),"scale":2.55},
 {"position":Vector2(5.5,-22.5),"scale":2.37},
 {"position":Vector2(9.8,-25.1),"scale":2.55},
 {"position":Vector2(14.8,-21.9),"scale":2.7},
 {"position":Vector2(19.1,-24.1),"scale":2.9},
]
enum BuildingFinish { LIME_PLASTER, OCHRE_PLASTER, OAK, DECK_WOOD }
const BUILDING_FINISHES=[
 {"color":Color("c5bca4"),"scale":.66,"weight":.66},
 {"color":Color("b19e80"),"scale":.60,"weight":.56},
 {"color":Color("655240"),"scale":.64,"weight":.68},
 {"color":Color("8b7a68"),"scale":.70,"weight":.62},
]
const HARBOR_WAVE_SPEED=.46
const WATER_STYLES={
 "river":{"deep_color":Color("28453b"),"crest_color":Color("a4b593"),"flow_direction":Vector2(0,1),"wave_scale":Vector2(.94,1.08),"wave_speed":1.14,"crest_strength":.31},
 "lowwater":{"deep_color":Color("354b42"),"crest_color":Color("9eae9a"),"flow_direction":Vector2(0,1),"wave_scale":Vector2(.70,.39),"wave_speed":1.10,"crest_strength":.22},
 "road":{"deep_color":Color("285054"),"crest_color":Color("a3b8a6"),"flow_direction":Vector2(1,0),"wave_scale":Vector2(.83,.92),"wave_speed":.86,"crest_strength":.30},
 "mill_gate":{"deep_color":Color("31504e"),"crest_color":Color("a3b9aa"),"flow_direction":Vector2.DOWN,"wave_scale":Vector2(.77,.72),"wave_speed":.95,"crest_strength":.24},
 "harbor":{"deep_color":Color("263945"),"crest_color":Color("a5b0a3"),"flow_direction":Vector2(.8,.6),"wave_scale":Vector2(.47,.46),"wave_speed":HARBOR_WAVE_SPEED,"crest_strength":.31,"harbor_swell":true},
 "harbor_mist":{"deep_color":Color("354e5b"),"crest_color":Color("abbabc"),"flow_direction":Vector2(.8,.6),"wave_scale":Vector2(.47,.46),"wave_speed":HARBOR_WAVE_SPEED,"crest_strength":.22,"harbor_swell":true},
 "aqueduct":{"deep_color":Color("425654"),"crest_color":Color("94a29b"),"flow_direction":Vector2(1,0),"wave_scale":Vector2(.82,1.4),"wave_speed":.42,"crest_strength":.24},
 # Preserve the spacing of the diagonal ripples on the normalized flow axes.
 "archive":{"deep_color":Color("343e3c"),"crest_color":Color("9b9c80"),"flow_direction":Vector2(.387232484,.921982106),"wave_scale":Vector2(.846003404,.531463677),"wave_speed":.35,"crest_strength":.22},
 "furnace":{"deep_color":Color("404144"),"crest_color":Color("be9675"),"flow_direction":Vector2(0,1),"wave_scale":Vector2(.72,1.02),"wave_speed":.47,"crest_strength":.27},
 "engine":{"deep_color":Color("354351"),"crest_color":Color("91a9b8"),"flow_direction":Vector2(.6,.8),"wave_scale":Vector2(.64,.76),"wave_speed":.34,"crest_strength":.29},
}
# Shared landscape construction for the tactical board and battle stage.
# Masonry spans use closed wedge stones with small joints and an open underside.
var materials: Dictionary = {}
var batching_enabled=true
var batcher=preload("res://scripts/static_batch.gd").new()
var print_case_meshes: Array[Dictionary]=[]
var ground_cover=GroundCover.new()
var conifer_crowns=ConiferCrowns.new()
var reddeep_works=ReddeepWorks.new()
var arena_groves: Dictionary={}
var unit_block=BoxMesh.new()
var leaf_card=QuadMesh.new()
var planes: Dictionary={}
var cylinders: Dictionary={}
var cylinder_environment=""
static var arch_shapes: Dictionary={}
static var aqueduct_fall: ArrayMesh
static var aqueduct_flow_paint: ShaderMaterial
static var aqueduct_foam_paint: ShaderMaterial
var atlas: Texture2D
var environment_atlas: Texture2D
var foliage_atlas: Texture2D
var building_atlas: Texture2D

func _init():
 atlas=load("res://assets/art/terrain-atlas.png")
 environment_atlas=load("res://assets/art/environment-atlas.png")
 foliage_atlas=load("res://assets/art/foliage-cards-v1.png")

func detail_material(tile: int) -> ShaderMaterial:
 var key="detail"+str(tile)
 if materials.has(key):return materials[key]
 var shader=Shader.new()
 shader.code="""shader_type spatial;
 uniform sampler2D atlas_texture : source_color, filter_linear_mipmap;
 uniform vec2 quadrant;
 #include "res://assets/shaders/field-scenery-fog.gdshaderinc"
 varying vec2 ground;
 void vertex() {
  ground = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
 }
 void fragment() {
  vec3 pigment=texture(atlas_texture,UV*0.496+0.002+quadrant).rgb*vec3(0.91,0.94,0.91);
  ALBEDO=shade_scenery_for_fog(pigment,ground);
  ROUGHNESS=0.9;
 }
 """
 var m=ShaderMaterial.new();m.shader=shader;m.set_shader_parameter("atlas_texture",environment_atlas)
 m.set_shader_parameter("quadrant",Vector2((tile%2)*.5,(tile/2)*.5));materials[key]=m
 return m

func has_harbor_mist(game) -> bool:
 var level=game.info()
 return level.get("environment","")=="harbor" and level.get("field_setting","")!="lantern_quay" and game.Fog.active(game)

func default_signal_sites(game) -> Array:
 var level=game.info()
 if not game.Fog.active(game) or level.get("field_setting","") in [Storybook.SETTING,"night_beacon","print_room"] or has_harbor_mist(game):return []
 var signals=NightSignal.stations(level)
 if level.get("environment","")=="forest":
  signals.erase(GreywoodShelter.lamp_site(level))
 return signals

func water_material(theme="",across_stage: int=0) -> ShaderMaterial:
 var style=WATER_STYLES.get(theme,{})
 var key="water" if style.is_empty() else "water_"+theme
 if across_stage!=0:key+="_stage_"+str(signi(across_stage))
 if not materials.has(key):
  var m=ShaderMaterial.new()
  m.shader=preload("res://assets/shaders/water.gdshader")
  for parameter in style:m.set_shader_parameter(parameter,style[parameter])
  if across_stage!=0:m.set_shader_parameter("flow_direction",Vector2.RIGHT*signi(across_stage))
  materials[key]=m
 return materials[key]

func harbor_arena_water(context: Dictionary,center: Vector3) -> ShaderMaterial:
 var map_water=water_material("harbor_mist" if context.get("harbor_mist",false) else "harbor")
 if not context.has("harbor_water_axis"):return map_water
 var axis: Vector2=context.harbor_water_axis
 var depth=Vector2(-axis.y,axis.x)
 var midpoint: Vector2=context.harbor_water_center
 var flow: Vector2=map_water.get_shader_parameter("flow_direction")
 var arena_water=map_water.duplicate() as ShaderMaterial
 # Sample the same wind at the map midpoint, with the combat deck as its new axis.
 arena_water.set_shader_parameter("flow_direction",Vector2(flow.dot(axis),flow.dot(depth)))
 arena_water.set_shader_parameter("sample_shift",Vector2(midpoint.dot(axis)-center.x,midpoint.dot(depth)-center.z))
 return arena_water

func add_river_foam(parent: Node3D,position: Vector3,shape: ArrayMesh,arena=false):
 if shape==null:return
 var key="river_foam_arena" if arena else "river_foam_map"
 if not materials.has(key):
  var paint=ShaderMaterial.new();paint.shader=preload("res://assets/shaders/river_foam.gdshader")
  paint.set_shader_parameter("flow_direction",Vector2.RIGHT if arena else Vector2.DOWN)
  paint.set_shader_parameter("foam_depth",RiverBank.FOAM_DEPTH)
  materials[key]=paint
 var foam=mesh(parent,shape,position,Vector3.ONE,materials[key]);foam.name="RiverFoam"
 foam.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func building_material(finish: int) -> ShaderMaterial:
 var key="building"+str(finish)
 if not materials.has(key):
  if building_atlas==null:building_atlas=load("res://assets/art/plaster-timber-v1.png")
  var style=BUILDING_FINISHES[finish]
  var paint=ShaderMaterial.new()
  paint.shader=preload("res://assets/shaders/plaster-timber.gdshader")
  paint.set_shader_parameter("atlas_texture",building_atlas)
  paint.set_shader_parameter("cell_origin",Vector2((finish%2)*.5,.5 if finish>=2 else 0.0))
  paint.set_shader_parameter("base_color",style.color)
  paint.set_shader_parameter("tile_scale",style.scale)
  paint.set_shader_parameter("paint_weight",style.weight)
  materials[key]=paint
 return materials[key]

func material(color: Color) -> StandardMaterial3D:
 var key=color.to_html()
 if materials.has(key):return materials[key]
 var m=StandardMaterial3D.new();m.albedo_color=color;m.roughness=.95
 materials[key]=m
 return m

func ground_material(tile: int,rain_soaked=false,ash_paving=false) -> ShaderMaterial:
 var key="ground"+str(tile)+("_rain" if rain_soaked else "")+("_ash" if ash_paving else "")
 if materials.has(key):return materials[key]
 var shader=preload("res://assets/shaders/ground.gdshader")
 var m=ShaderMaterial.new();m.shader=shader;m.set_shader_parameter("atlas_texture",atlas)
 m.set_shader_parameter("quadrant",Vector2((tile%2)*.5,(tile/2)*.5))
 if rain_soaked:m.set_shader_parameter("rain_soaked",true)
 if ash_paving:m.set_shader_parameter("ash_paving",true)
 if tile in [0,2]:
  m.set_shader_parameter("wang_enabled",true)
  m.set_shader_parameter("natural_surface",0 if tile==0 else 1)
  m.set_shader_parameter("wang_scale",float(atlas.get_width())/512.0)
  m.set_shader_parameter("wang_texture",load("res://assets/art/terrain-wang.png"))
 materials[key]=m
 return m

func mesh(parent: Node3D,shape: Mesh,p: Vector3,scale_value: Vector3,m: Material) -> MeshInstance3D:
 var n=MeshInstance3D.new();n.mesh=shape;n.position=p;n.scale=scale_value;n.material_override=m;parent.add_child(n);return n

func painted_horizon(parent: Node3D,center: Vector3,paint: ShaderMaterial,radius=18.0,height=23.0,base=-.6) -> MeshInstance3D:
 paint.set_shader_parameter("arena_center",parent.to_global(center))
 var view=CylinderMesh.new()
 view.top_radius=radius;view.bottom_radius=radius;view.height=height
 view.radial_segments=48;view.cap_top=false;view.cap_bottom=false
 var backdrop=mesh(parent,view,center+Vector3.UP*(base+height*.5),Vector3.ONE,paint)
 backdrop.name="PaintedLongView";backdrop.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 return backdrop

func block(parent,p,size,paint):
 return mesh(parent,unit_block,p,size,paint if paint is Material else material(paint))

func timber_span(parent: Node3D,first: Vector3,last: Vector3,section: Vector2,paint: Material) -> MeshInstance3D:
 var span=block(parent,(first+last)*.5,Vector3(section.x,first.distance_to(last),section.y),paint)
 span.quaternion=Quaternion(Vector3.UP,(last-first).normalized())
 return span

func plane_shape(size: Vector2) -> PlaneMesh:
 if not planes.has(size):
  var shape=PlaneMesh.new()
  shape.size=size
  planes[size]=shape
 return planes[size]

func ground(parent,p,size,tile,blended: Material=null):
 return mesh(parent,plane_shape(size),p,Vector3.ONE,blended if blended!=null else ground_material(tile))

func cylinder(parent,p,height,radius,color,top=-1.0):
 var upper_radius=radius if top<0 else top
 var key=Vector3(height,radius,upper_radius)
 var shape=cylinders.get(key) as CylinderMesh
 if shape==null:
  shape=CylinderMesh.new();shape.height=height;shape.bottom_radius=radius
  shape.top_radius=upper_radius;shape.radial_segments=8
  if cylinders.size()<MAX_CACHED_CYLINDERS:cylinders[key]=shape
 return mesh(parent,shape,p,Vector3.ONE,material(color))

func boulder(parent,p,radius,paint: Material=null):
 var forms=preload("res://scripts/rock_forms.gd")
 var rock=mesh(parent,forms.mesh(forms.variant_at(p)),p,Vector3(radius,radius*.6,radius*.8),paint if paint!=null else ground_material(1))
 rock.name="Boulder";return rock

func arch_span(parent,p,inner_radius=.5,thickness=.4,depth=.6):
 var key=Vector3(inner_radius,thickness,depth)
 if not arch_shapes.has(key):
  var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
  surface.set_smooth_group(-1)
  var uv=[Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN]
  for segment in range(11):
   var a=segment*PI/11+.008;var b=(segment+1)*PI/11-.008
   var points=[]
   for z in [depth*.5,-depth*.5]:
    for entry in [[a,inner_radius],[a,inner_radius+thickness],[b,inner_radius+thickness],[b,inner_radius]]:
     points.append(Vector3(cos(entry[0])*entry[1],sin(entry[0])*entry[1],z))
   for face in [[0,1,2,3],[7,6,5,4],[0,4,5,1],[1,5,6,2],[2,6,7,3],[3,7,4,0]]:
    for i in [0,2,1,0,3,2]:
     surface.set_uv(uv[i]);surface.add_vertex(points[face[i]])
  surface.generate_normals()
  arch_shapes[key]=surface.commit()
 var span=mesh(parent,arch_shapes[key],p,Vector3.ONE,detail_material(3));span.name="MasonryArch"
 return span

func tree(parent,p,seed_value=0,theme="",snow=false):
 if theme=="mountain" or (theme=="forest" and seed_value%4!=0):
  conifer(parent,p,seed_value,theme,snow)
  return
 var rng=RandomNumberGenerator.new();rng.seed=seed_value+997
 var h=rng.randf_range(1.45,2.1)
 var sight=parent.get_meta(FieldScenerySight.FIELD_META,null) if parent.has_meta(FieldScenerySight.FIELD_META) else null
 var bark=detail_material(2)
 if sight!=null:bark=sight.paint(bark)
 var trunk=cylinder(parent,p+Vector3(0,h*.32,0),h*.72,.075,Color.WHITE,.035)
 trunk.material_override=bark
 for i in range(8):
  var angle=i*2.399
  var center=p+Vector3(cos(angle)*(.22+rng.randf()*.18),h*.65+float(i%3)*.18,sin(angle)*(.22+rng.randf()*.16))
  var leaf_type=2 if seed_value%5==0 else (seed_value+i)%2
  var leaves=foliage_material(leaf_type)
  if sight!=null:leaves=sight.paint(leaves)
  for card in range(3):
   var size=Vector2(1.15+rng.randf()*.18,1.0+rng.randf()*.15)
   var shape=leaf_card
   var card_scale=Vector3(size.x,size.y,1)
   if not batching_enabled:
    # Unbatched wind runs in the card's local units.
    shape=QuadMesh.new();shape.size=size;card_scale=Vector3.ONE
   var n=mesh(parent,shape,center,card_scale,leaves)
   n.rotation=Vector3(-1.05 if card==2 else -.25,angle+card*PI*.5,rng.randf_range(-.15,.15))
  var base=p+Vector3(0,h*.38,0)
  var branch=cylinder(parent,(base+center)*.5,base.distance_to(center),.03,Color.WHITE,.012)
  branch.quaternion=Quaternion(Vector3.UP,(center-base).normalized());branch.material_override=bark

func conifer(parent,p,seed_value,theme,snow=false):
 var rng=RandomNumberGenerator.new();rng.seed=seed_value+12043
 var mountain=theme=="mountain"
 var variant=seed_value%2+(2 if mountain else 0)
 var height=rng.randf_range(1.26,1.57) if mountain else rng.randf_range(1.44,1.72)
 var stem_height=height*.76
 var sight=parent.get_meta(FieldScenerySight.FIELD_META,null) if parent.has_meta(FieldScenerySight.FIELD_META) else null
 var bark=detail_material(2)
 var needles=conifer_crowns.material(snow)
 if sight!=null:bark=sight.paint(bark);needles=sight.paint(needles)
 var trunk=cylinder(parent,p+Vector3(0,stem_height*.5,0),stem_height,height*.043,Color.WHITE,height*.009)
 trunk.name="ConiferTrunk"
 trunk.material_override=bark
 var crown=mesh(parent,conifer_crowns.shape(variant),p,Vector3.ONE*height,needles)
 crown.name="ConiferCrown"
 crown.rotation.y=rng.randf()*TAU
 crown.extra_cull_margin=.02
 crown.set_meta("conifer_variant",variant)

func ridge_edges(parent,game,point: Vector2i,stone: Material=null):
 var height=MapSurface.RIDGE_HEIGHT
 for side in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
  if game.high_ground(point+side):continue
  var outward=Vector3(side.x,0,side.y)
  var center=Vector3(point.x,height*.5,point.y)+outward*.485
  var ledge=block(parent,center,Vector3(.07,height,1) if side.x!=0 else Vector3(1,height,.07),Color.WHITE)
  ledge.name="RidgeFace";ledge.material_override=stone if stone!=null else detail_material(3)
  if game.terrain(point)=="p" and game.terrain(point+side)=="p":
   for tread in 3:
    var step_height=height*(3-tread)/4.0
    var step_center=Vector3(point.x,step_height*.5,point.y)+outward*(.536+tread*.081)
    var stair=block(parent,step_center,Vector3(.086,step_height,.53) if side.x!=0 else Vector3(.53,step_height,.086),Color("8a7962"))
    stair.name="RidgeStair"


func bridge(parent,p,vertical=false,open_sides: Array[int]=[],cinderford=false) -> Node3D:
 var root=Node3D.new();parent.add_child(root);root.position=p
 if vertical:root.rotation.y=PI/2
 var deck=building_material(BuildingFinish.DECK_WOOD)
 for i in range(7):
  block(root,Vector3((i-3)*.145,MapSurface.BRIDGE_HEIGHT-.045,0),Vector3(.135,.09,.98),deck).name="BridgePlank"
 for side in [-1,1]:
  if side in open_sides:continue
  var z=float(side)*.43
  if cinderford:
   CinderfordStream.handrail(self,root,Vector3(0,MapSurface.BRIDGE_HEIGHT,z),1.0,CinderfordStream.TACTICAL_RAIL_STATIONS,.25)
   continue
  block(root,Vector3(0,.25,z),Vector3(1,.07,.055),Color("665747")).name="BridgeRail_"+str(side)
  for x in [-.4,.4]:block(root,Vector3(x,.16,z),Vector3(.065,.4,.065),Color("655444"))
 var supports=building_material(BuildingFinish.OAK)
 for z in [-.27,.27]:
  block(root,Vector3(0,-.061,z),Vector3(1,.12,.11),supports).name="BridgeStringer"
  for x in [-.36,.36]:
   block(root,Vector3(x,-.145,z),Vector3(.105,.21,.115),supports).name="BridgePile"
 for x in [-.36,.36]:
  block(root,Vector3(x,-.11,0),Vector3(.115,.10,.68),supports).name="BridgeCrossbeam"
 return root

func harbor_pier(parent,p,game,tile: Vector2i):
 var horizontal=game.terrain(tile+Vector2i.LEFT)=="=" or game.terrain(tile+Vector2i.RIGHT)=="="
 var perpendicular=Vector2i.DOWN if horizontal else Vector2i.RIGHT
 var openings: Array[int]=[]
 for side in [-1,1]:
  if game.terrain(tile+perpendicular*side) not in ["#","~"]:openings.append(side)
 bridge(parent,p,not horizontal,openings).name="HarborPier_%d_%d"%[tile.x,tile.y]

func sanctuary(parent,p):
 mesh(parent,SanctuaryPlinth.mesh(),p,Vector3.ONE,SanctuaryPlinth.material()).name="SanctuaryPlinth"

func house(parent,p,scale_value=1.0,roof_variant=-1,warehouse=false,vented=false):
 var root=Node3D.new();parent.add_child(root);root.position=p;root.scale=Vector3.ONE*scale_value
 root.name="House"
 if roof_variant<0:roof_variant=Architecture.variant_at(p)
 root.set_meta("roof_variant",roof_variant)
 var sight=parent.get_meta(FieldScenerySight.FIELD_META,false)
 var plaster=building_material(BuildingFinish.OCHRE_PLASTER if warehouse else BuildingFinish.LIME_PLASTER)
 var oak=building_material(BuildingFinish.OAK)
 var stone=detail_material(3)
 var roof_paint: Material=Architecture.material()
 if sight:
  plaster=sight.paint(plaster);oak=sight.paint(oak);stone=sight.paint(stone)
  roof_paint=sight.roof_paint(roof_paint)
 block(root,Vector3(0,.6,0),Vector3(1.6,1.2,1.25),plaster).name="PlasterWall"
 # Stone foundation, half-timber braces, door and windows.
 block(root,Vector3(0,.08,0),Vector3(1.7,.16,1.34),stone).name="StoneFoundation"
 for x in [-.76,0,.76]:block(root,Vector3(x,.6,.64),Vector3(.06,1.2,.06),oak)
 for y in [.2,.95]:block(root,Vector3(0,y,.64),Vector3(1.6,.055,.055),oak)
 block(root,Vector3(-.3,.39,.67),Vector3(.28,.65,.025),oak)
 block(root,Vector3(.4,.7,.67),Vector3(.27,.3,.025),Color("49616b"))
 for x in [.25,.55]:block(root,Vector3(x,.7,.69),Vector3(.06,.36,.05),Color("7a8379"))
 for y in [.54,.85]:block(root,Vector3(.4,y,.7),Vector3(.37,.045,.045),Color("796854"))
 block(root,Vector3(.4,.7,.71),Vector3(.025,.3,.025),Color("baab8e"))
 block(root,Vector3(-.3,.05,.85),Vector3(.5,.1,.4),Color("a4a18e"))
 for x in [-.48,-.12]:block(root,Vector3(x,.42,.7),Vector3(.05,.72,.05),Color("76624b"))
 block(root,Vector3(-.3,.79,.7),Vector3(.4,.06,.06),Color("76624b"))
 for x in [-.82,.82]:
  for z in [-.48,.48]:block(root,Vector3(x,.6,z),Vector3(.05,1.2,.06),oak)
  for y in [.25,.95]:block(root,Vector3(x,y,0),Vector3(.05,.06,1.25),oak)
 for z in [-.63,.63]:
  var gable=SurfaceTool.new();gable.begin(Mesh.PRIMITIVE_TRIANGLES)
  for point in [Vector3(-.8,1.2,z),Vector3(.8,1.2,z),Vector3(0,1.7,z)]:gable.add_vertex(point)
  gable.generate_normals()
  mesh(root,gable.commit(),Vector3.ZERO,Vector3.ONE,plaster).name="PlasterGable"
  block(root,Vector3(0,1.42,z),Vector3(.065,.55,.06),oak)
 var roof=mesh(root,Architecture.roof(roof_variant),Vector3.ZERO,Vector3.ONE,roof_paint);roof.name="TiledRoof"
 block(root,Vector3(.5,1.6,-.3),Vector3(.23,.7,.25),stone).name="ChimneyStone"
 var cap=ChimneySmoke.OUTLET-Vector3.UP*.04
 var cap_color=Color("686c68")
 if vented:
  for side in [-1,1]:
   block(root,cap+Vector3(side*.09875,0,0),Vector3(.0925,.08,.30),cap_color).name="ChimneyRim"
   block(root,cap+Vector3(0,0,side*.10125),Vector3(.105,.08,.0975),cap_color).name="ChimneyRim"
 else:block(root,cap,Vector3(.29,.08,.30),cap_color)
 for z in [-.25,.18]:barrel(root,Vector3(.95,0,z),.75)
 var sign=block(root,Vector3(-.56,.92,.78),Vector3(.28,.18,.045),Color("74634c"));sign.rotation.z=.05
 block(root,Vector3(-.56,.92,.81),Vector3(.12,.025,.01),Color("c2af78"))
 for x in [-.7,.7]:
  var shrub=SphereMesh.new();shrub.radius=.15;shrub.height=.25;shrub.radial_segments=7;shrub.rings=4
  mesh(root,shrub,Vector3(x,.13,.78),Vector3(1,.8,1),detail_material(1))
 return root

func landscape(parent,game,dynamic_objectives=false):
 cylinders.clear();cylinder_environment=""
 parent.remove_meta(FieldScenerySight.FIELD_META)
 if game.info().get("presentation","")=="valley_table":
  Valley.build(parent,game,self)
  return
 if game.info().get("field_setting","")==Storybook.SETTING:
  Storybook.build(self,parent,game)
  if game.Snow.active(game):
   Snowdrifts.build_map(parent,game)
   map_drift(parent,game,"snow")
  return
 # Keep ground under the whole camera envelope, including larger authored maps.
 var board=game.board_size()
 var wall_stone=detail_material(3)
 if game.Fog.active(game):
  var sight=FieldScenerySight.new(board,parent.to_global(Vector3.ZERO))
  sight.sync(true,game.Fog.sight(game),game.scouted_ground)
  parent.set_meta(FieldScenerySight.FIELD_META,sight)
  wall_stone=sight.paint(wall_stone)
 var center=Vector2(board)*.5
 var extent=maxf(72,64*maxf(board.x/14.0,board.y/10.0))
 var field_setting=game.info().get("field_setting","standard")
 var objective_poles=game.marked_objective_tiles(game.info()) if dynamic_objectives else []
 if field_setting=="print_room" and game.Fog.supports_fog(game.info()):
  var cabinets=ArchiveCabinetSight.new()
  cabinets.configure(board)
  var limited=game.Fog.active(game)
  cabinets.sync(limited,game.Fog.sight(game) if limited else {})
  parent.set_meta(ArchiveCabinetSight.FIELD_META,cabinets)
 var mill=UnlockedMill.places(game) if field_setting==UnlockedMill.SETTING else {}
 var measures=MeasuresCourt.station_tiles(game) if field_setting==MeasuresCourt.SETTING else {}
 var measures_wicket=MeasuresCourt.wicket_tile(game.info()) if field_setting==MeasuresCourt.SETTING else Vector2i(-1,-1)
 var measures_walls=field_setting==MeasuresCourt.SETTING and MeasuresCourt.record_site(game.info()).x>=0
 var measures_yard=MeasuresCourt.delivery_site(game.info()) if measures_walls else Vector2i(-1,-1)
 var measures_stores=[measures_yard+Vector2i(-3,1),measures_yard+Vector2i(1,-3)] if measures_yard.x>=0 else []
 var council_gates=CharterSteps.passages(game) if field_setting==CharterSteps.SETTING else {}
 var procession_walls=council_gates.keys().filter(func(tile):return council_gates[tile].id=="procession_gate")
 var procession_wall_x=procession_walls[0].x if not procession_walls.is_empty() else -1
 var barriers={}
 for site in game.info().get("site_scenes",[]):
  if site.has("barrier") and (game.trials.flags.barriers or game.site_scene_token(site) in game.story_seen):
   barriers[game.Barriers.point(site)]=site
 ReadingDesks.fixtures(self,parent,game)
 if field_setting==MeasuresCourt.SETTING:
  MeasuresCourt.map_records(self,parent,game)
  MeasuresCourt.map_stair(self,parent,game)
 if field_setting=="grain_yard":
  for cell in KilnYard.delivery_points(game):
   KilnYard.delivery_desk(self,parent,Vector3(cell.x+.26,MapSurface.height_at(game,cell),cell.y+.33),.72)
 var engineering=game.Winch.fixtures(self,parent,game)
 var engineered_gates=engineering.gates
 var decks=game.Winch.lowered_decks(game)
 var steam_tiles=game.Flood.points(game.info().flood) if game.Flood.is_steam(game.info()) else []
 var ground_paint=KilnYard.ground(game) if field_setting=="grain_yard" else Workrooms.floor_material() if field_setting=="print_room" else MapGround.material(game,atlas)
 if CrownApproach.uses_road(game.info()):
  CrownApproach.paint_road(ground_paint,Vector2.ZERO,parent.to_global(Vector3.ZERO),Vector2.RIGHT,1.0)
 var ridge_stone=NightSignal.make_rock_paint(ground_material(1),parent,game) if field_setting=="night_beacon" else null
 var theme=game.info().get("environment","village")
 var windscar_cliffs=game.info().get("place","")=="Windscar Pass" and PassEscarpment.has_approaches(game.info())
 var windscar_snow=windscar_cliffs and game.Snow.active(game)
 var cliff_tiles={}
 var sun_engine_map=theme=="engine" and game.info().place=="The Sun Engine"
 var ash_passage=EngineVault.ash_passage(game) if sun_engine_map else {}
 var engine_stone=Fortification.wall_paint(Color("676369")) if sun_engine_map else null
 var engine_coping=Fortification.wall_paint(Color("817c7f")) if sun_engine_map else null
 var starfall_log=StarfallTerrain.log_point(game.info())
 var starfall_grille=StarfallTerrain.garden_site(game.info(),"east_grille")
 var grille_cell=game.Winch.point(starfall_grille.opens_tile) if starfall_grille.has("opens_tile") else StarfallTerrain.NO_SITE
 var dispatch_register=StarfallTerrain.site_point(game.info(),"dispatch_register")
 var dispatch_gate=StarfallTerrain.garden_site(game.info(),"dispatch_gate")
 var dispatch_cell=game.Winch.point(dispatch_gate.opens_tile) if dispatch_gate.has("opens_tile") else StarfallTerrain.NO_SITE
 var washhouse_cell=Vector2i(-1,-1)
 if theme=="furnace" and game.info().get("place","")=="Reddeep":
  for site in game.info().get("site_scenes",[]):
   if site.id=="washhouse_shutter" and site.has("opens_tile"):washhouse_cell=game.Winch.point(site.opens_tile)
 var breakwater_site=HarborBreakwater.map_site(board)
 var lowwater=theme=="village" and field_setting=="lowwater_camp"
 var cinderford_stream=theme=="village" and field_setting=="standard" and game.info().get("place","")=="Cinderford"
 var ferry_cut=CinderfordStream.ferry_cut_row(game) if theme=="village" and mill.is_empty() else -1
 var water_theme="lowwater" if lowwater else UnlockedMill.SETTING if not mill.is_empty() else theme
 if field_setting=="print_room":water_theme="archive"
 var harbor_mist=has_harbor_mist(game)
 if harbor_mist:water_theme="harbor_mist"
 var quay_has_brazier=theme=="harbor" and field_setting=="lantern_quay"
 var far_berth=game.info().get("site_scenes",[]).filter(func(scene):return scene.id=="outer_berth_order") if quay_has_brazier else []
 var quay_signal=HarborSignal.MAP_SITE
 var quay_water: ShaderMaterial
 if quay_has_brazier:
  var goal=game.objective_position()
  quay_signal=Vector3(goal.x+.32,MapSurface.height_at(game,goal),goal.y+.19)
  quay_water=HarborSignal.twilight_water(quay_signal,HarborSignal.MAP_SCALE)
 var outer_paint=ground_material(0) if theme=="abbey" else ground_paint
 if field_setting=="print_room" or sun_engine_map:
  outer_paint=Fortification.wall_paint(Color("484348") if sun_engine_map else Color("59594f")).duplicate()
  var origin=parent.to_global(Vector3(center.x-.5,0,center.y-.5)) if sun_engine_map else Vector3(center.x,0,center.y)
  outer_paint.set_shader_parameter("apron_center",Vector2(origin.x,origin.z))
  outer_paint.set_shader_parameter("apron_half_extent",Vector2(board)*.5+(Vector2(2.0,2.2) if sun_engine_map else Vector2(1.0,1.4)))
 if theme=="observatory" and field_setting!="print_room":
  StarfallTerrain.build_map(self,parent,Vector3(center.x,-.15,center.y),board)
 else:
  if theme=="furnace" and field_setting!="grain_yard":
   ground(parent,Vector3(center.x,-.15,center.y),Vector2.ONE*extent,0,ReddeepWorks.ash(self)).name="ReddeepApron"
  else:
   var apron=ground(parent,Vector3(center.x,-.15,center.y),Vector2.ONE*extent,0,outer_paint)
   if sun_engine_map:apron.name="EngineApron"
 var building_cells={}
 for item in game.info().get("landmarks",[]):
  if item.has("footprint"):
   var area=item.footprint
   for y in range(area[1],area[1]+area[3]):
    for x in range(area[0],area[0]+area[2]):building_cells[Vector2i(x,y)]=true
 var woodland_outlets=RiverBank.outlets(game) if theme=="forest" and field_setting=="standard" else []
 if not woodland_outlets.is_empty():
  RiverBank.extend_outlets(self,parent,woodland_outlets,MAP_WATER_LEVEL,water_material(water_theme),ground_paint,"WoodlandCreek")
 if lowwater:
  LowwaterCamp.edge_reaches(self,parent,game,MAP_WATER_LEVEL)
 elif theme=="village" and mill.is_empty():
  CinderfordStream.build(self,parent,game,extent,MAP_WATER_LEVEL,ferry_cut,cinderford_stream)
 elif theme=="river":
  var water=water_material(theme)
  var river=plane_shape(Vector2(2,extent))
  mesh(parent,river,Vector3(5.5,MAP_WATER_LEVEL,center.y),Vector3.ONE,water)
 for y in range(board.y):
  for x in range(board.x):
   var point=Vector2i(x,y)
   var t=game.terrain(point)
   var raised=game.high_ground(point)
   var p=Vector3(x,MapSurface.RIDGE_HEIGHT if raised else 0.0,y)
   if raised:ridge_edges(parent,game,point,ridge_stone)
   if t in ["~","="]:
    var water=quay_water if quay_has_brazier else water_material(water_theme)
    if cinderford_stream:
     water=CinderfordStream.water_paint(self,CinderfordStream.bank_mask(game,point,board,ferry_cut))
    var water_cell=mesh(parent,plane_shape(Vector2.ONE),p+Vector3.UP*MAP_WATER_LEVEL,Vector3.ONE,water);water_cell.name="MapWater"
    if t=="~" and not mill.is_empty():
     UnlockedMill.water_edge(self,parent,game,point,p)
    elif t=="~" and (theme in MapGround.NATURAL or lowwater):
     var bank=RiverBank.build(game,Vector2i(x,y))
     if bank!=null:
      var shore=mesh(parent,bank,p,Vector3.ONE,ground_paint);shore.name="RiverBank"
      if theme=="river":add_river_foam(parent,p,RiverBank.foam_strip(bank,MAP_WATER_LEVEL))
    elif t=="~":
     for direction in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
      if game.terrain(Vector2i(x,y)+direction) not in ["~","=","#"]:
       if field_setting==ReadingDesks.SETTING:
        var along=Vector2i(-direction.y,direction.x)
        var mooring=game.terrain(point+along)=="=" or game.terrain(point-along)=="="
        var edge=p+Vector3(direction.x*.48,0,direction.y*.48)
        ReadingDesks.canal_coping(self,parent,edge,1.0,atan2(-direction.x,-direction.y),mooring)
       else:
        var coping=Fortification.wall_paint(Color("75776f")) if field_setting=="print_room" else material(Color("9d9e8e"))
        block(parent,p+Vector3(direction.x*.48,.015,direction.y*.48),Vector3(.08 if direction.x else 1,.16,.08 if direction.y else 1),coping)
   else:
    var floor=ground(parent,p,Vector2.ONE,0,ground_paint);floor.name="MapGround"
   if barriers.has(Vector2i(x,y)):game.Barriers.build(self,parent,game,barriers[Vector2i(x,y)])
   elif council_gates.has(point):
    var passage=council_gates[point]
    CharterSteps.gate(self,parent,p,.74,passage)
    var near_side=Vector3(sin(passage.yaw),0,cos(passage.yaw))
    CharterSteps.petition_bench(self,parent,p+near_side*.38+Vector3(near_side.z,0,-near_side.x)*.52,.37,passage.opened).name="CouncilGateBench_"+passage.id
   elif point==grille_cell:StarfallTerrain.grille(self,parent,p,t!="#")
   elif point==dispatch_cell:StarfallTerrain.dispatch_gate(self,parent,p,t!="#",1.0).rotation.y=PI*.5
   elif point==washhouse_cell:ReddeepWorks.washhouse_gate(self,parent,p,t!="#")
   elif point==measures_wicket:MeasuresCourt.clerks_wicket(self,parent,p,t!="#")
   elif engineered_gates.has(point):
    var gate=game.Winch.gate(self,parent,p,t=="~")
    var north_south=game.terrain(point+Vector2i.UP) not in ["#","~"] and game.terrain(point+Vector2i.DOWN) not in ["#","~"]
    var side_wall=game.terrain(point+Vector2i.LEFT)=="#" or game.terrain(point+Vector2i.RIGHT)=="#"
    if t=="#" and north_south and side_wall:gate.rotation.y=PI*.5
   elif decks.has(point):
    if not engineering.linked_tiles.has(point):game.Winch.deck(self,parent,p,decks[point])
   elif t=="=" and point==mill.get("stretcher"):UnlockedMill.map_stretcher(self,parent,game,point,p)
   elif t=="=" and field_setting=="print_room":Workrooms.archive_span(self,parent,game,point,p)
   elif t=="=" and theme=="harbor":harbor_pier(parent,p,game,point)
   elif t=="=":bridge(parent,p,theme=="road",[],cinderford_stream)
   elif t=="f":tree(parent,p+Vector3(.22,0,-.22),x+y*17,theme,windscar_snow)
   elif t=="h":boulder(parent,p+Vector3(.22,0,-.2),.32,ridge_stone)
   elif t=="#" and field_setting=="grain_yard":KilnYard.brick_stack(self,parent,game,Vector2i(x,y))
   elif t=="#" and field_setting=="print_room":Workrooms.type_case(self,parent,p,1.02)
   elif t=="#" and quay_has_brazier and board.x>=22 and board.y>=16 and point in [Vector2i(19,3),Vector2i(16,10),Vector2i(18,15)]:
    var shed=house(parent,p,.56,(x+y)%3,true)
    shed.name="BerthStore_%d_%d"%[x,y]
    shed.rotation.y=PI*.5 if x==19 else PI
   elif t=="#" and measures.has(point):
    var office=measures[point]
    MeasuresCourt.office(self,parent,p,.32,office.yaw,office.seals)
   elif t=="#" and point in measures_stores:
    MeasuresCourt.storeroom(self,parent,p,.42,0.0 if x<measures_yard.x else PI*.5)
   elif t=="#" and measures_walls and MeasuresCourt.wall_alignment(game,point,measures_yard)!=Vector2i.ZERO:
    MeasuresCourt.border_wall(self,parent,p,MeasuresCourt.wall_alignment(game,point,measures_yard)==Vector2i.DOWN)
   elif t=="#" and x==procession_wall_x:
    CharterSteps.procession_wall(self,parent,p)
   elif t=="#" and (point==mill.get("store") or point==mill.get("south_shed")):
    continue
   elif t=="#" and StarfallTerrain.in_garden(point,starfall_log) and not building_cells.has(point):
    var joins_x=y==board.y-1 or (x!=board.x-1 and (game.terrain(point+Vector2i.LEFT)=="#" or game.terrain(point+Vector2i.RIGHT)=="#"))
    StarfallTerrain.garden_wall(self,parent,p,joins_x,x==board.x-1 or y==board.y-1)
   elif t=="#" and theme=="mountain":
    if windscar_cliffs:cliff_tiles[point]=true
    else:
     var borders_road=field_setting=="night_beacon" and [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN].any(func(step):return game.terrain(point+step)=="p")
     boulder(parent,p+Vector3(0,.2,0),.62 if borders_road else .8,ridge_stone)
   elif not ash_passage.is_empty() and point in EngineVault.ASH_STAIR_WALL:
    pass # The shared passage replaces these two ordinary wall sections.
   elif t=="#" and sun_engine_map and not building_cells.has(point):
    EngineVault.map_wall(self,parent,game,point,p,engine_stone,engine_coping)
   elif t=="#" and not building_cells.has(Vector2i(x,y)):
    if theme=="abbey" and y==ABBEY_COURT_BACK_ROW:continue
    for row in range(3):
     for col in range(3):
      block(parent,p+Vector3((col-1)*.32+(.04 if row%2 else 0),.17+row*.28,0),Vector3(.3,.26,.7),wall_stone)
   elif t=="o" and point not in objective_poles:
    if field_setting==CharterSteps.SETTING:
     CharterSteps.standard(self,parent,p+Vector3(.30,0,-.30),point==game.objective_position(),1.0)
    else:
     cylinder(parent,p+Vector3(.3,.65,-.3),1.3,.025,Color("a99463"))
     var flag=WindCloth.new();parent.add_child(flag);flag.position=p+Vector3(.3,1.05,-.3)
     flag.configure(Vector2(.45,.32),Color("a54c47"),true,x*.71+y*.37)
   elif t=="+":sanctuary(parent,p)
   if point==starfall_log:StarfallTerrain.mirror_desk(self,parent,p+Vector3(.29,0,.27),.64)
   if point==dispatch_register:StarfallTerrain.dispatch_desk(self,parent,p+Vector3(.18,0,.33),.80)
   if point in steam_tiles:steam_grate(parent,p+Vector3(0,.02,0))
 if windscar_cliffs:PassEscarpment.add_board_cliffs(parent,cliff_tiles,board,atlas,game.Snow.active(game))
 if game.Flood.is_steam(game.info()):
  var control=game.Flood.stop_position(game.info())
  if control.x>=0:
   bleed_valve(parent,Vector3(control.x-.30,MapSurface.height_at(game,control),control.y-.28))
   refresh_bleeder(parent,game)
 # Authored landmarks communicate the chapter instead of a repeated village frame.
 var vents=[]
 for item in game.info().get("landmarks",[]):
  var site=Vector2(item.position[0],item.position[1])
  var position=Vector3(site.x,0,site.y)
  var vented=theme=="village" and item.kind=="house"
  if theme=="road" and item.kind=="tower":Fortification.kingsroad_tower(self,parent,position,site)
  else:landmark(parent,position,item.kind,-1,Vector2.INF,vented)
  if theme=="observatory" and item.kind=="observatory" and site.y<=-1.0:
   StarfallTerrain.map_arcade(self,parent,position)
  if vented:vents.append(ChimneySmoke.vent(position,HOUSE_SCALE,site))
 if theme=="river":
  var links=RiverChain.build(self,parent,Vector3(4.32,0,4.52),Vector3(6.68,0,4.52),.44,.25,.105)
  if game.result()=="victory":links.hide()
 if lowwater:
  LowwaterCamp.map_fixtures(self,parent,game,MAP_WATER_LEVEL)
 elif not mill.is_empty():
  UnlockedMill.map(self,parent,game,mill,MAP_WATER_LEVEL)
 elif theme=="village":
  village_mill(parent,MILL_MAP_SITE,.69)
  CinderfordMarket.build(self,parent,Vector3(1.5,0,2.5),.58)
 if theme=="abbey":
  abbey_court_wall(parent,game)
  if field_setting==ReadingDesks.SETTING:ReadingDesks.water_outlets(self,parent,game,MAP_WATER_LEVEL)
  AbbeyMosaic.build(self,parent,AbbeyMosaic.MAP_SITE,1.0)
  AbbeyVigil.build(self,parent,AbbeyVigil.MAP_SITE,AbbeyVigil.MAP_SCALE,AbbeyVigil.lamp_count(game))
  abbey_grove(parent,Vector3(center.x-.5,-.15,-2.25),1.0,.84)
  var infirmary=AbbeyInfirmary.site(game.info())
  if not infirmary.is_empty():
   var refuge=game.Civilians.point(infirmary.escort.refuge.position)
   AbbeyInfirmary.build(self,parent,Vector3(refuge.x,0,refuge.y+1.08))
 if theme=="harbor":
  HarborNet.build(self,parent,HarborNet.MAP_SITE,HarborNet.MAP_SCALE)
  var mole=HarborCoast.mole_signal(game.info())
  if not mole.is_empty():
   var tile=game.Winch.point(mole.position)
   HarborCoast.build_mole_signal(self,parent,Vector3(tile.x+.38,MapSurface.height_at(game,tile),tile.y+.42),.85,game.site_scene_seen(mole))
  var signals=NightSignal.stations(game.info()) if harbor_mist else []
  if signals.is_empty():HarborSignal.build(self,parent,quay_signal,HarborSignal.MAP_SCALE,quay_has_brazier)
  for signal_site in signals:
   var cell=Vector2i(signal_site.position[0],signal_site.position[1])
   var at=Vector3(cell.x+.35,MapSurface.height_at(game,cell),cell.y+.17)
   HarborSignal.build(self,parent,at,HarborSignal.MAP_SCALE,false,NightSignal.lit(game,signal_site))
  if quay_has_brazier and board.x>=22 and board.y>=16:
   for x in [4,6,9,11,16,19,21]:
    house(parent,Vector3(x,-.08,-1.65-(x%3)*.37),.96+(x%4)*.09,x%3,true)
   var moorings=[Vector2i(13,1),Vector2i(13,11)]
   if not far_berth.is_empty():
    var post=game.Winch.point(far_berth[0].position)
    HarborNet.build(self,parent,Vector3(post.x+.4,MapSurface.height_at(game,post),post.y+.32),.48)
    moorings.append(post+Vector2i(2,-2))
   for mooring in moorings:
    if [-1,0,1,2].all(func(offset):return game.terrain(mooring+Vector2i(offset,0))=="~"):
     var boat=Node3D.new();boat.name="MooredBoat_%d_%d"%[mooring.x,mooring.y];parent.add_child(boat)
     boat.position=Vector3(mooring.x+.5,MAP_WATER_LEVEL+.08,mooring.y-.2)
     boat.rotation.y=PI*.5;boat.scale=Vector3.ONE*.83
     landmark(boat,Vector3.ZERO,"boat",-1,Vector2(mooring))
 if theme=="road" and field_setting=="bent_mile":BentMileRoad.map(self,parent,game)
 elif theme=="road":
  KingsroadHoist.build(self,parent,KingsroadHoist.MAP_SITE,KingsroadHoist.MAP_SCALE,-.16)
  KingsroadHoist.build_landing(self,parent,KingsroadHoist.MAP_LANDING,KingsroadHoist.MAP_LANDING_SCALE)
  KingsroadHoist.build_map_register(self,parent,game)
 if theme=="aqueduct" and field_setting=="standard":
  AqueductWheel.new().build(self,parent,AqueductWheel.MAP_SITE,AqueductWheel.MAP_SCALE,-.28)
  var ledger=AqueductReservoir.overflow_ledger(game.info())
  if not ledger.is_empty():
   var tile=game.Winch.point(ledger.position)+Vector2i(0,-2)
   AqueductReservoir.overflow_house(self,parent,Vector3(tile.x,MapSurface.height_at(game,tile),tile.y),.84)
 if field_setting==CharterSteps.SETTING:CharterSteps.map_hall(self,parent,game)
 if theme=="castle" and field_setting not in [MeasuresCourt.SETTING,CharterSteps.SETTING]:Fortification.build_map_gate(self,parent)
 if theme=="castle":CrownApproach.map_garden(self,parent,game)
 if theme=="furnace" and field_setting=="standard":
  ReddeepCart.build(self,parent,ReddeepCart.MAP_SITE,ReddeepCart.MAP_SCALE)
  reddeep_works.fringe(self,parent,board)
  if game.info().get("place","")=="Reddeep":
   ReddeepWorks.spoil_heaps(self,parent,board)
   var loading_post=ReddeepWorks.loading_post_location(game)
   if loading_post!=Vector2.INF:
    ReddeepWorks.loading_post(self,parent,Vector3(loading_post.x,0,loading_post.y),1.0,0.0)
   var site=ReddeepWorks.QUENCH_SITE
   var bank=Vector2i(site.round())
   if game.terrain(bank)=="p":
    ReddeepWorks.quench_trough(self,parent,Vector3(site.x,MapSurface.height_at(game,bank),site.y),ReddeepWorks.QUENCH_MAP_SCALE,0.0)
 if theme=="forest":
  TrailLanterns.roadside(parent)
  GreywoodShelter.map_lamp(self,parent,game)
 if theme in ["village","river","forest","road","castle"] and field_setting!=CharterSteps.SETTING:
  var base=-.15 if theme in ["forest","village"] else 0.0
  var far_spread=(board.x+9)/23.0
  var near_spread=(board.x+7)/21.0
  for i in range(22):
   var point=Vector3(-4+((i*7)%23)*far_spread,base,-3-(i%3)*1.3)
   if lowwater and not LowwaterCamp.clear_of_reach(game,point):continue
   if not RiverBank.clear_of_outlets(woodland_outlets,point):continue
   tree(parent,CinderfordStream.tree_position(game,point) if theme=="village" and not lowwater and mill.is_empty() else point,i*23,theme)
  for i in range(12):
   var point=Vector3(-3+((i*13)%21)*near_spread,base,board.y+2+i%3)
   if lowwater and not LowwaterCamp.clear_of_reach(game,point):continue
   if not RiverBank.clear_of_outlets(woodland_outlets,point):continue
   tree(parent,CinderfordStream.tree_position(game,point) if theme=="village" and not lowwater and mill.is_empty() else point,i*11,theme)
 elif theme=="mountain":
  var beacon_ridge=field_setting=="night_beacon"
  var approach=PassEscarpment.has_approaches(game.info())
  var basalt=NightSignal.basalt_paint() if beacon_ridge else null
  var slope=PassEscarpment.build(parent,Vector3((board.x-1)*.5,-.15,-2.1),Vector3(.72,.66,.77),beacon_ridge)
  if beacon_ridge:slope.material_override=basalt
  elif approach:slope.material_override=PassEscarpment.slate_finish(atlas,game.Snow.active(game))
  pass_beacons(parent,slope,false,approach and game.Snow.active(game))
  PassEscarpment.add_talus(parent,Vector3(center.x-.5,-.15,board.y+.10),slope.material_override)
  if approach:
   PassEscarpment.add_approaches(parent,board,game.objective_position().y,ground_paint)
   WindscarCanvas.map(self,parent,game)
  var ridge_offset=slope.position.x-6.5
  var beacon_centers=PASS_BEACON_SITES.values().map(func(sites):
   var point=slope.transform*Vector3(sites.field.x,0,sites.field.y)
   return Vector2(point.x,point.z))
  for i in range(16):
   var point=Vector3(ridge_offset-3+(i*5)%22,.2,-3-i%3)
   if beacon_centers.any(func(site):return site.distance_to(Vector2(point.x,point.z))<3.0):continue
   if not beacon_ridge:
    boulder(parent,point,2.5)
    continue
   var radius=1.08+float((i*7)%6)*.25
   point.z-=.20+float(i%3)*.30
   point.y=PassEscarpment.height_at(slope,point)-radius*.17
   var crag=boulder(parent,point,radius,basalt)
   crag.name="BeaconCrag_%d"%i
   crag.rotation.y=sin(i*2.1)*.72;crag.scale.y*=.85
  for i in range(7):
   var position=Vector3(ridge_offset-3+(i*9)%22,0,-6-i%3)
   position.y=PassEscarpment.height_at(slope,position)
   tree(parent,position,i*31,theme,windscar_snow)
 elif theme=="aqueduct" and field_setting=="standard":
  AqueductReservoir.build(self,parent,board,extent,game)
 elif theme=="harbor":
  if not far_berth.is_empty():
   var south=plane_shape(Vector2(board.x+76,60))
   var east=plane_shape(Vector2(38,14))
   mesh(parent,south,Vector3((board.x-1)*.5,-.12,38.5),Vector3.ONE,quay_water).name="OpenHarborSouth"
   mesh(parent,east,Vector3(board.x+18.5,-.12,1.5),Vector3.ONE,quay_water).name="OpenHarborEast"
  else:
   var water=quay_water if quay_has_brazier else water_material(water_theme)
   var open_coast=field_setting=="standard" and HarborCoast.build(self,parent,game,extent,MAP_WATER_LEVEL,water,ground_paint)
   if not open_coast:
    mesh(parent,plane_shape(Vector2(55,35)),Vector3(7,-.12,26),Vector3.ONE,water)
  HarborBreakwater.build(self,parent,breakwater_site,HarborBreakwater.MAP_SCALE,PI)
 elif theme=="engine":
  EngineVault.build(self,parent,Vector3(center.x-.5,-.15,-.88),EngineVault.MAP_SCALE)
  if not ash_passage.is_empty():
   var site=EngineVault.ASH_STAIR_SITE
   EngineVault.ash_stair(self,parent,Vector3(site.x,0,site.y),1.0,0.0,ash_passage.open)
  if sun_engine_map:
   EngineVault.bakehouse_stair(self,parent)
   var boiler_wheel=EngineVault.boiler_wheel(game.info())
   if boiler_wheel.is_finite():
    EngineVault.boiler_yard(self,parent,Vector3(board.x+5.8,-.10,boiler_wheel.y),Vector3(.68,.56,.68))

 CharterLandscape.build(self,parent,game)
 for site in default_signal_sites(game):
  var point=Vector2i(site.position[0],site.position[1])
  NightSignal.map_post(self,parent,game,point,NightSignal.lit(game,site),site)
 if game.info().has("dispatch"):preload("res://scripts/dispatch_station.gd").build(self,parent,game)
 ground_cover.add_map(parent,game,building_cells)
 Snowdrifts.build_map(parent,game)
 if batching_enabled:batcher.combine(parent)
 cylinders.clear()
 var weather="snow" if game.Snow.active(game) else "forest" if game.Rain.active(game) else theme
 var atmosphere=map_drift(parent,game,weather)
 if theme=="harbor":add_harbor_gulls(atmosphere,breakwater_site,HarborBreakwater.MAP_SCALE,PI)
 add_chimney_smoke(parent,vents,ChimneySmoke.WIND,atmosphere)

func map_drift(parent: Node3D,game,weather: String) -> AmbientDrift:
 var board: Vector2i=game.board_size()
 var atmosphere=AmbientDrift.new();parent.add_child(atmosphere)
 atmosphere.position=Vector3((board.x-1)*.5,0,(board.y-1)*.5)
 var wind=AmbientDrift.PASS_SNOW_WIND if weather=="snow" and PassEscarpment.has_approaches(game.info()) else Vector2.ZERO
 atmosphere.configure(weather,Vector3(board.x+6,3,board.y+6),false,game.chapter,game.Rain.shrouds_sight(game),wind)
 return atmosphere

func add_harbor_gulls(atmosphere: AmbientDrift,site: Vector3,size: float,heading: float):
 var flock=HarborGulls.new()
 atmosphere.add_child(flock)
 flock.position=site-atmosphere.position;flock.rotation.y=heading;flock.scale=Vector3.ONE*size
 flock.configure()

func add_chimney_smoke(parent: Node3D,vents: Array,wind: Vector2,atmosphere: AmbientDrift):
 if vents.is_empty():return
 var smoke=ChimneySmoke.new();parent.add_child(smoke)
 smoke.configure(vents,wind,atmosphere)

func landmark(parent,p,kind,roof_variant=-1,map_site=Vector2.INF,vented=false):
 var stone=Color("969b91")
 if kind in ["house","warehouse"]:
  var warehouse=kind=="warehouse"
  house(parent,p,1.4 if warehouse else HOUSE_SCALE,roof_variant,warehouse,vented)
 elif kind=="fountain":
  Fountain.build(parent,p,water_material())
 elif kind=="tower":
  var tower=mesh(parent,Fortification.tower(),p,Vector3.ONE,Fortification.material());tower.name="FortifiedTower"
 elif kind=="tollhouse":
  ReedTollhouse.build(self,parent,p,.82)
 elif kind=="belfry":
  abbey_belfry(parent,p+Vector3(0,-.13,-1.31),1.0)
 elif kind=="spire":
  cylinder(parent,p+Vector3(0,1,0),2,.55,stone)
  cylinder(parent,p+Vector3(0,.15,0),.3,.7,stone.darkened(.15))
  cylinder(parent,p+Vector3(0,2,0),.25,.65,stone.lightened(.08))
  cylinder(parent,p+Vector3(0,2.8,0),1.5,.65,Color("586b75"),0)
 elif kind=="arch":
  for x in [-.7,.7]:
   var pillar=block(parent,p+Vector3(x,.55,0),Vector3(.4,1.1,.6),stone);pillar.material_override=detail_material(3)
   block(parent,p+Vector3(x,.08,0),Vector3(.5,.16,.7),stone.darkened(.1))
  arch_span(parent,p+Vector3(0,1.1,0))
 elif kind=="boat":
  mesh(parent,HarborBoat.hull(),p,Vector3.ONE,BarrelVisuals.material(false)).name="HarborHull"
  cylinder(parent,p+Vector3(0,1.18,0),2.16,.045,Color("685644"),.026).name="BoatMast"
  var yard=cylinder(parent,p+Vector3(.62,2.2,0),1.44,.023,Color("685644"),.014)
  yard.name="BoatYardarm";yard.rotation.z=-PI/2.0
  var sail=WindCloth.new();parent.add_child(sail);sail.position=p+Vector3(0,1.5,0)
  var site=Vector2(p.x,p.z) if map_site==Vector2.INF else map_site
  sail.set_meta("boat_site",site)
  sail.configure(Vector2(1.3,1.4),Color("dcd4b9"),false,site.x*.71+site.y*.37)
  harbor_rigging(parent,p)
 elif kind=="survey_stake":survey_stake(parent,p)
 elif kind=="camp":
  GreywoodShelter.build(self,parent,p,.72)
 elif kind=="crane":
  HarborCargoCrane.build(self,parent,p,.70,PI*.5,map_site!=Vector2.INF)
 elif kind=="freight_barrels":
  var freight=Node3D.new();freight.name="BondedFreightBarrels";parent.add_child(freight);freight.position=p
  for offset in [Vector3(-.18,0,-.17),Vector3(.18,0,-.17),Vector3(0,0,.19)]:
   barrel(freight,offset)
   var cut=block(freight,offset+Vector3(0,.396,0),Vector3(.18,.006,.018),Color("e2c496"))
   cut.rotation.y=.61;cut.name="CooperMark"
 elif kind=="engine":
  sun_engine(parent,p+Vector3.DOWN*.06,.46)
 elif kind=="observatory":
  observatory(parent,p)
  StarfallChart.build(self,parent,p+Vector3(-1.94,-.15,.27),.66)
 elif kind=="furnace":furnace(parent,p,1.0,map_site)
 elif kind=="ruin":
  var ruin=mesh(parent,RuinedColumns.mesh(),p,Vector3.ONE,Fortification.material())
  ruin.name="RuinMasonry"
  ruin.set_meta("static_batch",true)

func survey_stake(parent: Node3D,point: Vector3,proportion=1.0) -> Node3D:
 var post=Node3D.new()
 post.name="CopperSurveyStake";post.position=point;post.scale=Vector3.ONE*proportion
 parent.add_child(post,true)
 var stone=Color("77726b")
 var copper=Color("b87549")
 var groove=Color("50362b")
 cylinder(post,Vector3(0,.042,0),.084,.147,stone,.121).name="StoneCollar"
 cylinder(post,Vector3(0,.333,0),.58,.087,Color("544434"),.078).name="OakPost"
 cylinder(post,Vector3(0,.528,0),.038,.09,Color("634c37")).name="IronBand"
 cylinder(post,Vector3(0,.639,0),.113,.099,copper,.117).name="CopperCap"
 cylinder(post,Vector3(0,.700,0),.022,.123,Color("d89557")).name="CapLip"
 cylinder(post,Vector3(0,.714,0),.012,.106,copper.lightened(.14)).name="CapFace"
 for x in [-.049,0.0,.049]:
  block(post,Vector3(x,.722,0),Vector3(.012,.006,.117 if x==0.0 else .078),groove).name="SurveyCut"
 return post

func harbor_rigging(parent: Node3D,point: Vector3):
 for line in HarborBoat.RIGGING:
  var direction: Vector3=line[0]-line[1]
  var cleat: Vector3=point+line[1]
  block(parent,cleat-Vector3.UP*.04,Vector3(.13,.12,.095),Color("8d7955")).name="BoatCleat"
  var stay=cylinder(parent,cleat+direction*.5,1.0,.014,Color("51483c"))
  stay.name="BoatStay"
  stay.quaternion=Quaternion(Vector3.UP,direction.normalized())
  stay.scale.y=direction.length()

func observatory(parent: Node3D,point: Vector3,in_arena=false):
 var dais=Node3D.new();dais.name="ObservatoryDais";dais.position=point
 if not in_arena:dais.scale=Vector3(.58,.25,.58)
 parent.add_child(dais)
 cylinder(dais,Vector3(0,-.47,0),1.26,2.18,Color("777771"),2.09).name="MeridianFooting"
 cylinder(dais,Vector3(0,.28,0),.34,1.91,Color("817f76"),1.65).name="MeridianPlinth"
 cylinder(dais,Vector3(0,.48,0),.18,1.68,Color("a19683"),1.59).name="MeridianTable"
 cylinder(dais,Vector3(0,.567,0),.045,1.38,Color("ae925d"),1.35).name="MeridianRim"
 cylinder(dais,Vector3(0,.584,0),.028,1.22,Color("535d63"),1.19).name="MeridianDial"
 for index in 12:
  var angle=index*TAU/12
  var cardinal=index%3==0
  var length=.29 if cardinal else .11
  var radius=1.14-length*.5
  var marker=block(dais,Vector3(sin(angle)*radius,.602,cos(angle)*radius),
   Vector3(.074 if cardinal else .038,.018,length),Color("c6af7e") if cardinal else Color("a99060"))
  marker.name="MeridianTick";marker.rotation.y=angle
 block(dais,Vector3(0,.607,0),Vector3(.086,.024,1.52),Color("c6af7e")).name="MeridianAxis"
 block(dais,Vector3(0,.602,0),Vector3(.95,.016,.065),Color("c6af7e")).name="MeridianAxis"
 var orbit=preload("res://scripts/clockwork_orbit.gd").new()
 parent.add_child(orbit)
 orbit.position=point+Vector3.UP*(2.6 if in_arena else 1.5)
 orbit.configure("observatory",1.54 if in_arena else 1.1,.55)

func furnace(parent: Node3D,p: Vector3,scale_value=1.0,map_site=Vector2.INF):
 var hearth=Node3D.new();hearth.name="FurnaceHearth";hearth.position=p
 hearth.scale=Vector3.ONE*scale_value;parent.add_child(hearth,true)
 var masonry=detail_material(3)
 var iron=material(Color("464148"))
 var brass=material(Color("a58761"))
 block(hearth,Vector3(0,-.025,0),Vector3(1.26,.29,1.02),masonry).name="HearthFoundation"
 block(hearth,Vector3(0,.53,-.39),Vector3(1.12,.87,.14),iron).name="FireboxBack"
 for x in [-.445,.445]:
  block(hearth,Vector3(x,.55,-.05),Vector3(.31,.88,.94),masonry).name="HearthJamb"
 arch_span(hearth,Vector3(0,.48,.36),.29,.17,.19)
 block(hearth,Vector3(0,1.02,-.025),Vector3(1.17,.25,.91),masonry).name="HearthHood"
 block(hearth,Vector3(0,1.22,-.075),Vector3(.84,.22,.68),iron).name="FlueShoulder"
 block(hearth,Vector3(0,1.31,-.08),Vector3(.63,.08,.59),brass).name="FlueCollar"
 for side in [-1,1]:
  block(hearth,Vector3(side*.245,1.76,-.08),Vector3(.09,.92,.52),iron).name="ChimneySide"
  block(hearth,Vector3(0,1.76,-.08+side*.215),Vector3(.40,.92,.09),iron).name="ChimneySide"
  block(hearth,Vector3(side*.245,2.23,-.08),Vector3(.13,.09,.56),brass).name="ChimneyLip"
  block(hearth,Vector3(0,2.23,-.08+side*.215),Vector3(.36,.09,.13),brass).name="ChimneyLip"
 for slot in range(-2,3):
  block(hearth,Vector3(slot*.105,.255,.428),Vector3(.028,.28,.045),iron).name="FurnaceGrate"
 block(hearth,Vector3(0,.34,.432),Vector3(.60,.044,.052),iron).name="GrateCrossbar"
 if not materials.has("furnace_coals"):
  var coals=StandardMaterial3D.new()
  coals.albedo_color=Color("a84f25");coals.emission_enabled=true;coals.emission=Color("ed7735")
  materials["furnace_coals"]=coals
 for i in range(7):
  var coal=block(hearth,Vector3((i%3-1)*.14,.15+i%2*.028,.24-floori(i/3.0)*.20),Vector3(.149,.10,.165),materials["furnace_coals"])
  coal.name="HearthCoal";coal.rotation=Vector3(.17*(i%3-1),i*.9,.14*(i%2))
 var fire=HearthFire.new();hearth.add_child(fire)
 fire.configure(Vector2(p.x,p.z) if map_site==Vector2.INF else map_site)

func combat_context(game,a,b,screen_direction=1.0,show_unopened_crossing=false) -> Dictionary:
 var midpoint=Vector2(a.x+b.x,a.y+b.y)*.5
 var axis=Vector2(b.x-a.x,b.y-a.y).normalized()
 if axis.is_zero_approx():axis=Vector2.RIGHT
 axis*=screen_direction
 var depth=Vector2(-axis.y,axis.x)
 var theme=game.info().get("environment","village")
 var point=game.pos(b)
 var tile=game.terrain(point)
 var tabletop=game.info().get("presentation","")=="valley_table"
 if tabletop:
  var crossing=CharterLandscape.lock_crossing_context(game,game.pos(a),point,axis,show_unopened_crossing)
  if not crossing.is_empty():
   return {"chapter":game.chapter,"environment":"river","terrain":"=" if crossing.open else tile,"field_setting":"canal",
    "lighting":CharterLandscape.PALE_WEIR_LIGHT,"pale_lock_crossing":crossing}
 var earlier_site={}
 var nearby={}
 var terrace_bell={}
 var wagon_delivery=false
 if tabletop:
  var profile=Valley.arena_at(game.content.chapters,game.chapter,point,tile,game.board_size())
  theme=profile.environment
  earlier_site=profile.chapter
  var delivery=Valley.Orders.nearby_delivery(game,point,midpoint)
  if not delivery.is_empty() and (earlier_site.is_empty() or earlier_site==delivery):
   theme=delivery.environment;earlier_site=delivery;wagon_delivery=true
  elif earlier_site.is_empty() and tile not in ["=","~"]:
   nearby=Valley.nearby_arena(game.content.chapters,game.chapter,midpoint,game.board_size())
   if not nearby.is_empty():
    earlier_site=nearby.chapter;theme=earlier_site.environment
  var bell=CharterSteps.bell_site(game.info())
  if not bell.is_empty():
   var offset=Vector2(bell.position[0],bell.position[1])-midpoint
   if offset.length_squared()<=3.35*3.35:
    var side=-1.0 if offset.dot(axis)<0.0 else 1.0
    terrace_bell={"x":side*3.4,"side":side,"cleared":game.site_scene_token(bell) in game.story_seen}
    theme="castle"
 var road_bridge=tabletop and tile=="=" and earlier_site.get("environment","")=="road"
 var field_setting=(earlier_site if tabletop else game.info()).get("field_setting","standard")
 if not terrace_bell.is_empty():field_setting=CharterSteps.SETTING
 var water_radius=3.5 if theme=="harbor" and field_setting=="lantern_quay" else 2.0
 var near_water=theme in ["road","harbor"] and nearby_channel(game,midpoint,water_radius)
 var harbor_quayside=theme=="harbor" and tile!="=" and near_water
 var lowwater=theme=="village" and field_setting=="lowwater_camp"
 var village_streamside=theme=="village" and not lowwater and field_setting!=UnlockedMill.SETTING and CinderfordStream.borders_exchange(game,a,b)
 var backdrop_edge=-9.25 if village_streamside else -7.0
 var candidates=[]
 var tollhouse_x=INF
 if theme=="river" and earlier_site.get("landmarks",[]).any(func(item):return item.kind=="tollhouse"):
  tollhouse_x=-6.3
 for item in game.info().get("landmarks",[]):
  if item.kind=="survey_stake":continue
  if theme=="harbor" and item.kind=="boat" and tile!="=" and not harbor_quayside:continue
  var site=Vector2(item.position[0],item.position[1])
  var delta=site-midpoint
  if delta.length()>8:continue
  if item.kind=="tollhouse":
   tollhouse_x=clampf(delta.dot(axis)*2.2-6.3,-10,-4)
   continue
  candidates.append({"kind":item.kind,"map_site":site,"roof_variant":Architecture.variant_at(Vector3(site.x,0,site.y)),"distance":delta.length(),"x":clampf(delta.dot(axis)*2.2,-11,11),"z":backdrop_edge-clampf(absf(delta.dot(depth))*1.8,0,10)})
 candidates.sort_custom(func(left,right):return left.distance<right.distance)
 var context={"chapter":game.chapter,"environment":theme,"terrain":tile,
  "field_setting":field_setting,
  "landmarks":candidates.slice(0,2),"road_canal":theme=="road" and (near_water or road_bridge),"harbor_quay":harbor_quayside}
 if theme=="harbor" and field_setting=="standard":context.harbor_estuary=true
 if theme=="harbor" and not tabletop:
  context.harbor_water_axis=axis
  context.harbor_water_center=midpoint
  if tile=="=":context.split_pier=harbor_channel_between(game,game.pos(a),point)
  var windbreak=WindbreakFixture.arena_context(game,midpoint,axis)
  if not windbreak.is_empty():context.windbreak=windbreak
 if theme=="mountain" and PassEscarpment.has_approaches(earlier_site if tabletop else game.info()):context.windscar_saddle=true
 if theme=="mountain" and not tabletop and PassEscarpment.at_ravine(game.info(),midpoint):
  context.ravine_neighborhood=MapGround.arena_neighborhood(game,midpoint,axis)
 if context.get("windscar_saddle",false) and not tabletop:
  var canvas=WindscarCanvas.arena_context(game,midpoint,axis)
  if not canvas.is_empty():context.windscar_canvas=canvas
 if theme=="engine":
  context.engine_feed=game.Anchors.feed_ratio(game)
  context.engine_boilers=not tabletop and EngineVault.near_boilers(game.info(),midpoint)
  if not tabletop:context.ash_passage=EngineVault.ash_passage_context(game,midpoint,axis)
 if field_setting==Storybook.SETTING:
  var attacker_position=game.pos(a)
  var attacker_tile=game.terrain(attacker_position)
  context.folio_door=Storybook.nearby_door(game,midpoint,axis)
  context.folio_names=Storybook.nearby_names(game,midpoint,axis)
  context.folio_shelter=Storybook.nearby_refill_shelter(game,midpoint,axis)
  context.ink_bridge=tile=="=" or attacker_tile=="="
  if context.ink_bridge:context.ink_crossing=Storybook.arena_crossing(game,point,attacker_position)
  elif Storybook.has_clasp(game.info()):
   var offset=Vector2(game.objective_position())-midpoint
   if offset.length_squared()<=20.25:
    context.folio_clasp_x=clampf(offset.dot(axis)*2.2,-6.2,6.2)
  if tile=="o" or attacker_tile=="o":
   context.folio_gate_side=screen_direction if tile=="o" else -screen_direction
 if theme=="forest" and not tabletop:
  var lamp=GreywoodShelter.lamp_site(game.info())
  if not lamp.is_empty():
   var across=game.terrain(game.pos(a))=="="
   context.greywood_creek=tile=="=" or across
   if context.greywood_creek:
    context.greywood_crossing={"attacker":across,"defender":tile=="=","flow":-1.0 if depth.y<0 else 1.0,
     "feet":Vector2(-1.6,1.6)*screen_direction}
   var offset=Vector2(lamp.position[0],lamp.position[1])-midpoint
   if offset.length_squared()<19.0:
    var x=-4.1 if offset.dot(axis)<0.0 else 4.1
    context.greywood_lamp={"x":x,"lowered":game.site_scene_token(lamp) in game.story_seen}
 if wagon_delivery:context.wagon_delivery=true
 if not tabletop and game.Rain.active(game):context.scheduled_rain=true
 if not tabletop and game.Rain.shrouds_sight(game):context.downpour=true
 if not tabletop and (game.Crosswinds.exposed(game,game.pos(a)) or game.Crosswinds.exposed(game,point)):
  context.crosswind=Vector2(CROSSWIND_DIRECTION.dot(axis),CROSSWIND_DIRECTION.dot(depth))
 if not tabletop and game.Snow.active(game):
  context.scheduled_snow=true
  context.snowdrifts=Snowdrifts.arena_patches(game,midpoint,axis)
  if context.get("windscar_saddle",false):
   var wind=AmbientDrift.PASS_SNOW_WIND
   context.snow_direction=Vector2(wind.dot(axis),wind.dot(depth))
 var source=earlier_site if tabletop else game.info()
 var authored=source.get("lighting",{})
 context.lighting=authored if authored is Dictionary else {}
 if theme=="furnace" and field_setting=="standard" and source.get("place","")=="Reddeep" and not tabletop:
  context.reddeep_valley=not context.get("scheduled_rain",false)
  context.reddeep_washhouse=ReddeepWorks.near_washhouse(source,midpoint)
  var bank=Vector2i(ReddeepWorks.QUENCH_SITE.round())
  context.reddeep_quench_trough=tile!="=" and game.terrain(bank)=="p" and midpoint.distance_to(ReddeepWorks.QUENCH_SITE)<=4.0
  if tile!="=":context.reddeep_loading_post=ReddeepWorks.loading_post_context(game,midpoint,axis)
 if context.field_setting=="lantern_quay" and not tabletop:
  context.near_quay_beacon=midpoint.distance_to(Vector2(game.objective_position()))<=3.6
 if theme=="harbor" and not tabletop and has_harbor_mist(game):
  context.harbor_mist=true
  context.harbor_signal=NightSignal.combat_station(game,game.info(),midpoint,axis,false)
 if theme=="harbor" and not tabletop:
  var mole=HarborCoast.mole_signal(game.info())
  if not mole.is_empty():
   var offset=Vector2(game.Winch.point(mole.position))-midpoint
   if offset.length_squared()<=28.0:context.mole_signal={"x":clampf(offset.dot(axis)*1.6+1.4,-5.7,5.7),"raised":game.site_scene_seen(mole)}
 if lowwater:
  var landing=Vector2(game.objective_position())-midpoint
  if tabletop or landing.length()<4.0:context.lowwater_landing_x=0.0 if tabletop else clampf(landing.dot(axis),-2,2)
  if not tabletop:
   var pump=LowwaterCamp.pump_shore(game)
   if not pump.is_empty():
    var offset=Vector2(pump.bank)-midpoint
    if offset.length_squared()<20.25:context.lowwater_pump_x=clampf(offset.dot(axis),-2.8,2.8)
 if context.field_setting=="grain_yard" and not tabletop:
  context.kiln_loading_yard=game.info().get("ridges",[]).any(func(tile):
   return midpoint.distance_squared_to(Vector2(tile[0],tile[1]))<=9.0)
  # Only a stationary bow exchange keeps both combatants on their map footing.
  if context.kiln_loading_yard and a.get("weapon","")=="bow" and b.get("weapon","")=="bow":
   context.kiln_bank=-screen_direction*game.elevation_advantage(a,b)
  var nearest_desk=4.0
  for station in KilnYard.delivery_points(game):
   var offset=Vector2(station)-midpoint
   if offset.length()<nearest_desk:
    context.delivery_desk_x=clampf(offset.dot(axis)*1.6,-2.75,2.75)
    nearest_desk=offset.length()
 if field_setting==MeasuresCourt.SETTING:
  context.near_counterseals=tabletop or MeasuresCourt.nearer_seal_office(game.info(),midpoint)
  var record_site=MeasuresCourt.record_site(game.info())
  context.measures_south_court=not tabletop and record_site.x>=0 and (midpoint.distance_to(Vector2(record_site))<=3.7 or (midpoint.y>=11 and midpoint.x>=10))
  var delivery_site=MeasuresCourt.delivery_site(game.info())
  context.measures_delivery_yard=not tabletop and delivery_site.x>=0 and midpoint.x>delivery_site.x-4 and midpoint.distance_to(Vector2(delivery_site))<=7.0
  var wicket=MeasuresCourt.wicket_tile(game.info())
  var offset=Vector2(wicket)-midpoint
  if not tabletop and wicket.x>=0 and offset.length_squared()<=12.25:
   context.measures_wicket={"x":clampf(offset.dot(axis)*1.65,-4.5,4.5),"open":game.terrain(wicket)!="#"}
  var stair=MeasuresCourt.stair_site(game.info())
  var retreat=Vector2(stair)-midpoint
  if not tabletop and stair.x>=0 and retreat.length_squared()<=6.25:
   context.measures_stair_x=clampf(retreat.dot(axis)*1.65,-4.5,4.5)
 if field_setting=="canal" and not tabletop:
  var settlement=CharterLandscape.settling_gate(game.info())
  context.pale_weir=settlement.x>=0
  if context.pale_weir:context.lighting=CharterLandscape.PALE_WEIR_LIGHT.merged(context.lighting,true)
  context.pale_settling_basin=settlement.x>=0 and midpoint.distance_to(Vector2(settlement))<=4.6
  var gauge=CharterLandscape.gauge_shelter(game.info())
  if gauge.x>=0 and midpoint.distance_to(Vector2(gauge))<=4.1:
   var side=(Vector2(gauge)-midpoint).dot(axis)
   context.pale_gauge_x=clampf(side*.75,-1.3,1.3)+(2.9 if side>=0 else -2.9)
  if CharterLandscape.feeder_beam_open(game) and (game.pos(a)==CharterLandscape.FEEDER_BEAM or game.pos(b)==CharterLandscape.FEEDER_BEAM):
   context.pale_feeder_beam=true
  var brake=CharterLandscape.brake_site(game)
  if brake.x>=0 and midpoint.distance_to(Vector2(brake))<=5.1:
   var side=(Vector2(brake)-midpoint).dot(axis)
   context.pale_spillway_x=clampf(side*1.5,-2.5,2.5)+(-3.7 if side<0 else 3.7)
   context.pale_spillway_braked=CharterLandscape.brake_set(game)
  var lockhouse=CharterLandscape.lockhouse_shelter(game.info())
  if lockhouse.x>=0 and midpoint.distance_to(Vector2(lockhouse))<=3.2:
   var side=(Vector2(lockhouse)-midpoint).dot(axis)
   context.needle_lockhouse_x=clampf(side*.65,-.7,.7)+(-2.15 if side<0 else 2.15)
 if field_setting=="print_room" and not tabletop:
  context.archive_roll=Workrooms.archive_context(game,midpoint,axis)
  context.archive_plate_vault=Workrooms.plate_context(game,midpoint,axis)
  context.archive_counterproof=Workrooms.stack_context(game,midpoint,axis)
  if not context.archive_counterproof.is_empty():context.lighting=Workrooms.EAST_STACKS_LIGHT.merged(context.lighting,true)
  if context.archive_plate_vault.is_empty() and context.archive_counterproof.is_empty():
   context.archive_crossing=Workrooms.crossing_context(game,game.pos(a),point,axis)
  if game.Fog.active(game):context.archive_signal=NightSignal.combat_station(game,game.info(),midpoint,axis,false)
 if field_setting=="night_beacon":
  context.night_signal=NightSignal.combat_station(game,earlier_site if tabletop else game.info(),midpoint,axis,tabletop)
  if not tabletop:
   context.beacon_neighborhood=MapGround.arena_neighborhood(game,midpoint,axis)
   context.wickkeeper_shelter=NightSignal.combat_wickkeeper_shelter(game.info(),midpoint,axis)
 var signals=default_signal_sites(game)
 if not signals.is_empty():
  context.field_signal=NightSignal.combat_station(game,{"site_scenes":signals},midpoint,axis,false)
 if field_setting==ReadingDesks.SETTING and not tabletop:
  context.reading_desk=ReadingDesks.nearby(game,midpoint,axis)
  var ferry_shelter=ReadingDesks.ferry_shelter(game.info())
  context.scribe_ferry_annex=ferry_shelter.x>=0 and midpoint.distance_to(Vector2(ferry_shelter))<=4.1
  var compositor=ReadingDesks.compositor_site(game.info())
  if compositor.x>=0 and midpoint.distance_to(Vector2(compositor))<=5.2:
   var side=(Vector2(compositor)-midpoint).dot(axis)
   context.scribe_press_x=clampf(side,-2.4,2.4)+(-3.0 if side<0 else 3.0)
 if theme=="observatory" and not tabletop:
  context.starfall_valley=field_setting=="standard" and source.get("place","")=="Starfall" and not context.get("scheduled_rain",false)
  var log_tile=StarfallTerrain.log_point(game.info())
  if StarfallTerrain.in_garden(Vector2i(roundi(midpoint.x),roundi(midpoint.y)),log_tile):
   var grille=StarfallTerrain.garden_site(game.info(),"east_grille")
   var offset=Vector2(log_tile)-midpoint
   var side=offset.dot(axis)
   context.starfall_garden={"side":-1.0 if side<0.0 else 1.0,"near_log":offset.length_squared()<=32.0,
    "opened":not grille.is_empty() and game.site_scene_token(grille) in game.story_seen}
   var dispatch_gate=StarfallTerrain.garden_site(game.info(),"dispatch_gate")
   var dispatch=StarfallTerrain.dispatch_context(game.info(),midpoint,axis,not dispatch_gate.is_empty() and game.site_scene_seen(dispatch_gate))
   if not dispatch.is_empty():context.starfall_garden.dispatch=dispatch
 if field_setting==UnlockedMill.SETTING:
  context.mill={"race":true,"wheel_x":-5.5} if tabletop else UnlockedMill.arena_context(game,midpoint,axis)
 if field_setting==CharterSteps.SETTING:
  context.council={"upper":true} if tabletop else CharterSteps.arena_context(game,midpoint,axis)
  if not terrace_bell.is_empty():
   context.council.outer_side=-terrace_bell.side
   context.council.bell=terrace_bell
  elif not nearby.is_empty():
   var lateral=(Vector2(nearby.tile)-midpoint).dot(axis)
   context.council.outer_side=-1.0 if lateral<0.0 else 1.0
 if theme=="village":
  context.chimney_wind=Vector2(ChimneySmoke.WIND.dot(axis),ChimneySmoke.WIND.dot(depth))
  if not tabletop and field_setting=="standard" and game.info().get("place","")=="Cinderford":
   context.cinderford_valley=true
   context.lighting=CinderfordStream.VALLEY_LIGHT.merged(context.lighting,true)
   if tile!="=":context.cinderford_ground=MapGround.arena_neighborhood(game,midpoint,axis,theme)
  if village_streamside:context.village_stream_direction=int(signf(axis.y))
 if theme=="river" and not tabletop and field_setting=="standard" and game.info().get("place","")=="Reed Crossing":
  context.reed_flats=true
  context.lighting=ReedTollhouse.FLATS_LIGHT.merged(context.lighting,true)
 if theme=="forest" and not tabletop and field_setting=="standard" and game.info().get("place","")=="Greywood":
  context.greywood_horizon=true
  context.lighting=GreywoodShelter.RAIN_LIGHT.merged(context.lighting,true)
 if theme=="road" and field_setting=="standard" and source.get("place","")=="Kingsroad" and not context.get("scheduled_rain",false):
  context.kingsroad_valley=true
  context.lighting=KingsroadLandscape.ARENA_LIGHT.merged(context.lighting,true)
 if theme=="aqueduct" and not tabletop and field_setting=="standard" and source.get("place","")=="Old Aqueduct" and not context.get("scheduled_rain",false):
  context.aqueduct_headwaters=true
  context.lighting=AqueductReservoir.HEADWATER_LIGHT.merged(context.lighting,true)
  var ledger=AqueductReservoir.overflow_ledger(source)
  if not ledger.is_empty():
   var offset=Vector2(game.Winch.point(ledger.position))-midpoint
   if offset.length_squared()<=32.0:context.overflow_house_x=clampf(offset.dot(axis)*2.1+1.8,-5.2,5.2)
 if context.road_canal:
  context.road_hoist=field_setting!="bent_mile" and (road_bridge or midpoint.distance_to(Vector2(KingsroadHoist.MAP_SITE.x,KingsroadHoist.MAP_SITE.z))<=3.5)
  if road_bridge:context.road_bridge=true
 if theme=="road" and field_setting!="bent_mile" and not tabletop:
  context.road_register=KingsroadHoist.register_context(game,midpoint,axis)
 if theme=="road" and field_setting=="bent_mile":
  var passage=BentMileRoad.gate_site(game) if not tabletop else {}
  if tabletop:context.bent_mile_gate_x=0.0
  elif not passage.is_empty():
   var gate=Vector2(passage.tile)-midpoint
   if gate.length()<4.8:context.bent_mile_gate_x=clampf(gate.dot(axis)*1.9,-4.5,4.5)
  if not tabletop:
   var chest=BentMileRoad.east_chest(game.info())
   var offset=Vector2(chest)-midpoint
   if chest.x>=0 and offset.length()<=4.8:
    var side=offset.dot(axis)
    context.bent_mile_east_x=clampf(side*.6,-.7,.7)+(-2.8 if side<0 else 2.8)
   var tally=BentMileRoad.tally_board_tile(game.info())
   offset=Vector2(tally)-midpoint
   if tally.x>=0 and offset.length()<=3.4:
    var side=offset.dot(axis)
    context.bent_mile_tally_x=clampf(side*.58,-.65,.65)+(-2.6 if side<0 else 2.6)
 if theme=="castle":
  if tabletop:
   context.raised_gate=(game.info().objective=="seize" and point==game.objective_position()) or not earlier_site.is_empty()
  else:
   context.raised_gate=midpoint.distance_to(Vector2(Fortification.MAP_GATE_SITE.x,Fortification.MAP_GATE_SITE.z))<=4.0
   context.crown_approach=CrownApproach.uses_road(source)
   if context.crown_approach:
    context.crown_road={"midpoint":midpoint,"axis":axis}
    context.crown_garden=CrownApproach.garden_context(source,midpoint,axis)
 if theme=="furnace" and tile!="=":
  context.slag_cart=midpoint.distance_to(Vector2(ReddeepCart.MAP_SITE.x,ReddeepCart.MAP_SITE.z))<=3.3
 if is_finite(tollhouse_x):context.tollhouse_x=tollhouse_x
 if theme=="abbey":
  var known_abbey=not earlier_site.is_empty()
  context.hallow_fanlights=source.get("place","")=="Hallow Abbey" and (not tabletop or known_abbey)
  var mosaic=known_abbey if tabletop else tile=="p" and midpoint.distance_to(Vector2(AbbeyMosaic.MAP_SITE.x,AbbeyMosaic.MAP_SITE.z))<=3.0
  var vigil=known_abbey if tabletop else midpoint.distance_to(Vector2(AbbeyVigil.MAP_SITE.x,AbbeyVigil.MAP_SITE.z))<=6.0
  if mosaic:
   context.mosaic_yaw=atan2(axis.y,axis.x)
  if vigil:
   var lamps=AbbeyVigil.lamp_count(game)
   if lamps>0:context.vigil_lamps=lamps
  if not tabletop:
   var infirmary=AbbeyInfirmary.site(game.info())
   if not infirmary.is_empty():
    var garden=Vector2(game.Civilians.point(infirmary.escort.refuge.position))-midpoint
    if garden.length_squared()<=36.0:context.infirmary_garden_x=clampf(garden.dot(axis)*1.8,-4.7,4.7)
 return context

func transfer_environment_motion(source: Node3D,destination: Node3D,theme: String):
 var previous_drift=source.get_node_or_null("AmbientDrift") as AmbientDrift
 var next_drift=destination.get_node_or_null("AmbientDrift") as AmbientDrift
 if previous_drift!=null and next_drift!=null and previous_drift.kind==next_drift.kind:
  next_drift.seek_elapsed(previous_drift.elapsed)
 var crosswind=destination.get_node_or_null("CrosswindDrift") as AmbientDrift
 if crosswind!=null and previous_drift!=null:crosswind.seek_elapsed(previous_drift.elapsed)
 if theme=="village":
  UnlockedMill.transfer(source,destination)
  var smoke=destination.get_node_or_null("ChimneySmoke") as ChimneySmoke
  if smoke!=null:smoke.update_from_clock()
  var original=source.get_node_or_null("CinderfordMill/MillRotor")
  var counterpart=destination.get_node_or_null("CinderfordMill/MillRotor")
  if original!=null and counterpart!=null:counterpart.rotation.z=original.rotation.z
 elif theme in ["observatory","engine"]:
  var original=source.find_child("ClockworkOrbit",true,false)
  var counterpart=destination.find_child("ClockworkOrbit",true,false)
  if original!=null and counterpart!=null:
   counterpart.elapsed=original.elapsed
   counterpart.update_motion()
 elif theme=="aqueduct":
  var original=source.get_node_or_null("AqueductWaterwheel")
  var counterpart=destination.get_node_or_null("AqueductWaterwheel")
  if original!=null and counterpart!=null:counterpart.seek_phase(original.phase)
 elif theme=="road":
  Fortification.transfer_kingsroad_standards(source,destination)
 elif theme=="castle":
  for standard in ["WindStandardLeft","WindStandardRight"]:
   var address="CastleGate/"+standard
   var original=source.get_node_or_null(address)
   var counterpart=destination.get_node_or_null(address)
   if original!=null and counterpart!=null:counterpart.seek_phase(original.phase)
 elif theme=="abbey":
  var original=source.get_node_or_null("EmptyBelfry/AbbeyBanner")
  var counterpart=destination.get_node_or_null("EmptyBelfry/AbbeyBanner")
  if original!=null and counterpart!=null:counterpart.seek_phase(original.phase)
  AbbeyVigil.transfer(source,destination)
 elif theme=="harbor":
  WindbreakFixture.transfer(source,destination)
  var original_signal=source.get_node_or_null("MoleSignal/StormFlag")
  var arena_signal=destination.get_node_or_null("MoleSignal/StormFlag")
  if original_signal!=null and arena_signal!=null:arena_signal.seek_phase(original_signal.phase)
  var flock=destination.get_node_or_null("AmbientDrift/HarborGulls")
  if flock!=null:flock.update_from_clock()
  var originals=boat_sails(source)
  var counterparts=boat_sails(destination)
  for site in counterparts:
   if originals.has(site):counterparts[site].seek_phase(originals[site].phase)
  var beacon=source.get_node_or_null("HarborSignal/QuayBeaconFlame")
  var arena_beacon=destination.get_node_or_null("HarborSignal/QuayBeaconFlame")
  if beacon!=null and arena_beacon!=null:arena_beacon.seek_phase(beacon.phase)
 elif theme=="mountain":
  WindscarCanvas.transfer(source,destination)
  for name in PASS_BEACON_SITES:
   var path=NodePath(name+"/BeaconFlame")
   var original=source.get_node_or_null(path)
   var counterpart=destination.get_node_or_null(path)
   if original!=null and counterpart!=null:counterpart.seek_phase(original.phase)
 elif theme=="furnace":
  var originals={}
  for fire in source.find_children("HearthFire","Node3D",true,false):
   originals[fire.get_meta("hearth_site")]=fire
  for fire in destination.find_children("HearthFire","Node3D",true,false):
   var original=originals.get(fire.get_meta("hearth_site"))
   if original!=null:fire.seek_phase(original.phase)

func boat_sails(parent: Node3D) -> Dictionary:
 var sails={}
 for node in parent.find_children("*","Node3D",true,false):
  if node is WindCloth and node.has_meta("boat_site"):
   sails[node.get_meta("boat_site")]=node
 return sails

func harbor_channel_between(game,start: Vector2i,finish: Vector2i) -> bool:
 var delta=finish-start
 if (delta.x!=0 and delta.y!=0) or game.terrain(start)!="=":return false
 var step=delta.sign()
 for distance in range(1,absi(delta.x)+absi(delta.y)):
  if game.terrain(start+step*distance)=="~":return true
 return false

func nearby_channel(game,midpoint: Vector2,radius=2.0) -> bool:
 var nearest=Vector2i(midpoint.round())
 var reach=ceili(radius)
 for y in range(nearest.y-reach,nearest.y+reach+1):
  for x in range(nearest.x-reach,nearest.x+reach+1):
   if midpoint.distance_squared_to(Vector2(x,y))<=radius*radius and game.terrain(Vector2i(x,y))=="~":
    return true
 return false

func battle_tree(parent,point,seed_value,scale_value,theme="",snow=false):
 var group=Node3D.new();group.name="ArenaTree";group.position=point;group.scale=Vector3.ONE*scale_value;parent.add_child(group,true)
 tree(group,Vector3.ZERO,seed_value,theme,snow)

func village_trees(parent: Node3D,center: Vector3,house_sites: Array,bank_only=false):
 var sites=[]
 for index in VILLAGE_TREES.size():
  var tree_site=VILLAGE_TREES[index];var position=tree_site.position
  if bank_only and absf(position.x)<CinderfordStream.BRIDGE_HALF_CHANNEL+.65:continue
  if house_sites.any(func(site):return absf(position.x-site.x)<4.7 and position.y>site.y-4.5):
   continue
  sites.append([center+Vector3(position.x,0,position.y),index*83,tree_site.scale])
 arena_grove(parent,sites,"village")

func arena_grove(parent: Node3D,sites: Array,theme: String):
 if not batching_enabled:
  for site in sites:battle_tree(parent,site[0],site[1],site[2],theme)
  return
 if sites.is_empty():return
 var grove=Node3D.new();grove.name="ArenaGrove";parent.add_child(grove)
 # A repeat fight reuses the baked foliage while its shader evaluates wind at each world position.
 var key=[theme,sites]
 var cached=arena_groves.get(key)
 if cached!=null:
  for surface in cached:
   var branch=mesh(grove,surface.mesh,Vector3.ZERO,Vector3.ONE,surface.material)
   branch.set_meta("static_batch",true)
   branch.cast_shadow=surface.shadow;branch.layers=surface.layers;branch.extra_cull_margin=surface.cull_margin
  return
 for site in sites:battle_tree(grove,site[0],site[1],site[2],theme)
 batcher.combine(grove)
 var surfaces=[]
 for child in grove.get_children():
  if child is MeshInstance3D:
   surfaces.append({"mesh":child.mesh,"material":child.material_override,"shadow":child.cast_shadow,
    "layers":child.layers,"cull_margin":child.extra_cull_margin})
  elif child.get_child_count()==0:
   grove.remove_child(child);child.queue_free()
 if arena_groves.size()>=ARENA_GROVE_CACHE_LIMIT:arena_groves.erase(arena_groves.keys()[0])
 arena_groves[key]=surfaces

func arena_deck(parent: Node3D,center: Vector3,width=ARENA_DECK_WIDTH,cinderford=false):
 var deck=building_material(BuildingFinish.DECK_WOOD)
 var boards=roundi(width/.5)
 var pitch=width/boards
 for column in range(boards):
  var x=(column+.5)*pitch-width*.5
  block(parent,center+Vector3(x,-.025,0),Vector3(pitch-.01,.05,ARENA_DECK_DEPTH),deck).name="ArenaDeck"
 for z in [-1.86,1.86]:
  block(parent,center+Vector3(0,-.095,z),Vector3(width,.14,.2),deck).name="DeckBeam"
 if cinderford:
  CinderfordStream.handrail(self,parent,center+Vector3(0,0,-2.42),width-.5,CinderfordStream.ARENA_RAIL_STATIONS,1.0)
  return
 var posts=ceili(width/2.0)
 for post in range(posts):
  var x=(width-1.0)*(float(post)/maxi(1,posts-1)-.5)
  block(parent,center+Vector3(x,.54,-2.42),Vector3(.13,1.1,.13),Color("72624f")).name="ArenaRailPost"
 block(parent,center+Vector3(0,.7,-2.42),Vector3(width-.5,.12,.10),Color("8e7c60")).name="ArenaRailing"

func arena_split_piers(parent: Node3D,center: Vector3):
 var channel=Node3D.new();channel.name="HarborChannel";parent.add_child(channel)
 channel.position=center
 var deck=building_material(BuildingFinish.DECK_WOOD)
 for side in [-1,1]:
  var pier=Node3D.new();pier.name="LeftPier" if side<0 else "RightPier";channel.add_child(pier)
  arena_deck(pier,Vector3(side*HARBOR_PIER_OFFSET,0,0),HARBOR_PIER_WIDTH)
  block(pier,Vector3(side*1.2,-.12,0),Vector3(.22,.22,5.02),deck).name="DockEndBeam"
  for depth in [-1.86,1.86]:
   var post=Vector3(side*1.38,-.18,depth)
   block(pier,post,Vector3(.30,.98,.30),detail_material(3)).name="DockEndPile"
   block(pier,post+Vector3.UP*.45,Vector3(.33,.07,.33),Color("454742")).name="DockPileBand"

static func harbor_arrow_deck(point: Vector3,center: Vector3,split: bool) -> bool:
 var offset=point-center
 if absf(offset.z)>=ARENA_DECK_DEPTH*.5:return false
 if split:return absf(absf(offset.x)-HARBOR_PIER_OFFSET)<HARBOR_PIER_WIDTH*.5
 return absf(offset.x)<ARENA_DECK_WIDTH*.5

func abbey_arcade(parent: Node3D,anchor: Vector3,fanlights=false):
 var arcade=Node3D.new();arcade.name="AbbeyArcade";arcade.position=anchor
 parent.add_child(arcade)
 var stone=detail_material(3)
 block(arcade,Vector3(0,.07,0),Vector3(25.6,.26,2.68),stone).name="ArcadeWalk"
 block(arcade,Vector3(0,.03,1.55),Vector3(25.6,.18,.46),stone).name="ArcadeStep"
 for x in range(-12,13,4):
  block(arcade,Vector3(x,.31,0),Vector3(.94,.24,.93),stone).name="ArcadeFooting"
  cylinder(arcade,Vector3(x,1.67,0),2.56,.32,Color("a6a596"),.28).name="ArcadeShaft"
  block(arcade,Vector3(x,3.04,0),Vector3(.71,.25,.78),Color("99998a")).name="ArcadeCapital"
  block(arcade,Vector3(x,3.17,0),Vector3(.82,.12,.92),stone).name="ArcadeAbacus"
  if x<12:arch_span(arcade,Vector3(x+2,3.15,0),1.6,.42,.82)
 if fanlights:
  for x in [-6.0,6.0]:AbbeyFanlight.build(self,arcade,Vector3(x,3.15,.34),1.61)
 block(arcade,Vector3(0,5.23,0),Vector3(25.6,.34,.82),stone).name="ArcadeCoping"
 block(arcade,Vector3(0,5.43,0),Vector3(25.8,.10,1.06),Color("b7b3a0")).name="ArcadeCornice"

func abbey_horizon(parent: Node3D,center: Vector3):
 var paint=ShaderMaterial.new()
 paint.shader=preload("res://assets/shaders/arena-panorama.gdshader")
 paint.set_shader_parameter("skyline",ABBEY_HORIZON)
 paint.set_shader_parameter("horizon",.65)
 paint.set_shader_parameter("vertical_span",.98)
 painted_horizon(parent,center,paint,49.0,58.0,-4.0).name="HallowAbbeyHorizon"

func abbey_court_wall(parent: Node3D,game):
 var aisle=Node3D.new();aisle.name="AbbeyCourtWall";aisle.position.z=ABBEY_COURT_BACK_ROW
 parent.add_child(aisle)
 var masonry=Fortification.wall_paint(Color("79776d"))
 var trim=Fortification.wall_paint(Color("9e9889"))
 var inset=Fortification.wall_paint(Color("514e46"))
 var cells=game.board_size().x
 for x in cells:
  if game.terrain(Vector2i(x,ABBEY_COURT_BACK_ROW))!="#":continue
  block(aisle,Vector3(x,.395,-.048),Vector3(1,.79,.49),masonry).name="CourtWallBacking"
  block(aisle,Vector3(x,.062,0),Vector3(1,.124,.69),trim).name="CourtWallPlinth"
  block(aisle,Vector3(x,.837,-.02),Vector3(.986,.104,.64),trim).name="CourtWallCoping"
 # The arches are set against continuous masonry on blocked cells.
 for x in range(0,cells-1,2):
  if game.terrain(Vector2i(x,ABBEY_COURT_BACK_ROW))!="#" or game.terrain(Vector2i(x+1,ABBEY_COURT_BACK_ROW))!="#":continue
  var center=x+.5
  mesh(aisle,abbey_alcove(),Vector3(center,.38,.201),Vector3.ONE,inset).name="CourtAlcove"
  var span=arch_span(aisle,Vector3(center,.38,.225),ABBEY_ALCOVE_RADIUS,.13,.14)
  span.name="CourtBlindArch";span.material_override=trim
  if game.info().get("place","")=="Hallow Abbey":
   AbbeyFanlight.build(self,aisle,Vector3(center,.38,.215),ABBEY_ALCOVE_RADIUS+.004)
  for side in [-1,1]:
   var foot=center+side*.456
   block(aisle,Vector3(foot,.238,.227),Vector3(.13,.285,.147),trim).name="CourtArchPier"
   block(aisle,Vector3(foot,.141,.234),Vector3(.188,.072,.173),trim).name="CourtPierBase"

func abbey_alcove() -> ArrayMesh:
 if abbey_alcove_mesh!=null:return abbey_alcove_mesh
 var tool=SurfaceTool.new();tool.begin(Mesh.PRIMITIVE_TRIANGLES)
 var radius=ABBEY_ALCOVE_RADIUS+.009
 Fortification.quad(tool,[Vector3(-radius,-.252,0),Vector3(radius,-.252,0),
  Vector3(radius,0,0),Vector3(-radius,0,0)],Vector3.BACK,Color.WHITE)
 for segment in 11:
  var from=Vector2.from_angle(segment*PI/11)*radius
  var to=Vector2.from_angle((segment+1)*PI/11)*radius
  Fortification.triangle(tool,Vector3.ZERO,Vector3(from.x,from.y,0),Vector3(to.x,to.y,0),Vector3.BACK,Color.WHITE)
 abbey_alcove_mesh=tool.commit()
 return abbey_alcove_mesh

func abbey_grove(parent: Node3D,anchor: Vector3,spacing: float,size: float):
 # The same staggered tree line frames the map and the open arcade.
 for index in range(ABBEY_GROVE_SITES.size()):
  var site=ABBEY_GROVE_SITES[index]
  var tree_group=Node3D.new()
  tree_group.name="AbbeyGardenTree"
  tree_group.position=anchor+Vector3(site.x,0,site.y)*spacing
  tree_group.scale=Vector3(.64,1.28,.64)*size
  parent.add_child(tree_group,true)
  conifer(tree_group,Vector3.ZERO,index*137,"forest")

func abbey_belfry(parent: Node3D,anchor: Vector3,size: float):
 var tower=Node3D.new();tower.name="EmptyBelfry";tower.position=anchor
 tower.scale=Vector3.ONE*size;parent.add_child(tower)
 var stone=detail_material(3)
 var wood=building_material(BuildingFinish.OAK)
 block(tower,Vector3(0,.035,0),Vector3(1.53,.21,1.26),stone).name="BelfryFooting"
 block(tower,Vector3(0,.63,0),Vector3(1.28,1.12,1.03),stone).name="BelfryTrunk"
 block(tower,Vector3(0,1.21,0),Vector3(1.42,.15,1.17),stone).name="BelfrySill"
 var rod=cylinder(tower,Vector3(0,1.084,.593),.70,.025,Color("836949"))
 rod.name="BannerRail";rod.rotation.z=PI/2
 for side in [-1,1]:
  block(tower,Vector3(side*.319,1.084,.544),Vector3(.066,.070,.139),Color("56514a")).name="BannerBracket"
 var banner=WindCloth.new();tower.add_child(banner)
 banner.position=rod.position;banner.rotation.z=-PI/2
 banner.configure(Vector2(.72,.55),Color("775668"),true,2.85);banner.name="AbbeyBanner"
 for z in [-.44,.44]:
  for x in [-.54,.54]:
   block(tower,Vector3(x,1.853,z),Vector3(.42,1.28,.36),stone).name="BelfryPier"
  arch_span(tower,Vector3(0,2.48,z),.33,.23,.37).name="BelfryArch"
 for x in [-.54,.54]:
  block(tower,Vector3(x,2.46,0),Vector3(.20,.16,1.25),wood).name="BelfryBearing"
 block(tower,Vector3(0,2.43,0),Vector3(1.24,.13,.15),wood).name="BelfryYoke"
 for x in [-.12,.12]:
  var bolt=block(tower,Vector3(x,2.311,0),Vector3(.057,.15,.061),Color("574e46"))
  bolt.name="BelfryBolt";bolt.rotation.z=signf(x)*.20
 block(tower,Vector3(0,3.04,0),Vector3(1.59,.16,1.28),stone).name="BelfryCornice"
 for side in [-1,1]:
  var roof=block(tower,Vector3(side*.395,3.22,0),Vector3(.96,.108,1.48),Color("586670"))
  roof.name="BelfryRoof";roof.rotation.z=-side*.44

func aqueduct_gallery(parent: Node3D,center: Vector3,water_height: float,painted_headwaters: bool):
 var gallery=Node3D.new();gallery.name="AqueductGallery";gallery.position=center+Vector3(0,0,-8.4);parent.add_child(gallery)
 var masonry=detail_material(3)
 for x in range(-12,13,4):
  block(gallery,Vector3(x,.055,0),Vector3(1.20,.27,1.15),masonry).name="GalleryFooting"
  block(gallery,Vector3(x,1.13,0),Vector3(.68,2.05,.80),masonry).name="GalleryPier"
  block(gallery,Vector3(x,2.105,0),Vector3(.93,.25,.93),Color("a6a698")).name="GalleryCapital"
  if x<12:
   arch_span(gallery,Vector3(x+2,2.10,0),1.65,.35,.86)
   block(gallery,Vector3(x+2,4.18,0),Vector3(3.98,.28,.96),masonry).name="ChannelStone"
 block(gallery,Vector3(0,4.36,0),Vector3(24.24,.12,1.12),Color("b7b9a8")).name="ChannelCoping"
 for spillway in [Vector2(-6.0,.46),Vector2(2.0,.32)]:
  block(gallery,Vector3(spillway.x,4.24,.52),Vector3(spillway.y+.20,.14,.54),masonry).name="SpillwayLip"
  var fall=mesh(gallery,aqueduct_spill_mesh(),Vector3(spillway.x,water_height,.79),
   Vector3(spillway.y,4.31-water_height,.52),aqueduct_spill_paint())
  fall.name="AqueductSpill";fall.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  var landing=mesh(gallery,plane_shape(Vector2(spillway.y*2.85,1.26)),Vector3(spillway.x,water_height+.013,1.31),Vector3.ONE,aqueduct_landing_paint())
  landing.name="AqueductLandingFoam";landing.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var shelf=ground(parent,center+Vector3(0,0,-17),Vector2(40,14),3)
 shelf.name="AqueductFarWalk"
 AqueductReservoir.build_arena_bank(self,parent,center,water_height,painted_headwaters)
 AqueductWheel.new().build(self,parent,gallery.position+Vector3(-6,water_height,1.18),1.15,0.0)

static func aqueduct_spill_paint() -> ShaderMaterial:
 if aqueduct_flow_paint==null:
  aqueduct_flow_paint=ShaderMaterial.new();aqueduct_flow_paint.shader=preload("res://assets/shaders/aqueduct-curtain.gdshader")
 return aqueduct_flow_paint

static func aqueduct_landing_paint() -> ShaderMaterial:
 if aqueduct_foam_paint==null:
  aqueduct_foam_paint=ShaderMaterial.new();aqueduct_foam_paint.shader=preload("res://assets/shaders/aqueduct-landing-foam.gdshader")
 return aqueduct_foam_paint

static func spill_point(u: float,t: float) -> Vector3:
 return Vector3((u-.5)*(1.0+.40*t),1.0-pow(t,1.42),.18*t+.82*pow(t,.75))

static func aqueduct_spill_mesh() -> ArrayMesh:
 if aqueduct_fall!=null:return aqueduct_fall
 var tool=SurfaceTool.new();tool.begin(Mesh.PRIMITIVE_TRIANGLES)
 for section in 12:
  var top=section/12.0;var bottom=(section+1)/12.0
  var uv=[Vector2(0,top),Vector2(1,top),Vector2(1,bottom),Vector2(0,bottom)]
  var points=uv.map(func(point):return spill_point(point.x,point.y))
  var normal=(points[2]-points[0]).cross(points[1]-points[0]).normalized()
  for corner in [0,1,2,0,2,3]:
   tool.set_normal(normal);tool.set_uv(uv[corner]);tool.add_vertex(points[corner])
 aqueduct_fall=tool.commit();return aqueduct_fall

func aqueduct_parapet(parent: Node3D,center: Vector3):
 var masonry=detail_material(3)
 block(parent,center+Vector3(0,.19,-2.81),Vector3(23.6,.40,.33),masonry).name="AqueductParapet"
 block(parent,center+Vector3(0,.425,-2.81),Vector3(23.7,.12,.44),Color("b7b9a8")).name="ArenaRailing"

func kingsroad_canal(parent: Node3D,center: Vector3,paint: Material):
 var near_length=35.0-ROAD_CANAL_NEAR
 var far_length=35.0+ROAD_CANAL_FAR
 ground(parent,center+Vector3(0,0,(35.0+ROAD_CANAL_NEAR)*.5),Vector2(70,near_length),0,paint).name="ArenaGround"
 ground(parent,center+Vector3(0,0,(ROAD_CANAL_FAR-35.0)*.5),Vector2(70,far_length),0,paint).name="KingsroadFarBank"
 var water=plane_shape(Vector2(70.0,ROAD_CANAL_NEAR-ROAD_CANAL_FAR))
 var midpoint=(ROAD_CANAL_NEAR+ROAD_CANAL_FAR)*.5
 mesh(parent,water,center+Vector3(0,ROAD_CANAL_LEVEL,midpoint),Vector3.ONE,water_material("road")).name="KingsroadCanalWater"
 for depth in [ROAD_CANAL_NEAR,ROAD_CANAL_FAR]:
  block(parent,center+Vector3(0,-.13,depth),Vector3(70,.34,.40),detail_material(3)).name="CanalRevetment"
  block(parent,center+Vector3(0,.06,depth),Vector3(70,.10,.54),Color("9a9a88")).name="CanalCoping"

func harbor_quay(parent: Node3D,center: Vector3,surface: int,water: ShaderMaterial,brazier=false,station: Dictionary={}):
 var land_depth=35.0-HARBOR_QUAY_EDGE
 ground(parent,center+Vector3(0,0,HARBOR_QUAY_EDGE+land_depth*.5),Vector2(70,land_depth),surface).name="ArenaGround"
 var sea=plane_shape(Vector2(70,60))
 var sea_center=center+Vector3(0,HARBOR_QUAY_LEVEL,HARBOR_QUAY_EDGE-sea.size.y*.5)
 var signal_site=center+(HarborSignal.BRAZIER_ARENA_SITE if brazier else HarborSignal.ARENA_SITE)
 if not station.is_empty():signal_site.x=center.x+absf(HarborSignal.ARENA_SITE.x)*station.side
 if brazier:water=HarborSignal.twilight_water(signal_site,HarborSignal.ARENA_SCALE)
 mesh(parent,sea,sea_center,Vector3.ONE,water).name="ArenaWater"
 var edge=center+Vector3(0,0,HARBOR_QUAY_EDGE)
 block(parent,edge-Vector3.UP*.20,Vector3(70,.42,.40),detail_material(3)).name="QuayWall"
 block(parent,edge+Vector3.UP*.04,Vector3(70,.12,.52),Color("9d9e8e")).name="QuayCoping"
 HarborNet.build(self,parent,center+HarborNet.ARENA_SITE,HarborNet.ARENA_SCALE)
 HarborSignal.build(self,parent,signal_site,HarborSignal.ARENA_SCALE,brazier,station.get("lit",true))
 for x in [-9,-4.5,0,4.5,9]:
  var foot=edge+Vector3(x,.27,.08)
  cylinder(parent,foot,.40,.085,Color("514c45"),.07).name="QuayBollard"
  cylinder(parent,foot+Vector3.UP*.205,.075,.12,Color("82725b"),.095).name="QuayBollardCap"

func reddeep_gantry(parent: Node3D,center: Vector3,backdrop: Array) -> Node3D:
 var depth=-11.5
 for item in backdrop:
  if item.kind=="furnace":depth=minf(depth,item.z-2.3)
 var gantry=Node3D.new();gantry.name="ReddeepGantry";gantry.position=center+Vector3(0,0,depth)
 parent.add_child(gantry)
 var stone=detail_material(3)
 var iron=Color("51424a")
 var edge=Color("80605a")
 for x in range(-12,13,6):
  block(gantry,Vector3(x,.13,0),Vector3(.94,.44,1.09),stone).name="GantryFooting"
  block(gantry,Vector3(x,2.33,0),Vector3(.38,4.09,.52),iron).name="GantryPost"
  block(gantry,Vector3(x,4.31,0),Vector3(.77,.28,.72),edge).name="GantrySaddle"
  block(gantry,Vector3(x,2.30,.268),Vector3(.12,3.90,.06),edge).name="GantryFlange"
  if x==12:continue
  for side in [-1,1]:
   var rise=Vector2(5.97,side*.96)
   var diagonal=block(gantry,Vector3(x+3,4.82,side*.104),Vector3(rise.length(),.125,.18),iron)
   diagonal.name="GantryDiagonal";diagonal.rotation.z=rise.angle()
 for y in [4.34,5.30]:
  block(gantry,Vector3(0,y,0),Vector3(24.7,.22,.51),iron).name="GantryChord"
  block(gantry,Vector3(0,y+.05,.26),Vector3(24.7,.08,.11),edge).name="GantryRim"
 for x in [-3.15,3.4]:
  block(gantry,Vector3(x,4.23,0),Vector3(.51,.27,.58),iron).name="HoistHanger"
  var drum=cylinder(gantry,Vector3(x,3.96,0),.32,.23,edge)
  drum.name="HoistDrum";drum.rotation.x=PI/2.0
  for offset in [-.11,.11]:
   block(gantry,Vector3(x+offset,3.26,0),Vector3(.032,1.16,.038),iron).name="HoistChain"
  block(gantry,Vector3(x,2.69,0),Vector3(.28,.09,.11),edge).name="HoistHookBlock"
  block(gantry,Vector3(x-.04,2.57,0),Vector3(.075,.18,.078),iron).name="HoistHook"
  block(gantry,Vector3(x+.02,2.49,0),Vector3(.16,.063,.078),iron).name="HoistToe"
 return gantry

func steam_grate(parent: Node3D,point: Vector3):
 var iron=Color("534346")
 block(parent,point+Vector3.UP*.017,Vector3(.61,.07,.56),iron).name="SteamGrate"
 for x in [-.24,-.12,0.0,.12,.24]:
  block(parent,point+Vector3(x,.056,0),Vector3(.05,.015,.48),Color("a37450"))

func bleed_valve(parent: Node3D,point: Vector3):
 var frame=Node3D.new();frame.name="BleederWheel";parent.add_child(frame);frame.position=point
 block(frame,Vector3(0,.07,0),Vector3(.34,.18,.26),Color("4d3c3f"))
 cylinder(frame,Vector3(0,.27,0),.40,.078,Color("987258"))
 var handle=Node3D.new();handle.name="BleederHandle";frame.add_child(handle)
 handle.position=Vector3(0,.46,.052);handle.set_meta("dynamic",true)
 cylinder(handle,Vector3.ZERO,.04,.047,Color("bc9c63")).rotation.x=PI*.5
 for angle in [.0,TAU/3.0,TAU*2.0/3.0]:
  var spoke=block(handle,Vector3(sin(angle)*.075,cos(angle)*.075,0),Vector3(.029,.15,.04),Color("bc9c63"))
  spoke.rotation.z=-angle

func refresh_bleeder(parent: Node3D,game):
 var handle=parent.get_node_or_null("BleederWheel/BleederHandle")
 if handle==null:return
 var operated=game.site_scene_token({"id":game.Flood.stop_scene(game.info())}) in game.story_seen
 handle.rotation.z=PI*.38 if operated else .20

func sun_engine(parent: Node3D,anchor: Vector3,scale_value=1.0,feed_ratio=1.0):
 var chamber=Node3D.new();chamber.name="SunEngineChamber";chamber.position=anchor
 chamber.scale=Vector3.ONE*scale_value;parent.add_child(chamber)
 var iron=material(Color("434e55"))
 var bronze=material(Color("9e8155"))
 var masonry=detail_material(3)
 cylinder(chamber,Vector3(0,.11,0),.38,3.30,Color("565d58"),2.95).name="EngineFoundation"
 cylinder(chamber,Vector3(0,.31,0),.16,1.46,Color("a48657"),1.32).name="EngineSocket"
 for x in [-2.72,2.72]:
  for z in [-.80,.80]:
   block(chamber,Vector3(x,.13,z),Vector3(.96,.42,.96),masonry).name="EnginePylonFoot"
   block(chamber,Vector3(x,1.56,z),Vector3(.61,2.67,.61),iron).name="EnginePylonShaft"
   block(chamber,Vector3(x,2.94,z),Vector3(.75,.22,.75),bronze).name="EnginePylonCrown"
   block(chamber,Vector3(x,1.64,z+.31),Vector3(.11,2.24,.07),bronze).name="PylonFace"
  block(chamber,Vector3(x,2.83,0),Vector3(.14,.16,2.07),bronze).name="EngineBrace"
 var orbit=preload("res://scripts/clockwork_orbit.gd").new();chamber.add_child(orbit)
 orbit.position=Vector3.UP*3.45;orbit.configure("engine",1.875,1.2)
 orbit.set_engine_feed(feed_ratio)
 EngineConduits.build(self,chamber,orbit.conduit_light)

func sun_engine_basin(parent: Node3D,anchor: Vector3):
 var water=plane_shape(Vector2(11.5,7.5))
 mesh(parent,water,anchor-Vector3.UP*.025,Vector3.ONE,water_material("engine")).name="EngineBasinWater"
 var masonry=detail_material(3)
 for x in [-5.75,5.75]:
  block(parent,anchor+Vector3(x,.035,0),Vector3(.24,.20,7.72),masonry).name="EngineBasinRim"
 for z in [-3.75,3.75]:
  block(parent,anchor+Vector3(0,.035,z),Vector3(11.5,.20,.24),masonry).name="EngineBasinRim"

func separate_village_houses(backdrop: Array) -> Array:
 if backdrop.size()!=2 or not backdrop.all(func(item):return item.kind=="house" and item.has("map_site")):return backdrop
 var nearer=backdrop[0]
 var farther=backdrop[1]
 var scale_value=HOUSE_SCALE*VILLAGE_HOUSE_BACKDROP_SCALE
 var width=2*Architecture.HALF_WIDTH*scale_value+.20
 var depth=2*Architecture.HALF_DEPTH*scale_value+.20
 if absf(nearer.x-farther.x)>=width or absf(nearer.z-farther.z)>=depth:return backdrop
 farther=farther.duplicate()
 farther.z=nearer.z-depth
 return [nearer,farther]

func restrict_figure_fill(fill: Light3D,actors: Array):
 var figure_layer=1<<19
 for actor in actors:
  for part in actor.find_children("*","GeometryInstance3D",true,false):part.layers|=figure_layer
 fill.light_cull_mask=figure_layer

func light_model_preview(parent: Node3D,actor: Node3D):
 var fill=OmniLight3D.new()
 restrict_figure_fill(fill,[actor])
 fill.name="ModelPreviewFill"
 fill.light_color=Color("e8efff")
 fill.light_energy=.93
 fill.light_specular=.18
 fill.omni_range=7.0
 fill.omni_attenuation=.7
 fill.position=actor.position+Vector3(-1.7,2.65,2.8)
 parent.add_child(fill)

func light_combatants(parent: Node3D,theme: String,actors: Array,setting="",under_canopy=false):
 # A positional fill keeps the fighters legible without washing out the terrain.
 var coastal=theme=="harbor" and setting=="standard"
 if actors.is_empty() or (not under_canopy and not coastal and theme not in ["observatory","furnace"] and setting!="night_beacon"):return
 var first_position: Vector3=actors.front().position
 var last_position: Vector3=actors.back().position
 var fill=OmniLight3D.new()
 restrict_figure_fill(fill,actors)
 fill.name="ArenaFigureFill"
 fill.position=first_position.lerp(last_position,.5)+Vector3(1.6,3.2,5.0)
 fill.omni_range=maxf(10.0,8.0+first_position.distance_to(last_position)*.5)
 fill.omni_attenuation=.55
 fill.light_specular=.35
 fill.light_color=Color("ffce9c" if theme=="furnace" else "c0d9ff")
 fill.light_energy=.55
 if under_canopy:
  fill.light_color=Color("ebf1f1")
  fill.light_energy=.76
 elif coastal:
  fill.light_color=Color("e3eaf1")
  fill.light_energy=.64
 parent.add_child(fill)

func battle_landscape(parent,center,context={}):
 for key in ["greywood_deck","arrow_landing_y","arena_soft_ground","arena_arrow_deck","arena_ink_road"]:
  if parent.has_meta(key):parent.remove_meta(key)
 var theme=context.get("environment","village")
 if theme!=cylinder_environment:
  cylinders.clear();cylinder_environment=theme
 parent.set_meta("environment",theme)
 var tile=context.get("terrain","p")
 parent.set_meta("terrain",tile)
 if context.has("crosswind"):
  var gust=AmbientDrift.new();parent.add_child(gust)
  gust.position=center+Vector3(0,0,-1.1)
  gust.configure("crosswinds",Vector3(19,2.5,14),true,context.get("chapter",0),false,context.crosswind)
  gust.name="CrosswindDrift"
 if context.has("pale_lock_crossing"):
  CharterLandscape.lock_crossing(self,parent,center,context.pale_lock_crossing)
  if batching_enabled:batcher.combine(parent)
  if context.get("scheduled_snow",false):add_arena_drift(parent,center,theme,context)
  return theme
 var setting=context.get("field_setting","standard")
 var windscar_frost=context.get("windscar_saddle",false) and context.get("scheduled_snow",false)
 var nearby_signal=context.get("field_signal",{})
 if not nearby_signal.is_empty():
  var lamp=Vector3(nearby_signal.side*3.3,0,-3.4)
  var garden=context.get("crown_garden",{})
  if not garden.is_empty() and absf(garden.x-lamp.x)<2.05:
   lamp.x=garden.x+nearby_signal.side*2.32
   lamp.z=garden.z-.55
  NightSignal.signal_post(self,parent,center+lamp,1.48,nearby_signal.lit)
 if setting==Storybook.SETTING:
  Storybook.arena(self,parent,center,context.get("ink_bridge",false),context.get("folio_gate_side",0.0),
   context.get("ink_crossing",{}),context.get("folio_clasp_x",INF),context.get("folio_door",{}),context.get("folio_names",{}),context.get("folio_shelter",{}))
  if batching_enabled:batcher.combine(parent)
  if context.get("scheduled_snow",false):add_arena_drift(parent,center,theme,context)
  return theme
 if setting==MeasuresCourt.SETTING:
  MeasuresCourt.arena(self,parent,center,context)
  if batching_enabled:batcher.combine(parent)
  if context.get("scheduled_rain",false) or context.get("scheduled_snow",false):add_arena_drift(parent,center,theme,context)
  return theme
 if setting==CharterSteps.SETTING:
  CharterSteps.arena(self,parent,center,context)
  if batching_enabled:batcher.combine(parent)
  if context.get("scheduled_rain",false) or context.get("scheduled_snow",false):add_arena_drift(parent,center,theme,context)
  return theme
 if setting in ["print_room","grain_yard"]:
  Workrooms.arena(self,parent,center,setting,tile,context)
  if batching_enabled:batcher.combine(parent)
  if context.get("scheduled_rain",false) or context.get("scheduled_snow",false):add_arena_drift(parent,center,theme,context)
  return theme
 var stone=theme in ["abbey","aqueduct","observatory","castle","engine","furnace"]
 var greywood_creek=context.get("greywood_creek",false)
 var kiln_lamp=context.get("greywood_lamp",{})
 var kiln_lamp_x=kiln_lamp.get("x",INF)
 var creek_span=Vector2.ZERO
 if greywood_creek:
  var crossing=context.greywood_crossing
  creek_span=GreywoodCrossing.layout(crossing,crossing.feet)
  if not kiln_lamp.is_empty():
   kiln_lamp_x=GreywoodCrossing.bank_x(creek_span,Vector2(kiln_lamp_x,GreywoodShelter.ARENA_LAMP_DEPTH),1.46)
 var lowwater=theme=="village" and setting=="lowwater_camp"
 var mill=context.get("mill",{})
 var stretcher_crossing=mill.has("stretcher_x")
 var wooden_floor=(tile=="=" and not stretcher_crossing) or greywood_creek
 var cinderford_bridge=wooden_floor and context.get("cinderford_valley",false)
 var mill_race=mill.get("race",false)
 var continuous_floor=not wooden_floor and theme in MapGround.CONTINUOUS_ARENAS
 var road_canal=theme=="road" and context.get("road_canal",false) and (not wooden_floor or context.get("road_bridge",false))
 var village_stream_direction=int(context.get("village_stream_direction",0)) if theme=="village" and not wooden_floor else 0
 var harbor_quayside=theme=="harbor" and not wooden_floor and context.get("harbor_quay",false)
 var harbor_estuary=context.get("harbor_estuary",false)
 var split_pier=wooden_floor and context.get("split_pier",false)
 var kingsroad_valley=context.get("kingsroad_valley",false)
 var harbor_signal=context.get("harbor_signal",{})
 var harbor_water=harbor_arena_water(context,center) if theme=="harbor" and setting!="lantern_quay" else null
 var surface=1 if stretcher_crossing else maxi(0,MapGround.surface_for(tile,theme))
 parent.set_meta("arena_surface",surface)
 if continuous_floor and theme in ["forest","mountain","village"] and setting in ["","standard"] and surface in [0,2]:
  var floor_y=parent.to_global(center).y if parent.is_inside_tree() else center.y
  parent.set_meta("arrow_landing_y",floor_y)
 var river=theme=="river"
 var settling_basin=river and context.get("pale_settling_basin",false)
 var ferry_annex=theme=="abbey" and context.get("scribe_ferry_annex",false)
 var rain_soaked=context.get("scheduled_rain",false) or theme=="forest" or setting==UnlockedMill.SETTING or (theme=="road" and setting=="bent_mile")
 var crown_road=context.get("crown_road",{}) if not wooden_floor else {}
 if lowwater:
  LowwaterCamp.arena(self,parent,center,surface,wooden_floor,context.get("lowwater_landing_x",INF),context.get("lowwater_pump_x",INF))
 elif harbor_quayside:
  harbor_quay(parent,center,surface,harbor_water,setting=="lantern_quay",harbor_signal)
 elif mill_race and wooden_floor:
  UnlockedMill.arena_race(self,parent,center,ground_material(0,true),.055)
 elif greywood_creek:
  GreywoodCrossing.build(self,parent,center,creek_span,context.greywood_crossing.flow,kiln_lamp_x)
 elif cinderford_bridge:
  CinderfordStream.bridge_arena(self,parent,center)
 elif road_canal or continuous_floor:
  var paint=MapGround.arena_material(surface,center,atlas) if surface!=0 else null
  if context.has("cinderford_ground"):
   var world_center=parent.to_global(center) if parent.is_inside_tree() else center
   paint=MapGround.neighborhood_material(context.cinderford_ground,world_center,atlas)
   var origin=paint.get_shader_parameter("control_origin")
   parent.set_meta("arena_soft_ground",MapGround.soft_neighborhood_floor.bind(context.cinderford_ground,origin))
  if context.has("ravine_neighborhood"):
   paint=MapGround.neighborhood_material(context.ravine_neighborhood,center,atlas)
  if setting=="night_beacon":
   if context.has("beacon_neighborhood"):paint=MapGround.neighborhood_material(context.beacon_neighborhood,center,atlas)
   paint=NightSignal.night_paving(paint if paint!=null else ground_material(0))
  if rain_soaked:
   if paint==null:paint=ground_material(0,true)
   else:paint.set_shader_parameter("rain_soaked",true)
  if windscar_frost:
   if paint==null:paint=ground_material(0).duplicate() as ShaderMaterial
   paint.set_shader_parameter("frost_dusting",true)
  if road_canal:
   var bank_center=center-Vector3.UP*.06 if wooden_floor else center
   kingsroad_canal(parent,bank_center,paint)
   if context.get("road_hoist",false):
    KingsroadHoist.build(self,parent,bank_center+Vector3(-3.68,0,ROAD_CANAL_NEAR+.69),1.48,1.02)
    KingsroadHoist.build_landing(self,parent,bank_center+Vector3(-5.02,0,ROAD_CANAL_NEAR),1.18)
  elif mill_race:UnlockedMill.arena_race(self,parent,center,paint)
  elif village_stream_direction!=0:
   CinderfordStream.arena(self,parent,center,paint,village_stream_direction,context.get("cinderford_valley",false))
  elif harbor_estuary:HarborCoast.arena_inner_shore(self,parent,center,paint,harbor_water)
  else:ground(parent,center,Vector2(70,70),0,paint).name="ArenaGround"
 elif not (harbor_estuary and wooden_floor):
  if theme=="observatory":
   StarfallTerrain.build_arena(self,parent,center-Vector3(0,.065,0),context.get("starfall_valley",false))
   ground(parent,center+Vector3(0,-.06,5.0),Vector2(70,42),3).name="ObservatoryTerrace"
  else:
   var outer_paint=ground_material(0,true) if rain_soaked else null
   if theme=="furnace":outer_paint=ground_material(3,false,true)
   if not crown_road.is_empty():
    outer_paint=CrownApproach.arena_road(ground_material(3,rain_soaked),crown_road,parent.to_global(center))
   ground(parent,center-Vector3(0,.06,0),Vector2(70,70),3 if stone else 0,outer_paint)
  if not wooden_floor and not ferry_annex:
   var floor_paint=ground_material(surface,false,true) if theme=="furnace" and surface==3 else null
   if not crown_road.is_empty():
    floor_paint=CrownApproach.arena_road(ground_material(surface,rain_soaked),crown_road,parent.to_global(center))
   if settling_basin:
    var depth=33.0
    var towpath=center+Vector3(0,0,RiverBank.ARENA_NEAR_START+depth*.5)
    ground(parent,towpath,Vector2(70,depth),surface,floor_paint).name="BasinTowpath"
   else:ground(parent,center,Vector2(24,6),surface,floor_paint)
 var register=context.get("road_register",{})
 if not register.is_empty():
  KingsroadHoist.build_register(self,parent,center+Vector3(register.x,0,-3.69 if road_canal else -3.48),1.18,register.turned,register.id)
 var water_level=-.24 if split_pier else -.055 if wooden_floor else RiverBank.ARENA_WATER_LEVEL
 if not lowwater and not cinderford_bridge and (river or theme=="aqueduct" or (wooden_floor and not road_canal and not mill_race and not greywood_creek)):
  var water=harbor_water if harbor_water!=null else water_material(theme)
  if theme=="harbor" and setting=="lantern_quay":
   var strength=1.0 if context.get("near_quay_beacon",false) else 0.0
   water=HarborSignal.twilight_water(center+HarborSignal.BRAZIER_ARENA_SITE,HarborSignal.ARENA_SCALE,strength)
  var plane=plane_shape(Vector2(92,78) if harbor_estuary and wooden_floor else Vector2(RiverBank.ARENA_WIDTH,60 if wooden_floor else 40))
  var water_depth=-12.0 if wooden_floor else -23.0 if river else -22.0
  var water_surface=mesh(parent,plane,center+Vector3(0,water_level,water_depth),Vector3.ONE,water);water_surface.name="ArenaWater"
  if not wooden_floor and theme=="aqueduct":aqueduct_parapet(parent,center)
 if split_pier:arena_split_piers(parent,center)
 elif wooden_floor and not greywood_creek:arena_deck(parent,center,ARENA_DECK_WIDTH,cinderford_bridge)
 if theme=="harbor" and wooden_floor:
  var deck_center=parent.to_global(center) if parent.is_inside_tree() else center
  parent.set_meta("arrow_landing_y",deck_center.y)
  parent.set_meta("arena_arrow_deck",harbor_arrow_deck.bind(deck_center,split_pier))
 if context.has("windbreak"):WindbreakFixture.arena(self,parent,center,context.windbreak,wooden_floor)
 if context.get("pale_feeder_beam",false):
  for x in [-1.4,0.0,1.4]:CharterLandscape.feeder_beam(self,parent,center+Vector3(x,.018,-2.31),1.58)
 if context.has("pale_gauge_x"):
  var shelter=center+Vector3(context.pale_gauge_x,.18,-5.15)
  block(parent,shelter+Vector3(0,-.21,0),Vector3(2.78,.39,1.95),detail_material(3)).name="GaugeHouseLanding"
  CharterLandscape.gauge_house(self,parent,shelter,1.51)
 if context.has("pale_spillway_x"):
  var brake=Vector3(context.pale_spillway_x,0,-2.60 if wooden_floor else RiverBank.ARENA_NEAR_START+.86)
  CharterLandscape.spillway_brake(self,parent,center+brake,1.61,-.24,context.pale_spillway_braked)
 if context.has("needle_lockhouse_x"):
  var shelter=Vector3(context.needle_lockhouse_x,.15,-5.15)
  var landing=block(parent,center+shelter+Vector3(0,-.19,.22),Vector3(2.92,.38,2.13),Color("918978"))
  landing.name="NeedleLockhouseLanding";landing.material_override=detail_material(3)
  CharterLandscape.lockhouse(self,parent,center+shelter,1.13)
 if theme=="harbor" and not harbor_quayside and context.get("near_quay_beacon",false):
  HarborSignal.build(self,parent,center+HarborSignal.BRAZIER_ARENA_SITE,HarborSignal.ARENA_SCALE,true)
 if not harbor_quayside and not harbor_signal.is_empty():
  var at=center+Vector3(harbor_signal.side*3.80,0,-2.04 if wooden_floor else -3.1)
  HarborSignal.build(self,parent,at,HarborSignal.ARENA_SCALE,false,harbor_signal.lit)
 if theme=="harbor" and (harbor_quayside or wooden_floor):
  HarborBreakwater.build(self,parent,center+HarborBreakwater.ARENA_SITE+Vector3.UP*(water_level if wooden_floor else HARBOR_QUAY_LEVEL),1.0,0.0,harbor_estuary)
 if context.has("mole_signal"):
  var mole=context.mole_signal
  var position=center+Vector3(mole.x,0,-3.1)
  if wooden_floor:
   block(parent,position+Vector3(0,-.12,0),Vector3(2.08,.24,1.70),detail_material(3)).name="MoleSignalPier"
  HarborCoast.build_mole_signal(self,parent,position,1.32,mole.raised)
 if river:
  if context.get("pale_weir",false):CharterLandscape.painted_weir(self,parent,center)
  var chain_near=-2.02 if wooden_floor else RiverBank.ARENA_NEAR_START+.50
  var chain_far=RiverBank.ARENA_FAR_START-.65
  if settling_basin:
   CharterLandscape.regulating_sluice(self,parent,center+Vector3(-5.4,-.07,-6.6),2.1).name="SettlingSluice"
  else:RiverChain.build(self,parent,center+Vector3(-5.4,0,chain_near),center+Vector3(-5.4,0,chain_far),1.18,.76,.29)
  var far_ground=ground(parent,center+Vector3(0,0,RiverBank.ARENA_FAR_START-14.5),Vector2(RiverBank.ARENA_WIDTH,29),0)
  far_ground.name="ArenaFarBankGround"
  mesh(parent,RiverBank.arena_strip(true),center,Vector3.ONE,ground_material(0)).name="ArenaFarBank"
  add_river_foam(parent,center,RiverBank.arena_foam_strip(true,water_level),true)
  if not wooden_floor:
   mesh(parent,RiverBank.arena_strip(false),center,Vector3.ONE,ground_material(surface)).name="ArenaNearBank"
   add_river_foam(parent,center,RiverBank.arena_foam_strip(false,water_level),true)
   for index in range(14):
    var column=7+(index*7)%27
    var x=(float(column)/RiverBank.ARENA_COLUMNS-.5)*RiverBank.ARENA_WIDTH
    var position=center+RiverBank.arena_point(x,3.0/RiverBank.ARENA_ROWS,false)
    var reed=ground_cover.plant(parent,{"kind":2,"position":position,"height":.28+(index%3)*.045,"yaw":index*2.399})
    reed.name="ArenaBankReed"
 var backdrop=context.get("landmarks",[])
 if cinderford_bridge:
  backdrop=backdrop.map(func(item):return item.merged({"x":CinderfordStream.bridge_bank(item.x)},true))
 if theme=="village":backdrop=separate_village_houses(backdrop)
 var tollhouse=Vector3(context.get("tollhouse_x",INF),0,RiverBank.ARENA_FAR_START-1.9)
 if is_finite(tollhouse.x):ReedTollhouse.build(self,parent,center+tollhouse,2.50)
 if not lowwater and theme in ["village","river","road","forest","harbor"]:
  var base=-.06 if theme=="forest" and not continuous_floor else 0.0
  var tree_line=RiverBank.ARENA_FAR_START-1 if river else -8.0
  if road_canal:tree_line=ROAD_CANAL_FAR-1.8
  var house_sites=[]
  if theme!="forest" and not harbor_quayside and backdrop.is_empty():
   for i in range(3):
    var site=Vector2(-12+i*11,-17)
    if cinderford_bridge:site.x=CinderfordStream.bridge_bank(site.x)
    house(parent,center+Vector3(site.x,0,site.y),2.0+i*.2)
    house_sites.append(site)
  if theme=="village":
   for item in backdrop:
    if item.kind in ["house","warehouse"]:house_sites.append(Vector2(item.x,item.z))
   village_trees(parent,center,house_sites,cinderford_bridge)
   if setting==UnlockedMill.SETTING:
    UnlockedMill.arena(self,parent,center,mill,wooden_floor)
    if context.get("wagon_delivery",false):Valley.Orders.blockaded_bridge(self,parent,center,wooden_floor)
   else:
    var mill_site=village_mill_site(house_sites)
    if cinderford_bridge:mill_site.x=CinderfordStream.bridge_bank(mill_site.x)
    village_mill(parent,center+mill_site,1.55)
    var market_site=Vector3(3.90,0,-3.25) if village_stream_direction!=0 else Vector3(1.25,0,-4.05)
    if cinderford_bridge:market_site.x=CinderfordStream.bridge_bank(market_site.x)
    CinderfordMarket.build(self,parent,center+market_site,1.4)
  elif not harbor_quayside and not harbor_estuary and not kingsroad_valley:
   var sites=[]
   for i in range(28 if theme=="forest" or tile=="f" else 17):
    var site=Vector3(-20+(i*11)%41,base,tree_line-(i%4)*3)
    if absf(site.x-tollhouse.x)<4.7 and absf(site.z-tollhouse.z)<3.4:continue
    if greywood_creek:
     if not GreywoodCrossing.is_dry(creek_span,Vector2(site.x,site.z),1.27):continue
     site.y=0.0
    sites.append([center+site,i*83,2.6+(i%3)*.25])
   arena_grove(parent,sites,theme)
 parent.set_meta("backdrop_count",backdrop.size())
 var mechanism=center+Vector3(0,0,-12 if theme=="engine" else -10)
 var belfry_lateral=-5.7
 var vents=[]
 for item in backdrop:
  if context.has("starfall_garden") and item.kind=="arch":continue
  var depth=RiverBank.ARENA_FAR_START-1.5+(item.z+7)*.7 if river else item.z
  var lateral=item.x
  if item.kind=="belfry":
   belfry_lateral=2.7 if lateral>=0 else -5.7
   continue
  if theme=="aqueduct":depth=minf(depth,-11.0)
  if road_canal:depth=minf(depth,ROAD_CANAL_FAR-1.8)
  if theme=="abbey":depth=minf(depth,-13.0)
  if theme=="mountain":depth=maxf(depth,-9.6)
  if greywood_creek:lateral=GreywoodCrossing.bank_x(creek_span,Vector2(lateral,depth),1.9)
  if harbor_quayside and item.kind=="warehouse":
   depth=HARBOR_QUAY_EDGE+2.45
   # Let the sea and fishing gear read between the fighters. Warehouse
   # silhouettes frame the shot from the sides of the quay.
   lateral=maxf(absf(lateral),8.4)*(-1.0 if lateral<0 else 1.0)
  if item.kind==theme and theme in ["engine","observatory"]:
   mechanism.x=center.x+clampf(item.x,-3.8,3.8)
   mechanism.z=minf(mechanism.z,center.z+depth)
   continue
  var map_site=item.get("map_site",Vector2.INF)
  var vented=theme=="village" and item.kind=="house" and map_site!=Vector2.INF
  var group=Node3D.new();group.name="ArenaLandmark";parent.add_child(group,true);group.position=center+Vector3(lateral,0,depth)
  group.scale=Vector3.ONE*(2.1 if item.kind in ["house","warehouse","tower","spire","arch","furnace"] else 1.4)
  # Give the village roofline room below the top of the close-up camera.
  if vented:group.scale=Vector3.ONE*VILLAGE_HOUSE_BACKDROP_SCALE
  if item.kind=="camp":group.scale=Vector3.ONE*2.5
  if theme=="road" and item.kind=="tower" and map_site!=Vector2.INF:Fortification.kingsroad_tower(self,group,Vector3.ZERO,map_site)
  else:landmark(group,Vector3.ZERO,item.kind,item.get("roof_variant",0),map_site,vented)
  if vented:vents.append(ChimneySmoke.vent(group.position,group.scale.x*HOUSE_SCALE,map_site))
 if theme=="road" and setting=="bent_mile":
  BentMileRoad.arena(self,parent,center,context.get("bent_mile_gate_x",INF),context.get("bent_mile_east_x",INF),context.get("bent_mile_tally_x",INF))
 elif not lowwater and theme in ["village","road"]:
  var roadside_cart=cart(parent,center+Vector3(-6,0,-3.8))
  roadside_cart.rotation.y=-.42
  BentMileRoad.sack(self,roadside_cart,Vector3(.15,.455,.20),1.55,-.19)
  fence(parent,center+Vector3(3,0,-4),5.0)
  for i in range(3):barrel(parent,center+Vector3(6+i*.4,0,-4.3),1.0)
 if theme=="forest":
  if not greywood_creek:TrailLanterns.fighting_lane(parent,center)
  if not kiln_lamp.is_empty():
   GreywoodShelter.kiln_lamp(self,parent,center+Vector3(kiln_lamp_x,0,GreywoodShelter.ARENA_LAMP_DEPTH),1.7,kiln_lamp.lowered)
 if theme=="aqueduct":
  aqueduct_gallery(parent,center,water_level,context.get("aqueduct_headwaters",false))
  if context.has("overflow_house_x"):
   var foundation=center+Vector3(context.overflow_house_x,water_level-.09,-6.52)
   block(parent,foundation+Vector3.UP*.11,Vector3(3.22,.30,1.98),detail_material(3)).name="OverflowGaugePlatform"
   AqueductReservoir.overflow_house(self,parent,foundation+Vector3.UP*.26,1.76,-.06)
 if setting==ReadingDesks.SETTING:ReadingDesks.arena(self,parent,center,context.get("reading_desk",{}))
 if context.has("scribe_press_x"):
  ReadingDesks.press_shelter(self,parent,center+Vector3(context.scribe_press_x,.01,-5.16),1.4,.17)
 if ferry_annex:ReadingDesks.ferry_arena(self,parent,center,wooden_floor)
 elif theme=="abbey":
  ground(parent,center+Vector3(0,-.025,-55.6),Vector2(170,88),0).name="AbbeyGardenLawn"
  abbey_grove(parent,center+Vector3(0,-.025,-14.6),1.85,2.24)
  var arcade_anchor=center+Vector3(0,0,-9.7)
  abbey_arcade(parent,arcade_anchor,context.get("hallow_fanlights",false))
  if setting==ReadingDesks.SETTING:ReadingDesks.cloister(self,parent,arcade_anchor)
  abbey_belfry(parent,center+Vector3(belfry_lateral,0,-6.5),1.35)
  AbbeyVigil.build(self,parent,center+Vector3(belfry_lateral-signf(belfry_lateral)*3.78,0,-5.3),
   AbbeyVigil.ARENA_SCALE,context.get("vigil_lamps",0))
  if context.has("infirmary_garden_x"):
   AbbeyInfirmary.build(self,parent,center+Vector3(context.infirmary_garden_x,0,-7.7),1.87)
  if context.has("mosaic_yaw") and tile in ["p","+"]:
   AbbeyMosaic.build(self,parent,center+AbbeyMosaic.ARENA_SITE,AbbeyMosaic.ARENA_SCALE,context.mosaic_yaw)
 if theme=="castle":
  Fortification.build_castle_wall(self,parent,center+Vector3(0,0,CrownApproach.GATE_DEPTH),context.get("raised_gate",false))
  if context.get("crown_approach",false):
   CrownApproach.build(self,parent,center,crown_road)
   CrownApproach.arena_garden(self,parent,center,context.get("crown_garden",{}))
 elif theme=="observatory" and context.has("starfall_garden"):
  var garden=context.starfall_garden
  if garden.has("dispatch"):StarfallTerrain.dispatch_arena(self,parent,center,garden.dispatch)
  else:StarfallTerrain.garden_arena(self,parent,center,garden)
 elif theme=="observatory":
  StarfallTerrain.observatory_arcade(self,parent,center+StarfallTerrain.ARENA_ARCADE_OFFSET)
  observatory(parent,mechanism,true)
  var chart_side=-1.0 if mechanism.x>=center.x else 1.0
  StarfallChart.build(self,parent,mechanism+Vector3(chart_side*3.23,-.06,1.72),1.52)
 if context.get("cinderford_valley",false):
  CinderfordStream.painted_valley(self,parent,center)
 elif context.get("reed_flats",false):
  ReedTollhouse.painted_flats(self,parent,center)
 elif context.get("greywood_horizon",false):
  GreywoodShelter.painted_horizon(self,parent,center)
 elif context.get("starfall_valley",false):
  StarfallTerrain.painted_valley(self,parent,center)
 elif harbor_estuary:
  HarborCoast.arena_horizon(self,parent,center)
 elif kingsroad_valley:
  KingsroadLandscape.arena(self,parent,center,road_canal)
 elif mill_race and not context.get("scheduled_rain",false):
  UnlockedMill.painted_far_bank(self,parent,center)
 elif ferry_annex:
  ReadingDesks.ferry_horizon(self,parent,center)
 elif context.get("hallow_fanlights",false):
  abbey_horizon(parent,center)
 elif ArenaRidges.LANDSCAPES.has(theme):
  var painted_pass=context.get("windscar_saddle",false)
  if painted_pass:PassEscarpment.arena_horizon(self,parent,center,windscar_frost)
  elif setting=="night_beacon":NightSignal.arena_horizon(self,parent,center)
  else:ArenaRidges.build(parent,center+Vector3.UP*.06 if continuous_floor else center,theme)
  if theme=="mountain" and context.has("ravine_neighborhood"):
   PassEscarpment.arena_ravine(self,parent,center,windscar_frost)
  elif theme=="mountain":
   var slope_origin=center+Vector3(0,0 if continuous_floor else -.06,-10.8)
   var basalt_shelves=setting=="night_beacon"
   var slope=PassEscarpment.build(parent,slope_origin,Vector3(1,1.0 if painted_pass else 1.24,1),basalt_shelves)
   if basalt_shelves:
    var basalt=NightSignal.basalt_paint()
    slope.material_override=basalt
    PassEscarpment.add_talus(parent,slope_origin+Vector3(.82,0,-.78),basalt)
   elif windscar_frost:
    slope.mesh=PassEscarpment.weathered_courses()
    slope.material_override=PassEscarpment.cliff_finish(atlas,true)
   elif setting=="standard":slope.material_override=PassEscarpment.slate_finish(atlas)
   pass_beacons(parent,slope,true,windscar_frost)
   var station=context.get("night_signal",{})
   var shelter=Vector3.INF
   if not station.is_empty():
    shelter=center+Vector3(station.side*5.3,0,-6.45)
    NightSignal.shelter(self,parent,shelter,station)
   var wickkeeper=context.get("wickkeeper_shelter",{})
   if not wickkeeper.is_empty():
    NightSignal.wickkeeper_shelter(self,parent,center+Vector3(wickkeeper.x,0,-9.30),1.74,wickkeeper.kind)
   if setting=="night_beacon":NightSignal.crags(self,parent,center,shelter)
   elif setting=="standard":PassEscarpment.arena_scree(self,parent,center)
   else:
    for i in range(16):boulder(parent,center+Vector3(-12+(i*7)%25,.4,-4-i%3),1.0+i%3*.3)
   for i in range(8):
    var position=center+Vector3(-17+(i*11)%35,0,-12.8-i%3*2.25)
    position.y=PassEscarpment.height_at(slope,position)
    battle_tree(parent,position,i*47,2.2+i%3*.2,theme,windscar_frost)
 if theme=="furnace":
  var washhouse=context.get("reddeep_washhouse",false)
  if context.get("reddeep_valley",false):ReddeepWorks.painted_valley(self,parent,center,washhouse)
  if backdrop.is_empty():
   for x in [-5,5]:furnace(parent,center+Vector3(x,0,-8),2.1)
  var gantry=reddeep_gantry(parent,center,backdrop)
  var sheds=Vector3(1.68,.56,1) if washhouse else Vector3(1.68,1,1)
  reddeep_works.build(self,parent,gantry.position+Vector3(0,-.06,-4.3),sheds)
  if context.get("slag_cart",false):
   ReddeepCart.build(self,parent,center+ReddeepCart.ARENA_SITE,ReddeepCart.ARENA_SCALE,ReddeepCart.ARENA_YAW)
  if context.get("reddeep_quench_trough",false):
   ReddeepWorks.quench_trough(self,parent,center+ReddeepWorks.QUENCH_ARENA_SITE,ReddeepWorks.QUENCH_ARENA_SCALE,-1.08)
  var loading_post=context.get("reddeep_loading_post",{})
  if not loading_post.is_empty():
   ReddeepWorks.loading_post(self,parent,center+Vector3(loading_post.x,-.06,loading_post.z),2.08,loading_post.yaw)
 if theme=="engine":
  EngineVault.painted_gallery(self,parent,center)
  if context.get("engine_boilers",false):
   EngineVault.boiler_yard(self,parent,center+Vector3(0,-.07,-11.4),Vector3.ONE)
   EngineVault.add_upper_gallery(self,parent,center+Vector3(0,-.14,-24))
  else:
   sun_engine_basin(parent,mechanism)
   sun_engine(parent,mechanism,1.0,context.get("engine_feed",1.0))
   EngineVault.build(self,parent,mechanism+Vector3(0,-.06,-5.0),Vector3.ONE)
   EngineVault.add_upper_gallery(self,parent,mechanism+Vector3(0,-.14,-9.6))
   var passage=context.get("ash_passage",{})
   if not passage.is_empty():
    var side=signf(passage.x)
    EngineVault.ash_stair(self,parent,center+Vector3(passage.x,-.06,-6.8),1.65,-side*.22,passage.open)
 if context.has("windscar_canvas"):WindscarCanvas.arena(self,parent,center,context.windscar_canvas)
 if not greywood_creek:ground_cover.add_arena(parent,center,context)
 if batching_enabled:batcher.combine(parent)
 var atmosphere=add_arena_drift(parent,center,theme,context)
 if theme=="harbor" and (harbor_quayside or wooden_floor):
  add_harbor_gulls(atmosphere,center+HarborBreakwater.ARENA_SITE,1.0,0.0)
 add_chimney_smoke(parent,vents,context.get("chimney_wind",ChimneySmoke.WIND),atmosphere)
 return theme

func add_arena_drift(parent: Node3D,center: Vector3,theme: String,context: Dictionary) -> AmbientDrift:
 var atmosphere=AmbientDrift.new();parent.add_child(atmosphere);atmosphere.position=center+Vector3(0,0,-3)
 var weather="snow" if context.get("scheduled_snow",false) else "forest" if context.get("scheduled_rain",false) else theme
 if weather=="snow":Snowdrifts.build_arena(parent,center,context.get("snowdrifts",[]))
 atmosphere.configure(weather,
  Vector3(28,4,14),true,context.get("chapter",0),context.get("downpour",false),context.get("snow_direction",Vector2.ZERO))
 return atmosphere

func pass_beacons(parent: Node3D,slope: MeshInstance3D,arena: bool,frost: bool):
 var ember_paint=materials.get("pass_beacon_ember") as StandardMaterial3D
 if ember_paint==null:
  ember_paint=StandardMaterial3D.new();ember_paint.albedo_color=Color("ab492d")
  ember_paint.emission_enabled=true;ember_paint.emission=Color("e17838")
  ember_paint.emission_energy_multiplier=.52
  materials["pass_beacon_ember"]=ember_paint
 for name in PASS_BEACON_SITES:
  var sites=PASS_BEACON_SITES[name]
  var offset=sites.arena if arena else sites.field
  var point=slope.transform*Vector3(offset.x,0,offset.y)
  point.y=PassEscarpment.height_at(slope,point)
  var beacon=Node3D.new();beacon.name=name;beacon.position=point
  beacon.scale=Vector3.ONE*(1.05 if arena else .55);parent.add_child(beacon,true)
  cylinder(beacon,Vector3(0,-.05,0),.67,.58,Color("626766"),.49).name="BeaconFooting"
  cylinder(beacon,Vector3(0,.49,0),.52,.41,Color("7e8179"),.33).name="BeaconPedestal"
  cylinder(beacon,Vector3(0,.773,0),.19,.32,Color("4a4b45"),.46).name="BeaconBowl"
  cylinder(beacon,Vector3(0,.86,0),.105,.47,Color("9a8160"),.47).name="BeaconRim"
  cylinder(beacon,Vector3(0,.917,0),.043,.32,Color("623a2e")).name="BeaconCoal"
  PassBeaconDetails.add_to(self,beacon,frost)
  var flame=preload("res://scripts/beacon_flame.gd").new()
  flame.name="BeaconFlame";flame.position=Vector3(0,.92,0);beacon.add_child(flame,true)
  flame.seek_phase(sites.arena.x)
  var tongues=mesh(flame,HearthFire.shape(),Vector3.ZERO,Vector3(1.35,1.42,1.32),HearthFire.paint())
  tongues.name="FlameTongues"
  tongues.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  var ember=cylinder(flame,Vector3(0,.015,0),.060,.166,Color.WHITE,.121)
  ember.name="EmberCore";ember.material_override=ember_paint
  ember.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func village_mill_site(houses: Array) -> Vector3:
 for site in [MILL_ARENA_SITE,MILL_ALTERNATE_SITE]:
  if not houses.any(func(house):
   var x_gap=absf(site.x-house.x)
   var footprint=x_gap<3.70 and absf(site.z-house.y)<3.50
   var sail_sweep=x_gap<5.20 and absf(site.z+1.49-house.y)<2.40
   return footprint or sail_sweep
  ):
   return site
 return MILL_DISTANT_SITE

func village_mill(parent: Node3D,point: Vector3,scale_value: float):
 var tower=Node3D.new();tower.name="CinderfordMill";tower.position=point
 tower.scale=Vector3.ONE*scale_value;parent.add_child(tower,true)
 var plaster=building_material(BuildingFinish.LIME_PLASTER)
 var oak=building_material(BuildingFinish.OAK)
 var strap=material(Color("726747"))
 var tip=material(Color("c6ae84"))
 var wall=cylinder(tower,Vector3(0,1.29,0),2.72,.76,Color.WHITE,.59)
 wall.name="MillStoneTower";wall.material_override=plaster
 cylinder(tower,Vector3(0,.095,0),.30,.82,Color("80776b"),.75).name="MillFoundation"
 cylinder(tower,Vector3(0,2.62,0),.19,.72,Color("514a42"),.72).name="MillEave"
 cylinder(tower,Vector3(0,3.11,0),.90,.73,Color("675445"),.075).name="MillRoof"
 block(tower,Vector3(0,.38,.73),Vector3(.29,.76,.08),oak).name="MillDoor"
 block(tower,Vector3(0,.785,.73),Vector3(.42,.10,.115),strap).name="MillLintel"
 var axle=cylinder(tower,Vector3(0,2.22,.69),.49,.092,Color("675445"))
 axle.name="MillAxle";axle.rotation.x=PI/2
 var rotor=preload("res://scripts/mill_rotor.gd").new()
 rotor.name="MillRotor";rotor.position=Vector3(0,2.22,.96);tower.add_child(rotor,true)
 var hub=cylinder(rotor,Vector3.ZERO,.13,.176,Color("826b4c"))
 hub.name="MillHub";hub.rotation.x=PI/2
 var nave_plate=cylinder(rotor,Vector3(0,0,.074),.036,.137,Color("57534b"))
 nave_plate.name="MillHubPlate";nave_plate.rotation.x=PI/2
 var pin=cylinder(rotor,Vector3(0,0,.101),.045,.049,Color("a48a65"))
 pin.name="MillHubPin";pin.rotation.x=PI/2
 for corner in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
  var bolt=cylinder(rotor,Vector3(corner.x*.102,corner.y*.102,.096),.022,.016,Color("c4ac88"))
  bolt.name="MillHubBolt";bolt.rotation.x=PI/2
 for index in 4:
  var arm=Node3D.new();arm.name="MillArm";rotor.add_child(arm,true)
  arm.rotation.z=index*PI*.5
  block(arm,Vector3(0,.84,0),Vector3(.086,1.68,.069),oak).name="MillSpar"
  var sail=mesh(arm,rotor.sail_shape(),Vector3(.125,1.095,.009),Vector3.ONE,rotor.sail_material())
  sail.name="MillSail";sail.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
  for y in [.59,1.62]:
   block(arm,Vector3(.117,y,.03),Vector3(.31,.051,.043),tip).name="MillSailTie"
  for y in [.79,1.04,1.29,1.51]:
   block(arm,Vector3(.126,y,-.009),Vector3(.276,.031,.037),oak).name="MillSailRung"
  timber_span(arm,Vector3(.253,.55,.014),Vector3(.253,1.67,.014),Vector2(.031,.037),tip).name="MillSailBatten"
 if batching_enabled:batcher.combine(rotor,false)

func barrel(parent,p,scale_value=1.0):
 BarrelVisuals.build(parent,p,scale_value)

func fence(parent,p,length=3.0):
 for i in range(int(length)+1):
  cylinder(parent,p+Vector3(i,.36,0),.72,.045,Color("6e604d"),.025)
 for y in [.25,.55]:block(parent,p+Vector3(length*.5,y,0),Vector3(length,.07,.04),Color("897659"))

func cart(parent,p):
 var root=Node3D.new();root.name="RoadCart";parent.add_child(root);root.position=p
 var oak=building_material(BuildingFinish.OAK)
 var deck=building_material(BuildingFinish.DECK_WOOD)
 var iron=material(Color("484844"))
 var rivet=material(Color("79776c"))
 var wheel_shape=preload("res://scripts/cart_wheel.gd")
 for x in [-.36,-.18,0.0,.18,.36]:
  block(root,Vector3(x,.40,0),Vector3(.176,.10,1.3),deck).name="BedPlank"
 for x in [-.44,.44]:
  for y in [.495,.627,.759]:
   block(root,Vector3(x,y,0),Vector3(.045,.122,1.3),oak).name="SidePlank"
  block(root,Vector3(x,.817,0),Vector3(.066,.034,1.31),deck).name="WeatheredRail"
  for z in [-.54,.54]:
   var strap=block(root,Vector3(x*1.065,.626,z),Vector3(.026,.382,.049),iron)
   strap.name="SideStrap";strap.rotation.x=signf(z)*.15
   for y in [.49,.63,.76]:
    var pin=cylinder(root,Vector3(x*1.098,y,z+(y-.626)*signf(z)*.15),.017,.016,Color("79776c"),.011)
    pin.name="StrapRivet";pin.rotation.z=PI/2
  for z in [-.42,.42]:
   var wheel=mesh(root,wheel_shape.mesh(),Vector3(x*1.22,.251,z),Vector3.ONE,wheel_shape.material())
   wheel.rotation.z=PI/2;wheel.name="SpokedWheel"
   var hub=cylinder(root,Vector3(x*1.3,.251,z),.07,.075,Color("a08a62"));hub.rotation.z=PI/2;hub.name="WheelHub"
   var collar=cylinder(root,Vector3(x*1.37,.251,z),.025,.058,Color("484844"),.051)
   collar.rotation.z=PI/2;collar.name="HubCollar"
 for z in [-.42,.42]:
  block(root,Vector3(0,.251,z),Vector3(1.16,.045,.045),oak).name="WheelAxle"
  for x in [-.36,.36]:
   block(root,Vector3(x,.30,z),Vector3(.09,.14,.09),oak).name="AxleBearing"
 for z in [-.63,.63]:
  for y in [.506,.621,.736]:
   block(root,Vector3(0,y,z),Vector3(.86,.104,.050),oak).name="GatePlank"
 for x in [-.30,.30]:
  block(root,Vector3(x,.623,.656),Vector3(.057,.322,.029),deck).name="HeadboardStile"
  block(root,Vector3(x,.607,-.660),Vector3(.055,.290,.024),iron).name="TailgateHinge"
  block(root,Vector3(x,.573,-.680),Vector3(.028,.023,.017),rivet).name="HingeRivet"
 block(root,Vector3(.21,.743,-.663),Vector3(.26,.039,.028),iron).name="TailgateLatch"
 for x in [-.25,.25]:
  block(root,Vector3(x,.35,1.2),Vector3(.055,.065,1.3),oak).name="Drawshaft"
  block(root,Vector3(x,.35,1.722),Vector3(.063,.074,.081),iron).name="DrawshaftBand"
 barrel(root,Vector3(-.15,.46,-.15),.8)
 return root

func foliage_material(tile: int) -> ShaderMaterial:
 var key="foliage"+str(tile)
 if materials.has(key):return materials[key]
 var value=ShaderMaterial.new();value.shader=load("res://assets/shaders/foliage.gdshader")
 value.set_shader_parameter("foliage_atlas",foliage_atlas);value.set_shader_parameter("quadrant",Vector2((tile%2)*.5,(tile/2)*.5))
 materials[key]=value
 return value
