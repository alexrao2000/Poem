extends SceneTree
const Shutdown=preload("helpers/game_shutdown.gd")
func _initialize():call_deferred("run")
func place_duel(app,unit,enemy):
 for pair in [[unit,Vector2i(8,4)],[enemy,Vector2i(9,4)]]:
  var blocker=app.game.at(pair[1]);var previous=app.game.pos(pair[0])
  if blocker!=null and blocker.id!=pair[0].id:blocker.x=previous.x;blocker.y=previous.y
  pair[0].x=pair[1].x;pair[0].y=pair[1].y
 app.refresh_pieces()
func click_unit_on_map(app,unit):
 var click=InputEventMouseButton.new()
 click.button_index=MOUSE_BUTTON_LEFT;click.pressed=true
 click.position=app.camera.unproject_position(app.map_position(app.game.pos(unit)))
 app._unhandled_input(click)

func press_controller(button: JoyButton,pressed: bool):
 var event=InputEventJoypadButton.new()
 event.device=2
 event.button_index=button
 event.pressed=pressed
 root.push_input(event)

func tap_controller(button: JoyButton):
 press_controller(button,true)
 press_controller(button,false)

func verify_controller(app):
 app.game.start_battle();app.make_map();app.show_battle()
 app.selected=null;app.target=null;app.origin=null;app.cursor_visible=false
 var unit=app.game.units[0]
 var opponent=app.game.living("enemy")[0]
 place_duel(app,unit,opponent)
 var untouched=app.game.save_data("battle").duplicate(true)
 tap_controller(JOY_BUTTON_RIGHT_SHOULDER)
 assert(app.selected==unit and app.cursor_tile==app.game.pos(unit))
 tap_controller(JOY_BUTTON_DPAD_RIGHT)
 assert(app.cursor_tile==app.game.pos(opponent) and app.game.save_data("battle")==untouched)
 tap_controller(JOY_BUTTON_A)
 assert(app.target==opponent and not unit.acted and app.battle_hint.text.begins_with("A confirm attack"))
 tap_controller(JOY_BUTTON_START)
 await process_frame;await process_frame
 assert(app.screen=="battle_menu" and root.gui_get_focus_owner().text=="Return to battle")
 tap_controller(JOY_BUTTON_DPAD_DOWN)
 assert(root.gui_get_focus_owner().name=="FocusMapUnit")
 tap_controller(JOY_BUTTON_B)
 assert(app.screen=="battle" and app.target==opponent and not unit.acted)
 press_controller(JOY_BUTTON_A,true)
 assert(app.busy or unit.acted)
 press_controller(JOY_BUTTON_A,false)
 while app.busy:await process_frame
 assert(unit.acted and app.game.phase=="player")
 tap_controller(JOY_BUTTON_LEFT_SHOULDER)
 assert(app.selected!=unit and not app.selected.acted)
 tap_controller(JOY_BUTTON_X)
 assert(app.show_danger)
 tap_controller(JOY_BUTTON_X)
 assert(not app.show_danger)
 var origin=app.game.pos(app.selected)
 var cursor=app.cursor_tile
 tap_controller(JOY_BUTTON_Y)
 assert(app.battle_orders_focused and app.side.is_ancestor_of(root.gui_get_focus_owner()))
 tap_controller(JOY_BUTTON_DPAD_DOWN)
 assert(app.cursor_tile==cursor and app.battle_orders_focused and app.battle_hint.text.contains("B Back to map"))
 tap_controller(JOY_BUTTON_B)
 assert(app.selected!=null and root.gui_get_focus_owner()==null)
 var destinations=app.game.reachable(app.selected)
 for direction in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
  var destination=origin+direction
  if not destinations.has(destination) or app.game.at(destination)!=null:continue
  var buttons={Vector2i.LEFT:JOY_BUTTON_DPAD_LEFT,Vector2i.RIGHT:JOY_BUTTON_DPAD_RIGHT,
   Vector2i.UP:JOY_BUTTON_DPAD_UP,Vector2i.DOWN:JOY_BUTTON_DPAD_DOWN}
  tap_controller(buttons[direction]);tap_controller(JOY_BUTTON_A)
  while app.busy:await process_frame
  assert(app.origin==origin and app.game.pos(app.selected)==destination)
  break
 assert(app.origin==origin)
 var moved=app.selected
 tap_controller(JOY_BUTTON_B)
 assert(app.game.pos(moved)==origin and app.selected==null and app.game.phase=="player")
 tap_controller(JOY_BUTTON_START)
 await process_frame;await process_frame
 tap_controller(JOY_BUTTON_A)
 assert(app.screen=="battle","The focused menu button receives A from any controller")
 print("PASS: controller buttons route map selection, battle forecast, battle menu, orders, range display, and movement undo")
