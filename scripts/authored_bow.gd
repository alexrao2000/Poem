extends Node3D
# Original bow geometry and private source-hand poses. Source breathing/gait
# remain; private clips drive fitted draw, release, recovery and victory.
@export var handle_radius=.014
const Projectile=preload("res://scripts/combat_projectile.gd")
const Quiver=preload("res://scripts/quiver_visuals.gd")
const WatchtowerStave=preload("res://scripts/watchtower_stave.gd")
const RangerMotion=preload("res://scripts/tem_bow_motion.gd")
const Recovery=preload("res://scripts/fighter_recovery.gd")
const ARROW_TAIL=Vector3(0,0,Projectile.ARROW_LENGTH*.5)
const PICK_UP=.26
const CLEAR_QUIVER=.51
const SEAT_ARROW=.82
const PREPARATIONS={
 "sera":{
  "clip":"SeraSetsTheBow","duration":.56,"raise":Vector2(.075,.72),"easing":1.0,"pull":Vector2(.43,.88),
  "cant":-.25,"cant_in":Vector2(.06,.32),"cant_out":Vector2(.36,.76),
 },
 "ari":{
  "clip":"AriLowBowDraw","duration":.46,"raise":Vector2(.02,.73),"easing":1.0,"pull":Vector2(.32,.97),
  "cant":-.36,"cant_in":Vector2(.025,.24),"cant_out":Vector2(.32,.83),
 },
 "faye":{
  "clip":"FayeLiftsAndDraws","duration":.41,"raise":Vector2(.02,.65),"easing":.35,"pull":Vector2(.43,.98),
  "cant":.12,"cant_in":Vector2(.20,.43),"cant_out":Vector2(.45,.88),
 },
 "tovin":{
  "clip":"TovinSetsHisSight","duration":.52,"raise":Vector2(.06,.88),"easing":.60,"pull":Vector2(.16,.98),
  "cant":-.16,"cant_in":Vector2(.10,.38),"cant_out":Vector2(.44,.95),
 },
 "imperial_ranger":{
  "clip":"GalleryBowTakesAim","duration":.48,"raise":Vector2(.06,.62),"easing":1.0,"pull":Vector2(.38,.88),
  "cant":-.23,"cant_in":Vector2(.075,.25),"cant_out":Vector2(.34,.79),"camera":"ranged_preparation",
 },
}

const SERA_RECOIL="SeraTurnsTheBow"
const SERA_STAGGER="SeraBracesBehindTheBow"
const SERA_RECOIL_PEAK=.15
const SERA_RECOIL_END=.44
const SERA_STAGGER_PEAK=.23
const SERA_STAGGER_END=.65
const SERA_RECOIL_KEYS=[
 [0.0,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,0.0],
 [.053,Vector3(-.024,-.021,-.043),Vector3(-.095,.089,-.094),Vector3.ZERO,-.24],
 [SERA_RECOIL_PEAK,Vector3(-.054,-.068,-.085),Vector3(.14,.29,-.22),Vector3.ZERO,-.57],
 [.27,Vector3(-.034,-.034,-.052),Vector3(.19,.20,-.138),Vector3.ZERO,-.38],
 [SERA_RECOIL_END,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,0.0],
]
const SERA_STAGGER_KEYS=[
 [0.0,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,0.0],
 [.07,Vector3(-.045,-.035,-.062),Vector3(-.16,.20,-.134),Vector3.ZERO,-.38],
 [.15,Vector3(-.074,-.095,-.143),Vector3(.12,.39,-.287),Vector3.ZERO,-.81],
 [SERA_STAGGER_PEAK,Vector3(-.085,-.178,-.178),Vector3(.29,.54,-.34),Vector3.ZERO,-.99],
 [.37,Vector3(-.052,-.124,-.12),Vector3(.36,.31,-.241),Vector3.ZERO,-.72],
 [.52,Vector3(-.014,-.057,-.047),Vector3(.18,.09,-.11),Vector3.ZERO,-.30],
 [SERA_STAGGER_END,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,0.0],
]

