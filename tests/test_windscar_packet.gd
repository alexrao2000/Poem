extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Assists=preload("res://scripts/field_assists.gd")
const Scenery=preload("res://scripts/scenery.gd")
const Tactics=preload("res://scripts/tactics.gd")
const Survivors=preload("res://scripts/story_survivors.gd")

func _initialize():call_deferred("run")

func unit(game,id: String) -> Dictionary:
 return game.units.filter(func(member):return member.id==id)[0]

func check_recall(game,story: Dictionary,ravine: bool):
 game.chapter=6
 game.deployed=["lyra","oren","sera","ivo","bram","una"]
 game.trials.flags.fog=true
 game.trials.flags.tactical_rewind=true
 game.start_battle()
 var south=Vector2i(4,5)
 var lower=Vector2i(6,10)
 assert(game.Fog.active(game) and game.Fog.known(game,south) and not game.Fog.known(game,lower))
 var guide=unit(game,"bram") if ravine else unit(game,"lyra")
 if ravine:guide.x=6;guide.y=8
 game.rewind.begin_phase(game)
 var destination=lower if ravine else south
 assert(destination in game.reachable(guide) and game.move_unit(guide,destination) and game.wait_unit(guide))
 var site=game.pending_site_scenes()[0]
 assert(site.id==("ravine_recall" if ravine else "south_road_recall"))
 var stopped="Ravine patrol" if ravine else "South road patrol"
 var still_due="South road patrol" if ravine else "Ravine patrol"
 assert(game.complete_site_scene(site).intercepted==stopped)
 var other=game.info().site_scenes.filter(func(event):return event.get("stop_reserve","")==still_due)[0]
 assert(not game.unread_site_scene(other) and game.ReserveOrders.state(game,other)=="assigned_elsewhere")
 assert(game.enemy_waves.size()==1 and game.enemy_waves[0].unit.name==still_due)
 var resumed=Rules.new(game.content)
 assert(resumed.import_code(game.export_code("battle"))=="battle")
 assert(not resumed.unread_site_scene(other) and resumed.enemy_waves[0].unit.name==still_due)
 assert(game.rewind.use(game) and game.enemy_waves.size()==2 and game.unread_site_scene(site) and game.unread_site_scene(other))
 resumed.turn=3 if ravine else 4
 resumed.begin_enemy_phase()
 assert(resumed.living("enemy").any(func(enemy):return enemy.name==still_due))
 assert(not resumed.living("enemy").any(func(enemy):return enemy.name==stopped))
 resumed.turn=7;resumed.phase="player"
 assert(resumed.result()=="victory" and resumed.finish_chapter() and resumed.chapter==7)
 assert(resumed.Outcomes.lines(story,7,"opening",resumed.story_seen).any(func(line):return "stair at dawn" in line.text)==ravine)
 var approach=resumed.forward_approach(resumed.info(),resumed.story_seen)
 assert(approach.is_empty()!=ravine)
 assert(resumed.deployment_tiles()==resumed.info().deployment_positions)
 if ravine:
  assert(approach.name=="Cistern stair")
  resumed.forward_deployment=true
  resumed.start_battle()
  var runner=unit(resumed,"una")
  assert(resumed.pos(runner)==Vector2i(15,13) and resumed.reachable(runner).has(Vector2i(16,12)))
 print("PASS: Windscar commits the one recall to ",stopped,", preserves the other wave through transfer and opens the cistern stair only for the ravine")

