extends SceneTree

const Draft=preload("res://scripts/campaign_draft.gd")
const Rules=preload("res://scripts/rules.gd")
const Drills=preload("res://scripts/debug_experiments.gd")
const Shutdown=preload("helpers/game_shutdown.gd")

func _initialize():call_deferred("run")

func bram(game) -> Dictionary:
 return game.living("player").filter(func(unit):return unit.id=="bram")[0]

func run():
 var app=load("res://main.tscn").instantiate()
 app.settings_path="";app.save_path=""
 root.add_child(app);await process_frame
 var canon=app.roads_between_campaign()
 var game=Rules.new(canon.content);app.game=game;app.story=canon.story
 assert(Drills.start(game,"forecast_rain",67))
 var road=Vector2i(8,4)
 assert(game.turn==2 and game.Rain.active(game))
 assert(game.travel_cost(bram(game),".")==2 and game.travel_cost(bram(game),"p")==1)
 assert(game.travel_cost(game.living("enemy")[0],".")==2 and game.travel_cost({"airborne":true},".")==1)
 assert(Vector2i(7,5) in game.movement_path(bram(game),road) and game.reachable(bram(game))[road]==6)
 var wet=game.save_data("battle").duplicate(true)
 var resumed=Rules.new(canon.content)
 assert(resumed.restore_save(wet)=="battle" and resumed.Rain.active(resumed))
 assert(resumed.movement_path(bram(resumed),road)==game.movement_path(bram(game),road))
 resumed.begin_enemy_phase()
 assert(resumed.Rain.active(resumed))
 resumed.next_player_turn()
 assert(resumed.turn==3 and resumed.Rain.active(resumed))
 resumed.begin_enemy_phase();resumed.next_player_turn()
 assert(resumed.turn==4 and not resumed.Rain.active(resumed) and resumed.Rain.headline(resumed).is_empty())
 wet.campaign_id="b9cc30e41afa5056aa07f3421eb2ba405b0c97ec470e9b2c60377d8a99a3b25b"
 wet.trials.flags.erase("forecast_rain")
 assert(resumed.restore_save(wet)=="battle" and not resumed.Rain.active(resumed))

 game.turn=1
 assert(game.Rain.headline(game)=="Rain on turn 2" and game.Rain.briefing(game).contains("turns 2–3"))
 assert(Vector2i(7,4) in game.movement_path(bram(game),road) and game.reachable(bram(game))[road]==4)
 app.make_map();app.show_battle()
 assert(app.world.get_node("AmbientDrift").kind=="leaves")
 app.selected=bram(game)
 app.preview_route(road)
 assert(app.terrain_card.route_cost.text=="Route · 4/%d movement"%game.movement_allowance(app.selected))
 app.cancel_selection()
 assert(not app.terrain_card.route_cost.visible)
 var dry_lighting=app.lighting_state()
 game.turn=2
 app.cursor_visible=true;app.cursor_tile=Vector2i(5,4)
 var view=app.map_navigation.capture_view()
 app.show_battle()
 assert(app.cursor_tile==Vector2i(5,4) and app.cursor_visible and app.map_navigation.capture_view().size==view.size)
 assert(app.terrain_card.detail.text.contains("Rain-softened"))
 assert(app.terrain_card.values.text.begins_with("Move 2"))
 app.selected=bram(game)
 var before_preview=game.save_data("battle")
 app.preview_route(road)
 assert(app.terrain_card.route_cost.text=="Route · 6/%d movement"%game.movement_allowance(app.selected))
 assert(game.save_data("battle")==before_preview)
 app.cancel_selection()
 var drift=app.world.get_node("AmbientDrift")
 assert(drift.kind=="rain")
 var wet_lighting=app.lighting_state()
 assert(wet_lighting.energy<dry_lighting.energy and wet_lighting.top.get_luminance()<dry_lighting.top.get_luminance())
 var stage=Node3D.new();root.add_child(stage)
 var context=app.scenery.combat_context(game,bram(game),{"x":5,"y":4})
 app.scenery.battle_landscape(stage,Vector3.ZERO,context)
 var arena=stage.get_node("AmbientDrift")
 drift.seek_elapsed(1.71);app.scenery.transfer_environment_motion(app.world,stage,"road")
 assert(arena.kind=="rain" and is_equal_approx(arena.elapsed,drift.elapsed))
 var map_lighting=app.battle_lighting(context.environment,true,context.field_setting,context.lighting,false,context.scheduled_rain)
 var arena_lighting=app.lighting_state()
 assert(map_lighting==wet_lighting)
 assert(arena_lighting.top==wet_lighting.top and arena_lighting.clouds==wet_lighting.clouds)
 assert(arena_lighting.fog.fog_depth_end==51.0 and arena_lighting.fog.fog_enabled)
 app.restore_lighting(map_lighting)
 stage.free()
 game.trials.flags.forecast_rain=false;app.show_battle()
 assert(app.world.get_node("AmbientDrift").kind=="leaves" and app.terrain_card.values.text.begins_with("Move 1"))
 assert(app.lighting_state()==dry_lighting)
 verify_editor()
 await verify_greywood(app,canon)
 await verify_snow(app,canon)
 verify_weather_dialogue(canon)
 await Shutdown.dispose(app)
 print("PASS: the two armies’ rain movement, clear and paved routes, timed display, save and old save, arena rainfall and editor schedule")
 quit()

