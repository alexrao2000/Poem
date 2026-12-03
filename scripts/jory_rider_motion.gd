extends RefCounted
## Jory gathers the horse under him before the strike. The horse owns the
## hoof and saddle positions, and the existing arm solver owns spear contact.

const APPROACH="JoryGatheredTrot"
const THRUST="JoryMountedThrust"
const SET=.36
const CONTACT=.52
const BALANCE=.89
const CHEST=NodePath("Armature/Skeleton3D:spine_02")
const GRIP="Armature/Skeleton3D/WeaponHand/Grip:"
const TRAVEL_LEAN=Vector3(.122,.048,-.062)
const KEYS=[
 [0.0,Vector3.ZERO,TRAVEL_LEAN,Vector2.ZERO],
 [.08,Vector3.ZERO,Vector3(.095,-.028,-.018),Vector2(.16,0)],
 [.22,Vector3(-.077,-.060,-.030),Vector3(.088,-.147,.068),Vector2(.76,0)],
 [SET,Vector3(-.107,-.080,-.068),Vector3(.11,-.226,.09),Vector2(1,0)],
 [CONTACT,Vector3(-.053,-.068,-.096),Vector3(.158,.065,-.069),Vector2(1,1)],
 [.65,Vector3(-.026,-.045,-.050),Vector3(.094,.10,-.052),Vector2(.64,.82)],
 [BALANCE,Vector3.ZERO,Vector3.ZERO,Vector2.ZERO],
]

static func poses() -> Dictionary:
 var hit={"clip":THRUST,"from":SET,"to":CONTACT}
 return {"advance":{"clip":APPROACH},
  "windup":{"clip":THRUST,"from":0.0,"to":SET,"duration":.38},
  "critical_windup":{"clip":THRUST,"from":0.0,"to":SET,"duration":.47},
  "strike":hit,"critical_strike":hit.duplicate(),
  "recover":{"clip":THRUST,"from":CONTACT,"to":BALANCE,"duration":.28}}

static func configure(player: AnimationPlayer) -> String:
 var source=player.get_animation("LanceIdle")
 if source==null or source.find_track(CHEST,Animation.TYPE_ROTATION_3D)<0:
  return "Jory’s seated strike needs the fitted Rider idle."
 var moving=source.duplicate(true)
 var original=source.find_track(CHEST,Animation.TYPE_ROTATION_3D)
 var steady=moving.find_track(CHEST,Animation.TYPE_ROTATION_3D)
 for index in moving.track_get_key_count(steady):
  moving.track_set_key_value(steady,index,Basis.from_euler(TRAVEL_LEAN).get_rotation_quaternion()*source.track_get_key_value(original,index))
 var thrust=source.duplicate(true)
 thrust.length=BALANCE
 thrust.remove_track(thrust.find_track(CHEST,Animation.TYPE_ROTATION_3D))
 var chest=thrust.add_track(Animation.TYPE_ROTATION_3D)
 thrust.track_set_path(chest,CHEST)
 var brace=thrust.add_track(Animation.TYPE_VALUE)
 thrust.track_set_path(brace,NodePath("../Mount:brace"))
 var controls=[]
 for channel in ["lift","thrust"]:
  var track=thrust.add_track(Animation.TYPE_VALUE)
  thrust.track_set_path(track,NodePath(GRIP+channel))
  controls.append(track)
 var times=KEYS.map(func(key):return key[0])
 for frame in range(1,ceili(BALANCE*60.0)):times.append(frame/60.0)
 times.sort()
 var last=-1.0
 for time in times:
  if is_equal_approx(time,last):continue
  last=time
  var stance=sample(time)
  thrust.rotation_track_insert_key(chest,time,Basis.from_euler(stance[1]).get_rotation_quaternion()*source.rotation_track_interpolate(original,time))
  thrust.track_insert_key(brace,time,stance[0])
  for index in controls.size():thrust.track_insert_key(controls[index],time,stance[2][index])
 var library=player.get_animation_library("")
 if library.add_animation(APPROACH,moving)!=OK or library.add_animation(THRUST,thrust)!=OK:
  return "Could not install Jory’s mounted lance motion."
 return ""

static func sample(time: float) -> Array:
 for index in range(1,KEYS.size()):
  var a=KEYS[index-1];var b=KEYS[index]
  if time>b[0]:continue
  var weight=smoothstep(a[0],b[0],time)
  return [a[1].lerp(b[1],weight),a[2].lerp(b[2],weight),a[3].lerp(b[3],weight)]
 return KEYS.back().slice(1)
