extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Valley=preload("res://scripts/world_map_battle.gd")
const Shutdown=preload("helpers/game_shutdown.gd")

func _initialize():call_deferred("run")

func run():
	var draft=Draft.new();draft.load_roads_between_template()
	assert(draft.playtest_problem().is_empty(),draft.playtest_problem())
	var compiled=draft.compile();var index=draft.data.chapters.size()-1
	for id in ["quarry_receipt","mill_blockade"]:
		var game=Rules.new(compiled.content);game.chapter=index;game.start_battle()
		var sites=game.available_site_scenes().filter(func(site):return site.has("shared_order"))
		assert(sites.size()==2)
		var chosen=sites.filter(func(site):return site.id==id)[0]
		var other=sites.filter(func(site):return site.id!=id)[0]
		var unit=game.living("player")[0];var target=game.pos(unit)
		var deadline=game.enemy_waves.filter(func(wave):return wave.unit.name==chosen.stop_reserve)[0].turn
		# Both pins follow their old chapter and can be reached on time from the landing.
		var chapter_key="kiln" if id=="quarry_receipt" else "mill"
		assert(chosen.revisit_chapter==draft.index_for(chapter_key))
		assert(draft.route_from_deployment(game.info(),Vector2i(chosen.position[0],chosen.position[1])))
		assert(abs(target.x-chosen.position[0])+abs(target.y-chosen.position[1])<=unit.move*deadline)
		unit.x=chosen.position[0];unit.y=chosen.position[1];unit.acted=true
		assert(game.complete_site_scene(chosen).intercepted==chosen.stop_reserve)
		assert(game.terrain(Vector2i(21,19))==("~" if id=="mill_blockade" else "="))
		assert(other not in game.available_site_scenes() and game.complete_site_scene(other).is_empty())
		assert(game.enemy_waves.any(func(wave):return wave.unit.name==other.stop_reserve))
		var saved=game.save_data("battle").duplicate(true);var resumed=Rules.new(compiled.content)
		assert(resumed.restore_save(saved)=="battle" and other not in resumed.available_site_scenes())
		assert(Draft.Outcomes.lines(compiled.story,index,"closing",game.story_seen).any(func(line):return "wet bowl" in line.text)==(id=="quarry_receipt"))
		assert(Draft.Outcomes.lines(compiled.story,index,"closing",game.story_seen).any(func(line):return "cost of the nails" in line.text)==(id=="mill_blockade"))
		saved.story_seen.append(game.site_scene_token(other));assert(not game.valid_save(saved))
		resumed.start_battle();assert(other in resumed.available_site_scenes() and chosen in resumed.available_site_scenes())
		resumed.turn=deadline;resumed.begin_enemy_phase()
		assert(chosen not in resumed.available_site_scenes())
	var level=draft.data.chapters[-1].level.duplicate(true)
	level.site_scenes=level.site_scenes.filter(func(site):return site.id!="mill_blockade")
	assert(not Rules.ReserveOrders.valid_orders(level))
	verify_east_stair(compiled,index)
	await verify_forward_approach(draft,compiled,index)
	await verify_approach_choice(draft,index)
	await verify_cart(compiled,index)
	await verify_blockade(compiled,index)
	print("PASS: both linked routes on the final table, deadlines, exclusive interceptions, chapter retry, suspended saves, divergent closing, campaign authoring and visible order pieces")
	quit()

