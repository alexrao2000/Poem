extends RefCounted
## Bake recovery from each fighter’s wounded and ready poses. Their
## intermediate foot and hand contacts depend on the fighter and equipment.

const Pose=preload("res://scripts/skeletal_pose.gd")
const Gesture=preload("res://scripts/charter_staff_motion.gd")
const ShieldMotion=preload("res://scripts/sable_knight_motion.gd")
const STANDING_TREATMENT="StandingTreatment"
const TREATMENT_READY=.25
const TREATMENT_RECEIVE=.68
const CLIP="CharterWardenRise"
const RANGER_CLIP="SeraBracedRise"
const RANGER_DURATION=.93
const TEM_CLIP="TemRisesUnderHisBow"
const TEM_DURATION=1.02
const SABLE_CLIP="SableGathersHerShield"
const SABLE_DURATION=1.06
const ARDEN_CLIP="ArdenSetsHisFeet"
const JORY_CLIP="JoryCollectsHisMare"
const JORY_DURATION=.96
const JORY_FOOT_CLIP="JoryFindsHisFooting"
const DURATIONS={"recruit_meret":.98,"recruit_linnet":1.04}
const RANGER_WEIGHT=[
 [0.0,Vector3.ZERO],[.20,Vector3(.018,-.041,.016)],[.42,Vector3(.054,-.10,.005)],
 [.61,Vector3(.041,-.079,.039)],[.77,Vector3(.026,-.050,.063)],[1.0,Vector3.ZERO],
]
const TEM_WEIGHT=[
 [0.0,Vector3.ZERO],[.22,Vector3(-.042,-.025,.018)],[.45,Vector3(-.086,-.078,.035)],
 [.66,Vector3(-.051,-.093,.071)],[.82,Vector3(-.021,-.041,.072)],[1.0,Vector3.ZERO],
]
const MERET_WEIGHT=[
 [0.0,Vector3.ZERO],[.22,Vector3(.035,.022,-.005)],
 [.43,Vector3(.078,.025,.035)],[.65,Vector3(.052,-.055,.071)],
 [.77,Vector3(.045,-.035,.049)],[1.0,Vector3.ZERO],
]
const LINNET_WEIGHT=[
 [0.0,Vector3.ZERO],[.25,Vector3(.061,.028,-.020)],
 [.43,Vector3(.018,.048,.045)],[.63,Vector3(-.043,-.057,.095)],
 [.79,Vector3(-.037,-.025,.055)],[1.0,Vector3.ZERO],
]
const SABLE_WEIGHT=[
 [0.0,Vector3.ZERO],[.19,Vector3(-.022,-.014,.027)],
 [.37,Vector3(-.063,-.029,.066)],[.60,Vector3(-.055,-.067,.082)],
 [.76,Vector3(-.025,-.048,.083)],[1.0,Vector3.ZERO],
]
const ARDEN_WEIGHT=[
 [0.0,Vector3.ZERO],[.18,Vector3(.016,-.009,.035)],[.38,Vector3(.113,.018,.049)],
 [.60,Vector3(.142,-.057,.076)],[.81,Vector3(.056,-.043,.077)],[1.0,Vector3.ZERO],
]
const JORY_FOOT_WEIGHT=[
 [0.0,Vector3.ZERO],[.24,Vector3(-.045,.016,.046)],[.45,Vector3(-.087,.036,.098)],
 [.65,Vector3(-.081,-.047,.08)],[.79,Vector3(-.044,-.051,.052)],[1.0,Vector3.ZERO],
]
const PROFILES={
 "sera":{"clip":RANGER_CLIP,"duration":RANGER_DURATION,"weight":RANGER_WEIGHT,"crouch_pose":.321,"turn":.61},
 "recruit_tem":{"clip":TEM_CLIP,"duration":TEM_DURATION,"weight":TEM_WEIGHT,"crouch_pose":.36,"turn":.69},
 "recruit_sable":{"clip":SABLE_CLIP,"duration":SABLE_DURATION,"weight":SABLE_WEIGHT,"crouch_pose":.297,"phases":Vector3(.35,.69,.72)},
 "recruit_arden":{"clip":ARDEN_CLIP,"duration":1.10,"weight":ARDEN_WEIGHT,"crouch_pose":.34,"phases":Vector3(.39,.72,.74)},
 "recruit_jory":{"clip":JORY_FOOT_CLIP,"duration":1.08,"weight":JORY_FOOT_WEIGHT,"crouch_pose":.32,"phases":Vector3(.38,.66,.71)},
 "recruit_meret":{"clip":CLIP,"duration":DURATIONS.recruit_meret,"weight":MERET_WEIGHT,"crouch_pose":.297,"phases":Vector3(.37,.66,.76)},
 "recruit_linnet":{"clip":CLIP,"duration":DURATIONS.recruit_linnet,"weight":LINNET_WEIGHT,"crouch_pose":.297,"phases":Vector3(.43,.64,.71)},
}
const LEFT=["thigh_l","calf_l","foot_l","ball_l"]
const RIGHT=["thigh_r","calf_r","foot_r","ball_r"]
const FREE_ARM=["upperarm_l","lowerarm_l","hand_l"]

