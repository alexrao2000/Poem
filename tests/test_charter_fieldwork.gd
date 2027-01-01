extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Assists=preload("res://scripts/field_assists.gd")
const Settings=preload("res://scripts/campaign_settings.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Shutdown=preload("helpers/game_shutdown.gd")

func _initialize():call_deferred("run")

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 var problem=draft.playtest_problem()
 assert(problem.is_empty(),problem)
 var source=draft.data.recruits.filter(func(unit):return unit.id=="recruit_meret")[0]
 var copy_index=draft.add_recruit(source,source.chapter)
 var copy=draft.data.recruits[copy_index]
 assert(draft.CharterArt.identity(draft.build_recruit(copy))=="recruit_meret")
 draft.CharterArt.assign(source,"esme")
 assert(draft.CharterArt.identity(draft.build_recruit(source))=="esme")
 draft.CharterArt.assign(source,"recruit_meret")
 assert(not source.has("appearance_id") and draft.CharterArt.identity(source)=="recruit_meret")
 assert(draft.decode(draft.encode()).is_empty())
 draft.load_roads_between_template()
 var content=draft.compile().content
 var game=Rules.new(content)
 for chapter in [13,20,22,24]:
  game.chapter=chapter;game.start_battle()
  var site=game.available_site_scenes().filter(func(scene):return scene.has("stop_reserve"))[0]
  var ally=game.living("player")[0]
  ally.x=site.position[0];ally.y=site.position[1]
  assert(game.complete_site_scene(site).is_empty())
  assert(game.wait_unit(ally) and site in game.pending_site_scenes())
  if chapter==22:
   for y in [2,9]:assert(game.terrain(Vector2i(3,y))=="=" and game.terrain(Vector2i(6,y))=="=")
   var app=load("res://main.tscn").instantiate()
   app.save_path="";app.settings_path=""
   root.add_child(app);await process_frame
   var campaign=app.roads_between_campaign().content
   await Shutdown.dispose(app)
   var old_battle=game.save_data("battle").duplicate(true)
   old_battle.campaign_id="48299741725218b0b0e332239ba50f1d0f66fd20709ae0585069ca2820fefe76"
   old_battle.layout_signature="7cd02f051c8cccb0a9dfd174183702b39a34668f78c762d5e30608dc7f19e201"
   for wave in old_battle.enemy_waves:
    if wave.unit.name!="East tally detail":continue
    wave.erase("arrival_site")
    wave.erase("arrival_on_schedule")
   var previous=Rules.new(campaign)
   assert(previous.restore_save(old_battle)=="battle" and previous.units.size()==game.units.size() and previous.turn==game.turn)
   assert(not previous.enemy_waves.any(func(wave):return wave.unit.name=="East tally detail" and wave.has("arrival_site")))
   for i in game.units.size():
    assert(game.units[i].id==previous.units[i].id and game.pos(game.units[i])==previous.pos(previous.units[i]) and game.units[i].acted==previous.units[i].acted)
   var story=draft.compile().story
   assert(Draft.Outcomes.lines(story,23,"opening",[]).any(func(line):return "thumbprints in flour" in line.text))
   assert(Draft.Outcomes.lines(story,23,"opening",[game.site_scene_token(site)]).any(func(line):return "brass clapper" in line.text))
  var count=game.enemy_waves.size()
  assert(game.complete_site_scene(site).intercepted==site.stop_reserve and game.enemy_waves.size()==count-1)
  assert(game.complete_site_scene(site).is_empty())
  var restored=Rules.new(content)
  assert(restored.restore_save(game.save_data("battle").duplicate(true))=="battle")
  assert(site not in restored.available_site_scenes())
  restored.start_battle();assert(site in restored.available_site_scenes())
  var reserve_wave=restored.enemy_waves.filter(func(wave):return wave.unit.name==site.stop_reserve)[0]
  restored.turn=int(reserve_wave.turn);restored.begin_enemy_phase()
  assert(site not in restored.available_site_scenes())
 print("PASS: all four reserve interceptions require a spent ally, survive a saved turn, expire after arrival, and return on redeployment")
 verify_lease_relief(draft)
 game=Rules.new();game.chapter=3;game.start_battle()
 var allies=game.living("player")
 var actor=allies[0];var ally=allies[1]
 actor.x=1;actor.y=1;ally.x=2;ally.y=1;ally.potions=1
 assert(Assists.choices(game,actor,ally).is_empty())
 game.trials.flags.trade_tonics=true
 assert(Assists.apply(game,actor,ally,"supply") and actor.acted and ally.potions==2 and actor.potions==1)
 actor.acted=false;game.trials.flags.field_maneuvers=true
 assert(Assists.apply(game,actor,ally,"swap") and game.pos(actor)==Vector2i(2,1) and game.pos(ally)==Vector2i(1,1))
 actor.acted=false
 if game.terrain(Vector2i(0,1)) not in ["~","#"]:
  assert(Assists.apply(game,actor,ally,"shove") and ally.x==0)
 var dancer=game.roster.filter(func(unit):return unit.job=="Duelist")[0].duplicate(true)
 dancer.merge({"x":ally.x+1,"y":ally.y,"hp":20,"team":"player","acted":false,"potions":0},true)
 game.trials.flags.dance=true;ally.moved=true;ally.acted=true
 assert(Assists.apply(game,dancer,ally,"refresh") and not ally.acted and not ally.moved and dancer.acted)
 assert(not Assists.apply(game,dancer,ally,"refresh"))
 game.trials.flags.class_terrain=true
 assert(game.travel_cost({"job":"Rider"},"h")==3 and game.travel_cost({"job":"Ranger"},"f")==1 and game.travel_cost({"job":"Corsair"},"h")==1)
 var foe=game.living("enemy")[0];foe.job="Knight";foe.moved=false
 actor.hp=2;actor.pow=24;foe.defense=1;foe.hp=5
 var plain=game.forecast(actor,foe)
 game.trials.flags.wrath=true;game.trials.flags.pavise=true
 var guarded=game.forecast(actor,foe)
 assert(guarded.crit==mini(50,plain.crit+20) and guarded.damage==maxi(1,plain.damage/2))
 game.trials.flags.sol=true
 var critical_heal=false
 for seed_value in range(100):
  actor.hp=2;foe.hp=5;game.rng.seed=seed_value
  var event=game.strike(actor,foe)
  if event.crit:
   assert(event.sol==2 and actor.hp==4 and event.attacker_hp==4)
   critical_heal=true;break
 assert(critical_heal)
 print("PASS: adjacent assists, refresh restrictions, terrain costs, previewed Wrath/Pavise and actual-damage Sol recovery")
 game=Rules.new(content);game.start_battle()
 var legacy=game.save_data("battle").duplicate(true)
 content.prior_charter_signatures=["old-charter"]
 legacy.campaign_id="old-charter"
 for flag in Settings.OPTIONAL:legacy.trials.flags.erase(flag)
 var resumed=Rules.new(content)
 assert(resumed.restore_save(legacy)=="battle")
 for flag in Settings.OPTIONAL:assert(not resumed.trials.flags[flag])
 print("PASS: a pre-expansion-of-rules Charter save resumes with its missing switches off")
 quit()

func verify_lease_relief(draft):
 var edition=draft.compile()
 var game=Rules.new(edition.content)
 var steps=draft.index_for("steps")
 assert(Debug.start(game,"mill_east_lease",71213))
 var lease=game.info().site_scenes.filter(func(site):return site.id=="east_lease_roll")[0]
 var point=game.Winch.point(lease.position)
 var arden=game.at(Vector2i(22,11))
 var jory=game.at(Vector2i(21,11))
 assert(game.Winch.lower(game,arden).id=="east_mill_winch")
 assert(game.move_unit(jory,point) and game.wait_unit(jory))
 assert(game.complete_site_scene(lease).intercepted=="East tally detail")
 var token=game.site_scene_token(lease)
 for enemy in game.living("enemy"):enemy.hp=0
 game.enemy_waves.clear()
 assert(game.result()=="victory" and game.finish_chapter() and game.chapter==steps)
 assert(token in game.story_seen)
 assert(Draft.Outcomes.lines(edition.story,steps,"opening",game.story_seen).any(func(line):return "two turns" in line.text))
 var preparation="Watch relief · Enemy phase 5 at (2, 7) · Delayed from phase 3"
 assert(preparation in Settings.preparation_lines(game))
 var council=game.export_code("camp")
 for earned in [false,true]:
  assert(game.import_code(council)=="camp")
  if not earned:game.story_seen.erase(token)
  game.trials.flags.tactical_rewind=true
  game.start_battle()
  var name_value="Watch relief"
  var anchor=Vector2i(2,7)
  var relief=game.enemy_waves.filter(func(wave):return wave.unit.name==name_value)[0]
  assert(relief.turn==(5 if earned else 3) and game.pos(relief.unit)==anchor)
  assert(game.ReserveOrders.diverted_approaches(game).has(anchor)==earned)
  var portable=game.export_code("battle")
  var invalid=game.save_data("battle",false).duplicate(true)
  var wave=invalid.enemy_waves.filter(func(order):return order.unit.name==name_value)[0]
  wave.turn=4 if earned else 5
  assert(not game.valid_save(invalid))
  for phase in range(1,6):
   var arriving=phase==(5 if earned else 3)
   game.begin_enemy_phase()
   if arriving:assert(game.at(anchor).name==name_value and not game.ReserveOrders.diverted_approaches(game).has(anchor))
   if phase==3 and earned:
    assert(game.at(anchor)==null and game.ReserveOrders.diverted_approaches(game)[anchor].turn==5)
   game.next_player_turn()
  assert(game.at(Vector2i(14,7)).name=="Granite reserve")
  assert(game.import_code(portable)=="battle" and game.ReserveOrders.diverted_approaches(game).has(anchor)==earned)
  assert(game.wait_unit(game.living("player")[0]) and game.rewind.use(game))
  assert(game.enemy_waves.any(func(wave):return wave.unit.name==name_value and wave.turn==(5 if earned else 3)))
 var beat=draft.data.chapters[steps].outcomes.filter(func(outcome):return outcome.get("reserve_route",{}).get("name","")=="Watch relief")[0]
 var copy=Draft.new()
 assert(copy.decode(draft.encode()).is_empty() and copy.playtest_problem(steps).is_empty())
 var route=beat.reserve_route
 route.turn=0
 assert(draft.playtest_problem(steps).contains("from 1 to 99"))
 route.turn=3
 assert(draft.playtest_problem(steps).contains("Change the reserve’s arrival turn or tile."))
 route.turn=5
 print("PASS: completing the east lease roll and advancing changes the actual Charter Steps arrival from phase three to five, leaves the Granite reserve on its schedule, transfers the draft and validates saves")
