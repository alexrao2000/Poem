extends RefCounted
## A continuous pool joins the water tiles to gently sloped banks outside the grid.

const RiverBank = preload("res://scripts/river_bank.gd")
const MapSurface = preload("res://scripts/map_surface.gd")
const WATER_LEVEL = -.085
const HALF_LENGTH = 38.0
const ROWS = 60
const HEADWATERS = preload("res://assets/art/aqueduct-headwaters.webp")
const HEADWATER_LIGHT={"sun":"d9e6e5","energy":.78,"ambient":.63,"top":"8ea6bc","horizon":"adbdb8","haze":.31}
const HEADWATER_RADIUS=52.0
const MUD = [Vector2(0,-.19), Vector2(.42,-.071), Vector2(.91,.045)]
const GRASS = [Vector2(.91,.045), Vector2(2.4,.19), Vector2(4.7,.42),
 Vector2(8.2,.60), Vector2(14.0,.42), Vector2(37.0,.22)]
static var banks: Dictionary = {}

static func overflow_ledger(level: Dictionary) -> Dictionary:
 for site in level.get("site_scenes",[]):
  if site.id=="basin_ledger":return site
 return {}

static func overflow_house(scenery,parent: Node3D,position: Vector3,scale_value: float,angle=0.0):
 var house=Node3D.new();house.name="OverflowGaugeHouse";house.position=position
 house.rotation.y=angle;house.scale=Vector3.ONE*scale_value;parent.add_child(house)
 var stone=scenery.detail_material(3)
 var brass=Color("ae8c59")
 scenery.block(house,Vector3(0,.08,0),Vector3(1.62,.17,.94),stone).name="GaugeFooting"
 scenery.block(house,Vector3(0,.59,-.33),Vector3(1.28,1.17,.20),stone).name="LedgerBackWall"
 for side in [-1.0,1.0]:
  scenery.block(house,Vector3(side*.59,.56,.01),Vector3(.22,1.01,.73),stone).name="GaugePier"
  var roof=scenery.block(house,Vector3(side*.35,1.21,0),Vector3(.82,.105,1.02),Color("687578"))
  roof.name="GaugeRoof";roof.rotation.z=-side*.28
 scenery.block(house,Vector3(0,1.09,0),Vector3(1.37,.16,.86),stone).name="GaugeLintel"
 scenery.block(house,Vector3(-.29,.40,.018),Vector3(.43,.49,.28),Color("635044")).name="LedgerCabinet"
 scenery.block(house,Vector3(-.29,.66,.018),Vector3(.49,.074,.33),Color("826b52")).name="LedgerCabinetCap"
 scenery.block(house,Vector3(-.16,.43,.171),Vector3(.032,.048,.027),brass).name="LedgerPull"
 scenery.block(house,Vector3(.40,.59,.41),Vector3(.129,.77,.035),Color("677075")).name="DepthPlate"
 for mark in range(7):
  scenery.block(house,Vector3(.40,.305+mark*.09,.437),Vector3(.080 if mark%3==0 else .046,.017,.022),brass).name="DepthMark"
 return house

static func shore_gap(z: float,side: int) -> float:
 var phase = -.9 if side < 0 else 1.7
 return 1.93+.76*sin(z*.28+phase)+.38*sin(z*.69-phase)

static func bank_point(z: float,profile: Vector2,side: int) -> Vector3:
 var mound = pow(sin(z*.29+side*.94),2.0)*smoothstep(.91,4.7,profile.x)*.50
 return Vector3(side*(shore_gap(z,side)+profile.x),profile.y+mound,z)

static func bank_mesh(side: int,grass: bool) -> ArrayMesh:
 var key = Vector2i(side,int(grass))
 if banks.has(key):return banks[key]
 var profile = GRASS if grass else MUD
 var points = PackedVector3Array()
 var uv = PackedVector2Array()
 for row in ROWS+1:
  var z = lerpf(-HALF_LENGTH,HALF_LENGTH,float(row)/ROWS)
  for grade in profile:
   var point = bank_point(z,grade,side)
   points.append(point)
   uv.append(Vector2(point.x,point.z))
 var surface = RiverBank.grid_mesh(points,uv,profile.size()-1,ROWS,side<0)
 banks[key] = surface
 return surface

