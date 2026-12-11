extends PanelContainer
# Read-only reward presentation: resolved values arrive together; only the
# displayed numbers reveal in sequence. Node-owned tweens die on dismissal.

const InterfaceSkin=preload("res://scripts/interface_skin.gd")
const SCROLL=preload("res://assets/ui/river-scroll.svg")
const INK=Color("334955")
const BLUE=Color("2b627f")
const STATS=[["max_hp","HP"],["pow","Power"],["defense","Defense"],["resistance","Resistance"],["speed","Speed"]]
class BondPips extends Control:
 var points=0
 func _draw():
  for index in range(6):
   var center=Vector2(8+index*18,10)
   var shape=PackedVector2Array([center+Vector2(0,-6),center+Vector2(6,0),center+Vector2(0,6),center+Vector2(-6,0)])
   draw_colored_polygon(shape,Color("93607c") if index<points else Color("d1c3c2"))
   shape.append(shape[0]);draw_polyline(shape,Color("78596b"),1.0,true)
var leveled=false
var requested_close=false
signal continue_requested
var record: Dictionary
var rows={}
var meter: ProgressBar
var meter_flash: ColorRect
var experience: Label
var motion: Tween
var host: Control
var content: Control
var close_button: Button
var maximum_level=99
var quote: Label
var appearance: Tween
var level_header=InterfaceSkin.sheet(true,0,0)
var entrance=0.0:
 set(value):
  entrance=value;modulate.a=value
  if is_instance_valid(host):arrange()

func label(text: String,point: Vector2,extent: Vector2,font_size=20,color=INK) -> Label:
 var node=Label.new();node.text=text;node.position=point;node.size=extent
 node.add_theme_font_size_override("font_size",font_size);node.add_theme_color_override("font_color",color)
 node.mouse_filter=Control.MOUSE_FILTER_IGNORE;content.add_child(node);return node

func configure(parent: Control,change: Dictionary,portrait: Texture2D,job: String,cap=99,line=""):
 name="ProgressReward";host=parent;record=change;maximum_level=cap
 leveled=int(change.unit.level)>int(change.before.level)
 add_theme_stylebox_override("panel",InterfaceSkin.sheet(false,2,2))
 parent.add_child(self);z_index=22
 content=Control.new();content.custom_minimum_size=Vector2(640,418) if leveled else Vector2(510,150);add_child(content)
 var face=TextureRect.new();face.name="Portrait";face.texture=portrait
 face.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;face.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 face.position=Vector2(14,62) if leveled else Vector2(12,8);face.size=Vector2(166,244) if leveled else Vector2(86,130)
 face.mouse_filter=Control.MOUSE_FILTER_IGNORE;content.add_child(face)
 var x=194.0 if leveled else 112.0;var width=420.0 if leveled else 378.0
 var heading=label("Level up" if leveled else change.unit.name,Vector2(24,8) if leveled else Vector2(x,7),Vector2(590,42) if leveled else Vector2(width,34),31 if leveled else 27,InterfaceSkin.LIGHT if leveled else INK)
 heading.add_theme_font_override("font",InterfaceSkin.small_caps() if leveled else InterfaceSkin.display())
 if leveled:
  label(change.unit.name,Vector2(x,53),Vector2(230,32),26)
  var level=label("Lv. %d → %d"%[change.before.level,change.unit.level],Vector2(x+230,56),Vector2(190,30),23,BLUE);level.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
  label(job,Vector2(x,86),Vector2(width,24),16,Color("56666b"))
  for i in range(STATS.size()):
   var key=STATS[i][0];var y=118+i*29
   label(STATS[i][1],Vector2(x,y),Vector2(170,27),20)
   var value=label(str(int(change.before[key])),Vector2(x+190,y),Vector2(90,27),21);value.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
   var gain=label("+%d"%int(change.gains[key]) if change.gains[key]>0 else "—",Vector2(x+336,y),Vector2(62,27),21,INK if change.gains[key]>0 else Color("56666b"))
   gain.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
   if change.gains[key]>0:
    gain.add_theme_stylebox_override("normal",InterfaceSkin.plate(InterfaceSkin.BUTTONS.CommandButton[0],14,3,0))
   gain.modulate.a=0;rows[key]={"value":value,"gain":gain}
 else:
  label("Level %d  ·  %s"%[change.unit.level,job],Vector2(x,40),Vector2(width,25),17,Color("56666b"))
 var y=274.0 if leveled else 73.0
 meter=ProgressBar.new();meter.name="Experience";meter.position=Vector2(x,y);meter.max_value=100;meter.show_percentage=false
 var fill=StyleBoxFlat.new();fill.bg_color=Color("4a777a");fill.border_color=Color("a3b8a2");fill.set_border_width_all(1)
 meter.add_theme_stylebox_override("fill",fill)
 var background=StyleBoxFlat.new();background.bg_color=Color("cbbd9c");background.border_color=Color("a68b61");background.set_border_width_all(1);meter.add_theme_stylebox_override("background",background)
 content.add_child(meter)
 meter.size=Vector2(width,14)
 meter_flash=ColorRect.new();meter_flash.mouse_filter=Control.MOUSE_FILTER_IGNORE
 meter_flash.color=Color("f8d78d");meter_flash.modulate.a=0.0;meter.add_child(meter_flash)
 meter_flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT,Control.PRESET_MODE_MINSIZE,1)
 experience=label("",Vector2(x,y+17),Vector2(250,24),16)
 meter.value_changed.connect(func(value):experience.text="EXP  %02d / 100"%roundi(value))
 meter.value=change.before.xp;experience.text="EXP  %02d / 100"%int(change.before.xp)
 var earned=label("BOND +%d"%change.bond.gained if change.xp_gain==0 and change.has("bond") else "+%d XP"%change.xp_gain,Vector2(x+260,y+17),Vector2(width-260,24),16,BLUE);earned.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
 close_button=InterfaceSkin.title_action(Button.new());close_button.text="Continue";close_button.position=Vector2(x+width-120,374 if leveled else 112);close_button.size=Vector2(120,30);close_button.add_theme_font_size_override("font_size",16)
 for index in InterfaceSkin.STATES.size():
  close_button.add_theme_stylebox_override(InterfaceSkin.STATES[index],InterfaceSkin.plate(InterfaceSkin.BUTTONS.TitleAction[index],14,10,4))
 close_button.add_theme_stylebox_override("focus",InterfaceSkin.plate(InterfaceSkin.FOCUS,14,10,4))
 close_button.pressed.connect(request_continue);content.add_child(close_button)
 label("Space / Enter",Vector2(x,378 if leveled else 116),Vector2(170,22),14,Color("56666b"))
 if leveled and not line.is_empty():
  quote=label("“"+line+"”",Vector2(22,320),Vector2(596,46),19,INK);quote.name="GrowthQuote"
  quote.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;quote.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 if change.has("bond"):
  var bond=change.bond;var footer_y=content.custom_minimum_size.y
  content.custom_minimum_size.y+=58
  var rule=ColorRect.new();rule.color=Color("c5afaf");rule.position=Vector2(18,footer_y);rule.size=Vector2(content.custom_minimum_size.x-36,1);rule.mouse_filter=Control.MOUSE_FILTER_IGNORE;content.add_child(rule)
  var title=label("%s · bond +%d"%[" & ".join(bond.names),bond.gained],Vector2(22,footer_y+5),Vector2(content.custom_minimum_size.x-170,24),17,Color("78516a"));title.name="BondNames"
  var detail=label("Conversation ready at camp" if bond.ready else "%d / 6 bond points · Rank %s"%[bond.points,["—","C","B","A"][bond.rank]],Vector2(22,footer_y+29),Vector2(content.custom_minimum_size.x-44,22),14,INK);detail.name="BondReadiness"
  var pips=BondPips.new();pips.name="BondProgress";pips.points=bond.points;pips.position=Vector2(content.custom_minimum_size.x-130,footer_y+7);pips.size=Vector2(112,22);pips.mouse_filter=Control.MOUSE_FILTER_IGNORE;content.add_child(pips)
 parent.resized.connect(arrange);arrange();entrance=0.0

