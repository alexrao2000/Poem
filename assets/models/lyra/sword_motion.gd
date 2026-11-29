extends RefCounted
## Lyra's cut is baked against the existing armature. The back foot anchors the
## load and the front foot takes one step through the cut before resetting.

const CLIP="LyraPassingCut"
const WINDUP=.34
const CONTACT=.50
const FINISH=.91
const ROT=Animation.TYPE_ROTATION_3D
const POS=Animation.TYPE_POSITION_3D
const SCL=Animation.TYPE_SCALE_3D
const ContactSolver=preload("res://scripts/skeletal_contact.gd")

# Time, source sample, hip height, hip travel, chest turn and forward tilt.
const KEYS=[
 [.00,.000,.758,0.00,0.00,0.00],
 [.08,.054,.731,-.03,-.11,.01],
 [.18,.159,.708,-.05,-.26,.06],
 [.29,.276,.721,-.05,-.36,.09],
 [WINDUP,.320,.731,-.025,-.38,.10],
 [.385,.352,.736,.005,-.20,.09],
 [.43,.382,.731,.09,.08,.06],
 [.473,.410,.721,.16,.15,.04],
 [CONTACT,.433,.712,.19,.10,.025],
 [.57,.505,.677,.16,.29,.09],
 [.66,.612,.690,.12,.28,.09],
 [.76,.933,.748,.02,.14,.045],
 [.85,1.233,.765,-.015,.03,.01],
 [FINISH,1.5333333,.758,0.0,0.0,0.0]
]

static func poses() -> Dictionary:
 return {
  "windup":{"clip":CLIP,"from":0.0,"to":WINDUP},
  "strike":{"clip":CLIP,"from":WINDUP,"to":CONTACT},
  "recover":{"clip":CLIP,"from":CONTACT,"to":FINISH}
 }

static func configure(player: AnimationPlayer,rig: Skeleton3D) -> String:
 if not player.has_animation("Sword_Attack"):return "The passing cut needs the source armature’s sword clip."
 var source=player.get_animation("Sword_Attack")
 var poses_before=[]
 for bone in rig.get_bone_count():poses_before.append(rig.get_bone_pose(bone))
 var authored=Animation.new()
 authored.length=FINISH
 var tracks=[]
 for index in source.get_track_count():
  var type=source.track_get_type(index)
  if type not in [POS,ROT,SCL]:continue
  var path=source.track_get_path(index)
  var bone=rig.find_bone(path.get_concatenated_subnames())
  if bone<0:continue
  var track=authored.add_track(type)
  authored.track_set_path(track,path)
  tracks.append([index,track,bone,type])
 var pelvis=rig.find_bone("pelvis")
 var chest=rig.find_bone("spine_02")
 var legs=[leg(rig,"l"),leg(rig,"r")]
 var free_arm=["upperarm_l","lowerarm_l","hand_l"].map(func(name_value):return rig.find_bone(name_value))
 var joints=[pelvis,chest];joints.append_array(free_arm)
 for chain in legs:joints.append_array(chain)
 if joints.has(-1):return "The passing cut needs the shared pelvis, spine and leg joints."
 sample_source(source,tracks,rig,0)
 var ready_hip=global_pose(rig,pelvis).origin.y
 var planted=[]
 for chain in legs:
  var foot=global_pose(rig,chain[2])
  var hip=global_pose(rig,chain[0]).origin
  var knee=global_pose(rig,chain[1]).origin
  var axis=hip.direction_to(foot.origin)
  var knee_side=knee-hip-axis*(knee-hip).dot(axis)
  planted.append([foot,rig.get_bone_pose_rotation(chain[3]),knee_side.normalized()])
 # Include the split points exactly so combat playback can hold the contact frame.
 var times=[WINDUP,CONTACT,FINISH]
 for frame in range(55):times.append(frame/60.0)
 times.sort()
 var previous=-1.0
 for time in times:
  if is_equal_approx(time,previous):continue
  previous=time
  var values=beat(time)
  sample_source(source,tracks,rig,values[0])
  if time>0.0 and time<FINISH:
   var current=global_pose(rig,pelvis).origin
   var pelvis_parent=global_pose(rig,rig.get_bone_parent(pelvis)).basis.inverse()
   var shift=Vector3(0,ready_hip+values[1]-.758-current.y,values[2])
   rig.set_bone_pose_position(pelvis,rig.get_bone_pose_position(pelvis)+pelvis_parent*shift)
   turn(rig,chest,Basis(Quaternion(Vector3.UP,values[3])*Quaternion(Vector3.RIGHT,values[4])))
   var balance=smoothstep(.07,.29,time)*(1.0-smoothstep(.385,.46,time))
   if balance>0.0:
    var hand=global_pose(rig,free_arm[2])
    var shoulder=global_pose(rig,free_arm[0])
    var wrist=shoulder.origin+Vector3(.18,-.19,.13)
    place_chain(rig,free_arm,hand.origin.lerp(wrist,balance),Vector3(.8,-.8,-.30))
    align(rig,free_arm[2],hand.basis)
   var step=smoothstep(.356,.472,time)
   var return_step=smoothstep(.735,.88,time)
   var stance: Transform3D=planted[0][0]
   stance.origin.z+=.34*(step-return_step)
   stance.origin.y+=.070*sin(PI*step)+.046*sin(PI*return_step)
   place_foot(rig,legs[0],stance,planted[0][1],planted[0][2])
   place_foot(rig,legs[1],planted[1][0],planted[1][1],planted[1][2])
  for entry in tracks:
   var bone=entry[2]
   match entry[3]:
    POS:authored.position_track_insert_key(entry[1],time,rig.get_bone_pose_position(bone))
    ROT:authored.rotation_track_insert_key(entry[1],time,rig.get_bone_pose_rotation(bone))
    SCL:authored.scale_track_insert_key(entry[1],time,rig.get_bone_pose_scale(bone))
 for bone in rig.get_bone_count():rig.set_bone_pose(bone,poses_before[bone])
 rig.force_update_all_bone_transforms()
 var library=player.get_animation_library("")
 if library.has_animation(CLIP):library.remove_animation(CLIP)
 library.add_animation(CLIP,authored)
 return ""

