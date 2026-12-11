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
 if lamp!=null:lamp.position.y=.54

static func kiln_lamp(scenery,parent: Node3D,at: Vector3,extent: float,lowered: bool):
 var lodge=Node3D.new();lodge.name="KilnLampShelter";parent.add_child(lodge)
 lodge.position=at;lodge.scale=Vector3.ONE*extent
 var oak=scenery.building_material(scenery.BuildingFinish.OAK)
 var iron=Color("463c32")
 var stone=Color("726b60")
 scenery.block(lodge,Vector3(0,.11,0),Vector3(1.61,.22,1.13),stone)
 for side in [-1,1]:
  for z in [-.468,.468]:
   scenery.block(lodge,Vector3(side*.71,.85,z),Vector3(.12,1.31,.13),oak)
  for row in 4:
   var board=scenery.block(lodge,Vector3(side*.74,.37+row*.245,-.025),Vector3(.067,.22,.96),oak)
   board.rotation.z=side*(row%2)*.022
  var roof=scenery.block(lodge,Vector3(side*.46,1.56,-.02),Vector3(1.06,.115,1.45),Color("3f514c"))
  roof.rotation.z=-side*.36
 scenery.block(lodge,Vector3(0,.82,-.46),Vector3(1.44,1.24,.095),oak)
 scenery.block(lodge,Vector3(0,1.72,-.02),Vector3(.12,.10,1.52),iron)
 var shelf=scenery.block(lodge,Vector3(0,.48,.45),Vector3(1.30,.12,.30),oak)
 shelf.name="OrderShelf"
 var slate=scenery.block(lodge,Vector3(-.34,.557,.46),Vector3(.34,.026,.196),Color("a39677"))
 slate.rotation.y=-.11;slate.name="KilnOrder"
 for rung in [0.46,1.17]:
  scenery.block(lodge,Vector3(.45,rung,.515),Vector3(.34,.055,.24),oak)
 var lamp=Node3D.new();lamp.name="SignalLamp";lamp.set_meta("dynamic",true);lodge.add_child(lamp)
 lamp.position=Vector3(.45,.54 if lowered else 1.23,.57)
 scenery.block(lamp,Vector3.ZERO,Vector3(.19,.043,.19),iron)
 var paper=scenery.block(lamp,Vector3(0,.136,0),Vector3(.14,.21,.14),Lantern.paper_paint())
 paper.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 scenery.cylinder(lamp,Vector3(0,.27,0),.070,.138,iron,.073)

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
