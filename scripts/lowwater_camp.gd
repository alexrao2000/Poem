extends RefCounted
## Floodwater follows the authored shoreline. The same rescue gear marks the
## landing on the tactical board and in the close-up battle.

const RiverBank=preload("res://scripts/river_bank.gd")
const Boat=preload("res://scripts/harbor_boat.gd")
const Wood=preload("res://scripts/barrel_visuals.gd")
const Lantern=preload("res://scripts/trail_lanterns.gd")
const Canvas=Color("ad8b53")
const Linen=Color("e2d7b4")
const Green=Color("566f61")
const Oak=Color("74523c")
const Rope=Color("a89568")
const FAR_BANK=-24.0
const FAR_GROUND=-.027
const SHORE_WIDTH=74.0

static func shore(game,landing: Vector2i) -> Dictionary:
 var best=INF
 var result={}
 for y in range(landing.y-3,landing.y+4):
  for x in range(landing.x-3,landing.x+4):
   var bank=Vector2i(x,y)
   if game.terrain(bank) in ["~","=","#"]:continue
   for step in [Vector2i.RIGHT,Vector2i.LEFT,Vector2i.UP,Vector2i.DOWN]:
    var water=bank+step
    if game.terrain(water)!="~":continue
    var along=Vector2i(-step.y,step.x)
    if not [water+along,water-along].all(func(tile):return game.terrain(tile)=="~"):continue
    var distance=Vector2(bank-landing).length_squared()
    if distance<best:
     best=distance;result={"bank":bank,"water":water,"step":step}
 return result

static func map_fixtures(scenery,parent: Node3D,game,water_level: float):
 var landing=game.objective_position()
 aid_shelter(scenery,parent,Vector3(landing.x-.79,0,landing.y+.91),.62,-.20)
 var point=shore(game,landing)
 if point.is_empty():return
 var bank=Vector3(point.bank.x,0,point.bank.y)
 var outward=Vector3(point.step.x,0,point.step.y)
 var facing=atan2(outward.x,outward.z)
 landing_stage(scenery,parent,bank+outward*.54,.63,facing)
 var floating=Vector3(point.water.x,water_level+.015,point.water.y)
 rescue_skiff(scenery,parent,floating+outward*.18,.45,facing+PI*.5)

static func clear_of_reach(game,point: Vector3) -> bool:
 var row=0 if point.z<0 else game.board_size().y-1
 var column=roundi(point.x)
 for x in range(column-3,column+4):
  if game.terrain(Vector2i(x,row)) in ["~","="]:return false
 return true

static func edge_reaches(scenery,parent: Node3D,game,water_level: float):
 var size=game.board_size()
 for direction in [-1,1]:
  var row=0 if direction<0 else size.y-1
  var start=-1
  for x in size.x+1:
   if x<size.x and game.terrain(Vector2i(x,row)) in ["~","="]:
    if start<0:start=x
    continue
   if start<0:continue
   var rim=-.5 if direction<0 else size.y-.5
   var middle=(start+x-1)*.5
   var half_width=(x-start)*.5
   extend_reach(scenery,parent,Vector3(middle,0,rim),half_width,direction,water_level)
   start=-1

static func extend_reach(scenery,parent: Node3D,origin: Vector3,half_width: float,direction: int,water_level: float):
 const ROWS=24
 var length=31.0
 for strip in [-1,0,1]:
  var vertices=PackedVector3Array()
  var uv=PackedVector2Array()
  for row in ROWS+1:
   var distance=length*float(row)/ROWS
   var blend=smoothstep(0,7,distance)
   var bend=blend*(sin(distance*.25+direction)*2.3+sin(distance*.11)*1.4)
   var width=half_width*(1.0+blend*.2*sin(distance*.41))
   var depth=distance*direction
   var edges=[Vector2(-width,water_level),Vector2(width,water_level)]
   if strip!=0:
    var edge=width*strip
    var visible=smoothstep(0,2.1,distance)
    edges=[Vector2(edge,-.149),Vector2(edge+strip*.27,lerpf(-.149,-.065,visible)),Vector2(edge+strip*.63,lerpf(-.149,-.055,visible)),Vector2(edge+strip*1.07,-.149)]
    if strip<0:edges.reverse()
   for edge in edges:
    vertices.append(Vector3(bend+edge.x,edge.y,depth))
    uv.append(Vector2(origin.x+bend+edge.x,origin.z+depth))
  var mesh=RiverBank.grid_mesh(vertices,uv,1 if strip==0 else 3,ROWS,direction<0)
  var paint=scenery.water_material("lowwater") if strip==0 else scenery.ground_material(2,true)
  var reach=scenery.mesh(parent,mesh,origin,Vector3.ONE,paint)
  reach.name="LowwaterReach" if strip==0 else "LowwaterBank"
  reach.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

