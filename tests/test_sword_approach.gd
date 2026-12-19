extends SceneTree
const Imported=preload("res://scripts/imported_fighter.gd")
const ArdenMotion=preload("res://scripts/arden_sword_motion.gd")
const SableMotion=preload("res://scripts/sable_knight_motion.gd")
const JoryMotion=preload("res://scripts/jory_rider_motion.gd")
const Rider=preload("res://scripts/imported_rider.gd")
const Stride=preload("res://scripts/mount_stride.gd")
const Mount=preload("res://scripts/mount_visuals.gd")
const Rules=preload("res://scripts/rules.gd")
const Encounters=preload("res://scripts/debug_encounters.gd")
const Shutdown=preload("helpers/game_shutdown.gd")

func _initialize():call_deferred("run")

func world_feet(actor: Node3D) -> Array:
 var rig=actor.model.get_node("Rig/Armature/Skeleton3D")
 return ["foot_l","foot_r"].map(func(bone):return rig.to_global(rig.get_bone_global_pose(rig.find_bone(bone)).origin))

func run():
 var app=load("res://main.tscn").instantiate();app.settings_path=""
 app.save_path=Shutdown.fixture_save("approach","POEM_SWORD_APPROACH_WORKSPACE")
 # These accelerated pose samples check the contact signal, while the actual
 # sound mixing is covered by the travel audio suite.
 app.preferences.values.music=0.0;app.preferences.values.effects=0.0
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
     worst_drift=maxf(worst_drift,check_step(actor,direction,distance,false,1))
     samples+=1
   actor.queue_free();await process_frame
 assert(samples>=60)
 print("PASS: %d mirrored fitted sword approaches across base and promoted outfits, with rear foot drift at most %.3f m and continuous windup"%[samples,worst_drift])
 await verify_live(app)
 await verify_arden(app)
 await verify_sable(app)
 await verify_jory(app)
 await Shutdown.dispose(app)
 quit()

func check_step(actor: Node3D,direction: int,distance: float,critical: bool,rear_side: int) -> float:
 actor.position=Vector3(35-direction*distance,0,0)
 actor.pose("idle",.01).custom_step(.02)
 actor.pose("advance",.2)
 for step in range(18):
  actor.position.x+=direction*distance/18.0;actor.update_locomotion()
 actor.refresh_skeleton()
 var before=world_feet(actor)
 var destination=actor.position+Vector3(direction*.44,0,0)
 var first_contact=actor.contact_index
 var plant_contacts=[]
 var listen=func(_index):
  plant_contacts.append(actor.ground_contact_position())
 actor.travel_contact.connect(listen)
 var motion=actor.plant_approach(destination,critical)
 var rig=actor.model.get_node("Rig/Armature/Skeleton3D")
 var toes=[rig.find_bone("ball_l"),rig.find_bone("ball_r")]
 assert(motion!=null and actor.pose_name=="approach_plant" and world_feet(actor)[0].distance_to(before[0])<.012)
 var planted=Vector3.INF;var worst_drift=0.0
 var carrier=rig.get_node_or_null("EstocArm")
 var shielded=actor.portrait_art.sable_motion
 var sample_count=20 if shielded else 16
 var previous_feet=before
 for frame in range(1,sample_count+1):
  var progress=float(frame)/sample_count
  motion.custom_step(actor.approach_plant_duration()/sample_count)
  var feet=world_feet(actor)
  if shielded:
   for side in 2:
    assert(previous_feet[side].distance_to(feet[side])<.18,"Sable’s boot should move continuously at display-rate intervals")
  previous_feet=feet
  for foot in feet:assert(foot.y>.035,"Both ankles stay above the arena floor")
  for toe in toes:
   var toe_point=rig.to_global(rig.get_bone_global_pose(toe).origin)
   assert(toe_point.y>-.012,"Toe joint must clear the ground: %s"%toe_point.y)
  if progress>=.60:
   if not planted.is_finite():planted=feet[rear_side]
   var drift=feet[rear_side].distance_to(planted)
   worst_drift=maxf(worst_drift,drift)
   assert(drift<.026,"Rear foot must stay grounded while the root closes: %s"%drift)
  if carrier!=null:
   assert(carrier.holding and absf(carrier.recovery_carry-smoothstep(0.0,1.0,progress))<.001)
 actor.travel_contact.disconnect(listen)
 assert(actor.position.distance_to(destination)<.001 and actor.contact_index==first_contact+1)
 var rear_contact=rig.to_global(rig.get_bone_global_pose(toes[rear_side]).origin)
 rear_contact.y=actor.global_position.y
 assert(plant_contacts.size()==1 and plant_contacts[0].distance_to(rear_contact)<.016,"The cue belongs to the planted rear boot")
 var ready=world_feet(actor)
 var points=actor.weapon_trail_points()
 var guard_point=actor.socket_position("guard")
 actor.pose("critical_windup" if critical else "windup",.34);actor.refresh_skeleton()
 var next=world_feet(actor)
 for side in 2:assert(ready[side].distance_to(next[side])<.012,"Windup opens in the planted stance")
 var next_points=actor.weapon_trail_points()
 for side in points.size():assert(points[side].distance_to(next_points[side])<.035,"The weapon stays continuous into windup")
 if actor.portrait_art.sable_motion:
  assert(actor.socket_position("guard").distance_to(guard_point)<.015,"Sable’s shield stays continuous into her brace")
 return worst_drift

