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
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"scribe_ferry_annex",Rules.DEFAULT_COMBAT_SEED) and game.valid_save(game.save_data("battle")))
 assert(game.board_size()==Vector2i(23,16) and game.objective_position()==Vector2i(6,3) and game.info().turn_limit==8)
 assert(game.Readings.stations(game.info()).size()==3 and game.Readings.heard(game,game.Readings.stations(game.info()))==0)
 var site=game.Civilians.active(game)[0]
 var goal=game.Civilians.point(site.escort.shelter)
 assert(site.id=="late_ferry_clerk" and game.Civilians.position(game,site)==Vector2i(19,10))
 var journey=Rules.new(edition.content)
 journey.chapter=game.chapter;journey.trials.flags.civilians=true;journey.start_battle()
 var crossed=false
 for step in 7:
  var update=journey.Civilians.advance(journey)[0]
  crossed=crossed or update.to in [Vector2i(17,12),Vector2i(18,12)]
  assert(update.status==("safe" if step==6 else "moving"))
 assert(crossed and journey.Civilians.active(journey).is_empty())

 var checkpoint=game.export_code("battle")
 assert(journey.import_code(checkpoint)=="battle")
 var guard=journey.living("player").filter(func(unit):return unit.id=="bram")[0]
 assert(journey.move_unit(guard,Vector2i(19,13)))
 journey.begin_enemy_phase()
 assert(journey.next_player_turn()[0].status=="taken")
 game.begin_enemy_phase()
 assert(game.next_player_turn()[0].status=="safe" and game.result().is_empty())
 var taken=game.Civilians.taken(game.chapter,site.id)
 var sheltered=game.site_scene_token(site)
 assert(sheltered in game.story_seen and taken not in game.story_seen and taken in journey.story_seen)
 var restored=Rules.new(edition.content)
 assert(restored.import_code(game.export_code("battle"))=="battle" and sheltered in restored.story_seen)
 var mill=draft.index_for("mill")
 assert(Draft.Outcomes.lines(edition.story,mill,"opening",restored.story_seen).any(func(line):return "first unscheduled trip" in line.text))
 assert(Draft.Outcomes.lines(edition.story,mill,"opening",journey.story_seen).any(func(line):return "receipt for one plank" in line.text))

 var scenery=Scenery.new();scenery.batching_enabled=false
 var map=Node3D.new();root.add_child(map);scenery.landscape(map,game)
 assert(map.has_node("FerryAnnex/TallyBench") and absf(map.get_node("FerryAnnex").position.x-goal.x)<.5)
 var arena=Node3D.new();root.add_child(arena)
 var context=scenery.combat_context(game,{"x":19,"y":11},{"x":20,"y":10})
 scenery.battle_landscape(arena,Vector3.ZERO,context)
 assert(context.scribe_ferry_annex and arena.has_node("FerryAnnex/TallyBench") and arena.has_node("FerryWater"))
 map.free();arena.free()
 print("PASS: expanded Scribe’s Close, an independent seven-step ferry escort, guarded and detained outcomes on the next phase, saved testimony, and a matching annex on the map and in the arena")
 quit()
