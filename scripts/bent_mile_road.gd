extends RefCounted
## A working toll road marks the opening in the wall and the wagon turnoff.

const Surface=preload("res://scripts/map_surface.gd")
const OAK=Color("725642")
const IRON=Color("4c4b45")
const LASH=Color("85483f")
const SACK=Color("b9a377")

static func gate_site(game) -> Dictionary:
 var board=game.board_size()
 for y in range(1,board.y-1):
  for x in range(1,board.x-1):
   var tile=Vector2i(x,y)
   if game.terrain(tile)!="p":continue
   for along in [Vector2i.RIGHT,Vector2i.DOWN]:
    if game.terrain(tile-along)!="#" or game.terrain(tile+along)!="#":continue
    var lane=Vector2i(-along.y,along.x)
    if [tile-lane,tile+lane].any(func(point):return game.terrain(point) in ["#","~"]):continue
    return {"tile":tile,"yaw":0.0 if along==Vector2i.RIGHT else PI*.5}
 return {}

static func east_chest(level: Dictionary) -> Vector2i:
 for site in level.get("site_scenes",[]):
  if site.id=="east_toll_chest" and site.has("chest"):return Vector2i(site.position[0],site.position[1])
 return Vector2i(-1,-1)

static func tally_board_tile(level: Dictionary) -> Vector2i:
 for site in level.get("site_scenes",[]):
  if site.id=="carters_tally_board":return Vector2i(site.position[0],site.position[1])
 return Vector2i(-1,-1)

static func map(scenery,parent: Node3D,game):
 var passage=gate_site(game)
 if not passage.is_empty():
  var point=passage.tile
  toll(scenery,parent,Vector3(point.x,Surface.height_at(game,point),point.y),.52,passage.yaw)
 var post=game.objective_position()
 var verge=Vector3(post.x+.43,Surface.height_at(game,post),post.y-1.01)
 weigh_shed(scenery,parent,verge,.73,-.12)
 wagon(scenery,parent,Vector3(post.x-.8,0,post.y+.95),.62,-PI*.5)
 for site in game.SupplyPosts.sites(game.info()):
  var tile=game.SupplyPosts.point(site)
  wagon(scenery,parent,Vector3(tile.x+.86,Surface.height_at(game,tile),tile.y+.81),.48,.22)
 var approach=game.forward_approach(game.info(),game.story_seen)
 if approach.get("token","")==game.Outcomes.token(game.chapter-1,"lockhouse_book"):
  var tile=game.Winch.point(approach.positions[0])+Vector2i.RIGHT
  carters_wicket(scenery,parent,Vector3(tile.x,Surface.height_at(game,tile),tile.y+.42))
 var chest=east_chest(game.info())
 if chest.x>=0 and game.terrain(chest+Vector2i.RIGHT)==".":
  var chest_verge=Vector3(chest.x+.87,Surface.height_at(game,chest),chest.y-.08)
  weigh_shed(scenery,parent,chest_verge,.65,.23).name="EastWeighShed"
 var tally=tally_board_tile(game.info())
 if tally.x>=0:
  var verge_position=Vector3(tally.x-.30,Surface.height_at(game,tally),tally.y-.50)
  tally_board(scenery,parent,verge_position,.72,-.20)

static func arena(scenery,parent: Node3D,center: Vector3,gate_x: float,east_x: float,tally_x: float):
 if is_finite(tally_x):
  tally_board(scenery,parent,center+Vector3(tally_x,0,-3.90),1.52,.12)
  wagon(scenery,parent,center+Vector3(-tally_x*.37,0,-5.8),1.08,.64)
  return
 if is_finite(east_x):
  weigh_shed(scenery,parent,center+Vector3(east_x,0,-3.92),1.30,-.11).name="EastWeighShed"
  wagon(scenery,parent,center+Vector3(-east_x-1.8,0,-3.86),.98,.65)
  return
 if is_finite(gate_x):
  toll(scenery,parent,center+Vector3(gate_x,0,-6.75),1.43,0.0)
  for side in [-1,1]:
   var wall=Vector3(gate_x+side*4.2,.24,-6.75)
   scenery.block(parent,center+wall,Vector3(5.1,.5,.46),scenery.detail_material(3)).name="TollWallReturn"
 weigh_shed(scenery,parent,center+Vector3(7.10,0,-8.4),1.70,-.18)
 wagon(scenery,parent,center+Vector3(-6.33,0,-5.4),1.21,-.70)

