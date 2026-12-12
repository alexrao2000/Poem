extends RefCounted
# Class cuts share the existing shoulder attachment, fabric UVs and bounded
# cloth shader. The ranger half-cloak leaves the right-side quiver exposed.

const CUTS={"standard":{"length":.94,"width":.75,"depth":.42},"mantle":{"length":.52,"width":.68,"depth":.27},"half":{"length":.84,"width":.40,"depth":.34},"forked":{"length":.92,"width":.72,"depth":.39},"riding":{"length":.72,"width":.65,"depth":.34},"officer":{"length":.74,"width":.56,"depth":.27}}
const CLASSES={"Knight":"mantle","Corsair":"mantle","Ranger":"half","Duelist":"forked","Rider":"riding"}
static var meshes={}

static func cut_for(job: String,personal="") -> String:
 return personal if CUTS.has(personal) else CLASSES.get(job,"standard")

static func point(cut: String,u: float,v: float) -> Vector3:
 var profile=CUTS[cut];var length=float(profile.length)
 if cut=="officer":
  # Keep the shoulder seam fixed as the weave falls into three swept folds.
  var hem=sin(u*PI)
  var width=lerpf(.50,profile.width,smoothstep(0.0,1.0,v))
  var gather=.046*smoothstep(.16,1.0,v)
  var fold=sin(TAU*(u*2.6-.24*v))*.046*pow(v,.8)
  return Vector3((u-.5)*width+gather,-v*(length+.066*hem+.068*(u-.5)),
   .10*hem+profile.depth*v+fold+.033*pow(v,3))
 var x=(u-.5)*lerpf(.5,profile.width,v)
 if cut=="half":x=lerpf(-.28-.12*v,-.01-.03*v,u);length=lerpf(.84,.64,u)
 var notch=pow(v,6)*.24*maxf(0,1-absf(u-.5)*6) if cut=="forked" else 0.0
 return Vector3(x,-v*(length+.04*sin(u*PI))+notch,v*profile.depth+sin(u*PI)*.10+sin(u*PI*6)*v*.025)

static func mesh(cut: String) -> ArrayMesh:
 if not CUTS.has(cut):cut="standard"
 if meshes.has(cut):return meshes[cut]
 var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 var subdivisions=12 if cut=="officer" else 6
 for row in range(subdivisions):
  for column in range(subdivisions):
   var points=[];var uvs=[]
   for corner in [[column,row],[column+1,row],[column+1,row+1],[column,row+1]]:
    var u=float(corner[0])/subdivisions;var v=float(corner[1])/subdivisions;points.append(point(cut,u,v));uvs.append(Vector2(u,v))
   for index in [0,1,2,0,2,3]:surface.set_uv(uvs[index]);surface.add_vertex(points[index])
 surface.generate_normals();meshes[cut]=surface.commit();return meshes[cut]
