extends RefCounted
## Chapter scenery follows board edges. Buildings stay off the movement grid.
const OAK=Color("71523c")
const IRON=Color("495962")
const BRICK=Color("a06246")
const ASH=Color("403d35")

static func build(scenery,parent,game):
 var board=game.board_size()
 match game.info().get("field_setting",""):
  "canal":canal(scenery,parent,game,board)
  "grain_yard":grain_yard(scenery,parent,board)

static func canal(scenery,parent,game,board: Vector2i):
 for edge in [0,board.y-1]:
  var direction=-1 if edge==0 else 1
  for x in board.x:
   if game.terrain(Vector2i(x,edge)) not in ["~","="]:continue
   var z=edge+direction*8.5
   scenery.mesh(parent,scenery.plane_shape(Vector2(1,16)),Vector3(x,-.084,z),Vector3.ONE,scenery.water_material("aqueduct"))
   for side in [-1,1]:
    scenery.block(parent,Vector3(x+side*.61,.01,z),Vector3(.24,.24,16),Color("9a9580"))
   var lock=Node3D.new();parent.add_child(lock);lock.name="RegulatingSluice";lock.position=Vector3(x,0,edge+direction*1.8)
   for side in [-1,1]:
    scenery.block(lock,Vector3(side*.63,.51,0),Vector3(.23,1.02,.32),OAK)
    scenery.block(lock,Vector3(side*.63,.12,0),Vector3(.38,.24,.54),Color("8b918a"))
   for n in 5:scenery.block(lock,Vector3(0,.07+n*.12,0),Vector3(1.08,.11,.11),OAK.lightened(n*.035))
   scenery.block(lock,Vector3(0,1.02,0),Vector3(1.47,.16,.28),IRON)
   scenery.cylinder(lock,Vector3(0,.83,0),.86,.032,Color("c2a763"))
   scenery.block(lock,Vector3(.11,1.29,0),Vector3(.36,.065,.07),IRON)
   var gauge=Vector3(x+.77,0,edge+direction*.68)
   scenery.block(parent,gauge+Vector3.UP*.48,Vector3(.11,.96,.11),Color("d8ccab"))
   for n in 5:scenery.block(parent,gauge+Vector3(0,.13+n*.15,.062),Vector3(.085,.035,.018),IRON)
 for x in range(2,board.x-1,4):
  var obstructs_channel=false
  for offset in [-1,0,1]:
   if game.terrain(Vector2i(x+offset,0)) in ["~","="]:obstructs_channel=true
  if not obstructs_channel:scenery.house(parent,Vector3(x,-.08,-1.65-(x%3)*.24),.86,x%3)
 for n in 12:
  scenery.conifer(parent,Vector3(board.x+1+(n%3)*1.15,-.14,-3+n*1.36),n+110,"forest")

static func grain_yard(scenery,parent,board: Vector2i):
 for n in 3:
  var kiln=Node3D.new();kiln.name="BrickKiln";parent.add_child(kiln)
  kiln.position=Vector3(1.5+n*3.45,-.12,-2.0)
  scenery.cylinder(kiln,Vector3.UP*.56,1.12,.94,BRICK,.85)
  scenery.cylinder(kiln,Vector3.UP*1.42,.68,.85,BRICK.darkened(.11),.37)
  scenery.cylinder(kiln,Vector3.UP*1.88,.34,.38,BRICK,.31)
  scenery.cylinder(kiln,Vector3.UP*2.065,.04,.24,ASH)
  scenery.block(kiln,Vector3(0,.34,.87),Vector3(.46,.55,.045),ASH)
  for y in [.22,.69,1.03]:scenery.cylinder(kiln,Vector3.UP*y,.07,.94-.08*y,IRON)
 for n in 2:
  scenery.house(parent,Vector3(board.x+1.34,-.12,2.2+3.45*n),1.32,n+1,true)
  for j in 3:scenery.barrel(parent,Vector3(board.x+.38,-.1,2.9+3.45*n+j*.36),.53)
 for n in 2:scenery.cart(parent,Vector3(2.7+n*3.1,-.13,board.y+.42))
