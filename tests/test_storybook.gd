extends SceneTree
const Draft=preload("res://scripts/campaign_draft.gd")
const Rules=preload("res://scripts/rules.gd")
const Book=preload("res://scripts/storybook_field.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Tactics=preload("res://scripts/tactics.gd")
const FieldChart=preload("res://scripts/battle_map_inset.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
const Vertices=preload("helpers/authored_vertices.gd")
const Overlay=preload("res://scripts/map_overlay.gd")

func _initialize():call_deferred("run")

func run():
 var draft=Draft.new();draft.load_storybook_template()
 assert(draft.playtest_problem().is_empty(),draft.playtest_problem())
 var copy=Draft.new();assert(copy.decode(draft.encode()).is_empty())
 assert(copy.save_signature()==draft.save_signature())
 var fog_only=draft.data.chapters[0].level.duplicate(true)
 fog_only.site_scenes=[]
 assert(Rules.Fog.supports_fog(fog_only));fog_only.erase("fog_enabled")
 assert(not Rules.Fog.supports_fog(fog_only))
 var compiled=draft.compile()
 var leader=compiled.content.roster.filter(func(person):return person.id=="lyra")[0]
 assert(leader.ending.contains("fresh footprints"))
 var game=Rules.new(compiled.content);Draft.prepare_playtest(game,compiled.settings,0,69517,0)
 game.start_battle()
 assert(game.board_size()==Vector2i(32,22) and game.Fog.active(game) and game.trials.flags.engineering)
 assert(not game.Fog.known(game,Vector2i(19,6)))
 var north=game.info().site_scenes[0];var south=game.info().site_scenes[1]
 var west=game.living("player")[0];var opponent=game.at(Vector2i(19,6))
 west.x=13;west.y=8
 assert(game.Winch.control(game,west).id==north.id)
 assert(game.Winch.water_span(north).all(func(tile):return game.terrain(tile)=="~"))
 var landing=game.Winch.far_bank(north)
 var before=game.Fog.sight(game)
 var preview=game.Fog.ink_road_preview(game,north,game.board_size(),before)
 assert(preview==[landing])
 assert(game.Winch.lower(game,west).id==north.id and west.acted)
 assert(game.Winch.control(game,west).is_empty())
 assert(game.Winch.water_span(north).all(func(tile):return game.terrain(tile)=="="))
 assert(game.Winch.water_span(south).all(func(tile):return game.terrain(tile)=="~"))
 assert(game.reachable(opponent,game.occupied_tiles(),10).has(Vector2i(15,8)))
 assert(game.Fog.known(game,landing) and not game.Fog.known(game,landing+Vector2i.RIGHT))
 west.x=6;west.y=10
 var resumed=Rules.new(compiled.content)
 assert(resumed.import_code(game.export_code("battle"))=="battle" and resumed.terrain(Vector2i(15,8))=="=")
 assert(resumed.Fog.known(resumed,landing) and not resumed.Fog.known(resumed,landing+Vector2i.DOWN))
 assert(game.Winch.water_span(north).all(func(tile):return resumed.Fog.known(resumed,tile)))
 var scout=resumed.living("player").filter(func(unit):return unit.id=="ivo")[0]
 scout.x=18;scout.y=8
 var light=resumed.info().site_scenes.filter(func(site):return site.id=="margin_lantern")[0]
 assert(not resumed.Fog.known(resumed,Vector2i(22,9)))
 assert(resumed.wait_unit(scout) and resumed.complete_site_scene(light).lit)
 assert(resumed.Fog.known(resumed,Vector2i(22,9)))
 var renderer=preload("res://scripts/scenery.gd").new();renderer.batching_enabled=false
 var world=Node3D.new();root.add_child(world);renderer.landscape(world,resumed)
 assert(world.has_node("OpenFolio") and world.has_node("FoldedLandmarks") and world.has_node("MarginalLantern"))
 var pages=world.get_node("GatheredPages") as MeshInstance3D
 var page_bounds=pages.mesh.get_aabb()
 assert(page_bounds.end.y<0 and page_bounds.size.x>game.board_size().x)
 assert(page_bounds.size.y>.48 and world.has_node("LeatherCover") and world.has_node("FolioGutter"))
 var river=world.get_node("RiverWash")
 assert(river.material_override.shader==Book.River)
 var colors=river.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
 var tiles=0
 for row in resumed.info().map:tiles+=row.count("~")
 assert(colors.size()==tiles*6 and colors.count(Color(0,0,0,0))>0)
 assert(colors.count(Color(1,0,0,0))>0 and colors.count(Color(0,1,0,0))>0)
 assert(world.has_node(Book.ink_name(Vector2i(15,8))) and not world.has_node(Book.ink_name(Vector2i(15,15))))
 var partially_painted=[false]
 var observe_stroke=func():
  var stroke=world.get_node(Book.ink_name(Vector2i(14,8))+"/Stroke")
  if stroke.scale.x<.08 or stroke.scale.x>.94:return
  var brush=world.get_node("DrawingBrush")
  assert(brush.has_node("InkBristles") and absf(brush.position.x-(13.5+stroke.scale.x))<.028)
  var wet=stroke.get_node("WetInk")
  assert(wet.material_override.albedo_color.a>0 and wet.mesh.get_aabb().size.x<stroke.get_meta("length"))
  partially_painted[0]=true
 process_frame.connect(observe_stroke)
 var sound_edges=[]
 var sound=func():sound_edges.append(world.get_node("DrawingBrush").position.x)
 await Book.draw_crossing(renderer,world,north,sound)
 process_frame.disconnect(observe_stroke)
 assert(partially_painted[0] and not world.has_node("DrawingBrush") and world.find_child("WetInk",true,false)==null)
 assert(sound_edges.size()==game.Winch.water_span(north).size())
 for index in sound_edges.size():assert(is_equal_approx(sound_edges[index],13.5+index))
 assert(is_equal_approx(world.get_node(Book.ink_name(Vector2i(15,8))+"/Stroke").scale.x,1))
 var arena=Node3D.new();root.add_child(arena)
 var crossing=renderer.combat_context(resumed,{"x":15,"y":8},{"x":17,"y":8})
 renderer.battle_landscape(arena,Vector3.ZERO,crossing)
 assert(arena.has_node("ArenaFolio") and arena.has_node("ArenaInkRoad") and not arena.has_node("PaperStronghold"))
 var ink=arena.get_node("ArenaInkRoad").material_override
 assert(ink.get_shader_parameter("pigment")==Book.road_pigment(north))
 assert(not ink.get_shader_parameter("gilded") and not ink.get_shader_parameter("lit"))
 var wash=arena.get_node("ArenaInkRiver").material_override
 assert(wash.shader==world.get_node("RiverWash").material_override.shader and wash.get_shader_parameter("arena_wash"))
 assert(not world.get_node("RiverWash").material_override.get_shader_parameter("arena_wash"))
 assert(wash.get_shader_parameter("deck_pigment")==Book.road_pigment(north))
 assert(arena.get_node("InkWell").position.z>0.0)
 arena.free();world.free()
 for direction in [-1.0,1.0]:
  var context=renderer.combat_context(resumed,{"x":28,"y":6},{"x":29,"y":6},direction)
  assert(context.folio_gate_side==direction and not context.ink_bridge)
  var court=Node3D.new();root.add_child(court)
  renderer.battle_landscape(court,Vector3.ZERO,context)
  assert(not court.has_node("ArenaInkRiver"))
  var gate=court.get_node("PaperStronghold")
  assert(signf(gate.position.x)==direction and gate.has_node("FoldedKeep/GildedDoorArch") and gate.has_node("GiltFoldLines"))
  court.free()
 check_index_ending(compiled,resumed)
 check_chained_ink_roads()
 check_crossing_response(compiled)
 check_gilded_ink_road()
 check_linked_folio()
 check_unbound_cover()
 check_opening_crossing()
 check_engravers_well()
 check_scouted_landing()
 check_enemy_ink_eraser()
 check_margin_engraver()
 check_fading_ink()
 await check_return_ink()
 check_shared_ink()
 await check_crooked_road()
 await check_paper_door()
 check_last_margin_door()
 check_fold_passage()
 check_forked_ink()
 check_endpaper()
 await check_ink_tide()
 check_ink_seal()
 check_copyist_summons()
 await check_title_entry(compiled)
 print("PASS: the editable tome opens from the title, fog reveals its far bank, each painted road is shared and serialized, and the map and duel use the same folio")
 quit()

func check_scouted_landing():
 var draft=Draft.new();draft.load_binders_folio_template()
 var copy=Draft.new();assert(copy.decode(draft.encode()).is_empty())
 assert(copy.playtest_problem().is_empty(),copy.playtest_problem())
 var compiled=copy.compile()
 var game=Rules.new(compiled.content)
 assert(Debug.FOLIO_BINDING_LIGHT in Debug.choices(game))
 assert(Debug.start(game,Debug.FOLIO_BINDING_LIGHT.id,7108))
 var initial=game.export_code("battle")
 var bank=Vector2i(13,18)
 var landing=Vector2i(17,18)
 var guard_tile=Vector2i(19,17)
 var painter=game.at(bank)
 var site=game.Winch.control(game,painter)
 var span=game.Winch.water_span(site)
 assert(site.id=="binding_ink" and game.Winch.far_bank(site)==landing)
 var scenery=preload("res://scripts/scenery.gd").new();scenery.batching_enabled=false
 var folio=Node3D.new();root.add_child(folio);scenery.landscape(folio,game)
 var shelter=folio.get_node("FoldedShelter_binding_shelter")
 var near_shelter={"x":18,"y":17};var guard=game.at(guard_tile)
 assert(not shelter.visible and shelter.get_meta("scouting_tile")==landing)
 assert(scenery.combat_context(game,near_shelter,guard).folio_shelter.is_empty())
 assert(game.Winch.landing_in_fog(game,site,bank) and not game.Fog.known(game,guard_tile))
 assert(game.Winch.lower(game,painter).is_empty() and game.export_code("battle")==initial)
 var ranger=game.at(Vector2i(12,16))
 assert(game.move_unit(ranger,Vector2i(13,17)) and game.Fog.known(game,landing))
 assert(not game.Fog.known(game,guard_tile))
 var seen=game.Fog.sight(game)
 var expected=game.Fog.ink_road_preview(game,site,game.board_size(),seen)
 assert(guard_tile in expected and landing not in expected)
 assert(game.Winch.lower(game,painter)==site and painter.acted)
 assert(game.Fog.discoveries(game,seen).enemies.has(guard_tile))
 Book.refresh_sites(folio,game)
 assert(shelter.visible and shelter.has_node("PaperChimney") and shelter.has_node("TonicBottle"))
 var context=scenery.combat_context(game,near_shelter,guard)
 var reverse=scenery.combat_context(game,near_shelter,guard,-1.0)
 assert(context.folio_shelter.id=="binding_shelter" and context.folio_shelter.x==-reverse.folio_shelter.x)
 var arena=Node3D.new();root.add_child(arena);scenery.battle_landscape(arena,Vector3.ZERO,context)
 var close_shelter=arena.get_node("FoldedShelter_binding_shelter")
 assert(close_shelter.scale.x>shelter.scale.x and close_shelter.position.z<0.0 and close_shelter.has_node("TonicBottle"))
 var margin=Book.folded_shelter(scenery,folio,Vector3.ZERO,"fold_shelter")
 assert(margin.has_node("WaterCup") and margin.has_node("FoldedCloth"))
 arena.free();folio.free()
 assert(span.all(func(tile):return game.terrain_profile(tile)==Rules.SHELTERED_INK))
 assert(game.reachable(game.at(guard_tile),{},5).has(span[-1]))
 assert(game.import_code(game.export_code("battle"))=="battle")
 assert(span.all(func(tile):return game.terrain(tile)=="="))
 assert(game.rewind.use(game) and not game.Fog.known(game,landing))
 assert(span.all(func(tile):return game.terrain(tile)=="~"))
 assert(game.Fog.raise_lantern(game,game.at(Vector2i(12,18))) and game.Fog.known(game,landing))
 assert(game.Winch.lower(game,game.at(bank))==site)
 assert(game.import_code(initial)=="battle")
 game.trials.flags.fog=false
 assert(game.Winch.lower(game,game.at(bank))==site)
 var no_fog=draft.data.chapters[0].level.duplicate(true)
 no_fog.fog_enabled=false
 no_fog.site_scenes=no_fog.site_scenes.filter(func(entry):return not entry.get("signal_light",false))
 for entry in no_fog.site_scenes:
  if entry.has("floodgate"):
   entry.floodgate.erase("light_radius")
   entry.floodgate.erase("light_turns")
 assert(draft.battle_problem(no_fog)=="Scouted landings need a storybook battlefield with fog support.")
 print("PASS: the binding road requires current sight, opens with a Ranger or lantern, protects both armies and survives transfer and recall")

func check_shared_ink():
 var draft=Draft.new();draft.load_binders_folio_template()
 var copied=Draft.new()
 assert(copied.decode(draft.encode()).is_empty() and copied.playtest_problem().is_empty())
 var wells=copied.data.chapters[0].level.site_scenes.filter(func(site):return site.get("floodgate",{}).get("ink_supply","")=="Blue ink")
 assert(wells.size()==2)
 var original=wells[1].floodgate.ink_supply
 wells[1].floodgate.erase("ink_supply")
 assert(copied.battle_problem(copied.data.chapters[0].level)=="Give each shared ink supply at least two wells.")
 wells[1].floodgate.ink_supply=original
 var game=Rules.new(copied.compile().content)
 assert(Debug.FOLIO_BLUE_INK in Debug.choices(game) and Debug.start(game,Debug.FOLIO_BLUE_INK.id,64855))
 var north=Vector2i(22,9);var south=Vector2i(22,17);var foe_tile=Vector2i(26,12)
 var upper=game.Winch.control(game,game.at(north));var lower=game.Winch.control(game,game.at(south))
 var start=game.export_code("battle")
 var before=game.Fog.sight(game)
 var preview=game.Fog.ink_road_preview(game,upper,game.board_size(),before)
 assert(not before.has(foe_tile) and foe_tile in preview and game.terrain(Vector2i(24,9))=="~")
 var chart=FieldChart.new();chart.refresh(game)
 assert(chart.ink_paths.has(north) and chart.ink_paths.has(south))
 assert(game.Winch.lower(game,game.at(north))==upper and game.terrain(Vector2i(24,9))=="=")
 chart.refresh(game)
 assert(chart.sites[south]=="dry_well" and not chart.ink_paths.has(south) and not chart.ink_paths.has(north))
 chart.free()
 assert(game.Fog.known(game,foe_tile) and game.ink_deadlines=={"clasp_ink":6})
 assert(game.Winch.ink_spent_elsewhere(game,lower) and game.Winch.lower(game,game.at(south)).is_empty())
 assert(not game.at(south).acted and game.terrain(Vector2i(24,17))=="~")
 var impossible=game.save_data("battle").duplicate(true)
 impossible.story_seen.append(game.site_scene_token(lower))
 assert(not game.valid_save(impossible))
 assert(game.import_code(game.export_code("battle"))=="battle" and game.Winch.ink_spent_elsewhere(game,lower))
 assert(game.rewind.use(game) and not game.Winch.ink_spent_elsewhere(game,lower))
 assert(game.Winch.lower(game,game.at(south))==lower and game.terrain(Vector2i(24,17))=="=")
 assert(game.ink_deadlines.is_empty() and not game.Fog.known(game,foe_tile) and game.Winch.ink_spent_elsewhere(game,upper))
 assert(game.import_code(start)=="battle" and game.Winch.lower(game,game.at(north))==upper)
 game.next_player_turn()
 game.next_player_turn()
 assert(not game.Fog.known(game,foe_tile) and game.terrain(Vector2i(24,9))=="~")
 assert(game.Winch.lower(game,game.at(south)).is_empty() and game.Winch.lower(game,game.at(north))==upper)
 print("PASS: the blue wells offer exclusive shared crossings, persist their choice through transfer and fading, and reset with phase recall")

func check_paper_door():
 var draft=Draft.new();draft.load_binders_folio_template()
 var copied=Draft.new();assert(copied.decode(draft.encode()).is_empty() and copied.playtest_problem().is_empty())
 var game=Rules.new(copied.compile().content)
 assert(Debug.FOLIO_DOOR in Debug.choices(game) and Debug.start(game,Debug.FOLIO_DOOR.id,61937))
 var painter=game.at(Vector2i(10,13));var wall=Vector2i(11,13);var far=Vector2i(12,13)
 var cutter=game.at(far);var door=game.Winch.paper_control(game,painter)
 assert(painter.id=="oren" and door.id=="paper_door" and cutter.name=="Page cutter")
 var before=game.Fog.sight(game)
 var preview=game.Fog.paper_door_preview(game,door,before)
 assert(not before.has(far) and far in preview and game.terrain(wall)=="#")
 var chart=FieldChart.new();chart.refresh(game)
 assert(chart.sites[Vector2i(10,13)]=="paper_door" and chart.ink_paths[Vector2i(10,13)]==[[Vector2i(10,13),wall,far]])
 assert(far not in chart.enemies and not chart.ink_paths.has(Vector2i(13,12)))
 chart.free()
 assert(not game.reachable(painter,{},4).has(far) and game.reachable(painter,{},4,true).get(far)==4)
 assert(not game.reachable(cutter,{},3).has(wall))
 game.trials.flags.engineering=false
 assert(game.Winch.draw_door(game,painter).is_empty() and not painter.acted)
 game.trials.flags.engineering=true
 assert(game.wait_unit(painter) and door not in game.pending_site_scenes() and game.terrain(wall)=="#")
 assert(game.rewind.use(game))
 painter=game.at(Vector2i(10,13));cutter=game.at(far)
 assert(game.Winch.draw_door(game,painter)==door and painter.acted and game.Winch.draw_door(game,painter).is_empty())
 assert(game.terrain(wall)=="p" and game.reachable(painter,{},4)[far]==2 and game.reachable(cutter,{},1).has(wall))
 assert(game.Fog.sight(game).keys().filter(func(tile):return not before.has(tile))==preview)
 var renderer=preload("res://scripts/scenery.gd").new();renderer.batching_enabled=false
 var field=Node3D.new();root.add_child(field);renderer.landscape(field,game)
 var fold=field.get_node("PaperDoor_paper_door/PaperFold")
 assert(is_equal_approx(fold.rotation.x,-PI*.5))
 var sounds=[]
 await Book.draw_door(renderer,field,door,func():sounds.append(true),func():return false)
 assert(sounds.size()==1 and is_equal_approx(fold.rotation.x,-PI*.5) and not fold.get_parent().has_node("DrawingBrush"))
 await Book.draw_door(renderer,field,door,func():pass,func():return true)
 assert(is_equal_approx(fold.rotation.x,-PI*.5) and fold.get_node("DoorOutline").visible)
 field.free()
 assert(game.import_code(game.export_code("battle"))=="battle" and game.terrain(wall)=="p" and game.Fog.known(game,far))
 assert(game.rewind.use(game) and game.terrain(wall)=="#" and not game.Fog.known(game,far))
 print("PASS: drawing the paper door opens a shared shortcut, reveals the precise fog preview and survives battle transfer and phase recall")

func check_last_margin_door():
 var draft=Draft.new();draft.load_binders_folio_template()
 assert(draft.playtest_problem().is_empty(),draft.playtest_problem())
 var last_page=draft.battle_level(1).duplicate(true)
 last_page.site_scenes=last_page.site_scenes.filter(func(site):return not site.has("floodgate") or site.position[0]<24)
 assert(draft.battle_problem(last_page).contains("Connect the paper door"))
 var compiled=draft.compile()
 var binder=compiled.story.chapters[0].opening.filter(func(line):return line.speaker=="the_binder")
 assert(binder.size()==1 and binder[0].text.contains("stay where I put you"))
 var portraits=load("res://scripts/portraits.gd").new()
 assert(portraits.Commanders.speaker_name("the_binder")=="The Binder")
 assert(portraits.get_dialogue_portrait("the_binder")!=null)
 var game=Rules.new(compiled.content)
 Draft.prepare_playtest(game,compiled.settings,1,20719,0)
 game.trials.flags.tactical_rewind=true;game.start_battle()
 var painter=game.at(Vector2i(8,11));painter.x=30;painter.y=11
 var runner=game.at(Vector2i(8,10));runner.x=30;runner.y=10
 var guard=game.at(Vector2i(31,17));guard.x=30;guard.y=14
 var wall=Vector2i(30,12);var landing=Vector2i(30,13);var watch=Vector2i(30,14)
 var door=game.Winch.paper_control(game,painter)
 assert(door.id=="margin_door" and game.Evac.active(game))
 assert(not game.Fog.known(game,watch) and not game.reachable(runner,{},4).has(landing))
 var sight=game.Fog.sight(game)
 var preview=game.Fog.paper_door_preview(game,door,sight)
 assert(landing in preview and watch in preview)
 game.rewind.begin_phase(game)
 assert(game.Winch.draw_door(game,painter)==door and painter.acted and game.terrain(wall)=="p")
 assert(game.Fog.discoveries(game,sight).enemies.has(watch))
 assert(game.reachable(runner,{},4)[landing]==3 and game.reachable(guard,{},3).has(wall))
 var resumed=Rules.new(compiled.content)
 assert(resumed.import_code(game.export_code("battle"))=="battle" and resumed.terrain(wall)=="p")
 assert(resumed.Fog.known(resumed,watch) and resumed.rewind.use(resumed) and resumed.terrain(wall)=="#")
 assert(not resumed.Fog.known(resumed,watch))
 print("PASS: the Binder opens the story in person and the last-page door reveals a guard and opens a shared route between the exits")

func check_fold_passage():
 var draft=Draft.new();draft.load_binders_folio_template()
 var copy=Draft.new()
 assert(copy.decode(draft.encode()).is_empty() and copy.playtest_problem().is_empty())
 var compiled=copy.compile()
 var near=Vector2i(24,12);var fold=Vector2i(27,12);var landing=Vector2i(27,15)
 var guard=Vector2i(31,17)
 var wells=copy.ink_well_access(copy.battle_level(1))
 assert(wells[near]=="linked" and wells[fold]=="linked")
 var game=Rules.new(compiled.content)
 assert(Debug.FOLIO_FOLD_PASSAGE in Debug.choices(game))
 assert(Debug.start(game,Debug.FOLIO_FOLD_PASSAGE.id,73519))
 var oren=game.at(near);var sera=game.at(Vector2i(24,13));var keeper=game.at(guard)
 var first=game.Winch.control(game,oren)
 assert(first.id=="fold_bank_ink" and game.Winch.far_bank(first)==fold and keeper.name=="Slit keeper")
 assert(not game.reachable(sera).has(fold) and not game.Fog.known(game,guard))
 assert(game.Winch.lower(game,oren)==first and oren.acted)
 assert(game.move_unit(sera,fold) and not game.reachable(sera).has(landing))
 var second=game.Winch.control(game,sera)
 assert(second.id=="fold_ledge_ink" and game.Winch.far_bank(second)==landing)
 var seen=game.Fog.sight(game)
 assert(not seen.has(guard) and guard in game.Fog.ink_road_preview(game,second,game.board_size(),seen))
 var chart=FieldChart.new();chart.refresh(game)
 assert(not chart.enemies.has(guard) and chart.ink_paths[fold]==[[fold,Vector2i(27,13),Vector2i(27,14),landing]])
 assert(game.Winch.lower(game,sera)==second and sera.acted)
 assert(game.Fog.discoveries(game,seen).enemies.has(guard))
 chart.refresh(game)
 assert(chart.enemies.has(guard) and not chart.ink_paths.has(near) and not chart.ink_paths.has(fold))
 chart.free()
 var restored=Rules.new(compiled.content)
 assert(restored.import_code(game.export_code("battle"))=="battle")
 for tile in game.Winch.water_span(first)+game.Winch.water_span(second):assert(restored.terrain(tile)=="=")
 assert(restored.Fog.known(restored,guard) and restored.rewind.use(restored))
 assert(restored.terrain(Vector2i(25,12))=="~" and restored.terrain(Vector2i(27,13))=="~")
 assert(not restored.Fog.known(restored,guard))
 print("PASS: two painted strokes form a linked crossing, reveal the Slit keeper, and survive transfer and phase recall")

func check_forked_ink():
 var draft=Draft.new();draft.load_binders_folio_template()
 var copy=Draft.new()
 assert(copy.decode(draft.encode()).is_empty() and copy.playtest_problem().is_empty(),copy.playtest_problem())
 var layout=copy.data.chapters[1].level
 var north=layout.site_scenes.filter(func(site):return site.id=="fold_cover_ink")[0]
 var south=layout.site_scenes.filter(func(site):return site.id=="fold_margin_ink")[0]
 var well=Vector2i(27,6)
 assert(copy.ink_well_access(layout)[well]=="linked")
 north.floodgate.direction="south"
 assert(copy.playtest_problem(1).contains("different directions"))
 north.floodgate.direction="north"
 var compiled=copy.compile()
 var game=Rules.new(compiled.content)
 assert(Debug.FOLIO_FORK in Debug.choices(game) and Debug.start(game,Debug.FOLIO_FORK.id,5731))
 var painter=game.at(well)
 var archer=Vector2i(29,8)
 var options=game.Winch.controls(game,painter).map(func(site):return site.id)
 assert(options==[south.id,north.id] and not game.Fog.known(game,archer))
 assert(game.Winch.lower(game,painter).is_empty() and game.can_act(painter))
 var chart=FieldChart.new();chart.refresh(game)
 assert(chart.ink_paths[well].size()==2 and archer not in chart.enemies)
 var seen=game.Fog.sight(game)
 assert(archer in game.Fog.ink_road_preview(game,south,game.board_size(),seen))
 assert(archer not in game.Fog.ink_road_preview(game,north,game.board_size(),seen))
 assert(game.Winch.lower(game,painter,south.id).id==south.id and painter.acted)
 assert(game.terrain(Vector2i(27,7))=="=" and game.terrain(Vector2i(27,5))=="~")
 assert(game.Fog.known(game,archer) and game.ink_deadlines[south.id]==game.turn+2)
 chart.refresh(game)
 assert(chart.sites[well]=="dry_well" and not chart.ink_paths.has(well) and archer in chart.enemies)
 chart.free()
 var resumed=Rules.new(compiled.content)
 assert(resumed.import_code(game.export_code("battle"))=="battle" and resumed.Fog.known(resumed,archer))
 var turn=resumed.turn
 while resumed.turn<turn+2:
  resumed.begin_enemy_phase();resumed.next_player_turn()
 assert(not resumed.Fog.known(resumed,archer) and resumed.terrain(Vector2i(27,7))=="~")
 assert(resumed.Winch.lower(resumed,resumed.at(well),north.id).is_empty())
 assert(game.rewind.use(game) and game.Winch.lower(game,game.at(well),north.id).id==north.id)
 assert(game.terrain(Vector2i(27,5))=="=" and game.terrain(Vector2i(27,7))=="~")
 assert(game.ink_deadlines.is_empty() and not game.Fog.known(game,archer))
 print("PASS: a forked well previews two paths, lights only the chosen bank, reserves its ink through transfer and fading, and allows a new choice on phase recall")

func check_endpaper():
 var draft=Draft.new();draft.load_binders_folio_template()
 var copy=Draft.new()
 assert(copy.decode(draft.encode()).is_empty() and copy.playtest_problem().is_empty())
 var built=copy.compile()
 var game=Rules.new(built.content)
 assert(Debug.FOLIO_ENDPAPER in Debug.choices(game) and Debug.start(game,Debug.FOLIO_ENDPAPER.id,90381))
 var painter=game.at(Debug.ENDPAPER_COMPANY.oren)
 var well=game.Winch.control(game,painter)
 var span=[Vector2i(25,21),Vector2i(26,21),Vector2i(26,22),Vector2i(27,22)]
 var landing=Vector2i(28,22)
 var ambusher=Vector2i(28,21)
 assert(well.id=="endpaper_well" and game.Winch.water_span(well)==span and game.Winch.far_bank(well)==landing)
 assert(game.at(ambusher).name=="Paper shearer")
 var renderer=preload("res://scripts/scenery.gd").new();renderer.batching_enabled=false
 var world=Node3D.new();root.add_child(world);renderer.landscape(world,game)
 var note=world.get_node("MarginalNote_endpaper_inscription")
 assert(not note.visible and not game.Fog.known(game,ambusher))
 assert(not game.reachable(painter,null,7).has(landing))
 var before=game.Fog.sight(game)
 assert(ambusher in game.Fog.ink_road_preview(game,well,game.board_size(),before))
 assert(game.Winch.lower(game,painter)==well and painter.acted)
 Book.refresh_sites(world,game)
 assert(note.visible and game.Fog.discoveries(game,before).enemies.has(ambusher))
 assert(span.all(func(tile):return game.terrain(tile)=="="))
 world.free()
 var resumed=Rules.new(built.content)
 assert(resumed.import_code(game.export_code("battle"))=="battle")
 resumed.next_player_turn()
 painter=resumed.at(Debug.ENDPAPER_COMPANY.oren)
 assert(resumed.move_unit(painter,Vector2i(26,22)) and resumed.wait_unit(painter))
 resumed.next_player_turn()
 assert(resumed.move_unit(painter,landing) and resumed.wait_unit(painter))
 var inscription=resumed.pending_site_scenes().filter(func(site):return site.id=="endpaper_inscription")[0]
 var old_lines=resumed.Outcomes.lines(built.story,2,"closing",resumed.story_seen)
 resumed.complete_site_scene(inscription)
 assert(resumed.Outcomes.lines(built.story,2,"closing",resumed.story_seen).size()==old_lines.size()+1)
 check_endpaper_seam(built,resumed)
 var fresh=Rules.new(built.content)
 assert(fresh.import_code(game.export_code("battle"))=="battle" and fresh.rewind.use(fresh))
 assert(span.all(func(tile):return fresh.terrain(tile)=="~") and not fresh.Fog.known(fresh,ambusher))
 print("PASS: the endpaper bend lights the ambush and tucked note, opens a walkable flank, adds an optional ending and survives transfer and recall")

func check_endpaper_seam(built,game):
 var token=game.Outcomes.token(1,"endpaper_inscription")
 var cover=built.content.chapters[2]
 assert(game.forward_approaches(cover,[]).is_empty())
 assert(game.forward_approaches(cover,[game.Outcomes.token(1,"margin_engraver")]).is_empty())
 var narrow=game.Evac.points(game)[-1]
 for ally in game.living("player"):
  game.FieldAssists.place(game,ally,narrow)
  ally.acted=false
  assert(game.Evac.depart(game,ally))
 assert(game.result()=="victory" and game.finish_chapter() and game.chapter==2)
 assert(game.Outcomes.lines(built.story,2,"opening",game.story_seen).any(func(line):return "single thread hangs loose" in line.text))
 var split=Rules.new(built.content)
 assert(split.import_code(game.export_code("camp"))=="camp")
 assert(split.deployment_tiles()==cover.deployment_positions)
 var approach=split.forward_approach(split.info(),split.story_seen)
 assert(approach.name=="Unstitched seam" and approach.token==token)
 split.forward_deployment=true;split.forward_approach_token=token
 split.start_battle()
 assert(split.living("player").map(split.pos)==[Vector2i(10,10),Vector2i(10,11),Vector2i(23,15),Vector2i(24,15)])
 assert(split.Fog.active(split) and not split.Fog.known(split,Vector2i(35,9)))
 var sera=split.at(Vector2i(23,15))
 assert(sera.id=="sera" and split.move_unit(sera,Vector2i(26,16)))
 var leaf=split.Winch.control(split,sera)
 assert(leaf.id=="loose_leaf_well" and split.Winch.lower(split,sera)==leaf)
 assert(split.Fog.known(split,Vector2i(34,19)))
 assert(split.Winch.water_span(leaf).all(func(tile):return split.terrain(tile)=="="))
 assert(split.rewind.use(split) and split.at(Vector2i(23,15)).id=="sera")
 assert(not split.Fog.known(split,Vector2i(34,19)) and split.Winch.water_span(leaf).all(func(tile):return split.terrain(tile)=="~"))
 assert(Debug.FOLIO_SEAM in Debug.choices(split) and Debug.start(split,Debug.FOLIO_SEAM.id,90381))
 assert(split.forward_approach(split.info(),split.story_seen).token==token and not split.forward_deployment)
 print("PASS: reading the inscription and evacuating unlocks the optional middle-bank deployment, Sera paints the loose-leaf road, and recall returns both squads")

func check_ink_tide():
 var draft=Draft.new();draft.load_binders_folio_template()
 assert(draft.data.settings.flood_surges)
 var copy=Draft.new();assert(copy.decode(draft.encode()).is_empty())
 assert(copy.playtest_problem().is_empty(),copy.playtest_problem())
 var compiled=copy.compile()
 var game=Rules.new(compiled.content)
 assert(Debug.FOLIO_TIDE in Debug.choices(game) and Debug.start(game,Debug.FOLIO_TIDE.id,20391))
 var north=Vector2i(16,7);var stop=Vector2i(12,6);var distant=Vector2i(28,10)
 assert(game.Flood.imminent(game) and game.Flood.warning_name(game.info())=="Ink tide")
 assert(game.Flood.forecast(game)=="Ink tide after this enemy phase")
 assert(north in game.Flood.known_points(game) and distant not in game.Flood.known_points(game))
 assert(Vector2i(28,17) not in game.Flood.points(game.info().flood))
 var renderer=preload("res://scripts/scenery.gd").new()
 var field=Node3D.new();root.add_child(field);renderer.landscape(field,game)
 var hinge=field.get_node("BlottingFold/PaperHinge")
 assert(hinge.rotation.z>1.0 and not hinge.get_node("InkStain").visible)
 var visible=game.Flood.known_points(game)
 var effect=Overlay.ink_tide(field,visible,func(tile):return .2 if tile==north else 0.0)
 var mesh=effect.mesh.surface_get_arrays(0)
 assert(mesh[Mesh.ARRAY_VERTEX].size()==6*visible.size() and effect.mesh.get_surface_count()==1)
 for vertex in mesh[Mesh.ARRAY_VERTEX]:
  var tile=Vector2i(roundi(vertex.x),roundi(vertex.z))
  assert(tile in visible and tile!=distant and tile!=stop)
  assert(is_equal_approx(vertex.y,.295 if tile==north else .095))
 effect.free()
 var oren_id=game.at(north).id;var vigor=game.at(north).hp
 var safe=game.at(stop);var safe_hp=safe.hp
 var before=game.export_code("battle")
 game.phase="enemy";game.next_player_turn()
 assert(game.turn==6 and game.last_surge.losses[oren_id]==7 and game.at(north).hp==vigor-7)
 assert(game.at(stop).hp==safe_hp and game.Flood.forecast(game)=="Ink tide after enemy phase 8")
 assert(game.import_code(before)=="battle" and game.turn==5 and game.at(north).hp==vigor)
 safe=game.at(stop)
 assert(game.wait_unit(safe))
 var scene=game.pending_site_scenes().filter(func(site):return site.id=="blotting_fold")[0]
 assert(game.complete_site_scene(scene).get("diverted",false) and not game.Flood.active(game))
 var folding=[false]
 var inspect=func():
  if hinge.rotation.z>.20 and hinge.rotation.z<1.0 and not hinge.get_node("InkStain").visible:folding[0]=true
 process_frame.connect(inspect)
 await Book.close_tide_control(field).finished
 process_frame.disconnect(inspect)
 assert(folding[0] and hinge.rotation.z<.1 and hinge.get_node("InkStain").visible)
 hinge.rotation.z=1.14;hinge.get_node("InkStain").hide()
 Book.refresh_tide_control(field,game)
 assert(hinge.rotation.z<.1 and hinge.get_node("InkStain").visible)
 field.free()
 var restored=Rules.new(compiled.content)
 assert(restored.import_code(game.export_code("battle"))=="battle" and not restored.Flood.active(restored))
 restored.phase="enemy";restored.next_player_turn()
 assert(restored.at(north).hp==vigor and restored.last_surge.is_empty())
 assert(game.rewind.use(game) and game.Flood.imminent(game) and not game.at(stop).acted)
 print("PASS: one ink wash stays on visible landings and follows their elevation, the blotting fold closes in motion, and the hazard state survives transfer")

func check_ink_seal():
 var draft=Draft.new();draft.load_binders_folio_template()
 assert(draft.data.settings.ink_seals and draft.playtest_problem().is_empty(),draft.playtest_problem())
 var copy=Draft.new();assert(copy.decode(draft.encode()).is_empty())
 var game=Rules.new(copy.compile().content)
 var tile=Vector2i(10,10)
 var tactics=Tactics.new()
 for lure in [false,true]:
  assert(Debug.FOLIO_SEAL in Debug.choices(game) and Debug.start(game,Debug.FOLIO_SEAL.id,501))
  var site=game.InkSeals.site_at(game,tile)
  assert(game.InkSeals.armed(game,site) and game.InkSeals.known_points(game)==[tile])
  var oren=game.at(Vector2i(9,10));var enemy=game.at(Vector2i(11,10))
  assert(oren.id=="oren" and enemy.name=="Black nib guard")
  if not lure:assert(game.move_unit(oren,tile) and game.wait_unit(oren))
  assert(game.InkSeals.armed(game,site) and oren.get(game.InkSeals.BOUND,false)==false)
  game.begin_enemy_phase()
  var plan=tactics.plan(game,enemy)
  assert(plan.position==(tile if lure else Vector2i(11,10)))
  tactics.apply_plan(game,enemy,plan)
  game.next_player_turn()
  var caught=enemy if lure else oren
  assert(game.last_ink_seals==[caught] and game.pos(caught)==tile)
  assert(game.movement_allowance(caught)==0 and game.reachable(caught).size()==1)
  assert(game.InkSeals.known_points(game).is_empty() and game.site_scene_token(site) in game.story_seen)
  var restored=Rules.new(game.content)
  assert(restored.import_code(game.export_code("battle"))=="battle")
  assert(restored.at(tile).get(game.InkSeals.BOUND,false) and not restored.InkSeals.armed(restored,site))
  restored.Conditions.apply(restored.at(tile),"Restore")
  assert(restored.movement_allowance(restored.at(tile))>0)
  game.begin_enemy_phase()
  if lure:assert(enemy.get(game.InkSeals.BOUND,false) and game.can_act(enemy))
  else:assert(not oren.has(game.InkSeals.BOUND))
  game.next_player_turn()
  assert(not caught.has(game.InkSeals.BOUND) and game.last_ink_seals.is_empty())
 assert(Debug.start(game,Debug.FOLIO_SEAL.id,501))
 var airborne=game.at(Vector2i(9,10))
 airborne.x=tile.x;airborne.y=tile.y;airborne.airborne=true
 game.begin_enemy_phase();game.next_player_turn()
 assert(game.last_ink_seals.is_empty() and game.InkSeals.known_points(game)==[tile])
 print("PASS: both armies can spring a seen ink seal, flyers leave it armed, movement returns after the next friendly phase, and Restore and portable saves preserve the spent seal")

func check_crooked_road():
 var draft=Draft.new();draft.load_binders_folio_template()
 var copy=Draft.new()
 assert(copy.decode(draft.encode()).is_empty() and copy.playtest_problem().is_empty())
 var level=copy.data.chapters[0].level
 var authored=level.site_scenes.filter(func(site):return site.id=="crooked_well")[0]
 authored.floodgate.jog=2
 assert(not copy.playtest_problem().is_empty())
 authored.floodgate.jog=1
 var game=Rules.new(copy.compile().content)
 assert(Debug.FOLIO_CROOKED in Debug.choices(game) and Debug.start(game,Debug.FOLIO_CROOKED.id,71929))
 var painter=game.at(Vector2i(13,12));var scout=game.at(Vector2i(13,13))
 var enemy=game.at(Vector2i(19,13));var well=game.Winch.control(game,painter)
 var span=game.Winch.water_span(well);var landing=game.Winch.far_bank(well)
 assert(span==[Vector2i(14,12),Vector2i(15,12),Vector2i(15,13),Vector2i(16,13)] and landing==Vector2i(17,13))
 var before=game.Fog.sight(game)
 var preview=game.Fog.ink_road_preview(game,well,game.board_size(),before)
 assert(enemy not in game.Fog.enemies(game) and game.pos(enemy) in preview)
 var chart=FieldChart.new();chart.refresh(game)
 assert(chart.ink_paths[game.pos(painter)]==[[game.pos(painter)]+span+[landing]])
 assert(game.pos(enemy) not in chart.enemies)
 chart.free()
 assert(span.all(func(tile):return game.terrain(tile)=="~"))
 assert(game.Winch.lower(game,painter)==well and painter.acted and enemy in game.Fog.enemies(game))
 assert(game.Fog.sight(game).keys().filter(func(tile):return not before.has(tile))==preview)
 assert(game.terrain(Vector2i(16,12))=="~" and game.terrain(Vector2i(14,13))=="~")
 assert(game.reachable(enemy,null,10).has(span[0]))
 assert(game.movement_path(scout,span[-1]).slice(-4)==span)
 var renderer=preload("res://scripts/scenery.gd").new();renderer.batching_enabled=false
 var field=Node3D.new();root.add_child(field);renderer.landscape(field,game)
 var strokes=Book.ink_strokes(field,well)
 assert(strokes.size()==6 and strokes[2].name=="TurnStroke" and strokes[4].name=="TurnStroke")
 for next in range(1,strokes.size()):
  assert(Book.stroke_edge(strokes[next-1],true).distance_to(Book.stroke_edge(strokes[next],false))<.002)
 var sound=[]
 var note=func():sound.append(field.get_node("DrawingBrush").position)
 await Book.draw_crossing(renderer,field,well,note)
 assert(sound.size()==span.size() and sound[2].z>sound[1].z)
 assert(strokes.all(func(stroke):return is_equal_approx(stroke.scale.x,1.0)))
 var origins=strokes.map(func(stroke):return stroke.position)
 var sampled_turns={}
 var sample_retreat=func():
  for index in strokes.size():
   var stroke=strokes[index]
   if stroke.scale.x>.01 and stroke.scale.x<.99 and stroke.name=="TurnStroke":
    sampled_turns[index]=true
   if index>0:assert(strokes[index-1].scale.x+.002>=stroke.scale.x)
   assert(stroke.position.distance_to(origins[index])<=.027)
  return false
 await Book.fade_crossings(field,[well],sample_retreat)
 assert(sampled_turns.size()==2 and strokes.all(func(stroke):return stroke.scale.x<.005))
 for index in strokes.size():
  strokes[index].transform=Transform3D(Basis(Vector3.UP,strokes[index].rotation.y),origins[index])
 await Book.fade_crossings(field,[well],func():return strokes[-1].scale.x<.8)
 assert(strokes[-1].scale.x<.8 and is_equal_approx(strokes[0].scale.x,1.0))
 for index in strokes.size():
  strokes[index].transform=Transform3D(Basis(Vector3.UP,strokes[index].rotation.y),origins[index])
 await Book.blot_crossing(renderer,field,well,true,func():pass,func():return false)
 assert(strokes.all(func(stroke):return stroke.scale.x<.005))
 field.free()
 print("PASS: fading ink retreats through both bends in order and can be skipped before reaching the well")
 assert(game.move_unit(scout,span[-1]) and game.wait_unit(scout))
 assert(game.Winch.blot_problem(game,well).contains("still on the crossing"))
 assert(game.import_code(game.export_code("battle"))=="battle")
 assert(game.at(span[-1]).id=="sera" and game.terrain(span[1])=="=")
 assert(game.rewind.use(game) and span.all(func(tile):return game.terrain(tile)=="~"))
 assert(not game.Fog.known(game,Vector2i(19,13)))
 print("PASS: the crooked road joins four orthogonal tiles, lights its landing, admits both sides and preserves the bend through brush playback, battle transfer and recall")

func check_return_ink():
 var draft=Draft.new();draft.load_binders_folio_template()
 var copy=Draft.new()
 assert(copy.decode(draft.encode()).is_empty() and copy.playtest_problem().is_empty())
 var game=Rules.new(copy.compile().content)
 assert(Debug.choices(game).has(Debug.FOLIO_RETURN) and Debug.start(game,Debug.FOLIO_RETURN.id,65137))
 var near=Vector2i(24,10)
 var far=Vector2i(28,10)
 var scribe=Vector2i(22,9)
 var lyra=game.at(far)
 var road=game.Winch.control(game,lyra)
 assert(road.id=="seam_nib" and game.Winch.crossings_at(game,near)==[road])
 assert(game.Fog.active(game) and not game.Fog.known(game,scribe))
 assert(far in game.Fog.visible_return_wells(game))
 var chart=FieldChart.new()
 chart.refresh(game)
 assert(chart.ink_paths[far][0].front()==far and chart.ink_paths[far][0].back()==near)
 chart.free()
 var before=game.save_data("battle")
 var forecast=game.Fog.ink_road_preview(game,road,game.board_size(),game.Fog.sight(game))
 assert(scribe in forecast and game.save_data("battle")==before)
 game.trials.flags.engineering=false
 assert(game.Winch.control(game,lyra).is_empty() and game.Fog.visible_return_wells(game).is_empty())
 game.trials.flags.engineering=true
 assert(game.Winch.lower(game,lyra)==road and lyra.acted and game.ink_deadlines=={"seam_nib":5})
 assert(game.Winch.crossings_at(game,near).is_empty() and game.Winch.crossings_at(game,far).is_empty())
 assert(game.Fog.known(game,scribe) and game.story_seen.count(game.site_scene_token(road))==1)
 assert(game.import_code(game.export_code("battle"))=="battle" and game.Fog.known(game,scribe))
 var renderer=preload("res://scripts/scenery.gd").new();renderer.batching_enabled=false
 var world=Node3D.new();root.add_child(world);renderer.landscape(world,game)
 assert(world.has_node("ReturnInkWell_seam_nib"))
 var sounds=[]
 var observe=func():sounds.append(world.get_node("DrawingBrush").position.x)
 await Book.draw_crossing(renderer,world,road,observe,Callable(),true)
 assert(sounds.size()==3 and is_equal_approx(sounds[0],27.5) and is_equal_approx(sounds[-1],25.5))
 assert(is_equal_approx(world.get_node(Book.ink_name(Vector2i(27,10))+"/Stroke").position.x,-.5))
 world.free()
 assert(game.rewind.use(game) and game.ink_deadlines.is_empty() and not game.Fog.known(game,scribe))
 assert(game.Winch.control(game,game.at(far)).id=="seam_nib")
 print("PASS: the return well redraws from the far bank, reveals the hidden scribe and retains a single crossing through transfer and recall")

func check_fading_ink():
 var draft=Draft.new();draft.load_binders_folio_template()
 var copy=Draft.new()
 assert(copy.decode(draft.encode()).is_empty() and copy.playtest_problem().is_empty())
 var game=Rules.new(copy.compile().content)
 assert(Debug.choices(game).has(Debug.FOLIO_FADE) and Debug.start(game,Debug.FOLIO_FADE.id,31929))
 var well=Vector2i(24,10)
 var painter=game.at(well)
 var road=game.Winch.control(game,painter)
 var span=game.Winch.water_span(road)
 var archer=Vector2i(29,8)
 assert(game.Fog.active(game) and not game.Fog.known(game,archer))
 assert(game.Winch.lower(game,painter)==road and painter.acted and game.ink_deadlines=={road.id:3})
 assert(span.all(func(tile):return game.terrain(tile)=="=") and game.Fog.known(game,archer))
 game.Fog.record_scouting(game)
 assert(game.scouted_ground.has(archer) and game.scouted_ground[span[1]]=="=")
 assert(game.Winch.ink_deadline_at(game,span[1])==3)
 var invalid=game.save_data("battle",false)
 invalid.ink_deadlines[road.id]=4
 assert(not game.valid_save(invalid))
 assert(game.import_code(game.export_code("battle"))=="battle")
 assert(game.Fog.phase_light_preview(game).due.is_empty())
 game.next_player_turn()
 assert(game.turn==2 and game.ink_deadlines[road.id]==3)
 var clear=game.Fog.phase_light_preview(game)
 assert(clear.due==[road] and clear.fading==[road] and clear.holds.is_empty() and archer in clear.shadow)
 var ally=game.at(Vector2i(23,11))
 assert(game.move_unit(ally,span[0]) and game.wait_unit(ally))
 var held=game.Fog.phase_light_preview(game)
 assert(held.due==[road] and held.fading.is_empty() and held.shadow.is_empty())
 assert(held.holds.size()==1 and held.holds[0].site==road and held.holds[0].tiles==span)
 assert(held.holds[0].blockers=={span[0]:ally.name} and game.Fog.ink_road_blockers(game,[]).is_empty())
 game.next_player_turn()
 assert(game.turn==3 and game.ink_deadlines[road.id]==4 and game.faded_ink_roads.is_empty())
 assert(game.terrain(span[0])=="=" and game.Fog.known(game,archer))
 assert(game.import_code(game.export_code("battle"))=="battle")
 ally=game.at(span[0])
 assert(game.move_unit(ally,Vector2i(24,11)) and game.wait_unit(ally))
 var current=game.Fog.sight(game)
 var snapshot=game.save_data("battle")
 var preview=game.Fog.phase_light_preview(game)
 assert(game.save_data("battle")==snapshot and preview.fading==[road] and archer in preview.shadow)
 game.next_player_turn()
 var remaining=game.Fog.sight(game)
 assert(preview.shadow==current.keys().filter(func(tile):return not remaining.has(tile)))
 assert(game.turn==4 and game.ink_deadlines.is_empty() and game.faded_ink_roads==[road])
 assert(span.all(func(tile):return game.terrain(tile)=="~") and not game.Fog.known(game,archer))
 assert(game.import_code(game.export_code("battle"))=="battle" and game.terrain(span[0])=="~")
 assert(game.scouted_ground.has(archer) and game.at(archer) not in game.Fog.enemies(game))
 var chart=FieldChart.new();chart.refresh(game)
 var pixels=chart.terrain.get_image()
 assert(pixels.get_pixelv(archer)!=pixels.get_pixel(0,0) and archer not in chart.enemies)
 chart.free()
 var invalid_chart=game.save_data("battle",false)
 invalid_chart.scouted_ground[0]="p"
 assert(not game.valid_save(invalid_chart))
 painter=game.at(well)
 assert(game.Winch.lower(game,painter)==road and game.ink_deadlines[road.id]==6)
 assert(game.Fog.known(game,archer) and game.rewind.use(game))
 assert(game.ink_deadlines.is_empty() and not game.Fog.known(game,archer))
 print("PASS: the lit ink road keeps its deadline through saves, waits for units to clear, fades, and can be redrawn or recalled")

func check_enemy_ink_eraser():
 var draft=Draft.new();draft.load_binders_folio_template()
 var level=draft.data.chapters[0].level
 var authored=level.site_scenes[0]
 assert(authored.floodgate.eraser=="Rubric guard" and draft.data.settings.enemy_ink_erasers)
 authored.floodgate.eraser="The Binder"
 assert(draft.playtest_problem().contains("Assign the ink eraser"))
 authored.floodgate.eraser="Rubric guard"
 assert(draft.playtest_problem().is_empty(),draft.playtest_problem())
 var compiled=draft.compile()
 var game=Rules.new(compiled.content)
 assert(Debug.start(game,"folio_eraser",395))
 var tactics=preload("res://scripts/tactics.gd").new()
 var site=game.info().site_scenes[0]
 var bank=game.Winch.far_bank(site)
 var cross=game.Winch.water_span(site)[0]
 var scout=game.living("player").filter(func(unit):return unit.id=="lyra")[0]
 var guard=game.living("enemy").filter(func(unit):return unit.name=="Rubric guard")[0]
 var prepared=game.export_code("battle")
 assert(game.Fog.known(game,bank) and game.terrain(cross)=="=")
 assert(game.Winch.eraser_warning(game,site).contains("Rubric guard"))
 assert(game.move_unit(scout,bank) and game.wait_unit(scout))
 game.begin_enemy_phase()
 assert(tactics.plan(game,guard).action!="erase_ink")
 assert(game.import_code(prepared)=="battle")
 scout=game.living("player").filter(func(unit):return unit.id=="sera")[0]
 assert(game.move_unit(scout,cross) and game.wait_unit(scout))
 game.begin_enemy_phase()
 guard=game.living("enemy").filter(func(unit):return unit.name=="Rubric guard")[0]
 assert(tactics.plan(game,guard).action!="erase_ink")
 assert(game.import_code(prepared)=="battle")
 game.begin_enemy_phase()
 guard=game.living("enemy").filter(func(unit):return unit.name=="Rubric guard")[0]
 game.trials.flags.enemy_ink_erasers=false
 assert(tactics.plan(game,guard).action!="erase_ink")
 game.trials.flags.enemy_ink_erasers=true
 assert(game.Winch.enemy_order(game)[0]==guard)
 var erasure=tactics.plan(game,guard)
 assert(erasure.action=="erase_ink" and erasure.position==bank)
 assert(tactics.apply_plan(game,guard,erasure).is_empty() and erasure.get("ink_erased",false))
 assert(guard.acted and game.pos(guard)==bank and game.terrain(cross)=="~")
 assert(not game.Fog.known(game,bank))
 var resumed=Rules.new(compiled.content)
 assert(resumed.import_code(game.export_code("battle"))=="battle" and resumed.terrain(cross)=="~")
 assert(resumed.enemy_waves.all(func(wave):return wave.unit.name!="Rubric guard"))
 resumed.next_player_turn()
 var painter=resumed.at(Vector2i(13,8))
 assert(painter.id=="oren" and resumed.Winch.lower(resumed,painter).id==site.id and painter.acted)
 assert(resumed.terrain(cross)=="=" and resumed.Fog.known(resumed,bank))
 assert(resumed.rewind.use(resumed) and resumed.terrain(cross)=="~")
 print("PASS: the Rubric guard erases an unguarded road, the landing loses sight, and a saved road can be redrawn")

func check_opening_crossing():
 for linked in [false,true]:verify_opening_crossing(linked)
 print("PASS: both opening editions preserve paper cover, redirect an empty span with its light, and restore either road through saves and recall")

func verify_opening_crossing(linked: bool):
 var draft=Draft.new()
 if linked:draft.load_binders_folio_template()
 else:draft.load_storybook_template()
 var copy=Draft.new();assert(copy.decode(draft.encode()).is_empty())
 assert(copy.playtest_problem().is_empty(),copy.playtest_problem())
 var compiled=copy.compile()
 var game=Rules.new(compiled.content)
 var well=Vector2i(7,10)
 var landing=Vector2i(10,10)
 var keeper=Vector2i(11,9)
 Draft.prepare_playtest(game,compiled.settings,0,40504,0)
 game.trials.flags.tactical_rewind=true
 game.start_battle()
 var painter=game.at(Vector2i(6,10))
 var ally=game.at(Vector2i(6,11))
 var guard=game.at(keeper)
 assert(game.Fog.active(game) and game.Fog.known(game,well))
 assert(guard not in game.Fog.enemies(game))
 assert(game.move_unit(painter,well))
 assert(game.Winch.control(game,painter).is_empty() and game.can_act(painter))
 var crossing=game.Winch.control(game,painter,"blotted_line")
 var grove=game.Winch.control(game,painter,"grove_line")
 assert(grove.id=="grove_line" and game.Winch.far_bank(grove)==Vector2i(6,7))
 assert(crossing.id=="blotted_line" and game.Winch.far_bank(crossing)==landing)
 var span=game.Winch.water_span(crossing)
 assert(span.all(func(tile):return game.terrain(tile)=="~"))
 assert(not game.reachable(ally,{},5,true).has(landing))
 assert(game.reachable(ally,{},20,true).has(landing))
 assert(game.reachable(guard,{},5).get(well,-1)==-1)
 var before=game.Fog.sight(game)
 assert(keeper in game.Fog.ink_road_preview(game,crossing,game.board_size(),before))
 assert(guard not in game.Fog.enemies(game))
 assert(keeper not in game.Fog.ink_road_preview(game,grove,game.board_size(),before))
 assert(game.Winch.lower(game,painter,crossing.id).id==crossing.id and painter.acted)
 assert(span.all(func(tile):return game.terrain(tile)=="="))
 assert(span.all(func(tile):return game.terrain_profile(tile).cover==0))
 assert(guard in game.Fog.enemies(game))
 assert(game.reachable(ally,{},5)[landing]==5 and game.reachable(guard,{},5)[well]==5)
 var restored=Rules.new(compiled.content)
 assert(restored.import_code(game.export_code("battle"))=="battle")
 assert(restored.terrain(span[0])=="=" and restored.Fog.known(restored,keeper))
 assert(restored.Winch.rewrite_source(restored,grove)==crossing)
 assert(restored.Winch.opening_problem(restored,grove,well).is_empty())
 assert(restored.rewind.use(restored) and restored.terrain(span[0])=="~")
 assert(not restored.Fog.known(restored,keeper))
 painter=restored.at(Vector2i(6,10))
 assert(restored.move_unit(painter,well))
 assert(restored.Winch.lower(restored,painter,grove.id).id==grove.id)
 var sheltered=restored.Winch.water_span(grove)
 assert(sheltered.all(func(tile):return restored.terrain(tile)=="=" and restored.terrain_profile(tile)==Rules.SHELTERED_INK))
 assert(restored.terrain(span[0])=="~" and restored.Winch.rewrite_source(restored,crossing)==grove)
 assert(not restored.Fog.known(restored,keeper))
 assert(restored.reachable(restored.at(Vector2i(6,11)),{},6)[sheltered[0]]==3)
 assert(restored.import_code(restored.export_code("battle"))=="battle")
 assert(restored.terrain_profile(sheltered[0])==Rules.SHELTERED_INK)
 var defender=restored.at(Vector2i(6,11)).duplicate(true)
 defender.x=sheltered[0].x;defender.y=sheltered[0].y
 var enemy=restored.at(keeper).duplicate(true)
 enemy.pow+=15
 var protected=restored.forecast(enemy,defender,false,false)
 defender.airborne=true
 assert(restored.defensive_terrain(defender,sheltered[0]).cover==0)
 assert(restored.defensive_terrain(enemy,sheltered[0])==Rules.SHELTERED_INK)
 defender.airborne=false
 var renderer=preload("res://scripts/scenery.gd").new();renderer.batching_enabled=false
 var world=Node3D.new();root.add_child(world);renderer.landscape(world,restored)
 assert(world.has_node(Book.ink_name(sheltered[0])+"/Stroke/PaperCover"))
 world.free()
 var context=renderer.combat_context(restored,enemy,defender)
 assert(context.ink_bridge and context.ink_crossing.sheltered)
 assert(context.ink_crossing.id==grove.id and context.ink_crossing.pigment==Book.road_pigment(grove))
 var arena=Node3D.new();root.add_child(arena)
 renderer.battle_landscape(arena,Vector3.ZERO,context)
 assert(arena.has_node("ArenaPaperCover"))
 arena.free()
 restored.Winch.close_ink_road(restored,grove)
 assert(restored.terrain(sheltered[0])=="~" and restored.terrain_profile(sheltered[0]).cover==0)
 var exposed=restored.forecast(enemy,defender,false,false)
 assert(protected.damage==maxi(1,exposed.damage-2) and protected.hit<exposed.hit)
 assert(restored.rewind.use(restored) and restored.terrain(sheltered[0])=="~")
 verify_ink_rewrite(game,compiled)

func verify_ink_rewrite(game,compiled: Dictionary):
 assert(Debug.FOLIO_REWRITE in Debug.choices(game) and Debug.start(game,Debug.FOLIO_REWRITE.id,40504))
 var well=Vector2i(7,10)
 var east=game.info().site_scenes.filter(func(site):return site.id=="blotted_line")[0]
 var north=game.info().site_scenes.filter(func(site):return site.id=="grove_line")[0]
 var painter=game.at(well)
 var watcher=game.living("enemy").filter(func(unit):return unit.name=="Red ink keeper")[0]
 var target=game.pos(watcher)
 var former_span=game.Winch.water_span(east)
 var next_span=game.Winch.water_span(north)
 var before=game.Fog.sight(game)
 assert(painter.id=="oren" and watcher in game.Fog.enemies(game))
 var change=game.Fog.ink_rewrite_preview(game,north,east)
 assert(target in change.shadow and not change.lit.is_empty())
 assert(game.Fog.sight(game)==before and not painter.acted)
 var blocker=game.living("player").filter(func(unit):return unit.id=="ivo")[0]
 var original=game.pos(blocker)
 blocker.x=former_span[0].x;blocker.y=former_span[0].y
 assert(game.Winch.lower(game,painter,north.id).is_empty() and not painter.acted)
 assert(former_span.all(func(tile):return game.terrain(tile)=="="))
 blocker.x=original.x;blocker.y=original.y
 var opened_before=game.story_seen.duplicate()
 assert(game.Winch.lower(game,painter,north.id)==north and painter.acted)
 assert(former_span.all(func(tile):return game.terrain(tile)=="~"))
 assert(next_span.all(func(tile):return game.terrain_profile(tile)==Rules.SHELTERED_INK))
 var after=game.Fog.sight(game)
 assert(change.lit.all(func(tile):return after.has(tile)) and change.shadow.all(func(tile):return not after.has(tile)))
 assert(watcher not in game.Fog.enemies(game))
 game.Fog.record_scouting(game)
 assert(game.Fog.unconfirmed_reports(game,after).has(target))
 assert(former_span.all(func(tile):return game.scouted_ground[tile]=="~"))
 var both_open=opened_before+[game.site_scene_token(north)]
 assert(not game.Winch.valid_history(game.content.chapters,both_open))
 var resumed=Rules.new(compiled.content)
 assert(resumed.import_code(game.export_code("battle"))=="battle")
 assert(resumed.terrain(former_span[0])=="~" and resumed.terrain(next_span[0])=="=")
 assert(resumed.rewind.use(resumed) and resumed.terrain(former_span[0])=="=" and resumed.terrain(next_span[0])=="~")
 assert(resumed.Fog.known(resumed,target))
 game.begin_enemy_phase();game.next_player_turn()
 assert(game.Winch.lower(game,game.at(well),east.id)==east)
 assert(game.terrain(former_span[0])=="=" and game.terrain(next_span[0])=="~" and game.Fog.known(game,target))
 assert(game.Winch.valid_history(game.content.chapters,game.story_seen))

func check_linked_folio():
 var draft=Draft.new();draft.load_binders_folio_template()
 var transferred=Draft.new()
 assert(transferred.decode(draft.encode()).is_empty())
 assert(transferred.playtest_problem().is_empty(),transferred.playtest_problem())
 var compiled=transferred.compile()
 assert(compiled.content.chapters.size()==3 and compiled.content.section_starts==[0])
 var crossing=Vector2i(14,10)
 for indexed in [false,true]:
  var game=Rules.new(compiled.content)
  Draft.prepare_playtest(game,compiled.settings,0,17165,0);game.start_battle()
  assert(game.Fog.walls_block_sight(game) and game.trials.flags.engineering and not game.Evac.active(game))
  var painter=game.living("player").filter(func(unit):return unit.id=="oren")[0]
  painter.x=22;painter.y=12;painter.xp=43
  if indexed:assert(game.Winch.lower(game,painter).id=="index_ink")
  for foe in game.living("enemy"):foe.hp=0
  assert(game.result()=="victory" and game.finish_chapter())
  assert(game.chapter==1 and not game.completed and game.Evac.active(game))
  var opening: Array=game.Outcomes.lines(compiled.story,1,"opening",game.story_seen)
  assert(opening[-1].text.contains("strokes join the banks" if indexed else "without a splash"))
  var restored=Rules.new(compiled.content)
  assert(restored.import_code(game.export_code("camp"))=="camp")
  restored.start_battle()
  assert(restored.Fog.active(restored) and restored.board_size()==Vector2i(34,24))
  assert(restored.terrain(crossing)==("=" if indexed else "~"))
  var scout=restored.living("player").filter(func(unit):return unit.id=="oren")[0]
  assert(scout.xp==43)
  scout.x=13;scout.y=10
  assert(restored.reachable(scout).has(Vector2i(16,10))==indexed)
  var renderer=preload("res://scripts/scenery.gd").new();renderer.batching_enabled=false
  var world=Node3D.new();root.add_child(world);renderer.landscape(world,restored)
  assert(world.has_node(Book.ink_name(crossing))==indexed)
  world.free()
  assert(restored.import_code(restored.export_code("battle"))=="battle")
  assert(restored.terrain(crossing)==("=" if indexed else "~"))
  for ally in restored.living("player"):
   ally.x=33;ally.y=19
   assert(restored.Evac.depart(restored,ally))
  assert(restored.result()=="victory")
  var ending: Array=restored.Outcomes.lines(compiled.story,1,"closing",restored.story_seen)
  assert(ending.any(func(line):return line.text.contains("fine red thread")))
  assert(restored.finish_chapter() and restored.chapter==2 and not restored.completed)
  var final_ending: Array=restored.Outcomes.lines(compiled.story,2,"closing",restored.story_seen)
  assert(final_ending.any(func(line):return line.text.contains("the woman asks for a chair"))==indexed)
 print("PASS: the linked fog chapters retain the company, index crossing and both ending branches through transfer")

func check_unbound_cover():
 var draft=Draft.new();draft.load_binders_folio_template()
 var edition=draft.compile()
 var game=Rules.new(edition.content)
 assert(Debug.FOLIO_COVER in Debug.choices(game) and Debug.start(game,Debug.FOLIO_COVER.id,71904))
 assert(game.chapter==2 and game.board_size()==Vector2i(38,24) and game.Fog.active(game))
 var north=Vector2i(13,7);var south=Vector2i(13,16)
 var watch=Vector2i(20,7);var keeper=Vector2i(20,16)
 var northern_well=game.Winch.control(game,game.at(north))
 var southern_well=game.Winch.control(game,game.at(south))
 var before=game.Fog.sight(game)
 assert(not before.has(watch) and not before.has(keeper) and not game.Fog.known(game,Vector2i(35,9)))
 var preview=game.Fog.ink_road_preview(game,northern_well,game.board_size(),before)
 assert(watch in preview and keeper not in preview and game.Fog.sight(game)==before)
 assert(Book.road_pigment(northern_well)==game.Winch.INK_PIGMENTS.Copper)
 assert(game.Winch.lower(game,game.at(north))==northern_well and game.at(north).acted)
 assert(game.Fog.known(game,watch) and not game.Fog.known(game,keeper))
 assert(game.Winch.ink_spent_elsewhere(game,southern_well) and game.Winch.lower(game,game.at(south)).is_empty())
 assert(game.reachable(game.at(watch),game.occupied_tiles(),8).has(Vector2i(16,7)))
 var resumed=Rules.new(edition.content)
 assert(resumed.import_code(game.export_code("battle"))=="battle")
 assert(resumed.terrain(Vector2i(16,7))=="=" and resumed.Fog.known(resumed,watch))
 assert(int(resumed.bank_light_deadlines[northern_well.id])==2)
 var scenery=preload("res://scripts/scenery.gd").new();scenery.batching_enabled=false
 var cover=Node3D.new();root.add_child(cover)
 scenery.landscape(cover,resumed)
 var leaf=Vector2i(34,19)
 var stand=cover.get_node("LooseNamesStand")
 var paper=stand.get_node("PaperLeaf")
 assert(not stand.visible and paper.visible and stand.get_meta("scouting_tile")==leaf)
 assert(stand.position.x>33.5 and stand.position.z>18.5)
 var near_leaf={"x":33,"y":18}
 var keeper_guard={"x":34,"y":18}
 assert(scenery.combat_context(resumed,near_leaf,keeper_guard).folio_names.is_empty())
 Book.refresh_sites(cover,resumed,{leaf:true})
 assert(stand.visible and paper.has_node("CrossedOutNames"))
 var clasp=cover.get_node("BinderClasp")
 var goal: Vector2i=resumed.objective_position()
 assert(not clasp.visible and not cover.has_node("FoldedKeep"))
 assert(clasp.get_meta("scouting_tile")==goal and absf(clasp.position.x-goal.x)<.2 and clasp.position.z<goal.y)
 Book.refresh_sites(cover,resumed,{goal:true})
 assert(clasp.visible and clasp.has_node("ClaspAssembly/EngravedTongue/StampedBookbinderMark"))
 var closed_page=clasp.get_node("ClaspPages/PaperSlip1").transform
 Book.set_clasp_open(cover,true)
 assert(is_equal_approx(clasp.get_node("ClaspAssembly/EngravedTongue").rotation.x,Book.CLASP_OPEN))
 var open_page=clasp.get_node("ClaspPages/PaperSlip1").transform
 assert(open_page.origin.z>closed_page.origin.z+.9)
 for direction in [-1.0,1.0]:
  var court=Node3D.new();root.add_child(court)
  var context=scenery.combat_context(resumed,{"x":33,"y":9},{"x":35,"y":9},direction)
  assert(context.has("folio_clasp_x") and context.folio_gate_side==direction)
  scenery.battle_landscape(court,Vector3.ZERO,context)
  var stronghold=court.get_node("PaperStronghold")
  assert(stronghold.has_node("BinderClasp/ClaspAssembly/BrassCatch") and not stronghold.has_node("FoldedKeep"))
  assert(signf(stronghold.position.x)==direction)
  scenery.batcher.combine(court)
  var tongue=stronghold.get_node("BinderClasp/ClaspAssembly/EngravedTongue")
  var pages=stronghold.get_node("BinderClasp/ClaspPages")
  var slip=pages.get_node("PaperSlip1")
  assert(pages.get_child_count()==3 and slip.has_node("WrittenNames") and slip.transform.is_equal_approx(closed_page))
  assert(tongue.has_node("StampedBookbinderMark") and is_equal_approx(tongue.rotation.x,Book.CLASP_CLOSED))
  var unfasten=Book.set_clasp_open(court,true,.48)
  unfasten.pause()
  assert(unfasten.custom_step(.24) and tongue.rotation.x<Book.CLASP_CLOSED)
  assert(slip.position.y>closed_page.origin.y+.16,"The page rises before settling outside the catch")
  unfasten.custom_step(.30)
  assert(is_equal_approx(tongue.rotation.x,Book.CLASP_OPEN))
  assert(slip.transform.is_equal_approx(open_page))
  Book.set_clasp_open(court,false)
  assert(slip.transform.is_equal_approx(closed_page))
  court.free()
 var first={"x":16,"y":7};var second={"x":20,"y":7}
 var lit=scenery.combat_context(resumed,first,second).ink_crossing
 assert(lit.id==northern_well.id and lit.pigment==game.Winch.INK_PIGMENTS.Copper and lit.gilded and lit.lit)
 assert(scenery.combat_context(resumed,second,first,-1.0).ink_crossing==lit)
 var arena=Node3D.new();root.add_child(arena)
 scenery.battle_landscape(arena,Vector3.ZERO,scenery.combat_context(resumed,first,second))
 var lane=arena.get_node("ArenaInkRoad").material_override
 assert(lane.get_shader_parameter("gilded") and lane.get_shader_parameter("lit"))
 arena.free()
 var timed=Rules.new(edition.content)
 assert(timed.import_code(game.export_code("battle"))=="battle")
 timed.Fog.record_scouting(timed)
 var scout=timed.at(Vector2i(11,7))
 assert(timed.move_unit(scout,Vector2i(14,7)) and timed.wait_unit(scout))
 var snapshot=timed.save_data("battle")
 var dimming=timed.Fog.phase_light_preview(timed)
 assert(dimming.dimming==[northern_well] and dimming.fading.is_empty() and watch in dimming.shadow)
 assert(Vector2i(18,7) not in dimming.shadow and timed.save_data("battle")==snapshot)
 timed.next_player_turn()
 assert(timed.turn==2 and timed.terrain(Vector2i(14,7))=="=" and timed.Fog.known(timed,Vector2i(18,7)))
 assert(not timed.Fog.known(timed,watch) and timed.scouted_ground.has(watch) and timed.Fog.phase_light_preview(timed).dimming.is_empty())
 assert(timed.import_code(timed.export_code("battle"))=="battle" and not timed.Fog.known(timed,watch))
 assert(int(timed.bank_light_deadlines[northern_well.id])==2 and timed.Fog.bank_lights_due(timed,2)==[northern_well])
 var dim=scenery.combat_context(timed,first,second).ink_crossing
 assert(dim.gilded and not dim.lit and dim.pigment==lit.pigment)
 scout=timed.at(Vector2i(14,7))
 assert(timed.move_unit(scout,Vector2i(16,7)) and timed.Fog.known(timed,watch))
 var invalid=timed.save_data("battle",false)
 invalid.bank_light_deadlines[northern_well.id]=timed.turn+2
 assert(not timed.valid_save(invalid))
 assert(resumed.rewind.use(resumed) and resumed.terrain(Vector2i(16,7))=="~")
 assert(not scenery.combat_context(resumed,first,second).ink_bridge)
 assert(resumed.bank_light_deadlines.is_empty())
 assert(resumed.Winch.lower(resumed,resumed.at(south)).id==southern_well.id)
 assert(resumed.bank_light_deadlines.is_empty())
 assert(resumed.Fog.known(resumed,keeper) and not resumed.Fog.known(resumed,watch))
 var lower_nib=Vector2i(26,16)
 var lyra=resumed.at(south);lyra.x=lower_nib.x;lyra.y=lower_nib.y;lyra.acted=false
 assert(not resumed.Fog.known(resumed,leaf))
 assert(resumed.Winch.lower(resumed,lyra).id=="loose_leaf_well" and resumed.Fog.known(resumed,leaf))
 Book.refresh_sites(cover,resumed)
 assert(stand.visible and paper.visible)
 var leaf_arena=Node3D.new();root.add_child(leaf_arena)
 var before_reading=scenery.combat_context(resumed,near_leaf,keeper_guard)
 var reverse=scenery.combat_context(resumed,near_leaf,keeper_guard,-1.0)
 assert(before_reading.folio_names.x==-reverse.folio_names.x and not before_reading.folio_names.collected)
 scenery.battle_landscape(leaf_arena,Vector3.ZERO,before_reading)
 var arena_stand=leaf_arena.get_node("LooseNamesStand")
 assert(arena_stand.get_node("PaperLeaf").visible and arena_stand.position.z<0)
 scenery.batcher.combine(leaf_arena)
 assert(arena_stand.has_node("PaperLeaf/CrossedOutNames"))
 leaf_arena.free()
 assert(leaf in resumed.reachable(lyra,resumed.occupied_tiles(),30))
 assert(Vector2i(34,9) in resumed.reachable(lyra,resumed.occupied_tiles(),30,true))
 var names=resumed.info().site_scenes.filter(func(site):return site.id=="loose_names")[0]
 lyra.x=leaf.x;lyra.y=leaf.y;lyra.acted=false
 assert(resumed.wait_unit(lyra))
 assert(names in resumed.pending_site_scenes())
 resumed.complete_site_scene(names)
 Book.refresh_sites(cover,resumed)
 assert(stand.visible and not paper.visible)
 assert(scenery.combat_context(resumed,near_leaf,keeper_guard).folio_names.collected)
 var ending=resumed.Outcomes.lines(edition.story,2,"closing",resumed.story_seen)
 assert(ending.any(func(line):return "get up one by one" in line.text))
 var kept=Rules.new(edition.content)
 assert(kept.import_code(resumed.export_code("battle"))=="battle")
 assert(kept.site_scene_seen(names) and kept.rewind.use(kept))
 assert(not kept.site_scene_seen(names))
 Book.refresh_sites(cover,kept,{leaf:true})
 assert(stand.visible and paper.visible)
 cover.free()
 var after_escort=Rules.new(edition.content)
 Draft.prepare_playtest(after_escort,edition.settings,2,71904,0)
 after_escort.story_seen.append(game.Outcomes.token(1,"margin_engraver"))
 after_escort.start_battle()
 assert(after_escort.Fog.known(after_escort,Vector2i(34,14)))
 check_paired_door(edition)
 check_loose_leaf_terms(draft,edition)
 print("PASS: the cover hides both banks, either stroke reveals its own guard, and saves and recall preserve the ink choice")

func check_loose_leaf_terms(draft,edition: Dictionary):
 const COVER=2
 const KEEPER=Vector2i(34,18)
 const SPEAKER=Vector2i(33,18)
 const OLD_CAMPAIGN="8f15de7fa097bc1897164ecd1986b1f1f36ee2c5e5f51d0acd13c3e242869679"
 const EVENT="@safe_conduct_loose_leaf_keeper"
 var token=Rules.Outcomes.token(COVER,EVENT)
 var content=edition.content.duplicate(true)
 content.prior_charter_signatures=[OLD_CAMPAIGN]
 assert(Rules.Outcomes.branches(draft.data,COVER,"closing").any(func(branch):return branch.event==EVENT))
 for safe_conduct in [true,false]:
  var game=Rules.new(content)
  var settings=edition.settings.merged({"surrender":true,"convoy":true,"hard_campaign":true,"tactical_rewind":true},true)
  Draft.prepare_playtest(game,settings,COVER,103,0)
  game.start_battle()
  game.turn=5;game.phase="enemy";game.bring_in_enemy_waves();game.next_player_turn()
  var position={"lyra":SPEAKER,"oren":Vector2i(34,17),"sera":Vector2i(33,9),"ivo":Vector2i(33,16)}
  for member in game.living("player"):game.FieldAssists.place(game,member,position[member.id])
  var keeper=game.at(KEEPER);keeper.hp=Rules.Surrender.limit(keeper)
  var actor=game.at(SPEAKER)
  var boss=game.at(Vector2i(35,9));boss.hp=1
  game.Fog.record_scouting(game);game.rewind.begin_phase(game)
  assert(keeper.item=="dueling_sword" and Rules.Surrender.can_accept(game,actor,keeper) and Rules.Surrender.can_impound(game,keeper))
  var terms=Rules.Surrender.PASS if safe_conduct else Rules.Surrender.ARMS
  assert(Rules.Surrender.accept(game,actor,keeper,terms) and game.at(KEEPER)==null)
  assert((token in game.story_seen)==safe_conduct)
  assert(Rules.Surrender.reports(game).any(func(wave):return wave.unit.name=="Thread breaker")==safe_conduct)
  var reloaded=Rules.new(content)
  assert(reloaded.import_code(game.export_code("battle"))=="battle" and (token in reloaded.story_seen)==safe_conduct)
  assert(reloaded.rewind.use(reloaded) and token not in reloaded.story_seen and reloaded.at(KEEPER).id==keeper.id)
  if safe_conduct:
   var old=game.save_data("battle").duplicate(true)
   old.campaign_id=OLD_CAMPAIGN;old.rewind.opening.campaign_id=OLD_CAMPAIGN
   old.story_seen.erase(token)
   old.rewind.opening.units.filter(func(unit):return unit.id==keeper.id)[0].item="iron_sword"
   assert(reloaded.restore_save(old)=="battle" and token in reloaded.story_seen)
  game.combat(game.at(position.sera),boss)
  assert(game.result()=="victory" and game.finish_chapter())
  var ending=Rules.Outcomes.lines(edition.story,COVER,"closing",game.story_seen)
  assert(ending.any(func(line):return "writes Miro" in line.text)==safe_conduct)
  var miro=ending.filter(func(line):return line.speaker=="loose_leaf_keeper")
  assert(miro.size()==(2 if safe_conduct else 0) and miro.all(func(line):return line.painting=="folio_inn"))
  assert(game.convoy.get("stored",[]).any(func(kit):return kit.id=="dueling_sword")!=safe_conduct)
 print("PASS: the Loose-leaf keeper’s pass reports the Hard reserve and changes the ending, impounding keeps his blade, and saves and recall preserve both choices")

func check_paired_door(edition: Dictionary):
 var game=Rules.new(edition.content)
 assert(Debug.FOLIO_PAIRED_DOOR in Debug.choices(game) and Debug.start(game,Debug.FOLIO_PAIRED_DOOR.id,71904))
 var south=Debug.PAIRED_DOOR_COMPANY.oren;var north=Vector2i(22,10)
 var fold=Vector2i(22,11);var foe=Vector2i(22,9)
 var painter=game.at(south)
 var door=game.Winch.paper_control(game,painter)
 assert(door.id=="compositor_door" and game.Winch.door_end(door)==north)
 var before=game.Fog.sight(game)
 assert(not before.has(north) and not before.has(foe) and not game.scouted_ground.has(foe))
 assert(foe in game.Fog.paper_door_preview(game,door,before))
 var chart=FieldChart.new();chart.refresh(game)
 assert(chart.ink_paths[south]==[[south,fold,north]] and north not in chart.sites and foe not in chart.enemies)
 assert(not chart.remembered_ink.has(north))
 game.staff_lights.append(north)
 game.Fog.record_scouting(game)
 game.staff_lights.clear()
 chart.refresh(game)
 assert(chart.remembered_ink.get(north)=="paper_door" and not chart.ink_paths.has(north))
 assert(game.import_code(game.export_code("battle"))=="battle")
 chart.refresh(game)
 assert(chart.remembered_ink.get(north)=="paper_door" and not chart.sites.has(north))
 painter=game.at(south)
 assert(game.Winch.draw_door(game,painter)==door and painter.acted and game.terrain(fold)=="p")
 assert(game.Fog.known(game,foe) and game.Winch.paper_door_at(game,north).is_empty())
 assert(game.reachable(painter,game.occupied_tiles(),2,true).has(north))
 game.Fog.record_scouting(game)
 assert(game.scouted_ground[fold]=="p" and game.scouted_ground.has(foe))
 assert(game.import_code(game.export_code("battle"))=="battle")
 assert(game.terrain(fold)=="p" and game.scouted_ground.has(foe))
 assert(game.rewind.use(game) and game.terrain(fold)=="#" and not game.scouted_ground.has(foe))
 chart.refresh(game)
 assert(not chart.remembered_ink.has(north) and not chart.sites.has(north))
 painter=game.at(south);painter.x=north.x;painter.y=north.y
 assert(game.Winch.door_end(game.Winch.draw_door(game,painter))==south)
 chart.free()
 print("PASS: either well opens the same paper wall, the south brush reveals the guard, and save and recall retain the right chart")

func check_engravers_well():
 var draft=Draft.new();draft.load_binders_folio_template()
 var compiled=draft.compile()
 var game=Rules.new(compiled.content)
 Draft.prepare_playtest(game,compiled.settings,0,85246,0);game.start_battle()
 assert(game.Fog.reports_active(game))
 assert(Debug.FOLIO_ENGRAVER in Debug.choices(game))
 assert(Debug.start(game,Debug.FOLIO_ENGRAVER.id,85246))
 var landing=Vector2i(17,4)
 var archer=game.at(Vector2i(19,6))
 var painter=game.at(Vector2i(13,4))
 var site=game.Winch.control(game,painter)
 assert(site.id=="engravers_well" and archer.name=="Upper margin watch")
 var span=game.Winch.water_span(site)
 var before=game.export_code("battle")
 assert(not game.Fog.known(game,game.pos(archer)) and not game.reachable(painter).has(landing))
 assert(game.pos(archer) in game.Fog.ink_road_preview(game,site,game.board_size(),game.Fog.sight(game)))
 assert(game.export_code("battle")==before)
 assert(game.Winch.lower(game,painter)==site and painter.acted)
 assert(span.all(func(tile):return game.terrain(tile)=="="))
 assert(archer in game.Fog.enemies(game) and game.reachable(archer,null,10).has(span[0]))
 game.Fog.record_scouting(game)
 var restored=Rules.new(compiled.content)
 assert(restored.import_code(game.export_code("battle"))=="battle")
 assert(restored.ink_deadlines[site.id]==3 and restored.Fog.known(restored,restored.pos(archer)))
 restored.begin_enemy_phase();restored.next_player_turn()
 assert(restored.Fog.known(restored,restored.pos(archer)))
 restored.begin_enemy_phase();restored.next_player_turn()
 assert(span.all(func(tile):return restored.terrain(tile)=="~"))
 var seen=restored.Fog.sight(restored)
 assert(not seen.has(game.pos(archer)) and restored.Fog.unconfirmed_reports(restored,seen).has(game.pos(archer)))
 var opening: Array=game.Outcomes.lines(compiled.story,1,"opening",restored.story_seen)
 assert(opening.any(func(line):return "gouged E" in line.text))
 assert(restored.import_code(before)=="battle")
 opening=game.Outcomes.lines(compiled.story,1,"opening",restored.story_seen)
 assert(not opening.any(func(line):return "gouged E" in line.text))
 check_fold_lamp(game,restored,compiled)
 assert(game.rewind.use(game) and span.all(func(tile):return game.terrain(tile)=="~"))
 assert(not game.Fog.known(game,Vector2i(19,6)) and game.scouting_reports.is_empty())
 print("PASS: the engraver's shortcut lights the hidden longbow, fades with a last sighting, and changes the next page")

func check_fold_lamp(painted,missed,compiled: Dictionary):
 var lamp=compiled.content.chapters[1].site_scenes.filter(func(site):return site.id=="fold_lamp")[0]
 var preserved=painted.export_code("battle")
 for game in [painted,missed]:
  var signaled=game==painted
  game.advance_chapter()
  assert(game.Fog.signals_ready_at_deployment(game,game.info()).has(lamp)==signaled)
  game.start_battle()
  var seen=game.Fog.sight(game)
  assert(game.Fog.signal_lit(game,lamp)==signaled)
  assert(seen.has(Vector2i(21,10))==signaled and seen.has(Vector2i(24,10))==signaled)
  assert(not seen.has(Vector2i(29,8)) and game.terrain(Vector2i(25,10))=="~")
  assert(game.Fog.relay_sites(game.info()).is_empty())
  assert(game.enemy_waves.any(func(wave):return wave.unit.name=="Binding rider" and wave.turn==5))
 var copy=Rules.new(compiled.content)
 assert(copy.import_code(painted.export_code("battle"))=="battle" and copy.Fog.signal_lit(copy,lamp))
 assert(copy.wait_unit(copy.living("player")[0]) and copy.rewind.use(copy) and copy.Fog.signal_lit(copy,lamp))
 copy.trials.flags.fog=false
 copy.start_battle()
 assert(copy.Fog.signal_lit(copy,lamp) and copy.Fog.sight(copy).is_empty())
 copy.trials.flags.fog=true
 assert(copy.Fog.known(copy,Vector2i(21,10)))
 var visitor=missed.living("player")[0]
 visitor.x=20;visitor.y=10
 assert(missed.wait_unit(visitor) and missed.complete_site_scene(lamp).lit and missed.Fog.signal_lit(missed,lamp))
 assert(painted.import_code(preserved)=="battle")
 print("PASS: keeping the engraver's mark lights the Fold lamp at deployment. Saves and recall preserve the light, and the missed lamp can still be lit by hand.")

func check_margin_engraver():
 var draft=Draft.new();draft.load_binders_folio_template()
 var level=draft.data.chapters[1].level
 var escort=level.site_scenes.filter(func(site):return site.id=="margin_engraver")[0]
 var dry_shelter=escort.escort.shelter
 escort.escort.shelter=[27,17]
 assert(draft.playtest_problem(1).contains("separate passable tiles"))
 escort.escort.shelter=dry_shelter
 var crossings=level.site_scenes
 level.site_scenes=crossings.filter(func(site):return site.id not in ["seam_nib","knife_nib","fold_bank_ink","fold_ledge_ink","endpaper_well","fork_entry_ink","fold_margin_ink","fold_cover_ink"])
 assert(not draft.playtest_problem(1).is_empty())
 level.site_scenes=crossings
 var restored_draft=Draft.new()
 assert(restored_draft.decode(draft.encode()).is_empty() and restored_draft.playtest_problem().is_empty())
 var compiled=restored_draft.compile()
 assert(compiled.settings.civilians and compiled.settings.fog and compiled.settings.engineering)
 var game=Rules.new(compiled.content)
 assert(Debug.choices(game).has(Debug.FOLIO_ESCORT) and Debug.start(game,Debug.FOLIO_ESCORT.id,28327))
 var elsi=game.Civilians.active(game)[0]
 var start=game.Civilians.position(game,elsi)
 var goal=game.Civilians.point(elsi.escort.shelter)
 var keeper=game.living("enemy").filter(func(unit):return unit.name=="Slit keeper")[0]
 assert(game.Fog.active(game) and not game.Fog.known(game,game.pos(keeper)))
 assert(game.Civilians.next_tile(game,elsi)==start)
 var renderer=preload("res://scripts/scenery.gd").new()
 var world=Node3D.new();root.add_child(world);renderer.landscape(world,game)
 var shelter=world.get_node("FoldedShelter_margin_engraver")
 assert(not shelter.visible)
 var oren=game.at(Vector2i(24,17))
 var nib=game.Winch.control(game,oren)
 assert(nib.id=="knife_nib" and game.Winch.lower(game,oren)==nib)
 assert(game.Fog.known(game,game.pos(keeper)) and game.Fog.known(game,goal))
 Book.refresh_sites(world,game)
 assert(shelter.visible and shelter.get_meta("scouting_tile")==goal)
 world.free()
 for x in [24,25]:
  game.begin_enemy_phase()
  var travels=game.next_player_turn()
  assert(travels[0].to==Vector2i(x,17))
 assert(game.Winch.blot_problem(game,nib)=="A civilian is still on the crossing.")
 assert(not game.Winch.blot(game,oren,nib))
 var restored=Rules.new(compiled.content)
 assert(restored.import_code(game.export_code("battle"))=="battle")
 assert(restored.Civilians.position(restored,elsi)==Vector2i(25,17))
 assert(game.wait_unit(oren))
 var recalled=Rules.new(compiled.content)
 assert(recalled.import_code(game.export_code("battle"))=="battle" and recalled.rewind.use(recalled))
 assert(recalled.Winch.blot_problem(recalled,nib)=="A civilian is still on the crossing.")
 for x in [26,27,28,29]:
  restored.begin_enemy_phase()
  assert(restored.next_player_turn()[0].to==Vector2i(x,17))
 var lines=game.Outcomes.lines(compiled.story,2,"closing",restored.story_seen)
 assert(lines.any(func(line):return "real coin" in line.text))
 assert(restored.Civilians.active(restored).is_empty() and restored.Winch.blot_problem(restored,nib).is_empty())
 assert(Debug.start(game,Debug.FOLIO_ESCORT.id,28327))
 for ally in game.living("player"):
  ally.x-=3
 keeper=game.living("enemy").filter(func(unit):return unit.name=="Slit keeper")[0]
 keeper.x=start.x-1;keeper.y=start.y
 game.begin_enemy_phase()
 assert(game.next_player_turn()[0].status=="taken")
 lines=game.Outcomes.lines(compiled.story,2,"closing",game.story_seen)
 assert(lines.any(func(line):return "unfinished map" in line.text) and not lines.any(func(line):return "real coin" in line.text))
 print("PASS: the authored gilded road reveals the keeper and carries Elsi to shelter, a moving civilian protects the crossing from blotting, and both escort outcomes resolve")

func check_copyist_summons():
 var draft=Draft.new();draft.load_binders_folio_template()
 var authored=draft.data.chapters[0].level.enemies.filter(func(foe):return foe.name=="Closing rider")[0]
 authored.summon_caster="Red ink keeper"
 assert(draft.playtest_problem(0).contains("Arcanist or Warden"))
 authored.summon_caster="Copyist"
 var compiled=draft.compile()
 var anchor=Vector2i(27,14)
 for control in ["arrival","hold","silence","defeat","rule off","hidden"]:
  var game=Rules.new(compiled.content)
  Draft.prepare_playtest(game,compiled.settings,0,7654,0)
  game.trials.flags.status_staves=true
  game.trials.flags.tactical_rewind=true
  game.trials.flags.summoned_reserves=control!="rule off"
  game.start_battle()
  game.turn=6
  var scout=game.living("player").filter(func(unit):return unit.id=="sera")[0]
  var caster=game.living("enemy").filter(func(unit):return unit.name=="Copyist")[0]
  if control!="hidden":
   scout.x=27;scout.y=11;scout.lantern_raised=true
   caster.x=25;caster.y=11
  var spring=game.enemy_waves.filter(func(wave):return wave.unit.name=="Closing rider")[0]
  assert(game.Summons.marks(game).has(anchor)==(control not in ["hidden","rule off"]))
  if control=="hold":
   scout.x=anchor.x;scout.y=anchor.y
  if control in ["silence","rule off"]:caster.silenced=true
  if control=="defeat":caster.hp=0
  var enabled=control not in ["hold","silence","defeat"]
  game.begin_enemy_phase()
  assert((spring.unit in game.living("enemy"))==enabled)
  assert(game.enemy_waves.has(spring)==(control in ["hold","silence"]))
  if enabled:
   assert(game.pos(spring.unit)==anchor and game.reserve_waiting(spring.unit)==(control!="rule off"))
  var restored=Rules.new(compiled.content)
  assert(restored.import_code(game.export_code("battle"))=="battle")
  restored.next_player_turn()
  if control in ["hold","silence"]:
   if control=="hold":
    var guard=restored.living("player").filter(func(unit):return unit.id=="sera")[0]
    guard.x=27;guard.y=11
   restored.begin_enemy_phase()
   assert(restored.at(anchor).name=="Closing rider" and restored.reserve_waiting(restored.at(anchor)))
  elif control=="defeat":
   restored.begin_enemy_phase()
   assert(restored.at(anchor)==null)
 print("PASS: the Copyist's summon respects fog, occupied ground and Silence, and cancels on defeat. A saved blocked summon can arrive on a later phase.")

func check_gilded_ink_road():
 var draft=Draft.new();draft.load_last_margin_template()
 assert(draft.playtest_problem().is_empty(),draft.playtest_problem())
 var level=draft.data.chapters[0].level
 var nib=level.site_scenes.filter(func(site):return site.id=="knife_nib")[0]
 var transferred=Draft.new()
 assert(transferred.decode(draft.encode()).is_empty())
 nib.floodgate.light_radius=Rules.Fog.SIGNAL_MAX+1
 assert(not Draft.new().decode(draft.encode()).is_empty())
 nib.floodgate.light_radius=4
 level.fog_enabled=false
 level.site_scenes=level.site_scenes.filter(func(site):return not site.get("signal_light",false))
 assert(draft.battle_problem(level)=="Far-bank light needs a storybook battlefield with fog support.")
 var compiled=transferred.compile()
 var game=Rules.new(compiled.content)
 Draft.prepare_playtest(game,compiled.settings,0,1715,0)
 game.trials.flags.tactical_rewind=true
 game.start_battle()
 assert(game.board_size()==Vector2i(34,24))
 var painter=game.living("player").filter(func(unit):return unit.id=="oren")[0]
 painter.x=24;painter.y=17
 var keeper=game.at(Vector2i(31,17))
 var road=Vector2i(27,17)
 assert(keeper.name=="Slit keeper" and not game.Fog.known(game,game.pos(keeper)) and game.terrain(road)=="~")
 var site=game.Winch.control(game,painter)
 var before=game.Fog.sight(game)
 var bank=game.Winch.far_bank(site)
 assert(bank==Vector2i(28,17))
 var new_tiles=game.Fog.newly_lit(bank,game.board_size(),before,4)
 assert(game.pos(keeper) in new_tiles and bank in new_tiles)
 assert(game.Winch.lower(game,painter).id=="knife_nib" and painter.acted)
 assert(game.terrain(road)=="=" and game.reachable(keeper,game.occupied_tiles(),5).has(road))
 var after=game.Fog.sight(game)
 assert(after.size()==before.size()+new_tiles.size() and game.pos(keeper) in game.Fog.discoveries(game,before).enemies)
 assert(not after.has(Vector2i(33,17)) and game.Fog.known(game,Vector2i(28,21)))
 var renderer=preload("res://scripts/scenery.gd").new();renderer.batching_enabled=false
 var world=Node3D.new();root.add_child(world);renderer.landscape(world,game)
 assert(world.has_node(Book.ink_name(road)+"/Stroke/GoldThread"))
 world.free()
 var reopened=Rules.new(compiled.content)
 assert(reopened.import_code(game.export_code("battle"))=="battle" and reopened.Fog.sight(reopened)==after)
 assert(reopened.rewind.use(reopened) and reopened.terrain(road)=="~" and not reopened.Fog.known(reopened,game.pos(keeper)))
 game.trials.flags.ink_blotting=true;painter.acted=false
 assert(game.Winch.blot(game,painter,site) and game.terrain(road)=="~" and game.Fog.sight(game)==before)
 print("PASS: painting the gilded road spends an action, opens a shared crossing and reveals the far bank. Draft transfer, battle saves and phase recall preserve its light.")

func check_crossing_response(compiled: Dictionary):
 var game=Rules.new(compiled.content)
 Draft.prepare_playtest(game,compiled.settings,0,410,0)
 game.trials.flags.tactical_rewind=true
 game.start_battle()
 var painter=game.living("player")[0]
 var north=game.info().site_scenes[0];var south=game.info().site_scenes[1]
 var landing=Vector2i(18,9)
 var waiting=game.enemy_waves.filter(func(wave):return wave.get("arrival_site","")==north.id)
 assert(waiting.size()==1 and not game.reserve_alerted(waiting[0]) and not game.trials.flags.reserve_pause)
 assert(game.site_reserve_warning(north).contains("Rubric guard") and game.site_reserve_warning(south).is_empty())
 painter.x=13;painter.y=15
 assert(game.Winch.lower(game,painter).id==south.id)
 game.begin_enemy_phase()
 assert(game.at(landing)==null and waiting[0] in game.enemy_waves)
 painter.x=13;painter.y=8
 game.next_player_turn()
 assert(game.Winch.lower(game,painter).id==north.id and game.reserve_alerted(waiting[0]))
 assert(game.reserve_landings()=={landing:"Rubric guard"})
 var reopened=Rules.new(compiled.content)
 assert(reopened.import_code(game.export_code("battle"))=="battle")
 assert(reopened.rewind.use(reopened) and reopened.terrain(Vector2i(15,8))=="~")
 assert(reopened.terrain(Vector2i(15,15))=="=" and reopened.at(landing)==null)
 reopened.begin_enemy_phase()
 assert(reopened.at(landing)==null)
 var altered=game.save_data("battle").duplicate(true)
 altered.enemy_waves[-1].arrival_site=south.id
 assert(reopened.restore_save(altered).is_empty())
 game.begin_enemy_phase()
 var guard=game.at(landing)
 assert(guard.name=="Rubric guard" and game.reserve_waiting(guard) and not game.can_act(guard))
 assert(game.reserve_landings().is_empty())
 assert(reopened.import_code(game.export_code("battle"))=="battle")
 assert(reopened.reserve_waiting(reopened.at(landing)))
 reopened.bring_in_enemy_waves()
 assert(reopened.living("enemy").filter(func(enemy):return enemy.name=="Rubric guard").size()==1)
 reopened.next_player_turn()
 reopened.begin_enemy_phase()
 assert(reopened.can_act(reopened.at(landing)))
 var rout=Rules.new(compiled.content)
 Draft.prepare_playtest(rout,compiled.settings,0,410,0);rout.start_battle()
 rout.info().objective="rout"
 rout.units=rout.living("player")
 rout.enemy_waves=rout.enemy_waves.filter(func(wave):return wave.has("arrival_site"))
 assert(rout.result()=="victory")
 rout.story_seen.append(rout.site_scene_token(north))
 assert(rout.result().is_empty())
 print("PASS: only the upper ink road alerts a reserve, which assembles without acting. Saves, phase recall, and rout resolve the pending state correctly.")

func check_index_ending(compiled: Dictionary,game):
 var unread=game.Outcomes.lines(compiled.story,0,"closing",game.story_seen)
 assert(unread[-1].text.contains("hears a page turn"))
 var painter=game.living("player").filter(func(unit):return unit.id=="sera")[0]
 painter.x=22;painter.y=12
 var index=game.Winch.lower(game,painter)
 assert(index.id=="index_ink" and index.lines[0].text.contains("crossed out"))
 assert(game.terrain(Vector2i(24,12))=="=")
 var resumed=Rules.new(compiled.content)
 assert(resumed.import_code(game.export_code("battle"))=="battle")
 var written=resumed.Outcomes.lines(compiled.story,0,"closing",resumed.story_seen)
 assert(written.size()==unread.size() and written[-1].text.contains("woman steps from the open folio"))
 assert(written.slice(0,-1)==unread.slice(0,-1))
 print("PASS: painting the index crossing changes the closing scene and survives a battle transfer")

func check_chained_ink_roads():
 var draft=Draft.new();draft.load_storybook_template(false)
 var level=draft.data.chapters[0].level
 for index in level.map.size():
  var row=level.map[index]
  level.map[index]=row.substr(0,14)+"~~~"+row.substr(17,6)+"~~~"+row.substr(26)
 level.enemies.filter(func(unit):return unit.name=="Copyist")[0].position=[26,6]
 var inner=level.site_scenes.pop_at(2)
 level.site_scenes.push_front(inner)
 var sites=level.site_scenes
 var index_well=Vector2i(22,12)
 assert(not draft.route_from_deployment(level,index_well) and draft.playtest_problem(0).is_empty())
 assert(draft.ink_well_access(level)=={Vector2i(13,8):"opening",Vector2i(13,15):"opening",index_well:"linked"})
 level.site_scenes=sites.filter(func(site):return site.id not in ["upper_ink","lower_ink"])
 assert("Ink well at 22, 12 needs a path" in draft.playtest_problem(0))
 assert(draft.battle_readiness(0).targets==[{"tile":index_well,"kind":"ink_well"}])
 assert(draft.ink_well_access(level)=={index_well:"blocked"})
 level.site_scenes=sites
 var transferred=Draft.new()
 assert(transferred.decode(draft.encode()).is_empty() and transferred.battle_readiness(0).title=="Ready")
 var compiled=transferred.compile();var game=Rules.new(compiled.content)
 Draft.prepare_playtest(game,compiled.settings,0,155139,0);game.start_battle()
 var scout=game.living("player").filter(func(unit):return unit.id=="sera")[0]
 for step in [Vector2i(9,10),Vector2i(12,8),Vector2i(13,8),Vector2i(18,8),Vector2i(21,10),index_well]:
  assert(game.move_unit(scout,step))
  if step==Vector2i(13,8):assert(game.Winch.lower(game,scout).id=="upper_ink")
  if step==index_well:assert(game.Winch.lower(game,scout).id=="index_ink")
  game.next_player_turn()
 assert(game.terrain(Vector2i(15,8))=="=" and game.terrain(Vector2i(24,12))=="=")
 print("PASS: the editor accepts an ink well on the far side of an openable crossing, rejects an isolated well, and a Ranger can paint both roads in order")
 assert(not draft.route_from_deployment(level,Vector2i(29,8)))
 level.objective_position=[29,8]
 for objective in ["seize","defend"]:
  level.objective=objective
  assert(draft.battle_readiness(0).title=="Ready")
  draft.data.settings.engineering=false
  var readiness=draft.battle_readiness(0)
  assert(readiness.title=="Check the route" and readiness.targets==[{"tile":Vector2i(29,8),"kind":objective}])
  draft.data.settings.engineering=true
 print("PASS: a seize or defense objective beyond both crossings is reachable only with field engineering enabled")

func check_title_entry(compiled: Dictionary):
 var scratch=OS.get_environment("POEM_STORYBOOK_TEST_WORKSPACE")
 assert(not scratch.is_empty(),"Run through scripts/test_local.py to isolate campaign saves")
 var app=load("res://main.tscn").instantiate();app.settings_path="";app.save_path=scratch.path_join("campaign.json")
 root.add_child(app);await process_frame
 var stroke=app.sfx_streams["folio-stroke"] as AudioStreamWAV
 assert(stroke.stereo and stroke.get_length()>.19 and stroke.get_length()<.21)
 app.show_campaign_rules()
 var menu=app.ui.find_child("ChronicleChoice",true,false)
 assert(menu.item_count==5 and menu.selected==1)
 menu.select(2);menu.item_selected.emit(2)
 assert(app.ui.find_child("fog",true,false).button_pressed and app.ui.find_child("engineering",true,false).button_pressed)
 var start=app.ui.find_children("*","Button",true,false).filter(func(button):return button.text=="Begin the chronicle")[0]
 start.pressed.emit()
 assert(app.game.content.authoring_signature==compiled.content.authoring_signature)
 assert(app.game.trials.flags.fog and app.game.trials.flags.engineering and app.campaign_save_path()==app.save_path+".unwritten-road")
 if app.screen=="dialogue":app.finish_dialogue()
 assert(app.screen=="camp" and app.chapter_dialogue(0,"opening")[0].text.contains("page turns"))
 var council=app.ui.get_node("CouncilBackdrop")
 var company=app.ui.find_child("CompanyCards",true,false)
 assert(company.get_children().map(func(card):return str(card.name))==["Company_lyra","Company_oren","Company_sera","Company_ivo"])
 var painting=council.get_child(1).texture
 var before=app.game.save_data("camp")
 app.show_formation();await process_frame
 assert(app.ui.get_node("FormationBackdrop").get_child(1).texture==painting and not app.world.visible)
 app.show_camp()
 assert(app.game.save_data("camp")==before)
 assert(app.persist_campaign("camp") and not FileAccess.file_exists(app.save_path))
 app.close_campaign_preview();await process_frame
 assert(app.ui.find_children("*","Button",true,false).any(func(button):return button.text=="Continue The Unwritten Road"))
 await check_last_margin_title(app)
 await check_prior_tome_saves(app)
 await check_combat_cut(app,compiled)
 await check_brush_skip(app,compiled)
 await check_door_passage_preview(app)
 await check_receding_wash(app)
 await check_ink_press(app)
 await check_rubbing_road(app)
 await check_ink_blotting(app,compiled)
 await check_folio_experiment(app,compiled)
 await check_binder(app)
 await Shutdown.dispose(app)

func check_last_margin_title(app):
 app.show_title()
 app.ui.find_child("OpenBindersFolio",true,false).pressed.emit()
 assert(app.ui.find_child("ReleaseChronicleTitle",true,false).text=="The Binder’s Folio")
 assert(not app.ui.find_child("Permadeath",true,false).button_pressed)
 var start=app.ui.find_children("*","Button",true,false).filter(func(button):return button.text=="Begin the chronicle")[0]
 start.pressed.emit()
 if app.screen=="dialogue":app.finish_dialogue()
 assert(app.game.trials.release_rules and app.game.trials.flags.fog and app.game.trials.flags.engineering and app.game.trials.flags.enemy_ink_erasers)
 app.close_campaign_preview()
 app.show_campaign_rules("The Binder’s Folio")
 var shortcut=app.ui.find_child("ChronicleChoice",true,false)
 assert(shortcut.get_item_text(shortcut.selected)=="The Binder’s Folio · 3 chapters")
 var field=app.ui.find_child("ChronicleFieldRules",true,false)
 var roads=app.ui.find_child("engineering",true,false)
 assert(field.is_visible_in_tree() and field.is_ancestor_of(roads) and roads.text=="Draw ink roads")
 roads.button_pressed=false
 shortcut.select(1);shortcut.item_selected.emit(1)
 assert(not field.is_ancestor_of(roads) and roads.text=="Gates and drawbridges")
 shortcut.select(4);shortcut.item_selected.emit(4)
 assert(field.is_ancestor_of(roads) and not roads.button_pressed)
 app.show_campaign_rules()
 var choice=app.ui.find_child("ChronicleChoice",true,false)
 var rules=["fog","engineering","evacuation","death_door","action_saves"]
 assert(choice.get_item_text(3)=="The Last Margin · 1 chapter")
 assert(choice.get_item_text(4)=="The Binder’s Folio · 3 chapters")
 var original=rules.map(func(key):return app.ui.find_child(key,true,false).button_pressed)
 var fog=app.ui.find_child("fog",true,false)
 assert(app.ui.find_child("ChronicleFieldRules",true,false).is_ancestor_of(fog))
 fog.button_pressed=false
 choice.select(4);choice.item_selected.emit(4)
 assert(rules.all(func(key):return app.ui.find_child(key,true,false).button_pressed))
 assert(app.ui.find_child("fog_walls",true,false).button_pressed)
 assert(app.ui.find_child("ChronicleBriefing",true,false).text.contains("three fogbound battles"))
 choice.select(3);choice.item_selected.emit(3)
 assert(rules.all(func(key):return app.ui.find_child(key,true,false).button_pressed))
 choice.select(1);choice.item_selected.emit(1)
 assert(not fog.button_pressed)
 fog.button_pressed=true
 assert(rules.map(func(key):return app.ui.find_child(key,true,false).button_pressed)==original)
 choice.select(3);choice.item_selected.emit(3)
 app.ui.find_children("*","Button",true,false).filter(func(button):return button.text=="Begin the chronicle")[0].pressed.emit()
 if app.screen=="dialogue":app.finish_dialogue()
 assert(app.screen=="camp" and app.game.info().title=="The Last Margin" and app.game.Evac.active(app.game))
 assert(app.campaign_save_path()==app.save_path+".last-margin" and not FileAccess.file_exists(app.save_path))
 assert(app.persist_campaign("camp"))
 var code=app.game.export_code("camp")
 app.close_campaign_preview();await process_frame
 var road=app.roads_between_campaign()
 var sample=Rules.new(road.content)
 Draft.prepare_playtest(sample,road.settings,0,0,0)
 assert(sample.save_game(app.roads_between_save_path(),"camp"))
 app.show_title()
 app.ui.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT);app.ui.size=Vector2(720,640)
 await process_frame;await process_frame
 var plate=app.ui.get_node("TitleMenuPlate")
 assert(Rect2(Vector2.ZERO,app.ui.size).encloses(plate.get_rect()))
 var scroll=plate.get_child(0)
 plate.find_child("OpenCampaignEditor",true,false).grab_focus()
 await process_frame
 assert(scroll.follow_focus and scroll.get_global_rect().intersects(plate.find_child("OpenCampaignEditor",true,false).get_global_rect()))
 plate.find_children("*","Button",true,false).filter(func(button):return button.text=="Continue The Last Margin")[0].pressed.emit()
 await process_frame
 assert(app.screen=="camp" and app.game.info().title=="The Last Margin")
 app.close_campaign_preview();await process_frame
 app.show_save_transfer("title");app.transfer_text.text=code
 await app.import_pasted_save()
 assert(app.screen=="camp" and app.campaign_save_path()==app.save_path+".last-margin")
 app.close_campaign_preview();await process_frame
 assert(not FileAccess.file_exists(app.save_path) and FileAccess.file_exists(app.save_path+".unwritten-road"))
 var folio: Dictionary=app.title_chronicles()["The Binder’s Folio"]
 var old_content: Dictionary=folio.content.duplicate(true)
 var old_layout="a522b5dd5fcec348069f99f27458922b3f2876f9116cd8462a5e7bb1f1416b1b"
 old_content.chapters[0].merge(old_content.battle_revisions[old_layout].fields,true)
 old_content.authoring_signature="e1d23c3ff314cf9eb30bab39264b8ff5aa75cf41d768352b9c442bccf02e6ecc"
 var old_opening=Rules.new(old_content)
 Draft.prepare_playtest(old_opening,folio.settings,0,40504,0);old_opening.start_battle()
 var old_lyra=old_opening.at(Vector2i(6,10))
 assert(old_opening.move_unit(old_lyra,Vector2i(8,10)) and old_opening.layout_signature()==old_layout)
 var preserved=Rules.new(folio.content)
 assert(preserved.import_code(old_opening.export_code("battle"))=="battle")
 assert(preserved.at(Vector2i(8,10)).id=="lyra" and preserved.terrain(Vector2i(8,10))==".")
 assert(preserved.info().site_scenes.all(func(site):return site.id!="blotted_line"))
 var older=Rules.new(folio.content)
 assert(Debug.start(older,Debug.FOLIO_ESCORT.id,28327))
 older.trials.flags.civilians=false
 var ongoing=older.save_data("battle")
 ongoing.campaign_id="3e96b2f3105794cbbb044f5a4f9640545671ec3d25629593ecf7691afcac8141"
 var migrated=Rules.new(folio.content)
 assert(migrated.restore_save(ongoing)=="battle" and migrated.Civilians.active(migrated).is_empty())
 check_cover_migration(folio)
 check_compositor_proof(folio)
 check_clasp_story(folio)
 app.start_campaign_preview(folio,0,false,"title")
 assert(app.game.content.chapters.size()==3 and app.campaign_save_path()==app.save_path+".binders-folio")
 assert(app.persist_campaign("camp"))
 app.close_campaign_preview();await process_frame
 assert(FileAccess.file_exists(app.save_path+".last-margin") and FileAccess.file_exists(app.save_path+".binders-folio"))
 print("PASS: The Last Margin starts, resumes and imports through its own title slot, and all title actions remain reachable in a compact viewport")

func check_clasp_story(folio: Dictionary):
 const PREVIOUS="e05fedc57b1773fdc199828f792f457adb88ba6cdbcf2306dc3564ca72618ead"
 var older=folio.content.duplicate(true)
 older.authoring_signature=PREVIOUS
 var prior=Rules.new(older)
 Draft.prepare_playtest(prior,folio.settings,2,40504,0);prior.start_battle()
 var current=Rules.new(folio.content)
 assert(current.import_code(prior.export_code("battle"))=="battle" and current.chapter==2)
 assert(current.layout_signature()==prior.layout_signature())
 var endings=Draft.Outcomes.lines(folio.story,2,"closing",current.story_seen)
 var survivors=preload("res://scripts/story_survivors.gd")
 var intact=survivors.resolve(endings,[])
 assert(intact.any(func(line):return line.speaker=="oren" and line.text.contains("pull up another")))
 for loss in ["oren","sera","ivo"]:
  var altered=survivors.resolve(endings,[loss])
  assert(altered.any(func(line):return line.speaker=="lyra" and line.text.begins_with("Leave the empty chairs")))
  assert(not altered.any(func(line):return line.speaker==loss or line.text.contains("pull up another")))
 assert(intact.any(func(line):return line.get("painting","")=="folio_inn"))
 print("PASS: the clasp recalls the bridge from the opening, the inn honors missing company members, and the previous Cover battle imports with its exact layout")

func check_cover_migration(folio: Dictionary):
 var prior=folio.content.previous_chronicle
 var previous=folio.content.duplicate(true)
 previous.authoring_signature=prior.signature
 previous.chapters.resize(prior.chapter_count)
 previous.erase("previous_chronicle")
 for recruit in previous.roster:
  if recruit.join>=prior.chapter_count:recruit.join=prior.chapter_count
 var old_game=Rules.new(previous)
 Draft.prepare_playtest(old_game,folio.settings,1,71904,0)
 old_game.trials.flags.tactical_rewind=true
 old_game.start_battle()
 var game=Rules.new(folio.content)
 assert(game.import_code(old_game.export_code("battle"))=="battle")
 assert(game.chapter==1 and game.rewind.opening.campaign_id==folio.content.authoring_signature)
 for ally in old_game.living("player"):
  ally.x=33;ally.y=19
  assert(old_game.Evac.depart(old_game,ally))
 assert(old_game.finish_chapter() and old_game.completed)
 assert(game.import_code(old_game.export_code("ending"))=="camp")
 assert(game.chapter==2 and not game.completed and game.available().size()==4)
 print("PASS: previous Folio saves retain their battle and recall, or continue from the old ending into the Cover")

func check_compositor_proof(folio: Dictionary):
 const COVER=2
 const ORIGIN=Vector2i(24,8)
 const ADJACENT=Vector2i(24,9)
 const PRIOR="5cd58d554490d53c1c423645e1d06d5cd86860a84c3297377698c6c4a80a39e1"
 var token=Rules.Surrender.named_pass_token(COVER,"compositor_proof")
 for terms in [Rules.Surrender.PASS,Rules.Surrender.ARMS]:
  var content=folio.content.duplicate(true)
  var legacy_arms=terms==Rules.Surrender.ARMS
  if legacy_arms:
   content.authoring_signature=PRIOR
   content.chapters[COVER].enemies.filter(func(foe):return foe.name=="Compositor")[0].item="gale"
  var setup=Rules.new(content)
  var settings=folio.settings.merged({"surrender":true,"convoy":true,"tactical_rewind":true},true)
  Draft.prepare_playtest(setup,settings,COVER,103,0);setup.start_battle()
  var foe=setup.at(ORIGIN)
  var lyra=setup.living("player")[0];setup.FieldAssists.place(setup,lyra,Vector2i(23,8))
  var oren=setup.living("player")[1];setup.FieldAssists.place(setup,oren,ADJACENT)
  foe.hp=Rules.Surrender.limit(foe)
  setup.Fog.record_scouting(setup);setup.rewind.begin_phase(setup)
  var current=Rules.new(folio.content)
  assert(current.import_code(setup.export_code("battle"))=="battle")
  foe=current.at(ORIGIN)
  assert(foe.item==("gale" if legacy_arms else "mothlight"))
  assert(current.Surrender.accept(current,current.at(ADJACENT),foe,terms))
  if legacy_arms:assert(current.surrenders[foe.id].kit.id=="gale")
  assert(current.import_code(current.export_code("battle"))=="battle" and current.at(ORIGIN)==null)
  var ending=Rules.Outcomes.lines(folio.story,COVER,"closing",current.story_seen)
  assert(ending.any(func(line):return line.speaker=="compositor" and line.painting=="folio_printers_window")==not legacy_arms)
  assert(current.rewind.use(current) and current.at(ORIGIN).id==foe.id and token not in current.story_seen)
 print("PASS: the printer’s proof follows safe conduct, and an older Gale impound still restores and recalls")

func check_brush_skip(app,compiled: Dictionary):
 var game=Rules.new(compiled.content)
 Draft.prepare_playtest(game,compiled.settings,0,69517,0);game.start_battle()
 game.action_saves=true
 var painter=game.living("player").filter(func(unit):return unit.id=="oren")[0]
 painter.x=13;painter.y=8
 var site=game.Winch.control(game,painter)
 var crossing=game.Winch.water_span(site)
 var landing=game.Winch.far_bank(site)
 var sentry=game.at(Vector2i(19,6))
 sentry.x=landing.x;sentry.y=landing.y
 app.game=game;app.make_map(false);app.show_battle()
 assert(not app.unit_nodes[sentry.id].visible)
 app.click_tile(game.pos(painter))
 assert(app.terrain_card.dialogue.text.contains("Lights road and landing · 1 new tile\n"))
 var command=app.side.get_node("LowerFloodgate") as Button
 var before_preview=game.save_data("battle")
 assert(command.tooltip_text.is_empty())
 app.preview_route(game.pos(painter))
 var inspected_light=app.route_preview.get_node("SignalLightPreview")
 command.mouse_entered.emit()
 assert(app.markers.has_node("InkRoadLightPreview") and not inspected_light.visible)
 command.grab_focus()
 command.mouse_exited.emit()
 assert(app.markers.has_node("InkRoadLightPreview") and not app.unit_nodes[sentry.id].visible)
 assert(game.save_data("battle")==before_preview and game.terrain(crossing[0])=="~")
 command.release_focus()
 assert(not app.markers.has_node("InkRoadLightPreview") and inspected_light.visible)
 command.mouse_entered.emit()
 app.preview_route(Vector2i(-1,-1))
 assert(app.terrain_card.visible and app.terrain_card.tile==game.pos(painter))
 command.pressed.emit()
 assert(app.busy and app.world.has_node("DrawingBrush"))
 assert(not app.markers.has_node("InkRoadLightPreview"))
 assert(not app.unit_nodes[sentry.id].visible and not app.terrain_card.visible)
 assert(app.battle_hint.text.contains("Skip brush"))
 var saved=Rules.new(compiled.content)
 assert(saved.load_game(app.campaign_save_path())=="battle")
 assert(saved.units.filter(func(unit):return unit.id==painter.id)[0].acted)
 assert(crossing.all(func(tile):return saved.terrain(tile)=="="))
 var before=game.save_data("battle").duplicate(true)
 var key=InputEventKey.new();key.keycode=KEY_TAB;key.pressed=true;app._input(key)
 while app.screen=="battle" and app.busy:await process_frame
 assert(app.screen=="dialogue" and not app.world.has_node("DrawingBrush") and not app.skip_combat)
 for tile in crossing:
  assert(is_equal_approx(app.world.get_node(Book.ink_name(tile)+"/Stroke").scale.x,1.0))
 app.finish_dialogue()
 while app.busy:await process_frame
 assert(app.screen=="battle" and app.game.save_data("battle")==before)
 assert(app.unit_nodes[sentry.id].visible and app.terrain_card.visible)
 assert(app.ui.get_node("ScoutingReport").get_child(0).text.contains("1 enemy came into view"))
 print("PASS: Hover and focus preview the ink road's sight without exposing enemies or changing the save. Tab settles the committed brush stroke.")

func check_door_passage_preview(app):
 var draft=Draft.new();draft.load_binders_folio_template()
 var game=Rules.new(draft.compile().content)
 assert(Debug.start(game,Debug.FOLIO_DOOR.id,61937))
 var well=Vector2i(10,13);var wall=Vector2i(11,13);var landing=Vector2i(12,13)
 var cutter=game.at(landing).id
 app.game=game;app.make_map(false);app.show_battle();await process_frame
 assert(not app.unit_nodes[cutter].visible)
 app.preview_route(well)
 var inspected=app.route_preview.get_node("PaperPassagePreview")
 var footprint=inspected.get_aabb()
 assert(footprint.position.x<well.x and footprint.end.x>landing.x+.4)
 app.click_tile(well)
 assert(app.markers.has_node("PaperPassagePreview"))
 var command=app.side.get_node("DrawPaperDoor")
 app.preview_route(well)
 var inspected_sight=app.route_preview.get_node("SignalLightPreview")
 var before=game.save_data("battle").duplicate(true)
 command.grab_focus()
 assert(app.markers.has_node("PaperDoorLightPreview") and not inspected_sight.visible)
 app.preview_route(Vector2i(-1,-1))
 assert(app.terrain_card.tile==well and not app.unit_nodes[cutter].visible)
 assert(game.save_data("battle")==before and game.terrain(wall)=="#")
 command.release_focus()
 assert(not app.markers.has_node("PaperDoorLightPreview"))
 var camera_before=app.map_navigation.capture_view()
 command.pressed.emit()
 var key=InputEventKey.new();key.keycode=KEY_TAB;key.pressed=true;app._input(key)
 while app.screen=="battle" and app.busy:await process_frame
 assert(app.screen=="dialogue" and game.terrain(wall)=="p")
 assert(app.map_navigation.capture_view()==camera_before)
 assert(not app.markers.has_node("PaperPassagePreview") and app.unit_nodes[cutter].visible)
 app.finish_dialogue()
 while app.busy:await process_frame
 assert(game.import_code(game.export_code("battle"))=="battle" and game.terrain(wall)=="p")
 assert(game.restore_save(before)=="battle")
 app.cancel_selection()
 game.trials.flags.fog=false
 app.make_map(false);app.show_battle();await process_frame
 app.click_tile(well)
 assert(app.markers.has_node("PaperPassagePreview") and app.unit_nodes[cutter].visible)
 app.side.get_node("DrawPaperDoor").grab_focus()
 assert(not app.markers.has_node("PaperDoorLightPreview"))
 print("PASS: the folded door marks its landing with fog on or off and previews sight without revealing the Page cutter early")

func check_receding_wash(app):
 var draft=Draft.new();draft.load_binders_folio_template()
 var game=Rules.new(draft.compile().content)
 assert(Debug.start(game,Debug.FOLIO_FADE.id,31929))
 game.trials.flags.evacuation=false
 var initial=game.export_code("battle")
 var archer=game.at(Vector2i(29,8));var well=Vector2i(24,10)
 app.field_map_enabled=true
 for skip in [false,true]:
  assert(game.import_code(initial)=="battle")
  app.game=game;app.make_map(false);app.show_battle()
  await process_frame
  var chart=app.field_map
  var snapshot=game.save_data("battle")
  var hover=InputEventMouseMotion.new()
  hover.position=chart.chart_point(Vector2(well),chart.chart_rect())
  chart._gui_input(hover)
  assert(chart.hover_tile==well and chart.ink_paths.has(well) and game.pos(archer) not in chart.enemies)
  var press=InputEventMouseButton.new()
  press.position=hover.position;press.button_index=MOUSE_BUTTON_LEFT;press.pressed=true
  chart._gui_input(press)
  assert(app.terrain_card.tile==well and app.terrain_card.dialogue.text.begins_with("Paired inkwells"))
  assert(game.save_data("battle")==snapshot)
  chart.clear_hover()
  assert(chart.hover_tile.x<0)
  app.click_tile(well)
  var painter=game.at(well)
  var road=game.Winch.control(game,painter)
  var landing=game.Winch.far_bank(road)
  var archer_id=archer.id
  var before=game.Fog.sight(game)
  var tiles=game.Fog.ink_road_preview(game,road,game.board_size(),before)
  var objective=app.objective_label.text
  var layer=NodePath(game.Fog.WASH_REVEAL)
  app.side.get_node("LowerFloodgate").pressed.emit()
  while app.screen=="battle" and app.busy and not app.markers.has_node(layer):await process_frame
  assert(app.markers.has_node(layer) and not app.world.has_node("DrawingBrush"))
  var wash=app.markers.get_node(layer)
  assert(wash.mesh.surface_get_array_len(0)==tiles.size()*6)
  assert(wash.material_override.get_shader_parameter("wash_origin")==Vector2(landing))
  assert(not app.unit_nodes[archer_id].visible and app.objective_label.text==objective)
  assert(not app.field_map.get_parent().visible)
  if skip:
   var key=InputEventKey.new();key.keycode=KEY_TAB;key.pressed=true;app._input(key)
  else:
   for frame in 12:await process_frame
   assert(wash.material_override.get_shader_parameter("wash_radius")>0)
   assert(not app.unit_nodes[archer_id].visible and app.objective_label.text==objective)
   while app.markers.has_node(layer):await process_frame
   assert(app.screen=="battle" and app.unit_nodes[archer_id].visible and app.objective_label.text!=objective)
  while app.screen=="battle" and app.busy:await process_frame
  assert(app.screen=="dialogue" and not app.markers.has_node(layer) and not app.skip_combat)
  assert(app.unit_nodes[archer_id].visible)
  app.finish_dialogue()
  while app.busy:await process_frame
  assert(app.unit_nodes[archer_id].visible and app.objective_label.text!=objective and game.ink_deadlines.get(road.id)==3)
  assert(not app.field_map.ink_paths.has(well) and game.pos(archer) in app.field_map.enemies)
  game.next_player_turn()
  app.show_battle()
  await process_frame
  var review=app.side.get_node("ReviewFieldLight")
  var saved=game.save_data("battle")
  var hint=app.battle_hint.text
  assert(review.text=="Ink fades next turn")
  review.grab_focus()
  assert(app.markers.has_node("FadingInkPreview") and app.markers.has_node("FadingLightPreview"))
  assert(app.battle_hint.text.contains("Fog returns in violet"))
  review.pressed.emit()
  assert(app.cursor_tile==landing and review.has_focus())
  assert(app.unit_nodes[archer_id].visible and game.save_data("battle")==saved)
  review.release_focus()
  assert(not app.markers.has_node("FadingInkPreview") and not app.markers.has_node("FadingLightPreview"))
  assert(app.battle_hint.text==hint)
  var span=game.Winch.water_span(road)
  var holder=game.at(Vector2i(23,11))
  assert(game.move_unit(holder,span[0]) and game.wait_unit(holder))
  app.show_battle()
  await process_frame
  var holding=app.side.get_node("ReviewFieldLight")
  var held_save=game.save_data("battle").duplicate(true)
  assert(holding.text==holder.name+" holds the crossing" and holder.name in holding.tooltip_text)
  holding.grab_focus()
  assert(app.markers.has_node("HeldInkPreview") and not app.markers.has_node("FadingInkPreview"))
  assert("Held open in teal" in app.battle_hint.text)
  holding.pressed.emit()
  assert(app.cursor_tile==span[0] and game.save_data("battle")==held_save)
  holding.release_focus()
  assert(not app.markers.has_node("HeldInkPreview"))
 app.field_map_enabled=false
 print("PASS: the ink wash clears only the forecast tiles, holds the archer and enemy count until it lifts, and settles on Tab")

func check_ink_press(app):
 var draft=Draft.new();draft.load_binders_folio_template()
 var copy=Draft.new();assert(copy.decode(draft.encode()).is_empty())
 var start=copy.data.chapters[0].level.site_scenes.filter(func(site):return site.id=="engravers_well")[0]
 assert(start.floodgate[Rules.Winch.PRESS])
 start.floodgate.erase("ink_turns")
 assert(copy.battle_problem(copy.data.chapters[0].level)=="An ink press needs a storybook road that fades.")
 var compiled=app.title_chronicles()["The Binder’s Folio"]
 var game=Rules.new(compiled.content)
 assert(Debug.start(game,Debug.FOLIO_ENGRAVER.id,85246))
 var original=game.save_data("battle").duplicate(true)
 var prior="2bdb6438a020ceabc471d4588fa3136ecbc59ddf7b0a439ec12f849af1b4c6f9"
 original.campaign_id=prior;original.rewind.opening.campaign_id=prior
 assert(game.restore_save(original)=="battle")
 var near=Vector2i(13,4);var far=Vector2i(17,4);var watch=Vector2i(19,6)
 var painter=game.at(near);var pressman=game.at(Vector2i(12,3));var sentry=game.at(watch)
 var site=game.Winch.control(game,painter)
 var span=game.Winch.water_span(site)
 var scout=game.at(Vector2i(13,5))
 assert(scout.id=="sera" and game.move_unit(scout,Vector2i(13,6)))
 game.scouted_ground.erase(far)
 var chart=FieldChart.new();chart.refresh(game)
 assert(not chart.sites.has(far) and not chart.remembered_ink.has(far))
 assert(not game.Winch.press(game,pressman,site) and not pressman.acted)
 assert(game.Winch.lower(game,painter)==site and game.ink_deadlines[site.id]==3)
 chart.refresh(game)
 var path=[near]+span+[far];path.reverse()
 assert(chart.sites.get(far)=="ink_press" and chart.ink_paths[far]==[path])
 assert(game.Fog.visible_wet_press_banks(game)==[far])
 assert(game.Fog.visible_wet_press_banks(game,{}).is_empty())
 assert(game.move_unit(pressman,Vector2i(13,3)) and game.wait_unit(pressman))
 game.begin_enemy_phase();game.next_player_turn()
 var washed=Rules.new(compiled.content)
 var wet_code=game.export_code("battle")
 assert(washed.import_code(wet_code)=="battle")
 washed.begin_enemy_phase();washed.next_player_turn()
 assert(washed.import_code(washed.export_code("battle"))=="battle")
 chart.refresh(washed)
 assert(chart.remembered_ink.get(far)=="ink_press" and not chart.sites.has(far) and not chart.ink_paths.has(far))
 chart.size=Vector2(190,132)
 assert(chart._get_tooltip(chart.chart_point(far,chart.chart_rect())).contains("Last surveyed position"))
 assert(washed.Fog.visible_wet_press_banks(washed).is_empty())
 assert(washed.import_code(wet_code)=="battle")
 chart.refresh(washed)
 assert(chart.sites.get(far)=="ink_press" and not chart.remembered_ink.has(far) and chart.ink_paths[far]==[path])
 chart.free()
 assert(game.move_unit(pressman,far) and site in game.Winch.press_controls(game,pressman))
 var shadow=game.Fog.press_shadow(game,site)
 assert(watch in shadow and far not in shadow and span.all(func(tile):return tile not in shadow))
 var before=game.save_data("battle").duplicate(true)
 app.field_map_enabled=true
 app.game=game;app.make_map(false);app.show_battle();await process_frame
 var next=app.side.get_node("NextSite")
 for attempt in range(game.Fog.visible_sites(game).size()+2):
  next.pressed.emit()
  if app.cursor_tile==far:break
 assert(app.cursor_tile==far)
 app.field_map.tile_pressed.emit(far)
 assert(app.terrain_card.tile==far and app.terrain_card.dialogue.text.contains("Keeps the road"))
 assert(game.save_data("battle")==before)
 app.click_tile(far)
 assert(app.terrain_card.dialogue.text.contains("Keeps the road"))
 var lever=app.side.get_node("PressInkRoad_engravers_well")
 lever.mouse_entered.emit()
 assert(app.markers.has_node("InkPressFogPreview") and app.unit_nodes[sentry.id].visible and game.save_data("battle")==before)
 lever.mouse_exited.emit()
 assert(not app.markers.has_node("InkPressFogPreview"))
 lever.pressed.emit()
 assert(app.busy and app.world.get_node("InkPress_engravers_well/PressLeaf").rotation.z>1.0)
 var saved=Rules.new(compiled.content)
 assert(saved.load_game(app.campaign_save_path())=="battle" and saved.at(far).acted)
 var fixed=game.Winch.pressed_token(game.chapter,site)
 assert(fixed in saved.story_seen and not saved.ink_deadlines.has(site.id))
 var forged=saved.save_data("battle").duplicate(true)
 forged.ink_deadlines={site.id:3}
 assert(not saved.valid_save(forged))
 forged.erase("ink_deadlines");forged.story_seen.erase(saved.site_scene_token(site))
 assert(not saved.valid_save(forged))
 while app.busy:await process_frame
 assert(app.world.get_node("InkPress_engravers_well/PressLeaf").rotation.z<.1 and not app.unit_nodes[sentry.id].visible)
 assert(app.field_map.sites.get(far)=="ink_press" and app.field_map.ink_paths[far]==[path])
 assert(game.Fog.visible_wet_press_banks(game).is_empty())
 var seen=saved.Fog.sight(saved)
 assert(not seen.has(watch) and watch in saved.Fog.unconfirmed_reports(saved,seen))
 assert(saved.Fog.phase_light_preview(saved).due.is_empty())
 saved.begin_enemy_phase();saved.next_player_turn()
 assert(span.all(func(tile):return saved.terrain(tile)=="="))
 saved.trials.flags.ink_blotting=true
 assert(saved.Winch.blot(saved,saved.at(far),site) and fixed not in saved.story_seen)
 assert(saved.Winch.lower(saved,saved.at(near))==site and saved.ink_deadlines[site.id]==5)
 assert(saved.import_code(game.export_code("battle"))=="battle" and saved.rewind.use(saved))
 assert(saved.at(Vector2i(13,3)).id==pressman.id and saved.ink_deadlines[site.id]==3)
 app.field_map_enabled=false
 print("PASS: the far-bank ink press trades sight for a durable crossing, previews fog, checkpoints before it closes, and restores wet ink on recall or repaint")

func check_rubbing_road(app):
 var draft=Draft.new();draft.load_binders_folio_template()
 var copy=Draft.new();assert(copy.decode(draft.encode()).is_empty())
 var level=copy.data.chapters[2].level
 var authored=level.site_scenes.filter(func(site):return site.id=="rubbing_well")[0]
 assert(Rules.Winch.clue_sites(level,authored).any(func(site):return site.id=="scribes_rubbing"))
 authored[Rules.Winch.DISCOVER_FROM]="missing_clue"
 assert(copy.battle_problem(level).contains("dialogue-only"))
 authored[Rules.Winch.DISCOVER_FROM]="scribes_rubbing"
 level.site_scenes=level.site_scenes.filter(func(entry):return entry.id not in ["clasp_well","loose_leaf_well"])
 var stranded=level.site_scenes.filter(func(entry):return entry.id=="scribes_rubbing")[0]
 stranded.position=[31,13]
 assert(copy.battle_problem(level).contains("without its concealed road"))
 assert(copy.ink_well_access(level)[Vector2i(26,13)]=="blocked")
 var compiled=app.title_chronicles()["The Binder’s Folio"]
 var game=Rules.new(compiled.content)
 assert(Debug.FOLIO_RUBBING in Debug.choices(game) and Debug.start(game,Debug.FOLIO_RUBBING.id,64289))
 var clue=Vector2i(23,12);var well=Vector2i(26,13);var landing=Vector2i(31,13)
 var watch=Vector2i(34,14);var site=game.info().site_scenes.filter(func(entry):return entry.id=="rubbing_well")[0]
 var fixture="ConcealedWell_rubbing_well"
 var before=game.save_data("battle").duplicate(true)
 var previous="2bd79b330b5ee35cfc7db0103cbc79d3b14aa609526604efd8250815c9f8c5a8"
 before.campaign_id=previous;before.rewind.opening.campaign_id=previous
 assert(game.restore_save(before)=="battle")
 app.field_map_enabled=true
 app.game=game;app.make_map(false);app.show_battle();await process_frame
 assert(game.Fog.known(game,well) and not game.Fog.known(game,watch))
 assert(not app.world.get_node(fixture).visible and not app.field_map.sites.has(well))
 assert(game.site_events_at(well).is_empty() and not game.Winch.ink_landmarks(game).has(well))
 var probe=Rules.new(compiled.content)
 assert(probe.import_code(game.export_code("battle"))=="battle")
 probe.trials.flags.fog=false
 var porter=probe.at(well+Vector2i.LEFT)
 assert(probe.move_unit(porter,well) and probe.Winch.lower(probe,porter).is_empty() and not porter.acted)
 app.click_tile(clue)
 assert(app.terrain_card.dialogue.text.contains("Clue to an ink well"))
 app.wait_action()
 await process_frame
 assert(app.screen=="dialogue")
 app.finish_dialogue()
 while app.busy:await process_frame
 assert(app.world.get_node(fixture).visible and app.field_map.sites.get(well)=="ink_well")
 assert(not game.Fog.known(game,landing) and not game.Fog.known(game,watch))
 var map_path=[well]+game.Winch.water_span(site)+[landing]
 assert(app.field_map.ink_paths[well]==[map_path])
 assert(probe.import_code(game.export_code("battle"))=="battle" and probe.site_events_at(well)==[site])
 app.click_tile(well+Vector2i.LEFT)
 app.click_tile(well)
 while app.busy:await process_frame
 var draw=app.side.find_children("*","Button",true,false).filter(func(button):return button.text.begins_with("Draw an ink road"))[0]
 draw.mouse_entered.emit()
 assert(app.markers.has_node("InkRoadPreview") and not app.unit_nodes[game.at(watch).id].visible)
 draw.mouse_exited.emit()
 draw.pressed.emit()
 while app.busy:
  await process_frame
  if app.screen=="dialogue":app.finish_dialogue()
  else:app.skip_combat=true
 assert(game.Fog.known(game,watch) and app.unit_nodes[game.at(watch).id].visible)
 assert(game.Winch.water_span(site).all(func(tile):return game.terrain(tile)=="=" and game.Winch.sheltered_road_at(game,tile)))
 assert(game.reachable(game.at(watch),game.occupied_tiles(),20).has(Vector2i(29,13)))
 assert(probe.import_code(game.export_code("battle"))=="battle" and probe.Fog.known(probe,watch))
 var forged=probe.save_data("battle").duplicate(true)
 forged.story_seen.erase(probe.site_scene_token({"id":"scribes_rubbing"}))
 assert(not probe.valid_save(forged))
 assert(probe.rewind.use(probe) and probe.terrain(Vector2i(29,13))=="~" and probe.site_events_at(well).is_empty())
 assert(compiled.story.chapters[2].outcomes.any(func(beat):
  return beat.at=="closing" and beat.seen and beat.token==game.site_scene_token(site) and beat.lines[0].text.contains("blue smear")))
 print("PASS: reading the clue reveals the well and chart route, both armies can use the new cover, and recall hides it. The editor catches an unreachable clue.")
 verify_yard_rounds(compiled,game.export_code("battle"))

func verify_yard_rounds(edition: Dictionary,opening: String):
 var game=Rules.new(edition.content)
 assert(game.import_code(opening)=="battle")
 var tactics=Tactics.new()
 var watch=game.at(Vector2i(34,14))
 var road=Vector2i(28,13)
 assert(game.Fog.known(game,game.pos(watch)) and game.Winch.sheltered_road_at(game,road))
 var stops=[Vector2i(34,10),Vector2i(31,10),Vector2i(31,13)]
 for index in stops.size():
  game.begin_enemy_phase()
  var order=tactics.plan(game,watch)
  assert(order.position==stops[index] and order.action=="wait")
  tactics.apply_plan(game,watch,order)
  game.next_player_turn()
  assert(game.Fog.known(game,game.pos(watch))==(index>0))
  var restored=Rules.new(edition.content)
  assert(restored.import_code(game.export_code("battle"))=="battle")
  assert(restored.at(stops[index]).patrol_next==watch.patrol_next)
 game.begin_enemy_phase()
 var order=tactics.plan(game,watch)
 assert(order.action=="attack" and order.position==road and order.target=="oren")
 assert(not tactics.apply_plan(game,watch,order).is_empty() and watch.patrol_next==4)

 for held in [false,true]:
  assert(game.import_code(opening)=="battle")
  game.trials.flags.contested_signals=true
  var lamp=game.info().site_scenes.filter(func(scene):return scene.id=="cover_lamp")[0]
  var guard=game.living("player").filter(func(unit):return unit.id=="sera")[0]
  guard.x=33;guard.y=16
  assert(game.wait_unit(guard) and game.complete_site_scene(lamp).lit)
  if not held:guard.x=31
  game.begin_enemy_phase()
  watch=game.at(Vector2i(34,14))
  order=tactics.plan(game,watch)
  assert((order.action=="snuff_signal")== (not held))
  tactics.apply_plan(game,watch,order)
  assert(game.Fog.signal_lit(game,lamp)==held and game.Winch.sheltered_road_at(game,road))
 print("PASS: the Yard watcher leaves the blue road’s light, returns to its landing and attacks from the painted span. A held lamp stays lit.")

func check_ink_blotting(app,compiled: Dictionary):
 var game=Rules.new(compiled.content)
 var debug=preload("res://scripts/debug_experiments.gd")
 assert(debug.start(game,"folio_blot_road",Rules.DEFAULT_COMBAT_SEED))
 var near=Vector2i(13,8);var far=Vector2i(17,8)
 var site=game.Winch.ink_banks(game,far)[0]
 var span=game.Winch.water_span(site)
 var painted=game.site_scene_token(site)
 var blotted=game.Winch.blot_token(game.chapter,site)
 var oren=game.at(far);var ivo=game.at(span[-1]);var sera=game.at(near)
 assert(ivo.id=="ivo" and oren.id=="oren" and sera.id=="sera")
 app.game=game;app.make_map();app.show_battle()
 app.click_tile(far)
 var blot=app.side.get_node("BlotInkRoad_upper_ink")
 assert(blot.disabled and blot.tooltip_text.contains("still on the crossing") and not game.Winch.blot(game,oren,site))
 game.action_saves=false
 assert(game.move_unit(ivo,Vector2i(17,9)))
 assert(game.Winch.blot_problem(game,site).contains("Finish moving"))
 assert(game.wait_unit(ivo))
 game.action_saves=true
 app.refresh_pieces();app.update_side()
 app.side.get_node("BlotInkRoad_upper_ink").pressed.emit()
 assert(app.busy and app.world.has_node("BlottingPaper"))
 var saved=Rules.new(compiled.content)
 assert(saved.load_game(app.campaign_save_path())=="battle" and saved.at(far).acted)
 assert(saved.story_seen.has(painted) and saved.story_seen.has(blotted))
 assert(span.all(func(tile):return saved.terrain(tile)=="~"))
 assert(saved.reserve_landings().values().has("Rubric guard"))
 var invalid=saved.save_data("battle");invalid.story_seen.erase(painted)
 assert(not saved.valid_save(invalid))
 var skip=InputEventKey.new();skip.keycode=KEY_TAB;skip.pressed=true;app._input(skip)
 while app.busy:await process_frame
 assert(app.screen=="battle" and span.all(func(tile):return not app.world.has_node(Book.ink_name(tile))))
 assert(not app.world.has_node("BlottingPaper"))
 var recalled=Rules.new(compiled.content)
 assert(recalled.import_code(game.export_code("battle"))=="battle" and recalled.rewind.use(recalled))
 assert(span.all(func(tile):return recalled.terrain(tile)=="="))
 app.click_tile(near)
 assert(app.side.get_node("LowerFloodgate").text=="Redraw ink road")
 app.side.get_node("LowerFloodgate").pressed.emit()
 assert(app.busy and app.world.has_node("DrawingBrush"));app._input(skip)
 while app.busy:await process_frame
 assert(app.screen=="battle" and span.all(func(tile):return game.terrain(tile)=="="))
 assert(app.world.find_child("WetInk",true,false)==null)
 assert(game.story_seen.count(painted)==1 and blotted not in game.story_seen)
 print("PASS: the company can blot an empty road from the far bank, saves before the animation, restores it on phase recall, and redraws without erasing the enemy warning or replaying dialogue")

func check_folio_experiment(app,compiled: Dictionary):
 var game=Rules.new(compiled.content)
 Draft.prepare_playtest(game,compiled.settings,0,6812,0);game.start_battle()
 app.game=game;app.make_map(false);app.show_battle()
 var before=game.save_data("battle").duplicate(true)
 var regular_path=app.campaign_save_path()
 assert(app.campaign_preview.get("return","")=="title")
 app.debug_session.begin(game,"battle")
 app.show_debug_tools("battle")
 app.ui.find_child("OpenExperimentSetups",true,false).pressed.emit()
 assert(app.screen=="debug_experiments")
 var setup=app.ui.find_child("StartExperiment_folio_upper_ink",true,false)
 assert(setup!=null and app.campaign_save_path()!=regular_path)
 assert(app.ui.find_child("StartExperiment_council_terraces",true,false)==null)
 setup.pressed.emit()
 assert(app.screen=="battle" and game.Fog.active(game) and game.trials.flags.engineering)
 var well=Vector2i(13,8)
 assert(not game.Fog.known(game,well))
 var sera=game.living("player").filter(func(unit):return unit.id=="sera")[0]
 var oren=game.living("player").filter(func(unit):return unit.id=="oren")[0]
 app.click_tile(game.pos(sera));app.raise_field_lantern()
 while app.busy:await process_frame
 assert(game.Fog.known(game,well) and game.Fog.enemies(game).any(func(unit):return unit.name=="Red ink keeper"))
 app.click_tile(game.pos(oren));app.click_tile(well)
 while app.busy:await process_frame
 assert(game.pos(oren)==well and app.side.has_node("LowerFloodgate"))
 assert(app.debug_session.end(game)=="battle" and not app.debug_session.active)
 assert(game.save_data("battle")==before and app.campaign_save_path()==regular_path)
 print("PASS: the tome Debug setup exposes the well and keeper by lantern, reaches the draw command, and restores the original battle exactly")

func check_combat_cut(app,compiled: Dictionary):
 var game=Rules.new(compiled.content)
 Draft.prepare_playtest(game,compiled.settings,0,69517,0)
 game.start_battle()
 var north=game.info().site_scenes[0]
 var painter=game.living("player")[1];painter.x=13;painter.y=8
 assert(game.Winch.lower(game,painter).id==north.id)
 var swordsman=game.living("player")[0];swordsman.x=16;swordsman.y=8
 var watch=game.living("enemy")[1];watch.x=17;watch.y=8
 app.scenery.batching_enabled=false
 app.game=game;app.make_map(false);app.show_battle()
 assert(app.score_director.current_id=="folio")
 if not app.music.playing:app.music.play()
 var decoder=app.music.get_stream_playback()
 var pair=app.score
 var state=game.save_data("battle").duplicate(true)
 var phases={"map":false,"arena":false,"return":false,"ablaze":false}
 var ink=Book.arena_crossing(game,game.pos(watch),game.pos(swordsman))
 assert(ink.id==north.id)
 var observe=func():
  if app.stage.visible and app.score_director.arrangement_blend>.95:phases.ablaze=true
  var veil=app.ui.get_node_or_null("CombatTransition")
  if veil==null or not veil.visible:return
  assert(veil.material is ShaderMaterial and veil.material.shader==app.CombatTransition.FOLIO_CUT)
  assert(veil.material.get_shader_parameter("crossing_pigment")==ink.pigment)
  assert(veil.material.get_shader_parameter("crossing_lit")==ink.lit)
  if app.stage.visible:
   assert(app.stage.has_node("ArenaInkRoad"))
   phases.arena=true
  elif app.world.visible:
   if veil.revealing:phases.return=true
   else:phases.map=true
 process_frame.connect(observe)
 await app.cinematic(swordsman,watch,[{"actor":swordsman.id,"target":watch.id,"damage":1,"remaining":watch.hp-1,"hit":true,"crit":false}])
 process_frame.disconnect(observe)
 assert(phases.values().all(func(seen):return seen))
 assert(app.ui.get_node_or_null("CombatTransition")==null and app.world.visible and app.markers.visible)
 assert(game.save_data("battle")==state)
 await create_timer(.5).timeout
 assert(app.score==pair and app.music.get_stream_playback()==decoder and is_zero_approx(app.score_director.arrangement_blend))
 print("PASS: the tome carries the ink-road pigment and light into every stage of the paper cut, and restores the same battle")

func check_prior_tome_saves(app):
 var draft=Draft.new();draft.load_storybook_template(false)
 var chapter=draft.data.chapters[0]
 var unblotted=draft.compile()
 chapter.level.enemies=chapter.level.enemies.filter(func(enemy):return not enemy.has("arrival_site"))
 chapter.level.site_scenes[0].lines.pop_back()
 chapter.level.tactical_brief="Stand on an ink well and spend an action to draw a three-tile road. Both armies can cross it. Light the marginal lantern to scout the far bank. The top and bottom margins remain open."
 var baseline=draft.compile()
 assert(baseline.content.authoring_signature=="d2e7e9d49cb8c2022d8774d5af1bdc34f43d8969c06c9ee80156846997bef933")
 var lamp=chapter.level.site_scenes.filter(func(site):return site.id=="margin_lantern")[0]
 lamp.lines[0].text="A paper lantern hangs from an inked nail. Ivo opens its shutters and the far bank comes into focus."
 var previous=draft.compile()
 assert(previous.content.authoring_signature=="1c30ff0a40bf1f82b4b16e5c7c7324230e67eb249c35cab0e846cb468afa09c2")
 var editions=[unblotted,baseline,previous]
 chapter.erase("outcomes")
 chapter.level.site_scenes.filter(func(site):return site.id=="index_ink")[0].lines=[]
 var defaults=draft.new_document(false)
 for index in draft.data.recruits.size():draft.data.recruits[index].ending=defaults.recruits[index].ending
 var historical={
  "dawnless":"8daf1b35f434454570a209f4ec88d4142bad91945c95198df4a5b2ccc9698595",
  "folio":"d0c6a47d435dd2f670d8d45f36d6245e90368fab5f6366089f6628e739eaca61",
 }
 for theme in historical:
  chapter.level.score_theme=theme
  var legacy=draft.compile()
  assert(legacy.content.authoring_signature==historical[theme])
  editions.append(legacy)
 for legacy in editions:
  var game=Rules.new(legacy.content)
  Draft.prepare_playtest(game,legacy.settings,0,619301,0)
  game.trials.flags.hard_campaign=true
  game.start_battle()
  var painter=game.living("player")[0];painter.x=13;painter.y=8
  assert(game.Winch.lower(game,painter).id=="upper_ink")
  game.story_seen.append("opening_0")
  app.show_save_transfer("title");app.transfer_text.text=game.export_code("battle")
  await app.import_pasted_save()
  assert(app.screen=="battle" and app.campaign_save_path()==app.save_path+".unwritten-road")
  assert(app.game.info().score_theme=="folio" and app.score_director.current_id=="folio")
  assert(app.game.terrain(Vector2i(15,8))=="=" and app.game.rng.state==game.rng.state)
  assert(app.game.terrain(Vector2i(8,10))==game.terrain(Vector2i(8,10)))
  assert(app.game.info().site_scenes.all(func(site):return site.id!="blotted_line"))
  assert(app.game.enemy_waves.map(func(wave):return [wave.unit.id,wave.unit.name,wave.get("arrival_site","")])==
   game.enemy_waves.map(func(wave):return [wave.unit.id,wave.unit.name,wave.get("arrival_site","")]))
 print("PASS: five earlier tome transfers keep the open bank, painted road, combat seed, synchronized theme and their exact Hard reserves")

func check_binder(app):
 var boss=app.game.living("enemy").filter(func(unit):return unit.get("boss",false))[0]
 var sprite=app.map_catalog.assets["commander.the_binder"]
 assert(app.unit_nodes[boss.id].visual_id==sprite.id and sprite.frames.size()==32)
 for facing in ["north","east","south","west"]:
  assert(sprite.clips.act[facing].cues[0].name=="contact")
 var portrait=app.portraits.get_forecast_portrait(boss)
 assert(portrait.has_meta("forecast_cutout") and portrait.atlas.resource_path=="res://assets/portraits/the-binder.webp")
 assert(app.portraits.get_critical_portrait(boss).atlas==portrait)
 app.preferences.values.character_models="revised"
 app.prepare_stage_preview({"environment":"castle"})
 var model=app.make_fighter(boss,Vector3.ZERO)
 await process_frame
 assert(model.model.get_meta("company_art","")=="the_binder")
 var rig=model.model.get_node("Rig/Armature/Skeleton3D")
 var head=rig.get_node("CompanyHead")
 var palette=[]
 for slot in head.mesh.get_surface_count():palette.append(head.mesh.surface_get_material(slot).resource_name.get_slice(".",0))
 assert("Hood" in palette and "SilverHair" in palette and "CompanyFace" in palette)
 var viewer=app.game.living("player").filter(func(unit):return unit.id=="lyra")[0]
 var seen=[]
 var challenge=app.Commanders.take_challenge(viewer,boss,app.game.info().boss,seen)
 assert(challenge.line.begins_with("I kept the page open") and app.Commanders.take_challenge(viewer,boss,app.game.info().boss,seen).is_empty())
 var surfaces=Vertices.prepare(model,func(material):
  if material is not ShaderMaterial:return true
  var shader=material.shader.resource_path
  return not shader.ends_with("cape_floor.gdshader") and not (shader.ends_with("character.gdshader") and material.get_shader_parameter("cloth_floor_enabled")))
 var fall=model.player.get_animation("Death01")
 assert(not surfaces.is_empty())
 fall.loop_mode=Animation.LOOP_NONE
 model.set_process(false)
 model.pose("down",.01)
 for frame in range(33):
  model.player.play("Death01",0)
  model.player.seek(fall.length*frame/32,true,true)
  model.player.pause();model.refresh_skeleton()
  assert(Vertices.minimum(model,surfaces)>=-.001)
 model.queue_free()
 print("PASS: The Binder uses his portrait, fitted hood and face, ground clearance on defeat, and a saved one-time challenge")
 await check_binder_thunder(app,viewer,boss)
 await check_binder_defeat(app,viewer,boss)

func check_binder_thunder(app,viewer: Dictionary,boss: Dictionary):
 viewer.x=28;viewer.y=6
 app.make_map(false);app.show_battle()
 var ink=app.CombatSpell.INK_THUNDER
 assert(app.game.can_attack(boss,viewer) and app.game.item_for(boss).id=="thunder")
 assert(app.combat_spell_visual(boss)==ink)
 var ordinary=boss.duplicate();ordinary.boss=false
 assert(app.combat_spell_visual(ordinary)=="thunder")
 var before=app.game.save_data("battle").duplicate(true)
 var phases={"gathering":false,"flight":false,"impact":false,"map":false}
 var observe=func():
  var charge=app.stage.get_node_or_null("CombatCharge")
  if charge!=null:
   assert(charge.spell==ink and charge.get_node("Element0").mesh==app.CombatSpell.folded_leaf())
   phases.gathering=true
  var flight=app.stage.get_node_or_null("CombatProjectile")
  if flight!=null:
   assert(flight.spell==ink and flight.find_child("FoldedLeaf0",true,false)!=null)
   phases.flight=true
  var burst=app.stage.get_node_or_null("CombatImpact/ElementalBurst")
  if burst!=null:
   assert(burst.spell==ink)
   phases.impact=true
  var map_flight=app.pieces.get_node_or_null("MapProjectile")
  if map_flight!=null:
   assert(map_flight.spell==ink and map_flight.find_child("FoldedLeaf0",true,false)!=null)
   phases.map=true
 process_frame.connect(observe)
 var events=[{"actor":boss.id,"target":viewer.id,"damage":1,"remaining":viewer.hp-1,"hit":true,"crit":false}]
 await app.cinematic(boss,viewer,events)
 app.preferences.values.combat="map"
 await app.cinematic(boss,viewer,events)
 app.preferences.values.combat="all"
 process_frame.disconnect(observe)
 assert(phases.values().all(func(seen):return seen) and app.game.save_data("battle")==before)
 print("PASS: The Binder’s ink thunder uses folded leaves and a distinct impact in 3D and on the tactical map")

func check_binder_defeat(app,viewer: Dictionary,boss: Dictionary):
 viewer.x=28;viewer.y=6
 app.make_map(false);app.show_battle()
 var damage=int(boss.hp)
 var lethal=[{"actor":viewer.id,"target":boss.id,"damage":damage,"remaining":0,"hit":true,"crit":false}]
 var before=app.game.save_data("battle").duplicate(true)
 for skip in [false,true]:
  var seen={"visible":false,"cleared":false}
  var observe=func():
   var effect=app.stage.get_node_or_null("CombatDefeat")
   if effect==null:return
   var flakes=effect.get_node("LooseInk")
   assert(flakes.flakes.size()==flakes.FLAKES)
   if not seen.visible and flakes.flakes.any(func(flake):return flake.visible):
    seen.visible=true
    if skip:app.skip_combat=true
   if seen.visible and not effect.actor.visible:seen.cleared=true
  process_frame.connect(observe)
  await app.cinematic(viewer,boss,lethal,{viewer.id:viewer.hp,boss.id:damage})
  process_frame.disconnect(observe)
  assert(seen.visible and (skip or seen.cleared))
  assert(app.stage.get_node_or_null("CombatDefeat")==null and not app.stage.visible)
  assert(app.world.visible and app.markers.visible and app.game.save_data("battle")==before)
 print("PASS: The Binder scatters into folded ink, finishes or skips cleanly, and preserves the battle state")
