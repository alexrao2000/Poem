extends RefCounted

const MapSurface=preload("res://scripts/map_surface.gd")
const MAP_SITE=Vector3(9.26,0,2.75)
const MAP_SCALE=.65
const MAP_LANDING=Vector3(9.16,.05,2.50)
const MAP_LANDING_SCALE=.45
const BOOM_TIP=Vector3(0,2.06,-1.16)
const BRASS=Color("937142")
const REGISTER_NAMES={"toll_register":"KingsroadTollRegister","freight_orders":"KingsroadFreightRegister"}
static var ring: TorusMesh

static func register_site(game,id: String="toll_register") -> Dictionary:
 for site in game.info().get("site_scenes",[]):
  if site.id==id:return site
 return {}

static func register_context(game,midpoint: Vector2,axis: Vector2) -> Dictionary:
 var nearest=4.5*4.5
 var context={}
 for site in game.info().get("site_scenes",[]):
  if not REGISTER_NAMES.has(site.id):continue
  var offset=Vector2(site.position[0],site.position[1])-midpoint
  var distance=offset.length_squared()
  if distance>nearest:continue
  nearest=distance
  context={"id":site.id,"x":clampf(offset.dot(axis)*1.8,-4.6,4.6),"turned":game.site_scene_token(site) in game.story_seen}
 return context

static func build_map_register(scenery,parent: Node3D,game):
 for site in game.info().get("site_scenes",[]):
  if not REGISTER_NAMES.has(site.id):continue
  var tile=Vector2i(site.position[0],site.position[1])
  var place=Vector3(tile.x-.31,MapSurface.height_at(game,tile),tile.y+.27)
  build_register(scenery,parent,place,.48,game.site_scene_token(site) in game.story_seen,site.id)

static func turn_register(parent: Node3D,id: String="toll_register"):
 if not REGISTER_NAMES.has(id):return
 var semaphore=parent.get_node_or_null(REGISTER_NAMES[id]+"/TollSignal")
 if semaphore!=null:semaphore.rotation.y=PI*.5

static func build_register(scenery,parent: Node3D,site: Vector3,scale_value: float,turned: bool,id: String="toll_register"):
 var desk=Node3D.new();desk.name=REGISTER_NAMES[id];desk.position=site;desk.scale=Vector3.ONE*scale_value
 parent.add_child(desk)
 var oak=scenery.building_material(scenery.BuildingFinish.OAK)
 var planks=scenery.building_material(scenery.BuildingFinish.DECK_WOOD)
 var stone=scenery.detail_material(3)
 var paper=scenery.material(Color("ded2ad"))
 var iron=scenery.material(Color("594757"))
 for side in [-1,1]:
  scenery.block(desk,Vector3(side*.40,.10,.03),Vector3(.20,.22,.61),stone)
  scenery.block(desk,Vector3(side*.40,.58,.10),Vector3(.096,.96,.11),oak)
  scenery.timber_span(desk,Vector3(side*.4,.29,-.21),Vector3(side*.4,.70,.20),Vector2(.056,.061),oak)
 scenery.block(desk,Vector3(0,.89,0),Vector3(1.03,.08,.57),planks)
 scenery.block(desk,Vector3(0,.953,-.083),Vector3(.54,.035,.33),iron).name="RegisterCover"
 for side in [-1,1]:
  var page=scenery.block(desk,Vector3(side*.13,.975,-.083),Vector3(.249,.016,.307),paper)
  page.rotation.z=side*.025;page.name="RegisterPage"
  for line in 4:
   scenery.block(desk,Vector3(side*.132,.987,-.184+.06*line),Vector3(.17,.004,.011),Color("8b7156")).name="InkEntry"
 scenery.block(desk,Vector3(-.33,.965,.11),Vector3(.16,.03,.17),Color("6d3540")).name="WaferStamp"
 if id=="freight_orders":
  var slate=scenery.block(desk,Vector3(.35,.958,.07),Vector3(.26,.042,.34),Color("465765"))
  slate.rotation.y=-.17;slate.name="FreightSlate"
  scenery.block(desk,Vector3(.35,.985,.02),Vector3(.16,.008,.022),Color("d7ba83")).name="TallyScratch"
 var post=Vector3(.51,0,.21)
 scenery.block(desk,post+Vector3.UP*1.01,Vector3(.11,1.89,.11),oak)
 var semaphore=Node3D.new();semaphore.name="TollSignal";semaphore.position=post+Vector3.UP*1.77
 semaphore.rotation.y=PI*.5 if turned else 0.0;desk.add_child(semaphore)
 scenery.block(semaphore,Vector3(-.29,0,0),Vector3(.69,.093,.068),iron)
 scenery.block(semaphore,Vector3(-.61,-.018,0),Vector3(.22,.19,.049),BRASS).name="BrassSignal"
 scenery.cylinder(semaphore,Vector3.ZERO,.075,.11,Color("785a39")).name="SignalCollar"

