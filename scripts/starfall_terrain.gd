extends RefCounted
## Slate below the observatory terrace and the broken banks of its summit.

const APRON_SIZE = Vector2(196, 144)
const RockForms = preload("res://scripts/rock_forms.gd")
const Masonry = preload("res://scripts/fortification.gd")
const Escarpment = preload("res://scripts/pass_escarpment.gd")
const RIM_WIDTH = 48.0
const RIM_COLUMNS = 28
const RIM_DEPTH = [0.0, 1.0, 2.15, 3.1, 4.85, 6.6, 9.4, 12.8]
const RIM_HEIGHT = [0.0, .24, .9, 1.02, 2.18, 1.97, .83, 0.0]
const STRATA = [
 Color("4a5264"), Color("606578"), Color("454c61"), Color("555d71"),
 Color("65687a"), Color("4c5569"), Color("434b60"),
]
const NO_SITE = Vector2i(-1,-1)
const GARDEN_STONE = Color("887e69")
const COPING = Color("b3a485")
const BRONZE = Color("8c734e")
const WARM_GLASS = Color("ffe0a1")
const VALLEY = preload("res://assets/art/starfall-valley.webp")
const ARCADE_COLUMNS = [5.15, 8.85, 12.55]
const ARENA_ARCADE_OFFSET = Vector3(0,0,-5.85)
const MAP_ARCADE_SCALE = .48

static var scree: ArrayMesh
static var broken_slate: ArrayMesh
static var paint: StandardMaterial3D

static func garden_site(level: Dictionary,id: String) -> Dictionary:
 if level.get("environment")!="observatory":return {}
 for site in level.get("site_scenes",[]):
  if site.id==id:return site
 return {}

static func site_point(level: Dictionary,id: String) -> Vector2i:
 var site=garden_site(level,id)
 return NO_SITE if site.is_empty() else Vector2i(site.position[0],site.position[1])

static func log_point(level: Dictionary) -> Vector2i:
 return site_point(level,"mirror_log")

static func in_garden(tile: Vector2i,log_tile: Vector2i) -> bool:
 return log_tile!=NO_SITE and (tile.x>=log_tile.x-1 or tile.y>=log_tile.y+13)

static func garden_grass(tile: Vector2i,log_tile: Vector2i,symbol: String,register=NO_SITE) -> bool:
 if not in_garden(tile,log_tile) or symbol not in ["p",".","f"]:return false
 if symbol=="f":return true
 if register!=NO_SITE and tile.x>=register.x-4 and absi(tile.y-register.y)<=1:return false
 var east_walk=abs(tile.x-log_tile.x-1)<=1 and tile.y<log_tile.y+14
 var crosswalk=tile.y in [log_tile.y,log_tile.y+4,log_tile.y+13] or (tile.y==log_tile.y+14 and tile.x<log_tile.x)
 return not east_walk and not crosswalk

static func material() -> StandardMaterial3D:
 if paint == null:
  paint = StandardMaterial3D.new()
  paint.vertex_color_use_as_albedo = true
  paint.vertex_color_is_srgb = true
  paint.roughness = 1.0
 return paint

static func apron() -> ArrayMesh:
 if scree != null:return scree
 var surface = SurfaceTool.new()
 surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 for row in 16:
  for column in 24:
   var corner = Vector3((float(column)/24 - .5)*APRON_SIZE.x, 0, (.5 - float(row)/16)*APRON_SIZE.y)
   var across = Vector3.RIGHT * APRON_SIZE.x / 24.0
   var down = Vector3.FORWARD * APRON_SIZE.y / 16.0
   for point in [corner, corner+across+down, corner+across, corner, corner+down, corner+across+down]:
    var shade = .5 + .22*sin(point.x*.15 + point.z*.11) + .11*sin(point.x*.29 - point.z*.08)
    surface.set_normal(Vector3.UP)
    surface.set_color(Color("383e50").lerp(Color("555a69"),shade))
    surface.add_vertex(point)
 scree = surface.commit()
 return scree

