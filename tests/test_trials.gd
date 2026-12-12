extends SceneTree
# Cross-section failures retain the consequence ledger while rewinding campaign
# progress. Trials are independently selectable and old saves remain permissive.
const Rules=preload("res://scripts/rules.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
func _initialize():call_deferred("run")
func fall(game,id: String):
 var unit=game.units.filter(func(u):return u.id==id)[0]
 unit.hp=0;unit.erase("downed");unit.erase("bleed_turns");game.commit_casualties()
func victory(game):
 for enemy in game.living("enemy"):enemy.hp=0
 game.enemy_waves.clear()
 if game.info().objective=="survive":game.turn=int(game.info().turn_limit)+1
 if game.info().objective=="seize":game.units[0].x=game.objective_position().x;game.units[0].y=game.objective_position().y
 assert(game.result()=="victory");game.finish_chapter()
func legacy_fixture(chapter: int):
 var game=Rules.new();game.new_campaign(true);game.chapter=chapter;game.action_saves=true;game.trials.flags.death_legacies=true;game.start_battle()
 for id in ["oren","sera","ivo"]:fall(game,id)
 return game
func legacy_stock():
 var catalog=Rules.new()
 for stock in catalog.trials.LEGACY_STOCK:
  var item=catalog.equipment.filter(func(entry):return entry.id==stock.id)[0]
  for chapter in [int(item.unlock)-1,int(item.unlock),11]:
   var game=legacy_fixture(chapter);var before=game.save_data("battle").duplicate(true)
   var early=chapter<int(item.unlock)
   assert(game.trials.can_buy(game,stock.id)==early and game.save_data("battle")==before,"Purchase availability is read-only")
   assert(game.trials.buy(game,stock.id)==early)
   if early:
    assert(game.trials.credits==3-stock.cost and game.trials.purchases==[stock.id] and not game.trials.can_buy(game,stock.id))
    var saved=Rules.new();assert(saved.import_code(game.export_code("battle"))=="battle" and saved.trials.purchases==[stock.id])
   else:
    assert(game.save_data("battle")==before,"A redundant purchase changes no credit, event, inventory or RNG")
    # Older builds allowed this transaction. Keep those existing records valid.
    before.trials.purchases.append(stock.id);before.trials.credits-=stock.cost
    var saved=Rules.new();assert(saved.restore_save(before)=="battle" and stock.id in saved.trials.purchases)
 assert(not catalog.trials.can_buy(catalog,"unknown"))

func legacy_stock_ui(app):
 var original=app.game.save_data("battle").duplicate(true);var disk=FileAccess.get_file_as_string(app.save_path)
 var fixture=legacy_fixture(11);assert(app.game.restore_save(fixture.save_data("battle"))=="battle")
 app.show_campaign_trials();await inspect(app)
 var before=app.game.save_data("battle").duplicate(true)
 for stock in app.game.trials.LEGACY_STOCK:
  var control=app.ui.find_child("LegacyStock_"+stock.id,true,false)
  assert(control.disabled and control.text.begins_with("Available in arsenal · ") and not control.text.contains("credit"))
  control.pressed.emit()
 assert(app.game.save_data("battle")==before and FileAccess.get_file_as_string(app.save_path)==disk,"Disabled shop callbacks cannot consume credits or write a checkpoint")
 fixture=legacy_fixture(0);assert(fixture.trials.buy(fixture,"war_hammer"))
 assert(app.game.restore_save(fixture.save_data("battle"))=="battle")
 app.show_campaign_trials();await inspect(app)
 var bow=app.ui.find_child("LegacyStock_longbow",true,false)
 assert(bow.disabled and bow.text=="Watchtower bow · Legacy credits 1/3")
 var sword=app.ui.find_child("LegacyStock_tempered_sword",true,false)
 assert(not sword.disabled and sword.text=="Secure · Tempered sword · 1 credit")
 assert(FileAccess.get_file_as_string(app.save_path)==disk)
 assert(app.game.restore_save(original)=="battle");app.show_campaign_trials()
func rules():
 for chapter in [2,5,11]:
  for permanent in [false,true]:
   for initial_pressure in [0,9,10]:
    var g=Rules.new();g.new_campaign(permanent);g.chapter=chapter;g.trials.flags.section_restarts=true;g.trials.flags.reset_pressure=true;g.trials.flags.hard_campaign=true;g.trials.pressure=initial_pressure;g.start_battle()
    var before=g.save_data("battle").duplicate(true);var preview=g.trials.restart_preview(g)
    assert(g.save_data("battle")==before,"Viewing retreat consequences cannot save a checkpoint, roll RNG or increase pressure")
    assert(preview.chapter==(int(chapter/4)*4 if permanent else chapter) and preview.pressure==mini(10,initial_pressure+1))
    assert(g.trials.restart(g) and g.chapter==preview.chapter and g.trials.pressure==preview.pressure,"The actual retreat uses the previewed chapter and capped pressure")
    assert(g.trials.enemy_modifiers(g.chapter)==preview.enemies,"Retreat preview includes hard bonuses from the destination chapter")
 for chapter in range(12):
  var unmodified=Rules.new();unmodified.chapter=chapter
  unmodified.info().enemies.append_array(unmodified.info().get("hard_enemies",[]).duplicate(true))
  unmodified.start_battle()
  for pressure in [0,1,2,10]:
   var prepared=Rules.new();prepared.chapter=chapter;prepared.trials.pressure=pressure
   prepared.trials.flags.hard_campaign=true;prepared.trials.flags.reset_pressure=true;prepared.start_battle()
   var modifiers=prepared.trials.enemy_modifiers(chapter)
   assert(modifiers.max_hp==6+chapter+pressure*2 and modifiers.pow==2+int(chapter/2)+pressure)
   assert(modifiers.speed==1+int(chapter/4) and modifiers.defense==int(chapter/3))
   assert(modifiers.held_tonics==maxi(0,2-pressure) and modifiers.raider_moves==pressure and modifiers.raiders_advance==(pressure>0))
   var occupied=[]
   for unit in prepared.units:
    assert(prepared.pos(unit) not in occupied,"Reset advances cannot overlap deployed units")
    occupied.append(prepared.pos(unit))
    if unit.team!="enemy":continue
    var original_unit=unmodified.units.filter(func(other):return other.id==unit.id)[0]
    for key in ["max_hp","pow","speed","defense"]:assert(unit[key]==mini(prepared.STAT_CAPS[key],original_unit[key]+modifiers[key]),"Preparation preview matches actual enemy stats")
    assert(unit.held_tonics==modifiers.held_tonics)
   assert(prepared.valid_save(prepared.save_data("battle")),"Every pressure/chapter preparation remains loadable")
 for permanent in [false,true]:
  var attempt=Rules.new();attempt.new_campaign(permanent);attempt.trials.flags.reset_pressure=true;attempt.start_battle()
  var rng=attempt.rng.state
  fall(attempt,"lyra");assert(attempt.result()=="defeat" and attempt.retry_battle())
  attempt.start_battle()
  var first=attempt.living("enemy").filter(func(enemy):return enemy.id=="enemy_2")[0]
  assert(attempt.trials.pressure==1 and attempt.pos(first)==Vector2i(7,4) and first.held_tonics==1)
  var preview=attempt.trials.restart_preview(attempt)
  assert(preview.pressure==2 and preview.enemies.raider_moves==2 and preview.enemies.held_tonics==0)
  assert(attempt.trials.restart(attempt));attempt.start_battle()
  var second=attempt.living("enemy").filter(func(enemy):return enemy.id=="enemy_2")[0]
  assert(attempt.trials.pressure==2 and attempt.pos(second)==Vector2i(3,4),"The second retry gives the archer another legal move")
  assert(second.held_tonics==0 and second.hp==first.hp+2 and second.pow==first.pow+1)
  assert(not second.acted and not second.moved and not second.has("move_origin"))
  assert(attempt.turn==1 and attempt.phase=="player" and attempt.rng.state==rng,"Preparations spend no combat action or roll")
 var g=Rules.new();g.new_campaign(true);g.action_saves=true
 for key in ["section_restarts","reset_pressure","hard_campaign","death_legacies","sacrifice_cost"]:
  g.trials.flags[key]=true
 g.start_battle();var base=Rules.new();base.start_battle()
 assert(g.living("enemy")[0].max_hp==base.living("enemy")[0].max_hp+6 and g.living("enemy")[0].pow==base.living("enemy")[0].pow+2)
 var hp=g.roster[0].max_hp
 fall(g,"oren");assert(g.trials.credits==1 and g.trials.losses.size()==1 and "faye" in g.available().map(func(u):return u.id),"Death unlocks a legacy credit and an early volunteer")
 g.commit_casualties();assert(g.trials.credits==1,"A death grants its event only once")
 assert(g.trials.buy(g,"tempered_sword") and not g.trials.buy(g,"tempered_sword") and g.equip(g.roster[0],"tempered_sword"),"Legacy purchase spends one credit and unlocks equipment early")
 victory(g);g.start_battle();victory(g);g.start_battle()
 assert(g.chapter==2);g.units[0].xp=90;fall(g,"lyra")
 assert(g.result()=="defeat" and g.retry_battle() and g.chapter==0 and g.trials.pressure==1)
 assert(g.roster[0].xp==0 and g.roster[0].max_hp==hp and g.roster[1].fallen,"Section restart rewinds growth, preserves casualties and revives only the lord")
 assert(g.trials.credits==0 and "tempered_sword" in g.trials.purchases and "faye" in g.trials.volunteers,"Purchases and volunteers survive section restart")
 var copied=Rules.new();assert(copied.import_code(g.export_code("camp"))=="camp" and copied.trials.pressure==1)
 g.start_battle();assert(g.living("enemy")[0].held_tonics==1 and g.living("enemy")[0].pow==base.living("enemy")[0].pow+3)
 var raiders=g.units.filter(func(u):return u.get("raider",false));assert(not raiders.is_empty())
 assert(raiders.any(func(u):return g.pos(u)!=base.pos(base.units.filter(func(original):return original.id==u.id)[0])),"Raider reset advance changes position before the new attempt")
 for index in range(4):victory(g);g.start_battle()
 assert(g.chapter==4 and g.trials.checkpoint.chapter==4 and "vela" in g.trials.volunteers and "dax" in g.trials.volunteers,"Section break delivers replacement recruits and a new checkpoint")
 victory(g);g.start_battle();fall(g,"faye");fall(g,"lyra");assert(g.retry_battle() and g.chapter==4)
 assert(g.roster.filter(func(u):return u.id=="faye")[0].fallen)
 var payload=g.export_code("camp");assert(copied.import_code(payload)=="camp","Losses later than the rewound chapter remain valid")
 g.trials.flags.section_restarts=false
 assert(copied.import_code(g.export_code("camp"))=="camp","Turning section restarts off does not invalidate recorded later losses")
 var casual=Rules.new();casual.trials.flags.reset_pressure=true;casual.trials.flags.sacrifice_cost=true;casual.start_battle()
 var original_pow=casual.attack_power(casual.units[0]);fall(casual,"oren")
 assert(casual.attack_power(casual.units[0])==original_pow+2,"A sacrifice creates a bounded attack opening")
 victory(casual);casual.start_battle();var returning=casual.units.filter(func(u):return u.id=="oren")[0]
 assert(returning.hp==returning.max_hp-4 and returning.potions==1 and not casual.roster[1].fallen)
 fall(casual,"lyra");assert(casual.result()=="defeat" and casual.retry_battle() and casual.trials.pressure==1,"Lord defeat applies reset pressure with permadeath off")
 var valid=copied.save_data("camp").duplicate(true)
 for key in ["pressure","credits"]:
  var invalid=valid.duplicate(true);invalid.trials[key]=-1;assert(not copied.valid_save(invalid))
 var invalid=valid.duplicate(true);invalid.trials.checkpoint.trials={};assert(not copied.valid_save(invalid),"Nested section checkpoints cannot be imported")
 invalid=valid.duplicate(true);invalid.trials.volunteers.append("unknown");assert(not copied.valid_save(invalid))
 invalid=valid.duplicate(true);invalid.trials.flags.hard_campaign="yes";assert(not copied.valid_save(invalid))
 invalid=valid.duplicate(true);invalid.trials.credits+=1;assert(not copied.valid_save(invalid),"Credits must match recorded losses and purchases")
 invalid=valid.duplicate(true);invalid.trials.losses[invalid.trials.losses.keys()[0]]=copied.content.chapters.size()
 assert(not copied.valid_save(invalid),"A recorded loss must belong to an existing chapter")
 invalid=valid.duplicate(true);invalid.trials.injuries.oren=copied.content.chapters.size()
 assert(copied.valid_save(invalid),"Recovery through the chapter after the finale remains a valid terminal record")
 casual.start_battle();var enemy=casual.living("enemy")[0];enemy.hp=1;casual.phase="enemy"
 var planner=preload("res://scripts/tactics.gd").new();var plan=planner.plan(casual,enemy)
 assert(plan.action=="tonic");planner.apply_plan(casual,enemy,plan)
 assert(enemy.hp==13 and enemy.held_tonics==0 and enemy.acted,"Enemies actually spend remaining held tonics after reset preparation")
 for key in ["held_tonics","reset_supplies_spent","resolve_until","raider","recovering"]:
  var malformed=casual.save_data("battle").duplicate(true);malformed.units[0][key]="bad";assert(not casual.valid_save(malformed))
func verify_authored_section_lengths():
 var original=Rules.new()
 assert(original.trials.section_starts==PackedInt32Array([0,4,8]),"The shipped campaign has the original three rally points")
 var campaign=Rules.new()
 campaign.new_campaign(true)
 campaign.action_saves=true
 var starts=[0,3,7]
 campaign.trials.configure_section_starts(starts,campaign.content.chapters.size())
 for id in ["relief_3","memorial_3","retreat_3"]:
  campaign.trials.scenes[id]=[{"speaker":"lyra","text":"The company regroups."}]
 campaign.trials.flags.section_restarts=true
 campaign.trials.flags.reset_pressure=true
 campaign.trials.flags.death_legacies=true
 campaign.chapter=2
 campaign.start_battle()
 victory(campaign)
 assert(campaign.chapter==3 and "relief_3" in campaign.trials.earned_scenes)
 assert(campaign.trials.section_end(2,12)==2 and campaign.trials.section_end(3,12)==6 and campaign.trials.section_end(11,12)==11)
 campaign.start_battle()
 assert(campaign.trials.checkpoint.chapter==3)
 campaign.chapter=5
 campaign.start_battle()
 fall(campaign,"oren")
 fall(campaign,"lyra")
 assert(campaign.result()=="defeat" and campaign.trials.restart_preview(campaign).chapter==3)
 assert(campaign.retry_battle() and campaign.chapter==3 and campaign.trials.pressure==1)
 assert("oren" in campaign.lost_ids() and campaign.trials.credits==1)
 assert("memorial_3" in campaign.trials.earned_scenes and "retreat_3" in campaign.trials.earned_scenes)
 assert(campaign.trials.scene_lines(campaign,"memorial_3").any(func(line):return "Oren" in line.text))
 assert(campaign.trials.events.any(func(line):return "start of section 2" in line))
 var copied=Rules.new()
 copied.trials.configure_section_starts(starts,copied.content.chapters.size())
 copied.trials.scenes=campaign.trials.scenes.duplicate(true)
 assert(copied.import_code(campaign.export_code("camp"))=="camp")
 assert(JSON.parse_string(JSON.stringify(copied.save_data("camp")))==JSON.parse_string(JSON.stringify(campaign.save_data("camp"))))
 var invalid=campaign.save_data("camp").duplicate(true);invalid.trials.checkpoint.chapter=4
 assert(not copied.valid_save(invalid),"Only authored rally chapters can be restored as section checkpoints")
 print("PASS: uneven campaign sections drive actual relief, a lord retry, memorials and exact saved rally points")

func inspect(app):
 for dimensions in [Vector2(1024,640),Vector2(1280,720),Vector2(1440,900)]:
  app.ui.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT);app.ui.size=dimensions
  await process_frame;await process_frame
  for node in app.ui.find_children("*","Control",true,false):
   if not node.is_visible_in_tree():continue
   var parent=node.get_parent();var clipped=false
   while parent!=app.ui:
    if parent is ScrollContainer:clipped=true;break
    parent=parent.get_parent()
   if not clipped:assert(Rect2(Vector2.ZERO,dimensions).grow(1).encloses(node.get_global_rect()),"Experiment controls fit: "+app.screen)

