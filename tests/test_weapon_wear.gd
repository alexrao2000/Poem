extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const ActionRange=preload("res://scripts/action_range.gd")
const Tactics=preload("res://scripts/tactics.gd")
func _initialize():call_deferred("run")
func run():
 var game=Rules.new();game.chapter=4;game.trials.flags.durability=true
 var leader=game.roster[0]
 assert(game.equip(leader,"dueling_sword"))
 leader.weapon_uses={"dueling_sword":1}
 game.start_battle()
 var actor=game.living("player")[0];var target=game.living("enemy")[0]
 actor.speed=30;target.speed=3;actor.x=1;actor.y=3;target.x=2;target.y=3
 assert(not game.forecast(actor,target).double)
 var result=game.combat(actor,target)
 assert(result[0].broken=="Dueling blade" and result.filter(func(event):return event.actor==actor.id).size()==1)
 assert(game.Wear.remaining(game,actor,game.item_for(actor))==0)
 assert(not game.can_attack(actor,target))
 assert(ActionRange.tiles(game,actor,{game.pos(actor):0}).is_empty() and Tactics.new().threatened_tiles(game,actor).is_empty())
 var restored=Rules.new()
 assert(restored.restore_save(game.save_data("battle").duplicate(true))=="battle")
 assert(restored.units[0].weapon_uses.dueling_sword==0)
 game.begin_enemy_phase();assert(actor.item=="dueling_sword")
 game.next_player_turn();assert(actor.item=="iron_sword")
 game.finish_chapter()
 assert(leader.weapon_uses.dueling_sword==0 and not game.equip(leader,"dueling_sword"))
 var blade=game.equipment.filter(func(item):return item.id=="dueling_sword")[0]
 assert(game.Wear.repair(game,leader,blade) and game.equip(leader,blade.id))
 leader.weapon_uses.dueling_sword=2
 assert(not game.Wear.repair(game,leader,blade))
 var invalid=game.save_data("camp").duplicate(true);invalid.roster[0].weapon_uses.dueling_sword=999
 assert(not game.valid_save(invalid))
 game.start_battle();var staff=game.living("player").filter(func(ally):return ally.weapon=="staff")[0]
 staff.item="mend_staff";staff.weapon_uses={"mend_staff":1};actor=game.living("player")[0]
 staff.x=actor.x;staff.y=actor.y+1;actor.hp=1
 assert(game.heal(staff,actor) and staff.weapon_uses.mend_staff==0)
 game.trials.flags.durability=false;assert(game.Wear.usable(game,staff))
 print("PASS: last use consumes one strike, blocks extra blows and hostile reach, staff uses, battle resume, spare timing, repair allowance, malformed wear rejection and optional switch")
 quit()