static func rim_point(column: int, row: int) -> Vector3:
 var x = (float(column)/RIM_COLUMNS - .5) * RIM_WIDTH
 var width_fade = smoothstep(0.0, 6.0, RIM_WIDTH*.5 - absf(x))
 var ridge = .84 + .25*cos(x*.29 - .45) + .19*sin(x*.56 + row*.8)
 var cut = .72 + .28*smoothstep(1.2, 5.4, absf(x+1.7))
 var stagger = .29*sin(x*.69 + row*.54)
 return Vector3(x, RIM_HEIGHT[row]*width_fade*ridge*cut, -RIM_DEPTH[row]+stagger)

static func rim() -> ArrayMesh:
 if broken_slate != null:return broken_slate
 var surface = SurfaceTool.new()
 surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 var stride = RIM_COLUMNS+1
 var last_row = RIM_DEPTH.size()-1
 for row in RIM_DEPTH.size():
  var band = STRATA[maxi(row-1,0)].lerp(STRATA[mini(row,last_row-1)],.5)
  for column in stride:
   var east = rim_point(mini(column+1,RIM_COLUMNS),row)-rim_point(maxi(column-1,0),row)
   var north = rim_point(column,mini(row+1,last_row))-rim_point(column,maxi(row-1,0))
   var variation = .5+.5*sin(column*.93+row*.61)
   surface.set_normal(east.cross(north).normalized())
   surface.set_color(band.lerp(Color("8a8897"),variation*.16))
   surface.add_vertex(rim_point(column,row))
 for row in last_row:
  for column in RIM_COLUMNS:
   var first = row*stride+column
   for index in [first,first+stride+1,first+1,first,first+stride,first+stride+1]:
    surface.add_index(index)
 broken_slate = surface.commit()
 return broken_slate

static func place_apron(scenery, parent: Node3D, center: Vector3):
 var floor = scenery.mesh(parent, apron(), center, Vector3.ONE, material())
 floor.name = "StarfallSlateApron"
 floor.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

static func build_map(scenery, parent: Node3D, center: Vector3, board: Vector2i):
 place_apron(scenery, parent, center)
 scenery.block(parent,center+Vector3(-.5,.015,-.5),Vector3(board.x+.20,.24,board.y+.20),Color("545b65")).name = "ObservatoryFoundations"
 var slate=Escarpment.slate_finish(scenery.atlas)
 place_rim(scenery, parent, Vector3(center.x-.5,center.y,-1.55), Vector3(.82,.64,.77), 0, slate)
 place_rim(scenery, parent, Vector3(-1.65,center.y,center.z-.5), Vector3(.57,.43,.53), PI*.5, slate)
 place_rim(scenery, parent, Vector3(board.x+.65,center.y,center.z-.5), Vector3(.57,.52,.54), -PI*.5, slate)
 for site in [Vector3(-1.1,.42,1.7),Vector3(-.94,.27,5.5),Vector3(2.1,.42,board.y+.45),Vector3(2.78,.25,board.y+.7),
   Vector3(board.x*.593,.32,board.y+.3),Vector3(board.x-.05,.37,board.y*.715),Vector3(5.1,.36,-1.17),Vector3(5.57,.23,-1.36)]:
  place_rock(scenery, parent, Vector3(site.x,center.y,site.z), site.y)

static func build_arena(scenery, parent: Node3D, center: Vector3, painted: bool):
 place_apron(scenery, parent, center)
 var shelf = place_rim(scenery, parent, center+Vector3(-2,0,-16.2), Vector3(1.42,1.85,1.35), 0)
 if painted:
  shelf.scale.y = .87
  shelf.material_override = Escarpment.slate_finish(scenery.atlas)
 for site in [Vector3(-14.1,.86,-11.3),Vector3(-12.9,.48,-11.5),Vector3(-7.7,.66,-13.8),
   Vector3(-2.3,.33,-14.3),Vector3(7.7,.67,-12.4),Vector3(8.6,.47,-12.95),Vector3(14.2,.8,-10.35)]:
  place_rock(scenery, parent, center+Vector3(site.x,0,site.z), site.y)

