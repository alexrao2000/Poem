extends RefCounted
# The pitched canvas shelters the Greywood refugees. The open side faces the
# road. A low foot rail and two upright poles hold the cloth above damp ground.
const Roof=preload("res://scripts/architecture.gd")
const Lantern=preload("res://scripts/trail_lanterns.gd")
const MapSurface=preload("res://scripts/map_surface.gd")
const RAIN_HORIZON=preload("res://assets/art/greywood-rain-horizon.webp")
const RAIN_LIGHT={"sun":"dae6ed","energy":.66,"ambient":.62,"top":"7b929e","horizon":"a2b3b5","haze":.36}
const HALF_WIDTH=.66
const HALF_LENGTH=.72
const TOP=1.08
const EAVE=.045
const CLOTH=Color("bfb28d")
const HEM=Color("8a795c")
const WOOD=Color("66513c")
const LAMP_LEDGE=.54
const WATCH_LEDGE=1.23
const ARENA_LAMP_DEPTH=-6.35
static var folded_canvas: ArrayMesh
static var canvas_paint: StandardMaterial3D

static func painted_horizon(scenery,parent: Node3D,center: Vector3):
 var paint=ShaderMaterial.new()
 paint.shader=preload("res://assets/shaders/arena-panorama.gdshader")
 paint.set_shader_parameter("skyline",RAIN_HORIZON)
 paint.set_shader_parameter("horizon",.67)
 paint.set_shader_parameter("vertical_span",.76)
 scenery.painted_horizon(parent,center,paint,39.0,52.0,-2.9).name="GreywoodRainHorizon"

static func lamp_site(level: Dictionary) -> Dictionary:
 for site in level.get("site_scenes",[]):
  if site.id=="kiln_lamp":return site
 return {}

static func map_lamp(scenery,parent: Node3D,game):
 var site=lamp_site(game.info())
 if site.is_empty():return
 var tile=Vector2i(site.position[0],site.position[1])
 kiln_lamp(scenery,parent,Vector3(tile.x-.24,MapSurface.height_at(game,tile),tile.y-.19),.58,game.site_scene_token(site) in game.story_seen)

static func refresh_lamp(parent: Node3D):
 var lamp=parent.get_node_or_null("KilnLampShelter/SignalLamp") as Node3D
 if lamp!=null:lamp.position.y=LAMP_LEDGE

