extends Node3D
# Original arrows, throws and spell presentations follow an explicit arc.
# Physical flights track the leading tip to contact, with the shaft behind it.
# Launch advances the tip from the hand so the shaft begins near the grip.
# Missed shots follow the arrival tangent beyond the target. Magic fades out
# along that final stretch, including its wake.

const Spell=preload("res://scripts/combat_spell.gd")
const WeaponBlades=preload("res://scripts/weapon_blades.gd")
const ARROW_LENGTH=.72
const LANCE_SHAFT_LENGTH=1.3
const LANCE_TIP_LENGTH=.12
const FLIGHT_TRACE=preload("res://assets/shaders/arrow-trace.gdshader")
const ARROW_TRACE_LENGTH=1.30
const ARROW_TRACE_WIDTH=.043
const LANCE_TRACE_LENGTH=1.05
const LANCE_TRACE_WIDTH=.055
const LANCE_GLINT_COLOR=Color("e1f1eb")
const AXE_PIVOT=Vector3(0,0,-.29)
const AXE_TURNS=1.0
const SPELL_BODY_OPACITY=.75
const SPELL_GLOW_OPACITY=.35
const DEFAULT_WAKE={"span":.28,"width":.11,"opacity":.45}
const ELEMENTAL_WAKES={
 "ember":{"span":.22,"width":.135,"opacity":.52},
 "gale":{"span":.35,"width":.16,"opacity":.38},
 "thunder":{"span":.18,"width":.072,"opacity":.58},
 Spell.INK_THUNDER:{"span":.21,"width":.092,"opacity":.57},
 Spell.LAMPLIGHT:{"span":.26,"width":.23,"opacity":.55},
 Spell.MOTHLIGHT:{"span":.31,"width":.14,"opacity":.34},
}
static var shaft_meshes: Array[CylinderMesh]=[null,null]
static var arrow_tip: ArrayMesh
static var feather_mesh: ArrayMesh
static var axe_head: ArrayMesh
static var axe_shaft: CylinderMesh
static var spell_core: SphereMesh
static var spell_halo: QuadMesh
static var trace_strip: ArrayMesh
static var lance_glint_mesh: QuadMesh
var origin=Vector3.ZERO
var destination=Vector3.ZERO
var arc=0.0
var progress=0.0
var travel_end=1.0
var kind="bow"
var spell=""
var body: Node3D
var flight_trace: MeshInstance3D
var trace_distance=0.0
var trace_tail=0.0
var lance_glint: MeshInstance3D
var wake: MeshInstance3D
var wake_color=Color.WHITE
var wake_shape=DEFAULT_WAKE
var motion: Tween
var moth_wings: Array[MeshInstance3D]=[]
var launch_up=Vector3.UP
var visual_scale=1.0
var axe_tip=Vector3.ZERO
var axe_release_basis=Basis.IDENTITY
var axe_has_release_basis=false
var miss_floor=INF
var accepts_landing: Callable
var settling=false
var shield_rebound=false

