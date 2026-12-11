extends RefCounted
## Yuna pivots out of the line with one boot planted, holds the opening
## through the miss, and draws her lead foot back before she can answer.

const Pose=preload("res://scripts/skeletal_pose.gd")
const Fit=preload("res://scripts/fighter_recovery.gd")
const Estoc=preload("res://scripts/estoc_hold.gd")
const CLIP="YunaOutsidePivot"
const CLEAR=.22
const RETURN=.67

static func poses() -> Dictionary:
 return {
  "evade":{"clip":CLIP,"from":0.0,"to":CLEAR,"camera":"defender_pivot","miss_offset":Vector3(-.24,0,0)},
  "evade_recover":{"clip":CLIP,"from":CLEAR,"to":RETURN,"duration":.32},
 }

static func install(player: AnimationPlayer,rig: Skeleton3D) -> String:
 var idle=player.get_animation("Sword_Idle")
 var pelvis=rig.find_bone("pelvis")
 var chest=rig.find_bone("spine_02")
 var neck=rig.find_bone("neck_01")
 var legs=[Fit.LEFT.map(rig.find_bone),Fit.RIGHT.map(rig.find_bone)]
 var arms=[Fit.FREE_ARM.map(rig.find_bone),["upperarm_r","lowerarm_r","hand_r"].map(rig.find_bone)]
 if idle==null or [pelvis,chest,neck].has(-1) or (legs+arms).any(func(chain):return chain.has(-1)):
  return "Yuna’s sidestep needs the fitted Duelist rig."
 var animation=Animation.new()
 animation.length=RETURN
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
 var times=[0.0,CLEAR,RETURN]
 for frame in range(1,ceili(RETURN*60)):times.append(frame/60.0)
 times.sort()
 for time in times:
  Fit.apply(rig,stance)
  if time>0.0 and time<RETURN:
   var rise=smoothstep(.018,.20,time)
   var draw_back=smoothstep(.34,.62,time)
   var turn=smoothstep(.004,.18,time)*(1.0-smoothstep(.29,.63,time))
   var shift=Vector3(.172,-.096,-.133)*turn
   var pelvis_parent=Pose.global_pose(rig,rig.get_bone_parent(pelvis)).basis.inverse()
   rig.set_bone_pose_position(pelvis,rig.get_bone_pose_position(pelvis)+pelvis_parent*shift)
   var lead: Transform3D=feet[0].ankle
   lead.origin+=Vector3(.265,0,-.109)*(rise-draw_back)
   lead.origin.y+=.067*sin(PI*rise)+.062*sin(PI*draw_back)
   lead.basis=Basis(Vector3.UP,.38*(rise-draw_back))*lead.basis
   Pose.place_foot(rig,legs[0],lead,feet[0].toe,feet[0].pole)
   Pose.place_foot(rig,legs[1],feet[1].ankle,feet[1].toe,feet[1].pole)
   Pose.turn(rig,chest,Basis.from_euler(Vector3(.16,.59,-.20)*turn))
   Pose.align(rig,neck,Basis.from_euler(Vector3(-.02,.14,-.05)*turn)*neck_ready)
   # One palm balances the turn. The blade draws in beside her hip so
   # it clears the incoming edge and can immediately come back to guard.
   var free_hand: Transform3D=wrists[0]
   var sword_hand: Transform3D=wrists[1]
   Pose.place_chain(rig,arms[0],free_hand.origin+Vector3(.19,.112,-.20)*turn,elbows[0])
   Pose.align(rig,arms[0][2],Basis.from_euler(Vector3(-.33,.42,-.26)*turn)*free_hand.basis)
   Pose.place_chain(rig,arms[1],sword_hand.origin+Vector3(.046,-.12,-.19)*turn,elbows[1])
   Pose.align(rig,arms[1][2],Basis.from_euler(Vector3(.17,-.47,-.42)*turn)*sword_hand.basis)
  for entry in tracks:
   var bone=entry.bone
   match entry.type:
    Pose.POS:animation.position_track_insert_key(entry.key,time,rig.get_bone_pose_position(bone))
    Pose.ROT:animation.rotation_track_insert_key(entry.key,time,rig.get_bone_pose_rotation(bone))
    Pose.SCL:animation.scale_track_insert_key(entry.key,time,rig.get_bone_pose_scale(bone))
 Fit.apply(rig,original)
 rig.force_update_all_bone_transforms()
 if player.get_animation_library("").add_animation(CLIP,animation)!=OK:return "Could not add Yuna’s sidestep."
 return ""
