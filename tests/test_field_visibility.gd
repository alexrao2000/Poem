extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Tracks=preload("res://scripts/tracked_threats.gd")
const Scenery=preload("res://scripts/scenery.gd")
const TerrainCard=preload("res://scripts/terrain_card.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Tactics=preload("res://scripts/tactics.gd")
func _initialize():call_deferred("run")
func run():
 var draft=Draft.new();draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty(),draft.playtest_problem())
 var built=draft.compile();var game=Rules.new(built.content)
 game.chapter=20;game.deployed=["lyra","recruit_tem"];game.trials.flags.fog=true;game.start_battle()
 verify_station(game,false)
 var lyra=game.living("player")[0];var tem=game.living("player")[1]
 lyra.x=1;lyra.y=5;tem.x=1;tem.y=4
 var foe=game.living("enemy")[0];foe.x=8;foe.y=4
 assert(game.Fog.active(game) and game.Fog.known(game,Vector2i(6,4)) and not game.Fog.known(game,game.pos(foe)))
 assert(foe not in game.Fog.enemies(game) and not game.reachable(lyra).has(Vector2i(7,5)))
 var tracked=Tracks.new();assert(not tracked.toggle(game,foe))
 assert(game.Fog.raise_lantern(game,tem) and tem.acted and foe in game.Fog.enemies(game) and tracked.toggle(game,foe))
 var restored=Rules.new(built.content);assert(restored.restore_save(game.save_data("battle").duplicate(true))=="battle")
 assert(restored.Fog.sight(restored)==game.Fog.sight(game))
 var extra_light=Vector2i(12,4)
 game.staff_lights.append(extra_light)
 var before_dawn=game.Fog.sight(game)
 var forecast=game.Fog.phase_light_preview(game)
 assert(forecast.due.is_empty() and game.pos(foe) in forecast.shadow and extra_light in forecast.shadow)
 game.next_player_turn();tracked.prune(game);assert(tracked.units.is_empty() and not tem.has("lantern_raised"))
 var dawn=game.Fog.sight(game)
 assert(forecast.shadow==before_dawn.keys().filter(func(tile):return not dawn.has(tile)))
 var lamp=game.info().site_scenes.filter(func(site):return site.id=="widows_wick")[0]
 lyra.x=lamp.position[0];lyra.y=lamp.position[1];assert(game.wait_unit(lyra))
 assert(game.complete_site_scene(lamp).lit and game.Fog.known(game,Vector2i(9,1)))
 lyra.x=0;lyra.y=9;assert(game.Fog.known(game,Vector2i(9,1)))
 var other=game.info().site_scenes.filter(func(site):return site.id=="hooded_lamp")[0]
 game.enemy_waves.clear();lyra.x=other.position[0];lyra.y=other.position[1]
 assert(other in game.available_site_scenes());var effects=game.complete_site_scene(other)
 assert(effects.lit and not effects.has("intercepted"))
 var resumed=Rules.new(built.content);assert(resumed.restore_save(game.save_data("battle").duplicate(true))=="battle")
 assert(resumed.Fog.sight(resumed)==game.Fog.sight(game))
 verify_station(resumed,true)
 var path=[Vector2i(0,0),Vector2i(1,0),Vector2i(2,0),Vector2i(3,0)]
 assert(game.Fog.seen_segments(path,{path[1]:true,path[3]:true})==[[path[1]],[path[3]]])
 resumed.start_battle();assert(resumed.site_scene_token(lamp) not in resumed.story_seen and not resumed.Fog.known(resumed,Vector2i(14,4)))
 game.trials.flags.fog=false;assert(game.Fog.known(game,Vector2i(15,10)) and game.Fog.enemies(game)==game.living("enemy"))
 game.chapter=0;game.trials.flags.fog=true;assert(not game.Fog.active(game))
 verify_folio_sites()
 verify_ridge_sight(built.content)
 verify_authored_lamp()
 verify_needle_fog(built)
 await verify_needle_nightfall(built)
 verify_wall_sight()
 verify_enemy_scouting()
 verify_creek_watch(built.content)
 verify_enemy_search(built.content)
 verify_outdoor_fog_paint(built.content)
 verify_scenery_fog_paint(built.content)
 verify_site_names(built.content)
 await verify_hand_lantern_input()
 print("PASS: night sight, Ranger range, lantern expiry, tracked targets, saved signal stations, late arrivals and visible enemy path segments")
 quit()

func verify_needle_nightfall(built: Dictionary):
 var game=Rules.new(built.content)
 assert(Debug.start(game,"needle_nightfall",10741))
 assert(game.turn==3 and game.Fog.nightfall_turn(game)==4 and not game.Fog.nightfall(game))
 var actor=game.living("player")[0]
 var scout=game.living("enemy")[0]
 var day=game.Fog.standing_sight(game,actor)
 var enemy_day=game.Fog.standing_sight(game,scout)
 var daylight=game.Fog.sight(game)
 var forecast=game.Fog.phase_light_preview(game)
 assert(forecast.nightfall and not forecast.shadow.is_empty())
 var app=load("res://main.tscn").instantiate();app.settings_path="";app.save_path=""
 root.add_child(app);await process_frame
 app.game=game;app.make_map();app.show_battle()
 var sun=app.sunlight.light_energy
 assert(app.side.has_node("ReviewFieldLight") and app.side.get_node("ReviewFieldLight").text=="Nightfall next turn")
 var report=game.export_code("battle")
 game.next_player_turn();app.show_battle()
 assert(game.Fog.nightfall(game) and app.world.get_meta("nightfall") and app.sunlight.light_energy<sun*.75)
 assert(game.Fog.standing_sight(game,actor)==day-1 and game.Fog.standing_sight(game,scout)==enemy_day-1)
 var night=game.Fog.sight(game)
 assert(forecast.shadow==daylight.keys().filter(func(tile):return not night.has(tile)))
 var restored=Rules.new(built.content)
 assert(restored.import_code(game.export_code("battle"))=="battle" and restored.Fog.sight(restored)==night)
 assert(restored.Fog.nightfall(restored) and restored.import_code(report)=="battle")
 assert(not restored.Fog.nightfall(restored) and restored.Fog.sight(restored)==daylight)
 var lamp=restored.site_events_at(Vector2i(7,2))[0]
 assert(restored.wait_unit(restored.at(Vector2i(7,2))) and restored.complete_site_scene(lamp).lit)
 restored.next_player_turn()
 var lens={}
 restored.Fog.light_radius(lens,restored.Fog.signal_center(lamp),restored.Fog.signal_radius(lamp),restored.board_size())
 var lit=restored.Fog.sight(restored)
 assert(lens.keys().all(func(tile):return lit.has(tile)))
 restored.trials.flags.fog=false
 assert(not restored.Fog.nightfall(restored) and restored.Fog.standing_sight(restored,restored.living("player")[0])==day)
 # This save and its sight were captured from the catalogue before nightfall (4e44beb1).
 var prior=JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/needle-before-nightfall.json"))
 assert(prior.save.campaign_id=="6a79aedbe863c49eebb68519eaa087b7deda157d50c16bf0e408f911cfa0bad3")
 var migrated=Rules.new(app.roads_between_campaign().content)
 assert(migrated.restore_save(prior.save)=="battle" and migrated.layout_signature()==prior.save.layout_signature)
 var expected_sight={}
 for point in prior.sight:expected_sight[Vector2i(int(point[0]),int(point[1]))]=true
 assert(migrated.Fog.nightfall_turn(migrated)==0,"Earlier battles keep their original lighting schedule.")
 assert(migrated.Fog.sight(migrated)==expected_sight,"Sight must match the earlier battle.")
 await Shutdown.dispose(app)
 print("PASS: the Needle Weir sunset preview matches the turn-four fog, dims battlefield light, preserves the shutter beam, and saves both sides of the transition")

