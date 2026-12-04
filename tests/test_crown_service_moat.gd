extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Scenery=preload("res://scripts/scenery.gd")
const Surface=preload("res://scripts/map_surface.gd")

func _initialize():call_deferred("run")

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty(),draft.playtest_problem())
 var edition=draft.compile()
 var game=Rules.new(edition.content);game.chapter=10;game.start_battle()
 var crossing=Vector2i(8,12)
 var far=Vector2i(9,12)
 var rescue_token=game.Outcomes.token(9,"quench_workers")
 assert(game.board_size()==Vector2i(32,22) and game.objective_position()==Vector2i(12,4))
 assert(game.terrain(crossing)=="~")
 assert(game.info().promised_bridges.size()==1)
 var bridge=game.info().promised_bridges[0]
 assert(bridge.token==rescue_token and bridge.seen and game.Winch.point(bridge.position)==crossing)
 var stock=Rules.new()
 assert(Debug.start(stock,"crown_service_moat",Rules.DEFAULT_COMBAT_SEED) and stock.terrain(crossing)=="=")
 var uncompiled_story=JSON.parse_string(FileAccess.get_file_as_string("res://data/story.json"))
 assert(stock.Outcomes.lines(uncompiled_story,10,"opening",stock.story_seen).any(func(line):return "lay the service planks" in line.text))

 assert(Debug.start(game,"crown_service_moat",Rules.DEFAULT_COMBAT_SEED))
 var sera=game.living("player").filter(func(unit):return unit.id=="sera")[0]
 var guard=game.living("enemy").filter(func(unit):return unit.name=="Moat watch")[0]
 var rng=game.rng.state
 assert(game.terrain(crossing)=="=" and Surface.height_at(game,crossing)==Surface.BRIDGE_HEIGHT)
 assert(game.movement_path(sera,far)==[Vector2i(7,12),crossing,far])
 assert(game.move_unit(sera,far) and game.can_attack(sera,guard))
 assert(game.forecast(sera,guard).counter)

 var scenery=Scenery.new();scenery.batching_enabled=false
 var field=Node3D.new();root.add_child(field);scenery.landscape(field,game)
 var bridges=field.find_children("*","Node3D",false,false).filter(func(node):
  return node.position==Vector3(8,0,12) and node.has_node("BridgePlank"))
 assert(bridges.size()==1)
 var code=game.export_code("battle")
 var copy=Rules.new(edition.content);assert(copy.import_code(code)=="battle")
 assert(copy.terrain(crossing)=="=" and copy.rng.state==rng)
 assert(game.Outcomes.lines(edition.story,10,"opening",copy.story_seen).any(func(line):return "lay the service planks" in line.text))
 copy.story_seen.erase(rescue_token)
 assert(copy.terrain(crossing)=="~" and copy.terrain_profile(crossing).move==0)
 assert(game.Outcomes.lines(edition.story,10,"opening",copy.story_seen).all(func(line):return "lay the service planks" not in line.text))
 assert(game.pos(guard)==Vector2i(11,12))
 field.queue_free();await process_frame
 verify_larder(edition)
 verify_larder_signal(edition)
 verify_reflector(draft)
 print("PASS: expanded Crown Approach with the conditional moat bridge, scullery shortcut, larder restock, Sun Engine opening, lit larder and west-road relief")
 quit()

func verify_larder(edition):
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"crown_night_larder",472019))
 var rhea=game.living("player").filter(func(unit):return unit.id=="rhea")[0]
 var lyra=game.living("player").filter(func(unit):return unit.id=="lyra")[0]
 var shutter=Vector2i(25,11)
 var switch=Vector2i(24,13)
 var larder=Vector2i(25,9)
 var opener=game.site_events_at(switch)[0]
 assert(game.Fog.known(game,larder) and Vector2i(4,8) in game.ReserveOrders.diverted_approaches(game))
 assert(game.terrain(shutter)=="#" and game.movement_path(lyra,larder).is_empty())
 var scenery=Scenery.new();scenery.batching_enabled=false
 var field=Node3D.new();root.add_child(field);scenery.landscape(field,game)
 var gate=field.get_node("KilnGate")
 assert(gate.position==Vector3(25,0,11) and is_equal_approx(gate.rotation.y,PI*.5))
 field.free()
 assert(game.move_unit(rhea,switch) and game.wait_unit(rhea))
 assert(game.complete_site_scene(opener).opened==opener.opens_tile and game.terrain(shutter)=="p")
 assert(game.movement_path(lyra,larder)==[Vector2i(25,12),shutter,Vector2i(25,10),larder])
 assert(lyra.potions==0 and game.move_unit(lyra,larder))
 var guard=game.living("enemy").filter(func(unit):return unit.name=="Larder guard")[0]
 assert(game.can_attack(lyra,guard) and game.forecast(lyra,guard).counter)
 assert(game.wait_unit(lyra))
 var restock=game.site_events_at(larder)[0]
 assert(game.complete_site_scene(restock).resupplied=="Lyra" and lyra.potions==2)
 var copy=Rules.new(edition.content)
 assert(copy.import_code(game.export_code("battle"))=="battle" and copy.terrain(shutter)=="p")
 var engine=edition.content.chapters.find_custom(func(level):return level.place=="The Sun Engine")
 assert(engine>=0 and copy.Outcomes.lines(edition.story,engine,"opening",copy.story_seen).any(func(line):return "the third" in line.text.to_lower()))
 copy.begin_enemy_phase()
 var relief=copy.living("enemy").filter(func(unit):return unit.name=="Outer palace relief")
 assert(relief.size()==1 and copy.pos(relief[0])==Vector2i(4,8) and relief[0].arrival_pause)

