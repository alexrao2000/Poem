extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Settings=preload("res://scripts/campaign_settings.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
func _initialize():call_deferred("run")
func canonical(data):return JSON.parse_string(JSON.stringify(data))
func press(app,text_value):
 var buttons=app.ui.find_children("*","Button",true,false).filter(func(button):return button.text==text_value)
 assert(buttons.size()==1 and not buttons[0].disabled);buttons[0].pressed.emit()
func skip(app):
 var key=InputEventKey.new();key.keycode=KEY_TAB;key.pressed=true;app._unhandled_input(key)

func finish_presentation(app):
 var deadline=Time.get_ticks_msec()+5000
 while (app.busy or app.screen=="dialogue") and Time.get_ticks_msec()<deadline:
  if app.screen=="dialogue":app.finish_dialogue()
  skip(app);await process_frame
 assert(not app.busy and app.screen!="dialogue")

func verify_campaign_expansion(compiled: Dictionary,previous: Dictionary):
 var editor=Draft.new()
 editor.load_roads_between_template()
 var reopened=Draft.new()
 var problem=reopened.decode(editor.encode())
 assert(problem.is_empty(),problem)
 problem=reopened.playtest_problem()
 assert(problem.is_empty(),problem)
 assert(reopened.compile().content.authoring_signature==compiled.content.authoring_signature)
 assert(compiled.content.section_starts==[0,4,8,13,17,21])
 var prior=Rules.new(previous.content)
 var standard=Rules.new(compiled.content)
 var harder=Rules.new(compiled.content)
 harder.trials.flags.hard_campaign=true
 var terrain=[]
 var objectives=[]
 for index in compiled.content.chapters.size():
  standard.chapter=index;harder.chapter=index
  if index<previous.content.chapters.size():
   prior.chapter=index
   if index in range(1,12):
    prior.start_battle()
    var previous_battle=prior.save_data("battle")
    var resumed=Rules.new(compiled.content)
    assert(resumed.restore_save(previous_battle)=="battle")
    var positions=func(game):return game.units.map(func(unit):return [unit.id,game.pos(unit),int(unit.hp),unit.acted])
    assert(positions.call(resumed)==positions.call(prior))
    assert(resumed.info().map==standard.chapters_for_save(previous_battle)[index].map)
    if index==1:
     assert(standard.board_size()==Vector2i(32,22) and standard.Fog.supports_fog(standard.info()))
     assert(resumed.board_size()==Vector2i(25,18) and not resumed.Fog.supports_fog(resumed.info()))
    elif index==2:
     assert(resumed.board_size()==Vector2i(20,16) and not resumed.info().get("rain",{}).get("shrouds_sight",false))
    elif index in [3,9]:
     assert(resumed.board_size()==prior.board_size() and resumed.info().map==prior.info().map,
      "%s keeps the original battle layout" % prior.info().place)
     assert(not resumed.info().has("site_scenes") and not resumed.info().has("opening_hazard"))
    elif index==4:
     assert(standard.board_size()==Vector2i(34,22) and resumed.board_size()==Vector2i(28,19))
     assert(not resumed.info().site_scenes.any(func(site):return site.id=="wagon_barn"))
    elif index in [5,6,7,8]:
     var compatible_sizes=[Vector2i(29,19),Vector2i(30,20),Vector2i(29,22),Vector2i(30,22)]
     assert(prior.board_size()==Vector2i(14,10) and resumed.board_size()==compatible_sizes[index-5])
     assert(standard.board_size()!=resumed.board_size())
    elif index==10:
     assert(standard.Fog.reflectors(standard.info()).size()==1)
     assert(not resumed.Fog.supports_fog(resumed.info()) and resumed.Fog.reflectors(resumed.info()).is_empty())
    else:
     assert(standard.board_size()==Vector2i(34,23),"New campaigns use the expanded Valley")
     assert(resumed.info().map==prior.info().map)
   else:assert(standard.matches_layout_signature(prior.layout_signature()))
   continue
  var chapter=standard.info()
  assert(chapter.map not in terrain and reopened.battle_readiness(index).title=="Ready")
  assert(not compiled.story.chapters[index].opening.is_empty() and not compiled.story.chapters[index].closing.is_empty())
  terrain.append(chapter.map);objectives.append(chapter.objective)
  for game in [standard,harder]:
   game.deployed=game.available().slice(0,6).map(func(unit):return unit.id)
   game.start_battle()
   assert(game.valid_save(canonical(game.save_data("battle"))))
   assert(game.living("enemy").size()+game.enemy_waves.size()==game.enemy_formation().size())
  assert(harder.enemy_formation().size()>standard.enemy_formation().size())
 assert(terrain.size()==13 and Draft.OBJECTIVES.all(func(kind):return kind in objectives))
 assert(harder.info().presentation=="valley_table" and harder.capture_tiles().size()==2)
 var revisits={}
 for site in harder.info().site_scenes:
  if site.has("revisit_chapter"):revisits[site.id]=site.revisit_chapter
 assert(revisits=={"pale_lock":19,"quarry_receipt":16,"mill_blockade":22})
 for index in harder.capture_tiles().size():
  var point=harder.capture_tiles()[index]
  var ally=harder.living("player")[index]
  ally.x=point.x;ally.y=point.y
 assert(harder.result()=="")
 harder.begin_enemy_phase()
 assert(harder.living("enemy").any(func(unit):return unit.name=="Capital relief infantry"))
 assert(harder.pending_phase_scenes().any(func(scene):return scene.id=="charter_defense"))
 harder.next_player_turn()
 assert(harder.result()=="victory")
 harder.finish_chapter()
 assert(harder.completed and harder.chapter==25 and harder.valid_save(harder.save_data("ending")))
 print("PASS: 13 new legal battle definitions in five objective types, editable JSON, Hard reserves, timed support and the final two-standard defense")

func verify_prior_ending(compiled: Dictionary,previous: Dictionary,path: String):
 var earlier=Rules.new(previous.content)
 earlier.new_campaign(true);earlier.action_saves=true;earlier.death_door=true
 earlier.trials.flags.section_restarts=true;earlier.trials.flags.reset_pressure=true
 earlier.trials.pressure=2;earlier.chapter=12;earlier.story_seen.append("opening_12")
 earlier.start_battle()
 earlier.at(earlier.objective_position()).hp=0
 earlier.living("player")[0].xp=47
 earlier.finish_chapter()
 assert(earlier.completed and earlier.save_game(path,"ending"))
 var expanded=Rules.new(compiled.content)
 assert(expanded.load_game(path)=="camp" and not expanded.completed and expanded.chapter==13)
 assert(expanded.action_saves and expanded.death_door and expanded.permadeath and expanded.trials.pressure==2)
 assert(expanded.roster[0].xp==47 and "opening_12" in expanded.story_seen and expanded.units.is_empty())
 assert(expanded.trials.checkpoint.chapter==8 and expanded.trials.checkpoint.roster.size()==30)
 assert(expanded.trials.earned_scenes.has("relief_13") and expanded.trials.volunteers.has("recruit_meret"))
 assert(expanded.available().any(func(unit):return unit.id=="recruit_sable"))
 assert(expanded.save_game(path,"camp") and int(expanded.read_saved_data(path).save_sequence)==2)
 assert(Rules.new(compiled.content).load_game(path)=="camp")
 for candidate in [path,path+".bak",path+".tmp"]:DirAccess.remove_absolute(candidate)
 print("PASS: a finished 13-chapter save loads Chapter 14 with its veterans, options, retry pressure, and converted section checkpoint")

func verify_mill_watch_migration(content: Dictionary):
 var prior=content.duplicate(true)
 prior.authoring_signature="0eb556118aef03b209c5a54393187330d63b9b82e22d2e851c3138fb82f79c18"
 var first=prior.chapters[0]
 first.hard_enemies=first.hard_enemies.filter(func(enemy):return enemy.name!="Mill bridge watch")
 first.site_scenes=first.site_scenes.filter(func(site):return site.id!="mill_dispatch")
 first.erase("hard_brief")
 for harder in [false,true]:
  var old=Rules.new(prior)
  Draft.prepare_playtest(old,Settings.release_preset(false,harder),0,309,0)
  old.trials.release_rules=true;old.start_battle()
  var restored=Rules.new(content)
  assert(restored.import_code(old.export_code("battle"))=="battle")
  assert(canonical(restored.units)==canonical(old.units) and canonical(restored.enemy_waves)==canonical(old.enemy_waves))
  assert(restored.rewind.reason(restored)==old.rewind.reason(old))
  restored.start_battle()
  assert(restored.living("enemy").any(func(enemy):return enemy.name=="Mill bridge watch")==harder)
 print("PASS: pre-watch Standard and Hard battle transfers keep the saved units and waves, while a fresh Hard deployment uses the new formation")

func verify_toll_relief_migration(content: Dictionary):
 for edition in [Rules.new().content,content]:
  var prior=edition.duplicate(true)
  var layout="fbd5c31bde14dfde3f450f7fe153bbcb1b2c01374b7f0c39678d417e856a2a02"
  if prior.has("authoring_signature"):
   prior.authoring_signature="46fe262e377c9902120864f47c10711b9f129bcdeb3a8992a237f0a9a92c9f2c"
   layout="ee1b1fe2f7ee2b834c7a4c9e140e2a9db4dedb8784c6ee0d3c2bd30f337aca71"
  var reed=prior.chapters[1]
  reed.hard_enemies=reed.hard_enemies.filter(func(enemy):return enemy.name!="Tollhouse relief")
  reed.erase("hard_brief")
  for site in reed.site_scenes:
   if site.id=="reed_toll_lamp":site.lines=site.lines.slice(0,2)
  for harder in [false,true]:
   var old=Rules.new(prior)
   Draft.prepare_playtest(old,Settings.release_preset(false,harder),1,309,0)
   old.trials.release_rules=true
   var camp=old.save_data("camp").duplicate(true)
   old.start_battle()
   assert(old.layout_signature()==layout)
   var restored=Rules.new(edition)
   assert(restored.import_code(old.export_code("battle"))=="battle")
   assert(canonical(restored.units)==canonical(old.units) and canonical(restored.enemy_waves)==canonical(old.enemy_waves))
   assert(restored.layout_signature()==layout and not restored.info().has("hard_brief"))
   assert(restored.rewind.reason(restored)==old.rewind.reason(old))
   assert(restored.restore_save(camp)=="camp")
   restored.start_battle()
   assert(restored.info().hard_brief.contains("Tollhouse relief"))
   assert(restored.enemy_waves.any(func(wave):return wave.unit.name=="Tollhouse relief")==harder)
 print("PASS: stock and expanded Reed Standard/Hard transfers keep their original formations and layouts; the new relief arrives only in fresh Hard deployments")

func verify_charcoal_guard_migration(content: Dictionary):
 for edition in [Rules.new().content,content]:
  var prior=edition.duplicate(true)
  var layout="51e9185b7a33c687a774ed16a2d033bba49c1c9d7d126bec3143752850c029ab"
  if prior.has("authoring_signature"):
   prior.authoring_signature="ff91a0aa51852c41d4ee03df6e44fbdbdda5b3515c71cd4e20c8fab822c0c519"
   layout="e89be5ea98d99beca44e32f3ec61249c6460cbcdf852bfca20a47cf826bb95a7"
  var greywood=prior.chapters[2]
  greywood.hard_enemies=greywood.hard_enemies.filter(func(enemy):return enemy.name!="Charcoal guard")
  greywood.erase("hard_brief")
  for site in greywood.site_scenes:
   if site.id=="eda_wheel":site.escort.erase("approach_occupied_shelter")
  for harder in [false,true]:
   var old=Rules.new(prior)
   Draft.prepare_playtest(old,Settings.release_preset(false,harder),2,309,0)
   old.trials.release_rules=true
   var camp=old.save_data("camp").duplicate(true)
   old.start_battle()
   assert(old.layout_signature()==layout)
   var restored=Rules.new(edition)
   assert(restored.import_code(old.export_code("battle"))=="battle")
   assert(canonical(restored.units)==canonical(old.units) and canonical(restored.enemy_waves)==canonical(old.enemy_waves))
   assert(restored.layout_signature()==layout and not restored.info().has("hard_brief"))
   assert(restored.rewind.reason(restored)==old.rewind.reason(old))
   assert(restored.restore_save(camp)=="camp")
   restored.start_battle()
   assert(restored.info().hard_brief.contains("Charcoal guard"))
   var guard=restored.at(Vector2i(2,10))
   assert((guard!=null and guard.name=="Charcoal guard")==harder)
 print("PASS: older Greywood transfers preserve the original active units and reserves in both rulesets and editions; fresh Hard starts with the guarded shelter")

func verify_recent_charter_save(content: Dictionary):
 # Reddeep’s post road was the last release before Linnet’s revised line.
 var older=content.duplicate(true)
 older.authoring_signature="7c4d810bdd662c5ce16f146662b30b917483c4779cfcc66544bf584734561b55"
 var game=Rules.new(older)
 game.chapter=9
 game.trials.flags.tactical_rewind=true
 game.story_seen.append(game.Outcomes.token(8,"dispatch_register"))
 game.forward_deployment=true
 game.forward_approach_token=game.story_seen.back()
 game.start_battle()
 assert(game.wait_unit(game.living("player")[0]))
 var saved=game.export_code("battle")
 var restored=Rules.new(content)
 assert(restored.import_code(saved)=="battle")
 assert(restored.deployment_approach().name=="Post road")
 assert(restored.save_data("battle").campaign_id==content.authoring_signature)
 assert(restored.living("player")[0].acted)
 assert(restored.rewind.use(restored) and restored.deployment_tiles()==game.deployment_tiles())
 assert(not restored.living("player")[0].acted)
 print("PASS: the pre-revival Reddeep save retains the Post road and Phase Recall")

func verify_prior_granary(content: Dictionary):
 var prior=content.duplicate(true)
 prior.authoring_signature="6f191651edfe8d3bf895d36c92d7b427914cd3c0d53c41bbc1126f499c29801f"
 var old=Rules.new(prior)
 old.chapter=16
 old.trials.flags.hard_campaign=true
 old.trials.flags.tactical_rewind=true
 old.start_battle()
 var visitor=old.living("player")[0]
 assert(old.wait_unit(visitor))
 var restored=Rules.new(content)
 assert(restored.import_code(old.export_code("battle"))=="battle")
 assert(restored.living("player")[0].acted and restored.rewind.use(restored))
 assert(not restored.living("player")[0].acted and restored.turn==1)
 print("PASS: the previous Warm Granary battle and its recall point reopen with the new delivery book")

func verify_abbey_relief(content: Dictionary):
 var debug=preload("res://scripts/debug_experiments.gd")
 for branch in ["ivo","sera","both","neither","recovery"]:
  var game=Rules.new(content)
  var permanent=branch!="recovery"
  assert(debug.start(game,"abbey_relief" if permanent else "abbey_recovery",472019))
  assert(game.trials.release_rules and game.trials.flags.hard_campaign and game.permadeath==permanent)
  assert(game.valid_save(game.save_data("battle")))
  var lyra=game.at(Vector2i(11,4))
  var esme=game.at(Vector2i(2,3))
  var prior=game.at(game.objective_position())
  if branch in ["ivo","sera"]:
   assert(game.heal(esme,game.at(Vector2i(1,3) if branch=="ivo" else Vector2i(3,3))))
  if branch!="both":
   game.begin_enemy_phase()
   game.next_player_turn()
  var expected={"ivo":["tovin"],"sera":["maelin"],"neither":["maelin","tovin"],"both":[],"recovery":[]}[branch]
  var before=canonical(game.save_data("battle"))
  assert(game.trials.role_relief(game,4).map(func(recruit):return recruit.id)==expected)
  assert(canonical(game.save_data("battle"))==before)
  assert(not game.combat(lyra,prior).is_empty() and game.result()=="victory")
  assert(game.finish_chapter() and game.chapter==4)
  var restored=Rules.new(content)
  assert(restored.import_code(game.export_code("camp"))=="camp")
  assert(restored.trials.credits==0 and restored.trials.role_relief(restored,4).is_empty())
  for id in ["maelin","tovin"]:
   assert(restored.available().any(func(member):return member.id==id)==(id in expected))
   assert(("volunteer_"+id in restored.trials.earned_scenes)==(id in expected))
  for id in ["ivo","sera"]:
   assert((id in restored.lost_ids())==(permanent and branch not in ["both",id]))
  restored.start_battle()
  assert(restored.trials.restart(restored) and restored.valid_save(restored.save_data("camp")))
  assert(restored.lost_ids()==game.lost_ids() and restored.trials.volunteers==game.trials.volunteers)
 print("PASS: all five Hallow outcomes predict the exact rally arrivals, preserve the memorial and survive a section restart")

func verify_release_rules(content: Dictionary):
 var permanent=Rules.new(content)
 Draft.prepare_playtest(permanent,Settings.release_preset(true,true),0,73,0)
 permanent.trials.release_rules=true
 var recoverable=Rules.new(content)
 Draft.prepare_playtest(recoverable,Settings.release_preset(false,false),0,73,0)
 recoverable.trials.release_rules=true
 assert(permanent.death_door and recoverable.death_door)
 assert(permanent.action_saves and not recoverable.action_saves)
 assert(permanent.trials.flags.section_restarts and not recoverable.trials.flags.section_restarts)
 assert(recoverable.trials.flags.tactical_rewind and not permanent.trials.flags.tactical_rewind)
 for profile in [permanent,recoverable]:
  assert(profile.must_deploy_leader() and profile.leader_fall_is_defeat())
  assert(not profile.trials.flags.reset_pressure and not profile.trials.flags.death_legacies and not profile.trials.flags.sacrifice_cost)
  assert(not profile.trials.flags.pair_up and profile.trials.flags.crosswinds and profile.trials.flags.engineering)
 assert(permanent.enemy_formation().size()>recoverable.enemy_formation().size())
 assert(permanent.trials.enemy_modifiers(0).max_hp==0)
 permanent.run_id="0123456789abcdef01234567"
 permanent.start_battle();recoverable.start_battle()
 var journal=OS.get_environment("POEM_CHRONICLE_TEST_WORKSPACE").path_join("committed-transfer.json")
 assert(permanent.save_game(journal,"battle"))
 var before_loss=permanent.decode_save_code(permanent.export_code("battle"))
 assert(not recoverable.finish_chapter())
 var ivo=permanent.units.filter(func(unit):return unit.id=="ivo")[0]
 ivo.hp=0
 permanent.commit_casualties()
 assert("ivo" in permanent.lost_ids() and permanent.trials.memorial_losses=={"ivo":0})
 assert(permanent.trials.credits==0 and permanent.trials.volunteers.is_empty())
 assert(permanent.trials.earned_scenes.has("memorial_0"))
 assert(permanent.save_game(journal,"battle"))
 var committed=permanent.read_saved_data(journal)
 var current=permanent.decode_save_code(permanent.export_code("battle"))
 assert(not permanent.permits_committed_transfer(before_loss,committed))
 assert(permanent.permits_committed_transfer(current,committed))
 before_loss.trials.commit_revision=committed.trials.commit_revision
 assert(not permanent.permits_committed_transfer(before_loss,committed))
 var saved=Rules.new(content)
 assert(saved.import_code(permanent.export_code("battle"))=="battle" and saved.trials.release_rules)
 assert(saved.trials.memorial_losses==permanent.trials.memorial_losses and "ivo" in saved.lost_ids())
 permanent.chapter=1
 permanent.start_battle()
 var commander=permanent.units.filter(func(unit):return unit.id=="lyra")[0]
 commander.hp=0
 assert(permanent.result()=="defeat" and permanent.retry_battle() and permanent.chapter==0)
 assert(permanent.trials.release_rules and "ivo" in permanent.lost_ids() and permanent.trials.pressure==0)
 permanent.chapter=permanent.trials.section_starts[1]
 permanent.trials.arrive(permanent)
 assert(permanent.trials.volunteers.has("maelin") and permanent.available().any(func(unit):return unit.id=="maelin"))
 assert(permanent.trials.credits==0 and not permanent.trials.flags.death_legacies)
 assert(permanent.valid_save(permanent.save_data("camp")))
 recoverable.chapter=1;recoverable.start_battle()
 commander=recoverable.units.filter(func(unit):return unit.id=="lyra")[0]
 commander.hp=0
 assert(recoverable.result()=="defeat" and recoverable.retry_battle() and recoverable.chapter==1)
 assert(recoverable.trials.pressure==0 and recoverable.lost_ids().is_empty())
 var sandbox=preload("res://scripts/debug_session.gd").new()
 sandbox.begin(permanent,"camp")
 assert(not permanent.trials.release_rules)
 permanent.trials.flags.reset_pressure=true
 assert(sandbox.end(permanent)=="camp" and permanent.trials.release_rules and not permanent.trials.flags.reset_pressure)
 print("PASS: release presets, authored Hard formations, leader defeat in both modes, saved memorials, relief volunteers without credits, and isolated Debug")

func verify_roads_chronicle(app,normal_disk: String):
 app.show_title();await process_frame
 assert(app.ui.find_children("*","Button",true,false).all(func(button):return button.text!="Continue The Roads Between"))
 press(app,"Begin the chronicle")
 assert(app.ui.find_child("ReleaseChronicleTitle",true,false).text=="The Roads Between")
 assert(app.ui.find_child("ReleaseDifficulty",true,false).selected==0)
 assert(not app.ui.find_child("Permadeath",true,false).button_pressed)
 assert(app.ui.find_child("reset_pressure",true,false)==null and app.ui.find_child("action_saves",true,false)==null)
 var difficulty=app.ui.find_child("ReleaseDifficulty",true,false)
 difficulty.select(1);difficulty.item_selected.emit(1)
 app.ui.find_child("Permadeath",true,false).button_pressed=true
 press(app,"Begin the chronicle");await finish_presentation(app)
 assert(app.screen=="camp" and app.game.chapter==0 and app.game.content.chapters.size()==26)
 assert(app.game.permadeath and app.game.action_saves and app.game.run_id.length()==24)
 assert(app.game.trials.release_rules and app.game.trials.flags.hard_campaign and not app.game.trials.flags.tactical_rewind)
 var hard_brief=app.ui.find_child("HardFormationBrief",true,false)
 assert(hard_brief.text.contains("Mill bridge watch"))
 var general_brief=hard_brief.get_parent().get_children().filter(func(control):return control is Label and control.text==app.mission_brief(app.game.info()))[0]
 assert(hard_brief.get_index()<general_brief.get_index())
 verify_release_rules(app.roads_between_campaign().content)
 verify_abbey_relief(app.roads_between_campaign().content)
 verify_mill_watch_migration(app.roads_between_campaign().content)
 verify_toll_relief_migration(app.roads_between_campaign().content)
 verify_charcoal_guard_migration(app.roads_between_campaign().content)
 app.show_options("camp")
 assert(app.ui.find_child("Permadeath",true,false).disabled and app.ui.find_child("reset_pressure",true,false)==null)
 app.show_camp()
 var fog_fields=[]
 for chapter in app.game.content.chapters.size():
  var field=Rules.new(app.game.content);field.chapter=chapter;field.trials.flags.fog=app.game.trials.flags.fog
  if field.Fog.active(field):fog_fields.append(field.info().place)
 assert(fog_fields==["Reed Crossing","Greywood","Kingsroad","Glass Harbor","Windscar Pass","Crown Approach","Needle Weir","Lantern Quay","Pale Weir","West Beacon","Drowned Archive"],str(fog_fields))
 var path=app.campaign_save_path()
 assert(path==app.save_path+".roads-between" and not FileAccess.file_exists(path))
 press(app,"Deploy company  >");await finish_presentation(app)
 var watch=app.game.living("enemy").filter(func(enemy):return enemy.name=="Mill bridge watch")[0]
 app.click_tile(app.game.pos(watch))
 assert(app.side.find_child("EnemyIntent",true,false).text=="Holds position")
 assert(app.side.find_child("EnemyReachLegend",true,false).text=="Red tiles show attack reach from this square.")
 app.cancel_selection()
 var first=canonical(app.game.save_data("battle"))
 app.show_battle_menu();press(app,"Save and return to title");await process_frame
 assert(app.screen=="title" and FileAccess.get_file_as_string(app.save_path)==normal_disk)
 app.ui.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT);app.ui.size=Vector2(720,640)
 await process_frame;await process_frame
 var variant_button=app.ui.find_children("*","Button",true,false).filter(func(button):return button.text=="Continue The Roads Between")[0]
 assert(Rect2(Vector2.ZERO,app.ui.size).grow(1).encloses(variant_button.get_global_rect()))
 press(app,"Continue The Roads Between");await finish_presentation(app)
 assert(app.screen=="battle" and canonical(app.game.save_data("battle"))==first)

 # This document was exported by the original 13-chapter release, dd20d33.
 var old_draft=Draft.new()
 old_draft.data=JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/roads-between-13.json"))
 var old_chronicle=old_draft.compile()
 var expanded=app.roads_between_campaign()
 assert(old_chronicle.content.authoring_signature==expanded.content.previous_chronicle.signature)
 verify_recent_charter_save(expanded.content)
 verify_prior_granary(expanded.content)
 verify_campaign_expansion(expanded,old_chronicle)
 verify_prior_ending(expanded,old_chronicle,app.save_path+".old-ending")
 var late=Rules.new(old_chronicle.content)
 late.new_campaign(true);late.action_saves=true;late.chapter=11;late.start_battle()
 var goal=late.objective_position()
 var marshal=late.at(goal);marshal.x=22;marshal.y=3
 var hero=late.living("player").filter(func(unit):return unit.id=="lyra")[0]
 hero.x=22;hero.y=2
 assert(late.reachable(hero).has(goal))
 var near_capital=late.export_code("battle")
 app.show_battle_menu();press(app,"Save and return to title");await process_frame
 press(app,"Transfer a local save");await process_frame
 app.transfer_text.text=near_capital
 press(app,"Import pasted code");await finish_presentation(app)
 assert(app.screen=="battle" and canonical(app.game.save_data("battle"))==canonical(app.game.migrate_chronicle_save(late.decode_save_code(near_capital))))
 assert(not app.game.trials.flags.fog)
 assert(app.campaign_save_path()==path)
 assert(app.world.has_node("ValleyChart") and app.game.info().presentation=="valley_table")
 app.click_tile(Vector2i(22,2),"lyra");app.click_tile(goal);await finish_presentation(app)
 if app.screen=="battle":app.wait_action();await finish_presentation(app)
 assert(app.screen=="result" and app.game.result()=="victory")
 press(app,"Continue the chronicle");await finish_presentation(app)
 assert(app.screen=="camp" and app.game.chapter==12 and app.game.info().title=="Dawn Without Kings")
 var after_valley=Rules.new(expanded.content)
 assert(after_valley.load_game(path)=="camp" and after_valley.chapter==12)
 press(app,"Save and return to title");await process_frame
 assert(FileAccess.get_file_as_string(app.save_path)==normal_disk)
 print("PASS: The Roads Between starts and resumes from title, accepts an older battle code, and reaches Chapter 13 after the Valley battle")

func run():
 root.size=Vector2i(1440,900)
 var scratch=OS.get_environment("POEM_CHRONICLE_TEST_WORKSPACE")
 assert(not scratch.is_empty(),"Run through scripts/test_local.py to isolate campaign saves")
 var app=load("res://main.tscn").instantiate();app.settings_path="";app.save_path=scratch.path_join("campaign.json")
 root.add_child(app);await process_frame
 app.preferences.values.combat="map";app.preferences.values.auto_end=false
 app.game.start_battle()
 assert(app.persist_campaign("battle"))
 var normal_disk=FileAccess.get_file_as_string(app.save_path)
 await verify_roads_chronicle(app,normal_disk)
 await Shutdown.dispose(app);await process_frame
 quit()
