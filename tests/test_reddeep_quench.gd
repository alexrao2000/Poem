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
 var game=Rules.new(edition.content);game.chapter=9;game.start_battle()
 assert(game.board_size()==Vector2i(36,22) and game.info().objective=="rout")
 for x in [12,13]:
  assert(game.terrain(Vector2i(x,10))=="~" and game.terrain(Vector2i(x,11))=="=" and game.terrain(Vector2i(x,12))=="~")
 assert(game.Civilians.active(game).is_empty())
 var wave=game.enemy_waves[0]
 assert(wave.turn==4 and wave.phase=="enemy" and wave.unit.name=="Shift bailiff")

 assert(Debug.start(game,"reddeep_quench",Rules.DEFAULT_COMBAT_SEED))
 var initial=game.save_data("battle").duplicate(true)
 assert(game.valid_save(initial) and game.turn==4)
 var site=game.Civilians.active(game)[0]
 var shelter=game.Civilians.point(site.escort.shelter)
 var workers=game.Civilians.position(game,site)
 var bram=game.living("player").filter(func(unit):return unit.id=="bram")[0]
 var cover=Vector2i(16,12)
 var rng=game.rng.state
 assert(not game.Civilians.near(game,"player",workers))
 assert(game.movement_path(bram,cover).size()==3)
 assert(game.move_unit(bram,cover) and game.wait_unit(bram))
 game.begin_enemy_phase()
 var guard=game.at(Vector2i(17,13))
 assert(guard!=null and guard.name=="Shift bailiff")
 assert(game.Civilians.near(game,"enemy",workers) and game.Civilians.near(game,"player",workers))
 var first=game.next_player_turn()[0]
 assert(first.status=="moving" and first.to==cover)
 for turn in range(5,8):
  game.begin_enemy_phase()
  var next=game.next_player_turn()[0]
  if turn==7:assert(next.status=="safe" and next.to==shelter)
 assert(site not in game.Civilians.active(game) and game.site_scene_token(site) in game.story_seen)
 assert(game.rng.state==rng)
 var copy=Rules.new(edition.content)
 assert(copy.import_code(game.export_code("battle"))=="battle")
 assert(game.site_scene_token(site) in copy.story_seen)
 assert(game.Outcomes.lines(edition.story,10,"opening",copy.story_seen).any(func(line):return "lay the service planks" in line.text))
 copy.chapter=10;copy.start_battle()
 assert(copy.terrain(Vector2i(8,12))=="=")

 assert(game.restore_save(initial)=="battle")
 game.begin_enemy_phase()
 var detained=game.next_player_turn()[0]
 assert(detained.status=="taken" and detained.from==workers)
 assert("detained shift" in game.Outcomes.lines(edition.story,9,"closing",game.story_seen)[-1].text)
 assert(game.Outcomes.lines(edition.story,10,"opening",game.story_seen).all(func(line):return "lay the service planks" not in line.text))
 assert(copy.import_code(game.export_code("battle"))=="battle" and game.Civilians.taken(9,site.id) in copy.story_seen)
 verify_post_road({})
 verify_post_road(edition.content)
 verify_vent_crew(edition)
 await verify_east_yard(edition)
 verify_pressure_schedule(edition)
 print("PASS: expanded Reddeep with the original quench escort, Starfall’s vent crew crossing, two refuge routes, patrol recall and portable outcomes")
 quit()

func verify_post_road(content):
 for warned in [false,true]:
  var game=Rules.new(content)
  assert(Debug.start(game,"reddeep_post_road",472019))
  var register=game.Outcomes.token(8,"dispatch_register")
  var mirror=game.Outcomes.token(8,"mirror_log")
  if not warned:game.story_seen.erase(mirror)
  var routes=game.forward_approaches(game.info(),game.story_seen)
  assert(routes.size()==2 and routes[1].token==register)
  assert(game.forward_approaches(game.info(),[mirror]).is_empty())
  assert(game.forward_approaches(game.info(),[register]).size()==1)
  var camp=game.export_code("camp")
  for route in routes:
   assert(game.import_code(camp)=="camp")
   game.forward_deployment=true
   game.forward_approach_token=route.token
   game.start_battle()
   assert(game.Flood.due_phase(game)==(6 if warned else 4))
   assert(game.terrain(Vector2i(25,16))==("=" if warned else "~"))
   var hale=game.at(game.Winch.point(route.positions[0]))
   var yuna=game.at(game.Winch.point(route.positions[1]))
   assert(hale.id=="hale" and yuna.id=="yuna")
   if route.token==register:
    var bell=Vector2i(24,14)
    var clapper=game.site_events_at(bell)[0]
    assert(game.move_unit(hale,bell) and game.site_action_label(clapper)=="Muffle bell")
    assert(game.wait_unit(hale) and game.complete_site_scene(clapper).intercepted=="Slag-yard patrol")
    assert(game.move_unit(yuna,Vector2i(26,16))==warned)
    assert(game.Civilians.guide_orders(game,yuna).size()==int(warned))
   else:
    assert(game.move_unit(hale,Vector2i(15,11)))
    assert(game.Anchors.release(game,hale).id=="furnace_anchor")
   var restored=Rules.new(content)
   assert(restored.import_code(game.export_code("battle"))=="battle")
   assert(restored.deployment_approach().token==route.token)
   assert(restored.at(game.pos(hale)).acted)
   assert(restored.rewind.use(restored))
   assert(not restored.at(game.Winch.point(route.positions[0])).acted)
   assert(restored.enemy_waves.any(func(wave):return wave.unit.name=="Slag-yard patrol"))
   assert(not restored.Anchors.released(restored,restored.Anchors.sites(restored.info())[0]))
 print("PASS: the post road reaches the shift bell, the stair reaches the anchor, and only the mirror log admits Yuna to the vent crew on turn one")

