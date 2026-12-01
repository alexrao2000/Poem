extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Card=preload("res://scripts/company_card.gd")
func _initialize():call_deferred("run")

func run():
 var game=Rules.new();game.chapter=5;game.deployed=["lyra","oren","ivo","sera"]
 game.trials.flags.fatigue=true;game.start_battle()
 var knight=game.living("player")[1];var cleric=game.living("player")[2]
 if cleric.id!="ivo":cleric=game.living("player").filter(func(u):return u.id=="ivo")[0]
 var leader=game.living("player")[0];var foe=game.living("enemy")[0]
 knight.fatigue=game.Fatigue.limit(knight)-1
 var strike=game.strike(knight,foe,{"damage":1,"hit":0,"crit":0});assert(not strike.hit and game.Fatigue.resting(game,knight) and game.can_act(knight))
 game.Fatigue.exert(game,leader,20);assert(not leader.has("fatigue"))
 cleric.x=leader.x;cleric.y=leader.y+1;leader.hp-=4
 assert(game.heal(cleric,leader) and cleric.fatigue==2)
 var saved=game.save_data("battle").duplicate(true);var restored=Rules.new();assert(restored.restore_save(saved)=="battle")
 var survivor=restored.units.filter(func(u):return u.id=="oren")[0]
 assert(survivor.fatigue==restored.Fatigue.limit(survivor))
 restored.finish_chapter();assert("oren" not in restored.deployed and restored.deployed.size()==int(restored.info().deployment))
 var tired=restored.roster.filter(func(u):return u.id=="oren")[0]
 assert(restored.Fatigue.resting(restored,tired) and tired in restored.available())
 var camp=restored.save_data("camp").duplicate(true);var copy=Rules.new();assert(copy.restore_save(camp)=="camp")
 var card=Card.new();root.add_child(card)
 card.configure(tired,tired.job,null,restored.item_for(tired),false,true,false,false,26,{"fatigue":tired.fatigue,"limit":restored.Fatigue.limit(tired),"resting":true})
 assert(card.deploy_button.disabled and not card.portrait_button.disabled and card.state_label.text.contains("RESTING"));card.free()
 copy.trials.flags.fatigue=false;copy.deployed=["oren"];copy.start_battle();assert(copy.living("player")[0].id=="oren")
 copy.finish_chapter();assert(copy.roster.filter(func(u):return u.id=="oren")[0].fatigue==tired.fatigue)
 restored.deployed=["oren"];restored.start_battle();assert(restored.living("player").size()>0 and not restored.living("player").any(func(u):return u.id=="oren"))
 restored.finish_chapter();assert(not tired.has("fatigue") and not restored.Fatigue.resting(restored,tired))
 var old=game.save_data("battle").duplicate(true);old.trials.flags.erase("fatigue")
 for u in old.units:u.erase("fatigue")
 assert(Rules.new().restore_save(old)=="battle")
 print("PASS: missed strikes, staff exertion, free leader deployment, uninterrupted turns, replacements, dossier access, full rest, suspended rules and old saves")
 quit()
