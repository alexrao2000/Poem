extends SceneTree

const Debug=preload("res://scripts/debug_experiments.gd")
const Rules=preload("res://scripts/rules.gd")
const Shutdown=preload("helpers/game_shutdown.gd")

func _initialize():call_deferred("run")

func named_unit(game,id: String) -> Dictionary:
 return game.units.filter(func(unit):return unit.id==id or unit.name==id)[0]

func visit(game,member: Dictionary,id: String) -> Dictionary:
 var site=game.available_site_scenes().filter(func(scene):return scene.id==id)[0]
 var tile=Vector2i(site.position[0],site.position[1])
 assert(game.move_unit(member,tile))
 member.acted=true
 game.complete_site_scene(site)
 assert(game.site_scene_token(site) in game.story_seen)
 return site

func run():
 var app=load("res://main.tscn").instantiate();app.save_path="";app.settings_path=""
 root.add_child(app);await process_frame
 var edition=app.roads_between_campaign()
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"valley_abbey_horn",64037))
 assert(game.board_size()==Vector2i(34,23) and game.objective_position()==Vector2i(30,3))
 assert(game.terrain(Vector2i(17,12))=="=" and game.terrain(Vector2i(13,7))=="+")
 var sera=named_unit(game,"sera")
 var bow=named_unit(game,"Causeway bow")
 assert(game.distance(sera,bow)==3 and game.can_attack(sera,bow) and game.can_attack(bow,sera))

 var missed=Rules.new(edition.content)
 assert(missed.restore_save(JSON.parse_string(JSON.stringify(game.save_data("battle"))))=="battle")
 missed.begin_enemy_phase()
 assert(missed.living("enemy").any(func(unit):return unit.name=="Northern road lancers"))

 app.game=game;app.make_map(false);await process_frame
 var signal_post=app.world.get_node("ValleyLandmarks/AbbeySignal")
 assert(signal_post.get_node("WardSignal").visible and not signal_post.get_node("OpenSignal").visible)
 var horn=visit(game,named_unit(game,"bram"),"abbey_horn")
 app.ValleyBattle.refresh_chapter_signals(app.world,game)
 assert(not signal_post.get_node("WardSignal").visible and signal_post.get_node("OpenSignal").visible)
 assert(not game.enemy_waves.any(func(wave):return wave.unit.name==horn.stop_reserve))
 var harbor=visit(game,named_unit(game,"oren"),"harbor_pilots")
 var reprise=Rules.new(edition.content)
 assert(reprise.restore_save(JSON.parse_string(JSON.stringify(game.save_data("battle"))))=="battle")
 assert(reprise.site_scene_token(horn) in reprise.story_seen and reprise.site_scene_token(harbor) in reprise.story_seen)
 reprise.begin_enemy_phase()
 assert(not reprise.living("enemy").any(func(unit):return unit.name==horn.stop_reserve))
 assert(reprise.enemy_waves.any(func(wave):return wave.unit.name=="Harbor relief"))
 game.advance_chapter();missed.advance_chapter()
 var bridge=Vector2i(25,15)
 assert(game.terrain(bridge)=="=" and missed.terrain(bridge)=="~")
 print("PASS: two approaches to the Valley capital, the three-tile causeway exchange, horn deadline, saved signal and the pilots’ bridge into the Sun Engine")
 await Shutdown.dispose(app)
 quit()
