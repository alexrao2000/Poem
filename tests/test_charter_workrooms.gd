extends SceneTree
const Draft=preload("res://scripts/campaign_draft.gd")
const Rules=preload("res://scripts/rules.gd")
const Scenery=preload("res://scripts/scenery.gd")
const Backdrop=preload("res://scripts/dialogue_backdrop.gd")
const Survivors=preload("res://scripts/story_survivors.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
const Measures=preload("res://scripts/measures_court.gd")

func _initialize():call_deferred("run")

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 var copy=Draft.new();assert(copy.decode(draft.encode()).is_empty())
 var built=copy.compile();var scenery=Scenery.new();scenery.batching_enabled=false
 assert(copy.playtest_problem(16).is_empty())
 verify_print_case_meshes()
 for index in [16,24]:
  var archive=index==24
  var game=Rules.new(built.content);game.chapter=index;game.trials.flags.treasure=true
  game.deployed=["lyra","nell"];game.start_battle()
  var thief=game.living("player").filter(func(u):return u.job=="Duelist")[0]
  var site=game.Treasure.unopened(game)[0]
  var context=scenery.combat_context(game,thief,game.living("enemy")[0])
  assert(context.field_setting==("print_room" if archive else "grain_yard"))
  var arena=Node3D.new();root.add_child(arena);scenery.battle_landscape(arena,Vector3.ZERO,context)
  var room=arena.get_node("DrownedArchive" if archive else "KilnCourt")
  var wall=room.get_node("PaintedLongView").material_override
  var floor=room.get_node("WorkroomFloor")
  assert(floor.position.y<0.0 and floor.material_override.shader!=wall.shader)
  if archive:
   assert(wall.get_shader_parameter("painting")==Backdrop.location_texture(game.info(),index,"opening"))
   assert(floor.material_override==scenery.Workrooms.floor_material())
   var oak=scenery.building_material(scenery.BuildingFinish.OAK)
   assert(floor.material_override.get_shader_parameter("timber_atlas")==oak.get_shader_parameter("atlas_texture"))
   assert(room.has_node("PrintingPress") and room.has_node("FloodedAisle"))
   var bays=room.find_children("ArchiveSideBay*","Node3D",false,false)
   assert(bays.size()==4)
   for bay in bays:
    assert(bay.position.length()>16.0 and bay.basis.z.dot(-bay.position.normalized())>.99 and bay.has_node("MasonryArch"))
  else:
   assert(floor.material_override.get_shader_parameter("ash_paving"))
   assert(wall.get_shader_parameter("skyline")==scenery.Workrooms.KILN_SKYLINE)
   assert(Backdrop.location_texture(game.info(),index,"opening")==scenery.Workrooms.KILN)
   var handcart=room.get_node("KilnBrickHandcart")
   var wheels=handcart.find_children("SpokedWheel*","MeshInstance3D",false,false)
   assert(wheels.size()==2 and handcart.has_node("ParkingLeg"))
   for wheel in wheels:assert(is_equal_approx(wheel.position.y,.251*wheel.scale.x))
   assert(handcart.find_children("LoadBrick*","MeshInstance3D",false,false).size()==12)
  arena.free()
  var later=25 if archive else 18
  var section="opening" if archive else "closing"
  var witness="little nick" if archive else "missing a toe"
  var mentions_witness=func(line):return witness in line.text
  assert(not Draft.Outcomes.lines(built.story,later,section,game.story_seen).any(mentions_witness))
  thief.x=site.position[0];thief.y=site.position[1]
  assert(game.Treasure.open_chest(game,thief,site))
  var saved=Rules.new(built.content);assert(saved.restore_save(game.save_data("battle").duplicate(true))=="battle")
  var lines=Draft.Outcomes.lines(built.story,later,section,saved.story_seen)
  var speaker="recruit_linnet" if archive else "recruit_meret"
  assert(lines.any(mentions_witness) and lines.any(func(line):return line.speaker==speaker))
  var absent=Survivors.resolve(lines,[speaker])
  assert(absent.any(mentions_witness) and not absent.any(func(line):return line.speaker==speaker))
 verify_delivery_book(built,scenery)
 verify_gallery_crossing(built.content,scenery)
 verify_archive_exterior(built.content,scenery)
 await verify_archive_roll(copy)
 await verify_measures(copy,scenery)
 print("PASS: both authored rooms keep their backdrop paintings and separate floors, the archive has four inward-facing side bays, and cutoffs, saved decisions and survivor scenes resolve")
 quit()

func verify_print_case_meshes():
 var scenery=Scenery.new()
 var original_scene=Node3D.new();root.add_child(original_scene)
 scenery.batching_enabled=false
 var original=scenery.Workrooms.type_case(scenery,original_scene,Vector3(4.9,.1,-5.4),1.45)
 original.rotation.y=.37
 assert(original.get_child_count()==58,"The unbatched cabinet retains its frame, drawers, fittings and bound registers")
 var placed_scene=Node3D.new();root.add_child(placed_scene)
 scenery.batching_enabled=true
 var placed=scenery.Workrooms.type_case(scenery,placed_scene,original.position,original.scale.x)
 placed.rotation=original.rotation
 var duplicate_scene=Node3D.new();root.add_child(duplicate_scene)
 var other=scenery.Workrooms.type_case(scenery,duplicate_scene,Vector3(6.8,0,4.2),1.02)
 assert(placed.get_child_count()==8 and other.get_child_count()==8)
 for index in placed.get_child_count():
  var first=placed.get_child(index);var second=other.get_child(index)
  assert(first.mesh==second.mesh and first.material_override==second.material_override)
 assert(scenery.batcher.combine(original_scene,false).vertices==scenery.batcher.combine(placed_scene,false).vertices)
 for expected in original_scene.get_children().filter(func(node):return node is MeshInstance3D):
  var actual=placed_scene.get_children().filter(func(node):
   return node is MeshInstance3D and node.material_override==expected.material_override)[0]
  var raw=expected.mesh.surface_get_arrays(0);var baked=actual.mesh.surface_get_arrays(0)
  for channel in [Mesh.ARRAY_VERTEX,Mesh.ARRAY_NORMAL,Mesh.ARRAY_TANGENT]:
   assert(raw[channel].size()==baked[channel].size())
   var largest=0.0
   for index in raw[channel].size():
    var delta=raw[channel][index]-baked[channel][index]
    largest=maxf(largest,delta.length() if delta is Vector3 else absf(delta))
   assert(largest<=.0005,"Cabinet mesh channel %d differs by %f"%[channel,largest])
  assert(raw[Mesh.ARRAY_INDEX]==baked[Mesh.ARRAY_INDEX] and raw[Mesh.ARRAY_TEX_UV]==baked[Mesh.ARRAY_TEX_UV])
 for stage in [original_scene,placed_scene,duplicate_scene]:stage.free()
 print("PASS: eight shared cabinet meshes preserve paint, placement, index order, positions, normals, tangents and UVs")

func verify_archive_exterior(content,scenery):
 var game=Rules.new(content);game.chapter=24;game.start_battle()
 var before=game.save_data("battle").duplicate(true)
 var board=game.board_size()
 var world=Node3D.new();root.add_child(world)
 scenery.landscape(world,game)
 var shared_floor=scenery.Workrooms.floor_material()
 assert(world.find_children("*","MeshInstance3D",true,false).any(func(node):return node.material_override==shared_floor))
 var aprons=world.get_children().filter(func(node):
  if not node is MeshInstance3D or not node.material_override is ShaderMaterial:return false
  var extent=node.material_override.get_shader_parameter("apron_half_extent")
  return extent is Vector2 and extent!=Vector2.ZERO)
 assert(aprons.size()==1 and aprons[0].material_override.get_shader_parameter("apron_center")==Vector2(board)*.5)
 var gallery=world.get_node("ArchiveRearGallery")
 assert(gallery.find_children("MasonryArch*","MeshInstance3D",false,false).size()==roundi(board.x/5.4))
 assert(gallery.position.z<-2.5)
 var spill=world.get_node("ArchiveSpillway")
 var west=spill.get_node("ArchiveWestWater");var south=spill.get_node("ArchiveSouthWater")
 assert(west.material_override==south.material_override)
 assert(is_equal_approx(west.position.x+west.mesh.size.x*.5,-.5))
 assert(is_equal_approx(west.position.z+west.mesh.size.y*.5,board.y-.5))
 assert(is_equal_approx(south.position.z-south.mesh.size.y*.5,board.y-.5))
 assert(west.position.y==south.position.y and is_equal_approx(west.position.y,Scenery.MAP_WATER_LEVEL))
 var west_bank={};var south_bank={}
 for bank in spill.find_children("ArchiveBank*","MeshInstance3D",false,false):
  if bank.position.z>board.y-1:south_bank[roundi(bank.position.x)]=true
  else:west_bank[roundi(bank.position.z)]=true
 for index in board.y:assert(west_bank.has(index)==(game.terrain(Vector2i(0,index)) not in ["~","="]))
 for index in board.x:assert(south_bank.has(index)==(game.terrain(Vector2i(index,board.y-1)) not in ["~","="]))
 assert(game.save_data("battle")==before)
 world.free()
 print("PASS: the rear gallery stays beyond the battle, the spillway joins the existing waterline, and every edge channel stays open without changing the save")

func verify_gallery_crossing(content,scenery):
 var game=Rules.new(content)
 game.chapter=24
 var first={"x":6,"y":4};var other={"x":8,"y":4}
 var context=scenery.combat_context(game,first,other)
 assert(context.archive_crossing.tile==Vector2i(7,4) and context.archive_crossing.x==0.0)
 var arena=Node3D.new();root.add_child(arena)
 scenery.battle_landscape(arena,Vector3.ZERO,context)
 var room=arena.get_node("DrownedArchive")
 var crossing=room.get_node("UpperGalleryCrossing")
 assert(crossing.get_node("IntakeWater").position.y<-.4)
 assert(crossing.find_children("GalleryPlank*","MeshInstance3D",false,false).size()==15)
 assert(not room.has_node("WorkroomFloor") and not room.has_node("FloodedAisle"))
 assert(room.find_children("GalleryBank*","MeshInstance3D",false,false).size()==2)
 assert(room.has_node("PaintedLongView") and room.has_node("PrintingPress"))
 arena.free()
 other.x=7
 assert(is_equal_approx(scenery.combat_context(game,first,other).archive_crossing.x,.8))
 assert(is_equal_approx(scenery.combat_context(game,first,other,-1).archive_crossing.x,-.8))
 other.x=5
 assert(scenery.combat_context(game,first,other).archive_crossing.is_empty())
 assert(Scenery.Workrooms.crossing_context(game,Vector2i(6,5),Vector2i(8,5),Vector2.RIGHT).is_empty())
 print("PASS: Archive combat uses an open crossing in its lane, splits the floor for visible water, mirrors an off-center deck, and leaves same-bank exchanges on the old floor")

func verify_archive_roll(draft):
 var app=load("res://main.tscn").instantiate()
 app.settings_path="";app.save_path="/private/tmp/poem-archive-roll-%d.json"%Time.get_ticks_usec()
 root.add_child(app);await process_frame
 var canon=app.roads_between_campaign()
 var game=Rules.new(canon.content);app.game=game;app.story=canon.story
 game.chapter=draft.index_for("archive");game.action_saves=true
 game.trials.flags.civilians=true;game.start_battle()
 var index=game.chapter
 var previous=game.save_data("battle")
 previous.campaign_id="2dc534051013c62b22f6ab235fb9945976076ed3729918811af98d84bd4beebd"
 assert(game.restore_save(previous)=="battle")
 var roll=game.info().site_scenes.filter(func(site):return site.id=="roll_call")[0]
 var layers=game.info().site_scenes.filter(func(site):return site.id=="kes")[0]
 var name_value="MusterDesk_"+roll.id
 var reader=game.living("player")[0]
 reader.x=roll.position[0];reader.y=roll.position[1]
 assert(app.chapter_dialogue(index,"opening").any(func(line):return line.text.contains("a Lowwater address")))
 var token=Draft.Outcomes.token(draft.index_for("steps"),"petitioners_gate")
 game.story_seen.append(token)
 var opening=app.chapter_dialogue(index,"opening")
 assert(opening.any(func(line):return line.text.contains("a Lowwater ferryman")) and not opening.any(func(line):return line.text.contains("a Lowwater address")))
 app.make_map();app.show_battle()
 assert(app.world.has_node("ArchiveBridge_7_4") and app.world.has_node("ArchiveBridge_7_7"))
 assert(app.world.get_node("BinderyStove").position.distance_to(Vector3(layers.escort.shelter[0]-.32,0,layers.escort.shelter[1]+.24))<.001)
 var copies=app.world.get_node(name_value+"/SignedCopies")
 assert(not copies.visible)
 var preceding=app.scenery.combat_context(game,{"x":2,"y":6},reader)
 assert(preceding.archive_roll.id==roll.id and not preceding.archive_roll.read)
 assert(game.wait_unit(reader))
 var done=[false];read_archive_roll(app,done)
 assert(app.screen=="dialogue");app.finish_dialogue()
 while not done[0]:await process_frame
 assert(copies.visible and not game.enemy_waves.any(func(wave):return wave.unit.name==roll.stop_reserve))
 var restored=Rules.new(canon.content)
 assert(restored.load_game(app.save_path)=="battle" and restored.site_scene_token(roll) in restored.story_seen)
 var context=app.scenery.combat_context(restored,{"x":2,"y":6},{"x":2,"y":7})
 var arena=Node3D.new();root.add_child(arena)
 app.scenery.battle_landscape(arena,Vector3.ZERO,context)
 assert(context.archive_roll.read and arena.get_node("DrownedArchive/"+name_value+"/SignedCopies").visible)
 arena.free()
 await Shutdown.dispose(app)
 print("PASS: both Archive bridge markers and Kes’s shelter follow the field, the roll shows sealed copies after saving, and the record carries across from Charter Steps")

func read_archive_roll(app,done: Array):
 done[0]=await app.present_site_scenes()

func verify_measures(draft,scenery):
 var index=draft.index_for("measures")
 var app=load("res://main.tscn").instantiate();app.settings_path="";app.save_path=""
 root.add_child(app);await process_frame
 var campaign=app.roads_between_campaign()
 var game=Rules.new(campaign.content);game.chapter=index;game.start_battle()
 assert(draft.playtest_problem(index).is_empty() and game.info().field_setting==Measures.SETTING)
 var previous=game.save_data("battle");previous.campaign_id="955e4a7e1847060b38b4fd32e84fd9ada0864e1a1a9d1ed17078cde2e3f64831"
 assert(game.restore_save(previous)=="battle","The previous House of Measures deployment can still resume")
 var map=Node3D.new();root.add_child(map);scenery.landscape(map,game)
 assert(Measures.station_tiles(game).keys()==[Vector2i(7,2),Vector2i(12,2)])
 assert(map.get_node("WeighingOffice").has_node("ScaleBeam") and map.get_node("CountersealOffice").has_node("CounterSill"))
 for position in [Vector2i(6,3),Vector2i(13,2)]:
  var context=scenery.combat_context(game,{"x":position.x,"y":position.y+1},{"x":position.x,"y":position.y})
  assert(context.near_counterseals==(position==Vector2i(13,2)))
  var arena=Node3D.new();root.add_child(arena);scenery.battle_landscape(arena,Vector3(35,0,0),context)
  var scales=arena.get_node("WeighingOffice");var seals=arena.get_node("CountersealOffice")
  assert((seals.position.z>scales.position.z)==context.near_counterseals)
  assert(arena.has_node("MeasuresPaving") and scales.find_children("ScalePan*","MeshInstance3D",true,false).size()>=1 and seals.has_node("LedgerPage"))
  arena.free()
 var texture=Backdrop.location_texture(game.info(),index,"opening")
 assert(texture.resource_path.ends_with("house-of-measures.webp") and texture.get_size()==Vector2(1672,941))
 var opening=campaign.story.chapters[index].opening
 assert(opening[0].text.contains("one sack") and Survivors.resolve(opening,["recruit_tem"])[1].speaker=="narrator")
 assert(game.capture_tiles().size()==2 and game.standard_hold_required(game.info()))
 map.free();await Shutdown.dispose(app)
 print("PASS: the two House of Measures desks anchor to blocked cells, appear in map and close-up combat, show the new painted opening, and keep the previous two-standard battle save valid")

func verify_delivery_book(built: Dictionary,scenery):
 var game=Rules.new(built.content)
 game.chapter=16;game.trials.flags.engineering=true;game.action_saves=true
 game.deployed=["lyra","nell"];game.start_battle()
 var lyra=game.living("player")[0]
 var runner=game.living("player")[1]
 lyra.x=7;lyra.y=5;runner.x=6;runner.y=7
 var desk=Vector2i(9,7)
 var site=game.site_events_at(desk)[0]
 var shutter=game.site_events_at(game.pos(runner))[0]
 assert(site.stop_reserve=="Night watch" and shutter.id=="kiln_shutter")
 assert(not game.reachable(lyra).has(desk))
 assert(game.wait_unit(runner))
 var opened=game.complete_site_scene(shutter).get("opened",[])
 assert(opened.size()==2 and Vector2i(opened[0],opened[1])==Vector2i(8,5))
 assert(game.terrain(Vector2i(8,5))=="p" and game.movement_path(lyra,desk).has(Vector2i(8,5)))
 var pending=game.save_data("battle").duplicate(true)
 assert(game.move_unit(lyra,desk) and game.wait_unit(lyra))
 assert(game.complete_site_scene(site).intercepted=="Night watch")
 assert(not game.enemy_waves.any(func(wave):return wave.unit.name=="Night watch"))
 var resumed=Rules.new(built.content)
 assert(resumed.restore_save(game.save_data("battle"))=="battle")
 var branches=Draft.Outcomes.lines(built.story,17,"opening",resumed.story_seen)
 var mentions_book=func(line):return "delivery book on a cask" in line.text
 assert(branches.any(mentions_book))
 assert(Survivors.resolve(branches,["recruit_meret"]).any(func(line):return "The deckhands make a copy for every boat" in line.text))
 assert(not Draft.Outcomes.lines(built.story,17,"opening",pending.story_seen).any(mentions_book))
 assert(resumed.restore_save(pending)=="battle")
 resumed.turn=4;resumed.begin_enemy_phase()
 assert(resumed.living("enemy").any(func(unit):return unit.name=="Night watch"))
 resumed.next_player_turn()
 assert(resumed.site_events_at(desk)==[site] and resumed.site_scene_lines(site)==site.late_lines)
 var late_visitor=resumed.at(Vector2i(7,5))
 assert(resumed.move_unit(late_visitor,desk) and resumed.site_action_label(site)=="Copy the cargo list")
 assert(resumed.wait_unit(late_visitor) and resumed.complete_site_scene(site)=={"visited_late":true})
 assert(resumed.complete_site_scene(site).is_empty() and resumed.site_events_at(desk).is_empty())
 var late=resumed.ReserveOrders.late_token(16,site.id)
 assert(late in resumed.story_seen and resumed.site_scene_token(site) not in resumed.story_seen)
 assert(resumed.restore_save(resumed.save_data("battle"))=="battle")
 var approach=resumed.forward_approach(resumed.content.chapters[17],resumed.story_seen)
 assert(approach.name=="Grain landing" and approach.positions.map(resumed.Winch.point)==[Vector2i(15,8),Vector2i(16,9)])
 assert(resumed.Outcomes.lines(built.story,17,"opening",resumed.story_seen).any(func(line):return "copied cargo list" in line.text))
 assert(resumed.forward_approach(resumed.content.chapters[17],game.story_seen).is_empty())
 resumed.chapter=17;resumed.start_battle()
 var swords=resumed.enemy_waves.filter(func(wave):return wave.unit.name=="Contract swords")[0]
 assert(swords.turn==3 and resumed.pos(swords.unit)==Vector2i(8,8))

 var map=Node3D.new();root.add_child(map)
 scenery.landscape(map,game)
 var stand=map.get_node("DeliveryBook")
 assert(stand.position.distance_to(Vector3(9.26,0,7.33))<.001)
 var context=scenery.combat_context(game,{"x":9,"y":7},{"x":10,"y":7})
 assert(context.has("delivery_desk_x"))
 var far=scenery.combat_context(game,{"x":1,"y":3},{"x":2,"y":3})
 assert(not far.has("delivery_desk_x"))
 var arena=Node3D.new();root.add_child(arena)
 scenery.battle_landscape(arena,Vector3.ZERO,context)
 assert(arena.has_node("KilnCourt/DeliveryBook"))
 assert(arena.get_node("KilnCourt/DeliveryBook").get_child_count()==stand.get_child_count())
 map.free();arena.free()
