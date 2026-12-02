extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Scenery=preload("res://scripts/scenery.gd")
const Surface=preload("res://scripts/map_surface.gd")

func _initialize():call_deferred("run")

func unit(game,id: String) -> Dictionary:
 return game.units.filter(func(member):return member.id==id)[0]

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty())
 var edition=draft.compile()
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"reed_south_approach",Rules.DEFAULT_COMBAT_SEED))
 assert(game.board_size()==Vector2i(25,18) and game.objective_position()==Vector2i(12,4))
 var lyra=unit(game,"lyra")
 var tarin=unit(game,"tarin")
 var guard=unit(game,"enemy_6")
 var site=game.Winch.control(game,lyra)
 var near=Vector2i(5,11)
 var far=Vector2i(6,11)
 var landing=Vector2i(7,11)
 assert(site.id=="lower_towpath_deck" and game.terrain(near)=="~" and game.terrain(far)=="~")
 assert(not game.reachable(tarin).has(landing))
 var original=game.save_data("battle").duplicate(true)
 var rng=game.rng.state
 game.trials.flags.engineering=false
 assert(game.Winch.control(game,lyra).is_empty() and game.Winch.lower(game,lyra).is_empty())
 game.trials.flags.engineering=true
 assert(game.Winch.lower(game,lyra)==site and lyra.acted)
 assert(game.terrain(near)=="=" and game.terrain(far)=="=" and game.rng.state==rng)
 assert(game.reachable(guard).has(near),"The Towpath guard can use the same lowered deck")
 assert(game.movement_path(tarin,landing)==[Vector2i(3,11),Vector2i(4,11),near,far,landing])
 assert(game.move_unit(tarin,landing) and game.can_attack(tarin,guard))
 var outcome=game.Outcomes.lines(edition.story,1,"closing",game.story_seen)
 assert(outcome[-1].speaker=="mara" and "counterweight key" in outcome[-1].text)
 var saved=Rules.new(edition.content)
 assert(saved.import_code(game.export_code("battle"))=="battle" and saved.terrain(far)=="=")
 assert(saved.pos(unit(saved,"tarin"))==landing and saved.rng.state==rng)
 var scenery=Scenery.new();scenery.batching_enabled=false
 var world=Node3D.new();root.add_child(world)
 scenery.landscape(world,saved)
 for point in [near,far]:
  var deck=world.get_node("FloodgateDeck_%d_%d"%[point.x,point.y])
  assert(deck.position==Vector3(point.x,0,point.y) and is_zero_approx(deck.rotation.y))
  var boards=deck.get_children().filter(func(node):return node.position.y<Surface.BRIDGE_HEIGHT)
  assert(boards.size()==5 and is_equal_approx(boards[0].position.y+.04,Surface.height_at(saved,point)))
 assert(game.restore_save(original)=="battle")
 assert(game.terrain(near)=="~" and game.Outcomes.lines(edition.story,1,"closing",game.story_seen).size()==outcome.size()-1)
 world.queue_free();await process_frame
 verify_wagons(game,edition)
 print("PASS: expanded Reed Crossing, lower deck, permanent causeway, carried ferry-slate bridge, saved wagon journey and both wagon outcomes")
 quit()

func verify_wagons(game,edition):
 game.chapter=1
 game.trials.flags.civilians=true
 game.start_battle()
 var landing=Vector2i(22,14)
 assert(game.terrain(Vector2i(5,16))=="=" and game.terrain(Vector2i(6,16))=="=")
 assert(game.terrain(landing)=="~" and game.Civilians.active(game)[0].id=="flour_wagons")
 assert(Debug.start(game,"reed_flour_wagons",Rules.DEFAULT_COMBAT_SEED))
 var wagon=game.Civilians.active(game)[0]
 assert(game.terrain(landing)=="=" and game.Civilians.next_tile(game,wagon)==landing)
 var initial=game.save_data("battle").duplicate(true)
 game.begin_enemy_phase()
 var crossing=game.next_player_turn()[0]
 assert(crossing.status=="moving" and crossing.to==landing)
 var copy=Rules.new(edition.content)
 assert(copy.import_code(game.export_code("battle"))=="battle" and copy.Civilians.position(copy,wagon)==landing)
 game.begin_enemy_phase()
 assert(game.next_player_turn()[0].status=="safe" and game.site_scene_token(wagon) in game.story_seen)
 var sheltered=game.Outcomes.lines(edition.story,1,"closing",game.story_seen)
 assert(sheltered[-1].speaker=="mara" and "bakery" in sheltered[-1].text)
 assert(game.restore_save(initial)=="battle")
 var lyra=unit(game,"lyra")
 assert(game.move_unit(lyra,Vector2i(19,13)) and game.wait_unit(lyra))
 game.begin_enemy_phase()
 assert(game.next_player_turn()[0].status=="taken")
 var detained=game.Outcomes.lines(edition.story,1,"closing",game.story_seen)
 assert(detained[-1].speaker=="lyra" and "wheel marks" in detained[-1].text)
