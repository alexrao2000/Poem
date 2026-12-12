extends RefCounted
## The stream keeps its authored width through town and meanders beyond the grid.

const RiverBank = preload("res://scripts/river_bank.gd")
const PAINTED_VALLEY = preload("res://assets/art/cinderford-river-valley.webp")
const VALLEY_LIGHT = {"sun":"f4ddba","energy":.68,"ambient":.56,"top":"9da8bb","horizon":"d3bf9c","haze":.39}
const CHANNEL_COLUMN = 7
const ROWS = 48
const VEGETATION_EDGE = Vector2(.25,-.029)
const WET_SHORE = [Vector2(-.07,-.126), Vector2(.14,-.043), VEGETATION_EDGE]
const GRASS_SHOULDER = [VEGETATION_EDGE, Vector2(.54,-.055),
 Vector2(.84,-.108), Vector2(1.12,-.151)]
const TREE_CLEARANCE = 1.95
const ARENA_NEAR_BANK = -4.25
const ARENA_FAR_BANK = -6.85
const ARENA_WATER_LEVEL = -.12
const BRIDGE_HALF_CHANNEL = 4.25
const BRIDGE_BANK_CLEARANCE = 7.60
const LONG_BANKS = 0b00000011
const CROSS_BANKS = 0b00001100
const SHORE_NEIGHBORS = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN,
 Vector2i(-1,-1), Vector2i(1,-1), Vector2i(-1,1), Vector2i(1,1)]
const ARENA_RAIL_STATIONS = [-10.0,-8.0,-6.0,-4.0,-2.0,0.0,2.0,4.0,6.0,8.0,10.0]
const TACTICAL_RAIL_STATIONS = [-.4,.4]
static var cached_length = 0.0
static var meshes: Dictionary = {}
static var post_mesh: ArrayMesh

static func painted_valley(scenery,parent: Node3D,center: Vector3):
 var paint=ShaderMaterial.new()
 paint.shader=preload("res://assets/shaders/arena-panorama.gdshader")
 paint.set_shader_parameter("skyline",PAINTED_VALLEY)
 paint.set_shader_parameter("horizon",.63)
 paint.set_shader_parameter("vertical_span",.86)
 scenery.painted_horizon(parent,center,paint,34.0,49.0,-2.3).name="CinderfordRiverValley"

static func bridge_bank(lateral: float) -> float:
 return -maxf(-lateral,BRIDGE_BANK_CLEARANCE) if lateral<0.0 else maxf(lateral,BRIDGE_BANK_CLEARANCE)

static func timber_post() -> ArrayMesh:
 if post_mesh!=null:return post_mesh
 var outline=[Vector2(-.4,-.5),Vector2(.4,-.5),Vector2(.5,-.4),Vector2(.5,.4),
  Vector2(.4,.5),Vector2(-.4,.5),Vector2(-.5,.4),Vector2(-.5,-.4)]
 var surface=SurfaceTool.new()
 surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 var rings=[]
 for cut in [Vector2(1,0),Vector2(1,.89),Vector2(.69,1)]:
  var loop=[]
  for point in outline:loop.append(Vector3(point.x*cut.x,cut.y,point.y*cut.x))
  rings.append(loop)
 for i in outline.size():
  var next=(i+1)%outline.size()
  for band in 2:
   var a: Vector3=rings[band][i];var b: Vector3=rings[band][next]
   var c: Vector3=rings[band+1][next];var d: Vector3=rings[band+1][i]
   var normal=(d-a).cross(b-a).normalized()
   for vertex in [a,b,c,a,c,d]:
    surface.set_normal(normal);surface.add_vertex(vertex)
  for face in [0,2]:
   var height=0.0 if face==0 else 1.0
   var normal=Vector3.DOWN if face==0 else Vector3.UP
   var a=rings[face][i];var b=rings[face][next]
   var triangle=[Vector3.UP*height,b,a] if face==0 else [Vector3.UP*height,a,b]
   for vertex in triangle:
    surface.set_normal(normal);surface.add_vertex(vertex)
 post_mesh=surface.commit()
 return post_mesh