func verify_council_preparation(app):
 for dimensions in [Vector2(1024,640),Vector2(1440,900)]:
  for sample in [
   [false,false,false,false,0,[]],
   [false,false,false,true,0,[]],
   [false,true,false,false,0,[]],
   [true,true,false,false,0,["Section 2 · Rally point Chapter 05"]],
   [false,true,true,true,0,["Enemy pressure 0 / 10 · 2 held tonics per enemy"]],
   [false,false,true,true,1,["Enemy pressure 1 / 10 · 1 held tonic per enemy","Raiders get up to 1 move before deployment."]],
   [true,true,true,true,10,["Section 2 · Rally point Chapter 05","Enemy pressure 10 / 10 · 0 held tonics per enemy","Raiders get up to 10 moves before deployment."]],
   [false,false,false,true,3,[]],
   ]:
   app.game.new_campaign(sample[0]);app.game.chapter=5;app.game.story_seen=["opening_5"]
   app.game.trials.flags.section_restarts=sample[1];app.game.trials.flags.reset_pressure=sample[2]
   app.game.trials.flags.hard_campaign=sample[3];app.game.trials.pressure=sample[4]
   var campaign=app.game.save_data("camp").duplicate(true)
   app.show_camp()
   app.ui.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT);app.ui.size=dimensions
   await process_frame;await process_frame
   var panel=app.ui.find_child("CampaignPreparation",true,false)
   var expected=sample[5]
   if expected.is_empty():assert(panel==null,"Inactive rules have no preparation line")
   else:
    assert(panel!=null and panel.visible and panel.get_child_count()==expected.size())
    var scroll=panel.get_parent().get_parent() as ScrollContainer
    scroll.ensure_control_visible(panel);await process_frame
    assert(scroll.get_global_rect().grow(1).encloses(panel.get_global_rect()),
     "The preparation panel can scroll fully into view")
    for index in expected.size():
     var line: Label=panel.get_child(index)
     assert(line.text==expected[index] and line.focus_mode==Control.FOCUS_NONE)
     assert(line.get_visible_line_count()==line.get_line_count())
     assert(line.get_rect().end.x<=panel.size.x+.1 and line.get_rect().end.y<=panel.size.y+.1,
      "Wrapped preparation lines fit the council column")
   var action=app.ui.find_children("*","Button",true,false).filter(func(node):return node.text=="Campaign experiments & legacy supplies")
   assert(action.size()==(1 if app.game.trials.flags.values().has(true) else 0))
   assert(app.screen=="camp" and app.game.save_data("camp")==campaign,"Reading preparation leaves campaign state intact")
 print("PASS: 16 actual war council layouts distinguish active rally points, prepared enemy supplies and inactive campaign rules")

