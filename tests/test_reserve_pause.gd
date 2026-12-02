extends SceneTree

const Draft=preload("res://scripts/campaign_draft.gd")
const Rules=preload("res://scripts/rules.gd")
const Settings=preload("res://scripts/campaign_settings.gd")
const Tactics=preload("res://scripts/tactics.gd")
const Shutdown=preload("helpers/game_shutdown.gd")

func _initialize():call_deferred("run")

func gang(game: Rules) -> Dictionary:
 return game.living("enemy").filter(func(unit):return unit.name=="Foraging gang")[0]

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 var build=draft.compile()
 var index=draft.index_for("bent_mile")
 var game=Rules.new(build.content);game.chapter=index
 var tactics=Tactics.new()
 game.trials.flags.supply_raids=true
 game.trials.flags.support_strikes=true
 Settings.set_enabled(game,"reserve_pause",true)
 game.start_battle();game.turn=3;game.begin_enemy_phase()
 var arrival=gang(game)
 assert(game.reserve_waiting(arrival) and arrival.acted and not game.can_act(arrival))
 assert(tactics.threatened_tiles(game,arrival).is_empty() and tactics.plan(game,arrival).action=="wait")
 assert(game.pos(arrival)==Vector2i(1,9))
 var a=game.living("player")[0];a.x=2;a.y=8
 var other=game.living("enemy").filter(func(unit):return unit.id=="enemy_3")[0]
 other.x=1;other.y=8
 assert(game.can_attack(other,a) and not game.forecast(other,a).has("support"))
 a.y=9;assert(game.can_attack(arrival,a),"A new reserve can counter a fighter next to them")
 game.phase="player"
 assert(game.combat(a,arrival).any(func(event):return event.actor==arrival.id))
 game.phase="enemy"
 a.x=1;a.y=4

 var snapshot=JSON.parse_string(JSON.stringify(game.save_data("battle")))
 var reloaded=Rules.new(build.content);assert(reloaded.restore_save(snapshot)=="battle")
 assert(reloaded.reserve_waiting(gang(reloaded)) and gang(reloaded).acted)
 Settings.set_enabled(reloaded,"reserve_pause",false)
 assert(reloaded.reserve_waiting(gang(reloaded)) and not reloaded.can_act(gang(reloaded)))
 var invalid=snapshot.duplicate(true)
 invalid.units.filter(func(unit):return unit.name=="Foraging gang")[0].acted=false
 assert(not game.valid_save(invalid))
 reloaded.next_player_turn();reloaded.begin_enemy_phase()
 arrival=gang(reloaded)
 assert(not reloaded.reserve_waiting(arrival) and reloaded.can_act(arrival))
 assert(tactics.plan(reloaded,arrival).action=="supply_raid")

 game.info().enemies[4].arrival_phase="player"
 game.start_battle();game.turn=2;game.next_player_turn()
 arrival=gang(game);assert(game.phase=="player" and game.reserve_waiting(arrival))
 game.begin_enemy_phase();assert(not game.can_act(arrival))
 var app=load("res://main.tscn").instantiate()
 app.settings_path="";app.save_path="/private/tmp/poem-reserve-pause-%d.json"%Time.get_ticks_usec()
 root.add_child(app);await process_frame
 game.phase="player"
 app.game=game;app.make_map();app.show_battle();app.selected=arrival;app.update_side()
 assert(app.side.find_child("UnitConditions",true,false).text.contains("Arriving"))

 Settings.set_enabled(game,"reserve_pause",false)
 game.start_battle();game.turn=3;game.begin_enemy_phase()
 assert(not game.reserve_waiting(gang(game)) and game.can_act(gang(game)))
 assert(tactics.plan(game,gang(game)).action=="supply_raid")
 await Shutdown.dispose(app)
 print("PASS: newly arrived reserves can counter but wait through their arrival turn, lose no extra turn after resume, and retain ordinary reinforcement timing when the experiment is off")
 quit()