static func marked_root(parent: Node3D,label: String,point: Vector3,scale_value: float,yaw: float) -> Node3D:
 var root=Node3D.new();root.name=label
 root.position=point;root.scale=Vector3.ONE*scale_value;root.rotation.y=yaw
 parent.add_child(root,true)
 return root

static func aid_shelter(scenery,parent: Node3D,point: Vector3,scale_value: float,yaw: float):
 var shelter=marked_root(parent,"LowwaterAidShelter",point,scale_value,yaw)
 for x in [-.83,.83]:
  for z in [-.47,.47]:
   scenery.cylinder(shelter,Vector3(x,.48,z),.96,.038,Oak,.026)
   scenery.timber_span(shelter,Vector3(x,.30,z),Vector3(x-signf(x)*.29,.78,z),Vector2(.031,.031),scenery.material(Oak))
 for side in [-1,1]:
  var panel=scenery.block(shelter,Vector3(side*.45,1.00,0),Vector3(.97,.028,1.21),Canvas.lightened(.06 if side<0 else .14))
  panel.name="WaxedCanvas";panel.rotation.z=-side*.29
  var lip=scenery.block(shelter,Vector3(side*.91,.84,0),Vector3(.035,.08,1.23),Green)
  lip.rotation.z=-side*.29
 scenery.block(shelter,Vector3(0,1.16,0),Vector3(.075,.028,1.24),Linen).name="CanopyRidge"
 for x in [-.54,.28]:
  scenery.block(shelter,Vector3(x,.06,.05),Vector3(.55,.12,.62),Oak)
  scenery.block(shelter,Vector3(x,.15,.06),Vector3(.54,.085,.59),Green.lightened(.16 if x<0 else .0)).name="FoldedBlanket"
  scenery.block(shelter,Vector3(x,.20,-.13),Vector3(.39,.08,.21),Linen)
 for x in [.59,.82]:
  scenery.cylinder(shelter,Vector3(x,.09,.14),.18,.098,Color("a77555"),.077)
  scenery.cylinder(shelter,Vector3(x,.20,.14),.055,.052,Color("695744"),.060)
 Lantern.build(shelter,Vector3(.67,0,.61),.52,-.13).name="AidLantern"

static func landing_stage(scenery,parent: Node3D,point: Vector3,scale_value: float,yaw: float):
 var dock=marked_root(parent,"LowwaterMooring",point,scale_value,yaw)
 for i in range(6):
  scenery.block(dock,Vector3(0,.05,(i-2.5)*.14),Vector3(.72,.085,.13),Oak.lightened(.08+.035*(i%3))).name="WetPlank"
 for x in [-.28,.28]:
  scenery.cylinder(dock,Vector3(x,.065,.32),.39,.054,Oak,.045).name="MooringPile"
  scenery.cylinder(dock,Vector3(x,.20,.32),.075,.061,Rope).name="RopeWrap"

static func rescue_skiff(scenery,parent: Node3D,point: Vector3,scale_value: float,yaw: float):
 var boat=marked_root(parent,"LowwaterRescueSkiff",point,scale_value,yaw)
 scenery.mesh(boat,Boat.hull(),Vector3.ZERO,Vector3.ONE,Wood.material(false)).name="RescueHull"
 for z in [-.67,.19]:
  scenery.block(boat,Vector3(0,.247,z),Vector3(1.02,.072,.25),Oak.lightened(.21)).name="RowingBench"
 scenery.block(boat,Vector3(0,.291,-.69),Vector3(.45,.055,.26),Linen).name="DryLinen"
 for side in [-1,1]:
  var start=Vector3(.21*side,.31,-.63)
  var finish=Vector3(.71*side,.30,1.17)
  scenery.timber_span(boat,start,finish,Vector2(.064,.063),scenery.material(Oak.lightened(.32))).name="OarShaft"
  var blade=scenery.block(boat,finish,Vector3(.22,.055,.46),Green)
  blade.name="OarBlade";blade.rotation.y=side*.27