func verify_east_yard(edition):
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"reddeep_washhouse",472019))
 var crew=game.Civilians.active(game).filter(func(site):return site.id=="vent_crew")[0]
 var chain=Vector2i(28,14);var gate=Vector2i(29,16);var shelter=Vector2i(33,16)
 var closed=game.save_data("battle")
 var scenery=Scenery.new();scenery.batching_enabled=false
 var field=Node3D.new();root.add_child(field);scenery.landscape(field,game)
 assert(field.get_node("WashhouseShutter/SlattedScreen").position.y<.1)
 field.free()
 game.trials.flags.engineering=false
 assert(game.site_events_at(chain).is_empty() and game.terrain(gate)=="#")
 game.trials.flags.engineering=true
 var shutter=game.site_events_at(chain)[0]
 var hale=game.at(Vector2i(28,13));var lyra=game.at(Vector2i(28,16))
 var walker={"team":"player","job":"Civilian"}
 var distance=game.Civilians.Tactics.new()
 var origin=game.Civilians.position(game,crew)
 assert(distance.distance_field(game,walker,[shelter])[origin]==20)
 assert(game.move_unit(hale,chain) and game.wait_unit(hale))
 assert(game.Winch.point(game.complete_site_scene(shutter).opened)==gate and game.terrain(gate)=="p")
 assert(distance.distance_field(game,walker,[shelter])[origin]==6)
 field=Node3D.new();root.add_child(field);scenery.landscape(field,game)
 assert(field.get_node("WashhouseShutter/SlattedScreen").position.y>=1.0)
 field.queue_free();await process_frame
 assert(game.Civilians.guide(game,lyra,crew) and game.Civilians.destination(game,crew)==shelter)
 var copy=Rules.new(edition.content)
 assert(copy.import_code(game.export_code("battle"))=="battle" and copy.terrain(gate)=="p")
 assert(copy.rewind.use(copy) and copy.terrain(gate)=="#" and copy.Civilians.destination(copy,crew)==Vector2i(22,16))
 assert(copy.restore_save(closed)=="battle" and copy.board_size()==Vector2i(36,22))
 for x in range(28,34):
  game.begin_enemy_phase()
  var step=game.next_player_turn().filter(func(report):return report.id=="vent_crew")[0]
  assert(step.to==Vector2i(x,16) and step.status==("safe" if x==33 else "moving"))
 assert(game.Civilians.sheltered_elsewhere(9,crew.id) in game.story_seen and game.site_scene_token(crew) not in game.story_seen)
 for foe in game.living("enemy"):foe.hp=0
 assert(game.result()=="victory" and game.finish_chapter() and game.chapter==10)
 var approach=game.forward_approaches(game.info(),game.story_seen)[0]
 assert(approach.name=="Coal cart lane")
 game.forward_deployment=true;game.forward_approach_token=approach.token
 assert(game.deployment_tiles().slice(4).map(game.Winch.point)==[Vector2i(23,13),Vector2i(23,14)])
 print("PASS: the east yard preserves the western walk, keeps the shutter raised after opening, advances the vent crew six tiles, recalls both orders and unlocks the coal cart lane")