var equipped=""
var finger_pad=Vector3(.015,.075,0)
var hand_draw=0.0
var follow_through=0.0
var cant=0.0
var lift=0.0
var finish=0.0
var draw=0.0:
 set(value):draw=value;update_string()
var critical_prepared=false
var holding=true
var projectile_spent=false
var arms: SkeletonModifier3D
var grip_rotations={}
var nock_progress=-1.0
var quiver: Node3D
var quiver_bone=-1
var stock: Array[Node3D]=[]
var next_arrow=0
var carried_arrow: Node3D

func _init():configure_equipment("bow","scout_bow")
func configure_equipment(kind: String,item: String) -> String:
 if kind!="bow":return "The Ranger study requires a bow"
 var painter=preload("res://scripts/fighters.gd").new();item=painter.EquipmentVisuals.resolve(kind,item)
 if equipped!=item:
  for child in get_children():remove_child(child);child.free()
  var weapon=painter.EquipmentVisuals.build(painter,self,kind,item);weapon.position=Vector3.ZERO;weapon.rotation=Vector3(PI/2,0,0)
  equipped=item
 var look=painter.EquipmentVisuals.profiles[item]
 get_node("Weapon/BowGrip").scale=Vector3(handle_radius/(look.thickness*1.4),1,handle_radius/(look.thickness*1.4))
 if equipped!="longbow":
  for index in [5,6]:get_node("Weapon/BowLimb"+str(index)).scale=Vector3(handle_radius/look.thickness,1,handle_radius/look.thickness)
 var anchor=get_parent() as BoneAttachment3D
 if anchor!=null and arms==null:
  arms=preload("res://scripts/bow_hold.gd").new();arms.name="BowArms";anchor.get_parent().add_child(arms);arms.setup(anchor.get_parent(),self)
 if arms!=null:arms.fit_prop(anchor,get_node("Weapon"))
 update_string()
 return ""
func draw_length() -> float:return .36 if critical_prepared else .30

func fit_quiver(rig: Skeleton3D):
 quiver_bone=rig.find_bone("pelvis")
 var anchor=BoneAttachment3D.new();anchor.name="ArrowBelt";anchor.bone_idx=quiver_bone;rig.add_child(anchor)
 var painter=preload("res://scripts/fighters.gd").new()
 quiver=Quiver.build(painter,anchor,Color("594036"),Color("b7894d"),false)
 quiver.transform=Transform3D(Basis.from_euler(Vector3(-.26,0,-.22)),Vector3(.255,-.12,-.16))
 var binding=quiver.get_node("QuiverRim").duplicate()
 binding.name="LowerBinding";binding.position.y=-.31;binding.scale=Vector3(.88,.88,.88)
 quiver.add_child(binding)
 for pair in [[Vector3(.138,.035,-.014),Vector3(-.050,.13,.046)],
  [Vector3(.114,.046,-.153),Vector3(-.038,.091,-.050)]]:
  var attached: Vector3=quiver.transform*pair[1]
  var belt: Vector3=pair[0]
  var sling=painter.geo.block(anchor,(belt+attached)*.5,Vector3(.055,belt.distance_to(attached)+.037,.017),Color("735439"))
  sling.name="QuiverSling";sling.quaternion=Quaternion(Vector3.UP,belt.direction_to(attached))
  painter.geo.block(anchor,attached+Vector3(.004,.001,.002),Vector3(.023,.023,.020),Color("b7894d"))
 for offset in [Vector2(-.023,-.025),Vector2(.022,.003),Vector2(-.020,.027),Vector2(.029,-.025)]:
  var spare=Node3D.new();spare.name="SpareArrow";quiver.add_child(spare,true)
  spare.transform=Transform3D(Basis(Vector3.RIGHT,-PI*.5),Vector3(offset.x,.203,offset.y))
  Projectile.physical_geometry(spare,"bow")
  stock.append(spare)
 carried_arrow=Node3D.new();carried_arrow.name="CarriedArrow";rig.add_child(carried_arrow)
 Projectile.physical_geometry(carried_arrow,"bow")
 carried_arrow.hide()

func refill_quiver():
 for spare in stock:spare.show()
 next_arrow=0
 nock_progress=-1.0
 carried_arrow.hide()