static func apply_bank_surfaces(scenery,bank: Node3D,side: int,scale_axes: Vector3,grass_material: Material=null):
 var mud = scenery.mesh(bank,bank_mesh(side,false),Vector3.ZERO,scale_axes,scenery.ground_material(2))
 mud.name = "WetShore"
 mud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var grass = scenery.mesh(bank,bank_mesh(side,true),Vector3.ZERO,scale_axes,grass_material if grass_material!=null else scenery.ground_material(0))
 grass.name = "GrassyBank"
 grass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

static func approach_row(game,column: int,center: float) -> int:
 var nearest=-1
 for row in range(1,game.board_size().y-2):
  if range(row-1,row+3).all(func(y):
   var tile=Vector2i(column,y)
   return game.terrain(tile)=="p" and not game.high_ground(tile)):
   if nearest<0 or absf(row-center)<absf(nearest-center):nearest=row
 return nearest

static func build(scenery,parent: Node3D,board: Vector2i,extent: float,game=null):
 var reservoir = Node3D.new()
 reservoir.name = "AqueductReservoir"
 parent.add_child(reservoir)
 var center = (Vector2(board)-Vector2.ONE)*.5
 var water = scenery.mesh(reservoir,scenery.plane_shape(Vector2.ONE*extent),
  Vector3(center.x,WATER_LEVEL,center.y),Vector3.ONE,scenery.water_material("aqueduct"))
 water.name = "ReservoirWater"
 water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var scale_value = maxf(1.0,extent/72.0)
 var scale_axes = Vector3(scale_value,1,scale_value)
 for side: int in [-1,1]:
  var origin = Vector3(-.5 if side<0 else board.x-.5,0,center.y)
  var bank = Node3D.new()
  bank.name = "WestBank" if side<0 else "EastBank"
  bank.position = origin
  reservoir.add_child(bank)
  apply_bank_surfaces(scenery,bank,side,scale_axes)
  if game!=null:
   var column = 0 if side<0 else board.x-1
   var row = approach_row(game,column,center.y)
   if row>=0:build_approach(scenery,bank,side,scale_axes,row+.5-center.y)
  var grove = [-6.5,-2.6,4.1] if side<0 else [-5.8,1.2,6.8]
  for index in grove.size():
   var point = bank_point(grove[index],GRASS[1+index%2],side)*scale_axes
   scenery.conifer(bank,point-Vector3.UP*.045,23*index+side+7,"mountain")
 if game!=null:build_sluice(scenery,parent,game)

static func build_sluice(scenery,parent: Node3D,game):
 var tile = game.Flood.stop_position(game.info())
 if tile.x<0:return
 var stand = Node3D.new()
 stand.name = "SluiceValve";stand.set_meta("dynamic",true)
 stand.position = Vector3(tile.x+.31,MapSurface.height_at(game,tile),tile.y-.32)
 parent.add_child(stand)
 var masonry = scenery.detail_material(3)
 var bronze = scenery.material(Color("ad8750"))
 scenery.block(stand,Vector3(0,.07,0),Vector3(.37,.14,.27),masonry)
 scenery.block(stand,Vector3(0,.27,0),Vector3(.23,.38,.18),masonry)
 var handle = Node3D.new();handle.name = "Handle";handle.position = Vector3(0,.53,.07);stand.add_child(handle)
 var ring = TorusMesh.new();ring.inner_radius=.123;ring.outer_radius=.167;ring.rings=12;ring.ring_segments=8
 scenery.mesh(handle,ring,Vector3.ZERO,Vector3.ONE,bronze).rotation.x = PI*.5
 for angle in [0.0,PI*.5]:
  scenery.block(handle,Vector3.ZERO,Vector3(.029,.29,.027),bronze).rotation.z=angle
 scenery.block(handle,Vector3(0,.141,.032),Vector3(.056,.055,.068),Color("6e4829"))
 refresh_sluice(parent,game)

static func refresh_sluice(parent: Node3D,game):
 var handle = parent.get_node_or_null("SluiceValve/Handle")
 if handle==null:return
 var diverted = game.site_scene_token({"id":game.Flood.stop_scene(game.info())}) in game.story_seen
 handle.rotation.z = -1.02 if diverted else .27

