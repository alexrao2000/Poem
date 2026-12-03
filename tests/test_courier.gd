extends SceneTree
const Draft=preload("res://scripts/campaign_draft.gd")
const Rules=preload("res://scripts/rules.gd")
const Assists=preload("res://scripts/field_assists.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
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
 check_quay_manifest(draft,built)
 quit()

func check_quay_manifest(draft,built: Dictionary):
 var game=Rules.new(built.content)
 assert(Debug.start(game,"quay_manifest",Rules.DEFAULT_COMBAT_SEED))
 var at_lamp=game.objective_position()
 var pickup=game.Courier.pickup(game.info())
 var station=game.Courier.destination(game)
 assert(pickup==Vector2i(17,8) and station==Vector2i(30,17))
 assert(game.result()=="" and game.is_defense_tile(at_lamp) and game.mission_tiles()==[at_lamp])
 var rider=game.at(pickup)
 assert(rider.id=="recruit_jory" and game.Courier.action(game,rider)=="collect")
 var before=game.save_data("battle").duplicate(true)
 assert(game.Courier.take_action(game,rider) and rider.acted and game.result()=="")
 var held=game.save_data("battle").duplicate(true)
 assert(game.restore_save(held)=="battle")
 rider=game.at(pickup)
 assert(game.Courier.carrying(game,rider))
 game.begin_enemy_phase();game.next_player_turn()
 assert(game.move_unit(rider,Vector2i(19,8)))
 assert(not game.Ferries.travel(game,rider).is_empty() and game.pos(rider)==Vector2i(27,8))
 assert(game.Courier.carrying(game,rider) and game.valid_save(game.save_data("battle")))
 game.begin_enemy_phase();game.next_player_turn()
 assert(game.move_unit(rider,Vector2i(27,14)) and game.wait_unit(rider))
 game.begin_enemy_phase();game.next_player_turn()
 assert(game.move_unit(rider,station) and game.Courier.action(game,rider)=="deliver")
 assert(game.Courier.take_action(game,rider) and game.result()=="" and not game.Courier.pending(game))
 var token=game.Outcomes.token(game.chapter,"@dispatch")
 assert(token in game.story_seen and game.valid_save(game.save_data("battle")))
 var beachhead=game.living("enemy")[0];beachhead.x=at_lamp.x;beachhead.y=at_lamp.y
 var holder=game.living("player").filter(func(unit):return unit.id=="lyra")[0];holder.x=at_lamp.x-1
 assert(game.result()=="defeat","A delivered letter cannot save a lost lamp")
 beachhead.x=8;beachhead.y=9;holder.x=at_lamp.x
 game.turn=game.info().turn_limit+1
 assert(game.result()=="victory" and game.finish_chapter())
 assert(game.chapter==draft.index_for("measures") and token in game.story_seen)
 assert(built.story.chapters[game.chapter].outcomes.any(func(beat):return beat.at=="opening" and beat.token==token))
 var pale=built.content.chapters[draft.index_for("pale_weir")]
 var bridge=Vector2i(9,10)
 assert(Rules.field_terrain(pale,bridge,draft.index_for("pale_weir"),game.story_seen)=="=")
 assert(Rules.field_terrain(pale,bridge,draft.index_for("pale_weir"),[])=="~")
 assert(game.restore_save(before)=="battle" and game.dispatch.is_empty())
 game.turn=game.info().turn_limit+1
 assert(game.result()=="victory" and token not in game.story_seen,"The defense can finish with the manifest undelivered")
 print("PASS: the optional quay dispatch rides the ferry, survives resume, leaves the lamp objective active and secures a distinct later bridge")
