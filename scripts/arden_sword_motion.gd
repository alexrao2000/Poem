extends RefCounted
## Arden's ordinary cut starts in a high guard. On a critical hit he loads
## the blade behind his outside shoulder before bringing it down across.
## After a surviving blow, he drops into his rear leg and brings the sword
## across his chest before rebuilding his guard.
## A critical blow drives the right boot back and knocks the point down.
## On a miss, he steps out on his right foot, keeping the sword ready high.
## After a decisive hit he puts the blade out of the lane and calls the company
## forward with his free hand.
## The estoc has its own forward step. The fitted point controls the weapon
## hand while the stance and free hand recover behind it.
## When stepping aside with the estoc, Arden withdraws the point into a low
## outside guard before bringing it forward again.

const Pose=preload("res://scripts/skeletal_pose.gd")
const Rotation=preload("res://scripts/skeletal_contact.gd")
const EstocHold=preload("res://scripts/estoc_hold.gd")
const CLIP="ArdenEscortCut"
const CRITICAL="ArdenDescendingCut"
const RECOIL="ArdenBracedRecoil"
const STAGGER="ArdenBackStep"
const EVADE="ArdenOutsideStep"
const FINISH="ArdenClearTheRoad"
const ESTOC="ArdenMeasuredThrust"
const ESTOC_CRITICAL="ArdenDeepThrust"
const ESTOC_EVADE="ArdenWithdrawThePoint"
const LAMPLIGHT="ArdenLamplightSweep"
const LAMPLIGHT_CRITICAL="ArdenLamplightCrown"
const SET=.34
const CONTACT=.50
const REGUARD=1.02
const RESET=1.26
const RECOIL_PEAK=.19
const RECOIL_RESET=.68
const STAGGER_CATCH=.255
const STAGGER_RESET=.83
const EVADE_CLEAR=.23
const EVADE_RESET=.74
const FINISH_DURATION=.71
const ESTOC_SET=.44
const ESTOC_CONTACT=.62
const ESTOC_RETURN=1.18
const LAMPLIGHT_SET=.48
const LAMPLIGHT_RELEASE=.67
const LAMPLIGHT_RESET=1.19
const TRACK_TYPES=[Animation.TYPE_POSITION_3D,Animation.TYPE_ROTATION_3D,Animation.TYPE_SCALE_3D]
const KEYS=[
 [0.0,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,0.0],
 [.13,Vector3(-.024,-.038,-.012),Vector3(.052,-.089,.042),Vector3(-.32,1.16,-.19),Vector3(-.29,.88,.39),.64],
 [.27,Vector3(-.030,-.071,-.027),Vector3(.090,-.17,.053),Vector3(-.34,1.23,.022),Vector3(.27,.949,.16),1.0],
 [SET,Vector3(-.029,-.071,-.029),Vector3(.10,-.18,.063),Vector3(-.33,1.23,-.023),Vector3(.24,.96,.14),1.0],
 [.42,Vector3(-.010,-.068,.036),Vector3(.21,.09,-.010),Vector3(-.265,1.18,.24),Vector3(-.19,.81,.55),.83],
 [CONTACT,Vector3(.008,-.063,.101),Vector3(.25,.26,-.042),Vector3(-.11,1.09,.425),Vector3(.086,.19,.98),.82],
 [.64,Vector3(.026,-.063,.075),Vector3(.20,.43,-.09),Vector3(.165,.93,.40),Vector3(.80,-.23,.55),.68],
 [.77,Vector3(.015,-.051,.040),Vector3(.10,.19,-.04),Vector3(.10,1.04,.34),Vector3(.59,.63,.50),.80],
 [.89,Vector3(-.004,-.043,.014),Vector3(.071,.025,.015),Vector3(-.095,1.12,.236),Vector3(.37,.896,.26),.90],
 [REGUARD,Vector3(-.022,-.039,-.010),Vector3(.039,-.087,.027),Vector3(-.285,1.18,.052),Vector3(.27,.949,.16),.88],
 [RESET,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,0.0],
]
const CRITICAL_KEYS=[
 [0.0,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,0.0],
 [.11,Vector3(-.052,-.057,-.038),Vector3(-.06,-.23,-.093),Vector3(-.37,1.20,-.14),Vector3(-.36,.90,.22),.52],
 [.22,Vector3(-.071,-.110,-.065),Vector3(-.11,-.36,-.138),Vector3(-.40,1.47,-.13),Vector3(-.54,.62,-.57),.88],
 [.30,Vector3(-.076,-.125,-.069),Vector3(-.13,-.43,-.155),Vector3(-.43,1.54,-.11),Vector3(-.67,.52,-.53),1.0],
 [SET,Vector3(-.075,-.126,-.068),Vector3(-.13,-.43,-.16),Vector3(-.43,1.54,-.105),Vector3(-.66,.51,-.55),1.0],
 [.38,Vector3(-.050,-.118,-.020),Vector3(.01,-.17,-.07),Vector3(-.34,1.51,.10),Vector3(-.43,.86,.27),.94],
 [.44,Vector3(-.015,-.094,.059),Vector3(.21,.10,.01),Vector3(-.201,1.31,.34),Vector3(-.17,.51,.85),.84],
 [CONTACT,Vector3(.008,-.063,.101),Vector3(.25,.26,-.042),Vector3(-.11,1.09,.425),Vector3(.086,.19,.98),.82],
 [.62,Vector3(.040,-.091,.095),Vector3(.28,.48,-.12),Vector3(.23,.86,.40),Vector3(.72,-.56,.39),.69],
 [.75,Vector3(.030,-.068,.047),Vector3(.13,.25,-.058),Vector3(.174,.94,.31),Vector3(.77,.12,.62),.72],
 [.89,Vector3(-.012,-.051,.010),Vector3(.071,.018,.015),Vector3(-.084,1.11,.23),Vector3(.32,.92,.22),.90],
 [REGUARD,Vector3(-.024,-.040,-.009),Vector3(.041,-.08,.029),Vector3(-.290,1.18,.053),Vector3(.19,.97,.15),.87],
 [RESET,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,0.0],
]
const RECOIL_KEYS=[
 [0.0,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,0.0],
 [.06,Vector3(.026,-.040,-.047),Vector3(-.14,-.15,.08),Vector3(-.31,1.04,.24),Vector3(.31,.81,.31),.45],
 [.13,Vector3(.049,-.107,-.101),Vector3(-.18,-.30,.13),Vector3(-.19,1.02,.25),Vector3(.69,.69,.18),.89],
 [RECOIL_PEAK,Vector3(.048,-.109,-.105),Vector3(-.09,-.34,.12),Vector3(-.17,1.04,.25),Vector3(.71,.68,.16),.95],
 [.30,Vector3(.024,-.088,-.075),Vector3(.08,-.24,.07),Vector3(-.23,1.10,.24),Vector3(.51,.85,.13),.94],
 [.43,Vector3(-.018,-.044,-.022),Vector3(.04,-.11,.027),Vector3(-.30,1.19,.14),Vector3(.16,.98,.04),.73],
 [.54,Vector3(-.010,-.018,-.006),Vector3(.025,-.051,.013),Vector3(-.32,1.16,.08),Vector3(.16,.95,.18),.36],
 [RECOIL_RESET,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,0.0],
]
const STAGGER_KEYS=[
 [0.0,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,0.0],
 [.055,Vector3(.019,-.056,-.063),Vector3(-.21,-.105,.096),Vector3(-.306,1.065,.185),Vector3(.35,.86,.37),.30],
 [.145,Vector3(-.045,-.157,-.174),Vector3(-.14,-.245,.208),Vector3(-.388,.904,.202),Vector3(.78,.48,.23),.80],
 [STAGGER_CATCH,Vector3(-.102,-.219,-.222),Vector3(.128,-.369,.222),Vector3(-.463,.804,.189),Vector3(.926,.16,.31),.99],
 [.355,Vector3(-.102,-.197,-.196),Vector3(.18,-.324,.175),Vector3(-.455,.855,.202),Vector3(.89,.25,.35),.92],
 [.50,Vector3(-.059,-.139,-.119),Vector3(.132,-.231,.103),Vector3(-.368,1.00,.215),Vector3(.66,.69,.31),.78],
 [.65,Vector3(-.017,-.055,-.047),Vector3(.061,-.116,.043),Vector3(-.322,1.118,.151),Vector3(.31,.91,.23),.44],
 [STAGGER_RESET,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,0.0],
]
const EVADE_KEYS=[
 [0.0,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,0.0],
 [.064,Vector3(-.027,-.030,-.023),Vector3(-.04,-.11,.04),Vector3(-.37,1.14,.10),Vector3(-.05,.97,.25),.38],
 [.15,Vector3(-.099,-.087,-.080),Vector3(-.092,-.29,.145),Vector3(-.463,1.06,.068),Vector3(-.38,.92,.08),.71],
 [EVADE_CLEAR,Vector3(-.154,-.115,-.103),Vector3(-.12,-.38,.22),Vector3(-.512,1.044,.038),Vector3(-.45,.89,-.08),.95],
 [.34,Vector3(-.145,-.106,-.094),Vector3(-.10,-.34,.19),Vector3(-.497,1.062,.046),Vector3(-.37,.92,-.01),.90],
 [.48,Vector3(-.093,-.073,-.060),Vector3(-.035,-.20,.101),Vector3(-.426,1.157,.091),Vector3(-.22,.96,.15),.72],
 [.62,Vector3(-.020,-.028,-.017),Vector3(.029,-.070,.035),Vector3(-.35,1.22,.106),Vector3(-.04,.965,.28),.41],
 [EVADE_RESET,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,0.0],
]
const FINISH_KEYS=[
 [0.0,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,0.0],
 [.12,Vector3(-.023,-.028,-.011),Vector3(.038,-.071,.026),Vector3(-.33,1.10,.112),Vector3(-.23,.75,.39),.13],
 [.26,Vector3(-.055,-.052,-.026),Vector3(.075,-.22,.078),Vector3(-.365,.94,.15),Vector3(-.73,.12,.53),.62],
 [.42,Vector3(-.048,-.049,-.020),Vector3(.067,-.26,.069),Vector3(-.37,.91,.17),Vector3(-.95,.025,.30),1.0],
 [.51,Vector3(-.031,-.036,-.011),Vector3(.042,-.197,.051),Vector3(-.36,.96,.16),Vector3(-.83,.15,.44),.66],
 [.60,Vector3(-.014,-.020,-.008),Vector3(.018,-.095,.023),Vector3(-.347,1.02,.14),Vector3(-.47,.62,.51),.30],
 [FINISH_DURATION,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,0.0]
]
const ESTOC_KEYS=[
 [0.0,Vector3.ZERO,Vector3.ZERO,0.0,Vector2.ZERO],
 [.14,Vector3(.012,-.029,-.028),Vector3(-.035,-.055,.027),.26,Vector2(.16,0)],
 [.30,Vector3(.024,-.060,-.065),Vector3(-.03,-.15,.042),.69,Vector2(.82,0)],
 [ESTOC_SET,Vector3(.023,-.065,-.056),Vector3(-.02,-.21,.034),.79,Vector2(1,-.11)],
 [.52,Vector3(.010,-.078,.049),Vector3(.066,-.08,.010),.84,Vector2(1,.46)],
 [ESTOC_CONTACT,Vector3(-.013,-.105,.138),Vector3(.11,.10,-.035),.85,Vector2.ONE],
 [.71,Vector3(-.011,-.102,.128),Vector3(.10,.11,-.025),.84,Vector2(1,.88)],
 [.83,Vector3(.003,-.076,.054),Vector3(.051,.032,.013),.69,Vector2(.89,.32)],
 [1.04,Vector3(.008,-.021,-.004),Vector3(.01,-.023,.013),.22,Vector2(.19,0)],
 [ESTOC_RETURN,Vector3.ZERO,Vector3.ZERO,0.0,Vector2.ZERO],
]
const ESTOC_CRITICAL_KEYS=[
 [0.0,Vector3.ZERO,Vector3.ZERO,0.0,Vector2.ZERO],
 [.12,Vector3(.021,-.050,-.044),Vector3(-.06,-.10,.058),.37,Vector2(.10,0)],
 [.29,Vector3(.046,-.107,-.106),Vector3(-.11,-.22,.082),.82,Vector2(.72,-.12)],
 [ESTOC_SET,Vector3(.050,-.122,-.104),Vector3(-.10,-.31,.099),.90,Vector2(1,-.28)],
 [.52,Vector3(.021,-.125,.039),Vector3(.051,-.08,.036),.94,Vector2(1,.38)],
 [ESTOC_CONTACT,Vector3(-.028,-.135,.194),Vector3(.18,.17,-.055),.94,Vector2.ONE],
 [.71,Vector3(-.030,-.130,.185),Vector3(.15,.19,-.053),.89,Vector2(1,.91)],
 [.85,Vector3(.009,-.104,.084),Vector3(.072,.052,.015),.75,Vector2(.92,.36)],
 [1.04,Vector3(.015,-.031,-.011),Vector3(.015,-.032,.026),.28,Vector2(.23,0)],
 [ESTOC_RETURN,Vector3.ZERO,Vector3.ZERO,0.0,Vector2.ZERO],
]
# The wrist coordinates are offsets from the fitted estoc carry on each outfit.
const ESTOC_EVADE_KEYS=[
 [0.0,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,0.0],
 [.065,Vector3(-.017,-.032,-.021),Vector3(.041,-.18,.031),Vector3(-.027,-.025,-.071),Vector3(-.27,.22,.94),.29],
 [.152,Vector3(-.091,-.086,-.092),Vector3(.07,-.47,.104),Vector3(-.085,-.093,-.149),Vector3(-.59,.10,.80),.78],
 [EVADE_CLEAR,Vector3(-.162,-.102,-.126),Vector3(.11,-.63,.171),Vector3(-.112,-.151,-.177),Vector3(-.77,.04,.64),1.0],
 [.338,Vector3(-.145,-.096,-.109),Vector3(.088,-.53,.146),Vector3(-.094,-.127,-.143),Vector3(-.68,.08,.73),.90],
 [.46,Vector3(-.089,-.065,-.067),Vector3(.07,-.32,.086),Vector3(-.067,-.061,-.075),Vector3(-.39,.18,.91),.62],
 [.605,Vector3(-.023,-.027,-.018),Vector3(.031,-.09,.032),Vector3(-.016,-.012,-.016),Vector3(-.12,.28,.953),.25],
 [EVADE_RESET,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,0.0],
]
const LAMPLIGHT_KEYS=[
 [0.0,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,0.0],
 [.16,Vector3(-.022,-.032,-.027),Vector3(.07,-.14,-.07),Vector3(-.30,1.08,-.04),Vector3(.54,.75,.14),.59],
 [.32,Vector3(-.067,-.069,-.041),Vector3(.13,-.26,-.12),Vector3(-.43,.99,-.02),Vector3(-.36,-.61,-.69),.84],
 [LAMPLIGHT_SET,Vector3(-.067,-.071,-.037),Vector3(.14,-.29,-.10),Vector3(-.43,.98,.02),Vector3(-.42,-.63,-.64),.86],
 [.56,Vector3(-.026,-.066,.023),Vector3(.16,-.07,-.04),Vector3(-.32,1.03,.30),Vector3(-.13,.02,.99),.81],
 [LAMPLIGHT_RELEASE,Vector3(.016,-.046,.074),Vector3(.10,.32,.065),Vector3(.02,1.24,.42),Vector3(.52,.46,.72),.64],
 [.79,Vector3(.041,-.044,.063),Vector3(.06,.37,.087),Vector3(.23,1.35,.25),Vector3(.76,.51,.40),.54],
 [.96,Vector3(.007,-.026,.013),Vector3(.03,.14,.036),Vector3(-.12,1.23,.20),Vector3(.56,.75,.34),.30],
 [LAMPLIGHT_RESET,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,0.0],
]
const LAMPLIGHT_CRITICAL_KEYS=[
 [0.0,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,0.0],
 [.108,Vector3(-.025,-.038,-.034),Vector3(-.04,-.16,.04),Vector3(-.36,1.14,.08),Vector3(-.31,.935,.13),.39],
 [.23,Vector3(-.052,-.075,-.053),Vector3(-.097,-.32,.091),Vector3(-.425,1.42,-.09),Vector3(-.35,.89,-.28),.80],
 [.36,Vector3(-.069,-.107,-.074),Vector3(-.12,-.41,.095),Vector3(-.448,1.54,-.14),Vector3(-.46,.815,-.35),.95],
 [LAMPLIGHT_SET,Vector3(-.072,-.109,-.080),Vector3(-.077,-.46,.092),Vector3(-.45,1.555,-.15),Vector3(-.44,.845,-.32),1.0],
 [LAMPLIGHT_RELEASE,Vector3(.028,-.082,.119),Vector3(.175,.39,-.071),Vector3(.003,1.134,.452),Vector3(.43,.15,.89),.66],
 [.78,Vector3(.041,-.076,.128),Vector3(.180,.43,-.094),Vector3(.204,.987,.356),Vector3(.79,-.14,.59),.58],
 [.93,Vector3(.022,-.04,.055),Vector3(.104,.22,-.034),Vector3(.067,1.07,.25),Vector3(.65,.44,.62),.46],
 [1.06,Vector3(.001,-.017,.008),Vector3(.037,.051,.013),Vector3(-.16,1.17,.14),Vector3(.24,.90,.35),.22],
 [LAMPLIGHT_RESET,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,0.0],
]

