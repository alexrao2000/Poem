extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")

func _initialize():call_deferred("run")

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 var edition=draft.compile()
 assert(draft.playtest_problem().is_empty(),draft.playtest_problem())
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"lantern_outer_berths",Rules.DEFAULT_COMBAT_SEED))
 assert(game.board_size()==Vector2i(36,23) and game.objective_position()==Vector2i(6,4) and game.info().turn_limit==7)
 var crossings=[Vector2i(19,7),Vector2i(12,8),Vector2i(12,14),Vector2i(21,14)]
 for retained in crossings+[Vector2i(-1,-1)]:
  var level=game.info().duplicate(true)
  for closed in crossings:
   if closed!=retained:
    var row=level.map[closed.y]
    level.map[closed.y]=row.substr(0,closed.x)+"~"+row.substr(closed.x+1)
  assert(draft.route_from_deployment(level,Vector2i(16,8))==(retained in crossings),"Each crossing gives a separate route to the outer bell")
 var stations=game.Bells.active(game)
 assert(stations.size()==2 and stations[0].id=="quay_sounder" and game.Bells.remaining(game,stations[0])==2)
 var outer=stations[1]
 assert(outer.id=="outer_storm_bell" and game.Bells.remaining(game,outer)==1)
 var archer=game.living("player").filter(func(unit):return unit.id=="sera")[0]
 var rider=game.living("enemy").filter(func(unit):return unit.name=="Breakwater runner")[0]
 assert(game.Bells.station(game,archer).is_empty() and game.move_unit(archer,game.Bells.point(outer)))
 assert(game.Bells.station(game,archer)==outer and rider in game.Bells.targets(game,archer,outer))
 assert(not Draft.Outcomes.lines(edition.story,18,"opening",game.story_seen).any(func(line):return "tide slate" in line.text))
 var before=rider.hp
 var hits=game.Bells.fire(game,archer,rider)
 assert(hits.size()==1 and hits[0].first_ring and hits[0].damage==before-rider.hp and rider.hp<before)
 assert(game.Bells.fire(game,archer,rider).is_empty() and game.Bells.active(game)==[stations[0]])
 var resumed=Rules.new(edition.content)
 assert(resumed.import_code(game.export_code("battle"))=="battle")
 assert(resumed.Bells.remaining(resumed,outer)==0 and resumed.Bells.remaining(resumed,stations[0])==2)
 assert(Draft.Outcomes.lines(edition.story,18,"opening",resumed.story_seen).any(func(line):return "tide slate" in line.text))
 print("PASS: larger Lantern Quay with four independent approaches to the outer berths, separate bell charges, and the tide slate carried into the next chapter")
 verify_pilots_seal(edition,draft)
 quit()

func verify_pilots_seal(edition: Dictionary,draft):
 var game=Rules.new(edition.content)
 var plank=Vector2i(23,17)
 var wash_receipt=game.Outcomes.token(draft.index_for("kiln"),"wash_valve")
 for use_outer in [true,false]:
  assert(Debug.start(game,"quay_pilots_seal",Rules.DEFAULT_COMBAT_SEED))
  var orders=game.available_site_scenes().filter(func(site):return site.has("shared_order"))
  assert(orders.size()==2 and game.terrain(plank)=="=")
  var meret=game.at(Vector2i(20,17))
  var far=Vector2i(26,17)
  var direct=game.reachable(meret,game.occupied_tiles(),22).get(far)
  game.story_seen.erase(wash_receipt)
  assert(game.terrain(plank)=="~" and game.reachable(meret,game.occupied_tiles(),22).get(far)>direct)
  game.story_seen.append(wash_receipt)
  var chosen=orders[1 if use_outer else 0]
  var refused=orders[0 if use_outer else 1]
  var runner=game.at(Vector2i(27,14) if use_outer else Vector2i(9,7))
  assert(game.move_unit(runner,game.Winch.point(chosen.position)) and game.wait_unit(runner))
  assert(game.complete_site_scene(chosen).intercepted==chosen.stop_reserve)
  var resumed=Rules.new(edition.content)
  assert(resumed.import_code(game.export_code("battle"))=="battle")
  assert(resumed.ReserveOrders.state(resumed,refused)=="assigned_elsewhere")
  assert(refused not in resumed.available_site_scenes() and resumed.terrain(plank)=="=")
  resumed.begin_enemy_phase()
  assert((resumed.at(Vector2i(27,9))==null)==use_outer)
  resumed.next_player_turn();resumed.begin_enemy_phase()
  assert((resumed.at(Vector2i(4,9))==null)!=use_outer)
  assert(resumed.at(Vector2i(29,19)).name=="East mast relief")
  var lines=game.Outcomes.lines(edition.story,draft.index_for("measures"),"opening",resumed.story_seen)
  assert(lines.any(func(line):return line.text.contains("chain fee"))!=use_outer)
  assert(lines.any(func(line):return line.text.contains("cutters’ sealed order"))==use_outer)
 print("PASS: the pilots’ single seal recalls either landing, preserves the choice after transfer and reaches House of Measures with different testimony")
