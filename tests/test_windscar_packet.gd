extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Assists=preload("res://scripts/field_assists.gd")
const Scenery=preload("res://scripts/scenery.gd")

func _initialize():call_deferred("run")

func unit(game,id: String) -> Dictionary:
 return game.units.filter(func(member):return member.id==id)[0]

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty())
 var edition=draft.compile()
 var game=Rules.new(edition.content)
 game.chapter=6;game.start_battle()
 assert(game.board_size()==Vector2i(22,16) and game.objective_position()==Vector2i(1,5))
 assert(not game.Courier.active(game) and game.info().objective=="survive" and game.info().turn_limit==6)
 assert(game.enemy_waves.size()==1 and game.enemy_waves[0].turn==3)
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
 field.queue_free();await process_frame
 print("PASS: expanded Windscar, original survival and optional courier goals, turn-three patrol, ridge bow, saved relay, reachable low road and recorded delivery")
 quit()
