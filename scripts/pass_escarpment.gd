extends RefCounted
## Windscar Pass's near rock strata, shared by the board and close-up stage.

const Banks=preload("res://scripts/river_bank.gd")
const APPROACH_DEPTH=12
const CLIFF_DETAIL=4
const CLIFF_MARGIN=7
const CLIFF_CORNERS=[Vector2i.ZERO,Vector2i.RIGHT,Vector2i.ONE,Vector2i.ZERO,Vector2i.ONE,Vector2i.DOWN]
const CLIFF_SHALE=Color("656f75")
const CLIFF_LICHEN=Color("929381")
const WIDTH=44.0
const COLUMNS=32
const DEPTHS=[0.0,1.3,2.0,3.4,4.0,6.4,8.5,10.5]
const HEIGHTS=[0.0,.46,1.41,1.74,2.94,2.45,1.12,0.0]
const BEACON_COLUMNS=72
const BEACON_DEPTHS=[0.0,.55,1.05,1.55,2.10,2.42,2.93,3.52,3.83,4.37,5.35,6.65,8.35,9.40,10.5]
const BEACON_HEIGHTS=[0.0,.11,.29,.77,.93,1.44,1.55,1.79,2.35,2.46,2.93,2.65,1.47,.66,0.0]
const RAVINE_COLUMNS=72
const RAVINE_CREST=10
const RAVINE_STRATA=[
 Vector2(0.0,0.0),Vector2(.14,-.25),Vector2(.29,-1.46),Vector2(.38,-1.76),
 Vector2(.46,-1.86),Vector2(.57,-2.61),Vector2(.69,-2.98),Vector2(.76,-3.09),
 Vector2(.88,-4.0),Vector2(.96,-4.55),Vector2(1.0,-5.25),Vector2(.58,-7.25),
 Vector2(0.0,-9.15)
]
const PAINTS=[
 Color("757c77"),Color("687471"),Color("8a8f81"),Color("646f73"),
 Color("7c8584"),Color("707c7b"),Color("78817a"),
]
const RockForms=preload("res://scripts/rock_forms.gd")
const TALUS_STONES=[
 Vector4(-7.3,1.1,.76,.42),Vector4(-6.5,.8,.62,.31),Vector4(-5.8,1.4,.82,.38),
 Vector4(-5.0,1.82,.71,.30),Vector4(-4.8,1.14,.46,.20),Vector4(-4.4,1.6,.39,.24),
 Vector4(-5.9,2.17,1.02,.41),Vector4(-4.94,2.57,.74,.28),Vector4(-4.13,2.75,.46,.29),
 Vector4(-3.15,3.4,.28,.13),Vector4(-2.2,3.7,.33,.19),
 Vector4(2.4,2.85,.42,.17),Vector4(3.27,2.30,.56,.24),Vector4(3.83,1.80,.82,.32),
 Vector4(4.75,1.54,1.04,.44),Vector4(5.82,1.36,.95,.37),Vector4(6.78,1.29,.71,.32),
 Vector4(4.35,2.45,.94,.38),Vector4(5.5,2.53,1.25,.52),Vector4(6.85,2.14,.83,.40),
 Vector4(7.71,1.82,.58,.27),Vector4(7.75,2.74,.72,.28),Vector4(8.46,2.72,.43,.18),
]
static var shared_mesh: ArrayMesh
static var weathered_mesh: ArrayMesh
static var beacon_mesh: ArrayMesh
static var talus_mesh: ArrayMesh
static var ravine_mesh: ArrayMesh
static var approach_meshes={}
static var cliff_meshes={}
static var cliff_finishes={}
static var shared_material: StandardMaterial3D
static var slate_material: ShaderMaterial
static var ravine_material: ShaderMaterial
static var frost_material: ShaderMaterial
static var ravine_frost_material: ShaderMaterial

static func vertex(column: int,row: int,beacon=false) -> Vector3:
 var x=(float(column)/(BEACON_COLUMNS if beacon else COLUMNS)-.5)*WIDTH
 var taper=smoothstep(0.0,4.8,WIDTH*.5-absf(x))
 var relief=1.0+.18*sin(x*.34+.48)+.12*cos(x*.68+row*.61)+.08*sin(x*1.28)
 if beacon:
  var depth: float=BEACON_DEPTHS[row]
  var texture=sin(x*2.09+row*.19)*.068+sin(x*4.47-row*.76)*.036
  return Vector3(x,(BEACON_HEIGHTS[row]*relief+smoothstep(0.0,.92,BEACON_HEIGHTS[row])*texture)*taper,-depth)
 return Vector3(x,HEIGHTS[row]*relief*taper,-DEPTHS[row])

