extends SceneTree

const Draft=preload("res://scripts/campaign_draft.gd")
const Rules=preload("res://scripts/rules.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Shutdown=preload("res://tests/helpers/game_shutdown.gd")
const IVO=Vector2i(6,12)
const FOLD=Vector2i(7,12)
const WELL=Vector2i(7,10)
const KEEPER=Vector2i(11,9)

func _initialize():call_deferred("run")

func prepare(content: Dictionary):
 var game=Rules.new(content)
 assert(Debug.start(game,"folio_paper_runner",40504))
 return game

func verify_rules(content: Dictionary):
 var game=prepare(content);var ivo=game.at(IVO)
 assert(ivo.id=="ivo" and game.terrain(FOLD)!="#" and game.at(FOLD)==null)
 var seen=game.Fog.sight(game)
 assert(not seen.has(KEEPER) and game.Paper.targets(game,ivo).has(FOLD))
 assert(not game.Paper.fold(game,ivo,KEEPER) and not ivo.acted)
 game.trials.flags.paper_runners=false
 assert(game.Paper.targets(game,ivo).is_empty())
 game.trials.flags.paper_runners=true
 game.trials.flags.status_staves=true;ivo.silenced=true
 assert(game.Paper.targets(game,ivo).is_empty())
 ivo.erase("silenced")
 assert(game.Paper.fold(game,ivo,FOLD) and ivo.acted)
 var runner=game.at(FOLD)
 assert(game.Paper.is_runner(runner) and game.can_act(runner) and game.Fog.standing_sight(game,runner)==2)
 assert(not game.Fog.sight(game).has(KEEPER))
 ivo.acted=false
 assert(game.Paper.targets(game,ivo).is_empty())
 ivo.acted=true
 assert(not game.weapon_ready(runner,game.item_for(runner)) and not game.Fog.raise_lantern(game,runner))
 assert(game.standing_company().size()==4 and game.living("player").size()==5)
 assert(game.move_unit(runner,WELL))
 assert(game.Winch.lower(game,runner,"blotted_line").id=="blotted_line" and runner.acted)
 assert(game.Fog.sight(game).has(KEEPER) and game.terrain(Vector2i(8,10))=="=")
 var restored=Rules.new(content)
 game.trials.flags.paper_runners=false
 assert(restored.import_code(game.export_code("battle"))=="battle")
 assert(restored.Paper.is_runner(restored.at(WELL)) and restored.terrain(Vector2i(8,10))=="=")
 assert(restored.rewind.use(restored) and restored.terrain(Vector2i(8,10))=="~")
 assert(restored.units.all(func(unit):return not restored.Paper.is_runner(unit)))
 game.trials.flags.paper_runners=true
 var guard=game.at(KEEPER)
 guard.x=8;guard.y=10;guard.acted=false;game.phase="enemy"
 guard.pow=20;guard.speed=25
 for attempt in 5:
  game.rng.seed=attempt
  guard.acted=false
  var events=game.combat(guard,runner)
  assert(not events.is_empty())
  if runner.hp==0:break
 assert(runner.hp==0 and not game.DeathDoor.downed(runner))
 assert(game.commit_casualties().is_empty() and not game.Paper.ID in game.lost_ids(true))
 assert(game.trials.losses.is_empty() and game.trials.injuries.is_empty())
 game.phase="player";ivo.acted=false
 assert(game.Paper.targets(game,ivo).is_empty() and game.rewind.reason(game).is_empty())
 assert(restored.import_code(game.export_code("battle"))=="battle")
 for enemy in game.living("enemy"):enemy.hp=0
 assert(game.finish_chapter() and game.units.all(func(unit):return not game.Paper.is_runner(unit)))
 print("PASS: a single fold spends the Warden’s action. The scout paints, serializes, dies without a legacy and disappears on recall or chapter advance.")

func verify_evacuating(content: Dictionary,settings: Dictionary):
 var game=Rules.new(content)
 Draft.prepare_playtest(game,settings,1,40504,0)
 game.trials.flags.paper_runners=true;game.start_battle()
 var ivo=game.standing_company().filter(func(unit):return unit.id=="ivo")[0]
 var options=game.Paper.targets(game,ivo)
 assert(not options.is_empty() and game.Paper.fold(game,ivo,options.keys()[0]))
 var runner=game.at(options.keys()[0])
 var exit=game.Evac.points(game)[0]
 runner.x=exit.x;runner.y=exit.y
 assert(not game.Evac.depart(game,runner))
 runner.x+=1
 for member in game.standing_company():
  member.x=exit.x;member.y=exit.y;member.acted=false
  assert(game.Evac.depart(game,member))
 assert(runner.hp==1 and game.result()=="victory")
 assert(game.finish_chapter() and game.chapter==2)
 assert(game.units.all(func(unit):return not game.Paper.is_runner(unit)))
 print("PASS: the company can leave The Last Margin with a paper runner still on the page.")

func verify_ui(app,content: Dictionary,skip: bool):
 var game=prepare(content)
 app.game=game;app.make_map();app.show_battle()
 app.click_tile(IVO)
 var open=app.side.get_node("OpenPaperRunner")
 open.pressed.emit()
 assert(app.side.get_node("ConfirmPaperRunner").disabled)
 assert(app.battle_hint.text.begins_with("Gold: fold target"))
 app.cancel_scout_staff()
 assert(not app.folding_runner and game.can_act(game.at(IVO)))
 app.side.get_node("OpenPaperRunner").pressed.emit()
 app.click_tile(FOLD)
 var confirm=app.side.get_node("ConfirmPaperRunner")
 assert(not confirm.disabled)
 var wide=app.map_navigation.capture_view()
 confirm.pressed.emit()
 var saved=Rules.new(content)
 assert(app.busy and saved.load_game(app.save_path)=="battle" and saved.Paper.is_runner(saved.at(FOLD)))
 var folded=false
 var emerged=false
 while app.busy:
  await process_frame
  var fold=app.pieces.get_node_or_null("PaperRunnerFold")
  if fold==null:continue
  var runner=app.unit_nodes[game.Paper.ID]
  if fold.get_child(0).get_child(0).rotation.x>1.25 and not runner.visible:
   folded=true
   assert(app.battle_hint.text=="Tab · Skip folding")
   assert(app.camera.size<wide.size)
   if skip:
    var tab=InputEventKey.new();tab.keycode=KEY_TAB;tab.pressed=true
    app._unhandled_input(tab)
  if runner.visible and runner.scale.y>.3 and runner.scale.y<.98:emerged=true
 assert(folded and emerged!=skip)
 assert(not app.pieces.has_node("PaperRunnerFold") and not app.skip_combat)
 assert(app.camera.transform.is_equal_approx(wide.transform) and is_equal_approx(app.camera.size,wide.size))
 var runner=app.unit_nodes[game.Paper.ID]
 assert(runner.visible and runner.scale.is_equal_approx(Vector3.ONE))
 app.click_tile(FOLD)
 assert(app.selected.id==game.Paper.ID and app.side.has_node("WaitPaperRunner"))
 assert(not app.battle_hint.text.contains("heal"))
 assert(not app.side.has_node("SelectedWeapon"))
 app.click_tile(WELL)
 while app.busy:await process_frame
 assert(app.side.get_node("PaintInk_blotted_line").text=="Paint east")
 assert(app.side.get_node("PaintInk_grove_line").text=="Paint north")

func verify_tear(app,content: Dictionary,skip: bool):
 var game=prepare(content)
 assert(game.Paper.fold(game,game.at(IVO),FOLD))
 var keeper=game.at(KEEPER)
 keeper.x=8;keeper.y=12
 game.rng.seed=0
 app.game=game;app.make_map();app.show_battle()
 var check={"contact":false,"drift":false}
 var observe=func():
  var scraps=app.pieces.get_node_or_null("PaperRunnerTear")
  if scraps==null:return
  var scout=app.unit_nodes[game.Paper.ID]
  var left=scraps.get_node("LeftScrap");var right=scraps.get_node("RightScrap")
  if not check.contact:
   check.contact=true
   var saved=Rules.new(content)
   assert(saved.load_game(app.save_path)=="battle" and saved.phase=="enemy")
   assert(saved.units.any(func(unit):return saved.Paper.is_runner(unit) and unit.hp==0))
   assert(not scout.visible and left.material_override.albedo_texture==scout.sprite.texture)
   var height=scout.sprite.get_item_rect().size.y*scout.sprite.pixel_size*scout.sprite.scale.y
   assert(is_equal_approx(left.get_aabb().size.y,height) and is_equal_approx(right.get_aabb().size.y,height))
   if skip:
    var tab=InputEventKey.new();tab.keycode=KEY_TAB;tab.pressed=true
    app._unhandled_input(tab)
  if left.rotation.z>.30 and right.rotation.z<-.30:check.drift=true
 process_frame.connect(observe)
 await app.end_turn()
 process_frame.disconnect(observe)
 assert(check.contact and check.drift!=skip)
 assert(not app.unit_nodes.has(game.Paper.ID) and not app.pieces.has_node("PaperRunnerTear"))
 assert(game.trials.losses.is_empty() and game.trials.injuries.is_empty())

func run():
 var draft=Draft.new();draft.load_binders_folio_template()
 var compiled=draft.compile()
 verify_rules(compiled.content)
 verify_evacuating(compiled.content,compiled.settings)
 var app=load("res://main.tscn").instantiate();app.settings_path=""
 root.add_child(app);await process_frame
 var workspace=OS.get_environment("POEM_PAPER_RUNNER_TEST_WORKSPACE")
 if workspace.is_empty():workspace=OS.get_environment("TMPDIR")
 if workspace.is_empty():workspace="/private/tmp"
 app.save_path=workspace.path_join("poem-paper-runner-regression-%d.json"%Time.get_ticks_usec())
 app.preferences.values.auto_end=false
 await verify_ui(app,compiled.content,false)
 await verify_ui(app,compiled.content,true)
 await verify_tear(app,compiled.content,false)
 await verify_tear(app,compiled.content,true)
 for suffix in ["",".bak",".tmp",".bak.tmp"]:
  if FileAccess.file_exists(app.save_path+suffix):DirAccess.remove_absolute(app.save_path+suffix)
 print("PASS: the fold saves first, stands the scout up through four hinged leaves, and clears its props with or without Tab. The scout can paint the road.")
 print("PASS: the keeper tears the sprite into two drifting pieces after the saved strike. Tab clears both and the company takes no permanent loss.")
 await Shutdown.dispose(app)
 quit()
