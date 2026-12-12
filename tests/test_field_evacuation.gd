extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
func _initialize():call_deferred("run")
func run():
 check_folio_evacuation()
 await check_folio_departure()
 var draft=Draft.new();draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty(),draft.playtest_problem())
 var built=draft.compile()
 var exit_lines={"wagon_road":"splashboard","chalk_road":"slate","drovers_cut":"mend the fold"}
 for exit_id in exit_lines:
  var game=Rules.new(built.content);game.chapter=15
  game.trials.flags.evacuation=true;game.death_door=true;game.permadeath=true
  game.deployed=["lyra","recruit_sable","ivo"];game.start_battle()
  var lyra=game.living("player")[0];var sable=game.living("player")[1];var ivo=game.living("player")[2]
  var first=game.Evac.points(game)[0];var gate=game.info().exits.filter(func(g):return g.id==exit_id)[0]
  var last=Vector2i(gate.position[0],gate.position[1]);assert(game.Evac.active(game) and game.mission_tiles().size()==exit_lines.size())
  assert(not game.Evac.depart(game,lyra))
  lyra.x=first.x;lyra.y=first.y;lyra.xp=49
  assert(game.Evac.depart(game,lyra) and lyra not in game.units and game.at(first)==null and game.result().is_empty())
  game.trials.flags.evacuation=false;assert(game.Evac.active(game))
  var save=game.save_data("battle").duplicate(true);var copy=Rules.new(built.content)
  assert(copy.restore_save(save)=="battle" and copy.evacuated.size()==1 and copy.living("player").size()==2)
  var corrupt=save.duplicate(true);corrupt.units[-1].escaped_via="missing";assert(Rules.new(built.content).restore_save(corrupt).is_empty())
  var caster=copy.units.filter(func(u):return u.id==ivo.id)[0];var knight=copy.units.filter(func(u):return u.id==sable.id)[0]
  knight.x=last.x;knight.y=last.y;caster.x=last.x-1;caster.y=last.y;caster.hp=0;copy.DeathDoor.fall(copy,caster)
  assert(copy.Evac.last_patient(copy,knight) and not copy.Evac.depart(copy,knight))
  assert(copy.DeathDoor.rescue(copy,knight,caster))
  copy.next_player_turn();assert(copy.Evac.depart(copy,knight) and copy.evacuated.size()==3 and copy.result()=="victory")
  var resumed=Rules.new(built.content);assert(resumed.restore_save(copy.save_data("battle").duplicate(true))=="battle" and resumed.result()=="victory")
  resumed.finish_chapter();assert(resumed.chapter==16 and resumed.evacuated.is_empty() and resumed.roster[0].xp==49)
  assert(resumed.roster.all(func(member):return not member.get("fallen",false)))
  var line=Draft.Outcomes.lines(built.story,16,"opening",resumed.story_seen)[-1].text
  assert(line.contains(exit_lines[exit_id]))
 var staged=Rules.new(built.content)
 assert(Debug.start(staged,"bent_drovers_cut",Rules.DEFAULT_COMBAT_SEED) and staged.valid_save(staged.save_data("battle")))
 assert(staged.board_size()==Vector2i(35,20) and staged.evacuated.size()==2 and staged.living("player").size()==1)
 assert(staged.Evac.points(staged).has(Vector2i(34,5)))
 var sable=staged.living("player")[0];var ivo=staged.at(Vector2i(5,18))
 assert(staged.DeathDoor.rescue(staged,sable,ivo))
 staged.begin_enemy_phase();staged.next_player_turn()
 assert(staged.move_unit(sable,Vector2i(6,19)) and staged.Evac.depart(staged,sable))
 assert(staged.result()=="victory" and staged.evacuated.size()==4 and staged.Evac.token(15,"drovers_cut") in staged.story_seen)
 var app=load("res://main.tscn").instantiate();app.settings_path="";root.add_child(app);await process_frame
 app.game=staged;app.show_battle_result("victory")
 var labels=app.ui.find_children("*","Label",true,false)
 assert(labels.any(func(label):return "4 evacuated" in label.text))
 assert(labels.any(func(label):return "Ivo" in label.text and "Carried to safety" in label.text))
 await preload("helpers/game_shutdown.gd").dispose(app)
 await check_emergency_withdrawal(built)
 var bad=draft.data.chapters[15].level.exits[0];bad.position=[3,3];assert(not draft.battle_problem(draft.data.chapters[15].level).is_empty())
 print("PASS: three escape routes, last survivor rescue, allegiance and experience after leaving, locked objectives, no repeated departures, saved withdrawals and different next-chapter scenes")
 quit()

