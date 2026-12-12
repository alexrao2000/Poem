extends "res://scripts/authored_sword.gd"
const ShieldMotion=preload("res://scripts/sable_knight_motion.gd")
const OREN_GUARD="OrenLeadsWithTheShield"
const OREN_SET=.46
const OREN_CONTACT=.63
const OREN_RETURN=.98
const OREN_GUARD_KEYS=[
 [0.0,Vector3.ZERO,Vector3.ZERO,ShieldMotion.READY_CENTER,Vector3.ZERO,0.0],
 [.10,Vector3(.018,-.025,.020),Vector3(.05,-.08,.028),Vector3(.064,-.24,.239),Vector3(.09,.28,.12),.50],
 [.22,Vector3(.032,-.056,.041),Vector3(.11,-.16,.053),Vector3(.060,-.23,.374),Vector3(.12,.29,.12),.94],
 [.30,Vector3(.030,-.059,.032),Vector3(.11,-.15,.043),Vector3(.078,-.24,.338),Vector3(.13,.31,.12),.91],
 [OREN_SET,Vector3(.018,-.042,.025),Vector3(.085,-.11,.018),Vector3(.116,-.27,.246),Vector3(.09,.37,.09),.69],
 [.54,Vector3(.010,-.064,.073),Vector3(.15,.02,-.018),Vector3(.126,-.289,.231),Vector3(.10,.37,.09),.70],
 [OREN_CONTACT,Vector3(-.013,-.083,.111),Vector3(.22,.095,-.043),Vector3(.146,-.287,.249),Vector3(.11,.41,.07),.75],
 [.76,Vector3(-.010,-.064,.078),Vector3(.15,.065,-.014),Vector3(.112,-.29,.212),Vector3(.10,.36,.052),.62],
 [.86,Vector3(.002,-.032,.034),Vector3(.07,.02,0),Vector3(.090,-.30,.156),Vector3(.04,.19,.030),.39],
 [OREN_RETURN,Vector3.ZERO,Vector3.ZERO,ShieldMotion.READY_CENTER,Vector3.ZERO,0.0]
]
const PETRA_SET=.43
const PETRA_CONTACT=.60
const PETRA_RETURN=.93
const PETRA_GUARD_KEYS=[
 [0.0,Vector3.ZERO,Vector3.ZERO,ShieldMotion.READY_CENTER,Vector3.ZERO,0.0],
 [.13,Vector3(-.027,-.027,-.022),Vector3(.035,-.11,-.08),Vector3(.183,-.344,.133),Vector3(.044,.35,-.14),.52],
 [.26,Vector3(-.048,-.056,-.035),Vector3(.10,-.20,-.13),Vector3(.215,-.373,.099),Vector3(.07,.51,-.18),.92],
 [PETRA_SET,Vector3(-.044,-.061,-.017),Vector3(.12,-.16,-.11),Vector3(.201,-.368,.105),Vector3(.09,.45,-.17),.87],
 [.51,Vector3(-.031,-.070,.046),Vector3(.16,-.045,-.07),Vector3(.168,-.338,.153),Vector3(.085,.38,-.14),.76],
 [PETRA_CONTACT,Vector3(-.016,-.074,.093),Vector3(.20,.079,-.035),Vector3(.124,-.317,.185),Vector3(.077,.31,-.08),.68],
 [.73,Vector3(-.025,-.049,.051),Vector3(.095,.03,-.06),Vector3(.147,-.34,.141),Vector3(.041,.30,-.07),.53],
 [PETRA_RETURN,Vector3.ZERO,Vector3.ZERO,ShieldMotion.READY_CENTER,Vector3.ZERO,0.0]
]
const JORY_FOOT_SET=.45
const JORY_FOOT_CONTACT=.63
const JORY_FOOT_RETURN=.95
const JORY_FOOT_KEYS=[
 [0.0,Vector3.ZERO,Vector3.ZERO,ShieldMotion.READY_CENTER,Vector3.ZERO,0.0],
 [.11,Vector3(-.017,-.026,-.037),Vector3(.03,.15,-.06),Vector3(.09,-.33,.10),Vector3(.18,-.25,-.14),.22],
 [.24,Vector3(-.035,-.049,-.063),Vector3(.07,.23,-.095),Vector3(.13,-.30,.19),Vector3(.12,-.37,-.18),.44],
 [.35,Vector3(-.031,-.055,-.048),Vector3(.11,.18,-.074),Vector3(.145,-.29,.23),Vector3(.13,-.32,-.15),.51],
 [JORY_FOOT_SET,Vector3(-.019,-.063,-.021),Vector3(.14,.04,-.043),Vector3(.152,-.29,.24),Vector3(.16,-.25,-.11),.53],
 [.55,Vector3(.004,-.077,.044),Vector3(.22,-.04,-.016),Vector3(.162,-.31,.22),Vector3(.13,-.16,-.06),.61],
 [JORY_FOOT_CONTACT,Vector3(.024,-.093,.102),Vector3(.24,-.11,.04),Vector3(.183,-.34,.17),Vector3(.08,-.14,.03),.63],
 [.76,Vector3(.011,-.061,.072),Vector3(.16,-.075,.034),Vector3(.147,-.35,.14),Vector3(.10,-.16,.02),.42],
 [.86,Vector3(.003,-.027,.030),Vector3(.06,-.04,.02),Vector3(.102,-.33,.13),Vector3(.04,-.08,.01),.19],
 [JORY_FOOT_RETURN,Vector3.ZERO,Vector3.ZERO,ShieldMotion.READY_CENTER,Vector3.ZERO,0.0]
]
const STANDARD_BEARER_SET=.40
const STANDARD_BEARER_CONTACT=.57
const STANDARD_BEARER_RETURN=.94
const STANDARD_BEARER_KEYS=[
 [0.0,Vector3.ZERO,Vector3.ZERO,ShieldMotion.READY_CENTER,Vector3.ZERO,0.0],
 [.12,Vector3(-.018,-.033,-.034),Vector3(.02,-.11,-.08),Vector3(.08,-.23,.19),Vector3(.08,-.21,.025),.44],
 [.27,Vector3(-.026,-.064,-.046),Vector3(.075,-.18,-.11),Vector3(.132,-.27,.21),Vector3(.12,-.34,-.03),.72],
 [STANDARD_BEARER_SET,Vector3(-.018,-.070,-.011),Vector3(.12,-.14,-.078),Vector3(.175,-.29,.12),Vector3(.16,-.32,-.06),.78],
 [.48,Vector3(.003,-.085,.047),Vector3(.19,-.013,-.01),Vector3(.19,-.31,.018),Vector3(.18,-.27,-.05),.82],
 [STANDARD_BEARER_CONTACT,Vector3(.016,-.097,.111),Vector3(.245,.098,.045),Vector3(.187,-.33,-.045),Vector3(.20,-.24,-.06),.82],
 [.69,Vector3(.011,-.073,.082),Vector3(.19,.080,.035),Vector3(.15,-.33,-.02),Vector3(.15,-.23,-.04),.65],
 [.82,Vector3(.002,-.031,.038),Vector3(.084,.027,.011),Vector3(.104,-.325,.048),Vector3(.06,-.13,-.015),.36],
 [STANDARD_BEARER_RETURN,Vector3.ZERO,Vector3.ZERO,ShieldMotion.READY_CENTER,Vector3.ZERO,0.0],
]
const JORY_FOOT_RECOIL="JoryTurnsIntoTheCounter"
const JORY_FOOT_STAGGER="JoryCatchesHisWeight"
const JORY_RECOIL_PEAK=.16
const JORY_STAGGER_PEAK=.24
const JORY_RECOVER=.44
const JORY_STAND=.68
const JORY_REACTION_START=[0.0,Vector3.ZERO,Vector3.ZERO,ShieldMotion.READY_CENTER,Vector3.ZERO,0.0]
const JORY_FOOT_RECOIL_KEYS=[
 JORY_REACTION_START,
 [.07,Vector3(.027,-.023,-.034),Vector3(-.06,-.14,.075),Vector3(.085,-.260,.16),Vector3(.10,-.18,.12),.46],
 [JORY_RECOIL_PEAK,Vector3(.043,-.058,-.073),Vector3(-.16,-.23,.14),Vector3(.069,-.203,.21),Vector3(.15,-.30,.16),.74],
 [.26,Vector3(.033,-.043,-.053),Vector3(-.10,-.15,.10),Vector3(.084,-.25,.17),Vector3(.105,-.19,.11),.48],
 [JORY_RECOVER,Vector3.ZERO,Vector3.ZERO,ShieldMotion.READY_CENTER,Vector3.ZERO,0.0],
]
const JORY_FOOT_STAGGER_KEYS=[
 JORY_REACTION_START,
 [.08,Vector3(.051,-.039,-.055),Vector3(-.12,-.20,.16),Vector3(.058,-.211,.22),Vector3(.16,-.32,.17),.70],
 [.16,Vector3(.079,-.094,-.117),Vector3(-.24,-.36,.22),Vector3(.009,-.154,.27),Vector3(.20,-.46,.19),.93],
 [JORY_STAGGER_PEAK,Vector3(.072,-.137,-.150),Vector3(.04,-.34,.23),Vector3(.035,-.165,.24),Vector3(.13,-.39,.17),.88],
 [.38,Vector3(.049,-.094,-.086),Vector3(.11,-.23,.15),Vector3(.076,-.215,.17),Vector3(.10,-.25,.13),.66],
 [.52,Vector3(.017,-.039,-.041),Vector3(.061,-.105,.07),Vector3(.13,-.28,.13),Vector3(.06,-.13,.07),.37],
 [JORY_STAND,Vector3.ZERO,Vector3.ZERO,ShieldMotion.READY_CENTER,Vector3.ZERO,0.0],
]
const GUARDS={
 "oren":{"clip":OREN_GUARD,"body":OREN_GUARD_KEYS,"ready":OREN_SET,"contact":OREN_CONTACT,"end":OREN_RETURN,
  "lift":[[0.0,0.0],[.124,.14],[.30,.63],[OREN_SET,1.0],[OREN_CONTACT,1.0],[.76,.79],[OREN_RETURN,0.0]],
  "thrust":[[0.0,0.0],[OREN_SET,0.0],[.54,.56],[OREN_CONTACT,1.0],[.76,.53],[OREN_RETURN,0.0]]},
 "petra":{"clip":"PetraSetsTheLowLance","body":PETRA_GUARD_KEYS,"ready":PETRA_SET,"contact":PETRA_CONTACT,"end":PETRA_RETURN,"camera":"lance_guard",
  "lift":[[0.0,0.0],[.13,.43],[.26,.87],[PETRA_SET,1.0],[PETRA_CONTACT,1.0],[.73,.67],[PETRA_RETURN,0.0]],
  "thrust":[[0.0,0.0],[PETRA_SET,0.0],[.51,.37],[PETRA_CONTACT,1.0],[.73,.43],[PETRA_RETURN,0.0]]},
 "recruit_jory":{"clip":"JoryBracesOnFoot","body":JORY_FOOT_KEYS,"ready":JORY_FOOT_SET,"contact":JORY_FOOT_CONTACT,"end":JORY_FOOT_RETURN,"camera":"lance_guard",
  "lift":[[0.0,0.0],[.13,.10],[.24,.27],[.35,.78],[JORY_FOOT_SET,1.0],[JORY_FOOT_CONTACT,1.0],[.79,.57],[JORY_FOOT_RETURN,0.0]],
  "thrust":[[0.0,0.0],[JORY_FOOT_SET,0.0],[.55,.42],[JORY_FOOT_CONTACT,1.0],[.76,.48],[JORY_FOOT_RETURN,0.0]]},
 "standard_bearer":{"clip":"StandardBearerThrust","body":STANDARD_BEARER_KEYS,"ready":STANDARD_BEARER_SET,"contact":STANDARD_BEARER_CONTACT,"end":STANDARD_BEARER_RETURN,"camera":"lance_guard",
  "lift":[[0.0,0.0],[.12,.13],[.27,.68],[STANDARD_BEARER_SET,1.0],[STANDARD_BEARER_CONTACT,1.0],[.69,.78],[.82,.33],[STANDARD_BEARER_RETURN,0.0]],
  "thrust":[[0.0,0.0],[STANDARD_BEARER_SET,0.0],[.48,.38],[STANDARD_BEARER_CONTACT,1.0],[.69,.51],[.82,.12],[STANDARD_BEARER_RETURN,0.0]]},
}
const ROOK_BRACE="RookSetsHisShield"
const ROOK_RECOIL="RookTakesTheBlow"
const ROOK_CATCH="RookHoldsTheLine"
const ROOK_BRACE_TIME=.20
const ROOK_RECOIL_PEAK=.16
const ROOK_RECOIL_END=.54
const ROOK_CATCH_PEAK=.23
const ROOK_CATCH_END=.70
const ROOK_BRACE_KEYS=[
 [0.0,Vector3.ZERO,Vector3.ZERO,ShieldMotion.READY_CENTER,Vector3.ZERO,0.0],
 [.09,Vector3(.007,-.022,-.010),Vector3(.055,-.095,.03),Vector3(.028,-.235,.217),Vector3(.06,-.055,.15),.58],
 [ROOK_BRACE_TIME,Vector3(.022,-.065,-.026),Vector3(.102,-.182,.089),Vector3(-.031,-.156,.338),Vector3(.09,-.13,.24),.97]
]
const ROOK_RECOIL_KEYS=[
 [.06,Vector3(.039,-.089,-.063),Vector3(.082,-.087,.093),Vector3(.013,-.194,.295),Vector3(.132,-.086,.19),.95],
 [ROOK_RECOIL_PEAK,Vector3(.067,-.104,-.126),Vector3(-.025,.045,.082),Vector3(.082,-.246,.235),Vector3(.178,.082,.08),.92],
 [.29,Vector3(.044,-.092,-.078),Vector3(.032,-.056,.053),Vector3(.033,-.224,.287),Vector3(.10,.043,.11),.85],
 [.41,Vector3(.014,-.041,-.022),Vector3(.05,-.08,.025),Vector3(.014,-.252,.219),Vector3(.07,.04,.08),.54],
 [ROOK_RECOIL_END,Vector3.ZERO,Vector3.ZERO,ShieldMotion.READY_CENTER,Vector3.ZERO,0.0]
]
const ROOK_CATCH_KEYS=[
 [.08,Vector3(.060,-.122,-.082),Vector3(.066,.008,.115),Vector3(.047,-.224,.277),Vector3(.134,.06,.164),1.0],
 [.15,Vector3(.090,-.173,-.148),Vector3(-.016,.088,.151),Vector3(.074,-.261,.215),Vector3(.202,.24,.119),1.0],
 [ROOK_CATCH_PEAK,Vector3(.103,-.189,-.186),Vector3(-.071,.147,.171),Vector3(.107,-.265,.195),Vector3(.28,.30,.098),1.0],
 [.36,Vector3(.077,-.153,-.138),Vector3(.019,.075,.10),Vector3(.066,-.240,.263),Vector3(.17,.225,.092),.94],
 [.50,Vector3(.035,-.071,-.049),Vector3(.061,-.071,.057),Vector3(.015,-.209,.283),Vector3(.082,.10,.096),.77],
 [ROOK_CATCH_END,Vector3.ZERO,Vector3.ZERO,ShieldMotion.READY_CENTER,Vector3.ZERO,0.0]
]
var arms: SkeletonModifier3D
var lift=0.0
var thrust=0.0
var holding=true
var fall=0.0
var foot_recovery_carry=1.0
var foot_wounded_hand=Vector3.ZERO
var throwing=false
var recovering=false
var throw_raise=0.0
var throw_push=0.0
var critical_throw_prepared=false
var finish=0.0
var hold_spent_javelin=false
var javelin_spent=false
func equipment_kind() -> String:return "lance"
func arm_driver() -> Script:return preload("res://scripts/lance_hold.gd")
func fit_handle():
 super()
 if not has_node("Weapon"):return
 get_node("Weapon").position.z=.25
 get_node("Weapon/WeaponGrip").position.z=.25
 get_node("Weapon/LanceShaft").scale=Vector3(handle_radius/.024,1,handle_radius/.024)
 var anchor=get_parent() as BoneAttachment3D
 if anchor!=null and arms==null:
  arms=arm_driver().new();arms.name="LanceArm";anchor.get_parent().add_child(arms);arms.setup(anchor.get_parent(),self)
 if arms!=null:arms.fit_prop(anchor,get_node("Weapon"))
