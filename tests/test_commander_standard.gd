extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Setup=preload("res://scripts/debug_experiments.gd")
const Settings=preload("res://scripts/campaign_settings.gd")
const Shutdown=preload("helpers/game_shutdown.gd")

func _initialize():call_deferred("run")

func run():
 var game=Rules.new()
 assert(Setup.start(game,"leader_standard",17))
 var point=game.objective_position()
 var oren=game.at(point)
 var lyra=game.living("player").filter(func(unit):return unit.id=="lyra")[0]
 assert(oren.id=="oren" and game.standard_claim(point)=="player" and game.result().is_empty())
 assert(game.primary_requires_leader(point) and not game.ally_holds_standard(point))
 var checkpoint=JSON.parse_string(JSON.stringify(game.save_data("battle")))
 assert(game.valid_save(checkpoint))
 Settings.set_enabled(game,"commander_standard",false)
 assert(game.result()=="victory")
 assert(game.restore_save(checkpoint)=="battle" and game.result().is_empty())
 oren=game.at(point);lyra=game.living("player").filter(func(unit):return unit.id=="lyra")[0]

 var app=load("res://main.tscn").instantiate()
 app.settings_path="";app.save_path="/private/tmp/poem-commander-standard-%d.json"%Time.get_ticks_usec()
 root.add_child(app);await process_frame
 app.game=game;app.make_map();app.show_battle()
 app.terrain_card.inspect(game,point,null)
 assert(app.terrain_card.standard.visible and app.terrain_card.standard.text=="Lyra must claim this standard")
 assert(app.objective_label.text.contains("Lyra must hold"))
 assert(game.move_unit(oren,point+Vector2i.UP) and game.move_unit(lyra,point))
 app.selected=lyra;app.update_side()
 assert(app.side.find_children("*","Button",true,false).any(func(button):return button.text=="Claim primary standard"))
 assert(game.ally_holds_standard(point) and game.result()=="victory")

 game.info().hold_enemy_phase=true;game.info().extra_standards=[[12,3]]
 assert(game.result().is_empty() and game.capture_tiles().all(game.ally_holds_standard))
 game.begin_enemy_phase();assert(game.standard_hold_turn==game.turn and game.result().is_empty())
 game.next_player_turn();assert(game.result()=="victory")
 lyra.hp=0;game.DeathDoor.fall(game,lyra)
 assert(game.DeathDoor.downed(lyra) and game.result().is_empty() and not game.ally_holds_standard(point))
 var healer=game.living("player").filter(func(unit):return unit.id=="ivo")[0]
 healer.x=11;healer.y=4
 assert(game.heal(healer,lyra) and game.ally_holds_standard(point) and game.result()=="victory")
 lyra.hp=0;game.DeathDoor.fall(game,lyra)
 game.begin_enemy_phase();game.next_player_turn();game.begin_enemy_phase()
 assert(game.result()=="defeat" and not game.permadeath)

 var deferred=Rules.new();deferred.chapter=1;deferred.deployed=["oren","sera"]
 deferred.start_battle();Settings.set_enabled(deferred,"commander_standard",true)
 assert(not deferred.commander_standard_active() and deferred.must_deploy_leader())
 deferred.start_battle()
 assert(deferred.commander_standard_active() and "lyra" in deferred.deployment_slots())
 deferred.chapter=0;deferred.start_battle()
 assert(not deferred.commander_standard_active() and not deferred.must_deploy_leader() and not deferred.leader_fall_is_defeat())
 deferred.chapter=1;deferred.trials.flags.courier=true;deferred.info().dispatch={"name":"Toll register","destination":[3,3]}
 deferred.start_battle()
 assert(deferred.Courier.active(deferred) and not deferred.commander_standard_active() and not deferred.must_deploy_leader())
 var previous=Rules.new(app.roads_between_campaign().content);previous.chapter=1;previous.start_battle()
 var old=previous.save_data("battle").duplicate(true)
 old.campaign_id="7d947ef181d5af37d3c1d5748c2da82b6e8cbaca517cba17b9726f5de9f7d7a3"
 old.trials.flags.erase("commander_standard")
 assert(previous.restore_save(old)=="battle" and not previous.trials.flags.commander_standard)
 await Shutdown.dispose(app)
 print("PASS: leader-only primary claims, ordinary secondary holders, phase defense, timely rescue, defeat, deferred activation, and older saves")
 quit()