func verify_forward_approach(draft,compiled: Dictionary,index: int):
	var game=Rules.new(compiled.content);game.chapter=index-1
	game.trials.flags.civilians=true;game.start_battle()
	var escort=game.Civilians.active(game).filter(func(site):return site.id=="kes")[0]
	for enemy in game.living("enemy"):enemy.hp=0
	for step in 15:
		game.Civilians.advance(game)
		if game.Civilians.active(game).is_empty():break
	var token=game.site_scene_token(escort)
	assert(token in game.story_seen and game.finish_chapter() and game.chapter==index)
	var approach=game.forward_approach(game.info(),game.story_seen)
	assert(approach.token==token and approach.positions.map(Rules.Winch.point)==[Vector2i(12,7),Vector2i(13,7)])
	assert(game.forward_approach(game.info(),[game.Civilians.taken(index-1,"kes")]).is_empty())
	assert(game.deployment_tiles()==game.info().deployment_positions)
	assert(Draft.Outcomes.lines(compiled.story,index,"opening",game.story_seen).any(func(line):return "shepherd’s fold" in line.text))
	var loaded_draft=Draft.new()
	assert(loaded_draft.decode(draft.encode()).is_empty() and loaded_draft.playtest_problem().is_empty())
	var branch=loaded_draft.data.chapters[index].outcomes.filter(func(beat):return beat.has("approach"))[0]
	branch.approach.positions[1]=branch.approach.positions[0].duplicate()
	assert(loaded_draft.route_link_problem(index).contains("clear starting tiles"))
	branch.approach.positions[1]=loaded_draft.data.chapters[index].level.enemies[0].position
	assert(loaded_draft.route_link_problem(index).contains("clear starting tiles"))
	branch.approach.positions[1]=[20,7]
	assert(loaded_draft.route_link_problem(index).contains("clear starting tiles"))
	assert(Debug.start(game,"council_north_saddle",74201))
	var app=load("res://main.tscn").instantiate()
	app.settings_path="";app.save_path="/private/tmp/poem-north-saddle-%d.json"%Time.get_ticks_usec()
	root.add_child(app);await process_frame
	app.game=game;app.story=compiled.story
	var camp=game.save_data("camp").duplicate(true)
	app.show_formation();await process_frame
	var forward=app.ui.find_child("FormationForwardApproach",true,false)
	var board=app.ui.find_child("FormationBoard",true,false)
	assert(not forward.button_pressed and Rules.Winch.point(board.start_tiles[4])==Vector2i(4,22))
	var default_scout=board.preview_rules.at(Vector2i(4,22))
	var abbey=Vector2i(20,7)
	var long_way=board.preview_rules.reachable(default_scout,{},60)[abbey]
	forward.button_pressed=true
	assert(board.start_tiles.slice(4).map(Rules.Winch.point)==[Vector2i(12,7),Vector2i(13,7)] and game.save_data("camp")==camp)
	assert(board.preview_rules.reachable(board.preview_rules.at(Vector2i(12,7)),{},60)[abbey]==8 and long_way>=24)
	board.choose(board.draft.find("recruit_tem"));board.choose(4)
	app.ui.find_child("CancelFormation",true,false).pressed.emit()
	assert(game.save_data("camp")==camp)
	app.show_formation();await process_frame
	app.ui.find_child("FormationForwardApproach",true,false).button_pressed=true
	board=app.ui.find_child("FormationBoard",true,false)
	var tem_slot=board.draft.find("recruit_tem")
	if tem_slot!=4:board.choose(tem_slot);board.choose(4)
	app.ui.find_child("ApplyFormation",true,false).pressed.emit()
	var loaded=Rules.new(compiled.content)
	assert(loaded.load_game(app.save_path)=="camp" and loaded.forward_deployment)
	assert(loaded.deployment_slots()[4]=="recruit_tem")
	var forged=loaded.save_data("camp").duplicate(true);forged.story_seen.erase(token)
	assert(not loaded.valid_save(forged))
	loaded.start_battle()
	var starting=Vector2i(12,7)
	var scout=loaded.at(starting)
	assert(scout.id=="recruit_tem" and loaded.at(Vector2i(4,20)).team=="player")
	assert(loaded.move_unit(scout,Vector2i(12,8)) and loaded.wait_unit(scout))
	assert(loaded.import_code(loaded.export_code("battle"))=="battle" and loaded.forward_deployment and loaded.at(Vector2i(12,8)).id=="recruit_tem")
	assert(loaded.rewind.use(loaded) and loaded.at(starting).id=="recruit_tem")
	await Shutdown.dispose(app)
	print("PASS: escorting Kes unlocks a read-only formation preview, commits two selected forward slots, and preserves them across camp, battle transfer and phase recall")