func launch(from: Vector3,to: Vector3,weapon: String,duration=.23,spell_id="",appearance={},miss=false,source: Node3D=null,size=1.0,show_flight_trace=true) -> Tween:
 name="CombatProjectile";origin=from;destination=to;kind=weapon;spell=spell_id
 visual_scale=maxf(.01,size)
 global_basis=Basis.IDENTITY
 var bow_arc=lerpf(.14,.43,smoothstep(4.5,8.7,from.distance_to(to)))
 arc=(bow_arc if kind=="bow" else .31 if kind=="axe" else .08 if kind=="lance" else .04)*visual_scale
 trace_tail=(ARROW_LENGTH if kind=="bow" else LANCE_SHAFT_LENGTH+LANCE_TIP_LENGTH)*visual_scale
 body=Node3D.new();body.name="FlightBody";body.scale=Vector3.ONE*visual_scale;add_child(body)
 if kind=="axe":
  if is_instance_valid(source) and source.has_node("TrailTip"):
   var scale_value=source.global_basis.get_scale()
   var copy=source.duplicate(0);copy.name="HeldAxe";body.add_child(copy);copy.show()
   axe_tip=(source.get_node("TrailTip").position-AXE_PIVOT)*scale_value
   copy.transform=Transform3D(Basis.from_scale(scale_value),-AXE_PIVOT*scale_value)
   origin=source.to_global(AXE_PIVOT)
   axe_release_basis=source.global_basis.orthonormalized()
   axe_has_release_basis=true
  else:
   axe_tip=axe_geometry(body,appearance)
 elif kind=="lance" and is_instance_valid(source) and source.has_node("TrailTip"):
  # Snapshot the fitted held weapon before its actor is recovered or removed.
  # The tip is the flight origin; geometry, materials and roll survive release.
  var tip=source.get_node("TrailTip").position;var scale_value=source.global_basis.get_scale()
  var copy=source.duplicate(0);copy.name="HeldSpear";body.add_child(copy);copy.show()
  copy.transform=Transform3D(Basis.from_scale(scale_value),-tip*scale_value)
  origin=source.to_global(tip);launch_up=source.global_basis.y.normalized()
  var shaft=source.get_node_or_null("LanceShaft") as MeshInstance3D
  if shaft!=null:
   var shaft_box=shaft.transform*shaft.get_aabb()
   trace_tail=(shaft_box.end.z-tip.z)*scale_value.z*visual_scale
 elif kind in ["bow","lance"]:
  var reach=physical_geometry(body,kind,appearance)
  for part in body.get_children():part.position.z+=reach
  origin=from+from.direction_to(to)*minf(reach*visual_scale,from.distance_to(to)*.5)
 else:
  var colors=Spell.palette(spell)
  if spell==Spell.LAMPLIGHT:
   var edge=piece(body,Spell.lamplight_edge(),colors.core,true);edge.name="LamplightEdge"
   var echo=piece(body,Spell.lamplight_edge(),colors.accent,true);echo.name="LamplightEcho"
   echo.position.z=.07;echo.scale=Vector3(1.30,1.12,1.16)
  elif spell==Spell.MOTHLIGHT:
   for index in 3:
    var size_factor=1.0-index*.11
    var at=Vector3((index-1)*.21,.13*cos(index*2.5),.14*index)
    for side in [-1,1]:
     var wing=piece(body,Spell.moth_wing(),colors.core if index==0 else colors.accent,true)
     wing.name="MothWing"+str(moth_wings.size());wing.position=at
     wing.scale=Vector3(side*size_factor,size_factor,size_factor)
     moth_wings.append(wing)
  elif spell=="gale":
   var shape=Spell.crescent()
   for i in range(3):
    var ring=piece(body,shape,colors.accent,true);ring.name="WindCrescent"+str(i)
    ring.rotation=Vector3(.5,0,i*TAU/3);ring.position.z=(i-1)*.08
  elif Spell.is_thunder(spell):
   var shape=Spell.bolt()
   for i in range(2):
    var bolt=piece(body,shape,colors.core if i==0 else colors.accent,true);bolt.name="ThunderBolt"+str(i);bolt.rotation.z=i*PI/2
   if spell==Spell.INK_THUNDER:
    for i in 4:
     var leaf=piece(body,Spell.folded_leaf(),colors.core if i%2==0 else colors.wake,true)
     var angle=float(i)*TAU/4+.19
     leaf.name="FoldedLeaf%d"%i
     leaf.position=Vector3(cos(angle)*.24,sin(angle)*.24,-.07+i*.095)
     leaf.rotation=Vector3(.21,angle*.7,angle)
  else:
   if spell_core==null:
    spell_core=SphereMesh.new();spell_core.radius=.14;spell_core.height=.28;spell_core.radial_segments=12;spell_core.rings=6
   var core=piece(body,spell_core,colors.core,true);core.name="EmberCore" if spell=="ember" else "SpellCore"
   core.scale=Vector3(.85,.85,1.45) if spell=="ember" else Vector3.ONE
  if spell_halo==null:
   spell_halo=QuadMesh.new();spell_halo.size=Vector2.ONE*.6
  var halo=piece(body,spell_halo,colors.accent,true);halo.name="SpellGlow"
  halo.material_override.albedo_texture=preload("res://scripts/combat_impact.gd").radial_texture()
  halo.material_override.albedo_color.a=SPELL_GLOW_OPACITY;halo.material_override.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED;halo.material_override.billboard_keep_scale=true
  wake=MeshInstance3D.new();wake.name="SpellWake";wake_color=colors.wake
  wake_shape=ELEMENTAL_WAKES.get(spell,DEFAULT_WAKE)
  var surface=StandardMaterial3D.new();surface.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  surface.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA;surface.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
  surface.cull_mode=BaseMaterial3D.CULL_DISABLED;surface.vertex_color_use_as_albedo=true;surface.vertex_color_is_srgb=true;surface.disable_fog=true
  wake.material_override=surface;wake.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(wake)
 var tangent=destination-origin-Vector3.UP*PI*arc
 travel_end=1.0+minf(.35,.9/maxf(tangent.length(),.001)) if miss else 1.0
 if show_flight_trace and kind in ["bow","lance"]:
  build_flight_trace()
  if kind=="lance":build_lance_glint()
 _process(0)
 motion=create_tween();motion.tween_property(self,"progress",travel_end,duration*travel_end).set_trans(Tween.TRANS_LINEAR)
 motion.tween_callback(finish_flight.bind(miss))
 return motion