func verify_site_names(content: Dictionary):
 var game=Rules.new(content)
 game.chapter=6;game.trials.flags.fog=true;game.start_battle()
 var holder=Control.new();root.add_child(holder)
 var card=TerrainCard.new();card.configure(holder)
 var lamp=Vector2i(11,21)
 assert(not game.Fog.known(game,lamp))
 card.inspect(game,lamp)
 assert(not card.place.visible and not card.place.text.contains("Ravine waylamp"))
 assert(Debug.start(game,"windscar_ravine_lamp",40041))
 card.inspect(game,lamp)
 assert(card.place.visible and card.place.text.contains("Ravine waylamp"))
 var visit=game.site_events_at(lamp)[0]
 assert(game.wait_unit(game.at(lamp)) and game.complete_site_scene(visit).lit)
 card.inspect(game,lamp)
 assert(card.place.visible and card.place.text.contains("Ravine waylamp"))
 holder.free()
 print("PASS: a named site stays hidden in fog and keeps its name after its event is used")

func verify_enemy_scouting():
 var draft=Draft.new()
 draft.data=draft.new_document(false)
 var field=draft.data.chapters[0].level
 field.fog_enabled=true
 field.objective="rout"
 field.deployment_positions=[[5,4],[1,1],[1,2],[1,3]]
 field.enemies=[
  {"position":[13,4],"name":"Road lookout","job":"Ranger","ai":"guard"},
  {"position":[9,4],"name":"Road patrol","job":"Vanguard","ai":"pursue"},
 ]
 field.rain={"first":2,"length":2,"shrouds_sight":true}
 assert(draft.playtest_problem().is_empty(),draft.playtest_problem())
 var content=draft.compile().content
 var game=Rules.new(content)
 game.trials.flags.fog=true;game.trials.flags.forecast_rain=true
 game.start_battle()
 var attacker=game.at(Vector2i(9,4))
 var lookout=game.at(Vector2i(13,4))
 var target=game.at(Vector2i(5,4))
 var planner=Tactics.new()
 game.begin_enemy_phase()
 assert(planner.plan(game,attacker).target==target.id)
 game.trials.flags.enemy_scouting=true
 var initial=game.save_data("battle").duplicate(true)
 assert(not game.Fog.enemy_sight(game).has(game.pos(target)))
 assert(planner.plan(game,attacker)=={"position":Vector2i(9,4),"action":"wait","target":"","alert":false})
 assert(game.save_data("battle")==initial,"Planning never writes hidden scouting state")
 lookout.x=10
 assert(game.Fog.enemy_sight(game).has(game.pos(target)))
 assert(planner.plan(game,attacker).target==target.id)
 game.turn=2
 assert(game.Rain.shrouds_sight(game) and not game.Fog.enemy_sight(game).has(game.pos(target)))
 assert(planner.plan(game,attacker).action=="wait")
 var restored=Rules.new(content)
 assert(restored.import_code(game.export_code("battle"))=="battle" and restored.trials.flags.enemy_scouting)
 assert(planner.plan(restored,restored.at(Vector2i(9,4))).action=="wait")
 game.turn=4
 assert(game.Fog.enemy_sight(game).has(game.pos(target)) and planner.plan(game,attacker).target==target.id)
 game.trials.flags.fog=false;lookout.x=13
 assert(not game.Fog.enemy_scouting(game) and planner.plan(game,attacker).target==target.id)
 var previous=game.save_data("battle").duplicate(true)
 previous.trials.flags.erase("enemy_scouting")
 assert(restored.restore_save(previous)=="battle" and not restored.trials.flags.enemy_scouting)
 print("PASS: enemy attacks use shared sight, a Ranger spots for the patrol, rain cuts sight, and the option survives transfer")

func verify_creek_watch(content: Dictionary):
 var game=Rules.new(content)
 assert(Debug.choices(game).has(Debug.GREYWOOD_ENEMY_SCOUT))
 assert(Debug.start(game,Debug.GREYWOOD_ENEMY_SCOUT.id,91377))
 var lookout=game.at(Vector2i(27,8))
 assert(game.valid_save(game.save_data("battle")) and game.Rain.shrouds_sight(game))
 game.begin_enemy_phase()
 var planner=Tactics.new()
 assert(planner.plan(game,lookout).action=="wait")
 game.trials.flags.enemy_scouting=false
 var attack=planner.plan(game,lookout)
 assert(attack.action=="attack" and attack.target=="ivo" and attack.position==Vector2i(24,8))
 print("PASS: Creek watch holds in the downpour or crosses to fire in the same position with Enemy scouting off")

func verify_enemy_search(content: Dictionary):
 var game=Rules.new(content)
 assert(Debug.start(game,Debug.GREYWOOD_ENEMY_SEARCH.id,91377))
 var lookout=game.at(Vector2i(27,8))
 var reported=Vector2i(22,8)
 assert(game.turn==2 and game.Rain.shrouds_sight(game))
 assert(reported in game.enemy_contacts and game.at(reported)==null)
 assert(not game.Fog.enemy_sight(game).has(reported))
 var planner=Tactics.new()
 game.begin_enemy_phase()
 var order=planner.plan(game,lookout)
 assert(order.get("search",false) and order.action=="wait" and order.target=="",str(order))
 assert(order.position==reported,str(order))
 var saved=game.export_code("battle")
 var restored=Rules.new(content)
 assert(restored.import_code(saved)=="battle" and restored.enemy_contacts==game.enemy_contacts)
 assert(planner.plan(restored,restored.at(Vector2i(27,8)))==order)
 var invalid=game.save_data("battle").duplicate(true)
 invalid.enemy_contacts=[[game.board_size().x,8]]
 assert(not game.valid_save(invalid))
 var legacy=game.save_data("battle").duplicate(true)
 legacy.erase("enemy_contacts");legacy.trials.flags.erase("enemy_search")
 assert(restored.restore_save(legacy)=="battle" and restored.enemy_contacts.is_empty())
 assert(not restored.trials.flags.enemy_search)
 game.trials.flags.enemy_search=false
 assert(planner.plan(game,lookout).position==game.pos(lookout))
 game.trials.flags.enemy_search=true
 var scout=game.at(Vector2i(20,8))
 game.FieldAssists.place(game,scout,Vector2i(25,8))
 assert(planner.plan(game,lookout).target==scout.id)
 game.FieldAssists.place(game,scout,Vector2i(20,8))
 game.next_player_turn()
 assert(reported not in game.enemy_contacts)
 game.begin_enemy_phase()
 assert(not planner.plan(game,lookout).get("search",false))
 print("PASS: the Greywood pursuer checks a lost sighting for one phase, can attack a fresh sighting, and preserves searches through save transfer")

func verify_outdoor_fog_paint(content: Dictionary):
 var game=Rules.new(content)
 assert(Debug.start(game,Debug.GREYWOOD_RAIN.id,91377))
 var field=Node3D.new();root.add_child(field)
 var ground=func(_tile):return 0.0
 var visible=game.Fog.sight(game)
 var before=game.save_data("battle").duplicate(true)
 game.Fog.draw(field,game,ground)
 var material=field.get_node("UnscoutedGround").material_override
 var clear=material.get_shader_parameter("shadow")
 assert(material.shader==game.Fog.RIDGE_FOG and material.get_shader_parameter("feather_sight"))
 var mask=material.get_shader_parameter("sight_mask").get_image()
 for y in mask.get_height():
  for x in mask.get_width():
   assert(is_equal_approx(mask.get_pixel(x,y).r,1.0 if visible.has(Vector2i(x,y)) else 0.0))
 assert(game.save_data("battle")==before)
 game.turn=2
 game.Fog.draw(field,game,ground,null,visible)
 var wet=field.get_node("UnscoutedGround").material_override
 assert(wet!=material and wet.get_shader_parameter("shadow")!=clear)
 assert(wet.get_shader_parameter("sight_mask").get_image().get_data()==mask.get_data())
 var rim=field.get_node("UnscoutedRim").material_override
 assert(rim.get_shader_parameter("outdoor_paint"))
 assert(rim.get_shader_parameter("ink")==wet.get_shader_parameter("shadow"))
 assert(rim.get_shader_parameter("haze")==wet.get_shader_parameter("haze"))
 assert(rim.get_shader_parameter("sight_mask")==wet.get_shader_parameter("sight_mask"))
 game.Fog.draw(field,game,ground)
 assert(field.get_node("UnscoutedGround").material_override.get_shader_parameter("sight_mask").get_image().get_pixelv(Vector2i(27,8)).r==0)
 game.trials.flags.fog=false
 game.Fog.draw(field,game,ground)
 assert(not field.has_node("UnscoutedGround") and not field.has_node("UnscoutedRim"))
 field.queue_free()
 print("PASS: the outdoor fog mask matches tactical sight, rain updates its palette, and fog leaves no overlay when disabled")

