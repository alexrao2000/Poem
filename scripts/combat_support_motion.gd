extends RefCounted
## Two fighters clear each other's line while staying on the same side of the duel.

static func exchange(parent: Node,lead: Node3D,supporter: Node3D,lead_spot: Vector3,support_spot: Vector3,entering: bool) -> Tween:
 var motion=parent.create_tween().set_parallel(true)
 step(motion,lead,lead_spot,.35 if entering else .34,0.0 if entering else .16,entering)
 step(motion,supporter,support_spot,.40 if entering else .48,.07 if entering else 0.0,not entering)
 return motion

static func step(motion: Tween,fighter: Node3D,destination: Vector3,duration: float,delay: float,backward: bool):
 var start=fighter.position
 var walk=destination-start
 var heading=fighter.rotation.y
 var facing=-walk if backward else walk
 var travel_heading=atan2(-facing.x,-facing.z)
 motion.tween_callback(func():fighter.pose("advance",.13)).set_delay(delay)
 motion.tween_method(func(progress: float):
  var turn=minf(smoothstep(0,.25,progress),1.0-smoothstep(.72,1.0,progress))
  fighter.rotation.y=lerp_angle(heading,travel_heading,turn)
  fighter.position=start.lerp(destination,progress)
  fighter.update_locomotion()
 ,0.0,1.0,duration).set_delay(delay).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
