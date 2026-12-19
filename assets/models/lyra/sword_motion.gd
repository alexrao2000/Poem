extends RefCounted
## Lyra's cut is baked against the existing armature. The back foot anchors the
## load and the front foot takes one step through the cut before resetting.

const CLIP="LyraPassingCut"
const SLIP_CLIP="LyraSlipsTheGuard"
const PLANT_CLIP="SwordApproachPlant"
const PLANT_DURATION=.26
const REAR_PLANT_PHASE=.53
const WINDUP=.34
const CONTACT=.50
const FINISH=.91
const ROT=Animation.TYPE_ROTATION_3D
const POS=Animation.TYPE_POSITION_3D
const SCL=Animation.TYPE_SCALE_3D
const Pose=preload("res://scripts/skeletal_pose.gd")
enum Preparation { STANDARD, CROSS_STEP, HIGH_GUARD, CLOSE_GUARD, LOW_FEINT, SLIP_GUARD }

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

static func slip_poses() -> Dictionary:
 return {
  "slip_windup":{"clip":SLIP_CLIP,"from":0.0,"to":WINDUP,"duration":.46},
  "slip_strike":{"clip":SLIP_CLIP,"from":WINDUP,"to":CONTACT,"duration":.16},
 }

static func configure(player: AnimationPlayer,rig: Skeleton3D,preparation: Preparation=Preparation.STANDARD) -> String:
 if not player.has_animation("Sword_Attack"):return "The passing cut needs the source armature’s sword clip."
 var cross_step=preparation==Preparation.CROSS_STEP
 var high_guard=preparation==Preparation.HIGH_GUARD
 var close_guard=preparation==Preparation.CLOSE_GUARD
 var low_feint=preparation==Preparation.LOW_FEINT
 var slip_guard=preparation==Preparation.SLIP_GUARD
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
 var blade_arm=["upperarm_r","lowerarm_r","hand_r"].map(func(name_value):return rig.find_bone(name_value))
 var joints=[pelvis,chest];joints.append_array(free_arm)
 if preparation!=Preparation.STANDARD:joints.append_array(blade_arm)
 for chain in legs:joints.append_array(chain)
 if joints.has(-1):return "The passing cut needs the shared pelvis, spine and leg joints."
 Pose.sample(source,tracks,rig,0)
 var ready_hip=Pose.global_pose(rig,pelvis).origin.y
 var planted=[]
 for chain in legs:
  var foot=Pose.global_pose(rig,chain[2])
  var hip=Pose.global_pose(rig,chain[0]).origin
  var knee=Pose.global_pose(rig,chain[1]).origin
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
  Pose.sample(source,tracks,rig,values[0])
  if time>0.0 and time<FINISH:
   var current=Pose.global_pose(rig,pelvis).origin
   var pelvis_parent=Pose.global_pose(rig,rig.get_bone_parent(pelvis)).basis.inverse()
   var shift=Vector3(0,ready_hip+values[1]-.758-current.y,values[2])
   var cross=smoothstep(.035,.235,time)*(1.0-smoothstep(WINDUP,.483,time)) if cross_step else 0.0
   var reset_cross=smoothstep(.56,.69,time)*(1.0-smoothstep(.76,.89,time)) if cross_step else 0.0
   shift+=Vector3(-.065*cross+.043*reset_cross,-.027*cross,-.027*cross)
   var guard=smoothstep(.024,.175,time)*(1.0-smoothstep(.284,.470,time)) if high_guard else 0.0
   shift+=Vector3(.035,-.037,.042)*guard
   # Cassian sits back with both feet planted, then drives through the same cut.
   var brace=smoothstep(.048,.215,time)*(1.0-smoothstep(.295,.456,time)) if close_guard else 0.0
   shift+=Vector3(-.026,-.056,-.071)*brace
   # Nell slips her lead foot out as she drops the point below the guard.
   var feint=smoothstep(.029,.193,time)*(1.0-smoothstep(.276,.441,time)) if low_feint else 0.0
   shift+=Vector3(.082,-.048,-.041)*feint
   var slip=smoothstep(.056,.238,time)*(1.0-smoothstep(WINDUP,.476,time)) if slip_guard else 0.0
   shift+=Vector3(-.113,-.066,-.031)*slip
   rig.set_bone_pose_position(pelvis,rig.get_bone_pose_position(pelvis)+pelvis_parent*shift)
   var chest_turn=values[3]-.38*cross+.13*reset_cross+.25*guard-.20*brace+.28*feint-.27*slip
   var chest_tilt=values[4]-.15*cross+.10*guard-.07*brace+.12*feint+.16*slip
   Pose.turn(rig,chest,Basis(Quaternion(Vector3.UP,chest_turn)*Quaternion(Vector3.RIGHT,chest_tilt)))
   var balance=smoothstep(.07,.29,time)*(1.0-smoothstep(.385,.46,time))
   if balance>0.0:
    var hand=Pose.global_pose(rig,free_arm[2])
    var shoulder=Pose.global_pose(rig,free_arm[0])
    var wrist=shoulder.origin+Vector3(.18+.16*cross-.14*guard,-.19+.14*cross+.052*guard,.13-.23*cross-.046*guard)
    wrist+=Vector3(-.10,.066,-.13)*brace
    wrist+=Vector3(.071,-.047,-.105)*feint
    wrist+=Vector3(-.115,.10,.075)*slip
    Pose.place_chain(rig,free_arm,hand.origin.lerp(wrist,balance),Vector3(.8,-.8,-.30))
    Pose.align(rig,free_arm[2],hand.basis)
   if cross>0.0 or guard>0.0 or brace>0.0 or feint>0.0 or slip>0.0:
    var shoulder=Pose.global_pose(rig,blade_arm[0]).origin
    var elbow=Pose.global_pose(rig,blade_arm[1]).origin
    var hand=Pose.global_pose(rig,blade_arm[2])
    # Yuna lowers the blade outboard. Rhea closes the guard across her breastplate.
    var wrist=hand.origin+Vector3(-.055,-.089,-.079)*cross+Vector3(.114,.104,.094)*guard+Vector3(.044,.109,.035)*brace
    wrist+=Vector3(-.089,-.147,.064)*feint
    wrist+=Vector3(.085,-.172,-.091)*slip
    Pose.place_chain(rig,blade_arm,wrist,elbow-shoulder)
    var blade_turn=-.30*brace+.15*feint+.31*slip
    var blade_roll=-.46*cross+.53*guard-.38*brace-.28*feint+.22*slip
    var blade_pitch=.39*feint-.22*slip
    Pose.align(rig,blade_arm[2],Basis(Quaternion(Vector3.UP,blade_turn)*Quaternion(Vector3.FORWARD,blade_roll)*Quaternion(Vector3.RIGHT,blade_pitch))*hand.basis)
   var step=smoothstep(.356,.472,time)
   var return_step=smoothstep(.735,.88,time)
   var stance: Transform3D=planted[0][0]
   stance.origin.z+=.34*(step-return_step)
   stance.origin.y+=.070*sin(PI*step)+.046*sin(PI*return_step)
   stance.origin.x-=.076*cross-.071*reset_cross
   stance.origin.z-=.052*cross
   stance.origin.y+=.043*sin(PI*cross)+.037*sin(PI*reset_cross)
   stance.origin.z+=.065*guard
   stance.origin.y+=.030*sin(PI*guard)
   stance.origin.x+=.105*feint
   stance.origin.z-=.038*feint
   stance.origin.y+=.046*sin(PI*feint)
   stance.origin.x-=.145*slip
   stance.origin.y+=.044*sin(PI*slip)
   Pose.place_foot(rig,legs[0],stance,planted[0][1],planted[0][2])
   Pose.place_foot(rig,legs[1],planted[1][0],planted[1][1],planted[1][2])
  for entry in tracks:
   var bone=entry[2]
   match entry[3]:
    POS:authored.position_track_insert_key(entry[1],time,rig.get_bone_pose_position(bone))
    ROT:authored.rotation_track_insert_key(entry[1],time,rig.get_bone_pose_rotation(bone))
    SCL:authored.scale_track_insert_key(entry[1],time,rig.get_bone_pose_scale(bone))
 for bone in rig.get_bone_count():rig.set_bone_pose(bone,poses_before[bone])
 rig.force_update_all_bone_transforms()
 var library=player.get_animation_library("")
 var clip=SLIP_CLIP if slip_guard else CLIP
 if library.has_animation(clip):library.remove_animation(clip)
 library.add_animation(clip,authored)
 return ""

