extends SceneTree

const Draft=preload("res://scripts/campaign_draft.gd")
const Rules=preload("res://scripts/rules.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Commanders=preload("res://scripts/commanders.gd")
const Survivors=preload("res://scripts/story_survivors.gd")
const Scenery=preload("res://scripts/scenery.gd")
const Hoist=preload("res://scripts/kingsroad_hoist.gd")
const Surface=preload("res://scripts/map_surface.gd")

func _initialize():call_deferred("run")

func unit(game,id: String) -> Dictionary:
 return game.units.filter(func(value):return value.id==id)[0]

func scheduled(game) -> Array:
 return game.enemy_waves.map(func(wave):return wave.unit.name)

func check_lamps(edition: Dictionary):
 var south=edition.content.chapters[4].site_scenes.filter(func(site):return site.id=="towpath_lamp")[0]
 var north=edition.content.chapters[4].site_scenes.filter(func(site):return site.id=="north_bridge_lamp")[0]
 var attendance=Rules.Outcomes.token(3,"attendance_roll")
 var register=Vector2i(12,9)
 var watch=Vector2i(14,9)
 var bridge_guard=Vector2i(10,1)
 for read_roll in [true,false]:
  var game=Rules.new(edition.content)
  Draft.prepare_playtest(game,edition.settings,3,679711,0)
  game.trials.flags.fog=true;game.trials.flags.tactical_rewind=true
  game.start_battle()
  if read_roll:
   var roll=game.info().site_scenes.filter(func(site):return site.id=="attendance_roll")[0]
   var reader=unit(game,"lyra");reader.x=23;reader.y=15
   assert(game.move_unit(reader,Vector2i(23,16)) and game.wait_unit(reader))
   assert(roll in game.pending_site_scenes())
   game.complete_site_scene(roll)
   assert(attendance in game.story_seen)
  game.at(Vector2i(game.info().objective_position[0],game.info().objective_position[1])).hp=0
  assert(game.result()=="victory" and game.finish_chapter() and game.chapter==4)
  assert(game.Fog.signals_ready_at_deployment(game,game.info()).has(south)==read_roll)
  var lines=game.Outcomes.lines(edition.story,4,"opening",game.story_seen)
  assert(lines.any(func(line):return "recognizes the wagon names" in line.text)==read_roll)
  game.start_battle()
  assert(game.Fog.active(game) and game.Fog.signal_lit(game,south)==read_roll)
  assert(game.Fog.known(game,watch)==read_roll and game.Fog.known(game,register)==read_roll)
  assert(not game.Fog.known(game,bridge_guard) and scheduled(game)==["Crown relief rider","East toll escort"])
  var runner=unit(game,"lyra");runner.x=5;runner.y=3
  assert(game.move_unit(runner,Vector2i(6,3)))
  assert(game.site_action_label(north)=="Light bridge lamp")
  game.trials.flags.fog=false
  assert(game.site_action_label(north).is_empty())
  game.trials.flags.fog=true
  assert(game.wait_unit(runner))
  var before=game.Fog.sight(game)
  assert(game.complete_site_scene(north).lit and game.Fog.discoveries(game,before).enemies.has(bridge_guard))
  assert(game.Fog.known(game,watch)==read_roll)
  if not read_roll:
   var torch=game.living("player").filter(func(member):return member.id!="lyra")[0]
   torch.x=10;torch.y=12
   assert(game.move_unit(torch,Vector2i(11,12)))
   assert(game.site_action_label(south)=="Light towpath lamp")
   assert(game.wait_unit(torch))
   assert(not game.Fog.known(game,watch) and game.complete_site_scene(south).lit)
  var copy=Rules.new(edition.content)
  assert(copy.import_code(game.export_code("battle"))=="battle" and copy.Fog.known(copy,watch))
  assert(copy.Fog.known(copy,bridge_guard) and copy.rewind.use(copy))
  assert(copy.Fog.known(copy,watch)==read_roll and not copy.Fog.known(copy,bridge_guard))
 var stock=Rules.new();stock.chapter=4;stock.story_seen=[attendance];stock.trials.flags.fog=true
 stock.start_battle()
 assert(stock.Fog.signal_lit(stock,south) and stock.Fog.known(stock,watch))
 print("PASS: the Abbey roll lights the towpath on arrival, both lamps reveal different patrols, and saved and recalled positions keep the right light")

func check_freight(game,story: Dictionary,scenery,field: Node3D,stage: Node3D):
 assert(Debug.start(game,"kingsroad_freight",Rules.DEFAULT_COMBAT_SEED))
 var pending=game.save_data("battle").duplicate(true)
 var orders=Hoist.register_site(game,"freight_orders")
 assert(game.turn==6 and scheduled(game)==["East toll escort","East gate rider"] and game.valid_save(pending))
 var archers=game.living("enemy").filter(func(enemy):return enemy.name=="Weigh-yard bow")
 assert(archers.size()==1)
 var bow=archers[0];var sera=unit(game,"sera");var bram=unit(game,"bram")
 assert(game.can_attack(sera,bow) and game.can_attack(bow,sera) and game.distance(sera,bow)==3)
 var path=game.movement_path(bram,Vector2i(24,12))
 assert(Vector2i(23,12) in path and game.terrain(Vector2i(23,12))=="=")
 var upper=unit(game,"lyra").duplicate(true);upper.x=22;upper.y=8
 assert(Vector2i(23,8) in game.movement_path(upper,Vector2i(24,8)) and game.terrain(Vector2i(23,8))=="=")
 var terminal=scenery.combat_context(game,sera,bow)
 assert(terminal.road_register.id=="freight_orders" and not terminal.road_register.turned)
 var signal_node=field.get_node("KingsroadFreightRegister/TollSignal")
 var quay_signal=field.get_node("KingsroadTollRegister/TollSignal")
 var quay_rotation=quay_signal.rotation.y
 assert(signal_node.rotation.y==0.0)
 assert(game.move_unit(bram,Vector2i(24,12)))
 assert(game.site_action_label(orders)=="Read freight orders")
 assert(game.wait_unit(bram))
 assert(game.pending_site_scenes()==[orders] and game.complete_site_scene(orders).intercepted=="East toll escort")
 assert(scheduled(game)==["East gate rider"] and orders not in game.available_site_scenes())
 Hoist.turn_register(field,orders.id)
 assert(is_equal_approx(signal_node.rotation.y,PI*.5) and quay_signal.rotation.y==quay_rotation)
 var copied=game.site_scene_token(orders)
 assert(game.Outcomes.lines(story,5,"opening",[copied]).any(func(line):return "second seal" in line.text))
 assert(not game.Outcomes.lines(story,5,"opening",[]).any(func(line):return "second seal" in line.text))
 var restored=Rules.new(game.content)
 assert(restored.import_code(game.export_code("battle"))=="battle" and copied in restored.story_seen)
 var context=scenery.combat_context(restored,unit(restored,"sera"),unit(restored,bow.id))
 assert(context.road_register.turned)
 scenery.battle_landscape(stage,Vector3(35,0,0),context)
 check_valley(stage,context)
 assert(stage.has_node("KingsroadFreightRegister/FreightSlate"))
 assert(is_equal_approx(stage.get_node("KingsroadFreightRegister/TollSignal").rotation.y,PI*.5))
 assert(game.restore_save(pending)=="battle")
 game.begin_enemy_phase()
 var escort=game.living("enemy").filter(func(enemy):return enemy.name=="East toll escort")
 assert(escort.size()==1 and game.pos(escort[0])==Vector2i(27,5) and orders not in game.available_site_scenes())

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty())
 var reopened=Draft.new();assert(reopened.decode(draft.encode()).is_empty())
 var edition=reopened.compile()
 check_lamps(edition)
 check_bonded_quay_lamp({},JSON.parse_string(FileAccess.get_file_as_string("res://data/story.json")))
 check_bonded_quay_lamp(edition.content,edition.story)
 var game=Rules.new(edition.content)
 game.chapter=4;game.deployed=["lyra","bram","ivo","faye"];game.start_battle()
 assert(game.board_size()==Vector2i(34,22) and game.objective_position()==Vector2i(12,4))
 var bram=unit(game,"bram")
 for tile in [Vector2i(2,9),Vector2i(4,12),Vector2i(11,12),Vector2i(12,9)]:
  var route=game.movement_path(bram,tile)
  assert(not route.is_empty(),"Bram can cover each leg of the southern route before the deadline")
  assert(route.all(func(point):return game.terrain(point)!="~"))
  assert(game.move_unit(bram,tile))
  bram.moved=false;bram.erase("move_origin")
 assert(game.can_attack(unit(game,"enemy_7"),bram),"The Quay watch covers the register from two tiles away")

 assert(Debug.start(game,"kingsroad_quay",Rules.DEFAULT_COMBAT_SEED))
 var pending=game.save_data("battle").duplicate(true)
 assert(scheduled(game)==["Crown relief rider","East toll escort"] and game.valid_save(pending))
 var site=Hoist.register_site(game)
 assert(game.available_site_scenes().has(site) and game.turn==4 and game.result()=="")
 assert(not game.Outcomes.lines(edition.story,5,"opening",game.story_seen).any(func(line):return "six names" in line.text))
 var scenery=Scenery.new();scenery.batching_enabled=false
 var field=Node3D.new();root.add_child(field);scenery.landscape(field,game)
 var station=field.get_node("KingsroadTollRegister")
 var signal_node=station.get_node("TollSignal")
 var desk_position=Vector2(12,9)
 var viewport=SubViewport.new();viewport.size=Vector2i(1440,900);root.add_child(viewport)
 var camera=Camera3D.new();viewport.add_child(camera);camera.projection=Camera3D.PROJECTION_ORTHOGONAL
 camera.size=22;camera.position=Vector3(12,22,18.5);camera.look_at(Vector3(9.5,0,7))
 for x in range(game.board_size().x):
  for y in range(game.board_size().y):
   var point=Vector2i(x,y)
   var pixel=camera.unproject_position(Vector3(x,Surface.height_at(game,point),y))
   assert(Surface.tile_at_ray(camera.project_ray_origin(pixel),camera.project_ray_normal(pixel),game.board_size(),func(tile):return Surface.height_at(game,tile))==point)
 assert(signal_node.rotation.y==0.0 and station.get_child_count()>=16)
 assert(station.position.distance_to(Vector3(desk_position.x,0,desk_position.y))<.5)
 for mesh in station.find_children("*","MeshInstance3D",true,false):
  var bounds=mesh.global_transform*mesh.mesh.get_aabb()
  assert(not bounds.intersects_segment(Vector3(12,0,9),Vector3(12,2.0,9)),"Register stays off the travel lane")

 bram=unit(game,"bram")
 assert(game.move_unit(bram,Vector2i(12,9)))
 assert(game.site_action_label(site)=="Read toll register" and game.pending_site_scenes().is_empty())
 assert(game.wait_unit(bram))
 assert(game.pending_site_scenes()==[site] and game.complete_site_scene(site).intercepted=="Crown relief rider")
 assert(scheduled(game)==["East toll escort"] and site not in game.available_site_scenes())
 assert(game.site_action_label(site).is_empty())
 Hoist.turn_register(field)
 assert(is_equal_approx(signal_node.rotation.y,PI*.5))
 var copied=game.site_scene_token(site)
 assert(game.Outcomes.lines(edition.story,4,"closing",[copied])[-1].speaker=="cassian")
 var harbor=game.Outcomes.lines(edition.story,5,"opening",[copied])
 assert(harbor[-2].speaker=="dax" and "six names" in harbor[-2].text)
 assert(harbor[-1].speaker=="cassian" and "receipts" in harbor[-1].text)
 assert(game.Outcomes.lines(edition.story,4,"closing",[])[-1].speaker=="lyra")
 var restored=Rules.new(edition.content);assert(restored.import_code(game.export_code("battle"))=="battle")
 assert(copied in restored.story_seen and scheduled(restored)==["East toll escort"])
 var context=scenery.combat_context(restored,unit(restored,"bram"),unit(restored,"enemy_7"))
 assert(context.road_register.turned)
 var stage=Node3D.new();root.add_child(stage);scenery.battle_landscape(stage,Vector3(35,0,0),context)
 check_valley(stage,context)
 assert(is_equal_approx(stage.get_node("KingsroadTollRegister/TollSignal").rotation.y,PI*.5))
 assert(scenery.combat_context(restored,unit(restored,"lyra"),unit(restored,"enemy_5")).road_register.is_empty())

 assert(game.restore_save(pending)=="battle")
 game.begin_enemy_phase()
 var arrived=game.living("enemy").filter(func(enemy):return enemy.name=="Crown relief rider")
 assert(arrived.size()==1 and game.pos(arrived[0])==Vector2i(16,3) and not arrived[0].acted)
 assert(Hoist.register_site(game) not in game.available_site_scenes())
 assert(game.valid_save(game.save_data("battle")))
 var freight_stage=Node3D.new();root.add_child(freight_stage)
 check_freight(game,edition.story,scenery,field,freight_stage)
 check_wagon_barn(game,edition)
 freight_stage.queue_free()
 stage.queue_free();field.queue_free();viewport.queue_free()
 await process_frame
 print("PASS: 748 Kingsroad tile rays, the southern crossing, three-tile bow exchange at the weigh-yard, independent map and arena signals, timed reserves, two earned deployments, editor roundtrip and portable saves")
 quit()

