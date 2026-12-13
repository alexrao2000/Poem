extends SceneTree
const Draft=preload("res://scripts/campaign_draft.gd")
const Rules=preload("res://scripts/rules.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Commanders=preload("res://scripts/commanders.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
func _initialize():call_deferred("run")
func run():
 var draft=Draft.new();draft.load_roads_between_template()
 var reopened=Draft.new();assert(reopened.decode(draft.encode()).is_empty());assert(reopened.playtest_problem().is_empty(),reopened.playtest_problem())
 var built=reopened.compile()
 var stock_story=JSON.parse_string(FileAccess.get_file_as_string("res://data/story.json"))
 verify_abbey_testimony(Rules.new(),stock_story)
 verify_abbey_testimony(Rules.new(built.content),built.story)
 verify_harbor_exchanges(Rules.new(),stock_story)
 verify_harbor_exchanges(Rules.new(built.content),built.story)
 verify_harbor_receipts(Rules.new(),stock_story)
 verify_harbor_receipts(Rules.new(built.content),built.story)
 verify_windscar_testimony(Rules.new(),stock_story)
 verify_windscar_testimony(Rules.new(built.content),built.story)
 verify_bakehouse_stair(Rules.new(),stock_story,11)
 verify_bakehouse_stair(Rules.new(built.content),built.story,12)
 var game=Rules.new(built.content);game.chapter=13;game.start_battle()
 var site=game.info().site_scenes.filter(func(scene):return scene.id=="ferry_painter")[0]
 var unit=game.living("player")[0];unit.x=site.position[0];unit.y=site.position[1];game.wait_unit(unit)
 var ordinary=Draft.Outcomes.lines(built.story,15,"opening",game.story_seen)
 assert(ordinary[-1].text.contains("bedroll"))
 assert(game.complete_site_scene(site).has("intercepted"))
 assert(Draft.Outcomes.lines(built.story,15,"opening",game.story_seen)[-1].text.contains("chalk"))
 var earlier=game.save_data("battle").duplicate(true)
 var restored=Rules.new(built.content);assert(restored.restore_save(earlier)=="battle")
 assert(Draft.Outcomes.lines(built.story,15,"opening",restored.story_seen)[-1].text.contains("chalk"))
 game.chapter=18;game.trials.flags.courier=true;game.start_battle()
 var courier=game.living("player")[0];var desk=game.objective_position();courier.x=desk.x;courier.y=desk.y
 assert(game.Courier.take_action(game,courier));courier.acted=false
 var end=game.Courier.destination(game);courier.x=end.x;courier.y=end.y;assert(game.Courier.take_action(game,courier))
 game.finish_chapter()
 assert(game.chapter==19 and Draft.Outcomes.lines(built.story,19,"opening",game.story_seen)[-1].text.contains("bolt"))
 verify_promised_bridge(game,reopened)
 verify_beacon_closing(reopened,built)
 verify_opening_signal(reopened)
 var beat=reopened.data.chapters[15].outcomes[0];beat.chapter="council_roads"
 assert(reopened.battle_readiness(15).title=="Needs edits")
 beat.chapter="lowwater";beat.event="not_a_site"
 assert(reopened.battle_readiness(15).title=="Needs edits")
 await verify_epilogues(draft,earlier)
 await verify_consequence_search()
 await verify_field_reports(built)
 print("PASS: actual intercepted reserves and delivered dispatches choose distinct later story scenes, survive resume and chapter advance, and the editor rejects impossible event references")
 quit()

func verify_consequence_search():
 var draft=Draft.new();draft.load_roads_between_template()
 var app=load("res://main.tscn").instantiate();app.settings_path=""
 var viewport=SubViewport.new();viewport.size=Vector2i(720,680);root.add_child(viewport);viewport.add_child(app)
 await process_frame
 var index=draft.index_for("council_roads")
 app.campaign_draft=draft;app.campaign_editor_chapter=index
 app.show_campaign_editor("title")
 var editor=app.campaign_editor
 editor.book.current_tab=editor.book.get_tab_idx_from_control(editor.book.get_node("Story"))
 var encoded=draft.encode()
 var dirty=editor.dirty
 editor.find_child("EditorFindOutcome",true,false).pressed.emit()
 await process_frame
 var dialog=editor.get_node("EditorOutcomeSearchDialog")
 var search=dialog.find_child("EditorOutcomeSearch",true,false)
 var results=dialog.find_child("EditorOutcomeMatches",true,false)
 var authored=draft.data.chapters[index].outcomes
 var ledger=authored.find_custom(func(beat):return beat.has("supply_raid"))
 var ledger_result={"chapter":index,"outcome":ledger}
 assert(search.has_focus() and results.item_count==authored.size())
 search.text_changed.emit("supply raid archive")
 assert(results.item_count==1 and results.get_item_metadata(0)==ledger_result)
 var details=dialog.find_child("EditorOutcomeMatchDetails",true,false)
 assert(details.visible and "Drowned Archive" in details.text and "Supply raid" in details.text)
 search.text_changed.emit("real hours on the door")
 assert(results.item_count==1 and results.get_item_metadata(0)==ledger_result)
 search.text_changed.emit("saffron night fish")
 assert(results.item_count==0 and dialog.get_ok_button().disabled and not details.visible)
 search.text_changed.emit("  Infirmary Ledger Opening  ")
 assert(results.item_count==1 and results.get_item_metadata(0)==ledger_result)
 var controls=editor.book.get_current_tab_control() as ScrollContainer
 var footer=dialog.get_ok_button()
 await process_frame;await process_frame
 assert(details.get_visible_line_count()>=2 and details.get_global_rect().end.y<footer.get_global_rect().position.y)
 search.text_submitted.emit("Infirmary Ledger Opening")
 for frame in 5:await process_frame
 assert(not editor.has_node("EditorOutcomeSearchDialog") and editor.selected==index)
 var rule=editor.find_child("OutcomeSource%d"%ledger,true,false)
 assert(rule.has_focus() and controls.get_global_rect().encloses(rule.get_global_rect()),
  "Focused %s, viewport %s, rule %s, scroll %s"%[rule.has_focus(),controls.get_global_rect(),rule.get_global_rect(),controls.scroll_vertical])
 editor.find_child("EditorFindOutcome",true,false).pressed.emit()
 await process_frame
 dialog=editor.get_node("EditorOutcomeSearchDialog")
 search=dialog.find_child("EditorOutcomeSearch",true,false)
 results=dialog.find_child("EditorOutcomeMatches",true,false)
 var scope=dialog.find_child("EditorOutcomeSearchScope",true,false)
 search.text="ash yard pay";search.text_changed.emit(search.text)
 assert(results.item_count==0 and not scope.button_pressed)
 scope.set_pressed_no_signal(true);scope.toggled.emit(true)
 assert(search.text=="ash yard pay" and results.item_count==2)
 assert("The Last Oath" in results.get_item_text(0) and "Dawn Without Kings" in results.get_item_text(1))
 var engine=draft.index_for("chapter_12")
 var hearing=draft.data.chapters[engine].outcomes.find_custom(func(beat):return beat.event=="ash_yard_pay")
 assert(results.get_item_metadata(1)=={"chapter":engine,"outcome":hearing})
 results.select(1);results.item_selected.emit(1)
 details=dialog.find_child("EditorOutcomeMatchDetails",true,false)
 assert("Dawn Without Kings" in details.text and "The Sun Engine" in details.text and "Reddeep" in details.text)
 await process_frame;await process_frame
 assert(details.get_global_rect().end.y<dialog.get_ok_button().get_global_rect().position.y)
 search.text_submitted.emit(search.text)
 for frame in 5:await process_frame
 rule=editor.find_child("OutcomeSource%d"%hearing,true,false)
 assert(editor.selected==engine and editor.book.get_current_tab_control().name=="Story")
 assert(rule.has_focus() and editor.book.get_current_tab_control().get_global_rect().encloses(rule.get_global_rect()))
 assert(draft.encode()==encoded and editor.dirty==dirty)
 await Shutdown.dispose(app);viewport.queue_free()
 print("PASS: consequence search finds a rule by effect, chapter or dialogue, then can cross chapters from Reddeep’s payroll to the exact hearing rule without editing the draft")

func verify_field_reports(built: Dictionary):
 var game=Rules.new(built.content)
 assert(Debug.start(game,"reddeep_wage_ledger",48102))
 var opening="opening_%d"%game.chapter
 if opening not in game.story_seen:game.story_seen.append(opening)
 var app=load("res://main.tscn").instantiate();app.settings_path=""
 var viewport=SubViewport.new();viewport.size=Vector2i(720,680);root.add_child(viewport);viewport.add_child(app)
 await process_frame
 app.game=game;app.story=built.story;app.show_camp()
 assert(app.screen=="camp")
 var before=game.save_data("camp").duplicate(true)
 app.ui.find_child("OpenFieldReports",true,false).pressed.emit()
 for frame in range(3):await process_frame
 assert(app.screen=="field_reports")
 var title=app.ui.find_child("FieldReportTitle0",true,false)
 var replay=app.ui.find_child("ReplayFieldReport0",true,false)
 var back=app.ui.find_child("FieldReportsReturn",true,false)
 assert(title.text=="Shift’s Pay" and replay.tooltip_text=="Replay the report from Reddeep")
 assert("Gardeners’ walk" in app.ui.find_child("FieldReportApproach0",true,false).text)
 assert(not app.ui.find_child("FieldReportTitle1",true,false))
 var scroll=app.ui.find_child("FieldReportsScroll",true,false)
 assert(scroll.get_global_rect().encloses(replay.get_global_rect()))
 assert(back.get_global_rect().end.y<viewport.size.y)
 replay.pressed.emit()
 assert(app.screen=="dialogue" and "ash-stained wage sheet" in app.dialogue_lines[0].text)
 assert(app.dialogue_lines.size()==3)
 app.finish_dialogue()
 for frame in range(3):await process_frame
 assert(app.screen=="field_reports" and app.ui.find_child("ReplayFieldReport0",true,false).has_focus())
 app.ui.find_child("ReplayChapterBriefing",true,false).pressed.emit()
 assert(app.screen=="dialogue" and app.dialogue_lines==built.story.chapters[game.chapter].opening)
 app.finish_dialogue()
 app.ui.find_child("FieldReportsReturn",true,false).pressed.emit()
 assert(app.screen=="camp" and game.save_data("camp")==before)
 await Shutdown.dispose(app);viewport.queue_free()
 print("PASS: the council replays the earned payroll report and the chapter opening, preserves focus at 720 px, and leaves the campaign intact")

func verify_abbey_testimony(game,story: Dictionary):
 game.chapter=3;game.deployed=["lyra","rook","esme"];game.start_battle()
 var ordinary=game.Outcomes.lines(story,3,"opening",game.story_seen)
 var escorted=game.Outcomes.token(2,"eda_wheel")
 var detained=game.Civilians.taken(2,"eda_wheel")
 game.story_seen.append(escorted)
 var home=game.Outcomes.lines(story,3,"opening",game.story_seen)
 assert(home.size()==ordinary.size()+1 and home[-1].text.contains("bread board") and home[-1].when_absent[0].speaker=="narrator")
 game.story_seen.erase(escorted);game.story_seen.append(detained)
 var waiting=game.Outcomes.lines(story,3,"opening",game.story_seen)
 assert(waiting.size()==ordinary.size()+1 and waiting[-1].text.contains("a bowl with her name"))
 var rook=game.living("player").filter(func(unit):return unit.id=="rook")[0]
 var esme=game.living("player").filter(func(unit):return unit.id=="esme")[0]
 var ash=game.living("enemy").filter(func(unit):return unit.boss)[0]
 var before=game.Outcomes.lines(story,3,"closing",game.story_seen)
 var dressing=Commanders.take_exchange(game,"heal",esme,rook).lines
 assert(dressing[0].unit.id=="esme" and dressing[1].unit.id=="rook" and dressing[0].line.contains("count the beds"))
 assert(Commanders.take_exchange(game,"heal",esme,rook).is_empty())
 assert(game.Outcomes.lines(story,3,"closing",game.story_seen)==before)
 var challenge=Commanders.take_exchange(game,"commander",ash,rook).lines
 assert(challenge[0].unit.id=="rook" and challenge[1].unit.id==ash.id and challenge[0].line.contains("sickroom key"))
 var checkpoint=game.save_data("battle").duplicate(true)
 assert(game.restore_save(checkpoint)=="battle")
 var closing=game.Outcomes.lines(story,3,"closing",game.story_seen)
 assert(closing.size()==before.size()+2 and closing[-2].speaker=="rook" and closing[-2].when_absent[0].speaker=="lyra")
 print("PASS: Eda’s two routes change the Abbey opening, Esme’s first treatment and Rook’s encounter remain distinct, and Rook’s testimony survives reload")

func verify_harbor_exchanges(game,story: Dictionary):
 game.chapter=5;game.deployed=["lyra","mara","dax"];game.start_battle()
 var dax=game.living("player").filter(func(unit):return unit.id=="dax")[0]
 var mara=game.living("player").filter(func(unit):return unit.id=="mara")[0]
 var vale=game.living("enemy").filter(func(unit):return unit.boss)[0]
 var ordinary=game.Outcomes.lines(story,5,"closing",game.story_seen)
 assert(ordinary.any(func(line):return "embassy’s signal" in line.text))
 var ferryman=Commanders.take_exchange(game,"commander",vale,dax).lines
 assert(ferryman[0].unit.id=="dax" and "cut the ferry loose" in ferryman[0].line and ferryman[1].unit.id==vale.id)
 assert(Commanders.take_exchange(game,"commander",dax,vale).is_empty())
 var witnessed=game.Outcomes.lines(story,5,"closing",game.story_seen)
 assert(witnessed.size()==ordinary.size()+1 and witnessed[-1].speaker=="dax" and witnessed[-1].when_absent[0].speaker=="lyra")
 var captain=Commanders.take_exchange(game,"commander",mara,vale).lines
 assert(captain[0].unit.id=="mara" and "crew" in captain[0].line and captain[1].unit.id==vale.id)
 var restored=Rules.new(game.content)
 var saved=game.save_data("battle").duplicate(true)
 assert(restored.restore_save(saved)=="battle")
 var closing=game.Outcomes.lines(story,5,"closing",restored.story_seen)
 assert(closing.size()==ordinary.size()+2 and closing[-1].speaker=="mara" and closing[-1].when_absent[0].speaker=="narrator")
 assert(game.Outcomes.lines(story,6,"opening",restored.story_seen)[0].text.contains("river mouth"))
 print("PASS: Dax and Mara face Admiral Vale separately, each outcome changes the closing, and the embassy signal leads into Windscar")

func verify_harbor_receipts(game,story: Dictionary):
 game.chapter=4
 game.trials.flags.fog=true;game.trials.flags.tactical_rewind=true
 game.start_battle()
 var register=game.info().site_scenes.filter(func(site):return site.id=="toll_register")[0]
 var token=game.site_scene_token(register)
 var visitor=game.living("player")[0]
 var opening_signals=game.Fog.signals_ready_at_deployment(game,game.content.chapters[5])
 assert(opening_signals.is_empty())
 visitor.x=register.position[0];visitor.y=register.position[1];game.wait_unit(visitor)
 assert(game.complete_site_scene(register).intercepted=="Crown relief rider" and token in game.story_seen)
 game.chapter=5;game.start_battle()
 var market=game.info().site_scenes.filter(func(site):return site.id=="market_quay_lamp")[0]
 var bonded=game.info().site_scenes.filter(func(site):return site.id=="bonded_quay_lamp")[0]
 assert(game.Fog.signal_lit(game,market) and not game.Fog.signal_lit(game,bonded))
 var near=Vector2i(int(market.position[0])+2,int(market.position[1]))
 assert(game.Fog.known(game,near))
 var lines=game.Outcomes.lines(story,5,"opening",game.story_seen)
 assert(lines.any(func(line):return line.speaker=="cassian" and "what we owe them" in line.text))
 var fallback=preload("res://scripts/story_survivors.gd").resolve(lines,["cassian","dax"])
 assert(fallback.any(func(line):return line.speaker=="narrator" and "toll receipts" in line.text))
 var previous=game.save_data("battle").duplicate(true)
 assert(game.restore_save(previous)=="battle" and game.Fog.signal_lit(game,market))
 game.story_seen.erase(token)
 game.start_battle()
 assert(game.layout_signature()==previous.layout_signature and not game.Fog.signal_lit(game,market))
 assert(not game.Fog.known(game,near) and not game.Outcomes.lines(story,5,"opening",game.story_seen).any(func(line):return "what we owe them" in line.text))
 assert(Debug.start(game,"harbor_receipt_lamp",31) and token in game.story_seen)
 game.start_battle()
 assert(game.Fog.signal_lit(game,market))
 print("PASS: the Kingsroad receipts open only the market lamp, reveal the first harbor approach, and carry Cassian’s promise through a save")

func verify_windscar_testimony(game,story: Dictionary):
 game.chapter=6;game.deployed=["lyra","una","vela"];game.start_battle()
 var una=game.living("player").filter(func(unit):return unit.id=="una")[0]
 var vela=game.living("player").filter(func(unit):return unit.id=="vela")[0]
 var kest=game.living("enemy").filter(func(unit):return unit.boss)[0]
 var original=game.Outcomes.lines(story,6,"closing",game.story_seen)
 var recall_token=game.Outcomes.token(6,"ravine_recall")
 var lamp=Commanders.take_exchange(game,"commander",vela,kest).lines
 assert(lamp[0].unit.id==vela.id and "second lamp" in lamp[0].line)
 assert(lamp[1].unit.id==kest.id and "sealed from the capital" in lamp[1].line)
 assert(Commanders.take_exchange(game,"commander",kest,vela).is_empty())
 var first_account=game.Outcomes.lines(story,6,"closing",game.story_seen)
 assert(first_account.size()==original.size()+1 and first_account[-1].speaker=="vela")
 var letters=Commanders.take_exchange(game,"commander",kest,una).lines
 assert(letters[0].unit.id==una.id and "safe-conduct letter" in letters[0].line and letters[1].unit.id==kest.id)
 assert(recall_token not in game.story_seen,"A confrontation never spends Kest’s recall")
 var restored=Rules.new(game.content)
 assert(restored.import_code(game.export_code("battle"))=="battle")
 var accounts=restored.Outcomes.lines(story,6,"closing",restored.story_seen)
 assert(accounts.size()==original.size()+2 and accounts[-1].speaker=="una")
 assert(accounts[-2].when_absent[0].speaker=="lyra" and accounts[-1].when_absent[0].speaker=="lyra")
 print("PASS: Vela and Una record separate accounts at Windscar, preserve the recall choice and bring both testimonies through a portable save")

func verify_bakehouse_stair(game,story: Dictionary,engine: int):
 var company=["lyra","ivo","elian","yuna","rhea","oren"]
 game.chapter=10;game.deployed=company;game.start_battle()
 var rhea=game.living("player").filter(func(unit):return unit.id=="rhea")[0]
 var guard=game.living("enemy").filter(func(unit):return unit.boss)[0]
 var token=Commanders.exchange_token(10,"commander","rhea")
 assert(Rules.forward_approaches(game.content.chapters[engine],game.story_seen).is_empty())
 assert("bakehouse stair" in Commanders.take_exchange(game,"commander",rhea,guard).lines[1].line)
 assert(Commanders.take_exchange(game,"commander",guard,rhea).is_empty())
 assert(game.import_code(game.export_code("battle"))=="battle" and token in game.story_seen)
 game.chapter=engine
 assert(Rules.forward_approaches(game.info(),game.story_seen)[0].name=="Bakehouse stair")
 assert(game.set_formation_order(company))
 game.forward_deployment=true;game.forward_approach_token=token
 game.start_battle()
 assert(game.at(Vector2i(1,3)).id=="lyra" and game.at(Vector2i(2,3)).id=="yuna")
 assert(game.at(Vector2i(8,1)).id=="rhea" and game.at(Vector2i(9,1)).id=="oren")
 var vael=game.living("enemy").filter(func(unit):return unit.boss)[0]
 var ordinary=game.Outcomes.lines(story,engine,"closing",game.story_seen)
 assert("your letter" in Commanders.take_exchange(game,"commander",game.at(Vector2i(8,1)),vael).lines[0].line)
 var ending=game.Outcomes.lines(story,engine,"closing",game.story_seen)
 assert(ending.size()==ordinary.size()+2 and "same hand" in ending[-2].text)
 assert(ending[-2].when_absent[0].speaker=="lyra")
 print("PASS: Rhea opens the Bakehouse stair through her first confrontation and the Sun Engine remembers her letter")

func verify_promised_bridge(game,draft):
 game.start_battle()
 var bridge=Vector2i(9,2)
 var player=game.living("player")[0]
 var enemy=game.living("enemy")[0]
 player.x=8;player.y=2;enemy.x=10;enemy.y=2
 assert(game.terrain(bridge)=="=" and game.reachable(player).get(bridge)==1 and game.reachable(enemy).get(bridge)==1)
 player.x=9
 var checkpoint=JSON.parse_string(JSON.stringify(game.save_data("battle")))
 var loaded=Rules.new(game.content)
 assert(loaded.restore_save(checkpoint)=="battle" and loaded.at(bridge).id==player.id and loaded.terrain(bridge)=="=")
 player.x=8
 var promise=game.info().promised_bridges.filter(func(entry):return Vector2i(entry.position[0],entry.position[1])==bridge)[0]
 game.story_seen.erase(promise.token)
 assert(game.terrain(bridge)=="~" and not game.reachable(player).has(bridge) and not game.reachable(enemy).has(bridge))
 assert(game.terrain(Vector2i(9,4))=="=" and game.terrain(Vector2i(9,8))=="=")
 var index=draft.index_for("pale_weir")
 var outcomes=draft.data.chapters[index].outcomes
 var beat=outcomes.filter(func(entry):return entry.chapter=="measures" and entry.get("event","")==game.Outcomes.DISPATCH and entry.has("bridge"))[0]
 var editor=preload("res://scripts/campaign_editor.gd").new()
 editor.draft=draft;editor.selected=index
 var panel=VBoxContainer.new();root.add_child(panel)
 editor.build_outcomes(panel,draft.data.chapters[index])
 var picker=panel.find_child("OutcomeBridge%d"%outcomes.find(beat),true,false)
 var chosen=picker.selected
 assert(chosen>0 and picker.get_item_text(chosen)=="Bridge at (9, 2)")
 picker.select(0);picker.item_selected.emit(0);assert(not beat.has("bridge"))
 picker.select(chosen);picker.item_selected.emit(chosen);assert(draft.route_link_problem(index).is_empty())
 beat.bridge=[5,2];assert(not draft.route_link_problem(index).is_empty())
 beat.bridge=[9,2];beat.seen=false
 var inverse=Rules.new(draft.compile().content);inverse.chapter=index
 assert(inverse.terrain(bridge)=="=")
 inverse.story_seen.append(promise.token);assert(inverse.terrain(bridge)=="~")
 beat.seen=true;editor.free();panel.free()
 print("PASS: a delivered ledger opens the northern crossing for both armies, including mid-crossing saves and editor changes")

func verify_epilogues(draft,earlier):
 var app=load("res://main.tscn").instantiate()
 app.settings_path=""
 app.save_path=Shutdown.fixture_save("epilogue","POEM_OUTCOMES_TEST_WORKSPACE")
 root.add_child(app);await process_frame
 verify_reed_cart_bridge(app,draft)
 verify_commander_fate(app,draft)
 verify_council_layouts(app.roads_between_campaign().content)
 verify_outer_terrace(app.roads_between_campaign().content)
 await verify_ally_talks(app,draft)
 var game=Rules.new(app.roads_between_campaign().content);app.game=game
 earlier.campaign_id="b4de730ae19d8705e3f62726c750902d1c2b6e95dd8cbf4dd1f81db5d5833f79"
 assert(game.restore_save(earlier)=="battle")
 var passages=game.content.epilogue_events
 assert(passages.size()==6 and passages.recruit_sable.token in game.story_seen)
 game.chapter=game.content.chapters.size()-1;game.completed=true;game.trials.read_scenes=game.trials.earned_scenes.duplicate()
 app.show_ending()
 assert(app.ui.find_children("BattlefieldEpilogue_*","Label",true,false).size()==1)
 var pair=game.supports.for_unit("recruit_sable").filter(func(bond):return not bond.get("friendship",false))[0]
 game.supports.state[pair.id]={"rank":3,"points":6,"chapter":20,"earned":0,"turn":4}
 for passage in passages.values():
  if passage.token not in game.story_seen:game.story_seen.append(passage.token)
 app.show_ending()
 assert(app.ui.find_child("PairedEnding_"+pair.id,true,false).text==pair.ending)
 var atlas=app.ui.find_child("ValleyEpilogue",true,false)
 assert(atlas.artwork==preload("res://assets/art/campaign-valley-v1.png"))
 for member in pair.members:
  assert(app.ui.find_child("EpiloguePortrait_"+member,true,false).texture!=null)
 for id in passages:
  assert(app.ui.find_child("BattlefieldEpilogue_"+id,true,false).text==passages[id].living)
 var meret=game.roster.filter(func(person):return person.id=="recruit_meret")[0]
 meret.fallen=true;meret.fallen_chapter=18
 var reserve=game.roster.filter(func(person):return person.id=="recruit_arden")[0]
 reserve.join=game.chapter+1
 app.show_ending()
 assert(app.ui.find_child("PairedEnding_"+pair.id,true,false)==null)
 assert(app.ui.find_child("Ending_recruit_meret",true,false).text.contains("Fell in chapter 19"))
 assert(app.ui.find_child("BattlefieldEpilogue_recruit_meret",true,false).text==passages.recruit_meret.memorial)
 assert(app.ui.find_child("BattlefieldEpilogue_recruit_arden",true,false)==null)
 for width in [720,1280]:
  app.ui.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT);app.ui.size=Vector2(width,720)
  await process_frame;await process_frame
  var scroll=app.ui.find_child("CompanyEpilogues",true,false).get_parent()
  assert(not scroll.get_h_scroll_bar().visible)
  var memorial=app.ui.find_child("Ending_recruit_meret",true,false)
  assert(memorial.get_theme_color("font_color")==preload("res://scripts/interface_skin.gd").INK)
  for body in app.ui.find_children("BattlefieldEpilogue_*","Label",true,false):
   assert(body.get_visible_line_count()==body.get_line_count())
 var editor=preload("res://scripts/campaign_editor.gd").new()
 editor.draft=draft
 var panel=VBoxContainer.new();root.add_child(panel)
 var person=draft.data.recruits.filter(func(member):return member.id=="recruit_meret")[0]
 editor.build_epilogue_event(panel,person)
 var picker=panel.find_child("EpilogueEvent",true,false)
 var survivor=panel.find_child("EpilogueSurvivor",true,false)
 assert(picker.selected>0 and survivor.text==person.epilogue_event.living)
 picker.select(0);picker.item_selected.emit(0)
 assert(not person.has("epilogue_event") and not survivor.is_visible_in_tree())
 picker.select(1);picker.item_selected.emit(1)
 assert(survivor.is_visible_in_tree() and not draft.company_problem().is_empty())
 survivor.text="The ferryman kept a seat for Meret.";survivor.text_changed.emit()
 assert(draft.company_problem().is_empty())
 person.epilogue_event.event="missing_event";assert(not draft.company_problem().is_empty())
 draft.remove_chapter(draft.index_for(person.epilogue_event.chapter))
 assert(not person.has("epilogue_event"))
 editor.free();panel.free()
 await Shutdown.dispose(app)
 print("PASS: all six battlefield passages, memorial and paired credits, saved event migration, editor controls and chapter removal")

