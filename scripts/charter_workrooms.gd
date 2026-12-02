extends RefCounted
## Painted long views sit behind physical props and the actors' playable floor.
const KILN=preload("res://assets/art/kiln-court.webp")
const ARCHIVE=preload("res://assets/art/drowned-archive.webp")
const KilnYard=preload("res://scripts/kiln_yard.gd")
const MapSurface=preload("res://scripts/map_surface.gd")
const Fortification=preload("res://scripts/fortification.gd")
const PAPER=Color("d6c59e")
const WOOD=Color("705842")
const FRAME=Color("4f443b")
const BRASS=Color("a99b74")
const IRON=Color("474d4f")
static var planks: ShaderMaterial

static func floor_material() -> ShaderMaterial:
 if planks==null:
  planks=ShaderMaterial.new();planks.shader=preload("res://assets/shaders/print-room-floor.gdshader")
 return planks

static func type_case(scenery,parent,point: Vector3,size: float):
 var shelf=Node3D.new();shelf.name="PrintersCase";parent.add_child(shelf)
 shelf.position=point;shelf.scale=Vector3.ONE*size
 scenery.block(shelf,Vector3(0,.41,0),Vector3(.85,.82,.45),FRAME)
 for row in 4:
  for col in 2:
   var x=(col-.5)*.405;var h=.12+row*.195
   scenery.block(shelf,Vector3(x,h,.238),Vector3(.389,.174,.025),WOOD.lightened(.045*posmod(row+col,3)))
   scenery.block(shelf,Vector3(x,h,.257),Vector3(.078,.027,.021),BRASS)
 scenery.block(shelf,Vector3(0,.85,0),Vector3(.92,.055,.50),WOOD)
 for stack in 2:
  scenery.block(shelf,Vector3(-.22+stack*.36,.91,-.02+.03*stack),Vector3(.25,.077,.23),PAPER.darkened(stack*.12))
  scenery.block(shelf,Vector3(-.22+stack*.36,.952,-.02+.03*stack),Vector3(.018,.008,.23),Color("995d4d"))
 return shelf

static func side_bay(scenery,parent: Node3D,point: Vector3):
 var bay=Node3D.new();bay.name="ArchiveSideBay";parent.add_child(bay,true)
 bay.position=point;bay.rotation.y=atan2(-point.x,-point.z)
 var stone=Fortification.wall_paint(Color("7e7c71"))
 var oak=scenery.building_material(scenery.BuildingFinish.OAK)
 var shade=Color("373d3b")
 scenery.block(bay,Vector3(0,1.42,-.20),Vector3(2.42,2.84,.19),shade).name="RecessBack"
 scenery.cylinder(bay,Vector3(0,2.83,-.20),.19,1.03,shade).rotation.x=PI*.5
 scenery.block(bay,Vector3(0,.14,.16),Vector3(2.87,.28,.67),stone).name="BayPlinth"
 for side in [-1,1]:
  var x=side*1.19
  for row in 7:
   scenery.block(bay,Vector3(x,.39+row*.39,.13),Vector3(.37,.376,.49),stone)
  scenery.block(bay,Vector3(x,2.92,.12),Vector3(.49,.20,.53),stone)
 var arch=scenery.arch_span(bay,Vector3(0,3.02,.12),1.00,.31,.41)
 arch.material_override=stone
 for height in [1.15,1.83,2.50]:
  scenery.block(bay,Vector3(0,height,.18),Vector3(2.15,.09,.58),oak)
  for bundle in 4:
   var x=(bundle-1.5)*.48
   var stack=scenery.block(bay,Vector3(x,height+.117,.16+.03*(bundle%3)),Vector3(.34,.132,.36),PAPER.darkened(.13+(bundle%3)*.039))
   stack.rotation.y=-.11+bundle*.069
   scenery.block(bay,stack.position+Vector3.UP*.070,Vector3(.033,.013,.36),Color("765a44")).rotation.y=stack.rotation.y
 type_case(scenery,bay,Vector3(0,.28,.14),1.0)