func verify_arden(app: Node):
 var compiled=app.roads_between_campaign()
 app.game=Rules.new(compiled.content);app.story=compiled.story
 app.prepare_stage_preview({"environment":"village"})
 var recruit=app.game.recruit_templates["recruit_arden"]
 var samples=0;var worst_drift=0.0
 for promotion in [""]+app.game.promotion_options(recruit).map(func(path):return path.id):
  for item in ["iron_sword","estoc"]:
   var unit=recruit.merged({"promotion":promotion,"item":item,"team":"player"},true)
   var actor=app.make_fighter(unit,Vector3(35,0,0));assert(actor is Imported and actor.portrait_art.arden_motion)
   await process_frame
   for direction in [-1,1]:
    actor.rotation.y=-direction*PI/2
    for distance in [.75,1.36]:
     for critical in [false,true]:
      worst_drift=maxf(worst_drift,check_step(actor,direction,distance,critical,0 if item=="estoc" else 1));samples+=1
   actor.queue_free();await process_frame
 assert(samples==48)
 print("PASS: %d Arden approaches with fitted blade and estoc, both windups, all outfits, rear foot drift at most %.3f m"%[samples,worst_drift])
 for item in ["iron_sword","estoc"]:
  var setup=Encounters.start_recruit(app.game,"recruit_arden","",309,item)
  assert(not setup.is_empty())
  app.make_map();app.show_battle();app.busy=true
  var arden=app.game.units.filter(func(unit):return unit.id==setup.actor)[0]
  var target=app.game.units.filter(func(unit):return unit.id==setup.target)[0]
  assert(app.game.distance(arden,target)==1)
  for critical in [false,true]:
   var clip=ArdenMotion.ESTOC_CRITICAL if critical else ArdenMotion.ESTOC
   if item=="iron_sword":clip=ArdenMotion.CRITICAL if critical else ArdenMotion.CLIP
   var saved=app.game.save_data("battle").duplicate(true);var rng=app.game.rng.state;var view=app.map_navigation.capture_view()
   var trace={"running":true,"plant_frames":0,"windup":false,"strike":false}
   observe(app,trace,false,"recruit_arden","critical_windup" if critical else "windup",clip)
   await app.cinematic(arden,target,[{"actor":arden.id,"target":target.id,"damage":7,"remaining":target.hp-7,"hit":true,"crit":critical}],{arden.id:arden.hp,target.id:target.hp})
   trace.running=false;await process_frame
   assert(trace.plant_frames>0 and trace.windup and trace.strike)
   assert(app.game.save_data("battle")==saved and app.game.rng.state==rng and app.map_navigation.capture_view()==view)
   assert(app.world.visible and not app.stage.visible)
 print("PASS: Arden plants before all four ordinary and critical sword and estoc exchanges, using their respective authored strike clips")

