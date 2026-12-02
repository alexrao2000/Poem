extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Scenery=preload("res://scripts/scenery.gd")

func _initialize():call_deferred("run")

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty(),draft.playtest_problem())
 var edition=draft.compile()
 var game=Rules.new(edition.content);game.chapter=8;game.start_battle()
 var level=game.info()
 var goal=game.objective_position()
 assert(game.board_size()==Vector2i(23,16) and goal==Vector2i(11,1) and level.objective=="boss")
 var barred=level.duplicate(true)
 barred.map[4]="#".repeat(14)+level.map[4].substr(14)
 assert(draft.route_from_deployment(barred,goal),"Closing the old chamber doors leaves the new east stairs open")
 barred.map[4]="#".repeat(game.board_size().x)
 assert(not draft.route_from_deployment(barred,goal),"The stair doors form the outer approach")
 assert(game.Bells.active(game).is_empty())

 assert(Debug.start(game,"starfall_bell",Rules.DEFAULT_COMBAT_SEED))
 assert(game.valid_save(game.save_data("battle")))
 var noor=game.units.filter(func(unit):return unit.id=="noor")[0]
 var sen=game.living("enemy")[0]
 var station=game.Bells.active(game)[0]
 var point=game.Bells.point(station)
 assert(game.pos(sen)==goal and game.Bells.remaining(game,station)==2)
 assert(game.terrain(Vector2i(14,3))=="#" and game.Bells.station(game,noor).is_empty())
 assert(game.move_unit(noor,point) and game.Bells.station(game,noor)==station)
 assert(sen in game.Bells.targets(game,noor,station))
 assert(game.Bells.targets(game,noor,station).any(func(foe):return foe.name=="Meridian watch"))
 assert(game.living("enemy")[1] not in game.Bells.targets(game,noor,station))

 var scenery=Scenery.new();scenery.batching_enabled=false
 var field=Node3D.new();root.add_child(field);scenery.landscape(field,game)
 game.Bells.fixtures(scenery,field,game)
 var fixture=field.get_node("TideBell_calibration_bell")
 assert(Vector2(fixture.position.x,fixture.position.z).distance_to(Vector2(point))<.5)
 var hp=sen.hp
 var forecast=game.Bells.damage(game,sen)
 var rng=game.rng.state
 var ring=game.Bells.fire(game,noor,sen)
 assert(ring.size()==1 and ring[0].first_ring and ring[0].emplacement=="Calibration bell")
 assert(noor.acted and sen.hp==hp-forecast and game.rng.state==rng)
 var copy=Rules.new(edition.content)
 assert(copy.import_code(game.export_code("battle"))=="battle" and copy.Bells.remaining(copy,station)==1)
 assert(copy.living("enemy")[0].hp==sen.hp and copy.site_scene_token(station) in copy.story_seen)
 var closing=copy.Outcomes.lines(edition.story,8,"closing",copy.story_seen)
 assert("first copy went to the valleys" in closing[-1].text)
 field.queue_free();await process_frame
 print("PASS: expanded Starfall court, independent east stair doors, calibration bell fires through the chamber wall, forecast, recorded charge and ledger outcome")
 quit()
