extends RefCounted
## Tem gathers the bow low, settles before releasing, and holds the sightline
## while the arrow crosses the field. A planted duck keeps his bow low under
## a missed strike. On contact, he drops onto his rear leg and rolls the low bow
## out of his body's way. A critical hit forces a step back before he can
## draw his rear foot under him. After a decisive shot, he looks down
## the lane before settling. The fitted bow solver owns both hands.

const Pose=preload("res://scripts/skeletal_pose.gd")
const CLIP="TemSightedBow"
const CRITICAL="TemLowDraw"
const PINNING="TemPinsTheLane"
const EVADE="TemUnderTheShot"
const RECOIL="TemBowRecoil"
const STAGGER="TemCatchesHisStep"
const FINISH="TemWatchTheLane"
const NOCK="TemNock"
# Tem settles the string beside his jaw while sighting down the shaft.
const SIGHT_OFFSET=Vector3(0,.085,.020)
const SIGHT_ELBOW_TURN=2.15
const DRAWN=.67
const AIM=.82
const RELEASE=.99
const LOWER=1.48
const LOW=.19
const UPRIGHT=.44
const BRACE=.13
const REGUARD=.40
const STAGGER_CATCH=.26
const STAGGER_END=.76
const FINISH_DURATION=.60
const NOCK_DURATION=.68
const CONTROLS=["lift","draw","hand_draw","follow_through","cant"]
const TRACK_TYPES=[Animation.TYPE_POSITION_3D,Animation.TYPE_ROTATION_3D,Animation.TYPE_SCALE_3D]
const KEYS=[
 [0.0,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,0.0],
 [.17,Vector3(-.027,-.045,.022),Vector3(.046,-.10,-.057),Vector3(.02,.02,0),0.0],
 [.40,Vector3(-.042,-.060,.008),Vector3(.07,-.143,-.082),Vector3(.43,.43,0),0.0],
 [DRAWN,Vector3(-.035,-.038,-.024),Vector3(.035,-.16,-.048),Vector3(1,1,0),0.0],
 [AIM,Vector3(-.035,-.038,-.024),Vector3(.035,-.16,-.048),Vector3(1,1,0),0.0],
 [.86,Vector3(-.036,-.035,-.021),Vector3(.033,-.153,-.04),Vector3(.80,1,.25),0.0],
 [.94,Vector3(-.044,-.030,-.030),Vector3(.024,-.207,-.052),Vector3(0,1,1),0.0],
 [RELEASE,Vector3(-.044,-.030,-.030),Vector3(.024,-.207,-.052),Vector3(0,1,1),0.0],
 [1.10,Vector3(-.035,-.021,-.023),Vector3(.018,-.139,-.034),Vector3(0,.77,.68),0.0],
 [1.31,Vector3(-.010,-.013,-.007),Vector3(.018,-.048,-.014),Vector3(0,.15,.15),0.0],
 [LOWER,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,0.0],
]
const CRITICAL_KEYS=[
 [0.0,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,0.0],
 [.16,Vector3(-.049,-.105,-.062),Vector3(.10,-.25,-.11),Vector3(.01,.01,0),-.22],
 [.34,Vector3(-.064,-.167,-.055),Vector3(.15,-.28,-.14),Vector3(.26,.26,0),-.30],
 [.50,Vector3(-.055,-.158,-.025),Vector3(.17,-.23,-.11),Vector3(.68,.68,0),-.14],
 [DRAWN,Vector3(-.044,-.138,.005),Vector3(.15,-.20,-.07),Vector3(1,1,0),0.0],
 [AIM,Vector3(-.044,-.138,.005),Vector3(.15,-.20,-.07),Vector3(1,1,0),0.0],
 [.86,Vector3(-.038,-.140,.013),Vector3(.17,-.19,-.059),Vector3(.76,1,.34),.02],
 [.94,Vector3(-.027,-.142,.032),Vector3(.16,-.248,-.061),Vector3(0,1,1),.07],
 [RELEASE,Vector3(-.027,-.142,.032),Vector3(.16,-.248,-.061),Vector3(0,1,1),.07],
 [1.12,Vector3(-.018,-.118,.027),Vector3(.12,-.173,-.04),Vector3(0,.8,.72),.07],
 [1.35,Vector3(-.012,-.038,.011),Vector3(.047,-.052,-.017),Vector3(0,.19,.15),.015],
 [LOWER,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,0.0],
]
const PINNING_KEYS=[
 [0.0,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,0.0],
 [.16,Vector3(-.018,-.044,-.050),Vector3(.025,-.12,-.090),Vector3(.02,.02,0),.41],
 [.35,Vector3(-.056,-.105,-.095),Vector3(.11,-.22,-.14),Vector3(.33,.33,0),.56],
 [.52,Vector3(-.068,-.112,-.066),Vector3(.15,-.17,-.11),Vector3(.76,.76,0),.34],
 [DRAWN,Vector3(-.056,-.090,.012),Vector3(.085,-.085,-.11),Vector3(1,1,0),.19],
 [AIM,Vector3(-.056,-.090,.012),Vector3(.085,-.085,-.11),Vector3(1,1,0),.19],
 [.86,Vector3(-.053,-.086,.024),Vector3(.10,-.071,-.09),Vector3(.79,1,.32),.23],
 [.94,Vector3(-.044,-.077,.045),Vector3(.13,-.12,-.055),Vector3(0,1,1),.29],
 [RELEASE,Vector3(-.044,-.077,.045),Vector3(.13,-.12,-.055),Vector3(0,1,1),.29],
 [1.12,Vector3(-.037,-.046,.031),Vector3(.08,-.088,-.037),Vector3(0,.70,.63),.33],
 [1.32,Vector3(-.012,-.018,.005),Vector3(.036,-.035,-.013),Vector3(0,.12,.12),.14],
 [LOWER,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,0.0],
]
const EVADE_KEYS=[
 [0.0,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,0.0],
 [.047,Vector3(-.018,-.042,-.012),Vector3(.06,-.005,.037),Vector3.ZERO,0.0],
 [.123,Vector3(-.110,-.234,-.037),Vector3(.32,-.10,.187),Vector3.ZERO,0.0],
 [LOW,Vector3(-.135,-.305,-.039),Vector3(.47,-.15,.23),Vector3.ZERO,0.0],
 [.26,Vector3(-.128,-.289,-.027),Vector3(.407,-.125,.21),Vector3.ZERO,0.0],
 [.36,Vector3(-.045,-.110,-.011),Vector3(.13,-.053,.09),Vector3.ZERO,0.0],
 [UPRIGHT,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,0.0],
]
const RECOIL_KEYS=[
 [0.0,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,0.0],
 [.04,Vector3(.011,-.025,-.042),Vector3(-.12,-.10,.048),Vector3.ZERO,-.15],
 [.095,Vector3(.029,-.087,-.104),Vector3(-.246,-.26,.125),Vector3.ZERO,-.46],
 [BRACE,Vector3(.039,-.108,-.118),Vector3(-.235,-.30,.174),Vector3.ZERO,-.52],
 [.21,Vector3(.026,-.088,-.088),Vector3(-.11,-.21,.16),Vector3.ZERO,-.39],
 [.30,Vector3(.011,-.038,-.033),Vector3(.045,-.067,.065),Vector3.ZERO,-.14],
 [REGUARD,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,0.0],
]
const STAGGER_KEYS=[
 [0.0,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,0.0],
 [.054,Vector3(.024,-.044,-.073),Vector3(-.22,-.14,.092),Vector3.ZERO,-.23],
 [.132,Vector3(.068,-.124,-.159),Vector3(-.326,-.33,.236),Vector3.ZERO,-.62],
 [STAGGER_CATCH,Vector3(.074,-.219,-.222),Vector3(.202,-.40,.286),Vector3.ZERO,-.81],
 [.36,Vector3(.062,-.192,-.195),Vector3(.28,-.36,.221),Vector3.ZERO,-.74],
 [.49,Vector3(.027,-.122,-.106),Vector3(.235,-.203,.116),Vector3.ZERO,-.46],
 [.62,Vector3(.009,-.045,-.027),Vector3(.10,-.044,.053),Vector3.ZERO,-.18],
 [STAGGER_END,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,0.0],
]
const FINISH_KEYS=[
 [0.0,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,0.0],
 [.10,Vector3(-.022,-.025,-.020),Vector3(.071,-.079,.052),Vector3.ZERO,.18],
 [.27,Vector3(-.066,-.068,-.058),Vector3(.118,-.253,.133),Vector3.ZERO,.72],
 [.41,Vector3(-.060,-.058,-.042),Vector3(.044,-.318,.117),Vector3.ZERO,.60],
 [.52,Vector3(-.028,-.027,-.019),Vector3(.02,-.132,.055),Vector3.ZERO,.29],
 [FINISH_DURATION,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,0.0],
]
const NOCK_KEYS=[
 [0.0,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,0.0],
 [.18,Vector3(.016,-.017,-.024),Vector3(-.07,-.12,.06),Vector3.ZERO,.12],
 [.35,Vector3(.030,-.027,-.034),Vector3(-.08,-.23,.093),Vector3.ZERO,.22],
 [.51,Vector3(.021,-.024,-.020),Vector3(-.027,-.15,.057),Vector3.ZERO,.13],
 [.60,Vector3(.006,-.012,.004),Vector3(.046,-.042,.027),Vector3.ZERO,.05],
 [NOCK_DURATION,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,0.0],
]

