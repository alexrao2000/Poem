extends SceneTree
const YUNA_CLIP="YunaOutsidePivot"
const NELL_CLIP="NellUnderTheEdge"
const Imported=preload("res://scripts/imported_fighter.gd")
const Shutdown=preload("res://tests/helpers/game_shutdown.gd")
const Vertices=preload("res://tests/helpers/authored_vertices.gd")

func _initialize():call_deferred("run")

func run():
 var app=load("res://main.tscn").instantiate()
 app.settings_path="";app.save_path=""
 root.add_child(app);await process_frame
 app.prepare_stage_preview({"environment":"furnace"})
 app.preferences.values.character_models="revised"
 var duelists=app.game.roster.filter(func(unit):return unit.id in ["yuna","nell"])
 for fighter in duelists:await check_fit(app,fighter)
 for fighter in duelists:await check_exchange(app,fighter)
 for fighter in duelists:await check_preview(app,fighter)
 await Shutdown.dispose(app)
 quit()

func check_fit(app,fighter: Dictionary):
 var duck=fighter.id=="nell"
 var clip=NELL_CLIP if duck else YUNA_CLIP
 var count=0
 var floor=INF
 var drift=0.0
 var smallest_shift=INF
 var gear_gap=0.0
 var maximum_length_error=0.0
 for promotion in ["","sword_dancer","oathkeeper"]:
  for sword in ["iron_sword","dueling_sword","tempered_sword","estoc","lamplight_blade","hookguard_sword"]:
   var unit=fighter.merged({"team":"player","item":sword,"promotion":promotion},true)
   var actor=app.make_fighter(unit,Vector3(35,0,0))
   assert(actor.poses.evade.clip==clip and actor.poses.evade_recover.from==actor.poses.evade.to)
   var rig=actor.model.get_node("Rig/Armature/Skeleton3D")
   var left=rig.find_bone("foot_l")
   var right=rig.find_bone("foot_r")
   var pelvis=rig.find_bone("pelvis")
   var grip=rig.get_node("WeaponHand/Grip")
   var gear=Vertices.prepare(actor).filter(func(entry):return grip.is_ancestor_of(entry[0]))
   assert(not gear.is_empty())
   for side in [-1,1]:
    actor.rotation.y=side*PI/2.0
    var start_sample=sample(actor,rig,left,right,pelvis,"evade",0.0)
    var clearance=sample(actor,rig,left,right,pelvis,"evade",1.0)
    var rest=sample(actor,rig,left,right,pelvis,"evade_recover",1.0)
    var blade_shift=start_sample.edge.angle_to(clearance.edge)
    assert(blade_shift>(.26 if duck else .28))
    if duck:
     assert(start_sample.hips.y-clearance.hips.y>.15 and start_sample.impact.y-clearance.impact.y>.15)
    else:
     assert(clearance.left.x-start_sample.left.x>.24 and clearance.hips.x-start_sample.hips.x>.16)
     assert(sample(actor,rig,left,right,pelvis,"evade",.5).left.y-start_sample.left.y>.03)
    assert(absf(clearance.left.y-start_sample.left.y)<.003)
    assert(start_sample.left.distance_to(rest.left)<.001 and start_sample.edge.angle_to(rest.edge)<.001)
    smallest_shift=minf(smallest_shift,clearance.impact.distance_to(start_sample.impact))
    for action in ["evade","evade_recover"]:
     for frame in range(46):
      var point=sample(actor,rig,left,right,pelvis,action,frame/45.0)
      drift=maxf(drift,point.right.distance_to(start_sample.right))
      if duck:drift=maxf(drift,point.left.distance_to(start_sample.left))
      gear_gap=maxf(gear_gap,absf(point.grip-start_sample.grip))
      maximum_length_error=maxf(maximum_length_error,absf(point.span-start_sample.span))
      floor=minf(floor,Vertices.minimum(actor,gear))
      count+=1
   actor.queue_free();await process_frame
 print(fighter.name," evasion fit ",{"drift":drift,"floor":floor,"shift":smallest_shift,"grip":gear_gap,"length_error":maximum_length_error})
 assert(drift<.0015 and floor>.58 and gear_gap<.001 and maximum_length_error<.001 and smallest_shift>.29)
 print("PASS: ",count," fitted ",fighter.name," evasion and recovery poses across three outfits, six swords and both headings")

