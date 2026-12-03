extends RefCounted
## A scheduled enemy reserve can depend on a living caster. The binding
## belongs to the chapter, so saves use the ordinary reserve representation.

static func authored_casters(level: Dictionary) -> Array:
 var standard: Array=level.get("enemies",[])
 var all=standard+level.get("hard_enemies",[])
 return standard.filter(func(unit):
  var name: String=unit.get("name","")
  return unit.job in ["Arcanist","Warden"] and not name.is_empty() and not delayed(unit) and all.filter(func(other):return other.get("name","")==name).size()==1)

static func delayed(entry: Dictionary) -> bool:
 return entry.get("arrival_turn",1)>1 or entry.get("arrival_phase","player")=="enemy" or entry.get("arrive_on_defense",false) or entry.has("arrival_site")

static func scheduled(entry: Dictionary) -> bool:
 return entry.get("arrival_phase","player")=="enemy" and not entry.get("arrive_on_defense",false) and not entry.has("arrival_site")

static func name_for(game,wave: Dictionary) -> String:
 if not game.trials.flags.summoned_reserves:return ""
 var index=int(wave.unit.id.trim_prefix("enemy_"))
 var level=game.info()
 var standard: Array=level.enemies
 if index<standard.size():return standard[index].get("summon_caster","")
 var hard: Array=level.get("hard_enemies",[])
 var position=index-standard.size()
 return hard[position].get("summon_caster","") if position<hard.size() else ""

static func caster_for(game,caster_name: String) -> Dictionary:
 for caster in game.living("enemy"):
  if caster.name==caster_name:return caster
 return {}

static func blocked(game,caster: Dictionary) -> bool:
 return game.Conditions.muted(game,caster) or game.Conditions.has(game,caster,"asleep")

static func can_land(game,unit: Dictionary) -> bool:
 var tile=game.pos(unit)
 return game.at(tile)==null and game.travel_cost(unit,game.terrain(tile))>0

static func is_preparing(game,caster: Dictionary) -> bool:
 return caster.team=="enemy" and caster.hp>0 and game.enemy_waves.any(func(wave):return name_for(game,wave)==caster.name)

static func marks(game) -> Dictionary:
 var result={}
 if not game.trials.flags.summoned_reserves:return result
 var limited=game.Fog.active(game)
 var sight=game.Fog.sight(game) if limited else {}
 for wave in game.enemy_waves:
  var name=name_for(game,wave)
  if name.is_empty():continue
  var caster=caster_for(game,name)
  var point=game.pos(wave.unit)
  if caster.is_empty() or (limited and (not sight.has(point) or not sight.has(game.pos(caster)))):continue
  var when="Enemy phase %d"%maxi(game.turn,int(wave.turn))
  if wave.turn<=game.turn:
   if game.phase=="enemy":when="Next enemy phase"
   elif game.Conditions.muted(game,caster):when="Caster silenced"
   elif game.Conditions.has(game,caster,"asleep"):when="Caster asleep"
   elif not can_land(game,wave.unit):when="Landing blocked"
  result[point]={"caster":caster,"reserve":wave.unit.name,"when":when}
 return result
