extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Assists=preload("res://scripts/field_assists.gd")
const Drills=preload("res://scripts/debug_experiments.gd")
func _initialize():call_deferred("run")
func member(game,id):
 return game.units.filter(func(u):return u.id==id)[0]
func run():
 var game=Rules.new();assert(Drills.start(game,"shield_pair",14))
 var lead=member(game,"lyra");var back=member(game,"oren");var helper=member(game,"ivo")
 assert(Assists.apply(game,back,lead,"pair") and game.Pair.brace(game,lead))
 game.trials.flags.handoffs=false
 assert(not Assists.apply(game,helper,lead,"take_passenger"))
 game.trials.flags.handoffs=true
 assert(Assists.apply(game,helper,lead,"take_passenger"))
 assert(game.Pair.partner(game,helper)==back and game.Pair.partner(game,lead)==null and not back.has("braced") and game.pos(back)==game.pos(helper))
 var save=game.save_data("battle").duplicate(true);assert(game.restore_save(save)=="battle")
 lead=member(game,"lyra");back=member(game,"oren");helper=member(game,"ivo")
 assert(helper.acted and game.Pair.bonus(game,helper,"DEF")==2)
 game.begin_enemy_phase();game.next_player_turn()
 assert(Assists.apply(game,helper,lead,"give_passenger") and game.can_act(lead) and helper.acted)
 game=Rules.new();assert(Drills.start(game,"shield_pair",14));lead=member(game,"lyra");back=member(game,"oren");helper=member(game,"ivo")
 back.hp=0;game.DeathDoor.fall(game,back);assert(game.DeathDoor.rescue(game,lead,back))
 var turns=back.bleed_turns
 assert(Assists.apply(game,helper,lead,"take_passenger"))
 assert(game.movement_allowance(helper)==helper.move-2 and game.movement_allowance(lead)==lead.move)
 game.begin_enemy_phase();assert(back.bleed_turns==turns)
 game.next_player_turn();assert(game.can_heal(helper,back))
 var other=member(game,"sera");other.hp=0;game.DeathDoor.fall(game,other);other.x=lead.x;other.y=lead.y
 assert(game.DeathDoor.rescue(game,lead,other) and not Assists.apply(game,helper,lead,"give_passenger"))
 assert(game.heal(helper,back) and not game.DeathDoor.downed(back))
 print("PASS: giving and taking healthy partners or downed patients, bonus transfer, expired brace, full carriers, bleed protection, staff access and midbattle saves")
 quit()
