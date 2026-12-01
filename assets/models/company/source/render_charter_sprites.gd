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
const ACTION_TIMING={
 "recruit_sable":[165,120,135],"recruit_meret":[180,180,105],
 "recruit_jory":[100,105,150],"recruit_tem":[215,90,140],
 "recruit_linnet":[225,165,105],"recruit_arden":[105,85,155]
}
const STRIDE_TIMING={
 "recruit_sable":[174,174],"recruit_meret":[135,145],"recruit_jory":[100,110],
 "recruit_tem":[112,124],"recruit_linnet":[155,165],"recruit_arden":[125,120]
}
const CELL=128
var app
var studio: SubViewport
var lens: Camera3D

func _initialize():
 call_deferred("render_company","--index-only" in OS.get_cmdline_user_args())

func index_pose(image: Image,origin: Vector2i,pivot: Vector2i,mounted: bool) -> Dictionary:
 var bounds=image.get_used_rect().expand(pivot).grow(1).intersection(Rect2i(0,0,CELL,CELL))
 var rect=Rect2i(bounds.position+origin,bounds.size)
 var anchor=pivot-bounds.position
 var frame={"rect":[rect.position.x,rect.position.y,rect.size.x,rect.size.y],"pivot_px":[anchor.x,anchor.y]}
 if mounted:
  var columns:Array[int]=[]
  var lowest=-1
  for y in range(bounds.end.y-1,bounds.position.y-1,-1):
   if lowest>=0 and lowest-y>6:break
   for x in range(bounds.position.x,bounds.end.x):
    if image.get_pixel(x,y).a>=.4:
     if lowest<0:lowest=y
     columns.append(x-bounds.position.x)
  columns.sort()
  frame.hoof_span_px=[columns[roundi((columns.size()-1)*.03)],columns[roundi((columns.size()-1)*.97)]]
 return frame

func index_clips(id: String) -> Dictionary:
 var clips={}
 for state in STATES:
  clips[state]={}
  for row in DIRECTIONS.size():
   var indices=[]
   for index in STATES[state]:indices.append(row*POSES.size()+index)
   var durations=ACTION_TIMING[id] if state=="act" else STRIDE_TIMING[id] if state=="move" else DURATIONS[state]
   clips[state][DIRECTIONS[row]]={"frames":indices,"duration_ms":durations,"loop":state in ["idle","move"],"cues":[{"frame_index":1,"name":"contact"}] if state=="act" else []}
 return clips

func write_catalog(catalog: Dictionary):
 var file=FileAccess.open("res://charter_visuals.json",FileAccess.WRITE)
 file.store_string(JSON.stringify(catalog,"  ")+"\n");file.close()


func render_company(index_only: bool):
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
 var saved_sources={}
 if index_only:saved_sources=JSON.parse_string(FileAccess.get_file_as_string("res://charter_visuals.json")).sources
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
  var path="assets/sprites/"+unit.id+".png"
  if index_only:
   sheet=Image.load_from_file(ProjectSettings.globalize_path("res://"+path))
   if sheet==null or sheet.get_size()!=Vector2i(POSES.size(),DIRECTIONS.size())*CELL or FileAccess.get_sha256("res://"+path)!=saved_sources.get(path,""):
    push_error("Unexpected source atlas for "+unit.id);quit(1);return
  var frames=[]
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
    var origin=Vector2i(col,row)*CELL
    var frame: Image
    if index_only:frame=sheet.get_region(Rect2i(origin,Vector2i.ONE*CELL))
    else:
     RenderingServer.force_draw(false)
     frame=studio.get_texture().get_image();frame.convert(Image.FORMAT_RGBA8)
     sheet.blit_rect(frame,Rect2i(0,0,CELL,CELL),origin)
    if frame.get_used_rect().get_area()<64:push_error("Empty sprite for %s / %d / %s"%[unit.id,row,pose]);quit(1);return
    var ground=Vector2i(lens.unproject_position(Vector3.ZERO).round())
    var metadata=index_pose(frame,origin,ground,mounted)
    if col==5 and (unit.weapon in ["bow","staff"] or unit.item=="javelin"):
     var socket=Vector2i(lens.unproject_position(actor.socket_position("projectile")).round())
     metadata.release_px=[socket.x-ground.x,socket.y-ground.y]
    frames.append(metadata)
  if not index_only and sheet.save_png("res://"+path)!=OK:quit(1);return
  catalog.sources[path]=FileAccess.get_sha256("res://"+path)
  catalog.assets.append({"id":"recruit."+unit.id,"kind":"map_unit","texture":path,"source_pixel_scale":.57 if mounted else .52,"logical_frame_px":[64,64],"frames":frames,"clips":index_clips(unit.id)})
  studio.remove_child(actor);actor.free()
 write_catalog(catalog)
 print("PASS: indexed six combat outfits and 192 directional map poses")
 quit()
