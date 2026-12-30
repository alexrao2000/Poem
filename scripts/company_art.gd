extends Node
## Fit the portrait art above the existing class kit and animation skeleton.
## Imported mesh and image data are shared, but expressions and inverses are
## private to the fighter. The editor’s source-rig studies can use the old art.

const Commanders=preload("res://scripts/commanders.gd")
const Face=preload("res://assets/models/lyra/face.gdshader")
const SkinShade=preload("res://assets/models/company/skin.gdshader")
const SurfaceShade=preload("res://assets/shaders/company-surface.gdshader")
const Cut=preload("res://assets/models/lyra/sword_motion.gd")
const CapeFloor=preload("res://assets/models/lyra/cape_floor.gd")
const Motion=preload("res://scripts/company_motion.gd")
const StaffMotion=preload("res://scripts/charter_staff_motion.gd")
const SpellAnticipation=preload("res://scripts/spell_anticipation.gd")
const RiderLance=preload("res://scripts/authored_rider_lance.gd")
const Axe=preload("res://scripts/authored_axe.gd")
const Bow=preload("res://scripts/authored_bow.gd")
const FighterRecovery=preload("res://scripts/fighter_recovery.gd")
const SableMotion=preload("res://scripts/sable_knight_motion.gd")
const TemMotion=preload("res://scripts/tem_bow_motion.gd")
const JoryMotion=preload("res://scripts/jory_rider_motion.gd")
const ArdenMotion=preload("res://scripts/arden_sword_motion.gd")
const DuelistEvasion=preload("res://scripts/duelist_evasion.gd")
const FallFit=preload("res://scripts/authored_fall_fit.gd")
const COMPANY_DIR="res://assets/models/company/"
const CAPACITY=20
const PERSONAL_TREATMENT_STAVES=["field_staff","mend_staff","beacon_staff","vigil_staff"]
const CLOTH=["Cloth","Trim","Pants","Linen","LinenSeam","ScarfStripe","SashSeam","SurveySeam","Quilt","Mantle","MantleFold","Hood","Mask","Indigo wool","CoatFacing","WarmPiping","CollarFacing","WrapWool","WrapHem"]
const LEATHER=["Leather","Boot","Oxblood leather","Dark leather","EtchedLeatherMask","SwordLeather","BowguardLeather","BowguardEdge"]
const STEEL=["Steel","Faceplate","Blued steel"]
const HAIR=["Hair","SilverHair","Auburn","CopperHair","CorsairBeard"]
const BASE_OUTFITS={
 "cassian":["Vanguard","CassianFieldCoat"],
 "rhea":["Vanguard","RheaOfficerJacket"],
 "bram":["Rider","BramRidingClothes"],
 "una":["Rider","UnaEmbassyCoat"],
 "elian":["Rider","ElianOfficerArmor"],
 "sera":["Ranger","SeraRoadClothes"],
 "ari":["Ranger","AriFalconerClothes"],
 "faye":["Ranger","FayeWoodlandClothes"],
 "tovin":["Ranger","TovinSurveyClothes"],
 "oren":["Knight","OrenBridgeArmor"],
 "rook":["Knight","RookAbbeyArmor"],
 "petra":["Knight","PetraAqueductArmor"],
 "ivo":["Warden","IvoInfirmaryClothes"],
 "galen":["Warden","GalenGardenClothes"],
 "mara":["Corsair","MaraRiverCoat"],
 "dax":["Corsair","DaxQuayClothes"],
 "hale":["Corsair","HaleFurnaceClothes"],
 "tarin":["Arcanist","TarinObservatoryCoat"],
 "vela":["Arcanist","VelaLightkeeperClothes"],
 "noor":["Arcanist","NoorObservatoryRobes"],
 "nell":["Duelist","NellCourierCoat"],
 "yuna":["Duelist","YunaPalaceJacket"],
 "silas":["Duelist","SilasWatchCoat"],
 "esme":["Warden","EsmeAbbeyClothes"],
 "maelin":["Warden","MaelinHospiceClothes"],
}
const AIM_FOCUS={"Vanguard":.47,"Duelist":.58,"Knight":.40,"Corsair":.52,"Ranger":.66,"Arcanist":.38,"Warden":.28,"Rider":.51}