# Bake the last half-step from the actual stride pose into the sword's ready
# pose. Foot targets are measured in world travel before subtracting the
# actor's remaining root movement, so the rear foot can carry weight while
# the lead foot steps forward. The cut itself still uses its fitted contacts.
static func configure_plant(player: AnimationPlayer,rig: Skeleton3D,travel: Vector3,ready_pose: Dictionary,rear_side: int) -> String:
 if not player.has_animation(ready_pose.clip):return "Sword approach needs the authored ready pose"
 var ready=player.get_animation(ready_pose.clip)
 var legs=[leg(rig,"l"),leg(rig,"r")]
 if legs.any(func(chain):return chain.has(-1)):return "Sword approach needs both leg chains"
 var initial=[]
 for bone in rig.get_bone_count():initial.append(rig.get_bone_pose(bone))
 var start_stances=legs.map(func(chain):return stance(rig,chain))
 var animation=Animation.new();animation.length=PLANT_DURATION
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
   var bone=entry[2];var time=t*PLANT_DURATION
   match entry[3]:
    POS:animation.position_track_insert_key(entry[1],time,rig.get_bone_pose_position(bone))
    ROT:animation.rotation_track_insert_key(entry[1],time,rig.get_bone_pose_rotation(bone))
    SCL:animation.scale_track_insert_key(entry[1],time,rig.get_bone_pose_scale(bone))
 if rig.has_node("EstocArm"):
  var carry=animation.add_track(Animation.TYPE_VALUE)
  animation.track_set_path(carry,NodePath("Armature/Skeleton3D/EstocArm:recovery_carry"))
  for frame in range(17):
   var t=float(frame)/16.0
   animation.track_insert_key(carry,t*PLANT_DURATION,smoothstep(0.0,1.0,t))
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

static func leg(rig: Skeleton3D,side: String) -> Array:
 return ["thigh","calf","foot","ball"].map(func(name_value):return rig.find_bone(name_value+"_"+side))
