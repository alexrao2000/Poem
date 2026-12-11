extends RefCounted
# The cheek, nose and lips share a closed surface with painted eyes and nostrils.
# Bridle straps sample the same surface and the ear lofts taper above the poll.

const SIDES=48
const STEPS_PER_PROFILE=3
const PROFILE=[
 [.22,.025,.055,.075], [.141,.025,.128,.155], [.067,.012,.148,.184],
 [-.013,.004,.155,.192], [-.088,-.001,.153,.173], [-.143,-.015,.144,.152],
 [-.205,-.049,.127,.123], [-.258,-.071,.117,.106], [-.298,-.077,.112,.091],
 [-.335,-.079,.095,.073], [-.352,-.080,.073,.060],
 [-.366,-.082,.046,.043], [-.371,-.083,.023,.024]
]
const EAR_PROFILE=[
 [0.0,.000,.018,.022], [.016,.002,.031,.029], [.051,-.005,.032,.027],
 [.103,-.019,.024,.020], [.153,-.033,.015,.013], [.180,-.042,.006,.006]
]
const EAR_SIDES=16
static var shapes={}
static var bit_shape: TorusMesh

static func point(row: int,side: int) -> Vector3:
 var ring=PROFILE[row];var angle=float(side%SIDES)*TAU/SIDES
 var rise=sin(angle)
 var z: float=ring[0]
 var cheek=1.0-.12*maxf(0.0,rise)+.035*maxf(0.0,-rise)
 var temple=exp(-pow((z+.095)/.105,2.0))
 var nose=exp(-pow((z+.324)/.046,2.0))
 cheek+=temple*(.038*exp(-pow((rise-.53)/.24,2.0))-.068*exp(-pow((rise-.10)/.3,2.0)))
 cheek+=nose*.08*exp(-pow((rise-.22)/.36,2.0))
 return Vector3(cos(angle)*ring[2]*cheek,ring[1]+rise*ring[3],z)

static func paint(point_value: Vector3,coat: Color,muzzle: Color,marking: Color,star=false) -> Color:
 var muzzle_fade=smoothstep(.134,.335,-point_value.z-point_value.y*.32)
 var fur=coat.lerp(muzzle,muzzle_fade*.90)
 var cheek=exp(-pow((point_value.z+.085)/.153,2.0)-pow((point_value.y+.046)/.080,2.0))
 fur=fur.lightened(cheek*smoothstep(.032,.148,absf(point_value.x))*.095)
 fur=fur.darkened(.13*smoothstep(.060,.167,point_value.y)+.11*smoothstep(.041,.166,-point_value.y))
 var eye_z=point_value.z+.091
 var eye_y=point_value.y-.050-eye_z*.22
 var eye=Vector2(eye_z/.038,eye_y/.023).length()
 if absf(point_value.x)>.10 and eye<1.55:
  fur=fur.lerp(Color("413133"),(1.0-smoothstep(.63,1.52,eye))*.66)
  var iris=Color("241e23").lerp(Color("53403a"),smoothstep(.012,.052,point_value.y)*.5)
  fur=fur.lerp(iris,1.0-smoothstep(.60,1.02,eye))
 var muzzle_x=absf(point_value.x)
 var nostril_z=point_value.z+.327
 var nostril_y=point_value.y+.045+(muzzle_x-.080)*.43-nostril_z*.4
 var nostril=Vector2(nostril_z/.030,nostril_y/.023).length()
 if muzzle_x>.048:
  var side=smoothstep(.048,.079,muzzle_x)
  var rim=smoothstep(.70,1.0,nostril)*(1.0-smoothstep(1.0,1.48,nostril))
  fur=fur.lightened(rim*side*.10)
  fur=fur.lerp(Color("32282b"),(1.0-smoothstep(.38,1.08,nostril))*side*.90)
 var lip=(1.0-smoothstep(.004,.015,absf(point_value.y+.109)))*smoothstep(.274,.345,-point_value.z)
 fur=fur.darkened(lip*.23)
 if marking.a>0:
  var z=point_value.z
  var mask=smoothstep(-.276,-.184,z)*(1.0-smoothstep(.136,.187,z))
  var center=.009*sin(z*20.0)+.005*sin(z*51.0)
  var width=.014+.035*exp(-pow((z-.014)/.109,2.0))
  if star:
   mask=smoothstep(-.151,-.103,z)*(1.0-smoothstep(.016,.050,z))
   width=.046*(1.0-clampf(absf(z+.054)/.123,0.0,1.0))
  mask*=1.0-smoothstep(width-.010,width+.008,absf(point_value.x-center))
  mask*=smoothstep(.019,.071,point_value.y)
  fur=fur.lerp(marking,mask*marking.a)
 return fur

