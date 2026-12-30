extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Scenery=preload("res://scripts/scenery.gd")
const Surface=preload("res://scripts/map_surface.gd")
const WindbreakFixture=preload("res://scripts/windbreak_fixture.gd")

func _initialize():call_deferred("run")

func unit(game,id: String) -> Dictionary:
 return game.units.filter(func(member):return member.id==id)[0]

func water_phase(material: ShaderMaterial,point: Vector2) -> Vector2:
 var flow: Vector2=material.get_shader_parameter("flow_direction")
 var scale: Vector2=material.get_shader_parameter("wave_scale")
 var shift=material.get_shader_parameter("sample_shift")
 if shift is Vector2:point+=shift
 return Vector2(point.dot(Vector2(flow.y,-flow.x)),point.dot(flow))*scale

func check_split_docks(game,scenery):
 var west={"x":18,"y":10};var east={"x":21,"y":10}
 var campaign=game.save_data("battle").duplicate(true)
 for actors in [[west,east],[east,west]]:
  assert(scenery.combat_context(game,actors[0],actors[1]).split_pier)
  assert(scenery.combat_context(game,actors[0],actors[1],-1).split_pier)
 var stage=Node3D.new();root.add_child(stage)
 var center=Vector3(35,0,0)
 scenery.battle_landscape(stage,center,scenery.combat_context(game,west,east))
 var channel=stage.get_node("HarborChannel")
 var water=stage.get_node("ArenaWater")
 assert(is_equal_approx(water.position.y,-.24))
 var arrow_deck: Callable=stage.get_meta("arena_arrow_deck")
 assert(stage.get_meta("arrow_landing_y")==center.y and not stage.has_meta("arena_soft_ground"))
 assert(not arrow_deck.call(center) and not arrow_deck.call(center+Vector3(4,0,2.50)))
 for side in [-1,1]:
  assert(arrow_deck.call(center+Vector3(side*5.5,0,0)))
  assert(not arrow_deck.call(center+Vector3(side*12.2,0,0)))
 var map_water=scenery.water_material("harbor_mist" if scenery.has_harbor_mist(game) else "harbor")
 var arena_center=Vector2(center.x,center.z)
 for line in [[west,east],[{"x":17,"y":7},{"x":17,"y":10}]]:
  for direction in [-1.0,1.0]:
   var context=scenery.combat_context(game,line[0],line[1],direction)
   var paint=scenery.harbor_arena_water(context,center)
   var axis: Vector2=context.harbor_water_axis
   var across=Vector2(-axis.y,axis.x)
   assert(paint!=map_water and paint.shader==map_water.shader)
   for local in [Vector2.ZERO,Vector2(-3.5,1.7),Vector2(3.1,-2.0)]:
    var marked: Vector2=context.harbor_water_center+axis*local.x+across*local.y
    assert(water_phase(paint,arena_center+local).distance_to(water_phase(map_water,marked))<.00002)
 for side in [-1,1]:
  var pier=channel.get_node("LeftPier" if side<0 else "RightPier")
  var boards=pier.find_children("ArenaDeck*","MeshInstance3D",true,false)
  var flooring=AABB()
  var first=true
  for board in boards:
   var envelope=board.global_transform*board.mesh.get_aabb()
   assert(side*(envelope.get_center().x-center.x)>1.1)
   flooring=envelope if first else flooring.merge(envelope)
   first=false
  for spacing in [2.0,2.5,3.65,4.47]:
   assert(flooring.grow(.001).has_point(center+Vector3(side*spacing,0,0)))
  assert(pier.has_node("DockEndBeam") and pier.has_node("DockEndPile"))
 assert(not scenery.combat_context(game,{"x":16,"y":10},west).split_pier)
 assert(game.save_data("battle")==campaign)
 for child in stage.get_children():child.free()
 scenery.battle_landscape(stage,center,{"environment":"village","terrain":"p"})
 assert(not stage.has_meta("arena_arrow_deck"))
 stage.free()

