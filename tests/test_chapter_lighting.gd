extends SceneTree

const Draft=preload("res://scripts/campaign_draft.gd")
const Lighting=preload("res://scripts/battlefield_lighting.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
const Debug=preload("res://scripts/debug_experiments.gd")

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
 layout.rain={"first":3,"length":2}
 var authored=draft.encode()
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
 root.size=Vector2i(720,640);root.content_scale_size=root.size
 await process_frame;await process_frame
 var scheduled=app.ui.find_child("EditorPreviewScheduledRain",true,false)
 assert(not scheduled.button_pressed and root.get_visible_rect().encloses(scheduled.get_global_rect()))
 scheduled.button_pressed=true;await process_frame
 assert(app.stage.get_node("AmbientDrift").kind=="rain" and app.field_audio.requested_theme=="rain")
 var rain=app.lighting_state()
 assert(rain.sky_cover!=preview.sky_cover and rain.energy<preview.energy)
 assert(app.ui.get_node("CombatCaption").text.ends_with(" · Rain"))
 scheduled.button_pressed=false;await process_frame
 assert(app.lighting_state()==preview)
 assert(draft.encode()==authored and app.game.save_data("camp")==saved)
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
 await verify_scheduled_snow(app,draft,saved)
 await verify_harbor_mist(app)
 await Shutdown.dispose(app)
 print("PASS: chapter lighting overrides use shared defaults, fit at two editor widths, persist through draft export, appear in a real arena preview, and reset to the map’s preset")
 quit()

func verify_scheduled_snow(app,draft,saved: Dictionary):
 var editor=app.campaign_editor
 editor.select_chapter(draft.index_for("chapter_07"))
 var tile=Vector2i(9,2)
 editor.grid.cursor=tile
 var first_turn: int=editor.level().snow.first
 var authored: String=draft.encode()
 editor.find_child("EditorPreviewArena",true,false).pressed.emit()
 await process_frame;await process_frame
 assert(app.screen=="arena_preview")
 assert(not app.stage.has_node("Snowdrift") and app.field_audio.requested_theme=="mountain")
 var snow=app.ui.find_child("EditorPreviewScheduledSnow",true,false)
 var direction=app.ui.find_child("EditorArenaApproach",true,false)
 assert(not snow.button_pressed and root.get_visible_rect().encloses(snow.get_global_rect()))
 assert(direction.item_count==4 and direction.text=="From West")
 assert(root.get_visible_rect().encloses(direction.get_global_rect()))
 assert(snow.tooltip_text=="Preview snow on turn %d."%first_turn)
 snow.button_pressed=true;await process_frame
 assert(app.stage.get_node("AmbientDrift").kind=="snow" and app.stage.has_node("Snowdrift"))
 assert(app.field_audio.requested_theme=="snow")
 assert(app.ui.get_node("CombatCaption").text.ends_with(" · Snow"))
 var west_wind=app.stage.get_node("AmbientDrift").snow_direction
 direction.select(1);direction.item_selected.emit(1);await process_frame
 var north_wind=app.stage.get_node("AmbientDrift").snow_direction
 assert(direction.text=="From North" and direction.get_item_metadata(1)==tile+Vector2i.UP)
 assert(snow.button_pressed and app.field_audio.requested_theme=="snow")
 assert(not north_wind.is_equal_approx(west_wind))
 assert(app.ui.get_node("CombatCaption").text.ends_with("9, 2 · Snow"))
 snow.button_pressed=false;await process_frame
 assert(not app.stage.has_node("Snowdrift") and app.field_audio.requested_theme=="mountain")
 snow.button_pressed=true;await process_frame
 app.close_model_view();await process_frame;await process_frame
 assert(app.screen=="campaign_editor" and app.campaign_editor.grid.cursor==tile)
 assert(draft.encode()==authored and app.game.save_data("camp")==saved)
 app.campaign_editor.grid.cursor=Vector2i.ZERO
 app.campaign_editor.find_child("EditorPreviewArena",true,false).pressed.emit()
 await process_frame
 direction=app.ui.find_child("EditorArenaApproach",true,false)
 assert(direction.item_count==2 and direction.text=="From East")
 app.close_model_view();await process_frame;await process_frame
 print("PASS: Windscar editor preview toggles snow cover, drifts and storm ambience, then restores the selected tile and draft")

func verify_harbor_mist(app):
 app.close_campaign_editor()
 var edition=app.roads_between_campaign()
 app.game=app.Rules.new(edition.content)
 assert(Debug.start(app.game,"harbor_quay_lamps",app.Rules.DEFAULT_COMBAT_SEED))
 var game=app.game
 var scout=game.living("player").filter(func(unit):return unit.id=="sera")[0]
 var porter=game.at(Vector2i(8,4))
 var guard=game.at(Vector2i(9,3))
 assert(game.move_unit(porter,Vector2i(9,4)) and game.wait_unit(porter))
 scout.x=8;scout.y=4
 assert(game.can_attack(scout,guard))
 app.make_map(false);app.show_battle()
 var before=app.lighting_state()
 assert(before.horizon==Color(Lighting.SCENERY.harbor_mist.horizon) and not before.fog.fog_enabled)
 var sampled=[false]
 var observe=func():
  if not app.stage.visible:return
  var light=app.lighting_state()
  assert(light.horizon==before.horizon and light.fog.fog_enabled)
  assert(light.fog.fog_depth_end==31.0 and is_equal_approx(light.fog.fog_density,.72))
  sampled[0]=true
 process_frame.connect(observe)
 await app.cinematic(scout,guard,[{"actor":scout.id,"target":guard.id,"damage":1,"remaining":guard.hp-1,"hit":true,"crit":false}])
 process_frame.disconnect(observe)
 assert(sampled[0] and app.lighting_state()==before)
 game.trials.flags.fog=false;app.make_map(false)
 assert(app.lighting_state().horizon==Color(Lighting.CHAPTERS.harbor.horizon))
 print("PASS: Glass Harbor’s sea mist follows the fog toggle, carries into combat and restores the same tactical palette")
