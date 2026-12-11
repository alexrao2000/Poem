extends RefCounted
## Two council landings and the petitioners' passage share map and duel scenery.

const SETTING="charter_steps"
const MapSurface=preload("res://scripts/map_surface.gd")
const Fortification=preload("res://scripts/fortification.gd")
const ArenaRidges=preload("res://scripts/arena_ridges.gd")
const WindCloth=preload("res://scripts/wind_cloth.gd")
const Architecture=preload("res://scripts/architecture.gd")
const Market=preload("res://scripts/cinderford_market.gd")
const OAK=Color("5a4437")
const IRON=Color("41494c")
const BRASS=Color("b0985e")
const SLATE=Color("535f6b")
const LOWER=Color("647749")
const UPPER=Color("5a728c")
const WARD=Color("694858")
const OPEN_ANGLE=1.48
const LEAVES=["GateLeafLeft","GateLeafRight"]
const REGISTRY_ROOF_ROWS=[-.82,-.58,-.34,-.10,.21]
static var registry_canvas: ArrayMesh

static func passages(game) -> Dictionary:
 var gates={}
 for site in game.info().get("site_scenes",[]):
  if not site.has("opens_tile"):continue
  var tile=Vector2i(site.opens_tile[0],site.opens_tile[1])
  if game.info().map[tile.y][tile.x]!="#":continue
  var control=Vector2i(site.position[0],site.position[1])
  var direction=Vector2(control-tile).normalized()
  var opened=game.site_scene_token(site) in game.story_seen
  gates[tile]={"id":site.id,"opened":opened,"yaw":atan2(direction.x,direction.y)}
 return gates

static func map_hall(scenery,parent: Node3D,game):
 var upper=game.objective_position()
 var at=Vector3(upper.x,MapSurface.height_at(game,upper),upper.y-.99)
 council_hall(scenery,parent,at,.33,0.0)
 for site in game.info().get("site_scenes",[]):
  if not site.get("refill_tonics",false):continue
  var tile=Vector2i(site.position[0],site.position[1])
  petition_bench(scenery,parent,Vector3(tile.x-.24,MapSurface.height_at(game,tile),tile.y-.28),.39,true)
 var roll=watch_roll(game.info())
 if not roll.is_empty():
  var site=Vector2i(roll.position[0],roll.position[1])
  registry(scenery,parent,Vector3(site.x-.21,MapSurface.height_at(game,site),site.y-.28),.51,game.site_scene_token(roll) in game.story_seen)
 var shelter=procession_shelter(game.info())
 if shelter.x>=0:
  reader_shelter(scenery,parent,Vector3(shelter.x+.23,MapSurface.height_at(game,shelter),shelter.y-.28),.55)
 map_streets(scenery,parent,game.board_size())

static func procession_shelter(level: Dictionary) -> Vector2i:
 for site in level.get("site_scenes",[]):
  if site.id=="procession_reader" and site.has("escort"):
   return Vector2i(site.escort.shelter[0],site.escort.shelter[1])
 return Vector2i(-1,-1)

static func procession_wall(scenery,parent: Node3D,at: Vector3):
 var segment=Node3D.new();segment.name="ProcessionCourtWall";parent.add_child(segment,true)
 segment.position=at;segment.rotation.y=PI*.5
 gate_wing(scenery,segment,Vector3.ZERO,1.0,.72)
 var stone=Fortification.wall_paint(Color("999383"))
 scenery.block(segment,Vector3(.29,.42,.035),Vector3(.17,.82,.78),stone)

static func reader_shelter(scenery,parent: Node3D,at: Vector3,size: float):
 var shelter=Node3D.new();shelter.name="ProcessionReadersPorch";parent.add_child(shelter)
 shelter.position=at;shelter.scale=Vector3.ONE*size;shelter.rotation.y=-.19
 var stone=Fortification.wall_paint(Color("a49b84"))
 var oak=scenery.building_material(scenery.BuildingFinish.OAK)
 scenery.block(shelter,Vector3(0,.10,0),Vector3(2.02,.19,1.26),stone).name="ReaderStoop"
 scenery.block(shelter,Vector3(0,.86,-.58),Vector3(1.95,1.58,.16),stone)
 for x in [-.86,.86]:
  scenery.block(shelter,Vector3(x,.86,.39),Vector3(.17,1.55,.17),stone)
  scenery.timber_span(shelter,Vector3(x,1.20,.39),Vector3(x*.62,1.67,.39),Vector2(.086,.085),oak)
 var canopy=scenery.block(shelter,Vector3(0,1.78,0),Vector3(2.14,.11,1.45),SLATE)
 canopy.rotation.x=.18
 petition_bench(scenery,shelter,Vector3(-.18,.19,-.14),1.27,false)
 cloth(shelter,Vector3(.76,1.18,.44),Vector2(.37,.26),LOWER,-.12)

