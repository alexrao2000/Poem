extends SceneTree

const Draft=preload("res://scripts/campaign_draft.gd")
const Rules=preload("res://scripts/rules.gd")
const Mill=preload("res://scripts/unlocked_mill.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
const OLD_EDITION="63dd32f5661c3f75d8bcd2cef207ac265a1acc449de50038146e2fed0533768f"
const BEFORE_LATE_LEASES="ba534a81d6a716d540bad73aeebc30234038cae8cf592fbccf9c713a05e69e22"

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
	verify_wake(wheel,app.scenery.MAP_WATER_LEVEL,Vector3.BACK)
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
	verify_stretcher(app,game,draft)
	verify_site_priority(app,compiled,draft)
	await verify_late_lease(app,compiled,draft)
	verify_issued_weapon(app,compiled,draft)
	await Shutdown.dispose(app)
	print("PASS: The Unlocked Mill uses its original bridge layout, turns the same wheel across both views, marks the dock crew’s saved release, and reopens the previous edition")
	quit()

func read_bell(app,presented: Array):
	presented[0]=await app.present_site_scenes()

func verify_issued_weapon(app,edition: Dictionary,draft):
	var game=Rules.new(edition.content)
	assert(Debug.start(game,"mill_issued_longbow",Rules.DEFAULT_COMBAT_SEED))
	var marksman=game.at(Vector2i(9,1))
	var sable=game.at(Debug.FAR_GUARD_COMPANY.recruit_sable)
	assert(game.GearDrops.item_for(game,marksman).equipped_reward)
	assert(game.GearDrops.field_rewards(game).is_empty())
	game.trials.flags.baggage_theft=true
	assert(game.GearDrops.stealable(game,sable,marksman).is_empty())
	app.game=game;app.story=edition.story;app.make_map();app.show_battle()
	app.click_tile(game.pos(marksman))
	assert(app.side.get_node("EnemyPackedGear").text.contains("Watchtower bow · 5/"))
	app.click_tile(game.pos(sable));app.click_tile(game.pos(marksman))
	assert(app.side.get_node("ForecastPackedGear").text=="Recover weapon · Watchtower bow")
	var opening=game.export_code("battle")
	var exchange=game.combat(sable,marksman)
	assert(game.result()=="victory" and game.GearDrops.field_rewards(game)==[{"id":"longbow","uses":4}],
		str(exchange.map(func(strike):return [strike.actor,strike.damage]),game.result(),game.GearDrops.field_rewards(game)))
	var restored=Rules.new(edition.content)
	assert(restored.import_code(game.export_code("battle"))=="battle")
	assert(restored.GearDrops.field_rewards(restored)==[{"id":"longbow","uses":4}])
	var provost=restored.units.filter(func(unit):return unit.id=="enemy_0")[0]
	provost.hp=provost.max_hp
	assert(restored.rewind.use(restored) and restored.at(Vector2i(9,1)).weapon_uses.longbow==5)
	assert(restored.GearDrops.field_rewards(restored).is_empty())
	assert(restored.import_code(opening)=="battle")
	var spent=restored.at(Vector2i(9,1))
	spent.weapon_uses.longbow=0
	restored.Wear.draw_spare(restored,spent)
	assert(spent.item==restored.DEFAULT_ITEMS.bow)
	spent.hp=0
	assert(restored.GearDrops.field_rewards(restored)==[{"id":"longbow","uses":0}])
	app.show_battle_result("victory")
	assert(app.ui.find_child("RecoveredEnemyGear",true,false).text.contains("Watchtower bow · 4/"))
	assert(game.finish_chapter() and game.convoy.stored==[{"id":"longbow","uses":4}])
	var archer=game.roster.filter(func(unit):return unit.id=="sera")[0]
	assert(game.Supply.withdraw(game,archer,0,game.convoy.stored[0]))
	assert(archer.weapon_uses.longbow==4 and game.convoy.stored.is_empty())
	var level=draft.data.chapters[draft.index_for("mill")].level
	var entry=level.enemies.filter(func(enemy):return enemy.name=="Roof marksman")[0]
	assert(Draft.new().decode(draft.encode()).is_empty())
	entry.item=Rules.DEFAULT_ITEMS.bow
	assert(not Draft.new().decode(draft.encode()).is_empty())
	entry.item="longbow"
	print("PASS: issued Watchtower bow retains actual wear through a counter, victory, transfer, Phase Recall and convoy withdrawal")

func verify_site_priority(app,compiled: Dictionary,draft):
	var game=Rules.new(compiled.content)
	game.chapter=draft.index_for("mill")
	game.trials.flags.engineering=true
	game.start_battle()
	var bell=Vector2i(8,2)
	var lease=Vector2i(27,11)
	var winch=Vector2i(22,11)
	game.turn=4
	var visitor=game.living("player")[0]
	visitor.x=winch.x;visitor.y=winch.y
	app.game=game;app.story=compiled.story
	app.make_map();app.show_battle()
	var before=game.save_data("battle").duplicate(true)
	app.cursor_visible=false
	app.side.get_node("NextSite").pressed.emit()
	assert(app.cursor_tile==bell and game.save_data("battle")==before)
	assert(game.Winch.lower(game,visitor).id=="east_mill_winch")
	app.make_map();app.show_battle();app.cursor_visible=false
	var key=InputEventKey.new();key.pressed=true;key.keycode=KEY_J
	app._input(key)
	assert(app.cursor_tile==lease and app.terrain_card.dialogue.text.contains("Before the next enemy phase"))
	app._input(key)
	assert(app.cursor_tile==bell)
	game.begin_enemy_phase();game.next_player_turn()
	app.make_map();app.show_battle();app.cursor_visible=false
	app._input(key)
	assert(app.cursor_tile==bell)
	print("PASS: Next site preserves authored ties, finds the leases first when the deck calls the detail early, and returns to the shift bell after it marches")

func verify_late_lease(app,compiled: Dictionary,draft):
	var game=Rules.new(compiled.content)
	var mill=draft.index_for("mill")
	var steps=draft.index_for("steps")
	assert(Debug.start(game,"mill_east_lease",71213))
	var lease=game.info().site_scenes.filter(func(site):return site.id=="east_lease_roll")[0]
	var roll=game.Winch.point(lease.position)
	var on_time=game.site_scene_token(lease)
	var late=game.ReserveOrders.late_token(mill,lease.id)
	assert(game.site_scene_lines(lease)==lease.lines)
	assert(game.Winch.lower(game,game.at(Vector2i(22,11))).id=="east_mill_winch")
	game.begin_enemy_phase()
	assert(game.units.any(func(unit):return unit.name=="East tally detail"))
	game.next_player_turn()
	var old=game.save_data("battle",false).duplicate(true);old.campaign_id=BEFORE_LATE_LEASES
	assert(game.restore_save(old)=="battle" and game.site_scene_lines(lease)==lease.late_lines)
	game.rewind.begin_phase(game)
	var jory=game.living("player").filter(func(unit):return unit.id=="recruit_jory")[0]
	assert(game.move_unit(jory,roll) and game.wait_unit(jory))
	assert(lease in game.pending_site_scenes() and not game.site_scene_seen(lease))
	app.game=game;app.story=compiled.story
	app.make_map();app.show_battle()
	var board=app.world.get_node("EastLeaseBoard/SharedRentMark")
	assert(not board.visible)
	var presented=[false];read_bell(app,presented)
	while app.screen!="dialogue":await process_frame
	app.finish_dialogue()
	while not presented[0]:await process_frame
	assert(board.visible and late in game.story_seen and on_time not in game.story_seen)
	assert(game.complete_site_scene(lease).is_empty())
	var warband=game.living("enemy")
	assert(warband.any(func(unit):return unit.name=="East tally detail"))
	var transferred=game.export_code("battle")
	var invalid=game.save_data("battle",false).duplicate(true);invalid.story_seen.append(on_time)
	assert(not game.valid_save(invalid))
	assert(game.rewind.use(game) and lease in game.available_site_scenes() and late not in game.story_seen)
	assert(game.import_code(transferred)=="battle" and game.site_scene_seen(lease) and lease not in game.available_site_scenes())
	for enemy in game.living("enemy"):enemy.hp=0
	game.enemy_waves.clear()
	assert(game.finish_chapter() and game.chapter==steps)
	assert(Draft.Outcomes.lines(compiled.story,steps,"opening",game.story_seen).any(func(line):return "registry lane" in line.text))
	game.start_battle()
	var relief=game.enemy_waves.filter(func(wave):return wave.unit.name=="Watch relief")[0]
	var granite=game.enemy_waves.filter(func(wave):return wave.unit.name=="Granite reserve")[0]
	assert(relief.turn==3 and game.pos(relief.unit)==Vector2i(2,7))
	assert(granite.turn==5 and game.pos(granite.unit)==Vector2i(18,16))
	assert(game.ReserveOrders.diverted_approaches(game).has(Vector2i(18,16)))
	assert(game.import_code(game.export_code("battle"))=="battle")
	var decode_problem: String=draft.decode(draft.encode())
	assert(decode_problem.is_empty(),decode_problem)
	var validation_problem: String=draft.playtest_problem()
	assert(validation_problem.is_empty(),validation_problem)
	assert(Draft.Outcomes.branches(draft.data,steps,"opening").any(func(branch):return branch.event==game.ReserveOrders.LATE_EVENT+lease.id))
	print("PASS: late Mill lease dialogue keeps the deployed tally detail in play, marks the board, survives transfer, rewinds, and moves the Granite reserve at Charter Steps")

func verify_arenas(app,wheel,game,rung: bool):
	var previous=app.scenery.batching_enabled;app.scenery.batching_enabled=false
	for target in [Vector2i(8,2),Vector2i(9,2)]:
		var stage=Node3D.new();root.add_child(stage)
		var context=app.scenery.combat_context(game,{"x":target.x,"y":target.y+1},{"x":target.x,"y":target.y})
		assert(context.field_setting==Mill.SETTING and context.mill.rung==rung)
		app.scenery.battle_landscape(stage,Vector3.ZERO,context)
		assert(stage.has_node("ArenaMillRace") if game.terrain(target)!="=" else stage.has_node("ArenaDeck"))
		var far_bank=stage.get_node("MillFarBankView")
		assert(far_bank.material_override.get_shader_parameter("skyline")==Mill.FAR_BANK)
		assert(not stage.has_node("ArenaRidge0") and not app.world.has_node("MillFarBankView"))
		var arena_wheel=stage.get_node("MillWaterwheel")
		app.scenery.transfer_environment_motion(app.world,stage,"village")
		assert(is_equal_approx(arena_wheel.phase,wheel.phase))
		verify_wake(arena_wheel,-.14,Vector3.RIGHT)
		var wake=arena_wheel.get_node("PaddleWake")
		var span=wake.global_transform*wake.mesh.get_aabb()
		assert(span.position.z>Mill.RACE_FAR and span.end.z<Mill.RACE_NEAR)
		assert(stage.get_node("MillShiftBell/DockReleaseCloth").visible==rung and arena_wheel.position.z<-4.0)
		arena_wheel.seek_phase(1.7);app.scenery.transfer_environment_motion(stage,app.world,"village");assert(is_equal_approx(wheel.phase,1.7))
		assert(is_equal_approx(wheel.get_node("PaddleWake").material_override.get_shader_parameter("wheel_phase"),1.7))
		stage.free()
	var rainy=Node3D.new();root.add_child(rainy)
	var context=app.scenery.combat_context(game,{"x":8,"y":3},{"x":8,"y":2})
	context.scheduled_rain=true
	app.scenery.battle_landscape(rainy,Vector3.ZERO,context)
	assert(rainy.has_node("ArenaRidge0") and not rainy.has_node("MillFarBankView"))
	rainy.free()
	app.scenery.batching_enabled=previous

func verify_wake(wheel: Node3D,water_y: float,flow: Vector3):
	var wake=wheel.get_node("PaddleWake")
	assert(is_equal_approx(wake.global_position.y,water_y+.008))
	assert(wake.global_basis.z.normalized().is_equal_approx(flow))
	assert((wake.global_position-wheel.global_position).dot(flow)>0.0)
	assert(wake.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	assert(is_equal_approx(wake.material_override.get_shader_parameter("wheel_phase"),wheel.phase))

func verify_stretcher(app,game,draft):
	var crossing=Vector2i(23,6)
	assert(game.terrain(crossing)=="~" and not app.world.has_node("StretcherCrossing"))
	var promise=game.Outcomes.token(draft.index_for("witness"),"@ally_talk_stretcher_plank")
	game.story_seen.append(promise)
	assert(game.terrain(crossing)=="=" and Mill.stretcher_tile(game)==crossing)
	var before=game.save_data("battle").duplicate(true)
	var batching=app.scenery.batching_enabled;app.scenery.batching_enabled=false
	app.make_map();app.show_battle()
	var bridge=app.world.get_node("StretcherCrossing")
	assert(bridge.position==Vector3(crossing.x,Mill.Surface.BRIDGE_HEIGHT,crossing.y))
	assert(bridge.find_children("StretcherBoard*","MeshInstance3D",false,false).size()==3)
	for board in bridge.find_children("StretcherBoard*","MeshInstance3D",false,false):
		assert(is_equal_approx((board.transform*board.get_aabb()).end.y,0.0))
	assert(app.world.find_children("MillRaceCoping*","MeshInstance3D",false,false).size()>100)
	var water=app.world.find_children("MapWater*","MeshInstance3D",false,false)[0]
	assert(water.material_override.get_shader_parameter("flow_direction")==Vector2.DOWN)
	var cloth=bridge.get_node("StretcherMark")
	cloth.seek_phase(2.3)
	var positions=[{"x":22,"y":6},{"x":23,"y":6}]
	for facing in [positions,[positions[1],positions[0]]]:
		var context=app.scenery.combat_context(game,facing[0],facing[1])
		assert(context.mill.has("stretcher_x") and not context.mill.has("wheel_x"))
		var stage=Node3D.new();root.add_child(stage)
		app.scenery.battle_landscape(stage,Vector3.ZERO,context)
		var replica=stage.get_node("StretcherCrossing")
		assert(absf(replica.position.x)>=2.7 and not stage.has_node("MillWaterwheel"))
		assert(stage.has_node("ArenaGround") and not stage.has_node("ArenaDeck"))
		assert(stage.get_node("ArenaMillRace").material_override.get_shader_parameter("flow_direction")==Vector2.RIGHT)
		app.scenery.transfer_environment_motion(app.world,stage,"village")
		assert(is_equal_approx(replica.get_node("StretcherMark").phase,cloth.phase))
		stage.free()
	assert(before==game.save_data("battle"))
	game.story_seen.erase(promise)
	var near=app.scenery.combat_context(game,positions[0],positions[1])
	assert(not near.mill.has("stretcher_x"))
	app.scenery.batching_enabled=batching
	print("PASS: only the earned crossing has the marked boards, they preserve walking height and the save, and both combat facings keep the same rag phase and channel style")
