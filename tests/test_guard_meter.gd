extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const FieldAssists=preload("res://scripts/field_assists.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
const Director=preload("res://scripts/combat_camera.gd")
const Projectile=preload("res://scripts/combat_projectile.gd")

func _initialize():call_deferred("run")

func by_id(game,id: String) -> Dictionary:
 return game.units.filter(func(unit):return unit.id==id)[0]

func run():
 var game=Rules.new();assert(Debug.start(game,"guard_meter",927))
 var lead=by_id(game,"lyra");var partner=by_id(game,"oren");var foe=by_id(game,"enemy_1")
 assert(game.Pair.guard_progress(game,lead)==2 and not game.Pair.brace(game,lead))
 assert(not game.forecast(foe,lead).first_guard)
 var partial=game.save_data("battle").duplicate(true)
 var exchange=game.combat(lead,foe)
 assert(not exchange.is_empty() and not exchange.any(func(event):return event.has("guard_id")))
 assert(game.Pair.guard_progress(game,lead)==3 and game.Pair.ready_guard(game,lead)==partner)
 assert(not game.strike(foe,lead,{"damage":99,"hit":0,"crit":50}).hit)
 assert(game.Pair.guard_progress(game,lead)==3)
 var full=game.save_data("battle").duplicate(true)
 var copy=Rules.new();assert(copy.restore_save(JSON.parse_string(JSON.stringify(full)))=="battle")
 assert(copy.Pair.ready_guard(copy,by_id(copy,"lyra")).id=="oren")
 game.trials.flags.guard_meter=false
 assert(game.Pair.ready_guard(game,lead)==null and partner.guard_marks==3)
 game.trials.flags.guard_meter=true
 game.begin_enemy_phase();assert(game.Pair.guard_progress(game,lead)==3)
 foe.speed=48;foe.pow=0
 assert(game.forecast(foe,lead).first_guard)
 exchange=game.combat(foe,lead)
 assert(exchange[0].guard_id=="oren" and exchange[0].damage==0 and not exchange[0].crit)
 assert(game.Pair.ready_guard(game,lead)==null and not partner.has("guard_marks"))
 game.next_player_turn();assert(game.Pair.guard_progress(game,lead)==0)
 var invalid=partial.duplicate(true);invalid.units.filter(func(unit):return unit.id=="oren")[0].guard_marks=4
 assert(copy.restore_save(invalid).is_empty())
 invalid=partial.duplicate(true);invalid.units.filter(func(unit):return unit.id=="ivo")[0].guard_marks=2
 assert(copy.restore_save(invalid).is_empty())
 var old=partial.duplicate(true);old.trials.flags.erase("guard_meter");old.units.filter(func(unit):return unit.id=="oren")[0].erase("guard_marks")
 assert(copy.restore_save(old)=="battle" and copy.Pair.brace(copy,by_id(copy,"lyra")))
 for command in ["switch","separate","handoff","fall"]:
  assert(copy.restore_save(partial)=="battle")
  lead=by_id(copy,"lyra");partner=by_id(copy,"oren")
  match command:
   "switch":assert(copy.Pair.switch_lead(copy,lead))
   "separate":assert(copy.DeathDoor.drop(copy,lead,copy.DeathDoor.drop_positions(copy,lead)[0]))
   "handoff":
    var recipient=by_id(copy,"ivo");recipient.x=9;recipient.y=4
    by_id(copy,"enemy_1").y=5
    assert(FieldAssists.apply(copy,lead,recipient,"give_passenger") and partner.carried_by=="ivo")
   "fall":
    lead.hp=0;copy.DeathDoor.fall(copy,lead)
  assert(not partner.has("guard_marks"),"A %s clears the old formation’s marks"%command)
 await verify_controls()
 print("PASS: guard marks charge once per exchange, survive saves and phases, block the next landed hit with no immediate refill, and clear on formation changes; manual brace and old saves still work")
 await verify_interception()
 quit()

func verify_controls():
 var app=load("res://main.tscn").instantiate()
 app.settings_path="";app.save_path="/private/tmp/poem-guard-meter-%d.json"%Time.get_ticks_usec()
 root.add_child(app);await process_frame
 assert(Debug.start(app.game,"guard_meter",927))
 app.make_map();app.show_battle()
 app.click_tile(app.game.pos(by_id(app.game,"lyra")),"lyra")
 await process_frame;await process_frame
 var marks=app.side.find_child("PartnerGuardMarks",true,false)
 assert(marks.text.ends_with("2/3") and marks.get_line_count()==1)
 assert(app.side.find_child("PartnerGuardPips",true,false).value==2 and app.side.find_child("BraceTogether",true,false)==null)
 app.game.trials.flags.guard_meter=false;app.update_side()
 assert(app.side.find_child("PartnerGuardMarks",true,false)==null and app.side.find_child("BraceTogether",true,false)!=null)
 await Shutdown.dispose(app)

func verify_interception():
 var viewport=SubViewport.new();viewport.size=Vector2i(1440,900);root.add_child(viewport)
 var app=load("res://main.tscn").instantiate();app.settings_path="";app.save_path=""
 viewport.add_child(app);await process_frame
 app.preferences.values.combat="all";app.preferences.values.character_models="revised"
 var compiled=app.roads_between_campaign()
 var chapter=compiled.content.chapters.find_custom(func(level):return level.place=="Mill Gate")
 assert(chapter>=0)
 for variation in ["counter","arrow","skip"]:
  viewport.size=Vector2i(1024,640) if variation=="arrow" else Vector2i(1440,900)
  var game=Rules.new(compiled.content)
  app.CampaignDraftModel.prepare_playtest(game,compiled.settings,chapter,927,0)
  game.deployed.assign(["lyra","recruit_sable"])
  game.trials.flags.pair_up=true;game.trials.flags.partner_guard=true;game.trials.flags.guard_meter=true
  game.start_battle()
  var lead=by_id(game,"lyra");var sable=by_id(game,"recruit_sable")
  var foe=game.living("enemy").filter(func(unit):return unit.name=="Mill watch")[0]
  lead.x=10;lead.y=7;sable.x=10;sable.y=8
  foe.x=8 if variation=="arrow" else 9;foe.y=7
  foe.hp=80;foe.max_hp=80;foe.speed=lead.speed
  assert(game.Pair.join(game,sable,lead));sable.guard_marks=3
  if variation=="arrow":
   foe.weapon="bow";foe.item="scout_bow";foe.reach=2
   game.begin_enemy_phase()
  var hp={lead.id:lead.hp,foe.id:foe.hp}
  var attacker=foe if variation=="arrow" else lead
  var defender=lead if variation=="arrow" else foe
  var events=game.combat(attacker,defender)
  assert(events.any(func(event):return event.get("guard_id","")==sable.id and event.target==lead.id and event.damage==0))
  assert(lead.hp==hp[lead.id] and not sable.has("guard_marks"))
  app.game=game;app.make_map();app.show_battle();app.busy=true
  var saved=game.save_data("battle").duplicate(true)
  var previous_camera=app.camera.transform
  var reached={"start":Vector3.INF,"land":Vector3.INF,"contact":false,"exit":false,"skip":false,"flight":false}
  var inspect=func():
   var guard=app.stage.get_node_or_null("PartnerGuard")
   if guard==null or not app.stage.visible:return
   var director=app.stage.get_children().filter(func(node):return node is Director)[0]
   assert(director.guard_active and guard in director.subjects)
   if reached.start==Vector3.INF:reached.start=guard.position
   if variation=="skip" and guard.pose_name=="advance" and reached.start.distance_to(guard.position)>.22 and not reached.skip:
    app.ui.get_node("CombatPlayback").request_skip();reached.skip=true
   if guard.pose_name=="guard":
    reached.land=guard.position
    var contact=app.stage.get_children().filter(func(node):return node.name.begins_with("CombatImpact") and node.guard!=null and node.amount.text=="GUARD")
    if not contact.is_empty():
     var shield=guard.socket_node("guard")
     assert(shield!=null and str(shield.get_path()).ends_with("/KnightShield/Plate/Guard") and shield.is_visible_in_tree())
     assert(shield.global_position.distance_to(contact[0].global_position)<.008)
     assert(guard.socket_position("impact").distance_to(shield.global_position)>.12)
     if variation=="counter" and not reached.contact:
      assert(director.subjects[1].socket_position("trail_tip").distance_to(shield.global_position)<.008)
     var safe=Rect2(Vector2(15,55),Vector2(viewport.size)-Vector2(30,205))
     for subject in director.subjects:assert(safe.has_point(app.camera.unproject_position(subject.socket_position("gaze"))))
     reached.contact=true
    for node in app.stage.get_children():
     if node is Projectile:
      assert(node.destination.distance_to(guard.socket_position("guard"))<.008)
      reached.flight=true
   elif reached.contact and guard.pose_name=="advance" and reached.land.distance_to(guard.position)>.20:reached.exit=true
  process_frame.connect(inspect)
  await app.cinematic(attacker,defender,events,hp)
  process_frame.disconnect(inspect)
  if variation=="skip":assert(reached.skip and not reached.contact)
  else:
   assert(reached.start.distance_to(reached.land)>1.6 and reached.contact and reached.exit)
   assert(reached.flight==(variation=="arrow"))
  assert(app.stage.get_node_or_null("PartnerGuard")==null and app.world.visible and not app.stage.visible)
  assert(app.camera.transform.is_equal_approx(previous_camera) and game.save_data("battle")==saved)
  app.busy=false
 await Shutdown.dispose(app);viewport.queue_free();await process_frame
 print("PASS: Sable steps into melee and ranged guard shots, takes contact at the shield, steps back out, and skips without changing the battle")