func verify_snow(app,canon: Dictionary):
 var game=Rules.new(canon.content);app.game=game;app.story=canon.story
 assert(Drills.start(game,"windscar_snow",67))
 var rider=bram(game)
 var stair=Vector2i(7,2);var crossing=Vector2i(11,5);var drift=Vector2i(6,4)
 assert(game.turn==2 and game.Snow.active(game))
 assert(not game.reachable(rider).has(stair))
 assert(game.travel_cost(rider,".",drift)==2 and game.travel_cost({"airborne":true},".",drift)==1)
 assert(game.travel_cost(game.at(Vector2i(9,2)),".",drift)==2)
 assert(game.travel_cost(rider,"p",drift)==1)
 var from=game.pos(rider)
 var plan=game.reachable(rider,{},20)
 assert(plan[crossing]==13 and Vector2i(6,8) in game.path_from_costs(rider,crossing,plan))
 var tactician=preload("res://scripts/tactics.gd").new()
 assert(tactician._reverse_field(game,rider,[crossing],{})[from]==plan[crossing])
 var saved=game.export_code("battle")
 var resumed=Rules.new(canon.content)
 assert(resumed.import_code(saved)=="battle" and resumed.Snow.active(resumed))
 assert(resumed.reachable(bram(resumed),{},20)==plan)
 game.turn=1
 assert(game.Snow.headline(game)=="Snow on turn 2" and game.Snow.briefing(game).contains("sheep track"))
 assert(game.reachable(rider)[stair]==4)
 var clear=game.reachable(rider,{},20)
 assert(clear[crossing]==11 and Vector2i(7,2) in game.path_from_costs(rider,crossing,clear))
 app.make_map();app.show_battle()
 assert(app.world.get_node("AmbientDrift").kind=="wind")
 verify_conifer_snow(app.world,false)
 game.turn=2
 app.cursor_visible=true;app.cursor_tile=drift
 app.show_battle()
 assert(app.cursor_visible and app.terrain_card.detail.text.contains("Snowdrift"))
 assert(app.terrain_card.values.text.begins_with("Move 2"))
 var snow=app.world.get_node("AmbientDrift")
 assert(snow.kind=="snow" and snow.particle_position(snow.states[0],.2).y>snow.particle_position(snow.states[0],.8).y)
 assert(snow.snow_direction==snow.PASS_SNOW_WIND)
 verify_conifer_snow(app.world,true)
 var stage=Node3D.new();root.add_child(stage)
 var context=app.scenery.combat_context(game,game.at(Vector2i(8,2)),game.at(Vector2i(9,2)))
 assert(context.snowdrifts.any(func(sample):return sample.tile==Vector2i(9,2)))
 var north=app.scenery.combat_context(game,{"x":8,"y":3},{"x":8,"y":2})
 assert(north.snow_direction.is_equal_approx(Vector2(-snow.snow_direction.y,snow.snow_direction.x)))
 var reversed=app.scenery.combat_context(game,game.at(Vector2i(8,2)),game.at(Vector2i(9,2)),-1)
 assert(reversed.snow_direction.is_equal_approx(-snow.snow_direction))
 app.scenery.battle_landscape(stage,Vector3.ZERO,context)
 verify_conifer_snow(stage,true)
 var arena=stage.get_node("AmbientDrift")
 snow.seek_elapsed(1.71);app.scenery.transfer_environment_motion(app.world,stage,"mountain")
 assert(arena.kind=="snow" and arena.snow_direction.is_equal_approx(snow.snow_direction) and is_equal_approx(arena.elapsed,snow.elapsed))
 var state: Dictionary=arena.states[0]
 var before=arena.particle_position(state,.55)
 arena.seek_elapsed(3.70)
 var after=arena.particle_position(state,.55)
 assert(before.y==after.y and not is_equal_approx(before.x,after.x))
 for effect in [snow,arena]:
  for elapsed in [0.0,.74,1.71,2.84,3.70]:
   effect.seek_elapsed(elapsed)
   for flake in effect.states:
    for age in [0.0,.25,.5,.75,1.0]:
     assert(effect.cloud.multimesh.custom_aabb.has_point(effect.particle_position(flake,age)))
 var frosted_sky=windscar_panorama(stage)
 assert(frosted_sky.resource_path.ends_with("windscar-storm.webp") and frosted_sky.get_size()==Vector2(1774,887))
 assert(stage.find_children("*","MeshInstance3D",true,false).any(func(node):
  var paint=node.material_override
  return paint is ShaderMaterial and paint.shader.resource_path=="res://assets/shaders/ground.gdshader" and paint.get_shader_parameter("frost_dusting")==true))
 var slate=app.scenery.PassEscarpment.slate_finish(app.scenery.atlas,true)
 assert(slate.get_shader_parameter("frost_dusting") and not app.scenery.PassEscarpment.slate_finish(app.scenery.atlas).get_shader_parameter("frost_dusting"))
 var layered=app.scenery.PassEscarpment.cliff_finish(app.scenery.atlas,true)
 assert(layered.get_shader_parameter("frost_cover")<1.0 and layered.get_shader_parameter("ravine_weathering"))
 assert(stage.find_children("*","MeshInstance3D",true,false).any(func(node):return node.material_override==layered))
 var courses=app.scenery.PassEscarpment.weathered_courses().surface_get_arrays(0)
 var original_courses=app.scenery.PassEscarpment.mesh().surface_get_arrays(0)
 assert(courses[Mesh.ARRAY_VERTEX]==original_courses[Mesh.ARRAY_VERTEX])
 assert(courses[Mesh.ARRAY_NORMAL]!=original_courses[Mesh.ARRAY_NORMAL])
 for normal in courses[Mesh.ARRAY_NORMAL]:assert(normal.y>0 and is_equal_approx(normal.length(),1.0))
 var mesh=stage.get_node("Snowdrift").mesh
 for normal in mesh.surface_get_arrays(0)[Mesh.ARRAY_NORMAL]:assert(normal.y>.65)
 stage.free()
 game.turn=5;app.show_battle()
 assert(app.world.get_node("AmbientDrift").kind=="wind" and game.reachable(rider)[stair]==4)
 verify_conifer_snow(app.world,false)
 var clear_stage=Node3D.new();root.add_child(clear_stage)
 var clear_context=app.scenery.combat_context(game,game.at(Vector2i(8,2)),game.at(Vector2i(9,2)))
 app.scenery.battle_landscape(clear_stage,Vector3.ZERO,clear_context)
 verify_conifer_snow(clear_stage,false)
 var clear_sky=windscar_panorama(clear_stage)
 assert(clear_sky.resource_path.ends_with("windscar-saddle.webp") and clear_sky.get_size()==frosted_sky.get_size())
 clear_stage.free()
 game.turn=2;game.trials.flags.forecast_snow=false;app.show_battle()
 assert(app.terrain_card.values.text.begins_with("Move 1"))
 var draft=Draft.new();draft.load_roads_between_template()
 var index=draft.index_for("chapter_07")
 var level=draft.data.chapters[index].level
 assert(level.snow.tiles.size()==10 and draft.playtest_problem(index).is_empty())
 var editor=load("res://scripts/campaign_editor.gd").new()
 var host=VBoxContainer.new();root.add_child(host)
 editor.draft=draft;editor.build_snow_controls(host,level)
 host.find_child("EditorFirstSnow",true,false).value=3
 host.find_child("EditorSnowSight",true,false).button_pressed=true
 var reopened=Draft.new();assert(reopened.decode(draft.encode()).is_empty())
 var compiled=reopened.compile()
 assert(compiled.content.chapters[index].snow.first==3 and compiled.content.chapters[index].snow.shrouds_sight)
 verify_snow_scouting(compiled.content)
 level.snow.tiles.append([0,0]);assert(draft.playtest_problem(index).contains("plain, hill, or forest"))
 level.snow.tiles.pop_back()
 level.snow.tiles.append(level.snow.tiles[0]);assert(draft.playtest_problem(index).contains("once"))
 host.free();editor.free()
 print("PASS: Windscar’s alternate route, equal AI and player drift costs, flight, exact save, arena snowfall, geometry, and draft schedule")

