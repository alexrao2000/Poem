extends Node

const Draft=preload("res://scripts/campaign_draft.gd")
const Rules=preload("res://scripts/rules.gd")
const EnemyModels=preload("res://scripts/revised_enemy_models.gd")
const Commanders=preload("res://scripts/commanders.gd")
const CELL=192
const POSES=["idle","idle","advance","advance","windup","strike","hit","down"]
const TIMES=[.10,.62,.18,.68,.82,.60,.66,.93]
const DIRECTIONS=["south","west","east","north"]
const ANGLES=[PI,PI*.59,-PI*.59,0.]
var output
var destination=""
var failed=false
var studio: SubViewport
var lens: Camera3D

func _ready():
 var names=PackedStringArray()
 for profile in Commanders.profiles.values()+Commanders.charter_portraits.values()+Commanders.storybook_profiles.values():
  names.append(profile.id)
 if OS.has_feature("web"):
  JavaScriptBridge.eval("window.poemSpriteOutput = {sheets:[], errors:[], finished:false, current:'loading'}")
  output=JavaScriptBridge.get_interface("poemSpriteOutput")
  var requested=JavaScriptBridge.eval("new URL(window.location.href).searchParams.get('officers')")
  if requested is String and not requested.is_empty():names=requested.split(",")
 else:
  if DisplayServer.get_name()=="headless":
   push_error("This sprite studio needs a renderer. Use a standalone web export for offscreen capture.")
   get_tree().quit(1)
   return
  var args=OS.get_cmdline_user_args()
  var path=args[0] if not args.is_empty() else "res://build/review/commander-sprite-bake"
  destination=ProjectSettings.globalize_path(path)
  if not args.is_empty() and args.size()>1:names=args.slice(1)
  if DirAccess.make_dir_recursive_absolute(destination)!=OK:
   push_error("Cannot write sprite sheets to "+destination)
   get_tree().quit(1)
   return
 await render(names)
 if output!=null:output.finished=true
 else:get_tree().quit(1 if failed else 0)

func fail(message: String):
 failed=true
 if output!=null:output.errors.push(message)
 else:push_error(message)

func render(names: PackedStringArray):
 var draft=Draft.new()
 var models=EnemyModels.new()
 studio=SubViewport.new();studio.size=Vector2i(CELL,CELL);studio.transparent_bg=true;studio.own_world_3d=true
 studio.render_target_update_mode=SubViewport.UPDATE_ALWAYS;studio.msaa_3d=Viewport.MSAA_4X
 add_child(studio)
 var environment=Environment.new()
 environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 environment.ambient_light_color=Color("e6edfc")
 environment.ambient_light_energy=.78
 var daylight=WorldEnvironment.new();daylight.environment=environment;studio.add_child(daylight)
 var subjects=Node3D.new();studio.add_child(subjects)
 var key=DirectionalLight3D.new()
 key.rotation_degrees=Vector3(-51,-28,0);studio.add_child(key)
 var fill=DirectionalLight3D.new()
 fill.rotation_degrees=Vector3(-16,143,0);fill.light_energy=.82;studio.add_child(fill)
 lens=Camera3D.new();lens.projection=Camera3D.PROJECTION_ORTHOGONAL;studio.add_child(lens)
 var remaining=names.duplicate()
 for template in ["load_storybook_template","load_binders_folio_template","load_roads_between_template"]:
  draft.call(template)
  var game=Rules.new(draft.compile(false).content)
  for chapter in game.content.chapters.size():
   game.chapter=chapter;game.start_battle()
   for unit in game.living("enemy"):
    var profile=Commanders.portrait_profile(unit)
    if profile.get("id","") not in remaining:continue
    remaining.erase(profile.id)
    if output!=null:output.current=profile.id
    var actor=models.build(subjects,unit,Vector3.ZERO,true)
    if actor==null or actor.model.get_meta("company_art","")!=profile.id:
     fail("Missing rig for "+unit.name)
     if actor!=null:actor.queue_free()
     continue
    var result=await render_unit(actor,unit)
    if not result.is_empty():write_sheet(profile.id,unit,result)
    actor.queue_free();await get_tree().process_frame
   if remaining.is_empty():break
  if remaining.is_empty():break
 if not remaining.is_empty():fail("Unknown commanders "+", ".join(remaining))

