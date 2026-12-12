extends SkeletonModifier3D
## Layer weight shifts and head movement over the fitted clips. The hips,
## feet and hands retain their source tracks. The upper body returns to the
## source pose at contact or release so weapon sockets and hit timing agree.
## All motion samples follow the clip cursor, including stride seeks and hit-stop.

const Pose=preload("res://scripts/skeletal_pose.gd")
const PROFILES={
 "Vanguard":{"ready":Vector3(.046,-.062,.035),"load":Vector3(.106,-.13,.083),"recover":Vector3(.12,.18,-.095)},
 "Duelist":{"ready":Vector3(.068,-.13,.048),"load":Vector3(.14,-.26,.13),"recover":Vector3(.15,.23,-.16)},
 "Knight":{"ready":Vector3(.031,.082,-.04),"load":Vector3(.066,-.11,-.084),"recover":Vector3(.074,.14,.08)},
 "Corsair":{"ready":Vector3(.082,-.09,.064),"load":Vector3(.17,-.19,.14),"recover":Vector3(.18,.26,-.18)},
 "Ranger":{"ready":Vector3(.050,-.15,.06),"load":Vector3(.058,-.12,-.11),"recover":Vector3(.067,.11,.055)},
 "Arcanist":{"ready":Vector3(-.04,.09,-.045),"load":Vector3(-.12,.14,-.11),"recover":Vector3(.055,-.12,.08)},
 "Warden":{"ready":Vector3(-.017,.068,-.03),"load":Vector3(-.078,.09,-.052),"recover":Vector3(.087,-.075,.062)},
 "Rider":{"ready":Vector3(.033,.045,-.025),"load":Vector3(.041,-.058,-.044),"recover":Vector3(.068,.068,.052)},
}
const PROMOTIONS={
 "standard_bearer":.92,"dawnblade":1.09,"sword_dancer":1.14,"oathkeeper":.91,
 "bastion":.82,"sentinel":.96,"stormbreaker":1.13,"trailguard":.93,
 "sharpshooter":.87,"pathfinder":1.05,"star_sage":1.12,"spellwarden":.86,
 "luminary":.88,"wayfarer":1.06,"outrider":1.09,"iron_lancer":.84,
}
## Commitment, shoulder bias, and breathing phase for each named fighter.
const IDENTITIES={
 "recruit_sable":Vector3(1.08,-.025,.015),"recruit_meret":Vector3(.90,.035,-.018),
 "recruit_jory":Vector3(1.12,.02,.025),"recruit_tem":Vector3(.92,-.04,.022),
 "recruit_linnet":Vector3(.83,.005,-.012),"recruit_arden":Vector3(1.10,-.02,.032),
 "lyra":Vector3(.94,.014,.21), "oren":Vector3(.76,.008,.69), "sera":Vector3(.92,-.028,1.35),
 "ivo":Vector3(.75,.019,2.14), "mara":Vector3(1.20,-.014,.54), "tarin":Vector3(1.02,.015,1.72),
 "nell":Vector3(1.05,.007,3.08), "bram":Vector3(1.08,-.013,3.46), "esme":Vector3(.81,.023,4.03),
 "rook":Vector3(1.00,-.006,2.63), "faye":Vector3(.88,.017,5.41), "cassian":Vector3(.83,-.011,4.81),
 "vela":Vector3(1.13,-.029,1.06), "dax":Vector3(1.18,.029,5.84), "una":Vector3(.91,.015,2.68),
 "silas":Vector3(.91,-.024,.89), "petra":Vector3(.96,.021,2.34), "ari":Vector3(.85,-.010,4.42),
 "noor":Vector3(1.06,-.008,3.72), "galen":Vector3(.68,-.004,5.18), "yuna":Vector3(1.16,.025,2.95),
 "hale":Vector3(1.06,.018,.43), "elian":Vector3(.80,-.022,4.63), "rhea":Vector3(1.05,-.016,3.45),
 "maelin":Vector3(.90,-.023,5.68), "tovin":Vector3(.98,.027,2.47),
 "voss":Vector3(1.07,.016,.64), "renn":Vector3(.83,-.008,1.30), "cale":Vector3(1.13,-.026,2.54),
 "ash":Vector3(1.14,.021,3.22), "orr":Vector3(1.18,-.018,3.89), "vale":Vector3(.95,-.014,4.19),
 "kest":Vector3(.79,.012,4.58), "mal":Vector3(1.06,-.021,5.21), "sen":Vector3(.86,.028,5.86),
 "flint":Vector3(1.16,-.012,1.10), "regent_guard":Vector3(.92,.005,1.84), "vael":Vector3(1.18,.025,2.92),
 "dame_vey":Vector3(.76,-.037,2.51),
 "edrin":Vector3(.91,.016,4.08),
 "noll":Vector3(.87,-.023,3.71),
 "pell":Vector3(.84,.026,1.43), "brann":Vector3(.80,-.016,3.89),
 "durn":Vector3(1.11,.033,.41), "fennel":Vector3(1.05,-.029,2.92), "barrow":Vector3(1.19,.019,4.76),
 "olt":Vector3(.79,.015,2.31), "linn":Vector3(1.14,-.018,3.27), "vey_herald":Vector3(.82,.02,5.73),
}

