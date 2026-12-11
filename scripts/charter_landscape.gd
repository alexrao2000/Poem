extends RefCounted
## Chapter scenery follows board edges. Buildings stay off the movement grid.
const MapSurface=preload("res://scripts/map_surface.gd")
const Lantern=preload("res://scripts/trail_lanterns.gd")
const CartWheel=preload("res://scripts/cart_wheel.gd")
const PALE_WEIR_VALLEY=preload("res://assets/art/pale-weir-river-valley.webp")
const PALE_WEIR_LIGHT={"sun":"e3eaeb","energy":.65,"ambient":.60,"top":"879fa5","horizon":"b9c9c3","haze":.46}
const LOCK_SURVEY_SUFFIX="_survey_cupboard"
const OAK=Color("71523c")
const IRON=Color("495962")
const BRICK=Color("a06246")
const ASH=Color("403d35")
const FEEDER_BEAM=Vector2i(9,10)

static func painted_weir(scenery,parent: Node3D,center: Vector3):
 var paint=ShaderMaterial.new()
 paint.shader=preload("res://assets/shaders/arena-panorama.gdshader")
 paint.set_shader_parameter("skyline",PALE_WEIR_VALLEY)
 paint.set_shader_parameter("horizon",.63)
 paint.set_shader_parameter("vertical_span",.92)
 scenery.painted_horizon(parent,center,paint,34.0,56.0,-2.3).name="PaleWeirRiverValley"

static func lock_crossing_context(game,a: Vector2i,b: Vector2i,axis: Vector2,include_unopened=false) -> Dictionary:
 if a==b or a.x!=b.x:return {}
 var rows: Array[int]=[]
 for crossing in game.info().get("promised_bridges",[]):
  if not crossing.token.ends_with(LOCK_SURVEY_SUFFIX):continue
  if not include_unopened and (crossing.token in game.story_seen)!=crossing.seen:continue
  var tile=Vector2i(crossing.position[0],crossing.position[1])
  if tile.x==a.x and (include_unopened or game.terrain(tile)=="=") and tile.y not in rows:rows.append(tile.y)
 if rows.size()!=3:return {}
 rows.sort()
 var north=rows[0]
 var south=rows[2]
 if south-north!=2:return {}
 if maxi(a.y,b.y)<north or mini(a.y,b.y)>south:return {}
 if mini(a.y,b.y)<north-1 or maxi(a.y,b.y)>south+1:return {}
 var center_y=(north+south)*.5
 var midpoint=(a.y+b.y)*.5
 var open=rows.all(func(y):return game.terrain(Vector2i(a.x,y))=="=")
 return {"offset":clampf((center_y-midpoint)*axis.y*1.45,-2.3,2.3),"north_side":-signi(axis.y),"open":open}

static func lock_crossing(scenery,parent: Node3D,center: Vector3,crossing: Dictionary):
 var bridge=Node3D.new()
 bridge.name="PaleLockFootbridge" if crossing.open else "PaleLockFootings"
 bridge.position=center+Vector3(crossing.offset,0,0)
 parent.add_child(bridge)
 var masonry=scenery.detail_material(3)
 var stone=preload("res://scripts/fortification.gd")
 var wet_stone=stone.wall_paint(Color("77796b"))
 var bank_width=32.0
 var water_level=-.78
 scenery.ground(bridge,Vector3(0,water_level,-10),Vector2(17,91),0,scenery.water_material("river")).name="LockChannel"
 for side in [-1,1]:
  var inner_edge=side*6.25
  var bank_center=Vector3(inner_edge+side*bank_width*.5,-.035,-9)
  scenery.ground(bridge,bank_center,Vector2(bank_width,82),0).name="LockBank"
  # Two courses of stone along the water, with the upper coping dry.
  for row in range(-13,6):
   if side==crossing.north_side and row==-2:continue
   var z=row*1.72
   var setback=.07*cos(row*1.86)
   scenery.block(bridge,Vector3(inner_edge+side*(.19+setback),-.64,z),Vector3(.74,.40,1.69),wet_stone).name="LockRevetment"
   scenery.block(bridge,Vector3(inner_edge+side*(.29+setback),-.24,z+.31),Vector3(.85,.47,1.69),masonry).name="LockCoping"
   if absi(row)>1:
    var base=Vector3(inner_edge-side*(.40+setback),water_level+.02,z-.37)
    var rock=scenery.boulder(bridge,base,.39+(row+15)%3*.085,wet_stone)
    rock.rotation.y=row*2.39
    for stem in range(1+posmod(row,3)):
     var reeds=base+Vector3(side*(.13+stem*.09),.22,.29-stem*.25)
     scenery.ground_cover.plant(bridge,{"kind":2,"position":reeds,"height":.52+posmod(row+stem,4)*.09,"yaw":row*1.63-stem})
    var grass=Vector3(inner_edge+side*(.63+posmod(row,4)*.33),-.03,z+.58)
    scenery.ground_cover.plant(bridge,{"kind":0,"position":grass,"height":.24+posmod(row,3)*.08,"yaw":row*2.57})
  scenery.ground(bridge,Vector3(inner_edge+side*6.0,-.023,0),Vector2(12.0,3.55),1).name="LockTowpath"
 for step in range(5):
  var width=1.72-step*.33
  var side: int=crossing.north_side
  var tread=Vector3(side*(6.42-width*.5),-.74+step*.145,-3.14)
  scenery.block(bridge,tread,Vector3(width,.16,1.62),masonry).name="LockStairTread"
 for footing in [-4.4,0.0,4.4]:
  var at=Vector3(footing,0,0)
  scenery.block(bridge,at+Vector3.DOWN*.69,Vector3(1.10,.49,3.82),wet_stone).name="LockFootingBase"
  scenery.block(bridge,at+Vector3.DOWN*.37,Vector3(.91,.42,3.59),masonry).name="LockFooting"
  scenery.block(bridge,at+Vector3.DOWN*.18,Vector3(1.08,.16,3.72),masonry).name="LockFootingCap"
 if crossing.open:lock_deck(scenery,bridge)
 painted_weir(scenery,parent,center)