func verify_downed_navigation(app):
 app.game.death_door=true
 app.game.start_battle();app.make_map()
 app.selected=null;app.target=null;app.origin=null;app.show_battle()
 var lyra=app.game.living("player").filter(func(unit):return unit.id=="lyra")[0]
 var oren=app.game.living("player").filter(func(unit):return unit.id=="oren")[0]
 var sera=app.game.living("player").filter(func(unit):return unit.id=="sera")[0]
 var field=app.game.DeathDoor.drop_positions(app.game,lyra)[0]
 sera.x=field.x;sera.y=field.y
 for patient in [oren,sera]:
  patient.hp=0
  app.game.DeathDoor.fall(app.game,patient)
 sera.bleed_turns=1
 app.refresh_pieces();app.update_side()
 var old_size=root.size
 var old_scale=root.content_scale_size
 var disk=FileAccess.get_file_as_string(app.save_path)
 var armed=InputEventKey.new();armed.keycode=KEY_K;armed.pressed=true
 for dimensions in [Vector2i(720,640),Vector2i(1440,900)]:
  root.size=dimensions;root.content_scale_size=dimensions
  app.cursor_visible=false
  await process_frame;await process_frame
  var button=app.side.find_child("NextDownedAlly",true,false)
  assert(button!=null and root.get_visible_rect().encloses(button.get_global_rect()))
  var saved=app.game.save_data("battle").duplicate(true)
  button.pressed.emit()
  assert(app.cursor_tile==app.game.pos(sera) and app.terrain_card.tile==app.cursor_tile)
  armed.echo=true;app._input(armed);assert(app.cursor_tile==app.game.pos(sera))
  armed.echo=false;app._input(armed);assert(app.cursor_tile==app.game.pos(oren))
  app.busy=true;app._input(armed);assert(app.cursor_tile==app.game.pos(oren))
  app.busy=false;app._input(armed);assert(app.cursor_tile==app.game.pos(sera))
  assert(app.selected==null and app.game.save_data("battle")==saved and FileAccess.get_file_as_string(app.save_path)==disk)
 assert(app.game.DeathDoor.rescue(app.game,lyra,sera))
 app.refresh_pieces();app.update_side();app.cursor_visible=false
 app._input(armed);assert(app.cursor_tile==app.game.pos(oren))
 app._input(armed);assert(app.cursor_tile==app.game.pos(lyra))
 for patient in [oren,sera]:
  patient.hp=1
  app.game.DeathDoor.recover(app.game,patient)
 app.refresh_pieces();app.update_side()
 assert(app.side.find_child("NextDownedAlly",true,false)==null)
 root.size=old_size;root.content_scale_size=old_scale
 print("PASS: downed ally cycling visits urgent patients first, sees carried allies, and preserves the battle")

