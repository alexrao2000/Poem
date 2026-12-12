extends MeshInstance3D
## A shallow boot or hoof impression stays where the step landed.
const SURFACE=preload("res://assets/shaders/snow-contact-print.gdshader")
const HOLD=.64
const LIFETIME=1.18
static var plane: PlaneMesh

var elapsed=0.0

func stamp(parent: Node3D,contact: Vector3,direction: Vector3,mounted: bool,index: int):
 name="SnowHoofprint" if mounted else "SnowBootprint"
 if plane==null:plane=PlaneMesh.new()
 mesh=plane
 cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var surface=ShaderMaterial.new()
 surface.shader=SURFACE;surface.render_priority=-4
 surface.set_shader_parameter("hoof",mounted)
 surface.set_shader_parameter("coverage",1.0)
 material_override=surface
 parent.add_child(self,true)
 var travel=Vector3(direction.x,0,direction.z).normalized()
 if travel==Vector3.ZERO:travel=Vector3.BACK
 var angle=0.0 if mounted else (.09 if index%2==0 else -.09)
 var axes=Basis(Vector3.UP,angle)*Basis.looking_at(travel,Vector3.UP,true)
 var size=Vector3(.27,1,.31) if mounted else Vector3(.27,1,.39)
 global_transform=Transform3D(axes.scaled_local(size),contact+Vector3.UP*.025)

func _process(delta: float):
 elapsed+=delta
 if elapsed>=LIFETIME or not is_visible_in_tree():
  queue_free();return
 if elapsed>HOLD:material_override.set_shader_parameter("coverage",1.0-smoothstep(HOLD,LIFETIME,elapsed))
