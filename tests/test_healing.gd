extends SceneTree
const Shutdown=preload("helpers/game_shutdown.gd")
const Heal=preload("res://scripts/combat_heal.gd")
const MapHeal=preload("res://scripts/map_heal.gd")
const Actor=preload("res://scripts/fighter_actor.gd")
const Fighters=preload("res://scripts/fighters.gd")
const Rules=preload("res://scripts/rules.gd")
const Impact=preload("res://scripts/combat_impact.gd")
const HitStop=preload("res://scripts/combat_hit_stop.gd")
const Imported=preload("res://scripts/imported_fighter.gd")
var revised_models=false
var healer_id="ivo"
var promotion_id=""
var staff_items=["field_staff"]
var light_count=0
var harmful_count=0

func _initialize():call_deferred("run")

func watch_effect(node):
 if node is Heal:
  light_count+=1
  await process_frame
  if not is_instance_valid(node):return
  var casters=node.get_parent().get_children().filter(func(actor):return (actor is Actor or actor is Imported) and actor.pose_name=="cast")
  assert(casters.size()==1 and node.origin.distance_to(casters[0].socket_position("projectile"))<.001,"The invocation starts on the equipped staff crown")
  if revised_models:assert(casters[0].model.get_node("Identity").gaze.modifier.active,"Actual revised healing keeps looking toward the recipient")
 if node is Impact or node is HitStop:harmful_count+=1