static func mesh(beacon=false) -> ArrayMesh:
 var cached=beacon_mesh if beacon else shared_mesh
 if cached!=null:return cached
 var columns=BEACON_COLUMNS if beacon else COLUMNS
 var depths=BEACON_DEPTHS if beacon else DEPTHS
 var tool=SurfaceTool.new();tool.begin(Mesh.PRIMITIVE_TRIANGLES)
 for row in range(depths.size()-1):
  for column in range(columns):
   var a=vertex(column,row,beacon);var b=vertex(column+1,row,beacon)
   var c=vertex(column+1,row+1,beacon);var d=vertex(column,row+1,beacon)
   var paint=Color.WHITE if beacon else PAINTS[row].lerp(Color("adb1a1"),.15*(.5+.5*sin(column*1.67+row*.6)))
   face(tool,a,b,c,paint)
   face(tool,a,c,d,paint if beacon else paint.darkened(.025))
 cached=tool.commit()
 if beacon:beacon_mesh=cached
 else:shared_mesh=cached
 return cached

static func weathered_courses() -> ArrayMesh:
 if weathered_mesh!=null:return weathered_mesh
 var arrays=mesh().surface_get_arrays(0)
 var vertices: PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
 var normals: PackedVector3Array=arrays[Mesh.ARRAY_NORMAL]
 var shared_normals={}
 for index in vertices.size():
  var site=vertices[index]
  shared_normals[site]=shared_normals.get(site,Vector3.ZERO)+normals[index]
 # Share the light across triangles while retaining the angles of the stone layers.
 for index in vertices.size():
  var normal: Vector3=shared_normals[vertices[index]].normalized()
  normals[index]=normals[index].lerp(normal,.68).normalized()
 arrays[Mesh.ARRAY_NORMAL]=normals
 weathered_mesh=ArrayMesh.new()
 weathered_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
 return weathered_mesh

static func face(tool: SurfaceTool,a: Vector3,b: Vector3,c: Vector3,paint: Color):
 var normal=(b-a).cross(c-a).normalized()
 for point in [a,c,b]:
  tool.set_normal(normal);tool.set_color(paint)
  tool.add_vertex(point)

static func build(parent: Node3D,origin: Vector3,size: Vector3,beacon=false) -> MeshInstance3D:
 var slope=MeshInstance3D.new();slope.name="PassEscarpment"
 slope.mesh=mesh(beacon);slope.material_override=stone_paint()
 if beacon:slope.set_meta("basalt_shelves",true)
 slope.position=origin;slope.scale=size
 slope.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 # The whole slope is already one surface and can keep its shared geometry.
 slope.set_meta("static_batch",true)
 parent.add_child(slope)
 return slope

static func stone_paint() -> StandardMaterial3D:
 if shared_material==null:
  shared_material=StandardMaterial3D.new()
  shared_material.vertex_color_use_as_albedo=true
  shared_material.vertex_color_is_srgb=true
  shared_material.roughness=.97
 return shared_material

static func slate_finish(atlas: Texture2D,frost=false) -> ShaderMaterial:
 if slate_material==null:
  slate_material=ShaderMaterial.new()
  slate_material.shader=preload("res://assets/shaders/pass-slate.gdshader")
  slate_material.set_shader_parameter("slate_atlas",atlas)
 if not frost:return slate_material
 if frost_material==null:
  frost_material=slate_material.duplicate() as ShaderMaterial
  frost_material.set_shader_parameter("frost_dusting",true)
 return frost_material

static func add_talus(parent: Node3D,origin: Vector3,paint: Material=null):
 if talus_mesh==null:
  var tool=SurfaceTool.new();tool.begin(Mesh.PRIMITIVE_TRIANGLES)
  for index in TALUS_STONES.size():
   var stone=TALUS_STONES[index]
   var points=RockForms.mesh(index%3).surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
   var dimensions=Vector3(stone.z,stone.w,stone.z*(.59+.10*(index%3)))
   var rotation=Basis(Vector3.UP,sin(index*1.94)*.85)
   var transform=Transform3D(rotation*Basis.from_scale(dimensions),Vector3(stone.x,-.08,stone.y))
   var color=PAINTS[index%PAINTS.size()]
   for corner in range(0,points.size(),3):
    var tint=color.darkened(.016*float(posmod(index+corner*7,5)))
    face(tool,transform*points[corner],transform*points[corner+2],transform*points[corner+1],tint)
  talus_mesh=tool.commit()
 var deposit=MeshInstance3D.new();deposit.name="PassTalus"
 deposit.mesh=talus_mesh;deposit.material_override=paint if paint!=null else stone_paint()
 deposit.position=origin;deposit.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 deposit.set_meta("static_batch",true);parent.add_child(deposit)

