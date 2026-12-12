extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Scenery=preload("res://scripts/scenery.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
const Tactics=preload("res://scripts/tactics.gd")

func _initialize():call_deferred("run")

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty(),draft.playtest_problem())
 var edition=draft.compile()
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"beacon_charcoal_road",Rules.DEFAULT_COMBAT_SEED))
 assert(game.board_size()==Vector2i(37,25) and game.info().turn_limit==7 and game.info().objective=="survive")
 var tile=Vector2i(16,14)
 var site=game.site_events_at(tile)[0]
 assert(site.id=="charcoal_lamp")
 for entrance in [6,15,-1]:
  var level=game.info().duplicate(true)
  var width=game.board_size().x
  level.map[11]="#".repeat(width)
  if entrance>=0:level.map[11]="#".repeat(entrance)+"p"+"#".repeat(width-1-entrance)
  assert(draft.route_from_deployment(level,tile)==(entrance>=0))
 assert(game.pending_site_scenes().is_empty() and game.enemy_waves.any(func(wave):return wave.unit.name=="Granite signal corps" and wave.turn==6))
 var ivo=game.living("player").filter(func(unit):return unit.id=="ivo")[0]
 var watcher=game.living("enemy").filter(func(unit):return unit.name=="Charcoal path watcher")[0]
 var road_end=game.pos(watcher)
 assert(not game.Fog.known(game,road_end) and watcher not in game.Fog.enemies(game))
 assert(game.wait_unit(ivo) and site in game.pending_site_scenes())
 assert(game.complete_site_scene(site).lit and watcher in game.Fog.enemies(game))
 assert(game.Fog.known(game,Vector2i(21,14)) and not game.Fog.known(game,Vector2i(22,14)))
 var resumed=Rules.new(edition.content)
 assert(resumed.import_code(game.export_code("battle"))=="battle" and resumed.Fog.known(resumed,road_end))
 assert(Draft.Outcomes.lines(edition.story,draft.index_for("witness"),"opening",resumed.story_seen).any(func(line):return "pale stones" in line.text))

 var tem=game.living("player").filter(func(unit):return unit.id=="recruit_tem")[0]
 assert(game.move_unit(tem,Vector2i(17,14)) and game.distance(tem,watcher)==3 and game.can_attack(tem,watcher))
 var scenery=Scenery.new();scenery.batching_enabled=false
 var saved_battle=game.save_data("battle").duplicate(true)
 var field=Node3D.new();root.add_child(field);scenery.landscape(field,game)
 var ridge=field.get_node("PassEscarpment")
 var basalt=scenery.NightSignal.basalt_paint()
 assert(ridge.get_meta("basalt_shelves") and ridge.material_override==basalt)
 assert(field.get_node("PassTalus").material_override==basalt and game.save_data("battle")==saved_battle)
 var crags=field.find_children("BeaconCrag_*","MeshInstance3D",false,false)
 assert(crags.size()>2 and crags.all(func(crag):return crag.material_override==basalt and crag.position.z<-.5))
 for key in scenery.PASS_BEACON_SITES:
  var footing=field.get_node(NodePath(key)).position
  assert(absf(scenery.PassEscarpment.height_at(ridge,footing)-footing.y)<.001)
 var post=field.find_children("ShutterLamp*","Node3D",false,false).filter(func(lamp):return lamp.get_meta("signal_tile")==tile)[0]
 assert(post.get_node("SignalLantern").has_node("SignalGlow"))
 assert(post.get_node("SignalLantern/SignalGlow").omni_range<3.0)
 assert(field.has_node("FuelBaskets/Basket/CoalBed"))
 var context=scenery.combat_context(game,tem,watcher)
 assert(context.night_signal.lit and context.night_signal.get("charcoal",false))
 var arena=Node3D.new();root.add_child(arena);scenery.battle_landscape(arena,Vector3.ZERO,context)
 verify_close_up_terrain(scenery,game,arena,tem,watcher,context.beacon_neighborhood)
 var glow=arena.get_node("NightSignalShelter/SignalLantern/SignalGlow") as OmniLight3D
 assert(glow.omni_range>glow.global_position.length() and glow.light_color.r>glow.light_color.b)
 assert(arena.has_node("NightSignalShelter/FuelBaskets/Basket/CoalBed"))
 var skyline=arena.get_node("WestBeaconValley") as MeshInstance3D
 assert(skyline.material_override.get_shader_parameter("skyline")==load("res://assets/art/west-beacon-valley.webp"))
 assert(skyline.mesh.top_radius>=48.0 and skyline.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
 assert(not field.has_node("WestBeaconValley") and not arena.has_node("ArenaRidge0"))
 field.free();arena.free()
 print("PASS: West Beacon’s larger lower road, independent entrances, fog reveal and three-tile bow forecast, saved lamp and Scribe’s Close testimony")
 verify_ladder(draft,edition)
 await verify_relay(draft)
 quit()

func verify_close_up_terrain(scenery,game,arena: Node3D,tem: Dictionary,watcher: Dictionary,control: Image):
 var reverse: Image=scenery.combat_context(game,tem,watcher,-1.0).beacon_neighborhood
 var radius=Scenery.MapGround.NEIGHBORHOOD_RADIUS
 var size=control.get_size()
 var strips=[Vector2i(-4,0),Vector2i(4,0),Vector2i(-9,-3),Vector2i(5,5)]
 for offset in strips:
  assert(control.get_pixelv(radius+offset)==reverse.get_pixelv(radius-offset))
 var midpoint=(Vector2(game.pos(tem))+Vector2(game.pos(watcher)))*.5
 var axis=Vector2(game.pos(watcher)-game.pos(tem)).normalized()
 for unit in [tem,watcher]:
  var local=roundi((Vector2(game.pos(unit))-midpoint).dot(axis)*2.6)
  var symbol=game.terrain(game.pos(unit))
  var weight=Scenery.MapGround.WEIGHTS[Scenery.MapGround.surface_for(symbol,"mountain")]
  assert(control.get_pixelv(radius+Vector2i(local,0))==weight)
 assert(control.get_pixel(size.x-1,0)==Scenery.MapGround.WEIGHTS[0])
 var paint=arena.get_node("ArenaGround").material_override
 assert(paint.get_shader_parameter("control_size")==Vector2(size) and paint.get_shader_parameter("night_field"))
 var plants=arena.find_children("GroundCover*","MeshInstance3D",false,false)
 assert(not plants.is_empty())
 for plant in plants:
  assert(control.get_pixelv(Vector2i(roundi(plant.position.x),roundi(plant.position.z))+radius).g<=.55)
  assert(plant.material_override.get_shader_parameter("scene_tint").y<1.0)
 var ridge=arena.get_node("PassEscarpment")
 var basalt=Scenery.NightSignal.basalt_paint()
 assert(ridge.get_meta("basalt_shelves") and ridge.material_override==basalt and arena.get_node("PassTalus").material_override==basalt)
 var vertices=ridge.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
 assert(vertices.size()>Scenery.PassEscarpment.mesh().surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size()*4)
 for index in range(0,vertices.size(),23):
  var point=ridge.transform*vertices[index]
  assert(absf(Scenery.PassEscarpment.height_at(ridge,point)-point.y)<.001)
 for name_value in Scenery.PASS_BEACON_SITES:
  var footing=arena.get_node(NodePath(name_value)).position
  assert(absf(Scenery.PassEscarpment.height_at(ridge,footing)-footing.y)<.001)
 print("PASS: West Beacon projects local road and grass into both combat directions, and the layered basalt mesh and beacon footings share the same height")

func verify_ladder(draft,edition: Dictionary):
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"beacon_east_ladder",Rules.DEFAULT_COMBAT_SEED))
 var tile=Vector2i(29,13)
 var actor=game.at(tile)
 var lamp=game.site_events_at(tile)[0]
 var enemy=game.at(Vector2i(34,13))
 assert(lamp.id=="ladder_lamp" and not game.Fog.known(game,game.pos(enemy)))
 for entrance in [4,12,21,-1]:
  var level=game.info().duplicate(true)
  for y in level.map.size():
   if y!=entrance:level.map[y]=level.map[y].substr(0,23)+"#"+level.map[y].substr(24)
  assert(draft.route_from_deployment(level,tile)==(entrance>=0))
 assert(game.high_ground(Vector2i(29,4)) and game.high_ground(Vector2i(31,11)))
 var scenery=Scenery.new();scenery.batching_enabled=false
 var field=Node3D.new();root.add_child(field);scenery.landscape(field,game)
 var station=field.get_node("LadderSignalStation")
 assert(station.find_children("LadderRung*","MeshInstance3D",false,false).size()==6)
 assert(not station.get_node("SignalLantern").has_node("SignalGlow"))
 var arena=Node3D.new();root.add_child(arena)
 var dark_context=scenery.combat_context(game,actor,enemy)
 scenery.battle_landscape(arena,Vector3.ZERO,dark_context)
 assert(arena.has_node("LadderSignalStation/SignalLantern") and not arena.has_node("LadderSignalStation/SignalLantern/SignalGlow"))
 arena.free()
 assert(game.wait_unit(actor) and game.complete_site_scene(lamp).lit)
 assert(enemy in game.Fog.enemies(game))
 var tem=game.at(Vector2i(29,12))
 assert(game.move_unit(tem,Vector2i(31,13)) and game.distance(tem,enemy)==3 and game.can_attack(tem,enemy))
 var context=scenery.combat_context(game,tem,enemy)
 assert(context.night_signal.ladder and context.night_signal.lit)
 for facing in [-1.0,1.0]:
  arena=Node3D.new();root.add_child(arena)
  var facing_context=scenery.combat_context(game,tem,enemy,facing)
  scenery.battle_landscape(arena,Vector3.ZERO,facing_context)
  var glow=arena.get_node("LadderSignalStation/SignalLantern/SignalGlow") as OmniLight3D
  assert(glow.omni_range>glow.global_position.distance_to(Vector3(-facing*4.47,1.0,0)))
  assert(signf(glow.global_position.x)==facing_context.night_signal.side)
  arena.free()
 field.free()

 var saved=Rules.new(edition.content)
 assert(saved.import_code(game.export_code("battle"))=="battle" and saved.Fog.known(saved,Vector2i(34,13)))
 saved.begin_enemy_phase()
 assert(saved.at(Vector2i(33,20)).name=="Ladder levy" and saved.result().is_empty())
 var scene=game.Outcomes.lines(edition.story,draft.index_for("witness"),"opening",saved.story_seen)
 assert(scene.any(func(line):return line.text.contains("dented horn")))
 print("PASS: three independent eastern routes, the lookout hidden until the ladder lamp is lit, a three-tile exchange, the Hard levy, and the saved horn testimony")

