extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Scenery=preload("res://scripts/scenery.gd")

func _initialize():call_deferred("run")

func unit(game,id: String) -> Dictionary:
 return game.units.filter(func(member):return member.id==id)[0]

func verify_earlier_hard_reserves(content):
 for fixture in [[13,"Flood ward Arcanist","Levee patrol","enemy_6"],[14,"Southern winch crew","Tailrace keeper","enemy_5"],[15,"Toll captain","Southfold guard","enemy_6"],[16,"West kiln swords","Ash-bank watch","enemy_5"],[17,"Shipboard signaler","Breakwater runner","enemy_7"],[18,"Lower court relief","Seal-yard bailiff","enemy_6"],[19,"Stone road escort","Lower lock surveyor","enemy_5"],[20,"Ridge flankers","Charcoal path watcher","enemy_6"],[21,"Ward relief Arcanist","Ferry warrant runner","enemy_7"],[22,"Mobile field surgeon","Grain cart rider","enemy_6"],[24,"Ward map escort","Plate vault examiner","enemy_5"]]:
  var game=Rules.new(content);game.chapter=fixture[0];game.trials.flags.hard_campaign=true;game.start_battle()
  var previous=game.save_data("battle").duplicate(true)
  previous.units=previous.units.filter(func(member):return member.name!=fixture[2])
  previous.enemy_waves=previous.enemy_waves.filter(func(wave):return wave.unit.name!=fixture[2])
  var reserve=previous.enemy_waves.filter(func(wave):return wave.unit.name==fixture[1])[0]
  reserve.unit.id=fixture[3]
  assert(game.restore_save(previous)=="battle")
  assert(game.import_code(game.export_code("battle"))=="battle")
  game.turn=reserve.turn;game.begin_enemy_phase()
  var arrived=game.at(Vector2i(reserve.unit.x,reserve.unit.y))
  assert(arrived!=null and arrived.id==fixture[3] and arrived.name==fixture[1])
  reserve.unit.x+=1
  assert(not game.valid_save(previous),"A moved reserve cannot match the older authored reinforcement")

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty(),draft.playtest_problem())
 var edition=draft.compile()
 verify_earlier_hard_reserves(edition.content)
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"needle_tailrace",Rules.DEFAULT_COMBAT_SEED))
 assert(game.board_size()==Vector2i(35,23) and game.objective_position()==Vector2i(13,3))
 assert(game.info().objective=="seize" and game.valid_save(game.save_data("battle")))
 for tile in [Vector2i(8,2),Vector2i(8,7),Vector2i(8,12),Vector2i(16,12)]:
  assert(game.terrain(tile)=="=")
 assert(game.enemy_waves.map(func(wave):return wave.unit.name)==["Granite courier","Assessment riders"])
 var level=game.info().duplicate(true)
 level.map[2]=level.map[2].substr(0,8)+"~"+level.map[2].substr(9)
 level.map[7]=level.map[7].substr(0,8)+"~"+level.map[7].substr(9)
 assert(draft.route_from_deployment(level,game.objective_position()))

 var gate=game.Barriers.closed(game)[0]
 var grate=Vector2i(12,12)
 var court=Vector2i(13,12)
 var sable=unit(game,"recruit_sable")
 var rng=game.rng.state
 assert(gate.id=="tailrace_grate" and game.terrain(grate)=="#")
 assert(game.Barriers.point(gate)==grate and game.movement_path(sable,court).is_empty())
 assert(game.Barriers.strike(game,unit(game,"mara"),gate.id).left==1)
 var castle=Rules.new(edition.content)
 assert(castle.import_code(game.export_code("battle"))=="battle")
 assert(castle.Barriers.remaining(castle,gate)==1 and castle.terrain(grate)=="#")
 assert(game.Barriers.strike(game,unit(game,"sera"),gate.id).left==0 and game.terrain(grate)=="p")
 assert(grate in game.movement_path(sable,court) and game.move_unit(sable,court))
 assert(game.can_attack(sable,unit(game,"enemy_5")) and game.rng.state==rng)
 assert(castle.import_code(game.export_code("battle"))=="battle" and castle.terrain(grate)=="p")
 assert("Ada tries the old key" in game.Outcomes.lines(edition.story,14,"closing",castle.story_seen)[-1].text)
 var field=Node3D.new();root.add_child(field)
 var scenery=Scenery.new();scenery.batching_enabled=false
 scenery.landscape(field,castle)
 assert(field.get_node("FieldBarrier_tailrace_grate").has_node("SurvivingPost"))
 field.queue_free();await process_frame
 print("PASS: Needle Weir has a third route without the original catwalks, a saved two-action grate breach and a closing scene for Ada’s key")
 verify_lockhouses(edition,draft)
 quit()