func verify_conifer_snow(world: Node3D,snow: bool):
 var atlas=load("res://assets/art/conifer-crowns-v1.png")
 var crowns=world.find_children("*","MeshInstance3D",true,false).filter(func(mesh):
  var material=mesh.material_override
  return material is ShaderMaterial and material.get_shader_parameter("plant_atlas")==atlas)
 assert(not crowns.is_empty())
 assert(crowns.all(func(crown):return (crown.material_override.get_shader_parameter("snow_crown")==true)==snow))

func verify_snow_scouting(content: Dictionary):
 var game=Rules.new(content)
 assert(Drills.start(game,"windscar_snow",67) and game.turn==3)
 game.trials.flags.fog=true
 game.trials.flags.enemy_scouting=true
 var storm_sight=game.Fog.sight(game)
 var storm_enemy_sight=game.Fog.enemy_sight(game)
 assert(game.Snow.shrouds_sight(game) and game.Snow.headline(game).contains("Shorter sight"))
 assert(game.Snow.briefing(game).contains("Signal lamps keep their full range"))
 var radius=game.Fog.standing_sight(game,bram(game))
 game.rewind.begin_phase(game)
 var saved=game.export_code("battle")
 var restored=Rules.new(content)
 assert(restored.import_code(saved)=="battle" and restored.Fog.sight(restored)==storm_sight)
 assert(restored.Fog.enemy_sight(restored)==storm_enemy_sight)
 game.turn=2
 var clear=game.Fog.sight(game)
 var enemy_clear=game.Fog.enemy_sight(game)
 assert(clear.size()>storm_sight.size() and enemy_clear.size()>storm_enemy_sight.size())
 assert(storm_sight.keys().all(func(tile):return clear.has(tile)))
 assert(storm_enemy_sight.keys().all(func(tile):return enemy_clear.has(tile)))
 assert(game.Fog.standing_sight(game,bram(game))==radius+1)
 game.turn=6
 assert(game.Fog.sight(game)==clear and game.Fog.enemy_sight(game)==enemy_clear)
 game.turn=3;game.trials.flags.forecast_snow=false
 assert(game.Fog.sight(game)==clear and game.Fog.enemy_sight(game)==enemy_clear)
 print("PASS: authored snow shortens both armies’ sight during its schedule, transfers through draft and battle saves, and clears afterward")

