extends RefCounted
## Colored panels and dark leading occupy only the crown of the arch.

const Stone=preload("res://scripts/fortification.gd")
const SECTORS=10
const LEAD=Color("423a32")
const QUARRY_GLASS=[Color("718c8f"),Color("99a57d"),Color("c1a56b"),Color("947776"),Color("728184")]
static var glass: ArrayMesh
static var paint: StandardMaterial3D

static func point(angle: float,radius: float,depth: float) -> Vector3:
 var position=Vector2.from_angle(angle)*radius
 return Vector3(position.x,maxf(0.0,position.y),depth)

static func shape() -> ArrayMesh:
 if glass!=null:return glass
 var tool=SurfaceTool.new()
 tool.begin(Mesh.PRIMITIVE_TRIANGLES)
 for sector in SECTORS:
  var start=PI*sector/SECTORS
  var end=PI*(sector+1)/SECTORS
  var reflected=mini(sector,SECTORS-1-sector)
  for step in 3:
   var a=lerpf(start,end,step/3.0)
   var b=lerpf(start,end,(step+1)/3.0)
   Stone.triangle(tool,Vector3.ZERO,point(a,1.0,0),point(b,1.0,0),Vector3.BACK,LEAD)
   var tint=QUARRY_GLASS[reflected].darkened((2-step)*.035)
   var inner=.245
   var joint=.66
   var left=a+.014 if step==0 else a
   var right=b-.014 if step==2 else b
   Stone.quad(tool,[point(left,inner,.004),point(left,joint-.012,.004),
    point(right,joint-.012,.004),point(right,inner,.004)],Vector3.BACK,tint)
   Stone.quad(tool,[point(left,joint+.012,.004),point(left,.968,.004),
    point(right,.968,.004),point(right,joint+.012,.004)],Vector3.BACK,tint.darkened(.22))
   Stone.triangle(tool,Vector3(0,0,.004),point(a,.215,.004),point(b,.215,.004),Vector3.BACK,Color("c0a571"))
 glass=tool.commit()
 return glass

static func build(scenery,parent: Node3D,position: Vector3,radius: float) -> MeshInstance3D:
 if paint==null:
  paint=StandardMaterial3D.new()
  paint.vertex_color_use_as_albedo=true
  paint.vertex_color_is_srgb=true
  paint.cull_mode=BaseMaterial3D.CULL_DISABLED
  paint.roughness=.62
  paint.emission_enabled=true
  paint.emission=Color("a6946b")
  paint.emission_energy_multiplier=.10
 var window=scenery.mesh(parent,shape(),position,Vector3.ONE*radius,paint)
 window.name="AbbeyFanlight"
 window.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 return window
