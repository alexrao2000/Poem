extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Scenery=preload("res://scripts/scenery.gd")
const Tactics=preload("res://scripts/tactics.gd")
const Shutdown=preload("helpers/game_shutdown.gd")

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
 assert(draft.route_from_deployment(level,game.objective_position()),"The service bridge reaches the lower aisle independently of the deep crossing")
 level.map[17]=level.map[17].substr(0,8)+"~"+level.map[17].substr(9)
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
 var service_route=copy.movement_path(scout,landing)
 assert(copy.terrain(bridge)=="~" and (service_route.is_empty() or Vector2i(8,17) in service_route))
 var lamp_tile=Vector2i(9,16)
 var lamp_route=game.movement_path(tem,lamp_tile)
 var lamp_detour=copy.movement_path(scout,lamp_tile)
 assert(bridge in lamp_route and (lamp_detour.is_empty() or lamp_route.size()<lamp_detour.size()))
 assert(game.move_unit(tem,landing) and game.distance(tem,examiner)==3 and game.can_attack(tem,examiner))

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
 verify_infirmary(edition)
 await verify_hidden_infirmary_cast(edition)
 verify_commanders(draft,edition)
 await verify_bindery_punt()
 verify_service_surge(draft,edition)
 await verify_legacy_archive(draft)
 quit()

func verify_infirmary(edition: Dictionary):
 var game=Rules.new(edition.content)
 game.chapter=24;game.start_battle()
 assert(game.site_events_at(Vector2i(29,14)).is_empty())
 assert(Debug.start(game,"archive_infirmary",42))
 var ledger=game.site_events_at(Vector2i(29,14))[0]
 var nell=game.at(Vector2i(28,14))
 var waiting=game.enemy_waves.filter(func(wave):return wave.unit.name==ledger.stop_reserve)[0]
 assert(waiting.turn==4 and waiting.unit.item=="wane_staff")
 assert(game.move_unit(nell,Vector2i(29,14)) and game.wait_unit(nell))
 assert(game.complete_site_scene(ledger).intercepted==waiting.unit.name)
 assert(not game.enemy_waves.has(waiting))
 var closing=Draft.Outcomes.lines(edition.story,24,"closing",game.story_seen)
 assert(closing.any(func(line):return "three people who still need a bed" in line.text))
 var copy=Rules.new(edition.content)
 assert(copy.import_code(game.export_code("battle"))=="battle" and not copy.enemy_waves.any(func(wave):return wave.unit.name==ledger.stop_reserve))
 assert(copy.rewind.use(copy) and copy.enemy_waves.any(func(wave):return wave.unit.name==ledger.stop_reserve))
 var unread=copy.save_data("battle").duplicate(true)
 var planner=Tactics.new()
 copy.begin_enemy_phase()
 for enemy in copy.Winch.enemy_order(copy):
  if copy.can_act(enemy):planner.apply_plan(copy,enemy,planner.plan(copy,enemy))
 assert(copy.at(Vector2i(28,14)).has("unwithered_hp"))
 assert(copy.restore_save(unread)=="battle")
 game=copy;nell=game.at(Vector2i(28,14))
 var chest=game.Treasure.unopened(game).filter(func(site):return site.id=="counterproof_box")[0]
 assert(game.move_unit(nell,Vector2i(29,16)) and game.Treasure.open_chest(game,nell,chest))
 game.begin_enemy_phase()
 var medic=game.living("enemy").filter(func(foe):return foe.name==ledger.stop_reserve)[0]
 var decision=planner.plan(game,medic)
 assert(decision.action=="invoke" and decision.art=="Wither" and decision.target==nell.id)
 planner.apply_plan(game,medic,decision)
 assert(nell.has("unwithered_hp") and game.Wear.remaining(game,medic,game.item_for(medic))==2)
 game.next_player_turn()
 assert(game.site_events_at(Vector2i(29,14)).is_empty())
 var meret=game.at(Vector2i(27,13))
 assert(game.move_unit(meret,Vector2i(29,14)))
 var remaining_hp=nell.hp
 assert(game.StaffArts.invoke(game,meret,nell,game.pos(nell)))
 assert(nell.hp==remaining_hp and nell.max_hp>remaining_hp)
 print("PASS: the fourth bell brings Wither to the stacks if the ledger is unread. Reading it recalls the Warden and carries the testimony, and Nell can still reach the copper case before the courier")

