extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Assists=preload("res://scripts/field_assists.gd")
const Setups=preload("res://scripts/debug_experiments.gd")

func member(group: Array,id: String) -> Dictionary:
	return group.filter(func(unit):return unit.id==id)[0]

func _initialize():call_deferred("run")

func run():
	var game=Rules.new()
	assert(Setups.start(game,"first_lesson",41))
	var oren=member(game.units,"oren");var lyra=member(game.units,"lyra");var foe=member(game.units,"enemy_1")
	assert("teach_lesson" in Assists.choices(game,oren,lyra))
	var base=game.combat_defense(lyra,false)
	game.supports.state.lyra_oren.rank=0;assert(not Assists.apply(game,oren,lyra,"teach_lesson"))
	game.supports.state.lyra_oren.rank=1;game.trials.flags.field_lessons=false
	assert(not Assists.apply(game,oren,lyra,"teach_lesson"))
	game.trials.flags.field_lessons=true
	assert(Assists.apply(game,oren,lyra,"teach_lesson") and oren.acted and not lyra.acted)
	assert(lyra.field_lesson=="brace" and game.combat_defense(lyra,false)==base+4)
	Assists.refresh(oren);assert(not Assists.apply(game,oren,lyra,"teach_lesson"))
	assert(game.move_unit(lyra,game.pos(lyra)) and game.combat_defense(lyra,false)==base+4)
	lyra.erase("move_origin");assert(game.combat_defense(lyra,false)==base);lyra.moved=false
	var saved=JSON.parse_string(JSON.stringify(game.save_data("battle")))
	var loaded=Rules.new();assert(loaded.restore_save(saved)=="battle")
	var student=member(loaded.units,"lyra");loaded.trials.flags.field_lessons=false
	loaded.begin_enemy_phase();assert(loaded.combat_defense(student,false)==base+4)
	loaded.next_player_turn()
	assert(not student.has("field_lesson") and member(loaded.units,"oren").lesson_spent)
	assert(not game.Lessons.valid({"team":"player","field_lesson":"missing"},true))
	assert(not game.Lessons.valid({"team":"enemy","field_lesson":"brace"},true))
	assert(not game.Lessons.valid(oren,false))
	lyra.erase("field_lesson")
	var resistance=game.combat_defense(lyra,true)
	lyra.field_lesson="ward";assert(game.combat_defense(lyra,true)==resistance+4)
	lyra.erase("field_lesson");foe.defense=0
	var damage=game.forecast(lyra,foe).damage
	lyra.field_lesson="opening";assert(game.forecast(lyra,foe).damage==damage+3)
	game.phase="enemy";assert(game.forecast(lyra,foe).damage==damage);game.phase="player"
	lyra.erase("field_lesson");lyra.speed=5;foe.speed=5
	var cover=Vector2i(-1,-1)
	for y in game.info().map.size():
		for x in game.info().map[y].length():
			if game.terrain_profile(Vector2i(x,y)).avoid>0:cover=Vector2i(x,y);break
		if cover.x>=0:break
	assert(cover.x>=0);foe.x=cover.x;foe.y=cover.y
	var accuracy=game.forecast(lyra,foe).hit
	lyra.field_lesson="sight";assert(game.forecast(lyra,foe).hit==mini(100,accuracy+15) and accuracy<100)
	lyra.erase("field_lesson");game.begin_enemy_phase()
	var enemy_hit=game.forecast(foe,lyra).hit
	lyra.field_lesson="footwork";assert(game.forecast(foe,lyra).hit==maxi(25,enemy_hit-12) and enemy_hit<100)
	assert(Setups.start(game,"first_lesson",41))
	var app=load("res://main.tscn").instantiate()
	app.save_path="/private/tmp/poem-field-lessons-%d.json"%Time.get_ticks_usec();app.settings_path=""
	root.add_child(app);await process_frame
	app.game=game;app.make_map();app.show_battle();app.selected=member(game.units,"oren");app.show_field_assists()
	var buttons=app.ui.find_children("*","Button",true,false).filter(func(button):return button.text.begins_with("Teach Set your feet"))
	assert(buttons.size()==1);buttons[0].pressed.emit()
	var resumed=Rules.new()
	assert(resumed.load_game(app.save_path)=="battle" and member(resumed.units,"lyra").field_lesson=="brace")
	await preload("helpers/game_shutdown.gd").dispose(app);await process_frame
	print("PASS: five class lessons, ranked partners, one teaching action per deployment, active lesson expiry, combat forecasts, suspend and assist menu")
	quit()
