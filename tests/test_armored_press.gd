extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Setups=preload("res://scripts/debug_experiments.gd")
const Actions=preload("res://scripts/action_range.gd")

func unit(game,id: String) -> Dictionary:
	return game.units.filter(func(u):return u.id==id)[0]

func _initialize():call_deferred("run")

func run():
	var draft=Draft.new();draft.load_roads_between_template()
	var copy=Draft.new();assert(copy.decode(draft.encode()).is_empty())
	assert(copy.playtest_problem().is_empty(),copy.playtest_problem())
	var edition=copy.compile()
	var game=Rules.new(edition.content)
	game.chapter=24;game.start_battle()
	assert(game.Press.remaining(game.units)==0)
	game.trials.flags.armored_press=true;game.start_battle()
	var core=unit(game,"enemy_0");var positions=game.Press.tiles(game.info())
	var mage=unit(game,"ivo");var leader=unit(game,"lyra")
	assert(game.Press.remaining(game.units)==3 and game.combat_defense(core,false)==int(core.defense)+12)
	for key in game.Press.PARTS:
		var part=game.at(positions[key])
		assert(part.id=="press_"+key and game.reachable(part,null,15).size()==1)
		assert(Actions.tiles(game,part,game.reachable(part)).is_empty() and not game.Surrender.eligible(part))
		assert(not game.can_attack(part,leader))
	core.hp=core.max_hp-2;mage.x=core.x-1;mage.y=core.y-1
	var wheel=unit(game,"press_wheel")
	leader.x=wheel.x-1;leader.y=wheel.y
	var before=game.save_data("battle").duplicate(true)
	var ordinary=game.forecast(leader,wheel).damage
	var original_weak=wheel.press_role;wheel.press_role="latch"
	assert(game.forecast(leader,wheel).damage==ordinary)
	wheel.press_role=original_weak
	game.trials.flags.armored_press=false
	game.rng.seed=94;wheel.hp=1
	var exchange=game.combat(leader,wheel)
	assert(not exchange.is_empty() and wheel.hp==0 and game.at(positions.wheel)==null)
	assert(game.Press.remaining(game.units)==2 and game.combat_defense(core,true)==int(core.resistance)+8)
	var saved=JSON.parse_string(JSON.stringify(game.save_data("battle")))
	var resumed=Rules.new(edition.content);assert(resumed.restore_save(saved)=="battle")
	assert(resumed.Press.remaining(resumed.units)==2 and not resumed.trials.flags.armored_press)
	var partial=saved.duplicate(true);partial.units.pop_back();assert(not resumed.valid_save(partial))
	var wrong=saved.duplicate(true);wrong.units[-1].x-=1;assert(not resumed.valid_save(wrong))
	var ghost=saved.duplicate(true);ghost.story_seen.append(game.Press.token(24));assert(not resumed.valid_save(ghost))
	for panel in resumed.units:
		if resumed.Press.part(panel):panel.hp=0
	resumed.commit_casualties()
	assert(resumed.Press.token(24) in resumed.story_seen)
	var foe=unit(resumed,"enemy_0");var ally=unit(resumed,"lyra");ally.x=foe.x-1;ally.y=foe.y
	assert(not resumed.can_attack(foe,ally))
	resumed.begin_enemy_phase();assert(resumed.can_attack(foe,ally))
	assert(Draft.Outcomes.lines(edition.story,25,"opening",resumed.story_seen).any(func(line):return "upside-down e" in line.text))
	assert(game.restore_save(before)=="battle")
	unit(game,"enemy_0").hp=0;game.commit_casualties()
	assert(game.Press.remaining(game.units)==0 and game.result().is_empty() and game.Press.token(24) not in game.story_seen)
	var examiner=unit(game,"enemy_5")
	assert(examiner.co_commander and examiner.hp>0)
	examiner.hp=0;game.commit_casualties()
	assert(game.result()=="victory")
	var overlap=copy.data.chapters[24].level.duplicate(true);overlap.deployment_positions[0]=[13,4]
	assert("press" in copy.battle_problem(overlap))
	var app=load("res://main.tscn").instantiate();app.settings_path="";root.add_child(app);await process_frame
	assert(Setups.start(app.game,"press_room",90));app.make_map();app.show_battle()
	assert(app.unit_nodes.press_wheel.has_node("PressCarriage") and not app.unit_nodes.press_wheel.sprite.visible)
	assert(app.unit_nodes.enemy_0.has_node("PressCarriage") and app.unit_nodes.enemy_0.sprite.visible)
	var axe=unit(app.game,"mara");var gear=unit(app.game,"press_wheel")
	var advantage=app.game.forecast(axe,gear).damage
	gear.press_role="bed";assert(advantage==app.game.forecast(axe,gear).damage+6);gear.press_role="wheel"
	await preload("helpers/game_shutdown.gd").dispose(app);await process_frame
	print("PASS: four occupied squares, armor and weapon weaknesses, combat breaks, broken tiles, suspend, captain retaliation and collapse, printer testimony, editor and map fixtures")
	quit()
