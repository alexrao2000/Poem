extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Assists=preload("res://scripts/field_assists.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
const PUSHER=Vector2i(23,13)
const BANK=Vector2i(23,14)
const WATER=Vector2i(23,15)
const LANDING=Vector2i(23,16)
const BOW=Vector2i(25,16)
const TOWPATH_OREN=Vector2i(24,14)
const TOWPATH_SERA=Vector2i(23,14)
const TOWPATH_LANDING=Vector2i(25,14)
const TOWPATH_BOW=Vector2i(27,14)

func _initialize():call_deferred("run")

func run():
 var app=load("res://main.tscn").instantiate();app.settings_path=""
 root.add_child(app);await process_frame
 app.save_path="/private/tmp/poem-smite-%d.json"%Time.get_ticks_usec()
 app.preferences.values.auto_end=false
 var edition=app.roads_between_campaign()
 check_rules(edition.content)
 await check_preview(app,edition.content)
 await check_reposition(app,edition.content)
 await Shutdown.dispose(app)
 quit()

func check_rules(content: Dictionary):
 var game=Rules.new(content)
 assert(Debug.start(game,"cinderford_smite",9253))
 var old=game.save_data("battle").duplicate(true)
 old.trials.flags.erase("smite")
 old.rewind.opening.trials.flags.erase("smite")
 var loaded=Rules.new(content)
 assert(loaded.restore_save(old)=="battle" and not loaded.trials.flags.smite)
 assert(Assists.smite_path(loaded,loaded.at(PUSHER),loaded.at(BANK)).is_empty())
 var oren=game.at(PUSHER);var sera=game.at(BANK)
 assert(game.terrain(WATER)=="~" and game.terrain(LANDING)!="~")
 assert(Assists.choices(game,oren,sera)==["smite"])
 var row: String=game.info().map[WATER.y]
 game.info().map[WATER.y]=row.left(WATER.x)+"#"+row.substr(WATER.x+1)
 assert(Assists.smite_path(game,oren,sera).is_empty())
 game.info().map[WATER.y]=row
 var watch=game.at(BOW)
 watch.x=LANDING.x
 assert(not Assists.apply(game,oren,sera,"smite"))
 watch.x=WATER.x;watch.y=WATER.y
 assert(Assists.smite_path(game,oren,sera).is_empty())
 watch.x=BOW.x;watch.y=BOW.y
 oren.job="Vanguard"
 assert(Assists.smite_path(game,oren,sera).is_empty())
 oren.job="Knight"
 sera.airborne=true
 assert(Assists.smite_path(game,oren,sera).is_empty())
 sera.erase("airborne")
 var ivo=game.at(Vector2i(22,13))
 ivo.y=BANK.y;ivo.hp=0;game.DeathDoor.fall(game,ivo)
 assert(game.DeathDoor.rescue(game,sera,ivo))
 assert(Assists.apply(game,oren,sera,"smite"))
 assert(oren.acted and sera.acted and game.pos(ivo)==LANDING and ivo.carried_by==sera.id)
 assert(loaded.import_code(game.export_code("battle"))=="battle" and loaded.pos(loaded.DeathDoor.passenger(loaded,loaded.at(LANDING)))==LANDING)
 assert(game.rewind.use(game) and game.at(BANK).id=="sera" and game.at(LANDING)==null)
 print("PASS: Smite checks class, wall, empty route, flight and flag. Carried patients and action state survive a transfer and phase recall.")

func check_preview(app,content: Dictionary):
 for skip in [false,true]:
  var game=Rules.new(content)
  assert(Debug.start(game,"cinderford_smite",9253))
  var oren=game.at(PUSHER);var sera=game.at(BANK);var bow=game.at(BOW)
  var saved=game.save_data("battle").duplicate(true)
  app.game=game;app.make_map();app.selected=oren;app.show_battle()
  assert(not game.can_attack(sera,bow))
  app.ui.find_child("FieldAssists",true,false).pressed.emit()
  app.ui.find_child("PlanSmite_sera",true,false).pressed.emit()
  assert(app.screen=="smite" and app.markers.has_node("SmitePreview/SmiteLanding"))
  var escape=InputEventKey.new();escape.keycode=KEY_ESCAPE;escape.pressed=true
  app._unhandled_input(escape)
  assert(app.screen=="field_assists" and not app.markers.has_node("SmitePreview") and game.save_data("battle")==saved)
  app.ui.find_child("PlanSmite_sera",true,false).pressed.emit()
  app.ui.find_child("ConfirmSmite",true,false).pressed.emit()
  assert(app.busy and oren.acted and not sera.acted and not sera.moved and game.at(LANDING)==sera)
  var reloaded=Rules.new(content)
  assert(reloaded.load_game(app.save_path)=="battle" and reloaded.at(LANDING).id=="sera")
  if skip:
   var tab=InputEventKey.new();tab.keycode=KEY_TAB;tab.pressed=true;app._input(tab)
  while app.busy:await process_frame
  assert(app.screen=="battle" and not app.markers.has_node("SmitePreview"))
  assert(app.unit_nodes[sera.id].position.is_equal_approx(app.map_position(LANDING)) and game.can_attack(sera,bow))
  assert(game.rng.state==int(saved.rng))
 print("PASS: Smite previews the landing without changing the save, commits before animation, and leaves Sera ready for her shot with or without Skip.")

func check_reposition(app,content: Dictionary):
 var game=Rules.new(content)
 assert(Debug.start(game,"cinderford_reposition",9253))
 var oren=game.at(TOWPATH_OREN);var sera=game.at(TOWPATH_SERA);var bow=game.at(TOWPATH_BOW)
 var original=game.save_data("battle").duplicate(true)
 var old=original.duplicate(true);old.trials.flags.erase("reposition")
 var loaded=Rules.new(content)
 assert(loaded.restore_save(old)=="battle" and not loaded.trials.flags.reposition)
 assert(Assists.reposition_path(loaded,loaded.at(TOWPATH_OREN),loaded.at(TOWPATH_SERA)).is_empty())
 assert(Assists.reposition_path(game,oren,sera)==[TOWPATH_SERA,TOWPATH_OREN,TOWPATH_LANDING])
 var row: String=game.info().map[TOWPATH_LANDING.y]
 for obstacle in ["#","~"]:
  game.info().map[TOWPATH_LANDING.y]=row.left(TOWPATH_LANDING.x)+obstacle+row.substr(TOWPATH_LANDING.x+1)
  assert(not Assists.apply(game,oren,sera,"reposition"))
 game.info().map[TOWPATH_LANDING.y]=row
 bow.x=TOWPATH_LANDING.x
 assert(Assists.reposition_path(game,oren,sera).is_empty())
 bow.x=TOWPATH_BOW.x
 for unit in [oren,sera]:
  unit.airborne=true;assert(Assists.reposition_path(game,oren,sera).is_empty());unit.erase("airborne")
 sera.pinned=true;assert(Assists.reposition_path(game,oren,sera).is_empty());sera.erase("pinned")
 assert(game.save_data("battle")==original and not game.can_attack(sera,bow))

 var ivo=game.at(Vector2i(22,13))
 ivo.y=TOWPATH_SERA.y;ivo.hp=0;game.DeathDoor.fall(game,ivo)
 assert(game.DeathDoor.rescue(game,sera,ivo))
 assert(Assists.apply(game,oren,sera,"reposition"))
 assert(game.pos(ivo)==TOWPATH_LANDING and ivo.carried_by==sera.id)
 assert(oren.acted and game.pos(oren)==TOWPATH_OREN and sera.acted)
 assert(game.rewind.use(game) and game.at(TOWPATH_SERA).id=="sera" and game.at(TOWPATH_LANDING)==null)

 assert(Debug.start(game,"cinderford_reposition",9253))
 oren=game.at(TOWPATH_OREN);sera=game.at(TOWPATH_SERA);bow=game.at(TOWPATH_BOW)
 app.game=game;app.make_map();app.selected=oren;app.show_battle()
 app.ui.find_child("FieldAssists",true,false).pressed.emit()
 app.ui.find_child("PlanReposition_sera",true,false).pressed.emit()
 assert(app.screen=="reposition" and app.markers.has_node("RepositionPreview/RepositionLanding"))
 var escape=InputEventKey.new();escape.keycode=KEY_ESCAPE;escape.pressed=true
 app._unhandled_input(escape)
 assert(app.screen=="field_assists" and game.at(TOWPATH_LANDING)==null)
 app.ui.find_child("PlanReposition_sera",true,false).pressed.emit()
 app.ui.find_child("ConfirmReposition",true,false).pressed.emit()
 assert(app.busy and oren.acted and game.pos(oren)==TOWPATH_OREN and game.at(TOWPATH_LANDING)==sera)
 assert(not sera.acted and not sera.moved and loaded.load_game(app.save_path)=="battle")
 assert(loaded.at(TOWPATH_LANDING).id=="sera" and loaded.at(TOWPATH_OREN).acted)
 var tab=InputEventKey.new();tab.keycode=KEY_TAB;tab.pressed=true;app._input(tab)
 while app.busy:await process_frame
 assert(app.screen=="battle" and not app.markers.has_node("RepositionPreview"))
 assert(app.unit_nodes[sera.id].position.is_equal_approx(app.map_position(TOWPATH_LANDING)) and game.can_attack(sera,bow))
 print("PASS: Reposition checks the landing, preserves the helper's square and the target's action, carries patients, and commits before animation or Skip.")