func verify_sable(app: Node):
 app.prepare_stage_preview({"environment":"village"})
 var recruit=app.game.recruit_templates["recruit_sable"]
 var samples=0;var worst_drift=0.0
 for promotion in [""]+app.game.promotion_options(recruit).map(func(path):return path.id):
  for item in ["iron_lance","javelin"]:
   var unit=recruit.merged({"promotion":promotion,"item":item,"team":"player"},true)
   var actor=app.make_fighter(unit,Vector3(35,0,0));assert(actor is Imported and actor.portrait_art.sable_motion)
   assert(is_equal_approx(actor.approach_plant_duration(),.34))
   await process_frame
   for direction in [-1,1]:
    actor.rotation.y=-direction*PI/2
    for distance in [.75,1.36]:
     for critical in [false,true]:
      worst_drift=maxf(worst_drift,check_step(actor,direction,distance,critical,1));samples+=1
   actor.queue_free();await process_frame
 assert(samples==48)
 print("PASS: %d Sable approaches with lance and javelin, both windups, all outfits, rear foot drift at most %.3f m"%[samples,worst_drift])
 var setup=Encounters.start_recruit(app.game,"recruit_sable","",309,"iron_lance")
 assert(not setup.is_empty())
 app.make_map();app.show_battle();app.busy=true
 var sable=app.game.units.filter(func(unit):return unit.id==setup.actor)[0]
 var target=app.game.units.filter(func(unit):return unit.id==setup.target)[0]
 assert(app.game.distance(sable,target)==1)
 for index in range(3):
  var critical=index==1;var skip=index==2
  var clip=SableMotion.CRITICAL if critical else SableMotion.THRUST
  var saved=app.game.save_data("battle").duplicate(true);var rng=app.game.rng.state;var view=app.map_navigation.capture_view()
  var trace={"running":true,"plant_frames":0,"windup":false,"strike":false}
  observe(app,trace,skip,"recruit_sable","critical_windup" if critical else "windup",clip)
  await app.cinematic(sable,target,[{"actor":sable.id,"target":target.id,"damage":7,"remaining":target.hp-7,"hit":true,"crit":critical}],{sable.id:sable.hp,target.id:target.hp})
  trace.running=false;await process_frame
  assert(trace.plant_frames>0 and trace.windup!=skip and trace.strike!=skip)
  assert(app.game.save_data("battle")==saved and app.game.rng.state==rng and app.map_navigation.capture_view()==view)
  assert(app.world.visible and not app.stage.visible)
 print("PASS: Sable plants before the ordinary and critical thrust, and Skip during the step restores the committed battle")
 setup=Encounters.start_recruit(app.game,"recruit_sable","",309,"javelin")
 assert(not setup.is_empty())
 app.make_map();app.show_battle();app.busy=true
 sable=app.game.units.filter(func(unit):return unit.id==setup.actor)[0]
 target=app.game.units.filter(func(unit):return unit.id==setup.target)[0]
 assert(app.game.distance(sable,target)==2)
 var thrown={"running":true,"plant_frames":0,"windup":false,"strike":false}
 observe(app,thrown,false,"recruit_sable","throw_windup",SableMotion.THROW,"throw",false)
 await app.cinematic(sable,target,[{"actor":sable.id,"target":target.id,"damage":7,"remaining":target.hp-7,"hit":true,"crit":false}],{sable.id:sable.hp,target.id:target.hp})
 thrown.running=false;await process_frame
 assert(thrown.plant_frames==0 and thrown.windup and thrown.strike and app.world.visible and not app.stage.visible)
 print("PASS: the two-tile javelin still opens directly into her shielded throw")

func hooves(actor: Node3D) -> Array:
 var sole=Mount.LEVEL_HOOF_CENTER-Vector3.UP*Mount.HOOF_RADII.y
 return range(4).map(func(index):return actor.mount.bones["HorseFoot"+str(index)].to_global(sole))

