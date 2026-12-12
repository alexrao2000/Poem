extends RefCounted
## The furnace yard ends at a bank of iron-roofed service sheds.

const RockForms = preload("res://scripts/rock_forms.gd")
const Masonry = preload("res://scripts/fortification.gd")
const FieldSight = preload("res://scripts/field_scenery_sight.gd")
const VALLEY = preload("res://assets/art/reddeep-furnace-valley.webp")
const LOWER_WORKS = preload("res://assets/art/reddeep-lower-works.webp")
const DARK_IRON = Color("42373b")
const SHED_STONE = Color("988172")
const QUENCH_SITE = Vector2(13.73,12.53)
const QUENCH_MAP_SCALE = .43
const QUENCH_ARENA_SCALE = 1.49
const QUENCH_ARENA_SITE = Vector3(5.38,-.06,-5.20)
const QUENCH_DEPTH = .414
const LOADING_POST_OFFSET = Vector2(.43,.36)
const LOADING_POST_REACH = 3.4
const SPOIL_SIDE = 19.0
const SPOIL_REACH = 32.0
const ASH_SOIL = Color("65534b")
const TRACK_GRAVEL = Color("897561")
const DRAIN_SILT = Color("484349")
const BAYS = [
 Vector3(-15.0,3.45,10.6), Vector3(-4.0,4.00,11.4),
 Vector3(7.55,3.25,11.7), Vector3(18.0,3.62,9.2),
]
static var glow: StandardMaterial3D
static var triangle: ArrayMesh
static var trough_stone: ShaderMaterial
static var spoil_paint: ShaderMaterial
var shed_batches: Array[Dictionary] = []

static func ash(scenery) -> StandardMaterial3D:
 return scenery.material(Color("574841"))

static func near_washhouse(level: Dictionary, midpoint: Vector2) -> bool:
 for site in level.get("site_scenes",[]):
  if site.id!="washhouse_shutter" or not site.has("opens_tile"):continue
  var doorway=Vector2(site.opens_tile[0],site.opens_tile[1])
  return midpoint.x>=doorway.x-2.0 and midpoint.distance_squared_to(doorway)<=49.0
 return false

static func loading_post_location(game) -> Vector2:
 for site in game.info().get("site_scenes",[]):
  if site.id!="ash_yard_chalk":continue
  var cell=Vector2i(site.position[0],site.position[1])
  for offset in [Vector2i.ZERO,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.ONE]:
   if game.terrain(cell+offset)!="p":return Vector2.INF
  return Vector2(cell)+LOADING_POST_OFFSET
 return Vector2.INF

static func loading_post_context(game,midpoint: Vector2,axis: Vector2) -> Dictionary:
 var site=loading_post_location(game)
 if site==Vector2.INF or midpoint.distance_squared_to(site)>LOADING_POST_REACH*LOADING_POST_REACH:return {}
 var offset=site-midpoint
 var depth=Vector2(-axis.y,axis.x)
 return {"x":clampf(offset.dot(axis)*1.8,-4.35,4.35),
  "z":-4.45-absf(offset.dot(depth))*.52,"yaw":wrapf(atan2(axis.y,axis.x),-PI*.5,PI*.5)*.44}