static var looks: Dictionary={}
static var cache: Dictionary={}
static var finishes: Dictionary={}
var identity
var face: ShaderMaterial
var closed=false
var passing_cut=false
var sword_preparation=Cut.Preparation.STANDARD
var slip_guard=false
var staff_motion_id=""
var ranger_recovery=false
var bow_preparation=""
var field_treatment_id=""
var field_cast_gestures={}
var cast_preparation=""
var equipped_staff_clip=""
var sable_motion=false
var tem_motion=false
var tem_pinning=false
var jory_motion=false
var mounted_preparation=""
var axe_preparation=""
var arden_motion=false
var duelist_evasion=""
var foot_lance_preparation=""
var rook_recoil=false
var silas_finish=false
var arden_uses_estoc=false
var arden_uses_lamplight=false
var critical=false
var rig: Skeleton3D
var motion: SkeletonModifier3D
var fall_key: String
var aim_focus=.47
var expression=0.0
var expression_target=0.0

static func key_for(unit: Dictionary) -> String:
 if unit.get("team","")=="player":return str(unit.get("company_identity",unit.get("id","")))
 var appearance=Commanders.model_profile(unit)
 return appearance.id if not appearance.is_empty() else "imperial_"+str(unit.get("job","")).to_lower()

static func read_parts(id: String) -> Array:
 if cache.has(id):
  var cached=cache[id];cache.erase(id);cache[id]=cached
  return cached
 if looks.is_empty():looks=JSON.parse_string(FileAccess.get_file_as_string(COMPANY_DIR+"looks.json"))
 if not looks.has(id):return []
 var path="res://assets/models/lyra/lyra.glb" if id=="lyra" else COMPANY_DIR+id+".glb"
 var packed=load(path) as PackedScene
 if packed==null:return []
 var model=packed.instantiate()
 var parts=[]
 for mesh in model.find_children("*","MeshInstance3D",true,false):
  if mesh.mesh==null or mesh.skin==null:continue
  var source_rig=mesh.get_node_or_null(mesh.skeleton) as Skeleton3D
  if source_rig==null:continue
  var joints=PackedStringArray()
  for index in mesh.skin.get_bind_count():
   var name_value=mesh.skin.get_bind_name(index)
   if name_value.is_empty():name_value=source_rig.get_bone_name(mesh.skin.get_bind_bone(index))
   joints.append(name_value)
  var texture_slot=-1
  var skin_slots=[]
  var costume={}
  for index in mesh.mesh.get_surface_count():
   var material=mesh.mesh.surface_get_material(index) as StandardMaterial3D
   if material==null:continue
   if material.resource_name in ["CompanyFace","LyraFace"]:texture_slot=index
   if material.resource_name.get_slice(".",0)=="Skin":skin_slots.append(index)
   var finish=costume_finish(material)
   if finish!=null:costume[index]=finish
  parts.append({"name":str(mesh.name),"mesh":mesh.mesh,"joints":joints,"face_slot":texture_slot,"skin_slots":skin_slots,"costume":costume})
 model.free()
 if cache.size()>=CAPACITY:cache.erase(cache.keys()[0])
 cache[id]=parts
 return parts

static func costume_finish(source: StandardMaterial3D) -> ShaderMaterial:
 var name_value=source.resource_name.get_slice(".",0)
 var finish=[CLOTH,LEATHER,STEEL,HAIR].find_custom(func(group):return name_value in group)
 if finish<0:return null
 var key=Vector3(finish,source.roughness,source.metallic)
 if not finishes.has(key):
  var material=ShaderMaterial.new();material.shader=SurfaceShade
  material.resource_name=["Woven cloth","Worked leather","Forged steel","Brushed hair"][finish]
  material.set_shader_parameter("finish",finish)
  var roughness=source.roughness
  if finish==1:roughness=minf(roughness,.77)
  elif finish==3:roughness=minf(roughness,.69)
  material.set_shader_parameter("surface_roughness",roughness)
  material.set_shader_parameter("surface_metallic",source.metallic)
  finishes[key]=material
 return finishes[key]

