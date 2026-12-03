extends RefCounted
## Nine-slice plates preserve their cut corners on compact commands and wide sheets.

const POEM_STANDARD=preload("res://assets/fonts/PoemStandard.ttf")
const READING_FACE=preload("res://assets/fonts/CormorantGaramond.ttf")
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
static var display_font: FontVariation
static var small_caps_font: FontVariation
static var reading_face: FontVariation
static var body_font: FontVariation

static func display() -> Font:
 if display_font==null:
  display_font=FontVariation.new()
  display_font.base_font=POEM_STANDARD
  display_font.fallbacks=[READING_FACE]
 return display_font

static func small_caps() -> Font:
 if small_caps_font==null:
  small_caps_font=FontVariation.new()
  small_caps_font.base_font=POEM_STANDARD
  small_caps_font.fallbacks=[READING_FACE]
  small_caps_font.opentype_features={"smcp":1}
 return small_caps_font

static func reading_font() -> Font:
 if reading_face==null:
  reading_face=FontVariation.new()
  reading_face.base_font=READING_FACE
  reading_face.variation_embolden=.37
 return reading_face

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
 if body_font==null:
  body_font=FontVariation.new()
  body_font.base_font=ThemeDB.fallback_font
  body_font.fallbacks=[POEM_STANDARD,READING_FACE]
 theme.default_font=body_font
 theme.set_color("font_color","Label",Color("443e36"))
 theme.set_stylebox("panel","PanelContainer",sheet())
 theme.set_stylebox("panel","TooltipPanel",sheet(true,12,8))
 theme.set_color("font_color","TooltipLabel",LIGHT)
 theme.set_font("font","TooltipLabel",display())
 theme.set_font_size("font_size","TooltipLabel",19)
 theme.set_stylebox("panel","PopupMenu",sheet(true,12,9))
 theme.set_stylebox("hover","PopupMenu",plate(BUTTONS.TitleAction[1],14,7,4))
 theme.set_font("font","PopupMenu",display())
 theme.set_font_size("font_size","PopupMenu",19)
 theme.set_color("font_color","PopupMenu",LIGHT)
 theme.set_color("font_hover_color","PopupMenu",Color("fff3d7"))
 theme.set_color("font_disabled_color","PopupMenu",Color("a9b0af"))
 theme.set_color("font_accelerator_color","PopupMenu",GOLD)
 theme.set_color("font_separator_color","PopupMenu",GOLD)
 theme.set_constant("v_separation","PopupMenu",10)
 theme.set_constant("item_start_padding","PopupMenu",9)
 theme.set_constant("item_end_padding","PopupMenu",12)
 var window_frame=sheet(true)
 window_frame.set_expand_margin(SIDE_TOP,36)
 window_frame.set_expand_margin(SIDE_BOTTOM,8)
 window_frame.set_expand_margin(SIDE_LEFT,8)
 window_frame.set_expand_margin(SIDE_RIGHT,8)
 var inactive_frame=window_frame.duplicate() as StyleBoxTexture
 inactive_frame.modulate_color=Color("bbbfba")
 theme.set_stylebox("embedded_border","Window",window_frame)
 theme.set_stylebox("embedded_unfocused_border","Window",inactive_frame)
 theme.set_font("title_font","Window",display())
 theme.set_font_size("title_font_size","Window",22)
 theme.set_color("title_color","Window",LIGHT)
 theme.set_constant("title_height","Window",38)
 theme.set_constant("close_h_offset","Window",22)
 theme.set_constant("close_v_offset","Window",25)
 var window_body=StyleBoxFlat.new()
 window_body.bg_color=Color("f5ead0")
 window_body.border_color=GOLD
 window_body.border_width_top=1
 window_body.content_margin_left=16
 window_body.content_margin_right=16
 window_body.content_margin_top=12
 window_body.content_margin_bottom=12
 theme.set_stylebox("panel","AcceptDialog",window_body)
 theme.set_constant("buttons_separation","AcceptDialog",8)
 theme.set_type_variation("CommandButton","Button")
 theme.set_type_variation("TitleAction","Button")
 for type in BUTTONS:
  var dark=type=="TitleAction"
  var ink=LIGHT if dark else INK
  theme.set_font("font",type,small_caps() if type=="CommandButton" else display())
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