func verify_jory(app: Node):
 app.prepare_stage_preview({"environment":"village"})
 var recruit=app.game.recruit_templates["recruit_jory"]
 var samples=0;var worst_drift=0.0;var max_step=0.0;var stirrup_gap=0.0;var rein_gap=0.0
 for promotion in [""]+app.game.promotion_options(recruit).map(func(path):return path.id):
  for item in ["light_lance","javelin"]:
   var unit=recruit.merged({"promotion":promotion,"item":item,"team":"player"},true)
   var actor=app.make_fighter(unit,Vector3(35,0,0));assert(actor is Rider and actor.can_plant_approach())
   await process_frame
   for direction in [-1,1]:
    actor.rotation.y=-direction*PI/2
    for distance in [.46,.92,1.46]:
     for charge in [false,true]:
      actor.position=Vector3(35-direction*distance,0,0)
      actor.pose("idle",.01).custom_step(.02);actor.mount.transition.custom_step(.02)
      actor.pose("charge_advance" if charge else "advance",.2);actor.mount.transition.custom_step(.12)
      for step in 18:
       actor.position.x+=direction*distance/18;actor.update_locomotion()
      actor.refresh_skeleton()
      var initial=hooves(actor);var previous=initial
      var destination=actor.position+Vector3(direction*.44,0,0)
      var cues=[]
      var listen=func(_index):cues.append(actor.ground_contact_position())
      actor.travel_contact.connect(listen)
      var landing=actor.plant_approach(destination)
      var rear=actor.mount.landing_support
      var planted: Array=[]
      var rig=actor.model.get_node("Rig/Armature/Skeleton3D")
      for frame in range(1,25):
       landing.custom_step(actor.LANDING_DURATION/24.0)
       var feet=hooves(actor)
       var progress=float(frame)/24.0
       if progress>=actor.mount.FIRST_LANDING and planted.is_empty():planted=feet
       for index in 4:
        max_step=maxf(max_step,previous[index].distance_to(feet[index]))
        assert(feet[index].y>-.003,"Landing hoof clears the floor: %s"%feet[index])
        var drift=0.0
        if progress<=actor.mount.FIRST_LANDING and Stride.PAIRS[index]==rear:drift=feet[index].distance_to(initial[index])
        elif not planted.is_empty() and Stride.PAIRS[index]!=rear:drift=feet[index].distance_to(planted[index])
        worst_drift=maxf(worst_drift,drift)
        assert(drift<.006,"A diagonal support hoof stays planted: %s"%drift)
       var arms=rig.get_node("WeaponHand/Grip").arms
       var originals=arms.solve()
       for side in ["r","l"]:
        var boot=rig.to_global(rig.get_bone_global_pose(rig.find_bone("ball_"+side)).origin)
        var stirrup=actor.mount.bones.Horse.get_node("RightStirrup" if side=="r" else "LeftStirrup")
        stirrup_gap=maxf(stirrup_gap,boot.distance_to(stirrup.global_position+Vector3.UP*.0275))
       for index in arms.chain.size():rig.set_bone_pose_rotation(arms.chain[index],originals[index])
       rig.force_update_all_bone_transforms();actor.mount.refresh_reins()
       var pad=rig.get_node("ReinHand").to_global(rig.get_node("WeaponHand/Grip").rein_pad)
       for path in actor.mount.reins.paths:rein_gap=maxf(rein_gap,actor.mount.reins.to_global(path[-1]).distance_to(pad))
       previous=feet
      landing.custom_step(.001)
      actor.travel_contact.disconnect(listen)
      assert(actor.mount.landing_origins.is_empty() and actor.position.distance_to(destination)<.001)
      assert(cues.size()==2 and absf(cues[0].y)<.003 and absf(cues[1].y)<.003,"Two actual diagonal landings provide ground contact cues")
      var ready=hooves(actor)
      for foot in ready:assert(absf(foot.y)<.003)
      var pose="charge_windup" if charge else "windup"
      actor.pose(pose,.28);actor.refresh_skeleton()
      var next=hooves(actor)
      for index in 4:assert(next[index].distance_to(ready[index])<.003,"The thrust begins with all four hooves set")
      samples+=1
   actor.queue_free();await process_frame
 assert(samples==72 and max_step<.20 and stirrup_gap<.001 and rein_gap<.0121,str([max_step,stirrup_gap,rein_gap]))
 print("PASS: %d Jory mounted landings with both lances, mirrored outfits and charge, %.3f m maximum support drift, %.3f m largest display step, %.3f m stirrup and %.3f m rein gap"%[samples,worst_drift,max_step,stirrup_gap,rein_gap])
 var setup=Encounters.start_recruit(app.game,"recruit_jory","",309,"light_lance")
 assert(not setup.is_empty())
 app.make_map();app.show_battle();app.busy=true
 var jory=app.game.units.filter(func(unit):return unit.id==setup.actor)[0]
 var target=app.game.units.filter(func(unit):return unit.id==setup.target)[0]
 assert(app.game.distance(jory,target)==1)
 for index in range(4):
  var critical=index==1;var skip=index==3;var charge=index==2
  var clip=JoryMotion.CRITICAL if critical else JoryMotion.CHARGE if charge else JoryMotion.THRUST
  var saved=app.game.save_data("battle").duplicate(true);var rng=app.game.rng.state;var view=app.map_navigation.capture_view()
  var trace={"running":true,"plant_frames":0,"windup":false,"strike":false}
  observe(app,trace,skip,"recruit_jory","critical_windup" if critical else "charge_windup" if charge else "windup",clip,"charge_strike" if charge else "strike")
  await app.cinematic(jory,target,[{"actor":jory.id,"target":target.id,"damage":7,"remaining":target.hp-7,"hit":true,"crit":critical,"cavalry_charge":charge}],{jory.id:jory.hp,target.id:target.hp})
  trace.running=false;await process_frame
  assert(trace.plant_frames>0 and trace.windup!=skip and trace.strike!=skip)
  assert(app.game.save_data("battle")==saved and app.game.rng.state==rng and app.map_navigation.capture_view()==view)
  assert(app.world.visible and not app.stage.visible)
 print("PASS: Jory lands before ordinary, critical and charging thrusts, including Skip during landing")

func observe(app: Node,trace: Dictionary,skip: bool,identity="lyra",windup="windup",clip="",action="strike",require_plant=true):
 var prior=false
 while trace.running:
  await process_frame
  if not trace.running:break
  var actors=app.stage.get_children().filter(func(node):return node is Imported and node.model.get_meta("company_art","")==identity)
  if actors.is_empty():continue
  var actor=actors[0]
  if actor.pose_name in ["approach_plant","mount_plant"]:
   trace.plant_frames+=1;prior=true
   if skip:app.skip_combat=true
  elif actor.pose_name==windup and (prior or not require_plant):
   assert(clip.is_empty() or actor.player.assigned_animation==clip)
   trace.windup=true;prior=false
  elif actor.pose_name==action and trace.windup:
   assert(clip.is_empty() or actor.player.assigned_animation==clip)
   trace.strike=true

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
