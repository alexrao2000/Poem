extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Scenery=preload("res://scripts/scenery.gd")
const Valley=preload("res://scripts/world_map_battle.gd")
const Shutdown=preload("helpers/game_shutdown.gd")

func _initialize():call_deferred("run")

func unit(game,id: String) -> Dictionary:
 return game.units.filter(func(member):return member.id==id)[0]

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty())
 var edition=draft.compile()
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"hallow_granary_screen",Rules.DEFAULT_COMBAT_SEED))
 assert(game.board_size()==Vector2i(34,23) and game.valid_save(game.save_data("battle")))
 assert(game.info().objective=="boss" and game.objective_position()==Vector2i(12,4))
 assert(unit(game,"enemy_6").name=="Granary keeper" and unit(game,"enemy_6").weapon=="staff")
 var lyra=unit(game,"lyra");var mara=unit(game,"mara");var sera=unit(game,"sera")
 var site=game.Barriers.closed(game)[0]
 var breach=Vector2i(12,8)
 var chapel=Vector2i(12,7)
 var initial=game.save_data("battle").duplicate(true)
 var rng=game.rng.state
 assert(game.terrain(breach)=="#" and not game.reachable(lyra).has(chapel))
 assert(game.Barriers.point(site)==breach and site in game.Barriers.targets(game,mara) and site in game.Barriers.targets(game,sera))
 var scenery=Scenery.new();scenery.batching_enabled=false
 var field=Node3D.new();root.add_child(field);scenery.landscape(field,game)
 var boarded=field.get_node("FieldBarrier_granary_screen")
 assert(boarded.position==Vector3(12,.015,8) and boarded.get_child_count()>3)
 var stakes=field.find_children("CopperSurveyStake*","Node3D",false,false)
 assert(stakes.size()==5)
 for index in stakes.size():
  assert(stakes[index].position.is_equal_approx(Vector3(3+index*5,0,15.65)))
  assert(stakes[index].get_node("CopperCap") is MeshInstance3D)

 assert(game.Barriers.strike(game,mara,site.id).left==1 and mara.acted and game.terrain(breach)=="#")
 var partial=Rules.new(edition.content)
 assert(partial.import_code(game.export_code("battle"))=="battle" and partial.Barriers.remaining(partial,site)==1)
 assert(partial.Barriers.strike(partial,unit(partial,"mara"),site.id).is_empty())
 assert(game.Barriers.strike(game,sera,site.id).left==0 and sera.acted and game.terrain(breach)=="p")
 var route=game.movement_path(lyra,chapel)
 assert(breach in route and game.move_unit(lyra,chapel) and game.rng.state==rng)
 assert(game.Outcomes.lines(edition.story,3,"closing",game.story_seen)[-1].speaker=="esme")
 var opened=Rules.new(edition.content)
 assert(opened.import_code(game.export_code("battle"))=="battle" and opened.terrain(breach)=="p")
 var cleared=Node3D.new();root.add_child(cleared);scenery.landscape(cleared,opened)
 var rubble=cleared.get_node("FieldBarrier_granary_screen")
 assert(rubble.has_node("SurvivingPost") and rubble.position==boarded.position)
 assert(game.restore_save(initial)=="battle")
 game.trials.flags.barriers=false
 assert(game.Barriers.closed(game).is_empty() and game.terrain(breach)=="#")
 field.queue_free();cleared.queue_free();await process_frame
 verify_gallery(game,edition)
 await verify_approach_preview(edition.content)
 verify_infirmary(edition)
 verify_grate(game,edition)
 await verify_legacy()
 print("PASS: Hallow Abbey’s screen and wicket, Greywood’s earned deployment, the Tithe guard’s two schedules, the attendance roll and Kingsroad lamp, phase recall and earlier saves")
 quit()

func verify_approach_preview(content):
 var app=load("res://main.tscn").instantiate()
 app.settings_path=""
 app.save_path=Shutdown.fixture_save("wicket","POEM_ABBEY_TEST_WORKSPACE")
 root.add_child(app);await process_frame
 app.game=Rules.new(content)
 var game=app.game
 assert(Debug.start(game,"hallow_attendance_roll",Rules.DEFAULT_COMBAT_SEED))
 app.make_map();app.show_battle()
 var wicket=Vector2i(22,13)
 var before=game.export_code("battle")
 app.preview_route(wicket)
 assert(app.route_preview.has_node("ReserveApproachPreview"))
 assert(app.terrain_card.reserve_preview==[Vector2i(24,11)])
 assert("Enemy phase 2" in app.terrain_card.dialogue.text and "Approach (24, 11)" in app.terrain_card.dialogue.text)
 app.preview_route(Vector2i(22,15))
 assert(not app.route_preview.has_node("ReserveApproachPreview"))
 app.click_tile(wicket)
 var command=app.side.get_node("OpenGateAlarm")
 assert(command.text=="Open gallery wicket" and "Tithe guard" in command.tooltip_text)
 assert(app.markers.has_node("ReserveApproachPreview") and not app.markers.has_node("CrossingReserveApproaches"))
 assert(before==game.export_code("battle"))
 var scene=game.site_events_at(wicket)[0]
 assert(game.wait_unit(app.selected))
 game.complete_site_scene(scene)
 app.highlight()
 assert(not app.markers.has_node("ReserveApproachPreview") and app.markers.has_node("CrossingReserveApproaches"))
 var roll=Vector2i(23,16)
 var esme=unit(game,"esme")
 assert(game.move_unit(esme,roll))
 app.click_tile(roll)
 assert(app.terrain_card.place.text=="Attendance roll" and app.terrain_card.dialogue.text=="Read on action")
 assert(app.side.get_node("FieldSiteAction").text=="Read attendance roll")
 assert(game.pending_site_scenes().is_empty())
 assert(game.wait_unit(esme))
 var event=game.pending_site_scenes()[0]
 assert(event.id=="attendance_roll")
 game.complete_site_scene(event)
 app.update_side()
 assert(not app.side.has_node("FieldSiteAction"))
 await Shutdown.dispose(app)

