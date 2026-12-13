extends RefCounted
## The weighing office and counterseal desk share their map and arena props.

const SETTING="measures_court"
const OAK=Color("674e37")
const BRASS=Color("a89259")
const IRON=Color("495052")
const PAPER=Color("dfcfaa")
const SLATE=Color("515e69")
const Fortification=preload("res://scripts/fortification.gd")
const MapSurface=preload("res://scripts/map_surface.gd")
const FieldScenerySight=preload("res://scripts/field_scenery_sight.gd")
const WALL_OFFSETS=[Vector2i.LEFT,Vector2i(-1,-1),Vector2i(1,-1),Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN]

static func station_tiles(game) -> Dictionary:
 var level=game.info();var result={}
 var partition=[]
 for site in level.get("site_scenes",[]):
  if site.has("barrier"):partition.append(Vector2i(site.position[0],site.position[1]))
 var points=level.get("extra_standards",[]).slice(0,1)+[level.objective_position]
 for index in points.size():
  var target=Vector2i(points[index][0],points[index][1])
  for offset in WALL_OFFSETS:
   var cell=target+offset
   if not Rect2i(Vector2i.ZERO,game.board_size()).has_point(cell) or game.terrain(cell)!="#" or cell in partition or result.has(cell):continue
   result[cell]={"seals":index==points.size()-1,"yaw":atan2(-offset.x,-offset.y)}
   break
 return result

static func nearer_seal_office(level: Dictionary,point: Vector2) -> bool:
 var secondary=level.get("extra_standards",[])
 if secondary.is_empty():return true
 var seals=Vector2(level.objective_position[0],level.objective_position[1])
 var scale_site=Vector2(secondary[0][0],secondary[0][1])
 return point.distance_squared_to(seals)<=point.distance_squared_to(scale_site)

static func record_site(level: Dictionary) -> Vector2i:
 for site in level.get("site_scenes",[]):
  if site.id=="erased_roster":return Vector2i(site.position[0],site.position[1])
 return Vector2i(-1,-1)

static func delivery_site(level: Dictionary) -> Vector2i:
 for site in level.get("site_scenes",[]):
  if site.id=="yard_armory":return Vector2i(site.position[0],site.position[1])
 return Vector2i(-1,-1)

static func wicket_tile(level: Dictionary) -> Vector2i:
 for site in level.get("site_scenes",[]):
  if site.id=="clerks_wicket" and site.has("opens_tile"):return Vector2i(site.opens_tile[0],site.opens_tile[1])
 return Vector2i(-1,-1)

static func clerks_wicket(scenery,parent: Node3D,at: Vector3,opened: bool) -> Node3D:
 var wicket=Node3D.new();wicket.name="ClerksWicket";parent.add_child(wicket)
 wicket.position=at
 var stone=Fortification.wall_paint(Color("a5a295"))
 for side in [-1,1]:
  scenery.block(wicket,Vector3(0,.29,side*.46),Vector3(.63,.58,.15),stone)
  scenery.block(wicket,Vector3(0,.61,side*.46),Vector3(.68,.065,.18),stone)
 var leaf=Node3D.new();leaf.name="WicketLeaf";wicket.add_child(leaf)
 leaf.position=Vector3(0,0,.375)
 leaf.rotation.y=PI*.5 if opened else 0.0
 var paint=Color("536b61")
 for index in 6:
  scenery.block(leaf,Vector3(0,.31,-.06-index*.12),Vector3(.088,.55,.115),paint.lightened(.024*(index%3)))
 for height in [.16,.45]:scenery.block(leaf,Vector3(.05,height,-.36),Vector3(.047,.063,.72),OAK)
 if not opened:
  var cord=scenery.block(leaf,Vector3(.083,.37,-.78),Vector3(.025,.062,.28),PAPER)
  cord.rotation.x=.28
  cord.name="StampedCord"
  scenery.cylinder(leaf,Vector3(.105,.32,-.71),.026,.065,Color("a25342")).rotation.z=PI*.5
 return wicket

