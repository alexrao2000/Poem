extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Tactics=preload("res://scripts/tactics.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
const Rider=preload("res://scripts/imported_rider.gd")
const JoryMotion=preload("res://scripts/jory_rider_motion.gd")
const START=Vector2i(5,6)
const STRAIGHT=Vector2i(8,6)
const FLANK=Vector2i(9,7)
const WATCH=Vector2i(9,6)
const SEED=1

func _initialize():call_deferred("run")

func run():
 var app=load("res://main.tscn").instantiate()
 app.settings_path="";app.save_path="/private/tmp/poem-cavalry-charge-%d.json"%Time.get_ticks_usec()
 root.add_child(app);await process_frame
 var edition=app.roads_between_campaign()
 var game=Rules.new(edition.content);app.game=game;app.story=edition.story
 verify_routes(game)
 verify_orders(game)
 verify_enemy_plan(game)
 await verify_battle(app,game,STRAIGHT,"all")
 await verify_battle(app,game,STRAIGHT,"all",true)
 await verify_battle(app,game,FLANK,"all")
 await verify_battle(app,game,STRAIGHT,"map")
 await verify_battle(app,game,FLANK,"map")
 await Shutdown.dispose(app)
 print("PASS: straight mounted runs earn the forecasted follow-up, turns and detours do not, AI chooses a charge lane, and saves and recall preserve the decision")
 quit()

func verify_routes(game):
 assert(Debug.start(game,"mill_cavalry_charge",SEED))
 var jory=game.at(START);var watch=game.at(WATCH)
 assert(not game.forecast(jory,watch).has("charge_speed"))
 assert(game.field_move(jory,STRAIGHT).path==[START,Vector2i(6,6),Vector2i(7,6),STRAIGHT])
 assert(game.Skills.charge_target(game,jory)==WATCH and game.forecast(jory,watch).charge_speed==4)
 var restored=Rules.new(game.content)
 assert(restored.import_code(game.export_code("battle"))=="battle")
 assert(restored.forecast(restored.at(STRAIGHT),restored.at(WATCH)).charge_speed==4)
 var old=game.save_data("battle").duplicate(true)
 old.trials.flags.erase("cavalry_charge")
 old.rewind.opening.trials.flags.erase("cavalry_charge")
 assert(restored.restore_save(old)=="battle" and not restored.trials.flags.cavalry_charge)
 assert(not restored.forecast(restored.at(STRAIGHT),restored.at(WATCH)).has("charge_speed"))
 assert(restored.rewind.use(restored) and restored.at(START).id=="recruit_jory")
 jory.dismounted=true
 assert(not game.forecast(jory,watch).has("charge_speed"))
 jory.erase("dismounted")
 game.FieldAssists.place(game,jory,Vector2i(8,5))
 assert(game.Skills.charge_target(game,jory).x<0)

 assert(Debug.start(game,"mill_cavalry_charge",SEED))
 jory=game.at(START);watch=game.at(WATCH)
 game.at(Vector2i(5,5)).x=4;game.at(Vector2i(4,5)).y=4
 jory.y=5;watch.y=5
 var landing=Vector2i(8,5)
 var route=game.movement_path(jory,landing)
 assert(route.size()>4 and route.front()==Vector2i(5,5) and route.back()==landing)
 assert(game.move_unit(jory,landing) and not game.forecast(jory,watch).has("charge_speed"))

 assert(Debug.start(game,"mill_cavalry_charge",SEED))
 jory=game.at(START);watch=game.at(WATCH)
 game.action_saves=false
 assert(game.move_unit(jory,STRAIGHT))
 assert(game.undo_move(jory) and game.pos(jory)==START and not jory.has("charge_run"))
 assert(game.move_unit(jory,Vector2i(7,6)) and game.Skills.charge_target(game,jory).x<0)

 var draft=Draft.new();draft.load_roads_between_template()
 var signature=draft.save_signature()
 draft.data.settings.erase("cavalry_charge")
 assert(draft.save_signature()==signature)
 draft.data.settings.cavalry_charge=true
 var copy=Draft.new()
 assert(copy.decode(draft.encode()).is_empty() and copy.data.settings.cavalry_charge)

func verify_orders(game):
 assert(Debug.start(game,"mill_cavalry_charge",SEED))
 var jory=game.at(START);var watch=game.at(WATCH)
 assert(game.move_unit(jory,STRAIGHT))
 var ordinary=game.forecast(jory,watch)
 assert(ordinary.damage==11 and ordinary.hit==85 and ordinary.followup_hits==1 and ordinary.counter)
 game.trials.flags.combat_arts=true
 assert(not game.forecast(jory,watch,true).has("charge_speed"))
 assert(not game.forecast(jory,watch,false,false,false,true).has("charge_speed"))
 assert(not game.forecast(jory,watch,false,false,false,false,1).has("charge_speed"))
 game.trials.flags.measured_guard=true
 assert(game.forecast(jory,watch).followup_hits==0)
 game.trials.flags.measured_guard=false
 watch.speed+=4
 var attack=game.forecast(jory,watch)
 assert(attack.followup_hits==0 and not game.counter_forecast(jory,watch,attack).double)
 game.trials.flags.cavalry_charge=false
 assert(game.counter_forecast(jory,watch,game.forecast(jory,watch)).double)
 game.trials.flags.cavalry_charge=true
 assert(game.combat(jory,watch).size()==2)

 assert(Debug.start(game,"mill_cavalry_charge",SEED))
 game.trials.flags.cavalry_charge=false;game.trials.flags.skill_assignment=true
 var knight=game.roster.filter(func(unit):return unit.id=="recruit_jory")[0]
 assert(game.Skills.toggle(game,knight,"cavalry_charge"))
 game.start_battle()
 jory=game.units.filter(func(unit):return unit.id=="recruit_jory")[0]
 assert(game.Skills.known(game,jory,"cavalry_charge"))

func verify_enemy_plan(game):
 assert(Debug.start(game,"mill_cavalry_charge",SEED))
 var jory=game.at(START);var rider=game.living("enemy").filter(func(unit):return unit.name=="Grain cart rider")[0]
 game.units=[rider,jory];jory.x=WATCH.x;jory.y=WATCH.y
 rider.x=START.x;rider.y=START.y;rider.item="iron_lance";rider.reach=1;rider.ai="pursue";rider.speed=jory.speed
 game.begin_enemy_phase()
 var action=Tactics.new().plan(game,rider)
 assert(action.action=="attack" and action.position==STRAIGHT and action.target==jory.id)
 assert(game.move_unit(rider,action.position) and game.forecast(rider,jory).followup_hits==1)
 assert(not game.forecast(jory,rider).has("charge_speed"))
 var events=game.combat(rider,jory)
 assert(events[0].cavalry_charge and events[-1].actor==rider.id)

func verify_battle(app,game,landing: Vector2i,view: String,skip_run=false):
 assert(Debug.start(game,"mill_cavalry_charge",SEED))
 var charged=landing==STRAIGHT
 app.preferences.values.combat=view;app.preferences.values.auto_end=false
 app.make_map();app.show_battle();app.click_tile(START)
 app.preview_route(landing)
 assert(app.route_preview.has_node("CavalryChargeTarget")==charged)
 app.click_tile(landing)
 var deadline=Time.get_ticks_msec()+8000
 while app.busy and Time.get_ticks_msec()<deadline:await process_frame
 assert(not app.busy and game.at(landing).id=="recruit_jory")
 app.click_tile(WATCH)
 var order=app.forecast_panel.strike_order.order
 assert(order.size()==(3 if charged else 2) and order[0]=="recruit_jory")
 assert(app.forecast_panel.records[0].note.text==("Cavalry charge" if charged else "Rider"))
 var watch=game.at(WATCH)
 app.player_attack()
 var restored=Rules.new(game.content)
 assert(restored.load_game(app.save_path)=="battle" and restored.at(landing).hp==50)
 var cue=false;var arena=false
 var charge_start=Vector3.ZERO
 var travelled=0.0
 var hooves_moving=false
 var lowers_lance=false
 var blade_contact=false
 var pair_framed=false
 var seats_again=false
 var skipped=false
 deadline=Time.get_ticks_msec()+16000
 while app.busy and Time.get_ticks_msec()<deadline:
  await process_frame
  arena=arena or app.stage.visible
  cue=cue or app.ui.find_children("*","Label",true,false).any(func(label):return label.text.to_upper().begins_with("CAVALRY CHARGE ·"))
  if app.stage.visible:
   var riders=app.stage.get_children().filter(func(node):return node is Rider and node.model.get_meta("company_art","")=="recruit_jory")
   if not riders.is_empty():
    var actor=riders[0]
    if charge_start==Vector3.ZERO:charge_start=actor.position
    if actor.pose_name=="charge_advance":
     assert(actor.player.assigned_animation==JoryMotion.CHARGE_APPROACH)
     travelled=maxf(travelled,actor.position.distance_to(charge_start))
     hooves_moving=hooves_moving or not is_zero_approx(actor.mount.clock)
     if skip_run and hooves_moving and not skipped:
      app.ui.get_node("CombatPlayback/SkipCombat").pressed.emit()
      skipped=true
    if actor.pose_name=="charge_windup" and actor.equipment.couch>.55:
     lowers_lance=actor.player.assigned_animation==JoryMotion.CHARGE and actor.mount.brace.y<-.075
    if actor.pose_name=="charge_strike" and app.stage.has_node("CombatImpact"):
     blade_contact=actor.socket_position("trail_tip").distance_to(actor.equipment.arms.aim_point)<.01
     var frame=app.camera.get_viewport().get_visible_rect().grow(-8)
     var points=[actor.socket_position("gaze"),actor.mount.bones.HorseHead.global_position,
      actor.equipment.arms.aim_point,actor.ground_contact_position()]
     pair_framed=points.all(func(point):return frame.has_point(app.camera.unproject_position(point))) and absf(app.camera.fov-44.0)<.1
    if actor.pose_name=="charge_recover" and actor.mount.brace.length()<.015:seats_again=true
  if is_instance_valid(app.reward_panel):app.reward_panel.request_continue()
 assert(not app.busy and watch.hp==(0 if charged else 5) and cue==charged and arena==(view=="all"))
 if skip_run:
  assert(skipped and hooves_moving and not blade_contact and app.world.visible and not app.stage.visible)
 elif charged and view=="all":
  assert(travelled>2.75 and hooves_moving and lowers_lance and blade_contact and pair_framed and seats_again,
   str([travelled,hooves_moving,lowers_lance,blade_contact,pair_framed,seats_again]))
 else:assert(not hooves_moving and not lowers_lance and not blade_contact)
 assert(game.rewind.use(game) and game.at(START).hp==63 and game.at(WATCH).hp==16)
