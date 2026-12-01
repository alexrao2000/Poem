extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Forecast=preload("res://scripts/battle_forecast.gd")
func _initialize():call_deferred("run")

func run():
 var game=Rules.new()
 game.trials.flags.durability=true;game.trials.flags.consecutive=true;game.trials.flags.wrath=true
 game.equip(game.roster[0],"dueling_sword");game.start_battle()
 var a=game.living("player")[0];var b=game.living("enemy")[0]
 a.x=3;a.y=4;b.x=4;b.y=4
 a.hp=12;a.max_hp=20;a.speed=21;b.speed=7
 var before=game.rng.state
 assert(game.combat(a,b,true).is_empty() and a.hp==12 and game.rng.state==before)
 game.trials.flags.combat_arts=true
 var normal=game.forecast(a,b);var form=game.forecast(a,b,true)
 assert(a.hp==12 and game.rng.state==before)
 assert(normal.hit_count==4 and form.hit_count==1 and form.art_cost==3 and form.crit>normal.crit+10)
 var screen=Control.new();root.add_child(screen)
 var panel=Forecast.new();panel.configure(screen,game,a,b,[null,null],true)
 assert(panel.records[0].hp.text=="9 / 20" and panel.records[0].weapon.text=="Slip the Guard" and panel.strike_order.order.count(a.id)==1)
 screen.free()
 var remaining=game.Wear.remaining(game,a,game.item_for(a))
 var hits=game.combat(a,b,true);assert(hits[0].combat_art=="Slip the Guard" and hits[0].art_cost==3 and hits[0].exchange_forecast[a.id]==form.merged({"available":true,"max_hp":20}))
 assert(hits.filter(func(hit):return hit.actor==a.id).size()==1 and game.Wear.remaining(game,a,game.item_for(a))==remaining-1)
 var paid=9
 for hit in hits:
  if hit.target==a.id:paid-=hit.damage
 assert(a.hp==paid and a.acted)
 var saved=Rules.new();assert(saved.restore_save(game.save_data("battle").duplicate(true))=="battle")
 assert(saved.trials.flags.combat_arts and saved.units.filter(func(unit):return unit.id==a.id)[0].hp==a.hp)
 a.acted=false;a.hp=3;before=game.rng.state
 assert(not game.CombatArts.ready(game,a) and game.combat(a,b,true).is_empty() and game.rng.state==before and not a.acted)
 for weapon in game.CombatArts.FORMS:
  a.weapon=weapon;a.item=game.DEFAULT_ITEMS[weapon];a.hp=15
  assert(game.CombatArts.ready(game,a) and game.forecast(a,b,true).hit_count==1)
 a.weapon="staff";assert(not game.CombatArts.ready(game,a))
 print("PASS: five weapon arts, HP and action costs, refusal of lethal payments, post-cost Wrath, ordinary counters, single use and honest forecasts across saved battles")
 quit()