func verify_weather_dialogue(canon: Dictionary):
 var game=Rules.new(canon.content)
 assert(Drills.start(game,"windscar_snow",67))
 assert(game.pending_phase_scenes().is_empty())
 var earlier=game.save_data("battle").duplicate(true)
 earlier.campaign_id="ce14d57d274f393fb971a37367cf45759937c5f1a7c6f4ee4ec26fbd0c5e9afc"
 earlier.rewind.opening.campaign_id=earlier.campaign_id
 var restored=Rules.new(canon.content)
 assert(restored.restore_save(earlier)=="battle" and restored.Snow.active(restored))
 assert(restored.pending_phase_scenes().is_empty())
 game.turn=3
 var scenes=game.pending_phase_scenes()
 assert(scenes.size()==1 and scenes[0].id=="low_lantern")
 assert(scenes[0].lines.all(func(line):return line.painting=="windscar_storm" and line.when_absent[0].painting=="windscar_storm"))
 game.trials.flags.forecast_snow=false
 assert(game.pending_phase_scenes().is_empty())
 game.trials.flags.forecast_snow=true
 game.phase="enemy"
 assert(game.pending_phase_scenes().is_empty())
 game.phase="player"
 game.rewind.begin_phase(game)
 game.story_seen.append(game.phase_scene_token(scenes[0]))
 assert(game.pending_phase_scenes().is_empty())
 assert(game.move_unit(bram(game),Vector2i(6,4)))
 assert(restored.import_code(game.export_code("battle"))=="battle" and restored.pending_phase_scenes().is_empty())
 assert(restored.rewind.use(restored) and restored.pending_phase_scenes().size()==1)

 var draft=Draft.new();draft.load_roads_between_template()
 var index=draft.index_for("chapter_07")
 var record=draft.data.chapters[index]
 var editor=load("res://scripts/campaign_editor.gd").new()
 var host=VBoxContainer.new();root.add_child(host)
 editor.draft=draft;editor.build_phase_scenes(host,record)
 var weather=host.find_child("EditorPhaseSceneWeather",true,false)
 assert(weather.get_item_metadata(weather.selected)=="snow" and weather.text=="Scheduled snow")
 weather.select(1);weather.item_selected.emit(1)
 assert(record.phase_scenes[0].weather=="rain")
 assert(host.find_child("EditorPhaseScene",true,false).text.ends_with("· Rain"))
 record.level.erase("snow")
 record.level.rain={"first":2,"length":3}
 draft.data.settings.forecast_rain=true
 var reopened=Draft.new();assert(reopened.decode(draft.encode()).is_empty())
 var wet=Rules.new(reopened.compile().content)
 wet.chapter=index;wet.turn=3
 wet.trials.flags.forecast_rain=true
 assert(wet.pending_phase_scenes().size()==1)
 wet.turn=5
 assert(wet.pending_phase_scenes().is_empty())
 record.phase_scenes[0].weather="fog"
 assert(reopened.decode(draft.encode()).contains("invalid phase scene"))
 weather.select(0);weather.item_selected.emit(0)
 assert(not record.phase_scenes[0].has("weather") and reopened.decode(draft.encode()).is_empty())
 host.free();editor.free()
 print("PASS: weather dialogue, legacy saves, Phase Recall, any weather, and edited rain schedules")