# Bake the patient's stance from the current idle pose. The first section
# relaxes the guard before the dialogue; the second reacts to the seal.
static func install_treatment(player: AnimationPlayer,rig: Skeleton3D,poses: Dictionary,lower_sword: bool) -> bool:
 var hips=rig.find_bone("pelvis");var chest=rig.find_bone("spine_02");var neck=rig.find_bone("neck_01")
 var legs=[LEFT.map(rig.find_bone),RIGHT.map(rig.find_bone)]
 if (legs[0]+legs[1]+[hips,chest,neck]).has(-1):return false
 var left=FREE_ARM.map(rig.find_bone);var right=["upperarm_r","lowerarm_r","hand_r"].map(rig.find_bone)
 var tip=Vector3.ZERO;var axis=Vector3.ZERO
 if lower_sword and not rig.has_node("EstocArm") and not (left+right).has(-1):
  var grip=rig.get_node_or_null("WeaponHand/Grip")
  if grip!=null and grip.has_node("Weapon/TrailTip") and grip.has_node("Weapon/TrailInner"):
   var weapon=grip.get_node("Weapon")
   tip=grip.transform*weapon.transform*weapon.get_node("TrailTip").position
   var inner=grip.transform*weapon.transform*weapon.get_node("TrailInner").position
   axis=inner.direction_to(tip)
 var initial=local_poses(rig)
 var feet=legs.map(func(leg):return foot_pose(rig,leg))
 var available_lift=.14
 for leg in legs:
  var hip=Pose.global_pose(rig,leg[0]).origin
  var knee=Pose.global_pose(rig,leg[1]).origin
  var ankle=Pose.global_pose(rig,leg[2]).origin
  var extension=hip.distance_to(knee)+knee.distance_to(ankle)-.014
  var horizontal=Vector2(hip.x-ankle.x,hip.z-ankle.z).length()
  available_lift=minf(available_lift,maxf(0.0,sqrt(maxf(0.0,extension*extension-horizontal*horizontal))-(hip.y-ankle.y)))
 var ready=player.get_animation(poses.idle.clip)
 var clip=Animation.new();clip.length=TREATMENT_READY+TREATMENT_RECEIVE
 var tracks=make_tracks(rig,clip,ready,ready)
 var times=[]
 for frame in range(16):times.append(TREATMENT_READY*frame/15.0)
 for frame in range(1,42):times.append(TREATMENT_READY+TREATMENT_RECEIVE*frame/41.0)
 for time in times:
  apply(rig,initial)
  var relax=smoothstep(0.0,TREATMENT_READY,time)
  var response=clampf((time-TREATMENT_READY)/TREATMENT_RECEIVE,0.0,1.0)
  var breathe=smoothstep(.06,.43,response)*(1.0-smoothstep(.63,1.0,response))
  if relax>0.0:
   var parent=Pose.global_pose(rig,rig.get_bone_parent(hips)).basis.inverse()
   var rise=(.76*relax+.24*breathe)*available_lift
   rig.set_bone_pose_position(hips,rig.get_bone_pose_position(hips)+parent*Vector3.UP*rise)
   for side in 2:Pose.place_foot(rig,legs[side],feet[side].ankle,feet[side].toe,feet[side].pole)
   Pose.turn(rig,chest,Basis(Vector3.RIGHT,-.19*relax-.08*breathe))
   Pose.turn(rig,neck,Basis(Vector3.RIGHT,.09*relax+.04*breathe))
   if axis.length_squared()>.01:relax_blade(rig,left,right,tip,axis,relax,breathe)
  write_tracks(rig,clip,tracks,time)
 apply(rig,initial);rig.force_update_all_bone_transforms()
 var library=player.get_animation_library("")
 if library.has_animation(STANDING_TREATMENT):library.remove_animation(STANDING_TREATMENT)
 if library.add_animation(STANDING_TREATMENT,clip)!=OK:return false
 poses.treatment_ready={"clip":STANDING_TREATMENT,"from":0.0,"to":TREATMENT_READY,"duration":TREATMENT_READY}
 poses.receive_treatment={"clip":STANDING_TREATMENT,"from":TREATMENT_READY,"to":clip.length,"duration":TREATMENT_RECEIVE}
 return true

