extends SceneTree

const Draft=preload("res://scripts/campaign_draft.gd")
const Rules=preload("res://scripts/rules.gd")
const Setup=preload("res://scripts/debug_experiments.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
const SABLE=Vector2i(10,2)
const ARCHER=Vector2i(9,1)
const MAGE=Vector2i(9,3)
const SEED=7

func _initialize():call_deferred("run")

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 var legacy=draft.save_signature()
 draft.data.settings.erase("far_guard")
 assert(draft.save_signature()==legacy)
 draft.data.settings.far_guard=true
 var copy=Draft.new()
 assert(copy.decode(draft.encode()).is_empty() and copy.data.settings.far_guard)
 assert(copy.playtest_problem().is_empty())
 var app=load("res://main.tscn").instantiate();app.settings_path=""
 app.save_path=Shutdown.fixture_save("far-guard","POEM_FAR_GUARD_TEST_WORKSPACE")
 root.add_child(app);await process_frame
 var edition=app.roads_between_campaign()
 var game=Rules.new(edition.content);app.story=edition.story
 verify_rules(game)
 await verify_exchange(app,game,ARCHER,"all",true)
 await verify_exchange(app,game,MAGE,"all",true)
 await verify_exchange(app,game,MAGE,"map",true)
 await verify_exchange(app,game,MAGE,"map",false)
 await Shutdown.dispose(app)
 print("PASS: Far guard halves ranged attacks in both views, agrees with the forecast, restores on recall and carries through saves")
 quit()

func verify_rules(game):
 assert(Setup.start(game,"mill_far_guard",SEED))
 var sable=game.at(SABLE)
 var archer=game.at(ARCHER);var mage=game.at(MAGE)
 assert(sable.promotion=="bastion" and game.Skills.far_guard_ready(game,sable))
 assert(game.forecast(archer,sable).damage==4 and game.forecast(mage,sable).damage==9)
 assert(not game.forecast(mage,sable,false,false,false,false,1).has("far_guard"))
 var edge=archer.merged({"item":"lamplight_blade","weapon":"sword"},true)
 assert(game.forecast(edge,sable).has("far_guard"))
 var thrown=mage.merged({"item":"javelin","weapon":"lance"},true)
 assert(not game.forecast(thrown,sable).has("far_guard"))
 assert(game.wait_unit(sable) and game.Skills.far_guard_ready(game,sable))
 assert(game.rewind.use(game))
 sable=game.at(SABLE)
 assert(game.move_unit(sable,Vector2i(8,2)))
 assert(game.forecast(game.at(MAGE),sable).damage==19 and not game.Skills.far_guard_ready(game,sable))
 game.begin_enemy_phase()
 assert(not game.Skills.far_guard_ready(game,sable))
 game.next_player_turn()
 assert(game.Skills.far_guard_ready(game,sable))
 game.trials.flags.status_staves=true;sable.asleep=true
 assert(not game.Skills.far_guard_ready(game,sable))
 sable.erase("asleep")
 var legacy=game.save_data("battle").duplicate(true);legacy.trials.flags.erase("far_guard")
 assert(game.restore_save(legacy)=="battle" and not game.trials.flags.far_guard)
 sable=game.at(Vector2i(8,2))
 assert(game.forecast(game.at(MAGE),sable).damage==19)
 game.trials.flags.skill_assignment=true
 var veteran=game.roster.filter(func(unit):return unit.id==sable.id)[0]
 assert(game.Skills.toggle(game,veteran,"far_guard"))
 game.start_battle()
 sable=game.living("player").filter(func(unit):return unit.id=="recruit_sable")[0]
 assert(game.Skills.far_guard_ready(game,sable))
 assert(not game.Skills.far_guard_ready(game,sable.merged({"promotion":""},true)))
 assert(sable.assigned_skills==["pavise","far_guard"])
 print("PASS: Far guard includes ranged sword magic, excludes melee and javelins, wears off after moving and returns next turn, and can be taught independently")

func verify_exchange(app,game,foe_tile: Vector2i,view: String,guarded: bool):
 assert(Setup.start(game,"mill_far_guard",SEED))
 game.trials.flags.far_guard=guarded
 app.game=game;app.preferences.values.combat=view;app.preferences.values.auto_end=false;app.make_map();app.show_battle()
 var sable=game.at(SABLE);var foe=game.at(foe_tile)
 var before=sable.hp
 var damage=4 if foe_tile==ARCHER else 9 if guarded else 19
 var opening=game.save_data("battle").duplicate(true)
 app.click_tile(SABLE);app.click_tile(foe_tile)
 assert(app.target==foe and app.forecast_panel.records[0].note.text==("Far guard" if guarded else "Bastion"))
 var reference=Rules.new(game.content)
 assert(reference.restore_save(opening)=="battle")
 var events=reference.combat(reference.at(SABLE),reference.at(foe_tile))
 assert(events.size()==2 and events[1].damage==damage and events[1].get("far_guard",false)==guarded)
 app.player_attack()
 var restored=Rules.new(game.content)
 assert(app.busy and restored.load_game(app.save_path)=="battle" and restored.at(SABLE).hp==before-damage)
 var marker=false;var cue=false;var stage_used=false
 var rebound=false;var rebounded_clear=false
 while app.busy:
  await process_frame
  var host=app.stage if view=="all" else app.pieces
  marker=marker or not host.find_children("FarGuardRings","MeshInstance3D",true,false).is_empty()
  cue=cue or app.ui.find_children("*","Label",true,false).any(func(plate):return plate.text.begins_with("FAR GUARD ·") or plate.text.begins_with("Far guard ·"))
  stage_used=stage_used or app.stage.visible
  var arrow=host.get_node_or_null("ShieldArrowRebound")
  if arrow!=null:
   assert(arrow.kind=="bow" and arrow.settling and not arrow.flight_trace.visible)
   var bounce=arrow.global_position-arrow.destination
   assert(bounce.z>=-.001 and bounce.length()<1.15)
   rebounded_clear=rebounded_clear or bounce.z>.30
   rebound=true
  if is_instance_valid(app.reward_panel):app.reward_panel.request_continue()
 assert(marker==guarded and cue==guarded and stage_used==(view=="all"))
 assert(rebound==(view=="all" and foe_tile==ARCHER) and rebound==rebounded_clear)
 assert(not app.stage.has_node("ShieldArrowRebound"))
 assert(sable.hp==before-damage and app.world.visible and game.rng.state==reference.rng.state)
 assert(game.rewind.use(game) and game.at(SABLE).hp==before)