static func map_arcade(scenery, parent: Node3D, meridian: Vector3):
 var terrace = Node3D.new()
 terrace.name = "StarfallMeridianArcade"
 terrace.position = meridian+Vector3(0,-.104,-.12)
 terrace.scale = Vector3.ONE*MAP_ARCADE_SCALE
 parent.add_child(terrace)
 observatory_arcade(scenery,terrace,Vector3.ZERO)

static func observatory_arcade(scenery, parent: Node3D, center: Vector3):
 # Two wings enclose the paved station and leave the meridian open to the valley.
 var stone = Masonry.wall_paint(Color("7d8089"))
 var trim = Masonry.wall_paint(Color("a3a092"))
 var slate = Masonry.wall_paint(Color("595f72"))
 for side in [-1.0,1.0]:
  var middle = side*ARCADE_COLUMNS[1]
  var footing = center+Vector3(middle,.014,-.58)
  scenery.block(parent,footing,Vector3(8.44,.22,1.84),slate).name = "ObservatoryArcadeFooting"
  scenery.block(parent,footing+Vector3(0,.13,.01),Vector3(8.20,.072,1.71),trim).name = "ObservatoryArcadeStep"
  for offset in ARCADE_COLUMNS:
   var base = center+Vector3(side*offset,.18,0)
   scenery.block(parent,base+Vector3.UP*.003,Vector3(.89,.51,.86),slate).name = "ObservatoryColumnBase"
   scenery.block(parent,base+Vector3.UP*.223,Vector3(.93,.071,.91),trim)
   scenery.block(parent,base+Vector3.UP*1.06,Vector3(.51,1.70,.53),stone).name = "ObservatoryColumnShaft"
   scenery.block(parent,base+Vector3(0,.62,.279),Vector3(.21,.67,.045),slate).name = "ObservatoryColumnInlay"
   scenery.block(parent,base+Vector3(0,1.37,.279),Vector3(.21,.69,.045),slate).name = "ObservatoryColumnInlay"
   scenery.block(parent,base+Vector3.UP*1.87,Vector3(.63,.083,.64),BRONZE)
   scenery.block(parent,base+Vector3.UP*1.96,Vector3(.78,.128,.77),trim).name = "ObservatoryColumnCapital"
  for index in range(ARCADE_COLUMNS.size()-1):
   var left = ARCADE_COLUMNS[index]
   var right = ARCADE_COLUMNS[index+1]
   var bay = center+Vector3(side*(left+right)*.5,0,0)
   var arch = scenery.arch_span(parent,bay+Vector3.UP*2.20,(right-left)*.5-.27,.29,.55)
   arch.material_override = trim
   arch.name = "ObservatoryArch"
   var rail = bay+Vector3(0,.38,-.67)
   scenery.block(parent,rail,Vector3(right-left-.19,.485,.44),stone).name = "ObservatoryGuardwall"
   scenery.block(parent,rail+Vector3.UP*.265,Vector3(right-left-.17,.114,.55),trim)
   var keystone = bay+Vector3(0,3.93,.32)
   scenery.block(parent,keystone,Vector3(.21,.31,.094),slate).name = "ObservatoryKeystone"
   scenery.block(parent,keystone+Vector3.BACK*.055,Vector3(.093,.093,.026),BRONZE).rotation.z = PI*.25

static func painted_valley(scenery, parent: Node3D, center: Vector3):
 var paint = ShaderMaterial.new()
 paint.shader = preload("res://assets/shaders/arena-panorama.gdshader")
 paint.set_shader_parameter("skyline", VALLEY)
 paint.set_shader_parameter("horizon", .632)
 paint.set_shader_parameter("vertical_span", .52)
 scenery.painted_horizon(parent, center, paint, 48.0, 56.0, -12.0).name = "StarfallValley"

static func place_rim(scenery, parent: Node3D, origin: Vector3, size: Vector3, yaw: float, finish: Material=null) -> MeshInstance3D:
 var rock = scenery.mesh(parent, rim(), origin, size, material() if finish==null else finish)
 rock.name = "StarfallBrokenSlate"
 rock.rotation.y = yaw
 rock.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 return rock

