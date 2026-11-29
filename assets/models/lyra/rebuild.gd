extends Node3D
## Bind the new Blender geometry to the existing animation skeleton by bone
## name. Rebuilding inverse binds against the live rig preserves its rest axes.

const ART=preload("res://assets/models/lyra/lyra.glb")
const FallFit=preload("res://scripts/authored_fall_fit.gd")
const Gaze=preload("res://scripts/authored_gaze.gd")
const FACE=preload("res://assets/models/lyra/face.gdshader")

static var authored_mesh: Mesh
static var joint_names: PackedStringArray
var rig: Skeleton3D

func configure_unit_identity(unit: Dictionary) -> String:
 if not str(unit.get("promotion","")).is_empty():
  return "Lyra’s Blender model is fitted to her base outfit."
 return configure_identity(unit.get("id",""))

func configure_identity(id: String) -> String:
 if id!="lyra":return "The Blender outfit is fitted to Lyra."
 rig=get_parent().get_node("Rig/Armature/Skeleton3D")
 if authored_mesh==null:
  var scene=ART.instantiate()
  var mesh=scene.find_children("*","MeshInstance3D",true,false)[0] as MeshInstance3D
  var source_rig=mesh.get_node(mesh.skeleton) as Skeleton3D
  authored_mesh=mesh.mesh
  for index in mesh.skin.get_bind_count():
   var joint=mesh.skin.get_bind_name(index)
   if joint.is_empty():joint=source_rig.get_bone_name(mesh.skin.get_bind_bone(index))
   joint_names.append(joint)
  scene.free()
 var skin=Skin.new()
 for joint in joint_names:
  var bone=rig.find_bone(joint)
  if bone<0:return "Blender skin joint is absent from the combat rig: "+joint
  skin.add_named_bind(joint,rig.get_bone_global_rest(bone).affine_inverse())
 for child in rig.get_children():
  if child is MeshInstance3D:child.hide()
 var body=MeshInstance3D.new()
 body.name="LyraBlenderMesh"
 body.mesh=authored_mesh;body.skin=skin;body.skeleton=NodePath("..")
 body.extra_cull_margin=.65
 for index in authored_mesh.get_surface_count():
  var source=authored_mesh.surface_get_material(index) as StandardMaterial3D
  if source!=null and source.resource_name=="LyraFace":
   # Paint blends into the sculpt at the temples and remains legible under hair.
   var face=ShaderMaterial.new()
   face.shader=FACE;face.set_shader_parameter("face_map",source.albedo_texture)
   body.set_surface_override_material(index,face)
 rig.add_child(body)
 var model=get_parent()
 model.set_meta("character_identity","lyra")
 model.set_meta("blender_rebuild",true)
 var gaze=Gaze.new();gaze.name="GazeDriver";add_child(gaze);gaze.configure(model,rig)
 return ""

func configure_animations(player: AnimationPlayer) -> String:
 return FallFit.apply(player,"recruit:lyra")
