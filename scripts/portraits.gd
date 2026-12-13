extends RefCounted
const CharterArt=preload("res://scripts/charter_art.gd")
const CampaignPortrait=preload("res://scripts/campaign_portrait.gd")
# Keep expression textures separate so a closed conversation can release its
# sheets while forecast, reward and neutral portraits stay available.
const Commanders=preload("res://scripts/commanders.gd")
const ORDER=["lyra","oren","sera","ivo","mara","tarin","nell","bram","esme","rook","faye","cassian","vela","dax","una","silas","petra","ari","noor","galen","yuna","hale","elian","rhea"]
const ENEMY_CLASSES=["Vanguard","Knight","Ranger","Arcanist","Warden","Rider","Corsair","Duelist"]
const INDIVIDUAL_PORTRAITS={"maelin":"res://assets/portraits/maelin-v1.png","tovin":"res://assets/portraits/tovin-v1.png"}
var textures: Dictionary={}
var expression_textures: Dictionary={}
var campaign_portraits: Dictionary={}
var imported_textures: Dictionary={}
var dialogue_regions=JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue_portraits.json"))
var dialogue_expressions=JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue_expressions.json"))
var critical_focus=JSON.parse_string(FileAccess.get_file_as_string("res://data/critical_portraits.json"))
var commander_forecasts=JSON.parse_string(FileAccess.get_file_as_string("res://data/commander_forecast_portraits.json"))

func set_campaign_portraits(codes: Dictionary):
 if codes==campaign_portraits:return
 campaign_portraits=codes
 imported_textures.clear()

func imported_portrait(id: String,encoded=null) -> Texture2D:
 var code=campaign_portraits.get(id,"") if encoded==null else encoded
 if not code is String or code.is_empty():return null
 if imported_textures.has(id) and imported_textures[id].code==code:return imported_textures[id].texture
 var image=CampaignPortrait.unpack(code)
 if image==null:return null
 var texture=ImageTexture.create_from_image(image)
 imported_textures[id]={"code":code,"texture":texture}
 return texture

func unit_imported_portrait(unit: Dictionary) -> Texture2D:
 var guest=linked_guest_portrait(unit)
 if guest!=null:return guest
 return imported_portrait(str(unit.get("parley_id",unit.get("id",""))),unit.get("portrait_image"))

func linked_guest_portrait(unit: Dictionary) -> Texture2D:
 return imported_portrait(unit.portrait_guest,unit.get("portrait_image")) if unit.has("portrait_guest") else null

func get_critical_portrait(unit: Dictionary) -> Texture2D:
 var identity="enemy."+unit.job if unit.get("team","player")=="enemy" else CharterArt.identity(unit)
 var commander=Commanders.portrait_profile(unit)
 if not commander.is_empty():identity="commander."+commander.id
 var portrait=get_unit_portrait(unit)
 if portrait==null:return null
 var custom=unit_imported_portrait(unit)
 var key="critical.imported."+str(unit.id) if custom!=null else "critical."+identity
 if textures.has(key) and textures[key].atlas==portrait:return textures[key]
 var focus=commander.critical_focus if not commander.is_empty() else critical_focus.get(identity,[.66,.28]);var dimensions=portrait.get_size()
 var extent=dimensions*Vector2(.60,.22)
 var point=Vector2(focus[0],focus[1])*dimensions
 var corner=(point-extent*.5).clamp(Vector2.ZERO,dimensions-extent)
 var texture=AtlasTexture.new();texture.atlas=portrait;texture.region=Rect2(corner,extent);texture.filter_clip=true
 textures[key]=texture;return texture

func get_dialogue_portrait(id: String,expression="") -> Texture2D:
 var variants=dialogue_expressions.get(id,{})
 var expressive=variants.has(expression)
 var key="dialogue."+id+("."+expression if expressive else "")
 var cache=expression_textures if expressive else textures
 if cache.has(key):return cache[key]
 if not expressive and not dialogue_regions.has(id):
  var cutout=commander_cutout(id)
  return cutout if cutout!=null else get_portrait(id)
 var entry=variants[expression] if expressive else dialogue_regions[id]
 var texture=AtlasTexture.new();texture.atlas=load(entry.path);texture.filter_clip=true
 texture.region=Rect2(entry.region[0],entry.region[1],entry.region[2],entry.region[3])
 cache[key]=texture;return texture

