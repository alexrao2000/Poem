extends RefCounted
# A continuous world-space height field slopes water cells into adjacent land.
# Including diagonal land closes corner seams; deterministic width variation
# softens the shore without changing the playable grid or consuming game RNG.
const STEPS=8
const BED_HEIGHT=-.13
const ARENA_WIDTH=60.0
const ARENA_COLUMNS=40
const ARENA_ROWS=8
const ARENA_NEAR_START=-3.0
const ARENA_FAR_START=-15.0
const ARENA_WATER_LEVEL=-.025
const FOAM_DEPTH=.047
const FOAM_HEIGHT_ABOVE_WATER=.0015
const OUTLET_LENGTH=31.0
const OUTLET_ROWS=24
const Masonry=preload("res://scripts/fortification.gd")

static var arena_strips: Dictionary={}
static var arena_foam: Dictionary={}

static func edge_channels(game,edge: int,tiles=["~"]) -> Array[Vector2i]:
 var channels: Array[Vector2i]=[]
 var width=game.board_size().x
 var start=-1
 for x in range(width+1):
  if x<width and game.terrain(Vector2i(x,edge)) in tiles:
   if start<0:start=x
  elif start>=0:
   channels.append(Vector2i(start,x-start))
   start=-1
 return channels

static func outlets(game,tiles=["~"]) -> Array:
 var result=[]
 var last_row=game.board_size().y-1
 for direction in [-1,1]:
  var edge=0 if direction<0 else last_row
  for channel in edge_channels(game,edge,tiles):
   result.append({"origin":Vector3(channel.x+(channel.y-1)*.5,0,edge+direction*.5),
    "half_width":channel.y*.5,"direction":direction})
 return result

static func outlet_section(distance: float,half_width: float,direction: int) -> Vector2:
 var blend=smoothstep(0,7,distance)
 var bend=blend*(sin(distance*.25+direction)*2.3+sin(distance*.11)*1.4)
 return Vector2(bend,half_width*(1.0+blend*.2*sin(distance*.41)))

static func clear_of_outlets(mouths: Array,point: Vector3) -> bool:
 for mouth in mouths:
  var distance=(point.z-mouth.origin.z)*mouth.direction
  if distance<0.0 or distance>OUTLET_LENGTH:continue
  var section=outlet_section(distance,mouth.half_width,mouth.direction)
  if absf(point.x-mouth.origin.x-section.x)<section.y+1.25:return false
 return true

static func extend_outlets(scenery,parent: Node3D,mouths: Array,water_level: float,water: Material,soil: Material,label: String):
 for mouth in mouths:
  for strip in [-1,0,1]:
   var vertices=PackedVector3Array()
   var uv=PackedVector2Array()
   for row in OUTLET_ROWS+1:
    var distance=OUTLET_LENGTH*float(row)/OUTLET_ROWS
    var section=outlet_section(distance,mouth.half_width,mouth.direction)
    var width=section.y
    var depth=distance*mouth.direction
    var edges=[Vector2(-width,water_level),Vector2(width,water_level)]
    if strip!=0:
     var bank=width*strip
     var grade=smoothstep(0,2.1,distance)
     edges=[Vector2(bank,-.149),Vector2(bank+strip*.27,lerpf(-.149,-.065,grade)),
      Vector2(bank+strip*.63,lerpf(-.149,-.055,grade)),Vector2(bank+strip*1.07,-.149)]
     if strip<0:edges.reverse()
    for edge in edges:
     vertices.append(Vector3(section.x+edge.x,edge.y,depth))
     uv.append(Vector2(mouth.origin.x+section.x+edge.x,mouth.origin.z+depth))
   var shape=grid_mesh(vertices,uv,1 if strip==0 else 3,OUTLET_ROWS,mouth.direction<0)
   var reach=scenery.mesh(parent,shape,mouth.origin,Vector3.ONE,water if strip==0 else soil)
   reach.name=label+("Reach" if strip==0 else "Bank")
   reach.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

static func canal_outlet(scenery,parent: Node3D,origin: Vector3,direction: float,half_width: float,theme: String,length=10) -> MeshInstance3D:
 var water=SurfaceTool.new();water.begin(Mesh.PRIMITIVE_TRIANGLES)
 var previous=[origin+Vector3(-half_width,0,direction*.498),origin+Vector3(half_width,0,direction*.498)]
 for segment in range(1,length+1):
  var drift=sin(segment*.38)*minf(segment*.56,2.9)
  var width=half_width+minf(segment*.063,.58)
  var center=origin+Vector3(drift,0,direction*(float(segment)+.498))
  var banks=[center+Vector3(-width,0,0),center+Vector3(width,0,0)]
  var corners=[previous[0],banks[0],banks[1],previous[1]] if direction>0 else [previous[1],banks[1],banks[0],previous[0]]
  Masonry.quad(water,corners,Vector3.UP,Color.WHITE)
  for bank in 2:
   var footing=previous[bank]+Vector3.UP*.025;var cap=banks[bank]+Vector3.UP*.025
   scenery.timber_span(parent,footing,cap,Vector2(.13,.14),scenery.detail_material(3)).name="CanalCoping"
  previous=banks
 return scenery.mesh(parent,water.commit(),Vector3.ZERO,Vector3.ONE,scenery.water_material(theme))

