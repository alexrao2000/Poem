extends Node
## Ground the long skinned cloak during falls without lifting the body.
const Shade=preload("res://assets/models/lyra/cape_floor.gdshader")
var model: Node3D
var surfaces: Array[ShaderMaterial]=[]
var floor_y=.018

func configure(subject: Node3D,mesh: MeshInstance3D):
 model=subject
 for index in mesh.mesh.get_surface_count():
  var source=mesh.mesh.surface_get_material(index) as StandardMaterial3D
  if source==null or source.resource_name not in ["Ivory mantle","Antique gold"]:continue
  var material=ShaderMaterial.new()
  material.shader=Shade
  material.set_shader_parameter("cloth_roughness",source.roughness)
  material.set_shader_parameter("trim_metallic",source.metallic)
  mesh.set_surface_override_material(index,material)
  surfaces.append(material)

func _process(_delta):
 if not model.is_visible_in_tree():return
 var fighter=model.get_parent() as Node3D
 var next_floor=fighter.global_position.y+.018
 if is_equal_approx(next_floor,floor_y):return
 floor_y=next_floor
 for material in surfaces:material.set_shader_parameter("floor_y",floor_y)

func materials_remapped(copies: Dictionary):
 for index in surfaces.size():surfaces[index]=copies.get(surfaces[index],surfaces[index])
