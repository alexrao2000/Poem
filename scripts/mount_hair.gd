extends RefCounted
# Shingled crest locks stay with the neck. The forelock and the tail turn
# with their own joints, leaving the rein and saddle attachment points free.

const Body=preload("res://scripts/mount_body.gd")
const Head=preload("res://scripts/mount_head.gd")
const SIDES=8
const SECTIONS=7
static var meshes={}

static func mesh(part: String,mane: Color,style="loose") -> ArrayMesh:
 var key=part+style+mane.to_html()
 if meshes.has(key):return meshes[key]
 var surface=SurfaceTool.new()
 surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 match part:
  "crest":
   match style:
    "roached":roached_crest(surface,mane)
    "button_braids":button_braids(surface,mane)
    "running_braid":running_braid(surface,mane)
    _:loose_crest(surface,mane,style=="swept")
  "forelock":
   var cropped=style=="roached"
   var sweep=.062 if style=="swept" else .032
   for index in range(5):
    var x=(index-2)*.016
    lock(surface,Vector3(x,.188,.051),Vector3(x-.018,.187,-.050),
     Vector3(x-sweep,.169 if cropped else .154,(-.068 if cropped else -.095)+absf(index-2)*.016),Vector2(.017,.014),mane.lightened(.031*(index%3)))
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

static func loose_crest(surface: SurfaceTool,mane: Color,swept: bool):
 for index in 12:
  var y=.756-index*.044
  var spine=Body.neck_back(y)
  var wave=sin(index*1.28)*.018
  var fall=lerpf(.174,.229,float(index)/11.0)
  var outward=fall+wave+(.048 if swept else 0.0)
  var inward=fall*(.77 if swept else .96)+wave*.6
  lock(surface,Vector3(-.025,y,spine-.018),Vector3(.117,y-.045,spine+.041),
   Vector3(outward,y-(.191 if swept else .155),spine-.134),Vector2(.038,.029),mane.lightened(.023*(index%3)))
  lock(surface,Vector3(.009,y-.011,spine-.018),Vector3(-.105,y-.049,spine+.031),
   Vector3(-inward,y-(.103 if swept else .126),spine-.123),Vector2(.036,.026),mane.darkened(.035*(index%3)))

static func roached_crest(surface: SurfaceTool,mane: Color):
 for index in 16:
  var y=.736-index*.033
  var spine=Body.neck_back(y)
  var crown=sin(PI*(index+.5)/16.0)
  var side=1.0 if index%2==0 else -1.0
  lock(surface,Vector3(0,y,spine-.024),Vector3(side*.036,y+.025,spine+.046),
   Vector3(side*.022,y+.051+.027*crown,spine+.070+.018*crown),Vector2(.043,.028),mane.lightened(.035+.034*crown))

static func button_braids(surface: SurfaceTool,mane: Color):
 for index in 8:
  var y=.734-index*.058
  var spine=Body.neck_back(y)
  for side in [-1,1]:
   var root=Vector3(side*.012,y+.023,spine-.025)
   var round=Vector3(side*.144,y+.022,spine+.083)
   var knot=Vector3(side*.103,y-.025,spine+.059)
   lock(surface,root,round,knot,Vector2(.041,.032),mane.darkened(.07))
   lock(surface,root+Vector3.UP*.013,round+Vector3(side*.013,.013,.003),knot+Vector3.UP*.009,Vector2(.029,.021),mane.darkened(.17))
   lock(surface,knot+Vector3(-side*.022,-.004,-.005),knot+Vector3(0,-.006,.02),knot+Vector3(side*.025,.003,.006),Vector2(.014,.012),Color("635d72"))

static func running_braid(surface: SurfaceTool,mane: Color):
 for index in 13:
  var y=.753-index*.037
  var spine=Body.neck_back(y)
  for side in [-1,1]:
   var start=Vector3(side*.019,y+.021,spine-.009)
   var crossing=Vector3(-side*.074,y+.005,spine+.076+(0.012 if side>0 else 0.0))
   var finish=Vector3(-side*.056,y-.045,Body.neck_back(y-.045)+.033)
   lock(surface,start,crossing,finish,Vector2(.035,.025),mane.darkened(.29) if side<0 else mane.darkened(.14))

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
