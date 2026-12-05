extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Spell=preload("res://scripts/combat_spell.gd")
const Motion=preload("res://scripts/arden_sword_motion.gd")
const Projectile=preload("res://scripts/combat_projectile.gd")
const Imported=preload("res://scripts/imported_fighter.gd")
const Camera=preload("res://scripts/combat_camera.gd")
const Trail=preload("res://scripts/combat_trail.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
const ARDEN=Vector2i(7,7)
const MILL_WATCH=Vector2i(9,7)
const SEED=70
const CRITICAL_SEED=58

func _initialize():call_deferred("run")

func prepare(content: Dictionary,seed_value=SEED):
 var game=Rules.new(content)
 assert(Debug.start(game,"mill_lamplight",seed_value))
 return game

func check_rules(content: Dictionary):
 var game=prepare(content)
 var arden=game.at(ARDEN)
 var watch=game.at(MILL_WATCH)
 assert(arden.item==Spell.LAMPLIGHT and game.can_attack(arden,watch))
 var far=game.forecast(arden,watch)
 var damage=maxi(1,game.attack_power(arden)-2-game.combat_defense(watch,true)-game.defensive_terrain(watch,MILL_WATCH).cover)
 assert(far.edge_spell==Spell.LAMPLIGHT and far.damage==damage and far.triangle==0 and far.counter and not far.break_on_hit)
 var resistance=watch.resistance
 watch.resistance+=3
 assert(game.forecast(arden,watch).damage==far.damage-3)
 watch.resistance=resistance
 assert(game.move_unit(arden,ARDEN+Vector2i.RIGHT))
 var close=game.forecast(arden,watch)
 assert(not close.has("edge_spell") and close.damage<far.damage and close.triangle==-1 and close.counter)
 assert(close.hit==far.hit-3,"The close sword trades twelve penalty points for fifteen points of weapon disadvantage.")
 assert(game.rewind.use(game) and game.pos(game.at(ARDEN))==ARDEN)
 arden=game.at(ARDEN);watch=game.at(MILL_WATCH)
 game.trials.flags.support_strikes=true
 var lead=game.living("player").filter(func(unit):return unit.id=="lyra")[0]
 var lead_home=game.pos(lead)
 lead.x=8;lead.y=7
 var support=game.SupportStrikes.partner_shot(game,lead,watch)
 assert(support.id==arden.id and support.edge_spell==Spell.LAMPLIGHT and support.damage==far.damage/2)
 lead.x=lead_home.x;lead.y=lead_home.y
 game.trials.flags.support_strikes=false
 var events=game.combat(arden,watch)
 assert(not events.is_empty() and events[0].edge_spell==Spell.LAMPLIGHT)
 assert(events[0].exchange_forecast[arden.id].edge_spell==Spell.LAMPLIGHT)
 assert(game.Wear.remaining(game,arden,game.item_for(arden))==10-events.filter(func(event):return event.actor==arden.id).size())
 var restored=Rules.new(content)
 assert(restored.import_code(game.export_code("battle"))=="battle" and restored.rng.state==game.rng.state)
 assert(restored.at(ARDEN).hp==arden.hp and restored.at(MILL_WATCH).hp==watch.hp)
 print("PASS: the two-tile edge tests resistance, close attacks take sword disadvantage and Pavise, and support fire, durability, phase recall and saves use the same rules")

func verify_playback(app,content: Dictionary,mode: String,skip: bool,critical=false):
 var game=prepare(content,CRITICAL_SEED if critical else SEED)
 app.game=game;app.make_map();app.show_battle()
 app.preferences.values.combat=mode
 var arden=game.at(ARDEN);var watch=game.at(MILL_WATCH)
 var initial=game.save_data("battle").duplicate(true)
 app.click_tile(ARDEN);app.click_tile(MILL_WATCH)
 assert(app.target==watch and app.forecast_panel.records[0].note.text=="Magic edge · tests RES")
 assert(initial==game.save_data("battle"))
 var expected=Rules.new(content)
 assert(expected.restore_save(initial)=="battle")
 var events=expected.combat(expected.at(ARDEN),expected.at(MILL_WATCH))
 assert(not events.is_empty() and events[0].crit==critical)
 var seen={"release":false,"projectile":false,"recover":false,"focus":false,"ribbon":false}
 var prefix="critical_" if critical else ""
 var clip=Motion.LAMPLIGHT_CRITICAL if critical else Motion.LAMPLIGHT
 app.player_attack()
 var saved=Rules.new(content)
 assert(app.busy and saved.load_game(app.save_path)=="battle")
 assert(saved.at(ARDEN).hp==expected.at(ARDEN).hp)
 var saved_watch=saved.units.filter(func(unit):return unit.id==watch.id)[0]
 assert(saved_watch.hp==events.back().remaining if critical else saved_watch.hp==expected.at(MILL_WATCH).hp)
 while app.busy:
  await process_frame
  if is_instance_valid(app.reward_panel):app.reward_panel.request_continue()
  var parent=app.pieces if mode=="map" else app.stage
  for child in parent.get_children():
   if child is Projectile and child.spell==Spell.LAMPLIGHT:
    assert(child.body.has_node("LamplightEdge") and child.kind=="magic")
    if critical and mode=="all":
     var caster=parent.get_children().filter(func(node):return node is Imported and node.model.get_meta("company_art","")=="recruit_arden")[0]
     assert(is_equal_approx(app.camera.fov,46.0) and child.origin.is_equal_approx(caster.socket_position("trail_tip")))
    seen.projectile=true
    if skip:app.skip_combat=true
   if mode=="all" and app.stage.visible and child is Imported and child.model.get_meta("company_art","")=="recruit_arden":
    if child.pose_name=="critical_edge_windup" and is_equal_approx(app.camera.fov,48.0):
     assert(child.player.assigned_animation==clip)
     seen.focus=true
    if child.pose_name==prefix+"edge_release":
     assert(child.player.assigned_animation==clip)
     seen.release=true
    if child.pose_name==prefix+"edge_recover":seen.recover=true
   if child is Trail and child.stroke.visible and child.material.albedo_color.is_equal_approx(Spell.palette(Spell.LAMPLIGHT).accent):
    seen.ribbon=true
 assert(seen.projectile and (mode=="map" or seen.release) and (mode=="map" or skip or seen.recover),str(seen))
 if critical and mode=="all":assert(seen.focus and seen.ribbon)
 assert(app.world.visible and not app.stage.visible and app.screen=="battle")
 assert(canonical(game.save_data("battle"))==canonical(expected.save_data("battle")))
 print("PASS: the ",mode," exchange releases the visible edge in the correct lane and preserves the committed battle", " on Skip" if skip else "")

func verify_fitted_critical(app,content: Dictionary):
 var game=prepare(content)
 app.game=game
 for promotion in ["","standard_bearer","dawnblade"]:
  var unit=game.at(ARDEN).merged({"promotion":promotion},true)
  var actor=app.make_fighter(unit,Vector3(35,0,0))
  assert(actor is Imported and actor.poses.critical_edge_release.clip==Motion.LAMPLIGHT_CRITICAL)
  var rig=actor.model.get_node("Rig/Armature/Skeleton3D")
  var boots=["foot_l","foot_r"].map(func(bone):return rig.find_bone(bone))
  actor.player.play(Motion.LAMPLIGHT);actor.player.seek(Motion.LAMPLIGHT_SET,true)
  actor.refresh_skeleton()
  var ordinary_tip: Vector3=actor.socket_position("trail_tip")
  actor.player.play(Motion.LAMPLIGHT_CRITICAL);actor.player.seek(0,true)
  actor.refresh_skeleton()
  var planted=boots.map(func(boot):return rig.get_bone_global_pose(boot).origin)
  var ready_tip: Vector3=actor.socket_position("trail_tip")
  var prior=ready_tip;var highest=0.0;var shoulder_tip=Vector3.ZERO
  for sample in range(1,73):
   var at=minf(sample/60.0,Motion.LAMPLIGHT_RESET)
   actor.player.seek(at,true);actor.refresh_skeleton()
   var point: Vector3=actor.socket_position("trail_tip")
   assert(point.is_finite() and point.distance_to(prior)<.40)
   prior=point;highest=maxf(highest,point.y)
   if is_equal_approx(at,Motion.LAMPLIGHT_SET) or absf(at-Motion.LAMPLIGHT_SET)<.010:shoulder_tip=point
   for index in boots.size():assert(rig.get_bone_global_pose(boots[index]).origin.distance_to(planted[index])<.006)
  assert(shoulder_tip.y>ordinary_tip.y+.42 and highest>shoulder_tip.y-.001)
  assert(ready_tip.distance_to(prior)<.005)
  actor.queue_free();await process_frame
 var camera=Camera.new()
 for direction in [-1,1]:
  var start=Vector3(35-2.5*direction,0,0);var finish=Vector3(35+2.5*direction,0,0)
  var focus=camera.frame_for(start,finish,"windup",true,false,Spell.LAMPLIGHT,true)
  var lane=camera.frame_for(start,finish,"release",true,false,Spell.LAMPLIGHT)
  assert(start.distance_to(focus.focus)<start.distance_to(lane.focus) and focus.lens==48.0 and lane.lens==46.0)
 camera.free()
 print("PASS: the Lamplight critical raises the blade higher with both boots planted on three outfits, then lowers to the same fitted carry")

func verify_viewer(app,content: Dictionary):
 var game=prepare(content)
 app.game=game;app.show_model_view(game.at(ARDEN),func():app.show_camp())
 await process_frame
 var choices: OptionButton=app.ui.find_child("PreviewAction",true,false)
 var player=app.stage.get_node("PreviewActionPlayer")
 var edge_modes=["edge_release","critical_edge_release"]
 for key in edge_modes:
  var index=range(choices.item_count).filter(func(i):return choices.get_item_metadata(i)==key)[0]
  choices.select(index);choices.item_selected.emit(index)
  var phases={}
  while player.playing:
   await process_frame
   phases[player.actor.pose_name]=true
  var prefix="critical_" if key.begins_with("critical") else ""
  for phase in ["edge_windup","edge_release","edge_recover"]:assert(phases.has(prefix+phase))
 app.close_model_view()
 print("PASS: Arden’s viewer replays the full ordinary and critical Lamplight casts")

func canonical(data: Dictionary) -> Dictionary:
 return JSON.parse_string(JSON.stringify(data))

func run():
 var app=load("res://main.tscn").instantiate();app.settings_path=""
 root.add_child(app);await process_frame
 app.save_path="/private/tmp/poem-lamplight-test-%d.json"%Time.get_ticks_usec()
 app.preferences.values.auto_end=false
 var edition=app.roads_between_campaign()
 check_rules(edition.content)
 await verify_fitted_critical(app,edition.content)
 await verify_playback(app,edition.content,"all",false)
 await verify_playback(app,edition.content,"all",true)
 await verify_playback(app,edition.content,"map",false)
 await verify_playback(app,edition.content,"all",false,true)
 await verify_playback(app,edition.content,"all",true,true)
 await verify_viewer(app,edition.content)
 await Shutdown.dispose(app)
 quit()
