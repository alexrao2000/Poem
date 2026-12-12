extends "res://scripts/authored_lance.gd"
## Company riders bring the lance into the same fitted thrust from distinct preparations.
const ELIAN_PREPARATION="ElianCollectsTheReins"
const BRAM_PREPARATION="BramSetsThePoint"
const UNA_PREPARATION="UnaOpensHerGuard"
const SeatedMotion=preload("res://scripts/jory_rider_motion.gd")
const ELIAN_RECOIL="ElianRaisesTheHaft"
const ELIAN_STAGGER="ElianShortensTheReins"
const ELIAN_RECOIL_PEAK=.16
const ELIAN_RECOIL_END=.47
const ELIAN_STAGGER_PEAK=.24
const ELIAN_STAGGER_END=.69
const ELIAN_CARRY=[0.0,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO]
const ELIAN_RECOIL_KEYS=[
 ELIAN_CARRY,
 [.055,Vector3(.043,-.014,-.024),Vector3(-.059,.100,.030),Vector3(.28,0,0)],
 [ELIAN_RECOIL_PEAK,Vector3(.091,-.039,-.061),Vector3(-.144,.252,.093),Vector3(.81,0,0)],
 [.27,Vector3(.053,-.027,-.038),Vector3(-.086,.161,.075),Vector3(.52,0,0)],
 [ELIAN_RECOIL_END,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO],
]
const ELIAN_STAGGER_KEYS=[
 ELIAN_CARRY,
 [.06,Vector3(.056,-.033,-.024),Vector3(-.117,.104,.054),Vector3(.33,0,0)],
 [.145,Vector3(.122,-.075,-.072),Vector3(-.251,.262,.104),Vector3(.88,0,0)],
 [ELIAN_STAGGER_PEAK,Vector3(.146,-.092,-.090),Vector3(-.195,.335,.135),Vector3(1,0,0)],
 [.36,Vector3(.077,-.057,-.049),Vector3(-.041,.238,.100),Vector3(.74,0,0)],
 [.52,Vector3(.031,-.033,-.023),Vector3(.054,.091,.041),Vector3(.33,0,0)],
 [ELIAN_STAGGER_END,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO],
]
const PREPARATIONS={
 "elian":{"clip":ELIAN_PREPARATION,"grip":"rider_finish","duration":.47},
 "bram":{"clip":BRAM_PREPARATION,"grip":"couch","duration":.42},
 "una":{"clip":UNA_PREPARATION,"grip":"outside_guard","duration":.49}
}
const GRIP_PATH="Armature/Skeleton3D/WeaponHand/Grip:"
var rein_pad=Vector3.ZERO
var slump=0.0
var couch=0.0
var outside_guard=0.0
var recoil=0.0
var rider_finish=0.0
var recovery_carry=0.0
var rider_pose="idle"
func arm_driver() -> Script:return preload("res://scripts/rider_hold.gd")
func configure_animations(player: AnimationPlayer) -> String:
 var error=super(player)
 if not error.is_empty():return error
 var rig=get_parent().get_parent();var original=[]
 for bone in range(rig.get_bone_count()):original.append([rig.get_bone_pose_position(bone),rig.get_bone_pose_rotation(bone),rig.get_bone_pose_scale(bone)])
 player.play("Sword_Idle");player.seek(0,true,true);player.pause();rig.force_update_all_bone_transforms()
 var mirror=Basis.from_scale(Vector3(-1,1,1));var hand=rig.get_bone_global_pose(rig.find_bone("hand_r"));var left_rotations={}
 for digit in ["thumb","index","middle","ring","pinky"]:
  var parent_basis=Basis.IDENTITY
  for part in ["01","02","03"]:
   var bone=rig.find_bone(digit+"_"+part+"_r");var left_bone=rig.find_bone(digit+"_"+part+"_l")
   var desired=mirror*(hand.affine_inverse()*rig.get_bone_global_pose(bone)).basis*mirror
   var local=(parent_basis.inverse()*desired).get_rotation_quaternion().normalized();parent_basis=desired
   left_rotations[digit+"_"+part+"_l"]=local;rig.set_bone_pose_rotation(left_bone,local)
 rig.force_update_all_bone_transforms();var left_hand=rig.get_bone_global_pose(rig.find_bone("hand_l"));rein_pad=Vector3.ZERO
 for name_value in ["index_04_leaf_l","middle_04_leaf_l"]:rein_pad+=left_hand.affine_inverse()*rig.get_bone_global_pose(rig.find_bone(name_value)).origin*.5
 for bone in range(rig.get_bone_count()):rig.set_bone_pose_position(bone,original[bone][0]);rig.set_bone_pose_rotation(bone,original[bone][1]);rig.set_bone_pose_scale(bone,original[bone][2])
 player.stop()
 for name_value in player.get_animation_list():
  var animation=player.get_animation(name_value)
  for track in range(animation.get_track_count()-1,-1,-1):
   var path=animation.track_get_path(track)
   if animation.track_get_type(track)==Animation.TYPE_ROTATION_3D and path.get_subname_count()==1 and left_rotations.has(str(path.get_subname(0))):animation.remove_track(track)
  for bone in left_rotations:
   var track=animation.add_track(Animation.TYPE_ROTATION_3D);animation.track_set_path(track,NodePath("Armature/Skeleton3D:"+bone));animation.track_insert_key(track,0,left_rotations[bone])
 var library=player.get_animation_library("");var down=player.get_animation("Idle").duplicate(true);down.length=1
 var fall_track=down.add_track(Animation.TYPE_VALUE);down.track_set_path(fall_track,NodePath("Armature/Skeleton3D/WeaponHand/Grip:slump"));down.track_insert_key(fall_track,0,0.0);down.track_insert_key(fall_track,1,1.0)
 if library.has_animation("RiderDown"):library.remove_animation("RiderDown")
 library.add_animation("RiderDown",down)
 # Keep the seat in one place; the selected source clips contribute upper-body
 # motion while the mounted support owns both legs.
 var pelvis=rig.find_bone("pelvis");var root_pose=rig.get_bone_global_rest(rig.get_bone_parent(pelvis));var seat=root_pose.affine_inverse()*Vector3(0,1.61-owner.get_node("Mount").base_lift,-.06)
 for clip in player.get_animation_list():
  var animation=player.get_animation(clip);var path=NodePath("Armature/Skeleton3D:pelvis");var track=animation.find_track(path,Animation.TYPE_POSITION_3D)
  if track>=0:animation.remove_track(track)
  track=animation.add_track(Animation.TYPE_POSITION_3D);animation.track_set_path(track,path);animation.track_insert_key(track,0,seat)
 return ""

