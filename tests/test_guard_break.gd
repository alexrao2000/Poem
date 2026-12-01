extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Drills=preload("res://scripts/debug_experiments.gd")
const Forecast=preload("res://scripts/battle_forecast.gd")
func _initialize():call_deferred("run")
func member(game,id):
 return game.units.filter(func(unit):return unit.id==id)[0]
func run():
 var game=Rules.new();assert(Drills.start(game,"shield_pair",0))
 var hero=member(game,"lyra");var knight=member(game,"oren")
 var raider=game.units.filter(func(enemy):return enemy.team=="enemy" and enemy.weapon=="axe")[0]
 raider.x=hero.x+1;raider.y=hero.y+1
 assert(game.Pair.join(game,knight,hero))
 game.trials.flags.partner_guard=true;game.trials.flags.weapon_break=true
 assert(game.Pair.brace(game,hero) and game.Pair.ready_guard(game,hero)==knight)
 game.begin_enemy_phase()
 var held=game.save_data("battle").duplicate(true)
 var resumed=Rules.new();assert(resumed.restore_save(held)=="battle" and resumed.Pair.ready_guard(resumed,member(resumed,"lyra")).id=="oren")
 var miss=false;var shield=false
 for seed_value in 180:
  assert(resumed.restore_save(held)=="battle")
  var protected=member(resumed,"lyra");var foe=member(resumed,raider.id)
  foe.x=protected.x+1;foe.y=protected.y
  var old_hp=protected.hp
  resumed.rng.seed=seed_value
  var result=resumed.strike(foe,protected)
  assert(result.damage==0 and protected.hp==old_hp and not result.crit)
  if result.hit:
   assert(result.guard_name=="Oren" and resumed.Pair.ready_guard(resumed,protected)==null);shield=true
  else:
   assert(not result.has("guard_id") and resumed.Pair.ready_guard(resumed,protected)!=null);miss=true
  if shield and miss:break
 assert(shield and miss)
 game.next_player_turn()
 assert(game.Pair.ready_guard(game,hero)==null)
 raider.x=hero.x+1;raider.y=hero.y;raider.hp=raider.max_hp;hero.speed=4;raider.speed=12
 var branch=game.save_data("battle").duplicate(true)
 var landed=false;var countered=false
 for seed_value in 180:
  assert(resumed.restore_save(branch)=="battle")
  var leader=member(resumed,"lyra");var defender=member(resumed,raider.id)
  assert(resumed.can_attack(leader,defender))
  var f=resumed.forecast(leader,defender)
  assert(f.break_on_hit and f.counter and not f.first_guard)
  var order=Forecast.OrderStrip.new();order.configure(leader,defender,f,resumed.forecast(defender,leader))
  assert(order.order==[leader.id]);order.free()
  resumed.rng.seed=seed_value
  var events=resumed.combat(leader,defender)
  if events[0].hit:
   assert(events[0].get("weapon_break",false) and events.size()==1);landed=true
  else:
   assert(events.size()>1 and events[1].actor==defender.id);countered=true
  if landed and countered:break
 assert(landed and countered)
 print("PASS: partner guard saves and expires, misses preserve it, a hit consumes it, triangle break prevents retaliation and a missed opener still allows it")
 quit()
