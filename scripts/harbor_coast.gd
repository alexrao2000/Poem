extends RefCounted
## Continue the two open sides of a harbor beyond the battle grid.
const Banks=preload("res://scripts/river_bank.gd")
const Stone=preload("res://scripts/fortification.gd")
const WET=["~","="]
const PROFILE=[Vector2(-1.38,-.02),Vector2(-.67,.095),Vector2(-.25,.060),Vector2(0,0),Vector2(.31,-.11)]
const ROCK_COLORS=[Color("666d54"),Color("777967"),Color("858376"),Color("686b60")]

static var shingle_paint: ShaderMaterial

static func wet_suffix(game,first: Vector2i,step: Vector2i,count: int) -> int:
 var first_wet=count
 for index in count:
  var wet=game.terrain(first+step*index) in WET
  if wet:first_wet=mini(first_wet,index)
  elif first_wet<count:return -1
 return first_wet if first_wet>0 and first_wet<count else -1

static func beaches(game) -> Array:
 var board=game.board_size()
 var south=wet_suffix(game,Vector2i(0,board.y-1),Vector2i.RIGHT,board.x)
 var east=wet_suffix(game,Vector2i(board.x-1,0),Vector2i.DOWN,board.y)
 if south<0 or east<0:return []
 return [
  {"origin":Vector2(south-.5,board.y-.5),"bank":Vector2.RIGHT,"length":board.x-south,"side":"South"},
  {"origin":Vector2(board.x-.5,east-.5),"bank":Vector2.DOWN,"length":board.y-east,"side":"East"},
 ]

static func shoreline(distance: float,east: bool) -> float:
 var wave=sin(distance*.38)*.62+sin(distance*.88)*.34
 if east:wave+=sin(distance*.16)*2.8
 else:wave-=minf(distance*.37,13.0)
 return wave*smoothstep(0,3.8,distance)

static func build(scenery,parent: Node3D,game,extent: float,level: float,water: Material,grass: Material) -> bool:
 var reaches=beaches(game)
 for shore in reaches:
  var east=shore.side=="East"
  var open_water=shore.length if east else shore.length+extent*.5
  shore_meshes(scenery,parent,shore.origin,shore.bank,extent*.5,open_water,level,water,grass,shore.side)
 return not reaches.is_empty()

static func point_at(origin: Vector2,bank: Vector2,forward: Vector2,distance: float,offset: float,height: float) -> Vector3:
 var at=origin+forward*distance+bank*offset
 return Vector3(at.x,height,at.y)

static func shore_meshes(scenery,parent: Node3D,origin: Vector2,bank: Vector2,reach: float,open_water: float,level: float,water: Material,grass: Material,side: String):
 var forward=Vector2(bank.y,bank.x)
 var east=bank==Vector2.DOWN
 var steps=ceili(reach*1.6)
 var points=[PackedVector3Array(),PackedVector3Array(),PackedVector3Array()]
 var uvs=[PackedVector2Array(),PackedVector2Array(),PackedVector2Array()]
 var rock=SurfaceTool.new();rock.begin(Mesh.PRIMITIVE_TRIANGLES)
 var last=PackedVector3Array()
 for index in steps+1:
  var distance=reach*float(index)/steps
  var edge=shoreline(distance,east)
  var blend=smoothstep(0,4,distance)
  var spread=smoothstep(0,2.2,distance)*(.87+.15*sin(distance*1.82)+.12*cos(distance*.72))
  var gravel=PackedVector3Array()
  var bank_height=lerpf(0.0,level-.045,blend)
  for part in PROFILE:
   var height=bank_height+part.y*spread
   if part.x>=0.0:height=level+part.y*spread
   gravel.append(point_at(origin,bank,forward,distance,edge+part.x*spread,height))
  if not last.is_empty():
   for column in PROFILE.size()-1:
    var variation=.08*sin(index*2.31+column)*spread
    var color: Color=ROCK_COLORS[column]
    color=color.lightened(maxf(variation,0.0)).darkened(maxf(-variation,0.0))
    for tri in [[last[column],gravel[column],gravel[column+1]],[last[column],gravel[column+1],last[column+1]]]:
     var normal=(tri[1]-tri[0]).cross(tri[2]-tri[0]).normalized()
     if not normal.is_zero_approx():Stone.triangle(rock,tri[0],tri[1],tri[2],normal if normal.y>=0 else -normal,color)
  last=gravel
  var stone_toe=point_at(origin,bank,forward,distance,edge,level)
  var flats=point_at(origin,bank,forward,distance,open_water,level)
  var inland=point_at(origin,bank,forward,distance,-reach,lerpf(0.0,-.149,blend))
  var foam_flat=stone_toe+Vector3(bank.x,0,bank.y)*(.48*spread)
  var strips=[[stone_toe,flats],[inland,gravel[0]],[stone_toe+Vector3.UP*.003,foam_flat+Vector3.UP*.003]]
  for strip in 3:
   var ends=strips[strip]
   for column in 2:
    var p: Vector3=ends[column]
    points[strip].append(p)
    uvs[strip].append(Vector2(p.x,p.z) if strip!=2 else Vector2(float(column)*Banks.FOAM_DEPTH,0))
 var water_mesh=scenery.mesh(parent,Banks.grid_mesh(points[0],uvs[0],1,steps,east),Vector3.ZERO,Vector3.ONE,water)
 water_mesh.name="GlassHarborSea"+side;water_mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var land=scenery.mesh(parent,Banks.grid_mesh(points[1],uvs[1],1,steps,east),Vector3.ZERO,Vector3.ONE,grass)
 land.name="GlassHarborHeadland"+side;land.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 if shingle_paint==null:
  shingle_paint=ShaderMaterial.new()
  shingle_paint.shader=preload("res://assets/shaders/harbor-shingle.gdshader")
 var stones=scenery.mesh(parent,rock.commit(),Vector3.ZERO,Vector3.ONE,shingle_paint)
 stones.name="GlassHarborShingle"+side
 scenery.add_river_foam(parent,Vector3.ZERO,Banks.grid_mesh(points[2],uvs[2],1,steps,east))
 var stone_paint=scenery.ground_material(2)
 var islands=[3.0,7.4,8.0,13.3,18.5,22.0] if east else [2.7,4.11,8.6,9.2,13.4,17.6]
 for index in islands.size():
  var distance=islands[index]
  var edge=shoreline(distance,east)
  var radius=.32+.22*sin(index*2.31)**2
  var position=point_at(origin,bank,forward,distance,edge-.56+.27*sin(index*1.62),level+.025)
  var outcrop=scenery.boulder(parent,position,radius,stone_paint)
  outcrop.rotation.y=distance;outcrop.scale.y*=.68;outcrop.set_meta("static_batch",true)
