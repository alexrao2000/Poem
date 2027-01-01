extends RefCounted
## Painted long views sit behind physical props and the actors' playable floor.
const KILN=preload("res://assets/art/kiln-court.webp")
const KILN_SKYLINE=preload("res://assets/art/kiln-court-skyline.webp")
const ARCHIVE=preload("res://assets/art/drowned-archive.webp")
const EAST_STACKS=preload("res://assets/art/archive-east-stacks.webp")
const TIMBER_ATLAS=preload("res://assets/art/plaster-timber-v1.png")
const EAST_STACKS_LIGHT={"sun":"c9d7d9","energy":.55,"ambient":.50,"top":"435355","horizon":"7c7364","haze":.14}
const KilnYard=preload("res://scripts/kiln_yard.gd")
const MapSurface=preload("res://scripts/map_surface.gd")
const Fortification=preload("res://scripts/fortification.gd")
const NightSignal=preload("res://scripts/night_signal.gd")
const ArchiveCabinetSight=preload("res://scripts/archive_cabinet_sight.gd")
const PAPER=Color("d6c59e")
const WOOD=Color("705842")
const FRAME=Color("4f443b")
const BRASS=Color("a99b74")
const IRON=Color("474d4f")
const LEATHER=Color("995d4d")
static var planks: ShaderMaterial

static func floor_material() -> ShaderMaterial:
 if planks==null:
  planks=ShaderMaterial.new();planks.shader=preload("res://assets/shaders/print-room-floor.gdshader")
  planks.set_shader_parameter("timber_atlas",TIMBER_ATLAS)
 return planks

static func type_case(scenery,parent,point: Vector3,size: float):
 var shelf=Node3D.new();shelf.name="PrintersCase";parent.add_child(shelf)
 shelf.position=point;shelf.scale=Vector3.ONE*size
 if not scenery.batching_enabled:
  build_type_case(scenery,shelf)
 elif scenery.print_case_meshes.is_empty():
  # Bake the cabinet at unit size once. Each copy joins its own landscape's
  # static batches with the original drawer, wood, and paper materials.
  build_type_case(scenery,shelf)
  scenery.batcher.combine(shelf,false)
  shelf.remove_meta("batch_stats")
  for part in shelf.get_children():
   part.remove_meta("static_batch")
   scenery.print_case_meshes.append({"mesh":part.mesh,"material":part.material_override})
 else:
  for part in scenery.print_case_meshes:
   scenery.mesh(shelf,part.mesh,Vector3.ZERO,Vector3.ONE,part.material)
 if parent.has_meta(ArchiveCabinetSight.FIELD_META):
  var cabinets=parent.get_meta(ArchiveCabinetSight.FIELD_META)
  if cabinets.reaches(point):
   for part in shelf.get_children():part.material_override=cabinets.paint(part.material_override)
 return shelf

static func build_type_case(scenery,shelf: Node3D):
 scenery.block(shelf,Vector3(0,.43,0),Vector3(.85,.76,.43),FRAME)
 scenery.block(shelf,Vector3(0,.034,0),Vector3(.88,.068,.47),FRAME).name="Plinth"
 for side in [-1,1]:
  scenery.block(shelf,Vector3(side*.426,.43,0),Vector3(.028,.73,.448),WOOD)
 scenery.block(shelf,Vector3(0,.810,0),Vector3(.885,.038,.467),FRAME)
 scenery.block(shelf,Vector3(0,.849,0),Vector3(.92,.054,.50),WOOD).name="MouldedTop"
 for row in 4:
  for col in 2:
   var x=(col-.5)*.405;var h=.156+row*.175
   var drawer=WOOD.lightened(.045*posmod(row+col,3))
   scenery.block(shelf,Vector3(x,h,.227),Vector3(.383,.157,.026),drawer)
   scenery.block(shelf,Vector3(x,h+.036,.244),Vector3(.062,.028,.009),BRASS).name="TypeLabel"
   for end in [-1,1]:
    scenery.block(shelf,Vector3(x+end*.038,h-.025,.248),Vector3(.018,.020,.018),BRASS)
   scenery.block(shelf,Vector3(x,h-.028,.262),Vector3(.090,.012,.013),BRASS).name="DrawerPull"
 bound_register(scenery,shelf,Vector3(-.219,.876,-.022),-.14,LEATHER,PAPER.darkened(.12))
 bound_register(scenery,shelf,Vector3(.158,.876,.040),.19,FRAME,PAPER)