static func height_at(slope: MeshInstance3D,position: Vector3) -> float:
 var beacon=bool(slope.get_meta("basalt_shelves",false))
 var columns=BEACON_COLUMNS if beacon else COLUMNS
 var depths=BEACON_DEPTHS if beacon else DEPTHS
 var local=slope.transform.affine_inverse()*position
 var column_fraction=(local.x/WIDTH+.5)*columns
 var depth=-local.z
 if column_fraction<=0 or column_fraction>=columns or depth<=0 or depth>=depths[-1]:
  return slope.position.y
 var column=floori(column_fraction)
 var row=0
 while depth>depths[row+1]:row+=1
 var u=column_fraction-column
 var v=inverse_lerp(depths[row],depths[row+1],depth)
 var a=vertex(column,row,beacon).y;var c=vertex(column+1,row+1,beacon).y
 # Use the same diagonal as the mesh so trees sit on its faces.
 var height: float
 if u>=v:height=a*(1-u)+vertex(column+1,row,beacon).y*(u-v)+c*v
 else:height=a*(1-v)+c*u+vertex(column,row+1,beacon).y*(v-u)
 return slope.position.y+height*slope.scale.y

static func has_approaches(level: Dictionary) -> bool:
 return level.get("environment","")=="mountain" and level.get("field_setting","standard")=="standard"

static func add_board_cliffs(parent: Node3D,cliffs: Dictionary,board: Vector2i,atlas: Texture2D,frost: bool):
 if cliffs.is_empty():return
 var key=str(board)+str(cliffs.keys())
 if not cliff_meshes.has(key):
  if cliff_meshes.size()>=6:cliff_meshes.clear()
  cliff_meshes[key]=board_cliff_mesh(continue_cliffs(cliffs,board))
 var bank=MeshInstance3D.new();bank.name="WindscarCliffs"
 bank.mesh=cliff_meshes[key];bank.material_override=cliff_finish(atlas,frost)
 bank.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 bank.set_meta("static_batch",true)
 parent.add_child(bank)

static func cliff_finish(atlas: Texture2D,frost: bool) -> ShaderMaterial:
 if not cliff_finishes.has(frost):
  var finish=slate_finish(atlas,frost).duplicate() as ShaderMaterial
  finish.set_shader_parameter("ravine_weathering",true)
  finish.set_shader_parameter("frost_cover",.56)
  cliff_finishes[frost]=finish
 return cliff_finishes[frost]

static func continue_cliffs(cliffs: Dictionary,board: Vector2i) -> Dictionary:
 var crest=cliffs.duplicate()
 var field=Rect2i(Vector2i.ZERO,board)
 var last=board-Vector2i.ONE
 # Continue blocked ridges into the valley. Open border cells still feed into the approaches.
 for y in range(0,board.y+CLIFF_MARGIN):
  for x in range(-CLIFF_MARGIN,board.x+CLIFF_MARGIN):
   var cell=Vector2i(x,y)
   if field.has_point(cell):continue
   var edge=cell.clamp(Vector2i.ZERO,last)
   if not cliffs.has(edge):continue
   var reach=4.1+1.6*sin(edge.x*.56+edge.y*.24)+1.15*cos(edge.x*.33-edge.y*.47)
   if Vector2(cell-edge).length()<=reach:crest[cell]=true
 return crest

static func board_cliff_mesh(cliffs: Dictionary) -> ArrayMesh:
 var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES);surface.set_smooth_group(0)
 var vertices={}
 for cell in cliffs:
  for row in CLIFF_DETAIL:
   for column in CLIFF_DETAIL:
    var first=Vector2i(cell)*CLIFF_DETAIL+Vector2i(column,row)
    for corner in CLIFF_CORNERS:
     var key=first+corner
     if not vertices.has(key):vertices[key]=board_cliff_vertex(cliffs,key)
     var point: Vector3=vertices[key]
     var mineral=.5+.5*sin(point.x*.67+point.z*.29)*cos(point.z*.44)
     surface.set_color(CLIFF_SHALE.lerp(CLIFF_LICHEN,mineral*.64))
     surface.add_vertex(point)
 surface.generate_normals();surface.index()
 return surface.commit()

