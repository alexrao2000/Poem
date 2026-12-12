extends RefCounted
## Sable keeps both feet planted as she shifts behind her shield. The fitted
## right-arm solver aims the thrust or guides the javelin at launch. Her
## critical loads behind a higher shield, opens at contact, then covers again.
## A surviving hit begins from the raised guard. Critical hits turn the
## shield outward as she drops onto her rear leg, then she resets the guard.
## On a miss she slips out of the strike line and angles the shield away.
## After a decisive strike she lowers the shield enough to look ahead, then
## squares it again. A thrown javelin stays out of the follow-through.

const Pose=preload("res://scripts/skeletal_pose.gd")
const Rotation=preload("res://scripts/skeletal_contact.gd")
const Hand=preload("res://scripts/authored_hand_pose.gd")
const ROT=Animation.TYPE_ROTATION_3D
const POS=Animation.TYPE_POSITION_3D
const SCL=Animation.TYPE_SCALE_3D
const THRUST="SableShieldThrust"
const CRITICAL="SableShieldDrive"
const GUARD="SableShieldBrace"
const RECOIL="SableShieldRecoil"
const CRITICAL_RECOIL="SableShieldCatch"
const EVADE="SableShieldSlip"
const THROW="SableShieldThrow"
const CRITICAL_THROW="SableOverhandDrive"
const FINISH="SableKeepsWatch"
const SET=.30
const CONTACT=.46
const RESET=.78
const CRITICAL_SET=.42
const CRITICAL_CONTACT=.60
const CRITICAL_COVER=.97
const CRITICAL_RESET=1.20
const BRACE=.23
const RECOIL_PEAK=.14
const RECOIL_RESET=.55
const CATCH_PEAK=.22
const CATCH_RESET=.71
const EVADE_LOW=.21
const EVADE_RESET=.54
const THROW_SET=.36
const THROW_RELEASE=.51
const THROW_RESET=.88
const CRITICAL_THROW_SET=.47
const CRITICAL_THROW_RELEASE=.65
const CRITICAL_THROW_FOLLOW=.80
const CRITICAL_THROW_RESET=1.16
const FINISH_DURATION=.64
const READY_CENTER=Vector3(.06,-.32,.10)

