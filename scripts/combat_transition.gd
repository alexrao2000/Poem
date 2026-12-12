extends Control
# A radial veil follows the combatants through the tactical zoom and the reveal.
const INK=Color(.06,.10,.16)
const COOL_STREAK=Color(.72,.81,.84)
const WARM_STREAK=Color(.88,.81,.64)
const APERTURE_INNER=.17
const APERTURE_OUTER=.36
const STREAK_COUNT=28
const APPROACH_SECONDS=.32
const FRAMED_APERTURE=.58
const FRAMED_HOLD_SECONDS=.08
const APPROACH_COVER_SECONDS=.10
const ARENA_REVEAL_SECONDS=.26
const FOLIO_CUT=preload("res://assets/shaders/storybook-combat-cut.gdshader")
const COMBAT_APERTURE=preload("res://assets/shaders/combat-aperture.gdshader")
static var opening_mask: GradientTexture2D
var progress=0.0:
 set(value):progress=clampf(value,0,1);queue_redraw()
var focal_source: Callable
var subject_bounds_source: Callable
var motion: Tween
var map_snapshot: SubViewport
var map_frame: TextureRect
var captured_view_size=Vector2.ZERO
var captured_focus=Vector2.ZERO
var captured_subjects=Rect2()
var captured_image=Rect2()
var match_held_frame=false
var streaks=true
var revealing=false
var ink=INK
var cool_streak=COOL_STREAK
var warm_streak=WARM_STREAK

func configure(parent: Control,source=Callable(),horizon=Color.TRANSPARENT,subject_bounds=Callable(),folio=false,crossing: Dictionary={}):
 name="CombatTransition";mouse_filter=Control.MOUSE_FILTER_IGNORE;z_index=30
 parent.add_child(self);set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 focal_source=source
 subject_bounds_source=subject_bounds
 resized.connect(fit_held_frame)
 if folio:
  var paper=ShaderMaterial.new()
  paper.shader=FOLIO_CUT;material=paper
  paper.set_shader_parameter("crossing_pigment",crossing.get("pigment",Color(0,0,0,0)))
  paper.set_shader_parameter("crossing_lit",crossing.get("lit",false))
 set_horizon(horizon)

func set_horizon(horizon: Color):
 ink=INK.lerp(horizon.darkened(.81),.52) if horizon.a>0 else INK
 cool_streak=COOL_STREAK.lerp(horizon,.36) if horizon.a>0 else COOL_STREAK
 warm_streak=WARM_STREAK.lerp(horizon.lightened(.13),.28) if horizon.a>0 else WARM_STREAK
 queue_redraw()

func conceal(duration=.42,with_streaks=true) -> Tween:
 begin_conceal(with_streaks)
 motion.tween_property(self,"progress",1.0,duration)
 return motion

func conceal_framed(hold_open=false) -> Tween:
 begin_conceal(true)
 motion.tween_property(self,"progress",FRAMED_APERTURE,APPROACH_SECONDS)
 motion.tween_interval(FRAMED_HOLD_SECONDS)
 if not hold_open:motion.tween_property(self,"progress",1.0,APPROACH_COVER_SECONDS)
 return motion

func keep_scene_frame(camera: Camera3D,with_aperture: bool):
 # Render the outgoing scene once. Its texture stays visible while the main
 # camera draws the next scene underneath it.
 var view=camera.get_viewport()
 var still=SubViewport.new()
 still.name="TacticalCombatFrame"
 still.size=Vector2i(view.get_texture().get_size()).max(Vector2i(2,2))
 still.world_3d=camera.get_world_3d()
 still.positional_shadow_atlas_size=view.positional_shadow_atlas_size
 still.render_target_update_mode=SubViewport.UPDATE_ONCE
 still.gui_disable_input=true
 add_child(still)
 var shot=camera.duplicate(0) as Camera3D
 still.add_child(shot)
 shot.global_transform=camera.global_transform
 shot.make_current()
 captured_view_size=size.max(Vector2.ONE)
 captured_focus=projected_focus()
 captured_subjects=subject_bounds_source.call() if subject_bounds_source.is_valid() else Rect2()
 # Camera ownership changes during the hold, so continue to frame the map pair.
 focal_source=func():return captured_image.position+captured_focus*captured_image.size/captured_view_size
 subject_bounds_source=func():return Rect2(captured_image.position+captured_subjects.position*captured_image.size/captured_view_size,
  captured_subjects.size*captured_image.size/captured_view_size)
 map_snapshot=still
 fit_held_frame()
 await RenderingServer.frame_post_draw
 map_frame=TextureRect.new()
 map_frame.mouse_filter=Control.MOUSE_FILTER_IGNORE
 map_frame.texture=still.get_texture()
 map_frame.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 map_frame.stretch_mode=TextureRect.STRETCH_SCALE
 add_child(map_frame)
 map_frame.z_as_relative=false
 map_frame.z_index=0
 map_frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 # Keep the same sampling rectangle for the image, fighters and transition.
 # The opaque first frame also compiles the aperture before it opens.
 var aperture=ShaderMaterial.new()
 aperture.shader=COMBAT_APERTURE
 aperture.set_shader_parameter("frame_ink",ink)
 map_frame.material=aperture
 match_held_frame=with_aperture
 fit_held_frame()

