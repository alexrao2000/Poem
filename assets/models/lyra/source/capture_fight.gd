extends SceneTree
## Record the real first-chapter sprite, transition, sword exchange and map
## return. Pass --production to use the shipped campaign model selector.

const WIDTH=1440
const HEIGHT=900
const FRAME_LIMIT=480
const Shutdown=preload("res://tests/helpers/game_shutdown.gd")

var app: Node
var out: String
var frames: Array[float]=[]
var states={}
var complete=false
var bad=false
var production=false
var start_usec=0
var attack_usec=0
var recording: AudioEffectRecord
var audio_slot=-1

func _initialize():call_deferred("run")

func run():
 var args=OS.get_cmdline_user_args()
 if args.is_empty() or args.size()>2 or DisplayServer.get_name()=="headless":
  push_error("Run capture_fight.gd with a graphics display, an output directory and optionally --production.")
  quit(1);return
 out=args[0]
 production="--production" in args
 DirAccess.make_dir_recursive_absolute(out.path_join("frames"))
 root.size=Vector2i(WIDTH,HEIGHT)
 Engine.max_fps=30
 root.title="Poem · Lyra’s fight"
 app=load("res://main.tscn").instantiate();app.settings_path="";app.save_path=out.path_join("disposable-save.json")
 root.add_child(app);await process_frame
 if not production:
  var current=app.debug_vanguard.models.catalog.characters.lyra.duplicate(true)
  current.scene="res://assets/models/lyra/rebuild.tscn";current.supported_promotions=[]
  app.debug_vanguard.models.catalog.characters.lyra=current
 app.preferences.values.character_models="revised";app.preferences.values.combat="all";app.preferences.values.auto_end=false
 app.game.start_battle()
 var lyra=app.game.living("player").filter(func(unit):return unit.id=="lyra")[0]
 var enemy=app.game.living("enemy").filter(func(unit):return unit.get("weapon","") in ["axe","sword","lance"] and not unit.get("boss",false))[0]
 lyra.x=6;lyra.y=4;enemy.x=7;enemy.y=4
 app.make_map();app.show_battle()
 await create_timer(.25).timeout
 root.gui_release_focus()
 app.click_tile(app.game.pos(lyra));app.click_tile(app.game.pos(enemy))
 if app.target!=enemy:
  push_error("The scene failed to select a legal sword target.")
  quit(2);return
 await process_frame
 await process_frame
 var initial=[lyra.hp,enemy.hp]
 start_audio()
 start_usec=Time.get_ticks_usec()
 var attack_started=false
 var finished_at=-1.0
 for index in FRAME_LIMIT:
  var time=seconds()
  if time>.90 and not attack_started:
   attack_started=true;attack_usec=Time.get_ticks_usec()
   play.call_deferred()
  if attack_started and complete and finished_at<0:finished_at=time
  if finished_at>=0 and time>finished_at+.74:break
  capture_frame()
  if bad:break
  await process_frame
 finish_audio()
 var report={"frame_timestamps":frames,"states":states,"hp_before":initial,"hp_after":[lyra.hp,enemy.hp],
  "enemy":enemy.name,"production":production,"complete":complete,"chapter":app.game.info().title,"map_returned":app.world.visible and not app.stage.visible}
 state_report(report)
 var expected=["map_zoom","arena","windup","sword_strike","recovery","counter","map_return"]
 var ok=not bad and complete and report.map_returned and expected.all(func(key):return states.has(key))
 if ok:print("PASS: real map selection, sprite zoom, rebuilt Lyra, sword strike and map return")
 else:push_error("The fight capture did not reach every required stage: "+str(states))
 await Shutdown.dispose(app)
 quit(0 if ok else 3)

func seconds() -> float:
 return float(Time.get_ticks_usec()-start_usec)/1000000

func play():
 await app.player_attack()
 complete=true

func capture_frame():
 var index=frames.size()
 var time=seconds()
 var hero=app.stage.get_children().filter(func(node):
  var model=node.get("model")
  if not model is Node3D:return false
  return model.get_meta("company_art","")=="lyra" if production else model.get_meta("blender_rebuild",false))
 if attack_usec==0 and not states.has("map"):
  states.map=index
 if attack_usec>0 and not app.stage.visible and not states.has("arena") and time>.98 and not states.has("map_zoom"):
  states.map_zoom=index
 if app.stage.visible and not hero.is_empty():
  if not states.has("arena") and app.ui.has_node("CombatHUD"):states.arena=index
  if hero[0].pose_name=="windup" and not states.has("windup"):states.windup=index
  if hero[0].pose_name=="strike" and not states.has("sword_strike"):states.sword_strike=index
  if hero[0].pose_name=="recover" and not states.has("recovery"):states.recovery=index
  if states.has("recovery") and not states.has("counter"):
   for node in app.stage.get_children():
    if node!=hero[0] and node.get("pose_name")=="strike":states.counter=index
 if states.has("sword_strike") and app.world.visible and not app.stage.visible and not states.has("map_return"):
  states.map_return=index
 RenderingServer.force_draw(false)
 var frame=root.get_texture().get_image()
 if frame==null or frame.get_width()<640:
  bad=true;return
 var error=frame.save_jpg(out.path_join("frames/%05d.jpg"%index),.95)
 if error!=OK:bad=true
 frames.append(time)

func start_audio():
 recording=AudioEffectRecord.new()
 recording.format=AudioStreamWAV.FORMAT_16_BITS
 audio_slot=AudioServer.get_bus_effect_count(0)
 AudioServer.add_bus_effect(0,recording,audio_slot)
 recording.set_recording_active(true)

func finish_audio():
 recording.set_recording_active(false)
 var recorded=recording.get_recording()
 if recorded!=null and not recorded.data.is_empty():recorded.save_to_wav(out.path_join("fight-audio.wav"))
 AudioServer.remove_bus_effect(0,audio_slot)

func state_report(report):
 var file=FileAccess.open(out.path_join("fight.json"),FileAccess.WRITE)
 if file!=null:file.store_string(JSON.stringify(report,"  "))