static func press(scenery,parent,point: Vector3,size: float):
 var press_body=Node3D.new();press_body.name="PrintingPress";parent.add_child(press_body)
 press_body.position=point;press_body.scale=Vector3.ONE*size
 scenery.block(press_body,Vector3(0,.14,0),Vector3(1.3,.28,.88),Color("78776d"))
 for x in [-.48,.48]:
  scenery.block(press_body,Vector3(x,.92,0),Vector3(.15,1.35,.23),FRAME)
  scenery.block(press_body,Vector3(x,.37,0),Vector3(.22,.22,.67),WOOD)
 scenery.block(press_body,Vector3(0,1.51,0),Vector3(1.19,.17,.27),WOOD)
 scenery.block(press_body,Vector3(0,.60,.17),Vector3(1.12,.12,.81),WOOD)
 scenery.block(press_body,Vector3(0,.69,.24),Vector3(.67,.033,.43),PAPER)
 scenery.block(press_body,Vector3(0,.92,.08),Vector3(.71,.12,.52),FRAME)
 scenery.cylinder(press_body,Vector3(0,1.41,.06),.89,.059,Color("473f35"))
 for n in 6:scenery.cylinder(press_body,Vector3(0,1.02+n*.073,.06),.025,.082,BRASS)
 var lever=scenery.block(press_body,Vector3(.11,1.69,.07),Vector3(.82,.049,.054),WOOD)
 lever.rotation.y=-.32
 return press_body

static func archive_map(scenery,parent,game):
 var board=game.board_size()
 var foundation=Fortification.wall_paint(Color("716e62"))
 scenery.block(parent,Vector3((board.x-1)*.5,.09,-2.24),Vector3(board.x+1,.46,.43),foundation).name="ArchiveOuterFoundation"
 scenery.block(parent,Vector3(board.x+.95,.08,(board.y-1)*.5),Vector3(.38,.43,board.y+.76),foundation)
 for x in range(1,board.x,4):
  type_case(scenery,parent,Vector3(x,-.08,-1.15),1.5)
  if x<board.x-1:type_case(scenery,parent,Vector3(x+1.23,-.08,-1.30),1.38)
  archive_pier(scenery,parent,Vector3(x-.63,-.15,-1.76),.67)
 press(scenery,parent,Vector3(board.x*.54,-.08,-1.87),1.9)
 for z in range(0,board.y,3):
  var case_side=type_case(scenery,parent,Vector3(board.x+.33,-.08,z),1.32)
  case_side.rotation.y=-PI*.5
 for site in archive_rolls(game):
  var tile=Vector2i(site.position[0],site.position[1])
  muster_desk(scenery,parent,Vector3(tile.x+.29,MapSurface.height_at(game,tile),tile.y-.30),.67,site.id,game.site_scene_token(site) in game.story_seen)
 for site in game.info().get("site_scenes",[]):
  if not site.has("escort"):continue
  var tile=Vector2i(site.escort.shelter[0],site.escort.shelter[1])
  bindery_stove(scenery,parent,Vector3(tile.x-.32,MapSurface.height_at(game,tile),tile.y+.24),.63)

static func archive_span(scenery,parent: Node3D,game,tile: Vector2i,at: Vector3):
 var span=Node3D.new();span.name="ArchiveBridge_%d_%d"%[tile.x,tile.y];parent.add_child(span)
 span.position=at
 var east_west=[Vector2i.LEFT,Vector2i.RIGHT].all(func(offset):return game.terrain(tile+offset) not in ["#","~"])
 var north_south=[Vector2i.UP,Vector2i.DOWN].all(func(offset):return game.terrain(tile+offset) not in ["#","~"])
 if north_south and not east_west:span.rotation.y=PI*.5
 var decking=scenery.building_material(scenery.BuildingFinish.DECK_WOOD)
 var height=MapSurface.BRIDGE_HEIGHT
 for plank in 7:scenery.block(span,Vector3((plank-3)*.138,height-.037,0),Vector3(.130,.074,.88),decking)
 for side in [-1,1]:
  var z=side*.44
  scenery.block(span,Vector3(0,height+.018,z),Vector3(.98,.047,.095),FRAME)
  for x in [-.42,.42]:
   scenery.block(span,Vector3(x,height+.122,z),Vector3(.066,.25,.066),FRAME)
   scenery.block(span,Vector3(x,height+.25,z),Vector3(.075,.023,.078),BRASS)
  scenery.block(span,Vector3(0,height+.213,z),Vector3(.94,.035,.035),IRON)

static func archive_rolls(game) -> Array:
 return game.info().get("site_scenes",[]).filter(func(site):return not site.get("stop_reserve","").is_empty())

