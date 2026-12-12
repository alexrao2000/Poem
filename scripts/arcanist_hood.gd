extends RefCounted

# Each cross-section sets the hood's half-width, crown, lower edge and depth.
const PROFILE=[
 Vector4(.197,.214,-.247,-.158),
 Vector4(.212,.231,-.252,-.104),
 Vector4(.220,.239,-.258,-.016),
 Vector4(.216,.226,-.265,.079),
 Vector4(.184,.166,-.271,.157),
 Vector4(.143,.051,-.274,.186),
 Vector4(.095,-.116,-.281,.162),
]
const SECTIONS=32
static var meshes={}

static func build(painter,head: Node3D,wool: Color,thread: Color):
 var outer=painter.geo.mesh(head,mesh("wool"),Vector3.ZERO,Vector3.ONE,painter.painted(wool,0))
 outer.name="ArcanistHood"
 var lining=painter.geo.mesh(head,mesh("lining"),Vector3.ZERO,Vector3.ONE,painter.painted(wool.darkened(.42),0))
 lining.name="HoodLining"
 var binding=painter.painted(thread.lerp(wool,.27),0).duplicate()
 binding.set_meta("no_character_outline",true)
 painter.geo.mesh(head,mesh("binding"),Vector3.ZERO,Vector3.ONE,binding).name="HoodBinding"

static func cloth(section: float,u: float) -> Vector3:
 var row=clampi(floori(section),0,PROFILE.size()-2)
 var profile=PROFILE[row].lerp(PROFILE[row+1],section-row)
 var x=2.0*u-1.0
 var arch=sqrt(maxf(0.0,1.0-pow(absf(x),1.8)))
 var cross=section/float(PROFILE.size()-1)
 var fold=(sin(TAU*(u*2.9+cross*.40))*.009+sin(TAU*u*5.0)*.0025)*sin(PI*cross)
 var asymmetry=.009*x*arch*(.4+.6*cross)
 return Vector3(x*profile.x+fold*.38,lerpf(profile.z,profile.y,arch)+fold+asymmetry,
  profile.w+pow(absf(x),1.4)*lerpf(.065,-.020,cross)+fold*.54)

static func point(layer: String,u: float,v: float) -> Vector3:
 if layer=="wool":return cloth(v*(PROFILE.size()-1),u)
 if layer=="binding":return cloth(.038+v*.17,u)+Vector3(0,.001,-.003)
 var hem=cloth(0.0,u)
 var inset=Vector3((.5-u)*.032,-.022*sin(PI*u),.029)
 return hem.lerp(hem+inset,v)+Vector3(0,0,.0015)

static func mesh(layer: String) -> ArrayMesh:
 if meshes.has(layer):return meshes[layer]
 var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 var rows=(PROFILE.size()-1)*2 if layer=="wool" else 1
 var winding=[0,2,1,0,3,2] if layer=="lining" else [0,1,2,0,2,3]
 for row in rows:
  for band in SECTIONS:
   var corners=[Vector2i(band,row),Vector2i(band+1,row),Vector2i(band+1,row+1),Vector2i(band,row+1)]
   for index in winding:
    var corner=corners[index]
    var uv=Vector2(corner.x/float(SECTIONS),corner.y/float(rows))
    surface.set_uv(uv);surface.add_vertex(point(layer,uv.x,uv.y))
 surface.generate_normals();surface.index()
 meshes[layer]=surface.commit();return meshes[layer]
