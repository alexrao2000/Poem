extends Node3D
## The staff flashes in place, then a seal opens under the recipient. The HP
## reveal waits for the seal. Both effects stay anchored to their own subjects.

signal arrived
const Impact=preload("res://scripts/combat_impact.gd")
const FloatingText=preload("res://scripts/combat_text.gd")
const StaffSeals=preload("res://scripts/staff_seals.gd")
const INVOCATION_TIME=.28
const RECOVERY_TINT=Color("a0e6c0")
const PALE_TINT=Color("f7efca")
const RESISTED="Resisted"
const WARD="Ward"
const REPAIR="Mend gear"
const WARD_TINT=StaffSeals.WARD_TINT

static var seal_mesh: ArrayMesh
var has_arrived=false
var resisted=false
var repairing=false
var custom_seal=false
var origin=Vector3.ZERO
var destination=Vector3.ZERO
var ground_point=Vector3.ZERO
var number_offset=Vector3.ZERO
var crystal=RECOVERY_TINT
var seal_tint=PALE_TINT
var source_spark: MeshInstance3D
var seal: MeshInstance3D
var glow: MeshInstance3D
var column: MeshInstance3D
var ward_crest: MeshInstance3D
var motes: Array[MeshInstance3D]=[]
var amount: FloatingText
var motion: Tween
var recipient: WeakRef

func follow_recipient(actor: Node3D):recipient=weakref(actor)

func place_number_beside(offset: Vector3):
 number_offset=offset
 amount.anchor=destination+number_offset
 amount.pixel_size=.0044

static func make_seal() -> ArrayMesh:
 if seal_mesh!=null:return seal_mesh
 var surface=SurfaceTool.new()
 surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 for band in [[.475,.492,36],[.391,.403,36],[.295,.311,8]]:
  for index in range(band[2]):
   var a=index*TAU/band[2];var b=(index+1)*TAU/band[2]
   var left=Vector3(cos(a),0,sin(a));var right=Vector3(cos(b),0,sin(b))
   for point in [left*band[0],right*band[0],right*band[1],left*band[0],right*band[1],left*band[1]]:
    surface.add_vertex(point)
 for index in range(8):
  var angle=index*TAU/8
  var outward=Vector3(cos(angle),0,sin(angle));var across=Vector3(-outward.z,0,outward.x)
  for point in [outward*.560,outward*.515-across*.025,outward*.504,outward*.560,outward*.504,outward*.515+across*.025]:
   surface.add_vertex(point)
 seal_mesh=surface.commit()
 return seal_mesh

func light(size_value: float,color: Color) -> MeshInstance3D:
 var mesh=MeshInstance3D.new();var quad=QuadMesh.new();quad.size=Vector2.ONE*size_value;mesh.mesh=quad
 var material=Impact.accent_material();material.albedo_texture=Impact.radial_texture()
 material.albedo_color=color;material.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED;material.billboard_keep_scale=true
 mesh.material_override=material;mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(mesh)
 return mesh

func play_staff_flash(point: Vector3,hue: Color) -> Tween:
 name="GatherLightFlash"
 source_spark=light(.76,hue)
 source_spark.name="StaffInvocation";source_spark.global_position=point
 paint_staff_flash(0)
 motion=create_tween()
 motion.tween_method(paint_staff_flash,0.0,1.0,INVOCATION_TIME)
 motion.finished.connect(queue_free)
 return motion

func play_ground_mark(point: Vector3,hue: Color,invocation: String) -> Tween:
 prepare(point+Vector3.UP*.12,point,point,true,hue,invocation)
 invoke(0.0)
 motion=create_tween()
 motion.tween_method(invoke,0.0,1.0,.30)
 motion.tween_method(func(weight):paint_seal(1.0+weight*.22,(1.0-weight)*.74,hue),0.0,1.0,.32)
 motion.finished.connect(queue_free)
 return motion

