extends SceneTree
# Exercise the real preparation UI: private drafts, legal empty-slot swaps,
# current enemy previews, explicit Apply/save, cancellation and actual deployment.

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
func _initialize():call_deferred("run")
func canonical(data):return JSON.parse_string(JSON.stringify(data))

func check_kingsroad_routes(app,viewport):
 var original=app.game
 var game=Rules.new()
 assert(Debug.start(game,"kingsroad_approaches",Rules.DEFAULT_COMBAT_SEED))
 app.game=game
 var before=canonical(game.save_data("camp"))
 assert(game.valid_save(before))
 var disk=FileAccess.get_file_as_string(app.save_path)
 app.show_formation();await process_frame
 var board=app.ui.find_child("FormationBoard",true,false)
 var picker=app.ui.find_child("FormationApproachChoice",true,false)
 var hint=app.ui.find_child("FormationHint",true,false)
 assert(board.draft[5]=="bram" and picker.item_count==3)
 var lamp=Vector2i(11,12)
 for dimensions in [Vector2i(720,640),Vector2i(1440,900)]:
  viewport.size=dimensions;await process_frame;await process_frame
  for index in range(3):
   picker.select(index);picker.item_selected.emit(index)
   assert(board.opening_moves.is_empty())
   board.slots[5].pressed.emit()
   var preview=board.preview_rules
   var bram=preview.living("player").filter(func(unit):return unit.id=="bram")[0]
   assert(board.opening_moves.keys().all(func(tile):return board.opening_sight.has(tile) and not preview.movement_path(bram,tile).is_empty()))
   assert(not board.opening_moves.has(Rules.Winch.point(board.start_tiles[4])))
   assert(board.opening_moves.has(lamp)==(index==2))
   assert(board.opening_moves.has(Vector2i(22,15))==(index==1))
   if index==2:
    assert(board.opening_sites[lamp]=="Towpath lamp" and "Towpath lamp" in hint.text)
    assert("Towpath lamp" in board._get_tooltip(board.map_position(lamp)+Vector2.ONE*board.cell_size*.5))
   assert(Rect2(Vector2.ZERO,Vector2(dimensions)).encloses(hint.get_global_rect()))
   board.slots[5].pressed.emit()
   assert(board.opening_moves.is_empty() and board.opening_sites.is_empty())
 assert(canonical(game.save_data("camp"))==before and FileAccess.get_file_as_string(app.save_path)==disk)
 app.game=original
 print("PASS: three Kingsroad approaches, movement costs and visible sites, lamp reach, eastern crossings, and private formation preview at two sizes")

func check_dispatch_planning(app,viewport):
 var original=app.game
 var game=Rules.new()
 assert(Debug.start(game,"windscar_dispatch_start",Rules.DEFAULT_COMBAT_SEED))
 app.game=game
 var saved=canonical(game.save_data("camp"))
 var disk=FileAccess.get_file_as_string(app.save_path)
 var pickup=Vector2i(1,5);var station=Vector2i(20,14)
 assert(game.valid_save(saved) and game.forward_approaches(game.info(),game.story_seen).size()==3)
 for dimensions in [Vector2i(720,640),Vector2i(1440,900)]:
  viewport.size=dimensions
  app.show_formation();await process_frame;await process_frame
  var board=app.ui.find_child("FormationBoard",true,false)
  var choice=app.ui.find_child("FormationDispatchChoice",true,false)
  assert(choice.get_item_text(1)=="Pickup · Silas" and choice.get_item_text(2)=="Receiving station")
  assert(choice.get_item_metadata(1)==pickup and choice.get_item_metadata(2)==station)
  assert(not board.opening_sight.has(station))
  var contacts=board.enemy_markers.duplicate(true)
  choice.select(2);choice.item_selected.emit(2)
  assert(board.inspected_objective==station and board.enemy_markers==contacts)
  assert(board._get_tooltip(board.map_position(station)+Vector2.ONE*board.cell_size*.5)=="Receiving station")
  board.slots[1].pressed.emit()
  assert(board.opening_sites[pickup]=="Collect embassy packet")
  board.slots[2].pressed.emit()
  assert(choice.get_item_text(1)=="Pickup · Bram" and board.opening_moves.is_empty())
  assert(board.preview_rules.Courier.action(board.preview_rules,board.preview_rules.at(pickup))=="collect")
  choice.select(1);choice.item_selected.emit(1)
  assert(board.inspected_objective==pickup and "Packet pickup" in board.slots[1].tooltip_text)
  assert(Rect2(Vector2.ZERO,Vector2(dimensions)).encloses(choice.get_global_rect()))
 assert(canonical(game.save_data("camp"))==saved and FileAccess.get_file_as_string(app.save_path)==disk)
 app.game=original
 print("PASS: the Windscar packet and station can be located in fog, carrier swaps match real pickup, and the private draft preserves both live saves")