func check_sling_bridge(game,story: Dictionary,scenery):
 assert(Debug.start(game,"harbor_sling_bridge",Rules.DEFAULT_COMBAT_SEED))
 var pending=game.save_data("battle").duplicate(true)
 var token=game.Outcomes.token(4,"freight_orders")
 var gap=Vector2i(20,10);var landing=Vector2i(23,10)
 var nell=unit(game,"nell");var dax=unit(game,"dax")
 assert(game.terrain(gap)=="=" and gap in game.movement_path(nell,landing))
 assert(game.Outcomes.lines(story,5,"opening",game.story_seen).any(func(line):return "sling bridge" in line.text))
 game.story_seen.erase(token)
 assert(game.terrain(gap)=="~" and game.movement_path(nell,landing).is_empty())
 check_split_docks(game,scenery)
 var upper=unit(game,"lyra").duplicate(true);upper.x=23;upper.y=4
 assert(not game.movement_path(upper,Vector2i(24,7)).is_empty(),"The east pier stays connected through the warehouse road")
 game.story_seen.append(token)
 var closed=scenery.combat_context(game,{"x":18,"y":10},{"x":21,"y":10})
 assert(not closed.split_pier,"The earned sling bridge fills the gap in the combat arena as well")
 var joined=Node3D.new();root.add_child(joined);scenery.battle_landscape(joined,Vector3(35,0,0),closed)
 assert(not joined.has_node("HarborChannel") and joined.find_children("ArenaDeck*","MeshInstance3D",false,false).size()==42)
 var joined_landing: Callable=joined.get_meta("arena_arrow_deck")
 assert(joined_landing.call(Vector3(35,0,0)) and not joined_landing.call(Vector3(35,0,2.5)))
 joined.free()
 var world=Node3D.new();root.add_child(world);scenery.landscape(world,game)
 assert(world.has_node("HarborPier_20_10") and Surface.height_at(game,gap)==Surface.BRIDGE_HEIGHT)
 var freight=world.get_node("BondedFreightBarrels")
 assert(freight.get_global_position().distance_to(Vector3(24,0,16))<.8)
 for mesh in freight.find_children("*","MeshInstance3D",true,false):
  var envelope=mesh.global_transform*mesh.mesh.get_aabb()
  assert(not envelope.intersects_segment(Vector3(24,0,16),Vector3(24,2,16)),"The marked barrels stay off the site’s standing position")
 assert(game.move_unit(nell,landing))
 assert(game.move_unit(dax,Vector2i(24,16)))
 var watch=game.living("enemy").filter(func(enemy):return enemy.name=="Cooperage watch")[0]
 assert(game.can_attack(watch,dax),"The watch covers the barrels from two tiles away")
 var context=scenery.combat_context(game,dax,watch)
 assert(context.landmarks.any(func(item):return item.kind=="freight_barrels"))
 var stage=Node3D.new();root.add_child(stage);scenery.battle_landscape(stage,Vector3(35,0,0),context)
 assert(stage.find_child("BondedFreightBarrels",true,false)!=null)
 assert(game.wait_unit(dax))
 var bonded=game.pending_site_scenes()[0]
 assert(bonded.id=="bonded_freight" and game.complete_site_scene(bonded).resupplied=="Dax" and dax.potions==2)
 assert(game.Outcomes.lines(story,6,"opening",game.story_seen).any(func(line):return "harbor flour" in line.text))
 assert(not game.Outcomes.lines(story,6,"opening",[]).any(func(line):return "harbor flour" in line.text))
 var restored=Rules.new(game.content)
 assert(restored.import_code(game.export_code("battle"))=="battle")
 assert(restored.terrain(gap)=="=" and unit(restored,"dax").potions==2 and game.site_scene_token(bonded) in restored.story_seen)
 assert(game.restore_save(pending)=="battle")
 game.begin_enemy_phase()
 assert(game.living("enemy").any(func(enemy):return enemy.name=="Eastern firewatch" and game.pos(enemy)==Vector2i(27,7)))
 stage.queue_free();world.queue_free()

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty(),draft.playtest_problem())
 var edition=draft.compile()
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"outer_harbor_coffer",Rules.DEFAULT_COMBAT_SEED))
 assert(game.board_size()==Vector2i(36,23) and game.valid_save(game.save_data("battle")))
 assert(game.living("enemy").size()==11 and game.info().objective=="rout")
 var nell=unit(game,"nell")
 var sera=unit(game,"sera")
 var watch=unit(game,"enemy_7")
 var site=game.Treasure.unopened(game)[0]
 assert(site.id=="outer_pier_coffer" and game.Treasure.held_keys(game,watch)==[site])
 assert(game.distance(sera,watch)==3 and game.can_attack(watch,sera) and not game.can_attack(sera,watch))
 assert(game.movement_path(sera,Vector2i(17,10))==[Vector2i(15,10),Vector2i(16,10),Vector2i(17,10)])
 assert(game.Treasure.can_open(game,nell,site) and "key" in game.Treasure.commands(game,nell,watch))

 var initial=game.save_data("battle").duplicate(true)
 var rng=game.rng.state
 var scenery=Scenery.new();scenery.batching_enabled=false
 var world=Node3D.new();root.add_child(world);scenery.landscape(world,game)
 verify_offshore_seams(world,game)
 game.Treasure.fixtures(scenery,world,game,func(tile):return Surface.height_at(game,tile))
 for coordinates in [Vector2i(4,10),Vector2i(8,10),Vector2i(12,10),Vector2i(17,10)]:
  var joint=world.get_node("HarborPier_%d_%d"%[coordinates.x,coordinates.y])
  assert(is_zero_approx(joint.rotation.y))
  assert(joint.find_children("BridgeRail_*","MeshInstance3D",false,false).is_empty())
 var span=world.get_node("HarborPier_11_10")
 var pier=world.get_node("HarborPier_12_8")
 assert(span.find_children("BridgeRail_*","MeshInstance3D",false,false).size()==2)
 assert(is_equal_approx(pier.rotation.y,PI*.5))
 var crane=world.get_node("HarborCargoCrane")
 var base=crane.get_node("HoistFooting")
 var base_bounds=base.global_transform*base.mesh.get_aabb()
 assert(not base_bounds.intersects_segment(Vector3(15,0,8),Vector3(15,2,8)))
 assert(crane.has_node("WinchDrum") and crane.has_node("StoneCounterweight") and crane.has_node("CargoHookPoint"))
 assert(crane.find_children("TackleLine*","MeshInstance3D",false,false).size()==2)
 assert(world.get_node("FieldChest_outer_pier_coffer/Lid").rotation.x==0.0)
 var context=scenery.combat_context(game,nell,watch)
 assert(context.landmarks.any(func(item):return item.kind=="crane"))
 var arena=Node3D.new();root.add_child(arena);scenery.battle_landscape(arena,Vector3(35,0,0),context)
 var arena_crane=arena.find_child("HarborCargoCrane",true,false)
 assert(arena_crane!=null and arena_crane.get_node("LiftingBoom").mesh==crane.get_node("LiftingBoom").mesh)
 assert(arena_crane.find_children("LandingPile*","MeshInstance3D",false,false).size()==8)
 assert(arena_crane.find_children("LandingPlank*","MeshInstance3D",false,false).size()==8)
 assert(context.harbor_estuary and arena.has_node("GlassHarborEstuary"))
 var estuary=arena.get_node("GlassHarborEstuary")
 assert(estuary.material_override.get_shader_parameter("skyline")==preload("res://assets/art/glass-harbor-estuary.webp"))
 assert(arena.has_node("ArenaWater") and not world.has_node("GlassHarborEstuary"))

 assert(game.Treasure.open_chest(game,nell,site) and nell.acted)
 var reopened=Node3D.new();world.add_child(reopened)
 game.Treasure.fixtures(scenery,reopened,game,func(tile):return Surface.height_at(game,tile))
 assert(reopened.get_node("FieldChest_outer_pier_coffer/Lid").rotation.x < -1.0)
 assert(game.Treasure.bonus_ingots(game)==1 and game.Treasure.held_keys(game,watch).is_empty())
 assert(game.Outcomes.lines(edition.story,5,"closing",game.story_seen)[-1].speaker=="dax")
 var saved=Rules.new(edition.content)
 assert(saved.import_code(game.export_code("battle"))=="battle" and saved.rng.state==rng and saved.Treasure.bonus_ingots(saved)==1)

 assert(game.restore_save(initial)=="battle")
 nell=unit(game,"nell");watch=unit(game,"enemy_7")
 var lyra=unit(game,"lyra")
 assert(game.move_unit(lyra,Vector2i(16,7)))
 assert(not game.Treasure.can_open(game,lyra,site))
 assert(game.Treasure.steal(game,nell,watch,"key") and game.Treasure.open_chest(game,lyra,site))
 assert(game.Treasure.bonus_ingots(game)==1 and game.rng.state==rng)
 assert(game.restore_save(initial)=="battle")
 game.trials.flags.treasure=false
 assert(game.Treasure.unopened(game).is_empty() and game.result()=="")
 check_sling_bridge(game,edition.story,scenery)
 check_quay_lamps(game,scenery)
 check_breakwater(game,edition.story,scenery)
 check_crosswinds(edition.content,scenery)
 await check_windbreak(edition.content,scenery)
 world.queue_free();arena.queue_free();await process_frame
 print("PASS: six Glass Harbor piers with an orders-dependent sling bridge and a permanent northern route, marked freight in the map and arena, phase-five firewatch, tonic resupply and Windscar dialogue, plus both original coffer routes and exact portable saves")
 quit()