func verify_scenery_fog_paint(content: Dictionary):
 var game=Rules.new(content)
 assert(Debug.start(game,"needle_catwalk_fog",10741))
 var hidden=Vector2i(11,3)
 game.scouted_ground.erase(hidden)
 var field=Node3D.new();field.position=Vector3(4,0,7);root.add_child(field)
 var overlay=Node3D.new();field.add_child(overlay)
 var scenery=Scenery.new();scenery.landscape(field,game)
 var scenery_sight=field.get_meta(Scenery.FieldScenerySight.FIELD_META)
 assert(scenery_sight.origin==Vector2(4,7) and not scenery_sight.paints.is_empty())
 scenery.conifer(field,Vector3.ZERO,3,"forest")
 var source=scenery.conifer_crowns.material()
 var tinted=scenery_sight.paints[source]
 assert(tinted!=source and not source.get_shader_parameter("field_scenery_fog"))
 var field_house=scenery.house(field,Vector3(2,0,4))
 var field_roof=field_house.get_node("TiledRoof").material_override
 assert(field_roof==scenery_sight.paints[Scenery.Architecture.material()])
 var room=Node3D.new();root.add_child(room)
 var arena_house=scenery.house(room,Vector3.ZERO)
 assert(arena_house.get_node("TiledRoof").material_override==Scenery.Architecture.material())
 assert(not arena_house.get_node("PlasterWall").material_override.get_shader_parameter("field_scenery_fog"))
 room.queue_free()
 for paint in scenery_sight.paints.values():
  assert(paint.get_shader_parameter("field_scenery_fog") and paint.get_shader_parameter("field_scenery_sight")==scenery_sight.texture)
 var height_at=func(_tile):return 0.0
 var scout=game.at(Debug.NEEDLE_SCOUTS.oren)
 var foe=game.at(hidden)
 var before=game.save_data("battle").duplicate(true)
 var visible=game.Fog.sight(game)
 game.Fog.draw(overlay,game,height_at,field)
 assert(scenery_sight.sight.get_pixelv(hidden).r==0.0 and foe not in game.Fog.enemies(game))
 assert(scenery_sight.sight.get_pixelv(game.pos(scout)).r==1.0 and game.save_data("battle")==before)
 game.scouted_ground[hidden]=game.terrain(hidden)
 game.Fog.draw(overlay,game,height_at,field,visible)
 assert(absf(scenery_sight.sight.get_pixelv(hidden).r-.27)<1.0/255.0)
 var shutter=game.info().site_scenes.filter(func(site):return site.id=="catwalk_shutter")[0]
 assert(game.wait_unit(scout) and game.complete_site_scene(shutter).lit)
 game.Fog.draw(overlay,game,height_at,field)
 assert(scenery_sight.sight.get_pixelv(hidden).r==1.0 and foe in game.Fog.enemies(game))
 assert(tinted.get_shader_parameter("field_scenery_sight")==scenery_sight.texture)
 game.trials.flags.fog=false
 game.Fog.draw(overlay,game,height_at,field)
 assert(scenery_sight.sight.get_pixelv(Vector2i(0,0)).r==1.0 and not overlay.has_node("UnscoutedGround"))
 field.queue_free()
 print("PASS: map trees, houses and masonry share one sight texture through a shutter signal and live fog changes")

func verify_needle_fog(built: Dictionary):
 var game=Rules.new(built.content)
 assert(Debug.start(game,"needle_catwalk_fog",10741))
 var foe=game.at(Vector2i(11,3))
 var painter=game.at(Debug.NEEDLE_SCOUTS.oren)
 var shutter=game.info().site_scenes.filter(func(site):return site.id=="catwalk_shutter")[0]
 assert(game.Fog.active(game) and foe.name=="Sluice marksman" and foe not in game.Fog.enemies(game))
 assert(game.wait_unit(painter) and game.complete_site_scene(shutter).lit)
 assert(foe in game.Fog.enemies(game))
 var restored=Rules.new(built.content)
 assert(restored.import_code(game.export_code("battle"))=="battle" and restored.Fog.sight(restored)==game.Fog.sight(game))
 assert(restored.rewind.use(restored) and not restored.Fog.known(restored,Vector2i(11,3)))
 restored.trials.flags.fog=false
 assert(restored.Fog.known(restored,Vector2i(11,3)))
 var lockhouse=game.info().site_scenes.filter(func(site):return site.id=="lockhouse_lamp")[0]
 var shortcut=Vector2i(16,17);var shelter=Vector2i(19,17)
 for delivered in [false,true]:
  var route=Rules.new(built.content)
  Draft.prepare_playtest(route,built.settings,14,10741,0)
  route.trials.flags.fog=true
  if delivered:route.story_seen.append(route.Outcomes.token(13,"pump_yard_cache"))
  route.start_battle()
  assert(route.Fog.signal_lit(route,lockhouse)==delivered and route.Fog.known(route,shelter)==delivered)
  assert(route.terrain(shortcut)==("=" if delivered else "~"))
 print("PASS: Needle Weir hides the marksman, handles shutter light and recall, and carries the Lowwater reward into the lockhouse lamp")

func verify_wall_sight():
 var fog=Rules.Fog
 var origin=Vector2i(1,1);var diagonal=Vector2i(2,2)
 var walls={Vector2i(2,1):true,Vector2i(1,2):true}
 var wall_at=func(tile):return walls.has(tile)
 assert(not fog.clear_sight(origin,diagonal,wall_at) and not fog.clear_sight(diagonal,origin,wall_at))
 walls.erase(Vector2i(1,2))
 assert(fog.clear_sight(origin,diagonal,wall_at) and fog.clear_sight(diagonal,origin,wall_at))
 assert(fog.clear_sight(origin,Vector2i(2,1),wall_at) and not fog.clear_sight(origin,Vector2i(3,1),wall_at))
 var draft=Draft.new();draft.load_storybook_template()
 var content=draft.compile().content
 var game=Rules.new(content)
 assert(Debug.start(game,"folio_wall_sight",Rules.DEFAULT_COMBAT_SEED))
 var scout=game.at(Vector2i(10,13))
 var wall=Vector2i(11,13);var shadow=Vector2i(12,13);var corner=Vector2i(11,14)
 var foe=game.at(shadow)
 assert(scout.id=="sera" and foe.name=="Page cutter")
 var before=fog.sight(game)
 assert(before.has(wall) and not before.has(shadow) and not game.can_attack(scout,foe))
 assert(game.Fog.enemies(game).all(func(enemy):return enemy!=foe))
 var lamp=fog.hand_lantern_preview(game,scout)
 assert(not lamp.is_empty() and shadow not in lamp and fog.raise_lantern(game,scout))
 var revealed=fog.sight(game).keys().filter(func(tile):return not before.has(tile))
 assert(lamp.size()==revealed.size() and lamp.all(func(tile):return tile in revealed))
 var resumed=Rules.new(content)
 assert(resumed.import_code(game.export_code("battle"))=="battle")
 assert(resumed.trials.flags.fog_walls and resumed.Fog.sight(resumed)==fog.sight(game))
 var old=game.save_data("battle").duplicate(true);old.trials.flags.erase("fog_walls")
 assert(resumed.restore_save(old)=="battle" and not resumed.trials.flags.fog_walls and fog.known(resumed,shadow))
 game.staff_lights.append(wall-Vector2i(1,0))
 assert(fog.known(game,shadow))
 game.staff_lights.clear()
 scout.airborne=true
 assert(fog.known(game,shadow))
 scout.erase("airborne")
 game.next_player_turn()
 var opening=fog.sight(game)
 var projected=fog.movement_sight_preview(game,scout,corner,opening)
 assert(shadow in projected.lit and not fog.known(game,shadow))
 assert(game.move_unit(scout,corner) and fog.known(game,shadow) and game.can_attack(scout,foe))
 var discovered=fog.sight(game).keys().filter(func(tile):return not opening.has(tile))
 assert(projected.lit==discovered)
 var arrived=fog.sight(game)
 assert(projected.shadow==opening.keys().filter(func(tile):return not arrived.has(tile)))
 assert(game.undo_move(scout) and not fog.known(game,shadow))
 # An opened gate uses the passable terrain, so it stops blocking the ray.
 game.info().site_scenes.append({"id":"test_gate","position":[10,13],"opens_tile":[11,13]})
 game.story_seen.append(game.site_scene_token({"id":"test_gate"}))
 assert(game.terrain(wall)=="p" and fog.known(game,shadow))
 print("PASS: ground sight and hand lanterns respect paper walls, movement reveals the patrol, and save, undo and opening a gate preserve the sight rule")

