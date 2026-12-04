extends SceneTree

const Draft=preload("res://scripts/campaign_draft.gd")
const Rules=preload("res://scripts/rules.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Tactics=preload("res://scripts/tactics.gd")
const EXIT=Vector2i(18,0)

func _initialize():call_deferred("run")

func prepare(content: Dictionary):
 var game=Rules.new(content)
 assert(Debug.start(game,"measures_records_stair",14071))
 return game

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty(),draft.playtest_problem())
 var content=draft.compile().content
 var game=prepare(content)
 var ai=Tactics.new()
 var pell=game.Withdrawal.commander(game)
 var forged=game.save_data("battle").duplicate(true)
 forged.story_seen.append(game.Withdrawal.token(game.chapter))
 assert(not game.valid_save(forged))
 var previous_turn=game.turn-1
 game.turn=previous_turn
 game.begin_enemy_phase()
 assert(ai.anchored(game,pell) and ai.plan(game,pell).action!="commander_withdrawal")
 game=prepare(content)
 var sable=game.at(Vector2i(19,0))
 assert(sable.id=="recruit_sable" and game.move_unit(sable,EXIT) and game.wait_unit(sable))
 game.begin_enemy_phase()
 pell=game.Withdrawal.commander(game)
 var blocked=ai.plan(game,pell)
 assert(blocked.action=="attack" and blocked.target==sable.id)
 ai.apply_plan(game,pell,blocked)
 assert(not game.Withdrawal.escaped(game) and pell in game.units)
 game=prepare(content)
 game.begin_enemy_phase()
 pell=game.Withdrawal.commander(game)
 var depart=ai.plan(game,pell)
 assert(depart.action=="commander_withdrawal" and depart.position==EXIT)
 ai.apply_plan(game,pell,depart)
 assert(depart.escaped_commander and game.Withdrawal.escaped(game) and game.Withdrawal.commander(game).is_empty())
 assert(game.result().is_empty() and game.lost_ids().is_empty())
 var escaped=game.export_code("battle")
 assert(game.import_code(escaped)=="battle" and game.Withdrawal.escaped(game))
 assert(game.Withdrawal.EVENT in game.Outcomes.events(draft.data.chapters[game.chapter].level))
 assert(not game.rewind.use(game) and game.Withdrawal.escaped(game))
 assert(game.import_code(escaped)=="battle")
 game.trials.flags.commander_withdrawal=false
 for branch in [["pale_weir","Canal foreman",2],["beacon","Granite signal corps",5]]:
  game.chapter=draft.index_for(branch[0])
  game.start_battle()
  var waves=game.enemy_waves.filter(func(wave):return wave.unit.name==branch[1])
  assert(waves.size()==1 and waves[0].turn==branch[2])
 game=prepare(content)
 game.info().commander_withdrawal.failure=true
 game.begin_enemy_phase()
 pell=game.Withdrawal.commander(game)
 ai.apply_plan(game,pell,ai.plan(game,pell))
 assert(game.result()=="defeat")
 game.start_battle()
 assert(not game.Withdrawal.escaped(game) and not game.Withdrawal.commander(game).is_empty())
 print("PASS: Pell attacks a held exit, escapes a clear stair, and advances either branch’s reserve. Transfer, retry and a required interception preserve the outcome.")
 quit()
