extends RefCounted
const DISTRICT=preload("res://assets/art/kiln-district.webp")
const MASONRY=[Color("785847"),Color("865f4d"),Color("926957"),Color("865e4b"),Color("9e7963")]
const OAK=Color("655544")
const Fortification=preload("res://scripts/fortification.gd")
const Surface=preload("res://scripts/map_surface.gd")
const RiverBank=preload("res://scripts/river_bank.gd")
const CartWheel=preload("res://scripts/cart_wheel.gd")
const OVEN_PROFILE=[Vector2(1.34,.06),Vector2(1.44,1.06),Vector2(1.51,1.65),
 Vector2(1.31,2.39),Vector2(.97,3.02),Vector2(.59,3.67),Vector2(.58,4.04),
 Vector2(.69,4.04),Vector2(.69,4.19),Vector2(.44,4.19),Vector2(.43,3.66)]
static var oven_shell: ArrayMesh

static func delivery_points(game) -> Array[Vector2i]:
 var result: Array[Vector2i]=[]
 for scene in game.info().get("site_scenes",[]):
  if not scene.get("stop_reserve","").is_empty():result.append(Vector2i(scene.position[0],scene.position[1]))
 return result

static func delivery_desk(scenery,parent,position: Vector3,scale_value=1.0):
 var desk=Node3D.new()
 desk.name="DeliveryBook";desk.position=position;desk.scale=Vector3.ONE*scale_value
 parent.add_child(desk)
 var leg_stain=Color("58463a")
 for x in [-.20,.20]:
  for z in [-.12,.12]:
   scenery.block(desk,Vector3(x,.22,z),Vector3(.067,.44,.067),leg_stain)
  scenery.block(desk,Vector3(x,.18,0),Vector3(.048,.056,.27),OAK)
 scenery.block(desk,Vector3(0,.435,0),Vector3(.51,.072,.34),OAK)
 scenery.block(desk,Vector3(.01,.486,-.025),Vector3(.29,.03,.215),Color("514a62"))
 for side in [-1,1]:
  var leaf=scenery.block(desk,Vector3(.01+side*.068,.506,-.025),Vector3(.134,.019,.194),Color("eddbaf"))
  leaf.rotation.z=side*.075
  for line in 3:
   scenery.block(leaf,Vector3(0,.012,.047-line*.035),Vector3(.085,.003,.007),Color("a68a6f"))
 scenery.block(desk,Vector3(.12,.526,-.083),Vector3(.048,.004,.034),Color("587695"))

static func ground(game) -> ShaderMaterial:
 var board=game.board_size();var lanes=Image.create(board.x,board.y,false,Image.FORMAT_L8)
 for y in board.y:
  for x in board.x:
   if game.terrain(Vector2i(x,y)) in ["p","="]:lanes.set_pixel(x,y,Color.WHITE)
 var paint=ShaderMaterial.new();paint.shader=preload("res://assets/shaders/kiln-yard.gdshader")
 paint.set_shader_parameter("district",DISTRICT);paint.set_shader_parameter("board_size",Vector2(board))
 paint.set_shader_parameter("roads",ImageTexture.create_from_image(lanes))
 return paint

static func brick_stack(scenery,parent,game,cell: Vector2i):
 var point=Vector3(cell.x,0,cell.y)
 var pallet=Node3D.new();pallet.name="DryingBricks";parent.add_child(pallet);pallet.position=point
 var connected=game.terrain(cell+Vector2i.UP)=="#" or game.terrain(cell+Vector2i.DOWN)=="#"
 pallet.rotation.y=PI/2 if connected else 0.0
 for x in [-.40,.40]:scenery.block(pallet,Vector3(x,.042,0),Vector3(.09,.08,.73),OAK)
 var seed=cell.x*7+cell.y*13
 for row in 4:
  var count=3 if row%2==0 else 4
  for n in count:
   var full=.305;var length=full
   if count==4 and n in [0,3]:length=full*.5
   var x=-.467+length*.5+n*(full+.008)
   if count==4 and n>0:x-=full*.5
   for side in 2:
    scenery.block(pallet,Vector3(x,.125+row*.125,-.144+side*.29),Vector3(length,.118,.279),MASONRY[posmod(seed+row*2+n+side,5)])
 if seed%3==0:
  scenery.block(pallet,Vector3(0,.572,0),Vector3(.96,.035,.16),OAK)
  scenery.block(pallet,Vector3(-.29,.606,0),Vector3(.22,.035,.17),Color("b89a76"))

