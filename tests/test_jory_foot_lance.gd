extends SceneTree

const Imported=preload("res://scripts/imported_fighter.gd")
const JoryMotion=preload("res://scripts/jory_rider_motion.gd")
const Lance=preload("res://scripts/authored_lance.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
const FOOT_CLIP="JoryBracesOnFoot"
var observed={}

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
 var reactions=0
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
    reactions+=check_reactions(actor,rig,feet,planted,carry)
   actor.queue_free();await process_frame
  var mounted_unit=jory.duplicate(true)
  mounted_unit.erase("dismounted")
  var mounted=app.make_fighter(mounted_unit,Vector3.ZERO)
  assert(mounted.model.has_node("Mount") and mounted.poses.strike.clip==JoryMotion.THRUST)
  assert(mounted.poses.braced_hit.clip==JoryMotion.RECOIL and mounted.poses.critical_stagger.clip==JoryMotion.STAGGER)
  mounted.queue_free();await process_frame
 print("PASS: ",samples," on-foot Jory poses across five lances, three outfits and both directions, planted-foot gap ",largest_foot_gap," m, contact gap ",largest_contact_gap," m, and mounted and ranged branches")
 print("PASS: ",reactions," on-foot reactions with planted heels and toes, fitted spear clearance, separate critical depth and exact return to carry")
 await check_exchanges(app)
 await Shutdown.dispose(app)
 quit()

func check_reactions(actor,rig,feet: Array,planted: Array,carry: Vector3) -> int:
 var pelvis=rig.find_bone("pelvis")
 var idle_height=rig.get_bone_global_pose(pelvis).origin.y
 var sink=[]
 const REACTIONS=[["braced_hit","hit_recover",Lance.JORY_FOOT_RECOIL],
  ["critical_stagger","critical_hit_recover",Lance.JORY_FOOT_STAGGER]]
 for reaction in REACTIONS:
  for phase in reaction.slice(0,2):
   assert(actor.poses[phase].clip==reaction[2])
   for step in range(25):
    sample(actor,phase,step/24.0)
    for index in feet.size():assert(rig.get_bone_global_pose(feet[index]).origin.distance_to(planted[index])<.009)
    assert(actor.socket_position("trail_tip").y>.10)
   if phase==reaction[0]:sink.append(idle_height-rig.get_bone_global_pose(pelvis).origin.y)
  assert(actor.socket_position("trail_tip").is_equal_approx(carry))
 assert(sink[0]>.04 and sink[1]-sink[0]>.065)
 return REACTIONS.size()*2*25

func watch(actor: Node):
 if not actor is Imported:return
 await process_frame
 if not is_instance_valid(actor) or actor.model.get_meta("company_art","")!="recruit_jory":return
 while is_instance_valid(actor) and not actor.is_queued_for_deletion():
  observed[actor.pose_name]=actor.player.assigned_animation
  await process_frame

func check_exchanges(app):
 const STAIR=Vector2i(9,1)
 const LANDING=Vector2i(8,1)
 app.preferences.values.combat="all"
 for critical in [false,true]:
  var game=app.game
  assert(Debug.start(game,"archive_indoor_riders",77 if critical else 1))
  var jory=game.at(Vector2i(6,2));var bram=game.at(STAIR)
  var reader=game.at(LANDING)
  var examiner=game.living("enemy").filter(func(unit):return unit.name=="Plate vault examiner")[0]
  var court=game.pos(examiner)
  game.FieldAssists.place(game,bram,game.pos(jory))
  game.FieldAssists.place(game,jory,STAIR)
  game.FieldAssists.place(game,reader,court)
  game.FieldAssists.place(game,examiner,LANDING)
  if critical:
   jory.promotion="iron_lancer"
   assert(game.ready_equipment(examiner,"tempered_sword"))
  assert(jory.dismounted_indoors)
  app.make_map();app.show_battle();await process_frame
  app.stage.child_entered_tree.connect(watch)
  var opening_hp={jory.id:jory.hp,examiner.id:examiner.hp}
  var exchange=game.combat(jory,examiner)
  assert(exchange.any(func(event):return event.target==jory.id and event.crit==critical and event.damage>0 and event.remaining>0))
  var state=game.save_data("battle").duplicate(true);var camera=app.map_navigation.capture_view()
  observed.clear();app.busy=true
  await app.cinematic(jory,examiner,exchange,opening_hp);await process_frame
  var phase="critical_stagger" if critical else "braced_hit"
  var recovery="critical_hit_recover" if critical else "hit_recover"
  var clip=Lance.JORY_FOOT_STAGGER if critical else Lance.JORY_FOOT_RECOIL
  assert(observed.get(phase)==clip and observed.get(recovery)==clip,str(observed))
  assert(game.save_data("battle")==state and app.map_navigation.capture_view()==camera)
  assert(app.world.visible and not app.stage.visible)
  app.stage.child_entered_tree.disconnect(watch)
  app.busy=false
  app.show_model_view(jory);await process_frame
  observed.clear();watch(app.preview_actor)
  var actions=app.stage.get_node("PreviewActionPlayer")
  actions.play("critical_hit" if critical else "hit");await actions.finished
  assert(observed.get(phase)==clip and observed.get(recovery)==clip and app.preview_actor.pose_name=="idle")
  app.close_model_view();await process_frame
 print("PASS: actual ordinary and critical Archive counters, both model-viewer sequences, unchanged resolved save and exact return to the field")

func sample(actor,phase: String,weight: float):
 for listener in actor.pose_listeners:listener.combat_pose(phase)
 var mapping: Dictionary=actor.poses[phase]
 actor.player.get_animation(mapping.clip).loop_mode=Animation.LOOP_NONE
 actor.player.play(mapping.clip,0)
 actor.player.seek(lerpf(mapping.from,mapping.to,weight),true,true)
 actor.player.pause()
 actor.refresh_skeleton()
