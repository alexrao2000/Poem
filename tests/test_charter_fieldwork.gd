extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Assists=preload("res://scripts/field_assists.gd")
const Settings=preload("res://scripts/campaign_settings.gd")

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
   var old_battle=game.save_data("battle").duplicate(true)
   old_battle.layout_signature="7cd02f051c8cccb0a9dfd174183702b39a34668f78c762d5e30608dc7f19e201"
   var previous=Rules.new(content)
   assert(previous.restore_save(old_battle)=="battle" and previous.units.size()==game.units.size() and previous.turn==game.turn)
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
