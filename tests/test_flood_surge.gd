extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Editor=preload("res://scripts/campaign_editor.gd")
func _initialize():call_deferred("run")

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 var copy=Draft.new();assert(copy.decode(draft.encode()).is_empty())
 var level=copy.data.chapters[13].level
 assert(copy.playtest_problem().is_empty(),copy.playtest_problem())
 var bad=level.duplicate(true);bad.flood.tiles.append([6,7])
 assert(not copy.map_structure_problem(bad).is_empty())
 bad=level.duplicate(true);bad.flood.interval=0;assert(not copy.map_structure_problem(bad).is_empty())
 bad=level.duplicate(true);bad.flood.tiles=[[9,0]];assert(not copy.battle_problem(bad).is_empty())
 var app=load("res://main.tscn").instantiate();app.settings_path="";root.add_child(app);await process_frame
 var content=app.roads_between_campaign().content
 var game=Rules.new(content);game.chapter=13;game.start_battle()
 var ally=game.living("player")[0];var foe=game.living("enemy")[1]
 ally.x=7;ally.y=7;foe.x=8;foe.y=7;foe.hp=3
 var previous=ally.hp
 var old=game.save_data("battle").duplicate(true)
 old.campaign_id="64dec18bef5d9504e98d447b443bea1bf3a962da743effbeaefd9b2f64864c18";old.trials.flags.erase("flood_surges")
 var fresh=Rules.new(content);assert(fresh.restore_save(old)=="battle" and not fresh.Flood.active(fresh))
 game.turn=2;game.begin_enemy_phase();game.next_player_turn()
 assert(ally.hp==previous and foe.hp==3 and game.last_surge.is_empty())
 game.trials.flags.flood_surges=true
 assert(game.Flood.next_surge(game.info().flood,game.turn)==5)
 game.turn=5;game.begin_enemy_phase()
 var before=JSON.parse_string(JSON.stringify(game.save_data("battle")))
 assert(fresh.restore_save(before)=="battle" and fresh.phase=="enemy")
 fresh.next_player_turn();assert(fresh.last_surge.losses[ally.id]==6)
 var passenger=game.living("player")[1];var sheltered=passenger.hp
 passenger.carried_by=ally.id;passenger.paired=true;passenger.x=ally.x;passenger.y=ally.y
 game.next_player_turn()
 assert(game.last_surge.losses[ally.id]==6 and game.last_surge.losses[foe.id]==2)
 assert(ally.hp==previous-6 and foe.hp==1 and passenger.hp==sheltered and not game.last_surge.losses.has(passenger.id))
 check_enemy_footing(content)
 var after=JSON.parse_string(JSON.stringify(fresh.save_data("battle")))
 var resumed=Rules.new(content);assert(resumed.restore_save(after)=="battle" and resumed.turn==6)
 assert(resumed.living("player")[0].hp==previous-6)
 assert(game.Flood.next_surge(game.info().flood,6)==8)
 app.game=fresh;app.game.turn=5;app.make_map();app.show_battle()
 assert(app.markers.get_node_or_null("FloodMarks")!=null)
 var locate=app.side.find_child("FloodForecast",true,false)
 assert(locate!=null and app.side.find_child("FloodExposure",true,false).text.contains(ally.name))
 locate.pressed.emit();assert(app.cursor_tile==Vector2i(6,7) and app.terrain_card.detail.text.contains("High water"))
 var visible=app.MapOverlay.surge_crests(app.markers,app.game.last_surge.tiles,app.map_height)
 assert(visible.size()==game.Flood.points(game.info().flood).size())
 assert(visible.all(func(crest):return crest.mesh.get_surface_count()==1))
 app.show_campaign_editor("title");var editor=app.campaign_editor
 editor.draft=copy;editor.selected=13;editor.active_tab=0;editor.brush=Editor.FLOODPLAIN;editor.rebuild()
 assert(editor.find_child("EditorFlood",true,false).button_pressed)
 assert(editor.find_child("EditorBrush",true,false).get_selected_metadata()=="Floodplain")
 var hazard=editor.find_child("EditorHazardKind",true,false)
 assert(hazard.selected==0)
 var current=editor.find_child("EditorFloodCurrent",true,false)
 assert(current.get_selected_metadata()=="")
 var east=1+game.Flood.CURRENTS.keys().find("east")
 current.select(east);current.item_selected.emit(east)
 var flowing=Draft.new();assert(flowing.decode(copy.encode()).is_empty() and flowing.playtest_problem().is_empty())
 assert(game.Flood.current(flowing.data.chapters[13].level)==Vector2i.RIGHT)
 bad=level.duplicate(true);bad.flood.current="downstream"
 assert(not copy.map_structure_problem(bad).is_empty())
 hazard.select(1);hazard.item_selected.emit(1)
 var steam=Draft.new();assert(steam.decode(copy.encode()).is_empty() and steam.data.chapters[13].level.flood.kind=="steam")
 assert(not steam.data.chapters[13].level.flood.has("current") and editor.find_child("EditorFloodCurrent",true,false)==null)
 hazard=editor.find_child("EditorHazardKind",true,false)
 hazard.select(0);hazard.item_selected.emit(0)
 assert(not level.flood.has("kind"))
 editor.edit_tile(Vector2i(7,7),true)
 assert(Vector2i(7,7) not in game.Flood.points(level.flood))
 editor.edit_tile(Vector2i(7,7),false);assert(Vector2i(7,7) in game.Flood.points(level.flood))
 await verify_upper_sluice(app,copy,content)
 await verify_alternate_opening(app,copy,content)
 await verify_current_presentation(app,content)
 await preload("helpers/game_shutdown.gd").dispose(app);await process_frame
 print("PASS: two-bank flood forecast, both armies, exposed and carried units, nonlethal damage, checkpoints on both sides of the surge, editor brush, map ripples and phase warning")
 quit()