func verify_ridge_sight(content: Dictionary):
 var game=Rules.new(content)
 assert(Debug.start(game,"beacon_scouting_ridge",Rules.DEFAULT_COMBAT_SEED))
 var scout=game.living("player").filter(func(unit):return unit.id=="recruit_tem")[0]
 var chief=game.at(Vector2i(12,5))
 assert(chief.name=="Picket Chief Linn" and chief not in game.Fog.enemies(game))
 assert(game.Fog.standing_sight(game,scout)==5)
 var markers=Node3D.new();root.add_child(markers)
 var scenery=Scenery.new();scenery.batching_enabled=false
 var field=Node3D.new();root.add_child(field);scenery.landscape(field,game)
 var rock=field.get_node("Boulder")
 var paint: ShaderMaterial=field.get_meta(scenery.NightSignal.ROCK_PAINT)
 assert(rock.material_override==paint and paint.get_shader_parameter("ridge_stone"))
 var mask=func():return paint.get_shader_parameter("ridge_sight")
 assert(not scenery.ground_material(1).get_shader_parameter("ridge_stone"))
 var height=func(tile):return scenery.MapSurface.height_at(game,tile)
 game.Fog.draw(markers,game,height,field)
 assert(markers.get_node("UnscoutedGround").material_override.shader==game.Fog.RIDGE_FOG)
 var chief_tile=game.pos(chief)
 assert(mask.call().get_image().get_pixelv(chief_tile).r==0)
 var initial: ImageTexture=mask.call()
 game.Fog.draw(markers,game,height,field)
 assert(mask.call()==initial)
 var ledge=Vector2i(8,3)
 var opening=game.Fog.sight(game)
 var projected=game.Fog.movement_sight_preview(game,scout,ledge,opening)
 assert(game.pos(chief) in projected.lit and chief not in game.Fog.enemies(game))
 assert(game.move_unit(scout,ledge))
 assert(game.Fog.standing_sight(game,scout)==6 and chief in game.Fog.enemies(game))
 game.Fog.draw(markers,game,height,field)
 assert(mask.call().get_image().get_pixelv(chief_tile).r==1)
 game.trials.flags.high_ground=false
 assert(chief not in game.Fog.enemies(game) and game.Fog.standing_sight(game,scout)==5)
 game.Fog.draw(markers,game,height,field)
 assert(mask.call().get_image().get_pixelv(chief_tile).r==0)
 game.trials.flags.high_ground=true
 var before=game.Fog.sight(game)
 var expected=game.Fog.hand_lantern_preview(game,scout)
 assert(game.Fog.raise_lantern(game,scout))
 var discovered=game.Fog.sight(game).keys().filter(func(tile):return not before.has(tile))
 assert(not expected.is_empty() and expected.size()==discovered.size() and expected.all(func(tile):return tile in discovered))
 var resumed=Rules.new(content)
 assert(resumed.import_code(game.export_code("battle"))=="battle")
 assert(resumed.Fog.sight(resumed)==game.Fog.sight(game))
 game.trials.flags.fog=false
 game.Fog.draw(markers,game,height,field)
 assert(mask.call().get_image().get_data().count(255)==game.board_size().x*game.board_size().y)
 markers.free();field.free()
 print("PASS: Tem gains sight on the ridge, the view survives reload, and the rock material follows that sight through movement and live fog changes")

func verify_folio_sites():
 var draft=Draft.new();draft.load_storybook_template()
 var built=draft.compile();var game=Rules.new(built.content)
 Draft.prepare_playtest(game,built.settings,0,1139,0);game.start_battle()
 var north=game.info().site_scenes[0]
 var point=Vector2i(north.position[0],north.position[1])
 var guide=game.living("player").filter(func(unit):return unit.id=="sera")[0]
 guide.x=6;guide.y=7
 var host=Control.new();root.add_child(host)
 var card=TerrainCard.new();card.configure(host);card.inspect(game,point)
 assert(north in game.site_events_at(point) and north not in game.Fog.visible_sites(game))
 assert(card.detail.text.begins_with("Unscouted") and not card.dialogue.visible)
 var field=Node3D.new();root.add_child(field)
 var renderer=Scenery.new();renderer.landscape(field,game)
 var fixtures=field.get_children().filter(func(node):return node.has_meta("scouting_tile"))
 var well=fixtures.filter(func(node):return node.get_meta("scouting_tile")==point)[0]
 var shelter=field.get_node("FoldedShelter_binding_shelter")
 assert(fixtures.size()==6 and not well.visible and not field.get_node("MarginalLantern").visible)
 assert(not shelter.visible and shelter.get_meta("scouting_tile")==Vector2i(17,18))
 assert(fixtures.any(func(node):return node.get_meta("scouting_tile")==Vector2i(7,10) and node.visible))
 assert(field.get_node("InkWell").visible,"The desk's decorative inkwell is always part of the scenery")
 var height_at=func(tile):return .08 if game.terrain(tile)=="=" else 0.0
 game.Fog.draw(field,game,height_at)
 var wash=field.get_node("UnscoutedGround")
 assert(wash.material_override.shader==game.Fog.FOLIO_WASH)
 game.Fog.draw(field,game,height_at)
 assert(field.get_node("UnscoutedGround")==wash)
 var closed_view=game.Fog.sight(game)
 var opened=game.site_scene_token(north)
 game.story_seen.append(opened)
 game.Fog.draw(field,game,height_at,null,closed_view)
 var raised=field.get_node("UnscoutedGround")
 assert(raised!=wash and raised.get_aabb().end.y>wash.get_aabb().end.y)
 game.Fog.draw(field,game,height_at)
 var revealed=field.get_node("UnscoutedGround")
 assert(revealed!=raised and is_equal_approx(revealed.get_aabb().end.y,wash.get_aabb().end.y))
 assert(game.Fog.known(game,game.Winch.far_bank(north)))
 game.story_seen.erase(opened)
 game.staff_lights.append(point)
 game.Fog.draw(field,game,height_at)
 assert(field.has_node("StaffLights") and field.get_node("UnscoutedGround")!=revealed)
 game.staff_lights.clear()
 game.Fog.draw(field,game,height_at)
 assert(not field.has_node("StaffLights"))
 var before=game.Fog.sight(game)
 var preview=game.Fog.hand_lantern_preview(game,guide)
 assert(point in preview and preview.all(func(tile):return not before.has(tile)))
 assert(game.Fog.raise_lantern(game,guide) and north in game.Fog.visible_sites(game))
 renderer.Storybook.refresh_sites(field,game)
 assert(well.visible and not field.get_node("MarginalLantern").visible)
 var discovered=game.Fog.sight(game).keys().filter(func(tile):return not before.has(tile))
 assert(preview.size()==discovered.size() and preview.all(func(tile):return tile in discovered))
 assert(game.Fog.hand_lantern_preview(game,guide).is_empty())
 card.inspect(game,point)
 assert(card.dialogue.visible and card.dialogue.text.begins_with("Ink road"))
 game.next_player_turn();card.inspect(game,point)
 renderer.Storybook.refresh_sites(field,game)
 assert(north not in game.Fog.visible_sites(game) and not card.dialogue.visible)
 assert(not well.visible)
 game.trials.flags.fog=false;card.inspect(game,point)
 game.Fog.draw(field,game,height_at)
 assert(not field.has_node("UnscoutedGround"))
 renderer.Storybook.refresh_sites(field,game)
 assert(north in game.Fog.visible_sites(game) and card.dialogue.visible)
 assert(fixtures.all(func(node):return node.visible))
 field.free();host.free()
 print("PASS: the folio’s unscouted sites shade like ink and reveal their props and terrain cards only in sight")