static func watch_roll(level: Dictionary) -> Dictionary:
 for site in level.get("site_scenes",[]):
  if site.id=="east_watch_roll" and site.has("stop_reserve"):return site
 return {}

static func refresh_registry(parent: Node3D,game,scene: Dictionary):
 if scene.id!="east_watch_roll":return
 var seal=parent.get_node_or_null("EastWatchRegistry/TownSeal")
 if seal!=null:seal.visible=game.site_scene_token(scene) in game.story_seen

static func registry(scenery,parent: Node3D,at: Vector3,size: float,signed: bool):
 var desk=Node3D.new();desk.name="EastWatchRegistry";parent.add_child(desk)
 desk.position=at;desk.scale=Vector3.ONE*size;desk.rotation.y=.13
 var stone=Fortification.wall_paint(Color("9b9689"))
 var oak=scenery.building_material(scenery.BuildingFinish.OAK)
 registry_shelter(scenery,desk,stone,oak)
 scenery.block(desk,Vector3(0,.10,0),Vector3(1.20,.20,.79),stone).name="RegistryFooting"
 for x in [-.47,.47]:scenery.block(desk,Vector3(x,.46,0),Vector3(.13,.72,.54),stone)
 scenery.block(desk,Vector3(0,.80,0),Vector3(1.25,.096,.65),oak).name="RollCounter"
 for i in 2:
  var page=scenery.block(desk,Vector3(-.25+.46*i,.866,-.04),Vector3(.38,.028,.41),Color("ebd7ad").darkened(.11*i))
  page.name="TownOrder" if i==0 else "WardOrder"
  page.rotation.y=.13-i*.27
  for n in 4:
   scenery.block(desk,Vector3(-.25+.46*i,.884,-.16+.061*n),Vector3(.215,.005,.009),IRON)
 var seal=scenery.cylinder(desk,Vector3(-.17,.903,.073),.024,.069,LOWER)
 seal.name="TownSeal";seal.visible=signed;seal.set_meta("dynamic",true)
 scenery.cylinder(desk,Vector3(.50,.913,.17),.118,.037,BRASS,.027)

static func registry_shelter(scenery,desk: Node3D,stone,oak):
 var shelter=Node3D.new();shelter.name="RegistryShelter";desk.add_child(shelter)
 for side in [-1,1]:
  var x=side*.66
  scenery.block(shelter,Vector3(x,.084,-.68),Vector3(.24,.168,.26),stone).name="PostFooting"
  scenery.block(shelter,Vector3(x,.865,-.68),Vector3(.103,1.43,.104),oak).name="OakPost"
  scenery.timber_span(shelter,Vector3(x,.99,-.68),Vector3(x,1.36,.145),Vector2(.064,.066),oak).name="CantileverBrace"
  scenery.timber_span(shelter,Vector3(x,1.63,-.78),Vector3(x,1.36,.19),Vector2(.073,.074),oak).name="Rafter"
 scenery.block(shelter,Vector3(0,1.61,-.77),Vector3(1.55,.075,.095),oak).name="BackRail"
 scenery.block(shelter,Vector3(0,1.35,.195),Vector3(1.55,.072,.088),oak).name="FrontRail"
 scenery.mesh(shelter,registry_roof(),Vector3.ZERO,Vector3.ONE,Market.paint()).name="RegistryCanvas"

