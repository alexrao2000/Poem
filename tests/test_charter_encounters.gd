extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
const Encounters=preload("res://scripts/debug_encounters.gd")

func _initialize():call_deferred("run")

func choose(picker,value):
	for index in picker.item_count:
		if picker.get_item_metadata(index)==value:
			picker.select(index);picker.item_selected.emit(index);return
	assert(false,"Missing option "+str(value))

func run():
	var app=load("res://main.tscn").instantiate();app.settings_path=""
	root.add_child(app);await process_frame
	var compiled=app.roads_between_campaign()
	app.save_path="/private/tmp/poem-charter-encounter-%d.json"%Time.get_ticks_usec()
	app.enter_campaign_preview(Rules.new(compiled.content),compiled.story,app.roads_between_save_path(),"title")
	app.show_camp();assert(app.persist_campaign("camp"))
	var saved=FileAccess.get_file_as_string(app.campaign_save_path())
	var before=app.game.save_data("camp").duplicate(true)
	app.show_options("camp");app.ui.find_child("DebugMode",true,false).button_pressed=true
	app.show_debug_tools("camp");app.ui.find_child("OpenCombatEncounters",true,false).pressed.emit()
	var ids=app.CharterArt.cast.keys()
	for id in ids:
		var unit=app.game.recruit_templates[id]
		for training in [""]+app.game.promotion_options(unit).map(func(path):return path.id):
			choose(app.ui.find_child("EncounterRecruit",true,false),id)
			choose(app.ui.find_child("EncounterTraining",true,false),training)
			var start=app.ui.find_child("StageRecruitEncounter",true,false)
			assert(not start.disabled);start.pressed.emit()
			assert(app.screen=="battle" and app.selected.id==id and app.selected.get("promotion","")==training)
			var patient=app.game.at(app.cursor_tile)
			assert(app.game.distance(app.selected,patient)==app.game.item_for(app.selected).max_range)
			assert(app.game.can_heal(app.selected,patient) if app.selected.weapon=="staff" else app.game.can_attack(app.selected,patient))
			assert(app.game.content.title==compiled.content.title and app.game.valid_save(app.game.save_data("battle")))
			app.show_battle_menu()
			var link=app.ui.find_children("*","Button",true,false).filter(func(button):return button.text=="Combat encounters")[0]
			link.pressed.emit();assert(app.screen=="debug_encounters")
	app.show_options("battle");app.ui.find_child("DebugMode",true,false).button_pressed=false
	assert(app.game.save_data("camp")==before and FileAccess.get_file_as_string(app.campaign_save_path())==saved)
	var short_campaign=compiled.content.duplicate(true)
	short_campaign.chapters=short_campaign.chapters.slice(0,1);short_campaign.section_starts=[0]
	var combat=short_campaign.chapters[0]
	combat.enemies=combat.enemies.slice(0,1)
	var short_game=Rules.new(short_campaign)
	assert(Encounters.start_recruit(short_game,"oren","",309).size()>0 and short_game.chapter==0)
	short_game.content.chapters[0].deployment=1
	var before_failure=short_game.save_data("battle").duplicate(true)
	assert(Encounters.start_recruit(short_game,"ivo","",309).is_empty() and short_game.save_data("battle")==before_failure)
	await Shutdown.dispose(app)
	print("PASS: all 18 Charter recruit and promotion encounters, both menu entries, real equipped range, one-chapter campaigns and original save restoration")
	quit()
