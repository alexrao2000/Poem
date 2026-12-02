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
 var game=Rules.new(edition.content);game.chapter=10;game.start_battle()
 var crossing=Vector2i(8,12)
 var far=Vector2i(9,12)
 var rescue_token=game.Outcomes.token(9,"quench_workers")
 assert(game.board_size()==Vector2i(24,16) and game.objective_position()==Vector2i(12,4))
 assert(game.terrain(crossing)=="~")
 assert(game.info().promised_bridges.size()==1)
 var bridge=game.info().promised_bridges[0]
 assert(bridge.token==rescue_token and bridge.seen and game.Winch.point(bridge.position)==crossing)
 var stock=Rules.new()
 assert(Debug.start(stock,"crown_service_moat",Rules.DEFAULT_COMBAT_SEED) and stock.terrain(crossing)=="=")
 var uncompiled_story=JSON.parse_string(FileAccess.get_file_as_string("res://data/story.json"))
 assert(stock.Outcomes.lines(uncompiled_story,10,"opening",stock.story_seen).any(func(line):return "lay the service planks" in line.text))

 assert(Debug.start(game,"crown_service_moat",Rules.DEFAULT_COMBAT_SEED))
 var sera=game.living("player").filter(func(unit):return unit.id=="sera")[0]
 var guard=game.living("enemy").filter(func(unit):return unit.name=="Moat watch")[0]
 var rng=game.rng.state
 assert(game.terrain(crossing)=="=" and Surface.height_at(game,crossing)==Surface.BRIDGE_HEIGHT)
 assert(game.movement_path(sera,far)==[Vector2i(7,12),crossing,far])
 assert(game.move_unit(sera,far) and game.can_attack(sera,guard))
 assert(game.forecast(sera,guard).counter)

 var scenery=Scenery.new();scenery.batching_enabled=false
 var field=Node3D.new();root.add_child(field);scenery.landscape(field,game)
 var bridges=field.find_children("*","Node3D",false,false).filter(func(node):
  return node.position==Vector3(8,0,12) and node.has_node("BridgePlank"))
 assert(bridges.size()==1)
 var code=game.export_code("battle")
 var copy=Rules.new(edition.content);assert(copy.import_code(code)=="battle")
 assert(copy.terrain(crossing)=="=" and copy.rng.state==rng)
 assert(game.Outcomes.lines(edition.story,10,"opening",copy.story_seen).any(func(line):return "lay the service planks" in line.text))
 copy.story_seen.erase(rescue_token)
 assert(copy.terrain(crossing)=="~" and copy.terrain_profile(crossing).move==0)
 assert(game.Outcomes.lines(edition.story,10,"opening",copy.story_seen).all(func(line):return "lay the service planks" not in line.text))
 assert(game.pos(guard)==Vector2i(11,12))
 field.queue_free();await process_frame
 print("PASS: expanded Crown Approach, saved Reddeep rescue opens a real service bridge, it remains closed without the rescue, and a live Longbow guard can cover the crossing")
 quit()
