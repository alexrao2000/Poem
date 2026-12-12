extends RefCounted
# Lift the free casting arm during gathering, then settle to the exact source
# release. The book-support arm and the rest of each private clip stay intact.
const Pose=preload("res://scripts/skeletal_pose.gd")
const PREPARATIONS={
 "vela":{"clip":"VelaTendsTheLight","duration":.45,
  "positions":[Vector3(-.104,-.094,.020),Vector3(.073,.133,-.012)],
  "rotations":[Vector3(.17,-.27,-.12),Vector3(-.11,.16,.13)]},
 "tarin":{"clip":"TarinReadsTheWind","duration":.49,
  "positions":[Vector3(-.160,.016,.036),Vector3(.138,-.064,.041)],
  "rotations":[Vector3(.08,.18,-.42),Vector3(-.07,-.08,.29)]},
 "imperial_arcanist":{"clip":"ReaderUnsealsTheFolio","duration":.41,"camera":"ranged_preparation",
  "positions":[Vector3(-.139,-.163,.022),Vector3(-.118,.148,-.061)],
  "rotations":[Vector3(.18,.13,-.28),Vector3(-.24,-.13,.23)]},
 "compositor":{"clip":"CompositorLiftsTheMoths","duration":.44,"camera":"ranged_preparation","camera_on_counter":true,
  "positions":[Vector3(-.132,-.094,.025),Vector3(-.061,.111,.042)],
  "rotations":[Vector3(.10,.24,-.22),Vector3(-.17,-.12,.34)]},
}

static func configure(player: AnimationPlayer,rig: Skeleton3D) -> String:
 var path=NodePath("Armature/Skeleton3D:upperarm_l");var bone=rig.find_bone("upperarm_l")
 if bone<0:return "Critical casting needs its free upper arm"
 for source_name in ["Spell_Simple_Enter","Spell_Simple_Shoot"]:
  if not player.has_animation(source_name):return "Critical casting needs its source clip: "+source_name
  if player.get_animation(source_name).find_track(path,Animation.TYPE_ROTATION_3D)<0:return "Critical casting needs its free-arm rotation track"
 var originals=[]
 for index in range(rig.get_bone_count()):originals.append([rig.get_bone_pose_position(index),rig.get_bone_pose_rotation(index),rig.get_bone_pose_scale(index)])
 var parent=rig.get_bone_parent(bone)
 var library=player.get_animation_library("")
 for pair in [["Spell_Simple_Enter","CriticalSpellEnter"],["Spell_Simple_Shoot","CriticalSpellRelease"]]:
  var source=player.get_animation(pair[0]);var gathering=pair[0]=="Spell_Simple_Enter"
  var track=source.find_track(path,Animation.TYPE_ROTATION_3D);var animation=source.duplicate(true);animation.remove_track(track)
  var fresh=animation.add_track(Animation.TYPE_ROTATION_3D);animation.track_set_path(fresh,path)
  var end=source.length if gathering else .2;var times=[]
  for index in range(source.track_get_key_count(track)):times.append(source.track_get_key_time(track,index))
  for index in range(17):times.append(end*index/16)
  times.sort();var previous=-1.0
  for time in times:
   if is_equal_approx(time,previous):continue
   previous=time
   var amount=smoothstep(0,end,time) if gathering else 1-smoothstep(0,end,time)
   player.play(pair[0],0);player.seek(time,true,true);player.pause();rig.force_update_all_bone_transforms()
   var parent_basis=rig.get_bone_global_pose(parent).basis
   var axis=(parent_basis.inverse()*Vector3.RIGHT).normalized()
   var rotation=Quaternion(axis,-.36*amount)*source.rotation_track_interpolate(track,time)
   animation.rotation_track_insert_key(fresh,time,rotation.normalized())
  player.stop() # Stop sampled playback before changing library entries.
  if library.has_animation(pair[1]):library.remove_animation(pair[1])
  library.add_animation(pair[1],animation)
 player.stop()
 for index in range(rig.get_bone_count()):
  rig.set_bone_pose_position(index,originals[index][0]);rig.set_bone_pose_rotation(index,originals[index][1]);rig.set_bone_pose_scale(index,originals[index][2])
 rig.force_update_all_bone_transforms()
 return ""

static func install_preparation(player: AnimationPlayer,rig: Skeleton3D,mapping: Dictionary,id: String) -> String:
 var style=PREPARATIONS[id]
 var source=player.get_animation(mapping.clip)
 var clip=source.duplicate(true)
 var arm=[]
 var tracks=[]
 for label in ["upperarm_l","lowerarm_l","hand_l"]:
  var bone=rig.find_bone(label)
  var track=clip.find_track(NodePath("Armature/Skeleton3D:"+label),Animation.TYPE_ROTATION_3D)
  if bone<0 or track<0:return style.clip+" needs its free-arm rotation tracks."
  arm.append(bone);tracks.append(track)
  for index in range(clip.track_get_key_count(track)-1,-1,-1):clip.track_remove_key(track,index)
 var before=[]
 for bone in rig.get_bone_count():before.append(rig.get_bone_pose(bone))
 var gathered=casting_arm_offset(player,rig,mapping,arm,.30,style.positions[0],style.rotations[0])
 var opened=casting_arm_offset(player,rig,mapping,arm,.65,style.positions[1],style.rotations[1])
 for frame in range(61):
  var phase=frame/60.0
  var time=lerpf(mapping.from,mapping.to,phase)
  for index in arm.size():
   var delta: Quaternion
   if phase<.30:delta=Quaternion.IDENTITY.slerp(gathered[index],smoothstep(0.0,.30,phase))
   elif phase<.65:delta=gathered[index].slerp(opened[index],smoothstep(.30,.65,phase))
   else:delta=opened[index].slerp(Quaternion.IDENTITY,smoothstep(.65,1.0,phase))
   var original=source.rotation_track_interpolate(tracks[index],time)
   clip.rotation_track_insert_key(tracks[index],time,(original*delta).normalized())
 player.stop()
 for bone in rig.get_bone_count():rig.set_bone_pose(bone,before[bone])
 rig.force_update_all_bone_transforms()
 if player.get_animation_library("").add_animation(style.clip,clip)!=OK:return "Could not install "+style.clip+"."
 mapping.clip=style.clip
 mapping.duration=style.duration
 if style.has("camera"):mapping.camera=style.camera
 if style.has("camera_on_counter"):mapping.camera_on_counter=style.camera_on_counter
 return ""

static func casting_arm_offset(player: AnimationPlayer,rig: Skeleton3D,mapping: Dictionary,arm: Array,phase: float,offset: Vector3,palm_roll: Vector3) -> Array[Quaternion]:
 player.play(mapping.clip,0);player.seek(lerpf(mapping.from,mapping.to,phase),true,true);player.pause()
 var source: Array[Quaternion]=[]
 for bone in arm:source.append(rig.get_bone_pose_rotation(bone))
 var hand=Pose.global_pose(rig,arm[2])
 var shoulder=Pose.global_pose(rig,arm[0]).origin
 var elbow=Pose.global_pose(rig,arm[1]).origin
 Pose.place_chain(rig,arm,hand.origin+offset,shoulder.direction_to(elbow))
 Pose.align(rig,arm[2],Basis.from_euler(palm_roll)*hand.basis)
 var deltas: Array[Quaternion]=[]
 for index in arm.size():deltas.append((source[index].inverse()*rig.get_bone_pose_rotation(arm[index])).normalized())
 return deltas
