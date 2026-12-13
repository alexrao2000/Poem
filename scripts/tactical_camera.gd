extends RefCounted
# Orthographic navigation preserves the ground under the pointer when zooming.
# Bounds keep the board recoverable; stopping cancels every pending camera tween
# before cinematic ownership changes. This helper never changes simulation state.
const COMBAT_SIZE=5.0
const COMBAT_SIDE_VIEW=.71
const COMBAT_TURN_LIMIT=.48
const NARROW_MAP_WIDTH=1000.0
const NARROW_MAP_ASPECT=1.30

var camera: Camera3D
var board=Vector2i(14,10)
var eye_offset=Vector3.ZERO
var zoom_goal=16.0
var home_view: Dictionary
var company_view: Dictionary
var motion: Tween
var dragging=false
var drag_anchor=Vector3.ZERO

func configure(value: Camera3D,dimensions: Vector2i):
 stop();camera=value;board=dimensions;zoom_goal=camera.size
 eye_offset=camera.position-Vector3((board.x-1)*.5,0,(board.y-1)*.5)
 home_view=capture_view()
 company_view={}

static func needs_map_clearance(size: Vector2) -> bool:
 return size.x<maxf(NARROW_MAP_WIDTH,size.y*NARROW_MAP_ASPECT)

static func fit_home(view: Camera3D,dimensions: Vector2i,keep_hud_clear=true):
 var viewport=view.get_viewport().get_visible_rect()
 var margin=minf(20,minf(viewport.size.x,viewport.size.y)*.10)
 var frame=viewport.grow(-margin)
 # Keep the Home view clear of the terrain readout and command panel on narrow screens.
 var open_map=Rect2(viewport.position+Vector2(22,240),viewport.size-Vector2(365,320))
 if keep_hud_clear and needs_map_clearance(viewport.size) and open_map.size.x>=200 and open_map.size.y>=160:
  frame=open_map
 if not frame.has_area():return
 var corners=[Vector3(-.5,0,-.5),Vector3(dimensions.x-.5,0,-.5),
  Vector3(-.5,0,dimensions.y-.5),Vector3(dimensions.x-.5,0,dimensions.y-.5)]
 fit_projection(view,frame,func():return board_bounds(view,corners))

static func fit_projection(view: Camera3D,frame: Rect2,measure: Callable):
 var bounds: Rect2=measure.call()
 var fit=bounds.size/frame.size
 var expansion=maxf(fit.x,fit.y)
 if expansion>1.0:
  view.size*=expansion*1.001
  bounds=measure.call()
 var half=bounds.size*.5
 var middle=bounds.get_center()
 var offset=middle.clamp(frame.position+half,frame.end-half)-middle
 var viewport_size=view.get_viewport().get_visible_rect().size
 var reference=viewport_size.y if view.keep_aspect==Camera3D.KEEP_HEIGHT else viewport_size.x
 var units_per_pixel=view.size/reference
 # Camera offsets move the projection opposite its horizontal camera axis.
 view.h_offset-=offset.x*units_per_pixel
 view.v_offset+=offset.y*units_per_pixel

static func board_bounds(view: Camera3D,corners: Array) -> Rect2:
 var bounds=Rect2(view.unproject_position(corners[0]),Vector2.ZERO)
 for corner in corners:bounds=bounds.expand(view.unproject_position(corner))
 return bounds

func at_home() -> bool:
 return not home_view.is_empty() and not dragging and (not motion or not motion.is_running()) and capture_view()==home_view

func at_company() -> bool:
 return not company_view.is_empty() and not dragging and (not motion or not motion.is_running()) and capture_view()==company_view

func stop():
 if motion and motion.is_valid():motion.kill()
 dragging=false
 if is_instance_valid(camera):zoom_goal=camera.size

func combat_heading(lane: Vector2i) -> Vector3:
 var heading=default_combat_heading()
 if lane==Vector2i.ZERO:return heading
 var direction=Vector3(lane.x,0,lane.y).normalized()
 var across=heading.cross(Vector3.UP).dot(direction)
 var turning=asin(COMBAT_SIDE_VIEW)-asin(clampf(absf(across),0.0,1.0))
 # Keep the near and far fighters on their original sides of the screen.
 var flank=1.0 if across*heading.dot(direction)>=0.0 else -1.0
 return heading.rotated(Vector3.UP,flank*clampf(turning,0.0,COMBAT_TURN_LIMIT))

func default_combat_heading() -> Vector3:
 return Vector3(eye_offset.x,0,eye_offset.z).normalized().rotated(Vector3.UP,.10)

