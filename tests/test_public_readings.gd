extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const OLD_LAYOUT="030d29961f9fe211940b381ec63ecf30abafe70b5476e0ea220e42cdba2e00e4"
const OLD_EDITION="f4bc19244405ff0c2a20832c9212210739d9a85e478dcdf54feffecf2633b235"
const ARMORY_EDITION="f6fe7ca6bc6ee55da153d7b1d75c981a2d281e900ac3aa1ee9cc3275122ba25c"
const PREVIOUS_EDITION="ef46fa843f87ca683804fd49b7936cdc2f870ddb13293140ed2d49ddbc7f6873"
const Debug=preload("res://scripts/debug_experiments.gd")

func _initialize():call_deferred("run")

func run():
	var draft=Draft.new();draft.load_roads_between_template()
	assert(draft.playtest_problem().is_empty(),draft.playtest_problem())
	var compiled=draft.compile()
	var app=load("res://main.tscn").instantiate();app.settings_path=""
	app.save_path="/private/tmp/poem-reading-orders-%d.json"%Time.get_ticks_usec()
	root.add_child(app);await process_frame
	var game=Rules.new(app.roads_between_campaign().content)
	game.chapter=21;game.start_battle();app.game=game
	var sites=game.Readings.stations(game.info())
	assert(game.Readings.EVENT in Draft.Outcomes.events(game.info()))
	assert(sites.size()==3 and "each lectern" in app.objective_text() and "0/3" in app.battle_objective_text())
	var saved=game.save_data("battle").duplicate(true);saved.layout_signature=OLD_LAYOUT;saved.campaign_id=OLD_EDITION
	assert(game.restore_save(saved)=="battle","Previous edition and former abbey terrain must migrate together")
	saved=game.save_data("battle").duplicate(true);saved.campaign_id=ARMORY_EDITION
	assert(game.restore_save(saved)=="battle")
	var helpers=game.living("player")
	for i in sites.size():
		var site=sites[i];var ally=helpers[i]
		ally.x=site.position[0];ally.y=site.position[1]
		assert(game.site_visitor(site)==null and game.wait_unit(ally) and game.site_visitor(site)==ally)
		game.complete_site_scene(site)
		assert(not game.unread_site_scene(site) and game.Readings.heard(game,sites)==i+1)
		assert(game.result().is_empty())
		if i==0:
			assert("1/3" in app.battle_objective_text())
			assert(game.restore_save(JSON.parse_string(JSON.stringify(game.save_data("battle"))))=="battle")
			helpers=game.living("player")
	assert("Hold the defense tile" in app.battle_objective_text())
	game.begin_enemy_phase();game.next_player_turn();assert(game.result().is_empty(),"All three readings still need a standing guard")
	var guard=game.living("player")[3];var desk=game.objective_position()
	guard.x=desk.x;guard.y=desk.y
	assert(game.result().is_empty());game.begin_enemy_phase()
	var pending=game.save_data("battle").duplicate(true)
	assert(game.restore_save(pending)=="battle" and game.result().is_empty())
	game.next_player_turn();assert(game.result()=="victory" and game.turn<game.info().turn_limit)
	var lines=Draft.Outcomes.lines(compiled.story,22,"opening",game.story_seen)
	assert(lines.any(func(line):return "ladle drawn" in line.text))
	assert(not Draft.Outcomes.lines(compiled.story,21,"closing",game.story_seen).any(func(line):return "flour sack" in line.text))
	game.start_battle()
	assert(Draft.Outcomes.lines(compiled.story,21,"closing",game.story_seen).any(func(line):return "flour sack" in line.text))
	assert(game.Readings.heard(game,sites)==0 and game.result().is_empty())
	assert(not Draft.Outcomes.lines(compiled.story,22,"opening",game.story_seen).any(func(line):return "ladle drawn" in line.text))
	var foe=game.living("enemy")[0];foe.x=desk.x;foe.y=desk.y
	assert(game.result()=="defeat")
	var level=game.info().duplicate(true)
	level.site_scenes[1].position=level.site_scenes[0].position.duplicate()
	assert("own reachable tile" in draft.battle_problem(level))
	level=game.info().duplicate(true);level.objective="survive";assert("defense chapter" in draft.battle_problem(level))
	app.make_map();app.show_battle()
	assert(app.find_children("ReadingDesk_*","Node3D",true,false).size()==3)
	for landmark in ["PortersScales","FerryCallBell","KitchenHearth"]:assert(app.find_child(landmark,true,false)!=null)
	assert(app.world.has_node("ScribeCourtTable"))
	verify_close_ups(app,game,sites)
	await verify_hold_choice(app,compiled)
	app.show_campaign_editor("title");var editor=app.campaign_editor
	editor.draft=draft;editor.selected=21;editor.rebuild()
	var toggle=editor.find_child("EditorReading",true,false)
	assert(toggle!=null and toggle.button_pressed)
	toggle.button_pressed=false;assert(not draft.data.chapters[21].level.site_scenes[0].has("reading"))
	await preload("helpers/game_shutdown.gd").dispose(app);await process_frame
	print("PASS: three reading stations, action entry, defended and undefended endings, later dialogue, battle retry, old saves, terrain changes, lectern models and editor control")
	quit()

