extends SceneTree
const Models=preload("res://scripts/debug_source_models.gd")
const Vertices=preload("helpers/authored_vertices.gd")
func _initialize():call_deferred("run")
func run():
 var world=Node3D.new();root.add_child(world)
 var models=Models.new(["female","male","vanguard","vanguard_male"])
 var rules=load("res://scripts/rules.gd").new();var count=0;var lowest=INF;var peak_lift=0.0
 for id in ["lyra","cassian","rhea","nell","silas","yuna"]:
  var source=rules.roster.filter(func(unit):return unit.id==id)[0]
  var promotions=[""]
  promotions.append_array(rules.promotions.filter(func(value):return value.base==source.job).map(func(value):return value.id))
  for promotion in promotions:
   for item in ["iron_sword","dueling_sword","tempered_sword","estoc"]:
    var unit=source.duplicate(true);unit.team="player";unit.promotion=promotion;unit.item=item
    var actor=models.build(world,unit,Vector3(35,.65,0));assert(actor!=null and models.models.issues.is_empty());await process_frame;actor.set_process(false)
    var rig=actor.model.get_node("Rig/Armature/Skeleton3D");var driver=rig.get_node("SwordFinish");var grip=rig.get_node("WeaponHand/Grip")
    assert(actor.poses.has("victory_flourish") and not driver.active)
    var cache=Vertices.prepare(actor).filter(func(entry):return grip.is_ancestor_of(entry[0]))
    var mapping=actor.poses.victory_flourish;var animation=actor.player.get_animation(mapping.clip);animation.loop_mode=Animation.LOOP_NONE
    for facing in [-PI/2,PI/2]:
     actor.rotation.y=facing;var previous=[];var start_hand=Vector3.ZERO
     for step in range(33):
      for listener in actor.pose_listeners:listener.combat_pose("victory_flourish")
      actor.player.play(mapping.clip,0);actor.player.seek(lerpf(mapping.from,mapping.to,step/32.0),true,true);actor.player.pause();actor.refresh_skeleton()
      var floor=Vertices.minimum(actor,cache)-actor.global_position.y;lowest=minf(lowest,floor);assert(floor>.1,"Finishing weapon stays clearly above the floor")
      var rests=[]
      for bone in range(rig.get_bone_count()):rests.append([rig.get_bone_pose_position(bone),rig.get_bone_pose_scale(bone)])
      var original=driver.solve();var hand=rig.get_bone_global_pose(driver.chain[0]).origin
      if step==0:start_hand=hand
      peak_lift=maxf(peak_lift,hand.y-start_hand.y)
      var current=[]
      for bone in driver.chain:current.append(rig.get_bone_pose_rotation(bone))
      if not previous.is_empty():
       for index in range(current.size()):assert(previous[index].angle_to(current[index])<.12,"Small finishing gesture has continuous sampled joint rotations")
      previous=current
      for index in range(driver.chain.size()):rig.set_bone_pose_rotation(driver.chain[index],original[index])
      for bone in range(rig.get_bone_count()):assert(rig.get_bone_pose_position(bone).is_equal_approx(rests[bone][0]) and rig.get_bone_pose_scale(bone).is_equal_approx(rests[bone][1]),"Flourish never stretches or translates bones")
      count+=1
     for key in ["idle","windup","strike","hit","down","victory"]:
      for listener in actor.pose_listeners:listener.combat_pose(key)
      assert(not driver.active and driver.lift==0,"Leaving the flourish restores ordinary equipment behavior")
    actor.queue_free();await process_frame
 assert(peak_lift>.085 and peak_lift<.12,"The actual wrist makes the intended restrained blade lift")
 await verify_silas(world,models,rules)
 world.queue_free();await process_frame
 print("PASS: ",count," sword finish samples, 18 base/promoted outfits, four blades, both headings, weapon floor ",lowest," m, wrist lift ",peak_lift," m, fixed bone lengths, continuous arm motion and reset on every other pose")
 quit()

func verify_silas(world,models,rules):
 var silas=rules.roster.filter(func(unit):return unit.id=="silas")[0].duplicate(true)
 silas.team="player"
 for promotion in ["","sword_dancer","oathkeeper"]:
  silas.promotion=promotion
  for item in ["iron_sword","dueling_sword","tempered_sword","estoc"]:
   silas.item=item
   var actor=models.build(world,silas,Vector3.ZERO,true)
   assert(actor!=null and models.models.issues.is_empty())
   var rig=actor.model.get_node("Rig/Armature/Skeleton3D")
   var driver=rig.get_node("SwordFinish");var grip=rig.get_node("WeaponHand/Grip")
   var head=rig.find_bone("Head")
   var feet=["ball_l","ball_r"].map(func(name_value):return rig.find_bone(name_value))
   var cache=Vertices.prepare(actor).filter(func(entry):return grip.is_ancestor_of(entry[0]))
   var finish=actor.poses.victory_flourish
   assert(finish.clip=="SilasChecksTheRoad" and is_equal_approx(finish.duration,.65))
   for facing in [-PI*.5,PI*.5]:
    actor.rotation.y=facing
    actor.pose("victory_flourish",.65).kill()
    actor.player.stop();actor.player.play(finish.clip,0.0)
    actor.player.seek(0.0,true,true);actor.player.pause();actor.refresh_skeleton()
    var original_head=rig.get_bone_global_pose(head).basis.get_rotation_quaternion()
    var original_tip=actor.weapon_trail_points()[1].y
    var original_feet=feet.map(func(foot):return rig.get_bone_global_pose(foot).origin)
    var lowest_tip=original_tip
    for frame in 34:
     actor.player.seek(finish.to*frame/33.0,true,true);actor.refresh_skeleton()
     for index in feet.size():
      var drift=rig.get_bone_global_pose(feet[index]).origin.distance_to(original_feet[index])
      assert(drift<.004,"Silas’s feet stay planted (%s %s, frame %d, %f m)"%[promotion,item,frame,drift])
     lowest_tip=minf(lowest_tip,actor.weapon_trail_points()[1].y)
     assert(Vertices.minimum(actor,cache)>.1,"The lowered blade stays above the ground")
    assert(original_tip-lowest_tip>.40)
    actor.player.seek(.40,true,true);actor.refresh_skeleton()
    assert(rig.get_bone_global_pose(head).basis.get_rotation_quaternion().angle_to(original_head)>.43,"Silas looks beyond the defeated foe")
    actor.player.seek(finish.to,true,true);actor.refresh_skeleton()
    actor.pose("victory",.28).kill()
    assert(not driver.active and driver.lift==0.0)
   actor.queue_free();await process_frame
 print("PASS: Silas lowers four swords and turns his head across both facings and three fitted outfits, with planted feet, weapon clearance and clean victory reset")
