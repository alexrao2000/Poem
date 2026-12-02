extends SceneTree
const Draft=preload("res://scripts/campaign_draft.gd")
const Rules=preload("res://scripts/rules.gd")
const Scenery=preload("res://scripts/scenery.gd")
const Backdrop=preload("res://scripts/dialogue_backdrop.gd")
const Survivors=preload("res://scripts/story_survivors.gd")

func _initialize():call_deferred("run")

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 var copy=Draft.new();assert(copy.decode(draft.encode()).is_empty())
 var built=copy.compile();var scenery=Scenery.new();scenery.batching_enabled=false
 assert(copy.playtest_problem(16).is_empty())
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
  assert(room.get_node("PaintedLongView").material_override.get_shader_parameter("painting")==Backdrop.location_texture(game.info(),index,"opening"))
  if archive:assert(room.has_node("PrintingPress") and room.has_node("FloodedAisle"))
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
 print("PASS: both authored rooms use the dialogue paintings, the granary shutter shortens the lane to the delivery book, and cutoff, saved decisions and survivor dialogue resolve")
 quit()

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
 assert(branches.any(func(line):return "delivery book under his coat" in line.text))
 assert(Survivors.resolve(branches,["recruit_meret"]).any(func(line):return "whichever captain puts in" in line.text))
 assert(not Draft.Outcomes.lines(built.story,17,"opening",pending.story_seen).any(func(line):return "delivery book under his coat" in line.text))
 assert(resumed.restore_save(pending)=="battle")
 resumed.turn=4;resumed.begin_enemy_phase()
 assert(resumed.living("enemy").any(func(unit):return unit.name=="Night watch"))
 assert(resumed.site_events_at(desk).is_empty() and resumed.complete_site_scene(site).is_empty())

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
