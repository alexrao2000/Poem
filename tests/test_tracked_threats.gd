extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Tactics=preload("res://scripts/tactics.gd")
const Tracked=preload("res://scripts/tracked_threats.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
func _initialize():call_deferred("run")
func covered(mesh,point: Vector2i) -> bool:
 if mesh==null:return false
 var vertices=mesh.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
 for index in range(0,vertices.size(),3):
  var triangle=PackedVector2Array()
  for offset in range(3):triangle.append(Vector2(vertices[index+offset].x,vertices[index+offset].z))
  if Geometry2D.is_point_in_polygon(Vector2(point),triangle):return true
 return false
func inspect_overlay(app):
 var expected={}
 for unit in app.tracked_threats.units:expected.merge(app.tactics.threatened_tiles(app.game,unit))
 var tracked=app.markers.get_node_or_null("TrackedRange");var danger=app.markers.get_node_or_null("DangerRange")
 for y in range(app.game.board_size().y):
  for x in range(app.game.board_size().x):
   var tile=Vector2i(x,y)
   assert(covered(tracked,tile)==expected.has(tile),"Purple geometry matches only the tracked enemies’ actual threat areas")
   if expected.has(tile):assert(not covered(danger,tile),"Tracked tiles replace the red fill rather than stacking a second threat fill")
 if tracked!=null:
  for vertex in tracked.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
   assert(vertex.y>=app.map_height(Vector2i(roundi(vertex.x),roundi(vertex.z)))+.0279,"Tracked ranges follow raised ground")
func settle():
 await process_frame;await process_frame
func run():
 var game=Rules.new();game.start_battle();var tracker=Tracked.new();var tactics=Tactics.new()
 var before=game.save_data("battle").duplicate(true);var enemies=game.living("enemy")
 assert(not tracker.toggle(game,null) and not tracker.toggle(game,game.units[0]) and not tracker.toggle(game,enemies[0].duplicate(true)))
 assert(tracker.toggle(game,enemies[0]) and tracker.toggle(game,enemies[1]))
 var first=tactics.threatened_tiles(game,enemies[0]);var second=tactics.threatened_tiles(game,enemies[1])
 var expected=first.duplicate();expected.merge(second)
 var annotated=tracker.coverage(game,tactics,false,enemies[0])
 assert(annotated.tracked==expected and game.save_data("battle")==before,"Range annotations do not change the campaign or RNG")
 for tile in expected:
  assert(annotated.counts[tile]==int(first.has(tile))+int(second.has(tile)),"Selecting a tracked enemy does not count it twice")
 var old_enemy=enemies[0];game.start_battle()
 assert(old_enemy==game.living("enemy")[0] and not is_same(old_enemy,game.living("enemy")[0]))
 assert(tracker.coverage(game,tactics,false,null).counts.is_empty() and tracker.units.is_empty(),"Identical new-attempt IDs/stats never inherit stale tracking")
 root.size=Vector2i(1440,900)
 var app=load("res://main.tscn").instantiate();app.settings_path=""
 app.save_path=Shutdown.fixture_save("tracked-threats","POEM_TRACKING_TEST_WORKSPACE")
 root.add_child(app);await process_frame
 app.game.start_battle();app.make_map();app.show_battle();app.preferences.values.auto_end=false
 before=app.game.save_data("battle").duplicate(true);enemies=app.game.living("enemy")
 app.click_tile(app.game.pos(enemies[0]));app.ui.find_child("TrackEnemyRange",true,false).pressed.emit()
 assert(app.tracked_threats.contains(enemies[0]) and app.ui.find_child("TrackEnemyRange",true,false).text.ends_with("on"))
 app.cancel_selection();assert(app.markers.get_node_or_null("TrackedRange")!=null and not app.show_danger)
 app.click_tile(app.game.pos(enemies[1]));var key=InputEventKey.new();key.pressed=true;key.keycode=KEY_T
 app._input(key);assert(app.tracked_threats.units.size()==2)
 key.echo=true;app._input(key);assert(app.tracked_threats.units.size()==2);key.echo=false
 inspect_overlay(app);app.toggle_danger();assert(app.show_danger);inspect_overlay(app)
 verify_overlap(app)
 app.toggle_danger();inspect_overlay(app)
 assert(app.game.save_data("battle")==before)
 app.cancel_selection();var ally=app.game.units[0];app.click_tile(app.game.pos(ally))
 app._input(key);assert(app.tracked_threats.units.size()==2,"Tracking shortcut cannot mark an ally")
 var destination=app.game.pos(ally)
 for tile in app.game.reachable(ally):
  if app.game.at(tile)==null:destination=tile;break
 app.click_tile(destination)
 while app.busy:await process_frame
 inspect_overlay(app);assert(app.tracked_threats.units.size()==2)
 app.cancel_selection();inspect_overlay(app);assert(app.game.save_data("battle")==before,"Movement undo retains annotations and exact campaign state")
 app.show_options("battle");app._input(key);app.close_options();assert(app.tracked_threats.units.size()==2)
 app.selected=enemies[0];app.update_side();app.busy=true;app.toggle_tracked_threat();assert(app.tracked_threats.units.size()==2);app.busy=false
 app.game.phase="enemy";app.toggle_tracked_threat();assert(app.tracked_threats.units.size()==2)
 var choice=app.tactics.plan(app.game,enemies[1]);assert(choice.position!=app.game.pos(enemies[1]))
 assert(app.game.move_unit(enemies[1],choice.position));app.refresh_pieces();app.highlight();inspect_overlay(app)
 app.game.phase="player";enemies[0].hp=0;app.selected=null;app.highlight();app.update_side()
 assert(app.tracked_threats.units.size()==1 and app.tracked_threats.contains(enemies[1]));inspect_overlay(app)
 app.click_tile(app.game.pos(enemies[1]));app._input(key)
 assert(app.tracked_threats.units.is_empty() and app.markers.get_node_or_null("TrackedRange")==null)
 for chapter in range(12):
  app.game.trials.flags.reset_pressure=true;app.game.trials.pressure=1
  app.game.chapter=chapter;app.game.start_battle();app.make_map();app.show_battle()
  var enemy=app.game.living("enemy")[0];app.click_tile(app.game.pos(enemy));app.toggle_tracked_threat()
  for dimensions in [Vector2(1024,640),Vector2(1280,720),Vector2(1440,900)]:
   app.ui.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT);app.ui.size=dimensions;await settle()
   var panel=app.side.get_parent().get_global_rect()
   if panel.end.y>dimensions.y-20:
    print("Overflow chapter=",chapter," size=",dimensions," panel=",panel)
    for child in app.side.get_children():print(child.get_class()," ",child.get_global_rect()," ",child.text if child is Label or child is Button else "")
   assert(panel.end.y<=dimensions.y-20,"Commander details and both range controls fit at every supported size")
   for button in app.side.find_children("*","Button",true,false):assert(panel.grow(1).encloses(button.get_global_rect()),"Both range buttons remain within the sidebar width")
   assert(app.battle_hint.get_line_count()==1)
  inspect_overlay(app)
  app.game.start_battle();app.make_map();app.show_battle()
  assert(app.tracked_threats.units.is_empty() and app.markers.get_node_or_null("TrackedRange")==null)
 verify_staff_range(app)
 await Shutdown.dispose(app);await process_frame
 print("PASS: independent tracked threat areas, actual pointer/keyboard controls, held-key/busy/menu guards, movement/undo updates, exact overlay coverage, death/retry cleanup, raised ground and 36 commander layouts without campaign/RNG changes")
 quit()