static func loading_post(scenery,parent: Node3D,at: Vector3,size: float,yaw: float) -> Node3D:
 var post=Node3D.new();post.name="ReddeepLoadingPost"
 post.position=at;post.scale=Vector3.ONE*size;post.rotation.y=yaw
 parent.add_child(post)
 var oak=scenery.building_material(scenery.BuildingFinish.OAK)
 var painted=oak.duplicate() as ShaderMaterial
 painted.set_shader_parameter("base_color",Color("638988"))
 painted.set_shader_parameter("paint_weight",.38)
 var slate=Masonry.wall_paint(Color("4b555f"))
 var iron=Masonry.wall_paint(Color("684a43"))
 var chalk=Masonry.wall_paint(Color("e6d5af"))
 var sight=parent.get_meta(FieldSight.FIELD_META,null) if parent.has_meta(FieldSight.FIELD_META) else null
 if sight!=null:
  oak=sight.paint(oak);painted=sight.paint(painted);slate=sight.paint(slate)
  iron=sight.paint(iron);chalk=sight.paint(chalk)
 scenery.block(post,Vector3(0,1.00,0),Vector3(1.01,.133,.18),painted).name="LoadingHeadbeam"
 scenery.block(post,Vector3(-.045,1.074,-.009),Vector3(.92,.031,.146),oak).name="LoadingBeamCap"
 for side in [-1.0,1.0]:
  var x=side*.371
  scenery.block(post,Vector3(x,.059,0),Vector3(.21,.124,.24),slate).name="LoadingFoot"
  scenery.block(post,Vector3(x,.523,0),Vector3(.132,.846,.143),oak).name="LoadingUpright"
  scenery.block(post,Vector3(x,.195,0),Vector3(.158,.091,.169),iron).name="LoadingFootstrap"
  scenery.timber_span(post,Vector3(x,.67,0),Vector3(side*.118,.957,0),Vector2(.075,.10),painted).name="LoadingBrace"
  scenery.block(post,Vector3(x,.998,.097),Vector3(.093,.115,.027),iron).name="LoadingBeamStrap"
  for face in [-1.0,1.0]:
   scenery.block(post,Vector3(x,1.016,face*.117),Vector3(.034,.035,.019),chalk).name="LoadingBoltHead"
 var board=scenery.block(post,Vector3(-.385,.556,.081),Vector3(.208,.183,.025),slate)
 board.name="LoadingSlate";board.rotation.z=-.07
 for index in range(3):
  var tally=scenery.timber_span(post,Vector3(-.444+index*.05,.514,.103),
   Vector3(-.421+index*.05,.593-(index%2)*.01,.104),Vector2(.012,.009),chalk)
  tally.name="LoadingChalk"
 scenery.block(post,Vector3(.218,.938,0),Vector3(.105,.188,.081),iron).name="LoadingSheaveCase"
 scenery.block(post,Vector3(.212,.773,0),Vector3(.022,.227,.025),iron).name="LoadingChain"
 var hook=[Vector3(.212,.665,0),Vector3(.235,.606,0),Vector3(.293,.619,0),Vector3(.306,.658,0)]
 for index in range(hook.size()-1):
  scenery.timber_span(post,hook[index],hook[index+1],Vector2(.033,.037),iron).name="LoadingHook"
 return post

static func painted_valley(scenery, parent: Node3D, center: Vector3, washhouse=false):
 var paint = ShaderMaterial.new()
 paint.shader = preload("res://assets/shaders/arena-panorama.gdshader")
 paint.set_shader_parameter("skyline", LOWER_WORKS if washhouse else VALLEY)
 paint.set_shader_parameter("horizon", .68 if washhouse else .665)
 paint.set_shader_parameter("vertical_span", .43 if washhouse else .61)
 var skyline=scenery.painted_horizon(parent,center,paint,48.0,55.0,-11.0)
 skyline.name="ReddeepWashhouseView" if washhouse else "ReddeepFurnaceValley"

static func washhouse_gate(scenery,parent: Node3D,at: Vector3,opened: bool) -> Node3D:
 var gate=Node3D.new();gate.name="WashhouseShutter"
 gate.position=at;gate.rotation.y=PI*.5
 parent.add_child(gate)
 var masonry=scenery.detail_material(3)
 for x in [-.45,.45]:
  scenery.block(gate,Vector3(x,.59,0),Vector3(.17,1.18,.39),masonry)
  scenery.block(gate,Vector3(x,1.09,.09),Vector3(.072,2.16,.26),DARK_IRON)
 scenery.block(gate,Vector3(0,2.12,0),Vector3(1.04,.14,.30),DARK_IRON)
 scenery.block(gate,Vector3(0,1.20,-.13),Vector3(1.08,.15,.20),masonry)
 var shutter=Node3D.new();shutter.name="SlattedScreen";gate.add_child(shutter)
 shutter.position.y=1.0 if opened else .055
 for x in [-.35,-.21,-.07,.07,.21,.35]:
  scenery.block(shutter,Vector3(x,.51,0),Vector3(.108,1.02,.12),DARK_IRON)
 for y in [.16,.68,.93]:
  scenery.block(shutter,Vector3(0,y,.01),Vector3(.87,.069,.14),Color("9c6750"))
 return gate

