extends SceneTree

const Draft=preload("res://scripts/campaign_draft.gd")
const Rules=preload("res://scripts/rules.gd")
const Scenery=preload("res://scripts/scenery.gd")
const Backdrop=preload("res://scripts/dialogue_backdrop.gd")
const CloudSky=preload("res://scripts/cloud_sky.gd")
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
 var game=Rules.new(content.content)
 game.chapter=17;game.start_battle()
 var painting=Backdrop.location_texture(game.info(),game.chapter,"closing")
 assert(game.info().field_setting=="lantern_quay" and painting.resource_path.ends_with("lantern-quay-dusk.webp"))
 assert(painting.get_size()==Vector2(1672,941))
 var app=load("res://main.tscn").instantiate()
 app.settings_path="";app.save_path="/private/tmp/poem-lantern-quay-%d.json"%Time.get_ticks_usec()
 root.add_child(app);await process_frame
 var canon=app.roads_between_campaign()
 var old=Rules.new(canon.content);old.chapter=17;old.start_battle()
 var earlier=old.save_data("battle").duplicate(true)
 earlier.campaign_id="c997835906065125298de246fc1c75dfffd3935b3d68c7a1df7d26855c469f48"
 assert(old.restore_save(earlier)=="battle")
 app.game=game;app.story=content.story
 app.scenery.batching_enabled=false
 app.make_map()
 for position in ["19_3","16_10","18_15"]:assert(app.world.has_node("BerthStore_"+position))
 for position in ["19_7","12_8","12_14"]:assert(app.world.has_node("HarborPier_"+position))
 for position in ["13_1","13_11"]:assert(app.world.has_node("MooredBoat_"+position+"/HarborHull"))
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
 var scenery=Scenery.new()
 scenery.batching_enabled=false
 var near=scenery.combat_context(game,{"x":6,"y":4},{"x":7,"y":4})
 assert(near.near_quay_beacon and not near.harbor_quay)
 var shore=scenery.combat_context(game,{"x":6,"y":7},{"x":7,"y":7})
 assert(shore.field_setting=="lantern_quay")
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
 await Shutdown.dispose(app)
 print("PASS: Lantern Quay uses the dusk painting and lighting, the flame phase and aligned water reflections carry into the arena, and older battles reopen")
 quit()
