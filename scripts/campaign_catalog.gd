extends "res://visuals/catalog.gd"
const CharterArt=preload("res://scripts/charter_art.gd")
const Commanders=preload("res://scripts/commanders.gd")
# Recruit and enemy artwork extend the campaign catalog without changing the
# portable class package. Invalid optional art falls back to those class sheets.

const Catalog=preload("res://visuals/catalog.gd")
const CampaignSprite=preload("res://scripts/campaign_sprite.gd")
var recruit_errors: Array[String]=[]
var enemy_errors: Array[String]=[]
var commander_errors: Array[String]=[]
var spent_textures: Dictionary={}
var campaign_sprites: Dictionary={}
var imported_sprites: Dictionary={}

func open(path: String) -> bool:
 recruit_errors.clear();enemy_errors.clear();commander_errors.clear();spent_textures.clear();imported_sprites.clear()
 if not super.open(path):return false
 var recruit_path="res://campaign_visuals.json"
 if FileAccess.file_exists(recruit_path) and not add_recruits(recruit_path):
  push_warning("Using class sprites: "+"; ".join(recruit_errors))
 var charter_path="res://charter_visuals.json"
 if FileAccess.file_exists(charter_path) and not add_recruits(charter_path):
  push_warning("Charter sprites: "+"; ".join(recruit_errors))
 var promotion_path="res://charter_promotions.json"
 if FileAccess.file_exists(promotion_path):
  var promotion_errors: Array[String]=[]
  if not add_supplement(promotion_path,"recruit.",promotion_errors):
   recruit_errors.append_array(promotion_errors)
   push_warning("Charter promotion sprites: "+"; ".join(promotion_errors))
 var foot_path="res://charter_on_foot.json"
 if FileAccess.file_exists(foot_path):
  var foot_errors: Array[String]=[]
  if not add_supplement(foot_path,"recruit.",foot_errors):
   recruit_errors.append_array(foot_errors)
   push_warning("Charter on-foot sprites: "+"; ".join(foot_errors))
 var enemy_path="res://enemy_visuals.json"
 if FileAccess.file_exists(enemy_path) and not add_enemies(enemy_path):
  push_warning("Using tinted enemy class sprites: "+"; ".join(enemy_errors))
 var commander_path="res://commander_visuals.json"
 if FileAccess.file_exists(commander_path) and not add_supplement(commander_path,"commander.",commander_errors):
  push_warning("Using enemy class sprites for commanders: "+"; ".join(commander_errors))
 return true

func add_recruits(path: String) -> bool:
 return add_supplement(path,"recruit.",recruit_errors)

func add_enemies(path: String) -> bool:
 return add_supplement(path,"enemy.",enemy_errors)

func add_supplement(path: String,prefix: String,issues: Array[String]) -> bool:
 issues.clear()
 var extra=Catalog.new()
 if not extra.open(path):issues.append_array(extra.errors);return false
 for id in extra.assets:
  if not id.begins_with(prefix) or assets.has(id):
   issues.append("Supplement cannot replace an existing visual: "+id);return false
  if prefix=="enemy." and not assets.has("unit."+id.trim_prefix(prefix)):
   issues.append("Unknown enemy class: "+id);return false
  var scale_value=extra.assets[id].get("source_pixel_scale",0)
  if not (scale_value is int or scale_value is float) or not is_finite(float(scale_value)) or scale_value<=0 or scale_value>2:
   issues.append(id+": invalid source pixel scale");return false
  var facing_frames=extra.assets[id].get("right_facing_frames",[])
  if not facing_frames is Array:
   issues.append(id+": invalid right-facing frames");return false
  for frame in facing_frames:
   if not (frame is int or frame is float) or not is_finite(float(frame)) or frame!=int(frame) or frame<0 or frame>=extra.assets[id].frames.size():
    issues.append(id+": invalid right-facing frame");return false
  for frame in extra.assets[id].frames:
   if frame.has("release_px"):
    var offset=frame.release_px
    if not offset is Array or offset.size()!=2 or not offset.all(func(value):return (value is int or value is float) and is_finite(float(value)) and absf(value)<=256):
     issues.append(id+": invalid weapon release point");return false
   if not frame.has("hoof_span_px"):continue
   var span=frame.hoof_span_px
   if not span is Array or span.size()!=2 or not span.all(func(edge):
    return (edge is int or edge is float) and is_finite(float(edge)) and edge>=0 and edge<frame.rect[2]
   ) or span[0]>span[1]:
    issues.append(id+": invalid hoof span");return false
 assets.merge(extra.assets);textures.merge(extra.textures)
 return true

func set_campaign_sprites(codes: Dictionary):
 if codes==campaign_sprites:return
 campaign_sprites=codes
 for id in imported_sprites.keys():
  if id.begins_with("imported."):remove_imported_sprite(id)

