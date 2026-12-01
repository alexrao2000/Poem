extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Order=preload("res://scripts/battle_forecast.gd").OrderStrip
func _initialize():call_deferred("run")
func run():
 var game=Rules.new();game.trials.flags.support_strikes=true;game.trials.flags.proficiency=true
 game.trials.flags.combat_arts=true;game.start_battle();game.rng.seed=991
 var lead=game.living("player")[0];var helper=game.living("player").filter(func(u):return u.job=="Ranger")[0];var foe=game.living("enemy")[0]
 lead.x=3;lead.y=4;helper.x=2;helper.y=4;foe.x=4;foe.y=4
 var knight=game.living("player").filter(func(u):return u.job=="Knight")[0]
 knight.x=0;knight.y=0;lead.speed=10;helper.acted=true;foe.speed=9;foe.hp=80;foe.max_hp=80
 var start_rng=game.rng.state
 var f=game.forecast(lead,foe);assert(f.support.id==helper.id and f.support.range==2 and f.support.damage==maxi(1,int(game.forecast(helper,foe,false,false).damage)/2))
 assert(game.rng.state==start_rng and not game.forecast(lead,foe,true).has("support"))
 var form=Order.new();form.configure(lead,foe,f,game.forecast(foe,lead));var hits=game.combat(lead,foe)
 assert(hits.map(func(event):return event.actor)==Array(form.order));form.free()
 assert(hits[1].support_strike and not hits[1].crit and hits[1].damage<=f.support.damage and helper.assisted_strike and helper.weapon_exp==1)
 var saved=game.save_data("battle").duplicate(true);assert(game.restore_save(saved)=="battle")
 lead=game.units.filter(func(u):return u.id==lead.id)[0];helper=game.units.filter(func(u):return u.id==helper.id)[0];foe=game.units.filter(func(u):return u.id==foe.id)[0]
 lead.acted=false;assert(not game.forecast(lead,foe).has("support"))
 game.begin_enemy_phase();game.next_player_turn();assert(not helper.has("assisted_strike") and game.forecast(lead,foe).has("support"))
 helper.x=0;helper.y=0;knight=game.units.filter(func(u):return u.job=="Knight")[0]
 knight.x=3;knight.y=3;assert(game.forecast(lead,foe).support.id==knight.id and game.forecast(lead,foe).support.range==1)
 game.trials.flags.pair_up=true;assert(game.Pair.join(game,knight,lead));assert(not game.forecast(lead,foe).has("support"))
 game=Rules.new();game.trials.flags.support_strikes=true;game.start_battle();game.begin_enemy_phase()
 lead=game.living("enemy")[0];helper=game.living("enemy")[1];foe=game.living("player")[0]
 for unit in game.living("enemy"):unit.x=9;unit.y=5
 lead.weapon="sword";lead.item="iron_sword";lead.x=3;lead.y=4;helper.weapon="bow";helper.item="recurve";helper.x=2;helper.y=4;foe.x=4;foe.y=4
 assert(game.forecast(lead,foe).support.id==helper.id)
 print("PASS: both armies join from legal positions, one support per friendly phase, named forecast and real strike order, half damage, training, saved exhaustion and pair exclusions")
 quit()
