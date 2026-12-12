extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Scenery=preload("res://scripts/scenery.gd")
const Tactics=preload("res://scripts/tactics.gd")
const Shutdown=preload("res://tests/helpers/game_shutdown.gd")

func _initialize():call_deferred("run")

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty(),draft.playtest_problem())
 var edition=draft.compile()
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"steps_registry_lane",Rules.DEFAULT_COMBAT_SEED) and game.valid_save(game.save_data("battle")))
 assert(game.board_size()==Vector2i(38,24) and game.capture_tiles()==[Vector2i(13,2),Vector2i(6,3)])
 var level=game.info().duplicate(true)
 for y in range(11):level.map[y]=level.map[y].substr(0,8)+"#"+level.map[y].substr(9)
 level.map[4]=level.map[4].substr(0,13)+"#####"+level.map[4].substr(18)
 var desk=Vector2i(18,12)
 assert(draft.route_from_deployment(level,desk) and draft.route_between(level,game.objective_position(),[desk]))
 assert(game.capture_tiles().all(game.ally_holds_standard) and game.result().is_empty())

 var example=game.export_code("battle")
 var unchanged=Rules.new(edition.content)
 assert(unchanged.import_code(example)=="battle")
 unchanged.begin_enemy_phase()
 assert(unchanged.standard_hold_turn==1 and unchanged.living("enemy").any(func(unit):return unit.name=="East watch relief" and unit.id=="enemy_8"))
 var old=game.save_data("battle").duplicate(true)
 old.units=old.units.filter(func(unit):return unit.name!="Registry steward")
 var old_wave=old.enemy_waves.filter(func(wave):return wave.unit.name=="East watch relief")[0]
 old_wave.unit.id="enemy_6"
 assert(unchanged.restore_save(old)=="battle")
 unchanged.begin_enemy_phase()
 assert(unchanged.at(Vector2i(13,9)).id=="enemy_6")

 var site=game.site_events_at(desk)[0]
 var arden=game.living("player").filter(func(unit):return unit.id=="recruit_arden")[0]
 assert(game.move_unit(arden,desk) and game.wait_unit(arden))
 var scenery=Scenery.new();scenery.batching_enabled=false
 var map=Node3D.new();root.add_child(map);scenery.landscape(map,game)
 var seal=map.get_node("EastWatchRegistry/TownSeal")
 var shelter=map.get_node("EastWatchRegistry/RegistryShelter")
 var canvas=shelter.get_node("RegistryCanvas")
 assert(shelter.find_children("PostFooting*","MeshInstance3D",false,false).size()==2)
 assert(shelter.find_children("CantileverBrace*","MeshInstance3D",false,false).size()==2)
 var covering=canvas.mesh.get_aabb()
 var tile_in_shelter=shelter.to_local(Vector3(desk.x,0,desk.y))
 assert(tile_in_shelter.z>covering.end.z+.05,"The registry shelter leaves the action tile’s center uncovered")
 assert(covering.position.y>seal.position.y and covering.position.z<seal.position.z and covering.end.z>seal.position.z,"The overhanging cloth shelters the seal and roll")
 assert(not seal.visible)
 assert(game.complete_site_scene(site).intercepted=="East watch relief")
 scenery.CharterSteps.refresh_registry(map,game,site)
 assert(seal.visible)
 var restored=Rules.new(edition.content)
 assert(restored.import_code(game.export_code("battle"))=="battle")
 restored.begin_enemy_phase()
 assert(restored.standard_hold_turn==1 and restored.living("enemy").all(func(unit):return unit.name!="East watch relief"))
 assert(restored.result().is_empty())
 restored.next_player_turn()
 assert(restored.result()=="victory" and Draft.Outcomes.lines(edition.story,draft.index_for("archive"),"opening",restored.story_seen).any(func(line):return "first dry step" in line.text))
 var context=scenery.combat_context(restored,{"x":18,"y":12},{"x":17,"y":10})
 var arena=Node3D.new();root.add_child(arena);scenery.battle_landscape(arena,Vector3.ZERO,context)
 assert(context.council.registry.signed and arena.get_node("EastWatchRegistry/TownSeal").visible)
 var close_canvas=arena.get_node("EastWatchRegistry/RegistryShelter/RegistryCanvas")
 assert(close_canvas.mesh==canvas.mesh and close_canvas.material_override==canvas.material_override)
 map.free();arena.free()
 print("PASS: Charter Steps’ independent outer lane, original two-standard defense, Hard relief with and without the seal, older reserve IDs, saved order and archive testimony")
 await verify_procession(draft,edition)
 await verify_clerks_entrance(draft)
 quit()