func verify_hand_lantern_input():
 var app=load("res://main.tscn").instantiate();app.settings_path=""
 var save="/private/tmp/poem-field-visibility-%d.json"%Time.get_ticks_usec()
 app.save_path=save
 root.add_child(app);await process_frame
 var edition=app.storybook_campaign()
 var game=Rules.new(edition.content)
 Draft.prepare_playtest(game,edition.settings,0,811,0);game.start_battle()
 app.game=game;app.make_map();app.show_battle()
 var guide=game.living("player").filter(func(unit):return unit.id=="sera")[0]
 var before=game.save_data("battle").duplicate(true)
 app.click_tile(game.pos(guide))
 var button=app.side.get_node("RaiseLantern")
 assert(not app.markers.has_node("HandLanternPreview"))
 button.mouse_entered.emit()
 assert(app.markers.has_node("HandLanternPreview"))
 button.mouse_exited.emit()
 assert(not app.markers.has_node("HandLanternPreview"))
 button.grab_focus();await process_frame
 assert(app.markers.has_node("HandLanternPreview"))
 button.mouse_entered.emit();button.mouse_exited.emit()
 assert(app.markers.has_node("HandLanternPreview"))
 assert(button.tooltip_text.begins_with("Reveal %d "%game.Fog.hand_lantern_preview(game,guide).size()))
 assert(game.save_data("battle")==before)
 button.release_focus();await process_frame
 assert(not app.markers.has_node("HandLanternPreview"))
 button.grab_focus();app.cancel_selection()
 assert(not app.markers.has_node("HandLanternPreview"))
 await verify_move_reveals_on_arrival(app,game,guide)
 await verify_hand_lamp_visual(app,game,guide)
 await verify_advance_into_fog(app)
 await verify_binding_sight(app)
 await verify_signal_view(app)
 await verify_scouting_reports(app)
 await Shutdown.dispose(app)
 for path in [save,save+".bak"]:
  if FileAccess.file_exists(path):DirAccess.remove_absolute(path)
 print("PASS: keyboard focus previews lantern coverage and clears it when focus or selection changes")

func verify_binding_sight(app):
 var edition=app.title_chronicles()["The Binder’s Folio"]
 var game=Rules.new(edition.content)
 assert(Debug.start(game,Debug.FOLIO_BINDING_LIGHT.id,7108))
 var scout=game.at(Debug.BINDING_PLACEMENT.sera)
 var well=game.at(Debug.BINDING_PLACEMENT.oren)
 var refuge=Debug.BINDING_PLACEMENT.sera
 var riverbank=Vector2i(13,17)
 var landing=Vector2i(17,18)
 scout.x=riverbank.x;scout.y=riverbank.y
 var site=game.Winch.control(game,well)
 assert(site.id=="binding_ink" and not game.Winch.landing_in_fog(game,site,game.pos(well)))
 var before=game.Fog.sight(game)
 var projected=game.Fog.movement_sight_preview(game,scout,refuge,before)
 assert(landing in projected.shadow and game.Winch.landings_losing_sight(game,before,projected.shadow)==1)
 game.staff_lights.append(landing)
 var shared=game.Fog.sight(game)
 assert(landing not in game.Fog.movement_sight_preview(game,scout,refuge,shared).shadow)
 game.staff_lights.clear()
 app.cancel_selection()
 app.game=game;app.make_map();app.show_battle()
 app.click_tile(riverbank)
 assert(app.selected==scout and app.selection_can_move())
 assert(game.movement_path(scout,refuge).size()>1,"The retreat must be reachable from the bank")
 var saved=game.export_code("battle")
 app.preview_route(refuge)
 assert(app.route_preview.has_node("MovementFogPreview") and app.terrain_card.returning_fog.visible)
 assert("Scout the ink-road landing again" in app.terrain_card.returning_fog.text)
 assert(game.export_code("battle")==saved and game.Fog.known(game,landing))
 app.click_tile(refuge)
 while app.busy:await process_frame
 assert(game.pos(scout)==refuge and not game.Fog.known(game,landing))
 assert(game.Fog.sight(game).keys().filter(func(tile):return not before.has(tile))==projected.lit)
 var arrived=game.Fog.sight(game)
 assert(before.keys().filter(func(tile):return not arrived.has(tile))==projected.shadow)
 assert(game.Winch.landing_in_fog(game,site,game.pos(well)) and not app.terrain_card.returning_fog.visible)
 assert(game.import_code(saved)=="battle" and game.Fog.known(game,landing))
 assert(game.Winch.lower(game,game.at(Debug.BINDING_PLACEMENT.oren))==site)
 scout=game.at(riverbank)
 var ink_light=game.Fog.sight(game)
 assert(landing not in game.Fog.movement_sight_preview(game,scout,refuge,ink_light).shadow)
 print("PASS: a move previews returning fog and warns when it would strand an unpainted ink road; staff and painted roads preserve shared sight")