func check_crosswinds(content: Dictionary,scenery):
 var game=Rules.new(content)
 assert(Debug.start(game,"harbor_crosswinds",Rules.DEFAULT_COMBAT_SEED))
 var bram=unit(game,"bram")
 var inlet=Vector2i(5,8);var shelter=Vector2i(4,6)
 assert(bram.airborne and game.turn==2 and game.Crosswinds.active(game))
 assert(game.travel_cost(bram,game.terrain(inlet),inlet)==2)
 var grounded=bram.duplicate(true);grounded.airborne=false
 assert(game.travel_cost(grounded,game.terrain(inlet),inlet)==0)
 var enemy=bram.duplicate(true);enemy.team="enemy"
 assert(game.travel_cost(enemy,game.terrain(inlet),inlet)==2)
 assert(game.reachable(bram,null,6).has(shelter) and not game.reachable(bram,null,6).has(inlet))
 var sheltered=game.movement_path(bram,shelter)
 assert(game.path_cost(bram,sheltered)==3 and sheltered[1]==Vector2i(4,4))
 assert(game.Canto.free_destinations(game,bram,6).has(shelter) and not game.Canto.free_destinations(game,bram,6).has(inlet))
 var staged=Rules.new(content)
 assert(staged.import_code(game.export_code("battle"))=="battle" and staged.Crosswinds.active(staged))
 assert(staged.move_unit(unit(staged,"bram"),shelter) and staged.rewind.use(staged))
 assert(staged.Crosswinds.active(staged) and staged.pos(unit(staged,"bram"))==Vector2i(5,4))
 staged.turn=1
 assert(not staged.Crosswinds.active(staged) and staged.Crosswinds.headline(staged)=="Crosswinds on turn 2")
 assert(staged.reachable(unit(staged,"bram"),null,6)[inlet]==4)
 staged.turn=4
 assert(not staged.Crosswinds.active(staged) and staged.Crosswinds.visible_tiles(staged).is_empty())
 staged.turn=2
 staged.trials.flags.fog=true;staged.info().fog_range=1
 var visible=staged.Crosswinds.visible_tiles(staged)
 assert(Vector2i(5,5) in visible and inlet not in visible)
 staged.trials.flags.crosswinds=false
 assert(not staged.Crosswinds.active(staged) and staged.Crosswinds.visible_tiles(staged).is_empty())
 var draft=Draft.new();draft.load_roads_between_template()
 var edited=draft.data.chapters[5].level
 assert(game.Crosswinds.area(edited.crosswinds)==Rect2i(5,5,3,4))
 edited.crosswinds.area=[6,5,4,4]
 var imported=Draft.new()
 assert(imported.decode(draft.encode()).is_empty())
 assert(game.Crosswinds.area(imported.compile().content.chapters[5].crosswinds)==Rect2i(6,5,4,4))
 edited.crosswinds.area=[30,5,7,4]
 assert(draft.map_structure_problem(edited).contains("crosswind area"))
 assert(draft.playtest_readiness(5)[0].contains("crosswind area"))
 draft.resize_map(edited,Vector2i(33,20))
 assert(game.Crosswinds.area(edited.crosswinds)==Rect2i(30,5,3,4))
 print("PASS: Glass Harbor crosswinds change flight reach and Canto for both sides, preserve Phase Recall, hide unseen gusts, and round trip through campaign authoring")
 check_crosswind_arena(game,scenery)