static func board_cliff_vertex(cliffs: Dictionary,sample: Vector2i) -> Vector3:
 var site=Vector2(sample)/CLIFF_DETAIL-Vector2.ONE*.5
 var containing=Vector2i(floori(site.x+.5),floori(site.y+.5))
 var border=1.35
 for y in range(-2,3):
  for x in range(-2,3):
   var cell=containing+Vector2i(x,y)
   if cliffs.has(cell):continue
   var gap=((site-Vector2(cell)).abs()-Vector2.ONE*.5).max(Vector2.ZERO)
   border=minf(border,gap.length())
 # The cliff meets ground at playable edges while enclosed stone forms broad shelves.
 var layer=site.x*.71+site.y*.27+sin(site.y*.40)*.76
 var toe=.10+.075*sin(layer*2.15+site.y*.53)
 var shoulder=smoothstep(toe,.46+.12*cos(layer*1.71),border)
 var depth=smoothstep(.36,1.35,border)
 var fold=.14*sin(site.x*.55+site.y*.36)+.08*cos(site.x*.20-site.y*.62)
 var course=.13*sin(layer*1.72)+.085*sin(layer*6.1+site.y*.29)
 var elevation=-.035+shoulder*(.69+fold+course)+depth*(.43+fold)
 return Vector3(site.x,elevation,site.y)

static func approach_distance(point: Vector2,board: Vector2i) -> float:
 var outside=Vector2(-.5,-.5)-point
 outside=outside.max(point-Vector2(board)+Vector2(.5,.5))
 return maxf(outside.x,outside.y)

static func exit_track(point: Vector2,exit_row: float) -> float:
 if point.x>=-.5:return 0.0
 var distance=-point.x-.5
 var bend=exit_row+sin(distance*.36)*1.25+distance*.19
 return (1.0-smoothstep(.32,1.28,absf(point.y-bend)))*smoothstep(0.0,.92,distance)

static func approach_height(point: Vector2,board: Vector2i,exit_row: float) -> float:
 var distance=approach_distance(point,board)
 var rim=smoothstep(0.0,3.9,distance)*(1.0-smoothstep(7.0,APPROACH_DEPTH,distance))
 var shelves=.50+.27*sin(point.x*.51+point.y*.24)+.15*cos(point.y*.76-point.x*.14)
 var south=point.y>board.y-.5
 var rise=(.54 if south else 1.15)*shelves+.09*sin(point.x*1.29+point.y*.89)
 return lerpf(-.022,-.155,smoothstep(6.0,APPROACH_DEPTH,distance))+rim*rise*(1.0-.91*exit_track(point,exit_row))

static func add_approaches(parent: Node3D,board: Vector2i,exit_row: int,paint: Material):
 var key=Vector3i(board.x,board.y,exit_row)
 if not approach_meshes.has(key):
  var inner=Rect2(Vector2(-.5,-.5),Vector2(board))
  var outer=inner.grow(APPROACH_DEPTH)
  var areas=[
   Rect2(outer.position,Vector2(APPROACH_DEPTH,outer.size.y)),
   Rect2(Vector2(inner.end.x,outer.position.y),Vector2(APPROACH_DEPTH,outer.size.y)),
   Rect2(Vector2(inner.position.x,outer.position.y),Vector2(inner.size.x,APPROACH_DEPTH)),
   Rect2(Vector2(inner.position.x,inner.end.y),Vector2(inner.size.x,APPROACH_DEPTH)),
  ]
  var meshes: Array[ArrayMesh]=[]
  for area in areas:
   var columns=int(area.size.x)
   var rows=int(area.size.y)
   var vertices=PackedVector3Array()
   var uv=PackedVector2Array()
   for row in rows+1:
    for column in columns+1:
     var point=area.position+Vector2(column,row)
     vertices.append(Vector3(point.x,approach_height(point,board,exit_row),point.y))
     uv.append(point)
   meshes.append(Banks.grid_mesh(vertices,uv,columns,rows))
  if approach_meshes.size()>=6:approach_meshes.clear()
  approach_meshes[key]=meshes
 var approaches=Node3D.new()
 approaches.name="PassApproaches"
 parent.add_child(approaches)
 for source in approach_meshes[key]:
  var slope=MeshInstance3D.new()
  slope.mesh=source
  slope.material_override=paint
  slope.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  slope.set_meta("static_batch",true)
  approaches.add_child(slope)

