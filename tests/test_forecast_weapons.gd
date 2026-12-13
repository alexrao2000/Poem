extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Shutdown=preload("helpers/game_shutdown.gd")

func _initialize():call_deferred("run")

func press_key(app,code: int,echo=false):
 var event=InputEventKey.new();event.keycode=code;event.pressed=true;event.echo=echo
 app._input(event)

func run():
 var viewport=SubViewport.new();viewport.size=Vector2i(1440,900);viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED
 root.add_child(viewport)
 var app=load("res://main.tscn").instantiate()
 app.settings_path="";app.save_path="/private/tmp/poem-forecast-weapons-%d.json"%Time.get_ticks_usec()
 viewport.add_child(app);await process_frame
 var game=app.game
 game.chapter=4;game.action_saves=true
 for flag in ["convoy","durability","consecutive"]:game.trials.flags[flag]=true
 var oren=game.roster.filter(func(unit):return unit.id=="oren")[0]
 for item in ["light_lance","javelin","pike"]:assert(game.Supply.withdraw(game,oren,-1,{"id":item}))
 game.start_battle()
 var a=game.living("player").filter(func(unit):return unit.id=="oren")[0]
 var b=game.living("enemy")[0]
 a.x=4;a.y=4;b.x=5;b.y=4
 a.weapon_uses={"pike":0,"light_lance":3}
 var rng_state=game.rng.state
 var launch=game.save_data("battle").duplicate(true)
 assert(game.Supply.forecast_weapons(game,a,b)==["iron_lance","light_lance","javelin"])
 assert(game.save_data("battle")==launch)
 app.make_map();app.show_battle();app.click_tile(game.pos(a));app.click_tile(game.pos(b))
 for size in [Vector2i(720,640),Vector2i(1440,900)]:
  viewport.size=size;await process_frame;await process_frame
  var button=app.side.find_child("CycleAttackWeapon",true,false)
  assert(button!=null and Rect2(Vector2.ZERO,Vector2(size)).encloses(button.get_global_rect()))
  assert(app.forecast_panel.records[0].weapon.text=="Company lance")
 var change=app.side.find_child("CycleAttackWeapon",true,false)
 change.pressed.emit()
 assert(a.item=="light_lance" and app.target==b and not a.acted and a.weapon_uses.light_lance==3)
 assert(app.forecast_panel.records[0].weapon.text=="Willow lance" and game.forecast(a,b).opening_hits==2)
 var order=app.forecast_panel.find_child("StrikeOrder",true,false)
 assert(order!=null and not order.arrows.is_empty())
 var symbols=order.arrows[0].get_theme_font("font")
 for symbol in ["→","←","↑","↓","−","×","◆","✓"]:
  assert(symbols.has_char(symbol.unicode_at(0)),"Packaged font must draw "+symbol)
 var loaded=Rules.new();assert(loaded.load_game(app.save_path)=="battle")
 assert(loaded.at(Vector2i(4,4)).item=="light_lance" and loaded.rng.state==rng_state)
 press_key(app,KEY_X,true);assert(a.item=="light_lance")
 press_key(app,KEY_X);assert(a.item=="javelin" and app.target==b)
 press_key(app,KEY_Y);assert(a.item=="light_lance" and game.rng.state==rng_state)
 game.trials.flags.proficiency=true
 assert(game.Supply.forecast_weapons(game,a,b)==["iron_lance","light_lance"])
 game.trials.flags.proficiency=false
 assert(game.ready_equipment(a,"javelin"))
 b.x+=1;app.update_side()
 assert(game.Supply.forecast_weapons(game,a,b)==["javelin"] and app.side.find_child("CycleAttackWeapon",true,false)==null)
 press_key(app,KEY_X);assert(a.item=="javelin" and not a.acted)
 game.trials.flags.convoy=false;b.x-=1;app.update_side()
 assert(app.side.find_child("CycleAttackWeapon",true,false)==null and game.Supply.forecast_weapons(game,a,b).is_empty())
 await verify_final_uses(app,viewport,a,b)
 await Shutdown.dispose(app);viewport.free()
 print("PASS: forecast weapon cycling filters range, rank and wear, supports pointer and both shortcuts, preserves the target, and commits equipment without spending its attack")
 quit()

func verify_final_uses(app,viewport: SubViewport,a: Dictionary,b: Dictionary):
 var game=app.game
 a.item="light_lance";a.weapon_uses.light_lance=2;game.normalize_equipment(a)
 b.job="Corsair";b.weapon="axe";b.item="war_hammer";b.weapon_uses={"war_hammer":1};game.normalize_equipment(b)
 var snapshot=game.save_data("battle").duplicate(true)
 app.update_side()
 for size in [Vector2i(720,640),Vector2i(1440,900)]:
  viewport.size=size
  await process_frame;await process_frame
  assert(app.forecast_panel.last_use_steps==[2,3])
  var warning=app.side.find_child("LastWeaponUseForecast",true,false)
  assert(warning.text.contains("#2, #3") and Rect2(Vector2.ZERO,Vector2(size)).encloses(warning.get_global_rect()))
  var confirm=app.side.find_children("*","Button",true,false).filter(func(button):return button.text=="Confirm attack")[0]
  assert(Rect2(Vector2.ZERO,Vector2(size)).encloses(confirm.get_global_rect()))
 assert(game.save_data("battle")==snapshot)
 var helper=game.living("player").filter(func(unit):return unit.id=="lyra")[0]
 helper.x=4;helper.y=5;helper.item="tempered_sword"
 helper.weapon_uses={"tempered_sword":1}
 game.normalize_equipment(helper)
 game.trials.flags.support_strikes=true;app.update_side()
 assert(game.forecast(a,b).support.id==helper.id)
 assert(app.forecast_panel.last_use_steps==[2,3,4])
 game.trials.flags.durability=false;app.update_side()
 assert(app.forecast_panel.last_use_steps.is_empty() and app.side.find_child("LastWeaponUseForecast",true,false)==null)
 print("PASS: forecast flags final weapon uses during two opening strikes, an assist and a counter without spending them")
