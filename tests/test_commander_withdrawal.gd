extends SceneTree

const Draft=preload("res://scripts/campaign_draft.gd")
const Rules=preload("res://scripts/rules.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Tactics=preload("res://scripts/tactics.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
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
 await verify_field_map(content)
 await verify_departure(content)
 print("PASS: Pell attacks a held exit, escapes a clear stair, and advances either branch’s reserve. Transfer, retry and a required interception preserve the outcome.")
 quit()

func verify_field_map(content: Dictionary):
 var game=prepare(content)
 var app=load("res://main.tscn").instantiate()
 app.settings_path="";app.save_path=""
 root.add_child(app);await process_frame
 app.game=game;app.make_map();app.show_battle()
 if not is_instance_valid(app.field_map):app.toggle_field_map()
 await process_frame
 var chart=app.field_map
 var pell=game.Withdrawal.commander(game)
 assert(chart.withdrawal=={"exit":EXIT,"name":"Records stair","turn":4,"commander":game.pos(pell)})
 assert(chart._get_tooltip(chart.chart_point(Vector2(EXIT),chart.chart_rect())).contains("Hold this square"))
 assert(chart._get_tooltip(chart.chart_point(Vector2(game.pos(pell)),chart.chart_rect())).contains("Records stair"))
 var saved=game.save_data("battle").duplicate(true)
 var zoom=app.camera.size
 chart.tile_pressed.emit(EXIT)
 assert(app.terrain_card.tile==EXIT and app.terrain_card.dialogue.text.contains("From enemy phase 4"))
 assert(game.save_data("battle")==saved and app.camera.size==zoom)
 var sable=game.at(Vector2i(19,0))
 sable.x=EXIT.x;sable.y=EXIT.y
 app.terrain_card.inspect(game,EXIT)
 assert(app.terrain_card.dialogue.text.ends_with("Held by Sable"))

 game.info().fog_enabled=true;game.trials.flags.fog=true;game.trials.flags.fog_walls=false
 var count=0
 for ally in game.living("player"):
  ally.x=2;ally.y=2+count;count+=1
 sable.x=18;sable.y=5
 chart.refresh(game)
 assert(game.Fog.known(game,game.pos(pell)) and not game.Fog.known(game,EXIT))
 assert(chart.withdrawal.is_empty())
 app.terrain_card.inspect(game,EXIT)
 assert(not app.terrain_card.place.text.contains("Records stair") and not app.terrain_card.dialogue.text.contains("From enemy phase"))
 sable.y=0;pell.y=5
 chart.refresh(game)
 assert(not game.Fog.known(game,game.pos(pell)) and game.Fog.known(game,EXIT))
 assert(chart.withdrawal.exit==EXIT and not chart.withdrawal.has("commander"))
 game.units.erase(pell)
 chart.refresh(game)
 assert(chart.withdrawal.is_empty())
 await Shutdown.dispose(app)
 await process_frame
 print("PASS: the field map centers the stair at the current zoom and filters both ends of the withdrawal through fog")

func verify_departure(content: Dictionary):
 var app=load("res://main.tscn").instantiate()
 var workspace=OS.get_environment("POEM_WITHDRAWAL_TEST_WORKSPACE")
 if workspace.is_empty():workspace="/private/tmp"
 var save_path=workspace.path_join("poem-commander-departure-%d.json"%Time.get_ticks_usec())
 app.settings_path="";app.save_path=save_path
 root.add_child(app);await process_frame
 for mode in ["visible","skip","fog"]:
  var game=prepare(content.duplicate(true))
  var pell=game.Withdrawal.commander(game)
  for foe in game.living("enemy"):
   if foe!=pell:foe.hp=0
  if mode=="fog":
   game.info().fog_enabled=true;game.trials.flags.fog=true
   var column=2
   for ally in game.living("player"):
    ally.x=column;ally.y=10;column+=1
   assert(not game.Fog.known(game,EXIT) and not game.Fog.known(game,game.pos(pell)))
  app.game=game;app.make_map();app.show_battle()
  var seen={"animation":false,"outward":false}
  var observe=func():
   var figure=app.unit_nodes.get(pell.id)
   if not is_instance_valid(figure) or not figure.visible or figure.tactical_details_visible:return
   assert(mode!="fog","Unscouted withdrawals leave no visible figure")
   if not seen.animation:
    seen.animation=true
    var checkpoint=game.read_saved_data(save_path)
    assert(game.Withdrawal.token(game.chapter) in checkpoint.story_seen and checkpoint.phase=="enemy")
    assert(checkpoint.units.all(func(unit):return unit.id!=pell.id),"The escape is saved before the sprite leaves")
    if mode=="skip":
     var tab=InputEventKey.new();tab.pressed=true;tab.keycode=KEY_TAB
     app._unhandled_input(tab)
   if figure.position.z<-.15 and figure.player.facing=="north":seen.outward=true
  process_frame.connect(observe)
  await app.end_turn()
  process_frame.disconnect(observe)
  assert(seen.animation==(mode!="fog") and (mode!="visible" or seen.outward),"Withdrawal playback in %s: %s"%[mode,seen])
  assert(game.Withdrawal.escaped(game) and not app.unit_nodes.has(pell.id) and not app.skip_combat)
 await Shutdown.dispose(app)
 for suffix in ["",".bak",".tmp",".bak.tmp"]:
  if FileAccess.file_exists(save_path+suffix):DirAccess.remove_absolute(save_path+suffix)
 await process_frame
 print("PASS: the visible commander walks beyond the exit after the saved withdrawal. Tab skips the step, and fog hides it.")
