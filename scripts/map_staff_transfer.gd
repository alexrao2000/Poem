extends Node3D
## Relocations use the departure and arrival tiles. The old sprite remains
## on the map until the transfer completes, while the rules already own its destination.

const Impact=preload("res://scripts/combat_impact.gd")
const Seals=preload("res://scripts/staff_seals.gd")
const Arts=preload("res://scripts/staff_arts.gd")
const THREAD_SEGMENTS=5
const DURATION=.94

var origin: Vector3
var destination: Vector3
var staff_tip: Vector3
var color: Color
var recipient: Node3D
var art: String
var departure: MeshInstance3D
var landing: MeshInstance3D
var staff_light: MeshInstance3D
var lights: Array[MeshInstance3D]=[]
var thread: Array[MeshInstance3D]=[]

func play(form: String,tip: Vector3,start: Vector3,finish: Vector3,visual: Node3D,tint: Color,show_staff_light=true) -> Tween:
 name="MapStaffTransfer"
 art=form;staff_tip=tip;origin=start;destination=finish;recipient=visual;color=tint
 departure=ink("DepartureSeal",Seals.for_invocation(form),origin+Vector3.UP*.08)
 landing=ink("ArrivalSeal",Seals.for_invocation(form),destination+Vector3.UP*.08)
 if show_staff_light:staff_light=light("StaffLight",staff_tip,.50)
 lights=[light("DepartureLight",origin,.76),light("ArrivalLight",destination,.95)]
 if art==Arts.TETHER_ART:
  var cylinder=CylinderMesh.new();cylinder.top_radius=.027;cylinder.bottom_radius=.027
  cylinder.height=1.0;cylinder.radial_segments=6;cylinder.rings=0
  for index in THREAD_SEGMENTS:
   thread.append(ink("TetherThread%d"%index,cylinder,origin))
 if is_instance_valid(recipient):recipient.begin_rescue_transfer(1.0)
 animate(0.0)
 var motion=create_tween()
 motion.tween_method(animate,0.0,1.0,DURATION)
 return motion

func animate(time: float):
 var wake=smoothstep(.02,.20,time)
 var finish=1.0-smoothstep(.73,1.0,time)
 var landing_open=smoothstep(.26,.57,time)
 var pull=art==Arts.TETHER_ART
 var sends=art=="Warp"
 var radius=lerpf(.72,1.18,wake) if sends else lerpf(1.16,.63,smoothstep(.24,.60,time))
 departure.scale=Vector3.ONE*radius
 landing.scale=Vector3.ONE*lerpf(.29,1.12,landing_open)
 if not pull:
  var turn=(1.0 if sends else -1.0)*smoothstep(.04,.72,time)*.42
  departure.rotation.y=turn;landing.rotation.y=-turn
 tint_mesh(departure,wake*(1.0-smoothstep(.48,.79,time))*.94)
 tint_mesh(landing,landing_open*finish*.95)
 if staff_light!=null:tint_mesh(staff_light,wake*(1.0-smoothstep(.28,.60,time))*.85)
 var shimmer=smoothstep(.09,.40,time)*(1.0-smoothstep(.44,.66,time))
 var flare=smoothstep(.37,.62,time)*finish
 lights[0].global_position=origin+Vector3.UP*(.24+.46*time)
 lights[1].global_position=destination+Vector3.UP*(.27+.47*landing_open)
 lights[0].scale=Vector3(1.0,1.26+(.78 if sends else .18)*shimmer,1.0)
 lights[1].scale=Vector3(1.0,1.23+(.86 if sends else .38)*flare,1.0)
 tint_mesh(lights[0],shimmer*(.48 if pull else .76))
 tint_mesh(lights[1],flare*.76)
 var actor_point=origin
 var opacity=1.0
 if pull:
  var travel=smoothstep(.30,.76,time)
  actor_point=origin.lerp(destination,travel)+Vector3.UP*sin(PI*travel)*.18
  draw_thread(actor_point+Vector3.UP*.55,smoothstep(.07,.23,time)*(1.0-smoothstep(.66,.85,time)))
 else:
  actor_point=origin if time<.54 else destination
  opacity=1.0-smoothstep(.22,.47,time) if time<.54 else smoothstep(.54,.82,time)
 if is_instance_valid(recipient):
  recipient.global_position=actor_point;recipient.set_rescue_opacity(opacity)
  var conditions=recipient.get_node_or_null("StaffCondition") as Label3D
  if conditions!=null:conditions.modulate.a=opacity

func draw_thread(end: Vector3,alpha: float):
 for index in thread.size():
  var start=curve_point(end,float(index)/thread.size())
  var finish=curve_point(end,float(index+1)/thread.size())
  var shaft=thread[index]
  var axis=finish-start
  if axis.length_squared()<=.00001:shaft.hide();continue
  shaft.global_position=(start+finish)*.5
  shaft.quaternion=Quaternion(Vector3.UP,axis.normalized())
  shaft.scale=Vector3(1.0,axis.length()+.022,1.0)
  tint_mesh(shaft,alpha*.88)

func curve_point(end: Vector3,t: float) -> Vector3:
 return staff_tip.lerp(end,t)+Vector3.UP*sin(t*PI)*staff_tip.distance_to(end)*.045

func ink(label: String,mesh: Mesh,point: Vector3) -> MeshInstance3D:
 var visual=MeshInstance3D.new();visual.name=label;visual.mesh=mesh
 var material=Impact.accent_material();material.no_depth_test=true
 material.depth_draw_mode=BaseMaterial3D.DEPTH_DRAW_DISABLED
 visual.material_override=material;visual.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(visual);visual.global_position=point
 return visual

func light(label: String,point: Vector3,extent: float) -> MeshInstance3D:
 var quad=QuadMesh.new();quad.size=Vector2.ONE*extent
 var visual=ink(label,quad,point)
 visual.material_override.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
 visual.material_override.billboard_keep_scale=true
 visual.material_override.albedo_texture=Impact.radial_texture()
 return visual

func tint_mesh(visual: MeshInstance3D,alpha: float):
 visual.visible=alpha>.002
 visual.material_override.albedo_color=Color(color.lightened(.26),alpha)
