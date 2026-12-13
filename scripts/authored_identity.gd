extends Node3D
# Original recruit or commander identity layered over the licensed body. Source resources and
# the campaign record stay untouched; all expression/material state is private.
const DYED=preload("res://assets/shaders/authored-cloth.gdshader")
const FaceBlink=preload("res://scripts/face_blink.gd")
const OpeningCostumes=preload("res://scripts/opening_costumes.gd")
const OPENING_HEADS={
 "lyra":[Vector3(.95,1.035,1.015),Vector2(.94,.88)],
 "oren":[Vector3(.96,1.055,1.025),Vector2(.91,.75)],
 "sera":[Vector3(.95,1.015,1.0),Vector2(.96,.92)],
 "ivo":[Vector3(.92,1.035,1.015),Vector2(.92,.84)]
}
@export var cloak_cut="forked"
@export var robe_enabled=false
@export var mantle_enabled=false
@export var armor_enabled=false
@export var light_armor=false
@export var enemy_job=""
var armor: Node
@export_range(.75,1.5) var mantle_depth=1.0
var mantle: Node
var robe: Node
var identity=""
var blink=FaceBlink.new()
var current_pose="idle"
var hair_motion=preload("res://scripts/hair_motion.gd").new()
var elapsed=0.0
var source_meshes=[]
var painted_materials=[]
var head: Node3D
var gaze: Node
var cloak: Node
var outline: Node
var promotion: Node
var promotion_unit={}
var sword_quiver=false
static var reference_cache={}

func configure_unit_identity(unit: Dictionary) -> String:
 if not identity.is_empty():return "Identity is already configured"
 var looks=preload("res://scripts/commanders.gd")
 var commander=looks.assigned_appearance(unit)
 if commander.is_empty():commander=looks.profile(unit)
 if not commander.is_empty() and commander.job!=enemy_job:return "Commander appearance needs its matching enemy class"
 if not str(unit.get("promotion","")).is_empty():
  var supported={"Vanguard":["standard_bearer","dawnblade"],"Duelist":["sword_dancer","oathkeeper"],"Ranger":["sharpshooter","pathfinder"],"Corsair":["stormbreaker","trailguard"],"Knight":["bastion","sentinel"],"Arcanist":["star_sage","spellwarden"],"Warden":["luminary","wayfarer"],"Rider":["outrider","iron_lancer"]}
  if unit.get("team","")!="player" or unit.promotion not in supported.get(unit.get("job",""),[]):return "Unsupported fitted promotion"
  promotion_unit=unit.duplicate(true)
  if unit.get("secondary_weapon")==unit.get("weapon"):
   match unit.promotion:
    "standard_bearer":cloak_cut="standard";armor_enabled=false
    "pathfinder":cloak_cut="mantle";sword_quiver=true
 var art=preload("res://scripts/charter_art.gd")
 var person=unit.get("company_identity","")
 var original=art.rig_for(person) if unit.has("class_transfer") else str(unit.id)
 return configure_identity(str(unit.id),commander,art.cast.get(person,{}),original)

