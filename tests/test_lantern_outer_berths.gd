extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Settings=preload("res://scripts/campaign_settings.gd")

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
 verify_grain_barge(edition,draft)
 quit()

func verify_grain_barge(edition: Dictionary,draft):
 var harbor=draft.index_for("quay")
 var default_landing=Vector2i(8,8)
 var east_gangway=Vector2i(21,5)
 var book=Rules.Outcomes.token(draft.index_for("kiln"),"kiln_deliveries")
 for read_book in [false,true]:
  var game=Rules.new(edition.content)
  assert(Debug.start(game,"kiln_tally_pen",2197))
  var order=game.info().site_scenes.filter(func(site):return site.id=="kiln_deliveries")[0]
  if read_book:
   assert(game.wait_unit(game.at(Vector2i(9,7))))
   assert(game.complete_site_scene(order).intercepted=="Night watch")
  for commander in game.standing_commanders():commander.hp=0
  assert(game.result()=="victory" and game.finish_chapter() and game.chapter==harbor)
  assert((book in game.story_seen)==read_book)
  var notice="Contract swords · Enemy phase 5 at (21, 5) · Delayed from phase 3"
  assert((notice in Settings.preparation_lines(game))==read_book)
  var lines=Rules.Outcomes.lines(edition.story,harbor,"opening",game.story_seen)
  assert(lines.any(func(line):return "fifth bell" in line.text)==read_book)
  game.start_battle()
  var landing=east_gangway if read_book else default_landing
  var due=5 if read_book else 3
  var reserve=game.enemy_waves.filter(func(wave):return wave.unit.name=="Contract swords")[0]
  assert(reserve.turn==due and game.pos(reserve.unit)==landing)
  assert(game.ReserveOrders.diverted_approaches(game).has(east_gangway)==read_book)
  var resume=Rules.new(edition.content)
  assert(resume.import_code(game.export_code("battle"))=="battle")
  resume.turn=due-1;resume.begin_enemy_phase()
  assert(resume.at(landing)==null)
  resume.next_player_turn();resume.begin_enemy_phase()
  assert(resume.at(landing).name=="Contract swords")
 for send_outer_order in [false,true]:
  var game=Rules.new(edition.content)
  assert(Debug.start(game,"quay_grain_barge",2197))
  var runner=game.at(Vector2i(27,14) if send_outer_order else Vector2i(9,7))
  var post=Vector2i(27,13) if send_outer_order else Vector2i(10,7)
  assert(game.move_unit(runner,post) and game.wait_unit(runner))
  var order=game.site_events_at(post)[0]
  assert(game.complete_site_scene(order).intercepted==order.stop_reserve)
  game.begin_enemy_phase()
  var swords=game.at(east_gangway)
  assert(swords.name=="Contract swords" and game.reserve_waiting(swords))
  assert((game.at(Vector2i(27,9))==null)==send_outer_order)
 print("PASS: reading the kiln book changes the next chapter’s arrival through a save; both seal choices still leave the Contract swords at the east gangway")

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
  var next=draft.index_for("measures")
  var lines=game.Outcomes.lines(edition.story,next,"opening",resumed.story_seen)
  assert(lines.any(func(line):return line.text.contains("chain fee"))!=use_outer)
  assert(lines.any(func(line):return line.text.contains("cutters’ sealed order"))==use_outer)
  resumed.advance_chapter()
  assert(resumed.chapter==next)
  var approach=resumed.forward_approach(resumed.info(),resumed.story_seen)
  assert(approach.is_empty()==use_outer)
  assert(resumed.local_companies().get(Vector2i(6,3),"")==("Outer Pilots" if use_outer else ""))
  if not use_outer:verify_wicket(resumed,edition)
 print("PASS: the seal recalls either landing and commits a distinct benefit at the House of Measures. The inner order opens a new route to the roster, and the outer pilots hold the west scales.")

func verify_wicket(game,edition: Dictionary):
 var company=["lyra","oren","sera","recruit_meret","recruit_sable","recruit_jory"]
 game.deployed=company
 assert(game.set_formation_order(company))
 game.forward_deployment=true;game.start_battle()
 var gate=Vector2i(21,9);var latch=Vector2i(22,9);var roster=Vector2i(18,7)
 var sable=game.at(Vector2i(23,9));var jory=game.at(Vector2i(22,8))
 assert(sable.id=="recruit_sable" and jory.id=="recruit_jory")
 assert(game.living("player").filter(func(unit):return game.pos(unit).x<=2).size()==4)
 var site=game.site_events_at(latch)[0]
 var scenery=preload("res://scripts/scenery.gd").new();scenery.batching_enabled=false
 var before=Node3D.new();root.add_child(before);scenery.landscape(before,game)
 assert(is_zero_approx(before.get_node("ClerksWicket/WicketLeaf").rotation.y))
 before.free()
 assert(game.terrain(gate)=="#" and game.movement_path(jory,roster).is_empty())
 assert(game.move_unit(sable,latch) and game.wait_unit(sable) and game.complete_site_scene(site).opened==site.opens_tile)
 assert(game.terrain(gate)=="p" and gate in game.movement_path(jory,roster))
 var after=Node3D.new();root.add_child(after);scenery.landscape(after,game)
 assert(is_equal_approx(after.get_node("ClerksWicket/WicketLeaf").rotation.y,PI*.5))
 after.free()
 assert(game.move_unit(jory,roster) and game.wait_unit(jory))
 var record=game.site_events_at(roster)[0]
 game.complete_site_scene(record)
 assert(game.site_scene_token(record) in game.story_seen)
 var resumed=Rules.new(edition.content)
 assert(resumed.import_code(game.export_code("battle"))=="battle" and resumed.terrain(gate)=="p")
 assert(resumed.at(roster).id==jory.id)
 assert(resumed.rewind.use(resumed) and resumed.terrain(gate)=="#")
 assert(resumed.at(Vector2i(22,8)).id==jory.id and resumed.site_scene_token(record) not in resumed.story_seen)