func check_road_camp(game,story: Dictionary,scenery,draft):
 assert(Debug.start(game,"windscar_road_camp",Rules.DEFAULT_COMBAT_SEED))
 var lyra=unit(game,"lyra");var bram=unit(game,"bram");var sera=unit(game,"sera")
 var camp=game.available_site_scenes()[0]
 assert(game.turn==4 and camp.id=="embassy_road_camp" and lyra.potions==1)
 assert(game.Outcomes.lines(story,6,"opening",game.story_seen).any(func(line):return "harbor flour" in line.text))
 assert(game.living("enemy").any(func(enemy):return enemy.name=="West stair lancer"))
 var reserves=game.enemy_waves.map(func(wave):return wave.unit.name)
 assert(reserves==["Ravine patrol","Switchback outrider","Ravine lamp runner"])
 assert(Vector2i(21,14) in game.movement_path(bram,Vector2i(20,14)))
 var ridge=sera.duplicate(true);ridge.x=22;ridge.y=8
 assert(Vector2i(21,8) in game.movement_path(ridge,Vector2i(19,8)))
 var field=Node3D.new();root.add_child(field);scenery.landscape(field,game)
 var tent=field.get_node("GreywoodShelter")
 assert(tent.has_node("Canvas") and tent.position.distance_to(Vector3(11,0,17))<.75)
 var stakes=field.find_children("CopperSurveyStake*","Node3D",true,false)
 assert(stakes.size()==3)
 var last=stakes[0].global_position
 for stake in stakes.slice(1):
  var point: Vector3=stake.global_position
  assert(is_equal_approx(point.x-last.x,5.0) and is_equal_approx(point.z,last.z))
  last=point
 assert(game.move_unit(lyra,Vector2i(11,17)) and game.wait_unit(lyra))
 var clue=game.site_scene_lines(camp)[-1]
 assert(clue.speaker=="oren" and clue.when_absent[0].speaker=="lyra")
 assert(game.pending_site_scenes()==[camp] and game.complete_site_scene(camp).resupplied=="Lyra" and lyra.potions==2)
 assert(game.Outcomes.lines(story,7,"opening",game.story_seen).any(func(line):return "inside her boot" in line.text))
 var saved=Rules.new(game.content)
 assert(saved.import_code(game.export_code("battle"))=="battle")
 assert(unit(saved,"lyra").potions==2 and saved.site_scene_token(camp) in saved.story_seen)
 var callbacks={"chapter_13":"guide’s scrap fits against the pass","council_roads":"three copper buttons"}
 for key in callbacks:
  var chapter=draft.index_for(key)
  var lines=saved.Outcomes.lines(story,chapter,"opening",saved.story_seen)
  var ordinary=saved.Outcomes.lines(story,chapter,"opening",[])
  assert(lines.size()==ordinary.size()+2 and lines.any(func(line):return callbacks[key] in line.text))
  assert(not ordinary.any(func(line):return callbacks[key] in line.text))
 saved.begin_enemy_phase()
 var patrol=saved.living("enemy").filter(func(enemy):return enemy.name=="Ravine patrol")[0]
 assert(saved.pos(patrol)==Vector2i(15,17) and patrol.item=="casting_axe" and saved.can_attack(patrol,unit(saved,"sera")))
 assert(saved.living("enemy").any(func(enemy):return enemy.name=="Switchback outrider" and saved.pos(enemy)==Vector2i(27,12)))
 field.queue_free()

