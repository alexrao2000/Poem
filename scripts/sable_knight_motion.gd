extends RefCounted
## Sable lowers her weight between both feet and leads with the shield. The
## existing right-arm solver still sets the spear tip at the chosen contact.

const Pose=preload("res://scripts/skeletal_pose.gd")
const Rotation=preload("res://scripts/skeletal_contact.gd")
const ROT=Animation.TYPE_ROTATION_3D
const POS=Animation.TYPE_POSITION_3D
const SCL=Animation.TYPE_SCALE_3D
const THRUST="SableShieldThrust"
const GUARD="SableShieldBrace"
const SET=.30
const CONTACT=.46
const RESET=.78
const BRACE=.23
const READY_CENTER=Vector3(.06,-.32,.10)

# Time, pelvis drop and forward shift, chest rotation, shield center relative
# to the shoulder, shield tilt and turn, and how far to bring the shield up.
const STRIKE_KEYS=[
 [0.0,Vector2.ZERO,Vector3.ZERO,READY_CENTER,Vector3.ZERO,0.0],
 [.13,Vector2(-.052,-.038),Vector3(.07,-.09,.035),Vector3(.00,-.19,.32),Vector3(.05,.14,.08),.63],
 [SET,Vector2(-.093,-.074),Vector3(.13,-.15,.045),Vector3(-.052,-.153,.37),Vector3(.06,.10,.07),1.0],
 [CONTACT,Vector2(-.101,.073),Vector3(.162,.105,-.046),Vector3(-.026,-.208,.365),Vector3(.05,.21,.08),.85],
 [.60,Vector2(-.060,.023),Vector3(.09,.068,-.023),Vector3(-.012,-.23,.29),Vector3(.07,.22,.098),.64],
 [RESET,Vector2.ZERO,Vector3.ZERO,READY_CENTER,Vector3.ZERO,0.0]
]
const GUARD_KEYS=[
 [0.0,Vector2.ZERO,Vector3.ZERO,READY_CENTER,Vector3.ZERO,0.0],
 [.13,Vector2(-.055,.009),Vector3(.09,-.096,.025),Vector3(-.038,-.20,.30),Vector3(.04,.08,.05),.64],
 [BRACE,Vector2(-.094,.014),Vector3(.17,-.15,.06),Vector3(-.078,-.12,.407),Vector3(.065,.025,.045),1.0]
]

static func poses() -> Dictionary:
 var windup={"clip":THRUST,"from":0.0,"to":SET}
 var strike={"clip":THRUST,"from":SET,"to":CONTACT}
 return {"windup":windup,"strike":strike,"critical_windup":windup.duplicate(),"critical_strike":strike.duplicate(),
  "recover":{"clip":THRUST,"from":CONTACT,"to":RESET},"guard":{"clip":GUARD,"from":0.0,"to":BRACE}}

static func configure(player: AnimationPlayer,rig: Skeleton3D) -> String:
 var ready=player.get_animation("LanceIdle")
 var shield=rig.get_node_or_null("KnightShield/Plate") as Node3D
 if ready==null or shield==null:return "Sable’s brace needs a shield and the fitted lancer stance."
 var body=["pelvis","spine_02","neck_01","upperarm_l","lowerarm_l"].map(func(joint):return rig.find_bone(joint))
 var legs=[]
 for side in ["l","r"]:
  legs.append(["thigh","calf","foot","ball"].map(func(joint):return rig.find_bone(joint+"_"+side)))
 if body.has(-1) or legs.any(func(leg):return leg.has(-1)):return "Sable’s brace needs the shared Knight armature."
 var before=[]
 for bone in rig.get_bone_count():before.append(rig.get_bone_pose(bone))
 var library=player.get_animation_library("")
 var brace=bake(ready,rig,shield.transform,body,legs,GUARD_KEYS)
 var thrust=bake(ready,rig,shield.transform,body,legs,STRIKE_KEYS)
 for sequence in [brace,thrust]:
  for channel in ["lift","thrust"]:
   var track=sequence.add_track(Animation.TYPE_VALUE)
   sequence.track_set_path(track,NodePath("Armature/Skeleton3D/WeaponHand/Grip:"+channel))
   sequence.track_insert_key(track,0.0,0.0)
   if sequence==thrust:
    sequence.track_insert_key(track,SET,1.0 if channel=="lift" else 0.0)
    sequence.track_insert_key(track,CONTACT,1.0)
   sequence.track_insert_key(track,sequence.length,0.0)
 for bone in rig.get_bone_count():rig.set_bone_pose(bone,before[bone])
 rig.force_update_all_bone_transforms()
 if library.add_animation(GUARD,brace)!=OK or library.add_animation(THRUST,thrust)!=OK:return "Could not install Sable’s brace and thrust."
 return ""

