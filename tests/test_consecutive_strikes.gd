extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Order=preload("res://scripts/battle_forecast.gd").OrderStrip
func _initialize():call_deferred("run")
func run():
 for charges in [1,2,3,4]:
  var game=Rules.new();game.trials.flags.consecutive=true;game.trials.flags.durability=true
  game.equip(game.roster[0],"dueling_sword");game.start_battle()
  var a=game.living("player")[0];var b=game.living("enemy")[0]
  a.x=3;a.y=4;b.x=4;b.y=4;a.speed=24;b.speed=3
  a.hp=250;a.max_hp=250;b.hp=250;b.max_hp=250
  a.weapon_uses={"dueling_sword":charges}
  var form=game.forecast(a,b);var counter=game.forecast(b,a)
  assert(form.opening_hits==mini(2,charges) and form.hit_count==charges and counter.opening_hits==1)
  var order=Order.new();order.configure(a,b,form,counter)
  var hits=game.combat(a,b)
  var sequence=hits.map(func(hit):return hit.actor)
  assert(sequence==Array(order.order) and sequence.count(a.id)==charges)
  assert(game.Wear.remaining(game,a,game.item_for(a))==0 and hits.filter(func(hit):return hit.has("broken")).size()==1)
  order.free()
 var game=Rules.new();game.trials.flags.consecutive=true;game.trials.flags.weapon_break=true
 game.equip(game.roster[0],"dueling_sword");game.start_battle()
 var a=game.living("player")[0];var b=game.living("enemy")[0]
 a.x=3;a.y=4;b.x=4;b.y=4;a.speed=15;b.speed=14;b.weapon="axe";b.item="iron_axe";b.hp=100;b.max_hp=100
 game.trials.flags.proficiency=true
 var attempts=game.combat(a,b);assert(attempts.size()==2 and attempts.all(func(hit):return hit.actor==a.id) and attempts.any(func(hit):return hit.get("weapon_break",false)) and a.weapon_exp==2)
 b.hp=1;a.acted=false;a.speed=50;game.rng.seed=17
 var lethal=game.combat(a,b);assert(lethal.size()==1 and a.weapon_exp==3)
 b.hp=100;game.phase="enemy";b.acted=false;b.weapon="sword";b.item="dueling_sword"
 assert(game.forecast(b,a).opening_hits==2 and game.forecast(a,b).opening_hits==1)
 game.trials.flags.consecutive=false
 assert(game.forecast(b,a).opening_hits==1)
 print("PASS: consecutive strikes, exact order visible before attack, counter timing, truncated durability, per-strike training, lethal interruption and weapon break")
 quit()
