extends SceneTree

const Draft=preload("res://scripts/campaign_draft.gd")
const Rules=preload("res://scripts/rules.gd")
const Scenery=preload("res://scripts/scenery.gd")
const Camp=preload("res://scripts/lowwater_camp.gd")
const Backdrop=preload("res://scripts/dialogue_backdrop.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
const BEFORE="85c7c49feb7b3a66048e457cf9ce344bdd729816d9b89f5c28e734087f0b1143"
const BOARD="6ca43ff2576fb8b5f0dde191fce723e1d2385a1325cdc21dea5bdaa24e478c40"

func _initialize():call_deferred("run")

func test_arena(game,scenery,bridge: bool):
 var end=Vector2i(7,3) if bridge else game.objective_position()
 var start=end+Vector2i.LEFT
 var context=scenery.combat_context(game,{"x":start.x,"y":start.y},{"x":end.x,"y":end.y})
 assert(context.has("lowwater_landing_x") and (context.terrain=="=")==bridge)
 var arena=Node3D.new();root.add_child(arena)
 scenery.battle_landscape(arena,Vector3(35,0,0),context)
 var water=arena.get_node("LowwaterArenaReach")
 var boat=arena.get_node("LowwaterRescueSkiff")
 assert(water.position.y<boat.position.y and boat.position.y<0.0)
 assert(arena.has_node("LowwaterAidShelter")==not bridge and arena.has_node("ArenaDeck")==bridge)
 assert(is_equal_approx(arena.get_node("LowwaterArenaBank").position.z-arena.get_node("LowwaterArenaBank").mesh.size.y*.5,3.55 if bridge else -4.85))
 for part in ["LowwaterNearMud","LowwaterFarMud"]:
  var arrays=arena.get_node(part).mesh.surface_get_arrays(0)
  var vertices=Array(arrays[Mesh.ARRAY_VERTEX]);var normals=Array(arrays[Mesh.ARRAY_NORMAL])
  assert(vertices.any(func(point):return point.y>water.position.y) and vertices.any(func(point):return point.y<water.position.y))
  assert(normals.all(func(normal):return normal.y>0.0),"Both banks render from above")
  var floor_y=-.277 if part=="LowwaterFarMud" else -.75 if bridge else -.25
  var bed=vertices.filter(func(point):return is_equal_approx(point.y,floor_y))
  assert(bed.any(func(point):return absf(point.z-bed[0].z)>.8),"The submerged bank follows an irregular outline")
  if bridge and part=="LowwaterNearMud":
   assert(vertices.all(func(point):return point.z>2.49 or point.y<-.05),"The boardwalk stays clear of the sloping bank")
 assert(arena.has_node("RiverFoam") and arena.get_children().filter(func(node):return str(node.name).begins_with("LowwaterCottage")).size()==4)
 if not bridge:assert(arena.has_node("LowwaterAidShelter/AidLantern/LanternPaper"))
 assert(not arena.has_node("CinderfordMill"))
 arena.free()

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 var index=draft.index_for("lowwater")
 var portable=Draft.new();assert(portable.decode(draft.encode()).is_empty() and portable.playtest_problem(index).is_empty())
 assert(portable.compile().content.chapters[index].field_setting=="lowwater_camp")
 var app=load("res://main.tscn").instantiate()
 app.settings_path="";app.save_path="/private/tmp/poem-lowwater-camp-%d.json"%Time.get_ticks_usec()
 root.add_child(app);await process_frame
 var canon=app.roads_between_campaign()
 var game=Rules.new(canon.content);game.chapter=index;game.start_battle()
 var old=game.save_data("battle").duplicate(true);old.campaign_id=BEFORE;old.layout_signature=BOARD
 old.enemy_waves=old.enemy_waves.filter(func(wave):return wave.unit.name not in ["Levee patrol","Pump-yard raider"])
 assert(game.board_size()==Vector2i(34,22) and game.restore_save(old)=="battle")
 var scenery=app.scenery;scenery.batching_enabled=false
 app.game=game;app.story=canon.story;app.make_map()
 assert(app.lighting_state().top==Color("6b8193"))
 var aid=app.world.get_node("LowwaterAidShelter")
 assert(Vector2(aid.position.x,aid.position.z).distance_to(Vector2(game.objective_position()))<1.3)
 var boat=app.world.get_node("LowwaterRescueSkiff")
 var boat_tile=Vector2i(roundi(boat.position.x),roundi(boat.position.z))
 assert(game.terrain(boat_tile)=="~" and game.terrain(Camp.shore(game,game.objective_position()).bank) not in ["~","#","="])
 var extensions=app.world.get_children().filter(func(node):return str(node.name).begins_with("LowwaterReach"))
 assert(extensions.size()==2 and not app.world.has_node("CinderfordStream") and not app.world.has_node("CinderfordMill"))
 for reach in extensions:
  var row=0 if reach.position.z<0.0 else game.board_size().y-1
  var width=range(game.board_size().x).filter(func(x):return game.terrain(Vector2i(x,row)) in ["~","="]).size()
  var first=reach.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
  var seam=Array(first).filter(func(point):return is_zero_approx(point.z))
  assert(seam.size()==2 and is_equal_approx(absf(seam[1].x-seam[0].x),width),"Map-edge water meets the full channel width")
 test_arena(game,scenery,false);test_arena(game,scenery,true)
 var east=scenery.combat_context(game,{"x":13,"y":3},{"x":13,"y":4})
 assert(east.field_setting=="lowwater_camp" and not east.has("lowwater_landing_x"))
 var painting=Backdrop.location_texture(game.info(),index,"opening")
 assert(painting.resource_path.ends_with("lowwater-landing.webp") and painting.get_size()==Vector2(1672,941))
 app.show_dialogue(canon.story.chapters[index].opening,func():pass)
 await process_frame
 assert(app.ui.find_child("DialogueBackdrop",true,false).artwork==painting)
 var newsletter=draft.index_for("needle")
 var remembered=func():return Draft.Outcomes.lines(canon.story,newsletter,"opening",game.story_seen).any(func(beat):return beat.text.contains("rope burns"))
 assert(not remembered.call())
 var store=game.info().site_scenes.filter(func(site):return site.id=="dry_store")[0]
 var visitor=game.living("player")[0];visitor.x=store.position[0];visitor.y=store.position[1];game.wait_unit(visitor)
 game.complete_site_scene(store)
 assert(remembered.call(),"Collecting the jars adds a scene at the next chapter’s lock")
 var source=Rules.new();source.start_battle()
 var village=Node3D.new();root.add_child(village);scenery.landscape(village,source)
 assert(village.has_node("CinderfordStream") and village.has_node("CinderfordMill") and not village.has_node("LowwaterAidShelter"))
 village.free();await Shutdown.dispose(app)
 print("PASS: Lowwater’s wide reaches, evacuation station, close-up bridge and bank scenes, story painting and supply consequence use the new preset; the campaign draft and old Lowwater battle both reopen")
 quit()