# Torso inclination, gaze and free-arm accents are in skeleton space. The
# key poses crest before contact so they leave the class weapon sockets intact.
const GESTURES={
 "voss":{"body":Vector3(.076,-.18,.064),"head":Vector3(.12,.10,-.028),"arm":Vector3(-.13,.14,.22),"wrist":Vector3(.09,-.18,.10),"peak":.52},
 "renn":{"body":Vector3(.12,.18,.05),"head":Vector3(-.07,.11,.06),"arm":Vector3(.16,-.02,.22),"wrist":Vector3.ZERO,"peak":.44},
 "cale":{"body":Vector3(.05,-.15,-.09),"head":Vector3(.09,.13,-.11),"arm":Vector3.ZERO,"wrist":Vector3.ZERO,"peak":.73},
 "ash":{"body":Vector3(.074,.14,-.08),"head":Vector3(-.09,.07,.045),"arm":Vector3(.27,-.18,.23),"wrist":Vector3(-.19,.28,.14),"peak":.61},
 "orr":{"body":Vector3(.19,-.09,.063),"head":Vector3(.09,.13,-.10),"arm":Vector3.ZERO,"wrist":Vector3.ZERO,"peak":.46},
 "vale":{"body":Vector3(.087,.15,-.085),"head":Vector3(.07,-.14,.05),"arm":Vector3(.15,.046,-.20),"wrist":Vector3(-.10,.15,.12),"peak":.69},
 "kest":{"body":Vector3(-.06,.12,-.091),"head":Vector3(.10,.09,-.06),"arm":Vector3(.21,-.07,.15),"wrist":Vector3.ZERO,"peak":.35},
 "mal":{"body":Vector3(.14,-.16,.04),"head":Vector3(-.11,.15,.075),"arm":Vector3(-.13,.05,-.19),"wrist":Vector3.ZERO,"peak":.58},
 "sen":{"body":Vector3(-.054,-.13,.095),"head":Vector3(.11,.23,-.08),"arm":Vector3(.33,.18,-.15),"wrist":Vector3(.24,-.18,.21),"peak":.78},
 "flint":{"body":Vector3(.18,.12,-.041),"head":Vector3(.12,-.11,.06),"arm":Vector3(-.13,.08,.27),"wrist":Vector3.ZERO,"peak":.40},
 "regent_guard":{"body":Vector3(-.085,.17,.067),"head":Vector3(.08,-.08,-.12),"arm":Vector3(.13,-.076,-.18),"wrist":Vector3.ZERO,"peak":.60},
 "vael":{"body":Vector3(.12,-.19,.052),"head":Vector3(-.095,.087,.11),"arm":Vector3(.38,-.19,.25),"wrist":Vector3(-.21,.17,-.28),"peak":.67},
 "noor":{"body":Vector3(.09,-.064,.052),"head":Vector3(.17,-.10,.035),"arm":Vector3(-.46,.24,-.31),"wrist":Vector3(.19,-.25,.15),"peak":.58},
 "recruit_sable":{"body":Vector3(.15,-.06,-.08),"head":Vector3(.08,.11,-.05),"arm":Vector3(-.12,.03,.19),"wrist":Vector3.ZERO,"peak":.30},
 "recruit_jory":{"body":Vector3(.13,.15,-.09),"head":Vector3(-.12,-.19,.06),"arm":Vector3.ZERO,"wrist":Vector3.ZERO,"peak":.42},
 "recruit_tem":{"body":Vector3(.045,-.18,.08),"head":Vector3(.09,.12,-.13),"arm":Vector3.ZERO,"wrist":Vector3.ZERO,"peak":.72},
 "recruit_arden":{"body":Vector3(.12,-.22,-.08),"head":Vector3(-.07,.14,.02),"arm":Vector3(.16,-.08,-.20),"wrist":Vector3.ZERO,"peak":.64},
 "recruit_meret":{"body":Vector3(.23,-.06,.045),"head":Vector3(.12,.04,-.04),"arm":Vector3(.34,-.09,.18),"wrist":Vector3(-.28,.15,.26),"peak":.35},
 "recruit_linnet":{"body":Vector3(-.08,.14,-.05),"head":Vector3(-.08,-.13,.09),"arm":Vector3(-.16,.32,.22),"wrist":Vector3(.26,-.34,-.10),"peak":.67},
}
var gesture: Dictionary
var noor_casting=false
var free_arm: int
var free_hand: int
var keeper_arm=[]
var keeper_guard_start=0.0
var player: AnimationPlayer
var profile: Dictionary
var style: Vector3
var chest: int
var neck: int
var mounted: bool
var authored_clips=[]
var authored=false
var phase="idle"
var start=0.0
var end=1.0
var backwards=false
var held_progress=0.0
var settling=false
var previous_body=Vector3.ZERO
var previous_head=Vector3.ZERO