func configure_animations(player: AnimationPlayer) -> String:
 var error=super(player)
 if not error.is_empty():return error
 var library=player.get_animation_library("")
 for setup in [["LanceIdle",0,0,0,0],["LanceWindup",0,1,0,0],["LanceStrike",1,1,0,1],["LanceRecover",1,0,1,0]]:
  var animation=player.get_animation("Idle").duplicate(true)
  if setup[0]!="LanceIdle":animation.length=1
  for pair in [["lift",setup[1],setup[2]],["thrust",setup[3],setup[4]]]:
   var track=animation.add_track(Animation.TYPE_VALUE);animation.track_set_path(track,NodePath("Armature/Skeleton3D/WeaponHand/Grip:"+pair[0]));animation.track_insert_key(track,0,float(pair[1]));animation.track_insert_key(track,1,float(pair[2]))
  if library.has_animation(setup[0]):library.remove_animation(setup[0])
  library.add_animation(setup[0],animation)
 var finish_clip=player.get_animation("Idle").duplicate(true);finish_clip.length=.24
 var finish_track=finish_clip.add_track(Animation.TYPE_VALUE)
 finish_clip.track_set_path(finish_track,NodePath("Armature/Skeleton3D/WeaponHand/Grip:finish"))
 finish_clip.track_set_interpolation_type(finish_track,Animation.INTERPOLATION_CUBIC)
 for pair in [[0,0],[.05,.25],[.11,1],[.24,0]]:finish_clip.track_insert_key(finish_track,pair[0],float(pair[1]))
 if library.has_animation("LanceFinish"):library.remove_animation("LanceFinish")
 library.add_animation("LanceFinish",finish_clip)
 for setup in [["LanceThrowWindup",0,1,0,0],["LanceThrow",1,1,0,1],["LanceThrowRecover",1,0,1,0]]:
  var animation=player.get_animation("Idle").duplicate(true);animation.length=1
  for pair in [["throw_raise",setup[1],setup[2]],["throw_push",setup[3],setup[4]]]:
   var track=animation.add_track(Animation.TYPE_VALUE);animation.track_set_path(track,NodePath("Armature/Skeleton3D/WeaponHand/Grip:"+pair[0]));animation.track_insert_key(track,0,float(pair[1]));animation.track_insert_key(track,1,float(pair[2]))
  if setup[0] in ["LanceThrow","LanceThrowRecover"]:
   var rig=get_parent().get_parent()
   for track in range(animation.get_track_count()-1,-1,-1):
    if animation.track_get_type(track)!=Animation.TYPE_ROTATION_3D:continue
    var path=animation.track_get_path(track)
    if not grip_rotations.has(path):continue
    animation.remove_track(track);var fresh=animation.add_track(Animation.TYPE_ROTATION_3D);animation.track_set_path(fresh,path)
    var rest=rig.get_bone_rest(rig.find_bone(str(path.get_subname(0)))).basis.get_rotation_quaternion()
    animation.track_insert_key(fresh,0,grip_rotations[path] if setup[0]=="LanceThrow" else rest)
    if setup[0]=="LanceThrow":animation.track_insert_key(fresh,.65,grip_rotations[path])
    animation.track_insert_key(fresh,1,rest)
  if library.has_animation(setup[0]):library.remove_animation(setup[0])
  library.add_animation(setup[0],animation)
 var death=player.get_animation("Death01");var path=NodePath("Armature/Skeleton3D/WeaponHand/Grip:fall")
 var track=death.find_track(path,Animation.TYPE_VALUE)
 if track>=0:death.remove_track(track)
 track=death.add_track(Animation.TYPE_VALUE);death.track_set_path(track,path)
 for pair in [[0,0],[.5,0],[1.7,1],[2.4,1]]:death.track_insert_key(track,pair[0],float(pair[1]))
 # The private fall retains source rotations; the measured root lift makes
 # room for the rigid armored outfit. Other clips keep their original root.
 var rig=get_parent().get_parent();var root_path=NodePath("Armature/Skeleton3D:root")
 track=death.find_track(root_path,Animation.TYPE_POSITION_3D)
 if track>=0:death.remove_track(track)
 track=death.add_track(Animation.TYPE_POSITION_3D);death.track_set_path(track,root_path)
 var curves=JSON.parse_string(FileAccess.get_file_as_string("res://data/knight_fall_fit.json"))
 var gender="male" if rig.get_bone_global_rest(rig.find_bone("upperarm_l")).origin.x>.17 else "female"
 for pair in curves[gender]:death.track_insert_key(track,pair[0],Vector3(0,pair[1],0))
 preload("res://scripts/authored_fall_fit.gd").reset_other_clips(player)
 return ""

