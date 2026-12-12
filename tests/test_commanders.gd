extends SceneTree
const Commanders=preload("res://scripts/commanders.gd")
const Portraits=preload("res://scripts/portraits.gd")
const Fighters=preload("res://scripts/fighters.gd")
const Rules=preload("res://scripts/rules.gd")
const Cutin=preload("res://scripts/critical_cutin.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
const Vertices=preload("helpers/authored_vertices.gd")
var observed_cutin=false

func _initialize():call_deferred("run")

func watch_cutin(node):
 if not node is Cutin:return
 await process_frame
 assert(node.get_node("Quote").text==Commanders.profiles["Regent Vael"].critical_quote,"Real commander critical uses its own authored call")
 assert(node.get_node("Portrait").texture.atlas.atlas.resource_path.ends_with("commanders-v1.png"),"Real critical uses the commander's own eye crop")
 observed_cutin=true

func run():
 var rules=Rules.new();var portraits=Portraits.new();var painter=Fighters.new()
 var stage=Node3D.new();root.add_child(stage);var host=Control.new();root.add_child(host)
 var seen=[];var regions=[];var forecasts={};var class_looks=painter.enemy_looks.duplicate(true);var layouts=0
 assert(Commanders.profiles.size()==12)
 for chapter in range(12):
  rules.chapter=chapter;rules.start_battle()
  var boss=rules.units.filter(func(unit):return unit.get("boss",false))[0]
  var entry=Commanders.profile(boss);assert(not entry.is_empty() and entry.job==boss.job)
  var saved=rules.save_data("battle").duplicate(true);var rng=rules.rng.state
  var portrait=portraits.get_unit_portrait(boss);var critical=portraits.get_critical_portrait(boss)
  verify_forecast_portrait(portraits,boss,entry.id,forecasts)
  assert(portrait not in seen and portrait.filter_clip and portrait.atlas.get_size()==Vector2(1254,1254),"Reused enemy IDs select twelve separate isolated portrait regions")
  for region in regions:assert(not region.intersects(portrait.region),"No commander portrait samples a neighboring cell")
  assert(Rect2(Vector2.ZERO,portrait.atlas.get_size()).encloses(portrait.region))
  assert(critical.atlas==portrait and critical.filter_clip and Rect2(Vector2.ZERO,portrait.get_size()).encloses(critical.region),"Critical crop belongs to this portrait and remains inside its measured region")
  seen.append(portrait);regions.append(portrait.region)
  var actor=painter.build(stage,boss,Vector3.ZERO)
  assert(actor.get_meta("commander","")==entry.id and actor.get_meta("costume_colors").cloth==Color(entry.appearance.cloth) and actor.get_meta("costume_colors").cape==Color(entry.appearance.cape),"Each commander receives its own model palette")
  if entry.appearance.has("crest") or entry.appearance.has("circlet"):
   var color=Color(entry.appearance.get("crest",entry.appearance.get("circlet","ffffff")))
   assert(actor.bones.Head.find_children("*","MeshInstance3D",true,false).any(func(mesh):return mesh.material_override is StandardMaterial3D and mesh.material_override.albedo_color==color),"Commander's actual crest/jewel material survives head batching")
  actor.queue_free();await process_frame
  var ordinary=boss.duplicate(true);ordinary.boss=false
  assert(Commanders.profile(ordinary).is_empty() and portraits.get_unit_portrait(ordinary)!=portrait,"An ordinary soldier with a matching name keeps class art")
  actor=painter.build(stage,ordinary,Vector3.ZERO)
  assert(not actor.has_meta("commander") and actor.get_meta("costume_colors").cloth==Color(painter.enemy_looks[ordinary.job].cloth),"Commander colors cannot leak into following ordinary models")
  actor.queue_free();await process_frame
  var wrong=boss.duplicate(true);wrong.job="Ranger" if boss.job!="Ranger" else "Knight";assert(Commanders.profile(wrong).is_empty())
  wrong=boss.duplicate(true);wrong.team="player";assert(Commanders.profile(wrong).is_empty())
  wrong=boss.duplicate(true);wrong.name="Unknown commander";assert(Commanders.profile(wrong).is_empty() and portraits.get_unit_portrait(wrong)!=null,"Unknown old/custom commanders retain a usable class fallback")
  for size_value in [Vector2(1024,640),Vector2(1280,720),Vector2(1440,900)]:
   host.size=size_value
   var cutin=Cutin.new();cutin.configure(host,boss,critical,entry.critical_quote);await process_frame
   for key in ["Heading","Quote"]:
    var label=cutin.get_node(key)
    assert(label.get_line_count()<=label.get_visible_line_count(),"Every commander's name and call fit its critical panel")
    assert(cutin.get_rect().size.x>=label.position.x+label.size.x)
   cutin.queue_free();await process_frame;layouts+=1
  assert(rules.save_data("battle")==saved and rules.rng.state==rng,"Commander appearance never changes chapter or battle data")
 assert(painter.enemy_looks==class_looks,"Shared class profiles remain unchanged")
 stage.queue_free();host.queue_free();await process_frame
 var app=load("res://main.tscn").instantiate();app.settings_path="";app.save_path="/private/tmp/poem-commanders-test.json";root.add_child(app);await process_frame
 for chapter in range(12):
  app.game.chapter=chapter;app.game.start_battle();app.make_map();app.show_battle();await process_frame
  var boss=app.game.units.filter(func(unit):return unit.get("boss",false))[0];var actor=app.unit_nodes[boss.id]
  assert(actor.visual_id=="commander."+Commanders.portrait_profile(boss).id)
  var badge=actor.get_node("CommanderInsignia")
  assert(badge.no_depth_test and badge.billboard==BaseMaterial3D.BILLBOARD_ENABLED,"Commander crown remains a clear upright map marker")
  var point=app.camera.unproject_position(badge.global_position)
  assert(actor.screen_bounds(app.camera).has_point(point) and app.pick_map_unit(point)==boss,"Clicking the crown selects its commander")
  for unit in app.game.units:
   if not unit.get("boss",false):assert(not app.unit_nodes[unit.id].has_node("CommanderInsignia"),"Only the actual chapter commander receives a crown")
 var boss=app.game.units.filter(func(unit):return unit.get("boss",false))[0]
 app.ui.child_entered_tree.connect(watch_cutin);app.skip_combat=false
 await app.critical_cutin(boss)
 await process_frame
 assert(observed_cutin and not app.ui.has_node("CriticalCutin"),"Commander cut-in cleans up through the real presentation path")
 await verify_voss_combat(app)
 await verify_fitted_base_commanders(app)
 await verify_charter_officers(app,forecasts)
 assert(forecasts.size()==7 and portraits.commander_forecasts.size()==25)
 print("PASS: all 25 named commanders have distinct transparent forecast crops across seven sheets")
 await Shutdown.dispose(app);await process_frame
 print("PASS: twelve isolated named commander portraits/model palettes, %d critical layouts, ordinary/custom fallbacks, shared-class isolation, clickable map crowns and real unique critical call"%layouts)
 quit()

func verify_voss_combat(app):
 app.game.chapter=0;app.game.start_battle()
 app.preferences.values.character_models="revised"
 app.prepare_stage_preview({"environment":"village"})
 var voss=app.game.living("enemy")[0]
 var actor=app.make_fighter(voss,Vector3.ZERO)
 await process_frame
 assert(actor.model.get_meta("company_art","")=="voss" and actor.get_meta("commander","")=="voss")
 var rig=actor.model.get_node("Rig/Armature/Skeleton3D")
 var faceplate=rig.get_node("CompanyHead").mesh
 var mask_surfaces=[]
 for index in faceplate.get_surface_count():mask_surfaces.append(faceplate.surface_get_material(index).resource_name.get_slice(".",0))
 assert("Faceplate" in mask_surfaces and "VisorSlit" in mask_surfaces and "Thread" in mask_surfaces)
 var uniform=rig.get_node("CompanyCostume").mesh
 var armor_surfaces=[]
 for index in uniform.get_surface_count():armor_surfaces.append(uniform.surface_get_material(index).resource_name)
 assert("Faceplate" in armor_surfaces and "Steel" in armor_surfaces and "Trim" in armor_surfaces)
 assert(rig.get_node("CompanyMotion").gesture.peak==.52)
 assert(rig.get_node("WeaponHand/Grip/Weapon").get_meta("equipment")==voss.item)
 var surfaces=Vertices.prepare(actor,func(material):
  return not (material is ShaderMaterial and material.shader.resource_path.ends_with("character.gdshader") and material.get_shader_parameter("cloth_floor_enabled")))
 actor.set_process(false);actor.pose("down",.01)
 var fall=actor.player.get_animation("Death01")
 for index in range(17):
  actor.player.seek(fall.length*index/16.0,true,true);actor.player.pause();actor.refresh_skeleton()
  assert(Vertices.minimum(actor,surfaces)>.006,"Voss’s fitted armor clears the ground through his fall")
 actor.queue_free();await process_frame
 app.debug_session.begin(app.game,"battle")
 app.show_commander_model_view(0);await process_frame
 assert(app.preview_actor.model.get_meta("company_art","")=="voss")
 var actions=app.stage.get_node("PreviewActionPlayer")
 actions.play("strike");await actions.finished
 assert(app.preview_actor.pose_name=="strike" and app.preview_actor.weapon_trail_points().size()==2)
 app.close_model_view();app.debug_session.end(app.game)
 print("PASS: Voss’s first chapter and Debug study use his fitted faceplate and mantle, live sword sockets, and seventeen clear fall poses")

func verify_fitted_base_commanders(app):
 for entry in [[1,"renn","Steel","Plume","pike"],[2,"cale","Hood","Mask","recurve"],
  [3,"ash","Hood","Jewel","thunder"],[4,"orr","Faceplate","Plume","pike"],
  [5,"vale","Faceplate","SurveySeam","tempered_sword"],[6,"kest","Faceplate","Plume","pike"],
  [7,"mal","Faceplate","VisorSlit","javelin"],[8,"sen","Hood","Jewel","thunder"],
  [9,"flint","Faceplate","VisorSlit","pike"],[10,"regent_guard","Linen","Plume","javelin"],
  [11,"vael","Hood","Jewel","thunder"]]:
  app.game.chapter=entry[0];app.game.start_battle()
  var unit=app.game.living("enemy")[0]
  app.prepare_stage_preview({"environment":app.game.info().environment})
  var actor=app.make_fighter(unit,Vector3.ZERO)
  await process_frame
  assert(actor.model.get_meta("company_art","")==entry[1] and actor.get_meta("commander","")==entry[1])
  var rig=actor.model.get_node("Rig/Armature/Skeleton3D")
  for part in [["CompanyCostume",entry[2]],["CompanyHead",entry[3]]]:
   var mesh=rig.get_node(part[0]).mesh
   assert(range(mesh.get_surface_count()).any(func(index):return mesh.surface_get_material(index).resource_name.get_slice(".",0)==part[1]))
  assert(unit.item==entry[4])
  if unit.weapon=="magic":assert(actor.socket_node("projectile")==rig.get_node("CastingHand/Release"))
  elif unit.weapon=="sword":assert(actor.weapon_trail_points().size()==2)
  else:
   var held=actor.socket_node("projectile")
   if unit.weapon=="bow":held=held.get_parent()
   assert(held.get_meta("equipment")==entry[4])
  assert(not rig.get_node("CompanyMotion").gesture.is_empty())
  if unit.job=="Knight":assert(not rig.get_node("KnightCuirass").is_visible_in_tree())
  if entry[1]=="mal":
   assert(not rig.get_node("KnightFauld").is_visible_in_tree() and actor.poses.throw.clip=="LanceThrow")
  if entry[1]=="vael":assert(actor.get_meta("source_model","").ends_with("study_enemy_arcanist_male.tscn"))
  if entry[1]=="orr":
   assert(actor.mount.get_meta("mount_appearance").coat=="443538")
   assert(actor.mount.rein_grip_position().is_finite() and actor.ground_contact_position().is_finite())
  else:
   var surfaces=Vertices.prepare(actor,func(material):
    return not (material is ShaderMaterial and material.shader.resource_path.ends_with("character.gdshader") and material.get_shader_parameter("cloth_floor_enabled")))
   actor.set_process(false);actor.pose("down",.01)
   var fall=actor.player.get_animation("Death01")
   for index in range(17):
    actor.player.seek(fall.length*index/16.0,true,true);actor.player.pause();actor.refresh_skeleton()
    assert(Vertices.minimum(actor,surfaces)>.006,unit.name+" clears the arena floor through the fall")
  actor.queue_free();await process_frame
  if unit.weapon=="bow":
   var venom_bow=app.make_fighter(unit.merged({"item":"bitterreed_bow"},true),Vector3.ZERO)
   await process_frame
   assert(venom_bow.model.get_meta("company_art","")=="cale")
   assert(venom_bow.socket_node("projectile").get_parent().get_meta("equipment")=="bitterreed_bow")
   venom_bow.queue_free();await process_frame
  app.debug_session.begin(app.game,"battle")
  app.show_commander_model_view(entry[0]);await process_frame
  assert(app.preview_actor.model.get_meta("company_art","")==entry[1])
  app.close_model_view();app.debug_session.end(app.game)
 print("PASS: eleven fitted commanders use their individual armor, hoods, motion and equipment in ordinary combat and Debug, including Orr’s horse and 170 infantry fall poses")

func verify_forecast_portrait(portraits,boss: Dictionary,identity: String,sheets: Dictionary):
 var portrait=portraits.get_forecast_portrait(boss)
 var path=portrait.atlas.resource_path
 assert(path==portraits.commander_forecasts[identity].path and portrait.get_meta("forecast_cutout") and portrait.filter_clip)
 assert(portrait==portraits.get_forecast_portrait(boss) and portrait!=portraits.get_unit_portrait(boss))
 assert(Rect2(Vector2.ZERO,portrait.atlas.get_size()).encloses(portrait.region))
 if not sheets.has(path):sheets[path]={"image":portrait.atlas.get_image(),"regions":[]}
 var sheet=sheets[path]
 assert(not sheet.regions.any(func(region):return region.intersects(portrait.region)))
 sheet.regions.append(portrait.region)
 var image: Image=sheet.image
 var origin=Vector2i(portrait.region.position);var extent=Vector2i(portrait.region.size)
 assert(image.get_pixelv(origin+Vector2i(2,2)).a<.13 and image.get_pixelv(origin+Vector2i(extent.x-3,2)).a<.13)
 assert(image.get_pixelv(origin+extent/2).a>.9)
 var ordinary=boss.duplicate();ordinary.boss=false
 assert(portraits.get_forecast_portrait(ordinary)==portraits.get_unit_portrait(ordinary))

func verify_charter_officers(app,forecasts: Dictionary):
 var campaign=app.roads_between_campaign()
 var rules=Rules.new(campaign.content);app.game=rules;app.story=campaign.story
 var atlas_regions={}
 assert(Commanders.charter_portraits.size()==13)
 for chapter in range(13,26):
  rules.chapter=chapter;rules.start_battle()
  var boss=rules.living("enemy")[0]
  var profile=Commanders.portrait_profile(boss)
  verify_forecast_portrait(app.portraits,boss,profile.id,forecasts)
  var portrait=app.portraits.get_unit_portrait(boss)
  assert(profile.job==boss.job and portrait.filter_clip and portrait.atlas.resource_path==profile.portrait.path)
  assert(Rect2(Vector2.ZERO,portrait.atlas.get_size()).encloses(portrait.region))
  var occupied=atlas_regions.get(profile.portrait.path,[])
  assert(not occupied.any(func(region):return region.intersects(portrait.region)))
  occupied.append(portrait.region);atlas_regions[profile.portrait.path]=occupied
  var critical=app.portraits.get_critical_portrait(boss)
  var focus=Vector2(profile.critical_focus[0],profile.critical_focus[1])*portrait.get_size()
  assert(critical.atlas==portrait and critical.region.has_point(focus) and critical.region.end.y<portrait.get_height()*.50)
  var ordinary=boss.duplicate();ordinary.boss=false
  assert(app.portraits.get_unit_portrait(ordinary)!=portrait and Commanders.portrait_profile(ordinary).is_empty())
  var wrong_job=boss.duplicate();wrong_job.job="Warden"
  assert(Commanders.portrait_profile(wrong_job).is_empty())
  var opponent=rules.living("player")[0];var seen=[]
  var greeting=Commanders.take_challenge(opponent,boss,rules.info().boss,seen)
  assert(greeting.line==profile.challenge.default and greeting.unit.name==boss.name)
  assert(Commanders.take_challenge(boss,opponent,rules.info().boss,seen).is_empty())
 assert(atlas_regions.size()==4)
 app.make_map();app.show_battle()
 var vey=rules.living("enemy")[0];var portrait=app.portraits.get_unit_portrait(vey)
 var verdict=app.chapter_dialogue(25,"closing").filter(func(line):return line.speaker=="dame_vey")
 assert(verdict.size()==1 and verdict[0].text.contains("east bridge"))
 app.show_dialogue(verdict,func():app.show_battle(),"closing",25)
 await process_frame
 assert(app.dialogue_name.text=="Dame Vey" and app.dialogue_portrait.texture==app.portraits.commander_cutout("dame_vey"))
 app.finish_dialogue();await process_frame
 var old=rules.save_data("battle");old.campaign_id="3cac5bfc9e6574429d0f9c03e4de100fc9091b9ae36e2c295b9242e9287fb0f9"
 var resumed=Rules.new(campaign.content)
 assert(resumed.restore_save(old)=="battle" and app.portraits.get_unit_portrait(resumed.living("enemy")[0])==portrait)
 await verify_vey_combat(app,resumed.living("enemy")[0])
 await verify_edrin_combat(app)
 await verify_noll_combat(app)
 await verify_river_knights(app)
 await verify_ward_knights(app)
 await verify_corsair_officers(app)
 await verify_remaining_officers(app)
 print("PASS: thirteen Charter commanders across four isolated atlases, eye crops, unique greetings, ordinary-unit fallbacks, Dame Vey’s finale dialogue, and old save migration")

func verify_vey_combat(app,vey: Dictionary):
 app.preferences.values.character_models="revised"
 app.prepare_stage_preview({"environment":"village"})
 app.revised_enemies.prefetch(vey,true)
 var actor=app.make_fighter(vey,Vector3.ZERO)
 await process_frame
 assert(actor.get_meta("source_model","").ends_with("/study_enemy_knight_female.tscn") and actor.model.get_meta("company_art","")=="dame_vey")
 assert(actor.get_meta("commander","")=="dame_vey" and actor.get_meta("costume_colors").cape==Color("754451"))
 var rig=actor.model.get_node("Rig/Armature/Skeleton3D")
 assert(rig.get_node("CompanyHead").is_visible_in_tree() and not rig.get_node("KnightCuirass").is_visible_in_tree())
 var costume=rig.get_node("CompanyCostume").mesh
 var materials=[]
 for index in costume.get_surface_count():materials.append(costume.surface_get_material(index).resource_name)
 assert("Linen" in materials and "ScarfStripe" in materials and "Steel" in materials)
 assert(actor.socket_node("guard").is_visible_in_tree() and actor.socket_node("projectile").is_visible_in_tree())
 for key in ["guard","strike","throw","hit","down"]:assert(actor.poses.has(key))
 assert(actor.poses.throw.clip=="LanceThrow")
 var surfaces=Vertices.prepare(actor)
 actor.set_process(false);actor.pose("down",.01)
 var clip=actor.player.get_animation("Death01")
 var track=clip.find_track(NodePath("Armature/Skeleton3D:root"),Animation.TYPE_POSITION_3D)
 assert(track>=0 and clip.track_get_key_count(track)>2,"Vey uses her own calibrated armor fall")
 for i in range(17):
  actor.player.seek(clip.length*i/16.0,true,true);actor.player.pause();actor.refresh_skeleton()
  assert(Vertices.minimum(actor,surfaces)>.006,"Vey's visible armor stays above the arena floor")
 actor.queue_free()
 var ordinary=vey.merged({"boss":false},true)
 actor=app.make_fighter(ordinary,Vector3.ZERO)
 assert(actor.model.get_meta("company_art","")=="imperial_knight" and not actor.has_meta("commander"))
 actor.queue_free();await process_frame
 var before=app.game.save_data("battle").duplicate(true)
 app.debug_session.begin(app.game,"battle")
 app.show_debug_tools("battle")
 var selector=app.ui.find_child("CommanderStudy",true,false)
 assert(selector.item_count==26 and selector.get_item_text(25)=="Dame Vey")
 selector.select(25)
 app.ui.find_child("ViewCommanderStudy",true,false).pressed.emit()
 await process_frame
 assert(app.preview_actor.model.get_meta("company_art","")=="dame_vey" and app.preview_unit.item=="javelin")
 var actions=app.stage.get_node("PreviewActionPlayer")
 actions.play("throw");await actions.finished
 assert(app.preview_actor.pose_name=="throw" and app.preview_actor.socket_position("projectile").is_finite())
 app.close_model_view();app.debug_session.end(app.game)
 assert(app.game.save_data("battle")==before,"Preview leaves the active campaign unchanged")
 print("PASS: Vey’s finale and Debug use her fitted rig, javelin pose, weapon and shield sockets, and 17 checked fall poses")

func verify_edrin_combat(app):
 app.game.chapter=23;app.game.start_battle()
 var edrin=app.game.living("enemy")[0]
 app.prepare_stage_preview({"environment":"castle"})
 var actor=app.make_fighter(edrin,Vector3.ZERO)
 await process_frame
 assert(actor.get_meta("commander","")=="edrin" and actor.model.get_meta("company_art","")=="edrin")
 var skeleton=actor.model.get_node("Rig/Armature/Skeleton3D")
 assert(not skeleton.get_node("KnightCuirass").is_visible_in_tree() and skeleton.get_node("CompanyCostume").is_visible_in_tree())
 var costume=skeleton.get_node("CompanyCostume").mesh
 var visible_materials=[]
 for index in costume.get_surface_count():visible_materials.append(costume.surface_get_material(index).resource_name)
 assert("SashSeam" in visible_materials and "Steel" in visible_materials)
 assert(skeleton.get_node("WeaponHand/Grip/Weapon").get_meta("equipment")=="estoc")
 actor.aim_at(Vector3(0,1.1,-1.4))
 var strike=actor.pose("strike",.1);strike.custom_step(.1);actor.refresh_skeleton()
 var trail=actor.weapon_trail_points()
 assert(is_equal_approx(trail[0].distance_to(trail[1]),.032))
 var surfaces=Vertices.prepare(actor)
 actor.set_process(false);actor.pose("down",.01)
 var fall=actor.player.get_animation("Death01")
 var track=fall.find_track(NodePath("Armature/Skeleton3D:root"),Animation.TYPE_POSITION_3D)
 assert(track>=0 and fall.track_get_key_count(track)>2)
 for index in range(17):
  actor.player.seek(fall.length*index/16.0,true,true);actor.player.pause();actor.refresh_skeleton()
  assert(Vertices.minimum(actor,surfaces)>.006,"Edrin's fitted armor stays above the arena floor")
 actor.queue_free();await process_frame
 app.debug_session.begin(app.game,"battle")
 app.show_commander_model_view(23);await process_frame
 assert(app.preview_actor.model.get_meta("company_art","")=="edrin")
 app.close_model_view();app.debug_session.end(app.game)
 print("PASS: Edrin’s Charter Steps and Debug models use the stitched sash, fitted estoc contact, and calibrated fall")

func verify_noll_combat(app):
 app.game.chapter=19;app.game.start_battle()
 var noll=app.game.living("enemy")[0]
 app.prepare_stage_preview({"environment":"village"})
 var actor=app.make_fighter(noll,Vector3.ZERO)
 await process_frame
 assert(actor.get_meta("commander","")=="noll" and actor.model.get_meta("company_art","")=="noll")
 var rig=actor.model.get_node("Rig/Armature/Skeleton3D")
 var costume=rig.get_node("CompanyCostume").mesh
 var layers=[]
 for index in costume.get_surface_count():layers.append(costume.surface_get_material(index).resource_name)
 assert("SurveySeam" in layers and "Hood" in layers and "Thread" in layers)
 assert(actor.socket_node("projectile")==rig.get_node("CastingHand/Release") and noll.item=="thunder")
 var surfaces=Vertices.prepare(actor,func(material):
  return not (material is ShaderMaterial and material.shader.resource_path.ends_with("character.gdshader") and material.get_shader_parameter("cloth_floor_enabled")))
 actor.set_process(false);actor.pose("down",.01)
 var fall=actor.player.get_animation("Death01")
 for index in range(17):
  actor.player.seek(fall.length*index/16.0,true,true);actor.player.pause();actor.refresh_skeleton()
  assert(Vertices.minimum(actor,surfaces)>.006,"Noll's surveying mantle stays above the arena floor")
 actor.queue_free();await process_frame
 app.debug_session.begin(app.game,"battle")
 app.show_commander_model_view(19);await process_frame
 assert(app.preview_actor.model.get_meta("company_art","")=="noll")
 var actions=app.stage.get_node("PreviewActionPlayer")
 actions.play("strike");await actions.finished
 assert(app.preview_actor.pose_name=="strike" and app.preview_actor.socket_position("projectile").is_finite())
 app.close_model_view();app.debug_session.end(app.game)
 print("PASS: Noll’s field and Debug models use the surveyor’s compass and hood, hand-cast thunder, and checked fall poses")

func verify_river_knights(app):
 for entry in [
  [13,"strake","study_enemy_knight.tscn","javelin","Trim"],
  [14,"hedd","study_enemy_knight_female.tscn","pike","Linen"],
 ]:
  app.game.chapter=entry[0];app.game.start_battle()
  var commander=app.game.living("enemy")[0]
  app.prepare_stage_preview({"environment":"village"})
  var actor=app.make_fighter(commander,Vector3.ZERO)
  await process_frame
  assert(actor.get_meta("source_model","").ends_with(entry[2]) and actor.model.get_meta("company_art","")==entry[1])
  var rig=actor.model.get_node("Rig/Armature/Skeleton3D")
  var head=rig.get_node("CompanyHead").mesh
  var head_materials=[]
  for index in head.get_surface_count():head_materials.append(head.surface_get_material(index).resource_name)
  assert(head_materials.any(func(name):return name.begins_with("Steel"))
   and "Hair" in head_materials and "CompanyFace" in head_materials and "VisorSlit" not in head_materials)
  var costume=rig.get_node("CompanyCostume").mesh
  var layers=[]
  for index in costume.get_surface_count():layers.append(costume.surface_get_material(index).resource_name)
  assert(entry[4] in layers and actor.socket_node("projectile").get_meta("equipment")==entry[3])
  var surfaces=Vertices.prepare(actor)
  actor.set_process(false);actor.pose("down",.01)
  var fall=actor.player.get_animation("Death01")
  for i in range(17):
   actor.player.seek(fall.length*i/16.0,true,true);actor.player.pause();actor.refresh_skeleton()
   assert(Vertices.minimum(actor,surfaces)>.006,entry[1]+" stays above the arena floor")
  actor.queue_free();await process_frame
  var game=app.game
  var ally=game.living("player")[0];var goal=game.objective_position()
  ally.x=goal.x;ally.y=goal.y
  if entry[0]==13:
   game.turn=game.info().turn_limit;game.begin_enemy_phase();game.next_player_turn()
  assert(game.result()=="victory" and app.chapter_dialogue(entry[0],"closing").any(func(line):return line.speaker==entry[1]))
  var previous=game.save_data("battle").duplicate(true)
  previous.campaign_id="5932d6bdd65bbf1b2a176acb6be40c05ff68323e792299c9a10d613b29eb1da6"
  var resumed=Rules.new(game.content)
  assert(resumed.restore_save(previous)=="battle" and resumed.result()=="victory")
 print("PASS: Strake and Hedd’s open helmets, separate Knight bodies, portrait faces, outfits, actual weapons and 34 checked fall poses")

func verify_ward_knights(app):
 var game=app.game
 for entry in [[18,"pell","javelin"],[24,"brann","riders_bane"]]:
  game.chapter=entry[0];game.trials.flags.armored_press=entry[0]==24;game.start_battle()
  var commander=game.living("enemy").filter(func(unit):return unit.get("boss",false))[0]
  if entry[0]==24:assert(commander.press_role==game.Press.CORE and game.Press.remaining(game.units)==3)
  app.prepare_stage_preview({"environment":"castle"})
  var actor=app.make_fighter(commander,Vector3.ZERO)
  await process_frame
  assert(actor.model.get_meta("company_art","")==entry[1] and actor.socket_node("projectile").get_meta("equipment")==entry[2])
  var rig=actor.model.get_node("Rig/Armature/Skeleton3D")
  assert(rig.get_node("CompanyHead").is_visible_in_tree() and not rig.get_node("KnightCuirass").is_visible_in_tree())
  var surfaces=Vertices.prepare(actor)
  actor.set_process(false);actor.pose("down",.01)
  var fall=actor.player.get_animation("Death01")
  for i in range(17):
   actor.player.seek(fall.length*i/16.0,true,true);actor.player.pause();actor.refresh_skeleton()
   assert(Vertices.minimum(actor,surfaces)>.006,entry[1]+" stays above the arena floor")
  actor.queue_free();await process_frame
  if entry[0]==18:
   var guards=game.living("player");var standards=game.capture_tiles()
   for i in standards.size():
    guards[i].x=standards[i].x;guards[i].y=standards[i].y
   game.begin_enemy_phase();game.next_player_turn()
   assert(game.result()=="victory" and app.chapter_dialogue(18,"closing").any(func(line):return line.speaker=="pell"))
   var previous=game.save_data("battle").duplicate(true)
   previous.campaign_id="5dbecfb93a23c881b9d3e6a38ad13ad549f168958724b6070333441fe9c6cddf"
   var resumed=Rules.new(game.content)
   assert(resumed.restore_save(previous)=="battle" and resumed.result()=="victory")
 print("PASS: Pell’s javelin and testimony, Brann’s armored press, both fitted portrait rigs and 34 checked fall poses")

func verify_corsair_officers(app):
 var game=app.game
 game.trials.flags.armored_press=false
 for entry in [[15,"durn","war_hammer"],[17,"fennel","hatchet"],[22,"barrow","war_hammer"]]:
  game.chapter=entry[0];game.start_battle()
  var commander=game.living("enemy")[0]
  app.prepare_stage_preview({"environment":"village"})
  var actor=app.make_fighter(commander,Vector3.ZERO)
  await process_frame
  assert(actor.model.get_meta("company_art","")==entry[1])
  var expected="study_enemy_corsair_female.tscn" if entry[1]=="fennel" else "study_enemy_corsair.tscn"
  assert(actor.get_meta("source_model","").ends_with(expected) and commander.item==entry[2])
  var hand=actor.model.get_node("Rig/Armature/Skeleton3D/WeaponHand/Grip/Weapon")
  assert(hand.get_meta("equipment")==entry[2] and actor.weapon_trail_points().size()==2)
  var costume=actor.model.get_node("Rig/Armature/Skeleton3D/CompanyCostume").mesh
  var materials=[]
  for index in costume.get_surface_count():materials.append(costume.surface_get_material(index).resource_name)
  assert("Quilt" in materials and "Thread" in materials)
  var surfaces=Vertices.prepare(actor)
  actor.set_process(false);actor.pose("down",.01)
  var fall=actor.player.get_animation("Death01")
  for i in range(17):
   actor.player.seek(fall.length*i/16.0,true,true);actor.player.pause();actor.refresh_skeleton()
   assert(Vertices.minimum(actor,surfaces)>.006,entry[1]+" stays above the arena floor")
  actor.queue_free();await process_frame
  if entry[1]=="fennel":
   var ally=game.living("player")[0];var goal=game.objective_position()
   ally.x=goal.x;ally.y=goal.y
   game.turn=game.info().turn_limit;game.begin_enemy_phase();game.next_player_turn()
   assert(game.result()=="victory" and app.chapter_dialogue(entry[0],"closing").any(func(line):return line.speaker=="fennel"))
 print("PASS: Durn, Fennel and Barrow’s tailored coats, separate Corsair rigs, their equipped weapons, 51 fall samples, and Fennel’s quay scene")

func verify_remaining_officers(app):
 var game=app.game
 for entry in [[16,"olt","thunder"],[20,"linn","riders_bane"],[21,"vey_herald","thunder"]]:
  game.chapter=entry[0];game.start_battle()
  var commander=game.living("enemy")[0]
  app.prepare_stage_preview({"environment":"village"})
  var actor=app.make_fighter(commander,Vector3.ZERO)
  await process_frame
  assert(actor.model.get_meta("company_art","")==entry[1] and commander.item==entry[2])
  var rig=actor.model.get_node("Rig/Armature/Skeleton3D")
  var costume=rig.get_node("CompanyCostume").mesh
  var materials=[]
  for index in costume.get_surface_count():materials.append(costume.surface_get_material(index).resource_name)
  if entry[1]=="linn":
   assert(actor.mount.bones.has("Horse") and actor.get_meta("mount_appearance").coat=="60575a")
   assert("Fur" in materials and actor.socket_node("projectile")!=null)
   var gait=actor.pose("advance",.1);gait.custom_step(.1);actor.advance_stride(.7)
   assert(actor.mount.ground_contact_position().is_finite())
  else:
   assert(actor.get_meta("source_model","").ends_with("study_enemy_arcanist_male.tscn"))
   assert("Mantle" in materials and "Linen" in materials)
   assert(actor.socket_node("projectile")==rig.get_node("CastingHand/Release"))
   var surfaces=Vertices.prepare(actor,func(material):
    return not (material is ShaderMaterial and material.shader.resource_path.ends_with("character.gdshader") and material.get_shader_parameter("cloth_floor_enabled")))
   actor.set_process(false);actor.pose("down",.01)
   var fall=actor.player.get_animation("Death01")
   for index in range(17):
    actor.player.seek(fall.length*index/16.0,true,true);actor.player.pause();actor.refresh_skeleton()
    assert(Vertices.minimum(actor,surfaces)>.006,entry[1]+" stays above the arena floor")
  actor.queue_free();await process_frame
  if entry[1]!="olt":
   var ally=game.living("player")[0];var goal=game.objective_position()
   ally.x=goal.x;ally.y=goal.y
   game.turn=game.info().turn_limit;game.begin_enemy_phase();game.next_player_turn()
   assert(game.result()=="victory" and app.chapter_dialogue(entry[0],"closing").any(func(line):return line.speaker==entry[1]))
   var old=game.save_data("battle").duplicate(true)
   old.campaign_id="60a3a1872ca09b01d61c63747a7411a8756f22d413a8ebd6a563e4d1cf87fdf6"
   var resumed=Rules.new(game.content)
   assert(resumed.restore_save(old)=="battle" and resumed.result()=="victory")
 print("PASS: all thirteen Charter commanders are fitted, including Olt’s ledger cases, Linn’s moving horse and the Herald’s casting rig, with both new closing scenes")