func verify_approach_choice(draft,index: int):
	var exported=Draft.new()
	assert(exported.decode(draft.encode()).is_empty())
	var branches=exported.data.chapters[index].outcomes.filter(func(beat):return beat.has("approach"))
	assert(branches.size()==2)
	var pilot=branches[1]
	var original=pilot.duplicate(true)
	pilot.merge({"chapter":branches[0].chapter,"event":branches[0].event},true)
	assert(exported.route_link_problem(index).contains("different consequence"))
	pilot.merge(original,true)
	assert(exported.playtest_problem().is_empty())
	var built=exported.compile()
	var game=Rules.new(built.content)
	assert(Debug.start(game,"council_two_approaches",74331))
	var north=Rules.Outcomes.token(index-1,"kes")
	var landing=Rules.Outcomes.token(draft.index_for("quay"),Rules.Outcomes.DISPATCH)
	var level=game.info()
	var west=[Vector2i(12,7),Vector2i(13,7)]
	var east=[Vector2i(28,16),Vector2i(29,15)]
	assert(Rules.forward_approaches(level,[]).is_empty())
	assert(Rules.forward_approaches(level,[landing]).map(func(route):return route.name)==["Pilots’ landing"])
	assert(Rules.forward_approaches(level,game.story_seen).map(func(route):return route.name)==["North saddle","Pilots’ landing"])
	assert(Rules.Outcomes.lines(built.story,index,"opening",[landing]).any(func(line):return line.text.contains("shallow boat")))
	assert(game.Ferries.available_sites(game,level)[0].id=="pilots_ferry")
	var app=load("res://main.tscn").instantiate()
	app.settings_path="";app.save_path="/private/tmp/poem-council-approaches-%d.json"%Time.get_ticks_usec()
	root.add_child(app);await process_frame
	app.game=game;app.story=built.story
	var camp=game.save_data("camp").duplicate(true)
	app.show_formation();await process_frame
	var choice=app.ui.find_child("FormationApproachChoice",true,false)
	assert(choice.item_count==3 and choice.selected==0)
	var board=app.ui.find_child("FormationBoard",true,false)
	var standard=Vector2i(37,3)
	var original_route=board.preview_rules.reachable(board.preview_rules.at(Vector2i(4,22)),{},100)
	choice.item_selected.emit(1)
	assert(choice.selected==1 and board.start_tiles.slice(4).map(Rules.Winch.point)==west)
	choice.item_selected.emit(2)
	assert(choice.selected==2 and board.start_tiles.slice(4).map(Rules.Winch.point)==east)
	var front=board.preview_rules.at(east[0])
	var pilot_route=board.preview_rules.reachable(front,{},100)
	assert(pilot_route[standard]<original_route[standard])
	assert(game.save_data("camp")==camp)
	app.ui.find_child("DefaultFormation",true,false).pressed.emit()
	assert(choice.selected==0 and board.start_tiles==level.deployment_positions)
	choice.item_selected.emit(2)
	app.ui.find_child("ApplyFormation",true,false).pressed.emit()
	var copy=Rules.new(built.content)
	assert(copy.load_game(app.save_path)=="camp" and copy.forward_approach_token==landing)
	var unavailable=copy.save_data("camp").duplicate(true)
	unavailable.story_seen.erase(landing)
	assert(not copy.valid_save(unavailable))
	var legacy=copy.save_data("camp").duplicate(true)
	legacy.erase("forward_approach_token")
	assert(game.restore_save(legacy)=="camp" and game.deployment_approach().token==north)
	copy.start_battle()
	assert(copy.at(east[0]).id==front.id)
	assert(copy.import_code(copy.export_code("battle"))=="battle" and copy.deployment_approach().token==landing)
	assert(copy.wait_unit(copy.at(east[0])))
	assert(copy.rewind.use(copy) and copy.at(east[0]).id==front.id and not copy.at(east[0]).acted)
	await Shutdown.dispose(app)
	print("PASS: the two earned approaches switch between both starts and Main road, save the chosen token, preserve old North saddle saves and reopen after editor transfer")

