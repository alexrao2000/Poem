extends SceneTree
const Imported=preload("res://scripts/imported_fighter.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
var active_frames=0
var skip_next=false
var skipped=false

func _initialize():call_deferred("run")

func monitor(app):
 if not app.stage.visible:return
 assert(app.stage.can_process(),"Visible arena resumes processing")
 var hold=app.stage.get_node_or_null("CombatHitStop")
 if hold!=null and not hold.held.is_empty():return
 var actors=app.stage.get_children().filter(func(node):return node is Imported)
 for actor in actors:
  assert(actor.can_process() and actor.player.can_process(),"Visible encounters resume actor and animation processing")
  active_frames+=1
  if skip_next and actor.pose_name=="strike":app.skip_combat=true;skip_next=false;skipped=true

func verify_suspended(app) -> Array:
 assert(not app.stage.visible and app.stage.process_mode==Node.PROCESS_MODE_DISABLED,"Returning from combat suspends the entire hidden arena")
 await process_frame;await process_frame
 var players=[];var callbacks=[];var updates=[0];var references=[]
 for actor in app.stage.get_children():
  if not actor is Imported:continue
  references.append(weakref(actor))
  players.append({"player":actor.player,"position":actor.player.current_animation_position})
  assert(not actor.can_process() and not actor.player.can_process(),"Hidden imported fighters inherit suspension")
  for rig in actor.skeletons:
   var callback=func():updates[0]+=1
   rig.skeleton_updated.connect(callback);callbacks.append([rig,callback])
 assert(players.size()==2,"Actual encounter left both revised actors available for measurement")
 assert(app.stage.get_child_count()==2,"Map return releases arena scenery and interrupted effects before suspending the fighters")
 await create_timer(.15).timeout
 for item in players:assert(item.player.current_animation_position==item.position,"Hidden animation playheads do not advance")
 assert(updates[0]==0,"Hidden actors emit no skeleton updates")
 for entry in callbacks:entry[0].skeleton_updated.disconnect(entry[1])
 return references

func run():
 var app=load("res://main.tscn").instantiate();app.settings_path="";app.save_path="/private/tmp/poem-stage-lifecycle.json";root.add_child(app);await process_frame
 app.preferences.values.character_models="revised";app.game.start_battle();app.make_map();app.show_battle()
 var a=app.game.living("player")[0];var b=app.game.living("enemy")[0];a.x=8;a.y=4;b.x=9;b.y=4
 var saved=app.game.save_data("battle").duplicate(true);var rng=app.game.rng.state;var scale=Engine.time_scale
 var callback=monitor.bind(app);process_frame.connect(callback)
 var previous=[]
 for mode in ["ordinary","skipped","victory"]:
  skip_next=mode=="skipped"
  await app.cinematic(a,b,[{"actor":a.id,"target":b.id,"damage":1 if mode!="victory" else 20,"remaining":19 if mode!="victory" else 0,"hit":true,"crit":false}],{a.id:20,b.id:20})
  for reference in previous:assert(reference.get_ref()==null,"The next encounter releases all prior hidden actors before its new stage runs")
  previous=await verify_suspended(app)
  assert(app.game.save_data("battle")==saved and app.game.rng.state==rng and Engine.time_scale==scale,"Stage lifetime leaves simulation, RNG and playback speed untouched")
 assert(skipped and active_frames>20,"Real ordinary, skipped and victory exchanges ran on an active stage")
 process_frame.disconnect(callback)
 # The same suspended stage can be reused directly for the model viewer.
 app.show_model_view(a);await process_frame;await process_frame
 var preview=app.preview_actor
 assert(preview is Imported and app.stage.visible and preview.can_process(),"Outfit preview reactivates a stage suspended by combat")
 var before=preview.player.current_animation_position;await create_timer(.15).timeout
 assert(preview.player.current_animation_position!=before,"Visible preview idle animation advances normally")
 for reference in previous:assert(reference.get_ref()==null,"Opening the preview disposes of hidden encounter actors")
 app.close_model_view();await process_frame
 assert(app.game.save_data("battle")==saved and app.game.rng.state==rng,"Preview round trip preserves resolved state")
 app.show_battle()
 # A newly constructed tactical scene still supports the next real encounter.
 a=app.game.units.filter(func(unit):return unit.id==a.id)[0];b=app.game.units.filter(func(unit):return unit.id==b.id)[0]
 await app.cinematic(a,b,[{"actor":a.id,"target":b.id,"damage":1,"remaining":19,"hit":true,"crit":false}],{a.id:20,b.id:20})
 await verify_suspended(app)
 await verify_forecast_preparation(app)
 await verify_forecast_switch(app)
 await verify_fog_cut(app)
 await Shutdown.dispose(app);await process_frame
 print("PASS: four real encounters suspend hidden animation/skeleton work, resume after skip/victory, free replaced actors and reopen an animated outfit preview without changing campaign/RNG/speed");quit()

func verify_forecast_preparation(app):
 for mode in ["cancel","ready","skip","map"]:
  app.busy=false;app.selected=null;app.target=null;app.origin=null
  app.game.new_campaign();app.game.start_battle()
  app.preferences.values.combat="map" if mode=="map" else "all"
  app.preferences.values.auto_end=false
  var ally=app.game.living("player")[0];var foe=app.game.living("enemy")[0]
  ally.x=8;ally.y=4;foe.x=9;foe.y=4
  app.game.units=[ally,foe];app.make_map();app.show_battle()
  var saved=app.game.save_data("battle").duplicate(true);var rng=app.game.rng.state
  app.click_tile(app.game.pos(ally));app.click_tile(app.game.pos(foe))
  assert(app.target==foe,"The %s scenario opens an attack forecast"%mode)
  for frame in 60:
   if app.forecast_fighters.size()==2:break
   await process_frame
  assert(app.game.save_data("battle")==saved and app.game.rng.state==rng,"The displayed forecast only prepares visual actors")
  if mode=="map":
   assert(app.forecast_stage.get_child_count()==0)
   continue
  assert(app.forecast_stage.get_child_count()==2 and app.forecast_fighters.size()==2)
  var before=app.forecast_fighters.values().map(func(actor):return weakref(actor))
  for reference in before:
   var actor=reference.get_ref()
   assert(actor is Imported and not actor.can_process() and not actor.is_visible_in_tree())
  if mode=="cancel":app.cancel_selection()
  else:
   var entered=[]
   var observe=func(node):
    if node is Imported:entered.append(node.get_instance_id())
   var early_skip=func(node):
    if mode=="skip" and node.name=="CombatPlayback":app.skip_combat=true
   var observe_skip=func():
    if mode=="skip" and app.ui.has_node("CombatTransition"):
     assert(app.music_target==0.0,"Skipping before the approach never raises Ablaze")
   var expected=before.map(func(reference):return reference.get_ref().get_instance_id())
   app.stage.child_entered_tree.connect(observe)
   app.ui.child_entered_tree.connect(early_skip)
   process_frame.connect(observe_skip)
   await app.player_attack()
   process_frame.disconnect(observe_skip)
   if app.ui.child_entered_tree.is_connected(early_skip):app.ui.child_entered_tree.disconnect(early_skip)
   app.stage.child_entered_tree.disconnect(observe)
   assert(entered==expected if mode=="ready" else entered.is_empty(),"Confirm uses both prepared rigs, while Skip avoids opening the arena")
  await process_frame
  assert(app.forecast_stage.get_child_count()==0 and app.forecast_fighters.is_empty())
  if mode!="ready":assert(before.all(func(reference):return reference.get_ref()==null))
 print("PASS: attack previews prepare two suspended fighters, reuse them on Confirm, and release them on cancel or early Skip. Quick Map does no rig preparation.")

func verify_forecast_switch(app):
 app.busy=false;app.cancel_selection()
 app.game.new_campaign();app.game.start_battle()
 app.preferences.values.combat="all"
 var ally=app.game.living("player")[0]
 var enemies=app.game.living("enemy")
 var east=enemies[0];var west=enemies[1]
 app.game.units=[ally,east,west]
 app.game.FieldAssists.place(app.game,ally,Vector2i(8,4))
 app.game.FieldAssists.place(app.game,east,Vector2i(9,4))
 app.game.FieldAssists.place(app.game,west,Vector2i(7,4))
 app.make_map();app.show_battle()
 var saved=app.game.save_data("battle").duplicate(true)
 app.click_tile(app.game.pos(ally));app.click_tile(app.game.pos(east))
 await create_timer(.3).timeout
 assert(app.forecast_fighters.size()==2)
 var actor=app.forecast_fighters[ally.id]
 var retired=weakref(app.forecast_fighters[east.id])
 app.move_map_cursor(Vector2i.LEFT)
 assert(app.target==null and app.forecast_fighters.size()==1 and app.forecast_fighters[ally.id]==actor)
 app.click_tile(app.game.pos(west))
 await create_timer(.3).timeout
 assert(retired.get_ref()==null and app.forecast_fighters.has(west.id) and app.forecast_fighters[ally.id]==actor)
 # Retarget again before the delayed draw. Only the latest defender may enter.
 app.click_tile(app.game.pos(east));app.click_tile(app.game.pos(west))
 await create_timer(.3).timeout
 assert(app.forecast_fighters.size()==2 and app.forecast_fighters.has(west.id) and app.forecast_fighters[ally.id]==actor)
 assert(app.game.save_data("battle")==saved)
 var defender=app.forecast_fighters[west.id]
 var changed=weakref(actor);ally.hp-=1;app.update_side()
 await create_timer(.3).timeout
 assert(changed.get_ref()==null and app.forecast_fighters.has(ally.id) and app.forecast_fighters[west.id]==defender)
 app.cancel_selection()
 await process_frame
 assert(app.forecast_fighters.is_empty() and app.forecast_stage.get_child_count()==0)
 print("PASS: cursor and direct retargets keep the selected rig, release stale defenders, rebuild changed units and leave the forecast state untouched")

func verify_fog_cut(app):
 app.game.new_campaign();app.game.chapter=2;app.game.deployed=["lyra","nell"]
 app.game.trials.flags.fog=true;app.game.start_battle()
 var nell=app.game.living("player").filter(func(unit):return unit.id=="nell")[0]
 var enemies=app.game.living("enemy")
 var cale=enemies.filter(func(unit):return unit.boss)[0]
 var hidden=enemies.filter(func(unit):return not unit.boss)[0]
 nell.x=11;nell.y=4;cale.x=12;cale.y=4
 hidden.x=app.game.board_size().x-1;hidden.y=app.game.board_size().y-1
 var sight=app.game.Fog.sight(app.game)
 assert(sight.has(app.game.pos(cale)) and not sight.has(app.game.pos(hidden)))
 app.preferences.values.combat="all"
 app.make_map();app.show_battle()
 var save=app.game.save_data("battle").duplicate(true)
 for mode in ["normal","skip"]:
  var marker=Node3D.new();marker.name="TestMovementMarker";app.markers.add_child(marker)
  var seen={"approach":false,"arena":false,"return":false,"skip":false}
  var observe=func():
   if not app.ui.has_node("CombatTransition"):return
   if app.stage.visible:
    seen.arena=true
    assert(not app.markers.is_visible_in_tree())
    var fill=app.stage.get_node("ArenaFigureFill") as OmniLight3D
    assert(fill.light_energy>.25 and not fill.shadow_enabled and fill.light_cull_mask==(1<<19))
    assert(fill.omni_range>=10 and fill.position.z>0.0)
    if mode=="skip" and not seen.skip:seen.skip=true;app.skip_combat=true
   elif app.world.visible:
    seen["return" if seen.arena else "approach"]=true
    assert(app.markers.get_node("UnscoutedGround").is_visible_in_tree())
    assert(app.markers.get_node("UnscoutedRim").is_visible_in_tree())
    assert(not marker.is_visible_in_tree() and not app.unit_nodes[hidden.id].is_visible_in_tree())
  process_frame.connect(observe)
  await app.cinematic(nell,cale,[{"actor":nell.id,"target":cale.id,"damage":1,"remaining":19,"hit":true,"crit":false}],{nell.id:20,cale.id:20},{},false,sight)
  process_frame.disconnect(observe);marker.queue_free()
  assert(seen.approach and seen.arena and seen["return"] and seen.skip==(mode=="skip"))
  assert(app.game.save_data("battle")==save and app.game.Fog.sight(app.game)==sight)
 print("PASS: Greywood keeps its fog and hides off-sight enemies during approach, return, and Skip, while movement ink stays out of combat")