func bake_shield_clips(player: AnimationPlayer,curves: Dictionary) -> Dictionary:
 var rig=get_parent().get_parent() as Skeleton3D
 var shield=rig.get_node_or_null("KnightShield/Plate") as Node3D
 var source=player.get_animation("LanceIdle")
 var body=["pelvis","spine_02","neck_01","upperarm_l","lowerarm_l"].map(func(joint):return rig.find_bone(joint))
 var legs=[]
 for side in ["l","r"]:
  legs.append(["thigh","calf","foot","ball"].map(func(joint):return rig.find_bone(joint+"_"+side)))
 if source==null or shield==null or body.has(-1) or legs.any(func(leg):return leg.has(-1)):return {}
 var before=[]
 for bone in rig.get_bone_count():before.append(rig.get_bone_pose(bone))
 var clips={}
 for key in curves:clips[key]=ShieldMotion.bake(source,rig,shield.transform,body,legs,curves[key])
 for bone in rig.get_bone_count():rig.set_bone_pose(bone,before[bone])
 rig.force_update_all_bone_transforms()
 return clips

func install_guard(player: AnimationPlayer,poses: Dictionary,character: String) -> String:
 var guard=GUARDS[character]
 var curves={guard.clip:guard.body}
 if character=="recruit_jory":
  curves[JORY_FOOT_RECOIL]=JORY_FOOT_RECOIL_KEYS
  curves[JORY_FOOT_STAGGER]=JORY_FOOT_STAGGER_KEYS
 var clips=bake_shield_clips(player,curves)
 if clips.is_empty():return "The lance preparation needs the fitted foot rig."
 var preparation: Animation=clips[guard.clip]
 ShieldMotion.key_grip(preparation,"lift",guard.lift)
 ShieldMotion.key_grip(preparation,"thrust",guard.thrust)
 if player.get_animation_library("").add_animation(guard.clip,preparation)!=OK:
  return "Could not install the lance preparation."
 poses.critical_recover=poses.recover.duplicate()
 poses.critical_recover.duration=.16
 poses.windup={"clip":guard.clip,"from":0.0,"to":guard.ready,"duration":guard.ready}
 if guard.has("camera"):poses.windup.camera=guard.camera
 poses.strike={"clip":guard.clip,"from":guard.ready,"to":guard.contact}
 poses.recover={"clip":guard.clip,"from":guard.contact,"to":guard.end,"duration":.30}
 return _install_jory_reactions(player,poses,clips) if character=="recruit_jory" else ""

