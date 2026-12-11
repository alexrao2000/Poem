extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Setup=preload("res://scripts/debug_experiments.gd")
const Forecast=preload("res://scripts/battle_forecast.gd")
const Tactics=preload("res://scripts/tactics.gd")

func _initialize():call_deferred("run")

func line() -> Array:
 var game=Rules.new()
 assert(Setup.start(game,"stand_fast",17))
 var enemy=game.living("enemy").filter(func(unit):return unit.id=="enemy_3")[0]
 var rook=game.living("player").filter(func(unit):return unit.id=="rook")[0]
 return [game,enemy,rook]

func run():
 var field=line();var game=field[0];var enemy=field[1];var rook=field[2]
 assert(game.valid_save(game.save_data("battle")))
 assert(not game.Skills.eligible(rook,"field_dressing") and game.Skills.eligible(rook,"stand_fast"))
 assert(not game.Skills.eligible(enemy,"stand_fast"))
 assert(not game.forecast(rook,enemy).has("stand_fast"),"A Knight cannot use the skill on their own attack")
 game.begin_enemy_phase()
 assert(Tactics.new().plan(game,enemy).target==rook.id,"The staged enemy chooses to fight Rook")
 rook.hp=int(rook.max_hp)/2+1
 enemy.pow=rook.defense+1
 var attack=game.forecast(enemy,rook)
 var defense=game.forecast(rook,enemy)
 assert(attack.counter and attack.double and defense.get("stand_fast",false) and defense.hit_count==2,"Enemy %s, Knight %s, skills %s, speeds %s/%s"%[attack,defense,rook.get("assigned_skills",[]),game.attack_speed(enemy),game.attack_speed(rook)])
 var overlay=Control.new();root.add_child(overlay);overlay.size=Vector2(1050,700)
 var panel=Forecast.new();panel.configure(overlay,game,enemy,rook,[null,null])
 var sequence=[enemy.id,rook.id,enemy.id,rook.id]
 assert(Array(panel.strike_order.order)==sequence and panel.records[1].note.text=="Stand fast")
 overlay.free()
 var exchange=game.combat(enemy,rook)
 assert(exchange.map(func(hit):return hit.actor)==sequence)
 assert(exchange.map(func(hit):return hit.get("stand_fast",false))==[false,false,false,true],"Only the executed Stand fast counter gets the brace")
 assert(rook.hp*2<=rook.max_hp,"Eligibility is decided at the start of the exchange")

 for restricted in ["moving","wounded","off","out_of_range","low_uses","break","fast_knight"]:
  field=line();game=field[0];enemy=field[1];rook=field[2];game.begin_enemy_phase()
  match restricted:
   "moving":rook.moved=true
   "wounded":rook.hp=int(rook.max_hp)/2
   "off":game.trials.flags.skill_assignment=false
   "out_of_range":
    enemy.weapon="bow";enemy.item="scout_bow";enemy.x+=1
   "low_uses":
    assert(game.ready_equipment(rook,"light_lance"))
    rook.weapon_uses={rook.item:1}
   "break":
    game.trials.flags.weapon_break=true
    enemy.weapon="axe";enemy.item="iron_axe";enemy.speed=60
   "fast_knight":rook.speed=60
  var result=game.forecast(rook,enemy)
  assert(result.get("stand_fast",false)==(restricted=="break"),restricted)
  var hits=game.combat(enemy,rook)
  var count=hits.filter(func(hit):return hit.actor==rook.id).size()
  var expected=0 if restricted in ["out_of_range","break"] else 2 if restricted=="fast_knight" else 1
  assert(count==expected,restricted)
  assert(not hits.any(func(hit):return hit.has("stand_fast")),restricted)

 field=line();game=field[0];enemy=field[1];rook=field[2];game.begin_enemy_phase()
 rook.hp=2;rook.max_hp=3;enemy.speed=60;enemy.pow=100
 assert(game.forecast(rook,enemy).stand_fast)
 exchange=game.combat(enemy,rook)
 assert(exchange.size()==1 and rook.hp==0 and not exchange[0].has("stand_fast"),"The fall ends the planned counter sequence")
 print("PASS: Stand fast is assignable to Knights, previews the defensive follow-up, and respects phase, health, movement, range, break, durability and casualties")
 quit()
