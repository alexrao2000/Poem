extends SceneTree
const Rules=preload("res://scripts/rules.gd")

func record(game) -> Dictionary:
	return JSON.parse_string(JSON.stringify(game.save_data("battle")))

func _initialize():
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
	quit()
