extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Scenery=preload("res://scripts/scenery.gd")
const Tactics=preload("res://scripts/tactics.gd")
const Shutdown=preload("helpers/game_shutdown.gd")

func _initialize():call_deferred("run")

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty(),draft.playtest_problem())
 var edition=draft.compile()
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"scribe_ferry_annex",Rules.DEFAULT_COMBAT_SEED) and game.valid_save(game.save_data("battle")))
 assert(game.board_size()==Vector2i(36,24) and game.objective_position()==Vector2i(6,3) and game.info().turn_limit==8)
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
 var saved=game.save_data("battle").duplicate(true)
 var map=Node3D.new();root.add_child(map);scenery.landscape(map,game)
 assert(map.has_node("FerryAnnex/TallyBench") and absf(map.get_node("FerryAnnex").position.x-goal.x)<.5)
 var arena=Node3D.new();root.add_child(arena)
 var context=scenery.combat_context(game,{"x":19,"y":11},{"x":20,"y":10})
 scenery.battle_landscape(arena,Vector3.ZERO,context)
 assert(context.scribe_ferry_annex and arena.has_node("FerryAnnex/TallyBench") and arena.has_node("FerryWater"))
 var horizon=arena.get_node("ScribesFarBank") as MeshInstance3D
 var skyline=horizon.material_override.get_shader_parameter("skyline") as Texture2D
 assert(skyline.get_size()==Vector2(1680,840) and horizon.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
 assert(horizon.mesh.top_radius>35 and not map.has_node("ScribesFarBank") and not arena.has_node("ArenaRidge0"))
 var map_caps=map.find_children("CopingStone","MeshInstance3D",true,false)
 var arena_caps=arena.find_children("CopingStone","MeshInstance3D",true,false)
 assert(not map_caps.is_empty() and arena_caps.size()==96)
 assert(not map.find_children("MooringRing","MeshInstance3D",true,false).is_empty())
 var arena_rings=arena.find_children("MooringRing","MeshInstance3D",true,false)
 assert(arena_rings.size()==8)
 for cap in map_caps+arena_caps:assert(cap.mesh==Scenery.ReadingDesks.canal_cap())
 var water=arena.get_node("FerryWater")
 for ring in arena_rings:assert(absf(ring.global_position.z-water.global_position.z)<water.mesh.size.y*.5)
 assert(game.save_data("battle")==saved)
 map.free();arena.free()
 print("PASS: expanded Scribe’s Close, an independent seven-step ferry escort, guarded and detained outcomes on the next phase, saved testimony, and a matching annex on the map and in the arena")
 verify_compositor(draft,edition)
 verify_skiff(draft,edition)
 await verify_binders_lane(draft)
 quit()

func verify_binders_lane(draft):
 var pale=draft.index_for("pale_weir")
 var scribe=draft.index_for("witness")
 var previous=Draft.new();assert(previous.decode(draft.encode()).is_empty())
 previous.data.chapters[pale].level.erase("ally_talks")
 var outcomes=previous.data.chapters[scribe].outcomes
 outcomes.erase(outcomes.filter(func(beat):return beat.event=="@ally_talk_lead_patch")[0])
 assert(previous.save_signature()=="881c0c108bc610750c89538c6b0ca466334697ecfaa753e467da7c19eacd9c2d")
 var old=Rules.new(previous.compile().content)
 old.chapter=pale;old.deployed=["lyra","ari","bram","ivo"];old.start_battle()
 var app=load("res://main.tscn").instantiate()
 app.settings_path="";root.add_child(app);await process_frame
 var edition=app.roads_between_campaign()
 await Shutdown.dispose(app)
 var game=Rules.new(edition.content)
 assert(game.import_code(old.export_code("battle"))=="battle" and game.layout_signature()==old.layout_signature())
 assert(JSON.parse_string(JSON.stringify(game.units))==JSON.parse_string(JSON.stringify(old.units)))
 assert(game.story_seen==old.story_seen)

 assert(Debug.start(game,"pale_tow_ring",game.DEFAULT_COMBAT_SEED))
 var ring=Vector2i(7,10)
 var ari=game.at(ring)
 var bram=game.at(ring+Vector2i.UP)
 var talks=game.Parley.ally_talks(game)
 assert(talks.size()==1 and talks[0].scene.id=="lead_patch" and game.Parley.can_speak(game,talks[0],ari))
 assert(game.Parley.visible_rendezvous(game,talks)[0].name=="The old tow ring")
 game.FieldAssists.place(game,ari,Vector2i(6,9))
 assert(game.Parley.speak(game,ari,"lead_patch").is_empty() and not ari.acted)
 game.FieldAssists.place(game,ari,ring)
 var scene=game.Parley.speak(game,ari,"lead_patch")
 var token=game.Outcomes.token(pale,"@ally_talk_lead_patch")
 assert(scene.size()==5 and "lead patch" in scene[3].text and token in game.story_seen and ari.acted and not bram.acted)
 var saved=Rules.new(edition.content)
 assert(saved.import_code(game.export_code("battle"))=="battle" and token in saved.story_seen)
 assert(game.rewind.use(game) and token not in game.story_seen and not game.at(ring).acted)
 assert(not game.Parley.speak(game,game.at(ring),"lead_patch").is_empty())

 var level=edition.content.chapters[scribe]
 var brake=game.Outcomes.token(pale,"tail_brake")
 assert(game.forward_approaches(level,[]).is_empty())
 assert(game.forward_approaches(level,[brake]).map(func(route):return route.name)==["Lockkeepers’ landing"])
 assert(game.forward_approaches(level,[brake,token]).map(func(route):return route.name)==["Lockkeepers’ landing","Binders’ lane"])
 assert(game.Outcomes.lines(edition.story,scribe,"opening",game.story_seen).any(func(line):return "upper gate in soft pencil" in line.text))
 assert(not game.Outcomes.lines(edition.story,scribe,"opening",[]).any(func(line):return "upper gate in soft pencil" in line.text))
 assert(Debug.start(saved,"scribe_binders_lane",game.DEFAULT_COMBAT_SEED) and token in saved.story_seen)
 saved.forward_deployment=true;saved.forward_approach_token=token
 saved.start_battle()
 assert(saved.at(Vector2i(25,11)).id=="recruit_sable" and saved.at(Vector2i(25,12)).id=="bram")
 assert(saved.at(Vector2i(6,2)).id=="lyra" and saved.at(Vector2i(5,3)).id=="oren")
 assert(game.import_code(saved.export_code("battle"))=="battle" and game.deployment_approach().token==token)
 print("PASS: the old Pale Weir battle transfers, Ari and Bram’s meeting commits only from the tow ring, and their road deploys exactly two allies beside the compositor’s yard")

func verify_skiff(draft,edition: Dictionary):
 var copy=Draft.new()
 assert(copy.decode(draft.encode()).is_empty() and copy.playtest_problem().is_empty())
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"scribe_annex_skiff",40504))
 var old_position=Vector2i(16,12)
 var bank=Vector2i(16,11)
 var far=Vector2i(18,11)
 var bram=game.at(bank)
 var nessa=game.Civilians.active(game)[0]
 var order=game.Ferries.order(game,bram)
 assert(game.Ferries.boarders(game,order)==[nessa])
 assert(game.Ferries.travel(game,bram,"missing_passenger").is_empty() and not bram.acted)
 var meret=game.at(Vector2i(19,10))
 meret.x=far.x;meret.y=far.y
 assert(game.Ferries.travel(game,bram,nessa.id).is_empty() and not bram.acted)
 meret.x=19;meret.y=10
 var ferry=order.site
 var start=game.export_code("battle")
 var trip=game.Ferries.travel(game,bram,nessa.id)
 assert(trip.civilian_from==old_position and trip.to==far and bram.acted)
 assert(game.Civilians.position(game,nessa)==far and game.Ferries.dock(game,ferry)==far)
 var remembered=game.Civilians.ferry_passage(game.chapter,nessa.id)
 var sheltered=game.Civilians.ferry_shelter(game.chapter,nessa.id)
 assert(remembered in game.story_seen and sheltered not in game.story_seen)
 var resumed=Rules.new(edition.content)
 assert(resumed.import_code(game.export_code("battle"))=="battle")
 assert(resumed.at(far).id=="bram" and resumed.Civilians.position(resumed,nessa)==far)
 var invalid=resumed.save_data("battle").duplicate(true)
 invalid.story_seen.append(sheltered)
 assert(not resumed.valid_save(invalid))
 assert(resumed.rewind.use(resumed) and resumed.Civilians.position(resumed,nessa)==old_position)
 assert(resumed.Ferries.dock(resumed,ferry)==bank and remembered not in resumed.story_seen)
 var walk=Rules.new(edition.content)
 assert(walk.import_code(start)=="battle")
 assert(not walk.Ferries.travel(walk,walk.at(bank)).has("civilian") and walk.Civilians.position(walk,nessa)==old_position)
 for attempt in [game,walk]:
  for phase in 3:
   attempt.begin_enemy_phase();attempt.next_player_turn()
  assert(attempt.result()=="victory" and attempt.finish_chapter() and attempt.chapter==draft.index_for("mill"))
  assert(attempt.valid_save(attempt.save_data("camp")) and remembered not in attempt.story_seen)
  var took_boat=attempt==game
  assert((sheltered in attempt.story_seen)==took_boat)
  var evening=attempt.enemy_formation().filter(func(enemy):return enemy.name=="Outlying levy patrol")[0]
  assert(evening.arrival_turn==(5 if took_boat else 3))
  var lines=attempt.Outcomes.lines(edition.story,attempt.chapter,"opening",attempt.story_seen)
  assert(lines.any(func(line):return line.text.contains("count boats that left yesterday"))==took_boat)
 print("PASS: one action carries a civilian and escort across, blocked berths hold, transfer and recall preserve both passengers, and shelter delays the levy at Mill Gate")