static func beat(time: float) -> Array:
 for i in range(KEYS.size()-1):
  var a=KEYS[i];var b=KEYS[i+1]
  if time<=b[0]:
   var t=inverse_lerp(a[0],b[0],time)
   var prior=KEYS[maxi(0,i-1)];var next=KEYS[mini(i+2,KEYS.size()-1)]
   var values=[]
   for at in range(1,a.size()):
    values.append(cubic_interpolate_in_time(a[at],b[at],prior[at],next[at],t,b[0]-a[0],prior[0]-a[0],next[0]-a[0]))
   values[0]=clampf(values[0],a[1],b[1])
   return values
 return KEYS.back().slice(1)

static func sample_source(source: Animation,tracks: Array,rig: Skeleton3D,time: float):
 for entry in tracks:
  var index=entry[0];var bone=entry[2]
  match entry[3]:
   POS:rig.set_bone_pose_position(bone,source.position_track_interpolate(index,time))
   ROT:rig.set_bone_pose_rotation(bone,source.rotation_track_interpolate(index,time))
   SCL:rig.set_bone_pose_scale(bone,source.scale_track_interpolate(index,time))

static func leg(rig: Skeleton3D,side: String) -> Array:
 return ["thigh","calf","foot","ball"].map(func(name_value):return rig.find_bone(name_value+"_"+side))

static func turn(rig: Skeleton3D,bone: int,delta: Basis):
 align(rig,bone,delta*global_pose(rig,bone).basis)

static func align(rig: Skeleton3D,bone: int,basis: Basis):
 var parent=global_pose(rig,rig.get_bone_parent(bone)).basis
 rig.set_bone_pose_rotation(bone,(parent.inverse()*basis).orthonormalized().get_rotation_quaternion())

static func place_foot(rig: Skeleton3D,chain: Array,stance: Transform3D,toe: Quaternion,bend: Vector3):
 place_chain(rig,chain,stance.origin,bend)
 align(rig,chain[2],stance.basis)
 rig.set_bone_pose_rotation(chain[3],toe)

static func place_chain(rig: Skeleton3D,chain: Array,target: Vector3,bend: Vector3):
 var start=global_pose(rig,chain[0]).origin
 var joint=global_pose(rig,chain[1]).origin
 var end=global_pose(rig,chain[2]).origin
 var upper=start.distance_to(joint);var lower=joint.distance_to(end)
 var direction=start.direction_to(target)
 var distance=clampf(start.distance_to(target),absf(upper-lower)+.001,upper+lower-.001)
 var pole=(bend-direction*bend.dot(direction)).normalized()
 var along=(upper*upper-lower*lower+distance*distance)/(2*distance)
 var wanted_joint=start+direction*along+pole*sqrt(maxf(0,upper*upper-along*along))
 var wanted_end=start+direction*distance
 turn(rig,chain[0],Basis(ContactSolver.rotation_between(joint-start,wanted_joint-start)))
 var bent_end=global_pose(rig,chain[2]).origin
 turn(rig,chain[1],Basis(ContactSolver.rotation_between(bent_end-wanted_joint,wanted_end-wanted_joint)))

# The rig is still detached when a fighter is configured. Compose the local
# pose directly while baking, before Godot starts updating the live skeleton.
static func global_pose(rig: Skeleton3D,bone: int) -> Transform3D:
 var result=Transform3D.IDENTITY
 while bone>=0:
  result=rig.get_bone_pose(bone)*result
  bone=rig.get_bone_parent(bone)
 return result
