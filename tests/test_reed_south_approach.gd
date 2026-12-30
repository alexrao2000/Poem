extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Commanders=preload("res://scripts/commanders.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Settings=preload("res://scripts/campaign_settings.gd")
const Scenery=preload("res://scripts/scenery.gd")
const Surface=preload("res://scripts/map_surface.gd")

func _initialize():call_deferred("run")

func unit(game,id: String) -> Dictionary:
 return game.units.filter(func(member):return member.id==id)[0]

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty())
 var edition=draft.compile()
 var stock_story=JSON.parse_string(FileAccess.get_file_as_string("res://data/story.json"))
 verify_toll_story(Rules.new(),stock_story)
 verify_toll_story(Rules.new(edition.content),edition.story)
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"reed_south_approach",Rules.DEFAULT_COMBAT_SEED))
 assert(game.board_size()==Vector2i(32,22) and game.objective_position()==Vector2i(12,4))
 var lyra=unit(game,"lyra")
 var tarin=unit(game,"tarin")
 var guard=unit(game,"enemy_6")
 var site=game.Winch.control(game,lyra)
 var near=Vector2i(5,11)
 var far=Vector2i(6,11)
 var landing=Vector2i(7,11)
 assert(site.id=="lower_towpath_deck" and game.terrain(near)=="~" and game.terrain(far)=="~")
 assert(not game.reachable(tarin).has(landing))
 var original=game.save_data("battle").duplicate(true)
 var rng=game.rng.state
 game.trials.flags.engineering=false
 assert(game.Winch.control(game,lyra).is_empty() and game.Winch.lower(game,lyra).is_empty())
 game.trials.flags.engineering=true
 assert(game.Winch.lower(game,lyra)==site and lyra.acted)
 assert(game.terrain(near)=="=" and game.terrain(far)=="=" and game.rng.state==rng)
 assert(game.reachable(guard).has(near),"The Towpath guard can use the same lowered deck")
 assert(game.movement_path(tarin,landing)==[Vector2i(3,11),Vector2i(4,11),near,far,landing])
 assert(game.move_unit(tarin,landing) and game.can_attack(tarin,guard))
 var outcome=game.Outcomes.lines(edition.story,1,"closing",game.story_seen)
 assert(outcome[-1].speaker=="mara" and "counterweight key" in outcome[-1].text)
 var saved=Rules.new(edition.content)
 assert(saved.import_code(game.export_code("battle"))=="battle" and saved.terrain(far)=="=")
 assert(saved.pos(unit(saved,"tarin"))==landing and saved.rng.state==rng)
 var scenery=Scenery.new();scenery.batching_enabled=false
 var world=Node3D.new();root.add_child(world)
 scenery.landscape(world,saved)
 for point in [near,far]:
  var deck=world.get_node("FloodgateDeck_%d_%d"%[point.x,point.y])
  assert(deck.position==Vector3(point.x,0,point.y) and is_zero_approx(deck.rotation.y))
  var boards=deck.get_children().filter(func(node):return node.position.y<Surface.BRIDGE_HEIGHT)
  assert(boards.size()==5 and is_equal_approx(boards[0].position.y+.04,Surface.height_at(saved,point)))
 assert(game.restore_save(original)=="battle")
 assert(game.terrain(near)=="~" and game.Outcomes.lines(edition.story,1,"closing",game.story_seen).size()==outcome.size()-1)
 world.queue_free();await process_frame
 verify_wagons(game,edition)
 await verify_wagon_routes(draft,edition)
 verify_millrace(edition)
 verify_toll_lamp(edition)
 verify_toll_relief(edition)
 verify_reed_flats(edition)
 print("PASS: expanded Reed Crossing, lower deck, permanent causeway, carried ferry-slate bridge, saved wagon journey and both wagon outcomes")
 quit()