func check_windbreak(content: Dictionary,scenery):
 var game=Rules.new(content)
 assert(Debug.start(game,"harbor_crosswinds",Rules.DEFAULT_COMBAT_SEED))
 var site=game.site_events_at(Vector2i(4,6))[0]
 var vela=unit(game,"vela");var bram=unit(game,"bram")
 var world=Node3D.new();root.add_child(world)
 var height=func(tile):return Surface.height_at(game,tile)
 WindbreakFixture.build(scenery,world,game,height)
 var fixture=world.get_node("WindbreakFixture")
 assert(fixture.point==Vector2i(4,6) and fixture.canvas.scale.y<.08)
 assert(is_equal_approx(fixture.position.y,height.call(fixture.point)))
 game.trials.flags.fog=true;fixture.refresh_sight(game,{})
 assert(not fixture.visible)
 fixture.refresh_sight(game,{fixture.point:true});assert(fixture.visible)
 game.trials.flags.fog=false
 var flight={"x":5,"y":8};var scout={"x":4,"y":7}
 var context=scenery.combat_context(game,flight,scout)
 assert(context.has("windbreak") and not context.windbreak.raised)
 var reverse=scenery.combat_context(game,flight,scout,-1.0)
 assert(is_equal_approx(context.windbreak.x,-reverse.windbreak.x))
 assert(not scenery.combat_context(game,{"x":21,"y":10},{"x":18,"y":10}).has("windbreak"))
 game.trials.flags.crosswinds=false
 assert(not scenery.combat_context(game,flight,scout).has("windbreak"))
 game.trials.flags.crosswinds=true
 assert(site.id=="salt_pier_windbreak" and game.Crosswinds.active(game))
 assert(not game.reachable(bram).has(Vector2i(5,8)))
 assert(game.move_unit(vela,Vector2i(4,6)) and game.wait_unit(vela))
 assert(game.site_scene_lines(site)[1].speaker=="vela")
 assert(game.complete_site_scene(site).sheltered_crosswind)
 assert(not game.Crosswinds.active(game) and game.reachable(bram)[Vector2i(5,8)]==4 and not bram.acted)
 var rise=fixture.raise_canvas()
 await create_timer(.19).timeout
 assert(rise.is_running() and fixture.canvas.scale.y>.045 and fixture.canvas.scale.y<1.0)
 await rise.finished
 assert(is_equal_approx(fixture.canvas.scale.y,1.0) and fixture.roller.position.y>.65)
 var stage=Node3D.new();root.add_child(stage)
 context=scenery.combat_context(game,flight,scout)
 assert(context.windbreak.raised and not context.has("crosswind"))
 var center=Vector3(35,0,0)
 scenery.battle_landscape(stage,center,context)
 var arena_fixture=stage.get_node("WindbreakFixture")
 assert(is_equal_approx(arena_fixture.canvas.scale.y,1.0))
 var deck: Callable=stage.get_meta("arena_arrow_deck")
 assert(deck.call(arena_fixture.global_position))
 fixture.canvas.seek_phase(4.7)
 scenery.transfer_environment_motion(world,stage,"harbor")
 assert(is_equal_approx(arena_fixture.canvas.phase,fixture.canvas.phase))
 stage.free()
 fixture.free()
 var restored=Rules.new(content)
 assert(restored.import_code(game.export_code("battle"))=="battle")
 assert(restored.site_scene_seen(site) and restored.Crosswinds.visible_tiles(restored).is_empty())
 WindbreakFixture.build(scenery,world,restored,height)
 assert(is_equal_approx(world.get_node("WindbreakFixture").canvas.scale.y,1.0))
 world.get_node("WindbreakFixture").free()
 assert(restored.rewind.use(restored) and restored.Crosswinds.active(restored) and not restored.site_scene_seen(site))
 WindbreakFixture.build(scenery,world,restored,height)
 assert(world.get_node("WindbreakFixture").canvas.scale.y<.08)
 world.free()
 game.start_battle()
 assert(not game.site_scene_seen(site) and site in game.available_site_scenes())
 var draft=Draft.new();draft.load_roads_between_template()
 var level=draft.data.chapters[5].level
 assert(draft.decode(draft.encode()).is_empty())
 level=draft.data.chapters[5].level
 assert(level.crosswinds.windbreak==site.id)
 level.crosswinds.windbreak="bonded_quay_lamp"
 assert(draft.playtest_readiness(5)[0].contains("regular tile dialogue"))
 level.crosswinds.windbreak=site.id
 var edited=level.site_scenes.filter(func(scene):return scene.id==site.id)[0]
 edited.position=[5,8]
 assert(draft.playtest_readiness(5)[0].contains("deployment area on foot"))
 print("PASS: Vela raises the windbreak, opens the air route immediately, preserves the result on import, and restores gusts on recall or retry")

