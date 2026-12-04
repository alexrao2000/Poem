extends SceneTree

const Draft=preload("res://scripts/campaign_draft.gd")
const Rules=preload("res://scripts/rules.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Tactics=preload("res://scripts/tactics.gd")
const Shutdown=preload("res://tests/helpers/game_shutdown.gd")
const POST=Vector2i(6,3)
const DEFENDER="West Ridge Lamplighters"
const SETUP="steps_local_watch"

func _initialize():call_deferred("run")

func prepare(content: Dictionary):
 var game=Rules.new(content)
 assert(Debug.start(game,SETUP,157))
 return game

func unit_named(game,label: String) -> Dictionary:
 return game.units.filter(func(unit):return unit.name==label)[0]

func verify_rules(content: Dictionary):
 var game=prepare(content);var tactics=Tactics.new()
 var watch=game.at(POST);var enemy=unit_named(game,"Upper stair guard")
 assert(watch.name==DEFENDER and watch.team==game.Watch.TEAM)
 assert(game.standard_claim(POST)=="local" and not game.local_companies().has(POST))
 assert(not game.can_act(watch) and not game.can_attack(game.at(Vector2i(5,3)),watch))
 var ivo=game.at(Vector2i(4,4))
 ivo.x=6;watch.hp-=4
 assert(game.heal(ivo,watch) and watch.hp==watch.max_hp)
 game.begin_enemy_phase()
 assert(game.phase==game.Watch.TEAM and game.can_act(watch) and not game.can_act(enemy))
 var before=Rules.new(content)
 assert(before.import_code(game.export_code("battle"))=="battle" and before.phase==game.Watch.TEAM)
 var order=tactics.plan(game,watch)
 assert(order.action=="attack" and order.target==enemy.id and order.position!=POST,str(order))
 var events=tactics.apply_plan(game,watch,order)
 assert(not events.is_empty() and events[0].actor==watch.id and watch.acted)
 assert(game.standard_claim(POST)=="unheld")
 var restored=Rules.new(content)
 assert(restored.import_code(game.export_code("battle"))=="battle")
 var restored_watch=unit_named(restored,DEFENDER)
 assert(restored_watch.acted and not restored.can_act(restored_watch))
 restored.begin_hostile_phase()
 var enemy_order=tactics.plan(restored,unit_named(restored,"Upper stair guard"))
 assert(enemy_order.action=="attack" and enemy_order.target==restored_watch.id,str(enemy_order))
 restored_watch.hp=0
 assert(restored.commit_casualties().is_empty())
 assert(restored.standard_claim(POST)=="unheld" and not restored.local_companies().has(POST))
 assert(restored.standing_company().size()==4 and restored.lost_ids().is_empty())
 print("PASS: local patrols accept field healing, step off their post to attack, resume spent after reload and remain valid targets for enemy orders.")

func verify_earlier_rules(content: Dictionary):
 var game=prepare(content)
 game.trials.flags.local_watch=false
 game.start_battle()
 assert(game.living(game.Watch.TEAM).is_empty() and game.standard_claim(POST)=="local")
 var older=game.save_data("battle").duplicate(true)
 older.trials.flags.erase("local_watch");older.rewind.opening.trials.flags.erase("local_watch")
 var restored=Rules.new(content)
 assert(restored.restore_save(older)=="battle")
 restored.begin_enemy_phase()
 assert(restored.phase=="enemy")
 print("PASS: earlier battles keep their static local banner and ordinary two-phase sequence.")

func verify_fog(content: Dictionary):
 var game=prepare(content)
 game.info().fog_enabled=true;game.trials.flags.fog=true
 for ally in game.standing_company():ally.x=3;ally.y=20
 assert(game.Fog.active(game) and game.Fog.known(game,POST))
 game.at(POST).hp=0
 assert(not game.Fog.known(game,POST))
 print("PASS: a standing local company supplies sight, which fades when it falls.")

func verify_editor(app):
 var draft=Draft.new();draft.load_roads_between_template()
 var chapter=draft.data.chapters[draft.index_for("steps")]
 var beat=chapter.outcomes.filter(func(outcome):return outcome.has("guard"))[0]
 app.campaign_draft=draft;app.campaign_editor_chapter=draft.index_for("steps")
 app.show_campaign_editor("title",{"tab":2})
 var job=app.campaign_editor.find_child("EditorLocalWatchClass",true,false)
 assert(job!=null and job.get_selected_metadata()=="Ranger")
 job.select(1);job.item_selected.emit(1)
 assert(beat.guard.job=="Knight")
 var copy=Draft.new()
 assert(copy.decode(draft.encode()).is_empty() and copy.playtest_problem().is_empty())
 var game=prepare(copy.compile().content)
 var watch=game.at(POST)
 assert(watch.job=="Knight" and watch.weapon=="lance")
 beat.guard.job="Warden"
 assert(copy.decode(draft.encode()).contains("local guard"))
 print("PASS: authored watch classes transfer through JSON and select the actual game class and equipment.")

func verify_map(app,content: Dictionary):
 var game=prepare(content)
 app.game=game;app.make_map();app.show_battle()
 var watch=game.at(POST)
 app.click_tile(POST)
 assert(app.selected.id==watch.id and app.side.has_node("LocalWatchIdentity"))
 assert(app.battle_hint.text.contains("local ally phase"))
 app.end_turn()
 var saved=Rules.new(content)
 assert(app.busy and saved.load_game(app.save_path)=="battle" and saved.phase==game.Watch.TEAM)
 assert(await wait_for_player(app))
 assert(game.turn==2 and game.phase=="player")
 assert(game.pos(watch)!=POST and game.standard_claim(POST)=="unheld")
 assert(saved.load_game(app.save_path)=="battle" and saved.phase=="player" and saved.turn==2)
 app.game=saved;app.make_map();app.show_battle()
 assert(app.unit_nodes.has(watch.id))
 print("PASS: the visible third phase commits before presentation and the next player phase resumes with the same watch positions.")

func wait_for_player(app) -> bool:
 var visited=false
 var deadline=Time.get_ticks_msec()+18000
 while (app.busy or app.screen=="dialogue") and Time.get_ticks_msec()<deadline:
  if app.screen=="dialogue":app.finish_dialogue()
  if app.phase_banner_active:
   if app.game.phase==app.game.Watch.TEAM:visited=true
   else:app.phase_skip=true
  await process_frame
 assert(not app.busy)
 return visited

func verify_interrupted_phase(app,content: Dictionary):
 var game=prepare(content);var tactics=Tactics.new()
 var watch=game.at(POST)
 game.begin_enemy_phase()
 assert(not tactics.apply_plan(game,watch,tactics.plan(game,watch)).is_empty())
 game.trials.flags.status_staves=true
 for enemy in game.living("enemy"):enemy.asleep=true
 var health=unit_named(game,"Upper stair guard").hp
 var seed_after_strike=game.rng.state
 var restored=Rules.new(content)
 assert(restored.import_code(game.export_code("battle"))=="battle")
 app.game=restored
 app.resume_saved_battle()
 assert(await wait_for_player(app))
 assert(restored.phase=="player" and restored.turn==2)
 assert(unit_named(restored,"Upper stair guard").hp==health and restored.rng.state==seed_after_strike)
 print("PASS: resuming an interrupted watch phase preserves the committed attack without rolling it again.")

func run():
 var app=load("res://main.tscn").instantiate();app.settings_path=""
 root.add_child(app);await process_frame
 app.save_path=OS.get_environment("TMPDIR").path_join("poem-local-watch-%d.json"%Time.get_ticks_usec())
 var content=app.roads_between_campaign().content
 verify_rules(content)
 verify_earlier_rules(content)
 verify_fog(content)
 verify_editor(app)
 await verify_map(app,content)
 await verify_interrupted_phase(app,content)
 DirAccess.remove_absolute(app.save_path)
 await Shutdown.dispose(app)
 quit()
