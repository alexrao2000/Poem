extends RefCounted
## Fighters share a lane for assists and step around each other during a lunge.

static func exchange(parent: Node,lead: Node3D,supporter: Node3D,lead_spot: Vector3,support_spot: Vector3,entering: bool) -> Tween:
 var motion=parent.create_tween().set_parallel(true)
 step(motion,lead,lead_spot,.35 if entering else .34,0.0 if entering else .16,entering)
 step(motion,supporter,support_spot,.40 if entering else .48,.07 if entering else 0.0,not entering)
 return motion

static func lunge(parent: Node,attacker: Node3D,defender: Node3D,mounted: bool) -> Tween:
 var origin=attacker.position
 var landing=defender.position
 var pace=clampf(origin.distance_to(landing)*.15,.79 if mounted else .66,1.22)
 var motion=parent.create_tween().set_parallel(true)
 pass_in_lane(motion,defender,origin,-1.30 if mounted else -.88,pace,0.0)
 pass_in_lane(motion,attacker,landing,1.05 if mounted else .66,pace,.10)
 return motion

static func pass_in_lane(motion: Tween,fighter: Node3D,destination: Vector3,lane: float,duration: float,delay: float):
 var start=fighter.position
 var heading=fighter.rotation.y
 var facing=atan2(destination.x-start.x,0.0)
 fighter.pose("guard",.10)
 motion.tween_callback(func():fighter.pose("advance",.13)).set_delay(delay)
 motion.tween_method(func(progress: float):
  var bend=lane*sin(PI*progress)
  var tangent=Vector3(destination.x-start.x,0,lane*PI*cos(PI*progress))
  var travel_heading=atan2(-tangent.x,-tangent.z)
  var turn=lerp_angle(heading,travel_heading,smoothstep(0.0,.20,progress))
  fighter.rotation.y=lerp_angle(turn,facing,smoothstep(.76,1.0,progress))
  fighter.position=start.lerp(destination,progress)+Vector3(0,0,bend)
  fighter.update_locomotion()
 ,0.0,1.0,duration).set_delay(delay).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
 motion.tween_callback(func():fighter.pose("guard",.15)).set_delay(delay+duration)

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
