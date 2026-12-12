extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Tactics=preload("res://scripts/tactics.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const BEFORE_ARCHIVE_LETTER="0238e97dc990a36e8d172d6470f6ec720c1d1eefcc039ea95b26581a09e24348"
const BEFORE_COUNCIL_LETTER="87c81302e98f8e942d2a1f21f5260f45733a42bf0b55066c75103b6b982e335a"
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
  var before_preview=game.save_data("battle").duplicate(true)
  var preview=game.Civilians.step_preview(game,site)
  assert(preview.size()==2 and preview[0]==start)
  assert(game.save_data("battle")==before_preview)
  game.begin_enemy_phase();var first=game.next_player_turn()[0]
  assert(first.status=="moving" and first.from==start and first.to==preview[1])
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
  if index==24:
   check_archive_letter(built.story,resumed.story_seen,"LEAVE THE CELLARS BY THE NORTH STAIR")
   check_council_letter(built.story,resumed.story_seen,"Draw in the gate you use")
  assert(game.restore_save(initial)=="battle")
  foe=game.living("enemy")[1];foe.x=start.x;foe.y=start.y
  assert(game.Civilians.step_preview(game,site).is_empty())
  game.begin_enemy_phase();assert(game.next_player_turn()[0].status==("held" if site.escort.has("holding") else "taken"))
  assert(game.Civilians.taken(index,site.id) in game.story_seen and game.site_scene_token(site) not in game.story_seen)
  var detention=Draft.Outcomes.lines(built.story,later,kind,game.story_seen)
  assert(detention.any(func(line):return {15:"six pennies",16:"confiscated",24:"in custody"}[index] in line.text))
  if index==24:
   check_archive_letter(built.story,game.story_seen,"His name is Kes.")
   check_council_letter(built.story,game.story_seen,"The first order under the signed charter")
   assert(not detention.any(func(line):return "the signed charter" in line.text))
  game.start_battle();assert(game.Civilians.active(game).size()==1)
 var previous_edition="2b9d955c46adeebbd14c8becf1fc9c5c5421183b864eb49d35727449f2c40010"
 var previous_lane="e7f175a53f3cf78e079aea094c6694e9fcdfeaabaa5b47f9f919be45981267b2"
 var app=load("res://main.tscn").instantiate()
 app.settings_path=""
 root.add_child(app);await process_frame
 var campaign=app.roads_between_campaign().content
 await preload("helpers/game_shutdown.gd").dispose(app)
 check_refuge(built,campaign)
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

func check_refuge(built: Dictionary,campaign: Dictionary):
 var game=Rules.new(campaign)
 assert(Debug.start(game,"archive_lamp_refuge",84131))
 var scene=game.Civilians.active(game)[0]
 var guide=Vector2i(5,3);var start=Vector2i(6,3);var refuge=Vector2i(6,4);var bindery=Vector2i(2,8)
 var sable=game.at(guide)
 assert(sable.id=="recruit_sable" and scene.id=="kes" and game.Civilians.position(game,scene)==start)
 assert(game.Civilians.destination(game,scene)==bindery and scene in game.Civilians.guide_orders(game,sable))
 assert(game.Civilians.guide_orders(game,game.at(Vector2i(2,1))).is_empty())
 var before=game.save_data("battle").duplicate(true)
 for edition in ["67178f25a67406dfb4df8d93cd3ecf9770eb13941039d7d91470d78d0fd8606f",BEFORE_ARCHIVE_LETTER,BEFORE_COUNCIL_LETTER]:
  var legacy=before.duplicate(true)
  for entry in [legacy,legacy.rewind.opening]:entry.campaign_id=edition
  assert(game.restore_save(legacy)=="battle" and game.Civilians.destination(game,scene)==bindery)
 sable=game.at(guide)
 assert(game.Civilians.guide(game,sable,scene) and sable.acted and game.Civilians.guide_orders(game,sable).is_empty())
 assert(game.Civilians.destination(game,scene)==refuge and game.Civilians.position(game,scene)==start)
 assert(game.import_code(game.export_code("battle"))=="battle" and game.Civilians.destination(game,scene)==refuge)
 assert(game.rewind.use(game) and game.Civilians.destination(game,scene)==bindery and not game.at(guide).acted)
 assert(game.Civilians.guide(game,game.at(guide),scene))
 assert(game.Fog.active(game) and game.Fog.known(game,refuge))
 assert(game.Civilians.step_preview(game,scene)==[start,refuge])
 var sight=game.Fog.sight(game)
 sight.erase(refuge)
 assert(game.Civilians.next_tile(game,scene,sight)==start)
 game.begin_enemy_phase()
 var reached=game.next_player_turn()[0]
 var mark=game.Outcomes.token(24,"@refuge_kes");var order=game.Civilians.guided(24,"kes")
 assert(reached.status=="safe" and reached.to==refuge and reached.notice=="Kes reached the lamp room.")
 assert(game.Civilians.active(game).is_empty() and mark in game.story_seen and game.site_scene_token(scene) not in game.story_seen)
 assert(Rules.forward_approach(campaign.chapters[25],game.story_seen).is_empty())
 var lines=Draft.Outcomes.lines(built.story,25,"opening",game.story_seen)
 assert(lines.any(func(line):return "first address comes away intact" in line.text))
 check_archive_letter(built.story,game.story_seen,"LEAVE BY THE LAMP ROOM")
 check_council_letter(built.story,game.story_seen,"Print a copy for the lamp room")
 check_council_letter(built.story,[],"")
 var contradictory=game.save_data("battle").duplicate(true)
 contradictory.story_seen.append(game.site_scene_token(scene))
 assert(not game.valid_save(contradictory))
 contradictory.story_seen.erase(game.site_scene_token(scene));contradictory.story_seen.erase(order)
 assert(not game.valid_save(contradictory))
 assert(game.import_code(game.export_code("battle"))=="battle" and game.Civilians.active(game).is_empty())
 game.start_battle()
 assert(game.Civilians.destination(game,scene)==bindery and mark not in game.story_seen and order not in game.story_seen)
 game.civilian_tiles[scene.id]=[3,8]
 game.begin_enemy_phase()
 assert(game.next_player_turn()[0].to==bindery and game.site_scene_token(scene) in game.story_seen)
 assert(Rules.forward_approach(campaign.chapters[25],game.story_seen).name=="North saddle")
 print("PASS: adjacent guidance spends one action, refuges are exclusive, phase recall and transfers preserve the route, and the council remembers where Kes sheltered")

func check_archive_letter(story: Dictionary,seen: Array,expected: String):
 var closing=Draft.Outcomes.lines(story,24,"closing",seen)
 assert(closing.any(func(line):return "little V from the quay" in line.text))
 for cue in ["LEAVE THE CELLARS BY THE NORTH STAIR","LEAVE BY THE LAMP ROOM","His name is Kes."]:
  assert(closing.any(func(line):return cue in line.text)==(cue==expected),"Archive closing should resolve one outcome for Kes: "+cue)

func check_council_letter(story: Dictionary,seen: Array,expected: String):
 var closing=Draft.Outcomes.lines(story,25,"closing",seen)
 for cue in ["Draw in the gate you use","Print a copy for the lamp room","The first order under the signed charter"]:
  assert(closing.any(func(line):return cue in line.text)==(cue==expected),"Council closing should resolve the recorded outcome for Kes: "+cue)
