extends Node
## Continuous low three-quarter shots stay on one side of the combat axis.

const MIN_SHOT_ASPECT = 1.4
const MELEE_RADIUS = 4.78
const ARCHERY_SPACING=3.65
const ENTRANCE_SECONDS=.36
const PAIR_SAFE_WIDTH=.92
const SHORT_MELEE=["sword","axe"]
const POLEARMS=["lance","javelin"]
const ArdenMotion=preload("res://scripts/arden_sword_motion.gd")
const SableMotion=preload("res://scripts/sable_knight_motion.gd")
const JoryMotion=preload("res://scripts/jory_rider_motion.gd")
const ImportedRider=preload("res://scripts/imported_rider.gd")
const Spell=preload("res://scripts/combat_spell.gd")

static func archery_spacing(tiles: int) -> float:
 return ARCHERY_SPACING+.82*clampf(tiles-2,0,2)

static func archery_flight_time(tiles: int,standard_time: float) -> float:
 return standard_time*archery_spacing(tiles)/ARCHERY_SPACING

var camera: Camera3D
var anchor=Vector3.ZERO
var focus=Vector3.ZERO
var lens=48.0
var shake_offset=Vector2.ZERO
var movement: Tween
var impact_motion: Tween
var subjects=[]
var close_melee_pair=false
var mixed_melee_pair=false
var adjacent_sword_and_caster=false
var studied_swords: Array[Node3D]=[]
var lance_rider: Node3D
var mounted_melee_pair=false
var mounted_duel=false
var keep_lance_pair=false
var company_models=false
var archers_in_scene=false
var keep_ranged_pair=false
var mounted_pair=false
var staff_exchange=false
var support_active=false
var guard_active=false
var crossing_active=false
var subject_coverage=Vector2.ONE

func configure(value: Camera3D,actors: Array=[],is_staff_exchange=false,adjacent_on_map=false):
 staff_exchange=is_staff_exchange
 subject_coverage=Vector2.ONE
 subjects=actors.duplicate()
 var kinds=subjects.map(func(actor):return actor.get("kind") if is_instance_valid(actor) else "")
 close_melee_pair=not kinds.is_empty() and kinds.all(func(kind):return kind in SHORT_MELEE)
 mixed_melee_pair=kinds.size()==2 and kinds.any(func(kind):return kind in SHORT_MELEE) and kinds.any(func(kind):return kind in POLEARMS)
 studied_swords.clear()
 lance_rider=null;keep_lance_pair=false
 mounted_melee_pair=false
 var adjacent_pair=adjacent_on_map and not staff_exchange and kinds.size()==2
 var mounted_melee=adjacent_pair and kinds.all(func(kind):return kind in SHORT_MELEE or kind in POLEARMS or kind=="bow")
 var mounted_caster=adjacent_pair and ("magic" in kinds or "staff" in kinds)
 var mounted_count=0
 company_models=false
 archers_in_scene=false;keep_ranged_pair=false
 for actor in subjects:
  if is_instance_valid(actor) and actor.get("kind")=="bow":archers_in_scene=true
  var model=actor.get("model") if is_instance_valid(actor) else null
  if model is Node3D and model.get_meta("passing_cut",false):studied_swords.append(actor)
  if model is Node3D and model.has_meta("company_art"):company_models=true
  if actor is ImportedRider:
   mounted_count+=1
   if (mounted_melee or mounted_caster) and actor.kind=="lance" and model is Node3D and model.has_meta("company_art"):lance_rider=actor
 mounted_melee_pair=mounted_melee and is_instance_valid(lance_rider)
 mounted_duel=mounted_melee_pair and mounted_count==2
 if mounted_melee and not mounted_melee_pair:lance_rider=null
 adjacent_sword_and_caster=adjacent_on_map and not studied_swords.is_empty() and kinds.size()==2 and ("magic" in kinds or "staff" in kinds)
 camera=value;anchor=camera.position;focus=camera.position-camera.basis.z;lens=camera.fov
 camera.projection=Camera3D.PROJECTION_PERSPECTIVE;camera.h_offset=0;camera.v_offset=0

static func frame_pair(attacker: Vector3,defender: Vector3,phase: String,ranged: bool,mounted=false,weapon="",close_melee=false) -> Dictionary:
 var midpoint=(attacker+defender)*.5
 var height=2.90 if mounted else 2.08
 var separation=attacker.distance_to(defender)
 # Leave room for the raised weapon during anticipation, then close on contact.
 var infantry_radius=MELEE_RADIUS if close_melee and not ranged and phase!="windup" else 5.4
 var distance=maxf(7.35 if mounted else infantry_radius,separation*1.25)
 var aim=midpoint+Vector3(0,height,0)
 var fov=48.0
 if phase=="finish":
  var direction=signf(defender.x-attacker.x)
  aim=attacker+Vector3(0,(1.45 if mounted else 1.05)+(.5 if weapon=="lance" else 0.0),0)
  return {"anchor":aim+Vector3(direction*1.8,.65,5.8 if mounted else 4.8),"focus":aim,"lens":46.0}
 if phase=="windup":
  aim=aim.lerp(attacker+Vector3(0,height,0),.10)
  distance*=.99
 elif phase=="impact":
  aim=aim.lerp(defender+Vector3(0,height,0),.08)
  distance*=.98
 aim.y=midpoint.y+height*.5-distance*tan(deg_to_rad(fov*.5))*.18
 return {"anchor":aim+Vector3(sin(.57)*distance,.85,cos(.57)*distance),"focus":aim,"lens":fov}

