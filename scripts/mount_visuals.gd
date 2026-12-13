extends RefCounted
# Original mounted silhouettes share the actor's existing joint batching. Coat
# palettes follow each rider's map artwork; head and tail remain articulated.

const Body=preload("res://scripts/mount_body.gd")
const Head=preload("res://scripts/mount_head.gd")
const Hair=preload("res://scripts/mount_hair.gd")
const Tack=preload("res://scripts/saddlecloth.gd")
const Reins=preload("res://scripts/mounted_reins.gd")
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
const RIGHT_FORELEG=2
const PALETTES={
 "recruit_jory":{"coat":"584039","mane":"2f2827","muzzle":"443639","marking":"dac4a5"},
 "bram":{"coat":"8b5d43","mane":"392e29","muzzle":"665044","marking":"e6c7a1","star":true},
 "una":{"coat":"e5decf","mane":"b9aa93","muzzle":"82796f"},
 "elian":{"coat":"9fa8ad","mane":"e6e3d9","muzzle":"606a72"},
 "enemy_rider":{"coat":"48454f","mane":"25232d","muzzle":"69616f","saddlecloth":"753c3e"},
 "orr":{"coat":"443538","mane":"241f27","muzzle":"58444a"},
 "linn":{"coat":"60575a","mane":"29252b","muzzle":"4d4548"}
}
const MANES={"recruit_jory":"swept","bram":"roached","una":"button_braids","elian":"running_braid"}
static var painted_coat: StandardMaterial3D
static var painted_hair: StandardMaterial3D
static var body_coats={}

static func palette(id: String) -> Dictionary:
 return PALETTES.get(id,{"coat":"77513a","mane":"392e29","muzzle":"5b3e32"})

static func company_mount_id(unit: Dictionary) -> String:
 var identity=str(unit.get("company_identity",unit.id))
 return identity if PALETTES.has(identity) else str(unit.id)

static func build(painter,actor,id,cloth_color,gold,leather):
 var colors=palette(id);actor.set_meta("mount_appearance",colors)
 var coat=Color(colors.coat);var mane=Color(colors.mane);var muzzle=Color(colors.muzzle)
 var hair_style=MANES.get(id,"loose")
 var geo=painter.geo
 if painted_coat==null:
  painted_coat=StandardMaterial3D.new()
  painted_coat.vertex_color_use_as_albedo=true
  painted_coat.vertex_color_is_srgb=true
  painted_coat.roughness=.89
  painted_hair=painted_coat.duplicate() as StandardMaterial3D
  painted_hair.roughness=.96
 var horse=painter.joint(actor,"Horse",Vector3(0,BODY_HEIGHT,0));actor.register_bone("Horse",horse)
 if not body_coats.has(coat):
  var groomed=painted_coat.duplicate() as StandardMaterial3D
  groomed.albedo_color=coat
  groomed.roughness=.84
  body_coats[coat]=groomed
 var body=geo.mesh(horse,Body.mesh(),Vector3.ZERO,Vector3.ONE,body_coats[coat]);body.name="HorseBody"
 var head=painter.joint(horse,"HorseHead",Vector3(0,.63,-.66));head.rotation.x=HEAD_PITCH;actor.register_bone("HorseHead",head)
 var skull=geo.mesh(head,Head.mesh(coat,muzzle,Color(colors.get("marking","00000000")),colors.get("star",false)),Vector3.ZERO,Vector3.ONE,painted_coat);skull.name="HorseSkull"
 var bridle_leather=geo.material(leather)
 for side in [-1,1]:
  var suffix="Left" if side<0 else "Right"
  var ear=geo.mesh(head,Head.ear(coat,muzzle),Vector3(side*.088,.139,.052),Vector3.ONE,painted_coat)
  ear.name="HorseEar"+suffix;ear.rotation.z=side*-.19
  geo.mesh(head,Head.eye(side),Vector3.ZERO,Vector3.ONE,painted_coat).name="HorseEye"+suffix
  var bit=Reins.BIT*Vector3(side,1,1)
  var ring=geo.mesh(head,Head.bit_ring(),bit-Vector3(0,0,.024),Vector3.ONE,geo.material(gold.darkened(.11)))
  ring.rotation.z=PI*.5;ring.name="BitRing"+suffix
  var angle=.105 if side>0 else PI-.105
  var cheek=Head.surface_point(-.22,angle)
  var keeper=geo.block(head,cheek.lerp(bit,.5),Vector3(.014,cheek.distance_to(bit)+.008,.012),bridle_leather)
  keeper.quaternion=Quaternion(Vector3.UP,(bit-cheek).normalized());keeper.name="BitKeeper"+suffix
 var bridle=geo.mesh(head,Head.bridle(),Vector3.ZERO,Vector3.ONE,bridle_leather);bridle.name="FittedBridle"
 geo.mesh(horse,Hair.mesh("crest",mane,hair_style),Vector3.ZERO,Vector3.ONE,painted_hair).name="HorseMane"
 geo.mesh(head,Hair.mesh("forelock",mane,hair_style),Vector3.ZERO,Vector3.ONE,painted_hair).name="HorseForelock"
 var blanket=geo.material(Color(colors.get("saddlecloth",cloth_color))).duplicate();blanket.cull_mode=BaseMaterial3D.CULL_DISABLED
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
 geo.mesh(tail,Hair.mesh("tail",mane),Vector3.ZERO,Vector3.ONE,painted_hair).name="TailHair"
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

 actor.reins=Reins.new();actor.add_child(actor.reins)
 actor.reins.configure(actor,painter.painted(Color("b1a797"),3))
