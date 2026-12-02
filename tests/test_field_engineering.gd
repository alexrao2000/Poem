extends SceneTree
const Draft=preload("res://scripts/campaign_draft.gd")
const Rules=preload("res://scripts/rules.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
func _initialize():call_deferred("run")
func run():
 var draft=Draft.new();draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty(),draft.playtest_problem())
 var built=draft.compile()
 for stage in [14,16]:
  var game=Rules.new(built.content);game.chapter=stage;game.start_battle()
  var site=game.info().site_scenes.filter(func(scene):return scene.has("opens_tile"))[0]
  var latch=Vector2i(site.position[0],site.position[1]);var gate=Vector2i(site.opens_tile[0],site.opens_tile[1])
  var member=game.living("player")[0]
  member.x=latch.x;member.y=latch.y
  assert(game.terrain(gate) in ["#","~"] and not game.unread_site_scene(site))
  game.trials.flags.engineering=true
  assert(game.unread_site_scene(site) and game.complete_site_scene(site).is_empty())
  assert(game.wait_unit(member) and game.complete_site_scene(site).opened==site.opens_tile)
  assert(game.terrain(gate)==("=" if stage==14 else "p"))
  var saved=game.save_data("battle")
  var resumed=Rules.new(built.content)
  assert(resumed.restore_save(saved)=="battle" and resumed.terrain(gate)==game.terrain(gate))
  resumed.trials.flags.engineering=false
  assert(resumed.terrain_profile(gate).move==1)
  resumed.start_battle();assert(resumed.terrain(gate) in ["#","~"])
  var broken=draft.data.chapters[stage].level.duplicate(true)
  broken.site_scenes.filter(func(scene):return scene.has("opens_tile"))[0].opens_tile=site.position
  assert(draft.battle_problem(broken).contains("wall or water"))
 await verify_floodgate(draft)
 print("PASS: both authored winches change real terrain after an action, persist through saves and toggles, and reset on deployment")
 quit()

