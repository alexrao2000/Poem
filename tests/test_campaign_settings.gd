extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Settings=preload("res://scripts/campaign_settings.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
func _initialize():call_deferred("run")
func canonical(data):return JSON.parse_string(JSON.stringify(data))
func press(app,text_value):
 var buttons=app.ui.find_children("*","Button",true,false).filter(func(button):return button.text==text_value)
 assert(buttons.size()==1 and not buttons[0].disabled);buttons[0].pressed.emit()
func skip(app):
 var key=InputEventKey.new();key.keycode=KEY_TAB;key.pressed=true;app._unhandled_input(key)

func finish_presentation(app):
 var deadline=Time.get_ticks_msec()+5000
 while (app.busy or app.screen=="dialogue") and Time.get_ticks_msec()<deadline:
  if app.screen=="dialogue":app.finish_dialogue()
  skip(app);await process_frame
 assert(not app.busy and app.screen!="dialogue")

func verify_campaign_expansion(compiled: Dictionary,previous: Dictionary):
 var editor=Draft.new()
 editor.load_roads_between_template()
 var reopened=Draft.new()
 var problem=reopened.decode(editor.encode())
 assert(problem.is_empty(),problem)
 problem=reopened.playtest_problem()
 assert(problem.is_empty(),problem)
 assert(reopened.compile().content.authoring_signature==compiled.content.authoring_signature)
 assert(compiled.content.section_starts==[0,4,8,13,17,21])
 var prior=Rules.new(previous.content)
 var standard=Rules.new(compiled.content)
 var harder=Rules.new(compiled.content)
 harder.trials.flags.hard_campaign=true
 var terrain=[]
 var objectives=[]
 for index in compiled.content.chapters.size():
  standard.chapter=index;harder.chapter=index
  if index<previous.content.chapters.size():
   prior.chapter=index
   assert(standard.matches_layout_signature(prior.layout_signature()))
   continue
  var chapter=standard.info()
  assert(chapter.map not in terrain and reopened.battle_readiness(index).title=="Ready")
  assert(not compiled.story.chapters[index].opening.is_empty() and not compiled.story.chapters[index].closing.is_empty())
  terrain.append(chapter.map);objectives.append(chapter.objective)
  for game in [standard,harder]:
   game.deployed=game.available().slice(0,6).map(func(unit):return unit.id)
   game.start_battle()
   assert(game.valid_save(canonical(game.save_data("battle"))))
   assert(game.living("enemy").size()+game.enemy_waves.size()==game.enemy_formation().size())
  assert(harder.enemy_formation().size()>standard.enemy_formation().size())
 assert(terrain.size()==13 and Draft.OBJECTIVES.all(func(kind):return kind in objectives))
 assert(harder.info().presentation=="valley_table" and harder.capture_tiles().size()==2)
 var revisits={}
 for site in harder.info().site_scenes:revisits[site.id]=site.get("revisit_chapter",-1)
 assert(revisits=={"pale_lock":19,"quarry_receipt":16,"mill_blockade":22})
 for index in harder.capture_tiles().size():
  var point=harder.capture_tiles()[index]
  var ally=harder.living("player")[index]
  ally.x=point.x;ally.y=point.y
 assert(harder.result()=="")
 harder.begin_enemy_phase()
 assert(harder.living("enemy").any(func(unit):return unit.name=="Capital relief infantry"))
 assert(harder.pending_phase_scenes().any(func(scene):return scene.id=="charter_defense"))
 harder.next_player_turn()
 assert(harder.result()=="victory")
 harder.finish_chapter()
 assert(harder.completed and harder.chapter==25 and harder.valid_save(harder.save_data("ending")))
 print("PASS: 13 new legal battle definitions in five objective types, editable JSON, Hard reserves, timed support and the final two-standard defense")

func verify_prior_ending(compiled: Dictionary,previous: Dictionary,path: String):
 var earlier=Rules.new(previous.content)
 earlier.new_campaign(true);earlier.action_saves=true;earlier.death_door=true
 earlier.trials.flags.section_restarts=true;earlier.trials.flags.reset_pressure=true
 earlier.trials.pressure=2;earlier.chapter=12;earlier.story_seen.append("opening_12")
 earlier.start_battle()
 earlier.at(earlier.objective_position()).hp=0
 earlier.living("player")[0].xp=47
 earlier.finish_chapter()
 assert(earlier.completed and earlier.save_game(path,"ending"))
 var expanded=Rules.new(compiled.content)
 assert(expanded.load_game(path)=="camp" and not expanded.completed and expanded.chapter==13)
 assert(expanded.action_saves and expanded.death_door and expanded.permadeath and expanded.trials.pressure==2)
 assert(expanded.roster[0].xp==47 and "opening_12" in expanded.story_seen and expanded.units.is_empty())
 assert(expanded.trials.checkpoint.chapter==8 and expanded.trials.checkpoint.roster.size()==30)
 assert(expanded.trials.earned_scenes.has("relief_13") and expanded.trials.volunteers.has("recruit_meret"))
 assert(expanded.available().any(func(unit):return unit.id=="recruit_sable"))
 assert(expanded.save_game(path,"camp") and int(expanded.read_saved_data(path).save_sequence)==2)
 assert(Rules.new(compiled.content).load_game(path)=="camp")
 for candidate in [path,path+".bak",path+".tmp"]:DirAccess.remove_absolute(candidate)
 print("PASS: a finished 13-chapter save loads Chapter 14 with its veterans, options, retry pressure, and converted section checkpoint")

func verify_roads_chronicle(app,normal_disk: String):
 app.show_title();await process_frame
 assert(app.ui.find_children("*","Button",true,false).all(func(button):return button.text!="Continue The Roads Between"))
 press(app,"Begin the chronicle")
 var chronicle=app.ui.find_child("ChronicleChoice",true,false)
 assert(chronicle.item_count==3 and chronicle.selected==1 and chronicle.get_item_text(1)=="The Roads Between · 26 chapters")
 app.ui.find_child("Permadeath",true,false).button_pressed=true
 app.ui.find_child("action_saves",true,false).button_pressed=true
 press(app,"Begin the chronicle");await finish_presentation(app)
 assert(app.screen=="camp" and app.game.chapter==0 and app.game.content.chapters.size()==26)
 assert(app.game.permadeath and app.game.action_saves and app.game.run_id.length()==24)
 var path=app.campaign_save_path()
 assert(path==app.save_path+".roads-between" and not FileAccess.file_exists(path))
 press(app,"Deploy company  >");await finish_presentation(app)
 var first=canonical(app.game.save_data("battle"))
 app.show_battle_menu();press(app,"Save and return to title");await process_frame
 assert(app.screen=="title" and FileAccess.get_file_as_string(app.save_path)==normal_disk)
 app.ui.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT);app.ui.size=Vector2(720,640)
 await process_frame;await process_frame
 var variant_button=app.ui.find_children("*","Button",true,false).filter(func(button):return button.text=="Continue The Roads Between")[0]
 assert(Rect2(Vector2.ZERO,app.ui.size).grow(1).encloses(variant_button.get_global_rect()))
 press(app,"Continue The Roads Between");await finish_presentation(app)
 assert(app.screen=="battle" and canonical(app.game.save_data("battle"))==first)

 var old_draft=Draft.new();old_draft.load_poem_template(true)
 # Reconstruct the original thirteen-chapter campaign for its migration fixture.
 for member in old_draft.data.recruits:
  member.erase("family_elder");member.erase("family_note")
 for chapter in old_draft.data.chapters:chapter.level.erase("press_facing")
 var cinderford=old_draft.data.chapters[0]
 cinderford.level.map=["##.f.f.~...h..","##pp##p~.ff...","pppp##p~....f.","ppp+ppp~......","ppppppp=ppppop","ppppppp~......","ppppppp~.f....","##pp##p=pp+p##","##pp##p~.h.f##","f...f..~......"]
 cinderford.level.tactical_brief="Two bridges cross the canal. Oren can hold the main crossing while Sera attacks from behind him; the southern bridge offers a wider approach."
 cinderford.level.enemies=cinderford.level.enemies.slice(0,5)
 cinderford.level.erase("site_scenes");cinderford.erase("outcomes")
 var crossing=old_draft.data.chapters[1]
 crossing.level.map=[".ff..~~.f...f.","...+.~~.......","ppppp==ppp#...",".....~~...#ppp",".....~~.f.ppop",".....~~...#ppp",".....~~.+.p...","..f..==ppp#pp.","...f.~~.......",".....~~.....f."]
 crossing.level.tactical_brief="Choose the northern bridge for speed or the southern approach for cover. Tarin’s magic cuts through the tollhouse knight’s armor. Any ally can seize the marked gate."
 crossing.level.enemies=crossing.level.enemies.slice(0,6)
 crossing.level.erase("site_scenes");crossing.erase("outcomes")
 var greywood=old_draft.data.chapters[2]
 greywood.level.map=["fffffffff..fff","fff..f#ff..fff","fff..f#ff..fff","f.....fff..fff","..+o..........","..............","f.....fff..fff","fff..ff#+..fff","fff..ff#f..fff","fffffffff..fff"]
 greywood.level.tactical_brief="Hold for six enemy phases. Forest slows both sides and reduces incoming damage. Keep the healer near the refuge; attackers approach from the north and south as well as the east."
 greywood.level.enemies=greywood.level.enemies.slice(0,6)
 greywood.level.hard_enemies=[];greywood.level.erase("route_note")
 greywood.level.erase("site_scenes");greywood.erase("outcomes")
 greywood.closing[0].text="Every lantern accounted for. Bram even brought back the broken axle."
 greywood.closing[0].when_absent[0].text="Every lantern accounted for. I wish the road had cost us less."
 var abbey=old_draft.data.chapters[3]
 abbey.level.map=["pfpppppppppppp","pppp##########","pppp#p+#pp#ppp","pppp#ppppppppp","ppppppp#pp#pop","ppppppp#pp#ppp","pppp#ppppppppp","pppp#pp#p+#ppp","pppp##########","pfpfpppppppppp"]
 abbey.level.tactical_brief="The abbey’s side chapels connect through narrow doors. Use both aisles to avoid a queue at the entrance. Defeat Prior Ash; clearing every guard is optional."
 abbey.level.enemies=abbey.level.enemies.slice(0,6)
 abbey.level.erase("site_scenes");abbey.erase("outcomes")
 var kingsroad=old_draft.data.chapters[4]
 kingsroad.level.map=["f..~~~~~~~~...",".f.========...","...=~~~~~~=...","...=ppp#pp=...","...pppppppp.o.","...p+pppppp+..","...pppp#ppp...","...~~~~~~~~...","...~~~~~~~~.ff","...~~~~~~~~..."]
 kingsroad.level.tactical_brief="The broad causeway favors armored units, but the northern maintenance bridge lets riders bypass the central barricade. Seize the eastern standard."
 kingsroad.level.enemies=kingsroad.level.enemies.slice(0,7)
 kingsroad.level.erase("site_scenes");kingsroad.erase("outcomes")
 var harbor=old_draft.data.chapters[5]
 harbor.level.map=["f..ppppppppppp","...ppp###ppppp","..+ppp###ppppp","...pppppppppop","...ppppppppppp","...~=~~~=~~~=~","...~=~~~+~~~=~","...~=~~~=~~~=~",".ff~=~~~=~~~=~","...~=~~~=~~~=~"]
 harbor.level.tactical_brief="Clear the occupation from all three piers. Archers can fire across the narrow water gaps; the warehouse blocks movement but has routes along both sides."
 harbor.level.enemies=harbor.level.enemies.slice(0,7)
 harbor.level.erase("site_scenes");harbor.erase("outcomes")
 var windscar=old_draft.data.chapters[6]
 windscar.level.map=["##############","#####h.hhhhhh#","#####h......h#","#####h.h##h.h#","hhhhhh.h##h.h#",".o.+...h##h.h#","hhhhhhhh##h.h#","##hhhhhhhhh.h#","##h......+..h#","##############"]
 windscar.level.tactical_brief="Hold the western exit for six enemy phases. Hills slow every advance. The two switchback routes meet beside the healing spring; do not let your healer become the front line."
 windscar.level.enemies=windscar.level.enemies.slice(0,8)
 windscar.level.erase("ridges");windscar.level.erase("dispatch");windscar.erase("outcomes")
 var aqueduct=old_draft.data.chapters[7]
 aqueduct.level.map=["~~~~~~~~~~~~~~","~ppp+pppppppp~","~pppppppppppp~","pppp~~~~~~pppp","ppppp#ppppppop","pppppppp#p+ppp","pppp~~~~~~pppp","~~~~~~~~~~~~~~","~~~~~~~~~~~~~~","~~~~~~~~~~~~~~"]
 aqueduct.level.tactical_brief="The upper inspection gallery is longer but offers a healing station. Split the company or use the lower channel as a shielded advance. Petra can anchor either narrow route."
 aqueduct.level.enemies=aqueduct.level.enemies.slice(0,8)
 aqueduct.level.erase("flood");aqueduct.level.erase("site_scenes");aqueduct.erase("outcomes")
 var starfall=old_draft.data.chapters[8]
 starfall.level.map=["pppppp#ppppppp","pp##pp#ppppopp","ppppppppp+pppp","pppppp#ppppppp","###p######p###","pppppp#ppppppp","pppppp#ppppppp","pppp+ppppppppp","pppppp#ppp##pp","pppppp#ppppppp"]
 starfall.level.tactical_brief="Four observatory chambers connect at narrow doors. Choose the northern library or southern instrument hall, then converge on Sen’s telescope chamber."
 starfall.level.enemies=starfall.level.enemies.slice(0,8)
 starfall.level.erase("site_scenes");starfall.erase("outcomes")
 var reddeep=old_draft.data.chapters[9]
 reddeep.level.map=["pppppppppppppp","ppppp~~p+p~ppp","ppp#p~~ppp=ppp","ppp#p==ppp~ppp","ppppp~~p#p~pop","ppppp~~p#p~ppp","pp+pp~~ppp=ppp","ppppp==ppp~p#p","ppppp~~ppp~ppp","pppppppppppppp"]
 reddeep.level.tactical_brief="The furnace channels cannot be crossed except at catwalks. Secure one crossing before opening the next. Clear every guard to free the workers."
 reddeep.level.enemies=reddeep.level.enemies.slice(0,9)
 reddeep.level.erase("site_scenes");reddeep.erase("outcomes")
 var crown=old_draft.data.chapters[10]
 crown.level.map=["pfffpppp#ppppp","pppppfpppppppp","pppppfpp###p#p","pppppppp#ppppp","pppp+pppppppop","pppppppppp+ppp","pppppppp#ppppp","pppppfpp###p#p","pffpfppppppppp","pppppppp#ppppp"]
 crown.level.tactical_brief="The inner wall has a broad central gate and two side breaches. Draw the mobile riders into the courtyard, then advance on the throne standard with healing support."
 crown.level.enemies=crown.level.enemies.slice(0,9)
 crown.erase("outcomes")
 var engine=old_draft.data.chapters[12]
 engine.level.map=["##############","##ppppphpppp##","##ppppppppppp#","ppppp~~~~~pppp","pppp+~~~~~ppop","ppppp~~~~~+ppp","ppppp~~~~~pppp","##ppppppppppp#","##ppppphpppp##","##############"]
 engine.level.tactical_brief="The sealed engine core forces a northern or southern approach. Both routes have armored defenders and ranged support. Break through to Vael; defeating his remaining guards is optional."
 engine.level.enemies=engine.level.enemies.slice(0,10)
 engine.level.erase("site_scenes");engine.erase("outcomes")
 var old_chronicle=old_draft.compile()
 var expanded=app.roads_between_campaign()
 assert(old_chronicle.content.authoring_signature==expanded.content.previous_chronicle.signature)
 verify_campaign_expansion(expanded,old_chronicle)
 verify_prior_ending(expanded,old_chronicle,app.save_path+".old-ending")
 var late=Rules.new(old_chronicle.content)
 late.new_campaign(true);late.action_saves=true;late.chapter=11;late.start_battle()
 var goal=late.objective_position()
 var marshal=late.at(goal);marshal.x=22;marshal.y=3
 var hero=late.living("player").filter(func(unit):return unit.id=="lyra")[0]
 hero.x=22;hero.y=2
 assert(late.reachable(hero).has(goal))
 var near_capital=late.export_code("battle")
 app.show_battle_menu();press(app,"Save and return to title");await process_frame
 press(app,"Transfer a local save");await process_frame
 app.transfer_text.text=near_capital
 press(app,"Import pasted code");await finish_presentation(app)
 assert(app.screen=="battle" and canonical(app.game.save_data("battle"))==canonical(app.game.migrate_chronicle_save(late.decode_save_code(near_capital))))
 assert(app.campaign_save_path()==path)
 assert(app.world.has_node("ValleyChart") and app.game.info().presentation=="valley_table")
 app.click_tile(Vector2i(22,2),"lyra");app.click_tile(goal);await finish_presentation(app)
 if app.screen=="battle":app.wait_action();await finish_presentation(app)
 assert(app.screen=="result" and app.game.result()=="victory")
 press(app,"Continue the chronicle");await finish_presentation(app)
 assert(app.screen=="camp" and app.game.chapter==12 and app.game.info().title=="Dawn Without Kings")
 var after_valley=Rules.new(expanded.content)
 assert(after_valley.load_game(path)=="camp" and after_valley.chapter==12)
 press(app,"Save and return to title");await process_frame
 assert(FileAccess.get_file_as_string(app.save_path)==normal_disk)
 print("PASS: The Roads Between starts and resumes from title, accepts an older battle code, and reaches Chapter 13 after the Valley battle")

