extends SceneTree
# Objective descriptions follow campaign data and existing victory rules.
# Live counters update after displayed actions without revealing future damage.

const Shutdown=preload("helpers/game_shutdown.gd")
const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Tactics=preload("res://scripts/tactics.gd")
class WaitingTactics extends "res://scripts/tactics.gd":
 func plan(game,unit: Dictionary,_preparing_raid=false) -> Dictionary:return {"position":game.pos(unit),"target":"","action":"wait"}
func _initialize():call_deferred("run")
func canonical(data):return JSON.parse_string(JSON.stringify(data))

func run():
 var viewport=SubViewport.new();viewport.size=Vector2i(1440,900);viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED;root.add_child(viewport)
 var app=load("res://main.tscn").instantiate();app.settings_path="";app.save_path="/private/tmp/poem-objectives-%d.json"%Time.get_ticks_usec();viewport.add_child(app);await process_frame
 app.preferences.values.combat="map";app.preferences.values.auto_end=false
 var layouts=0
 for dimensions in [Vector2i(720,640),Vector2i(768,900),Vector2i(900,640),Vector2i(1024,640),Vector2i(1280,720),Vector2i(1440,900)]:
  viewport.size=dimensions;await process_frame
  for chapter in range(12):
   app.game.new_campaign();app.game.chapter=chapter;app.game.start_battle();app.make_map();app.show_battle();await process_frame;await process_frame
   var before=canonical(app.game.save_data("battle"));var label=app.ui.find_child("BattleObjective",true,false)
   assert(label==app.objective_label and label.text==app.battle_objective_text())
   verify_header(app,dimensions)
   assert(label.get_line_count()<=label.get_visible_line_count(),"The full objective is legible")
   match app.game.info().objective:
    "rout":
     assert(label.text=="Defeat every enemy · %d remaining"%app.game.living("enemy").size())
    "seize":
     assert("any standing ally" in label.text and not "gate" in label.text)
     var ally=app.game.living("player")[0];var destination=app.game.objective_position()
     for enemy in app.game.living("enemy"):
      if app.game.pos(enemy)==destination:enemy.x=0;enemy.y=0
     ally.x=destination.x;ally.y=destination.y;assert(app.game.result()=="victory")
     assert(app.game.restore_save(before)=="battle")
    "boss":assert(label.text=="Defeat "+app.game.info().boss)
    "survive":
     assert("or defeat every enemy" in label.text and "0/6" in label.text)
     for turn in range(1,8):
      app.game.turn=turn
      for phase in ["player","enemy"]:
       app.game.phase=phase;app.update_side()
       assert("%d/6"%(turn-1) in label.text,"Only completed enemy phases count")
       assert(app.battle_header.phase_plate.fill==(app.battle_header.ENEMY_COLOR if phase=="enemy" else app.battle_header.PLAYER_COLOR))
     assert(app.game.restore_save(before)=="battle");app.update_side()
   assert(canonical(app.game.save_data("battle"))==before,"Objective inspection changes no campaign, countdown or RNG state")
   layouts+=1
  app.debug_session.begin(app.game,"battle")
  for turn in [1,12,50]:
   for phase in ["player","enemy"]:
    app.game.turn=turn;app.game.phase=phase
    for failing in [false,true]:
     app.save_failed=failing;app.update_side()
     await process_frame;await process_frame
     var status=app.battle_header.status
     assert(status.text=="TURN %d  /  %s\nDEBUG%s"%[turn,phase.to_upper()," · SAVE FAILED" if failing else ""])
     assert(status.get_line_count()==2 and status.get_visible_line_count()==2)
     verify_header(app,dimensions)
  app.debug_session.end(app.game);app.save_failed=false
 var custom=app.game.content.chapters[2].duplicate(true);custom.turn_limit=4
 assert(app.objective_text(custom)=="Survive 4 enemy phases or defeat every enemy")
 app.game.new_campaign();app.game.start_battle()
 var ally=app.game.units[0];var enemy=app.game.living("enemy")[0];var reserve=app.game.living("enemy")[-1]
 ally.x=8;ally.y=4;ally.pow=100;ally.speed=100;enemy.x=9;enemy.y=4;enemy.hp=1;enemy.speed=0;enemy.defense=0;reserve.x=12;reserve.y=7
 app.game.units=[ally,enemy,reserve];app.game.rng.seed=17;app.make_map();app.show_battle();await process_frame
 var initial=app.objective_label.text;app.selected=ally;app.click_tile(app.game.pos(enemy));app.player_attack()
 assert(app.busy and enemy.hp==0 and app.objective_label.text==initial,"Resolved damage does not reduce the objective count before contact")
 while app.busy:
  if is_instance_valid(app.reward_panel):app.reward_panel.request_continue()
  await process_frame
 assert(app.objective_label.text=="Defeat every enemy · 1 remaining")
 for chapter in [2,6]:
  app.game.new_campaign();app.game.chapter=chapter;app.game.start_battle();app.game.turn=6
  ally=app.game.units[0];enemy=app.game.living("enemy")[0];ally.x=1;ally.y=1;enemy.x=12;enemy.y=7
  app.game.units=[ally,enemy];app.tactics=WaitingTactics.new();app.make_map();app.show_battle()
  assert("5/6" in app.objective_label.text and app.game.result()=="")
  await app.end_turn()
  assert(app.game.turn==7 and app.game.result()=="victory" and app.screen=="result" and "6/6" in app.battle_objective_text())
 await verify_chain_release(app,viewport)
 await verify_defense(app,viewport)
 await verify_second_watch(app,viewport)
 await verify_deployment_routes(app,viewport)
 await verify_standard_flags(app)
 await Shutdown.dispose(app);viewport.queue_free();await process_frame
 print("PASS: %d chapter layouts and 72 Debug status layouts, separate chapter and phase plates at 720 pixels, inset text and readable palette; exact objective descriptions, phase counters, attack contact ordering and both survival finishes"%layouts)
 quit()