func verify_east_stair(compiled: Dictionary,index: int):
	for recovered in [false,true]:
		var game=Rules.new(compiled.content);game.chapter=index
		if recovered:game.story_seen.append(Rules.Outcomes.token(index-1,"counterproof_box"))
		game.start_battle()
		assert(game.board_size()==Vector2i(42,28) and game.capture_tiles()==[Vector2i(37,3),Vector2i(20,7)])
		var lyra=game.living("player")[0];lyra.x=25;lyra.y=21
		var route=game.reachable(lyra,game.occupied_tiles(),60)
		assert(game.terrain(Vector2i(25,18))==("=" if recovered else "~"))
		assert(route[Vector2i(25,17)]==(4 if recovered else 14))
		var bell=Valley.CharterSteps.bell_site(game.info())
		var tile=Vector2i(bell.position[0],bell.position[1])
		assert(route.has(tile) and tile==Vector2i(39,12))
		var scenery=preload("res://scripts/scenery.gd").new();scenery.batching_enabled=false
		var field=Node3D.new();root.add_child(field);scenery.landscape(field,game)
		assert(field.has_node("ValleyLandmarks/SurveyCrossing_25_18")==recovered)
		var station=field.get_node("ValleyLandmarks/TerraceBell")
		assert(station.get_node("WardSignal").visible and not station.get_node("OpenSignal").visible)
		game.turn=9
		var guard=game.at(Vector2i(38,15))
		var context=scenery.combat_context(game,{"x":39,"y":15},guard)
		assert(context.council.has("bell") and not context.council.bell.cleared)
		var arena=Node3D.new();root.add_child(arena);scenery.battle_landscape(arena,Vector3.ZERO,context)
		assert(arena.has_node("TerraceBell/BellCasting") and arena.has_node("CouncilOuterTerrace"));arena.free()
		if recovered:
			lyra.x=tile.x;lyra.y=tile.y
			assert(game.wait_unit(lyra) and game.complete_site_scene(bell).intercepted==bell.stop_reserve)
			Valley.refresh_chapter_signals(field,game)
			assert(station.get_node("OpenSignal").visible and not station.get_node("WardSignal").visible)
		game.begin_enemy_phase()
		assert(game.living("enemy").any(func(enemy):return enemy.name==bell.stop_reserve)!=recovered)
		var resumed=Rules.new(compiled.content)
		assert(resumed.import_code(game.export_code("battle"))=="battle")
		var lines=Draft.Outcomes.lines(compiled.story,index,"closing",resumed.story_seen)
		assert(lines.any(func(line):return "seamstress" in line.text)==recovered)
		assert(scenery.combat_context(resumed,{"x":39,"y":15},guard).council.bell.cleared==recovered)
		field.free()
	print("PASS: the 42 × 28 chart, ten-step copper crossing, contested bell, phase-nine relief, two ending paths and shared table and duel props")

