extends Node
# Fit the whole rotating outfit inside the space beside its controls. Sample
# procedural actions once so replaying a pose does not pump the camera; retain
# live expansion for cloth, interrupted transitions and optional imported rigs.

const Actor=preload("res://scripts/fighter_actor.gd")
const Imported=preload("res://scripts/imported_fighter.gd")
var actor: Node3D
var camera: Camera3D
var controls: Control
var geometry=[]
var skinned_geometry=[]
var radius=0.0
var low=INF
var high=-INF
var last_rect=Rect2()
var last_size=Vector2.ZERO
var zoom=1.0
var dragging=false
var face_height=1.8
var close_up=false
var hint: Label

func configure(subject: Node3D,view: Camera3D,panel: Control,poses: Array,sample_all_imported=true):
 actor=subject;camera=view;controls=panel
 for mesh in actor.find_children("*","MeshInstance3D",true,false):
  if mesh.mesh==null:continue
  var skin_bounds=preload("res://scripts/skinned_bounds.gd").new()
  if skin_bounds.configure(mesh):
   skinned_geometry.append([mesh,skin_bounds]);continue
  var corners=[];var box=mesh.mesh.get_aabb()
  for index in range(8):corners.append(box.get_endpoint(index))
  geometry.append([mesh,corners,mesh.mesh])
 if actor is Actor:
  for key in poses:
   actor.pose("idle",1).custom_step(1)
   if key=="critical_strike":actor.pose("critical_windup",1).custom_step(1)
   if key=="critical_throw":actor.pose("critical_throw_windup",1).custom_step(1)
   var motion=actor.pose("strike" if key=="critical_strike" else "throw" if key=="critical_throw" else key,1)
   for step in range(4):
    motion.custom_step(.25);actor.apply_constraints();measure()
  if "advance" in poses:
   var saved_phase=actor.gait_phase
   actor.pose("advance",1).custom_step(1)
   var stride=Actor.MountStride.LENGTH if actor.mounted else Actor.Stride.ROBE_LENGTH if actor.kind in ["magic","staff"] else Actor.Stride.LENGTH
   for step in range(16):actor.advance_stride(stride*actor.global_basis.z.length()/16.0);actor.apply_constraints();measure()
   actor.gait_phase=saved_phase
  actor.pose("idle",1).custom_step(1);actor.apply_constraints()
 elif actor is Imported:
  # Imported mesh AABBs describe the rest pose, not the animated silhouette.
  for key in actor.poses.keys() if sample_all_imported else poses:
   if not actor.poses.has(key):continue
   var mapping=actor.poses[key]
   # Pose listeners enable fitted hands, throws and flourishes. Sampling only
   # the clip would miss those silhouettes and expand the camera during replay.
   if key=="critical_strike":actor.pose("critical_windup",.01)
   if key=="critical_throw":actor.pose("critical_throw_windup",.01)
   var motion=actor.pose("strike" if key=="critical_strike" else "throw" if key=="critical_throw" else key,.01);motion.kill()
   actor.player.get_animation(mapping.clip).loop_mode=Animation.LOOP_NONE
   actor.player.play(mapping.clip,0)
   for step in range(9):
    actor.player.seek(lerpf(mapping.from,mapping.to,float(step)/8),true,true)
    actor.player.pause()
    actor.refresh_skeleton()
    measure()
  actor.pose("idle",.01)
 measure()
 radius+=.08;low-=.08;high+=.08
 face_height=actor.socket_position("gaze").y-actor.global_position.y if actor.has_method("socket_position") else high-.2
 reframe()

func measure() -> bool:
 var before=Vector3(radius,low,high)
 var inverse=actor.global_transform.affine_inverse()
 for entry in geometry:
  var mesh=entry[0]
  if not is_instance_valid(mesh) or not mesh.visible:continue
  if entry[2]!=mesh.mesh:
   entry[1].clear();entry[2]=mesh.mesh
   for index in range(8):entry[1].append(mesh.mesh.get_aabb().get_endpoint(index))
  var local=inverse*mesh.global_transform
  for point in entry[1]:
   var vertex=local*point
   radius=maxf(radius,Vector2(vertex.x,vertex.z).length())
   low=minf(low,vertex.y);high=maxf(high,vertex.y)
 for entry in skinned_geometry:
  if not is_instance_valid(entry[0]) or not entry[0].visible:continue
  for vertex in entry[1].points(actor):
   radius=maxf(radius,Vector2(vertex.x,vertex.z).length())
   low=minf(low,vertex.y);high=maxf(high,vertex.y)
 return before!=Vector3(radius,low,high)

func clear_rect() -> Rect2:
 var size=camera.get_viewport().get_visible_rect().size
 var left=controls.get_global_rect().end.x+28
 return Rect2(left,28,maxf(64,size.x-left-28),maxf(64,size.y-56))

