extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Scenery=preload("res://scripts/scenery.gd")
const Surface=preload("res://scripts/map_surface.gd")
const Fixtures=preload("res://scripts/engine_anchor_fixture.gd")

func _initialize():call_deferred("run")

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty(),draft.playtest_problem())
 var edition=draft.compile()
 var stock=Rules.new()
 assert(Debug.start(stock,"sun_ring_drainage",Rules.DEFAULT_COMBAT_SEED) and stock.chapter==11)
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"sun_ring_drainage",Rules.DEFAULT_COMBAT_SEED) and game.chapter==12)
 assert(game.board_size()==Vector2i(36,25) and game.objective_position()==Vector2i(12,4) and game.info().objective=="boss")
 var initial=game.save_data("battle").duplicate(true)
 assert(game.enemy_waves.size()==1 and game.turn==4 and game.valid_save(initial))
 var site=game.available_site_scenes()[0]
 assert(site.id=="drainage_signal" and site.stop_reserve=="Anchor detail")

 var oren=game.living("player").filter(func(unit):return unit.id=="oren")[0]
 var lane=[Vector2i(6,12),Vector2i(7,12),Vector2i(8,12),Vector2i(9,12),Vector2i(10,12)]
 assert(game.movement_path(oren,lane[-1])==lane)
 for tile in lane.slice(1):
  assert(game.terrain(tile)=="=" and game.terrain(tile+Vector2i.UP)=="~")
  assert(Surface.height_at(game,tile)==Surface.BRIDGE_HEIGHT)
 var scenery=Scenery.new();scenery.batching_enabled=false
 var world=Node3D.new();root.add_child(world);scenery.landscape(world,game)
 var decks=world.get_children().filter(func(node):
  return node is Node3D and node.has_node("BridgePlank") and node.position.z==12)
 assert(decks.size()==4 and world.has_node("SunEngineVault"))
 assert(world.has_node("BakehouseStair") and world.has_node("SunEngineBoilerYard"))

 var rhea=game.living("player").filter(func(unit):return unit.id=="rhea")[0]
 var rng=game.rng.state
 assert(game.move_unit(rhea,Vector2i(5,11)) and game.wait_unit(rhea))
 assert(game.pending_site_scenes().has(site))
 assert(game.complete_site_scene(site).intercepted=="Anchor detail")
 assert(game.enemy_waves.is_empty() and not game.available_site_scenes().has(site))
 assert(game.rng.state==rng)
 var resumed=Rules.new(edition.content)
 assert(resumed.import_code(game.export_code("battle"))=="battle")
 assert(resumed.enemy_waves.is_empty() and resumed.site_scene_token(site) in resumed.story_seen)
 assert("anchor crew" in game.Outcomes.lines(edition.story,12,"closing",resumed.story_seen)[-1].text)

 assert(game.restore_save(initial)=="battle")
 game.begin_enemy_phase()
 var detail=game.at(Vector2i(11,12))
 assert(detail!=null and detail.name=="Anchor detail" and not detail.acted)
 assert(game.enemy_waves.is_empty() and not game.available_site_scenes().has(site))
 assert(game.Outcomes.lines(edition.story,12,"closing",game.story_seen).all(func(line):return "anchor crew" not in line.text))
 world.queue_free();await process_frame
 verify_stairs({})
 verify_stairs(edition.content)
 verify_steam(edition)
 verify_anchors(edition)
 print("PASS: wider Sun Engine in both campaigns, original signal recall, larder bridge, independent steam option, nonlethal losses, turned bleeder and save recovery")
 quit()

