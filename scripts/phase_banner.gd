extends Control
# Brief original phase ribbon with feathered edges. The caller owns input
# locks and turn changes; a shared alpha mask keeps the heading region opaque.
const InterfaceSkin=preload("res://scripts/interface_skin.gd")
const ORNAMENT=preload("res://assets/ui/river-scroll.svg")
const TITLE_SIZE=50
static var edge_mask: GradientTexture2D
var enemy=false
var local=false
var paper=false
var motion: Tween
var heading: Label
var detail: Label
var resting=Vector2.ZERO
var slide_offset=0.0:
 set(value):slide_offset=value;place()

func configure(parent: Control,side: String,turn: int,manuscript=false):
 name="PhaseBanner";mouse_filter=Control.MOUSE_FILTER_IGNORE;z_index=25;enemy=side=="enemy";local=side=="local"
 paper=manuscript
 texture_repeat=CanvasItem.TEXTURE_REPEAT_ENABLED
 parent.add_child(self)
 heading=Label.new();heading.text="LOCAL ALLY PHASE" if local else "ENEMY PHASE" if enemy else "PLAYER PHASE"
 heading.add_theme_font_override("font",InterfaceSkin.display())
 var title_ink=Color("fff2d4")
 if paper:title_ink=Color("593040") if enemy else Color("28454c")
 heading.add_theme_color_override("font_color",title_ink)
 heading.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 heading.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 heading.mouse_filter=Control.MOUSE_FILTER_IGNORE;add_child(heading)
 detail=Label.new();detail.text="TURN %02d"%turn;detail.add_theme_font_size_override("font_size",18)
 detail.add_theme_color_override("font_color",Color("795538") if paper else Color("d9c795"));detail.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 detail.mouse_filter=Control.MOUSE_FILTER_IGNORE;add_child(detail)
 parent.resized.connect(arrange);arrange()

func arrange():
 if get_parent()==null:return
 size=Vector2(get_parent().size.x,144);resting=Vector2(0,get_parent().size.y*.42-72)
 pivot_offset=size*.5
 var lettering=maxf(1.0,2.0*(emblem_offset(size.x)-30.0))
 var measured=InterfaceSkin.display().get_string_size(heading.text,HORIZONTAL_ALIGNMENT_LEFT,-1,TITLE_SIZE).x
 heading.add_theme_font_size_override("font_size",clampi(floori(lettering/measured*TITLE_SIZE),1,TITLE_SIZE))
 var inset=(size.x-lettering)*.5
 heading.position=Vector2(inset,22);heading.size=Vector2(lettering,65)
 detail.position=Vector2(inset,94);detail.size=Vector2(lettering,25)
 place();queue_redraw()

func emblem_offset(width: float) -> float:
 return minf(width*.45,425.0)-46.0 if paper else minf(width*.40,244.0)

func place():position=resting+Vector2(slide_offset*size.x,0)

static func ribbon_mask() -> GradientTexture2D:
 if edge_mask!=null:return edge_mask
 var gradient=Gradient.new();gradient.offsets=PackedFloat32Array([0,.18,.82,1])
 gradient.colors=PackedColorArray([Color(1,1,1,0),Color.WHITE,Color.WHITE,Color(1,1,1,0)])
 edge_mask=GradientTexture2D.new();edge_mask.width=512;edge_mask.height=1;edge_mask.gradient=gradient
 edge_mask.fill_from=Vector2.ZERO;edge_mask.fill_to=Vector2.RIGHT
 return edge_mask