func verify_hidden_infirmary_cast(edition: Dictionary):
 var app=load("res://main.tscn").instantiate()
 app.settings_path=""
 app.save_path=Shutdown.fixture_save("hidden-infirmary","POEM_ARCHIVE_TEST_WORKSPACE")
 root.add_child(app);await process_frame
 var game=Rules.new(edition.content.duplicate(true))
 app.game=game;app.story=edition.story
 app.preferences.values.combat="all"
 app.preferences.values.auto_end=false
 assert(Debug.start(game,"archive_infirmary",42))
 game.units=game.units.filter(func(unit):return unit.name!="Copper courier")
 var wave=game.enemy_waves.filter(func(entry):return entry.unit.name=="Stack infirmarian")[0]
 var nell=game.at(Vector2i(28,14))
 var chest=game.Treasure.unopened(game).filter(func(site):return site.id=="counterproof_box")[0]
 assert(game.move_unit(nell,Vector2i(29,16)) and game.Treasure.open_chest(game,nell,chest))
 game.trials.flags.fog=true
 game.info().fog_range=2
 app.make_map();app.show_battle();app.end_turn()
 var cue=false
 var deadline=Time.get_ticks_msec()+12000
 while app.busy and Time.get_ticks_msec()<deadline:
  await process_frame
  var label=app.ui.find_child("MapRecoveryCue",true,false)
  if not is_instance_valid(label) or not label.text.begins_with("Wither"):continue
  cue=true
  var figure=app.unit_nodes[wave.unit.id]
  assert(not app.stage.visible and not figure.visible)
 assert(not app.busy and cue and nell.has("unwithered_hp") and not game.Fog.known(game,game.pos(wave.unit)))
 await Shutdown.dispose(app)
 print("PASS: an enemy Wane cast from fog shows Wither on Nell without framing or revealing the caster")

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
 var ford=Vector2i(25,18)
 for game in [protected,escaped]:
  var retrieved=game==protected
  game.chapter=finale
  assert(game.terrain(ford)==("=" if retrieved else "~"))
  var chapter=Draft.Outcomes.lines(edition.story,finale,"opening",game.story_seen)
  assert(chapter.any(func(line):return line.text.contains("old stones hold" if retrieved else "blank on the survey")))
  game.trials.flags.hard_campaign=true
  game.start_battle()
  var outriders=game.enemy_waves.filter(func(wave):return wave.unit.name=="East terrace outriders")[0]
  assert(outriders.turn==6 and game.pos(outriders.unit)==(Vector2i(40,10) if retrieved else Vector2i(31,21)))

 var scenery=Scenery.new();scenery.batching_enabled=false
 var field=Node3D.new();root.add_child(field);scenery.landscape(field,held)
 assert(field.has_node("CopperEngravingBench/PracticePlate") and field.has_node("FieldBarrier_stack_partition/SurvivingPost"))
 var context=scenery.combat_context(held,{"x":29,"y":16},{"x":34,"y":16})
 var arena=Node3D.new();root.add_child(arena);scenery.battle_landscape(arena,Vector3.ZERO,context)
 assert(arena.has_node("DrownedArchive/StackHallIntake") and arena.has_node("DrownedArchive/CopperEngravingBench"))
 var room=arena.get_node("DrownedArchive")
 var painting=room.get_node("StackHallPaintedView")
 assert(painting.material_override.get_shader_parameter("painting")==Scenery.Workrooms.EAST_STACKS)
 assert(room.find_children("StackHallArch*","MeshInstance3D",false,false).size()==4)
 assert(not arena.has_node("DrownedArchive/PlateVaultIntake"))
 field.free();arena.free()
 print("PASS: Mara breaches the wall, Nell saves two ingots, the courier can escape on a saved route, and the copper proof opens an alternate crossing on the final chart")

