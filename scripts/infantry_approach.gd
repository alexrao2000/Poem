extends RefCounted
## Join the moving infantry gait to a combat preparation pose.
const Pose=preload("res://scripts/skeletal_pose.gd")
const ROT=Animation.TYPE_ROTATION_3D
const POS=Animation.TYPE_POSITION_3D
const SCL=Animation.TYPE_SCALE_3D
const PLANT_CLIP="InfantryApproachPlant"
const PLANT_DURATION=.26
const SHIELDED_DURATION=.34
const REAR_PLANT_PHASE=.53

# Bake the last half-step from the actual stride pose into the fighter's ready
# pose. Foot targets are measured in world travel before subtracting the
# actor's remaining root movement, so the rear foot can carry weight while
# the lead foot steps forward. The attack still uses its fitted contacts.
static func configure(player: AnimationPlayer,rig: Skeleton3D,travel: Vector3,ready_pose: Dictionary,rear_side: int,duration: float) -> String:
 if not player.has_animation(ready_pose.clip):return "Infantry approach needs the authored ready pose"
 var ready=player.get_animation(ready_pose.clip)
 var legs=[Pose.leg(rig,"l"),Pose.leg(rig,"r")]
 if legs.any(func(chain):return chain.has(-1)):return "Infantry approach needs both leg chains"
 var initial=[]
 for bone in rig.get_bone_count():initial.append(rig.get_bone_pose(bone))
 var start_stances=legs.map(func(chain):return stance(rig,chain))
 var animation=Animation.new();animation.length=duration
 var tracks=[]
 for index in ready.get_track_count():
  var type=ready.track_get_type(index)
  if type not in [POS,ROT,SCL]:continue
  var path=ready.track_get_path(index);var bone=rig.find_bone(path.get_concatenated_subnames())
  if bone<0:continue
  var track=animation.add_track(type);animation.track_set_path(track,path)
  tracks.append([index,track,bone,type])
 Pose.sample(ready,tracks,rig,ready_pose.from)
 var goal=[]
 for bone in rig.get_bone_count():goal.append(rig.get_bone_pose(bone))
 var ready_stances=legs.map(func(chain):return stance(rig,chain))
 for frame in range(17):
  var t=float(frame)/16.0;var root_fraction=smoothstep(0.0,1.0,t)
  for bone in rig.get_bone_count():rig.set_bone_pose(bone,initial[bone].interpolate_with(goal[bone],root_fraction))
  if frame>0 and frame<16:
   for side in 2:
    var from=start_stances[side];var to=ready_stances[side]
    var step_fraction=smoothstep(.0,REAR_PLANT_PHASE,t) if side==rear_side else smoothstep(.24,1.0,t)
    var target: Transform3D=to.foot;target.origin+=travel
    target=from.foot.interpolate_with(target,step_fraction)
    target.origin-=travel*root_fraction
    target.origin.y+=.060*sin(PI*step_fraction)
    Pose.place_foot(rig,legs[side],target,from.toe.slerp(to.toe,step_fraction),from.bend.lerp(to.bend,root_fraction).normalized())
  for entry in tracks:
   var bone=entry[2];var time=t*duration
   match entry[3]:
    POS:animation.position_track_insert_key(entry[1],time,rig.get_bone_pose_position(bone))
    ROT:animation.rotation_track_insert_key(entry[1],time,rig.get_bone_pose_rotation(bone))
    SCL:animation.scale_track_insert_key(entry[1],time,rig.get_bone_pose_scale(bone))
 if rig.has_node("EstocArm"):
  var carry=animation.add_track(Animation.TYPE_VALUE)
  animation.track_set_path(carry,NodePath("Armature/Skeleton3D/EstocArm:recovery_carry"))
  for frame in range(17):
   var t=float(frame)/16.0
   animation.track_insert_key(carry,t*duration,smoothstep(0.0,1.0,t))
 for bone in rig.get_bone_count():rig.set_bone_pose(bone,initial[bone])
 rig.force_update_all_bone_transforms()
 var library=player.get_animation_library("")
 if library.has_animation(PLANT_CLIP):library.remove_animation(PLANT_CLIP)
 library.add_animation(PLANT_CLIP,animation)
 return ""

static func stance(rig: Skeleton3D,chain: Array) -> Dictionary:
 var hip=Pose.global_pose(rig,chain[0]).origin
 var knee=Pose.global_pose(rig,chain[1]).origin
 var foot=Pose.global_pose(rig,chain[2])
 var axis=hip.direction_to(foot.origin)
 return {"foot":foot,"toe":rig.get_bone_pose_rotation(chain[3]),"bend":(knee-hip-axis*(knee-hip).dot(axis)).normalized()}