func finish_flight(miss: bool):
 _process(0)
 if kind=="bow" and shield_rebound and not miss:
  rebound_from_shield()
  return
 var forward=destination-origin
 forward.y=0
 if not miss or kind!="bow" or not is_finite(miss_floor) or global_position.y<=miss_floor or forward.is_zero_approx():
  queue_free()
  return
 var start=global_position
 var distance=clampf((start.y-miss_floor)*1.13,.62,1.72)
 var step=forward.normalized()*distance
 var shoulder=start+step*.64-Vector3.UP*.045
 var landing=start+step
 landing.y=miss_floor-.025
 if accepts_landing.is_valid() and not accepts_landing.call(landing):
  queue_free()
  return
 settling=true
 set_process(false)
 var settle=create_tween()
 settle.tween_method(func(weight):
  var incoming=start.lerp(shoulder,weight)
  var outgoing=shoulder.lerp(landing,weight)
  global_position=incoming.lerp(outgoing,weight)
  body.look_at(global_position+outgoing-incoming,Vector3.UP),0.0,1.0,.16)
 var direction=(landing-shoulder).normalized()
 settle.tween_method(func(weight):
  var tremor=sin(weight*TAU*2.0)*.10*(1.0-weight)
  body.look_at(global_position+direction+Vector3.UP*tremor,Vector3.UP),0.0,1.0,.18)
 settle.tween_interval(.90)
 settle.tween_callback(queue_free)

func rebound_from_shield():
 settling=true
 name="ShieldArrowRebound"
 set_process(false)
 var start=global_position
 var reverse=Vector3(origin.x-start.x,0,origin.z-start.z).normalized()
 var initial=body.global_basis
 var drift=reverse*.42+Vector3.BACK*.76
 var motion_axis=Vector3.UP.cross(drift).normalized()
 var tumble=func(weight: float):
  var lift=.62*weight-1.22*weight*weight
  global_position=start+drift*weight+Vector3.UP*lift
  body.global_basis=initial.rotated(motion_axis,weight*PI*1.45)
 var rebound=create_tween()
 rebound.tween_method(tumble,0.0,1.0,.29)
 rebound.tween_callback(queue_free)

static func physical_geometry(parent: Node3D,weapon: String,appearance={}) -> float:
 var is_arrow=weapon=="bow"
 var length=ARROW_LENGTH if is_arrow else LANCE_SHAFT_LENGTH
 var shaft_index=int(not is_arrow)
 var shaft=shaft_meshes[shaft_index]
 if shaft==null:
  shaft=CylinderMesh.new();shaft.height=length
  shaft.top_radius=.012 if is_arrow else .021;shaft.bottom_radius=shaft.top_radius;shaft.radial_segments=8
  shaft_meshes[shaft_index]=shaft
 var pole=piece(parent,shaft,Color(appearance.get("grip","78604a")) if weapon=="lance" else Color("78604a"));pole.name="Shaft";pole.rotation.x=PI/2
 var tip_mesh: ArrayMesh
 if is_arrow:
  if arrow_tip==null:arrow_tip=WeaponBlades.spear(-length*.5+.10,-length*.5,-length*.5-.075,.04)
  tip_mesh=arrow_tip
 else:
  tip_mesh=WeaponBlades.spear(-length*.5+.10,-length*.5,-length*.5-LANCE_TIP_LENGTH,float(appearance.get("width",.065)))
 var tip=piece(parent,tip_mesh,Color(appearance.get("steel","d5dce1")) if weapon=="lance" else Color("d5dce1"));tip.name="Tip"
 if is_arrow:
  if feather_mesh==null:
   var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
   for p in [Vector3(0,0,.20),Vector3(.075,0,.34),Vector3(0,0,.34)]:surface.add_vertex(p)
   surface.generate_normals();feather_mesh=surface.commit()
  var feather_material: Material
  for angle in [0,TAU/3,TAU*2/3]:
   var feather=piece(parent,feather_mesh,Color("c5d1c9"));feather.rotation.z=angle
   if feather_material==null:feather_material=feather.material_override
   else:feather.material_override=feather_material
 return -tip.mesh.get_aabb().position.z

