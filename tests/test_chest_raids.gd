extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Tactics=preload("res://scripts/tactics.gd")
const Outcomes=preload("res://scripts/story_outcomes.gd")
const Settings=preload("res://scripts/campaign_settings.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const DebugSession=preload("res://scripts/debug_session.gd")
const Shutdown=preload("helpers/game_shutdown.gd")

func _initialize():
 call_deferred("run")

func named(game,name: String) -> Dictionary:
 return game.units.filter(func(unit):return unit.name==name)[0]

func run():
 var draft=Draft.new()
 draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty())
 var compiled=draft.compile()
 var archive=draft.index_for("archive")
 var game=Rules.new(compiled.content)
 game.chapter=archive
 game.trials.flags.treasure=true
 game.start_battle()
 var raider=named(game,"Gallery bow")
 var site=game.Raids.sites(game.info())[0]
 assert(game.Raids.holder_order(game,raider).is_empty())
 Settings.set_enabled(game,"chest_raids",true)
 assert(Settings.preparation_lines(game)[0].contains("enemy phase 2"))
 assert(game.Raids.holder_order(game,raider)==site)
 game.Treasure.award_keys(game,[site])
 assert(game.Raids.holder_order(game,raider).is_empty(),"Stealing the key breaks the raid order")
 game.story_seen.erase(game.Treasure.key_token(game,site))

 var planner=Tactics.new()
 game.begin_enemy_phase()
 assert(planner.plan(game,raider).action!="chest_raid")
 game.next_player_turn()
 game.begin_enemy_phase()
 var outbound=planner.plan(game,raider)
 assert(outbound.position!=game.pos(raider))
 planner.apply_plan(game,raider,outbound)
 game.next_player_turn()
 game.begin_enemy_phase()
 var taking=planner.plan(game,raider)
 assert(taking.action=="chest_raid" and taking.position==Vector2i(13,8))
 planner.apply_plan(game,raider,taking)
 assert(taking.raid_notice.contains("took") and raider.acted)
 assert(game.Raids.state(game,site)=="carried" and site not in game.Treasure.unopened(game))
 assert(game.Treasure.bonus_ingots(game)==0)
 var saved=JSON.parse_string(JSON.stringify(game.save_data("battle")))
 var recovered=Rules.new(compiled.content)
 assert(recovered.restore_save(saved)=="battle")
 var carrier=named(recovered,"Gallery bow")
 assert(carrier.acted and recovered.Raids.state(recovered,site)=="carried")
 carrier.hp=0
 recovered.commit_casualties()
 assert(recovered.Raids.state(recovered,site).is_empty() and recovered.Treasure.bonus_ingots(recovered)==3)
 assert(recovered.site_scene_token(site) in recovered.story_seen)
 recovered.commit_casualties()
 assert(recovered.story_seen.count(recovered.site_scene_token(site))==1)

 var intercepted=Rules.new(compiled.content)
 assert(intercepted.restore_save(saved)=="battle")
 var exit=intercepted.Raids.destination(intercepted,site)
 var blocker=named(intercepted,"Lyra")
 blocker.x=exit.x;blocker.y=exit.y
 var waiting=named(intercepted,"Gallery bow")
 waiting.x=exit.x-1;waiting.y=exit.y
 intercepted.next_player_turn()
 intercepted.begin_enemy_phase()
 var blocked=planner.plan(intercepted,waiting)
 assert(blocked.action!="chest_raid" and blocked.position!=exit)

 for turn in range(8):
  game.next_player_turn()
  game.begin_enemy_phase()
  var escaping=planner.plan(game,raider)
  assert(escaping.action in ["wait","chest_raid"])
  assert(planner.apply_plan(game,raider,escaping).is_empty())
  if escaping.action=="chest_raid":
   assert(escaping.position==exit)
   break
 var event=Outcomes.token(archive,"@raid_type_case")
 assert(not game.units.has(raider) and event in game.story_seen and game.Treasure.bonus_ingots(game)==0)
 assert(game.valid_save(game.save_data("battle")))
 var lines=Outcomes.lines(compiled.story,archive+1,"opening",game.story_seen)
 assert(lines.any(func(line):return line.text.contains("three pens")))
 assert(not lines.any(func(line):return line.text.contains("has a little nick at the top")))
 var contradictory=saved.duplicate(true)
 contradictory.story_seen.append(event)
 assert(not game.valid_save(contradictory))

 var reopened=Draft.new()
 assert(reopened.decode(draft.encode()).is_empty())
 var bad=reopened.data.chapters[archive].level.site_scenes[0].chest
 bad.raid.exit=[14,8]
 assert(reopened.playtest_problem(archive).contains("edge"))
 print("PASS: the enemy plans and executes a timed chest raid, contents are recovered once after save/resume, and the next chapter opens differently after an escape")
 await check_retry_orders(draft,compiled)
 await check_kiln_recovery(draft)
 check_slip_through(compiled)
 await check_chest_theft(compiled)
 quit()