func windscar_panorama(stage: Node3D) -> Texture2D:
 for node in stage.find_children("*","MeshInstance3D",true,false):
  var paint=node.material_override
  if paint is ShaderMaterial and paint.shader.resource_path=="res://assets/shaders/arena-panorama.gdshader":
   return paint.get_shader_parameter("skyline")
 return null

func verify_editor():
 var draft=Draft.new();draft.load_roads_between_template()
 var chapter=draft.index_for("bent_mile")
 var level=draft.data.chapters[chapter].level
 assert(draft.playtest_problem(chapter).is_empty())
 level.rain.length=7
 assert(draft.playtest_problem(chapter).contains("duration"))
 level.rain.length=2
 var editor=load("res://scripts/campaign_editor.gd").new()
 var host=VBoxContainer.new();root.add_child(host)
 editor.draft=draft;editor.build_rain_controls(host,level)
 var turn=host.find_child("EditorFirstRain",true,false)
 var length=host.find_child("EditorRainLength",true,false)
 var shroud=host.find_child("EditorStormSight",true,false)
 assert(turn.value==2 and length.value==2)
 assert(not shroud.button_pressed)
 turn.value=4;length.value=3;shroud.button_pressed=true
 var restored=Draft.new();assert(restored.decode(draft.encode()).is_empty())
 var compiled=restored.compile().content.chapters[chapter].rain
 assert(compiled.first==4 and compiled.length==3 and compiled.shrouds_sight)
 host.free();editor.free()