static func arena_wicket(scenery,parent: Node3D,point: Vector3,opened: bool):
 var gate=clerks_wicket(scenery,parent,point,opened)
 gate.rotation.y=-PI*.5
 gate.scale=Vector3.ONE*2.15
 var stone=Fortification.wall_paint(Color("a5a295"))
 var wall=Fortification.wall_paint(Color("858980"))
 for side in [-1,1]:
  var x=point.x+side*2.72
  scenery.block(parent,Vector3(x,point.y+.53,point.z),Vector3(3.49,1.06,.62),wall).name="WicketBoundary"
  scenery.block(parent,Vector3(x,point.y+1.10,point.z),Vector3(3.52,.15,.76),stone)
  scenery.block(parent,Vector3(x,point.y+.10,point.z),Vector3(3.56,.20,.74),stone)
 var threshold=scenery.block(parent,point+Vector3(0,.018,0),Vector3(1.65,.036,1.45),stone)
 threshold.name="WicketThreshold"

static func wall_alignment(game,point: Vector2i,delivery: Vector2i) -> Vector2i:
 var board=game.board_size()
 if point.x==board.x-1 or point.y==board.y-1:
  return Vector2i.DOWN if point.y<board.y-1 else Vector2i.RIGHT
 if delivery.x<0:return Vector2i.ZERO
 var divider=delivery-Vector2i(5,2)
 if point.y==divider.y and point.x<=divider.x:return Vector2i.RIGHT
 if point.x==divider.x and point.y<divider.y:return Vector2i.DOWN
 return Vector2i.ZERO

static func storeroom(scenery,parent: Node3D,point: Vector3,size: float,yaw: float):
 var room=Node3D.new();room.name="DeliveryStoreroom";parent.add_child(room,true)
 room.position=point;room.scale=Vector3.ONE*size;room.rotation.y=yaw
 var stone=Fortification.wall_paint(Color("9c9786"))
 var sill=scenery.building_material(scenery.BuildingFinish.OAK)
 scenery.block(room,Vector3(0,.10,0),Vector3(2.26,.20,1.57),stone)
 scenery.block(room,Vector3(0,.92,-.68),Vector3(2.20,1.74,.24),stone)
 for side in [-1,1]:
  scenery.block(room,Vector3(side*.99,.92,0),Vector3(.24,1.74,1.36),stone)
  scenery.block(room,Vector3(side*.50,.92,-.06),Vector3(.96,1.54,.18),sill).name="StoreDoor"
  for height in [.43,1.34]:
   scenery.block(room,Vector3(side*.48,height,.048),Vector3(.83,.063,.029),IRON)
  scenery.cylinder(room,Vector3(side*.14,.98,.10),.046,.058,BRASS,.045).rotation.x=PI*.5
 scenery.block(room,Vector3(0,1.82,0),Vector3(2.32,.22,1.44),stone)
 for index in 5:
  var depth=(index-2)*.34
  var course=scenery.block(room,Vector3(0,2.00-depth*.16,depth),Vector3(2.48,.085,.35),SLATE.lightened(.034*((index*3)%4)))
  course.rotation.x=.16
 var delivery=scenery.block(room,Vector3(.63,.23,.51),Vector3(.64,.42,.43),sill)
 delivery.name="SealedDelivery";delivery.rotation.y=-.12
 scenery.block(delivery,Vector3(0,0,.216),Vector3(.16,.12,.014),PAPER)

static func map_records(scenery,parent: Node3D,game):
 var site=record_site(game.info())
 if site.x<0:return
 var at=Vector3(site.x-.25,MapSurface.height_at(game,site),site.y-.18)
 copying_desk(scenery,parent,at,.56,-.25)

static func stair_site(level: Dictionary) -> Vector2i:
 var exit=level.get("commander_withdrawal",{}).get("exit",[])
 return Vector2i(exit[0],exit[1]) if exit.size()==2 else Vector2i(-1,-1)

static func map_stair(scenery,parent: Node3D,game):
 var tile=stair_site(game.info())
 if tile.x<0:return
 var outward=MapSurface.edge_step(tile,game.board_size())
 records_stair(scenery,parent,Vector3(tile.x,MapSurface.height_at(game,tile),tile.y),.84,atan2(-outward.x,-outward.y))

