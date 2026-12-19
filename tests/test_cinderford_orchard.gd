extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Commanders=preload("res://scripts/commanders.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Settings=preload("res://scripts/campaign_settings.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Scenery=preload("res://scripts/scenery.gd")
const Ground=preload("res://scripts/map_ground.gd")
const Surface=preload("res://scripts/map_surface.gd")
const Tactics=preload("res://scripts/tactics.gd")

func _initialize():call_deferred("run")

func unit(game,id: String) -> Dictionary:
 return game.units.filter(func(member):return member.id==id)[0]

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty())
 var edition=draft.compile()
 check_personal_encounters(Rules.new())
 check_personal_encounters(Rules.new(edition.content))
 var game=Rules.new(edition.content)
 game.start_battle()
 assert(game.board_size()==Vector2i(30,20) and game.info().objective=="rout")
 for y in [4,7,10,14]:assert(game.terrain(Vector2i(7,y))=="=")
 assert(game.SupplyPosts.sites(game.info()).size()==1)
 assert(game.available_site_scenes().map(func(site):return site.id)==["ferry_slate"])
 assert(game.enemy_waves.is_empty() and unit(game,"enemy_6").name=="Ropewalk bow")
 var unread_opening=game.Outcomes.lines(edition.story,1,"opening",game.story_seen)
 assert(Debug.start(game,"cinderford_ferry",Rules.DEFAULT_COMBAT_SEED))
 var ferry=game.available_site_scenes()[0]
 var lyra=unit(game,"lyra")
 var warden=unit(game,"ivo")
 var ferry_tile=Vector2i(ferry.position[0],ferry.position[1])
 assert(game.terrain(Vector2i(20,15))=="~" and Surface.height_at(game,Vector2i(7,14))==Surface.BRIDGE_HEIGHT)
 assert(game.move_unit(warden,Vector2i(10,14)) and game.wait_unit(warden))
 assert(game.move_unit(lyra,ferry_tile) and game.wait_unit(lyra))
 assert(ferry in game.pending_site_scenes())
 game.complete_site_scene(ferry)
 assert(ferry not in game.available_site_scenes())
 var opening=game.Outcomes.lines(edition.story,1,"opening",game.story_seen)
 assert(opening.size()==unread_opening.size()+1 and opening[-1].speaker=="mara")
 var copy=Rules.new(edition.content)
 assert(copy.import_code(game.export_code("battle"))=="battle" and game.story_seen==copy.story_seen)
 assert(game.enemy_waves.size()==1 and game.enemy_waves[0].unit.name=="Ferry levy")
 game.begin_enemy_phase()
 assert(game.enemy_waves.is_empty() and game.pos(unit(game,"enemy_7"))==Vector2i(21,11))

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
 var cut=world.get_node("CinderfordStream/FerryCut")
 assert(cut.to_global(Vector3(7,0,0)).is_equal_approx(Vector3(29.5,0,15)))
 assert(cut.has_node("StreamReach") and cut.has_node("StreamBank"))
 var bridge=world.get_children().filter(func(node):
  return node is Node3D and node.position==Vector3(7,0,10) and node.has_node("BridgePlank"))
 assert(bridge.size()==1 and Surface.height_at(game,lower_bridge)==Surface.BRIDGE_HEIGHT)
 var rails=bridge[0].find_children("CinderfordHandrail*","MeshInstance3D",false,false)
 var posts=bridge[0].find_children("CinderfordRailPost*","MeshInstance3D",false,false)
 assert(rails.size()==2 and posts.size()==4 and bridge[0].find_children("CinderfordRailPin*","MeshInstance3D",false,false).size()==8)
 assert(rails.all(func(rail):return is_equal_approx(absf(rail.position.z),.43) and rail.position.y>Surface.BRIDGE_HEIGHT))
 assert(posts.all(func(post):return post.mesh==Scenery.CinderfordStream.timber_post()))
 check_valley_backdrop(scenery,world,game)
 assert(game.save_data("battle")==initial and game.rng.state==rng)
 game.SupplyPosts.fixtures(scenery,world,game,func(tile):return Surface.height_at(game,tile))
 var sacks=world.get_node("SupplyPost_orchard_baskets/Sacks")
 assert(sacks.visible)
 assert(game.move_unit(ivo,point) and game.wait_unit(ivo) and game.pending_site_scenes().has(site))
 assert(game.complete_site_scene(site).resupplied=="Ivo" and ivo.potions==2)
 assert(game.SupplyPosts.state(game,site)=="secured" and game.rng.state==rng)
 game.SupplyPosts.refresh(world,game);assert(not sacks.visible)
 assert(copy.import_code(game.export_code("battle"))=="battle")
 assert(copy.SupplyPosts.state(copy,site)=="secured" and unit(copy,"ivo").potions==2)
 assert(game.Outcomes.lines(edition.story,0,"closing",game.story_seen)[-1].speaker=="ivo")
 verify_greywood(copy,edition,true)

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
 verify_greywood(copy,edition,false)
 world.queue_free();await process_frame
 print("PASS: Cinderford's four crossings, ferry visit, linked Reed opening, scheduled Hard rider, orchard raid plan, saved supplies and both orchard outcomes")
 check_ropewalk(edition)
 verify_mill_dispatch(edition)
 quit()