static func lock_deck(scenery,bridge: Node3D):
 var oak=scenery.building_material(scenery.BuildingFinish.OAK)
 var board=scenery.building_material(scenery.BuildingFinish.DECK_WOOD)
 var weathered_board: ShaderMaterial=board.duplicate()
 weathered_board.set_shader_parameter("base_color",Color("7b6c5d"))
 weathered_board.set_shader_parameter("paint_weight",.56)
 var rope=scenery.material(Color("af8d60"))
 for z in [-1.17,1.17]:
  scenery.block(bridge,Vector3(0,-.145,z),Vector3(13.1,.21,.22),oak).name="LockStringer"
 for index in range(37):
  var x=(index-18)*.36
  var paint=weathered_board if index%7 in [1,4] else board
  var plank=scenery.block(bridge,Vector3(x,-.042,cos(index*1.63)*.06),Vector3(.354,.084,3.73+(index%4)*.055),paint)
  plank.name="LockPlank";plank.rotation.y=cos(index*1.88)*.009
  for z in [-1.15,1.15]:
   scenery.block(bridge,Vector3(x,.002,z),Vector3(.043,.008,.039),IRON).name="LockPlankPeg"
 var posts=[-6.22,-4.4,0.0,4.4,6.22]
 for i in posts.size():
  var post=Vector3(posts[i],0,-1.79)
  scenery.block(bridge,post+Vector3.UP*.37,Vector3(.12,.83,.13),oak).name="LockRopePost"
  for y in [.61,.66]:
   scenery.cylinder(bridge,post+Vector3.UP*y,.028,.099,Color("af8d60")).name="LockRopeLashing"
  if i==0:continue
  var last=Vector3(posts[i-1],.64,post.z)
  var end=post+Vector3.UP*.64
  var previous=last
  for span in range(1,7):
   var fraction=span/6.0
   var point=last.lerp(end,fraction)+Vector3.DOWN*(sin(PI*fraction)*end.distance_to(last)*.052)
   scenery.timber_span(bridge,previous,point,Vector2(.033,.033),rope).name="LockRope"
   previous=point