func can_nock() -> bool:return projectile_spent and next_arrow<stock.size()

func loading_arrow(rig: Skeleton3D,weapon_pose: Transform3D) -> Transform3D:
 var stored=rig.get_bone_global_pose(quiver_bone)*quiver.transform*stock[next_arrow].transform
 var seated=weapon_pose*get_node("Weapon/NockedArrow").transform
 var t=nock_progress
 if t<=CLEAR_QUIVER:
  var lifted=smoothstep(PICK_UP,CLEAR_QUIVER,t)
  stored.origin+=stored.basis.z*.48*lifted
  return stored
 var slide=smoothstep(CLEAR_QUIVER,SEAT_ARROW,t)
 var held=stored.basis.get_rotation_quaternion().slerp(seated.basis.get_rotation_quaternion(),slide)
 var from_tail=stored*ARROW_TAIL+stored.basis.z*.48
 var tail=from_tail.lerp(seated*ARROW_TAIL,slide)
 tail+=Vector3(.14,.07,.08)*sin(PI*slide)
 return Transform3D(Basis(held),tail-Basis(held)*ARROW_TAIL)

func update_string():
 if not has_node("Weapon/NockedArrow"):return
 var weapon=get_node("Weapon");var nock=Vector3(0,0,.22+draw_length()*draw)
 weapon.get_node("NockedArrow").position=nock-Vector3(0,0,preload("res://scripts/combat_projectile.gd").ARROW_LENGTH*.5)
 var tips=WatchtowerStave.set_draw(weapon,draw)
 for i in range(2):
  var segment=weapon.get_node("BowStringTop" if i==0 else "BowStringBottom")
  var tip=Vector3(0,tips.x if i==0 else -tips.x,tips.y)
  var thread=tip-nock
  # The string stays in the YZ plane, even at very small draw distances.
  segment.position=(nock+tip)*.5
  segment.quaternion=Quaternion(Vector3.RIGHT,atan2(thread.z,thread.y))
  segment.scale=Vector3(1,thread.length(),1)
