extends "res://scripts/weapon_floor.gd"
# Personal finishes keep the weapon fitted to the hand and return to the
# same relaxed victory hold.
const HALE_FINISH="HaleSettlesTheHead"
const DAX_FINISH="DaxChecksTheQuay"
const HALE_DURATION=.71
const DAX_DURATION=.65
const PERSONAL_FINISHES={
 "hale":{
  "clip":HALE_FINISH,"duration":HALE_DURATION,"camera":"sword_signal",
  "weapon_keys":[[0,0],[.13,.30],[.29,.96],[.40,1.0],[.54,.55],[.71,0]],
  "body_keys":[[0.0,0.0],[.13,.19],[.28,.76],[.39,1.0],[.52,.66],[.71,0.0]],
  "joints":[["spine_02",-.14,.17],["Head",-.28,.28],["upperarm_l",.15,-.14]],
  "wrist_position":Vector3(-.09,-.142,-.065),"wrist_turn":-.21,"wrist_pitch":.72,
 },
 "dax":{
  "clip":DAX_FINISH,"duration":DAX_DURATION,"camera":"sword_signal",
  "weapon_keys":[[0,0],[.12,.44],[.28,1.0],[.41,.70],[.56,.12],[.65,0]],
  "body_keys":[[0.0,0.0],[.11,.32],[.27,.92],[.38,1.0],[.49,.67],[.65,0.0]],
  "joints":[["spine_02",.17,-.075],["Head",.30,-.088],["upperarm_l",-.12,.16]],
  "wrist_position":Vector3(.043,.095,-.046),"wrist_turn":.31,"wrist_pitch":-.35,
 },
}
var lift=0.0
var finish_profile={}

func setup(skeleton: Skeleton3D,grip: Node3D):
 configure(skeleton,Transform3D.IDENTITY);fit_prop(grip.get_parent(),grip.get_node("Weapon"));active=false
func configure_animations(player: AnimationPlayer):
 # Library growth while paused must not retain stale animation caches.
 player.stop()
 var animation=flourish(player,.20,[[0,0],[.04,.2],[.10,1],[.20,0]])
 var library=player.get_animation_library("")
 if library.has_animation("AxeFinishFlourish"):library.remove_animation("AxeFinishFlourish")
 library.add_animation("AxeFinishFlourish",animation)

func flourish(player: AnimationPlayer,duration: float,keys: Array) -> Animation:
 var animation=player.get_animation("Idle").duplicate(true);animation.length=duration
 var track=animation.add_track(Animation.TYPE_VALUE);animation.track_set_path(track,NodePath("Armature/Skeleton3D/AxeFinish:lift"));animation.track_set_interpolation_type(track,Animation.INTERPOLATION_CUBIC)
 for pair in keys:animation.track_insert_key(track,pair[0],float(pair[1]))
 return animation

func install_personal_finish(player: AnimationPlayer,poses: Dictionary,id: String) -> String:
 var profile: Dictionary=PERSONAL_FINISHES[id]
 var animation=flourish(player,profile.duration,profile.weapon_keys)
 # Keep the boots on the first stance instead of carrying the source idle’s
 # weight shift into the transition back to guard.
 for track in animation.get_track_count():
  if animation.track_get_type(track) not in [Animation.TYPE_POSITION_3D,Animation.TYPE_ROTATION_3D,Animation.TYPE_SCALE_3D]:continue
  for key in range(animation.track_get_key_count(track)-1,0,-1):animation.track_remove_key(track,key)
 var idle=player.get_animation("Idle")
 for joint in profile.joints:
  var path=NodePath("Armature/Skeleton3D:"+joint[0])
  var track=idle.find_track(path,Animation.TYPE_ROTATION_3D)
  var bone=rig.find_bone(joint[0])
  if track<0 or bone<0:return "The finishing pose for "+id+" needs "+joint[0]+"."
  var rest=rig.get_bone_global_rest(bone).basis.inverse()
  animation.remove_track(animation.find_track(path,Animation.TYPE_ROTATION_3D))
  var fresh=animation.add_track(Animation.TYPE_ROTATION_3D);animation.track_set_path(fresh,path)
  for pair in profile.body_keys:
   var rotation=idle.rotation_track_interpolate(track,0.0)
   rotation*=Quaternion((rest*Vector3.UP).normalized(),joint[1]*pair[1])
   rotation*=Quaternion((rest*Vector3.RIGHT).normalized(),joint[2]*pair[1])
   animation.rotation_track_insert_key(fresh,pair[0],rotation.normalized())
 var library=player.get_animation_library("")
 if library.add_animation(profile.clip,animation)!=OK:return "Could not add the axe finish for "+id+"."
 finish_profile=profile
 poses.victory_flourish={"clip":profile.clip,"from":0.0,"to":profile.duration,"duration":profile.duration,"camera":profile.camera}
 return ""

func combat_pose(key: String):
 active=key=="victory_flourish"
 if not active:lift=0
func target_pose() -> Transform3D:
 var goal=rig.get_bone_global_pose(chain[0]);var amount=smoothstep(0,1,lift)
 if not finish_profile.is_empty():
  goal.origin+=finish_profile.wrist_position*amount
  goal.basis=Basis(Vector3.UP,finish_profile.wrist_turn*amount)*Basis(Vector3.RIGHT,finish_profile.wrist_pitch*amount)*goal.basis
 else:
  goal.origin+=Vector3(0,.10,.04)*amount
  goal.basis=Basis(Vector3.RIGHT,.30*amount)*goal.basis
 return clear_floor(goal)
func solve() -> Array[Quaternion]:
 if active:return super()
 var originals: Array[Quaternion]=[]
 for bone in chain:originals.append(rig.get_bone_pose_rotation(bone))
 return originals