func verify_reed_flats(edition: Dictionary):
 var game=Rules.new(edition.content)
 game.chapter=1
 var scenery=Scenery.new()
 scenery.batching_enabled=false
 var field=Node3D.new();root.add_child(field);scenery.landscape(field,game)
 assert(field.has_node("ReedTollhouse") and not field.has_node("ReedCrossingFlats"))
 var samples=[
  [{"x":11,"y":4},{"x":12,"y":4},false],
  [{"x":5,"y":2},{"x":6,"y":2},true],
 ]
 for sample in samples:
  var context=scenery.combat_context(game,sample[0],sample[1])
  assert(context.reed_flats and context.lighting==Scenery.ReedTollhouse.FLATS_LIGHT)
  var arena=Node3D.new();root.add_child(arena)
  scenery.battle_landscape(arena,Vector3(35,0,0),context)
  var flats=arena.get_node("ReedCrossingFlats")
  assert(flats.material_override.get_shader_parameter("skyline")==Scenery.ReedTollhouse.FLATS)
  assert(flats.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
  assert(arena.has_node("ReedTollhouse") and arena.has_node("ArenaWater"))
  assert(arena.has_node("ArenaDeck")==sample[2] and not arena.has_node("ArenaRidge0"))
  arena.free()
 field.free()
 print("PASS: Reed’s painted flats and morning lighting frame the tollhouse and north deck")

func verify_toll_story(game,story: Dictionary):
 game.start_battle()
 var opening=game.Outcomes.lines(story,1,"opening",game.story_seen)
 var sera=unit(game,"sera")
 var voss=unit(game,"enemy_0")
 assert(Commanders.take_exchange(game,"commander",sera,voss).lines.size()==2)
 var remembered=game.Outcomes.lines(story,1,"opening",game.story_seen)
 assert(remembered.size()==opening.size()+1 and remembered[-1].speaker=="sera")
 assert(remembered[-1].text.contains("as far as the chain") and remembered[-1].when_absent[0].speaker=="lyra")
 game.chapter=1
 game.deployed=["lyra","mara","tarin"]
 game.start_battle()
 var renn=unit(game,"enemy_0")
 var mara=unit(game,"mara")
 var tarin=unit(game,"tarin")
 var closing=game.Outcomes.lines(story,1,"closing",game.story_seen)
 var renn_challenge=Commanders.take_exchange(game,"commander",renn,tarin).lines
 assert(renn_challenge[0].unit.id=="tarin" and renn_challenge[1].line.contains("star charts"))
 assert(game.Outcomes.lines(story,1,"closing",game.story_seen)==closing)
 var owed_fare=Commanders.take_exchange(game,"commander",mara,renn).lines
 assert(owed_fare[0].unit.id=="mara" and owed_fare[0].line.contains("paid in rope"))
 assert(owed_fare[1].unit.name=="Tollmaster Renn" and owed_fare[1].line.contains("clerk"))
 assert(game.restore_save(game.save_data("battle"))=="battle")
 var copied_record=game.Outcomes.lines(story,1,"closing",game.story_seen)
 assert(copied_record.size()==closing.size()+2 and copied_record[-1].speaker=="mara")
 assert(copied_record[-1].text.contains("every name aloud") and copied_record[-1].when_absent[0].speaker=="lyra")
 assert(Commanders.take_exchange(game,"commander",mara,renn).is_empty())
 print("PASS: Cinderford’s ferry warning and Renn’s personal exchanges carry to the correct Reed Crossing scenes")

func verify_toll_lamp(edition: Dictionary):
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"reed_toll_lamp",5210))
 var lyra=unit(game,"lyra")
 var lamp=game.site_events_at(Vector2i(8,4))[0]
 var renn=unit(game,"enemy_0")
 assert(lamp.id=="reed_toll_lamp" and game.Fog.active(game) and not game.Fog.signal_lit(game,lamp))
 assert(renn not in game.Fog.enemies(game))
 assert(game.complete_site_scene(lamp).is_empty())
 assert(game.wait_unit(lyra))
 assert(game.complete_site_scene(lamp).lit)
 assert(renn in game.Fog.enemies(game))
 var resumed=Rules.new(edition.content)
 assert(resumed.import_code(game.export_code("battle"))=="battle")
 assert(resumed.Fog.signal_lit(resumed,lamp) and resumed.Fog.known(resumed,game.pos(renn)))
 assert(resumed.rewind.use(resumed) and not resumed.Fog.signal_lit(resumed,lamp))
 assert(not resumed.Fog.known(resumed,game.pos(renn)))
 resumed.trials.flags.fog=false
 assert(not resumed.Fog.active(resumed) and resumed.Fog.known(resumed,game.pos(renn)))
 print("PASS: the toll lamp reveals Renn, persists in the battle save, and loses sight on recall")