static func lamplight_poses() -> Dictionary:
 return {
  "edge_windup":{"clip":LAMPLIGHT,"from":0.0,"to":LAMPLIGHT_SET,"duration":.53},
  "critical_edge_windup":{"clip":LAMPLIGHT_CRITICAL,"from":0.0,"to":LAMPLIGHT_SET,"duration":.65},
  "edge_release":{"clip":LAMPLIGHT,"from":LAMPLIGHT_SET,"to":LAMPLIGHT_RELEASE,"duration":.19},
  "critical_edge_release":{"clip":LAMPLIGHT_CRITICAL,"from":LAMPLIGHT_SET,"to":LAMPLIGHT_RELEASE,"duration":.21},
  "edge_recover":{"clip":LAMPLIGHT,"from":LAMPLIGHT_RELEASE,"to":LAMPLIGHT_RESET,"duration":.38},
  "critical_edge_recover":{"clip":LAMPLIGHT_CRITICAL,"from":LAMPLIGHT_RELEASE,"to":LAMPLIGHT_RESET,"duration":.46},
 }

static func poses(estoc=false) -> Dictionary:
 var common={
  "critical_stagger":{"clip":STAGGER,"from":0.0,"to":STAGGER_CATCH,"duration":STAGGER_CATCH,"camera":"sword_recoil"},
  "critical_hit_recover":{"clip":STAGGER,"from":STAGGER_CATCH,"to":STAGGER_RESET,"duration":STAGGER_RESET-STAGGER_CATCH},
  "evade":{"clip":ESTOC_EVADE if estoc else EVADE,"from":0.0,"to":EVADE_CLEAR},
  "evade_recover":{"clip":ESTOC_EVADE if estoc else EVADE,"from":EVADE_CLEAR,"to":EVADE_RESET,"duration":.32},
  "victory_flourish":{"clip":FINISH,"from":0.0,"to":FINISH_DURATION,"duration":FINISH_DURATION,"camera":"sword_signal"},
 }
 if estoc:
  return common.merged({"windup":{"clip":ESTOC,"from":0.0,"to":ESTOC_SET,"duration":.39},
   "critical_windup":{"clip":ESTOC_CRITICAL,"from":0.0,"to":ESTOC_SET,"duration":.56},
   "strike":{"clip":ESTOC,"from":ESTOC_SET,"to":ESTOC_CONTACT,"duration":.155},
   "critical_strike":{"clip":ESTOC_CRITICAL,"from":ESTOC_SET,"to":ESTOC_CONTACT,"duration":.185},
   "recover":{"clip":ESTOC,"from":ESTOC_CONTACT,"to":ESTOC_RETURN,"duration":.37},
   "critical_recover":{"clip":ESTOC_CRITICAL,"from":ESTOC_CONTACT,"to":ESTOC_RETURN,"duration":.46}})
 var strike={"clip":CLIP,"from":SET,"to":CONTACT}
 var recover={"clip":CLIP,"from":CONTACT,"to":RESET,"duration":.42}
 return common.merged({"windup":{"clip":CLIP,"from":0.0,"to":SET,"duration":.40},
  "critical_windup":{"clip":CRITICAL,"from":0.0,"to":SET,"duration":.62},
  "strike":strike,"critical_strike":{"clip":CRITICAL,"from":SET,"to":CONTACT},
  "recover":recover,"critical_recover":{"clip":CRITICAL,"from":CONTACT,"to":RESET,"duration":.50},
  "guard":{"clip":CLIP,"from":0.0,"to":SET},
  "braced_hit":{"clip":RECOIL,"from":0.0,"to":RECOIL_PEAK,"duration":.16},
  "hit_recover":{"clip":RECOIL,"from":RECOIL_PEAK,"to":RECOIL_RESET,"duration":.24}})

