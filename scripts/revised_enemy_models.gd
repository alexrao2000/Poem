extends RefCounted
# Enemy appearance is opt-in and independent of company selection. Known
# commanders retain their individual palettes; unknown bosses and promotions
# keep the original builder instead of silently acquiring an anonymous look.
const Commanders=preload("res://scripts/commanders.gd")
var models=preload("res://scripts/combat_models.gd").new("")
var vey_models=preload("res://scripts/combat_models.gd").new("")
var weapons={}
func _init():
 var studies=JSON.parse_string(FileAccess.get_file_as_string("res://data/model_studies.json"))
 var roster=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json")).roster
 models.catalog={"enemy_classes":{}}
 for entry in studies.values():
  if not entry.has("study_enemy_class"):continue
  var source=roster.filter(func(unit):return unit.id==entry.study_character)
  if source.size()!=1 or source[0].job!=entry.study_enemy_class:
   models.report("Incompatible revised enemy class: "+str(entry.study_enemy_class));continue
  var spec=entry.duplicate(true);spec.appearance="Identity"
  weapons[entry.study_enemy_class]=source[0].weapon
  models.catalog.enemy_classes[entry.study_enemy_class]=spec
 var vey_spec=studies.knight_female.duplicate(true)
 vey_spec.scene="res://assets/models/quaternius/study_vey.tscn"
 vey_spec.appearance="Identity"
 vey_spec.study_enemy_class="Knight"
 vey_models.catalog={"enemy_classes":{"Knight":vey_spec}}
func accepts(unit: Dictionary) -> bool:
 if unit.get("team","")!="enemy" or not str(unit.get("promotion","")).is_empty():return false
 var commander=Commanders.profile(unit)
 if unit.get("boss",false) and commander.is_empty():return false
 var job=unit.get("job","")
 return weapons.has(job) and weapons[job]==unit.get("weapon","")

func prefetch(unit: Dictionary,portrait_art=false):
 if accepts(unit):builder(unit,portrait_art).prefetch(unit,portrait_art)

func build(parent: Node3D,unit: Dictionary,position: Vector3,portrait_art=false) -> Node3D:
 if not accepts(unit):return null
 return builder(unit,portrait_art).build(parent,unit,position,portrait_art)

func builder(unit: Dictionary,portrait_art: bool):
 if portrait_art and Commanders.profile(unit).get("id","")=="dame_vey":return vey_models
 return models