func check_crosswind_arena(game,scenery):
 var pair=[{"x":5,"y":5},{"x":4,"y":7}]
 var before=game.save_data("battle").duplicate(true)
 var world=Node3D.new();root.add_child(world);scenery.landscape(world,game)
 var sky=world.get_node("AmbientDrift");sky.seek_elapsed(5.0)
 var context=scenery.combat_context(game,pair[0],pair[1])
 assert(context.has("crosswind") and is_equal_approx(context.crosswind.length(),scenery.CROSSWIND_DIRECTION.length()))
 var reverse=scenery.combat_context(game,pair[0],pair[1],-1)
 assert(reverse.crosswind.is_equal_approx(-context.crosswind))
 var inland=scenery.combat_context(game,{"x":4,"y":5},{"x":4,"y":7})
 assert(not inland.has("crosswind"))
 var stage=Node3D.new();root.add_child(stage)
 scenery.battle_landscape(stage,Vector3.ZERO,context)
 var gust=stage.get_node("CrosswindDrift")
 assert(gust.crosswind and gust.cloud.multimesh.instance_count==24)
 assert(stage.get_node("AmbientDrift").kind==sky.kind)
 scenery.transfer_environment_motion(world,stage,"harbor")
 assert(is_equal_approx(gust.elapsed,sky.elapsed) and gust.wind_direction.is_equal_approx(context.crosswind.normalized()))
 var particle=gust.states[0]
 var displacement=gust.particle_position(particle,.7)-gust.particle_position(particle,.3)
 assert(Vector2(displacement.x,displacement.z).dot(gust.wind_direction)>4)
 assert(game.save_data("battle")==before)
 game.turn=4
 assert(not scenery.combat_context(game,pair[0],pair[1]).has("crosswind"))
 world.free();stage.free()
 print("PASS: the Harbor gust carries the map clock and direction into the arena, follows the camera, and stays out of sheltered exchanges")