func configure(model: Node3D,unit: Dictionary) -> bool:
 var id=key_for(unit)
 identity=model.get_node_or_null("Identity")
 rig=model.get_node_or_null("Rig/Armature/Skeleton3D") as Skeleton3D
 if identity==null or rig==null:return false
 if identity.get("head")==null:return false
 var use_lyra=id=="lyra" and not unit.has("class_transfer") and str(unit.get("promotion","")).is_empty()
 # Only Lyra's full bespoke outfit replaces the base kit. Her alternate
 # promotions use the existing fitted costumes and the calibrated head.
 if id=="lyra" and not use_lyra:id="lyra_promotion"
 var parts=read_parts(id)
 if parts.is_empty():return false
 var alternate: Array=BASE_OUTFITS.get(id,[])
 var alternate_name: String=alternate[1] if not alternate.is_empty() else ""
 var use_alternate=not alternate.is_empty() and unit.job==alternate[0] and str(unit.get("promotion","")).is_empty() and parts.any(func(part):return part.name==alternate_name)
 var ready=[]
 for part in parts:
  if part.name==alternate_name and not use_alternate:continue
  if part.name=="CompanyCostume" and use_alternate:continue
  var skin=Skin.new()
  for joint in part.joints:
   var bone=rig.find_bone(joint)
   if bone<0:return false
   skin.add_named_bind(joint,rig.get_bone_global_rest(bone).affine_inverse())
  ready.append({"part":part,"skin":skin})
 for child in rig.get_children():
  if child is MeshInstance3D and (str(child.name).contains("_Peasant_") or child.name=="PortraitNeck"):child.hide()
 identity.head.hide()
 if use_lyra or use_alternate or id=="compositor":
  var fittings=rig.get_node_or_null("PortraitCostume")
  if fittings!=null:fittings.hide()
 if use_lyra:
  identity.cloak.anchor.hide()
  if is_instance_valid(identity.mantle):identity.mantle.anchor.hide()
 if id in ["olt","loose_leaf_keeper","compositor"]:
  identity.cloak.anchor.hide()
  if is_instance_valid(identity.mantle):identity.mantle.anchor.hide()
 if id=="compositor" and is_instance_valid(identity.robe):
  for piece in identity.robe.pieces:piece.hide()
 if use_alternate:
  if id=="galen" and is_instance_valid(identity.robe):identity.robe.use_garden_finish()
  if id not in ["cassian","rhea","oren","rook","petra","galen","nell","silas","vela","noor","una","elian"]:identity.cloak.anchor.hide()
  if is_instance_valid(identity.mantle):identity.mantle.anchor.hide()
  var clasp=rig.get_node_or_null("RangerClasp")
  if clasp!=null:clasp.hide()
  var stole=rig.get_node_or_null("WardenStoleAnchor")
  if stole!=null:stole.hide()
  if id in ["bram","una","elian"] and is_instance_valid(identity.armor):
   for plate in identity.armor.anchors:plate.hide()
  if id in ["oren","rook","petra"] and is_instance_valid(identity.armor):
   for plate in identity.armor.anchors:
    if plate.name=="KnightCuirass" or str(plate.name).begins_with("KnightShoulder"):plate.hide()
 if id in ["dame_vey","edrin","pell","brann","renn","kest","mal","flint","regent_guard","imperial_vanguard","imperial_rider"]:
  var cuirass=rig.get_node_or_null("KnightCuirass")
  if cuirass!=null:cuirass.hide()
 if id in ["dame_vey","mal"]:rig.get_node("KnightFauld").hide()
 if id=="recruit_jory" and unit.job=="Rider" and str(unit.get("promotion","")).is_empty() and is_instance_valid(identity.armor):
  for plate in identity.armor.anchors:plate.hide()
 if id=="recruit_sable" and unit.job=="Knight" and str(unit.get("promotion","")).is_empty() and is_instance_valid(identity.armor):
  for plate in identity.armor.anchors:
   if plate.name!="KnightShield":plate.hide()
 if id=="recruit_sable" and unit.job=="Knight":
  var promoted_rim=rig.get_node_or_null("KnightShield/Plate/PromotionShieldRim")
  var rim=promoted_rim if promoted_rim!=null else rig.get_node_or_null("KnightShield/Plate/ShieldTrim")
  if rim!=null:
   rim.mesh=preload("res://scripts/knight_shield.gd").heron_trim(promoted_rim!=null)
   var gilding=rim.material_override.duplicate() as ShaderMaterial
   gilding.set_shader_parameter("tint",Color("dec68b"))
   gilding.set_shader_parameter("paint_average",Vector3(.55,.49,.38))
   gilding.set_shader_parameter("fabric_detail",.10)
   gilding.set_shader_parameter("metal",.20)
   rim.material_override=gilding
 if id in ["recruit_meret","recruit_linnet"] and unit.job=="Warden" and str(unit.get("promotion","")).is_empty():
  identity.cloak.anchor.hide()
 if ((id=="recruit_tem" and unit.job=="Ranger") or (id=="recruit_arden" and unit.job=="Vanguard")) and str(unit.get("promotion","")).is_empty():
  identity.cloak.anchor.hide()
  if is_instance_valid(identity.mantle):identity.mantle.anchor.hide()
 var skin_shade=ShaderMaterial.new()
 skin_shade.shader=SkinShade
 skin_shade.set_shader_parameter("skin_tint",Color(looks[id].skin))
 for entry in ready:
  var part=entry.part
  var mesh=MeshInstance3D.new();mesh.name="CompanyCostume" if part.name==alternate_name else part.name
  mesh.mesh=part.mesh;mesh.skin=entry.skin;mesh.skeleton=NodePath("..")
  mesh.extra_cull_margin=.42
  for slot in part.costume:mesh.set_surface_override_material(slot,part.costume[slot])
  if part.face_slot>=0:
   var original=part.mesh.surface_get_material(part.face_slot)
   face=ShaderMaterial.new();face.shader=Face
   face.set_shader_parameter("face_map",original.albedo_texture)
   if use_lyra:face.set_shader_parameter("eye_row",.486)
   else:face.set_shader_parameter("skin_tint",Color(looks[id].skin))
   mesh.set_surface_override_material(part.face_slot,face)
  if not use_lyra:
   for slot in part.skin_slots:mesh.set_surface_override_material(slot,skin_shade)
  rig.add_child(mesh)
  if use_lyra:
   var cape=CapeFloor.new()
   add_child(cape)
   cape.configure(model,mesh)
 model.set_meta("company_art",id)
 var sword=unit.get("team","")=="player" and unit.get("weapon","")=="sword"
 var cut=sword and unit.get("item","")!="estoc"
 arden_motion=sword and id=="recruit_arden" and unit.get("job","")=="Vanguard"
 arden_uses_estoc=arden_motion and not cut
 arden_uses_lamplight=arden_motion and unit.get("item","")=="lamplight_blade"
 passing_cut=cut and not arden_motion
 slip_guard=passing_cut and id in ["lyra","lyra_promotion"]
 if sword and unit.get("job","")=="Duelist" and DuelistEvasion.STYLES.has(id):duelist_evasion=id
 if passing_cut and duelist_evasion=="yuna":sword_preparation=Cut.Preparation.CROSS_STEP
 if passing_cut and id=="rhea" and unit.get("job","")=="Vanguard":sword_preparation=Cut.Preparation.HIGH_GUARD
 if passing_cut and id=="cassian" and unit.get("job","")=="Vanguard":sword_preparation=Cut.Preparation.CLOSE_GUARD
 if passing_cut and id=="nell" and unit.get("job","")=="Duelist":sword_preparation=Cut.Preparation.LOW_FEINT
 ranger_recovery=id=="sera" and unit.get("weapon","")=="bow"
 bow_preparation=id if Bow.PREPARATIONS.has(id) and unit.get("job","")=="Ranger" and unit.get("weapon","")=="bow" else ""
 field_treatment_id=id if StaffMotion.FIELD_TREATMENTS.has(id) and unit.get("weapon","")=="staff" and unit.get("item","") in PERSONAL_TREATMENT_STAVES else ""
 if not field_treatment_id.is_empty():
  var treatment=StaffMotion.FIELD_TREATMENTS[field_treatment_id]
  field_cast_gestures[treatment.clip]=treatment.gesture
 if id=="ivo" and unit.get("weapon","")=="staff":
  field_cast_gestures[StaffMotion.REVIVAL]=StaffMotion.REVIVALS[id]
  if StaffMotion.EQUIPPED_CASTS.get(unit.get("item",""))==StaffMotion.RIVET:
   field_cast_gestures[StaffMotion.RIVET]=StaffMotion.EQUIPPED_GESTURES[StaffMotion.RIVET][id]
 cast_preparation=id if SpellAnticipation.PREPARATIONS.has(id) and unit.get("job","")=="Arcanist" and unit.get("weapon","")=="magic" else ""
 if unit.get("weapon","")=="staff" and StaffMotion.GESTURES.has(id):
  staff_motion_id=id
  equipped_staff_clip=StaffMotion.EQUIPPED_CASTS.get(unit.get("item",""),"")
 sable_motion=id=="recruit_sable" and unit.get("job","")=="Knight" and unit.get("weapon","")=="lance"
 if unit.get("weapon","")=="lance":
  if id in ["oren","petra"] and unit.get("job","")=="Knight":foot_lance_preparation=id
  if id=="recruit_jory" and unit.get("job","")=="Rider" and unit.get("dismounted",false):foot_lance_preparation=id
  if unit.get("promotion")=="standard_bearer" and unit.get("secondary_weapon")=="lance":foot_lance_preparation="standard_bearer"
 rook_recoil=id=="rook" and unit.get("job","")=="Knight" and unit.get("weapon","")=="lance"
 silas_finish=sword and id=="silas" and unit.get("job","")=="Duelist"
 tem_motion=id=="recruit_tem" and unit.get("job","")=="Ranger" and unit.get("weapon","")=="bow"
 tem_pinning=tem_motion and unit.get("item","")=="longbow"
 jory_motion=id=="recruit_jory" and unit.get("weapon","")=="lance" and model.has_node("Mount")
 mounted_preparation=id if RiderLance.PREPARATIONS.has(id) and unit.get("weapon","")=="lance" and model.has_node("Mount") else ""
 axe_preparation=id if Axe.PREPARATIONS.has(id) and unit.get("job","")=="Corsair" and unit.get("weapon","")=="axe" else ""
 model.set_meta("passing_cut",passing_cut)
 motion=Motion.new();motion.name="CompanyMotion"
 var first_modifier=rig.get_children().find_custom(func(child):return child is SkeletonModifier3D)
 rig.add_child(motion)
 if first_modifier>=0:rig.move_child(motion,first_modifier)
 motion.configure(rig,unit,"lyra" if id=="lyra_promotion" else id)
 if slip_guard:motion.authored_clips.append(Cut.SLIP_CLIP)
 if not duelist_evasion.is_empty():motion.authored_clips.append(DuelistEvasion.STYLES[duelist_evasion].clip)
 motion.authored_clips.append_array(field_cast_gestures.keys())
 if not staff_motion_id.is_empty():
  motion.authored_clips=[StaffMotion.CLIP,StaffMotion.BINDING,StaffMotion.REVIVAL,StaffMotion.WARD,StaffMotion.RECOIL,StaffMotion.CRITICAL_RECOIL,StaffMotion.EVADE,FighterRecovery.CLIP]
  if not equipped_staff_clip.is_empty():motion.authored_clips.append(equipped_staff_clip)
 if ranger_recovery:motion.authored_clips.append(FighterRecovery.RANGER_CLIP)
 if sable_motion:motion.authored_clips=[SableMotion.GUARD,SableMotion.RECOIL,SableMotion.CRITICAL_RECOIL,SableMotion.EVADE,SableMotion.THRUST,SableMotion.THROW,SableMotion.CRITICAL_THROW,SableMotion.CRITICAL,SableMotion.FINISH,FighterRecovery.SABLE_CLIP]
 if tem_motion:
  var bow=rig.get_node("WeaponHand/Bow")
  bow.sight_offset=TemMotion.SIGHT_OFFSET
  bow.sight_elbow_turn=TemMotion.SIGHT_ELBOW_TURN
  bow.fit_quiver(rig)
  motion.authored_clips=[TemMotion.CLIP,TemMotion.CRITICAL,TemMotion.EVADE,TemMotion.RECOIL,TemMotion.STAGGER,TemMotion.FINISH,TemMotion.NOCK,FighterRecovery.TEM_CLIP]
  if tem_pinning:motion.authored_clips.append(TemMotion.PINNING)
 if jory_motion:motion.authored_clips=[JoryMotion.APPROACH,JoryMotion.CHARGE_APPROACH,JoryMotion.THRUST,JoryMotion.CHARGE,JoryMotion.THROW,JoryMotion.CRITICAL_THROW,JoryMotion.CRITICAL,JoryMotion.EVADE,JoryMotion.RECOIL,JoryMotion.STAGGER,JoryMotion.FINISH,FighterRecovery.JORY_CLIP]
 if arden_motion:
  motion.authored_clips=[ArdenMotion.FINISH,ArdenMotion.STAGGER,FighterRecovery.ARDEN_CLIP]
  if arden_uses_estoc:motion.authored_clips.append_array([ArdenMotion.ESTOC,ArdenMotion.ESTOC_CRITICAL])
  else:motion.authored_clips.append_array([ArdenMotion.CLIP,ArdenMotion.CRITICAL,ArdenMotion.RECOIL,ArdenMotion.EVADE])
  if arden_uses_lamplight:motion.authored_clips.append(ArdenMotion.LAMPLIGHT)
 fall_key=fall_curve_key(str(unit.id) if unit.has("class_transfer") else id,str(unit.get("promotion","")),unit.get("dismounted",false))
 # The three fitted Tem outfits have the same measured quiver support.
 if tem_motion and not FallFit.curves.has(fall_key):fall_key=fall_curve_key(id,"")
 aim_focus=AIM_FOCUS.get(unit.job,.47)
 process_priority=1
 return true

