extends RefCounted
# Shingled crest locks stay with the neck. The forelock and the tail turn
# with their own joints, leaving the rein and saddle attachment points free.

const Body=preload("res://scripts/mount_body.gd")
const Head=preload("res://scripts/mount_head.gd")
const SIDES=8
const SECTIONS=7
static var meshes={}

static func mesh(part: String,mane: Color) -> ArrayMesh:
 var key=part+mane.to_html()
 if meshes.has(key):return meshes[key]
 var surface=SurfaceTool.new()
 surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 match part:
  "crest":
   for index in range(12):
    var y=.756-index*.044
    var spine=Body.neck_back(y)
    var wave=sin(index*1.28)*.018
    var fall=lerpf(.174,.229,float(index)/11.0)
    lock(surface,Vector3(-.025,y,spine-.018),Vector3(.117,y-.045,spine+.041),
     Vector3(fall+wave,y-.155,spine-.134),Vector2(.038,.029),mane.lightened(.023*(index%3)))
    lock(surface,Vector3(.009,y-.011,spine-.018),Vector3(-.105,y-.049,spine+.031),
     Vector3(-fall*.96-wave*.6,y-.126,spine-.123),Vector2(.036,.026),mane.darkened(.035*(index%3)))
  "forelock":
   for index in range(5):
    var x=(index-2)*.016
    lock(surface,Vector3(x,.188,.051),Vector3(x-.018,.187,-.050),
     Vector3(x-.032,.154,-.095+absf(index-2)*.016),Vector2(.017,.014),mane.lightened(.031*(index%3)))
  "tail":
   for index in range(9):
    var x=(index-4)*.017
    var length=.64-absf(index-4)*.035
    lock(surface,Vector3(x*.68,.01,.015),Vector3(x*1.40,-.216,.218),
     Vector3(x*.78+.034,-length,.147+sin(index*1.41)*.044),Vector2(.033,.025),mane.lightened(.025*(index%3)))
 surface.generate_normals()
 surface.index()
 meshes[key]=surface.commit()
 return meshes[key]

static func lock(surface: SurfaceTool,root: Vector3,bend: Vector3,tip: Vector3,radius: Vector2,pigment: Color):
 var rings=[]
 var colors={root:pigment.darkened(.15),tip:pigment.darkened(.25)}
 for section in range(1,SECTIONS):
  var t=float(section)/SECTIONS
  var head=root.lerp(bend,t)
  var tail=bend.lerp(tip,t)
  var center=head.lerp(tail,t)
  var tangent=(tail-head).normalized()
  var across=tangent.cross(Vector3(0,.38,1)).normalized()
  var up=across.cross(tangent).normalized()
  var taper=lerpf(1.35,.12,t)
  var ring=[]
  for side in range(SIDES):
   var angle=side*TAU/SIDES
   var ridge=sin(angle)
   var point=center+(across*cos(angle)*radius.x+up*ridge*radius.y)*taper
   var sheen=sin(t*PI)*maxf(0.0,ridge)*.15
   colors[point]=pigment.lightened(sheen).darkened(.16*absf(cos(angle))+.10*t)
   ring.append(point)
  rings.append(ring)
 Head.append_loft(surface,rings,root,tip,colors)