static func quench_trough(scenery,parent: Node3D,at: Vector3,size: float,yaw: float) -> Node3D:
 var trough=Node3D.new()
 trough.name="ReddeepQuenchTrough"
 trough.position=at
 trough.rotation.y=yaw
 trough.scale=Vector3.ONE*size
 parent.add_child(trough)
 if trough_stone==null:trough_stone=Masonry.wall_paint(Color("71635a"))
 var iron=scenery.material(DARK_IRON)
 var worn=scenery.material(Color("898176"))
 scenery.block(trough,Vector3(0,.10,0),Vector3(.92,.22,1.78),trough_stone).name="QuenchFoot"
 scenery.block(trough,Vector3(0,.238,0),Vector3(.75,.09,1.66),iron).name="QuenchBasinFloor"
 for side in [-1.0,1.0]:
  scenery.block(trough,Vector3(side*.373,.309,0),Vector3(.170,.29,1.70),trough_stone).name="QuenchSide"
  scenery.block(trough,Vector3(0,.309,side*.798),Vector3(.75,.29,.155),trough_stone).name="QuenchEnd"
  scenery.block(trough,Vector3(side*.373,.458,0),Vector3(.212,.085,1.78),worn).name="QuenchSideLip"
  scenery.block(trough,Vector3(0,.458,side*.802),Vector3(.746,.085,.176),worn).name="QuenchEndLip"
  for z in [-.59,.59]:
   scenery.block(trough,Vector3(side*.462,.273,z),Vector3(.035,.36,.065),iron).name="QuenchCornerBand"
   scenery.block(trough,Vector3(side*.484,.404,z),Vector3(.025,.045,.043),worn).name="QuenchBandRivet"
 var water=scenery.ground(trough,Vector3(0,QUENCH_DEPTH,0),Vector2(.58,1.446),3,scenery.water_material("furnace"))
 water.name="QuenchWater"
 water.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var bronze=Color("997451")
 scenery.cylinder(trough,Vector3(-.29,.544,.775),.21,.066,bronze).name="QuenchSpoutUpright"
 scenery.timber_span(trough,Vector3(-.29,.645,.80),Vector3(-.29,.639,.51),Vector2(.103,.101),scenery.material(bronze)).name="QuenchSpout"
 scenery.cylinder(trough,Vector3(-.29,.615,.51),.092,.043,bronze).name="QuenchSpoutMouth"
 for side in [-1.0,1.0]:
  scenery.timber_span(trough,Vector3(.41,.51,-.58+side*.045),Vector3(-.28,.526,-.42+side*.017),Vector2(.025,.033),iron).name="QuenchTongs"
 return trough

func fringe(scenery, parent: Node3D, board: Vector2i):
 for site in [Vector3(-1.7,.73,1.3),Vector3(-1.22,.44,2.0),Vector3(-1.5,.54,7.5),
   Vector3(2.55,.49,board.y+.3),Vector3(3.26,.37,board.y+.58),Vector3(board.x*.618,.60,board.y+1.16),
   Vector3(board.x+.30,.66,board.y*.55),Vector3(board.x+.7,.48,board.y*.627)]:
  var p = Vector3(site.x,-.15,site.z)
  var profile = RockForms.variant_at(p)
  scenery.mesh(parent, RockForms.mesh(profile), p+Vector3.UP*site.y*.23,
   Vector3(1.0,.45,.84)*site.y, ash(scenery)).name = "ReddeepSlagPile"
 for x in [-.66,board.x-.34]:
  scenery.block(parent,Vector3(x,-.045,(board.y-1)*.5),Vector3(.28,.30,board.y+.24),
   scenery.detail_material(3)).name = "ReddeepCoping"
 build(scenery,parent,Vector3((board.x-1)*.5-.35,-.14,-1.35),Vector3(.51,.48,.48))