func check_breakwater(game,story: Dictionary,scenery):
 assert(Debug.start(game,"harbor_breakwater",Rules.DEFAULT_COMBAT_SEED))
 var near=Vector2i(25,17);var far=Vector2i(32,17);var point=Vector2i(33,19)
 var dax=unit(game,"dax")
 var trip=game.Ferries.order(game,dax)
 var ferry=trip.site
 assert(trip.crossing and trip.from==near and trip.to==far and trip.reason.is_empty())
 for column in range(27,33):assert(game.terrain(Vector2i(column,10))=="=")
 game.trials.flags.field_ferries=false
 assert(game.Ferries.order(game,dax).is_empty())
 game.trials.flags.field_ferries=true
 var initial=game.save_data("battle").duplicate(true)
 var marker=game.info().site_scenes.filter(func(site):return site.id=="mole_watch_signal")[0]
 assert(game.Ferries.travel(game,dax).first and dax.acted and game.Ferries.dock(game,ferry)==far and game.pos(dax)==far)
 var save=Rules.new(game.content)
 assert(save.import_code(game.export_code("battle"))=="battle" and save.Ferries.dock(save,ferry)==far)
 assert(save.rewind.use(save) and save.Ferries.dock(save,ferry)==near and save.pos(unit(save,"dax"))==near)
 var nell=unit(game,"nell")
 assert(game.move_unit(nell,near))
 var call=game.Ferries.travel(game,nell)
 assert(not call.is_empty() and not call.crossing and game.Ferries.dock(game,ferry)==near and game.pos(nell)==near)
 game.begin_enemy_phase();game.next_player_turn()
 assert(game.turn==8 and game.move_unit(dax,point))
 assert(game.site_action_label(marker)=="Raise storm flag")
 assert(game.wait_unit(dax))
 var field=Node3D.new();root.add_child(field);scenery.landscape(field,game)
 var flag=field.get_node("MoleSignal/StormFlag")
 assert(not flag.visible and game.complete_site_scene(marker).intercepted=="Mole relief")
 scenery.HarborCoast.refresh_mole(field,game,marker)
 assert(flag.visible and game.enemy_waves.all(func(wave):return wave.unit.name!="Mole relief"))
 assert(game.Outcomes.lines(story,5,"closing",game.story_seen).any(func(line):return "storm flag turns" in line.text))
 assert(game.Outcomes.lines(story,6,"opening",game.story_seen).any(func(line):return "for the rope" in line.text))
 var context=scenery.combat_context(game,{"x":33,"y":14},{"x":34,"y":14})
 assert(context.mole_signal.raised)
 var arena=Node3D.new();root.add_child(arena);scenery.battle_landscape(arena,Vector3(35,0,0),context)
 var arena_flag=arena.get_node("MoleSignal/StormFlag")
 assert(arena_flag.visible and arena_flag.cloth.mesh==flag.cloth.mesh)
 flag.seek_phase(6.6);scenery.transfer_environment_motion(field,arena,"harbor")
 assert(is_equal_approx(arena_flag.phase,6.6))
 field.free();arena.free()
 assert(game.restore_save(initial)=="battle")
 dax=unit(game,"dax");assert(game.Ferries.travel(game,dax).first)
 game.begin_enemy_phase();game.next_player_turn()
 game.begin_enemy_phase()
 assert(game.living("enemy").any(func(enemy):return enemy.name=="Mole relief" and game.pos(enemy)==Vector2i(32,7)))
 game.next_player_turn()
 assert(game.move_unit(dax,point) and game.site_action_label(marker)=="Help the pilot")
 assert(game.wait_unit(dax) and game.complete_site_scene(marker).visited_late)
 assert(game.Outcomes.lines(story,5,"closing",game.story_seen).any(func(line):return "last pilot answers" in line.text))
 print("PASS: ferry crossings and calls, turn-eight signal interception, alternative late dialogue, visible storm flag, transfer and Phase Recall")

