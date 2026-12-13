extends SceneTree
## Verify the exported art at the real fighter entry point, including the
## surface paint that can be corrupted while editing Blender's UV layers.
const Imported=preload("res://scripts/imported_fighter.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
const Defeat=preload("res://scripts/combat_defeat.gd")
const Cut=preload("res://assets/models/lyra/sword_motion.gd")
const CameraDirector=preload("res://scripts/combat_camera.gd")

func _initialize():call_deferred("run")

func run():
 var app=load("res://main.tscn").instantiate()
 app.settings_path="";app.save_path="/private/tmp/poem-lyra-model-test-%d.json"%Time.get_ticks_usec()
 root.add_child(app);await process_frame
 app.prepare_stage_preview({"environment":"village"})
 app.preferences.values.character_models="revised"
 var spec=app.debug_vanguard.models.catalog.characters.lyra.duplicate(true)
 spec.scene="res://assets/models/lyra/rebuild.tscn";spec.supported_promotions=[]
 app.debug_vanguard.models.catalog.characters.lyra=spec
 var unit=app.game.roster.filter(func(u):return u.id=="lyra")[0].duplicate(true)
 unit.team="player"
 var actor=app.make_fighter(unit,Vector3(35,0,0))
 assert(actor is Imported and actor.model.get_meta("blender_rebuild",false))
 var rig=actor.model.get_node("Rig/Armature/Skeleton3D")
 var body=rig.get_node("LyraBlenderMesh")
 assert(body.skin.get_bind_count()>=50 and body.mesh.get_surface_count()==9)
 for node in rig.get_children():
  if node is MeshInstance3D:assert(node.visible==(node==body),"Only the new skin replaces Lyra’s source body")
 for index in body.skin.get_bind_count():
  var bone=rig.find_bone(body.skin.get_bind_name(index))
  assert(bone>=0 and (rig.get_bone_global_rest(bone)*body.skin.get_bind_pose(index)).is_equal_approx(Transform3D.IDENTITY))
 var face_index=-1
 var cloak=[]
 for index in body.mesh.get_surface_count():
  var arrays=body.mesh.surface_get_arrays(index)
  var active=body.get_active_material(index)
  var low=1.0;var high=0.0
  for value in arrays[Mesh.ARRAY_COLOR]:
   assert(is_equal_approx(value.a,1.0),"The Blender paint attribute must stay separate from the UV data")
   low=minf(low,value.r);high=maxf(high,value.r)
  if active is ShaderMaterial and active.shader==preload("res://assets/models/lyra/cape_floor.gdshader"):
   cloak.append(active)
  elif active is ShaderMaterial:
   face_index=index
   assert(low<.01 and high>.99 and active.get_shader_parameter("face_map") is Texture2D)
 assert(face_index>=0 and cloak.size()==2)
 actor.position.y=.65
 await process_frame
 await process_frame
 assert(cloak.all(func(material):return is_equal_approx(material.get_shader_parameter("floor_y"),.668)))
 actor.position.y=0.0
 actor.refresh_skeleton()
 var prior=actor.socket_position("gaze")
 assert(actor.poses.windup.clip==Cut.CLIP and actor.poses.strike.to==Cut.CONTACT)
 check_cut(actor,rig)
 app.game.start_battle()
 var scout=app.game.living("enemy").filter(func(u):return u.weapon=="axe" and not u.get("boss",false))[0]
 actor.position=Vector3(34.3,0,0);actor.rotation.y=-PI/2
 var opponent=app.make_fighter(scout,Vector3(35.7,0,0));opponent.rotation.y=PI/2
 opponent.refresh_skeleton()
 var contact=opponent.socket_position("impact")
 actor.aim_at(contact);await actor.pose("strike",.12).finished;actor.refresh_skeleton()
 var edge=actor.weapon_trail_points()
 var error=Geometry3D.get_closest_point_to_segment(contact,edge[0],edge[-1]).distance_to(contact)
 assert(error<.018,"The authored stroke meets the scout’s hit socket: "+str(error))
 await actor.pose("recover",.10).finished
 assert(actor.socket_position("gaze").distance_to(prior)>.003)
 await actor.pose("windup",.13).finished
 actor.refresh_skeleton()
 check_framing(app,actor,opponent)
 actor.pose("critical_windup",.01)
 assert(actor.player.current_animation=="SwordCriticalAttack")
 actor.pose("strike",.02)
 assert(actor.player.current_animation=="SwordCriticalAttack")
 actor.pose("recover",.02)
 assert(actor.player.current_animation=="Sword_Attack","The studied cut must not frame-jump out of a critical")
 assert(actor.weapon_trail_points().size()>=2)
 var fade=Defeat.new();var faded=fade.own(body.get_active_material(face_index))
 var fading_cloak=fade.own(cloak[0])
 fade.apply_visibility(.50)
 assert(faded.get_shader_parameter("defeat_visibility")==.50 and faded.get_shader_parameter("face_map") is Texture2D)
 assert(fading_cloak.get_shader_parameter("defeat_visibility")==.50)
 fade.free()
 assert(app.debug_vanguard.models.issues.is_empty())
 await Shutdown.dispose(app)
 print("PASS: Lyra’s Blender mesh and face fade, planted back foot, passing step, continuous sword cut, solved contact and mirrored duel camera")
 quit()

func check_cut(actor,rig: Skeleton3D):
 var front=rig.find_bone("foot_l");var rear=rig.find_bone("foot_r")
 var knees=[rig.find_bone("calf_l"),rig.find_bone("calf_r")]
 var back_home=Vector3.ZERO;var front_home=Vector3.ZERO;var last_knees=[]
 var lift=0.0;var height=0.0
 actor.pose_tween.kill();actor.rotation.y=-PI/2
 actor.player.play(Cut.CLIP,0)
 for time in [0.0,.015,.040,.10,.18,.28,Cut.WINDUP,.39,.415,.44,Cut.CONTACT,.57,.65,.73,.81,.89,Cut.FINISH]:
  actor.player.seek(time,true,true);actor.player.pause();actor.refresh_skeleton()
  var back=rig.get_bone_global_pose(rear).origin
  var lead=rig.get_bone_global_pose(front).origin
  if time==0.0:back_home=back;front_home=lead
  assert(back.distance_to(back_home)<.012,"The rear ankle anchors the cut: "+str([time,back]))
  assert(back.y>.056 and lead.y>.064,"Ankles must stay above the stage")
  var now=knees.map(func(bone):return rig.get_bone_global_pose(bone).origin)
  if time in [.015,Cut.FINISH]:
   for index in 2:assert(now[index].distance_to(last_knees[index])<.046,"Knees ease in and out of the ready pose")
  last_knees=now
  lift=maxf(lift,lead.y-front_home.y)
  height=maxf(height,rig.to_local(actor.weapon_trail_points()[-1]).y)
  if time==Cut.CONTACT:assert(absf(lead.z-front_home.z-.34)<.012,"The lead foot plants through the cut")
  if time==Cut.FINISH:assert(lead.distance_to(front_home)<.012,"Recovery returns the lead foot to guard")
 assert(lift>.06 and height>2.2,"The step clears the ground and the sword rises high during the windup")

func check_framing(app,actor,opponent):
 var viewport=SubViewport.new();root.add_child(viewport)
 var camera=Camera3D.new();viewport.add_child(camera)
 var director=CameraDirector.new();app.stage.add_child(director);director.configure(camera,[actor,opponent])
 assert(director.follows_studied_duel(false,false))
 assert(not director.follows_studied_duel(true,false) and not director.follows_studied_duel(false,true))
 var standard_wind=director.frame_for(actor.position,opponent.position,"windup",false)
 var wind=director.frame_for(actor.position,opponent.position,"windup",false,false,"sword")
 assert(wind.anchor.x>standard_wind.anchor.x+.5 and wind.lens>standard_wind.lens)
 director.crossing_active=true
 assert(director.frame_for(actor.position,opponent.position,"windup",false,false,"sword")==standard_wind)
 director.crossing_active=false
 var cut=director.frame_for(actor.position,opponent.position,"impact",false)
 var counter=director.frame_for(opponent.position,actor.position,"windup",false)
 assert(wind.focus.x<35.0 and counter.focus.x>35.0,"Give the active fighter space on both sides")
 assert(wind.anchor.z>0.0 and cut.anchor.z>0.0 and counter.anchor.z>0.0,"Never cross the action axis")
 var old=CameraDirector.frame_pair(actor.position,opponent.position,"impact",false,false,"sword",true)
 var old_span=old.anchor.distance_to(old.focus)*tan(deg_to_rad(old.lens*.5))
 var studied_span=cut.anchor.distance_to(cut.focus)*tan(deg_to_rad(cut.lens*.5))
 assert(studied_span<old_span*.80,"Contact fills more of the view with the two fighters")
 for size_value in [Vector2i(1440,900),Vector2i(1024,640),Vector2i(720,960)]:
  viewport.size=size_value
  assert(camera.get_viewport().get_visible_rect().size==Vector2(size_value))
  for shot in [wind,cut,counter]:
   director.anchor=shot.anchor;director.focus=shot.focus;director.lens=shot.lens;director.apply_frame()
   for fighter in [actor,opponent]:
    var face=camera.unproject_position(fighter.socket_position("gaze"))
    assert(Rect2(20,30,size_value.x-40,size_value.y*.79).has_point(face),"Faces stay clear of screen edges and the HUD: "+str([size_value,face]))
   if shot==wind:
    var tip=camera.unproject_position(actor.weapon_trail_points()[-1])
    assert(Rect2(16,14,size_value.x-32,size_value.y*.79).has_point(tip),"The closer preparation keeps the raised sword in view: "+str([size_value,tip]))
 opponent.model.set_meta("passing_cut",true)
 director.configure(camera,[actor,opponent])
 assert(actor in director.studied_swords and opponent in director.studied_swords)
 director.configure(camera,[opponent])
 assert(actor not in director.studied_swords and opponent in director.studied_swords)
 director.stop();director.queue_free()
 viewport.queue_free()