static func spoil_heaps(scenery,parent: Node3D,board: Vector2i):
 var south_edge=board.y-.49
 var apron=Node3D.new();apron.name="ReddeepSpoilTerraces";apron.position.z=south_edge
 parent.add_child(apron)
 var span=float(board.x)+SPOIL_SIDE*2.0
 var divisions=Vector2i(ceili(span/1.33),48)
 var tool=SurfaceTool.new();tool.begin(Mesh.PRIMITIVE_TRIANGLES)
 for band in range(divisions.y+1):
  var depth=SPOIL_REACH*float(band)/divisions.y
  for column in range(divisions.x+1):
   var x=span*float(column)/divisions.x-SPOIL_SIDE
   var track=spoil_track(x,depth)
   var drain=spoil_drain(x,depth,board.x)
   var berm=spoil_berm(x,depth)
   var fade=smoothstep(0.0,2.4,depth)
   var ash_mottle=.50+.29*sin(x*.71+depth*.86)+.18*sin(depth*1.13-x*.29)
   var tint=ASH_SOIL.lerp(Color("8c7164"),ash_mottle*.47*fade)
   tint=tint.lerp(Color("8a827a"),berm*.66)
   tint=tint.lerp(TRACK_GRAVEL,(1.0-smoothstep(.51,1.23,track))*.75*fade)
   tint=tint.lerp(DRAIN_SILT,(1.0-smoothstep(.34,.80,drain))*.91*fade)
   tool.set_color(tint)
   tool.add_vertex(Vector3(x,spoil_height(x,depth,track,drain),depth))
 var stride=divisions.x+1
 for band in divisions.y:
  for column in divisions.x:
   var near=band*stride+column
   var far=near+stride
   for index in [near,near+1,far+1,near,far+1,far]:tool.add_index(index)
 tool.generate_normals()
 if spoil_paint==null:
  spoil_paint=ShaderMaterial.new()
  spoil_paint.shader=preload("res://assets/shaders/reddeep-spoil.gdshader")
  spoil_paint.set_shader_parameter("atlas_texture",scenery.atlas)
 var surface=scenery.mesh(apron,tool.commit(),Vector3.ZERO,Vector3.ONE,spoil_paint)
 surface.name="SlagBanks";surface.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 for index in range(19):
  var x=-3.4+(board.x+7.0)*float(index)/18.0+sin(index*2.2)*.72
  var depth=1.7+float(index%4)*.58 if index%3==0 else 7.5+2.15*sin(index*1.73)+float(index%4)*1.8
  var track=spoil_track(x,depth)
  var drain=spoil_drain(x,depth,board.x)
  var radius=.37+float((index*3)%7)*.14
  var point=Vector3(x,spoil_height(x,depth,track,drain),depth)
  var color=Color("5c514e").lightened(.05*float(index%3))
  var mound=scenery.mesh(apron,RockForms.mesh(RockForms.variant_at(point)),point,
   Vector3(1.05,.48,.69)*radius,scenery.material(color))
  mound.name="ColdSlag";mound.rotation.y=sin(index*.67)

static func spoil_track(x: float,depth: float) -> float:
 return absf(depth-(3.65+1.22*sin(x*.14)+.43*cos(x*.36)))

static func spoil_drain(x: float,depth: float,width: int) -> float:
 return absf(x-(width*.67+depth*.52+1.65*sin(depth*.69)))

static func spoil_berm(x: float,depth: float) -> float:
 var ridge=1.88+.42*sin(x*.41)+.17*sin(x*1.13)
 var breaks=smoothstep(-.60,.36,sin(x*.63)+.27*cos(x*.21))
 return (1.0-smoothstep(.14,1.02,absf(depth-ridge)))*breaks

static func spoil_height(x: float,depth: float,track: float,drain: float) -> float:
 var shelf=.33+.25*sin(x*.25+depth*.92)+.11*sin(x*.56-depth*1.44)
 var drift=.53+.42*sin(x*.17-depth*.29)*cos(depth*.34+x*.15)
 var contour=.69*spoil_berm(x,depth)+shelf*smoothstep(.24,2.7,depth)+drift*smoothstep(4.6,15.0,depth)
 var trough=smoothstep(.52,1.73,track)*smoothstep(.31,1.25,drain)
 return -.137+maxf(contour,0.0)*trough*(1.0-smoothstep(22.0,SPOIL_REACH,depth))