static func place_rock(scenery, parent: Node3D, origin: Vector3, radius: float):
 var variant = RockForms.variant_at(origin)
 var stone = Color("656977") if variant == 1 else Color("585e70")
 var rock = scenery.mesh(parent, RockForms.mesh(variant), origin+Vector3.UP*radius*.38,
  Vector3(1,.65,.81)*radius, scenery.material(stone))
 rock.name = "StarfallScree"

static func garden_wall(scenery,parent: Node3D,p: Vector3,joins_x: bool,edge: bool):
 var root=Node3D.new();root.name="GardenRetainingWall";parent.add_child(root,true);root.position=p
 if not joins_x:root.rotation.y=PI*.5
 var height=.62 if edge else .48
 scenery.block(root,Vector3(0,height*.5,0),Vector3(1.0,height,.54),Masonry.wall_paint(GARDEN_STONE))
 scenery.block(root,Vector3(0,height+.039,0),Vector3(.977,.083,.63),Masonry.wall_paint(COPING)).name="Coping"

static func grille(scenery,parent: Node3D,p: Vector3,opened: bool,scale_factor=1.0) -> Node3D:
 var root=Node3D.new();root.name="StarfallEastGrille";parent.add_child(root,true)
 root.position=p;root.scale=Vector3.ONE*scale_factor
 for x in [-.405,.405]:
  scenery.block(root,Vector3(x,.58,0),Vector3(.19,1.16,.45),Masonry.wall_paint(GARDEN_STONE)).name="GrillePier"
  scenery.block(root,Vector3(x,.085,0),Vector3(.26,.17,.55),Masonry.wall_paint(COPING))
  scenery.block(root,Vector3(x,1.13,0),Vector3(.25,.10,.51),Masonry.wall_paint(COPING))
 var span=scenery.arch_span(root,Vector3(0,1.16,0),.31,.18,.44)
 span.material_override=Masonry.wall_paint(COPING)
 var grate=Node3D.new();grate.name="GrilleBars";root.add_child(grate)
 var iron=Color("48484a")
 var length=.34 if opened else .91
 if opened:grate.position.y=.91
 for x in [-.258,-.129,0.0,.129,.258]:
  scenery.block(grate,Vector3(x,length*.5,0),Vector3(.036,length,.035),iron)
  scenery.cylinder(grate,Vector3(x,-.04,0),.105,.011,BRONZE,.040)
 for y in [.04,length-.06]:
  scenery.block(grate,Vector3(0,y,0),Vector3(.64,.043,.045),iron)
 root.set_meta("opened",opened)
 return root

static func mirror_desk(scenery,parent: Node3D,p: Vector3,scale_factor: float):
 var desk=Node3D.new();desk.name="StarfallMirrorDesk";parent.add_child(desk,true)
 desk.position=p;desk.scale=Vector3.ONE*scale_factor
 scenery.block(desk,Vector3(0,.25,0),Vector3(.29,.56,.24),Masonry.wall_paint(GARDEN_STONE))
 scenery.block(desk,Vector3(0,.53,0),Vector3(.61,.10,.40),Masonry.wall_paint(COPING))
 scenery.block(desk,Vector3(-.025,.602,.02),Vector3(.31,.033,.22),Color("dbba77")).rotation.y=-.10
 for x in [-.235,.235]:
  scenery.cylinder(desk,Vector3(x,.62,-.083),.21,.072,BRONZE)
  scenery.cylinder(desk,Vector3(x,.747,-.083),.083,.047,WARM_GLASS)

static func dispatch_gate(scenery,parent: Node3D,p: Vector3,opened: bool,size: float) -> Node3D:
 var gate=grille(scenery,parent,p,opened,size)
 gate.name="StarfallDispatchGate"
 return gate

