extends SceneTree

const Draft=preload("res://scripts/campaign_draft.gd")
const Rules=preload("res://scripts/rules.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
const PRIOR="e9754174204b18462d9e2ffdcca289fd80d719ff908aaabd38b1915b3ded5f4a"

func _initialize():call_deferred("run")

func run():
 var app=load("res://main.tscn").instantiate()
 app.settings_path="";app.save_path="/private/tmp/poem-field-armory-%d.json"%Time.get_ticks_usec()
 root.add_child(app);await process_frame
 var draft=Draft.new();draft.load_roads_between_template()
 var index=draft.index_for("quay");assert(draft.playtest_problem(index).is_empty(),draft.playtest_problem(index))
 var canon=app.roads_between_campaign()
 var game=Rules.new(canon.content);game.chapter=index;game.action_saves=true;game.start_battle()
 app.game=game;app.story=canon.story
 var old=game.save_data("battle").duplicate(true);old.campaign_id=PRIOR;old.trials.flags.erase("field_armories")
 assert(game.restore_save(old)=="battle")
 var site=game.Armory.sites(game.info())[0];var tile=game.Armory.point(site)
 var buyer=game.living("player").filter(func(unit):return unit.id=="sera")[0]
 buyer.x=tile.x;buyer.y=tile.y
 assert(tile==Vector2i(4,3) and game.Armory.station(game,buyer).is_empty())
 game.trials.flags.field_armories=true;assert(game.Armory.station(game,buyer).is_empty())
 game.trials.flags.convoy=true
 assert(game.Armory.station(game,buyer)==site and site in game.site_events_at(tile))
 var before=game.save_data("battle").duplicate(true);var stock=game.Workshop.ingots(game)
 game.wait_unit(buyer)
 assert(site not in game.pending_site_scenes() and game.Workshop.ingots(game)==stock)
 assert(game.restore_save(before)=="battle")
 buyer=game.at(tile);buyer.pack=["javelin","mend_staff","war_hammer"]
 assert(not game.Armory.can_buy(game,buyer,site,"longbow"));buyer.erase("pack")
 assert(not game.Armory.can_buy(game,buyer,site,"iron_sword"))
 app.preferences.values.auto_end=false;app.make_map();app.show_battle();app.click_tile(tile)
 assert(app.world.has_node("FieldArmory") and app.terrain_card.dialogue.text.contains("1 ingot"))
 var visit=app.side.find_child("VisitFieldArmory",true,false)
 assert(visit!=null);visit.pressed.emit();await process_frame
 var buy=app.ui.find_child("BuyArmory_longbow",true,false)
 assert(app.screen=="field_armory" and buy!=null and not buy.disabled)
 buy.pressed.emit();await process_frame
 assert(app.screen=="dialogue" and app.dialogue_label.text.contains("boatbuilder"))
 assert(buyer.acted and game.Supply.owns(game,buyer,"longbow") and game.Workshop.ingots(game)==stock-1)
 var loaded=Rules.new(canon.content)
 assert(loaded.load_game(app.save_path)=="battle" and loaded.Armory.spent_ingots(loaded)==1)
 assert(loaded.Supply.owns(loaded,loaded.at(tile),"longbow") and not loaded.Armory.pending(loaded,site))
 assert(loaded.rng.state==int(before.rng) and not loaded.Armory.buy(loaded,loaded.at(tile),site,"javelin"))
 app.finish_dialogue();await process_frame
 app.terrain_card.inspect(game,tile,null);assert(app.terrain_card.dialogue.text.contains("sold out"))
 assert(Draft.Outcomes.lines(canon.story,index+1,"opening",loaded.story_seen).any(func(line):return line.text.contains("royal purchase")))
 loaded.start_battle();assert(loaded.Armory.spent_ingots(loaded)==0 and loaded.Armory.pending(loaded,site))
 for foe in game.living("enemy"):foe.hp=0
 assert(game.finish_chapter() and game.Armory.spent_ingots(game)==1)
 assert(game.Supply.owns(game,game.roster.filter(func(unit):return unit.id=="sera")[0],"longbow"))
 var practice=Rules.new(canon.content)
 assert(Debug.start(practice,"quay_armory",42))
 assert(practice.chapter==index and practice.at(tile).id=="sera")
 assert(practice.Armory.can_buy(practice,practice.at(tile),site,"longbow"))
 await verify_concealed_armory(app,canon)
 await verify_editor(app,index)
 await Shutdown.dispose(app)
 print("PASS: field armories preserve purchased gear and receipts, hide the Reddeep shop until its clue, restore discovery on reload, reverse clue and purchase on recall, and round-trip authored clues")
 quit()

func verify_concealed_armory(app,canon: Dictionary):
 var game=Rules.new(canon.content)
 assert(Debug.start(game,"reddeep_armory",42))
 app.game=game;app.story=canon.story
 var clue=game.info().site_scenes.filter(func(site):return site.id=="smelters_pay_plate")[0]
 var site=game.Armory.sites(game.info())[0]
 var tile=game.Armory.point(site)
 var hale=game.at(Vector2i(4,4))
 var buyer=game.at(Vector2i(2,2))
 assert(hale.id=="hale" and buyer.id=="lyra")
 assert(game.move_unit(buyer,tile))
 assert(game.Armory.nearby(game,tile).is_empty() and not game.Armory.pending(game,site))
 assert(not game.Armory.can_buy(game,buyer,site,"tempered_sword") and site not in game.Fog.visible_sites(game))
 app.make_map();app.show_battle();app.terrain_card.inspect(game,tile,null)
 assert(not app.world.has_node("FieldArmory") and not app.terrain_card.dialogue.text.contains("Night shift"))
 assert(game.move_unit(hale,game.Winch.point(clue.position)) and game.wait_unit(hale))
 app.call_deferred("present_site_scenes")
 await process_frame;await process_frame
 assert(app.screen=="dialogue" and app.dialogue_label.text.contains("payroll plate"))
 app.finish_dialogue()
 await process_frame;await process_frame
 assert(app.world.has_node("FieldArmory") and site in game.Fog.visible_sites(game))
 assert(game.Armory.station(game,buyer)==site)
 var stock=game.Workshop.ingots(game)
 app.click_tile(tile)
 var visit=app.side.find_child("VisitFieldArmory",true,false)
 assert(visit!=null);visit.pressed.emit();await process_frame
 app.ui.find_child("BuyArmory_tempered_sword",true,false).pressed.emit();await process_frame
 assert(game.Workshop.ingots(game)==stock-2 and game.Supply.owns(game,buyer,"tempered_sword"))
 var restored=Rules.new(canon.content)
 assert(restored.load_game(app.save_path)=="battle" and restored.Armory.nearby(restored,tile)==site)
 assert(restored.Supply.owns(restored,restored.at(tile),"tempered_sword"))
 var missing_clue=restored.save_data("battle").duplicate(true)
 missing_clue.story_seen.erase(game.site_scene_token(clue))
 assert(not restored.valid_save(missing_clue))
 app.finish_dialogue();await process_frame
 assert(game.rewind.use(game))
 app.make_map();app.show_battle()
 assert(game.Workshop.ingots(game)==stock and not app.world.has_node("FieldArmory"))
 assert(game.Armory.nearby(game,tile).is_empty() and not game.Supply.owns(game,game.at(Vector2i(2,2)),"tempered_sword"))

func verify_editor(app,index: int):
 app.show_campaign_editor("title")
 var editor=app.campaign_editor
 editor.draft.load_roads_between_template();editor.selected=index;editor.active_tab=1;editor.rebuild()
 var panel=VBoxContainer.new();root.add_child(panel)
 var level=editor.draft.data.chapters[index].level
 editor.selected_site_scene=level.site_scenes.find_custom(func(site):return site.id=="quay_armory")
 editor.build_tile_dialogue(panel,level)
 var price=panel.find_child("EditorArmoryPrice",true,false)
 assert(price!=null and price.value==1)
 price.value=3
 var item=panel.find_child("EditorArmoryItem1",true,false)
 assert(item.get_selected_metadata()=="longbow")
 panel.find_child("EditorAddArmoryOffer",true,false).pressed.emit();await process_frame
 var imported=Draft.new();assert(imported.decode(editor.draft.encode()).is_empty())
 var shop=Rules.Armory.sites(imported.compile().content.chapters[index])[0].armory
 assert(shop.price==3 and shop.items.size()==4)
 var reddeep=editor.draft.index_for("chapter_10")
 var reddeep_level=editor.draft.data.chapters[reddeep].level
 editor.selected=reddeep
 editor.selected_site_scene=reddeep_level.site_scenes.find_custom(func(site):return site.id=="night_shift_armory")
 editor.build_tile_dialogue(panel,reddeep_level)
 var clue=panel.find_child("EditorArmoryClue",true,false)
 assert(clue!=null and clue.get_selected_metadata()=="smelters_pay_plate")
 var concealed=reddeep_level.site_scenes[editor.selected_site_scene]
 clue.select(0);clue.item_selected.emit(0)
 assert(not concealed.has(Rules.Winch.DISCOVER_FROM))
 for item_index in clue.item_count:
  if clue.get_item_metadata(item_index)!="smelters_pay_plate":continue
  clue.select(item_index);clue.item_selected.emit(item_index)
 assert(imported.decode(editor.draft.encode()).is_empty())
 assert(Rules.Armory.sites(imported.compile().content.chapters[reddeep])[0][Rules.Winch.DISCOVER_FROM]=="smelters_pay_plate")
 panel.free()
