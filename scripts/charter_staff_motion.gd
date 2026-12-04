extends RefCounted
## The legs hold their ready stance. Only the torso, gaze and free arm move.
## The equipment's existing right-hand constraint keeps the staff upright.
## Key the free wrist relative to its shoulder in the shared rig's +Z forward space.

const Pose=preload("res://scripts/skeletal_pose.gd")
const ROT=Animation.TYPE_ROTATION_3D
const POS=Animation.TYPE_POSITION_3D
const SCL=Animation.TYPE_SCALE_3D
const CLIP="CharterStaffPrayer"
const BINDING="CharterStaffBinding"
const REVIVAL="CharterStaffRevival"
const PREPARED=.36
const RELEASED=.54
const FINISH=1.08
const ARM=["upperarm_l","lowerarm_l","hand_l"]
const DIGITS=["index","middle","ring","pinky","thumb"]

# Time, wrist offset, finger direction, palm normal, torso tilt, and hand opening.
const MERET=[
 [0.0,Vector3.ZERO,Vector3.BACK,Vector3.UP,Vector3.ZERO,0.0],
 [.14,Vector3(.10,-.33,.14),Vector3(-.10,-.38,.85),Vector3(.10,.92,.05),Vector3(.06,-.02,.02),.58],
 [PREPARED,Vector3(.075,-.29,.32),Vector3(-.05,-.19,1),Vector3(.05,1,.14),Vector3(.16,-.10,.04),1.0],
 [RELEASED,Vector3(.07,-.30,.356),Vector3(-.07,-.23,1),Vector3(.04,1,.23),Vector3(.21,-.125,.045),1.0],
 [.70,Vector3(.07,-.34,.25),Vector3(-.14,-.45,1),Vector3(.08,1,.08),Vector3(.15,-.088,.04),.88],
 [FINISH,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
]
const LINNET=[
 [0.0,Vector3.ZERO,Vector3.BACK,Vector3.UP,Vector3.ZERO,0.0],
 [.16,Vector3(.055,-.14,.25),Vector3(-.23,.91,.36),Vector3(.43,.09,.83),Vector3(-.035,.06,-.02),.68],
 [PREPARED,Vector3(.205,.015,.285),Vector3(-.06,1,.28),Vector3(.02,.04,.99),Vector3(-.075,.13,-.055),1.0],
 [RELEASED,Vector3(.18,-.035,.365),Vector3(.08,.81,.59),Vector3(.10,-.34,1),Vector3(-.045,.11,-.045),1.0],
 [.75,Vector3(.075,-.225,.235),Vector3(-.27,.20,1),Vector3(.46,.86,.16),Vector3(.01,.07,-.02),.75],
 [FINISH,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
]
const GESTURES={"recruit_meret":MERET,"recruit_linnet":LINNET}
const MERET_BINDING=[
 [0.0,Vector3.ZERO,Vector3.BACK,Vector3.UP,Vector3.ZERO,0.0],
 [.15,Vector3(.08,-.22,.22),Vector3(.16,.86,.44),Vector3(.51,.12,.87),Vector3(.00,-.07,.02),.72],
 [PREPARED,Vector3(.12,.085,.254),Vector3(.22,.94,.20),Vector3(.14,-.25,.96),Vector3(-.04,-.13,.036),1.0],
 [RELEASED,Vector3(.15,-.145,.355),Vector3(.24,.23,.94),Vector3(.03,-.97,.24),Vector3(.14,-.06,.04),1.0],
 [.72,Vector3(.14,-.194,.28),Vector3(.13,-.04,.99),Vector3(.17,-.98,-.06),Vector3(.10,-.04,.02),.90],
 [FINISH,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
]
const LINNET_BINDING=[
 [0.0,Vector3.ZERO,Vector3.BACK,Vector3.UP,Vector3.ZERO,0.0],
 [.16,Vector3(.04,-.085,.24),Vector3(-.34,.86,.34),Vector3(.39,-.03,.92),Vector3(-.035,.07,-.03),.74],
 [PREPARED,Vector3(.145,.105,.247),Vector3(.35,.91,.15),Vector3(.43,-.30,.85),Vector3(-.10,.07,-.07),1.0],
 [RELEASED,Vector3(.275,.06,.335),Vector3(.69,.64,.35),Vector3(.13,-.55,.83),Vector3(-.046,.22,-.11),1.0],
 [.72,Vector3(.224,.020,.30),Vector3(.60,.61,.51),Vector3(.12,-.53,.84),Vector3(-.025,.18,-.08),.94],
 [FINISH,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
]
const BINDINGS={"recruit_meret":MERET_BINDING,"recruit_linnet":LINNET_BINDING}
const MERET_REVIVAL=[
 [0.0,Vector3.ZERO,Vector3.BACK,Vector3.UP,Vector3.ZERO,0.0],
 [.16,Vector3(.09,-.385,.14),Vector3(-.08,-.64,.77),Vector3(.09,.77,.61),Vector3(.17,-.07,.05),.78],
 [PREPARED,Vector3(.11,-.48,.20),Vector3(-.12,-.56,.85),Vector3(.07,.86,.49),Vector3(.22,-.08,.065),1.0],
 [RELEASED,Vector3(.06,-.185,.355),Vector3(-.12,.41,.87),Vector3(.02,.88,-.42),Vector3(.14,-.10,.04),1.0],
 [.74,Vector3(.068,-.16,.28),Vector3(-.10,.42,.87),Vector3(.07,.89,-.43),Vector3(.09,-.05,.02),.92],
 [FINISH,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
]
const LINNET_REVIVAL=[
 [0.0,Vector3.ZERO,Vector3.BACK,Vector3.UP,Vector3.ZERO,0.0],
 [.17,Vector3(.048,-.225,.245),Vector3(-.44,.74,.42),Vector3(.56,-.13,.80),Vector3(.07,.08,-.025),.75],
 [PREPARED,Vector3(.09,-.025,.257),Vector3(-.39,.87,.29),Vector3(.43,-.14,.90),Vector3(.06,.10,-.035),1.0],
 [RELEASED,Vector3(.18,.165,.273),Vector3(.12,.98,.16),Vector3(.13,-.15,.98),Vector3(-.12,.12,-.055),1.0],
 [.76,Vector3(.135,.07,.253),Vector3(-.08,.88,.45),Vector3(.20,-.43,.89),Vector3(-.06,.09,-.025),.88],
 [FINISH,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
]
const REVIVALS={"recruit_meret":MERET_REVIVAL,"recruit_linnet":LINNET_REVIVAL}

static func poses(clip=CLIP) -> Dictionary:
 return {
  "cast_windup":{"clip":clip,"from":0.0,"to":PREPARED},
  "cast":{"clip":clip,"from":PREPARED,"to":RELEASED},
  "cast_recover":{"clip":clip,"from":RELEASED,"to":FINISH}
 }

static func configure(player: AnimationPlayer,rig: Skeleton3D,id: String) -> String:
 var ready=player.get_animation("Idle")
 var opened=player.get_animation("Spell_Simple_Shoot")
 var arm=ARM.map(func(bone):return rig.find_bone(bone))
 var chest=rig.find_bone("spine_02");var neck=rig.find_bone("neck_01")
 if ready==null or opened==null or arm.has(-1) or chest<0 or neck<0:
  return "The Charter staff motions need the Warden's ready pose, shoulders and hands."
 var before=[]
 for bone in rig.get_bone_count():before.append(rig.get_bone_pose(bone))
 var prayer=author_clip(ready,opened,rig,arm,chest,neck,GESTURES[id])
 var binding=author_clip(ready,opened,rig,arm,chest,neck,BINDINGS[id])
 var revival=author_clip(ready,opened,rig,arm,chest,neck,REVIVALS[id])
 for bone in rig.get_bone_count():rig.set_bone_pose(bone,before[bone])
 rig.force_update_all_bone_transforms()
 var library=player.get_animation_library("")
 if library.add_animation(CLIP,prayer)!=OK or library.add_animation(BINDING,binding)!=OK or library.add_animation(REVIVAL,revival)!=OK:
  return "Could not add the Charter staff clips."
 return ""

static func author_clip(ready: Animation,opened: Animation,rig: Skeleton3D,arm: Array,chest: int,neck: int,gesture: Array) -> Animation:
 var authored=Animation.new();authored.length=FINISH
 var tracks=[];var fingers={}
 for index in ready.get_track_count():
  var type=ready.track_get_type(index)
  if type not in [POS,ROT,SCL]:continue
  var path=ready.track_get_path(index)
  var name_value=path.get_concatenated_subnames()
  var bone=rig.find_bone(name_value)
  if bone<0:continue
  var track=authored.add_track(type)
  authored.track_set_path(track,path)
  tracks.append([index,track,bone,type])
  if type==ROT and name_value.ends_with("_l") and name_value.get_slice("_",0) in DIGITS:
   var source=opened.find_track(path,ROT)
   if source>=0:fingers[bone]=opened.rotation_track_interpolate(source,.20)
 Pose.sample(ready,tracks,rig,0.0)
 var home=Pose.global_pose(rig,arm[2])
 var times=[PREPARED,RELEASED,FINISH]
 for frame in 54:times.append(frame/50.0)
 times.sort()
 var last=-1.0
 var last_roll=0.0
 for time in times:
  if is_equal_approx(time,last):continue
  last=time
  Pose.sample(ready,tracks,rig,0.0)
  var key=sample_key(gesture,time,home.basis.orthonormalized())
  var opening: float=key[3]
  if opening>0.0:
   var tilt: Vector3=key[2]
   Pose.turn(rig,chest,Basis.from_euler(tilt))
   Pose.turn(rig,neck,Basis.from_euler(Vector3(tilt.x*.27,-tilt.y*.43,-tilt.z*.41)))
   var shoulder=Pose.global_pose(rig,arm[0]).origin
   var destination=home.origin.lerp(shoulder+key[0],opening)
   var ready_bend=shoulder.direction_to(Pose.global_pose(rig,arm[1]).origin)
   Pose.place_chain(rig,arm,destination,ready_bend.lerp(Vector3(.78,-.84,-.14).normalized(),opening))
   var palm: Basis=key[1]
   last_roll=roll_forearm(rig,arm,palm,smoothstep(0.0,.84,opening),last_roll)
   Pose.align(rig,arm[2],palm)
   for bone in fingers:
    var rest=rig.get_bone_pose_rotation(bone)
    rig.set_bone_pose_rotation(bone,rest.slerp(fingers[bone],opening))
  for entry in tracks:
   var bone=entry[2];var track=entry[1]
   match entry[3]:
    POS:authored.position_track_insert_key(track,time,rig.get_bone_pose_position(bone))
    ROT:authored.rotation_track_insert_key(track,time,rig.get_bone_pose_rotation(bone))
    SCL:authored.scale_track_insert_key(track,time,rig.get_bone_pose_scale(bone))
 return authored

static func sample_key(gesture: Array,time: float,rest: Basis) -> Array:
 for index in range(1,gesture.size()):
  var to=gesture[index]
  if time>to[0]:continue
  var from=gesture[index-1]
  var progress=smoothstep(from[0],to[0],time)
  var start=rest if from[5]==0.0 else palm_basis(from[2],from[3])
  var finish=rest if to[5]==0.0 else palm_basis(to[2],to[3])
  return [from[1].lerp(to[1],progress),start.slerp(finish,progress),
   from[4].lerp(to[4],progress),lerpf(from[5],to[5],progress)]
 return [Vector3.ZERO,rest,Vector3.ZERO,0.0]

static func palm_basis(fingers: Vector3,palm: Vector3) -> Basis:
 var along=fingers.normalized()
 var outward=(palm-along*palm.dot(along)).normalized()
 return Basis(outward,along,outward.cross(along))

static func roll_forearm(rig: Skeleton3D,arm: Array,palm: Basis,weight: float,previous: float) -> float:
 var elbow=Pose.global_pose(rig,arm[1])
 var axis=elbow.origin.direction_to(Pose.global_pose(rig,arm[2]).origin)
 var current=elbow.basis.x.slide(axis).normalized()
 var wanted=palm.x.slide(axis).normalized()
 # Share palm rotation with the forearm without displacing the solved wrist.
 var angle=current.signed_angle_to(wanted,axis)
 var continuous=previous+wrapf(angle-previous,-PI,PI)
 Pose.turn(rig,arm[1],Basis(axis,continuous*.84*weight))
 return continuous