func install_mounted_preparation(player: AnimationPlayer,poses: Dictionary,id: String) -> String:
 var preparation=PREPARATIONS[id]
 var name_value: String=preparation.clip
 var source=player.get_animation(poses.windup.clip)
 var clip=source.duplicate(true)
 var lift_track=clip.find_track(NodePath(GRIP_PATH+"lift"),Animation.TYPE_VALUE)
 if lift_track<0:return name_value+" needs a lance lift track."
 for index in range(clip.track_get_key_count(lift_track)-1,-1,-1):clip.track_remove_key(lift_track,index)
 var grip_track=clip.add_track(Animation.TYPE_VALUE)
 clip.track_set_path(grip_track,NodePath(GRIP_PATH+preparation.grip))
 var brace_track=clip.add_track(Animation.TYPE_VALUE)
 clip.track_set_path(brace_track,NodePath("../Mount:brace"))
 for frame in range(61):
  var phase=frame/60.0
  var time=lerpf(poses.windup.from,poses.windup.to,phase)
  match id:
   "elian":
    var collection=smoothstep(0.0,.32,phase)*(1.0-smoothstep(.39,.86,phase))
    var raise_weight=smoothstep(0.0,.29,phase)*(1.0-smoothstep(.33,.60,phase))
    clip.track_insert_key(lift_track,time,smoothstep(.21,1.0,phase))
    clip.track_insert_key(grip_track,time,raise_weight*.89)
    clip.track_insert_key(brace_track,time,Vector3(.105,-.031,-.059)*collection)
   "bram":
    var settle=smoothstep(.09,.43,phase)*(1.0-smoothstep(.58,.94,phase))
    var tuck=smoothstep(.10,.47,phase)*(1.0-smoothstep(.61,1.0,phase))
    clip.track_insert_key(lift_track,time,smoothstep(.06,.68,phase))
    clip.track_insert_key(grip_track,time,tuck*.87)
    clip.track_insert_key(brace_track,time,Vector3(-.077,-.038,-.059)*settle)
   "una":
    var draw=smoothstep(.08,.37,phase)*(1.0-smoothstep(.47,.93,phase))
    var collection=smoothstep(.08,.32,phase)*(1.0-smoothstep(.42,.88,phase))
    clip.track_insert_key(lift_track,time,smoothstep(.18,.92,phase))
    clip.track_insert_key(grip_track,time,draw)
    clip.track_insert_key(brace_track,time,Vector3(.065,-.024,.021)*collection)
 if player.get_animation_library("").add_animation(name_value,clip)!=OK:
  return "Could not install "+name_value+"."
 poses.windup.clip=name_value
 poses.windup.duration=preparation.duration
 return ""

func install_elian_recoil(player: AnimationPlayer,poses: Dictionary) -> String:
 var source=player.get_animation("LanceIdle")
 var chest=source.find_track(SeatedMotion.CHEST,Animation.TYPE_ROTATION_3D) if source!=null else -1
 if chest<0:return "Elian’s recovery needs the fitted Rider idle."
 var library=player.get_animation_library("")
 for definition in [[ELIAN_RECOIL,ELIAN_RECOIL_KEYS],[ELIAN_STAGGER,ELIAN_STAGGER_KEYS]]:
  var clip=SeatedMotion.seated_clip(source,chest,definition[1],["rider_finish"])
  if library.add_animation(definition[0],clip)!=OK:return "Could not install Elian’s mounted recovery."
 poses.braced_hit={"clip":ELIAN_RECOIL,"from":0.0,"to":ELIAN_RECOIL_PEAK,"duration":ELIAN_RECOIL_PEAK}
 poses.hit_recover={"clip":ELIAN_RECOIL,"from":ELIAN_RECOIL_PEAK,"to":ELIAN_RECOIL_END,"duration":ELIAN_RECOIL_END-ELIAN_RECOIL_PEAK}
 poses.critical_stagger={"clip":ELIAN_STAGGER,"from":0.0,"to":ELIAN_STAGGER_PEAK,"duration":ELIAN_STAGGER_PEAK,"camera":"mounted_recoil"}
 poses.critical_hit_recover={"clip":ELIAN_STAGGER,"from":ELIAN_STAGGER_PEAK,"to":ELIAN_STAGGER_END,"duration":ELIAN_STAGGER_END-ELIAN_STAGGER_PEAK}
 return ""

func combat_pose(key: String):
 super("evade" if key=="evade_recover" else key);slump=0.0;rider_pose=key;recovery_carry=0.0
 if key not in ["strike","recover"]:couch=0.0
 if key not in ["braced_hit","hit_recover"]:recoil=0.0
 if key!="victory_flourish":rider_finish=0.0
 outside_guard=0.0