func verify_toll_relief(edition: Dictionary):
 for content in [{},edition.content]:
  var standard=Rules.new(content);var hard=Rules.new(content)
  for game in [standard,hard]:
   Draft.prepare_playtest(game,Settings.release_preset(false,game==hard),1,309,0)
   game.trials.release_rules=true
   game.start_battle()
  assert(standard.living("enemy").size()==8 and hard.living("enemy").size()==8)
  assert(standard.enemy_waves.map(func(wave):return wave.unit.name)==["East stair watch","Lock-road collector"])
  assert(hard.enemy_waves.map(func(wave):return wave.unit.name)==["East stair watch","Lock-road collector","Mill stair relief","Tollhouse relief"])
  assert(hard.info().hard_brief.contains("phase five"))
  for member in standard.living("enemy"):
   var opponent=unit(hard,member.id)
   assert(opponent.max_hp==member.max_hp and opponent.pow==member.pow and opponent.defense==member.defense)
  var game=Rules.new(content)
  assert(Debug.start(game,"reed_toll_relief",5210))
  var lamp=game.site_events_at(Vector2i(8,4))[0]
  var caster=unit(game,"ivo");var renn=unit(game,"enemy_0")
  var landing=Vector2i(14,3);var aim=Vector2i(11,3)
  assert(game.turn==3 and not game.Fog.known(game,game.pos(renn)))
  assert(game.site_reserve_warning(lamp).contains("Tollhouse relief") and game.reserve_landings().is_empty())
  assert(game.item_for(caster).id==game.StaffArts.LANTERN_ITEM and game.Wear.remaining(game,caster,game.item_for(caster))==3)
  var control=Vector2i(8,4)
  assert(game.site_reserve_approaches(lamp,{control:true}).is_empty())
  assert(game.site_reserve_approaches(lamp,{landing:true}).is_empty())
  assert(game.site_reserve_approaches(lamp,{control:true,landing:true})==[landing])
  var starting=game.export_code("battle")
  assert(game.StaffArts.lantern_targets(game,caster)[aim].has(game.pos(renn)))
  assert(game.StaffArts.kindle(game,caster,aim))
  assert(game.Fog.known(game,game.pos(renn)) and game.staff_lights==[aim] and game.Wear.remaining(game,caster,game.item_for(caster))==2)
  assert(not game.Fog.signal_lit(game,lamp) and game.reserve_landings().is_empty())
  var saved=Rules.new(content)
  assert(saved.import_code(game.export_code("battle"))=="battle")
  assert(saved.staff_lights==[aim] and saved.reserve_landings().is_empty())
  game.begin_enemy_phase()
  assert(game.at(landing)==null and game.staff_lights==[aim])
  game.next_player_turn()
  assert(game.staff_lights.is_empty() and not game.Fog.known(game,game.pos(renn)))
  assert(saved.rewind.use(saved) and saved.staff_lights.is_empty() and saved.reserve_landings().is_empty())
  caster=unit(saved,"ivo")
  assert(saved.Wear.remaining(saved,caster,saved.item_for(caster))==3)
  assert(saved.wait_unit(unit(saved,"lyra")))
  var lit=saved.complete_site_scene(lamp)
  assert(lit.lit and lit.reserve_warning.contains("Tollhouse relief"))
  assert(saved.Fog.known(saved,saved.pos(unit(saved,"enemy_0"))) and saved.reserve_landings()[landing]=="Tollhouse relief")
  var opened=Rules.new(content)
  assert(opened.import_code(saved.export_code("battle"))=="battle" and opened.reserve_landings()==saved.reserve_landings())
  opened.begin_enemy_phase()
  var relief=opened.at(landing)
  assert(relief.name=="Tollhouse relief" and relief.acted and opened.reserve_waiting(relief))
  assert(not opened.enemy_waves.any(func(wave):return wave.unit.name=="Tollhouse relief"))
  opened.next_player_turn();opened.begin_enemy_phase()
  assert(not opened.reserve_waiting(relief) and opened.at(Vector2i(23,8)).name=="Mill stair relief")
  for fog in [true,false]:
   var closed=Rules.new(content)
   assert(closed.import_code(starting)=="battle")
   closed.trials.flags.fog=fog
   if not fog:
    assert(closed.site_reserve_warning(lamp).is_empty())
    assert(closed.wait_unit(unit(closed,"lyra")))
    assert(not closed.complete_site_scene(lamp).has("lit"))
   for turn in range(3,6):
    closed.begin_enemy_phase()
    if turn==5:
     assert(closed.at(landing).name=="Tollhouse relief")
    else:
     assert(closed.at(landing)==null)
     closed.next_player_turn()
 print("PASS: both Reed campaigns keep Standard formations; Hard lamp light accelerates the new relief, Kindle preserves the later wave, and transfer, phase recall, fog off and both scheduled reserves retain the correct state")

