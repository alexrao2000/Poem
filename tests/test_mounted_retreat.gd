extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Tactics=preload("res://scripts/tactics.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Settings=preload("res://scripts/campaign_settings.gd")
const Shutdown=preload("helpers/game_shutdown.gd")

func _initialize():call_deferred("run")

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 var content=draft.compile().content
 var game=Rules.new(content)
 game.chapter=20;game.trials.flags.canto=true;game.trials.flags.class_terrain=true
 game.deployed=["lyra","recruit_jory","recruit_tem"];game.start_battle()
 var jory=game.living("player").filter(func(unit):return unit.id=="recruit_jory")[0]
 var tem=game.living("player").filter(func(unit):return unit.id=="recruit_tem")[0]
 var enemy=game.living("enemy")[0]
 # The West Beacon road runs along rank five, with rough ground one row south.
 jory.x=3;jory.y=4;tem.x=2;tem.y=4;enemy.x=6;enemy.y=4
 var start=game.pos(jory);var attack_tile=Vector2i(5,4);var cost=game.reachable(jory)[attack_tile]
 assert(cost==2 and game.move_unit(jory,attack_tile) and jory.ride_cost==cost)
 assert(game.undo_move(jory) and game.pos(jory)==start and not jory.has("ride_cost"))
 assert(game.move_unit(jory,attack_tile))
 enemy.pow=1;enemy.defense=1;enemy.item="iron_lance";enemy.hp=enemy.max_hp
 assert(not game.combat(jory,enemy).is_empty() and game.Canto.eligible(game,jory))
 assert(jory.canto_steps==game.movement_allowance(jory)-cost and jory.acted)
 var options=game.Canto.destinations(game,jory)
 assert(not options.has(game.pos(tem)) and not options.has(game.pos(enemy)) and not options.has(Vector2i(-1,4)))
 assert(not game.Canto.finish(game,jory,game.pos(tem)))
 var saved=game.save_data("battle").duplicate(true)
 var restored=Rules.new(content);assert(restored.restore_save(saved)=="battle")
 var rider=restored.living("player").filter(func(u):return u.id==jory.id)[0]
 assert(restored.Canto.destinations(restored,rider)==options)
 restored.trials.flags.wounded_movement=true
 rider.hp=int(rider.max_hp)/4
 assert(restored.Canto.remaining_budget(restored,rider)==rider.canto_steps-1)
 rider.ride_cost=restored.movement_allowance(rider)
 assert(not restored.Canto.eligible(restored,rider) and restored.Canto.destinations(restored,rider).is_empty())
 assert(restored.restore_save(saved)=="battle")
 rider=restored.living("player").filter(func(u):return u.id==jory.id)[0]
 var exit_tile=Vector2i(4,4);assert(restored.Canto.finish(restored,rider,exit_tile) and restored.pos(rider)==exit_tile)
 assert(rider.acted and not restored.can_act(rider) and not restored.Canto.finish(restored,rider,start))
 assert(not restored.undo_move(rider))
 game.begin_enemy_phase();assert(not jory.has("canto_steps"))
 game.next_player_turn();assert(not jory.has("ride_cost") and game.can_act(jory))
 game.trials.flags.canto=false;jory.acted=true;game.Canto.budget_after_attack(game,jory);assert(not jory.has("canto_steps"))
 game.trials.flags.canto=true;jory.moved=true;jory.erase("ride_cost")
 game.Canto.budget_after_attack(game,jory);assert(not jory.has("canto_steps"))
 jory.moved=false;game.Canto.budget_after_attack(game,jory)
 assert(game.Canto.eligible(game,jory) and game.Canto.finish(game,jory,game.pos(jory)))
 tem.acted=true;game.Canto.budget_after_attack(game,tem);assert(not tem.has("canto_steps"))
 var practice=Rules.new()
 assert(Debug.start(practice,"pier_canto",17))
 var bram=practice.living("player").filter(func(u):return u.id=="bram")[0]
 var raider=practice.living("enemy").filter(func(u):return u.id=="enemy_1")[0]
 assert(practice.move_unit(bram,Vector2i(4,5)) and practice.can_attack(bram,raider))
 assert(raider.item=="casting_axe" and practice.can_attack(raider,bram))
 var throws=practice.combat(bram,raider)
 assert(throws.any(func(strike):return strike.actor==raider.id) and practice.Canto.destinations(practice,bram).has(Vector2i(4,3)))
 verify_enemy_retreat(draft)
 verify_indoor_dismount(draft)
 await verify_dismount()
 print("PASS: Jory retains actual movement spent after attacking, can hold or retreat once, respects terrain and blockers, resumes across saves and never gains a second combat action")
 quit()

func verify_enemy_retreat(draft):
 var content=draft.compile().content
 var tactics=Tactics.new()
 var game=Rules.new(content)
 assert(Debug.start(game,"bent_skirmisher",71213))
 var prepared=game.export_code("battle")
 var outcomes=[]
 for enabled in [false,true]:
  assert(game.import_code(prepared)=="battle")
  game.trials.flags.enemy_canto=enabled
  var rider=game.at(Vector2i(11,6))
  var lyra=game.at(Vector2i(8,5))
  game.begin_enemy_phase()
  var order=tactics.plan(game,rider)
  assert(order.position==Vector2i(9,6) and order.target==lyra.id)
  assert(game.Canto.enemy_budget(game,rider,order.position)==(5 if enabled else 0))
  assert(game.Canto.enemy_budget(game,rider,Vector2i(18,6))==0)
  var counter=tactics.threatened_tiles(game,lyra)
  assert(counter.has(order.position) and not counter.has(Vector2i(14,6)))
  var strikes=tactics.apply_plan(game,rider,order)
  assert(rider.acted and not game.can_act(rider) and strikes[0].has("mounted_retreat")==enabled)
  assert(not game.trials.flags.canto and not rider.has("canto_steps") and not rider.has("ride_cost"))
  if enabled:
   assert(strikes[0].mounted_retreat.path==[Vector2i(9,6),Vector2i(10,6),Vector2i(11,6),Vector2i(12,6),Vector2i(13,6),Vector2i(14,6)])
  assert(game.pos(rider)==(Vector2i(14,6) if enabled else order.position))
  outcomes.append([lyra.hp,rider.hp,game.rng.state])
  var saved=Rules.new(content)
  assert(saved.import_code(game.export_code("battle"))=="battle" and saved.phase=="enemy")
  assert(saved.at(game.pos(rider)).acted and saved.trials.flags.enemy_canto==enabled)
  saved.next_player_turn()
  assert(saved.trials.flags.enemy_canto==enabled and saved.at(game.pos(rider)).id==rider.id)
 assert(outcomes[0]==outcomes[1])
 assert(game.import_code(prepared)=="battle")
 game.trials.flags.enemy_canto=true
 game.trials.flags.wounded_movement=true
 var hurt=game.at(Vector2i(11,6))
 var defender=game.at(Vector2i(8,5))
 defender.speed=40;defender.pow=1
 assert(game.ready_equipment(defender,"lamplight_blade"))
 hurt.hp=int(hurt.max_hp)/4+2
 game.begin_enemy_phase()
 var attack={"action":"attack","position":Vector2i(9,6),"target":defender.id}
 assert(game.Canto.enemy_budget(game,hurt,attack.position)==5)
 var wounded_exchange=tactics.apply_plan(game,hurt,attack)
 assert(game.wounded_movement_loss(hurt)==1 and wounded_exchange[0].has("mounted_retreat"))
 var retreat_path=wounded_exchange[0].mounted_retreat.path
 var spent=0
 for tile in retreat_path.slice(1):spent+=game.travel_cost(hurt,game.terrain(tile),tile)
 assert(spent<=4,"A counter wound shortens the retreat budget after the approach is paid")
 assert(game.import_code(prepared)=="battle")
 var rider=game.at(Vector2i(11,6))
 var meret=game.at(Vector2i(7,7))
 assert(game.move_unit(meret,Vector2i(10,7)))
 assert(game.StaffArts.resolve(game,meret,rider,game.pos(rider)).landed)
 game.begin_enemy_phase()
 var order=tactics.plan(game,rider)
 assert(order.action=="attack" and order.position==game.pos(rider))
 assert(not tactics.apply_plan(game,rider,order)[0].has("mounted_retreat"))
 assert(game.pos(rider)==Vector2i(11,6))
 assert(game.import_code(prepared)=="battle")
 var previous=game.save_data("battle")
 previous.trials.flags.erase("enemy_canto")
 assert(game.restore_save(previous)=="battle" and not game.trials.flags.enemy_canto)
 draft.data.settings.enemy_canto=true
 var copy=Draft.new()
 assert(copy.decode(draft.encode()).is_empty() and copy.compile().settings.enemy_canto and not copy.compile().settings.canto)
 print("PASS: an enemy attack spends two movement points before withdrawing five, Freeze prevents the ride, both runs keep identical combat and RNG, and save and campaign-draft transfer preserve the rule")

func verify_indoor_dismount(draft):
 var fixture=Draft.new()
 assert(fixture.decode(draft.encode()).is_empty())
 var level=fixture.data.chapters[fixture.index_for("archive")].level
 assert(level.force_dismount)
 level.enemies.append({"position":[9,3],"name":"Intake rider","job":"Rider","ai":"pursue","item":"javelin"})
 level.enemies.append({"position":[9,4],"name":"Archive relief rider","job":"Rider","ai":"pursue","item":"javelin","arrival_turn":3,"arrival_phase":"enemy"})
 assert(fixture.playtest_problem().is_empty())
 var content=fixture.compile().content
 var game=Rules.new(content)
 assert(Debug.start(game,"archive_indoor_riders",17))
 var bram=game.at(Vector2i(9,1))
 var una=game.at(Vector2i(6,1))
 var enemy=game.at(Vector2i(9,3))
 var relief=game.enemy_waves.filter(func(wave):return wave.unit.name=="Archive relief rider")[0]
 var reader=game.at(Vector2i(8,1))
 assert(bram.id=="bram" and game.can_attack(bram,reader))
 assert(game.Riding.restricted(game) and Settings.preparation_lines(game).any(func(line):return "Horses wait outside" in line))
 for unit in [bram,una,enemy,relief.unit]:
  assert(not game.Riding.mounted(unit) and unit.dismounted_indoors)
  assert(game.movement_allowance(unit)==unit.move-game.Riding.MOVEMENT_LOSS)
 assert(not game.Riding.can_change(game,bram))
 game.trials.flags.enemy_canto=true
 assert(not game.Canto.enemy_can_retreat(game,enemy))
 var anti_cavalry=enemy.merged({"weapon":"lance","item":"riders_bane"},true)
 assert(game.effectiveness(anti_cavalry,bram)==1)
 var restored=Rules.new(content)
 assert(restored.import_code(game.export_code("battle"))=="battle" and restored.at(Vector2i(9,3)).dismounted_indoors)
 assert(restored.wait_unit(restored.at(Vector2i(9,1))) and restored.rewind.use(restored))
 assert(restored.at(Vector2i(9,1)).dismounted_indoors and not restored.at(Vector2i(9,1)).acted)
 Settings.set_enabled(game,"indoor_dismount",false)
 assert([bram,una,enemy,relief.unit].all(game.Riding.mounted))
 assert(game.effectiveness(anti_cavalry,bram)==3 and game.Canto.enemy_can_retreat(game,enemy))
 assert(game.Riding.change(game,una),"A voluntary dismount remains distinct from the room rule")
 bram.ride_cost=1;bram.canto_steps=2;bram.acted=true
 var rng=game.rng.state
 Settings.set_enabled(game,"indoor_dismount",true)
 assert(not bram.has("ride_cost") and not bram.has("canto_steps") and bram.acted)
 Settings.set_enabled(game,"indoor_dismount",false)
 assert(game.Riding.mounted(bram) and una.dismounted and not una.has("dismounted_indoors"))
 assert(game.rng.state==rng and game.valid_save(game.save_data("battle")))
 game.chapter=20
 Settings.set_enabled(game,"indoor_dismount",true)
 game.start_battle()
 assert(game.living("player").filter(func(unit):return unit.job=="Rider").all(game.Riding.mounted))
 print("PASS: both armies and reserves leave their mounts outside the Archive, with exact saves and recall, reversible footing and ordinary outdoor deployment")

func verify_dismount():
 var app=load("res://main.tscn").instantiate()
 app.settings_path=""
 app.save_path=Shutdown.fixture_save("dismount","POEM_RETREAT_TEST_WORKSPACE")
 root.add_child(app);await process_frame
 app.preferences.values.auto_end=false
 var compiled=app.roads_between_campaign()
 var game=Rules.new(compiled.content);app.game=game;app.story=compiled.story
 game.chapter=20;game.deployed=["lyra","recruit_jory","una"];game.action_saves=true
 game.trials.flags.canto=true;game.trials.flags.class_terrain=true
 game.start_battle()
 var rider=game.living("player").filter(func(unit):return unit.id=="recruit_jory")[0]
 var original=app.map_catalog.asset_id_for(rider)
 var lance=game.living("enemy")[0].merged({"weapon":"lance","item":"riders_bane"},true)
 assert(game.effectiveness(lance,rider)==3 and game.travel_cost(rider,"f")==3)
 assert(not game.Riding.can_change(game,rider))
 game.trials.flags.dismount=true
 assert(not game.Riding.can_change(game,rider.merged({"airborne":true},true)))
 app.make_map();app.selected=rider;app.show_battle()
 rider.acted=true;rider.canto_steps=3
 var reachable=game.Canto.destinations(game,rider)
 var tile=reachable.keys().filter(func(point):return point!=game.pos(rider))[0]
 app.preview_route(tile)
 assert(app.terrain_card.route_cost.text=="Canto · %d/3 movement"%reachable[tile])
 rider.acted=false;rider.erase("canto_steps")
 app.highlight()
 assert(not app.terrain_card.route_cost.visible)
 var button=app.ui.find_child("ChangeRiderStance",true,false)
 assert(button!=null and button.text=="Dismount")
 button.pressed.emit()
 await process_frame
 assert(rider.dismounted and rider.acted and not game.Riding.can_change(game,rider))
 assert(game.movement_allowance(rider)==int(rider.move)-2 and game.travel_cost(rider,"f")==2)
 assert(game.effectiveness(lance,rider)==1 and not game.class_name_for(rider).is_empty())
 assert(app.map_catalog.asset_id_for(rider)=="recruit.recruit_jory.foot" and app.map_catalog.asset_id_for(rider)!=original)
 var contacts=[]
 app.travel_audio.step_played.connect(func(family):contacts.append(family))
 app.map_step_feedback(rider,game.pos(rider),Vector2i.RIGHT,0)
 assert(contacts.size()==1 and contacts[0].begins_with("foot_"))
 game.Canto.budget_after_attack(game,rider)
 assert(not game.Canto.eligible(game,rider) and not rider.has("canto_steps"))
 var restored=Rules.new(compiled.content)
 assert(restored.load_game(app.save_path)=="battle" and restored.at(game.pos(rider)).dismounted)
 var impossible=restored.save_data("battle").duplicate(true)
 impossible.units.filter(func(unit):return unit.id==rider.id)[0].canto_steps=1
 assert(not restored.valid_save(impossible))
 app.prepare_stage_preview({"environment":"village"})
 for unit in game.living("player").filter(func(member):return member.job=="Rider"):
  var on_foot=unit.merged({"dismounted":true},true)
  var actor=app.make_fighter(on_foot,Vector3.ZERO)
  assert(actor.model.get_meta("company_art","")==unit.id)
  assert(actor.get_meta("source_model","").contains("study_rider_foot_") and actor.model.get_node_or_null("Mount")==null)
  assert(actor.socket_node("projectile")!=null and actor.poses.has("throw"))
  var track=actor.player.get_animation("Death01").find_track(NodePath("Armature/Skeleton3D:root"),Animation.TYPE_POSITION_3D)
  assert(track>=0 and actor.player.get_animation("Death01").track_get_key_count(track)>2)
  actor.queue_free()
 app.preferences.values.character_models="current"
 var fallback=app.make_fighter(rider,Vector3.ZERO)
 assert(not fallback.mounted and not fallback.bones.has("Horse"))
 fallback.queue_free()
 game.begin_enemy_phase();game.next_player_turn();game.trials.flags.dismount=false
 app.make_map();app.selected=rider;app.show_battle()
 button=app.ui.find_child("ChangeRiderStance",true,false)
 assert(button!=null and button.text=="Remount")
 button.pressed.emit();await process_frame
 assert(not rider.has("dismounted") and rider.acted and game.effectiveness(lance,rider)==3)
 assert(app.map_catalog.asset_id_for(rider)==original and game.movement_allowance(rider)==rider.move)
 app.map_step_feedback(rider,game.pos(rider),Vector2i.RIGHT,0)
 assert(contacts.size()==2 and contacts[1].begins_with("hoof_"))
 game.start_battle()
 assert(game.living("player").all(func(unit):return not unit.has("dismounted")))
 assert(Debug.start(game,"archive_indoor_riders",17))
 var intake_rider=game.build_enemy({"job":"Rider","position":[9,3],"item":"javelin"},32)
 assert(intake_rider.dismounted_indoors)
 app.preferences.values.character_models="revised"
 app.prepare_stage_preview({"environment":"observatory"})
 var infantry=app.make_fighter(intake_rider,Vector3.ZERO)
 assert(infantry.get_meta("source_model","").contains("study_enemy_rider_foot") and infantry.model.get_node_or_null("Mount")==null)
 infantry.queue_free()
 await verify_retreat_presentation(app,compiled)
 await Shutdown.dispose(app)
 print("PASS: Rider stance action, brush travel and anti-cavalry, fitted models on foot, active map sprite, suspended save, remount after disabling and fresh deployment")

func verify_retreat_presentation(app,compiled: Dictionary):
 var result=[]
 for mode in ["map","all"]:
  var game=Rules.new(compiled.content)
  assert(Debug.start(game,"bent_skirmisher",71213))
  var rider=game.at(Vector2i(11,6))
  app.game=game;app.selected=rider;app.target=null;app.make_map(false);app.show_battle()
  app.preferences.values.combat=mode
  var noticed=false
  app.end_turn()
  while app.busy:
   if not noticed and app.battle_hint.text=="Tab · Skip retreat":
    noticed=true
    assert(not app.stage.visible and app.world.visible and game.pos(rider)==Vector2i(14,6))
    assert(not app.unit_nodes[rider.id].position.is_equal_approx(app.map_position(game.pos(rider))))
    var resumed=Rules.new(game.content)
    assert(resumed.load_game(app.campaign_save_path())=="battle" and resumed.phase=="enemy")
    assert(resumed.at(Vector2i(14,6)).id==rider.id and resumed.at(Vector2i(14,6)).acted)
    if mode=="all":
     var skip=InputEventKey.new();skip.keycode=KEY_TAB;skip.pressed=true;app._input(skip)
   await process_frame
  assert(not app.busy and noticed and game.turn==2 and game.phase=="player")
  assert(app.unit_nodes[rider.id].position.is_equal_approx(app.map_position(Vector2i(14,6))))
  result.append(game.save_data("battle").duplicate(true))
 assert(result[0]==result[1])
 print("PASS: both combat views return to the throwing square, the enemy action already saves the retreat, and Tab settles on the same next player phase")