static func bound_register(scenery,shelf: Node3D,base: Vector3,heading: float,cover: Color,pages: Color):
 var book_basis=Basis(Vector3.UP,heading)
 for board_height in [.010,.066]:
  scenery.block(shelf,base+Vector3.UP*board_height,Vector3(.252,.018,.215),cover).rotation.y=heading
 scenery.block(shelf,base+Vector3.UP*.038,Vector3(.216,.040,.189),pages).rotation.y=heading
 scenery.block(shelf,base+book_basis*Vector3(-.112,.039,0),Vector3(.028,.070,.216),cover).rotation.y=heading
 for band in [-.068,.068]:
  scenery.block(shelf,base+book_basis*Vector3(-.078,.077,band),Vector3(.062,.008,.018),BRASS).rotation.y=heading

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
 archive_rear_gallery(scenery,parent,board)
 archive_spillway(scenery,parent,game)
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
 var proof=plate_proof(game.info())
 if not proof.is_empty():
  var site=Vector2i(proof.position[0],proof.position[1])
  copper_table(scenery,parent,Vector3(site.x-.29,MapSurface.height_at(game,site),site.y+.29),.57,game.site_scene_token(proof) in game.story_seen)
 var stack=counterproof(game.info())
 if not stack.is_empty():
  var tile=Vector2i(stack.position[0],stack.position[1])
  var at=Vector3(tile.x+.30,MapSurface.height_at(game,tile),tile.y-.32)
  engraving_bench(scenery,parent,at,.49)
 var approach=game.forward_approach(game.info(),game.story_seen)
 if approach.get("token","")==game.Outcomes.token(game.chapter-1,"procession_reader"):
  var tile=game.Winch.point(approach.positions[0])
  readers_stair(scenery,parent,Vector3(tile.x-.19,MapSurface.height_at(game,tile),tile.y))
 var lamps={}
 if game.Fog.active(game):
  var seen=game.Fog.sight(game)
  for site in NightSignal.stations(game.info()):
   var tile=Vector2i(site.position[0],site.position[1])
   var at=Vector3(tile.x-.31,MapSurface.height_at(game,tile),tile.y-.29)
   var lamp=archive_lamp(scenery,parent,at,.72,NightSignal.lit(game,site))
   lamp.visible=seen.has(tile)
   lamps[tile]=lamp
 parent.set_meta("archive_lamps",lamps)

static func archive_rear_gallery(scenery,parent,board: Vector2i):
 var gallery=Node3D.new();gallery.name="ArchiveRearGallery";parent.add_child(gallery)
 gallery.position.z=-2.94
 var stone=Fortification.wall_paint(Color("79786e"))
 var damp=Fortification.wall_paint(Color("575c53"))
 var trim=Fortification.wall_paint(Color("827c6d"))
 var count=maxi(1,roundi(board.x/5.4))
 var pitch=float(board.x)/count
 var radius=minf(1.82,pitch*.34)
 var spring=1.53
 var roof=spring+radius+.29
 var middle=(board.x-1)*.5
 scenery.block(gallery,Vector3(middle,roof*.49,-.70),Vector3(board.x+.38,roof*.98,.22),damp).name="ArchiveFarWall"
 scenery.block(gallery,Vector3(middle,.03,-.28),Vector3(board.x+.38,.27,1.39),stone)
 scenery.block(gallery,Vector3(middle,roof+.10,-.23),Vector3(board.x+.47,.25,1.52),trim).name="ArchiveGalleryCoping"
 for index in count+1:
  var x=-.50+index*pitch
  scenery.block(gallery,Vector3(x,spring*.44,0),Vector3(.70,spring,.73),stone)
  scenery.block(gallery,Vector3(x,spring-.16,.03),Vector3(.84,.21,.84),trim)
 for index in count:
  var x=-.50+(index+.5)*pitch
  var opening=scenery.arch_span(gallery,Vector3(x,spring,0),radius,.29,.66)
  opening.material_override=stone
  for side in [-1,1]:
   scenery.block(gallery,Vector3(x+side*(radius+.155),spring*.48,.0),Vector3(.31,spring,.66),stone)

