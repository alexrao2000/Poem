extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Scenery=preload("res://scripts/scenery.gd")
const Tactics=preload("res://scripts/tactics.gd")

func _initialize():call_deferred("run")

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty(),draft.playtest_problem())
 var edition=draft.compile()
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"pale_settling_basin",Rules.DEFAULT_COMBAT_SEED))
 assert(game.board_size()==Vector2i(36,24) and game.objective_position()==Vector2i(12,3))
 var level=game.info().duplicate(true)
 for y in range(12):level.map[y]=level.map[y].substr(0,9)+"~"+level.map[y].substr(10)
 assert(draft.route_from_deployment(level,game.objective_position()),"The outer deck connects both banks when the old crossings close")
 level.map[15]=level.map[15].substr(0,9)+"~"+level.map[15].substr(10)
 assert(not draft.route_from_deployment(level,game.objective_position()))
 var lyra=game.living("player").filter(func(unit):return unit.id=="lyra")[0]
 var bram=game.living("player").filter(func(unit):return unit.id=="bram")[0]
 var surveyor=game.living("enemy").filter(func(unit):return unit.name=="Lower lock surveyor")[0]
 var landing=Vector2i(11,12)
 var end=Vector2i(12,12)
 var gate=game.Winch.control(game,lyra)
 var planks=game.Winch.water_span(gate)
 var towpath=game.Winch.lifted_span(gate)
 assert(gate.id=="settling_gate" and planks==[Vector2i(9,12),Vector2i(10,12)])
 assert(towpath==[Vector2i(9,15),Vector2i(10,15)] and towpath.all(func(tile):return game.terrain(tile)=="="))
 assert(game.movement_path(bram,landing).is_empty())
 var roundabout=game.reachable(bram,null,99)[end]
 assert(game.terrain(Vector2i(9,2))=="~" and planks.all(func(tile):return game.terrain(tile)=="~"))
 game.trials.flags.engineering=false
 assert(game.Winch.lower(game,lyra).is_empty() and game.can_act(lyra))
 game.trials.flags.engineering=true
 assert(game.Winch.lower(game,lyra)==gate and lyra.acted)
 assert(planks.all(func(tile):return game.terrain(tile)=="="))
 assert(towpath.all(func(tile):return game.terrain(tile)=="~"))
 assert(game.reachable(bram,null,99)[end]==roundabout-6)
 assert(game.move_unit(bram,landing) and game.can_attack(bram,surveyor))
 var copy=Rules.new(edition.content)
 assert(copy.import_code(game.export_code("battle"))=="battle" and copy.Winch.lowered_decks(copy).size()==2)
 assert(Draft.Outcomes.lines(edition.story,game.chapter,"closing",copy.story_seen).any(func(line):return "compare their slips" in line.text))
 copy.story_seen.append(game.Outcomes.token(draft.index_for("measures"),game.Outcomes.DISPATCH))
 assert(copy.terrain(Vector2i(9,2))=="=" and planks.all(func(tile):return copy.terrain(tile)=="="))

 var scenery=Scenery.new();scenery.batching_enabled=false
 var map=Node3D.new();root.add_child(map);scenery.landscape(map,copy)
 assert(map.has_node("SettlingSluice/WaterGauge"))
 var raised=map.get_node("RaisedDeck_settling_gate/DeckLeaf")
 var lowered=map.get_node("LoweredDeck_settling_gate/DeckLeaf")
 assert(is_equal_approx(raised.rotation.z,game.Winch.RAISED_ANGLE) and is_zero_approx(lowered.rotation.z))
 var context=scenery.combat_context(game,bram,surveyor)
 var arena=Node3D.new();root.add_child(arena);scenery.battle_landscape(arena,Vector3.ZERO,context)
 assert(context.pale_weir and context.pale_settling_basin and arena.has_node("SettlingSluice/WaterGauge"))
 assert(arena.get_node("BasinTowpath").mesh.size==Vector2(70,33))
 var painting=arena.get_node("PaleWeirRiverValley")
 assert(painting.material_override.get_shader_parameter("skyline")==Scenery.CharterLandscape.PALE_WEIR_VALLEY)
 assert(painting.mesh.top_radius>30.0 and arena.has_node("ArenaFarBank"))
 map.free();arena.free()
 print("PASS: Pale Weir’s outer deck and six-tile shortcut, paid winch action, saved planks, ledger’s independent northern bridge, and settling-basin scenery")
 verify_linked_decks(draft,edition)
 verify_tailrace(draft,edition)
 verify_gauge_escort(draft,edition)
 verify_lock_lamps(draft,edition)
 verify_shutter_alarm(draft,edition)
 verify_lower_patrol(draft,edition)
 verify_guard_line(edition)
 verify_hidden_guard_line(edition)
 verify_enemy_winch(draft,edition)
 quit()

