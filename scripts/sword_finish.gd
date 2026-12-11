extends "res://scripts/weapon_floor.gd"
# A small blade lift punctuates the resolved win, then returns to the existing
# relaxed hold. Only the fitted arm rotates; body animation and grips stay intact.
var lift=0.0
var inspecting_road=false
const SILAS_FINISH="SilasChecksTheRoad"
const SILAS_DURATION=.65

func setup(skeleton: Skeleton3D,grip: Node3D):
 configure(skeleton,Transform3D.IDENTITY)
 fit_prop(grip.get_parent(),grip.get_node("Weapon"));active=false

func configure_animations(player: AnimationPlayer):
 var animation=flourish(player,.20,[[0,0],[.04,.25],[.10,1],[.20,0]])
 var library=player.get_animation_library("")
 if library.has_animation("SwordFinishFlourish"):library.remove_animation("SwordFinishFlourish")
 library.add_animation("SwordFinishFlourish",animation)

func flourish(player: AnimationPlayer,duration: float,keys: Array) -> Animation:
 var animation=player.get_animation("Idle").duplicate(true);animation.length=duration
 var track=animation.add_track(Animation.TYPE_VALUE)
 animation.track_set_path(track,NodePath("Armature/Skeleton3D/SwordFinish:lift"))
 animation.track_set_interpolation_type(track,Animation.INTERPOLATION_CUBIC)
 for pair in keys:animation.track_insert_key(track,pair[0],float(pair[1]))
 return animation

func install_silas_finish(player: AnimationPlayer,poses: Dictionary) -> String:
 var animation=flourish(player,SILAS_DURATION,[[0,0],[.13,.64],[.24,1.0],[.43,.88],[.53,.44],[SILAS_DURATION,0]])
 var idle=player.get_animation("Idle")
 for joint in [["spine_02",.12,.055],["Head",.37,-.07]]:
  var path=NodePath("Armature/Skeleton3D:"+joint[0])
  var track=idle.find_track(path,Animation.TYPE_ROTATION_3D)
  var bone=rig.find_bone(joint[0])
  if track<0 or bone<0:return "Silas’s finishing gesture needs "+joint[0]+"."
  var rest=rig.get_bone_global_rest(bone).basis.inverse()
  animation.remove_track(animation.find_track(path,Animation.TYPE_ROTATION_3D))
  var fresh=animation.add_track(Animation.TYPE_ROTATION_3D);animation.track_set_path(fresh,path)
  for pair in [[0.0,0.0],[.13,.13],[.29,.69],[.40,1.0],[.53,.49],[SILAS_DURATION,0.0]]:
   var rotation=idle.rotation_track_interpolate(track,pair[0])
   rotation*=Quaternion((rest*Vector3.UP).normalized(),joint[1]*pair[1])
   rotation*=Quaternion((rest*Vector3.RIGHT).normalized(),joint[2]*pair[1])
   animation.rotation_track_insert_key(fresh,pair[0],rotation.normalized())
 var library=player.get_animation_library("")
 if library.add_animation(SILAS_FINISH,animation)!=OK:return "Could not install Silas’s finishing gesture."
 inspecting_road=true
 poses.victory_flourish={"clip":SILAS_FINISH,"from":0.0,"to":SILAS_DURATION,"duration":SILAS_DURATION,"camera":"sword_signal"}
 return ""

func combat_pose(key: String):
 active=key=="victory_flourish"
 if not active:lift=0

func target_pose() -> Transform3D:
 var goal=rig.get_bone_global_pose(chain[0]);var amount=smoothstep(0,1,lift)
 if inspecting_road:
  goal.origin+=Vector3(-.061,-.051,-.082)*amount
  goal.basis=Basis(Vector3.UP,.22*amount)*Basis(Vector3.RIGHT,.46*amount)*goal.basis
 else:
  goal.origin+=Vector3(0,.10,.02)*amount
  goal.basis=Basis(Vector3.RIGHT,-.35*amount)*goal.basis
 return clear_floor(goal)

func solve() -> Array[Quaternion]:
 if active:return super()
 var originals: Array[Quaternion]=[]
 for bone in chain:originals.append(rig.get_bone_pose_rotation(bone))
 return originals
