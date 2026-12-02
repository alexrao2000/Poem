extends RefCounted
# Original mounted silhouettes share the actor's existing joint batching. Coat
# palettes follow each rider's map artwork; head and tail remain articulated.

const Body=preload("res://scripts/mount_body.gd")
const Head=preload("res://scripts/mount_head.gd")
const Tack=preload("res://scripts/saddlecloth.gd")
const HEAD_PITCH=-.4
const BODY_HEIGHT=1.035
const RIDER_SPREAD=.5
const SADDLE_CENTER=Vector3(0,.395,.055)
const SADDLE_RADII=Vector3(.245,.07,.28)
const HOOF_CENTER=Vector3(0,-.86,-.015)
const HOOF_RADII=Vector3(.075,.055,.10)
const KNEE_CENTER=Vector3(0,-.41,0)
const LOWER_HOOF_CENTER=HOOF_CENTER-KNEE_CENTER
const FOOT_CENTER=Vector3(0,-.45,0)
const LEVEL_HOOF_CENTER=Vector3(0,0,-.015)
const PALETTES={
 "recruit_jory":{"coat":"584039","mane":"2f2827","muzzle":"443639"},
 "bram":{"coat":"8b5d43","mane":"392e29","muzzle":"665044"},
 "una":{"coat":"e5decf","mane":"b9aa93","muzzle":"82796f"},
 "elian":{"coat":"9fa8ad","mane":"e6e3d9","muzzle":"606a72"},
 "orr":{"coat":"443538","mane":"241f27","muzzle":"58444a"},
 "linn":{"coat":"60575a","mane":"29252b","muzzle":"4d4548"}
}
static var painted_coat: StandardMaterial3D
static var body_coats={}

static func palette(id: String) -> Dictionary:
 return PALETTES.get(id,{"coat":"77513a","mane":"392e29","muzzle":"5b3e32"})

static func company_mount_id(unit: Dictionary) -> String:
 var identity=str(unit.get("company_identity",unit.id))
 return identity if PALETTES.has(identity) else str(unit.id)