func verify_lower_patrol(draft,edition: Dictionary):
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"pale_lower_patrol",472019))
 var tactics=Tactics.new()
 var id="enemy_5"
 var start=Vector2i(11,13)
 var route=[Vector2i(14,13),Vector2i(13,9),Vector2i(11,10),start]
 assert(game.at(start).id==id and game.Fog.known(game,start))
 var opening=game.export_code("battle")
 for target in route:
  game.begin_enemy_phase()
  var surveyor=game.living("enemy").filter(func(unit):return unit.id==id)[0]
  var order=tactics.plan(game,surveyor)
  assert(order.position==target and order.action=="wait")
  assert(game.movement_path(surveyor,target).all(func(tile):return game.travel_cost(surveyor,game.terrain(tile))>0))
  tactics.apply_plan(game,surveyor,order)
  assert(game.pos(surveyor)==target and surveyor.acted)
  game.next_player_turn()
  var resumed=Rules.new(edition.content)
  assert(resumed.import_code(game.export_code("battle"))=="battle")
  assert(resumed.at(target).patrol_next==surveyor.patrol_next)
  assert(resumed.Fog.known(resumed,target)==(target==start))
  assert(resumed.scouting_reports.has(id)==(target==start))
  if game.turn==2:
   assert(resumed.wait_unit(resumed.at(Vector2i(7,13))))
   assert(resumed.rewind.use(resumed) and resumed.at(target).patrol_next==surveyor.patrol_next)
  game=resumed
 assert(game.turn==5 and game.scouting_reports[id].slice(0,3)==[11,13,5])

 var interruption=Rules.new(edition.content)
 assert(interruption.import_code(opening)=="battle")
 var lyra=interruption.at(Vector2i(7,13))
 lyra.x=8;lyra.y=13
 interruption.begin_enemy_phase()
 var surveyor=interruption.at(start)
 var attack=tactics.plan(interruption,surveyor)
 assert(attack.action=="attack" and attack.target==lyra.id)
 assert(not tactics.apply_plan(interruption,surveyor,attack).is_empty() and surveyor.patrol_next==0)
 interruption.next_player_turn()
 lyra.x=2;lyra.y=2
 for ally in interruption.living("player"):
  if ally.id=="sera":ally.x=2;ally.y=3
  if ally.id=="recruit_meret":ally.x=2;ally.y=4
 interruption.begin_enemy_phase()
 assert(tactics.plan(interruption,surveyor).action=="wait")
 assert(tactics.plan(interruption,surveyor).has("patrol_next"))

 var restored=Draft.new()
 assert(restored.decode(draft.encode()).is_empty())
 var level=restored.data.chapters[game.chapter].level
 assert(level.enemies[5].patrol_route.map(Rules.Winch.point)==[start,route[0],route[1],route[2]])
 assert(restored.playtest_problem().is_empty())
 level.enemies[5].patrol_route[1]=[9,11]
 assert(restored.playtest_problem().contains("land route"))
 level.enemies[5].patrol_route[1]=level.enemies[5].patrol_route[0].duplicate()
 assert(restored.playtest_problem().contains("different waypoints"))
 print("PASS: the lower surveyor loops through fog, attacks when in reach, resumes his rounds, and preserves his place through save and recall")