static func placement(parent: Node3D,label: String,point: Vector3,scale_value: float,yaw: float) -> Node3D:
 var root=Node3D.new();root.name=label
 root.position=point;root.scale=Vector3.ONE*scale_value;root.rotation.y=yaw
 parent.add_child(root,true)
 return root

static func carters_wicket(scenery,parent: Node3D,point: Vector3):
 var gate=placement(parent,"CartersWicket",point,.76,-.12)
 for x in [-1.18,-.50,.50,1.18]:
  scenery.block(gate,Vector3(x,.34,0),Vector3(.11,.68,.13),OAK).name="YardPost"
 for side in [-1,1]:
  for y in [.24,.49]:
   scenery.block(gate,Vector3(side*.85,y,0),Vector3(.74,.07,.072),OAK.lightened(.12)).name="YardRail"
 var leaf=placement(gate,"OpenWicket",Vector3(.50,0,0),1.0,-1.02)
 for x in [.065,.29,.52,.75]:
  scenery.block(leaf,Vector3(x,.32,0),Vector3(.085,.56,.046),OAK).name="WicketSlat"
 for y in [.16,.51]:
  scenery.block(leaf,Vector3(.41,y,.013),Vector3(.84,.059,.064),OAK.lightened(.17))
 scenery.block(leaf,Vector3(.77,.51,-.036),Vector3(.09,.15,.035),IRON).name="WicketLatch"
 var ribbon=scenery.block(leaf,Vector3(.81,.41,-.04),Vector3(.11,.27,.018),Color("57868a"))
 ribbon.name="NerisRibbon";ribbon.rotation.z=-.27

static func tally_board(scenery,parent: Node3D,point: Vector3,scale_value: float,yaw: float):
 var stand=placement(parent,"CartersTallyBoard",point,scale_value,yaw)
 for x in [-.47,.47]:
  scenery.block(stand,Vector3(x,.51,0),Vector3(.105,1.02,.12),OAK).name="LedgerPost"
 for y in [.47,.66,.85]:
  scenery.block(stand,Vector3(0,y,-.04),Vector3(1.03,.174,.095),OAK.lightened(.09)).name="LedgerPlank"
 var cap=scenery.block(stand,Vector3(0,.98,.005),Vector3(1.16,.08,.27),OAK.darkened(.18))
 cap.rotation.x=-.15
 for x in [-.136,.130]:
  var stroke=scenery.block(stand,Vector3(x,.47,.009),Vector3(.052,.126,.015),Color("e6d9b8"))
  stroke.rotation.z=-.30;stroke.name="ChalkStroke"
 for x in [-.31,-.16,0.0,.16,.31]:
  scenery.block(stand,Vector3(x,.81,.011),Vector3(.025,.073,.015),Color("dccaa4"))
 sack(scenery,stand,Vector3(-.55,0,.23),1.12,.24)