func verify_cart(compiled: Dictionary,index: int):
	var app=load("res://main.tscn").instantiate()
	app.settings_path="";app.save_path="/private/tmp/poem-wagon-warrant-%d.json"%Time.get_ticks_usec()
	root.add_child(app);await process_frame
	var game=Rules.new(compiled.content);game.chapter=index;game.action_saves=true;game.start_battle()
	app.game=game;app.story=compiled.story
	app.make_map();app.show_battle()
	var orders=app.world.get_node("WarTableOrders")
	var granary=orders.get_node("quarry_receipt")
	var mill=orders.get_node("mill_blockade")
	assert(granary.visible and granary.get_node("Order").visible and not granary.get_node("Cart").visible)
	assert(mill.visible and mill.get_node("Order").visible and not mill.get_node("Cart").visible)
	assert(granary in Valley.tabletop_pieces(game,app.world,[]) and mill in Valley.tabletop_pieces(game,app.world,[]))
	var site: Dictionary=granary.get_meta("site")
	var tile=Vector2i(site.position[0],site.position[1])
	var mill_site: Dictionary=mill.get_meta("site")
	var mill_tile=Vector2i(mill_site.position[0],mill_site.position[1])
	verify_arena(app,game,tile,"grain_yard","CharterGrainWagon",false)
	verify_arena(app,game,mill_tile,"mill_gate","MillWagonBlockade",false)
	var unit=game.living("player")[0];unit.x=tile.x;unit.y=tile.y
	assert(game.wait_unit(unit))
	var presented=[false]
	present_order(app,presented)
	while app.screen!="dialogue":await process_frame
	app.finish_dialogue()
	var cart=granary.get_node("Cart")
	while not cart.visible:await process_frame
	assert(cart.position.y>0 and not presented[0] and not mill.visible and not granary.get_node("Order").visible)
	var resumed=Rules.new(compiled.content)
	assert(resumed.load_game(app.save_path)=="battle" and game.site_scene_token(site) in resumed.story_seen)
	while not presented[0]:await process_frame
	assert(cart.position.is_equal_approx(Vector3.ZERO))
	app.game=resumed;app.make_map();app.show_battle()
	assert(app.world.get_node("WarTableOrders/quarry_receipt/Cart").is_visible_in_tree())
	assert(not app.world.get_node("WarTableOrders/mill_blockade").visible)
	app.terrain_card.inspect(resumed,tile)
	assert(app.terrain_card.dialogue.visible and app.terrain_card.dialogue.text=="Wagon warrant delivered")
	assert("sent to" in app.battle_atlas_tile_summary(mill_tile,[]))
	verify_arena(app,resumed,tile,"grain_yard","CharterGrainWagon",true)
	verify_arena(app,resumed,mill_tile,"mill_gate","MillWagonBlockade",false)
	resumed.start_battle();app.make_map()
	resumed.turn=4;resumed.begin_enemy_phase();app.highlight()
	assert(Valley.Orders.tile_caption(resumed,tile)=="Interception closed")
	assert(not app.world.get_node("WarTableOrders/quarry_receipt").visible and app.world.get_node("WarTableOrders/mill_blockade").visible)
	resumed.next_player_turn()
	var courier=resumed.living("player")[0];courier.x=mill_tile.x;courier.y=mill_tile.y
	assert(resumed.wait_unit(courier) and resumed.complete_site_scene(mill_site).intercepted==mill_site.stop_reserve)
	verify_arena(app,resumed,mill_tile,"mill_gate","MillWagonBlockade",true)
	verify_arena(app,resumed,tile,"grain_yard","CharterGrainWagon",false)
	var distant_context: Dictionary=app.scenery.combat_context(resumed,{"x":9,"y":3},{"x":10,"y":3})
	assert(not distant_context.get("wagon_delivery",false))
	await Shutdown.dispose(app)

func present_order(app,presented: Array):
	presented[0]=await app.present_site_scenes()

