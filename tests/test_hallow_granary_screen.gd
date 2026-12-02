extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Scenery=preload("res://scripts/scenery.gd")

func _initialize():call_deferred("run")

func unit(game,id: String) -> Dictionary:
 return game.units.filter(func(member):return member.id==id)[0]

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty())
 var edition=draft.compile()
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"hallow_granary_screen",Rules.DEFAULT_COMBAT_SEED))
 assert(game.board_size()==Vector2i(26,19) and game.valid_save(game.save_data("battle")))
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
 print("PASS: expanded Hallow Abbey, granary breach, gallery wicket, two scheduled watches, attendance roll, linked Kingsroad opening and persistent field state")
 quit()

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
 assert(game.terrain(gate)=="#" and not game.reachable(sera).has(gallery))
 assert(game.wait_unit(rook) and wicket in game.pending_site_scenes())
 var open=game.complete_site_scene(wicket).opened
 assert(Vector2i(open[0],open[1])==gate and game.terrain(gate)=="p")
 assert(gate in game.movement_path(sera,gallery) and game.move_unit(sera,gallery))
 assert(game.move_unit(esme,Vector2i(23,16)) and game.wait_unit(esme) and roll in game.pending_site_scenes())
 game.complete_site_scene(roll)
 assert(game.Outcomes.lines(edition.story,3,"closing",game.story_seen)[-1].speaker=="esme")
 assert(game.Outcomes.lines(edition.story,4,"opening",game.story_seen)[-1].speaker=="rook")
 var restored=Rules.new(edition.content)
 assert(restored.import_code(game.export_code("battle"))=="battle")
 assert(restored.terrain(gate)=="p" and restored.story_seen==game.story_seen)
 game.begin_enemy_phase()
 assert(unit(game,"enemy_8").name=="Tithe guard" and game.pos(unit(game,"enemy_8"))==Vector2i(24,11))
 assert(game.enemy_waves.size()==1 and game.enemy_waves[0].unit.name=="Bell stair sentry")
 game.next_player_turn()
 assert(game.enemy_waves.is_empty() and unit(game,"enemy_7").name=="Bell stair sentry")