static func axe_geometry(parent: Node3D,appearance: Dictionary) -> Vector3:
 if axe_shaft==null:
  axe_shaft=CylinderMesh.new();axe_shaft.height=.90;axe_shaft.top_radius=.029;axe_shaft.bottom_radius=.029;axe_shaft.radial_segments=8
  axe_head=WeaponBlades.hatchet()
 var shaft=piece(parent,axe_shaft,Color(appearance.get("grip","53443f")))
 shaft.name="AxeShaft";shaft.rotation.x=PI/2.0;shaft.position=Vector3(0,0,-.35)-AXE_PIVOT
 var head=piece(parent,axe_head,Color(appearance.get("steel","bacbce")))
 head.name="AxeBlade";head.position=-AXE_PIVOT;head.scale.x=float(appearance.get("width",.9))
 var points: PackedVector3Array=axe_head.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
 var tip=points[0]
 for point in points:
  if point.z<tip.z or (is_equal_approx(point.z,tip.z) and point.x<tip.x):tip=point
 return head.position+tip*head.scale

func point_at(t: float) -> Vector3:
 t=clampf(t,0,travel_end)
 if t>1:return destination+(destination-origin-Vector3.UP*PI*arc)*(t-1)
 return origin.lerp(destination,t)+Vector3.UP*sin(t*PI)*arc

func _process(_dt):
 if body==null:return
 global_position=point_at(progress)
 var direction=destination-origin+Vector3.UP*cos(minf(progress,1.0)*PI)*PI*arc
 if kind=="axe":body.position=Vector3.ZERO
 if direction.length_squared()>.0001:
  body.look_at(global_position+direction,Vector3.FORWARD if direction.normalized().cross(launch_up).length_squared()<.001 else launch_up)
 if kind=="axe":
  body.rotate_object_local(Vector3.RIGHT,progress*TAU*AXE_TURNS)
  if axe_has_release_basis and progress<.33:
   var rotation=axe_release_basis.get_rotation_quaternion().slerp(body.global_basis.get_rotation_quaternion(),smoothstep(0.0,.33,progress))
   body.global_basis=Basis(rotation).scaled(Vector3.ONE*visual_scale)
  body.position=-(body.basis*axe_tip)*smoothstep(.55,1.0,progress)
 if kind=="magic" and spell=="gale":body.rotate_object_local(Vector3.FORWARD,progress*TAU*2)
 if kind=="magic" and spell==Spell.INK_THUNDER:body.rotate_object_local(Vector3.FORWARD,progress*TAU*.75)
 if kind=="magic" and spell==Spell.LAMPLIGHT:body.rotate_object_local(Vector3.FORWARD,lerpf(-.40,.38,progress))
 for index in moth_wings.size():
  var wing=moth_wings[index]
  wing.rotation.y=signf(wing.scale.x)*(.22+.91*sin(TAU*progress*3.1+int(index/2)*1.46))
 if flight_trace!=null:update_flight_trace()
 if lance_glint!=null:
  var glint_alpha=.56*smoothstep(.03,.26,progress)*(1.0-smoothstep(.78,travel_end,progress))
  lance_glint.global_position=global_position+direction.normalized()*.022*visual_scale
  lance_glint.material_override.albedo_color.a=glint_alpha
 if wake!=null:
  update_wake(direction.normalized())
  if travel_end>1.0:
   var opacity=1.0-smoothstep(1.0,travel_end,progress)
   wake.material_override.albedo_color.a=opacity
   for part in body.get_children():
    part.material_override.albedo_color.a=(SPELL_GLOW_OPACITY if part.name=="SpellGlow" else SPELL_BODY_OPACITY)*opacity

func build_flight_trace():
 if trace_strip==null:
  var strip=SurfaceTool.new()
  strip.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
  for step in 13:
   for side in [0.0,1.0]:
    var uv=Vector2(step/12.0,side)
    strip.set_uv(uv);strip.add_vertex(Vector3(uv.x,uv.y,0))
  trace_strip=strip.commit()
 var travel=destination-origin
 trace_distance=maxf(travel.length(),.001)
 var surface=ShaderMaterial.new()
 surface.shader=FLIGHT_TRACE
 surface.set_shader_parameter("travel",travel)
 surface.set_shader_parameter("arc",arc)
 surface.set_shader_parameter("half_width",(ARROW_TRACE_WIDTH if kind=="bow" else LANCE_TRACE_WIDTH)*visual_scale)
 if kind=="lance":surface.set_shader_parameter("tint",LANCE_GLINT_COLOR)
 flight_trace=MeshInstance3D.new()
 flight_trace.name="ArrowTrace" if kind=="bow" else "LanceTrace"
 flight_trace.mesh=trace_strip
 flight_trace.material_override=surface
 flight_trace.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 flight_trace.top_level=true
 add_child(flight_trace)
 flight_trace.global_transform=Transform3D(Basis.IDENTITY,origin)
 var bounds=AABB(Vector3.ZERO,Vector3.ZERO).expand(travel).expand(point_at(travel_end)-origin)
 flight_trace.custom_aabb=bounds.merge(AABB(bounds.position+Vector3.UP*arc,bounds.size)).grow(.12*visual_scale)

