extends Control
## One canvas fits the whole grid and zooms in for tile editing.
signal tile_edited(point: Vector2i,erase: bool)
signal terrain_segment_edited(points: Array[Vector2i],erase: bool)
signal tile_inspected(point: Vector2i)
signal pointer_left_tiles
signal stroke_started
signal terrain_step_requested(redo: bool)
signal placement_canceled
const Valley=preload("res://scripts/world_map_battle.gd")
const Rules=preload("res://scripts/rules.gd")
const COLORS={".":"bac08b","p":"ccb185","=":"bd9968","f":"547558","h":"9d937c","o":"ddbc68",
 "+":"85b29b","#":"474650","~":"6b9cad"}
const INK_ACCESS={"opening":Color("006e63"),"linked":Color("a8661d"),"blocked":Color("9c3e51")}
const MAP_INSET=Vector2(4,4)
const MAX_ZOOM=4
const REACH_EDGES=[
 [Vector2i.LEFT,Vector2.ZERO,Vector2.DOWN],
 [Vector2i.RIGHT,Vector2.RIGHT,Vector2.ONE],
 [Vector2i.UP,Vector2.ZERO,Vector2.RIGHT],
 [Vector2i.DOWN,Vector2.DOWN,Vector2.ONE]]
var level: Dictionary
var marks: Dictionary
var atlas: Texture2D=Valley.MAP
var cursor=Vector2i.ZERO
var last_tile=Vector2i(-1,-1)
var pointer_tile=Vector2i(-1,-1)
var stroke_active=false
var paint_on_drag=true
var connect_terrain_strokes=false
var marked_placement=Vector2i(-1,-1)
var terrain_area_active=false
var terrain_region=Rect2i()
var crop_retained=Rect2i()
var terrain_stamp: Array[String]=[]
var terrain_fill: Dictionary
var terrain_fill_symbol=""
var patrol_points: Array
var arrival_markers: Array
var preparation_moves: Array
var raid_targets: Dictionary
var site_tiles: Array
var linked_standards: Array[Vector2i]
var show_reveal_origin=false
var starting_sight: Dictionary
var enemy_sight: Dictionary
var signal_coverage: Dictionary
var ink_access: Dictionary
var ink_road: Array[Vector2i]
var ink_road_light: Dictionary
var ink_road_valid=false
var drawbridge: Dictionary
var deployment_costs: Dictionary
var deployment_allowance=0
var deployment_preview_slots: Array
var zoom_level=1
var pan=Vector2.ZERO
var view_window=Rect2()

func configure(source: Dictionary,route_marks: Dictionary,picture: Texture2D=null):
 level=source
 marks=route_marks
 atlas=Valley.MAP if picture==null else picture
 focus_mode=FOCUS_ALL;mouse_filter=MOUSE_FILTER_STOP
 clip_contents=true
 mouse_default_cursor_shape=CURSOR_CROSS
 custom_minimum_size.y=306
 focus_entered.connect(queue_redraw);focus_exited.connect(queue_redraw)
 mouse_exited.connect(func():
  last_tile=Vector2i(-1,-1)
  pointer_tile=Vector2i(-1,-1)
  pointer_left_tiles.emit())
 resized.connect(queue_redraw)

func board_size() -> Vector2i:
 return Vector2i(level.map[0].length(),level.map.size())

func cell_size() -> float:
 var board=Vector2(board_size())
 var room=size-MAP_INSET*2
 return maxf(0,floorf(minf(room.x/board.x,room.y/board.y)))*zoom_level

func board_rect() -> Rect2:
 var extent=Vector2(board_size())*cell_size()
 var limit=pan_limit(extent)
 return Rect2((size-extent)*.5+pan.clamp(-limit,limit),extent)

func visible_region() -> Rect2:
 var board=board_rect()
 if not board.has_area():return Rect2()
 var visible=Rect2(Vector2.ZERO,size).intersection(board)
 var tile_size=cell_size()
 return Rect2((visible.position-board.position)/tile_size,visible.size/tile_size)

