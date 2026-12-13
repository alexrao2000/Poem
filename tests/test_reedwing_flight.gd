extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Setups=preload("res://scripts/debug_experiments.gd")
const Tactics=preload("res://scripts/tactics.gd")
const ActionRange=preload("res://scripts/action_range.gd")
const FieldAssists=preload("res://scripts/field_assists.gd")

func _initialize():call_deferred("run")

func member(group: Array,id: String):
	return group.filter(func(unit):return unit.id==id)[0]

func check_airborne_pose(actor: Node3D,wings: Node3D):
	var rig=wings.rig
	assert(actor.ground_contact_position().y-actor.global_position.y>.42)
	rig.pose_name="advance"
	var opening=wings.spread
	for frame in 36:wings._process(1.0/60.0);rig._process(1.0/60.0)
	var approach=actor.ground_contact_position().y-actor.global_position.y
	assert(approach>.66 and wings.spread>opening+.2)
	for index in range(4):
		assert(absf(rig.bones["HorseKnee"+str(index)].rotation.x)>.63)
	rig.pose_name="strike"
	for frame in 36:wings._process(1.0/60.0);rig._process(1.0/60.0)
	var contact=actor.ground_contact_position().y-actor.global_position.y
	assert(contact>.15 and contact<approach-.25)
	rig.pose_name="down"
	for frame in 60:wings._process(1.0/60.0);rig._process(1.0/60.0)
	assert(absf(actor.ground_contact_position().y-actor.global_position.y)<.07 and wings.spread<.10)

