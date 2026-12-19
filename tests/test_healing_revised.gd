extends "res://tests/test_healing.gd"

const Staff=preload("res://scripts/charter_staff_motion.gd")
const Recovery=preload("res://scripts/fighter_recovery.gd")
const Studies=preload("res://scripts/debug_source_models.gd")

func _initialize():
 revised_models=true
 super()

func run():
 var world=Node3D.new();root.add_child(world)
 var rules=Rules.new()
 var models=Studies.new(["warden","warden_female"])
 var company=rules.roster+rules.content.legacy_recruits.map(func(record):return record.unit)
 for id in ["ivo","galen","esme","maelin"]:
  var warden=company.filter(func(member):return member.id==id)[0].duplicate(true)
  warden.team="player";warden.item="field_staff"
  await verify_field_treatment(world,models,warden)
 var field_warden=company.filter(func(member):return member.id=="esme")[0].duplicate(true)
 field_warden.id="field_warden";field_warden.team="enemy";field_warden.item="field_staff"
 var enemy_models=preload("res://scripts/revised_enemy_models.gd").new()
 await verify_field_treatment(world,enemy_models,field_warden,"imperial_warden",[""])
 world.queue_free();await process_frame
 print("PASS: personal treatment across four healing staves, exact planted feet with both facings, and Ivo’s separate revival")
 await verify_standing_patients()
 await super.run()

func verify_standing_patients():
 var app=load("res://main.tscn").instantiate();app.settings_path="";app.save_path=""
 app.preferences.values.music=0.0;app.preferences.values.effects=0.0
 root.add_child(app);await process_frame
 var compiled=app.roads_between_campaign();app.game=Rules.new(compiled.content);app.story=compiled.story
 app.preferences.values.character_models="revised"
 app.prepare_stage_preview({"environment":"village"})
 var count=0;var minimum_height=INF;var maximum_drift=0.0;var maximum_blade_y=-1.0
 for recruit in app.game.roster.filter(func(member):return member.job!="Rider"):
  for promotion in [""]+app.game.promotion_options(recruit).map(func(path):return path.id):
   var unit=recruit.merged({"promotion":promotion,"team":"player"},true)
   var actor=app.make_fighter(unit,Vector3(35,0,0));assert(actor is Imported and actor.portrait_art!=null)
   await process_frame
   for direction in [-1,1]:
    actor.rotation.y=direction*PI/2
    actor.pose("idle",.01)
    actor.player.stop();actor.player.play(actor.poses.idle.clip,0.0)
    actor.player.seek(actor.poses.idle.from,true,true);actor.player.pause();actor.refresh_skeleton()
    var rig=actor.portrait_art.rig
    var feet=[rig.find_bone("ball_l"),rig.find_bone("ball_r")]
    var planted=feet.map(func(bone):return rig.to_global(rig.get_bone_global_pose(bone).origin))
    var hip=rig.find_bone("pelvis")
    var initial_hip=rig.get_bone_global_pose(hip).origin
    assert(actor.prepare_treatment())
    actor.pose("treatment_ready",Recovery.TREATMENT_READY);actor.player.pause()
    var relaxed_hip=initial_hip
    for frame in range(15):
     actor.player.seek(Recovery.TREATMENT_READY*float(frame+1)/15.0,true,true);actor.refresh_skeleton()
     maximum_drift=maxf(maximum_drift,check_patient_feet(rig,feet,planted))
    relaxed_hip=rig.get_bone_global_pose(hip).origin
    if unit.weapon=="sword" and unit.item!="estoc":
     var edge=actor.weapon_trail_points()
     var blade=rig.global_basis.inverse()*edge[0].direction_to(edge[1])
     maximum_blade_y=maxf(maximum_blade_y,blade.y)
     assert(blade.y<-.25 and blade.z<-.1,"The sword is lowered away from the healer: %s %s %s"%[unit.id,promotion,blade])
     for point in edge:minimum_height=minf(minimum_height,point.y)
    actor.pose("receive_treatment",Recovery.TREATMENT_RECEIVE);actor.player.pause()
    var greatest_rise=0.0
    for frame in range(41):
     actor.player.seek(Recovery.TREATMENT_READY+Recovery.TREATMENT_RECEIVE*float(frame+1)/41.0,true,true);actor.refresh_skeleton()
     maximum_drift=maxf(maximum_drift,check_patient_feet(rig,feet,planted))
     greatest_rise=maxf(greatest_rise,rig.get_bone_global_pose(hip).origin.y-relaxed_hip.y)
     if unit.weapon=="sword":
      for point in actor.weapon_trail_points():minimum_height=minf(minimum_height,point.y)
    assert(rig.get_bone_global_pose(hip).origin.distance_to(relaxed_hip)<.002)
    if unit.id=="lyra":assert(relaxed_hip.y>initial_hip.y+.045 and greatest_rise>.012,"Lyra visibly relaxes and straightens during the seal: %s %s %.3f %.3f"%[promotion,direction,relaxed_hip.y-initial_hip.y,greatest_rise])
    count+=1
   actor.queue_free();await process_frame
 assert(count>=120 and maximum_drift<.009 and minimum_height>.05)
 print("PASS: %d mirrored standing treatment poses, planted feet (%.3f m drift), sword clearance %.3f m and maximum lowered blade vertical %.2f"%[count,maximum_drift,minimum_height,maximum_blade_y])
 await Shutdown.dispose(app)

