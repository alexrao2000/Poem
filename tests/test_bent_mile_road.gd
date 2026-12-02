extends SceneTree

const Draft=preload("res://scripts/campaign_draft.gd")
const Rules=preload("res://scripts/rules.gd")
const Road=preload("res://scripts/bent_mile_road.gd")
const Backdrop=preload("res://scripts/dialogue_backdrop.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
const PREVIOUS="31348fdf74e986cce0188cf85c6d54528b22660e2dbabe3ef9ea3850a2bc1548"

func _initialize():call_deferred("run")

func run():
 var app=load("res://main.tscn").instantiate()
 app.settings_path="";app.save_path="/private/tmp/poem-bent-mile-%d.json"%Time.get_ticks_usec()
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
 var painting=Backdrop.location_texture(game.info(),index,"opening")
 assert(painting.resource_path.ends_with("bent-mile-road.webp") and painting.get_size()==Vector2(1672,941))
 app.show_dialogue(canon.story.chapters[index].opening,func():pass)
 await process_frame
 assert(app.ui.find_child("DialogueBackdrop",true,false).artwork==painting)
 await Shutdown.dispose(app)
 print("PASS: the Bent Mile uses its original toll road painting, positions a raised boom at the playable gate, shares the weigh shed and wagons with the close-up, and accepts the previous supply-raid save")
 quit()