func verify_beacon_closing(draft,built: Dictionary):
 var index=draft.index_for("beacon")
 var survivors=preload("res://scripts/story_survivors.gd")
 for lit in [false,true]:
  var game=Rules.new(built.content)
  Draft.prepare_playtest(game,built.settings,index,804,0)
  game.permadeath=true;game.trials.flags.fog=true
  game.start_battle()
  if lit:
   var visitor=game.living("player")[0]
   for site in game.Fog.relay_sites(game.info()):
    game.record_site_scene(site,visitor)
  else:game.turn=int(game.info().turn_limit)+1
  assert(game.result()=="victory" and game.Fog.relay_ready(game)==lit and game.finish_chapter())
  var lines=Draft.Outcomes.lines(built.story,index,"closing",game.story_seen)
  assert(lines.any(func(line):return "all three points of light" in line.text)==lit)
  assert(lines.any(func(line):return "tore a flour sack" in line.text)!=lit)
  if not lit:
   var resolved=survivors.resolve(lines,["recruit_tem"])
   assert(resolved.any(func(line):return line.speaker=="lyra" and "kitchen lantern" in line.text))
 print("PASS: West Beacon’s completed and incomplete relay choose different closing scenes, including a fallback for a fallen Tem")

func verify_opening_signal(draft):
 var index=draft.index_for("beacon")
 var chapter=draft.data.chapters[index]
 var beat=chapter.outcomes.filter(func(entry):return entry.event=="feeder_gauge_house")[0]
 var editor=preload("res://scripts/campaign_editor.gd").new()
 editor.draft=draft;editor.selected=index
 var panel=VBoxContainer.new();root.add_child(panel)
 editor.build_outcomes(panel,chapter)
 var picker=panel.find_child("OutcomeSignal%d"%chapter.outcomes.find(beat),true,false)
 assert(picker.get_item_metadata(picker.selected)=="charcoal_lamp")
 picker.select(0);picker.item_selected.emit(0)
 assert(not beat.has("signal"))
 picker.select(1);picker.item_selected.emit(1)
 assert(beat.signal=="ladder_lamp" and draft.route_link_problem(index).is_empty())
 var duplicate=chapter.outcomes[0].duplicate(true)
 duplicate.signal=beat.signal
 chapter.outcomes.append(duplicate)
 assert(draft.route_link_problem(index).contains("one lighting condition"))
 chapter.outcomes.pop_back()
 beat.signal="hooded_lamp"
 assert(draft.route_link_problem(index).contains("no other tile effects"))
 beat.signal="charcoal_lamp";beat.seen=false
 var compiled=draft.compile()
 var game=Rules.new(compiled.content)
 Draft.prepare_playtest(game,compiled.settings,index,720,0)
 game.trials.flags.fog=true;game.start_battle()
 var lamp=game.Fog.relay_sites(game.info()).filter(func(site):return site.id=="charcoal_lamp")[0]
 assert(game.Fog.signal_lit(game,lamp))
 game.story_seen.append(game.Outcomes.token(index-1,beat.event));game.start_battle()
 assert(not game.Fog.signal_lit(game,lamp))
 beat.seen=true
 editor.free();panel.free()
 print("PASS: the campaign editor can assign, remove or invert an opening relay and rejects missing or duplicate assignments")

