extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Drills=preload("res://scripts/debug_experiments.gd")
const Shutdown=preload("helpers/game_shutdown.gd")

func _initialize():call_deferred("run")

func member(game,id: String) -> Dictionary:
 return game.units.filter(func(unit):return unit.id==id)[0]

func run():
 var game=Rules.new()
 assert(Drills.start(game,"field_rallies",59))
 var older=game.save_data("battle").duplicate(true)
 older.trials.flags.erase("field_rallies")
 var resumed=Rules.new()
 assert(resumed.restore_save(older)=="battle" and not resumed.trials.flags.field_rallies)

 var lyra=member(game,"lyra");var oren=member(game,"oren");var sera=member(game,"sera");var ivo=member(game,"ivo")
 var rally=game.Rallies
 assert(rally.targets(game,lyra).map(func(unit):return unit.id)==["oren","sera","ivo"])
 var defense=game.combat_defense(oren,false)
 var resistance=game.combat_defense(lyra,true)
 assert(rally.issue(game,lyra).size()==3 and lyra.acted)
 assert(not oren.acted and not sera.acted and not ivo.acted and not lyra.has("field_rally"))
 assert(game.combat_defense(oren,false)==defense+2)
 assert(rally.targets(game,ivo)==[lyra] and rally.issue(game,ivo)==[lyra])
 assert(game.combat_defense(lyra,true)==resistance+3)
 assert(rally.issue(game,sera).is_empty() and not sera.acted)
 assert(not rally.valid({"team":"enemy","field_rally":"ward"},true))
 assert(not rally.valid({"team":"player","field_rally":"unknown"},true))
 assert(not rally.valid(oren,false))

 var saved=game.save_data("battle").duplicate(true)
 assert(resumed.restore_save(saved)=="battle")
 assert(resumed.combat_defense(member(resumed,"oren"),false)==defense+2)
 resumed.begin_enemy_phase()
 assert(resumed.combat_defense(member(resumed,"oren"),false)==defense+2)
 assert(resumed.combat_defense(member(resumed,"lyra"),true)==resistance+3)
 resumed.next_player_turn()
 assert(resumed.combat_defense(member(resumed,"oren"),false)==defense and not member(resumed,"lyra").has("field_rally"))
 game.trials.flags.field_rallies=false
 assert(game.combat_defense(oren,false)==defense and rally.targets(game,sera).is_empty())

 assert(Drills.start(game,"field_rallies",59))
 var current_sera=member(game,"sera");var current_oren=member(game,"oren");var foe=member(game,"enemy_1")
 var hit=game.forecast(current_oren,foe).hit
 assert(hit<100 and rally.issue(game,current_sera).map(func(unit):return unit.id)==["lyra","oren"])
 assert(game.forecast(current_oren,foe).hit==mini(100,hit+12) and not current_oren.acted)
 await verify_action(game)
 print("PASS: class rally range, three distinct forecast bonuses, one order per ally, action saves, expiry, older saves, and the live preview and map cue")
 quit()

func verify_action(game):
 var app=load("res://main.tscn").instantiate()
 app.settings_path="";app.save_path="/private/tmp/poem-rally-%d.json"%Time.get_ticks_usec()
 root.add_child(app);await process_frame
 assert(Drills.start(game,"field_rallies",59))
 app.game=game;app.preferences.values.auto_end=false
 app.make_map();app.show_battle()
 app.click_tile(game.pos(member(game,"lyra")))
 var preview=app.side.find_child("OpenRallyOrder",true,false)
 assert(preview!=null and not preview.disabled)
 preview.pressed.emit();await process_frame
 var give=app.ui.find_child("ConfirmRallyOrder",true,false)
 assert(give!=null and app.screen=="rally_order")
 var plate=app.ui.get_node("RallyOrderPreview")
 assert(plate.size.y<=360 and plate.size.x<=332)
 give.pressed.emit()
 var resumed=Rules.new()
 assert(resumed.load_game(app.save_path)=="battle" and member(resumed,"lyra").acted)
 assert(member(resumed,"oren").field_rally=="ranks")
 var saw_marker=false
 var deadline=Time.get_ticks_msec()+3500
 while app.busy and Time.get_ticks_msec()<deadline:
  await process_frame
  if app.markers.has_node("RallyTiles"):saw_marker=true
 assert(saw_marker and not app.busy and not app.markers.has_node("RallyTiles"))
 await Shutdown.dispose(app)