func verify_commanders(draft,edition: Dictionary):
 var index=draft.index_for("archive")
 var draft_level=draft.data.chapters[index].level
 draft_level.enemies[5].arrival_turn=3
 assert(draft.playtest_problem(index).contains("co-commander"))
 draft_level.enemies[5].erase("arrival_turn")
 var transferred=Draft.new()
 assert(transferred.decode(draft.encode()).is_empty())
 assert(transferred.compile().content.chapters[index].enemies[5].co_commander)
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"archive_shutters",69517) and game.commander_tiles().is_empty())
 assert(game.multi_commander_objective() and game.standing_commanders().size()==2)
 var opening=game.export_code("battle")
 for order in [[Vector2i(14,4),Vector2i(12,17)],[Vector2i(12,17),Vector2i(14,4)]]:
  assert(game.import_code(opening)=="battle")
  var first=game.at(order[0])
  first.hp=0
  assert(game.result().is_empty() and game.standing_commanders().size()==1)
  var saved=game.save_data("battle").duplicate(true)
  saved.units.erase(saved.units.filter(func(unit):return unit.id==first.id)[0])
  assert(not game.valid_save(saved),"A commander cannot disappear from a battle save.")
  var partial=game.export_code("battle")
  assert(game.import_code(partial)=="battle")
  assert(game.rewind.use(game) and game.standing_commanders().size()==2)
  assert(game.import_code(partial)=="battle")
  game.at(order[1]).hp=0
  assert(game.result()=="victory" and not game.living("enemy").is_empty())
 assert(Debug.start(game,"archive_two_fronts",69517))
 assert(game.commander_tiles()==[Vector2i(14,4),Vector2i(12,17)])
 assert(game.valid_save(game.save_data("battle")))
 print("PASS: both Archive commanders must fall, in either order, with fog-safe markers, validated saves and phase recall")

func verify_bindery_punt():
 var app=load("res://main.tscn").instantiate()
 app.settings_path=""
 app.save_path=Shutdown.fixture_save("bindery-punt","POEM_ARCHIVE_TEST_WORKSPACE")
 root.add_child(app);await process_frame
 var edition=app.roads_between_campaign()
 var game=Rules.new(edition.content);app.game=game;app.story=edition.story
 assert(Debug.start(game,"archive_bindery_punt",69517))
 app.preferences.values.auto_end=false
 var from=Vector2i(7,15);var to=Vector2i(9,15);var deck=Vector2i(8,17)
 var sable=game.at(from);var mara=game.at(Vector2i(7,17));var sweep=game.at(Vector2i(11,16))
 var site=game.Ferries.available_sites(game,game.info())[0]
 assert(site.id=="bindery_punt" and game.Ferries.dock(game,site)==from)
 var key=site.ferry.launch.token
 assert(Draft.Outcomes.lines(edition.story,game.chapter,"opening",game.story_seen).any(func(line):return line.text.contains("peg with a white head")))
 game.story_seen.erase(key)
 assert(game.Ferries.order(game,sable).is_empty() and game.Ferries.available_sites(game,game.info()).is_empty())
 game.story_seen.append(key)
 game.trials.flags.field_ferries=false
 assert(game.Ferries.order(game,sable).is_empty())
 game.trials.flags.field_ferries=true
 var west=Vector2i(7,16)
 var crossing_cost=game.reachable(sweep,{},50)[west]
 assert(game.Barriers.strike(game,mara,"service_bridge").left==0 and game.terrain(deck)=="~")
 var detour=game.reachable(sweep,{},50)
 assert(detour[west]>crossing_cost and game.terrain(Vector2i(8,15))=="~")
 assert(not game.Fog.known(game,game.pos(sweep)) and game.Fog.known(game,to))
 assert(game.movement_path(sable,to).is_empty() and game.Ferries.order(game,sable).reason.is_empty())
 var sight=game.Fog.movement_sight_preview(game,sable,to,game.Fog.sight(game))
 assert(game.pos(sweep) in sight.lit)

 app.make_map();app.show_battle();app.click_tile(from)
 var sail=app.side.find_child("FieldFerry",true,false)
 assert(sail!=null and not sail.disabled and app.markers.has_node("FerryRoutePreview"))
 assert(sail.tooltip_text.contains("%d newly scouted"%sight.lit.size()))
 var saved=game.save_data("battle").duplicate(true)
 sail.grab_focus()
 assert(app.markers.has_node("FerryLightPreview") and not app.unit_nodes[sweep.id].visible)
 assert(game.save_data("battle")==saved)
 sail.pressed.emit()
 var imported=Rules.new(edition.content)
 assert(imported.load_game(app.save_path)=="battle" and imported.at(to).id=="recruit_sable")
 assert(imported.terrain(deck)=="~" and imported.Ferries.dock(imported,site)==to)
 var deadline=Time.get_ticks_msec()+5500
 while app.busy and Time.get_ticks_msec()<deadline:
  await process_frame
  if app.screen=="dialogue":app.advance_dialogue()
 assert(not app.busy and app.unit_nodes[sweep.id].visible and game.at(to).acted)
 assert(app.markers.has_node("ScoutingDiscoveries") and not app.markers.has_node("FerryLightPreview"))
 assert(game.rewind.use(game) and game.Ferries.dock(game,site)==from and game.terrain(deck)=="=")
 await Shutdown.dispose(app)
 print("PASS: the earned bindery punt, cut deck and longer enemy route, hover sight without revealing the sweep, saved ferry landing, new sight and phase recall")

