extends SceneTree
const Imported=preload("res://scripts/imported_fighter.gd")
const Cut=preload("res://assets/models/lyra/sword_motion.gd")
const Shutdown=preload("helpers/game_shutdown.gd")

func _initialize():call_deferred("run")

func world_feet(actor: Node3D) -> Array:
 var rig=actor.model.get_node("Rig/Armature/Skeleton3D")
 return ["foot_l","foot_r"].map(func(bone):return rig.to_global(rig.get_bone_global_pose(rig.find_bone(bone)).origin))

func run():
 var app=load("res://main.tscn").instantiate();app.settings_path=""
 app.save_path=Shutdown.fixture_save("approach","POEM_SWORD_APPROACH_WORKSPACE")
 root.add_child(app);await process_frame
 app.preferences.values.character_models="revised";app.preferences.values.combat="all"
 app.prepare_stage_preview({"environment":"village"})
 var samples=0;var worst_drift=0.0
 for recruit in app.game.roster.filter(func(unit):return unit.weapon=="sword"):
  var promotions=[""]+app.game.promotion_options(recruit).map(func(path):return path.id)
  for promotion in promotions:
   var unit=recruit.merged({"promotion":promotion,"item":"iron_sword","team":"player"},true)
   var actor=app.make_fighter(unit,Vector3(35,0,0));assert(actor is Imported)
   if not actor.model.get_meta("passing_cut",false):actor.queue_free();await process_frame;continue
   await process_frame
   for direction in [-1,1]:
    actor.rotation.y=-direction*PI/2
    for distance in [.75,1.36]:
     actor.position=Vector3(35-direction*distance,0,0)
     actor.pose("idle",.01).custom_step(.02)
     actor.pose("advance",.2)
     for step in range(18):
      actor.position.x+=direction*distance/18.0;actor.update_locomotion()
     actor.refresh_skeleton()
     var before=world_feet(actor)
     var destination=actor.position+Vector3(direction*.44,0,0)
     var first_contact=actor.contact_index
     var motion=actor.plant_sword_approach(destination)
     var rig=actor.model.get_node("Rig/Armature/Skeleton3D")
     var toes=[rig.find_bone("ball_l"),rig.find_bone("ball_r")]
     assert(motion!=null and actor.pose_name=="sword_plant" and world_feet(actor)[0].distance_to(before[0])<.012)
     var planted=Vector3.INF
     for frame in range(1,17):
      motion.custom_step(Cut.PLANT_DURATION/16.0)
      var feet=world_feet(actor)
      for foot in feet:assert(foot.y>.035,"Both ankles stay above the arena floor")
      for toe in toes:
       var toe_point=rig.to_global(rig.get_bone_global_pose(toe).origin)
       assert(toe_point.y>-.012,"Toe joint must clear the ground: %s %s %s"%[unit.id,promotion,toe_point.y])
      if frame>=10:
       if not planted.is_finite():planted=feet[1]
       var drift=feet[1].distance_to(planted)
       worst_drift=maxf(worst_drift,drift)
       assert(drift<.026,"Rear foot must stay grounded while the root closes: %s %s %s"%[unit.id,promotion,drift])
     assert(actor.position.distance_to(destination)<.001 and actor.contact_index==first_contact+1)
     var ready=world_feet(actor)
     actor.pose("windup",.34);actor.refresh_skeleton()
     var next=world_feet(actor)
     for side in 2:assert(ready[side].distance_to(next[side])<.012,"The cut opens in the planted stance")
     samples+=1
   actor.queue_free();await process_frame
 assert(samples>=60)
 print("PASS: %d mirrored fitted sword approaches across base and promoted outfits, with rear foot drift at most %.3f m and continuous windup"%[samples,worst_drift])
 await verify_live(app)
 await Shutdown.dispose(app)
 quit()

func observe(app: Node,trace: Dictionary,skip: bool):
 var prior=false
 while trace.running:
  await process_frame
  if not trace.running:break
  var actors=app.stage.get_children().filter(func(node):return node is Imported and node.model.get_meta("company_art","")=="lyra")
  if actors.is_empty():continue
  var actor=actors[0]
  if actor.pose_name=="sword_plant":
   trace.plant_frames+=1;prior=true
   if skip:app.skip_combat=true
  elif actor.pose_name=="windup" and prior:
   trace.windup=true;prior=false

func verify_live(app: Node):
 app.game.start_battle();app.make_map();app.show_battle();app.busy=true
 var lyra=app.game.units.filter(func(unit):return unit.id=="lyra")[0]
 var scout=app.game.living("enemy").filter(func(unit):return unit.weapon=="axe" and not unit.get("boss",false))[0]
 for index in range(3):
  var case=Vector2i(9,8) if index==1 else Vector2i(8,9)
  lyra.x=case.x;lyra.y=4;scout.x=case.y;scout.y=4
  app.refresh_pieces()
  var skip=index==2
  var saved=app.game.save_data("battle").duplicate(true);var rng=app.game.rng.state;var view=app.map_navigation.capture_view()
  var trace={"running":true,"plant_frames":0,"windup":false};observe(app,trace,skip)
  await app.cinematic(lyra,scout,[{"actor":lyra.id,"target":scout.id,"damage":7,"remaining":23,"hit":true,"crit":false}],{lyra.id:27,scout.id:30})
  trace.running=false;await process_frame
  assert(trace.plant_frames>0 and trace.windup!=skip)
  assert(app.game.save_data("battle")==saved and app.game.rng.state==rng and app.map_navigation.capture_view()==view)
  assert(app.world.visible and not app.stage.visible)
 print("PASS: Lyra plants on both sides in the actual map-to-combat exchange; Skip during the step restores exactly the committed map and health")