func check_emergency_withdrawal(built: Dictionary):
 var game=Rules.new(built.content)
 assert(Debug.start(game,"bent_emergency_evacuation",60417))
 var exit=Vector2i(6,19);var patient_tile=Vector2i(5,18)
 var sable=game.at(exit);var ivo=game.at(patient_tile)
 var report=game.Evac.left_wounded_token(game.chapter)
 game.trials.flags.merge({"convoy":true,"fallen_kit":true},true)
 game.Supply.add(game,ivo,{"id":"vigil_staff"})
 var initial=game.export_code("battle")
 game.trials.flags.emergency_evacuation=false
 assert(not game.Evac.depart(game,sable,true) and game.DeathDoor.downed(ivo))
 game.trials.flags.emergency_evacuation=true
 assert(not game.Evac.depart(game,sable) and report not in game.story_seen)
 var forged=game.save_data("battle",false).duplicate(true)
 forged.story_seen.append(report)
 assert(not game.valid_save(forged))
 assert(game.move_unit(sable,Vector2i(6,18)) and game.DeathDoor.rescue(game,sable,ivo))
 game.begin_enemy_phase();game.next_player_turn()
 assert(game.move_unit(sable,exit) and game.Evac.depart(game,sable) and game.result()=="victory")
 assert(report not in game.story_seen and game.evacuated.size()==4)

 var app=load("res://main.tscn").instantiate();app.settings_path=""
 app.save_path="/private/tmp/poem-emergency-withdrawal-%d.json"%Time.get_ticks_usec()
 root.add_child(app);await process_frame
 var final=""
 for skip in [false,true]:
  assert(game.import_code(initial)=="battle")
  app.game=game;app.make_map(false);app.show_battle()
  app.click_tile(exit,"recruit_sable")
  var before=game.save_data("battle").duplicate(true)
  app.side.get_node("EmergencyEvacuation").pressed.emit()
  var safe=app.ui.find_child("ReturnForWounded",true,false)
  assert(app.screen=="emergency_evacuation" and safe.has_focus())
  assert(app.ui.find_child("Stranded_ivo",true,false).text=="Ivo · Permanently lost")
  assert(app.markers.has_node("StrandedWithdrawalPatients"))
  assert(game.save_data("battle")==before)
  safe.pressed.emit()
  assert(app.screen=="battle" and game.save_data("battle")==before)
  app.side.get_node("EmergencyEvacuation").pressed.emit()
  app.ui.find_child("ConfirmEmergencyWithdrawal",true,false).pressed.emit()
  assert(app.busy and game.result()=="victory" and game.trials.pressure==0)
  var saved=Rules.new(built.content)
  assert(saved.load_game(app.save_path)=="battle" and saved.result()=="victory")
  assert(saved.at(patient_tile)==null and saved.units.any(func(unit):return unit.id=="ivo" and unit.get("left_behind",false)))
  assert(saved.trials.credits==1 and saved.trials.losses.has("ivo") and saved.evacuated.size()==3)
  assert(not saved.rewind.use(saved))
  if skip:
   var tab=InputEventKey.new();tab.keycode=KEY_TAB;tab.pressed=true;app._input(tab)
  while app.busy or app.screen!="result":await process_frame
  var labels=app.ui.find_children("*","Label",true,false)
  assert(labels.any(func(label):return "Ivo" in label.text and "Left behind" in label.text and "permanently lost" in label.text))
  assert(app.ui.find_child("RecoveredFallenKit",true,false)==null)
  if skip:assert(game.export_code("battle")==final)
  else:final=game.export_code("battle")
  assert(saved.finish_chapter() and saved.chapter==16 and saved.valid_save(saved.save_data("camp")))
  assert(saved.convoy.get("stored",[]).is_empty())
  assert(Draft.Outcomes.lines(built.story,16,"opening",saved.story_seen).any(func(line):return line.text.contains("last cart came in empty")))

 assert(game.import_code(initial)=="battle")
 game.permadeath=false;game.trials.flags.sacrifice_cost=true
 sable=game.at(exit);ivo=game.at(patient_tile)
 var patient=game.evacuated.filter(func(unit):return unit.id=="oren")[0]
 game.evacuated.erase(patient);game.units.append(patient);patient.erase("escaped_via")
 patient.hp=0;game.DeathDoor.fall(game,patient);patient.carried_by=sable.id;game.DeathDoor.synchronize(game,sable)
 assert(game.Evac.depart(game,sable,true) and game.valid_save(game.save_data("battle",false)))
 assert(ivo.left_behind and not game.DeathDoor.downed(ivo) and game.trials.credits==0)
 assert(patient in game.evacuated and game.DeathDoor.downed(patient))
 assert(game.finish_chapter())
 var survivor=game.roster.filter(func(unit):return unit.id=="ivo")[0]
 assert(not survivor.fallen and game.trials.deployment_condition(game,survivor,game.chapter).recovering)
 await preload("helpers/game_shutdown.gd").dispose(app)
 print("PASS: the last ally can review or cancel an emergency withdrawal, sacrifice only stranded patients, preserve a passenger, and transfer the loss or recovery before playback")