func verify_guard_line(edition: Dictionary):
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"pale_hold_line",472019))
 var bram=game.at(Vector2i(11,8))
 var landing=Vector2i(11,6)
 var beyond=Vector2i(13,4)
 var guard=game.at(Vector2i(12,6))
 assert(game.visible_guard_lines(bram)[landing]==guard.name)
 assert(game.reachable(bram).has(landing) and not game.reachable(bram).has(beyond))
 for target in game.reachable(bram):
  var path=game.movement_path(bram,target)
  if game.at(target)==null:assert(not path.is_empty())
  assert(path.slice(1,-1).all(func(tile):return not game.visible_guard_lines(bram).has(tile)))
 game.trials.flags.hold_the_line=false
 assert(game.reachable(bram).has(beyond) and game.visible_guard_lines(bram).is_empty())
 game.trials.flags.hold_the_line=true
 var flier=bram.duplicate();flier.airborne=true
 assert(game.reachable(flier).has(beyond))
 var duelist=bram.duplicate();duelist.job="Duelist"
 game.trials.flags.slip_through=true
 assert(game.visible_guard_lines(duelist).is_empty() and game.reachable(duelist).has(beyond))
 game.trials.flags.slip_through=false
 assert(game.move_unit(bram,landing) and game.can_attack(bram,guard) and bram.ride_cost==game.movement_allowance(bram))
 assert(game.reachable(bram).has(Vector2i(11,5)),"A fresh movement allowance can leave a line already occupied")
 var restored=Rules.new(edition.content)
 assert(restored.import_code(game.export_code("battle"))=="battle")
 bram=restored.at(landing);guard=restored.at(Vector2i(12,6))
 assert(not restored.combat(bram,guard).is_empty() and bram.hp>0 and not restored.Canto.eligible(restored,bram))
 assert(restored.rewind.use(restored) and restored.at(Vector2i(11,8)).id=="bram")

 var enemy=restored.at(Vector2i(12,6))
 var sable=restored.at(Vector2i(11,9))
 restored.begin_enemy_phase()
 var entrant=sable.duplicate()
 entrant.x=11;entrant.y=7
 assert(restored.visible_guard_lines(enemy)[Vector2i(11,8)]==sable.name)
 assert(not restored.visible_guard_lines(entrant).has(Vector2i(11,8)),"Own company can cross the line")
 print("PASS: both armies project the line, ordinary moves end at the landing, and mounted retreat, fliers, Slip through, saving and recall follow the rule")

func verify_hidden_guard_line(edition: Dictionary):
 var game=Rules.new(edition.content.duplicate(true))
 assert(Debug.start(game,"pale_hold_line",472019))
 game.trials.flags.fog=true;game.trials.flags.fog_probe=true
 var bram=game.at(Vector2i(11,8))
 var guard=game.at(Vector2i(12,6))
 var lyra=game.at(Vector2i(8,8))
 game.units=[lyra,bram,guard]
 bram.x=3;bram.y=5
 lyra.x=2;lyra.y=5
 guard.x=7;guard.y=6
 var map=game.info().map
 var width=map[0].length()
 for row in map.size():map[row]="#".repeat(width)
 map[5]=".".repeat(width)
 map[6]="#".repeat(7)+"."+"#".repeat(width-8)
 var stop=Vector2i(7,5)
 var beyond=Vector2i(8,5)
 assert(not game.Fog.known(game,game.pos(guard)) and game.visible_guard_lines(bram).is_empty())
 assert(game.movement_path(bram,beyond,true).back()==beyond)
 var march=game.field_move(bram,beyond)
 assert(march.path.back()==stop and march.held_by==guard.name and not march.stopped)
 assert(game.Fog.known(game,game.pos(guard)) and not bram.acted and game.can_attack(bram,guard))

 bram.x=3;bram.y=5;bram.acted=true;bram.moved=false;bram.canto_steps=6
 lyra.x=10
 assert(game.visible_guard_lines(bram).is_empty() and game.Canto.destinations(game,bram).has(beyond))
 assert(game.Canto.finish(game,bram,beyond) and game.pos(bram)==stop and not bram.has("canto_steps"))
 print("PASS: a hidden Knight does not appear in movement previews, halts the advance at the adjacent square, and leaves the attack available")