static func relax_blade(rig: Skeleton3D,left: Array,right: Array,tip: Vector3,axis: Vector3,relax: float,breathe: float):
 var shoulder=Pose.global_pose(rig,right[0]).origin
 var hand=Pose.global_pose(rig,right[2])
 var lowered=shoulder+Vector3(-.06,-.43,-.02)
 var wrist=hand.origin.lerp(lowered,relax)
 # Angle the blade down and away from the healer, preserving the grip and
 # enough clearance for each blade's length.
 var downward=clampf((lowered.y-.19)/maxf(.3,tip.length()),.10,.52)
 var away=Vector3(-.9,0,-.44).normalized()*sqrt(1.0-downward*downward)-Vector3.UP*downward
 var blade=Basis(Pose.Contact.rotation_between((hand.basis*axis).normalized(),away))*hand.basis
 var elbow=Pose.global_pose(rig,right[1]).origin
 var bend=(elbow-shoulder).slide(shoulder.direction_to(hand.origin)).normalized()
 Pose.place_chain(rig,right,wrist,bend.slerp(Vector3(-.8,-.6,-.25).normalized(),relax))
 Pose.align(rig,right[2],hand.basis.orthonormalized().slerp(blade.orthonormalized(),relax))
 shoulder=Pose.global_pose(rig,left[0]).origin;hand=Pose.global_pose(rig,left[2])
 var resting=shoulder+Vector3(.02,-.41,.05)
 var chestward=shoulder+Vector3(-.13,-.18,.27)
 elbow=Pose.global_pose(rig,left[1]).origin
 bend=(elbow-shoulder).slide(shoulder.direction_to(hand.origin)).normalized()
 Pose.place_chain(rig,left,hand.origin.lerp(resting.lerp(chestward,breathe),relax),bend.slerp(Vector3(.72,-.55,-.28).normalized(),relax))
 Pose.align(rig,left[2],hand.basis.orthonormalized())