func verify_procession(draft,edition: Dictionary):
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"steps_procession_gate",Rules.DEFAULT_COMBAT_SEED))
 var gate=Vector2i(30,15)
 var linnet=game.at(Vector2i(27,15))
 var escort=game.Civilians.active(game)[0]
 var origin=game.Civilians.position(game,escort)
 var shelter=game.Civilians.point(escort.escort.shelter)
 var winch=game.StaffArts.latch_targets(game,linnet)[0]
 assert(winch.id=="procession_gate" and game.terrain(gate)=="#")
 var routes=Tactics.new()
 var closed=routes.distance_field(game,game.Civilians.WALKER,[shelter])[origin]
 assert(closed==16 and game.Civilians.next_tile(game,escort)!=gate)
 var opened=game.release_latch(linnet,winch)
 assert(opened.has("opened") and game.Winch.point(opened.opened)==gate and game.terrain(gate)=="p")
 assert(linnet.acted and linnet.weapon_uses[linnet.item]==0)
 assert(routes.distance_field(game,game.Civilians.WALKER,[shelter])[origin]==4)
 var guarded=Rules.new(edition.content)
 var unguarded=Rules.new(edition.content)
 for restored in [guarded,unguarded]:
  assert(restored.import_code(game.export_code("battle"))=="battle" and restored.terrain(gate)=="p")
 var sable=unguarded.at(Vector2i(29,14))
 assert(unguarded.move_unit(sable,Vector2i(28,14)) and unguarded.wait_unit(sable))
 unguarded.begin_enemy_phase()
 assert(unguarded.next_player_turn()[0].status=="taken")
 for step in range(4):
  guarded.begin_enemy_phase()
  var update=guarded.next_player_turn()[0]
  assert(update.to==origin+Vector2i(step+1,0) and update.status==("safe" if step==3 else "moving"))
 assert(guarded.Civilians.active(guarded).is_empty() and guarded.result().is_empty())

 var outcomes=edition.story
 var archive=draft.index_for("archive")
 assert(Draft.Outcomes.lines(outcomes,archive,"opening",guarded.story_seen).any(func(line):return line.text.contains("both names for the lane")))
 assert(Draft.Outcomes.lines(outcomes,archive,"opening",unguarded.story_seen).any(func(line):return line.text.contains("receipt for the cloth")))
 var scenery=Scenery.new();scenery.batching_enabled=false
 var field=Node3D.new();root.add_child(field);scenery.landscape(field,guarded)
 assert(field.has_node("ProcessionReadersPorch/ReaderStoop") and field.find_children("ProcessionCourtWall*","Node3D",false,false).size()==21)
 var panel=field.get_node("CouncilSideGate_procession_gate/GateLeafRight")
 assert(panel.rotation.y>1.0)
 var arena=Node3D.new();root.add_child(arena)
 var context=scenery.combat_context(guarded,{"x":29,"y":15},{"x":29,"y":16})
 scenery.battle_landscape(arena,Vector3.ZERO,context)
 assert(context.council.gate.id=="procession_gate" and context.council.gate.opened and arena.has_node("ProcessionReadersPorch/ReaderStoop"))
 field.free();arena.free()
 print("PASS: a three-tile Latch cast cuts the reader’s route from sixteen steps to four, protected and detained outcomes carry forward, and the gate remains open after reload")
 await verify_readers_stair(draft,edition,guarded,unguarded)