func verify_shutter_alarm(draft,edition: Dictionary):
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"pale_shutter_alarm",49031))
 var middle=game.info().site_scenes.filter(func(site):return site.id=="middle_lock_lamp")[0]
 var mage=Vector2i(12,5);var landing=Vector2i(13,9)
 var starting=game.export_code("battle")
 assert(game.turn==2 and not game.Fog.known(game,mage) and game.Fog.known(game,landing))
 assert(game.site_reserve_warning(middle).contains("Stone road escort"))
 assert(not game.reserve_landings().has(landing))
 assert(game.wait_unit(game.at(Vector2i(8,4))))
 var opened=game.complete_site_scene(middle)
 assert(opened.lit and opened.reserve_warning.contains("Stone road escort"))
 assert(game.Fog.known(game,mage) and game.reserve_landings()[landing]=="Stone road escort")
 var saved=Rules.new(edition.content)
 assert(saved.import_code(game.export_code("battle"))=="battle")
 assert(saved.reserve_landings()==game.reserve_landings())
 game.begin_enemy_phase()
 var escort=game.at(landing)
 assert(escort.name=="Stone road escort" and escort.acted and game.reserve_waiting(escort))
 assert(saved.rewind.use(saved) and not saved.reserve_landings().has(landing))
 assert(not saved.Fog.known(saved,mage))

 for fog in [true,false]:
  var closed=Rules.new(edition.content)
  assert(closed.import_code(starting)=="battle")
  closed.trials.flags.fog=fog
  if not fog:
   assert(closed.site_reserve_warning(middle).is_empty())
   assert(closed.wait_unit(closed.at(Vector2i(8,4))))
   assert(not closed.complete_site_scene(middle).has("lit"))
  closed.begin_enemy_phase()
  assert(closed.at(landing)==null)
  closed.next_player_turn();closed.begin_enemy_phase()
  assert(closed.at(landing).name=="Stone road escort")

 var north=Rules.new(edition.content)
 var index=draft.index_for("pale_weir")
 draft.prepare_playtest(north,edition.settings,index,49031,0)
 north.trials.flags.hard_campaign=true;north.trials.flags.fog=true
 north.story_seen.append(north.Outcomes.token(draft.index_for("measures"),north.Outcomes.DISPATCH))
 north.start_battle()
 assert(north.terrain(Vector2i(9,2))=="=" and north.Fog.known(north,Vector2i(12,1)))
 assert(north.reserve_landings().is_empty() and not north.Fog.known(north,mage))
 print("PASS: the middle lamp reveals the mage and calls the Hard escort early, save and phase recall preserve the choice, and fog off, waiting and the ledger’s causeway retain the scheduled arrival")

func verify_lock_lamps(draft,edition: Dictionary):
 var game=Rules.new(edition.content)
 var index=draft.index_for("pale_weir")
 draft.prepare_playtest(game,edition.settings,index,8731,0)
 game.trials.flags.fog=true
 game.start_battle()
 var middle=game.info().site_scenes.filter(func(site):return site.id=="middle_lock_lamp")[0]
 var causeway=game.info().site_scenes.filter(func(site):return site.id=="causeway_lamp")[0]
 var mage=Vector2i(12,5);var bow=Vector2i(12,1)
 assert(game.Fog.active(game) and not game.Fog.known(game,mage) and not game.Fog.known(game,bow))
 var scout=game.living("player")[0]
 scout.x=8;scout.y=4
 assert(not game.Fog.known(game,mage) and game.wait_unit(scout))
 assert(game.complete_site_scene(middle).lit and game.Fog.known(game,mage) and not game.Fog.known(game,bow))
 var resumed=Rules.new(edition.content)
 assert(resumed.import_code(game.export_code("battle"))=="battle" and resumed.Fog.signal_lit(resumed,middle))
 assert(not resumed.Fog.signal_lit(resumed,causeway))
 var provisioned=Rules.new(edition.content)
 draft.prepare_playtest(provisioned,edition.settings,index,8731,0)
 provisioned.trials.flags.fog=true
 provisioned.story_seen.append(game.Outcomes.token(draft.index_for("measures"),game.Outcomes.DISPATCH))
 provisioned.start_battle()
 assert(provisioned.terrain(Vector2i(9,2))=="=" and provisioned.Fog.signal_lit(provisioned,causeway))
 assert(provisioned.Fog.known(provisioned,bow) and not provisioned.Fog.known(provisioned,mage))
 print("PASS: Pale Weir’s fog, independent lock lamp, ledger-lit causeway and save transfer")