func verify_scouting_reports(app):
 var edition=app.storybook_campaign()
 var game=Rules.new(edition.content)
 Draft.prepare_playtest(game,edition.settings,0,811,0)
 game.trials.flags.scouting_reports=true;game.trials.flags.tactical_rewind=true
 game.start_battle();game.scouting_reports.clear()
 var scout=game.living("player").filter(func(unit):return unit.id=="sera")[0]
 for ally in game.living("player"):
  if ally!=scout:ally.x=ally.x-4;ally.y=1
 scout.x=6;scout.y=10
 var patrol=game.living("enemy").filter(func(unit):return unit.name=="Red ink keeper")[0]
 var original=game.pos(patrol)
 assert(not game.Fog.known(game,original))
 app.game=game;app.make_map();app.show_battle()
 assert(game.move_unit(scout,Vector2i(7,10)) and game.Fog.known(game,original))
 assert(app.checkpoint_action("move") and not game.scouting_reports.has(patrol.id))
 assert(not game.scouted_ground.has(original))
 assert(game.undo_move(scout) and not game.Fog.known(game,original))
 app.click_tile(game.pos(scout));app.raise_field_lantern()
 while app.busy:await process_frame
 var sighting=[original.x,original.y,1,patrol.name,game.item_for(patrol).name]
 assert(game.scouting_reports[patrol.id]==sighting)
 game.next_player_turn()
 assert(not game.Fog.known(game,original))
 var moved=Vector2i(20,8)
 patrol.x=moved.x;patrol.y=moved.y
 var alternate=game.equipment.filter(func(item):return item.kind==patrol.weapon and item.id!=patrol.item)[0]
 patrol.item=alternate.id;game.normalize_equipment(patrol)
 game.Fog.record_scouting(game)
 app.make_map();app.field_map_enabled=true;app.show_battle()
 assert(app.field_map.reports.get(original)==sighting and not app.field_map.reports.has(moved))
 assert(not original in app.field_map.enemies and not moved in app.field_map.enemies)
 app.field_map.tile_pressed.emit(original)
 assert(app.terrain_card.tile==original and "Enemy last seen · Turn 1" in app.terrain_card.detail.text)
 assert("Charted · outside current sight" in app.terrain_card.detail.text)
 assert(app.terrain_card.last_sighting.text=="%s\n%s"%[sighting[3],sighting[4]])
 await process_frame;await process_frame
 assert(app.terrain_card.last_sighting.visible and app.terrain_card.size.y<170,"The archived sighting keeps its observed weapon in a compact card")
 var resumed=Rules.new(edition.content)
 assert(resumed.import_code(game.export_code("battle"))=="battle")
 assert(resumed.scouting_reports==game.scouting_reports)
 assert(resumed.scouted_ground==game.scouted_ground and resumed.scouted_ground.has(original))
 var older=game.save_data("battle")
 older.scouting_reports[patrol.id]=sighting.slice(0,3)
 assert(resumed.restore_save(older)=="battle" and resumed.scouting_reports[patrol.id]==sighting.slice(0,3))
 app.terrain_card.inspect(resumed,original)
 assert("Enemy last seen · Turn 1" in app.terrain_card.detail.text and not app.terrain_card.last_sighting.visible)
 var prior=game.save_data("battle").duplicate(true);prior.erase("scouting_reports");prior.trials.flags.erase("scouting_reports")
 prior.rewind.opening.erase("scouting_reports");prior.rewind.opening.trials.flags.erase("scouting_reports")
 assert(resumed.restore_save(prior)=="battle" and resumed.scouting_reports.is_empty())
 var invalid=game.save_data("battle").duplicate(true);invalid.scouting_reports[patrol.id]=[11.5,9,1]
 assert(not resumed.valid_save(invalid))
 invalid.scouting_reports[patrol.id]=[original.x,original.y,1,patrol.name,{"item":alternate.id}]
 assert(not resumed.valid_save(invalid))
 assert(game.Fog.raise_lantern(game,scout))
 game.Fog.record_scouting(game)
 assert(not game.scouting_reports.has(patrol.id) and not game.Fog.known(game,moved))
 assert(game.rewind.use(game) and game.scouting_reports[patrol.id]==sighting)
 scout=game.living("player").filter(func(unit):return unit.id=="sera")[0]
 patrol=game.living("enemy").filter(func(unit):return unit.name=="Red ink keeper")[0]
 assert(game.pos(patrol)==original)
 patrol.x=moved.x;patrol.y=moved.y
 patrol.item=alternate.id;game.normalize_equipment(patrol)
 scout.x=21;scout.y=8
 game.Fog.record_scouting(game)
 var resighted=[moved.x,moved.y,2,patrol.name,alternate.name]
 assert(game.scouting_reports[patrol.id]==resighted and not game.Fog.known(game,original))
 scout.x=6;scout.y=8
 var report=game.Fog.unconfirmed_reports(game,game.Fog.sight(game))
 assert(report.get(moved)==resighted and not report.has(original))
 game.trials.flags.scouting_reports=false
 assert(game.Fog.unconfirmed_reports(game,game.Fog.sight(game)).is_empty())
 game.start_battle()
 assert(game.scouting_reports.is_empty())
 print("PASS: committed lantern sightings retain the observed weapon through fog, save and recall, read old coordinates, reject invalid snapshots, update only once resighted and clear when scouted empty")

func verify_move_reveals_on_arrival(app,game,guide: Dictionary):
 guide.x=6;guide.y=8
 app.make_map(false);app.show_battle()
 var keeper=game.living("enemy").filter(func(unit):return unit.name=="Red ink keeper")[0]
 var well=Vector2i(13,8)
 assert(not app.unit_nodes[keeper.id].visible)
 app.preview_route(well)
 assert(app.markers.find_child("InkRoadPreview",true,false)==null)
 var wash=app.markers.get_node("UnscoutedGround")
 app.click_tile(game.pos(guide))
 assert(app.markers.get_node("UnscoutedGround")==wash)
 var before=game.save_data("battle").duplicate(true)
 var opening=game.Fog.sight(game)
 var destination=Vector2i(9,7)
 var projected=game.Fog.movement_sight_preview(game,guide,destination,opening)
 assert(game.pos(keeper) in projected.lit and well in projected.lit)
 app.cursor_visible=true;app.cursor_tile=destination-Vector2i.RIGHT
 app.move_map_cursor(Vector2i.RIGHT)
 assert(app.terrain_card.scouting.text=="After moving · %d new tiles in sight"%projected.lit.size())
 assert(app.terrain_card.scouting.visible and app.route_preview.has_node("MovementSightPreview"))
 assert(app.markers.get_node("UnscoutedGround")==wash and not app.unit_nodes[keeper.id].visible)
 assert(game.save_data("battle")==before)
 app.preview_route(Vector2i(-1,-1))
 assert(not app.terrain_card.scouting.visible and not app.route_preview.has_node("MovementSightPreview"))
 app.preview_route(destination)
 assert(app.terrain_card.scouting.visible)
 app.activate_map_cursor()
 assert(app.busy and game.pos(guide)==destination and not app.terrain_card.scouting.visible)
 assert(app.markers.get_node("UnscoutedGround")==wash and not app.unit_nodes[keeper.id].visible)
 assert(not app.side.get_parent().visible)
 assert(not app.markers.has_node("ScoutingDiscoveries") and not app.ui.has_node("ScoutingReport"))
 while app.busy:await process_frame
 assert(app.unit_nodes[keeper.id].visible and app.side.get_parent().visible)
 var discovered=game.Fog.sight(game).keys().filter(func(tile):return not opening.has(tile))
 assert(projected.lit==discovered)
 assert(app.markers.get_node("UnscoutedGround")!=wash)
 var discovery=app.markers.get_node("ScoutingDiscoveries")
 assert(discovery.mesh.get_surface_count()==1)
 assert(app.ui.get_node("ScoutingReport").get_child(0).text=="1 enemy and 1 site came into view.")
 var surveyed=game.save_data("battle").duplicate(true)
 app.preview_route(well)
 var draft=app.markers.find_child("InkRoadPreview",true,false)
 var span=draft.mesh.get_aabb()
 var upper=game.info().site_scenes.filter(func(site):return site.id=="upper_ink")[0]
 var landing=game.Winch.far_bank(upper)
 assert(roundi(span.position.x)==14 and span.end.x>landing.x+.4 and span.end.x<landing.x+.5)
 assert(roundi(span.position.z)==8 and roundi(span.end.z)==8)
 assert(game.terrain(Vector2i(14,8))=="~" and game.save_data("battle")==surveyed)
 app.preview_route(Vector2i(12,8))
 assert(app.markers.find_child("InkRoadPreview",true,false)==null)
 app.cancel_selection()
 assert(game.pos(guide)==Vector2i(6,8) and not app.unit_nodes[keeper.id].visible)
 assert(not app.markers.has_node("ScoutingDiscoveries") and not app.ui.has_node("ScoutingReport"))
 app.preview_route(well)
 assert(app.markers.find_child("InkRoadPreview",true,false)==null)
 print("PASS: keyboard movement previews the exact sight, arriving reveals the keeper and well, and undo closes the new sight")

