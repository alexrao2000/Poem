extends RefCounted
## Two fitted panels tuck under the saddle and fall along the horse's ribs.

const SECTIONS=[
 [.14,.356,-.246,.389],
 [.238,.316,-.260,.399],
 [.304,.233,-.274,.410],
 [.334,.112,-.275,.396],
 [.340,.032,-.258,.376],
 [.342,-.088,-.229,.333],
]
const DIVISIONS=10
static var shapes={}

static func point(section: Array,side: int,s: float,height: float,thread=false) -> Vector3:
 var scallop=pow(absf(s*2.0-1.0),2.5)
 var fold=sin(s*TAU*2.0+.85)*sin(s*PI)*height*.012
 var x=section[0]+fold+(.0028 if thread else 0.0)
 var y=section[1]+.076*scallop*height
 return Vector3(side*x,y,lerpf(section[2],section[3],s))

static func mesh(side: int,thread=false) -> ArrayMesh:
 var key=Vector2i(side,int(thread))
 if shapes.has(key):return shapes[key]
 var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var sections=SECTIONS
 var winding=[0,2,1,0,3,2] if side>0 else [0,1,2,0,2,3]
 if thread:
  var upper=SECTIONS[-2];var lower=SECTIONS[-1]
  sections=[[],[]]
  for index in 4:
   sections[0].append(lerpf(upper[index],lower[index],.70))
   sections[1].append(lerpf(upper[index],lower[index],.86))
 for row in range(sections.size()-1):
  for column in DIVISIONS:
   var corners=[[row,column],[row,column+1],[row+1,column+1],[row+1,column]]
   for corner in winding:
    var band=corners[corner][0];var s=float(corners[corner][1])/DIVISIONS
    var height=lerpf(.94,.972,float(band)) if thread else float(band)/(sections.size()-1)
    st.set_uv(Vector2(s,height));st.add_vertex(point(sections[band],side,s,height,thread))
 st.generate_normals();st.generate_tangents();st.index()
 shapes[key]=st.commit()
 return shapes[key]