func verify_forecast_targets(app):
 app.game.start_battle();app.make_map();app.show_battle()
 var game=app.game
 var knight=game.living("player").filter(func(unit):return unit.id=="oren")[0]
 knight.item="javelin";game.normalize_equipment(knight)
 var enemies=game.living("enemy")
 var close=enemies[0];var farther=enemies[1]
 place_duel(app,knight,close)
 farther.x=8;farther.y=6
 app.refresh_pieces()
 app.click_tile(game.pos(knight));app.click_tile(game.pos(close))
 assert(app.target==close and app.forecast_attack_targets()==[close,farther])
 assert(app.persist_campaign("battle"))
 var before=game.save_data("battle").duplicate(true)
 var disk=FileAccess.get_file_as_string(app.save_path)
 var next=InputEventKey.new();next.pressed=true;next.keycode=KEY_BRACKETRIGHT
 next.echo=true;app._input(next);assert(app.target==close)
 app.busy=true;next.echo=false;app._input(next);assert(app.target==close)
 app.busy=false;app._input(next)
 assert(app.target==farther and app.cursor_tile==game.pos(farther))
 tap_controller(JOY_BUTTON_RIGHT_SHOULDER);assert(app.target==close)
 tap_controller(JOY_BUTTON_LEFT_SHOULDER);assert(app.target==farther)
 var previous=app.side.find_child("PreviousAttackTarget",true,false)
 previous.grab_focus();previous.pressed.emit()
 assert(app.target==close and root.gui_get_focus_owner().name=="PreviousAttackTarget")
 app._input(next)
 assert(app.target==farther and root.gui_get_focus_owner()==null and app.terrain_card.tile==game.pos(farther))
 tap_controller(JOY_BUTTON_LEFT_SHOULDER);assert(app.target==close)
 for size in [Vector2i(720,640),Vector2i(1440,900)]:
  root.size=size;root.content_scale_size=size
  await process_frame;await process_frame
  var picker=app.side.get_node("ForecastTargets")
  assert(Rect2(Vector2.ZERO,Vector2(size)).encloses(picker.get_global_rect()))
 assert(game.save_data("battle")==before and FileAccess.get_file_as_string(app.save_path)==disk)
 game.info().fog_enabled=true;game.info().fog_range=1;game.trials.flags.fog=true
 assert(game.Fog.known(game,game.pos(close)) and not game.Fog.known(game,game.pos(farther)))
 app.refresh_pieces();app.update_side()
 assert(app.forecast_attack_targets()==[close] and not app.side.has_node("ForecastTargets"))
 assert(not app.cycle_attack_target(1) and app.target==close)
 print("PASS: forecast buttons, brackets, and shoulders cycle only visible in-range targets without spending a turn or replacing the save")