func check_flour_track(edition: Dictionary):
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"harbor_sling_bridge",Rules.DEFAULT_COMBAT_SEED))
 var freight=game.Outcomes.token(5,"bonded_freight")
 var cargo=Vector2i(24,16)
 var dax=unit(game,"dax")
 assert(game.move_unit(dax,cargo) and game.wait_unit(dax))
 var stop=game.pending_site_scenes()[0]
 assert(stop.id=="bonded_freight" and freight not in game.story_seen)
 game.complete_site_scene(stop)
 assert(freight in game.story_seen)
 game.advance_chapter()
 assert(game.chapter==6 and game.forward_approach(game.info(),game.story_seen).name=="Flour cart track")
 var lines=game.Outcomes.lines(edition.story,6,"opening",game.story_seen)
 assert(lines.any(func(line):return "reach the ravine post" in line.text))
 game.story_seen.erase(freight)
 assert(game.forward_approach(game.info(),game.story_seen).is_empty())
 assert(game.Outcomes.lines(edition.story,6,"opening",game.story_seen).any(func(line):return "count their bread" in line.text))

 assert(Debug.start(game,"windscar_flour_track",Rules.DEFAULT_COMBAT_SEED))
 var stay=Rules.new(edition.content)
 assert(stay.import_code(game.export_code("camp"))=="camp")
 assert(stay.deployment_tiles()==stay.info().deployment_positions)
 stay.start_battle()
 var recall_tile=Vector2i(6,10)
 assert(not stay.Fog.known(stay,recall_tile) and not stay.reachable(unit(stay,"bram")).has(recall_tile))

 game.forward_deployment=true
 game.start_battle()
 assert(game.deployment_approach().name=="Flour cart track")
 assert(game.at(Vector2i(5,11)).id=="sera" and game.at(Vector2i(6,11)).id=="bram")
 assert(game.pos(unit(game,"lyra"))==stay.pos(unit(stay,"lyra")))
 assert(game.Fog.known(game,recall_tile) and game.reachable(unit(game,"bram"))[recall_tile]==2)
 var bram=unit(game,"bram")
 assert(game.move_unit(bram,recall_tile) and game.wait_unit(bram))
 var order=game.pending_site_scenes()[0]
 assert(order.id=="ravine_recall" and game.complete_site_scene(order).intercepted=="Ravine patrol")
 var saved=Rules.new(edition.content)
 assert(saved.import_code(game.export_code("battle"))=="battle" and saved.deployment_approach().name=="Flour cart track")
 assert(saved.pos(unit(saved,"bram"))==recall_tile)
 assert(saved.enemy_waves.map(func(wave):return wave.unit.name).has("South road patrol"))
 assert(not saved.enemy_waves.any(func(wave):return wave.unit.name=="Ravine patrol"))
 assert(saved.rewind.use(saved) and saved.pos(unit(saved,"bram"))==Vector2i(6,11) and saved.unread_site_scene(order))
 game.turn=7;assert(game.finish_chapter() and game.chapter==7)
 assert(game.forward_approach(game.info(),game.story_seen).name=="Cistern stair")
 print("PASS: claiming the Glass Harbor flour earns an optional split deployment. Its scout can spend the recall on turn one, pass the warning to Old Aqueduct and restore the original phase.")

func check_harbor_canvas(edition: Dictionary,scenery):
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"harbor_crosswinds",73))
 var vela=unit(game,"vela")
 var windbreak=game.site_events_at(Vector2i(4,6))[0]
 assert(game.move_unit(vela,Vector2i(4,6)) and game.wait_unit(vela))
 assert(game.complete_site_scene(windbreak).sheltered_crosswind)
 var canvas=game.site_scene_token(windbreak)
 game.advance_chapter()
 assert(game.chapter==6 and game.forward_approach(game.info(),game.story_seen).name=="Canvas screen")
 var lines=game.Outcomes.lines(edition.story,6,"opening",game.story_seen)
 assert(lines.any(func(line):return line.speaker=="vela" and "Hang the canvas" in line.text))
 assert(Survivors.resolve(lines,["vela"]).any(func(line):return "guide hangs the canvas" in line.text))
 assert(not game.Outcomes.lines(edition.story,6,"opening",[]).any(func(line):return "salt pier canvas" in line.text))
 assert(Debug.start(game,"windscar_canvas",73))
 var available=game.forward_approaches(game.info(),game.story_seen)
 assert(available.map(func(approach):return approach.name)==["Flour cart track","Canvas screen"])
 assert(game.deployment_tiles()==game.info().deployment_positions)
 game.forward_deployment=true;game.forward_approach_token=canvas
 assert(game.deployment_approach().name=="Canvas screen")
 game.start_battle()
 assert(game.at(Vector2i(5,5)).id=="sera" and game.at(Vector2i(6,5)).id=="bram")
 assert(game.pos(unit(game,"lyra"))==Vector2i(1,4))
 var loaded=Rules.new(edition.content)
 assert(loaded.import_code(game.export_code("battle"))=="battle" and loaded.deployment_approach().name=="Canvas screen")
 assert(loaded.move_unit(unit(loaded,"bram"),Vector2i(7,5)))
 assert(loaded.rewind.use(loaded) and loaded.at(Vector2i(6,5)).id=="bram")
 var field=Node3D.new();root.add_child(field)
 scenery.landscape(field,loaded)
 var screen=field.get_node("WindscarCanvas")
 var cloth=screen.get_node("Canvas")
 assert(Vector2(screen.position.x,screen.position.z).distance_to(Vector2(5.5,4.47))<.01)
 assert(cloth.material.get_shader_parameter("tied_ends"))
 assert(screen.find_children("CanvasTie*","MeshInstance3D",false,false).size()==4)
 scenery.WindscarCanvas.refresh_sight(field,true,{})
 assert(not screen.visible)
 scenery.WindscarCanvas.refresh_sight(field,true,{Vector2i(5,5):true})
 assert(screen.visible)
 var actors=[{"x":5,"y":5},{"x":7,"y":5}]
 var context=scenery.combat_context(loaded,actors[0],actors[1])
 assert(context.has("windscar_canvas"))
 assert(not scenery.combat_context(loaded,{"x":16,"y":10},{"x":17,"y":11}).has("windscar_canvas"))
 var stage=Node3D.new();root.add_child(stage)
 scenery.battle_landscape(stage,Vector3(35,0,0),context)
 cloth.seek_phase(5.6)
 scenery.transfer_environment_motion(field,stage,"mountain")
 assert(is_equal_approx(stage.get_node("WindscarCanvas/Canvas").phase,cloth.phase))
 loaded.story_seen.erase(canvas)
 assert(not scenery.combat_context(loaded,actors[0],actors[1]).has("windscar_canvas"))
 field.free();stage.free()
 print("PASS: the Harbor canvas carries a new upper-road deployment and survivor dialogue into Windscar, alongside the flour cart track")

