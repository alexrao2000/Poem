extends Node3D
# Horse travel and source-body support share one distance clock. The rider's
# seat and stirrups move with the same measured hoof support height.
const Mount=preload("res://scripts/mount_visuals.gd")
const Stride=preload("res://scripts/mount_stride.gd")
@export var enemy_colors=false
var bones={}
var rest={}
var reins: MeshInstance3D
var source_rig: Node3D
var skeleton: Skeleton3D
var rein_grip: Node3D
var base_lift=0.0
var rig_rest=Vector3.ZERO
var support_height=0.0
var air_lift=0.0
var flight: Node3D
var clock=0.0
var gait_weight=0.0
var elapsed=0.0
var pose_name="idle"
var transition: Tween
var configured=false
var mount_motion=preload("res://scripts/mount_motion.gd").new()
var brace=Vector3.ZERO:
 set(value):
  brace=value
  update_pose()
var forehoof_step=Vector2.ZERO:
 set(value):
  forehoof_step=value
  update_pose()
func register_bone(key: String,node: Node3D):
 bones[key]=node;rest[key]={"rotation":node.rotation,"position":node.position}
func configure_unit_mount(unit: Dictionary) -> String:
 var commander=preload("res://scripts/commanders.gd").profile(unit)
 var error=configure_mount(str(unit.id),commander.get("appearance",{}) if enemy_colors else {},Mount.company_mount_id(unit))
 if error.is_empty() and unit.get("airborne",false):
  flight=preload("res://scripts/reedwing_plumage.gd").attach(bones.Horse,self)
  update_pose()
 return error

func configure_mount(id: String,overrides: Dictionary={},mount_id: String="") -> String:
 if configured:return "Mount is already configured"
 var model=get_parent();source_rig=model.get_node_or_null("Rig");skeleton=model.get_node_or_null("Rig/Armature/Skeleton3D") as Skeleton3D;rein_grip=model.get_node_or_null("Rig/Armature/Skeleton3D/ReinHand/Grip")
 if source_rig==null or skeleton==null or rein_grip==null:return "Mounted model needs its source rig and rein grip"
 rig_rest=source_rig.position;base_lift=rig_rest.y
 var painter=load("res://scripts/fighters.gd").new();var look=painter.enemy_looks.Rider if enemy_colors else painter.profiles.get(id,{}).get("appearance",{})
 if not overrides.is_empty():look=look.duplicate(true);look.merge(overrides,true)
 var coat_id=mount_id if not mount_id.is_empty() else id
 if enemy_colors:coat_id=look.get("mount_profile","enemy_rider")
 Mount.build(painter,self,coat_id,Color(look.get("cloth","3d566d")),Color(look.get("metal","bca26b")),Color("554337"))
 for bone in bones.values():bone.set_meta("dynamic",true)
 for name_value in ["LeftStirrup","RightStirrup"]:bones.Horse.get_node(name_value).set_meta("dynamic",true)
 reins.set_meta("dynamic",true)
 var parts=[self];parts.append_array(bones.values())
 for part in parts:painter.geo.batcher.combine(part,false)
 configured=true;update_pose();return ""
func _ready():
 if skeleton!=null:skeleton.skeleton_updated.connect(refresh_reins)
func fit_reins(pad: Vector3):rein_grip.position=pad
func rein_grip_position() -> Vector3:return rein_grip.global_position
func rein_hand_target() -> Vector3:return bones.Horse.to_global(Vector3(-.23,1.8-Mount.BODY_HEIGHT,-.27))
func refresh_reins():
 if is_instance_valid(reins) and is_inside_tree():reins.update()
func begin_pose(key: String,duration: float):
 if transition and transition.is_valid():transition.kill()
 pose_name=key
 if key not in ["windup","critical_windup","strike","critical_strike","recover","charge_strike","charge_recover","throw_windup","critical_throw_windup","throw","critical_throw","throw_recover","evade_recover","hit_recover","critical_hit_recover"] and brace!=Vector3.ZERO:brace=Vector3.ZERO
 if key!="critical_hit_recover" and forehoof_step!=Vector2.ZERO:forehoof_step=Vector2.ZERO
 if key=="advance":clock=0.0
 transition=create_tween();transition.tween_property(self,"gait_weight",1.0 if key=="advance" else 0.0,maxf(.001,duration)).set_trans(Tween.TRANS_SINE)
func set_clock(value: float):
 clock=value;update_pose()
func update_pose():
 if not configured:return
 var poses=Stride.solve(clock)
 for key in poses:bones[key].rotation=poses[key]*gait_weight
 var lowest=INF
 var ankles: Array[Vector3]=[]
 for index in range(4):
  var leg=bones["HorseLeg"+str(index)];var knee=bones["HorseKnee"+str(index)];var foot=bones["HorseFoot"+str(index)]
  if flight!=null:
   var airborne: Vector2=flight.leg_pose(index)
   leg.rotation.x=lerpf(leg.rotation.x,airborne.x,flight.tuck)
   knee.rotation.x=lerpf(knee.rotation.x,airborne.y,flight.tuck)
  var ankle=leg.position+leg.basis*knee.position+leg.basis*knee.basis*foot.position
  ankles.append(ankle)
  lowest=minf(lowest,rest.Horse.position.y+ankle.y-Mount.HOOF_RADII.y)
 support_height=-lowest+air_lift
 var horse=bones.Horse
 var bound=rest.Horse.position+Vector3.UP*support_height
 horse.position=bound+Vector3(0,brace.y,brace.z)
 horse.rotation.x=brace.x
 var unstretch=horse.transform.affine_inverse()
 for index in range(4):
  var leg=bones["HorseLeg"+str(index)];var knee=bones["HorseKnee"+str(index)];var foot=bones["HorseFoot"+str(index)]
  var step=forehoof_step if index==Mount.RIGHT_FORELEG else Vector2.ZERO
  if flight!=null:step*=1.0-float(flight.tuck)
  if brace!=Vector3.ZERO or step!=Vector2.ZERO:
   var offset=unstretch*(bound+ankles[index]+Vector3(0,step.y,step.x))-leg.position
   var joint=Stride.angles(Vector2(offset.z,-offset.y),index)
   leg.rotation.x=joint.x;knee.rotation.x=joint.y
  var hoof_basis=horse.basis*leg.basis*knee.basis
  foot.quaternion=hoof_basis.get_rotation_quaternion().inverse()
 var seat=horse.transform*Mount.SADDLE_CENTER-rest.Horse.position-Mount.SADDLE_CENTER
 source_rig.position=rig_rest+transform.basis*seat
func _process(delta):
 if not configured or not is_visible_in_tree():return
 elapsed+=maxf(0,delta);update_pose()
 mount_motion.update(bones.HorseHead,bones.HorseTail,elapsed,clock,pose_name,delta)
 refresh_reins()
func ground_contact_position() -> Vector3:
 var point=Vector3(0,INF,0)
 for index in range(4):
  var foot=bones["HorseFoot"+str(index)];var axes=foot.global_basis.scaled_local(Mount.HOOF_RADII)
  var extent=Vector3(axes.x.y,axes.y.y,axes.z.y).length()
  var candidate=foot.to_global(Mount.LEVEL_HOOF_CENTER)-(axes.x*axes.x.y+axes.y*axes.y.y+axes.z*axes.z.y)/maxf(extent,.00001)
  if candidate.y<point.y:point=candidate
 return point