static func build(scenery,parent,game):
 var board=game.board_size()
 if game.Evac.active(game):exit_signs(scenery,parent,game,board)
 match game.info().get("field_setting",""):
  "canal":canal(scenery,parent,game,board)
  "grain_yard":preload("res://scripts/kiln_yard.gd").yardside(scenery,parent,board)
  "print_room":preload("res://scripts/charter_workrooms.gd").archive_map(scenery,parent,game)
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
   regulating_sluice(scenery,parent,Vector3(x,0,edge+direction*1.8),1.0,-direction*1.12)
 var basin=settling_gate(game.info())
 if basin.x>=0 and game.terrain(basin+Vector2i(1,-1))=="~" and game.terrain(basin+Vector2i(2,-1))=="~":
  var at=Vector3(basin.x+1.5,-.08,basin.y-1.16)
  regulating_sluice(scenery,parent,at,1.20).name="SettlingSluice"
 var brake=brake_site(game)
 if brake.x>=0:
  var at=Vector3(brake.x-.34,MapSurface.height_at(game,brake),brake.y+.13)
  spillway_brake(scenery,parent,at,.61,PI*.5,brake_set(game))
 var shelter=lockhouse_shelter(game.info())
 if shelter.x>=0:
  var yard=shelter+Vector2i(1,-1)
  if game.terrain(yard)==".":
   lockhouse(scenery,parent,Vector3(yard.x+.12,MapSurface.height_at(game,yard),yard.y-.16),.60)
 var gauge=gauge_shelter(game.info())
 if gauge.x>=0:
  gauge_house(scenery,parent,Vector3(gauge.x+.30,MapSurface.height_at(game,gauge),gauge.y-.33),.58)
 if feeder_beam_open(game):
  var deck=Vector3(FEEDER_BEAM.x,MapSurface.height_at(game,FEEDER_BEAM),FEEDER_BEAM.y)
  feeder_beam(scenery,parent,deck,1.0)
 for x in range(2,board.x-1,4):
  var obstructs_channel=false
  for offset in [-1,0,1]:
   if game.terrain(Vector2i(x+offset,0)) in ["~","="]:obstructs_channel=true
  if not obstructs_channel:scenery.house(parent,Vector3(x,-.08,-1.65-(x%3)*.24),.86,x%3)
 for n in 12:
  scenery.conifer(parent,Vector3(board.x+1+(n%3)*1.15,-.14,-3+n*1.36),n+110,"forest")

static func settling_gate(level: Dictionary) -> Vector2i:
 for site in level.get("site_scenes",[]):
  if site.id=="settling_gate" and site.has("floodgate"):return Vector2i(site.position[0],site.position[1])
 return Vector2i(-1,-1)

static func brake_site(game) -> Vector2i:
 return game.Flood.stop_position(game.info()) if game.Flood.stop_scene(game.info())=="tail_brake" else Vector2i(-1,-1)

static func brake_set(game) -> bool:
 return game.site_scene_token({"id":"tail_brake"}) in game.story_seen

static func gauge_shelter(level: Dictionary) -> Vector2i:
 for site in level.get("site_scenes",[]):
  if site.id=="feeder_gauge_house" and site.has("escort"):
   return Vector2i(site.escort.shelter[0],site.escort.shelter[1])
 return Vector2i(-1,-1)

static func feeder_beam_open(game) -> bool:
 return gauge_shelter(game.info()).x>=0 and game.terrain(FEEDER_BEAM)=="="

static func feeder_beam(scenery,parent: Node3D,at: Vector3,scale_value: float):
 var rail=Node3D.new();rail.name="FeederBeamLashings";parent.add_child(rail)
 rail.position=at;rail.scale=Vector3.ONE*scale_value
 var hemp=scenery.material(Color("c6a571"))
 for x in [-.45,.45]:
  scenery.block(rail,Vector3(x,.22,-.36),Vector3(.075,.44,.075),OAK)
  for y in [.28,.34]:scenery.cylinder(rail,Vector3(x,y,-.36),.025,.060,Color("c6a571"))
 scenery.timber_span(rail,Vector3(-.45,.32,-.36),Vector3(0,.24,-.36),Vector2(.021,.021),hemp)
 scenery.timber_span(rail,Vector3(0,.24,-.36),Vector3(.45,.32,-.36),Vector2(.021,.021),hemp)

static func gauge_house(scenery,parent: Node3D,at: Vector3,scale_value: float):
 var house=Node3D.new();house.name="FeederGaugeHouse";parent.add_child(house)
 house.position=at;house.scale=Vector3.ONE*scale_value
 var stone=scenery.detail_material(3)
 var wood=scenery.building_material(scenery.BuildingFinish.OAK)
 var slate=scenery.material(Color("465862"))
 scenery.block(house,Vector3(0,.062,0),Vector3(1.18,.124,.82),stone)
 for x in [-.44,.44]:
  scenery.block(house,Vector3(x,.48,-.23),Vector3(.105,.83,.12),wood)
  scenery.block(house,Vector3(x,.42,.24),Vector3(.105,.73,.12),wood)
 var roof=scenery.block(house,Vector3(0,.91,-.025),Vector3(1.28,.085,.84),slate)
 roof.rotation.x=.16
 scenery.block(house,Vector3(0,.51,-.246),Vector3(.82,.52,.072),wood)
 var gauge=scenery.block(house,Vector3(-.22,.52,-.18),Vector3(.105,.51,.035),Color("ddcd9e"));gauge.name="GaugeBoard"
 for index in 6:
  var length=.053 if index%2==0 else .034
  scenery.block(house,Vector3(-.22,.31+index*.077,-.157),Vector3(length,.019,.012),ASH)
 scenery.block(house,Vector3(.23,.42,.14),Vector3(.38,.053,.31),wood)
 scenery.block(house,Vector3(.223,.46,.142),Vector3(.166,.024,.20),Color("dbcb9d"))