func verify_trial_ledger(app):
 var cases=[
  {"expected":[]},
  {"flags":["reset_pressure"],"expected":["Enemy pressure 0 / 10 · 2 held tonics per enemy"]},
  {"flags":["hard_campaign"],"expected":["Enemy bonuses for the next deployment · +11 HP, +4 attack, +2 speed, +1 defense"]},
  {"flags":["section_restarts"],"permadeath":true,"expected":["Section 2 · Rally point Chapter 05"]},
  {"flags":["section_restarts"],"pressure":7,"expected":[]},
  {"flags":["reset_pressure","hard_campaign"],"pressure":1,"expected":[
   "Enemy pressure 1 / 10 · 1 held tonic per enemy","Raiders get up to 1 move before deployment.",
   "Enemy bonuses for the next deployment · +13 HP, +5 attack, +2 speed, +1 defense",
  ]},
  {"flags":["death_legacies"],"permadeath":true,"stock":true,"expected":[]},
  {"credits":2,"expected":[]},
  {"flags":["reset_pressure","hard_campaign","section_restarts","death_legacies"],"permadeath":true,
   "pressure":2,"credits":1,"completed":true,"expected":[]},
 ]
 for dimensions in [Vector2(1024,640),Vector2(1440,900)]:
  for sample in cases:
   app.game.new_campaign(sample.get("permadeath",false));app.game.chapter=5
   for flag in sample.get("flags",[]):app.game.trials.flags[flag]=true
   app.game.trials.pressure=sample.get("pressure",0);app.game.trials.credits=sample.get("credits",0)
   app.game.completed=sample.get("completed",false)
   app.game.story_seen=["opening_5"]
   if app.game.completed:
    app.game.trials.earned_scenes=["relief_4"];app.game.trials.read_scenes=["relief_4"]
    app.game.trials.events=["The abbey kept the company record."]
   var campaign=app.game.save_data("camp").duplicate(true)
   if not app.game.completed and app.game.trials.credits>0:
    app.show_camp()
    var open=app.ui.find_children("*","Button",true,false).filter(func(button):return button.text=="Campaign experiments & legacy supplies")
    assert(open.size()==1,"Disabling experiments retains access to past gains from the war council")
    open[0].pressed.emit()
   else:app.show_campaign_trials()
   app.ui.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT);app.ui.size=dimensions
   await process_frame;await process_frame
   var title=app.ui.find_child("CampaignTrialsTitle",true,false)
   assert(title.text==("Company memories" if app.game.completed else "Campaign experiments"))
   var summary=app.ui.find_child("TrialPreparation",true,false)
   if sample.expected.is_empty():assert(summary==null)
   else:
    assert(summary!=null and summary.get_child_count()==sample.expected.size())
    var scroll=summary.get_parent().get_parent() as ScrollContainer
    scroll.ensure_control_visible(summary);await process_frame
    assert(scroll.get_global_rect().grow(1).encloses(summary.get_global_rect()))
    for index in sample.expected.size():
     var line: Label=summary.get_child(index)
     assert(line.text==sample.expected[index] and line.focus_mode==Control.FOCUS_NONE and line.get_visible_line_count()==line.get_line_count())
     assert(line.get_rect().end.x<=summary.size.x+.1 and line.get_rect().end.y<=summary.size.y+.1)
   var stock=sample.get("stock",false)
   var coins=app.ui.find_child("LegacyCredits",true,false)
   assert((coins!=null)==(not app.game.completed and (stock or app.game.trials.credits>0)))
   assert(app.ui.find_children("LegacyStock_*","Button",true,false).size()==(app.game.trials.LEGACY_STOCK.size() if stock else 0))
   if app.game.completed:
    assert(app.ui.find_children("*","Button",true,false).any(func(button):return button.text=="Replay · Relief at the abbey"))
    assert(app.ui.find_children("*","Label",true,false).any(func(label):return label.text=="The abbey kept the company record."))
   var back=app.ui.find_child("TrialsReturn",true,false)
   assert(back.text==("Return to epilogue" if app.game.completed else "Return to war council"))
   assert(Rect2(Vector2.ZERO,dimensions).grow(1).encloses(back.get_global_rect()))
   back.grab_focus();await process_frame;assert(root.gui_get_focus_owner()==back)
   assert(app.screen=="campaign_trials" and app.game.save_data("camp")==campaign)
 print("PASS: 18 campaign experiment layouts show applicable preparation, earned credits, epilogue history and keyboard return")