func follows_studied_duel(ranged: bool,mounted: bool) -> bool:
 if ranged or mounted:return false
 return adjacent_sword_and_caster or (close_melee_pair and (company_models or not studied_swords.is_empty()))

static func recurve_pair_start(events: Array,archer: Dictionary,target: Dictionary) -> int:
 if events.is_empty() or archer.get("item","")!="recurve":return -1
 var forecast=events[0].get("exchange_forecast",{}).get(archer.id,{})
 var start=int(events[0].get("first_draw",false))
 if forecast.get("opening_hits",1)!=2 or start+1>=events.size():return -1
 for index in [start,start+1]:
  var strike=events[index]
  if strike.actor!=archer.id or strike.target!=target.id or strike.crit or strike.has("guard_id") or strike.has("long_sight"):
   return -1
 return start

func follows_lance_pair(phase: String,ranged: bool,mounted: bool,weapon: String) -> bool:
 if not mounted or not is_instance_valid(lance_rider):return false
 if mounted_melee_pair:return not ranged and phase in ["wide","approach","windup","release","impact"]
 if phase=="wide":return true
 if phase not in ["approach","windup","release","impact"]:return false
 return weapon=="magic" if ranged else weapon=="lance"

static func lance_pair_frame(attacker: Vector3,defender: Vector3,phase: String,rider_attacks: bool,both_mounted=false) -> Dictionary:
 var direction=1.0 if defender.x>=attacker.x else -1.0
 var center=.41 if rider_attacks else .43
 var angle=.43 if rider_attacks else .34
 var radius=6.68
 match phase:
  "approach":center=.40;angle=.53;radius=6.25
  "windup":center=.37;angle=.53 if rider_attacks else .43;radius=6.02
  "release":center=.51;angle=.37 if rider_attacks else .28;radius=5.93
  "impact":center=.56;angle=.29 if rider_attacks else .23;radius=6.01
 if both_mounted:
  radius+=.52
  angle*=.85
 radius=maxf(radius,attacker.distance_to(defender)*1.32)
 var aim=attacker.lerp(defender,center)+Vector3.UP*(1.39 if both_mounted else 1.22)
 return {"anchor":aim+Vector3(direction*sin(angle)*radius,.61,cos(angle)*radius),"focus":aim,"lens":45.0}

static func studied_frame(attacker: Vector3,defender: Vector3,phase: String,polearm=false) -> Dictionary:
 # Stay on the same side of the line when the scout takes his turn. Moving
 # along the line instead gives each fighter a readable three-quarter face.
 var direction=1.0 if defender.x>=attacker.x else -1.0
 var midpoint=(attacker+defender)*.5
 var aim=midpoint+Vector3(0,.94,0)
 var angle=.29
 var radius=maxf(4.66,attacker.distance_to(defender)*1.30)
 var elevation=.56
 var fov=43.0
 match phase:
  "approach":
   aim=aim.lerp(attacker+Vector3(0,.94,0),.20)
   angle=.37;radius=4.42;elevation=.54
  "windup":
   aim=aim.lerp(attacker+Vector3(0,1.04,0),.45);aim.y=1.02
   angle=.45;radius=4.04;elevation=.41;fov=42.0
  "release":
   aim=aim.lerp(defender+Vector3(0,1.04,0),.08)
   angle=.31;radius=3.86;elevation=.44
  "impact":
   aim=aim.lerp(defender+Vector3(0,.95,0),.21)
   angle=.25;radius=3.83;elevation=.46
 if polearm:
  radius+=.46 if phase=="windup" else .24
  radius=maxf(radius,attacker.distance_to(defender)*1.36)
  aim.y+=.075
  elevation+=.19
 var anchor=aim+Vector3(direction*sin(angle)*radius,elevation,cos(angle)*radius)
 return {"anchor":anchor,"focus":aim,"lens":fov}