func configure_identity(id: String,commander: Dictionary={},personal_look: Dictionary={},original: String="") -> String:
 if not identity.is_empty():return "Identity is already configured"
 var painter=load("res://scripts/fighters.gd").new()
 if enemy_job.is_empty() and not painter.profiles.has(id):return "Unknown character identity: "+id
 if not enemy_job.is_empty() and not painter.enemy_looks.has(enemy_job):return "Unknown enemy class: "+enemy_job
 var model=get_parent();var rig=model.get_node_or_null("Rig/Armature/Skeleton3D") as Skeleton3D
 var face_anchor=model.get_node_or_null("Rig/Armature/Skeleton3D/Face") as BoneAttachment3D
 if rig==null or face_anchor==null:return "The source identity needs its head attachment"
 var appearance=painter.profiles[id if original.is_empty() else original].appearance if enemy_job.is_empty() else painter.enemy_looks[enemy_job]
 if not personal_look.is_empty():appearance=appearance.merged(personal_look,true)
 if not commander.is_empty():
  appearance=appearance.duplicate(true);appearance.merge(commander.appearance,true);model.set_meta("commander",commander.id)
 if enemy_job.is_empty() and id=="ivo":
  appearance=appearance.duplicate();appearance.hair_profile="warden_wave"
 var skin=Color(appearance.skin);var cloth=Color(appearance.cloth)
 var fitted_face=enemy_job.is_empty() and OPENING_HEADS.has(id)
 var personal_costume=fitted_face and promotion_unit.is_empty()
 identity=id;model.set_meta("character_identity",id)
 model.set_meta("costume_colors",{"cloth":cloth,"cape":Color(appearance.cape)})
 if not enemy_job.is_empty():model.set_meta("enemy_appearance",enemy_job)
 var source_head: MeshInstance3D
 for mesh in rig.find_children("*","MeshInstance3D",true,false):
  if str(mesh.name).begins_with("Head_") or str(mesh.name).begins_with("Hair_"):
   if str(mesh.name).begins_with("Head_") and str(mesh.name) not in ["Head_Eyes","Head_Eyebrows"]:source_head=mesh
   source_meshes.append(mesh);mesh.hide();continue
  if mesh.mesh==null:continue
  for surface in range(mesh.mesh.get_surface_count()):
   var material=mesh.get_active_material(surface) as StandardMaterial3D
   if material==null or material.albedo_texture==null:continue
   var mode=0
   if material.resource_name.contains("Regular_Male"):mode=3
   elif material.resource_name.contains("Peasant"):
    if str(mesh.name).ends_with("_Legs"):mode=2
    elif str(mesh.name).ends_with("_Body") or str(mesh.name).ends_with("_Arms"):mode=1
   if mode==0:continue
   var lyra_doublet=personal_costume and id=="lyra" and mode==1 and str(mesh.name).ends_with("_Body")
   if lyra_doublet:mode=2
   var dyed=ShaderMaterial.new();dyed.shader=DYED
   dyed.set_shader_parameter("albedo_map",material.albedo_texture)
   dyed.set_shader_parameter("has_normal",material.normal_texture!=null)
   if material.normal_texture!=null:dyed.set_shader_parameter("normal_map",material.normal_texture)
   var dye=skin if mode==3 else cloth
   if lyra_doublet or (personal_costume and id=="lyra" and mode==1):dye=Color("283751")
   dyed.set_shader_parameter("tint",dye)
   dyed.set_shader_parameter("dye_mode",mode)
   if mode==2:dyed.set_shader_parameter("dye_detail",.60 if lyra_doublet else .35)
   dyed.set_shader_parameter("reference_luma",reference_luma(mesh.mesh,surface,material.albedo_texture,mode))
   dyed.set_meta("identity",id);dyed.set_meta("dye_mode",mode)
   mesh.set_surface_override_material(surface,dyed);painted_materials.append(dyed)
 head=painter.joint(face_anchor,"PortraitHead",Vector3(0,.105,.005));head.rotation.y=PI;head.scale=Vector3(.84,.84,.84)
 if fitted_face:head.scale*=OPENING_HEADS[id][0]
 var shape=painter.Head.shape_key(appearance.get("face_shape","tapered"));head.set_meta("face_shape",shape)
 var stubble=Color(appearance.get("stubble",Color.TRANSPARENT))
 var skull_mesh=painter.Head.portrait_mesh(shape) if fitted_face else painter.Head.mesh(shape)
 var skull=painter.geo.mesh(head,skull_mesh,Vector3.ZERO,Vector3.ONE,painter.skin_surface(skin,stubble))
 skull.name="SculptedHead"
 for x in [-.14,.14]:painter.ellipsoid(head,Vector3(x,-.015,0),Vector3(.025,.05,.025),skin)
 if enemy_job=="Knight":
  var helmet=preload("res://scripts/knight_helmet.gd")
  var steel=painter.geo.material(Color(appearance.get("steel","a8b3bb")));var gold=painter.geo.material(Color(appearance.get("metal","bca26b")))
  painter.geo.mesh(head,helmet.mesh(),Vector3.ZERO,Vector3.ONE,steel).name="HelmetShell"
  var lining=painter.geo.material(Color("252c38")).duplicate();lining.set_meta("no_character_outline",true)
  painter.geo.mesh(head,helmet.visor_lining(),Vector3.ZERO,Vector3.ONE,lining).name="HelmetLining"
  painter.geo.mesh(head,helmet.nasal_trim(),Vector3.ZERO,Vector3.ONE,gold).name="HelmetNasal"
 else:painter.Hair.build(painter,head,appearance,Color("bca26b"))
 if not enemy_job.is_empty():painter.EnemyHeadgear.build(painter,head,enemy_job,Color(appearance.get("steel","a8b3bb")),Color(appearance.get("metal","bca26b")),appearance)
 var face_index=painter.FACE_INDICES.get(id,5) if enemy_job.is_empty() else int(appearance.get("face_variant",5))
 head.set_meta("face_variant",face_index)
 var face=skull if fitted_face else painter.face_surface(head,face_index,shape)
 if enemy_job=="Knight":face.hide()
 face.set_meta("dynamic",true)
 blink.bind(face,painter.face_atlas,"authored:"+id,str(appearance.get("iris_color","")),skull.material_override if fitted_face else null,OPENING_HEADS[id][1] if fitted_face else Vector2.ONE)
 painter.geo.batcher.combine(head,false)
 hair_motion.bind_root(head.get_node_or_null("HairFall"),id)
 if source_head==null:return "Source neck mesh is missing"
 var neck_mesh=preload("res://scripts/authored_neck.gd").mesh_for(source_head,rig)
 if neck_mesh==null:return "Source neck skin could not be isolated"
 var neck=MeshInstance3D.new();neck.name="PortraitNeck";neck.mesh=neck_mesh;neck.skin=source_head.skin;neck.skeleton=source_head.skeleton;neck.transform=source_head.transform;rig.add_child(neck)
 var source_skin=source_head.get_active_material(0) as StandardMaterial3D
 if source_skin==null or source_skin.albedo_texture==null:return "Source neck material is missing"
 var neck_material=ShaderMaterial.new();neck_material.shader=DYED;neck_material.set_shader_parameter("albedo_map",source_skin.albedo_texture)
 neck_material.set_shader_parameter("normal_map",source_skin.normal_texture);neck_material.set_shader_parameter("has_normal",source_skin.normal_texture!=null)
 neck_material.set_shader_parameter("tint",skin);neck_material.set_shader_parameter("dye_mode",3)
 neck_material.set_shader_parameter("reference_luma",reference_luma(neck_mesh,0,source_skin.albedo_texture,3))
 neck_material.set_meta("identity",id);neck_material.set_meta("dye_mode",3);neck.material_override=neck_material;painted_materials.append(neck_material)
 cloak=preload("res://scripts/authored_cloak.gd").new()
 cloak.name="CloakDriver";add_child(cloak)
 cloak.configure(model,rig,painter,appearance,appearance.get("cape_cut",cloak_cut),enemy_job.is_empty())
 if id=="sera" and enemy_job.is_empty():fit_feather_clasp(rig,painter)
 # The sword kit keeps its quiver close to the side of the belt as the back reaches the ground.
 if sword_quiver:preload("res://scripts/quiver_visuals.gd").fit_belt(painter,rig,true,Vector3(.24,.05,-.03),-.34,.92)
 if id=="ivo" and enemy_job.is_empty() and promotion_unit.is_empty():fit_warden_stole(rig,painter,Color(appearance.cape))
 if mantle_enabled and promotion_unit.is_empty():
  mantle=preload("res://scripts/authored_mantle.gd").new();mantle.name="MantleDriver";add_child(mantle);mantle.configure(model,rig,painter,appearance,mantle_depth,id=="lyra")
 if robe_enabled:
  robe=preload("res://scripts/authored_robe.gd").new();robe.name="RobeDriver";add_child(robe);robe.configure(model,rig,painter,appearance)
 if armor_enabled:
  armor=preload("res://scripts/authored_armor.gd").new();armor.name="ArmorDriver";add_child(armor);armor.configure(model,rig,painter,appearance,light_armor)
 if personal_costume:OpeningCostumes.add(id,rig,painter)
 if not promotion_unit.is_empty():
  promotion=preload("res://scripts/authored_promotion.gd").new();promotion.name="PromotionDriver";add_child(promotion);promotion.configure(model,rig,painter,promotion_unit,appearance)
 gaze=preload("res://scripts/authored_gaze.gd").new();gaze.name="GazeDriver";add_child(gaze);gaze.configure(model,rig)
 outline=preload("res://scripts/authored_outline.gd").new();outline.name="OutlineDriver";add_child(outline)
 var copies=outline.configure(model)
 for listener in model.find_children("*","",true,false):
  if listener.has_method("materials_remapped"):listener.materials_remapped(copies)
 return ""

