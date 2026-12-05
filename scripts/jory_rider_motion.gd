extends RefCounted
## Jory gathers the horse under him before a thrust or throw. The mounted
## rig keeps the seat, hooves and rein hand attached through the weight shift.
## On a miss he folds low over the saddle and comes back up ready to counter.
## A landed blow sends his weight back and turns his weapon out from the horse.
## A critical hit makes the horse take a short step back on one forehoof.

const Hand=preload("res://scripts/authored_hand_pose.gd")
const APPROACH="JoryGatheredTrot"
const THRUST="JoryMountedThrust"
const CHARGE_APPROACH="JoryLowInTheSaddle"
const CHARGE="JoryMillRoadCharge"
const CRITICAL="JoryCouchedLance"
const THROW="JoryMountedThrow"
const CRITICAL_THROW="JorySaddleDraw"
const EVADE="JorySaddleDuck"
const RECOIL="JorySaddleRecoil"
const STAGGER="JoryCatchesTheReins"
const FINISH="JorySettleTheReins"
const SET=.36
const CONTACT=.52
const BALANCE=.89
const CHARGE_SET=.24
const CHARGE_CONTACT=.39
const CHARGE_BALANCE=.74
const CRITICAL_SET=.51
const CRITICAL_CONTACT=.69
const CRITICAL_BALANCE=1.16
const THROW_SET=.43
const RELEASE=.59
const RESEAT=.97
const CRITICAL_THROW_SET=.56
const CRITICAL_RELEASE=.74
const CRITICAL_FOLLOW=.88
const CRITICAL_RESEAT=1.18
const LOW=.19
const UPRIGHT=.58
const BRACE=.145
const REGUARD=.46
const CATCH=.27
const SETTLE=.76
const CHEST=NodePath("Armature/Skeleton3D:spine_02")
const GRIP="Armature/Skeleton3D/WeaponHand/Grip:"
const TRAVEL_LEAN=Vector3(.122,.048,-.062)
const CHARGE_LEAN=Vector3(.205,.018,-.054)
const CHARGE_CARRY=Vector3(.28,0,0)
const KEYS=[
 [0.0,Vector3.ZERO,TRAVEL_LEAN,Vector2.ZERO],
 [.08,Vector3.ZERO,Vector3(.095,-.028,-.018),Vector2(.16,0)],
 [.22,Vector3(-.077,-.060,-.030),Vector3(.088,-.147,.068),Vector2(.76,0)],
 [SET,Vector3(-.107,-.080,-.068),Vector3(.11,-.226,.09),Vector2(1,0)],
 [CONTACT,Vector3(-.053,-.068,-.096),Vector3(.158,.065,-.069),Vector2(1,1)],
 [.65,Vector3(-.026,-.045,-.050),Vector3(.094,.10,-.052),Vector2(.64,.82)],
 [BALANCE,Vector3.ZERO,Vector3.ZERO,Vector2.ZERO],
]
const CHARGE_KEYS=[
 [0.0,Vector3.ZERO,CHARGE_LEAN,CHARGE_CARRY],
 [.09,Vector3(.015,-.036,-.044),Vector3(.195,-.066,-.043),Vector3(.56,0,.24)],
 [CHARGE_SET,Vector3(-.067,-.094,-.081),Vector3(.265,-.144,-.055),Vector3(1,0,.72)],
 [CHARGE_CONTACT,Vector3(.038,-.089,-.108),Vector3(.322,.081,-.098),Vector3(1,1,0)],
 [.52,Vector3(.035,-.058,-.043),Vector3(.214,.096,-.062),Vector3(.81,.77,0)],
 [CHARGE_BALANCE,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO],
]
const CRITICAL_KEYS=[
 [0.0,Vector3.ZERO,TRAVEL_LEAN,Vector3.ZERO],
 [.14,Vector3(.041,-.032,-.046),Vector3(-.032,-.065,.027),Vector3(.15,0,.06)],
 [.34,Vector3(-.119,-.092,-.091),Vector3(.143,-.245,.133),Vector3(.81,0,.73)],
 [CRITICAL_SET,Vector3(-.194,-.124,-.108),Vector3(.226,-.316,.152),Vector3(1,0,1)],
 [CRITICAL_CONTACT,Vector3(-.143,-.099,.018),Vector3(.295,.108,-.102),Vector3(1,1,0)],
 [.80,Vector3(-.094,-.084,.016),Vector3(.215,.126,-.092),Vector3(.88,.83,0)],
 [.99,Vector3(-.030,-.035,-.022),Vector3(.069,.054,-.033),Vector3(.37,.27,0)],
 [CRITICAL_BALANCE,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO],
]
const THROW_KEYS=[
 [0.0,Vector3.ZERO,Vector3.ZERO,Vector2.ZERO],
 [.16,Vector3(.027,-.026,.022),Vector3(-.038,-.11,.065),Vector2(.42,0)],
 [THROW_SET,Vector3(.078,-.052,.066),Vector3(-.097,-.225,.115),Vector2(1,0)],
 [RELEASE,Vector3(-.088,-.073,-.051),Vector3(.275,.25,-.10),Vector2(1,1)],
 [.73,Vector3(-.059,-.049,-.043),Vector3(.165,.13,-.08),Vector2(.82,.72)],
 [RESEAT,Vector3.ZERO,Vector3.ZERO,Vector2.ZERO],
]
const CRITICAL_THROW_KEYS=[
 [0.0,Vector3.ZERO,Vector3.ZERO,Vector2.ZERO],
 [.14,Vector3(-.026,-.047,-.022),Vector3(.132,-.032,.048),Vector2(.26,0)],
 [.34,Vector3(.082,-.074,.082),Vector3(-.123,-.224,.131),Vector2(.84,0)],
 [.46,Vector3(.134,-.106,.123),Vector3(-.202,-.299,.153),Vector2(1,0)],
 [CRITICAL_THROW_SET,Vector3(.145,-.115,.141),Vector3(-.238,-.335,.164),Vector2(1,0)],
 [.651,Vector3(.008,-.121,.017),Vector3(.113,.045,.044),Vector2(1,.53)],
 [CRITICAL_RELEASE,Vector3(-.151,-.119,-.097),Vector3(.371,.29,-.138),Vector2(1,1)],
 [CRITICAL_FOLLOW,Vector3(-.087,-.082,-.058),Vector3(.258,.184,-.115),Vector2(.87,.91)],
 [CRITICAL_RESEAT,Vector3.ZERO,Vector3.ZERO,Vector2.ZERO],
]
const EVADE_KEYS=[
 [0.0,Vector3.ZERO,Vector3.ZERO,Vector2.ZERO],
 [.045,Vector3(.015,-.020,-.011),Vector3(.10,.038,.046),Vector2.ZERO],
 [.12,Vector3(.067,-.088,-.063),Vector3(.49,.14,.19),Vector2.ZERO],
 [LOW,Vector3(.095,-.124,-.081),Vector3(.74,.215,.26),Vector2.ZERO],
 [.29,Vector3(.087,-.109,-.070),Vector3(.66,.178,.22),Vector2.ZERO],
 [.46,Vector3(.040,-.048,-.030),Vector3(.25,.087,.090),Vector2.ZERO],
 [UPRIGHT,Vector3.ZERO,Vector3.ZERO,Vector2.ZERO],
]
const RECOIL_KEYS=[
 [0.0,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO],
 [.035,Vector3(-.032,-.022,.017),Vector3(-.12,-.03,-.042),Vector3(.18,0,0)],
 [.094,Vector3(-.122,-.072,.062),Vector3(-.37,-.19,-.144),Vector3(.85,0,0)],
 [BRACE,Vector3(-.156,-.091,.081),Vector3(-.424,-.263,-.169),Vector3(1,0,0)],
 [.226,Vector3(-.115,-.078,.067),Vector3(-.301,-.207,-.132),Vector3(.77,0,0)],
 [.348,Vector3(-.033,-.032,.022),Vector3(-.069,-.087,-.045),Vector3(.28,0,0)],
 [REGUARD,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO],
]
const STAGGER_KEYS=[
 [0.0,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,Vector2.ZERO],
 [.065,Vector3(-.021,-.041,.028),Vector3(-.228,-.085,-.09),Vector3(.41,0,0),Vector2.ZERO],
 [.15,Vector3(.076,-.111,.094),Vector3(-.483,-.20,-.248),Vector3(.89,0,0),Vector2(.061,.136)],
 [CATCH,Vector3(.124,-.145,.153),Vector3(-.57,-.283,-.286),Vector3(1,0,0),Vector2(.205,0)],
 [.36,Vector3(.087,-.119,.127),Vector3(-.393,-.192,-.224),Vector3(.87,0,0),Vector2(.205,0)],
 [.49,Vector3(.033,-.083,.080),Vector3(-.182,-.094,-.105),Vector3(.56,0,0),Vector2(.116,.109)],
 [.61,Vector3(-.029,-.042,.027),Vector3(.067,.027,.023),Vector3(.23,0,0),Vector2.ZERO],
 [SETTLE,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,Vector2.ZERO],
]
const FINISH_KEYS=[
 [0.0,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO],
 [.08,Vector3(.018,-.030,.021),Vector3(-.053,-.042,-.017),Vector3(.22,0,0)],
 [.23,Vector3(.063,-.047,.044),Vector3(-.151,-.141,-.078),Vector3(1,0,0)],
 [.33,Vector3(.036,-.028,.028),Vector3(-.11,-.114,-.049),Vector3(.81,0,0)],
 [.56,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO],
]

