extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Scenery=preload("res://scripts/scenery.gd")

func _initialize():call_deferred("run")

func unit(game,id: String) -> Dictionary:
 return game.units.filter(func(member):return member.id==id)[0]

func crossing_length(game,start: Vector2i,destination: Vector2i,excluded: Array) -> int:
 var distances={start:0}
 var frontier=[start]
 while not frontier.is_empty():
  var tile: Vector2i=frontier.pop_front()
  if tile==destination:return distances[tile]
  for offset in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
   var neighbor=tile+offset
   if neighbor in excluded or distances.has(neighbor) or game.terrain_profile(neighbor).move==0:continue
   distances[neighbor]=distances[tile]+1
   frontier.append(neighbor)
 return -1

func check_guides(game):
 assert(Debug.start(game,"aqueduct_guide_stair",Rules.DEFAULT_COMBAT_SEED))
 var camp=game.save_data("camp")
 assert(game.valid_save(camp))
 game.start_battle()
 assert(game.terrain(Vector2i(18,16))=="=" and game.movement_path(unit(game,"petra"),Vector2i(16,12)).is_empty())
 assert(game.restore_save(camp)=="camp")
 game.forward_deployment=true
 game.start_battle()
 var petra=unit(game,"petra");var tally=Vector2i(16,12)
 assert(game.pos(petra)==Vector2i(15,13) and game.Flood.due_phase(game)==3)
 assert(game.move_unit(petra,tally))
 var site=game.site_events_at(tally)[0]
 assert(game.site_action_label(site)=="Copy the tally" and game.wait_unit(petra))
 game.complete_site_scene(site)
 var restored=Rules.new(game.content)
 assert(restored.import_code(game.export_code("battle"))=="battle" and restored.site_scene_seen(site))
 assert(restored.rewind.use(restored) and restored.pos(unit(restored,"petra"))==Vector2i(15,13))
 assert(not restored.site_scene_seen(site) and restored.terrain(Vector2i(18,16))=="=")
 print("PASS: the two earned routes coexist, the tally is reachable on turn one, and the crossing survives phase recall")

func check_tailrace(game,story: Dictionary):
 assert(Debug.start(game,"aqueduct_tailrace",Rules.DEFAULT_COMBAT_SEED))
 var before=game.save_data("battle").duplicate(true)
 var lyra=unit(game,"lyra");var petra=unit(game,"petra")
 var token=game.Outcomes.token(6,"embassy_road_camp")
 var crossing=Vector2i(18,16);var entrance=Vector2i(17,16);var landing=Vector2i(19,16)
 assert(game.terrain(crossing)=="=" and crossing_length(game,entrance,landing,[])==2)
 game.story_seen.erase(token)
 assert(game.terrain(crossing)=="~" and crossing_length(game,entrance,landing,[])==6)
 game.story_seen.append(token)
 assert(game.Flood.imminent(game) and game.pos(petra) in game.Flood.points(game.info().flood))
 assert(game.move_unit(lyra,landing) and game.wait_unit(lyra))
 game.begin_enemy_phase();game.next_player_turn()
 assert(game.last_surge.losses[petra.id]==6 and petra.hp==petra.max_hp-6 and lyra.hp==lyra.max_hp)
 game.begin_enemy_phase()
 assert(game.living("enemy").any(func(enemy):return enemy.name=="Counterweight bow" and game.pos(enemy)==Vector2i(26,11)))

 assert(game.restore_save(before)=="battle")
 var bram=unit(game,"bram");var sera=unit(game,"sera")
 assert(game.move_unit(bram,Vector2i(7,1)) and game.wait_unit(bram))
 assert(game.complete_site_scene(game.pending_site_scenes()[0]).diverted and not game.Flood.active(game))
 assert(game.move_unit(sera,Vector2i(23,16)))
 var keeper=game.living("enemy").filter(func(enemy):return enemy.name=="Tailrace keeper")[0]
 assert(game.can_attack(sera,keeper) and game.can_attack(keeper,sera))
 assert(game.wait_unit(sera))
 var plate=game.pending_site_scenes()[0];assert(plate.id=="inspection_mark")
 game.complete_site_scene(plate)
 var restored=Rules.new(game.content)
 assert(restored.import_code(game.export_code("battle"))=="battle" and restored.terrain(crossing)=="=" and not restored.Flood.active(restored))
 assert(restored.Outcomes.lines(story,8,"opening",restored.story_seen).any(func(line):return "telescope stayed warm" in line.text))
 restored.begin_enemy_phase();restored.next_player_turn()
 assert(restored.last_surge.is_empty() and unit(restored,"petra").hp==petra.max_hp)

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty())
 var edition=draft.compile()
 var game=Rules.new(edition.content);game.chapter=7;game.start_battle()
 assert(game.board_size()==Vector2i(36,22) and game.objective_position()==Vector2i(12,4))
 var low_bridge: Array[Vector2i]=[]
 for x in range(7,13):low_bridge.append(Vector2i(x,10))
 var routes=game.Flood.points(game.info().flood)
 assert(routes.size()==19 and low_bridge.all(func(tile):return tile in routes))
 var fork=Vector2i(5,9)
 var landing=Vector2i(12,8)
 var far=Vector2i(16,12)
 var northern_field=[]
 for y in range(7):
  for x in game.board_size().x:northern_field.append(Vector2i(x,y))
 var direct=crossing_length(game,fork,landing,northern_field)
 var bypass=crossing_length(game,fork,landing,northern_field+low_bridge)
 assert(direct>0 and bypass>direct,"The dry gallery stays connected and takes more movement")
 assert(unit(game,"enemy_8").name=="Cistern watch" and not game.Flood.active(game))

 assert(Debug.start(game,"aqueduct_cistern",Rules.DEFAULT_COMBAT_SEED))
 var initial=game.save_data("battle").duplicate(true)
 assert(game.valid_save(initial) and game.Flood.imminent(game))
 var petra=unit(game,"petra")
 var sera=unit(game,"sera")
 var petra_hp=petra.hp
 var sera_hp=sera.hp
 var rng=game.rng.state
 assert(game.pos(petra) in low_bridge and game.pos(sera) not in routes)
 game.begin_enemy_phase();game.next_player_turn()
 assert(game.last_surge.losses[petra.id]==6 and petra.hp==petra_hp-6 and sera.hp==sera_hp)
 assert(game.turn==4 and game.rng.state==rng)

 assert(game.restore_save(initial)=="battle")
 var bram=unit(game,"bram")
 var control=game.Flood.stop_position(game.info())
 assert(game.move_unit(bram,control) and game.wait_unit(bram))
 assert(game.complete_site_scene(game.pending_site_scenes()[0]).diverted)
 assert(not game.Flood.active(game) and game.rng.state==rng)
 game.begin_enemy_phase();game.next_player_turn()
 assert(game.last_surge.is_empty() and unit(game,"petra").hp==petra_hp)
 sera=unit(game,"sera")
 var path=game.movement_path(sera,far)
 assert(not path.is_empty() and path.all(func(tile):return tile not in routes))
 assert(game.move_unit(sera,far) and game.wait_unit(sera))
 var tally=game.pending_site_scenes()[0]
 assert(tally.id=="cistern_tally")
 game.complete_site_scene(tally)
 assert(game.site_scene_token(tally) in game.story_seen)
 var copy=Rules.new(edition.content)
 assert(copy.import_code(game.export_code("battle"))=="battle" and not copy.Flood.active(copy))
 assert(copy.site_scene_token(tally) in copy.story_seen and copy.rng.state==rng)
 var closing=game.Outcomes.lines(edition.story,7,"closing",copy.story_seen)
 assert("cistern list" in closing[-1].text)
 check_guides(game)
 check_tailrace(game,edition.story)
 verify_overflow(game,edition.story)
 print("PASS: 792-tile Old Aqueduct, guide bridge saves four moves, both old surge routes and their cancellation, far inspection record and Starfall continuity, saved cistern tally and Hard reserve")
 quit()

