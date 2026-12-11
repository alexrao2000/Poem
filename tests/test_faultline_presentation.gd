extends SceneTree

const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Rules=preload("res://scripts/rules.gd")
const Imported=preload("res://scripts/imported_fighter.gd")
const Shutdown=preload("helpers/game_shutdown.gd")

func _initialize():call_deferred("run")

func run():
 var app=load("res://main.tscn").instantiate()
 app.settings_path="";app.save_path=""
 root.add_child(app);await process_frame
 var content=app.roads_between_campaign()
 app.story=content.story
 app.preferences.values.character_models="revised"
 app.preferences.values.combat="all"
 for case in ["breaks","holds","survives"]:
  var game=Rules.new(content.content)
  assert(Debug.start(game,"mill_faultline",1 if case=="holds" else Rules.DEFAULT_COMBAT_SEED))
  app.game=game;app.make_map();app.show_battle()
  var mara=game.at(Vector2i(8,7))
  var watch=game.at(Vector2i(9,7))
  if case=="survives":assert(game.heal(game.at(Vector2i(7,7)),mara))
  var initial={mara.id:mara.hp,watch.id:watch.hp}
  var events=game.combat(mara,watch)
  var committed=game.save_data("battle").duplicate(true)
  var seen={"held":false,"recoil":false,"down":false,"flash":false}
  var inspect=func():
   var impact=app.stage.get_node_or_null("CombatImpact")
   for actor in app.stage.get_children():
    if not actor is Imported or actor.model.get_meta("company_art","")!="mara":continue
    assert(actor.equipment.equipped=="faultline_axe")
    seen.held=true
    seen.recoil=seen.recoil or actor.pose_name=="hit"
    seen.down=seen.down or actor.pose_name=="down"
   if impact!=null and is_instance_valid(impact.burst) and impact.burst.name=="FaultlineForks":
    seen.flash=true
    assert(impact.plane.global_position.distance_to(impact.global_position)>.25)
    assert(impact.amount.text==("11" if case=="breaks" else "12"))
  process_frame.connect(inspect)
  app.busy=true
  await app.cinematic(mara,watch,events,initial);await process_frame
  app.busy=false
  process_frame.disconnect(inspect)
  assert(seen.held and seen.flash==(case!="holds") and seen.recoil==(case!="holds") and seen.down==(case=="breaks"),str(seen))
  assert(app.world.visible and not app.stage.visible and game.save_data("battle")==committed)
  if case=="breaks":assert(game.DeathDoor.downed(mara))
  else:assert(mara.hp>0 and watch.hp==0)
 print("PASS: the revised Mara holds the same Faultline axe through a hit, a downing backfire and a survived backfire, with a separate blade flash and committed HP")
 await Shutdown.dispose(app)
 quit()
