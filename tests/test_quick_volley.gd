extends SceneTree

const Draft=preload("res://scripts/campaign_draft.gd")
const Rules=preload("res://scripts/rules.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
const TEM=Vector2i(7,7)
const WATCH=Vector2i(9,7)

func _initialize():call_deferred("run")

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 var signature=draft.save_signature()
 draft.data.settings.erase("quick_volley")
 assert(draft.save_signature()==signature)
 draft.data.settings.quick_volley=true
 var received=Draft.new()
 assert(received.decode(draft.encode()).is_empty() and received.data.settings.quick_volley)
 assert(received.playtest_problem().is_empty())
 var rules=Rules.new(received.compile().content)
 assert(Debug.start(rules,"mill_quick_volley",1))
 var tem=rules.at(TEM);var watch=rules.at(WATCH)
 var forecast=rules.forecast(tem,watch)
 assert(forecast.quick_volley and forecast.opening_hits==2 and forecast.followup_hits==2 and forecast.counter)
 var opening=rules.save_data("battle").duplicate(true)
 var app=load("res://main.tscn").instantiate()
 app.settings_path="";app.save_path=""
 app.preferences.values.combat="map"
 root.add_child(app);await process_frame
 app.game=rules;app.make_map();app.show_battle()
 app.click_tile(TEM);app.click_tile(WATCH)
 var accelerated=[tem.id,tem.id,tem.id,tem.id,watch.id]
 assert(app.forecast_panel.strike_order.order==accelerated)
 assert(app.forecast_panel.records[0].note.text=="Quick volley")
 var events=rules.combat(tem,watch)
 assert(events.map(func(event):return event.actor)==accelerated.slice(0,4))
 assert(events.map(func(event):return event.damage)==[11,11,11,11])
 assert(tem.hp==13 and watch.hp==0 and events[2].quick_volley and not events[3].has("quick_volley"))
 assert(rules.rewind.use(rules) and rules.at(TEM).hp==13 and rules.at(WATCH).hp==44)
 assert(rules.import_code(rules.export_code("battle"))=="battle" and rules.trials.flags.quick_volley)
 opening.trials.flags.erase("quick_volley")
 assert(rules.restore_save(opening)=="battle" and not rules.trials.flags.quick_volley)
 tem=rules.at(TEM);watch=rules.at(WATCH)
 app.make_map();app.show_battle();app.click_tile(TEM);app.click_tile(WATCH)
 assert(app.forecast_panel.strike_order.order==[tem.id,tem.id,watch.id,tem.id,tem.id])
 events=rules.combat(tem,watch)
 assert(events.map(func(event):return event.actor)==[tem.id,tem.id,watch.id])
 assert(watch.hp==22 and not events.any(func(event):return event.has("quick_volley")))
 assert(tem.hp==0 or rules.DeathDoor.downed(tem))
 verify_eligibility(rules)
 verify_support(rules)
 await Shutdown.dispose(app)
 print("PASS: Quick volley changes real strike order and survival, obeys HP, speed, range and wear, respects First draw and Measured guard, works for enemies, and survives transfer and recall")
 quit()

func verify_eligibility(game):
 assert(Debug.start(game,"mill_quick_volley",1))
 var tem=game.at(TEM);var watch=game.at(WATCH)
 var health=tem.hp
 tem.hp=int(tem.max_hp)/2
 assert(game.forecast(tem,watch).quick_volley)
 tem.hp+=1
 assert(not game.forecast(tem,watch).has("quick_volley"))
 tem.hp=health
 game.trials.flags.measured_guard=true
 var shield=game.forecast(tem,watch)
 assert(shield.has("measured_guard") and not shield.has("quick_volley"))
 game.trials.flags.measured_guard=false
 tem.weapon_uses={tem.item:2}
 var worn=game.forecast(tem,watch)
 assert(worn.opening_hits==2 and worn.followup_hits==0 and not worn.has("quick_volley"))
 tem.weapon_uses[tem.item]=4
 watch.speed=tem.speed+10
 assert(not game.forecast(tem,watch).has("quick_volley"))
 watch.speed=1
 watch.item="light_lance"
 assert(not game.forecast(tem,watch).counter and not game.forecast(tem,watch).has("quick_volley"))
 watch.job="Duelist";watch.weapon="sword";watch.item="lamplight_blade";watch.hp=12
 game.trials.flags.first_draw=true
 var first=game.forecast(tem,watch)
 assert(first.first_draw and not first.has("quick_volley"))
 assert(Debug.start(game,"mill_quick_volley",1))
 tem=game.at(TEM);watch=game.at(WATCH)
 game.trials.flags.quick_volley=false;game.trials.flags.skill_assignment=true
 var member=game.roster.filter(func(unit):return unit.id==tem.id)[0]
 member.erase("assigned_skills")
 assert(game.Skills.toggle(game,member,"quick_volley"))
 tem.assigned_skills=member.assigned_skills.duplicate()
 assert(game.forecast(tem,watch).quick_volley)
 game.trials.flags.quick_volley=true
 game.begin_enemy_phase()
 watch.job="Ranger";watch.weapon="bow";watch.item="recurve"
 watch.speed=tem.speed+10;watch.hp=int(watch.max_hp)/2;watch.pow=1
 tem.hp=tem.max_hp
 var enemy=game.forecast(watch,tem)
 assert(enemy.quick_volley and enemy.followup_hits==2)
 assert(not game.forecast(tem,watch).has("quick_volley"))
 var enemy_events=game.combat(watch,tem)
 assert(enemy_events.map(func(event):return event.actor).slice(0,4)==[watch.id,watch.id,watch.id,watch.id])
 assert(enemy_events[2].quick_volley)

func verify_support(game):
 assert(Debug.start(game,"mill_quick_volley",1))
 game.trials.flags.support_strikes=true
 var tem=game.at(TEM);var watch=game.at(WATCH)
 var sable=game.at(Vector2i(11,13))
 sable.x=8;sable.y=7;sable.item="javelin"
 watch.max_hp=160;watch.hp=160
 var forecast=game.forecast(tem,watch)
 assert(forecast.quick_volley and forecast.support.id==sable.id)
 var events=game.combat(tem,watch)
 assert(events.map(func(event):return event.actor)==[tem.id,tem.id,sable.id,tem.id,tem.id,watch.id])
 assert(events[2].support_strike and events[3].quick_volley)