func verify_lockhouses(edition: Dictionary,draft):
 var game=Rules.new(edition.content)
 var bridge=Vector2i(16,17)
 var cargo=game.Outcomes.token(draft.index_for("lowwater"),"pump_yard_cache")
 for provisioned in [true,false]:
  game.chapter=draft.index_for("needle")
  game.trials.flags.civilians=true
  game.story_seen=[cargo] if provisioned else []
  game.start_battle()
  assert(game.terrain(bridge)==("=" if provisioned else "~") and game.terrain(Vector2i(16,21))=="=")
  var site=game.Civilians.active(game)[0]
  var steps=0;var crossed=false
  while steps<15 and not game.Civilians.active(game).is_empty():
   var next=game.Civilians.next_tile(game,site)
   crossed=crossed or next==bridge
   game.begin_enemy_phase();game.next_player_turn()
   steps+=1
  assert(game.site_scene_token(site) in game.story_seen and crossed==provisioned)
  assert(steps==(6 if provisioned else 14))

 for guard_neri in [true,false]:
  assert(Debug.start(game,"needle_lockhouses",Rules.DEFAULT_COMBAT_SEED))
  var site=game.Civilians.active(game)[0]
  var bram=unit(game,"bram")
  var sable=unit(game,"recruit_sable")
  var receipt=game.available_site_scenes().filter(func(scene):return scene.id=="assessment_receipts")[0]
  if guard_neri:
   assert(game.move_unit(bram,Vector2i(27,16)) and game.wait_unit(bram))
   assert(game.complete_site_scene(receipt).intercepted=="Assessment riders")
   assert(game.move_unit(sable,Vector2i(18,17)) and game.wait_unit(sable))
  game.begin_enemy_phase()
  var bailiff=game.at(Vector2i(21,19))
  assert(bailiff.name=="Lockhouse bailiff")
  var planner=preload("res://scripts/tactics.gd").new()
  var choice=planner.plan(game,bailiff)
  planner.apply_plan(game,bailiff,choice)
  var updates=game.next_player_turn()
  if guard_neri:
   assert(updates[0].status=="moving" and updates[0].to==Vector2i(18,17))
   game.begin_enemy_phase()
   assert(game.next_player_turn()[0].status=="safe")
  else:
   assert(updates[0].status=="taken")
   game.begin_enemy_phase()
   assert(game.at(Vector2i(30,17)).name=="Assessment riders")
   game.next_player_turn()
  var reopened=Rules.new(edition.content)
  assert(reopened.import_code(game.export_code("battle"))=="battle")
  var opening=game.Outcomes.lines(edition.story,draft.index_for("bent_mile"),"opening",reopened.story_seen)
  assert(opening.any(func(line):return line.text.contains("recognize two crosses"))==guard_neri)
  assert(opening.any(func(line):return line.text.contains("tried to erase"))!=guard_neri)
  assert(opening.any(func(line):return line.text.contains("second receipt"))==guard_neri)
 var scenery=Scenery.new();scenery.batching_enabled=false
 var world=Node3D.new();root.add_child(world)
 scenery.landscape(world,game)
 var house=world.get_node("NeedleLockhouse")
 assert(house.has_node("ShelterLantern/LanternPaper") and house.has_node("ShelterBench"))
 var arena=Node3D.new();root.add_child(arena)
 var near=scenery.combat_context(game,{"x":18,"y":17},{"x":18,"y":19})
 scenery.battle_landscape(arena,Vector3.ZERO,near)
 assert(arena.has_node("NeedleLockhouse/ShelterLantern/LanternPaper"))
 var landing=arena.get_node("NeedleLockhouseLanding")
 assert(is_equal_approx(landing.position.y+landing.scale.y*.5,arena.get_node("NeedleLockhouse").position.y))
 var upstream=scenery.combat_context(game,{"x":12,"y":3},{"x":13,"y":4})
 assert(not upstream.has("needle_lockhouse_x"))
 arena.free();world.free()
 print("PASS: the provisioned crossing cuts Neri’s trip from fourteen phases to six, the bailiff can detain him, and the saved ferry book and receipts change the Bent Mile")
