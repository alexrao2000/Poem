extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
func _initialize():call_deferred("run")

func won_scales(game):
 game.chapter=18;game.start_battle()
 var allies=game.living("player")
 var goals=game.capture_tiles()
 for i in goals.size():
  allies[i].x=goals[i].x;allies[i].y=goals[i].y
 game.turn=2;game.standard_hold_turn=1
 assert(game.result()=="victory")

func run():
 var app=load("res://main.tscn").instantiate();app.settings_path="";app.save_path="/private/tmp/poem-march-%d.json"%Time.get_ticks_usec()
 root.add_child(app);await process_frame
 var edition=app.roads_between_campaign()
 var draft=Draft.new();draft.load_roads_between_template()
 var copy=Draft.new();assert(copy.decode(draft.encode()).is_empty() and copy.playtest_problem().is_empty())
 var game=Rules.new(edition.content);won_scales(game)
 assert(not game.Forks.offered(game) and not game.finish_chapter(1))
 var ingots=game.Workshop.ingots(game)
 var old=game.save_data("battle").duplicate(true)
 old.campaign_id="2721d8dba425a43038f067a98cc0d208a6524aa47a5b0fdb9b72dd8284adef8e";old.trials.flags.erase("route_choices")
 assert(game.restore_save(old)=="battle" and not game.trials.flags.route_choices)
 assert(game.finish_chapter() and game.chapter==19)
 game.advance_chapter();assert(game.chapter==20 and game.Forks.local_fronts(game).is_empty())
 for road in 2:
  game=Rules.new(edition.content);game.trials.flags.route_choices=true;game.permadeath=true
  won_scales(game)
  assert(not game.finish_chapter() and game.chapter==18)
  game.trials.injuries["oren"]=19
  assert(game.finish_chapter(road) and game.chapter==19+road)
  assert(game.trials.injuries.oren==game.chapter and game.Workshop.ingots(game)==ingots+1)
  var save=JSON.parse_string(JSON.stringify(game.save_data("camp")))
  var resumed=Rules.new(edition.content);assert(resumed.restore_save(save)=="camp")
  var wrong=save.duplicate(true);wrong.story_seen.append(game.Forks.token(18,1-road));assert(not game.valid_save(wrong))
  assert(game.Forks.local_fronts(resumed)==[20-road])
  resumed.trials.flags.route_choices=false;resumed.start_battle()
  if road==0:resumed.living("enemy")[0].hp=0
  else:resumed.turn=resumed.info().turn_limit+1
  assert(resumed.result()=="victory" and resumed.finish_chapter() and resumed.chapter==21)
  assert(resumed.Workshop.ingots(resumed)==ingots+2)
  var stopped=["Lower gate soldiers","West road reserve"][road]
  var heard=Draft.Outcomes.lines(edition.story,21,"opening",resumed.story_seen)
  assert(heard.any(func(line):return ("bridge pin" if road==0 else "lynchpin") in line.text))
  resumed.start_battle()
  assert(not resumed.enemy_waves.any(func(wave):return wave.unit.name==stopped))
  assert(resumed.enemy_waves.any(func(wave):return wave.unit.name==["West road reserve","Lower gate soldiers"][road]))
  var battle=resumed.save_data("battle").duplicate(true)
  assert(game.restore_save(battle)=="battle" and game.Forks.intercepted(game.content.chapters,21,game.story_seen)==stopped)
  var link=copy.data.chapters[18].level.march_fork.roads[road];var key=link.mission
  link.mission="other";assert(not copy.route_link_problem(18).is_empty());link.mission=key
 app.enter_campaign_preview(Rules.new(edition.content),edition.story,app.save_path,"title");app.game.trials.flags.route_choices=true;won_scales(app.game)
 app.show_battle_result("victory")
 var onward=app.ui.find_children("*","Button",true,false).filter(func(button):return button.text=="Continue the chronicle")[0]
 onward.pressed.emit()
 if app.screen=="dialogue":app.finish_dialogue()
 assert(app.screen=="march_fork" and app.ui.find_child("MarchRoad1",true,false).has_focus())
 app.ui.find_child("MarchRoad2",true,false).pressed.emit()
 assert(app.game.chapter==20 and app.game.Forks.local_fronts(app.game)==[19])
 app.show_campaign_route();var chart=app.ui.find_child("CampaignRoute",true,false)
 assert(chart.local_fronts==[19] and "local crews" in chart.markers[19].tooltip_text)
 app.show_campaign_editor("title");var editor=app.campaign_editor
 editor.draft=copy;editor.selected=18;editor.rebuild()
 assert(editor.find_child("EditorMarchFork",true,false).button_pressed)
 var reserve=editor.find_child("EditorMarchReserve1",true,false)
 assert(reserve.get_selected_metadata()=="Lower gate soldiers")
 await preload("helpers/game_shutdown.gd").dispose(app);await process_frame
 print("PASS: both playable roads, direct and two-leg marches, saved choice and recovery, atlas detour, reserve interception and testimony, editor validation and previous release")
 quit()
