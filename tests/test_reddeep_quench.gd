extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")

func _initialize():call_deferred("run")

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty(),draft.playtest_problem())
 var edition=draft.compile()
 var game=Rules.new(edition.content);game.chapter=9;game.start_battle()
 assert(game.board_size()==Vector2i(22,16) and game.info().objective=="rout")
 for x in [12,13]:
  assert(game.terrain(Vector2i(x,10))=="~" and game.terrain(Vector2i(x,11))=="=" and game.terrain(Vector2i(x,12))=="~")
 assert(game.Civilians.active(game).is_empty())
 var wave=game.enemy_waves[0]
 assert(wave.turn==4 and wave.phase=="enemy" and wave.unit.name=="Shift bailiff")

 assert(Debug.start(game,"reddeep_quench",Rules.DEFAULT_COMBAT_SEED))
 var initial=game.save_data("battle").duplicate(true)
 assert(game.valid_save(initial) and game.turn==4)
 var site=game.Civilians.active(game)[0]
 var shelter=game.Civilians.point(site.escort.shelter)
 var workers=game.Civilians.position(game,site)
 var bram=game.living("player").filter(func(unit):return unit.id=="bram")[0]
 var cover=Vector2i(16,12)
 var rng=game.rng.state
 assert(not game.Civilians.near(game,"player",workers))
 assert(game.movement_path(bram,cover).size()==3)
 assert(game.move_unit(bram,cover) and game.wait_unit(bram))
 game.begin_enemy_phase()
 var guard=game.at(Vector2i(17,13))
 assert(guard!=null and guard.name=="Shift bailiff")
 assert(game.Civilians.near(game,"enemy",workers) and game.Civilians.near(game,"player",workers))
 var first=game.next_player_turn()[0]
 assert(first.status=="moving" and first.to==cover)
 for turn in range(5,8):
  game.begin_enemy_phase()
  var next=game.next_player_turn()[0]
  if turn==7:assert(next.status=="safe" and next.to==shelter)
 assert(game.Civilians.active(game).is_empty() and game.site_scene_token(site) in game.story_seen)
 assert(game.rng.state==rng)
 var copy=Rules.new(edition.content)
 assert(copy.import_code(game.export_code("battle"))=="battle")
 assert(game.site_scene_token(site) in copy.story_seen)
 assert("lay the service planks" in game.Outcomes.lines(edition.story,10,"opening",copy.story_seen)[-2].text)
 copy.chapter=10;copy.start_battle()
 assert(copy.terrain(Vector2i(8,12))=="=")

 assert(game.restore_save(initial)=="battle")
 game.begin_enemy_phase()
 var detained=game.next_player_turn()[0]
 assert(detained.status=="taken" and detained.from==workers)
 assert("detained shift" in game.Outcomes.lines(edition.story,9,"closing",game.story_seen)[-1].text)
 assert(game.Outcomes.lines(edition.story,10,"opening",game.story_seen).all(func(line):return "lay the service planks" not in line.text))
 assert(copy.import_code(game.export_code("battle"))=="battle" and game.Civilians.taken(9,site.id) in copy.story_seen)
 print("PASS: expanded Reddeep with a working quench catwalk, turn-four bailiff, both protected and detained workers, and a saved consequence at the palace")
 quit()