func frame_for(attacker: Vector3,defender: Vector3,phase: String,ranged: bool,mounted=false,weapon="",critical=false) -> Dictionary:
 if guard_active:return guard_frame(attacker,defender,phase,mounted)
 if support_active:return support_frame(attacker,defender,phase,mounted)
 if phase in ["charge_approach","charge_windup","charge_impact"]:
  return charge_frame(attacker,defender,phase)
 if phase in ["lance_guard","lance_contact"]:
  return studied_frame(attacker,defender,"windup" if phase=="lance_guard" else "impact",true)
 if phase=="slip_guard":
  var direction=1.0 if defender.x>=attacker.x else -1.0
  var aim=attacker.lerp(defender,.34)+Vector3.UP*.92
  var distance=maxf(4.85,attacker.distance_to(defender)*1.34)
  return {"anchor":aim+Vector3(-direction*1.56,.64,distance),"focus":aim,"lens":44.0}
 if phase=="lunge":
  var aim=(attacker+defender)*.5+Vector3.UP*(1.18 if mounted else .90)
  var radius=maxf(6.10 if mounted else 4.65,attacker.distance_to(defender)*1.35)
  return {"anchor":aim+Vector3(signf(defender.x-attacker.x)*radius*.21,1.38 if mounted else 1.20,radius),"focus":aim,"lens":44.0}
 if phase=="drive_back":
  var aim=attacker.lerp(defender,.55)+Vector3.UP*(1.24 if mounted else .94)
  var radius=maxf(5.85 if mounted else 4.45,attacker.distance_to(defender)*1.45)
  return {"anchor":aim+Vector3(signf(defender.x-attacker.x)*radius*.16,.94 if mounted else .74,radius),"focus":aim,"lens":45.0}
 if staff_exchange and phase=="gesture":return staff_detail(attacker,defender,false)
 if staff_exchange or phase in ["invoke","blessing"]:
  return staff_frame(attacker,defender,phase,mounted)
 if weapon==Spell.LAMPLIGHT and phase in ["windup","release","impact"]:
  var direction=signf(defender.x-attacker.x)
  if critical and phase=="windup" and not mounted:
   var focus_point=attacker+Vector3(direction*.12,1.40,0)
   return {"anchor":focus_point+Vector3(direction*1.62,.41,3.74),"focus":focus_point,"lens":48.0}
  var aim=attacker.lerp(defender,.27 if phase=="windup" else .47 if phase=="release" else .63)
  aim.y+=1.14 if mounted else .99
  var radius=maxf(6.7 if mounted else 5.35,attacker.distance_to(defender)*1.28)
  var angle=.48 if phase=="windup" else .25 if phase=="release" else .18
  return {"anchor":aim+Vector3(direction*sin(angle)*radius,.61,cos(angle)*radius),"focus":aim,"lens":46.0}
 if phase=="seated_finish":
  var direction=signf(defender.x-attacker.x)
  var aim=attacker+Vector3(direction*.12,1.53,0)
  return {"anchor":aim+Vector3(direction*1.75,.56,5.28),"focus":aim,"lens":47.0}
 if phase=="bow_finish":
  var direction=signf(defender.x-attacker.x)
  var aim=attacker+Vector3(direction*.08,1.01,0)
  return {"anchor":aim+Vector3(direction*1.77,.48,3.65),"focus":aim,"lens":43.5}
 if phase=="shield_finish":
  var direction=signf(defender.x-attacker.x)
  var aim=attacker+Vector3(direction*.12,1.28,0)
  return {"anchor":aim+Vector3(direction*1.85,.43,4.12),"focus":aim,"lens":44.0}
 if phase=="sword_signal":
  var direction=signf(defender.x-attacker.x)
  var aim=attacker+Vector3(direction*.05,1.06,0)
  return {"anchor":aim+Vector3(direction*1.79,.45,3.97),"focus":aim,"lens":43.0}
 if phase=="defender_detail":
  var direction=signf(defender.x-attacker.x)
  var aim=attacker.lerp(defender,.66)+Vector3.UP*1.02
  var distance=maxf(3.95,attacker.distance_to(defender)*1.64)
  return {"anchor":aim+Vector3(-direction*.32*distance,.51,.95*distance),"focus":aim,"lens":44.0}
 if phase=="defender_pivot":
  var direction=signf(defender.x-attacker.x)
  var aim=attacker.lerp(defender,.57)+Vector3.UP*.88
  var distance=maxf(4.55,attacker.distance_to(defender)*1.80)
  return {"anchor":aim+Vector3(-direction*.70*distance,1.24,.78*distance),"focus":aim,"lens":44.0}
 if phase=="warden_recoil":
  var direction=signf(defender.x-attacker.x)
  var aim=defender+Vector3(direction*.16,1.06,0)
  return {"anchor":aim+Vector3(-direction*1.28,.44,3.86),"focus":aim,"lens":43.0}
 if phase=="shield_recoil":
  var direction=signf(defender.x-attacker.x)
  var aim=defender+Vector3(direction*.11,.93,0)
  return {"anchor":aim+Vector3(-direction*1.98,.51,4.20),"focus":aim,"lens":43.5}
 if phase=="sword_recoil":
  var direction=signf(defender.x-attacker.x)
  var aim=defender+Vector3(direction*.22,1.01,0)
  return {"anchor":aim+Vector3(-direction*1.18,.52,4.28),"focus":aim,"lens":42.5}
 if phase=="mounted_recoil":
  var direction=signf(defender.x-attacker.x)
  var aim=defender+Vector3(direction*.11,1.38,0)
  return {"anchor":aim+Vector3(-direction*2.28,.63,5.44),"focus":aim,"lens":44.0}
 if phase=="bow_recoil":
  var direction=signf(defender.x-attacker.x)
  var aim=defender+Vector3(direction*.17,.88,0)
  return {"anchor":aim+Vector3(-direction*1.48,.39,4.12),"focus":aim,"lens":42.0}
 if phase=="bow_impact":
  var direction=signf(defender.x-attacker.x)
  var aim=defender+Vector3(-direction*.21,1.35 if mounted else .97,0)
  return {"anchor":aim+Vector3(-direction*(2.10 if mounted else 1.58),.57 if mounted else .44,5.38 if mounted else 4.16),"focus":aim,"lens":43.0}
 if phase=="bow_nock":
  var direction=signf(defender.x-attacker.x)
  var aim=attacker+Vector3(-direction*.12,1.01,0)
  return {"anchor":aim+Vector3(-direction*2.04,.45,3.42),"focus":aim,"lens":42.0}
 if phase=="bow_long_sight":
  var direction=signf(defender.x-attacker.x)
  var aim=attacker+Vector3(direction*.28,1.26,0)
  return {"anchor":aim+Vector3(direction*1.37,.35,3.42),"focus":aim,"lens":41.0}
 if phase=="bow_pinning":
  var direction=signf(defender.x-attacker.x)
  var aim=attacker+Vector3(direction*.31,1.07,0)
  return {"anchor":aim+Vector3(direction*1.42,.29,3.52),"focus":aim,"lens":43.0}
 if not ranged and not mounted and phase in ["windup","release","impact"] and arden_thrust_at(attacker):
  var direction=1.0 if defender.x>=attacker.x else -1.0
  var aim=attacker.lerp(defender,.32 if phase=="windup" else .56)+Vector3.UP*.97
  var offset=1.35 if phase=="windup" else .78
  return {"anchor":aim+Vector3(direction*offset,.40,4.35),"focus":aim,"lens":42.5}
 if critical and phase=="windup" and not ranged and not mounted and arden_critical_at(attacker):
  var aim=attacker.lerp(defender,.30)+Vector3.UP*1.18
  var direction=1.0 if defender.x>=attacker.x else -1.0
  return {"anchor":aim+Vector3(direction*1.78,.61,3.80),"focus":aim,"lens":44.0}
 if critical and phase=="windup" and not ranged and not mounted and sable_critical_at(attacker):
  var aim=attacker.lerp(defender,.20)+Vector3.UP*1.01
  var direction=1.0 if defender.x>=attacker.x else -1.0
  return {"anchor":aim+Vector3(-direction*1.74,.47,3.68),"focus":aim,"lens":43.0}
 if critical and phase=="windup" and not ranged and jory_critical_at(attacker):
  var aim=attacker.lerp(defender,.18)+Vector3.UP*1.29
  var direction=1.0 if defender.x>=attacker.x else -1.0
  return {"anchor":aim+Vector3(direction*2.10,.47,4.68),"focus":aim,"lens":43.0}
 if follows_lance_pair(phase,ranged,mounted,weapon):
  var rider_attacks=weapon=="lance" or (phase=="wide" and lance_rider.position.is_equal_approx(attacker))
  if mounted_melee_pair:rider_attacks=mounted_duel or not lance_rider.position.is_equal_approx(defender)
  var frame=lance_pair_frame(attacker,defender,phase,rider_attacks,mounted_duel)
  if mounted_melee_pair and critical and phase=="windup":frame.anchor=frame.focus+(frame.anchor-frame.focus)*1.14
  return frame
 if adjacent_sword_and_caster and phase=="wide" and not mounted:
  return studied_frame(attacker,defender,phase)
 if follows_studied_duel(ranged,mounted) and phase!="finish":
  var frame=studied_frame(attacker,defender,phase)
  if phase=="windup" and weapon=="sword" and not crossing_active and lyra_sword_at(attacker):
   var direction=signf(defender.x-attacker.x)
   var offset: Vector3=frame.anchor-frame.focus
   # See her turn into the raised sword, then open to the usual angle for contact.
   frame.anchor=frame.focus+offset.rotated(Vector3.UP,direction*.19)+Vector3.UP*.07
   frame.lens=43.5
  return frame
 if company_models and mixed_melee_pair and not ranged and not mounted and phase!="finish":
  return studied_frame(attacker,defender,phase,true)
 if ranged and weapon=="lance" and phase in ["windup","release","impact"]:
  var thrower=company_fighter_at(attacker,"recruit_sable","lance")
  if thrower!=null and thrower.get("poses").get("throw",{}).get("clip","")==SableMotion.THROW:
   if critical and phase=="windup":
    var direction=1.0 if defender.x>=attacker.x else -1.0
    var aim=attacker.lerp(defender,.21)+Vector3.UP*1.04
    return {"anchor":aim+Vector3(-direction*2.34,.41,4.39),"focus":aim,"lens":43.0}
   return shield_throw_frame(attacker,defender,phase,mounted)
  thrower=company_fighter_at(attacker,"recruit_jory","lance")
  if thrower!=null and thrower.get("poses").get("throw",{}).get("clip","")==JoryMotion.THROW:
   if critical and phase=="windup" and jory_critical_thrower_at(attacker)!=null:
    var direction=1.0 if defender.x>=attacker.x else -1.0
    var aim=attacker.lerp(defender,.14)+Vector3.UP*1.43
    return {"anchor":aim+Vector3(direction*2.14,.56,5.05),"focus":aim,"lens":43.0}
   return mounted_throw_frame(attacker,defender,phase)
 var frame=frame_pair(attacker,defender,phase,ranged,mounted,weapon,close_melee_pair);var padding=1.0
 for subject in subjects:
  if is_instance_valid(subject) and subject.has_method("camera_padding_for"):padding=maxf(padding,subject.camera_padding_for(phase))
 frame.anchor=frame.focus+(frame.anchor-frame.focus)*padding
 var bow_entry=ranged and phase=="wide" and archers_in_scene and subjects.any(func(subject):
  return is_instance_valid(subject) and subject.visible and subject.get("kind")=="bow" and subject.position.is_equal_approx(attacker))
 if (weapon=="bow" and phase in ["windup","release","bow_flight","impact"]) or bow_entry:
  var sighted_archer=company_fighter_at(attacker,"recruit_tem","bow")!=null
  var archer_on_left=defender.x>=attacker.x
  var along=1.0 if archer_on_left else -1.0
  var lane=attacker.distance_to(defender)
  var radius=maxf(6.65 if mounted else 5.95,lane*(1.17 if phase!="impact" else 1.12))
  # Begin on the archer's side, then open the lane as the arrow leaves.
  var center=.61
  var angle=.22
  match phase:
   "wide":center=.42;angle=-.44
   "windup":center=.32;angle=-.56
   "release":center=.51;angle=-.16
   "bow_flight":center=.62;angle=-.19
  if sighted_archer:
   if critical and phase=="windup":
    var detail=attacker+Vector3(along*.13,.98,0)
    return {"anchor":detail+Vector3(along*1.83,.45,3.27),"focus":detail,"lens":42.0}
   match phase:
    "wide":center=.43;angle=-.64
    "windup":center=.34;angle=-.79
    "release":center=.50;angle=-.38
    "bow_flight":center=.60;angle=-.26
    "impact":center=.61;angle=-.18
  var aim=attacker.lerp(defender,center)+Vector3.UP*(1.19 if mounted else .93)
  return {"anchor":aim+Vector3(along*sin(angle)*radius,.68,cos(angle)*radius),"focus":aim,"lens":45.0}
 if company_models and phase in ["windup","release","impact"]:
  # Follow the preparation and release while keeping the full travel lane in frame.
  # The longer the exchange, the less room there is to push toward the actors.
  var separation=attacker.distance_to(defender)
  var room=1.0-smoothstep(2.0,4.5,separation)
  var emphasis=.08 if phase=="windup" else -.07
  if mounted:emphasis*=.60
  var shift=(attacker-defender)*emphasis
  if not mounted:shift.y=.09 if ranged else .14
  var distance_scale=1.0 if mounted else 1.0-lerpf(.045,.10,room)
  frame.anchor=frame.focus+(frame.anchor-frame.focus)*distance_scale+shift
  frame.focus+=shift
 return frame