func verify_ally_talks(app,draft):
 var edition=app.roads_between_campaign()
 var cases=[["quay","measures","return_manifest","passengers’ names"],
  ["mill","steps","watch_signature","person left waiting outside"]]
 for row in cases:
  var battle=draft.index_for(row[0]);var later=draft.index_for(row[1])
  var game=Rules.new(edition.content)
  Draft.prepare_playtest(game,edition.settings,battle,222,0)
  var talk=game.info().ally_talks[0]
  game.deployed=["lyra"]+talk.members;game.start_battle()
  var allies=game.living("player");var speaker=allies.filter(func(unit):return unit.id==talk.members[1])[0]
  var listener=allies.filter(func(unit):return unit.id==talk.members[0])[0]
  var origin=game.pos(speaker)
  var near=[Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN].map(func(offset):return origin+offset).filter(
   func(tile):return game.terrain_profile(tile).move>0 and game.at(tile)==null)[0]
  listener.x=near.x;listener.y=near.y
  assert(game.Parley.speak(game,speaker,row[2]).is_empty())
  assert(not Draft.Outcomes.lines(edition.story,later,"opening",game.story_seen).any(func(line):return row[3] in line.text))
  game.trials.flags.field_talks=true
  assert(game.Parley.speak(game,speaker,row[2])==talk.lines and speaker.acted and not listener.acted)
  assert(game.Parley.speak(game,listener,row[2]).is_empty())
  assert(Draft.Outcomes.lines(edition.story,later,"opening",game.story_seen).any(func(line):return row[3] in line.text))
 var game=Rules.new(edition.content);app.game=game;app.story=edition.story
 assert(Debug.start(game,"scribe_stretcher_plank",Rules.DEFAULT_COMBAT_SEED))
 var talk=game.Parley.ally_talks(game)[0]
 var speaker=talk.first;var listener=talk.second
 assert(game.distance(speaker,listener)==1 and not speaker.acted and not listener.acted)
 var millyard=draft.index_for("mill");var crossing=Vector2i(23,6)
 assert(game.field_terrain(edition.content.chapters[millyard],crossing,millyard,game.story_seen)=="~")
 var prior=game.save_data("battle").duplicate(true)
 prior.campaign_id="964281170413d282ae1a35c1ca296ba35f0beeb2bb12a74224e42abc63bcf418"
 assert(Rules.new(edition.content).restore_save(prior)=="battle")
 var stage=game.pos(listener)
 listener.x-=2;assert(game.Parley.speak(game,speaker,talk.scene.id).is_empty());listener.x=stage.x
 game.trials.flags.status_staves=true;game.Conditions.apply(listener,"Sleep")
 assert(game.Parley.speak(game,speaker,talk.scene.id).is_empty());game.Conditions.clear(listener)
 app.make_map();app.show_battle();await process_frame
 assert(app.ui.find_child("FindAllyTalk",true,false)!=null)
 var key=InputEventKey.new();key.pressed=true;key.keycode=KEY_H;app._input(key)
 assert(app.cursor_tile in [game.pos(speaker),game.pos(listener)] and not speaker.acted)
 app.click_tile(game.pos(speaker));await process_frame
 var command=app.ui.find_child("AllyTalk_stretcher_plank",true,false)
 assert(command!=null and command.text=="Talk to Linnet")
 var seed_state=game.rng.state
 command.pressed.emit()
 var token=game.Parley.ally_talk_token(game.chapter,talk.scene.id)
 assert(app.screen=="dialogue" and app.dialogue_lines==talk.scene.lines and token in game.story_seen)
 assert(speaker.acted and not listener.acted and game.rng.state==seed_state)
 var loaded=Rules.new(edition.content)
 assert(loaded.load_game(app.campaign_save_path())=="battle" and token in loaded.story_seen)
 app.finish_dialogue();assert(app.screen=="battle" and not app.busy)
 assert(game.Parley.ally_talks(game).is_empty() and loaded.rewind.use(loaded) and token not in loaded.story_seen)
 game.begin_enemy_phase();game.next_player_turn();assert(game.finish_chapter() and game.chapter==millyard)
 assert(game.terrain(crossing)=="=" and app.chapter_dialogue(millyard,"opening").any(func(line):return "sled beam" in line.text))
 assert(loaded.field_terrain(edition.content.chapters[millyard],crossing,millyard,loaded.story_seen)=="~")
 var editor=preload("res://scripts/campaign_editor.gd").new();editor.draft=draft
 var panel=VBoxContainer.new();root.add_child(panel)
 var level=draft.data.chapters[draft.index_for("witness")].level
 editor.build_ally_dialogue(panel,level,func():pass)
 var picker=panel.find_child("EditorAllyTalk_0_0",true,false)
 assert(picker.get_item_text(picker.selected)=="Meret")
 panel.find_child("EditorAddAllyTalk",true,false).pressed.emit()
 assert(level.ally_talks.size()==2 and panel.find_child("EditorAllyTalkLines_1",true,false)!=null)
 var repeated=level.ally_talks[0].duplicate(true);repeated.id="second_pass"
 repeated.members.reverse();level.ally_talks.append(repeated)
 assert("one battlefield conversation" in draft.playtest_problem())
 level.ally_talks.resize(1);editor.free();panel.free()
 print("PASS: all six Charter allies can talk, only the speaker spends an action, saves and recall record it, and the editor and Mill Gate use the completed conversation")