func get_unit_dialogue_portrait(unit: Dictionary,expression="") -> Texture2D:
 var imported=unit_imported_portrait(unit)
 return imported if imported!=null else get_dialogue_portrait(CharterArt.identity(unit),expression)

func get_forecast_portrait(unit: Dictionary) -> Texture2D:
 if unit.get("team","player")!="enemy":return get_unit_dialogue_portrait(unit)
 var guest=linked_guest_portrait(unit)
 if guest!=null:return guest
 var commander=Commanders.portrait_profile(unit)
 if commander.is_empty():return get_unit_portrait(unit)
 var cutout=commander_cutout(commander.id)
 return cutout if cutout!=null else get_unit_portrait(unit)

func commander_cutout(id: String) -> Texture2D:
 if not commander_forecasts.has(id):return null
 var key="forecast.commander."+id
 if not textures.has(key):
  var entry=commander_forecasts[id]
  var portrait=AtlasTexture.new();portrait.atlas=load(entry.path);portrait.filter_clip=true
  portrait.region=Rect2(entry.region[0],entry.region[1],entry.region[2],entry.region[3])
  portrait.set_meta("forecast_cutout",true);textures[key]=portrait
 return textures[key]

func get_unit_portrait(unit: Dictionary) -> Texture2D:
 if preload("res://scripts/armored_press.gd").part(unit):
  var section="press-"+str(unit.press_role)
  if not textures.has(section):textures[section]=load("res://assets/portraits/"+section+".png")
  return textures[section]
 var imported=unit_imported_portrait(unit)
 if imported!=null:return imported
 if unit.get("team","player")!="enemy" or unit.has("parley_id"):return get_portrait(CharterArt.identity(unit))
 var commander=Commanders.portrait_profile(unit)
 if not commander.is_empty():
  return commander_portrait(commander)
 var index=ENEMY_CLASSES.find(unit.job)
 if index<0:return null
 var key="enemy."+unit.job
 if textures.has(key):return textures[key]
 var path="res://assets/portraits/enemy-classes-v1.png"
 if not ResourceLoader.exists(path):return null
 var atlas=load(path) as Texture2D;var cell=Vector2(atlas.get_width()/4.0,atlas.get_height()/2.0)
 var texture=AtlasTexture.new();texture.atlas=atlas;texture.filter_clip=true
 texture.region=Rect2(Vector2(index%4,index/4)*cell+Vector2(8,8),cell-Vector2(16,16))
 textures[key]=texture;return texture

func commander_portrait(commander: Dictionary) -> Texture2D:
 var identity="commander."+commander.id
 if not textures.has(identity):
  var entry=commander.portrait
  var picture=AtlasTexture.new();picture.atlas=load(entry.path);picture.filter_clip=true
  if entry.get("cutout",false):picture.set_meta("forecast_cutout",true)
  picture.region=Rect2(entry.region[0],entry.region[1],entry.region[2],entry.region[3]);textures[identity]=picture
 return textures[identity]

func get_portrait(id: String) -> Texture2D:
 if textures.has(id):return textures[id]
 var commander_name=Commanders.speaker_name(id)
 if not commander_name.is_empty():return commander_portrait(Commanders.speaker_profiles[commander_name])
 if CharterArt.cast.has(id):
  textures[id]=load("res://assets/portraits/charter-"+id.trim_prefix("recruit_")+".png")
  return textures[id]
 if INDIVIDUAL_PORTRAITS.has(id):
  textures[id]=load(INDIVIDUAL_PORTRAITS[id])
  return textures[id]
 var index=ORDER.find(id)
 if index<0:return null
 var path="res://assets/portraits/company-"+["a","b","c","d"][index/6]+".png"
 if not ResourceLoader.exists(path):return null
 var atlas=load(path) as Texture2D
 var cell=Vector2(atlas.get_width()/3.0,atlas.get_height()/2.0)
 var texture=AtlasTexture.new();texture.atlas=atlas
 var local=index%6
 texture.region=Rect2(Vector2(local%3,local/3)*cell+Vector2(6,6),cell-Vector2(12,12))
 texture.filter_clip=true
 textures[id]=texture
 return texture