func verify_hand_lamp_visual(app,game,guide: Dictionary):
 var lamp_path="HandLamp/SignalLantern"
 assert(not app.unit_nodes[guide.id].has_node(lamp_path))
 var foe=game.living("enemy").filter(func(unit):return unit.name=="Red ink keeper")[0]
 var rng=game.rng.state
 app.click_tile(game.pos(guide))
 var command=app.side.get_node("RaiseLantern")
 command.mouse_entered.emit()
 assert(app.markers.has_node("HandLanternPreview"))
 app.raise_field_lantern()
 command.mouse_exited.emit();command.mouse_entered.emit()
 var original=app.unit_nodes[guide.id]
 assert(app.busy and guide.acted and guide.lantern_raised and original.hand_lift<0)
 assert(original.hand_light.light_energy==0.0 and original.hand_glass.emission_energy_multiplier==0.0)
 assert(original.hand_shutters.all(func(shutter):return is_zero_approx(shutter.rotation.y)))
 assert(not app.unit_nodes[foe.id].visible and not app.ui.has_node("ScoutingReport"))
 assert(not app.markers.has_node("HandLanternPreview"))
 var raised=false
 var washed=false
 var opened=false
 while app.busy:
  if is_instance_valid(original) and original.hand_lift>.12:raised=true
  if raised and is_instance_valid(original) and original.hand_light.light_energy>.75:
   opened=opened or (is_equal_approx(original.hand_shutters[0].rotation.y,-.99) and is_equal_approx(original.hand_shutters[1].rotation.y,.99))
  var fog=app.markers.get_node_or_null(NodePath(game.Fog.WASH_REVEAL))
  if fog!=null:
   washed=true
   assert(opened and fog.material_override.shader==game.Fog.FOLIO_WASH)
   assert(not app.unit_nodes[foe.id].visible and not app.ui.has_node("ScoutingReport"))
  await process_frame
 assert(raised and washed and app.unit_nodes[foe.id].visible and game.rng.state==rng)
 assert(not app.markers.has_node(NodePath(game.Fog.WASH_REVEAL)))
 assert(app.markers.has_node("ScoutingDiscoveries") and app.ui.has_node("ScoutingReport"))
 var bearer=app.unit_nodes[guide.id]
 var lamp=bearer.get_node(lamp_path)
 assert(lamp.is_visible_in_tree())
 assert(lamp.get_node("LampGlass").material_override.emission_enabled)
 assert(lamp.get_node("LampGlass").material_override!=bearer.Lantern.glass(true))
 assert(lamp.get_node("FlameHalo").material_override.albedo_color.a>.5)
 assert(is_equal_approx(lamp.get_node("SignalGlow").omni_range,1.65))
 bearer.sprite.position.y+=.3
 bearer.update_hand_lamp()
 assert(is_equal_approx(lamp.get_parent().position.y,bearer.sprite.position.y+.5))
 game.trials.flags.fog=false;app.refresh_pieces()
 assert(not app.unit_nodes[guide.id].has_node(lamp_path))
 game.trials.flags.fog=true;app.refresh_pieces()
 assert(app.unit_nodes[guide.id].has_node(lamp_path))
 game.next_player_turn();app.refresh_pieces()
 assert(not app.unit_nodes[guide.id].has_node(lamp_path))
 app.click_tile(game.pos(guide))
 app.raise_field_lantern()
 assert(app.busy)
 var skip=InputEventKey.new();skip.keycode=KEY_TAB;skip.pressed=true;app._input(skip)
 while app.busy:await process_frame
 assert(not app.skip_combat and app.unit_nodes[guide.id].has_node(lamp_path) and app.unit_nodes[foe.id].visible)
 assert(not app.markers.has_node(NodePath(game.Fog.WASH_REVEAL)))
 assert(game.rng.state==rng)
 print("PASS: lifting the lantern raises and lights the prop before revealing sight, Skip uses the same result, and the lamp follows the sprite until expiry")

func verify_advance_into_fog(app):
 var edition=app.storybook_campaign()
 var game=Rules.new(edition.content)
 Draft.prepare_playtest(game,edition.settings,0,811,0);game.start_battle()
 var lyra=game.living("player")[0]
 var patrol=game.living("enemy").filter(func(unit):return unit.name=="Red ink keeper")[0]
 lyra.x=8;lyra.y=1;patrol.x=12;patrol.y=1
 var target=game.pos(patrol)
 assert(not game.Fog.known(game,target))
 assert(game.field_move(lyra,target).is_empty() and not lyra.moved)
 game.trials.flags.fog_probe=true
 var route=game.movement_path(lyra,target,true)
 assert(route.size()==5 and route.back()==target)
 patrol.y=2
 assert(game.movement_path(lyra,target,true)==route)
 patrol.y=1
 app.game=game;app.make_map();app.show_battle()
 assert(not app.unit_nodes[patrol.id].visible)
 app.click_tile(game.pos(lyra))
 assert(app.markers.has_node("UnscoutedMovementRange"))
 app.preview_route(target)
 var projected=app.route_preview.get_node("MovementSightPreview")
 var caption=app.terrain_card.scouting.text
 var shadow=app.route_preview.get_node("MovementFogPreview").mesh.get_aabb()
 var shadow_label=app.terrain_card.returning_fog.text
 assert(caption.begins_with("If reached · ") and app.terrain_card.scouting.visible)
 assert(not app.terrain_card.route_cost.visible)
 assert(not app.unit_nodes[patrol.id].visible)
 patrol.y=2
 app.preview_route(Vector2i(-1,-1))
 app.preview_route(target)
 assert(app.route_preview.get_node("MovementSightPreview").mesh.get_aabb()==projected.mesh.get_aabb())
 assert(app.route_preview.get_node("MovementFogPreview").mesh.get_aabb()==shadow)
 assert(app.terrain_card.returning_fog.text==shadow_label)
 assert(app.terrain_card.scouting.text==caption)
 assert(not app.terrain_card.route_cost.visible)
 patrol.y=1
 app.cursor_visible=true;app.cursor_tile=target
 app.activate_map_cursor()
 assert(app.busy and game.pos(lyra)==Vector2i(11,1) and lyra.acted)
 assert(not app.unit_nodes[patrol.id].visible)
 while app.busy:await process_frame
 assert(app.unit_nodes[patrol.id].visible and not game.undo_move(lyra))
 var restored=Rules.new(edition.content)
 assert(restored.import_code(game.export_code("battle"))=="battle")
 var scout=restored.living("player")[0]
 assert(restored.trials.flags.fog_probe and scout.acted and restored.pos(scout)==Vector2i(11,1))
 print("PASS: an unseen patrol leaves the preview unchanged, then stops Lyra before contact and spends her action")

