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
 app.make_map()
 var signal_tower=app.world.get_node("HarborSignal")
 var flame=signal_tower.get_node("QuayBeaconFlame")
 var light=signal_tower.get_node("BeaconLight")
 assert(light.visible and light.light_color==Color("ffa45d") and light.position.y>2.0)
 assert(signal_tower.position.is_equal_approx(Vector3(6.32,0,4.19)))
 assert(app.lighting_state().sky_cover==CloudSky.texture(true) and app.lighting_state().top==Color("233654"))
 var scenery=Scenery.new()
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
 arena.queue_free()

 app.show_dialogue(content.story.chapters[17].opening,func():pass)
 await process_frame
 assert(app.ui.find_child("DialogueBackdrop",true,false).artwork==painting)
 await Shutdown.dispose(app)
 print("PASS: Lantern Quay uses the authored dusk painting and lighting, the marked defense beacon carries its flame phase into the arena, and older battle saves reopen")
 quit()
