extends Node3D
## The mill advances while its tactical map or arena is visible.

const Architecture=preload("res://scripts/architecture.gd")
const RADIANS_PER_SECOND=.28
const SEAMS=[0.0,.075,.47,.53,.91,1.0]
const LINEN=Color("d6c298")
const HEM=Color("b09b75")
const PANELS=[HEM,LINEN,Color("c5b28c"),LINEN,HEM]
static var canvas: ArrayMesh
static var canvas_paint: StandardMaterial3D

func _process(delta: float):
 if not is_visible_in_tree():return
 rotation.z=fposmod(rotation.z+delta*RADIANS_PER_SECOND,TAU)

static func sail_shape() -> ArrayMesh:
 if canvas!=null:return canvas
 var tool=SurfaceTool.new()
 tool.begin(Mesh.PRIMITIVE_TRIANGLES)
 for column in range(SEAMS.size()-1):
  var left: float=SEAMS[column]
  var right: float=SEAMS[column+1]
  var color: Color=PANELS[column]
  for row in range(6):
   var bottom=float(row)/6.0
   var top=float(row+1)/6.0
   var points=[sail_point(left,bottom),sail_point(right,bottom),sail_point(right,top),sail_point(left,top)]
   var normal=(points[1]-points[0]).cross(points[3]-points[0])
   Architecture.quad(tool,points,normal,color.darkened(.012*float((row+column)%3)))
 canvas=tool.commit()
 return canvas

static func sail_point(span: float,height: float) -> Vector3:
 var fullness=sin(span*PI)*sin(height*PI)
 return Vector3((span-.5)*.274,(height-.5)*1.15,fullness*.052)

static func sail_material() -> StandardMaterial3D:
 if canvas_paint==null:
  canvas_paint=Architecture.material().duplicate()
  canvas_paint.cull_mode=BaseMaterial3D.CULL_DISABLED
 return canvas_paint
