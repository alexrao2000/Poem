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
 verify_steam(edition)
 print("PASS: wider Sun Engine in both campaigns, original signal recall, larder bridge, independent steam option, nonlethal losses, turned bleeder and save recovery")
 quit()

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