func verify_offshore_seams(world: Node3D,game):
 var active_water=world.get_node("MapWater")
 var board=game.board_size()
 var south=world.get_node("GlassHarborSeaSouth")
 var east=world.get_node("GlassHarborSeaEast")
 for sea in [south,east]:
  assert(sea.material_override==active_water.material_override)
  var points: PackedVector3Array=sea.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
  assert(points.size()>60 and points[0].y==points[1].y)
  assert(is_equal_approx(points[0].y,active_water.position.y))
 for sample in [[south,Vector3(2.5,active_water.position.y,board.y-.5)],
   [east,Vector3(board.x-.5,active_water.position.y,4.5)]]:
  var points: PackedVector3Array=sample[0].mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
  assert(points.has(sample[1]))
 assert(game.terrain(Vector2i(3,board.y-1))=="~" and game.terrain(Vector2i(board.x-1,5))=="~")
 assert(world.has_node("GlassHarborHeadlandSouth") and world.has_node("GlassHarborShingleEast"))
 print("PASS: the south and east headlands meet the same water height and material at the last playable tiles")

func check_quay_lamps(game,scenery):
 assert(Debug.start(game,"harbor_quay_lamps",Rules.DEFAULT_COMBAT_SEED) and game.Fog.active(game))
 var dax=unit(game,"dax");var knight=game.at(Vector2i(9,3))
 var admiral=game.at(game.objective_position())
 var market=game.info().site_scenes.filter(func(site):return site.id=="market_quay_lamp")[0]
 var bonded=game.info().site_scenes.filter(func(site):return site.id=="bonded_quay_lamp")[0]
 assert(admiral not in game.Fog.enemies(game) and market in game.Fog.visible_sites(game))
 assert(bonded not in game.Fog.visible_sites(game))
 verify_quay_lamp_scene(game,scenery,dax,knight,false)
 assert(game.move_unit(dax,Vector2i(9,4)))
 assert(game.site_action_label(market)=="Light market lamp")
 assert(admiral not in game.Fog.enemies(game))
 assert(game.wait_unit(dax) and game.complete_site_scene(market).lit)
 assert(admiral in game.Fog.enemies(game))
 verify_quay_lamp_scene(game,scenery,dax,knight,true)
 var restored=Rules.new(game.content)
 assert(restored.import_code(game.export_code("battle"))=="battle")
 restored.next_player_turn()
 var porter=unit(restored,"dax");porter.x=24;porter.y=13
 assert(restored.Fog.known(restored,Vector2i(12,3)))
 var eastern=Vector2i(24,8)
 assert(not restored.Fog.known(restored,eastern))
 assert(restored.wait_unit(porter) and restored.complete_site_scene(bonded).lit)
 assert(restored.Fog.known(restored,eastern))
 print("PASS: lit harbor lamps reveal Admiral Vale and the eastern patrol, persist after reload, and match the map and arena")