func verify_service_surge(draft,edition: Dictionary):
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"archive_service_surge",73))
 var index=draft.index_for("archive")
 assert(game.chapter==index and game.Flood.imminent(game))
 assert(game.Flood.current(game.info())==Vector2i.DOWN)
 var lyra=game.at(Vector2i(7,17));var sable=game.at(Vector2i(9,17));var tem=game.at(Vector2i(10,20))
 var hp=[lyra.hp,sable.hp,tem.hp]
 var flooded=game.Flood.points(game.info().flood)
 assert(Vector2i(8,17) in flooded and Vector2i(8,20) not in flooded and Vector2i(9,15) not in flooded)
 game.begin_enemy_phase();game.next_player_turn()
 assert(game.last_surge.losses=={lyra.id:6,sable.id:6})
 assert(game.pos(lyra)==Vector2i(7,18) and game.pos(sable)==Vector2i(9,18))
 assert(lyra.hp==hp[0]-6 and sable.hp==hp[1]-6 and tem.hp==hp[2])
 assert(game.Flood.due_phase(game)==7)
 var copy=Draft.new()
 assert(copy.decode(draft.encode()).is_empty() and copy.playtest_problem().is_empty())
 var delayed=Rules.new(copy.compile().content)
 delayed.chapter=index
 delayed.story_seen.append(delayed.Outcomes.token(index-1,"petitioners_gate"))
 delayed.trials.flags.flood_surges=true;delayed.start_battle();delayed.turn=4
 assert(delayed.Flood.due_phase(delayed)==6 and not delayed.Flood.imminent(delayed))
 delayed.trials.flags.flood_surges=false
 assert(not delayed.Flood.active(delayed))
 print("PASS: the service-road surge carries grounded fighters south, leaves the ferry landing and millstone bridge dry, and the petitioners’ gate delays the first high water")