static func triangle(surface: SurfaceTool,points: Array,colors: Dictionary={}):
 for vertex in points:
  surface.set_uv(Vector2(vertex.x/.32+.5,(.23-vertex.z)/.60))
  surface.set_color(colors.get(vertex,Color.WHITE))
  surface.add_vertex(vertex)

static func closed_loft(rings: Array,first: Vector3,last: Vector3,colors: Dictionary) -> ArrayMesh:
 var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 append_loft(surface,rings,first,last,colors)
 surface.generate_normals();surface.generate_tangents();surface.index()
 return surface.commit()

static func append_loft(surface: SurfaceTool,rings: Array,first: Vector3,last: Vector3,colors: Dictionary):
 var sides=rings[0].size()
 for side in range(sides):
  var next=(side+1)%sides
  triangle(surface,[first,rings[0][next],rings[0][side]],colors)
  for row in range(rings.size()-1):
   var a=rings[row][side];var b=rings[row][next];var c=rings[row+1][next];var d=rings[row+1][side]
   triangle(surface,[a,b,c],colors);triangle(surface,[a,c,d],colors)
  triangle(surface,[last,rings[-1][side],rings[-1][next]],colors)
static func mesh(coat=Color.WHITE,muzzle=Color.WHITE,marking=Color.TRANSPARENT,star=false) -> ArrayMesh:
 var key=coat.to_html()+":"+muzzle.to_html()+":"+marking.to_html()+":"+str(star)
 if shapes.has(key):return shapes[key]
 var rings=[]
 var colors={}
 for row in range((PROFILE.size()-1)*STEPS_PER_PROFILE+1):
  var lower=mini(floori(float(row)/STEPS_PER_PROFILE),PROFILE.size()-2)
  var share=float(row-lower*STEPS_PER_PROFILE)/STEPS_PER_PROFILE
  var ring=[]
  for side in range(SIDES):
   var vertex=point(lower,side).lerp(point(lower+1,side),share)
   ring.append(vertex);colors[vertex]=paint(vertex,coat,muzzle,marking,star)
  rings.append(ring)
 var first=Vector3(0,PROFILE[0][1],PROFILE[0][0])
 var last=Vector3(0,PROFILE[-1][1],PROFILE[-1][0])
 colors[first]=paint(first,coat,muzzle,marking,star);colors[last]=paint(last,coat,muzzle,marking,star)
 shapes[key]=closed_loft(rings,first,last,colors)
 return shapes[key]

static func ear(coat: Color,muzzle: Color) -> ArrayMesh:
 var key="ear:"+coat.to_html()+":"+muzzle.to_html()
 if shapes.has(key):return shapes[key]
 var rings=[]
 var colors={}
 for row in EAR_PROFILE:
  var ring=[]
  for side in range(EAR_SIDES):
   var angle=side*TAU/EAR_SIDES
   var vertex=Vector3(cos(angle)*row[2],row[0],row[1]+sin(angle)*row[3])
   ring.append(vertex)
   var hollow=smoothstep(.40,.96,-sin(angle))*smoothstep(.008,.044,row[0])*(1.0-smoothstep(.099,.155,row[0]))
   colors[vertex]=coat.lerp(muzzle.darkened(.22),hollow*.9)
  rings.append(ring)
 var first=Vector3.ZERO
 var last=Vector3(0,EAR_PROFILE[-1][0],EAR_PROFILE[-1][1])
 colors[first]=coat;colors[last]=coat
 shapes[key]=closed_loft(rings,first,last,colors)
 return shapes[key]

static func bit_ring() -> TorusMesh:
 if bit_shape==null:
  bit_shape=TorusMesh.new();bit_shape.inner_radius=.018;bit_shape.outer_radius=.026
  bit_shape.rings=20;bit_shape.ring_segments=6
 return bit_shape

