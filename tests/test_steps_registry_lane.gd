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
 map.free();arena.free()
 print("PASS: Charter Steps’ independent outer lane, original two-standard defense, Hard relief with and without the seal, older reserve IDs, saved order and archive testimony")
 await verify_procession(draft,edition)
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
