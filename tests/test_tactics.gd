extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Tactics=preload("res://scripts/tactics.gd")
func _initialize():
 var g=Rules.new();var ai=Tactics.new();g.start_battle()
 var enemy=g.living("enemy")[1];var ally=g.units[0]
 g.units=[enemy,ally];enemy.x=4;enemy.y=3;ally.x=6;ally.y=3;enemy.ai="pursue"
 var rows=[]
 for y in range(10):rows.append(".....#........" if y<8 else "..............")
 g.content.chapters[0].map=rows;g.begin_enemy_phase()
 var state=g.rng.state;var plan=ai.plan(g,enemy)
 assert(not ai.threatened_tiles(g,enemy).has(g.pos(ally)),"Danger range respects the wall detour")
 assert(plan.position.y>=6,"Pursuit moves away from the target to go around the wall")
 assert(g.rng.state==state,"Planning does not consume random rolls")
 assert(g.pos(enemy)==Vector2i(4,3),"Planning does not mutate the unit")
 for i in range(5):
  ai.apply_plan(g,enemy,ai.plan(g,enemy));g.begin_enemy_phase()
 assert(g.distance(enemy,ally)<=1,"Pursuit completes the detour")
 g=Rules.new();g.start_battle();enemy=g.living("enemy")[2];ally=g.units[0];g.units=[enemy,ally]
 g.content.chapters[0].map=[]
 for y in range(10):g.content.chapters[0].map.append("..............")
 enemy.x=4;enemy.y=3;ally.x=5;ally.y=3;enemy.ai="pursue";g.begin_enemy_phase()
 plan=ai.plan(g,enemy)
 assert(plan.action=="attack","Archer can reposition to attack adjacent target")
 ai.apply_plan(g,enemy,plan);assert(g.distance(enemy,ally)==2,"Archer respects minimum range")
 enemy.ai="guard"
 var threats=ai.threatened_tiles(g,enemy)
 assert(threats.has(g.pos(ally)),"Stationary bow threatens exactly range two")
 assert(not threats.has(g.pos(enemy)+Vector2i.LEFT),"Stationary bow has no adjacent threat")
 enemy.reach=1
 var diagonals=[Vector2i(-1,-1),Vector2i(1,-1),Vector2i(-1,1),Vector2i(1,1)]
 var legacy_threats=diagonals.map(func(step):return g.pos(enemy)+step)
 var legacy_positions=diagonals.map(func(step):return g.pos(ally)+step)
 assert(ai.threatened_tiles(g,enemy).keys()==legacy_threats,"Older reach bounds preserve diagonal bow threats and their order")
 assert(ai.attack_positions(g,enemy,ally)==legacy_positions,"Older reach bounds preserve ordered bow pursuit positions")
 g=Rules.new();g.start_battle();ally=g.units[0];enemy=g.living("enemy")[0]
 ally.x=4;ally.y=4;enemy.x=5;enemy.y=4
 g.phase="enemy";assert(g.combat(ally,enemy).is_empty(),"Cannot initiate during opposing phase")
 g.phase="player";assert(g.move_unit(ally,Vector2i(4,5)),"Legal move")
 assert(not g.move_unit(ally,Vector2i(4,6)),"No second move")
 assert(g.undo_move(ally) and g.pos(ally)==Vector2i(4,4),"Undo restores origin and movement")
 assert(not g.move_unit(ally,Vector2i(5,4)),"Cannot occupy enemy square")
 var healer=g.units[3];healer.x=3;healer.y=4;ally.hp-=10
 assert(g.heal(healer,ally) and ally.hp==ally.max_hp,"Staff heals adjacent ally")
 assert(not g.heal(healer,ally),"One healing action")
 assert(not g.use_tonic(ally),"Cannot waste tonic at full HP")
 ally.hp-=10;assert(g.use_tonic(ally) and ally.potions==1,"Tonic consumes one use and one action")
 enemy.ai="guard";enemy.x=12;enemy.y=4;g.begin_enemy_phase()
 assert(ai.plan(g,enemy).position==g.pos(enemy),"Guard holds objective")
 verify_pursuit_ties(ai)
 verify_rescue_planning(ai)
 verify_enemy_order_preview(ai)
 print("PASS: obstacle detours, archer spacing, pure planning, phase/action legality and healing")
 quit()

