extends SceneTree

const Draft=preload("res://scripts/campaign_draft.gd")
const Rules=preload("res://scripts/rules.gd")
const Setup=preload("res://scripts/debug_experiments.gd")
const HUD=preload("res://scripts/combat_hud.gd")
const Camera=preload("res://scripts/combat_camera.gd")
const Shutdown=preload("helpers/game_shutdown.gd")

func _initialize():call_deferred("run")

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 var previous=draft.save_signature()
 draft.data.settings.erase("measured_guard")
 assert(draft.save_signature()==previous)
 draft.data.settings.measured_guard=true
 var transfer=Draft.new()
 assert(transfer.decode(draft.encode()).is_empty() and transfer.data.settings.measured_guard)
 assert(transfer.playtest_problem().is_empty())
 var game=Rules.new(transfer.compile().content)
 assert(Setup.start(game,"mill_measured_guard",730))
 var tem=game.at(Vector2i(7,7));var watch=game.at(Vector2i(9,7))
 assert(tem.item=="recurve" and game.attack_speed(tem)-game.attack_speed(watch)>=4)
 var form=game.forecast(tem,watch)
 assert(form.measured_guard==watch.id and form.opening_hits==2 and form.followup_hits==0 and form.counter)
 assert(game.forecast(watch,tem).measured_guard==watch.id)
 var app=load("res://main.tscn").instantiate();app.settings_path="";app.save_path=""
 root.add_child(app);await process_frame
 app.game=game;app.make_map();app.show_battle()
 app.click_tile(game.pos(tem));app.click_tile(game.pos(watch))
 assert(app.target==watch and app.side.has_node("MeasuredGuardForecast"))
 assert(Array(app.forecast_panel.strike_order.order)==[tem.id,tem.id,watch.id])
 assert(app.forecast_panel.records[1].note.text=="Measured guard")
 var opening=game.save_data("battle").duplicate(true)
 var attacks=game.combat(tem,watch)
 assert(attacks.map(func(hit):return hit.actor)==[tem.id,tem.id,watch.id])
 assert(Camera.recurve_pair_start(attacks,tem,watch)==0)
 assert(Camera.recurve_pair_start([attacks[0],attacks[2]],tem,watch)==-1)
 var critical=attacks.duplicate(true);critical[0].crit=true
 assert(Camera.recurve_pair_start(critical,tem,watch)==-1)
 var guarded=attacks.duplicate(true);guarded[1].guard_id=watch.id
 assert(Camera.recurve_pair_start(guarded,tem,watch)==-1)
 var parent=Control.new();root.add_child(parent)
 var banner=HUD.new()
 banner.configure(parent,[{"unit":watch,"hp":watch.hp,"class_name":"Knight","weapon":"Throwing spear","forecast":attacks[0].exchange_forecast[watch.id]}])
 assert(banner.records[watch.id].job.text=="Measured guard · No follow-ups" and not banner.records[watch.id].stats.visible)
 parent.free()
 assert(game.rewind.use(game))
 tem=game.at(Vector2i(7,7));watch=game.at(Vector2i(9,7))
 assert(game.forecast(tem,watch).measured_guard==watch.id and not tem.acted)
 assert(game.import_code(game.export_code("battle"))=="battle" and game.trials.flags.measured_guard)
 opening.trials.flags.erase("measured_guard")
 assert(game.restore_save(opening)=="battle" and not game.trials.flags.measured_guard)
 tem=game.at(Vector2i(7,7));watch=game.at(Vector2i(9,7));watch.hp=120;watch.max_hp=120
 assert(game.forecast(tem,watch).followup_hits==2)
 attacks=game.combat(tem,watch)
 assert(attacks.map(func(hit):return hit.actor)==[tem.id,tem.id,watch.id,tem.id,tem.id])
 verify_defense(game)
 await Shutdown.dispose(app)
 print("PASS: Measured guard preserves consecutive opening strikes, suppresses both follow-ups, follows the forecast and HUD, and survives transfer and recall")
 quit()

func verify_defense(game):
 for scenario in ["stationary","moved","asleep","assigned","stand_fast","fast_defender"]:
  assert(Setup.start(game,"mill_measured_guard",730))
  if scenario in ["assigned","stand_fast"]:
   game.trials.flags.skill_assignment=true
   var member=game.roster.filter(func(unit):return unit.id=="recruit_sable")[0]
   member.erase("assigned_skills")
   if scenario=="assigned":
    game.trials.flags.measured_guard=false
    assert(game.Skills.toggle(game,member,"measured_guard"))
   else:assert(game.Skills.toggle(game,member,"stand_fast"))
   game.start_battle()
   var reset=game.living("player").filter(func(unit):return unit.id=="recruit_sable")[0]
   reset.x=11;reset.y=13
  var sable=game.at(Vector2i(11,13));var rider=game.at(Vector2i(13,13))
  if scenario=="moved":
   assert(game.move_unit(sable,Vector2i(12,13)))
  game.begin_enemy_phase()
  if scenario=="asleep":
   game.trials.flags.status_staves=true
   sable.asleep=true
  if scenario=="fast_defender":sable.speed=rider.speed+10
  var expected=scenario not in ["moved","asleep"]
  var incoming=game.forecast(rider,sable)
  var response=game.forecast(sable,rider)
  assert(incoming.has("measured_guard")==expected)
  assert(not response.get("stand_fast",false))
  if expected:assert(incoming.followup_hits==0 and response.followup_hits==0)
  var strikes=game.combat(rider,sable)
  assert(strikes.filter(func(hit):return hit.actor==rider.id).size()==(1 if expected else 2))
  assert(strikes.filter(func(hit):return hit.actor==sable.id).size()==(0 if scenario=="asleep" else 1))