func company_fighter_at(point: Vector3,id: String,kind: String) -> Node3D:
 for subject in subjects:
  if not is_instance_valid(subject) or not subject.visible or not subject.position.is_equal_approx(point):continue
  var model=subject.get("model")
  if model is Node3D and model.get_meta("company_art","")==id and subject.get("kind")==kind:return subject
 return null

func lyra_sword_at(point: Vector3) -> bool:
 for sword in studied_swords:
  if not is_instance_valid(sword) or not sword.visible or not sword.position.is_equal_approx(point):continue
  var model=sword.get("model")
  if is_instance_valid(model) and model.get_meta("company_art",model.get_meta("character_identity","")) in ["lyra","lyra_promotion"]:return true
 return false

func arden_critical_at(point: Vector3) -> bool:
 var fighter=company_fighter_at(point,"recruit_arden","sword")
 return fighter!=null and fighter.get("poses").get("critical_windup",{}).get("clip","")==ArdenMotion.CRITICAL

func arden_thrust_at(point: Vector3) -> bool:
 var fighter=company_fighter_at(point,"recruit_arden","sword")
 return fighter!=null and fighter.get("poses").get("strike",{}).get("clip","")==ArdenMotion.ESTOC

func sable_critical_at(point: Vector3) -> bool:
 var fighter=company_fighter_at(point,"recruit_sable","lance")
 return fighter!=null and fighter.get("poses").get("critical_windup",{}).get("clip","")==SableMotion.CRITICAL