static func registry_roof() -> ArrayMesh:
 if registry_canvas!=null:return registry_canvas
 var tool=SurfaceTool.new();tool.begin(Mesh.PRIMITIVE_TRIANGLES)
 for stripe in range(7):
  var left=lerpf(-.81,.81,stripe/7.0)
  var right=lerpf(-.81,.81,(stripe+1)/7.0)
  var paint=LOWER if stripe%2==0 else Color("c3b18c")
  for row in range(1,REGISTRY_ROOF_ROWS.size()):
   var back=REGISTRY_ROOF_ROWS[row-1];var front=REGISTRY_ROOF_ROWS[row]
   var high=registry_roof_height(back);var low=registry_roof_height(front)
   var corners=[Vector3(left,high,back),Vector3(right,high,back),Vector3(right,low,front),Vector3(left,low,front)]
   Architecture.quad(tool,corners,Vector3(0,front-back,high-low).normalized(),paint.darkened(.027*((row+stripe)%3)))
  var hem=[Vector3(left,1.39,.21),Vector3(right,1.39,.21),Vector3(right-.013,1.255,.231),Vector3(left+.013,1.255,.231)]
  Architecture.quad(tool,hem,Vector3(0,.021,.135).normalized(),paint.darkened(.14))
 registry_canvas=tool.commit()
 return registry_canvas

static func registry_roof_height(z: float) -> float:
 var fraction=inverse_lerp(REGISTRY_ROOF_ROWS.front(),REGISTRY_ROOF_ROWS.back(),z)
 return lerpf(1.69,1.39,fraction)-sin(fraction*PI)*.048

static func map_streets(scenery,parent: Node3D,board: Vector2i):
 var cobbles=scenery.ground_material(1,true)
 var east=board.x-.5
 scenery.ground(parent,Vector3((board.x-1)*.5,-.143,-1.72),Vector2(board.x,2.46),1,cobbles).name="NorthCouncilStreet"
 scenery.ground(parent,Vector3(east+1.20,-.143,(board.y-1)*.5),Vector2(2.40,board.y),1,cobbles).name="EastCouncilStreet"
 for column in range(0,board.x,3):
  var yaw=.14 if column%2==0 else -.12
  townhouse(scenery,parent,Vector3(column+.48,-.14,-3.13-column%2*.55),.99-column%4*.071,yaw,column)
 for row in range(1,board.y,3):
  townhouse(scenery,parent,Vector3(east+3.06,-.14,row),.90+row%4*.055,-PI*.5,row+2)
 for offset in [Vector3(-.73,-.14,.5),Vector3(-.64,-.14,board.y-1.64)]:
  scenery.barrel(parent,offset,.61)

static func townhouse(scenery,parent: Node3D,at: Vector3,scale_value: float,yaw: float,pattern: int):
 var house=Node3D.new();house.name="CouncilTownhouse";parent.add_child(house,true)
 house.position=at;house.scale=Vector3.ONE*scale_value;house.rotation.y=yaw
 scenery.house(house,Vector3.ZERO,1.0,pattern%4)

static func standard(scenery,parent: Node3D,at: Vector3,upper: bool,scale_value: float):
 var fixture=Node3D.new();fixture.name="UpperCouncilStandard" if upper else "LowerCouncilStandard"
 parent.add_child(fixture,true);fixture.position=at;fixture.scale=Vector3.ONE*scale_value
 scenery.block(fixture,Vector3(0,.052,0),Vector3(.28,.104,.25),Fortification.wall_paint(Color("948f81")))
 scenery.cylinder(fixture,Vector3(0,.66,0),1.32,.018,BRASS)
 scenery.cylinder(fixture,Vector3(0,1.335,0),.066,.032,BRASS,.016)
 cloth(fixture,Vector3(0,1.09,0),Vector2(.49,.32),UPPER if upper else LOWER,0.0)
 return fixture

static func near_standard(level: Dictionary,point: Vector2) -> bool:
 var upper=Vector2(level.objective_position[0],level.objective_position[1])
 for position in level.get("extra_standards",[]):
  if point.distance_squared_to(Vector2(position[0],position[1]))<point.distance_squared_to(upper):return false
 return true

static func bell_site(level: Dictionary) -> Dictionary:
 for site in level.get("site_scenes",[]):
  if site.id=="terrace_bell":return site
 return {}

