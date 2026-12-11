extends "res://tests/test_sword_anticipation.gd"
func _initialize():
 study_ids=["corsair_female","corsair_male"];character_ids=["mara","dax","hale"]
 item_ids=["iron_axe","hatchet","great_axe","war_hammer","faultline_axe"];critical_clip="AxeCriticalAttack"
 super._initialize()

func run():
 var world=Node3D.new();root.add_child(world)
 var rules=load("res://scripts/rules.gd").new()
 var models=Models.new(study_ids)
 var people={"dax":["DaxDrawsTheAxe",.43],"mara":["MaraRaisesTheAxe",.40],"hale":["HaleBracesTheHammer",.47]}
 for id in people:
  var unit=rules.roster.filter(func(person):return person.id==id)[0].duplicate(true)
  unit.team="player"
  await check_preparation(world,rules,models,unit,people[id][0],people[id][1])
 world.queue_free();await process_frame
 await super.run()

func check_preparation(world,rules,models,unit,clip: String,duration: float):
 var promotions=[""]
 promotions.append_array(rules.promotions.filter(func(value):return value.base==unit.job).map(func(value):return value.id))
 var samples=0
 for promotion in promotions:
  unit.promotion=promotion
  for item in ["iron_axe","great_axe","war_hammer","casting_axe","faultline_axe"]:
   unit.item=item
   var actor=models.build(world,unit,Vector3.ZERO,true)
   assert(actor!=null and models.models.issues.is_empty())
   await process_frame
   actor.set_process(false)
   var windup=actor.poses.windup
   assert(windup.clip==clip and windup.duration==duration)
   assert(actor.poses.strike.clip=="Sword_Attack" and actor.poses.critical_windup.clip==critical_clip)
   if item=="casting_axe":assert(actor.poses.throw_windup.clip=="AxeThrowAttack")
   var rig=actor.model.get_node("Rig/Armature/Skeleton3D")
   var support=[rig.find_bone("pelvis"),rig.find_bone("foot_l"),rig.find_bone("foot_r")]
   var weapon=Vertices.prepare(actor).filter(func(entry):return actor.equipment.is_ancestor_of(entry[0]))
   for facing in [-PI/2,PI/2]:
    actor.rotation.y=facing
    var previous=Vector3.ZERO
    for step in range(41):
     var time=lerpf(windup.from,windup.to,step/40.0)
     seek(actor,"Sword_Attack",time)
     var source_tip=actor.sockets.trail_tip.global_position
     var ground=support.map(func(bone):return rig.get_bone_global_pose(bone))
     seek(actor,windup.clip,time)
     var tip=actor.sockets.trail_tip.global_position
     if step in [0,40]:assert(source_tip.distance_to(tip)<.0001,"Preparation joins the exact original axe pose at both ends")
     if step==18:assert(source_tip.distance_to(tip)>.10,"The axe head draws visibly off its previous path")
     if step>0:assert(tip.distance_to(previous)<.20)
     for index in support.size():assert(rig.get_bone_global_pose(support[index]).is_equal_approx(ground[index]))
     assert(Vertices.minimum(actor,weapon)>.01)
     previous=tip
     samples+=1
   actor.queue_free();await process_frame
 print("PASS: %d ordinary axe poses for %s across all outfits, both facings, planted support, weapon clearance and exact transition poses"%[samples,unit.name])
