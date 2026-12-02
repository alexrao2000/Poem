extends "res://scripts/authored_sword.gd"
# Original axes share the source palm fit and finger pose with the sword rig.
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