func check_dispatch_start(content: Dictionary):
 var game=Rules.new(content)
 assert(Debug.start(game,"windscar_dispatch_start",Rules.DEFAULT_COMBAT_SEED))
 var state=game.save_data("camp")
 assert(game.valid_save(state) and game.forward_approaches(game.info(),game.story_seen).size()==3)
 for choice in game.forward_approaches(game.info(),game.story_seen):
  assert(game.restore_save(state)=="camp")
  game.forward_deployment=true;game.forward_approach_token=choice.token
  game.start_battle()
  var silas=unit(game,"silas");var bram=unit(game,"bram")
  assert(game.dispatch_is_objective() and game.Courier.action(game,silas)=="collect")
  assert(game.distance(silas,bram)==1 and game.Courier.take_action(game,silas))
  game.next_player_turn()
  assert(Assists.apply(game,silas,bram,"dispatch") and game.Courier.carrying(game,bram))
  assert(game.valid_save(game.save_data("battle")))
  assert(game.rewind.use(game) and game.Courier.carrying(game,unit(game,"silas")))
  assert(not game.Fog.known(game,game.Courier.destination(game)))
 print("PASS: three earned Windscar starts leave Silas beside Bram for a packet handoff and recall")

func check_pilot_stair(content: Dictionary,story: Dictionary):
 var game=Rules.new(content)
 assert(Debug.start(game,"harbor_breakwater",Rules.DEFAULT_COMBAT_SEED))
 var site=game.site_events_at(Vector2i(33,19))[0]
 var dax=unit(game,"dax")
 assert(game.Ferries.travel(game,dax).first)
 game.begin_enemy_phase();game.next_player_turn()
 game.begin_enemy_phase();game.next_player_turn()
 assert(game.move_unit(dax,Vector2i(33,19)) and game.wait_unit(dax))
 assert(game.complete_site_scene(site).visited_late)
 game.advance_chapter()
 var route=game.forward_approach(game.info(),game.story_seen)
 assert(route.name=="Pilot’s stair" and route.positions.map(game.Winch.point)==[Vector2i(9,21)])
 var lines=game.Outcomes.lines(story,6,"opening",game.story_seen)
 assert(lines.any(func(line):return "loose stone" in line.text))
 assert(Survivors.resolve(lines,["dax","una"]).any(func(line):return "pilot’s stair" in line.text))
 assert(game.forward_approach(game.info(),[game.Outcomes.token(5,"mole_watch_signal")]).is_empty())
 assert(Debug.start(game,"windscar_pilot_stair",Rules.DEFAULT_COMBAT_SEED))
 var copy=Rules.new(content)
 assert(copy.import_code(game.export_code("camp"))=="camp")
 var lamp=Vector2i(11,21)
 var bow=Vector2i(17,21)
 copy.start_battle()
 assert(copy.movement_path(unit(copy,"bram"),lamp).is_empty())
 game.forward_deployment=true
 game.forward_approach_token=route.token
 game.start_battle()
 var rider=unit(game,"bram")
 assert(game.pos(rider)==Vector2i(9,21) and not game.Fog.known(game,bow))
 assert(game.living("player").filter(func(ally):return ally.id!="bram").all(func(ally):return game.pos(ally)==copy.pos(unit(copy,ally.id))))
 assert(game.move_unit(rider,lamp))
 var post=game.site_events_at(lamp)[0]
 assert(game.site_action_label(post)=="Light ravine lamp")
 assert(game.wait_unit(rider) and game.complete_site_scene(post).lit)
 assert(game.Fog.known(game,bow))
 assert(copy.import_code(game.export_code("battle"))=="battle" and copy.Fog.known(copy,bow))
 assert(copy.rewind.use(copy) and not copy.Fog.known(copy,bow) and copy.pos(unit(copy,"bram"))==Vector2i(9,21))
 print("PASS: the last pilot offers one forward slot after the relief passes, with a choice of deployment, a turn-one lamp, the hidden bow and phase recall")

