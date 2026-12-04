extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Tactics=preload("res://scripts/tactics.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Assists=preload("res://scripts/field_assists.gd")
func _initialize():call_deferred("run")

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 var restored=Draft.new();assert(restored.decode(draft.encode()).is_empty())
 assert(restored.playtest_problem().is_empty(),restored.playtest_problem())
 var edition=restored.compile();var game=Rules.new(edition.content)
 game.chapter=18;game.start_battle()
 var wall=game.info().site_scenes.filter(func(site):return site.has("barrier"))[0]
 var tile=game.Barriers.point(wall)
 var unit=game.living("player")[0];unit.x=tile.x-1;unit.y=tile.y
 assert(game.Barriers.strike(game,unit,wall.id).is_empty() and game.terrain(tile)=="#")
 game.trials.flags.barriers=true;game.trials.flags.durability=true
 unit.item="dueling_sword";game.normalize_equipment(unit)
 var uses=game.Wear.remaining(game,unit,game.item_for(unit))
 var rng=game.rng.state
 assert(game.Barriers.strike(game,unit,wall.id).left==2 and unit.acted)
 assert(game.Wear.remaining(game,unit,game.item_for(unit))==uses-1 and game.rng.state==rng)
 assert(game.Barriers.strike(game,unit,wall.id).is_empty() and game.terrain(tile)=="#")
 assert(game.complete_site_scene(wall).is_empty())
 var checkpoint=JSON.parse_string(JSON.stringify(game.save_data("battle")))
 var copy=Rules.new(edition.content);assert(copy.restore_save(checkpoint)=="battle" and copy.Barriers.remaining(copy,wall)==2)
 checkpoint.wall_damage[wall.id]=3
 assert(not game.valid_save(checkpoint))
 var archer=copy.units.filter(func(u):return u.id=="sera")[0]
 archer.x=tile.x-1;archer.y=tile.y;assert(copy.Barriers.targets(copy,archer).is_empty())
 archer.x=tile.x-2;assert(wall in copy.Barriers.targets(copy,archer))
 var caster=copy.living("player")[0]
 caster.weapon="magic";caster.item="ember";caster.acted=false
 copy.trials.flags.status_staves=true;caster.silenced=true
 assert(copy.Barriers.targets(copy,caster).is_empty())
 caster.erase("silenced");assert(copy.Barriers.strike(copy,caster,wall.id).left==0)
 assert(copy.terrain(tile)=="p" and copy.wall_damage.is_empty())
 copy.trials.flags.barriers=false
 assert(copy.terrain(tile)=="p" and copy.Barriers.targets(copy,archer).is_empty())
 assert(Draft.Outcomes.lines(edition.story,19,"opening",copy.story_seen).any(func(line):return "his left boot" in line.text))
 copy.start_battle();assert(copy.terrain(tile)=="#" and copy.Barriers.remaining(copy,wall)==3)
 var source=restored.data.chapters[18].level.site_scenes.filter(func(site):return site.has("barrier"))[0]
 source.position=[0,0];assert(not restored.playtest_problem(18).is_empty())
 check_enemy_route()
 check_service_bridge(edition)
 await check_scene(edition.content)
 await check_bridge_scene(edition.content)
 await check_covered_withdrawal(edition.content)
 print("PASS: authoring roundtrip, range, deterministic wall strikes, wear, partial save, permanent opening for the battle, story response, map fixtures and enemy route choice")
 quit()

func check_covered_withdrawal(content: Dictionary):
 var app=load("res://main.tscn").instantiate();app.settings_path="";app.save_path="/private/tmp/poem-covered-retreat-%d.json"%Time.get_ticks_usec()
 root.add_child(app);await process_frame
 var rear=Vector2i(6,17);var bank=Vector2i(7,17);var span=Vector2i(8,17)
 for skip in [false,true]:
  var game=Rules.new(content);assert(Debug.start(game,"archive_covered_retreat",81417))
  var sable=game.at(bank);var arden=game.at(span);var tem=game.DeathDoor.passenger(game,arden)
  var mara=game.at(Vector2i(7,16));var lyra=game.at(Vector2i(6,18))
  var bridge=game.Barriers.targets(game,mara)[0]
  assert(tem.id=="recruit_tem" and arden.acted and game.Barriers.strike(game,mara,bridge.id).is_empty())
  game.trials.flags.covered_retreat=false
  assert("withdraw" not in Assists.choices(game,sable,arden))
  game.trials.flags.covered_retreat=true;lyra.y=rear.y
  assert(Assists.withdrawal(game,sable,arden).is_empty())
  lyra.y=18;game.trials.flags.status_staves=true;arden.frozen=true
  assert(Assists.withdrawal(game,sable,arden).is_empty())
  arden.erase("frozen")
  var plan=Assists.withdrawal(game,sable,arden)
  assert(plan=={"leader_from":bank,"leader_to":rear,"ally_from":span,"ally_to":bank})
  var previous=game.save_data("battle").duplicate(true)
  app.game=game;app.make_map();app.selected=sable;app.show_battle()
  app.show_field_assists();app.ui.find_child("PlanWithdrawal_recruit_arden",true,false).pressed.emit()
  assert(app.screen=="withdrawal" and app.markers.has_node("WithdrawalPreview/LeaderLanding"))
  app.close_field_assist_forecast()
  assert(app.screen=="field_assists" and not app.markers.has_node("WithdrawalPreview") and game.save_data("battle")==previous)
  app.ui.find_child("PlanWithdrawal_recruit_arden",true,false).pressed.emit()
  app.ui.find_child("ConfirmWithdrawal",true,false).pressed.emit()
  assert(app.busy and sable.acted and arden.acted and game.at(span)==null and not app.markers.has_node("WithdrawalPreview"))
  var loaded=Rules.new(content)
  assert(loaded.load_game(app.save_path)=="battle" and loaded.at(rear).id==sable.id and loaded.at(bank).id==arden.id)
  assert(game.pos(tem)==bank and tem.carried_by==arden.id and tem.bleed_turns==game.rescue_window)
  assert(loaded.pos(loaded.DeathDoor.passenger(loaded,loaded.at(bank)))==bank)
  if skip:
   var tab=InputEventKey.new();tab.keycode=KEY_TAB;tab.pressed=true;app._input(tab)
  while app.busy:await process_frame
  assert(app.unit_nodes[sable.id].position.is_equal_approx(app.map_position(rear)))
  assert(app.unit_nodes[arden.id].position.is_equal_approx(app.map_position(bank)) and app.screen=="battle")
  assert(game.Barriers.strike(game,mara,bridge.id).left==0 and game.terrain(span)=="~")
  assert(game.rewind.use(game) and game.at(span).id==arden.id and game.terrain(span)=="=")
 await preload("helpers/game_shutdown.gd").dispose(app)
 print("PASS: covering withdrawal previews both landings, saves before the animation, keeps the patient with the carrier, and clears the bridge for Mara. Tab and phase recall preserve the same result.")

func check_service_bridge(edition: Dictionary):
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"archive_cut_bridge",69517))
 var tile=Vector2i(8,17);var bank=tile+Vector2i.LEFT
 var mara=game.at(bank);var tem=game.at(tile)
 var examiner=game.living("enemy").filter(func(foe):return foe.name=="Plate vault examiner")[0]
 var site=game.Barriers.targets(game,mara)[0]
 assert(site.id=="service_bridge" and game.Barriers.is_bridge(site) and game.terrain(tile)=="=")
 var before=game.save_data("battle").duplicate(true)
 assert(game.Barriers.collapse_problem(game,mara,site).contains("still on the crossing"))
 assert(game.Barriers.strike(game,mara,site.id).is_empty() and game.save_data("battle")==before)
 assert(game.move_unit(tem,Vector2i(6,17)) and game.wait_unit(tem))
 var tactics=Tactics.new()
 var position=game.pos(examiner)
 var direct=tactics.distance_field(game,examiner,[bank])[position]
 assert(game.Barriers.strike(game,mara,site.id).left==0 and mara.acted and game.terrain(tile)=="~")
 assert(tactics.distance_field(game,examiner,[bank])[position]==direct+6)
 assert(game.terrain(Vector2i(8,20))=="=" and not game.reachable(examiner,null,direct).has(bank))
 assert(Draft.Outcomes.lines(edition.story,game.chapter,"closing",game.story_seen).any(func(line):return "two stools" in line.text))
 assert(game.import_code(game.export_code("battle"))=="battle" and game.terrain(tile)=="~")
 game.trials.flags.barriers=false
 assert(game.terrain(tile)=="~" and game.rewind.use(game))
 assert(game.at(tile).id=="recruit_tem" and game.terrain(tile)=="=" and game.Barriers.remaining(game,site)==2)
 print("PASS: the service bridge holds while occupied, then makes the examiner take a six-tile detour. The cut and story survive a save, and recall restores Tem and the deck.")