func _install_jory_reactions(player: AnimationPlayer,poses: Dictionary,clips: Dictionary) -> String:
 var library=player.get_animation_library("")
 for name_value in [JORY_FOOT_RECOIL,JORY_FOOT_STAGGER]:
  var clip: Animation=clips[name_value]
  ShieldMotion.key_grip(clip,"lift",[[0.0,0.0],[clip.length,0.0]])
  ShieldMotion.key_grip(clip,"thrust",[[0.0,0.0],[clip.length,0.0]])
  if library.add_animation(name_value,clip)!=OK:return "Could not install Jory’s on-foot recoil."
 poses.braced_hit={"clip":JORY_FOOT_RECOIL,"from":0.0,"to":JORY_RECOIL_PEAK,"duration":JORY_RECOIL_PEAK}
 poses.hit_recover={"clip":JORY_FOOT_RECOIL,"from":JORY_RECOIL_PEAK,"to":JORY_RECOVER,"duration":JORY_RECOVER-JORY_RECOIL_PEAK}
 poses.critical_stagger={"clip":JORY_FOOT_STAGGER,"from":0.0,"to":JORY_STAGGER_PEAK,"duration":JORY_STAGGER_PEAK,"camera":"shield_recoil"}
 poses.critical_hit_recover={"clip":JORY_FOOT_STAGGER,"from":JORY_STAGGER_PEAK,"to":JORY_STAND,"duration":JORY_STAND-JORY_STAGGER_PEAK}
 return ""