func run():
 var app=load("res://main.tscn").instantiate();app.settings_path=""
 app.save_path=Shutdown.fixture_save("controls","POEM_CONTROLS_TEST_WORKSPACE")
 root.add_child(app);await process_frame
 app.game.start_battle();app.make_map();app.show_battle();app.preferences.values.auto_end=false;app.preferences.values.combat="map"
 var repeated=InputEventKey.new();repeated.pressed=true;repeated.echo=true
 var untouched=app.game.save_data("battle").duplicate(true);var inspection=app.game.units[0];app.selected=inspection
 for command in [KEY_R,KEY_SPACE,KEY_ESCAPE]:
  repeated.keycode=command;app._unhandled_input(repeated)
  assert(not app.busy and not app.show_danger and app.selected==inspection and app.game.save_data("battle")==untouched,"Held battle commands do not toggle ranges, end a phase or discard a selection")
 repeated.echo=false;repeated.keycode=KEY_R;app._unhandled_input(repeated);assert(app.show_danger)
 app._unhandled_input(repeated);assert(not app.show_danger,"Fresh range presses still toggle normally")
 app.selected=null
 var figures=app.unit_nodes.duplicate()
 app.cycle_ready_ally(1);assert(app.selected.id=="lyra" and app.cursor_visible,"Cycle begins with first ready ally")
 app.cycle_ready_ally(1);assert(app.selected.id=="oren")
 assert(app.unit_nodes==figures,"Switching between ready allies keeps the existing figures")
 app.selected.acted=true;app.cycle_ready_ally(1);assert(app.selected.id=="lyra","Cycle excludes allies that have acted")
 app.toggle_danger()
 var cursor=app.markers.get_node("MapCursor")
 var range_layer=app.markers.get_node("MovementRange")
 var danger_layer=app.markers.get_node("DangerRange")
 var range_mesh=range_layer.mesh;var start=app.cursor_tile;var step=Vector2i.ZERO
 var reachable=app.game.reachable(app.selected)
 for direction in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
  if reachable.has(start+direction) and app.game.at(start+direction)==null:step=direction;break
 assert(step!=Vector2i.ZERO)
 cursor.clock=.7
 var before_cursor=app.game.save_data("battle").duplicate(true)
 app.move_map_cursor(step)
 assert(app.markers.get_node("MapCursor")==cursor and is_equal_approx(cursor.clock,.7),"Moving the cursor retains its animation clock")
 assert(cursor.position==app.map_position(start+step) and app.route_preview.get_child_count()==1 and app.terrain_card.tile==start+step)
 assert(app.markers.get_node("MovementRange")==range_layer and range_layer.mesh==range_mesh,"Selection keeps its existing range overlay as the cursor moves")
 assert(app.markers.get_node("DangerRange")==danger_layer,"Enemy threat ink is unchanged while browsing destinations")
 app.move_map_cursor(-step)
 assert(app.route_preview.get_child_count()==0 and cursor.position==app.map_position(start))
 assert(app.game.save_data("battle")==before_cursor,"Moving the map cursor leaves the campaign untouched")
 app.toggle_danger()
 app.move_map_cursor(Vector2i(-100,-100));assert(app.cursor_tile==Vector2i.ZERO,"Cursor clamps to board")
 var before=app.cursor_tile;app.busy=true;app.move_map_cursor(Vector2i.RIGHT);assert(app.cursor_tile==before,"Busy phases ignore cursor movement")
 app.busy=false
 var unit=app.selected;var destination=app.game.pos(unit)
 for tile in app.game.reachable(unit):
  if app.game.at(tile)==null:destination=tile;break
 var origin=app.game.pos(unit);app.cursor_tile=destination;app.activate_map_cursor()
 while app.busy:await process_frame
 assert(app.game.pos(unit)==destination and app.origin==origin,"Keyboard selection uses normal validated movement")
 app.cycle_ready_ally(1);assert(app.game.pos(unit)==origin and app.unit_nodes[unit.id].position==app.map_position(origin),"Cycling restores uncommitted movement and its map figure")
 app.selected=unit;app.cursor_tile=origin;app.wait_action();await process_frame
 assert(unit.acted and app.game.phase=="player","Wait commits action without forced phase when disabled")
 app.game.start_battle();app.make_map();app.show_battle();unit=app.game.units[0]
 var enemy=app.game.living("enemy")[0];place_duel(app,unit,enemy)
 app.selected=unit;app.cursor_tile=app.game.pos(enemy);app.cursor_visible=true;app.activate_map_cursor()
 assert(app.target==enemy and not unit.acted,"First confirmation opens forecast")
 app.activate_map_cursor()
 while app.busy:await process_frame
 assert(unit.acted,"Second confirmation resolves the forecasted attack")
 app.game.start_battle();app.make_map();app.show_battle();unit=app.game.units[0];enemy=app.game.living("enemy")[0]
 place_duel(app,unit,enemy)
 click_unit_on_map(app,unit);click_unit_on_map(app,enemy)
 assert(app.selected==unit and app.target==enemy and not app.cursor_visible and not unit.acted)
 app.move_map_cursor(Vector2i.LEFT)
 assert(app.target==null and not unit.acted,"Navigating away still clears the forecast")
 click_unit_on_map(app,enemy)
 var confirm=InputEventKey.new();confirm.pressed=true;confirm.keycode=KEY_ENTER
 app._unhandled_input(confirm)
 while app.busy:await process_frame
 assert(unit.acted,"Enter confirms the target selected with the pointer")
 # Actual key routing reaches cursor movement and ready-unit cycling.
 var key=InputEventKey.new();key.pressed=true;key.keycode=KEY_E;app._input(key)
 assert(app.selected!=null and not app.selected.acted)
 var old=app.cursor_tile;key.keycode=KEY_UP;app._input(key);assert(app.cursor_tile.y==maxi(0,old.y-1))
 app.game.start_battle();app.make_map();app.show_battle();unit=app.game.units[0];enemy=app.game.living("enemy")[0]
 place_duel(app,unit,enemy)
 for dimensions in [Vector2(720,640),Vector2(720,960),Vector2(1024,640),Vector2(1280,720),Vector2(1440,900)]:
  app.ui.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT);app.ui.size=dimensions
  for state in ["company","unit","forecast","enemy"]:
   app.selected=null if state=="company" else enemy if state=="enemy" else unit
   app.target=enemy if state=="forecast" else null;app.update_side();await process_frame;await process_frame
   var panel=app.side.get_parent();var frame=panel.get_global_rect()
   assert(frame.end.y<=dimensions.y-20,"Battle sidebar fits the shorter desktop window")
   assert(frame.size.y<=app.side.get_combined_minimum_size().y+32,"Action card fits its contents instead of covering an empty column")
   if state=="company":assert(frame.size.y<300,"Unselected map leaves most of the right edge visible")
   else:
    var identity=app.side.find_child("SelectedUnitName",true,false)
    assert(identity.text==app.selected.name and identity.tooltip_text==app.selected.name)
    var font=identity.get_theme_font("font");var font_size=identity.get_theme_font_size("font_size")
    assert(identity.get_visible_line_count()==1 and identity.size.y>=font.get_height(font_size),
     "The selected unit's name keeps one readable line above its class")
    assert(font.get_string_size(identity.text,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x<=identity.size.x)
   for child in app.side.get_children():assert(child.get_global_rect().end.y<=frame.end.y-10,"Every action remains inside its panel without scrolling")
   var help=app.battle_hint.get_parent()
   var hint_font=app.battle_hint.get_theme_font("font")
   var hint_width=hint_font.get_string_size(app.battle_hint.text,HORIZONTAL_ALIGNMENT_LEFT,-1,app.battle_hint.get_theme_font_size("font_size")).x
   assert(app.battle_hint.get_line_count()==1 and hint_width<=app.battle_hint.size.x,
    "Full tactical guidance fits at %s in %s state. Text width %s, hint %s, commands %s."%[
     dimensions,state,hint_width,help.get_global_rect(),frame])
   assert(help.size.x<=ceilf(hint_width+36) and not help.get_global_rect().intersects(frame.grow(12)),
    "The help plate fits its text clear of the commands")
  var notice=app.show_notice("The far winch lowered the north deck and the local company took the crossing.")
  await process_frame;await process_frame
  var notice_box=notice.get_global_rect()
  assert(app.ui.get_global_rect().encloses(notice_box),"Notice %s fits inside %s."%[notice_box,dimensions])
  assert(not notice_box.intersects(app.side.get_parent().get_global_rect().grow(8)),"Notice clears the command plate at %s."%dimensions)
  assert(not notice_box.intersects(app.terrain_card.get_global_rect().grow(8)),"Notice clears the terrain card at %s."%dimensions)
  assert(notice.get_child(0).mouse_filter==Control.MOUSE_FILTER_IGNORE)
  notice.queue_free()
  app.selected=unit;app.target=enemy;app.update_side()
  var saved=app.game.save_data("battle").duplicate(true);var selection=app.selected;var position=app.camera.transform
  app.show_battle_menu();await process_frame;await process_frame
  assert(app.screen=="battle_menu" and app.selected==selection,"Opening the menu preserves tactical selection")
  var menu_frame=app.battle_menu.get_node("MenuFrame").get_global_rect()
  assert(menu_frame.position.x>=0 and menu_frame.position.y>=0 and menu_frame.end.x<=dimensions.x and menu_frame.end.y<=dimensions.y,"Battle menu stays within each desktop viewport")
  for child in app.battle_menu.get_node("MenuFrame").find_children("*","Control",true,false):assert(menu_frame.grow(1).encloses(child.get_global_rect()),"Full control guide and all menu actions fit the window")
  var buttons=app.battle_menu.find_children("*","Button",true,false)
  assert(buttons.size()==9,"The menu includes all four view actions and the save, transfer, options and council routes")
  var focus=app.battle_menu.find_child("FocusMapUnit",true,false)
  var company=app.battle_menu.find_child("FocusMapCompany",true,false)
  var overview=app.battle_menu.find_child("MapOverview",true,false)
  assert(focus.get_node(focus.focus_neighbor_right)==company and company.get_node(company.focus_neighbor_left)==focus)
  assert(focus.get_node(focus.focus_neighbor_bottom)==overview and overview.get_node(overview.focus_neighbor_top)==focus)
  var inset=app.battle_menu.find_child("ToggleFieldMap",true,false)
  assert(overview.get_node(overview.focus_neighbor_right)==inset and inset.get_node(inset.focus_neighbor_left)==overview)
  assert(company.get_node(company.focus_neighbor_bottom)==inset and inset.get_node(inset.focus_neighbor_top)==company)
  for button in buttons:assert(button.get_node(button.focus_next) in buttons and button.get_node(button.focus_previous) in buttons,"Keyboard focus cannot escape to the battlefield behind the menu")
  key.keycode=KEY_SPACE;app._unhandled_input(key)
  assert(app.game.save_data("battle")==saved and app.camera.transform==position,"Menu input cannot end the phase or move the camera")
  key.keycode=KEY_ESCAPE;app._input(key)
  assert(app.screen=="battle" and app.selected==selection and app.target==enemy,"Escape resumes the same forecast")
 app.target=null;app.selected=unit;app.update_side()
 var pending=app.game.pos(unit)
 for tile in app.game.reachable(unit):
  if app.game.at(tile)==null:pending=tile;break
 app.click_tile(pending)
 while app.busy:await process_frame
 var moved=app.game.pos(unit);var undo_origin=app.origin
 app.show_battle_menu();app.close_battle_menu()
 assert(app.game.pos(unit)==moved and app.origin==undo_origin,"Opening and closing the menu preserves an uncommitted move")
 app.cancel_selection();assert(app.game.pos(unit)==Vector2i(8,4),"Undo still works after resuming from the menu")
 app.busy=true;app.show_battle_menu();assert(app.screen=="battle" and app.battle_menu==null,"Menu cannot interrupt an action")
 app.busy=false;app.settings_path=Shutdown.fixture_save("controls-settings","POEM_CONTROLS_TEST_WORKSPACE")
 for command in ["Save","Transfer code","Options / audio","War council (restart map)"]:
  app.show_battle_menu()
  var button=app.battle_menu.find_children("*","Button",true,false).filter(func(value):return value.text==command)[0]
  button.pressed.emit();await process_frame
  if command=="Save":assert(app.screen=="battle" and FileAccess.file_exists(app.save_path),"Menu Save writes the local battle save")
  elif command=="Transfer code":
   assert(app.screen=="save_transfer" and app.transfer_text.text.begins_with("POEM1:"),"Menu transfer exports the live battle")
   app.close_save_transfer();await process_frame
  elif command=="Options / audio":
   assert(app.screen=="options" and app.options_return=="battle","Menu options retain their return route")
   app.close_options();await process_frame;assert(app.screen=="battle")
  else:
   if app.screen=="dialogue":app.finish_dialogue();await process_frame
   assert(app.screen=="camp","Menu council returns to preparation after any unseen chapter briefing")
 await verify_controller(app)
 await verify_downed_navigation(app)
 await verify_forecast_targets(app)
 for player in app.sfx_players:player.stop()
 app.music.stop();await create_timer(.15).timeout
 await Shutdown.dispose(app);await process_frame
 print("PASS: keyboard cursor bounds, retained cursor and range meshes, ready-unit cycling, movement undo, wait, forecast confirmation and key routing")
 quit()