func check_aqueduct_planning(app,viewport):
 var original=app.game
 var game=Rules.new()
 assert(Debug.start(game,"aqueduct_guide_stair",Rules.DEFAULT_COMBAT_SEED))
 app.game=game
 var saved=canonical(game.save_data("camp"))
 var disk=FileAccess.get_file_as_string(app.save_path)
 assert(game.valid_save(saved))
 for dimensions in [Vector2i(720,640),Vector2i(1440,900)]:
  viewport.size=dimensions;app.show_formation();await process_frame;await process_frame
  var board=app.ui.find_child("FormationBoard",true,false)
  var hazard=app.ui.find_child("FormationHazard",true,false)
  var legend=app.ui.find_child("FormationMapLegend",true,false)
  var stair=app.ui.find_child("FormationForwardApproach",true,false)
  assert(board.hazard_tiles.size()==19 and board.terrain_at(Vector2i(18,16))=="=")
  assert(hazard.button_pressed and "phase 3" in legend.text and "6 HP" in legend.text)
  var tile=board.map_position(Vector2i(7,10))+Vector2.ONE*board.cell_size*.5
  assert(board._get_tooltip(tile)==board.hazard_text)
  hazard.button_pressed=false
  assert(board._get_tooltip(tile).is_empty() and legend.text!=board.hazard_text)
  hazard.button_pressed=true;stair.button_pressed=true
  board.slots[5].pressed.emit()
  assert(board.opening_sites[Vector2i(16,12)]=="Cistern tally")
  board.set_all_reach(true)
  assert(board.all_danger.has(Vector2i(16,12)) and board.slots[5].get_node("ThreatBadge").visible)
  assert(Rect2(Vector2.ZERO,Vector2(dimensions)).encloses(hazard.get_global_rect()))
 assert(canonical(game.save_data("camp"))==saved and FileAccess.get_file_as_string(app.save_path)==disk)
 game.trials.flags.flood_surges=false
 app.show_formation();await process_frame
 assert(app.ui.find_child("FormationHazard",true,false)==null)
 app.game=original
 print("PASS: guide bridge, stair, first surge, hazard toggle and enemy reach in one unsaved formation at two sizes")

func check_reddeep_planning(app,viewport):
 var original=app.game
 var game=Rules.new()
 assert(Debug.start(game,"reddeep_post_road",Rules.DEFAULT_COMBAT_SEED))
 app.game=game
 var saved=canonical(game.save_data("camp"))
 for dimensions in [Vector2i(720,640),Vector2i(1440,900)]:
  viewport.size=dimensions;app.show_formation();await process_frame;await process_frame
  var board=app.ui.find_child("FormationBoard",true,false)
  var picker=app.ui.find_child("FormationApproachChoice",true,false)
  assert(picker.item_count==3 and board.hazard_tiles.size()==6)
  assert("phase 6" in board.hazard_text and "7 HP" in board.hazard_text)
  assert(board.terrain_at(Vector2i(25,16))=="=")
  for index in [1,2]:
   picker.select(index);picker.item_selected.emit(index)
   board.slots[4].pressed.emit()
   if index==1:
    assert(board.opening_sites[Vector2i(15,11)]=="Furnace anchor")
    assert(not board.opening_moves.has(Vector2i(17,11)))
   else:
    assert(board.opening_sites[Vector2i(24,14)]=="Shift bell")
    board.slots[4].pressed.emit()
    board.slots[5].pressed.emit()
    assert(board.opening_moves.has(Vector2i(26,16)))
 assert(canonical(game.save_data("camp"))==saved)
 app.game=original
 print("PASS: Reddeep’s first steam forecast, footboards, anchor and shift bell in both formation sizes")