func verify_legacy_archive(draft):
 var app=load("res://main.tscn").instantiate()
 app.settings_path=""
 root.add_child(app);await process_frame
 var current=app.roads_between_campaign().content
 var older=current.duplicate(true)
 var index=draft.index_for("archive")
 var previous="53222886ce5916309474faa98e0754ad1dc0329140ca9856f46d4032f63a2911"
 older.chapters[index]=older.chapters[index].merged(older.battle_revisions[previous].fields,true)
 for field in older.battle_revisions[previous].remove:older.chapters[index].erase(field)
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
 var before_surge=current.duplicate(true)
 var dry_layout="87ae5bd266910b2b102896dbdb1ae48300e990b970dd915c260fd92dd1f300ff"
 for field in before_surge.battle_revisions[dry_layout].remove:before_surge.chapters[index].erase(field)
 before_surge.authoring_signature="6429668e5924ddc6c101ef60df4d3f5bb093aa1c71c3a3868824df31486a2090"
 var dry=Rules.new(before_surge);dry.chapter=index;dry.trials.flags.flood_surges=true;dry.start_battle()
 assert(dry.layout_signature()==dry_layout and resumed.import_code(dry.export_code("battle"))=="battle")
 assert(resumed.trials.flags.flood_surges and not resumed.Flood.active(resumed))
 resumed.new_campaign();resumed.chapter=index;resumed.start_battle()
 var before_infirmary=current.duplicate(true)
 before_infirmary.authoring_signature="91b59d979fc84c791b7f6d713c8380d02438b86b1b913f88ca1ae8d622798c59"
 var former=before_infirmary.chapters[index]
 former.hard_enemies=former.hard_enemies.filter(func(unit):return unit.name!="Stack infirmarian")
 former.site_scenes=former.site_scenes.filter(func(scene):return scene.id!="infirmary_ledger")
 var pending=Rules.new(before_infirmary);pending.chapter=index;pending.trials.flags.hard_campaign=true;pending.start_battle()
 assert(resumed.import_code(pending.export_code("battle"))=="battle" and resumed.layout_signature()==pending.layout_signature())
 assert(not resumed.enemy_waves.any(func(wave):return wave.unit.name=="Stack infirmarian"))
 resumed.start_battle()
 assert(resumed.enemy_waves.any(func(wave):return wave.unit.name=="Stack infirmarian"))
 assert(resumed.board_size()==Vector2i(38,26) and resumed.standing_commanders().size()==2)
 var solo=current.duplicate(true)
 var solo_layout="f22d317f7b5eebee8b62e2c7925d12f63b8784e0a2534fa311e7013f861567d8"
 solo.chapters[index]=solo.chapters[index].merged(solo.battle_revisions[solo_layout].fields,true)
 for field in solo.battle_revisions[solo_layout].remove:solo.chapters[index].erase(field)
 solo.authoring_signature="03b5d2592d5e20aeb5b85c1306e5e6be841cb038c46e4802b495330ca49b65ca"
 var solo_game=Rules.new(solo)
 solo_game.chapter=index;solo_game.trials.flags.fog=true;solo_game.trials.flags.hard_campaign=true;solo_game.start_battle()
 assert(solo_game.layout_signature()==solo_layout and resumed.import_code(solo_game.export_code("battle"))=="battle")
 assert(resumed.Fog.active(resumed) and resumed.standing_commanders().size()==1)
 resumed.standing_commanders()[0].hp=0
 assert(resumed.result()=="victory" and resumed.at(Vector2i(12,17)).name=="Plate vault examiner")
 var earlier_hard=solo_game.save_data("battle").duplicate(true)
 earlier_hard.units=earlier_hard.units.filter(func(unit):return unit.name!="Plate vault examiner")
 var escort=earlier_hard.enemy_waves.filter(func(wave):return wave.unit.name=="Ward map escort")[0]
 escort.unit.id="enemy_5"
 assert(resumed.restore_save(earlier_hard)=="battle" and resumed.import_code(resumed.export_code("battle"))=="battle")
 resumed.turn=escort.turn;resumed.begin_enemy_phase()
 var arrival=resumed.at(Vector2i(escort.unit.x,escort.unit.y))
 assert(arrival!=null and arrival.id=="enemy_5" and arrival.name=="Ward map escort")
 escort.unit.x+=1
 assert(not resumed.valid_save(earlier_hard))
 await verify_shutters(app,current,index)
 await verify_contested_shutter(app,current)
 await preload("helpers/game_shutdown.gd").dispose(app)
 print("PASS: a suspended raid keeps the old archive and its exit while a fresh battle uses the east stack hall")

