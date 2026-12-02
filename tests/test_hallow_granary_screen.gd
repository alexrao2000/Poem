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
 assert(game.board_size()==Vector2i(20,14) and game.valid_save(game.save_data("battle")))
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
 print("PASS: expanded Hallow Abbey, granary keeper, two-action breach, partial and opened saves, opened route and distinct closing scene")
 quit()