func run():
 var redundant=Rules.new();redundant.new_campaign(true);redundant.chapter=5;redundant.trials.flags.death_legacies=true;redundant.start_battle()
 for id in ["oren","sera","ivo"]:fall(redundant,id)
 var before_stock=redundant.save_data("battle").duplicate(true)
 assert(not redundant.trials.buy(redundant,"longbow") and redundant.save_data("battle")==before_stock,"Normally unlocked equipment cannot consume legacy credits without granting new access")
 legacy_stock()
 rules()
 verify_authored_section_lengths()
 root.size=Vector2i(1440,900)
 var app=load("res://main.tscn").instantiate();app.settings_path="";app.save_path="/private/tmp/poem-trials-ui-%d.json"%OS.get_process_id()
 root.add_child(app);await process_frame
 await verify_council_preparation(app)
 await verify_trial_ledger(app)
 app.game.new_campaign(true);app.game.story_seen=["opening_0"];app.show_camp();app.show_options("camp")
 for key in app.game.trials.flags:app.ui.find_child(key,true,false).button_pressed=true
 await inspect(app)
 app.close_options();app.game.start_battle();app.show_campaign_trials();await inspect(app)
 var first_stock=app.ui.find_child("LegacyStock_tempered_sword",true,false)
 assert(first_stock.disabled and first_stock.text=="Tempered sword · Recorded losses 0/1")
 fall(app.game,"oren")
 app.show_campaign_trials();await inspect(app)
 var purchase=app.ui.find_children("*","Button",true,false).filter(func(b):return b.text.begins_with("Secure · Tempered"))
 assert(purchase.size()==1 and not purchase[0].disabled);purchase[0].pressed.emit()
 var loaded=Rules.new();assert(loaded.load_game(app.save_path)=="camp" and loaded.trials.credits==0 and "tempered_sword" in loaded.trials.purchases,"Actual legacy shop purchase saves the campaign ledger")
 await legacy_stock_ui(app)
 app.make_map();app.show_battle();var before_retreat=app.game.save_data("battle").duplicate(true)
 app.show_battle_menu();await inspect(app)
 var preview=app.ui.find_child("RestartPreview",true,false)
 assert("Pressure 0 → 1" in preview.text and "Held tonics: 1" in preview.text and "Raiders get up to 1 move before deployment." in preview.text)
 assert(app.game.save_data("battle")==before_retreat,"Opening the visible retreat preview preserves the campaign")
 var disk_before_preview=FileAccess.get_file_as_string(app.save_path)
 var camera_before_preview=app.camera.transform
 app.ui.find_child("PreviewRallyCompany",true,false).pressed.emit()
 assert(app.screen=="rally_company" and app.rally_company_state.chapter==0 and app.rally_company_state.trials.pressure==1)
 assert("Oren" in app.ui.find_child("RallyCompanyLosses",true,false).text)
 assert(app.ui.find_child("RallyRoster_lyra",true,false).find_child("Portrait",true,false).texture!=null)
 app.ui.find_child("PreviewRallyEnemies",true,false).pressed.emit()
 assert(app.screen=="rally_enemies" and "Pressure 0 → 1" in app.ui.find_child("DebugRetryPressure",true,false).text)
 app.close_rally_enemies()
 var escape=InputEventKey.new();escape.pressed=true;escape.keycode=KEY_ESCAPE
 app._unhandled_input(escape)
 assert(app.screen=="battle_menu" and app.ui.find_child("PreviewRallyCompany",true,false).has_focus())
 assert(app.game.save_data("battle")==before_retreat and app.camera.transform.is_equal_approx(camera_before_preview))
 assert(FileAccess.get_file_as_string(app.save_path)==disk_before_preview)
 app.close_battle_menu();app.restart_campaign_attempt()
 assert(app.screen=="dialogue","A retreat enters its earned company scenes")
 while app.screen=="dialogue":app.finish_dialogue()
 assert(app.screen=="camp" and app.game.trials.pressure==1 and app.game.units.is_empty(),"Player-requested restart uses the same penalty and section path as defeat")
 app.game.new_campaign(true);app.game.chapter=5
 for key in ["reset_pressure","section_restarts","hard_campaign"]:app.game.trials.flags[key]=true
 app.game.start_battle();fall(app.game,"lyra");app.make_map();assert(await app.check_result())
 await inspect(app)
 var defeat_preview=app.ui.find_child("RestartPreview",true,false)
 assert("Return to Chapter 05" in defeat_preview.text and "Pressure 0 → 1" in defeat_preview.text and "+12 HP" in defeat_preview.text,"Defeat previews the beginning of the destination section, including its hard modifiers")
 app.game.new_campaign();app.game.trials.flags.reset_pressure=true;app.game.start_battle()
 app.preferences.values.combat="map"
 var enemy=app.game.living("enemy")[0];enemy.hp=1
 for foe in app.game.living("enemy"):
  if foe!=enemy:foe.hp=0
 app.make_map();app.show_battle();app.selected=enemy;app.update_side();await process_frame
 assert(app.side.find_children("*","Label",true,false).any(func(label):return "Held tonics: 2" in label.text),"Enemy inspection exposes its remaining consumables")
 await app.end_turn()
 assert(enemy.held_tonics==1 and enemy.hp>1 and not app.busy and app.game.phase=="player","Real enemy phase resolves and presents tonic use")
 await Shutdown.dispose(app);await process_frame
 print("PASS: independent campaign trials, harder enemies, irreversible legacy rewards/purchases, volunteers, section checkpoints/restarts, replacement arrivals, reset supply loss/raider advances, casual sacrifice openings/recovery and import validation")
 quit()