func pan_limit(extent: Vector2) -> Vector2:
 return (extent-size+MAP_INSET*2).max(Vector2.ZERO)*.5

func fit_map():
 zoom_level=1
 pan=Vector2.ZERO
 queue_redraw()

func change_zoom(step: int, pointer:=Vector2.INF):
 var next=clampi(zoom_level+step,1,MAX_ZOOM)
 if next==zoom_level or stroke_active or view_window.has_area():return
 if next==1:
  fit_map()
  return
 var anchor=Vector2(cursor)+Vector2.ONE*.5
 var destination=size*.5
 if pointer.is_finite():
  anchor=(pointer-board_rect().position)/cell_size()
  destination=pointer
 zoom_level=next
 var tile_size=cell_size()
 var extent=Vector2(board_size())*tile_size
 var limit=pan_limit(extent)
 pan=(destination-anchor*tile_size-(size-extent)*.5).clamp(-limit,limit)
 queue_redraw()

func pan_by(offset: Vector2):
 var rect=board_rect()
 var limit=pan_limit(rect.size)
 pan=(rect.get_center()-size*.5+offset).clamp(-limit,limit)
 queue_redraw()

func keep_cursor_visible(centered=false):
 var cell=cell_size()
 var center=board_rect().position+(Vector2(cursor)+Vector2(.5,.5))*cell
 var margin=MAP_INSET+Vector2.ONE*cell*.5
 var destination=size*.5 if centered else center.clamp(margin,size-margin)
 pan_by(destination-center)

func terrain_at(point: Vector2i) -> String:
 return marks[point].terrain if marks.has(point) else level.map[point.y][point.x]

func show_starting_sight(sight: Dictionary):
 if starting_sight==sight:return
 starting_sight=sight
 queue_redraw()

func show_enemy_sight(sight: Dictionary):
 if enemy_sight==sight:return
 enemy_sight=sight
 queue_redraw()

func show_signal_coverage(coverage: Dictionary):
 if signal_coverage==coverage:return
 signal_coverage=coverage
 queue_redraw()

func show_ink_access(access: Dictionary):
 if ink_access==access:return
 ink_access=access
 queue_redraw()

func show_ink_road(route: Array[Vector2i],light: Dictionary,valid: bool):
 if ink_road==route and ink_road_light==light and ink_road_valid==valid:return
 ink_road=route;ink_road_light=light;ink_road_valid=valid
 queue_redraw()

func show_drawbridge(preview: Dictionary):
 if drawbridge==preview:return
 drawbridge=preview
 queue_redraw()

func show_deployment_routes(costs: Dictionary,allowance: int,positions: Array) -> bool:
 if deployment_costs==costs and deployment_allowance==allowance and deployment_preview_slots==positions:return false
 deployment_costs=costs
 deployment_allowance=allowance
 deployment_preview_slots=positions
 queue_redraw()
 return true

func show_terrain_fill(tiles: Dictionary,symbol: String):
 if terrain_fill==tiles and terrain_fill_symbol==symbol:return
 terrain_fill=tiles
 terrain_fill_symbol=symbol
 queue_redraw()

