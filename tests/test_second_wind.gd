extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
const APPROACH=Vector2i(22,11)
const LEASES=Vector2i(27,11)
const WATCH=Vector2i(22,10)

func _initialize():call_deferred("run")

func run():
 var app=load("res://main.tscn").instantiate();app.settings_path=""
 app.save_path="/private/tmp/poem-second-wind-test-%s.json"%Time.get_ticks_usec()
 root.add_child(app);await process_frame
 var content=app.roads_between_campaign().content
 var game=Rules.new(content)
 assert(Debug.start(game,"mill_second_wind",472019))
 var opening=game.export_code("battle")
 var jory=game.at(Vector2i(17,11));assert(jory.promotion=="outrider")
 assert(game.move_unit(jory,APPROACH) and jory.ride_cost>=5)
 var guard=game.at(WATCH);assert(guard.name=="Mill watch")
 var comparison=Rules.new(content);assert(comparison.import_code(game.export_code("battle"))=="battle")
 comparison.trials.flags.second_wind=false
 var without=comparison.combat(comparison.at(APPROACH),comparison.at(WATCH))
 assert(without.size()==1 and without[0].hit and without[0].remaining==0)
 assert(comparison.at(APPROACH).acted and comparison.Canto.eligible(comparison,comparison.at(APPROACH)))
 assert(not comparison.Canto.destinations(comparison,comparison.at(APPROACH)).has(LEASES))
 var starting_uses=game.Wear.remaining(game,jory,game.item_for(jory))
 app.game=game;app.preferences.values.auto_end=false;app.preferences.values.combat="map"
 app.make_map();app.show_battle();app.click_tile(APPROACH);app.click_tile(WATCH)
 assert(app.side.get_node("SecondWindForecast").text.contains("Act again"))
 await app.player_attack()
 assert(game.can_act(jory) and not jory.moved and not jory.has("move_origin") and not jory.has("canto_steps"))
 assert(game.Winch.point(jory.second_wind_from)==APPROACH and game.rng.state==comparison.rng.state)
 assert(game.Wear.remaining(game,jory,game.item_for(jory))==starting_uses-1)
 assert(jory.xp==comparison.at(APPROACH).xp and game.at(WATCH)==null)
 var outcomes=app.ui.find_children("*","Label",true,false)
 assert(outcomes.any(func(label):return label.text.contains("Jory can move and act again")))
 var saved=Rules.new(content);assert(saved.import_code(game.export_code("battle"))=="battle")
 var restored=saved.at(APPROACH)
 assert(saved.can_act(restored) and not saved.Skills.second_wind_ready(saved,restored))
 assert(saved.move_unit(restored,LEASES) and saved.wait_unit(restored))
 var marked=saved.pending_site_scenes().filter(func(scene):return scene.id=="east_lease_roll")
 assert(marked.size()==1 and saved.complete_site_scene(marked[0]).intercepted=="East tally detail")
 assert(saved.enemy_waves.any(func(wave):return wave.unit.name=="Lease-road riders"))
 assert(saved.rewind.use(saved) and saved.at(Vector2i(17,11)).id=="recruit_jory")
 assert(saved.Skills.second_wind_ready(saved,saved.at(Vector2i(17,11))))
 verify_limits(game,opening)
 verify_site_completion(game,opening)
 await Shutdown.dispose(app)
 print("PASS: solo defeat refreshes full movement and action, consumes one strike, survives save transfer, reaches the leases beyond Canto range, and recalls with the phase")
 quit()

func verify_limits(game,opening: String):
 var jory=game.at(APPROACH)
 var foe=game.living("enemy")[1]
 foe.x=WATCH.x;foe.y=WATCH.y;foe.hp=1
 assert(not game.forecast(jory,foe).has("second_wind"))
 assert(game.combat(jory,foe)[0].hit and jory.acted)
 game.next_player_turn();assert(game.Skills.second_wind_ready(game,jory))
 assert(game.import_code(opening)=="battle")
 game.trials.flags.pair_up=true;game.trials.flags.support_strikes=true
 jory=game.at(Vector2i(17,11));assert(game.move_unit(jory,APPROACH))
 foe=game.at(WATCH)
 var arden=game.at(Vector2i(19,10));arden.x=21;arden.y=11
 var assist=game.forecast(jory,foe)
 assert(assist.has("support") and not assist.has("second_wind"))
 assert(game.Pair.join(game,arden,jory) and not game.forecast(jory,foe).has("second_wind"))
 assert(game.import_code(opening)=="battle")
 jory=game.at(Vector2i(17,11))
 game.trials.flags.second_wind=false;game.trials.flags.skill_assignment=true
 var member=game.roster.filter(func(unit):return unit.id==jory.id)[0]
 assert(game.Skills.toggle(game,member,"second_wind"))
 jory.assigned_skills=member.assigned_skills.duplicate()
 assert(game.Skills.second_wind_ready(game,jory))
 var old=game.save_data("battle").duplicate(true);old.trials.flags.erase("second_wind")
 old.rewind.opening.trials.flags.erase("second_wind")
 assert(game.restore_save(old)=="battle" and not game.trials.flags.second_wind)

func verify_site_completion(game,opening: String):
 assert(game.import_code(opening)=="battle")
 var jory=game.at(Vector2i(17,11));jory.x=LEASES.x;jory.y=LEASES.y
 var guard=game.at(WATCH);guard.x=LEASES.x;guard.y=LEASES.y-1
 assert(game.combat(jory,guard)[0].second_wind and not jory.acted)
 var sites=game.pending_site_scenes().filter(func(scene):return scene.id=="east_lease_roll")
 assert(sites.size()==1 and game.complete_site_scene(sites[0]).intercepted=="East tally detail")
 assert(game.can_act(jory))