func configure(rig: Skeleton3D,unit: Dictionary,id: String):
 gesture=GESTURES.get(id,{})
 noor_casting=id=="noor" and unit.get("weapon","")=="magic"
 if id=="noor" and not noor_casting:gesture={}
 free_arm=rig.find_bone("upperarm_l");free_hand=rig.find_bone("hand_l")
 keeper_arm.clear()
 if id=="loose_leaf_keeper":
  keeper_arm=[free_arm,rig.find_bone("lowerarm_l"),free_hand]
  if keeper_arm.has(-1):keeper_arm.clear()
 profile=PROFILES[unit.job]
 style=IDENTITIES.get(id,Vector3(.94,0,0))
 style.x*=PROMOTIONS.get(unit.get("promotion",""),1.0)
 mounted=unit.job=="Rider" and not unit.get("dismounted",false)
 chest=rig.find_bone("spine_02")
 neck=rig.find_bone("neck_01")

func enter(key: String,section: Dictionary,reverse: bool):
 if player!=null:
  var before=offsets(progress())
  previous_body=before[0]
  previous_head=before[1]
  if not keeper_arm.is_empty():keeper_guard_start=keeper_guard_weight(progress())
 phase=key
 authored=section.clip in authored_clips
 start=section.from
 end=section.to
 backwards=reverse
 held_progress=0.0
 settling=true

func progress() -> float:
 if player!=null and player.is_playing():
  var value=clampf(inverse_lerp(start,end,player.current_animation_position),0,1)
  held_progress=1.0-value if backwards else value
 return held_progress

