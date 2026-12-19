extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Reach=preload("res://scripts/action_range.gd")
const Camera=preload("res://scripts/combat_camera.gd")
const Encounters=preload("res://scripts/debug_encounters.gd")
const TemMotion=preload("res://scripts/tem_bow_motion.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
const BEND=Vector2i(30,13)
const LOOKOUT=Vector2i(34,13)

func _initialize():call_deferred("run")

func run():
 var app=load("res://main.tscn").instantiate()
 app.settings_path="";app.save_path="/private/tmp/poem-long-sight-%d.json"%Time.get_ticks_usec()
 root.add_child(app);await process_frame
 var content=app.roads_between_campaign().content
 var game=Rules.new(content)
 assert(Debug.start(game,"beacon_long_sight",14017))
 var tem=game.at(BEND);var lookout=game.at(LOOKOUT)
 var state=game.save_data("battle").duplicate(true)
 verify_bow_range_accuracy(content,state)
 var rng=game.rng.state
 assert(tem.promotion=="sharpshooter" and lookout.name=="Ladder lookout")
 assert(game.Fog.known(game,LOOKOUT) and game.distance(tem,lookout)==4 and game.valid_save(state))
 assert(game.long_sight_range(tem)==4 and game.can_attack(tem,lookout))
 var from_here=Reach.tiles(game,tem,{BEND:0})
 assert(from_here.has(LOOKOUT) and not from_here.has(BEND+Vector2i.RIGHT))
 var after_move=Reach.tiles(game,tem,{BEND+Vector2i.RIGHT:1})
 assert(after_move.has(LOOKOUT) and not after_move.has(LOOKOUT+Vector2i.RIGHT))
 var forecast=game.forecast(tem,lookout)
 assert(forecast.long_sight==4 and not forecast.counter and forecast.hit>=5)
 assert(game.save_data("battle")==state and game.rng.state==rng)
 var copy=Rules.new(content)
 assert(copy.import_code(game.export_code("battle"))=="battle")
 var archer=copy.at(BEND);var target=copy.at(LOOKOUT)
 copy.trials.flags.long_sight=false
 var ordinary=copy.forecast(archer,target)
 assert(not copy.can_attack(archer,target) and copy.combat(archer,target).is_empty())
 assert(forecast.hit==ordinary.hit-copy.Skills.LONG_SIGHT_HIT_PENALTY and forecast.damage==ordinary.damage)
 copy.trials.flags.skill_assignment=true
 var student=copy.roster.filter(func(unit):return unit.id==archer.id)[0]
 assert(copy.Skills.toggle(copy,student,"long_sight"))
 archer.assigned_skills=student.assigned_skills.duplicate()
 assert(copy.can_attack(archer,target))
 assert(copy.move_unit(archer,BEND+Vector2i.RIGHT))
 var closer=copy.forecast(archer,target)
 assert(copy.can_attack(archer,target) and closer.counter and not closer.has("long_sight"))
 assert(copy.long_sight_range(archer)==0 and not Reach.tiles(copy,archer,{copy.pos(archer):0}).has(LOOKOUT+Vector2i.RIGHT))
 var moved=Rules.new(content)
 assert(moved.import_code(copy.export_code("battle"))=="battle" and moved.long_sight_range(moved.at(BEND+Vector2i.RIGHT))==0)
 assert(game.begin_enemy_phase().is_empty() and game.long_sight_range(tem)==0)
 assert(game.restore_save(state)=="battle")
 assert(game.move_unit(game.at(BEND),BEND) and game.can_attack(game.at(BEND),game.at(LOOKOUT)))
 var earlier=state.duplicate(true)
 earlier.trials.flags.erase("long_sight")
 earlier.rewind.opening.trials.flags.erase("long_sight")
 assert(game.restore_save(earlier)=="battle" and not game.trials.flags.long_sight)
 assert(not game.can_attack(game.at(BEND),game.at(LOOKOUT)))
 assert(game.restore_save(state)=="battle")
 verify_support(game)
 assert(game.restore_save(state)=="battle")
 tem=game.at(BEND);lookout=game.at(LOOKOUT)
 var uses=game.Wear.remaining(game,tem,game.item_for(tem))
 var health=tem.hp
 app.game=game;app.preferences.values.auto_end=false;app.preferences.values.combat="all"
 app.make_map();app.show_battle()
 app.click_tile(BEND)
 assert(app.side.get_node("LongSightReady").text.contains("4 tiles"))
 app.click_tile(LOOKOUT)
 var cue=app.side.get_node("LongSightForecast")
 assert(cue.text.contains("4 tiles") and cue.text.contains("−20 Hit"))
 var samples={"sighted":false,"flight":false,"impact":false}
 var watch=func():
  if not app.stage.visible:return
  var actors=app.stage.get_children().filter(func(node):return node.has_method("socket_position") and node.kind=="bow")
  var directors=app.stage.get_children().filter(func(node):return node is Camera)
  if actors.size()!=2 or directors.is_empty():return
  var director=directors[0]
  var frame_bounds=app.camera.get_viewport().get_visible_rect().grow(-8)
  if director.subject_coverage.is_equal_approx(Vector2(1,0)) and actors[0].pose_name=="windup" and actors[0].equipment.draw>.98:
   for socket in ["gaze","projectile"]:
    assert(frame_bounds.has_point(app.camera.unproject_position(actors[0].socket_position(socket))))
   samples.sighted=true
  var flight=app.stage.get_node_or_null("CombatProjectile")
  if flight==null:
   if samples.flight and director.subject_coverage.is_equal_approx(Vector2(0,1)) and director.focus.distance_to(actors[1].position)<1.8:
    samples.impact=true
   return
  assert(flight.kind=="bow")
  assert(flight.origin.distance_to(flight.destination)>8.5)
  assert(director.subject_coverage.is_equal_approx(Vector2.ONE))
  for point in [flight.origin,flight.destination]:assert(frame_bounds.has_point(app.camera.unproject_position(point)))
  assert(is_equal_approx(actors[0].global_position.distance_to(actors[1].global_position),2*Camera.archery_spacing(4)))
  samples.flight=true
 process_frame.connect(watch)
 await app.player_attack()
 process_frame.disconnect(watch)
 assert(samples.sighted and samples.flight and samples.impact and app.world.visible and not app.stage.visible)
 assert(tem.acted and tem.hp==health and game.Wear.remaining(game,tem,game.item_for(tem))==uses-forecast.hit_count)
 assert(game.rewind.use(game) and game.long_sight_range(game.at(BEND))==4)
 await verify_ordinary_draw(app)
 await Shutdown.dispose(app)
 print("PASS: Long sight projects only from a held position, survives transfer, charges normal wear, preserves ordinary assists and flies four tiles in a full exchange")
 quit()

func verify_ordinary_draw(app: Node):
 var game=app.game
 app.preferences.values.character_models="revised"
 for item in ["scout_bow","longbow"]:
  var setup=Encounters.start_recruit(game,"recruit_tem","",309,item)
  assert(not setup.is_empty())
  app.make_map();app.show_battle();app.busy=true
  var tem=game.units.filter(func(unit):return unit.id==setup.actor)[0]
  var target=game.units.filter(func(unit):return unit.id==setup.target)[0]
  var range_tiles=game.distance(tem,target)
  var lane=Camera.archery_spacing(range_tiles)*2.0
  var prior=game.save_data("battle").duplicate(true);var view=app.map_navigation.capture_view();var rng=game.rng.state
  var samples={"draw_frames":0,"flight":false,"impact":false,"held_at":0,"held_ms":0}
  var watch=func():
   if not app.stage.visible:return
   var directors=app.stage.get_children().filter(func(node):return node is Camera)
   if directors.is_empty():return
   var director=directors[0]
   var actor=director.subjects.filter(func(node):return node.get("model")!=null and node.model.get_meta("company_art","")=="recruit_tem")[0]
   var defender=director.subjects.filter(func(node):return node!=actor)[0]
   if actor.pose_name=="windup" and actor.equipment.draw>.98:
    assert(actor.player.assigned_animation==TemMotion.CLIP and absf(app.camera.fov-44.0)<.08)
    var index=director.subjects.find(actor)
    assert(director.subject_coverage[index]==1.0 and director.subject_coverage[1-index]==0.0)
    var bounds=app.camera.get_viewport().get_visible_rect().grow(-8)
    var bow=actor.equipment.get_node("Weapon")
    for point in [actor.position,actor.socket_position("gaze"),bow.get_node("BowStringTop").global_position,bow.get_node("BowStringBottom").global_position]:
     assert(bounds.has_point(app.camera.unproject_position(point)))
    var height=app.camera.unproject_position(actor.position).distance_to(app.camera.unproject_position(actor.socket_position("gaze")))
    assert(height>bounds.size.y*.32 and not actor.equipment.projectile_spent)
    if samples.held_at==0:samples.held_at=Time.get_ticks_msec()
    samples.held_ms=Time.get_ticks_msec()-samples.held_at
    samples.draw_frames+=1
   var projectile=app.stage.get_node_or_null("CombatProjectile")
   if projectile!=null:
    assert(projectile.kind=="bow" and director.subject_coverage.is_equal_approx(Vector2.ONE))
    assert(absf(actor.position.distance_to(defender.position)-lane)<.001 and projectile.origin.distance_to(projectile.destination)>lane-2.0)
    var bounds=app.camera.get_viewport().get_visible_rect().grow(-8)
    for point in [projectile.origin,projectile.destination,actor.socket_position("gaze"),defender.socket_position("gaze")]:
     assert(bounds.has_point(app.camera.unproject_position(point)))
    samples.flight=true
   elif samples.flight and app.stage.has_node("CombatImpact"):samples.impact=true
  process_frame.connect(watch)
  await app.cinematic(tem,target,[{"actor":tem.id,"target":target.id,"damage":7,"remaining":target.hp-7,"hit":true,"crit":false}],{tem.id:tem.hp,target.id:target.hp})
  process_frame.disconnect(watch)
  assert(samples.draw_frames>0 and samples.flight and samples.impact,str(samples))
  if range_tiles>=3:assert(samples.held_ms>=100,"Watchtower bow settles at full draw before the long release: %s"%samples.held_ms)
  assert(game.save_data("battle")==prior and game.rng.state==rng and app.map_navigation.capture_view()==view and app.world.visible and not app.stage.visible)
  print("PASS: Tem’s ",range_tiles,"-tile ordinary draw holds close for ",samples.held_ms," ms, then opens the complete ",lane," m arrow lane")

func verify_bow_range_accuracy(content: Dictionary,state: Dictionary):
 var game=Rules.new(content)
 assert(game.restore_save(state)=="battle")
 var tem=game.at(BEND);var lookout=game.at(LOOKOUT)
 var long_sight=game.forecast(tem,lookout)
 game.trials.flags.bow_range_accuracy=true
 assert(game.forecast(tem,lookout)==long_sight,"Four-tile Long sight already has the larger penalty")
 assert(game.move_unit(tem,BEND+Vector2i.RIGHT))
 var baseline=Rules.new(content)
 assert(baseline.restore_save(state)=="battle" and baseline.move_unit(baseline.at(BEND),BEND+Vector2i.RIGHT))
 var base_tem=baseline.at(BEND+Vector2i.RIGHT);var base_lookout=baseline.at(LOOKOUT)
 for pair in [[tem,lookout,base_tem,base_lookout],[lookout,tem,base_lookout,base_tem]]:
  var normal=baseline.forecast(pair[2],pair[3])
  var penalized=game.forecast(pair[0],pair[1])
  assert(penalized.bow_range_penalty==9 and penalized.hit==normal.hit-9)
  assert(penalized.damage==normal.damage and penalized.counter==normal.counter and penalized.hit_count==normal.hit_count)
  var adjacent=game.forecast(pair[0],pair[1],false,true,false,false,2)
  assert(adjacent==baseline.forecast(pair[2],pair[3],false,true,false,false,2))
  var distant=game.forecast(pair[0],pair[1],false,true,false,false,4)
  assert(distant.bow_range_penalty==18 and distant.hit==normal.hit-18)
 var restored=Rules.new(content)
 assert(restored.import_code(game.export_code("battle"))=="battle" and restored.trials.flags.bow_range_accuracy)
 var old=state.duplicate(true)
 old.trials.flags.erase("bow_range_accuracy")
 old.rewind.opening.trials.flags.erase("bow_range_accuracy")
 assert(restored.restore_save(old)=="battle" and not restored.trials.flags.bow_range_accuracy)
 print("PASS: long-range bow penalties apply to both armies, spare two-tile shots, respect Long sight and restore from old and new saves")

func verify_support(game):
 var tem=game.at(BEND);var lookout=game.at(LOOKOUT)
 var lead=game.living("player").filter(func(unit):return unit.id=="lyra")[0]
 lead.job="Ranger";lead.weapon="bow";lead.item="longbow";lead.x=31;lead.y=13
 game.trials.flags.support_strikes=true
 var shot=game.forecast(lead,lookout).support
 assert(shot.id==tem.id and shot.range==3 and not shot.has("long_sight"))
 game.trials.flags.long_sight=false
 assert(game.forecast(lead,lookout).support==shot)