func verify_council_layouts(content: Dictionary):
 var signatures=["794ae2b1622076fd1f9ba45281c91f87b3ff30ae8713904e5637b42369154fc6","c648b1d5fe6a947427bbb1a6c0b99db2296fe580bfc7b80d8c1f599bd7dad730"]
 var chapter: int=content.battle_revisions[signatures[0]].chapter
 var resumed=Rules.new(content);resumed.chapter=chapter;resumed.start_battle()
 var current=resumed.save_data("battle").duplicate(true)
 for release in signatures.size():
  var size=Vector2i(24,16) if release==0 else Vector2i(30,20)
  var standards=[Vector2i(21,1),Vector2i(11,4)] if release==0 else [Vector2i(26,2),Vector2i(14,5)]
  verify_council_release(content,resumed,current,signatures[release],size,standards)
 print("PASS: active Standard and Hard finale saves keep the 24 × 16 and 30 × 20 charts, units, reserves, warrant and rewind through the 42 × 28 update")

func verify_council_release(content: Dictionary,resumed,current: Dictionary,signature: String,size: Vector2i,standards: Array):
 var revision=content.battle_revisions[signature]
 var chapter: int=revision.chapter
 var previous=content.duplicate(true)
 previous.erase("battle_revisions")
 previous.authoring_signature="560eabf29a791d9d1d725131337b7a4d2aa28a0e68d0c3ddbc7cc3a7ed1ad097" if size.x==24 else "84c889c0565d89f3c733106cd64b7b3340a8f3032ff5e190ff4a6b27ffbff067"
 previous.chapters[chapter].merge(revision.fields,true)
 for field in revision.get("remove",[]):previous.chapters[chapter].erase(field)
 for hard in [false,true]:
  var old=Rules.new(previous);old.chapter=chapter;old.trials.flags.hard_campaign=hard
  if size.x==30:old.story_seen.append(Draft.Outcomes.token(chapter-1,"counterproof_box"))
  old.trials.flags.tactical_rewind=true;old.start_battle()
  assert(old.layout_signature()==signature)
  var site=old.available_site_scenes().filter(func(scene):return scene.id=="quarry_receipt")[0]
  var lyra: Dictionary=old.living("player")[0];lyra.x=site.position[0];lyra.y=site.position[1]
  assert(old.wait_unit(lyra) and old.complete_site_scene(site).intercepted=="Ash road reserve")
  var saved=old.save_data("battle").duplicate(true)
  assert(resumed.valid_save(saved) and resumed.board_size()==Vector2i(42,28))
  assert(resumed.restore_save(saved)=="battle" and resumed.board_size()==size)
  assert(resumed.capture_tiles()==standards and resumed.at(old.pos(lyra)).id==lyra.id)
  if size.x==30:
   assert(resumed.terrain(Vector2i(18,13))=="=" and resumed.info().promised_bridges==old.info().promised_bridges)
  assert(resumed.enemy_waves==saved.enemy_waves and resumed.rng.state==int(saved.rng) and resumed.story_seen==old.story_seen)
  assert(resumed.rewind.opening.layout_signature==signature)
  assert(resumed.valid_save(current) and resumed.board_size()==size)
  var reopened=Rules.new(content)
  assert(reopened.import_code(resumed.export_code("battle"))=="battle" and reopened.board_size()==size)
  assert(resumed.restore_save(current)=="battle" and resumed.board_size()==Vector2i(42,28))

