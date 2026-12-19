extends "res://scripts/imported_fighter.gd"
# Preserve the imported actor's pose/events interface while the horse supplies
# its stride, hoof contacts and the mounted body's support height.
const Stride=preload("res://scripts/mount_stride.gd")
var mount: Node3D
var landing_contact_pair=-1
var landing_contacts=0
const LANDING_DURATION=.40
func configure(scene: Node3D,spec: Dictionary) -> String:
 var error=super(scene,spec)
 if not error.is_empty():return error
 mount=model.get_node_or_null(NodePath(spec.get("mount","")))
 if mount==null or not mount.has_method("begin_pose") or not mount.configured:return "Mounted actor needs a configured horse"
 var equipment=model.get_node(NodePath(spec.equipment))
 mount.fit_reins(equipment.rein_pad);stride_length=Stride.LENGTH;stride_contacts=[.25,.75]
 set_meta("mount_appearance",mount.get_meta("mount_appearance"));return ""
func pose(key: String,duration=.18,variation="") -> Tween:
 # Start the support blend first so it settles before the public pose
 # completion signal advances combat to the next action.
 if is_instance_valid(mount):
  var mount_duration=minf(duration,.10) if key in ["advance","charge_advance"] and can_plant_approach() else duration
  mount.begin_pose("advance" if key=="charge_advance" else key,mount_duration)
 return super(key,duration,variation)
func advance_stride(travelled: float):
 if not is_advancing() or not is_finite(travelled):return
 var length=stride_length*model.global_basis.z.length()
 if absf(travelled)>length*2:return
 mount.set_clock(fposmod(stride_phase+travelled/length,1.0)*TAU)
 super(travelled)
func can_plant_approach(_critical=false) -> bool:
 return is_instance_valid(mount) and mount.flight==null and kind=="lance" and model.get_meta("company_art","")=="recruit_jory"

func approach_plant_duration() -> float:return LANDING_DURATION

func plant_approach(destination: Vector3,_critical=false) -> Tween:
 if not can_plant_approach():return null
 if pose_tween and pose_tween.is_valid():pose_tween.kill()
 var origin=position
 var displacement=get_parent_node_3d().to_global(destination)-global_position
 travel_direction=displacement.normalized()
 pose_name="mount_plant"
 mount.begin_landing(displacement)
 landing_contacts=0
 pose_tween=create_tween()
 pose_tween.tween_method(func(progress):
  position=origin.lerp(destination,mount.landing_travel_progress(progress))
  mount.land(progress)
  refresh_skeleton()
  if progress>=mount.FIRST_LANDING and landing_contacts==0:
   landing_contact_pair=1-mount.landing_support
   travel_contact.emit(contact_index);contact_index+=1;landing_contacts=1
   landing_contact_pair=-1
  if progress>=1.0 and landing_contacts==1:
   landing_contact_pair=mount.landing_support
   travel_contact.emit(contact_index);contact_index+=1;landing_contacts=2
   landing_contact_pair=-1
 ,0.0,1.0,LANDING_DURATION)
 pose_tween.tween_callback(mount.finish_landing)
 return pose_tween

func nominal_stride_speed() -> float:return 2.7*model.global_basis.z.length()
func ground_contact_position() -> Vector3:return mount.ground_contact_position(landing_contact_pair) if is_instance_valid(mount) else global_position
func refresh_skeleton():
 super()
 if is_instance_valid(mount):mount.refresh_reins()