func fit_feather_clasp(rig: Skeleton3D,painter):
 var attachment=BoneAttachment3D.new();attachment.name="RangerClasp";rig.add_child(attachment);attachment.bone_name="spine_03"
 var chest=rig.get_bone_global_rest(attachment.bone_idx)
 var neck=rig.get_bone_global_rest(rig.find_bone("neck_01")).origin
 var shoulder=rig.get_bone_global_rest(rig.find_bone("upperarm_r")).origin
 var fit=Basis.looking_at(Vector3(.38,-.59,-.71),Vector3.UP)
 var position_on_cloak=Vector3(shoulder.x*.57,neck.y-.105,.112)
 preload("res://scripts/ranger_clasp.gd").add(painter,attachment,chest.affine_inverse()*Transform3D(fit,position_on_cloak))
 attachment.on_skeleton_update()

func fit_warden_stole(rig: Skeleton3D,painter,cloth: Color):
 var attachment=BoneAttachment3D.new();attachment.name="WardenStoleAnchor";rig.add_child(attachment)
 attachment.bone_name="spine_03"
 var chest=rig.get_bone_global_rest(attachment.bone_idx)
 var neck=rig.get_bone_global_rest(rig.find_bone("neck_01")).origin
 preload("res://scripts/warden_stole.gd").add(painter,attachment,chest.affine_inverse()*Transform3D(Basis.IDENTITY,neck),cloth,true)
 attachment.on_skeleton_update()