func verify_defense(app,viewport: SubViewport):
 var draft=Draft.new()
 app.campaign_draft=draft
 app.campaign_editor_chapter=0
 app.show_campaign_editor("title")
 app.campaign_editor.open_library()
 app.campaign_editor.find_child("EditorRiverwatchTemplate",true,false).pressed.emit()
 assert(draft.data.title=="Riverwatch" and draft.data.chapters.size()==1 and draft.playtest_readiness(0)==["",""])
 var river=Rules.new(draft.compile().content)
 river.new_campaign();river.start_battle()
 assert(river.result().is_empty() and river.objective_position()==Vector2i(6,4))
 assert(not river.info().landmarks.is_empty(),"The scenario keeps Cinderford’s shared props")
 assert("aid post" in river.recruit_templates.ivo.ending,"The template has its own epilogue")
 assert(river.enemy_waves.size()==1 and river.enemy_waves[0].turn==2 and river.enemy_waves[0].phase=="enemy")
 draft.data=draft.new_document(false)
 draft.data.opening_company=["lyra"]
 draft.data.settings.action_saves=true
 var level=draft.data.chapters[0].level
 level.map=Array()
 for row in range(8):level.map.append("pppppppppppppp")
 level.deployment_positions=[[2,3]]
 level.enemies=[{"position":[5,3],"job":"Corsair","ai":"pursue","name":"Trial captain"}]
 level.hard_enemies=[]
 app.campaign_playtest_directory="/private/tmp/poem-defend-%d"%OS.get_process_id()
 assert(DirAccess.make_dir_recursive_absolute(app.campaign_playtest_directory)==OK)
 app.show_campaign_editor("title")
 var editor=app.campaign_editor
 var objective=editor.find_child("EditorObjective",true,false)
 var limit=editor.find_child("EditorPhaseLimit",true,false)
 assert(not limit.visible)
 var defense=Draft.OBJECTIVES.find("defend")
 objective.select(defense);objective.item_selected.emit(defense)
 assert(limit.visible and not editor.find_child("EditorHoldStandard",true,false).visible)
 limit.value=1
 var point=Vector2i(3,3)
 var brush=editor.find_child("EditorBrush",true,false)
 brush.select(4);brush.item_selected.emit(4)
 editor.grid.tile_edited.emit(point,false)
 assert(level.objective=="defend" and level.turn_limit==1 and level.objective_position==[3,3])
 assert("defend" in editor.grid_help.text)
 var reloaded=Draft.new()
 assert(reloaded.decode(draft.encode()).is_empty())
 assert(Rules.marked_objective_tiles(reloaded.compile().content.chapters[0])==[point])
 var invalid=level.duplicate(true)
 invalid.hard_enemies=[{"position":[3,3],"job":"Ranger","arrival_turn":3}]
 assert("reinforcement" in draft.battle_problem(invalid))
 draft.paint(invalid,point,"#")
 assert("passable" in draft.battle_problem(invalid))
 editor.find_child("PlayEditedChapter",true,false).pressed.emit()
 if app.screen=="dialogue":app.finish_dialogue()
 assert(app.screen=="camp" and app.game.info().objective=="defend")
 app.tactics=Tactics.new()
 viewport.size=Vector2i(720,640);await process_frame
 await app.deploy_company()
 assert(app.objective_label.text=="Defend the position · 0/1 phases" and app.markers.has_node("DefensePosition"))
 verify_header(app,viewport.size)
 app.ui.find_child("InspectDefense",true,false).pressed.emit()
 assert(app.terrain_card.tile==point and app.terrain_card.standard.text=="Defense position unguarded")
 var initial=canonical(app.game.save_data("battle"))
 var enemy=app.game.living("enemy")[0]
 enemy.hp=1;enemy.held_tonics=2
 app.game.begin_enemy_phase()
 assert(app.tactics.plan(app.game,enemy).position==point,"An exposed defense position takes priority over healing or attacking")
 assert(app.game.restore_save(initial)=="battle")
 app.end_turn()
 while app.busy and not app.game.defense_lost():await process_frame
 assert(app.game.phase=="enemy" and app.game.turn==1 and app.game.defense_lost() and app.screen=="battle")
 var restored=Rules.new(app.game.content)
 assert(restored.load_game(app.campaign_save_path())=="battle" and restored.result()=="defeat","The breach is durable before its presentation")
 while app.busy:await process_frame
 assert(app.screen=="result" and app.ui.find_child("DefeatDefensePosition",true,false)!=null)
 assert(app.game.restore_save(initial)=="battle")
 assert(app.game.wave_tile(point,{})!=point,"No reinforcement can appear directly on the defense position")
 enemy=app.game.living("enemy")[0]
 enemy.raider=true
 app.game.trials.advance_raiders(app.game,2)
 assert(app.game.pos(enemy)!=point and app.game.result().is_empty(),"Retry preparation cannot win before the first player action")
 assert(app.game.restore_save(initial)=="battle")
 enemy=app.game.living("enemy")[0]
 var ally=app.game.living("player")[0]
 ally.x=point.x;ally.y=point.y
 app.game.begin_enemy_phase()
 var attack=app.tactics.plan(app.game,enemy)
 assert(attack.action=="attack" and attack.target==ally.id and attack.position!=point)
 assert(app.game.restore_save(initial)=="battle")
 enemy=app.game.living("enemy")[0]
 enemy.ai="guard"
 app.make_map();app.show_battle()
 await app.end_turn()
 assert(app.game.turn==2 and app.game.result()=="victory" and app.screen=="result" and "1/1" in app.battle_objective_text())
 print("PASS: editor-authored Defend objective, JSON round trip, narrow layout, breach capture and save, reinforcement safety, protected holder, and timed relief")

