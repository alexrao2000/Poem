extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Scenery=preload("res://scripts/scenery.gd")

func _initialize():call_deferred("run")

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty(),draft.playtest_problem())
 var edition=draft.compile()
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"archive_plate_vault",Rules.DEFAULT_COMBAT_SEED) and game.valid_save(game.save_data("battle")))
 assert(game.board_size()==Vector2i(16,22) and game.objective_position()==Vector2i(14,4))
 var chest=game.info().site_scenes.filter(func(site):return site.id=="type_case")[0]
 var raid_exit=Vector2i(chest.chest.raid.exit[0],chest.chest.raid.exit[1])
 assert(raid_exit==Vector2i(15,10) and game.terrain(Vector2i(7,4))=="=" and game.terrain(Vector2i(7,7))=="=")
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
 print("PASS: larger Archive with preserved raid exit, deep crossing, a saved bridge from Charter Steps, physical vault, and the copper proof carried into the closing scene")
 quit()