func check_folio_evacuation():
 var draft=Draft.new();draft.load_last_margin_template()
 assert(draft.playtest_problem().is_empty(),draft.playtest_problem())
 var level=draft.battle_level(0)
 assert(level.map.size()==24 and level.map[0].length()==34)
 var targets=[{"tile":Vector2i(33,5),"kind":"exit"},{"tile":Vector2i(33,19),"kind":"exit"}]
 assert(not draft.route_from_deployment(level,Vector2i(33,5)) and not draft.route_from_deployment(level,Vector2i(33,19)))
 assert(draft.battle_readiness(0).title=="Ready")
 draft.data.settings.engineering=false
 assert(draft.battle_readiness(0).targets==targets)
 draft.data.settings.engineering=true
 var isolated=level.duplicate(true)
 for y in isolated.map.size():draft.paint(isolated,Vector2i(32,y),"#")
 assert(not draft.battle_problem(isolated).is_empty())
 var copy=Draft.new();assert(copy.decode(draft.encode()).is_empty())
 var built=copy.compile()
 var routes=[
  {"start":Vector2i(11,7),"exit":"outer_margin","line":"window to dry",
   "wells":{"upper_well":Vector2i(12,7),"seam_nib":Vector2i(24,10)},
   "steps":[Vector2i(12,7),Vector2i(16,7),Vector2i(20,7),Vector2i(22,9),Vector2i(24,10),Vector2i(28,10),Vector2i(31,10),Vector2i(32,7),Vector2i(33,5)]},
  {"start":Vector2i(11,16),"exit":"knife_slit","line":"fine red thread",
   "wells":{"lower_well":Vector2i(12,16),"knife_nib":Vector2i(24,17)},
   "steps":[Vector2i(12,16),Vector2i(16,16),Vector2i(20,16),Vector2i(24,17),Vector2i(28,17),Vector2i(30,17),Vector2i(33,19)]}]
 for route in routes:
  var game=Rules.new(built.content)
  Draft.prepare_playtest(game,built.settings,0,221804,0);game.start_battle()
  assert(game.Fog.active(game) and game.Evac.active(game) and game.death_door and game.action_saves)
  var scout=game.living("player").filter(func(unit):return unit.id=="sera")[0]
  scout.x=route.start.x;scout.y=route.start.y
  game.living("enemy")[0].hp=0
  assert(game.result().is_empty())
  for step in route.steps:
   assert(game.move_unit(scout,step),"Cannot move from %s to %s"%[game.pos(scout),step])
   var key=route.wells.find_key(step)
   if key!=null:
    var far_bank=step+Vector2i(4,0)
    assert(game.movement_path(scout,far_bank).is_empty())
    var ink=game.Winch.lower(game,scout)
    assert(ink.id==key and game.Winch.water_span(ink).all(func(tile):return game.terrain(tile)=="="))
   game.next_player_turn()
  var resumed=Rules.new(built.content)
  assert(resumed.import_code(game.export_code("battle"))=="battle")
  var last=resumed.living("player").filter(func(unit):return unit.id=="sera")[0]
  var gate=resumed.Evac.gate_at(resumed,last)
  assert(gate.id==route.exit)
  for ally in resumed.living("player"):
   if ally.id!="sera":
    ally.x=33;ally.y=gate.position[1]
    assert(resumed.Evac.depart(resumed,ally))
  assert(resumed.Evac.depart(resumed,last) and resumed.result()=="victory")
  var closing=Draft.Outcomes.lines(built.story,0,"closing",resumed.story_seen)
  assert(closing.size()==2 and closing[-1].text.contains(route.line))
 print("PASS: The Last Margin needs ink engineering on both rivers, reaches both exits through real moves, and saves each route and its closing scene")