func check_chest_theft(compiled: Dictionary):
 var game=Rules.new(compiled.content)
 assert(Debug.start(game,"bent_recover_chest",957))
 var nell=named(game,"Nell")
 var porter=named(game,"Toll chest porter")
 var site=game.Raids.carried_chest(game,porter)
 var command=game.Treasure.RECOVER_CHEST
 assert(site.id=="east_toll_chest" and game.distance(nell,porter)==1)
 assert(game.Raids.destination(game,site)==Vector2i(34,5) and game.Treasure.bonus_ingots(game)==0)
 assert(game.attack_speed(nell)>game.attack_speed(porter))
 var speed=porter.speed
 porter.speed+=50
 assert(command not in game.Treasure.commands(game,nell,porter))
 porter.speed=speed
 nell.x-=1
 assert(command not in game.Treasure.commands(game,nell,porter))
 nell.x+=1
 game.trials.flags.chest_raids=false
 assert(command not in game.Treasure.commands(game,nell,porter) and game.Raids.state(game,site)=="carried")
 game.trials.flags.chest_raids=true

 var copy=Rules.new(compiled.content)
 assert(copy.import_code(game.export_code("battle"))=="battle")
 nell=named(copy,"Nell");porter=named(copy,"Toll chest porter")
 var uses=copy.Wear.remaining(copy,nell,copy.item_for(nell))
 var state=[copy.pos(porter),porter.hp,copy.rng.state]
 assert(copy.trials.flags.durability and uses>0)
 assert(copy.Treasure.commands(copy,nell,porter).has(command) and copy.Treasure.steal(copy,nell,porter,command))
 assert(nell.acted and [copy.pos(porter),porter.hp,copy.rng.state]==state)
 assert(copy.Wear.remaining(copy,nell,copy.item_for(nell))==uses)
 assert(copy.site_scene_token(site) in copy.story_seen and copy.Treasure.bonus_ingots(copy)==2)
 assert(copy.Raids.holder_order(copy,porter).is_empty() and not copy.Raids.recover(copy,porter))
 assert(copy.import_code(copy.export_code("battle"))=="battle")
 assert(copy.Treasure.bonus_ingots(copy)==2 and named(copy,"Nell").acted)
 assert(copy.rewind.use(copy))
 assert(copy.Raids.state(copy,site)=="carried" and copy.Treasure.bonus_ingots(copy)==0)
 assert(command in copy.Treasure.commands(copy,named(copy,"Nell"),named(copy,"Toll chest porter")))

 var app=load("res://main.tscn").instantiate()
 app.settings_path="";app.save_path=""
 root.add_child(app);await process_frame
 app.game=copy;app.make_map();app.show_battle()
 nell=named(copy,"Nell");porter=named(copy,"Toll chest porter")
 var figure=app.unit_nodes[porter.id]
 var badge=figure.get_node("RaidChestIcon")
 assert(badge.is_visible_in_tree() and badge.get_meta("chest_name")==site.chest.name)
 figure.set_tactical_details_visible(false)
 assert(not badge.is_visible_in_tree())
 figure.set_tactical_details_visible(true)
 assert(badge.is_visible_in_tree())
 porter.pinned=true
 app.refresh_pieces()
 figure=app.unit_nodes[porter.id]
 badge=figure.get_node("RaidChestIcon")
 var pinned=figure.get_node("StaffCondition")
 assert(pinned.text=="PINNED" and pinned.is_visible_in_tree())
 assert(app.camera.unproject_position(pinned.global_position).y<figure.marker_screen_bounds(badge,app.camera).position.y)
 porter.erase("pinned")
 copy.info().fog_enabled=true;copy.trials.flags.fog=true
 app.refresh_pieces({})
 assert(not app.unit_nodes[porter.id].get_node("RaidChestIcon").is_visible_in_tree())
 app.refresh_pieces({copy.pos(porter):true})
 assert(app.unit_nodes[porter.id].get_node("RaidChestIcon").is_visible_in_tree())
 copy.info().erase("fog_enabled");copy.trials.flags.fog=false
 app.refresh_pieces()
 app.click_tile(copy.pos(porter))
 var intent=app.ui.find_child("EnemyRaidIntent",true,false)
 assert(intent.text=="Carrying the East toll chest to the escape tile.")
 assert(not app.ui.find_children("*","Label",true,false).any(func(label):return label.text=="Advances toward the company"))
 app.click_tile(copy.pos(nell))
 var button=app.ui.find_child("RecoverChest_"+porter.id,true,false)
 assert(button.text=="Recover chest" and not button.disabled)
 app.toggle_field_map()
 await process_frame
 var chart=app.field_map
 var exit=copy.Raids.exit_point(site)
 var carrier=copy.pos(porter)
 assert(chart.chest_carriers[carrier].exit==exit and chart.raid_exits[exit]==[site.chest.name])
 var saved_view=copy.save_data("battle")
 chart.tile_pressed.emit(exit)
 assert(app.terrain_card.tile==exit and app.terrain_card.dialogue.text=="Raid exit · East toll chest")
 assert(not "East toll chest" in app.terrain_card.place.text)
 assert(copy.save_data("battle")==saved_view and is_same(app.selected,nell))

 copy.info().fog_enabled=true;copy.trials.flags.fog=true
 chart.refresh(copy)
 assert(chart.chest_carriers.has(carrier) and not chart.chest_carriers[carrier].has("exit") and chart.raid_exits.is_empty())
 var starting_tile=copy.pos(nell)
 nell.x=33;nell.y=5
 chart.refresh(copy)
 assert(not chart.chest_carriers.has(carrier) and chart.raid_exits.has(exit))
 nell.x=starting_tile.x;nell.y=starting_tile.y
 copy.info().erase("fog_enabled");copy.trials.flags.fog=false

 assert(copy.Treasure.steal(copy,nell,porter,command))
 app.refresh_pieces();app.highlight()
 assert(not app.unit_nodes[porter.id].has_node("RaidChestIcon"))
 assert(chart.chest_carriers.is_empty() and chart.raid_exits.is_empty())
 await Shutdown.dispose(app)
 print("PASS: a faster adjacent thief recovers the carried chest exactly once, spends one action, saves the reward and can recall the raid")