func check_crown_relief(app,viewport):
 var original=app.game
 var content=app.roads_between_campaign().content
 var west=Vector2i(4,8)
 var guard=Vector2i(26,9)
 for id in ["crown_west_road","crown_coal_cart"]:
  var game=Rules.new(content)
  assert(Debug.start(game,id,Rules.DEFAULT_COMBAT_SEED))
  app.game=game
  var saved=canonical(game.save_data("camp"))
  assert(game.valid_save(saved))
  for dimensions in [Vector2i(720,640),Vector2i(1440,900)]:
   viewport.size=dimensions;app.show_formation();await process_frame;await process_frame
   var board=app.ui.find_child("FormationBoard",true,false)
   var legend=app.ui.find_child("FormationMapLegend",true,false)
   assert(board.fog_active and board.terrain_at(Vector2i(8,12))=="=")
   if id=="crown_west_road":
    app.ui.find_child("FormationForwardApproach",true,false).button_pressed=true
    assert(board.opening_sight.has(guard) and board.diverted_reserves.has(west))
    assert("Amber triangle" in legend.text)
    board.slots[4].pressed.emit()
    var tip=board._get_tooltip(board.map_position(west)+Vector2.ONE*board.cell_size*.5)
    assert("Outer palace relief" in tip and "Enemy phase 6" in tip and "Movement cost" in tip)
    assert(board.contacts.all(func(foe):return foe.name!="Outer palace relief"))
    # Put the redirected arrival beyond the garden’s sight in the private preview.
    var wave=board.diverted_reserves[west]
    var hidden=Vector2i(30,7)
    var alternate=board.preview_rules.info().reserve_routes[wave.unit.name]
    alternate.position=[hidden.x,hidden.y]
    wave.unit.x=hidden.x;wave.unit.y=hidden.y
    board.refresh_contacts()
    assert(not board.opening_sight.has(hidden) and board.diverted_reserves.is_empty())
    assert("Outer palace relief" not in board._get_tooltip(board.map_position(hidden)+Vector2.ONE*board.cell_size*.5))
   else:
    var picker=app.ui.find_child("FormationApproachChoice",true,false)
    picker.select(1);picker.item_selected.emit(1)
    assert(board.preview_rules.deployment_approach().name=="Coal cart lane")
    assert(not board.opening_sight.has(guard) and board.diverted_reserves.is_empty())
    board.slots[5].pressed.emit()
    assert(board.opening_sites[Vector2i(24,12)]=="Scullery lamp")
    assert(board.opening_sites[Vector2i(24,13)]=="Scullery shutter")
    var hint=app.ui.find_child("FormationHint",true,false)
    assert(hint.text=="Scullery shutter and lamp")
    assert("Scullery lamp" in hint.tooltip_text and "Scullery shutter" in hint.tooltip_text)
    assert("Amber triangle" not in legend.text)
  assert(canonical(game.save_data("camp"))==saved)
 app.game=original
 print("PASS: Reddeep’s two shelter outcomes show distinct palace arrivals, approaches and lights in private formation previews")

func check_pella_testimony(app,viewport):
 var original=app.game
 var entrance=Vector2i(2,8)
 for id in ["measures_pella","measures_pella_held"]:
  var game=Rules.new(app.roads_between_campaign().content)
  assert(Debug.start(game,id,Rules.DEFAULT_COMBAT_SEED))
  var before=canonical(game.save_data("camp"))
  assert(game.valid_save(before) and game.trials.release_rules)
  var notes=app.CampaignSettings.preparation_lines(game)
  assert(("Late escort · Enemy phase 6 at (2, 8) · Delayed from phase 4" in notes)==(id=="measures_pella"))
  app.game=game
  for dimensions in [Vector2i(720,640),Vector2i(1088,680),Vector2i(1440,900)]:
   viewport.size=dimensions;app.show_camp();await process_frame;await process_frame
   if id=="measures_pella":
    var report=app.ui.find_child("CampaignPreparation",true,false)
    assert(report.get_child(0).text in notes and report.size.x>0)
   app.show_formation();await process_frame;await process_frame
   var board=app.ui.find_child("FormationBoard",true,false)
   var tip=board._get_tooltip(board.map_position(entrance)+Vector2.ONE*board.cell_size*.5)
   var wave=board.preview_rules.enemy_waves.filter(func(entry):return entry.unit.name=="Late escort")[0]
   assert(board.preview_rules.pos(wave.unit)==entrance)
   if id=="measures_pella":
    assert(wave.turn==6 and board.diverted_reserves.has(entrance))
    assert("Late escort · Enemy phase 6 · Delayed from phase 4" in tip)
   else:
    assert(wave.turn==4 and not board.diverted_reserves.has(entrance))
    assert("Delayed" not in tip)
  assert(canonical(game.save_data("camp"))==before)
 app.game=original
 print("PASS: Pella’s testimony changes the arrival phase at the same entrance in both private formation sizes")

func check_engine_stairs(app,viewport):
 var original=app.game
 var game=Rules.new(app.roads_between_campaign().content)
 assert(Debug.start(game,"sun_two_stairs",Rules.DEFAULT_COMBAT_SEED))
 app.game=game
 var saved=canonical(game.save_data("camp"))
 for dimensions in [Vector2i(720,640),Vector2i(1440,900)]:
  viewport.size=dimensions;app.show_formation();await process_frame;await process_frame
  var board=app.ui.find_child("FormationBoard",true,false)
  var picker=app.ui.find_child("FormationApproachChoice",true,false)
  assert(board.diverted_reserves[Vector2i(27,21)].turn==7 and "phase 5" in board.hazard_text)
  for index in [1,2]:
   picker.select(index);picker.item_selected.emit(index)
   board.slots[5 if index==1 else 4].pressed.emit()
   var tile=Vector2i(10,1) if index==1 else Vector2i(5,11)
   var tip=board._get_tooltip(board.map_position(tile)+Vector2.ONE*board.cell_size*.5)
   assert("Movement cost 1" in tip)
   if index==1:assert("Gallery Anchor" in tip and "−3 commander attack" in tip)
   else:assert("Drainage signal" in tip and "Stop Anchor detail" in tip and "Before enemy phase 4" in tip)
   board.slots[5 if index==1 else 4].pressed.emit()
   assert(board.site_effects.is_empty())
 assert(canonical(game.save_data("camp"))==saved)
 app.game=original
 print("PASS: both engine approaches show the actual attack reduction or interception deadline and leave the camp untouched")

