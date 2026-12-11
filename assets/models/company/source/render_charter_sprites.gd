extends Node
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
const BASE_CELL=128
const KNIGHT_LANCE_CELL=192
var app
var studio: SubViewport
var lens: Camera3D
var web_output
var selected_sheets=PackedStringArray()
var cell=BASE_CELL

func _ready():
 call_deferred("run")

func run():
 var args=OS.get_cmdline_user_args()
 var index_only="--index-only" in args
 var advanced="--promotions" in args
 var on_foot="--on-foot" in args
 if OS.has_feature("web"):
  advanced=JavaScriptBridge.eval("new URL(window.location.href).searchParams.get('wardrobe') !== 'base'")
  on_foot=JavaScriptBridge.eval("new URL(window.location.href).searchParams.get('stance') === 'foot'")
  JavaScriptBridge.eval("window.poemSpriteOutput = {sheets:[], errors:[], finished:false, current:'loading'}")
  web_output=JavaScriptBridge.get_interface("poemSpriteOutput")
  var requested=JavaScriptBridge.eval("new URL(window.location.href).searchParams.get('officers')")
  if requested is String and not requested.is_empty():selected_sheets=requested.split(",")
 elif DisplayServer.get_name()=="headless" and not index_only:
  push_error("The sprite studio needs a renderer. Use an offscreen web export or pass --index-only.")
  get_tree().quit(1);return
 var error=await render_company(index_only,advanced,on_foot)
 if web_output!=null:
  if not error.is_empty():web_output.errors.push(error)
  web_output.finished=true
 else:
  if not error.is_empty():push_error(error)
  get_tree().quit(0 if error.is_empty() else 1)

func index_pose(image: Image,origin: Vector2i,pivot: Vector2i,mounted: bool) -> Dictionary:
 var bounds=image.get_used_rect().expand(pivot).grow(1).intersection(Rect2i(0,0,cell,cell))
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

func index_clips(id: String,on_foot: bool) -> Dictionary:
 var clips={}
 for state in STATES:
  clips[state]={}
  for row in DIRECTIONS.size():
   var indices=[]
   for index in STATES[state]:indices.append(row*POSES.size()+index)
   var durations=ACTION_TIMING[id] if state=="act" else STRIDE_TIMING[id] if state=="move" else DURATIONS[state]
   if on_foot and state=="act":durations=[145,110,135]
   if on_foot and state=="move":durations=[145,152]
   clips[state][DIRECTIONS[row]]={"frames":indices,"duration_ms":durations,"loop":state in ["idle","move"],"cues":[{"frame_index":1,"name":"contact"}] if state=="act" else []}
 return clips