static func archive_spillway(scenery,parent,game):
 var board=game.board_size()
 var spill=Node3D.new();spill.name="ArchiveSpillway";parent.add_child(spill)
 var water=scenery.water_material("archive")
 var stone=Fortification.wall_paint(Color("686960"))
 var cap=Fortification.wall_paint(Color("8c8775"))
 var reach=3.5
 var waterline=scenery.MAP_WATER_LEVEL
 var rear=-2.70
 var front=board.y-.5
 var outer_west=-.5-reach
 var outer_south=front+reach
 var outer_east=board.x+.30
 var mid_x=(outer_west+outer_east)*.5
 var inlet=Vector2(reach,front-rear)
 var outlet=Vector2(outer_east-outer_west,reach)
 scenery.mesh(spill,scenery.plane_shape(inlet),Vector3(outer_west+reach*.5,waterline,(rear+front)*.5),Vector3.ONE,water).name="ArchiveWestWater"
 scenery.mesh(spill,scenery.plane_shape(outlet),Vector3(mid_x,waterline,(front+outer_south)*.5),Vector3.ONE,water).name="ArchiveSouthWater"
 scenery.block(spill,Vector3(outer_west,.03,(rear+outer_south)*.5),Vector3(.36,.36,outer_south-rear),stone).name="ArchiveWestRetainingWall"
 scenery.block(spill,Vector3(mid_x,.03,outer_south),Vector3(outlet.x,.36,.36),stone).name="ArchiveSouthRetainingWall"
 for south in [false,true]:
  var span=board.x if south else board.y
  var step=Vector3(1,0,0) if south else Vector3(0,0,1)
  var edge=Vector3(0,.035,board.y-.39) if south else Vector3(-.61,.035,0)
  var bounds=Vector3(.98,.23,.22) if south else Vector3(.22,.23,.98)
  for index in span:
   var tile=Vector2i(index,board.y-1) if south else Vector2i(0,index)
   # Open channels carry straight through the wall to the outside water.
   if game.terrain(tile) in ["~","="]:continue
   var point=edge+step*index
   scenery.block(spill,point,bounds,stone).name="ArchiveBank"
   scenery.block(spill,point+Vector3.UP*.131,Vector3(bounds.x,.08,bounds.z),cap)

static func readers_stair(scenery,parent,at: Vector3):
 var stair=Node3D.new();stair.name="ReadersStair";parent.add_child(stair)
 stair.position=at
 var stone=Fortification.wall_paint(Color("7b8074"))
 var edge=Fortification.wall_paint(Color("9d9986"))
 for step in range(6):
  var rise=.096*(step+1)
  var x=.19-.107*step
  scenery.block(stair,Vector3(x,rise*.5,0),Vector3(.123,rise,.70),stone)
  scenery.block(stair,Vector3(x+.050,rise-.013,0),Vector3(.034,.026,.71),edge)
 for z in [-.39,.39]:
  for post in [Vector2(.235,.09),Vector2(-.035,.32),Vector2(-.303,.58)]:
   scenery.block(stair,Vector3(post.x,post.y+.18,z),Vector3(.027,.37,.027),IRON)
  scenery.timber_span(stair,Vector3(.235,.46,z),Vector3(-.303,.95,z),Vector2(.027,.031),scenery.material(IRON))
 for z in [-.115,.09]:
  var slip=scenery.block(stair,Vector3(-.35,.68,z),Vector3(.023,.153,.127),PAPER)
  slip.rotation.x=z*.8

static func archive_lamp(scenery,parent: Node3D,at: Vector3,extent: float,opened: bool) -> Node3D:
 var stand=Node3D.new();stand.name="ArchiveShutterLamp";stand.set_meta("dynamic",true)
 parent.add_child(stand,true);stand.position=at;stand.scale=Vector3.ONE*extent
 scenery.block(stand,Vector3(0,.07,0),Vector3(.46,.14,.42),scenery.detail_material(3))
 scenery.cylinder(stand,Vector3(0,.16,0),.08,.14,IRON,.10)
 scenery.cylinder(stand,Vector3(0,.52,0),.68,.042,IRON,.052)
 scenery.cylinder(stand,Vector3(0,.80,0),.048,.145,BRASS,.108)
 for side in [-1,1]:
  scenery.timber_span(stand,Vector3(0,.53,0),Vector3(side*.18,.77,0),Vector2(.037,.033),scenery.material(IRON))
 var box=Node3D.new();box.name="Hood";stand.add_child(box);box.position=Vector3(0,1.03,0)
 scenery.block(box,Vector3(0,0,-.095),Vector3(.43,.35,.075),IRON)
 scenery.block(box,Vector3(0,-.181,.005),Vector3(.48,.045,.32),BRASS)
 scenery.block(box,Vector3(0,.181,.005),Vector3(.51,.054,.35),IRON)
 scenery.cylinder(box,Vector3(0,.234,-.014),.06,.141,BRASS,.119)
 var glass=StandardMaterial3D.new();glass.roughness=.46;glass.emission_enabled=true;glass.emission=Color("ffc672")
 glass.albedo_color=Color("ffc784" if opened else "675347");glass.emission_energy_multiplier=1.4 if opened else 0.0
 scenery.block(box,Vector3(0,0,.008),Vector3(.32,.288,.14),glass).name="Lens"
 for side in [-1,1]:
  var shutter=Node3D.new();shutter.name="LeftShutter" if side<0 else "RightShutter"
  box.add_child(shutter);shutter.position=Vector3(side*.208,0,.132)
  shutter.rotation.y=side*1.12 if opened else 0.0
  scenery.block(shutter,Vector3(-side*.103,0,0),Vector3(.205,.332,.042),IRON)
  for y in [-.12,.12]:scenery.block(shutter,Vector3(-side*.103,y,.022),Vector3(.177,.018,.016),BRASS)
  scenery.cylinder(shutter,Vector3(-side*.145,.025,.033),.034,.023,BRASS).rotation.x=PI*.5
 var glow=OmniLight3D.new();glow.name="LampLight";box.add_child(glow)
 glow.position=Vector3(0,.03,.19);glow.light_color=Color("ffbe71")
 glow.omni_range=3.05;glow.light_energy=1.45 if opened else 0.0
 return stand