func check_slip_through(compiled: Dictionary):
 var game=Rules.new(compiled.content)
 assert(Debug.start(game,"bent_slip_through",957))
 var nell=named(game,"Nell")
 var guard=named(game,"Southfold guard")
 var bridge=Vector2i(22,5);var landing=Vector2i(24,8)
 var chest=game.Raids.sites(game.info()).filter(func(site):return site.id=="east_toll_chest")[0]
 var saved=game.export_code("battle")
 var rng_before=game.rng.state;var guard_hp=guard.hp
 game.trials.flags.slip_through=false
 assert(game.movement_path(nell,landing).is_empty())
 game.trials.flags.slip_through=true
 assert(game.reachable(nell).get(landing)==6 and bridge not in game.reachable(nell))
 assert(game.movement_path(nell,bridge).is_empty())
 var path=game.movement_path(nell,landing)
 assert(game.slip_crossings(nell,path)==[bridge])
 guard.boss=true
 assert(game.movement_path(nell,landing).is_empty())
 guard.erase("boss")
 var sera=named(game,"Sera")
 sera.carried_by=nell.id
 assert(game.movement_path(nell,landing).is_empty())
 sera.erase("carried_by")
 var march=game.field_move(nell,landing)
 assert(march.passed==[bridge] and not march.stopped and game.pos(nell)==landing and not nell.acted)
 assert(game.rng.state==rng_before and guard.hp==guard_hp and game.pos(guard)==bridge)
 assert(game.Treasure.open_chest(game,nell,chest))
 assert(game.site_scene_token(chest) in game.story_seen)
 var copy=Rules.new(compiled.content)
 assert(copy.import_code(game.export_code("battle"))=="battle" and copy.trials.flags.slip_through)
 assert(copy.rewind.use(copy) and copy.pos(named(copy,"Nell"))==Vector2i(21,5))
 assert(copy.at(bridge).name=="Southfold guard" and chest in copy.Treasure.unopened(copy))
 copy.begin_enemy_phase()
 var porter=named(copy,"Toll chest porter")
 assert(Tactics.new().plan(copy,porter).action=="chest_raid")

 assert(game.import_code(saved)=="battle")
 nell=named(game,"Nell");guard=named(game,"Southfold guard")
 nell.x=22;guard.x=23
 assert(Tactics.new().distance_field(game,guard,[Vector2i(21,5)]).get(Vector2i(23,5))==2)
 game.trials.flags.slip_through=false
 assert(Tactics.new().distance_field(game,guard,[Vector2i(21,5)]).get(Vector2i(23,5),INF)>2)

 assert(game.import_code(saved)=="battle")
 nell=named(game,"Nell")
 game.info().fog_enabled=true;game.info().fog_range=2
 game.trials.flags.fog=true;game.trials.flags.fog_probe=true
 named(game,"Sera").x=19
 var bow=named(game,"East bridge bow")
 bow.x=24;bow.y=5
 var sight=game.Fog.sight(game)
 assert(sight.has(bridge) and not sight.has(game.pos(bow)))
 march=game.field_move(nell,Vector2i(25,5))
 assert(march.stopped and march.passed==[bridge] and nell.acted and game.pos(nell)==Vector2i(23,5))
 print("PASS: Nell can pass the toll guard to pick the warrants. Commanders and carrying block the route. Enemy plans, phase recall and fog contact honor the same rule.")