static func kiln_lamp(scenery,parent: Node3D,at: Vector3,extent: float,lowered: bool):
 var lodge=Node3D.new();lodge.name="KilnLampShelter";parent.add_child(lodge)
 lodge.position=at;lodge.scale=Vector3.ONE*extent
 var oak=scenery.building_material(scenery.BuildingFinish.OAK)
 var iron=Color("463c32")
 var stone=scenery.detail_material(3)
 scenery.block(lodge,Vector3(0,.103,0),Vector3(1.51,.224,1.05),Color("555247")).name="StoneFooting"
 for row in 2:
  for index in 5:
   var x=(index-2)*.316
   var offset=(row-.5)*.044*(1.0-absf(float(index-2))*.4)
   var width=.294+.022*cos(index*2.1+row)
   for z in [-.515,.515]:
    scenery.block(lodge,Vector3(x+offset,.054+row*.108,z),Vector3(width,.101,.092),stone).name="StoneCourse"
 scenery.block(lodge,Vector3(0,.222,0),Vector3(1.52,.07,1.085),oak).name="OakSill"
 for side in [-1,1]:
  for z in [-.468,.468]:
   scenery.block(lodge,Vector3(side*.71,.83,z),Vector3(.121,1.23,.13),oak).name="ShelterPost"
  for row in 4:
   var board=scenery.block(lodge,Vector3(side*.74,.37+row*.245,-.025),Vector3(.067,.22,.96),oak)
   board.rotation.z=side*(row%2)*.022;board.name="SideCladding"
  scenery.timber_span(lodge,Vector3(side*.69,1.19,.52),Vector3(side*.46,1.432,.52),Vector2(.05,.074),oak).name="KneeBrace"
  for peg in [.34,1.36]:
   var joint=scenery.cylinder(lodge,Vector3(side*.71,peg,.537),.021,.021,iron)
   joint.rotation.x=PI*.5;joint.name="PostPeg"
 for plank in 6:
  var x=(plank-2.5)*.233
  scenery.block(lodge,Vector3(x,.84,-.48),Vector3(.223,1.19,.092),oak).name="RearBoard"
 var roof=scenery.mesh(lodge,Roof.roof(),Vector3(0,.79,-.020),Vector3(.97,.54,.94),Roof.material())
 roof.name="SlateCanopy"
 scenery.block(lodge,Vector3(0,1.45,.488),Vector3(1.47,.122,.157),oak).name="FrontLintel"
 scenery.block(lodge,Vector3(.224,.842,.455),Vector3(.069,1.176,.12),oak).name="WindowJamb"
 var shelf=scenery.block(lodge,Vector3(0,.48,.45),Vector3(1.30,.12,.30),oak)
 shelf.name="OrderShelf"
 set_kiln_orders(scenery,lodge,stone)
 for ledge in [LAMP_LEDGE,WATCH_LEDGE]:
  scenery.block(lodge,Vector3(.453,ledge-.033,.50),Vector3(.42,.065,.31),oak).name="LampLedge"
  scenery.block(lodge,Vector3(.453,ledge-.060,.655),Vector3(.43,.035,.023),iron).name="LedgeBinding"
 var lamp=Node3D.new();lamp.name="SignalLamp";lamp.set_meta("dynamic",true);lodge.add_child(lamp)
 lamp.position=Vector3(.45,LAMP_LEDGE if lowered else WATCH_LEDGE,.57)
 scenery.block(lamp,Vector3.ZERO,Vector3(.19,.043,.19),iron)
 var paper=scenery.block(lamp,Vector3(0,.136,0),Vector3(.14,.21,.14),Lantern.paper_paint())
 paper.name="LampPaper"
 paper.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 for x in [-.076,.076]:
  for z in [-.076,.076]:
   scenery.block(lamp,Vector3(x,.139,z),Vector3(.019,.235,.019),iron).name="LampStile"
 scenery.cylinder(lamp,Vector3(0,.27,0),.070,.138,iron,.073)

static func set_kiln_orders(scenery,lodge: Node3D,stone: Material):
 var orders=Node3D.new();orders.name="KilnOrder";lodge.add_child(orders)
 orders.position=Vector3(-.352,.541,.476);orders.rotation.y=-.13
 scenery.block(orders,Vector3(0,.012,0),Vector3(.326,.024,.191),Color("626863")).name="OrderSlate"
 scenery.block(orders,Vector3(-.022,.030,-.004),Vector3(.258,.012,.154),Color("bda783")).name="OrderPaper"
 for row in 4:
  var mark=scenery.block(orders,Vector3(-.049,.0375,-.049+row*.024),Vector3(.131-.014*(row%3),.003,.006),Color("796950"))
  mark.rotation.y=.04*cos(row);mark.name="FadedInk"
 var seal=scenery.cylinder(orders,Vector3(.044,.042,.036),.012,.028,Color("7a4438"))
 seal.name="KilnSeal"
 var weight=scenery.boulder(orders,Vector3(.086,.059,-.046),.061,stone)
 weight.rotation.y=.67;weight.name="Paperweight"

static func build(scenery,parent: Node3D,position: Vector3,extent: float) -> void:
 var shelter=Node3D.new()
 shelter.name="GreywoodShelter"
 shelter.position=position
 shelter.scale=Vector3.ONE*extent
 parent.add_child(shelter,true)
 scenery.mesh(shelter,canvas_shape(),Vector3.ZERO,Vector3.ONE,paint()).name="Canvas"
 scenery.block(shelter,Vector3(0,TOP-.036,0),Vector3(.065,.058,HALF_LENGTH*2+.11),WOOD).name="RidgePole"
 for end in [-1,1]:
  var pole=scenery.block(shelter,Vector3(0,(TOP-.036)*.5,end*(HALF_LENGTH-.06)),Vector3(.064,TOP-.036,.064),WOOD)
  pole.name="Upright"
 for side in [-1,1]:
  var rail=scenery.block(shelter,Vector3(side*(HALF_WIDTH-.018),.04,0),Vector3(.067,.08,HALF_LENGTH*2+.06),WOOD)
  rail.name="EaveRail"
 build_supply(scenery,shelter)

