extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Scenery=preload("res://scripts/scenery.gd")
const Surface=preload("res://scripts/map_surface.gd")

func _initialize():call_deferred("run")

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty(),draft.playtest_problem())
 var edition=draft.compile()
 var stock=Rules.new()
 assert(Debug.start(stock,"sun_ring_drainage",Rules.DEFAULT_COMBAT_SEED) and stock.chapter==11)
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"sun_ring_drainage",Rules.DEFAULT_COMBAT_SEED) and game.chapter==12)
 assert(game.board_size()==Vector2i(23,16) and game.objective_position()==Vector2i(12,4) and game.info().objective=="boss")
 var initial=game.save_data("battle").duplicate(true)
 assert(game.enemy_waves.size()==1 and game.turn==4 and game.valid_save(initial))
 var site=game.available_site_scenes()[0]
 assert(site.id=="drainage_signal" and site.stop_reserve=="Anchor detail")

 var oren=game.living("player").filter(func(unit):return unit.id=="oren")[0]
 var lane=[Vector2i(6,12),Vector2i(7,12),Vector2i(8,12),Vector2i(9,12),Vector2i(10,12)]
 assert(game.movement_path(oren,lane[-1])==lane)
 for tile in lane.slice(1):
  assert(game.terrain(tile)=="=" and game.terrain(tile+Vector2i.UP)=="~")
  assert(Surface.height_at(game,tile)==Surface.BRIDGE_HEIGHT)
 var scenery=Scenery.new();scenery.batching_enabled=false
 var world=Node3D.new();root.add_child(world);scenery.landscape(world,game)
 var decks=world.get_children().filter(func(node):
  return node is Node3D and node.has_node("BridgePlank") and node.position.z==12)
 assert(decks.size()==4 and world.has_node("SunEngineVault"))

 var rhea=game.living("player").filter(func(unit):return unit.id=="rhea")[0]
 var rng=game.rng.state
 assert(game.move_unit(rhea,Vector2i(5,11)) and game.wait_unit(rhea))
 assert(game.pending_site_scenes().has(site))
 assert(game.complete_site_scene(site).intercepted=="Anchor detail")
 assert(game.enemy_waves.is_empty() and not game.available_site_scenes().has(site))
 assert(game.rng.state==rng)
 var resumed=Rules.new(edition.content)
 assert(resumed.import_code(game.export_code("battle"))=="battle")
 assert(resumed.enemy_waves.is_empty() and resumed.site_scene_token(site) in resumed.story_seen)
 assert("anchor crew" in game.Outcomes.lines(edition.story,12,"closing",resumed.story_seen)[-1].text)

 assert(game.restore_save(initial)=="battle")
 game.begin_enemy_phase()
 var detail=game.at(Vector2i(11,12))
 assert(detail!=null and detail.name=="Anchor detail" and not detail.acted)
 assert(game.enemy_waves.is_empty() and not game.available_site_scenes().has(site))
 assert(game.Outcomes.lines(edition.story,12,"closing",game.story_seen).all(func(line):return "anchor crew" not in line.text))
 world.queue_free();await process_frame
 print("PASS: wider Sun Engine in both campaigns, four connected condenser decks, a saved signal recalls the Anchor detail, and skipping it brings the detail into play")
 quit()
