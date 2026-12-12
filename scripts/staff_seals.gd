extends RefCounted
## Invocation marks share world-space geometry across both battle views.
const Overlay=preload("res://scripts/map_overlay.gd")
const WARD_TINT=Color("b4d9f5")
const FORMS=["Silence","Freeze","Sleep","Discord","Wither","Restore","Ward","Recall","Warp","Mend gear","Release latch","Kindle light","Gather light","Draw in","Raise decoy","Raise brambles"]
static var seals: Dictionary={}

static func for_invocation(form: String) -> ArrayMesh:
 if form not in FORMS:return null
 if seals.has(form):return seals[form]
 var surface=SurfaceTool.new()
 surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 match form:
  "Silence":
   circular(surface,Vector2.ZERO,.47,.72,2.42,16,.027)
   circular(surface,Vector2.ZERO,.47,3.86,5.56,16,.027)
   path(surface,[Vector2(-.27,-.16),Vector2(.27,-.16)])
   path(surface,[Vector2(-.27,.16),Vector2(.27,.16)])
   path(surface,[Vector2(-.34,.32),Vector2(.34,-.32)],.031)
  "Freeze":
   radial_border(surface,6,.47)
   for branch in 6:
    var direction=Vector2.from_angle(branch*TAU/6)
    var arm=direction*.31
    path(surface,[Vector2.ZERO,direction*.47],.024)
    path(surface,[arm+direction.rotated(.80)*.090,arm,arm+direction.rotated(-.80)*.090],.021)
  "Sleep":
   circular(surface,Vector2(-.025,0),.41,.85,TAU-.85,26,.029)
   circular(surface,Vector2(.122,0),.277,1.025,TAU-1.025,21,.025)
   diamond(surface,Vector2(.32,-.19),.046)
   diamond(surface,Vector2(.42,.03),.027)
   diamond(surface,Vector2(.29,.215),.037)
  "Discord":
   circular(surface,Vector2(-.15,-.04),.348,.92,5.43,24)
   circular(surface,Vector2(.15,.04),.348,-2.17,2.37,24)
   path(surface,[Vector2(-.21,.25),Vector2(.055,.09),Vector2(-.054,-.11),Vector2(.21,-.25)],.029)
   diamond(surface,Vector2(-.415,-.17),.054)
   diamond(surface,Vector2(.415,.17),.054)
  "Wither":
   circular(surface,Vector2.ZERO,.475,.11,4.66,30,.030)
   circular(surface,Vector2.ZERO,.364,.13,4.62,27,.016)
   diamond(surface,Vector2(-.035,.035),.143)
   diamond(surface,Vector2(.255,-.300),.065)
   diamond(surface,Vector2(.349,-.391),.038)
  "Restore":
   radial_border(surface,8,.46)
   for corner in 4:
    var axis=Vector2.from_angle(corner*TAU/4)
    path(surface,[axis*.17,axis*.38],.023)
   diamond(surface,Vector2.ZERO,.12)
  "Ward":
   var crest=Vector2(0,-.46)
   path(surface,[crest,Vector2(.34,-.30),Vector2(.28,.18),Vector2(0,.435),
    Vector2(-.28,.18),Vector2(-.34,-.30),crest],.031)
   diamond(surface,Vector2.ZERO,.18)
  "Recall", "Warp":
   circular(surface,Vector2.ZERO,.472,0,TAU,36,.016)
   var orientation=1.0 if form=="Warp" else -1.0
   for index in 4:
    var axis=Vector2.from_angle(PI*.25+index*TAU/4)
    var end=axis*(.43 if orientation>0 else .148)
    var leg=end-axis*(.102*orientation)
    path(surface,[leg+axis.orthogonal()*.066,end,leg-axis.orthogonal()*.066],.028)
    path(surface,[axis*.16,axis*.42],.018)
  "Mend gear":
   radial_border(surface,10,.38)
   for index in 5:
    var axis=Vector2.from_angle(index*TAU/5)
    diamond(surface,axis*.456,.042)
   circular(surface,Vector2.ZERO,.236,0,TAU,21,.018)
   diamond(surface,Vector2.ZERO,.10)
  "Release latch":
   for side in [-1,1]:
    var x=side*.25
    path(surface,[Vector2(x,.41),Vector2(x,-.40),Vector2(x+side*.18,-.28),Vector2(x+side*.18,-.10)],.025)
    path(surface,[Vector2(x,.07),Vector2(x-side*.075,.035)],.026)
   circular(surface,Vector2(0,-.034),.12,.9,TAU+.14,23,.017)
  "Kindle light":
   circular(surface,Vector2.ZERO,.26,0,TAU,24,.02)
   diamond(surface,Vector2.ZERO,.14)
   for index in 8:
    var axis=Vector2.from_angle(index*TAU/8)
    path(surface,[axis*.32,axis*(.52 if index%2==0 else .435)],.025)
  "Raise decoy":
   radial_border(surface,8,.47)
   diamond(surface,Vector2(-.13,0),.24)
   diamond(surface,Vector2(.13,0),.24)
   path(surface,[Vector2(0,-.36),Vector2(0,.36)],.012)
  "Raise brambles":
   for index in range(3):
    var direction=Vector2.from_angle(index*TAU/3-.5)
    var stem=direction*.27
    var side=direction.orthogonal()*.13
    path(surface,[Vector2.ZERO,stem,direction*.49],.026)
    path(surface,[stem-side*.74,direction*.49,stem+side,stem-side*.74],.018)
    circular(surface,Vector2.ZERO,.55,index*TAU/3-.28,index*TAU/3+.70,10,.020)
  "Gather light":
   for petal in 3:
    var center=Vector2.from_angle(petal*TAU/3)*.23
    circular(surface,center,.258,0,TAU,24,.02)
   diamond(surface,Vector2.ZERO,.105)
  "Draw in":
   circular(surface,Vector2(.08,-.12),.317,-2.30,2.29,26,.027)
   path(surface,[Vector2(-.36,.27),Vector2(-.30,.41),Vector2(-.20,.44),Vector2(.08,.196)],.029)
   path(surface,[Vector2(-.27,.34),Vector2(-.36,.27),Vector2(-.37,.34)],.026)
   diamond(surface,Vector2(.11,-.106),.106)
 var result=surface.commit()
 seals[form]=result
 return result

static func circular(surface: SurfaceTool,center: Vector2,radius: float,start: float,end: float,steps=23,width=.020):
 var points=[]
 for index in range(steps+1):points.append(center+Vector2.from_angle(lerpf(start,end,float(index)/steps))*radius)
 path(surface,points,width)

static func radial_border(surface: SurfaceTool,sides: int,radius: float):
 circular(surface,Vector2.ZERO,radius,0,TAU,sides,.020)

static func diamond(surface: SurfaceTool,center: Vector2,radius: float):
 path(surface,[center+Vector2.UP*radius,center+Vector2.RIGHT*radius,center+Vector2.DOWN*radius,center+Vector2.LEFT*radius,center+Vector2.UP*radius],.018)

static func path(surface: SurfaceTool,points: Array,width=.020):
 for index in points.size()-1:
  var a: Vector2=points[index];var b: Vector2=points[index+1]
  var side=(b-a).orthogonal().normalized()*width
  var corners=[]
  for point in [a-side,b-side,b+side,a+side]:corners.append(Vector3(point.x,0,point.y))
  Overlay.quad(surface,corners,Color.WHITE)