func update_flight_trace():
 var head=progress-trace_tail/trace_distance
 flight_trace.visible=head>0 and progress<travel_end
 if not flight_trace.visible:return
 var length=ARROW_TRACE_LENGTH if kind=="bow" else LANCE_TRACE_LENGTH
 var span=Vector2(maxf(0.0,head-length*visual_scale/trace_distance),head)
 var fade_start=.92 if travel_end==1.0 else lerpf(1.0,travel_end,.25)
 var strength=.73 if kind=="bow" else .60
 var opacity=strength*smoothstep(0.0,.29*visual_scale,head*trace_distance)*(1.0-smoothstep(fade_start,travel_end,progress))
 flight_trace.material_override.set_shader_parameter("span",span)
 flight_trace.material_override.set_shader_parameter("opacity",opacity)

func build_lance_glint():
 if lance_glint_mesh==null:
  lance_glint_mesh=QuadMesh.new();lance_glint_mesh.size=Vector2.ONE*.245
 lance_glint=piece(self,lance_glint_mesh,LANCE_GLINT_COLOR,true)
 lance_glint.name="LanceGlint"
 lance_glint.scale=Vector3.ONE*visual_scale
 var material=lance_glint.material_override
 material.albedo_texture=preload("res://scripts/combat_impact.gd").radial_texture()
 material.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED;material.billboard_keep_scale=true
 material.depth_draw_mode=BaseMaterial3D.DEPTH_DRAW_DISABLED

func update_wake(direction: Vector3):
 var span=minf(progress,wake_shape.span)
 if span<.0001:wake.hide();return
 var up=Vector3.UP-direction*direction.dot(Vector3.UP)
 if up.length_squared()<.001:up=Vector3.RIGHT-direction*direction.dot(Vector3.RIGHT)
 up=up.normalized();var axes=[up,direction.cross(up).normalized()]
 var vertices=PackedVector3Array()
 var colors=PackedColorArray()
 var width=wake_shape.width*visual_scale;var opacity=wake_shape.opacity
 for step in range(8):
  var t0=step/8.0;var t1=(step+1)/8.0
  var a=point_at(progress-span*t0);var b=point_at(progress-span*t1)
  var width0=width*(1-t0);var width1=width*(1-t1)
  for axis in axes:
   for side in [-1,1]:
    var points=[to_local(a),to_local(a+axis*width0*side),to_local(b+axis*width1*side),to_local(b)]
    var alpha=[opacity*pow(1-t0,1.3),0.0,0.0,opacity*pow(1-t1,1.3)]
    for triangle in [[0,1,2],[0,2,3]]:
     if (points[triangle[1]]-points[triangle[0]]).cross(points[triangle[2]]-points[triangle[0]]).length_squared()<1e-15:continue
     for index in triangle:
      var color=wake_color
      color.a=alpha[index]
      vertices.append(points[index])
      colors.append(color)
 if vertices.is_empty():
  wake.hide()
  return
 var arrays=[]
 arrays.resize(Mesh.ARRAY_MAX)
 arrays[Mesh.ARRAY_VERTEX]=vertices
 arrays[Mesh.ARRAY_COLOR]=colors
 var mesh=wake.mesh as ArrayMesh
 if mesh==null:mesh=ArrayMesh.new()
 else:mesh.clear_surfaces()
 mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
 if wake.mesh==null:wake.mesh=mesh
 wake.show()

static func piece(parent: Node3D,mesh: Mesh,color: Color,unlit=false) -> MeshInstance3D:
 var node=MeshInstance3D.new();node.mesh=mesh
 var material=StandardMaterial3D.new();material.albedo_color=color;material.roughness=.65
 material.cull_mode=BaseMaterial3D.CULL_DISABLED
 if unlit:
  material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  material.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA;material.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
  material.albedo_color.a=SPELL_BODY_OPACITY;material.disable_fog=true
  if mesh is SphereMesh:material.cull_mode=BaseMaterial3D.CULL_BACK
  node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 node.material_override=material;parent.add_child(node);return node