static func retained_frame_rect(view: Vector2,source: Vector2,subjects: Rect2) -> Rect2:
 var factor=maxf(view.x/source.x,view.y/source.y)
 if subjects.has_area():
  var margin=Vector2(18,18)*(view/source).min(Vector2.ONE)
  var span=(view-2.0*margin).max(Vector2.ONE)
  factor=minf(factor,minf(span.x/subjects.size.x,span.y/subjects.size.y))
  var center=(view-source*factor)*.5
  return Rect2(center.clamp(margin-subjects.position*factor,view-margin-subjects.end*factor),source*factor)
 return Rect2((view-source*factor)*.5,source*factor)

func fit_held_frame():
 if not is_instance_valid(map_snapshot):return
 var view=size.max(Vector2.ONE)
 captured_image=retained_frame_rect(view,captured_view_size,captured_subjects)
 if is_instance_valid(map_frame):
  var origin=captured_image.position/view
  var span=captured_image.size/view
  map_frame.material.set_shader_parameter("frame_rect",Vector4(origin.x,origin.y,span.x,span.y))
 queue_redraw()

func close_map_frame():
 motion=create_tween()
 motion.tween_property(self,"progress",1.0,APPROACH_COVER_SECONDS)
 await motion.finished
 discard_map_frame()

func can_match_map_frame() -> bool:
 return is_instance_valid(map_frame) and match_held_frame

func reveal_through_frame(source: Callable,duration=ARENA_REVEAL_SECONDS,subject_span=Callable()):
 # Open the held image around the incoming scene's tracked focus.
 var outgoing=focal_source
 var start=projected_focus()/size.max(Vector2.ONE)
 var aperture=map_frame.material as ShaderMaterial
 aperture.set_shader_parameter("edge_color",cool_streak.lerp(warm_streak,.28))
 aperture.set_shader_parameter("focus",start)
 aperture.set_shader_parameter("subject_half_span",0.0)
 revealing=true;focal_source=source
 motion=create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
 motion.tween_method(open_arena_aperture.bind(aperture,outgoing,start,progress,subject_span),0.0,1.0,duration)
 await motion.finished
 discard_map_frame()

func open_arena_aperture(weight: float,aperture: ShaderMaterial,outgoing: Callable,start: Vector2,initial_shade: float,subject_span: Callable):
 if outgoing.is_valid():start=outgoing.call()/size.max(Vector2.ONE)
 var destination=projected_focus()/size.max(Vector2.ONE)
 aperture.set_shader_parameter("focus",start.lerp(destination,weight))
 if subject_span.is_valid():
  aperture.set_shader_parameter("subject_half_span",clampf(subject_span.call()/maxf(1.0,size.x),0.0,.42))
 aperture.set_shader_parameter("opening",weight)
 progress=initial_shade*(1.0-weight)

func discard_map_frame():
 if is_instance_valid(map_frame):map_frame.hide();map_frame.queue_free();map_frame=null
 if is_instance_valid(map_snapshot):map_snapshot.queue_free();map_snapshot=null
 match_held_frame=false

func begin_conceal(with_streaks: bool):
 if motion and motion.is_valid():motion.kill()
 revealing=false;streaks=with_streaks;progress=0
 motion=create_tween()

func reveal(duration=.22,source=Callable()) -> Tween:
 if motion and motion.is_valid():motion.kill()
 revealing=true;focal_source=source;progress=1
 motion=create_tween();motion.tween_property(self,"progress",0.0,duration)
 return motion

func cover_alpha() -> float:return smoothstep(.52,1.0,progress)

func shade_alpha() -> float:
 if revealing:return smoothstep(.03,.52,progress)*(1.0-cover_alpha())*.42
 return smoothstep(.08,.50,progress)*(1.0-cover_alpha())*.36