func configure_animations(player: AnimationPlayer) -> String:
 var result=preload("res://scripts/authored_hand_pose.gd").configure(player,get_parent().get_parent(),.2,.1,grip_rotations)
 if not result.error.is_empty():return result.error
 grip_rotations=result.rotations
 var rig=get_parent().get_parent();var original=[]
 for bone in range(rig.get_bone_count()):original.append([rig.get_bone_pose_position(bone),rig.get_bone_pose_rotation(bone),rig.get_bone_pose_scale(bone)])
 player.play("Sword_Idle");player.seek(0,true,true);player.pause();rig.force_update_all_bone_transforms()
 var mirror=Basis.from_scale(Vector3(-1,1,1));var hand=rig.get_bone_global_pose(rig.find_bone("hand_r"));var left_rotations={}
 for digit in ["thumb","index","middle","ring","pinky"]:
  var parent_basis=Basis.IDENTITY
  for part in ["01","02","03"]:
   var bone=rig.find_bone(digit+"_"+part+"_r");var left_bone=rig.find_bone(digit+"_"+part+"_l")
   var relative=(hand.affine_inverse()*rig.get_bone_global_pose(bone)).basis
   var desired=mirror*relative*mirror
   var local=(parent_basis.inverse()*desired).get_rotation_quaternion().normalized();parent_basis=desired
   left_rotations[digit+"_"+part+"_l"]=local
   rig.set_bone_pose_rotation(left_bone,local)
 rig.force_update_all_bone_transforms()
 var left_hand=rig.get_bone_global_pose(rig.find_bone("hand_l"))
 finger_pad=Vector3.ZERO
 for name_value in ["index_04_leaf_l","middle_04_leaf_l"]:finger_pad+=left_hand.affine_inverse()*rig.get_bone_global_pose(rig.find_bone(name_value)).origin*.5
 for bone in range(rig.get_bone_count()):rig.set_bone_pose_position(bone,original[bone][0]);rig.set_bone_pose_rotation(bone,original[bone][1]);rig.set_bone_pose_scale(bone,original[bone][2])
 player.stop()
 var library=player.get_animation_library("")
 for setup in [["BowIdle",0,0,0,0],["BowDraw",0,1,0,1],["BowRelease",1,1,1,0],["BowRecover",1,0,0,0]]:
  var animation=player.get_animation("Idle").duplicate(true)
  if setup[0]!="BowIdle":animation.length=1
  for pair in [["lift",setup[1],setup[2]],["draw",setup[3],setup[4]],["hand_draw",1 if setup[0]=="BowRecover" else setup[3],1 if setup[0]=="BowRelease" else setup[4]]]:
   var track=animation.add_track(Animation.TYPE_VALUE);animation.track_set_path(track,NodePath("Armature/Skeleton3D/WeaponHand/Bow:"+pair[0]));animation.track_insert_key(track,0,float(pair[1]));animation.track_insert_key(track,1,float(pair[2]))
  for track in range(animation.get_track_count()-1,-1,-1):
   var path=animation.track_get_path(track)
   if animation.track_get_type(track)==Animation.TYPE_ROTATION_3D and path.get_subname_count()==1 and left_rotations.has(str(path.get_subname(0))):animation.remove_track(track)
  for name_value in left_rotations:
   var track=animation.add_track(Animation.TYPE_ROTATION_3D);animation.track_set_path(track,NodePath("Armature/Skeleton3D:"+name_value));var rest=rig.get_bone_rest(rig.find_bone(name_value)).basis.get_rotation_quaternion()
   animation.track_insert_key(track,0,left_rotations[name_value] if setup[0]=="BowRelease" else rest)
   animation.track_insert_key(track,1,left_rotations[name_value] if setup[0]=="BowDraw" else rest)
  if library.has_animation(setup[0]):library.remove_animation(setup[0])
  library.add_animation(setup[0],animation)
 var finishing=player.get_animation("Idle").duplicate(true);finishing.length=.2
 var finish_track=finishing.add_track(Animation.TYPE_VALUE);finishing.track_set_path(finish_track,NodePath("Armature/Skeleton3D/WeaponHand/Bow:finish"));finishing.track_set_interpolation_type(finish_track,Animation.INTERPOLATION_CUBIC)
 for pair in [[0,0],[.06,.4],[.12,1],[.20,0]]:finishing.track_insert_key(finish_track,pair[0],float(pair[1]))
 if library.has_animation("BowFinish"):library.remove_animation("BowFinish")
 library.add_animation("BowFinish",finishing)
 return ""
func additional_poses() -> Dictionary:
 return {"victory_flourish":{"clip":"BowFinish","from":0.0,"to":.2},"critical_windup":{"clip":"BowDraw","from":0.0,"to":1.0},"critical_strike":{"clip":"BowRelease","from":0.0,"to":1.0}}

func install_preparation(player: AnimationPlayer,poses: Dictionary,id: String) -> String:
 if not player.has_animation("BowDraw"):return "The bow preparation for "+id+" needs the ordinary draw."
 var profile=PREPARATIONS[id]
 var draw_clip=player.get_animation("BowDraw").duplicate(true)
 var tracks={}
 for name_value in ["lift","draw","hand_draw","cant"]:
  var path=NodePath("Armature/Skeleton3D/WeaponHand/Bow:"+name_value)
  var track=draw_clip.find_track(path,Animation.TYPE_VALUE)
  if track<0:
   track=draw_clip.add_track(Animation.TYPE_VALUE)
   draw_clip.track_set_path(track,path)
  for index in range(draw_clip.track_get_key_count(track)-1,-1,-1):draw_clip.track_remove_key(track,index)
  tracks[name_value]=track
 for frame in range(61):
  var t=float(frame)/60.0
  var raised=lerpf(t,smoothstep(profile.raise.x,profile.raise.y,t),profile.easing)
  var pulled=smoothstep(profile.pull.x,profile.pull.y,t)
  var tilt=profile.cant*smoothstep(profile.cant_in.x,profile.cant_in.y,t)*(1.0-smoothstep(profile.cant_out.x,profile.cant_out.y,t))
  draw_clip.track_insert_key(tracks.lift,t,raised)
  draw_clip.track_insert_key(tracks.draw,t,pulled)
  draw_clip.track_insert_key(tracks.hand_draw,t,pulled)
  draw_clip.track_insert_key(tracks.cant,t,tilt)
 if player.get_animation_library("").add_animation(profile.clip,draw_clip)!=OK:return "Could not install the bow preparation for "+id+"."
 poses.windup={"clip":profile.clip,"from":0.0,"to":1.0,"duration":profile.duration}
 if profile.has("camera"):poses.windup.camera=profile.camera
 return ""