func run():
	var game=Rules.new();assert(Setups.start(game,"salt_wings",72))
	var rider=member(game.units,"bram");var bow=member(game.units,"enemy_2");var water=Vector2i(6,6)
	var foot=member(game.units,"ivo")
	assert(rider.get("airborne",false) and game.effectiveness(bow,rider)==3 and game.effectiveness(bow,foot)==1)
	var paths=game.reachable(rider);assert(paths.has(water) and not game.reachable(foot).has(water))
	assert(game.travel_cost(rider,"f")==1 and game.travel_cost(rider,"h")==1 and game.travel_cost(rider,"#")==0)
	assert(game.movement_path(rider,water).size()==paths[water]+1)
	assert(Tactics.new().threatened_tiles(game,bow).has(water))
	assert(game.move_unit(rider,water) and not game.movement_path(foot,water).size())
	assert(ActionRange.tiles(game,rider,{water:0}).has(Vector2i(7,6)))
	var defense=game.defensive_terrain(rider,Vector2i(0,0))
	assert(defense.cover==0 and defense.avoid==0 and defense.heal==0)
	game.trials.flags.reedwings=false
	var resumed=Rules.new();assert(resumed.restore_save(JSON.parse_string(JSON.stringify(game.save_data("battle"))))=="battle")
	assert(member(resumed.units,"bram").airborne and not resumed.trials.flags.reedwings)
	var ground_rider=rider.duplicate();ground_rider.erase("airborne");assert(game.effectiveness(bow,ground_rider)==1)
	var hit=game.forecast(bow,rider);var normal=game.forecast(bow,ground_rider)
	assert(hit.effective and hit.damage-normal.damage==2*game.item_for(bow).might)
	var neighbor=Vector2i(5,6);foot.x=neighbor.x;foot.y=neighbor.y;game.trials.flags.field_maneuvers=true
	assert("swap" not in FieldAssists.choices(game,foot,rider))
	assert(game.Flood.damage(rider,{"damage":5})==0)
	game.start_battle();assert(not member(game.units,"bram").has("airborne"))
	var draft=Draft.new();draft.load_roads_between_template();assert(draft.playtest_problem().is_empty(),draft.playtest_problem())
	var charter=Rules.new(draft.compile().content)
	for index in [14,17]:
		charter.chapter=index;charter.trials.flags.reedwings=true;charter.start_battle()
		var sky=charter.units+charter.enemy_waves.map(func(wave):return wave.unit)
		assert(sky.any(func(unit):return unit.team=="enemy" and unit.get("airborne",false)))
	var entry=charter.info().enemies.filter(func(unit):return unit.get("wing_mount",false))
	if entry.is_empty():entry=charter.info().hard_enemies.filter(func(unit):return unit.get("wing_mount",false))
	assert(not entry.is_empty())
	var harbor=charter.build_enemy(entry[0],1);var enemy_water=Vector2i(-1,-1)
	for y in charter.board_size().y:
		for x in charter.board_size().x:
			if charter.terrain(Vector2i(x,y))=="~":enemy_water=Vector2i(x,y);break
		if enemy_water.x>=0:break
	assert(enemy_water.x>=0 and Tactics.new().distance_field(charter,harbor,[enemy_water]).size()>1)
	assert(Setups.start(game,"salt_wings",72))
	game.info().dispatch={"name":"Harbor packet","pickup":[8,6],"destination":[8,8]}
	game.trials.flags.courier=true
	rider=member(game.units,"bram");rider.x=6;rider.y=7;game.dispatch={"carrier":"bram"}
	assert(rider.airborne and game.terrain(game.pos(rider))=="~")
	game.Courier.drop_on_fall(game,rider)
	assert(game.dispatch.has("ground") and game.terrain(game.Courier.position(game)) not in ["~","#"])
	var app=load("res://main.tscn").instantiate();app.settings_path=""
	var scratch=OS.get_environment("POEM_FLIGHT_TEST_WORKSPACE")
	if scratch.is_empty():scratch=OS.get_temp_dir()
	app.save_path=scratch.path_join("poem-flight-%d.json"%Time.get_ticks_usec())
	root.add_child(app);await process_frame
	Setups.start(game,"salt_wings",72);rider=member(game.units,"bram")
	app.game=game;app.make_map();app.show_battle();var piece=app.unit_nodes.bram
	app.terrain_card.inspect(game,water,rider);assert("Move 1" in app.terrain_card.values.text and "Air route" in app.terrain_card.detail.text)
	assert(piece.flying and piece.pinions.visible and piece.pinions.texture!=null)
	piece.face_step(Vector2i.LEFT);piece._process(.19);assert(piece.pinions.flip_h and piece.pinions.frame in [3,4,5])
	app.stage.show()
	var actor=app.make_fighter(rider,Vector3.ZERO)
	var wings=actor.find_child("ReedwingPlumage",true,false);assert(wings!=null and wings.wings.size()==2)
	assert(wings.pinions.size()==2)
	for index in 2:
		var root_wing=wings.wings[index]
		var wrist=wings.pinions[index]
		assert(wrist.get_parent()==root_wing and wrist.material_override==root_wing.material_override)
		var tip_bounds=wrist.mesh.get_aabb()
		tip_bounds.position+=wrist.position
		assert(root_wing.mesh.get_aabb().merge(tip_bounds).size.x>1.3)
		assert(root_wing.mesh.get_faces().size()+wrist.mesh.get_faces().size()==23*6*8*3)
	var first=wings.wings[0].rotation;wings.rig.elapsed+=.3;wings._process(.3);assert(wings.wings[0].rotation!=first)
	var wrist=wings.pinions[0].rotation
	check_airborne_pose(actor,wings)
	assert(wings.pinions[0].rotation!=wrist and is_equal_approx(wings.pinions[0].rotation.z,-wings.pinions[1].rotation.z))
	actor.queue_free()
	var procedural=app.fighters.build(app.world,rider,Vector3.ZERO)
	procedural.apply_constraints()
	check_airborne_pose(procedural,procedural.flight)
	procedural.queue_free()
	var footsteps=[]
	app.travel_audio.step_played.connect(func(family):footsteps.append(family))
	app.map_step_feedback(rider,game.pos(rider),Vector2i.RIGHT,0)
	assert(footsteps.is_empty() and app.pieces.find_child("MapFootstep",true,false)==null)
	app.stage.hide()
	for style in ["current","revised"]:
		var review=app.make_preview_fighter(rider,Vector3.ZERO,style)
		assert(review.available and review.actor.find_child("ReedwingPlumage",true,false)!=null)
		review.actor.queue_free()
	var saddled=member(game.roster,"bram")
	app.show_model_view(saddled);await process_frame
	var swatch=app.ui.find_child("PreviewMapSprite",true,false)
	assert(app.preview_actor.find_child("ReedwingPlumage",true,false)!=null and swatch.pinion_frame>=0)
	assert(not saddled.has("airborne") and Rect2(Vector2.ZERO,swatch.size).encloses(swatch.fit_rect(swatch.pinion_bounds)))
	var beat=swatch.pinion_frame;swatch._process(.18);assert(swatch.pinion_frame!=beat)
	app.close_model_view();await process_frame
	var choice=app.ui.find_child("ReedwingSaddle",true,false);assert(choice.text.ends_with("Reedwing"))
	choice.pressed.emit();assert(not member(game.roster,"bram").has("wing_mount"))
	draft.data.settings.reedwings=true
	app.campaign_draft=draft;app.campaign_editor_chapter=14
	app.show_campaign_editor("title");var editor=app.campaign_editor
	var layout=draft.data.chapters[14].level;var patrols=layout.enemies+layout.hard_enemies
	editor.selected_enemy=patrols.find_custom(func(entry_data):return entry_data.get("wing_mount",false))
	editor.rebuild();var tabs=editor.find_child("CampaignEditorTabs",true,false)
	tabs.current_tab=tabs.get_tab_idx_from_control(editor.find_child("Encounters",true,false))
	var setting=editor.find_child("EditorReedwing",true,false);assert(setting!=null and setting.button_pressed)
	setting.button_pressed=false;assert(not patrols[editor.selected_enemy].has("wing_mount"))
	setting.button_pressed=true;assert(draft.playtest_problem().is_empty())
	editor.find_child("EditorEnemyModel",true,false).pressed.emit();await process_frame
	assert(app.preview_unit.name=="Granite courier" and app.preview_unit.airborne)
	assert(app.ui.find_child("PreviewMapSprite",true,false).pinion_frame>=0)
	app.close_model_view();await process_frame
	await preload("helpers/game_shutdown.gd").dispose(app);await process_frame
	print("PASS: flight movement, save and deployment, water threats, bow might, map wing poses, tucked approach and ground clearance during contact or defeat on both arena rigs")
	quit()