func verify_readers_stair(draft,edition: Dictionary,guarded,unguarded):
 var archive=draft.index_for("archive")
 for battle in [guarded,unguarded]:
  assert(battle.finish_chapter() and battle.chapter==archive)
 var approach=guarded.forward_approach(guarded.info(),guarded.story_seen)
 assert(approach.name=="Readers’ stair" and unguarded.forward_approach(unguarded.info(),unguarded.story_seen).is_empty())
 await verify_archive_prisoner(draft,edition,guarded,unguarded)
 var final_chapter=draft.index_for("council_roads")
 for battle in [guarded,unguarded]:
  var lines=Draft.Outcomes.lines(edition.story,final_chapter,"closing",battle.story_seen)
  assert(lines.any(func(line):return line.text.contains("runner may come from either end"))==(battle==guarded))
 var loaded_draft=Draft.new()
 assert(loaded_draft.decode(draft.encode()).is_empty() and loaded_draft.playtest_problem().is_empty())
 assert(loaded_draft.compile().content.chapters[archive].forward_approach==approach)
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"archive_readers_stair",Rules.DEFAULT_COMBAT_SEED))
 assert(game.deployment_slots().slice(4)==["nell","recruit_tem"])
 game.story_seen.append("opening_"+str(archive))

 var app=load("res://main.tscn").instantiate()
 var save_path="/private/tmp/poem-readers-stair-%d.json"%Time.get_ticks_usec()
 app.settings_path="";app.save_path=save_path
 root.add_child(app);await process_frame
 app.game=game;app.story=edition.story
 app.show_formation();await process_frame
 var base=game.save_data("camp").duplicate(true)
 var board=app.ui.find_child("FormationBoard",true,false)
 var toggle=app.ui.find_child("FormationForwardApproach",true,false)
 var case_tile=Vector2i(29,16)
 var nell=board.preview_rules.at(Vector2i(2,3))
 assert(nell.id=="nell")
 var long_route=Tactics.new().distance_field(board.preview_rules,nell,[case_tile])[Vector2i(2,3)]
 toggle.button_pressed=true
 assert(board.start_tiles.slice(4).map(Rules.Winch.point)==[Vector2i(27,14),Vector2i(27,15)])
 assert(board.preview_rules.at(Vector2i(27,14)).id=="nell" and game.save_data("camp")==base)
 app.ui.find_child("CancelFormation",true,false).pressed.emit()
 assert(game.save_data("camp")==base and not game.forward_deployment)
 app.show_formation();await process_frame
 app.ui.find_child("FormationForwardApproach",true,false).button_pressed=true
 app.ui.find_child("ApplyFormation",true,false).pressed.emit()
 var battle=Rules.new(edition.content)
 assert(battle.load_game(save_path)=="camp" and battle.forward_deployment)
 battle.start_battle()
 assert(battle.at(Vector2i(2,1)).id=="lyra" and battle.at(Vector2i(27,15)).id=="recruit_tem")
 nell=battle.at(Vector2i(27,14))
 assert(long_route>=30 and battle.reachable(nell)[case_tile]==4)
 assert(battle.terrain(Vector2i(26,16))=="#" and battle.move_unit(nell,case_tile))
 var chest=battle.Treasure.unopened(battle).filter(func(site):return site.id=="counterproof_box")[0]
 assert(battle.Treasure.open_chest(battle,nell,chest) and battle.turn==1)
 var resumed=Rules.new(edition.content)
 assert(resumed.import_code(battle.export_code("battle"))=="battle" and resumed.forward_deployment)
 assert(chest not in resumed.Treasure.unopened(resumed) and resumed.rewind.use(resumed))
 assert(resumed.at(Vector2i(27,14)).id=="nell" and chest in resumed.Treasure.unopened(resumed))
 var scenery=Scenery.new();scenery.batching_enabled=false
 var field=Node3D.new();root.add_child(field);scenery.landscape(field,resumed)
 assert(field.has_node("ReadersStair"));field.free()
 await Shutdown.dispose(app)
 for path in [save_path,save_path+".bak"]:DirAccess.remove_absolute(path)
 print("PASS: Anwen unlocks the Archive split, Nell can secure the copper before the raid without breaching the partition, and the battle transfer, recall, editor and closing preserve the route")

