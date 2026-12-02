extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Assists=preload("res://scripts/field_assists.gd")
const Scenery=preload("res://scripts/scenery.gd")

func _initialize():call_deferred("run")

func unit(game,id: String) -> Dictionary:
 return game.units.filter(func(member):return member.id==id)[0]

func check_road_camp(game,story: Dictionary,scenery):
 assert(Debug.start(game,"windscar_road_camp",Rules.DEFAULT_COMBAT_SEED))
 var lyra=unit(game,"lyra");var bram=unit(game,"bram");var sera=unit(game,"sera")
 var camp=game.available_site_scenes()[0]
 assert(game.turn==4 and camp.id=="embassy_road_camp" and lyra.potions==1)
 assert(game.Outcomes.lines(story,6,"opening",game.story_seen).any(func(line):return "harbor flour" in line.text))
 assert(game.living("enemy").any(func(enemy):return enemy.name=="West stair lancer"))
 var reserves=game.enemy_waves.map(func(wave):return wave.unit.name)
 assert(reserves==["Ravine patrol","Switchback outrider"])
 assert(Vector2i(21,14) in game.movement_path(bram,Vector2i(20,14)))
 var ridge=sera.duplicate(true);ridge.x=22;ridge.y=8
 assert(Vector2i(21,8) in game.movement_path(ridge,Vector2i(19,8)))
 var field=Node3D.new();root.add_child(field);scenery.landscape(field,game)
 var tent=field.get_node("GreywoodShelter")
 assert(tent.has_node("Canvas") and tent.position.distance_to(Vector3(11,0,17))<.75)
 assert(game.move_unit(lyra,Vector2i(11,17)) and game.wait_unit(lyra))
 assert(game.pending_site_scenes()==[camp] and game.complete_site_scene(camp).resupplied=="Lyra" and lyra.potions==2)
 assert(game.Outcomes.lines(story,7,"opening",game.story_seen).any(func(line):return "inside her boot" in line.text))
 var saved=Rules.new(game.content)
 assert(saved.import_code(game.export_code("battle"))=="battle")
 assert(unit(saved,"lyra").potions==2 and saved.site_scene_token(camp) in saved.story_seen)
 saved.begin_enemy_phase()
 var patrol=saved.living("enemy").filter(func(enemy):return enemy.name=="Ravine patrol")[0]
 assert(saved.pos(patrol)==Vector2i(15,17) and patrol.item=="casting_axe" and saved.can_attack(patrol,unit(saved,"sera")))
 assert(saved.living("enemy").any(func(enemy):return enemy.name=="Switchback outrider" and saved.pos(enemy)==Vector2i(27,12)))
 field.queue_free()

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty())
 var edition=draft.compile()
 var game=Rules.new(edition.content)
 game.chapter=6;game.start_battle()
 assert(game.board_size()==Vector2i(30,20) and game.objective_position()==Vector2i(1,5))
 assert(not game.Courier.active(game) and game.info().objective=="survive" and game.info().turn_limit==6)
 assert(game.enemy_waves.map(func(wave):return int(wave.turn))==[3,4])
 game.turn=7;assert(game.result()=="victory")
 assert(Debug.start(game,"windscar_packet",Rules.DEFAULT_COMBAT_SEED))
 assert(game.valid_save(game.save_data("battle")) and game.Courier.active(game))
 var silas=unit(game,"silas");var bram=unit(game,"bram");var watch=unit(game,"enemy_9")
 var destination=game.Courier.destination(game)
 assert(destination==Vector2i(20,14) and game.Courier.carrying(game,silas))
 assert(not game.reachable(silas).has(destination) and game.reachable(bram).has(destination))
 assert(game.distance(watch,bram)==3 and game.can_attack(watch,bram))
 assert(game.forecast(watch,bram).elevation==1)
 assert(unit(game,"enemy_8").name=="South road patrol" and game.pos(unit(game,"enemy_8"))==Vector2i(7,12))

 var rng=game.rng.state
 assert(Assists.apply(game,silas,bram,"dispatch") and silas.acted and not bram.acted)
 assert(game.Courier.carrying(game,bram) and game.Courier.position(game)==game.pos(bram))
 var transferred=Rules.new(edition.content)
 assert(transferred.import_code(game.export_code("battle"))=="battle")
 bram=unit(transferred,"bram")
 assert(transferred.Courier.carrying(transferred,bram) and transferred.result()=="")
 var route=transferred.movement_path(bram,destination)
 assert(not route.is_empty() and route.all(func(tile):return transferred.travel_cost(bram,transferred.terrain(tile))>0))
 assert(transferred.move_unit(bram,destination) and transferred.Courier.take_action(transferred,bram))
 assert(transferred.result()=="victory" and not transferred.living("enemy").is_empty() and transferred.rng.state==rng)
 assert(transferred.Outcomes.lines(edition.story,6,"closing",transferred.story_seen)[-1].speaker=="silas")

 var field=Node3D.new();root.add_child(field)
 var scenery=Scenery.new();scenery.batching_enabled=false;scenery.landscape(field,game)
 var station=field.get_node("ReceivingStation")
 assert(Vector2(station.position.x,station.position.z).distance_to(Vector2(destination))<.5)
 assert(field.get_node("DispatchOffice").position.z<game.objective_position().y)
 check_road_camp(game,edition.story,scenery)
 field.queue_free();await process_frame
 print("PASS: 600-tile Windscar, original survival and courier goals, both eastern crossings, hidden road camp and portable tonic resupply, three timed additions, returned records at Old Aqueduct, ridge bow and saved packet relay")
 quit()