func jory_critical_at(point: Vector3) -> bool:
 var fighter=company_fighter_at(point,"recruit_jory","lance")
 return fighter!=null and fighter.get("poses").get("critical_windup",{}).get("clip","")==JoryMotion.CRITICAL

func jory_critical_thrower_at(point: Vector3) -> Node3D:
 var fighter=company_fighter_at(point,"recruit_jory","lance")
 if fighter!=null and fighter.poses.get("critical_throw_windup",{}).get("clip","")==JoryMotion.CRITICAL_THROW:return fighter
 return null

static func shield_throw_frame(attacker: Vector3,defender: Vector3,phase: String,mounted: bool) -> Dictionary:
 var direction=1.0 if defender.x>=attacker.x else -1.0
 var center=.34 if phase=="windup" else .52 if phase=="release" else .59
 var angle=-.58 if phase=="windup" else -.18 if phase=="release" else .13
 var radius=(5.25 if mounted else 4.95) if phase=="windup" else (5.85 if mounted else 5.45)
 var aim=attacker.lerp(defender,center)+Vector3.UP*(1.13 if mounted else .98)
 return {"anchor":aim+Vector3(direction*sin(angle)*radius,.54,cos(angle)*radius),"focus":aim,"lens":43.0}

static func mounted_throw_frame(attacker: Vector3,defender: Vector3,phase: String) -> Dictionary:
 var direction=1.0 if defender.x>=attacker.x else -1.0
 var center=.33 if phase=="windup" else .51 if phase=="release" else .60
 var angle=-.39 if phase=="windup" else -.14 if phase=="release" else .16
 var radius=6.18 if phase=="windup" else 6.64
 var aim=attacker.lerp(defender,center)+Vector3.UP*1.42
 return {"anchor":aim+Vector3(direction*sin(angle)*radius,.60,cos(angle)*radius),"focus":aim,"lens":44.0}

static func charge_frame(attacker: Vector3,defender: Vector3,phase: String) -> Dictionary:
 var direction=signf(defender.x-attacker.x)
 var lead=.31 if phase=="charge_approach" else .43 if phase=="charge_windup" else .54
 var aim=attacker.lerp(defender,lead)+Vector3.UP*1.28
 var along=2.25 if phase=="charge_approach" else 1.60 if phase=="charge_windup" else .75
 var depth=5.50 if phase=="charge_approach" else 4.95
 return {"anchor":aim+Vector3(direction*along,.30,depth),"focus":aim,"lens":44.0}

