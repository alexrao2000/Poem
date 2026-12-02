extends RefCounted
## Painted long views sit behind physical props and the actors' playable floor.
const KILN=preload("res://assets/art/kiln-court.webp")
const ARCHIVE=preload("res://assets/art/drowned-archive.webp")
const KilnYard=preload("res://scripts/kiln_yard.gd")
const PAPER=Color("d6c59e")
const WOOD=Color("705842")
const FRAME=Color("4f443b")
const BRASS=Color("a99b74")
static var planks: ShaderMaterial

static func floor_material() -> ShaderMaterial:
 if planks==null:
  planks=ShaderMaterial.new();planks.shader=preload("res://assets/shaders/print-room-floor.gdshader")
 return planks

static func type_case(scenery,parent,point: Vector3,size: float):
 var shelf=Node3D.new();shelf.name="PrintersCase";parent.add_child(shelf)
 shelf.position=point;shelf.scale=Vector3.ONE*size
 scenery.block(shelf,Vector3(0,.41,0),Vector3(.85,.82,.45),FRAME)
 for row in 4:
  for col in 2:
   var x=(col-.5)*.405;var h=.12+row*.195
   scenery.block(shelf,Vector3(x,h,.238),Vector3(.389,.174,.025),WOOD.lightened(.045*posmod(row+col,3)))
   scenery.block(shelf,Vector3(x,h,.257),Vector3(.078,.027,.021),BRASS)
 scenery.block(shelf,Vector3(0,.85,0),Vector3(.92,.055,.50),WOOD)
 for stack in 2:
  scenery.block(shelf,Vector3(-.22+stack*.36,.91,-.02+.03*stack),Vector3(.25,.077,.23),PAPER.darkened(stack*.12))
  scenery.block(shelf,Vector3(-.22+stack*.36,.952,-.02+.03*stack),Vector3(.018,.008,.23),Color("995d4d"))
 return shelf

static func press(scenery,parent,point: Vector3,size: float):
 var press_body=Node3D.new();press_body.name="PrintingPress";parent.add_child(press_body)
 press_body.position=point;press_body.scale=Vector3.ONE*size
 scenery.block(press_body,Vector3(0,.14,0),Vector3(1.3,.28,.88),Color("78776d"))
 for x in [-.48,.48]:
  scenery.block(press_body,Vector3(x,.92,0),Vector3(.15,1.35,.23),FRAME)
  scenery.block(press_body,Vector3(x,.37,0),Vector3(.22,.22,.67),WOOD)
 scenery.block(press_body,Vector3(0,1.51,0),Vector3(1.19,.17,.27),WOOD)
 scenery.block(press_body,Vector3(0,.60,.17),Vector3(1.12,.12,.81),WOOD)
 scenery.block(press_body,Vector3(0,.69,.24),Vector3(.67,.033,.43),PAPER)
 scenery.block(press_body,Vector3(0,.92,.08),Vector3(.71,.12,.52),FRAME)
 scenery.cylinder(press_body,Vector3(0,1.41,.06),.89,.059,Color("473f35"))
 for n in 6:scenery.cylinder(press_body,Vector3(0,1.02+n*.073,.06),.025,.082,BRASS)
 var lever=scenery.block(press_body,Vector3(.11,1.69,.07),Vector3(.82,.049,.054),WOOD)
 lever.rotation.y=-.32
 return press_body

static func archive_map(scenery,parent,board: Vector2i):
 for x in range(1,board.x,4):
  type_case(scenery,parent,Vector3(x,-.08,-1.15),1.5)
  if x<board.x-1:type_case(scenery,parent,Vector3(x+1.23,-.08,-1.30),1.38)
 press(scenery,parent,Vector3(board.x*.54,-.08,-1.87),1.9)
 for z in range(0,board.y,3):
  var case_side=type_case(scenery,parent,Vector3(board.x+.33,-.08,z),1.32)
  case_side.rotation.y=-PI*.5

static func arena(scenery,parent,center: Vector3,setting: String,terrain: String,delivery_desk_x=INF):
 var archive=setting=="print_room"
 var room=Node3D.new();parent.add_child(room);room.name="DrownedArchive" if archive else "KilnCourt";room.position=center
 var painted=ShaderMaterial.new();painted.shader=preload("res://assets/shaders/workroom-paint.gdshader")
 painted.set_shader_parameter("painting",ARCHIVE if archive else KILN)
 painted.set_shader_parameter("archive",archive);painted.set_shader_parameter("arena_center",center)
 var surface=painted.duplicate();surface.set_shader_parameter("is_floor",true)
 scenery.ground(room,Vector3(0,-.015,0),Vector2(60,60),3,surface)
 var view=CylinderMesh.new();view.top_radius=18;view.bottom_radius=18;view.height=23;view.radial_segments=48;view.cap_top=false;view.cap_bottom=false
 var backdrop=scenery.mesh(room,view,Vector3(0,10.9,0),Vector3.ONE,painted)
 backdrop.name="PaintedLongView";backdrop.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 if archive:
  press(scenery,room,Vector3(-7.2,.01,-5.5),1.38)
  for n in 4:type_case(scenery,room,Vector3(2.7+n*1.32,0,-4.7+n*.08),1.45)
  var water=scenery.mesh(room,scenery.plane_shape(Vector2(18,.92)),Vector3(-1,.002,-4.75),Vector3.ONE,scenery.water_material("river"));water.name="FloodedAisle"
  if terrain=="=":
   for n in 17:scenery.block(room,Vector3((n-8)*.78,.008,0),Vector3(.75,.022,2.35),WOOD.lightened(.025*posmod(n,4)))
 else:
  for pile in 3:
   for row in 3:
    for n in 3:
     scenery.block(room,Vector3(-6.4+pile*1.57+n*.45+(row%2)*.12,.116+row*.222,-4.0-pile*.39),Vector3(.43,.215,.45),Color("a56a4e").darkened(.045*posmod(pile+n+row,4)))
  scenery.cart(room,Vector3(5.25,0,-4.2))
  for i in 3:scenery.barrel(room,Vector3(2.8+i*.71,0,-5.0),.76)
  if is_finite(delivery_desk_x):KilnYard.delivery_desk(scenery,room,Vector3(delivery_desk_x,0,-3.37),1.75)
