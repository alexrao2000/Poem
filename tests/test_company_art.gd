extends SceneTree
## Exercise the installed portrait art through the live campaign builder.
const Imported=preload("res://scripts/imported_fighter.gd")
const Company=preload("res://scripts/company_art.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
const Commanders=preload("res://scripts/commanders.gd")
const Cut=preload("res://assets/models/lyra/sword_motion.gd")
var looks_seen={}
var phases=0

func _initialize():call_deferred("run")

func run():
 var app=load("res://main.tscn").instantiate()
 app.settings_path="";app.save_path="/private/tmp/poem-company-art-%d.json"%Time.get_ticks_usec()
 root.add_child(app);await process_frame
 app.prepare_stage_preview({"environment":"village"})
 app.preferences.values.character_models="revised"
 var progress=app.game.save_data("camp").duplicate(true)
 var rng=app.game.rng.state
 var fixture=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
 var units=fixture.roster+fixture.legacy_recruits.map(func(legacy):return legacy.unit)
 var gifts=0
 for entry in units:
  var unit=entry.duplicate(true)
  app.game.initialize_recruit(unit)
  unit.team="player"
  await inspect(app,unit,unit.id,true)
  for promotion in app.game.promotions.filter(func(p):return p.base==unit.job):
   unit.promotion=promotion.id
   await inspect(app,unit,"lyra_promotion" if unit.id=="lyra" else unit.id,false)
   gifts+=1
 var samples={}
 for job in app.revised_enemies.weapons:
  var unit=app.game.roster.filter(func(u):return u.job==job)[0].duplicate(true)
  unit.team="enemy";unit.id="sample_"+job.to_lower()
  samples[job]=unit
  await inspect(app,unit,"imperial_"+job.to_lower(),false)
 for title in Commanders.profiles:
  var commander=Commanders.profiles[title]
  var unit=samples[commander.job].duplicate(true)
  unit.name=title;unit.boss=true;unit.id="commander_"+commander.id
  await inspect(app,unit,commander.id,false)
 assert(looks_seen.size()==47 and Company.cache.size()<=Company.CAPACITY)
 assert(app.game.save_data("camp")==progress and app.game.rng.state==rng)
 app.preferences.values.character_models="current"
 var plain=app.make_fighter(units[0].merged({"team":"player"},true),Vector3.ZERO)
 assert(not plain is Imported,"The existing presentation choice remains available")
 plain.queue_free()
 await Shutdown.dispose(app)
 print("PASS: 26 recruits, ",gifts," promotions, 8 class enemies, 12 commanders, ",phases," posed weapon and skin samples, private blink and fallback")
 quit()

func inspect(app,unit: Dictionary,id: String,verify_poses: bool):
 var actor=app.make_fighter(unit,Vector3(35,0,0))
 assert(actor is Imported and actor.model.get_meta("company_art","")==id,"The live builder needs portrait art for "+id+" "+str(unit))
 assert(actor.is_visible_in_tree())
 var layer=actor.model.get_node("CompanyPortraitArt")
 var rig=actor.model.get_node("Rig/Armature/Skeleton3D")
 assert(layer.face.get_shader_parameter("face_map") is Texture2D)
 var appearances=rig.get_children().filter(func(part):return part is MeshInstance3D and part.visible)
 assert(appearances.size()>=1)
 for part in appearances:
  if not str(part.name) in ["CompanyHead","CompanyCostume","Lyra"]:continue
  assert(part.skin!=null and part.mesh.get_surface_count()>=2)
  for index in part.skin.get_bind_count():
   var bone=rig.find_bone(part.skin.get_bind_name(index))
   assert(bone>=0 and (rig.get_bone_global_rest(bone)*part.skin.get_bind_pose(index)).is_equal_approx(Transform3D.IDENTITY))
 looks_seen[id]=true
 if unit.get("promotion","")!="":assert(actor.get_meta("promotion_look","")==unit.promotion)
 if unit.get("boss",false):
  assert(actor.get_meta("commander","")==id)
  if Commanders.profile(unit).appearance.has("circlet"):
   var head=rig.get_node("CompanyHead")
   var painted_jewel=range(head.mesh.get_surface_count()).any(func(surface):
    return head.mesh.surface_get_material(surface).resource_name=="Jewel")
   assert(head.visible and painted_jewel,"The visible commander portrait keeps its jeweled circlet")
 if verify_poses:
  if unit.weapon=="sword" and unit.item!="estoc":assert(actor.poses.windup.clip==Cut.CLIP)
  for key in ["idle","windup","strike","recover"]:
   actor.pose(key,.008)
   await actor.pose_tween.finished
   assert(actor.socket_position("gaze").is_finite() and actor.socket_position("impact").is_finite())
   phases+=1
  layer.identity.blink.set_closed(true);layer._process(0)
  assert(layer.face.get_shader_parameter("eyes_closed"))
 actor.queue_free();await process_frame