func verify_relay(draft):
 var beacon=draft.index_for("beacon");var witness=draft.index_for("witness")
 var authored=draft.data.chapters[beacon].level
 var original=authored.duplicate(true)
 authored.site_scenes[0].position=authored.site_scenes[1].position.duplicate()
 assert("own reachable tile" in draft.playtest_problem(beacon))
 draft.data.chapters[beacon].level=original
 var reopened=Draft.new()
 assert(reopened.decode(draft.encode()).is_empty() and reopened.playtest_problem().is_empty())
 var app=load("res://main.tscn").instantiate();app.settings_path="";app.save_path="/private/tmp/poem-relay-%d.json"%Time.get_ticks_usec()
 root.size=Vector2i(1024,640);root.add_child(app);await process_frame
 var edition=app.roads_between_campaign()
 app.game=Rules.new(edition.content);app.story=edition.story
 var game=app.game
 assert(Debug.start(game,"beacon_signal_relay",Rules.DEFAULT_COMBAT_SEED))
 var marked=game.Fog.relay_points(game)
 assert(marked==[Vector2i(29,13),Vector2i(5,1),Vector2i(16,14)])
 assert(game.result().is_empty() and game.Fog.relay_progress(game,game.Fog.relay_sites(game.info()))==2)
 var bridge=Vector2i(17,9);var from=Vector2i(16,9);var to=Vector2i(19,9)
 assert(game.field_terrain(edition.content.chapters[witness],bridge,witness,game.story_seen)=="~")
 app.make_map();app.field_map_enabled=true;app.show_battle();await process_frame
 assert(app.battle_objective_text().contains("Relay 2/3 lit") and app.field_map.objectives==marked)
 var focus=app.ui.find_child("NextRelaySignal",true,false)
 assert(focus!=null and app.ui.get_global_rect().encloses(focus.get_global_rect()))
 app.focus_next_standard();assert(app.cursor_tile in marked)
 var current=app.cursor_tile
 var key=InputEventKey.new();key.pressed=true;key.keycode=KEY_G;app._input(key)
 assert(app.cursor_tile==marked[(marked.find(current)+1)%marked.size()])
 app.field_map.tile_pressed.emit(marked[0]);assert("Relay signal · Unlit" in app.terrain_card.detail.text)
 var camp=game.save_data("battle").duplicate(true)
 camp.campaign_id="ce17e060cd0c1db84714bd6cfed0518ccd8d2aad890ca7267be437b51e41be5a"
 assert(Rules.new(edition.content).restore_save(camp)=="battle")
 app.click_tile(marked[0]);assert(app.selected.id=="ivo");app.wait_action()
 var deadline=Time.get_ticks_msec()+8000
 while app.screen!="result" and Time.get_ticks_msec()<deadline:
  if app.screen=="dialogue":app.finish_dialogue()
  await process_frame
 assert(app.screen=="result" and game.result()=="victory" and game.turn==5 and not game.living("enemy").is_empty())
 assert(app.ui.find_child("SignalRelayComplete",true,false)!=null)
 assert(app.chapter_dialogue(beacon,"closing").any(func(line):return "A fourth appears" in line.text))
 var reloaded=Rules.new(edition.content)
 assert(reloaded.import_code(game.export_code("battle"))=="battle" and reloaded.result()=="victory")
 reloaded.trials.flags.fog=false
 assert(reloaded.result().is_empty() and reloaded.Fog.relay_points(reloaded).is_empty())
 reloaded.turn=8;assert(reloaded.result()=="victory")
 var march=app.ui.find_children("*","Button",true,false).filter(func(button):return button.text=="Continue the chronicle")[0]
 march.pressed.emit();assert(app.screen=="dialogue");app.finish_dialogue()
 assert(game.chapter==witness and game.Fog.relay_token(beacon) in game.story_seen)
 assert(app.chapter_dialogue(witness,"opening").any(func(line):return "A single plank" in line.text))
 var keeper=Rules.new(edition.content)
 assert(keeper.restore_save(game.save_data("camp"))=="camp" and keeper.terrain(bridge)=="=")
 var walker={"team":"player","job":"Civilian"};var planner=Tactics.new()
 var shortcut=planner.distance_field(keeper,walker,[to]).get(from,INF)
 keeper.story_seen.erase(game.Fog.relay_token(beacon))
 assert(keeper.terrain(bridge)=="~" and shortcut==3 and planner.distance_field(keeper,walker,[to]).get(from,INF)==7)
 app.campaign_draft=reopened;app.show_campaign_editor("title")
 await process_frame
 var editor=app.campaign_editor
 editor.select_chapter(beacon)
 var tabs=editor.find_child("CampaignEditorTabs",true,false)
 tabs.current_tab=tabs.get_tab_idx_from_control(editor.find_child("Story",true,false))
 await process_frame
 var control=editor.find_child("EditorSignalRelay",true,false)
 var picker=editor.find_child("EditorTileScene",true,false)
 assert(control!=null and control.button_pressed and picker.get_item_text(0)=="Relay signal 29, 13")
 control.button_pressed=false
 assert(picker.get_item_text(0)=="Signal lamp 29, 13" and not editor.level().site_scenes[0].has("signal_relay"))
 var contest=editor.find_child("EditorSignalContestable",true,false)
 assert(contest.is_visible_in_tree() and not contest.button_pressed)
 contest.button_pressed=true
 assert(picker.get_item_text(0)=="Contestable lamp 29, 13")
 var transfer=Draft.new()
 assert(transfer.decode(reopened.encode()).is_empty())
 assert(Rules.Fog.contestable_sites(transfer.compile().content.chapters[beacon]).any(func(site):return site.id=="ladder_lamp" and not site.get("signal_relay",false)))
 contest.button_pressed=false
 control.button_pressed=true
 assert(picker.get_item_text(0)=="Relay signal 29, 13" and reopened.playtest_problem().is_empty())
 await verify_contested_signal(app,edition)
 await verify_wickkeeper(app,edition,beacon,witness)
 await Shutdown.dispose(app)
 print("PASS: the campaign editor keeps three reachable relay signals, West Beacon wins through the real third signal, and the saved abbey reply opens the shorter footbridge")