func run():
 root.size=Vector2i(1440,900)
 var app=load("res://main.tscn").instantiate();app.settings_path="";app.save_path="/private/tmp/poem-campaign-settings-%d.json"%Time.get_ticks_usec();root.add_child(app);await process_frame
 app.preferences.values.combat="map";app.preferences.values.auto_end=false
 # Title Options seed the proposed new rules, without requiring an existing save.
 app.show_options("title")
 for setting in Settings.SWITCHES:app.ui.find_child(setting.key,true,false).button_pressed=true
 app.show_campaign_rules();await process_frame
 for setting in Settings.SWITCHES:assert(app.ui.find_child(setting.key,true,false).button_pressed)
 var proposed=Settings.snapshot(app.game);var live=canonical(app.game.save_data("battle"));var rng=app.game.rng.state
 for size in [Vector2(1024,640),Vector2(1280,720),Vector2(1440,900)]:
  app.ui.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT);app.ui.size=size;await process_frame;await process_frame
  for setting in Settings.SWITCHES:
   var control=app.ui.find_child(setting.key,true,false);control.button_pressed=false
   var scroll=control.get_parent().get_parent();scroll.ensure_control_visible(control);await process_frame;await process_frame
   assert(scroll.get_global_rect().grow(1).encloses(control.get_global_rect()) and control.size.x>=control.get_minimum_size().x)
   var description=control.get_parent().get_child(control.get_index()+1)
   assert(description.text==setting.text)
  for title in ["Begin the chronicle","Return to title"]:
   var control=app.ui.find_children("*","Button",true,false).filter(func(button):return button.text==title)[0]
   assert(Rect2(Vector2.ZERO,size).grow(1).encloses(control.get_global_rect()))
 assert(Settings.snapshot(app.game)==proposed and canonical(app.game.save_data("battle"))==live and app.game.rng.state==rng,"Creation toggles are a local draft")
 assert(not FileAccess.file_exists(app.save_path))
 press(app,"Return to title");assert(Settings.snapshot(app.game)==proposed and not FileAccess.file_exists(app.save_path))
 app.show_campaign_rules()
 for setting in Settings.SWITCHES:assert(app.ui.find_child(setting.key,true,false).button_pressed,"Cancelled drafts do not overwrite the previous rules")
 var escape=InputEventKey.new();escape.keycode=KEY_ESCAPE;escape.pressed=true;app._unhandled_input(escape)
 assert(app.screen=="title" and Settings.snapshot(app.game)==proposed)
 var profiles=[[]]
 for setting in Settings.SWITCHES:profiles.append([setting.key])
 profiles.append(Settings.SWITCHES.map(func(setting):return setting.key))
 var starts=0
 var runs={}
 for permanent in [false,true]:
  for enabled in profiles:
   app.game.new_campaign(not permanent);app.game.chapter=4;app.game.roster[1].fallen=true;app.game.roster[1].fallen_chapter=1;app.game.trials.pressure=4
   for setting in Settings.SWITCHES:Settings.set_enabled(app.game,setting.key,true)
   app.game.trials.losses={"oren":1};app.game.trials.credits=1;app.game.trials.volunteers=["faye"];app.game.trials.injuries={"sera":5};app.game.trials.purchases=["tempered_sword"]
   app.show_campaign_rules();var previous=canonical(app.game.save_data("camp"));var disk=FileAccess.get_file_as_string(app.save_path) if FileAccess.file_exists(app.save_path) else ""
   app.ui.find_child("ChronicleChoice",true,false).select(0)
   app.ui.find_child("Permadeath",true,false).button_pressed=permanent
   for setting in Settings.SWITCHES:app.ui.find_child(setting.key,true,false).button_pressed=setting.key in enabled
   assert(canonical(app.game.save_data("camp"))==previous)
   assert((FileAccess.get_file_as_string(app.save_path) if FileAccess.file_exists(app.save_path) else "")==disk)
   press(app,"Begin the chronicle");assert(app.screen=="dialogue" and app.game.permadeath==permanent and app.game.chapter==0)
   var run_id=app.game.run_id
   assert(run_id.length()==24 and run_id.is_valid_hex_number() and not runs.has(run_id))
   runs[run_id]=true
   for setting in Settings.SWITCHES:assert(Settings.enabled(app.game,setting.key)==(setting.key in enabled))
   assert(app.game.lost_ids().is_empty() and app.game.trials.pressure==0 and app.game.trials.credits==0 and app.game.trials.volunteers.is_empty() and app.game.trials.injuries.is_empty() and app.game.trials.purchases.is_empty())
   app.finish_dialogue();assert(app.screen=="camp");press(app,"Deploy company  >")
   var deadline=Time.get_ticks_msec()+4000
   while app.busy and Time.get_ticks_msec()<deadline:skip(app);await process_frame
   assert(not app.busy and app.screen=="battle")
   var expected=Rules.new();expected.new_campaign(permanent);expected.story_seen=["opening_0"]
   expected.run_id=run_id
   for setting in Settings.SWITCHES:Settings.set_enabled(expected,setting.key,setting.key in enabled)
   expected.start_battle()
   assert(canonical(app.game.save_data("battle"))==canonical(expected.save_data("battle")),"First deployment uses exactly the chosen rules and fresh campaign consequences")
   var loaded=Rules.new();assert(loaded.load_game(app.save_path)=="battle" and canonical(loaded.save_data("battle"))==canonical(expected.save_data("battle")))
   app.show_options("battle")
   for setting in Settings.SWITCHES:
    var toggle=app.ui.find_child(setting.key,true,false);assert(toggle.button_pressed==(setting.key in enabled))
    toggle.button_pressed=not toggle.button_pressed;assert(Settings.enabled(app.game,setting.key)==toggle.button_pressed)
   starts+=1
 assert(starts==profiles.size()*2)
 # Starting another chronicle inside Debug still writes only the sandbox slot.
 app.show_battle();var original=app.game.save_data("battle").duplicate(true);var saved_original=FileAccess.get_file_as_string(app.save_path)
 app.debug_session.begin(app.game,"battle");app.show_campaign_rules()
 for setting in Settings.SWITCHES:app.ui.find_child(setting.key,true,false).button_pressed=false
 press(app,"Begin the chronicle");app.finish_dialogue();press(app,"Deploy company  >")
 while app.busy:skip(app);await process_frame
 var debug_copy=Rules.new();assert(debug_copy.load_game(app.save_path+".debug")=="battle" and Settings.SWITCHES.all(func(setting):return not Settings.enabled(debug_copy,setting.key)))
 assert(FileAccess.get_file_as_string(app.save_path)==saved_original and app.debug_session.end(app.game)=="battle" and app.game.save_data("battle")==original)
 await verify_roads_chronicle(app,saved_original)
 await Shutdown.dispose(app);await process_frame
 print("PASS: all new-campaign rule combinations, title-option inheritance, draft/cancel/file isolation, three-size reachable choices and fixed actions, exact first deployments/checkpoints, shared live Options and Debug-only new campaigns")
 quit()
