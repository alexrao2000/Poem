extends SceneTree
## Render the playable class rig, gear, and portrait outfit onto a transparent map sheet.
const Draft=preload("res://scripts/campaign_draft.gd")
const Rules=preload("res://scripts/rules.gd")
const DIRECTIONS=["south","west","east","north"]
const ANGLES=[PI,PI*.59,-PI*.59,0.]
const POSES=["idle","idle","advance","advance","windup","strike","hit","down"]
const TIMES=[.12,.65,.18,.68,.82,.60,.66,.93]
const STATES={"idle":[0,1],"move":[2,3],"act":[4,5,0],"hurt":[6],"defeated":[7]}
const DURATIONS={"idle":[360,360],"move":[145,145],"act":[135,125,110],"hurt":[220],"defeated":[330]}
const CELL=128
var app
var studio: SubViewport
var lens: Camera3D

func _initialize():call_deferred("render_company")

func render_company():
 var draft=Draft.new();draft.load_roads_between_template()
 var game=Rules.new(draft.compile(false).content)
 app=load("res://main.tscn").instantiate()
 app.save_path="";app.settings_path="";root.add_child(app)
 app.preferences.values.character_models="revised"
 studio=SubViewport.new();studio.size=Vector2i(CELL,CELL);studio.transparent_bg=true;studio.own_world_3d=true
 studio.render_target_update_mode=SubViewport.UPDATE_ALWAYS
 studio.msaa_3d=Viewport.MSAA_4X;root.add_child(studio)
 var key=DirectionalLight3D.new();studio.add_child(key);key.rotation_degrees=Vector3(-51,-28,0)
 var fill=DirectionalLight3D.new();studio.add_child(fill);fill.rotation_degrees=Vector3(-16,143,0);fill.light_energy=.82
 lens=Camera3D.new();studio.add_child(lens);lens.projection=Camera3D.PROJECTION_ORTHOGONAL
 var catalog={"schema_version":1,"assets":[],"sources":{}}
 for unit in game.roster:
  if not app.CharterArt.cast.has(unit.id):continue
  unit.team="player"
  var actor=app.make_fighter(unit,Vector3.ZERO)
  if actor.get("model")==null or actor.model.get_meta("company_art","")!=unit.id:
   push_error("Missing combat outfit for "+unit.id);quit(1);return
  actor.reparent(studio,false)
  await process_frame
  await process_frame
  var mounted=unit.job=="Rider"
  lens.size=4.55 if mounted else 3.35
  var center=Vector3.UP*(1.35 if mounted else .99)
  lens.position=center+Vector3(0,2.4,8);lens.look_at(center)
  var sheet=Image.create(CELL*POSES.size(),CELL*4,false,Image.FORMAT_RGBA8)
  var frames=[];var clips={}
  for state in STATES:clips[state]={}
  for row in 4:
   actor.rotation.y=ANGLES[row]
   for col in POSES.size():
    var pose=POSES[col]
    if col in [4,5]:
     if unit.job=="Warden":pose="cast_windup" if col==4 else "cast"
     elif unit.item=="javelin":pose="throw_windup" if col==4 else "throw"
    actor.pose(pose,1.)
    var motion=actor.model.get_node("CompanyPortraitArt").motion
    var clip=actor.player.assigned_animation
    actor.player.stop(true)
    actor.player.play(clip,0);actor.player.advance(0)
    actor.player.seek(lerpf(motion.start,motion.end,TIMES[col]),true);actor.player.pause()
    motion.held_progress=TIMES[col]
    if mounted and pose=="advance":actor.mount.set_clock(TIMES[col]*TAU)
    actor.refresh_skeleton()
    await process_frame
    await process_frame
    RenderingServer.force_draw(false)
    var frame=studio.get_texture().get_image();frame.convert(Image.FORMAT_RGBA8)
    if frame.get_used_rect().get_area()<64:push_error("Empty sprite for %s / %d / %s"%[unit.id,row,pose]);quit(1);return
    sheet.blit_rect(frame,Rect2i(0,0,CELL,CELL),Vector2i(col,row)*CELL)
    var ground=lens.unproject_position(Vector3.ZERO)
    frames.append({"rect":[col*CELL,row*CELL,CELL,CELL],"pivot_px":[roundi(ground.x),roundi(ground.y)]})
   for state in STATES:
    var indices=[]
    for index in STATES[state]:indices.append(row*POSES.size()+index)
    clips[state][DIRECTIONS[row]]={"frames":indices,"duration_ms":DURATIONS[state],"loop":state in ["idle","move"],"cues":[{"frame_index":1,"name":"contact"}] if state=="act" else []}
  var path="assets/sprites/"+unit.id+".png"
  if sheet.save_png("res://"+path)!=OK:quit(1);return
  catalog.sources[path]=FileAccess.get_sha256("res://"+path)
  catalog.assets.append({"id":"recruit."+unit.id,"kind":"map_unit","texture":path,"source_pixel_scale":.57 if mounted else .52,"logical_frame_px":[64,64],"frames":frames,"clips":clips})
  studio.remove_child(actor);actor.free()
 var file=FileAccess.open("res://charter_visuals.json",FileAccess.WRITE)
 file.store_string(JSON.stringify(catalog,"  ")+"\n");file.close()
 print("PASS: rendered six combat outfits and 192 directional map poses")
 quit()