func offsets(t: float) -> Array[Vector3]:
 var body=Vector3.ZERO
 var head=Vector3.ZERO
 var envelope=maxf(0.0,sin(t*PI))
 match phase:
  "idle","victory":
   var breathe=sin(t*TAU+style.z)
   body=profile.ready+Vector3(.017*breathe,.012*breathe,style.y)
   head=Vector3(-body.x*.48+.011*breathe,-body.y*.32,-body.z*.43)
  "advance":
   body=Vector3(.055+.020*sin(t*TAU+style.z),.019*sin(t*TAU),.042*sin(t*TAU))
   head=Vector3(-body.x*.63,0,-body.z*.67)
  "windup","throw_windup","cast_windup","critical_windup","critical_throw_windup":
   var commitment=smoothstep(.05,.76,t)*(.73+.18*envelope)
   if phase.begins_with("critical"):commitment*=1.18
   body=profile.load*commitment
   head=Vector3(-body.x*.39,-body.y*.50,-body.z*.60)
  "strike","throw","cast","critical_strike","critical_throw":
   var release=1.0-smoothstep(.04,.88,t)
   body=profile.load*release*.67
   head=Vector3(-body.x*.36,-body.y*.56,-body.z*.49)
  "recover","critical_recover","throw_recover","cast_recover","victory_flourish":
   var follow=pow(envelope,.90)*(1.19-.37*t)
   body=profile.recover*follow
   head=Vector3(-body.x*.55,-body.y*.68,-body.z*.50)
  "guard":
   body=Vector3(.069,.078,-.03)*envelope
   head=Vector3(.032,-.052,.02)*envelope
  "evade":
   body=Vector3(.079,-.10,.123)*envelope
   head=Vector3(-.021,.051,-.068)*envelope
  "hit","critical_hit":
   var recoil=sin(PI*pow(t,.57))
   var force=1.25 if phase=="critical_hit" else .78
   body=Vector3(-.13,.10,-.10)*recoil*force
   head=Vector3(-.09,-.035,.115)*recoil*force
  "down","revive":
   head=Vector3(.061,style.y,-.064)*envelope
 if mounted:body*=.38
 body*=style.x
 head*=style.x
 var blend=smoothstep(0.0,.22,t) if settling else 1.0
 return [previous_body.lerp(body,blend),previous_head.lerp(head,blend)]

func gesture_weight(t: float) -> float:
 if gesture.is_empty():return 0.0
 var peak: float=gesture.peak
 var shape=smoothstep(0.0,peak,t)*(1.0-smoothstep(peak,1.0,t))
 match phase:
  "windup","cast_windup","throw_windup","critical_windup","critical_throw_windup":return shape
  "strike","cast","throw","critical_strike","critical_throw":return shape*.35
  "recover","cast_recover","throw_recover","critical_recover":return -shape*.45
 return 0.0

func _process_modification():
 var rig=get_skeleton()
 if rig==null or chest<0 or neck<0 or player==null:return
 var time=progress()
 if time>=.22:settling=false
 if authored:return
 var motion=offsets(time)
 var weight=gesture_weight(time)
 if weight!=0:
  motion[0]+=gesture.body*weight
  motion[1]+=gesture.head*weight
 turn(rig,chest,motion[0])
 turn(rig,neck,motion[1])
 if weight!=0 and free_arm>=0 and free_hand>=0:
  turn(rig,free_arm,gesture.arm*weight)
  turn(rig,free_hand,gesture.wrist*weight)
 if not keeper_arm.is_empty():place_keeper_guard(rig,time)

func keeper_guard_weight(time: float) -> float:
 var weight=0.0
 match phase:
  "idle","guard":
   weight=.77
  "windup","critical_windup":
   weight=lerpf(.77,.93,smoothstep(.10,.80,time))
  "strike","critical_strike":
   weight=lerpf(.93,.58,smoothstep(.04,.95,time))
  "recover","critical_recover":
   weight=lerpf(.58,.77,smoothstep(0.0,.81,time))
  "down","revive":
   return 0.0
 return lerpf(keeper_guard_start,weight,smoothstep(0.0,.22,time)) if settling else weight

func place_keeper_guard(rig: Skeleton3D,time: float):
 var weight=keeper_guard_weight(time)
 if weight<=.0001:return
 var chest_position=Pose.global_pose(rig,chest).origin
 var hand=Pose.global_pose(rig,free_hand).origin
 var guard=chest_position+Vector3(.16,.206,.302)
 # Close the free elbow without changing the planted feet or the sword arm.
 Pose.place_chain(rig,keeper_arm,hand.lerp(guard,weight),Vector3(.94,-.44,.04))

func turn(rig: Skeleton3D,bone: int,angles: Vector3):
 var parent=rig.get_bone_global_pose(rig.get_bone_parent(bone)).basis.orthonormalized()
 var relative=parent.inverse()*Basis.from_euler(angles)*parent
 var original=rig.get_bone_pose_rotation(bone)
 rig.set_bone_pose_rotation(bone,(relative.get_rotation_quaternion()*original).normalized())
