extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Forecast=preload("res://scripts/battle_forecast.gd")
const Tactics=preload("res://scripts/tactics.gd")
const Shutdown=preload("helpers/game_shutdown.gd")

func _initialize():call_deferred("run")

func company(game,id: String) -> Dictionary:
 return game.units.filter(func(unit):return unit.id==id)[0]

func run():
 var app=load("res://main.tscn").instantiate();app.settings_path="";app.save_path=""
 root.add_child(app);await process_frame
 var content=app.roads_between_campaign().content
 var game=Rules.new(content)
 assert(Debug.start(game,"first_draw",927))
 var a=company(game,"lyra")
 var b=game.at(Vector2i(8,14))
 var attack=game.forecast(a,b);var counter=game.forecast(b,a)
 assert(attack.first_draw and counter.damage>=a.hp and not game.forecast(company(game,"sera"),b).has("first_draw"))
 var order=Forecast.OrderStrip.new()
 order.configure(a,b,attack,counter)
 assert(order.order.front()==b.id and order.order[1]==a.id and order.ordinary_hit_fall(a,b,attack,counter)=={"target":a.id,"strike":1})
 order.free()
 var wary_score=Tactics.new().exchange_value(game,a,b,attack)
 game.trials.flags.first_draw=false
 assert(wary_score<Tactics.new().exchange_value(game,a,b,game.forecast(a,b)))
 game.trials.flags.first_draw=true
 b.hp=b.max_hp/2+1;assert(not game.forecast(a,b).has("first_draw"))
 b.hp=b.max_hp/2;assert(game.forecast(a,b).first_draw)
 game.trials.flags.status_staves=true
 b.asleep=true;assert(not game.forecast(a,b).has("first_draw"));b.erase("asleep")
 assert(Debug.start(game,"first_draw",927))
 var restored=Rules.new(content)
 assert(restored.import_code(game.export_code("battle"))=="battle" and restored.trials.flags.first_draw)
 await verify_lethal_draw(app,restored)
 verify_followups(game)
 verify_camp_skill(game)
 await Shutdown.dispose(app)
 print("PASS: First draw checks class, health, range and sleep, warns the AI, plays before a lethal attack, preserves transfer, and works with brave hits and Break")
 quit()

func verify_lethal_draw(app,game):
 var a=company(game,"lyra");var b=game.at(Vector2i(8,14))
 assert(game.ready_equipment(a,"tempered_sword"))
 var uses=game.Wear.remaining(game,a,game.item_for(a))
 game.trials.flags.combat_arts=true
 b.pow=8
 var ordinary_counter=game.forecast(b,a).damage
 var price=game.CombatArts.for_unit(game,a).cost
 a.hp=maxi(price+1,ordinary_counter+1)
 var art=game.forecast(a,b,true)
 assert(art.art_cost==price and art.first_draw and a.hp>ordinary_counter and a.hp-price<=ordinary_counter)
 app.game=game;app.preferences.values.combat="all";app.make_map();app.show_battle()
 var initial={a.id:a.hp,b.id:b.hp}
 var exchange=game.combat(a,b,true)
 assert(exchange.size()==1 and exchange[0].first_draw and exchange[0].actor==b.id and exchange[0].hit)
 assert(a.hp==0 and b.hp==initial[b.id] and game.Wear.remaining(game,a,game.item_for(a))==uses)
 var resolved=game.save_data("battle").duplicate(true)
 var readout=[false]
 var observe=func():
  var hud=app.ui.get_node_or_null("CombatHUD")
  var caption=app.ui.get_node_or_null("CombatCaption")
  if hud==null or caption==null or not caption.visible or readout[0]:return
  assert(caption.text.contains("FIRST DRAW"))
  assert(hud.records[b.id].plate.active and not hud.records[a.id].plate.active)
  assert(is_equal_approx(hud.records[a.id].meter.value,float(initial[a.id]-price)))
  readout[0]=true
 process_frame.connect(observe)
 await app.cinematic(a,b,exchange,initial)
 process_frame.disconnect(observe)
 assert(readout[0] and game.save_data("battle")==resolved and app.world.visible and not app.stage.visible)

func verify_followups(game):
 var a=company(game,"lyra");var b=game.at(Vector2i(8,14))
 a.hp=80;a.max_hp=80;b.hp=40;b.max_hp=80
 a.pow=1;b.pow=1;a.defense=30;b.defense=30
 game.trials.flags.consecutive=true
 assert(game.ready_equipment(a,"dueling_sword"))
 a.speed=25;b.speed=15
 var events=game.combat(a,b)
 assert(events.map(func(event):return event.actor)==[b.id,a.id,a.id,a.id,a.id])
 assert(events.count(events[0])==1 and events[0].first_draw and events.slice(1).all(func(event):return not event.has("first_draw")))
 game.trials.flags.consecutive=false;game.trials.flags.weapon_break=true
 a.acted=false;a.weapon="lance";a.item="iron_lance";a.speed=4;b.speed=18
 a.hp=80;b.hp=35
 var a_ready=a.duplicate(true);var b_ready=b.duplicate(true)
 var miss=false;var hit=false
 for seed in 100:
  a.assign(a_ready.duplicate(true));b.assign(b_ready.duplicate(true));game.rng.seed=seed
  events=game.combat(a,b)
  assert(events[0].first_draw and events[0].actor==b.id)
  if events[1].hit:
   assert(events.size()==2 and events[1].weapon_break)
   hit=true
  else:
   assert(events.size()==3 and events[2].actor==b.id and not events[2].has("first_draw"))
   miss=true
  if miss and hit:break
 assert(hit and miss)

func verify_camp_skill(game):
 game.trials.flags.first_draw=false;game.trials.flags.skill_assignment=true
 var member=game.roster.filter(func(unit):return unit.id=="nell")[0]
 assert(game.Skills.toggle(game,member,"first_draw"))
 game.start_battle()
 var defender=company(game,"nell")
 var attacker=game.at(Vector2i(8,14))
 defender.x=7;defender.y=14;defender.hp=int(defender.max_hp)/2
 game.begin_enemy_phase()
 assert(game.forecast(attacker,defender).first_draw)
 var result=game.combat(attacker,defender)
 assert(result[0].actor==defender.id and result[0].first_draw)
 var loaded=Rules.new(game.content)
 assert(loaded.import_code(game.export_code("battle"))=="battle")
 assert(company(loaded,"nell").assigned_skills==["first_draw"])