static func arena_context(game,midpoint: Vector2,axis: Vector2) -> Dictionary:
 var context={"upper":near_standard(game.info(),midpoint)}
 var roll=watch_roll(game.info())
 if not roll.is_empty():
  var offset=Vector2(roll.position[0],roll.position[1])-midpoint
  if offset.length()<4.8:
   context.registry={"x":-5.0 if offset.dot(axis)<=0 else 5.0,"signed":game.site_scene_token(roll) in game.story_seen}
 var shelter=procession_shelter(game.info())
 if shelter.x>=0:
  var offset=Vector2(shelter)-midpoint
  if offset.length()<5.5:context.reader_porch_x=-5.0 if offset.dot(axis)<=0 else 5.0
 var nearest=3.65
 var gates=passages(game)
 for tile in gates:
  var offset=Vector2(tile)-midpoint
  if offset.length()>=nearest:continue
  nearest=offset.length()
  var passage=gates[tile].duplicate()
  passage.x=clampf(offset.dot(axis)*2.0,-3,3)
  passage.yaw=clampf(wrapf(passage.yaw+axis.angle(),-PI*.5,PI*.5),-.21,.21)
  context.gate=passage
 return context

static func arena(scenery,parent: Node3D,center: Vector3,context: Dictionary):
 var bridge=context.get("terrain","")=="="
 scenery.ground(parent,center+Vector3(0,-.07 if bridge else 0,0),Vector2(66,54),1,scenery.ground_material(1,true)).name="CouncilPaving"
 if bridge:scenery.arena_deck(parent,center)
 var layout=context.get("council",{})
 if layout.has("outer_side"):
  outer_terrace(scenery,parent,center,layout.outer_side)
  if layout.has("bell"):
   var bell=layout.bell
   terrace_bell(scenery,parent,center+Vector3(bell.x,0,-5.2),1.0,bell.cleared)
  return
 var upper=layout.get("upper",true)
 var registry_site=layout.get("registry",{})
 if not registry_site.is_empty():
  registry(scenery,parent,center+Vector3(registry_site.x,0,-5.3),1.63,registry_site.signed)
 if layout.has("reader_porch_x"):
  reader_shelter(scenery,parent,center+Vector3(layout.reader_porch_x,0,-8.0),1.53)
 var gate_info=layout.get("gate",{})
 if not gate_info.is_empty():
  var gate_x=gate_info.x*1.55
  gate(scenery,parent,center+Vector3(gate_x,0,-7.1),2.0,gate_info)
  var side=-1.0 if gate_x>=0.0 else 1.0
  gate_wing(scenery,parent,center+Vector3(gate_x+side*3.0,.0,-7.4),2.7,1.52)
  gate_wing(scenery,parent,center+Vector3(gate_x-side*3.25,.0,-7.8),3.3,1.68)
  petition_bench(scenery,parent,center+Vector3(gate_x+side*2.18,0,-6.6),1.12,gate_info.opened).name="CouncilGateBench_"+gate_info.id
  terrace(scenery,parent,center+Vector3(gate_x-side*4.5,0,-9.6),6.5,4,.20)
  council_hall(scenery,parent,center+Vector3(gate_x-side*4.5,.80,-13.8),1.16,-side*.10)
 else:
  var depth=-7.4 if upper else -9.3
  var stairs=center+Vector3(.5,0,depth)
  terrace(scenery,parent,stairs,10.3,4,.20)
  terrace(scenery,parent,stairs+Vector3(0,.80,-3.25),7.8,3,.20)
  council_hall(scenery,parent,stairs+Vector3(0,1.40,-6.80),1.48,.045)
  petition_bench(scenery,parent,center+Vector3(-4.7,0,-5.9),1.12,true)
 standard(scenery,parent,center+Vector3(5.62,.04,-5.45),upper,1.58)
 for side in [-1,1]:
  var x=side*(10.4 if side<0 else 11.3)
  gate_wing(scenery,parent,center+Vector3(x,0,-8.7),4.8,.76)
  scenery.tree(parent,center+Vector3(x+side*1.2,0,-12.7),91+side*12,"castle")
 for site in [Vector4(-12.3,-12.1,2.36,-.23),Vector4(-7.7,-18.5,2.7,.11),
  Vector4(-2.7,-23.1,2.9,-.09),Vector4(5.0,-21.2,2.62,.19),Vector4(10.0,-16.3,2.75,.18),
  Vector4(14.4,-9.4,2.32,-.38)]:
  townhouse(scenery,parent,center+Vector3(site.x,0,site.y),site.z,site.w,absi(int(site.x)))