static func records_stair(scenery,parent: Node3D,at: Vector3,size: float,yaw: float):
 var stair=Node3D.new();stair.name="RecordsStair";parent.add_child(stair)
 stair.position=at;stair.scale=Vector3.ONE*size;stair.rotation.y=yaw
 var stone=Fortification.wall_paint(Color("8f9185"))
 var limestone=Fortification.wall_paint(Color("b0a895"))
 var sight=parent.get_meta(FieldScenerySight.FIELD_META,false)
 if sight:stone=sight.paint(stone);limestone=sight.paint(limestone)
 for step in 5:
  var top=.045+step*.13
  var z=-.53-step*.30
  scenery.block(stair,Vector3(0,(top-.10)*.5,z),Vector3(1.20,top+.10,.302),stone).name="StoneRiser%d"%step
  scenery.block(stair,Vector3(0,top-.019,z),Vector3(1.24,.038,.306),limestone).name="StoneTread%d"%step
 scenery.block(stair,Vector3(0,.236,-2.04),Vector3(1.24,.658,.35),stone).name="StairLanding"
 for side in [-1,1]:
  scenery.block(stair,Vector3(side*.59,.94,-2.00),Vector3(.22,.76,.36),stone)
  scenery.block(stair,Vector3(side*.59,1.31,-2.00),Vector3(.27,.085,.43),limestone)
  scenery.block(stair,Vector3(side*.67,.13,-.85),Vector3(.16,.29,.22),stone)
  scenery.timber_span(stair,Vector3(side*.67,.27,-.78),Vector3(side*.67,.77,-2.00),Vector2(.15,.11),limestone)
 var arch=scenery.arch_span(stair,Vector3(0,1.32,-2.00),.48,.18,.32)
 arch.name="StairArch";arch.material_override=limestone

static func border_wall(scenery,parent: Node3D,at: Vector3,vertical: bool):
 var course=Node3D.new();course.name="SealYardBoundary";parent.add_child(course,true)
 course.position=at
 if vertical:course.rotation.y=PI*.5
 var stone=Fortification.wall_paint(Color("898b81"))
 var cap=Fortification.wall_paint(Color("a5a295"))
 scenery.block(course,Vector3(0,.28,0),Vector3(1,.56,.56),stone)
 scenery.block(course,Vector3(0,.066,0),Vector3(1,.132,.67),cap)
 scenery.block(course,Vector3(0,.59,0),Vector3(1,.062,.63),cap)
 scenery.block(course,Vector3(.29,.32,.06),Vector3(.17,.64,.64),stone)
 scenery.block(course,Vector3(.29,.662,.06),Vector3(.22,.061,.69),cap)

static func copying_desk(scenery,parent: Node3D,at: Vector3,size: float,yaw: float):
 var desk=Node3D.new();desk.name="WatchListDesk";parent.add_child(desk)
 desk.position=at;desk.scale=Vector3.ONE*size;desk.rotation.y=yaw
 var oak=scenery.building_material(scenery.BuildingFinish.OAK)
 for x in [-.48,.48]:
  for z in [-.24,.24]:scenery.block(desk,Vector3(x,.38,z),Vector3(.087,.76,.092),oak)
  scenery.block(desk,Vector3(x,.25,0),Vector3(.069,.083,.48),oak)
 scenery.block(desk,Vector3(0,.74,0),Vector3(1.14,.14,.64),oak)
 scenery.block(desk,Vector3(0,.37,-.23),Vector3(.98,.071,.10),oak)
 var pad=scenery.block(desk,Vector3(-.19,.827,.027),Vector3(.43,.029,.41),PAPER.darkened(.13))
 pad.name="WatchList";pad.rotation.y=.093
 for i in 6:
  var x=-.28 if i in [1,4] else -.19
  scenery.block(desk,Vector3(x,.844,-.117+i*.053),Vector3(.17 if i in [1,4] else .34,.005,.014),IRON)
 scenery.cylinder(desk,Vector3(.36,.85,-.11),.071,.057,IRON,.045).name="Inkpot"
 for i in 3:
  var roll=scenery.cylinder(desk,Vector3(.31+.023*i,.842,.021+i*.079),.212,.025,PAPER.darkened(i*.07))
  roll.rotation.z=PI*.5
  scenery.cylinder(desk,roll.position+Vector3(.015,0,0),.024,.029,BRASS).rotation.z=PI*.5