func check_retry_orders(draft,compiled: Dictionary):
 var bent=draft.index_for("bent_mile")
 for permanent in [false,true]:
  var game=Rules.new(compiled.content);game.new_campaign(permanent);game.chapter=bent
  for key in ["treasure","chest_raids","supply_raids","reset_pressure","tactical_rewind"]:game.trials.flags[key]=true
  game.start_battle()
  var chest=game.Raids.sites(game.info())[0]
  var shed=game.SupplyPosts.sites(game.info())[0]
  assert(game.Raids.raid_turn(game,chest)==4 and game.SupplyPosts.raid_turn(game,shed)==3)
  assert(game.ReserveOrders.site_deadline(game,shed)<game.ReserveOrders.site_deadline(game,chest))
  named(game,"Lyra").hp=0
  assert(game.result()=="defeat")
  var before=game.save_data("battle").duplicate(true)
  var preview=DebugSession.new().retry_deployment(before,false,compiled.content)
  assert(preview.raid_orders[0].before==4 and preview.raid_orders[0].after==3)
  assert(preview.raid_orders[1].before==3 and preview.raid_orders[1].after==3)
  assert(game.save_data("battle")==before and game.retry_battle())
  assert(game.trials.pressure==1 and game.raid_head_start==0)
  assert(Settings.preparation_lines(game).any(func(line):return line.contains("porter") and line.contains("phase 3")))
  game.start_battle()
  var porter=named(game,"Toll chest porter")
  var pickup=game.Raids.destination(game,chest)
  assert(game.pos(porter)==pickup and game.Raids.state(game,chest).is_empty())
  assert(game.Raids.raid_turn(game,chest)==3 and game.SupplyPosts.raid_turn(game,shed)==3)
  assert(game.ReserveOrders.site_deadline(game,shed)==game.ReserveOrders.site_deadline(game,chest))
  assert(porter.held_tonics==1 and not porter.acted)
  game.begin_enemy_phase();assert(game.Raids.execute(game,porter).is_empty())
  game.next_player_turn();game.begin_enemy_phase();assert(game.Raids.execute(game,porter).is_empty())
  game.next_player_turn()
  var saved=game.save_data("battle").duplicate(true)
  assert(saved.raid_head_start==1)
  var copy=Rules.new(compiled.content)
  assert(copy.import_code(game.export_code("battle"))=="battle")
  copy.trials.flags.reset_pressure=false
  assert(copy.Raids.raid_turn(copy,chest)==3)
  var old=saved.duplicate(true);old.erase("raid_head_start")
  assert(copy.restore_save(old)=="battle" and copy.Raids.raid_turn(copy,chest)==4)
  assert(copy.restore_save(saved)=="battle")
  var ally=copy.living("player")[0]
  assert(copy.wait_unit(ally) and copy.rewind.use(copy) and copy.turn==3)
  assert(copy.Raids.raid_turn(copy,chest)==3 and copy.Raids.state(copy,chest).is_empty())
  copy.begin_enemy_phase()
  var raider=named(copy,"Toll chest porter")
  var planner=Tactics.new()
  var taking=planner.plan(copy,raider)
  assert(taking.action=="chest_raid")
  planner.apply_plan(copy,raider,taking)
  assert(copy.Raids.state(copy,chest)=="carried")
  if not permanent:
   var app=load("res://main.tscn").instantiate()
   app.settings_path="";app.save_path=""
   root.add_child(app);await process_frame
   app.game=Rules.new(compiled.content)
   assert(app.game.restore_save(before)=="battle")
   app.show_battle_result("defeat")
   app.ui.find_child("PreviewRallyCompany",true,false).pressed.emit()
   app.ui.find_child("PreviewRallyEnemies",true,false).pressed.emit()
   var orders=app.ui.find_child("RetryRaidOrders",true,false)
   assert(orders.text.contains("Enemy phase 4 → 3") and orders.text.contains("West flour shed"))
   var editing=Draft.new()
   assert(editing.decode(draft.encode()).is_empty())
   for key in ["treasure","chest_raids","supply_raids","reset_pressure"]:editing.data.settings[key]=true
   var unedited=editing.encode()
   app.campaign_draft=editing
   app.campaign_editor_chapter=bent
   app.campaign_playtest_setup={"fixed_seed":true,"seed":403,"pressure":1}
   app.show_campaign_editor("title",{"tab":1})
   var editor=app.campaign_editor
   editor.show_deployment_preview();await process_frame
   var dialog=editor.find_child("EditorDeploymentPreview",true,false)
   var chest_order=dialog.find_child("EditorDeploymentRaid_"+chest.id,true,false)
   var shed_order=dialog.find_child("EditorDeploymentRaid_"+shed.id,true,false)
   assert("Enemy phase 4 → 3" in chest_order.text and shed_order.text.ends_with("Enemy phase 3"))
   dialog.find_child("EditorDeploymentMapToggle",true,false).pressed.emit();await process_frame
   var board=dialog.find_child("EditorDeploymentMap",true,false)
   var chest_tile=game.Winch.point(chest.position)
   assert(board.raid_targets[chest_tile][0].id==chest.id and board.raid_targets.has(game.Winch.point(shed.position)))
   board.tile_inspected.emit(chest_tile)
   var status=dialog.find_child("EditorDeploymentMapStatus",true,false)
   assert(status.text==chest_order.text)
   dialog.find_child("EditorDeploymentPressure",true,false).value=0;await process_frame
   board.tile_inspected.emit(chest_tile)
   assert("Enemy phase 4" in status.text and "→" not in status.text)
   assert(editing.encode()==unedited and app.campaign_playtest_setup.pressure==1)
   print("PASS: editor raid target marks and list report the earlier toll chest order, unchanged flour order, and the pressure-zero baseline without modifying the draft")
   await Shutdown.dispose(app)
 print("PASS: Lyra’s defeat in both modes advances the porter’s orders, previews the unchanged reserve arrival, and preserves the new deadline through saves and recall")

