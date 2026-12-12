extends Node3D
## The fallen Binder lifts off the page as flakes of painted paper.

const COLORS=[Color("482f50"),Color("70425b"),Color("b26d61"),Color("d3a569"),Color("ead2a6")]
const FLAKES=32
var flakes: Array[MeshInstance3D]=[]

func build(at: Vector3,inks: Array=COLORS):
 name="LooseInk"
 global_position=at
 var fold=SurfaceTool.new()
 fold.begin(Mesh.PRIMITIVE_TRIANGLES)
 for face in [
  [Vector3(-.43,-.49,0),Vector3(.04,-.07,.17),Vector3(-.12,.55,0),Color.WHITE],
  [Vector3(-.12,.55,0),Vector3(.04,-.07,.17),Vector3(.52,-.27,0),Color(.65,.58,.68)],
  [Vector3(.52,-.27,0),Vector3(.04,-.07,.17),Vector3(-.43,-.49,0),Color(.83,.75,.82)]
 ]:
  for index in 3:
   fold.set_color(face[3]);fold.add_vertex(face[index])
 var shape=fold.commit()
 var materials: Array[StandardMaterial3D]=[]
 for ink in inks:
  var material=StandardMaterial3D.new()
  material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  material.cull_mode=BaseMaterial3D.CULL_DISABLED
  material.albedo_color=ink
  material.vertex_color_use_as_albedo=true
  materials.append(material)
 for index in FLAKES:
  var flake=MeshInstance3D.new();flake.mesh=shape
  flake.material_override=materials[index%materials.size()]
  flake.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  flakes.append(flake);add_child(flake)
 scatter(0.0)

func scatter(progress: float):
 for index in flakes.size():
  var flake=flakes[index]
  var delay=float(index%8)*.026
  var t=clampf((progress-delay)/(1.0-delay),0.0,1.0)
  var angle=float(index)*2.399963
  var lift=Vector3(cos(angle)*(.38+(index%6)*.15),.45+(index%7)*.14,sin(angle)*(.20+(index%5)*.14))
  var start=Vector3(cos(angle)*(.16+(index%5)*.08),(index%4)*.04,sin(angle)*.23)
  flake.position=start+lift*t+Vector3(.50*t*t,.46*sin(t*PI*.5),-.24*t*t)
  flake.rotation=Vector3(angle+t*TAU,angle*.31+t*3.5,angle+t*4.0)
  var size=(.09+float(index%5)*.018)*smoothstep(0.0,.16,t)*(1.0-smoothstep(.56,1.0,t))
  flake.visible=size>.001
  flake.scale=Vector3.ONE*maxf(size,.001)