func check_bridge_scene(content: Dictionary):
 var app=load("res://main.tscn").instantiate();app.settings_path="";app.save_path=""
 root.add_child(app);await process_frame
 var game=Rules.new(content);assert(Debug.start(game,"archive_cut_bridge",69517))
 game.action_saves=false;app.game=game
 var tile=Vector2i(8,17);var tem=game.at(tile);var mara=game.at(Vector2i(7,17))
 app.make_map();app.selected=mara;app.show_battle()
 var path="FieldBarrier_service_bridge"
 var deck=app.world.get_node(path)
 var blocked=app.ui.find_child("StrikeBridge_service_bridge",true,false)
 assert(blocked.disabled and deck.has_node("WestDeck") and blocked.tooltip_text.contains("still on the crossing"))
 app.click_tile(tile)
 assert(app.selected==tem and app.screen=="battle")
 assert(game.move_unit(tem,Vector2i(7,18)))
 app.selected=mara
 app.show_battle()
 assert(app.ui.find_child("StrikeBridge_service_bridge",true,false).disabled)
 assert(game.wait_unit(tem));app.show_battle()
 var command=app.ui.find_child("StrikeBridge_service_bridge",true,false)
 assert(not command.disabled);command.pressed.emit()
 assert(app.screen=="barrier" and game.terrain(tile)=="=" and not mara.acted)
 var confirm=app.ui.find_children("*","Button",true,false).filter(func(button):return button.text=="Strike deck")[0]
 confirm.pressed.emit()
 assert(app.busy and game.terrain(tile)=="~" and is_instance_valid(deck))
 var skipped=InputEventKey.new();skipped.keycode=KEY_TAB;skipped.pressed=true;app._input(skipped)
 while app.screen=="battle" and app.busy:await process_frame
 if app.screen=="dialogue":app.finish_dialogue()
 while app.busy:await process_frame
 assert(app.screen=="battle" and mara.acted and not app.world.get_node(path).has_node("WestDeck"))
 await preload("helpers/game_shutdown.gd").dispose(app)
 print("PASS: the bridge command explains occupied and uncommitted movement, asks before striking, and Tab settles the collapsed deck.")

