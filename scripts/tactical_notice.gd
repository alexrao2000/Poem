extends PanelContainer

const EDGE=22.0
const GAP=14.0
const TOP=110.0
const MAX_WIDTH=600.0
const MIN_BETWEEN_CARDS=280.0

var terrain: Control
var commands: Control
var message: Label

func configure(label: Label,terrain_card: Control,command_plate: Control):
 message=label
 terrain=terrain_card
 commands=command_plate
 get_parent().resized.connect(arrange)
 for card in [terrain,commands]:
  card.resized.connect(arrange)
  card.visibility_changed.connect(arrange)
 minimum_size_changed.connect(fit_height)
 arrange.call_deferred()

func arrange():
 if not is_inside_tree():return
 var host=get_parent() as Control
 var left=EDGE
 var right=host.size.x-EDGE
 var top=TOP
 if is_instance_valid(commands) and commands.visible:
  right=minf(right,commands.position.x-GAP)
 if is_instance_valid(terrain) and terrain.visible:
  var terrain_edge=terrain.position.x+terrain.size.x+GAP
  if right-terrain_edge>=MIN_BETWEEN_CARDS:left=terrain_edge
  else:top=maxf(top,terrain.position.y+terrain.size.y+GAP)
 var text_width=message.get_theme_font("font").get_string_size(message.text,HORIZONTAL_ALIGNMENT_CENTER,-1,message.get_theme_font_size("font_size")).x
 var padding=get_theme_stylebox("panel").get_minimum_size()
 var width=minf(minf(MAX_WIDTH,ceilf(text_width+padding.x)),maxf(padding.x+1,right-left))
 position=Vector2(clampf((host.size.x-width)*.5,left,maxf(left,right-width)),top)
 message.size.x=width-padding.x
 size=Vector2(width,0)

func fit_height():
 size.y=get_combined_minimum_size().y
