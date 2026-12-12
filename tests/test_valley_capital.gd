extends SceneTree

const Debug=preload("res://scripts/debug_experiments.gd")
const Rules=preload("res://scripts/rules.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
const Tactics=preload("res://scripts/tactics.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Settings=preload("res://scripts/campaign_settings.gd")

func _initialize():call_deferred("run")

func named_unit(game,id: String) -> Dictionary:
 return game.units.filter(func(unit):return unit.id==id or unit.name==id)[0]

func visit(game,member: Dictionary,id: String) -> Dictionary:
 var site=game.available_site_scenes().filter(func(scene):return scene.id==id)[0]
 var tile=Vector2i(site.position[0],site.position[1])
 assert(game.move_unit(member,tile))
 member.acted=true
 game.complete_site_scene(site)
 assert(game.site_scene_token(site) in game.story_seen)
 return site

func run():
 var app=load("res://main.tscn").instantiate();app.save_path="";app.settings_path=""
 root.add_child(app);await process_frame
 var edition=app.roads_between_campaign()
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"valley_abbey_horn",64037))
 assert(game.board_size()==Vector2i(34,23) and game.objective_position()==Vector2i(30,3))
 assert(game.terrain(Vector2i(17,12))=="=" and game.terrain(Vector2i(13,7))=="+")
 var sera=named_unit(game,"sera")
 var bow=named_unit(game,"Causeway bow")
 assert(game.distance(sera,bow)==3 and game.can_attack(sera,bow) and game.can_attack(bow,sera))

 var missed=Rules.new(edition.content)
 assert(missed.restore_save(JSON.parse_string(JSON.stringify(game.save_data("battle"))))=="battle")
 missed.begin_enemy_phase()
 assert(missed.living("enemy").any(func(unit):return unit.name=="Northern road lancers"))

 app.game=game;app.make_map(false);await process_frame
 var signal_post=app.world.get_node("ValleyLandmarks/AbbeySignal")
 assert(signal_post.get_node("WardSignal").visible and not signal_post.get_node("OpenSignal").visible)
 var horn=visit(game,named_unit(game,"bram"),"abbey_horn")
 app.ValleyBattle.refresh_chapter_signals(app.world,game)
 assert(not signal_post.get_node("WardSignal").visible and signal_post.get_node("OpenSignal").visible)
 assert(not game.enemy_waves.any(func(wave):return wave.unit.name==horn.stop_reserve))
 var harbor=visit(game,named_unit(game,"oren"),"harbor_pilots")
 var reprise=Rules.new(edition.content)
 assert(reprise.restore_save(JSON.parse_string(JSON.stringify(game.save_data("battle"))))=="battle")
 assert(reprise.site_scene_token(horn) in reprise.story_seen and reprise.site_scene_token(harbor) in reprise.story_seen)
 reprise.begin_enemy_phase()
 assert(not reprise.living("enemy").any(func(unit):return unit.name==horn.stop_reserve))
 assert(reprise.enemy_waves.any(func(wave):return wave.unit.name=="Harbor relief"))
 game.advance_chapter();missed.advance_chapter()
 var bridge=Vector2i(25,15)
 assert(game.terrain(bridge)=="=" and missed.terrain(bridge)=="~")
 print("PASS: two approaches to the Valley capital, the three-tile causeway exchange, horn deadline, saved signal and the pilots’ bridge into the Sun Engine")
 verify_countermarch(edition)
 await verify_diverted_outriders(app,edition)
 await Shutdown.dispose(app)
 quit()

