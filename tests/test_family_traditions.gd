extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Setups=preload("res://scripts/debug_experiments.gd")

func _initialize():call_deferred("run")

func run():
	var app=load("res://main.tscn").instantiate()
	app.settings_path="";app.save_path="/private/tmp/poem-notebook-%d.json"%Time.get_ticks_usec()
	root.add_child(app);await process_frame
	var game=Rules.new(app.roads_between_campaign().content);app.game=game
	var rook=game.roster.filter(func(member):return member.id=="rook")[0]
	var elder=game.Families.elder(game,rook)
	assert(elder.id=="oren" and not game.Families.claim(game,rook,"pavise"))
	game.trials.flags.family_traditions=true
	assert(not game.Families.claim(game,rook,"pavise"))
	assert(Setups.start(game,"gate_notebook",123))
	rook=game.roster.filter(func(member):return member.id=="rook")[0];elder=game.Families.elder(game,rook)
	assert(game.Families.options(game,rook,elder)==["light_step","pavise","steady_hand"])
	assert(not game.Families.claim(game,rook,"sol"))
	app.show_dossier(rook);app.ui.find_child("FamilyNotebook",true,false).pressed.emit()
	assert(app.screen=="family_notebook")
	app.ui.find_child("Inherit_steady_hand",true,false).pressed.emit()
	assert(rook.inheritance.practice==6 and rook.weapon_exp==6)
	assert(not game.Families.claim(game,rook,"pavise"))
	elder.erase("assigned_skills")
	var resumed=Rules.new(game.content)
	assert(resumed.load_game(app.campaign_save_path())=="camp")
	game.start_battle()
	var fighter=game.living("player").filter(func(member):return member.id=="rook")[0]
	var foe=game.living("enemy")[0]
	var inherited=game.forecast(fighter,foe)
	game.trials.flags.family_traditions=false
	assert(inherited.hit==mini(100,game.forecast(fighter,foe).hit+8))
	game.trials.flags.family_traditions=true
	var battle=JSON.parse_string(JSON.stringify(game.save_data("battle")))
	assert(resumed.restore_save(battle)=="battle")
	var tampered=battle.duplicate(true)
	for unit in tampered.units:
		if unit.id=="rook":unit.inheritance.skill="pavise"
	assert(not game.valid_save(tampered))
	var old=game.save_data("camp")
	old.campaign_id="e7bb2c275353b4fdb7c0d505bc7d28cef4506a9a9914350f7f651fa2cab751cf"
	old.trials.flags.erase("family_traditions")
	for unit in old.roster+old.units:unit.erase("inheritance");unit.erase("family_elder");unit.erase("family_note")
	assert(resumed.restore_save(old)=="camp" and not resumed.trials.flags.family_traditions)
	resumed.chapter=25;resumed.trials.flags.family_traditions=true
	for heir in resumed.roster:
		if not heir.id.begins_with("recruit_"):continue
		var relative=resumed.Families.elder(resumed,heir)
		assert(not relative.is_empty())
		relative.fallen=true;relative.fallen_chapter=5;relative.weapon_exp=26
		var options=resumed.Families.options(resumed,heir,relative)
		assert(options.size()>=2 and resumed.Families.claim(resumed,heir,options.back()))
		assert(heir.inheritance.practice==8 and resumed.Skills.known(resumed,heir,options.back()))
	var draft=Draft.new();draft.load_roads_between_template()
	var copy=Draft.new();assert(copy.decode(draft.encode()).is_empty())
	assert(copy.compile().content.roster.filter(func(unit):return unit.id=="rook")[0].family_elder=="oren")
	for unit in draft.data.recruits:
		if unit.id=="oren":unit.family_elder="rook"
	assert(not copy.decode(draft.encode()).is_empty())
	await preload("helpers/game_shutdown.gd").dispose(app);await process_frame
	print("PASS: seven family notebooks, earned practice, skill selection, elder loss, forecasts, save compatibility and circular pedigrees")
	quit()
