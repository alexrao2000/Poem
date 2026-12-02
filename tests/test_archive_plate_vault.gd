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
 assert(Debug.start(game,"archive_plate_vault",Rules.DEFAULT_COMBAT_SEED) and game.valid_save(game.save_data("battle")))
 assert(game.board_size()==Vector2i(38,26) and game.objective_position()==Vector2i(14,4))
 var chest=game.info().site_scenes.filter(func(site):return site.id=="type_case")[0]
 var raid_exit=Vector2i(chest.chest.raid.exit[0],chest.chest.raid.exit[1])
 assert(raid_exit==Vector2i(37,10) and game.terrain(Vector2i(7,4))=="=" and game.terrain(Vector2i(7,7))=="=")
 var level=game.info().duplicate(true)
 for y in range(11):level.map[y]=level.map[y].substr(0,8)+"~"+level.map[y].substr(9)
 assert(draft.route_from_deployment(level,game.objective_position()),"The deep crossing reaches Brann with the old aisles closed")
 level.map[20]=level.map[20].substr(0,8)+"~"+level.map[20].substr(9)
 assert(not draft.route_from_deployment(level,game.objective_position()))
 var key=game.Outcomes.token(draft.index_for("steps"),"east_watch_roll")
 var bridge=Vector2i(8,14)
 var landing=Vector2i(9,17)
 var tem=game.living("player").filter(func(unit):return unit.id=="recruit_tem")[0]
 var examiner=game.living("enemy").filter(func(unit):return unit.name=="Plate vault examiner")[0]
 assert(game.terrain(bridge)=="=" and game.terrain(Vector2i(8,20))=="=")
 var copy=Rules.new(edition.content)
 assert(copy.import_code(game.export_code("battle"))=="battle" and copy.terrain(bridge)=="=")
 copy.story_seen.erase(key)
 var scout=copy.living("player").filter(func(unit):return unit.id==tem.id)[0]
 assert(copy.terrain(bridge)=="~" and copy.movement_path(scout,landing).is_empty())
 var route=game.movement_path(tem,landing)
 assert(bridge in route and game.move_unit(tem,landing) and game.distance(tem,examiner)==3 and game.can_attack(tem,examiner))

 var scenery=Scenery.new();scenery.batching_enabled=false
 var map=Node3D.new();root.add_child(map);scenery.landscape(map,game)
 var sheet=map.get_node("PlateProofTable/ProofSheet")
 assert(sheet.visible and map.has_node("ArchiveBridge_8_14") and map.has_node("ArchiveBridge_8_20"))
 var arena=Node3D.new();root.add_child(arena)
 var context=scenery.combat_context(game,tem,examiner)
 scenery.battle_landscape(arena,Vector3.ZERO,context)
 var room=arena.get_node("DrownedArchive")
 assert(room.has_node("VaultRearWall") and room.has_node("VaultCeiling") and room.has_node("PlateVaultIntake"))
 assert(room.has_node("PlateProofTable/CopperSurvey") and not room.has_node("PaintedLongView"))
 var proof=game.site_events_at(Vector2i(12,18))[0]
 game.begin_enemy_phase();game.next_player_turn()
 assert(game.move_unit(tem,Vector2i(12,18)) and game.wait_unit(tem))
 game.complete_site_scene(proof)
 scenery.Workrooms.refresh_proof(map,game,proof)
 assert(not sheet.visible and game.site_scene_token(proof) in game.story_seen)
 assert(copy.import_code(game.export_code("battle"))=="battle" and copy.terrain(bridge)=="=")
 assert(Draft.Outcomes.lines(edition.story,game.chapter,"closing",copy.story_seen).any(func(line):return "copper proof" in line.text))
 map.free();arena.free()
 print("PASS: the Archive keeps its old aisles, deep crossing, Charter Steps gangway, physical vault, and the copper proof carried into the closing scene")
 verify_counterproof(draft,edition)
 await verify_legacy_archive(draft)
 quit()

