extends SceneTree
## Exercise the installed portrait art through the live campaign builder.
const Imported=preload("res://scripts/imported_fighter.gd")
const Company=preload("res://scripts/company_art.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
const Commanders=preload("res://scripts/commanders.gd")
const Cut=preload("res://assets/models/lyra/sword_motion.gd")
const CharterStaff=preload("res://scripts/charter_staff_motion.gd")
const CombatCamera=preload("res://scripts/combat_camera.gd")
const SableMotion=preload("res://scripts/sable_knight_motion.gd")
const TemMotion=preload("res://scripts/tem_bow_motion.gd")
const JoryMotion=preload("res://scripts/jory_rider_motion.gd")
const ArdenMotion=preload("res://scripts/arden_sword_motion.gd")
const Mount=preload("res://scripts/mount_visuals.gd")
const Reins=preload("res://scripts/mounted_reins.gd")
const BowFit=preload("res://tests/test_authored_bow.gd")
const Capes=preload("res://scripts/character_cape.gd")
const MaraRecoil=preload("res://scripts/mara_axe_recoil.gd")
const Vertices=preload("helpers/authored_vertices.gd")
const PreviewAction=preload("res://scripts/preview_action.gd")
const Shield=preload("res://scripts/knight_shield.gd")
const EXTRA_PHASES=["critical_windup","critical_throw_windup","revive"]
const RELEASES=["strike","cast","throw","critical_throw","critical_strike"]
var looks_seen={}
var phases=0
var adjusted=0
var finished_surfaces=0
var painted_hair=0
var shaded_ears=0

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
 var expanded=app.roads_between_campaign()
 units.append_array(expanded.content.roster.filter(func(unit):return app.CharterArt.cast.has(unit.id)))
 var gifts=0
 for entry in units:
  var unit=entry.duplicate(true)
  app.game.initialize_recruit(unit)
  unit.team="player"
  if unit.id=="recruit_jory":unit.item="javelin"
  await inspect(app,unit,unit.id,true)
  if unit.id=="recruit_arden":await check_arden_estoc(app,unit)
  for promotion in app.game.promotions.filter(func(p):return p.base==unit.job):
   unit.promotion=promotion.id
   await inspect(app,unit,"lyra_promotion" if unit.id=="lyra" else unit.id,false)
   if unit.id=="recruit_arden":await check_arden_estoc(app,unit)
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
 var olt=samples.Arcanist.merged({"name":"Quartermaster Olt","boss":true,"id":"enemy_0","item":"thunder"},true)
 await inspect(app,olt,"olt",false)
 var keeper=samples.Duelist.merged({"name":"Loose-leaf keeper","item":"dueling_sword"},true)
 assert(Commanders.profile(keeper).is_empty() and Commanders.model_profile(keeper).id=="loose_leaf_keeper")
 assert(app.portraits.get_forecast_portrait(keeper).atlas.resource_path.ends_with("loose-leaf-keeper.webp"))
 assert(app.map_catalog.asset_id_for(keeper)=="commander.loose_leaf_keeper")
 assert(Commanders.portrait_profile(keeper.merged({"job":"Vanguard"},true)).is_empty())
 assert(Commanders.portrait_profile(keeper.merged({"boss":true},true)).is_empty())
 await inspect(app,keeper,"loose_leaf_keeper",false)
 assert(looks_seen.size()==55 and Company.cache.size()<=Company.CAPACITY)
 assert(finished_surfaces>400 and painted_hair>=80 and shaded_ears>=100 and Company.finishes.size()<=14)
 assert(app.game.save_data("camp")==progress and app.game.rng.state==rng)
 app.preferences.values.character_models="current"
 var plain=app.make_fighter(units[0].merged({"team":"player"},true),Vector3.ZERO)
 assert(not plain is Imported,"The existing presentation choice remains available")
 plain.queue_free()
 await Shutdown.dispose(app)
 print("PASS: 32 recruits, ",gifts," promotions, 8 class enemies, 13 commanders, the Loose-leaf keeper, ",phases," posed weapon and skin samples, ",adjusted," checked motion phases, ",finished_surfaces," finished surfaces including ",painted_hair," hair bindings, ",shaded_ears," consistent ear materials, private blink and fallback")
 quit()

func inspect(app,unit: Dictionary,id: String,verify_poses: bool):
 var actor=app.make_fighter(unit,Vector3(35,0,0))
 assert(actor is Imported and actor.model.get_meta("company_art","")==id,"The live builder needs portrait art for "+id+" "+str(unit))
 assert(actor.is_visible_in_tree())
 var layer=actor.model.get_node("CompanyPortraitArt")
 var rig=actor.model.get_node("Rig/Armature/Skeleton3D")
 assert(layer.face.get_shader_parameter("face_map") is Texture2D)
 if id=="galen":
  var base=unit.get("promotion","").is_empty()
  var robe=layer.identity.robe
  if base:
   assert(is_instance_valid(robe) and robe.pieces[0].skin.get_bind_count()==5)
   assert(is_zero_approx(robe.surfaces[1].get_shader_parameter("metal")))
  if is_instance_valid(robe):assert((robe.surfaces[0].get_shader_parameter("garden_robe")==true)==base)
  assert(not layer.identity.cloak.cloth.material_override.get_shader_parameter("garden_robe"))
 if id=="rook":
  var base=unit.get("promotion","").is_empty()
  var plate=rig.get_node("CompanyCostume").mesh
  var plates=range(plate.get_surface_count()).map(func(slot):return plate.surface_get_material(slot).resource_name.get_slice(".",0))
  var head=rig.get_node("CompanyHead").mesh
  var hair=range(head.get_surface_count()).map(func(slot):return head.surface_get_material(slot).resource_name.get_slice(".",0))
  assert(("PewterThread" in plates)==base and "SilverHair" in hair and layer.identity.cloak.anchor.visible)
  if base:
   assert("ScarfStripe" in plates and not rig.get_node("KnightCuirass").visible and rig.get_node("KnightShield").visible)
 if id=="cassian":
  var base=unit.get("promotion","").is_empty()
  var uniform=rig.get_node("CompanyCostume").mesh
  var fabric=range(uniform.get_surface_count()).map(func(slot):return uniform.surface_get_material(slot).resource_name.get_slice(".",0))
  var head=rig.get_node("CompanyHead").mesh
  var hair=range(head.get_surface_count()).map(func(slot):return head.surface_get_material(slot).resource_name.get_slice(".",0))
  assert(("BrassShadow" in fabric)==base and "Ribbon" in hair and layer.identity.cloak.anchor.visible)
  if base:assert("Linen" in fabric and "Steel" in fabric and not layer.identity.mantle.anchor.visible)
  check_sword_preparation(actor,rig,id)
 if id in ["oren","petra"]:check_knight_guard(actor,rig,id)
 if id=="nell":
  var base=unit.get("promotion","").is_empty()
  var costume=rig.get_node("CompanyCostume")
  var materials=range(costume.mesh.get_surface_count()).map(func(slot):return costume.mesh.surface_get_material(slot).resource_name.get_slice(".",0))
  assert(("Mantle" in materials)==base and layer.identity.cloak.anchor.visible)
  if base:
   assert("ScarfStripe" in materials and "SurveySeam" in materials and "Linen" in materials)
  var head=rig.get_node("CompanyHead")
  var head_materials=range(head.mesh.get_surface_count()).map(func(slot):return head.mesh.surface_get_material(slot).resource_name.get_slice(".",0))
  assert("Hair" in head_materials and "Thread" in head_materials,"The loose fringe and earring follow the head on all three outfits")
  check_sword_preparation(actor,rig,id)
 if id=="esme":
  var base=unit.get("promotion","").is_empty()
  var costume=rig.get_node("CompanyCostume")
  var materials=range(costume.mesh.get_surface_count()).map(func(slot):return costume.mesh.surface_get_material(slot).resource_name.get_slice(".",0))
  assert(("Mantle" in materials)==base and layer.identity.cloak.anchor.visible!=base)
  if base:
   var stole=rig.get_node_or_null("WardenStoleAnchor")
   assert("Linen" in materials and "Thread" in materials and (stole==null or not stole.visible))
 if id=="maelin":
  var base=unit.get("promotion","").is_empty()
  var costume=rig.get_node("CompanyCostume").mesh
  var fabrics=range(costume.get_surface_count()).map(func(slot):return costume.surface_get_material(slot).resource_name.get_slice(".",0))
  assert("ScarfStripe" in fabrics if base else "ScarfStripe" not in fabrics)
  if base:
   assert("LinenSeam" in fabrics and "Jewel" in fabrics and not layer.identity.cloak.anchor.visible)
  var head=rig.get_node("CompanyHead").mesh
  assert(range(head.get_surface_count()).any(func(slot):return head.surface_get_material(slot).resource_name.get_slice(".",0)=="HairTie"))
 if id=="tovin":
  var base=unit.get("promotion","").is_empty()
  var costume=rig.get_node("CompanyCostume").mesh
  var fabrics=range(costume.get_surface_count()).map(func(slot):return costume.surface_get_material(slot).resource_name.get_slice(".",0))
  assert(("ScarfStripe" in fabrics)==base and (not base or "SurveySeam" in fabrics))
  var head=rig.get_node("CompanyHead").mesh
  assert(range(head.get_surface_count()).any(func(slot):return head.surface_get_material(slot).resource_name.get_slice(".",0)=="BandSeam"))
 if id=="bram":
  var base=unit.get("promotion","").is_empty()
  var costume=rig.get_node("CompanyCostume")
  var materials=range(costume.mesh.get_surface_count()).map(func(slot):return costume.mesh.surface_get_material(slot).resource_name.get_slice(".",0))
  assert(("Mantle" in materials)==base and layer.identity.cloak.anchor.visible!=base)
  if base:
   assert("Linen" in materials and "Thread" in materials and "Leather" in materials)
   assert(layer.identity.armor.anchors.all(func(anchor):return not anchor.visible))
  assert(actor.mount!=null and actor.mount.visible)
 if id=="una":
  var base=unit.get("promotion","").is_empty()
  var coat=rig.get_node("CompanyCostume")
  var fabric=range(coat.mesh.get_surface_count()).map(func(slot):return coat.mesh.surface_get_material(slot).resource_name.get_slice(".",0))
  var head=rig.get_node("CompanyHead")
  var hair=range(head.mesh.get_surface_count()).map(func(slot):return head.mesh.surface_get_material(slot).resource_name.get_slice(".",0))
  assert(("PewterThread" in fabric)==base and "Pearl" in hair and layer.identity.cloak.anchor.visible)
  if base:assert("Mantle" in fabric and "WineLining" in fabric and layer.identity.armor.anchors.all(func(anchor):return not anchor.visible))
  assert(actor.mount!=null and actor.mount.visible)
 if id=="elian":
  var base=unit.get("promotion","").is_empty()
  var armor=rig.get_node("CompanyCostume").mesh
  var head=rig.get_node("CompanyHead").mesh
  assert(range(armor.get_surface_count()).any(func(slot):return armor.surface_get_material(slot).resource_name.get_slice(".",0)=="OfficerGold")==base)
  assert(range(head.get_surface_count()).any(func(slot):return head.surface_get_material(slot).resource_name.get_slice(".",0)=="SilverHair"))
  if base:assert(layer.identity.cloak.anchor.visible and layer.identity.armor.anchors.all(func(anchor):return not anchor.visible))
  assert(actor.mount!=null and actor.mount.visible)
 if id=="rhea":
  var base=unit.get("promotion","").is_empty()
  var jacket=rig.get_node("CompanyCostume").mesh
  var head=rig.get_node("CompanyHead").mesh
  var fabric=range(jacket.get_surface_count()).map(func(slot):return jacket.surface_get_material(slot).resource_name.get_slice(".",0))
  var hair=range(head.get_surface_count()).map(func(slot):return head.surface_get_material(slot).resource_name.get_slice(".",0))
  assert(("RheaGold" in fabric)==base and layer.identity.cloak.anchor.visible)
  assert("CopperHair" in hair and "RheaGold" in hair)
  if base:assert("Steel" in fabric and "LinenSeam" in fabric and "Jewel" in fabric)
  var cape=layer.identity.cloak.cloth
  assert(cape.mesh==Capes.mesh("officer") and cape.mesh.get_aabb().size.y<Capes.mesh("forked").get_aabb().size.y)
  assert(cape.material_override.get_shader_parameter("cape_trim")==Color("8e7254").lightened(.10))
  assert(cape.material_override.get_shader_parameter("cloth_floor_enabled"))
  for sample in range(13):
   var shoulder=float(sample)/12.0
   assert(Capes.point("officer",shoulder,0.0)==Capes.point("forked",shoulder,0.0))
  assert(actor.poses.windup.clip==Cut.CLIP and is_equal_approx(actor.poses.windup.duration,.42))
 if id=="sera":
  var base=unit.get("promotion","").is_empty()
  var costume=rig.get_node("CompanyCostume")
  var materials=range(costume.mesh.get_surface_count()).map(func(slot):return costume.mesh.surface_get_material(slot).resource_name.get_slice(".",0))
  assert(("Mantle" in materials)==base and layer.identity.cloak.anchor.visible!=base)
  assert(rig.get_node("RangerClasp").visible!=base)
  var guard=materials.find("BowguardLeather")
  assert(guard>=0 and "BowguardEdge" in materials)
  assert(costume.get_active_material(guard).get_shader_parameter("finish")==1)
  var bracer=costume.mesh.surface_get_arrays(guard)
  assert(bracer[Mesh.ARRAY_VERTEX].size()>=180)
  for bind in bracer[Mesh.ARRAY_WEIGHTS].size():
   if bracer[Mesh.ARRAY_WEIGHTS][bind]>0.0:
    assert(costume.skin.get_bind_name(bracer[Mesh.ARRAY_BONES][bind])=="lowerarm_r")
  var head=rig.get_node("CompanyHead").mesh
  var hair=range(head.get_surface_count()).map(func(slot):return head.surface_get_material(slot).resource_name.get_slice(".",0))
  assert("Hair" in hair and "CopperHair" in hair and "HairTie" in hair)
  var bow=rig.get_node("WeaponHand/Bow")
  for reaction in [["braced_hit","hit_recover",bow.SERA_RECOIL],["critical_stagger","critical_hit_recover",bow.SERA_STAGGER]]:
   var impact=actor.poses[reaction[0]]
   var recovery=actor.poses[reaction[1]]
   assert(impact.clip==reaction[2] and recovery.clip==impact.clip and recovery.from==impact.to)
  if base:
   assert(not rig.get_node("PortraitCostume").visible)
   assert("Linen" in materials and "ScarfStripe" in materials and "Fur" in materials)
 if id=="ari":
  var base=unit.get("promotion","").is_empty()
  var costume=rig.get_node("CompanyCostume").mesh
  var head=rig.get_node("CompanyHead").mesh
  var clothes=range(costume.get_surface_count()).map(func(slot):return costume.surface_get_material(slot).resource_name.get_slice(".",0))
  var hair=range(head.get_surface_count()).map(func(slot):return head.surface_get_material(slot).resource_name.get_slice(".",0))
  assert(("FalconBrass" in clothes)==base and layer.identity.cloak.anchor.visible!=base)
  assert("Hood" in hair and "CurlGlint" in hair)
  if base:assert("Mantle" in clothes and "Feather" in clothes and "LinenSeam" in clothes)
  assert(actor.poses.windup.clip=="AriLowBowDraw" and is_equal_approx(actor.poses.windup.duration,.46))
  assert(actor.poses.critical_windup.clip=="BowDraw" and actor.poses.strike.clip=="BowRelease")
 if id=="faye":
  var base=unit.get("promotion","").is_empty()
  var costume=rig.get_node("CompanyCostume")
  var materials=range(costume.mesh.get_surface_count()).map(func(slot):return costume.mesh.surface_get_material(slot).resource_name.get_slice(".",0))
  var head=rig.get_node("CompanyHead")
  var hair=range(head.mesh.get_surface_count()).map(func(slot):return head.mesh.surface_get_material(slot).resource_name.get_slice(".",0))
  assert(("MantleFold" in materials)==base and layer.identity.cloak.anchor.visible!=base)
  assert("Feather" in hair and "Leaf" in hair)
  if base:assert("LinenSeam" in materials and "Thread" in materials)
 if id=="oren":
  var base=unit.get("promotion","").is_empty()
  var costume=rig.get_node("CompanyCostume")
  var materials=range(costume.mesh.get_surface_count()).map(func(slot):return costume.mesh.surface_get_material(slot).resource_name.get_slice(".",0))
  assert(("ScarfStripe" in materials)==base and rig.get_node("KnightCuirass").visible!=base)
  if base:
   assert(not rig.get_node("KnightShoulderl").visible and not rig.get_node("KnightShoulderr").visible)
   assert(rig.get_node("KnightShield").visible and layer.identity.cloak.anchor.visible)
   assert(not rig.get_node("PortraitCostume").visible)
 if id=="petra":
  var base=unit.get("promotion","").is_empty()
  var costume=rig.get_node("CompanyCostume")
  var materials=range(costume.mesh.get_surface_count()).map(func(slot):return costume.mesh.surface_get_material(slot).resource_name.get_slice(".",0))
  var head=rig.get_node("CompanyHead")
  var hair=range(head.mesh.get_surface_count()).map(func(slot):return head.mesh.surface_get_material(slot).resource_name.get_slice(".",0))
  assert(("PewterThread" in materials)==base and rig.get_node("KnightCuirass").visible!=base)
  assert("Jewel" in hair and "KestBrass" in hair and rig.get_node("KnightShield").visible)
  if base:assert("LinenSeam" in materials and "Mantle" in materials and not rig.get_node("KnightShoulderl").visible and not rig.get_node("KnightShoulderr").visible)
 if id=="ivo":
  var base=unit.get("promotion","").is_empty()
  var costume=rig.get_node("CompanyCostume")
  var materials=range(costume.mesh.get_surface_count()).map(func(slot):return costume.mesh.surface_get_material(slot).resource_name.get_slice(".",0))
  assert(("MedicineGlass" in materials)==base and layer.identity.cloak.anchor.visible!=base)
  assert(rig.get_node("TailoredRobe").visible)
  if base:
   assert("Lavender" in materials and "HerbStem" in materials and "Mantle" in materials and "Thread" in materials)
   assert(not rig.get_node("WardenStoleAnchor").visible)
   assert(rig.get_node("WeaponHand/Staff").equipped==unit.item)
 if id=="galen":
  var base=unit.get("promotion","").is_empty()
  var costume=rig.get_node("CompanyCostume").mesh
  var materials=range(costume.get_surface_count()).map(func(slot):return costume.surface_get_material(slot).resource_name.get_slice(".",0))
  var head=rig.get_node("CompanyHead").mesh
  var hair=range(head.get_surface_count()).map(func(slot):return head.surface_get_material(slot).resource_name.get_slice(".",0))
  assert(("HerbStem" in materials)==base and "SilverHair" in hair and "HairTie" in hair)
  assert(layer.identity.cloak.anchor.visible and rig.get_node("TailoredRobe").visible)
  if base:
   var stole=rig.get_node_or_null("WardenStoleAnchor")
   assert("MantleFold" in materials and "Leaf" in materials and (stole==null or not stole.visible))
 if id in ["mara","dax","hale"]:
  var base=unit.get("promotion","").is_empty()
  var costume=rig.get_node("CompanyCostume")
  var materials=range(costume.mesh.get_surface_count()).map(func(slot):return costume.mesh.surface_get_material(slot).resource_name.get_slice(".",0))
  assert(("ScarfStripe" in materials)==base and layer.identity.cloak.anchor.visible!=base)
  if base:
   assert("Mantle" in materials and "Leather" in materials and "Linen" in materials)
  if id=="mara":
   assert(actor.poses.braced_hit.clip==MaraRecoil.LIGHT and actor.poses.hit_recover.clip==MaraRecoil.LIGHT)
   assert(actor.poses.critical_stagger.clip==MaraRecoil.HEAVY and actor.poses.critical_hit_recover.clip==MaraRecoil.HEAVY)
   assert(actor.poses.critical_stagger.camera=="defender_detail")
   assert(actor.poses.hit_recover.from==actor.poses.braced_hit.to)
   assert(actor.poses.critical_hit_recover.from==actor.poses.critical_stagger.to)
  if id=="hale":
   var head=rig.get_node("CompanyHead").mesh
   var hair=range(head.get_surface_count()).map(func(slot):return head.surface_get_material(slot).resource_name.get_slice(".",0))
   assert("SilverHair" in hair and ("DustSeam" in materials)==base)
   if base:assert("Quilt" in materials and "Steel" in materials)
 if id=="tarin":
  var base=unit.get("promotion","").is_empty()
  var costume=rig.get_node("CompanyCostume")
  var materials=range(costume.mesh.get_surface_count()).map(func(slot):return costume.mesh.surface_get_material(slot).resource_name.get_slice(".",0))
  assert(("Mantle" in materials)==base and layer.identity.cloak.anchor.visible!=base)
  if base:
   assert("Linen" in materials and "SurveySeam" in materials and "Thread" in materials)
   assert(rig.get_node("TailoredRobe").visible)
 if id=="vela":
  var base=unit.get("promotion","").is_empty()
  var costume=rig.get_node("CompanyCostume")
  var materials=range(costume.mesh.get_surface_count()).map(func(slot):return costume.mesh.surface_get_material(slot).resource_name.get_slice(".",0))
  var head=rig.get_node("CompanyHead")
  var head_materials=range(head.mesh.get_surface_count()).map(func(slot):return head.mesh.surface_get_material(slot).resource_name.get_slice(".",0))
  assert(("MedallionIvory" in materials)==base and "SeaGlass" in head_materials)
  assert(layer.identity.cloak.anchor.visible and rig.get_node("TailoredRobe").visible)
 if id=="noor":
  var base=unit.get("promotion","").is_empty()
  var costume=rig.get_node("CompanyCostume").mesh
  var cloth=range(costume.get_surface_count()).map(func(slot):return costume.surface_get_material(slot).resource_name.get_slice(".",0))
  var head=rig.get_node("CompanyHead").mesh
  var hair=range(head.get_surface_count()).map(func(slot):return head.surface_get_material(slot).resource_name.get_slice(".",0))
  assert(("StarStitch" in cloth)==base and "AstrolabeBrass" in hair and "StarGlass" in hair)
  assert(layer.identity.cloak.anchor.visible and rig.get_node("TailoredRobe").visible)
  if base:assert("Linen" in cloth and "StarGlass" in cloth and "DressBinding" in cloth)
 if id=="kest":
  var helmet=rig.get_node("CompanyHead")
  var surfaces=range(helmet.mesh.get_surface_count()).map(func(slot):return helmet.mesh.surface_get_material(slot).resource_name.get_slice(".",0))
  assert(["KestBrass","Faceplate","VisorSlit","Plume"].all(func(finish_name):return finish_name in surfaces))
 if id=="recruit_jory" and unit.get("promotion","").is_empty():
  assert(layer.identity.armor.anchors.size()==5 and layer.identity.armor.anchors.all(func(anchor):return not anchor.visible),"Jory’s fitted base coat supplies the visible rider outfit")
 if id=="recruit_sable" and unit.get("promotion","").is_empty():
  var visible_gear=layer.identity.armor.anchors.filter(func(anchor):return anchor.visible)
  assert(visible_gear.size()==1 and visible_gear[0].name=="KnightShield","Sable’s own plates carry the outfit and the existing shield follows the forearm")
 if id=="recruit_sable":
  var plate=rig.get_node("KnightShield/Plate")
  var broad_rim=plate.has_node("PromotionShieldRim")
  var crest=plate.get_node("PromotionShieldRim" if broad_rim else "ShieldTrim")
  assert(plate.get_node("ShieldBody").mesh==Shield.body_mesh() and crest.mesh==Shield.heron_trim(broad_rim))
  var old_rim=Shield.promotion_trim_mesh() if broad_rim else Shield.trim_mesh()
  var rim_vertices=Shield.OUTLINE.size()*6
  var old_vertices=old_rim.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
  var new_vertices=crest.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
  assert(new_vertices.slice(0,rim_vertices)==old_vertices.slice(0,rim_vertices) and new_vertices.size()>rim_vertices+90)
  assert(is_equal_approx(crest.material_override.get_shader_parameter("metal"),.20))
  assert(crest.material_override!=layer.identity.armor.surfaces[1])
  check_sable_brace(actor,rig)
  check_sable_recoil(actor,rig)
  for critical in [false,true]:check_sable_throw(actor,rig,critical)
 if id=="recruit_tem":
  check_tem_draw(actor,rig)
  await check_tem_recoil(actor,rig)
 if id=="recruit_jory":
  await check_jory_strike(actor,rig)
  await check_jory_strike(actor,rig,true)
  for critical in [false,true]:await check_jory_throw(actor,rig,critical)
  await check_jory_dodge(actor,rig)
  await check_jory_recoil(actor,rig,false)
  await check_jory_recoil(actor,rig,true)
 if id=="recruit_arden":await check_arden_cut(actor,rig)
 if id in ["recruit_meret","recruit_linnet"]:
  assert(layer.identity.cloak.anchor.visible==not unit.get("promotion","").is_empty(),"Fitted Warden coats replace the base cloak, and promoted Wardens keep theirs")
  for binding in [false,true]:check_staff_signature(actor,rig,id,binding)
  check_staff_signature(actor,rig,id,false,true)
  check_staff_recoil(actor,rig,id)
  check_staff_stagger(actor,rig,id)
  if verify_poses:await check_staff_stagger_preview(actor)
  assert(actor.select_staff_motion(false))
 if id in ["recruit_tem","recruit_arden"] and unit.get("promotion","").is_empty():
  assert(not layer.identity.cloak.anchor.visible,"The fitted base outfit supplies the visible shoulder layers")
  if is_instance_valid(layer.identity.mantle):assert(not layer.identity.mantle.anchor.visible)
 if id=="olt":
  assert(not layer.identity.cloak.anchor.visible)
  if is_instance_valid(layer.identity.mantle):assert(not layer.identity.mantle.anchor.visible)
  var costume=rig.get_node("CompanyCostume")
  var materials=range(costume.mesh.get_surface_count()).map(func(slot):return costume.mesh.surface_get_material(slot).resource_name.get_slice(".",0))
  assert("Mantle" in materials and "Thread" in materials and "Linen" in materials)
  for key in ["cast","cast_recover","down"]:
   await actor.pose(key,.01).finished
   assert(actor.socket_position("gaze").is_finite() and costume.visible and costume.skin!=null)
 var appearances=rig.get_children().filter(func(part):return part is MeshInstance3D and part.visible)
 assert(appearances.size()>=1)
 var skin_materials=[]
 for part in appearances:
  if not str(part.name) in ["CompanyHead","CompanyCostume","Lyra"]:continue
  assert(part.skin!=null and part.mesh.get_surface_count()>=2)
  for slot in part.mesh.get_surface_count():
   var material=part.mesh.surface_get_material(slot)
   if material.resource_name.get_slice(".",0)=="Skin":
    var skin=part.get_active_material(slot)
    assert(skin is ShaderMaterial and skin.shader==Company.SkinShade)
    assert(skin.get_shader_parameter("skin_tint")==layer.face.get_shader_parameter("skin_tint"))
    if part.name=="CompanyHead":shaded_ears+=1
    if skin not in skin_materials:skin_materials.append(skin)
   var finish=Company.costume_finish(material)
   if finish==null:continue
   assert(material.vertex_color_use_as_albedo and part.get_active_material(slot)==finish)
   assert(not part.mesh.surface_get_arrays(slot)[Mesh.ARRAY_TEX_UV].is_empty())
   if material.resource_name.get_slice(".",0) in Company.HAIR:
    assert(finish.get_shader_parameter("finish")==3 and finish.get_shader_parameter("surface_metallic")==0.0)
    painted_hair+=1
   finished_surfaces+=1
  for index in part.skin.get_bind_count():
   var bone=rig.find_bone(part.skin.get_bind_name(index))
   assert(bone>=0 and (rig.get_bone_global_rest(bone)*part.skin.get_bind_pose(index)).is_equal_approx(Transform3D.IDENTITY))
 if id!="lyra":assert(skin_materials.size()==1)
 if id=="imperial_corsair":
  var head=rig.get_node("CompanyHead")
  var beard_slot=range(head.mesh.get_surface_count()).filter(func(slot):
   return head.mesh.surface_get_material(slot).resource_name=="CorsairBeard")
  assert(head.visible and beard_slot.size()==1,"The Imperial Corsair has a separately painted beard on his fitted head")
  assert(head.get_active_material(beard_slot[0]).get_shader_parameter("finish")==3)
 if id in ["imperial_arcanist","imperial_warden"]:
  var head=rig.get_node("CompanyHead")
  var cloth_slots=range(head.mesh.get_surface_count()).filter(func(slot):
   return head.mesh.surface_get_material(slot).resource_name in ["Hood","SurveySeam"])
  assert(head.visible and cloth_slots.size()==2,"Fitted casters keep their hood and padded opening in the live builder")
  for slot in cloth_slots:
   assert(head.get_active_material(slot) is ShaderMaterial)
   assert(head.mesh.surface_get_arrays(slot)[Mesh.ARRAY_VERTEX].size()>100)
 if id=="imperial_knight":
  var head=rig.get_node("CompanyHead")
  var visor_and_crest=range(head.mesh.get_surface_count()).filter(func(slot):
   return head.mesh.surface_get_material(slot).resource_name.get_slice(".",0) in ["VisorSlit","Plume"])
  assert(head.visible and visor_and_crest.size()==2,"The ordinary Knight has a fitted visor and crest")
  for slot in visor_and_crest:
   assert(head.mesh.surface_get_arrays(slot)[Mesh.ARRAY_VERTEX].size()>100)
 looks_seen[id]=true
 if unit.get("promotion","")!="":assert(actor.get_meta("promotion_look","")==unit.promotion)
 if unit.get("boss",false):
  assert(actor.get_meta("commander","")==id)
  if Commanders.profile(unit).appearance.has("circlet"):
   var head=rig.get_node("CompanyHead")
   var painted_jewel=range(head.mesh.get_surface_count()).any(func(surface):
    return head.mesh.surface_get_material(surface).resource_name=="Jewel")
   assert(head.visible and painted_jewel,"The visible commander portrait keeps its jeweled circlet")
 if id=="yuna":
  var base=unit.get("promotion","").is_empty()
  var costume=rig.get_node("CompanyCostume").mesh
  var head=rig.get_node("CompanyHead").mesh
  assert(range(costume.get_surface_count()).any(func(slot):return costume.surface_get_material(slot).resource_name.get_slice(".",0)=="PalaceGold")==base)
  assert(range(head.get_surface_count()).any(func(slot):return head.surface_get_material(slot).resource_name.get_slice(".",0)=="PalaceGold"))
  if base:assert(not layer.identity.cloak.anchor.visible)
  assert(actor.poses.windup.clip==Cut.CLIP and is_equal_approx(actor.poses.windup.duration,.43))
 if id=="silas":
  var base=unit.get("promotion","").is_empty()
  var costume=rig.get_node("CompanyCostume").mesh
  var head=rig.get_node("CompanyHead").mesh
  assert(range(costume.get_surface_count()).any(func(slot):return costume.surface_get_material(slot).resource_name.get_slice(".",0)=="CoatFacing")==base)
  assert(range(head.get_surface_count()).any(func(slot):return head.surface_get_material(slot).resource_name.get_slice(".",0)=="Stubble"))
  if base:assert(layer.identity.cloak.anchor.visible)
 check_motion(actor,layer,id)
 if unit.job=="Corsair" or id in ["yuna","silas","sera"]:check_fall(actor,id)
 if verify_poses:
  if unit.weapon=="sword" and unit.item!="estoc":
   assert(actor.poses.windup.clip==(ArdenMotion.CLIP if id=="recruit_arden" else Cut.CLIP))
  for key in ["idle","windup","strike","recover"]:
   actor.pose(key,.008)
   await actor.pose_tween.finished
   assert(actor.socket_position("gaze").is_finite() and actor.socket_position("impact").is_finite())
   phases+=1
  layer.identity.blink.set_closed(true);layer._process(0)
  assert(layer.face.get_shader_parameter("eyes_closed"))
  layer.identity.blink.set_closed(false)
  actor.pose("windup",.3);layer._process(.2)
  assert(is_equal_approx(layer.face.get_shader_parameter("battle_focus"),Company.AIM_FOCUS[unit.job]))
  actor.pose("critical_windup",.3);layer._process(.022)
  assert(layer.expression>Company.AIM_FOCUS[unit.job] and layer.expression<1.0)
  layer._process(.25);assert(layer.face.get_shader_parameter("battle_focus")==1.0)
  actor.pose("strike",.16);layer._process(.07)
  assert(layer.face.get_shader_parameter("battle_focus")==1.0 and not layer.face.get_shader_parameter("eyes_closed"))
  actor.pose("idle",.2);layer._process(.2)
  assert(layer.face.get_shader_parameter("battle_focus")==0.0)
 actor.queue_free();await process_frame

func check_knight_guard(actor,rig: Skeleton3D,id: String):
 var windup=actor.poses.windup
 var thrust=actor.poses.strike;var recovery=actor.poses.recover
 var shows_shield=id=="oren"
 assert(windup.clip==("OrenLeadsWithTheShield" if shows_shield else "PetraSetsTheLowLance"))
 assert(is_equal_approx(windup.duration,.46 if shows_shield else .43))
 assert(thrust.clip==windup.clip and recovery.clip==windup.clip and windup.to==thrust.from and thrust.to==recovery.from)
 assert(actor.poses.critical_windup.clip=="LanceWindup" and actor.poses.critical_strike.clip=="LanceStrike" and actor.poses.critical_recover.clip=="LanceRecover")
 var plate=actor.socket_node("guard")
 var feet=["ball_l","ball_r"].map(func(joint):return rig.find_bone(joint))
 var pelvis=rig.find_bone("pelvis")
 actor.player.get_animation(windup.clip).loop_mode=Animation.LOOP_NONE
 actor.player.play(windup.clip,0);actor.player.seek(0.0,true,true);actor.player.pause();actor.refresh_skeleton()
 var ready=rig.to_local(plate.global_position)
 var support=feet.map(func(bone):return rig.get_bone_global_pose(bone))
 for index in 61:
  actor.player.seek(recovery.to*index/60.0,true,true);actor.refresh_skeleton()
  for foot in feet.size():
   assert(rig.get_bone_global_pose(feet[foot]).origin.distance_to(support[foot].origin)<.001)
 actor.player.seek(.22,true,true);actor.refresh_skeleton()
 var shield_shift=rig.to_local(plate.global_position)-ready
 if shows_shield:assert(shield_shift.z>.30,"Oren sets the shield before extending the lance")
 else:assert(shield_shift.x>.075 and shield_shift.y<-.07,"Petra drops the shield outside her hip to clear the lance")
 var set_position=rig.get_bone_global_pose(pelvis).origin.z
 actor.player.seek(thrust.to,true,true);actor.refresh_skeleton()
 assert(rig.get_bone_global_pose(pelvis).origin.z>set_position+.065,"The Knight shifts into the hit over planted boots")
 actor.player.seek(recovery.to,true,true);actor.refresh_skeleton()
 assert(rig.to_local(plate.global_position).is_equal_approx(ready),"The shield returns to its fitted carry")

func check_sword_preparation(actor,rig: Skeleton3D,id: String):
 assert(actor.poses.windup.clip==Cut.CLIP and is_equal_approx(actor.poses.windup.duration,.46 if id=="cassian" else .38))
 assert(actor.poses.critical_windup.clip=="SwordCriticalAttack")
 var library=actor.player.get_animation_library("")
 var fitted=library.get_animation(Cut.CLIP)
 var comparison="UnadjustedPassingCut"
 assert(Cut.configure(actor.player,rig).is_empty())
 library.rename_animation(Cut.CLIP,comparison)
 library.add_animation(Cut.CLIP,fitted)
 var bones=["pelvis","hand_r","ball_l","ball_r"].map(func(joint):return rig.find_bone(joint))
 for time in [0.0,.14,.245,.34,.40,Cut.CONTACT,Cut.FINISH]:
  actor.player.play(comparison,0);actor.player.seek(time,true,true);actor.player.pause();actor.refresh_skeleton()
  var standard=bones.map(func(bone):return rig.get_bone_global_pose(bone))
  actor.player.play(Cut.CLIP,0);actor.player.seek(time,true,true);actor.player.pause();actor.refresh_skeleton()
  if time==.245:
   var hip=rig.get_bone_global_pose(bones[0]);var sword=rig.get_bone_global_pose(bones[1])
   if id=="cassian":
    assert(hip.origin.y<standard[0].origin.y-.05 and hip.origin.z<standard[0].origin.z-.06)
    assert(sword.origin.x>standard[1].origin.x+.12 and sword.basis.get_rotation_quaternion().angle_to(standard[1].basis.get_rotation_quaternion())>.55)
   else:
    assert(hip.origin.x>standard[0].origin.x+.075 and sword.origin.y<standard[1].origin.y-.13)
    assert(rig.get_bone_global_pose(bones[2]).origin.x>standard[2].origin.x+.10,"Nell slips her lead foot out as the blade drops")
  for index in ([2,3] if id=="cassian" else [3]):
   assert(rig.get_bone_global_pose(bones[index]).origin.distance_to(standard[index].origin)<.001,"The fitted preparation keeps the planted foot")
  if time in [0.0,Cut.CONTACT,Cut.FINISH]:
   assert(range(bones.size()).all(func(index):return rig.get_bone_global_pose(bones[index]).is_equal_approx(standard[index])))
 library.remove_animation(comparison)

func check_motion(actor,layer,id: String):
 var motion=layer.motion
 assert(motion.chest>=0 and motion.neck>=0 and motion.player==actor.player)
 var phases_for_unit=actor.poses.keys()
 for key in EXTRA_PHASES:
  if not key in phases_for_unit:phases_for_unit.append(key)
 for key in phases_for_unit:
  actor.pose(key,.025)
  assert(motion.phase==key and motion.end>motion.start,id+" samples "+key+" from the active clip interval")
  var offset=motion.offsets(.52)
  assert(offset[0].is_finite() and offset[1].is_finite(),id+" has finite motion for "+key)
  if motion.authored:
   assert(actor.player.assigned_animation in motion.authored_clips)
  else:assert(offset[0].length()+offset[1].length()>.001,id+" has a distinct motion adjustment for "+key)
  if key in RELEASES:
   assert(motion.offsets(1.0)==[Vector3.ZERO,Vector3.ZERO],id+" keeps the source weapon release")
  adjusted+=1
 if actor.stride_length>0:
  actor.pose("advance",.025)
  actor.advance_stride(actor.stride_length*.24)
  assert(is_equal_approx(motion.progress(),actor.stride_phase),"A paused stride samples the same cursor as its feet")

func check_staff_signature(actor,rig: Skeleton3D,id: String,binding: bool,reviving=false):
 var hand=rig.find_bone("hand_l")
 var shoulder=rig.find_bone("upperarm_l")
 var feet=[rig.find_bone("foot_l"),rig.find_bone("foot_r")]
 var name_value=CharterStaff.REVIVAL if reviving else CharterStaff.BINDING if binding else CharterStaff.CLIP
 assert(actor.select_staff_motion(binding,reviving) and actor.poses.cast.clip==name_value)
 var clip=actor.player.get_animation(name_value)
 assert(clip!=null and actor.poses.cast_windup.to==actor.poses.cast.from and actor.poses.cast.to==actor.poses.cast_recover.from)
 for joint in CharterStaff.ARM:
  var track=clip.find_track(NodePath("Armature/Skeleton3D:"+joint),Animation.TYPE_ROTATION_3D)
  assert(track>=0)
  var previous=clip.rotation_track_interpolate(track,0.0)
  for step in range(1,ceili(clip.length*100)+1):
   var next=clip.rotation_track_interpolate(track,step*.01)
   assert(previous.angle_to(next)<.40,"%s %s %s at %.2f turns %.3f radians"%[id,name_value,joint,step*.01,previous.angle_to(next)])
   previous=next
 actor.player.stop();actor.player.play(name_value)
 actor.player.seek(0.0,true,true);actor.player.pause();actor.refresh_skeleton()
 var planted=feet.map(func(bone):return rig.get_bone_global_pose(bone).origin)
 var ready=rig.get_bone_global_pose(hand).origin
 var source=actor.socket_node("projectile")
 var weapon=source.get_parent()
 for index in 17:
  actor.player.seek(clip.length*index/16.0,true,true);actor.refresh_skeleton()
  assert(source.global_position.is_equal_approx(weapon.to_global(Vector3(0,.78,0))))
  var upright=weapon.global_basis.y.normalized().dot(Vector3.UP)
  var clearance=weapon.to_global(Vector3(0,-.625,0)).y-actor.global_position.y
  assert(upright>.85 and clearance>=.014,"%s %s frame %d staff tilt %.3f and floor clearance %.3f"%[id,name_value,index,upright,clearance])
  for foot in feet.size():assert(rig.get_bone_global_pose(feet[foot]).origin.distance_to(planted[foot])<.001)
 assert(rig.get_bone_global_pose(hand).origin.is_equal_approx(ready))
 actor.player.seek(CharterStaff.RELEASED,true,true);actor.refresh_skeleton()
 var raised=rig.get_bone_global_pose(hand).origin-rig.get_bone_global_pose(shoulder).origin
 var palm=rig.get_bone_global_pose(hand).basis.x
 if reviving:
  actor.player.seek(CharterStaff.PREPARED,true,true);actor.refresh_skeleton()
  var lowered=rig.get_bone_global_pose(hand).origin-rig.get_bone_global_pose(shoulder).origin
  assert(raised.y-lowered.y>.15 and raised.z>.21)
  assert(lowered.y<-.37 and palm.y>.78 if id=="recruit_meret" else raised.y>.11 and palm.z>.75)
  if id=="recruit_linnet":
   assert(raised.z-lowered.z>.10)
  check_revival_sightline(actor,rig,id)
 elif binding:
  assert(raised.z>.25 and (raised.y>-.22 and palm.y<-.83 if id=="recruit_meret" else raised.y>.02 and raised.x>.20 and palm.z>.65))
 else:
  assert(raised.z>.27 and (raised.y<-.24 and palm.y>.88 if id=="recruit_meret" else raised.y>-.10 and palm.z>.68))
  actor.player.seek(.94,true,true);actor.refresh_skeleton()
  var recovering=rig.get_bone_global_pose(hand)
  var toward=rig.get_bone_global_pose(shoulder).origin
  assert(recovering.basis.x.y<-.66 if id=="recruit_meret" else recovering.origin.x-toward.x<.02 and recovering.origin.y-toward.y>-.18)

func check_revival_sightline(actor,rig: Skeleton3D,id: String):
 var original=actor.rotation
 var neck=rig.find_bone("neck_01")
 var tip=rig.find_bone("index_04_leaf_l")
 for direction in [-1,1]:
  actor.rotation.y=-direction*PI/2
  var patient=actor.position+Vector3.RIGHT*4*direction
  var frame=CombatCamera.staff_frame(actor.position,patient,"revival_gesture",false)
  var eye: Vector3=frame.anchor
  for tick in range(18,28):
   actor.player.seek(tick*.02,true,true)
   actor.refresh_skeleton()
   var face=rig.to_global(rig.get_bone_global_pose(neck).origin)+Vector3.UP*.14
   var finger=rig.to_global(rig.get_bone_global_pose(tip).origin)
   var clearance=eye.direction_to(face).angle_to(eye.direction_to(finger))
   assert(clearance>.042,"%s’s hand must clear the face through the lift at %.2f, got %.3f radians"%[id,tick*.02,clearance])
   if id=="recruit_meret":
    var crown=actor.socket_position("projectile")
    var shaft=actor.socket_node("projectile").get_parent()
    var base=shaft.to_global(Vector3(0,-.625,0))
    var nearest=Geometry3D.get_closest_point_to_segment(face,base,crown)
    assert(eye.direction_to(face).angle_to(eye.direction_to(nearest))>.028,"Meret’s staff clears her face through the lift.")
    assert(eye.direction_to(face).angle_to(eye.direction_to(crown))>.04,"Meret’s crystal stays visible above her hood.")
    var hold=rig.get_node("StaffSupport")
    assert(hold.revival_lift>.99 and hold.target_pose().origin.distance_to(rig.get_node("WeaponHand").position)<.001)
 if id=="recruit_meret":
  actor.player.seek(CharterStaff.FINISH,true,true);actor.refresh_skeleton()
  assert(is_zero_approx(rig.get_node("StaffSupport").revival_lift))
 actor.rotation=original

func check_staff_recoil(actor,rig: Skeleton3D,id: String):
 var hit=actor.poses.braced_hit
 var reset=actor.poses.hit_recover
 assert(hit.clip==CharterStaff.RECOIL and hit.clip==reset.clip and hit.to==reset.from)
 var feet=[rig.find_bone("foot_l"),rig.find_bone("foot_r")]
 var hips=rig.find_bone("pelvis")
 var shoulder=rig.find_bone("upperarm_l")
 var hand=rig.find_bone("hand_l")
 actor.player.stop();actor.player.play(hit.clip,0.0)
 actor.player.seek(0.0,true,true);actor.player.pause();actor.refresh_skeleton()
 var planted=feet.map(func(bone):return rig.get_bone_global_pose(bone).origin)
 var ready=rig.get_bone_global_pose(hips).origin
 var tip=actor.socket_node("projectile")
 var staff=tip.get_parent()
 for index in 33:
  actor.player.seek(reset.to*index/32.0,true,true);actor.refresh_skeleton()
  for foot in feet.size():assert(rig.get_bone_global_pose(feet[foot]).origin.distance_to(planted[foot])<.002)
  assert(tip.global_position.is_equal_approx(staff.to_global(Vector3(0,.78,0))))
  assert(staff.to_global(Vector3(0,-.625,0)).y-actor.global_position.y>=.014)
 assert(rig.get_bone_global_pose(hips).origin.distance_to(ready)<.001)
 actor.player.seek(hit.to,true,true);actor.refresh_skeleton()
 var shift=rig.get_bone_global_pose(hips).origin-ready
 var reach=rig.get_bone_global_pose(hand).origin-rig.get_bone_global_pose(shoulder).origin
 if id=="recruit_meret":
  assert(shift.y<-.09 and reach.x<-.10 and reach.y<-.20)
 else:
  assert(shift.z<-.11 and reach.y>-.05 and reach.x>.10)

func check_staff_stagger(actor,rig: Skeleton3D,id: String):
 var hit: Dictionary=actor.poses.critical_stagger
 var reset: Dictionary=actor.poses.critical_hit_recover
 assert(hit.clip==CharterStaff.CRITICAL_RECOIL and reset.clip==hit.clip and hit.to==reset.from)
 var feet=["foot_l","foot_r"].map(func(bone):return rig.find_bone(bone))
 var hip=rig.find_bone("pelvis")
 var staff=actor.socket_node("projectile").get_parent()
 var grip: Transform3D=staff.transform
 var steps=id=="recruit_linnet"
 for facing in [-1,1]:
  actor.rotation.y=facing*PI/2
  actor.player.stop();actor.player.play(hit.clip,0.0)
  actor.player.seek(0.0,true,true);actor.player.pause();actor.refresh_skeleton()
  var planted=feet.map(func(bone):return rig.get_bone_global_pose(bone).origin)
  var ready=rig.get_bone_global_pose(hip).origin
  var lift=0.0
  for index in 41:
   actor.player.seek(reset.to*index/40.0,true,true);actor.refresh_skeleton()
   var left: Vector3=rig.get_bone_global_pose(feet[0]).origin-planted[0]
   var right: Vector3=rig.get_bone_global_pose(feet[1]).origin-planted[1]
   assert(left.length()<.010 and (right.y>-.012 if steps else right.length()<.010))
   lift=maxf(lift,right.y)
   assert(staff.transform==grip and staff.to_global(Vector3(0,-.625,0)).y-actor.global_position.y>=.012)
  assert(lift>.038 if steps else lift<.010)
  assert(rig.get_bone_global_pose(hip).origin.distance_to(ready)<.002)
  assert(rig.get_bone_global_pose(feet[1]).origin.distance_to(planted[1])<.002)
  actor.player.seek(hit.to,true,true);actor.refresh_skeleton()
  var shift: Vector3=rig.get_bone_global_pose(hip).origin-ready
  var step: Vector3=rig.get_bone_global_pose(feet[1]).origin-planted[1]
  assert(shift.z<-.18 and step.z<-.19 and absf(step.y)<.008 if steps else shift.y<-.18)
 actor.rotation.y=0.0

func check_staff_stagger_preview(actor):
 var preview=PreviewAction.new()
 actor.add_child(preview);preview.configure(actor)
 var seen=[]
 var observe=func():
  if actor.pose_name in ["critical_stagger","critical_hit_recover"] and actor.pose_name not in seen:
   seen.append(actor.pose_name)
 process_frame.connect(observe)
 preview.play("critical_hit")
 await preview.finished
 process_frame.disconnect(observe)
 assert(seen==["critical_stagger","critical_hit_recover"] and actor.pose_name=="idle")
 preview.queue_free()

func check_arden_estoc(app,unit: Dictionary):
 var arden=app.make_fighter(unit.merged({"item":"estoc"},true),Vector3(35,0,0))
 var rig=arden.model.get_node("Rig/Armature/Skeleton3D")
 var grip=rig.get_node("WeaponHand/Grip")
 assert(arden.contact==null and grip.thrust_arm!=null)
 var rear=rig.find_bone("foot_l")
 var front=rig.find_bone("foot_r")
 var hip=rig.find_bone("pelvis")
 var tip=arden.socket_node("trail_tip")
 var inner=arden.socket_node("trail_inner")
 var grip_at_rest=grip.transform
 var ordinary_crouch=0.0
 for side in [-1,1]:
  arden.rotation.y=-side*PI/2
  for critical in [false,true]:
   var clip=ArdenMotion.ESTOC_CRITICAL if critical else ArdenMotion.ESTOC
   var kind="critical_" if critical else ""
   for height in [1.1,1.65]:
    var target=arden.global_position+Vector3(side*1.4,height,.12)
    arden.aim_at(target)
    await arden.pose(kind+"windup",.012).finished
    assert(arden.player.assigned_animation==clip)
    var planted=rig.get_bone_global_pose(rear).origin
    var stride=rig.get_bone_global_pose(front).origin
    var chamber=tip.global_position.distance_to(target)
    var low=rig.get_bone_global_pose(hip).origin.y
    assert(chamber>.24)
    if critical:assert(low<ordinary_crouch-.035)
    else:ordinary_crouch=low
    var swing=arden.pose("strike",.012)
    for step in range(1,33):
     arden.player.seek(lerpf(ArdenMotion.ESTOC_SET,ArdenMotion.ESTOC_CONTACT,step/32.0),true,true)
     arden.refresh_skeleton()
     assert(rig.get_bone_global_pose(rear).origin.distance_to(planted)<.006)
     assert(grip.transform==grip_at_rest and tip.global_position.y>.03 and inner.global_position.y>.03)
    await swing.finished
    assert(arden.player.assigned_animation==clip)
    var extension=rig.get_bone_global_pose(front).origin-stride
    assert(extension.z>(.32 if critical else .22) and absf(extension.y)<.009,
     "Estoc front foot extension %s for %s critical=%s"%[extension,unit.get("promotion",""),critical])
    var gap=tip.global_position.distance_to(target)
    assert(gap<.007,"Estoc contact gap %.4f m on %s at height %.2f"%[gap,unit.get("promotion",""),height])
    assert(inner.global_position.direction_to(tip.global_position).dot(grip.global_position.direction_to(target))>.985)
    await arden.pose("recover",.012).finished
    assert(arden.player.assigned_animation==clip and rig.get_bone_global_pose(front).origin.distance_to(stride)<.006)
 arden.clear_aim()
 arden.rotation.y=0
 await check_arden_stagger(arden,rig)
 arden.queue_free()
 print("PASS: Arden’s ",unit.get("promotion","base")," estoc plants the rear foot and reaches both chests in both directions with both thrusts")

func check_sable_brace(actor,rig: Skeleton3D):
 var guard=actor.socket_node("guard")
 var shield=guard.get_parent()
 var feet=[rig.find_bone("foot_l"),rig.find_bone("foot_r")]
 var pelvis=rig.find_bone("pelvis")
 assert(actor.poses.guard.clip==SableMotion.GUARD and actor.poses.strike.clip==SableMotion.THRUST)
 assert(actor.poses.windup.to==actor.poses.strike.from and actor.poses.strike.to==actor.poses.recover.from)
 assert(actor.poses.critical_strike.clip==SableMotion.CRITICAL and actor.poses.critical_recover.clip==SableMotion.CRITICAL)
 assert(actor.poses.critical_windup.to==actor.poses.critical_strike.from and actor.poses.critical_strike.to==actor.poses.critical_recover.from)
 var ordinary_cover=0.0
 for name_value in [SableMotion.GUARD,SableMotion.THRUST,SableMotion.CRITICAL]:
  actor.player.stop();actor.player.play(name_value)
  actor.player.seek(0.0,true,true);actor.player.pause();actor.refresh_skeleton()
  var lower=rig.get_bone_global_pose(pelvis).origin
  var stance=feet.map(func(bone):return rig.get_bone_global_pose(bone).origin)
  var clip=actor.player.get_animation(name_value)
  var joints=["upperarm_l","lowerarm_l","thigh_l","calf_l","thigh_r","calf_r"]
  for joint in joints:
   var track=clip.find_track(NodePath("Armature/Skeleton3D:"+joint),Animation.TYPE_ROTATION_3D)
   assert(track>=0)
   var last=clip.rotation_track_interpolate(track,0.0)
   for frame in range(1,ceili(clip.length*100)):
    var next=clip.rotation_track_interpolate(track,frame*.01)
    assert(last.angle_to(next)<.32)
    last=next
  for index in 15:
   actor.player.seek(clip.length*index/14.0,true,true);actor.refresh_skeleton()
   for foot in feet.size():assert(rig.get_bone_global_pose(feet[foot]).origin.distance_to(stance[foot])<.002)
  var keyed={SableMotion.GUARD:SableMotion.BRACE,SableMotion.THRUST:SableMotion.SET,SableMotion.CRITICAL:SableMotion.CRITICAL_SET}[name_value]
  actor.player.seek(keyed,true,true);actor.refresh_skeleton()
  var shield_pose=rig.global_transform.affine_inverse()*shield.global_transform
  var hip=rig.get_bone_global_pose(pelvis).origin
  var cover=shield_pose.origin.y-hip.y
  assert(shield_pose.basis.z.normalized().z<-.96)
  if name_value==SableMotion.CRITICAL:
   var shoulder=rig.get_bone_global_pose(rig.find_bone("upperarm_l")).origin
   assert(shield_pose.origin.z-shoulder.z>.32)
   assert(hip.y<lower.y-.13 and hip.z<lower.z-.12 and cover>ordinary_cover+.025)
   actor.player.seek(SableMotion.CRITICAL_COVER,true,true);actor.refresh_skeleton()
   assert(rig.to_local(shield.global_position).z>.30)
  else:
   assert(hip.y<lower.y-.075 and shield_pose.origin.y>1.11 and shield_pose.origin.z>.30)
   if name_value==SableMotion.THRUST:ordinary_cover=cover
 for attack in [actor.poses.strike,actor.poses.critical_strike]:
  actor.player.stop();actor.player.play(attack.clip);actor.player.pause()
  for direction in [-1,1]:
   actor.rotation.y=PI*.5*direction;actor.force_update_transform()
   var target=rig.to_global(Vector3(.06,1.12,2.05))
   actor.aim_at(target)
   actor.player.seek(attack.to,true,true);actor.refresh_skeleton()
   assert(actor.socket_position("trail_tip").distance_to(target)<.008)
 actor.clear_aim()

func check_sable_recoil(actor,rig: Skeleton3D):
 var guard=actor.socket_node("guard")
 var pelvis=rig.find_bone("pelvis")
 var stance=["foot_l","foot_r"].map(func(joint):return rig.find_bone(joint))
 actor.player.stop();actor.player.play(SableMotion.GUARD)
 actor.player.seek(SableMotion.BRACE,true,true);actor.player.pause();actor.refresh_skeleton()
 var contact=rig.to_local(guard.global_position)
 var belt=rig.get_bone_global_pose(pelvis).origin
 var feet=stance.map(func(bone):return rig.get_bone_global_pose(bone).origin)
 assert(actor.poses.critical_stagger.contact=="guard")
 var guard_normal=rig.global_basis.inverse()*guard.global_basis.z.normalized()
 for critical in [false,true]:
  var recoil=actor.poses.critical_stagger if critical else actor.poses.shield_hit
  var reset=actor.poses.critical_hit_recover if critical else actor.poses.shield_recover
  var expected=SableMotion.CRITICAL_RECOIL if critical else SableMotion.RECOIL
  assert(recoil.clip==expected and recoil.to==reset.from and recoil.clip==reset.clip)
  actor.player.stop();actor.player.play(recoil.clip)
  actor.player.seek(0.0,true,true);actor.player.pause();actor.refresh_skeleton()
  assert(rig.to_local(guard.global_position).distance_to(contact)<.002)
  for frame in 34:
   var time=reset.to*frame/33.0
   actor.player.seek(time,true,true);actor.refresh_skeleton()
   for index in feet.size():assert(rig.get_bone_global_pose(stance[index]).origin.distance_to(feet[index])<.002)
  actor.player.seek(recoil.to,true,true);actor.refresh_skeleton()
  assert(rig.to_local(guard.global_position).z<contact.z-.11)
  var caught=rig.get_bone_global_pose(pelvis).origin
  assert(caught.z<belt.z-(.21 if critical else .135))
  if critical:
   var turned=rig.global_basis.inverse()*guard.global_basis.z.normalized()
   assert(caught.y<belt.y-.15 and guard_normal.angle_to(turned)>.38)
  actor.player.seek(reset.to,true,true);actor.refresh_skeleton()
  assert(rig.get_bone_global_pose(pelvis).origin.z>belt.z-.025)

func check_sable_throw(actor,rig: Skeleton3D,critical: bool):
 var expected=SableMotion.CRITICAL_THROW if critical else SableMotion.THROW
 var clip=actor.player.get_animation(expected)
 var prefix="critical_" if critical else ""
 var windup=actor.poses[prefix+"throw_windup"]
 var release=actor.poses[prefix+"throw"]
 var recovery=actor.poses[prefix+"throw_recover"]
 assert(windup.clip==expected and release.clip==windup.clip and recovery.clip==release.clip)
 assert(windup.to==release.from and release.to==recovery.from)
 assert(actor.poses.critical_throw_windup.duration>actor.poses.throw_windup.duration)
 var pelvis=rig.find_bone("pelvis")
 var feet=[rig.find_bone("foot_l"),rig.find_bone("foot_r")]
 var fingers=NodePath("Armature/Skeleton3D:index_02_r")
 var finger=clip.find_track(fingers,Animation.TYPE_ROTATION_3D)
 var closed=clip.rotation_track_interpolate(finger,0.0)
 actor.player.stop();actor.player.play(expected)
 actor.player.seek(0,true,true);actor.player.pause();actor.refresh_skeleton()
 var plate=actor.socket_node("guard").get_parent()
 var resting_shield=rig.to_local(plate.global_position)
 var stance=feet.map(func(bone):return rig.get_bone_global_pose(bone).origin)
 var ready=rig.get_bone_global_pose(pelvis).origin
 for frame in 31:
  actor.player.seek(clip.length*frame/30.0,true,true);actor.refresh_skeleton()
  for foot in feet.size():assert(rig.get_bone_global_pose(feet[foot]).origin.distance_to(stance[foot])<.003)
 actor.player.seek(windup.to,true,true);actor.refresh_skeleton()
 var braced=rig.get_bone_global_pose(pelvis).origin
 var brace=.13 if critical else .08
 assert(braced.y<ready.y-brace and braced.z<ready.z-brace)
 var raised_shield=rig.to_local(plate.global_position)
 assert(raised_shield.y-resting_shield.y>(.065 if critical else .04))
 assert(raised_shield.z-rig.to_local(actor.socket_position("gaze")).z>.26)
 actor.player.seek(release.to,true,true);actor.refresh_skeleton()
 assert(rig.get_bone_global_pose(pelvis).origin.z>ready.z+(.15 if critical else .11))
 assert(clip.rotation_track_interpolate(finger,release.to).angle_to(closed)>.1)
 actor.player.seek(recovery.to,true,true);actor.refresh_skeleton()
 assert(rig.get_bone_global_pose(pelvis).origin.distance_to(ready)<.001)

func check_tem_draw(actor,rig: Skeleton3D):
 var bow=rig.get_node("WeaponHand/Bow")
 var weapon=bow.get_node("Weapon")
 var arrow=weapon.get_node("NockedArrow")
 var pelvis=rig.find_bone("pelvis")
 var feet=[rig.find_bone("foot_l"),rig.find_bone("foot_r")]
 assert(actor.poses.windup.clip==TemMotion.CLIP and actor.poses.critical_windup.duration>actor.poses.windup.duration)
 assert(actor.poses.windup.to==actor.poses.strike.from and actor.poses.strike.to==actor.poses.recover.from)
 assert(actor.poses.critical_windup.clip==TemMotion.CRITICAL and actor.poses.critical_strike.clip==TemMotion.CRITICAL and actor.poses.critical_recover.clip==TemMotion.CRITICAL)
 assert(actor.poses.critical_windup.to==actor.poses.critical_strike.from and actor.poses.critical_strike.to==actor.poses.critical_recover.from)
 for side in [-1,1]:
  actor.rotation.y=-side*PI/2
  actor.force_update_transform()
  var target=actor.global_position+Vector3(side*8.94,1.4,0)
  actor.aim_at(target)
  for critical in [false,true]:
   var clip_name=TemMotion.CRITICAL if critical else TemMotion.CLIP
   var clip=actor.player.get_animation(clip_name)
   bow.combat_pose("critical_windup" if critical else "windup")
   actor.player.stop();actor.player.play(clip_name)
   actor.player.seek(0.0,true,true);actor.player.pause();actor.refresh_skeleton()
   var height=rig.get_bone_global_pose(pelvis).origin.y
   var stance=feet.map(func(bone):return rig.get_bone_global_pose(bone).origin)
   var previous=[]
   for step in range(ceili(clip.length*100)+1):
    var time=minf(step*.01,clip.length)
    actor.player.seek(time,true,true);actor.refresh_skeleton()
    for foot in feet.size():assert(rig.get_bone_global_pose(feet[foot]).origin.distance_to(stance[foot])<.002)
    var originals=bow.arms.solve()
    var solved=bow.arms.chain.map(func(bone):return rig.get_bone_pose_rotation(bone))
    if not previous.is_empty():
     for index in solved.size():
      var turn=previous[index].angle_to(solved[index])
      assert(turn<.26,"Tem’s %s turned %f rad at %f"%[rig.get_bone_name(bow.arms.chain[index]),turn,time])
    previous=solved
    for index in bow.arms.chain.size():rig.set_bone_pose_rotation(bow.arms.chain[index],originals[index])
   actor.player.seek(.34,true,true);actor.refresh_skeleton()
   assert(bow.cant<-.25 if critical else is_zero_approx(bow.cant))
   for time in [TemMotion.DRAWN,TemMotion.AIM]:
    actor.player.seek(time,true,true);actor.refresh_skeleton()
    var nock=weapon.to_global(Vector3(0,0,.22+bow.draw_length()))
    assert(is_equal_approx(bow.draw,1.0) and bow.follow_through==0.0)
    assert(rig.get_bone_global_pose(pelvis).origin.y<height-(.13 if critical else .03))
    var head=rig.to_global(rig.get_bone_global_pose(rig.find_bone("Head")).origin)
    var arm=bow.arms.solve()
    var elbow=rig.to_global(rig.get_bone_global_pose(rig.find_bone("lowerarm_r")).origin)
    for index in bow.arms.chain.size():rig.set_bone_pose_rotation(bow.arms.chain[index],arm[index])
    assert(head.y-elbow.y>.10,"Tem’s bow elbow stays below his sightline.")
    var clearance=head.y-nock.y
    assert(clearance>.025 and clearance<.10,"Tem anchors the string under the jaw in both directions, clearance %f m"%clearance)
    assert(BowFit.draw_pad(rig).distance_to(nock)<.001)
    assert((-arrow.global_basis.z.normalized()).dot(arrow.global_position.direction_to(target))>.9999)
   actor.player.seek(TemMotion.RELEASE,true,true);actor.refresh_skeleton()
   var rest_nock=weapon.to_global(Vector3(0,0,.22))
   assert(bow.follow_through==1.0 and is_zero_approx(bow.draw))
   assert(BowFit.draw_pad(rig).distance_to(rest_nock)>.30)
   actor.player.seek(clip.length,true,true);actor.refresh_skeleton()
   assert(is_zero_approx(bow.cant) and absf(rig.get_bone_global_pose(pelvis).origin.y-height)<.001)
  actor.clear_aim()
 actor.rotation.y=0
 bow.combat_pose("idle")

func check_tem_recoil(actor,rig: Skeleton3D):
 var hit=actor.poses.braced_hit
 var recovery=actor.poses.hit_recover
 assert(hit.clip==TemMotion.RECOIL and recovery.clip==hit.clip and hit.to==recovery.from)
 var hand=rig.get_node("WeaponHand")
 var bow=hand.get_node("Bow");var arrow=bow.get_node("Weapon/NockedArrow")
 var fixed_grip=bow.transform
 var hips=rig.find_bone("pelvis");var feet=["foot_l","foot_r"].map(func(bone):return rig.find_bone(bone))
 for side in [-1,1]:
  actor.rotation.y=-side*PI*.5;actor.force_update_transform()
  await actor.pose("braced_hit",.012).finished
  assert(bow.holding and bow.projectile_spent and not arrow.visible)
  assert(bow.cant<-.48 and is_zero_approx(bow.draw))
  actor.player.stop();actor.player.play(hit.clip,0)
  actor.player.seek(hit.from,true,true);actor.player.pause();actor.refresh_skeleton()
  var ready=rig.get_bone_global_pose(hips).origin
  var planted=feet.map(func(bone):return rig.get_bone_global_pose(bone).origin)
  var previous=[]
  for step in range(41):
   actor.player.seek(step*.01,true,true);actor.refresh_skeleton()
   for index in feet.size():assert(rig.get_bone_global_pose(feet[index]).origin.distance_to(planted[index])<.003)
   assert(bow.arms.minimum_height(hand.global_transform)>actor.position.y+.20 and bow.transform==fixed_grip)
   var original=bow.arms.solve()
   var solved=bow.arms.chain.map(func(bone):return rig.get_bone_pose_rotation(bone))
   if not previous.is_empty():
    for index in solved.size():assert(solved[index].angle_to(previous[index])<.33)
   previous=solved
   for index in original.size():rig.set_bone_pose_rotation(bow.arms.chain[index],original[index])
  actor.player.seek(hit.to,true,true);actor.refresh_skeleton()
  var brace=rig.get_bone_global_pose(hips).origin-ready
  assert(brace.y<-.094 and brace.z<-.104)
  await actor.pose("hit_recover",.012).finished
  assert(is_zero_approx(bow.cant) and not arrow.visible and rig.get_bone_global_pose(hips).origin.distance_to(ready)<.002)
  await actor.pose("idle",.012).finished
  assert(not arrow.visible and bow.can_nock(),"Tem returns to ready with an empty bow and an arrow available in his quiver")
 actor.rotation.y=0

func check_jory_strike(actor,rig: Skeleton3D,critical=false):
 var mount=actor.mount
 var horse=mount.bones.Horse
 var grip=rig.get_node("WeaponHand/Grip")
 var feet=range(4).map(func(index):return mount.bones["HorseFoot"+str(index)])
 var toe=Mount.LEVEL_HOOF_CENTER-Vector3.UP*Mount.HOOF_RADII.y
 assert(actor.poses.advance.clip==JoryMotion.APPROACH and actor.poses.windup.clip==JoryMotion.THRUST)
 var clip=JoryMotion.CRITICAL if critical else JoryMotion.THRUST
 var windup="critical_windup" if critical else "windup"
 var strike="critical_strike" if critical else "strike"
 var recover="critical_recover" if critical else "recover"
 assert(actor.poses[windup].clip==clip and actor.poses[strike].clip==clip and actor.poses[recover].clip==clip)
 assert(actor.poses[windup].to==actor.poses[strike].from and actor.poses[strike].to==actor.poses[recover].from)
 for side in [-1,1]:
  actor.rotation.y=-side*PI/2
  actor.force_update_transform()
  var target=actor.global_position+Vector3(side*2.10,1.1,.06)
  actor.aim_at(target)
  await actor.pose(windup,.008).finished
  assert(horse.rotation.x<(-.17 if critical else -.09) and mount.brace.y<(-.11 if critical else -.07) and grip.lift==1.0)
  assert(is_equal_approx(grip.couch,1.0 if critical else 0.0))
  await actor.pose("strike",.008).finished
  assert(actor.player.assigned_animation==clip)
  assert(actor.socket_position("trail_tip").distance_to(target)<.005)
  await actor.pose("recover",.008).finished
  assert(mount.brace==Vector3.ZERO and is_zero_approx(grip.couch))
  actor.player.stop();actor.player.play(clip)
  actor.player.seek(0.0,true,true);actor.player.pause();actor.refresh_skeleton()
  var planted=feet.map(func(foot):return foot.to_global(toe))
  var seat=horse.to_global(Mount.SADDLE_CENTER)
  var rider=mount.source_rig.global_position
  var previous=[]
  var duration=actor.player.get_animation(clip).length
  for step in range(ceili(duration*100)+1):
   actor.player.seek(minf(step*.01,duration),true,true);actor.refresh_skeleton()
   for index in feet.size():
    assert(feet[index].to_global(toe).distance_to(planted[index])<.001)
    assert(feet[index].global_basis.y.normalized().dot(Vector3.UP)>.9999)
   assert((horse.to_global(Mount.SADDLE_CENTER)-seat).distance_to(mount.source_rig.global_position-rider)<.001)
   var bit=mount.reins.to_local(mount.bones.HorseHead.to_global(Reins.BIT))
   assert(mount.reins.inputs[1].distance_to(bit)<.001)
   var originals=grip.arms.solve()
   var rein=rig.to_global(rig.get_bone_global_pose(rig.find_bone("hand_l")).origin)
   assert(rein.distance_to(mount.rein_hand_target())<.012)
   for foot in ["r","l"]:
    var ball=rig.to_global(rig.get_bone_global_pose(rig.find_bone("ball_"+foot)).origin)
    var stirrup=horse.get_node("RightStirrup" if foot=="r" else "LeftStirrup")
    assert(ball.distance_to(stirrup.global_position+Vector3.UP*.0275)<.002)
   var solved=grip.arms.chain.map(func(bone):return rig.get_bone_pose_rotation(bone))
   if not previous.is_empty():
    for index in solved.size():assert(previous[index].angle_to(solved[index])<.24)
   previous=solved
   for index in grip.arms.chain.size():rig.set_bone_pose_rotation(grip.arms.chain[index],originals[index])
  actor.clear_aim()
 actor.rotation.y=0
 mount.begin_pose("idle",.008)
 assert(mount.brace==Vector3.ZERO)

func check_jory_dodge(actor,rig: Skeleton3D):
 var mount=actor.mount
 var horse=mount.bones.Horse
 var ready=actor.poses.evade
 var recovery=actor.poses.evade_recover
 assert(ready.clip==JoryMotion.EVADE and recovery.clip==ready.clip and ready.to==recovery.from)
 await actor.pose("idle",.01).finished
 var seat=horse.to_global(Mount.SADDLE_CENTER)
 var rig_origin=mount.source_rig.global_position
 await actor.pose("evade",.04).finished
 assert(mount.brace.y<-.11 and horse.rotation.x>.08)
 var lowest=mount.brace
 var returning=actor.pose("evade_recover",.04)
 assert(mount.brace.distance_to(lowest)<.001)
 assert((horse.to_global(Mount.SADDLE_CENTER)-seat).distance_to(mount.source_rig.global_position-rig_origin)<.001)
 var grip=rig.get_node("WeaponHand/Grip")
 var originals=grip.arms.solve()
 var hand=rig.to_global(rig.get_bone_global_pose(rig.find_bone("hand_l")).origin)
 assert(hand.distance_to(mount.rein_hand_target())<.012)
 for foot in ["r","l"]:
  var ball=rig.to_global(rig.get_bone_global_pose(rig.find_bone("ball_"+foot)).origin)
  var stirrup=horse.get_node("RightStirrup" if foot=="r" else "LeftStirrup")
  assert(ball.distance_to(stirrup.global_position+Vector3.UP*.0275)<.002)
 for index in grip.arms.chain.size():rig.set_bone_pose_rotation(grip.arms.chain[index],originals[index])
 await returning.finished
 assert(mount.brace==Vector3.ZERO)

func check_jory_throw(actor,rig: Skeleton3D,critical: bool):
 var mount=actor.mount
 var horse=mount.bones.Horse
 var grip=rig.get_node("WeaponHand/Grip")
 var javelin=actor.projectile_source()
 var feet=range(4).map(func(index):return mount.bones["HorseFoot"+str(index)])
 var toe=Mount.LEVEL_HOOF_CENTER-Vector3.UP*Mount.HOOF_RADII.y
 var clip_name=JoryMotion.CRITICAL_THROW if critical else JoryMotion.THROW
 var preparation="critical_throw_windup" if critical else "throw_windup"
 var throw_pose="critical_throw" if critical else "throw"
 var recovery="critical_throw_recover" if critical else "throw_recover"
 var clip=actor.player.get_animation(clip_name)
 assert(actor.poses[preparation].clip==clip_name and actor.poses[throw_pose].clip==clip_name and actor.poses[recovery].clip==clip_name)
 assert(actor.poses[preparation].to==actor.poses[throw_pose].from and actor.poses[throw_pose].to==actor.poses[recovery].from)
 var finger=clip.find_track(NodePath("Armature/Skeleton3D:index_02_r"),Animation.TYPE_ROTATION_3D)
 assert(clip.rotation_track_interpolate(finger,0).angle_to(clip.rotation_track_interpolate(finger,actor.poses[throw_pose].to))>.1)
 for side in [-1,1]:
  actor.rotation.y=-side*PI/2
  actor.force_update_transform()
  actor.aim_at(actor.global_position+Vector3(side*4,1.16 if side<0 else 2.28,.06))
  await actor.pose(preparation,.008).finished
  assert(mount.brace.x>(.13 if critical else .065) and grip.throw_raise==1.0 and javelin.visible)
  var poised=mount.brace
  var cast=actor.pose(throw_pose,.008)
  assert(mount.brace.distance_to(poised)<.001)
  await cast.finished
  assert(mount.brace.x<(-.14 if critical else -.08) and grip.throw_push==1.0 and not javelin.visible)
  await actor.pose(recovery if critical else "recover",.008).finished
  assert(mount.brace==Vector3.ZERO and not javelin.visible)
  grip.combat_pose(preparation)
  actor.player.stop();actor.player.play(clip_name)
  actor.player.seek(0,true,true);actor.player.pause();actor.refresh_skeleton()
  var planted=feet.map(func(foot):return foot.to_global(toe))
  var seat=horse.to_global(Mount.SADDLE_CENTER)
  var rider=mount.source_rig.global_position
  for step in 49:
   actor.player.seek(clip.length*step/48.0,true,true);actor.refresh_skeleton()
   for index in feet.size():assert(feet[index].to_global(toe).distance_to(planted[index])<.002)
   assert((horse.to_global(Mount.SADDLE_CENTER)-seat).distance_to(mount.source_rig.global_position-rider)<.001)
   var bit=mount.reins.to_local(mount.bones.HorseHead.to_global(Reins.BIT))
   assert(mount.reins.inputs[1].distance_to(bit)<.001)
   var originals=grip.arms.solve()
   var left_hand=rig.to_global(rig.get_bone_global_pose(rig.find_bone("hand_l")).origin)
   assert(left_hand.distance_to(mount.rein_hand_target())<.012,"Jory’s left hand should hold the rein through the weight transfer")
   for foot in ["r","l"]:
    var ball=rig.to_global(rig.get_bone_global_pose(rig.find_bone("ball_"+foot)).origin)
    var stirrup=horse.get_node("RightStirrup" if foot=="r" else "LeftStirrup")
    assert(ball.distance_to(stirrup.global_position+Vector3.UP*.0275)<.002)
   for index in grip.arms.chain.size():rig.set_bone_pose_rotation(grip.arms.chain[index],originals[index])
  actor.clear_aim()
 actor.rotation.y=0
 await actor.pose("idle",.008).finished

func check_jory_recoil(actor,rig: Skeleton3D,critical: bool):
 var mount=actor.mount
 var horse=mount.bones.Horse
 var grip=rig.get_node("WeaponHand/Grip")
 var projectile=actor.projectile_source()
 var hooves=range(4).map(func(index):return mount.bones["HorseFoot"+str(index)])
 var toe=Mount.LEVEL_HOOF_CENTER-Vector3.UP*Mount.HOOF_RADII.y
 var hit_pose="critical_stagger" if critical else "braced_hit"
 var recover_pose="critical_hit_recover" if critical else "hit_recover"
 var hit=actor.poses[hit_pose];var recover=actor.poses[recover_pose]
 assert(hit.clip==(JoryMotion.STAGGER if critical else JoryMotion.RECOIL) and recover.clip==hit.clip and hit.to==recover.from)
 for side in [-1,1]:
  actor.rotation.y=side*PI*.5;actor.force_update_transform()
  await actor.pose("idle",.012).finished
  if projectile!=null:
   grip.release_projectile()
   await actor.pose("idle",.012).finished
   assert(not projectile.visible and grip.javelin_spent)
  var planted=hooves.map(func(foot):return foot.to_global(toe))
  var seat=horse.to_global(Mount.SADDLE_CENTER)
  var rider=mount.source_rig.global_position
  var fixed_grip=grip.transform
  await actor.pose(hit_pose,.012).finished
  assert(grip.holding and grip.recoil>.98 and not grip.throwing)
  if critical:assert(horse.rotation.x>.11 and mount.brace.y<-.14 and mount.forehoof_step.x>.20)
  else:assert(horse.rotation.x<-.14 and mount.brace.y<-.08 and mount.brace.z>.07)
  var loaded=mount.brace
  var step_at_contact=mount.forehoof_step
  var returning=actor.pose(recover_pose,.012)
  assert(mount.brace.distance_to(loaded)<.001 and grip.recoil>.98 and mount.forehoof_step.distance_to(step_at_contact)<.001)
  await returning.finished
  assert(mount.brace==Vector3.ZERO and is_zero_approx(grip.recoil) and mount.forehoof_step==Vector2.ZERO)
  actor.player.stop();actor.player.play(hit.clip);actor.player.pause()
  var previous=[]
  var max_lift=0.0
  for step in range(ceili(recover.to*100.0)+1):
   actor.player.seek(step*.01,true,true);actor.refresh_skeleton()
   assert(grip.transform==fixed_grip and (projectile==null or not projectile.visible))
   for index in hooves.size():
    var hoof=hooves[index].to_global(toe)
    var shift=mount.forehoof_step if critical and index==Mount.RIGHT_FORELEG else Vector2.ZERO
    var expected=planted[index]+mount.global_basis*Vector3(0,shift.y,shift.x)
    assert(expected.distance_to(hoof)<.003,"Each hoof follows its mark throughout the recoil")
    max_lift=maxf(max_lift,hoof.y-planted[index].y)
   assert((horse.to_global(Mount.SADDLE_CENTER)-seat).distance_to(mount.source_rig.global_position-rider)<.001)
   var bit=mount.reins.to_local(mount.bones.HorseHead.to_global(Reins.BIT))
   assert(mount.reins.inputs[1].distance_to(bit)<.001)
   var originals=grip.arms.solve()
   assert(grip.arms.minimum_height(rig.global_transform*rig.get_bone_global_pose(rig.find_bone("hand_r")))>actor.position.y+.20)
   var rein=rig.to_global(rig.get_bone_global_pose(rig.find_bone("hand_l")).origin)
   assert(rein.distance_to(mount.rein_hand_target())<.012)
   for foot in ["r","l"]:
    var ball=rig.to_global(rig.get_bone_global_pose(rig.find_bone("ball_"+foot)).origin)
    var stirrup=horse.get_node("RightStirrup" if foot=="r" else "LeftStirrup")
    assert(ball.distance_to(stirrup.global_position+Vector3.UP*.0275)<.002)
   var solved=grip.arms.chain.map(func(bone):return rig.get_bone_pose_rotation(bone))
   if not previous.is_empty():
    for index in solved.size():assert(previous[index].angle_to(solved[index])<.27)
   previous=solved
   for index in originals.size():rig.set_bone_pose_rotation(grip.arms.chain[index],originals[index])
  if critical:assert(max_lift>.12)
  if projectile!=null:
   await actor.pose("throw_windup",.012).finished
   assert(projectile.visible and grip.throw_raise==1.0 and not grip.javelin_spent)
 actor.rotation.y=0
 await actor.pose("idle",.012).finished

func check_arden_cut(actor,rig: Skeleton3D):
 var feet=[rig.find_bone("foot_l"),rig.find_bone("foot_r")]
 var arms=["upperarm_l","lowerarm_l","upperarm_r","lowerarm_r","hand_r"].map(func(bone):return rig.find_bone(bone))
 var pelvis=rig.find_bone("pelvis")
 assert(actor.poses.windup.clip==ArdenMotion.CLIP and not actor.model.get_meta("passing_cut"))
 assert(actor.poses.critical_windup.clip==ArdenMotion.CRITICAL)
 assert(actor.poses.critical_windup.duration>actor.poses.windup.duration)
 assert(actor.poses.windup.to==actor.poses.strike.from and actor.poses.strike.to==actor.poses.recover.from)
 for clip_name in [ArdenMotion.CLIP,ArdenMotion.CRITICAL]:
  var clip=actor.player.get_animation(clip_name)
  actor.player.stop();actor.player.play(clip_name)
  actor.player.seek(0.0,true,true);actor.player.pause();actor.refresh_skeleton()
  var stance=feet.map(func(bone):return rig.get_bone_global_pose(bone).origin)
  var ready=rig.get_bone_global_pose(pelvis).origin
  var previous=[]
  for step in range(ceili(clip.length*100)+1):
   actor.player.seek(minf(step*.01,clip.length),true,true);actor.refresh_skeleton()
   for foot in feet.size():assert(rig.get_bone_global_pose(feet[foot]).origin.distance_to(stance[foot])<.002)
   var floor_margin=.45 if clip_name==ArdenMotion.CLIP else .25
   for point in actor.weapon_trail_points():assert(point.y>actor.global_position.y+floor_margin)
   var next=arms.map(func(bone):return rig.get_bone_pose_rotation(bone))
   if not previous.is_empty():
    var max_step=.31 if clip_name==ArdenMotion.CLIP else .41
    for index in next.size():assert(previous[index].angle_to(next[index])<max_step)
   previous=next
  for time in [ArdenMotion.SET,ArdenMotion.REGUARD]:
   actor.player.seek(time,true,true);actor.refresh_skeleton()
   var edge=actor.weapon_trail_points()
   var blade=edge[0].direction_to(edge[1])
   if time==ArdenMotion.SET and clip_name==ArdenMotion.CRITICAL:
    var grip=actor.to_local(edge[0])
    var guard=grip.direction_to(actor.to_local(edge[1]))
    assert(guard.y>.43 and guard.z>.32 and grip.x>.30 and grip.y>1.60)
    assert(rig.get_bone_global_pose(pelvis).origin.y<ready.y-.10)
   else:
    assert(blade.y>.85 and rig.get_bone_global_pose(pelvis).origin.y<ready.y-.03)
 var hit=actor.poses.braced_hit
 var reset=actor.poses.hit_recover
 assert(hit.clip==ArdenMotion.RECOIL and reset.clip==hit.clip and hit.to==reset.from)
 actor.player.stop();actor.player.play(hit.clip,0.0)
 actor.player.seek(0.0,true,true);actor.player.pause();actor.refresh_skeleton()
 var ready_hips=rig.get_bone_global_pose(pelvis).origin
 var planted=feet.map(func(bone):return rig.get_bone_global_pose(bone).origin)
 for step in range(ceili(reset.to*100)+1):
  actor.player.seek(minf(step*.01,reset.to),true,true);actor.refresh_skeleton()
  for index in feet.size():assert(rig.get_bone_global_pose(feet[index]).origin.distance_to(planted[index])<.003)
  for point in actor.weapon_trail_points():assert(point.y>actor.global_position.y+.60)
 actor.player.seek(hit.to,true,true);actor.refresh_skeleton()
 var brace=rig.get_bone_global_pose(pelvis).origin-ready_hips
 var blade=actor.weapon_trail_points()
 var diagonal=actor.to_local(blade[0]).direction_to(actor.to_local(blade[1]))
 assert(brace.y<-.09 and brace.z<-.09 and diagonal.x<-.60 and diagonal.y>.60)
 actor.player.seek(reset.to,true,true);actor.refresh_skeleton()
 assert(rig.get_bone_global_pose(pelvis).origin.distance_to(ready_hips)<.002)
 for direction in [-1,1]:
  actor.rotation.y=-direction*PI*.5;actor.force_update_transform()
  for critical in [false,true]:
   var point=actor.global_position+Vector3(direction*1.42,1.68 if critical else 1.05,.04)
   actor.aim_at(point)
   await actor.pose("critical_windup" if critical else "windup",.008).finished
   await actor.pose("strike",.008).finished
   var edge=actor.weapon_trail_points()
   var expected=ArdenMotion.CRITICAL if critical else ArdenMotion.CLIP
   assert(actor.player.assigned_animation==expected)
   assert(Geometry3D.get_closest_point_to_segment(point,edge[0],edge[1]).distance_to(point)<.006)
   await actor.pose("recover",.008).finished
   assert(actor.player.assigned_animation==expected)
  actor.clear_aim()
 actor.rotation.y=0
 await check_arden_stagger(actor,rig)

func check_arden_stagger(actor,rig: Skeleton3D):
 var feet=[rig.find_bone("foot_l"),rig.find_bone("foot_r")]
 var pelvis=rig.find_bone("pelvis")
 await actor.pose("idle",.008).finished
 actor.player.seek(actor.poses.idle.from,true,true);actor.refresh_skeleton()
 var ready=actor.weapon_trail_points()
 var hit=actor.poses.critical_stagger
 var recovery=actor.poses.critical_hit_recover
 assert(hit.clip==ArdenMotion.STAGGER and recovery.clip==hit.clip and hit.to==recovery.from)
 await actor.pose("critical_stagger",.008).finished
 actor.player.play(hit.clip,0.0)
 actor.player.seek(0.0,true,true);actor.player.pause();actor.refresh_skeleton()
 var planted=feet.map(func(bone):return rig.get_bone_global_pose(bone).origin)
 var hips=rig.get_bone_global_pose(pelvis).origin
 for step in range(ceili(recovery.to*100)+1):
  var time=minf(step*.01,recovery.to)
  actor.player.seek(time,true,true);actor.refresh_skeleton()
  assert(rig.get_bone_global_pose(feet[0]).origin.distance_to(planted[0])<.006)
  var moving=rig.get_bone_global_pose(feet[1]).origin-planted[1]
  assert(moving.distance_to(ArdenMotion.recovery_step(time))<.013)
  for point in actor.weapon_trail_points():assert(point.y>actor.global_position.y+.24)
 actor.player.seek(hit.to,true,true);actor.refresh_skeleton()
 assert(rig.get_bone_global_pose(pelvis).origin.y<hips.y-.18)
 actor.player.seek(recovery.to,true,true);actor.refresh_skeleton()
 assert(rig.get_bone_global_pose(pelvis).origin.distance_to(hips)<.003)
 var settled=actor.weapon_trail_points()
 for index in ready.size():
  assert(settled[index].distance_to(ready[index])<.025,"Arden's grip moved %.3f m between idle and recovery."%settled[index].distance_to(ready[index]))
 actor.player.stop()

func check_fall(actor,id: String):
 for listener in actor.pose_listeners:listener.combat_pose("down")
 actor.model.get_node("Identity").hair_motion.update(0,"down",2)
 var surfaces=Vertices.prepare(actor,func(material):
  if material is not ShaderMaterial:return true
  var shader=material.shader.resource_path
  if shader.ends_with("cape_floor.gdshader"):return false
  return not (shader.ends_with("character.gdshader") and material.get_shader_parameter("cloth_floor_enabled")))
 var mapping=actor.poses.down
 actor.player.stop()
 actor.player.play(mapping.clip,0.0)
 for fraction in [0.0,.27,.33,.39,.46,.52,.58,.65,.75,.87,1.0]:
  actor.player.seek(lerpf(mapping.from,mapping.to,fraction),true,true)
  actor.player.pause()
  actor.refresh_skeleton()
  var floor=Vertices.minimum(actor,surfaces)-actor.global_position.y
  assert(floor>.01,id+" keeps the rebuilt outfit above the floor throughout the fall")
  if id=="sera" and fraction==1.0:
   assert(floor<.035,"Sera rests on the ground before the seal opens, clearance %f m"%floor)
