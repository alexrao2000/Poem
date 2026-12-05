extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
const MARA=Vector2i(8,7)
const WATCH=Vector2i(9,7)
const IVO=Vector2i(7,7)
const SEED=3

func _initialize():call_deferred("run")

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 var old_signature=draft.save_signature()
 draft.data.settings.erase("vengeance")
 assert(draft.save_signature()==old_signature)
 draft.data.settings.vengeance=true
 var draft_copy=Draft.new()
 assert(draft_copy.decode(draft.encode()).is_empty() and draft_copy.data.settings.vengeance)
 var app=load("res://main.tscn").instantiate();app.settings_path=""
 app.save_path="/private/tmp/poem-vengeance-%d.json"%Time.get_ticks_usec()
 root.add_child(app);await process_frame
 var edition=app.roads_between_campaign()
 var game=Rules.new(edition.content);app.story=edition.story
 verify_bonus(game)
 verify_exchange_health(game)
 await verify_ui(app,game,"all",false)
 await verify_ui(app,game,"map",false)
 await verify_ui(app,game,"map",true)
 await Shutdown.dispose(app)
 print("PASS: Vengeance uses opening health, shares the preview and hit result, works for enemies and personal skills, and survives saves and recall")
 quit()

func verify_bonus(game):
 assert(Debug.start(game,"mill_vengeance",SEED))
 var mara=game.at(MARA);var watch=game.at(WATCH)
 assert(mara.hp*2==mara.max_hp)
 assert(game.forecast(mara,watch).vengeance==8 and game.forecast(mara,watch).damage==16)
 game.trials.flags.combat_arts=true
 var art=game.forecast(mara,watch,true)
 assert(art.art_cost>0 and not art.has("vengeance"))
 assert(not game.forecast(mara,watch,false,false,false,true).has("vengeance"))
 assert(not game.forecast(watch,mara).has("vengeance"))
 game.trials.flags.pavise=true
 assert(game.forecast(mara,watch).damage==8,"Pavise halves the total after Vengeance.")
 game.trials.flags.pavise=false
 assert(game.heal(game.at(IVO),mara) and mara.hp==44 and not game.forecast(mara,watch).has("vengeance"))
 assert(game.rewind.use(game))
 mara=game.at(MARA);watch=game.at(WATCH)
 var old=game.save_data("battle").duplicate(true);old.trials.flags.erase("vengeance")
 old.rewind.opening.trials.flags.erase("vengeance")
 assert(game.restore_save(old)=="battle" and not game.trials.flags.vengeance)
 mara=game.at(MARA);watch=game.at(WATCH)
 assert(game.forecast(mara,watch).damage==8)
 game.trials.flags.skill_assignment=true
 var veteran=game.roster.filter(func(unit):return unit.id=="mara")[0]
 assert(game.Skills.toggle(game,veteran,"vengeance"))
 game.start_battle()
 var taught=game.living("player").filter(func(unit):return unit.id=="mara")[0]
 taught.hp=1
 assert(game.Skills.vengeance_bonus(game,taught)==8)
 assert(not game.Skills.eligible(game.living("player")[0],"vengeance"))

 assert(Debug.start(game,"mill_vengeance",SEED))
 var barrow=game.living("enemy").filter(func(unit):return unit.name=="Provost Barrow")[0]
 mara=game.at(MARA);watch=game.at(WATCH);watch.hp=0
 barrow.x=WATCH.x;barrow.y=WATCH.y;barrow.hp=1
 game.begin_enemy_phase()
 assert(game.phase=="enemy" and game.forecast(barrow,mara).vengeance==8)
 assert(not game.forecast(mara,barrow).has("vengeance"))
 assert(not game.strike(barrow,mara,{"damage":8,"hit":0,"crit":0,"vengeance":8}).has("vengeance"))

func verify_exchange_health(game):
 assert(Debug.start(game,"mill_vengeance",SEED))
 var mara=game.at(MARA);var watch=game.at(WATCH)
 mara.hp=int(mara.max_hp)/2+1
 assert(game.forecast(mara,watch).followup_hits==1)
 var events=game.combat(mara,watch)
 assert(events.size()==3 and events[1].damage==12 and mara.hp*2<=mara.max_hp)
 assert(events[2].actor==mara.id and not events[2].has("vengeance"),"Taking a counter does not reprice the opening forecast.")
 assert(Debug.start(game,"mill_vengeance",SEED))
 mara=game.at(MARA);watch=game.at(WATCH)
 game.trials.flags.support_strikes=true
 var arden=game.at(Vector2i(7,8))
 mara.x=7;mara.y=7;arden.x=8;arden.y=7
 game.at(IVO).x=5
 var assisted=game.forecast(arden,watch)
 assert(assisted.support.id=="mara")
 var ordinary=game.forecast(mara,watch,false,false,false,false,1,0)
 assert(assisted.support.damage==maxi(1,int(ordinary.damage)/2) and not assisted.support.has("vengeance"))

func verify_ui(app,game,view: String,treated: bool):
 assert(Debug.start(game,"mill_vengeance",SEED))
 app.game=game;app.preferences.values.combat=view;app.preferences.values.auto_end=false
 var mara=game.at(MARA)
 if treated:assert(game.heal(game.at(IVO),mara))
 var watch=game.at(WATCH);var initial_hp=mara.hp
 app.make_map();app.show_battle();app.click_tile(MARA);app.click_tile(WATCH)
 assert(app.target==watch)
 var forecast=app.forecast_panel.records[0]
 assert(forecast.note.text==("Corsair" if treated else "Vengeance +8"))
 app.player_attack()
 var restored=Rules.new(game.content)
 assert(app.busy and restored.load_game(app.save_path)=="battle" and restored.at(MARA).hp==(32 if treated else 26))
 var cue=false;var arena=false
 var deadline=Time.get_ticks_msec()+12000
 while app.busy and Time.get_ticks_msec()<deadline:
  await process_frame
  cue=cue or app.ui.find_children("*","Label",true,false).any(func(label):return label.text.to_upper().begins_with("VENGEANCE ·"))
  arena=arena or app.stage.visible
  if is_instance_valid(app.reward_panel):app.reward_panel.request_continue()
 assert(not app.busy and watch.hp==0 and app.world.visible)
 assert(cue!=treated and arena==(view=="all") and mara.hp==(32 if treated else initial_hp))
 assert(game.rewind.use(game) and game.at(MARA).hp==26 and game.at(WATCH).hp==12)