func check_exit_planning(app,viewport):
 var draft=Draft.new();draft.load_last_margin_template()
 var compiled=draft.compile()
 var original=app.game
 var game=Rules.new(compiled.content);app.game=game
 Draft.prepare_playtest(game,compiled.settings,0,291183,0)
 var before=canonical(game.save_data("camp"))
 var disk=FileAccess.get_file_as_string(app.save_path)
 app.show_formation();await process_frame
 var board=app.ui.find_child("FormationBoard",true,false)
 var picker=app.ui.find_child("FormationExitChoice",true,false)
 var focus=app.ui.find_child("FormationFocusStarts",true,false)
 var exits=game.Evac.points(game)
 assert(picker.item_count==3 and picker.get_item_text(1)=="Outer margin" and picker.get_item_text(2)=="Knife slit")
 assert(board.fog_active and not board.opening_sight.has(exits[0]))
 var contacts=board.enemy_markers.duplicate(true)
 for dimensions in [Vector2i(720,640),Vector2i(1440,900)]:
  viewport.size=dimensions;await process_frame;await process_frame
  assert(Rect2(Vector2.ZERO,Vector2(dimensions)).encloses(picker.get_global_rect()))
  focus.button_pressed=true
  assert(not board.map_area.has_point(exits[1]))
  picker.select(2);picker.item_selected.emit(2);await process_frame
  assert(not focus.button_pressed and board.map_area.has_point(exits[1]) and board.inspected_objective==exits[1])
  picker.select(1);picker.item_selected.emit(1)
  assert(board.inspected_objective==exits[0] and board.enemy_markers==contacts)
  picker.select(0);picker.item_selected.emit(0)
  assert(board.inspected_objective==Vector2i(-1,-1))
 assert(board.draft==game.deployment_slots() and canonical(game.save_data("camp"))==before and FileAccess.get_file_as_string(app.save_path)==disk)
 game.trials.flags.evacuation=false
 app.show_formation();await process_frame
 assert(app.ui.find_child("FormationExitChoice",true,false)==null)
 app.game=original
 print("PASS: named evacuation exits can be found from focused starts at two sizes without revealing foes, changing formation, or saving the battle")