func set_close_up(enabled: bool):
 close_up=enabled
 zoom=1.0
 reframe()

func reframe():
 var size=camera.get_viewport().get_visible_rect().size
 var area=clear_rect();last_size=size;last_rect=controls.get_global_rect()
 camera.projection=Camera3D.PROJECTION_PERSPECTIVE;camera.keep_aspect=Camera3D.KEEP_HEIGHT;camera.fov=35;camera.v_offset=0
 # The full envelope accounts for weapons and falls. A steady portrait frame
 # uses the standing eye line so those excursions do not shrink the face.
 var frame_low=face_height-.79 if close_up else low
 var frame_high=face_height+.44 if close_up else high
 var frame_radius=.46 if close_up else radius
 var center_height=(frame_low+frame_high)*.5
 var center=actor.global_position+Vector3(0,center_height,0)
 var backward=Vector3(0,.10,1).normalized()
 camera.position=center+backward;camera.look_at(center)
 var inverse=camera.global_basis.inverse()
 var focal=size.y/(2*tan(deg_to_rad(camera.fov)*.5))
 var shift=area.get_center().x-size.x*.5
 var distance=1.0
 for x in [-frame_radius,frame_radius]:
  for y in [frame_low,frame_high]:
   for z in [-frame_radius,frame_radius]:
    var point=inverse*Vector3(x,y-center_height,z)
    distance=maxf(distance,point.z+absf(point.x*focal+shift*point.z)/(area.size.x*.5))
    distance=maxf(distance,point.z+absf(point.y*focal)/(area.size.y*.5))
 distance*=zoom
 center.y=lerpf(center.y,actor.global_position.y+face_height-.1,clampf((1.0-zoom)/.4,0,1))
 camera.position=center+backward*distance
 camera.h_offset=-shift*distance/focal
 if is_instance_valid(hint):
  var host_size=hint.get_parent().size
  hint.position=Vector2(area.position.x,host_size.y-25);hint.size=Vector2(maxf(0,host_size.x-area.position.x-28),20)

func _process(_delta):
 if not is_instance_valid(actor) or not is_instance_valid(controls):return
 var expanded=measure()
 if expanded or last_size!=camera.get_viewport().get_visible_rect().size or last_rect!=controls.get_global_rect():reframe()

func add_hint(parent: Control):
 hint=Label.new();hint.name="PreviewHint";hint.mouse_filter=Control.MOUSE_FILTER_IGNORE
 hint.text="Drag: turn · Scroll: zoom · Double-click: fit";hint.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 hint.add_theme_font_size_override("font_size",14);hint.add_theme_color_override("font_color",Color("f4e7c6"))
 hint.add_theme_color_override("font_outline_color",Color("253342"));hint.add_theme_constant_override("outline_size",3)
 parent.add_child(hint);reframe()

func change_zoom(factor: float):
 zoom=clampf(zoom*factor,.6,1.3)
 reframe()

func fit_view():
 zoom=1.0;dragging=false
 reframe()

func _unhandled_input(event):
 if not is_instance_valid(actor) or not is_instance_valid(controls) or not actor.is_visible_in_tree():return
 if event is InputEventKey and event.pressed and not (event.ctrl_pressed or event.meta_pressed or event.alt_pressed):
  match event.keycode:
   KEY_EQUAL,KEY_PLUS,KEY_KP_ADD:change_zoom(.88)
   KEY_MINUS,KEY_KP_SUBTRACT:change_zoom(1.0/.88)
   KEY_HOME,KEY_0,KEY_KP_0:fit_view()
   _:return
  get_viewport().set_input_as_handled()
  return
 if not event is InputEventMouseButton or not event.pressed or not clear_rect().has_point(event.position):return
 if event.button_index==MOUSE_BUTTON_LEFT:
  if event.double_click:fit_view()
  else:dragging=true
 elif event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
  change_zoom(.88 if event.button_index==MOUSE_BUTTON_WHEEL_UP else 1.0/.88)
 else:return
 get_viewport().set_input_as_handled()

func _input(event):
 if not dragging:return
 if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and not event.pressed:
  dragging=false;get_viewport().set_input_as_handled()
 elif event is InputEventMouseMotion:
  if (event.button_mask & MOUSE_BUTTON_MASK_LEFT)==0:dragging=false;return
  actor.rotation.y=wrapf(actor.rotation.y+event.relative.x*.009,-PI,PI)
  get_viewport().set_input_as_handled()

func _notification(what):
 if what==NOTIFICATION_APPLICATION_FOCUS_OUT:dragging=false

func _exit_tree():
 if is_instance_valid(hint):hint.queue_free()