func verify_blockade(compiled: Dictionary,index: int):
	var app=load("res://main.tscn").instantiate()
	app.settings_path="";app.save_path="/private/tmp/poem-blockade-%d.json"%Time.get_ticks_usec()
	root.add_child(app);await process_frame
	var game=Rules.new(compiled.content)
	assert(Debug.start(game,"council_terraces",80127))
	app.game=game;app.story=compiled.story;app.make_map();app.show_battle()
	var deck=Vector2i(21,19)
	var bank=Vector2i(21,17)
	var order=game.info().site_scenes.filter(func(site):return site.id=="mill_blockade")[0]
	var token=game.ReserveOrders.blockade_token(index,order)
	var jory=game.at(Vector2i(20,20))
	assert(game.move_unit(jory,Vector2i(21,20)))
	assert(game.reachable(jory,{},60)[bank]==3)
	var blocking=game.at(Vector2i(25,21))
	blocking.x=deck.x;blocking.y=deck.y
	assert(game.wait_unit(jory) and order not in game.pending_site_scenes())
	assert(game.complete_site_scene(order).is_empty() and game.terrain(deck)=="=")
	app.terrain_card.inspect(game,game.pos(jory))
	assert("Clear the bridge" in app.terrain_card.dialogue.text)
	blocking.x=25;blocking.y=21
	var forged=game.save_data("battle").duplicate(true)
	forged.story_seen.append(token)
	assert(not game.valid_save(forged))
	var presented=[false]
	present_order(app,presented)
	while app.screen=="dialogue":
		app.advance_dialogue()
		await process_frame
	while not presented[0]:await process_frame
	assert(token in game.story_seen and game.terrain(deck)=="~" and game.terrain_profile(deck).name=="Wagon blockade")
	assert(game.reachable(jory,{},60)[bank]==11 and not game.reachable(jory,{},60).has(deck))
	var enemy=jory.duplicate();enemy.team="enemy"
	assert(not game.reachable(enemy,{},60).has(deck))
	enemy.airborne=true
	assert(game.reachable(enemy,{},60).has(deck))
	assert(app.world.get_node("WarTableOrders/mill_blockade/Blockade").is_visible_in_tree())
	assert("Wagon blockade" in app.battle_atlas_tile_summary(deck,[]))
	assert(game.enemy_waves.any(func(wave):return wave.unit.name=="Ash road reserve"))
	assert(not game.enemy_waves.any(func(wave):return wave.unit.name==order.stop_reserve))
	var resumed=Rules.new(compiled.content)
	assert(resumed.load_game(app.save_path)=="battle" and resumed.terrain(deck)=="~")
	assert(resumed.rewind.use(resumed) and resumed.terrain(deck)=="=" and token not in resumed.story_seen)
	assert(resumed.enemy_waves.any(func(wave):return wave.unit.name==order.stop_reserve))
	var copy=Draft.new();copy.load_roads_between_template()
	var custom=Draft.new();assert(custom.decode(copy.encode()).is_empty())
	var chapter=custom.data.chapters[index].level
	var site=chapter.site_scenes.filter(func(entry):return entry.id==order.id)[0]
	assert(Rules.Winch.point(site.block_deck)==deck and custom.playtest_problem().is_empty(),custom.playtest_problem())
	app.campaign_draft=custom;app.campaign_editor_chapter=index;app.show_campaign_editor("title")
	var editor=app.campaign_editor
	await editor.open_tile_event(Vector2i(21,20))
	assert(editor.find_child("EditorBlockadeDeck",true,false).button_pressed)
	var x=editor.find_child("EditorBlockadeDeck0",true,false)
	x.value=23
	assert(Rules.Winch.point(site.block_deck)==Vector2i(23,19) and custom.playtest_problem().contains("beside the blockade order"))
	x.value=21
	assert(Rules.Winch.point(site.block_deck)==deck and custom.playtest_problem().is_empty())
	await Shutdown.dispose(app)
	print("PASS: the mill order waits for an empty deck, closes ground routes to both armies, holds on save, and reopens on phase recall")

func verify_arena(app,game,tile: Vector2i,setting: String,fixture: String,delivered: bool):
	var settings: bool=app.scenery.batching_enabled;app.scenery.batching_enabled=false
	var before: Dictionary=game.save_data("battle").duplicate(true)
	for distance in [1,3]:
		var context: Dictionary=app.scenery.combat_context(game,{"x":tile.x-distance,"y":tile.y},{"x":tile.x,"y":tile.y})
		assert(context.field_setting==setting and context.get("wagon_delivery",false)==delivered)
		var stage=Node3D.new();root.add_child(stage)
		app.scenery.battle_landscape(stage,Vector3.ZERO,context)
		if setting=="mill_gate" and game.terrain(tile)=="=":
			assert(stage.has_node("ArenaMillRace") and stage.has_node("ArenaDeck") and not stage.has_node("ArenaWater"))
			assert(stage.get_node("ArenaGround").position.y<0)
		var props=stage.find_children(fixture,"Node3D",true,false)
		assert(props.size()==int(delivered))
		if delivered:assert(props[0].find_children("WagonWarrantCloth","MeshInstance3D",true,false).size()==1)
		stage.free()
	assert(game.save_data("battle")==before)
	app.scenery.batching_enabled=settings