func check_opening_fog(app,viewport):
 var tome=Draft.new();tome.load_storybook_template()
 # Place the keeper just inside Sera's sight from the front slot.
 tome.data.chapters[0].level.enemies[1].position=[10,9]
 var compiled=tome.compile()
 var original=app.game
 var game=Rules.new(compiled.content);app.game=game
 Draft.prepare_playtest(game,compiled.settings,0,239782,0)
 game.story_seen=["opening_0"]
 var before=canonical(game.save_data("camp"))
 var disk=FileAccess.get_file_as_string(app.save_path)
 app.show_formation();await process_frame
 var board=app.ui.find_child("FormationBoard",true,false)
 var picker=app.ui.find_child("FormationEnemyChoice",true,false)
 var inspector=app.ui.find_child("FormationInspector",true,false)
 var reach=app.ui.find_child("FormationAllReach",true,false)
 var keeper_tile=Vector2i(10,9)
 var keeper=board.preview_rules.living("enemy").filter(func(unit):return unit.name=="Red ink keeper")[0]
 assert(board.fog_active and not board.opening_sight.has(keeper_tile))
 assert(board.foes.is_empty() and board.enemy_markers.is_empty() and picker.item_count==1 and picker.disabled and reach.disabled)
 board.inspect_enemy(keeper.id)
 assert(not inspector.visible and board.inspected_id.is_empty() and board.danger.is_empty())
 var range_key=InputEventKey.new();range_key.keycode=KEY_R;range_key.pressed=true
 app._unhandled_input(range_key)
 assert(not board.show_all_reach and board.all_danger.is_empty())
 var sera=board.draft.find("sera")
 board.choose(sera);board.choose(0);await process_frame
 assert(board.opening_sight.has(keeper_tile) and board.enemy_markers.size()==1)
 assert(board.foes.size()==1 and picker.item_count==2 and not picker.disabled and not reach.disabled)
 assert(picker.get_item_metadata(1)==keeper.id and "Red ink keeper" in picker.get_item_text(1))
 board.foes[0].pressed.emit();await process_frame
 assert(inspector.visible and inspector.heading.text==keeper.name and picker.selected==1)
 app._unhandled_input(range_key)
 var actual=Rules.new(compiled.content)
 assert(actual.restore_save(before)=="camp" and actual.set_formation_order(board.draft))
 actual.start_battle()
 assert(board.opening_sight==actual.Fog.sight(actual))
 assert(board.contacts.map(func(unit):return unit.id)==actual.Fog.enemies(actual).map(func(unit):return unit.id))
 assert(board.danger==app.tactics.threatened_tiles(board.preview_rules,board.inspected_unit()))
 assert(board.all_danger==board.danger)
 for dimensions in [Vector2i(720,640),Vector2i(1440,900)]:
  viewport.size=dimensions;await process_frame;await process_frame
  assert(Rect2(Vector2.ZERO,Vector2(dimensions)).encloses(picker.get_global_rect()))
  assert(Rect2(Vector2.ZERO,Vector2(dimensions)).encloses(reach.get_global_rect()))
 board.restore_defaults();await process_frame
 assert(board.foes.is_empty() and picker.item_count==1 and not inspector.visible and board.all_danger.is_empty())
 assert(not board.has_node("PlanEnemy_"+keeper.id))
 assert(canonical(game.save_data("camp"))==before and FileAccess.get_file_as_string(app.save_path)==disk)
 game.trials.flags.fog=false
 app.show_formation();await process_frame
 board=app.ui.find_child("FormationBoard",true,false)
 picker=app.ui.find_child("FormationEnemyChoice",true,false)
 assert(not board.fog_active and board.opening_sight.is_empty() and board.foes.size()==7 and picker.item_count==8)
 app.game=original
 print("PASS: formation sight matches actual deployment, hides patrol markers, names and range, reacts to a scout swap, and preserves the live camp and its save")

func check_large_formation(app,viewport):
 var draft=Draft.new();draft.load_roads_between_template()
 var start=draft.index_for("council_roads")
 var level=draft.data.chapters[start].level
 var origin=Vector2i(4,20)
 var openings=[[6,20],[3,20],[3,21],[6,21],[3,22],[6,22]]
 for tile in openings:
  if not Draft.walkable(draft.battle_level(start),tile):draft.paint(level,Vector2i(tile[0],tile[1]),".")
  assert(draft.copy_placement(start,origin,Vector2i(tile[0],tile[1])).is_empty())
 assert(not draft.copy_placement(start,origin,Vector2i(3,23)).is_empty())
 assert(draft.playtest_problem(start).is_empty(),draft.playtest_problem(start))
 draft.data.settings.reset_pressure=true;draft.data.settings.section_restarts=true;draft.data.settings.permadeath=true
 var transferred=Draft.new();assert(transferred.decode(draft.encode()).is_empty())
 var compiled=transferred.compile()
 compiled.content.section_starts=[0,start]
 var preview=Rules.new(compiled.content)
 Draft.prepare_playtest(preview,compiled.settings,start,64190,2)
 preview.action_saves=true;preview.story_seen=["opening_"+str(start)]
 var selected=preview.available().filter(func(unit):return unit.id!="lyra").slice(0,12).map(func(unit):return unit.id)
 assert(selected.size()==12)
 preview.deployed=selected
 var required=preview.deployment_slots()
 assert(required.size()==12 and required.count("")==0 and "lyra" in required and selected.back() not in required)
 assert(preview.restore_save(canonical(preview.save_data("camp")))=="camp")
 var ordinary=app.game
 app.game=preview
 viewport.size=Vector2i(720,640)
 app.show_formation();await process_frame;await process_frame
 var board=app.ui.find_child("FormationBoard",true,false)
 assert(board.draft==required and board.slots.size()==12)
 assert(board.map_area==Rect2i(0,0,42,28))
 var focus=app.ui.find_child("FormationFocusStarts",true,false)
 focus.button_pressed=true;await process_frame;await process_frame
 assert(board.map_area.size.x<42 and board.map_area.size.y<28 and board.draft==required)
 assert(board.foes.any(func(foe):return not foe.visible))
 for slot in board.slots:
  var marker=slot.get_node("SlotNumber")
  assert(Rect2(Vector2.ZERO,slot.size).encloses(marker.get_rect()),"Slot %s label fits at %s"%( [marker.text,slot.size]))
  assert(board.map_rect.encloses(slot.get_rect()) and slot.size.x>=24.0)
 focus.button_pressed=false;await process_frame
 assert(board.map_area==Rect2i(0,0,42,28) and board.foes.all(func(foe):return foe.visible))
 var last=app.ui.find_child("FormationChoice12",true,false)
 var tenth=app.ui.find_child("FormationChoice10",true,false)
 var list=last.get_parent().get_parent().get_parent()
 list.scroll_vertical=int(list.get_v_scroll_bar().max_value)
 assert(list.scroll_vertical>0)
 var offset=list.scroll_vertical
 await process_frame
 var last_button=last.get_global_rect()
 tenth.pressed.emit();await process_frame;await process_frame
 assert(last.get_global_rect()==last_button and list.scroll_vertical==offset,"Selecting a slot keeps the other buttons under the pointer. Expected %s at %d, got %s at %d."%[last_button,offset,last.get_global_rect(),list.scroll_vertical])
 last.pressed.emit();await process_frame
 assert(list.scroll_vertical==offset and board.draft[9]==required[11] and board.draft[11]==required[9])
 var order=board.draft.duplicate()
 app.ui.find_child("ApplyFormation",true,false).pressed.emit()
 var restored=Rules.new(compiled.content)
 assert(restored.import_code(preview.export_code("camp"))=="camp" and restored.formation_order==order)
 app.deploy_company()
 while app.busy:
  app.chapter_card_skip=true;app.phase_skip=true;await process_frame
 var active=preview.living("player")
 assert(active.size()==12)
 for unit in active:
  var tile=level.deployment_positions[order.find(unit.id)]
  assert(preview.pos(unit)==Vector2i(tile[0],tile[1]))
 var before=canonical(preview.save_data("battle"))
 assert(restored.import_code(preview.export_code("battle"))=="battle" and canonical(restored.save_data("battle"))==before)
 var malformed=before.duplicate(true);malformed.formation_order.append("");assert(not restored.valid_save(malformed))
 malformed=before.duplicate(true);malformed.formation_order[10]=malformed.formation_order[11];assert(not restored.valid_save(malformed))
 var leader=active.filter(func(unit):return unit.id=="lyra")[0]
 leader.hp=0
 assert(preview.retry_battle() and preview.chapter==start and preview.trials.pressure==3)
 preview.start_battle()
 assert(preview.living("player").size()==12)
 app.game=ordinary
 print("PASS: twelve authored war-table starts, readable narrow deployment focus, persistent list scroll, precise high-slot swaps, portable saves, and a full company after retry")