func verify_outer_terrace(content: Dictionary):
 var game=Rules.new(content);game.chapter=25;game.start_battle()
 var watch=game.living("enemy").filter(func(unit):return unit.name=="Terrace watch")[0]
 var painter=preload("res://scripts/scenery.gd").new();painter.batching_enabled=false
 var untouched=game.save_data("battle").duplicate(true)
 for direction in [-1.0,1.0]:
  var context=painter.combat_context(game,{"x":35,"y":8},watch,direction)
  assert(context.environment=="castle" and context.field_setting=="charter_steps")
  assert(context.council.outer_side==-direction,"The council portico stays on its atlas side of the exchange")
  var arena=Node3D.new();root.add_child(arena)
  painter.battle_landscape(arena,Vector3.ZERO,context)
  var outer=arena.get_node("CouncilOuterTerrace")
  assert(outer.has_node("OuterTerraceWatchTower") and outer.has_node("CouncilPortico"))
  assert(outer.find_children("CouncilStair*","MeshInstance3D",false,false).size()==8)
  assert(outer.find_children("ArenaRidge*","MeshInstance3D",false,false).size()==3)
  assert(outer.get_node("CouncilPortico").position.x*direction<0.0)
  arena.free()
 var steps=painter.combat_context(game,{"x":33,"y":7},{"x":34,"y":7})
 assert(steps.field_setting=="charter_steps" and not steps.council.has("outer_side"))
 var plain=painter.combat_context(game,{"x":1,"y":25},{"x":2,"y":25})
 assert(plain.field_setting=="standard" and game.save_data("battle")==untouched)
 print("PASS: the outer terrace follows Charter Steps for three-tile shots in both facings, preserves the exact landmark arena and leaves campaign state unchanged")

