extends RefCounted
## Sample local tracks while the fighter is detached, then solve poses in rig space.

const Contact=preload("res://scripts/skeletal_contact.gd")
const ROT=Animation.TYPE_ROTATION_3D
const POS=Animation.TYPE_POSITION_3D
const SCL=Animation.TYPE_SCALE_3D

static func sample(source: Animation,tracks: Array,rig: Skeleton3D,time: float):
 for entry in tracks:
  var index=entry[0];var bone=entry[2]
  match entry[3]:
   POS:rig.set_bone_pose_position(bone,source.position_track_interpolate(index,time))
   ROT:rig.set_bone_pose_rotation(bone,source.rotation_track_interpolate(index,time))
   SCL:rig.set_bone_pose_scale(bone,source.scale_track_interpolate(index,time))

static func turn(rig: Skeleton3D,bone: int,delta: Basis):
 align(rig,bone,delta*global_pose(rig,bone).basis)

static func align(rig: Skeleton3D,bone: int,basis: Basis):
 var parent=global_pose(rig,rig.get_bone_parent(bone)).basis
 rig.set_bone_pose_rotation(bone,(parent.inverse()*basis).orthonormalized().get_rotation_quaternion())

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
 turn(rig,chain[0],Basis(Contact.rotation_between(joint-start,wanted_joint-start)))
 var bent_end=global_pose(rig,chain[2]).origin
 turn(rig,chain[1],Basis(Contact.rotation_between(bent_end-wanted_joint,wanted_end-wanted_joint)))

static func leg(rig: Skeleton3D,side: String) -> Array:
 return ["thigh","calf","foot","ball"].map(func(name_value):return rig.find_bone(name_value+"_"+side))

static func place_foot(rig: Skeleton3D,chain: Array,stance: Transform3D,toe: Quaternion,bend: Vector3):
 place_chain(rig,chain,stance.origin,bend)
 align(rig,chain[2],stance.basis)
 rig.set_bone_pose_rotation(chain[3],toe)

# The rig is still detached when a fighter is configured. Compose the local
# pose directly while baking, before Godot starts updating the live skeleton.
static func global_pose(rig: Skeleton3D,bone: int) -> Transform3D:
 var result=Transform3D.IDENTITY
 while bone>=0:
  result=rig.get_bone_pose(bone)*result
  bone=rig.get_bone_parent(bone)
 return result
