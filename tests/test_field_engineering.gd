extends SceneTree
const Draft=preload("res://scripts/campaign_draft.gd")
const Rules=preload("res://scripts/rules.gd")
func _initialize():call_deferred("run")
func run():
 var draft=Draft.new();draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty(),draft.playtest_problem())
 var built=draft.compile()
 for stage in [14,16]:
  var game=Rules.new(built.content);game.chapter=stage;game.start_battle()
  var site=game.info().site_scenes.filter(func(scene):return scene.has("opens_tile"))[0]
  var latch=Vector2i(site.position[0],site.position[1]);var gate=Vector2i(site.opens_tile[0],site.opens_tile[1])
  var member=game.living("player")[0]
  member.x=latch.x;member.y=latch.y
  assert(game.terrain(gate) in ["#","~"] and not game.unread_site_scene(site))
  game.trials.flags.engineering=true
  assert(game.unread_site_scene(site) and game.complete_site_scene(site).is_empty())
  assert(game.wait_unit(member) and game.complete_site_scene(site).opened==site.opens_tile)
  assert(game.terrain(gate)==("=" if stage==14 else "p"))
  var saved=game.save_data("battle")
  var resumed=Rules.new(built.content)
  assert(resumed.restore_save(saved)=="battle" and resumed.terrain(gate)==game.terrain(gate))
  resumed.trials.flags.engineering=false
  assert(resumed.terrain_profile(gate).move==1)
  resumed.start_battle();assert(resumed.terrain(gate) in ["#","~"])
  var broken=draft.data.chapters[stage].level.duplicate(true)
  broken.site_scenes.filter(func(scene):return scene.has("opens_tile"))[0].opens_tile=site.position
  assert(draft.battle_problem(broken).contains("wall or water"))
 print("PASS: both authored winches change real terrain after an action, persist through saves and toggles, and reset on deployment")
 quit()