func check_patient_feet(rig: Skeleton3D,feet: Array,planted: Array) -> float:
 var drift=0.0
 for index in 2:drift=maxf(drift,rig.to_global(rig.get_bone_global_pose(feet[index]).origin).distance_to(planted[index]))
 assert(drift<.009,"Standing treatment keeps both feet in place (%.3f m)"%drift)
 return drift

func verify_field_treatment(world: Node3D,models,warden: Dictionary,identity="",promotions=["","luminary","wayfarer"]):
 var id=warden.id if identity.is_empty() else identity
 var clip: String=Staff.FIELD_TREATMENTS[id].clip
 for promotion in promotions:
  warden.promotion=promotion
  var actor=models.build(world,warden,Vector3(35,.37,0),true)
  assert(actor!=null and models.models.issues.is_empty())
  var rig=actor.model.get_node("Rig/Armature/Skeleton3D")
  var wrist=rig.find_bone("hand_l")
  var feet=[rig.find_bone("ball_l"),rig.find_bone("ball_r")]
  var weapon=rig.get_node("WeaponHand/Staff/Weapon")
  assert(actor.poses.cast.clip==clip and actor.poses.cast_windup.to==actor.poses.cast.from)
  for facing in [-PI*.5,PI*.5]:
   actor.rotation.y=facing
   actor.player.stop();actor.player.play("Idle",0);actor.player.seek(0.0,true,true);actor.player.pause();actor.refresh_skeleton()
   var home=rig.get_bone_global_pose(wrist)
   var planted=feet.map(func(bone):return rig.get_bone_global_pose(bone))
   actor.player.stop();actor.player.play(clip,0)
   var previous=home
   var times=range(63).map(func(step):return step/50.0)
   times.append(Staff.TREATMENT_END)
   for time in times:
    actor.player.seek(time,true,true);actor.player.pause();actor.refresh_skeleton()
    var palm=rig.get_bone_global_pose(wrist)
    assert(palm.origin.distance_to(previous.origin)<.135,"The free wrist moves continuously through the preparation and release")
    if id=="ivo" and time==.36:assert(palm.origin.y>home.origin.y+.13,"Ivo raises the free hand to his collar")
    if time==.54:
     assert(palm.origin.z>home.origin.z+.13,"The low palm opens toward the patient")
     if id=="galen":assert(palm.basis.x.y<-.73,"Galen settles the seal with his palm facing the ground")
     if id=="esme":assert(palm.basis.x.z>.61,"Esme opens her palm toward the patient")
     if id=="imperial_warden":assert(palm.basis.x.y<-.55 and palm.basis.x.z>.42,"The Warden lowers her palm toward the patient")
     if id=="maelin":
      assert(palm.basis.x.y>.90 and palm.origin.y<home.origin.y+.14,"Maelin holds her palm upward below the seal")
    if time==Staff.TREATMENT_END:assert(palm.is_equal_approx(home),"The warden settles exactly into the ready stance")
    for index in feet.size():assert(rig.get_bone_global_pose(feet[index]).is_equal_approx(planted[index]))
    var upright=weapon.global_basis.y.normalized().dot(Vector3.UP)
    var crown_gap=weapon.to_global(Vector3(0,.78,0)).distance_to(actor.socket_position("projectile"))
    assert(upright>.94 and crown_gap<.0001,"The supported staff stays upright with the effect on its crown (%f, %f, %f)"%[time,upright,crown_gap])
    previous=palm
   if id=="ivo":verify_revival(actor,rig,wrist,feet,weapon,home,planted)
  actor.queue_free();await process_frame
 for item in ["mend_staff","beacon_staff","vigil_staff"]:
  warden.item=item
  var alternate=models.build(world,warden,Vector3.ZERO,true)
  assert(alternate!=null and alternate.poses.cast.clip==clip)
  await alternate.pose("cast",.01).finished
  var weapon=alternate.model.get_node("Rig/Armature/Skeleton3D/WeaponHand/Staff/Weapon")
  assert(weapon.global_basis.y.normalized().dot(Vector3.UP)>.94)
  assert(weapon.to_global(Vector3(0,.78,0)).is_equal_approx(alternate.socket_position("projectile")))
  assert(alternate.select_staff_motion(false,true)==(id=="ivo"))
  alternate.queue_free();await process_frame
 warden.item="solace_staff"
 var ward=models.build(world,warden,Vector3.ZERO,true)
 assert(ward!=null and ward.poses.cast.clip!=clip)
 ward.queue_free();await process_frame

