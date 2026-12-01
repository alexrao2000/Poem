extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Tactics=preload("res://scripts/tactics.gd")
func _initialize():call_deferred("run")
func run():
 var draft=Draft.new();draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty(),draft.playtest_problem())
 var built=draft.compile();var game=Rules.new(built.content)
 for pair in [[20,23,"widows_wick","West Ridge Lamplighters"],[24,25,"roll_call","Witness Plain Carters"]]:
  game.chapter=pair[0];game.start_battle()
  var site=game.available_site_scenes().filter(func(s):return s.id==pair[2])[0]
  var ally=game.living("player")[0];ally.x=site.position[0];ally.y=site.position[1];assert(game.wait_unit(ally))
  game.complete_site_scene(site);assert(game.site_scene_token(site) in game.story_seen)
  game.chapter=pair[1];game.start_battle();game.trials.flags.local_companies=false
  assert(game.local_companies().is_empty())
  game.trials.flags.local_companies=true
  var posts=game.local_companies();assert(posts.size()==1 and posts.values()[0]==pair[3])
  var post=posts.keys()[0];var main=game.objective_position()
  assert(post!=main and post in game.capture_tiles())
  for enemy in game.living("enemy"):
   if game.pos(enemy) in [post,main]:enemy.x=0;enemy.y=0
  assert(game.standard_claim(post)=="local" and game.ally_holds_standard(post) and game.result().is_empty())
  var restored=Rules.new(built.content);assert(restored.restore_save(game.save_data("battle").duplicate(true))=="battle" and restored.local_companies()==posts)
  var candidates=game.living("enemy").filter(func(e):return e.ai=="pursue" and e.weapon!="staff")
  if candidates.is_empty():
   var chase=game.enemy_waves.filter(func(w):return w.unit.ai=="pursue" and w.unit.weapon!="staff")[0]
   game.turn=chase.turn;game.begin_enemy_phase();game.next_player_turn()
   candidates=game.living("enemy").filter(func(e):return e.ai=="pursue" and e.weapon!="staff")
  var raider=candidates[0]
  for off in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
   var point=post+off
   if game.terrain(point) not in ["#","~"] and game.at(point)==null:
    raider.x=point.x;raider.y=point.y;break
  game.begin_enemy_phase();var plan=Tactics.new().plan(game,raider);assert(plan.position==post)
  raider.x=post.x;raider.y=post.y;assert(game.standard_claim(post)=="enemy" and not game.ally_holds_standard(post))
  raider.hp=0;game.next_player_turn()
  ally=game.living("player")[0];ally.x=main.x;ally.y=main.y
  assert(game.standard_claim(main)=="player" and game.result().is_empty())
  game.begin_enemy_phase();game.next_player_turn()
  assert(game.result()=="victory")
 var finale=draft.index_for("council_roads");var original=draft.local_guard_posts(finale)["witness"].tile
 draft.data.chapters[draft.index_for("witness")].level.route_position=[.2,.4]
 assert(draft.local_guard_posts(finale)["witness"].tile!=original)
 var guard=draft.data.chapters[finale].outcomes.filter(func(beat):return beat.has("guard"))[0].guard
 guard.standard="unknown";assert(not draft.route_link_problem(finale).is_empty())
 print("PASS: locals answer two earlier visits, hold secondary standards through a phase, yield to hostile occupation, survive saved turns and follow moved route pins")
 quit()