func configure_animations(player: AnimationPlayer) -> String:
 motion.player=player
 var floor_error=FallFit.apply(player,fall_key)
 if not floor_error.is_empty():return floor_error
 if not staff_motion_id.is_empty():return StaffMotion.configure(player,rig,staff_motion_id,equipped_staff_clip)
 if not field_cast_gestures.is_empty():return StaffMotion.configure_field_casts(player,rig,field_cast_gestures)
 if sable_motion:return SableMotion.configure(player,rig,uses_javelin())
 if tem_motion:return TemMotion.configure(player,rig,tem_pinning)
 if jory_motion:return JoryMotion.configure(player,rig,uses_javelin())
 if arden_motion:return ArdenMotion.configure(player,rig,arden_uses_estoc,arden_uses_lamplight)
 if passing_cut:
  var sword_error=Cut.configure(player,rig,sword_preparation)
  if not sword_error.is_empty():return sword_error
  if slip_guard:
   sword_error=Cut.configure(player,rig,Cut.Preparation.SLIP_GUARD)
   if not sword_error.is_empty():return sword_error
 return DuelistEvasion.install(player,rig,duelist_evasion) if not duelist_evasion.is_empty() else ""

func configure_recovery(player: AnimationPlayer,poses: Dictionary) -> String:
 if sable_motion:return FighterRecovery.install(player,rig,"recruit_sable",poses)
 if tem_motion:return FighterRecovery.install(player,rig,"recruit_tem",poses)
 if arden_motion:return FighterRecovery.install(player,rig,"recruit_arden",poses)
 if jory_motion:return FighterRecovery.install_mounted(player,rig,poses)
 if silas_finish:
  var finish=rig.get_node("SwordFinish")
  motion.authored_clips.append(finish.SILAS_FINISH)
  return finish.install_silas_finish(player,poses)
 if not foot_lance_preparation.is_empty():
  var lance=rig.get_node("WeaponHand/Grip")
  var error=lance.install_guard(player,poses,foot_lance_preparation)
  if error.is_empty():
   motion.authored_clips.append(poses.windup.clip)
   if foot_lance_preparation=="recruit_jory":
    motion.authored_clips.append_array([lance.JORY_FOOT_RECOIL,lance.JORY_FOOT_STAGGER,FighterRecovery.JORY_FOOT_CLIP])
    return FighterRecovery.install(player,rig,foot_lance_preparation,poses)
  return error
 if rook_recoil:
  var lance=rig.get_node("WeaponHand/Grip")
  var error=lance.install_rook_recoil(player,poses)
  if error.is_empty():motion.authored_clips.append_array([lance.ROOK_BRACE,lance.ROOK_RECOIL,lance.ROOK_CATCH])
  return error
 if motion.noor_casting:
  poses.windup.duration=.44
  poses.critical_windup.duration=.52
 if not cast_preparation.is_empty():return SpellAnticipation.install_preparation(player,rig,poses.windup,cast_preparation)
 if ranger_recovery:
  var error=FighterRecovery.install(player,rig,"sera",poses)
  if not error.is_empty():return error
  var bow=rig.get_node("WeaponHand/Bow")
  error=bow.install_sera_recoil(player,rig,poses)
  if not error.is_empty():return error
  motion.authored_clips.append_array([bow.SERA_RECOIL,bow.SERA_STAGGER])
 if not bow_preparation.is_empty():return rig.get_node("WeaponHand/Bow").install_preparation(player,poses,bow_preparation)
 if not mounted_preparation.is_empty():
  var lance=rig.get_node("WeaponHand/Grip")
  var error=lance.install_mounted_preparation(player,poses,mounted_preparation)
  if not error.is_empty() or mounted_preparation!="elian":return error
  error=lance.install_elian_recoil(player,poses)
  if error.is_empty():motion.authored_clips.append_array([lance.ELIAN_RECOIL,lance.ELIAN_STAGGER])
  return error
 if not axe_preparation.is_empty():
  var axe=rig.get_node("WeaponHand/Grip")
  var error=axe.install_preparation(player,poses.windup,axe_preparation)
  if not error.is_empty():return error
  if axe_preparation=="mara":
   var recoil=preload("res://scripts/mara_axe_recoil.gd")
   error=recoil.install(player,rig,poses)
   if not error.is_empty():return error
   motion.authored_clips.append_array(recoil.CLIPS)
  if axe.equipped=="casting_axe":return ""
  var finish=axe.finish_arm
  if not finish.PERSONAL_FINISHES.has(axe_preparation):return ""
  error=finish.install_personal_finish(player,poses,axe_preparation)
  if error.is_empty():motion.authored_clips.append(poses.victory_flourish.clip)
  return error
 return FighterRecovery.install(player,rig,staff_motion_id,poses) if not staff_motion_id.is_empty() else ""

