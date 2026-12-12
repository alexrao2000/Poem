extends SceneTree
## Review the normal map-to-arena exchange for each Debug combat starter.

const Encounters=preload("res://scripts/debug_encounters.gd")
const Fighter=preload("res://scripts/imported_fighter.gd")
const Shutdown=preload("res://tests/helpers/game_shutdown.gd")
const SIZE=Vector2i(1152,720)
const REVIEW_SIZE=Vector2i(960,600)
const SAMPLE_SECONDS=1.0/24.0
var app
var output: String
var record_frames=false
var finished=false

func _initialize():call_deferred("run")

func run():
 var args=OS.get_cmdline_user_args()
 if args.is_empty() or DisplayServer.get_name()=="headless":
  push_error("Run with a display and pass -- <absolute output directory> [--frames] [starter ...].")
  quit(2)
  return
 var selection=Array(args.slice(1))
 record_frames="--frames" in selection
 selection.erase("--frames")
 var valid=Encounters.SCENES.map(func(scene):return scene.id)
 if not selection.all(func(id):return id in valid):
  push_error("Unknown combat starter. Choose from "+", ".join(valid))
  quit(2)
  return
 output=args[0]
 if DirAccess.make_dir_recursive_absolute(output)!=OK:
  push_error("Could not create the review directory: "+output)
  quit(2)
  return
 root.size=SIZE
 Engine.max_fps=48
 app=load("res://main.tscn").instantiate()
 app.settings_path=""
 app.save_path=output.path_join("review-save.json")
 root.add_child(app)
 await process_frame
 app.preferences.values.merge({"character_models":"revised","combat":"all","combat_speed":"normal","auto_end":false},true)
 var results=[]
 for scene in Encounters.SCENES:
  if not selection.is_empty() and scene.id not in selection:continue
  var record=await record_exchange(scene)
  if record.is_empty():
   await Shutdown.dispose(app)
   quit(1)
   return
  results.append(record)
 var report=FileAccess.open(output.path_join("review.json"),FileAccess.WRITE)
 if report==null:
  await Shutdown.dispose(app)
  quit(2)
  return
 report.store_string(JSON.stringify(results,"  ")+"\n")
 report.close()
 await Shutdown.dispose(app)
 print("PASS: ",results.size()," rendered campaign exchanges")
 quit()

func record_exchange(scene: Dictionary) -> Dictionary:
 var setup=Encounters.start(app.game,scene.id,309)
 if setup.is_empty():return {}
 var folder=output.path_join(scene.id)
 if DirAccess.make_dir_recursive_absolute(folder)!=OK:return {}
 app.selected=null
 app.target=null
 app.make_map()
 app.show_battle()
 var actor=app.game.units.filter(func(unit):return unit.id==setup.actor)[0]
 var target=app.game.units.filter(func(unit):return unit.id==setup.target)[0]
 var initial_hp=[actor.hp,target.hp]
 app.click_tile(app.game.pos(actor))
 if not setup.healing:
  app.click_tile(app.game.pos(target))
  if app.target!=target:return {}
 await process_frame
 RenderingServer.force_draw(false)
 var timestamps=[]
 var poses={}
 var return_time=-1.0
 var next_sample=0.0
 var start=Time.get_ticks_usec()
 var started=false
 finished=false
 while true:
  var elapsed=(Time.get_ticks_usec()-start)/1000000.0
  if elapsed>16.0:return {}
  if not started and elapsed>=.5:
   started=true
   play_exchange.call_deferred(setup.healing,app.game.pos(target))
  if finished and return_time<0:return_time=elapsed
  if return_time>=0 and elapsed>return_time+.45:break
  if elapsed>=next_sample:
   var phase=frame_phase(actor.id,started)
   var first_pose=not poses.has(phase)
   if record_frames or first_pose:
    RenderingServer.force_draw(false)
    var frame=root.get_texture().get_image()
    if save_frame(frame,folder,timestamps.size())!=OK:return {}
    if first_pose:poses[phase]=timestamps.size()
    timestamps.append(elapsed)
   next_sample=(floorf(elapsed/SAMPLE_SECONDS)+1)*SAMPLE_SECONDS
  await process_frame
 if not actor.acted or not app.world.visible or app.stage.visible or not poses.has("map") or not poses.has("arena"):
  push_error("Incomplete capture for "+str(scene.id)+": "+str(poses))
  return {}
 print("PASS: ",scene.id," / ",app.game.info().title," / ",poses.keys())
 return {"id":scene.id,"title":scene.title,"chapter":app.game.info().title,"weapon":actor.weapon,
  "hp_before":initial_hp,"hp_after":[actor.hp,target.hp],"frames":timestamps,"poses":poses}

func save_frame(frame: Image,folder: String,index: int) -> Error:
 if not record_frames:frame.resize(REVIEW_SIZE.x,REVIEW_SIZE.y,Image.INTERPOLATE_LANCZOS)
 return frame.save_jpg(folder.path_join("%05d.jpg"%index),.91 if record_frames else .82)

func play_exchange(healing: bool,target: Vector2i):
 if healing:await app.click_tile(target)
 else:await app.player_attack()
 finished=true

func frame_phase(id: String,started: bool) -> String:
 if not started:return "map"
 if not app.stage.visible:return "return" if finished else "transition"
 var healing=app.stage.get_node_or_null("CombatHeal")
 if healing!=null:return "blessing" if healing.has_arrived else "invocation"
 if app.stage.has_node("CombatProjectile"):return "flight"
 for unit in app.stage.get_children():
  if unit is not Fighter or unit.model.get_meta("character_identity","")!=id:continue
  return "arena" if unit.pose_name=="idle" else unit.pose_name
 return "transition"