static func office(scenery,parent: Node3D,point: Vector3,size: float,yaw: float,seals: bool):
 var building=Node3D.new();building.name="CountersealOffice" if seals else "WeighingOffice"
 building.position=point;building.scale=Vector3.ONE*size;building.rotation.y=yaw;parent.add_child(building,true)
 var stone=Fortification.wall_paint(Color("989784") if seals else Color("9e9d90"))
 scenery.block(building,Vector3(0,.10,0),Vector3(2.57,.20,1.88),stone).name="Footing"
 for side in [-1,1]:
  var x=side*1.15
  scenery.block(building,Vector3(x,.94,-.13),Vector3(.21,1.87,1.58),stone)
  scenery.block(building,Vector3(x,1.18,.76),Vector3(.15,2.00,.19),OAK)
  scenery.timber_span(building,Vector3(x,1.43,.76),Vector3(x-side*.34,1.99,.76),Vector2(.12,.10),scenery.material(OAK))
 scenery.block(building,Vector3(0,.98,-.85),Vector3(2.48,1.96,.22),stone)
 scenery.block(building,Vector3(0,2.01,.70),Vector3(2.57,.16,.17),OAK)
 var roof=scenery.block(building,Vector3(0,2.22,0),Vector3(2.84,.12,2.12),SLATE)
 roof.name="CobbledSlateAwning";roof.rotation.x=.19
 for row in 6:
  var z=(row-2.5)*.33
  for column in 8:
   var x=(column-3.5)*.34+(row%2-.5)*.07
   var tint=SLATE.lightened(.023*((row*11+column*7)%5))
   var tile=scenery.block(building,Vector3(x,2.294-z*.192,z),Vector3(.331,.031,.322),tint)
   tile.rotation.x=.19
 if seals:
  scenery.block(building,Vector3(0,2.73,-.62),Vector3(2.39,1.16,.83),stone).name="SealChamber"
  scenery.block(building,Vector3(0,3.34,-.61),Vector3(2.63,.15,1.10),SLATE).name="SealChamberRoof"
  scenery.block(building,Vector3(0,2.79,-.197),Vector3(.42,.41,.03),IRON).name="UpperGrate"
  for x in [-.115,0,.115]:scenery.block(building,Vector3(x,2.79,-.177),Vector3(.033,.40,.028),stone)
  counterseals(scenery,building,stone)
 else:weighing_scale(scenery,building)

static func counterseals(scenery,building: Node3D,stone: Material):
 scenery.block(building,Vector3(0,.49,.56),Vector3(2.10,.96,.42),stone).name="CounterBase"
 scenery.block(building,Vector3(0,1.02,.57),Vector3(2.22,.12,.58),OAK).name="CounterSill"
 for x in [-.84,-.42,0,.42,.84]:
  scenery.block(building,Vector3(x,1.54,-.12),Vector3(.042,.92,.05),IRON)
 scenery.block(building,Vector3(0,1.68,-.12),Vector3(1.85,.06,.058),IRON)
 for side in [-1,1]:
  var page=scenery.block(building,Vector3(-.37+side*.20,1.10,.58),Vector3(.395,.045,.38),PAPER)
  page.name="LedgerPage";page.rotation.z=side*.089
 for i in 3:
  var x=.29+i*.21
  scenery.cylinder(building,Vector3(x,1.106,.56),.065,.076,BRASS)
  scenery.cylinder(building,Vector3(x,1.19,.56),.10,.036,OAK,.051).name="Counterseal"

