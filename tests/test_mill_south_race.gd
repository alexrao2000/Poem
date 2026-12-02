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
 assert(Debug.start(game,"mill_south_race",Rules.DEFAULT_COMBAT_SEED))
 assert(game.board_size()==Vector2i(23,16) and game.objective_position()==Vector2i(12,5) and game.info().objective=="rout")
 var level=game.info().duplicate(true)
 for y in range(11):level.map[y]=level.map[y].substr(0,3)+"~"+level.map[y].substr(4)
 assert(draft.route_from_deployment(level,game.objective_position()),"The lower crossing reaches the mill with the three original routes closed")
 level.map[13]=level.map[13].substr(0,3)+"~"+level.map[13].substr(4)
 assert(not draft.route_from_deployment(level,game.objective_position()))
 assert(game.enemy_waves.any(func(wave):return wave.unit.name=="Granite dock crew" and wave.turn==5))
 var buyer=game.living("player").filter(func(unit):return unit.id=="recruit_jory")[0]
 var rider=game.living("enemy").filter(func(unit):return unit.name=="Grain cart rider")[0]
 var site=game.Armory.sites(game.info())[0]
 var stock=game.Workshop.ingots(game)
 assert(game.move_unit(buyer,game.Armory.point(site)) and game.Armory.station(game,buyer)==site)
 assert(game.Armory.buy(game,buyer,site,"riders_bane") and buyer.acted)
 assert(game.Workshop.ingots(game)==stock-1 and game.Supply.owns(game,buyer,"riders_bane"))
 var copy=Rules.new(edition.content)
 assert(copy.import_code(game.export_code("battle"))=="battle" and copy.Workshop.ingots(copy)==stock-1)
 assert(Draft.Outcomes.lines(edition.story,draft.index_for("steps"),"opening",copy.story_seen).any(func(line):return "notched weight" in line.text))
 game.begin_enemy_phase();game.next_player_turn()
 assert(game.move_unit(buyer,Vector2i(12,13)) and game.can_attack(buyer,rider))
 var before=game.forecast(buyer,rider)
 assert(game.Supply.equip_field(game,buyer,"riders_bane"))
 var effective=game.forecast(buyer,rider)
 assert(not before.effective and effective.effective and effective.damage>before.damage)

 var scenery=Scenery.new();scenery.batching_enabled=false
 var map=Node3D.new();root.add_child(map);scenery.landscape(map,game)
 assert(map.has_node("WheelGearShed/GearBench") and map.has_node("MillShiftBell"))
 assert(map.get_node("WheelGearShed").position==Vector3(10,0,12))
 var context=scenery.combat_context(game,buyer,rider)
 var arena=Node3D.new();root.add_child(arena);scenery.battle_landscape(arena,Vector3.ZERO,context)
 assert(context.mill.has("south_shed_x") and arena.has_node("WheelGearShed/GearBench") and arena.has_node("MillWaterwheel"))
 map.free();arena.free()
 print("PASS: Mill Gate has a fourth crossing, a saved one-ingot armory, a stronger mounted forecast, and a south shed in both views")
 quit()
