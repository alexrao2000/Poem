extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Scenery=preload("res://scripts/scenery.gd")

func _initialize():call_deferred("run")

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty())
 var edition=draft.compile()
 var game=Rules.new(edition.content)
 game.chapter=2;game.start_battle()
 assert(game.board_size()==Vector2i(20,16) and game.objective_position()==Vector2i(3,4))
 assert(game.info().objective=="survive" and game.info().turn_limit==6)
 assert(game.Civilians.active(game).is_empty() and game.enemy_waves.size()==1)
 var wave=game.enemy_waves[0]
 assert(wave.turn==2 and wave.phase=="enemy" and wave.unit.name=="Lantern patrol")
 game.begin_enemy_phase()
 assert(game.enemy_waves.size()==1)
 game.next_player_turn();game.begin_enemy_phase()
 var patrol=game.living("enemy").filter(func(unit):return unit.name=="Lantern patrol")
 assert(patrol.size()==1 and game.pos(patrol[0])==Vector2i(6,12))

 assert(Debug.start(game,"greywood_wheel",Rules.DEFAULT_COMBAT_SEED))
 assert(game.Civilians.active(game).size()==1 and game.valid_save(game.save_data("battle")))
 var site=game.Civilians.active(game)[0]
 var goal=game.Civilians.point(site.escort.shelter)
 var original=game.save_data("battle").duplicate(true)
 var rng=game.rng.state
 assert(game.Civilians.position(game,site)==Vector2i(3,10) and goal==Vector2i(2,10))
 var oren=game.living("player").filter(func(unit):return unit.id=="oren")[0]
 assert(not game.Civilians.near(game,"player",game.Civilians.position(game,site)))
 assert(game.move_unit(oren,goal))
 game.begin_enemy_phase()
 var safe=game.Civilians.advance(game)
 assert(safe.size()==1 and safe[0].status=="safe" and safe[0].to==goal)
 var delivered=game.site_scene_token(site)
 assert(delivered in game.story_seen and game.Civilians.active(game).is_empty())
 assert(game.Outcomes.lines(edition.story,2,"closing",game.story_seen)[-1].speaker=="bram")
 assert(game.rng.state==rng)
 var portable=Rules.new(edition.content)
 assert(portable.import_code(game.export_code("battle"))=="battle")
 assert(delivered in portable.story_seen and portable.Civilians.active(portable).is_empty())
 var scenery=Scenery.new();scenery.batching_enabled=false
 var field=Node3D.new();root.add_child(field);scenery.landscape(field,game)
 var shelters=field.find_children("GreywoodShelter*","Node3D",true,false)
 assert(shelters.size()==2)
 assert(shelters.any(func(shelter):return Vector2(shelter.position.x,shelter.position.z).distance_to(Vector2(goal))<1))

 assert(game.restore_save(original)=="battle")
 game.begin_enemy_phase()
 var detained=game.Civilians.advance(game)
 assert(detained.size()==1 and detained[0].status=="taken" and detained[0].from==detained[0].to)
 assert(game.Civilians.taken(2,site.id) in game.story_seen and delivered not in game.story_seen)
 assert(game.Outcomes.lines(edition.story,2,"closing",game.story_seen)[-1].speaker=="lyra")
 assert(not game.Outcomes.lines(edition.story,2,"closing",game.story_seen).any(func(line):return "Eda’s wheel" in line.text))
 assert(game.restore_save(original)=="battle")
 game.trials.flags.civilians=false
 assert(game.Civilians.advance(game).is_empty())
 field.queue_free();await process_frame
 print("PASS: expanded Greywood, southern patrol enters on turn two, two shelters, escort protected or detained, saved outcome and distinct closing scenes")
 quit()