static func configure(player: AnimationPlayer,rig: Skeleton3D,estoc=false,lamplight=false) -> String:
 var idle=player.get_animation("Sword_Idle")
 var grip=rig.get_node_or_null("WeaponHand/Grip")
 var blade=grip.get_node_or_null("Weapon") if grip!=null else null
 var pelvis=rig.find_bone("pelvis")
 var chest=rig.find_bone("spine_02")
 var legs=[]
 var arms=[]
 for side in ["l","r"]:
  legs.append(["thigh","calf","foot","ball"].map(func(name_value):return rig.find_bone(name_value+"_"+side)))
  arms.append(["upperarm","lowerarm","hand"].map(func(name_value):return rig.find_bone(name_value+"_"+side)))
 if idle==null or blade==null or pelvis<0 or chest<0 or (arms+legs).any(func(chain):return chain.has(-1)):
  return "Arden’s sword cut needs the fitted Vanguard armature."
 var axis=(grip.transform*blade.transform).basis*(blade.get_node("TrailTip").position-blade.get_node("TrailInner").position)
 var library=player.get_animation_library("")
 var variants=[[FINISH,FINISH_KEYS],[STAGGER,STAGGER_KEYS]]
 if estoc:variants.append_array([[ESTOC,ESTOC_KEYS],[ESTOC_CRITICAL,ESTOC_CRITICAL_KEYS],[ESTOC_EVADE,ESTOC_EVADE_KEYS]])
 else:variants.append_array([[CLIP,KEYS],[CRITICAL,CRITICAL_KEYS],[RECOIL,RECOIL_KEYS],[EVADE,EVADE_KEYS]])
 if lamplight:variants.append_array([[LAMPLIGHT,LAMPLIGHT_KEYS],[LAMPLIGHT_CRITICAL,LAMPLIGHT_CRITICAL_KEYS]])
 for variant in variants:
  if library.add_animation(variant[0],bake(idle,rig,pelvis,chest,legs,arms,axis,variant[1],variant[0]))!=OK:
   return "Could not install Arden’s sword animation: "+variant[0]
 return ""

