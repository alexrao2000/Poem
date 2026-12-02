extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")

func _initialize():call_deferred("run")

func unit(game,id: String) -> Dictionary:
 return game.units.filter(func(member):return member.id==id)[0]

func crossing_length(game,start: Vector2i,destination: Vector2i,excluded: Array) -> int:
 var distances={start:0}
 var frontier=[start]
 while not frontier.is_empty():
  var tile: Vector2i=frontier.pop_front()
  if tile==destination:return distances[tile]
  for offset in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
   var neighbor=tile+offset
   if neighbor in excluded or distances.has(neighbor) or game.terrain_profile(neighbor).move==0:continue
   distances[neighbor]=distances[tile]+1
   frontier.append(neighbor)
 return -1

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty())
 var edition=draft.compile()
 var game=Rules.new(edition.content);game.chapter=7;game.start_battle()
 assert(game.board_size()==Vector2i(21,15) and game.objective_position()==Vector2i(12,4))
 var low_bridge: Array[Vector2i]=[]
 for x in range(7,13):low_bridge.append(Vector2i(x,10))
 var routes=game.Flood.points(game.info().flood)
 assert(routes.size()==12 and low_bridge.all(func(tile):return tile in routes))
 var fork=Vector2i(5,9)
 var landing=Vector2i(12,8)
 var far=Vector2i(16,12)
 var northern_field=[]
 for y in range(7):
  for x in game.board_size().x:northern_field.append(Vector2i(x,y))
 var direct=crossing_length(game,fork,landing,northern_field)
 var bypass=crossing_length(game,fork,landing,northern_field+low_bridge)
 assert(direct>0 and bypass>direct,"The dry gallery stays connected and takes more movement")
 assert(unit(game,"enemy_8").name=="Cistern watch" and not game.Flood.active(game))

 assert(Debug.start(game,"aqueduct_cistern",Rules.DEFAULT_COMBAT_SEED))
 var initial=game.save_data("battle").duplicate(true)
 assert(game.valid_save(initial) and game.Flood.imminent(game))
 var petra=unit(game,"petra")
 var sera=unit(game,"sera")
 var petra_hp=petra.hp
 var sera_hp=sera.hp
 var rng=game.rng.state
 assert(game.pos(petra) in low_bridge and game.pos(sera) not in routes)
 game.begin_enemy_phase();game.next_player_turn()
 assert(game.last_surge.losses[petra.id]==6 and petra.hp==petra_hp-6 and sera.hp==sera_hp)
 assert(game.turn==4 and game.rng.state==rng)

 assert(game.restore_save(initial)=="battle")
 var bram=unit(game,"bram")
 var control=game.Flood.stop_position(game.info())
 assert(game.move_unit(bram,control) and game.wait_unit(bram))
 assert(game.complete_site_scene(game.pending_site_scenes()[0]).diverted)
 assert(not game.Flood.active(game) and game.rng.state==rng)
 game.begin_enemy_phase();game.next_player_turn()
 assert(game.last_surge.is_empty() and unit(game,"petra").hp==petra_hp)
 sera=unit(game,"sera")
 var path=game.movement_path(sera,far)
 assert(not path.is_empty() and path.all(func(tile):return tile not in routes))
 assert(game.move_unit(sera,far) and game.wait_unit(sera))
 var tally=game.pending_site_scenes()[0]
 assert(tally.id=="cistern_tally")
 game.complete_site_scene(tally)
 assert(game.site_scene_token(tally) in game.story_seen)
 var copy=Rules.new(edition.content)
 assert(copy.import_code(game.export_code("battle"))=="battle" and not copy.Flood.active(copy))
 assert(copy.site_scene_token(tally) in copy.story_seen and copy.rng.state==rng)
 var closing=game.Outcomes.lines(edition.story,7,"closing",copy.story_seen)
 assert("cistern list" in closing[-1].text)
 print("PASS: expanded Old Aqueduct, longer dry bypass, live low-bridge surge, remote cutoff and saved cistern tally")
 quit()