static func build_supply(scenery,shelter: Node3D):
 var supplies=Node3D.new();supplies.name="RefugeSupplies";supplies.position=Vector3(.237,0,.96)
 shelter.add_child(supplies)
 var oak=scenery.building_material(scenery.BuildingFinish.OAK)
 var straps=Color("67574a")
 scenery.block(supplies,Vector3(0,.106,0),Vector3(.37,.212,.31),oak).name="SupplyChest"
 scenery.block(supplies,Vector3(0,.218,0),Vector3(.39,.033,.33),oak).name="SupplyLid"
 for side in [-1,1]:
  scenery.block(supplies,Vector3(side*.129,.126,.157),Vector3(.037,.184,.016),straps).name="ChestStrap"
  scenery.block(supplies,Vector3(side*.129,.237,0),Vector3(.037,.011,.33),straps).name="LidStrap"
 var iron=Color("544d40")
 scenery.block(supplies,Vector3(0,.245,0),Vector3(.147,.021,.147),iron).name="LampBase"
 var window=scenery.block(supplies,Vector3(0,.323,0),Vector3(.119,.148,.119),Lantern.paper_paint())
 window.name="LampPaper";window.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 for x in [-.058,.058]:
  for z in [-.058,.058]:
   scenery.block(supplies,Vector3(x,.325,z),Vector3(.017,.154,.017),iron).name="LampPost"
 scenery.cylinder(supplies,Vector3(0,.407,0),.051,.103,iron,.046).name="LampHood"

static func paint() -> StandardMaterial3D:
 if canvas_paint==null:
  canvas_paint=StandardMaterial3D.new()
  canvas_paint.vertex_color_use_as_albedo=true
  canvas_paint.vertex_color_is_srgb=true
  canvas_paint.cull_mode=BaseMaterial3D.CULL_DISABLED
  canvas_paint.roughness=.94
 return canvas_paint

static func panel_point(side: int,t: float,depth: float) -> Vector3:
 return Vector3(side*HALF_WIDTH*t,lerpf(TOP,EAVE,t),depth)

static func canvas_shape() -> ArrayMesh:
 if folded_canvas!=null:return folded_canvas
 var surface=SurfaceTool.new()
 surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 var bands=[0.0,.06,.43,.47,.94,1.0]
 var shades=[CLOTH.lightened(.11),CLOTH,CLOTH.darkened(.075),CLOTH.lightened(.035),HEM]
 for side in [-1,1]:
  var normal=Vector3(side*(TOP-EAVE),HALF_WIDTH,0).normalized()
  for index in shades.size():
   var inner=bands[index];var outer=bands[index+1]
   var corners=[
    panel_point(side,inner,-HALF_LENGTH),panel_point(side,outer,-HALF_LENGTH),
    panel_point(side,outer,HALF_LENGTH),panel_point(side,inner,HALF_LENGTH),
   ]
   Roof.quad(surface,corners,normal,shades[index])
  var rear=-HALF_LENGTH+.015
  triangle(surface,[Vector3(0,TOP-.035,rear),Vector3(side*(HALF_WIDTH-.006),EAVE,rear),Vector3(0,EAVE,rear)],Vector3.FORWARD,CLOTH.darkened(.24))
  var front=HALF_LENGTH-.012
  var peak=Vector3(0,TOP-.015,front)
  var edge=Vector3(side*(HALF_WIDTH-.006),EAVE,front)
  var tie=Vector3(side*.25,.082,front+.07)
  var fold=Vector3(side*.13,.48,front+.025)
  triangle(surface,[peak,edge,fold],Vector3.BACK,CLOTH.darkened(.17))
  triangle(surface,[edge,tie,fold],Vector3.BACK,CLOTH.darkened(.23))
 folded_canvas=surface.commit()
 return folded_canvas

static func triangle(surface: SurfaceTool,points: Array,outward: Vector3,color: Color):
 var normal=(points[2]-points[0]).cross(points[1]-points[0]).normalized()
 var order=[0,1,2]
 if normal.dot(outward)<0:
  normal=-normal
  order=[0,2,1]
 var uv=[Vector2(.5,0),Vector2(1,1),Vector2(0,1)]
 for index in order:
  surface.set_normal(normal);surface.set_color(color);surface.set_uv(uv[index]);surface.add_vertex(points[index])
