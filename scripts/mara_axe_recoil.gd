extends RefCounted
## On impact Mara loads the rear boot and brings the axe back toward her ribs.
## The critical response settles lower before she returns to her fighting stance.

const Pose=preload("res://scripts/skeletal_pose.gd")
const Fit=preload("res://scripts/fighter_recovery.gd")
const ARM=["upperarm_r","lowerarm_r","hand_r"]
const LIGHT="MaraRollsWithTheBlow"
const HEAVY="MaraCatchesHerWeight"
const CLIPS=[LIGHT,HEAVY]
const STANCES=[
 {"clip":LIGHT,"peak":.17,"settle":.45,"hips":Vector3(-.061,-.057,-.090),
  "chest":Vector3(-.12,-.25,.095),"neck":Vector3(.08,.12,-.056),
  "hands":[Vector3(-.030,.074,-.109),Vector3(.078,.134,.237)],
  "wrists":[Vector3(.15,-.15,.12),Vector3(-.32,-.26,-.15)]},
 {"clip":HEAVY,"peak":.237,"settle":.67,"hips":Vector3(-.096,-.136,-.166),
  "chest":Vector3(-.20,-.43,.215),"neck":Vector3(.18,.20,-.126),
  "hands":[Vector3(-.047,.025,-.190),Vector3(.107,.103,.294)],
  "wrists":[Vector3(.22,-.31,.16),Vector3(-.43,-.40,-.19)]},
]

static func install(player: AnimationPlayer,rig: Skeleton3D,poses: Dictionary) -> String:
 var ready=player.get_animation(poses.idle.clip)
 var pelvis=rig.find_bone("pelvis")
 var chest=rig.find_bone("spine_02")
 var neck=rig.find_bone("neck_01")
 var legs=[Fit.LEFT.map(rig.find_bone),Fit.RIGHT.map(rig.find_bone)]
 var arms=[Fit.FREE_ARM.map(rig.find_bone),ARM.map(rig.find_bone)]
 if ready==null or [pelvis,chest,neck].has(-1) or (legs+arms).any(func(chain):return chain.has(-1)):
  return "Mara’s recoil needs the fitted Corsair rig."
 var original=Fit.local_poses(rig)
 var library=player.get_animation_library("")
 for profile in STANCES:
  var clip=Animation.new()
  clip.length=profile.settle
  var tracks=Fit.make_tracks(rig,clip,ready,ready)
  var stance=Fit.sample(rig,original,ready,tracks,0,poses.idle.from)
  var feet=legs.map(func(leg):return Fit.foot_pose(rig,leg))
  var hands=arms.map(func(arm):return Pose.global_pose(rig,arm[2]))
  var poles=[]
  for arm in arms:
   var shoulder=Pose.global_pose(rig,arm[0]).origin
   var elbow=Pose.global_pose(rig,arm[1]).origin
   var wrist=Pose.global_pose(rig,arm[2]).origin
   poles.append((elbow-shoulder).slide(shoulder.direction_to(wrist)).normalized())
  var neck_basis=Pose.global_pose(rig,neck).basis
  var parent_basis=Pose.global_pose(rig,rig.get_bone_parent(pelvis)).basis.inverse()
  var times=[0.0,profile.peak,profile.settle]
  for frame in range(1,ceili(profile.settle*60)):times.append(frame/60.0)
  times.sort()
  for time in times:
   Fit.apply(rig,stance)
   if time>0.0 and time<profile.settle:
    var lean=smoothstep(.004,profile.peak,time)*(1.0-smoothstep(profile.peak+.028,profile.settle,time))
    var weight=smoothstep(.028,profile.peak,time)*(1.0-smoothstep(profile.peak+.044,profile.settle,time))
    rig.set_bone_pose_position(pelvis,rig.get_bone_pose_position(pelvis)+parent_basis*profile.hips*weight)
    for side in 2:Pose.place_foot(rig,legs[side],feet[side].ankle,feet[side].toe,feet[side].pole)
    Pose.turn(rig,chest,Basis.from_euler(profile.chest*lean))
    Pose.align(rig,neck,Basis.from_euler(profile.neck*lean)*neck_basis)
    for side in 2:
     var hand: Transform3D=hands[side]
     Pose.place_chain(rig,arms[side],hand.origin+profile.hands[side]*lean,poles[side])
     Pose.align(rig,arms[side][2],Basis.from_euler(profile.wrists[side]*lean)*hand.basis)
   for entry in tracks:
    var bone=entry.bone
    match entry.type:
     Pose.POS:clip.position_track_insert_key(entry.key,time,rig.get_bone_pose_position(bone))
     Pose.ROT:clip.rotation_track_insert_key(entry.key,time,rig.get_bone_pose_rotation(bone))
     Pose.SCL:clip.scale_track_insert_key(entry.key,time,rig.get_bone_pose_scale(bone))
  Fit.apply(rig,original)
  rig.force_update_all_bone_transforms()
  if library.add_animation(profile.clip,clip)!=OK:return "Could not add Mara’s axe recoil."
  var critical=profile.clip==HEAVY
  var contact={"clip":profile.clip,"from":0.0,"to":profile.peak,"duration":profile.peak}
  if critical:contact.camera="defender_detail"
  poses["critical_stagger" if critical else "braced_hit"]=contact
  poses["critical_hit_recover" if critical else "hit_recover"]={
   "clip":profile.clip,"from":profile.peak,"to":profile.settle,"duration":profile.settle-profile.peak}
 return ""
