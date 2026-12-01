extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Assists=preload("res://scripts/field_assists.gd")
const Drills=preload("res://scripts/debug_experiments.gd")
func _initialize():call_deferred("run")
func find_unit(game,id):
 return game.units.filter(func(unit):return unit.id==id)[0]
func run():
 var game=Rules.new()
 assert(Drills.start(game,"shield_pair",32))
 var lead=find_unit(game,"lyra");var back=find_unit(game,"oren");var foe=game.living("enemy")[0]
 var defense=game.combat_defense(lead,false)
 assert(Assists.apply(game,back,lead,"pair") and game.Pair.partner(game,lead)==back)
 assert(game.combat_defense(lead,false)==defense+2 and game.movement_allowance(lead)==lead.move)
 assert(game.can_act(lead) and not game.can_act(back) and not game.can_attack(foe,back))
 assert(game.move_unit(lead,Vector2i(3,2)) and game.pos(lead)==game.pos(back))
 assert(game.at(Vector2i(2,2))==null)
 var saved=game.save_data("battle").duplicate(true)
 var resumed=Rules.new();assert(resumed.restore_save(saved)=="battle")
 lead=find_unit(resumed,"lyra");back=find_unit(resumed,"oren")
 assert(resumed.Pair.partner(resumed,lead)==back and resumed.Pair.switch_lead(resumed,lead))
 assert(not resumed.can_act(back) and resumed.Pair.bonus(resumed,back,"ATK")==2)
 resumed.begin_enemy_phase();resumed.next_player_turn()
 assert(resumed.can_act(back) and not resumed.can_act(lead))
 resumed.trials.flags.pair_up=false
 assert(resumed.Pair.bonus(resumed,back,"ATK")==0 and not resumed.Pair.switch_lead(resumed,back))
 var tile=resumed.DeathDoor.drop_positions(resumed,back)[0]
 assert(resumed.DeathDoor.drop(resumed,back,tile) and resumed.pos(lead)==tile and lead.acted and back.acted)
 assert(not lead.has("carried_by") and not lead.has("paired"))
 assert(resumed.restore_save(saved)=="battle")
 lead=find_unit(resumed,"lyra");back=find_unit(resumed,"oren")
 lead.hp=0;resumed.DeathDoor.fall(resumed,lead)
 assert(resumed.DeathDoor.downed(lead) and not back.has("paired") and back in resumed.living("player"))
 assert(resumed.valid_save(resumed.save_data("battle")))
 var invalid=saved.duplicate(true)
 invalid.units.filter(func(unit):return unit.id=="oren")[0].erase("carried_by")
 assert(not game.valid_save(invalid))
 print("PASS: pair entry, class stats, normal movement, shared occupancy, save, lead swap, optional separation and lead casualty")
 quit()