static func install(player: AnimationPlayer,rig: Skeleton3D,id: String,poses: Dictionary) -> String:
 var down=poses.down
 var idle=poses.idle
 var fall=player.get_animation(down.clip)
 var ready=player.get_animation(idle.clip)
 var left=LEFT.map(rig.find_bone);var right=RIGHT.map(rig.find_bone)
 var arm=FREE_ARM.map(rig.find_bone)
 var hips=rig.find_bone("pelvis")
 var chest=rig.find_bone("spine_02")
 var neck=rig.find_bone("neck_01")
 if (left+right+arm+[hips,chest,neck]).has(-1):return "Recovery needs a complete infantry armature."
 var meret=id=="recruit_meret"
 var tem=id=="recruit_tem"
 var ranger=id=="sera" or tem
 var knight=id=="recruit_sable"
 var sword=id=="recruit_arden"
 var lance=id=="recruit_jory"
 var shield=rig.get_node_or_null("KnightShield/Plate") as Node3D if knight else null
 if knight and shield==null:return "Sable’s recovery needs her fitted shield."
 var profile=PROFILES[id]
 var clip_name: String=profile.clip
 var duration: float=profile.duration
 var time: Vector3=profile.get("phases",Vector3.ZERO)
 var turn_at: float=profile.get("turn",0.0)
 var clip=Animation.new();clip.length=duration
 var tracks=make_tracks(rig,clip,fall,ready)
 var original=local_poses(rig)
 var floor_pose=sample(rig,original,fall,tracks,0,down.to)
 if lance:
  var wrist=Pose.global_pose(rig,rig.find_bone("hand_r")).origin
  ShieldMotion.key_grip(clip,"foot_wounded_hand",[[0.0,wrist],[duration,wrist]])
 var floor_feet=[foot_pose(rig,left),foot_pose(rig,right)]
 var seated: Array[Transform3D]=[]
 if not ranger:seated=sample(rig,original,fall,tracks,0,lerpf(down.from,down.to,.401))
 var crouched=sample(rig,original,fall,tracks,0,lerpf(down.from,down.to,profile.crouch_pose))
 var stance=sample(rig,original,ready,tracks,1,idle.from)
 var ready_feet=[foot_pose(rig,left),foot_pose(rig,right)]
 var fingers={}
 var opened=player.get_animation("Spell_Simple_Shoot")
 for entry in tracks:
  var bone=entry.bone
  var bone_name=rig.get_bone_name(bone)
  if entry.type==Pose.ROT and bone_name.ends_with("_l") and bone_name.get_slice("_",0) in Gesture.DIGITS:
   var index=opened.find_track(clip.track_get_path(entry.key),Pose.ROT)
   if index>=0:fingers[bone]=opened.rotation_track_interpolate(index,.20)
 var frames=ceili(duration*75)
 for frame in range(frames+1):
  var progress=float(frame)/frames
  if frame==0:apply(rig,floor_pose)
  elif frame==frames:apply(rig,stance)
  else:
   if ranger:
    if progress<turn_at:blend(rig,floor_pose,crouched,smoothstep(.02,turn_at,progress))
    else:blend(rig,crouched,stance,smoothstep(turn_at,.99,progress))
   else:
    if progress<time.x:blend(rig,floor_pose,seated,smoothstep(.025,time.x,progress))
    elif progress<time.y:blend(rig,seated,crouched,smoothstep(time.x,time.y,progress))
    else:blend(rig,crouched,stance,smoothstep(time.z,1.0,progress))
   var shift=curve(profile.weight,progress)
   var parent=Pose.global_pose(rig,rig.get_bone_parent(hips)).basis
   rig.set_bone_pose_position(hips,rig.get_bone_pose_position(hips)+parent.inverse()*shift)
   if tem:
    place_boot(rig,right,floor_feet[1],ready_feet[1],progress,.065,.39,.092)
    place_boot(rig,left,floor_feet[0],ready_feet[0],progress,.26,.64,.097)
    steady_arrows(rig,arm,chest,neck,progress)
   elif ranger:
    place_boot(rig,left,floor_feet[0],ready_feet[0],progress,.042,.326,.034)
    place_boot(rig,right,floor_feet[1],ready_feet[1],progress,.26,.64,.112)
    brace_with_bow(rig,arm,left,chest,neck,progress)
   elif knight:
    place_boot(rig,right,floor_feet[1],ready_feet[1],progress,.076,.408,.087)
    place_boot(rig,left,floor_feet[0],ready_feet[0],progress,.33,.668,.092)
    gather_shield(rig,arm,shield.transform,chest,neck,progress)
   elif sword:
    place_boot(rig,left,floor_feet[0],ready_feet[0],progress,.055,.41,.088)
    place_boot(rig,right,floor_feet[1],ready_feet[1],progress,.34,.69,.109)
    brace_beside_sword(rig,arm,hips,chest,neck,progress)
   elif lance:
    place_boot(rig,right,floor_feet[1],ready_feet[1],progress,.075,.39,.11)
    place_boot(rig,left,floor_feet[0],ready_feet[0],progress,.36,.67,.075)
    brace_beside_lance(rig,arm,right,chest,neck,progress)
   else:
    place_heel(rig,right,floor_feet[1],ready_feet[1],progress,.073,.358 if meret else .397,.128)
    place_heel(rig,left,floor_feet[0],ready_feet[0],progress,.392 if meret else .418,.60,.066)
    var lean=sin(PI*smoothstep(.12,1.0,progress))
    Pose.turn(rig,chest,Basis.from_euler(Vector3(.20 if meret else .075,-.11 if meret else .32,-.15 if meret else .17)*lean))
    Pose.turn(rig,neck,Basis.from_euler(Vector3(-.11,.02 if meret else .12,.06)*lean))
    reach_with_free_hand(rig,arm,left,chest,fingers,progress,meret)
  write_tracks(rig,clip,tracks,progress*duration)
 var estoc=sword and rig.has_node("EstocArm")
 if ranger or estoc or lance:
  var carry=clip.add_track(Animation.TYPE_VALUE)
  var carrier="WeaponHand/Bow" if ranger else "WeaponHand/Grip" if lance else "EstocArm"
  var property="foot_recovery_carry" if lance else "recovery_carry"
  clip.track_set_path(carry,NodePath("Armature/Skeleton3D/"+carrier+":"+property))
  for frame in range(frames+1):
   var progress=float(frame)/frames
   clip.track_insert_key(carry,progress*duration,smoothstep(.11 if lance else .32,.94,progress))
 if estoc:
  var hold=clip.add_track(Animation.TYPE_VALUE)
  clip.track_set_path(hold,NodePath("Armature/Skeleton3D/EstocArm:holding"))
  clip.value_track_set_update_mode(hold,Animation.UPDATE_DISCRETE)
  clip.track_insert_key(hold,0.0,true)
 apply(rig,original)
 rig.force_update_all_bone_transforms()
 if player.get_animation_library("").add_animation(clip_name,clip)!=OK:return "Could not add the infantry recovery."
 poses.revive={"clip":clip_name,"from":0.0,"to":duration,"duration":duration}
 if lance:poses.revive.grip_pose="foot_revive"
 return ""

