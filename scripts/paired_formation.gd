extends RefCounted
## Only the lead occupies a grid cell. A healthy partner shares movement
## and lends a class stat until the pair separates or the lead falls.
const CLASS_STATS={"Knight":"DEF","Warden":"RES","Arcanist":"RES","Rider":"SPD","Duelist":"SPD","Ranger":"SPD","Vanguard":"ATK","Corsair":"ATK"}
const GUARD_MARKS=3
const ENEMY_ESCORT="guard_escort"

static func enabled(game,lead: Dictionary) -> bool:
 return game.trials.flags.enemy_guard_pairs if lead.get("team","")=="enemy" else game.trials.flags.pair_up

static func can_join(game,unit: Dictionary,lead: Dictionary) -> bool:
 return not game.Paper.is_runner(unit) and not game.Paper.is_runner(lead) and game.trials.flags.pair_up and game.can_act(unit) and unit.team=="player" and lead.team==unit.team and lead.hp>0 and lead.get("carried_by","").is_empty() and game.distance(unit,lead)==1 and game.DeathDoor.passenger(game,unit)==null and game.DeathDoor.passenger(game,lead)==null and not game.Courier.carrying(game,unit)

static func join(game,unit: Dictionary,lead: Dictionary) -> bool:
 if not can_join(game,unit,lead):return false
 unit.carried_by=lead.id;unit.paired=true;unit.acted=true
 unit.erase("move_origin");lead.erase("move_origin")
 game.DeathDoor.synchronize(game,lead)
 return true

static func partner(game,lead: Dictionary):
 if lead.get("team","") not in ["player","enemy"] or not lead.has("id"):return null
 var unit=game.DeathDoor.passenger(game,lead)
 return unit if unit!=null and unit.team==lead.team and unit.get("paired",false) else null

static func bonus(game,lead: Dictionary,stat: String) -> int:
 if not enabled(game,lead):return 0
 var unit=partner(game,lead)
 return 2 if unit!=null and CLASS_STATS.get(unit.job,"")==stat else 0

static func meter_enabled(game,lead: Dictionary={}) -> bool:
 if lead.get("team","")=="enemy":return game.trials.flags.enemy_guard_pairs
 return game.trials.flags.pair_up and game.trials.flags.partner_guard and game.trials.flags.guard_meter

static func guard_progress(game,lead: Dictionary) -> int:
 if not meter_enabled(game,lead):return -1
 var unit=partner(game,lead)
 return int(unit.get("guard_marks",0)) if unit!=null else -1

static func ready_guard(game,lead: Dictionary):
 if not enabled(game,lead) or (lead.get("team","")=="player" and not game.trials.flags.partner_guard):return null
 var unit=partner(game,lead)
 return unit if unit!=null and (unit.get("braced",false) or (meter_enabled(game,lead) and int(unit.get("guard_marks",0))>=GUARD_MARKS)) else null

static func spend_guard(unit: Dictionary):
 if unit.get("braced",false):unit.erase("braced")
 else:unit.erase("guard_marks")

static func record_exchange(game,lead: Dictionary,events: Array):
 if lead.hp<=0 or not meter_enabled(game,lead):return
 var unit=partner(game,lead)
 if unit==null or events.any(func(event):return event.get("guard_id","")==unit.id):return
 unit.guard_marks=mini(GUARD_MARKS,int(unit.get("guard_marks",0))+1)

static func enemy_formation_member(entry: Dictionary,index: int) -> bool:
 return index>0 and not entry.get("co_commander",false) and not entry.has("parley") \
  and not entry.get("wing_mount",false) and int(entry.get("arrival_turn",1))==1 \
  and not entry.has("arrival_site") and not entry.get("arrive_on_defense",false) and not entry.has("summon_caster")

static func adjacent_escort(entries: Array,lead_index: int,escort_index: int) -> bool:
 if lead_index==escort_index or lead_index<=0 or escort_index<=0 or lead_index>=entries.size() or escort_index>=entries.size():return false
 var lead=entries[lead_index]
 var escort=entries[escort_index]
 if not enemy_formation_member(lead,lead_index) or not enemy_formation_member(escort,escort_index):return false
 if escort.job!="Knight" or escort.has(ENEMY_ESCORT) or escort.get("name","").strip_edges().is_empty():return false
 if entries.filter(func(entry):return entry.get("name","")==escort.name).size()!=1:return false
 var distance=Vector2i(lead.position[0],lead.position[1])-Vector2i(escort.position[0],escort.position[1])
 return absi(distance.x)+absi(distance.y)==1

static func enemy_escort_index(entries: Array,lead_index: int) -> int:
 if lead_index<=0 or lead_index>=entries.size() or not entries[lead_index].has(ENEMY_ESCORT):return -1
 var name=entries[lead_index][ENEMY_ESCORT]
 var index=entries.find_custom(func(entry):return entry.get("name","")==name)
 return index if adjacent_escort(entries,lead_index,index) else -1

static func valid_enemy_link(level: Dictionary,lead: Dictionary,escort: Dictionary) -> bool:
 if lead.team!="enemy" or escort.team!="enemy" or not escort.get("paired",false) or escort.has("braced"):return false
 var index=lead.id.trim_prefix("enemy_")
 if not lead.id.begins_with("enemy_") or not index.is_valid_int():return false
 var expected=enemy_escort_index(level.enemies,int(index))
 return expected>=0 and escort.id=="enemy_%d"%expected

static func deploy_enemy_guards(game):
 if not game.trials.flags.enemy_guard_pairs:return
 var positions=game.info().get("enemies",[])
 var foes={}
 for unit in game.living("enemy"):foes[unit.id]=unit
 for index in range(1,positions.size()):
  var guard_index=enemy_escort_index(positions,index)
  if guard_index<0:continue
  var lead=foes.get("enemy_%d"%index,{})
  var escort=foes.get("enemy_%d"%guard_index,{})
  if lead.is_empty() or escort.is_empty() or game.distance(lead,escort)!=1:continue
  escort.carried_by=lead.id;escort.paired=true;escort.acted=true;escort.guard_marks=GUARD_MARKS
  game.DeathDoor.synchronize(game,lead)

static func brace(game,lead: Dictionary) -> bool:
 if not game.can_act(lead) or not game.trials.flags.partner_guard or not game.trials.flags.pair_up or meter_enabled(game):return false
 var unit=partner(game,lead)
 if unit==null or unit.get("braced",false):return false
 unit.braced=true;lead.acted=true
 game.supports.earn(game,lead)
 return true

static func switch_lead(game,lead: Dictionary) -> bool:
 var next=partner(game,lead)
 if next==null or not game.can_act(lead) or not game.trials.flags.pair_up:return false
 if game.travel_cost(next,game.terrain(game.pos(lead)))==0:return false
 next.erase("carried_by");next.erase("paired");next.erase("braced");next.erase("guard_marks")
 lead.paired=true;lead.carried_by=next.id
 for unit in [next,lead]:
  unit.acted=true;unit.moved=true;unit.erase("move_origin")
 if game.Courier.carrying(game,lead):game.dispatch={"carrier":next.id}
 return true
