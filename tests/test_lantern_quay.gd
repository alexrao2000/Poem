extends SceneTree

const Draft=preload("res://scripts/campaign_draft.gd")
const Rules=preload("res://scripts/rules.gd")
const Scenery=preload("res://scripts/scenery.gd")
const Backdrop=preload("res://scripts/dialogue_backdrop.gd")
const CloudSky=preload("res://scripts/cloud_sky.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Shutdown=preload("helpers/game_shutdown.gd")

func _initialize():
 call_deferred("run")

func run():
 var draft=Draft.new()
 draft.load_roads_between_template()
 assert(draft.playtest_problem(17).is_empty())
 var portable=Draft.new()
 assert(portable.decode(draft.encode()).is_empty())
 var content=portable.compile()
 check_ferry(content)
 var game=Rules.new(content.content)
 game.chapter=17;game.start_battle()
 var painting=Backdrop.location_texture(game.info(),game.chapter,"closing")
 assert(game.info().field_setting=="lantern_quay" and painting.resource_path.ends_with("lantern-quay-dusk.webp"))
 assert(painting.get_size()==Vector2(1672,941))
 var app=load("res://main.tscn").instantiate()
 app.settings_path="";app.save_path="/private/tmp/poem-lantern-quay-%d.json"%Time.get_ticks_usec()
 root.add_child(app);await process_frame
 var canon=app.roads_between_campaign()
 check_previous_quay(canon)
 var old=Rules.new(canon.content);old.chapter=17;old.start_battle()
 var earlier=old.save_data("battle").duplicate(true)
 earlier.campaign_id="c997835906065125298de246fc1c75dfffd3935b3d68c7a1df7d26855c469f48"
 assert(old.restore_save(earlier)=="battle")
 app.game=game;app.story=content.story
 app.scenery.batching_enabled=false
 app.make_map()
 for position in ["19_3","16_10","18_15"]:assert(app.world.has_node("BerthStore_"+position))
 for position in ["19_7","12_8","12_14"]:assert(app.world.has_node("HarborPier_"+position))
 for position in ["13_1","13_11","29_11"]:assert(app.world.has_node("MooredBoat_"+position+"/HarborHull"))
 var signal_tower=app.world.get_node("HarborSignal")
 var flame=signal_tower.get_node("QuayBeaconFlame")
 var light=signal_tower.get_node("BeaconLight")
 assert(light.visible and light.light_color==Color("ffa45d") and light.position.y>2.0)
 assert(signal_tower.position.is_equal_approx(Vector3(6.32,0,4.19)))
 assert(app.lighting_state().sky_cover==CloudSky.texture(true) and app.lighting_state().top==Color("233654"))
 var water_cells=app.world.get_children().filter(func(cell):
  return cell is MeshInstance3D and cell.mesh is PlaneMesh and is_equal_approx(cell.position.y,Scenery.MAP_WATER_LEVEL))
 assert(water_cells.size()>1)
 var map_water=water_cells[0].material_override
 assert(map_water.shader.resource_path.ends_with("quay-water.gdshader"))
 assert(map_water.get_shader_parameter("beacon_position").is_equal_approx(light.global_position))
 for cell in water_cells:assert(cell.material_override==map_water)
 var east_sea=app.world.get_node("OpenHarborEast")
 var south_sea=app.world.get_node("OpenHarborSouth")
 assert(east_sea.material_override==map_water and south_sea.material_override==map_water)
 assert(east_sea.position.x-east_sea.mesh.size.x*.5==game.board_size().x-.5)
 assert(east_sea.position.z+east_sea.mesh.size.y*.5==south_sea.position.z-south_sea.mesh.size.y*.5)
 var scenery=Scenery.new()
 scenery.batching_enabled=false
 var near=scenery.combat_context(game,{"x":6,"y":4},{"x":7,"y":4})
 assert(near.near_quay_beacon and not near.harbor_quay)
 var shore=scenery.combat_context(game,{"x":6,"y":7},{"x":7,"y":7})
 assert(shore.field_setting=="lantern_quay")
 var berth=scenery.combat_context(game,{"x":7,"y":8},{"x":8,"y":8})
 assert(berth.harbor_quay and not berth.near_quay_beacon)
 var arena=Node3D.new();root.add_child(arena)
 scenery.battle_landscape(arena,Vector3(35,0,0),near)
 var distant_flame=arena.get_node("HarborSignal/QuayBeaconFlame")
 flame.seek_phase(.93);scenery.transfer_environment_motion(app.world,arena,"harbor")
 assert(is_equal_approx(distant_flame.phase,.93))
 assert(arena.get_node("HarborSignal/BeaconLight").omni_range>light.omni_range)
 arena.free()
 var quay_arena=Node3D.new();root.add_child(quay_arena)
 var quayside=scenery.combat_context(game,{"x":3,"y":7},{"x":3,"y":6})
 assert(quayside.harbor_quay)
 scenery.battle_landscape(quay_arena,Vector3(35,0,0),quayside)
 var arena_water=quay_arena.get_node("ArenaWater").material_override
 assert(arena_water!=map_water and arena_water.shader==map_water.shader)
 assert(arena_water.get_shader_parameter("beacon_position").is_equal_approx(quay_arena.get_node("HarborSignal/BeaconLight").global_position))
 assert(map_water.get_shader_parameter("beacon_position").is_equal_approx(light.global_position))
 quay_arena.free()

 app.show_dialogue(content.story.chapters[17].opening,func():pass)
 await process_frame
 assert(app.ui.find_child("DialogueBackdrop",true,false).artwork==painting)
 app.finish_dialogue()
 await check_hooded_lamp(app,canon)
 await Shutdown.dispose(app)
 print("PASS: Lantern Quay uses the dusk painting and lighting, the flame phase and aligned water reflections carry into the arena, and older battles reopen")
 quit()

func check_ferry(content: Dictionary):
 var game=Rules.new(content.content)
 assert(Debug.start(game,"quay_ferry",4953))
 var site=game.Ferries.sites(game.info())[0]
 var near=Vector2i(19,8);var far=Vector2i(27,8)
 var jory=game.living("player").filter(func(unit):return unit.id=="recruit_jory")[0]
 var oren=game.living("player").filter(func(unit):return unit.id=="oren")[0]
 var sable=game.living("player").filter(func(unit):return unit.id=="recruit_sable")[0]
 assert(game.Ferries.dock(game,site)==near and game.Ferries.marks(game).size()==2)
 assert(not game.reachable(jory).has(far))
 sable.y=8
 assert(game.Ferries.order(game,jory).reason=="The far berth is blocked.")
 assert(game.Ferries.travel(game,jory).is_empty() and not jory.acted)
 sable.y=10
 game.rewind.begin_phase(game)
 var crossed=game.Ferries.travel(game,jory)
 assert(crossed.crossing and crossed.first and game.pos(jory)==far and jory.acted)
 assert(game.Ferries.dock(game,site)==far and game.Ferries.travel(game,jory).is_empty())
 var copy=Rules.new(content.content)
 assert(copy.import_code(game.export_code("battle"))=="battle" and copy.Ferries.dock(copy,site)==far)
 assert(game.move_unit(oren,near))
 var recalled=game.Ferries.travel(game,oren)
 assert(not recalled.crossing and not recalled.first and game.pos(oren)==near and oren.acted)
 assert(game.Ferries.dock(game,site)==near)
 assert(game.rewind.use(game) and game.Ferries.dock(game,site)==near and not game.site_scene_token(site) in game.story_seen)
 jory=game.at(near);oren=game.at(Vector2i(18,8))
 oren.hp=0;game.DeathDoor.fall(game,oren)
 assert(game.DeathDoor.rescue(game,jory,oren))
 game.begin_enemy_phase();game.next_player_turn()
 assert(game.Ferries.travel(game,jory).crossing and game.pos(oren)==far and game.DeathDoor.passenger(game,jory)==oren)
 assert(copy.import_code(game.export_code("battle"))=="battle" and copy.Ferries.dock(copy,site)==far)
 game.advance_chapter()
 var opening: Array=game.Outcomes.lines(content.story,game.chapter,"opening",game.story_seen)
 assert(opening.any(func(line):return line.text.contains("water between the knots")))
 copy.start_battle()
 assert(copy.Ferries.dock(copy,site)==near and not copy.site_scene_token(site) in copy.story_seen)
 print("PASS: a quay ferry respects blocked berths, saves docking, recalls empty, carries patients, rewinds and carries the crossing into the next chapter's story")

func check_previous_quay(canon: Dictionary):
 const PRIOR_LAYOUT="1bf9ec707bed4e8aa40042b2a0d576e3b43f239a9b44f1b2cf79c6034bd4c9e1"
 const PRIOR_CHRONICLE="1b856384b029a8d8b4cc8fa6d45e4506192e44b9d1706a2d6e6e3553fc2553d9"
 var content=canon.content.duplicate(true)
 var revision=content.battle_revisions[PRIOR_LAYOUT]
 content.chapters[17].merge(revision.fields,true)
 content.authoring_signature=PRIOR_CHRONICLE
 var old=Rules.new(content);old.chapter=17;old.trials.flags.fog=true;old.start_battle()
 assert(old.layout_signature()==PRIOR_LAYOUT and not old.Fog.active(old))
 var resumed=Rules.new(canon.content)
 assert(resumed.import_code(old.export_code("battle"))=="battle")
 assert(resumed.layout_signature()==PRIOR_LAYOUT and not resumed.Fog.active(resumed))
 assert(resumed.at(Vector2i(30,5)).name=="Upper slip bow" and resumed.at(Vector2i(25,5))==null)
 var fresh=Rules.new(canon.content);fresh.chapter=17;fresh.trials.flags.fog=true;fresh.start_battle()
 assert(fresh.Fog.active(fresh) and fresh.at(Vector2i(25,5)).name=="Upper slip bow")

func check_hooded_lamp(app,canon: Dictionary):
 const LAMP=Vector2i(18,8)
 const NEAR=Vector2i(19,8)
 const FAR=Vector2i(27,8)
 const BOW=Vector2i(25,5)
 var game=Rules.new(canon.content)
 assert(Debug.start(game,"quay_hooded_lamp",69517))
 var lamp=game.Fog.reflector_control(game,game.at(LAMP))
 var rider=game.at(NEAR)
 assert(game.Fog.signal_lit(game,lamp) and game.Fog.known(game,BOW) and not game.Fog.known(game,FAR))
 assert(game.Ferries.order(game,rider).reason=="Scout the far berth first.")
 assert(game.Ferries.travel(game,rider).is_empty() and not rider.acted)
 var before=game.save_data("battle").duplicate(true)
 var change=game.Fog.reflector_preview(game,lamp)
 assert(BOW in change.shadow and FAR in change.lit and game.save_data("battle")==before)
 app.game=game;app.story=canon.story
 app.make_map();app.show_battle()
 var fog=app.markers.get_node("UnscoutedGround")
 assert(fog.material_override.shader==game.Fog.QUAY_FOG)
 assert(fog.material_override.get_shader_parameter("board_size")==Vector2(game.board_size()))
 var fog_colors=Array(fog.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR])
 assert(fog_colors.any(func(color):return color.r>.99) and fog_colors.any(func(color):return color.r<.1))
 app.click_tile(NEAR)
 assert(app.side.get_node("FieldFerry").disabled)
 assert(app.side.get_node("FerryObstacle").text=="Scout the far berth first.")
 app.click_tile(LAMP)
 var control=app.side.get_node("TurnSignalReflector")
 assert(control.text=="Light the far ferry berth")
 control.mouse_entered.emit()
 assert(app.markers.has_node("ReflectorLightPreview") and app.markers.has_node("ReflectorFogPreview"))
 var head=app.world.get_meta("reflector_heads")[lamp.id]
 var initial_angle=head.rotation.y
 assert(game.save_data("battle")==before)
 control.pressed.emit()
 var checkpoint=Rules.new(canon.content)
 assert(checkpoint.load_game(app.campaign_save_path())=="battle")
 assert(checkpoint.Fog.turned(checkpoint,lamp) and checkpoint.at(LAMP).acted)
 var deadline=Time.get_ticks_msec()+6000
 while app.busy and Time.get_ticks_msec()<deadline:await process_frame
 assert(not app.busy and not is_equal_approx(head.rotation.y,initial_angle))
 assert(game.Fog.known(game,FAR) and not game.Fog.known(game,BOW))
 app.click_tile(NEAR)
 var crossing=app.side.get_node("FieldFerry")
 assert(not crossing.disabled and not app.side.has_node("FerryObstacle"))
 crossing.pressed.emit()
 deadline=Time.get_ticks_msec()+9000
 while (app.busy or app.screen=="dialogue") and Time.get_ticks_msec()<deadline:
  if app.screen=="dialogue":app.finish_dialogue()
  await process_frame
 assert(not app.busy and app.screen=="battle" and game.pos(rider)==FAR and game.Courier.carrying(game,rider))
 assert(checkpoint.import_code(game.export_code("battle"))=="battle" and checkpoint.Courier.carrying(checkpoint,checkpoint.at(FAR)))
 assert(checkpoint.rewind.use(checkpoint) and checkpoint.at(NEAR).id==rider.id)
 assert(checkpoint.Fog.known(checkpoint,BOW) and not checkpoint.Fog.turned(checkpoint,lamp))
 game.story_seen.erase(game.Outcomes.token(16,"kiln_deliveries"))
 game.start_battle()
 assert(not game.Fog.signal_lit(game,lamp))
 var keeper=game.living("player").filter(func(unit):return unit.id=="recruit_meret")[0]
 game.FieldAssists.place(game,keeper,LAMP)
 assert(game.wait_unit(keeper) and game.complete_site_scene(lamp).lit and game.Fog.known(game,BOW))
 game.FieldAssists.place(game,keeper,NEAR)
 var boarder=game.living("enemy").filter(func(unit):return unit.name=="Breakwater runner")[0]
 game.begin_enemy_phase()
 game.FieldAssists.place(game,boarder,LAMP)
 assert(game.Fog.snuff(game,boarder) and not game.Fog.signal_lit(game,lamp) and not game.Fog.known(game,BOW))
 print("PASS: the Quay lamp trades the visible north watch for a scouted ferry berth, carries the manifest across, and respects manual light, snuffing, save, recall and older transfers")