static func build_approach(scenery,bank: Node3D,side: int,scale_axes: Vector3,offset_z: float):
 var landing = bank_point(offset_z/scale_axes.z,GRASS[1],side)*scale_axes
 var span = absf(landing.x)
 var rise = landing.y+.024
 var path = Node3D.new()
 path.name = "StoneApproach"
 path.position.z = offset_z
 bank.add_child(path)
 var stone = scenery.ground_material(1)
 var coping = Color("838675")
 # Shallow treads join the edge of the deck to the rising bank.
 for step in 6:
  var start = span*step/6.0
  var end = span*(step+1)/6.0
  var top = lerpf(.002,rise,step/5.0)
  var center = side*(start+end)*.5
  var width = 2.47-step*.071
  scenery.block(path,Vector3(center,top-.10,0),Vector3(end-start+.012,.20,width),stone).name = "ApproachTread"
  for edge in [-1,1]:
   var cap_height = .15-step*.022
   scenery.block(path,Vector3(center,top+cap_height*.43,edge*(width*.5-.06)),Vector3(end-start+.013,cap_height,.14),coping).name = "ApproachCoping"
 var footing = Vector3(side*span*.27,WATER_LEVEL-.14,0)
 scenery.block(path,footing,Vector3(.58,.52,2.29),scenery.detail_material(3)).name = "ApproachPier"
 add_approach_track(scenery,bank,side,scale_axes,offset_z)

static func add_approach_track(scenery,bank: Node3D,side: int,scale_axes: Vector3,offset_z: float):
 # Fractional row of the bank profile, half width and bend of the worn footpath.
 var stations = [Vector3(1,1.04,0),Vector3(1.43,.98,.07),Vector3(2,.89,-.13),
  Vector3(2.55,.60,-.38),Vector3(3,.18,-.61)]
 var points = PackedVector3Array()
 var uv = PackedVector2Array()
 var subdivisions = 4
 var sections = (stations.size()-1)*subdivisions
 for cross in subdivisions+1:
  var width_offset = 2.0*cross/subdivisions-1.0
  for section in sections+1:
   var first = mini(section/subdivisions,stations.size()-2)
   var blend = float(section-first*subdivisions)/subdivisions
   var station = stations[first].lerp(stations[first+1],blend)
   var z = (offset_z+station.y*width_offset+station.z)/scale_axes.z
   var index = floori(station.x)
   var lower = bank_point(z,GRASS[index],side)
   var upper = bank_point(z,GRASS[index+1],side)
   var point = lower.lerp(upper,station.x-index)*scale_axes+Vector3.UP*.03
   points.append(point);uv.append(Vector2(point.x,point.z))
 var track = scenery.mesh(bank,RiverBank.grid_mesh(points,uv,sections,subdivisions,side<0),Vector3.ZERO,Vector3.ONE,scenery.ground_material(2))
 track.name = "ApproachTrack"
 track.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

static func build_arena_bank(scenery,parent: Node3D,center: Vector3,water_height: float,painted_headwaters: bool):
 var bank = Node3D.new()
 bank.name = "AqueductGalleryBank"
 bank.position = center+Vector3(0,water_height-WATER_LEVEL,-10.4)
 bank.rotation.y = PI*.5
 parent.add_child(bank)
 var distant_grass: ShaderMaterial
 if painted_headwaters:
  var paint=ShaderMaterial.new()
  paint.shader=preload("res://assets/shaders/arena-panorama.gdshader")
  distant_grass=ShaderMaterial.new()
  distant_grass.shader=preload("res://assets/shaders/kingsroad-pasture.gdshader")
  for material in [paint,distant_grass]:
   material.set_shader_parameter("skyline",HEADWATERS)
   material.set_shader_parameter("horizon",.646)
   material.set_shader_parameter("vertical_span",.67)
   material.set_shader_parameter("panorama_offset",-.01)
  scenery.painted_horizon(parent,center,paint,HEADWATER_RADIUS,61.0,-9.0).name="AqueductHeadwaters"
  distant_grass.set_shader_parameter("atlas",scenery.atlas)
  distant_grass.set_shader_parameter("arena_center",parent.to_global(center))
  distant_grass.set_shader_parameter("radius",HEADWATER_RADIUS)
  distant_grass.set_shader_parameter("grass_tint",Vector3(.76,.85,.86))
  distant_grass.set_shader_parameter("fade_depth",Vector2(24,40))
 apply_bank_surfaces(scenery,bank,1,Vector3.ONE,distant_grass)
 var trees = []
 for index in 15:
  var lateral = -24.0+index*3.36+(index%3-1)*.44
  var point = bank_point(lateral,GRASS[2+index%3],1)
  trees.append([point-Vector3.UP*.024,7+19*index,1.7+(index%5)*.22])
 scenery.arena_grove(bank,trees,"mountain")