func check_ravine_waylamp(content: Dictionary,story: Dictionary,scenery):
 var game=Rules.new(content)
 assert(Debug.start(game,"windscar_ravine_lamp",Rules.DEFAULT_COMBAT_SEED))
 var tile=Vector2i(11,21)
 var bow_tile=Vector2i(17,21)
 var crossing=Vector2i(14,22)
 var lamp=game.site_events_at(tile)[0]
 var vela=unit(game,"vela")
 var bram=unit(game,"bram")
 assert(not game.Fog.known(game,bow_tile) and not game.reachable(bram).has(crossing))
 assert(game.at(bow_tile).name=="Sheep track bow" and game.Courier.carrying(game,bram))
 assert(game.wait_unit(vela) and game.complete_site_scene(lamp).lit)
 assert(game.Fog.known(game,bow_tile) and game.reachable(bram).has(crossing) and game.result()=="")
 var field=Node3D.new();root.add_child(field);scenery.landscape(field,game)
 assert(field.get_node("ShutterLamp").get_meta("signal_tile")==tile)
 var arena=Node3D.new();root.add_child(arena)
 var context=scenery.combat_context(game,vela,game.at(bow_tile))
 var mirrored=scenery.combat_context(game,vela,game.at(bow_tile),-1.0)
 assert(context.field_signal.lit and mirrored.field_signal.side==-context.field_signal.side)
 assert(context.ravine_neighborhood is Image and mirrored.ravine_neighborhood is Image)
 scenery.battle_landscape(arena,Vector3.ZERO,context)
 assert(arena.has_node("ShutterLamp") and arena.has_node("WindscarSaddle") and not arena.has_node("PassEscarpment"))
 var cliff=arena.get_node("WindscarRavineWall") as MeshInstance3D
 var rock=cliff.mesh.get_aabb()
 assert(rock.size.x>40.0 and rock.size.y>4.0 and cliff.position.z+rock.end.z<-6.0)
 assert(not (cliff.mesh as ArrayMesh).surface_get_arrays(0)[Mesh.ARRAY_NORMAL].is_empty())
 var ground=arena.get_node("ArenaGround").material_override
 assert(ground.get_shader_parameter("surface_weights").get_image().get_data()==context.ravine_neighborhood.get_data())
 field.free();arena.free()
 var copy=Rules.new(content)
 assert(copy.import_code(game.export_code("battle"))=="battle" and copy.Fog.signal_lit(copy,lamp))
 assert(copy.rewind.use(copy) and not copy.Fog.known(copy,bow_tile) and copy.Courier.carrying(copy,unit(copy,"bram")))
 var tactics=Tactics.new()
 game.begin_enemy_phase()
 var runner=game.living("enemy").filter(func(enemy):return enemy.name=="Ravine lamp runner")[0]
 assert(game.pos(runner)==crossing and tactics.plan(game,runner).action!="snuff_signal")
 game.next_player_turn()
 assert(game.move_unit(vela,Vector2i(10,21)) and game.wait_unit(vela))
 game.begin_enemy_phase()
 var attempt=tactics.plan(game,runner)
 assert(attempt.action=="snuff_signal" and attempt.position==tile)
 tactics.apply_plan(game,runner,attempt)
 assert(attempt.signal_snuffed and not game.Fog.known(game,bow_tile))
 assert(copy.import_code(game.export_code("battle"))=="battle" and copy.Fog.signal_snuffed(copy,lamp))
 assert(copy.unread_site_scene(lamp),"An ally can relight the lamp after reclaiming its tile")
 for raised in [false,true]:
  var harbor=Rules.new(content)
  harbor.chapter=6;harbor.trials.flags.fog=true
  if raised:harbor.story_seen.append(harbor.Outcomes.token(5,"mole_watch_signal"))
  harbor.start_battle()
  assert(harbor.Fog.signal_lit(harbor,lamp)==raised and harbor.Fog.known(harbor,bow_tile)==raised)
  assert(harbor.Outcomes.lines(story,6,"opening",harbor.story_seen).any(func(line):return "two notches" in line.text)==raised)
 print("PASS: the Windscar lamp reveals the ambush and the covered route, holding the post protects it, a runner can snuff it, and the Harbor signal lights it at deployment")

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty())
 var edition=draft.compile()
 var game=Rules.new(edition.content)
 game.chapter=6;game.start_battle()
 assert(game.board_size()==Vector2i(30,27) and game.objective_position()==Vector2i(1,5))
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
 verify_approaches(field,game,scenery)
 verify_board_cliffs(field,game,scenery)
 var station=field.get_node("ReceivingStation")
 assert(Vector2(station.position.x,station.position.z).distance_to(Vector2(destination))<.5)
 assert(field.get_node("DispatchOffice").position.z<game.objective_position().y)
 check_road_camp(game,edition.story,scenery,draft)
 check_flour_track(edition)
 check_harbor_canvas(edition,scenery)
 check_dispatch_start(edition.content)
 check_pilot_stair(edition.content,edition.story)
 check_pilot_stair({},JSON.parse_string(FileAccess.get_file_as_string("res://data/story.json")))
 check_personal_visit(edition.content)
 check_recall(Rules.new(edition.content),edition.story,false)
 check_recall(Rules.new(),JSON.parse_string(FileAccess.get_file_as_string("res://data/story.json")),true)
 check_ravine_waylamp(edition.content,edition.story,scenery)
 check_ravine_waylamp({},JSON.parse_string(FileAccess.get_file_as_string("res://data/story.json")),scenery)
 field.queue_free();await process_frame
 print("PASS: 810-tile Windscar, original survival and courier goals, both eastern crossings, hidden road camp and portable tonic resupply, timed reserves, records at Old Aqueduct, ridge bow and saved packet relay")
 quit()

