extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Scenery=preload("res://scripts/scenery.gd")
const Surface=preload("res://scripts/map_surface.gd")

func _initialize():call_deferred("run")

func unit(game,id: String) -> Dictionary:
 return game.units.filter(func(member):return member.id==id)[0]

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty())
 var edition=draft.compile()
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"outer_harbor_coffer",Rules.DEFAULT_COMBAT_SEED))
 assert(game.board_size()==Vector2i(21,15) and game.valid_save(game.save_data("battle")))
 assert(game.living("enemy").size()==8 and game.info().objective=="rout")
 var nell=unit(game,"nell")
 var sera=unit(game,"sera")
 var watch=unit(game,"enemy_7")
 var site=game.Treasure.unopened(game)[0]
 assert(site.id=="outer_pier_coffer" and game.Treasure.held_keys(game,watch)==[site])
 assert(game.distance(sera,watch)==3 and game.can_attack(watch,sera) and not game.can_attack(sera,watch))
 assert(game.movement_path(sera,Vector2i(17,10))==[Vector2i(15,10),Vector2i(16,10),Vector2i(17,10)])
 assert(game.Treasure.can_open(game,nell,site) and "key" in game.Treasure.commands(game,nell,watch))

 var initial=game.save_data("battle").duplicate(true)
 var rng=game.rng.state
 var scenery=Scenery.new();scenery.batching_enabled=false
 var world=Node3D.new();root.add_child(world);scenery.landscape(world,game)
 game.Treasure.fixtures(scenery,world,game,func(tile):return Surface.height_at(game,tile))
 for coordinates in [Vector2i(4,10),Vector2i(8,10),Vector2i(12,10),Vector2i(17,10)]:
  var joint=world.get_node("HarborPier_%d_%d"%[coordinates.x,coordinates.y])
  assert(is_zero_approx(joint.rotation.y))
  assert(joint.find_children("BridgeRail_*","MeshInstance3D",false,false).is_empty())
 var span=world.get_node("HarborPier_11_10")
 var pier=world.get_node("HarborPier_12_8")
 assert(span.find_children("BridgeRail_*","MeshInstance3D",false,false).size()==2)
 assert(is_equal_approx(pier.rotation.y,PI*.5))
 var crane=world.get_node("HarborCargoCrane")
 var base=crane.get_node("HoistFooting")
 var base_bounds=base.global_transform*base.mesh.get_aabb()
 assert(not base_bounds.intersects_segment(Vector3(15,0,8),Vector3(15,2,8)))
 assert(world.get_node("FieldChest_outer_pier_coffer/Lid").rotation.x==0.0)
 var context=scenery.combat_context(game,nell,watch)
 assert(context.landmarks.any(func(item):return item.kind=="crane"))
 var arena=Node3D.new();root.add_child(arena);scenery.battle_landscape(arena,Vector3(35,0,0),context)
 assert(arena.find_child("HarborCargoCrane",true,false)!=null)

 assert(game.Treasure.open_chest(game,nell,site) and nell.acted)
 var reopened=Node3D.new();world.add_child(reopened)
 game.Treasure.fixtures(scenery,reopened,game,func(tile):return Surface.height_at(game,tile))
 assert(reopened.get_node("FieldChest_outer_pier_coffer/Lid").rotation.x < -1.0)
 assert(game.Treasure.bonus_ingots(game)==1 and game.Treasure.held_keys(game,watch).is_empty())
 assert(game.Outcomes.lines(edition.story,5,"closing",game.story_seen)[-1].speaker=="dax")
 var saved=Rules.new(edition.content)
 assert(saved.import_code(game.export_code("battle"))=="battle" and saved.rng.state==rng and saved.Treasure.bonus_ingots(saved)==1)

 assert(game.restore_save(initial)=="battle")
 nell=unit(game,"nell");watch=unit(game,"enemy_7")
 var lyra=unit(game,"lyra")
 assert(game.move_unit(lyra,Vector2i(16,7)))
 assert(not game.Treasure.can_open(game,lyra,site))
 assert(game.Treasure.steal(game,nell,watch,"key") and game.Treasure.open_chest(game,lyra,site))
 assert(game.Treasure.bonus_ingots(game)==1 and game.rng.state==rng)
 assert(game.restore_save(initial)=="battle")
 game.trials.flags.treasure=false
 assert(game.Treasure.unopened(game).is_empty() and game.result()=="")
 world.queue_free();arena.queue_free();await process_frame
 print("PASS: four connected Glass Harbor piers, open junction rails, map and arena crane, actual longbow lane, both coffer routes, story and portable saves")
 quit()
