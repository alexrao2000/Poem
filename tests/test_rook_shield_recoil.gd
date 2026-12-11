extends SceneTree

const Debug=preload("res://scripts/debug_experiments.gd")
const Imported=preload("res://scripts/imported_fighter.gd")
const Lance=preload("res://scripts/authored_lance.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
var observed={}

func _initialize():call_deferred("run")

func watch(node: Node):
 if not node is Imported:return
 await process_frame
 if not is_instance_valid(node) or node.model.get_meta("company_art","")!="rook":return
 while is_instance_valid(node) and not node.is_queued_for_deletion():
  observed[node.pose_name]=node.player.assigned_animation
  await process_frame

func run():
 var app=load("res://main.tscn").instantiate()
 app.settings_path="";app.save_path="/private/tmp/poem-rook-recoil-%d.json"%Time.get_ticks_usec()
 root.add_child(app);await process_frame
 app.preferences.values.character_models="revised";app.preferences.values.combat="all"
 for critical in [false,true]:
  var game=app.game
  assert(Debug.start(game,"stand_fast",77 if critical else 1))
  var rook=game.at(Vector2i(5,4));var foe=game.at(Vector2i(6,4))
  if critical:
   rook.promotion="bastion"
   assert(game.ready_equipment(foe,"tempered_sword"))
  app.make_map();app.show_battle();await process_frame
  app.stage.child_entered_tree.connect(watch)
  var opening_hp={rook.id:rook.hp,foe.id:foe.hp}
  var exchange=game.combat(rook,foe)
  assert(exchange.any(func(event):return event.target==rook.id and event.crit==critical and event.damage>0 and event.remaining>0))
  var state=game.save_data("battle").duplicate(true);var camera=app.map_navigation.capture_view()
  observed.clear();app.busy=true
  await app.cinematic(rook,foe,exchange,opening_hp);await process_frame
  assert(observed.get("guard")==Lance.ROOK_BRACE,str(observed))
  if critical:
   assert(observed.get("critical_stagger")==Lance.ROOK_CATCH and observed.get("critical_hit_recover")==Lance.ROOK_CATCH)
   assert(not observed.has("shield_hit"))
  else:
   assert(observed.get("shield_hit")==Lance.ROOK_RECOIL and observed.get("shield_recover")==Lance.ROOK_RECOIL)
  assert(game.save_data("battle")==state and app.map_navigation.capture_view()==camera)
  assert(app.world.visible and not app.stage.visible)
  app.stage.child_entered_tree.disconnect(watch)
  app.busy=false

 var rook=app.game.roster.filter(func(unit):return unit.id=="rook")[0]
 app.show_model_view(rook);await process_frame
 watch(app.preview_actor)
 var actions=app.stage.get_node("PreviewActionPlayer")
 for key in ["hit","critical_hit"]:
  observed.clear();actions.play(key);await actions.finished
  assert(observed.get("guard")==Lance.ROOK_BRACE and app.preview_actor.pose_name=="idle")
  assert(observed.get("shield_recover" if key=="hit" else "critical_hit_recover")== (Lance.ROOK_RECOIL if key=="hit" else Lance.ROOK_CATCH))
 app.close_model_view();await Shutdown.dispose(app)
 print("PASS: Rook braces before normal and critical counters, replays both recoveries in the model viewer, and returns to the exact resolved map state")
 quit()