static func open_archive_lamp(lamp: Node3D) -> Tween:
 var hood=lamp.get_node("Hood")
 var glass=hood.get_node("Lens").material_override
 var motion=lamp.create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
 motion.tween_property(hood.get_node("LeftShutter"),"rotation:y",-1.12,.44)
 motion.tween_property(hood.get_node("RightShutter"),"rotation:y",1.12,.44)
 motion.tween_property(glass,"albedo_color",Color("ffc784"),.32).set_delay(.10)
 motion.tween_property(glass,"emission_energy_multiplier",1.4,.32).set_delay(.10)
 motion.tween_property(hood.get_node("LampLight"),"light_energy",1.45,.32).set_delay(.10)
 return motion

static func plate_proof(level: Dictionary) -> Dictionary:
 for site in level.get("site_scenes",[]):
  if site.id=="plate_proof":return site
 return {}

static func counterproof(level: Dictionary) -> Dictionary:
 for site in level.get("site_scenes",[]):
  if site.id=="counterproof_box" and site.has("chest"):return site
 return {}

static func stack_context(game,midpoint: Vector2,axis: Vector2) -> Dictionary:
 var site=counterproof(game.info())
 if site.is_empty():return {}
 var offset=Vector2(site.position[0],site.position[1])-midpoint
 if offset.length()>8.3:return {}
 return {"bench_x":-5.2 if offset.dot(axis)<0 else 5.2}

static func engraving_bench(scenery,parent: Node3D,at: Vector3,size: float):
 var bench=Node3D.new();bench.name="CopperEngravingBench";parent.add_child(bench)
 bench.position=at;bench.scale=Vector3.ONE*size;bench.rotation.y=.18
 var oak=scenery.building_material(scenery.BuildingFinish.OAK)
 for x in [-.65,.65]:
  for z in [-.27,.27]:scenery.block(bench,Vector3(x,.39,z),Vector3(.13,.78,.13),oak)
  scenery.block(bench,Vector3(x,.28,0),Vector3(.105,.088,.66),oak)
 scenery.block(bench,Vector3(0,.78,0),Vector3(1.67,.13,.83),oak)
 var plate=scenery.block(bench,Vector3(-.29,.866,.095),Vector3(.59,.04,.41),Color("a57757"))
 plate.name="PracticePlate";plate.rotation.y=-.12
 for line in 4:
  scenery.block(plate,Vector3(-.11+line*.074,.023,.02),Vector3(.021,.005,.29),FRAME).rotation.y=.40
 for x in [.25,.42,.59]:
  var tool=scenery.block(bench,Vector3(x,.856,.13),Vector3(.041,.029,.38),IRON)
  tool.name="EngravingChisel";tool.rotation.y=.12+x*.2
  scenery.cylinder(bench,tool.position+Vector3(0,.007,-.17),.16,.028,WOOD).rotation.x=PI*.5
 for side in [-1,1]:
  scenery.block(bench,Vector3(side*.53,.055,0),Vector3(.34,.11,.78),Color("76746c"))