static func terrace_bell(scenery,parent: Node3D,at: Vector3,model_scale: float,cleared: bool) -> Node3D:
 var stand=Node3D.new();stand.name="TerraceBell";parent.add_child(stand)
 stand.position=at;stand.scale=Vector3.ONE*model_scale
 var stone=Fortification.wall_paint(Color("a49b86"))
 var oak=scenery.building_material(scenery.BuildingFinish.OAK)
 scenery.block(stand,Vector3(0,.10,0),Vector3(1.62,.20,.79),stone)
 for side in [-1,1]:
  scenery.block(stand,Vector3(side*.61,.26,0),Vector3(.32,.17,.37),stone)
  scenery.block(stand,Vector3(side*.61,1.17,0),Vector3(.18,1.78,.21),oak)
  scenery.timber_span(stand,Vector3(side*.59,1.48,0),Vector3(side*.24,1.94,0),Vector2(.13,.14),oak)
  var roof=scenery.block(stand,Vector3(side*.40,2.17,0),Vector3(.93,.12,.91),SLATE)
  roof.rotation.z=-side*.28
 scenery.block(stand,Vector3(0,1.98,0),Vector3(1.48,.17,.26),oak)
 scenery.cylinder(stand,Vector3(0,1.59,0),.38,.28,BRASS,.13).name="BellCasting"
 scenery.cylinder(stand,Vector3(0,1.38,0),.062,.31,BRASS.darkened(.17))
 scenery.cylinder(stand,Vector3(0,1.32,0),.11,.065,IRON)
 scenery.timber_span(stand,Vector3(.035,1.34,.03),Vector3(.32,.43,.16),Vector2(.027,.026),scenery.material(Color("b49c74"))).name="BellRope"
 for open in [false,true]:
  var pennant=Node3D.new();pennant.name="OpenSignal" if open else "WardSignal";stand.add_child(pennant)
  scenery.block(pennant,Vector3(.59,.76,.13),Vector3(.28,.60,.025),LOWER if open else WARD)
  var bars=3 if open else 1
  for index in bars:
   scenery.block(pennant,Vector3(.59,.76+(index-(bars-1)*.5)*.10,.149),Vector3(.143,.024,.013),Color("e6d3a1"))
  pennant.visible=open==cleared
 return stand

static func outer_terrace(scenery,parent: Node3D,center: Vector3,toward_town: float):
 var terrace_group=Node3D.new();terrace_group.name="CouncilOuterTerrace"
 terrace_group.position=center;parent.add_child(terrace_group)
 var stair_x=toward_town*5.8
 terrace(scenery,terrace_group,Vector3(stair_x,0,-7.3),5.9,5,.20)
 terrace(scenery,terrace_group,Vector3(stair_x,1.0,-10.9),4.65,3,.19)
 council_hall(scenery,terrace_group,Vector3(stair_x,1.57,-15.4),1.05,toward_town*.15)
 var wall_x=-toward_town*3.1
 gate_wing(scenery,terrace_group,Vector3(wall_x,0,-8.2),10.0,1.09)
 gate_wing(scenery,terrace_group,Vector3(wall_x-toward_town*4.12,0,-10.2),2.28,1.16)
 var masonry=Fortification.wall_paint(Color("9a9485"))
 for i in 4:
  var x=wall_x+(-3.86+i*2.55)
  scenery.block(terrace_group,Vector3(x,.73,-7.84),Vector3(.42,1.46,.54),masonry).name="TerraceParapetPier"
  scenery.block(terrace_group,Vector3(x,1.46,-7.84),Vector3(.57,.19,.67),masonry).name="TerracePierCap"
 var tower=scenery.mesh(terrace_group,Fortification.tower(),Vector3(-toward_town*5.9,.34,-12.7),Vector3(2.04,1.73,2.04),Fortification.material())
 tower.name="OuterTerraceWatchTower"
 ArenaRidges.build(terrace_group,Vector3.ZERO,"mountain")
 standard(scenery,terrace_group,Vector3(-toward_town*3.6,.078,-6.11),true,1.38)
 for site in [Vector3(-toward_town*12.2,.65,-15.5),Vector3(-toward_town*9.6,.79,-20.1),Vector3(toward_town*1.8,.59,-24.9)]:
  townhouse(scenery,terrace_group,site,2.51,toward_town*.26,absi(roundi(site.x)))
 scenery.tree(terrace_group,Vector3(-toward_town*8.6,.15,-11.9),90,"castle")
 scenery.tree(terrace_group,Vector3(toward_town*10.49,.43,-10.55),150,"castle")
 for i in 5:
  scenery.tree(terrace_group,Vector3(-13.4+i*6.71,.19,-18.8-(i*3)%5),145+i*11,"castle")

