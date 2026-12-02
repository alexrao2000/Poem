extends Node
## Continuous low three-quarter shots stay on one side of the combat axis.

const MIN_SHOT_ASPECT = 1.4
const MELEE_RADIUS = 4.78
const ARCHERY_SPACING=3.65
const ENTRANCE_SECONDS=.36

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
var studied_sword: Node3D
var company_models=false

func configure(value: Camera3D,actors: Array=[]):
 subjects=actors.duplicate()
 close_melee_pair=not subjects.is_empty() and subjects.all(func(actor):return is_instance_valid(actor) and actor.get("kind") in ["sword","axe"])
 studied_sword=null
 company_models=false
 for actor in subjects:
  var model=actor.get("model") if is_instance_valid(actor) else null
  if model is Node3D and model.get_meta("passing_cut",false):studied_sword=actor
  if model is Node3D and model.has_meta("company_art"):company_models=true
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
 return (company_models or is_instance_valid(studied_sword)) and close_melee_pair and not ranged and not mounted

static func studied_frame(attacker: Vector3,defender: Vector3,phase: String) -> Dictionary:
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
 var anchor=aim+Vector3(direction*sin(angle)*radius,elevation,cos(angle)*radius)
 return {"anchor":anchor,"focus":aim,"lens":fov}

func frame_for(attacker: Vector3,defender: Vector3,phase: String,ranged: bool,mounted=false,weapon="") -> Dictionary:
 if follows_studied_duel(ranged,mounted) and phase!="finish":
  return studied_frame(attacker,defender,phase)
 var frame=frame_pair(attacker,defender,phase,ranged,mounted,weapon,close_melee_pair);var padding=1.0
 for subject in subjects:
  if is_instance_valid(subject) and subject.has_method("camera_padding_for"):padding=maxf(padding,subject.camera_padding_for(phase))
 frame.anchor=frame.focus+(frame.anchor-frame.focus)*padding
 if phase in ["invoke","blessing"]:
  var subject=attacker if phase=="invoke" else defender
  var shift=(subject-frame.focus)*Vector3(.23,0,.23)+Vector3.UP*.14
  frame.anchor+=shift
  frame.focus+=shift
  return frame
 if weapon=="bow" and phase in ["windup","release","impact"]:
  var archer_on_left=defender.x>=attacker.x
  var along=1.0 if archer_on_left else -1.0
  var lane=attacker.distance_to(defender)
  var subject=attacker.lerp(defender,.37 if phase=="windup" else .54 if phase=="release" else .61)
  var aim=subject+Vector3.UP*(1.19 if mounted else .93)
  var radius=maxf(6.65 if mounted else 5.95,lane*(1.17 if phase!="impact" else 1.12))
  var angle=.78 if phase=="windup" else .63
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

func shot(attacker: Vector3,defender: Vector3,phase: String,ranged: bool,mounted=false,duration=.24,weapon="") -> Tween:
 if movement and movement.is_valid():movement.kill()
 var frame=frame_for(attacker,defender,phase,ranged,mounted,weapon)
 movement=create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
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

func apply_frame():
 if not is_instance_valid(camera):return
 var fitted_anchor=anchor_for_view(anchor,focus,camera.get_viewport().get_visible_rect().size)
 camera.position=fitted_anchor+Vector3(shake_offset.x,shake_offset.y,0)
 camera.look_at(focus);camera.fov=lens

func _process(_dt):apply_frame()

func stop():
 if movement and movement.is_valid():movement.kill()
 if impact_motion and impact_motion.is_valid():impact_motion.kill()
 set_process(false);shake_offset=Vector2.ZERO