func sample(actor,rig,left: int,right: int,pelvis: int,key: String,point: float) -> Dictionary:
 for listener in actor.pose_listeners:listener.combat_pose(key)
 var section=actor.poses[key]
 actor.player.get_animation(section.clip).loop_mode=Animation.LOOP_NONE
 actor.player.stop();actor.player.play(section.clip,0.0)
 actor.player.seek(lerpf(section.from,section.to,point),true,true);actor.player.pause();actor.refresh_skeleton()
 var points=[rig.get_node("WeaponHand/Grip/Weapon/TrailInner").global_position,rig.get_node("WeaponHand/Grip/Weapon/TrailTip").global_position]
 return {"left":rig.get_bone_global_pose(left).origin,"right":rig.get_bone_global_pose(right).origin,
  "hips":rig.get_bone_global_pose(pelvis).origin,"edge":points[0].direction_to(points[1]),
  "impact":actor.socket_position("impact"),"grip":rig.get_node("WeaponHand/Grip/Weapon").global_position.distance_to(rig.get_node("WeaponHand").global_position),
  "span":rig.get_bone_global_pose(right).origin.distance_to(rig.get_bone_global_pose(rig.find_bone("calf_r")).origin)}

func check_exchange(app,fighter: Dictionary):
 var unit=fighter.merged({"team":"player","item":"estoc","promotion":"oathkeeper","x":11,"y":8},true)
 var duck=fighter.id=="nell"
 var clip=NELL_CLIP if duck else YUNA_CLIP
 var foe=app.game.build_enemy({"job":"Vanguard","position":[10,8],"name":"Ash guard","item":"estoc"},1)
 var miss={"actor":foe.id,"target":unit.id,"damage":0,"remaining":unit.hp,"hit":false,"crit":false}
 var answer={"actor":unit.id,"target":foe.id,"damage":6,"remaining":foe.hp-6,"hit":true,"crit":false}
 var before=app.game.save_data("battle").duplicate(true)
 var seen={"miss":false,"recovery":false,"answer":false,"pivot_shot":false}
 var look=func():
  for actor in app.stage.get_children():
   if not actor is Imported or actor.model.get_meta("company_art","")!=fighter.id:continue
   if actor.pose_name=="evade":
    seen.miss=true
    assert(actor.player.assigned_animation==clip)
    var view=app.camera.get_viewport().get_visible_rect()
    var rig=actor.model.get_node("Rig/Armature/Skeleton3D")
    var ankle=rig.get_bone_global_pose(rig.find_bone("foot_l")).origin
    if is_equal_approx(app.camera.fov,44.0) and app.camera.position.y>(1.45 if duck else 1.90):
     seen.pivot_shot=true
     assert(view.has_point(app.camera.unproject_position(rig.to_global(ankle))))
     assert(view.has_point(app.camera.unproject_position(actor.socket_position("gaze"))))
   elif actor.pose_name=="evade_recover":seen.recovery=true
   elif actor.pose_name=="windup":seen.answer=seen.miss and seen.recovery
 process_frame.connect(look)
 await app.cinematic(foe,unit,[miss,answer],{foe.id:foe.hp,unit.id:unit.hp})
 process_frame.disconnect(look)
 assert(seen.miss and seen.recovery and seen.answer and seen.pivot_shot,str(seen))
 assert(app.game.save_data("battle")==before and app.world.visible and not app.stage.visible)
 print("PASS: ",fighter.name," evades and answers with the estoc under the defender camera, then returns to the same field state")

func check_preview(app,fighter: Dictionary):
 app.show_model_view(fighter.merged({"item":"estoc","promotion":"sword_dancer"},true),Callable(),{},"revised")
 var selector=app.ui.find_child("PreviewAction",true,false)
 var option=range(selector.item_count).filter(func(index):return selector.get_item_metadata(index)=="evade")[0]
 assert(selector.get_item_text(option)=="Evasion")
 selector.select(option);selector.item_selected.emit(option)
 var action=app.stage.get_node("PreviewActionPlayer")
 var poses=[]
 while action.playing:
  poses.append(app.preview_actor.pose_name)
  await process_frame
 assert("evade" in poses and "evade_recover" in poses and app.preview_actor.pose_name=="idle")
 print("PASS: the Sword Dancer viewer plays ",fighter.name,"’s complete evasion and returns to guard")
