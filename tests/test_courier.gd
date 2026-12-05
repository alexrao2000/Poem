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
 check_council_ferry(draft,built,game.story_seen.duplicate(),token)
 assert(game.restore_save(before)=="battle" and game.dispatch.is_empty())
 game.turn=game.info().turn_limit+1
 assert(game.result()=="victory" and token not in game.story_seen,"The defense can finish with the manifest undelivered")
 print("PASS: the optional quay dispatch rides the ferry, survives resume, leaves the lamp objective active and secures a distinct later bridge")

func check_council_ferry(draft,built: Dictionary,delivery: Array,token: String):
 var game=Rules.new(built.content)
 var final=game.content.chapters[-1]
 var route=game.Ferries.sites(final)[0]
 assert(route.ferry.launch.token==token and route.ferry.launch.seen)
 game.trials.flags.field_ferries=true
 assert(game.Ferries.available_sites(game,final).is_empty())
 game.story_seen.assign(delivery)
 assert(game.Ferries.available_sites(game,final)==[route])
 assert(game.forward_approaches(final,delivery).map(func(approach):return approach.name)==["Pilots’ landing"])
 assert(game.forward_approaches(final,[]).is_empty())
 game.trials.flags.field_ferries=false
 assert(game.Ferries.available_sites(game,final).is_empty())
 assert(Debug.start(game,"council_pilots_ferry",69517))
 var south=Vector2i(29,21);var north=Vector2i(29,16)
 var jory=game.at(south)
 assert(jory.id=="recruit_jory" and game.reachable(jory,{},20).get(north)==16)
 assert(game.Ferries.dock(game,route)==south and game.Ferries.marks(game).has(north))
 var blocker=game.at(Vector2i(30,16));blocker.x=north.x
 assert(game.Ferries.order(game,jory).reason.contains("blocked") and game.Ferries.travel(game,jory).is_empty() and not jory.acted)
 blocker.x=30
 var trip=game.Ferries.travel(game,jory)
 assert(trip.first and trip.crossing and jory.acted and game.pos(jory)==north and game.Ferries.dock(game,route)==north)
 assert(game.import_code(game.export_code("battle"))=="battle" and game.Ferries.dock(game,route)==north)
 var sable=game.at(Vector2i(28,21))
 assert(game.move_unit(sable,south) and not game.Ferries.order(game,sable).crossing)
 assert(not game.Ferries.travel(game,sable).is_empty() and sable.acted and game.Ferries.dock(game,route)==south)
 assert(game.rewind.use(game) and game.at(south).id==jory.id and token in game.story_seen)
 var opening=draft.data.chapters[-1].outcomes.filter(func(beat):return beat.has("ferry"))[0]
 var id=opening.ferry;opening.ferry="no_such_ferry"
 assert(draft.route_link_problem(draft.data.chapters.size()-1).contains("existing ferry"))
 opening.ferry=id
 print("PASS: the delivered manifest launches the finale ferry, which preserves its berth through transfer, blocked crossings, calls and rewind")