func verify_second_watch(app,viewport: SubViewport):
 var draft=Draft.new()
 app.campaign_draft=draft;app.campaign_editor_chapter=0
 app.show_campaign_editor("title")
 app.campaign_editor.open_library()
 app.campaign_editor.find_child("EditorSecondWatchTemplate",true,false).pressed.emit()
 await process_frame
 assert(draft.data.title=="The Second Watch" and draft.playtest_readiness(0)==["",""])
 var level=draft.data.chapters[0].level
 var editor=app.campaign_editor
 var length=editor.find_child("EditorHoldStandardLength",true,false)
 assert(length.value==2)
 length.value=3
 assert(level.hold_enemy_phases==3)
 var decoded=Draft.new()
 assert(decoded.decode(draft.encode()).is_empty() and decoded.compile().content.chapters[0].hold_enemy_phases==3)
 length.value=1;assert(not level.has("hold_enemy_phases"))
 length.value=2
 var invalid=level.duplicate(true);invalid.hold_enemy_phases=4
 assert("two or three" in draft.map_structure_problem(invalid))
 var game=Rules.new(draft.compile().content)
 game.trials.flags.tactical_rewind=true
 game.start_battle()
 assert(Rules.standard_defense_length(game.info())==2)
 var standards=game.capture_tiles()
 var north=game.at(Vector2i(5,4));var south=game.at(Vector2i(6,8))
 assert(game.move_unit(north,standards[0]) and game.move_unit(south,standards[1]))
 game.begin_enemy_phase();game.next_player_turn()
 assert(game.standard_defense_count==1 and game.result().is_empty())
 assert(game.rewind.opening.standard_defense_count==1)
 assert(game.wait_unit(north) and game.rewind.use(game))
 assert(game.standard_defense_count==1 and not game.at(standards[0]).acted)
 app.game=game;app.make_map();app.show_battle()
 viewport.size=Vector2i(720,640);await process_frame
 assert(app.objective_text()=="Hold all 2 standards for 2 enemy phases")
 assert(app.objective_label.text=="2/2 standards · 1/2 phases")
 verify_header(app,viewport.size)
 game.begin_enemy_phase()
 var restored=Rules.new(game.content)
 assert(restored.import_code(game.export_code("battle"))=="battle" and restored.standard_defense_count==1)
 var bad_save=restored.save_data("battle")
 bad_save.standard_defense_count=2
 assert(not restored.valid_save(bad_save))
 restored.at(standards[1]).hp=0
 restored.next_player_turn()
 assert(restored.standard_hold_turn==0 and restored.standard_defense_count==0 and restored.result().is_empty())
 game.next_player_turn()
 assert(game.standard_defense_count==2 and game.result()=="victory")
 assert(restored.import_code(game.export_code("battle"))=="battle" and restored.result()=="victory")
 print("PASS: authored defense length, standing claims, count across resume and rewind, lost standard reset, two phases to victory and compact objective feedback")