func verify_linked_decks(draft,edition: Dictionary):
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"pale_counterdeck",705))
 var operator=game.at(Vector2i(8,12));var sable=game.at(Vector2i(9,15))
 var gate=game.Winch.control(game,operator);var tag=game.Winch.raised_token(game.chapter,gate.id)
 var new_span=game.Winch.water_span(gate);var old_span=game.Winch.lifted_span(gate)
 assert(game.Winch.raising_problem(game,gate)=="Someone is still on the crossing.")
 assert(game.Winch.lower(game,operator).is_empty() and game.can_act(operator) and tag not in game.story_seen)
 assert(game.move_unit(sable,Vector2i(8,15)))
 game.action_saves=false
 assert(game.Winch.raising_problem(game,gate)=="Finish moving off the crossing first.")
 assert(game.wait_unit(sable))
 game.civilian_tiles.feeder_gauge_house=[10,15]
 assert(game.Winch.raising_problem(game,gate)=="A civilian is still on the crossing.")
 game.civilian_tiles.clear()
 assert(game.Winch.lower(game,operator)==gate and tag in game.story_seen)
 assert(new_span.all(func(tile):return game.terrain(tile)=="=") and old_span.all(func(tile):return game.terrain(tile)=="~"))
 var recovered=Rules.new(edition.content)
 assert(recovered.import_code(game.export_code("battle"))=="battle")
 var notice=Draft.Outcomes.lines(edition.story,draft.index_for("beacon"),"opening",recovered.story_seen)
 assert(notice.any(func(line):return line.text.contains("notice from the old towpath")))
 assert(recovered.rewind.use(recovered))
 assert(new_span.all(func(tile):return recovered.terrain(tile)=="~") and old_span.all(func(tile):return recovered.terrain(tile)=="="))
 assert(tag not in recovered.story_seen and recovered.at(Vector2i(9,15)).id==sable.id)
 var forged=recovered.save_data("battle").duplicate(true);forged.story_seen.append(tag)
 assert(recovered.restore_save(forged).is_empty())
 var authored=draft.data.chapters[game.chapter].level.site_scenes.filter(func(site):return site.id==gate.id)[0]
 authored.floodgate.raises=[9,16]
 assert(draft.playtest_problem().contains("continuous bridge"))
 authored.floodgate.raises=[9,15]
 assert(draft.playtest_problem().is_empty())
 print("PASS: an occupied bridge keeps the winch ready, clearing it switches both spans, and linked geometry, story and recall survive saving")