static func toll(scenery,parent: Node3D,point: Vector3,scale_value: float,yaw: float):
 var gate=placement(parent,"BentMileToll",point,scale_value,yaw)
 for x in [-.85,.85]:
  scenery.block(gate,Vector3(x,.11,0),Vector3(.32,.22,.40),scenery.detail_material(3)).name="GateFooting"
  scenery.block(gate,Vector3(x,.69,0),Vector3(.17,1.36,.20),OAK).name="GatePost"
  scenery.block(gate,Vector3(x,1.38,0),Vector3(.21,.075,.24),OAK.darkened(.14)).name="PostCap"
 var hinge=Vector3(-.77,1.15,0)
 var tip=Vector3(.85,2.49,0)
 scenery.timber_span(gate,hinge-Vector3(.31,.26,0),tip,Vector2(.14,.16),scenery.material(OAK.lightened(.09))).name="RaisedTollBoom"
 var axis=(tip-hinge).normalized()*.041
 for position in [.25,.56,.79]:
  var band=hinge.lerp(tip,position)
  scenery.timber_span(gate,band-axis,band+axis,Vector2(.154,.178),scenery.material(LASH)).name="RedLashing"
 var pin=scenery.cylinder(gate,hinge,.26,.068,IRON)
 pin.name="IronPivot";pin.rotation.x=PI*.5
 for x in [.93,1.06,1.19]:
  scenery.block(gate,Vector3(x,.48,-.03),Vector3(.105,.94,.065),OAK.lightened(.10)).name="WicketSlat"
 for y in [.28,.70]:scenery.block(gate,Vector3(1.05,y,.02),Vector3(.40,.065,.066),IRON)

static func weigh_shed(scenery,parent: Node3D,point: Vector3,scale_value: float,yaw: float):
 var shed=placement(parent,"BentMileWeighShed",point,scale_value,yaw)
 for x in [-.65,.65]:
  for z in [-.46,.39]:scenery.block(shed,Vector3(x,.61,z),Vector3(.10,1.22,.10),OAK)
 scenery.block(shed,Vector3(0,.74,-.46),Vector3(1.25,.98,.075),scenery.detail_material(3)).name="LowStoneWall"
 var roof=scenery.block(shed,Vector3(0,1.28,0),Vector3(1.56,.078,1.18),Color("566260"))
 roof.name="SlateAwning";roof.rotation.x=-.20
 for row in 5:
  var z=(row-2)*.20
  scenery.block(shed,Vector3(0,1.33+z*.2,z),Vector3(1.54,.017,.032),Color("464e4c"))
 scenery.block(shed,Vector3(-.16,.42,-.25),Vector3(1.03,.10,.42),OAK.lightened(.07)).name="WeighBench"
 var balance=Vector3(.25,1.02,.2)
 scenery.block(shed,balance,Vector3(.63,.055,.065),OAK).name="ScaleBeam"
 scenery.cylinder(shed,balance+Vector3.UP*.12,.24,.023,IRON)
 for x in [-.26,.26]:
  var scale_position=balance+Vector3(x,-.30,0)
  scenery.cylinder(shed,scale_position,.045,.105,Color("9c7f50"),.136).name="ScalePan"
  for side in [-1,1]:
   var edge=scale_position+Vector3(side*.105,.032,0)
   scenery.timber_span(shed,balance+Vector3(x,-.012,0),edge,Vector2(.009,.009),scenery.material(IRON))
 sack(scenery,shed,Vector3(-.42,.45,-.22),.8,-.13)
 return shed

static func wagon(scenery,parent: Node3D,point: Vector3,scale_value: float,yaw: float):
 var loadout=placement(parent,"FlourWagon",point,scale_value,yaw)
 var cart=scenery.cart(loadout,Vector3.ZERO)
 for z in [-.40,-.05,.30]:
  for x in [-.21,.18]:sack(scenery,cart,Vector3(x,.49,z),1.0,-.18+z*.5)

static func sack(scenery,parent: Node3D,point: Vector3,scale_value: float,lean: float):
 var tie=scenery.cylinder(parent,point+Vector3.UP*(.21*scale_value),.06*scale_value,.027*scale_value,OAK)
 tie.name="SackTie"
 var bag=scenery.cylinder(parent,point+Vector3.UP*(.103*scale_value),.23*scale_value,.147*scale_value,SACK,.100*scale_value)
 bag.name="FlourSack";bag.rotation.z=lean
