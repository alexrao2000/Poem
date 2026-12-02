extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Scenery=preload("res://scripts/scenery.gd")
const Tactics=preload("res://scripts/tactics.gd")

func _initialize():call_deferred("run")

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty(),draft.playtest_problem())
 var edition=draft.compile()
 var game=Rules.new(edition.content);game.chapter=draft.index_for("lowwater");game.start_battle()
 assert(game.board_size()==Vector2i(22,16) and game.objective_position()==Vector2i(5,4))
 assert(game.info().objective=="defend" and game.info().turn_limit==6)
 assert(game.enemy_waves.size()==3)
 assert(game.enemy_waves.any(func(wave):return wave.turn==2 and wave.phase=="enemy" and wave.unit.name=="Levee patrol"))
 assert(game.info().phase_scenes.any(func(scene):return scene.id=="lower_levee_patrol" and scene.turn==2))

 assert(Debug.start(game,"lowwater_levee",Rules.DEFAULT_COMBAT_SEED) and game.Flood.imminent(game))
 var old_bridge=Vector2i(8,7)
 for x in range(7,12):assert(game.terrain(Vector2i(x,12))=="=")
 assert(game.terrain(old_bridge)=="=" and Vector2i(10,12) in game.Flood.points(game.info().flood))
 var sable=game.living("player").filter(func(unit):return unit.id=="recruit_sable")[0]
 var roll=game.info().site_scenes.filter(func(scene):return scene.id=="west_bank_roll")[0]
 assert(game.move_unit(sable,Vector2i(5,11)) and game.wait_unit(sable))
 assert(roll in game.pending_site_scenes())
 game.complete_site_scene(roll)
 var copy=Rules.new(edition.content)
 assert(copy.import_code(game.export_code("battle"))=="battle")
 assert(game.site_scene_token(roll) in copy.story_seen)
 var opening=game.Outcomes.lines(edition.story,draft.index_for("needle"),"opening",copy.story_seen)
 assert(opening[-1].text.contains("every name read aloud"))

 var scenery=Scenery.new()
 var oren=game.living("player").filter(func(unit):return unit.id=="oren")[0]
 game.begin_enemy_phase()
 var rider=game.at(Vector2i(13,12))
 assert(rider!=null and rider.name=="Levee patrol")
 assert(game.reachable(rider).has(Vector2i(8,12)),"The levee patrol can cross far enough to threaten Oren")
 var patrol_plan=Tactics.new().plan(game,rider)
 assert(patrol_plan.position.y==12 and patrol_plan.position.x<12)
 assert(scenery.combat_context(game,oren,rider).field_setting=="lowwater_camp")
 game.next_player_turn()
 assert(game.last_surge.tiles.has(Vector2i(10,12)) and game.turn==3)
 print("PASS: wide Lowwater retains the landing and timed defense, adds a playable lower levee front, and carries the watch roll to Needle Weir")
 quit()