static func arena(scenery,parent: Node3D,center: Vector3,surface: int,bridge: bool,landing_x: float):
 var water_level=-.074 if bridge else -.12
 var bank=3.55 if bridge else -4.85
 var wet=scenery.ground_material(surface,true)
 scenery.ground(parent,center+Vector3(0,0,(bank+37)*.5),Vector2(SHORE_WIDTH,37-bank),surface,wet).name="LowwaterArenaBank"
 var gap=scenery.plane_shape(Vector2(SHORE_WIDTH,bank-FAR_BANK+2.0))
 var water=scenery.mesh(parent,gap,center+Vector3(0,water_level,(bank+FAR_BANK)*.5),Vector3.ONE,scenery.water_material("lowwater",1))
 water.name="LowwaterArenaReach";water.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 scenery.ground(parent,center+Vector3(0,FAR_GROUND,FAR_BANK-18.0),Vector2(SHORE_WIDTH,36),0,scenery.ground_material(0,true)).name="LowwaterArenaFarBank"
 var lateral=0.0 if not is_finite(landing_x) else (3.2+absf(landing_x)*.48)*(1 if landing_x>=0 else -1)
 for far_side in [false,true]:
  var start=FAR_BANK if far_side else bank
  var bed_depth=.75 if bridge and not far_side else .25
  var outline=shore_mesh(start,far_side,bed_depth)
  scenery.mesh(parent,outline,center,Vector3.ONE,scenery.ground_material(2,true)).name="LowwaterFarMud" if far_side else "LowwaterNearMud"
  scenery.add_river_foam(parent,center,RiverBank.foam_strip(outline,water_level),true)
  for patch in ([-19.2,-13.4,-5.6,1.8,8.2,15.5,22.7] if far_side else [-19.6,-14.2,-8.8,-2.0,3.4,7.7,13.1,19.3]):
   if not far_side and lateral!=0 and absf(patch-lateral*.66)<1.35:continue
   for reed in 3:
    var x=patch+(reed-1)*.39
    var point=shore_point(x,(.16+reed*.048) if bridge and not far_side else (.26+reed*.075),start,far_side,bed_depth)
    scenery.ground_cover.plant(parent,{"kind":2,"position":center+point,"height":.57+.14*reed,"yaw":patch+reed*2.4}).name="LowwaterReed"
 far_hamlet(scenery,parent,center)
 if is_finite(landing_x):
  var side=1 if landing_x>=0 else -1
  if not bridge:
   aid_shelter(scenery,parent,center+Vector3(lateral,0,bank+1.4),1.23,-side*.16)
   landing_stage(scenery,parent,center+Vector3(lateral*.66,0,bank-.31),1.40,PI)
  var boat_depth=-5.2 if bridge else bank-1.23
  rescue_skiff(scenery,parent,center+Vector3(lateral*.56,water_level+.04,boat_depth),.90,PI*.5)

static func shore_point(x: float,depth: float,start: float,far_side: bool,bed_depth: float) -> Vector3:
 var phase=1.8 if far_side else -.42
 var width=(3.6 if far_side else 2.55)+.90*sin(x*.24+phase)+.34*sin(x*.72-phase)
 var rise=FAR_GROUND if far_side else 0.0
 return Vector3(x,rise-bed_depth*depth*depth,start+width*depth*(1 if far_side else -1))

static func shore_mesh(start: float,far_side: bool,bed_depth: float) -> ArrayMesh:
 const COLUMNS=52
 const ROWS=10
 var vertices=PackedVector3Array();var uv=PackedVector2Array()
 for row in ROWS+1:
  for column in COLUMNS+1:
   var x=SHORE_WIDTH*(float(column)/COLUMNS-.5)
   var point=shore_point(x,float(row)/ROWS,start,far_side,bed_depth)
   vertices.append(point);uv.append(Vector2(point.x,point.z))
 return RiverBank.grid_mesh(vertices,uv,COLUMNS,ROWS,not far_side)

static func far_hamlet(scenery,parent: Node3D,center: Vector3):
 var roofs=[Vector3(-12.3,1.9,-27.2),Vector3(-8.8,1.3,-29.1),Vector3(8.7,1.68,-28.4),Vector3(12.2,1.28,-26.8)]
 for index in roofs.size():
  var site=roofs[index]
  var cottage=marked_root(parent,"LowwaterCottage",center+Vector3(site.x,FAR_GROUND,site.z),site.y,[-.24,.11,.31,-.14][index])
  scenery.house(cottage,Vector3.ZERO,1.0,index%3,index==1)
 var sites=[]
 var trees=[Vector3(-17,2.75,-29.7),Vector3(-11.5,2.67,-33.5),Vector3(-6.1,2.16,-29.0),Vector3(-1.65,2.37,-31.6),Vector3(2.9,2.76,-28.1),Vector3(5.5,2.35,-32.7),Vector3(14.4,2.74,-31.4),Vector3(17.5,2.25,-26.7)]
 for index in trees.size():
  var site=trees[index]
  sites.append([center+Vector3(site.x,FAR_GROUND,site.z),73+index*41,site.y])
 scenery.arena_grove(parent,sites,"village")