# Time, pelvis offset, chest rotation, shield center relative
# to the shoulder, shield tilt and turn, and how far to bring the shield up.
const STRIKE_KEYS=[
 [0.0,Vector3.ZERO,Vector3.ZERO,READY_CENTER,Vector3.ZERO,0.0],
 [.13,Vector3(0,-.052,-.038),Vector3(.07,-.09,.035),Vector3(.00,-.19,.32),Vector3(.05,.14,.08),.63],
 [SET,Vector3(0,-.093,-.074),Vector3(.13,-.15,.045),Vector3(-.052,-.153,.37),Vector3(.06,.10,.07),1.0],
 [CONTACT,Vector3(0,-.101,.073),Vector3(.162,.105,-.046),Vector3(-.026,-.208,.365),Vector3(.05,.21,.08),.85],
 [.60,Vector3(0,-.060,.023),Vector3(.09,.068,-.023),Vector3(-.012,-.23,.29),Vector3(.07,.22,.098),.64],
 [RESET,Vector3.ZERO,Vector3.ZERO,READY_CENTER,Vector3.ZERO,0.0]
]
const CRITICAL_KEYS=[
 [0.0,Vector3.ZERO,Vector3.ZERO,READY_CENTER,Vector3.ZERO,0.0],
 [.15,Vector3(0,-.071,-.063),Vector3(.03,-.19,.063),Vector3(-.042,-.182,.30),Vector3(.11,.20,.11),.59],
 [.30,Vector3(0,-.151,-.126),Vector3(.107,-.28,.10),Vector3(-.102,-.095,.405),Vector3(.06,.04,.105),1.0],
 [CRITICAL_SET,Vector3(0,-.154,-.137),Vector3(.123,-.31,.105),Vector3(-.115,-.088,.42),Vector3(.06,.03,.09),1.0],
 [.51,Vector3(0,-.139,-.037),Vector3(.202,-.03,.01),Vector3(-.082,-.19,.38),Vector3(.06,.22,.11),.93],
 [CRITICAL_CONTACT,Vector3(0,-.103,.137),Vector3(.258,.22,-.084),Vector3(.004,-.26,.304),Vector3(.09,.37,.14),.78],
 [.71,Vector3(0,-.112,.126),Vector3(.241,.24,-.071),Vector3(.015,-.247,.286),Vector3(.095,.34,.13),.74],
 [.84,Vector3(0,-.116,.036),Vector3(.15,.017,-.026),Vector3(-.023,-.23,.345),Vector3(.08,.23,.07),.88],
 [CRITICAL_COVER,Vector3(0,-.102,-.018),Vector3(.13,-.09,.049),Vector3(-.062,-.139,.390),Vector3(.06,.10,.055),1.0],
 [CRITICAL_RESET,Vector3.ZERO,Vector3.ZERO,READY_CENTER,Vector3.ZERO,0.0]
]
const GUARD_KEYS=[
 [0.0,Vector3.ZERO,Vector3.ZERO,READY_CENTER,Vector3.ZERO,0.0],
 [.13,Vector3(0,-.055,.009),Vector3(.09,-.096,.025),Vector3(-.038,-.20,.30),Vector3(.04,.08,.05),.64],
 [BRACE,Vector3(0,-.094,.014),Vector3(.17,-.15,.06),Vector3(-.078,-.12,.407),Vector3(.065,.025,.045),1.0]
]
const RECOIL_KEYS=[
 [.05,Vector3(0,-.112,-.041),Vector3(.106,-.087,.05),Vector3(-.071,-.154,.344),Vector3(.10,.069,.077),1.0],
 [RECOIL_PEAK,Vector3(0,-.166,-.137),Vector3(-.102,.016,-.090),Vector3(-.022,-.218,.266),Vector3(.19,.18,-.06),1.0],
 [.25,Vector3(0,-.141,-.107),Vector3(-.025,-.075,-.029),Vector3(-.048,-.174,.330),Vector3(.13,.13,.015),1.0],
 [.36,Vector3(0,-.090,-.038),Vector3(.107,-.118,.042),Vector3(-.060,-.145,.385),Vector3(.075,.052,.05),.88],
 [RECOIL_RESET,Vector3.ZERO,Vector3.ZERO,READY_CENTER,Vector3.ZERO,0.0],
]
const CATCH_KEYS=[
 [.055,Vector3(.026,-.135,-.054),Vector3(.068,-.079,-.016),Vector3(-.012,-.160,.34),Vector3(.15,.20,-.10),1.0],
 [.13,Vector3(.075,-.228,-.169),Vector3(-.097,.114,-.159),Vector3(.065,-.246,.25),Vector3(.26,.46,-.22),1.0],
 [CATCH_PEAK,Vector3(.091,-.254,-.219),Vector3(-.154,.17,-.196),Vector3(.109,-.269,.228),Vector3(.32,.52,-.23),1.0],
 [.32,Vector3(.071,-.215,-.174),Vector3(-.044,.075,-.134),Vector3(.056,-.240,.288),Vector3(.21,.39,-.16),1.0],
 [.46,Vector3(.033,-.142,-.084),Vector3(.077,-.080,-.030),Vector3(-.036,-.166,.362),Vector3(.096,.16,-.026),1.0],
 [.56,Vector3(.013,-.076,-.038),Vector3(.09,-.081,.022),Vector3(-.048,-.16,.351),Vector3(.065,.071,.037),.77],
 [CATCH_RESET,Vector3.ZERO,Vector3.ZERO,READY_CENTER,Vector3.ZERO,0.0],
]
const EVADE_KEYS=[
 [0.0,Vector3.ZERO,Vector3.ZERO,READY_CENTER,Vector3.ZERO,0.0],
 [.06,Vector3(.034,-.048,-.022),Vector3(.06,.08,-.071),Vector3(.093,-.28,.19),Vector3(.04,.19,-.10),.48],
 [.145,Vector3(.127,-.186,-.091),Vector3(.084,.25,-.255),Vector3(.133,-.28,.205),Vector3(.12,.57,-.29),.91],
 [EVADE_LOW,Vector3(.146,-.224,-.112),Vector3(.11,.33,-.314),Vector3(.166,-.279,.242),Vector3(.17,.66,-.37),1.0],
 [.29,Vector3(.136,-.207,-.099),Vector3(.104,.30,-.285),Vector3(.138,-.264,.246),Vector3(.13,.59,-.31),.92],
 [.43,Vector3(.043,-.081,-.030),Vector3(.055,.10,-.104),Vector3(.095,-.254,.220),Vector3(.085,.23,-.15),.55],
 [EVADE_RESET,Vector3.ZERO,Vector3.ZERO,READY_CENTER,Vector3.ZERO,0.0],
]
const THROW_KEYS=[
 [0.0,Vector3.ZERO,Vector3.ZERO,READY_CENTER,Vector3.ZERO,0.0],
 [.14,Vector3(0,-.053,-.039),Vector3(.029,-.107,.048),Vector3(.005,-.23,.24),Vector3(.045,.15,.06),.60],
 [THROW_SET,Vector3(0,-.096,-.097),Vector3(-.030,-.25,.095),Vector3(-.060,-.183,.35),Vector3(.07,.11,.04),1.0],
 [THROW_RELEASE,Vector3(0,-.069,.13),Vector3(.255,.22,-.102),Vector3(-.02,-.23,.28),Vector3(.04,.34,.11),.82],
 [.66,Vector3(0,-.048,.074),Vector3(.195,.13,-.050),Vector3(.003,-.235,.27),Vector3(.06,.20,.095),.67],
 [THROW_RESET,Vector3.ZERO,Vector3.ZERO,READY_CENTER,Vector3.ZERO,0.0]
]
const CRITICAL_THROW_KEYS=[
 [0.0,Vector3.ZERO,Vector3.ZERO,READY_CENTER,Vector3.ZERO,0.0],
 [.14,Vector3(.018,-.063,-.037),Vector3(.04,-.111,.056),Vector3(-.021,-.195,.29),Vector3(.05,.16,.05),.60],
 [.30,Vector3(.042,-.135,-.113),Vector3(-.042,-.241,.107),Vector3(-.072,-.122,.386),Vector3(.065,.085,.071),.94],
 [CRITICAL_THROW_SET,Vector3(.044,-.158,-.144),Vector3(-.068,-.294,.125),Vector3(-.088,-.10,.404),Vector3(.058,.043,.067),1.0],
 [.565,Vector3(.015,-.144,-.046),Vector3(.074,-.087,.042),Vector3(-.038,-.135,.399),Vector3(.07,.144,.09),.99],
 [CRITICAL_THROW_RELEASE,Vector3(-.024,-.095,.164),Vector3(.310,.242,-.128),Vector3(.034,-.247,.269),Vector3(.09,.39,.135),.86],
 [CRITICAL_THROW_FOLLOW,Vector3(-.032,-.104,.152),Vector3(.286,.194,-.113),Vector3(.021,-.251,.282),Vector3(.078,.33,.110),.80],
 [.97,Vector3(-.011,-.076,.034),Vector3(.134,-.013,-.038),Vector3(-.033,-.185,.348),Vector3(.055,.12,.068),.86],
 [CRITICAL_THROW_RESET,Vector3.ZERO,Vector3.ZERO,READY_CENTER,Vector3.ZERO,0.0]
]
const FINISH_KEYS=[
 [0.0,Vector3.ZERO,Vector3.ZERO,READY_CENTER,Vector3.ZERO,0.0],
 [.12,Vector3(.015,-.034,-.038),Vector3(.019,-.09,-.035),Vector3(.125,-.27,.23),Vector3(.04,.49,-.08),.68],
 [.30,Vector3(.016,-.064,-.086),Vector3(-.058,-.245,-.066),Vector3(.184,-.313,.222),Vector3(.08,.67,-.17),1.0],
 [.42,Vector3(-.004,-.046,-.054),Vector3(-.048,-.13,-.027),Vector3(.09,-.247,.258),Vector3(.045,.30,-.06),.84],
 [.53,Vector3(-.012,-.024,-.018),Vector3(-.021,-.04,.016),Vector3(.041,-.22,.259),Vector3(.03,.16,.014),.52],
 [FINISH_DURATION,Vector3.ZERO,Vector3.ZERO,READY_CENTER,Vector3.ZERO,0.0]
]