func install_rook_recoil(player: AnimationPlayer,poses: Dictionary) -> String:
 var raised=[[0.0]+ROOK_BRACE_KEYS.back().slice(1)]
 var curves={ROOK_BRACE:ROOK_BRACE_KEYS,ROOK_RECOIL:raised+ROOK_RECOIL_KEYS,ROOK_CATCH:raised+ROOK_CATCH_KEYS}
 var clips=bake_shield_clips(player,curves)
 if clips.is_empty():return "Rook’s shield recoil needs the fitted Knight rig."
 var library=player.get_animation_library("")
 for name_value in clips:
  var clip: Animation=clips[name_value]
  ShieldMotion.key_grip(clip,"lift",[[0.0,0.0],[clip.length,0.0]])
  ShieldMotion.key_grip(clip,"thrust",[[0.0,0.0],[clip.length,0.0]])
  if library.add_animation(name_value,clip)!=OK:return "Could not install Rook’s shield recoil."
 poses.guard={"clip":ROOK_BRACE,"from":0.0,"to":ROOK_BRACE_TIME,"duration":ROOK_BRACE_TIME}
 poses.shield_hit={"clip":ROOK_RECOIL,"from":0.0,"to":ROOK_RECOIL_PEAK,"duration":.16,"grip_pose":"guard"}
 poses.shield_recover={"clip":ROOK_RECOIL,"from":ROOK_RECOIL_PEAK,"to":ROOK_RECOIL_END,"duration":.32}
 poses.critical_stagger={"clip":ROOK_CATCH,"from":0.0,"to":ROOK_CATCH_PEAK,"duration":.23,"camera":"shield_recoil","contact":"guard"}
 poses.critical_hit_recover={"clip":ROOK_CATCH,"from":ROOK_CATCH_PEAK,"to":ROOK_CATCH_END,"duration":.46}
 return ""