static func bake(idle: Animation,rig: Skeleton3D,pelvis: int,chest: int,legs: Array,arms: Array,axis: Vector3,keys: Array,animation: String) -> Animation:
 var original=[]
 for bone in rig.get_bone_count():original.append(rig.get_bone_pose(bone))
 var duration: float=keys.back()[0]
 var clip=Animation.new();clip.length=duration
 var estoc=animation in [ESTOC,ESTOC_CRITICAL]
 var arm_tracks: Array[int]=[]
 if estoc:
  for control in ["lift","thrust"]:
   var track=clip.add_track(Animation.TYPE_VALUE)
   clip.track_set_path(track,NodePath("Armature/Skeleton3D/EstocArm:"+control))
   arm_tracks.append(track)
 var tracks=[]
 for index in idle.get_track_count():
  var type=idle.track_get_type(index)
  if type not in TRACK_TYPES:continue
  var path=idle.track_get_path(index)
  var bone=rig.find_bone(path.get_concatenated_subnames())
  if bone<0:continue
  var track=clip.add_track(type)
  clip.track_set_path(track,path)
  tracks.append([index,track,bone,type])
 Pose.sample(idle,tracks,rig,0.0)
 var fitted_ready={}
 var estoc_evade=animation==ESTOC_EVADE
 if estoc_evade or (animation==STAGGER and rig.has_node("EstocArm")):
  var arm=arms[1]
  var carry=EstocHold.carry_at(Pose.global_pose(rig,arm[0]).origin)
  Pose.place_chain(rig,arm,carry.origin,EstocHold.CARRY_POLE)
  Pose.align(rig,arm[2],carry.basis)
  for bone in arm:fitted_ready[bone]=rig.get_bone_pose_rotation(bone)
 var feet=[]
 for leg in legs:
  var foot=Pose.global_pose(rig,leg[2])
  var hip=Pose.global_pose(rig,leg[0]).origin
  var knee=Pose.global_pose(rig,leg[1]).origin
  feet.append([foot,rig.get_bone_pose_rotation(leg[3]),(knee-hip).slide(hip.direction_to(foot.origin)).normalized()])
 var left=Pose.global_pose(rig,arms[0][2])
 var left_rest=left.origin-Pose.global_pose(rig,arms[0][0]).origin
 var free_hand_target=Vector3(.18,-.13,.35) if animation==FINISH else Vector3(.18,-.22,.22) if estoc else Vector3(.11,-.30,.19)
 if animation==STAGGER:free_hand_target=Vector3(-.087,-.27,.235)
 if estoc_evade:free_hand_target=Vector3(.24,-.19,-.12)
 var right=Pose.global_pose(rig,arms[1][2])
 if estoc_evade:
  keys=keys.map(func(key):return [key[0],key[1],key[2],right.origin+key[3],key[4],key[5]])
 var elbow_at_rest=[]
 for arm in arms:
  var shoulder=Pose.global_pose(rig,arm[0]).origin
  var elbow=Pose.global_pose(rig,arm[1]).origin
  var wrist=Pose.global_pose(rig,arm[2]).origin
  elbow_at_rest.append((elbow-shoulder).slide(shoulder.direction_to(wrist)).normalized())
 var blade_at_rest=(right.basis*axis).normalized()
 var times=keys.map(func(key):return key[0])
 for frame in range(1,ceili(duration*60)):times.append(frame/60.0)
 times.sort()
 var last=-1.0
 for time in times:
  if is_equal_approx(time,last):continue
  last=time
  var stance=sample(keys,time,right.origin,blade_at_rest,estoc)
  Pose.sample(idle,tracks,rig,0.0)
  for bone in fitted_ready:rig.set_bone_pose_rotation(bone,fitted_ready[bone])
  if time>0.0 and time<duration:
   var parent=Pose.global_pose(rig,rig.get_bone_parent(pelvis)).basis.inverse()
   rig.set_bone_pose_position(pelvis,rig.get_bone_pose_position(pelvis)+parent*stance[0])
   for index in legs.size():
    var foot=feet[index]
    var target: Transform3D=foot[0]
    if animation==EVADE and index==1:target.origin+=outside_step(time)
    if estoc_evade and index==1:target.origin+=estoc_evasion_step(time)
    if animation==STAGGER and index==1:target.origin+=recovery_step(time)
    if estoc and index==1:target.origin+=estoc_step(time,animation==ESTOC_CRITICAL)
    Pose.place_foot(rig,legs[index],target,foot[1],foot[2])
   Pose.turn(rig,chest,Basis.from_euler(stance[1]))
   var arm_weight=smoothstep(0,.17,time)*(1.0-smoothstep(duration-.18,duration,time))
   var left_elbow=elbow_at_rest[0].slerp(Vector3(.82,-.63,-.21).normalized(),arm_weight)
   var right_elbow=elbow_at_rest[1].slerp(Vector3(-.64,-.74,-.24).normalized(),arm_weight)
   var shoulder=Pose.global_pose(rig,arms[0][0]).origin
   var free_hand=shoulder+left_rest.lerp(free_hand_target,stance[4])
   Pose.place_chain(rig,arms[0],free_hand,left_elbow)
   var gesture=Vector3(-.48,.25,-.37)*stance[4] if animation==FINISH else Vector3.ZERO
   Pose.align(rig,arms[0][2],Basis.from_euler(gesture)*left.basis)
   if not estoc:
    Pose.place_chain(rig,arms[1],stance[2],right_elbow)
    Pose.align(rig,arms[1][2],Basis(Rotation.rotation_between(blade_at_rest,stance[3]))*right.basis)
  if estoc:
   clip.track_insert_key(arm_tracks[0],time,stance[5].x)
   clip.track_insert_key(arm_tracks[1],time,stance[5].y)
  for entry in tracks:
   var track=entry[1];var bone=entry[2]
   match entry[3]:
    Animation.TYPE_POSITION_3D:clip.position_track_insert_key(track,time,rig.get_bone_pose_position(bone))
    Animation.TYPE_ROTATION_3D:clip.rotation_track_insert_key(track,time,rig.get_bone_pose_rotation(bone))
    Animation.TYPE_SCALE_3D:clip.scale_track_insert_key(track,time,rig.get_bone_pose_scale(bone))
 for bone in rig.get_bone_count():rig.set_bone_pose(bone,original[bone])
 rig.force_update_all_bone_transforms()
 return clip

