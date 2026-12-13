extends SceneTree

const Draft=preload("res://scripts/campaign_draft.gd")
const Rules=preload("res://scripts/rules.gd")
const Tactics=preload("res://scripts/tactics.gd")
const Settings=preload("res://scripts/campaign_settings.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
const PREVIOUS="13a35f35615a2d036f8ea4591d3ac85e4057bf35717adc265f41ec5104f9772f"
const BEFORE_ABBEY_POST="91f418d72328745453b7df9d3fb9fe7bf30d21536406bb1465fa02fba55efbe3"
const BEFORE_ABBEY_LAYOUT="7bb48f48120f19bcfe356c9c35cf3cb93a3163939203ea8eb3ac748200652cf1"
const BEFORE_INFIRMARY_ORDER="c81d76963594b16c6c4622305ebd0816789fdcc94679448dccaef134934f05f6"
const BEFORE_INFIRMARY_LAYOUT="22ee987e535cadc3b04a3d3478464796eaa6fbb813ebf0a7ef6d8df358061e32"

func _initialize():call_deferred("run")

func battles(content: Dictionary,index: int,enabled: bool) -> Rules:
 var game=Rules.new(content);game.chapter=index
 Settings.set_enabled(game,"supply_raids",enabled)
 game.start_battle()
 return game

func arrivals(game: Rules) -> Dictionary:
 game.turn=3
 game.begin_enemy_phase()
 return game.living("enemy").filter(func(foe):return foe.name=="Foraging gang")[0]

func mention(canon: Dictionary,index: int,game: Rules,search: String) -> bool:
 return Draft.Outcomes.lines(canon.story,index+1,"opening",game.story_seen).any(func(line):return line.text.contains(search))

func run():
 var app=load("res://main.tscn").instantiate()
 app.settings_path=""
 app.save_path=Shutdown.fixture_save("supply-posts","POEM_SUPPLY_TEST_WORKSPACE")
 root.add_child(app);await process_frame
 var draft=Draft.new();draft.load_roads_between_template()
 var index=draft.index_for("bent_mile");assert(draft.playtest_problem(index).is_empty(),draft.playtest_problem(index))
 var copy=Draft.new();assert(copy.decode(draft.encode()).is_empty())
 assert(copy.playtest_problem(index).is_empty(),copy.playtest_problem(index))
 var canon=app.roads_between_campaign()
 var game=battles(canon.content,index,false)
 var site=game.SupplyPosts.sites(game.info())[0];var tile=game.SupplyPosts.point(site)
 assert(tile==Vector2i(5,9) and site not in game.available_site_scenes())
 var old=game.save_data("battle").duplicate(true);old.campaign_id=PREVIOUS;old.trials.flags.erase("supply_raids")
 assert(game.restore_save(old)=="battle" and not game.trials.flags.supply_raids)
 var planner=Tactics.new();var raider=arrivals(game)
 assert(planner.plan(game,raider).action!="supply_raid")

 game=battles(canon.content,index,true)
 assert(Settings.preparation_lines(game).any(func(line):return line.contains("enemy phase 3")))
 app.game=game;app.make_map();app.show_battle()
 var sacks=app.world.get_node("SupplyPost_"+site.id+"/Sacks")
 assert(sacks.visible and site in game.available_site_scenes())
 app.terrain_card.inspect(game,tile,null)
 assert(app.terrain_card.dialogue.text.contains("Foraging gang"))
 assert(not mention(canon,index,game,"west shed") and not mention(canon,index,game,"empty hands"))
 raider=arrivals(game)
 var state=game.save_data("battle").duplicate(true)
 var choice=planner.plan(game,raider)
 assert(choice.action=="supply_raid" and choice.position==tile and state==game.save_data("battle"))
 assert(planner.apply_plan(game,raider,choice).is_empty() and raider.acted and choice.raid_notice.contains("West flour shed"))
 assert(game.SupplyPosts.state(game,site)=="raided" and site not in game.available_site_scenes())
 game.SupplyPosts.refresh(app.world,game);assert(not sacks.visible)
 var saved=JSON.parse_string(JSON.stringify(game.save_data("battle")))
 var loaded=Rules.new(canon.content)
 assert(loaded.restore_save(saved)=="battle" and mention(canon,index,loaded,"empty hands"))
 assert(not mention(canon,index,loaded,"west shed"))
 saved.story_seen.append(game.site_scene_token(site));assert(not loaded.valid_save(saved))
 Settings.set_enabled(loaded,"supply_raids",false);assert(mention(canon,index,loaded,"empty hands"))
 loaded.start_battle();assert(loaded.SupplyPosts.state(loaded,site)=="pending")

 game=battles(canon.content,index,true)
 var visitor=game.living("player")[0];visitor.x=tile.x-1;visitor.y=tile.y;visitor.potions=0
 assert(game.move_unit(visitor,tile) and game.wait_unit(visitor))
 assert(game.complete_site_scene(site).has("resupplied") and visitor.potions==2)
 raider=arrivals(game)
 assert(planner.plan(game,raider).action!="supply_raid" and game.SupplyPosts.state(game,site)=="secured")
 assert(mention(canon,index,game,"west shed") and not mention(canon,index,game,"empty hands"))
 assert(loaded.restore_save(game.save_data("battle"))=="battle" and mention(canon,index,loaded,"west shed"))

 app.show_campaign_editor("title");var editor=app.campaign_editor
 editor.draft.load_roads_between_template();editor.selected=index;editor.active_tab=1;editor.rebuild()
 var panel=VBoxContainer.new();root.add_child(panel)
 editor.selected_site_scene=1;editor.build_tile_dialogue(panel,editor.draft.data.chapters[index].level)
 var select=panel.find_child("EditorSupplyRaider",true,false)
 var turn=panel.find_child("EditorSupplyRaidTurn",true,false)
 assert(select.get_selected_metadata()=="Foraging gang" and turn.value==3)
 turn.value=2
 assert(editor.draft.playtest_problem(index).contains("after its raider arrives"))
 turn.value=4
 assert(editor.draft.playtest_problem(index).is_empty() and copy.decode(editor.draft.encode()).is_empty())
 assert(copy.compile().content.chapters[index].site_scenes[1].supply_post.turn==4)
 verify_retry_orders(canon.content,draft.index_for("witness"))
 verify_retimed_raider(draft,index)
 verify_abbey_medicine(canon,draft.index_for("council_roads"),editor)
 verify_infirmary_raid_order(canon,draft.index_for("council_roads"),editor)
 panel.free();await Shutdown.dispose(app)
 print("PASS: supply post raids honor the experiment, plan and commit a real enemy move, persist the first outcome, branch the next opening, and round trip editor changes")
 quit()

func verify_retry_orders(content: Dictionary,index: int):
 var game=Rules.new(content);game.chapter=index
 for flag in ["reset_pressure","supply_raids"]:game.trials.flags[flag]=true
 game.trials.pressure=1;game.start_battle()
 var site=game.SupplyPosts.sites(game.info())[0]
 var raider=game.living("enemy").filter(func(unit):return unit.name==site.supply_post.raider)[0]
 assert(raider.raider and game.pos(raider)==game.SupplyPosts.point(site))
 assert(game.SupplyPosts.raid_turn(game,site)==4)
 game.turn=3;game.begin_enemy_phase()
 assert(game.SupplyPosts.execute(game,raider).is_empty())
 game.next_player_turn();game.begin_enemy_phase()
 assert(game.SupplyPosts.execute(game,raider).contains("raided"))
 game.trials.retry_tuning.raid_phases=0
 game.start_battle()
 assert(game.SupplyPosts.raid_turn(game,site)==5)

func verify_retimed_raider(draft,index: int):
 var chapter=draft.data.chapters[index]
 chapter.outcomes.append({"at":"opening","chapter":"needle","event":"assessment_receipts","seen":true,
  "reserve_route":{"name":"Foraging gang","position":[1,9],"turn":5},"lines":[]})
 assert(draft.playtest_problem(index).is_empty())
 var game=Rules.new(draft.compile().content);game.chapter=index
 game.story_seen.append(game.Outcomes.token(index-1,"assessment_receipts"))
 game.trials.flags.supply_raids=true
 game.trials.flags.reserve_pause=true
 var site=game.SupplyPosts.sites(game.info())[0]
 assert(game.SupplyPosts.raid_turn(game,site,true)==6)
 game.start_battle()
 assert(game.SupplyPosts.raid_turn(game,site)==6)
 game.turn=5;game.begin_enemy_phase()
 var raider=game.living("enemy").filter(func(foe):return foe.name=="Foraging gang")[0]
 assert(game.reserve_waiting(raider) and game.SupplyPosts.raid_turn(game,site)==6)
 game.next_player_turn();game.begin_enemy_phase()
 assert(Tactics.new().plan(game,raider).action=="supply_raid")
 print("PASS: supply raids respect an authored alternate reserve turn and wait on arrival in the council and real battle")

func verify_abbey_medicine(canon: Dictionary,index: int,editor):
 var content=canon.content
 var post_id="abbey_medicine"
 var take=preload("res://scripts/debug_experiments.gd")
 var camp=Rules.new(content);assert(take.start(camp,"council_north_saddle",73))
 var stock=Vector2i(18,7)
 var route=camp.forward_approach(camp.info(),camp.story_seen)
 assert(route.name=="North saddle")
 camp.forward_deployment=true;camp.forward_approach_token=route.token
 camp.trials.flags.supply_raids=true;camp.start_battle()
 var scout=camp.at(Vector2i(13,7))
 assert(scout!=null and camp.reachable(scout,{},60)[stock]==5)
 assert(Settings.preparation_lines(camp).any(func(line):return line.contains("Abbey medicine")))

 var game=Rules.new(content)
 assert(take.start(game,"council_abbey_medicine",73))
 var post=game.SupplyPosts.sites(game.info())[0]
 var meret=game.at(Vector2i(17,7))
 assert(post.id==post_id and game.SupplyPosts.point(post)==stock and meret.potions==0)
 var start=game.export_code("battle")
 assert(game.move_unit(meret,stock) and game.wait_unit(meret))
 assert(game.complete_site_scene(post).resupplied==meret.name and meret.potions==2)
 var closing=Draft.Outcomes.lines(canon.story,index,"closing",game.story_seen)
 assert(closing.any(func(line):return "hours of the doses" in line.text))
 assert(not closing.any(func(line):return "crate empty" in line.text))
 var resumed=Rules.new(content)
 assert(resumed.import_code(game.export_code("battle"))=="battle" and resumed.at(stock).potions==2)
 assert(resumed.rewind.use(resumed) and resumed.SupplyPosts.state(resumed,post)=="pending")
 assert(game.import_code(start)=="battle")
 game.begin_enemy_phase()
 var raider=game.at(Vector2i(21,6))
 var planner=Tactics.new()
 var order=planner.plan(game,raider)
 assert(order.action=="supply_raid" and order.position==stock)
 planner.apply_plan(game,raider,order)
 assert(game.SupplyPosts.state(game,post)=="raided")
 closing=Draft.Outcomes.lines(canon.story,index,"closing",game.story_seen)
 assert(closing.any(func(line):return "crate empty" in line.text))
 assert(not closing.any(func(line):return "hours of the doses" in line.text))
 assert(resumed.import_code(game.export_code("battle"))=="battle" and resumed.SupplyPosts.state(resumed,post)=="raided")

 var previous=content.duplicate(true)
 previous.authoring_signature=BEFORE_ABBEY_POST
 previous.chapters[index]=previous.chapters[index].merged(previous.battle_revisions[BEFORE_ABBEY_LAYOUT].fields,true)
 previous.chapters[index].erase("opening_supply_raids")
 var dry=battles(previous,index,true)
 assert(dry.layout_signature()==BEFORE_ABBEY_LAYOUT and resumed.import_code(dry.export_code("battle"))=="battle")
 assert(resumed.SupplyPosts.sites(resumed.info()).is_empty() and resumed.trials.flags.supply_raids)
 resumed.new_campaign();resumed.chapter=index;resumed.start_battle()
 assert(resumed.SupplyPosts.sites(resumed.info()).size()==1)
 editor.selected=index;editor.selected_site_scene=0
 var panel=VBoxContainer.new();root.add_child(panel)
 var layout=editor.draft.data.chapters[index].level
 editor.build_tile_dialogue(panel,layout)
 var enabled=panel.find_child("EditorSupplyPost",true,false)
 assert(enabled!=null and enabled.button_pressed)
 enabled.button_pressed=false
 assert(not layout.site_scenes[0].has("supply_post"))
 panel.find_child("EditorSupplyPost",true,false).button_pressed=true
 assert(layout.site_scenes[0].supply_post.raider=="North signal company")
 var imported=Draft.new()
 assert(imported.decode(editor.draft.encode()).is_empty() and imported.playtest_problem(index).is_empty())
 panel.free()
 print("PASS: the North saddle reaches the medicine on the Council War Table, both owners shape the closing, the outcomes save and recall, and earlier active finales keep their original sites")

func verify_infirmary_raid_order(canon: Dictionary,index: int,editor):
 var content=canon.content
 var take=preload("res://scripts/debug_experiments.gd")
 var archive=Rules.new(content)
 assert(take.start(archive,"archive_infirmary",73))
 var nell=archive.at(Vector2i(28,14))
 var ledger=archive.info().site_scenes.filter(func(site):return site.id=="infirmary_ledger")[0]
 assert(nell.id=="nell" and archive.move_unit(nell,Vector2i(29,14)) and archive.wait_unit(nell))
 assert(archive.site_scene_lines(ledger)==ledger.lines)
 archive.complete_site_scene(ledger)
 var token=archive.site_scene_token(ledger)
 assert(token in archive.story_seen)
 archive.chapter=index
 var post=archive.SupplyPosts.sites(archive.info())[0]
 assert(medicines_order(canon,index,archive))
 assert(archive.SupplyPosts.raid_turn(archive,post,true)==5)
 archive.story_seen.erase(token)
 assert(not medicines_order(canon,index,archive) and archive.SupplyPosts.raid_turn(archive,post,true)==3)

 var earlier="d5370fb089272277ee194f5092887b22f1ef31bfc4a4d9ece0473c4175152de9"
 var from_archive=Rules.new(content)
 assert(take.start(from_archive,"archive_infirmary",73))
 var save=from_archive.save_data("battle")
 save.campaign_id=earlier
 save.rewind.opening.campaign_id=earlier
 var restored=Rules.new(content)
 assert(restored.restore_save(save)=="battle" and restored.rewind.opening.campaign_id==content.authoring_signature)
 var meret=restored.at(Vector2i(27,13));var room=Vector2i(29,14)
 assert(meret.id=="recruit_meret" and restored.move_unit(meret,room) and restored.wait_unit(meret))
 assert(restored.site_scene_lines(ledger)==ledger.personal_visits.recruit_meret and ledger.personal_visits.recruit_meret[1].speaker==meret.id)
 assert(restored.complete_site_scene(ledger).intercepted=="Stack infirmarian")
 restored.chapter=index
 assert(restored.SupplyPosts.raid_turn(restored,post,true)==5)
 restored.chapter=from_archive.chapter
 assert(restored.rewind.use(restored) and not restored.site_scene_seen(ledger))
 assert(restored.enemy_waves.any(func(wave):return wave.unit.name=="Stack infirmarian"))
 print("PASS: Meret’s own ledger visit recalls the same staff user and postpones the medicine raid. Both the old save and its Phase Recall still open.")

 var linnet=from_archive.roster.filter(func(member):return member.id=="recruit_linnet")[0]
 var staging=Vector2i(28,13)
 from_archive.deployed.append(linnet.id)
 from_archive.units.append(from_archive.battle_copy(linnet,staging))
 from_archive.rewind.begin_phase(from_archive)
 var prior_release=from_archive.save_data("battle")
 var before_tallies="d01f76bdc49351a89d63d990b1dcb4842dbdb5f673f14aab52c7175017c733e5"
 prior_release.campaign_id=before_tallies
 prior_release.rewind.opening.campaign_id=before_tallies
 assert(restored.restore_save(prior_release)=="battle")
 var visitor=restored.at(staging)
 assert(visitor.id==linnet.id and restored.move_unit(visitor,room) and restored.wait_unit(visitor))
 var lines=restored.site_scene_lines(ledger)
 assert(lines==ledger.personal_visits.recruit_linnet and lines[1].speaker==linnet.id and "ferry copy" in lines[1].text)
 assert(restored.complete_site_scene(ledger).intercepted=="Stack infirmarian")
 restored.chapter=index
 assert(restored.SupplyPosts.raid_turn(restored,post,true)==5)
 restored.chapter=from_archive.chapter
 assert(restored.rewind.use(restored) and not restored.site_scene_seen(ledger) and restored.at(staging).id==linnet.id)
 assert(restored.enemy_waves.any(func(wave):return wave.unit.name=="Stack infirmarian"))
 print("PASS: Linnet reads their own ledger lines after a prior-release save, recalls the infirmarian, and can revisit after Phase Recall.")

 var game=Rules.new(content)
 assert(take.start(game,"council_infirmary_order",73))
 var raider=game.at(Vector2i(21,6))
 game.begin_enemy_phase()
 var planner=Tactics.new()
 assert(planner.plan(game,raider).action!="supply_raid" and game.SupplyPosts.state(game,post)=="pending")
 assert(game.SupplyPosts.raid_turn(game,post)==5)
 game.raid_head_start=1
 assert(game.SupplyPosts.raid_turn(game,post)==4)
 game.raid_head_start=0
 var resumed=Rules.new(content)
 assert(resumed.import_code(game.export_code("battle"))=="battle" and resumed.SupplyPosts.raid_turn(resumed,post)==5)
 game.next_player_turn()
 game.turn=5;game.begin_enemy_phase()
 var order=planner.plan(game,raider)
 assert(order.action=="supply_raid" and order.position==Vector2i(18,7))
 planner.apply_plan(game,raider,order)
 assert(game.SupplyPosts.state(game,post)=="raided")

 var previous=content.duplicate(true)
 previous.authoring_signature=BEFORE_INFIRMARY_ORDER
 previous.chapters[index].erase("opening_supply_raids")
 var old=battles(previous,index,true);old.story_seen.append(token)
 assert(old.layout_signature()==BEFORE_INFIRMARY_LAYOUT)
 assert(resumed.import_code(old.export_code("battle"))=="battle")
 assert(resumed.layout_signature()==BEFORE_INFIRMARY_LAYOUT and resumed.SupplyPosts.raid_turn(resumed,post)==3)
 resumed.new_campaign()
 resumed.chapter=index;resumed.story_seen.append(token)
 resumed.start_battle()
 assert(resumed.SupplyPosts.raid_turn(resumed,post)==5)

 var panel=VBoxContainer.new();root.add_child(panel)
 editor.selected=index
 var chapter=editor.draft.data.chapters[index]
 var row_index=chapter.outcomes.find_custom(func(beat):return beat.has("supply_raid"))
 editor.build_outcomes(panel,chapter)
 var picker=panel.find_child("OutcomeSupplyRaid%d"%row_index,true,false)
 var turn=panel.find_child("OutcomeSupplyRaidTurn%d"%row_index,true,false)
 assert(picker.get_selected_metadata()=="abbey_medicine" and turn.value==5)
 turn.value=6
 var copy=Draft.new()
 assert(copy.decode(editor.draft.encode()).is_empty() and copy.playtest_problem(index).is_empty())
 assert(copy.compile().content.chapters[index].opening_supply_raids.abbey_medicine.turn==6)
 turn.value=chapter.level.site_scenes.filter(func(site):return site.id==post.id)[0].supply_post.turn
 assert(editor.draft.playtest_problem(index).ends_with("Choose a different raid phase for the supply post."))
 picker.select(0);picker.item_selected.emit(0)
 assert(not chapter.outcomes[row_index].has("supply_raid") and editor.draft.playtest_problem(index).is_empty())
 panel.free()
 print("PASS: the Archive ledger moves the Council War Table raid from three to five, still applies retry pressure, round-trips authoring, and preserves the original order on older active finales")

func medicines_order(canon: Dictionary,index: int,game: Rules) -> bool:
 return Draft.Outcomes.lines(canon.story,index,"opening",game.story_seen).any(func(line):return "real hours on the door" in line.text)