func verify_gallery(game,edition):
 assert(Debug.start(game,"hallow_attendance_roll",Rules.DEFAULT_COMBAT_SEED))
 var gate=Vector2i(22,12)
 var gallery=Vector2i(22,11)
 var rook=unit(game,"rook")
 var sera=unit(game,"sera")
 var esme=unit(game,"esme")
 var sites=game.available_site_scenes()
 var wicket=sites.filter(func(scene):return scene.id=="gallery_wicket")[0]
 var roll=sites.filter(func(scene):return scene.id=="attendance_roll")[0]
 var initial=game.save_data("battle").duplicate(true)
 assert(game.turn==2 and game.site_reserve_warning(wicket).contains("Tithe guard"))
 assert(game.site_reserve_approaches(wicket)==[Vector2i(24,11)])
 game.turn=3
 assert(game.site_reserve_approaches(wicket).is_empty())
 game.turn=2
 game.trials.flags.engineering=false
 assert(game.site_reserve_warning(wicket).is_empty() and wicket not in game.available_site_scenes())
 assert(game.site_reserve_approaches(wicket).is_empty())
 game.trials.flags.engineering=true
 assert(game.terrain(gate)=="#" and not game.reachable(sera).has(gallery))
 assert(game.wait_unit(rook) and wicket in game.pending_site_scenes())
 var opening=game.complete_site_scene(wicket)
 var open=opening.opened
 assert(Vector2i(open[0],open[1])==gate and game.terrain(gate)=="p")
 assert(opening.reserve_warning.contains("Tithe guard"))
 assert(gate in game.movement_path(sera,gallery) and game.move_unit(sera,gallery))
 assert(game.move_unit(esme,Vector2i(23,16)) and game.wait_unit(esme) and roll in game.pending_site_scenes())
 game.complete_site_scene(roll)
 assert(game.Outcomes.lines(edition.story,3,"closing",game.story_seen)[-1].speaker=="esme")
 assert(game.Outcomes.lines(edition.story,4,"opening",game.story_seen)[-1].speaker=="rook")
 var restored=Rules.new(edition.content)
 assert(restored.import_code(game.export_code("battle"))=="battle")
 assert(restored.terrain(gate)=="p" and restored.story_seen==game.story_seen)
 verify_atlas_marks(restored,edition)
 assert(restored.rewind.use(restored) and restored.terrain(gate)=="#" and restored.turn==2)
 assert(restored.pos(unit(restored,"rook"))==Vector2i(22,13) and not unit(restored,"rook").acted)
 game.begin_enemy_phase()
 var tithe=game.units.filter(func(member):return member.name=="Tithe guard")[0]
 assert(game.pos(tithe)==Vector2i(24,11) and game.reserve_waiting(tithe))
 assert(game.restore_save(initial)=="battle")
 game.begin_enemy_phase()
 assert(game.living("enemy").all(func(enemy):return enemy.name!="Tithe guard"))
 game.next_player_turn()
 game.begin_enemy_phase()
 tithe=game.units.filter(func(member):return member.name=="Tithe guard")[0]
 assert(not game.reserve_waiting(tithe))
 assert(game.enemy_waves.size()==1 and game.enemy_waves[0].unit.name=="Bell stair sentry")
 game.next_player_turn()
 assert(game.enemy_waves.is_empty() and unit(game,"enemy_7").name=="Bell stair sentry")

func verify_atlas_marks(reading,edition: Dictionary):
 var abbey=reading.info()
 var reached=reading.story_seen
 var scenery=Scenery.new()
 var table=Node3D.new()
 root.add_child(table)
 for index in [11,25]:
  var game=Rules.new(edition.content)
  Draft.prepare_playtest(game,edition.settings,index,Rules.DEFAULT_COMBAT_SEED,0)
  game.start_battle()
  var ordinary=game.Outcomes.lines(edition.story,index,"opening",[])
  var recalled=game.Outcomes.lines(edition.story,index,"opening",reached)
  assert(recalled.size()==ordinary.size()+2 and recalled[-2].text.contains("copper"))
  Valley.build_landmarks(table,game,scenery)
  var surveyed=Valley.route_tile(abbey.route_position,game.board_size())
  var marker=table.get_node("ValleyLandmarks/Landmark_%d_%d/CopperSurveyStake"%[surveyed.x,surveyed.y])
  assert(marker.get_node("CopperCap") is MeshInstance3D)
  table.get_node("ValleyLandmarks").free()
 table.free()

