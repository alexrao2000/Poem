extends SceneTree
const Rules=preload("res://scripts/rules.gd")
func _initialize():call_deferred("run")
func run():
 var game=Rules.new();game.trials.flags.forging=true;game.trials.flags.proficiency=true
 var lyra=game.roster[0];var basic=game.item_for(lyra)
 assert(game.Workshop.ingots(game)==2 and game.Workshop.forge(game,lyra,basic.id))
 assert(game.Workshop.ingots(game)==1 and game.item_for(lyra).might==basic.might+1 and game.item_for(lyra).hit==basic.hit+2)
 assert(not game.Workshop.forge(game,lyra,basic.id) and not game.Workshop.forge(game,lyra,"iron_axe"))
 var ivo=game.roster.filter(func(u):return u.id=="ivo")[0];var staff=game.item_for(ivo)
 assert(game.Workshop.forge(game,ivo,staff.id) and game.item_for(ivo).heal==staff.heal+1 and game.Workshop.ingots(game)==0)
 var saved=game.save_data("camp").duplicate(true);var copy=Rules.new()
 assert(copy.restore_save(saved)=="camp" and copy.Workshop.ingots(copy)==0 and copy.item_for(copy.roster[0]).name.ends_with("+1"))
 game.chapter=4;assert(not game.equip(lyra,"tempered_sword"))
 lyra.weapon_exp=3;game.start_battle()
 var fighter=game.living("player").filter(func(u):return u.id==lyra.id)[0]
 var cleric=game.living("player").filter(func(u):return u.id==ivo.id)[0]
 var foe=game.living("enemy")[0];var original=game.progress_snapshot()
 game.strike(fighter,foe)
 assert(game.Workshop.rank(fighter)==1 and fighter.weapon_exp==4 and original[fighter.id].weapon_rank==0)
 cleric.x=fighter.x+1;cleric.y=fighter.y;fighter.hp-=3
 assert(game.heal(cleric,fighter) and cleric.weapon_exp==1)
 game.finish_chapter();assert(lyra.weapon_exp==4 and ivo.weapon_exp==1)
 assert(game.equip(lyra,"tempered_sword") and game.Workshop.forge(game,lyra,basic.id))
 var rank_bonus=game.Workshop.accuracy(game,lyra);assert(rank_bonus==2)
 var remaining=game.Workshop.ingots(game);game.start_battle();game.start_battle();assert(game.Workshop.ingots(game)==remaining)
 game.trials.flags.forging=false;game.equip(lyra,basic.id);assert(game.item_for(lyra).might==basic.might)
 game.trials.flags.forging=true;assert(game.item_for(lyra).might==basic.might+2)
 var damaged=saved.duplicate(true);damaged.roster[0].forge_levels[basic.id]=5;assert(Rules.new().restore_save(damaged).is_empty())
 print("PASS: personal forged weapons and staves, shared ingot costs, rank training and access, persistent combat growth and older campaign rules")
 quit()