func _draw():
 if level.is_empty() or cell_size()<=0:return
 var rect=board_rect()
 var cell=cell_size()
 var table=level.presentation=="valley_table"
 draw_rect(rect.grow(3),Color("40303a"))
 if table:draw_texture_rect(atlas,rect,false)
 var first=Vector2i((-rect.position/cell).floor()).max(Vector2i.ZERO)
 var last=Vector2i(((size-rect.position)/cell).ceil()).min(board_size())
 var fill_tint=Color(COLORS.get(terrain_fill_symbol,"ffffff"),.70)
 for y in range(first.y,last.y):
  for x in range(first.x,last.x):
   var square=Rect2(rect.position+Vector2(x,y)*cell,Vector2.ONE*cell)
   var point=Vector2i(x,y)
   var terrain=terrain_at(point)
   var color=Color(COLORS[terrain])
   if table:color.a=.24 if terrain in ["~","#","h","f"] else .09
   if marks.has(point):color.a=.54
   draw_rect(square,color)
   if deployment_costs.has(point) and int(deployment_costs[point])<=deployment_allowance:
    draw_rect(square,Color(.17,.62,.92,.47))
    for edge in REACH_EDGES:
     if int(deployment_costs.get(point+edge[0],deployment_allowance+1))<=deployment_allowance:continue
     draw_line(square.position+edge[1]*cell,square.position+edge[2]*cell,Color("c0e8ff"),1.5)
   if crop_retained.has_area() and not crop_retained.has_point(point):
    draw_rect(square,Color(.63,.15,.18,.63))
   if not starting_sight.is_empty() and not starting_sight.has(point):
    draw_rect(square,Color(0.07,0.11,0.20,0.58))
   if enemy_sight.has(point):
    draw_rect(square,Color(.90,.31,.24,.34))
    draw_rect(square.grow(-1),Color(1.0,.50,.39,.65),false,1)
   if signal_coverage.has(point) or ink_road_light.has(point):
    draw_rect(square,Color(.95,.69,.28,.34))
    draw_rect(square.grow(-1),Color(.99,.79,.42,.58),false,1)
   if not terrain_stamp.is_empty() and terrain_region.has_point(point) and not marks.has(point):
    var offset=point-terrain_region.position
    var ghost=Color(COLORS[terrain_stamp[offset.y][offset.x]])
    ghost.a=.78
    draw_rect(square,ghost)
   if terrain_fill.has(point):
    draw_rect(square,fill_tint)
   draw_rect(square,Color(.20,.14,.10,.32),false,1)
   if terrain_fill.has(point):
    for edge in REACH_EDGES:
     if terrain_fill.has(point+edge[0]):continue
     var start: Vector2=square.position+edge[1]*cell
     var end: Vector2=square.position+edge[2]*cell
     draw_line(start,end,Color("45352b"),3)
     draw_line(start,end,Color("fff1bd"),1.5)
   if marks.has(point):
    var marker=square.position+Vector2(cell*.78,cell*.22)
    draw_circle(marker,maxf(1.5,cell*.13),Color("4a332c"))
    draw_circle(marker,maxf(1.0,cell*.085),Color("ffe8a5"))
 var wind=Rules.Crosswinds.area(level.get("crosswinds",{})).intersection(Rect2i(Vector2i.ZERO,board_size()))
 if wind.has_area():
  var bounds=Rect2(rect.position+Vector2(wind.position)*cell,Vector2(wind.size)*cell)
  draw_rect(bounds,Color(.20,.67,.77,.24))
  draw_rect(bounds.grow(-1),Color("afeeef"),false,2)
 var flow=Vector2(Rules.Flood.current(level))
 for pair in level.get("flood",{}).get("tiles",[]):
  var corner=rect.position+Vector2(pair[0],pair[1])*cell
  var steam=level.flood.get("kind","water")=="steam"
  if flow!=Vector2.ZERO:
   var center=corner+Vector2.ONE*cell*.5
   var tip=center+flow*cell*.31
   var wing=center+flow*cell*.03
   var cross=flow.orthogonal()*cell*.18
   var mark=PackedVector2Array([wing+cross,tip,wing-cross])
   draw_line(center-flow*cell*.32,tip,Color("254d5e"),3,true)
   draw_polyline(mark,Color("254d5e"),3,true)
   draw_line(center-flow*cell*.32,tip,Color("e9ffef"),1,true)
   draw_polyline(mark,Color("e9ffef"),1,true)
   continue
  for y in [.63,.78]:
   var wave=PackedVector2Array()
   for i in 5:wave.append(corner+Vector2(.12+.19*i,y+.065*(i%2))*cell)
   draw_polyline(wave,Color("743b36" if steam else "254d5e"),3,true)
   draw_polyline(wave,Color("ffefb5" if steam else "c5eee4"),1,true)
 for position in level.get("snow",{}).get("tiles",[]):
  var corner=rect.position+Vector2(position[0],position[1])*cell
  var drift=Rect2(corner+Vector2.ONE*cell*.10,Vector2.ONE*cell*.80)
  draw_rect(drift,Color(.78,.93,1.0,.35))
  draw_rect(drift,Color("f2fbfc"),false,1.5)
  var center=drift.get_center()
  for spoke in [Vector2.RIGHT,Vector2(.5,.866),Vector2(.5,-.866)]:
   draw_line(center-spoke*cell*.20,center+spoke*cell*.20,Color("f8fbfc"),1.5,true)
 for position in level.get("ridges",[]):
  var tile=Vector2i(position[0],position[1])
  if not Rect2i(Vector2i.ZERO,board_size()).has_point(tile):continue
  var corner=rect.position+Vector2(tile)*cell
  var ridge=PackedVector2Array([corner+Vector2(.12,.84)*cell,corner+Vector2(.33,.62)*cell,corner+Vector2(.54,.84)*cell])
  var ink=Color("795540") if terrain_at(tile) in Rules.RIDGE_TERRAIN else Color("a94450")
  draw_polyline(ridge,Color("f5e5aa"),4,true)
  draw_polyline(ridge,ink,2,true)
 var bounds=Rect2i(Vector2i.ZERO,board_size())
 for site in Rules.Civilians.holding_sites(level):
  draw_token(site.escort.holding.position,"!",Color("8c5928"))
 for site in level.get("site_scenes",[]):
  if site.has(Rules.ReserveOrders.BLOCK_DECK):draw_token(site[Rules.ReserveOrders.BLOCK_DECK],"×",Color("8c4542"))
  if not site.has("floodgate"):continue
  var control=Rules.Winch.point(site.position)
  if Rules.Winch.has_return_well(site):
   var bank=Rules.Winch.far_bank(site)
   if bounds.has_point(bank):draw_token([bank.x,bank.y],"W",Color("6b4b83"))
  var ink=INK_ACCESS.get(ink_access.get(control,""))
  if ink!=null and bounds.has_point(control):
   var well=Rect2(rect.position+Vector2(control)*cell,Vector2.ONE*cell).grow(-1)
   draw_rect(well,Color("f0e3b9"),false,4)
   draw_rect(well,ink,false,2)
  for point in Rules.Winch.water_span(site):
   if not bounds.has_point(point):continue
   var square=Rect2(rect.position+Vector2(point)*cell,Vector2.ONE*cell).grow(-2)
   var color=Color("d2af77") if terrain_at(point)=="~" else Color("ca7473")
   draw_rect(square,color if ink==null else ink,false,2)
  for point in Rules.Winch.lifted_span(site):
   if not bounds.has_point(point):continue
   var square=Rect2(rect.position+Vector2(point)*cell,Vector2.ONE*cell).grow(-3)
   draw_rect(square,Color("c26f51"),false,2)
   draw_line(square.position,square.end,Color("c26f51"),2,true)
 draw_ink_road(rect,cell)
 for tile in drawbridge.get("lifted",[]):
  if not bounds.has_point(tile):continue
  var square=Rect2(rect.position+Vector2(tile)*cell,Vector2.ONE*cell).grow(-cell*.15)
  draw_rect(square,Color(.35,.13,.15,.52))
  draw_rect(square,Color("ffb7a0"),false,2)
  draw_line(square.position,square.end,Color("ffb7a0"),2,true)
  draw_line(Vector2(square.end.x,square.position.y),Vector2(square.position.x,square.end.y),Color("ffb7a0"),2,true)
 draw_preparation_moves(rect,cell)
 var starts=level.deployment_positions if deployment_preview_slots.is_empty() else deployment_preview_slots
 for index in starts.size():
  var moved=Rules.Winch.point(starts[index])!=Rules.Winch.point(level.deployment_positions[index])
  draw_token(starts[index],str(index+1),Color("8b5a2e") if moved else Color("294f70"))
 for index in level.enemies.size():
  var symbol="C" if index==0 or level.enemies[index].get("co_commander",false) else str(level.enemies[index].job).left(1)
  draw_token(level.enemies[index].position,symbol,Color("803c40"))
 for enemy in level.hard_enemies:draw_token(enemy.position,"H",Color("745076"))
 for marker in arrival_markers:draw_token(marker.position,marker.symbol,marker.color)
 for tile in raid_targets:
  if not bounds.has_point(tile):continue
  var center=rect.position+(Vector2(tile)+Vector2(.78,.21))*cell
  var radius=maxf(3.0,cell*.19)
  var diamond=PackedVector2Array([center-Vector2(0,radius),center+Vector2(radius,0),center+Vector2(0,radius),center-Vector2(radius,0)])
  draw_colored_polygon(diamond,Color("ffd18a"))
  diamond.append(diamond[0]);draw_polyline(diamond,Color("674327"),1.5,true)
 var crew=drawbridge.get("crew",Vector2i(-1,-1))
 if bounds.has_point(crew):
  var center=rect.position+(Vector2(crew)+Vector2.ONE*.5)*cell
  draw_arc(center,cell*.46,0,TAU,24,Color("332f3b"),3,true)
  draw_arc(center,cell*.46,0,TAU,24,Color("b6eedb"),1.5,true)
 for order in level.get("ally_reserves",[]):draw_token(order.position,"+",Color("2c6768"))
 if level.has("commander_withdrawal"):draw_token(level.commander_withdrawal.exit,"↗",Color("8f5942"))
 for talk in level.get("ally_talks",[]):
  if talk.has("rendezvous"):draw_token(talk.rendezvous.position,"…",Color("805b35"))
 for position in site_tiles:
  var tile=Vector2i(position[0],position[1])
  if not Rect2i(Vector2i.ZERO,board_size()).has_point(tile):continue
  var mark=rect.position+Vector2(tile)*cell+Vector2.ONE*cell*.18
  draw_circle(mark,maxf(2.5,cell*.13),Color("246966"))
  draw_circle(mark,maxf(1.0,cell*.07),Color("cbf1da"))
 for gate in level.get("exits",[]):draw_token(gate.position,"E",Color("277961"))
 if level.has("dispatch"):
  draw_token(level.dispatch.destination,"D",Color("247369"))
  if level.dispatch.has("pickup"):draw_token(level.dispatch.pickup,"P",Color("a67431"))
 var standards=Rules.marked_objective_tiles(level)
 standards.append_array(linked_standards)
 for point in standards:
  if Rect2i(Vector2i.ZERO,board_size()).has_point(point):
   draw_rect(Rect2(rect.position+Vector2(point)*cell,Vector2.ONE*cell).grow(-2),Color("ffe8a5"),false,2)
 if show_reveal_origin:
  var center=rect.position+(Vector2(Valley.reveal_origin(level))+Vector2.ONE*.5)*cell
  draw_arc(center,cell*.43,0,TAU,24,Color("cbf1da"),2,true)
 for index in patrol_points.size():
  draw_token(patrol_points[index],str(index+1),Color("2d625b"))
 if crop_retained.has_area():
  var retained_rect=Rect2(rect.position,Vector2(crop_retained.size)*cell)
  draw_rect(retained_rect,Color("fff2bd"),false,2)
 if terrain_region.has_area():
  var region_rect=Rect2(rect.position+Vector2(terrain_region.position)*cell,Vector2(terrain_region.size)*cell)
  var fits=bounds.encloses(terrain_region)
  var outline=Color("fff1bd" if fits else "f3a191")
  if terrain_stamp.is_empty():draw_rect(region_rect,Color(1.0,.83,.42,.20))
  draw_rect(region_rect,Color("45352b"),false,4)
  draw_rect(region_rect,outline,false,2)
 if marked_placement.x>=0:
  var selection=Rect2(rect.position+Vector2(marked_placement)*cell,Vector2.ONE*cell).grow(-2)
  draw_rect(selection,Color(.90,.65,.24,.24))
  draw_rect(selection,Color("ffdea0"),false,2)
 if view_window.has_area():
  var window=Rect2(rect.position+view_window.position*cell,view_window.size*cell)
  draw_rect(window,Color(1.0,.86,.57,.12))
  draw_rect(window,Color("45352b"),false,4)
  draw_rect(window,Color("fff1bd"),false,2)
 if has_focus() and cursor!=marked_placement:
  draw_rect(Rect2(rect.position+Vector2(cursor)*cell,Vector2.ONE*cell).grow(-1),Color("fcf5d8"),false,2)