func verify_hold_choice(app,compiled: Dictionary):
	var edition=app.roads_between_campaign()
	var game=Rules.new(edition.content)
	assert(Debug.start(game,"scribe_escort_hold",73))
	var chapter=game.chapter
	var legacy=game.save_data("battle").duplicate(true);legacy.campaign_id=PREVIOUS_EDITION
	assert(game.restore_save(legacy)=="battle")
	var sites=game.Readings.stations(game.info())
	var escort=game.Civilians.active(game)[0]
	var last=sites.filter(func(site):return site.id=="south_stile")[0]
	var reader=game.at(game.Winch.point(last.position))
	assert(reader.id=="recruit_tem" and game.wait_unit(reader))
	assert(game.site_visitor(last)==reader)
	game.complete_site_scene(last)
	assert(game.Readings.heard(game,sites)==3 and not game.Readings.choice_available(game))
	game.begin_enemy_phase();game.next_player_turn()
	assert(game.result()=="victory" and game.Readings.choice_available(game))
	assert(game.Civilians.position(game,escort)==Vector2i(19,10))
	var pending=game.save_data("battle").duplicate(true)
	app.game=game;app.story=edition.story
	app.make_map();app.show_battle();app.check_result()
	assert(app.screen=="reading_orders")
	app.ui.find_child("FinishWithRecord",true,false).pressed.emit()
	await process_frame
	assert(app.screen=="result")
	var march=Rules.new(edition.content)
	assert(march.load_game(app.save_path)=="battle" and not march.Readings.choice_available(march) and march.result()=="victory")
	assert(Draft.Outcomes.lines(compiled.story,chapter,"closing",march.story_seen).any(func(line):return "her line open" in line.text))
	assert(march.finish_chapter() and march.chapter==chapter+1)
	var crossing=Vector2i(24,19)
	assert(march.terrain(crossing)=="~")
	assert(game.restore_save(pending.duplicate(true))=="battle")
	app.resume_saved_battle()
	assert(app.screen=="reading_orders" and app.ui.find_child("HoldForEscort",true,false).has_focus())
	app.ui.find_child("HoldForEscort",true,false).pressed.emit()
	await process_frame
	assert(app.screen=="battle" and "Cover the escort" in app.battle_objective_text())
	var resume=Rules.new(edition.content)
	assert(resume.load_game(app.save_path)=="battle" and resume.Readings.holding(resume) and resume.result().is_empty())
	var decision=resume.save_data("battle").duplicate(true)
	var invalid=decision.duplicate(true);invalid.story_seen.append(game.Readings.order_token(chapter,false))
	assert(not resume.valid_save(invalid))
	var breach=Rules.new(edition.content)
	assert(breach.restore_save(decision.duplicate(true))=="battle")
	var room=breach.objective_position()
	breach.at(room).y+=1
	var enemy=breach.living("enemy")[0];enemy.x=room.x;enemy.y=room.y
	assert(breach.result()=="defeat")
	var missed=Rules.new(edition.content)
	assert(missed.restore_save(decision.duplicate(true))=="battle")
	missed.turn=int(missed.info().turn_limit)
	missed.civilian_tiles[escort.id]=escort.position.duplicate()
	missed.begin_enemy_phase();missed.next_player_turn()
	var earlier=game.Readings.covered_token(chapter,escort.id)
	assert(missed.result()=="victory" and earlier not in missed.story_seen)
	var detained=Rules.new(edition.content)
	assert(detained.restore_save(decision.duplicate(true))=="battle")
	var bram=detained.living("player").filter(func(unit):return unit.id=="bram")[0]
	bram.x=18;bram.y=12
	detained.begin_enemy_phase()
	assert(detained.next_player_turn()[0].status=="taken" and detained.result()=="victory" and earlier not in detained.story_seen)
	resume.begin_enemy_phase()
	assert(resume.next_player_turn()[0].status=="safe" and resume.result()=="victory")
	assert(earlier in resume.story_seen and resume.finish_chapter())
	assert(resume.chapter==chapter+1 and resume.terrain(crossing)=="=")
	var events=Draft.Outcomes.lines(compiled.story,resume.chapter,"opening",resume.story_seen)
	assert(events.any(func(line):return "scored the end post" in line.text))
	var batching=app.scenery.batching_enabled
	app.scenery.batching_enabled=false
	resume.start_battle();app.game=resume;app.make_map();app.show_battle()
	assert(resume.terrain(crossing)=="=" and app.find_child("NessaTallyPost",true,false)!=null)
	app.scenery.batching_enabled=batching
	print("PASS: both public record orders survive reload, a continued defense can still be lost or time out, and shelter during the hold opens Nessa’s crossing")