func check_personal_visit(content: Dictionary):
 var game=Rules.new(content)
 assert(Debug.start(game,"windscar_ravine_lamp",40041))
 var tile=Vector2i(11,21)
 var lamp=game.site_events_at(tile)[0]
 var vela=unit(game,"vela")
 var earlier=Rules.new(content)
 assert(game.wait_unit(vela) and game.site_scene_lines(lamp)==lamp.lines)
 var alternate_only={"id":"personal_test","position":lamp.position,"lines":[],"personal_visit":lamp.personal_visit}
 assert(game.site_visitor(alternate_only)==null and not game.unread_site_scene(alternate_only))
 assert(game.rewind.use(game))
 vela=unit(game,"vela")
 var recruit=game.roster.filter(func(member):return member.id=="una")[0]
 game.deployed[game.deployed.find(vela.id)]="una"
 game.units[game.units.find(vela)]=game.battle_copy(recruit,tile)
 var una=unit(game,"una")
 game.rewind.begin_phase(game)
 assert(game.wait_unit(una) and game.site_scene_lines(lamp)==lamp.personal_visit.lines)
 assert(game.site_visitor(alternate_only)==una and game.unread_site_scene(alternate_only))
 assert(game.complete_site_scene(lamp).lit and game.Fog.known(game,Vector2i(17,21)))
 assert(earlier.import_code(game.export_code("battle"))=="battle" and earlier.Fog.signal_lit(earlier,lamp))
 assert(earlier.rewind.use(earlier) and not earlier.Fog.signal_lit(earlier,lamp))

 var draft=Draft.new();draft.load_roads_between_template()
 var chapter=draft.index_for("chapter_07")
 var site=draft.data.chapters[chapter].level.site_scenes.filter(func(scene):return scene.id==lamp.id)[0]
 var editor=load("res://scripts/campaign_editor.gd").new()
 editor.draft=draft;editor.selected=chapter
 var panel=VBoxContainer.new();root.add_child(panel)
 editor.build_personal_visit(panel,site,-1)
 var visitor=panel.find_child("EditorPersonalVisitor",true,false)
 var selection: int=visitor.selected
 assert(visitor.get_item_metadata(selection)=="una")
 assert(panel.find_child("EditorPersonalVisitLines",true,false).text.contains("first notch"))
 var second=range(visitor.item_count).filter(func(index):return visitor.get_item_metadata(index)=="vela")[0]
 visitor.select(second);visitor.item_selected.emit(second)
 assert(site.personal_visits.una==lamp.personal_visit.lines and site.personal_visits.vela.is_empty())
 var line=panel.find_child("EditorPersonalVisitLines",true,false)
 line.text="vela | The far bank is clear.";line.text_changed.emit()
 assert(site.personal_visits.vela[0].speaker=="vela")
 visitor.select(selection);visitor.item_selected.emit(selection)
 assert(panel.find_child("EditorPersonalVisitLines",true,false).text.contains("first notch"))
 var reopened=Draft.new()
 assert(reopened.decode(draft.encode()).is_empty())
 var variants=Rules.new(reopened.compile().content)
 assert(Debug.start(variants,"windscar_ravine_lamp",40041))
 var visiting=unit(variants,"vela")
 var variant_lamp=variants.site_events_at(tile)[0]
 assert(variants.wait_unit(visiting) and variant_lamp.personal_visits.size()==2)
 assert(variants.site_scene_lines(variant_lamp)[0].text=="The far bank is clear.")
 assert(Rules.personal_visit_lines(variant_lamp,"una")==lamp.personal_visit.lines)
 assert(variants.complete_site_scene(variant_lamp).lit)
 assert(variants.rewind.use(variants) and not variants.Fog.signal_lit(variants,variant_lamp))
 site.personal_visits.missing_guest=[]
 assert(reopened.decode(draft.encode()).contains("company recruit for personal tile dialogue"))
 site.personal_visits.erase("missing_guest")
 visitor.select(second);visitor.item_selected.emit(second)
 panel.find_child("EditorRemovePersonalVisit",true,false).pressed.emit()
 assert(not site.has("personal_visits") and site.personal_visit==lamp.personal_visit)
 visitor.select(selection);visitor.item_selected.emit(selection)
 panel.find_child("EditorRemovePersonalVisit",true,false).pressed.emit()
 assert(not site.has("personal_visit") and panel.find_child("EditorPersonalVisitLines",true,false)==null)
 visitor.select(selection);visitor.item_selected.emit(selection)
 assert(site.personal_visit.recruit=="una" and site.personal_visit.lines.is_empty())
 assert(panel.find_child("EditorPersonalVisitLines",true,false).text.is_empty())
 site.personal_visit.recruit="missing_guest"
 assert(reopened.decode(draft.encode()).contains("company recruit for personal tile dialogue"))
 site.personal_visit=lamp.personal_visit.duplicate(true)
 assert(reopened.decode(draft.encode()).is_empty())
 assert(reopened.compile().content.chapters[chapter].site_scenes.any(func(scene):return scene.get("personal_visit",{})==lamp.personal_visit))
 panel.free();editor.free()
 print("PASS: two visitors keep independent dialogue through editing and transfer, either scene lights the same lamp, and Phase Recall reopens the visit")