static func fall_curve_key(id: String,promotion: String,dismounted=false) -> String:
 return "company:"+("foot:" if dismounted else "")+id+(":"+promotion if not promotion.is_empty() else "")

func begin_motion(key: String,section: Dictionary,reversing: bool):
 motion.enter(key,section,reversing)

func uses_javelin() -> bool:
 return rig.get_node("WeaponHand/Grip").equipped=="javelin"

func pose_overrides() -> Dictionary:
 if not staff_motion_id.is_empty():return StaffMotion.poses()
 if not field_treatment_id.is_empty():return StaffMotion.field_treatment_poses(field_treatment_id)
 if sable_motion:return SableMotion.poses(uses_javelin())
 if tem_motion:return TemMotion.poses(tem_pinning)
 if jory_motion:return JoryMotion.poses(uses_javelin())
 if arden_motion:
  var sword_poses=ArdenMotion.poses(arden_uses_estoc)
  if arden_uses_lamplight:sword_poses.merge(ArdenMotion.lamplight_poses())
  return sword_poses
 var evasion=DuelistEvasion.poses(duelist_evasion) if not duelist_evasion.is_empty() else {}
 if not passing_cut:return evasion
 var poses=Cut.poses()
 poses.merge(evasion)
 if slip_guard:poses.merge(Cut.slip_poses())
 if sword_preparation==Cut.Preparation.CROSS_STEP:poses.windup.duration=.43
 if sword_preparation==Cut.Preparation.HIGH_GUARD:poses.windup.duration=.42
 if sword_preparation==Cut.Preparation.CLOSE_GUARD:poses.windup.duration=.46
 if sword_preparation==Cut.Preparation.LOW_FEINT:poses.windup.duration=.38
 poses.critical_recover={"clip":"Sword_Attack","from":.433,"to":1.5333333}
 return poses