func verify_reed_cart_bridge(app,draft):
 var compiled=app.roads_between_campaign()
 var archive=draft.index_for("archive");var finale=draft.index_for("council_roads")
 var deck=[Vector2i(12,18),Vector2i(12,19)]
 var source=Vector2i(12,20);var north_bank=Vector2i(12,17)
 var game=Rules.new(compiled.content)
 Draft.prepare_playtest(game,compiled.settings,archive,17329,0)
 game.start_battle()
 var proof=game.info().site_scenes.filter(func(site):return site.id=="plate_proof")[0]
 var reader=game.living("player").filter(func(unit):return unit.id=="lyra")[0]
 reader.x=12;reader.y=18
 assert(game.wait_unit(reader) and game.pending_site_scenes().has(proof))
 assert(game.site_scene_lines(proof)==proof.lines)
 var token=game.site_scene_token(proof)
 game.complete_site_scene(proof)
 assert(token in game.story_seen)
 for foe in game.living("enemy"):
  if foe.get("boss",false) or foe.get("co_commander",false):foe.hp=0
 assert(game.result()=="victory" and game.finish_chapter() and game.chapter==finale)
 game.start_battle()
 var scout=game.living("player").filter(func(unit):return unit.id=="lyra")[0]
 scout.x=source.x;scout.y=source.y
 var riders=game.living("enemy")[0]
 riders.x=north_bank.x;riders.y=north_bank.y
 assert(game.reachable(scout,{},25)[north_bank]==3 and game.reachable(riders,{},25)[source]==3)
 assert(deck.all(func(tile):return game.terrain(tile)=="="))
 assert(Draft.Outcomes.lines(compiled.story,finale,"opening",game.story_seen).any(func(line):return "beam sockets" in line.text))
 var earlier=game.save_data("battle").duplicate(true)
 earlier.campaign_id="0da16bc7c7f05c8ba00bc5dd6386252328556344932f03557705e24e914389af"
 var restored=Rules.new(compiled.content)
 assert(restored.restore_save(earlier)=="battle" and restored.at(source).id==scout.id)
 assert(deck.all(func(tile):return restored.terrain(tile)=="="))
 scout.y=19
 assert(restored.import_code(game.export_code("battle"))=="battle" and restored.at(deck[1]).id==scout.id)
 assert(deck.all(func(tile):return restored.terrain(tile)=="="))
 game.story_seen.erase(token);scout.y=source.y
 assert(deck.all(func(tile):return game.terrain(tile)=="~"))
 assert(game.reachable(scout,{},25)[north_bank]==15)
 assert(not Draft.Outcomes.lines(compiled.story,finale,"opening",game.story_seen).any(func(line):return "beam sockets" in line.text))
 var chapter=draft.data.chapters[finale]
 var index=chapter.outcomes.find_custom(func(beat):return beat.event=="plate_proof")
 var crossing=chapter.outcomes[index]
 var editor=preload("res://scripts/campaign_editor.gd").new()
 editor.draft=draft;editor.selected=finale
 var panel=VBoxContainer.new();root.add_child(panel)
 editor.build_outcomes(panel,chapter)
 var picker=panel.find_child("OutcomeBridge"+str(index),true,false)
 var selected=picker.selected
 assert(selected>0 and picker.get_item_text(selected)=="Bridge from (12, 18) to (12, 19)")
 picker.item_selected.emit(0);assert(not crossing.has("bridge"))
 picker.item_selected.emit(selected);assert(draft.route_link_problem(finale).is_empty())
 crossing.bridge=[[12,18],[13,19]]
 assert(draft.route_link_problem(finale).contains("continuous bridge"))
 crossing.bridge=[[12,18],[12,19]]
 editor.free();panel.free()
 verify_tem_plate(compiled,finale,deck)
 print("PASS: reading the copper proof opens both Reed bridge tiles, cuts the approach from 15 to 3 movement, and works after editor transfer and an earlier save")