func verify_tailrace(draft,edition: Dictionary):
 var wet=Rules.new(edition.content)
 assert(Debug.start(wet,"pale_tailrace_brake",Rules.DEFAULT_COMBAT_SEED))
 var receipt=wet.Outcomes.token(draft.index_for("measures"),"yard_armory")
 var north=Vector2i(24,11)
 var control=Vector2i(27,17)
 var level=wet.info()
 assert(wet.terrain(north)=="=" and wet.Flood.imminent(wet))
 wet.story_seen.erase(receipt)
 assert(wet.terrain(north)=="~")
 wet.story_seen.append(receipt)
 var open_state=wet.save_data("battle").duplicate(true)
 var landings=wet.Flood.forecast_landings(wet).map(func(move):return {"id":move.unit.id,"from":move.from,"to":move.to})
 assert(wet.save_data("battle")==open_state)
 assert(landings==[
  {"id":"sera","from":Vector2i(27,15),"to":Vector2i(28,15)},
  {"id":"bram","from":Vector2i(24,15),"to":Vector2i(25,15)},
 ])
 var scout_sight={Vector2i(24,15):true,Vector2i(27,15):true,Vector2i(28,15):true}
 var visible=wet.Flood.drift_plan(wet,wet.Flood.points(level.flood),Vector2i.RIGHT,scout_sight)
 assert(visible.size()==1 and visible[0].unit.id=="sera")
 var queue=Rules.new(edition.content)
 assert(queue.restore_save(open_state)=="battle")
 queue.FieldAssists.place(queue,queue.at(Vector2i(27,15)),Vector2i(25,15))
 var adjacent=queue.Flood.forecast_landings(queue)
 assert(adjacent.size()==2 and adjacent[0].to==Vector2i(26,15) and adjacent[1].to==Vector2i(25,15))
 var flyer=queue.at(Vector2i(27,16))
 flyer.airborne=true
 queue.FieldAssists.place(queue,flyer,Vector2i(26,15))
 assert(queue.Flood.forecast_landings(queue).is_empty())
 for lane in [15,22,-1]:
  var route=level.duplicate(true)
  for y in route.map.size():
   if y!=lane:route.map[y]=route.map[y].substr(0,24)+"~"+route.map[y].substr(25)
  assert(draft.route_between(route,control,[Vector2i(21,13)])==(lane>=0))

 var dry=Rules.new(edition.content)
 assert(dry.import_code(wet.export_code("battle"))=="battle")
 var meret=dry.at(Vector2i(27,16))
 var brake=dry.site_events_at(control)[0]
 var landscape=Scenery.new();landscape.batching_enabled=false
 var map=Node3D.new();root.add_child(map);landscape.landscape(map,dry)
 var handle=map.get_node("SpillwayBrake/Handle")
 assert(is_equal_approx(handle.rotation.z,.27))
 assert(dry.move_unit(meret,control) and dry.complete_site_scene(brake).is_empty())
 assert(dry.wait_unit(meret) and dry.complete_site_scene(brake).diverted)
 landscape.CharterLandscape.refresh_brake(map,dry)
 assert(is_equal_approx(handle.rotation.z,-.75) and not dry.Flood.active(dry))
 assert(dry.Flood.forecast_landings(dry).is_empty())
 var sera=dry.at(Vector2i(27,15))
 var lookout=dry.at(Vector2i(30,15))
 var arena=Node3D.new();root.add_child(arena)
 var context=landscape.combat_context(dry,lookout,sera)
 landscape.battle_landscape(arena,Vector3.ZERO,context)
 assert(context.pale_spillway_braked and is_equal_approx(arena.get_node("SpillwayBrake/Handle").rotation.z,-.75))
 map.free();arena.free()

 var resumed=Rules.new(edition.content)
 assert(resumed.import_code(dry.export_code("battle"))=="battle" and not resumed.Flood.active(resumed))
 assert(resumed.last_surge.is_empty())
 var bram_hp=resumed.at(Vector2i(24,15)).hp
 for game in [wet,resumed]:
  game.begin_enemy_phase();game.next_player_turn()
 assert(wet.last_surge.losses=={"bram":8,"sera":8} and wet.at(Vector2i(25,15)).hp==bram_hp-8)
 assert(wet.last_surge.shifts==landings)
 var swept=Rules.new(edition.content)
 assert(swept.import_code(wet.export_code("battle"))=="battle" and swept.at(Vector2i(28,15)).id=="sera")
 assert(swept.at(Vector2i(25,15)).id=="bram" and swept.last_surge.is_empty())
 assert(resumed.last_surge.is_empty() and resumed.at(Vector2i(24,15)).hp==bram_hp)
 resumed.begin_enemy_phase()
 assert(resumed.at(Vector2i(32,19)).name=="Tailrace relief")
 var testimony=resumed.Outcomes.lines(edition.story,draft.index_for("beacon"),"opening",resumed.story_seen)
 assert(testimony.any(func(line):return line.text.contains("two dry coats")))
 print("PASS: both tailrace crossings, the receipt bridge, eastward drift and eight damage prevented by the visible brake, save transfer, and the note carried to West Beacon")

func escort_route(game,site: Dictionary) -> Array[Vector2i]:
 var path: Array[Vector2i]=[]
 var shelter=game.Civilians.point(site.escort.shelter)
 for step in 16:
  var next=game.Civilians.next_tile(game,site)
  path.append(next)
  if next==shelter:break
  game.civilian_tiles[site.id]=[next.x,next.y]
 game.civilian_tiles.erase(site.id)
 assert(path.back()==shelter)
 return path

