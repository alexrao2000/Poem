extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Editor=preload("res://scripts/campaign_editor.gd")
func _initialize():call_deferred("run")

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 var copy=Draft.new();assert(copy.decode(draft.encode()).is_empty())
 var level=copy.data.chapters[13].level
 assert(copy.playtest_problem().is_empty(),copy.playtest_problem())
 var bad=level.duplicate(true);bad.flood.tiles.append([6,7])
 assert(not copy.map_structure_problem(bad).is_empty())
 bad=level.duplicate(true);bad.flood.interval=0;assert(not copy.map_structure_problem(bad).is_empty())
 bad=level.duplicate(true);bad.flood.tiles=[[9,0]];assert(not copy.battle_problem(bad).is_empty())
 var app=load("res://main.tscn").instantiate();app.settings_path="";root.add_child(app);await process_frame
 var content=app.roads_between_campaign().content
 var game=Rules.new(content);game.chapter=13;game.start_battle()
 var ally=game.living("player")[0];var foe=game.living("enemy")[1]
 ally.x=7;ally.y=7;foe.x=8;foe.y=7;foe.hp=3
 var previous=ally.hp
 var old=game.save_data("battle").duplicate(true)
 old.campaign_id="64dec18bef5d9504e98d447b443bea1bf3a962da743effbeaefd9b2f64864c18";old.trials.flags.erase("flood_surges")
 var fresh=Rules.new(content);assert(fresh.restore_save(old)=="battle" and not fresh.Flood.active(fresh))
 game.turn=2;game.begin_enemy_phase();game.next_player_turn()
 assert(ally.hp==previous and foe.hp==3 and game.last_surge.is_empty())
 game.trials.flags.flood_surges=true
 assert(game.Flood.next_surge(game.info().flood,game.turn)==5)
 game.turn=5;game.begin_enemy_phase()
 var before=JSON.parse_string(JSON.stringify(game.save_data("battle")))
 assert(fresh.restore_save(before)=="battle" and fresh.phase=="enemy")
 fresh.next_player_turn();assert(fresh.last_surge.losses[ally.id]==6)
 var passenger=game.living("player")[1];var sheltered=passenger.hp
 passenger.carried_by=ally.id;passenger.paired=true;passenger.x=ally.x;passenger.y=ally.y
 game.next_player_turn()
 assert(game.last_surge.losses[ally.id]==6 and game.last_surge.losses[foe.id]==2)
 assert(ally.hp==previous-6 and foe.hp==1 and passenger.hp==sheltered and not game.last_surge.losses.has(passenger.id))
 check_enemy_footing(content)
 var after=JSON.parse_string(JSON.stringify(fresh.save_data("battle")))
 var resumed=Rules.new(content);assert(resumed.restore_save(after)=="battle" and resumed.turn==6)
 assert(resumed.living("player")[0].hp==previous-6)
 assert(game.Flood.next_surge(game.info().flood,6)==8)
 app.game=fresh;app.game.turn=5;app.make_map();app.show_battle()
 assert(app.markers.get_node_or_null("FloodMarks")!=null)
 var locate=app.side.find_child("FloodForecast",true,false)
 assert(locate!=null and app.side.find_child("FloodExposure",true,false).text.contains(ally.name))
 locate.pressed.emit();assert(app.cursor_tile==Vector2i(6,7) and app.terrain_card.detail.text.contains("High water"))
 var visible=app.MapOverlay.surge_crests(app.markers,app.game.last_surge.tiles,app.map_height)
 assert(visible.size()==5 and visible[0].mesh.get_surface_count()==1)
 app.show_campaign_editor("title");var editor=app.campaign_editor
 editor.draft=copy;editor.selected=13;editor.active_tab=0;editor.brush=Editor.FLOODPLAIN;editor.rebuild()
 assert(editor.find_child("EditorFlood",true,false).button_pressed)
 assert(editor.find_child("EditorBrush",true,false).get_selected_metadata()=="Floodplain")
 editor.edit_tile(Vector2i(7,7),true)
 assert(Vector2i(7,7) not in game.Flood.points(level.flood))
 editor.edit_tile(Vector2i(7,7),false);assert(Vector2i(7,7) in game.Flood.points(level.flood))
 await preload("helpers/game_shutdown.gd").dispose(app);await process_frame
 print("PASS: two-bank flood forecast, both armies, exposed and carried units, nonlethal damage, checkpoints on both sides of the surge, editor brush, map ripples and phase warning")
 quit()

func check_enemy_footing(content):
 var game=Rules.new(content);game.chapter=13;game.start_battle()
 var foe=game.living("enemy").filter(func(unit):return unit.weapon=="axe")[0]
 var ally=game.living("player")[0]
 game.units=[ally,foe];game.info().objective="rout";game.info().flood.tiles=[[11,7]]
 ally.x=12;ally.y=7;foe.x=11;foe.y=7;game.turn=2;game.begin_enemy_phase()
 var tactics=preload("res://scripts/tactics.gd").new()
 var fair=tactics.plan(game,foe);assert(fair.action=="attack" and fair.position==Vector2i(11,7))
 game.trials.flags.flood_surges=true
 var wet=tactics.plan(game,foe);assert(wet.action=="attack" and wet.position!=Vector2i(11,7))
