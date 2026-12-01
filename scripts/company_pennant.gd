extends MeshInstance3D
## Each captain carries a different field sign. The flag comes down the staff
## after the order is spent. Geometry and dye are shared across map refreshes.

const DYES={"wardens":Color("355f76"),"runners":Color("247867"),"cooks":Color("a04c45")}
const THREAD=Color("f5daa1")
static var patterns: Dictionary={}
static var fabric: StandardMaterial3D

static func triangle(surface: SurfaceTool,a: Vector3,b: Vector3,c: Vector3,color: Color):
	for point in [a,b,c]:
		surface.set_color(color)
		surface.add_vertex(point)

static func hem(surface: SurfaceTool,a: Vector3,b: Vector3,c: Vector3,d: Vector3,color: Color):
	triangle(surface,a,b,c,color)
	triangle(surface,a,c,d,color)

static func flag_point(x: float,y: float) -> Vector3:
	return Vector3(x,y,.034*sin(x*13.0))

static func ribbon(surface: SurfaceTool,x: float,y: float,ex: float,ey: float,width: float):
	var rise=Vector2(ey-y,x-ex).normalized()*width
	var front=Vector3(0,0,.006)
	hem(surface,flag_point(x+rise.x,y+rise.y)+front,flag_point(ex+rise.x,ey+rise.y)+front,flag_point(ex-rise.x,ey-rise.y)+front,flag_point(x-rise.x,y-rise.y)+front,THREAD)

static func weave(key: String,spent: bool) -> ArrayMesh:
	var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var base=.31 if spent else .57
	hem(surface,Vector3(-.017,0,0),Vector3(.017,0,0),Vector3(.017,.60,0),Vector3(-.017,.60,0),Color("694c32"))
	triangle(surface,Vector3(-.023,.60,0),Vector3(.025,.60,0),Vector3(0,.65,0),THREAD)
	var dye: Color=DYES[key]
	if spent:dye=dye.darkened(.28)
	hem(surface,flag_point(.014,base),flag_point(.16,base-.006),flag_point(.16,base-.166),flag_point(.014,base-.18),dye)
	var tip=flag_point(.32,base-.032)
	if key=="runners":
		triangle(surface,flag_point(.16,base-.006),tip,flag_point(.16,base-.166),dye.lightened(.10))
		ribbon(surface,.055,base-.121,.131,base-.057,.014)
	elif key=="wardens":
		hem(surface,flag_point(.16,base-.006),tip,flag_point(.32,base-.16),flag_point(.16,base-.166),dye.lightened(.10))
		ribbon(surface,.045,base-.095,.132,base-.095,.014)
		ribbon(surface,.056,base-.067,.056,base-.126,.012)
		ribbon(surface,.123,base-.067,.123,base-.126,.012)
	else:
		triangle(surface,flag_point(.16,base-.006),tip,flag_point(.16,base-.102),dye.lightened(.10))
		triangle(surface,flag_point(.16,base-.102),flag_point(.30,base-.18),flag_point(.16,base-.166),dye.lightened(.10))
		ribbon(surface,.042,base-.082,.087,base-.123,.013)
		ribbon(surface,.087,base-.123,.132,base-.082,.013)
		ribbon(surface,.042,base-.082,.132,base-.082,.013)
	return surface.commit()

func configure(key: String,spent: bool):
	var pattern=key+("_spent" if spent else "")
	if not patterns.has(pattern):patterns[pattern]=weave(key,spent)
	mesh=patterns[pattern]
	if fabric==null:
		fabric=StandardMaterial3D.new()
		fabric.vertex_color_use_as_albedo=true;fabric.vertex_color_is_srgb=true
		fabric.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		fabric.cull_mode=BaseMaterial3D.CULL_DISABLED
	material_override=fabric
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	position=Vector3(-.36,.49,-.10)
