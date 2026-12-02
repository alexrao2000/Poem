extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Tactics=preload("res://scripts/tactics.gd")
const Outcomes=preload("res://scripts/story_outcomes.gd")
const Settings=preload("res://scripts/campaign_settings.gd")

func _initialize():
 call_deferred("run")

func named(game,name: String) -> Dictionary:
 return game.units.filter(func(unit):return unit.name==name)[0]

func run():
 var draft=Draft.new()
 draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty())
 var compiled=draft.compile()
 var archive=draft.index_for("archive")
 var game=Rules.new(compiled.content)
 game.chapter=archive
 game.trials.flags.treasure=true
 game.start_battle()
 var raider=named(game,"Gallery bow")
 var site=game.Raids.sites(game.info())[0]
 assert(game.Raids.holder_order(game,raider).is_empty())
 Settings.set_enabled(game,"chest_raids",true)
 assert(Settings.preparation_lines(game)[0].contains("enemy phase 2"))
 assert(game.Raids.holder_order(game,raider)==site)
 game.Treasure.award_keys(game,[site])
 assert(game.Raids.holder_order(game,raider).is_empty(),"Stealing the key breaks the raid order")
 game.story_seen.erase(game.Treasure.key_token(game,site))

 var planner=Tactics.new()
 game.begin_enemy_phase()
 assert(planner.plan(game,raider).action!="chest_raid")
 game.next_player_turn()
 game.begin_enemy_phase()
 var outbound=planner.plan(game,raider)
 assert(outbound.position!=game.pos(raider))
 planner.apply_plan(game,raider,outbound)
 game.next_player_turn()
 game.begin_enemy_phase()
 var taking=planner.plan(game,raider)
 assert(taking.action=="chest_raid" and taking.position==Vector2i(13,8))
 planner.apply_plan(game,raider,taking)
 assert(taking.raid_notice.contains("took") and raider.acted)
 assert(game.Raids.state(game,site)=="carried" and site not in game.Treasure.unopened(game))
 assert(game.Treasure.bonus_ingots(game)==0)
 var saved=JSON.parse_string(JSON.stringify(game.save_data("battle")))
 var recovered=Rules.new(compiled.content)
 assert(recovered.restore_save(saved)=="battle")
 var carrier=named(recovered,"Gallery bow")
 assert(carrier.acted and recovered.Raids.state(recovered,site)=="carried")
 carrier.hp=0
 recovered.commit_casualties()
 assert(recovered.Raids.state(recovered,site).is_empty() and recovered.Treasure.bonus_ingots(recovered)==3)
 assert(recovered.site_scene_token(site) in recovered.story_seen)
 recovered.commit_casualties()
 assert(recovered.story_seen.count(recovered.site_scene_token(site))==1)

 var intercepted=Rules.new(compiled.content)
 assert(intercepted.restore_save(saved)=="battle")
 var exit=intercepted.Raids.destination(intercepted,site)
 var blocker=named(intercepted,"Lyra")
 blocker.x=exit.x;blocker.y=exit.y
 var waiting=named(intercepted,"Gallery bow")
 waiting.x=exit.x-1;waiting.y=exit.y
 intercepted.next_player_turn()
 intercepted.begin_enemy_phase()
 var blocked=planner.plan(intercepted,waiting)
 assert(blocked.action!="chest_raid" and blocked.position!=exit)

 for turn in range(8):
  game.next_player_turn()
  game.begin_enemy_phase()
  var escaping=planner.plan(game,raider)
  assert(escaping.action in ["wait","chest_raid"])
  assert(planner.apply_plan(game,raider,escaping).is_empty())
  if escaping.action=="chest_raid":
   assert(escaping.position==exit)
   break
 var event=Outcomes.token(archive,"@raid_type_case")
 assert(not game.units.has(raider) and event in game.story_seen and game.Treasure.bonus_ingots(game)==0)
 assert(game.valid_save(game.save_data("battle")))
 var lines=Outcomes.lines(compiled.story,archive+1,"opening",game.story_seen)
 assert(lines.any(func(line):return line.text.contains("three pens")))
 assert(not lines.any(func(line):return line.text.contains("has a little nick at the top")))
 var contradictory=saved.duplicate(true)
 contradictory.story_seen.append(event)
 assert(not game.valid_save(contradictory))

 var reopened=Draft.new()
 assert(reopened.decode(draft.encode()).is_empty())
 var bad=reopened.data.chapters[archive].level.site_scenes[0].chest
 bad.raid.exit=[14,8]
 assert(reopened.playtest_problem(archive).contains("edge"))
 print("PASS: the enemy plans and executes a timed chest raid, contents are recovered once after save/resume, and the next chapter opens differently after an escape")
 quit()
