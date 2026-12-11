extends Node
# Replay from a meaningful starting pose rather than tweening a held endpoint
# onto itself. One controller cancels pending poses when selection or view changes.
# Travel loops the combat gait in place so inspection never moves the model away.

const Actor=preload("res://scripts/fighter_actor.gd")
const Imported=preload("res://scripts/imported_fighter.gd")
signal finished
var actor: Node3D
var current: Tween
var pending=[]
var playing=false
var selected_action="idle"
var equipped_cast=""

func configure(subject: Node3D,staff_clip=""):actor=subject;equipped_cast=staff_clip;process_priority=-1

func play(key: String):
 stop();selected_action=key
 if not is_instance_valid(actor):return
 var target=actor.get_node_or_null("StudyContactTarget")
 if target!=null:target.set_action(key)
 if key=="advance":
  if actor is Actor:actor.gait_phase=0.0
  pending=[["advance",.24]]
 elif key=="idle":pending=[["idle",.18]]
 elif key=="strike":pending=[["windup",.26],["strike",.16]]
 elif key=="critical_strike":pending=[["critical_windup",.4],["strike",.16]]
 elif key=="nock" and actor is Imported and actor.poses.has("nock"):
  actor.equipment.refill_quiver()
  actor.release_projectile()
  pending=[["idle",.16],["nock",actor.poses.nock.duration],["windup",.26],["strike",.16],["recover",.28]]
 elif key in ["cast","cast_ward","cast_group","cast_equipped"]:
  if actor is Imported:
   if key=="cast_equipped":actor.select_staff_clip(equipped_cast)
   else:actor.select_staff_motion(false,false,key=="cast_ward",key=="cast_group")
  pending=[["cast_windup",.28],["cast",.18]]
  if actor is Imported and actor.poses.has("cast_recover"):
   pending.append_array([["hold",.28],["cast_recover",actor.poses.cast_recover.get("duration",.54)]])
 elif key=="cast_windup":
  if actor is Imported:actor.select_staff_motion(false)
  pending=[["idle",.16],["cast_windup",.28]]
 elif key=="throw":pending=[["idle",.16],["throw_windup",.26],["throw",.16]]
 elif key=="critical_throw":
  pending=[["idle",.16],["critical_throw_windup",.4],["throw",.16]]
  if actor is Imported and actor.poses.has("critical_throw_recover"):
   pending=[["idle",.16],["critical_throw_windup",actor.poses.critical_throw_windup.duration],
    ["critical_throw",actor.poses.critical_throw.duration],["critical_throw_recover",actor.poses.critical_throw_recover.duration]]
 elif key=="throw_recover":pending=[["idle",.16],["throw_windup",.26],["throw",.16],["recover",.28]]
 elif key in ["edge_release","critical_edge_release"] and actor is Imported:
  var prefix="critical_" if key=="critical_edge_release" else ""
  pending=[["idle",.16]]
  for phase in ["edge_windup","edge_release","edge_recover"]:
   var pose=prefix+phase
   pending.append([pose,actor.poses[pose].duration])
 elif key=="recover":pending=[["windup",.20],["strike",.14],["recover",.28]]
 elif key=="evade" and actor is Imported and actor.poses.has("evade_recover"):
  pending=[["idle",.16],["evade",.12],["hold",.16],["evade_recover",actor.poses.evade_recover.duration],["idle",.18]]
 elif key=="hit" and actor is Imported and actor.poses.has("shield_hit"):
  pending=[["guard",actor.poses.guard.get("duration",.18)],["shield_hit",actor.poses.shield_hit.duration],
   ["shield_recover",actor.poses.shield_recover.duration],["idle",.18]]
 elif key=="hit" and actor is Imported and actor.poses.has("hit_recover"):
  pending=[["idle",.16],["braced_hit",actor.poses.braced_hit.duration],
   ["hit_recover",actor.poses.hit_recover.duration],["idle",.18]]
 elif key=="critical_hit" and actor is Imported and actor.poses.has("critical_hit_recover"):
  var preparation="guard" if actor.poses.critical_stagger.get("contact","")=="guard" else "idle"
  pending=[[preparation,.18 if preparation=="guard" else .16],["critical_stagger",actor.poses.critical_stagger.duration],["critical_hit_recover",actor.poses.critical_hit_recover.duration],["idle",.18]]
 elif key=="victory_flourish" and actor is Imported and actor.poses.get(key,{}).has("duration"):
  pending=[["idle",.16],[key,actor.poses[key].duration],["victory",.28]]
 elif key=="revive":
  var rise=actor.poses.get("revive",{}).get("duration",.45) if actor is Imported else .45
  pending=[["idle",.16],["down",.28],["hold",.30],["revive",rise],["idle",.18]]
 else:pending=[["idle",.16],[key,.28]]
 playing=true;next_pose()

func next_pose():
 if pending.is_empty():playing=false;finished.emit();return
 var step=pending.pop_front()
 if step[0]=="hold":current=create_tween();current.tween_interval(step[1]);return
 var duration: float=step[1]
 if actor is Imported and step[0] in ["windup","critical_windup","strike","recover"]:
  var mapping="critical_strike" if step[0]=="strike" and selected_action=="critical_strike" else step[0]
  duration=actor.poses.get(mapping,{}).get("duration",duration)
 current=actor.pose(step[0],duration)
 if step[0]=="throw" and actor is Actor:current.finished.connect(actor.release_projectile)

func _process(dt):
 if not playing:return
 if not is_instance_valid(actor):stop();return
 if selected_action=="advance":
  if actor is Actor and actor.is_visible_in_tree():
   var speed=2.7 if actor.mounted else 1.8 if actor.kind in ["magic","staff"] else 2.4
   actor.advance_stride(speed*dt*actor.global_basis.z.length())
  elif actor.has_method("nominal_stride_speed") and actor.is_visible_in_tree():
   actor.advance_stride(actor.nominal_stride_speed()*dt*actor.global_basis.z.length())
  return
 if current and current.is_valid() and current.is_running():return
 next_pose()

func stop():
 playing=false;pending.clear()
 if current and current.is_valid():current.kill()
 current=null
 if selected_action=="advance" and is_instance_valid(actor) and actor.is_inside_tree():actor.pose("idle",.18)

func _exit_tree():stop()