func verify_gauge_escort(draft,edition: Dictionary):
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"pale_gauge_keeper",Rules.DEFAULT_COMBAT_SEED))
 var site=game.Civilians.active(game)[0]
 var bridge=Vector2i(9,10)
 var goal=Vector2i(14,10)
 var final_approach=Vector2i(13,10)
 var rider_tile=Vector2i(13,9)
 assert(site.id=="feeder_gauge_house" and game.Civilians.point(site.escort.shelter)==goal)
 var manifest=game.Outcomes.token(draft.index_for("quay"),game.Outcomes.DISPATCH)
 var short=escort_route(game,site)
 var detour=Rules.new(edition.content)
 assert(detour.import_code(game.export_code("battle"))=="battle")
 detour.story_seen.erase(manifest)
 var long=escort_route(detour,site)
 assert(short[0]==bridge and Vector2i(9,8) in long and long.size()==short.size()+4)
 var scenery=Scenery.new();scenery.batching_enabled=false
 var map=Node3D.new();root.add_child(map);scenery.landscape(map,game)
 var outside=Node3D.new();root.add_child(outside);scenery.landscape(outside,detour)
 assert(map.has_node("FeederGaugeHouse/GaugeBoard") and map.has_node("FeederBeamLashings"))
 assert(outside.has_node("FeederGaugeHouse") and not outside.has_node("FeederBeamLashings"))
 var crossing=game.at(Vector2i(11,11)).duplicate();crossing.x=bridge.x;crossing.y=bridge.y
 var lookout=game.living("enemy").filter(func(unit):return unit.name=="Lower lock surveyor")[0].duplicate()
 lookout.x=12;lookout.y=11
 var context=scenery.combat_context(game,crossing,lookout)
 var arena=Node3D.new();root.add_child(arena);scenery.battle_landscape(arena,Vector3.ZERO,context)
 assert(context.pale_feeder_beam and arena.has_node("FeederBeamLashings") and arena.has_node("FeederGaugeHouse/GaugeBoard"))
 map.free();outside.free();arena.free()

 for step in range(short.size()-1):
  game.begin_enemy_phase();game.next_player_turn()
 assert(game.Civilians.position(game,site)==final_approach and game.at(rider_tile).name=="Stone road escort")
 var exposed=Rules.new(edition.content)
 assert(exposed.import_code(game.export_code("battle"))=="battle")
 var sable=game.at(Vector2i(11,11))
 assert(game.move_unit(sable,Vector2i(12,10)) and game.rewind.use(game))
 assert(game.Civilians.position(game,site)==final_approach)
 sable=game.at(Vector2i(11,11))
 assert(game.move_unit(sable,Vector2i(12,10)))
 game.begin_enemy_phase();var escorted=game.next_player_turn()
 exposed.begin_enemy_phase();var unattended=exposed.next_player_turn()
 assert(escorted[0].status=="safe" and unattended[0].status=="taken")
 assert(game.info().objective=="boss" and game.result()=="" and game.valid_save(game.save_data("battle")))
 var beacon=draft.index_for("beacon")
 var received=game.Outcomes.lines(edition.story,beacon,"opening",game.story_seen)
 var missed=exposed.Outcomes.lines(edition.story,beacon,"opening",exposed.story_seen)
 assert(received.any(func(line):return "light the charcoal signal" in line.text))
 assert(missed.any(func(line):return "Write Marta there" in line.text))
 for branch in [game,exposed]:
  branch.living("enemy").filter(func(unit):return unit.get("boss",false))[0].hp=0
  assert(branch.result()=="victory" and branch.finish_chapter() and branch.chapter==beacon)
  branch.trials.flags.fog=true
  branch.start_battle()
 var relays=game.Fog.relay_sites(game.info())
 var lamp=relays.filter(func(site):return site.id=="charcoal_lamp")[0]
 var watcher=game.living("enemy").filter(func(unit):return unit.name=="Charcoal path watcher")[0]
 assert(game.Fog.relay_progress(game,relays)==1 and game.Fog.signal_lit(game,lamp))
 assert(watcher in game.Fog.enemies(game) and not game.unread_site_scene(lamp))
 assert(exposed.Fog.relay_progress(exposed,relays)==0 and not exposed.Fog.known(exposed,exposed.pos(watcher)))
 var resumed=Rules.new(edition.content)
 assert(resumed.import_code(game.export_code("battle"))=="battle" and resumed.Fog.signal_lit(resumed,lamp))
 assert(resumed.Fog.sight(resumed)==game.Fog.sight(game))
 resumed.trials.flags.fog=false;resumed.start_battle()
 assert(not resumed.Fog.signal_lit(resumed,lamp))
 resumed.trials.flags.fog=true;resumed.start_battle()
 assert(resumed.Fog.signal_lit(resumed,lamp))
 print("PASS: Marta’s safe arrival at Pale Weir lights one relay and reveals the watcher at West Beacon. Detention leaves it dark. Transfer and redeployment preserve the correct light.")