func remove_imported_sprite(id: String):
 imported_sprites.erase(id);assets.erase(id);textures.erase(id)
 for cache in [frame_textures,spent_textures]:
  for key in cache.keys():
   if key.begins_with(id+":"):cache.erase(key)

func register_imported_sprite(unit: Dictionary) -> String:
 var recruit=str(unit.get("parley_id",unit.get("id","")))
 if unit.get("team","")=="enemy" and not unit.has("parley_id"):
  recruit=str(unit.get("portrait_guest",recruit))
 var preview=unit.has("sprite_image")
 var code=unit.sprite_image if preview else campaign_sprites.get(recruit,"")
 if not code is String or code.is_empty():return ""
 var id=("draft_sprite." if preview else "imported.")+recruit
 if imported_sprites.get(id,"")==code:return id
 var image=CampaignSprite.unpack(code)
 if image==null:return ""
 if imported_sprites.has(id):remove_imported_sprite(id)
 imported_sprites[id]=code
 assets[id]=CampaignSprite.entry(id)
 textures[id]=ImageTexture.create_from_image(image)
 return id

func asset_id_for(unit: Dictionary) -> String:
 if unit.get("dismounted",false):
  if unit.get("team","player")=="player" and unit.get("job","")=="Rider":
   var base="recruit."+unit.id
   var promotion=str(unit.get("promotion",""))
   var outfit=base+"."+promotion+".foot"
   if not promotion.is_empty() and assets.has(outfit):return outfit
   if assets.has(base+".foot"):return base+".foot"
  return preload("res://scripts/class_uniform_sprites.gd").register(self,unit.merged({"job":"Knight"},true))
 if unit.has("class_transfer") and unit.get("team","player")=="player":
  return preload("res://scripts/class_uniform_sprites.gd").register(self,unit)
 var identity=CharterArt.identity(unit) if unit.get("art_job",unit.job)==unit.job else ""
 var individual="recruit."+identity
 var enemy="enemy."+unit.job.to_lower()
 var team=unit.get("team","player")
 if team=="player" or unit.has("parley_id"):
  var authored=register_imported_sprite(unit)
  if not authored.is_empty():return authored
  var promotion=unit.get("promotion","")
  if not promotion.is_empty() and assets.has(individual+"."+promotion):return individual+"."+promotion
  if assets.has(individual):return individual
 if team=="enemy":
  if unit.has("portrait_guest") and not unit.has("parley_id"):
   var authored=register_imported_sprite(unit)
   if not authored.is_empty():return authored
  var commander=Commanders.portrait_profile(unit)
  if not commander.is_empty():
   var named="commander."+commander.id
   if assets.has(named):return named
  if assets.has(enemy):return enemy
 return "unit."+unit.job.to_lower()

func preview_sprite(unit: Dictionary) -> Texture2D:
 var id=asset_id_for(unit)
 if not assets.has(id):id="unit.vanguard"
 return frame_texture(id,int(assets[id].clips.idle.south.frames[0]))

func frame_scale(asset: Dictionary, frame: Dictionary) -> Vector2:
 var density: float=asset.get("source_pixel_scale",0)
 if density>0:return Vector2(density,density)
 return Vector2(asset.logical_frame_px[0],asset.logical_frame_px[1])/Vector2(frame.rect[2],frame.rect[3])

func paper_frame_texture(id: String,index: int) -> Texture2D:
 var key=id+":"+str(index)+":paper"
 if spent_textures.has(key):return spent_textures[key]
 var paper=frame_texture(id,index).get_image().duplicate()
 if paper.is_compressed():paper.decompress()
 var ink=Color("633d37");var fold=Color("c29b63");var light=Color("fff0c3")
 for y in paper.get_height():
  for x in paper.get_width():
   var source=paper.get_pixel(x,y)
   if source.a==0:continue
   var value=source.get_luminance()
   var color=ink.lerp(fold,value*2.0) if value<0.5 else fold.lerp(light,value*2.0-1.0)
   color.a=source.a;paper.set_pixel(x,y,color)
 spent_textures[key]=ImageTexture.create_from_image(paper)
 return spent_textures[key]

func spent_frame_texture(id: String,index: int,night_ridge=false) -> Texture2D:
 var original=frame_texture(id,index)
 if original==null:return null
 var key=id+":"+str(index)+ (":night" if night_ridge else "")
 if spent_textures.has(key):return spent_textures[key]
 var gray=original.get_image().duplicate()
 if gray.is_compressed():gray.decompress()
 if night_ridge:gray.adjust_bcs(1.13,.89,.11)
 else:gray.adjust_bcs(1.0,1.0,0.0)
 spent_textures[key]=ImageTexture.create_from_image(gray)
 return spent_textures[key]
