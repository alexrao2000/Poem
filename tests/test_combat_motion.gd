extends SceneTree
const Actor=preload("res://scripts/fighter_actor.gd")
const Trail=preload("res://scripts/combat_trail.gd")
const Impact=preload("res://scripts/combat_impact.gd")
const MapImpact=preload("res://scripts/map_impact.gd")
const Projectile=preload("res://scripts/combat_projectile.gd")
const Blades=preload("res://scripts/weapon_blades.gd")
const HitStop=preload("res://scripts/combat_hit_stop.gd")

func _initialize():call_deferred("run")

func make_actor(mounted=false):
 var actor=Actor.new();root.add_child(actor);actor.mounted=mounted;actor.set_process(false)
 for key in ["Body","Head","Arm","Elbow","LeftArm","LeftElbow","LeftLeg","RightLeg","LeftKnee","RightKnee","HorseLeg0","HorseLeg1","HorseLeg2","HorseLeg3"]:
  var joint=Node3D.new();actor.add_child(joint);actor.register_bone(key,joint)
 if mounted:
  for key in ["HorseHead","HorseTail"]:
   var joint=Node3D.new();actor.add_child(joint);actor.register_bone(key,joint)
 return actor

func verify_blades():
 for entry in [[Blades.sword(),-1.075],[Blades.spear(),-1.62],[Blades.axe(),-.97]]:
  var mesh=entry[0];var arrays=mesh.surface_get_arrays(0);var vertices=arrays[Mesh.ARRAY_VERTEX];var normals=arrays[Mesh.ARRAY_NORMAL];var edges={}
  assert(mesh.get_aabb().size.y>.025,"Blade has real thickness")
  assert(is_equal_approx(mesh.get_aabb().position.z,entry[1]),"Blade retains original reach")
  for i in range(0,vertices.size(),3):
   var cross=(vertices[i+1]-vertices[i]).cross(vertices[i+2]-vertices[i])
   assert(cross.length()>.000001,"No degenerate steel faces")
   assert(cross.normalized().dot(normals[i])<-.999,"Normals face outward from clockwise Godot triangles")
   for j in range(3):
    var a=str(vertices[i+j].snapped(Vector3.ONE*.000001));var b=str(vertices[i+(j+1)%3].snapped(Vector3.ONE*.000001))
    var edge=a+":"+b if a<b else b+":"+a
    edges[edge]=edges.get(edge,0)+1
  for count in edges.values():assert(count==2,"Every blade edge is shared by two faces, with no open seams")

func verify_pose_timing():
 var actor=make_actor()
 for weapon in ["sword","axe","lance","bow","magic","staff"]:
  actor.kind=weapon
  for preparation in ["windup","critical_windup"]:
   actor.pose(preparation,1).custom_step(1);var start=actor.bones.Body.rotation
   var motion=actor.pose("strike",1);motion.custom_step(.25);var quarter=actor.bones.Body.rotation
   motion.custom_step(.25);var half=actor.bones.Body.rotation;motion.custom_step(.5);var end=actor.bones.Body.rotation
   var distance=start.distance_to(end)
   assert(quarter.distance_to(start)/distance<.10 and half.distance_to(start)/distance>.20 and half.distance_to(start)/distance<.30,"Strike accelerates from preparation instead of slowing into its contact pose")
 for reaction in ["hit","critical_hit"]:
  actor.pose("idle",1).custom_step(1);var start=actor.bones.Body.rotation
  var motion=actor.pose(reaction,.12);motion.custom_step(.035);var early=actor.bones.Body.rotation
  motion.custom_step(.085);var end=actor.bones.Body.rotation
  var share=early.distance_to(start)/end.distance_to(start)
  assert(share>.60 and share<.70,"The actual pre-hit-stop delay captures a readable majority of the recoil")
 actor.queue_free()