func verify_wagons(game,edition):
 game.chapter=1
 game.trials.flags.civilians=true
 game.start_battle()
 var landing=Vector2i(22,14)
 assert(game.terrain(Vector2i(5,16))=="=" and game.terrain(Vector2i(6,16))=="=")
 assert(game.terrain(landing)=="~" and game.Civilians.active(game)[0].id=="flour_wagons")
 assert(Debug.start(game,"reed_flour_wagons",Rules.DEFAULT_COMBAT_SEED))
 var wagon=game.Civilians.active(game)[0]
 assert(game.terrain(landing)=="=" and game.Civilians.next_tile(game,wagon)==landing)
 var initial=game.save_data("battle").duplicate(true)
 game.begin_enemy_phase()
 var crossing=game.next_player_turn()[0]
 assert(crossing.status=="moving" and crossing.to==landing)
 var copy=Rules.new(edition.content)
 assert(copy.import_code(game.export_code("battle"))=="battle" and copy.Civilians.position(copy,wagon)==landing)
 game.begin_enemy_phase()
 assert(game.next_player_turn()[0].status=="safe" and game.site_scene_token(wagon) in game.story_seen)
 var sheltered=game.Outcomes.lines(edition.story,1,"closing",game.story_seen)
 assert(sheltered[-1].speaker=="mara" and "bakery" in sheltered[-1].text)
 assert(game.restore_save(initial)=="battle")
 var lyra=unit(game,"lyra")
 assert(game.move_unit(lyra,Vector2i(19,13)) and game.wait_unit(lyra))
 game.begin_enemy_phase()
 assert(game.next_player_turn()[0].status=="taken")
 var detained=game.Outcomes.lines(edition.story,1,"closing",game.story_seen)
 assert(detained[-1].speaker=="lyra" and "wheel marks" in detained[-1].text)

func verify_wagon_routes(draft: Object,edition: Dictionary):
 var imported=Draft.new()
 assert(imported.decode(draft.encode()).is_empty() and imported.playtest_problem().is_empty())
 var app=load("res://main.tscn").instantiate();app.settings_path=""
 root.add_child(app);await process_frame
 var campaign=app.roads_between_campaign()
 var legacy=Rules.new(campaign.content)
 assert(Debug.start(legacy,"reed_flour_wagons",78119))
 var prior="97fbaeb0501a9d67dfd32286cae493cb27d38a375b910938558a6202068fa523"
 var old=legacy.save_data("battle").duplicate(true);old.campaign_id=prior
 assert(legacy.restore_save(old)=="battle" and legacy.Civilians.position(legacy,legacy.Civilians.active(legacy)[0])==Vector2i(22,13))
 await preload("res://tests/helpers/game_shutdown.gd").dispose(app)
 var opening=Rules.new(edition.content)
 assert(Debug.start(opening,"reed_two_wagon_roads",78119))
 var checkpoint=opening.export_code("battle")
 var trip_lengths=[]
 for short_road in [true,false]:
  var game=Rules.new(edition.content)
  assert(game.import_code(checkpoint)=="battle")
  var wagons=game.Civilians.active(game)[0]
  var mara=unit(game,"mara")
  var stop=Vector2i(23,10) if short_road else Vector2i(22,15)
  var expected=game.Outcomes.token(1,"@refuge_flour_wagons" if short_road else "flour_wagons")
  var opposite=game.Outcomes.token(1,"flour_wagons" if short_road else "@refuge_flour_wagons")
  assert(wagons in game.Civilians.guide_orders(game,mara))
  if short_road:
   assert(game.Civilians.guide(game,mara,wagons) and mara.acted)
   assert(game.Civilians.destination(game,wagons)==stop)
   assert(game.rewind.use(game) and game.Civilians.destination(game,wagons)==Vector2i(22,15))
   assert(game.Civilians.guide(game,unit(game,"mara"),wagons))
  var arrives={}
  var phases=0
  while not game.Civilians.active(game).is_empty() and phases<12:
   game.begin_enemy_phase()
   arrives=game.next_player_turn()[0]
   phases+=1
  trip_lengths.append(phases)
  assert(arrives.status=="safe" and arrives.to==stop and expected in game.story_seen and opposite not in game.story_seen)
  assert(not arrives.lines.is_empty() and ("sacking" in arrives.lines[0].text if short_road else arrives.lines[0].speaker=="mara"))
  var restored=Rules.new(edition.content)
  assert(restored.import_code(game.export_code("battle"))=="battle" and expected in restored.story_seen)
  unit(restored,"enemy_0").hp=0
  var leader=unit(restored,"lyra")
  leader.x=12;leader.y=4
  assert(restored.result()=="victory" and restored.finish_chapter() and restored.chapter==2)
  var choice=restored.forward_approach(restored.info(),restored.story_seen)
  assert(choice.is_empty()==short_road)
  if not short_road:
   assert(choice.name=="Millers’ landing")
   restored.forward_deployment=true;restored.forward_approach_token=choice.token
  var council=restored.export_code("camp")
  assert(restored.import_code(council)=="camp")
  restored.start_battle()
  var relief=restored.enemy_waves.filter(func(wave):return wave.unit.name=="Kiln relief")[0]
  assert(relief.turn==(6 if short_road else 5))
  assert(restored.pos(relief.unit)==(Vector2i(29,17) if short_road else Vector2i(28,15)))
  if not short_road:
   var company=restored.living("player")
   for point in [Vector2i(21,9),Vector2i(22,9)]:assert(company.any(func(member):return restored.pos(member)==point))
   var lamp=Vector2i(22,8)
   var ally=restored.at(Vector2i(22,9))
   assert(restored.movement_path(ally,lamp)==[Vector2i(22,9),lamp])
   assert(restored.move_unit(ally,lamp) and restored.wait_unit(ally))
   assert(restored.complete_site_scene(restored.pending_site_scenes()[0]).intercepted=="Kiln relief")
 assert(trip_lengths[0]==1 and trip_lengths[1]>trip_lengths[0])
 print("PASS: the drying shed is one phase from the fork, saves its own scene and delays the Kiln relief. The longer mill route earns two forward slots and a first-turn lamp approach.")

