extends SceneTree

const Draft=preload("res://scripts/campaign_draft.gd")
const Rules=preload("res://scripts/rules.gd")
const Tactics=preload("res://scripts/tactics.gd")
const Settings=preload("res://scripts/campaign_settings.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
const PREVIOUS="13a35f35615a2d036f8ea4591d3ac85e4057bf35717adc265f41ec5104f9772f"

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
 app.settings_path="";app.save_path="/private/tmp/poem-supply-posts-%d.json"%Time.get_ticks_usec()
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