static func archive_context(game,midpoint: Vector2,axis: Vector2) -> Dictionary:
 var closest={}
 var distance=4.4
 for site in archive_rolls(game):
  var offset=Vector2(site.position[0],site.position[1])-midpoint
  if offset.length()>=distance:continue
  distance=offset.length()
  closest={"id":site.id,"x":-4.2 if offset.dot(axis)<0.0 else 4.6,"read":game.site_scene_token(site) in game.story_seen}
 return closest

static func refresh_roll(parent: Node3D,game,site: Dictionary):
 var seal=parent.get_node_or_null("MusterDesk_"+site.id+"/SignedCopies")
 if seal!=null:seal.visible=game.site_scene_token(site) in game.story_seen

static func muster_desk(scenery,parent: Node3D,at: Vector3,scale_value: float,id: String,read: bool):
 var desk=Node3D.new();desk.name="MusterDesk_"+id;parent.add_child(desk)
 desk.position=at;desk.scale=Vector3.ONE*scale_value
 var oak=scenery.building_material(scenery.BuildingFinish.OAK)
 for x in [-.35,.35]:
  for z in [-.19,.19]:scenery.block(desk,Vector3(x,.31,z),Vector3(.071,.62,.078),oak)
  scenery.block(desk,Vector3(x,.20,0),Vector3(.073,.056,.44),FRAME)
 scenery.block(desk,Vector3(0,.64,0),Vector3(.87,.083,.51),oak)
 var folio=scenery.block(desk,Vector3(-.075,.695,.045),Vector3(.41,.028,.36),PAPER)
 folio.rotation.y=.082;folio.name="MusterRoll"
 scenery.block(desk,Vector3(-.075,.712,.045),Vector3(.016,.008,.36),WOOD).rotation.y=.082
 for page in [-1,1]:
  for row in 5:scenery.block(desk,Vector3(-.075+page*.103,.714,-.083+row*.062),Vector3(.132-(row%3)*.018,.003,.008),FRAME).rotation.y=.082
 scenery.cylinder(desk,Vector3(.26,.716,-.115),.075,.045,IRON,.031)
 var seal=Node3D.new();seal.name="SignedCopies";desk.add_child(seal)
 seal.set_meta("dynamic",true);seal.visible=read
 seal.position=Vector3(.26,.72,.13)
 for offset in [-.055,.062]:
  scenery.cylinder(seal,Vector3(0,0,offset),.23,.025,PAPER).rotation.z=PI*.5
  scenery.cylinder(seal,Vector3(.017,0,offset),.025,.030,Color("a75546")).rotation.z=PI*.5

static func bindery_stove(scenery,parent: Node3D,at: Vector3,scale_value: float):
 var stove=Node3D.new();stove.name="BinderyStove";parent.add_child(stove,true)
 stove.position=at;stove.scale=Vector3.ONE*scale_value
 var stone=Fortification.wall_paint(Color("8a8578"))
 scenery.block(stove,Vector3(0,.031,0),Vector3(.64,.062,.55),stone)
 scenery.cylinder(stove,Vector3(0,.30,0),.45,.21,IRON,.19)
 scenery.block(stove,Vector3(0,.29,.194),Vector3(.236,.213,.058),Color("333337"))
 for bar in [-1,0,1]:scenery.block(stove,Vector3(bar*.062,.289,.226),Vector3(.025,.145,.015),BRASS.darkened(.35))
 scenery.cylinder(stove,Vector3(0,.54,0),.045,.225,IRON)
 scenery.cylinder(stove,Vector3(0,.74,-.115),.42,.041,IRON)
 scenery.block(stove,Vector3(.38,.216,.026),Vector3(.29,.077,.31),Color("856b51"))
 scenery.block(stove,Vector3(.38,.16,.026),Vector3(.32,.039,.32),FRAME)

static func archive_pier(scenery,parent: Node3D,at: Vector3,scale_value: float):
 var pier=Node3D.new();pier.name="ArchivePier";parent.add_child(pier,true)
 pier.position=at;pier.scale=Vector3.ONE*scale_value
 var stone=Fortification.wall_paint(Color("85847f"))
 var trim=Fortification.wall_paint(Color("a9a49a"))
 scenery.block(pier,Vector3(0,.20,0),Vector3(.79,.40,.68),stone)
 scenery.block(pier,Vector3(0,2.03,0),Vector3(.53,3.35,.45),stone)
 for height in [.49,1.09,3.61]:scenery.block(pier,Vector3(0,height,0),Vector3(.66,.089,.55),trim)
 scenery.block(pier,Vector3(0,3.88,0),Vector3(.94,.41,.68),trim)