func verify_wickkeeper(app,edition: Dictionary,beacon: int,witness: int):
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"beacon_runa",Rules.DEFAULT_COMBAT_SEED))
 var start=game.export_code("battle")
 var site=game.Civilians.active(game)[0]
 var byre=Vector2i(11,15);var kiln=Vector2i(16,13)
 var crossing=[Vector2i(17,13),Vector2i(18,13)]
 assert(site.id=="runa_wickkeeper" and game.Civilians.destination(game,site)==kiln)
 app.game=game;app.story=edition.story;app.make_map();app.show_battle()
 for landmark in ["CharcoalKiln","StoneByre"]:assert(app.world.has_node(landmark))
 var combat=app.scenery.combat_context(game,{"x":15,"y":13},{"x":16,"y":14})
 assert(combat.wickkeeper_shelter.kind=="kiln")
 var arena=Node3D.new();root.add_child(arena);app.scenery.battle_landscape(arena,Vector3.ZERO,combat)
 assert(arena.has_node("CharcoalKiln"));arena.free()
 var tem_tile=Vector2i(11,14)
 app.click_tile(tem_tile)
 var guide=app.ui.find_child("GuideCivilian_runa_wickkeeper",true,false)
 assert(guide!=null and guide.text=="Guide to the stone byre" and "Guide Runa" in guide.tooltip_text)
 guide.pressed.emit()
 await process_frame
 assert(game.Civilians.destination(game,site)==byre and game.at(tem_tile).acted)
 assert(game.import_code(game.export_code("battle"))=="battle")
 assert(game.rewind.use(game) and game.Civilians.destination(game,site)==kiln and not game.at(tem_tile).acted)
 for refuge in [false,true]:
  assert(game.import_code(start)=="battle")
  if refuge:assert(game.Civilians.guide(game,game.at(tem_tile),site))
  var traveled=0
  while not game.Civilians.active(game).is_empty() and traveled<7:
   assert(game.result().is_empty())
   game.begin_enemy_phase()
   var update=game.next_player_turn()[0]
   assert(update.status in ["moving","safe"])
   traveled+=1
  assert(traveled==(2 if refuge else 5) and game.Civilians.active(game).is_empty())
  var chosen=game.Civilians.REFUGE_EVENT+site.id if refuge else site.id
  var other=site.id if refuge else game.Civilians.REFUGE_EVENT+site.id
  assert(game.Outcomes.token(beacon,chosen) in game.story_seen and game.Outcomes.token(beacon,other) not in game.story_seen)
  assert(game.import_code(game.export_code("battle"))=="battle")
  game.turn=game.info().turn_limit+1
  assert(game.result()=="victory" and game.finish_chapter() and game.chapter==witness)
  var opening=Draft.Outcomes.lines(edition.story,witness,"opening",game.story_seen)
  assert(opening.any(func(line):return ("old ferryman" if refuge else "iron spindle") in line.text))
  game.start_battle()
  for deck in crossing:assert(game.terrain(deck)==("~" if refuge else "="))
  var walker={"team":"player","job":"Civilian"}
  var length=Tactics.new().distance_field(game,walker,[Vector2i(19,13)]).get(Vector2i(16,14),INF)
  assert(length==(6 if refuge else 4),str(length))
  var runner=game.enemy_waves.filter(func(wave):return wave.unit.name=="Ferry warrant runner")[0]
  assert(runner.turn==(5 if refuge else 3))
  assert(game.import_code(game.export_code("battle"))=="battle" and game.terrain(crossing[0])==("~" if refuge else "="))
 assert(game.import_code(start)=="battle")
 game.trials.flags.civilians=false
 assert(game.Civilians.active(game).is_empty())
 for lamp in game.Fog.relay_sites(game.info()):game.story_seen.append(game.site_scene_token(lamp))
 game.begin_enemy_phase();game.next_player_turn()
 assert(game.result()=="victory" and game.finish_chapter())
 game.start_battle()
 assert(game.terrain(crossing[0])=="~" and game.terrain(Vector2i(17,9))=="=")
 var bridge=game.info().promised_bridges
 assert(bridge.any(func(entry):return entry.token==game.Outcomes.token(beacon,site.id)))
 print("PASS: Runa’s two visible shelters, five-turn and two-turn routes, saved guide order, recall, two bridge tiles, the delayed runner, and an independent relay")