static func spillway_brake(scenery,parent: Node3D,at: Vector3,size: float,yaw: float,held: bool):
 var stand=Node3D.new();stand.name="SpillwayBrake";stand.set_meta("dynamic",true)
 stand.position=at;stand.scale=Vector3.ONE*size;stand.rotation.y=yaw;parent.add_child(stand)
 var stone=scenery.detail_material(3)
 var timber=scenery.building_material(scenery.BuildingFinish.OAK)
 scenery.block(stand,Vector3(0,.08,0),Vector3(1.10,.16,.70),stone).name="BrakePlinth"
 for side in [-1,1]:
  var x=side*.42
  scenery.block(stand,Vector3(x,.53,-.11),Vector3(.16,.94,.22),timber)
  scenery.block(stand,Vector3(x,.22,-.11),Vector3(.27,.27,.32),stone)
 scenery.block(stand,Vector3(0,.64,-.11),Vector3(.94,.105,.16),IRON)
 var handle=Node3D.new();handle.name="Handle";handle.position=Vector3(0,.62,.10);stand.add_child(handle)
 scenery.mesh(handle,CartWheel.mesh(),Vector3.ZERO,Vector3(1.55,1.18,1.55),CartWheel.material()).rotation.x=PI*.5
 scenery.cylinder(handle,Vector3.ZERO,.159,.088,IRON).rotation.x=PI*.5
 scenery.block(handle,Vector3(.30,.14,.083),Vector3(.22,.056,.076),IRON).rotation.z=.46
 scenery.block(handle,Vector3(.40,.19,.128),Vector3(.078,.084,.11),OAK)
 scenery.block(stand,Vector3(-.33,.46,.10),Vector3(.085,.026,.025),Color("e2d7bd")).name="ChalkMark"
 handle.rotation.z=-.75 if held else .27

static func refresh_brake(parent: Node3D,game):
 var handle=parent.get_node_or_null("SpillwayBrake/Handle")
 if handle!=null:handle.rotation.z=-.75 if brake_set(game) else .27

static func lockhouse_shelter(level: Dictionary) -> Vector2i:
 for site in level.get("site_scenes",[]):
  if site.id=="lockhouse_book" and site.has("escort"):return Vector2i(site.escort.shelter[0],site.escort.shelter[1])
 return Vector2i(-1,-1)

static func lockhouse(scenery,parent,point: Vector3,scale_value: float):
 var house=scenery.house(parent,point,scale_value,2)
 house.name="NeedleLockhouse"
 house.rotation.y=-.22
 Lantern.build(house,Vector3(-.96,0,.68),.64,.4).name="ShelterLantern"
 var bench=scenery.block(house,Vector3(.25,.24,.95),Vector3(.72,.065,.25),OAK)
 bench.name="ShelterBench"
 for x in [-.01,.51]:
  scenery.block(house,Vector3(x,.10,.95),Vector3(.06,.22,.19),OAK.darkened(.14))

static func regulating_sluice(scenery,parent,at: Vector3,size: float,gauge_depth=.12) -> Node3D:
 var lock=Node3D.new();lock.name="RegulatingSluice";parent.add_child(lock,true)
 lock.position=at;lock.scale=Vector3.ONE*size
 for side in [-1,1]:
  scenery.block(lock,Vector3(side*.63,.51,0),Vector3(.23,1.02,.32),OAK)
  scenery.block(lock,Vector3(side*.63,.12,0),Vector3(.38,.24,.54),Color("8b918a"))
 for n in 5:scenery.block(lock,Vector3(0,.07+n*.12,0),Vector3(1.08,.11,.11),OAK.lightened(n*.035))
 scenery.block(lock,Vector3(0,1.02,0),Vector3(1.47,.16,.28),IRON)
 scenery.cylinder(lock,Vector3(0,.83,0),.86,.032,Color("c2a763"))
 scenery.block(lock,Vector3(.11,1.29,0),Vector3(.36,.065,.07),IRON)
 var gauge=Vector3(.77,0,gauge_depth)
 scenery.block(lock,gauge+Vector3.UP*.48,Vector3(.11,.96,.11),Color("d8ccab")).name="WaterGauge"
 for n in 5:scenery.block(lock,gauge+Vector3(0,.13+n*.15,.062),Vector3(.085,.035,.018),IRON)
 return lock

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