func draw_ink_road(board: Rect2,cell: float):
 if ink_road.is_empty():return
 var route=PackedVector2Array()
 for tile in ink_road:route.append(board.position+(Vector2(tile)+Vector2.ONE*.5)*cell)
 var stroke=Color("fff1be") if ink_road_valid else Color("ffafae")
 var outline=Color("45323f")
 var width=maxf(2,cell*.15)
 draw_polyline(route,outline,width+3,true)
 draw_polyline(route,stroke,width,true)
 draw_circle(route[0],maxf(3,cell*.23),outline)
 draw_circle(route[0],maxf(1.5,cell*.13),stroke)
 var bank=route[-1]
 var radius=maxf(4,cell*.34)
 var diamond=PackedVector2Array([bank+Vector2.UP*radius,bank+Vector2.RIGHT*radius,
  bank+Vector2.DOWN*radius,bank+Vector2.LEFT*radius])
 draw_colored_polygon(diamond,outline)
 diamond.append(diamond[0])
 draw_polyline(diamond,stroke,width,true)

func draw_preparation_moves(rect: Rect2,cell: float):
 for move in preparation_moves:
  var start=rect.position+(Vector2(move.from)+Vector2.ONE*.5)*cell
  var finish=rect.position+(Vector2(move.to)+Vector2.ONE*.5)*cell
  var along=(finish-start).normalized()
  var tail=start+along*cell*.19
  var tip=finish-along*cell*.43
  var wing=tip-along*cell*.14
  var cross=along.orthogonal()*cell*.14
  var arrow=PackedVector2Array([wing+cross,tip,wing-cross])
  draw_arc(start,cell*.18,0,TAU,20,Color("21384a"),4,true)
  draw_line(tail,tip,Color("21384a"),4,true)
  draw_polyline(arrow,Color("21384a"),4,true)
  draw_arc(start,cell*.18,0,TAU,20,Color("c9f7eb"),1.5,true)
  draw_line(tail,tip,Color("c9f7eb"),1.5,true)
  draw_polyline(arrow,Color("c9f7eb"),1.5,true)