func verify_deployment_routes(app,viewport: SubViewport):
 var draft=Draft.new()
 draft.data=draft.new_document(false)
 draft.data.settings.class_terrain=true
 draft.data.opening_company=["lyra","oren"]
 var level=draft.data.chapters[0].level
 level.map=["########","##f~p###","##ppp###","##...###","##p.p###","########"]
 level.deployment_positions=[[2,2],[2,4]]
 level.objective_position=[4,3]
 level.enemies=[{"position":[4,1],"job":"Vanguard","ai":"guard","name":"Causeway guard"}]
 assert(draft.playtest_readiness(0)==["",""],draft.playtest_problem())
 var before=draft.encode()
 var forest=Vector2i(2,1);var water=Vector2i(3,1);var east=Vector2i(4,2)
 var riding=draft.deployment_routes(0,"Rider")
 assert(riding.costs[forest]==3 and not riding.costs.has(water) and riding.costs[east]==2)
 assert(riding.costs[Vector2i(2,2)]==0 and riding.costs[Vector2i(2,4)]==0)
 assert(draft.deployment_routes(0,"Ranger").costs[forest]==1)
 assert(draft.deployment_routes(0,"Reedwing").costs[water]==2)
 assert(draft.encode()==before)
 draft.data.settings.indoor_dismount=true;level.force_dismount=true
 var on_foot=draft.deployment_routes(0,"Rider")
 assert(on_foot.dismounted and on_foot.costs[forest]==2 and on_foot.allowance==riding.allowance-2)
 draft.data.settings.forecast_rain=true;level.rain={"first":1,"length":2}
 var rain=draft.deployment_routes(0,"Vanguard").costs
 assert(rain[Vector2i(2,3)]==2)
 before=draft.encode()
 app.campaign_draft=draft;app.campaign_editor_chapter=0
 app.show_campaign_editor("title");viewport.size=Vector2i(720,640)
 await process_frame
 var editor=app.campaign_editor
 var picker=editor.find_child("EditorDeploymentRoutes",true,false)
 var legend=editor.find_child("EditorDeploymentRouteLegend",true,false)
 assert(not legend.visible and not picker.disabled)
 picker.select(picker.item_count-1);picker.item_selected.emit(picker.selected)
 assert(legend.visible and editor.grid.deployment_costs[water]==2)
 editor.grid.tile_inspected.emit(water)
 assert(legend.text.ends_with("2 movement from deployment"))
 assert(draft.encode()==before and not draft.dirty)
 picker.select(0);picker.item_selected.emit(0)
 assert(not legend.visible and editor.grid.deployment_costs.is_empty())
 print("PASS: deployment routes compare class terrain, flying over water, indoor footing and opening weather without editing the draft")
 await verify_forward_approach_preview(app)