static func plate_context(game,midpoint: Vector2,axis: Vector2) -> Dictionary:
 var site=plate_proof(game.info())
 if site.is_empty() or midpoint.y<11.5:return {}
 var offset=Vector2(site.position[0],site.position[1])-midpoint
 return {"table_x":-4.3 if offset.dot(axis)<0 else 4.2,"copied":game.site_scene_token(site) in game.story_seen}

static func refresh_proof(parent: Node3D,game,site: Dictionary):
 if site.id!="plate_proof":return
 var copy=parent.get_node_or_null("PlateProofTable/ProofSheet")
 if copy!=null:copy.visible=game.site_scene_token(site) not in game.story_seen

static func copper_table(scenery,parent: Node3D,at: Vector3,scale_value: float,copied: bool):
 var table=Node3D.new();table.name="PlateProofTable";parent.add_child(table)
 table.position=at;table.scale=Vector3.ONE*scale_value;table.rotation.y=-.11
 var oak=scenery.building_material(scenery.BuildingFinish.OAK)
 for x in [-.48,.48]:
  for z in [-.26,.26]:scenery.block(table,Vector3(x,.46,z),Vector3(.101,.92,.099),oak)
  scenery.block(table,Vector3(x,.25,0),Vector3(.078,.073,.50),FRAME)
 scenery.block(table,Vector3(0,.82,0),Vector3(1.18,.105,.72),oak)
 scenery.block(table,Vector3(-.08,.889,0),Vector3(.80,.031,.57),Color("a87755")).name="CopperSurvey"
 for stroke in [Vector4(-.34,-.10,-.19,-.06),Vector4(-.19,-.06,.01,-.11),Vector4(.01,-.11,.24,-.06),Vector4(-.06,-.20,-.04,.17)]:
  scenery.timber_span(table,Vector3(stroke.x,.910,stroke.y),Vector3(stroke.z,.910,stroke.w),Vector2(.018,.011),scenery.material(FRAME))
 var copy=scenery.block(table,Vector3(.16,.921,.10),Vector3(.51,.017,.305),PAPER)
 copy.name="ProofSheet";copy.rotation.y=.12;copy.visible=not copied;copy.set_meta("dynamic",true)
 scenery.cylinder(table,Vector3(.44,.94,-.204),.104,.046,IRON,.037).name="ProofInk"

static func plate_vault(scenery,room: Node3D,terrain: String,context: Dictionary):
 var masonry=Fortification.wall_paint(Color("777b75"))
 var mortar=Fortification.wall_paint(Color("626663"))
 var cap=Fortification.wall_paint(Color("8a8980"))
 scenery.block(room,Vector3(0,3.8,-16.0),Vector3(39,7.6,.47),mortar).name="VaultRearWall"
 for x in [-19.4,19.4]:
  scenery.block(room,Vector3(x,3.8,-2.0),Vector3(.52,7.6,28.1),mortar)
  scenery.block(room,Vector3(x,1.19,-2.0),Vector3(.67,.24,28.1),cap)
 scenery.block(room,Vector3(0,7.82,-2.0),Vector3(39.5,.39,28.1),masonry).name="VaultCeiling"
 for x in [-15.0,-9.5,-4.0,1.5,7.0,12.5,18.0]:
  archive_pier(scenery,room,Vector3(x,0,-10.0),1.26)
  scenery.block(room,Vector3(x,5.41,-10),Vector3(1.05,.34,1.05),cap)
 for x in [-12.25,-6.75,-1.25,4.25,9.75,15.25]:
  scenery.arch_span(room,Vector3(x,4.35,-9.87),2.36,.38,.52).material_override=masonry
  scenery.block(room,Vector3(x,1.84,-15.58),Vector3(3.50,3.69,.33),Fortification.wall_paint(Color("454d4d")))
  for family in 2:
   var shelf=type_case(scenery,room,Vector3(x-.79+family*1.54,0,-13.80),1.69)
   shelf.rotation.y=(family-.5)*.10
 for z in [-3.8,-9.5,-13.0]:
  scenery.block(room,Vector3(0,7.15,z),Vector3(38,.38,.55),FRAME)
 var intake=scenery.mesh(room,scenery.plane_shape(Vector2(35.5,2.32)),Vector3(0,.002,-6.56),Vector3.ONE,scenery.water_material("archive"))
 intake.name="PlateVaultIntake"
 for z in [-7.74,-5.38]:scenery.block(room,Vector3(0,.061,z),Vector3(37,.14,.24),masonry)
 for x in [-10.7,10.4]:
  scenery.bridge(room,Vector3(x,0,-6.56),true).scale=Vector3(2.76,1.3,1.83)
 var glow=StandardMaterial3D.new();glow.albedo_color=Color("ffd5a0");glow.emission_enabled=true;glow.emission=Color("ffa756")
 for x in [-8.0,1.5,10.6]:
  var sconce=Vector3(x,3.55,-8.6)
  scenery.cylinder(room,sconce+Vector3.UP*.37,.83,.046,IRON)
  var lamp=scenery.cylinder(room,sconce,.35,.15,Color("725741"),.095)
  var flame=OmniLight3D.new();flame.name="VaultLamp";room.add_child(flame,true);flame.position=lamp.position-Vector3.UP*.17
  flame.light_color=Color("f6bd7f");flame.light_energy=1.26;flame.omni_range=12.0
  scenery.cylinder(room,sconce-Vector3.UP*.18,.056,.092,Color("ffd5a0")).material_override=glow
 copper_table(scenery,room,Vector3(context.table_x,.015,-4.35),1.64,context.copied)
 if terrain=="=":scenery.arena_deck(room,Vector3.ZERO)