func request_continue():
 if requested_close:return
 requested_close=true;close_button.disabled=true;continue_requested.emit()

func arrange():
 size=get_combined_minimum_size()
 position=Vector2((host.size.x-size.x)*.5,(host.size.y-size.y)*.5 if leveled else host.size.y-size.y-22)+Vector2(0,16*(1-entrance))

func reveal_stat(key: String):
 var row=rows[key];row.value.text=str(int(record.unit[key]))
 var accent=create_tween();accent.tween_property(row.gain,"modulate:a",1.0,.12)
 if record.gains[key]>0:
  row.value.add_theme_color_override("font_color",BLUE)
  row.gain.pivot_offset=row.gain.size*.5
  row.gain.scale=Vector2.ONE*1.18;accent.parallel().tween_property(row.gain,"scale",Vector2.ONE,.18)

func begin(cue: Callable):
 appearance=create_tween();appearance.tween_property(self,"entrance",1.0,.16).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
 motion=create_tween()
 if leveled:
  motion.tween_property(meter,"value",100.0,.25)
  motion.tween_callback(rollover.bind(cue))
 motion.tween_property(meter,"value",100.0 if record.unit.level>=maximum_level else float(record.unit.xp),.35)
 if record.unit.level>=maximum_level:motion.tween_callback(func():experience.text="LEVEL LIMIT REACHED")
 if leveled:
  for stat in STATS:
   motion.tween_callback(reveal_stat.bind(stat[0]));motion.tween_interval(.075)

func rollover(cue: Callable):
 meter.value=0
 meter_flash.modulate.a=.84
 var light=create_tween();light.tween_property(meter_flash,"modulate:a",0.0,.23)
 cue.call()

func _draw():
 if not leveled:return
 var frame=Rect2(10,4,size.x-20,45)
 draw_style_box(level_header,frame)
 draw_texture_rect(SCROLL,frame,true,Color(1,1,1,.10))
 draw_style_box(level_header,Rect2(content.position+Vector2(12,61),Vector2(170,247)))
 for i in range(STATS.size()):
  draw_rect(Rect2(content.position+Vector2(194,118+i*29),Vector2(420,27)),Color("e2dbc5") if i%2==0 else Color("f4efdf"))
 draw_line(Vector2(22,314),Vector2(size.x-22,314),Color("bba16d"),1)