func verify_counterproof(draft,edition: Dictionary):
 var held=Rules.new(edition.content)
 assert(Debug.start(held,"archive_counterproof",Rules.DEFAULT_COMBAT_SEED))
 var wall=held.Barriers.closed(held)[0]
 var site=held.Treasure.unopened(held)[0]
 var approach=Vector2i(29,16)
 var mara=held.at(Vector2i(25,15))
 var nell=held.at(Vector2i(25,16))
 assert(wall.id=="stack_partition" and site.id=="counterproof_box")
 assert(not held.reachable(nell).has(approach))
 var loss=Rules.new(edition.content)
 assert(loss.import_code(held.export_code("battle"))=="battle")
 assert(held.Barriers.strike(held,mara,wall.id).left==0 and mara.acted)
 assert(held.terrain(Vector2i(26,16))=="p" and held.reachable(nell)[approach]==4)
 var before=held.Workshop.ingots(held)
 assert(held.move_unit(nell,approach) and held.Treasure.open_chest(held,nell,site))
 assert(nell.acted and held.Workshop.ingots(held)==before+2)
 var protected=Rules.new(edition.content)
 assert(protected.import_code(held.export_code("battle"))=="battle")
 assert(protected.terrain(Vector2i(26,16))=="p" and protected.Treasure.unopened(protected).is_empty())

 var planner=Tactics.new()
 loss.begin_enemy_phase()
 var courier=loss.at(Vector2i(34,16))
 var choice=planner.plan(loss,courier)
 assert(choice.action=="chest_raid" and choice.position==Vector2i(30,16))
 assert(planner.apply_plan(loss,courier,choice).is_empty() and loss.Raids.state(loss,site)=="carried")
 var escaped=Rules.new(edition.content)
 assert(escaped.import_code(loss.export_code("battle"))=="battle")
 var runner=escaped.at(Vector2i(30,16))
 assert(escaped.Raids.destination(escaped,site)==Vector2i(37,18))
 for step in range(3):
  escaped.next_player_turn();escaped.begin_enemy_phase()
  var move=planner.plan(escaped,runner)
  assert(planner.apply_plan(escaped,runner,move).is_empty())
  if escaped.Raids.state(escaped,site)=="escaped":break
 assert(escaped.Raids.state(escaped,site)=="escaped" and runner not in escaped.units)
 assert(escaped.Workshop.ingots(escaped)==before)

 var finale=draft.index_for("council_roads")
 var ford=Vector2i(18,13)
 for game in [protected,escaped]:
  var retrieved=game==protected
  game.chapter=finale
  assert(game.terrain(ford)==("=" if retrieved else "~"))
  var chapter=Draft.Outcomes.lines(edition.story,finale,"opening",game.story_seen)
  assert(chapter.any(func(line):return line.text.contains("old stones hold" if retrieved else "blank on the survey")))

 var scenery=Scenery.new();scenery.batching_enabled=false
 var field=Node3D.new();root.add_child(field);scenery.landscape(field,held)
 assert(field.has_node("CopperEngravingBench/PracticePlate") and field.has_node("FieldBarrier_stack_partition/SurvivingPost"))
 var context=scenery.combat_context(held,{"x":29,"y":16},{"x":34,"y":16})
 var arena=Node3D.new();root.add_child(arena);scenery.battle_landscape(arena,Vector3.ZERO,context)
 assert(arena.has_node("DrownedArchive/StackHallIntake") and arena.has_node("DrownedArchive/CopperEngravingBench"))
 assert(not arena.has_node("DrownedArchive/PlateVaultIntake"))
 field.free();arena.free()
 print("PASS: Mara breaches the wall, Nell saves two ingots, the courier can escape on a saved route, and the copper proof opens an alternate crossing on the final chart")

func verify_legacy_archive(draft):
 var app=load("res://main.tscn").instantiate()
 app.settings_path=""
 root.add_child(app);await process_frame
 var current=app.roads_between_campaign().content
 var older=current.duplicate(true)
 var index=draft.index_for("archive")
 var previous="53222886ce5916309474faa98e0754ad1dc0329140ca9856f46d4032f63a2911"
 older.chapters[index]=older.chapters[index].merged(older.battle_revisions[previous].fields,true)
 older.authoring_signature="35dd54fc9fd79ad4b1cf884b2101d706666839857aa64ae716e215c757d7f133"
 var before=Rules.new(older)
 before.chapter=index;before.trials.flags.treasure=true;before.trials.flags.chest_raids=true
 before.start_battle()
 var site=before.Raids.sites(before.info())[0]
 var bow=before.living("enemy").filter(func(unit):return unit.name=="Gallery bow")[0]
 bow.x=13;bow.y=8
 before.turn=3;before.begin_enemy_phase()
 assert(not before.Raids.execute(before,bow).is_empty())
 var resumed=Rules.new(current)
 assert(resumed.import_code(before.export_code("battle"))=="battle" and resumed.board_size()==Vector2i(16,22))
 assert(resumed.Raids.state(resumed,site)=="carried" and resumed.Raids.destination(resumed,site)==Vector2i(15,10))
 resumed.new_campaign();resumed.chapter=index;resumed.start_battle()
 assert(resumed.board_size()==Vector2i(38,26))
 await preload("helpers/game_shutdown.gd").dispose(app)
 print("PASS: a suspended raid keeps the old archive and its exit while a fresh battle uses the east stack hall")
