extends RefCounted
# Enemy appearance is opt-in and independent of company selection. Known
# commanders retain their individual palettes; unknown bosses and promotions
# keep the original builder instead of silently acquiring an anonymous look.
const Commanders=preload("res://scripts/commanders.gd")
const Fits=preload("res://scripts/combat_models.gd")
const BODY_STUDIES={
 "knight_female":{"job":"Knight","scene":"res://assets/models/quaternius/study_enemy_knight_female.tscn"},
 "corsair_female":{"job":"Corsair","scene":"res://assets/models/quaternius/study_enemy_corsair_female.tscn"},
 "caster_male":{"job":"Arcanist","study":"caster","scene":"res://assets/models/quaternius/study_enemy_arcanist_male.tscn"},
 "rider_foot":{"job":"Rider","study":"knight_male","scene":"res://assets/models/quaternius/study_enemy_rider_foot.tscn"},
}
var models=Fits.new("")
var bodies={}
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
 for key in BODY_STUDIES:
  var body=BODY_STUDIES[key]
  var spec=studies[body.get("study",key)].duplicate(true);spec.scene=body.scene;spec.appearance="Identity";spec.study_enemy_class=body.job
  var fitted=Fits.new("")
  fitted.catalog={"enemy_classes":{body.job:spec}}
  bodies[key]=fitted
func accepts(unit: Dictionary) -> bool:
 if unit.get("team","")!="enemy" or not str(unit.get("promotion","")).is_empty():return false
 var commander=Commanders.model_profile(unit)
 if unit.get("boss",false) and not unit.get("co_commander",false) and commander.is_empty():return false
 var job=unit.get("job","")
 return weapons.has(job) and weapons[job]==unit.get("weapon","")

func prefetch(unit: Dictionary,portrait_art=false):
 if accepts(unit):builder(unit,portrait_art).prefetch(unit,portrait_art)

func build(parent: Node3D,unit: Dictionary,position: Vector3,portrait_art=false) -> Node3D:
 if not accepts(unit):return null
 return builder(unit,portrait_art).build(parent,unit,position,portrait_art)

func builder(unit: Dictionary,portrait_art: bool):
 if unit.get("dismounted",false):return bodies.rider_foot
 if portrait_art:
  var body=Commanders.model_profile(unit).get("appearance",{}).get("body_rig","")
  if bodies.has(body):return bodies[body]
 return models
