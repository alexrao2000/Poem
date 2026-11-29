extends RefCounted
## Nine-slice plates preserve their cut corners on compact commands and wide sheets.

const TYPEFACE=preload("res://assets/fonts/CormorantGaramond.ttf")
const PARCHMENT=preload("res://assets/ui/plates/parchment.png")
const INDIGO=preload("res://assets/ui/plates/indigo.png")
const ASH=preload("res://assets/ui/plates/ash.png")
const FOCUS=preload("res://assets/ui/plates/focus.png")
const STATES=["normal","hover","pressed","disabled"]
const INK_STATES=["font_color","font_hover_color","font_pressed_color","font_focus_color","font_hover_pressed_color","font_disabled_color"]
const BUTTONS={
 "Button":[preload("res://assets/ui/plates/bone.png"),preload("res://assets/ui/plates/bone-hover.png"),preload("res://assets/ui/plates/bone-pressed.png"),ASH],
 "CommandButton":[preload("res://assets/ui/plates/gold.png"),preload("res://assets/ui/plates/gold-hover.png"),preload("res://assets/ui/plates/gold-pressed.png"),ASH],
 "TitleAction":[preload("res://assets/ui/plates/steel.png"),preload("res://assets/ui/plates/steel-hover.png"),preload("res://assets/ui/plates/steel-pressed.png"),preload("res://assets/ui/plates/steel.png")],
}
const INK=Color("3b3025")
const LIGHT=Color("ffefcb")
const GOLD=Color("d6ae69")
static var command_font: FontVariation
static var display_font: FontVariation

static func display() -> FontVariation:
 if display_font==null:
  display_font=FontVariation.new()
  display_font.base_font=TYPEFACE
  display_font.variation_embolden=.37
 return display_font

static func action_font() -> FontVariation:
 if command_font==null:
  command_font=FontVariation.new()
  command_font.base_font=TYPEFACE
  command_font.variation_embolden=.68
 return command_font

static func plate(texture: Texture2D,edge: int,horizontal: int,vertical: int) -> StyleBoxTexture:
 var style=StyleBoxTexture.new()
 style.texture=texture
 for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]:
  style.set_texture_margin(side,edge)
  style.set_content_margin(side,horizontal if side in [SIDE_LEFT,SIDE_RIGHT] else vertical)
 return style

static func sheet(dark=false,horizontal=18,vertical=12) -> StyleBoxTexture:
 return plate(INDIGO if dark else PARCHMENT,20,horizontal,vertical)

static func build() -> Theme:
 var theme=Theme.new()
 theme.default_font_size=17
 theme.set_color("font_color","Label",Color("443e36"))
 theme.set_stylebox("panel","PanelContainer",sheet())
 theme.set_type_variation("CommandButton","Button")
 theme.set_type_variation("TitleAction","Button")
 for type in BUTTONS:
  var dark=type=="TitleAction"
  var ink=LIGHT if dark else INK
  theme.set_font("font",type,action_font())
  theme.set_font_size("font_size",type,21 if type=="CommandButton" else 20)
  for state in INK_STATES:
   theme.set_color(state,type,ink)
  theme.set_color("font_disabled_color",type,Color("a9b0af") if dark else Color("695c49"))
  for index in STATES.size():
   var style=plate(BUTTONS[type][index],14,14,8)
   if dark and STATES[index]=="disabled":style.modulate_color=Color("b9bdb8")
   theme.set_stylebox(STATES[index],type,style)
  theme.set_stylebox("focus",type,plate(FOCUS,14,14,8))
 return theme

static func dark_commands(theme: Theme):
 for state in STATES:theme.set_stylebox(state,"Button",theme.get_stylebox(state,"TitleAction"))
 for state in INK_STATES:theme.set_color(state,"Button",theme.get_color(state,"TitleAction"))

static func size_actions(theme: Theme,compact: bool):
 for type in BUTTONS:
  for state in STATES:
   var style=theme.get_stylebox(state,type)
   var inset=5 if compact else 8
   if style.content_margin_top==inset:continue
   var sized=style.duplicate()
   sized.content_margin_top=inset;sized.content_margin_bottom=inset
   theme.set_stylebox(state,type,sized)

static func primary(button: Button) -> Button:
 button.theme_type_variation="CommandButton"
 return button

static func title_action(button: Button) -> Button:
 button.theme_type_variation="TitleAction"
 return button

class Divider extends Control:
 func _init():
  mouse_filter=Control.MOUSE_FILTER_IGNORE
  custom_minimum_size.y=13
  resized.connect(queue_redraw)

 func _draw():
  var y=size.y*.5
  var brass=Color("aa854e")
  draw_line(Vector2(0,y),Vector2(20,y),Color("e1c594"),1.4,true)
  draw_colored_polygon(PackedVector2Array([Vector2(28,y-5),Vector2(33,y),Vector2(28,y+5),Vector2(23,y)]),GOLD)
  draw_line(Vector2(38,y),Vector2(size.x,y),brass,1,true)
  draw_line(Vector2(38,y+3),Vector2(size.x-16,y+3),Color(.67,.52,.31,.38),1,true)