func verify_close_ups(app,game,sites):
	assert(app.DialogueBackdrop.location_texture(game.info(),21,"opening").resource_path.ends_with("scribes-close.webp"))
	var west=sites[0];var tile=Vector2i(west.position[0],west.position[1])
	var copy=app.world.get_node("ReadingDesk_west_scale/FiledCopy")
	assert(not copy.visible)
	app.terrain_card.inspect(game,tile,null);assert(app.terrain_card.dialogue.text.contains("Read on action"))
	game.story_seen.append(game.site_scene_token(west))
	app.scenery.ReadingDesks.refresh(app.world,game,west)
	app.terrain_card.inspect(game,tile,null)
	assert(copy.visible and app.terrain_card.dialogue.visible and app.terrain_card.dialogue.text.contains("Copy filed"))
	var batching=app.scenery.batching_enabled
	app.scenery.batching_enabled=false
	for site in sites:
		var point=Vector2i(site.position[0],site.position[1])
		var context=app.scenery.combat_context(game,{"x":point.x+1,"y":point.y},{"x":point.x,"y":point.y})
		assert(context.reading_desk.site.id==site.id)
		var lane=Node3D.new()
		app.scenery.battle_landscape(lane,Vector3.ZERO,context)
		var cloister=lane.get_node("ScribeCloister")
		assert(cloister.position.z<-9)
		var passage=cloister.get_node("GardenPassage")
		var window=cloister.get_node("GardenWindow")
		assert(passage.get_node("GardenSill").position.y<.25 and window.get_node("GardenSill").position.y>1.0)
		assert(window.has_node("BlueGardenDrape") and window.position.x<passage.position.x)
		for opening in [window,passage]:
			var spandrel=opening.get_node("GardenSpandrel")
			var triangles=spandrel.mesh.get_faces()
			var inside=Vector3(0,3.18,1)
			var above=Vector3(0,4.05,1)
			var solid=false
			for vertex in range(0,triangles.size(),3):
				var points=[triangles[vertex],triangles[vertex+1],triangles[vertex+2]]
				assert(Geometry3D.ray_intersects_triangle(inside,Vector3.FORWARD,points[0],points[1],points[2])==null)
				solid=solid or Geometry3D.ray_intersects_triangle(above,Vector3.FORWARD,points[0],points[1],points[2])!=null
			assert(solid,"The masonry leaves an opening below the crown and closes above it")
		var desk=lane.get_node("ReadingDesk_"+site.id)
		assert(absf(desk.position.x)>4 and desk.position.z<-4)
		assert(desk.get_node("FiledCopy").visible==(site.id==west.id))
		lane.free()
	app.scenery.batching_enabled=batching