static func install_mounted(player: AnimationPlayer,rig: Skeleton3D,poses: Dictionary) -> String:
 var fall=player.get_animation(poses.down.clip)
 fall.loop_mode=Animation.LOOP_NONE
 var idle=player.get_animation(poses.idle.clip)
 var chest=rig.find_bone("spine_02")
 var neck=rig.find_bone("neck_01")
 if chest<0 or neck<0:return "Mounted recovery needs the fitted torso and head."
 var clip=Animation.new();clip.length=JORY_DURATION
 var tracks=make_tracks(rig,clip,fall,idle)
 var original=local_poses(rig)
 var wounded=sample(rig,original,fall,tracks,0,poses.down.to)
 var ready=sample(rig,original,idle,tracks,1,poses.idle.from)
 var values={}
 var channels={
  "slump":"Armature/Skeleton3D/WeaponHand/Grip:slump",
  "carry":"Armature/Skeleton3D/WeaponHand/Grip:recovery_carry",
  "brace":"../Mount:brace",
 }
 for key in channels:
  values[key]=clip.add_track(Animation.TYPE_VALUE)
  clip.track_set_path(values[key],NodePath(channels[key]))
 var frames=ceili(JORY_DURATION*75)
 for frame in range(frames+1):
  var progress=float(frame)/frames
  var up=smoothstep(.18,.97,progress)
  var gather=smoothstep(.08,.35,progress)*(1.0-smoothstep(.52,.98,progress))
  var time=progress*JORY_DURATION
  blend(rig,wounded,ready,up)
  Pose.turn(rig,chest,Basis.from_euler(Vector3(.12,.15,.08)*gather))
  Pose.turn(rig,neck,Basis.from_euler(Vector3(.23,-.21,-.055)*gather))
  write_tracks(rig,clip,tracks,time)
  clip.track_insert_key(values.slump,time,1.0-up)
  clip.track_insert_key(values.carry,time,smoothstep(.30,.93,progress))
  clip.track_insert_key(values.brace,time,Vector3(.067,-.041,-.022)*gather)
 apply(rig,original)
 rig.force_update_all_bone_transforms()
 if player.get_animation_library("").add_animation(JORY_CLIP,clip)!=OK:return "Could not add Jory’s mounted recovery."
 poses.revive={"clip":JORY_CLIP,"from":0.0,"to":JORY_DURATION,"duration":JORY_DURATION}
 return ""

