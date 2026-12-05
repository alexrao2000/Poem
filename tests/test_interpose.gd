extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Tactics=preload("res://scripts/tactics.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
const SEED=2

func _initialize():call_deferred("run")

func recruit(game,id: String) -> Dictionary:
 return game.units.filter(func(unit):return unit.id==id)[0]

func run():
 var app=load("res://main.tscn").instantiate()
 app.settings_path="";app.save_path="/private/tmp/poem-interpose-test-%d.json"%Time.get_ticks_usec()
 root.add_child(app);await process_frame
 var canon=app.roads_between_campaign()
 var game=Rules.new(canon.content);app.game=game;app.story=canon.story
 assert(Debug.start(game,"mill_interpose",SEED))
 var starting=game.export_code("battle")
 var sable=recruit(game,"recruit_sable")
 var tem=recruit(game,"recruit_tem")
 var rider=game.at(Vector2i(13,13))
 var price=game.FieldGuard.cost(sable)
 assert(price==12 and not game.forecast(rider,tem).first_guard)
 game.trials.flags.interpose=false
 assert(not game.FieldAssists.apply(game,sable,tem,"interpose"))
 game.trials.flags.interpose=true
 var hp=sable.hp
 sable.hp=price
 assert(not game.FieldAssists.apply(game,sable,tem,"interpose"))
 sable.hp=hp
 assert(not game.FieldAssists.apply(game,tem,sable,"interpose"))
 assert(game.FieldAssists.apply(game,sable,tem,"interpose") and sable.acted and not tem.acted)
 assert(sable.hp==hp and game.FieldGuard.ready(game,tem)==sable)
 assert(not game.forecast(rider,tem).first_guard,"Enemy counters during player phase bypass Interpose")
 var armed=game.export_code("battle")
 var restored=Rules.new(canon.content)
 assert(restored.import_code(armed)=="battle")
 var kept=recruit(restored,"recruit_sable")
 var guarded=recruit(restored,"recruit_tem")
 assert(restored.FieldGuard.ready(restored,guarded)==kept)
 guarded.x+=1
 assert(restored.FieldGuard.ready(restored,guarded).is_empty())
 guarded.x-=1
 assert(restored.FieldGuard.ready(restored,guarded)==kept)
 kept.hp=price
 assert(restored.FieldGuard.ready(restored,guarded).is_empty())
 kept.hp=hp
 var invalid=restored.save_data("battle").duplicate(true)
 invalid.units.filter(func(unit):return unit.id==kept.id)[0][game.FieldGuard.ORDER]="enemy_0"
 assert(restored.restore_save(invalid).is_empty())
 assert(restored.import_code(armed)=="battle")
 guarded=recruit(restored,"recruit_tem");guarded.hp=0
 restored.DeathDoor.fall(restored,guarded)
 assert(not recruit(restored,"recruit_sable").has(game.FieldGuard.ORDER))
 assert(restored.import_code(armed)=="battle")
 assert(restored.rewind.use(restored) and not recruit(restored,"recruit_sable").has(game.FieldGuard.ORDER))
 game.begin_enemy_phase()
 var preview=game.forecast(rider,tem)
 assert(preview.first_guard and preview.interpose=={"name":"Sable","cost":12})
 assert(Tactics.new().plan(game,rider).target==tem.id)
 assert(not game.strike(rider,tem,{"damage":99,"hit":0,"crit":50}).hit)
 assert(sable.hp==hp and game.FieldGuard.ready(game,tem)==sable)
 assert(game.import_code(armed)=="battle")
 game.begin_enemy_phase()
 var covered=game.combat(game.at(Vector2i(13,13)),recruit(game,"recruit_tem"))
 assert(covered[0].interpose_cost==12 and covered[0].damage==0 and covered[0].guard_hp==47)
 assert(recruit(game,"recruit_tem").hp==1 and not recruit(game,"recruit_sable").has(game.FieldGuard.ORDER))
 var final_rng=game.rng.state
 assert(game.import_code(starting)=="battle")
 game.begin_enemy_phase()
 var exposed=game.combat(game.at(Vector2i(13,13)),recruit(game,"recruit_tem"))
 assert(exposed[0].damage>0 and game.DeathDoor.downed(recruit(game,"recruit_tem")))
 assert(recruit(game,"recruit_sable").hp==59 and game.rng.state==final_rng)
 assert(game.import_code(armed)=="battle")
 game.begin_enemy_phase();game.next_player_turn()
 assert(not recruit(game,"recruit_sable").has(game.FieldGuard.ORDER))
 for mode in ["map","all"]:
  assert(game.import_code(starting)=="battle")
  app.preferences.values.combat=mode;app.preferences.values.character_models="revised";app.preferences.values.auto_end=false
  app.make_map();app.show_battle()
  app.click_tile(game.pos(recruit(game,"recruit_sable")))
  app.side.find_child("FieldAssists",true,false).pressed.emit()
  var button=app.ui.find_child("Interpose_recruit_tem",true,false)
  assert(button!=null and "12 HP" in button.text);button.pressed.emit()
  assert(game.FieldGuard.ready(game,recruit(game,"recruit_tem")).id=="recruit_sable")
  app.click_tile(game.pos(recruit(game,"recruit_tem")))
  assert(app.markers.has_node("InterposeGuard"))
  app.end_turn()
  var intercepted=false
  while app.busy:
   await process_frame
   if is_instance_valid(app.reward_panel):app.reward_panel.request_continue()
   if mode=="all":intercepted=intercepted or app.stage.has_node("InterposeGuard")
   else:
    var sprite=app.unit_nodes.get("recruit_sable")
    if is_instance_valid(sprite):intercepted=intercepted or is_equal_approx(sprite.hp_ratio,47.0/59.0)
  assert(intercepted and app.world.visible and not app.stage.visible)
  assert(recruit(game,"recruit_tem").hp==1 and recruit(game,"recruit_sable").hp==47)
 await Shutdown.dispose(app)
 print("PASS: Interpose pays 12 HP after a landed strike, keeps Tem at 1 HP in both battle views, preserves saves and expires on the next phase")
 quit()
