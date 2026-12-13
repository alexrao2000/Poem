extends RefCounted
# Each actor owns its expression and idle clock. Defeat holds the existing
# closed-eye artwork; critical preparation carries focused brows/eyes through
# release. Brief hit flinches share the closed eyelids and pause with hit-stop.
# Atlases share UVs; a separate mouth region sets a restrained combat expression
# while the original nose remains untouched. Opponents are weak references.

const SHADER=preload("res://assets/shaders/face-blink.gdshader")
const CLOSED=preload("res://assets/art/face-features-blink-v1.png")
const FOCUSED=preload("res://assets/art/face-features-focus-v1.png")
const SERIOUS=preload("res://assets/art/face-features-serious-v1.png")
const DURATION=.105
var surface: ShaderMaterial
var interval=4.0
var clock=0.0
var closed=false
var focused=false
var serious=false
var sleeping=false
var opponent: WeakRef
var reaction_clock=0.0

func bind(face: MeshInstance3D,open_atlas: Texture2D,identity: String,iris_hex: String="",fitted_skin: ShaderMaterial=null,eye_scale=Vector2.ONE):
 surface=ShaderMaterial.new() if fitted_skin==null else fitted_skin.duplicate()
 if fitted_skin==null:surface.shader=SHADER
 surface.set_shader_parameter("open_face",open_atlas)
 surface.set_shader_parameter("closed_face",CLOSED)
 surface.set_shader_parameter("focused_face",FOCUSED)
 surface.set_shader_parameter("serious_face",SERIOUS)
 surface.set_shader_parameter("serious",false)
 surface.set_shader_parameter("focused",false)
 surface.set_shader_parameter("eyes_closed",false)
 # Only measured source cells support a private palette. Brown cell 1 needs
 # a narrower mask to preserve the similarly colored upper eyelid.
 var variant=int(face.get_parent().get_meta("face_variant",-1))
 if fitted_skin!=null:
  surface.set_shader_parameter("painted_features",true)
  surface.set_shader_parameter("portrait_cell",Vector2(variant%4,variant/4))
  surface.set_shader_parameter("portrait_eye_scale",eye_scale)
 var personalize=Color.html_is_valid(iris_hex) and variant in [0,1,6]
 surface.set_shader_parameter("personal_iris",personalize)
 surface.set_shader_parameter("warm_iris",personalize and variant==1)
 surface.set_shader_parameter("iris_tint",Color(iris_hex) if personalize else Color.WHITE)
 face.material_override=surface
 var seed_value=absi(identity.hash())
 interval=3.1+(seed_value%1700)/1000.0
 clock=.3+((seed_value/1700)%2000)/1000.0

func begin_pose(pose: String):
 reaction_clock=0.0;update(0,pose)

func update(delta: float,pose: String):
 if surface==null:return
 if sleeping:
  set_serious(false);set_focused(false);set_closed(true)
  return
 var other=opponent.get_ref() if opponent!=null else null
 var engaged=is_instance_valid(other) and other.is_inside_tree()
 set_serious((engaged or pose!="idle") and pose not in ["victory","victory_flourish"])
 if pose in ["critical_windup","critical_throw_windup","critical_edge_windup","critical_edge_release"]:set_focused(true)
 elif pose not in ["strike","throw"]:set_focused(false)
 if pose!="idle":
  clock=DURATION
  if pose in ["hit","critical_hit"]:reaction_clock+=maxf(0,delta)
  set_closed(pose=="down" or (pose in ["hit","critical_hit"] and reaction_clock<(.14 if pose=="critical_hit" else .09)))
  return
 clock=fposmod(clock+delta,interval)
 set_closed(clock<DURATION)

func set_closed(value: bool):
 if closed==value:return
 closed=value;surface.set_shader_parameter("eyes_closed",value)

func set_focused(value: bool):
 if focused==value:return
 focused=value;surface.set_shader_parameter("focused",value)

func set_serious(value: bool):
 if serious==value:return
 serious=value;surface.set_shader_parameter("serious",value)