static func write_tracks(rig: Skeleton3D,clip: Animation,tracks: Array,time: float):
 for entry in tracks:
  var bone=entry.bone
  match entry.type:
   Pose.POS:clip.position_track_insert_key(entry.key,time,rig.get_bone_pose_position(bone))
   Pose.ROT:clip.rotation_track_insert_key(entry.key,time,rig.get_bone_pose_rotation(bone))
   Pose.SCL:clip.scale_track_insert_key(entry.key,time,rig.get_bone_pose_scale(bone))

static func make_tracks(rig: Skeleton3D,clip: Animation,fall: Animation,ready: Animation) -> Array:
 var tracks=[]
 for source in [fall,ready]:
  for index in source.get_track_count():
   var type=source.track_get_type(index)
   if type not in [Pose.POS,Pose.ROT,Pose.SCL]:continue
   var path=source.track_get_path(index)
   if clip.find_track(path,type)>=0:continue
   var bone=rig.find_bone(path.get_concatenated_subnames())
   if bone<0:continue
   var key=clip.add_track(type);clip.track_set_path(key,path)
   tracks.append({"key":key,"bone":bone,"type":type,"source":[fall.find_track(path,type),ready.find_track(path,type)]})
 return tracks

static func sample(rig: Skeleton3D,original: Array[Transform3D],clip: Animation,tracks: Array,source: int,time: float) -> Array[Transform3D]:
 apply(rig,original)
 var sampling=[]
 for entry in tracks:
  var index=entry.source[source]
  if index>=0:sampling.append([index,entry.key,entry.bone,entry.type])
 Pose.sample(clip,sampling,rig,time)
 return local_poses(rig)

static func local_poses(rig: Skeleton3D) -> Array[Transform3D]:
 var result: Array[Transform3D]=[]
 for bone in rig.get_bone_count():result.append(rig.get_bone_pose(bone))
 return result

static func apply(rig: Skeleton3D,poses: Array[Transform3D]):
 for bone in poses.size():rig.set_bone_pose(bone,poses[bone])

static func blend(rig: Skeleton3D,first: Array[Transform3D],last: Array[Transform3D],weight: float):
 for bone in first.size():rig.set_bone_pose(bone,first[bone].interpolate_with(last[bone],weight))

static func foot_pose(rig: Skeleton3D,leg: Array) -> Dictionary:
 var ankle=Pose.global_pose(rig,leg[2])
 var hip=Pose.global_pose(rig,leg[0]).origin
 var knee=Pose.global_pose(rig,leg[1]).origin
 return {"ankle":ankle,"toe":rig.get_bone_pose_rotation(leg[3]),
  "pole":(knee-hip).slide(hip.direction_to(ankle.origin)).normalized()}

static func place_heel(rig: Skeleton3D,leg: Array,down: Dictionary,ready: Dictionary,progress: float,start: float,finish: float,lift: float):
 var travel=smoothstep(start,finish,progress)
 var bend=smoothstep(start,finish+.05,progress)
 var ankle: Transform3D=down.ankle.interpolate_with(ready.ankle,travel)
 ankle.origin.y+=sin(PI*travel)*lift
 var pole: Vector3=down.pole.lerp(ready.pole,bend)
 var tucked=smoothstep(start,finish,progress)*(1.0-smoothstep(.40,.64,progress))
 var folded=Vector3(signf(ready.ankle.origin.x)*.12,.86,.48)
 pole=pole.lerp(folded,tucked)
 Pose.place_foot(rig,leg,ankle,down.toe.slerp(ready.toe,travel),pole)

static func curve(keys: Array,progress: float) -> Vector3:
 for index in range(1,keys.size()):
  var finish=keys[index]
  if progress>finish[0]:continue
  var start=keys[index-1]
  return start[1].lerp(finish[1],smoothstep(start[0],finish[0],progress))
 return Vector3.ZERO

