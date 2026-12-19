extends SceneTree
const Director=preload("res://scripts/combat_camera.gd")
const Transition=preload("res://scripts/combat_transition.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
class ArcherFigure extends Node3D:
 var kind="bow"
class StaffFigure extends Node3D:
 var kind="staff"
 var crystal=Vector3.ZERO
 func socket_position(_key: String) -> Vector3:return global_position+crystal
class WeaponFigure extends Node3D:
 var kind=""
 var model: Node3D
 var poses={}
func _initialize():call_deferred("run")
func run():
 var camera=Camera3D.new();root.add_child(camera);camera.position=Vector3(35,10,10)
 var director=Director.new();root.add_child(director);director.configure(camera)
 var a=Vector3(33,0,0);var b=Vector3(37,0,0)
 for phase in ["wide","windup","impact"]:
  for ranged in [false,true]:
   for mounted in [false,true]:
    for reverse in [false,true]:
     var frame=Director.frame_pair(b if reverse else a,a if reverse else b,phase,ranged,mounted)
     assert(frame.anchor.z>0 and frame.anchor.y>frame.focus.y,"Every shot keeps the horizon and same side of the combat axis")
     assert(frame.focus.x>=a.x and frame.focus.x<=b.x,"Camera tracks within combat pair")
     assert(frame.lens>=45 and frame.lens<=50,"Controlled lens avoids wide-angle distortion")
 var wide=Director.frame_pair(a,b,"wide",true,false)
 var blade_a=Vector3(33.4,0,0);var blade_b=Vector3(36.6,0,0)
 var melee=Director.frame_pair(blade_a,blade_b,"wide",false,false,"sword",true)
 var ranged_pair=Director.frame_pair(blade_a,blade_b,"wide",true)
 var mounted_pose=Director.frame_pair(blade_a,blade_b,"wide",false,true)
 assert(melee.lens==ranged_pair.lens and melee.anchor.distance_to(melee.focus)<ranged_pair.anchor.distance_to(ranged_pair.focus))
 assert(mounted_pose==Director.frame_pair(blade_a,blade_b,"wide",false,true,"sword",true))
 assert(Director.frame_pair(blade_a,blade_b,"windup",false,false,"sword",true)==Director.frame_pair(blade_a,blade_b,"windup",true))
 var heights=[]
 for pair_frame in [ranged_pair,melee]:
  camera.position=pair_frame.anchor;camera.look_at(pair_frame.focus);camera.fov=pair_frame.lens
  heights.append(camera.unproject_position(blade_b).distance_to(camera.unproject_position(blade_b+Vector3.UP)))
 assert(heights[1]>heights[0]*1.10,"The closer shot makes infantry melee players larger without changing the lens")
 print("PASS: grounded melee reads at a larger scale while mounted and ranged framing retain their clearance")
 director.company_models=true
 for pair in [[blade_a,blade_b,false,false],[a,b,true,false],[a,b,false,true]]:
  for side in [0,1]:
   var attacker: Vector3=pair[side]
   var defender: Vector3=pair[1-side]
   var drawn=director.frame_for(attacker,defender,"windup",pair[2],pair[3])
   var released=director.frame_for(attacker,defender,"release",pair[2],pair[3])
   assert(drawn.anchor.z>0 and released.anchor.z>0,"New action shots keep the combat axis")
   assert(drawn.focus.distance_to(attacker)<released.focus.distance_to(attacker),"The camera shifts from the attacker toward the recipient on release")
   for phase in ["windup","release","impact"]:
    var shot=director.frame_for(attacker,defender,phase,pair[2],pair[3])
    var baseline=Director.frame_pair(attacker,defender,phase,pair[2],pair[3])
    var scale=shot.anchor.distance_to(shot.focus)/baseline.anchor.distance_to(baseline.focus)
    assert(is_equal_approx(scale,1.0) if pair[3] else scale>=.90 and scale<.97,"Foot shots close in while mounted shots leave room for the horse")
 director.company_models=false
 var arrow_lane=Director.archery_spacing(2)
 var archer=Vector3(35-arrow_lane,0,0);var mark=Vector3(35+arrow_lane,0,0)
 assert(arrow_lane*2>7 and Director.archery_spacing(3)>arrow_lane,"The shot lane reads longer and grows for longbows")
 assert(is_equal_approx(Director.archery_flight_time(2,.39),.39))
 assert(Director.archery_flight_time(3,.39)>.47 and Director.archery_flight_time(4,.39)>Director.archery_flight_time(3,.39))
 for direction in [-1,1]:
  var shooter=archer if direction==1 else mark
  var target=mark if direction==1 else archer
  var draw=director.frame_for(shooter,target,"windup",true,false,"bow")
  var impact=director.frame_for(shooter,target,"impact",true,false,"bow")
  assert(draw.anchor.z>0 and impact.anchor.z>0 and draw.focus.distance_to(shooter)<impact.focus.distance_to(shooter))
 var invoke=director.frame_for(a,b,"invoke",true)
 var blessing=director.frame_for(a,b,"blessing",true)
 assert(invoke.focus.distance_to(a)<invoke.focus.distance_to(b) and blessing.focus.distance_to(b)<blessing.focus.distance_to(a))
 var entrance=director.enter(a,b,true,false,1);entrance.pause()
 var start=camera.position
 assert(start.is_equal_approx(Director.entrance_frame(wide,0).anchor),"Arena reveal begins slightly higher and wider than the combat composition")
 entrance.custom_step(.5);var middle=camera.position
 assert(middle.distance_to(wide.anchor)<start.distance_to(wide.anchor) and middle!=wide.anchor,"Camera keeps advancing while the arena is revealed")
 entrance.custom_step(.5)
 assert(camera.position.is_equal_approx(wide.anchor) and director.focus.is_equal_approx(wide.focus),"Entry settles into the exact normal composition without changing its focus or lens")
 var reveal_entry=director.enter(a,b,true);reveal_entry.pause()
 var descent=camera.position-wide.anchor
 assert(descent.y>.74 and descent.z>.6,"Entry starts high and wide before continuing the tactical push")
 reveal_entry.custom_step(Transition.ARENA_REVEAL_SECONDS*.48)
 var still_in_motion=camera.position.distance_to(wide.anchor)/descent.length()
 assert(still_in_motion>.65 and still_in_motion<.92,"Most camera movement remains visible after the opaque part of the reveal")
 reveal_entry.custom_step(Director.ENTRANCE_SECONDS)
 assert(camera.position.is_equal_approx(wide.anchor))
 director.enter(a,b,true,false,1).pause();director.stop();var cancelled=camera.transform
 await process_frame
 assert(camera.transform==cancelled,"Stopping the entrance releases camera ownership")
 director.establish(a,b,true)
 await director.shot(a,b,"windup",true,false,.02).finished
 director.apply_frame();assert(camera.position.is_equal_approx(director.anchor))
 director.impact(true);await create_timer(.2).timeout
 assert(director.shake_offset.is_zero_approx(),"Impact settles without permanent camera drift")
 for direction in [-1,1]:
  director.impact(false,direction);director.impact_motion.custom_step(.035)
  assert(signf(director.shake_offset.x)==direction and is_equal_approx(absf(director.shake_offset.x),.032),"Contact kick follows either attack direction, including counters")
  director.impact_motion.custom_step(.045)
  assert(signf(director.shake_offset.x)==-direction,"The smaller rebound opposes the initial kick")
  director.impact_motion.custom_step(.08)
  assert(director.shake_offset.is_zero_approx(),"Both directions settle exactly without drift")
 director.shot(b,a,"impact",false,false,.1);director.stop()
 var stopped=camera.transform;await create_timer(.12).timeout
 assert(camera.transform==stopped,"Stopped director cannot overwrite tactical camera restoration")
 director.queue_free();camera.queue_free();await process_frame
 verify_mixed_weapon_pair()
 verify_adjacent_caster_pair()
 verify_adjacent_lance_pair()
 verify_mounted_melee_pair()
 await verify_roster_framing()
 verify_bow_orbits()
 verify_ranged_preparation("bow")
 verify_ranged_preparation("bow",true)
 verify_ranged_preparation("magic")
 verify_shield_throw()
 verify_mounted_throw()
 verify_staff_shots()
 verify_charter_treatment()
 await verify_live_portrait()
 var host=Control.new();root.add_child(host);host.size=Vector2(1440,900)
 var veil=Transition.new();veil.configure(host)
 var previous=0.0
 for step in range(21):
  veil.progress=step/20.0
  assert(veil.cover_alpha()>=previous,"Concealment is monotonic")
  previous=veil.cover_alpha()
 await veil.conceal(.02).finished
 assert(is_equal_approx(veil.cover_alpha(),1),"Arena swap happens behind an opaque veil")
 await veil.reveal(.02).finished
 assert(veil.progress==0 and veil.cover_alpha()==0,"Reveal leaves no opaque overlay")
 veil.conceal(.2);await create_timer(.03).timeout
 await veil.reveal(.02).finished
 assert(veil.progress==0,"Interrupted transition cancels earlier movement")
 var framed=veil.conceal_framed();framed.pause()
 framed.custom_step(Transition.APPROACH_SECONDS+Transition.FRAMED_HOLD_SECONDS*.25)
 assert(veil.progress==Transition.FRAMED_APERTURE and veil.cover_alpha()<.07 and veil.streaks)
 framed.custom_step(Transition.FRAMED_HOLD_SECONDS*.50)
 assert(veil.progress==Transition.FRAMED_APERTURE,"The framed map sprites have a clear beat before the full cover")
 framed.custom_step(Transition.FRAMED_HOLD_SECONDS*.25+Transition.APPROACH_COVER_SECONDS+.001)
 assert(veil.progress==1 and veil.cover_alpha()==1)
 var open_frame=veil.conceal_framed(true);open_frame.pause()
 open_frame.custom_step(Transition.APPROACH_SECONDS+Transition.FRAMED_HOLD_SECONDS+1.0)
 assert(veil.progress==Transition.FRAMED_APERTURE,"A browser awaiting the first arena render leaves the map readable")
 await veil.close_map_frame()
 assert(veil.cover_alpha()==1,"Closing the held frame makes the reveal start from full cover")
 print("PASS: the framed combat approach holds the aperture before the arena swap")
 verify_focused_reveal(host,veil)
 await verify_scene_aperture(host,Transition.FRAMED_APERTURE,Transition.ARENA_REVEAL_SECONDS,360.0)
 await verify_scene_aperture(host,0.0,.25)
 await verify_retained_combat_resize(host)
 host.queue_free();await process_frame
 print("PASS: camera framing, axis continuity, mounted framing, impact settling, transition coverage and cleanup")
 quit()

func verify_scene_aperture(host: Control,shade: float,duration: float,half_span=0.0):
 var veil=Transition.new()
 veil.configure(host,func():return Vector2(410,340))
 veil.progress=shade
 veil.map_frame=TextureRect.new()
 veil.add_child(veil.map_frame)
 assert(not veil.can_match_map_frame())
 var aperture=ShaderMaterial.new();aperture.shader=Transition.COMBAT_APERTURE
 veil.map_frame.material=aperture
 veil.match_held_frame=true
 assert(veil.can_match_map_frame())
 var held=veil.map_frame
 var paired=func():return half_span
 veil.reveal_through_frame(func():return Vector2(820,460),duration,paired if half_span>0 else Callable())
 veil.motion.pause()
 var start=Vector2(410,340)/veil.size
 var finish=Vector2(820,460).clamp(veil.size*.10,veil.size*.90)/veil.size
 assert(aperture.get_shader_parameter("focus").is_equal_approx(start))
 assert(aperture.get_shader_parameter("subject_half_span")==0.0)
 veil.motion.custom_step(duration*.5)
 assert(is_equal_approx(aperture.get_shader_parameter("opening"),.5))
 assert(aperture.get_shader_parameter("focus").is_equal_approx(start.lerp(finish,.5)))
 assert(is_equal_approx(aperture.get_shader_parameter("subject_half_span"),half_span/veil.size.x))
 assert(held.visible and veil.cover_alpha()==0.0,"The retained scene stays visible around the opening")
 veil.motion.custom_step(duration*.5+.001)
 await process_frame
 assert(veil.map_frame==null and veil.progress==0.0 and not veil.can_match_map_frame())
 print("PASS: the aperture follows the incoming camera and releases its held frame at duration ",duration)

func verify_retained_combat_resize(host: Control):
 var veil=Transition.new()
 veil.configure(host)
 veil.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
 var source=Vector2(1440,900)
 veil.captured_view_size=source
 veil.captured_focus=Vector2(730,423)
 veil.captured_subjects=Rect2(385,190,650,420)
 veil.map_snapshot=SubViewport.new();veil.add_child(veil.map_snapshot)
 veil.map_frame=TextureRect.new();veil.add_child(veil.map_frame)
 var aperture=ShaderMaterial.new();aperture.shader=Transition.COMBAT_APERTURE
 veil.map_frame.material=aperture;veil.match_held_frame=true
 veil.focal_source=func():return veil.captured_image.position+veil.captured_focus*veil.captured_image.size/source
 veil.size=source;veil.fit_held_frame()
 assert(veil.captured_image==Rect2(Vector2.ZERO,source))
 veil.reveal_through_frame(func():return Vector2(320,420),.25,func():return 180.0)
 veil.motion.pause()
 for dimensions in [Vector2(720,960),Vector2(520,960),Vector2(1280,560)]:
  veil.size=dimensions;veil.fit_held_frame()
  var image=veil.captured_image
  var factor=image.size/source
  var pair=Rect2(image.position+veil.captured_subjects.position*factor,veil.captured_subjects.size*factor)
  assert(is_equal_approx(factor.x,factor.y) and Rect2(Vector2.ZERO,dimensions).grow(-6).encloses(pair))
  var sample=aperture.get_shader_parameter("frame_rect")
  assert(Vector2(sample.x,sample.y).is_equal_approx(image.position/dimensions))
  assert(Vector2(sample.z,sample.w).is_equal_approx(image.size/dimensions))
 veil.motion.custom_step(.125)
 assert(is_equal_approx(aperture.get_shader_parameter("subject_half_span"),180.0/veil.size.x))
 var center=aperture.get_shader_parameter("focus")
 var outgoing=(veil.captured_image.position+veil.captured_focus*veil.captured_image.size/source)/veil.size
 var incoming=veil.projected_focus()/veil.size
 assert(center.is_equal_approx(outgoing.lerp(incoming,.5)))
 veil.motion.custom_step(.126)
 await process_frame
 assert(veil.map_frame==null and veil.map_snapshot==null)
 print("PASS: three aspect changes retain both sprites at uniform scale and move the aperture with the retained frame")

func verify_mixed_weapon_pair():
 var viewport=SubViewport.new();root.add_child(viewport)
 var world=Node3D.new();viewport.add_child(world)
 var camera=Camera3D.new();world.add_child(camera);camera.current=true
 var director=Director.new();world.add_child(director)
 var blade=WeaponFigure.new();world.add_child(blade);blade.model=blade
 var spear=WeaponFigure.new();world.add_child(spear);spear.model=spear
 blade.set_meta("company_art","recruit_arden")
 var samples=0
 for kinds in [["sword","javelin"],["axe","lance"]]:
  blade.kind=kinds[0];spear.kind=kinds[1]
  director.configure(camera,[blade,spear])
  assert(director.mixed_melee_pair and not director.follows_studied_duel(false,false))
  for size in [Vector2i(1440,900),Vector2i(720,960)]:
   viewport.size=size
   var clear=Rect2(Vector2(size)*Vector2(.03,.04),Vector2(size)*Vector2(.94,.82))
   for direction in [-1,1]:
    for phase in ["wide","windup","release","impact"]:
     var offset=1.6 if phase=="wide" else .6
     var a=Vector3(35-direction*offset,0,0)
     var b=Vector3(35+direction*offset,0,0)
     for positions in [[a,b],[b,a]]:
      var closer=director.frame_for(positions[0],positions[1],phase,false)
      director.mixed_melee_pair=false
      var original=director.frame_for(positions[0],positions[1],phase,false)
      var ranged=director.frame_for(positions[0],positions[1],phase,true)
      var mounted=director.frame_for(positions[0],positions[1],phase,false,true)
      director.mixed_melee_pair=true
      assert(ranged==director.frame_for(positions[0],positions[1],phase,true))
      assert(mounted==director.frame_for(positions[0],positions[1],phase,false,true))
      assert(closer.anchor.z>0 and closer.anchor.distance_to(closer.focus)<original.anchor.distance_to(original.focus))
      camera.position=Director.anchor_for_view(closer.anchor,closer.focus,Vector2(size))
      camera.look_at(closer.focus);camera.fov=closer.lens
      for point in [a,b,a+Vector3.UP*2.18,b+Vector3.UP*2.18]:
       assert(clear.has_point(camera.unproject_position(point)),"Both grounded bodies and the raised polearm clear the frame")
      samples+=1
 viewport.free()
 print("PASS: %s mixed blade and polearm shots at two viewport sizes, both attack orders and unchanged ranged and mounted frames"%samples)

func verify_adjacent_caster_pair():
 var viewport=SubViewport.new();root.add_child(viewport)
 var camera=Camera3D.new();viewport.add_child(camera);camera.current=true
 var director=Director.new();viewport.add_child(director)
 var sword=WeaponFigure.new();viewport.add_child(sword);sword.model=sword;sword.kind="sword"
 sword.set_meta("company_art","lyra");sword.set_meta("passing_cut",true)
 var caster=WeaponFigure.new();viewport.add_child(caster);caster.model=caster;caster.kind="magic"
 for side in [-1,1]:
  var blade=Vector3(35+2.0*side,0,0)
  var opponent=Vector3(35-2.0*side,0,0)
  var contact=opponent+Vector3(1.28*side,0,0)
  director.configure(camera,[sword,caster],false,false)
  var distant=director.frame_for(blade,opponent,"wide",true)
  var spell=director.frame_for(opponent,contact,"release",true,false,"magic")
  var mounted=director.frame_for(blade,opponent,"wide",true,true)
  assert(not director.follows_studied_duel(false,false))
  director.configure(camera,[sword,caster],false,true)
  var adjacent=director.frame_for(blade,opponent,"wide",true)
  assert(adjacent!=distant and (adjacent.anchor.x-adjacent.focus.x)*side<0)
  assert(director.follows_studied_duel(false,false))
  assert(not director.follows_studied_duel(true,false))
  assert(director.frame_for(opponent,contact,"release",true,false,"magic")==spell)
  assert(director.frame_for(blade,opponent,"wide",true,true)==mounted)
  for size in [Vector2i(1440,900),Vector2i(720,640),Vector2i(720,960)]:
   viewport.size=size
   for phase in ["wide","approach","windup","release","impact"]:
    var actor=blade if phase=="wide" else contact
    var frame=director.frame_for(actor,opponent,phase,phase=="wide")
    assert(frame.anchor.z>0 and (frame.anchor.x-frame.focus.x)*side<0)
    camera.position=Director.anchor_for_view(frame.anchor,frame.focus,Vector2(size))
    camera.look_at(frame.focus);camera.fov=frame.lens
    var clear=Rect2(10,25,size.x-20,size.y-100)
    for point in [actor,opponent,actor+Vector3.UP*2.18,opponent+Vector3.UP*2.18]:
     assert(clear.has_point(camera.unproject_position(point)),"An adjacent sword exchange keeps both fighters in view")
 viewport.free()
 print("PASS: the adjacent sword and caster exchange shows the sword side in either direction while preserving the distant spell and mounted shots")

func verify_adjacent_lance_pair():
 var viewport=SubViewport.new();root.add_child(viewport)
 var camera=Camera3D.new();viewport.add_child(camera);camera.current=true
 var director=Director.new();viewport.add_child(director)
 var rider=Director.ImportedRider.new();viewport.add_child(rider)
 rider.kind="lance";rider.model=rider;rider.set_meta("company_art","bram")
 var caster=WeaponFigure.new();viewport.add_child(caster);caster.model=caster;caster.kind="magic"
 for side in [-1,1]:
  var start=Vector3(35-2*side,0,0)
  caster.position=Vector3(35+2*side,0,0)
  var contact=caster.position-Vector3(1.55*side,0,0)
  director.configure(camera,[rider,caster],false,false)
  var old_spell=director.frame_for(caster.position,contact,"windup",true,true,"magic")
  var old_throw=director.frame_for(start,caster.position,"release",true,true,"lance")
  director.configure(camera,[rider,caster],false,true)
  assert(director.frame_for(start,caster.position,"release",true,true,"lance")==old_throw)
  assert(director.frame_for(caster.position,contact,"windup",true,true,"magic")!=old_spell)
  for size in [Vector2i(1440,900),Vector2i(720,640),Vector2i(720,960)]:
   viewport.size=size
   var safe=Rect2(12,10,size.x-24,size.y*.84)
   for phase in ["wide","approach","windup","release","impact"]:
    rider.position=start if phase in ["wide","approach"] else contact
    var close=rider.position if phase=="wide" else contact
    var entrance=director.shot(close,caster.position,phase,false,true,.03,"lance")
    entrance.pause();entrance.custom_step(.04);director.apply_frame()
    assert(director.anchor.z>0 and signf(director.anchor.x-director.focus.x)==side)
    for point in [rider.position+Vector3.LEFT*1.2,rider.position+Vector3.RIGHT*1.2,
     rider.position+Vector3.UP*2.69,caster.position,caster.position+Vector3.UP*1.8]:
     assert(safe.has_point(camera.unproject_position(point)),"The approach keeps the horse, raised lance and opposing caster inside the frame")
   var reply=director.shot(caster.position,contact,"release",true,true,.03,"magic")
   reply.pause();reply.custom_step(.04);director.apply_frame()
   assert(director.keep_lance_pair and director.anchor.z>0 and signf(director.anchor.x-director.focus.x)==-side)
   assert(safe.has_point(camera.unproject_position(caster.position+Vector3.UP*1.8)))
 viewport.free()
 print("PASS: a mounted lance and adjacent caster stay framed in both orientations, including the reply and compact view")

func verify_mounted_melee_pair():
 var viewport=SubViewport.new();root.add_child(viewport)
 var camera=Camera3D.new();viewport.add_child(camera);camera.current=true
 var director=Director.new();viewport.add_child(director)
 var rider=Director.ImportedRider.new();viewport.add_child(rider)
 rider.kind="lance";rider.model=rider;rider.set_meta("company_art","una")
 var outrider=Director.ImportedRider.new();viewport.add_child(outrider)
 outrider.kind="lance";outrider.model=outrider
 var guard=WeaponFigure.new();viewport.add_child(guard);guard.model=guard;guard.kind="lance"
 for side in [-1,1]:
  guard.position=Vector3(35+side*2,0,0)
  rider.position=guard.position-Vector3(side*1.65,0,0)
  director.configure(camera,[rider,guard],false,false)
  var baseline=director.frame_for(rider.position,guard.position,"windup",false,true,"lance")
  var throw=director.frame_for(rider.position,guard.position,"release",true,true,"lance")
  director.configure(camera,[rider,guard],false,true)
  assert(director.frame_for(rider.position,guard.position,"release",true,true,"lance")==throw)
  var close=director.frame_for(rider.position,guard.position,"windup",false,true,"lance")
  assert(close.anchor.distance_to(close.focus)<baseline.anchor.distance_to(baseline.focus)*.90)
  for size in [Vector2i(1440,900),Vector2i(720,640),Vector2i(720,960)]:
   viewport.size=size
   var safe=Rect2(12,15,size.x-24,size.y*.84)
   director.establish(rider.position,guard.position,false,true)
   for reply in [false,true]:
    var attacker=rider if not reply else guard
    var defender=guard if not reply else rider
    for phase in ["approach","windup","release","impact"]:
     var shot=director.shot(attacker.position,defender.position,phase,false,true,.20,"lance")
     shot.pause()
     for step in range(5):
      shot.custom_step(.04);director.apply_frame()
      assert(camera.position.z>0 and director.keep_lance_pair)
      for point in [rider.position+Vector3.LEFT*1.22,rider.position+Vector3.RIGHT*1.14,
       rider.position+Vector3.UP*2.85,guard.position,guard.position+Vector3.UP*1.96]:
       assert(safe.has_point(camera.unproject_position(point)),"Both sides of the mounted melee remain in frame throughout the shot")
   var critical=director.frame_for(rider.position,guard.position,"windup",false,true,"lance",true)
   assert(critical.anchor.distance_to(critical.focus)>close.anchor.distance_to(close.focus))
  guard.kind="bow"
  director.configure(camera,[rider,guard],false,false)
  var ranged_shot=director.frame_for(guard.position,rider.position,"release",true,true,"bow")
  director.configure(camera,[rider,guard],false,true)
  assert(director.mounted_melee_pair and director.follows_lance_pair("approach",false,true,"lance"))
  assert(director.frame_for(rider.position,guard.position,"windup",false,true,"lance")==close)
  assert(not director.follows_lance_pair("release",true,true,"bow") and director.frame_for(guard.position,rider.position,"release",true,true,"bow")==ranged_shot)
  guard.kind="lance"
  outrider.position=guard.position
  director.configure(camera,[rider,outrider],false,true)
  assert(director.mounted_duel)
  var duel=director.frame_for(rider.position,outrider.position,"windup",false,true,"lance")
  assert(duel.anchor.distance_to(duel.focus)>close.anchor.distance_to(close.focus))
  assert(duel.anchor.distance_to(duel.focus)<baseline.anchor.distance_to(baseline.focus))
  assert(director.frame_for(rider.position,outrider.position,"release",true,true,"lance")==throw)
  for size in [Vector2i(1440,900),Vector2i(720,640),Vector2i(720,960)]:
   viewport.size=size
   var safe=Rect2(12,15,size.x-24,size.y*.84)
   director.establish(rider.position,outrider.position,false,true)
   for reply in [false,true]:
    var attacker=rider if not reply else outrider
    var defender=outrider if not reply else rider
    for phase in ["approach","windup","release","impact"]:
     var shot=director.shot(attacker.position,defender.position,phase,false,true,.20,"lance")
     shot.pause()
     for step in range(5):
      shot.custom_step(.04);director.apply_frame()
      assert(camera.position.z>0 and director.keep_lance_pair)
      for mount in [rider,outrider]:
       for edge in [Vector3.LEFT*1.28,Vector3.RIGHT*1.28,Vector3.UP*2.85]:
        assert(safe.has_point(camera.unproject_position(mount.position+edge)),"Both horses and raised lances stay in frame during the exchange")
 viewport.free()
 print("PASS: closer mounted melee, adjacent archer, two-horse lance and counter framing, and unaltered ranged spear and bow camera")

func verify_shield_throw():
 var viewport=SubViewport.new();root.add_child(viewport)
 var world=Node3D.new();viewport.add_child(world)
 var camera=Camera3D.new();world.add_child(camera);camera.current=true
 var director=Director.new();world.add_child(director)
 var sable=WeaponFigure.new();world.add_child(sable);sable.model=sable;sable.kind="lance"
 sable.set_meta("company_art","recruit_sable")
 sable.poses={"throw":{"clip":"SableShieldThrow"}}
 var target=WeaponFigure.new();world.add_child(target);target.model=target;target.kind="lance"
 director.configure(camera,[sable,target])
 for dimensions in [Vector2i(1440,900),Vector2i(720,960)]:
  viewport.size=dimensions
  var safe=Rect2(Vector2(dimensions)*Vector2(.025,.025),Vector2(dimensions)*Vector2(.95,.84))
  for side in [-1,1]:
   sable.position=Vector3(35-2*side,0,0);target.position=Vector3(35+2*side,0,0)
   for mounted in [false,true]:
    var draw=director.frame_for(sable.position,target.position,"windup",true,mounted,"lance")
    var launch=director.frame_for(sable.position,target.position,"release",true,mounted,"lance")
    var reply=director.frame_for(target.position,sable.position,"windup",true,mounted,"lance")
    assert(draw.focus.x*side<launch.focus.x*side and draw.anchor.x*side<sable.position.x*side)
    var original_pose=sable.poses.throw.clip
    sable.poses.throw.clip="LanceThrow"
    var transferred=director.frame_for(sable.position,target.position,"windup",true,mounted,"lance")
    sable.poses.throw.clip=original_pose
    assert(transferred!=draw)
    sable.hide()
    assert(reply==director.frame_for(target.position,sable.position,"windup",true,mounted,"lance"))
    sable.show()
    for shot in [draw,launch]:
     assert(shot.anchor.z>0)
     camera.position=Director.anchor_for_view(shot.anchor,shot.focus,Vector2(dimensions))
     camera.look_at(shot.focus);camera.fov=shot.lens
     for point in [sable.position,sable.position+Vector3.UP*2.18,target.position,target.position+Vector3.UP*(2.9 if mounted else 2.18)]:
      assert(safe.has_point(camera.unproject_position(point)),"Sable’s throw must leave room for the spear and the target’s feet")
 viewport.free()
 print("PASS: Sable’s preparation shows the shield from the thrower’s side, then moves along the flight lane in both attack directions and viewport shapes")

func verify_mounted_throw():
 var viewport=SubViewport.new();root.add_child(viewport)
 var camera=Camera3D.new();viewport.add_child(camera);camera.current=true
 var director=Director.new();viewport.add_child(director)
 var rider=WeaponFigure.new();viewport.add_child(rider);rider.model=rider;rider.kind="lance"
 rider.set_meta("company_art","recruit_jory")
 rider.poses={"throw":{"clip":"JoryMountedThrow"},"critical_throw_windup":{"clip":"JorySaddleDraw"}}
 var bow=ArcherFigure.new();viewport.add_child(bow)
 director.configure(camera,[rider,bow])
 for size in [Vector2i(1440,900),Vector2i(720,960)]:
  viewport.size=size
  var clear=Rect2(Vector2(size)*Vector2(.025,.025),Vector2(size)*Vector2(.95,.85))
  for side in [-1,1]:
   rider.position=Vector3(35-2*side,0,0)
   var target=Vector3(35+2*side,0,0)
   bow.position=target
   var windup=director.frame_for(rider.position,target,"windup",true,true,"lance")
   var release=director.frame_for(rider.position,target,"release",true,true,"lance")
   assert(side*windup.focus.x<side*release.focus.x and windup.anchor.z>0 and release.anchor.z>0)
   for shot in [windup,release]:
    camera.position=Director.anchor_for_view(shot.anchor,shot.focus,Vector2(size))
    camera.look_at(shot.focus);camera.fov=shot.lens
    for point in [rider.position+Vector3(-side*.94,0,0),rider.position+Vector3(-side*.64,3.18,0),target+Vector3(side*.88,0,0),target+Vector3.UP*2.90]:
     assert(clear.has_point(camera.unproject_position(point)),"Mounted preparation should leave room for hooves and the raised javelin")
   var preparation=director.shot(rider.position,target,"windup",true,true,.25,"lance",true)
   preparation.pause();preparation.custom_step(.26)
   assert(director.subject_coverage==Vector2(1,0))
   director.apply_frame()
   for point in [rider.position+Vector3(-side*.94,0,0),rider.position+Vector3(-side*.64,3.18,0)]:
    assert(clear.has_point(camera.unproject_position(point)))
   var flight=director.shot(rider.position,target,"release",true,true,.25,"lance")
   flight.pause();flight.custom_step(.26)
   assert(director.subject_coverage==Vector2.ONE)
 viewport.free()
 print("PASS: Jory’s javelin framing keeps the raised spear and hooves in view, isolates a critical draw against a bow, and reopens the lane on release")

func verify_focused_reveal(host: Control,veil: Control):
 var target=[Vector2.ZERO]
 var gradient=Transition.aperture_mask().gradient
 var layouts=0
 for dimensions in [Vector2(720,640),Vector2(720,960),Vector2(1280,720),Vector2(1440,900)]:
  host.size=dimensions
  for position in [Vector2(.50,.5),Vector2(.28,.44),Vector2(.72,.57),Vector2(-.2,1.3)]:
   target[0]=dimensions*position
   var motion=veil.reveal(1,func():return target[0]);motion.pause()
   assert(veil.revealing and veil.cover_alpha()==1 and veil.shade_alpha()==0)
   var expected=target[0].clamp(dimensions*.10,dimensions*.90)
   assert(veil.projected_focus().is_equal_approx(expected))
   var prior_center=1.0;var prior_corner=1.0
   for i in range(21):
    if i>0:motion.custom_step(.05)
    var aperture=veil.aperture_rect(veil.projected_focus())
    assert(aperture.encloses(Rect2(Vector2.ZERO,dimensions)))
    var radius=aperture.size.x*.5;var center=aperture.get_center()
    var corners=[Vector2.ZERO,dimensions,Vector2(0,dimensions.y),Vector2(dimensions.x,0)]
    var farthest: float=corners.map(func(corner):return corner.distance_to(center)).max()
    var foreground=veil.cover_alpha()
    var periphery=foreground+(1-foreground)*veil.shade_alpha()*gradient.sample(farthest/radius).a
    assert(foreground<=prior_center+.00001 and periphery<=prior_corner+.00001,"Fighters and far corners brighten steadily")
    if i==10:assert(foreground==0 and periphery>.10,"The combatants appear while the scene edges still carry the veil")
    prior_center=foreground;prior_corner=periphery
   assert(prior_center<.00001 and prior_corner<.00001)
   layouts+=1
 print("PASS: %s focused reveal layouts, bounded offscreen focus, opaque cuts and monotonic foreground and edge fades"%layouts)

func bounds_points(mesh: MeshInstance3D) -> Array:
 var points=[];var box=mesh.get_aabb()
 for i in range(8):points.append(mesh.to_global(box.get_endpoint(i)))
 return points

func verify_roster_framing():
 var viewport=SubViewport.new();viewport.size=Vector2i(1280,720);root.add_child(viewport)
 var world=Node3D.new();viewport.add_child(world)
 var view=Camera3D.new();world.add_child(view);view.current=true
 var host=Control.new();viewport.add_child(host)
 var veil=Transition.new();veil.configure(host)
 var gradient=Transition.aperture_mask().gradient;var strongest_subject_shade=0.0
 var painter=preload("res://scripts/fighters.gd").new();painter.batching_enabled=false
 var rules=preload("res://scripts/rules.gd").new();var samples=0;var entrance_samples=0
 var subjects=rules.roster.duplicate(true)
 for unit in subjects:unit.team="player"
 for job in painter.enemy_looks:
  var unit=rules.roster.filter(func(recruit):return recruit.job==job)[0].duplicate(true)
  unit.team="enemy";unit.id="enemy_camera_"+job;subjects.append(unit)
 for chapter in range(12):
  rules.chapter=chapter;rules.start_battle();subjects.append(rules.units.filter(func(unit):return unit.get("boss",false))[0].duplicate(true))
 for source in subjects:
  var unit=source.duplicate(true)
  var actor=painter.build(world,unit,Vector3.ZERO);actor.set_process(false);actor.pose_tween.kill()
  for side in [-1,1]:
   actor.rotation.y=side*PI/2
   for separation in [1.3,4.0]:
    actor.position=Vector3(side*separation*.5,0,0)
    var other=Vector3(-side*separation*.5,0,0)
    for phase in ["wide","windup","critical_windup","impact","critical_hit"]:
     actor.pose({"wide":"idle","windup":"windup","critical_windup":"critical_windup","impact":"strike","critical_hit":"critical_hit"}[phase],1).custom_step(1);actor.apply_constraints()
     var points=[]
     for gaze in [Vector2.ZERO,Vector2(-.32,-.45),Vector2(-.32,.45),Vector2(.32,-.45),Vector2(.32,.45)]:
      actor.bones.Gaze.rotation=Vector3(gaze.x,gaze.y,0)
      for mesh in actor.bones.Head.find_children("*","MeshInstance3D",true,false):points.append_array(bounds_points(mesh))
     actor.bones.Gaze.rotation=Vector3.ZERO
     for mesh in actor.find_children("Hoof" if actor.mounted else "Boot","MeshInstance3D",true,false):points.append_array(bounds_points(mesh))
     if phase=="wide":
      for partner_mounted in [false,true]:
       var final_frame=Director.frame_pair(actor.position,other,"wide",separation==4,actor.mounted or partner_mounted)
       for step in range(5):
        var entrance_frame=Director.entrance_frame(final_frame,step*.25)
        for size_value in [Vector2i(720,640),Vector2i(720,960),Vector2i(1024,640),Vector2i(1280,720),Vector2i(1440,900)]:
         viewport.size=size_value
         view.position=Director.anchor_for_view(entrance_frame.anchor,entrance_frame.focus,Vector2(size_value))
         view.look_at(entrance_frame.focus);view.fov=entrance_frame.lens
         host.size=Vector2(size_value)
         var height=1.25 if actor.mounted or partner_mounted else .95
         var pair=(actor.position+other)*.5+Vector3.UP*height
         var aperture=veil.aperture_rect(view.unproject_position(pair))
         for point in points:
          var screen=view.unproject_position(point)
          assert(screen.x>24 and screen.x<size_value.x-24 and screen.y>88 and screen.y<size_value.y-160,"Arena entrance keeps heads and soles clear across its full descending push")
          var alpha=gradient.sample(screen.distance_to(aperture.get_center())/(aperture.size.x*.5)).a
          strongest_subject_shade=maxf(strongest_subject_shade,alpha)
         entrance_samples+=1
     for partner_mounted in [false,true]:
      var frame=Director.frame_pair(actor.position,other,"windup" if phase=="critical_windup" else "impact" if phase=="critical_hit" else phase,separation==4,actor.mounted or partner_mounted)
      for size_value in [Vector2i(720,640),Vector2i(720,960),Vector2i(1024,640),Vector2i(1280,720),Vector2i(1440,900)]:
       viewport.size=size_value
       view.position=Director.anchor_for_view(frame.anchor,frame.focus,Vector2(size_value))
       view.look_at(frame.focus);view.fov=frame.lens
       assert(viewport.get_visible_rect().size==Vector2(size_value),"Projection uses actual test viewport dimensions")
       for point in points:
        var screen=view.unproject_position(point)
        assert(screen.x>24 and screen.x<size_value.x-24 and screen.y>88 and screen.y<size_value.y-160,"Live head/sole geometry clears screen edges, caption and HUD: "+unit.name+" "+phase+" "+str(side)+" "+str(separation)+" "+str(partner_mounted)+" "+str(size_value)+" "+str(screen))
       samples+=1
  actor.queue_free();await process_frame
 viewport.size=Vector2i(1280,720)
 var frame=Director.frame_pair(Vector3(-2,0,0),Vector3(2,0,0),"wide",true,false)
 view.position=frame.anchor;view.look_at(frame.focus);view.fov=frame.lens
 var near_height=view.unproject_position(Vector3(2,0,0)).y-view.unproject_position(Vector3(2,1.8,0)).y
 var far_height=view.unproject_position(Vector3(-2,0,0)).y-view.unproject_position(Vector3(-2,1.8,0)).y
 assert(near_height/720>.45 and near_height/720<.55 and near_height/far_height>1.4,"Ranged composition has a larger foreground silhouette and visible perspective depth")
 assert(strongest_subject_shade<=.18,"At its strongest the vignette keeps the roster’s heads and soles in its clear area: %s"%strongest_subject_shade)
 viewport.queue_free();await process_frame
 print("PASS: ",samples," recruit/enemy/commander head/sole layouts with five gaze orientations and ",entrance_samples," descending entrance layouts, both sides, mixed mounts, melee/ranged gaps and stronger foreground framing")

func verify_bow_orbits():
 var viewport=SubViewport.new();root.add_child(viewport)
 var world=Node3D.new();viewport.add_child(world)
 var view=Camera3D.new();world.add_child(view);view.current=true
 var director=Director.new();world.add_child(director);director.set_process(false)
 var left=ArcherFigure.new();var right=ArcherFigure.new();world.add_child(left);world.add_child(right)
 director.configure(view,[left,right])
 var samples=0;var minimum=INF
 for mounted in [false,true]:
  var envelope=Vector3(1.47,1.44,.45) if mounted else Vector3(.86,1.02,.38)
  var bounds=AABB(Vector3(-envelope.x,0,-envelope.z),envelope*2.0)
  for tiles in [2,3,4]:
   var spacing=Director.archery_spacing(tiles)
   left.position=Vector3(-spacing,0,0);right.position=Vector3(spacing,0,0)
   for size in [Vector2i(720,960),Vector2i(1024,640),Vector2i(1440,900),Vector2i(1920,1080)]:
    viewport.size=size
    director.establish(left.position,right.position,true,mounted)
    for pair in [[left,right,"bow"],[right,left,"bow"],[left,right,"magic"]]:
     for phase in ["windup","release","impact"]:
      var target_frame=director.frame_for(pair[0].position,pair[1].position,phase,true,mounted,pair[2])
      var distance=minf(director.anchor.distance_to(director.focus),target_frame.anchor.distance_to(target_frame.focus))
      var motion=director.shot(pair[0].position,pair[1].position,phase,true,mounted,.32,pair[2])
      motion.pause()
      for step in 17:
       motion.custom_step(.0 if step==0 else .02);director.apply_frame()
       assert(director.anchor.distance_to(director.focus)>distance-.004)
       for subject in [left,right]:
        for corner in 8:
         var screen=view.unproject_position(subject.position+bounds.get_endpoint(corner))
         var clearance=minf(screen.x,size.x-screen.x)
         assert(clearance>24.0,"Archery framing reserves both body silhouettes during the full orbit")
         minimum=minf(minimum,clearance)
       samples+=1
      if phase=="windup" and pair[2]=="bow":
       var shooter_height=view.unproject_position(pair[0].position).y-view.unproject_position(pair[0].position+Vector3.UP*1.8).y
       var target_height=view.unproject_position(pair[1].position).y-view.unproject_position(pair[1].position+Vector3.UP*1.8).y
       assert(shooter_height>target_height*1.15,"The ordinary draw favors the archer while keeping the target in the lane")
    for pair in [[left,right],[right,left]]:
     var receiver: Node3D=pair[1]
     var shot=director.shot(pair[0].position,receiver.position,"release",true,mounted,.32,"bow")
     shot.pause();shot.custom_step(.32);director.apply_frame()
     var head=receiver.position+Vector3.UP*(2.68 if mounted else 1.80)
     var wide_height=view.unproject_position(receiver.position).y-view.unproject_position(head).y
     shot=director.shot(pair[0].position,receiver.position,"bow_impact",true,mounted,.19,"bow")
     shot.pause()
     for step in 20:
      shot.custom_step(0.0 if step==0 else .01);director.apply_frame()
      var top=view.unproject_position(head)
      var feet=view.unproject_position(receiver.position)
      assert(top.x>24 and top.x<size.x-24 and top.y>24 and feet.y<size.y*.87)
      assert(view.position.z>0)
     var close_height=view.unproject_position(receiver.position).y-view.unproject_position(head).y
     assert(close_height>=wide_height*1.18,"Arrival scale %s at %s tiles, mounted %s, viewport %s"%[close_height/wide_height,tiles,mounted,size])
     assert(director.subject_coverage==(Vector2(0,1) if receiver==right else Vector2(1,0)))
    director.shot(left.position,right.position,"finish",true,mounted,.3,"bow")
    assert(not director.keep_ranged_pair)
 director.stop();viewport.free()
 print("PASS: %d continuous ranged frames with archers, including two/three/four-tile lanes, magical follow-up, mounted clearance and %0.1f px minimum horizontal margin"%[samples,minimum])
 print("PASS: landed bow hits move in on either receiver, including a rider and a narrow viewport, after the full release shot")

func verify_ranged_preparation(weapon: String,tem=false):
 var viewport=SubViewport.new();root.add_child(viewport)
 var view=Camera3D.new();viewport.add_child(view);view.current=true
 var director=Director.new();viewport.add_child(director);director.set_process(false)
 var left=WeaponFigure.new() if tem else ArcherFigure.new();var right=WeaponFigure.new() if tem else ArcherFigure.new()
 if tem:
  left.model=left;left.set_meta("company_art","recruit_tem")
  right.model=right;right.set_meta("company_art","recruit_tem")
 left.kind=weapon;right.kind=weapon
 viewport.add_child(left);viewport.add_child(right)
 director.configure(view,[left,right])
 var distances=[2.0] if weapon=="magic" else [Director.archery_spacing(2),Director.archery_spacing(3),Director.archery_spacing(4)]
 for distance in distances:
  left.position.x=-distance;right.position.x=distance
  for size in [Vector2i(720,960),Vector2i(1024,640),Vector2i(1440,900)]:
   viewport.size=size
   for mounted in [false,true]:
    for fighter in [left,right]:
     var target=right if fighter==left else left
     director.establish(fighter.position,target.position,true,mounted)
     var head=fighter.position+Vector3.UP*1.8
     var wide=view.unproject_position(fighter.position).y-view.unproject_position(head).y
     director.cut_to_ranged_preparation(fighter,target.position,mounted,.28)
     var approach=director.anchor-director.focus
     var motion=director.movement;motion.pause()
     var clear=Rect2(24,24,size.x-48,size.y*.82-24)
     for step in 15:
      motion.custom_step(0.0 if step==0 else .02);director.apply_frame()
      assert(clear.has_point(view.unproject_position(head)))
      assert(clear.has_point(view.unproject_position(fighter.position)))
      assert(view.position.z>0)
     var drawn=view.unproject_position(fighter.position).y-view.unproject_position(head).y
     assert(drawn>wide*(1.20 if weapon=="magic" else 1.45),
      "%s preparation scale %.3f at %s, mounted target %s"%[weapon,drawn/wide,size,mounted])
     if weapon=="bow":
      var draw=director.anchor-director.focus
      assert(absf(atan2(draw.x,draw.z))>absf(atan2(approach.x,approach.z))+.15)
      assert(signf(draw.x)==signf(target.position.x-fighter.position.x))
     assert(director.subject_coverage==(Vector2(1,0) if fighter==left else Vector2(0,1)))
     if weapon=="bow" and distance>=Director.archery_spacing(3):
      var start=view.position
      var flight_lane=director.shot(fighter.position,target.position,"release" if tem else "wide",true,mounted,.19,weapon)
      flight_lane.pause()
      assert(view.position==start,"The distant shot pulls back from the held draw")
      for step in range(19):
       flight_lane.custom_step(.01);director.apply_frame()
       assert(clear.has_point(view.unproject_position(head)))
       assert(clear.has_point(view.unproject_position(fighter.position)))
       assert(view.position.z>0,"The pullback stays on the same side of the action")
     else:director.cut_to_projectile_lane(fighter.position,target.position,mounted,weapon)
     assert(director.subject_coverage==Vector2.ONE and view.position.z>0)
     assert(clear.has_point(view.unproject_position(head)))
     assert(clear.has_point(view.unproject_position(target.position+Vector3.UP*(2.68 if mounted else 1.8))))
     if weapon=="bow" and distance>=Director.archery_spacing(3):
      var start_focus=director.focus
      var flight=director.shot(fighter.position,target.position,"bow_flight",true,mounted,.48,"bow")
      flight.pause()
      for step in range(24):
       flight.custom_step(.02);director.apply_frame()
       assert(view.position.z>0 and director.subject_coverage==Vector2.ONE)
       for figure in [fighter,target]:
        assert(clear.has_point(view.unproject_position(figure.position)))
        assert(clear.has_point(view.unproject_position(figure.position+Vector3.UP*(2.68 if mounted else 1.8))))
      var along=signf(target.position.x-fighter.position.x)
      assert((director.focus.x-start_focus.x)*along>distance*(.17 if tem else .29))
      assert(view.unproject_position(target.position+Vector3.UP).distance_to(Vector2(size)*.5)<size.x*.24)
 director.stop();viewport.free()
 print("PASS: closer %s preparations in both directions at three resolutions, with the full flight lane restored on release"%("Tem bow" if tem else weapon))

func verify_staff_shots():
 var viewport=SubViewport.new();root.add_child(viewport)
 var view=Camera3D.new();viewport.add_child(view);view.current=true
 var director=Director.new();viewport.add_child(director);director.set_process(false)
 var healer=StaffFigure.new();var patient=StaffFigure.new();patient.kind="lance"
 viewport.add_child(healer);viewport.add_child(patient)
 director.configure(view,[healer,patient],true)
 var samples=0;var minimum=INF
 for direction in [-1,1]:
  healer.position=Vector3(35-direction*2,0,0);patient.position=Vector3(35+direction*2,0,0)
  healer.crystal=Vector3(-direction*1.35,1.96,.35)
  for mounted in [false,true]:
   var extent=Vector3(1.49,1.48,.67) if mounted else Vector3(1.05,1.13,.66)
   var bounds=AABB(Vector3(-extent.x,0,-extent.z),extent*2)
   for dimensions in [Vector2i(720,960),Vector2i(1024,640),Vector2i(1440,900),Vector2i(1920,1080)]:
    viewport.size=dimensions;director.establish(healer.position,patient.position,true,mounted)
    for phase in ["invoke","blessing","wide"]:
     var motion=director.shot(healer.position,patient.position,phase,true,mounted,.28)
     motion.pause()
     for step in 15:
      motion.custom_step(.0 if step==0 else .02);director.apply_frame()
      assert(view.position.z>0 and not view.is_position_behind(healer.socket_position("projectile")))
      for figure in [healer,patient]:
       for corner in 8:
        var pixel=view.unproject_position(figure.global_position+bounds.get_endpoint(corner))
        minimum=minf(minimum,minf(pixel.x,dimensions.x-pixel.x))
      var crystal=view.unproject_position(healer.socket_position("projectile"))
      assert(crystal.x>24 and crystal.x<dimensions.x-24)
      assert(view.unproject_position(patient.global_position).y<dimensions.y-145)
      samples+=1
 assert(minimum>24,"Staff shots retain both silhouettes through the cast and response")
 director.stop();viewport.free()
 print("PASS: %d continuous staff frames from both sides, including mounted and portrait cases, staff crystal and %0.1f px minimum margin"%[samples,minimum])

func verify_charter_treatment():
 var viewport=SubViewport.new();root.add_child(viewport)
 var view=Camera3D.new();viewport.add_child(view);view.current=true
 var director=Director.new();viewport.add_child(director);director.set_process(false)
 var healer=StaffFigure.new();var patient=StaffFigure.new();patient.kind="lance"
 viewport.add_child(healer);viewport.add_child(patient)
 director.configure(view,[healer,patient],true)
 for direction in [-1,1]:
  healer.position=Vector3(35-direction*2,0,0);patient.position=Vector3(35+direction*2,0,0)
  healer.crystal=Vector3(-direction*.65,2.22,.16)
  for dimensions in [Vector2i(720,960),Vector2i(1024,640),Vector2i(1440,900)]:
   viewport.size=dimensions;director.establish(healer.position,patient.position,true)
   var wide_height=actor_height(view,healer.position)
   # An adjacent standing treatment puts the pair within conversational reach.
   healer.position.x=35-direction*1.4;patient.position.x=35+direction*1.4
   director.establish(healer.position,patient.position,true)
   assert(actor_height(view,healer.position)>wide_height*1.10)
   for subject in [healer,patient]:
    for height in [.05,1.82]:assert(projects_inside(view,subject.position+Vector3.UP*height,dimensions))
   director.cut_to_staff_speaker(healer.position,patient.position,false)
   assert(director.subject_coverage==Vector2(1,0) and view.position.z>0)
   assert(projects_inside(view,healer.socket_position("projectile"),dimensions))
   director.cut_to_staff_speaker(healer.position,patient.position,true)
   assert(director.subject_coverage==Vector2(0,1) and view.position.z>0)
   assert(projects_inside(view,patient.position+Vector3.UP*1.82,dimensions))
   healer.position.x=35-direction*2;patient.position.x=35+direction*2
   director.establish(healer.position,patient.position,true)
   var motion=director.shot(healer.position,patient.position,"gesture",true,false,.28)
   motion.pause()
   for step in 16:
    motion.custom_step(.02);director.apply_frame()
    assert(view.position.z>0 and projects_inside(view,healer.socket_position("projectile"),dimensions))
   assert(director.subject_coverage.is_equal_approx(Vector2(1,0)))
   assert(actor_height(view,healer.position)>wide_height*1.30)
   assert(projects_inside(view,healer.position+Vector3.UP,dimensions))
   director.cut_to_staff_seal(healer.position,patient.position)
   assert(director.subject_coverage==Vector2(0,1) and view.position.z>0)
   for height in [.05,1,1.82]:assert(projects_inside(view,patient.position+Vector3.UP*height,dimensions))
   var ground=view.unproject_position(patient.position)
   assert(ground.y<dimensions.y*.87)
   var return_shot=director.shot(healer.position,patient.position,"wide",true,false,.2)
   return_shot.pause();return_shot.custom_step(.21);director.apply_frame()
   assert(director.subject_coverage.is_equal_approx(Vector2.ONE))
   assert(projects_inside(view,healer.socket_position("projectile"),dimensions))
   var revival_shot=director.shot(healer.position,patient.position,"revival_gesture",true,false,.28)
   revival_shot.pause()
   for step in 15:
    revival_shot.custom_step(.0 if step==0 else .02);director.apply_frame()
    assert(director.subject_coverage==Vector2.ONE)
    assert(projects_inside(view,healer.socket_position("projectile"),dimensions))
    assert(projects_inside(view,patient.position+Vector3(.84*direction,.36,0),dimensions),"The wounded patient stays visible through preparation")
   director.establish(healer.position,patient.position,true,true)
   director.cut_to_staff_seal(healer.position,patient.position,.96,true,true)
   director.movement.pause()
   for step in 25:
    director.movement.custom_step(0.0 if step==0 else .04);director.apply_frame()
    assert(director.subject_coverage==Vector2(0,1) and view.position.z>0)
    for offset in [Vector3(-1.26,.08,0),Vector3(1.26,.08,0),Vector3(0,2.91,0)]:
     assert(projects_inside(view,patient.position+offset,dimensions),"Mounted treatment retains the hooves and the rider's head through the rise")
    assert(view.unproject_position(patient.position).y<dimensions.y*.86)
 director.stop();viewport.free()
 print("PASS: both Charter treatment angles keep the staff crown in view, frame standing and mounted recipients from floor to face, and restore the wide shot at desktop and portrait sizes")

func actor_height(view: Camera3D,position: Vector3) -> float:
 return view.unproject_position(position).y-view.unproject_position(position+Vector3.UP*1.82).y

func projects_inside(view: Camera3D,point: Vector3,dimensions: Vector2i) -> bool:
 return not view.is_position_behind(point) and Rect2(Vector2.ZERO,Vector2(dimensions)).grow(-12).has_point(view.unproject_position(point))

func verify_live_portrait():
 var viewport=SubViewport.new();viewport.size=Vector2i(1024,640);viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED
 root.add_child(viewport)
 var app=load("res://main.tscn").instantiate();app.settings_path="";app.save_path="/private/tmp/poem-portrait-combat-%d.json"%Time.get_ticks_usec()
 viewport.add_child(app);await process_frame
 app.game.start_battle();app.make_map();app.show_battle()
 var attacker=app.game.living("player").filter(func(unit):return unit.id=="sera")[0]
 var target=app.game.living("enemy")[0]
 attacker.item="longbow";app.game.normalize_equipment(attacker)
 attacker.x=6;attacker.y=4;target.x=9;target.y=4
 app.refresh_pieces()
 var events=app.game.combat(attacker,target);assert(not events.is_empty())
 var tactical=app.map_navigation.capture_view()
 var saved=app.game.save_data("battle").duplicate(true)
 var rng=app.game.rng.state
 var reached=[0]
 var verify_resize=func():
  while not app.ui.has_node("CombatHUD"):await process_frame
  var director=app.stage.get_children().filter(func(child):return child is Director)[0]
  for size_value in [Vector2i(720,960),Vector2i(720,640),Vector2i(1440,900)]:
   viewport.size=size_value;await process_frame;await process_frame
   var aspect_anchor=Director.anchor_for_view(director.anchor,director.focus,Vector2(size_value))+Vector3(director.shake_offset.x,director.shake_offset.y,0)
   var expected=director.fit_combat_pair(aspect_anchor,Vector2(size_value))
   assert(app.camera.position.is_equal_approx(expected) and is_equal_approx(app.camera.fov,director.lens))
   if size_value.x>=size_value.y*Director.MIN_SHOT_ASPECT:
    assert(Director.anchor_for_view(director.anchor,director.focus,Vector2(size_value))==director.anchor,"Wide displays retain the original authored shot")
   else:
    assert(expected.distance_to(director.focus)>director.anchor.distance_to(director.focus),"Narrow views pull back along the lens while retaining its field of view")
    for fighter in director.subjects:
     var plain=Rect2(Vector2(24,88),Vector2(size_value.x-48,size_value.y-248))
     assert(plain.has_point(app.camera.unproject_position(fighter.socket_position("gaze"))),"Both actual faces stay inside the clear portrait frame")
   reached[0]+=1
 verify_resize.call()
 await app.cinematic(attacker,target,events)
 assert(reached[0]==3 and app.map_navigation.capture_view()==tactical,"Resizing an active arena preserves the exact saved tactical camera")
 assert(app.game.save_data("battle")==saved and app.game.rng.state==rng,"Camera resize cannot change campaign state")
 await Shutdown.dispose(app);viewport.queue_free();await process_frame
 print("PASS: narrow arena framing updates during a real ranged exchange and restores the exact tactical camera")