func verify_mill_dispatch(edition: Dictionary):
 var standard=Rules.new(edition.content)
 Draft.prepare_playtest(standard,Settings.release_preset(false,false),0,309,0)
 standard.trials.release_rules=true;standard.start_battle()
 assert(standard.living("enemy").size()==7 and standard.enemy_waves.is_empty())
 assert(not standard.available_site_scenes().any(func(scene):return scene.id=="mill_dispatch"))
 var hard=Rules.new(edition.content)
 Draft.prepare_playtest(hard,Settings.release_preset(true,true),0,309,0)
 hard.trials.release_rules=true;hard.start_battle()
 assert(hard.living("enemy").size()==8 and hard.enemy_waves.size()==1)
 assert(hard.info().hard_brief.contains("three-tile reach"))
 var watch=unit(hard,"enemy_8")
 assert(watch.name=="Mill bridge watch" and hard.item_for(watch).id=="longbow")
 assert(hard.pos(watch)==Vector2i(10,7) and hard.in_weapon_range(watch,3) and not hard.in_weapon_range(watch,1))
 for fighter in standard.living("enemy"):
  var rival=unit(hard,fighter.id)
  assert(rival.max_hp==fighter.max_hp and rival.pow==fighter.pow and rival.defense==fighter.defense)
 var crossing=unit(hard,"oren");crossing.x=7;crossing.y=7
 var planner=Tactics.new()
 assert(planner.threatened_tiles(hard,watch).has(hard.pos(crossing)))
 assert(not planner.threatened_tiles(hard,watch).has(Vector2i(9,7)))
 hard.begin_enemy_phase()
 var guard_order=planner.plan(hard,watch)
 assert(guard_order.action=="attack" and guard_order.target==crossing.id and guard_order.position==Vector2i(10,7))
 var exercise=Rules.new(edition.content)
 assert(Debug.start(exercise,"cinderford_mill_dispatch",Rules.DEFAULT_COMBAT_SEED))
 var lyra=unit(exercise,"lyra");var sera=unit(exercise,"sera");var oren=unit(exercise,"oren")
 watch=unit(exercise,"enemy_8")
 assert(not exercise.forecast(lyra,watch).counter and exercise.forecast(sera,watch).counter)
 var exchange=exercise.combat(lyra,watch)
 assert(exchange[0].hit and watch.hp==0)
 var post=exercise.available_site_scenes().filter(func(scene):return scene.id=="mill_dispatch")[0]
 assert(exercise.move_unit(oren,Vector2i(10,7)) and exercise.wait_unit(oren))
 assert(exercise.complete_site_scene(post).intercepted=="Ferry levy" and exercise.enemy_waves.is_empty())
 var restored=Rules.new(edition.content)
 assert(restored.import_code(exercise.export_code("battle"))=="battle")
 assert(restored.enemy_waves.is_empty() and restored.site_scene_seen(post))
 exercise.begin_enemy_phase()
 assert(not exercise.living("enemy").any(func(enemy):return enemy.name=="Ferry levy"))
 assert(restored.rewind.use(restored))
 assert(not restored.site_scene_seen(post) and unit(restored,"enemy_8").hp==7 and restored.enemy_waves.size()==1)
 restored.begin_enemy_phase()
 assert(restored.enemy_waves.is_empty() and restored.pos(unit(restored,"enemy_7"))==Vector2i(21,11))
 print("PASS: Standard and Hard release deployments, the three-tile mill watch, the adjacent counter opening, saved levy interception and Phase Recall to the live reserve")