func verify_shutters(app,content: Dictionary,index: int):
 var game=Rules.new(content)
 assert(Debug.start(game,"archive_shutters",69517) and game.board_size()==Vector2i(38,26))
 assert(game.Fog.active(game) and game.terrain(Vector2i(8,17))=="=" and game.terrain(Vector2i(8,14))=="~")
 var bow=game.at(Vector2i(10,3));var examiner=game.at(Vector2i(12,17))
 assert(bow.name=="Gallery bow" and examiner.name=="Plate vault examiner")
 assert(examiner.co_commander and app.revised_enemies.accepts(examiner))
 app.game=game;app.save_path=Shutdown.fixture_save("archive-shutters","POEM_ARCHIVE_TEST_WORKSPACE")
 app.field_map_enabled=true
 app.make_map();app.show_battle()
 assert(not app.unit_nodes[bow.id].visible and not app.unit_nodes[examiner.id].visible)
 var cabinet_sight=app.world.get_meta("archive_cabinet_sight")
 assert(cabinet_sight.materials.size()==8)
 for paint in cabinet_sight.materials.values():assert(paint.get_shader_parameter("visible_tiles")==cabinet_sight.texture)
 for pair in [[Vector2i(5,2),Vector2i(6,2),bow],[Vector2i(9,15),Vector2i(9,16),examiner]]:
  var visitor=game.at(pair[0]);var target: Vector2i=pair[1];var foe=pair[2]
  assert(game.move_unit(visitor,target) and not game.Fog.known(game,game.pos(foe)))
  app.refresh_pieces();app.highlight();app.click_tile(target)
  app.terrain_card.inspect(game,target,visitor)
  assert(app.terrain_card.dialogue.text.contains("Open shutter lamp") and game.pos(foe) in app.terrain_card.signal_preview)
  app.side.get_node("OpenArchiveLamp").pressed.emit()
  assert(app.screen=="dialogue" and app.dialogue_label.text.contains(visitor.name))
  app.finish_dialogue();await process_frame
  var lamp=app.world.get_meta("archive_lamps")[target]
  assert(app.busy and not app.unit_nodes[foe.id].visible and lamp.get_node("Hood/LampLight").light_energy<1.45)
  assert(cabinet_sight.sight.get_pixelv(game.pos(foe)).r==0.0)
  while app.busy:await process_frame
  assert(app.unit_nodes[foe.id].visible and is_equal_approx(app.world.get_meta("archive_lamps")[target].get_node("Hood/LampLight").light_energy,1.45))
  cabinet_sight=app.world.get_meta("archive_cabinet_sight")
  assert(cabinet_sight.sight.get_pixelv(game.pos(foe)).r==1.0)
 var resumed=Rules.new(content)
 assert(resumed.load_game(app.campaign_save_path())=="battle" and resumed.Fog.known(resumed,resumed.pos(bow)) and resumed.Fog.known(resumed,resumed.pos(examiner)))
 assert(app.field_map.objectives==[game.pos(examiner)] and app.side.has_node("NextCommander"))
 app.focus_next_standard()
 assert(app.cursor_tile==game.pos(examiner))
 var scene=scenery_for_lamp(resumed)
 assert(not scene.is_empty() and scene.lit)
 assert(resumed.rewind.use(resumed) and not resumed.Fog.known(resumed,resumed.pos(bow)))
 game.trials.flags.fog=false;app.highlight()
 assert(cabinet_sight.sight.get_pixelv(Vector2i(0,25)).r==1.0)
 game.trials.flags.fog=true;app.highlight()
 assert(cabinet_sight.sight.get_pixelv(Vector2i(0,25)).r==0.0)
 var legacy=content.duplicate(true)
 var prior=legacy.battle_revisions["52797c1c14f3e5738f92e64b32ed31729776fb1e9c75b9cf5a5dc5f1568d5c8b"]
 legacy.chapters[index]=legacy.chapters[index].merged(prior.fields,true)
 for field in prior.remove:legacy.chapters[index].erase(field)
 legacy.authoring_signature="d23f4ea984cf31543f06731992e71b6a9815406e91602216c1f0da3e32c45aa3"
 var old=Rules.new(legacy);old.chapter=index;old.trials.flags.fog=true;old.start_battle()
 assert(resumed.import_code(old.export_code("battle"))=="battle" and not resumed.Fog.active(resumed))
 assert(resumed.terrain(Vector2i(8,17))=="~" and resumed.board_size()==Vector2i(38,26))
 print("PASS: two Archive shutters reveal exactly their previewed ambushers, light the nearby arena, save and recall their state, and preserve the earlier Archive battle on import")