static func weighing_scale(scenery,building: Node3D):
 scenery.block(building,Vector3(-.18,.26,.28),Vector3(1.67,.15,1.13),OAK).name="WeighPlatform"
 scenery.block(building,Vector3(-.18,.91,.27),Vector3(.14,1.51,.19),OAK)
 scenery.block(building,Vector3(-.18,1.58,.32),Vector3(1.42,.086,.09),BRASS).name="ScaleBeam"
 scenery.cylinder(building,Vector3(-.18,1.64,.32),.16,.074,BRASS,.039)
 for side in [-1,1]:
  var beam=Vector3(-.18+.57*side,1.58,.33)
  var pan=beam-Vector3.UP*.55
  scenery.cylinder(building,pan,.065,.155,BRASS,.202).name="ScalePan"
  for turn in 3:
   var tip=Vector2.from_angle(turn*TAU/3.0)*.178
   var rim=pan+Vector3(tip.x,.035,tip.y)
   scenery.timber_span(building,beam,rim,Vector2(.014,.014),scenery.material(IRON))
 for i in 3:
  scenery.cylinder(building,Vector3(.78,.38,.57-i*.20),.09,.088-i*.015,BRASS,.071-i*.013).name="StandardWeight"

static func arena(scenery,parent: Node3D,center: Vector3,context: Dictionary):
 var bridge=context.get("terrain","")=="="
 scenery.ground(parent,center+Vector3(0,-.06 if bridge else 0,0),Vector2(72,66),3,scenery.ground_material(3,true)).name="MeasuresPaving"
 if bridge:scenery.arena_deck(parent,center)
 var near_seals=context.get("near_counterseals",false)
 var south_court=context.get("measures_south_court",false)
 var delivery_yard=context.get("measures_delivery_yard",false)
 var wicket=context.get("measures_wicket",{})
 var scale_distance=-10.1 if south_court else -8.4 if near_seals else -5.7
 var seal_distance=-9.1 if south_court or not near_seals else -5.7
 if delivery_yard:
  storeroom(scenery,parent,center+Vector3(-6.1,0,-6.9),1.80,.16)
  storeroom(scenery,parent,center+Vector3(6.5,0,-8.7),2.21,-.19)
 else:
  office(scenery,parent,center+Vector3(-5.1,0,scale_distance),1.55,-.15,false)
  office(scenery,parent,center+Vector3(5.7,0,seal_distance),1.66,.18,true)
 if not wicket.is_empty():
  arena_wicket(scenery,parent,center+Vector3(wicket.x,0,-5.3),wicket.open)
 if context.has("measures_stair_x"):
  records_stair(scenery,parent,center+Vector3(context.measures_stair_x,0,-5.7),1.55,.12)
 if south_court and not delivery_yard:
  var desk=Vector3(-2.4,0,-5.8) if wicket.is_empty() else Vector3(-3.6,0,-8.3)
  copying_desk(scenery,parent,center+desk,1.57,.12)
  var storage=preload("res://scripts/charter_workrooms.gd")
  for x in [-10.8,8.6,10.3]:
   storage.type_case(scenery,parent,center+Vector3(x,0,-10.4),1.46)
 var stone=Fortification.wall_paint(Color("8c8e83"))
 for end in [-1,1]:
  var x=end*12.8+1.16
  scenery.block(parent,center+Vector3(x,.79,-13.5),Vector3(24.0,1.58,.70),stone).name="MarketBoundary"
  scenery.block(parent,center+Vector3(x,1.64,-13.5),Vector3(24.10,.16,.86),stone)
  for offset in [3.6,8.4,14.8]:
   scenery.block(parent,center+Vector3(1.16+end*offset,.87,-13.18),Vector3(.54,1.74,.66),stone)
 var arch=scenery.arch_span(parent,center+Vector3(1.16,1.58,-13.5),.84,.25,.77)
 arch.name="YardPassage";arch.material_override=stone
 for side in [-1,1]:
  scenery.house(parent,center+Vector3(side*6.8,0,-18.7+side*1.4),2.16,1 if side<0 else 0)
 scenery.house(parent,center+Vector3(1.9,0,-24.6),1.98,2)
 var trees=[]
 for index in 8:
  var x=-18.0+index*5.4
  trees.append([center+Vector3(x,0,-20.3-float((index*3)%5)*1.3),39+index*41,2.4+(index%3)*.23])
 scenery.arena_grove(parent,trees,"village")