static func poses(javelin: bool) -> Dictionary:
 var windup={"clip":THRUST,"from":0.0,"to":SET}
 var strike={"clip":THRUST,"from":SET,"to":CONTACT}
 var result={"windup":windup,"strike":strike,
  "critical_windup":{"clip":CRITICAL,"from":0.0,"to":CRITICAL_SET,"duration":.58},
  "critical_strike":{"clip":CRITICAL,"from":CRITICAL_SET,"to":CRITICAL_CONTACT},
  "critical_recover":{"clip":CRITICAL,"from":CRITICAL_CONTACT,"to":CRITICAL_RESET,"duration":.47},
  "recover":{"clip":THRUST,"from":CONTACT,"to":RESET},"guard":{"clip":GUARD,"from":0.0,"to":BRACE},
  "evade":{"clip":EVADE,"from":0.0,"to":EVADE_LOW,"grip_pose":"guard"},
  "evade_recover":{"clip":EVADE,"from":EVADE_LOW,"to":EVADE_RESET,"duration":.26,"grip_pose":"guard"},
  "shield_hit":{"clip":RECOIL,"from":0.0,"to":RECOIL_PEAK,"duration":.16},
  "shield_recover":{"clip":RECOIL,"from":RECOIL_PEAK,"to":RECOIL_RESET,"duration":.31},
  "critical_stagger":{"clip":CRITICAL_RECOIL,"from":0.0,"to":CATCH_PEAK,"duration":CATCH_PEAK,"camera":"shield_recoil","contact":"guard"},
  "critical_hit_recover":{"clip":CRITICAL_RECOIL,"from":CATCH_PEAK,"to":CATCH_RESET,"duration":CATCH_RESET-CATCH_PEAK},
  "victory_flourish":{"clip":FINISH,"from":0.0,"to":FINISH_DURATION,"duration":FINISH_DURATION,"camera":"shield_finish"}}
 if javelin:
  result.throw_windup={"clip":THROW,"from":0.0,"to":THROW_SET,"duration":.35}
  result.critical_throw_windup={"clip":CRITICAL_THROW,"from":0.0,"to":CRITICAL_THROW_SET,"duration":.56}
  result.throw={"clip":THROW,"from":THROW_SET,"to":THROW_RELEASE}
  result.critical_throw={"clip":CRITICAL_THROW,"from":CRITICAL_THROW_SET,"to":CRITICAL_THROW_RELEASE,"duration":.15}
  result.throw_recover={"clip":THROW,"from":THROW_RELEASE,"to":THROW_RESET,"duration":.30}
  result.critical_throw_recover={"clip":CRITICAL_THROW,"from":CRITICAL_THROW_RELEASE,"to":CRITICAL_THROW_RESET,"duration":.43}
 return result