static func poses(javelin: bool) -> Dictionary:
 var hit={"clip":THRUST,"from":SET,"to":CONTACT}
 var result={"advance":{"clip":APPROACH},
  "charge_advance":{"clip":CHARGE_APPROACH,"grip_pose":"advance"},
  "windup":{"clip":THRUST,"from":0.0,"to":SET,"duration":.38},
  "charge_windup":{"clip":CHARGE,"from":0.0,"to":CHARGE_SET,"duration":CHARGE_SET,"grip_pose":"windup"},
  "charge_strike":{"clip":CHARGE,"from":CHARGE_SET,"to":CHARGE_CONTACT,"duration":.15,"grip_pose":"strike"},
  "charge_recover":{"clip":CHARGE,"from":CHARGE_CONTACT,"to":CHARGE_BALANCE,"duration":.35,"grip_pose":"recover"},
  "critical_windup":{"clip":CRITICAL,"from":0.0,"to":CRITICAL_SET,"duration":.62},
  "critical_strike":{"clip":CRITICAL,"from":CRITICAL_SET,"to":CRITICAL_CONTACT},
  "critical_recover":{"clip":CRITICAL,"from":CRITICAL_CONTACT,"to":CRITICAL_BALANCE,"duration":.43},
  "strike":hit,
  "recover":{"clip":THRUST,"from":CONTACT,"to":BALANCE,"duration":.28},
  "evade":{"clip":EVADE,"from":0.0,"to":LOW},
  "evade_recover":{"clip":EVADE,"from":LOW,"to":UPRIGHT,"duration":.29},
  "braced_hit":{"clip":RECOIL,"from":0.0,"to":BRACE,"duration":.16},
  "hit_recover":{"clip":RECOIL,"from":BRACE,"to":REGUARD,"duration":.27},
  "critical_stagger":{"clip":STAGGER,"from":0.0,"to":CATCH,"duration":CATCH,"camera":"mounted_recoil"},
  "critical_hit_recover":{"clip":STAGGER,"from":CATCH,"to":SETTLE,"duration":SETTLE-CATCH},
  "victory_flourish":{"clip":FINISH,"from":0.0,"to":FINISH_KEYS.back()[0],"duration":.46,"camera":"seated_finish"}}
 if javelin:
  result.throw_windup={"clip":THROW,"from":0.0,"to":THROW_SET,"duration":.43}
  result.critical_throw_windup={"clip":CRITICAL_THROW,"from":0.0,"to":CRITICAL_THROW_SET,"duration":.60}
  result.throw={"clip":THROW,"from":THROW_SET,"to":RELEASE}
  result.critical_throw={"clip":CRITICAL_THROW,"from":CRITICAL_THROW_SET,"to":CRITICAL_RELEASE,"duration":.18}
  result.throw_recover={"clip":THROW,"from":RELEASE,"to":RESEAT,"duration":.31}
  result.critical_throw_recover={"clip":CRITICAL_THROW,"from":CRITICAL_RELEASE,"to":CRITICAL_RESEAT,"duration":.43}
 return result