func check_bonded_quay_lamp(content: Dictionary,story: Dictionary):
 for heard_orr in [false,true]:
  var game=Rules.new(content)
  game.new_campaign(true);game.chapter=4
  game.trials.flags.fog=true;game.trials.flags.tactical_rewind=true
  game.deployed=["lyra","faye","cassian"];game.start_battle()
  var faye=unit(game,"faye");var cassian=unit(game,"cassian")
  var orr=game.at(game.objective_position())
  var faye_token=Commanders.exchange_token(4,"commander",faye.id)
  var cassian_token=Commanders.exchange_token(4,"commander",cassian.id)
  if heard_orr:
   var reply=Commanders.take_exchange(game,"commander",faye,orr)
   assert(reply.lines[0].unit==faye and "bonded quay" in reply.lines[1].line)
   assert(Commanders.take_exchange(game,"commander",orr,faye).is_empty())
   reply=Commanders.take_exchange(game,"commander",orr,cassian)
   assert(reply.lines[0].unit==cassian and "yours last winter" in reply.lines[1].line)
  assert((game.story_seen.has(faye_token) and game.story_seen.has(cassian_token))==heard_orr)
  var resumed=Rules.new(content)
  assert(resumed.import_code(game.export_code("battle"))=="battle")
  assert(resumed.story_seen==game.story_seen)
  var closing=game.Outcomes.lines(story,4,"closing",game.story_seen)
  assert(closing.any(func(line):return "cart pin" in line.text)==heard_orr)
  assert(closing.any(func(line):return "old tally" in line.text)==heard_orr)
  var fallen=Survivors.resolve(closing,["faye","cassian"])
  assert(fallen.any(func(line):return "Faye asked after" in line.text)==heard_orr)
  assert(fallen.any(func(line):return "Cassian’s tally" in line.text)==heard_orr)
  orr.hp=0;game.FieldAssists.place(game,unit(game,"lyra"),game.objective_position())
  assert(game.finish_chapter() and game.chapter==5)
  var opening=game.Outcomes.lines(story,5,"opening",game.story_seen)
  assert(opening.any(func(line):return "both shutters" in line.text)==heard_orr)
  game.start_battle()
  var lamp=game.info().site_scenes.filter(func(site):return site.id=="bonded_quay_lamp")[0]
  var cooperage=Vector2i(24,14)
  assert(game.Fog.active(game) and game.Fog.signal_lit(game,lamp)==heard_orr)
  assert(game.Fog.known(game,cooperage)==heard_orr)
  assert(game.wait_unit(unit(game,"lyra")))
  assert(resumed.import_code(game.export_code("battle"))=="battle")
  assert(resumed.Fog.signal_lit(resumed,lamp)==heard_orr)
  assert(resumed.rewind.use(resumed) and not unit(resumed,"lyra").acted)
  assert(resumed.Fog.known(resumed,cooperage)==heard_orr)