static func outside_step(time: float) -> Vector3:
 var outward=smoothstep(.032,.208,time)
 var inward=smoothstep(.39,.69,time)
 var lift=sin(PI*outward)+sin(PI*inward)
 return Vector3(-.24,0,-.107)*(outward-inward)+Vector3.UP*.096*lift

static func estoc_evasion_step(time: float) -> Vector3:
 var outward=smoothstep(.034,.204,time)
 var inward=smoothstep(.35,.66,time)
 var lift=sin(PI*outward)+sin(PI*inward)
 return Vector3(-.265,0,-.162)*(outward-inward)+Vector3.UP*.078*lift

static func recovery_step(time: float) -> Vector3:
 var retreat=smoothstep(.04,.245,time)
 var recover=smoothstep(.44,.75,time)
 var lift=sin(PI*retreat)+sin(PI*recover)
 return Vector3(-.20,0,-.32)*(retreat-recover)+Vector3.UP*.106*lift

static func estoc_step(time: float,critical: bool) -> Vector3:
 var advance=smoothstep(ESTOC_SET,.585,time)
 var return_step=smoothstep(.78,1.10,time)
 var lift=(sin(PI*advance)+sin(PI*return_step))*(.103 if critical else .077)
 return Vector3(-.025,0,.36 if critical else .26)*(advance-return_step)+Vector3.UP*lift

static func sample(keys: Array,time: float,ready: Vector3,blade: Vector3,estoc: bool) -> Array:
 for index in range(1,keys.size()):
  var a=keys[index-1];var b=keys[index]
  if time>b[0]:continue
  var weight=smoothstep(a[0],b[0],time)
  if estoc:return [a[1].lerp(b[1],weight),a[2].lerp(b[2],weight),ready,blade,lerpf(a[3],b[3],weight),a[4].lerp(b[4],weight)]
  var ready_a=a[4]==Vector3.ZERO
  var ready_b=b[4]==Vector3.ZERO
  var hand_a=ready if ready_a else a[3]
  var hand_b=ready if ready_b else b[3]
  var blade_a=blade if ready_a else a[4].normalized()
  var blade_b=blade if ready_b else b[4].normalized()
  return [a[1].lerp(b[1],weight),a[2].lerp(b[2],weight),hand_a.lerp(hand_b,weight),blade_a.slerp(blade_b,weight),lerpf(a[5],b[5],weight),Vector2.ZERO]
 return [Vector3.ZERO,Vector3.ZERO,ready,blade,0.0,Vector2.ZERO]