static func poses(pinning=false) -> Dictionary:
 var strike={"clip":CLIP,"from":AIM,"to":RELEASE}
 var sections={"windup":{"clip":CLIP,"from":0.0,"to":AIM,"duration":.49},
  "critical_windup":{"clip":CRITICAL,"from":0.0,"to":AIM,"duration":.62},
  "strike":strike,"critical_strike":{"clip":CRITICAL,"from":AIM,"to":RELEASE},
  "recover":{"clip":CLIP,"from":RELEASE,"to":LOWER,"duration":.26},
  "critical_recover":{"clip":CRITICAL,"from":RELEASE,"to":LOWER,"duration":.32},
  "nock":{"clip":NOCK,"from":0.0,"to":NOCK_DURATION,"duration":NOCK_DURATION},
  "evade":{"clip":EVADE,"from":0.0,"to":LOW},
  "evade_recover":{"clip":EVADE,"from":LOW,"to":UPRIGHT,"duration":.21},
  "braced_hit":{"clip":RECOIL,"from":0.0,"to":BRACE,"duration":.15},
  "hit_recover":{"clip":RECOIL,"from":BRACE,"to":REGUARD,"duration":.22},
  "critical_stagger":{"clip":STAGGER,"from":0.0,"to":STAGGER_CATCH,"duration":STAGGER_CATCH,"camera":"bow_recoil"},
  "critical_hit_recover":{"clip":STAGGER,"from":STAGGER_CATCH,"to":STAGGER_END,"duration":STAGGER_END-STAGGER_CATCH},
  "victory_flourish":{"clip":FINISH,"from":0.0,"to":FINISH_DURATION,"duration":FINISH_DURATION,"camera":"bow_finish"}}
 if pinning:
  sections.pin_windup={"clip":PINNING,"from":0.0,"to":AIM,"duration":.64}
  sections.pin_strike={"clip":PINNING,"from":AIM,"to":RELEASE,"duration":.15}
  sections.pin_recover={"clip":PINNING,"from":RELEASE,"to":LOWER,"duration":.29}
 return sections