static func eye(side: int) -> ArrayMesh:
 var key="eye:"+str(side)
 if shapes.has(key):return shapes[key]
 var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 eye_patch(surface,side,Vector2(-.092,.298),Vector2(.032,.125),.004,Color("2d2426"),Color("473436"))
 eye_patch(surface,side,Vector2(-.102,.338),Vector2(.007,.037),.008,Color("d7c1a4"),Color("8b6d56"))
 surface.generate_normals();surface.generate_tangents();surface.index()
 shapes[key]=surface.commit()
 return shapes[key]

static func eye_patch(surface: SurfaceTool,side: int,center: Vector2,extent: Vector2,height: float,middle: Color,edge: Color):
 var center_angle=center.y if side>0 else PI-center.y
 var peak=raised(center.x,center_angle,height+.003)
 var rim=[]
 var colors={peak:middle}
 for segment in range(16):
  var turn=segment*TAU/16
  var angle=center_angle+side*sin(turn)*extent.y*(.80+.20*absf(sin(turn)))
  var vertex=raised(center.x+cos(turn)*extent.x,angle,height)
  rim.append(vertex);colors[vertex]=edge
 for segment in range(16):
  var a=rim[segment];var b=rim[(segment+1)%16]
  var points=[peak,b,a] if (a-peak).cross(b-peak).x*side>0 else [peak,a,b]
  triangle(surface,points,colors)

static func surface_point(z: float,angle: float) -> Vector3:
 var row=0
 while row<PROFILE.size()-2 and z<PROFILE[row+1][0]:row+=1
 var vertical=clampf((PROFILE[row][0]-z)/(PROFILE[row][0]-PROFILE[row+1][0]),0,1)
 var side=fposmod(angle,TAU)*SIDES/TAU;var index=floori(side);var share=side-index
 return point(row,index).lerp(point(row,index+1),share).lerp(point(row+1,index).lerp(point(row+1,index+1),share),vertical)

static func raised(z: float,angle: float,height: float) -> Vector3:
 return surface_point(z,angle)+Vector3(cos(angle),sin(angle),0)*height

static func quad(surface: SurfaceTool,points: Array,outward: Vector3):
 if (points[2]-points[0]).cross(points[1]-points[0]).dot(outward)<0:points.reverse()
 triangle(surface,[points[0],points[1],points[2]]);triangle(surface,[points[0],points[2],points[3]])

static func strip(surface: SurfaceTool,edges: Array,looped=false):
 for index in range(edges.size() if looped else edges.size()-1):
  var a=edges[index];var b=edges[(index+1)%edges.size()]
  var up=(a[2]+a[3]+b[2]+b[3]-a[0]-a[1]-b[0]-b[1])*.25
  var across=(a[1]+a[3]+b[1]+b[3]-a[0]-a[2]-b[0]-b[2])*.25
  quad(surface,[a[2],a[3],b[3],b[2]],up)
  quad(surface,[a[0],a[1],b[1],b[0]],-up)
  quad(surface,[a[0],a[2],b[2],b[0]],-across)
  quad(surface,[a[1],a[3],b[3],b[1]],across)
 if not looped:
  var a=edges[0];var b=edges[-1];var direction=b[0]-a[0]
  quad(surface,[a[0],a[1],a[3],a[2]],-direction)
  quad(surface,[b[0],b[1],b[3],b[2]],direction)

static func bridle() -> ArrayMesh:
 if shapes.has("bridle"):return shapes.bridle
 var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 var edges=[]
 for side in range(24):
  var angle=float(side)*TAU/24
  edges.append([raised(-.3025,angle,.002),raised(-.2575,angle,.002),raised(-.3025,angle,.007),raised(-.2575,angle,.007)])
 strip(surface,edges,true)
 for angle in [0.0,PI]:
  edges=[]
  for z in [.141,.067,-.013,-.088,-.143,-.205,-.22]:
   edges.append([raised(z,angle-.11,.002),raised(z,angle+.11,.002),raised(z,angle-.11,.007),raised(z,angle+.11,.007)])
  strip(surface,edges)
 surface.generate_normals();surface.generate_tangents();surface.index();shapes.bridle=surface.commit();return shapes.bridle