static func nearby_land(game,cell: Vector2i) -> Array:
 var result=[];var board=game.board_size()
 for y in range(cell.y-1,cell.y+2):
  for x in range(cell.x-1,cell.x+2):
   if x<0 or y<0 or x>=board.x or y>=board.y:continue
   var point=Vector2i(x,y)
   if game.terrain(point) not in ["~","="]:result.append(Vector2(point))
 return result

static func height_at(point: Vector2,land: Array) -> float:
 var distance=INF
 for cell in land:
  var delta=(point-cell).abs()-Vector2.ONE*.5
  distance=minf(distance,Vector2(maxf(0,delta.x),maxf(0,delta.y)).length())
 var width=.38+.035*sin(point.x*4.0+point.y*3.0)+.02*sin(point.y*7.0-point.x*2.0)
 return BED_HEIGHT*smoothstep(0,width,distance)

static func build(game,cell: Vector2i) -> ArrayMesh:
 var land=nearby_land(game,cell)
 if land.is_empty():return null
 var vertices=PackedVector3Array();var uv=PackedVector2Array()
 for y in range(STEPS+1):
  for x in range(STEPS+1):
   var local=Vector2(x,y)/STEPS-Vector2.ONE*.5
   var point=Vector2(cell)+local
   vertices.append(Vector3(local.x,height_at(point,land),local.y))
   uv.append(point)
 return grid_mesh(vertices,uv,STEPS,STEPS)

static func grid_mesh(vertices: PackedVector3Array,uv: PackedVector2Array,columns: int,rows: int,reverse=false) -> ArrayMesh:
 var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES);surface.set_smooth_group(0)
 var stride=columns+1
 var corners=[0,stride+1,1,0,stride,stride+1] if reverse else [0,1,stride+1,0,stride+1,stride]
 for row in range(rows):
  for column in range(columns):
   var start=row*stride+column
   for offset in corners:
    var index=start+offset
    surface.set_uv(uv[index])
    surface.add_vertex(vertices[index])
 surface.generate_normals();surface.index()
 return surface.commit()

static func arena_point(x: float,depth: float,far_bank: bool) -> Vector3:
 var start=ARENA_FAR_START if far_bank else ARENA_NEAR_START
 var phase=1.23 if far_bank else 0.0
 var meander=.83*sin(x*.31+phase)+.31*sin(x*.78-.4)
 var edge=start+(4.2 if far_bank else -3.6)+meander
 return Vector3(x,BED_HEIGHT*depth*depth,lerpf(start,edge,depth))

static func arena_strip(far_bank: bool) -> ArrayMesh:
 if arena_strips.has(far_bank):return arena_strips[far_bank]
 var vertices=PackedVector3Array();var uv=PackedVector2Array()
 for row in range(ARENA_ROWS+1):
  for column in range(ARENA_COLUMNS+1):
   var x=(float(column)/ARENA_COLUMNS-.5)*ARENA_WIDTH
   var point=arena_point(x,float(row)/ARENA_ROWS,far_bank)
   vertices.append(point)
   uv.append(Vector2(point.x,point.z))
 arena_strips[far_bank]=grid_mesh(vertices,uv,ARENA_COLUMNS,ARENA_ROWS,not far_bank)
 return arena_strips[far_bank]

static func foam_strip(bank: ArrayMesh,water_level: float) -> ArrayMesh:
 # Interpolate the bank's height on the exact triangles used by the shore.
 var arrays=bank.surface_get_arrays(0)
 var vertices=arrays[Mesh.ARRAY_VERTEX]
 var indices=arrays[Mesh.ARRAY_INDEX]
 var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 surface.set_normal(Vector3.UP)
 var faces=0
 for offset in range(0,indices.size(),3):
  var a=vertices[indices[offset]]
  var b=vertices[indices[offset+1]]
  var c=vertices[indices[offset+2]]
  if minf(a.y,minf(b.y,c.y))>water_level or maxf(a.y,maxf(b.y,c.y))<water_level-FOAM_DEPTH:continue
  for point in [a,b,c]:
   surface.set_uv(Vector2(water_level-point.y,0))
   surface.add_vertex(Vector3(point.x,water_level+FOAM_HEIGHT_ABOVE_WATER,point.z))
  faces+=1
 if faces==0:return null
 surface.index()
 return surface.commit()

static func arena_foam_strip(far_bank: bool,water_level: float) -> ArrayMesh:
 var key=Vector2(1 if far_bank else 0,water_level)
 if not arena_foam.has(key):arena_foam[key]=foam_strip(arena_strip(far_bank),water_level)
 return arena_foam[key]