func write_sheet(id: String,unit: Dictionary,result: Dictionary):
 if output!=null:
  var entry=JavaScriptBridge.create_object("Object")
  entry.id=id
  entry.image=Marshalls.raw_to_base64(result.sheet.save_png_to_buffer())
  entry.frames=JSON.stringify(result.frames)
  entry.job=unit.job;entry.item=unit.item;entry.name=unit.name
  output.sheets.push(entry)
  return
 if result.sheet.save_png(destination.path_join(id+".png"))!=OK:
  fail("Could not write the sprite sheet for "+id);return
 var metadata=FileAccess.open(destination.path_join(id+".json"),FileAccess.WRITE)
 if metadata==null:
  fail("Could not write frame coordinates for "+id);return
 metadata.store_string(JSON.stringify({"frames":result.frames,"job":unit.job,"item":unit.item,"name":unit.name},"  ")+"\n")

func render_unit(actor,unit: Dictionary) -> Dictionary:
 var mounted=unit.job=="Rider"
 lens.size=(4.55 if mounted else 3.35)*CELL/128.0
 var center=Vector3.UP*(1.35 if mounted else .99)
 lens.position=center+Vector3(0,2.4,8);lens.look_at(center)
 var ground=Vector2i(lens.unproject_position(Vector3.ZERO).round())
 var sheet=Image.create(CELL*POSES.size(),CELL*DIRECTIONS.size(),false,Image.FORMAT_RGBA8)
 var records=[]
 for facing in DIRECTIONS.size():
  actor.rotation.y=ANGLES[facing]
  for column in POSES.size():
   var pose=POSES[column]
   if column in [4,5]:
    if unit.job=="Warden":pose="cast_windup" if column==4 else "cast"
    elif unit.item=="javelin":pose="throw_windup" if column==4 else "throw"
   actor.pose(pose,1.)
   var motion=actor.model.get_node("CompanyPortraitArt").motion
   var clip=actor.player.assigned_animation
   actor.player.stop(true)
   actor.player.play(clip,0);actor.player.advance(0)
   actor.player.seek(lerpf(motion.start,motion.end,TIMES[column]),true);actor.player.pause()
   motion.held_progress=TIMES[column]
   if mounted and pose=="advance":actor.mount.set_clock(TIMES[column]*TAU)
   actor.refresh_skeleton()
   await RenderingServer.frame_post_draw
   var frame=studio.get_texture().get_image()
   if frame==null:
    fail("No viewport data for "+unit.name)
    return {}
   frame.convert(Image.FORMAT_RGBA8)
   if frame.get_used_rect().get_area()<64:
    fail("Empty frame for %s / %d / %s"%[unit.name,facing,pose])
    return {}
   var origin=Vector2i(column,facing)*CELL
   sheet.blit_rect(frame,Rect2i(0,0,CELL,CELL),origin)
   var bounds=frame.get_used_rect().expand(ground).grow(1).intersection(Rect2i(0,0,CELL,CELL))
   var rectangle=Rect2i(bounds.position+origin,bounds.size)
   var pivot=ground-bounds.position
   var record={"rect":[rectangle.position.x,rectangle.position.y,rectangle.size.x,rectangle.size.y],"pivot_px":[pivot.x,pivot.y]}
   if mounted:
    var columns:Array[int]=[]
    var lowest=-1
    for y in range(bounds.end.y-1,bounds.position.y-1,-1):
     if lowest>=0 and lowest-y>6:break
     for x in range(bounds.position.x,bounds.end.x):
      if frame.get_pixel(x,y).a>=.4:
       if lowest<0:lowest=y
       columns.append(x-bounds.position.x)
    if not columns.is_empty():
     columns.sort()
     record.hoof_span_px=[columns[roundi((columns.size()-1)*.03)],columns[roundi((columns.size()-1)*.97)]]
   if column==5 and (unit.weapon in ["bow","staff"] or unit.item=="javelin"):
    var source=Vector2i(lens.unproject_position(actor.socket_position("projectile")).round())-ground
    record.release_px=[source.x,source.y]
   records.append(record)
 return {"sheet":sheet,"frames":records}
