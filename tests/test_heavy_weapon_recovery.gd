extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Settings=preload("res://scripts/campaign_settings.gd")
const Draft=preload("res://scripts/campaign_draft.gd")

func _initialize():call_deferred("run")

func fighter(game,id: String) -> Dictionary:
 return game.units.filter(func(unit):return unit.id==id)[0]

func run():
 var game=Rules.new()
 assert(Debug.start(game,"heavy_weapon_recovery",Rules.DEFAULT_COMBAT_SEED))
 var lyra=fighter(game,"lyra")
 var guard=fighter(game,"enemy_1")
 var penalty=game.Conditions.RECOVERY_DEFENSE
 var original=game.save_data("battle").duplicate(true)
 original.trials.flags.erase("heavy_weapon_recovery")
 var legacy=Rules.new()
 assert(legacy.restore_save(original)=="battle" and not legacy.trials.flags.heavy_weapon_recovery)
 assert(not legacy.forecast(fighter(legacy,"lyra"),fighter(legacy,guard.id)).has("heavy_recovery"))
 var attack=game.forecast(lyra,guard)
 assert(attack.heavy_recovery==penalty and attack.counter)
 assert(not game.counter_forecast(lyra,guard,attack).has("heavy_recovery"))
 var defenses=[game.combat_defense(lyra,false),game.combat_defense(lyra,true)]
 var ordinary=legacy.combat(fighter(legacy,"lyra"),fighter(legacy,guard.id))
 var events=game.combat(lyra,guard)
 assert(events[-1].overextended_name==lyra.name)
 assert(events.map(func(event):return event.damage)==ordinary.map(func(event):return event.damage))
 assert(game.rng.state==legacy.rng.state)
 assert(game.combat_defense(lyra,false)==maxi(0,defenses[0]-penalty))
 assert(game.combat_defense(lyra,true)==maxi(0,defenses[1]-penalty))

 var restored=Rules.new()
 assert(restored.import_code(game.export_code("battle"))=="battle" and fighter(restored,lyra.id).overextended)
 var malformed=game.save_data("battle").duplicate(true)
 malformed.units.filter(func(unit):return unit.id==lyra.id)[0].overextended=1
 assert(not restored.valid_save(malformed))
 assert(restored.rewind.use(restored) and not fighter(restored,lyra.id).has("overextended"))

 game.begin_enemy_phase()
 assert(lyra.overextended)
 guard.item="pike";guard.weapon="lance";guard.reach=1
 var enemy_attack=game.forecast(guard,lyra)
 assert(enemy_attack.has("heavy_recovery") and not game.counter_forecast(guard,lyra,enemy_attack).has("heavy_recovery"))
 assert(enemy_attack.damage>legacy.forecast(guard,lyra).damage)
 guard.hp=guard.max_hp
 guard.pow=1
 lyra.hp=lyra.max_hp
 events=game.combat(guard,lyra)
 assert(events[-1].overextended_name==guard.name and guard.overextended)
 game.next_player_turn()
 assert(not lyra.has("overextended") and guard.overextended)
 game.begin_enemy_phase()
 assert(not guard.has("overextended"))

 assert(Debug.start(game,"heavy_weapon_recovery",Rules.DEFAULT_COMBAT_SEED))
 lyra=fighter(game,"lyra");guard=fighter(game,"enemy_1")
 game.trials.flags.single_roll_hits=true
 lyra.speed=0;lyra.pow=1;guard.speed=25
 var rolls=RandomNumberGenerator.new()
 for seed_value in range(100):
  rolls.seed=seed_value
  if rolls.randi_range(0,99)>=game.forecast(lyra,guard).hit:
   game.rng.seed=seed_value
   break
 events=game.combat(lyra,guard)
 assert(not events[0].hit and lyra.overextended)
 Settings.set_enabled(game,"heavy_weapon_recovery",false)
 assert(not lyra.has("overextended"))

 var draft=Draft.new();draft.load_roads_between_template()
 draft.data.settings.heavy_weapon_recovery=true
 var reopened=Draft.new()
 assert(reopened.decode(draft.encode()).is_empty() and reopened.compile().settings.heavy_weapon_recovery)
 print("PASS: heavy weapon warning, unchanged first counter, strain on a miss, both sides' phase recovery, reload, Recall, old saves and authoring")
 quit()
