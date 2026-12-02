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
 assert(game.board_size()==Vector2i(22,16) and game.objective_position()==Vector2i(6,4) and game.info().turn_limit==7)
 var crossings=[Vector2i(19,7),Vector2i(12,8),Vector2i(12,14)]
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
 print("PASS: larger Lantern Quay with three independent approaches to the outer berths, separate bell charges, and the tide slate carried into the next chapter")
 quit()