func verify_contested_shutter(app,content: Dictionary):
 var game=Rules.new(content)
 assert(Debug.start(game,"archive_shutter_watch",2197))
 var shutter=Vector2i(9,16)
 var examiner=Vector2i(12,17)
 var scene=game.Fog.contestable_sites(game.info())[0]
 assert(scene.id=="vault_shutter" and game.Fog.signal_lit(game,scene) and game.Fog.known(game,examiner))
 var starting=game.export_code("battle")
 var planner=Tactics.new()
 game.begin_enemy_phase()
 assert(planner.plan(game,game.at(Vector2i(10,16))).action!="snuff_signal")
 assert(game.Fog.signal_lit(game,scene))

 assert(game.import_code(starting)=="battle")
 var sable=game.at(shutter)
 assert(game.move_unit(sable,Vector2i(7,17)) and game.wait_unit(sable))
 game.begin_enemy_phase()
 var raider=game.at(Vector2i(10,16))
 var order=planner.plan(game,raider)
 assert(order.action=="snuff_signal" and order.position==shutter)
 planner.apply_plan(game,raider,order)
 assert(order.signal_snuffed and raider.acted and game.Fog.signal_snuffed(game,scene))
 assert(not game.Fog.known(game,examiner) and game.scouted_ground.has(examiner))
 var dark=game.save_data("battle").duplicate(true)
 var loaded=Rules.new(content)
 assert(loaded.restore_save(dark)=="battle" and not loaded.Fog.signal_lit(loaded,scene))
 dark.story_seen.erase(game.site_scene_token(scene))
 assert(not loaded.valid_save(dark))

 raider.hp=0
 game.next_player_turn()
 app.game=game;app.make_map();app.show_battle()
 var lamps=app.world.get_meta("archive_lamps")
 assert(is_zero_approx(lamps[shutter].get_node("Hood/LampLight").light_energy))
 assert(game.move_unit(sable,shutter))
 app.refresh_pieces();app.highlight();app.click_tile(shutter)
 var reopen=app.side.get_node("OpenArchiveLamp")
 assert(reopen.text=="Reopen shutter lamp")
 reopen.pressed.emit()
 assert(app.screen=="battle","Reopening skips the first-light dialogue.")
 while app.busy:await process_frame
 assert(game.Fog.signal_lit(game,scene) and game.Fog.known(game,examiner))
 assert(app.unit_nodes[game.at(examiner).id].visible)
 assert(game.story_seen.count(game.site_scene_token(scene))==1)
 assert(game.rewind.use(game) and game.Fog.signal_snuffed(game,scene))
 game.start_battle()
 assert(not game.Fog.signal_snuffed(game,scene) and not game.Fog.signal_lit(game,scene))
 print("PASS: the vault shutter can be guarded, darkened, saved, reopened without repeated dialogue, recalled and reset")

func scenery_for_lamp(game) -> Dictionary:
 var scenery=Scenery.new();scenery.batching_enabled=false
 var context=scenery.combat_context(game,{"x":6,"y":2},{"x":8,"y":1})
 var arena=Node3D.new();root.add_child(arena);scenery.battle_landscape(arena,Vector3.ZERO,context)
 var lamp=arena.get_node("DrownedArchive/ArchiveShutterLamp/Hood/LampLight")
 assert(lamp.light_energy>1)
 arena.free()
 return context.get("archive_signal",{})