func prepare(from: Vector3,to: Vector3,ground: Vector3,has_staff: bool,hue: Color,invocation=""):
 origin=from;destination=to;ground_point=ground;crystal=hue
 if has_staff:
  source_spark=light(.48,hue)
  source_spark.name="StaffInvocation"
  source_spark.global_position=origin
 var mark=StaffSeals.for_invocation(invocation)
 custom_seal=mark!=null
 if custom_seal and not HOSTILE_TINTS.has(invocation):seal_tint=hue.lerp(PALE_TINT,.48)
 seal=MeshInstance3D.new();seal.name="RecoverySeal";seal.mesh=mark if custom_seal else make_seal()
 seal.material_override=Impact.accent_material()
 seal.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(seal)
 seal.global_position=ground_point+Vector3.UP*.055

const HOSTILE_TINTS={"Silence":Color("b398e1"),"Freeze":Color("8edcf2"),"Sleep":Color("848fc9"),"Discord":Color("e9ab9d"),"Wither":Color("d296b2"),"Draw in":Color("b6d2f2")}

static func invocation_tint(invocation: String) -> Color:
 if invocation==RESISTED:return Color("b7cad9")
 if invocation==REPAIR:return Color("e9a575")
 if invocation==WARD:return WARD_TINT
 return HOSTILE_TINTS.get(invocation,RECOVERY_TINT)

static func repair_contact(actor: Node3D,kind: String,equipped: bool) -> Vector3:
 if equipped:
  if kind=="bow":
   var grip=actor.find_child("BowGrip",true,false) as Node3D
   if grip!=null:return grip.global_position
  var edge: PackedVector3Array=actor.weapon_trail_points()
  if edge.size()==2:return edge[0].lerp(edge[1],.34)
  return actor.socket_position("projectile")
 return actor.socket_position("impact")-Vector3.UP*.27+actor.global_basis.z.normalized()*.30

func play(from: Vector3,to: Vector3,ground: Vector3,healing: int,hue=RECOVERY_TINT,invocation="") -> Tween:
 name="CombatHeal"
 resisted=invocation==RESISTED
 repairing=invocation==REPAIR
 var tint=invocation_tint(invocation)
 var hostile=HOSTILE_TINTS.has(invocation)
 seal_tint=tint.lightened(.34) if hostile else PALE_TINT
 prepare(from,to,ground,true,tint if hostile or repairing or invocation==WARD else hue,invocation)
 if resisted or repairing:seal.hide()
 if invocation==WARD:
  ward_crest=MeshInstance3D.new();ward_crest.name="WardCrest";ward_crest.mesh=seal.mesh
  ward_crest.material_override=Impact.accent_material()
  ward_crest.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  add_child(ward_crest);ward_crest.hide()
 glow=light(1.03,tint);glow.global_position=destination;glow.hide()
 column=light(1.10,seal_tint);column.global_position=destination;column.hide()
 for index in range(6 if repairing else 12):
  var size_value=.06 if repairing else .11 if index%3 else .17
  var mote=light(size_value,seal_tint)
  mote.hide()
  motes.append(mote)
 amount=FloatingText.new();amount.name="Recovery";amount.text=invocation.to_upper() if not invocation.is_empty() else "+"+str(healing);amount.font_size=52 if not invocation.is_empty() else 80;amount.pixel_size=.0055
 amount.billboard=BaseMaterial3D.BILLBOARD_ENABLED;amount.modulate=tint.lightened(.3);amount.outline_modulate=Color("263e36");amount.outline_size=14;amount.no_depth_test=true
 add_child(amount);amount.follow(get_viewport().get_camera_3d(),destination);amount.hide()
 invoke(0)
 motion=create_tween()
 motion.tween_method(invoke,0.0,1.0,INVOCATION_TIME)
 motion.tween_callback(func():bloom(0);confirm_recovery())
 motion.tween_method(bloom,0.0,1.0,.68)
 motion.finished.connect(queue_free)
 return motion