static func configure(player: AnimationPlayer,rig: Skeleton3D,javelin: bool) -> String:
 var source=player.get_animation("LanceIdle")
 if source==null or source.find_track(CHEST,Animation.TYPE_ROTATION_3D)<0:
  return "Jory’s seated strike needs the fitted Rider idle."
 var moving=source.duplicate(true)
 var original=source.find_track(CHEST,Animation.TYPE_ROTATION_3D)
 var steady=moving.find_track(CHEST,Animation.TYPE_ROTATION_3D)
 for index in moving.track_get_key_count(steady):
  moving.track_set_key_value(steady,index,Basis.from_euler(TRAVEL_LEAN).get_rotation_quaternion()*source.track_get_key_value(original,index))
 var library=player.get_animation_library("")
 var thrust=seated_clip(source,original,KEYS,["lift","thrust"])
 if library.add_animation(APPROACH,moving)!=OK or library.add_animation(THRUST,thrust)!=OK:
  return "Could not install Jory’s mounted lance motion."
 var run=seated_clip(source,original,[
  [0.0,Vector3.ZERO,CHARGE_LEAN,CHARGE_CARRY],
  [.30,Vector3.ZERO,Vector3(.239,.001,-.045),CHARGE_CARRY],
  [.60,Vector3.ZERO,CHARGE_LEAN,CHARGE_CARRY],
 ],["lift","thrust","couch"])
 if library.add_animation(CHARGE_APPROACH,run)!=OK:return "Could not install Jory’s low saddle approach."
 if library.add_animation(CHARGE,seated_clip(source,original,CHARGE_KEYS,["lift","thrust","couch"]))!=OK:
  return "Could not install Jory’s charge."
 var couched=seated_clip(source,original,CRITICAL_KEYS,["lift","thrust","couch"])
 if library.add_animation(CRITICAL,couched)!=OK:return "Could not install Jory’s couched lance."
 var duck=seated_clip(source,original,EVADE_KEYS,["lift","thrust"])
 if library.add_animation(EVADE,duck)!=OK:return "Could not install Jory’s saddle duck."
 var recoil=seated_clip(source,original,RECOIL_KEYS,["recoil","lift","thrust"])
 if library.add_animation(RECOIL,recoil)!=OK:return "Could not install Jory’s seated recoil."
 var stagger=seated_clip(source,original,STAGGER_KEYS,["recoil","lift","thrust"])
 if library.add_animation(STAGGER,stagger)!=OK:return "Could not install Jory’s mounted critical recovery."
 var finish=seated_clip(source,original,FINISH_KEYS,["rider_finish"])
 if library.add_animation(FINISH,finish)!=OK:return "Could not install Jory’s seated finish."
 if javelin:
  var thrown=seated_clip(source,original,THROW_KEYS,["throw_raise","throw_push"])
  open_hand(thrown,rig,RELEASE,.73)
  if library.add_animation(THROW,thrown)!=OK:return "Could not install Jory’s mounted javelin motion."
  var saddle_draw=seated_clip(source,original,CRITICAL_THROW_KEYS,["throw_raise","throw_push"])
  open_hand(saddle_draw,rig,CRITICAL_RELEASE,CRITICAL_FOLLOW)
  if library.add_animation(CRITICAL_THROW,saddle_draw)!=OK:return "Could not install Jory’s critical javelin motion."
  rig.get_node("WeaponHand/Grip").hold_spent_javelin=true
 return ""