func verify_grate(game,edition: Dictionary):
 assert(Debug.start(game,"greywood_kiln_lamp",Rules.DEFAULT_COMBAT_SEED))
 var abbey=edition.content.chapters[3]
 assert(game.forward_approach(abbey,game.story_seen).is_empty())
 var lamp=game.available_site_scenes().filter(func(site):return site.id=="kiln_lamp")[0]
 var ivo=unit(game,"ivo")
 assert(game.move_unit(ivo,Vector2i(22,8)) and game.wait_unit(ivo))
 assert(game.complete_site_scene(lamp).intercepted=="Kiln relief")
 assert(game.forward_approach(abbey,game.story_seen).name=="Sickroom grate")
 assert(game.Outcomes.lines(edition.story,3,"opening",game.story_seen)[-1].text.contains("count room"))
 assert(game.finish_chapter() and game.chapter==3)
 game.deployed=["lyra","oren","sera","ivo","esme","rook"]
 assert(game.set_formation_order(game.deployed))
 assert(game.deployment_tiles()==abbey.deployment_positions)
 game.forward_deployment=true
 game.trials.flags.engineering=true
 var resumed=Rules.new(edition.content)
 assert(resumed.import_code(game.export_code("camp"))=="camp")
 resumed.start_battle()
 assert(resumed.pos(unit(resumed,"lyra"))==Vector2i(1,3))
 assert(resumed.pos(unit(resumed,"esme"))==Vector2i(18,12) and resumed.pos(unit(resumed,"rook"))==Vector2i(19,12))
 assert(resumed.reachable(unit(resumed,"rook")).has(Vector2i(22,13)))
 assert(game.import_code(resumed.export_code("battle"))=="battle")
 assert(game.forward_deployment and game.pos(unit(game,"esme"))==Vector2i(18,12))

func verify_infirmary(edition):
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"hallow_infirmary",Rules.DEFAULT_COMBAT_SEED))
 var site=game.Civilians.active(game)[0]
 var shelter=Vector2i(26,13)
 var door=Vector2i(31,20)
 assert(game.Civilians.destination(game,site)==shelter)
 var scenery=Scenery.new();scenery.batching_enabled=false
 var garden=Node3D.new();root.add_child(garden)
 scenery.landscape(garden,game)
 assert(garden.get_node("InfirmaryGardenDoor").position.is_equal_approx(Vector3(31,0,21.08)))
 var context=scenery.combat_context(game,{"x":29,"y":17},{"x":28,"y":17})
 assert(context.has("infirmary_garden_x"))
 garden.free()
 assert(game.Civilians.guide(game,unit(game,"esme"),site) and game.Civilians.destination(game,site)==door)
 assert(game.import_code(game.export_code("battle"))=="battle" and game.rewind.use(game))
 assert(game.Civilians.destination(game,site)==shelter and game.Civilians.guide(game,unit(game,"esme"),site))
 for index in range(7):
  game.begin_enemy_phase()
  var update=game.next_player_turn()[0]
  assert(update.to==Vector2i(31,14+index) and update.status==("safe" if index==6 else "moving"))
 var event=game.Outcomes.token(3,"@refuge_infirmary_patients")
 assert(event in game.story_seen and game.site_scene_token(site) not in game.story_seen)
 assert(game.Outcomes.lines(edition.story,3,"closing",game.story_seen).any(func(line):return "clumsy letters" in line.text))
 game.chapter=4
 assert(Rules.forward_approaches(game.info(),game.story_seen)[0].name=="Sisters’ track")
 print("PASS: Hallow’s garden door, the full escort route, action spending, transfer, recall and a separate Kingsroad approach")

func verify_legacy():
 var app=load("res://main.tscn").instantiate()
 app.settings_path="";app.save_path=""
 root.add_child(app);await process_frame
 var edition=app.roads_between_campaign()
 for game in [Rules.new(),Rules.new(edition.content)]:
  var prior=game.content.duplicate(true)
  if prior.has("authoring_signature"):prior.authoring_signature="45f78d93425cda4691563e8a68dce544f21d7d79a47e0dcce443923b6d451e15"
  prior.chapters[3].merge(Rules.hallow_before_sickroom_grate(prior.chapters[3]),true)
  var earlier=Rules.new(prior)
  assert(Debug.start(earlier,"hallow_attendance_roll",Rules.DEFAULT_COMBAT_SEED))
  assert(game.import_code(earlier.export_code("battle"))=="battle")
  var wicket=game.available_site_scenes().filter(func(site):return site.id=="gallery_wicket")[0]
  assert(game.layout_signature()==earlier.layout_signature() and game.site_reserve_warning(wicket).is_empty())
  assert(game.terrain(Vector2i(20,13))=="." and game.turn==3)
 await Shutdown.dispose(app)
 await process_frame
