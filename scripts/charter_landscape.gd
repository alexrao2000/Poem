extends RefCounted
## Chapter scenery follows board edges. Buildings stay off the movement grid.
const OAK=Color("71523c")
const IRON=Color("495962")
const BRICK=Color("a06246")
const ASH=Color("403d35")

static func build(scenery,parent,game):
 var board=game.board_size()
 if game.Evac.active(game):exit_signs(scenery,parent,game,board)
 match game.info().get("field_setting",""):
  "canal":canal(scenery,parent,game,board)
  "grain_yard":preload("res://scripts/kiln_yard.gd").yardside(scenery,parent,board)
  "print_room":preload("res://scripts/charter_workrooms.gd").archive_map(scenery,parent,board)
  "night_beacon":preload("res://scripts/night_signal.gd").map(scenery,parent,game)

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

static func exit_signs(scenery,parent,game,board: Vector2i):
 for gate in game.info().exits:
  var point=Vector2i(gate.position[0],gate.position[1])
  var outward=Vector2i.UP if point.y==0 else Vector2i.DOWN if point.y==board.y-1 else Vector2i.LEFT if point.x==0 else Vector2i.RIGHT
  var post=Node3D.new();post.name="WaysideSign";parent.add_child(post)
  post.position=Vector3(point.x,preload("res://scripts/map_surface.gd").height_at(game,point),point.y)+Vector3(outward.x,0,outward.y)*.61
  post.rotation.y=atan2(-outward.y,outward.x)
  scenery.block(post,Vector3(0,.48,0),Vector3(.079,.96,.079),OAK)
  scenery.block(post,Vector3(.04,.76,0),Vector3(.55,.154,.066),Color("bad0bc"))
  for sign_side in [-1,1]:
   var tip=scenery.block(post,Vector3(.275,.76+sign_side*.033,0),Vector3(.17,.045,.067),Color("356052"))
   tip.rotation.z=sign_side*-.45
  scenery.block(post,Vector3(.07,.76,.037),Vector3(.29,.031,.012),Color("356052"))
  scenery.cylinder(post,Vector3.UP*.048,.095,.15,Color("999786"),.12)
