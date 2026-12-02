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
 assert(game.board_size()==Vector2i(22,15) and game.objective_position()==Vector2i(12,5))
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
 assert(context.kiln_loading_yard)
 var arena=Node3D.new();root.add_child(arena);scenery.battle_landscape(arena,Vector3(35,0,0),context)
 var room=arena.get_node("KilnCourt")
 var kilns=room.find_children("BottleKiln*","Node3D",false,false)
 assert(kilns.size()==4 and not room.has_node("PaintedLongView"))
 assert(room.find_children("ArenaRidge*","MeshInstance3D",false,false).size()==3)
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
 var level_shot=game.forecast(guard,sera)
 assert(level_shot.elevation==0 and elevated.damage==level_shot.damage+Rules.RIDGE_DAMAGE)
 assert(elevated.hit==mini(level_shot.hit+Rules.RIDGE_HIT,100))
 game.trials.flags.high_ground=true
 assert(game.move_unit(sera,Vector2i(15,9)) and game.forecast(sera,guard).counter)
 assert(game.high_ground(game.pos(sera)) and game.forecast(guard,sera).elevation==0)
 var copy=Rules.new(edition.content)
 assert(copy.import_code(game.export_code("battle"))=="battle" and copy.high_ground(Vector2i(15,9)))
 print("PASS: expanded Kiln Court, an independent southern loading route, both three-tile forecasts, raised surface, and saved height advantage")
 quit()