func verify_floodgate(draft):
 var app=load("res://main.tscn").instantiate()
 app.settings_path="";app.save_path="/private/tmp/poem-floodgate-%d.json"%Time.get_ticks_usec()
 root.add_child(app);await process_frame
 app.preferences.values.auto_end=false
 var compiled=app.roads_between_campaign()
 app.game=Rules.new(compiled.content);app.story=compiled.story
 var game=app.game
 game.chapter=13;game.action_saves=true;game.trials.flags.engineering=true;game.trials.flags.tactical_rewind=true
 game.start_battle()
 var station=game.info().site_scenes.filter(func(site):return site.has("floodgate"))[0]
 var ally=game.living("player")[0];ally.x=6;ally.y=5
 var enemy=game.living("enemy").filter(func(unit):return unit.name=="Toll cutter")[0]
 var stretch=game.Winch.water_span(station)
 assert(stretch==[Vector2i(7,5),Vector2i(8,5),Vector2i(9,5)])
 var bank=Vector2i(10,5);var near_bank=Vector2i(6,5)
 assert(not game.reachable(ally,{},4).has(bank) and not game.reachable(enemy,{},7).has(near_bank))
 assert(game.wait_unit(ally) and game.Winch.control(game,ally).is_empty() and station not in game.pending_site_scenes())
 assert(game.complete_site_scene(station).is_empty() and game.terrain(stretch[0])=="~")
 ally.acted=false;game.rewind.begin_phase(game)
 app.make_map();app.selected=ally;app.cursor_tile=near_bank;app.cursor_visible=true;app.show_battle()
 var stage=app.ui.find_child("LowerFloodgate",true,false)
 assert(stage!=null and app.markers.get_node_or_null("FloodgateSpan")!=null)
 assert(app.world.find_children("FloodgateCrank","Node3D",true,false).size()==1)
 assert(app.terrain_card.dialogue.text.contains("both armies can cross"))
 app.camera.position.x+=.25;app.camera.size+=.7
 var view=app.map_navigation.capture_view()
 stage.pressed.emit()
 assert(app.screen=="dialogue" and app.busy and ally.acted)
 var loaded=Rules.new(compiled.content)
 assert(loaded.load_game(app.save_path)=="battle")
 assert(stretch.all(func(tile):return game.terrain(tile)=="=" and loaded.terrain(tile)=="="))
 assert(game.reachable(ally,{},4).get(bank)==4 and game.reachable(enemy,{},7).get(near_bank)==7)
 assert(app.world.find_children("FloodgateDeck*","Node3D",true,false).size()==3)
 assert(app.chapter_dialogue(13,"closing")[-1].text.contains("tablecloth"))
 app.finish_dialogue();await process_frame;await process_frame
 assert(app.screen=="battle" and app.map_navigation.capture_view()==view and not app.busy)
 assert(app.ui.find_child("LowerFloodgate",true,false)==null)
 loaded.trials.flags.engineering=false
 assert(stretch.all(func(tile):return loaded.terrain(tile)=="="))
 assert(loaded.rewind.use(loaded) and stretch.all(func(tile):return loaded.terrain(tile)=="~"))
 var old=game.save_data("battle")
 old.campaign_id="c90da3a6dc41384d68c40bf7c723567d421cb1c3ab98e684f56f7e49f534a806"
 old.erase("rewind");old.story_seen=old.story_seen.filter(func(token):return token!=game.site_scene_token(station))
 assert(loaded.restore_save(old)=="battle" and loaded.terrain(stretch[0])=="~")
 game.start_battle();assert(stretch.all(func(tile):return game.terrain(tile)=="~"))
 var layout=draft.data.chapters[13].level
 var editor=preload("res://scripts/campaign_editor.gd").new()
 editor.draft=draft;editor.selected=13
 editor.selected_site_scene=layout.site_scenes.find(layout.site_scenes.filter(func(site):return site.has("floodgate"))[0])
 var panel=VBoxContainer.new();root.add_child(panel)
 editor.build_tile_dialogue(panel,layout)
 var heading=panel.find_child("EditorFloodgateDirection",true,false)
 var length=panel.find_child("EditorFloodgateLength",true,false)
 assert(heading.get_item_metadata(heading.selected)=="east" and length.value==3)
 length.value=2;assert(draft.battle_problem(layout).contains("passable bank"))
 length.value=3;assert(draft.playtest_problem().is_empty(),draft.playtest_problem())
 var copy=Draft.new();assert(copy.decode(draft.encode()).is_empty())
 assert(copy.data.chapters[13].level.site_scenes[editor.selected_site_scene].floodgate.direction=="east")
 editor.free();panel.free()
 await verify_charter_steps(app,compiled)
 await Shutdown.dispose(app)
 print("PASS: explicit Lowwater order, preview, three textured deck tiles, both armies’ shorter paths, closing dialogue, action save, phase recall, old save and editor round trip")