static func arena(scenery,parent,center: Vector3,setting: String,terrain: String,context: Dictionary):
 var archive=setting=="print_room"
 var room=Node3D.new();parent.add_child(room);room.name="DrownedArchive" if archive else "KilnCourt";room.position=center
 var loading_yard=not archive and context.get("kiln_loading_yard",false)
 var surface: Material=floor_material() if archive else scenery.ground_material(1,true,true)
 scenery.ground(room,Vector3(0,-.015,0),Vector2(60,60),3,surface).name="WorkroomFloor"
 if loading_yard:KilnYard.loading_ovens(scenery,room)
 else:
  var painted=ShaderMaterial.new();painted.shader=preload("res://assets/shaders/workroom-paint.gdshader")
  painted.set_shader_parameter("painting",ARCHIVE if archive else KILN)
  painted.set_shader_parameter("archive",archive);painted.set_shader_parameter("arena_center",center)
  var view=CylinderMesh.new();view.top_radius=18;view.bottom_radius=18;view.height=23;view.radial_segments=48;view.cap_top=false;view.cap_bottom=false
  var backdrop=scenery.mesh(room,view,Vector3(0,10.9,0),Vector3.ONE,painted)
  backdrop.name="PaintedLongView";backdrop.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 if archive:
  press(scenery,room,Vector3(-7.2,.01,-5.5),1.38)
  for n in 4:type_case(scenery,room,Vector3(2.7+n*1.32,0,-4.7+n*.08),1.45)
  var water=scenery.mesh(room,scenery.plane_shape(Vector2(18,.92)),Vector3(-1,.002,-4.75),Vector3.ONE,scenery.water_material("archive"));water.name="FloodedAisle"
  var stone=Fortification.wall_paint(Color("74736a"))
  for z in [-5.24,-4.26]:scenery.block(room,Vector3(-1,.09,z),Vector3(18.12,.22,.17),stone).name="ArchiveFloodCurb"
  for x in [-11,-5.3,1.45,8.6,13.5]:archive_pier(scenery,room,Vector3(x,0,-8.7),1.30)
  scenery.block(room,Vector3(1.3,5.38,-8.7),Vector3(26.1,.37,.82),stone).name="ArchiveGalleryBeam"
  for side in [-1,1]:
   for depth in [-7.4,-2.7]:side_bay(scenery,room,Vector3(side*sqrt(17.1*17.1-depth*depth),0,depth))
  var roll=context.get("archive_roll",{})
  if not roll.is_empty():muster_desk(scenery,room,Vector3(roll.x,.015,-3.78),1.53,roll.id,roll.read)
  bindery_stove(scenery,room,Vector3(-6.0,.01,-6.65),1.35)
  if terrain=="=":
   for n in 17:scenery.block(room,Vector3((n-8)*.78,.008,0),Vector3(.75,.022,2.35),WOOD.lightened(.025*posmod(n,4)))
   scenery.block(room,Vector3(0,.24,-1.30),Vector3(13.7,.12,.14),FRAME)
   for x in [-6.3,-3.15,0,3.15,6.3]:scenery.block(room,Vector3(x,.14,-1.30),Vector3(.13,.28,.15),IRON)
 else:
  for pile in 3:
   for row in 3:
    for n in 3:
     scenery.block(room,Vector3(-6.4+pile*1.57+n*.45+(row%2)*.12,.116+row*.222,-4.0-pile*.39),Vector3(.43,.215,.45),Color("a56a4e").darkened(.045*posmod(pile+n+row,4)))
  if context.get("wagon_delivery",false):
   scenery.Valley.Orders.granary_wagon(scenery,room,Vector3(3.52,.01,-4.65))
  else:scenery.cart(room,Vector3(5.25,0,-4.2))
  for i in 3:scenery.barrel(room,Vector3(2.8+i*.71,0,-5.0),.76)
  var delivery_desk_x=context.get("delivery_desk_x",INF)
  if is_finite(delivery_desk_x):KilnYard.delivery_desk(scenery,room,Vector3(delivery_desk_x,0,-3.37),1.75)
