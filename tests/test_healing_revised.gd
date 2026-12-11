extends "res://tests/test_healing.gd"

const Staff=preload("res://scripts/charter_staff_motion.gd")
const Studies=preload("res://scripts/debug_source_models.gd")

func _initialize():
 revised_models=true
 super()

func run():
 var world=Node3D.new();root.add_child(world)
 var rules=Rules.new()
 var ivo=rules.roster.filter(func(member):return member.id=="ivo")[0].duplicate(true)
 ivo.team="player";ivo.item="field_staff"
 var models=Studies.new(["warden"])
 for promotion in ["","luminary","wayfarer"]:
  ivo.promotion=promotion
  var actor=models.build(world,ivo,Vector3(35,.37,0),true)
  assert(actor!=null and models.models.issues.is_empty())
  var rig=actor.model.get_node("Rig/Armature/Skeleton3D")
  var wrist=rig.find_bone("hand_l")
  var feet=[rig.find_bone("ball_l"),rig.find_bone("ball_r")]
  var weapon=rig.get_node("WeaponHand/Staff/Weapon")
  assert(actor.poses.cast.clip==Staff.IVO_TREATMENT and actor.poses.cast_windup.to==actor.poses.cast.from)
  for facing in [-PI*.5,PI*.5]:
   actor.rotation.y=facing
   actor.player.stop();actor.player.play("Idle",0);actor.player.seek(0.0,true,true);actor.player.pause();actor.refresh_skeleton()
   var home=rig.get_bone_global_pose(wrist)
   var planted=feet.map(func(bone):return rig.get_bone_global_pose(bone))
   actor.player.stop();actor.player.play(Staff.IVO_TREATMENT,0)
   var previous=home
   var times=range(63).map(func(step):return step/50.0)
   times.append(Staff.TREATMENT_END)
   for time in times:
    actor.player.seek(time,true,true);actor.player.pause();actor.refresh_skeleton()
    var palm=rig.get_bone_global_pose(wrist)
    assert(palm.origin.distance_to(previous.origin)<.135,"The free wrist moves continuously through the preparation and release")
    if time==.36:assert(palm.origin.y>home.origin.y+.13,"Ivo raises the free hand to his collar")
    if time==.54:assert(palm.origin.z>home.origin.z+.13,"The low palm opens toward the patient")
    if time==Staff.TREATMENT_END:assert(palm.is_equal_approx(home),"Ivo settles exactly into his ready stance")
    for index in feet.size():assert(rig.get_bone_global_pose(feet[index]).is_equal_approx(planted[index]))
    var upright=weapon.global_basis.y.normalized().dot(Vector3.UP)
    var crown_gap=weapon.to_global(Vector3(0,.78,0)).distance_to(actor.socket_position("projectile"))
    assert(upright>.94 and crown_gap<.0001,"The supported staff stays upright with the effect on its crown (%f, %f, %f)"%[time,upright,crown_gap])
    previous=palm
  actor.queue_free();await process_frame
 ivo.item="beacon_staff"
 var alternate=models.build(world,ivo,Vector3.ZERO,true)
 assert(alternate!=null and alternate.poses.cast.clip!=Staff.IVO_TREATMENT)
 world.queue_free();await process_frame
 print("PASS: Ivo’s raised palm and planted feet across 384 samples, three outfits, both facings, an upright staff and the exact original ready pose")
 await super.run()
