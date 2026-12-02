extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Scenery=preload("res://scripts/scenery.gd")

func _initialize():call_deferred("run")

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty(),draft.playtest_problem())
 var edition=draft.compile()
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"beacon_charcoal_road",Rules.DEFAULT_COMBAT_SEED))
 assert(game.board_size()==Vector2i(37,25) and game.info().turn_limit==7 and game.info().objective=="survive")
 var tile=Vector2i(16,14)
 var site=game.site_events_at(tile)[0]
 assert(site.id=="charcoal_lamp")
 for entrance in [6,15,-1]:
  var level=game.info().duplicate(true)
  var width=game.board_size().x
  level.map[11]="#".repeat(width)
  if entrance>=0:level.map[11]="#".repeat(entrance)+"p"+"#".repeat(width-1-entrance)
  assert(draft.route_from_deployment(level,tile)==(entrance>=0))
 assert(game.pending_site_scenes().is_empty() and game.enemy_waves.any(func(wave):return wave.unit.name=="Granite signal corps" and wave.turn==6))
 var ivo=game.living("player").filter(func(unit):return unit.id=="ivo")[0]
 var watcher=game.living("enemy").filter(func(unit):return unit.name=="Charcoal path watcher")[0]
 var road_end=game.pos(watcher)
 assert(not game.Fog.known(game,road_end) and watcher not in game.Fog.enemies(game))
 assert(game.wait_unit(ivo) and site in game.pending_site_scenes())
 assert(game.complete_site_scene(site).lit and watcher in game.Fog.enemies(game))
 assert(game.Fog.known(game,Vector2i(21,14)) and not game.Fog.known(game,Vector2i(22,14)))
 var resumed=Rules.new(edition.content)
 assert(resumed.import_code(game.export_code("battle"))=="battle" and resumed.Fog.known(resumed,road_end))
 assert(Draft.Outcomes.lines(edition.story,draft.index_for("witness"),"opening",resumed.story_seen).any(func(line):return "pale stones" in line.text))

 var tem=game.living("player").filter(func(unit):return unit.id=="recruit_tem")[0]
 assert(game.move_unit(tem,Vector2i(17,14)) and game.distance(tem,watcher)==3 and game.can_attack(tem,watcher))
 var scenery=Scenery.new();scenery.batching_enabled=false
 var field=Node3D.new();root.add_child(field);scenery.landscape(field,game)
 var post=field.find_children("ShutterLamp*","Node3D",false,false).filter(func(lamp):return lamp.get_meta("signal_tile")==tile)[0]
 assert(post.get_node("SignalLantern").has_node("SignalGlow"))
 assert(field.has_node("FuelBaskets/Basket/CoalBed"))
 var context=scenery.combat_context(game,tem,watcher)
 assert(context.night_signal.lit and context.night_signal.get("charcoal",false))
 var arena=Node3D.new();root.add_child(arena);scenery.battle_landscape(arena,Vector3.ZERO,context)
 assert(arena.get_node("NightSignalShelter/SignalLantern").has_node("SignalGlow"))
 assert(arena.has_node("NightSignalShelter/FuelBaskets/Basket/CoalBed"))
 field.free();arena.free()
 print("PASS: West Beacon’s larger lower road, independent entrances, fog reveal and three-tile bow forecast, saved lamp and Scribe’s Close testimony")
 verify_ladder(draft,edition)
 quit()

func verify_ladder(draft,edition: Dictionary):
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"beacon_east_ladder",Rules.DEFAULT_COMBAT_SEED))
 var tile=Vector2i(29,13)
 var actor=game.at(tile)
 var lamp=game.site_events_at(tile)[0]
 var enemy=game.at(Vector2i(34,13))
 assert(lamp.id=="ladder_lamp" and not game.Fog.known(game,game.pos(enemy)))
 for entrance in [4,12,21,-1]:
  var level=game.info().duplicate(true)
  for y in level.map.size():
   if y!=entrance:level.map[y]=level.map[y].substr(0,23)+"#"+level.map[y].substr(24)
  assert(draft.route_from_deployment(level,tile)==(entrance>=0))
 assert(game.high_ground(Vector2i(29,4)) and game.high_ground(Vector2i(31,11)))
 var scenery=Scenery.new();scenery.batching_enabled=false
 var field=Node3D.new();root.add_child(field);scenery.landscape(field,game)
 var station=field.get_node("LadderSignalStation")
 assert(station.find_children("LadderRung*","MeshInstance3D",false,false).size()==6)
 assert(not station.get_node("SignalLantern").has_node("SignalGlow"))
 assert(game.wait_unit(actor) and game.complete_site_scene(lamp).lit)
 assert(enemy in game.Fog.enemies(game))
 var tem=game.at(Vector2i(29,12))
 assert(game.move_unit(tem,Vector2i(31,13)) and game.distance(tem,enemy)==3 and game.can_attack(tem,enemy))
 var context=scenery.combat_context(game,tem,enemy)
 assert(context.night_signal.ladder and context.night_signal.lit)
 var arena=Node3D.new();root.add_child(arena);scenery.battle_landscape(arena,Vector3.ZERO,context)
 assert(arena.has_node("LadderSignalStation/SignalLantern/SignalGlow"))
 field.free();arena.free()

 var saved=Rules.new(edition.content)
 assert(saved.import_code(game.export_code("battle"))=="battle" and saved.Fog.known(saved,Vector2i(34,13)))
 saved.begin_enemy_phase()
 assert(saved.at(Vector2i(33,20)).name=="Ladder levy" and saved.result().is_empty())
 var scene=game.Outcomes.lines(edition.story,draft.index_for("witness"),"opening",saved.story_seen)
 assert(scene.any(func(line):return line.text.contains("dented horn")))
 print("PASS: three independent eastern routes, the lookout hidden until the ladder lamp is lit, a three-tile exchange, the Hard levy, and the saved horn testimony")
