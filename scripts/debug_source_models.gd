extends RefCounted
# Opt-in model comparisons share fitted rigs across named recruits of the same
# original class, while each actor configures its own identity and equipment.
# Only explicitly fitted promotion costumes are eligible; other outfits,
# enemies and unsupported weapons retain the normal builder.
const SIDEARM_STUDIES={
 "vanguard":{"study":"knight_female","promotion":"standard_bearer","weapon":"lance"},
 "vanguard_male":{"study":"knight_male","promotion":"standard_bearer","weapon":"lance"},
 "ranger_female":{"study":"vanguard","promotion":"pathfinder","weapon":"sword"},
 "ranger_male":{"study":"vanguard_male","promotion":"pathfinder","weapon":"sword"},
}
var models=preload("res://scripts/combat_models.gd").new("")
var foot_models
var sidearm_models
var identities: Dictionary={}

func _init(study_ids: Array):
 var studies=JSON.parse_string(FileAccess.get_file_as_string("res://data/model_studies.json"))
 var campaign=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
 var roster=campaign.roster+campaign.legacy_recruits.map(func(legacy):return legacy.unit)
 models.catalog={"characters":{}}
 for key in study_ids:
  var spec=studies[key].duplicate(true);spec.appearance="Identity"
  if spec.has("study_enemy_class"):
   models.report("Enemy studies cannot replace company recruits: "+str(key));continue
  var source=roster.filter(func(unit):return unit.id==spec.study_character)[0]
  var sidearm={}
  if SIDEARM_STUDIES.has(key):
   var setup=SIDEARM_STUDIES[key]
   if sidearm_models==null:
    sidearm_models=models.get_script().new("")
    sidearm_models.catalog={"characters":{}}
   sidearm=studies[setup.study].duplicate(true)
   sidearm.appearance="Identity"
   sidearm.supported_promotions=[setup.promotion]
   sidearm.sidearm_weapon=setup.weapon
   sidearm.offset=spec.offset
   sidearm.sockets.erase("guard")
  var foot={}
  if source.job=="Rider":
   if foot_models==null:
    foot_models=models.get_script().new("")
    foot_models.catalog={"characters":{}}
   var body=key.trim_prefix("rider_")
   foot=studies["knight_"+body].duplicate(true)
   foot.scene="res://assets/models/quaternius/study_rider_foot_"+body+".tscn"
   foot.appearance="Identity"
  for id in spec.get("campaign_characters",[spec.study_character]):
   var recruits=roster.filter(func(unit):return unit.id==id)
   if recruits.is_empty() or recruits[0].job!=source.job or recruits[0].weapon!=source.weapon:
    models.report("Incompatible revised character: "+str(id));continue
   identities[id]={"job":source.job,"weapon":source.weapon}
   models.catalog.characters[id]=spec.duplicate(true)
   if not foot.is_empty():foot_models.catalog.characters[id]=foot
   if not sidearm.is_empty():sidearm_models.catalog.characters[id]=sidearm

func accepts(unit: Dictionary) -> bool:
 var identity=identities.get(unit.get("id",""),{})
 if identity.is_empty() or unit.get("team","")!="player" or unit.get("job","")!=identity.job:return false
 var promotion=str(unit.get("promotion",""))
 var weapon=unit.get("weapon","")
 if weapon==identity.weapon:
  return promotion.is_empty() or promotion in models.catalog.characters[unit.id].get("supported_promotions",[])
 if sidearm_models==null or weapon!=unit.get("secondary_weapon"):return false
 var sidearm=sidearm_models.catalog.characters.get(unit.id,{})
 return not sidearm.is_empty() and weapon==sidearm.sidearm_weapon and promotion in sidearm.supported_promotions

func prefetch(unit: Dictionary,portrait_art=false):
 if accepts(unit):builder(unit).prefetch(unit,portrait_art)

func build(parent: Node3D,unit: Dictionary,position: Vector3,portrait_art=false) -> Node3D:
 if not accepts(unit):return null
 return builder(unit).build(parent,unit,position,portrait_art)

func builder(unit: Dictionary):
 if unit.weapon!=identities[unit.id].weapon:return sidearm_models
 return foot_models if foot_models!=null and unit.get("dismounted",false) else models
