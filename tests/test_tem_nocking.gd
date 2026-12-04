extends SceneTree

const Debug=preload("res://scripts/debug_experiments.gd")
const Imported=preload("res://scripts/imported_fighter.gd")
const Projectile=preload("res://scripts/combat_projectile.gd")
const Rules=preload("res://scripts/rules.gd")
const Shutdown=preload("helpers/game_shutdown.gd")

var app
var flights=0
var carried: Dictionary={}
var skipping=false
var watching=false

func _initialize():call_deferred("run")

func run():
 app=load("res://main.tscn").instantiate()
 app.settings_path="";app.save_path=""
 root.add_child(app);await process_frame
 app.preferences.values.character_models="revised";app.preferences.values.combat="all"
 app.game=Rules.new(app.roads_between_campaign().content)
 assert(Debug.start(app.game,"mill_quick_volley",1))
 var tem=app.game.at(Vector2i(7,7))
 for promotion in ["","sharpshooter","pathfinder"]:
  for heading in [PI*.5,-PI*.5]:check_fitted_arrow(tem,promotion,heading)
 for skip in [false,true]:
  skipping=skip
  assert(Debug.start(app.game,"mill_quick_volley",1))
  app.make_map();app.show_battle()
  app.stage.child_entered_tree.connect(check_flight)
  tem=app.game.at(Vector2i(7,7));var watch=app.game.at(Vector2i(9,7))
  var hp={tem.id:tem.hp,watch.id:watch.hp}
  var events=app.game.combat(tem,watch)
  var committed=app.game.save_data("battle")
  assert(events.size()==4 and tem.hp==13 and watch.hp==0)
  flights=0;carried.clear();watching=true;watch_reload()
  await app.cinematic(tem,watch,events,hp)
  watching=false
  assert(flights==(1 if skip else 4),"Skip %s: %d flights after loading arrows %s"%[skip,flights,carried.keys()])
  assert(carried.keys()==([0] if skip else [0,1,2]))
  assert(app.game.save_data("battle")==committed and app.world.visible and not app.stage.visible)
  assert(not app.stage.has_node("CombatProjectile"))
 await check_workshop(tem)
 await Shutdown.dispose(app)
 print("PASS: Tem’s three outfits keep the arrow in hand and seat it on the bow; the real four-arrow volley reloads three times and mid-reload skip preserves its result")
 quit()

func check_fitted_arrow(unit: Dictionary,promotion: String,heading: float):
 var sample=unit.duplicate(true);sample.promotion=promotion
 var actor=app.make_fighter(sample,Vector3(0,.4,0))
 assert(actor is Imported and actor.poses.has("nock"))
 actor.rotation.y=heading
 actor.aim_at(Vector3(signf(heading)*7,1.3,0))
 var bow=actor.equipment
 var rig=actor.model.get_node("Rig/Armature/Skeleton3D")
 var hand=BoneAttachment3D.new();hand.bone_idx=rig.find_bone("hand_l");rig.add_child(hand)
 bow.arms.refresh_attachments()
 actor.release_projectile()
 actor.pose("nock",.68)
 var clip=actor.poses.nock
 actor.player.play(clip.clip,0.0);actor.player.advance(0.0);actor.player.pause()
 var string_arrow=bow.get_node("Weapon/NockedArrow")
 for progress in [.0,.19,.27,.38,.5,.59,.68,.78,.83,.95,1.0]:
  actor.player.seek(clip.to*progress,true,true);actor.refresh_skeleton()
  var passing=progress>=bow.PICK_UP and progress<bow.SEAT_ARROW
  assert(bow.stock[0].visible==(progress<bow.PICK_UP))
  assert(bow.carried_arrow.visible==passing and string_arrow.visible==(progress>=bow.SEAT_ARROW))
  if passing:
   var nock=bow.carried_arrow.to_global(bow.ARROW_TAIL)
   assert(nock.distance_to(hand.to_global(bow.finger_pad))<.012)
   assert(bow.carried_arrow.to_global(Vector3(0,0,-.435)).y>actor.position.y+.18)
 bow.pose_finished("nock")
 assert(bow.next_arrow==1 and not bow.projectile_spent and string_arrow.visible)
 actor.free()

func watch_reload():
 while watching:
  await process_frame
  if not watching:return
  for actor in app.stage.get_children():
   if not actor is Imported or actor.pose_name!="nock":continue
   var bow=actor.equipment
   if not bow.carried_arrow.visible:continue
   carried[bow.next_arrow]=true
   if skipping:app.skip_combat=true

func check_flight(node):
 if not watching or not node is Projectile:return
 var archers=app.stage.get_children().filter(func(actor):return actor is Imported and actor.kind=="bow" and actor.pose_name=="strike")
 assert(archers.size()==1)
 var bow=archers[0].equipment
 assert(bow.next_arrow==flights and not bow.carried_arrow.visible and not bow.get_node("Weapon/NockedArrow").visible)
 flights+=1

func check_workshop(tem: Dictionary):
 app.show_model_view(tem,Callable(),{},"revised")
 await process_frame
 var choices=app.ui.find_child("PreviewAction",true,false) as OptionButton
 var action=-1
 for index in choices.item_count:
  if choices.get_item_metadata(index)=="nock":action=index;break
 assert(action>=0 and choices.get_item_text(action)=="Nock and shoot")
 var player=app.stage.get_node("PreviewActionPlayer")
 for _replay in 2:
  choices.select(action);choices.item_selected.emit(action)
  var grip=player.actor.equipment
  assert(grip.next_arrow==0 and grip.stock.all(func(arrow):return arrow.visible))
  await player.finished
  assert(grip.next_arrow==1 and grip.projectile_spent and not grip.carried_arrow.visible)