static func stacks_arena(scenery,room: Node3D,stack: Dictionary,terrain: String):
 var backdrop=archive_long_view(scenery,room,EAST_STACKS)
 backdrop.name="StackHallPaintedView"
 backdrop.material_override.set_shader_parameter("painting_direction",Vector2(0,-1))
 backdrop.material_override.set_shader_parameter("painting_span",Vector2(2.16,1.08))
 var stone_color=Color("666252")
 var stone=Fortification.wall_paint(stone_color)
 var piers=[-14.7,-7.8,-.9,6.0,12.9]
 for x in piers:archive_pier(scenery,room,Vector3(x,0,-10.6),1.03,stone_color,Color("877a64"))
 for bay in range(piers.size()-1):
  var arch=scenery.arch_span(room,Vector3((piers[bay]+piers[bay+1])*.5,3.45,-10.6),3.02,.44,.68)
  arch.material_override=stone;arch.name="StackHallArch%d"%bay
 for side in [-1,1]:side_bay(scenery,room,Vector3(side*13.4,0,-9.9))
 var channel=scenery.mesh(room,scenery.plane_shape(Vector2(38,2.8)),Vector3(0,.003,-6.55),Vector3.ONE,scenery.water_material("archive"))
 channel.name="StackHallIntake"
 for depth in [-7.99,-5.12]:scenery.block(room,Vector3(0,.062,depth),Vector3(38.3,.20,.24),stone)
 for x in [-8.0,8.0]:
  scenery.bridge(room,Vector3(x,-.025,-6.55),true).scale=Vector3(3.15,1.05,1.59)
 var wick=StandardMaterial3D.new()
 wick.albedo_color=Color("ffda9f");wick.emission_enabled=true;wick.emission=Color("ffb457")
 for x in [-5.35,6.2]:
  var glow=OmniLight3D.new();glow.name="StackHallLamp";room.add_child(glow,true)
  glow.position=Vector3(x,3.05,-4.6)
  glow.light_color=Color("ffd6a3");glow.light_energy=1.24;glow.omni_range=10.4
  scenery.cylinder(room,glow.position+Vector3.UP*1.6,3.2,.022,IRON)
  scenery.cylinder(room,glow.position-Vector3.UP*.15,.19,.18,BRASS,.12)
  scenery.cylinder(room,glow.position,.16,.059,PAPER,.025).material_override=wick
 engraving_bench(scenery,room,Vector3(stack.bench_x,.015,-4.17),1.73)
 if terrain=="=":scenery.arena_deck(room,Vector3.ZERO)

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

static func crossing_context(game,first: Vector2i,second: Vector2i,axis: Vector2) -> Dictionary:
 var midpoint=Vector2(first+second)*.5
 var tiles=[first,second]
 if first.x==second.x or first.y==second.y:
  var direction=(second-first).sign()
  for step in range(1,absi(second.x-first.x)+absi(second.y-first.y)):
   tiles.append(first+direction*step)
 var chosen=Vector2i(-1,-1)
 var nearest=INF
 for tile in tiles:
  if game.terrain(tile)!="=":continue
  var distance=midpoint.distance_squared_to(Vector2(tile))
  if distance>=nearest:continue
  chosen=tile
  nearest=distance
 if chosen.x<0:return {}
 return {"tile":chosen,"x":clampf((Vector2(chosen)-midpoint).dot(axis)*1.6,-4.25,4.25)}

