extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Surface=preload("res://scripts/map_surface.gd")
const Scenery=preload("res://scripts/scenery.gd")

func _initialize():call_deferred("run")

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty(),draft.playtest_problem())
 var edition=draft.compile()
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"kiln_ash_yard",Rules.DEFAULT_COMBAT_SEED))
 assert(game.board_size()==Vector2i(36,23) and game.objective_position()==Vector2i(12,5))
 assert(game.info().objective=="boss" and game.valid_save(game.save_data("battle")))
 var level=game.info().duplicate(true)
 for row in range(11):
  level.map[row]=level.map[row].substr(0,8)+"#"+level.map[row].substr(9)
 assert(draft.route_from_deployment(level,game.objective_position()),"The loading lane reaches the granary without the old approaches")
 assert(game.enemy_waves[0].unit.name=="Night watch" and game.enemy_waves[0].turn==4)
 var guard=game.living("enemy").filter(func(enemy):return enemy.name=="Ash-bank watch")[0]
 var sera=game.living("player").filter(func(unit):return unit.id=="sera")[0]
 var original=game.pos(sera)
 var summit=game.pos(guard)
 assert(game.distance(guard,sera)==3 and game.can_attack(guard,sera) and game.can_attack(sera,guard))
 assert(game.high_ground(summit) and not game.high_ground(original))
 assert(Surface.height_at(game,summit)==Surface.RIDGE_HEIGHT and Surface.height_at(game,original)==0.0)
 var scenery=Scenery.new();scenery.batching_enabled=false
 var context=scenery.combat_context(game,sera,guard)
 assert(context.kiln_loading_yard and context.kiln_bank==1)
 var preview=scenery.combat_context(game,{"x":sera.x,"y":sera.y},{"x":guard.x,"y":guard.y})
 assert(preview.kiln_loading_yard and not preview.has("kiln_bank"))
 assert(scenery.combat_context(game,sera,guard,-1).kiln_bank==-1)
 assert(scenery.combat_context(game,guard,sera,-1).kiln_bank==1)
 var arena=Node3D.new();root.add_child(arena);scenery.battle_landscape(arena,Vector3(35,0,0),context)
 var room=arena.get_node("KilnCourt")
 var floor=room.get_node("WorkroomFloor")
 var arrays=floor.mesh.surface_get_arrays(0)
 var vertices=Array(arrays[Mesh.ARRAY_VERTEX])
 assert(Array(arrays[Mesh.ARRAY_NORMAL]).all(func(normal):return normal.y>.9),"The ash bank faces the camera from above.")
 assert(vertices.any(func(p):return p.x>4.0 and p.z>2.0 and is_equal_approx(p.y,Surface.RIDGE_HEIGHT)))
 assert(vertices.all(func(p):return p.y==0.0 or (p.x>0 and absf(p.z)<3.9)))
 assert(scenery.KilnYard.bank_height(context.kiln_bank,4.47)==Surface.RIDGE_HEIGHT)
 assert(scenery.KilnYard.bank_height(context.kiln_bank,-4.47)==0.0)
 var kilns=room.find_children("BottleKiln*","Node3D",false,false)
 assert(kilns.size()==4 and room.has_node("PaintedLongView"))
 var panorama=room.get_node("PaintedLongView")
 assert(panorama.material_override.get_shader_parameter("skyline")==scenery.Workrooms.KILN_SKYLINE)
 assert(panorama.material_override.get_shader_parameter("arena_center")==room.global_position)
 assert(room.find_children("ArenaRidge*","MeshInstance3D",false,false).is_empty())
 for shed in room.find_children("House*","Node3D",false,false):
  assert(Vector2(shed.position.x,shed.position.z).length()+3.0<panorama.mesh.top_radius)
 var shell=kilns[0].get_node("FiredBrickShell").mesh
 assert(kilns.all(func(kiln):return kiln.get_node("FiredBrickShell").mesh==shell and kiln.position.z<-7))
 var points=shell.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
 for i in range(0,points.size(),3):
  var hit=Geometry3D.ray_intersects_triangle(Vector3(0,.38,3),Vector3.FORWARD,points[i],points[i+1],points[i+2])
  assert(hit==null or hit.z<0,"The firebox opens through its front brick course")
 arena.queue_free()
 var elevated=game.forecast(guard,sera)
 assert(elevated.elevation==1 and game.forecast(sera,guard).elevation==-1)
 game.trials.flags.high_ground=false
 assert(scenery.combat_context(game,sera,guard).kiln_bank==0)
 var level_shot=game.forecast(guard,sera)
 assert(level_shot.elevation==0 and elevated.damage==level_shot.damage+Rules.RIDGE_DAMAGE)
 assert(elevated.hit==mini(level_shot.hit+Rules.RIDGE_HIT,100))
 game.trials.flags.high_ground=true
 assert(game.move_unit(sera,Vector2i(15,9)) and game.forecast(sera,guard).counter)
 assert(game.high_ground(game.pos(sera)) and game.forecast(guard,sera).elevation==0)
 assert(scenery.combat_context(game,sera,guard).kiln_bank==0)
 var copy=Rules.new(edition.content)
 assert(copy.import_code(game.export_code("battle"))=="battle" and copy.high_ground(Vector2i(15,9)))
 print("PASS: expanded Kiln Court, an independent southern loading route, both three-tile forecasts, raised surface, and saved height advantage")
 verify_firing_floor(edition,draft)
 quit()

func verify_firing_floor(edition: Dictionary,draft):
 var game=Rules.new(edition.content)
 var valve=Vector2i(26,17)
 var plank=Vector2i(24,17)
 var steam_tile=Vector2i(28,16)
 var receipt=game.Outcomes.token(draft.index_for("bent_mile"),"east_toll_chest")
 for diverted in [true,false]:
  assert(Debug.start(game,"kiln_firing_floor",Rules.DEFAULT_COMBAT_SEED))
  var meret=game.at(Vector2i(23,17))
  var sable=game.at(steam_tile)
  var guard=game.at(Vector2i(29,16))
  var hp=sable.hp
  var guard_hp=guard.hp
  assert(game.Flood.imminent(game) and game.Flood.stop_position(game.info())==valve)
  assert(game.reachable(meret,game.occupied_tiles(),20).get(valve)==3)
  game.story_seen.erase(receipt)
  assert(game.terrain(plank)=="~" and game.reachable(meret,game.occupied_tiles(),20).get(valve)==11)
  game.story_seen.append(receipt)
  assert(plank in game.movement_path(meret,valve))
  if diverted:
   var scene=game.available_site_scenes().filter(func(site):return site.id=="wash_valve")[0]
   assert(game.move_unit(meret,valve) and game.wait_unit(meret))
   game.complete_site_scene(scene)
   assert(not game.Flood.active(game))
  game.begin_enemy_phase()
  assert(game.at(Vector2i(30,20)).name=="East kiln relief")
  game.next_player_turn()
  assert(sable.hp==(hp if diverted else hp-7) and guard.hp==(guard_hp if diverted else guard_hp-7))
  assert(game.last_surge.is_empty()==diverted)
  var loaded=Rules.new(edition.content)
  assert(loaded.import_code(game.export_code("battle"))=="battle")
  var lines=game.Outcomes.lines(edition.story,draft.index_for("quay"),"opening",loaded.story_seen)
  assert(lines.any(func(line):return line.text.contains("wash tender’s apron"))==diverted)
 print("PASS: the three-move shortcut, marked kiln steam, relief, saved valve and Lantern Quay’s opening")