func draw_token(position: Array,text: String,color: Color):
 var point=Vector2i(position[0],position[1])
 if not Rect2i(Vector2i.ZERO,board_size()).has_point(point):return
 var cell=cell_size()
 var center=board_rect().position+(Vector2(point)+Vector2.ONE*.5)*cell
 var font=get_theme_default_font()
 var font_size=clampi(int(cell*.48),6,19)
 var obscured=not starting_sight.is_empty() and not starting_sight.has(point)
 if obscured:color.a=.60
 draw_circle(center,cell*.39,color)
 var extent=font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size)
 draw_string(font,center+Vector2(-extent.x*.5,font_size*.34),text,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,Color("d6c9bb" if obscured else "fff1d3"))

func _gui_input(event: InputEvent):
 if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_MIDDLE:
  stroke_active=false;last_tile=Vector2i(-1,-1);accept_event()
 elif event is InputEventMouseButton and event.shift_pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
  var point=tile_at(event.position)
  if point.x<0:return
  if event.pressed:
   change_zoom(1 if event.button_index==MOUSE_BUTTON_WHEEL_UP else -1,event.position)
   inspect_pointer(event.position)
  accept_event()
 elif event is InputEventMouseButton and event.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]:
  last_tile=Vector2i(-1,-1);stroke_active=false
  if not event.pressed:return
  grab_focus()
  use_pointer(event.position,event.button_index==MOUSE_BUTTON_RIGHT)
 elif event is InputEventMouseMotion:
  if event.button_mask & MOUSE_BUTTON_MASK_MIDDLE:
   pan_by(event.relative);inspect_pointer(event.position);accept_event();return
  inspect_pointer(event.position)
  if paint_on_drag and event.button_mask & (MOUSE_BUTTON_MASK_LEFT|MOUSE_BUTTON_MASK_RIGHT):
   use_pointer(event.position,(event.button_mask & MOUSE_BUTTON_MASK_RIGHT)!=0)
 elif event is InputEventKey and event.pressed:
  if event.keycode==KEY_ESCAPE and (marked_placement.x>=0 or terrain_area_active):
   placement_canceled.emit();accept_event();return
  if event.keycode==KEY_Z and (event.ctrl_pressed or event.meta_pressed) and not event.echo:
   terrain_step_requested.emit(event.shift_pressed);accept_event();return
  if event.keycode in [KEY_EQUAL,KEY_PLUS,KEY_KP_ADD,KEY_MINUS,KEY_KP_SUBTRACT,KEY_0,KEY_KP_0] and not (event.ctrl_pressed or event.meta_pressed or event.alt_pressed):
   if not event.echo and not stroke_active:
    if event.keycode in [KEY_0,KEY_KP_0]:fit_map()
    else:change_zoom(-1 if event.keycode in [KEY_MINUS,KEY_KP_SUBTRACT] else 1)
   accept_event();return
  var edges={KEY_LEFT:Vector2i.LEFT,KEY_RIGHT:Vector2i.RIGHT,KEY_UP:Vector2i.UP,KEY_DOWN:Vector2i.DOWN}
  if edges.has(event.keycode):
   pointer_tile=Vector2i(-1,-1)
   cursor=(cursor+edges[event.keycode]).clamp(Vector2i.ZERO,board_size()-Vector2i.ONE)
   keep_cursor_visible();tile_inspected.emit(cursor);accept_event()
  elif event.keycode in [KEY_ENTER,KEY_SPACE,KEY_BACKSPACE] and not event.echo:
   pointer_tile=Vector2i(-1,-1)
   tile_edited.emit(cursor,event.keycode==KEY_BACKSPACE);tile_inspected.emit(cursor);accept_event()

