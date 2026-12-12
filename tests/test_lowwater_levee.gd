extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Scenery=preload("res://scripts/scenery.gd")
const Tactics=preload("res://scripts/tactics.gd")
const Lowwater=preload("res://scripts/lowwater_camp.gd")

func _initialize():call_deferred("run")

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty(),draft.playtest_problem())
 var edition=draft.compile()
 var game=Rules.new(edition.content);game.chapter=draft.index_for("lowwater");game.start_battle()
 assert(game.board_size()==Vector2i(34,22) and game.objective_position()==Vector2i(5,4))
 assert(game.info().objective=="defend" and game.info().turn_limit==6)
 assert(game.enemy_waves.size()==4)
 assert(game.enemy_waves.any(func(wave):return wave.turn==2 and wave.phase=="enemy" and wave.unit.name=="Levee patrol"))
 assert(game.info().phase_scenes.any(func(scene):return scene.id=="lower_levee_patrol" and scene.turn==2))

 assert(Debug.start(game,"lowwater_levee",Rules.DEFAULT_COMBAT_SEED) and game.Flood.imminent(game))
 var old_bridge=Vector2i(8,7)
 for x in range(7,12):assert(game.terrain(Vector2i(x,12))=="=")
 assert(game.terrain(old_bridge)=="=" and Vector2i(10,12) in game.Flood.points(game.info().flood))
 var sable=game.living("player").filter(func(unit):return unit.id=="recruit_sable")[0]
 var roll=game.info().site_scenes.filter(func(scene):return scene.id=="west_bank_roll")[0]
 assert(game.move_unit(sable,Vector2i(5,11)) and game.wait_unit(sable))
 assert(roll in game.pending_site_scenes())
 game.complete_site_scene(roll)
 var copy=Rules.new(edition.content)
 assert(copy.import_code(game.export_code("battle"))=="battle")
 assert(game.site_scene_token(roll) in copy.story_seen)
 var opening=game.Outcomes.lines(edition.story,draft.index_for("needle"),"opening",copy.story_seen)
 assert(opening[-1].text.contains("every name read aloud"))

 var scenery=Scenery.new()
 var oren=game.living("player").filter(func(unit):return unit.id=="oren")[0]
 game.begin_enemy_phase()
 var rider=game.at(Vector2i(13,12))
 assert(rider!=null and rider.name=="Levee patrol")
 assert(game.reachable(rider).has(Vector2i(8,12)),"The levee patrol can cross far enough to threaten Oren")
 var patrol_plan=Tactics.new().plan(game,rider)
 assert(patrol_plan.position.y==12 and patrol_plan.position.x<12)
 assert(scenery.combat_context(game,oren,rider).field_setting=="lowwater_camp")
 game.next_player_turn()
 assert(game.last_surge.tiles.has(Vector2i(10,12)) and game.turn==3)
 print("PASS: wide Lowwater retains the landing and timed defense, adds a playable lower levee front, and carries the watch roll to Needle Weir")
 verify_pump_yard(edition,draft)
 verify_pump_crew_approach(edition)
 quit()