func verify_charter_steps(app,compiled):
 var game=Rules.new(compiled.content)
 app.game=game;app.story=compiled.story
 game.chapter=23;game.action_saves=true
 game.trials.flags.engineering=true;game.trials.flags.hard_campaign=true
 game.start_battle()
 var site=game.info().site_scenes.filter(func(entry):return entry.id=="petitioners_gate")[0]
 var guards=game.living("player");var mover=guards[0]
 var latch=Vector2i(7,6);var gate=Vector2i(8,6);var yard=Vector2i(10,6)
 mover.x=latch.x;mover.y=latch.y
 assert(game.terrain(gate)=="#" and not game.reachable(mover,{},3).has(yard))
 var old=game.save_data("battle").duplicate(true)
 old.campaign_id="a91e651a29ea0f04f4710e2fa6183dadf9b4f0166db465099c740747862999f2"
 var resumed=Rules.new(game.content)
 assert(resumed.restore_save(old)=="battle" and resumed.terrain(gate)=="#")
 old.campaign_id="98b13040c798ffa32cecbb0c48dd504e11d857bdbad098204b7e63a5cbdb2c1b"
 var old_relief=old.enemy_waves.filter(func(wave):return wave.unit.name=="East watch relief")[0]
 old_relief.unit.item="estoc"
 assert(resumed.restore_save(old)=="battle" and resumed.terrain(gate)=="#")
 assert(resumed.enemy_waves.any(func(wave):return wave.unit.name=="East watch relief" and wave.unit.item=="estoc"))
 assert(app.DialogueBackdrop.location_texture(game.info(),23,"opening").resource_path.ends_with("charter-steps.webp"))
 assert(app.chapter_dialogue(23,"closing").any(func(line):return line.text.contains("leaves a place in the minutes")))
 app.make_map();app.show_battle()
 assert(app.world.has_node("CouncilPortico") and not app.world.has_node("CastleGate"))
 assert(app.world.has_node("UpperCouncilStandard") and app.world.has_node("LowerCouncilStandard"))
 verify_council_gate(app,game,false)
 assert(game.wait_unit(mover) and site in game.pending_site_scenes())
 var present=[false]
 present_council_scene(app,present)
 assert(app.screen=="dialogue")
 app.finish_dialogue()
 var saw_swing=false
 while not present[0]:
  await process_frame
  var moving=app.world.get_node_or_null("CouncilSideGate_petitioners_gate/GateLeafRight")
  if moving!=null and moving.rotation.y>.08 and moving.rotation.y<1.40:saw_swing=true
 assert(saw_swing)
 assert(app.screen=="battle" and game.terrain(gate)=="p" and game.reachable(mover,{},3).get(yard)==3)
 verify_council_gate(app,game,true)
 assert(resumed.load_game(app.save_path)=="battle" and resumed.terrain(gate)=="p")
 var ward=game.living("enemy").filter(func(unit):return unit.name=="Ward seal bearer")[0]
 assert(preload("res://scripts/tactics.gd").new().threatened_tiles(game,ward).has(Vector2i(9,6)))
 assert(app.chapter_dialogue(23,"closing").any(func(line):return line.text.contains("Give her a chair")))
 assert(not app.chapter_dialogue(23,"closing").any(func(line):return line.text.contains("leaves a place in the minutes")))
 var standards=game.capture_tiles()
 for index in standards.size():
  guards[index].x=standards[index].x;guards[index].y=standards[index].y
 game.begin_enemy_phase()
 assert(game.pending_phase_scenes().any(func(scene):return scene.id=="steps_counterattack"))
 assert(game.living("enemy").any(func(unit):return unit.name=="East watch relief" and unit.item=="hookguard_sword"))
 game.next_player_turn()
 assert(game.result()=="victory" and app.chapter_dialogue(23,"closing").any(func(line):return line.speaker=="edrin"))
 game.start_battle()
 assert(game.terrain(gate)=="#" and game.site_scene_token(site) not in game.story_seen)
 print("PASS: the Charter Steps side gate on map and arena, the seal bearer’s firing lane, saved crossing, prior hard saves, defense relief and alternate public testimony")

func present_council_scene(app,present: Array):
 present[0]=await app.present_site_scenes()

func verify_council_gate(app,game,opened: bool):
 var node_path="CouncilSideGate_petitioners_gate"
 var map_gate=app.world.get_node(node_path)
 assert(map_gate.get_meta("gate_open")==opened and map_gate.position==Vector3(8,0,6))
 assert(app.world.has_node("CouncilGateBench_petitioners_gate/TallySlate")==not opened)
 var previous=app.scenery.batching_enabled;app.scenery.batching_enabled=false
 for pair in [[Vector2i(7,6),Vector2i(9,5)],[Vector2i(5,3),Vector2i(6,3)],[Vector2i(13,2),Vector2i(13,3)]]:
  var context=app.scenery.combat_context(game,{"x":pair[0].x,"y":pair[0].y},{"x":pair[1].x,"y":pair[1].y})
  var stage=Node3D.new();root.add_child(stage)
  app.scenery.battle_landscape(stage,Vector3.ZERO,context)
  assert(stage.has_node("CouncilPortico") and stage.has_node("CouncilPaving") and not stage.has_node("CastleGate"))
  if pair[0]==Vector2i(7,6):
   var arena_gate=stage.get_node(node_path)
   assert(arena_gate.get_meta("gate_open")==opened and arena_gate.position.z<-6)
   assert(stage.has_node("CouncilGateBench_petitioners_gate/TallySlate")==not opened)
   for leaf in arena_gate.find_children("GateLeaf*","Node3D",false,false):
    assert(is_equal_approx(absf(leaf.rotation.y),1.48 if opened else 0.0))
  elif pair[0].x<7:assert(stage.has_node("LowerCouncilStandard"))
  else:assert(stage.has_node("UpperCouncilStandard"))
  stage.free()
 app.scenery.batching_enabled=previous