func verify_larder_signal(edition):
 var game=Rules.new(edition.content);game.chapter=10
 game.trials.flags.fog=true;game.trials.flags.hard_campaign=true
 game.start_battle()
 var lamp_site=game.info().site_scenes.filter(func(site):return site.id=="scullery_lamp")[0]
 var lamp=game.Winch.point(lamp_site.position)
 var guard=game.living("enemy").filter(func(unit):return unit.name=="Larder guard")[0]
 var guard_tile=game.pos(guard)
 assert(not game.Fog.signal_lit(game,lamp_site) and not game.Fog.known(game,guard_tile))
 var normal=game.enemy_waves.filter(func(wave):return wave.unit.name=="Outer palace relief")[0]
 assert(game.pos(normal.unit)==Vector2i(30,7) and normal.turn==6)
 var scout=game.living("player")[0]
 scout.x=lamp.x;scout.y=lamp.y
 var seen=game.Fog.sight(game)
 assert(not seen.has(guard_tile) and game.wait_unit(scout))
 assert(game.complete_site_scene(lamp_site).lit and game.Fog.known(game,guard_tile))
 assert(game.enemy_waves.filter(func(wave):return wave.unit.name=="Outer palace relief")[0]==normal)
 game.story_seen.append(game.Outcomes.token(9,"vent_crew"))
 game.start_battle()
 assert(game.Fog.signal_lit(game,lamp_site) and game.Fog.known(game,guard_tile))
 var redirected=game.enemy_waves.filter(func(wave):return wave.unit.name=="Outer palace relief")[0]
 assert(game.pos(redirected.unit)==Vector2i(4,8) and redirected.turn==6)
 var restored=Rules.new(edition.content)
 assert(restored.import_code(game.export_code("battle"))=="battle")
 assert(restored.Fog.signal_lit(restored,lamp_site) and restored.Fog.known(restored,guard_tile))
 game.trials.flags.hard_campaign=false
 game.start_battle()
 assert(game.Fog.signal_lit(game,lamp_site) and game.enemy_waves.all(func(wave):return wave.unit.name!="Outer palace relief"))

func verify_reflector(draft):
 var imported=Draft.new()
 assert(imported.decode(draft.encode()).is_empty() and imported.playtest_problem().is_empty())
 var edition=imported.compile()
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"crown_reflector",58151))
 var control=Vector2i(7,10)
 var moat=Vector2i(11,12)
 var gate=Vector2i(12,4)
 var rhea=game.at(control)
 var lamp=game.Fog.reflector_control(game,rhea)
 assert(lamp.id=="garden_reflector" and game.Fog.signal_lit(game,lamp))
 assert(game.Fog.known(game,moat) and not game.Fog.known(game,gate))
 var snapshot=game.save_data("battle").duplicate(true)
 var change=game.Fog.reflector_preview(game,lamp)
 assert(gate in change.lit and moat in change.shadow and game.save_data("battle")==snapshot)
 var invalid=snapshot.duplicate(true)
 invalid.story_seen.erase(game.site_scene_token(lamp))
 invalid.story_seen.append(game.Fog.turned_token(game.chapter,lamp))
 assert(not game.valid_save(invalid))
 game.trials.flags.fog=false
 assert(game.Fog.swing_reflector(game,rhea).is_empty() and not rhea.acted)
 game.trials.flags.fog=true
 assert(game.Fog.swing_reflector(game,rhea)==lamp and rhea.acted)
 assert(game.Fog.known(game,gate) and not game.Fog.known(game,moat))
 assert(game.Fog.swing_reflector(game,rhea).is_empty())
 assert(game.import_code(game.export_code("battle"))=="battle" and game.Fog.turned(game,lamp))
 var scenery=Scenery.new();scenery.batching_enabled=false
 var field=Node3D.new();root.add_child(field);scenery.landscape(field,game)
 var head=field.get_node("ShutterLamp/SignalLantern")
 assert(is_equal_approx(head.rotation.y,atan2(4.0,-6.0)))
 field.free()
 assert(game.rewind.use(game) and not game.Fog.turned(game,lamp) and game.Fog.known(game,moat))
 assert(game.Fog.swing_reflector(game,game.at(control))==lamp)
 game.next_player_turn()
 assert(game.Fog.swing_reflector(game,game.at(control))==lamp)
 assert(game.Fog.known(game,moat) and not game.Fog.known(game,gate))
 game.story_seen.erase(game.Outcomes.token(9,"quench_workers"))
 game.start_battle()
 assert(not game.Fog.signal_lit(game,lamp) and not game.Fog.turned(game,lamp))
 rhea=game.living("player").filter(func(unit):return unit.id=="rhea")[0]
 rhea.x=control.x;rhea.y=control.y
 assert(game.Fog.swing_reflector(game,rhea).is_empty() and not rhea.acted)
 assert(game.wait_unit(rhea) and game.complete_site_scene(lamp).lit)
 assert(game.Fog.known(game,moat) and not game.Fog.known(game,gate))
 print("PASS: the Crown reflector previews light and fog accurately, opens manually or from the rescued workers, and survives transfer, recall and a return turn")
