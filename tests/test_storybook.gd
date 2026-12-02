extends SceneTree
const Draft=preload("res://scripts/campaign_draft.gd")
const Rules=preload("res://scripts/rules.gd")
const Book=preload("res://scripts/storybook_field.gd")
const Shutdown=preload("helpers/game_shutdown.gd")

func _initialize():call_deferred("run")

func run():
 var draft=Draft.new();draft.load_storybook_template()
 assert(draft.playtest_problem().is_empty(),draft.playtest_problem())
 var copy=Draft.new();assert(copy.decode(draft.encode()).is_empty())
 assert(copy.save_signature()==draft.save_signature())
 var fog_only=draft.data.chapters[0].level.duplicate(true)
 fog_only.site_scenes=[]
 assert(Rules.Fog.supports_fog(fog_only));fog_only.erase("fog_enabled")
 assert(not Rules.Fog.supports_fog(fog_only))
 var compiled=draft.compile()
 var game=Rules.new(compiled.content);Draft.prepare_playtest(game,compiled.settings,0,69517,0)
 game.start_battle()
 assert(game.board_size()==Vector2i(32,22) and game.Fog.active(game) and game.trials.flags.engineering)
 assert(not game.Fog.known(game,Vector2i(19,6)))
 var north=game.info().site_scenes[0];var south=game.info().site_scenes[1]
 var west=game.living("player")[0];var opponent=game.at(Vector2i(19,6))
 west.x=13;west.y=8
 assert(game.Winch.control(game,west).id==north.id)
 assert(game.Winch.water_span(north).all(func(tile):return game.terrain(tile)=="~"))
 assert(game.Winch.lower(game,west).id==north.id and west.acted)
 assert(game.Winch.control(game,west).is_empty())
 assert(game.Winch.water_span(north).all(func(tile):return game.terrain(tile)=="="))
 assert(game.Winch.water_span(south).all(func(tile):return game.terrain(tile)=="~"))
 assert(game.reachable(opponent,game.occupied_tiles(),10).has(Vector2i(15,8)))
 var resumed=Rules.new(compiled.content)
 assert(resumed.import_code(game.export_code("battle"))=="battle" and resumed.terrain(Vector2i(15,8))=="=")
 var scout=resumed.living("player").filter(func(unit):return unit.id=="ivo")[0]
 scout.x=18;scout.y=8
 var light=resumed.info().site_scenes.filter(func(site):return site.id=="margin_lantern")[0]
 assert(not resumed.Fog.known(resumed,Vector2i(22,9)))
 assert(resumed.wait_unit(scout) and resumed.complete_site_scene(light).lit)
 assert(resumed.Fog.known(resumed,Vector2i(22,9)))
 var renderer=preload("res://scripts/scenery.gd").new();renderer.batching_enabled=false
 var world=Node3D.new();root.add_child(world);renderer.landscape(world,resumed)
 assert(world.has_node("OpenFolio") and world.has_node("FoldedLandmarks") and world.has_node("MarginalLantern"))
 assert(world.has_node(Book.ink_name(Vector2i(15,8))) and not world.has_node(Book.ink_name(Vector2i(15,15))))
 await Book.draw_crossing(world,north)
 assert(is_equal_approx(world.get_node(Book.ink_name(Vector2i(15,8))+"/Stroke").scale.x,1))
 var arena=Node3D.new();root.add_child(arena)
 renderer.battle_landscape(arena,Vector3.ZERO,renderer.combat_context(resumed,{"x":15,"y":8},{"x":17,"y":8}))
 assert(arena.has_node("ArenaFolio") and arena.has_node("ArenaInkRoad"))
 arena.free();world.free()
 await check_title_entry(compiled)
 print("PASS: the editable tome opens from the title, fog reveals its far bank, each painted road is shared and serialized, and the map and duel use the same folio")
 quit()

func check_title_entry(compiled: Dictionary):
 var app=load("res://main.tscn").instantiate();app.settings_path="";app.save_path="/private/tmp/poem-storybook-test-%d.json"%Time.get_ticks_usec()
 root.add_child(app);await process_frame
 app.show_campaign_rules()
 var menu=app.ui.find_child("ChronicleChoice",true,false)
 assert(menu.item_count==3 and menu.selected==1)
 menu.select(2);menu.item_selected.emit(2)
 assert(app.ui.find_child("fog",true,false).button_pressed and app.ui.find_child("engineering",true,false).button_pressed)
 var start=app.ui.find_children("*","Button",true,false).filter(func(button):return button.text=="Begin the chronicle")[0]
 start.pressed.emit()
 assert(app.game.content.authoring_signature==compiled.content.authoring_signature)
 assert(app.game.trials.flags.fog and app.game.trials.flags.engineering and app.campaign_save_path()==app.save_path+".unwritten-road")
 if app.screen=="dialogue":app.finish_dialogue()
 assert(app.screen=="camp" and app.chapter_dialogue(0,"opening")[0].text.contains("page turns"))
 assert(app.persist_campaign("camp") and not FileAccess.file_exists(app.save_path))
 app.close_campaign_preview();await process_frame
 assert(app.ui.find_children("*","Button",true,false).any(func(button):return button.text=="Continue The Unwritten Road"))
 await Shutdown.dispose(app)