func verify_archive_prisoner(draft,edition: Dictionary,sheltered,detained):
 var archive=draft.index_for("archive");var finale=draft.index_for("council_roads")
 var pen=Vector2i(13,17);var stair=Vector2i(13,20)
 for branch in [sheltered,detained]:
  branch.start_battle()
  assert(branch.Civilians.detained(branch).size()==(1 if branch==detained else 0))
  assert(branch.Civilians.active(branch).all(func(site):return site.id!="anwen_vault"))
 assert(detained.Civilians.position(detained,detained.Civilians.detained(detained)[0])==pen)
 detained.trials.flags.civilians=false;detained.start_battle()
 assert(detained.Civilians.detained(detained).is_empty() and detained.Civilians.held(archive,"anwen_vault") not in detained.story_seen)

 var game=Rules.new(edition.content)
 assert(Debug.start(game,"archive_anwen",Rules.DEFAULT_COMBAT_SEED))
 var prisoner=game.Civilians.detained(game)[0]
 var taken=game.Civilians.taken(archive,prisoner.id);var held=game.Civilians.held(archive,prisoner.id)
 var released=game.Civilians.freed(archive,prisoner.id);var rescued=game.site_scene_token(prisoner)
 var opening=game.save_data("battle").duplicate(true)
 var imported=Rules.new(edition.content)
 assert(imported.import_code(game.export_code("battle"))=="battle" and imported.Civilians.detained(imported).size()==1)
 var broken_history=opening.duplicate(true)
 broken_history.story_seen.erase(Rules.Outcomes.token(archive-1,"@detained_procession_reader"))
 assert(not imported.valid_save(broken_history))

 var app=load("res://main.tscn").instantiate();app.settings_path=""
 app.save_path="/private/tmp/poem-archive-anwen-%d.json"%Time.get_ticks_usec()
 root.add_child(app);await process_frame
 app.game=game;app.story=edition.story;app.preferences.values.auto_end=false
 app.make_map();app.show_battle()
 assert(app.pieces.has_node("Civilian_anwen_vault"))
 var saved_era=Rules.new(app.roads_between_campaign().content)
 var last_release=opening.duplicate(true)
 last_release.erase("rewind")
 last_release.campaign_id="e561d165e34c120e7df180e6259c693eaa081133684ea7289e2976e34b28f863"
 last_release.story_seen.erase(taken);last_release.story_seen.erase(held)
 assert(saved_era.restore_save(last_release)=="battle" and saved_era.Civilians.detained(saved_era).is_empty())
 assert(saved_era.Civilians.active(saved_era).all(func(site):return site.id!=prisoner.id))

 var sentry=game.at(Vector2i(12,17));var tem=game.at(Vector2i(12,19))
 assert(game.can_attack(tem,sentry) and not game.combat(tem,sentry).is_empty())
 assert(sentry.hp==0 and game.result().is_empty())
 app.refresh_pieces()
 app.click_tile(pen)
 assert(app.side.find_children("*","Button",true,false).any(func(button):return button.text=="Free Anwen"))
 await app.free_civilian(prisoner)
 assert(released in game.story_seen and held not in game.story_seen and taken not in game.story_seen)
 assert(app.pieces.has_node("OpenedPen_anwen_vault") and game.at(pen).acted)
 assert(imported.load_game(app.save_path)=="battle" and imported.Civilians.position(imported,prisoner)==pen)
 assert(imported.rewind.use(imported) and imported.Civilians.is_held(imported,prisoner) and not imported.at(pen).acted)
 for step in range(1,4):
  game.begin_enemy_phase()
  var arrival=game.next_player_turn().filter(func(update):return update.id==prisoner.id)[0]
  assert(arrival.to==Vector2i(pen.x,pen.y+step) and arrival.status==("safe" if step==3 else "moving"))
 assert(rescued in game.story_seen and game.result().is_empty() and game.finish_chapter())
 var lines=Draft.Outcomes.lines(edition.story,finale,"opening",game.story_seen)
 assert(lines.any(func(line):return line.text.contains("eleventh bell")))
 var early=Rules.new(edition.content);assert(early.restore_save(opening)=="battle" and early.finish_chapter())
 for branch in [game,early]:
  assert(branch.chapter==finale)
  branch.start_battle()
  var levy=branch.enemy_waves.filter(func(wave):return wave.unit.name=="Terrace levy")[0]
  assert(levy.turn==(11 if branch==game else 9) and levy.phase=="enemy")
  assert(not Draft.Outcomes.lines(edition.story,finale,"opening",branch.story_seen).is_empty())
  branch.turn=9;branch.begin_enemy_phase()
  assert(branch.living("enemy").any(func(foe):return foe.name=="Terrace levy")== (branch==early))
  if branch==game:
   branch.next_player_turn()
   branch.turn=11;branch.begin_enemy_phase()
   assert(branch.living("enemy").any(func(foe):return foe.name=="Terrace levy"))

 var editor=preload("res://scripts/campaign_editor.gd").new();editor.draft=draft;editor.selected=archive
 var panel=VBoxContainer.new();root.add_child(panel)
 var chapter=draft.data.chapters[archive]
 editor.build_outcomes(panel,chapter)
 var beat_index=chapter.outcomes.find_custom(func(beat):return beat.get("prisoner","")==prisoner.id)
 var pick=panel.find_child("OutcomePrisoner"+str(beat_index),true,false)
 assert(pick.get_item_metadata(pick.selected)==prisoner.id)
 var option=pick.selected
 pick.item_selected.emit(0);assert(not chapter.outcomes[beat_index].has("prisoner"))
 pick.item_selected.emit(option);assert(chapter.outcomes[beat_index].prisoner==prisoner.id)
 var copied=Draft.new();assert(copied.decode(draft.encode()).is_empty() and copied.playtest_problem().is_empty())
 assert(copied.compile().content.chapters[archive].site_scenes.any(func(site):return site.id==prisoner.id and site.opening_detention==prisoner.opening_detention))
 editor.free();panel.free()
 var save_path: String=app.save_path
 await Shutdown.dispose(app)
 for path in [save_path,save_path+".bak"]:DirAccess.remove_absolute(path)
 print("PASS: Anwen reaches the Archive pen only from detention, the release and escort survive reload and phase recall, and shelter delays the Terrace levy from phase 9 to 11")


