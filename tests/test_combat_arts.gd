extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Forecast=preload("res://scripts/battle_forecast.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Experiments=preload("res://scripts/debug_experiments.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
const CombatDirector=preload("res://scripts/combat_camera.gd")
const ImportedFighter=preload("res://scripts/imported_fighter.gd")
const SableMotion=preload("res://scripts/sable_knight_motion.gd")
const TemMotion=preload("res://scripts/tem_bow_motion.gd")
const Projectile=preload("res://scripts/combat_projectile.gd")
func _initialize():call_deferred("run")

func fixture_save(label: String) -> String:
 var directory=OS.get_environment("POEM_COMBAT_ARTS_TEST_WORKSPACE")
 if directory.is_empty():directory="/private/tmp"
 return directory.path_join("poem-%s-%d.json"%[label,Time.get_ticks_usec()])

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
 check_art_training()
 check_commander()
 await check_encircle()
 await check_lunge()
 await check_drive_back()
 check_disarming_blow()
 check_pinning_shot()
 await check_tems_pinning_shot()
 check_spare()
 print("PASS: five weapon arts, HP and action costs, refusal of lethal payments, post-cost Wrath, ordinary counters, single use and honest forecasts across saved battles")
 quit()

func check_art_training():
 var draft=Draft.new();draft.load_roads_between_template()
 var signature=draft.save_signature()
 draft.data.settings.art_training=false
 assert(draft.save_signature()==signature,"The default-off experiment preserves existing campaign identities")
 draft.data.settings.art_training=true
 var copy=Draft.new();assert(copy.decode(draft.encode()).is_empty() and copy.data.settings.art_training)
 var edition=copy.compile()
 var game=Rules.new(edition.content)
 assert(Experiments.start(game,"cinderford_art_training",Rules.DEFAULT_COMBAT_SEED))
 var start=Vector2i(26,14)
 var target=Vector2i(27,14)
 var lyra=game.at(start)
 var bow=game.at(target)
 var ordinary=game.forecast(lyra,bow)
 var before_rng=game.rng.state
 assert(game.trials.flags.art_training and not game.trials.flags.proficiency and game.Workshop.points(lyra)==3)
 assert(not game.CombatArts.ready(game,lyra,bow) and game.forecast(lyra,bow,true)==ordinary)
 assert(game.combat(lyra,bow,true).is_empty() and game.rng.state==before_rng and not lyra.acted)
 var first=game.combat(lyra,bow)
 assert(first.size()==1 and game.Workshop.points(lyra)==4 and bow.hp>0 and game.Workshop.accuracy(game,lyra)==0)
 var saved=Rules.new(edition.content)
 assert(saved.import_code(game.export_code("battle"))=="battle" and saved.Workshop.points(saved.at(start))==4)
 assert(game.rewind.use(game) and game.Workshop.points(game.at(start))==3)
 lyra=game.at(start);bow=game.at(target)
 assert(game.combat(lyra,bow)==first)
 game.begin_enemy_phase();game.next_player_turn()
 assert(game.CombatArts.ready(game,lyra,bow) and game.forecast(lyra,bow,true).art_cost==3)
 var learned=game.combat(lyra,bow,true)
 assert(learned[0].combat_art=="Slip the Guard" and learned[0].art_cost==3)
 var sera=game.at(Vector2i(23,14))
 sera.item="longbow";sera.weapon_exp=9;game.normalize_equipment(sera)
 assert(game.CombatArts.for_unit(game,sera).name=="Pinning Shot" and not game.CombatArts.ready(game,sera))
 game.Workshop.practice(game,sera)
 assert(game.CombatArts.ready(game,sera) and game.Workshop.points(sera)==10)
 assert(game.Workshop.points(game.at(Vector2i(22,13)))==0)
 var legacy=game.save_data("battle").duplicate(true)
 legacy.trials.flags.erase("art_training")
 legacy.erase("rewind")
 assert(saved.restore_save(legacy)=="battle" and not saved.trials.flags.art_training)
 print("PASS: Cinderford practice unlocks Slip the Guard at D and Pinning Shot at C without proficiency bonuses, preserves save transfer, and rewinds with the strike")

func check_spare():
 var draft=Draft.new();draft.load_binders_folio_template()
 var edition=draft.compile()
 var game=Rules.new(edition.content)
 var flags=edition.settings.merged({"surrender":true,"combat_arts":true,"convoy":true,"durability":true,"support_strikes":true},true)
 Draft.prepare_playtest(game,flags,2,103,0)
 var recruit=game.roster.filter(func(unit):return unit.id=="lyra")[0]
 recruit.pow+=12
 assert(game.Supply.withdraw(game,recruit,-1,{"id":"practice_sabre"}) and game.equip(recruit,"practice_sabre"))
 game.start_battle()
 var point=Vector2i(34,18)
 var keeper=game.at(point);keeper.hp=16
 var lyra=game.living("player").filter(func(unit):return unit.id=="lyra")[0]
 var oren=game.living("player").filter(func(unit):return unit.id=="oren")[0]
 game.FieldAssists.place(game,lyra,point+Vector2i.LEFT)
 game.FieldAssists.place(game,oren,point+Vector2i.UP)
 game.Fog.record_scouting(game)
 var previous=game.save_data("battle").duplicate(true)
 var forecast=game.forecast(lyra,keeper,true)
 assert(forecast.spares and forecast.hit_count==1 and forecast.crit==0 and forecast.damage==15 and forecast.counter and forecast.art_cost==2)
 assert(game.forecast(lyra,keeper).damage>=keeper.hp and not forecast.has("support"))
 assert(not game.Surrender.can_accept(game,oren,keeper))
 for ineligible in [{"hp":1},{"boss":true},{"parley_id":"guest"}]:
  assert(not game.CombatArts.ready(game,lyra,keeper.merged(ineligible,true)))
 game.trials.flags.surrender=false
 assert(game.CombatArts.for_unit(game,lyra).name=="Slip the Guard")
 game.trials.flags.surrender=true
 var events=game.combat(lyra,keeper,true)
 assert(events[0].combat_art=="Check the Blade" and events[0].hit and events[0].damage==forecast.damage and not events[0].crit)
 assert(keeper.hp==1 and events.any(func(event):return event.actor==keeper.id) and game.Wear.remaining(game,lyra,game.item_for(lyra))==11)
 assert(lyra.acted and game.Surrender.can_accept(game,oren,keeper))
 assert(game.Surrender.accept(game,oren,keeper,game.Surrender.PASS))
 var restored=Rules.new(edition.content)
 assert(restored.import_code(game.export_code("battle"))=="battle" and restored.at(point)==null)
 assert(restored.restore_save(previous)=="battle")
 var ordinary=restored.combat(restored.at(point+Vector2i.LEFT),restored.at(point))
 assert(ordinary[0].hit and ordinary[0].remaining==0)
 print("PASS: Check the Blade spends one sword use and 2 HP, stops at 1 HP, allows counters, and leaves safe conduct for the second ally")

func check_pinning_shot():
 var game=Rules.new()
 game.start_battle()
 var archer=game.living("player").filter(func(unit):return unit.id=="sera")[0]
 var target=game.living("enemy").filter(func(unit):return unit.weapon=="bow")[0]
 archer.item="longbow";game.normalize_equipment(archer)
 target.item="longbow";game.normalize_equipment(target)
 archer.x=8;archer.y=5;target.x=11;target.y=5
 assert(not game.CombatArts.ready(game,archer,target))
 game.trials.flags.combat_arts=true
 var regular=game.forecast(archer,target)
 var art=game.forecast(archer,target,true)
 assert(not regular.has("pin_on_hit") and art.pin_on_hit and art.art_cost==4 and art.hit_count==1 and art.counter)
 var immune=target.duplicate()
 immune.boss=true;assert(not game.forecast(archer,immune,true).pin_on_hit)
 immune.boss=false;immune.airborne=true
 assert(not game.forecast(archer,immune,true).pin_on_hit)
 var before=game.save_data("battle").duplicate(true)
 game.rng.seed=2
 var shots=game.combat(archer,target,true)
 assert(shots[0].combat_art=="Pinning Shot" and shots[0].damage>0)
 assert(target.hp>0 and target.pinned and shots[-1].pinned_name==target.name)
 var restored=Rules.new()
 assert(restored.restore_save(game.save_data("battle"))=="battle")
 var pinned=restored.living("enemy").filter(func(unit):return unit.id==target.id)[0]
 var ally=restored.living("player").filter(func(unit):return unit.id==archer.id)[0]
 restored.begin_enemy_phase()
 assert(restored.reachable(pinned).size()==1 and restored.can_attack(pinned,ally))
 restored.next_player_turn()
 assert(not pinned.has("pinned") and restored.reachable(pinned).size()>1)
 assert(game.restore_save(before)=="battle")
 archer=game.living("player").filter(func(unit):return unit.id=="sera")[0]
 target=game.living("enemy").filter(func(unit):return unit.weapon=="bow")[0]
 target.hp=1;game.rng.seed=2
 shots=game.combat(archer,target,true)
 assert(target.hp==0 and not target.has("pinned") and not shots[-1].has("pinned_name"))
 print("PASS: Pinning Shot holds a surviving grounded enemy for one phase, preserves retaliation, restores through saves and clears on the next turn")

func check_tems_pinning_shot():
 var draft=Draft.new();draft.load_roads_between_template()
 var game=Rules.new(draft.compile().content)
 var app=load("res://main.tscn").instantiate();app.settings_path=""
 app.save_path=fixture_save("pinning-shot")
 root.add_child(app);await process_frame
 app.game=game;app.preferences.values.combat="all";app.preferences.values.character_models="revised"
 for case in [["",true],["sharpshooter",true],["pathfinder",true],["",false]]:
  var promotion=case[0];var pin=case[1]
  assert(Experiments.start(game,"beacon_pinning_shot",2))
  var tem=game.at(Vector2i(31,13));var foe=game.at(Vector2i(34,13))
  assert(tem.id=="recruit_tem" and foe.name=="Ladder lookout" and game.distance(tem,foe)==3)
  if not promotion.is_empty():
   var recruit=game.roster.filter(func(unit):return unit.id==tem.id)[0]
   if recruit.level<12:game.award_xp(recruit,(12-int(recruit.level))*100-int(recruit.xp))
   assert(game.promote(recruit,promotion))
   tem.promotion=recruit.promotion
  var predicted=game.forecast(tem,foe,pin)
  assert(predicted.damage>0 and predicted.damage<foe.hp)
  var landed_seed=-1
  for candidate in range(1,256):
   game.rng.seed=candidate
   if game.roll_weapon_hit(predicted.hit) and game.rng.randi_range(0,99)>=predicted.crit:
    landed_seed=candidate
    break
  assert(landed_seed>0);game.rng.seed=landed_seed
  app.make_map();app.show_battle()
  app.click_tile(game.pos(tem));app.click_tile(game.pos(foe))
  if pin:app.side.get_node("ChooseCombatArt").pressed.emit()
  app.player_attack()
  var draw=false;var flight=false;var recovered=false
  var clip=TemMotion.PINNING if pin else TemMotion.CLIP
  var deadline=Time.get_ticks_msec()+14000
  while app.busy and Time.get_ticks_msec()<deadline:
   if is_instance_valid(app.reward_panel):app.reward_panel.request_continue()
   await process_frame
   var actors=app.stage.get_children().filter(func(node):return node is ImportedFighter)
   var subjects=actors.filter(func(actor):return actor.model.get_meta("company_art","")=="recruit_tem")
   if subjects.is_empty():continue
   var actor=subjects[0]
   if actor.pose_name=="windup" and actor.equipment.draw>=.99:
    assert(actor.player.assigned_animation==clip and absf(actor.equipment.cant-(.19 if pin else 0.0))<.03)
    if pin:assert(absf(app.camera.fov-43.0)<.10)
    draw=true
   if app.stage.get_children().any(func(node):return node is Projectile) and actor.pose_name=="strike":
    assert(actor.player.assigned_animation==clip and actor.equipment.projectile_spent)
    var opponent=actors.filter(func(other):return other!=actor)[0]
    assert(absf(opponent.position.x-actor.position.x)>=2.0*CombatDirector.archery_spacing(3)-.01)
    var bounds=app.camera.get_viewport().get_visible_rect().grow(-8)
    assert([actor,opponent].all(func(fighter):return bounds.has_point(app.camera.unproject_position(fighter.socket_position("gaze")))))
    flight=true
   if actor.pose_name=="recover" and actor.player.assigned_animation==clip:recovered=true
  assert(not app.busy and app.screen=="battle" and draw and flight and recovered)
  assert(foe.get("pinned",false)==pin and foe.hp>0)
  var marker=app.unit_nodes[foe.id].get_node_or_null("StaffCondition")
  assert((marker!=null)==pin)
  if pin:
   assert(marker.text=="PINNED" and marker.modulate==Color("f6b877"))
   app.click_tile(game.pos(foe))
   assert(app.side.get_node("EnemyReachLegend").text=="Red tiles show attack reach from this square.")
  if pin and promotion.is_empty():
   var foe_id: String=foe.id
   game.trials.flags.fog=true
   app.refresh_pieces({})
   assert(not app.unit_nodes[foe_id].get_node("StaffCondition").is_visible_in_tree())
   app.refresh_pieces({game.pos(foe):true})
   assert(app.unit_nodes[foe_id].get_node("StaffCondition").is_visible_in_tree())
   game.trials.flags.fog=false
   assert(game.rewind.use(game))
   app.refresh_pieces()
   assert(not app.unit_nodes[foe_id].has_node("StaffCondition"))
 await Shutdown.dispose(app)
 print("PASS: Tem’s Pinning Shot keeps the Watchtower bow’s full three-tile lane and returns to the field with the foe pinned. His normal draw stays separate.")

func check_disarming_blow():
 var draft=Draft.new();draft.load_roads_between_template()
 var content=draft.compile().content
 var game=Rules.new(content)
 assert(Experiments.start(game,"disarming_blow",69517))
 var lyra=game.at(Vector2i(5,4));var guard=game.at(Vector2i(6,4));var oren=game.at(Vector2i(5,3));var ivo=game.at(Vector2i(4,3))
 assert(lyra.item=="hookguard_sword" and not game.trials.flags.combat_arts and game.trials.flags.disarming_blows)
 assert(not game.in_weapon_range(oren,1) and game.can_act(oren))
 assert(game.StaffArts.name_for(game,ivo)=="Restore" and game.StaffArts.invoke(game,ivo,oren,game.pos(oren)))
 assert(not game.Conditions.disarmed(game,oren) and game.in_weapon_range(oren,1) and ivo.acted)
 var start=game.save_data("battle").duplicate(true)
 var rng=game.rng.state
 game.trials.flags.disarming_blows=false
 assert(not game.CombatArts.ready(game,lyra) and game.combat(lyra,guard,true).is_empty() and game.rng.state==rng)
 game.trials.flags.combat_arts=true
 assert(game.CombatArts.for_unit(game,lyra).name=="Slip the Guard")
 game.trials.flags.combat_arts=false;game.trials.flags.disarming_blows=true
 var boss=guard.duplicate();boss.boss=true
 var caster=guard.duplicate();caster.weapon="magic";caster.item="gale"
 assert(not game.forecast(lyra,boss,true).disarm_on_hit and not game.forecast(lyra,caster,true).disarm_on_hit)
 var forecast=game.forecast(lyra,guard,true)
 assert(forecast.counter and forecast.disarm_on_hit and forecast.art_cost==4 and forecast.hit_count==1)
 assert(game.save_data("battle")==start and game.rng.state==rng)
 var sword=game.item_for(lyra);var remaining=game.Wear.remaining(game,lyra,sword)
 var events=game.combat(lyra,guard,true)
 assert(events[0].combat_art=="Disarming Blow" and events[0].damage>0 and events.any(func(event):return event.actor==guard.id))
 assert(events[-1].disarmed_name==guard.name and game.Conditions.disarmed(game,guard) and game.Wear.remaining(game,lyra,sword)==remaining-1)
 assert(not game.can_attack(guard,lyra) and not game.forecast(lyra,guard).counter)
 var restored=Rules.new(content)
 assert(restored.import_code(game.export_code("battle"))=="battle")
 var loaded_guard=restored.at(Vector2i(6,4));var loaded_lyra=restored.at(Vector2i(5,4))
 assert(restored.Conditions.disarmed(restored,loaded_guard))
 restored.begin_enemy_phase()
 assert(restored.can_act(loaded_guard) and not restored.can_attack(loaded_guard,loaded_lyra))
 restored.next_player_turn()
 assert(not loaded_guard.has("disarmed") and restored.can_attack(loaded_guard,loaded_lyra))
 assert(game.restore_save(start)=="battle")
 lyra=game.at(Vector2i(5,4));guard=game.at(Vector2i(6,4))
 guard.hp=1
 var knockout=game.combat(lyra,guard,true)
 assert(knockout[0].hit and guard.hp==0 and not guard.has("disarmed"))
 print("PASS: the independent Disarming blows switch pays one strike, keeps the current counter, saves the following weapon restriction, and supports Restore and phase expiry")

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
 app.save_path=fixture_save("encircle-test")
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

func check_lunge():
 var draft=Draft.new();draft.load_roads_between_template()
 var edition=draft.compile()
 var game=Rules.new(edition.content)
 assert(Experiments.start(game,"steps_lunge",69517))
 var approach=Vector2i(10,3);var stair=Vector2i(9,3)
 var sable=game.at(approach);var guard=game.at(stair)
 assert(game.Lunge.available(game,sable,guard) and not game.high_ground(approach) and game.high_ground(stair))
 var opening=game.rng.state
 game.trials.flags.lunge=false
 assert(game.combat(sable,guard,false,false,true).is_empty() and game.rng.state==opening and not sable.acted)
 game.trials.flags.lunge=true
 guard.pinned=true
 assert(not game.Lunge.available(game,sable,guard))
 guard.erase("pinned");guard.boss=true
 assert(not game.Lunge.available(game,sable,guard))
 guard.boss=false
 var start=game.save_data("battle").duplicate(true)
 var branch=Rules.new(edition.content)
 var winning_seed=0
 for seed_value in range(1,128):
  assert(branch.restore_save(start)=="battle")
  branch.rng.seed=seed_value
  var attack=branch.combat(branch.at(approach),branch.at(stair),false,false,true)
  if not attack.is_empty() and attack[0].has("lunge_origins"):
   winning_seed=seed_value
   break
 assert(winning_seed>0,"Need a damaging exchange with two survivors.")
 assert(branch.at(stair).id==sable.id and branch.at(approach).id==guard.id)
 var after=branch.rng.state
 var charge=branch.Wear.remaining(branch,branch.at(stair),branch.item_for(branch.at(stair)))
 assert(branch.restore_save(start)=="battle")
 branch.rng.seed=winning_seed
 branch.combat(branch.at(approach),branch.at(stair))
 assert(branch.rng.state==after and branch.at(approach).id==sable.id)
 assert(branch.Wear.remaining(branch,branch.at(approach),branch.item_for(branch.at(approach)))==charge)
 assert(branch.restore_save(start)=="battle")
 var fallen=branch.at(stair);fallen.hp=1;branch.rng.seed=winning_seed
 var killed=branch.combat(branch.at(approach),fallen,false,false,true)
 assert(fallen.hp<=0 and not killed[0].has("lunge_origins") and branch.at(approach).id==sable.id)
 assert(branch.restore_save(start)=="battle")
 var rider=branch.at(approach)
 rider.job="Rider"
 branch.trials.flags.canto=true;branch.rng.seed=winning_seed
 assert(branch.combat(rider,branch.at(stair),false,false,true)[0].has("lunge_origins"))
 assert(not branch.Canto.eligible(branch,rider))
 assert(branch.restore_save(start)=="battle")
 var foe=branch.at(stair);var victim=branch.at(approach)
 foe.x=approach.x;victim.x=stair.x;foe.ai="pursue"
 branch.begin_enemy_phase()
 assert(branch.Lunge.enemy_wants(branch,foe,victim))
 var ai=preload("res://scripts/tactics.gd").new()
 var used=false
 for seed_value in range(1,128):
  foe.hp=foe.max_hp;victim.hp=victim.max_hp
  foe.acted=false;branch.rng.seed=seed_value
  var counter=ai.apply_plan(branch,foe,{"position":approach,"target":victim.id,"action":"attack"})
  if not counter.is_empty() and counter[0].has("lunge_origins"):
   used=true
   break
 assert(used and branch.at(stair)==foe and branch.at(approach)==victim)
 var app=load("res://main.tscn").instantiate();app.settings_path=""
 app.save_path=fixture_save("lunge-test")
 root.add_child(app);await process_frame
 app.preferences.values.combat="map"
 game.rng.seed=winning_seed
 app.game=game;app.make_map();app.show_battle()
 app.click_tile(approach);app.click_tile(stair)
 app.side.get_node("ChooseLunge").pressed.emit()
 assert(app.side.has_node("LungeForecast") and app.markers.has_node("LungeLanding") and app.markers.has_node("LungeWithdrawal"))
 app.player_attack()
 assert(app.busy and game.at(stair).id==sable.id and game.at(approach).id==guard.id)
 var saved=Rules.new(edition.content)
 assert(saved.load_game(app.campaign_save_path())=="battle" and saved.at(stair).id==sable.id)
 assert(saved.rewind.use(saved) and saved.at(approach).id==sable.id)
 var saw_slide=false
 var deadline=Time.get_ticks_msec()+8000
 while app.busy and Time.get_ticks_msec()<deadline:
  var actor=app.unit_nodes[sable.id]
  if app.battle_hint.text.contains("Skip lunge"):
   var start_point=app.map_position(approach)
   var finish_point=app.map_position(stair)
   saw_slide=saw_slide or (actor.position.distance_to(start_point)>.045 and actor.position.distance_to(finish_point)>.045)
  if is_instance_valid(app.reward_panel):app.reward_panel.request_continue()
  await process_frame
 assert(not app.busy and saw_slide and app.unit_nodes[sable.id].position.is_equal_approx(app.map_position(stair)))
 assert(game.can_attack(game.at(Vector2i(11,3)),guard))
 var result=JSON.parse_string(JSON.stringify(game.save_data("battle")))
 for skip in [false,true]:
  assert(game.restore_save(start)=="battle")
  game.rng.seed=winning_seed
  await check_lunge_cut(app,game,approach,stair,skip)
  var observed=JSON.parse_string(JSON.stringify(game.save_data("battle")))
  assert(observed==result,"Different saved fields: %s"%[result.keys().filter(func(key):return observed.get(key)!=result[key])])
 await Shutdown.dispose(app)
 print("PASS: Lunge trades the stair squares after a damaging exchange, preserves rolls and wear, supports enemy cover-seeking, saves before movement and rewinds the positions")

func check_drive_back():
 var draft=Draft.new();draft.load_roads_between_template()
 var edition=draft.compile()
 var game=Rules.new(edition.content)
 const APPROACH=Vector2i(7,5)
 const DOOR=Vector2i(6,5)
 const LANDING=Vector2i(5,5)
 const MERET=Vector2i(6,6)
 assert(Experiments.start(game,"kiln_drive_back",69517))
 var actor=game.at(APPROACH);var foe=game.at(DOOR)
 var forecast=game.forecast(actor,foe,true)
 assert(actor.item=="kiln_pike" and forecast.drive_landing==LANDING and forecast.art_cost==4 and forecast.hit_count==1)
 assert(not game.forecast(actor,foe).has("drive_landing"))
 assert(not game.reachable(game.at(MERET)).has(DOOR))
 for condition in ["boss","pinned","airborne"]:
  foe[condition]=true
  assert(game.forecast(actor,foe,true).drive_landing==game.CombatArts.NO_LANDING)
  foe.erase(condition)
 var ally=game.at(MERET)
 game.FieldAssists.place(game,ally,LANDING)
 assert(game.forecast(actor,foe,true).drive_landing==game.CombatArts.NO_LANDING)
 game.FieldAssists.place(game,ally,MERET)
 game.civilian_tiles.pella=[LANDING.x,LANDING.y]
 assert(game.forecast(actor,foe,true).drive_landing==game.CombatArts.NO_LANDING)
 game.civilian_tiles.erase("pella")
 var row: String=game.info().map[LANDING.y]
 game.info().map[LANDING.y]=row.substr(0,LANDING.x)+"#"+row.substr(LANDING.x+1)
 assert(game.forecast(actor,foe,true).drive_landing==game.CombatArts.NO_LANDING)
 game.info().map[LANDING.y]=row
 var start=game.save_data("battle").duplicate(true)
 var branch=Rules.new(edition.content)
 var winning_seed=0
 for seed_value in range(1,128):
  assert(branch.restore_save(start.duplicate(true))=="battle")
  branch.rng.seed=seed_value
  var events=branch.combat(branch.at(APPROACH),branch.at(DOOR),true)
  if events[0].has("driven_back"):
   winning_seed=seed_value
   assert(events[0].driven_back=={"id":foe.id,"from":DOOR,"to":LANDING})
   assert(events[0].combat_art=="Drive Back" and events[0].art_cost==4)
   assert(branch.at(APPROACH).id==actor.id and branch.at(DOOR)==null)
   assert(branch.reachable(branch.at(MERET)).has(DOOR))
   assert(branch.Wear.remaining(branch,branch.at(APPROACH),branch.item_for(branch.at(APPROACH)))==game.Wear.remaining(game,actor,game.item_for(actor))-1)
   break
 assert(winning_seed>0)
 for outcome in ["defeated","blocked","ordinary","counter","rider"]:
  assert(branch.restore_save(start.duplicate(true))=="battle")
  branch.rng.seed=winning_seed
  var lead=branch.at(APPROACH);var guard=branch.at(DOOR)
  if outcome=="defeated":guard.hp=1
  if outcome=="blocked":branch.FieldAssists.place(branch,branch.at(MERET),LANDING)
  if outcome=="counter":lead.hp=5;guard.pow=400
  if outcome=="rider":lead.job="Rider";branch.trials.flags.canto=true
  var events=branch.combat(lead,guard,outcome!="ordinary")
  if outcome=="rider":
   assert(events[0].has("driven_back") and not branch.Canto.eligible(branch,lead))
   continue
  assert(not events[0].has("driven_back") and branch.pos(guard)==DOOR,outcome)
  if outcome=="counter":assert(lead.hp==0)
  if outcome=="defeated":assert(guard.hp==0)
 var missed=false
 for seed_value in range(1,128):
  assert(branch.restore_save(start.duplicate(true))=="battle")
  branch.rng.seed=seed_value
  var lead=branch.at(APPROACH);var guard=branch.at(DOOR)
  lead.speed=0;guard.speed=25
  var events=branch.combat(lead,guard,true)
  if events[0].hit:continue
  assert(not events[0].has("driven_back") and branch.pos(guard)==DOOR and events[0].art_cost==4)
  missed=true;break
 assert(missed)
 var app=load("res://main.tscn").instantiate();app.settings_path=""
 app.save_path=fixture_save("drive-back")
 root.add_child(app);await process_frame
 app.game=game
 var quick_result={}
 for mode in ["map","all","skip"]:
  assert(game.restore_save(start.duplicate(true))=="battle")
  game.rng.seed=winning_seed
  app.preferences.values.combat="map" if mode=="map" else "all"
  app.preferences.values.character_models="revised"
  app.make_map();app.show_battle()
  app.click_tile(APPROACH);app.click_tile(DOOR)
  app.side.get_node("ChooseCombatArt").pressed.emit()
  assert(app.side.get_node("DriveBackForecast").text.contains("amber") and app.markers.has_node("DriveBackLanding"))
  app.player_attack()
  assert(app.busy and game.at(LANDING).id==foe.id and game.at(DOOR)==null)
  var saved=Rules.new(edition.content)
  assert(saved.load_game(app.campaign_save_path())=="battle" and saved.at(LANDING).id==foe.id)
  assert(saved.rewind.use(saved) and saved.at(DOOR).id==foe.id and saved.at(APPROACH).hp==actor.hp)
  var saw_shift=false;var requested_skip=false;var reached_cut=false;var cut_gap=0.0
  var saw_thrust=false;var saw_settle=false
  var deadline=Time.get_ticks_msec()+16000
  while app.busy and Time.get_ticks_msec()<deadline:
   if mode=="map" and app.battle_hint.text.contains("Skip shove"):
    var visual=app.unit_nodes[foe.id]
    saw_shift=saw_shift or (visual.position.distance_to(app.map_position(DOOR))>.045 and visual.position.distance_to(app.map_position(LANDING))>.045)
   var directors=app.stage.get_children().filter(func(node):return node is CombatDirector)
   var caption=app.ui.get_node_or_null("CombatCaption")
   if app.stage.visible and not directors.is_empty():
    var lead=directors[0].subjects[0]
    assert(lead is ImportedFighter and lead.equipment.equipped=="kiln_pike")
    saw_thrust=saw_thrust or lead.player.assigned_animation==SableMotion.THRUST
   if app.stage.visible and not directors.is_empty() and directors[0].crossing_active and caption!=null and caption.visible:
    assert(caption.text=="DRIVE BACK")
    reached_cut=true
    if mode=="skip" and not requested_skip:app.request_combat_skip();requested_skip=true
    var frame=app.camera.get_viewport().get_visible_rect()
    var pair=directors[0].subjects
    var distance=pair[0].position.distance_to(pair[1].position)
    if is_zero_approx(cut_gap):cut_gap=distance
    saw_shift=saw_shift or distance>cut_gap+.65
    if distance>cut_gap+.90 and pair[1].pose_name=="guard":
     assert(pair[0].pose_name=="guard" and is_equal_approx(distance,cut_gap+.96))
     saw_settle=true
    for fighter in pair:assert(frame.has_point(app.camera.unproject_position(fighter.position+Vector3.UP*.95)))
   if is_instance_valid(app.reward_panel):app.reward_panel.request_continue()
   await process_frame
  assert(not app.busy and app.screen=="battle" and app.unit_nodes[foe.id].position.is_equal_approx(app.map_position(LANDING)))
  assert(reached_cut and requested_skip if mode=="skip" else saw_shift)
  assert(saw_thrust==(mode!="map"))
  assert(saw_settle==(mode=="all"))
  var result=JSON.parse_string(JSON.stringify(game.save_data("battle")))
  if mode=="map":quick_result=result
  else:assert(result==quick_result)
 await Shutdown.dispose(app)
 print("PASS: Drive Back opens a lane after counters, forecasts occupied and protected landings, and carries the new square through save, recall, Quick Map, 3D and Skip")

func check_lunge_cut(app,game,approach: Vector2i,stair: Vector2i,skip: bool):
 app.preferences.values.combat="all"
 app.preferences.values.character_models="revised"
 app.make_map();app.show_battle()
 var attacker_id=game.at(approach).id;var defender_id=game.at(stair).id
 app.click_tile(approach);app.click_tile(stair)
 app.side.get_node("ChooseLunge").pressed.emit()
 app.player_attack()
 var crossed=false;var lanes=false;var skipped=false;var screen_side=0.0
 var until=Time.get_ticks_msec()+16000
 while app.busy and Time.get_ticks_msec()<until:
  var directors=app.stage.get_children().filter(func(node):return node is CombatDirector)
  var caption=app.ui.get_node_or_null("CombatCaption")
  if app.stage.visible and not directors.is_empty() and directors[0].crossing_active and caption!=null and caption.visible:
   var pair=directors[0].subjects
   var lead: Node3D=pair[0];var other: Node3D=pair[1]
   if is_zero_approx(screen_side):screen_side=signf(other.position.x-lead.position.x)
   assert(caption.text=="LUNGE")
   var viewport=app.camera.get_viewport().get_visible_rect()
   for fighter in pair:
    assert(viewport.has_point(app.camera.unproject_position(fighter.position+Vector3.UP*.95)))
   if lead.position.z>.18 and other.position.z<-.18:
    assert(lead.position.distance_to(other.position)>1.0)
    lanes=true
    if skip and not skipped:app.request_combat_skip();skipped=true
   if screen_side*(lead.position.x-other.position.x)>.40:crossed=true
  if app.world.visible and is_instance_valid(app.battle_hint):
   assert(not app.battle_hint.text.contains("Skip lunge"))
  if is_instance_valid(app.reward_panel):app.reward_panel.request_continue()
  await process_frame
 assert(not app.busy and lanes and (skipped if skip else crossed))
 assert(app.unit_nodes[attacker_id].position.is_equal_approx(app.map_position(stair)))
 assert(app.unit_nodes[defender_id].position.is_equal_approx(app.map_position(approach)))
