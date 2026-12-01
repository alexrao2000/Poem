extends SceneTree
const Draft=preload("res://scripts/campaign_draft.gd")
const Rules=preload("res://scripts/rules.gd")
func _initialize():call_deferred("run")
func run():
 var draft=Draft.new();draft.load_roads_between_template()
 var reopened=Draft.new();assert(reopened.decode(draft.encode()).is_empty());assert(reopened.playtest_problem().is_empty(),reopened.playtest_problem())
 var built=reopened.compile()
 var game=Rules.new(built.content);game.chapter=13;game.start_battle()
 var site=game.info().site_scenes.filter(func(scene):return scene.id=="ferry_painter")[0]
 var unit=game.living("player")[0];unit.x=site.position[0];unit.y=site.position[1];game.wait_unit(unit)
 var ordinary=Draft.Outcomes.lines(built.story,15,"opening",game.story_seen)
 assert(ordinary[-1].text.contains("bedroll"))
 assert(game.complete_site_scene(site).has("intercepted"))
 assert(Draft.Outcomes.lines(built.story,15,"opening",game.story_seen)[-1].text.contains("chalk"))
 var earlier=game.save_data("battle").duplicate(true)
 var restored=Rules.new(built.content);assert(restored.restore_save(earlier)=="battle")
 assert(Draft.Outcomes.lines(built.story,15,"opening",restored.story_seen)[-1].text.contains("chalk"))
 game.chapter=18;game.trials.flags.courier=true;game.start_battle()
 var courier=game.living("player")[0];var desk=game.objective_position();courier.x=desk.x;courier.y=desk.y
 assert(game.Courier.take_action(game,courier));courier.acted=false
 var end=game.Courier.destination(game);courier.x=end.x;courier.y=end.y;assert(game.Courier.take_action(game,courier))
 game.finish_chapter()
 assert(game.chapter==19 and Draft.Outcomes.lines(built.story,19,"opening",game.story_seen)[-1].text.contains("bolt"))
 var beat=reopened.data.chapters[15].outcomes[0];beat.chapter="council_roads"
 assert(reopened.battle_readiness(15).title=="Needs edits")
 beat.chapter="lowwater";beat.event="not_a_site"
 assert(reopened.battle_readiness(15).title=="Needs edits")
 print("PASS: actual intercepted reserves and delivered dispatches choose distinct later story scenes, survive resume and chapter advance, and the editor rejects impossible event references")
 quit()
