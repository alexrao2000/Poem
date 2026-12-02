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
 assert(game.board_size()==Vector2i(32,22) and game.objective_position()==Vector2i(12,4))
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
 verify_larder(edition)
 print("PASS: expanded Crown Approach with the conditional moat bridge, scullery shortcut, larder restock, Sun Engine opening and Hard relief")
 quit()

func verify_larder(edition):
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"crown_night_larder",472019))
 var rhea=game.living("player").filter(func(unit):return unit.id=="rhea")[0]
 var lyra=game.living("player").filter(func(unit):return unit.id=="lyra")[0]
 var shutter=Vector2i(25,11)
 var switch=Vector2i(24,13)
 var larder=Vector2i(25,9)
 var opener=game.site_events_at(switch)[0]
 assert(game.terrain(shutter)=="#" and game.movement_path(lyra,larder).is_empty())
 var scenery=Scenery.new();scenery.batching_enabled=false
 var field=Node3D.new();root.add_child(field);scenery.landscape(field,game)
 var gate=field.get_node("KilnGate")
 assert(gate.position==Vector3(25,0,11) and is_equal_approx(gate.rotation.y,PI*.5))
 field.free()
 assert(game.move_unit(rhea,switch) and game.wait_unit(rhea))
 assert(game.complete_site_scene(opener).opened==opener.opens_tile and game.terrain(shutter)=="p")
 assert(game.movement_path(lyra,larder)==[Vector2i(25,12),shutter,Vector2i(25,10),larder])
 assert(lyra.potions==0 and game.move_unit(lyra,larder))
 var guard=game.living("enemy").filter(func(unit):return unit.name=="Larder guard")[0]
 assert(game.can_attack(lyra,guard) and game.forecast(lyra,guard).counter)
 assert(game.wait_unit(lyra))
 var restock=game.site_events_at(larder)[0]
 assert(game.complete_site_scene(restock).resupplied=="Lyra" and lyra.potions==2)
 var copy=Rules.new(edition.content)
 assert(copy.import_code(game.export_code("battle"))=="battle" and copy.terrain(shutter)=="p")
 var engine=edition.content.chapters.find_custom(func(level):return level.place=="The Sun Engine")
 assert(engine>=0 and copy.Outcomes.lines(edition.story,engine,"opening",copy.story_seen).any(func(line):return "the third" in line.text.to_lower()))
 copy.begin_enemy_phase()
 var relief=copy.living("enemy").filter(func(unit):return unit.name=="Outer palace relief")
 assert(relief.size()==1 and copy.pos(relief[0])==Vector2i(30,7))