func check_personal_encounters(game):
 game.start_battle()
 var oren=unit(game,"oren")
 var sera=unit(game,"sera")
 var captain=unit(game,"enemy_0")
 var rng_before=game.rng.state
 assert(Commanders.take_exchange(game,"commander",oren,unit(game,"enemy_1")).is_empty())
 assert(game.story_seen.is_empty())
 var bridge=Commanders.take_exchange(game,"commander",oren,captain).lines
 assert(bridge.map(func(entry):return entry.unit.id)==["oren","enemy_0"])
 assert(bridge[0].line.contains("last plank") and bridge[0].expression=="resolute")
 assert(bridge[1].line.contains("search every wagon"))
 assert(game.restore_save(game.save_data("battle"))=="battle")
 assert(Commanders.take_exchange(game,"commander",oren,captain).is_empty())
 var ferry=Commanders.take_exchange(game,"commander",captain,sera).lines
 assert(ferry.map(func(entry):return entry.unit.id)==["sera","enemy_0"])
 assert(ferry[0].line.contains("ferry track") and ferry[0].expression=="concerned")
 assert(ferry[1].line.contains("ferry exists"))
 assert(Commanders.take_exchange(game,"commander",unit(game,"lyra"),captain).is_empty())
 assert(game.story_seen==["exchange_0_commander_oren","exchange_0_commander_sera"])
 assert(game.rng.state==rng_before)
 print("PASS: Cinderford commander exchanges in both attack directions and across a save")