static func build(scenery,parent: Node3D,site: Vector3,size: float,yaw: float,label="KingsroadCargoHoist"):
 var hoist=Node3D.new();hoist.name=label
 hoist.position=site;hoist.scale=Vector3.ONE*size;hoist.rotation.y=yaw
 parent.add_child(hoist)
 var stone=scenery.detail_material(3)
 var oak=scenery.building_material(scenery.BuildingFinish.DECK_WOOD)
 var iron=scenery.material(Color("494a43"))
 var brass=scenery.material(BRASS)
 scenery.block(hoist,Vector3(0,.076,0),Vector3(.60,.18,.62),stone).name="HoistFooting"
 scenery.block(hoist,Vector3(0,.196,0),Vector3(.51,.09,.53),Color("a6a392")).name="HoistCap"
 scenery.block(hoist,Vector3(0,1.093,0),Vector3(.27,1.72,.26),oak).name="HoistMast"
 for y in [.31,1.72]:
  scenery.block(hoist,Vector3(0,y,0),Vector3(.29,.095,.28),iron).name="HoistCollar"
 scenery.timber_span(hoist,Vector3(0,1.88,.12),BOOM_TIP,Vector2(.183,.177),oak).name="HoistArm"
 scenery.timber_span(hoist,Vector3(0,.87,-.09),Vector3(0,2.00,-.94),Vector2(.106,.10),oak).name="HoistBrace"
 var wheel_center=Vector3(-.224,1.255,.040)
 var axle=scenery.cylinder(hoist,Vector3(-.156,wheel_center.y,wheel_center.z),.17,.082,Color("494a43"))
 axle.rotation.z=PI*.5;axle.name="HoistAxle"
 var rim=scenery.mesh(hoist,ring_shape(),wheel_center,Vector3(.295,.105,.295),brass)
 rim.rotation.z=PI*.5;rim.name="HoistHandwheel"
 for direction in [Vector3.UP,Vector3.BACK]:
  scenery.timber_span(hoist,wheel_center-direction*.249,wheel_center+direction*.249,Vector2(.050,.049),oak).name="HoistSpoke"
 var grip=scenery.cylinder(hoist,wheel_center+Vector3(-.078,.189,.174),.16,.047,Color("654934"),.043)
 grip.rotation.z=PI*.5;grip.name="HoistGrip"
 var pulley_center=BOOM_TIP-Vector3.UP*.114
 var pulley=scenery.cylinder(hoist,pulley_center,.232,.103,Color("494a43"))
 pulley.rotation.z=PI*.5;pulley.name="HoistPulley"
 for index in 9:
  var link=scenery.mesh(hoist,ring_shape(),pulley_center-Vector3.UP*(.119+index*.091),Vector3(.040,.031,.067),iron)
  link.rotation=Vector3(PI*.5,0.0 if index%2==0 else PI*.5,0)
  link.name="HoistChainLink"
 var eye=scenery.mesh(hoist,ring_shape(),pulley_center-Vector3.UP*.916,Vector3(.079,.055,.107),brass)
 eye.rotation.x=PI*.5;eye.name="HoistEye"

static func build_landing(scenery,parent: Node3D,bank: Vector3,size: float):
 var landing=Node3D.new();landing.name="KingsroadCargoLanding"
 landing.position=bank;landing.scale=Vector3.ONE*size
 parent.add_child(landing)
 var deck=scenery.building_material(scenery.BuildingFinish.DECK_WOOD)
 var oak=scenery.building_material(scenery.BuildingFinish.OAK)
 for column in range(-3,4):
  var end=-.76+(.018 if column%2 else 0.0)
  var length=.40-end
  scenery.block(landing,Vector3(column*.204,.142,.40-length*.5),Vector3(.192,.096,length),deck).name="LandingPlank"
 for x in [-.47,.47]:
  scenery.block(landing,Vector3(x,.056,-.169),Vector3(.14,.105,1.09),oak).name="LandingStringer"
  scenery.block(landing,Vector3(x,-.171,-.595),Vector3(.145,.51,.145),oak).name="LandingPile"
 for z in [-.594,.19]:
  scenery.block(landing,Vector3(0,.073,z),Vector3(1.39,.064,.13),oak).name="LandingJoist"
 scenery.block(landing,Vector3(0,-.025,-.595),Vector3(1.23,.12,.17),oak).name="LandingCrossbeam"

static func ring_shape() -> TorusMesh:
 if ring==null:
  ring=TorusMesh.new();ring.inner_radius=.74;ring.outer_radius=1.0;ring.rings=16;ring.ring_segments=6
 return ring
