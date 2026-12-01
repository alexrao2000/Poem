extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Tactics=preload("res://scripts/tactics.gd")
const ActionRange=preload("res://scripts/action_range.gd")
func _initialize():call_deferred("run")
func run():
 var draft=Draft.new();draft.load_roads_between_template();var content=draft.compile().content
 var game=Rules.new(content);game.chapter=16;game.deployed=["lyra","ivo","esme","galen"];game.trials.flags.status_staves=true;game.trials.flags.durability=true;game.start_battle()
 var staff=game.living("player").filter(func(u):return u.id=="ivo")[0]
 var aide=game.living("player").filter(func(u):return u.id=="esme")[0]
 var foe=game.living("enemy").filter(func(u):return u.weapon in ["magic","staff"])[0]
 var lead=game.living("player")[0]
 staff.item="beacon_staff";game.normalize_equipment(staff);staff.x=4;staff.y=4;foe.x=6;foe.y=4;aide.x=3;aide.y=4;lead.x=5;lead.y=4
 var before=game.Wear.remaining(game,staff,game.item_for(staff))
 assert(game.StaffArts.name_for(game,staff)=="Silence" and game.StaffArts.invoke(game,staff,foe,game.pos(foe)))
 assert(game.Wear.remaining(game,staff,game.item_for(staff))==before-1 and game.Conditions.muted(game,foe))
 assert(not game.can_attack(foe,lead) and ActionRange.tiles(game,foe,{game.pos(foe):0}).is_empty())
 var checkpoint=game.save_data("battle").duplicate(true);assert(game.valid_save(checkpoint))
 var copy=Rules.new(content);assert(copy.restore_save(checkpoint)=="battle")
 game.begin_enemy_phase();assert(game.Conditions.muted(game,foe));game.next_player_turn();assert(not game.Conditions.muted(game,foe))
 staff.item="vigil_staff";game.normalize_equipment(staff)
 assert(game.StaffArts.invoke(game,staff,foe,game.pos(foe)) and game.movement_allowance(foe)==0)
 assert(game.reachable(foe,null,25).size()==1)
 game.begin_enemy_phase();game.next_player_turn();assert(game.movement_allowance(foe)>0)
 var enemy_cleric=game.living("enemy").filter(func(u):return u.job=="Warden")[0]
 enemy_cleric.item="beacon_staff";game.normalize_equipment(enemy_cleric);enemy_cleric.x=4;enemy_cleric.y=5
 game.begin_enemy_phase()
 for unit in game.units:unit.hp=unit.max_hp
 var plan=Tactics.new().plan_healer(game,enemy_cleric,[game.pos(enemy_cleric)],[staff])
 assert(plan.action=="invoke" and plan.art=="Silence" and plan.target==staff.id)
 Tactics.new().apply_plan(game,enemy_cleric,plan);game.next_player_turn()
 assert(game.Conditions.muted(game,staff) and not game.can_heal(staff,lead))
 aide.item="mend_staff";game.normalize_equipment(aide);staff.frozen=true
 assert(game.StaffArts.name_for(game,aide)=="Restore" and game.StaffArts.invoke(game,aide,staff,game.pos(staff)))
 assert(not staff.has("frozen") and not staff.has("silenced") and game.StaffArts.name_for(game,staff)=="Freeze")
 print("PASS: enemy and allied staff invocations, one opposing phase of silence or freeze, movement and counter denial, finite charges, saved states and two-condition restoration")
 quit()