func verify_quay_lamp_scene(game,scenery,dax: Dictionary,knight: Dictionary,opened: bool):
 var world=Node3D.new();root.add_child(world);scenery.landscape(world,game)
 var signals=world.get_children().filter(func(node):return node.has_meta("signal_open"))
 assert(signals.size()==2 and signals[0].get_meta("signal_open")==opened and not signals[1].get_meta("signal_open"))
 assert(signals[0].get_node("SignalLens").material_override.emission_enabled==opened)
 assert(world.get_node("MapWater").material_override==scenery.water_material("harbor_mist"))
 verify_offshore_seams(world,game)
 var context=scenery.combat_context(game,dax,knight)
 assert(context.harbor_signal.lit==opened and context.harbor_quay and context.harbor_mist)
 var stage=Node3D.new();root.add_child(stage);scenery.battle_landscape(stage,Vector3(35,0,0),context)
 assert(stage.has_node("GlassHarborEstuary") and stage.has_node("HarborBreakwater"))
 var lamp=stage.find_child("HarborSignal",true,false)
 assert(lamp.get_meta("signal_open")==opened and lamp.get_node("SignalLens").material_override.emission_enabled==opened)
 var arena_water=stage.get_node("ArenaWater").material_override
 var map_water=world.get_node("MapWater").material_override
 assert(arena_water.shader==map_water.shader)
 for parameter in ["deep_color","crest_color","wave_scale","wave_speed","crest_strength"]:
  assert(arena_water.get_shader_parameter(parameter)==map_water.get_shader_parameter(parameter))
 assert(water_phase(arena_water,Vector2(35,0)).is_equal_approx(water_phase(map_water,context.harbor_water_center)))
 world.free();stage.free()