func approach_combat(focus: Vector3,duration=.42,subjects: Array=[],view_heading=Vector3.ZERO,angle=38.0) -> Tween:
 stop()
 # Orbit around a moving look point, keeping the pair centered as the map
 # angle descends. A single owner also makes interruption/restoration exact.
 var rotation=camera.rotation
 var distance=eye_offset.length()
 var start_focus=camera.position-camera.basis.z*distance
 var heading=default_combat_heading() if view_heading==Vector3.ZERO else view_heading
 var pitch=deg_to_rad(angle)
 var destination=(heading*cos(pitch)+Vector3.UP*sin(pitch))*distance
 var final_rotation=Basis.looking_at(-destination,Vector3.UP).get_euler()
 var size_goal=COMBAT_SIZE
 var offscreen=false
 if not subjects.is_empty():
  var frame=camera.get_viewport().get_visible_rect()
  offscreen=not frame.grow(-4).encloses(combat_bounds(subjects))
  size_goal=fit_combat_zoom(subjects,focus,final_rotation,distance,frame)
 var start_offset=Vector2(camera.h_offset,camera.v_offset)
 motion=camera.create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
 motion.tween_property(camera,"size",size_goal,duration)
 motion.tween_method(func(weight):
  # Clear the larger span from a distant map corner before the close-up covers it.
  var pan=1.0-pow(1.0-weight,7.0) if offscreen else weight
  camera.rotation=Vector3(lerp_angle(rotation.x,final_rotation.x,weight),lerp_angle(rotation.y,final_rotation.y,weight),0)
  camera.position=start_focus.lerp(focus,pan)+camera.basis.z*distance
  camera.h_offset=lerpf(start_offset.x,0.0,pan);camera.v_offset=lerpf(start_offset.y,0.0,pan)
 ,0.0,1.0,duration)
 return motion

func combat_bounds(subjects: Array) -> Rect2:
 var bounds=subjects[0].screen_bounds(camera)
 for index in range(1,subjects.size()):
  bounds=bounds.merge(subjects[index].screen_bounds(camera))
 return bounds

func fit_combat_zoom(subjects: Array,focus: Vector3,angle: Vector3,distance: float,frame: Rect2) -> float:
 var before=capture_view()
 camera.rotation=angle;camera.position=focus+camera.basis.z*distance
 camera.size=COMBAT_SIZE;camera.h_offset=0;camera.v_offset=0
 var bounds=combat_bounds(subjects)
 camera.transform=before.transform;camera.size=before.size
 camera.h_offset=before.h_offset;camera.v_offset=before.v_offset
 var center=frame.get_center()
 var extent=(bounds.position-center).abs().max((bounds.end-center).abs())
 var half_frame=(frame.size*.5-Vector2(18,18)).max(Vector2.ONE)
 return COMBAT_SIZE*maxf(1,maxf(extent.x/half_frame.x,extent.y/half_frame.y))

func refit_combat_approach(focus: Vector3,subjects: Array):
 if subjects.is_empty():return
 camera.size=fit_combat_zoom(subjects,focus,camera.rotation,eye_offset.length(),camera.get_viewport().get_visible_rect())

func capture_view() -> Dictionary:
 return {"transform":camera.transform,"size":camera.size,"h_offset":camera.h_offset,"v_offset":camera.v_offset,"fov":camera.fov,"projection":camera.projection}

func return_from_combat(close_view: Dictionary,tactical_view: Dictionary,duration=.25,hold=0.0) -> Tween:
 stop();zoom_goal=tactical_view.size
 camera.projection=tactical_view.projection;camera.fov=tactical_view.fov
 apply_return(0,close_view,tactical_view)
 motion=camera.create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
 motion.tween_method(apply_return.bind(close_view,tactical_view),0.0,1.0,duration).set_delay(hold)
 return motion

func apply_return(weight: float,close_view: Dictionary,tactical_view: Dictionary):
 camera.transform=close_view.transform.interpolate_with(tactical_view.transform,weight)
 camera.size=lerpf(close_view.size,tactical_view.size,weight)
 camera.h_offset=lerpf(close_view.h_offset,tactical_view.h_offset,weight)
 camera.v_offset=lerpf(close_view.v_offset,tactical_view.v_offset,weight)
 if weight>=1:camera.transform=tactical_view.transform

func ground_at(screen_point: Vector2):
 return Plane(Vector3.UP,0).intersects_ray(camera.project_ray_origin(screen_point),camera.project_ray_normal(screen_point))

func limit_position():
 var center=camera.position-eye_offset
 camera.position.x=clampf(center.x,-1.0,board.x)+eye_offset.x
 camera.position.z=clampf(center.z,-1.0,board.y)+eye_offset.z

func zoom(steps: float,screen_point: Vector2):
 var limit=maxf(maxf(16,board.x+2),home_view.size)*1.5
 var next=clampf(zoom_goal*pow(.86,steps),8.0,limit)
 stop();zoom_goal=next
 var before=ground_at(screen_point);var old_position=camera.position;var old_size=camera.size
 camera.size=next
 var after=ground_at(screen_point)
 if before!=null and after!=null:camera.position+=before-after
 limit_position();var destination=camera.position
 camera.position=old_position;camera.size=old_size
 motion=camera.create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
 motion.tween_property(camera,"size",next,.14);motion.tween_property(camera,"position",destination,.14)