static func gate_wing(scenery,parent: Node3D,at: Vector3,width: float,height: float):
 scenery.block(parent,at+Vector3.UP*height*.5,Vector3(width,height,.67),Fortification.wall_paint(Color("8d897c"))).name="CouncilRetainingWall"
 scenery.block(parent,at+Vector3.UP*(height+.034),Vector3(width+.10,.14,.79),Fortification.wall_paint(Color("a49b86"))).name="CouncilWallCoping"

static func terrace(scenery,parent: Node3D,nose: Vector3,width: float,count: int,rise: float):
 var stone=Fortification.wall_paint(Color("a8a18e"))
 var edge=Fortification.wall_paint(Color("b3a991"))
 var tread=.44
 for index in count:
  var height=(index+1)*rise
  var z=-index*tread
  var depth=tread+.04 if index<count-1 else 2.04
  scenery.block(parent,nose+Vector3(0,height*.5,z-(depth-tread)*.5),Vector3(width,height,depth),stone).name="CouncilStair"
  scenery.block(parent,nose+Vector3(0,height-.027,z+tread*.5-.045),Vector3(width+.07,.055,.115),edge).name="StoneNosing"
 for side in [-1,1]:
  var x=side*(width*.5+.16)
  var foot=nose+Vector3(x,.13,.23)
  var crest=nose+Vector3(x,count*rise+.13,-(count-1)*tread-.18)
  scenery.timber_span(parent,foot,crest,Vector2(.31,.30),stone).name="StairCheek"
  scenery.block(parent,crest+Vector3(0,-.06,-.67),Vector3(.31,.52,1.27),stone).name="LandingRail"

static func council_hall(scenery,parent: Node3D,at: Vector3,scale_value: float,yaw: float):
 var hall=Node3D.new();hall.name="CouncilPortico"
 parent.add_child(hall);hall.position=at;hall.scale=Vector3.ONE*scale_value;hall.rotation.y=yaw
 var stone=Fortification.wall_paint(Color("9e9687"))
 var trim=Fortification.wall_paint(Color("b4a996"))
 var oak=scenery.building_material(scenery.BuildingFinish.OAK)
 scenery.block(hall,Vector3(0,1.54,-.92),Vector3(7.31,3.08,.20),stone)
 for x in [-3.51,-1.17,1.17,3.51]:
  scenery.block(hall,Vector3(x,.10,0),Vector3(.46,.20,.57),trim).name="PorticoPlinth"
  scenery.block(hall,Vector3(x,1.11,0),Vector3(.30,1.91,.46),stone).name="PorticoPier"
  scenery.block(hall,Vector3(x,2.085,0),Vector3(.44,.18,.54),trim).name="PorticoCapital"
 for x in [-2.34,0.0,2.34]:
  scenery.arch_span(hall,Vector3(x,2.04,0),.93,.20,.42).material_override=trim
  scenery.block(hall,Vector3(x,.99,-.79),Vector3(1.44,1.98,.15),oak).name="RecessedCouncilDoor"
  scenery.block(hall,Vector3(x,1.27,-.69),Vector3(1.37,.056,.05),IRON)
  scenery.block(hall,Vector3(x,.49,-.69),Vector3(1.37,.054,.05),IRON)
  scenery.cylinder(hall,Vector3(x,1.92,-.2),.17,.085,BRASS,.04).name="CouncilLamp"
 scenery.block(hall,Vector3(0,3.40,-.30),Vector3(7.67,.38,1.66),trim).name="PorticoCornice"
 scenery.block(hall,Vector3(0,3.78,-.37),Vector3(7.30,.58,1.43),stone)
 for row in 6:
  var roof=scenery.block(hall,Vector3(0,4.03+row*.070,.49-row*.271),Vector3(7.69,.095,.305),SLATE.lightened((row%3)*.041))
  roof.rotation.x=.25;roof.name="CouncilSlateCourse"
 scenery.block(hall,Vector3(0,4.48,-.96),Vector3(7.75,.13,.22),SLATE.lightened(.11))
 cloth(hall,Vector3(2.96,3.66,.59),Vector2(1.40,.53),WARD,-PI*.5)