func configure_animations(player: AnimationPlayer) -> String:
 if get_parent().has_node("Mount"):return ""
 var fitting=preload("res://scripts/authored_fall_fit.gd")
 var key="recruit:"+identity if enemy_job.is_empty() else "enemy:"+enemy_job
 if not promotion_unit.is_empty():
  var promoted="promotion:"+identity+":"+str(promotion_unit.promotion)
  if fitting.curves.has(promoted):key=promoted
 return fitting.apply(player,key)

static func reference_luma(mesh: Mesh,surface: int,texture: Texture2D,mode: int) -> float:
 var key=(mesh.resource_path if not mesh.resource_path.is_empty() else str(mesh.get_instance_id()))+":"+str(surface)+":"+texture.resource_path+":"+str(mode)
 if reference_cache.has(key):return reference_cache[key]
 var image=texture.get_image();var total=0.0;var count=0
 if image!=null:
  if image.is_compressed():image.decompress()
  var uv=mesh.surface_get_arrays(surface)[Mesh.ARRAY_TEX_UV]
  var stride=maxi(1,uv.size()/256)
  for index in range(0,uv.size(),stride):
   var point=uv[index];var pixel=image.get_pixel(mini(image.get_width()-1,int(fposmod(point.x,1)*image.get_width())),mini(image.get_height()-1,int(fposmod(point.y,1)*image.get_height()))).srgb_to_linear()
   var warmth=maxf(pixel.r-pixel.b,0)/maxf(pixel.r,.01)
   if mode==1 and warmth>.80:continue
   total+=pixel.r*.2126+pixel.g*.7152+pixel.b*.0722;count+=1
 var result=maxf(.005,total/count) if count>0 else .2
 reference_cache[key]=result;return result

func materials_remapped(copies: Dictionary):
 blink.surface=copies.get(blink.surface,blink.surface)
 for index in range(painted_materials.size()):painted_materials[index]=copies.get(painted_materials[index],painted_materials[index])

func combat_pose(key: String):current_pose=key;blink.begin_pose(key)
func face_opponent(other: Node3D):blink.opponent=weakref(other)
func set_sleeping(value: bool):
 blink.sleeping=value
 blink.update(0,current_pose)
 if gaze!=null:gaze.sleeping=value

func _process(delta):
 if identity.is_empty() or not is_visible_in_tree():return
 elapsed+=maxf(0,delta);blink.update(delta,current_pose);hair_motion.update(elapsed,current_pose,delta)