static func bake(source: Animation,rig: Skeleton3D,mount: Transform3D,body: Array,legs: Array,keys: Array) -> Animation:
 var authored=Animation.new();authored.length=keys.back()[0]
 var tracks=[]
 for index in source.get_track_count():
  var type=source.track_get_type(index)
  if type not in [POS,ROT,SCL]:continue
  var path=source.track_get_path(index)
  var bone=rig.find_bone(path.get_concatenated_subnames())
  if bone<0:continue
  var track=authored.add_track(type);authored.track_set_path(track,path)
  tracks.append([index,track,bone,type])
 Pose.sample(source,tracks,rig,0)
 var planted=[]
 for leg in legs:
  var hip=Pose.global_pose(rig,leg[0]).origin
  var knee=Pose.global_pose(rig,leg[1]).origin
  var foot=Pose.global_pose(rig,leg[2])
  var direction=hip.direction_to(foot.origin)
  planted.append([foot,rig.get_bone_pose_rotation(leg[3]),(knee-hip).slide(direction).normalized()])
 var times=keys.map(func(key):return key[0])
 for frame in range(1,ceili(authored.length*60.0)):times.append(frame/60.0)
 times.sort()
 var last=-1.0
 for time in times:
  if is_equal_approx(last,time):continue
  last=time
  Pose.sample(source,tracks,rig,0)
  var weight=sample(keys,time)
  if weight[4]>0.0:
   var shift=Vector3(0,weight[0].x,weight[0].y)
   var parent=Pose.global_pose(rig,rig.get_bone_parent(body[0])).basis
   rig.set_bone_pose_position(body[0],rig.get_bone_pose_position(body[0])+parent.inverse()*shift)
   for index in legs.size():
    var foot=planted[index]
    Pose.place_foot(rig,legs[index],foot[0],foot[1],foot[2])
   Pose.turn(rig,body[1],Basis.from_euler(weight[1]))
   Pose.turn(rig,body[2],Basis.from_euler(weight[1]*-.42))
   aim_shield(rig,body[3],body[4],mount,weight)
  for entry in tracks:
   var track=entry[1];var bone=entry[2]
   match entry[3]:
    POS:authored.position_track_insert_key(track,time,rig.get_bone_pose_position(bone))
    ROT:authored.rotation_track_insert_key(track,time,rig.get_bone_pose_rotation(bone))
    SCL:authored.scale_track_insert_key(track,time,rig.get_bone_pose_scale(bone))
 return authored

static func sample(keys: Array,time: float) -> Array:
 for index in range(1,keys.size()):
  var a=keys[index-1];var b=keys[index]
  if time>b[0]:continue
  var blend=smoothstep(a[0],b[0],time)
  return [a[1].lerp(b[1],blend),a[2].lerp(b[2],blend),a[3].lerp(b[3],blend),a[4].lerp(b[4],blend),lerpf(a[5],b[5],blend)]
 return keys.back().slice(1)

static func aim_shield(rig: Skeleton3D,upper: int,forearm: int,mount: Transform3D,key: Array):
 var shoulder=Pose.global_pose(rig,upper).origin
 var elbow=Pose.global_pose(rig,forearm).origin
 var current=Pose.global_pose(rig,forearm)*mount
 var facing=Basis.from_euler(Vector3(0,PI,0)+key[3])
 var shield_basis=current.basis.orthonormalized().slerp(facing,key[4])
 var center=current.origin.lerp(shoulder+key[2],key[4])
 var desired=Transform3D(shield_basis,center)*mount.affine_inverse()
 Pose.turn(rig,upper,Basis(Rotation.rotation_between(elbow-shoulder,desired.origin-shoulder)))
 Pose.align(rig,forearm,desired.basis)
