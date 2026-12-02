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
 assert(game.board_size()==Vector2i(23,15) and game.objective_position()==Vector2i(13,3))
 assert(game.info().objective=="seize" and game.valid_save(game.save_data("battle")))
 for tile in [Vector2i(8,2),Vector2i(8,7),Vector2i(8,12),Vector2i(16,12)]:
  assert(game.terrain(tile)=="=")
 assert(game.enemy_waves.size()==1 and game.enemy_waves[0].unit.name=="Granite courier")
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
 quit()
