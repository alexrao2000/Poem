extends RefCounted
# Fittings for the opening recruits in skeleton rest space, over the original
# torso and underneath the existing capes, mantle and stole.
const Cuirass=preload("res://scripts/cuirass.gd")
const GOLD=Color("c0a46d")
const SCARF_ROWS=[0.0,.22,.36,.54,.68,.87,1.0]
const SCARF_COLORS=["243044","394f68","303d54","3b5068","293a51","354964"]
static var fittings={}

static func add(id: String,rig: Skeleton3D,painter):
 var torso=rig.get_node_or_null("Female_Peasant_Body" if id in ["lyra","sera"] else "Male_Peasant_Body") as MeshInstance3D
 if torso==null:return
 var chest=rig.get_bone_global_rest(rig.find_bone("spine_03"))
 var neck=rig.get_bone_global_rest(rig.find_bone("neck_01")).origin
 var key=[id,torso.mesh,neck]
 if not fittings.has(key):
  fittings[key]=build(id,torso,neck)
 var meshes=fittings[key]
 var anchor=BoneAttachment3D.new();anchor.name="PortraitCostume";anchor.bone_name="spine_03";rig.add_child(anchor)
 var layer=Node3D.new();layer.name="RestFit";anchor.add_child(layer);layer.transform=chest.affine_inverse()
 var material=painter.geo.material(Color.WHITE).duplicate()
 material.vertex_color_use_as_albedo=true;material.vertex_color_is_srgb=true
 material.set_meta("outline_width",.0006)
 for label in meshes:
  painter.geo.mesh(layer,meshes[label],Vector3.ZERO,Vector3.ONE,material).name=label
 var plate=rig.get_node_or_null("KnightCuirass/Plate")
 if id=="oren" and plate!=null:
  var trim=painter.painted(GOLD,1,true).duplicate();trim.set_meta("no_character_outline",true)
  painter.geo.mesh(plate,crest(),Vector3.ZERO,Vector3.ONE,trim).name="KnightCrest"
 anchor.on_skeleton_update()

static func build(id: String,torso: MeshInstance3D,neck: Vector3) -> Dictionary:
 if id in ["oren","sera"]:
  return {"NeckScarf":scarf(neck,id=="sera")}
 var shell=torso_faces(torso)
 if id=="lyra":
  var fasten=SurfaceTool.new();fasten.begin(Mesh.PRIMITIVE_TRIANGLES)
  for side in [-1,1]:
   var seam=PackedVector2Array([Vector2(side*.050,neck.y-.29),Vector2(side*.041,neck.y-.34),Vector2(side*.037,neck.y-.40)])
   ribbon(fasten,shell,seam,.034,[Color("26344c"),Color("394d69"),GOLD],.011)
  return {"DoubletSeams":fasten.commit()}
 var strap=SurfaceTool.new();strap.begin(Mesh.PRIMITIVE_TRIANGLES)
 var path=PackedVector2Array([Vector2(.115,neck.y-.08),Vector2(.068,neck.y-.14),Vector2(.018,neck.y-.205),Vector2(-.038,neck.y-.266),Vector2(-.090,neck.y-.324),Vector2(-.135,neck.y-.376)])
 ribbon(strap,shell,path,.036,[Color("49332b"),Color("6b4736"),Color("976e4d")],.006)
 var buckle=SurfaceTool.new();buckle.begin(Mesh.PRIMITIVE_TRIANGLES)
 var center=path[2]
 var outline=PackedVector2Array([Vector2(-.004,.024),Vector2(.025,.004),Vector2(.004,-.024),Vector2(-.025,-.004)])
 for edge in 4:
  var a=outline[edge];var b=outline[(edge+1)%4]
  mapped_quad(buckle,shell,[center+a,center+b,center+b*.71,center+a*.71],GOLD,.009)
 return {"MedicineStrap":strap.commit(),"StrapBuckle":buckle.commit()}

