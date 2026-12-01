extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")

func _initialize():call_deferred("run")

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 var content=draft.compile().content
 var game=Rules.new(content)
 game.chapter=20;game.trials.flags.canto=true;game.trials.flags.class_terrain=true
 game.deployed=["lyra","recruit_jory","recruit_tem"];game.start_battle()
 var jory=game.living("player").filter(func(unit):return unit.id=="recruit_jory")[0]
 var tem=game.living("player").filter(func(unit):return unit.id=="recruit_tem")[0]
 var enemy=game.living("enemy")[0]
 # The West Beacon road runs along rank five, with rough ground one row south.
 jory.x=3;jory.y=4;tem.x=2;tem.y=4;enemy.x=6;enemy.y=4
 var start=game.pos(jory);var attack_tile=Vector2i(5,4);var cost=game.reachable(jory)[attack_tile]
 assert(cost==2 and game.move_unit(jory,attack_tile) and jory.ride_cost==cost)
 assert(game.undo_move(jory) and game.pos(jory)==start and not jory.has("ride_cost"))
 assert(game.move_unit(jory,attack_tile))
 enemy.pow=1;enemy.defense=1;enemy.item="iron_lance";enemy.hp=enemy.max_hp
 assert(not game.combat(jory,enemy).is_empty() and game.Canto.eligible(game,jory))
 assert(jory.canto_steps==game.movement_allowance(jory)-cost and jory.acted)
 var options=game.Canto.destinations(game,jory)
 assert(not options.has(game.pos(tem)) and not options.has(game.pos(enemy)) and not options.has(Vector2i(-1,4)))
 assert(not game.Canto.finish(game,jory,game.pos(tem)))
 var saved=game.save_data("battle").duplicate(true)
 var restored=Rules.new(content);assert(restored.restore_save(saved)=="battle")
 var rider=restored.living("player").filter(func(u):return u.id==jory.id)[0]
 assert(restored.Canto.destinations(restored,rider)==options)
 var exit_tile=Vector2i(4,4);assert(restored.Canto.finish(restored,rider,exit_tile) and restored.pos(rider)==exit_tile)
 assert(rider.acted and not restored.can_act(rider) and not restored.Canto.finish(restored,rider,start))
 assert(not restored.undo_move(rider))
 game.begin_enemy_phase();assert(not jory.has("canto_steps"))
 game.next_player_turn();assert(not jory.has("ride_cost") and game.can_act(jory))
 game.trials.flags.canto=false;jory.acted=true;game.Canto.budget_after_attack(game,jory);assert(not jory.has("canto_steps"))
 game.trials.flags.canto=true;jory.moved=true;jory.erase("ride_cost")
 game.Canto.budget_after_attack(game,jory);assert(not jory.has("canto_steps"))
 jory.moved=false;game.Canto.budget_after_attack(game,jory)
 assert(game.Canto.eligible(game,jory) and game.Canto.finish(game,jory,game.pos(jory)))
 tem.acted=true;game.Canto.budget_after_attack(game,tem);assert(not tem.has("canto_steps"))
 var practice=Rules.new()
 assert(preload("res://scripts/debug_experiments.gd").start(practice,"pier_canto",17))
 var bram=practice.living("player").filter(func(u):return u.id=="bram")[0]
 var raider=practice.living("enemy").filter(func(u):return u.id=="enemy_1")[0]
 assert(practice.move_unit(bram,Vector2i(4,5)) and practice.can_attack(bram,raider))
 assert(not practice.combat(bram,raider).is_empty() and practice.Canto.destinations(practice,bram).has(Vector2i(4,3)))
 print("PASS: Jory retains actual movement spent after attacking, can hold or retreat once, respects terrain and blockers, resumes across saves and never gains a second combat action")
 quit()
