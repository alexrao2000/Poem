extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Scenery=preload("res://scripts/scenery.gd")
const Tactics=preload("res://scripts/tactics.gd")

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
 verify_procession(draft,edition)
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