func run():
 var viewport=SubViewport.new();viewport.size=Vector2i(1440,900);viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED;root.add_child(viewport)
 var app=load("res://main.tscn").instantiate();app.settings_path=""
 app.save_path=Shutdown.fixture_save("formation-ui","POEM_FORMATION_TEST_WORKSPACE")
 viewport.add_child(app);await process_frame
 app.preferences.values.combat="map";app.preferences.values.auto_end=false
 var layouts=0;var inspections=0;var jobs={};var staff=0;var warnings=0
 for dimensions in [Vector2i(720,640),Vector2i(1024,640),Vector2i(1280,720),Vector2i(1440,900)]:
  viewport.size=dimensions;await process_frame
  for chapter in range(12):
   app.game.new_campaign(true);app.game.chapter=chapter;app.game.deployed=app.game.available().slice(0,6).map(func(unit):return unit.id)
   app.game.trials.flags.hard_campaign=chapter%2==0;app.game.trials.flags.reset_pressure=true;app.game.trials.pressure=2
   for index in range(12):app.game.story_seen.append("opening_"+str(index))
   app.show_camp();await process_frame;assert(app.screen=="camp");assert(app.persist_campaign("camp"))
   var council_painting=app.ui.get_node("CouncilBackdrop").get_child(1).texture
   var before=canonical(app.game.save_data("camp"));var disk=FileAccess.get_file_as_string(app.save_path)
   app.ui.find_child("OpenFormation",true,false).pressed.emit();await process_frame;await process_frame
   var board=app.ui.find_child("FormationBoard",true,false);assert(app.screen=="formation" and board.draft==app.game.deployment_slots())
   assert(app.ui.get_node("FormationBackdrop").get_child(1).texture==council_painting and not app.world.visible)
   assert(app.world.process_mode==Node.PROCESS_MODE_DISABLED)
   assert(Rect2(Vector2.ZERO,Vector2(dimensions)).encloses(board.get_global_rect()) and Rect2(Vector2.ZERO,board.size).encloses(board.map_rect.grow(4)))
   for index in range(board.slots.size()):
    var button=board.slots[index]
    var choice=app.ui.find_child("FormationChoice"+str(index+1),true,false)
    var shortest_side=minf(button.size.x,button.size.y)
    assert(board.map_rect.encloses(button.get_rect()) and (shortest_side>=10.0 or is_equal_approx(shortest_side,10.0)),
     "Chapter %d at %s. Slot %s, tile %.2f, board %s."%[chapter+1,dimensions,button.get_rect(),board.cell_size,board.map_rect])
    assert(choice.size.y>=24 and not choice.disabled,"The list supplies a full-size target for small map markers")
    var unit=board.units.get(board.draft[index],{})
    var art=button.get_node("AllySprite").texture
    assert(art==(null if unit.is_empty() else app.map_catalog.preview_sprite(unit)),"Starting slots reuse their tactical sprites")
   for name in ["ApplyFormation","CancelFormation","DefaultFormation","FormationHint"]:
    var node=app.ui.find_child(name,true,false);assert(Rect2(Vector2.ZERO,Vector2(dimensions)).grow(1).encloses(node.get_global_rect()))
   var all_reach=app.ui.find_child("FormationAllReach",true,false);assert(not all_reach.button_pressed and board.all_danger.is_empty())
   assert(Rect2(Vector2.ZERO,Vector2(dimensions)).encloses(all_reach.get_global_rect()))
   var reach_key=InputEventKey.new();reach_key.keycode=KEY_R;reach_key.pressed=true;app._unhandled_input(reach_key)
   assert(all_reach.button_pressed and board.show_all_reach)
   reach_key.echo=true;app._unhandled_input(reach_key);assert(all_reach.button_pressed,"Held R does not flicker the preparation overlay")
   var expected_danger={}
   for enemy in board.preview_rules.living("enemy"):expected_danger.merge(app.tactics.threatened_tiles(board.preview_rules,enemy))
   assert(board.all_danger==expected_danger,"Combined preparation overlay includes every real enemy attack and excludes staff support")
   for index in range(board.slots.size()):
    var tile=board.chapter.deployment_positions[index];var slot=board.slots[index];var badge=slot.get_node("ThreatBadge")
    assert(badge.visible==expected_danger.has(Vector2i(tile[0],tile[1])),"Starting-tile warning remains legible above the opaque blue slot")
    if badge.visible:
     assert(Rect2(Vector2.ZERO,slot.size).encloses(badge.get_rect()) and "possible enemy attack" in slot.tooltip_text,
      "Chapter %d at %s. Badge %s, slot %s."%[chapter+1,dimensions,badge.get_rect(),slot.size]);warnings+=1

   var inspector=app.ui.find_child("FormationInspector",true,false);var selector=app.ui.find_child("FormationEnemyChoice",true,false)
   assert(Rect2(Vector2.ZERO,Vector2(dimensions)).encloses(selector.get_global_rect()))
   var enemies=board.preview_rules.living("enemy");assert(board.foes.size()==enemies.size() and selector.item_count==enemies.size()+1)
   for index in range(enemies.size()):
    var enemy=enemies[index];board.foes[index].pressed.emit();await process_frame
    assert(board.inspected_id==enemy.id and inspector.visible and inspector.heading.text==enemy.name and inspector.portrait.texture!=null)
    assert(selector.get_item_metadata(selector.selected)==enemy.id)
    assert(board.danger==app.tactics.threatened_tiles(board.preview_rules,enemy),"Preview reach uses current blockers, prepared positions and actual weapon range")
    assert(board.map_rect.encloses(board.foes[index].get_rect()))
    assert("HP %d/%d"%[enemy.hp,enemy.max_hp] in inspector.stats.text and board.preview_rules.item_for(enemy).name in inspector.item.text)
    for tile in board.danger:assert(board.preview_rules.terrain(tile) not in ["#","~"])
    if enemy.weapon=="staff":
     assert(board.danger.is_empty() and "HEAL" in inspector.stats.text and "cannot attack" in inspector.behavior.text);staff+=1
    for label in [inspector.heading,inspector.job,inspector.item,inspector.stats,inspector.behavior]:
     assert(label.get_line_count()<=label.get_visible_line_count() and label.get_global_rect().end.x<=dimensions.x-28,"Enemy detail text stays within the preparation column")
    for slot_index in range(board.slots.size()):
     var tile=board.chapter.deployment_positions[slot_index];var point=Vector2i(tile[0],tile[1])
     assert(board.slots[slot_index].get_node("ThreatBadge").visible==(board.danger.has(point) or board.all_danger.has(point)))
    jobs[enemy.job]=true;inspections+=1
   selector.select(1);selector.item_selected.emit(1);assert(board.inspected_id==enemies[0].id)
   var selected_reach=board.danger.duplicate();all_reach.button_pressed=false
   assert(board.all_danger.is_empty() and board.danger==selected_reach,"Turning off combined reach retains the inspected enemy's coverage")
   all_reach.button_pressed=true;assert(board.all_danger==expected_danger)
   assert(canonical(app.game.save_data("camp"))==before and FileAccess.get_file_as_string(app.save_path)==disk,"Enemy inspection never advances or saves the live campaign")
   board.slots[0].pressed.emit();app.ui.find_child("FormationChoice6",true,false).pressed.emit()
   assert(board.selected==-1 and board.draft[5]==before.deployed[0] and board.inspected_id.is_empty() and board.danger.is_empty() and not inspector.visible)
   var clone=Rules.new();assert(clone.restore_save(before)=="camp" and clone.set_formation_order(board.draft));clone.start_battle()
   expected_danger.clear()
   for enemy in clone.living("enemy"):expected_danger.merge(app.tactics.threatened_tiles(clone,enemy))
   assert(board.all_danger==expected_danger,"A position swap refreshes reach against the new blockers and prepared raider positions")
   assert(board.enemy_markers==clone.living("enemy").map(func(unit):return {"position":[unit.x,unit.y],"name":unit.name,"job":unit.job}),"Preview includes Hard reinforcements and raiders after pressure, using the draft's real starting positions")
   assert(canonical(app.game.save_data("camp"))==before and FileAccess.get_file_as_string(app.save_path)==disk,"Swapping a draft never changes live campaign, RNG, ledger or disk")
   app.ui.find_child("DefaultFormation",true,false).pressed.emit();assert(board.draft==board.defaults)
   board.slots[0].pressed.emit();board.slots[5].pressed.emit()
   var weak=weakref(board);var escape=InputEventKey.new();escape.keycode=KEY_ESCAPE;escape.pressed=true;app._unhandled_input(escape);await process_frame
   assert(app.screen=="camp" and weak.get_ref()==null and canonical(app.game.save_data("camp"))==before and FileAccess.get_file_as_string(app.save_path)==disk)
   layouts+=1
 assert(jobs.size()==8 and staff>0 and warnings>0,"Every enemy class, including optional healers, is inspectable")
 app.game.new_campaign(true);app.game.action_saves=true
 for index in range(12):app.game.story_seen.append("opening_"+str(index))
 app.show_camp();app.show_formation();await process_frame
 var board=app.ui.find_child("FormationBoard",true,false)
 board.slots[0].grab_focus();await process_frame
 var key=InputEventKey.new();key.keycode=KEY_ENTER;key.pressed=true;viewport.push_input(key,true)
 key=InputEventKey.new();key.keycode=KEY_ENTER;key.pressed=false;viewport.push_input(key,true)
 assert(board.selected==0,"Keyboard selects the focused starting tile")
 var click_point=board.slots[5].get_global_rect().get_center()
 var motion=InputEventMouseMotion.new();motion.position=click_point;viewport.push_input(motion,true)
 for pressed in [true,false]:
  var mouse=InputEventMouseButton.new();mouse.position=click_point;mouse.button_index=MOUSE_BUTTON_LEFT;mouse.pressed=pressed;viewport.push_input(mouse,true)
 var draft=board.draft.duplicate();assert(draft[0].is_empty() and draft[5]=="lyra","Pointer completes the swap into an empty tile")
 app.ui.find_child("ApplyFormation",true,false).pressed.emit();assert(app.screen=="camp" and app.game.formation_order==draft)
 var saved=Rules.new();assert(saved.load_game(app.save_path)=="camp" and saved.formation_order==draft)
 app.deploy_company()
 while app.busy:
  app.chapter_card_skip=true;app.phase_skip=true;await process_frame
 assert(app.screen=="battle" and app.world.visible and app.world.process_mode!=Node.PROCESS_MODE_DISABLED)
 for unit in app.game.living("player"):
  var point=app.game.info().deployment_positions[draft.find(unit.id)];assert(app.game.pos(unit)==Vector2i(point[0],point[1]))
 var battle=canonical(app.game.save_data("battle"));assert(saved.load_game(app.save_path)=="battle" and canonical(saved.save_data("battle"))==battle)
 await check_large_formation(app,viewport)
 await check_opening_fog(app,viewport)
 await check_exit_planning(app,viewport)
 await check_kingsroad_routes(app,viewport)
 await check_dispatch_planning(app,viewport)
 await check_aqueduct_planning(app,viewport)
 await check_reddeep_planning(app,viewport)
 await check_crown_relief(app,viewport)
 await check_engine_stairs(app,viewport)
 await check_pella_testimony(app,viewport)
 await Shutdown.dispose(app);viewport.queue_free();await process_frame
 print("PASS: %d actual formation layouts, %d enemy inspections across eight classes, staff exclusions, exact individual/combined threat overlays, %d threatened-slot badges and held-R protection; camp buttons; occupied/empty swaps, Hard/pressure preview, default reset, Escape cancellation, untouched draft saves/RNG, keyboard/pointer swap, explicit Apply round trip and real deployment"%[layouts,inspections,warnings])
 quit()
