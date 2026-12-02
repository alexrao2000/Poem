extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Scenery=preload("res://scripts/scenery.gd")
const Surface=preload("res://scripts/map_surface.gd")
const Tactics=preload("res://scripts/tactics.gd")

func _initialize():call_deferred("run")

func unit(game,id: String) -> Dictionary:
 return game.units.filter(func(member):return member.id==id)[0]

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty())
 var edition=draft.compile()
 var game=Rules.new(edition.content)
 game.start_battle()
 assert(game.board_size()==Vector2i(18,12) and game.info().objective=="rout")
 for y in [4,7,10]:assert(game.terrain(Vector2i(7,y))=="=")
 assert(game.SupplyPosts.sites(game.info()).size()==1 and game.available_site_scenes().is_empty())

 assert(Debug.start(game,"cinderford_orchard",Rules.DEFAULT_COMBAT_SEED))
 var site=game.SupplyPosts.sites(game.info())[0]
 var point=game.SupplyPosts.point(site)
 var ivo=unit(game,"ivo")
 assert(game.turn==4 and ivo.potions==1 and game.SupplyPosts.pending(game,site))
 assert(game.valid_save(game.save_data("battle")))
 var initial=game.save_data("battle").duplicate(true)
 var rng=game.rng.state
 var lower_bridge=Vector2i(7,10)
 var scenery=Scenery.new();scenery.batching_enabled=false
 var world=Node3D.new();root.add_child(world);scenery.landscape(world,game)
 var bridge=world.get_children().filter(func(node):
  return node is Node3D and node.position==Vector3(7,0,10) and node.has_node("BridgePlank"))
 assert(bridge.size()==1 and Surface.height_at(game,lower_bridge)==Surface.BRIDGE_HEIGHT)
 game.SupplyPosts.fixtures(scenery,world,game,func(tile):return Surface.height_at(game,tile))
 var sacks=world.get_node("SupplyPost_orchard_baskets/Sacks")
 assert(sacks.visible)
 assert(game.move_unit(ivo,point) and game.wait_unit(ivo) and game.pending_site_scenes().has(site))
 assert(game.complete_site_scene(site).resupplied=="Ivo" and ivo.potions==2)
 assert(game.SupplyPosts.state(game,site)=="secured" and game.rng.state==rng)
 game.SupplyPosts.refresh(world,game);assert(not sacks.visible)
 var copy=Rules.new(edition.content)
 assert(copy.import_code(game.export_code("battle"))=="battle")
 assert(copy.SupplyPosts.state(copy,site)=="secured" and unit(copy,"ivo").potions==2)
 assert(game.Outcomes.lines(edition.story,0,"closing",game.story_seen)[-1].speaker=="ivo")

 assert(game.restore_save(initial)=="battle")
 game.begin_enemy_phase()
 var raider=unit(game,"enemy_5")
 var planner=Tactics.new()
 var raid=planner.plan(game,raider)
 assert(raid.action=="supply_raid" and raid.position==point)
 planner.apply_plan(game,raider,raid)
 assert(raider.acted and game.SupplyPosts.state(game,site)=="raided" and game.rng.state==rng)
 assert(game.Outcomes.lines(edition.story,0,"closing",game.story_seen)[-1].speaker=="lyra")
 assert(copy.import_code(game.export_code("battle"))=="battle")
 assert(copy.SupplyPosts.state(copy,site)=="raided")
 world.queue_free();await process_frame
 print("PASS: expanded Cinderford, lower bridge surface, actual orchard raid plan, secured tonics, saved supplies and both opening-chapter closing outcomes")
 quit()
