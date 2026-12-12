extends MeshInstance3D
## Keep the soft ground contact under the animated torso and lowest foot.
## The scene's directional light still casts the fighter's full silhouette.
const SURFACE=preload("res://assets/shaders/arena-contact-shadow.gdshader")
static var ground_quad: PlaneMesh

var fighter: Node3D
var mounted=false
var airborne=false
var arena_floor=0.0

func configure(actor: Node3D,floor_height: float,on_horse: bool,theme: String,flying: bool=false):
 fighter=actor;arena_floor=floor_height;mounted=on_horse;airborne=flying
 name="ArenaContactShadow"
 if ground_quad==null:
  ground_quad=PlaneMesh.new()
  ground_quad.size=Vector2(5.2,5.2)
 mesh=ground_quad
 cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 top_level=true
 process_priority=10
 var surface=ShaderMaterial.new()
 surface.shader=SURFACE
 surface.render_priority=-5
 if theme in ["harbor","furnace","engine"]:
  surface.set_shader_parameter("shadow_color",Color("2b211d"))
 material_override=surface
 fighter.add_child(self)
 _process(0.0)

func _process(_delta: float):
 if not fighter.is_visible_in_tree():return
 var forward=fighter.global_basis.z;forward.y=0.0
 var orientation=Basis.looking_at(forward.normalized(),Vector3.UP,true)
 var origin=fighter.global_position;origin.y=arena_floor+.018
 global_transform=Transform3D(orientation,origin)
 var surface=material_override as ShaderMaterial
 var foot_world: Vector3=fighter.ground_contact_position()
 var foot_local=orientation.transposed()*(foot_world-origin)
 if mounted:
  var spread=smoothstep(.11,.85,foot_local.y) if airborne else 0.0
  surface.set_shader_parameter("body_shape",Vector4(0.0,-.06,.69+.39*spread,1.39+.27*spread))
  surface.set_shader_parameter("body_strength",1.0-.49*spread)
 else:
  var body_world: Vector3=fighter.socket_position("recovery")
  var body_local=orientation.transposed()*(body_world-origin)
  var down=1.0-smoothstep(.23,.87,body_local.y)
  surface.set_shader_parameter("body_shape",Vector4(body_local.x,body_local.z,.54+.14*down,.64+.24*down))
 surface.set_shader_parameter("foot_shape",Vector4(foot_local.x,foot_local.z,.27,.35))
 surface.set_shader_parameter("foot_strength",1.0-smoothstep(.04,.35,foot_local.y))
