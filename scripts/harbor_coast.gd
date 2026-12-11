extends RefCounted
## Continue the two open sides of a harbor beyond the battle grid.
const Banks=preload("res://scripts/river_bank.gd")
const Stone=preload("res://scripts/fortification.gd")
const Cloth=preload("res://scripts/wind_cloth.gd")
const WET=["~","="]
const ESTUARY=preload("res://assets/art/glass-harbor-estuary.webp")
const ARENA_SHORE=-18.0
const PROFILE=[Vector2(-1.38,-.02),Vector2(-.67,.095),Vector2(-.25,.060),Vector2(0,0),Vector2(.31,-.11)]
const ROCK_COLORS=[Color("666d54"),Color("777967"),Color("858376"),Color("686b60")]

static var shingle_paint: ShaderMaterial

static func mole_signal(level: Dictionary) -> Dictionary:
 for site in level.get("site_scenes",[]):
  if site.id=="mole_watch_signal" and site.get("stop_reserve","")=="Mole relief":return site
 return {}

static func build_mole_signal(scenery,parent: Node3D,position: Vector3,size: float,raised: bool):
 var stand=Node3D.new();stand.name="MoleSignal";stand.position=position
 stand.scale=Vector3.ONE*size;stand.set_meta("dynamic",true);parent.add_child(stand)
 var stone=Stone.wall_paint(Color("85857a"));var oak=Color("694e3a");var brass=Color("a68c58")
 scenery.block(stand,Vector3(0,.11,0),Vector3(.75,.23,.62),stone).name="MoleFooting"
 scenery.cylinder(stand,Vector3(0,1.15,0),2.22,.082,oak,.051).name="MoleMast"
 scenery.block(stand,Vector3(0,1.73,0),Vector3(.85,.078,.093),oak).name="MoleCrossarm"
 scenery.block(stand,Vector3(.31,1.18,.033),Vector3(.018,1.07,.021),brass).name="MoleHalyard"
 scenery.cylinder(stand,Vector3(.31,.657,.033),.075,.086,brass).name="MoleCleat"
 var wind=Cloth.new();stand.add_child(wind)
 wind.position=Vector3(.308,1.73,.04)
 wind.configure(Vector2(.61,.42),Color("b36342"),true,3.2)
 wind.material.set_shader_parameter("emblem",false)
 wind.name="StormFlag";wind.visible=raised
 return stand

static func refresh_mole(parent: Node3D,game,site: Dictionary):
 var flag=parent.get_node_or_null("MoleSignal/StormFlag")
 if flag!=null:flag.visible=game.site_scene_token(site) in game.story_seen

static func arena_horizon(scenery,parent: Node3D,center: Vector3):
 var paint=ShaderMaterial.new()
 paint.shader=preload("res://assets/shaders/arena-panorama.gdshader")
 paint.set_shader_parameter("skyline",ESTUARY)
 paint.set_shader_parameter("horizon",.606)
 paint.set_shader_parameter("vertical_span",.76)
 scenery.painted_horizon(parent,center,paint,45.0,55.0,-8.0).name="GlassHarborEstuary"

static func arena_inner_shore(scenery,parent: Node3D,center: Vector3,ground_paint: Material,water: Material):
 const COLUMNS=56
 if ground_paint==null:ground_paint=scenery.ground_material(0)
 var strips=[
  {"name":"HarborWaterBeyondWarehouses","paint":water,"depth":[-74,.09],"height":[-.12,-.12],"shore":[false,true]},
  {"name":"HarborShingleBeyondWarehouses","paint":scenery.ground_material(2),"depth":[-.18,.59],"height":[-.139,-.005],"shore":[true,true]},
  {"name":"ArenaGround","paint":ground_paint,"depth":[.54,35],"height":[0,0],"shore":[true,false]},
 ]
 for strip in strips:
  var vertices=PackedVector3Array();var uvs=PackedVector2Array()
  for row in 2:
   for column in COLUMNS+1:
    var x=lerpf(-35.0,35.0,float(column)/COLUMNS)
    var z=float(strip.depth[row])
    if strip.shore[row]:z+=ARENA_SHORE+1.10*sin(x*.18)+.49*cos(x*.35+.74)
    vertices.append(Vector3(x,strip.height[row],z));uvs.append(Vector2(center.x+x,center.z+z))
  var mesh=scenery.mesh(parent,Banks.grid_mesh(vertices,uvs,COLUMNS,1),center,Vector3.ONE,strip.paint)
  mesh.name=strip.name
  mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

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
