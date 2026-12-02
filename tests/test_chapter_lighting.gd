extends SceneTree

const Draft=preload("res://scripts/campaign_draft.gd")
const Lighting=preload("res://scripts/battlefield_lighting.gd")
const Shutdown=preload("helpers/game_shutdown.gd")

func _initialize():
 call_deferred("run")

func run():
 var app=load("res://main.tscn").instantiate()
 app.settings_path="";app.save_path="/private/tmp/poem-editor-light-%d.json"%Time.get_ticks_usec()
 root.add_child(app);await process_frame
 var saved=app.game.save_data("camp").duplicate(true)
 var saved_light=app.lighting_state()
 var draft=Draft.new();draft.load_roads_between_template()
 app.campaign_draft=draft;app.campaign_editor_chapter=17
 app.show_campaign_editor("title");await process_frame
 var editor=app.campaign_editor
 assert(editor.selected==17)
 var toggle=editor.find_child("EditorLightingOverride",true,false)
 var fields=editor.find_child("EditorLightingFields",true,false)
 assert(toggle.is_visible_in_tree() and not fields.is_visible_in_tree())
 toggle.button_pressed=true
 var sun=editor.find_child("EditorLighting_sun",true,false)
 var haze=editor.find_child("EditorLighting_haze",true,false)
 assert(fields.is_visible_in_tree() and sun.color==Color(Lighting.SCENERY.lantern_quay.sun))
 sun.color=Color("cedff8");sun.color_changed.emit(sun.color)
 haze.value=.19
 sun.popup_closed.emit()
 var layout=draft.data.chapters[17].level
 assert(layout.lighting.sun=="cedff8" and is_equal_approx(layout.lighting.haze,.19))
 var copy=Draft.new()
 assert(copy.decode(draft.encode()).is_empty())
 assert(copy.compile().content.chapters[17].lighting.sun=="cedff8")
 for width in [720,1440]:
  root.size=Vector2i(width,800)
  await process_frame;await process_frame
  assert(fields.get_global_rect().end.x<=editor.get_global_rect().end.x+1)
  assert(sun.get_global_rect().size.x>=sun.get_minimum_size().x)
 editor.grid.cursor=Vector2i(6,4)
 editor.find_child("EditorPreviewArena",true,false).pressed.emit()
 await process_frame
 assert(app.screen=="arena_preview")
 var preview=app.lighting_state()
 assert(preview.color==Color("cedff8") and is_equal_approx(preview.fog.fog_density,.19))
 assert(preview.top==Color(Lighting.SCENERY.lantern_quay.top))
 app.close_model_view();await process_frame;await process_frame
 assert(app.screen=="campaign_editor" and app.game.save_data("camp")==saved)
 assert(app.lighting_state().top==saved_light.top)
 editor=app.campaign_editor
 toggle=editor.find_child("EditorLightingOverride",true,false)
 fields=editor.find_child("EditorLightingFields",true,false)
 assert(toggle.button_pressed)
 toggle.button_pressed=false
 assert(not layout.has("lighting") and not fields.is_visible_in_tree())
 assert(Lighting.resolve("harbor","lantern_quay",{"top":"invalid","energy":-4})==Lighting.SCENERY.lantern_quay)
 assert(Lighting.resolve("valley_table","",{"horizon":"804473"}).horizon=="804473")
 await Shutdown.dispose(app)
 print("PASS: chapter lighting overrides use shared defaults, fit at two editor widths, persist through draft export, appear in a real arena preview, and reset to the map’s preset")
 quit()
