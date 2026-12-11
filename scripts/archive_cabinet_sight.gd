extends RefCounted
## One updated sight texture follows every painted cabinet in this field.

const FIELD_META=&"archive_cabinet_sight"
const FURNISHING=preload("res://assets/shaders/archive-cabinet.gdshader")
var area: Rect2i
var sight: Image
var texture: ImageTexture
var materials: Dictionary={}

func configure(bounds: Vector2i):
 area=Rect2i(Vector2i.ZERO,bounds)
 sight=Image.create_empty(bounds.x,bounds.y,false,Image.FORMAT_L8)
 sight.fill(Color.WHITE)
 texture=ImageTexture.create_from_image(sight)

func reaches(point: Vector3) -> bool:
 return area.has_point(Vector2i(roundi(point.x),roundi(point.z)))

func sync(limited: bool,visible: Dictionary):
 sight.fill(Color.BLACK if limited else Color.WHITE)
 if limited:
  for tile in visible:
   if area.has_point(tile):sight.set_pixelv(tile,Color.WHITE)
 texture.update(sight)

func paint(source: StandardMaterial3D) -> ShaderMaterial:
 if not materials.has(source):
  var material=ShaderMaterial.new()
  material.shader=FURNISHING
  material.set_shader_parameter("finish",source.albedo_color)
  material.set_shader_parameter("surface_roughness",source.roughness)
  material.set_shader_parameter("visible_tiles",texture)
  materials[source]=material
 return materials[source]