func verify_approaches(field: Node3D,game,scenery):
 var board: Vector2i=game.board_size()
 var approaches=field.get_node("PassApproaches")
 var margin=int(scenery.PassEscarpment.APPROACH_DEPTH)
 var ground=approaches.get_child(0).material_override
 var weights=ground.get_shader_parameter("surface_weights").get_image()
 assert(weights.get_size()==board+Vector2i.ONE*margin*2)
 var exit_row=game.objective_position().y
 assert(weights.get_pixel(margin-4,margin+exit_row+2).b>.50)
 assert(weights.get_pixel(margin-4,margin+exit_row+6).b<.05)
 assert(approaches.get_child_count()==4)
 var inner=Rect2(Vector2(-.5,-.5),Vector2(board)).grow(-.001)
 var elevations={}
 for band in approaches.get_children():
  assert(band.material_override==ground)
  var arrays=band.mesh.surface_get_arrays(0)
  for normal in arrays[Mesh.ARRAY_NORMAL]:
   assert(normal.y>.55)
  for point in arrays[Mesh.ARRAY_VERTEX]:
   var location=Vector2(point.x,point.z)
   assert(not inner.has_point(location),"The slope cannot overlap a playable square")
   assert(is_equal_approx(elevations.get(location,point.y),point.y),"All four bands agree on shared vertices")
   elevations[location]=point.y
 var center=Vector3(35,0,0)
 var arena=Node3D.new();root.add_child(arena)
 var context=scenery.combat_context(game,{"x":4,"y":1},{"x":6,"y":1})
 scenery.battle_landscape(arena,center,context)
 var background=arena.get_node("WindscarSaddle")
 assert(context.windscar_saddle and not context.has("ravine_neighborhood") and background.material_override.get_shader_parameter("skyline")==load("res://assets/art/windscar-saddle.webp"))
 assert(not arena.has_node("ArenaRidge0") and arena.has_node("PassEscarpment") and not field.has_node("WindscarSaddle"))
 var rocks=arena.find_children("WindscarScree*","MeshInstance3D",false,false)
 assert(rocks.size()==16 and not arena.has_node("PassApproaches"))
 for rock in rocks:
  var vertices=rock.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
  for vertex in vertices:
   var point=rock.transform*vertex
   assert(point.z<-6.15 and point.y<.75)
 arena.queue_free()
 print("PASS: four continuous Windscar approaches leave every playable square clear, the west track follows the exit and the arena scree clears the combat lane")

