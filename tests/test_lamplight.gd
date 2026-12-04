extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Spell=preload("res://scripts/combat_spell.gd")
const Motion=preload("res://scripts/arden_sword_motion.gd")
const Projectile=preload("res://scripts/combat_projectile.gd")
const Imported=preload("res://scripts/imported_fighter.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
const ARDEN=Vector2i(7,7)
const MILL_WATCH=Vector2i(9,7)
const SEED=70

func _initialize():call_deferred("run")

func prepare(content: Dictionary):
 var game=Rules.new(content)
 assert(Debug.start(game,"mill_lamplight",SEED))
 return game

func check_rules(content: Dictionary):
 var game=prepare(content)
 var arden=game.at(ARDEN)
 var watch=game.at(MILL_WATCH)
 assert(arden.item==Spell.LAMPLIGHT and game.can_attack(arden,watch))
 var far=game.forecast(arden,watch)
 var damage=maxi(1,game.attack_power(arden)-2-game.combat_defense(watch,true)-game.defensive_terrain(watch,MILL_WATCH).cover)
 assert(far.edge_spell==Spell.LAMPLIGHT and far.damage==damage and far.triangle==0 and far.counter and not far.break_on_hit)
 var resistance=watch.resistance
 watch.resistance+=3
 assert(game.forecast(arden,watch).damage==far.damage-3)
 watch.resistance=resistance
 assert(game.move_unit(arden,ARDEN+Vector2i.RIGHT))
 var close=game.forecast(arden,watch)
 assert(not close.has("edge_spell") and close.damage<far.damage and close.triangle==-1 and close.counter)
 assert(close.hit==far.hit-3,"The close sword trades twelve penalty points for fifteen points of weapon disadvantage.")
 assert(game.rewind.use(game) and game.pos(game.at(ARDEN))==ARDEN)
 arden=game.at(ARDEN);watch=game.at(MILL_WATCH)
 game.trials.flags.support_strikes=true
 var lead=game.living("player").filter(func(unit):return unit.id=="lyra")[0]
 var lead_home=game.pos(lead)
 lead.x=8;lead.y=7
 var support=game.SupportStrikes.partner_shot(game,lead,watch)
 assert(support.id==arden.id and support.edge_spell==Spell.LAMPLIGHT and support.damage==far.damage/2)
 lead.x=lead_home.x;lead.y=lead_home.y
 game.trials.flags.support_strikes=false
 var events=game.combat(arden,watch)
 assert(not events.is_empty() and events[0].edge_spell==Spell.LAMPLIGHT)
 assert(events[0].exchange_forecast[arden.id].edge_spell==Spell.LAMPLIGHT)
 assert(game.Wear.remaining(game,arden,game.item_for(arden))==10-events.filter(func(event):return event.actor==arden.id).size())
 var restored=Rules.new(content)
 assert(restored.import_code(game.export_code("battle"))=="battle" and restored.rng.state==game.rng.state)
 assert(restored.at(ARDEN).hp==arden.hp and restored.at(MILL_WATCH).hp==watch.hp)
 print("PASS: the two-tile edge tests resistance, close attacks take sword disadvantage and Pavise, and support fire, durability, phase recall and saves use the same rules")

func verify_playback(app,content: Dictionary,mode: String,skip: bool):
 var game=prepare(content)
 app.game=game;app.make_map();app.show_battle()
 app.preferences.values.combat=mode
 var arden=game.at(ARDEN);var watch=game.at(MILL_WATCH)
 var initial=game.save_data("battle").duplicate(true)
 app.click_tile(ARDEN);app.click_tile(MILL_WATCH)
 assert(app.target==watch and app.forecast_panel.records[0].note.text=="Magic edge · tests RES")
 assert(initial==game.save_data("battle"))
 var expected=Rules.new(content)
 assert(expected.restore_save(initial)=="battle")
 assert(not expected.combat(expected.at(ARDEN),expected.at(MILL_WATCH)).is_empty())
 var seen={"release":false,"projectile":false,"recover":false}
 app.player_attack()
 var saved=Rules.new(content)
 assert(app.busy and saved.load_game(app.save_path)=="battle")
 assert(saved.at(ARDEN).hp==expected.at(ARDEN).hp and saved.at(MILL_WATCH).hp==expected.at(MILL_WATCH).hp)
 while app.busy:
  await process_frame
  if is_instance_valid(app.reward_panel):app.reward_panel.request_continue()
  var parent=app.pieces if mode=="map" else app.stage
  for child in parent.get_children():
   if child is Projectile and child.spell==Spell.LAMPLIGHT:
    assert(child.body.has_node("LamplightEdge") and child.kind=="magic")
    seen.projectile=true
    if skip:app.skip_combat=true
   if mode=="all" and app.stage.visible and child is Imported and child.model.get_meta("company_art","")=="recruit_arden":
    if child.pose_name=="edge_release":
     assert(child.player.assigned_animation==Motion.LAMPLIGHT)
     seen.release=true
    if child.pose_name=="edge_recover":seen.recover=true
 assert(seen.projectile and (mode=="map" or seen.release) and (mode=="map" or skip or seen.recover),str(seen))
 assert(app.world.visible and not app.stage.visible and app.screen=="battle")
 assert(canonical(game.save_data("battle"))==canonical(expected.save_data("battle")))
 print("PASS: the ",mode," exchange releases the visible edge in the correct lane and preserves the committed battle", " on Skip" if skip else "")

func canonical(data: Dictionary) -> Dictionary:
 return JSON.parse_string(JSON.stringify(data))

func run():
 var app=load("res://main.tscn").instantiate();app.settings_path=""
 root.add_child(app);await process_frame
 app.save_path="/private/tmp/poem-lamplight-test-%d.json"%Time.get_ticks_usec()
 app.preferences.values.auto_end=false
 var edition=app.roads_between_campaign()
 check_rules(edition.content)
 await verify_playback(app,edition.content,"all",false)
 await verify_playback(app,edition.content,"all",true)
 await verify_playback(app,edition.content,"map",false)
 await Shutdown.dispose(app)
 quit()