static func support_frame(attacker: Vector3,defender: Vector3,phase: String,mounted: bool) -> Dictionary:
 var direction=1.0 if defender.x>=attacker.x else -1.0
 var aim=attacker.lerp(defender,.54 if phase=="impact" else .47)+Vector3.UP*(1.25 if mounted else 1.0)
 var radius=maxf(7.2 if mounted else 5.7,attacker.distance_to(defender)*1.10)
 return {"anchor":aim+Vector3(direction*radius*.29,.72,radius),"focus":aim,"lens":45.0}

static func guard_frame(attacker: Vector3,defender: Vector3,phase: String,mounted: bool) -> Dictionary:
 var direction=1.0 if defender.x>=attacker.x else -1.0
 var center=.58 if phase=="windup" or phase=="impact" else .50
 var aim=attacker.lerp(defender,center)+Vector3(0,1.28 if mounted else 1.02,.26)
 var radius=maxf(7.25 if mounted else 5.55,attacker.distance_to(defender)*1.05)
 return {"anchor":aim+Vector3(-direction*radius*.44,.64,radius),"focus":aim,"lens":45.0}

static func staff_frame(caster: Vector3,recipient: Vector3,phase: String,mounted: bool) -> Dictionary:
 var middle=(caster+recipient)*.5
 var direction=1.0 if recipient.x>=caster.x else -1.0
 var angle=.31
 var separation=caster.distance_to(recipient)
 var close_treatment=not mounted and separation<=2.85
 var radius=maxf(7.8 if mounted else 5.0 if close_treatment else 6.15,separation*1.42)
 var aim=middle+Vector3.UP*(1.34 if mounted else 1.02)
 var lens_angle=46.0
 if phase=="invoke":
  aim+=(caster-middle)*.15+Vector3.UP*.12
  angle=.39
 elif phase=="revival_gesture":
  # Keep the patient’s outstretched arm in the shot as the caster leans in.
  aim=caster.lerp(recipient,.45)+Vector3.UP*.86
  radius=maxf(5.12,caster.distance_to(recipient)*1.29)
  angle=.46;lens_angle=44.0
 elif phase=="blessing":
  aim+=(recipient-middle)*.16+Vector3.UP*.025
  angle=.23
 elif phase=="treatment_recovery":
  aim+=(recipient-middle)*.12+Vector3.UP*.04
  radius=maxf(4.95,caster.distance_to(recipient)*1.24)
  angle=.21;lens_angle=44.0
 var offset=Vector3(sin(angle)*direction*radius,.64,cos(angle)*radius)
 return {"anchor":aim+offset,"focus":aim,"lens":lens_angle}

static func staff_detail(caster: Vector3,recipient: Vector3,receiving: bool) -> Dictionary:
 var direction=1.0 if recipient.x>=caster.x else -1.0
 var subject=recipient if receiving else caster
 var aim=subject+Vector3.UP*(.80 if receiving else .99)
 var angle=-direction*.43 if receiving else direction*.57
 var radius=3.44 if receiving else 3.38
 return {"anchor":aim+Vector3(sin(angle)*radius,.42,cos(angle)*radius),"focus":aim,"lens":42.0}

func cut_to_staff_speaker(caster: Vector3,recipient: Vector3,receiving: bool):
 if movement and movement.is_valid():movement.kill()
 var frame=staff_detail(caster,recipient,receiving)
 subject_coverage=Vector2(0,1) if receiving else Vector2(1,0)
 anchor=frame.anchor;focus=frame.focus;lens=frame.lens
 apply_frame()

func cut_to_staff_seal(caster: Vector3,recipient: Vector3,rise_time=0.0,authored_rise=false,mounted_recipient=false,gear_contact=Vector3.INF):
 if movement and movement.is_valid():movement.kill()
 var frame=staff_detail(caster,recipient,true)
 var toward_caster=-1.0 if recipient.x>=caster.x else 1.0
 if mounted_recipient:
  var center=recipient+Vector3.UP*1.43
  frame={"focus":center,"anchor":center+Vector3(toward_caster*1.91,.63,5.16),"lens":45.0}
 if gear_contact.is_finite():
  var offset=(gear_contact-Vector3(frame.focus)).limit_length(.85)*.49
  frame.focus+=offset;frame.anchor+=offset
 subject_coverage=Vector2(0,1)
 anchor=frame.anchor;focus=frame.focus;lens=frame.lens
 if rise_time>0.0:
  var low=Vector3.UP*(.13 if mounted_recipient else .43)
  anchor-=low;focus-=low
  # Reversed falls and authored recoveries both end with a standing patient.
  var lift=Vector3.UP*(.12 if mounted_recipient else .19)
  frame.focus+=lift;frame.anchor+=lift
  if authored_rise and mounted_recipient:
   frame.anchor=frame.focus+Vector3(toward_caster*2.70,.65,4.82)
  elif authored_rise:
   frame.anchor=frame.focus+Vector3(toward_caster*sin(.82)*3.48,.49,cos(.82)*3.48)
   lens=44.0
  movement=create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
  movement.tween_property(self,"anchor",frame.anchor,rise_time)
  movement.tween_property(self,"focus",frame.focus,rise_time)
 apply_frame()