func verify_current_presentation(app,content):
 var game=Rules.new(content)
 var debug=preload("res://scripts/debug_experiments.gd")
 for skip in [false,true]:
  assert(debug.start(game,"pale_tailrace_brake",Rules.DEFAULT_COMBAT_SEED))
  app.game=game;app.make_map();app.show_battle()
  app.busy=true;app.phase_skip=false
  var wide=app.map_navigation.capture_view()
  var hint=app.battle_hint.text
  game.begin_enemy_phase();game.next_player_turn()
  assert(game.last_surge.shifts.size()==2)
  var settled=game.save_data("battle").duplicate(true)
  if skip:skip_current_during_pan(app)
  await app.present_surge(game.last_surge)
  await process_frame
  assert(not app.skip_combat and app.map_navigation.capture_view()==wide and app.battle_hint.text==hint)
  for shift in game.last_surge.shifts:
   assert(app.unit_nodes[shift.id].position==app.map_position(shift.to))
  assert(app.markers.get_node_or_null("SurgeCrest")==null and game.save_data("battle")==settled)
  app.busy=false
 print("PASS: ordinary and skipped current presentations restore the tactical camera and land both allies on the committed tiles")

func skip_current_during_pan(app):
 await create_timer(.06).timeout
 app.skip_combat=true

func check_enemy_footing(content):
 var game=Rules.new(content);game.chapter=13;game.start_battle()
 var foe=game.living("enemy").filter(func(unit):return unit.weapon=="axe")[0]
 var ally=game.living("player")[0]
 game.units=[ally,foe];game.info().objective="rout";game.info().flood.tiles=[[11,7]]
 ally.x=12;ally.y=7;foe.x=11;foe.y=7;game.turn=2;game.begin_enemy_phase()
 var tactics=preload("res://scripts/tactics.gd").new()
 var fair=tactics.plan(game,foe);assert(fair.action=="attack" and fair.position==Vector2i(11,7))
 game.trials.flags.flood_surges=true
 var wet=tactics.plan(game,foe);assert(wet.action=="attack" and wet.position!=Vector2i(11,7))

