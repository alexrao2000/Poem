extends SceneTree

const Draft=preload("res://scripts/campaign_draft.gd")
const Rules=preload("res://scripts/rules.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Scenery=preload("res://scripts/scenery.gd")
const Hoist=preload("res://scripts/kingsroad_hoist.gd")
const Surface=preload("res://scripts/map_surface.gd")

func _initialize():call_deferred("run")

func unit(game,id: String) -> Dictionary:
 return game.units.filter(func(value):return value.id==id)[0]

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty())
 var reopened=Draft.new();assert(reopened.decode(draft.encode()).is_empty())
 var edition=reopened.compile()
 var game=Rules.new(edition.content)
 game.chapter=4;game.deployed=["lyra","bram","ivo","faye"];game.start_battle()
 assert(game.board_size()==Vector2i(20,15) and game.objective_position()==Vector2i(12,4))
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
 assert(game.enemy_waves.size()==1 and game.valid_save(pending))
 var site=Hoist.register_site(game)
 assert(game.available_site_scenes().has(site) and game.turn==4 and game.result()=="")
 assert(not game.Outcomes.lines(edition.story,5,"opening",game.story_seen).any(func(line):return "bills of lading" in line.text))
 var scenery=Scenery.new();scenery.batching_enabled=false
 var field=Node3D.new();root.add_child(field);scenery.landscape(field,game)
 var station=field.get_node("KingsroadTollRegister")
 var signal_node=station.get_node("TollSignal")
 var desk_position=Vector2(12,9)
 var viewport=SubViewport.new();viewport.size=Vector2i(1440,900);root.add_child(viewport)
 var camera=Camera3D.new();viewport.add_child(camera);camera.projection=Camera3D.PROJECTION_ORTHOGONAL
 camera.size=22;camera.position=Vector3(12,22,18.5);camera.look_at(Vector3(9.5,0,7))
 for x in range(20):
  for y in range(15):
   var point=Vector2i(x,y)
   var pixel=camera.unproject_position(Vector3(x,Surface.height_at(game,point),y))
   assert(Surface.tile_at_ray(camera.project_ray_origin(pixel),camera.project_ray_normal(pixel),game.board_size(),func(tile):return Surface.height_at(game,tile))==point)
 assert(signal_node.rotation.y==0.0 and station.get_child_count()>=16)
 assert(station.position.distance_to(Vector3(desk_position.x,0,desk_position.y))<.5)
 for mesh in station.find_children("*","MeshInstance3D",true,false):
  var bounds=mesh.global_transform*mesh.mesh.get_aabb()
  assert(not bounds.intersects_segment(Vector3(12,0,9),Vector3(12,2.0,9)),"Register stays off the travel lane")

 bram=unit(game,"bram")
 assert(game.move_unit(bram,Vector2i(12,9)) and game.wait_unit(bram))
 assert(game.pending_site_scenes()==[site] and game.complete_site_scene(site).intercepted=="Crown relief rider")
 assert(game.enemy_waves.is_empty() and site not in game.available_site_scenes())
 Hoist.turn_register(field)
 assert(is_equal_approx(signal_node.rotation.y,PI*.5))
 var copied=game.site_scene_token(site)
 assert(game.Outcomes.lines(edition.story,4,"closing",[copied])[-1].speaker=="cassian")
 assert(game.Outcomes.lines(edition.story,5,"opening",[copied])[-1].speaker=="dax")
 assert(game.Outcomes.lines(edition.story,4,"closing",[])[-1].speaker=="lyra")
 var restored=Rules.new(edition.content);assert(restored.import_code(game.export_code("battle"))=="battle")
 assert(copied in restored.story_seen and restored.enemy_waves.is_empty())
 var context=scenery.combat_context(restored,unit(restored,"bram"),unit(restored,"enemy_7"))
 assert(context.road_register.turned)
 var stage=Node3D.new();root.add_child(stage);scenery.battle_landscape(stage,Vector3(35,0,0),context)
 assert(is_equal_approx(stage.get_node("KingsroadTollRegister/TollSignal").rotation.y,PI*.5))
 assert(scenery.combat_context(restored,unit(restored,"lyra"),unit(restored,"enemy_5")).road_register.is_empty())

 assert(game.restore_save(pending)=="battle")
 game.begin_enemy_phase()
 var arrived=game.living("enemy").filter(func(enemy):return enemy.name=="Crown relief rider")
 assert(arrived.size()==1 and game.pos(arrived[0])==Vector2i(16,3) and not arrived[0].acted)
 assert(Hoist.register_site(game) not in game.available_site_scenes())
 assert(game.valid_save(game.save_data("battle")))
 stage.queue_free();field.queue_free();viewport.queue_free()
 await process_frame
 print("PASS: 300 Kingsroad tile rays, reachable southern towpath, contested landing, register in map and arena, timed rider and cancellation, two chapter outcomes, editor roundtrip and portable save")
 quit()