func verify_overlap(app):
 var counts={}
 for enemy in app.game.Fog.enemies(app.game):
  for tile in app.tactics.threatened_tiles(app.game,enemy):counts[tile]=int(counts.get(tile,0))+1
 var overlap=counts.keys().filter(func(tile):return counts[tile]>1)[0]
 var single=counts.keys().filter(func(tile):return counts[tile]==1)[0]
 var tracked=app.tracked_threats.coverage(app.game,app.tactics,true,app.selected).tracked
 for tile in [single,overlap]:
  app.terrain_card.inspect(app.game,tile,app.selected)
  var count=int(counts[tile])
  assert(app.terrain_card.attack_warning.text==("Attack reach · %d %s"%[count,"foe" if count==1 else "foes"]))
  var pinned=tracked.has(tile)
  var layer=app.markers.get_node("TrackedRange" if pinned else "DangerRange")
  var arrays=layer.mesh.surface_get_arrays(0)
  var vertices=arrays[Mesh.ARRAY_VERTEX]
  var colors=arrays[Mesh.ARRAY_COLOR]
  var alpha=-1.0
  for index in range(0,vertices.size(),30):
   if Vector2i(roundi(vertices[index].x),roundi(vertices[index].z))!=tile:continue
   alpha=colors[index].a
   break
  var expected_alpha=(.28 if pinned else .24)+clampi(count-1,0,2)*.14
  assert(absf(alpha-expected_alpha)<.01,"Overlap is darker within the same tracking color")
 app.highlight({})
 assert(not app.terrain_card.attack_warning.visible and not app.markers.has_node("DangerRange"))
 app.highlight()
 print("PASS: the battle map counts each shown foe once, shades overlapping attack reach, and clears both during a concealed presentation")

