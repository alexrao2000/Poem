extends SceneTree
## Check authored recoveries and reverse-fall recovery against their original
## wounded poses, including equipment contact and the return to idle.
const Rules=preload("res://scripts/rules.gd")
const Models=preload("res://scripts/combat_models.gd")
const Fighters=preload("res://scripts/fighters.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Cast=preload("res://scripts/charter_art.gd")
const SourceModels=preload("res://scripts/debug_source_models.gd")
const Recovery=preload("res://scripts/fighter_recovery.gd")
const Vertices=preload("helpers/authored_vertices.gd")
func _initialize():call_deferred("run")
func pose_snapshot(rig):
 var result=[]
 for bone in rig.get_bone_count():result.append(rig.get_bone_pose(bone))
 return result
func run():
 var world=Node3D.new();root.add_child(world)
 var rules=Rules.new();var saved=rules.save_data("camp").duplicate(true);var studies=JSON.parse_string(FileAccess.get_file_as_string("res://data/model_studies.json"))
 var outfits=0;var samples=0
 for spec_source in studies.values():
  if spec_source.has("study_enemy_class"):continue
  var spec=spec_source.duplicate(true);spec.appearance="Identity"
  for id in spec.get("campaign_characters",[spec.study_character]):
   for promotion in [""]+spec.get("supported_promotions",[]):
    var unit=rules.recruit_templates[id].duplicate(true);rules.initialize_recruit(unit)
    unit.team="player";unit.promotion=promotion
    var models=Models.new("");models.catalog={"characters":{id:spec}}
    if id=="sera":
     var fitted=models.build(world,unit,Vector3(35,.65,0),true)
     assert(fitted!=null and models.issues.is_empty());await process_frame;fitted.set_process(false)
     check_ranger_recovery(fitted)
     fitted.queue_free();await process_frame
    var actor=models.build(world,unit,Vector3(35,.65,0));assert(actor!=null and models.issues.is_empty());await process_frame;actor.set_process(false)
    var rig=actor.model.get_node("Rig/Armature/Skeleton3D");var mapping=actor.poses.down;var expected=[]
    actor.player.get_animation(mapping.clip).loop_mode=Animation.LOOP_NONE
    for listener in actor.pose_listeners:listener.combat_pose("down")
    for index in range(13):
     actor.player.stop();actor.player.play_section(mapping.clip,mapping.from,mapping.to,0);actor.player.seek(lerpf(mapping.to,mapping.from,index/12.0),true,true);actor.player.pause();actor.refresh_skeleton()
     expected.append(pose_snapshot(rig))
    var rise=actor.pose("revive",.12);rise.pause()
    assert(actor.player.get_playing_speed()<0 and actor.pose_name=="revive")
    for index in range(13):
     if index>0:actor.player.advance(.01);actor.refresh_skeleton()
     assert(is_equal_approx(actor.player.current_animation_position,lerpf(mapping.to,mapping.from,index/12.0)),"Revival traverses the fitted interval backwards")
     var actual=pose_snapshot(rig)
     for bone in actual.size():assert(actual[bone].is_equal_approx(expected[index][bone]),"Reverse playback preserves source bones, support and equipment: %s %s %s"%[id,promotion,index])
     assert(actor.socket_position("impact").is_finite());samples+=1
    rise.custom_step(.13);assert(not actor.player.is_playing() and is_equal_approx(actor.player.current_animation_position,mapping.from))
    await actor.pose("idle",.03).finished
    assert(actor.pose_name=="idle" and actor.player.get_playing_speed()>0,"Standing recovery restores ordinary forward idle")
    actor.queue_free();await process_frame;outfits+=1
 var fighters=Fighters.new()
 for source in rules.roster:
  var unit=source.duplicate(true);unit.team="player"
  var actor=fighters.build(world,unit,Vector3.ZERO);actor.set_process(false)
  actor.pose("down",.1).custom_step(.11);actor.apply_constraints();var low=actor.socket_position("recovery");var low_head=actor.bones.Head.global_position.y
  var rise=actor.pose("revive",.12);rise.pause();actor.apply_constraints()
  assert(actor.socket_position("recovery").distance_to(low)<.0001,"Starting revival keeps the current wounded support, including mounted pelvis height")
  rise.custom_step(.13);actor.apply_constraints()
  assert(actor.bones.Head.global_position.y>low_head+.05 and actor.socket_position("recovery").is_finite(),"The current-model recipient rises to its ready height")
  actor.queue_free();await process_frame
 assert(rules.save_data("camp")==saved)
 await check_warden_recoveries(world)
 await check_sable_recoveries(world)
 await check_tem_recoveries(world)
 await check_arden_recoveries(world)
 await check_jory_recoveries(world)
 await check_jory_foot_recoveries(world)
 world.queue_free();await process_frame
 print("PASS: %d revised recruit/base/promotion outfits, %d reverse fall samples with exact source bones/support and forward idle restoration, plus all 24 current-model continuous recovery starts; campaign unchanged"%[outfits,samples])
 quit()

func check_ranger_recovery(actor,tem=false):
 var rig=actor.skeletons[0]
 var cache=Vertices.prepare(actor).filter(func(entry):
  var material=entry[0].get_active_material(0)
  return not (material is ShaderMaterial and material.get_shader_parameter("cloth_floor_enabled")))
 actor.pose("down",.1).custom_step(.11)
 var wounded=pose_snapshot(rig)
 var weapon=actor.equipment.get_node("Weapon")
 var nocked_arrow=weapon.get_node("NockedArrow")
 var lowered=weapon.global_transform
 var mapping=actor.poses.revive
 assert(mapping.clip==(Recovery.TEM_CLIP if tem else Recovery.RANGER_CLIP))
 var rise=actor.pose("revive",mapping.duration);rise.pause()
 assert(actor.player.get_playing_speed()>0 and actor.portrait_art.motion.authored)
 for bone in wounded.size():assert(wounded[bone].is_equal_approx(rig.get_bone_pose(bone)))
 assert(weapon.global_transform.is_equal_approx(lowered),"The bow begins exactly where it was held on the ground")
 var foot_l=rig.find_bone("foot_l");var foot_r=rig.find_bone("foot_r");var palm=rig.find_bone("hand_l")
 var supporting=foot_r if tem else foot_l
 var planted=Vector3.ZERO
 var stock: Array=actor.equipment.stock.map(func(arrow):return arrow.visible)
 for step in range(21):
  actor.player.seek(step/20.0*mapping.duration,true,true);actor.refresh_skeleton()
  var floor_y=Vertices.minimum(actor,cache)-actor.global_position.y
  assert(floor_y>=-.002,"The fitted clothing and equipment stay off the ground at %s: %s"%[step,floor_y])
  assert(not nocked_arrow.visible and actor.equipment.stock.map(func(arrow):return arrow.visible)==stock)
  assert(rig.get_bone_global_pose(foot_l).origin.y<.30 and rig.get_bone_global_pose(foot_r).origin.y<.30)
  if step==5 and not tem:assert(rig.get_bone_global_pose(palm).origin.y<.17)
  if step==11 and tem:assert(rig.get_bone_global_pose(palm).origin.distance_to(rig.get_bone_global_pose(rig.find_bone("spine_02")).origin)<.35)
  if step==8:planted=rig.get_bone_global_pose(supporting).origin
  if step>8:assert(planted.distance_to(rig.get_bone_global_pose(supporting).origin)<.015)
 rise.custom_step(mapping.duration+.01)
 var standing=pose_snapshot(rig)
 var ready_bow=weapon.global_transform
 actor.pose("idle",.03).pause()
 actor.player.advance(.02);actor.player.seek(actor.poses.idle.from,true,true);actor.refresh_skeleton()
 for bone in standing.size():assert(standing[bone].is_equal_approx(rig.get_bone_pose(bone)))
 assert(weapon.global_transform.is_equal_approx(ready_bow),"The bow settles into forward carry at the exact idle endpoint")

func check_warden_recoveries(world: Node3D):
 var draft=Draft.new();draft.load_roads_between_template()
 var rules=Rules.new(draft.compile().content)
 var models=SourceModels.new(["warden","warden_female"])
 var samples=0
 for id in Recovery.DURATIONS:
  for promotion in ["","luminary","wayfarer"]:
   var unit=rules.recruit_templates[id].duplicate(true);rules.initialize_recruit(unit)
   unit.id=Cast.rig_for(id);unit.company_identity=id;unit.team="player";unit.promotion=promotion
   unit.item="beacon_staff" if promotion=="wayfarer" else "mend_staff" if promotion=="luminary" else "field_staff"
   var actor=models.build(world,unit,Vector3(26,.65,0),true)
   assert(actor!=null and actor.poses.revive.clip==Recovery.CLIP)
   await process_frame
   actor.set_process(false)
   var rig: Skeleton3D=actor.skeletons[0]
   var cache=Vertices.prepare(actor).filter(func(entry):
    var material=entry[0].get_active_material(0)
    return not (material is ShaderMaterial and material.get_shader_parameter("cloth_floor_enabled")))
   var down=actor.pose("down",.1);down.custom_step(.11)
   var wounded=pose_snapshot(rig)
   var staff=actor.socket_position("projectile")
   var rise=actor.pose("revive",actor.poses.revive.duration);rise.pause()
   assert(actor.player.get_playing_speed()>0 and actor.pose_name=="revive")
   assert(actor.portrait_art.motion.authored and actor.socket_position("projectile").is_equal_approx(staff))
   var first=pose_snapshot(rig)
   for bone in wounded.size():assert(wounded[bone].is_equal_approx(first[bone]))
   var left: int=rig.find_bone("foot_l")
   var right: int=rig.find_bone("foot_r")
   var hand: int=rig.find_bone("hand_l")
   var knee: int=rig.find_bone("calf_l")
   var chest: int=rig.find_bone("spine_02")
   var left_start=rig.get_bone_global_pose(left).origin
   var right_support=Vector3.ZERO
   var duration: float=actor.poses.revive.duration
   for step in range(21):
    var time=step/20.0
    actor.player.seek(time*duration,true,true);actor.refresh_skeleton()
    var floor_y=Vertices.minimum(actor,cache)-actor.global_position.y
    assert(floor_y>=-.002,"Rigid costume and held staff must clear the arena floor: %s %s %s %s"%[id,promotion,time,floor_y])
    if step==6:
     assert(rig.get_bone_global_pose(left).origin.distance_to(left_start)<.012)
     assert(rig.get_bone_global_pose(hand).origin.y<.16,"Free palm braces while the first heel tucks")
    if step==9:right_support=rig.get_bone_global_pose(right).origin
    if step>9:assert(rig.get_bone_global_pose(right).origin.distance_to(right_support)<.014,"The supporting foot stays planted during the rise")
    if step==13:
     var palm=rig.get_bone_global_pose(hand).origin
     var thigh_gap=palm.distance_to(rig.get_bone_global_pose(knee).origin)
     var chest_gap=palm.distance_to(rig.get_bone_global_pose(chest).origin)
     assert(thigh_gap+.15<chest_gap if id=="recruit_meret" else chest_gap+.06<thigh_gap)
    samples+=1
   rise.custom_step(duration+.01)
   var standing=pose_snapshot(rig)
   var ready=actor.pose("idle",.03);ready.pause()
   actor.player.advance(.02);actor.player.seek(actor.poses.idle.from,true,true);actor.refresh_skeleton()
   var idle=pose_snapshot(rig)
   for bone in idle.size():assert(standing[bone].is_equal_approx(idle[bone]))
   actor.queue_free();await process_frame
 print("PASS: ",samples," authored Warden recovery samples across six outfits keep fitted endpoints, moving heels, planted support, two free-hand gestures, and rigid outfit clearance")

func check_sable_recoveries(world: Node3D):
 var draft=Draft.new();draft.load_roads_between_template()
 var rules=Rules.new(draft.compile().content)
 var models=SourceModels.new(["knight_female"])
 var count=0
 for promotion in ["","bastion","sentinel"]:
  var unit=rules.recruit_templates["recruit_sable"].duplicate(true);rules.initialize_recruit(unit)
  unit.id=Cast.rig_for("recruit_sable");unit.company_identity="recruit_sable";unit.team="player";unit.promotion=promotion
  unit.item="pike" if promotion=="bastion" else "javelin" if promotion=="sentinel" else "iron_lance"
  var actor=models.build(world,unit,Vector3(33,.65,0),true)
  assert(actor!=null and actor.poses.revive.clip==Recovery.SABLE_CLIP)
  await process_frame;actor.set_process(false)
  var rig: Skeleton3D=actor.skeletons[0]
  var shield=rig.get_node("KnightShield/Plate")
  var shield_fit=shield.transform
  var cache=Vertices.prepare(actor).filter(func(entry):
   var material=entry[0].get_active_material(0)
   return not (material is ShaderMaterial and material.get_shader_parameter("cloth_floor_enabled")))
  actor.pose("down",.1).custom_step(.11)
  var wounded=pose_snapshot(rig)
  var right=rig.find_bone("foot_r");var left=rig.find_bone("foot_l")
  var mapping=actor.poses.revive
  var rise=actor.pose("revive",mapping.duration);rise.pause()
  assert(actor.player.get_playing_speed()>0 and actor.portrait_art.motion.authored)
  for bone in wounded.size():assert(wounded[bone].is_equal_approx(rig.get_bone_pose(bone)))
  var right_support=Vector3.ZERO
  for step in range(41):
   var time=step/40.0
   actor.player.seek(time*mapping.duration,true,true);actor.refresh_skeleton()
   assert(shield.transform==shield_fit)
   var lowest=Vertices.minimum(actor,cache)-actor.global_position.y
   assert(lowest>=-.002,"Sable’s shield, lance and rigid outfit clear the floor: %s %s %s"%[promotion,time,lowest])
   if step==17:right_support=rig.get_bone_global_pose(right).origin
   if step>17:assert(right_support.distance_to(rig.get_bone_global_pose(right).origin)<.018)
   if step>=28:assert(rig.get_bone_global_pose(left).origin.y<.16)
   count+=1
  rise.custom_step(mapping.duration+.01)
  var standing=pose_snapshot(rig)
  actor.pose("idle",.03).pause()
  actor.player.advance(.02);actor.player.seek(actor.poses.idle.from,true,true);actor.refresh_skeleton()
  for bone in standing.size():assert(standing[bone].is_equal_approx(rig.get_bone_pose(bone)))
  actor.queue_free();await process_frame
 print("PASS: ",count," fitted Sable rises preserve the shield, right-foot support, floor clearance and both exact endpoints across the Knight and both promotions")

func check_tem_recoveries(world: Node3D):
 var draft=Draft.new();draft.load_roads_between_template()
 var rules=Rules.new(draft.compile().content)
 var models=SourceModels.new(["ranger_male"])
 for promotion in ["","sharpshooter","pathfinder"]:
  var unit=rules.recruit_templates["recruit_tem"].duplicate(true);rules.initialize_recruit(unit)
  unit.id=Cast.rig_for("recruit_tem");unit.company_identity="recruit_tem";unit.team="player";unit.promotion=promotion
  unit.item="recurve" if promotion=="sharpshooter" else "longbow" if promotion=="pathfinder" else "scout_bow"
  var actor=models.build(world,unit,Vector3(28,.65,0),true)
  assert(actor!=null and actor.equipment.stock.size()==4)
  await process_frame;actor.set_process(false)
  check_ranger_recovery(actor,true)
  actor.queue_free();await process_frame
 print("PASS: Tem’s Ranger, Sharpshooter, and Pathfinder recoveries plant the right foot, keep the quiver stocked, and carry the empty bow continuously into idle")

func check_arden_recoveries(world: Node3D):
 var draft=Draft.new();draft.load_roads_between_template()
 var rules=Rules.new(draft.compile().content)
 var models=SourceModels.new(["vanguard_male"])
 var count=0
 for promotion in ["","standard_bearer","dawnblade"]:
  var unit=rules.recruit_templates["recruit_arden"].duplicate(true);rules.initialize_recruit(unit)
  unit.id=Cast.rig_for("recruit_arden");unit.company_identity="recruit_arden";unit.team="player";unit.promotion=promotion
  for item in ["iron_sword","estoc"]:
   unit.item=item
   var actor=models.build(world,unit,Vector3(26,.65,0),true)
   assert(actor!=null and actor.poses.revive.clip==Recovery.ARDEN_CLIP)
   await process_frame;actor.set_process(false)
   var rig: Skeleton3D=actor.skeletons[0]
   var weapon=actor.equipment.get_node("Weapon")
   var cache=Vertices.prepare(actor).filter(func(entry):
    var material=entry[0].get_active_material(0)
    return not (material is ShaderMaterial and material.get_shader_parameter("cloth_floor_enabled")))
   actor.pose("down",.1).custom_step(.11)
   var wounded=pose_snapshot(rig)
   var low_sword=weapon.global_transform
   var mapping=actor.poses.revive
   var rise=actor.pose("revive",mapping.duration);rise.pause()
   assert(actor.player.get_playing_speed()>0 and actor.portrait_art.motion.authored)
   for bone in wounded.size():assert(wounded[bone].is_equal_approx(rig.get_bone_pose(bone)))
   assert(weapon.global_transform.is_equal_approx(low_sword))
   var left=rig.find_bone("foot_l")
   var planted=Vector3.ZERO
   for step in range(21):
    actor.player.seek(step/20.0*mapping.duration,true,true);actor.refresh_skeleton()
    var floor_y=Vertices.minimum(actor,cache)-actor.global_position.y
    assert(floor_y>=-.002,"The blade and rigid outfit clear the floor: %s %s %s %s"%[promotion,item,step,floor_y])
    if step==6:assert(rig.get_bone_global_pose(rig.find_bone("hand_l")).origin.y<.22)
    if step==9:planted=rig.get_bone_global_pose(left).origin
    if step>9:assert(planted.distance_to(rig.get_bone_global_pose(left).origin)<.018)
    count+=1
   rise.custom_step(mapping.duration+.01)
   var standing=pose_snapshot(rig)
   var ready_sword=weapon.global_transform
   actor.pose("idle",.03).pause()
   actor.player.advance(.02);actor.player.seek(actor.poses.idle.from,true,true);actor.refresh_skeleton()
   for bone in standing.size():assert(standing[bone].is_equal_approx(rig.get_bone_pose(bone)))
   assert(weapon.global_transform.is_equal_approx(ready_sword),"Recovery and idle sword poses must join for %s %s: %s vs %s"%[promotion,item,ready_sword,weapon.global_transform])
   actor.queue_free();await process_frame
 print("PASS: ",count," fitted Arden recovery samples keep the free palm low, plant the left boot and carry sword or estoc into the exact ready pose")

func check_jory_recoveries(world: Node3D):
 var draft=Draft.new();draft.load_roads_between_template()
 var rules=Rules.new(draft.compile().content)
 var models=SourceModels.new(["rider_male"])
 var count=0
 for promotion in ["","outrider","iron_lancer"]:
  var unit=rules.recruit_templates["recruit_jory"].duplicate(true);rules.initialize_recruit(unit)
  unit.id=Cast.rig_for("recruit_jory");unit.company_identity="recruit_jory";unit.team="player";unit.promotion=promotion
  unit.item="javelin" if promotion=="outrider" else "pike" if promotion=="iron_lancer" else "iron_lance"
  var actor=models.build(world,unit,Vector3(32,.64,0),true)
  assert(actor!=null and actor.poses.revive.clip==Recovery.JORY_CLIP)
  await process_frame;actor.set_process(false)
  var rig: Skeleton3D=actor.skeletons[0]
  var mount=actor.model.get_node("Mount")
  mount.set_process(false)
  var weapon=actor.equipment.get_node("Weapon")
  actor.pose("down",.1).custom_step(.11)
  var wounded=pose_snapshot(rig)
  var dropped_weapon=weapon.global_transform
  var mapping=actor.poses.revive
  var rise=actor.pose("revive",mapping.duration);rise.pause()
  assert(actor.player.get_playing_speed()>0 and actor.portrait_art.motion.authored)
  for bone in wounded.size():assert(wounded[bone].is_equal_approx(rig.get_bone_pose(bone)),"Wounded pose changed at %s: %s vs %s"%[rig.get_bone_name(bone),wounded[bone],rig.get_bone_pose(bone)])
  assert(weapon.global_transform.is_equal_approx(dropped_weapon),"The lance starts in the same wounded carry")
  var hooves=[]
  for foot in range(4):hooves.append(mount.bones["HorseFoot"+str(foot)].global_position)
  var initial_rein_gap=actor.socket_position("rein_grip").distance_to(mount.rein_hand_target())
  for step in range(31):
   actor.player.seek(step/30.0*mapping.duration,true,true);actor.refresh_skeleton()
   assert(absf(mount.ground_contact_position().y-actor.global_position.y)<.005)
   for foot in range(4):assert(mount.bones["HorseFoot"+str(foot)].global_position.distance_to(hooves[foot])<.015)
   var rein_gap=actor.socket_position("rein_grip").distance_to(mount.rein_hand_target())
   assert(rein_gap<initial_rein_gap+.02,"The rein stays seated at %s: gap %s, wounded gap %s"%[step,rein_gap,initial_rein_gap])
   if step==13:assert(mount.brace.x>.045)
   count+=1
  rise.custom_step(mapping.duration+.01)
  var standing=pose_snapshot(rig)
  var ready_weapon=weapon.global_transform
  actor.pose("idle",.03).pause()
  actor.player.advance(.02);actor.player.seek(actor.poses.idle.from,true,true);actor.refresh_skeleton()
  for bone in standing.size():assert(standing[bone].is_equal_approx(rig.get_bone_pose(bone)))
  assert(weapon.global_transform.is_equal_approx(ready_weapon) and mount.brace==Vector3.ZERO)
  actor.queue_free();await process_frame
 print("PASS: ",count," Jory recovery poses keep the lance, rein grip, and four planted hooves between the exact wounded and ready endpoints")

func check_jory_foot_recoveries(world: Node3D):
 var draft=Draft.new();draft.load_roads_between_template()
 var rules=Rules.new(draft.compile().content)
 var models=SourceModels.new(["rider_male"])
 var count=0
 for promotion in ["","outrider","iron_lancer"]:
  var unit=rules.recruit_templates["recruit_jory"].duplicate(true);rules.initialize_recruit(unit)
  unit.id=Cast.rig_for("recruit_jory");unit.company_identity="recruit_jory";unit.team="player";unit.promotion=promotion;unit.dismounted=true
  for item in ["iron_lance","pike","javelin"]:
   unit.item=item
   var actor=models.build(world,unit,Vector3(32,.64,0),true)
   assert(actor!=null and not actor.model.has_node("Mount") and actor.poses.revive.clip==Recovery.JORY_FOOT_CLIP)
   await process_frame;actor.set_process(false)
   var rig: Skeleton3D=actor.skeletons[0]
   var weapon=actor.equipment.get_node("Weapon")
   var surfaces=Vertices.prepare(actor,func(material):
    return not (material is ShaderMaterial and material.get_shader_parameter("cloth_floor_enabled")))
   actor.pose("down",.1).custom_step(.11)
   var wounded=pose_snapshot(rig)
   var lowered_lance=weapon.global_transform
   var mapping=actor.poses.revive
   var rise=actor.pose("revive",mapping.duration);rise.pause()
   assert(actor.player.get_playing_speed()>0 and actor.portrait_art.motion.authored)
   for bone in wounded.size():assert(wounded[bone].is_equal_approx(rig.get_bone_pose(bone)))
   assert(weapon.global_transform.is_equal_approx(lowered_lance))
   var right=rig.find_bone("foot_r")
   var planted=Vector3.ZERO
   var previous=lowered_lance
   for step in range(25):
    actor.player.seek(step/24.0*mapping.duration,true,true);actor.refresh_skeleton()
    var lance=weapon.global_transform
    assert(lance.origin.distance_to(previous.origin)<.18)
    assert(lance.basis.get_rotation_quaternion().angle_to(previous.basis.get_rotation_quaternion())<.43)
    var floor_y=Vertices.minimum(actor,surfaces)-actor.global_position.y
    assert(floor_y>=-.003,"Lance and outfit floor clearance: %s %s step %d at %f"%[promotion,item,step,floor_y])
    if step==10:planted=rig.get_bone_global_pose(right).origin
    if step>10:assert(planted.distance_to(rig.get_bone_global_pose(right).origin)<.019)
    previous=lance;count+=1
   rise.custom_step(mapping.duration+.01)
   var standing=pose_snapshot(rig)
   var ready_lance=weapon.global_transform
   actor.pose("idle",.03).pause()
   actor.player.advance(.02);actor.player.seek(actor.poses.idle.from,true,true);actor.refresh_skeleton()
   for bone in standing.size():assert(standing[bone].is_equal_approx(rig.get_bone_pose(bone)))
   assert(weapon.global_transform.is_equal_approx(ready_lance))
   actor.queue_free();await process_frame
 print("PASS: ",count," dismounted Jory poses keep the right boot planted and carry three lances from the floor into guard across three outfits")
