extends SceneTree

const Imported=preload("res://scripts/imported_fighter.gd")
const JoryMotion=preload("res://scripts/jory_rider_motion.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
const FOOT_CLIP="JoryBracesOnFoot"

func _initialize():call_deferred("run")

func run():
 var app=load("res://main.tscn").instantiate()
 app.settings_path="";app.save_path=""
 root.add_child(app);await process_frame
 app.preferences.values.character_models="revised"
 var charter=app.roads_between_campaign()
 app.game=load("res://scripts/rules.gd").new(charter.content)
 var jory=app.game.roster.filter(func(unit):return unit.id=="recruit_jory")[0].duplicate(true)
 jory.team="player";jory.dismounted=true
 var samples=0
 var largest_foot_gap=0.0
 var largest_contact_gap=0.0
 for promotion in ["","outrider","iron_lancer"]:
  jory.promotion=promotion
  for item in ["light_lance","kiln_pike","pike","riders_bane","javelin"]:
   jory.item=item
   var actor=app.make_fighter(jory,Vector3.ZERO)
   assert(actor is Imported and actor.model.get_meta("company_art")==jory.id)
   assert(actor.model.get_node_or_null("Mount")==null and actor.equipment.equipped==item)
   assert(actor.poses.critical_windup.clip=="LanceWindup" and actor.poses.throw.clip=="LanceThrow")
   for phase in ["windup","strike","recover"]:assert(actor.poses[phase].clip==FOOT_CLIP)
   var rig=actor.model.get_node("Rig/Armature/Skeleton3D")
   var feet=["foot_l","ball_l","foot_r","ball_r"].map(func(name_value):return rig.find_bone(name_value))
   for side in [-1,1]:
    actor.rotation.y=-side*PI/2
    var target=Vector3(side*2.1,1.16,0)
    actor.aim_at(target)
    sample(actor,"windup",0)
    var planted=feet.map(func(index):return rig.get_bone_global_pose(index).origin)
    var carry=actor.socket_position("trail_tip")
    for phase in ["windup","strike","recover"]:
     for step in range(25):
      sample(actor,phase,step/24.0)
      for index in feet.size():
       var gap: float=rig.get_bone_global_pose(feet[index]).origin.distance_to(planted[index])
       largest_foot_gap=maxf(gap,largest_foot_gap)
       assert(gap<.009,"The planted heel and ball must retain their ground anchor")
      assert(actor.socket_position("trail_tip").y>.10)
      samples+=1
     if phase=="windup":assert(actor.socket_position("trail_tip").distance_to(carry)>.29)
     if phase=="strike":
      var gap: float=actor.weapon_trail_points()[1].distance_to(target)
      largest_contact_gap=maxf(gap,largest_contact_gap)
      assert(gap<.006,"The new thrust lands on the resolved opponent")
    assert(actor.socket_position("trail_tip").is_equal_approx(carry))
   actor.queue_free();await process_frame
  var mounted_unit=jory.duplicate(true)
  mounted_unit.erase("dismounted")
  var mounted=app.make_fighter(mounted_unit,Vector3.ZERO)
  assert(mounted.model.has_node("Mount") and mounted.poses.strike.clip==JoryMotion.THRUST)
  mounted.queue_free();await process_frame
 print("PASS: ",samples," on-foot Jory poses across five lances, three outfits and both directions, planted-foot gap ",largest_foot_gap," m, contact gap ",largest_contact_gap," m, and mounted and ranged branches")
 await Shutdown.dispose(app)
 quit()

func sample(actor,phase: String,weight: float):
 for listener in actor.pose_listeners:listener.combat_pose(phase)
 var mapping: Dictionary=actor.poses[phase]
 actor.player.get_animation(mapping.clip).loop_mode=Animation.LOOP_NONE
 actor.player.play(mapping.clip,0)
 actor.player.seek(lerpf(mapping.from,mapping.to,weight),true,true)
 actor.player.pause()
 actor.refresh_skeleton()