static func configure(player: AnimationPlayer,rig: Skeleton3D,javelin: bool) -> String:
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
 var raised_guard=[[0.0]+GUARD_KEYS.back().slice(1)]
 var recoil=bake(ready,rig,shield.transform,body,legs,raised_guard+RECOIL_KEYS)
 var catch_blow=bake(ready,rig,shield.transform,body,legs,raised_guard+CATCH_KEYS)
 var evade=bake(ready,rig,shield.transform,body,legs,EVADE_KEYS)
 var thrust=bake(ready,rig,shield.transform,body,legs,STRIKE_KEYS)
 var drive=bake(ready,rig,shield.transform,body,legs,CRITICAL_KEYS)
 var finish=bake(ready,rig,shield.transform,body,legs,FINISH_KEYS)
 key_grip(finish,"finish",[[0.0,0.0],[.12,.36],[.30,1.0],[.42,.92],[.53,.50],[FINISH_DURATION,0.0]])
 var thrown: Animation
 var overhand: Animation
 if javelin:
  rig.get_node("WeaponHand/Grip").hold_spent_javelin=true
  thrown=bake(ready,rig,shield.transform,body,legs,THROW_KEYS,Vector2(THROW_RELEASE,.66))
  key_grip(thrown,"throw_raise",[[0.0,0.0],[.14,.36],[THROW_SET,1.0],[THROW_RELEASE,1.0],[.66,.73],[THROW_RESET,0.0]])
  key_grip(thrown,"throw_push",[[0.0,0.0],[THROW_SET,0.0],[THROW_RELEASE,1.0],[.66,.82],[THROW_RESET,0.0]])
  overhand=bake(ready,rig,shield.transform,body,legs,CRITICAL_THROW_KEYS,Vector2(CRITICAL_THROW_RELEASE,CRITICAL_THROW_FOLLOW))
  key_grip(overhand,"throw_raise",[[0.0,0.0],[.14,.32],[.30,.76],[CRITICAL_THROW_SET,1.0],[CRITICAL_THROW_RELEASE,1.0],[CRITICAL_THROW_FOLLOW,.84],[CRITICAL_THROW_RESET,0.0]])
  key_grip(overhand,"throw_push",[[0.0,0.0],[CRITICAL_THROW_SET,0.0],[.565,.45],[CRITICAL_THROW_RELEASE,1.0],[CRITICAL_THROW_FOLLOW,.93],[CRITICAL_THROW_RESET,0.0]])
 for sequence in [brace,recoil,catch_blow,evade]:
  key_grip(sequence,"lift",[[0.0,0.0],[sequence.length,0.0]])
  key_grip(sequence,"thrust",[[0.0,0.0],[sequence.length,0.0]])
 key_grip(thrust,"lift",[[0.0,0.0],[SET,1.0],[CONTACT,1.0],[RESET,0.0]])
 key_grip(thrust,"thrust",[[0.0,0.0],[SET,0.0],[CONTACT,1.0],[RESET,0.0]])
 key_grip(drive,"lift",[[0.0,0.0],[.15,.28],[CRITICAL_SET,1.0],[CRITICAL_CONTACT,1.0],[.71,.94],[CRITICAL_COVER,.14],[CRITICAL_RESET,0.0]])
 key_grip(drive,"thrust",[[0.0,0.0],[CRITICAL_SET,0.0],[CRITICAL_CONTACT,1.0],[.71,.89],[CRITICAL_COVER,0.0],[CRITICAL_RESET,0.0]])
 for bone in rig.get_bone_count():rig.set_bone_pose(bone,before[bone])
 rig.force_update_all_bone_transforms()
 if library.add_animation(GUARD,brace)!=OK or library.add_animation(THRUST,thrust)!=OK:return "Could not install Sable’s brace and thrust."
 if library.add_animation(RECOIL,recoil)!=OK:return "Could not install Sable’s shield recoil."
 if library.add_animation(CRITICAL_RECOIL,catch_blow)!=OK:return "Could not install Sable’s critical shield catch."
 if library.add_animation(EVADE,evade)!=OK:return "Could not install Sable’s shield slip."
 if library.add_animation(CRITICAL,drive)!=OK:return "Could not install Sable’s critical thrust."
 if library.add_animation(FINISH,finish)!=OK:return "Could not install Sable’s shield finish."
 if thrown!=null and library.add_animation(THROW,thrown)!=OK:return "Could not install Sable’s shielded throw."
 if overhand!=null and library.add_animation(CRITICAL_THROW,overhand)!=OK:return "Could not install Sable’s critical throw."
 return ""