func run():
 verify_blades()
 verify_pose_timing()
 var held=make_actor();held.set_process(true)
 var other=make_actor();other.process_mode=Node.PROCESS_MODE_ALWAYS
 var free_motion=Node3D.new();root.add_child(free_motion)
 var drift=free_motion.create_tween();drift.tween_property(free_motion,"position:x",1.0,.3)
 held.pose("hit",.3).custom_step(.04);drift.custom_step(.04)
 var hold=HitStop.new();root.add_child(hold);hold.play([held,other,held],.15)
 # Inspect frozen actors across real frames without racing a short expiry.
 # Automatic restoration is exercised separately below with an active timer.
 hold.motion.pause()
 var frozen=held.bone("Body").rotation;var clock=held.elapsed;var outside=free_motion.position.x
 for frame in range(3):await process_frame
 assert(held.bone("Body").rotation==frozen and held.elapsed==clock,"Hit stop freezes pose tweens and procedural breathing")
 assert(free_motion.position.x>outside and Engine.time_scale==1.0,"Camera/effects and the shared clock continue during local hit stop")
 hold.queue_free();await process_frame
 assert(held.process_mode==Node.PROCESS_MODE_INHERIT and other.process_mode==Node.PROCESS_MODE_ALWAYS,"Early cleanup restores each actor's original processing mode")
 for frame in range(3):await process_frame
 assert(held.elapsed>clock and held.bone("Body").rotation!=frozen,"Pose motion resumes after cancellation")
 hold=HitStop.new();root.add_child(hold)
 await hold.play([held,other],.02).finished
 assert(held.can_process() and other.can_process(),"Completed hit stop restores both actors")
 assert(HitStop.duration_for({"hit":false,"damage":0,"crit":false})==0 and HitStop.duration_for({"hit":true,"damage":0,"crit":false})==0,"Misses and blocked hits never freeze actors")
 assert(HitStop.duration_for({"hit":true,"damage":1,"crit":true})>HitStop.duration_for({"hit":true,"damage":1,"crit":false}),"Critical contacts have a longer accent")
 held.queue_free();other.queue_free();free_motion.queue_free()
 var walker=make_actor()
 var advance=walker.pose("advance",.04)
 walker.position.z-=.3;walker._process(.07)
 assert(is_zero_approx(walker.bone("LeftLeg").rotation.x),"Approach retains the starting stance before its blend advances")
 await advance.finished;walker._process(0)
 var gait=walker.bone("LeftLeg").rotation.x
 assert(absf(gait-walker.bone("RightLeg").rotation.x)>.2,"The completed entry blend separates the legs into their distance-driven stride")
 walker._process(.07)
 assert(is_equal_approx(walker.bone("LeftLeg").rotation.x,gait),"Stationary pose processing cannot overwrite locomotion joints")
 await walker.pose("idle",.01).finished
 assert(is_equal_approx(walker.bone("LeftLeg").rotation.x,-.14),"Idle owns legs after locomotion ends")
 await walker.pose("windup",.01).finished
 var sword_windup=walker.bone("Arm").rotation
 walker.kind="axe";await walker.pose("windup",.01).finished
 assert(not walker.bone("Arm").rotation.is_equal_approx(sword_windup),"Axes have distinct overhead preparation")
 for weapon in ["sword","axe","lance","bow","magic","staff"]:
  walker.kind=weapon
  await walker.pose("windup",.01).finished
  var normal_body=walker.bone("Body").rotation;var normal_head=walker.bone("Head").rotation
  await walker.pose("critical_windup",.01).finished
  assert(walker.bone("Body").rotation!=normal_body or walker.bone("Head").rotation!=normal_head,"Critical preparation has distinct body language for every weapon")
 await walker.pose("hit",.01).finished
 var normal_recoil=walker.bone("Body").rotation.length()
 await walker.pose("critical_hit",.01).finished
 assert(walker.bone("Body").rotation.length()>normal_recoil*1.5,"A critical contact has a stronger body reaction than an ordinary hit")
 var rider=make_actor(true)
 await rider.pose("advance",.01).finished;rider.position.z-=.3;rider._process(.09)
 assert(absf(rider.bone("HorseLeg0").rotation.x-rider.bone("HorseLeg2").rotation.x)>.2,"Opposing horse legs separate into their distance-driven gait")
 await rider.pose("idle",.01).finished
 for i in range(4):assert(rider.bone("HorseLeg"+str(i)).rotation.is_zero_approx(),"Horse returns to a standing pose")
 assert(is_equal_approx(rider.bone("LeftLeg").rotation.x,.85),"Rider remains seated")
 assert(is_equal_approx(rider.bone("RightKnee").rotation.x,-1.25),"Seated knees bend backward")
 assert(is_equal_approx(rider.socket_position("impact").y-walker.socket_position("impact").y,.75),"Mounted impacts follow the rider")
 assert(is_equal_approx(rider.socket_position("projectile").y-walker.socket_position("projectile").y,.75),"Mounted projectile launch follows the rider")
 var trails=[]
 for weapon in ["sword","lance","axe"]:
  for direction in [-1.0,1.0]:
   var trail=Trail.new();root.add_child(trail);trail.start(Vector3.ZERO,weapon,direction,true);trails.append(weakref(trail))
   var mesh=trail.get_node("Stroke").mesh
   assert(mesh.get_surface_count()==1 and mesh.get_aabb().size.x>.5,"Every weapon produces a visible stroke")
 await create_timer(.3).timeout
 for trail in trails:assert(trail.get_ref()==null,"Transient strokes release their nodes")
 var camera=Camera3D.new();root.add_child(camera);camera.position=Vector3(4,3,7)
 var impacts=[];var normal_vertices=0
 for event in [{"damage":7,"crit":false,"hit":true},{"damage":21,"crit":true,"hit":true},{"damage":0,"crit":false,"hit":false}]:
  var effect=Impact.new();root.add_child(effect);effect.configure(Vector3(2,1,0),event,camera);impacts.append(weakref(effect))
  assert(effect.amount.text==(str(event.damage) if event.hit else "MISS"),"Impact numbers reflect the resolved event")
  assert(effect.guard==null,"Damaging hits and misses never display a guard ring")
  var contact_light=effect.get_node_or_null("ContactLight")
  assert((contact_light!=null)==event.crit,"Only a physical critical hit casts local light")
  if contact_light!=null:assert(contact_light.light_color.is_equal_approx(Color("ffca76").lerp(Color.WHITE,.3)))
  if event.hit:
   var vertices=effect.burst.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size()
   if event.crit:assert(vertices>normal_vertices,"Critical adds angular forks to the spark burst")
   else:normal_vertices=vertices
   var direction=(camera.position-effect.plane.global_position).normalized()
   assert((-effect.plane.global_basis.z).dot(direction)>.999,"Contact burst faces the shot camera")
   assert(effect.glow.material_override.blend_mode==BaseMaterial3D.BLEND_MODE_ADD,"Glow is local and additive")
  else:assert(effect.plane==null,"Misses never show a damaging contact burst")
 await create_timer(.35).timeout
 for reference in impacts:
  var effect=reference.get_ref();assert(effect!=null and effect.amount.modulate.a>0,"Damage remains readable after the initial flash")
  assert(not effect.has_node("ContactLight"),"The brief lighting clears first")
  if effect.glow!=null:assert(effect.glow.material_override.albedo_color.a==0,"Bright contact fades promptly")
 await create_timer(.35).timeout
 for effect in impacts:assert(effect.get_ref()==null,"Impact geometry and number release together")
 var blocked=Impact.new();root.add_child(blocked);blocked.configure(Vector3.ZERO,{"hit":true,"damage":0,"crit":false},camera)
 var map_guard=MapImpact.new();root.add_child(map_guard)
 map_guard.contact(Vector3.ZERO,camera,{"hit":true,"damage":0,"crit":false}).pause()
 assert(blocked.guard.mesh==map_guard.guard.mesh,"Map and arena guard rings share immutable geometry")
 assert(blocked.guard.material_override!=map_guard.guard.material_override)
 assert(blocked.amount.text=="NO DAMAGE" and blocked.burst==null,"Armor stopping a hit has a distinct label without damaging sparks")
 assert(blocked.glow.mesh.size.x==.5,"Blocked contact uses a restrained glint")
 assert(blocked.guard!=null and blocked.guard.get_parent()==blocked.plane and blocked.elemental==null,"Zero damage uses camera-facing guard rings without damaging spell effects")
 var guard_vertices=blocked.guard.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
 assert(guard_vertices.size()==240)
 for i in range(0,guard_vertices.size(),3):
  assert((guard_vertices[i+1]-guard_vertices[i]).cross(guard_vertices[i+2]-guard_vertices[i]).length()>.000001,"Every guard band triangle has visible area")
  for j in 3:assert(guard_vertices[i+j].length()<=.3401 and absf(guard_vertices[i+j].z)<.00001,"Guard bands stay inside their restrained contact footprint")
 blocked.motion.pause();blocked.motion.custom_step(.12)
 assert(blocked.guard.scale.x>.65 and blocked.guard.scale.x<1.25 and blocked.guard.material_override.albedo_color.a>0)
 blocked.motion.custom_step(.13)
 assert(is_zero_approx(blocked.guard.material_override.albedo_color.a) and blocked.amount.modulate.a>0,"Guard rings fade before the result text")
 assert(map_guard.guard.material_override.albedo_color.a==1,"Fading one guard leaves the other guard visible")
 map_guard.free()
 blocked.queue_free()
 var shapes={}
 for critical in [false,true]:
  for spell in ["","ember","gale","thunder","neutral"]:
   var spark=Impact.burst_mesh(critical,spell)
   assert(spark==Impact.burst_mesh(critical,spell))
   shapes[spark]=true
  for index in 24:assert(Impact.burst_mesh(critical,"fallback_"+str(index))==Impact.burst_mesh(critical,"neutral"))
 assert(shapes.size()==10,"Each distinct contact palette and critical shape is reused")
 var event={"hit":true,"damage":21,"crit":true}
 var map_sparks=MapImpact.new();root.add_child(map_sparks)
 var close_sparks=Impact.new();root.add_child(close_sparks)
 map_sparks.contact(Vector3.ZERO,camera,event,"gale").pause()
 close_sparks.configure(Vector3.ZERO,event,camera,"gale");close_sparks.motion.pause()
 assert(map_sparks.burst.mesh==close_sparks.burst.mesh and map_sparks.burst.material_override!=close_sparks.burst.material_override)
 close_sparks.motion.custom_step(.29)
 assert(is_zero_approx(close_sparks.burst.material_override.albedo_color.a) and map_sparks.burst.material_override.albedo_color.a==1)
 close_sparks.free();map_sparks.free()
 print("PASS: ten shared spark shapes and a guard mesh, fallback reuse, independent tactical and close-up fades")
 camera.queue_free()
 var fighters=load("res://scripts/fighters.gd").new();var rules=load("res://scripts/rules.gd").new()
 var stage=Node3D.new();root.add_child(stage)
 stage.position=Vector3(35,0,0);stage.rotation=Vector3(.1,.42,.07);stage.scale=Vector3.ONE*1.3
 for weapon in ["bow","lance","magic"]:
  for direction in [-1,1]:
   var from=Vector3(35,1.2 if direction>0 else 1.95,0);var to=Vector3(35+direction*4,1.85 if direction>0 else 1.1,0)
   var shot=Projectile.new();stage.add_child(shot);shot.launch(from,to,weapon,2).kill();shot.set_process(false)
   for t in [0.0,.5,1.0]:
    shot.progress=t;shot._process(0)
    assert(shot.global_position.distance_to(shot.point_at(t))<.0001,"Projectile path uses world-space sockets beneath transformed stages")
    var tangent=shot.destination-shot.origin+Vector3.UP*cos(t*PI)*PI*shot.arc
    assert((-shot.body.global_basis.z).dot(tangent.normalized())>.999,"Arrow and spear tips follow actual flight direction")
    if t==.5:assert(shot.global_position.y>shot.origin.lerp(to,.5).y,"Ranged shot follows a restrained arc")
    if weapon in ["bow","lance"]:
     var tip=shot.body.get_node("Tip")
     var lead=tip.to_global(Vector3(0,0,tip.mesh.get_aabb().position.z))
     assert(lead.distance_to(shot.point_at(t))<.0001,"Actual leading vertex stays on the flight path, without overshooting contact")
     if t==0:assert(shot.body.get_child(0).global_position.distance_to(from)<.1,"Physical shaft launches near the animated grip")
   assert(shot.global_position.distance_to(to)<.0001,"Projectile reaches mounted or infantry impact socket")
   if weapon=="magic":assert(shot.wake!=null and shot.wake.visible and shot.wake.mesh.get_surface_count()==1,"Magic leaves one continuous bounded trailing wake")
   shot.queue_free()
 for weapon in ["bow","lance"]:
  for direction in [-1,1]:
   for distance in [1.5,4.0]:
    var from=Vector3(35,1.95 if direction<0 else 1.2,0)
    var target=from+Vector3(direction*distance,-.65 if direction<0 else .65,0)
    var miss=Projectile.new();stage.add_child(miss);miss.launch(from,target,weapon,1,"",{},true).kill();miss.set_process(false)
    assert(miss.travel_end>1 and miss.travel_end<=1.35,"Missed physical flights have a bounded follow-through")
    assert(miss.destination==target and miss.point_at(1).distance_to(target)<.0001,"The original aim point and contact time remain fixed")
    var arrival=(miss.point_at(1)-miss.point_at(.999)).normalized()
    var departing=(miss.point_at(1.001)-miss.point_at(1)).normalized()
    assert(arrival.dot(departing)>.9999,"Overflight leaves the arrival arc without a direction discontinuity")
    for t in [1.0,(1.0+miss.travel_end)*.5,miss.travel_end]:
     miss.progress=t;miss._process(0)
     var tip=miss.body.get_node("Tip")
     var lead=tip.to_global(Vector3(0,0,tip.mesh.get_aabb().position.z))
     assert(lead.distance_to(miss.point_at(t))<.0001 and (-miss.body.global_basis.z).dot(departing)>.999,"The actual arrow/spear tip follows the continuation tangent")
    assert(miss.global_position.distance_to(target)>.1 and miss.global_position.distance_to(target)<=.901,"Miss flies past the target by a visible bounded distance")
    miss.queue_free()
 var final_shot=Projectile.new();stage.add_child(final_shot);var reference=weakref(final_shot)
 await final_shot.launch(Vector3.ZERO,Vector3.RIGHT*4,"bow",.02).finished
 await process_frame;assert(reference.get_ref()==null,"Completed flight releases its meshes")
 stage.transform=Transform3D.IDENTITY
 var coats=[];fighters.batching_enabled=false
 for id in ["bram","una","elian"]:
  var unit=rules.roster.filter(func(u):return u.id==id)[0].duplicate(true);unit.team="player"
  var actor=fighters.build(stage,unit,Vector3.ZERO);actor.set_process(false)
  var coat=actor.get_node("Horse/HorseBody").material_override.albedo_color
  assert(coat==Color(actor.get_meta("mount_appearance").coat) and coat not in coats,"Mounted recruits retain distinct coats matching their map identities")
  coats.append(coat)
  var head=actor.bone("HorseHead");var tail=actor.bone("HorseTail")
  fighters.batch_rig(actor)
  assert(head==actor.bone("HorseHead") and tail==actor.bone("HorseTail"),"Mounted details retain head/tail joints after batching")
  var origin=actor.position;actor.elapsed=.4;actor._process(0)
  assert(absf(tail.rotation.z)>.02 and absf(head.rotation.x)>.005 and actor.position==origin,"Secondary mount motion animates without moving the tactical actor")
  actor.queue_free()
 fighters.batching_enabled=false
 for job in ["Vanguard","Knight","Ranger","Arcanist","Warden","Corsair","Duelist"]:
  var unit=rules.roster.filter(func(u):return u.job==job)[0].duplicate(true);unit.team="player"
  var actor=fighters.build(stage,unit,Vector3.ZERO);actor.set_process(false)
  for pose in ["idle","windup","critical_windup","critical_throw_windup","strike","recover","guard","hit","critical_hit","evade","down"]:
   await actor.pose(pose,.001).finished
   var lowest=INF
   for side in ["LeftFoot","RightFoot"]:
    var boot=actor.bone(side).get_node("Boot")
    for vertex in boot.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:lowest=minf(lowest,(boot.global_transform*vertex).y)
   assert(lowest>=-.001 and lowest<.018,"Every infantry pose keeps a supporting boot on the ground without sinking")
   var body_shift=actor.bone("Body").position.y-actor.rest.Body.position.y
   for side in ["LeftLeg","RightLeg"]:assert(is_equal_approx(actor.bone(side).position.y-actor.rest[side].position.y,body_shift),"Pelvis and legs lower together instead of disconnecting")
  actor.queue_free()
 fighters.batching_enabled=true
 for recruit in rules.roster.filter(func(unit):return unit.weapon=="bow"):
  for direction in [-1,1]:
   var unit=recruit.duplicate(true);unit.team="player"
   var archer=fighters.build(stage,unit,Vector3.ZERO);archer.rotation.y=-direction*PI/2
   var target=Vector3(direction*4,1.85 if direction<0 else 1.1,0);archer.aim_at(target)
   await archer.pose("idle",.01).finished
   var drawing=archer.pose("critical_windup",.12)
   while drawing.is_running():
    await process_frame
    var nock=archer.bone("NockedArrow").to_global(Vector3(0,0,Projectile.ARROW_LENGTH*.5))
    var hand=archer.bone("LeftElbow").to_global(Vector3(0,-.29,0))
    assert(hand.distance_to(nock)<.005,"Drawing hand stays on the nock throughout the aimed windup")
   archer._process(0)
   assert(archer.bow_draw==1,"Windup draws the bowstring")
   var weapon=archer.bone("Weapon")
   assert((-weapon.global_basis.z).normalized().dot(weapon.global_position.direction_to(target))>.999,"Bow and nocked shaft aim at infantry or mounted contact height")
   for draw in [0.0,.5,1.0]:
    archer.bow_draw=draw;archer.apply_constraints()
    var tail=archer.bone("NockedArrow").to_global(Vector3(0,0,Projectile.ARROW_LENGTH*.5))
    for i in range(2):
     var string=archer.bone("BowStringTop" if i==0 else "BowStringBottom")
     assert(string.to_global(Vector3(0,-.5,0)).distance_to(tail)<.0001,"Both string halves meet the actual arrow nock through the full draw")
     var tip=weapon.to_global(Vector3(0,.45 if i==0 else -.45,.22))
     assert(string.to_global(Vector3(0,.5,0)).distance_to(tip)<.0001,"String endpoints remain attached to the bow tips after rig batching")
   await archer.pose("strike",.01).finished;archer._process(0)
   assert(archer.bow_draw==0,"Release unloads the string")
   assert(archer.bow_hand_weight==0,"Drawing hand lets go rather than following the string forward")
   var shaft=archer.bone("NockedArrow");var from=archer.socket_position("projectile")
   var flight=Projectile.new();stage.add_child(flight);flight.launch(from,target,"bow",1).kill()
   var held_tip=from;var forward=from.direction_to(target);var furthest=-INF
   for part in shaft.find_children("*","MeshInstance3D",true,false):
    for vertex in part.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
     var point=part.to_global(vertex);var extent=(point-from).dot(forward)
     if extent>furthest:furthest=extent;held_tip=point
   assert(flight.global_position.distance_to(held_tip)<.001,"Flying arrow continues from the held arrow tip without a release jump")
   flight.queue_free();archer.queue_free()
 for job in ["Ranger","Arcanist","Knight","Rider"]:
  var unit=rules.roster.filter(func(u):return u.job==job)[0].duplicate(true);unit.team="player"
  var actor=fighters.build(stage,unit,Vector3.ZERO);actor.rotation.y=-PI/2
  await actor.pose("idle",.01).finished;var resting=actor.socket_position("projectile")
  if unit.weapon=="bow":assert(actor.bone("NockedArrow").visible and actor.bone("NockedArrow").get_parent()==actor.bone("Weapon"),"Ready archer holds an arrow attached to the bow after batching")
  await actor.pose("throw" if unit.weapon=="lance" else "strike",.01).finished
  var release=actor.socket_position("projectile")
  var source=actor.bone("RightHand").global_position if unit.weapon=="magic" else actor.bone("Weapon").global_position
  assert(release.x>.3 and release.distance_to(source)<.25,"Ranged release follows the free casting hand or held weapon instead of spawning from the torso")
  assert(release.distance_to(resting)>.1,"Release socket follows pose changes")
  if job=="Rider":assert(release.y>1.8,"Mounted throw launches from the rider's hand")
  actor.release_projectile()
  assert(actor.bone("Weapon").visible==(unit.weapon!="lance"),"Thrown spear leaves the hand; bows and books stay held")
  if unit.weapon=="bow":assert(not actor.bone("NockedArrow").visible,"Arrow leaves the bow at projectile release")
  await actor.pose("recover",.01).finished
  assert(actor.bone("Weapon").visible==(unit.weapon!="lance"),"Thrown spear stays absent throughout recovery")
  if unit.weapon=="bow":assert(not actor.bone("NockedArrow").visible and actor.bow_hand_weight==0,"Archer finishes releasing before reloading")
  await actor.pose("idle",.01).finished
  assert(actor.bone("Weapon").visible,"Ready stance restores a reusable thrown weapon")
  if unit.weapon=="bow":assert(actor.bone("NockedArrow").visible,"Archer reloads before a counter or follow-up")
  actor.queue_free()
 for job in ["Vanguard","Knight","Corsair","Duelist","Rider"]:
  var unit=rules.roster.filter(func(u):return u.job==job)[0].duplicate(true);unit.team="player"
  var actor=fighters.build(stage,unit,Vector3.ZERO);actor.rotation.y=-PI/2
  var target=Vector3(Actor.melee_spacing(unit.weapon),1.1,0);actor.aim_at(target)
  await actor.pose("critical_windup",.01).finished;await actor.pose("strike",.01).finished;actor._process(0)
  var tip=Vector3(0,0,-1.62 if unit.weapon=="lance" else -.97 if unit.weapon=="axe" else -1.075)
  var contact=actor.bone("Weapon").to_global(tip)
  assert(contact.distance_to(target)<.45,"Melee weapon reaches the opponent's torso rather than passing above it")
  if unit.weapon=="lance":
   actor.aim_at(Vector3(target.x,1.85,0));actor._process(0)
   assert(actor.bone("Weapon").to_global(tip).distance_to(Vector3(target.x,1.85,0))<.25,"Spear grip tracks mounted as well as infantry targets")
  var grip=actor.bone("Weapon").global_position;var contact_tip=actor.bone("Weapon").to_global(tip)
  await actor.pose("recover",.01).finished;actor._process(0)
  var recovered_tip=actor.bone("Weapon").to_global(tip)
  assert(recovered_tip.distance_to(contact_tip)>.04 and recovered_tip.y>.15,"Follow-through actually changes the weapon silhouette without burying its tip")
  if unit.weapon=="lance":assert(actor.bone("Weapon").global_position.x<grip.x,"Spear recovery retracts the hand from contact")
  actor.queue_free()
 stage.queue_free()
 walker.queue_free();rider.queue_free();await process_frame
 print("PASS: locomotion, planted infantry poses, distinct mounts, mounted gait/sockets, melee contact, spear target heights and effect cleanup")
 quit()