static func configure(player: AnimationPlayer,rig: Skeleton3D,pinning=false) -> String:
 var source=player.get_animation("BowDraw")
 var pelvis=rig.find_bone("pelvis")
 var chest=rig.find_bone("spine_02")
 var legs=[]
 for side in ["l","r"]:
  legs.append(["thigh","calf","foot","ball"].map(func(joint):return rig.find_bone(joint+"_"+side)))
 if source==null or pelvis<0 or chest<0 or legs.any(func(leg):return leg.has(-1)):
  return "Tem’s sighted draw needs the fitted Ranger armature."
 var library=player.get_animation_library("")
 var forms=[[CLIP,KEYS,DRAWN],[CRITICAL,CRITICAL_KEYS,.55],[EVADE,EVADE_KEYS,0.0],[RECOIL,RECOIL_KEYS,0.0],[STAGGER,STAGGER_KEYS,0.0],[FINISH,FINISH_KEYS,0.0],[NOCK,NOCK_KEYS,0.0]]
 if pinning:forms.append([PINNING,PINNING_KEYS,DRAWN])
 for form in forms:
  var clip=bake(source,rig,pelvis,chest,legs,form[1],form[2],form[0])
  if library.add_animation(form[0],clip)!=OK:return "Could not install Tem’s bow clip: "+form[0]
 return ""