func render_company(index_only: bool,advanced: bool,on_foot: bool) -> String:
 var draft=Draft.new();draft.load_roads_between_template()
 var game=Rules.new(draft.compile(false).content)
 app=load("res://main.tscn").instantiate()
 app.save_path="user://charter_sprite_studio.json";app.settings_path="";add_child(app);app.hide()
 app.preferences.values.character_models="revised"
 studio=SubViewport.new();studio.size=Vector2i(cell,cell);studio.transparent_bg=true;studio.own_world_3d=true
 studio.render_target_update_mode=SubViewport.UPDATE_ALWAYS
 studio.msaa_3d=Viewport.MSAA_4X;add_child(studio)
 var key=DirectionalLight3D.new();studio.add_child(key);key.rotation_degrees=Vector3(-51,-28,0)
 var fill=DirectionalLight3D.new();studio.add_child(fill);fill.rotation_degrees=Vector3(-16,143,0);fill.light_energy=.82
 lens=Camera3D.new();studio.add_child(lens);lens.projection=Camera3D.PROJECTION_ORTHOGONAL
 var catalog={"schema_version":1,"assets":[],"sources":{}}
 var catalog_path="res://charter_promotions.json" if advanced else "res://charter_visuals.json"
 var folder="assets/sprites/charter-promotions" if advanced else "assets/sprites"
 if on_foot:
  catalog_path="res://charter_on_foot.json"
  folder="assets/sprites/charter-on-foot"
 var saved_sources={}
 if index_only:saved_sources=JSON.parse_string(FileAccess.get_file_as_string(catalog_path)).sources
 if web_output==null and not index_only:
  if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://"+folder))!=OK:return "Could not create a sprite folder."
 var outfits=[]
 for recruit in game.roster:
  if not app.CharterArt.cast.has(recruit.id):continue
  if on_foot and recruit.job!="Rider":continue
  var paths=game.promotion_options(recruit).map(func(path):return path.id) if advanced or on_foot else [""]
  if on_foot:paths.push_front("")
  for path in paths:
   var outfit=recruit.merged({"team":"player","promotion":path},true)
   if on_foot:outfit.dismounted=true
   outfits.append(outfit)
 for unit in outfits:
  var promoted=not unit.promotion.is_empty()
  var key_name=unit.id+("_"+unit.promotion if promoted else "")+("_foot" if on_foot else "")
  if not selected_sheets.is_empty() and key_name not in selected_sheets:continue
  var long_lance=unit.id=="recruit_sable"
  cell=224 if advanced or on_foot else KNIGHT_LANCE_CELL if long_lance else BASE_CELL
  studio.size=Vector2i.ONE*cell
  if web_output!=null:web_output.current=key_name
  var actor=app.make_fighter(unit,Vector3.ZERO)
  if actor.get("model")==null or actor.model.get_meta("company_art","")!=unit.id:return "Missing combat outfit for "+key_name
  actor.reparent(studio,false)
  await get_tree().process_frame
  await get_tree().process_frame
  var mounted=game.Riding.mounted(unit)
  lens.size=(4.55 if mounted else 3.35)*float(cell)/BASE_CELL
  var center=Vector3.UP*(1.35 if mounted else .99)
  lens.position=center+Vector3(0,2.4,8);lens.look_at(center)
  var sheet=Image.create(cell*POSES.size(),cell*DIRECTIONS.size(),false,Image.FORMAT_RGBA8)
  var path=folder.path_join(key_name+".png")
  if index_only:
   sheet=Image.load_from_file(ProjectSettings.globalize_path("res://"+path))
   if sheet==null or sheet.get_size()!=Vector2i(POSES.size(),DIRECTIONS.size())*cell or FileAccess.get_sha256("res://"+path)!=saved_sources.get(path,""):
    return "Unexpected source atlas for "+key_name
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
    await get_tree().process_frame
    var origin=Vector2i(col,row)*cell
    var frame: Image
    if index_only:frame=sheet.get_region(Rect2i(origin,Vector2i.ONE*cell))
    else:
     await RenderingServer.frame_post_draw
     frame=studio.get_texture().get_image();frame.convert(Image.FORMAT_RGBA8)
     sheet.blit_rect(frame,Rect2i(0,0,cell,cell),origin)
    var bounds=frame.get_used_rect()
    if bounds.get_area()<64:return "Empty sprite for %s / %d / %s"%[key_name,row,pose]
    if (advanced or on_foot or long_lance) and not Rect2i(1,1,cell-2,cell-2).encloses(bounds):
     return "Cropped map sprite for %s / %d / %s"%[key_name,row,pose]
    var ground=Vector2i(lens.unproject_position(Vector3.ZERO).round())
    var metadata=index_pose(frame,origin,ground,mounted)
    if col==5 and (unit.weapon in ["bow","staff"] or unit.item=="javelin"):
     var socket=Vector2i(lens.unproject_position(actor.socket_position("projectile")).round())
     metadata.release_px=[socket.x-ground.x,socket.y-ground.y]
    frames.append(metadata)
  var visual_id="recruit."+unit.id+("."+unit.promotion if promoted else "")+(".foot" if on_foot else "")
  var asset={"id":visual_id,"kind":"map_unit","texture":path,"source_pixel_scale":.57 if mounted else .52,"logical_frame_px":[64,64],"frames":frames,"clips":index_clips(unit.id,on_foot)}
  if web_output!=null:
   var entry=JavaScriptBridge.create_object("Object")
   entry.id=key_name;entry.image=Marshalls.raw_to_base64(sheet.save_png_to_buffer())
   entry.frames=JSON.stringify(frames);asset.erase("frames");entry.asset=JSON.stringify(asset)
   web_output.sheets.push(entry)
  else:
   if not index_only and sheet.save_png("res://"+path)!=OK:return "Could not write "+path
   catalog.sources[path]=FileAccess.get_sha256("res://"+path)
   catalog.assets.append(asset)
  actor.queue_free();await get_tree().process_frame
 if web_output==null:
  var file=FileAccess.open(catalog_path,FileAccess.WRITE)
  if file==null:return "Could not write "+catalog_path
  file.store_string(JSON.stringify(catalog,"  ")+"\n")
  print("PASS: indexed %d Charter outfits with four facings"%catalog.assets.size())
 return ""