static func gallery_crossing(scenery,room: Node3D,x: float):
 var half_channel=1.79
 var stone=Fortification.wall_paint(Color("726f62"))
 var wet_stone=Fortification.wall_paint(Color("454e4d"))
 var channel=Node3D.new();channel.name="UpperGalleryCrossing";room.add_child(channel)
 channel.position.x=x
 var current=scenery.water_material("archive").duplicate()
 current.set_shader_parameter("flow_direction",Vector2(0,1))
 current.set_shader_parameter("crest_strength",.39)
 scenery.mesh(channel,scenery.plane_shape(Vector2(2*half_channel,60)),Vector3(0,-.44,0),Vector3.ONE,current).name="IntakeWater"
 for side in [-1,1]:
  var edge=x+side*half_channel
  var outer=side*30.0
  scenery.ground(room,Vector3((edge+outer)*.5,-.015,0),Vector2(absf(outer-edge),60),3,floor_material()).name="GalleryBank"
  scenery.block(channel,Vector3(side*(half_channel+.12),-.27,0),Vector3(.24,.55,60),wet_stone).name="IntakeWall"
  scenery.block(channel,Vector3(side*(half_channel+.20),-.055,0),Vector3(.25,.11,60),stone)
 var planks=scenery.building_material(scenery.BuildingFinish.DECK_WOOD)
 for n in 15:
  var plank=scenery.block(channel,Vector3((n-7)*.266,-.047,0),Vector3(.259,.094,3.28),planks)
  plank.name="GalleryPlank"
 for z in [-1.55,1.55]:
  scenery.block(channel,Vector3(0,-.14,z),Vector3(4.16,.23,.13),FRAME)
  for end in [-1,1]:
   scenery.block(channel,Vector3(end*1.80,-.029,z),Vector3(.23,.058,.15),IRON)
 for post in [-1.81,0.0,1.81]:
  scenery.block(channel,Vector3(post,.27,-1.53),Vector3(.105,.54,.105),FRAME)
  scenery.block(channel,Vector3(post,.545,-1.53),Vector3(.13,.028,.13),BRASS)
 scenery.block(channel,Vector3(0,.43,-1.53),Vector3(3.89,.081,.08),FRAME)
 scenery.block(channel,Vector3(0,.22,-1.53),Vector3(3.89,.032,.05),IRON)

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
 if id=="infirmary_ledger":
  var bottle=Color("547c75")
  scenery.cylinder(desk,Vector3(-.31,.770,-.16),.17,.065,bottle,.052).name="MedicineBottle"
  scenery.cylinder(desk,Vector3(-.31,.875,-.16),.043,.033,BRASS)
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

static func archive_pier(scenery,parent: Node3D,at: Vector3,scale_value: float,stone_color=Color("85847f"),trim_color=Color("a9a49a")):
 var pier=Node3D.new();pier.name="ArchivePier";parent.add_child(pier,true)
 pier.position=at;pier.scale=Vector3.ONE*scale_value
 var stone=Fortification.wall_paint(stone_color)
 var trim=Fortification.wall_paint(trim_color)
 scenery.block(pier,Vector3(0,.20,0),Vector3(.79,.40,.68),stone)
 scenery.block(pier,Vector3(0,2.03,0),Vector3(.53,3.35,.45),stone)
 for height in [.49,1.09,3.61]:scenery.block(pier,Vector3(0,height,0),Vector3(.66,.089,.55),trim)
 scenery.block(pier,Vector3(0,3.88,0),Vector3(.94,.41,.68),trim)

static func archive_long_view(scenery,room: Node3D,art: Texture2D) -> MeshInstance3D:
 var paint=ShaderMaterial.new();paint.shader=preload("res://assets/shaders/workroom-paint.gdshader")
 paint.set_shader_parameter("painting",art)
 paint.set_shader_parameter("archive",true)
 return scenery.painted_horizon(room,Vector3.ZERO,paint)

static func kiln_long_view(scenery,room: Node3D,loading_yard: bool):
 var paint=ShaderMaterial.new();paint.shader=preload("res://assets/shaders/arena-panorama.gdshader")
 paint.set_shader_parameter("skyline",KILN_SKYLINE)
 if loading_yard:
  paint.set_shader_parameter("horizon",.49)
  paint.set_shader_parameter("vertical_span",1.18)
 scenery.painted_horizon(room,Vector3.ZERO,paint,25.0 if loading_yard else 18.0)