func verify_forward_approach_preview(app):
 var draft=Draft.new();draft.load_roads_between_template()
 var index=draft.index_for("witness")
 assert(index>=0)
 var lane=draft.data.chapters[index].outcomes.filter(func(beat):return beat.get("approach",{}).get("name","")=="Binders’ lane")[0]
 lane.seen=false
 var before=draft.encode()
 var main=draft.deployment_routes(index,"Vanguard")
 var lane_condition=[main.approaches[1].token,false]
 var alternative=draft.deployment_routes(index,"Vanguard",lane_condition)
 var east=Vector2i(25,11)
 assert(main.approaches.map(func(approach):return approach.name)==["Lockkeepers’ landing","Binders’ lane"])
 assert(alternative.approach.name=="Binders’ lane" and alternative.costs[east]==0 and main.costs.get(east,-1)!=0)
 assert(alternative.positions.slice(0,4)==main.positions.slice(0,4))
 assert(draft.deployment_routes(index,"Vanguard",[lane_condition[0],true]).positions==main.positions)
 app.campaign_draft=draft;app.campaign_editor_chapter=index;app.show_campaign_editor("title")
 await process_frame
 var editor=app.campaign_editor
 var profile=editor.find_child("EditorDeploymentRoutes",true,false)
 var approach=editor.find_child("EditorDeploymentApproach",true,false)
 var legend=editor.find_child("EditorDeploymentRouteLegend",true,false)
 assert(not approach.is_visible_in_tree())
 profile.select(1);profile.item_selected.emit(1)
 assert(approach.is_visible_in_tree() and approach.item_count==3)
 approach.select(2);approach.item_selected.emit(2)
 editor.grid.tile_inspected.emit(east)
 assert(editor.grid.deployment_preview_slots==alternative.positions)
 assert("Gold slots moved" in legend.text and legend.text.ends_with("Deployment slot 5"))
 approach.select(0);approach.item_selected.emit(0)
 assert(editor.grid.deployment_preview_slots==main.positions and not "Gold slots moved" in legend.text)
 editor.select_chapter(0)
 assert(not editor.find_child("EditorDeploymentApproach",true,false).is_visible_in_tree())
 assert(draft.encode()==before and not draft.dirty and not editor.dirty)
 print("PASS: campaign authors can compare a two-slot conditional approach with the main road without changing the draft")

func verify_standard_flags(app):
 var draft=Draft.new();draft.load_second_watch_template()
 var game=Rules.new(draft.compile().content)
 game.info().fog_enabled=true
 game.trials.flags.fog=true
 game.start_battle()
 var north=game.objective_position();var south=Vector2i(6,7)
 var road=game.info().map[north.y]
 game.info().map[north.y]=road.left(north.x)+"o"+road.substr(north.x+1)
 app.game=game;app.make_map(false,{north:true})
 var poles=app.world.get_node("FieldStandards")
 var marker=poles.get_node("Standard_6_4")
 for old in app.world.find_children("WindStandard*","Node3D",false,false):
  assert(Vector2(old.position.x,old.position.z).distance_to(Vector2(north))>.65)
 assert(marker.claim=="unheld" and is_equal_approx(marker.flag.position.y,marker.LOWERED))
 assert(not poles.has_node("Standard_6_7"))
 var lyra=game.at(Vector2i(5,4))
 assert(game.move_unit(lyra,north))
 app.refresh_pieces({north:true,south:true})
 var second=poles.get_node("Standard_6_7")
 assert(marker.claim=="player" and second.claim=="unheld")
 assert(marker.flag.cloth.mesh==second.flag.cloth.mesh and marker.flag.material!=second.flag.material)
 await marker.hoist.finished
 assert(is_equal_approx(marker.flag.position.y,marker.RAISED))
 lyra.hp=0
 var enemy=game.living("enemy")[0];enemy.x=north.x;enemy.y=north.y
 app.refresh_pieces({south:true})
 assert(not marker.visible and marker.claim=="player")
 app.refresh_pieces({north:true,south:true})
 assert(marker.visible and marker.claim=="enemy")
 assert(is_equal_approx(marker.flag.position.y,marker.RAISED) and second.claim=="unheld")
 game.info().objective="rout"
 app.refresh_pieces()
 assert(poles.get_child_count()==0)
 print("PASS: field flags reuse cloth meshes, hoist on a claim, hide enemy claims in fog, and clear when the objective changes")