static func arena_scree(scenery,parent: Node3D,center: Vector3):
 var paint=scenery.ground_material(1)
 for cluster in [-10.5,7.5]:
  for index in 8:
   var x=cluster+float(index-3)*1.19+.32*sin(index*2.58)
   var depth=-8.5-.91*cos(index*.66)-.52*sin(index*2.31)
   var radius=.28+.95*pow(.5+.5*sin(index*1.47+cluster),1.35)
   var rock=scenery.boulder(parent,center+Vector3(x,radius*.11,depth),radius,paint)
   rock.name="WindscarScree_%s_%d"%["West" if cluster<0 else "East",index]
   rock.scale=Vector3(radius*1.30,radius*.39,radius*.77)
   rock.rotation=Vector3(.12*sin(index*1.19),index*.70,.14*cos(index*1.84))

static func arena_horizon(scenery,parent: Node3D,center: Vector3,frost=false):
 var paint=ShaderMaterial.new()
 paint.shader=preload("res://assets/shaders/arena-panorama.gdshader")
 var skyline=preload("res://assets/art/windscar-storm.webp") if frost else preload("res://assets/art/windscar-saddle.webp")
 paint.set_shader_parameter("skyline",skyline)
 paint.set_shader_parameter("horizon",.61)
 paint.set_shader_parameter("vertical_span",.82)
 paint.set_shader_parameter("panorama_offset",.105)
 scenery.painted_horizon(parent,center,paint,48.0,56.0,-7.8).name="WindscarSaddle"

static func at_ravine(level: Dictionary,midpoint: Vector2) -> bool:
 if not has_approaches(level):return false
 for site in level.get("site_scenes",[]):
  if site.id=="ravine_waylamp":return midpoint.y>=site.position[1]-1.5
 return false

static func ravine_cliff_mesh() -> ArrayMesh:
 if ravine_mesh!=null:return ravine_mesh
 var surface=SurfaceTool.new()
 surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 for column in range(RAVINE_COLUMNS):
  for ledge in range(RAVINE_STRATA.size()-1):
   var a=ravine_point(column,ledge)
   var b=ravine_point(column+1,ledge)
   var c=ravine_point(column+1,ledge+1)
   var d=ravine_point(column,ledge+1)
   var variation=.5+.5*sin(column*.31+ledge*1.41)
   var color=PAINTS[(ledge+2)%PAINTS.size()].lerp(Color("777164"),variation*.51)
   var damp=smoothstep(.25,1.0,sin(column*.51+ledge*.27))
   color=color.lerp(Color("4d575b"),damp*.28)
   face(surface,a,b,c,color)
   face(surface,a,c,d,color.darkened(.033))
 ravine_mesh=surface.commit()
 return ravine_mesh

static func ravine_point(column: int,ledge: int) -> Vector3:
 var x=(float(column)/RAVINE_COLUMNS-.5)*WIDTH
 var layer: Vector2=RAVINE_STRATA[ledge]
 # The lower track looks out through a notch between close slate shoulders.
 var notch=exp(-pow((x+2.1)/4.8,2.0))
 var taper=smoothstep(0.0,5.5,WIDTH*.5-absf(x))
 var crown=(4.85-3.25*notch+.40*cos(x*.62)+.24*sin(x*1.29))*taper
 var fault=sin(x*.37+ledge*.47)*.34+sin(x*1.24+ledge*.19)*.25
 var split=smoothstep(.05,.94,layer.x)*(sin(x*1.62+ledge*.32)*.14+cos(x*3.96+ledge*.78)*.045)
 return Vector3(x+layer.x*.26*sin(ledge*.85+x*.45),maxf(-.11,layer.x*crown+split-.08),layer.y+fault)

static func arena_ravine(scenery,parent: Node3D,center: Vector3,frost=false):
 var origin=center+Vector3(0,0,-7.3)
 if ravine_material==null:
  ravine_material=slate_finish(scenery.atlas).duplicate() as ShaderMaterial
  ravine_material.set_shader_parameter("ravine_weathering",true)
 if frost and ravine_frost_material==null:
  ravine_frost_material=ravine_material.duplicate() as ShaderMaterial
  ravine_frost_material.set_shader_parameter("frost_dusting",true)
 var paint=ravine_frost_material if frost else ravine_material
 var cliff=scenery.mesh(parent,ravine_cliff_mesh(),origin,Vector3.ONE,paint)
 cliff.name="WindscarRavineWall"
 cliff.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 cliff.set_meta("static_batch",true)
 for column in [12,19,49,56,61]:
  var shelf=ravine_point(column,RAVINE_CREST)
  var base=origin+shelf+Vector3(0,-.12,-.22)
  scenery.battle_tree(parent,base,column*13,1.75+.15*(column%3),"mountain",frost)
 add_talus(parent,origin+Vector3(.62,.11,.70),ravine_material)
