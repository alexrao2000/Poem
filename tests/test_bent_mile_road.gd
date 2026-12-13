extends SceneTree

const Draft=preload("res://scripts/campaign_draft.gd")
const Rules=preload("res://scripts/rules.gd")
const Road=preload("res://scripts/bent_mile_road.gd")
const Backdrop=preload("res://scripts/dialogue_backdrop.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Tactics=preload("res://scripts/tactics.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
const PREVIOUS="31348fdf74e986cce0188cf85c6d54528b22660e2dbabe3ef9ea3850a2bc1548"
const BEFORE_JORY_VISIT="fc9e0e81497319892b6cde58c65ce647839e51479f3366d772493586bbae3d95"

func _initialize():call_deferred("run")

func run():
 var app=load("res://main.tscn").instantiate()
 app.settings_path=""
 app.save_path=Shutdown.fixture_save("bent-mile","POEM_BENT_MILE_TEST_WORKSPACE")
 root.add_child(app);await process_frame
 var draft=Draft.new();draft.load_roads_between_template()
 var index=draft.index_for("bent_mile")
 var portable=Draft.new();assert(portable.decode(draft.encode()).is_empty() and portable.playtest_problem(index).is_empty())
 assert(portable.compile().content.chapters[index].field_setting=="bent_mile")
 var canon=app.roads_between_campaign()
 var game=Rules.new(canon.content);game.chapter=index;game.trials.flags.supply_raids=true;game.start_battle()
 var checkpoint=game.save_data("battle").duplicate(true);checkpoint.campaign_id=PREVIOUS
 assert(game.restore_save(checkpoint)=="battle" and game.trials.flags.supply_raids)
 assert(Road.gate_site(game).tile==Vector2i(8,3) and game.terrain(Vector2i(8,3))=="p")
 app.game=game;app.story=canon.story;app.scenery.batching_enabled=false;app.make_map()
 var gate=app.world.get_node("BentMileToll")
 assert(gate.position==Vector3(8,0,3) and not app.world.has_node("KingsroadHoist"))
 assert(app.world.has_node("BentMileWeighShed/ScaleBeam") and app.world.find_children("FlourWagon*","Node3D",false,false).size()==2)
 assert(app.world.has_node("EastWeighShed/ScaleBeam"))
 assert(app.world.has_node("SupplyPost_west_flour_shed/Sacks"))
 assert(app.lighting_state().horizon==Color("bbafa3"))
 var near=app.scenery.combat_context(game,{"x":7,"y":4},{"x":8,"y":4})
 var distant=app.scenery.combat_context(game,{"x":1,"y":6},{"x":2,"y":6})
 assert(near.has("bent_mile_gate_x") and not distant.has("bent_mile_gate_x"))
 for context in [near,distant]:
  var stage=Node3D.new();root.add_child(stage)
  app.scenery.battle_landscape(stage,Vector3(35,0,0),context)
  assert(stage.has_node("BentMileToll/RaisedTollBoom")==context.has("bent_mile_gate_x"))
  assert(stage.has_node("BentMileWeighShed/ScaleBeam") and stage.has_node("FlourWagon/RoadCart"))
  assert(stage.get_node("ArenaGround").material_override.get_shader_parameter("rain_soaked"))
  stage.free()
 var east=app.scenery.combat_context(game,{"x":22,"y":5},{"x":24,"y":4})
 var east_stage=Node3D.new();root.add_child(east_stage)
 app.scenery.battle_landscape(east_stage,Vector3.ZERO,east)
 assert(east_stage.has_node("EastWeighShed/ScaleBeam"))
 east_stage.free()
 var painting=Backdrop.location_texture(game.info(),index,"opening")
 assert(painting.resource_path.ends_with("bent-mile-road.webp") and painting.get_size()==Vector2(1672,941))
 app.show_dialogue(canon.story.chapters[index].opening,func():pass)
 await process_frame
 assert(app.ui.find_child("DialogueBackdrop",true,false).artwork==painting)
 verify_east_road(canon,draft)
 await verify_carters_yard(app,canon,portable)
 verify_cooling_sheds(app,canon,portable)
 verify_jory_visit(canon,index,draft.index_for("kiln"))
 await Shutdown.dispose(app)
 print("PASS: the Bent Mile uses its original toll road painting, positions a raised boom at the playable gate, shares the weigh shed and wagons with the close-up, and accepts the previous supply-raid save")
 quit()

func verify_east_road(canon: Dictionary,draft):
 var game=Rules.new(canon.content)
 var plank=Vector2i(22,8)
 var chest=Vector2i(24,9)
 var wagon_exit=Vector2i(34,5)
 var opened_at_needle=game.Outcomes.token(draft.index_for("needle"),"assessment_receipts")
 var planner=Tactics.new()
 for claim in [true,false]:
  assert(Debug.start(game,"bent_east_warrants",Rules.DEFAULT_COMBAT_SEED) and game.Rain.active(game))
  assert(game.board_size()==Vector2i(35,20) and wagon_exit in game.Evac.points(game))
  var nell=game.at(Vector2i(21,8))
  var site=game.Raids.sites(game.info())[0]
  assert(game.reachable(nell,game.occupied_tiles(),20).get(chest)==4)
  game.story_seen.erase(opened_at_needle)
  assert(game.terrain(plank)=="~" and game.reachable(nell,game.occupied_tiles(),20).get(chest)==12)
  game.story_seen.append(opened_at_needle)
  assert(game.terrain(plank)=="=" and plank in game.movement_path(nell,chest))
  if claim:
   assert(game.move_unit(nell,chest) and game.Treasure.open_chest(game,nell,site))
   assert(game.Treasure.bonus_ingots(game)==2)
  game.begin_enemy_phase();game.next_player_turn()
  game.begin_enemy_phase()
  assert(game.at(Vector2i(28,6)).name=="East warrant escort")
  var porter=game.living("enemy").filter(func(unit):return unit.name==site.chest.keeper)[0]
  if claim:
   assert(planner.plan(game,porter).action!="chest_raid")
  else:
   var loaded=Rules.new(canon.content)
   while game.turn<=8 and game.Raids.state(game,site)!="escaped":
    var order=planner.plan(game,porter)
    planner.apply_plan(game,porter,order)
    if game.Raids.state(game,site)=="carried":
     assert(loaded.import_code(game.export_code("battle"))=="battle" and loaded.Raids.state(loaded,site)=="carried")
    game.next_player_turn();game.begin_enemy_phase()
   assert(game.Raids.state(game,site)=="escaped" and not game.units.has(porter))
   assert(game.Treasure.bonus_ingots(game)==0)
  var published=game.Outcomes.lines(canon.story,draft.index_for("kiln"),"opening",game.story_seen)
  assert(published.any(func(line):return line.text.contains("three letters"))==claim)
  assert(published.any(func(line):return line.text.contains("east drying floor"))!=claim)
 print("PASS: the receipts open a four-move route during rain, the east escort arrives on phase four, and the chest can be opened or carried off the eastern road")

func verify_carters_yard(app,canon: Dictionary,draft):
 var needle=draft.index_for("needle")
 var bent=draft.index_for("bent_mile")
 var token=Rules.Outcomes.token(needle,"lockhouse_book")
 var deployment=Debug.CARTERS_COMPANY.duplicate()
 for protected in [false,true]:
  var campaign=Rules.new(canon.content)
  assert(Debug.start(campaign,"needle_lockhouses",Rules.DEFAULT_COMBAT_SEED))
  var sable=campaign.at(Vector2i(15,16))
  if protected:sable.x=17;sable.y=16
  var bailiff=campaign.living("enemy").filter(func(unit):return unit.name=="Tailrace keeper")[0]
  bailiff.x=17;bailiff.y=18
  campaign.phase="enemy"
  var first=campaign.next_player_turn().filter(func(update):return update.id=="lockhouse_book")[0]
  assert(first.status==("moving" if protected else "taken"))
  if protected:
   sable.x=18
   campaign.phase="enemy"
   var arrived=campaign.next_player_turn().filter(func(update):return update.id=="lockhouse_book")[0]
   assert(arrived.status=="safe" and arrived.to==Vector2i(19,17))
  for enemy in campaign.living("enemy"):enemy.hp=0
  campaign.enemy_waves.clear()
  var leader=campaign.living("player").filter(func(unit):return unit.id=="lyra")[0]
  leader.x=campaign.objective_position().x;leader.y=campaign.objective_position().y
  assert(campaign.result()=="victory" and campaign.finish_chapter() and campaign.chapter==bent)
  var approach=campaign.forward_approach(campaign.info(),campaign.story_seen)
  assert(not approach.is_empty()==protected)
  var lines=Rules.Outcomes.lines(canon.story,bent,"opening",campaign.story_seen)
  assert(lines.any(func(line):return line.text.contains("its latch"))==protected)
  if not protected:continue
  assert(token in campaign.story_seen)
  assert(draft.compile().content.chapters[bent].forward_approach==approach)
  assert(Debug.start(campaign,"bent_carters_yard",Rules.DEFAULT_COMBAT_SEED))
  assert(campaign.deployment_slots()==deployment)
  app.game=campaign;app.story=canon.story;app.show_formation();await process_frame
  var before=campaign.save_data("camp").duplicate(true)
  var board=app.ui.find_child("FormationBoard",true,false)
  var button=app.ui.find_child("FormationForwardApproach",true,false)
  var shed=Vector2i(5,9)
  assert(button.text=="Carters’ yard" and not board.preview_rules.reachable(board.preview_rules.at(Vector2i(1,6))).has(shed))
  button.button_pressed=true
  assert(board.start_tiles.slice(4).map(Rules.Winch.point)==[Vector2i(5,10),Vector2i(7,10)])
  assert(campaign.save_data("camp")==before)
  app.ui.find_child("ApplyFormation",true,false).pressed.emit()
  assert(campaign.forward_deployment);campaign.start_battle()
  assert(campaign.at(Vector2i(1,4)).id=="lyra" and campaign.at(Vector2i(7,10)).id=="recruit_meret")
  sable=campaign.at(Vector2i(5,10))
  assert(campaign.reachable(sable)[shed]==1 and campaign.move_unit(sable,shed) and campaign.wait_unit(sable))
  var store=campaign.pending_site_scenes().filter(func(site):return site.id=="west_flour_shed")[0]
  campaign.complete_site_scene(store)
  assert(campaign.SupplyPosts.state(campaign,store)=="secured")
  var reopened=Rules.new(canon.content)
  assert(reopened.import_code(campaign.export_code("battle"))=="battle" and reopened.forward_deployment and reopened.at(shed).id=="recruit_sable")
  var meret=reopened.at(Vector2i(7,10))
  var kit=reopened.Civilians.active(reopened).filter(func(site):return site.id=="flour_sampler")[0]
  assert(reopened.move_unit(meret,Vector2i(7,9)) and reopened.Civilians.near(reopened,"player",reopened.Civilians.position(reopened,kit)))
  assert(reopened.rewind.use(reopened) and reopened.at(Vector2i(5,10)).id=="recruit_sable")
  var field=Node3D.new();root.add_child(field);Road.map(app.scenery,field,reopened)
  assert(field.has_node("CartersWicket/OpenWicket/NerisRibbon"));field.free()
 print("PASS: Neri’s route to shelter earns the Carters’ yard, his detention leaves the ordinary formation, and the two-slot deployment secures the flour on turn one")

func verify_cooling_sheds(app,canon: Dictionary,draft):
 var bent=draft.index_for("bent_mile");var kiln=draft.index_for("kiln")
 var game=Rules.new(canon.content);game.chapter=bent;game.start_battle()
 var board_tile=Road.tally_board_tile(game.info())
 assert(board_tile==Vector2i(17,17) and game.terrain(board_tile)=="p")
 var board=game.site_events_at(board_tile)[0]
 var token=game.site_scene_token(board)
 assert(not game.site_scene_seen(board))
 assert(Rules.forward_approaches(game.content.chapters[kiln],game.story_seen).is_empty())
 var east=Vector2i(18,17)
 var context=app.scenery.combat_context(game,{"x":board_tile.x,"y":board_tile.y},{"x":east.x,"y":east.y})
 var stage=Node3D.new();root.add_child(stage)
 app.scenery.battle_landscape(stage,Vector3.ZERO,context)
 assert(stage.get_node("CartersTallyBoard").find_children("ChalkStroke*","MeshInstance3D",false,false).size()==2)
 stage.free()
 var visitor=game.living("player")[0];visitor.x=16;visitor.y=17
 assert(game.move_unit(visitor,board_tile) and game.wait_unit(visitor) and game.pending_site_scenes().has(board))
 assert(game.site_scene_lines(board)==board.lines)
 game.complete_site_scene(board)
 assert(token in game.story_seen and game.site_events_at(board_tile).is_empty())
 var save=game.export_code("battle")
 var restored=Rules.new(canon.content);assert(restored.import_code(save)=="battle" and token in restored.story_seen)
 for enemy in restored.living("enemy"):enemy.hp=0
 restored.enemy_waves.clear()
 assert(restored.result()=="victory" and restored.finish_chapter() and restored.chapter==kiln)
 assert(Rules.Outcomes.lines(canon.story,kiln,"opening",restored.story_seen).any(func(line):return line.text.contains("empty barrow")))
 var approaches=Rules.forward_approaches(restored.info(),restored.story_seen)
 assert(approaches.size()==1 and approaches[0].token==token and approaches[0].name=="Cooling Sheds")
 var alternate=Rules.Outcomes.token(bent,"@safe_conduct_east_bridge_bow")
 restored.story_seen.append(alternate)
 assert(Rules.forward_approaches(restored.info(),restored.story_seen).size()==2)
 var ordinary=restored.deployment_tiles().duplicate()
 restored.forward_deployment=true;restored.forward_approach_token=token
 assert(restored.deployment_tiles().slice(0,4)==ordinary.slice(0,4))
 assert(restored.deployment_tiles().slice(4).map(Rules.Winch.point)==[Vector2i(17,16),Vector2i(18,16)])
 restored.start_battle()
 var flank=restored.at(Vector2i(18,16))
 assert(flank!=null and flank.team=="player" and restored.reachable(flank,restored.occupied_tiles(),8).has(Vector2i(21,16)))
 var packed=Rules.new(draft.compile().content)
 assert(packed.import_code(restored.export_code("battle"))=="battle" and packed.forward_approach_token==token)
 print("PASS: visiting the tally board opens a two-slot flank at Kiln Court, preserves the Stokers’ yard and transfers through battle saves and the campaign editor")

func verify_jory_visit(canon: Dictionary,bent: int,kiln: int):
 var game=Rules.new(canon.content)
 game.chapter=bent
 game.trials.flags.tactical_rewind=true
 game.start_battle()
 var tile=Road.tally_board_tile(game.info())
 var recruit=game.roster.filter(func(unit):return unit.id=="recruit_jory")[0]
 var replaced=game.living("player")[1]
 game.deployed[game.deployed.find(replaced.id)]=recruit.id
 game.units[game.units.find(replaced)]=game.battle_copy(recruit,tile)
 game.rewind.begin_phase(game)
 var save=game.save_data("battle")
 save.campaign_id=BEFORE_JORY_VISIT
 save.rewind.opening.campaign_id=BEFORE_JORY_VISIT
 var restored=Rules.new(canon.content)
 assert(restored.restore_save(save)=="battle" and restored.at(tile).id==recruit.id)
 assert(restored.rewind.opening.campaign_id==canon.content.authoring_signature)
 var board=restored.site_events_at(tile)[0]
 assert(restored.wait_unit(restored.at(tile)) and restored.pending_site_scenes().has(board))
 var lines=restored.site_scene_lines(board)
 assert(lines==board.personal_visit.lines and lines[1].speaker==recruit.id and lines[1].expression=="concerned")
 restored.complete_site_scene(board)
 var approaches=Rules.forward_approaches(restored.content.chapters[kiln],restored.story_seen)
 assert(approaches.size()==1 and approaches[0].token==restored.site_scene_token(board))
 assert(approaches[0].positions.map(Rules.Winch.point)==[Vector2i(17,16),Vector2i(18,16)])
 assert(restored.rewind.use(restored) and not restored.site_scene_seen(board) and not restored.at(tile).acted)
 print("PASS: Jory’s personal visit opens the same Cooling Sheds flank and survives Phase Recall from a previous release’s save")
