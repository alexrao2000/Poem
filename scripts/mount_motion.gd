extends RefCounted
## Head and tail follow the rider's preparation and recoil while the gait owns the feet.
const Mount=preload("res://scripts/mount_visuals.gd")
const RESPONSE={
 "windup":Vector3(.047,-.013,.068),
 "critical_windup":Vector3(.065,-.022,.106),
 "throw_windup":Vector3(.041,-.015,.055),
 "critical_throw_windup":Vector3(.056,-.019,.087),
 "strike":Vector3(-.060,.006,-.052),
 "critical_strike":Vector3(-.076,.011,-.086),
 "throw":Vector3(-.043,.008,-.043),
 "critical_throw":Vector3(-.058,.013,-.065),
 "guard":Vector3(-.035,.010,.026),
 "evade":Vector3(.039,.032,-.070),
 "hit":Vector3(.060,.018,-.083),
 "braced_hit":Vector3(-.077,.024,-.086),
 "hit_recover":Vector3(-.018,.008,-.024),
 "critical_hit":Vector3(.085,.031,-.113),
 "critical_stagger":Vector3(.108,.046,-.148),
 "critical_hit_recover":Vector3(.028,.020,-.064),
 "down":Vector3(-.040,.017,-.057),
 "victory_flourish":Vector3(.023,-.012,.058),
}
var response=Vector3.ZERO

func update(head: Node3D,tail: Node3D,elapsed: float,clock: float,pose: String,delta: float):
 var blend=1.0-exp(-15.0*maxf(0.0,delta))
 response=response.lerp(RESPONSE.get(pose,Vector3.ZERO),blend)
 var moving=pose=="advance"
 var cycle=clock*2.0 if moving else elapsed*1.52
 var amplitude=.034 if moving else .013
 head.rotation=Vector3(
  Mount.HEAD_PITCH+sin(cycle)*amplitude+response.x,
  sin(cycle*.5+.35)*(.026 if moving else .015)+response.y,
  sin(cycle*.5)*.014)
 tail.rotation.z=sin(elapsed*2.3)*(.091 if moving else .045)+response.z
