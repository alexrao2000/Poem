extends "res://scripts/authored_sword.gd"
# Original axes share the source palm fit and finger pose with the sword rig.
const DAX_WINDUP="DaxDrawsTheAxe"
var floor_fit: SkeletonModifier3D
func equipment_kind() -> String:return "axe"

func fit_handle():
 super()
 if not has_node("Weapon/AxeShaft"):return
 get_node("Weapon/AxeShaft").scale=Vector3(handle_radius/.029,1,handle_radius/.029)
 var anchor=get_parent() as BoneAttachment3D
 if anchor==null:return
 var rig=anchor.get_parent() as Skeleton3D
 if floor_fit==null:
  floor_fit=preload("res://scripts/weapon_floor.gd").new();floor_fit.name="WeaponFloor";rig.add_child(floor_fit);floor_fit.configure(rig,Transform3D.IDENTITY)
 floor_fit.fit_prop(anchor,get_node("Weapon"))
 if finish_arm==null:
  finish_arm=preload("res://scripts/axe_finish.gd").new();finish_arm.name="AxeFinish";rig.add_child(finish_arm);finish_arm.setup(rig,self)

func configure_animations(player: AnimationPlayer) -> String:
 if not player.has_animation("Idle"):return "The axe rig needs its idle clip"
 var error=super(player)
 if not error.is_empty():return error
 var anticipation=preload("res://scripts/sword_anticipation.gd")
 var rig=get_parent().get_parent()
 error=anticipation.configure(player,rig,"AxeCriticalAttack",-.34,.10)
 if error.is_empty() and equipped=="casting_axe":error=anticipation.configure(player,rig,"AxeThrowAttack",-.55,.20)
 return error

func install_dax_windup(player: AnimationPlayer,windup: Dictionary) -> String:
 var rig=get_parent().get_parent() as Skeleton3D
 var source=player.get_animation(windup.clip)
 var animation=source.duplicate(true)
 # Pull the right elbow in as the shoulders turn. Release both accents
 # into the same contact clip the other Corsairs already use.
 var accents=[
  ["spine_02",Vector3.UP,-.27,Vector3.RIGHT,.12],
  ["upperarm_r",Vector3.RIGHT,.25,Vector3.FORWARD,-.22],
 ]
 for accent in accents:
  var path=NodePath("Armature/Skeleton3D:"+accent[0])
  var track=source.find_track(path,Animation.TYPE_ROTATION_3D)
  var bone=rig.find_bone(accent[0])
  if track<0 or bone<0:return "Dax’s axe preparation needs "+accent[0]+"."
  var rest=rig.get_bone_global_rest(bone).basis.inverse()
  var turn=(rest*accent[1]).normalized()
  var tilt=(rest*accent[3]).normalized()
  var times=[]
  for index in source.track_get_key_count(track):times.append(source.track_get_key_time(track,index))
  for frame in range(41):times.append(lerpf(windup.from,windup.to,frame/40.0))
  times.sort()
  var previous=-1.0
  for time in times:
   if is_equal_approx(time,previous):continue
   previous=time
   var phase=clampf(inverse_lerp(windup.from,windup.to,time),0.0,1.0)
   var draw=smoothstep(.04,.38,phase)*(1.0-smoothstep(.54,1.0,phase))
   var rotation=source.rotation_track_interpolate(track,time)
   rotation*=Quaternion(turn,accent[2]*draw)*Quaternion(tilt,accent[4]*draw)
   animation.rotation_track_insert_key(track,time,rotation.normalized())
 if player.get_animation_library("").add_animation(DAX_WINDUP,animation)!=OK:
  return "Could not add Dax’s axe preparation."
 windup.clip=DAX_WINDUP
 windup.duration=.43
 return ""

func additional_poses() -> Dictionary:
 var poses={"victory_flourish":{"clip":"AxeFinishFlourish","from":0.0,"to":.2},"critical_windup":{"clip":"AxeCriticalAttack","from":0.0,"to":.36},"critical_strike":{"clip":"AxeCriticalAttack","from":.36,"to":.433}}
 if equipped=="casting_axe":
  poses.merge({
   "throw_windup":{"clip":"AxeThrowAttack","from":.09,"to":.36},
   "critical_throw_windup":{"clip":"AxeThrowAttack","from":0.0,"to":.36},
   "throw":{"clip":"AxeThrowAttack","from":.36,"to":.433},
   "critical_throw":{"clip":"AxeThrowAttack","from":.36,"to":.433},
   "throw_recover":{"clip":"Sword_Attack","from":.433,"to":.50},
  })
 return poses

func animation_pose(key: String) -> String:
 return "critical_strike" if key=="strike" and critical_prepared else key

func combat_pose(key: String):
 super(key)
 if equipped=="casting_axe" and key not in ["throw","critical_throw","recover","throw_recover"]:get_node("Weapon").show()

func pose_finished(key: String):
 if key in ["throw","critical_throw"]:release_projectile()

func release_projectile():
 if equipped=="casting_axe":get_node("Weapon").hide()

func projectile_source() -> Node3D:
 return get_node("Weapon") if equipped=="casting_axe" else null