func verify_signal_view(app):
 var edition=app.storybook_campaign()
 var game=Rules.new(edition.content)
 Draft.prepare_playtest(game,edition.settings,0,811,0);game.start_battle()
 var site=game.info().site_scenes.filter(func(entry):return entry.id=="margin_lantern")[0]
 var point=game.Winch.point(site.position)
 app.game=game;app.make_map();app.show_battle()
 app.preview_route(point)
 assert(app.terrain_card.signal_preview.is_empty() and app.markers.find_child("SignalLightPreview",true,false)==null)
 var lyra=game.living("player")[0];lyra.x=point.x;lyra.y=point.y
 var copyist=game.living("enemy").filter(func(unit):return unit.name=="Copyist")[0]
 copyist.x=22;copyist.y=8
 assert(not game.Fog.known(game,game.pos(copyist)))
 var unopened=game.save_data("battle").duplicate(true)
 assert(game.restore_save(unopened)=="battle")
 copyist=game.living("enemy").filter(func(unit):return unit.name=="Copyist")[0]
 app.make_map();app.show_battle()
 var preview_state=game.save_data("battle").duplicate(true)
 var previous_sight=game.Fog.sight(game)
 app.preview_route(point)
 var expected=app.terrain_card.signal_preview.duplicate()
 assert(game.pos(copyist) in expected and expected.size()==36)
 assert("36 tiles outside current sight" in app.terrain_card.dialogue.text)
 assert(app.route_preview.has_node("SignalLightPreview") and not app.unit_nodes[copyist.id].visible)
 var preview_mesh=app.route_preview.get_node("SignalLightPreview")
 app.preview_route(point)
 assert(app.route_preview.get_node("SignalLightPreview")==preview_mesh and app.terrain_card.signal_preview==expected)
 app.terrain_card.inspect(game,Vector2i(1,0))
 app.preview_route(point)
 assert(app.terrain_card.tile==point and app.terrain_card.signal_preview==expected)
 app.preview_route(Vector2i(-1,-1))
 assert(app.terrain_card.signal_preview.is_empty() and not app.route_preview.has_node("SignalLightPreview"))
 app.click_tile(point);app.focus_map_unit()
 await app.map_navigation.motion.finished
 app.focus_map_point(point)
 assert(app.route_preview.has_node("SignalLightPreview") and game.save_data("battle")==preview_state)
 var before=app.map_navigation.capture_view()
 var lamp=app.scenery.Storybook.signal_lamp(app.world,point)
 var shutter=lamp.get_node("PaperHouse/LeftShutter")
 var paper=lamp.get_node("PaperHouse/LanternPaper").material_override
 assert(is_zero_approx(shutter.rotation.y) and is_zero_approx(paper.emission_energy_multiplier))
 app.wait_action()
 assert(app.screen=="dialogue" and not game.Fog.known(game,game.pos(copyist)))
 assert("under Lyra’s hand" in app.dialogue_lines[0].text and "{visitor}" in site.lines[0].text)
 app.finish_dialogue()
 var saw_warming=false
 while app.busy:
  if is_instance_valid(lamp) and lamp.is_inside_tree() and paper.emission_energy_multiplier>.03:
   saw_warming=true
   assert(app.screen=="battle" and shutter.rotation.y<-.1)
   assert(not app.unit_nodes[copyist.id].visible and game.Fog.sight(game)==previous_sight)
  await process_frame
 assert(saw_warming)
 assert(app.screen=="battle" and app.cursor_visible and app.cursor_tile==point)
 assert(app.map_navigation.capture_view()==before)
 assert(app.unit_nodes[copyist.id].visible and game.site_scene_token(site) in game.story_seen)
 var revealed=game.Fog.sight(game).keys().filter(func(tile):return not previous_sight.has(tile))
 assert(revealed.size()==expected.size() and expected.all(func(tile):return tile in revealed))
 app.preview_route(point)
 assert(app.terrain_card.signal_preview.is_empty() and app.markers.find_child("SignalLightPreview",true,false)==null)
 assert(app.ui.get_node("ScoutingReport").get_child(0).text=="Signal lit. 1 enemy and 1 site came into view.")
 assert(app.markers.has_node("ScoutingDiscoveries"))
 var opened=app.scenery.Storybook.signal_lamp(app.world,point)
 assert(opened.get_node("PaperHouse/RightShutter").rotation.y>.99 and opened.get_node("PaperHouse/LanternGlow").light_energy>.5)
 var skipped=Rules.new(edition.content)
 assert(skipped.restore_save(unopened)=="battle")
 app.game=skipped;app.make_map();app.show_battle()
 app.click_tile(point);app.wait_action();app.finish_dialogue()
 while app.screen=="dialogue":await process_frame
 assert(app.busy and not skipped.Fog.known(skipped,game.pos(copyist)))
 var skip=InputEventKey.new();skip.keycode=KEY_TAB;skip.pressed=true;app._input(skip)
 while app.busy:await process_frame
 assert(not app.skip_combat and skipped.export_code("battle")==game.export_code("battle"))
 assert(app.unit_nodes[copyist.id].visible)
 print("PASS: a scouted lamp previews the exact new sight, its shutters warm before revealing the enemy, and Tab saves the same result")

func verify_authored_lamp():
 var draft=Draft.new();draft.load_riverwatch_template()
 var site={"id":"landing_signal","position":[7,4],"signal_light":true,"signal_range":7,"lines":[]}
 draft.data.chapters[0].level.site_scenes=[site];draft.data.settings.fog=true
 assert(draft.playtest_problem().is_empty())
 var edition=draft.compile();var game=Rules.new(edition.content)
 Draft.prepare_playtest(game,edition.settings,0,811,0);game.start_battle()
 var scenery=Scenery.new();scenery.batching_enabled=false
 var scout=game.living("player")[0];scout.x=7;scout.y=4
 for lit in [false,true]:
  var field=Node3D.new();root.add_child(field);scenery.landscape(field,game)
  var post=field.get_node("ShutterLamp")
  assert(post.get_meta("signal_tile")==Vector2i(7,4))
  verify_lantern(post.get_node("SignalLantern"),lit)
  field.free()
  var context=scenery.combat_context(game,{"x":8,"y":4},{"x":9,"y":4})
  assert(context.field_signal.lit==lit)
  var stage=Node3D.new();root.add_child(stage);scenery.battle_landscape(stage,Vector3(35,0,0),context)
  verify_lantern(stage.get_node("ShutterLamp/SignalLantern"),lit)
  stage.free()
  if not lit:
   assert(game.wait_unit(scout) and game.complete_site_scene(site).lit)
 game.trials.flags.fog=false
 assert(scenery.default_signal_sites(game).is_empty())
 print("PASS: an authored village signal opens the same shutters on the map and nearby arena")

func verify_station(game,lit: bool):
 var scenery=Scenery.new();scenery.batching_enabled=false
 var snapshot=game.save_data("battle").duplicate(true)
 var field=Node3D.new();root.add_child(field);scenery.landscape(field,game)
 var posts=field.find_children("ShutterLamp*","Node3D",false,false)
 var stations=scenery.NightSignal.stations(game.info())
 assert(posts.size()==stations.filter(func(site):return site.id!="ladder_lamp").size())
 assert(field.has_node("LadderSignalStation/SignalLantern"))
 var post=posts.filter(func(node):return node.get_meta("signal_tile")==Vector2i(10,6))[0]
 verify_lantern(post.get_node("SignalLantern"),lit)
 field.free()
 var first={"x":8,"y":5};var second={"x":9,"y":5}
 var context=scenery.combat_context(game,first,second)
 assert(context.night_signal.lit==lit and context.night_signal.side==1)
 assert(scenery.combat_context(game,first,second,-1).night_signal.side==-1)
 var away=scenery.combat_context(game,{"x":14,"y":9},{"x":15,"y":9})
 assert(away.night_signal.is_empty())
 var stage=Node3D.new();root.add_child(stage);scenery.battle_landscape(stage,Vector3(35,0,0),context)
 var shelter=stage.get_node("NightSignalShelter")
 verify_lantern(shelter.get_node("SignalLantern"),lit)
 assert(stage.get_node("ArenaGround").material_override.get_shader_parameter("night_field"))
 assert(not scenery.ground_material(0).get_shader_parameter("night_field"))
 assert(shelter.position.z<-5.0 and stage.find_children("PassBeacon*","Node3D",false,false).size()==2)
 stage.free()
 assert(game.save_data("battle")==snapshot)

func verify_lantern(lamp: Node3D,lit: bool):
 assert(lamp.get_meta("signal_open")==lit and lamp.has_node("SignalGlow")==lit)
 var pane=lamp.get_node("LampGlass") as MeshInstance3D
 assert(pane.material_override.emission_enabled==lit)
 assert(pane.material_override.transparency==BaseMaterial3D.TRANSPARENCY_ALPHA)
 assert(pane.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF and lamp.has_node("WickCup"))
 assert(lamp.has_node("WickFlame")==lit)
 if lit:
  var flame=lamp.get_node("WickFlame")
  var fire=flame.get_child(0) as MeshInstance3D
  var glazing=pane.transform*pane.get_aabb()
  for phase in range(12):
   flame.seek_phase(TAU*phase/12.0)
   assert(glazing.encloses(flame.transform*fire.transform*fire.get_aabb()))
 var shutters=lamp.find_children("SignalShutter*","Node3D",false,false)
 assert(shutters.size()==2 and shutters.all(func(hinge):return (absf(hinge.rotation.y)>.8)==lit))