func verify_enemy_order_preview(ai):
 var game=Rules.new();game.start_battle()
 var ally=game.living("player")[0];ally.x=8;ally.y=5
 var foe=game.living("enemy")[2];foe.x=11;foe.y=5
 assert(ai.preview_enemy_order(game,foe).is_empty())
 game.trials.flags.enemy_order_preview=true
 var saved=game.save_data("battle").duplicate(true)
 var hint=ai.preview_enemy_order(game,foe)
 assert(hint.action=="attack" and hint.recipient.position==game.pos(ally))
 assert(hint.path.front()==game.pos(foe) and hint.path.back()==hint.position)
 assert(game.save_data("battle")==saved)
 game.begin_enemy_phase()
 var actual=ai.plan(game,foe)
 assert(actual.action==hint.action and actual.target==ally.id and actual.position==hint.position)
 assert(ai.preview_enemy_order(game,foe).is_empty())
 saved.trials.flags.erase("enemy_order_preview")
 assert(game.restore_save(saved)=="battle" and not game.trials.flags.enemy_order_preview)
 game.chapter=2;game.start_battle()
 game.trials.flags.enemy_order_preview=true;game.trials.flags.fog=true
 assert(game.Fog.active(game) and ai.preview_enemy_order(game,game.living("enemy")[0]).is_empty())
 print("PASS: the enemy order preview matches live opening tactics, preserves the campaign and RNG, and stays hidden in fog")

func verify_pursuit_ties(ai):
 var game=Rules.new();game.start_battle()
 var actor=game.living("enemy").filter(func(unit):return unit.weapon=="axe")[0]
 var left=game.units[0];var right=game.units[1]
 actor.x=6;actor.y=4;actor.move=2;actor.ai="pursue"
 left.x=1;left.y=4;right.x=11;right.y=4
 game.info().map=[]
 for y in 10:game.info().map.append("..............")
 game.phase="enemy";game.units=[actor,right,left]
 var choice=ai.plan(game,actor)
 assert(choice.action=="wait" and choice.position==Vector2i(8,4),"An equal pursuit cost prefers the first foe even when the left tile enters the movement field first")
 game.units=[actor,left,right]
 assert(ai.plan(game,actor).position==Vector2i(4,4),"Changing foe order changes only the equal-cost pursuit decision")

func verify_rescue_planning(ai):
 var g=Rules.new();g.death_door=true;g.start_battle()
 var medic=g.units.filter(func(unit):return unit.weapon=="staff")[0]
 var patient=g.units[1];var second=g.units[0];var enemy=g.living("enemy")[0]
 g.units=[medic,patient,second,enemy];g.content.chapters[0].map=[]
 for y in range(10):g.content.chapters[0].map.append("..............")
 medic.x=2;medic.y=3;patient.x=4;patient.y=3;second.x=4;second.y=4;enemy.x=12;enemy.y=8
 patient.hp=0;g.DeathDoor.fall(g,patient);second.hp=1
 var snapshot=g.save_data("battle").duplicate(true);var choice=ai.plan(g,medic)
 assert(choice.action=="heal" and choice.target==patient.id,"Healers prioritize downed allies over ordinary injuries")
 assert(g.save_data("battle")==snapshot,"Rescue planning is pure, including RNG and patient state")
 ai.apply_plan(g,medic,choice)
 assert(patient.hp>0 and not g.DeathDoor.downed(patient) and medic.acted and patient.acted,"The planned treatment is legal and revives the patient spent")
 medic.acted=false;medic.moved=false;patient.hp=0;g.DeathDoor.fall(g,patient)
 second.hp=0;g.DeathDoor.fall(g,second);second.bleed_turns=1
 choice=ai.plan(g,medic)
 assert(choice.target==second.id,"The last rescue opportunity takes priority among comparable patients")
 second.hp=second.max_hp;second.erase("downed");second.erase("bleed_turns")
 medic.x=2;medic.y=3;patient.x=3;patient.y=3
 assert(g.DeathDoor.rescue(g,medic,patient));medic.acted=false
 choice=ai.plan(g,medic)
 assert(choice.action=="heal" and choice.target==patient.id,"A medic recognizes their own carried patient at effective staff range")
 ai.apply_plan(g,medic,choice);assert(patient.hp>0 and not g.DeathDoor.downed(patient))
 medic.acted=false;medic.moved=false;medic.x=1;medic.y=3;patient.x=12;patient.y=3
 patient.hp=0;g.DeathDoor.fall(g,patient);second.x=1;second.y=4
 choice=ai.plan(g,medic)
 assert(choice.action=="wait" and choice.position.x>medic.x,"Out-of-range medics advance toward the downed patient instead of staying with healthy allies")
 patient.erase("downed");patient.erase("bleed_turns")
 choice=ai.plan(g,medic)
 assert(choice.action!="heal","Terminal casualties are not treatment candidates")
