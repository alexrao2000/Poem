extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Forecast=preload("res://scripts/battle_forecast.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Experiments=preload("res://scripts/debug_experiments.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
func _initialize():call_deferred("run")

func run():
 var game=Rules.new()
 game.trials.flags.durability=true;game.trials.flags.consecutive=true;game.trials.flags.wrath=true
 game.equip(game.roster[0],"dueling_sword");game.start_battle()
 var a=game.living("player")[0];var b=game.living("enemy")[0]
 a.x=3;a.y=4;b.x=4;b.y=4
 a.hp=12;a.max_hp=20;a.speed=21;b.speed=7
 var before=game.rng.state
 assert(game.combat(a,b,true).is_empty() and a.hp==12 and game.rng.state==before)
 game.trials.flags.combat_arts=true
 var normal=game.forecast(a,b);var form=game.forecast(a,b,true)
 assert(a.hp==12 and game.rng.state==before)
 assert(normal.hit_count==4 and form.hit_count==1 and form.art_cost==3 and form.crit>normal.crit+10)
 var screen=Control.new();root.add_child(screen)
 var panel=Forecast.new();panel.configure(screen,game,a,b,[null,null],true)
 assert(panel.records[0].hp.text=="9 / 20" and panel.records[0].weapon.text=="Slip the Guard" and panel.strike_order.order.count(a.id)==1)
 screen.free()
 var remaining=game.Wear.remaining(game,a,game.item_for(a))
 var hits=game.combat(a,b,true);assert(hits[0].combat_art=="Slip the Guard" and hits[0].art_cost==3 and hits[0].exchange_forecast[a.id]==form.merged({"available":true,"max_hp":20}))
 assert(hits.filter(func(hit):return hit.actor==a.id).size()==1 and game.Wear.remaining(game,a,game.item_for(a))==remaining-1)
 var paid=9
 for hit in hits:
  if hit.target==a.id:paid-=hit.damage
 assert(a.hp==paid and a.acted)
 var saved=Rules.new();assert(saved.restore_save(game.save_data("battle").duplicate(true))=="battle")
 assert(saved.trials.flags.combat_arts and saved.units.filter(func(unit):return unit.id==a.id)[0].hp==a.hp)
 a.acted=false;a.hp=3;before=game.rng.state
 assert(not game.CombatArts.ready(game,a) and game.combat(a,b,true).is_empty() and game.rng.state==before and not a.acted)
 for weapon in game.CombatArts.FORMS:
  a.weapon=weapon;a.item=game.DEFAULT_ITEMS[weapon];a.hp=15
  assert(game.CombatArts.ready(game,a) and game.forecast(a,b,true).hit_count==1)
 a.weapon="staff";assert(not game.CombatArts.ready(game,a))
 check_commander()
 await check_encircle()
 print("PASS: five weapon arts, HP and action costs, refusal of lethal payments, post-cost Wrath, ordinary counters, single use and honest forecasts across saved battles")
 quit()

func check_commander():
 var game=Rules.new()
 game.start_battle();game.begin_enemy_phase()
 var boss=game.living("enemy")[0];var foe=game.living("player")[0]
 boss.weapon="lance";boss.job="Knight";boss.item="iron_lance";game.normalize_equipment(boss)
 boss.ai="guard";boss.x=3;boss.y=4;foe.x=4;foe.y=4
 game.units=[boss,foe]
 boss.hp=50;boss.max_hp=50;boss.pow=10;boss.speed=9;boss.defense=8
 foe.hp=40;foe.max_hp=40;foe.speed=9;foe.defense=8;foe.pow=3
 var planner=preload("res://scripts/tactics.gd").new()
 assert(not planner.plan(game,boss).get("use_art",false))
 game.trials.flags.commander_arts=true
 var before=game.rng.state
 var art=planner.plan(game,boss)
 assert(art.get("use_art",false) and before==game.rng.state and boss.hp==50 and not boss.acted)
 foe.hp=1
 assert(not planner.plan(game,boss).get("use_art",false))
 foe.hp=40;boss.hp=4
 assert(not planner.plan(game,boss).get("use_art",false))
 boss.hp=50;boss.boss=false
 assert(not planner.plan(game,boss).get("use_art",false))
 boss.boss=true
 var result=planner.apply_plan(game,boss,planner.plan(game,boss))
 assert(result[0].combat_art=="Set the Point" and result[0].art_cost==4 and boss.acted)
 var after_payment=46
 for event in result:
  if event.target==boss.id:after_payment-=event.damage
 assert(boss.hp==after_payment)
 print("PASS: a commander can choose a useful art, save the HP against a weak target, and pay the forecast cost without spending RNG on planning")

func check_encircle():
 var draft=Draft.new();draft.load_roads_between_template()
 var edition=draft.compile()
 var game=Rules.new(edition.content)
 assert(Experiments.start(game,"steps_encircle",69517))
 var lead=game.at(Vector2i(9,4));var target=game.at(Vector2i(9,3))
 var arden=game.at(Vector2i(9,2));var sable=game.at(Vector2i(10,3));var linnet=game.at(Vector2i(10,4))
 var ordinary=game.forecast(lead,target)
 var state=game.rng.state
 game.trials.flags.encircle=false
 assert(game.combat(lead,target,false,true).is_empty() and not lead.acted)
 game.trials.flags.encircle=true
 assert(game.combat(lead,target,true,true).is_empty() and game.rng.state==state)
 sable.acted=true
 assert(not game.forecast(lead,target,false,true,false,true).has("encircle"))
 assert(game.combat(lead,target,false,true).is_empty() and not arden.acted and game.rng.state==state)
 sable.acted=false
 sable.x+=1
 assert(game.Encircle.flankers(game,lead,target).is_empty())
 sable.x-=1
 var formation=game.forecast(lead,target,false,true,false,true)
 assert(formation.encircle.map(func(unit):return unit.id)==[arden.id,sable.id])
 assert(formation.damage==ordinary.damage+game.Encircle.DAMAGE and formation.hit_count==1 and formation.hit==100 and formation.crit==0)
 assert(not lead.acted and not arden.acted and not sable.acted and game.rng.state==state)
 var code=game.export_code("battle")
 for assisted in [false,true]:
  var branch=Rules.new(edition.content);assert(branch.import_code(code)=="battle")
  var defender=branch.at(Vector2i(9,3));defender.hp=defender.max_hp;defender.defense=30;defender.pow=1
  var actor=branch.at(Vector2i(9,4));actor.pow=5;actor.speed=12;defender.speed=12
  var hits=branch.combat(actor,defender,false,assisted)
  assert(hits.any(func(hit):return hit.actor==defender.id))
  assert(hits[0].has("encircle")==assisted)
  assert(branch.at(Vector2i(9,2)).acted==assisted and branch.at(Vector2i(10,3)).acted==assisted)
 var app=load("res://main.tscn").instantiate();app.settings_path=""
 app.save_path="/private/tmp/poem-encircle-test-%d.json"%Time.get_ticks_usec()
 root.add_child(app);await process_frame
 app.game=game;app.make_map();app.show_battle()
 app.click_tile(game.pos(lead));app.click_tile(game.pos(target))
 app.side.get_node("ChooseEncircle").pressed.emit()
 assert(app.side.get_node("EncircleCost").text.contains("Arden and Sable"))
 assert(app.forecast_panel.records[0].weapon.text=="Encircle" and app.forecast_panel.strike_order.order.count(lead.id)==1)
 var item=game.item_for(lead)
 var wear=game.Wear.remaining(game,lead,item)
 app.player_attack()
 assert(app.busy and app.markers.has_node("EncircleFlanks"))
 assert(lead.acted and arden.acted and sable.acted and not linnet.acted and target.hp==0)
 assert(game.Wear.remaining(game,lead,item)==wear-1)
 var restored=Rules.new(edition.content)
 assert(restored.load_game(app.campaign_save_path())=="battle")
 assert([Vector2i(9,4),Vector2i(9,2),Vector2i(10,3)].all(func(tile):return restored.at(tile).acted))
 assert(restored.rewind.use(restored) and restored.at(Vector2i(9,3)).hp>0)
 assert([Vector2i(9,4),Vector2i(9,2),Vector2i(10,3)].all(func(tile):return restored.can_act(restored.at(tile))))
 var deadline=Time.get_ticks_msec()+12000
 while app.busy and Time.get_ticks_msec()<deadline:
  if app.ui.has_node("CombatPlayback"):app.skip_combat=true
  if is_instance_valid(app.reward_panel):app.reward_panel.request_continue()
  await process_frame
 assert(not app.busy and app.screen=="battle" and not app.markers.has_node("EncircleFlanks"))
 await Shutdown.dispose(app)
 print("PASS: Encircle needs three ready melee allies, forecasts one guaranteed strike, spends all three actions before playback, leaves ordinary counters, and restores the formation on phase recall")
