extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Setups=preload("res://scripts/debug_experiments.gd")
const B=preload("res://scripts/battalions.gd")

func member(group: Array,id: String) -> Dictionary:
	return group.filter(func(unit):return unit.id==id)[0]

func _initialize():call_deferred("run")

func run():
	var game=Rules.new()
	assert(not B.assign(game,game.roster[0],"cooks"))
	assert(Setups.start(game,"bridge_companies",10))
	var lyra=member(game.units,"lyra");var oren=member(game.units,"oren");var ivo=member(game.units,"ivo")
	assert(B.forecast(game,oren,"East").size()==3 and B.forecast(game,oren,"North").size()==1)
	assert(B.forecast(game,lyra).size()==3 and B.forecast(game,ivo).size()==2)
	var untouched=JSON.stringify(game.save_data("battle"))
	assert(not B.order(game,oren,"West") and untouched==JSON.stringify(game.save_data("battle")))
	assert(B.order(game,lyra) and game.movement_allowance(oren)==int(oren.move)+2)
	assert(B.order(game,ivo) and lyra.hp==lyra.max_hp and oren.hp==oren.max_hp)
	var front=member(game.units,"enemy_1");front.hp=1
	assert(B.order(game,oren,"East") and front.hp==1 and front.pinned)
	assert(not B.order(game,oren,"East") and game.reachable(front,null,12).size()==1)
	var saved=JSON.parse_string(JSON.stringify(game.save_data("battle")));var resumed=Rules.new()
	assert(resumed.restore_save(saved)=="battle")
	resumed.trials.flags.battalions=false
	resumed.begin_enemy_phase();assert(resumed.movement_allowance(member(resumed.units,"oren"))==int(oren.move))
	assert(resumed.reachable(member(resumed.units,"enemy_1")).size()==1)
	resumed.next_player_turn();resumed.trials.flags.battalions=true
	assert(not member(resumed.units,"enemy_1").has("pinned") and not B.ready(resumed,member(resumed.units,"oren")))
	resumed.start_battle();assert(B.ready(resumed,member(resumed.units,"oren")))
	for kind in ["duplicate","foreign_order","bad_pin","bad_guide"]:
		var bad=saved.duplicate(true)
		match kind:
			"duplicate":member(bad.roster,"sera").battalion="cooks"
			"foreign_order":member(bad.units,"lyra").battalion="cooks"
			"bad_pin":member(bad.units,"enemy_0").pinned=true
			"bad_guide":member(bad.units,"enemy_1").guided=true
		assert(not game.valid_save(bad))
	var camp=Rules.new();camp.trials.flags.battalions=true
	assert(B.assign(camp,camp.roster[0],"cooks") and B.assign(camp,camp.roster[1],"cooks"))
	assert(not camp.roster[0].has("battalion") and B.captain(camp.roster,"cooks").id=="oren")
	assert(camp.restore_save(camp.save_data("camp"))=="camp" and B.assign(camp,camp.roster[1],""))
	var app=load("res://main.tscn").instantiate()
	app.save_path="/private/tmp/poem-company-orders-%d.json"%Time.get_ticks_usec();app.settings_path=""
	root.add_child(app);await process_frame
	app.game=game;app.show_dossier(member(game.roster,"oren"))
	app.ui.find_child("ChooseBattalion",true,false).pressed.emit()
	assert(app.ui.find_child("Battalion_wardens",true,false).text=="Relieve Oren")
	assert(app.ui.find_child("Battalion_cooks",true,false).text=="Take command from Ivo")
	Setups.start(game,"bridge_companies",10);app.make_map();app.show_battle()
	app.selected=member(game.units,"oren");app.update_side()
	var raised=app.unit_nodes.oren.get_node("CompanyPennant").mesh
	app.ui.find_child("BattalionOrder",true,false).pressed.emit()
	assert(app.ui.find_child("GiveOrderEast",true,false)!=null and app.ui.find_child("GiveOrderWest",true,false)==null)
	app.ui.find_child("GiveOrderEast",true,false).pressed.emit()
	var deadline=Time.get_ticks_msec()+5000
	while app.busy and Time.get_ticks_msec()<deadline:await process_frame
	assert(not app.busy and app.screen=="battle" and app.unit_nodes.oren.get_node("CompanyPennant").mesh!=raised)
	var suspended=Rules.new();assert(suspended.load_game(app.save_path)=="battle" and member(suspended.units,"oren").gambit_spent)
	await preload("helpers/game_shutdown.gd").dispose(app);await process_frame
	print("PASS: three original companies, captain transfers, directional forecasts, guided movement, healing, pinning, spent orders, save boundaries and orders UI")
	quit()
