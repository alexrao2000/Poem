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
  "grain_yard":grain_yard(scenery,parent,board)
  "print_room":preload("res://scripts/charter_workrooms.gd").archive_map(scenery,parent,board)
  "night_beacon":
   var signals=game.info().get("site_scenes",[]).filter(func(site):return site.get("signal_light",false))
   if signals.is_empty():shutter_lamp(scenery,parent,game,Vector2i(board.x-1,board.y/2),true)
   for site in signals:
    shutter_lamp(scenery,parent,game,Vector2i(site.position[0],site.position[1]),not game.Fog.active(game) or game.site_scene_token(site) in game.story_seen)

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

static func shutter_lamp(scenery,parent,game,station: Vector2i,lit: bool):
 var lamp=Node3D.new();lamp.name="ShutterLamp";parent.add_child(lamp)
 lamp.position=Vector3(station.x+.37,preload("res://scripts/map_surface.gd").height_for(game.terrain(station)),station.y-.33)
 scenery.cylinder(lamp,Vector3.UP*.08,.16,.19,Color("797a76"),.16)
 scenery.cylinder(lamp,Vector3.UP*.39,.64,.045,OAK)
 var paint=StandardMaterial3D.new();paint.albedo_color=Color("ffbf60") if lit else Color("644b37")
 paint.emission_enabled=lit;paint.emission=Color("ffae4f");paint.emission_energy_multiplier=1.1
 var pane=scenery.cylinder(lamp,Vector3.UP*.84,.23,.095,Color.WHITE)
 pane.material_override=paint
 for x in [-.10,.10]:
  scenery.block(lamp,Vector3(x,.84,0),Vector3(.027,.26,.18),IRON)
 scenery.cylinder(lamp,Vector3.UP*.72,.04,.14,IRON)
 scenery.cylinder(lamp,Vector3.UP*.99,.10,.14,IRON,.055)
 if not lit:return
 var glow=OmniLight3D.new();lamp.add_child(glow);glow.position.y=1.1
 glow.light_color=Color("ffad62");glow.light_energy=1.8;glow.omni_range=2.5

static func exit_signs(scenery,parent,game,board: Vector2i):
 for gate in game.info().exits:
  var point=Vector2i(gate.position[0],gate.position[1])
  var outward=Vector2i.UP if point.y==0 else Vector2i.DOWN if point.y==board.y-1 else Vector2i.LEFT if point.x==0 else Vector2i.RIGHT
  var post=Node3D.new();post.name="WaysideSign";parent.add_child(post)
  post.position=Vector3(point.x,preload("res://scripts/map_surface.gd").height_for(game.terrain(point)),point.y)+Vector3(outward.x,0,outward.y)*.61
  post.rotation.y=atan2(-outward.y,outward.x)
  scenery.block(post,Vector3(0,.48,0),Vector3(.079,.96,.079),OAK)
  scenery.block(post,Vector3(.04,.76,0),Vector3(.55,.154,.066),Color("bad0bc"))
  for sign_side in [-1,1]:
   var tip=scenery.block(post,Vector3(.275,.76+sign_side*.033,0),Vector3(.17,.045,.067),Color("356052"))
   tip.rotation.z=sign_side*-.45
  scenery.block(post,Vector3(.07,.76,.037),Vector3(.29,.031,.012),Color("356052"))
  scenery.cylinder(post,Vector3.UP*.048,.095,.15,Color("999786"),.12)
