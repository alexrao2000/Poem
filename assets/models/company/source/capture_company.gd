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
 if "--charter" in requests:
  requests.erase("--charter")
  var charter=load("res://scripts/rules.gd").new(app.roads_between_campaign().content)
  roster=charter.roster.filter(func(unit):return app.CharterArt.cast.has(unit.id))
 var shots={}
 var actions="--actions" in requests
 requests.erase("--actions")
 var full_body="--full-body" in requests
 requests.erase("--full-body")
 for unit in roster:
  unit.team="player"
  shots[unit.id]=unit
 if "--variants" in requests:
  requests.remove_at(requests.find("--variants"))
  append_variants(app,roster,shots)
 for id in shots:
  if requests.is_empty() or id in requests:
   var phases=["idle"]
   if actions:
    var unit=shots[id]
    if unit.job=="Warden":phases=["cast_windup","cast","recover"]
    elif unit.item=="javelin":phases=["throw_windup","throw","throw_recover"]
    else:phases=["windup","strike","recover"]
   for phase in phases:
    var filename=id+("_"+phase if actions else "")+".png"
    if not await capture(app,shots[id],out.path_join(filename),full_body,phase):
     await Shutdown.dispose(app)
     quit(1)
     return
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

func capture(app,unit: Dictionary,path: String,full_body: bool,phase: String) -> bool:
 var actor=app.make_fighter(unit,Vector3(35,0,0))
 if not actor.model.has_meta("company_art"):
  push_error("Could not load the portrait model for "+unit.id)
  actor.queue_free()
  return false
 var mounted=unit.job=="Rider"
 actor.rotation.y=PI-(.68 if mounted else .16) if phase=="idle" else PI*.72
 if phase=="idle":
  actor.pose("idle",.02);await create_timer(.11).timeout
 else:
  actor.pose(phase,0.7)
  var t=.62 if "windup" in phase else .48 if "recover" in phase else .70
  await create_timer(.7*t).timeout
 actor.player.pause();actor.refresh_skeleton()
 await process_frame
 var aim=actor.socket_position("gaze")-Vector3.UP*(.76 if mounted else .27)
 if full_body:aim=actor.global_position+Vector3.UP*(1.48 if mounted else 1.02)
 app.camera.projection=Camera3D.PROJECTION_PERSPECTIVE
 app.camera.h_offset=0;app.camera.v_offset=0
 var distance=7.30 if mounted and full_body else 5.70 if mounted else 5.4 if full_body else 2.68
 app.camera.global_position=aim+Vector3(.21,.09,distance)
 app.camera.look_at(aim);app.camera.fov=25.5
 await process_frame
 RenderingServer.force_draw(false)
 var saved=root.get_texture().get_image().save_png(path)
 actor.queue_free();await process_frame
 return saved==OK
