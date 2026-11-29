extends SceneTree
const Shutdown=preload("helpers/game_shutdown.gd")
const Backdrop=preload("res://scripts/title_backdrop.gd")
const InterfaceSkin=preload("res://scripts/interface_skin.gd")
func _initialize():call_deferred("run")

func press(app,caption):
 var buttons=app.ui.find_children("*","Button",true,false).filter(func(button):return button.text==caption)
 assert(buttons.size()==1 and not buttons[0].disabled,"Title action remains available: "+caption)
 buttons[0].pressed.emit()

func inspect(app):
 var backdrop=app.ui.get_node("TitleBackdrop")
 assert(backdrop.mouse_filter==Control.MOUSE_FILTER_IGNORE,"Illustration cannot steal menu input")
 for node in [app.world,app.pieces,app.markers]:assert(not node.visible and node.process_mode==Node.PROCESS_MODE_DISABLED,"Covered map rendering and animation are suspended")

func run():
 var frames=0
 for size in [Vector2(1024,640),Vector2(1280,720),Vector2(1440,900)]:
  for time in range(0,630,3):
   var rect=Backdrop.framing(size,time)
   assert(rect.encloses(Rect2(Vector2.ZERO,size)),"Slow drift never reveals an empty border")
   assert(is_equal_approx(rect.size.x/rect.size.y,1.5),"Painting retains its source aspect ratio")
   var banner=Rect2(rect.position+Vector2(1180,135)*rect.size.x/1536,Vector2(285,400)*rect.size.x/1536)
   assert(Rect2(Vector2.ZERO,size).encloses(banner),"Main banner body remains visible through every sampled crop")
   assert(banner.position.x>528,"Banner stays clear of the title menu")
   frames+=1
 var host=Control.new();root.add_child(host);host.size=Vector2(1280,720)
 var visible_scene=Node3D.new();var hidden_scene=Node3D.new();root.add_child(visible_scene);root.add_child(hidden_scene)
 hidden_scene.hide();hidden_scene.process_mode=Node.PROCESS_MODE_PAUSABLE
 var image=Backdrop.new();image.configure(host,[visible_scene,hidden_scene]);await process_frame
 assert(image.size==host.size)
 image.hide();var elapsed=image.elapsed;image._process(2);assert(image.elapsed==elapsed,"Hidden illustration suspends its clock")
 image.show();image._process(.1);assert(image.elapsed>elapsed)
 image.queue_free();await process_frame
 assert(visible_scene.visible and visible_scene.process_mode==Node.PROCESS_MODE_INHERIT)
 assert(not hidden_scene.visible and hidden_scene.process_mode==Node.PROCESS_MODE_PAUSABLE,"Departure restores each scene's original state")
 host.queue_free();visible_scene.queue_free();hidden_scene.queue_free();await process_frame
 var app=load("res://main.tscn").instantiate();app.settings_path="";app.save_path="/private/tmp/poem-title-illustration-test.json"
 root.add_child(app);await process_frame;inspect(app)
 var display_font=InterfaceSkin.display()
 var command_font=InterfaceSkin.small_caps()
 assert(display_font.get_font_name()=="Poem Standard" and command_font.get_font_name()=="Poem Standard")
 assert(command_font.get_string_size("Begin the chronicle").x!=display_font.get_string_size("Begin the chronicle").x,"Primary actions shape with small caps")
 for character in "AaZz09é’·…→×":
  assert(InterfaceSkin.POEM_STANDARD.has_char(character.unicode_at(0)),"Poem Standard includes "+character)
 for dimensions in [Vector2(720,640),Vector2(1440,900)]:
  app.ui.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT);app.ui.size=dimensions
  await process_frame;await process_frame
  var plate=app.ui.get_node("TitleMenuPlate")
  assert(Rect2(Vector2.ZERO,dimensions).encloses(plate.get_rect()),"The title fits the short viewport")
  assert(plate.find_child("TitleWordmark",true,false).get_theme_font("font")==display_font)
  for button in plate.find_children("*","Button",true,false):
   var font=button.get_theme_font("font")
   assert(font==(command_font if button.text=="Begin the chronicle" else display_font))
   var style=button.get_theme_stylebox("normal")
   assert(style is StyleBoxTexture and button.get_theme_stylebox("focus") is StyleBoxTexture)
   var width=font.get_string_size(button.text,HORIZONTAL_ALIGNMENT_LEFT,-1,button.get_theme_font_size("font_size")).x
   assert(width+style.get_minimum_size().x<=button.size.x+1,"The title commands have room for the full name")
 var roster=app.game.roster.duplicate(true)
 press(app,"Credits");inspect(app);press(app,"Return to title");inspect(app)
 press(app,"Options");inspect(app);press(app,"Apply and return [Esc]");inspect(app)
 press(app,"Transfer a local save");inspect(app);press(app,"Return [Esc]");inspect(app)
 assert(app.game.roster==roster,"Title browsing preserves character progression")
 press(app,"Begin the chronicle");assert(app.screen=="campaign_rules")
 press(app,"Begin the chronicle");assert(app.screen=="dialogue" and not app.ui.has_node("TitleBackdrop"))
 assert(app.game.content.chapters.size()==13,"The normal title flow opens the chronicle with the Valley battle")
 assert(app.ui.get_node("DialogueBackdrop").covered.all(func(entry):return entry.visible and entry.process_mode==Node.PROCESS_MODE_INHERIT),"Title releases its scene before the conversation acquires it")
 app.finish_dialogue();assert(app.screen=="camp")
 assert(app.ui.has_node("CouncilBackdrop") and not app.world.visible and not app.pieces.visible,"Finishing the opening hands scene suspension to the opaque council")
 assert(app.ui.get_node("CouncilBackdrop").covered.slice(0,3).all(func(entry):return entry.visible and entry.process_mode==Node.PROCESS_MODE_INHERIT),"Dialogue restores the underlying scene before council takes ownership")
 app.show_options("camp");assert(not app.ui.has_node("TitleBackdrop"),"Camp options retain their campaign context")
 await Shutdown.dispose(app);await process_frame
 print("PASS: %d title crop samples, banner visibility, nonblocking input, hidden-scene suspension/restoration and real title-menu navigation"%frames)
 quit()