static func reach_with_free_hand(rig: Skeleton3D,arm: Array,leg: Array,chest: int,fingers: Dictionary,progress: float,meret: bool):
 var plant=smoothstep(.045,.28,progress)*(1.0-smoothstep(.34,.53,progress))
 var gather=smoothstep(.39,.64,progress)*(1.0-smoothstep(.73,.98,progress))
 var weight=maxf(plant,gather)
 if weight<=0.0:return
 var hand=Pose.global_pose(rig,arm[2])
 var shoulder=Pose.global_pose(rig,arm[0]).origin
 var elbow=Pose.global_pose(rig,arm[1]).origin
 var knee=Pose.global_pose(rig,leg[1]).origin
 var thigh=Pose.global_pose(rig,leg[0]).origin
 var rib=Pose.global_pose(rig,chest).origin
 var floor_hand=Vector3(.37 if meret else .43,.102,-.76 if meret else -.73)
 var steady_hand=knee.lerp(thigh,.28)+Vector3(.086,.113,.110) if meret else rib+Vector3(.036,.018,.234)
 var floor_palm=Gesture.palm_basis(Vector3(.2,0,.98),Vector3.DOWN)
 var steady_palm=Gesture.palm_basis(Vector3(-.14,-.48,.85),Vector3.DOWN) if meret else Gesture.palm_basis(Vector3(-.80,.56,.19),Vector3.BACK)
 var change=smoothstep(.40,.57,progress)
 var target=hand.origin.lerp(floor_hand.lerp(steady_hand,change),weight)
 var pole=shoulder.direction_to(elbow).lerp(Vector3(.78,-.48,-.27).normalized(),weight)
 Pose.place_chain(rig,arm,target,pole)
 Pose.align(rig,arm[2],hand.basis.orthonormalized().slerp(floor_palm.slerp(steady_palm,change),weight))
 for bone in fingers:
  var current=rig.get_bone_pose_rotation(bone)
  rig.set_bone_pose_rotation(bone,current.slerp(fingers[bone],weight))

# Sera braces a palm before gathering her boots; the bow stays in her right hand.
static func brace_with_bow(rig: Skeleton3D,arm: Array,left: Array,chest: int,neck: int,progress: float):
 var roll=smoothstep(.035,.24,progress)*(1.0-smoothstep(.45,.79,progress))
 Pose.turn(rig,chest,Basis.from_euler(Vector3(.25,-.17,-.19)*roll))
 Pose.turn(rig,neck,Basis.from_euler(Vector3(.17,.15,.09)*roll))
 var brace=smoothstep(.03,.25,progress)*(1.0-smoothstep(.35,.59,progress))
 var gather=smoothstep(.37,.57,progress)*(1.0-smoothstep(.67,.96,progress))
 var weight=maxf(brace,gather)
 if weight<=0.0:return
 var hand=Pose.global_pose(rig,arm[2])
 var knee=Pose.global_pose(rig,left[1]).origin
 var floor_hand=Vector3(.32,.073,-.666)
 var steadied=knee+Vector3(.055,.119,.083)
 var change=smoothstep(.40,.61,progress)
 var target=hand.origin.lerp(floor_hand.lerp(steadied,change),weight)
 var palm=Gesture.palm_basis(Vector3(-.06,-.26,.94),Vector3.DOWN)
 Pose.place_chain(rig,arm,target,Vector3(.86,-.36,-.34).normalized())
 Pose.align(rig,arm[2],hand.basis.orthonormalized().slerp(palm,weight))

static func place_boot(rig: Skeleton3D,leg: Array,down: Dictionary,ready: Dictionary,progress: float,start: float,finish: float,lift: float):
 var travel=smoothstep(start,finish,progress)
 var ankle: Transform3D=down.ankle.interpolate_with(ready.ankle,travel)
 ankle.origin.y+=sin(PI*travel)*lift
 var tuck=smoothstep(start,finish,progress)*(1.0-smoothstep(.57,.84,progress))
 var folded=Vector3(signf(ready.ankle.origin.x)*.29,.87,.84)
 var pole: Vector3=down.pole.lerp(ready.pole,travel).lerp(folded,tuck)
 Pose.place_foot(rig,leg,ankle,down.toe.slerp(ready.toe,travel),pole)

