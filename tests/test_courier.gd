extends SceneTree
const Draft=preload("res://scripts/campaign_draft.gd")
const Rules=preload("res://scripts/rules.gd")
const Assists=preload("res://scripts/field_assists.gd")
func _initialize():call_deferred("run")
func run():
 var draft=Draft.new();draft.load_roads_between_template()
 var issue=draft.playtest_problem()
 assert(issue.is_empty(),issue)
 var built=draft.compile()
 var game=Rules.new(built.content);game.chapter=18;game.start_battle()
 var runner=game.living("player")[0];var ally=game.living("player")[1]
 var desk=game.objective_position();runner.x=desk.x;runner.y=desk.y
 var other_desk=game.capture_tiles()[1];ally.x=other_desk.x;ally.y=other_desk.y
 game.begin_enemy_phase();game.next_player_turn()
 assert(game.result()=="victory" and game.Courier.action(game,runner).is_empty())
 game.trials.flags.courier=true
 assert(game.result()=="" and game.Courier.take_action(game,runner) and runner.acted)
 var held=game.save_data("battle").duplicate(true)
 assert(game.restore_save(held)=="battle" and game.dispatch.carrier==runner.id)
 runner=game.living("player")[0];ally=game.living("player")[1]
 runner.acted=false;ally.x=runner.x+1;ally.y=runner.y
 assert(Assists.apply(game,runner,ally,"dispatch") and game.dispatch.carrier==ally.id)
 game.death_door=true;ally.hp=0;game.DeathDoor.fall(game,ally)
 assert(game.dispatch.ground==[ally.x,ally.y] and not game.dispatch.has("carrier"))
 var recovered=Rules.new(built.content)
 assert(recovered.restore_save(game.save_data("battle"))=="battle")
 var leader=recovered.living("player")[0];leader.acted=false
 assert(recovered.Courier.take_action(recovered,leader) and recovered.Courier.carrying(recovered,leader))
 var goal=recovered.Courier.destination(recovered)
 leader.x=goal.x;leader.y=goal.y;leader.acted=false
 assert(recovered.Courier.take_action(recovered,leader) and recovered.result()=="victory")
 assert(recovered.valid_save(recovered.save_data("battle")))
 var corrupt=held.duplicate(true);corrupt.dispatch={"carrier":"enemy_0"}
 assert(not game.valid_save(corrupt))
 corrupt.dispatch={"ground":[999,0]};assert(not game.valid_save(corrupt))
 game.start_battle();assert(game.dispatch.is_empty())
 print("PASS: the scales ledger replaces seize only when enabled, requires a pickup and delivery, passes between allies, drops before rescue, and survives exact battle resume")
 quit()
