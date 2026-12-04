extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Order=preload("res://scripts/battle_forecast.gd").OrderStrip
const Director=preload("res://scripts/combat_camera.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
func _initialize():call_deferred("run")
func run():
 var game=Rules.new();game.trials.flags.support_strikes=true;game.trials.flags.proficiency=true
 game.trials.flags.combat_arts=true;game.start_battle();game.rng.seed=991
 var lead=game.living("player")[0];var helper=game.living("player").filter(func(u):return u.job=="Ranger")[0];var foe=game.living("enemy")[0]
 lead.x=3;lead.y=4;helper.x=2;helper.y=4;foe.x=4;foe.y=4
 var knight=game.living("player").filter(func(u):return u.job=="Knight")[0]
 knight.x=0;knight.y=0;lead.speed=10;helper.acted=true;foe.speed=9;foe.hp=80;foe.max_hp=80
 var start_rng=game.rng.state
 var f=game.forecast(lead,foe);assert(f.support.id==helper.id and f.support.range==2 and f.support.damage==maxi(1,int(game.forecast(helper,foe,false,false).damage)/2))
 assert(game.rng.state==start_rng and not game.forecast(lead,foe,true).has("support"))
 var form=Order.new();form.configure(lead,foe,f,game.forecast(foe,lead));var hits=game.combat(lead,foe)
 assert(hits.map(func(event):return event.actor)==Array(form.order));form.free()
 assert(hits[1].support_strike and not hits[1].crit and hits[1].damage<=f.support.damage and helper.assisted_strike and helper.weapon_exp==1)
 var saved=game.save_data("battle").duplicate(true);assert(game.restore_save(saved)=="battle")
 lead=game.units.filter(func(u):return u.id==lead.id)[0];helper=game.units.filter(func(u):return u.id==helper.id)[0];foe=game.units.filter(func(u):return u.id==foe.id)[0]
 lead.acted=false;assert(not game.forecast(lead,foe).has("support"))
 game.begin_enemy_phase();game.next_player_turn();assert(not helper.has("assisted_strike") and game.forecast(lead,foe).has("support"))
 helper.x=0;helper.y=0;knight=game.units.filter(func(u):return u.job=="Knight")[0]
 knight.x=3;knight.y=3;assert(game.forecast(lead,foe).support.id==knight.id and game.forecast(lead,foe).support.range==1)
 game.trials.flags.pair_up=true;assert(game.Pair.join(game,knight,lead));assert(not game.forecast(lead,foe).has("support"))
 game=Rules.new();game.trials.flags.support_strikes=true;game.start_battle();game.begin_enemy_phase()
 lead=game.living("enemy")[0];helper=game.living("enemy")[1];foe=game.living("player")[0]
 for unit in game.living("enemy"):unit.x=9;unit.y=5
 lead.weapon="sword";lead.item="iron_sword";lead.x=3;lead.y=4;helper.weapon="bow";helper.item="recurve";helper.x=2;helper.y=4;foe.x=4;foe.y=4
 assert(game.forecast(lead,foe).support.id==helper.id)
 print("PASS: both armies join from legal positions, one support per friendly phase, named forecast and real strike order, half damage, training, saved exhaustion and pair exclusions")
 await check_staged_support()
 quit()

func check_staged_support():
 var viewport=SubViewport.new();viewport.size=Vector2i(1280,720);root.add_child(viewport)
 var app=load("res://main.tscn").instantiate();app.settings_path="";app.save_path=""
 viewport.add_child(app);await process_frame
 app.preferences.values.combat="all";app.preferences.values.character_models="revised"
 for variation in ["bow","right_hand_lance","decisive_shot","skip"]:
  viewport.size=Vector2i(1024,640) if variation=="right_hand_lance" else Vector2i(1440,900)
  var game=app.game
  game.new_campaign(false);game.trials.flags.support_strikes=true;game.start_battle()
  var company=game.living("player")
  var lead=company[0]
  var helper=company.filter(func(unit):return unit.job==("Ranger" if variation!="right_hand_lance" else "Knight"))[0]
  var foe=game.living("enemy")[0]
  var mirrored=variation=="right_hand_lance"
  lead.x=4 if mirrored else 3;lead.y=4
  foe.x=3 if mirrored else 4;foe.y=4
  helper.x=lead.x if mirrored else 2;helper.y=3 if mirrored else 4
  foe.hp=80;foe.max_hp=80;foe.weapon="axe";foe.item="iron_axe";foe.reach=1
  lead.speed=8;helper.speed=9;foe.speed=7
  game.units=[lead,helper,foe];game.rng.seed=991
  var decisive=variation=="decisive_shot"
  if decisive:foe.hp=game.forecast(lead,foe).damage+1
  app.make_map();app.show_battle();app.busy=true
  var hp={lead.id:lead.hp,foe.id:foe.hp}
  var events=game.combat(lead,foe)
  assert(events.size()>=(2 if decisive else 3) and events[1].get("support_strike",false) and events[1].actor==helper.id)
  assert((foe.hp==0)==decisive)
  var resolved=game.save_data("battle").duplicate(true)
  var previous_camera=app.camera.transform
  var saw_entry=[false];var saw_frame=[false];var saw_counter=[false];var saw_finish=[false];var aborted=[false]
  var previous_position=[Vector3.INF];var lead_start=[Vector3.INF]
  var inspect=func():
   var actor=app.stage.get_node_or_null("SupportStriker")
   if actor==null or not app.stage.visible:return
   var camera_director=app.stage.get_children().filter(func(node):return node is Director)[0]
   var first=camera_director.subjects[0];var defender=camera_director.subjects[1]
   var hud=app.ui.get_node_or_null("CombatHUD")
   if lead_start[0]==Vector3.INF:lead_start[0]=first.position
   assert(first.visible and actor.visible and defender.visible)
   if previous_position[0]!=Vector3.INF and not actor.position.is_equal_approx(previous_position[0]) and camera_director.support_active:
    if actor.pose_name=="advance" and first.pose_name=="advance":saw_entry[0]=true
   previous_position[0]=actor.position
   if camera_director.support_active and actor.pose_name in ["windup","strike"] and not camera_director.movement.is_running():
    assert(hud!=null and not hud.records[lead.id].plate.active,"The lead is not marked as the support shooter")
    var safe=Rect2(Vector2(15,58),Vector2(viewport.size)-Vector2(30,210))
    for subject in [first,actor,defender]:
     assert(safe.has_point(app.camera.unproject_position(subject.socket_position("gaze"))),"Support framing retains all three faces and clears captions")
    assert(first.position.distance_to(actor.position)>1.0)
    saw_frame[0]=true
   if not saw_counter[0] and not camera_director.support_active and hud!=null and hud.records[foe.id].plate.active:
    assert(first.position.distance_to(lead_start[0])<.03,"The lead returns to the same spot before the counter: "+str([first.position,lead_start[0]]))
    saw_counter[0]=true
   if app.stage.has_node("CombatFinish"):
    assert(decisive and camera_director.support_active and actor.pose_name in ["victory_flourish","victory"])
    saw_finish[0]=true
   if variation=="skip" and saw_entry[0] and not aborted[0]:
    app.ui.get_node("CombatPlayback").request_skip()
    aborted[0]=true
  process_frame.connect(inspect)
  await app.cinematic(lead,foe,events,hp)
  process_frame.disconnect(inspect)
  assert(saw_entry[0] and aborted[0]==(variation=="skip"))
  if variation!="skip":assert(saw_frame[0] and saw_counter[0]==not decisive and saw_finish[0]==decisive)
  assert(app.stage.get_node_or_null("SupportStriker")==null and not app.stage.visible and app.world.visible)
  assert(app.camera.transform.is_equal_approx(previous_camera) and app.game.save_data("battle")==resolved)
  app.busy=false
 await Shutdown.dispose(app);viewport.queue_free();await process_frame
 print("PASS: both staged directions hold three fighters, the lead clears and returns before the counter, and skipping the approach preserves the resolved map")
