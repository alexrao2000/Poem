extends SceneTree

const Draft=preload("res://scripts/campaign_draft.gd")
const Rules=preload("res://scripts/rules.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Shutdown=preload("res://tests/helpers/game_shutdown.gd")
const LANDING=Vector2i(12,7)
const PAINTER=Vector2i(11,7)
const RECRUIT="recruit_sable"
const PREVIOUS="0849374725fba01ddd50dcaef73b9f4111efa3c2ecfdc629edbd58d182d57414"
const BEFORE_SABLE_VISIT="aac64a43332069e1032ad9f9d6fb87ca42be470b876cea0bdfc93db962d73582"

func _initialize():call_deferred("run")

func prepare(content: Dictionary):
 var game=Rules.new(content)
 assert(Debug.start(game,"lowwater_allied_reserve",4448))
 return game

func cut_painter(game):
 var oren=game.at(PAINTER)
 assert(oren.id=="oren" and game.wait_unit(oren))
 var site=game.pending_site_scenes().filter(func(scene):return scene.id=="ferry_painter")[0]
 assert(game.complete_site_scene(site).intercepted=="Dike raider")

func next_phase(game):
 game.begin_enemy_phase()
 game.next_player_turn()

func verify_rules(content: Dictionary):
 var game=prepare(content)
 assert(game.AllyReserves.pending(game).size()==1)
 next_phase(game)
 assert(game.turn==2 and game.at(LANDING)==null and game.last_ally_arrivals.is_empty())
 cut_painter(game)
 var blocker=game.standing_company().filter(func(unit):return unit.id=="ivo")[0]
 blocker.x=LANDING.x;blocker.y=LANDING.y
 next_phase(game)
 assert(game.at(LANDING)==blocker and game.last_ally_arrivals.is_empty())
 assert(game.AllyReserves.status(game,game.AllyReserves.pending(game)[0])==game.AllyReserves.OCCUPIED)
 assert(game.move_unit(blocker,Vector2i(12,8)))
 game.trials.flags.sacrifice_cost=true
 game.trials.injuries[RECRUIT]=game.chapter
 next_phase(game)
 var sable=game.at(LANDING)
 assert(sable.id==RECRUIT and game.can_act(sable))
 assert(sable.recovering and sable.hp<sable.max_hp and sable.potions==game.trials.sacrifice_tuning.tonics)
 var restored=Rules.new(content)
 assert(restored.import_code(game.export_code("battle"))=="battle")
 var renewed=restored.at(LANDING)
 assert(renewed.id==RECRUIT and restored.can_act(renewed) and restored.AllyReserves.pending(restored).is_empty())
 assert(restored.move_unit(renewed,Vector2i(12,8))==false)
 assert(restored.move_unit(renewed,Vector2i(12,6)))
 assert(restored.rewind.use(restored) and restored.at(LANDING).id==RECRUIT)
 next_phase(restored)
 assert(restored.units.filter(func(unit):return unit.id==RECRUIT).size()==1 and restored.last_ally_arrivals.is_empty())
 var fallen=restored.at(LANDING)
 fallen.hp=0;restored.commit_casualties()
 next_phase(restored)
 assert(restored.AllyReserves.pending(restored).is_empty() and fallen.hp==0 and RECRUIT in restored.lost_ids())
 print("PASS: a signal and a clear landing bring a ready, correctly supplied reserve, and save or recall never duplicates her.")

func verify_opening_and_updates(content: Dictionary):
 var game=prepare(content)
 var initial=game.save_data("battle").duplicate(true)
 initial.campaign_id=PREVIOUS;initial.rewind.opening.campaign_id=PREVIOUS
 initial.trials.flags.erase("ally_reserves");initial.rewind.opening.trials.flags.erase("ally_reserves")
 var restored=Rules.new(content)
 assert(restored.restore_save(initial)=="battle" and not restored.trials.flags.ally_reserves)
 assert(restored.AllyReserves.pending(restored).is_empty())
 game.deployed.append(RECRUIT);game.start_battle()
 assert(game.units.any(func(unit):return unit.id==RECRUIT))
 assert(game.AllyReserves.pending(game).is_empty())
 var fatigued=prepare(content)
 fatigued.trials.flags.fatigue=true
 var sable=fatigued.roster.filter(func(unit):return unit.id==RECRUIT)[0]
 sable.fatigue=fatigued.Fatigue.limit(sable)
 assert(fatigued.AllyReserves.pending(fatigued).is_empty())
 var too_late=prepare(content)
 cut_painter(too_late)
 too_late.turn=int(too_late.info().turn_limit)
 next_phase(too_late)
 assert(too_late.result()=="victory" and too_late.last_ally_arrivals.is_empty())
 print("PASS: the preceding version’s save still opens. Deployed recruits, resting recruits and battles already won cannot trigger a reserve arrival.")

func verify_ferry_visit(content: Dictionary):
 var game=prepare(content)
 var default_scene=game.site_events_at(PAINTER)[0]
 assert(game.wait_unit(game.at(PAINTER)) and game.site_scene_lines(default_scene)==default_scene.lines)
 game=prepare(content)
 game.deployed[game.deployed.find("oren")]=RECRUIT
 var recruit=game.roster.filter(func(unit):return unit.id==RECRUIT)[0]
 game.units[game.units.find(game.at(PAINTER))]=game.battle_copy(recruit,PAINTER)
 game.rewind.begin_phase(game)
 var before=game.save_data("battle")
 before.campaign_id=BEFORE_SABLE_VISIT
 before.rewind.opening.campaign_id=BEFORE_SABLE_VISIT
 var restored=Rules.new(content)
 assert(restored.restore_save(before)=="battle" and restored.at(PAINTER).id==RECRUIT)
 assert(restored.rewind.opening.campaign_id==content.authoring_signature)
 var site=restored.site_events_at(PAINTER)[0]
 assert(restored.wait_unit(restored.at(PAINTER)) and restored.site_visitor(site).id==RECRUIT)
 var lines=restored.site_scene_lines(site)
 assert(lines==site.personal_visit.lines and lines[1].speaker==RECRUIT and "red post" in lines[1].text)
 assert(restored.complete_site_scene(site).intercepted=="Dike raider")
 assert(restored.site_scene_seen(site) and restored.AllyReserves.pending(restored).is_empty())
 assert(restored.rewind.use(restored) and not restored.site_scene_seen(site) and not restored.at(PAINTER).acted)
 print("PASS: Sable’s personal ferry visit and Oren’s default dialogue share the interception. A previous release’s save and Phase Recall both survive the update.")

func verify_map(app,content: Dictionary,skip: bool):
 var game=prepare(content)
 app.game=game;app.make_map();app.show_battle()
 var badge=app.side.get_node("AlliedReserve_"+RECRUIT)
 assert(badge.text=="Sable · Awaiting signal" and app.markers.has_node("AlliedLanding"))
 badge.pressed.emit()
 assert(app.cursor_tile==LANDING)
 cut_painter(game)
 app.show_battle()
 assert(app.side.get_node("AlliedReserve_"+RECRUIT).text=="Sable · Player phase 2")
 app.end_turn()
 var deadline=Time.get_ticks_msec()+15000
 var concealed=false
 var stepped=false
 var dialogue_after_entry=false
 while (app.busy or app.screen=="dialogue") and Time.get_ticks_msec()<deadline:
  if app.screen=="dialogue":
   if game.phase=="player" and game.at(LANDING)!=null:
    assert(stepped and app.pending_ally_entries.is_empty())
    dialogue_after_entry=true
   app.finish_dialogue()
  if app.phase_banner_active and game.phase=="enemy":app.phase_skip=true
  var figure=app.unit_nodes.get(RECRUIT)
  if is_instance_valid(figure):
   if not figure.visible:concealed=true
   if figure.transferring and not stepped:
    stepped=true
    var committed=Rules.new(content)
    assert(committed.load_game(app.save_path)=="battle" and committed.phase=="player")
    assert(committed.at(LANDING).id==RECRUIT and figure.visible and not figure.tactical_details_visible)
    assert(figure.position.distance_to(app.map_position(LANDING))>.20)
    if skip:
     var tab=InputEventKey.new();tab.keycode=KEY_TAB;tab.pressed=true
     app._unhandled_input(tab)
  await process_frame
 assert(not app.busy and game.at(LANDING).id==RECRUIT and game.can_act(game.at(LANDING)))
 var figure=app.unit_nodes[RECRUIT]
 assert(concealed and stepped and dialogue_after_entry and figure.visible and not figure.transferring)
 assert(figure.position.is_equal_approx(app.map_position(LANDING)) and app.pending_ally_entries.is_empty())
 assert(not app.side.has_node("AlliedReserve_"+RECRUIT) and app.ui.has_node("AlliedReservesArrived"))
 var restored=Rules.new(content)
 assert(restored.load_game(app.save_path)=="battle" and restored.at(LANDING).id==RECRUIT)
 print("PASS: Sable’s saved arrival stays hidden through the phase slate, then steps to the ready tile%s."%(" with Skip" if skip else ""))

func verify_landing_status(app,content: Dictionary):
 var game=prepare(content)
 cut_painter(game)
 var ivo=game.living("player").filter(func(unit):return unit.id=="ivo")[0]
 ivo.x=LANDING.x;ivo.y=LANDING.y
 app.game=game;app.make_map();app.show_battle()
 var badge=app.side.get_node("AlliedReserve_"+RECRUIT)
 assert(badge.text=="Sable · Landing occupied" and "Ivo occupies" in badge.tooltip_text)
 assert(app.markers.has_node("AlliedLandingBlocked") and not app.markers.has_node("AlliedLanding"))
 badge.pressed.emit()
 assert(app.cursor_tile==LANDING and "Landing occupied" in app.terrain_card.dialogue.text)
 app.click_tile(LANDING);app.click_tile(Vector2i(12,8))
 while app.busy:await process_frame
 app.cancel_selection()
 assert(game.pos(ivo)==Vector2i(12,8) and app.side.get_node("AlliedReserve_"+RECRUIT).text=="Sable · Player phase 2")
 assert(app.markers.has_node("AlliedLanding") and not app.markers.has_node("AlliedLandingBlocked"))
 var row=game.info().map[LANDING.y]
 game.info().map[LANDING.y]=row.substr(0,LANDING.x)+"~"+row.substr(LANDING.x+1)
 app.make_map();app.show_battle()
 assert(app.side.get_node("AlliedReserve_"+RECRUIT).text=="Sable · Landing impassable")
 assert(app.markers.has_node("AlliedLandingBlocked"))
 game.info().map[LANDING.y]=row
 game.info().fog_enabled=true;game.trials.flags.fog=true
 var x=0
 for ally in game.living("player"):
  ally.x=x;ally.y=0;x+=1
 var enemy=game.living("enemy")[0]
 enemy.x=LANDING.x;enemy.y=LANDING.y
 assert(not game.Fog.known(game,LANDING))
 app.make_map();app.show_battle()
 badge=app.side.get_node("AlliedReserve_"+RECRUIT)
 assert(badge.disabled and badge.text=="Sable · Player phase 2" and enemy.name not in badge.tooltip_text)
 assert(not app.markers.has_node("AlliedLanding") and not app.markers.has_node("AlliedLandingBlocked"))
 print("PASS: scouted allied landings show occupancy, clearing and impassable ground while unscouted landings conceal the blocker.")

func verify_editor(app):
 var draft=Draft.new();draft.load_roads_between_template()
 app.campaign_draft=draft
 app.campaign_editor_chapter=draft.index_for("lowwater")
 app.show_campaign_editor("title",{"tab":1})
 var editor=app.campaign_editor
 editor.build_encounters()
 var turn=editor.find_child("EditorAlliedArrivalTurn",true,false)
 assert(turn!=null and turn.value==2)
 turn.value=3
 var copied=Draft.new();assert(copied.decode(draft.encode()).is_empty())
 assert(copied.playtest_problem().is_empty(),copied.playtest_problem())
 var order=copied.compile().content.chapters[app.campaign_editor_chapter].ally_reserves[0]
 assert(order.recruit==RECRUIT and order.turn==3 and order.signal=="ferry_painter")
 var level=copied.data.chapters[app.campaign_editor_chapter].level
 level.ally_reserves[0].recruit="recruit_meret"
 assert(copied.playtest_problem().contains("joined by this chapter"))
 print("PASS: the Encounters editor changes and transfers an allied order and rejects a future recruit.")

func run():
 var app=load("res://main.tscn").instantiate();app.settings_path=""
 root.add_child(app);await process_frame
 var workspace=OS.get_environment("POEM_ALLY_RESERVES_TEST_WORKSPACE")
 if workspace.is_empty():workspace=OS.get_environment("TMPDIR")
 if workspace.is_empty():workspace="/private/tmp"
 app.save_path=workspace.path_join("poem-ally-reserves-%d.json"%Time.get_ticks_usec())
 app.preferences.values.auto_end=false
 var content=app.roads_between_campaign().content
 verify_rules(content)
 verify_opening_and_updates(content)
 verify_ferry_visit(content)
 await verify_map(app,content,false)
 await verify_map(app,content,true)
 await verify_landing_status(app,content)
 verify_editor(app)
 for suffix in ["",".bak",".tmp",".bak.tmp"]:
  if FileAccess.file_exists(app.save_path+suffix):DirAccess.remove_absolute(app.save_path+suffix)
 await Shutdown.dispose(app)
 quit()
