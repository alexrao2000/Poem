extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Tactics=preload("res://scripts/tactics.gd")
func _initialize():call_deferred("run")

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 var imported=Draft.new();assert(imported.decode(draft.encode()).is_empty())
 assert(imported.playtest_problem().is_empty(),imported.playtest_problem())
 var edition=imported.compile();var game=Rules.new(edition.content);game.chapter=17;game.start_battle()
 var station=game.info().site_scenes.filter(func(site):return site.has("siege"))[0]
 var crew=game.living("player")[0];var foe=game.living("enemy")[1]
 crew.x=9;crew.y=4;foe.x=13;foe.y=4
 assert(game.Bells.station(game,crew).is_empty() and game.Bells.fire(game,crew,foe).is_empty())
 game.trials.flags.siege_bells=true;game.trials.flags.durability=true
 assert(game.Bells.station(game,crew)==station)
 for distance in [2,3,6,7]:
  foe.x=9-distance
  assert((foe in game.Bells.targets(game,crew,station))==(distance in [3,6]))
 foe.x=13;var hp=foe.hp;var dmg=game.Bells.damage(game,foe);var rng=game.rng.state
 var hit=game.Bells.fire(game,crew,foe)
 assert(hit.size()==1 and hit[0].first_ring and hp-foe.hp==dmg and crew.acted and game.rng.state==rng and not crew.has("weapon_uses"))
 assert(game.Bells.remaining(game,station)==1 and game.Bells.fire(game,crew,foe).is_empty())
 assert(Draft.Outcomes.lines(edition.story,18,"opening",game.story_seen).any(func(line):return "cracked lantern" in line.text))
 var state=JSON.parse_string(JSON.stringify(game.save_data("battle")))
 var resumed=Rules.new(edition.content);assert(resumed.restore_save(state)=="battle" and resumed.Bells.remaining(resumed,station)==1)
 var bad=state.duplicate(true);bad.bell_uses[station.id]=6;assert(not game.valid_save(bad))
 game.begin_enemy_phase()
 var patient=game.living("player")[1];var partner=game.living("player")[2]
 crew.x=6;crew.y=2;patient.x=5;patient.y=4
 foe.x=9;foe.y=4;foe.ai="guard";foe.acted=false
 game.trials.flags.partner_guard=true;game.trials.flags.pair_up=true
 partner.carried_by=patient.id;partner.paired=true;partner.braced=true;partner.x=patient.x;partner.y=patient.y
 var before=patient.hp;hit=game.Bells.fire(game,foe,patient)
 assert(hit.size()==1 and not hit[0].first_ring and hit[0].guard_id==partner.id and patient.hp==before)
 assert(game.Bells.remaining(game,station)==0 and game.Bells.station(game,foe).is_empty())
 game.start_battle();assert(game.Bells.remaining(game,station)==2)
 check_commander_reserve(edition.content)
 check_tactics(game,station)
 await check_preview(edition.content)
 print("PASS: two shared siege charges, crew control for both armies, legal ranges, guarded and forecast damage, casualties, AI move and ring, save and story continuity, editor and map fixture")
 quit()

func check_commander_reserve(content):
 var game=Rules.new(content);game.chapter=17
 game.trials.flags.siege_bells=true;game.trials.flags.commander_reserves=true
 game.start_battle()
 var crew=game.living("player")[0];var commander=game.living("enemy")[0]
 crew.x=9;crew.y=4;commander.x=13;commander.y=4
 commander.hp=1;commander.reserve_health=4
 var first=game.Bells.fire(game,crew,commander)
 assert(first.size()==1 and first[0].damage==1 and first[0].reserve_health==4 and first[0].remaining==4)
 assert(commander.hp==4 and not commander.has("reserve_health"))
 crew.acted=false
 var second=game.Bells.fire(game,crew,commander)
 assert(second.size()==1 and not second[0].has("reserve_health") and second[0].remaining==0)
 print("PASS: a lethal siege shot spends only the reserve; the next shot can defeat the commander")

func check_tactics(game,site):
 var foe=game.living("enemy")[0];var ally=game.living("player")[0]
 game.units=[foe,ally];game.phase="enemy"
 foe.x=8;foe.y=4;foe.ai="pursue";foe.move=1
 ally.x=5;ally.y=4;ally.hp=1
 game.info().objective="rout";game.death_door=true
 var ai=Tactics.new()
 assert(ai.threatened_tiles(game,foe).has(game.pos(ally)))
 var choice=ai.plan(game,foe)
 assert(choice.action=="siege" and choice.position==game.Bells.point(site))
 var hits=ai.apply_plan(game,foe,choice)
 assert(hits.size()==1 and hits[0].remaining==0 and game.DeathDoor.downed(ally) and foe.acted)
 game.bell_uses[site.id]=2;assert(not ai.threatened_tiles(game,foe).has(Vector2i(5,4)))

func check_preview(content):
 var app=load("res://main.tscn").instantiate();app.settings_path="";root.add_child(app);await process_frame
 app.game=Rules.new(content);app.game.chapter=17;app.game.trials.flags.siege_bells=true
 app.game.start_battle();var crew=app.game.living("player")[0];crew.x=9;crew.y=4
 app.selected=crew;app.make_map();app.show_battle()
 assert(app.world.get_node_or_null("TideBell_quay_sounder")!=null and app.markers.get_node_or_null("SiegeTargets")!=null)
 var open=app.side.find_children("*","Button",true,false).filter(func(b):return b.text=="Quay sounder · 2 charges")
 assert(open.size()==1 and not open[0].disabled);open[0].pressed.emit()
 assert(app.screen=="siege_bell" and app.ui.find_children("*","Button",true,false).any(func(b):return b.text.begins_with("Ring for ")))
 assert(app.sfx_streams["tide-bell"].get_length()>1)
 await preload("helpers/game_shutdown.gd").dispose(app);await process_frame