func verify_pump_crew_approach(edition: Dictionary):
 for signaled in [false,true]:
  var game=Rules.new(edition.content)
  assert(Debug.start(game,"sun_ring_drainage",472019))
  var bell=game.available_site_scenes()[0]
  var token=game.site_scene_token(bell)
  if signaled:
   var rhea=game.living("player").filter(func(unit):return unit.id=="rhea")[0]
   assert(game.move_unit(rhea,Vector2i(5,11)) and game.wait_unit(rhea))
   assert(game.complete_site_scene(bell).intercepted=="Anchor detail")
  game.at(game.objective_position()).hp=0
  assert(game.result()=="victory" and game.finish_chapter() and game.info().place=="Lowwater Camp")
  var restored=Rules.new(edition.content)
  assert(restored.import_code(game.export_code("camp"))=="camp")
  game=restored
  var approach=game.forward_approach(game.info(),game.story_seen,token)
  var lines=game.Outcomes.lines(edition.story,game.chapter,"opening",game.story_seen)
  assert(lines.any(func(line):return "flat skiff" in line.text)==signaled)
  assert(approach.is_empty()!=signaled and not game.forward_deployment)
  var scenery=Scenery.new();scenery.batching_enabled=false
  var map=Node3D.new();root.add_child(map);scenery.landscape(map,game)
  assert(map.has_node("PumpCrewLanding")==signaled)
  if not signaled:map.free();continue
  var shore=Lowwater.pump_shore(game)
  assert(game.terrain(shore.water)=="~" and game.terrain(shore.bank) not in ["~","=","#"])
  assert(map.has_node("PumpCrewLanding/LowwaterRescueSkiff") and map.has_node("PumpCrewLanding/LowwaterMooring"))
  map.free()
  assert(approach.name=="Pump crew’s landing" and approach.positions.map(game.Winch.point)==[Vector2i(16,17),Vector2i(17,18)])
  game.forward_deployment=true;game.forward_approach_token=token
  game.trials.flags.supply_raids=true;game.trials.flags.tactical_rewind=true
  game.deployed=["lyra","oren","sera","mara","tarin","ivo"]
  assert(game.set_formation_order(game.deployed))
  game.start_battle()
  assert(game.at(Vector2i(3,2)).id=="lyra" and game.at(Vector2i(16,17)).id=="tarin")
  var ivo=game.at(Vector2i(17,18))
  assert(ivo.id=="ivo" and game.movement_path(ivo,Vector2i(19,18))==[Vector2i(17,18),Vector2i(18,18),Vector2i(19,18)])
  for bearing in [1.0,-1.0]:
   var context=scenery.combat_context(game,ivo,{"x":17,"y":17},bearing)
   assert(context.has("lowwater_pump_x") and not context.has("lowwater_landing_x"))
   var arena=Node3D.new();root.add_child(arena);scenery.battle_landscape(arena,Vector3.ZERO,context)
   var skiff=arena.get_node("PumpCrewLanding/LowwaterRescueSkiff")
   assert(absf(skiff.position.x)>=3.45 and absf(skiff.position.x)<=4.41 and skiff.position.z<-5.0)
   arena.free()
  assert(game.move_unit(ivo,Vector2i(19,18)) and game.wait_unit(ivo))
  var cache=game.SupplyPosts.sites(game.info())[0]
  game.complete_site_scene(cache)
  assert(game.SupplyPosts.state(game,cache)=="secured")
  assert(game.import_code(game.export_code("battle"))=="battle" and game.deployment_approach().token==token)
  assert(game.rewind.use(game) and game.at(Vector2i(17,18)).id=="ivo" and game.SupplyPosts.state(game,cache)=="pending")
 print("PASS: the Sun Engine signal earns two starts by Lowwater medicine, the skiff appears in both views, and recall keeps the route while restoring the boxes")

func verify_pump_yard(edition: Dictionary,draft):
 var game=Rules.new(edition.content)
 for secured in [true,false]:
  assert(Debug.start(game,"lowwater_pump_yard",Rules.DEFAULT_COMBAT_SEED))
  var sable=game.at(Vector2i(18,18))
  var oren=game.at(Vector2i(7,18))
  var site=game.SupplyPosts.sites(game.info())[0]
  var yard=game.SupplyPosts.point(site)
  var bridge=Vector2i(11,18)
  var hp=oren.hp
  assert(yard==Vector2i(19,18) and sable.potions==0)
  for x in range(8,15):assert(game.terrain(Vector2i(x,18))=="=")
  for x in range(11,15):assert(Vector2i(x,18) in game.Flood.points(game.info().flood))
  assert(game.move_unit(oren,bridge) and game.wait_unit(oren))
  if secured:
   assert(game.move_unit(sable,yard) and game.wait_unit(sable))
   assert(game.complete_site_scene(site).has("resupplied") and sable.potions==2)
  game.begin_enemy_phase()
  var raider=game.at(Vector2i(22,18))
  var relief=game.at(Vector2i(19,20))
  assert(game.at(game.objective_position()).id=="lyra" and game.turn==5)
  assert(raider.name=="Pump-yard raider" and relief.name=="Marsh relief")
  var planner=Tactics.new()
  var choice=planner.plan(game,raider)
  if secured:
   assert(choice.action!="supply_raid" and game.SupplyPosts.state(game,site)=="secured")
  else:
   assert(choice.action=="supply_raid" and choice.position==yard)
   assert(planner.apply_plan(game,raider,choice).is_empty() and game.SupplyPosts.state(game,site)=="raided")
  game.next_player_turn()
  assert(game.turn==6 and oren.hp==hp-6 and bridge in game.last_surge.tiles)
  var reopened=Rules.new(edition.content)
  assert(reopened.import_code(game.export_code("battle"))=="battle")
  var opening=game.Outcomes.lines(edition.story,draft.index_for("needle"),"opening",reopened.story_seen)
  assert(opening.any(func(line):return line.text.contains("from the pump yard"))==secured)
  assert(opening.any(func(line):return line.text.contains("grandmother’s name"))!=secured)
 print("PASS: the marsh bridge surges, the phase-five relief arrives, and the pump-yard provisions reach Needle Weir or the Ward’s wagon")
