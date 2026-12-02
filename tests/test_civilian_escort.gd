extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Tactics=preload("res://scripts/tactics.gd")
func _initialize():call_deferred("run")

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 var copy=Draft.new();assert(copy.decode(draft.encode()).is_empty())
 assert(copy.playtest_problem().is_empty(),copy.playtest_problem())
 var built=copy.compile()
 for index in [15,16,24]:
  var game=Rules.new(built.content);game.chapter=index;game.start_battle()
  assert(game.Civilians.active(game).is_empty())
  game.trials.flags.civilians=true;var site=game.Civilians.active(game)[0];var start=game.Civilians.position(game,site);var goal=game.Civilians.point(site.escort.shelter)
  assert(not game.unread_site_scene(site) and game.complete_site_scene(site).is_empty())
  var friend=game.living("player")[0];var foe=game.living("enemy")[1]
  var initial=game.save_data("battle").duplicate(true)
  friend.x=start.x;friend.y=start.y;foe.x=start.x+1 if index==16 else start.x;foe.y=start.y if index==16 else start.y-1
  game.begin_enemy_phase();var first=game.next_player_turn()[0]
  assert(first.status=="moving" and first.from==start and first.to!=start)
  var checkpoint=game.save_data("battle").duplicate(true);var resumed=Rules.new(built.content)
  assert(resumed.restore_save(checkpoint)=="battle" and resumed.Civilians.position(resumed,site)==first.to)
  var bad=checkpoint.duplicate(true);bad.civilian_tiles[site.id]=[999,999];assert(not resumed.valid_save(bad))
  assert(resumed.Civilians.position(resumed,site)==first.to)
  resumed.civilian_tiles[site.id]=[goal.x+1,goal.y];friend=resumed.living("player")[0];friend.x=goal.x+1;friend.y=goal.y
  resumed.begin_enemy_phase();var last=resumed.next_player_turn()[0];assert(last.status=="safe",str([index,last,goal,resumed.at(goal)]))
  assert(resumed.Civilians.active(resumed).is_empty() and resumed.site_scene_token(site) in resumed.story_seen)
  var later={15:21,16:18,24:25}[index];var kind="opening" if index==24 else "closing"
  var aftermath=Draft.Outcomes.lines(built.story,later,kind,resumed.story_seen)
  assert(aftermath.any(func(line):return {15:"Fit to bake",16:"crescent button",24:"paper boats"}[index] in line.text))
  assert(game.restore_save(initial)=="battle")
  foe=game.living("enemy")[1];foe.x=start.x;foe.y=start.y
  game.begin_enemy_phase();assert(game.next_player_turn()[0].status=="taken")
  assert(game.Civilians.taken(index,site.id) in game.story_seen and game.site_scene_token(site) not in game.story_seen)
  var detention=Draft.Outcomes.lines(built.story,later,kind,game.story_seen)
  assert(detention.any(func(line):return {15:"six pennies",16:"confiscated",24:"in custody"}[index] in line.text))
  game.start_battle();assert(game.Civilians.active(game).size()==1)
 var previous_edition="2b9d955c46adeebbd14c8becf1fc9c5c5421183b864eb49d35727449f2c40010"
 var previous_lane="e7f175a53f3cf78e079aea094c6694e9fcdfeaabaa5b47f9f919be45981267b2"
 var app=load("res://main.tscn").instantiate()
 app.settings_path=""
 root.add_child(app);await process_frame
 var campaign=app.roads_between_campaign().content
 await preload("helpers/game_shutdown.gd").dispose(app)
 var legacy=campaign.duplicate(true)
 var revision=legacy.battle_revisions[previous_lane]
 legacy.chapters[15]=legacy.chapters[15].merged(revision.fields,true)
 var old_battle=Rules.new(legacy)
 old_battle.chapter=15;old_battle.trials.flags.tactical_rewind=true;old_battle.start_battle()
 old_battle.wait_unit(old_battle.units[0])
 var former=old_battle.save_data("battle").duplicate(true)
 for entry in [former,former.rewind.opening]:
  entry.campaign_id=previous_edition;entry.layout_signature=previous_lane
 former.trials.checkpoint.campaign_id=previous_edition
 var crossing=Rules.new(campaign)
 assert(crossing.restore_save(former)=="battle" and crossing.units[0].acted)
 assert(crossing.valid_save(crossing.save_data("battle")) and crossing.rewind.use(crossing))
 var intercept=Rules.new(built.content);intercept.chapter=16;intercept.trials.flags.civilians=true;intercept.start_battle()
 var site_to_guard=intercept.Civilians.active(intercept)[0]
 var goal=intercept.Civilians.point(site_to_guard.escort.shelter)
 var mover=intercept.living("enemy")[1];mover.ai="pursue";mover.x=8;mover.y=3
 var ally=intercept.living("player")[0];ally.x=0;ally.y=10
 intercept.units=[mover,ally];intercept.phase="enemy";mover.acted=false
 var planned=Tactics.new().plan(intercept,mover)
 assert(planned.action=="wait" and planned.position==intercept.Civilians.position(intercept,site_to_guard))
 mover.x=goal.x;mover.y=goal.y
 assert(intercept.Civilians.next_tile(intercept,site_to_guard)==intercept.Civilians.position(intercept,site_to_guard))
 intercept.trials.flags.civilians=false;assert(intercept.Civilians.advance(intercept).is_empty())
 var site=copy.data.chapters[16].level.site_scenes.filter(func(entry):return entry.has("escort"))[0]
 site.escort.shelter=[0,0];site.position=[0,0]
 assert(not copy.battle_problem(copy.data.chapters[16].level).is_empty())
 print("PASS: three civilian roads, guarded movement, camp and battle persistence, shelter and detention, distinct later testimony, editor validation and reset")
 quit()
