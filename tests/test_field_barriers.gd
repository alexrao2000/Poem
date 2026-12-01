extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Tactics=preload("res://scripts/tactics.gd")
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
 await check_scene(edition.content)
 print("PASS: authoring roundtrip, range, deterministic wall strikes, wear, partial save, permanent opening for the battle, story response, map fixtures and enemy route choice")
 quit()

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