static func handrail(scenery,parent: Node3D,base: Vector3,width: float,stations: Array,scale_value: float):
 var oak=scenery.building_material(scenery.BuildingFinish.OAK)
 var deck=scenery.building_material(scenery.BuildingFinish.DECK_WOOD)
 var iron=Color("485150")
 var rail_height=.70*scale_value
 scenery.block(parent,base+Vector3.UP*rail_height,Vector3(width,.10*scale_value,.124*scale_value),deck).name="CinderfordHandrail"
 for x in stations:
  var footing=base+Vector3(x,-.019*scale_value,0)
  scenery.mesh(parent,timber_post(),footing,Vector3(.166,1.04,.136)*scale_value,oak).name="CinderfordRailPost"
  for face in [-1,1]:
   var pin=base+Vector3(x,rail_height,face*.071*scale_value)
   var fastener=scenery.cylinder(parent,pin,.016*scale_value,.033*scale_value,iron)
   fastener.name="CinderfordRailPin";fastener.rotation.x=PI/2

static func bridge_arena(scenery,parent: Node3D,center: Vector3):
 var bank_width=35.0-BRIDGE_HALF_CHANNEL
 var bank_midpoint=BRIDGE_HALF_CHANNEL+bank_width*.5
 var terrain=scenery.ground_material(0)
 for side in [-1,1]:
  scenery.ground(parent,center+Vector3(side*bank_midpoint,-.060,0),Vector2(bank_width,70),0,terrain).name="CinderfordBridgeBank"
  var shore=center+Vector3(side*BRIDGE_HALF_CHANNEL,-.16,0)
  scenery.block(parent,shore,Vector3(.36,.20,70),scenery.detail_material(3)).name="CinderfordBridgeShore"
  for z in [-6.8,-3.8,3.3,6.7]:
   var reed=scenery.ground_cover.plant(parent,{"kind":2,"position":shore+Vector3(side*.5,.10,z),
    "height":.33+.05*cos(z),"yaw":z})
   reed.name="CinderfordBridgeReed"
 var water=scenery.mesh(parent,scenery.plane_shape(Vector2(BRIDGE_HALF_CHANNEL*2,70)),
  center+Vector3(0,-.225,0),Vector3.ONE,water_paint(scenery,LONG_BANKS))
 water.name="CinderfordBridgeWater"
 water.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

static func section(distance: float,direction: int) -> Vector2:
 var phase = .7 if direction < 0 else -.9
 var bend = sin(distance*.36+phase)*1.25+sin(distance*.15-phase)*.83
 var spread = .18+.15*sin(distance*.38+phase)
 var transition = smoothstep(0,5,distance)
 return Vector2(CHANNEL_COLUMN+bend*transition,.5+spread*transition)

static func open_end(game,direction: int) -> bool:
 var row = 0 if direction < 0 else game.board_size().y-1
 return game.terrain(Vector2i(CHANNEL_COLUMN,row)) in ["~","="]

static func edge(board: Vector2i,direction: int) -> float:
 return -.5 if direction < 0 else board.y-.5

static func shape(length: float,direction: int,shore: int,water_level: float,profile: Array = []) -> ArrayMesh:
 if length != cached_length:
  cached_length = length
  meshes.clear()
 var key = [direction,shore,water_level,profile]
 if meshes.has(key):return meshes[key]
 var points = PackedVector3Array()
 var uv = PackedVector2Array()
 for row in ROWS+1:
  var distance = length*float(row)/ROWS
  var z = direction*distance
  var cross = section(distance,direction)
  if shore == 0:
   points.append(Vector3(cross.x-cross.y,water_level,z))
   points.append(Vector3(cross.x+cross.y,water_level,z))
   uv.append(Vector2(0,distance))
   uv.append(Vector2(1,distance))
  else:
   for grade in profile:
    var y = lerpf(-.151,grade.y,smoothstep(0,1.2,distance))
    var x = cross.x+shore*(cross.y+grade.x)
    points.append(Vector3(x,y,z))
    uv.append(Vector2(x,z))
 var columns = 1 if shore == 0 else profile.size()-1
 var reverse = direction < 0 if shore == 0 else direction*shore < 0
 var result = RiverBank.grid_mesh(points,uv,columns,ROWS,reverse)
 meshes[key] = result
 return result