func run():
 var world=Node3D.new();root.add_child(world);world.position=Vector3(3,0,4)
 var rules=Rules.new();var fighters=Fighters.new()
 for unit in rules.roster.filter(func(recruit):return recruit.weapon=="staff"):
  for direction in [-1,1]:
   var recruit=unit.duplicate(true);recruit.team="player"
   var actor=fighters.build(world,recruit,Vector3.ZERO);actor.rotation.y=direction*PI/2
   for key in ["cast_windup","cast"]:
    var motion=actor.pose(key,.08)
    while motion.is_running():
     await process_frame
     assert(actor.bone("Weapon").global_basis.y.dot(Vector3.UP)>.999,"Raised staff remains upright through the entire cast")
     assert(actor.socket_position("projectile").distance_to(actor.bone("Weapon").to_global(Vector3(0,.78,0)))<.0001,"The invocation is anchored to the staff’s luminous crown")
   actor.queue_free();await process_frame
 for height in [1.1,1.85]:
  var from=Vector3(5,2.0,4);var to=Vector3(9,height,4)
  var effect=Heal.new();world.add_child(effect);var motion=effect.play(from,to,Vector3(9,0,4),12)
  var reference=weakref(effect)
  assert(not effect.amount.visible,"Healing number waits for the recipient’s seal")
  assert(effect.glow.material_override.billboard_keep_scale and effect.glow.material_override.disable_fog,"Recovery bloom retains animated scale without fog revealing its transparent rectangle")
  assert(effect.source_spark.global_position.is_equal_approx(from), "Cast light stays at the crown")
  await effect.arrived
  assert(effect.amount.visible and effect.amount.text=="+12" and not effect.source_spark.visible,"Recovery cue appears when the seal opens")
  assert(effect.seal.global_position.distance_to(Vector3(9,.055,4))<.0001,"Recovery circle stays at the feet even for mounted allies")
  assert(effect.glow.global_position.distance_to(to)<.0001,"Bloom follows recipient height under transformed parents")
  await motion.finished;await process_frame
  assert(reference.get_ref()==null,"Completed recovery releases all temporary geometry")
 for connected in [true,false]:
  var effect=MapHeal.new();world.add_child(effect)
  var from=Vector3(3,.65,4);var to=Vector3(5,1.1,5)
  var flight=effect.cast(from,to,Vector3(5,.4,5),connected);flight.pause()
  assert((effect.source_spark!=null)==connected and is_zero_approx(effect.seal.material_override.albedo_color.a))
  assert(effect.find_children("*","MeshInstance3D",true,false).all(func(mesh):return mesh.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF and mesh.material_override.no_depth_test and mesh.material_override.depth_draw_mode==BaseMaterial3D.DEPTH_DRAW_DISABLED))
  flight.custom_step(.11);assert(not effect.has_arrived and not effect.glow.visible)
  flight.custom_step(.02);assert(effect.has_arrived and effect.seal.material_override.albedo_color.a>0 and (effect.source_spark==null or not effect.source_spark.visible))
  assert(effect.seal.global_position.distance_to(Vector3(5,.48,5))<.0001 and effect.glow.global_position.distance_to(to)<.0001)
  var reference=weakref(effect);flight.custom_step(.36);await process_frame
  assert(reference.get_ref()==null,"Map staff and self-use effects release at the end of the existing recovery interval")
 await verify_staff_light(world,fighters.EquipmentVisuals)
 world.queue_free();await process_frame
 var app=load("res://main.tscn").instantiate();app.settings_path="";app.save_path="/private/tmp/poem-healing-"+healer_id+"-"+promotion_id+"-test.json";root.add_child(app);await process_frame
 app.preferences.values.auto_end=false;app.preferences.values.character_models="revised" if revised_models else "current"
 if healer_id!="ivo":app.game.chapter=11
 var healer_recruit=app.game.roster.filter(func(unit):return unit.id==healer_id)[0]
 if not promotion_id.is_empty():
  healer_recruit.level=10;assert(app.game.promote(healer_recruit,promotion_id))
 if healer_id!="ivo":app.game.deployed.erase("ivo");app.game.deployed.append(healer_id)
 var cast_index=0
 app.select_score_theme()
 var score=app.score
 for mode in ["all","player","map","skip_windup","skip_light","growth"]:
  app.game.start_battle();app.make_map();app.show_battle();app.preferences.values.combat=mode if mode in ["all","player","map"] else "all"
  app.stage.child_entered_tree.connect(watch_effect)
  var healer=app.game.units.filter(func(unit):return unit.id==healer_id)[0];var recipient=app.game.units[0]
  healer.item=staff_items[cast_index%staff_items.size()];cast_index+=1
  healer.x=4;healer.y=4;healer.xp=0;recipient.x=4;recipient.y=5;recipient.hp=recipient.max_hp-6
  if mode=="player":recipient.job="Rider"
  if mode=="growth":healer.xp=90;healer.hp=healer.max_hp-3
  var caster_hp=healer.hp;var caster_max=healer.max_hp;var saw_growth=false
  app.refresh_pieces();app.selected=healer
  var camera_position=app.camera.position;var rng=app.game.rng.state;var effect_count=light_count;var observed_hp=[];var did_skip=false
  app.click_tile(app.game.pos(recipient))
  assert(app.busy and healer.acted and healer.xp==(20 if mode=="growth" else 30) and recipient.hp==recipient.max_hp,"Staff action resolves health and experience once before presentation")
  var resolved=app.game.save_data("battle").duplicate(true)
  # Repeated input during the cutaway must not spend another action or award XP.
  app.click_tile(app.game.pos(recipient))
  while app.busy:
   await process_frame
   var hud=app.ui.get_node_or_null("CombatHUD")
   if hud!=null and not hud.is_queued_for_deletion():
    assert(not app.ui.get_node("CombatCaption").visible,"Healing uses its local number and health meter without a duplicate headline")
    observed_hp.append(hud.records[recipient.id].meter.value)
    assert(hud.records[healer.id].meter.maximum==caster_max and hud.records[healer.id].meter.value==caster_hp,"Staff cutaway retains pre-growth caster HP and maximum")
    assert(not hud.records[healer.id].stats.visible,"Healing health limits do not reveal attack statistics")
    assert(hud.records.values().all(func(record):return not record.plate.enemy and not record.matchup.visible),"Healing shows two allied nameplates")
   var actors=app.stage.get_children().filter(func(node):return (node is Actor or node is Imported) and not node.is_queued_for_deletion())
   if app.stage.visible and actors.size()==2:
    if revised_models:assert(actors[0] is Imported and actors[0].model.get_meta("character_identity")==healer_id,"Real field healing honors the campaign appearance preference")
    if not promotion_id.is_empty():assert(actors[0].get_meta("promotion_look")==promotion_id,"Real field healing retains the selected advanced outfit")
    assert(actors[1].pose_name=="idle","Ally never recoils, dodges or falls during recovery")
    if mode=="skip_windup" and actors[0].pose_name=="cast_windup":app.skip_combat=true;did_skip=true
    if mode=="skip_light" and light_count>effect_count:app.skip_combat=true;did_skip=true
   if mode=="growth" and is_instance_valid(app.reward_panel):
    assert(app.reward_panel.leveled and healer.max_hp==caster_max+2 and healer.hp==caster_hp+2,"Growth follows the cutaway with the already resolved health gain")
    saw_growth=true;app.reward_skip=true
   if mode=="map":assert(not app.stage.visible and app.camera.position==camera_position,"Quick healing retains the tactical camera")
  if mode=="growth":assert(saw_growth,"Level-up is presented after the healing cutaway")
  assert(app.game.save_data("battle")==resolved and app.game.rng.state==rng,"Animation, repeated input and skip preserve HP, XP, support and RNG")
  assert(app.world.visible and app.pieces.visible and not app.stage.visible and app.camera.position==camera_position and app.camera.projection==Camera3D.PROJECTION_ORTHOGONAL,"Staff cutaway restores the complete map view")
  assert(app.unit_nodes[healer.id].spent and app.selected==null,"Completed recovery consumes exactly one field action")
  assert(app.ui.get_node_or_null("CombatHUD")==null and app.stage.get_node_or_null("CombatHeal")==null,"Map return has no leftover recovery effect or HUD")
  if mode in ["skip_windup","skip_light"]:assert(did_skip,"Skip was exercised during the intended phase")
  assert(light_count-effect_count==(0 if mode in ["map","skip_windup"] else 1),"Animation preference and early skip control the cast: "+mode)
  if mode!="map":
   assert(not observed_hp.is_empty() and observed_hp[0]==recipient.max_hp-6,"Close-up begins with the pre-heal HP")
   for i in range(1,observed_hp.size()):assert(observed_hp[i]>=observed_hp[i-1],"Recovery meter only rises")
   if mode not in ["skip_windup","skip_light"]:assert(is_equal_approx(observed_hp[-1],recipient.max_hp),"HP reaches the already-resolved recovery result")
  await create_timer(.5).timeout
  assert(app.score==score and absf(app.score.get_sync_stream_volume(0))<.01 and app.score.get_sync_stream_volume(1)<-59,"Staff presentation returns the existing synchronized score to calm")
 assert(harmful_count==0,"Healing never emits damaging impact or hit-stop effects")
 for player in app.sfx_players:player.stop()
 app.music.stop();await create_timer(.15).timeout;await Shutdown.dispose(app);await process_frame
 print("PASS: three staff rigs, world-space recovery, mounted recipients, real field healing, rising HP, preferences, skip cleanup and unchanged resolved progression")
 quit()