func begin_drag(screen_point: Vector2):
 stop();var point=ground_at(screen_point)
 dragging=point!=null
 if dragging:drag_anchor=point

func drag(screen_point: Vector2):
 if not dragging:return
 var point=ground_at(screen_point)
 if point!=null:camera.position+=drag_anchor-point;limit_position()

func safe_rect() -> Rect2:
 var size=camera.get_viewport().get_visible_rect().size
 return Rect2(Vector2(42,122),Vector2(maxf(80,size.x-392),maxf(80,size.y-232)))

# Project the whole action, including sprite height, before choosing the smallest
# camera correction. The same calculation drives the initial pan and tracking.
func action_destination(points: Array,occlusion=Rect2(),padding=Vector2(18,18)) -> Vector3:
 if points.is_empty():return camera.position
 var destination=camera.position;var safe=safe_rect()
 # Clamping one world axis can shift both screen axes in the angled map view.
 # Reproject a proposed translation to settle that correction before tweening.
 for attempt in range(4):
  var offset=destination-camera.position
  var bounds=Rect2(camera.unproject_position(points[0]-offset),Vector2.ZERO)
  for point in points:bounds=bounds.expand(camera.unproject_position(point-offset))
  bounds=Rect2(bounds.position-padding,bounds.size+padding*2)
  var shift=Vector2.ZERO
  for axis in range(2):
   shift[axis]=clampf(0,safe.position[axis]-bounds.position[axis],safe.end[axis]-bounds.end[axis]) if bounds.size[axis]<=safe.size[axis] else safe.get_center()[axis]-bounds.get_center()[axis]
  var placed=Rect2(bounds.position+shift,bounds.size)
  if occlusion.has_area() and placed.intersects(occlusion.grow(16)):
   var down=occlusion.end.y+16-placed.position.y
   var right=occlusion.end.x+16-placed.position.x
   if placed.end.y+down<=safe.end.y:shift.y+=down
   elif placed.end.x+right<=safe.end.x:shift.x+=right
  if shift.length()<1:break
  var source=ground_at(safe.get_center());var target=ground_at(safe.get_center()+shift)
  if source==null or target==null:break
  var previous=destination;destination+=source-target
  destination.x=clampf(destination.x-eye_offset.x,-1.0,board.x)+eye_offset.x
  destination.z=clampf(destination.z-eye_offset.z,-1.0,board.y)+eye_offset.z
  if previous.distance_to(destination)<.0001:break
 return destination

func frame_action(points: Array,occlusion=Rect2(),duration=.22,padding=Vector2(18,18)) -> Tween:
 stop();var destination=action_destination(points,occlusion,padding)
 if camera.position.distance_to(destination)<.0001:return null
 motion=camera.create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
 motion.tween_property(camera,"position",destination,duration)
 return motion

func follow_action(points: Array,occlusion=Rect2()):
 camera.position=action_destination(points,occlusion)

func keep_visible(point: Vector3,occlusion=Rect2()):
 var projected=camera.unproject_position(point);var safe=safe_rect()
 var desired=projected.clamp(safe.position,safe.end)
 if occlusion.has_area() and occlusion.grow(16).has_point(desired):desired.y=minf(safe.end.y,occlusion.end.y+20)
 if projected.distance_to(desired)<1:return
 stop();var source=ground_at(projected);var target=ground_at(desired)
 # The board tile being tracked anchors this pan. A tilted view can need
 # extra space past one edge to keep the tile clear of the command panel.
 if source!=null and target!=null:camera.position+=source-target

func focus_subjects(subjects: Array,frame: Rect2,preferred_size=0.0,duration=.22,as_company=false):
 if subjects.is_empty() or not frame.has_area():return
 stop()
 var before=capture_view()
 var viewport=camera.get_viewport().get_visible_rect().size
 var reference=viewport.y if camera.keep_aspect==Camera3D.KEEP_HEIGHT else viewport.x
 camera.size=maxf(8.0,minf(home_view.size*.78,reference/45.0))
 if preferred_size>0:camera.size=minf(before.size,preferred_size)
 var fit=combat_bounds(subjects).size/frame.size
 camera.size*=maxf(1.0,maxf(fit.x,fit.y)*1.005)
 var source=ground_at(combat_bounds(subjects).get_center())
 var destination=ground_at(frame.get_center())
 if source!=null and destination!=null:camera.position+=source-destination
 var after=capture_view()
 if as_company:
  # Widely separated detachments can already fill the whole overview.
  if after.size>=home_view.size*.93:after=home_view
  company_view=after
 if duration<=0:
  apply_return(1.0,after,after)
  zoom_goal=camera.size
  return
 apply_return(1.0,before,before)
 zoom_goal=after.size
 motion=camera.create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
 motion.tween_method(apply_return.bind(before,after),0.0,1.0,duration)

func center_ground_point(point: Vector3):
 stop()
 var source=ground_at(camera.unproject_position(point))
 var destination=ground_at(safe_rect().get_center())
 if source!=null and destination!=null:camera.position+=source-destination