static func build(scenery,parent: Node3D,game,extent: float,water_level: float,cut_row: int,shallows: bool):
 var stream = Node3D.new()
 stream.name = "CinderfordStream"
 parent.add_child(stream)
 var board = game.board_size()
 for direction: int in [-1,1]:
  if not open_end(game,direction):continue
  add_reach(scenery,stream,Vector3(0,0,edge(board,direction)),extent*.53,direction,water_level,shallows)
 if cut_row>=0:
  var ferry_cut=Node3D.new()
  ferry_cut.name="FerryCut"
  ferry_cut.position=Vector3(board.x-.5,0,cut_row+CHANNEL_COLUMN)
  ferry_cut.rotation.y=PI/2
  stream.add_child(ferry_cut)
  add_reach(scenery,ferry_cut,Vector3.ZERO,extent*.53,1,water_level,shallows)

static func ferry_cut_row(game) -> int:
 if not game.info().get("site_scenes",[]).any(func(site):return site.id=="ferry_slate"):return -1
 return game.info().map.find_custom(func(row):
  return row.ends_with("~") and row.right(6).replace("~","").replace("=","").is_empty())

static func wet_neighbor(game,point: Vector2i,board: Vector2i,cut_row: int) -> bool:
 if point.x>=board.x:return cut_row>=0 and point.y==cut_row
 if point.y<0 or point.y>=board.y:
  return point.x==CHANNEL_COLUMN and open_end(game,-1 if point.y<0 else 1)
 return game.terrain(point) in ["~","="]

static func bank_mask(game,point: Vector2i,board: Vector2i,cut_row: int) -> int:
 var banks=0
 for index in SHORE_NEIGHBORS.size():
  if not wet_neighbor(game,point+SHORE_NEIGHBORS[index],board,cut_row):
   banks|=1<<index
 return banks

static func water_paint(scenery,banks: int,flow_direction: int=0) -> ShaderMaterial:
 var water=scenery.water_material("village",flow_direction)
 if banks==0:return water
 var key="cinderford_shallows_%d_%d"%[banks,flow_direction]
 if not scenery.materials.has(key):
  water=water.duplicate() as ShaderMaterial
  var flags=PackedFloat32Array()
  for bit in SHORE_NEIGHBORS.size():flags.append(float((banks>>bit)&1))
  water.set_shader_parameter("bank_edges",Vector4(flags[0],flags[1],flags[2],flags[3]))
  water.set_shader_parameter("bank_corners",Vector4(flags[4],flags[5],flags[6],flags[7]))
  scenery.materials[key]=water
 return scenery.materials[key]

static func add_reach(scenery,stream: Node3D,origin: Vector3,length: float,direction: int,water_level: float,shallows: bool):
 var paint=water_paint(scenery,LONG_BANKS) if shallows else scenery.water_material("village")
 var water=scenery.mesh(stream,shape(length,direction,0,water_level),origin,Vector3.ONE,paint)
 water.name="StreamReach"
 water.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 for shore in [-1,1]:
  var bank=scenery.mesh(stream,shape(length,direction,shore,water_level,WET_SHORE),origin,Vector3.ONE,scenery.ground_material(2))
  bank.name="StreamBank"
  bank.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  var shoulder=scenery.mesh(stream,shape(length,direction,shore,water_level,GRASS_SHOULDER),origin,Vector3.ONE,scenery.ground_material(0))
  shoulder.name="StreamShoulder"
  shoulder.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  plant_mouth(scenery,stream,origin,length,direction,shore)