func verify_enemy_winch(draft,edition: Dictionary):
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"pale_enemy_winch",Rules.DEFAULT_COMBAT_SEED))
 var surveyor=game.at(Vector2i(11,13))
 var gate=game.site_events_at(Vector2i(8,12))[0]
 var bank=Vector2i(11,12)
 var towpath=Vector2i(9,15)
 var settling=Vector2i(9,12)
 var tactics=Tactics.new()
 assert(gate.id=="settling_gate" and game.Winch.far_bank(gate)==bank)
 assert(game.Winch.enemy_winch_warning(game,gate).begins_with(surveyor.name))
 var before=game.export_code("battle")
 var preview=tactics.preview_enemy_order(game,surveyor)
 assert(preview.action=="lower_drawbridge" and preview.position==bank)
 assert(game.export_code("battle")==before)

 var held=Rules.new(edition.content)
 assert(held.import_code(before)=="battle")
 assert(held.move_unit(held.at(Vector2i(8,15)),towpath))
 held.begin_enemy_phase()
 assert(tactics.plan(held,held.at(Vector2i(11,13))).action!="lower_drawbridge")
 assert(held.terrain(towpath)=="=" and held.terrain(settling)=="~")

 game.trials.flags.enemy_winches=false
 assert(tactics.preview_enemy_order(game,surveyor).action!="lower_drawbridge")
 game.trials.flags.enemy_winches=true
 game.begin_enemy_phase()
 assert(game.Winch.enemy_order(game)[0]==surveyor)
 var order=tactics.plan(game,surveyor)
 assert(order.action=="lower_drawbridge" and order.position==bank)
 assert(tactics.apply_plan(game,surveyor,order).is_empty() and order.lowered_drawbridge)
 assert(game.pos(surveyor)==bank and surveyor.acted)
 assert(game.terrain(towpath)=="~" and game.terrain(settling)=="=")
 assert(game.site_scene_token(gate) in game.story_seen and game.Winch.raised_token(game.chapter,gate.id) in game.story_seen)
 var restored=Rules.new(edition.content)
 assert(restored.import_code(game.export_code("battle"))=="battle" and restored.phase=="enemy")
 assert(restored.at(bank).acted and restored.terrain(towpath)=="~" and restored.terrain(settling)=="=")
 assert(restored.Winch.enemy_winch_warning(restored,gate).is_empty())
 var scenery=Scenery.new();scenery.batching_enabled=false
 var map=Node3D.new();root.add_child(map);scenery.landscape(map,restored)
 assert(map.find_child("EnemyWinch_settling_gate",true,false)!=null)
 assert(is_equal_approx(map.get_node("RaisedDeck_settling_gate/DeckLeaf").rotation.z,game.Winch.RAISED_ANGLE))
 map.free()

 var reopened=Draft.new()
 assert(reopened.decode(draft.encode()).is_empty() and reopened.playtest_problem().is_empty())
 var pale=reopened.data.chapters[draft.index_for("pale_weir")].level
 var operator_gate=pale.site_scenes.filter(func(site):return site.id=="settling_gate")[0]
 assert(operator_gate.floodgate[Rules.Winch.ENEMY_OPERATOR]==surveyor.name)
 operator_gate.floodgate[Rules.Winch.ENEMY_OPERATOR]="Surveyor Noll"
 assert("uniquely named mobile enemy" in reopened.playtest_problem())
 print("PASS: the far winch is forecast without changing the save, an occupied span protects both decks, the enemy action and terrain survive a mid-phase reload, and the editor validates the crew")