static func gather_shield(rig: Skeleton3D,arm: Array,mount: Transform3D,chest: int,neck: int,progress: float):
 var lean=smoothstep(.14,.42,progress)*(1.0-smoothstep(.72,1.0,progress))
 Pose.turn(rig,chest,Basis.from_euler(Vector3(.19,-.04,-.12)*lean))
 Pose.turn(rig,neck,Basis.from_euler(Vector3(-.13,.11,.06)*lean))
 var raised=smoothstep(.31,.69,progress)*(1.0-smoothstep(.80,1.0,progress))
 ShieldMotion.aim_shield(rig,arm[0],arm[1],mount,Vector3(-.025,-.155,.294),Vector3(.17,.27,.18),raised*.80)

static func steady_arrows(rig: Skeleton3D,arm: Array,chest: int,neck: int,progress: float):
 var lean=smoothstep(.12,.43,progress)*(1.0-smoothstep(.68,.99,progress))
 Pose.turn(rig,chest,Basis.from_euler(Vector3(.18,.18,.19)*lean))
 Pose.turn(rig,neck,Basis.from_euler(Vector3(-.10,-.09,-.12)*lean))
 var weight=smoothstep(.24,.54,progress)*(1.0-smoothstep(.73,.98,progress))
 if weight<=0.0:return
 var hand=Pose.global_pose(rig,arm[2])
 var resting=Pose.global_pose(rig,chest).origin+Vector3(-.05,-.13,.22)
 var palm=Gesture.palm_basis(Vector3(-.77,.34,.18),Vector3.BACK)
 Pose.place_chain(rig,arm,hand.origin.lerp(resting,weight),Vector3(.64,-.63,-.43).normalized())
 Pose.align(rig,arm[2],hand.basis.orthonormalized().slerp(palm,weight))

static func brace_beside_sword(rig: Skeleton3D,arm: Array,hips: int,chest: int,neck: int,progress: float):
 var lean=smoothstep(.055,.38,progress)*(1.0-smoothstep(.71,.99,progress))
 Pose.turn(rig,chest,Basis.from_euler(Vector3(.27,-.22,-.20)*lean))
 Pose.turn(rig,neck,Basis.from_euler(Vector3(-.16,.14,.13)*lean))
 var brace=smoothstep(.05,.27,progress)*(1.0-smoothstep(.36,.59,progress))
 var gather=smoothstep(.43,.64,progress)*(1.0-smoothstep(.77,.98,progress))
 var weight=maxf(brace,gather)
 if weight<=0.0:return
 var hand=Pose.global_pose(rig,arm[2])
 var floor_hand=Vector3(.46,.110,-.67)
 var belt_hand=Pose.global_pose(rig,hips).origin+Vector3(.08,.15,.223)
 var transition=smoothstep(.40,.61,progress)
 var palm=Gesture.palm_basis(Vector3(.1,-.08,.98),Vector3.DOWN)
 var belt=Gesture.palm_basis(Vector3(-.85,-.16,.44),Vector3.BACK)
 Pose.place_chain(rig,arm,hand.origin.lerp(floor_hand.lerp(belt_hand,transition),weight),Vector3(.56,-.37,-.74).normalized())
 Pose.align(rig,arm[2],hand.basis.orthonormalized().slerp(palm.slerp(belt,transition),weight))

static func brace_beside_lance(rig: Skeleton3D,arm: Array,right: Array,chest: int,neck: int,progress: float):
 var lean=smoothstep(.11,.46,progress)*(1.0-smoothstep(.68,.98,progress))
 Pose.turn(rig,chest,Basis.from_euler(Vector3(.28,-.20,.12)*lean))
 Pose.turn(rig,neck,Basis.from_euler(Vector3(-.17,.17,-.13)*lean))
 var brace=smoothstep(.07,.36,progress)*(1.0-smoothstep(.66,.95,progress))
 if brace<=0.0:return
 var hand=Pose.global_pose(rig,arm[2])
 var knee=Pose.global_pose(rig,right[1]).origin
 var target=knee+Vector3(.13,.115,.07)
 var palm=Gesture.palm_basis(Vector3(-.38,-.27,.88),Vector3.DOWN)
 Pose.place_chain(rig,arm,hand.origin.lerp(target,brace),Vector3(.81,-.35,-.33).normalized())
 Pose.align(rig,arm[2],hand.basis.orthonormalized().slerp(palm,brace))