func paint_staff_flash(progress: float):
 var spark=sin(PI*clampf(progress*1.43,0,1))
 source_spark.scale=Vector3.ONE*(.30+.84*progress)
 source_spark.material_override.albedo_color.a=spark*.94

func invoke(progress: float):
 if source_spark!=null:paint_staff_flash(progress)
 var reveal=smoothstep(.24,1.0,progress)
 paint_seal(.65+.35*reveal,.74*reveal,crystal.lerp(PALE_TINT,.45*reveal))

func confirm_recovery():
 if source_spark!=null:source_spark.hide()
 has_arrived=true
 arrived.emit()

func paint_seal(radius: float,opacity: float,tint: Color):
 seal.scale=Vector3.ONE*radius
 tint.a=opacity
 seal.material_override.albedo_color=tint

func bloom(progress: float):
 var actor=recipient.get_ref() if recipient!=null else null
 if is_instance_valid(actor):
  destination=actor.socket_position("recovery")
 amount.anchor=destination+number_offset
 amount.show();amount.rise=.5+progress*.45;amount.modulate.a=1-smoothstep(.65,1.0,progress)
 if resisted:return
 if repairing:
  repair_sparks(progress)
  return
 paint_seal(1.0+progress*.30,(1.0-progress)*.85,seal_tint)
 seal.rotation.y=progress*.42
 if ward_crest!=null:raise_ward_crest(progress)
 var envelope=sin(PI*clampf(.18+progress*1.04,0,1))
 glow.show();glow.global_position=destination;glow.scale=Vector3.ONE*(.68+progress*.49)
 glow.material_override.albedo_color.a=envelope*.47
 column.show()
 column.global_position=ground_point.lerp(destination,.65)+Vector3.UP*(.52+progress*.38)
 column.scale=Vector3(.48+progress*.25,1.54+progress*.67,1)
 column.material_override.albedo_color.a=envelope*.32
 for index in range(motes.size()):
  var t=fposmod(progress+float(index)/motes.size(),1.0)
  var angle=index*2.39996+progress*1.05
  var horizontal=Vector3(cos(angle),0,sin(angle))*(.39+.15*t)
  motes[index].show()
  motes[index].global_position=ground_point.lerp(destination,t*.75)+horizontal+Vector3.UP*(.10+1.21*t)
  motes[index].material_override.albedo_color.a=sin(t*PI)*(1-progress)*.92

func repair_sparks(progress: float):
 glow.show()
 glow.global_position=destination
 glow.scale=Vector3.ONE*lerpf(.26,.53,progress)
 glow.material_override.albedo_color.a=.84*(1.0-smoothstep(.05,.63,progress))
 for index in motes.size():
  var angle=index*2.39996
  var travel=Vector3(cos(angle)*.37,.23+sin(angle)*.22,sin(angle)*.28)
  var mote=motes[index]
  mote.show()
  mote.global_position=destination+travel*progress-Vector3.UP*(.18*progress*progress)
  mote.material_override.albedo_color.a=(1.0-progress)*.93

func raise_ward_crest(progress: float):
 var rise=smoothstep(0,.48,progress)
 var toward=Vector3.BACK
 var camera=get_viewport().get_camera_3d()
 if camera!=null:
  toward=(camera.global_position-ground_point).slide(Vector3.UP).normalized()
 var height=maxf(.90,destination.y-ground_point.y)*.91
 ward_crest.show()
 ward_crest.global_position=ground_point+toward*(.49*rise)+Vector3.UP*(.10+rise*height)
 ward_crest.rotation=Vector3(PI*.5*rise,atan2(toward.x,toward.z),0)
 ward_crest.scale=Vector3.ONE*lerpf(.98,1.46,rise)
 var color=WARD_TINT.lerp(PALE_TINT,.32)
 color.a=.82*smoothstep(.015,.22,progress)*(1.0-smoothstep(.64,1.0,progress))
 ward_crest.material_override.albedo_color=color