func verify_contested_signal(app,edition: Dictionary):
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"beacon_contested_signal",Rules.DEFAULT_COMBAT_SEED))
 var lamp=Vector2i(16,14)
 var site=game.Fog.relay_sites(game.info()).filter(func(entry):return entry.id=="charcoal_lamp")[0]
 var token=game.Fog.snuff_token(game.chapter,site)
 var watcher=Vector2i(20,14)
 var planner=Tactics.new()
 var beginning=game.export_code("battle")
 var alternate=Rules.new(edition.content)
 for guard in [false,true]:
  assert(alternate.import_code(beginning)=="battle")
  if guard:
   var sable=alternate.at(Vector2i(16,15))
   assert(alternate.move_unit(sable,lamp) and alternate.wait_unit(sable))
  else:alternate.trials.flags.contested_signals=false
  alternate.begin_enemy_phase()
  var foe=alternate.at(Vector2i(18,14))
  assert(planner.plan(alternate,foe).action!="snuff_signal" and alternate.Fog.signal_lit(alternate,site))
 assert(game.Fog.known(game,watcher))
 app.game=game;app.story=edition.story;app.make_map();app.show_battle();await process_frame
 assert(app.mission_brief(game.info()).begins_with("Lit at deployment · Charcoal Lamp"))
 assert(app.battle_objective_text().contains("Relay 1/3 lit"))
 await app.end_turn()
 assert(game.turn==2 and game.at(lamp).name=="Torchrush crew" and token in game.story_seen)
 assert(app.battle_objective_text().contains("Relay 0/3 lit") and not game.Fog.known(game,watcher))
 var post=app.world.find_children("ShutterLamp*","Node3D",false,false).filter(func(node):return node.get_meta("signal_tile")==lamp)[0]
 assert(not post.get_node("SignalLantern").has_node("SignalGlow"))
 var loaded=Rules.new(edition.content)
 assert(loaded.import_code(game.export_code("battle"))=="battle" and not loaded.Fog.known(loaded,watcher))
 var bad=loaded.save_data("battle")
 bad.story_seen.erase(loaded.site_scene_token(site))
 assert(not Rules.new(edition.content).valid_save(bad))
 var raider=game.at(lamp)
 var sable=game.at(Vector2i(16,15))
 for attempt in 12:
  if raider.hp<=0:break
  sable.acted=false;game.combat(sable,raider)
 assert(raider.hp<=0)
 sable.acted=false
 assert(game.move_unit(sable,lamp) and game.wait_unit(sable))
 assert(await app.present_site_scenes())
 assert(app.screen=="battle" and game.Fog.known(game,watcher) and token not in game.story_seen)
 assert(game.story_seen.count(game.site_scene_token(site))==1)
 print("PASS: West Beacon’s raider spends an action snuffing a relay lamp, fog returns after the save, a guard keeps the lamp lit, and an ally can restore the signal without replaying the story")