func verify_staff_light(world: Node3D,looks):
 var tints={}
 var from=Vector3(4,1.5,4)
 var to=Vector3(6,1,5)
 var staves=Rules.new().equipment.filter(func(entry):return entry.kind=="staff")
 for item in staves:
  var crystal=looks.staff_core(item.id)
  tints[crystal.to_html()]=true
  for on_map in [false,true]:
   var effect=MapHeal.new() if on_map else Heal.new()
   world.add_child(effect)
   var ground=Vector3(to.x,0,to.z)
   var invocation=effect.cast(from,to,ground,true,crystal) if on_map else effect.play(from,to,ground,10,crystal)
   invocation.pause()
   var delay=MapHeal.MAP_INVOCATION_TIME if on_map else Heal.INVOCATION_TIME
   invocation.custom_step(delay*.44)
   var source=effect.source_spark
   assert(Color(source.material_override.albedo_color,1).is_equal_approx(crystal))
   assert(source.global_position.is_equal_approx(from))
   assert(Vector2(effect.seal.global_position.x,effect.seal.global_position.z).is_equal_approx(Vector2(to.x,to.z)))
   assert(effect.seal.material_override.albedo_color.a>0 and not effect.has_arrived and not effect.glow.visible)
   invocation.custom_step(delay*.60)
   assert(effect.has_arrived and effect.glow.visible and not source.visible)
   assert(Color(effect.glow.material_override.albedo_color,1).is_equal_approx(Heal.RECOVERY_TINT))
   for mote in effect.motes:
    assert(absf(mote.global_position.x-to.x)<.6 and absf(mote.global_position.z-to.z)<.6,"Healing motes stay around the recipient")
   invocation.kill()
   effect.queue_free()
   await process_frame
 assert(tints.size()==staves.size() and looks.staff_core("missing")==looks.staff_core("field_staff"))
 var resisted=Heal.new()
 world.add_child(resisted)
 var failed=resisted.play(from,to,Vector3(to.x,0,to.z),0,looks.staff_core("vesper_staff"),Heal.RESISTED)
 failed.pause()
 failed.custom_step(Heal.INVOCATION_TIME*.44)
 assert(resisted.source_spark.visible and not resisted.seal.visible and not resisted.has_arrived)
 failed.custom_step(Heal.INVOCATION_TIME*.60)
 assert(resisted.has_arrived and not resisted.glow.visible and not resisted.source_spark.visible)
 assert(resisted.amount.visible and resisted.amount.text=="RESISTED")
 failed.kill();resisted.queue_free();await process_frame
 print("PASS: %d distinct crystal hues, anchored flashes and recipient seals, and a resisted cast without a recipient bloom"%tints.size())