func verify_upper_sluice(app,draft,content):
 var game=Rules.new(content)
 var debug=preload("res://scripts/debug_experiments.gd")
 assert(debug.start(game,"aqueduct_sluice",Rules.DEFAULT_COMBAT_SEED))
 var control=game.Flood.stop_position(game.info())
 var sluice=game.site_events_at(control)[0]
 var bram=game.living("player").filter(func(unit):return unit.id=="bram")[0]
 var lyra=game.living("player").filter(func(unit):return unit.id=="lyra")[0]
 var old=game.save_data("battle").duplicate(true)
 old.campaign_id="2764805df53115d283ea527228931161d41cb4dfa52ce40238f6c112f165d58e"
 var checkpoint=Rules.new(content);assert(checkpoint.restore_save(old)=="battle")
 assert(game.Flood.imminent(game) and game.reachable(bram).has(control))
 app.game=game;app.make_map();app.show_battle();await process_frame
 var locate=app.side.find_child("LocateFloodControl",true,false)
 assert(locate!=null and app.markers.has_node("FloodMarks"))
 locate.pressed.emit();assert(app.cursor_tile==control and "Stop surges" in app.terrain_card.dialogue.text)
 var valve=app.world.get_node("SluiceValve/Handle")
 assert(is_equal_approx(valve.rotation.z,.27))
 assert(game.move_unit(bram,control) and game.complete_site_scene(sluice).is_empty(),"Movement alone leaves the sluice closed")
 bram.acted=true
 assert(game.complete_site_scene(sluice).diverted and not game.Flood.active(game))
 app.scenery.AqueductReservoir.refresh_sluice(app.world,game);app.show_battle();await process_frame
 assert(is_equal_approx(valve.rotation.z,-1.02) and not app.markers.has_node("FloodMarks"))
 assert(app.side.find_child("LocateFloodControl",true,false)==null and "Water diverted" in app.terrain_card.dialogue.text)
 var copy=Rules.new(content);assert(copy.import_code(game.export_code("battle"))=="battle" and not copy.Flood.active(copy))
 var story=draft.compile().story
 var early=game.Outcomes.lines(story,7,"closing",game.story_seen).back().text
 var late=game.Outcomes.lines(story,7,"closing",checkpoint.story_seen).back().text
 assert("bake before dark" in early and "climbs to the aqueduct" in late)
 var health=lyra.hp
 game.begin_enemy_phase();game.next_player_turn()
 checkpoint.begin_enemy_phase();checkpoint.next_player_turn()
 assert(game.last_surge.is_empty() and lyra.hp==health and checkpoint.last_surge.losses.lyra==6)
 game.start_battle();assert(game.Flood.active(game),"The sluice can be operated on a fresh attempt")
 var original=draft.data.chapters[7].level
 var malformed=original.duplicate(true);malformed.flood.stop_scene="lost_control"
 assert("flood stop" in draft.battle_problem(malformed))
 var bad=original.duplicate(true);bad.flood.stop_scene=1
 assert("tile scene" in draft.map_structure_problem(bad))
 app.show_campaign_editor("title")
 var editor=app.campaign_editor
 editor.draft=draft;editor.selected=7;editor.active_tab=0;editor.rebuild();await process_frame
 var selector=editor.find_child("EditorFloodStop",true,false)
 assert(selector.get_selected_metadata()=="upper_sluice")
 selector.select(0);selector.item_selected.emit(0)
 assert(not original.flood.has("stop_scene"))
 var sluice_index=-1
 for index in range(selector.item_count):
  if selector.get_item_metadata(index)=="upper_sluice":sluice_index=index;break
 assert(sluice_index>=0)
 selector.select(sluice_index);selector.item_selected.emit(sluice_index)
 assert(original.flood.stop_scene=="upper_sluice" and draft.playtest_problem().is_empty())
 print("PASS: the upper sluice extinguishes a scheduled surge through a saved action, restores its state after reload, resets on deployment, selects both closing scenes and is editable")

func verify_alternate_opening(app,draft,content):
 var index=draft.index_for("chapter_10")
 var level=draft.data.chapters[index].level
 var outcomes=draft.data.chapters[index].outcomes
 var branch=outcomes.find_custom(func(outcome):return outcome.event=="mirror_log")
 assert(branch>=0)
 var beat=outcomes[branch]
 assert(beat.hazard_turn==6)
 app.show_campaign_editor("title")
 var editor=app.campaign_editor
 editor.draft=draft;editor.selected=index;editor.active_tab=2;editor.rebuild();await process_frame
 var phase=editor.find_child("OutcomeHazardTurn%d"%branch,true,false)
 assert(phase!=null and phase.visible and phase.value==6)
 phase.value=level.flood.first
 assert(draft.route_link_problem(index)=="Choose a different first phase for the hazard.")
 phase.value=0
 assert(not beat.has("hazard_turn") and draft.route_link_problem(index).is_empty())
 phase.value=5
 var copy=Draft.new();assert(copy.decode(draft.encode()).is_empty() and copy.playtest_problem().is_empty())
 var game=Rules.new(copy.compile().content)
 game.chapter=index;game.trials.flags.steam_vents=true
 game.story_seen.append(game.Outcomes.token(index-1,"mirror_log"));game.start_battle()
 assert(game.Flood.due_phase(game)==5)
 app.game=game
 assert("enemy phase 5" in app.mission_brief(game.info()))
 var legacy=Rules.new(content);legacy.chapter=index;legacy.trials.flags.steam_vents=true;legacy.start_battle()
 var earlier_layout="651615ff5c80553f7cff824baf448322eb64237c50c6b6be1fa4e064b8c84f77"
 legacy.content.chapters=legacy.chapters_for_save(legacy.save_data("battle").merged({"layout_signature":earlier_layout},true))
 legacy.start_battle()
 var old=legacy.save_data("battle").duplicate(true)
 old.campaign_id="bedadf70b02c47965765e0e5ae0cdba388d56b5cb8d7a9df68cc8c0513214bbb"
 old.layout_signature=earlier_layout
 old.erase("rewind")
 var resumed=Rules.new(content)
 assert(resumed.restore_save(old)=="battle" and not resumed.Flood.active(resumed) and not resumed.info().has("opening_hazard"))
 print("PASS: the editor authors, validates and transfers a first-phase branch; the war council reads it, and an older Reddeep battle retains its former schedule")
