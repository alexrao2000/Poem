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
 assert(Debug.start(game,"pale_settling_basin",Rules.DEFAULT_COMBAT_SEED))
 assert(game.board_size()==Vector2i(36,24) and game.objective_position()==Vector2i(12,3))
 var level=game.info().duplicate(true)
 for y in range(12):level.map[y]=level.map[y].substr(0,9)+"~"+level.map[y].substr(10)
 assert(draft.route_from_deployment(level,game.objective_position()),"The outer deck connects both banks when the old crossings close")
 level.map[15]=level.map[15].substr(0,9)+"~"+level.map[15].substr(10)
 assert(not draft.route_from_deployment(level,game.objective_position()))
 var lyra=game.living("player").filter(func(unit):return unit.id=="lyra")[0]
 var bram=game.living("player").filter(func(unit):return unit.id=="bram")[0]
 var surveyor=game.living("enemy").filter(func(unit):return unit.name=="Lower lock surveyor")[0]
 var landing=Vector2i(11,12)
 var end=Vector2i(12,12)
 var gate=game.Winch.control(game,lyra)
 var planks=game.Winch.water_span(gate)
 assert(gate.id=="settling_gate" and planks==[Vector2i(9,12),Vector2i(10,12)])
 assert(game.movement_path(bram,landing).is_empty())
 var roundabout=game.reachable(bram,null,99)[end]
 assert(game.terrain(Vector2i(9,2))=="~" and planks.all(func(tile):return game.terrain(tile)=="~"))
 game.trials.flags.engineering=false
 assert(game.Winch.lower(game,lyra).is_empty() and game.can_act(lyra))
 game.trials.flags.engineering=true
 assert(game.Winch.lower(game,lyra)==gate and lyra.acted)
 assert(planks.all(func(tile):return game.terrain(tile)=="="))
 assert(game.reachable(bram,null,99)[end]==roundabout-6)
 assert(game.move_unit(bram,landing) and game.can_attack(bram,surveyor))
 var copy=Rules.new(edition.content)
 assert(copy.import_code(game.export_code("battle"))=="battle" and copy.Winch.lowered_decks(copy).size()==2)
 assert(Draft.Outcomes.lines(edition.story,game.chapter,"closing",copy.story_seen).any(func(line):return "compare their slips" in line.text))
 copy.story_seen.append(game.Outcomes.token(draft.index_for("measures"),game.Outcomes.DISPATCH))
 assert(copy.terrain(Vector2i(9,2))=="=" and planks.all(func(tile):return copy.terrain(tile)=="="))

 var scenery=Scenery.new();scenery.batching_enabled=false
 var map=Node3D.new();root.add_child(map);scenery.landscape(map,copy)
 assert(map.has_node("FloodgateDeck_9_12") and map.has_node("FloodgateDeck_10_12") and map.has_node("SettlingSluice/WaterGauge"))
 var context=scenery.combat_context(game,bram,surveyor)
 var arena=Node3D.new();root.add_child(arena);scenery.battle_landscape(arena,Vector3.ZERO,context)
 assert(context.pale_settling_basin and arena.has_node("SettlingSluice/WaterGauge"))
 assert(arena.get_node("BasinTowpath").mesh.size==Vector2(70,33))
 map.free();arena.free()
 print("PASS: Pale Weir’s outer deck and six-tile shortcut, paid winch action, saved planks, ledger’s independent northern bridge, and settling-basin scenery")
 verify_tailrace(draft,edition)
 quit()

func verify_tailrace(draft,edition: Dictionary):
 var wet=Rules.new(edition.content)
 assert(Debug.start(wet,"pale_tailrace_brake",Rules.DEFAULT_COMBAT_SEED))
 var receipt=wet.Outcomes.token(draft.index_for("measures"),"yard_armory")
 var north=Vector2i(24,11)
 var control=Vector2i(27,17)
 var level=wet.info()
 assert(wet.terrain(north)=="=" and wet.Flood.imminent(wet))
 wet.story_seen.erase(receipt)
 assert(wet.terrain(north)=="~")
 wet.story_seen.append(receipt)
 for lane in [15,22,-1]:
  var route=level.duplicate(true)
  for y in route.map.size():
   if y!=lane:route.map[y]=route.map[y].substr(0,24)+"~"+route.map[y].substr(25)
  assert(draft.route_between(route,control,[Vector2i(21,13)])==(lane>=0))

 var dry=Rules.new(edition.content)
 assert(dry.import_code(wet.export_code("battle"))=="battle")
 var meret=dry.at(Vector2i(27,16))
 var brake=dry.site_events_at(control)[0]
 var landscape=Scenery.new();landscape.batching_enabled=false
 var map=Node3D.new();root.add_child(map);landscape.landscape(map,dry)
 var handle=map.get_node("SpillwayBrake/Handle")
 assert(is_equal_approx(handle.rotation.z,.27))
 assert(dry.move_unit(meret,control) and dry.complete_site_scene(brake).is_empty())
 assert(dry.wait_unit(meret) and dry.complete_site_scene(brake).diverted)
 landscape.CharterLandscape.refresh_brake(map,dry)
 assert(is_equal_approx(handle.rotation.z,-.75) and not dry.Flood.active(dry))
 var sera=dry.at(Vector2i(27,15))
 var lookout=dry.at(Vector2i(30,15))
 var arena=Node3D.new();root.add_child(arena)
 var context=landscape.combat_context(dry,lookout,sera)
 landscape.battle_landscape(arena,Vector3.ZERO,context)
 assert(context.pale_spillway_braked and is_equal_approx(arena.get_node("SpillwayBrake/Handle").rotation.z,-.75))
 map.free();arena.free()

 var resumed=Rules.new(edition.content)
 assert(resumed.import_code(dry.export_code("battle"))=="battle" and not resumed.Flood.active(resumed))
 assert(resumed.last_surge.is_empty())
 var bram_hp=resumed.at(Vector2i(24,15)).hp
 for game in [wet,resumed]:
  game.begin_enemy_phase();game.next_player_turn()
 assert(wet.last_surge.losses=={"bram":8,"sera":8} and wet.at(Vector2i(24,15)).hp==bram_hp-8)
 assert(resumed.last_surge.is_empty() and resumed.at(Vector2i(24,15)).hp==bram_hp)
 resumed.begin_enemy_phase()
 assert(resumed.at(Vector2i(32,19)).name=="Tailrace relief")
 var testimony=resumed.Outcomes.lines(edition.story,draft.index_for("beacon"),"opening",resumed.story_seen)
 assert(testimony.any(func(line):return line.text.contains("two dry coats")))
 print("PASS: both tailrace crossings, the receipt bridge, the visible brake in map and duel views, eight damage prevented after reloading, and the note carried to West Beacon")