func combat_pose(key: String):
 if key=="critical_windup":critical=true
 elif key not in ["strike","recover"]:critical=false
 match key:
  "critical_windup","critical_throw_windup","critical_edge_windup","critical_strike","critical_throw","critical_edge_release","critical_hit","critical_stagger":expression_target=1.0
  "windup","throw_windup","edge_windup":expression_target=aim_focus
  "strike","throw","edge_release":expression_target=maxf(aim_focus,expression_target)
  "cast_windup","cast":expression_target=.30
  "hit":expression_target=.78
  "critical_hit_recover":expression_target=.61
  "guard","evade":expression_target=.58
  _ :expression_target=0.0

func animation_pose(key: String) -> String:
 if (arden_motion or jory_motion) and critical and key=="strike":return "critical_strike"
 return "critical_recover" if critical and key=="recover" else key

func materials_remapped(copies: Dictionary):
 if face!=null:face=copies.get(face,face)

func _process(delta):
 if face==null or not is_instance_valid(identity) or not identity.is_visible_in_tree():return
 if not is_equal_approx(expression,expression_target):
  expression=move_toward(expression,expression_target,delta*7.5)
  face.set_shader_parameter("battle_focus",expression)
 var next: bool=identity.blink.closed
 if next==closed:return
 closed=next;face.set_shader_parameter("eyes_closed",closed)