static func bake(source: Animation,rig: Skeleton3D,pelvis: int,chest: int,legs: Array,keys: Array,raise_time: float,clip_name: String) -> Animation:
 var step_back=clip_name==STAGGER
 var nock=clip_name==NOCK
 var original=[]
 for bone in rig.get_bone_count():original.append(rig.get_bone_pose(bone))
 var clip=Animation.new();clip.length=keys.back()[0]
 var tracks=[]
 var fingers=[]
 for index in source.get_track_count():
  var type=source.track_get_type(index)
  if type not in TRACK_TYPES:continue
  var path=source.track_get_path(index)
  var bone=rig.find_bone(path.get_concatenated_subnames())
  if bone<0:continue
  var track=clip.add_track(type);clip.track_set_path(track,path)
  var entry=[index,track,bone,type]
  tracks.append(entry)
  var name_value=rig.get_bone_name(bone)
  if type==Animation.TYPE_ROTATION_3D and name_value.ends_with("_l") and name_value.get_slice("_",0) in ["thumb","index","middle","ring","pinky"]:
   fingers.append(entry)
 Pose.sample(source,tracks,rig,0)
 var feet=[]
 for leg in legs:
  var hip=Pose.global_pose(rig,leg[0]).origin
  var knee=Pose.global_pose(rig,leg[1]).origin
  var foot=Pose.global_pose(rig,leg[2])
  feet.append([foot,rig.get_bone_pose_rotation(leg[3]),(knee-hip).slide(hip.direction_to(foot.origin)).normalized()])
 var rear=0 if feet[0][0].origin.z<feet[1][0].origin.z else 1
 var side=signf(feet[rear][0].origin.x-Pose.global_pose(rig,pelvis).origin.x)
 var free_arm=rig.find_bone("upperarm_l") if step_back else -1
 var controls=[]
 for channel in CONTROLS:
  var track=clip.add_track(Animation.TYPE_VALUE)
  clip.track_set_path(track,NodePath("Armature/Skeleton3D/WeaponHand/Bow:"+channel))
  controls.append(track)
 if nock:
  var track=clip.add_track(Animation.TYPE_VALUE)
  clip.track_set_path(track,NodePath("Armature/Skeleton3D/WeaponHand/Bow:nock_progress"))
  clip.track_insert_key(track,0,0.0);clip.track_insert_key(track,clip.length,1.0)
 var times=keys.map(func(key):return key[0])
 for frame in range(1,ceili(clip.length*60)):times.append(frame/60.0)
 times.sort()
 var last=-1.0
 for time in times:
  if is_equal_approx(time,last):continue
  last=time
  var stance=sample(keys,time)
  Pose.sample(source,tracks,rig,0)
  if stance[0]!=Vector3.ZERO:
   var parent=Pose.global_pose(rig,rig.get_bone_parent(pelvis)).basis
   rig.set_bone_pose_position(pelvis,rig.get_bone_pose_position(pelvis)+parent.inverse()*stance[0])
   for index in legs.size():
    var foot=feet[index]
    var target: Transform3D=foot[0]
    if step_back and index==rear:target.origin+=catch_step(time,side)
    Pose.place_foot(rig,legs[index],target,foot[1],foot[2])
   Pose.turn(rig,chest,Basis.from_euler(stance[1]))
   if free_arm>=0:
    var balance=smoothstep(.037,.21,time)*(1.0-smoothstep(.34,.67,time))
    Pose.turn(rig,free_arm,Basis.from_euler(Vector3(-.24,.28,.25)*balance))
  var form:Vector3=stance[2]
  var lift=smoothstep(0.0,raise_time,time)*(1.0-smoothstep(RELEASE,LOWER,time)) if raise_time>0.0 else 0.0
  var pinch=smoothstep(.10,.18,time)*(1.0-smoothstep(.56,.66,time))
  Pose.sample(source,fingers,rig,pinch if nock else form.y*(1.0-form.z))
  for entry in tracks:
   var track=entry[1];var bone=entry[2]
   match entry[3]:
    Animation.TYPE_POSITION_3D:clip.position_track_insert_key(track,time,rig.get_bone_pose_position(bone))
    Animation.TYPE_ROTATION_3D:clip.rotation_track_insert_key(track,time,rig.get_bone_pose_rotation(bone))
    Animation.TYPE_SCALE_3D:clip.scale_track_insert_key(track,time,rig.get_bone_pose_scale(bone))
  clip.track_insert_key(controls[0],time,lift)
  for index in 3:clip.track_insert_key(controls[index+1],time,form[index])
  clip.track_insert_key(controls[4],time,stance[3])
 for bone in rig.get_bone_count():rig.set_bone_pose(bone,original[bone])
 rig.force_update_all_bone_transforms()
 return clip

static func catch_step(time: float,side: float) -> Vector3:
 var outward=smoothstep(.050,.240,time)
 var inward=smoothstep(.409,.695,time)
 var lift=.086*sin(PI*outward)+.069*sin(PI*inward)
 return Vector3(side*.079,0,-.31)*(outward-inward)+Vector3.UP*lift

static func sample(keys: Array,time: float) -> Array:
 for index in range(1,keys.size()):
  var a=keys[index-1];var b=keys[index]
  if time>b[0]:continue
  var progress=smoothstep(a[0],b[0],time)
  return [a[1].lerp(b[1],progress),a[2].lerp(b[2],progress),a[3].lerp(b[3],progress),lerpf(a[4],b[4],progress)]
 return [Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,0.0]
