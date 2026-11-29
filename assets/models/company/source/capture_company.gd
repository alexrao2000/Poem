extends SceneTree
## Capture the visible company from the installed model builder in native Godot.
const Shutdown=preload("res://tests/helpers/game_shutdown.gd")
const Commanders=preload("res://scripts/commanders.gd")

func _initialize():call_deferred("run")
func run():
 var args=OS.get_cmdline_user_args()
 if args.is_empty():quit(1);return
 var out=args[0];DirAccess.make_dir_recursive_absolute(out)
 root.size=Vector2i(900,640)
 var app=load("res://main.tscn").instantiate()
 app.settings_path="";app.save_path=out.path_join("unused.json")
 root.add_child(app);await process_frame
 app.preferences.values.character_models="revised"
 app.prepare_stage_preview({"environment":"village"})
 app.canvas.hide()
 var roster=app.game.roster.duplicate(true)
 for legacy in app.game.content.legacy_recruits:
  var recruit=legacy.unit.duplicate(true)
  app.game.initialize_recruit(recruit);roster.append(recruit)
 var requests=args.slice(1)
 var shots={}
 for unit in roster:
  unit.team="player"
  shots[unit.id]=unit
 if "--variants" in requests:
  requests.remove_at(requests.find("--variants"))
  append_variants(app,roster,shots)
 for id in shots:
  if requests.is_empty() or id in requests:await capture(app,shots[id],out.path_join(id+".png"))
 print("PASS: native portraits from the installed battle builder")
 await Shutdown.dispose(app)
 quit()

func append_variants(app,roster: Array,shots: Dictionary):
 for unit in roster:
  for promotion in app.game.promotions.filter(func(p):return p.base==unit.job):
   shots[unit.id+"_"+promotion.id]=unit.merged({"promotion":promotion.id},true)
 var templates={}
 for job in app.revised_enemies.weapons:
  var example=roster.filter(func(unit):return unit.job==job)[0].duplicate(true)
  example.team="enemy"
  example.id="imperial_"+job.to_lower()
  templates[job]=example
  shots[example.id]=example
 for title in Commanders.profiles:
  var commander=Commanders.profiles[title]
  shots[commander.id]=templates[commander.job].merged({"id":commander.id,"name":title,"boss":true},true)

func capture(app,unit: Dictionary,path: String):
 var actor=app.make_fighter(unit,Vector3(35,0,0))
 assert(actor.model.has_meta("company_art"),unit.id)
 var mounted=unit.job=="Rider"
 actor.rotation.y=PI-(.68 if mounted else .16)
 actor.pose("idle",.02);await create_timer(.11).timeout
 actor.player.pause();actor.refresh_skeleton()
 var aim=actor.socket_position("gaze")-Vector3.UP*(.76 if mounted else .27)
 app.camera.projection=Camera3D.PROJECTION_PERSPECTIVE
 app.camera.h_offset=0;app.camera.v_offset=0
 app.camera.global_position=aim+Vector3(.21,.09,5.45 if mounted else 2.68)
 app.camera.look_at(aim);app.camera.fov=25.5
 await process_frame
 RenderingServer.force_draw(false)
 root.get_texture().get_image().save_png(path)
 actor.queue_free();await process_frame