func check_folio_departure():
 var draft=Draft.new();draft.load_last_margin_template()
 var built=draft.compile();var game=Rules.new(built.content)
 Draft.prepare_playtest(game,built.settings,0,221804,0);game.start_battle()
 var slit=Vector2i(33,19)
 var scout=game.living("player").filter(func(unit):return unit.id=="sera")[0]
 var warden=game.living("player").filter(func(unit):return unit.id=="ivo")[0]
 for ally in game.living("player"):
  if ally.id not in [scout.id,warden.id]:
   ally.x=slit.x;ally.y=slit.y;assert(game.Evac.depart(game,ally))
 scout.x=slit.x;scout.y=slit.y;warden.x=slit.x-1;warden.y=slit.y
 warden.hp=0;game.DeathDoor.fall(game,warden)
 assert(game.DeathDoor.rescue(game,scout,warden));game.next_player_turn()
 var before=game.export_code("battle")
 var app=load("res://main.tscn").instantiate();app.settings_path=""
 app.save_path="/private/tmp/poem-margin-departure-%d.json"%Time.get_ticks_usec()
 root.add_child(app);await process_frame
 var result=""
 for skip in [false,true]:
  assert(game.import_code(before)=="battle")
  app.game=game;app.make_map();app.show_battle()
  var next=InputEventKey.new();next.keycode=KEY_G;next.pressed=true
  app._input(next);assert(app.cursor_tile==Vector2i(33,5))
  app._input(next);assert(app.cursor_tile==slit and app.terrain_card.place.text=="Exit · Knife slit")
  app.click_tile(slit,scout.id)
  var cut=app.world.get_node("MarginExit_knife_slit")
  var fold=cut.get_node("LeftFold")
  var walker=app.unit_nodes[scout.id];var start=walker.global_position
  app.withdraw_unit()
  assert(app.busy and not walker.tactical_details_visible and game.result()=="victory")
  var saved=Rules.new(built.content)
  assert(saved.load_game(app.save_path)=="battle" and saved.Evac.completed(saved) and saved.evacuated.size()==4)
  if skip:
   var tab=InputEventKey.new();tab.keycode=KEY_TAB;tab.pressed=true;app._input(tab)
  var opened=false;var deadline=Time.get_ticks_msec()+4500
  while app.screen!="result" and Time.get_ticks_msec()<deadline:
   if is_instance_valid(walker) and fold.rotation.z>.45 and walker.global_position.distance_to(start)>.1:opened=true
   await process_frame
  assert(opened!=skip and app.screen=="result" and not app.busy and is_zero_approx(fold.rotation.z))
  if skip:assert(game.export_code("battle")==result)
  else:result=game.export_code("battle")
 await preload("helpers/game_shutdown.gd").dispose(app)
 print("PASS: G cycles folio exits and finishing or skipping the paper-fold departure preserves the same saved rescue and victory")