func verify_countermarch(edition: Dictionary):
 var game=Rules.new(edition.content);var ai=Tactics.new()
 assert(Debug.start(game,"council_countermarch",69517))
 var vey=named_unit(game,"Dame Vey");var lyra=named_unit(game,"lyra")
 var start=game.pos(vey);var standard=game.objective_position()
 var starting_threats=ai.threatened_tiles(game,vey)
 assert(vey.ai=="retake" and ai.anchored(game,vey) and not game.primary_standard_claimed())
 var inactive=Rules.new(edition.content)
 assert(inactive.import_code(game.export_code("battle"))=="battle")
 inactive.begin_enemy_phase();var inactive_vey=named_unit(inactive,"Dame Vey")
 assert(ai.plan(inactive,inactive_vey).position==start and inactive.pending_phase_scenes().is_empty())
 assert(game.move_unit(lyra,standard) and game.wait_unit(lyra))
 assert(game.primary_standard_claimed() and not ai.anchored(game,vey) and ai.threatened_tiles(game,vey).size()>starting_threats.size())
 assert(game.pending_phase_scenes().is_empty())
 game.begin_enemy_phase()
 assert(game.standard_hold_turn==0 and game.result()=="")
 assert(game.pending_phase_scenes().map(func(scene):return scene.id)==["vey_countermarch"])
 var loaded=Rules.new(edition.content)
 assert(loaded.import_code(game.export_code("battle"))=="battle")
 var response=loaded.pending_phase_scenes()[0]
 loaded.story_seen.append(loaded.phase_scene_token(response))
 assert(loaded.pending_phase_scenes().is_empty())
 var commander=named_unit(loaded,"Dame Vey")
 var march=ai.plan(loaded,commander)
 assert(march.action=="wait" and march.position!=start and loaded.movement_path(commander,march.position).size()>1)
 assert(march.position.distance_to(standard)<start.distance_to(standard))
 ai.apply_plan(loaded,commander,march)
 assert(loaded.pos(commander)==march.position and loaded.at(start)==null and commander.acted)
 var resumed=Rules.new(edition.content)
 assert(resumed.import_code(loaded.export_code("battle"))=="battle")
 assert(resumed.pos(named_unit(resumed,"Dame Vey"))==march.position and resumed.pending_phase_scenes().is_empty())
 var holder=named_unit(resumed,"lyra");var decoy=named_unit(resumed,"recruit_jory")
 var returning=named_unit(resumed,"Dame Vey")
 returning.acted=false;returning.moved=false
 returning.x=36;returning.y=4;decoy.x=36;decoy.y=5;decoy.hp=1
 assert(ai.plan(resumed,returning).target==holder.id)
 holder.y=2
 assert(ai.anchored(resumed,returning) and ai.plan(resumed,returning).position==resumed.pos(returning))
 var legacy=edition.content.duplicate(true)
 legacy.authoring_signature="0b6397c2994956c00f5a46052ec2b8815fbf17981140fa900ccd4c8c7a5620ae"
 legacy.chapters[25].enemies[0].ai="guard"
 legacy.chapters[25].site_scenes=legacy.chapters[25].site_scenes.filter(func(site):return site.id!="abbey_medicine")
 legacy.chapters[25].erase("opening_supply_raids")
 var old=Rules.new(legacy);Draft.prepare_playtest(old,edition.settings,25,69517,0);old.start_battle()
 var migrated=Rules.new(edition.content)
 assert(migrated.import_code(old.export_code("battle"))=="battle")
 holder=named_unit(migrated,"lyra");holder.x=standard.x;holder.y=standard.y
 migrated.begin_enemy_phase();var prior_vey=named_unit(migrated,"Dame Vey")
 assert(prior_vey.ai=="guard" and migrated.pending_phase_scenes().is_empty() and ai.anchored(migrated,prior_vey))
 print("PASS: Vey holds while the council standard stands empty, leaves by a legal path as soon as it is held, targets the bearer before a decoy, and preserves both new and older finale saves")

