extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Shutdown=preload("res://tests/helpers/game_shutdown.gd")

func record(game) -> Dictionary:
	return JSON.parse_string(JSON.stringify(game.save_data("battle")))

func _initialize():call_deferred("run")

func run():
	var game=Rules.new()
	game.start_battle()
	assert(not game.save_data("battle").has("rewind"))
	game.trials.flags.tactical_rewind=true
	assert(not game.rewind.use(game))
	game.begin_enemy_phase();game.next_player_turn()
	var start=game.pos(game.units[0])
	var seed_before=game.rng.state
	var section=JSON.stringify(game.trials.checkpoint)
	assert(not game.rewind.use(game))
	assert(game.move_unit(game.units[0],Vector2i(start.x-1,start.y)))
	assert(game.wait_unit(game.units[0]))
	game.units[0].potions-=1;game.rng.randi()
	var saved=record(game)
	var resumed=Rules.new()
	assert(resumed.restore_save(saved)=="battle")
	resumed.action_saves=true
	assert(resumed.rewind.use(resumed) and resumed.rewind.spent==1)
	assert(resumed.pos(resumed.units[0])==start and not resumed.units[0].acted and resumed.units[0].potions==2)
	assert(resumed.rng.state==seed_before and resumed.action_saves and not resumed.trials.checkpoint.is_empty())
	assert(JSON.stringify(JSON.parse_string(section))==JSON.stringify(resumed.trials.checkpoint))
	assert(resumed.restore_save(record(resumed))=="battle" and not resumed.rewind.use(resumed))
	resumed.begin_enemy_phase();assert(not resumed.rewind.use(resumed))
	resumed.next_player_turn();resumed.wait_unit(resumed.units[0])
	resumed.trials.flags.tactical_rewind=false;assert(not resumed.rewind.use(resumed))
	resumed.trials.flags.tactical_rewind=true;assert(resumed.rewind.use(resumed))
	assert(resumed.restore_save(record(resumed))=="battle" and resumed.rewind.spent==2)
	resumed.wait_unit(resumed.units[0]);assert(not resumed.rewind.use(resumed))
	for kind in ["cross_turn","nested","foreign","recursive_checkpoint","fractional"]:
		var bad=saved.duplicate(true)
		match kind:
			"cross_turn":bad.rewind.opening.turn+=1
			"nested":bad.rewind.opening.rewind={}
			"foreign":bad.rewind.opening.campaign_id="another campaign"
			"recursive_checkpoint":bad.rewind.opening.trials.checkpoint=saved.duplicate(true)
			"fractional":bad.rewind.spent=0.5
		assert(not game.valid_save(bad))
	resumed.permadeath=true;resumed.trials.flags.death_legacies=true
	resumed.start_battle()
	var ally=resumed.units[1]
	resumed.death_door=true;ally.hp=0;resumed.DeathDoor.fall(resumed,ally);resumed.commit_casualties()
	assert(not resumed.rewind.sealed and resumed.rewind.use(resumed))
	ally=resumed.units[1];ally.hp=0;resumed.commit_casualties()
	assert(resumed.rewind.sealed and resumed.trials.credits==1)
	resumed.permadeath=false
	assert(resumed.restore_save(record(resumed))=="battle" and resumed.rewind.sealed)
	assert(not resumed.rewind.use(resumed) and resumed.trials.losses.has(ally.id))
	resumed.begin_enemy_phase();resumed.next_player_turn();resumed.wait_unit(resumed.units[0])
	assert(resumed.rewind.use(resumed) and resumed.trials.losses.has(ally.id))
	print("PASS: limited phase recalls, exact resources and rolls, charge persistence, save validation, death’s door and irreversible legacies")
	var app=load("res://main.tscn").instantiate();app.settings_path=""
	root.add_child(app);await process_frame
	await check_visual(app,false)
	await check_visual(app,true)
	await Shutdown.dispose(app)
	quit()

func check_visual(app,skip: bool):
	var game=Rules.new()
	game.trials.flags.tactical_rewind=true;game.action_saves=true
	game.start_battle()
	var ally=game.units[0]
	var start=game.pos(ally)
	assert(game.move_unit(ally,start+Vector2i.LEFT) and game.wait_unit(ally))
	var foe=game.living("enemy")[0]
	var foe_start=game.pos(foe)
	var step=game.reachable(foe).keys().filter(func(tile):return game.at(tile)==null)[0]
	foe.x=step.x;foe.y=step.y
	app.game=game
	app.save_path=Shutdown.fixture_save("phase-recall","POEM_RECALL_TEST_WORKSPACE")
	app.make_map();app.show_battle()
	app.click_tile(step);app.toggle_tracked_threat();app.cancel_selection()
	assert(app.tracked_threats.contains(foe) and app.markers.has_node("TrackedRange"))
	app.focus_map_company(0)
	var camera_view=app.map_navigation.capture_view()
	var old_x: float=app.unit_nodes[ally.id].sprite.global_position.x
	app.show_battle_menu(false,true)
	var confirm=app.battle_menu.find_children("*","Button",true,false).filter(func(b):return b.text=="Spend one recall")[0]
	confirm.pressed.emit()
	assert(app.busy and game.rewind.spent==1 and app.map_navigation.at_company())
	var recalled_enemy=game.at(foe_start)
	assert(recalled_enemy.id==foe.id and not is_same(recalled_enemy,foe))
	assert(app.tracked_threats.contains(recalled_enemy) and not app.tracked_threats.contains(foe))
	assert(app.markers.has_node("TrackedRange"))
	var saved=Rules.new()
	assert(saved.load_game(app.save_path)=="battle" and saved.rewind.spent==1 and saved.at(start).id==ally.id)
	var visual=app.world.get_node("PhaseRecallVisual")
	assert(visual.echoes.size()==1 and visual.restored_ids==[ally.id])
	var echo=visual.echoes.keys()[0]
	assert(is_equal_approx(echo.global_position.x,old_x) and echo.texture!=null)
	assert(visual.has_node(ally.id+"_Echo_Ring"))
	assert(visual.get_node(ally.id+"_Return").position.x==start.x)
	assert(app.ui.has_node("PhaseRecallNotice"))
	if skip:
		var tab=InputEventKey.new();tab.keycode=KEY_TAB;tab.pressed=true
		app._input(tab)
	var deadline=Time.get_ticks_msec()+3000
	while app.busy and Time.get_ticks_msec()<deadline:await process_frame
	assert(not app.busy and not app.world.has_node("PhaseRecallVisual"))
	assert(app.map_navigation.capture_view()==camera_view and game.can_act(game.at(start)))
	for suffix in ["",".bak",".tmp",".bak.tmp"]:
		if FileAccess.file_exists(app.save_path+suffix):DirAccess.remove_absolute(app.save_path+suffix)
	print("PASS: recalled orders commit before the map shows the old sprite and restored tile%s."%(" with Skip" if skip else ""))