static func dispatch_desk(scenery,parent: Node3D,p: Vector3,size: float) -> Node3D:
 var desk=Node3D.new();desk.name="StarfallDispatchDesk";parent.add_child(desk,true)
 desk.position=p;desk.scale=Vector3.ONE*size
 var limestone=Masonry.wall_paint(GARDEN_STONE)
 var wood=Color("5c3c31")
 scenery.block(desk,Vector3(0,.04,0),Vector3(.87,.10,.63),limestone)
 scenery.block(desk,Vector3(0,.33,.02),Vector3(.61,.55,.41),limestone)
 scenery.block(desk,Vector3(0,.64,.04),Vector3(.82,.10,.56),Masonry.wall_paint(COPING))
 var cabinet=Vector3(0,.86,-.16)
 scenery.block(desk,cabinet,Vector3(.72,.37,.12),wood)
 scenery.block(desk,cabinet+Vector3(0,.20,.05),Vector3(.78,.07,.25),wood)
 for x in [-.32,-.106,.106,.32]:
  scenery.block(desk,cabinet+Vector3(x,-.005,.12),Vector3(.024,.31,.17),wood)
 scenery.block(desk,Vector3(-.07,.705,.16),Vector3(.31,.027,.22),Color("dfc492")).rotation.y=-.17
 scenery.cylinder(desk,Vector3(.015,.725,.17),.017,.034,Color("8f3d42"))
 scenery.cylinder(desk,Vector3(.27,.76,.11),.13,.055,BRONZE)
 scenery.cylinder(desk,Vector3(.27,.846,.11),.058,.033,WARM_GLASS)
 return desk

static func dispatch_context(level: Dictionary,midpoint: Vector2,axis: Vector2,opened: bool) -> Dictionary:
 var register=site_point(level,"dispatch_register")
 var offset=Vector2(register)-midpoint
 if register==NO_SITE or midpoint.x<register.x-4 or absf(offset.y)>3.8:return {}
 return {"side":-1.0 if offset.dot(axis)<0.0 else 1.0,"opened":opened}

static func dispatch_arena(scenery,parent: Node3D,center: Vector3,view: Dictionary):
 var side=float(view.side)
 scenery.ground(parent,center+Vector3(0,-.008,-9),Vector2(32,12),3).name="StarfallDispatchPaving"
 for x in [-8.75,-6.25,-3.75,1.25,3.75,6.25,8.75]:
  var p=center+Vector3(x*side,-.02,-5.65)
  scenery.block(parent,p+Vector3(0,.36,0),Vector3(2.47,.73,.59),Masonry.wall_paint(GARDEN_STONE)).name="DispatchParapet"
  scenery.block(parent,p+Vector3(0,.75,0),Vector3(2.46,.10,.72),Masonry.wall_paint(COPING))
 dispatch_gate(scenery,parent,center+Vector3(-side*1.24,0,-5.65),view.opened,2.48)
 dispatch_desk(scenery,parent,center+Vector3(side*3.55,0,-4.56),1.72)
 for x in [-7.7,-5.15,5.8,8.1]:
  scenery.tree(parent,center+Vector3(x,-.035,-8.0),roundi(x*29.0),"observatory")

static func garden_arena(scenery,parent: Node3D,center: Vector3,view: Dictionary):
 var side=float(view.side)
 scenery.ground(parent,center+Vector3(0,-.008,-9),Vector2(32,12),0).name="StarfallGardenSoil"
 for x in [-7.2,-4.8,4.8,7.2]:
  var at=center+Vector3(x,-.02,-5.25)
  scenery.block(parent,at+Vector3(0,.38,0),Vector3(2.45,.76,.63),Masonry.wall_paint(GARDEN_STONE)).name="GardenParapet"
  scenery.block(parent,at+Vector3(0,.80,0),Vector3(2.48,.12,.81),Masonry.wall_paint(COPING))
 var entrance=grille(scenery,parent,center+Vector3(side*4.8,0,-7.9),view.opened,2.0)
 entrance.name="GardenArcade"
 for x in [-8.9,-6.4,-2.4,2.25,6.3,9.15]:
  scenery.tree(parent,center+Vector3(x,-.03,-8.9-absf(x)*.14),roundi(x*27.0),"observatory")
 var desk_pos=center+Vector3(-side*3.9,0,-4.85)
 if view.near_log:
  mirror_desk(scenery,parent,desk_pos,1.72)
  var lamp=OmniLight3D.new();lamp.name="MirrorDeskLight";parent.add_child(lamp)
  lamp.position=desk_pos+Vector3(.10,1.43,.19);lamp.light_color=WARM_GLASS
  lamp.light_energy=.74;lamp.omni_range=3.6
 else:scenery.boulder(parent,desk_pos,.43)