func check_enemy_route():
 var game=Rules.new();game.start_battle()
 var foe=game.living("enemy")[0];var ally=game.living("player")[0]
 var level=game.info()
 level.map=["....#....","....#....","....#....","....#....","....#....","....#....","....#...."]
 level.objective="rout"
 var site={"id":"shutter","position":[4,3],"barrier":{"name":"Shutter","strength":3},"lines":[]}
 level.site_scenes=[site]
 game.units=[foe,ally];game.phase="enemy";foe.ai="pursue";foe.weapon="axe";foe.item="iron_axe";game.normalize_equipment(foe)
 foe.x=3;foe.y=3;ally.x=7;ally.y=3
 var planner=Tactics.new();assert(planner.plan(game,foe).action!="breach")
 game.trials.flags.barriers=true
 var rng=game.rng.state
 var order=planner.plan(game,foe)
 assert(order.action=="breach" and order.barrier==site.id and game.wall_damage.is_empty() and game.rng.state==rng)
 planner.apply_plan(game,foe,order)
 assert(foe.acted and game.Barriers.remaining(game,site)==1)
 foe.acted=false;foe.moved=false
 planner.apply_plan(game,foe,planner.plan(game,foe))
 assert(game.terrain(Vector2i(4,3))=="p")
 foe.acted=false;foe.moved=false
 assert(planner.plan(game,foe).action=="attack")

func check_scene(content):
 var app=load("res://main.tscn").instantiate();app.settings_path="";app.save_path="/private/tmp/poem-barrier-%d.json"%Time.get_ticks_usec()
 root.add_child(app);await process_frame
 app.game=Rules.new(content);app.game.chapter=18;app.game.trials.flags.barriers=true
 app.game.start_battle();var unit=app.game.living("player")[0]
 unit.x=6;unit.y=3;app.selected=unit;app.make_map();app.show_battle()
 var prop=app.world.get_node("FieldBarrier_scale_partition")
 var buttons=app.side.find_children("*","Button",true,false).filter(func(b):return b.text=="Strike Scale partition · 3 → 2")
 assert(buttons.size()==1 and prop.get_child_count()>6)
 var count=prop.get_child_count()
 assert(app.markers.get_node_or_null("ReachableWalls")!=null)
 app.click_tile(Vector2i(7,3));assert(app.screen=="barrier" and not unit.acted)
 var confirm=app.ui.find_children("*","Button",true,false).filter(func(b):return b.text=="Strike wall")
 assert(confirm.size()==1);confirm[0].pressed.emit()
 assert(unit.acted and app.world.get_node("FieldBarrier_scale_partition").get_child_count()<count)
 await preload("helpers/game_shutdown.gd").dispose(app)
 await process_frame
