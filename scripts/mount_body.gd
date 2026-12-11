extends RefCounted
# The torso and throat share a continuous Blender sculpt. The legs stay on
# their existing joints so the rider and ground contact use the same rig.

const ANATOMY=preload("res://assets/models/company/horse_anatomy.glb")
const SIDES=16
const NECK=[
 [.0,-.425,.265],[.15,-.461,.257],[.29,-.477,.210],
 [.44,-.530,.208],[.60,-.589,.192],[.755,-.610,.158]
]
const HOOF=[
 [-1.0,.80,.88,-.12],[-.93,.97,.94,-.06],[-.65,.98,.94,-.05],
 [-.06,.79,.76,-.13],[.60,.59,.53,-.16],[.89,.46,.38,-.16]
]
const UPPER_LEG=[[-.446,.030,.031,-.005],[-.413,.056,.064,-.006],[-.348,.056,.063,.004],[-.265,.061,.085,.016],[-.145,.077,.100,.025],[-.055,.101,.117,.037],[.078,.082,.095,.031]]
const LOWER_LEG=[[-.454,.047,.049,-.008],[-.413,.062,.062,-.008],[-.368,.045,.052,.006],[-.270,.040,.046,.012],[-.150,.044,.053,.009],[-.047,.051,.064,-.001],[.020,.052,.057,-.005],[.044,.025,.034,-.006]]
const HIND_THIGH=[[-.445,.032,.038,.015],[-.413,.051,.058,.020],[-.338,.055,.075,-.014],
 [-.228,.068,.094,-.061],[-.142,.081,.111,-.058],[-.045,.107,.120,.005],[.086,.104,.104,.041]]
const HIND_CANNON=[[-.454,.043,.050,-.014],[-.413,.060,.064,-.016],[-.350,.043,.047,-.003],
 [-.228,.037,.041,.014],[-.135,.044,.052,.041],[-.055,.055,.064,.057],[.020,.047,.057,.026],[.045,.023,.028,.018]]
static var shapes={}
static var anatomy: ArrayMesh
static var hoof_shape: ArrayMesh

static func mesh() -> ArrayMesh:
 if anatomy==null:
  var model=ANATOMY.instantiate()
  var sculpt=model.find_child("HorseAnatomy",true,false) as MeshInstance3D
  anatomy=sculpt.mesh
  model.free()
 return anatomy

static func neck_back(y: float) -> float:
 var row=0
 while row<NECK.size()-2 and y>NECK[row+1][0]:row+=1
 var share=clampf((y-NECK[row][0])/(NECK[row+1][0]-NECK[row][0]),0,1)
 return lerpf(NECK[row][1]+NECK[row][2],NECK[row+1][1]+NECK[row+1][2],share)

static func hoof() -> ArrayMesh:
 if hoof_shape!=null:return hoof_shape
 var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 var rings=[]
 for row in HOOF:
  var ring=PackedVector3Array()
  for side in SIDES:
   var angle=side*TAU/SIDES
   ring.append(Vector3(cos(angle)*row[1],row[0],row[3]+sin(angle)*row[2]))
  rings.append(ring)
 for side in SIDES:
  var next=(side+1)%SIDES
  hoof_face(surface,[Vector3(0,HOOF[0][0],HOOF[0][3]),rings[0][next],rings[0][side]])
  for row in range(1,rings.size()):
   var lower=rings[row-1];var upper=rings[row]
   hoof_face(surface,[lower[side],lower[next],upper[next]])
   hoof_face(surface,[lower[side],upper[next],upper[side]])
  hoof_face(surface,[Vector3(0,HOOF[-1][0],HOOF[-1][3]),rings[-1][side],rings[-1][next]])
 surface.generate_normals();surface.index();hoof_shape=surface.commit()
 return hoof_shape

static func hoof_face(surface: SurfaceTool,vertices: Array):
 for point in vertices:
  surface.set_uv(Vector2(point.x*.5+.5,point.y*.5+.5))
  surface.add_vertex(point)

static func limb(lower: bool,coat: Color,muzzle: Color,hind=false) -> ArrayMesh:
 var key=str(lower)+str(hind)+coat.to_html()+muzzle.to_html()
 if shapes.has(key):return shapes[key]
 var rings=LOWER_LEG if lower else UPPER_LEG
 if hind:rings=HIND_CANNON if lower else HIND_THIGH
 var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 var previous=PackedVector3Array()
 for index in range(rings.size()):
  var row=rings[index]
  var center=Vector3(0,row[0],row[3])
  var current=PackedVector3Array()
  for side in range(SIDES):
   var angle=side*TAU/SIDES
   current.append(center+Vector3(cos(angle)*row[1],0,sin(angle)*row[2]))
  for side in range(SIDES):
   var next=(side+1)%SIDES
   if index>0:
    limb_triangle(surface,[previous[side],previous[next],current[next]],lower,coat,muzzle)
    limb_triangle(surface,[previous[side],current[next],current[side]],lower,coat,muzzle)
   else:limb_triangle(surface,[center,current[next],current[side]],lower,coat,muzzle)
   if index==rings.size()-1:limb_triangle(surface,[center,current[side],current[next]],lower,coat,muzzle)
  previous=current
 surface.generate_normals();surface.generate_tangents();surface.index()
 shapes[key]=surface.commit()
 return shapes[key]

static func limb_triangle(surface: SurfaceTool,points: Array,lower: bool,coat: Color,muzzle: Color):
 for point in points:
  var tint=smoothstep(.04,.40,-point.y)*.87 if lower else .0
  surface.set_color(coat.lerp(muzzle,tint))
  surface.set_uv(Vector2(point.x/.24+.5,point.y+.5))
  surface.add_vertex(point)