static func key_grip(clip: Animation,channel: String,keys: Array):
 var track=clip.add_track(Animation.TYPE_VALUE)
 clip.track_set_path(track,NodePath("Armature/Skeleton3D/WeaponHand/Grip:"+channel))
 for key in keys:clip.track_insert_key(track,key[0],key[1])

static func bake(source: Animation,rig: Skeleton3D,mount: Transform3D,body: Array,legs: Array,keys: Array,release_timing=Vector2.ZERO) -> Animation:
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
 var fingers=Hand.names().map(func(joint):return rig.find_bone(joint)) if release_timing!=Vector2.ZERO else []
 for frame in range(1,ceili(authored.length*60.0)):times.append(frame/60.0)
 times.sort()
 var last=-1.0
 for time in times:
  if is_equal_approx(last,time):continue
  last=time
  Pose.sample(source,tracks,rig,0)
  var weight=sample(keys,time)
  if weight[4]>0.0:
   var shift: Vector3=weight[0]
   var parent=Pose.global_pose(rig,rig.get_bone_parent(body[0])).basis
   rig.set_bone_pose_position(body[0],rig.get_bone_pose_position(body[0])+parent.inverse()*shift)
   for index in legs.size():
    var foot=planted[index]
    Pose.place_foot(rig,legs[index],foot[0],foot[1],foot[2])
   Pose.turn(rig,body[1],Basis.from_euler(weight[1]))
   Pose.turn(rig,body[2],Basis.from_euler(weight[1]*-.42))
   aim_shield(rig,body[3],body[4],mount,weight[2],weight[3],weight[4])
  if not fingers.is_empty():
   var release=smoothstep(release_timing.x-.042,release_timing.x,time)*(1.0-smoothstep(release_timing.y,authored.length,time))
   for finger in fingers:
    var loose=rig.get_bone_rest(finger).basis.get_rotation_quaternion()
    rig.set_bone_pose_rotation(finger,rig.get_bone_pose_rotation(finger).slerp(loose,release))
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

static func aim_shield(rig: Skeleton3D,upper: int,forearm: int,mount: Transform3D,offset: Vector3,angles: Vector3,weight: float):
 var shoulder=Pose.global_pose(rig,upper).origin
 var elbow=Pose.global_pose(rig,forearm).origin
 var current=Pose.global_pose(rig,forearm)*mount
 var facing=Basis.from_euler(Vector3(0,PI,0)+angles)
 var shield_basis=current.basis.orthonormalized().slerp(facing,weight)
 var center=current.origin.lerp(shoulder+offset,weight)
 var desired=Transform3D(shield_basis,center)*mount.affine_inverse()
 Pose.turn(rig,upper,Basis(Rotation.rotation_between(elbow-shoulder,desired.origin-shoulder)))
 Pose.align(rig,forearm,desired.basis)