func verify_clerks_entrance(draft):
 var app=load("res://main.tscn").instantiate()
 app.settings_path=""
 root.add_child(app);await process_frame
 var edition=app.roads_between_campaign()
 await Shutdown.dispose(app)
 var steps=draft.index_for("steps")
 var mill=draft.index_for("mill")
 var token=Rules.Outcomes.token(mill,"@ally_talk_watch_signature")
 var level=edition.content.chapters[steps]
 assert(Rules.forward_approaches(level,[]).is_empty())
 var approach=Rules.forward_approach(level,[token],token)
 assert(approach.name=="Clerk’s entrance" and approach.positions.map(Rules.Winch.point)==[Vector2i(14,12),Vector2i(15,12)])
 assert(not Rules.Outcomes.lines(edition.story,steps,"opening",[]).any(func(line):return "holds the side door" in line.text))
 assert(Rules.Outcomes.lines(edition.story,steps,"opening",[token]).any(func(line):return "holds the side door" in line.text))

 var game=Rules.new(edition.content)
 assert(Debug.start(game,"steps_clerks_entrance",Rules.DEFAULT_COMBAT_SEED) and token in game.story_seen)
 assert(game.valid_save(game.save_data("camp")) and not game.forward_deployment)
 var west=game.deployment_tiles().duplicate(true)
 game.forward_deployment=true;game.forward_approach_token=token
 assert(game.deployment_tiles().slice(0,4)==west.slice(0,4))
 game.start_battle()
 assert(game.at(Vector2i(14,12)).id=="recruit_arden" and game.at(Vector2i(15,12)).id=="recruit_tem")
 assert(game.at(Vector2i(2,2)).id=="lyra")
 assert(game.capture_tiles()==[Vector2i(13,2),Vector2i(6,3)])
 var restored=Rules.new(edition.content)
 assert(restored.import_code(game.export_code("battle"))=="battle" and restored.deployment_approach().token==token)
 var desk=Vector2i(18,12)
 var arden=restored.at(Vector2i(14,12))
 var tem=restored.at(Vector2i(15,12))
 assert(restored.move_unit(tem,Vector2i(15,11)) and restored.wait_unit(tem))
 assert(restored.move_unit(arden,desk) and restored.wait_unit(arden))
 assert(restored.complete_site_scene(restored.site_events_at(desk)[0]).intercepted=="East watch relief")
 assert(restored.enemy_waves.all(func(wave):return wave.unit.name!="East watch relief"))
 for battle in [game,restored]:
  battle.FieldAssists.place(battle,battle.at(Vector2i(2,2)),Vector2i(13,2))
  battle.FieldAssists.place(battle,battle.at(Vector2i(2,3)),Vector2i(6,3))
  battle.begin_enemy_phase()
  assert(battle.turn==1 and battle.standard_hold_turn==1)
  assert(battle.living("enemy").any(func(unit):return unit.name=="East watch relief")== (battle==game))

 var old=Rules.new(edition.content)
 assert(Debug.start(old,"steps_registry_lane",Rules.DEFAULT_COMBAT_SEED))
 old.story_seen.append(token)
 var old_save=old.save_data("battle")
 old_save.campaign_id="b89e6ef04076ab052a55f7c542db83be33203834c3b930be55ecb05bac616238"
 assert(old_save.layout_signature=="18942a9954e443159c26e921a1ce0d4ef7b497c9660f643433de8bf9cb2cbdcf")
 assert(restored.restore_save(old_save)=="battle" and not restored.forward_deployment)
 assert(restored.at(Vector2i(18,13)).id=="recruit_arden")
 print("PASS: the mill testimony opens two forward slots at Charter Steps, the watch roll stops relief when both flags are held, and prior active battles keep their formations")
