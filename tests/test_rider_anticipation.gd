extends "res://tests/test_lance_anticipation.gd"
const RiderLance=preload("res://scripts/authored_rider_lance.gd")
func _initialize():
 character_ids=["una","bram","elian"];study_ids=["rider_female","rider_male"]
 super._initialize()

func run():
 var world=Node3D.new();root.add_child(world)
 var rules=load("res://scripts/rules.gd").new()
 var models=load("res://scripts/debug_source_models.gd").new(["rider_male","rider_female"])
 for id in ["elian","bram","una"]:
  var rider=rules.roster.filter(func(member):return member.id==id)[0].duplicate(true)
  rider.team="player";rider.item="iron_lance"
  await verify_mounted_preparation(world,models,rider)
 var elian=rules.roster.filter(func(member):return member.id=="elian")[0].duplicate(true)
 elian.team="player"
 await verify_elian_recovery(world,models,elian)
 world.queue_free();await process_frame
 print("PASS: Elian’s raise, Bram’s low preparation and Una’s outside guard, with reins and hoof contact through 1098 poses and exact carry and thrust endpoints")
 await super.run()

func verify_mounted_preparation(world: Node3D,models,rider: Dictionary):
 for promotion in ["","outrider","iron_lancer"]:
  rider.promotion=promotion
  var actor=models.build(world,rider,Vector3.ZERO,true)
  assert(actor!=null and models.models.issues.is_empty())
  var preparation=actor.equipment.PREPARATIONS[rider.id]
  assert(actor.poses.windup.clip==preparation.clip and actor.poses.windup.duration==preparation.duration)
  assert(actor.poses.critical_windup.clip=="LanceWindup")
  var mount=actor.mount;mount.set_process(false)
  await process_frame
  for side in [-1,1]:
   actor.rotation.y=-side*PI/2
   var target=Vector3(side*2.1,1.10,0)
   actor.aim_at(target)
   var visible_tip=actor.sockets.trail_tip
   var actual: Dictionary=actor.poses.windup
   var original=actual.duplicate();original.clip="LanceWindup"
   actor.poses.windup=original
   sample(actor,"windup",0.0);var carry=visible_tip.global_position
   sample(actor,"windup",25.0/60.0);var original_outside=actor.to_local(visible_tip.global_position)
   sample(actor,"windup",.55);var natural_tip=visible_tip.global_position
   sample(actor,"windup",1.0);var ready=visible_tip.global_position
   actor.poses.windup=actual
   var previous_tip=Vector3.ZERO
   for step in range(61):
    sample(actor,"windup",step/60.0)
    var tip=visible_tip.global_position
    var separation=tip.distance_to(previous_tip)
    if step>0:assert(separation<.21 and tip.y>.6,"Step %d, lance moved %.3f m, tip height %.3f m"%[step,separation,tip.y])
    if step==0:assert(tip.distance_to(carry)<.0001,"First frame matches carry")
    if rider.id=="elian" and step==18:assert(tip.y>carry.y+.19 and mount.brace.x>.08,"Elian raises the lance while the horse collects")
    if rider.id=="bram" and step==33:
     assert(tip.y<natural_tip.y-.25 and mount.brace.x<-.06,"Bram brings the lance down early with his weight forward")
    if rider.id=="una" and step==25:
     var outside=actor.to_local(tip)
     assert(absf(outside.x-original_outside.x)>.24 and mount.brace.x>.049,"Una draws the lance outside the shoulder as her horse collects")
    if step==60:assert(tip.distance_to(ready)<.0001 and mount.brace==Vector3.ZERO,"The last frame restores the shared lance pose")
    assert(absf(mount.ground_contact_position().y)<.001,"The planted horse retains ground contact")
    var pad=actor.socket_position("rein_grip")
    for strap in mount.reins.paths:assert(mount.reins.to_global(strap[-1]).distance_to(pad)<.013)
    previous_tip=tip
   sample(actor,"strike",1.0)
   assert(visible_tip.global_position.distance_to(target)<.006)
  actor.queue_free();await process_frame
  rider.dismounted=true
  var infantry=models.build(world,rider,Vector3.ZERO,true)
  assert(infantry.poses.windup.clip=="LanceWindup" and infantry.get("mount")==null)
  assert(not infantry.player.has_animation(RiderLance.ELIAN_RECOIL))
  infantry.queue_free();await process_frame
  rider.dismounted=false

func verify_elian_recovery(world: Node3D,models,elian: Dictionary):
 var count=0
 const REACTIONS=[["braced_hit","hit_recover",RiderLance.ELIAN_RECOIL],
  ["critical_stagger","critical_hit_recover",RiderLance.ELIAN_STAGGER]]
 for promotion in ["","outrider","iron_lancer"]:
  elian.promotion=promotion
  for item in ["iron_lance","light_lance","pike","kiln_pike","riders_bane","javelin"]:
   elian.item=item
   var actor=models.build(world,elian,Vector3.ZERO,true)
   assert(actor!=null and models.models.issues.is_empty())
   var mount=actor.mount;mount.set_process(false)
   await process_frame
   for side in [-1,1]:
    actor.rotation.y=-side*PI/2
    sample(actor,"windup",0)
    var ground=mount.ground_contact_position().y
    for reaction in REACTIONS:
     var raised=0.0
     for phase in reaction.slice(0,2):
      assert(actor.poses[phase].clip==reaction[2])
      for step in range(26):
       sample(actor,phase,step/25.0)
       raised=maxf(raised,actor.equipment.rider_finish)
       assert(actor.socket_position("trail_tip").y>1.0 and mount.forehoof_step==Vector2.ZERO)
       assert(absf(mount.ground_contact_position().y-ground)<.012)
       var pad=actor.socket_position("rein_grip")
       for strap in mount.reins.paths:assert(mount.reins.to_global(strap[-1]).distance_to(pad)<.013)
       count+=1
     assert(raised>.8 and mount.brace.is_zero_approx() and is_zero_approx(actor.equipment.rider_finish))
    sample(actor,"windup",1.0)
    assert(mount.brace.is_zero_approx() and is_zero_approx(actor.equipment.rider_finish))
   actor.queue_free();await process_frame
 print("PASS: ",count," mounted Elian recoil samples, six lances, three outfits, both headings, with fitted reins, hoof placement and attack-pose reset")
