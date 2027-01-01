extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Door=preload("res://scripts/death_door.gd")
const Heal=preload("res://scripts/combat_heal.gd")
const Director=preload("res://scripts/combat_camera.gd")
const Caption=preload("res://scripts/combat_caption.gd")
const SpritePlayer=preload("res://visuals/sprite_player.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Recovery=preload("res://scripts/fighter_recovery.gd")
const Staff=preload("res://scripts/charter_staff_motion.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
func _initialize():call_deferred("run")
func canonical(data):return JSON.parse_string(JSON.stringify(data))
func unit(game,id):return game.units.filter(func(u):return u.id==id)[0]
func run():
 var viewport=SubViewport.new();viewport.size=Vector2i(1440,900);viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED;root.add_child(viewport)
 var app=load("res://main.tscn").instantiate();app.settings_path="";app.save_path="/private/tmp/poem-revival-feedback-%d.json"%Time.get_ticks_usec();viewport.add_child(app);await process_frame
 app.preferences.values.auto_end=false
 var cases=[
  ["field","current","all",Vector2i(1024,640)],
  ["field","revised","all",Vector2i(1440,900)],
  ["carried","current","all",Vector2i(1280,720)],
  ["carried","revised","all",Vector2i(1024,640)],
  ["surrounded","revised","all",Vector2i(720,960)],
  ["mounted","current","all",Vector2i(1280,720)],
  ["mounted","revised","all",Vector2i(1440,900)],
  ["field","current","map",Vector2i(1024,640)],
  ["carried","current","map",Vector2i(1280,720)],
  ["surrounded","current","map",Vector2i(1440,900)],
  ["normal","current","map",Vector2i(1024,640)],
  ["skip_windup","revised","all",Vector2i(1440,900)],
  ["skip_arrival","revised","all",Vector2i(1280,720)]
 ]
 var rise_sides={}
 var staff_items=["field_staff","mend_staff","beacon_staff","vigil_staff"]
 var cast_modes={"all":{},"map":{}}
 var cast_counts={"all":0,"map":0}
 for sample in cases:
  viewport.size=sample[3];await process_frame
  app.preferences.values.combat=sample[2];app.preferences.values.character_models=sample[1]
  app.game.new_campaign(true);app.game.death_door=true;app.game.action_saves=true
  if sample[0]=="mounted":app.game.chapter=2;app.game.deployed.erase("sera");app.game.deployed.append("bram")
  app.game.start_battle()
  var carrier=unit(app.game,"oren");var patient=unit(app.game,"bram" if sample[0]=="mounted" else "sera");var healer=unit(app.game,"ivo")
  healer.item=staff_items[cast_counts[sample[2]]%staff_items.size()]
  app.game.normalize_equipment(healer)
  cast_counts[sample[2]]+=1
  var crystal=app.fighters.EquipmentVisuals.staff_core(healer.item)
  carrier.x=3;carrier.y=3;patient.x=2;patient.y=3;healer.x=2;healer.y=4
  if sample[0]=="field" and sample[1]=="revised":healer.y=2
  if sample[0]=="mounted":unit(app.game,"lyra").x=1;unit(app.game,"lyra").y=4
  patient.hp=patient.max_hp-6 if sample[0]=="normal" else 0
  if sample[0]!="normal":Door.fall(app.game,patient)
  var carried=sample[0] in ["carried","surrounded"]
  if carried:
   assert(Door.rescue(app.game,carrier,patient));healer.x=2;healer.y=3
   if sample[0]=="surrounded":
    var blockers=app.game.units.filter(func(u):return u.id not in [carrier.id,patient.id]).slice(0,4)
    for i in range(4):
     var tile=Vector2i(3,3)+[Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN][i];blockers[i].x=tile.x;blockers[i].y=tile.y
    assert(Door.drop_positions(app.game,carrier).is_empty())
  app.make_map();app.show_battle();app.selected=healer;app.update_side();await process_frame;await process_frame
  assert(app.game.can_heal(healer,patient))
  var rng=app.game.rng.state;var before_camera=app.map_navigation.capture_view()
  if carried:app.heal_carried_ally(patient)
  else:app.click_tile(app.game.pos(patient))
  assert(app.busy and patient.hp>0 and not Door.downed(patient) and healer.acted)
  if sample[0]!="normal":assert(patient.acted)
  if sample[0]=="surrounded":assert(patient.get("carried_by","")==carrier.id)
  if sample[0]=="carried":
   assert(not patient.has("carried_by") and app.unit_nodes.has(patient.id))
   var figure=app.unit_nodes[patient.id]
   assert(figure.downed and figure.player.state=="hurt" and is_zero_approx(figure.hp_ratio),
    "A patient set down for staff treatment still looks wounded before the light arrives")
  var resolved=canonical(app.game.save_data("battle"));var saved=Rules.new()
  assert(saved.load_game(app.save_path)=="battle" and canonical(saved.save_data("battle"))==resolved,"Recovery commits before its presentation")
  var carrier_cut=sample[0]=="surrounded" and sample[2]!="map"
  var carrier_reveals={}
  var uncarried_reveals={}
  var saw_ivo_gesture=false
  var saw_caption=false;var saw_map=false;var skipped=false;var arrived=false;var saw_zero=false;var saw_map_flight=false;var saw_wounded=false;var saw_rise=false;var saw_follow=false;var deadline=Time.get_ticks_msec()+15000
  while app.busy and Time.get_ticks_msec()<deadline:
   await process_frame
   var caption=app.ui.get_node_or_null("CombatCaption");var effect=app.stage.get_node_or_null("CombatHeal")
   if effect!=null:record_cast(effect,crystal,cast_modes.all,healer.item)
   if effect!=null and effect.has_arrived:arrived=true
   var hud=app.ui.get_node_or_null("CombatHUD")
   var directors=app.stage.get_children().filter(func(node):return node is Director)
   if hud!=null and app.stage.visible and not directors.is_empty():
    var director=directors[0]
    assert(director.staff_exchange,"A real staff action uses the support framing")
    var anchors=[director.subjects[1].socket_position("gaze")]
    if not arrived or director.subject_coverage.x==1.0:
     anchors.append_array([director.subjects[0].socket_position("projectile"),director.subjects[0].socket_position("gaze")])
    else:
     assert(arrived and director.subject_coverage.y==1.0,"The patient close-up begins at staff contact")
    for point in anchors:
     var pixel=app.camera.unproject_position(point)
     assert(pixel.x>=24 and pixel.x<=sample[3].x-24,"Staff anchor %s projects to %s in %s"%[point,pixel,sample])
   if sample[0]!="normal" and sample[2]!="map" and not directors.is_empty() and app.stage.visible:
    var subjects=directors[0].subjects
    var recovering=subjects[1]
    if sample[1]=="revised" and subjects[0].pose_name=="cast":
     assert(subjects[0].poses.cast.clip==Staff.REVIVAL)
     saw_ivo_gesture=true
    assert(recovering.kind==patient.weapon,"The arena recipient matches the resolved patient")
    if not arrived:
     assert(recovering.pose_name=="down","The zero-health recipient stays wounded before staff light arrives");saw_wounded=true
    elif recovering.pose_name=="revive":
     saw_rise=true
     rise_sides[recovering.position.x>subjects[0].position.x]=true
     if effect!=null:
      assert(effect.recipient.get_ref()==recovering,"Recovery light follows the rising recipient");saw_follow=true
   if hud!=null and sample[0]!="normal" and is_zero_approx(hud.records[patient.id].meter.value):saw_zero=true
   if caption!=null and caption.visible:
    assert(arrived and caption.text=="REVIVED · ACTION SPENT","Revival is announced only after staff light arrives")
    assert(caption.plate.bg_color==Caption.PALETTES.revival.background)
    assert(Rect2(Vector2.ZERO,Vector2(sample[3])).encloses(caption.get_global_rect()))
    assert(caption.size.x>=caption.get_minimum_size().x)
    if hud!=null:assert(not caption.get_global_rect().intersects(hud.records[patient.id].plate.get_global_rect()))
    saw_caption=true
   var map_effect=app.pieces.get_node_or_null("MapHeal")
   if map_effect!=null:record_cast(map_effect,crystal,cast_modes.map,healer.item)
   if map_effect!=null and not map_effect.has_arrived:
    saw_map_flight=true
    assert(not map_effect.glow.visible and app.ui.get_node_or_null("MapRecoveryCue")==null,"Map recovery waits for the recipient seal to open")
    if app.unit_nodes.has(patient.id) and sample[0]!="normal":assert(app.unit_nodes[patient.id].hp_ratio==0)
   var cue=app.ui.get_node_or_null("MapRecoveryCue")
   if cue!=null:
    if map_effect!=null:assert(map_effect.has_arrived)
    if app.unit_nodes.has(patient.id):
     var recovered=app.unit_nodes[patient.id]
     assert(is_equal_approx(recovered.hp_ratio,float(patient.hp)/patient.max_hp) and not recovered.downed and recovered.rescue_marker==null,"Map revival clears the wounded pose/countdown and restores health at contact")
    assert(cue.text.begins_with("+" if sample[0]=="normal" else "Revived · +"))
    var bounds=cue.get_global_rect();assert(Rect2(Vector2.ZERO,Vector2(sample[3])).encloses(bounds))
    if is_instance_valid(app.terrain_card):assert(not bounds.intersects(app.terrain_card.get_global_rect()))
    saw_map=true
   var playback=app.ui.get_node_or_null("CombatPlayback")
   if sample[0]=="carried" and playback!=null and app.world.visible:
    var veil=app.ui.get_node("CombatTransition")
    var figure=app.unit_nodes[patient.id]
    var healed=saw_caption and veil.revealing
    assert(figure.downed!=healed and (figure.player.state=="idle" if healed else figure.player.state=="hurt"))
    uncarried_reveals[healed]=true
   if carrier_cut and playback!=null and app.world.visible and not app.unit_nodes[carrier.id].tactical_details_visible:
    var veil=app.ui.get_node("CombatTransition")
    assert(not app.unit_nodes.has(patient.id),"A carried passenger has no separate tactical figure")
    assert(app.unit_nodes[carrier.id].sprite.no_depth_test and app.unit_nodes[healer.id].sprite.no_depth_test,
     "The caster and the carrier are the two visible subjects of a carried revival")
    var facing=SpritePlayer.facing_for_step(app.game.pos(healer)-app.game.pos(carrier))
    assert(app.unit_nodes[carrier.id].player.facing==facing,"The carrier faces the caster for the tactical approach")
    carrier_reveals[veil.revealing]=true
   if carrier_cut and hud!=null:
    assert(hud.records.has(patient.id) and not hud.records.has(carrier.id),"The close-up shows the actual patient’s health")
   if playback!=null and not skipped:
    if sample[0]=="skip_windup" and caption!=null and not arrived:playback.request_skip();skipped=true
    elif sample[0]=="skip_arrival" and saw_caption:playback.request_skip();skipped=true
   if is_instance_valid(app.reward_panel):app.reward_panel.request_continue()
  assert(not app.busy and canonical(app.game.save_data("battle"))==resolved and app.game.rng.state==rng)
  if carrier_cut:
   assert(carrier_reveals.size()==2 and app.unit_nodes[carrier.id].sprite.no_depth_test)
  if sample[0]=="carried" and sample[2]!="map":assert(uncarried_reveals.size()==2)
  if sample[2]=="map":assert(saw_map and saw_map_flight and not saw_caption and app.pieces.get_node_or_null("MapHeal")==null)
  elif sample[0]=="skip_windup":assert(skipped and not saw_caption)
  else:assert(saw_caption and saw_zero and saw_wounded and saw_rise and saw_follow)
  if sample[1]=="revised" and sample[2]=="all" and sample[0]!="skip_windup":assert(saw_ivo_gesture)
  if sample[0]=="skip_arrival":assert(skipped)
  if sample[2]!="map":assert(app.map_navigation.capture_view()==before_camera)
  assert(app.ui.get_node_or_null("CombatCaption")==null and app.ui.get_node_or_null("MapRecoveryCue")==null and app.stage.get_node_or_null("CombatHeal")==null)
  assert(saved.load_game(app.save_path)=="battle" and canonical(saved.save_data("battle"))==resolved)
 assert(rise_sides.size()==2,"Actual revivals place the patient on both sides of the healer")
 assert(cast_modes.all.size()==4 and cast_modes.map.size()==4,"Actual staff actions use all four crystal colors on the map and in close-up")
 await exercise_charter_rise(app,viewport)
 await check_bridge_revival(app,viewport)
 await Shutdown.dispose(app);viewport.queue_free();await process_frame
 print("PASS: thirteen real healing flows including a portrait carried revival with the carrier framed on the map, actual patient in the close-up, wounded-to-rising poses, followed light, caption bounds, committed recovery and exact RNG/checkpoints")
 quit()

func record_cast(effect,crystal: Color,seen: Dictionary,item: String):
 if seen.has(item):return
 assert(effect.source_spark!=null and effect.crystal==crystal,
  "The actual staff invocation uses the equipped crystal hue")
 assert(effect.source_spark.global_position.is_equal_approx(effect.origin),"The crown flash stays anchored")
 seen[item]=true

func exercise_charter_rise(app,viewport: SubViewport):
 var edition=app.roads_between_campaign()
 var game=Rules.new(edition.content)
 app.enter_campaign_preview(game,edition.story,app.save_path+".charter","title")
 app.preferences.values.combat="all";app.preferences.values.character_models="revised"
 assert(Debug.start(game,"charter_recovery",180652))
 for id in ["recruit_meret","recruit_linnet"]:
  viewport.size=Vector2i(1440,900) if id=="recruit_meret" else Vector2i(1024,640)
  app.make_map();app.show_battle();await process_frame
  var patient=unit(game,id)
  var healer=unit(game,"ivo" if id=="recruit_meret" else "esme")
  app.click_tile(game.pos(healer));app.click_tile(game.pos(patient))
  assert(patient.hp>0 and patient.acted and healer.acted and app.busy)
  var committed=canonical(game.save_data("battle"))
  var checkpoint=Rules.new(edition.content)
  assert(checkpoint.load_game(app.campaign_save_path())=="battle" and canonical(checkpoint.save_data("battle"))==committed)
  var peak=0.0
  var skipped=false
  var deadline=Time.get_ticks_msec()+12000
  while app.busy and Time.get_ticks_msec()<deadline:
   await process_frame
   var directors=app.stage.get_children().filter(func(node):return node is Director)
   if skipped or directors.is_empty():continue
   var director=directors[0]
   var actor=director.subjects[1]
   if actor.pose_name!="revive":continue
   assert(actor.poses.revive.clip==Recovery.CLIP and director.subject_coverage==Vector2(0,1))
   peak=maxf(peak,actor.player.current_animation_position/actor.poses.revive.duration)
   var point=app.camera.unproject_position(actor.socket_position("gaze"))
   assert(Rect2(Vector2.ZERO,Vector2(viewport.size)).has_point(point),"The rising patient stays in frame")
   if id=="recruit_linnet" and peak>.46 and not skipped:
    app.ui.get_node("CombatPlayback").request_skip();skipped=true
  assert(not app.busy and canonical(game.save_data("battle"))==committed)
  assert(skipped if id=="recruit_linnet" else peak>.95)
 print("PASS: Scribe’s Close uses both Wardens’ authored rises after a normal staff action, keeps the patient in close-up, and returns a committed revival on Skip")

func check_bridge_revival(app,viewport: SubViewport):
 var game=app.game
 assert(Debug.start(game,"charter_triage",472019))
 viewport.size=Vector2i(1088,680)
 app.make_map();app.show_battle();await process_frame
 var healer=unit(game,"recruit_meret")
 var patient=unit(game,"sera")
 app.click_tile(game.pos(healer));app.click_tile(game.pos(patient))
 assert(app.busy and patient.hp>0 and healer.acted)
 var deadline=Time.get_ticks_msec()+12000
 var saw_gesture=false
 var saw_rise=false
 while app.busy and Time.get_ticks_msec()<deadline:
  await process_frame
  var directors=app.stage.get_children().filter(func(node):return node is Director)
  if directors.is_empty():continue
  var director=directors[0]
  var ranger=director.subjects[1]
  if ranger.pose_name=="revive":
   saw_rise=true
   assert(ranger.poses.revive.clip==Recovery.RANGER_CLIP)
  if ranger.pose_name!="down" or director.subject_coverage!=Vector2.ONE:continue
  var rig=ranger.model.get_node("Rig/Armature/Skeleton3D")
  for joint in ["index_04_leaf_r","index_04_leaf_l","Head"]:
   var point=rig.to_global(rig.get_bone_global_pose(rig.find_bone(joint)).origin)
   var pixel=app.camera.unproject_position(point)
   assert(pixel.x>18 and pixel.x<viewport.size.x-18,"The bridge revival keeps Sera’s %s inside the shot at %s"%[joint,pixel])
  if director.subjects[0].pose_name=="cast":saw_gesture=true
 assert(not app.busy and saw_gesture and saw_rise)
 print("PASS: Meret’s bridge revival keeps Sera’s hands and head visible through the seal, then plays her braced rise")