static func build(painter,actor,id,cloth_color,gold,leather):
 var colors=palette(id);actor.set_meta("mount_appearance",colors)
 var coat=Color(colors.coat);var mane=Color(colors.mane);var muzzle=Color(colors.muzzle)
 var geo=painter.geo
 if painted_coat==null:
  painted_coat=StandardMaterial3D.new()
  painted_coat.vertex_color_use_as_albedo=true
  painted_coat.vertex_color_is_srgb=true
  painted_coat.roughness=.89
 var horse=painter.joint(actor,"Horse",Vector3(0,BODY_HEIGHT,0));actor.register_bone("Horse",horse)
 if not body_coats.has(coat):
  var groomed=painted_coat.duplicate() as StandardMaterial3D
  groomed.albedo_color=coat
  groomed.roughness=.84
  body_coats[coat]=groomed
 var body=geo.mesh(horse,Body.mesh(),Vector3.ZERO,Vector3.ONE,body_coats[coat]);body.name="HorseBody"
 var head=painter.joint(horse,"HorseHead",Vector3(0,.63,-.66));head.rotation.x=HEAD_PITCH;actor.register_bone("HorseHead",head)
 var skull=painter.geo.mesh(head,Head.mesh(coat,muzzle),Vector3.ZERO,Vector3.ONE,painted_coat);skull.name="HorseSkull"
 for side in [-1,1]:
  var ear=painter.ellipsoid(head,Vector3(side*.10,.205,.03),Vector3(.040,.105,.055),coat);ear.rotation.z=side*-.16
  painter.ellipsoid(head,Vector3(side*.10,.21,-.018),Vector3(.020,.065,.012),muzzle)
  painter.ellipsoid(head,Vector3(side*.148,.045,-.11),Vector3(.018,.025,.036),Color("252831"))
  painter.ellipsoid(head,Vector3(side*.162,.055,-.12),Vector3(.006,.008,.01),Color("f1e9d4"))
  painter.ellipsoid(head,Vector3(side*.08,-.055,-.335),Vector3(.02,.016,.008),Color("302d2d"))
  painter.ellipsoid(head,Vector3(side*.15,-.025,-.22),Vector3(.022,.03,.028),gold)
 var bridle=geo.mesh(head,Head.bridle(),Vector3.ZERO,Vector3.ONE,geo.material(leather));bridle.name="FittedBridle"
 for i in range(9):
  var y=.72-i*.061;var z=Body.neck_back(y)
  var drift=sin(float(i)*.70)*.014
  painter.hair_lock(horse,[Vector3(0,y,z),Vector3(.042,y-.045,z+.045),Vector3(.092+drift,y-.158,z+.083)],.040,mane.lightened(.04*(i%2)))
 for side in [-1,1]:
  painter.hair_lock(head,[Vector3(side*.014,.196,.039),Vector3(side*.025,.157,-.119),Vector3(side*.044,.084,-.219)],.032,mane)
 var blanket=geo.material(cloth_color).duplicate();blanket.cull_mode=BaseMaterial3D.CULL_DISABLED
 var thread=geo.material(gold).duplicate();thread.cull_mode=BaseMaterial3D.CULL_DISABLED
 thread.set_meta("no_character_outline",true)
 for side in [-1,1]:
  var panel=geo.mesh(horse,Tack.mesh(side),Vector3.ZERO,Vector3.ONE,blanket)
  panel.name="SaddleclothLeft" if side<0 else "SaddleclothRight"
  var embroidery=geo.mesh(horse,Tack.mesh(side,true),Vector3.ZERO,Vector3.ONE,thread)
  embroidery.name="SaddleTrimLeft" if side<0 else "SaddleTrimRight"
  var attachment=Vector3(side*.245,.395,-.20);var footrest=Vector3(side*.4124,-.1035,-.20)
  var strap=geo.block(horse,(attachment+footrest)*.5,Vector3(.035,attachment.distance_to(footrest),.025),leather)
  strap.quaternion=Quaternion(Vector3.UP,(attachment-footrest).normalized())
  var stirrup=geo.block(horse,footrest,Vector3(.14,.025,.16),gold)
  stirrup.name="LeftStirrup" if side<0 else "RightStirrup"
 var saddle=painter.ellipsoid(horse,SADDLE_CENTER,SADDLE_RADII,leather);saddle.name="SaddleSeat"
 painter.ellipsoid(horse,Vector3(0,.46,-.18),Vector3(.24,.10,.055),leather)
 painter.ellipsoid(horse,Vector3(0,.46,.29),Vector3(.25,.105,.055),leather)
 var tail=painter.joint(horse,"HorseTail",Vector3(0,.10,.62));actor.register_bone("HorseTail",tail)
 for i in range(5):
  var x=(i-2)*.023
  painter.hair_lock(tail,[Vector3(x,0,0),Vector3(x*1.4,-.18,.12),Vector3(x*1.6,-.48,.19),Vector3(x*1.4,-.65,.12)],.044,mane)
 var index=0
 for x in [-.23,.23]:
  for z in [-.4,.43]:
   var hind=z>0.0
   var leg=painter.joint(horse,"Leg"+str(index),Vector3(x,-.12,z));actor.register_bone("HorseLeg"+str(index),leg)
   geo.mesh(leg,Body.limb(false,coat,muzzle,hind),Vector3.ZERO,Vector3.ONE,painted_coat).name="UpperLeg"
   var knee=painter.joint(leg,"HorseKnee",KNEE_CENTER);actor.register_bone("HorseKnee"+str(index),knee)
   geo.mesh(knee,Body.limb(true,coat,muzzle,hind),Vector3.ZERO,Vector3.ONE,painted_coat).name="LowerLeg"
   var foot=painter.joint(knee,"HorseFoot",FOOT_CENTER);actor.register_bone("HorseFoot"+str(index),foot)
   var hoof=geo.mesh(foot,Body.hoof(),LEVEL_HOOF_CENTER,HOOF_RADII,geo.material(Color("3b3638")));hoof.name="Hoof";index+=1

 actor.reins=preload("res://scripts/mounted_reins.gd").new();actor.add_child(actor.reins)
 actor.reins.configure(actor,painter.painted(Color("b1a797"),3))

static func animate_head(head: Node3D,tail: Node3D,elapsed: float,clock: float,pose_name: String):
 var moving=pose_name=="advance"
 var cycle=clock*2 if moving else elapsed*1.52
 var amplitude=.034 if moving else .013
 head.rotation.x=HEAD_PITCH+sin(cycle)*amplitude
 head.rotation.y=sin(cycle*.5+.35)*(.026 if moving else .015)
 head.rotation.z=sin(cycle*.5)*.014
 tail.rotation.z=sin(elapsed*2.3)*(.091 if moving else .045)
