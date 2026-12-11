extends "res://scripts/weapon_floor.gd"
# A restrained axe/hammer settle keeps the heavy head below the face.
# Fit only arm rotations, then return to the existing relaxed victory hold.
const HALE_FINISH="HaleSettlesTheHead"
const HALE_DURATION=.71
var lift=0.0
var heavy_settle=false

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

func install_hale_finish(player: AnimationPlayer,poses: Dictionary) -> String:
 var animation=flourish(player,HALE_DURATION,[[0,0],[.13,.30],[.29,.96],[.40,1.0],[.54,.55],[HALE_DURATION,0]])
 # Keep the boots on the first stance instead of carrying the source idle’s
 # weight shift into the transition back to guard.
 for track in animation.get_track_count():
  if animation.track_get_type(track) not in [Animation.TYPE_POSITION_3D,Animation.TYPE_ROTATION_3D,Animation.TYPE_SCALE_3D]:continue
  for key in range(animation.track_get_key_count(track)-1,0,-1):animation.track_remove_key(track,key)
 var idle=player.get_animation("Idle")
 for joint in [["spine_02",-.14,.17],["Head",-.28,.28],["upperarm_l",.15,-.14]]:
  var path=NodePath("Armature/Skeleton3D:"+joint[0])
  var track=idle.find_track(path,Animation.TYPE_ROTATION_3D)
  var bone=rig.find_bone(joint[0])
  if track<0 or bone<0:return "Hale’s finishing pose needs "+joint[0]+"."
  var rest=rig.get_bone_global_rest(bone).basis.inverse()
  animation.remove_track(animation.find_track(path,Animation.TYPE_ROTATION_3D))
  var fresh=animation.add_track(Animation.TYPE_ROTATION_3D);animation.track_set_path(fresh,path)
  for pair in [[0.0,0.0],[.13,.19],[.28,.76],[.39,1.0],[.52,.66],[HALE_DURATION,0.0]]:
   var rotation=idle.rotation_track_interpolate(track,0.0)
   rotation*=Quaternion((rest*Vector3.UP).normalized(),joint[1]*pair[1])
   rotation*=Quaternion((rest*Vector3.RIGHT).normalized(),joint[2]*pair[1])
   animation.rotation_track_insert_key(fresh,pair[0],rotation.normalized())
 var library=player.get_animation_library("")
 if library.add_animation(HALE_FINISH,animation)!=OK:return "Could not add Hale’s heavy weapon settle."
 heavy_settle=true
 poses.victory_flourish={"clip":HALE_FINISH,"from":0.0,"to":HALE_DURATION,"duration":HALE_DURATION,"camera":"sword_signal"}
 return ""

func combat_pose(key: String):
 active=key=="victory_flourish"
 if not active:lift=0
func target_pose() -> Transform3D:
 var goal=rig.get_bone_global_pose(chain[0]);var amount=smoothstep(0,1,lift)
 if heavy_settle:
  goal.origin+=Vector3(-.09,-.142,-.065)*amount
  goal.basis=Basis(Vector3.UP,-.21*amount)*Basis(Vector3.RIGHT,.72*amount)*goal.basis
 else:
  goal.origin+=Vector3(0,.10,.04)*amount
  goal.basis=Basis(Vector3.RIGHT,.30*amount)*goal.basis
 return clear_floor(goal)
func solve() -> Array[Quaternion]:
 if active:return super()
 var originals: Array[Quaternion]=[]
 for bone in chain:originals.append(rig.get_bone_pose_rotation(bone))
 return originals