func verify_revival(actor,rig: Skeleton3D,wrist: int,feet: Array,weapon: Node3D,home: Transform3D,planted: Array):
 var ordinary_cast=actor.poses.cast.duplicate()
 var defensive_pose=actor.poses.evade.duplicate()
 assert(actor.select_staff_motion(false,true) and actor.poses.cast.clip==Staff.REVIVAL)
 assert(actor.poses.evade==defensive_pose,"Casting cannot replace the Warden’s normal defenses")
 actor.player.stop();actor.player.play(Staff.REVIVAL,0)
 var previous=home.origin
 var low_hand=0.0
 for step in 55:
  var time=step/50.0
  actor.player.seek(time,true,true);actor.player.pause();actor.refresh_skeleton()
  var palm=rig.get_bone_global_pose(wrist)
  assert(palm.origin.distance_to(previous)<.11,"Ivo’s lifting gesture is continuous")
  if step==18:low_hand=palm.origin.y
  if step==27:assert(palm.origin.y>low_hand+.20 and palm.basis.x.y>.54)
  if step==54:assert(palm.is_equal_approx(home))
  for index in feet.size():assert(rig.get_bone_global_pose(feet[index]).is_equal_approx(planted[index]))
  var upright=weapon.global_basis.y.normalized().dot(Vector3.UP)
  assert(upright>.86,"Ivo keeps the staff close to vertical at %f (%f)"%[time,upright])
  assert(weapon.to_global(Vector3(0,.78,0)).distance_to(actor.socket_position("projectile"))<.0001)
  previous=palm.origin
 actor.poses.merge(Staff.field_treatment_poses("ivo"),true)
 assert(actor.poses.cast==ordinary_cast)
