extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Tactics=preload("res://scripts/tactics.gd")
const ActionRange=preload("res://scripts/action_range.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Settings=preload("res://scripts/campaign_settings.gd")
const Imported=preload("res://scripts/imported_fighter.gd")
const CharterStaff=preload("res://scripts/charter_staff_motion.gd")
const Camera=preload("res://scripts/combat_camera.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
func _initialize():call_deferred("run")
func run():
 var draft=Draft.new();draft.load_roads_between_template();var content=draft.compile().content
 var game=Rules.new(content);game.chapter=16;game.deployed=["lyra","ivo","esme","galen"];game.trials.flags.status_staves=true;game.trials.flags.durability=true;game.start_battle()
 var staff=game.living("player").filter(func(u):return u.id=="ivo")[0]
 var aide=game.living("player").filter(func(u):return u.id=="esme")[0]
 var foe=game.living("enemy").filter(func(u):return u.weapon in ["magic","staff"])[0]
 var lead=game.living("player")[0]
 staff.item="beacon_staff";game.normalize_equipment(staff);staff.x=4;staff.y=4;foe.x=6;foe.y=4;aide.x=3;aide.y=4;lead.x=5;lead.y=4
 var before=game.Wear.remaining(game,staff,game.item_for(staff))
 assert(game.StaffArts.name_for(game,staff)=="Silence" and game.StaffArts.invoke(game,staff,foe,game.pos(foe)))
 assert(game.Wear.remaining(game,staff,game.item_for(staff))==before-1 and game.Conditions.muted(game,foe))
 assert(not game.can_attack(foe,lead) and ActionRange.tiles(game,foe,{game.pos(foe):0}).is_empty())
 var checkpoint=game.save_data("battle").duplicate(true);assert(game.valid_save(checkpoint))
 var copy=Rules.new(content);assert(copy.restore_save(checkpoint)=="battle")
 game.begin_enemy_phase();assert(game.Conditions.muted(game,foe));game.next_player_turn();assert(not game.Conditions.muted(game,foe))
 staff.item="vigil_staff";game.normalize_equipment(staff)
 assert(game.StaffArts.invoke(game,staff,foe,game.pos(foe)) and game.movement_allowance(foe)==0)
 assert(game.reachable(foe,null,25).size()==1)
 game.begin_enemy_phase();game.next_player_turn();assert(game.movement_allowance(foe)>0)
 var enemy_cleric=game.living("enemy").filter(func(u):return u.job=="Warden")[0]
 enemy_cleric.item="beacon_staff";game.normalize_equipment(enemy_cleric);enemy_cleric.x=4;enemy_cleric.y=5
 game.begin_enemy_phase()
 for unit in game.units:unit.hp=unit.max_hp
 var plan=Tactics.new().plan_healer(game,enemy_cleric,[game.pos(enemy_cleric)],[staff])
 assert(plan.action=="invoke" and plan.art=="Silence" and plan.target==staff.id)
 Tactics.new().apply_plan(game,enemy_cleric,plan);game.next_player_turn()
 assert(game.Conditions.muted(game,staff) and not game.can_heal(staff,lead))
 aide.item="mend_staff";game.normalize_equipment(aide);staff.frozen=true
 assert(game.StaffArts.name_for(game,aide)=="Restore" and game.StaffArts.invoke(game,aide,staff,game.pos(staff)))
 assert(not staff.has("frozen") and not staff.has("silenced") and game.StaffArts.name_for(game,staff)=="Freeze")
 verify_wither(content)
 await verify_wither_playback(content)
 await verify_sleep()
 await verify_discord()
 await verify_charter_binding(content)
 print("PASS: status invocations, visible hit odds, one saved roll per hostile cast, resisted effects, finite charges, Restore and Warm Granary save compatibility")
 quit()

func verify_wither(content: Dictionary):
 var game=Rules.new(content)
 assert(Debug.start(game,"bane_of_the_archive",42))
 var caster=game.at(Vector2i(6,4));var reader=game.at(Vector2i(8,4))
 var linnet=game.at(Vector2i(6,3));var lyra=game.at(Vector2i(5,3))
 var usual=lyra.unwithered_hp;var capped=lyra.max_hp
 assert(lyra.hp==capped and game.Conditions.wither_limit(usual)==capped)
 var boss=game.living("enemy").filter(func(unit):return unit.get("boss",false))[0]
 var boss_tile=game.pos(boss);boss.x=6;boss.y=5
 assert(game.StaffArts.destinations(game,caster,boss).is_empty())
 boss.x=boss_tile.x;boss.y=boss_tile.y
 reader.x=10
 assert(game.StaffArts.destinations(game,caster,reader).is_empty())
 reader.x=9
 assert(game.StaffArts.destinations(game,caster,reader)==[Vector2i(9,4)])
 reader.x=8
 var original=reader.max_hp;var rng_state=game.rng.state
 var invocation=game.StaffArts.resolve(game,caster,reader,game.pos(reader))
 assert(invocation.landed and invocation.limit_before==original and invocation.health_before==original)
 assert(reader.hp==game.Conditions.wither_limit(original) and reader.hp==reader.max_hp)
 assert(game.rng.state==rng_state and game.Wear.remaining(game,caster,game.item_for(caster))==2)
 caster.acted=false
 assert(game.StaffArts.destinations(game,caster,reader).is_empty())
 var affliction=game.save_data("battle").duplicate(true)
 var copy=Rules.new(content)
 assert(copy.restore_save(affliction)=="battle")
 assert(copy.at(Vector2i(8,4)).unwithered_hp==original)
 assert(copy.rewind.use(copy) and copy.at(Vector2i(8,4)).max_hp==original)
 assert(copy.at(Vector2i(5,3)).max_hp==capped)
 assert(game.StaffArts.resolve(game,linnet,lyra,game.pos(lyra)).limit_before==capped)
 assert(lyra.hp==capped and lyra.max_hp==usual and not lyra.has("unwithered_hp"))
 game.begin_enemy_phase()
 var medic=game.living("enemy").filter(func(unit):return unit.job=="Warden")[0]
 medic.item="wane_staff";game.normalize_equipment(medic);medic.x=5;medic.y=2
 var tactics=Tactics.new()
 var answer=tactics.plan_healer(game,medic,[game.pos(medic)],[lyra])
 assert(answer.art=="Wither" and answer.target==lyra.id)
 tactics.apply_plan(game,medic,answer)
 game.next_player_turn()
 assert(lyra.max_hp==capped and reader.max_hp<original)
 var progress=game.progress_snapshot()
 game.award_xp(lyra,100)
 assert(game.progress_since(progress)[0].gains.max_hp==2)
 assert(lyra.max_hp==game.Conditions.wither_limit(usual+2))
 assert(game.finish_chapter())
 assert(game.roster.filter(func(unit):return unit.id=="lyra")[0].max_hp==usual+2)
 assert(lyra.max_hp==usual+2 and not lyra.has("unwithered_hp"))
 assert(copy.restore_save(affliction)=="battle")
 Settings.set_enabled(copy,"status_staves",false)
 assert(copy.at(Vector2i(8,4)).max_hp==original and copy.at(Vector2i(5,3)).max_hp==usual)
 assert(copy.rewind.opening.units.all(func(unit):return not unit.has("unwithered_hp")))
 print("PASS: Wither has a three-tile range, spends one charge, cannot stack or bind commanders, survives a save, supports recall and enemy use, and preserves lasting HP growth")

func verify_wither_playback(content: Dictionary):
 var app=load("res://main.tscn").instantiate()
 app.settings_path="";app.save_path=Shutdown.staff_fixture_save("wither")
 root.add_child(app);await process_frame
 app.preferences.values.combat="all";app.preferences.values.auto_end=false
 var game=Rules.new(content);app.game=game
 assert(Debug.start(game,"bane_of_the_archive",42))
 var caster=game.at(Vector2i(6,4));var reader=game.at(Vector2i(8,4))
 var original=int(reader.max_hp);var limit=game.Conditions.wither_limit(original)
 app.make_map();app.show_battle();app.click_tile(game.pos(caster))
 app.cast_staff_art(reader,game.pos(reader))
 var before=false;var after=false
 var deadline=Time.get_ticks_msec()+9000
 while app.busy and Time.get_ticks_msec()<deadline:
  await process_frame
  var hud=app.ui.get_node_or_null("CombatHUD")
  if is_instance_valid(hud):
   var meter=hud.records[reader.id].meter
   if meter.maximum==original:before=before or meter.value==original
   if meter.maximum==limit:after=after or meter.value==limit
  if is_instance_valid(app.reward_panel):app.reward_panel.request_continue()
 assert(not app.busy and before and after and reader.hp==limit)
 assert(app.unit_nodes[reader.id].get_node("StaffCondition").text=="WITHER")
 app.preferences.values.combat="map"
 var linnet=game.at(Vector2i(6,3));var lyra=game.at(Vector2i(5,3))
 var wounded=int(lyra.hp);var restored=int(lyra.unwithered_hp)
 app.click_tile(game.pos(linnet));app.cast_staff_art(lyra,game.pos(lyra))
 var cue=false
 deadline=Time.get_ticks_msec()+5000
 while app.busy and Time.get_ticks_msec()<deadline:
  await process_frame
  var marker=app.ui.find_child("MapRecoveryCue",true,false)
  if is_instance_valid(marker):cue=cue or marker.text=="Restore · %d max HP"%restored
  if is_instance_valid(app.reward_panel):app.reward_panel.request_continue()
 assert(not app.busy and cue and lyra.hp==wounded and lyra.max_hp==restored)
 assert(not app.unit_nodes[lyra.id].has_node("StaffCondition"))
 await Shutdown.dispose(app)
 print("PASS: 3D Wither changes HP and maximum on contact. Quick Map Restore displays the usual maximum without healing")

func verify_charter_binding(content: Dictionary):
 var app=load("res://main.tscn").instantiate()
 app.settings_path="";app.save_path=Shutdown.staff_fixture_save("charter-binding")
 root.add_child(app);await process_frame
 app.preferences.values.character_models="revised"
 app.preferences.values.combat="all"
 app.preferences.values.auto_end=false
 var game=Rules.new(content);app.game=game
 var orders=[
  {"caster":Vector2i(6,4),"recipient":Vector2i(8,4),"status":"frozen"},
  {"caster":Vector2i(9,4),"recipient":Vector2i(10,3),"status":"disoriented"},
  {"caster":Vector2i(6,4),"recipient":Vector2i(5,3),"status":""},
  {"caster":Vector2i(18,12),"recipient":Vector2i(19,12),"status":"","revive":true},
  {"caster":Vector2i(21,16),"recipient":Vector2i(19,16),"status":"","revive":true},
 ]
 for order in orders:
  var reviving=order.get("revive",false)
  assert(Debug.start(game,"charter_triage" if reviving else "charter_binding",112))
  var caster=game.at(order.caster);var recipient=game.at(order.recipient)
  if reviving:
   assert(game.DeathDoor.downed(recipient) and game.can_heal(caster,recipient))
   game.story_seen.append(preload("res://scripts/commanders.gd").exchange_token(game.chapter,"heal",caster.id))
  app.make_map();app.show_battle()
  var restorative=order.status.is_empty()
  var old_hp=recipient.hp;var rng=game.rng.state
  app.click_tile(order.caster)
  if restorative:app.click_tile(order.recipient)
  else:app.cast_staff_art(recipient,order.recipient)
  var sampled=false
  var observed_seal=[false]
  var rising=false
  var camera_rose=false
  var tracking=false
  var expires=Time.get_ticks_msec()+9000
  while app.busy and Time.get_ticks_msec()<expires:
   await process_frame
   for actor in app.stage.get_children():
    if not actor is Imported or actor.pose_name!="cast" or actor.kind!="staff":continue
    assert(actor.player.assigned_animation==(CharterStaff.REVIVAL if reviving else CharterStaff.CLIP if restorative else CharterStaff.BINDING))
    sampled=true
   var effect=app.stage.get_node_or_null("CombatHeal")
   if is_instance_valid(effect) and not tracking:
    assert(not effect.has_arrived)
    var view=app.stage.get_children().filter(func(node):return node is Camera)[0]
    effect.arrived.connect(func():
     assert(view.subject_coverage==Vector2(0,1) and effect.amount.visible)
     if reviving:
      assert(view.subjects[1].pose_name=="down" and view.focus.y-view.subjects[1].position.y<.56)
     observed_seal[0]=true,CONNECT_ONE_SHOT)
    tracking=true
   if reviving and is_instance_valid(effect) and effect.has_arrived:
    var view=app.stage.get_children().filter(func(node):return node is Camera)[0]
    var patient=view.subjects[1]
    if patient.pose_name=="revive":
     assert(effect.recipient.get_ref()==patient)
     rising=true
    if view.focus.y-patient.position.y>.85:camera_rose=true
   if is_instance_valid(app.reward_panel):app.reward_panel.request_continue()
  assert(sampled and observed_seal[0] and not app.busy and caster.acted and game.rng.state==rng,"The %s order plays and returns without spending a combat roll" % order.status)
  assert(recipient.hp>old_hp if restorative else recipient.hp==old_hp and game.Conditions.has(game,recipient,order.status))
  if reviving:
   assert(rising and camera_rose and recipient.acted and not game.DeathDoor.downed(recipient))
   var loaded=Rules.new(content)
   assert(loaded.load_game(app.save_path)=="battle" and loaded.at(order.recipient).hp==recipient.hp)
 print("PASS: the Charter Wardens choose separate heal, hostile binding, and revival gestures. Revival frames the fallen ally, then tracks the rise from either side.")
 await Shutdown.dispose(app)

func verify_sleep():
 var app=load("res://main.tscn").instantiate()
 app.settings_path="";app.save_path=Shutdown.staff_fixture_save("vesper");root.add_child(app)
 await process_frame
 app.preferences.values.combat="all";app.preferences.values.character_models="revised";app.preferences.values.auto_end=false
 var game=app.game
 assert(Debug.start(game,"vesper",42))
 var caster=game.units.filter(func(unit):return unit.id=="ivo")[0]
 var leader=game.units.filter(func(unit):return unit.id=="lyra")[0]
 var foe=game.units.filter(func(unit):return unit.id=="enemy_6")[0]
 assert(game.item_for(caster).id=="vesper_staff" and game.forecast(leader,foe).counter)
 assert(game.distance(caster,foe)==2 and foe in game.StaffArts.candidates(game,caster))
 var wear=game.Wear.remaining(game,caster,game.item_for(caster))
 var hp=int(foe.hp)
 var rng=game.rng.state
 app.make_map()
 app.selected=caster
 app.show_staff_arts()
 var button=app.ui.find_children("*","Button",true,false).filter(func(item):return item.text=="Sleep "+foe.name)[0]
 button.pressed.emit()
 var deadline=Time.get_ticks_msec()+10000
 var alert_before=false;var resting_at_seal=false
 while app.busy and Time.get_ticks_msec()<deadline:
  await process_frame
  var identity=arena_sleep_identity(app)
  if identity==null:continue
  var seal=app.stage.get_node_or_null("CombatHeal")
  if identity.blink.sleeping:
   assert(identity.blink.closed and identity.gaze.sleeping)
   if seal!=null:
    assert(seal.has_arrived)
    resting_at_seal=true
   else:assert(resting_at_seal)
  elif seal==null or not seal.has_arrived:alert_before=true
 assert(alert_before and resting_at_seal)
 assert(not app.busy and game.Conditions.has(game,foe,"asleep"))
 var figure=app.unit_nodes[foe.id]
 var marker=figure.get_node("StaffCondition")
 var crescent=figure.get_node("SleepCrescent")
 assert(marker.text=="SLEEP" and marker.is_visible_in_tree())
 assert(crescent.is_visible_in_tree() and crescent.texture.get_size()==Vector2(20,20))
 assert(app.camera.unproject_position(marker.global_position).y<figure.screen_bounds(app.camera).position.y)
 var height: float=marker.position.y
 figure.sprite.position.y+=.37
 figure.update_condition_anchor()
 assert(is_equal_approx(marker.position.y,height+.37))
 figure.sprite.position.y-=.37
 figure.update_condition_anchor()
 var bystanders=app.prepare_tactical_cut([foe.id],.0)
 assert(not marker.is_visible_in_tree() and not crescent.is_visible_in_tree())
 for unit in app.unit_nodes.values():unit.set_tactical_details_visible(true)
 app.dim_bystanders(.0,bystanders)
 assert(marker.is_visible_in_tree() and crescent.is_visible_in_tree())
 figure.apply_opacity(.3)
 assert(is_equal_approx(marker.modulate.a,.3) and is_equal_approx(marker.outline_modulate.a,.3))
 assert(is_equal_approx(crescent.modulate.a,.3))
 figure.apply_opacity(1.0)
 app.click_tile(game.pos(foe))
 assert(app.side.get_node("EnemySleepIntent").text=="Sleep prevents actions and counters.")
 assert(not app.side.has_node("EnemyIntent") and not app.side.has_node("EnemyReachLegend"))
 assert(foe.hp==hp and game.rng.state==rng and game.Wear.remaining(game,caster,game.item_for(caster))==wear-1)
 assert(not game.forecast(leader,foe).counter and game.reachable(foe,null,25)=={game.pos(foe):0})
 assert(ActionRange.tiles(game,foe,game.reachable(foe)).is_empty() and Tactics.new().threatened_tiles(game,foe).is_empty())
 var copy=Rules.new()
 assert(copy.load_game(app.save_path)=="battle")
 var sleeper=copy.units.filter(func(unit):return unit.id==foe.id)[0]
 assert(copy.Conditions.has(copy,sleeper,"asleep"))
 app.click_tile(game.pos(leader));app.click_tile(game.pos(foe));app.player_attack()
 deadline=Time.get_ticks_msec()+10000
 var resting_on_attack=false;var resting_on_hit=false
 while app.busy and Time.get_ticks_msec()<deadline:
  await process_frame
  if is_instance_valid(app.reward_panel):app.reward_panel.request_continue()
  var identity=arena_sleep_identity(app)
  if identity==null:continue
  assert(identity.blink.sleeping and identity.blink.closed and identity.gaze.sleeping)
  resting_on_attack=resting_on_attack or identity.current_pose=="idle"
  resting_on_hit=resting_on_hit or identity.current_pose in ["hit","critical_hit"]
 assert(not app.busy and resting_on_attack and resting_on_hit and leader.hp==leader.max_hp)
 copy.begin_enemy_phase()
 assert(not copy.can_act(sleeper) and Tactics.new().plan(copy,sleeper).action=="wait")
 assert(not copy.move_unit(sleeper,copy.pos(sleeper)+Vector2i.RIGHT))
 copy.next_player_turn()
 assert(not sleeper.has("asleep") and not Tactics.new().threatened_tiles(copy,sleeper).is_empty())
 app.game=copy;app.selected=sleeper;app.make_map();app.show_battle()
 assert(app.side.has_node("EnemyIntent") and app.side.has_node("EnemyReachLegend"))
 assert(not app.side.has_node("EnemySleepIntent"))
 assert(not app.unit_nodes[sleeper.id].has_node("SleepCrescent"))

 var chronicle=app.roads_between_campaign()
 var granary=Rules.new(chronicle.content)
 granary.chapter=16
 granary.deployed=["lyra","ivo"];granary.trials.flags.status_staves=true;granary.start_battle()
 var surgeon=granary.living("enemy").filter(func(unit):return unit.name=="Granary surgeon")[0]
 var scout=granary.living("player")[0]
 var warden=granary.living("player")[1]
 assert(surgeon.item=="vesper_staff" and granary.StaffArts.name_for(granary,surgeon)=="Sleep")
 scout.x=12;scout.y=3;warden.x=13;warden.y=3
 granary.begin_enemy_phase()
 var planner=Tactics.new()
 var plan=planner.plan_healer(granary,surgeon,[granary.pos(surgeon)],[scout])
 assert(plan.action=="invoke" and plan.art=="Sleep" and plan.target==scout.id)
 planner.apply_plan(granary,surgeon,plan)
 granary.next_player_turn()
 assert(granary.Conditions.has(granary,scout,"asleep") and not granary.can_act(scout))
 warden.item="mend_staff";granary.normalize_equipment(warden)
 assert(granary.StaffArts.invoke(granary,warden,scout,granary.pos(scout)) and granary.can_act(scout))
 var before=granary.save_data("battle").duplicate(true)
 before.campaign_id="5a6e3f7fee450bc3852435f8421bce14ba48882e48bd49e1f93d3c58e15d5fad"
 for entry in before.units:
  if entry.id==surgeon.id:entry.item="beacon_staff"
 var restored=Rules.new(chronicle.content)
 assert(restored.restore_save(before)=="battle")
 assert(restored.living("enemy").any(func(unit):return unit.name=="Granary surgeon" and unit.item=="beacon_staff"))
 # A surrender at the old layout could have put the Beacon staff in transit.
 granary.trials.flags.surrender=true;granary.trials.flags.convoy=true
 surgeon.item="beacon_staff";surgeon.hp=1
 warden.x=13;warden.y=4
 assert(granary.Surrender.accept(granary,scout,surgeon,granary.Surrender.ARMS))
 var captured=granary.save_data("battle").duplicate(true)
 captured.campaign_id=before.campaign_id
 assert(restored.restore_save(captured)=="battle" and restored.surrenders[surgeon.id].kit.id=="beacon_staff")
 assert(restored.valid_save(restored.save_data("battle")),"Older impounded equipment remains valid after the save upgrades")
 await verify_accuracy(app)
 await Shutdown.dispose(app)

func arena_sleep_identity(app) -> Node:
 if not app.stage.visible:return null
 for actor in app.stage.get_children():
  if actor is Imported and actor.kind=="axe":return actor.model.get_node("Identity")
 return null

func verify_discord():
 var app=load("res://main.tscn").instantiate();app.settings_path=""
 app.save_path=Shutdown.staff_fixture_save("discord")
 root.add_child(app);await process_frame
 var chronicle=app.roads_between_campaign()
 var game=Rules.new(chronicle.content);app.game=game;app.story=chronicle.story
 assert(Debug.start(game,"discord_staff",73))
 var ivo=game.living("player").filter(func(unit):return unit.id=="ivo")[0]
 var reader=game.living("enemy").filter(func(unit):return unit.name=="Upper gallery reader")[0]
 var bow=game.living("enemy").filter(func(unit):return unit.name=="Gallery bow")[0]
 var boss=game.living("enemy").filter(func(unit):return unit.get("boss",false))[0]
 var medic=game.living("enemy").filter(func(unit):return unit.job=="Warden")[0]
 var wear=game.Wear.remaining(game,ivo,game.item_for(ivo))
 assert(wear==2 and game.StaffArts.name_for(game,ivo)=="Discord" and game.distance(ivo,reader)==2)
 var previous_boss=game.pos(boss);var previous_medic=game.pos(medic)
 boss.x=6;boss.y=5;medic.x=7;medic.y=4
 assert(game.StaffArts.destinations(game,ivo,boss).is_empty() and game.StaffArts.destinations(game,ivo,medic).is_empty())
 boss.x=previous_boss.x;boss.y=previous_boss.y;medic.x=previous_medic.x;medic.y=previous_medic.y
 var rng=game.rng.state
 assert(not game.StaffArts.invoke(game,ivo,bow,game.pos(bow)) and not ivo.acted and game.rng.state==rng)
 var tactics=Tactics.new()
 var before_preview=game.save_data("battle").duplicate(true)
 var possible=tactics.preview_discord_order(game,reader)
 assert(possible.action=="attack" and possible.recipient.name==bow.name and possible.recipient.position==game.pos(bow))
 assert(game.save_data("battle")==before_preview and game.rng.state==rng)
 game.trials.flags.fog=true
 assert(game.Fog.active(game) and tactics.preview_discord_order(game,reader).is_empty())
 game.trials.flags.fog=false
 app.preferences.values.combat="map";app.preferences.values.auto_end=false
 app.make_map();app.show_battle()
 var model=app.make_fighter(ivo,Vector3(36,0,0))
 assert(model.find_children("DiscordProng*","MeshInstance3D",true,false).size()>0)
 model.queue_free()
 app.click_tile(game.pos(ivo));app.side.find_child("OpenStaffInvocation",true,false).pressed.emit()
 var cast=app.ui.find_children("*","Button",true,false).filter(func(button):return button.text=="Discord "+reader.name)[0]
 var hint=app.ui.find_child("DiscordOrder_"+reader.id,true,false)
 assert(hint.text=="May attack "+bow.name+" if Discord lands." and game.save_data("battle")==before_preview)
 cast.pressed.emit()
 var saved=Rules.new(chronicle.content)
 assert(saved.load_game(app.save_path)=="battle" and saved.rng.state==rng)
 var controlled=saved.living("enemy").filter(func(unit):return unit.id==reader.id)[0]
 var prior_ally=saved.living("enemy").filter(func(unit):return unit.id==bow.id)[0]
 assert(controlled.disoriented and saved.Wear.remaining(saved,saved.living("player").filter(func(unit):return unit.id=="ivo")[0],game.item_for(ivo))==1)
 assert(not saved.can_attack(controlled,prior_ally,true))
 var timeout=Time.get_ticks_msec()+5000
 while app.busy and Time.get_ticks_msec()<timeout:
  await process_frame
  if is_instance_valid(app.reward_panel):app.reward_panel.request_continue()
 assert(not app.busy and app.unit_nodes[reader.id].get_node("StaffCondition").text=="DISCORD")

 saved.begin_enemy_phase()
 assert(tactics.plan(saved,controlled).position==possible.position and tactics.plan(saved,controlled).target==bow.id)
 var hero=saved.living("player")[0];hero.x=8;hero.y=5
 assert(not saved.can_attack(controlled,prior_ally) and saved.can_attack(controlled,prior_ally,true))
 assert(tactics.plan(saved,controlled).target==prior_ally.id)
 prior_ally.x=10
 assert(tactics.plan(saved,controlled).target==hero.id)
 prior_ally.x=9
 var healer=saved.living("enemy").filter(func(unit):return unit.id==medic.id)[0]
 var uncast=saved.save_data("battle").duplicate(true)
 healer.x=7;healer.y=4;healer.item="mend_staff";saved.normalize_equipment(healer)
 var relief=tactics.plan_healer(saved,healer,[saved.pos(healer)],saved.living("player"))
 assert(relief.action=="invoke" and relief.art=="Restore" and relief.target==controlled.id)
 tactics.apply_plan(saved,healer,relief)
 assert(not controlled.has("disoriented") and saved.combat(controlled,prior_ally).is_empty())
 assert(saved.restore_save(uncast)=="battle")
 controlled=saved.living("enemy").filter(func(unit):return unit.id==reader.id)[0]
 prior_ally=saved.living("enemy").filter(func(unit):return unit.id==bow.id)[0]
 var defender=saved.living("enemy").filter(func(unit):return unit.id==boss.id)[0]
 prior_ally.x=11;prior_ally.y=2;defender.x=9;defender.y=4
 var attack=tactics.plan(saved,controlled)
 assert(attack.target==defender.id and saved.combat(defender,controlled).is_empty())
 var events=tactics.apply_plan(saved,controlled,attack)
 assert(events.size()>=2 and events[0].actor==controlled.id and events[1].actor==defender.id)
 assert(events[0].exchange_forecast[controlled.id].counter and controlled.acted and not defender.acted)
 var handoff=saved.save_data("battle").duplicate(true)
 assert(saved.valid_save(handoff))
 saved.next_player_turn();assert(not controlled.has("disoriented"))
 await Shutdown.dispose(app)
 print("PASS: Discord saves before playback, seeks the nearest reachable fighter, permits only the provoked counter, and expires or clears with Restore")

func verify_accuracy(app):
 var game=app.game
 assert(Debug.start(game,"vesper",42))
 game.trials.flags.staff_accuracy=true
 var caster=game.living("player").filter(func(unit):return unit.id=="ivo")[0]
 var target=game.living("enemy").filter(func(unit):return unit.id=="enemy_6")[0]
 var odds=game.Conditions.accuracy(game,caster,target,"Sleep")
 assert(odds>20 and odds<95)
 game.trials.flags.staff_arts=true
 target.warded=true
 assert(game.Conditions.accuracy(game,caster,target,"Sleep")==odds-15)
 target.erase("warded")
 assert(game.Conditions.accuracy(game,caster,target,"Restore")==100)

 var rolls={}
 var probe=RandomNumberGenerator.new()
 for seed in 100:
  probe.seed=seed
  var landed=probe.randi_range(0,99)<odds
  rolls[landed]={"seed":seed,"state":probe.state}
  if rolls.size()==2:break
 assert(rolls.size()==2)
 game.rng.seed=rolls[false].seed
 var initial_state=game.rng.state
 assert(game.StaffArts.resolve(game,caster,target,game.pos(caster)).is_empty() and game.rng.state==initial_state)
 var opening=game.save_data("battle").duplicate(true)
 var wear=game.Wear.remaining(game,caster,game.item_for(caster))
 app.preferences.values.combat="map"
 app.make_map();app.selected=caster;app.show_staff_arts()
 var expected="Sleep "+target.name+" · %d%%"%odds
 var button=app.ui.find_children("*","Button",true,false).filter(func(item):return item.text==expected)[0]
 button.pressed.emit()
 var restored=Rules.new()
 assert(restored.load_game(app.save_path)=="battle" and restored.rng.state==rolls[false].state)
 assert(restored.trials.flags.staff_accuracy and caster.acted and not target.has("asleep"))
 assert(game.Wear.remaining(game,caster,game.item_for(caster))==wear-1)
 var deadline=Time.get_ticks_msec()+10000
 var saw_resistance=false
 while app.busy and Time.get_ticks_msec()<deadline:
  await process_frame
  var effect=app.pieces.get_node_or_null("MapHeal")
  if is_instance_valid(effect):
   assert(effect.resisted and not effect.seal.visible)
   saw_resistance=true
 assert(not app.busy and saw_resistance and not app.unit_nodes[target.id].has_node("StaffCondition"))

 assert(restored.restore_save(opening)=="battle")
 var next_caster=restored.living("player").filter(func(unit):return unit.id==caster.id)[0]
 var next_target=restored.living("enemy").filter(func(unit):return unit.id==target.id)[0]
 var replay=restored.StaffArts.resolve(restored,next_caster,next_target,restored.pos(next_target))
 assert(not replay.landed and replay.chance==odds and restored.rng.state==rolls[false].state)
 assert(restored.restore_save(opening)=="battle")
 restored.rng.seed=rolls[true].seed
 next_caster=restored.living("player").filter(func(unit):return unit.id==caster.id)[0]
 next_target=restored.living("enemy").filter(func(unit):return unit.id==target.id)[0]
 var hit=restored.StaffArts.resolve(restored,next_caster,next_target,restored.pos(next_target))
 assert(hit.landed and next_target.asleep and restored.rng.state==rolls[true].state)