func verify_stairs(content):
 var game=Rules.new(content)
 assert(Debug.start(game,"sun_two_stairs",472019))
 var camp=game.export_code("camp")
 var routes=game.forward_approaches(game.info(),game.story_seen)
 assert(routes.size()==2 and game.valid_save(game.save_data("camp")))
 for route in routes:
  assert(game.import_code(camp)=="camp")
  game.forward_deployment=true
  game.forward_approach_token=route.token
  game.start_battle()
  var vael=game.at(game.objective_position())
  assert(game.Anchors.bonus(game,vael)==6 and game.Flood.due_phase(game)==5)
  assert(game.terrain(Vector2i(25,17))=="=")
  var boiler=game.ReserveOrders.diverted_approaches(game)[Vector2i(27,21)]
  assert(boiler.turn==7 and boiler.unit.name=="Boiler relief")
  assert("Without the larder guard’s pass" in game.info().hard_brief)
  if route.name=="Bakehouse stair":
   var noor=game.at(Vector2i(9,1))
   assert(noor.id=="noor" and game.move_unit(noor,Vector2i(10,1)))
   assert(game.Anchors.release(game,noor).id=="gallery_anchor")
   assert(game.Anchors.bonus(game,vael)==3 and game.enemy_waves.size()==2)
  else:
   var rhea=game.at(Vector2i(5,12))
   var bell=game.site_events_at(Vector2i(5,11))[0]
   assert(rhea.id=="rhea" and game.move_unit(rhea,Vector2i(5,11)))
   assert(game.site_action_label(bell)=="Sound evacuation" and game.wait_unit(rhea))
   assert(game.complete_site_scene(bell).intercepted=="Anchor detail")
   assert(game.Anchors.bonus(game,vael)==6 and game.enemy_waves.size()==1)
  var copy=Rules.new(content)
  assert(copy.import_code(game.export_code("battle"))=="battle")
  assert(copy.enemy_waves.size()==game.enemy_waves.size() and copy.Anchors.state(copy)==game.Anchors.state(game))
  assert(copy.rewind.use(copy) and copy.enemy_waves.size()==2 and copy.Anchors.state(copy).live==2)
 print("PASS: both Sun Engine stairs, their opening actions, the independent bridge and relief, imports and Phase Recall")

func verify_anchors(edition):
 var stock=Rules.new()
 assert(Debug.start(stock,"sun_engine_anchors",472019) and stock.chapter==11)
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"sun_engine_anchors",472019) and game.chapter==12)
 var boss=game.living("enemy")[0]
 var ordinary=game.living("enemy")[1]
 var lyra=game.living("player").filter(func(unit):return unit.id=="lyra")[0]
 var rhea=game.living("player").filter(func(unit):return unit.id=="rhea")[0]
 var oren=game.living("player").filter(func(unit):return unit.id=="oren")[0]
 var before=game.attack_power(boss)
 var return_hit=game.forecast(boss,lyra).damage
 var plain=game.attack_power(ordinary)
 var seed_before=game.rng.state
 assert(game.Anchors.state(game)=={"total":3,"live":3})
 assert(game.Anchors.control(game,lyra).is_empty())
 var map=Node3D.new();root.add_child(map)
 var scenery=Scenery.new()
 scenery.sun_engine(map,Vector3.ZERO)
 Fixtures.refresh(scenery,map,game)
 var ring=map.get_node("EngineAnchors/gallery_anchor")
 var core=map.get_node("SunEngineChamber/ClockworkOrbit")
 var before_light: float=core.conduit_light.emission_energy_multiplier
 assert(ring.get_node("LiveFeed").visible)

 game.rewind.begin_phase(game)
 var gallery=game.Anchors.release(game,rhea)
 assert(gallery.id=="gallery_anchor" and rhea.acted and game.Anchors.release(game,rhea).is_empty())
 assert(game.attack_power(boss)==before-3 and game.forecast(boss,lyra).damage==return_hit-3)
 Fixtures.refresh(scenery,map,game)
 assert(ring.get_node("ReleasedFeed").visible and not ring.get_node("LiveFeed").visible)
 assert(is_equal_approx(core.feed_ratio,2.0/3.0) and core.conduit_light.emission_energy_multiplier<before_light)
 assert(is_equal_approx(scenery.combat_context(game,lyra,boss).engine_feed,2.0/3.0))
 assert(game.rewind.use(game) and not game.Anchors.released(game,gallery))
 rhea=game.living("player").filter(func(unit):return unit.id=="rhea")[0]
 oren=game.living("player").filter(func(unit):return unit.id=="oren")[0]
 assert(game.Anchors.release(game,rhea).id=="gallery_anchor")
 assert(game.Anchors.release(game,oren).id=="condenser_anchor")
 assert(game.attack_power(game.living("enemy")[0])==before-6)
 assert(game.attack_power(game.living("enemy")[1])==plain and game.rng.state==seed_before)
 var loaded=Rules.new(edition.content)
 assert(loaded.import_code(game.export_code("battle"))=="battle" and loaded.Anchors.state(loaded).live==1)
 loaded.start_battle()
 assert(loaded.Anchors.state(loaded).live==3)
 map.free()

 var reddeep=Rules.new(edition.content)
 Draft.prepare_playtest(reddeep,edition.settings,9,7318,0)
 reddeep.trials.flags.engine_anchors=true;reddeep.start_battle()
 var carrier=reddeep.living("player")[0]
 carrier.x=15;carrier.y=11
 assert(reddeep.Anchors.release(reddeep,carrier).id=="furnace_anchor")
 for enemy in reddeep.living("enemy"):enemy.hp=0
 reddeep.enemy_waves.clear()
 assert(reddeep.result()=="victory" and reddeep.finish_chapter())
 reddeep.advance_chapter();reddeep.advance_chapter()
 assert(reddeep.info().place=="The Sun Engine" and reddeep.Anchors.state(reddeep).live==2)
 var opening=reddeep.Outcomes.lines(edition.story,reddeep.chapter,"opening",reddeep.story_seen)
 assert(opening[-1].text.contains("only two bright needles"))
 var resumed=Rules.new(edition.content)
 assert(resumed.import_code(reddeep.export_code("camp"))=="camp")
 resumed.start_battle()
 assert(resumed.Anchors.state(resumed).live==2)
 resumed.trials.flags.engine_anchors=false
 assert(resumed.Anchors.bonus(resumed,resumed.living("enemy")[0])==0)
 print("PASS: three anchors link the furnace and final chamber, alter the real forecast, persist across saves, rewind, and reset only local releases on redeployment")