func verify_overflow(game,story: Dictionary):
 assert(Debug.start(game,"aqueduct_overflow",Rules.DEFAULT_COMBAT_SEED))
 var control=Vector2i(30,14)
 var landing=Vector2i(30,10)
 var petra=unit(game,"petra");var lyra=unit(game,"lyra");var sera=unit(game,"sera")
 var gate=game.Winch.control(game,petra)
 var short=game.Winch.water_span(gate)
 var long=game.Winch.lifted_span(gate)
 assert(short.size()==3 and long.size()==3)
 assert(short.all(func(tile):return game.terrain(tile)=="~") and long.all(func(tile):return game.terrain(tile)=="="))
 assert(crossing_length(game,control,landing,[])==12)
 assert(game.Winch.opening_problem(game,gate,control)=="Someone is still on the crossing.")
 assert(game.Winch.lower(game,petra).is_empty() and not petra.acted)
 assert(game.move_unit(lyra,Vector2i(34,14)) and game.wait_unit(lyra))
 assert(game.Winch.lower(game,petra)==gate and petra.acted)
 assert(short.all(func(tile):return game.terrain(tile)=="=") and long.all(func(tile):return game.terrain(tile)=="~"))
 assert(crossing_length(game,control,landing,[])==4)
 var saved=Rules.new(game.content);assert(saved.import_code(game.export_code("battle"))=="battle")
 assert(saved.rewind.use(saved) and saved.terrain(short[0])=="~" and saved.terrain(long[0])=="=")
 assert(saved.pos(unit(saved,"lyra"))==Vector2i(34,12))
 assert(game.move_unit(sera,landing) and game.wait_unit(sera))
 var hp=sera.hp
 game.begin_enemy_phase();game.next_player_turn()
 assert(game.last_surge.losses.sera==6 and sera.hp==hp-6)
 var ledger=Vector2i(32,7)
 assert(game.move_unit(sera,ledger) and game.wait_unit(sera))
 var receipt=game.site_events_at(ledger)[0]
 assert(game.complete_site_scene(receipt).resupplied=="Sera" and sera.potions==2)
 assert(game.Outcomes.lines(story,8,"opening",game.story_seen).any(func(line):return "the millers lost" in line.text))
 var scenery=Scenery.new();scenery.batching_enabled=false
 var field=Node3D.new();root.add_child(field);scenery.landscape(field,game)
 assert(field.get_node("OverflowGaugeHouse").position.z==5)
 var context=scenery.combat_context(game,{"x":31,"y":9},{"x":32,"y":9})
 assert(context.has("overflow_house_x"))
 var arena=Node3D.new();root.add_child(arena);scenery.battle_landscape(arena,Vector3(35,0,0),context)
 assert(arena.has_node("OverflowGaugeHouse") and arena.has_node("OverflowGaugePlatform"))
 field.free();arena.free()
 print("PASS: overflow winch safeguards the occupied deck, exchanges both spans, restores through Phase Recall, floods its shorter landing and earns the ledger and field tonics")