static func yardside(scenery,parent,board: Vector2i):
 # Leave the center and entrances open. Larger painted structures already
 # occupy the grounds beyond the playable boundary.
 for n in 2:
  var position=Vector3(2.3+n*2.0,-.01,board.y+.27)
  scenery.cart(parent,position)
 for n in 3:
  scenery.barrel(parent,Vector3(board.x+.08+n*.40,-.04,board.y*.68+posmod(n,2)*.23),.64)

static func arena_brick_stacks(scenery,parent: Node3D):
 for pile in 3:
  for layer in 3:
   for column in 3:
    var offset=Vector3(-6.4+pile*1.57+column*.45+(layer%2)*.12,.116+layer*.222,-4.0-pile*.39)
    var brick=scenery.block(parent,offset,Vector3(.43,.215,.45),MASONRY[posmod(pile+layer+column,5)])
    brick.rotation.y=(posmod(pile*3+layer+column,5)-2)*.021

static func brick_handcart(scenery,parent: Node3D,at: Vector3):
 var cart=Node3D.new()
 cart.name="KilnBrickHandcart";parent.add_child(cart);cart.position=at;cart.rotation.y=-.42
 var oak=scenery.building_material(scenery.BuildingFinish.OAK)
 var iron=scenery.material(Color("494440"))
 for n in 5:
  scenery.block(cart,Vector3(0,.38,(n-2)*.244),Vector3(.91,.070,.232),oak).name="DeckBoard"
 var wheel_scale=1.31
 var axle_height=.251*wheel_scale
 scenery.block(cart,Vector3(0,axle_height,.10),Vector3(1.18,.065,.065),oak).name="Axle"
 for side in [-1,1]:
  var wheel=scenery.mesh(cart,CartWheel.mesh(),Vector3(side*.55,axle_height,.10),Vector3.ONE*wheel_scale,CartWheel.material())
  wheel.name="SpokedWheel";wheel.rotation.z=PI/2
  var hub=scenery.cylinder(cart,Vector3(side*.603,axle_height,.10),.10,.082,OAK)
  hub.name="WheelHub";hub.rotation.z=PI/2
  scenery.block(cart,Vector3(side*.663,axle_height,.10),Vector3(.022,.092,.021),iron).name="AxlePin"
  for depth in [-.51,.51]:scenery.block(cart,Vector3(side*.442,.555,depth),Vector3(.074,.40,.076),oak).name="RailPost"
  for height in [.48,.67]:
   scenery.block(cart,Vector3(side*.446,height,0),Vector3(.053,.084,1.21),oak).name="SideRail"
  scenery.timber_span(cart,Vector3(side*.26,.34,-.41),Vector3(side*.39,.46,1.43),Vector2(.062,.070),oak).name="Drawshaft"
 scenery.block(cart,Vector3(0,.50,-.575),Vector3(.88,.14,.051),oak).name="Tailboard"
 scenery.timber_span(cart,Vector3(0,.38,.52),Vector3(0,.025,.73),Vector2(.078,.064),oak).name="ParkingLeg"
 for layer in 2:
  for row in [-1,1]:
   for column in [-1,0,1]:
    var brick=scenery.block(cart,Vector3(column*.221+(layer-.5)*.029,.471+layer*.111,row*.157-.062),
     Vector3(.210,.108,.282),MASONRY[posmod(column+2*row+layer,5)])
    brick.name="LoadBrick";brick.rotation.y=row*(column+layer)*.037

# A broad crest holds the archer and their shadow. The ash slopes back
# to the yard before reaching the cart, brick stacks and oven foundations.
static func bank_height(side: float,x: float,z: float=0.0) -> float:
 var distance=side*x
 var crest=smoothstep(.3,2.5,distance)*(1.0-smoothstep(6.6,9.0,distance))
 return Surface.RIDGE_HEIGHT*crest*(1.0-smoothstep(2.5,3.9,absf(z)))