func verify_chain_release(app,viewport: SubViewport):
 for dimensions in [Vector2i(720,640),Vector2i(1440,900)]:
  var skip=dimensions.x>1000
  viewport.size=dimensions;await process_frame
  app.game.new_campaign();app.game.chapter=1;app.game.action_saves=true;app.game.start_battle()
  var lyra=app.game.units[0];var tollkeeper=app.game.living("enemy")[0]
  lyra.x=11;lyra.y=4;tollkeeper.x=12;tollkeeper.y=5
  app.make_map();app.show_battle();await process_frame
  var links=app.world.get_node("CrossingChain/IronLinks")
  var original=links.multimesh.buffer
  assert(links.visible and app.game.result().is_empty() and app.game.at(app.game.objective_position())==null)
  app.click_tile(app.game.pos(lyra),lyra.id);app.click_tile(app.game.objective_position())
  while app.busy:await process_frame
  assert(app.game.result()=="victory")
  var camera_before=app.map_navigation.capture_view();var state_before=app.game.rng.state
  var marker_state=app.markers.visible
  app.wait_action()
  assert(app.busy and not app.ui.visible and not app.markers.visible and lyra.acted)
  var saved=Rules.new();assert(saved.load_game(app.save_path)=="battle" and saved.result()=="victory")
  var saw_drop=false
  if skip:
   var event=InputEventKey.new();event.pressed=true;event.keycode=KEY_TAB;viewport.push_input(event,true)
  while app.busy:
   if links.visible and links.multimesh.buffer!=original:
    saw_drop=true
    assert(Rect2(Vector2.ZERO,Vector2(dimensions)).grow(-20).has_point(app.camera.unproject_position(links.global_position)))
    assert(links.multimesh.buffer[7]<original[7],"The first anchor end falls before the rest of the links")
   await process_frame
  assert(saw_drop!=skip and not links.visible and app.screen=="result" and app.ui.visible)
  assert(app.markers.visible==marker_state and app.map_navigation.capture_view()==camera_before)
  assert(app.game.rng.state==state_before and canonical(saved.save_data("battle"))==canonical(app.game.save_data("battle")))
  app.make_map();app.show_battle()
  var restored=app.world.get_node("CrossingChain/IronLinks")
  var restored_view=app.map_navigation.capture_view()
  assert(not restored.visible and not app.busy and await app.check_result())
  assert(app.screen=="result" and app.map_navigation.capture_view()==restored_view,"Reloaded victories show the open channel without a repeated camera shot")
 print("PASS: two actual Reed Crossing captures, movable links, a framed victory camera, immediate Tab skip, exact committed save and settled reload")

func verify_header(app,dimensions: Vector2i):
 var header=app.battle_header;var chapter=header.chapter_plate;var phase=header.phase_plate
 var screen=Rect2(Vector2.ZERO,Vector2(dimensions))
 var gap=phase.get_global_rect().position.x-chapter.get_global_rect().end.x
 assert(screen.encloses(chapter.get_global_rect()) and screen.encloses(phase.get_global_rect()),
  "Chapter %d at %s must contain %s and %s"%[app.game.chapter+1,dimensions,chapter.get_global_rect(),phase.get_global_rect()])
 assert(gap>=39.99 and (dimensions.x<1024 or gap>180),"The middle of the tactical map stays exposed at every supported size")
 assert(is_equal_approx(dimensions.x-phase.get_global_rect().end.x,22),"Debug and save notices preserve the phase plate’s right inset")
 assert(chapter.get_global_rect().end.y+10<=app.terrain_card.get_global_rect().position.y)
 assert(phase.get_global_rect().end.y+10<=app.side.get_parent().get_global_rect().position.y)
 assert(header.heading.text.ends_with(app.game.info().title) and app.objective_label.tooltip_text==app.objective_text())
 for pair in [[header.heading,chapter],[app.objective_label,chapter],[app.status,phase]]:
  var label: Label=pair[0];var plate=pair[1]
  var rect=label.get_global_rect()
  for corner in [rect.position,rect.end,Vector2(rect.end.x,rect.position.y),Vector2(rect.position.x,rect.end.y)]:
   assert(Geometry2D.is_point_in_polygon(corner-plate.global_position,plate.outline()),"Text remains inside each trimmed corner")
  for line in label.text.split("\n"):
   var width=label.get_theme_font("font").get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,label.get_theme_font_size("font_size")).x
   assert(width<=label.size.x,"The full header text fits without clipping")
  var lightest=plate.fill.lerp(Color(1,.88,.64),.09).srgb_to_linear().get_luminance()
  var ink=label.get_theme_color("font_color").srgb_to_linear().get_luminance()
  assert((ink+.05)/(lightest+.05)>4.5,"Text passes contrast over the brightest ornament")