static func arena(scenery,parent,center: Vector3,setting: String,terrain: String,context: Dictionary):
 var archive=setting=="print_room"
 var room=Node3D.new();parent.add_child(room);room.name="DrownedArchive" if archive else "KilnCourt";room.position=center
 var light=context.get("archive_signal",{})
 if not light.is_empty():archive_lamp(scenery,room,Vector3(light.side*3.1,.015,-3.2),1.45,light.lit)
 var loading_yard=not archive and context.get("kiln_loading_yard",false)
 var surface: Material=floor_material() if archive else scenery.ground_material(1,true,true)
 var crossing=context.get("archive_crossing",{})
 var bank=context.get("kiln_bank",0.0)
 if loading_yard and bank!=0.0:KilnYard.loading_floor(scenery,room,bank,surface)
 elif crossing.is_empty():scenery.ground(room,Vector3(0,-.015,0),Vector2(60,60),3,surface).name="WorkroomFloor"
 else:gallery_crossing(scenery,room,crossing.x)
 var stack=context.get("archive_counterproof",{})
 if archive and not stack.is_empty():
  stacks_arena(scenery,room,stack,terrain)
  return
 var vault=context.get("archive_plate_vault",{})
 if archive and not vault.is_empty():
  plate_vault(scenery,room,terrain,vault)
  return
 if archive:archive_long_view(scenery,room,ARCHIVE)
 else:
  # The loading yard’s outer sheds sit beyond the normal court panorama.
  kiln_long_view(scenery,room,loading_yard)
  if loading_yard:KilnYard.loading_ovens(scenery,room)
 if archive:
  var crossing_x=crossing.get("x",0.0)
  press(scenery,room,Vector3(minf(-7.2,crossing_x-3.2),.01,-5.5),1.38)
  var cases_x=maxf(2.7,crossing_x+2.47)
  for n in 4:type_case(scenery,room,Vector3(cases_x+n*1.32,0,-4.7+n*.08),1.45)
  var stone=Fortification.wall_paint(Color("74736a"))
  if crossing.is_empty():
   var water=scenery.mesh(room,scenery.plane_shape(Vector2(18,.92)),Vector3(-1,.002,-4.75),Vector3.ONE,scenery.water_material("archive"));water.name="FloodedAisle"
   for z in [-5.24,-4.26]:scenery.block(room,Vector3(-1,.09,z),Vector3(18.12,.22,.17),stone).name="ArchiveFloodCurb"
  for x in [-11,-5.3,1.45,8.6,13.5]:
   var support_x=x
   if not crossing.is_empty():support_x=crossing_x+signf(x-crossing_x)*maxf(absf(x-crossing_x),2.25)
   archive_pier(scenery,room,Vector3(support_x,0,-8.7),1.30)
  scenery.block(room,Vector3(1.3,5.38,-8.7),Vector3(26.1,.37,.82),stone).name="ArchiveGalleryBeam"
  for side in [-1,1]:
   for depth in [-7.4,-2.7]:side_bay(scenery,room,Vector3(side*sqrt(17.1*17.1-depth*depth),0,depth))
  var roll=context.get("archive_roll",{})
  if not roll.is_empty():muster_desk(scenery,room,Vector3(roll.x,.015,-3.78),1.53,roll.id,roll.read)
  bindery_stove(scenery,room,Vector3(-6.0,.01,-6.65),1.35)
  if terrain=="=" and crossing.is_empty():
   for n in 17:scenery.block(room,Vector3((n-8)*.78,.008,0),Vector3(.75,.022,2.35),WOOD.lightened(.025*posmod(n,4)))
   scenery.block(room,Vector3(0,.24,-1.30),Vector3(13.7,.12,.14),FRAME)
   for x in [-6.3,-3.15,0,3.15,6.3]:scenery.block(room,Vector3(x,.14,-1.30),Vector3(.13,.28,.15),IRON)
 else:
  KilnYard.arena_brick_stacks(scenery,room)
  if context.get("wagon_delivery",false):
   scenery.Valley.Orders.granary_wagon(scenery,room,Vector3(3.52,.01,-4.65))
  else:KilnYard.brick_handcart(scenery,room,Vector3(5.25,0,-4.2))
  for i in 3:scenery.barrel(room,Vector3(2.8+i*.71,0,-5.0),.76)
  var delivery_desk_x=context.get("delivery_desk_x",INF)
  if is_finite(delivery_desk_x):KilnYard.delivery_desk(scenery,room,Vector3(delivery_desk_x,0,-3.37),1.75)