func verify_tem_plate(compiled: Dictionary,finale: int,deck: Array):
 var game=Rules.new(compiled.content)
 assert(Debug.start(game,"archive_plate_vault",17329))
 var tem=game.living("player").filter(func(unit):return unit.id=="recruit_tem")[0]
 tem.x=12;tem.y=18
 game.trials.flags.tactical_rewind=true
 game.rewind.begin_phase(game)
 var older=game.save_data("battle")
 var signature="db2478f0d8d5e146d2de43c9ef80a7cc4de3ea6ed3829a83582d4697fda0d1e2"
 older.campaign_id=signature
 older.rewind.opening.campaign_id=signature
 var restored=Rules.new(compiled.content)
 assert(restored.restore_save(older)=="battle" and restored.at(Vector2i(12,18)).id==tem.id)
 assert(restored.rewind.opening.campaign_id==compiled.content.authoring_signature)
 var proof=restored.site_events_at(Vector2i(12,18))[0]
 assert(restored.wait_unit(restored.at(Vector2i(12,18))) and restored.pending_site_scenes().has(proof))
 var lines=restored.site_scene_lines(proof)
 assert(lines==proof.personal_visit.lines and lines[1].speaker==tem.id and "signal tower" in lines[1].text)
 restored.complete_site_scene(proof)
 var council=Rules.new(compiled.content)
 council.chapter=finale;council.story_seen=restored.story_seen.duplicate();council.start_battle()
 assert(deck.all(func(tile):return council.terrain(tile)=="="))
 assert(restored.rewind.use(restored) and not restored.site_scene_seen(proof))
 print("PASS: Tem’s survey scene opens the same war-table bridge and recalls from an earlier campaign save")