static func loading_floor(scenery,room: Node3D,side: float,paint: Material):
 var columns=[-30.0,-9.0,-7.8,-6.6,-2.5,-1.4,-.3,.3,1.4,2.5,6.6,7.8,9.0,30.0]
 var rows=[-30.0,-3.9,-3.2,-2.5,2.5,3.2,3.9,30.0]
 var vertices=PackedVector3Array()
 var uv=PackedVector2Array()
 for z in rows:
  for x in columns:
   vertices.append(Vector3(x,bank_height(side,x,z),z))
   uv.append(Vector2(x,z))
 var floor=RiverBank.grid_mesh(vertices,uv,columns.size()-1,rows.size()-1)
 scenery.mesh(room,floor,Vector3(0,-.015,0),Vector3.ONE,paint).name="WorkroomFloor"

static func loading_ovens(scenery,parent):
 var trees=[
  [Vector3(-13.4,0,-12.5),7,2.45],[Vector3(-9.8,0,-14.0),19,2.9],
  [Vector3(-1.6,0,-14.5),31,2.5],[Vector3(1.9,0,-15.1),43,2.9],
  [Vector3(8.9,0,-14.7),53,2.4],[Vector3(12.9,0,-12.2),65,2.8],
 ]
 scenery.arena_grove(parent,trees,"village")
 for position in [Vector3(-15.8,-.015,-14.0),Vector3(-6.8,-.015,-17.0),Vector3(5.0,-.015,-17.9),Vector3(14.8,-.015,-13.3)]:
  scenery.house(parent,position,1.35,-1,true)
 var brick=Fortification.wall_paint(Color("a26e56"))
 var coping=Fortification.wall_paint(Color("a4876b"))
 var soot=scenery.material(Color("372e2d"))
 for position in [Vector3(-11.1,0,-7.5),Vector3(-3.8,0,-10.2),Vector3(4.1,0,-10.9),Vector3(11.5,0,-7.7)]:
  var oven=Node3D.new();oven.name="BottleKiln";parent.add_child(oven,true)
  oven.position=position;oven.rotation.y=-position.x*.022
  scenery.mesh(oven,bottle_shell(),Vector3.ZERO,Vector3.ONE,brick).name="FiredBrickShell"
  scenery.block(oven,Vector3(0,.035,0),Vector3(3.1,.11,2.96),coping).name="StonePlinth"
  for sign_value in [-1,1]:
   scenery.block(oven,Vector3(sign_value*.52,.31,1.40),Vector3(.20,.60,.43),brick).name="FireboxJamb"
  scenery.arch_span(oven,Vector3(0,.60,1.41),.46,.19,.51).material_override=brick
  scenery.block(oven,Vector3(0,.47,.88),Vector3(.97,.91,.14),soot).name="FireboxRecess"
  for x in [-.30,0.0,.30]:
   scenery.block(oven,Vector3(x,.26,1.57),Vector3(.039,.40,.036),Color("524b46")).name="StokeGrate"
  scenery.block(oven,Vector3(0,.34,1.59),Vector3(.83,.043,.035),Color("524b46"))
 for side in [-1,1]:
  scenery.block(parent,Vector3(side*14.6,.57,-3.3),Vector3(.46,1.17,8.1),brick).name="YardWall"
  scenery.block(parent,Vector3(side*14.6,1.17,-3.3),Vector3(.65,.14,8.2),coping).name="YardCoping"

static func bottle_shell() -> ArrayMesh:
 if oven_shell!=null:return oven_shell
 const RING_SEGMENTS=36
 var mesh=SurfaceTool.new();mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
 for course in range(OVEN_PROFILE.size()-1):
  var low: Vector2=OVEN_PROFILE[course];var high: Vector2=OVEN_PROFILE[course+1]
  for segment in RING_SEGMENTS:
   # Leave room for the stoke door in the base course.
   if course==0 and (segment<2 or segment>=RING_SEGMENTS-2):continue
   var angle=TAU*segment/RING_SEGMENTS;var after=TAU*(segment+1)/RING_SEGMENTS
   var direction=Vector3(sin(angle),0,cos(angle));var next=Vector3(sin(after),0,cos(after))
   var a=direction*low.x+Vector3.UP*low.y;var b=next*low.x+Vector3.UP*low.y
   var c=next*high.x+Vector3.UP*high.y;var d=direction*high.x+Vector3.UP*high.y
   var normal=(b-a).cross(c-a).normalized()
   for corner in [a,c,b,a,d,c]:
    mesh.set_normal(normal);mesh.add_vertex(corner)
 oven_shell=mesh.commit()
 return oven_shell
