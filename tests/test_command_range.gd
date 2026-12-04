extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
const LYRA=Vector2i(7,5)
const ADVANCE=Vector2i(8,5)
const TARIN=Vector2i(10,6)
const GUARD=Vector2i(11,6)
const OREN=Vector2i(12,5)
const RENN=Vector2i(12,4)

func _initialize():call_deferred("run")

func prepare(content: Dictionary):
 var game=Rules.new(content)
 assert(Debug.start(game,"reed_command_range",500))
 return game

func hits(game) -> Vector2i:
 var tarin=game.at(TARIN);var guard=game.at(GUARD)
 return Vector2i(game.forecast(tarin,guard).hit,game.forecast(guard,tarin).hit)

func verify_rules(content: Dictionary):
 var game=prepare(content)
 var lyra=game.at(LYRA);var guard=game.at(GUARD);var renn=game.at(RENN)
 assert(hits(game)==Vector2i(83,97))
 assert(game.Command.source_for(game,guard)==renn and game.Command.source_for(game,renn).is_empty())
 var extra=renn.duplicate(true);extra.id="nearby_commander";extra.x=12;extra.y=6
 game.units.append(extra)
 assert(game.Command.source_for(game,guard)==extra and hits(game)==Vector2i(83,97))
 game.units.erase(extra)
 var old=game.save_data("battle").duplicate(true)
 old.trials.flags.erase("command_range")
 old.rewind.opening.trials.flags.erase("command_range")
 var restored=Rules.new(content)
 assert(restored.restore_save(old)=="battle" and not restored.trials.flags.command_range and hits(restored)==Vector2i(83,87))
 assert(game.move_unit(lyra,ADVANCE) and game.wait_unit(lyra) and hits(game)==Vector2i(93,97))
 game.trials.flags.status_staves=true;lyra.asleep=true
 assert(hits(game)==Vector2i(83,97))
 lyra.erase("asleep");lyra.carried_by="oren"
 assert(hits(game)==Vector2i(83,97))
 lyra.erase("carried_by");lyra.frozen=true
 assert(hits(game)==Vector2i(93,97))
 lyra.erase("frozen")
 assert(not game.combat(game.at(OREN),renn).is_empty() and renn.hp==0 and hits(game)==Vector2i(93,87))
 assert(restored.import_code(game.export_code("battle"))=="battle" and hits(restored)==Vector2i(93,87))
 assert(restored.rng.state==game.rng.state)
 assert(restored.rewind.use(restored) and hits(restored)==Vector2i(83,97))
 print("PASS: both armies share one nearest command. Acting and Freeze retain it, Sleep and carrying suspend it, death drops it, and recall restores it.")

func verify_ui(app,content: Dictionary):
 var game=prepare(content)
 app.game=game;app.make_map();app.show_battle()
 app.click_tile(LYRA)
 assert(app.side.get_node("FieldCommand").text.contains("within 3 tiles"))
 assert(app.markers.has_node("CommandRange"))
 var original=game.save_data("battle").duplicate(true)
 app.preview_route(ADVANCE)
 assert(app.route_preview.has_node("ProjectedCommand") and app.terrain_card.command.text.ends_with("Tarin gains orders"))
 assert(game.save_data("battle")==original)
 app.preview_route(Vector2i(-1,-1))
 assert(not app.route_preview.has_node("ProjectedCommand") and not app.terrain_card.command.visible)
 app.click_tile(ADVANCE)
 while app.busy:await process_frame
 assert(hits(game)==Vector2i(93,97))
 app.cancel_selection();app.click_tile(TARIN);app.click_tile(GUARD)
 assert(app.forecast_panel.records.all(func(record):return record.note.text=="Orders · +10 HIT"))
 assert(app.forecast_panel.records[0].stats[1].value.text=="93%")
 app.cancel_selection()
 app.click_tile(OREN);app.click_tile(RENN)
 app.player_attack()
 var copy=Rules.new(content)
 assert(app.busy and copy.load_game(app.save_path)=="battle" and hits(copy)==Vector2i(93,87))
 var tab=InputEventKey.new();tab.keycode=KEY_TAB;tab.pressed=true
 app._input(tab)
 while app.busy:
  await process_frame
  var casualty=app.ui.get_node_or_null("CasualtyCard")
  if casualty!=null:casualty.dismissed=true
  if is_instance_valid(app.reward_panel):app.reward_panel.request_continue()
 app.click_tile(TARIN);app.click_tile(GUARD)
 assert(app.forecast_panel.records[0].note.text=="Orders · +10 HIT")
 assert(app.forecast_panel.records[1].note.text!="Orders · +10 HIT")
 assert(app.forecast_panel.records[1].stats[1].value.text=="87%")
 print("PASS: movement preview changes no battle state, after moving both forecasts show orders, and Renn’s fall commits the new counter chance before playback.")

func verify_fog(app,content: Dictionary):
 var game=prepare(content)
 game.trials.flags.fog=true
 var oren=game.at(OREN);oren.x=3;oren.y=5
 var guard=game.at(GUARD)
 assert(game.Fog.known(game,GUARD) and not game.Fog.known(game,RENN))
 assert(game.Command.describe(game,guard)=="Field orders · +10 HIT")
 app.selected=null;app.target=null
 app.game=game;app.make_map();app.show_battle()
 app.click_tile(GUARD)
 assert(app.side.get_node("FieldCommand").text=="Field orders · +10 HIT")
 assert(not app.markers.has_node("CommandRange"))
 print("PASS: a visible enemy’s forecast keeps the exact hit bonus while fog conceals the leader’s identity and range.")

func run():
 var app=load("res://main.tscn").instantiate();app.settings_path=""
 root.add_child(app);await process_frame
 app.save_path="/private/tmp/poem-command-test-%d.json"%Time.get_ticks_usec()
 app.preferences.values.auto_end=false
 var content=app.roads_between_campaign().content
 verify_rules(content)
 await verify_ui(app,content)
 verify_fog(app,content)
 await Shutdown.dispose(app)
 quit()
