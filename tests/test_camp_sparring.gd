extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Settings=preload("res://scripts/campaign_settings.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Shutdown=preload("helpers/game_shutdown.gd")

func _initialize():call_deferred("run")

func run():
 var game=Rules.new();var lyra=game.roster[0]
 assert(game.Sparring.prepare(game,lyra,false).is_empty())
 Settings.set_enabled(game,"camp_sparring",true)
 assert(game.Sparring.prepare(game,lyra,true).is_empty())
 Settings.set_enabled(game,"forging",true)
 game.chapter=9;game.permadeath=true;game.death_door=true;game.action_saves=true
 var before=game.save_data("camp").duplicate(true)
 var weapons=[]
 for unit in game.available():
  if unit.weapon=="staff":
   assert(not game.Sparring.available(game,unit));continue
  if unit.weapon in weapons:continue
  weapons.append(unit.weapon)
  for wager in [false,true]:
   var bout=game.Sparring.prepare(game,unit,wager)
   assert(bout.ring.can_attack(bout.pupil,bout.opponent) and bout.ring.can_attack(bout.opponent,bout.pupil))
   assert(bout.pupil.item==game.DEFAULT_ITEMS[unit.weapon] and bout.pupil.hp==unit.max_hp)
 assert(weapons.size()==5 and game.save_data("camp")==before)
 assert(game.Sparring.receipt_ingots({"wager":true,"result":"win"})==1)
 assert(game.Sparring.receipt_ingots({"wager":true,"result":"draw"})==0)
 assert(game.Sparring.receipt_ingots({"wager":true,"result":"loss"})==-1)
 var copy=Rules.new();assert(copy.restore_save(before)=="camp")
 var start_stock=game.Workshop.ingots(game)
 var match=game.Sparring.finish(game,lyra,true)
 assert(not match.is_empty() and game.Sparring.finish(game,lyra,false).is_empty())
 assert(match.events==copy.Sparring.finish(copy,copy.roster[0],true).events)
 assert(game.Workshop.ingots(game)==start_stock+match.ingots and game.rng.state==int(before.rng))
 assert(game.trials.losses.is_empty() and lyra.hp==before.roster[0].hp and game.units.is_empty())
 assert(lyra.xp==match.xp and lyra.item==before.roster[0].item and game.sparring_receipts.size()==1)
 var saved=game.save_data("camp").duplicate(true)
 assert(copy.restore_save(JSON.parse_string(JSON.stringify(saved)))=="camp" and copy.sparring_receipts==game.sparring_receipts)
 Settings.set_enabled(copy,"camp_sparring",false)
 assert(copy.Workshop.ingots(copy)==game.Workshop.ingots(game))
 var invalid=saved.duplicate(true);invalid.sparring_receipts["9"].result="overpaid"
 assert(copy.restore_save(invalid).is_empty())
 assert(copy.restore_save(before)=="camp" and copy.sparring_receipts.is_empty())
 game.chapter+=1;assert(game.Sparring.available(game,lyra))
 var draft=Draft.new();draft.load_roads_between_template();var original_signature=draft.save_signature()
 draft.data.settings.camp_sparring=false;assert(draft.save_signature()==original_signature)
 draft.data.settings.camp_sparring=true
 var authored=Draft.new();assert(authored.decode(draft.encode()).is_empty() and authored.compile().settings.camp_sparring)
 await verify_scene()
 print("PASS: five weapon families spar with loaned equipment, one receipt per chapter, isolated HP/RNG and permadeath, accurate ingot payouts, old and invalid saves, editor settings, and a real saved and skipped court exchange")
 quit()

func verify_scene():
 var viewport=SubViewport.new();viewport.size=Vector2i(900,640);viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED
 root.add_child(viewport)
 var app=load("res://main.tscn").instantiate();app.settings_path="";app.save_path="/private/tmp/poem-camp-sparring-%d.json"%Time.get_ticks_usec()
 viewport.add_child(app);await process_frame
 var game=app.game;assert(Debug.start(game,"camp_sparring",27))
 game.trials.flags.forging=false
 var participant=game.roster[0];app.show_dossier(participant);await process_frame
 var open_button=app.ui.find_child("OpenPracticeBout",true,false)
 assert(open_button!=null);open_button.pressed.emit();await process_frame
 var confirm=app.ui.find_child("BeginPractice",true,false)
 assert(confirm!=null and Rect2(Vector2.ZERO,Vector2(viewport.size)).encloses(confirm.get_global_rect()))
 assert(app.ui.find_child("WagerPractice",true,false)==null and game.sparring_receipts.is_empty())
 confirm.pressed.emit();await process_frame
 assert(app.busy and app.game!=game and app.ui.has_node("CombatPlayback"))
 var saved=Rules.new(game.content)
 assert(saved.load_game(app.save_path)=="camp" and saved.sparring_receipts.size()==1 and saved.units.is_empty())
 app.ui.get_node("CombatPlayback").request_skip()
 while app.busy:await process_frame
 assert(app.game==game and app.screen=="sparring_result" and game.units.is_empty())
 app.show_dossier(participant);assert(app.ui.find_child("OpenPracticeBout",true,false)==null)
 await Shutdown.dispose(app);viewport.free()
