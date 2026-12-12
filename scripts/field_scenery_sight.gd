extends RefCounted
## Field scenery shares a locally updated texture. Arena materials keep their own light.

const FIELD_META=&"field_scenery_sight"

var area: Rect2i
var origin: Vector2
var sight: Image
var texture: ImageTexture
var paints: Dictionary={}

func _init(board: Vector2i,world_origin: Vector3):
 area=Rect2i(Vector2i.ZERO,board)
 origin=Vector2(world_origin.x,world_origin.z)
 sight=Image.create_empty(board.x,board.y,false,Image.FORMAT_R8)
 sight.fill(Color.WHITE)
 texture=ImageTexture.create_from_image(sight)

func sync(limited: bool,visible: Dictionary,charted: Dictionary):
 sight.fill(Color.BLACK if limited else Color.WHITE)
 if limited:
  for tile in charted:
   if area.has_point(tile):sight.set_pixelv(tile,Color(.27,0,0))
  for tile in visible:
   if area.has_point(tile):sight.set_pixelv(tile,Color.WHITE)
 texture.update(sight)

func paint(source: ShaderMaterial) -> ShaderMaterial:
 if not paints.has(source):
  var material=source.duplicate() as ShaderMaterial
  bind(source,material)
 return paints[source]

func roof_paint(source: StandardMaterial3D) -> ShaderMaterial:
 if not paints.has(source):
  var material=ShaderMaterial.new()
  material.shader=preload("res://assets/shaders/field-roof.gdshader")
  bind(source,material)
 return paints[source]

func bind(source: Material,material: ShaderMaterial):
 material.set_shader_parameter("field_scenery_fog",true)
 material.set_shader_parameter("field_scenery_sight",texture)
 material.set_shader_parameter("field_scenery_origin",origin)
 material.set_shader_parameter("field_scenery_size",Vector2(area.size))
 paints[source]=material