func verify_staff_range(app):
 var chronicle=app.roads_between_campaign()
 var game=Rules.new(chronicle.content);app.game=game;app.story=chronicle.story
 assert(Debug.start(game,"bane_of_the_archive",42))
 var medic=game.living("enemy").filter(func(unit):return unit.job=="Warden")[0]
 medic.x=9;medic.y=4;medic.item="wane_staff";medic.ai="guard"
 game.normalize_equipment(medic)
 var near=Vector2i(6,4);var far=Vector2i(5,4)
 var before=game.save_data("battle").duplicate(true)
 var projected=app.tactics.staff_threatened_tiles(game,medic)
 assert(projected.get(near)=="Wither" and not projected.has(far))
 assert(app.tactics.threatened_tiles(game,medic).is_empty())
 app.make_map();app.show_battle()
 app.toggle_danger()
 assert(app.show_danger and app.markers.has_node("StaffThreatRange"))
 app.preview_route(near)
 assert(app.terrain_card.staff_warning.text=="Staff reach · Wither")
 app.preview_route(far)
 assert(not app.terrain_card.staff_warning.visible)
 app.toggle_danger()
 assert(not app.markers.has_node("StaffThreatRange"))
 app.click_tile(game.pos(medic));app.toggle_tracked_threat();app.cancel_selection()
 assert(app.tracked_threats.contains(medic) and app.markers.has_node("StaffThreatRange"))
 assert(game.save_data("battle")==before)
 medic.ai="sentry"
 var open=app.tactics.staff_threatened_tiles(game,medic)
 assert(open.has(far))
 var gap={Vector2i(9,4):true,Vector2i(5,4):true}
 assert(app.tactics.staff_threatened_tiles(game,medic,gap).is_empty(),"Preview cannot reach a known tile by walking through unscouted ground")
 medic.acted=true;medic.frozen=true
 assert(not app.tactics.staff_threatened_tiles(game,medic).has(far),"Freeze removes movement while preserving in-place cast range")
 assert(app.tactics.staff_threatened_tiles(game,medic).has(near))
 medic.asleep=true
 assert(app.tactics.staff_threatened_tiles(game,medic).is_empty())
 medic.erase("asleep")
 game.Wear.spend(game,medic,3)
 assert(app.tactics.staff_threatened_tiles(game,medic).is_empty())
 medic.weapon_uses.clear()
 game.trials.flags.fog=true
 medic.x=12;medic.y=6
 assert(not game.Fog.known(game,game.pos(medic)))
 app.highlight();assert(not app.markers.has_node("StaffThreatRange") and not app.tracked_threats.contains(medic))
 assert(app.tactics.staff_threatened_tiles(game,medic).is_empty())
 var hidden=game.living("enemy").filter(func(unit):return unit.weapon!="staff" and not game.Fog.known(game,game.pos(unit)))[0]
 assert(app.tracked_threats.coverage(game,app.tactics,false,hidden).counts.is_empty())
 app.tracked_threats.units=[hidden.duplicate(true)]
 app.tracked_threats.restore_after_recall(game)
 assert(app.tracked_threats.units.is_empty(),"A recall drops tracks for units outside restored sight")
 var sight=game.Fog.sight(game)
 var occupied=game.occupied_tiles()
 var expected={}
 for unit in game.Fog.enemies(game,sight):
  var ordinary=app.tactics.threatened_tiles(game,unit)
  assert(app.tactics.threatened_tiles(game,unit,occupied,sight)==ordinary)
  for tile in ordinary:expected[tile]=int(expected.get(tile,0))+1
 assert(occupied==game.occupied_tiles(),"A shared occupancy snapshot keeps hidden blockers for other callers")
 assert(app.tracked_threats.coverage(game,app.tactics,true,null).counts==expected)
 print("PASS: staff seals support All and Track, respect casting range, blocked paths, immobilization and wear, expose no unseen casters, and leave the campaign untouched")
