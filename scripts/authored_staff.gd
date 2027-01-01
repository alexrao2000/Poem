extends Node3D
# Original staff, held in the right palm while the source's left hand gestures.
@export var handle_radius=.014
var equipped=""
var hold: SkeletonModifier3D
var grip_rotations={}

func _init():configure_equipment("staff","field_staff")

func configure_equipment(kind: String,item: String) -> String:
 if kind!="staff":return "The Warden study requires a staff"
 var painter=preload("res://scripts/fighters.gd").new();item=painter.EquipmentVisuals.resolve(kind,item)
 if equipped!=item:
  for child in get_children():remove_child(child);child.free()
  var weapon=painter.EquipmentVisuals.build(painter,self,kind,item)
  weapon.position=Vector3.ZERO;weapon.rotation.x=PI/2
  var crown=Marker3D.new();crown.name="Crown";weapon.add_child(crown);crown.position=painter.EquipmentVisuals.STAFF_CROWN_CENTER
  equipped=item
 get_node("Weapon/StaffShaft").scale=Vector3(handle_radius/.022,1,handle_radius/.022)
 var anchor=get_parent() as BoneAttachment3D
 if anchor!=null:
  var rig=anchor.get_parent() as Skeleton3D
  if rig==null:return "Staff needs its hand skeleton"
  if hold==null:
   var chest=rig.get_bone_global_rest(rig.find_bone("spine_03"));var shoulder=rig.get_bone_global_rest(rig.find_bone("upperarm_r")).origin;var pelvis=rig.get_bone_global_rest(rig.find_bone("pelvis")).origin
   var goal=Transform3D(Basis(Vector3.RIGHT,Vector3.FORWARD,Vector3.UP),Vector3(shoulder.x-.09,pelvis.y+.18,.15))
   hold=preload("res://scripts/staff_hold.gd").new();hold.name="StaffSupport";rig.add_child(hold);hold.configure(rig,chest.affine_inverse()*goal)
  hold.fit_prop(anchor,get_node("Weapon"))
 return ""

func combat_pose(key: String):
 if hold!=null and key not in ["cast_windup","cast","cast_recover"]:hold.revival_lift=0.0

func configure_animations(player: AnimationPlayer) -> String:
 var result=preload("res://scripts/authored_hand_pose.gd").configure(player,get_parent().get_parent(),.2,.1,grip_rotations)
 if result.error.is_empty():
  grip_rotations=result.rotations
  shape_invocation(player)
 return result.error

func shape_invocation(player: AnimationPlayer):
 if not player.has_animation("Spell_Simple_Enter") or not player.has_animation("Spell_Simple_Shoot"):return
 var ready=player.get_animation("Spell_Simple_Enter")
 var release=player.get_animation("Spell_Simple_Shoot")
 for track in range(release.get_track_count()):
  if release.track_get_type(track)!=Animation.TYPE_ROTATION_3D:continue
  var path=release.track_get_path(track)
  if path.get_concatenated_subnames() not in ["upperarm_l","lowerarm_l","hand_l"]:continue
  var hold_track=ready.find_track(path,Animation.TYPE_ROTATION_3D)
  if hold_track<0:continue
  var gathered=ready.rotation_track_interpolate(hold_track,ready.length*.48)
  for key in range(release.track_get_key_count(track)):
   var time=release.track_get_key_time(track,key)
   var weight=smoothstep(.012,.12,time)*.89
   var source: Quaternion=release.track_get_key_value(track,key)
   release.track_set_key_value(track,key,source.slerp(gathered,weight))
