extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Tactics=preload("res://scripts/tactics.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
func _initialize():call_deferred("run")

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 var imported=Draft.new();assert(imported.decode(draft.encode()).is_empty())
 assert(imported.playtest_problem().is_empty(),imported.playtest_problem())
 var edition=imported.compile();var game=Rules.new(edition.content);game.chapter=17;game.start_battle()
 var station=game.info().site_scenes.filter(func(site):return site.has("siege"))[0]
 var crew=game.living("player")[0];var foe=game.living("enemy")[1]
 crew.x=9;crew.y=4;foe.x=13;foe.y=4
 assert(game.Bells.station(game,crew).is_empty() and game.Bells.fire(game,crew,foe).is_empty())
 game.trials.flags.siege_bells=true;game.trials.flags.durability=true
 assert(game.Bells.station(game,crew)==station)
 for distance in [2,3,6,7]:
  foe.x=9-distance
  assert((foe in game.Bells.targets(game,crew,station))==(distance in [3,6]))
 foe.x=13;var hp=foe.hp;var dmg=game.Bells.damage(game,foe);var rng=game.rng.state
 var hit=game.Bells.fire(game,crew,foe)
 assert(hit.size()==1 and hit[0].first_ring and hp-foe.hp==dmg and crew.acted and game.rng.state==rng and not crew.has("weapon_uses"))
 assert(game.Bells.remaining(game,station)==1 and game.Bells.fire(game,crew,foe).is_empty())
 assert(Draft.Outcomes.lines(edition.story,18,"opening",game.story_seen).any(func(line):return "cracked lantern" in line.text))
 var state=JSON.parse_string(JSON.stringify(game.save_data("battle")))
 var resumed=Rules.new(edition.content);assert(resumed.restore_save(state)=="battle" and resumed.Bells.remaining(resumed,station)==1)
 var bad=state.duplicate(true);bad.bell_uses[station.id]=6;assert(not game.valid_save(bad))
 game.begin_enemy_phase()
 var patient=game.living("player")[1];var partner=game.living("player")[2]
 crew.x=6;crew.y=2;patient.x=5;patient.y=4
 foe.x=9;foe.y=4;foe.ai="guard";foe.acted=false
 game.trials.flags.partner_guard=true;game.trials.flags.pair_up=true
 partner.carried_by=patient.id;partner.paired=true;partner.braced=true;partner.x=patient.x;partner.y=patient.y
 var before=patient.hp;hit=game.Bells.fire(game,foe,patient)
 assert(hit.size()==1 and not hit[0].first_ring and hit[0].guard_id==partner.id and patient.hp==before)
 assert(game.Bells.remaining(game,station)==0 and game.Bells.station(game,foe).is_empty())
 game.start_battle();assert(game.Bells.remaining(game,station)==2)
 check_commander_reserve(edition.content)
 check_tactics(game,station)
 check_windlass(edition.content)
 await check_preview(edition.content)
 print("PASS: two shared siege charges, crew control for both armies, legal ranges, guarded and forecast damage, casualties, AI move and ring, save and story continuity, editor and map fixture")
 quit()

func check_commander_reserve(content):
 var game=Rules.new(content);game.chapter=17
 game.trials.flags.siege_bells=true;game.trials.flags.commander_reserves=true
 game.start_battle()
 var crew=game.living("player")[0];var commander=game.living("enemy")[0]
 crew.x=9;crew.y=4;commander.x=13;commander.y=4
 commander.hp=1;commander.reserve_health=4
 var first=game.Bells.fire(game,crew,commander)
 assert(first.size()==1 and first[0].damage==1 and first[0].reserve_health==4 and first[0].remaining==4)
 assert(commander.hp==4 and not commander.has("reserve_health"))
 crew.acted=false
 var second=game.Bells.fire(game,crew,commander)
 assert(second.size()==1 and not second[0].has("reserve_health") and second[0].remaining==0)
 print("PASS: a lethal siege shot spends only the reserve; the next shot can defeat the commander")

func check_tactics(game,site):
 var foe=game.living("enemy")[0];var ally=game.living("player")[0]
 game.units=[foe,ally];game.phase="enemy"
 foe.x=8;foe.y=4;foe.ai="pursue";foe.move=1
 ally.x=5;ally.y=4;ally.hp=1
 game.info().objective="rout";game.death_door=true
 var ai=Tactics.new()
 assert(ai.threatened_tiles(game,foe).has(game.pos(ally)))
 var choice=ai.plan(game,foe)
 assert(choice.action=="siege" and choice.position==game.Bells.point(site))
 var hits=ai.apply_plan(game,foe,choice)
 assert(hits.size()==1 and hits[0].remaining==0 and game.DeathDoor.downed(ally) and foe.acted)
 game.bell_uses[site.id]=2;assert(not ai.threatened_tiles(game,foe).has(Vector2i(5,4)))

func check_windlass(content: Dictionary):
 var game=Rules.new(content)
 assert(Debug.start(game,"beacon_windlass",Rules.DEFAULT_COMBAT_SEED))
 var site=game.Bells.active(game)[0]
 assert(game.Bells.is_windlass(site) and game.Bells.range_for(site)==Vector2i(4,8))
 var tile=game.Bells.point(site)
 var tem=game.living("player").filter(func(unit):return unit.id=="recruit_tem")[0]
 var lyra=game.living("player").filter(func(unit):return unit.id=="lyra")[0]
 var watcher=game.living("enemy").filter(func(unit):return unit.name=="High path watcher")[0]
 assert(game.Bells.crew_stations(game,lyra).is_empty() and game.Bells.targets(game,lyra,site).is_empty())
 assert(game.move_unit(tem,tile) and game.Bells.station(game,tem)==site)
 for distance in [3,4,8,9]:
  var enemy_probe=watcher.duplicate(true);enemy_probe.x=tile.x+distance;enemy_probe.y=tile.y
  assert(game.Bells.reaches(game,site,enemy_probe)==(distance in [4,8]))
 assert(watcher in game.Bells.targets(game,tem,site))
 assert(game.Bells.damage(game,watcher,site)==19-game.combat_defense(watcher,false)-game.defensive_terrain(watcher,game.pos(watcher)).cover)
 var wear=game.Wear.remaining(game,tem,game.item_for(tem))
 var hit=game.Bells.fire(game,tem,watcher)
 assert(hit.size()==1 and hit[0].emplacement_kind==game.Bells.WINDLASS and hit[0].first_ring)
 assert(tem.acted and game.Wear.remaining(game,tem,game.item_for(tem))==wear and game.Bells.remaining(game,site)==0)
 var saved=Rules.new(content)
 assert(saved.import_code(game.export_code("battle"))=="battle" and saved.Bells.active(saved).is_empty())
 assert(saved.rewind.use(saved) and saved.Bells.remaining(saved,site)==1)
 assert(saved.site_scene_token(site) not in saved.story_seen)

 assert(Debug.start(game,"beacon_windlass",Rules.DEFAULT_COMBAT_SEED))
 watcher=game.living("enemy").filter(func(unit):return unit.name=="High path watcher")[0]
 lyra=game.living("player").filter(func(unit):return unit.id=="lyra")[0]
 game.units=[watcher,lyra];game.phase="enemy"
 watcher.x=4;watcher.y=4;watcher.ai="pursue";watcher.move=1
 lyra.x=12;lyra.y=5;lyra.hp=1
 var tactics=Tactics.new()
 assert(tactics.threatened_tiles(game,watcher).has(game.pos(lyra)))
 var order=tactics.plan(game,watcher)
 assert(order.action=="siege" and order.position==tile)
 assert(tactics.apply_plan(game,watcher,order)[0].emplacement_kind==game.Bells.WINDLASS)
 assert(not tactics.threatened_tiles(game,watcher).has(game.pos(lyra)))
 print("PASS: West Beacon windlass checks bow crew, four-to-eight-tile reach, physical damage, shared bolt, enemy plan, save and recall")

func check_preview(content):
 var workspace=OS.get_environment("POEM_SIEGE_TEST_WORKSPACE")
 if workspace.is_empty():workspace="/private/tmp"
 var app=load("res://main.tscn").instantiate();app.settings_path=""
 app.save_path=workspace.path_join("poem-test-siege-%d.json"%OS.get_process_id())
 root.add_child(app);await process_frame
 app.game=Rules.new(content);app.game.chapter=17;app.game.trials.flags.siege_bells=true
 app.game.start_battle();var crew=app.game.living("player")[0];crew.x=9;crew.y=4
 app.selected=crew;app.make_map();app.show_battle()
 assert(app.world.get_node_or_null("TideBell_quay_sounder")!=null and app.markers.get_node_or_null("SiegeTargets")!=null)
 var open=app.side.find_children("*","Button",true,false).filter(func(b):return b.text=="Quay sounder · 2 charges")
 assert(open.size()==1 and not open[0].disabled);open[0].pressed.emit()
 assert(app.screen=="siege_bell" and app.ui.find_children("*","Button",true,false).any(func(b):return b.text.begins_with("Ring for ")))
 assert(app.sfx_streams["tide-bell"].get_length()>1)
 await check_emplacement_score(app,"Ring for ")
 assert(Debug.start(app.game,"beacon_windlass",Rules.DEFAULT_COMBAT_SEED))
 app.selected=app.game.living("player").filter(func(unit):return unit.id=="recruit_tem")[0]
 assert(app.game.move_unit(app.selected,Vector2i(5,4)))
 app.make_map();app.show_battle()
 assert(app.world.has_node("WatchWindlass_north_rail_windlass/BoltGuide") and app.markers.has_node("SiegeTargets"))
 var windlass=app.side.find_children("*","Button",true,false).filter(func(b):return b.text=="North rail windlass · 1 bolt")
 assert(windlass.size()==1 and not windlass[0].disabled);windlass[0].pressed.emit()
 assert(app.screen=="siege_bell" and app.ui.find_children("*","Button",true,false).any(func(b):return b.text.begins_with("Fire at High path watcher")))
 await check_emplacement_score(app,"Fire at High path watcher")
 app.campaign_draft=Draft.new();app.campaign_draft.load_roads_between_template()
 app.campaign_editor_chapter=app.campaign_draft.index_for("beacon")
 app.show_campaign_editor("title");await process_frame
 var editor=app.campaign_editor
 assert(editor.open_story_source("north_rail_windlass")=="EditorTileScene")
 var type=editor.find_child("EditorSiegeKind",true,false)
 var site=editor.level().site_scenes[editor.selected_site_scene]
 assert(type.selected==1)
 type.item_selected.emit(0)
 assert(not site.siege.has("kind") and site.siege.name=="North rail windlass")
 editor.find_child("EditorSiegeKind",true,false).item_selected.emit(1)
 assert(Rules.Bells.is_windlass(site) and app.campaign_draft.playtest_problem().is_empty())
 await preload("helpers/game_shutdown.gd").dispose(app);await process_frame

func check_emplacement_score(app,prefix: String):
 app.music.play();await process_frame
 var pair=app.score
 var decoder=app.music.get_stream_playback()
 var command=app.ui.find_children("*","Button",true,false).filter(func(button):return button.text.begins_with(prefix))[0]
 assert(decoder!=null and app.music_target==0.0)
 command.pressed.emit()
 var peak=-80.0
 var deadline=Time.get_ticks_msec()+10000
 while app.busy and Time.get_ticks_msec()<deadline:
  await process_frame
  assert(app.music.get_stream_playback()==decoder and app.score==pair and not app.stage.visible)
  peak=maxf(peak,pair.get_sync_stream_volume(1))
  if app.screen=="dialogue":
   assert(app.music_target==0.0)
   app.finish_dialogue()
  if is_instance_valid(app.reward_panel):app.reward_panel.request_continue()
 assert(not app.busy and peak>-12 and app.music_target==0.0)
 await create_timer(.55).timeout
 assert(app.music.get_stream_playback()==decoder and pair.get_sync_stream_volume(1)<-50)
 print("PASS: %s reaches Ablaze on the map and returns to Calm on the same decoder"%prefix.strip_edges())