func verify_vent_crew(edition):
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"reddeep_vent_crew",472019))
 var start=game.save_data("battle").duplicate(true)
 var crew=game.Civilians.active(game).filter(func(site):return site.id=="vent_crew")[0]
 var plank=Vector2i(25,16)
 var mirror_log=game.Outcomes.token(8,"mirror_log")
 var bram=game.living("player").filter(func(unit):return unit.id=="bram")[0]
 var sera=game.living("player").filter(func(unit):return unit.id=="sera")[0]
 var guard=game.living("enemy").filter(func(unit):return unit.name=="Intake watch")[0]
 assert(game.distance(sera,guard)==3 and game.can_attack(sera,guard) and not game.can_attack(guard,sera))
 assert(game.terrain(plank)=="=" and game.Civilians.next_tile(game,crew)==plank)
 assert(game.movement_path(bram,Vector2i(26,16))==[Vector2i(24,16),plank,Vector2i(26,16)])
 game.story_seen.erase(mirror_log)
 assert(game.terrain(plank)=="~" and game.Civilians.next_tile(game,crew)==Vector2i(26,17))
 assert(game.restore_save(start)=="battle" and game.terrain(plank)=="=")
 var envoy=game.living("player").filter(func(unit):return unit.id=="lyra")[0]
 var clapper=Vector2i(24,14)
 var clapper_site=game.site_events_at(clapper)[0]
 assert(game.move_unit(envoy,clapper) and game.wait_unit(envoy))
 assert(game.complete_site_scene(clapper_site).intercepted=="Slag-yard patrol")
 game.begin_enemy_phase()
 assert(game.living("enemy").all(func(unit):return unit.name!="Slag-yard patrol"))
 var progress=game.next_player_turn().filter(func(result):return result.id=="vent_crew")[0]
 assert(progress.status=="moving" and progress.to==plank)
 var copy=Rules.new(edition.content)
 assert(copy.import_code(game.export_code("battle"))=="battle" and copy.Civilians.position(copy,crew)==plank)
 for step in range(3):
  copy.begin_enemy_phase()
  progress=copy.next_player_turn().filter(func(result):return result.id=="vent_crew")[0]
 assert(progress.status=="safe" and progress.to==Vector2i(22,16))
 assert(copy.Outcomes.lines(edition.story,10,"opening",copy.story_seen).any(func(line):return "night cooks have cleared" in line.text))
 copy.chapter=10;copy.trials.flags.fog=true;copy.start_battle()
 assert(copy.Fog.known(copy,Vector2i(26,9)))
 assert(copy.enemy_waves.any(func(wave):return wave.unit.name=="Outer palace relief" and copy.pos(wave.unit)==Vector2i(4,8)))
 assert(game.restore_save(start)=="battle")
 game.story_seen.erase(mirror_log)
 for step in range(7):
  game.begin_enemy_phase()
  progress=game.next_player_turn().filter(func(result):return result.id=="vent_crew")[0]
  if progress.status!="moving":break
 assert(progress.status=="taken" and game.Civilians.taken(9,crew.id) in game.story_seen)
 assert(game.Outcomes.lines(edition.story,10,"opening",game.story_seen).any(func(line):return "vent crew’s chalk tally" in line.text))
 game.chapter=10;game.trials.flags.fog=true;game.start_battle()
 assert(not game.Fog.known(game,Vector2i(26,9)))
 assert(game.enemy_waves.any(func(wave):return wave.unit.name=="Outer palace relief" and game.pos(wave.unit)==Vector2i(30,7)))

func verify_pressure_schedule(edition):
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"reddeep_steam",472019))
 var crossing=Vector2i(17,12)
 var valve=Vector2i(17,11)
 var log_token=game.Outcomes.token(8,"mirror_log")
 var normal=game.export_code("battle")
 var hale=game.at(crossing)
 var health=hale.hp
 assert(hale.id=="hale" and game.Flood.imminent(game) and game.Flood.due_phase(game)==4)
 assert(game.Flood.risk(game,hale).has(crossing))
 game.begin_enemy_phase();game.next_player_turn()
 assert(game.last_surge.losses.hale==7 and hale.hp==health-7 and game.Flood.due_phase(game)==7)
 assert(game.import_code(normal)=="battle")
 var lyra=game.at(Vector2i(16,11))
 var relief=game.site_events_at(valve)[0]
 assert(game.move_unit(lyra,valve) and game.complete_site_scene(relief).is_empty())
 assert(game.wait_unit(lyra) and game.complete_site_scene(relief).diverted)
 assert(not game.Flood.active(game) and not game.Flood.risk(game,game.at(crossing)).has(crossing))
 assert(game.import_code(game.export_code("battle"))=="battle" and not game.Flood.active(game))
 assert(game.rewind.use(game) and game.Flood.imminent(game) and game.at(crossing).hp==health)
 assert(game.import_code(normal)=="battle")
 game.story_seen.append(log_token)
 game.rewind.begin_phase(game)
 assert(game.import_code(game.export_code("battle"))=="battle" and game.Flood.due_phase(game)==6)
 hale=game.at(crossing)
 for turn in [4,5]:
  assert(game.turn==turn and not game.Flood.imminent(game) and game.Flood.risk(game,hale).is_empty())
  game.begin_enemy_phase();game.next_player_turn()
  assert(game.last_surge.is_empty() and hale.hp==health)
 assert(game.turn==6 and game.Flood.imminent(game))
 game.begin_enemy_phase();game.next_player_turn()
 assert(game.last_surge.losses.hale==7 and game.Flood.due_phase(game)==9)
 game.trials.flags.steam_vents=false
 assert(not game.Flood.active(game) and not game.Flood.imminent(game))
 assert(game.site_events_at(valve).is_empty(),"An optional steam valve must not interrupt ordinary actions while Steam vents are off")
 print("PASS: Reddeep’s relief valve, phase-four exposure, phase-six warning carried from Starfall, continuing schedule, action save, recall and disabled vents")