func verify_steam(edition):
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"sun_service_steam",472019))
 var initial=game.save_data("battle").duplicate(true)
 var vent=Vector2i(26,17)
 var bridge=Vector2i(25,17)
 var journal=game.Outcomes.token(10,"night_larder")
 var oren=game.living("player").filter(func(unit):return unit.id=="oren")[0]
 var rhea=game.living("player").filter(func(unit):return unit.id=="rhea")[0]
 var foe=game.living("enemy").filter(func(unit):return unit.name=="Boiler sentinel")[0]
 assert(game.Flood.imminent(game) and game.Flood.forecast(game)=="Steam discharge after this enemy phase")
 assert(game.Flood.damage({"hp":4},game.info().flood)==3)
 assert(game.Flood.damage({"hp":10,"airborne":true},game.info().flood)==0)
 assert(game.Flood.damage({"hp":10,"carried_by":"lyra"},game.info().flood)==0)
 game.trials.flags.steam_vents=false
 game.trials.flags.flood_surges=true
 assert(not game.Flood.active(game),"The water option never enables steam")
 game.trials.flags.steam_vents=true
 game.trials.flags.flood_surges=false
 game.story_seen.erase(journal)
 assert(game.terrain(bridge)=="~" and game.movement_path(oren,vent).is_empty())
 game.story_seen.append(journal)
 assert(game.terrain(bridge)=="=" and game.movement_path(oren,vent)==[Vector2i(24,17),bridge,vent])
 var scenery=Scenery.new();scenery.batching_enabled=false
 var field=Node3D.new();root.add_child(field);scenery.landscape(field,game)
 var context=scenery.combat_context(game,rhea,foe)
 assert(context.engine_boilers and context.environment=="engine")
 var yard=Node3D.new();root.add_child(yard)
 scenery.battle_landscape(yard,Vector3.ZERO,context)
 assert(yard.has_node("SunEngineLowerGalleries") and yard.has_node("SunEngineUpperGallery"))
 assert(yard.find_children("BoilerShell*","MeshInstance3D",true,false).size()==3)
 assert(not yard.has_node("SunEngineChamber"),"The distant service ring shows its boilers.")
 yard.free()
 var handle=field.get_node("BleederWheel/BleederHandle")
 assert(field.find_children("SteamGrate*","MeshInstance3D",false,false).size()==7)
 assert(is_equal_approx(handle.rotation.z,.20))
 var wheel=game.site_events_at(vent)[0]
 assert(wheel.id=="bleeder_wheel")
 assert(game.move_unit(oren,vent) and game.wait_unit(oren) and game.complete_site_scene(wheel).diverted)
 assert(not game.Flood.active(game))
 scenery.refresh_bleeder(field,game)
 assert(handle.rotation.z>1.0)
 var saved=Rules.new(edition.content)
 assert(saved.import_code(game.export_code("battle"))=="battle" and not saved.Flood.active(saved))
 var protected_hp=rhea.hp
 game.begin_enemy_phase();game.next_player_turn()
 assert(game.last_surge.is_empty() and rhea.hp==protected_hp)

 assert(game.restore_save(initial)=="battle")
 rhea=game.living("player").filter(func(unit):return unit.id=="rhea")[0]
 foe=game.living("enemy").filter(func(unit):return unit.name=="Boiler sentinel")[0]
 var sentinel_hp=foe.hp
 game.begin_enemy_phase();game.next_player_turn()
 assert(game.last_surge.losses=={rhea.id:7,foe.id:7})
 assert(rhea.hp==protected_hp-7 and foe.hp==sentinel_hp-7)
 assert(game.Flood.next_surge(game.info().flood,game.turn)==8)
 game.begin_enemy_phase()
 assert(game.living("enemy").any(func(unit):return unit.name=="Boiler relief"))
 field.free()