func install_sera_recoil(player: AnimationPlayer,rig: Skeleton3D,poses: Dictionary) -> String:
 var source=player.get_animation("BowDraw")
 var pelvis=rig.find_bone("pelvis")
 var chest=rig.find_bone("spine_02")
 var legs=[Recovery.LEFT.map(rig.find_bone),Recovery.RIGHT.map(rig.find_bone)]
 if source==null or [pelvis,chest].has(-1) or legs.any(func(leg):return leg.has(-1)):
  return "Sera’s bow reactions need the fitted Ranger rig."
 var library=player.get_animation_library("")
 var ordinary=RangerMotion.bake(source,rig,pelvis,chest,legs,SERA_RECOIL_KEYS,0.0,SERA_RECOIL)
 var critical=RangerMotion.bake(source,rig,pelvis,chest,legs,SERA_STAGGER_KEYS,0.0,SERA_STAGGER)
 if library.add_animation(SERA_RECOIL,ordinary)!=OK or library.add_animation(SERA_STAGGER,critical)!=OK:
  return "Could not install Sera’s bow reactions."
 poses.braced_hit={"clip":SERA_RECOIL,"from":0.0,"to":SERA_RECOIL_PEAK,"duration":SERA_RECOIL_PEAK}
 poses.hit_recover={"clip":SERA_RECOIL,"from":SERA_RECOIL_PEAK,"to":SERA_RECOIL_END,"duration":SERA_RECOIL_END-SERA_RECOIL_PEAK}
 poses.critical_stagger={"clip":SERA_STAGGER,"from":0.0,"to":SERA_STAGGER_PEAK,"duration":SERA_STAGGER_PEAK,"camera":"bow_recoil"}
 poses.critical_hit_recover={"clip":SERA_STAGGER,"from":SERA_STAGGER_PEAK,"to":SERA_STAGGER_END,"duration":SERA_STAGGER_END-SERA_STAGGER_PEAK}
 return ""

func animation_pose(key: String) -> String:return "critical_strike" if key=="strike" and critical_prepared else key

func combat_pose(key: String):
 if key=="nock" and next_arrow<stock.size():
  nock_progress=0.0
  get_node("Weapon/NockedArrow").hide()
  return
 if nock_progress>=0.0:
  stock[next_arrow].show()
  carried_arrow.hide()
  nock_progress=-1.0
 if key=="critical_windup":critical_prepared=true
 elif key not in ["strike","recover"]:critical_prepared=false
 if key!="victory_flourish":finish=0
 # During recoil and victory, keep the bow in hand and the arrow out of sight.
 if key in ["victory_flourish","victory","braced_hit","hit_recover","critical_stagger","critical_hit_recover"]:projectile_spent=true
 holding=key not in ["down","hit","critical_hit","evade","evade_recover"]
 if key not in ["windup","critical_windup","strike","recover"]:draw=0;lift=0;hand_draw=0;follow_through=0;cant=0
 if key in ["windup","critical_windup"] or (quiver==null and key in ["idle","advance"]):projectile_spent=false
 get_node("Weapon/NockedArrow").visible=holding and not projectile_spent

func aim_at(point: Vector3):
 if arms!=null and point.is_finite():arms.aim_point=point;arms.has_aim=true

func clear_aim():
 if arms!=null:arms.has_aim=false

func release_projectile():
 projectile_spent=true;get_node("Weapon/NockedArrow").hide()

func pose_finished(key: String):
 if key=="strike":release_projectile()
 if key=="nock" and nock_progress>=0.0:
  stock[next_arrow].hide();next_arrow+=1
  carried_arrow.hide();nock_progress=-1.0
  projectile_spent=false
  get_node("Weapon/NockedArrow").show()
