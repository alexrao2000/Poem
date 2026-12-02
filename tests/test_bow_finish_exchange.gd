extends SceneTree
const Projectile=preload("res://scripts/combat_projectile.gd")
const Finish=preload("res://scripts/combat_finish.gd")
const Imported=preload("res://scripts/imported_fighter.gd")
const Shutdown=preload("res://tests/helpers/game_shutdown.gd")
const ReactionHold=preload("helpers/reaction_hold.gd")
const HitStop=preload("res://scripts/combat_hit_stop.gd")
const Camera=preload("res://scripts/combat_camera.gd")
var app
var mode=""
var seen=0
var peak=0.0
var completed=0
var expected_critical=false
var attacks=0
var reactions=0
var critical_reactions=0
var long_flights=0
var range_tiles=2
var standard_flight=0.0
func _initialize():call_deferred("run")
func observe(node):
 if node is HitStop:
  await ReactionHold.verify(node,expected_critical)
  reactions+=1
  if expected_critical:critical_reactions+=1
  if mode=="skip_recoil":app.skip_combat=true
  return
 if node is Imported and mode=="skip_windup" and node.model.get_meta("character_identity","")=="sera":
  while is_instance_valid(node) and node.pose_name!="critical_windup":await process_frame
  assert(is_instance_valid(node));app.skip_combat=true;return
 if node is Projectile:
  await process_frame
  var attacker=app.stage.get_children().filter(func(value):return value is Imported and value.pose_name=="strike")[0]
  assert(attacker is Imported and attacker.pose_name=="strike")
  assert(attacker.player.assigned_animation=="BowRelease","Actual finishing attacks release their arrow before the settle")
  assert(attacker.model.get_node("Rig/Armature/Skeleton3D/WeaponHand/Bow").critical_prepared==expected_critical)
  var distance=absf(node.destination.x-node.origin.x)
  if standard_flight==0.0 and range_tiles==2:standard_flight=distance
  if range_tiles>2:
   var start=node.progress
   node.motion.pause();node.motion.custom_step(.10)
   var delta=node.progress-start
   var expected=.10/Camera.archery_flight_time(range_tiles,app.BOW_FLIGHT_TIME)
   assert(absf(delta-expected)<.012 and distance>standard_flight+.85,"Longbow travel %0.2fm vs %0.2fm, normalized step %0.3f vs %0.3f"%[distance,standard_flight,delta,expected])
   node.motion.play();long_flights+=1
  attacks+=1
  if mode=="skip_strike":app.skip_combat=true
  return
 if not node is Finish:return
 await process_frame
 var actors=app.stage.get_children().filter(func(value):return value is Imported and not value.is_queued_for_deletion())
 var winners=actors.filter(func(value):return value.pose_name=="victory_flourish")
 assert(winners.size()==1 and actors.any(func(value):return value.pose_name=="down"),"Only the surviving revised fighter flourishes")
 seen+=1;var winner=winners[0];var driver=winner.model.get_node("Rig/Armature/Skeleton3D/WeaponHand/Bow")
 assert(driver.projectile_spent and not driver.get_node("Weapon/NockedArrow").visible)
 if mode=="skip_flourish":app.skip_combat=true;return
 while winner.pose_name=="victory_flourish":
  peak=maxf(peak,driver.finish);await process_frame
 assert(winner.pose_name=="victory" and driver.finish==0 and driver.projectile_spent and not driver.get_node("Weapon/NockedArrow").visible,"The flourish settles into the existing quiet held pose")
 if mode=="skip_hold":app.skip_combat=true;return
 completed+=1
func run():
 app=load("res://main.tscn").instantiate();app.settings_path="";app.save_path="/private/tmp/poem-bow-finish-exchange.json";root.add_child(app);await process_frame
 app.preferences.values.character_models="revised";app.preferences.values.combat="all";app.game.start_battle();app.make_map();app.show_battle();app.stage.child_entered_tree.connect(observe)
 var foe=app.game.living("enemy")[0].duplicate(true);foe.job="Ranger";foe.weapon="bow";foe.item="longbow";foe.boss=false
 var cases=["sera","ari","faye","sera","ari","faye","counter","survive","skip_flourish","skip_hold","skip_windup","skip_strike","skip_recoil"]
 for index in range(cases.size()):
  mode=cases[index];seen=0;expected_critical=index%2==1 or mode in ["skip_windup","skip_strike","counter","skip_recoil"]
  var id=mode if index<6 else "sera";var a=app.game.roster.filter(func(value):return value.id==id)[0].duplicate(true);a.team="player";a.acted=false;a.moved=false;a.item="longbow" if index%2 else "scout_bow";a.hp=2;a.x=8;a.y=4
  if index<6:a.promotion=app.game.promotions.filter(func(value):return value.base==a.job)[index%2].id
  range_tiles=3 if index==1 else 2
  var b=foe.duplicate(true);b.x=a.x+range_tiles;b.y=4;b.hp=2;app.game.units=[a,b];app.refresh_pieces();app.busy=true
  var winner=b if mode=="counter" else a;var loser=a if mode=="counter" else b;loser.hp=1 if mode=="survive" else 0
  var saved=app.game.save_data("battle").duplicate(true);var rng=app.game.rng.state;var view=app.map_navigation.capture_view()
  var event={"actor":winner.id,"target":loser.id,"damage":2-loser.hp,"remaining":loser.hp,"hit":true,"crit":expected_critical}
  await app.cinematic(a,b,[event],{a.id:2,b.id:2});await process_frame
  assert(seen==(0 if mode in ["survive","skip_windup","skip_strike","skip_recoil"] else 1),"Finishing requires an actual resolved defeat")
  assert(app.game.save_data("battle")==saved and app.game.rng.state==rng and app.map_navigation.capture_view()==view,"Finishing/skip preserves resolved state, RNG and the exact map view")
  assert(app.world.visible and not app.stage.visible and not app.stage.has_node("CombatFinish") and not app.stage.has_node("CombatDefeat"),"Every exit cleans up transient finish effects")
  app.busy=false
 assert(attacks==12 and reactions==11 and critical_reactions==7 and long_flights==1)
 assert(peak>.8 and completed==7,"Normal player and enemy finishes traverse the weapon settle and held victory")
 await Shutdown.dispose(app);await process_frame
 print("PASS: six promoted revised bow victories, enemy counter victory, no finish on survival, critical preparation/strike and flourish/hold skipping, actual release clips, weapon settle, released-arrow hold and exact campaign/RNG/map restoration")
 quit()