func cut_to_projectile_lane(attacker: Vector3,defender: Vector3,mounted: bool,weapon: String):
 if movement and movement.is_valid():movement.kill()
 var phase="release" if weapon in ["magic",Spell.LAMPLIGHT] else "wide"
 var frame=frame_for(attacker,defender,phase,true,mounted,weapon)
 mounted_pair=mounted
 subject_coverage=Vector2.ONE
 anchor=frame.anchor;focus=frame.focus;lens=frame.lens
 apply_frame()

func cut_to_ranged_preparation(fighter: Node3D,target: Vector3,mounted: bool,duration: float):
 if movement and movement.is_valid():movement.kill()
 var direction=1.0 if target.x>=fighter.position.x else -1.0
 var casting=fighter.get("kind")=="magic"
 var aim=Vector3(direction*.28,1.03,0) if casting else Vector3(direction*.34,.93,0)
 # Look down into the open folio while the casting hand gathers the spell.
 var view=Vector3(direction*1.46,.92,3.48) if casting else Vector3(direction*2.28,.44,3.20)
 # Follow the string back from the archer's flank toward their sight line.
 var entry=view*1.09 if casting else Vector3(direction*1.46,.55,3.68)
 focus=fighter.position+aim
 anchor=focus+entry
 lens=42.0 if casting else 44.0
 keep_ranged_pair=true;keep_lance_pair=false;mounted_pair=mounted and not casting
 subject_coverage=Vector2.ZERO
 subject_coverage[subjects.find(fighter)]=1.0
 movement=create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
 movement.tween_method(func(weight):anchor=focus+entry.slerp(view,weight),0.0,1.0,duration)
 apply_frame()

func cut_to_group_staff(caster: Vector3):
 focus=caster+Vector3.UP*1.02
 anchor=focus+Vector3(1.24,.47,3.78)
 lens=43.0
 apply_frame()

func cut_to_briar_staff(caster: Vector3):
 focus=caster+Vector3(-.05,.94,.08)
 anchor=focus+Vector3(1.35,.49,3.90)
 lens=43.0
 apply_frame()

func cut_to_speaker(speaker: Node3D,listener: Node3D):
 if movement and movement.is_valid():movement.kill()
 var toward_listener=1.0 if listener.global_position.x>=speaker.global_position.x else -1.0
 var eyes: Vector3=speaker.global_position+Vector3.UP*1.62
 if speaker.has_method("socket_position"):eyes=speaker.socket_position("gaze")
 focus=eyes+Vector3(toward_listener*.31,-.38,0)
 # Both portraits face into the frame. Both cameras stay in front of the combat axis.
 anchor=focus+Vector3(toward_listener*2.12,.19,2.74)
 lens=41.0
 keep_ranged_pair=false
 keep_lance_pair=false
 apply_frame()

func cut_to_latch_staff(caster: Vector3):
 focus=caster+Vector3(-.04,1.19,0)
 anchor=focus+Vector3(.87,.39,3.58)
 lens=42.0
 apply_frame()

func shot(attacker: Vector3,defender: Vector3,phase: String,ranged: bool,mounted=false,duration=.24,weapon="",critical=false) -> Tween:
 if movement and movement.is_valid():movement.kill()
 var frame=frame_for(attacker,defender,phase,ranged,mounted,weapon,critical)
 var follows_spell=weapon=="magic" and phase=="release" and keep_ranged_pair
 keep_ranged_pair=ranged and (archers_in_scene or weapon=="bow" or follows_spell) and phase!="finish"
 keep_lance_pair=follows_lance_pair(phase,ranged,mounted,weapon)
 mounted_pair=mounted
 movement=create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
 if keep_ranged_pair or staff_exchange:
  var old_focus=focus;var old_view=anchor-focus;var new_view: Vector3=frame.anchor-frame.focus
  var old_lens=lens
  var old_coverage=subject_coverage
  var next_coverage=Vector2(1,0) if phase=="gesture" else Vector2.ONE
  if phase in ["warden_recoil","bow_recoil","bow_impact","shield_recoil","sword_recoil","mounted_recoil"]:
   next_coverage=Vector2.ZERO
   for index in mini(2,subjects.size()):
    if is_instance_valid(subjects[index]) and subjects[index].position.is_equal_approx(defender):next_coverage[index]=1.0
  if phase in ["bow_nock","bow_long_sight","bow_pinning"] or (critical and phase=="windup"):
   var shooter: Node3D
   if weapon=="bow":shooter=company_fighter_at(attacker,"recruit_tem","bow")
   elif ranged and weapon=="lance":shooter=jory_critical_thrower_at(attacker)
   elif weapon==Spell.LAMPLIGHT:shooter=company_fighter_at(attacker,"recruit_arden","sword")
   if shooter!=null:
    next_coverage=Vector2.ZERO
    next_coverage[mini(subjects.find(shooter),1)]=1.0
  movement.tween_method(func(weight):
   focus=old_focus.lerp(frame.focus,weight)
   anchor=focus+old_view.slerp(new_view,weight)
   lens=lerpf(old_lens,frame.lens,weight)
   subject_coverage=old_coverage.lerp(next_coverage,weight)
  ,0.0,1.0,duration)
  return movement
 movement.tween_property(self,"anchor",frame.anchor,duration)
 movement.tween_property(self,"focus",frame.focus,duration)
 movement.tween_property(self,"lens",frame.lens,duration)
 return movement

