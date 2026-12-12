extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Settings=preload("res://scripts/campaign_settings.gd")
const Shutdown=preload("helpers/game_shutdown.gd")

func _initialize():
 call_deferred("run")

func win(game):
 for foe in game.living("enemy"):foe.hp=0
 assert(game.result()=="victory")

func run():
 var game=Rules.new()
 game.new_campaign(true)
 game.trials.flags.camp_experience=true
 game.trials.flags.section_restarts=true
 game.trials.flags.tactical_rewind=true
 game.camp_experience=45
 game.start_battle()
 assert(game.victory_experience()==0 and game.spend_camp_experience("lyra")==0)
 var invalid_recall=game.save_data("battle").duplicate(true)
 invalid_recall.rewind.opening.camp_experience=46
 assert(not game.valid_save(invalid_recall))
 win(game)
 assert(game.victory_experience()==75)
 var resumed=Rules.new()
 assert(resumed.restore_save(game.decode_save_code(game.export_code("battle")))=="battle")
 assert(resumed.camp_experience==45 and resumed.victory_experience()==75)
 assert(resumed.finish_chapter() and resumed.chapter==1 and resumed.camp_experience==120)
 assert(resumed.spend_camp_experience("lyra")==100 and resumed.roster[0].level==2 and resumed.camp_experience==20)
 resumed.start_battle()
 resumed.living("player")[0].hp=0
 assert(resumed.retry_battle() and resumed.chapter==0 and resumed.camp_experience==45 and resumed.roster[0].level==1)

 var draft=Draft.new()
 var signature=draft.save_signature()
 draft.data.settings.erase("camp_experience")
 assert(draft.save_signature()==signature and draft.structural_problem(draft.data).is_empty())
 draft.data.settings.camp_experience=true
 draft.data.chapters[0].level.camp_experience_award=125
 var imported=Draft.new()
 assert(imported.decode(draft.encode()).is_empty())
 var compiled=imported.compile()
 var authored=Rules.new(compiled.content)
 Draft.prepare_playtest(authored,compiled.settings,0,-1,0)
 authored.start_battle()
 win(authored)
 assert(authored.victory_experience()==125)
 authored.camp_experience=280
 assert(authored.victory_experience()==20 and authored.finish_chapter() and authored.camp_experience==300)
 var malformatted=authored.save_data("camp").duplicate(true)
 malformatted.camp_experience=300.5
 assert(not authored.valid_save(malformatted))
 Settings.set_enabled(authored,"camp_experience",false)
 assert(authored.spend_camp_experience("lyra")==0 and authored.camp_experience==300)
 imported.data.chapters[0].level.camp_experience_award=301
 assert(imported.playtest_problem().contains("experience award"))

 var app=load("res://main.tscn").instantiate()
 app.settings_path="";app.save_path="/private/tmp/poem-camp-xp-%d.json"%Time.get_ticks_usec()
 root.add_child(app);await process_frame
 assert(Debug.start(app.game,"camp_experience",42))
 var sera=app.game.roster.filter(func(person):return person.id=="sera")[0]
 var previous_level=int(sera.level)
 app.show_dossier(sera);await process_frame
 var button=app.ui.find_child("SpendCampExperience",true,false)
 assert(button!=null and button.text.contains("30 XP"))
 button.pressed.emit()
 var saved=Rules.new()
 assert(saved.load_game(app.save_path)=="camp" and saved.camp_experience==120)
 assert(saved.roster.filter(func(person):return person.id=="sera")[0].level==previous_level+1)
 assert(app.ui.find_child("SpendCampExperience",true,false).text.contains("100 XP"))
 assert(app.game.spend_camp_experience("unknown")==0)

 assert(Debug.start(app.game,"camp_drills",42))
 sera=app.game.roster.filter(func(person):return person.id=="sera")[0]
 var speed=int(sera.speed);var experience=int(sera.xp);var level=int(sera.level)
 assert(app.game.spend_camp_drill("unknown","speed")==0 and app.game.spend_camp_drill("sera","move")==0)
 app.show_dossier(sera);await process_frame
 var drills=app.ui.find_child("ShowCampDrills",true,false)
 var speed_drill=app.ui.find_child("CampDrill_speed",true,false)
 assert(drills!=null and not speed_drill.is_visible_in_tree())
 drills.pressed.emit();await process_frame
 assert(speed_drill.is_visible_in_tree() and speed_drill.text=="Speed  %d → %d"%[speed,speed+1])
 speed_drill.pressed.emit()
 await process_frame
 var feedback=app.ui.find_child("CampDrillFeedback",true,false)
 assert(feedback!=null and feedback.is_visible_in_tree() and feedback.text=="Sera gained 1 Speed.")
 assert(saved.load_game(app.save_path)=="camp" and saved.camp_experience==75)
 var trained=saved.roster.filter(func(person):return person.id=="sera")[0]
 assert(trained.speed==speed+1 and trained.level==level and trained.xp==experience)
 trained.max_hp=Rules.STAT_CAPS.max_hp-1;trained.hp=100
 assert(saved.camp_drill_gain(trained,"max_hp")==1)
 assert(saved.spend_camp_drill("sera","max_hp")==1 and trained.max_hp==Rules.STAT_CAPS.max_hp and trained.hp==101)
 assert(saved.camp_experience==0 and saved.spend_camp_drill("sera","speed")==0)
 app.game.trials.flags.camp_experience=false
 assert(app.game.spend_camp_drill("sera","speed")==0 and app.game.camp_experience==75)
 app.game.trials.flags.camp_experience=true
 app.game.start_battle()
 assert(app.game.spend_camp_drill("sera","speed")==0 and app.game.camp_experience==75)
 var standard=app.game.objective_position()
 var leader=app.game.living("player")[0]
 leader.x=standard.x;leader.y=standard.y
 win(app.game)
 app.show_battle_result("victory");await process_frame
 assert(app.ui.find_child("CampExperienceAward",true,false).text.contains("75 XP"))
 app.campaign_draft=Draft.new()
 app.show_campaign_editor("title");await process_frame
 var editor=app.campaign_editor
 var tabs=editor.find_child("CampaignEditorTabs",true,false)
 tabs.current_tab=tabs.get_tab_idx_from_control(editor.find_child("Story",true,false))
 await process_frame
 var custom=editor.find_child("EditorCampExperienceOverride",true,false)
 var award=editor.find_child("EditorCampExperienceAward",true,false)
 assert(custom.visible and not award.is_visible_in_tree())
 custom.button_pressed=true
 assert(award.is_visible_in_tree() and award.value==75)
 award.value=45
 assert(editor.draft.data.chapters[0].level.camp_experience_award==45)
 custom.button_pressed=false
 assert(not editor.draft.data.chapters[0].level.has("camp_experience_award"))
 await Shutdown.dispose(app)
 print("PASS: chapter victory rewards, permanent section rollback, authored XP grants, capped stock, legacy saves, and both training options save from the real company record")
 quit()