func check_valley_backdrop(scenery,world: Node3D,game):
 assert(not world.has_node("CinderfordRiverValley"))
 var attacker={"x":8,"y":4}
 for x in [7,9]:
  var context=scenery.combat_context(game,attacker,{"x":x,"y":4})
  assert(context.cinderford_valley and context.lighting.sun==Scenery.CinderfordStream.VALLEY_LIGHT.sun)
  var arena=Node3D.new();root.add_child(arena)
  scenery.battle_landscape(arena,Vector3(35,0,0),context)
  var backdrop=arena.get_node("CinderfordRiverValley") as MeshInstance3D
  assert(backdrop.material_override.get_shader_parameter("skyline").get_width()==1774)
  assert(backdrop.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
  assert(arena.has_node("CinderfordMill/MillRotor") and arena.has_node("CinderfordMarketStall"))
  assert(arena.has_node("CinderfordBridgeWater")==(x==7) and not arena.has_node("ArenaRidge0"))
  if x==7:
   var channel=arena.get_node("CinderfordBridgeWater")
   var water_width=channel.mesh.size.x
   assert(channel.position.y<-.15 and is_equal_approx(water_width,Scenery.CinderfordStream.BRIDGE_HALF_CHANNEL*2))
   assert(channel.material_override.get_shader_parameter("bank_edges")==Vector4(1,1,0,0))
   var rail=arena.get_node("CinderfordHandrail")
   var rail_bounds=rail.transform*rail.mesh.get_aabb()
   assert(is_equal_approx(rail_bounds.size.x,20.5) and is_equal_approx(rail.position.z,-2.42))
   var posts=arena.find_children("CinderfordRailPost*","MeshInstance3D",false,false)
   assert(posts.size()==11 and arena.find_children("CinderfordRailPin*","MeshInstance3D",false,false).size()==22)
   for post in posts:
    var bounds=post.transform*post.mesh.get_aabb()
    assert(post.mesh==Scenery.CinderfordStream.timber_post() and bounds.intersects(rail_bounds))
    assert(bounds.position.y<0 and bounds.end.z<-2.3,"The posts are seated in the deck outside the lane")
   for deck in arena.find_children("ArenaDeck*","MeshInstance3D",false,false):
    assert(is_zero_approx((deck.transform*deck.mesh.get_aabb()).end.y))
   for site in arena.get_children().filter(func(node):return str(node.name).begins_with("ArenaLandmark") or str(node.name).begins_with("ArenaTree") or node.name in ["CinderfordMill","CinderfordMarketStall"]):
    assert(absf(site.position.x-35.0)>water_width*.5)
  arena.free()
 var meadow={ "x":8,"y":5 }
 var other_bank={ "x":11,"y":5 }
 for side in [-1.0,1.0]:
  var context=scenery.combat_context(game,meadow,other_bank,side)
  var control: Image=context.cinderford_ground
  assert(control.get_pixelv(Ground.NEIGHBORHOOD_RADIUS)==Ground.WEIGHTS[0])
  var roadside=Ground.NEIGHBORHOOD_RADIUS+Vector2i(0,roundi(-3.0*side))
  assert(control.get_pixelv(roadside)==Ground.WEIGHTS[1])
  var arena=Node3D.new();root.add_child(arena);arena.position=Vector3(10,0,8)
  scenery.battle_landscape(arena,Vector3(35,0,0),context)
  var paint=arena.get_node("ArenaGround").material_override
  var weights: ImageTexture=paint.get_shader_parameter("surface_weights")
  assert(weights.get_image().get_pixelv(roadside)==Ground.WEIGHTS[1])
  var can_land: Callable=arena.get_meta("arena_soft_ground")
  assert(can_land.call(Vector3(45,0,8)) and not can_land.call(Vector3(45,0,8-3*side)))
  for node in arena.get_children():node.free()
  scenery.battle_landscape(arena,Vector3(35,0,0),{"environment":"village","terrain":"."})
  assert(not arena.has_meta("arena_soft_ground"))
  arena.free()
 var generic=Node3D.new();root.add_child(generic)
 scenery.battle_landscape(generic,Vector3.ZERO,{"environment":"village"})
 assert(generic.has_node("ArenaRidge0") and not generic.has_node("CinderfordRiverValley"))
 generic.free()
 print("PASS: Cinderford’s painted valley, working mill, market, intact river deck and projected roads follow the tactical view")

func verify_greywood(game,edition: Dictionary,medicine_delivered: bool):
 for chapter in [1,2]:
  for enemy in game.living("enemy"):enemy.hp=0
  assert(game.finish_chapter() and game.chapter==chapter)
  game.start_battle()
 game.trials.flags.fog=true
 var lamp=game.info().site_scenes.filter(func(site):return site.id=="greywood_plank_lamp")[0]
 var watch=Vector2i(27,8)
 var crossing=Vector2i(25,12)
 assert(game.Fog.signal_lit(game,lamp)==medicine_delivered)
 assert(game.Fog.known(game,watch)==medicine_delivered)
 for tile in [crossing,crossing+Vector2i.RIGHT]:
  assert(game.terrain(tile)==("=" if medicine_delivered else "~"))
 var oren=unit(game,"oren");oren.x=24;oren.y=12
 var bank=Vector2i(27,12)
 assert(game.reachable(oren,game.occupied_tiles(),3).has(bank)==medicine_delivered)
 var opening=game.Outcomes.lines(edition.story,2,"opening",game.story_seen)
 assert(opening.any(func(line):return line.text.contains("Cinderford medicine baskets"))==medicine_delivered)
 var resumed=Rules.new(edition.content)
 assert(resumed.import_code(game.export_code("battle"))=="battle")
 assert(resumed.Fog.known(resumed,watch)==medicine_delivered)
 if not medicine_delivered:
  oren.x=bank.x;oren.y=bank.y
  assert(game.wait_unit(oren) and game.complete_site_scene(lamp).lit)
  assert(game.Fog.known(game,watch) and game.terrain(crossing)=="~")

func check_ropewalk(edition: Dictionary):
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"cinderford_ropewalk",5013))
 var old_road=Vector2i(23,15)
 var planks=Vector2i(24,15)
 var slip=Vector2i(24,16)
 var pell=game.Civilians.active(game)[0]
 var lyra=unit(game,"lyra");var oren=unit(game,"oren")
 var starting=game.save_data("battle").duplicate(true)
 assert(game.terrain(old_road)=="~" and game.terrain(planks)=="=")
 assert(game.Civilians.destination(game,pell)==Vector2i(24,14))
 assert(game.move_unit(oren,slip) and pell in game.Civilians.guide_orders(game,lyra))
 assert(game.Civilians.guide(game,lyra,pell) and lyra.acted)
 assert(game.Civilians.destination(game,pell)==slip)
 var path=[]
 for tick in 3:
  game.begin_enemy_phase()
  var report=game.next_player_turn()[0]
  path.append(report.to)
 assert(path==[Vector2i(24,14),planks,slip])
 var saved=game.export_code("battle")
 var copy=Rules.new(edition.content)
 assert(copy.import_code(saved)=="battle")
 var mark=game.Outcomes.token(0,"@refuge_pell_ropewalk")
 assert(mark in copy.story_seen and copy.Civilians.active(copy).is_empty())
 assert(game.Outcomes.lines(edition.story,0,"closing",copy.story_seen).any(func(line):return "coil" in line.text))
 var reed=edition.content.chapters[1]
 assert(game.forward_approach(reed,copy.story_seen).name=="Ropewright’s lane")
 for enemy in copy.living("enemy"):enemy.hp=0
 assert(copy.finish_chapter() and copy.chapter==1)
 copy.forward_deployment=true
 copy.start_battle()
 assert(copy.deployment_tiles().slice(4).map(copy.Winch.point)==[Vector2i(3,10),Vector2i(4,10)])
 assert(copy.deployment_tiles().slice(0,4)==reed.deployment_positions.slice(0,4))
 assert(copy.forward_approach(reed,starting.story_seen).is_empty())
 assert(game.restore_save(starting)=="battle")
 game.begin_enemy_phase()
 assert(game.next_player_turn()[0].status=="safe")
 assert(game.site_scene_token(pell) in game.story_seen and mark not in game.story_seen)
 assert(game.forward_approach(reed,game.story_seen).is_empty())
 print("PASS: Pell’s two shelters, old ferry cut and new crossing, guide action, escort transfer, and the two optional Reed Crossing starts")