func verify_compositor(draft,edition: Dictionary):
 var saved=Rules.new(edition.content)
 assert(Debug.start(saved,"scribe_press_yard",Rules.DEFAULT_COMBAT_SEED))
 var post=saved.SupplyPosts.sites(saved.info())[0]
 var tile=saved.SupplyPosts.point(post)
 assert(post.id=="spare_type" and saved.SupplyPosts.pending(saved,post))
 for entry in [5,10,19,-1]:
  var level=saved.info().duplicate(true)
  for y in level.map.size():
   if y!=entry:level.map[y]=level.map[y].substr(0,23)+"~"+level.map[y].substr(24)
  assert(draft.route_from_deployment(level,tile)==(entry>=0))
 var lost=Rules.new(edition.content)
 assert(lost.import_code(saved.export_code("battle"))=="battle")
 var linnet=saved.at(tile+Vector2i.LEFT)
 assert(linnet.potions==1 and saved.move_unit(linnet,tile) and saved.wait_unit(linnet))
 assert(saved.complete_site_scene(post).resupplied=="Linnet" and linnet.potions==2)

 var planner=Tactics.new()
 lost.begin_enemy_phase()
 var raider=lost.at(Vector2i(32,16))
 var raid=planner.plan(lost,raider)
 assert(raid.action=="supply_raid" and raid.position==tile)
 assert(planner.apply_plan(lost,raider,raid).is_empty() and lost.SupplyPosts.state(lost,post)=="raided")
 assert(raid.raid_notice.contains("Compositor’s spare type") and lost.site_events_at(tile).is_empty())
 for game in [lost,saved]:
  var resume=Rules.new(edition.content)
  assert(resume.import_code(game.export_code("battle"))=="battle")
  var secured=game==saved
  assert(resume.SupplyPosts.state(resume,post)==("secured" if secured else "raided"))
  var lines=resume.Outcomes.lines(edition.story,draft.index_for("mill"),"opening",resume.story_seen)
  assert(lines.any(func(line):return line.text.contains("same size" if secured else "empty case")))

 var landscape=Scenery.new();landscape.batching_enabled=false
 var map=Node3D.new();root.add_child(map);landscape.landscape(map,saved)
 assert(map.has_node("CompositorYard/PrintingPress") and map.has_node("CompositorYard/TypeTray"))
 assert(map.find_children("FerryCanalOutlet*","MeshInstance3D",false,false).size()==2)
 var tem=saved.at(Vector2i(35,16))
 var foe=saved.at(Vector2i(32,16))
 assert(saved.distance(tem,foe)==3 and saved.can_attack(tem,foe))
 var context=landscape.combat_context(saved,tem,foe)
 var arena=Node3D.new();root.add_child(arena);landscape.battle_landscape(arena,Vector3.ZERO,context)
 assert(arena.has_node("CompositorYard/PrintingPress") and not context.scribe_ferry_annex and not arena.has_node("ScribesFarBank"))
 map.free();arena.free()

 saved.begin_enemy_phase()
 assert(planner.plan(saved,foe).action!="supply_raid")
 saved.next_player_turn();saved.begin_enemy_phase()
 assert(saved.at(Vector2i(33,20)).name=="Print-yard levy")
 print("PASS: three ways into the compositor’s yard, a secured or raided type case, saved openings at Mill Gate, and the actual press in three-tile combat")