func verify_millrace(edition: Dictionary):
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"reed_millrace_orders",41761))
 var opening=game.export_code("battle")
 var lyra=unit(game,"lyra")
 var sera=unit(game,"sera")
 var desk=Vector2i(29,12)
 var bridge=[Vector2i(26,12),Vector2i(27,12)]
 var crossing=game.Winch.control(game,lyra)
 var collector="Lock-road collector"
 assert(game.valid_save(game.save_data("battle")) and crossing.id=="millrace_deck")
 assert(bridge.all(func(tile):return game.terrain(tile)=="~"))
 assert(game.terrain(Vector2i(26,7))=="=" and game.terrain(Vector2i(26,18))=="=")
 assert(game.movement_path(sera,desk).is_empty() and game.reachable(sera,{},30)[desk]>5)
 assert(game.Winch.lower(game,lyra)==crossing and bridge.all(func(tile):return game.terrain(tile)=="="))
 var path=game.movement_path(sera,desk)
 assert(path.size()==6 and bridge.all(func(tile):return tile in path))
 assert(game.move_unit(sera,desk) and game.wait_unit(sera))
 var orders=game.pending_site_scenes()[0]
 assert(orders.id=="millrace_orders" and game.complete_site_scene(orders).intercepted==collector)
 var token=game.Outcomes.token(1,"millrace_orders")
 assert(token in game.story_seen and not game.enemy_waves.any(func(wave):return wave.unit.name==collector))
 var copy=Rules.new(edition.content)
 assert(copy.import_code(game.export_code("battle"))=="battle")
 assert(copy.terrain(bridge[0])=="=" and token in copy.story_seen and copy.rng.state==game.rng.state)
 assert(copy.rewind.use(copy) and copy.terrain(bridge[0])=="~" and token not in copy.story_seen)
 for diverted in [false,true]:
  var branch=Rules.new(edition.content)
  assert(branch.import_code(game.export_code("battle") if diverted else opening)=="battle")
  if not diverted:
   branch.begin_enemy_phase()
   assert(branch.living("enemy").any(func(foe):return foe.name==collector))
   assert(not branch.available_site_scenes().any(func(site):return site.id=="millrace_orders"))
  var renn=unit(branch,"enemy_0");renn.hp=0
  var leader=unit(branch,"lyra")
  leader.x=12;leader.y=4;branch.phase="player"
  assert(branch.result()=="victory" and branch.finish_chapter() and branch.chapter==2)
  assert(branch.Outcomes.lines(edition.story,2,"opening",branch.story_seen).any(func(line):return "charcoal road" in line.text)==diverted)
  branch.start_battle()
  var patrol=branch.enemy_waves.filter(func(wave):return wave.unit.name=="Lantern patrol")[0]
  assert(patrol.turn==(4 if diverted else 2))
  assert(branch.pos(patrol.unit)==(Vector2i(14,12) if diverted else Vector2i(6,12)))
  branch.turn=int(patrol.turn);branch.begin_enemy_phase()
  assert(branch.living("enemy").any(func(foe):return foe.name=="Lantern patrol" and branch.pos(foe)==branch.pos(patrol.unit)))
 print("PASS: millrace shortcut, optional deadline and recall, both Greywood schedules, and exact battle transfer")