func verify_commander_fate(app,draft):
 var compiled=app.roads_between_campaign()
 app.story=compiled.story
 var finale=draft.index_for("council_roads")
 var outcome_ids=Draft.Outcomes.COMMANDER_EVENTS
 var survived=Draft.Outcomes.token(finale,outcome_ids[0])
 var fallen=Draft.Outcomes.token(finale,outcome_ids[1])
 var editor=preload("res://scripts/campaign_editor.gd").new()
 editor.draft=draft;editor.selected=finale
 var panel=VBoxContainer.new();root.add_child(panel)
 var chapter=draft.data.chapters[finale]
 editor.build_outcomes(panel,chapter)
 for event in outcome_ids:
  var index=chapter.outcomes.find_custom(func(beat):return beat.event==event)
  var picker=panel.find_child("OutcomeSource"+str(index),true,false)
  assert(picker.selected>0 and picker.get_item_text(picker.selected).contains("Commander"))
 editor.free();panel.free()
 for commander_lives in [true,false]:
  var game=Rules.new(compiled.content);game.chapter=finale;game.start_battle()
  app.game=game
  var vey=game.living("enemy")[0]
  var guards=game.living("player")
  var standards=game.capture_tiles()
  var hazards=game.occupied_tiles()
  for tile in preload("res://scripts/tactics.gd").new().threatened_tiles(game,vey):hazards[tile]=vey
  var ridge_route=game.reachable(guards[0],hazards,100)
  assert(standards.all(func(tile):return ridge_route.has(tile)),"Both standards are reachable outside Vey’s javelin range")
  for i in standards.size():
   guards[i].x=standards[i].x;guards[i].y=standards[i].y
  if not commander_lives:vey.hp=0
  assert(Draft.Outcomes.commander_victory_token(game).is_empty())
  game.begin_enemy_phase()
  assert(game.result().is_empty() and Draft.Outcomes.commander_victory_token(game).is_empty())
  game.next_player_turn()
  assert(game.result()=="victory")
  var suspended=game.save_data("battle").duplicate(true)
  suspended.campaign_id="118a4cb200428acc472831b059ffb1230caa4242e2d913a53208b1e4c3d184c8"
  var resumed=Rules.new(compiled.content)
  assert(resumed.restore_save(suspended)=="battle" and resumed.result()=="victory")
  app.game=resumed
  var lines=app.chapter_dialogue(finale,"closing")
  assert(lines.any(func(line):return line.text.contains("comes to the table bareheaded"))==commander_lives)
  assert(lines.any(func(line):return line.text.contains("chair stays empty"))!=commander_lives)
  assert(survived not in resumed.story_seen and fallen not in resumed.story_seen,"Reading the outcome leaves the save unchanged")
  assert(resumed.finish_chapter() and resumed.completed)
  var completed=Rules.new(compiled.content)
  assert(completed.restore_save(resumed.save_data("camp"))=="camp")
  assert((survived in completed.story_seen)==commander_lives and (fallen in completed.story_seen)!=commander_lives)
  var conflicting=completed.save_data("camp").duplicate(true)
  conflicting.story_seen.append(fallen if commander_lives else survived)
  assert(not completed.valid_save(conflicting))
 print("PASS: a route past Vey’s javelins, both standards held through the enemy phase, distinct commander endings, old save migration and editor links")