static func aperture_mask() -> GradientTexture2D:
 if opening_mask==null:
  var gradient=Gradient.new()
  gradient.offsets=PackedFloat32Array([0,APERTURE_INNER,.22,.31,APERTURE_OUTER,1])
  gradient.colors=PackedColorArray([Color(1,1,1,0),Color(1,1,1,0),Color(1,1,1,.18),Color(1,1,1,.82),Color.WHITE,Color.WHITE])
  opening_mask=GradientTexture2D.new()
  opening_mask.width=256;opening_mask.height=256
  opening_mask.fill=GradientTexture2D.FILL_RADIAL
  opening_mask.fill_from=Vector2(.5,.5);opening_mask.fill_to=Vector2(1,.5)
  opening_mask.gradient=gradient
 return opening_mask

func aperture_rect(projected: Vector2) -> Rect2:
 var center=projected-Vector2(0,size.y*.08)
 var far_edge=Vector2(maxf(center.x,size.x-center.x),maxf(center.y,size.y-center.y))
 var radius=maxf(size.y*3,far_edge.length()+1)
 var half=Vector2.ONE*radius
 return Rect2(center-half,half*2)

func projected_focus() -> Vector2:
 if not focal_source.is_valid():return size*.5
 var center: Vector2=focal_source.call()
 # The player's saved map view may be panned away from this exchange.
 if revealing:center=center.clamp(size*.10,size*.90)
 return center

func edge_streaks(center: Vector2,subjects: Rect2) -> Array:
 var opacity=smoothstep(.03,.26,progress)*(1.0-smoothstep(.54,.89,progress))
 if opacity<=0:return []
 var origin=(center-Vector2(0,size.y*.05)).clamp(size*.10,size*.90)
 var inset=subjects.grow(14.0)
 var trails=[]
 for i in range(STREAK_COUNT):
  var angle=i*TAU/STREAK_COUNT+.075*sin(i*2.7)
  var direction=Vector2(cos(angle),sin(angle))
  var normal=Vector2(-direction.y,direction.x)
  var corner=Vector2(size.x if direction.x>0 else 0.0,size.y if direction.y>0 else 0.0)
  var to_corner=(corner-origin).abs()
  var edge=minf(to_corner.x/maxf(absf(direction.x),.0001),to_corner.y/maxf(absf(direction.y),.0001))
  var start=edge*(.43+progress*progress*.68+float(i%5)*.04)
  if subjects.has_area():
   var outer=Vector2(inset.end.x if direction.x>0 else inset.position.x,inset.end.y if direction.y>0 else inset.position.y)
   start=maxf(start,(outer-origin).dot(direction))
  if start>=edge:continue
  var length=edge*(.31+float(i%4)*.045)
  var weight=clampf(edge*.006,1.5,4.2)*(1.0+float(i%3)*.18)
  var tip=origin+direction*start
  var shoulder=tip+direction*length*.56
  var tail=tip+direction*length
  var shape=PackedVector2Array([tip,shoulder-normal*weight,tail,shoulder+normal*weight])
  var tint=warm_streak if i%3==0 else cool_streak
  var bright=Color(tint,opacity*(.34 if i%3==0 else .27))
  var colors=PackedColorArray([Color(tint,0),bright,Color(tint,bright.a*.16),bright])
  trails.append([shape,colors])
 return trails

func _draw():
 if progress<=0:return
 var center=projected_focus()
 if material!=null:
  var focus=center.clamp(size*.08,size*.92)
  var half_open=.24
  if not revealing and subject_bounds_source.is_valid():
   var subjects: Rect2=subject_bounds_source.call()
   if subjects.has_area():
    half_open=maxf(half_open,maxf(absf(subjects.position.x-focus.x),absf(subjects.end.x-focus.x))/maxf(1.0,size.x)+.08)
  material.set_shader_parameter("progress",progress)
  material.set_shader_parameter("focus",focus/size.max(Vector2.ONE))
  material.set_shader_parameter("subject_width",half_open)
  draw_rect(Rect2(Vector2.ZERO,size),Color.WHITE)
  return
 var envelope=sin(progress*PI)
 if (streaks or revealing) and focal_source.is_valid():
  draw_texture_rect(aperture_mask(),aperture_rect(center),false,Color(ink,shade_alpha()))
 else:
  draw_rect(Rect2(Vector2.ZERO,size),Color(ink,envelope*.10))
 if streaks and not revealing:
  var subjects: Rect2=subject_bounds_source.call() if subject_bounds_source.is_valid() else Rect2()
  for trail in edge_streaks(center,subjects):
   draw_polygon(trail[0],trail[1])
 draw_rect(Rect2(Vector2.ZERO,size),Color(ink,cover_alpha()))