func inspect_pointer(position: Vector2):
 var point=tile_at(position)
 if pointer_tile==point:return
 pointer_tile=point
 if point.x>=0:tile_inspected.emit(point)
 else:pointer_left_tiles.emit()

func tile_at(position: Vector2) -> Vector2i:
 var rect=board_rect()
 if not rect.has_point(position) or cell_size()<=0:return Vector2i(-1,-1)
 var relative=(position-rect.position)/cell_size()
 return Vector2i(floori(relative.x),floori(relative.y))

func use_pointer(position: Vector2,erase: bool):
 var point=tile_at(position)
 if point.x<0:
  last_tile=Vector2i(-1,-1);return
 if point==last_tile:return
 if not stroke_active:
  stroke_active=true;stroke_started.emit()
 if connect_terrain_strokes and last_tile.x>=0:
  terrain_segment_edited.emit(terrain_segment(last_tile,point),erase)
 else:
  tile_edited.emit(point,erase)
 cursor=point;last_tile=point;pointer_tile=point
 tile_inspected.emit(point);queue_redraw();accept_event()

func terrain_segment(start: Vector2i,end: Vector2i) -> Array[Vector2i]:
 var points: Array[Vector2i]=[]
 var point=start
 var distance=(end-start).abs()
 var direction=(end-start).sign()
 var error=distance.x-distance.y
 while point!=end:
  var doubled_error=2*error
  if doubled_error>-distance.y:
   error-=distance.y
   point.x+=direction.x
  if doubled_error<distance.x:
   error+=distance.x
   point.y+=direction.y
  points.append(point)
 return points