func verify_board_cliffs(field: Node3D,game,scenery):
 var cliff=field.get_node("WindscarCliffs")
 var arrays=cliff.mesh.surface_get_arrays(0)
 var points=arrays[Mesh.ARRAY_VERTEX]
 var indices=arrays[Mesh.ARRAY_INDEX]
 var counts={}
 var board=game.board_size()
 var bounds=Rect2i(Vector2i.ZERO,board)
 var exterior=0
 for index in range(0,indices.size(),3):
  var center=(points[indices[index]]+points[indices[index+1]]+points[indices[index+2]])/3.0
  var tile=Vector2i(floori(center.x+.5),floori(center.z+.5))
  if not bounds.has_point(tile):
   assert(game.terrain(tile.clamp(Vector2i.ZERO,board-Vector2i.ONE))=="#","Paths stay open beyond the battlefield")
   exterior+=1
   continue
  assert(game.terrain(tile)=="#","Rock faces stay on blocked terrain")
  counts[tile]=counts.get(tile,0)+1
 var per_tile=2*scenery.PassEscarpment.CLIFF_DETAIL**2
 assert(counts.values().all(func(count):return count==per_tile))
 assert(exterior>0 and counts.size()>100 and points.size()<indices.size()/4)
 for normal in arrays[Mesh.ARRAY_NORMAL]:assert(normal.y>.25 and normal.is_finite())
 for point in points:
  var edge=Vector2(point.x,point.z)+Vector2.ONE*.5
  if not is_equal_approx(edge.x,roundf(edge.x)) and not is_equal_approx(edge.y,roundf(edge.y)):continue
  var tile=Vector2i(floori(edge.x),floori(edge.y))
  if game.terrain(tile)!="#":assert(point.y<0,"Walking edges meet the ground")
 var before=game.save_data("battle").duplicate(true)
 var winter=Rules.new(game.content)
 assert(winter.restore_save(before)=="battle")
 winter.turn=2;winter.trials.flags.forecast_snow=true
 var winter_field=Node3D.new();root.add_child(winter_field)
 scenery.landscape(winter_field,winter)
 var snow_cliff=winter_field.get_node("WindscarCliffs")
 assert(snow_cliff.mesh==cliff.mesh and snow_cliff.material_override!=cliff.material_override)
 assert(snow_cliff.material_override.get_shader_parameter("frost_dusting"))
 assert(game.save_data("battle")==before)
 winter_field.queue_free()
 print("PASS: continuous board cliffs on blocked tiles, shared vertices, clear walking edges and the same geometry under snow")
