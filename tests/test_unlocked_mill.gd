extends SceneTree

const Draft=preload("res://scripts/campaign_draft.gd")
const Rules=preload("res://scripts/rules.gd")
const Mill=preload("res://scripts/unlocked_mill.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
const OLD_EDITION="63dd32f5661c3f75d8bcd2cef207ac265a1acc449de50038146e2fed0533768f"

func _initialize():call_deferred("run")

func run():
	var app=load("res://main.tscn").instantiate();app.settings_path=""
	app.save_path="/private/tmp/poem-unlocked-mill-%d.json"%Time.get_ticks_usec()
	root.add_child(app);await process_frame
	var draft=Draft.new();draft.load_roads_between_template()
	var index=draft.index_for("mill");assert(draft.playtest_problem(index).is_empty())
	var compiled=app.roads_between_campaign();var game=Rules.new(compiled.content)
	game.chapter=index;game.action_saves=true;game.start_battle()
	app.game=game;app.story=compiled.story
	var old=game.save_data("battle").duplicate(true);old.campaign_id=OLD_EDITION
	assert(game.restore_save(old)=="battle")
	assert(app.DialogueBackdrop.location_texture(game.info(),index,"opening").resource_path.ends_with("unlocked-mill.webp"))
	var plan=Mill.places(game)
	assert(plan.wheel==Vector2i(6,4) and plan.store==Vector2i(12,4) and plan.bell.id=="shift_bell",str(plan))
	assert(game.terrain(plan.wheel)=="~" and game.terrain(plan.store)=="#")
	app.make_map();app.show_battle()
	var wheel=app.world.get_node("MillWaterwheel")
	var cloth=app.world.get_node("MillShiftBell/DockReleaseCloth")
	assert(not app.world.has_node("CinderfordMill") and not cloth.visible)
	var phase=wheel.phase;wheel._process(.4);assert(wheel.phase>phase)
	verify_arenas(app,wheel,game,false)
	var visitor=game.living("player")[0]
	visitor.x=plan.bell.position[0];visitor.y=plan.bell.position[1]
	assert(game.wait_unit(visitor))
	var presented=[false];read_bell(app,presented)
	while app.screen!="dialogue":await process_frame
	app.finish_dialogue()
	while not presented[0]:await process_frame
	assert(cloth.visible and game.site_scene_token(plan.bell) in game.story_seen)
	assert(game.enemy_waves.all(func(wave):return wave.unit.name!=plan.bell.stop_reserve))
	verify_arenas(app,wheel,game,true)
	var resumed=Rules.new(compiled.content)
	assert(resumed.load_game(app.save_path)=="battle" and resumed.site_scene_token(plan.bell) in resumed.story_seen)
	game.start_battle();app.make_map();assert(not app.world.get_node("MillShiftBell/DockReleaseCloth").visible)
	await Shutdown.dispose(app)
	print("PASS: The Unlocked Mill uses its original bridge layout, turns the same wheel across both views, marks the dock crew’s saved release, and reopens the previous edition")
	quit()

func read_bell(app,presented: Array):
	presented[0]=await app.present_site_scenes()

func verify_arenas(app,wheel,game,rung: bool):
	var previous=app.scenery.batching_enabled;app.scenery.batching_enabled=false
	for target in [Vector2i(8,2),Vector2i(9,2)]:
		var stage=Node3D.new();root.add_child(stage)
		var context=app.scenery.combat_context(game,{"x":target.x,"y":target.y+1},{"x":target.x,"y":target.y})
		assert(context.field_setting==Mill.SETTING and context.mill.rung==rung)
		app.scenery.battle_landscape(stage,Vector3.ZERO,context)
		assert(stage.has_node("ArenaMillRace") if game.terrain(target)!="=" else stage.has_node("ArenaDeck"))
		var arena_wheel=stage.get_node("MillWaterwheel")
		app.scenery.transfer_environment_motion(app.world,stage,"village")
		assert(is_equal_approx(arena_wheel.phase,wheel.phase))
		assert(stage.get_node("MillShiftBell/DockReleaseCloth").visible==rung and arena_wheel.position.z<-4.0)
		arena_wheel.seek_phase(1.7);app.scenery.transfer_environment_motion(stage,app.world,"village");assert(is_equal_approx(wheel.phase,1.7))
		stage.free()
	app.scenery.batching_enabled=previous
