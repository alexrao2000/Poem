extends RefCounted
const DISTRICT=preload("res://assets/art/kiln-district.webp")
const MASONRY=[Color("785847"),Color("865f4d"),Color("926957"),Color("865e4b"),Color("9e7963")]
const OAK=Color("655544")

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