func verify_diverted_outriders(app,edition: Dictionary):
 var draft=Draft.new();draft.load_roads_between_template()
 var copy=Draft.new();assert(copy.decode(draft.encode()).is_empty() and copy.playtest_problem().is_empty())
 var chapter=copy.index_for("council_roads")
 var beats=copy.data.chapters[chapter].outcomes
 var beat=beats.filter(func(entry):return entry.event=="@raid_counterproof_box")[0]
 var route=beat.reserve_route
 var raid=Rules.Outcomes.token(chapter-1,"@raid_counterproof_box")
 var anchor=Vector2i(31,21);var default_anchor=Vector2i(40,10)
 route.position=[30,20]
 assert(copy.playtest_problem(chapter).contains("passable alternate arrival"))
 route.position=[anchor.x,anchor.y]
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"council_stolen_towpath",21782) and game.turn==6)
 var starts=game.ReserveOrders.diverted_approaches(game)
 assert(starts.has(anchor) and game.pos(starts[anchor].unit)==anchor)
 assert(Settings.preparation_lines(game).any(func(line):return line.contains("Enemy phase 6 at (31, 21)")))
 var saved=game.export_code("battle")
 assert(game.import_code(saved)=="battle" and game.ReserveOrders.diverted_approaches(game).has(anchor))
 var unsupported=game.save_data("battle",false).duplicate(true)
 unsupported.story_seen.erase(raid)
 assert(not game.valid_save(unsupported))
 var misplaced=game.save_data("battle",false).duplicate(true)
 var moved=misplaced.enemy_waves.filter(func(wave):return wave.unit.name=="East terrace outriders")[0]
 moved.unit.x-=2
 assert(not game.valid_save(misplaced))
 assert(game.terrain(Vector2i(25,18))=="~")

 app.game=game;app.make_map(false);app.show_battle()
 assert(app.markers.has_node("CrossingReserveApproaches"))
 app.toggle_field_map()
 assert(app.field_map.reserve_approaches==[anchor])
 app.field_map.tile_pressed.emit(anchor)
 assert(app.terrain_card.tile==anchor and app.terrain_card.dialogue.text.contains("East terrace outriders\nEnemy phase 6\nWaits on arrival"))
 var jory=named_unit(game,"recruit_jory")
 var ferry=game.Ferries.travel(game,jory).site
 assert(game.pos(jory)==Vector2i(29,16) and game.Ferries.dock(game,ferry)==Vector2i(29,16))
 assert(game.rewind.use(game) and game.ReserveOrders.diverted_approaches(game).has(anchor))
 assert(game.Ferries.dock(game,ferry)==Vector2i(29,21))
 assert(not game.Ferries.travel(game,named_unit(game,"recruit_jory")).is_empty())
 game.begin_enemy_phase()
 var outriders=named_unit(game,"East terrace outriders")
 assert(game.pos(outriders)==anchor and game.reserve_waiting(outriders) and game.ReserveOrders.diverted_approaches(game).is_empty())
 assert(game.import_code(game.export_code("battle"))=="battle")

 var ordinary=Rules.new(edition.content)
 ordinary.chapter=chapter;ordinary.story_seen.append(raid)
 ordinary.start_battle()
 assert(ordinary.enemy_waves.all(func(wave):return wave.unit.name!="East terrace outriders"))
 var previous=edition.content.duplicate(true)
 previous.authoring_signature="2fff24639ad9650d09428b5d31fb2788c0203d9d0b03d2c0085af280fe88a3dd"
 previous.chapters[chapter].erase("reserve_routes")
 previous.chapters[chapter].site_scenes=previous.chapters[chapter].site_scenes.filter(func(site):return site.id!="abbey_medicine")
 previous.chapters[chapter].erase("opening_supply_raids")
 var old=Rules.new(previous);Draft.prepare_playtest(old,edition.settings,chapter,22727,0)
 old.trials.flags.hard_campaign=true;old.story_seen.append(raid);old.start_battle()
 var migrated=Rules.new(edition.content)
 assert(migrated.import_code(old.export_code("battle"))=="battle")
 var pending=migrated.enemy_waves.filter(func(wave):return wave.unit.name=="East terrace outriders")[0]
 assert(migrated.pos(pending.unit)==default_anchor and migrated.ReserveOrders.diverted_approaches(migrated).is_empty())

 app.campaign_draft=copy;app.campaign_editor_chapter=chapter;app.show_campaign_editor("title")
 var editor=app.campaign_editor
 editor.book.current_tab=editor.book.get_tab_idx_from_control(editor.find_child("Story",true,false))
 await process_frame
 var index=beats.find(beat)
 var picker=editor.find_child("OutcomeReserveRoute%d"%index,true,false)
 var coordinate=editor.find_child("OutcomeReserveTile_%d_0"%index,true,false)
 assert(picker.is_visible_in_tree() and picker.get_selected_metadata()==route.name and coordinate.value==anchor.x)
 coordinate.value=32
 assert(route.position[0]==32 and copy.playtest_problem(chapter).is_empty())
 var redesigned=copy.compile().content.chapters[chapter]
 assert(Rules.ReserveOrders.alternate_arrival(redesigned,route.name,[raid]).position==[32,21])
 var turn=editor.find_child("OutcomeReserveTurn%d"%index,true,false)
 assert(turn.is_visible_in_tree() and turn.value==0)
 turn.value=7
 assert(route.turn==7 and copy.playtest_problem(chapter).is_empty())
 var retimed=Rules.new(copy.compile().content)
 retimed.chapter=chapter
 retimed.story_seen.append(raid)
 retimed.trials.flags.hard_campaign=true
 retimed.start_battle()
 assert(retimed.ReserveOrders.diverted_approaches(retimed)[Vector2i(32,21)].turn==7)
 var mixed=retimed.save_data("battle",false).duplicate(true)
 mixed.enemy_waves.filter(func(wave):return wave.unit.name==route.name)[0].turn=6
 assert(not retimed.valid_save(mixed))
 turn.value=0
 assert(not route.has("turn"))
 print("PASS: the stolen plate sends the phase-six outriders to the ferry approach, visible on the chart and editable, with rewind and existing deployments preserved")