static func scarf(neck: Vector3,ranger: bool) -> ArrayMesh:
 var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 var segments=32
 for row in range(SCARF_ROWS.size()-1):
  var color=Color(SCARF_COLORS[row])
  for segment in segments:
   var begin=segment*TAU/segments;var end=(segment+1)*TAU/segments
   var high: float=SCARF_ROWS[row];var low: float=SCARF_ROWS[row+1]
   var angle=(begin+end)*.5
   quad(surface,[scarf_point(neck,ranger,begin,high),scarf_point(neck,ranger,end,high),scarf_point(neck,ranger,end,low),scarf_point(neck,ranger,begin,low)],Vector3(sin(angle),0,cos(angle)),color)
 # The narrow inner fold closes the exposed top seam at the neck.
 for segment in segments:
  var begin=segment*TAU/segments;var end=(segment+1)*TAU/segments
  var a=scarf_point(neck,ranger,begin,0);var b=scarf_point(neck,ranger,end,0)
  var inner=Vector3(neck.x,a.y+.002,neck.z)
  quad(surface,[a,b,b.lerp(inner,.21),a.lerp(inner,.21)],Vector3.UP,Color("303d54"))
 surface.index()
 return surface.commit()

static func scarf_point(neck: Vector3,ranger: bool,angle: float,row: float) -> Vector3:
 var front=pow(maxf(cos(angle),0.0),2.8)
 var side=sin(angle)
 var fold=sin(row*TAU*2.25+side*.8)*.0085
 var drop=.065+front*(.090 if ranger else .063)+front*side*.028
 var width=lerpf(.068 if ranger else .085,.156 if ranger else .176,row)+fold
 var depth=lerpf(.092 if ranger else .100,.203 if ranger else .182,row)+fold
 return neck+Vector3(side*width,.031-row*drop+.008*side,cos(angle)*(depth if cos(angle)>0 else width*.83))

static func torso_faces(torso: MeshInstance3D) -> PackedVector3Array:
 var faces=PackedVector3Array()
 for vertex in torso.mesh.get_faces():faces.append(torso.transform*vertex)
 return faces

static func chest_point(faces: PackedVector3Array,uv: Vector2,lift: float) -> Vector3:
 var origin=Vector3(uv.x,uv.y,1.0);var nearest=-INF
 for index in range(0,faces.size(),3):
  var found=Geometry3D.ray_intersects_triangle(origin,Vector3.FORWARD,faces[index],faces[index+1],faces[index+2])
  if found!=null:nearest=maxf(nearest,found.z)
 assert(is_finite(nearest),"Costume details must land on the original torso")
 return Vector3(uv.x,uv.y,nearest+lift)

static func ribbon(surface: SurfaceTool,faces: PackedVector3Array,path: PackedVector2Array,width: float,colors: Array,lift: float):
 var span=path[0].direction_to(path[-1]).orthogonal()*width
 var edges=[-.5,-.39,-.29,.29,.39,.5]
 var tones=[colors[0],colors[2],colors[1],colors[2],colors[0]]
 for segment in range(path.size()-1):
  for step in 4:
   var a=path[segment].lerp(path[segment+1],step/4.0);var b=path[segment].lerp(path[segment+1],(step+1)/4.0)
   for band in tones.size():
    var left=span*edges[band];var right=span*edges[band+1]
    mapped_quad(surface,faces,[a+left,a+right,b+right,b+left],tones[band],lift)

static func mapped_quad(surface: SurfaceTool,faces: PackedVector3Array,corners: Array,color: Color,lift: float):
 quad(surface,corners.map(func(point):return chest_point(faces,point,lift)),Vector3.BACK,color)

static func quad(surface: SurfaceTool,points: Array,outward: Vector3,color: Color):
 var normal=(points[1]-points[0]).cross(points[2]-points[0]).normalized()
 var forward=normal.dot(outward)>0
 surface.set_normal(normal if forward else -normal);surface.set_color(color)
 for index in [0,2,1,0,3,2] if forward else [0,1,2,0,2,3]:
  surface.set_uv(Vector2(points[index].x,points[index].y));surface.add_vertex(points[index])

static func crest() -> ArrayMesh:
 var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 for side in [-1,1]:
  crest_bar(surface,[Vector2(0,.179),Vector2(side*.062,.243),Vector2(side*.054,.255),Vector2(0,.210)])
  crest_bar(surface,[Vector2(0,.140),Vector2(side*.038,.179),Vector2(side*.032,.187),Vector2(0,.159)])
 return surface.commit()

static func crest_bar(surface: SurfaceTool,points: Array):
 for section in 4:
  var t=section*.25;var next=(section+1)*.25
  var strip=[points[0].lerp(points[1],t),points[0].lerp(points[1],next),points[3].lerp(points[2],next),points[3].lerp(points[2],t)]
  quad(surface,strip.map(func(point):return Cuirass.front_point(point.x,point.y)),Vector3.FORWARD,GOLD)