func check_wagon_barn(game,edition: Dictionary):
 var carters=Rules.Outcomes.token(3,"granary_screen")
 assert(game.forward_approach(game.info(),[carters]).positions.map(game.Winch.point)==[Vector2i(18,15),Vector2i(19,15)])
 assert(game.forward_approach(game.info(),[]).is_empty())
 assert(Debug.start(game,"kingsroad_wagon_barn",47013))
 var initial=game.export_code("battle")
 var bram=unit(game,"bram")
 var crossing=game.movement_path(bram,Vector2i(27,19))
 assert([Vector2i(23,19),Vector2i(24,19),Vector2i(25,19)].all(func(point):return point in crossing and game.terrain(point)=="="))
 var sentry=game.at(Vector2i(29,15))
 var sera=unit(game,"sera")
 assert(game.distance(sera,sentry)==3 and game.can_attack(sera,sentry))
 var cassian=unit(game,"cassian")
 var release=game.available_site_scenes().filter(func(site):return site.id=="wagon_barn")[0]
 var position=Vector2i(30,16)
 assert(game.move_unit(cassian,position))
 assert(game.site_action_label(release)=="Release wagons")
 assert(game.wait_unit(cassian))
 assert(release in game.pending_site_scenes())
 game.complete_site_scene(release)
 var remembered=game.site_scene_token(release)
 assert(remembered in game.story_seen and scheduled(game)==["East gate rider"])
 var restored=Rules.new(edition.content)
 assert(restored.import_code(game.export_code("battle"))=="battle" and remembered in restored.story_seen)
 assert(restored.rewind.use(restored) and remembered not in restored.story_seen)
 assert(restored.pos(unit(restored,"cassian"))==Vector2i(28,16))
 assert(restored.import_code(initial)=="battle")
 restored.begin_enemy_phase()
 assert(scheduled(restored)==["East gate rider"])
 restored.next_player_turn();restored.begin_enemy_phase()
 assert(restored.at(Vector2i(32,7)).name=="East gate rider")
 var standard=game.objective_position()
 game.at(standard).hp=0
 game.FieldAssists.place(game,unit(game,"lyra"),standard)
 assert(game.finish_chapter() and game.chapter==5)
 var approach=game.forward_approach(game.info(),game.story_seen)
 assert(approach.name=="Flour wagons" and approach.positions.map(game.Winch.point)==[Vector2i(18,4),Vector2i(19,4)])
 assert(game.Outcomes.lines(edition.story,5,"opening",game.story_seen).any(func(line):return "first wagons" in line.text))
 game.forward_deployment=true
 game.forward_approach_token=approach.token
 game.deployed=["lyra","cassian","dax","vela","sera","bram"]
 assert(game.set_formation_order(game.deployed))
 game.start_battle()
 assert(game.pos(unit(game,"sera"))==Vector2i(18,4) and game.pos(unit(game,"bram"))==Vector2i(19,4))

func check_valley(stage: Node3D,context: Dictionary):
 assert(context.kingsroad_valley and stage.find_children("ArenaRidge*","MeshInstance3D",false,false).is_empty())
 var painting=stage.get_node("KingsroadRiverValley") as MeshInstance3D
 var skyline=painting.material_override.get_shader_parameter("skyline") as Texture2D
 assert(skyline.get_width()==2*skyline.get_height())
 var pasture=stage.get_node("KingsroadPasture") as MeshInstance3D
 assert(pasture.material_override.get_shader_parameter("skyline")==skyline)
 var bounds=pasture.mesh.get_aabb()
 assert(bounds.end.z<=-15.0 and bounds.position.z<=-47.0 and bounds.end.y>.8)
 var normals=Array(pasture.mesh.surface_get_arrays(0)[Mesh.ARRAY_NORMAL])
 assert(not normals.is_empty() and normals.all(func(normal):return normal.y>.85))
 assert(stage.find_children("ArenaTree*","Node3D",false,false).size()==10)
 assert(stage.has_node("KingsroadCanalWater")==context.road_canal)