func additional_poses() -> Dictionary:
 return {"victory_flourish":{"clip":"LanceFinish","from":0.0,"to":.24},"critical_windup":{"clip":"LanceWindup","from":0.0,"to":1.0},"critical_strike":{"clip":"LanceStrike","from":0.0,"to":1.0},"critical_throw_windup":{"clip":"LanceThrowWindup","from":0.0,"to":1.0},"critical_throw":{"clip":"LanceThrow","from":0.0,"to":1.0}}

func combat_pose(key: String):
 if key!="victory_flourish":finish=0
 if key=="critical_throw":critical_throw_prepared=true;key="throw"
 if key=="critical_throw_recover":key="throw_recover"
 if key=="critical_throw_windup":critical_throw_prepared=true
 elif key!="throw":critical_throw_prepared=false
 if key=="critical_windup":critical_prepared=true
 elif key!="strike":critical_prepared=false
 fall=1.0 if key=="foot_revive" else 0.0
 foot_recovery_carry=0.0 if key=="foot_revive" else 1.0
 recovering=key in ["recover","throw_recover"]
 if key!="recover":throwing=key in ["throw_windup","critical_throw_windup","throw","throw_recover"]
 if key in ["throw_windup","critical_throw_windup"]:throw_raise=0;throw_push=0;get_node("Weapon").show()
 holding=key not in ["down","hit","critical_hit","evade"]
 if key not in ["windup","critical_windup","strike","recover"]:lift=0;thrust=0
 if key in ["windup","critical_windup","throw_windup","critical_throw_windup"]:javelin_spent=false
 if key in ["idle","advance","windup","critical_windup","victory_flourish","victory"]:get_node("Weapon").show()
 if javelin_spent:get_node("Weapon").hide()
func aim_at(point: Vector3):
 if arms!=null and point.is_finite():arms.aim_point=point;arms.has_aim=true
func release_projectile():
 javelin_spent=hold_spent_javelin
 get_node("Weapon").hide()

func clear_aim():
 if arms!=null:arms.has_aim=false

func animation_pose(key: String) -> String:
 if key=="recover" and throwing:return "throw_recover"
 return "critical_strike" if key=="strike" and critical_prepared else key

func pose_finished(key: String):
 if key in ["throw","critical_throw"]:release_projectile()

func projectile_source() -> Node3D:return get_node("Weapon") if equipped=="javelin" else null