static func plant_mouth(scenery,stream: Node3D,origin: Vector3,length: float,direction: int,shore: int):
 # These roots sit between two sampled shoulder grades, on a mesh row.
 var first: Vector2 = GRASS_SHOULDER[0]
 var second: Vector2 = GRASS_SHOULDER[1]
 for row in [2,4,6,9]:
  var distance = length*float(row+(1 if shore>0 else 0))/ROWS
  var channel = section(distance,direction)
  for tuft in 2:
   var grade = first.lerp(second,.23+tuft*.37)
   var height = lerpf(-.151,grade.y,smoothstep(0,1.2,distance))-.006
   var root = origin+Vector3(channel.x+shore*(channel.y+grade.x),height,direction*distance)
   var reed = scenery.ground_cover.plant(stream,{"kind":2,"position":root,
    "height":.26+float((row*7+tuft*3)%5)*.021,"yaw":row*.91+tuft*1.7})
   reed.name = "StreamReed"

static func tree_position(game,point: Vector3) -> Vector3:
 var direction = -1 if point.z < 0 else 1
 if not open_end(game,direction):return point
 var cross = section(absf(point.z-edge(game.board_size(),direction)),direction)
 var offset = point.x-cross.x
 if absf(offset)<cross.y+TREE_CLEARANCE:
  point.x += (cross.y+TREE_CLEARANCE)*(1 if offset>=0 else -1)
 return point

static func borders_exchange(game,a: Dictionary,b: Dictionary) -> bool:
 if a.x!=b.x or a.y==b.y or absi(a.x-CHANNEL_COLUMN)!=1:return false
 for row in range(mini(a.y,b.y),maxi(a.y,b.y)+1):
  if game.terrain(Vector2i(CHANNEL_COLUMN,row))=="~":return true
 return false

static func arena(scenery,parent: Node3D,center: Vector3,paint: Material,flow_direction: int,shallows: bool):
 var near_length = 35.0-ARENA_NEAR_BANK
 var far_length = 35.0+ARENA_FAR_BANK
 scenery.ground(parent,center+Vector3(0,0,(35+ARENA_NEAR_BANK)*.5),Vector2(70,near_length),0,paint).name="ArenaGround"
 scenery.ground(parent,center+Vector3(0,0,(ARENA_FAR_BANK-35)*.5),Vector2(70,far_length),0,paint).name="CinderfordFarBank"
 var channel = scenery.plane_shape(Vector2(70,ARENA_NEAR_BANK-ARENA_FAR_BANK))
 var midpoint = (ARENA_NEAR_BANK+ARENA_FAR_BANK)*.5
 var current=water_paint(scenery,CROSS_BANKS,flow_direction) if shallows else scenery.water_material("village",flow_direction)
 var water = scenery.mesh(parent,channel,center+Vector3(0,ARENA_WATER_LEVEL,midpoint),Vector3.ONE,current)
 water.name="CinderfordArenaStream"
 water.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 for edge in [ARENA_NEAR_BANK,ARENA_FAR_BANK]:
  var stone=scenery.block(parent,center+Vector3(0,-.105,edge),Vector3(70,.28,.26),scenery.detail_material(3))
  stone.name="CinderfordBankStone"
 var stations = [-9.4,-5.2,-1.45,2.7,6.8,10.4]
 for side in [-1,1]:
  var bank = ARENA_NEAR_BANK if side>0 else ARENA_FAR_BANK
  for index in stations.size():
   for tuft in 2:
    var position = center+Vector3(stations[index]+tuft*.21+side*.27,0,bank+side*(.40+tuft*.23))
    var reed = scenery.ground_cover.plant(parent,{"kind":2,"position":position,
     "height":.38+float((index*7+tuft*3)%6)*.036,"yaw":index*1.43+tuft*1.1+side*.7})
    reed.name = "StreamsideReed"
