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
 assert(game.board_size()==Vector2i(23,16) and game.objective_position()==Vector2i(12,3))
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
 quit()
