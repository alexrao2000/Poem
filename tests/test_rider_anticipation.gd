extends "res://tests/test_lance_anticipation.gd"
func _initialize():
 character_ids=["una","bram","elian"];study_ids=["rider_female","rider_male"]
 super._initialize()

func run():
 var world=Node3D.new();root.add_child(world)
 var rules=load("res://scripts/rules.gd").new()
 var elian=rules.roster.filter(func(member):return member.id=="elian")[0].duplicate(true)
 elian.team="player";elian.item="iron_lance"
 var models=load("res://scripts/debug_source_models.gd").new(["rider_male"])
 for promotion in ["","outrider","iron_lancer"]:
  elian.promotion=promotion
  var actor=models.build(world,elian,Vector3.ZERO,true)
  assert(actor!=null and models.models.issues.is_empty())
  assert(actor.poses.windup.clip==actor.equipment.ELIAN_PREPARATION and actor.poses.windup.duration==.47)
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
   sample(actor,"windup",1.0);var ready=visible_tip.global_position
   actor.poses.windup=actual
   var previous_tip=Vector3.ZERO
   for step in range(61):
    sample(actor,"windup",step/60.0)
    var tip=visible_tip.global_position
    var separation=tip.distance_to(previous_tip)
    if step>0:assert(separation<.21 and tip.y>.6,"Step %d, lance moved %.3f m, tip height %.3f m"%[step,separation,tip.y])
    if step==0:assert(tip.distance_to(carry)<.0001,"First frame matches carry")
    if step==18:assert(tip.y>carry.y+.19 and mount.brace.x>.08,"Elian raises the lance while the horse collects")
    if step==60:assert(tip.distance_to(ready)<.0001 and mount.brace==Vector3.ZERO,"The last frame restores the shared lance pose")
    assert(absf(mount.ground_contact_position().y)<.001,"The planted horse retains ground contact")
    var pad=actor.socket_position("rein_grip")
    for strap in mount.reins.paths:assert(mount.reins.to_global(strap[-1]).distance_to(pad)<.013)
    previous_tip=tip
   sample(actor,"strike",1.0)
   assert(visible_tip.global_position.distance_to(target)<.006)
  actor.queue_free();await process_frame
  elian.dismounted=true
  var infantry=models.build(world,elian,Vector3.ZERO,true)
  assert(infantry.poses.windup.clip=="LanceWindup" and infantry.get("mount")==null)
  infantry.queue_free();await process_frame
  elian.dismounted=false
 world.queue_free();await process_frame
 print("PASS: Elian’s higher lance carry, braced mount, reins and hoof contact through 366 samples, and the exact shared lance endpoints")
 await super.run()