static func gate(scenery,parent: Node3D,at: Vector3,scale_value: float,entry: Dictionary):
 var passage=Node3D.new();passage.name="CouncilSideGate_"+entry.id
 parent.add_child(passage);passage.position=at;passage.scale=Vector3.ONE*scale_value;passage.rotation.y=entry.yaw
 passage.set_meta("gate_open",entry.opened)
 var stone=Fortification.wall_paint(Color("a19a88"))
 var oak=scenery.building_material(scenery.BuildingFinish.OAK)
 for side in [-1,1]:
  var x=side*.64
  scenery.block(passage,Vector3(x,.46,0),Vector3(.25,.92,.43),stone).name="GateJamb"
  scenery.block(passage,Vector3(x,.067,0),Vector3(.32,.134,.50),stone)
  var leaf=Node3D.new();leaf.name=LEAVES[0 if side<0 else 1];passage.add_child(leaf)
  leaf.set_meta("dynamic",true)
  leaf.position.x=side*.516
  leaf.rotation.y=side*OPEN_ANGLE if entry.opened else 0.0
  for board in 4:
   var height=1.04+board*.067
   scenery.block(leaf,Vector3(-side*(board+.5)*.126,height*.5,0),Vector3(.122,height,.070),oak)
  for y in [.23,.76]:
   scenery.block(leaf,Vector3(-side*.25,y,.045),Vector3(.50,.052,.045),IRON)
   for pin in 3:scenery.cylinder(leaf,Vector3(-side*(.08+pin*.16),y,.072),.032,.018,BRASS).rotation.x=PI*.5
 scenery.arch_span(passage,Vector3(0,.87,0),.52,.16,.42).material_override=stone
 scenery.block(passage,Vector3(0,1.59,0),Vector3(1.63,.12,.55),stone).name="GateCap"
 for link in 6:
  var chain=scenery.cylinder(passage,Vector3(.70,1.37-link*.076,.277),.066,.021,IRON)
  chain.rotation.z=(-1 if link%2 else 1)*.26
 scenery.cylinder(passage,Vector3(.70,.93,.277),.086,.032,BRASS,.020).name="WinchChainPull"
 return passage

static func passage_node(parent: Node3D,site: Dictionary) -> Node3D:
 return parent.get_node_or_null("CouncilSideGate_"+site.id)

static func swing_open(passage: Node3D):
 var motion=passage.create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
 motion.tween_property(passage.get_node(LEAVES[0]),"rotation:y",-OPEN_ANGLE,.40)
 motion.tween_property(passage.get_node(LEAVES[1]),"rotation:y",OPEN_ANGLE,.43).set_delay(.045)
 await motion.finished

static func petition_bench(scenery,parent: Node3D,at: Vector3,scale_value: float,slate_collected: bool) -> Node3D:
 var bench=Node3D.new();bench.name="PetitionBench";parent.add_child(bench,true);bench.position=at;bench.scale=Vector3.ONE*scale_value
 var oak=scenery.building_material(scenery.BuildingFinish.OAK)
 scenery.block(bench,Vector3(0,.40,0),Vector3(1.08,.081,.30),oak)
 for x in [-.42,.42]:scenery.block(bench,Vector3(x,.19,0),Vector3(.085,.38,.23),OAK)
 scenery.block(bench,Vector3(0,.15,.045),Vector3(.92,.058,.060),oak)
 if slate_collected:return bench
 var board=Node3D.new();board.name="TallySlate";bench.add_child(board)
 board.position=Vector3(.67,.31,.11);board.rotation=Vector3(-.21,0,-.105)
 scenery.block(board,Vector3.ZERO,Vector3(.36,.57,.050),OAK)
 scenery.block(board,Vector3(0,0,.028),Vector3(.32,.54,.015),SLATE.darkened(.19))
 for row in 3:
  for mark in 4:
   var tick=scenery.block(board,Vector3(-.116+mark*.047,.17-row*.163,.040),Vector3(.008,.086,.007),Color("c8c2b2"))
   tick.rotation.z=(mark-1)*.075
  scenery.block(board,Vector3(-.043,.17-row*.163,.044),Vector3(.196,.009,.007),Color("d4ccbb")).rotation.z=.39
 return bench

static func cloth(parent: Node3D,at: Vector3,extent: Vector2,tint: Color,tilt: float):
 var flag=WindCloth.new();parent.add_child(flag)
 flag.position=at;flag.rotation.z=tilt;flag.configure(extent,tint,true,at.x*.54+at.z*.42)