func build(scenery, parent: Node3D, origin: Vector3, size: Vector3):
 var works = Node3D.new()
 works.name = "ReddeepServiceSheds"
 works.position = origin
 works.scale = size
 parent.add_child(works)
 if scenery.batching_enabled and not shed_batches.is_empty():
  for batch in shed_batches:
   var part = scenery.mesh(works,batch.mesh,Vector3.ZERO,Vector3.ONE,batch.paint)
   part.set_meta("static_batch",true)
  return
 var rust = Color("76615c")
 var brick = Masonry.wall_paint(SHED_STONE)
 for index in BAYS.size():
  var bay = BAYS[index]
  var x = bay.x
  var h = bay.y
  var width = bay.z
  var center = Vector3(x,h*.5,-1.02)
  scenery.block(works,center,Vector3(width,h,2.4),brick).name = "ReddeepServiceWall"
  scenery.block(works,Vector3(x,.18,.28),Vector3(width,.52,.32),DARK_IRON).name = "ReddeepServicePlinth"
  scenery.block(works,Vector3(x,h-.12,.26),Vector3(width,.22,.24),rust).name = "ReddeepServiceLintel"
  var roof_rise = [.78,1.05,.69,.90][index]
  var gable = scenery.mesh(works,gable_mesh(),Vector3(x,h,.19),Vector3(width,roof_rise,1.0),
   scenery.material(DARK_IRON.lightened(.12)))
  gable.name = "ReddeepGable"
  var rear = scenery.mesh(works,gable_mesh(),Vector3(x,h,-2.23),gable.scale,gable.material_override)
  rear.name = "ReddeepGable"
  rear.rotation.y = PI
  for side in [-1,1]:
   var half = width*.5
   var segment = Vector2(half,roof_rise)
   var eave = scenery.block(works,Vector3(x+side*half*.51,h+roof_rise*.5,-1.0),
    Vector3(segment.length()+.15,.14,2.72),rust.darkened(.18))
   eave.name = "ReddeepIronRoof"
   eave.rotation.z = -side*segment.angle()
   scenery.block(works,Vector3(x+side*(half-.22),h*.5,.27),
    Vector3(.28,h,.44),DARK_IRON).name = "ReddeepServicePier"
  scenery.block(works,Vector3(x,h+roof_rise,-1.0),Vector3(.18,.15,2.75),DARK_IRON).name = "ReddeepRidgeCap"
  for vent_center in [x-width*.24,x+width*.24]:
   vent(scenery,works,Vector3(vent_center,h*.58,.31),width*.19)
 if scenery.batching_enabled:
  scenery.batcher.combine(works,false)
  for part in works.get_children():
   shed_batches.append({"mesh":part.mesh,"paint":part.material_override})

static func gable_mesh() -> ArrayMesh:
 if triangle == null:
  var surface = SurfaceTool.new()
  surface.begin(Mesh.PRIMITIVE_TRIANGLES)
  for p in [Vector3(-.5,0,0),Vector3(0,1,0),Vector3(.5,0,0)]:
   surface.set_normal(Vector3.BACK)
   surface.add_vertex(p)
  triangle = surface.commit()
 return triangle

static func vent(scenery, parent: Node3D, center: Vector3, width: float):
 if glow == null:
  glow = StandardMaterial3D.new()
  glow.albedo_color = Color("7c3d2e")
  glow.emission_enabled = true
  glow.emission = Color("bf6432")
  glow.emission_energy_multiplier = .6
 scenery.block(parent,center,Vector3(width,1.09,.21),DARK_IRON).name = "ReddeepVentRecess"
 for y in [-.33,0.0,.33]:
  scenery.block(parent,center+Vector3(0,y,.145),Vector3(width*.82,.085,.08),glow).name = "ReddeepVentLight"
  scenery.block(parent,center+Vector3(0,y+.13,.20),Vector3(width*.86,.12,.10),Color("58474a")).name = "ReddeepVentBaffle"