func _draw():
 var w=size.x;var h=size.y
 if paper:
  draw_manuscript(w,h)
  return
 var uv=PackedVector2Array([Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN])
 var ink=Color(.10,.27,.21,.95) if local else Color(.28,.12,.17,.95) if enemy else Color(.07,.20,.30,.95)
 draw_colored_polygon(PackedVector2Array([Vector2(0,10),Vector2(w,0),Vector2(w,h-10),Vector2(0,h)]),ink,uv,ribbon_mask())
 draw_woven_pattern(w,h)
 draw_colored_polygon(PackedVector2Array([Vector2(0,10),Vector2(w,0),Vector2(w,2),Vector2(0,12)]),Color("bea473"),uv,ribbon_mask())
 draw_colored_polygon(PackedVector2Array([Vector2(0,h-2),Vector2(w,h-12),Vector2(w,h-10),Vector2(0,h)]),Color("bea473"),uv,ribbon_mask())
 for side in [-1,1]:
  var x=w*.5+side*emblem_offset(w)
  var travel=minf(125.0,w*.5-emblem_offset(w)-8.0)
  if travel>26.0:draw_line(Vector2(x+side*26,69),Vector2(x+side*travel,69),Color("a49b80"),1,true)
  draw_polyline(PackedVector2Array([Vector2(x,48),Vector2(x+side*16,69),Vector2(x,90),Vector2(x-side*16,69),Vector2(x,48)]),Color("dcc38c"),2,true)

func draw_woven_pattern(w: float,h: float):
 var splits=[0.0,.24,.76,1.0]
 var gold=Color(.86,.77,.57,.13)
 var tint=[Color(gold,0.0),gold,gold,Color(gold,0.0)]
 for section in range(3):
  var left=w*splits[section]
  var right=w*splits[section+1]
  var points=PackedVector2Array([Vector2(left,17),Vector2(right,17),Vector2(right,h-17),Vector2(left,h-17)])
  var uv=PackedVector2Array()
  for point in points:uv.append(point/96.0)
  draw_polygon(points,PackedColorArray([tint[section],tint[section+1],tint[section+1],tint[section]]),uv,ORNAMENT)

func draw_manuscript(w: float,h: float):
 var middle=w*.5
 var reach=minf(w*.45,425.0)
 var left=middle-reach
 var right=middle+reach
 var page=PackedVector2Array([
  Vector2(left,25),Vector2(left+19,7),Vector2(right-25,4),Vector2(right,22),
  Vector2(right-6,h-26),Vector2(right-27,h-8),Vector2(left+17,h-4),Vector2(left-1,h-23)
 ])
 var shadow=page.duplicate()
 for i in shadow.size():shadow[i]+=Vector2(0,6)
 draw_colored_polygon(shadow,Color(.15,.08,.10,.47))
 draw_colored_polygon(page,Color("dec4a0") if enemy else Color("ecdbb5"))
 var outline=page.duplicate();outline.append(page[0])
 draw_polyline(outline,Color("9b7750"),2,true)
 draw_colored_polygon(PackedVector2Array([page[1],Vector2(left+31,27),page[0]]),Color("c7a36e"))
 draw_colored_polygon(PackedVector2Array([page[3],Vector2(right-33,28),page[2]]),Color("f5e6c7"))
 var ink=Color("8b4352") if enemy else Color("365d67")
 for side in [-1,1]:
  var seal=Vector2(middle+side*emblem_offset(w),71)
  draw_circle(seal+Vector2(0,2),16,Color("916a4b"))
  draw_circle(seal,15,ink)
  draw_arc(seal,10,0,TAU,24,Color("d7bc85"),1,true)
  draw_polyline(PackedVector2Array([seal+Vector2(-5,0),seal+Vector2(0,-6),seal+Vector2(5,0),seal+Vector2(0,6),seal+Vector2(-5,0)]),Color("e2c78f"),1.2,true)
 draw_line(Vector2(left+54,18),Vector2(right-56,17),Color(.64,.43,.28,.63),1,true)
 draw_line(Vector2(left+54,h-19),Vector2(right-56,h-18),Color(.64,.43,.28,.63),1,true)

func play(cancelled: Callable):
 var direction=-1.0 if not enemy else 1.0
 var property="scale:y" if paper else "slide_offset"
 var settled=1.0 if paper else 0.0
 if paper:
  scale.y=.50;modulate.a=0
 else:
  slide_offset=direction
 motion=create_tween()
 motion.tween_property(self,property,settled,.14).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
 if paper:motion.parallel().tween_property(self,"modulate:a",1.0,.14)
 motion.tween_interval(.36)
 motion.tween_property(self,property,.70 if paper else -direction,.14).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
 if paper:motion.parallel().tween_property(self,"modulate:a",0.0,.14)
 while motion.is_running():
  if cancelled.call():motion.kill();break
  await get_tree().process_frame
 hide()