func verify_greywood(app,canon: Dictionary):
 var game=Rules.new(canon.content)
 assert(Drills.choices(game).has(Drills.GREYWOOD_RAIN))
 assert(Drills.start(game,Drills.GREYWOOD_RAIN.id,91377))
 var landing=Vector2i(27,8)
 var watch=game.at(landing)
 var ranger=game.at(Vector2i(22,8))
 var lamp=game.info().site_scenes[0]
 assert(watch.name=="Creek watch" and ranger.id=="sera")
 assert(game.Fog.known(game,landing) and game.Fog.standing_sight(game,ranger)==5)
 assert(game.Rain.briefing(game).contains("Signal lamps keep their full range"))
 assert(game.scouting_reports[watch.id][2]==1)
 app.game=game;app.make_map();app.show_battle()
 var light_rain=app.world.get_node("AmbientDrift")
 assert(light_rain.states.size()==36)
 light_rain.seek_elapsed(2.4)

 game.begin_enemy_phase();game.next_player_turn()
 app.sync_field_weather();app.show_battle()
 var downpour=app.world.get_node("AmbientDrift")
 assert(downpour.states.size()==72 and is_equal_approx(downpour.elapsed,2.4))
 assert(game.Rain.headline(game)=="Rain through turn 4 · Shorter sight")
 assert(game.Fog.standing_sight(game,ranger)==4 and not game.Fog.known(game,landing))
 assert(app.battle_header.status.text.contains("SHORTER SIGHT"))
 var original_path: String=app.save_path
 app.save_path="/private/tmp/poem-greywood-autosave-%d.json"%OS.get_process_id()
 assert(app.persist_campaign("battle"))
 assert(app.battle_header.status.text.contains("SHORTER SIGHT"))
 DirAccess.remove_absolute(app.save_path)
 app.save_path=original_path
 assert(not app.unit_nodes.has(watch.id) or not app.unit_nodes[watch.id].visible)
 assert(game.Fog.unconfirmed_reports(game,game.Fog.sight(game))[landing][2]==1)
 assert(landing in game.Fog.hand_lantern_preview(game,ranger))
 var wet=game.export_code("battle")
 var resumed=Rules.new(canon.content)
 assert(resumed.import_code(wet)=="battle" and not resumed.Fog.known(resumed,landing))
 assert(resumed.scouting_reports.has(watch.id))
 resumed.trials.flags.forecast_rain=false
 assert(resumed.Fog.known(resumed,landing))
 assert(resumed.import_code(wet)=="battle")
 assert(resumed.Fog.raise_lantern(resumed,resumed.at(Vector2i(22,8))) and resumed.Fog.known(resumed,landing))

 assert(game.move_unit(ranger,Vector2i(24,8)) and game.Fog.known(game,landing))
 var context=app.scenery.combat_context(game,ranger,watch)
 var arena=Node3D.new();root.add_child(arena)
 app.scenery.battle_landscape(arena,Vector3.ZERO,context)
 assert(arena.get_node("AmbientDrift").states.size()==132)
 arena.free()
 var warden=game.at(Vector2i(21,8))
 assert(game.move_unit(warden,Vector2i(22,8)) and game.wait_unit(warden))
 assert(game.complete_site_scene(lamp).lit)
 ranger.x=19;ranger.y=8
 assert(game.Fog.known(game,landing),"The lamp still reaches five tiles in rain")
 assert(game.rewind.use(game) and not game.Fog.known(game,landing))
 while game.turn<5:
  game.begin_enemy_phase();game.next_player_turn()
 assert(game.Fog.known(game,landing) and not game.Rain.active(game))
 app.sync_field_weather()
 assert(app.world.get_node("AmbientDrift").states.size()==36)

 for with_rain in [true,false]:
  var previous=canon.content.duplicate(true)
  previous.authoring_signature="0109722e507cad9cd5e39e43a9e5ed893e6bb82cabd5761f0a44144b3a923b76" if with_rain else "51ef2d11961545a57bbabed4bd67088ffc13980708d1c9385095ea71d50fb82c"
  previous.chapters[2].merge(Rules.greywood_before_plank_lamp(previous.chapters[2]),true)
  if not with_rain:previous.chapters[2].erase("rain")
  var older=Rules.new(previous);older.chapter=2
  older.trials.flags.forecast_rain=true;older.trials.flags.fog=true
  older.story_seen.append(Rules.Outcomes.token(0,"orchard_baskets"))
  older.start_battle();older.begin_enemy_phase();older.next_player_turn()
  assert(resumed.import_code(older.export_code("battle"))=="battle")
  assert(resumed.Rain.active(resumed)==with_rain and resumed.layout_signature()==older.layout_signature())
  assert(resumed.terrain(Vector2i(25,12))=="~" and not resumed.Fog.known(resumed,Vector2i(27,8)))
 print("PASS: Greywood’s rain hides the far watch, lanterns and the paved bridge restore sight, the lamp holds the landing, the rain clears, and active older battles preserve terrain and weather")