static func seated_clip(source: Animation,original: int,keys: Array,channels: Array) -> Animation:
 var clip=source.duplicate(true)
 clip.length=keys.back()[0]
 clip.remove_track(clip.find_track(CHEST,Animation.TYPE_ROTATION_3D))
 var chest=clip.add_track(Animation.TYPE_ROTATION_3D)
 clip.track_set_path(chest,CHEST)
 var brace=clip.add_track(Animation.TYPE_VALUE)
 clip.track_set_path(brace,NodePath("../Mount:brace"))
 var hoof=-1
 if keys[0].size()>4:
  hoof=clip.add_track(Animation.TYPE_VALUE)
  clip.track_set_path(hoof,NodePath("../Mount:forehoof_step"))
 var controls=[]
 for channel in channels:
  var track=clip.add_track(Animation.TYPE_VALUE)
  clip.track_set_path(track,NodePath(GRIP+channel))
  controls.append(track)
 var times=keys.map(func(key):return key[0])
 for frame in range(1,ceili(clip.length*60.0)):times.append(frame/60.0)
 times.sort()
 var last=-1.0
 for time in times:
  if is_equal_approx(time,last):continue
  last=time
  var stance=sample(keys,time)
  clip.rotation_track_insert_key(chest,time,Basis.from_euler(stance[1]).get_rotation_quaternion()*source.rotation_track_interpolate(original,time))
  clip.track_insert_key(brace,time,stance[0])
  if hoof>=0:clip.track_insert_key(hoof,time,stance[3])
  for index in controls.size():clip.track_insert_key(controls[index],time,stance[2][index])
 return clip

static func open_hand(clip: Animation,rig: Skeleton3D,release: float,follow: float):
 for joint in Hand.names():
  var track=clip.find_track(NodePath("Armature/Skeleton3D:"+joint),Animation.TYPE_ROTATION_3D)
  var closed=clip.rotation_track_interpolate(track,0.0)
  var loose=rig.get_bone_rest(rig.find_bone(joint)).basis.get_rotation_quaternion()
  clip.rotation_track_insert_key(track,release-.042,closed)
  clip.rotation_track_insert_key(track,release,loose)
  clip.rotation_track_insert_key(track,follow,loose)
  clip.rotation_track_insert_key(track,clip.length,closed)

static func sample(keys: Array,time: float) -> Array:
 for index in range(1,keys.size()):
  var a=keys[index-1];var b=keys[index]
  if time>b[0]:continue
  var weight=smoothstep(a[0],b[0],time)
  var pose=[a[1].lerp(b[1],weight),a[2].lerp(b[2],weight),a[3].lerp(b[3],weight)]
  if a.size()>4:pose.append(a[4].lerp(b[4],weight))
  return pose
 return keys.back().slice(1)
