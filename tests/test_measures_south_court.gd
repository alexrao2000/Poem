extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Scenery=preload("res://scripts/scenery.gd")

func _initialize():call_deferred("run")

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty(),draft.playtest_problem())
 var edition=draft.compile()
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"measures_south_court",Rules.DEFAULT_COMBAT_SEED))
 assert(game.board_size()==Vector2i(22,16) and game.valid_save(game.save_data("battle")))
 assert(game.capture_tiles()==[Vector2i(13,2),Vector2i(6,3)] and game.standard_hold_required(game.info()))
 var level=game.info().duplicate(true)
 for y in range(11):level.map[y]=level.map[y].substr(0,9)+"#"+level.map[y].substr(10)
 assert(draft.route_from_deployment(level,game.objective_position()),"The south court can reach the east standard with the inner galleries closed")
 assert(draft.route_between(level,game.Courier.destination(game),[game.objective_position()]))
 var records=Vector2i(18,7)
 var site=game.site_events_at(records)[0]
 var meret=game.living("player").filter(func(unit):return unit.id=="recruit_meret")[0]
 assert(game.move_unit(meret,records) and game.pending_site_scenes().is_empty())
 assert(game.wait_unit(meret) and site in game.pending_site_scenes())
 game.complete_site_scene(site)
 var witness=draft.index_for("witness")
 var resumed=Rules.new(edition.content)
 assert(resumed.import_code(game.export_code("battle"))=="battle")
 assert(resumed.site_events_at(records).is_empty() and game.site_scene_token(site) in resumed.story_seen)
 assert(Draft.Outcomes.lines(edition.story,witness,"opening",resumed.story_seen).any(func(line):return "Three drivers wait" in line.text))

 var jory=game.living("player").filter(func(unit):return unit.id=="recruit_jory")[0]
 var bailiff=game.living("enemy").filter(func(unit):return unit.name=="Seal-yard bailiff")[0]
 assert(game.move_unit(jory,Vector2i(15,13)) and game.can_attack(jory,bailiff))
 var scenery=Scenery.new();scenery.batching_enabled=false
 var map=Node3D.new();root.add_child(map);scenery.landscape(map,game)
 assert(map.get_node("WatchListDesk").position.distance_to(Vector3(17.75,0,6.82))<.01)
 assert(map.get_node("WatchListDesk").has_node("WatchList"))
 assert(map.find_children("SealYardBoundary*","Node3D",false,false).size()>20)
 var context=scenery.combat_context(game,jory,bailiff)
 assert(context.measures_south_court)
 var arena=Node3D.new();root.add_child(arena);scenery.battle_landscape(arena,Vector3.ZERO,context)
 assert(arena.get_node("WatchListDesk").has_node("Inkpot") and arena.has_node("CountersealOffice"))
 map.free();arena.free()

 var sera=game.living("player").filter(func(unit):return unit.id=="sera")[0]
 sera.x=13;sera.y=2
 game.begin_enemy_phase()
 assert(game.standard_hold_turn==1 and game.result().is_empty())
 game.next_player_turn()
 assert(game.result()=="victory")
 resumed.trials.flags.courier=true
 var runner=resumed.living("player").filter(func(unit):return unit.id=="recruit_jory")[0]
 runner.x=13;runner.y=2
 assert(resumed.Courier.take_action(resumed,runner) and resumed.Courier.carrying(resumed,runner))
 assert(resumed.result().is_empty())
 print("PASS: House of Measures has a southern approach to both standards and the receiving desk, still requires a full enemy phase, and keeps the clerk’s watch list through a save")
 quit()