static func entrance_frame(frame: Dictionary,weight: float) -> Dictionary:
 var view=frame.anchor-frame.focus
 var rise=lerpf(.74,1.02,smoothstep(4.5,9.5,view.length()))
 var start=frame.focus+view*1.17+Vector3.UP*rise
 return {"anchor":start.lerp(frame.anchor,weight),"focus":frame.focus,"lens":frame.lens}

func establish(attacker: Vector3,defender: Vector3,ranged: bool,mounted=false):
 if movement and movement.is_valid():movement.kill()
 var frame=frame_for(attacker,defender,"wide",ranged,mounted)
 keep_ranged_pair=ranged and archers_in_scene
 keep_lance_pair=follows_lance_pair("wide",ranged,mounted,"")
 mounted_pair=mounted
 subject_coverage=Vector2.ONE
 anchor=frame.anchor;focus=frame.focus;lens=frame.lens;apply_frame()

func enter(attacker: Vector3,defender: Vector3,ranged: bool,mounted=false,duration=ENTRANCE_SECONDS) -> Tween:
 establish(attacker,defender,ranged,mounted)
 var frame=frame_for(attacker,defender,"wide",ranged,mounted)
 var opening=entrance_frame(frame,0)
 anchor=opening.anchor;apply_frame()
 movement=create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
 movement.tween_method(func(weight):
  anchor=entrance_frame(frame,weight).anchor;apply_frame()
 ,0.0,1.0,duration)
 return movement

func impact(critical=false,direction=1.0):
 if impact_motion and impact_motion.is_valid():impact_motion.kill()
 shake_offset=Vector2.ZERO
 var strength=(.075 if critical else .032)*(-1.0 if direction<0 else 1.0)
 impact_motion=create_tween()
 impact_motion.tween_property(self,"shake_offset",Vector2(strength,.018),.035)
 impact_motion.tween_property(self,"shake_offset",Vector2(-strength*.45,-.008),.045)
 impact_motion.tween_property(self,"shake_offset",Vector2.ZERO,.08)

static func anchor_for_view(shot_anchor: Vector3, shot_focus: Vector3, viewport_size: Vector2) -> Vector3:
 if viewport_size.x<=0 or viewport_size.x>=viewport_size.y*MIN_SHOT_ASPECT:return shot_anchor
 # Keep the same lens and look angle while making room beside both fighters.
 return shot_focus+(shot_anchor-shot_focus)*(viewport_size.y*MIN_SHOT_ASPECT/viewport_size.x)

func fit_combat_pair(shot_anchor: Vector3,viewport_size: Vector2) -> Vector3:
 var keep_group=support_active or guard_active or crossing_active
 if not (keep_ranged_pair or keep_lance_pair or staff_exchange or keep_group) or viewport_size.x<=0 or viewport_size.y<=0:return shot_anchor
 var axes=Basis.looking_at(focus-shot_anchor,Vector3.UP)
 var horizontal=tan(deg_to_rad(lens*.5))*viewport_size.aspect()*PAIR_SAFE_WIDTH
 var left=axes.z-axes.x/horizontal;var right=axes.z+axes.x/horizontal
 var extent=Vector3(1.49,1.48,.47) if mounted_pair else Vector3(.88,1.04,.40)
 if crossing_active and mounted_pair:extent.z=1.38
 if staff_exchange:extent=Vector3(1.49,1.48,.67) if mounted_pair else Vector3(1.05,1.13,.66)
 var pullback=0.0
 for index in subjects.size():
  var subject=subjects[index]
  if not is_instance_valid(subject) or not subject.visible:continue
  var weight=1.0 if keep_group else subject_coverage[mini(index,1)]
  if is_zero_approx(weight):continue
  var bounds=extent
  if mounted_melee_pair and keep_lance_pair and not keep_group and not subject is ImportedRider:
   bounds=Vector3(.88,1.04,.40)
  var center=subject.global_position+Vector3.UP*bounds.y-shot_anchor
  # The farthest corner of a world-space box is the sum of its half-extents
  # along each side plane. Back away just enough to clear the nearer edge.
  var clearance=maxf(left.dot(center)+left.abs().dot(bounds),right.dot(center)+right.abs().dot(bounds))
  if staff_exchange and subject.has_method("socket_position"):
   # A fallen patient can lie beyond the standing body envelope.
   for socket in ["gaze","projectile"] if subject.get("kind")=="staff" else ["gaze"]:
    var point: Vector3=subject.socket_position(socket)-shot_anchor
    var margin=.48 if socket=="gaze" and subject.get("pose_name")=="down" else .18
    clearance=maxf(clearance,maxf(left.dot(point),right.dot(point))+margin)
  pullback=maxf(pullback,clearance*weight)
 return shot_anchor+axes.z*pullback

func apply_frame():
 if not is_instance_valid(camera):return
 var viewport_size=camera.get_viewport().get_visible_rect().size
 var fitted_anchor=anchor_for_view(anchor,focus,viewport_size)+Vector3(shake_offset.x,shake_offset.y,0)
 camera.position=fit_combat_pair(fitted_anchor,viewport_size)
 camera.look_at(focus);camera.fov=lens

func _process(_dt):apply_frame()

func stop():
 if movement and movement.is_valid():movement.kill()
 if impact_motion and impact_motion.is_valid():impact_motion.kill()
 set_process(false);shake_offset=Vector2.ZERO