func check_kiln_recovery(draft):
 var kiln=draft.index_for("kiln");var bent=draft.index_for("bent_mile")
 var copied=Draft.new()
 assert(copied.decode(draft.encode()).is_empty() and copied.playtest_problem().is_empty())
 var beats=copied.data.chapters[kiln].outcomes
 var delivery=beats.filter(func(beat):return beat.get("cache")=="impounded_warrants")[0]
 beats.append(delivery.duplicate(true))
 assert(copied.playtest_problem(kiln).contains("one delivery condition"))
 beats.pop_back()
 var authored_chest=copied.data.chapters[kiln].level.site_scenes.filter(func(site):return site.id=="impounded_warrants")[0]
 authored_chest.chest.delivery="invalid"
 assert(not copied.structural_problem(copied.data).is_empty())
 authored_chest.chest.erase("delivery")
 var compiled=copied.compile()
 var raid=Outcomes.token(bent,"@raid_east_toll_chest")
 var game=Rules.new(compiled.content)
 game.chapter=kiln;game.trials.flags.treasure=true;game.start_battle()
 var site=game.Treasure.chests(game.info()).filter(func(cache):return cache.id=="impounded_warrants")[0]
 var tile=game.Winch.point(site.position)
 assert(site.chest.delivery=={"token":raid,"seen":true} and tile==Vector2i(30,16))
 var keeper=named(game,"Drying floor guard")
 var open_token=game.site_scene_token(site)
 assert(game.site_events_at(tile).is_empty() and game.Treasure.held_keys(game,keeper).is_empty())
 game.story_seen.append(Outcomes.token(bent,"east_toll_chest"))
 assert(site not in game.Treasure.unopened(game) and game.Treasure.bonus_ingots(game)==2)
 var fabricated=game.save_data("battle").duplicate(true)
 fabricated.story_seen.append(open_token)
 assert(not game.valid_save(fabricated))

 game=Rules.new(compiled.content)
 game.chapter=bent;game.trials.flags.treasure=true;game.trials.flags.chest_raids=true
 game.start_battle();game.turn=4
 var porter=named(game,"Toll chest porter")
 var chest=game.Raids.holder_order(game,porter)
 var pickup=game.Winch.point(chest.position)
 porter.x=pickup.x;porter.y=pickup.y
 game.begin_enemy_phase()
 assert(game.Raids.execute(game,porter).contains("took"))
 var exit=game.Raids.destination(game,chest)
 porter.x=exit.x;porter.y=exit.y
 game.next_player_turn();game.begin_enemy_phase()
 assert(game.Raids.execute(game,porter).contains("escaped"))
 for opponent in game.living("enemy"):opponent.hp=0
 game.enemy_waves.clear()
 assert(game.result()=="victory" and game.finish_chapter() and game.chapter==kiln)
 assert(Outcomes.lines(compiled.story,kiln,"opening",game.story_seen).any(func(line):return line.text.contains("east drying floor")))
 game.start_battle()
 assert(game.site_events_at(tile)==[site] and game.terrain(Vector2i(24,17))=="~")
 assert(game.Treasure.held_keys(game,named(game,"Drying floor guard"))==[site])
 assert(Settings.preparation_lines(game).any(func(line):return line.to_lower().contains("impounded toll chest")))
 var walker=game.living("player")[0].duplicate();walker.x=23;walker.y=17
 var valve=Vector2i(26,17)
 assert(game.reachable(walker,{},30)[valve]==11)
 game.story_seen.erase(raid);game.story_seen.append(Outcomes.token(bent,"east_toll_chest"))
 assert(game.reachable(walker,{},30)[valve]==3)
 game.story_seen.pop_back();game.story_seen.append(raid)

 var app=load("res://main.tscn").instantiate();app.settings_path="";app.save_path="/private/tmp/poem-kiln-cache-%d.json"%Time.get_ticks_usec()
 root.add_child(app);await process_frame
 var stock=app.roads_between_campaign().content
 var migrated=Rules.new(stock)
 var prior=game.save_data("battle").duplicate(true)
 prior.campaign_id="6eb42a938055f60f41da306362138d91ede22d3ec8726297adafd65e2040a431"
 assert(migrated.restore_save(prior)=="battle" and migrated.site_events_at(tile)==[site])
 assert(Debug.start(game,"kiln_impounded_warrants",53327))
 var before=game.export_code("battle")
 app.game=game;app.make_map(false);app.show_battle()
 var lid=app.world.get_node("FieldChest_impounded_warrants/Lid")
 var silas=named(game,"Silas")
 var meret=game.living("player").filter(func(unit):return unit.id=="recruit_meret")[0]
 assert(game.Treasure.can_open(game,silas,site) and not game.Treasure.can_open(game,meret,site))
 app.click_tile(game.pos(silas))
 app.side.get_node("OpenChest_impounded_warrants").pressed.emit()
 assert(app.busy and is_zero_approx(lid.rotation.x))
 var saved=Rules.new(compiled.content)
 assert(saved.load_game(app.campaign_save_path())=="battle" and saved.Treasure.bonus_ingots(saved)==2)
 var skip=InputEventKey.new();skip.keycode=KEY_TAB;skip.pressed=true;app._input(skip)
 while app.busy and app.screen=="battle":await process_frame
 assert(app.screen=="dialogue" and is_equal_approx(lid.rotation.x,game.Treasure.OPEN_LID))
 app.finish_dialogue()
 while app.busy:await process_frame
 assert(game.Treasure.bonus_ingots(game)==2 and not game.Treasure.open_chest(game,meret,site))
 assert(Outcomes.lines(compiled.story,kiln,"closing",game.story_seen).any(func(line):return line.text.contains("first bread queue")))
 assert(game.rewind.use(game) and game.Treasure.bonus_ingots(game)==0 and game.site_events_at(tile)==[site])
 assert(game.import_code(before)=="battle")
 keeper=named(game,"Drying floor guard");keeper.hp=0;game.commit_casualties()
 meret=game.living("player").filter(func(unit):return unit.id=="recruit_meret")[0]
 assert(game.Treasure.open_chest(game,meret,site) and game.Treasure.bonus_ingots(game)==2)
 app.campaign_draft=copied;app.campaign_editor_chapter=kiln
 app.show_campaign_editor("title")
 var editor=app.campaign_editor
 editor.book.current_tab=editor.book.get_tab_idx_from_control(editor.find_child("Story",true,false))
 await process_frame
 var picker=editor.find_child("OutcomeCache%d"%beats.find(delivery),true,false)
 assert(picker!=null and picker.is_visible_in_tree() and picker.get_selected_metadata()==site.id)
 picker.select(0);picker.item_selected.emit(0)
 assert(not delivery.has("cache"))
 var index=range(picker.item_count).filter(func(item):return picker.get_item_metadata(item)==site.id)[0]
 picker.select(index);picker.item_selected.emit(index)
 assert(delivery.cache==site.id and copied.playtest_problem(kiln).is_empty())
 await Shutdown.dispose(app)
 print("PASS: the Bent Mile raid delivers one locked chest to Kiln Court. Both lockpick and key work, transfers commit before the lid opens, and phase recall restores the unopened chest.")
