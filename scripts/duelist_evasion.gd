extends RefCounted
## Fit each evasion from the equipped guard and return to that same stance.
## Yuna pivots around her back boot. Nell folds below the passing blade.

const Pose=preload("res://scripts/skeletal_pose.gd")
const Fit=preload("res://scripts/fighter_recovery.gd")
const Estoc=preload("res://scripts/estoc_hold.gd")
const STYLES={
 "yuna":{"clip":"YunaOutsidePivot","clear":.22,"duration":.67,"recover":.32,"camera":"defender_pivot","miss":Vector3(-.24,0,0)},
 "nell":{"clip":"NellUnderTheEdge","clear":.205,"duration":.64,"recover":.34,"camera":"defender_detail","miss":Vector3(.23,.06,0)},
}

static func poses(id: String) -> Dictionary:
 var style=STYLES[id]
 return {
  "evade":{"clip":style.clip,"from":0.0,"to":style.clear,"camera":style.camera,"miss_offset":style.miss},
  "evade_recover":{"clip":style.clip,"from":style.clear,"to":style.duration,"duration":style.recover},
 }

static func install(player: AnimationPlayer,rig: Skeleton3D,id: String) -> String:
 var style=STYLES[id]
 var duration: float=style.duration
 var idle=player.get_animation("Sword_Idle")
 var pelvis=rig.find_bone("pelvis")
 var chest=rig.find_bone("spine_02")
 var neck=rig.find_bone("neck_01")
 var legs=[Fit.LEFT.map(rig.find_bone),Fit.RIGHT.map(rig.find_bone)]
 var arms=[Fit.FREE_ARM.map(rig.find_bone),["upperarm_r","lowerarm_r","hand_r"].map(rig.find_bone)]
 if idle==null or [pelvis,chest,neck].has(-1) or (legs+arms).any(func(chain):return chain.has(-1)):
  return "The evasion needs the fitted Duelist rig."
 var animation=Animation.new()
 animation.length=duration
 var tracks=Fit.make_tracks(rig,animation,idle,idle)
 var original=Fit.local_poses(rig)
 Fit.sample(rig,original,idle,tracks,0,0.0)
 if rig.has_node("EstocArm"):
  var ready=Estoc.carry_at(Pose.global_pose(rig,arms[1][0]).origin)
  Pose.place_chain(rig,arms[1],ready.origin,Estoc.CARRY_POLE)
  Pose.align(rig,arms[1][2],ready.basis)
 var stance=Fit.local_poses(rig)
 var feet=legs.map(func(leg):return Fit.foot_pose(rig,leg))
 var neck_ready=Pose.global_pose(rig,neck).basis
 var wrists=arms.map(func(arm):return Pose.global_pose(rig,arm[2]))
 var elbows=[]
 for arm in arms:
  var shoulder=Pose.global_pose(rig,arm[0]).origin
  var elbow=Pose.global_pose(rig,arm[1]).origin
  var wrist=Pose.global_pose(rig,arm[2]).origin
  elbows.append((elbow-shoulder).slide(shoulder.direction_to(wrist)).normalized())
 var times=[0.0,style.clear,duration]
 for frame in range(1,ceili(duration*60)):times.append(frame/60.0)
 times.sort()
 for time in times:
  Fit.apply(rig,stance)
  if time>0.0 and time<duration:
   var motion=fold_under_edge(time) if id=="nell" else pivot_outside(time)
   var pelvis_parent=Pose.global_pose(rig,rig.get_bone_parent(pelvis)).basis.inverse()
   rig.set_bone_pose_position(pelvis,rig.get_bone_pose_position(pelvis)+pelvis_parent*motion.hips)
   var lead: Transform3D=feet[0].ankle
   lead.origin+=motion.lead
   lead.basis=Basis(Vector3.UP,motion.heel_turn)*lead.basis
   Pose.place_foot(rig,legs[0],lead,feet[0].toe,feet[0].pole)
   Pose.place_foot(rig,legs[1],feet[1].ankle,feet[1].toe,feet[1].pole)
   Pose.turn(rig,chest,Basis.from_euler(motion.chest))
   Pose.align(rig,neck,Basis.from_euler(motion.neck)*neck_ready)
   for side in 2:
    var hand: Transform3D=wrists[side]
    Pose.place_chain(rig,arms[side],hand.origin+motion.hands[side],elbows[side])
    Pose.align(rig,arms[side][2],Basis.from_euler(motion.wrists[side])*hand.basis)
  for entry in tracks:
   var bone=entry.bone
   match entry.type:
    Pose.POS:animation.position_track_insert_key(entry.key,time,rig.get_bone_pose_position(bone))
    Pose.ROT:animation.rotation_track_insert_key(entry.key,time,rig.get_bone_pose_rotation(bone))
    Pose.SCL:animation.scale_track_insert_key(entry.key,time,rig.get_bone_pose_scale(bone))
 Fit.apply(rig,original)
 rig.force_update_all_bone_transforms()
 if player.get_animation_library("").add_animation(style.clip,animation)!=OK:return "Could not add the fitted evasion."
 return ""

static func pivot_outside(time: float) -> Dictionary:
 var rise=smoothstep(.018,.20,time)
 var draw_back=smoothstep(.34,.62,time)
 var turn=smoothstep(.004,.18,time)*(1.0-smoothstep(.29,.63,time))
 var step=rise-draw_back
 var lead=Vector3(.265,0,-.109)*step
 lead.y=.067*sin(PI*rise)+.062*sin(PI*draw_back)
 return {
  "hips":Vector3(.172,-.096,-.133)*turn,"lead":lead,"heel_turn":.38*step,
  "chest":Vector3(.16,.59,-.20)*turn,"neck":Vector3(-.02,.14,-.05)*turn,
  "hands":[Vector3(.19,.112,-.20)*turn,Vector3(.046,-.12,-.19)*turn],
  "wrists":[Vector3(-.33,.42,-.26)*turn,Vector3(.17,-.47,-.42)*turn],
 }

static func fold_under_edge(time: float) -> Dictionary:
 # Keep the weapon high and close as Nell folds underneath the swing.
 var crouch=smoothstep(.008,.178,time)*(1.0-smoothstep(.285,.615,time))
 return {
  "hips":Vector3(-.219,-.190,.088)*crouch,"lead":Vector3.ZERO,"heel_turn":0.0,
  "chest":Vector3(-.27,.28,.33)*crouch,"neck":Vector3(.12,-.16,.19)*crouch,
  "hands":[Vector3(-.086,-.185,-.035)*crouch,Vector3(-.205,-.106,.076)*crouch],
  "wrists":[Vector3(-.18,.31,.22)*crouch,Vector3(.33,.34,-.12)*crouch],
 }
