extends RefCounted
# Deterministic tactical planning. No presentation, random rolls or state mutation.
const DIRECTIONS=[Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]
const ActionRange=preload("res://scripts/action_range.gd")

func anchored(game,unit: Dictionary) -> bool:
 var strategy=unit.get("ai","")
 if game.Withdrawal.ready(game,unit):return false
 return not game.Conditions.has(game,unit,"disoriented") and (strategy=="guard" or (strategy=="retake" and not game.primary_standard_claimed()))

func _attack_offsets(game,unit: Dictionary) -> Array[Vector2i]:
 var item=game.item_for(unit)
 if not game.weapon_ready(unit,item):return []
 # Existing battle saves can have reach bounds that differ from the item range.
 return ActionRange.offsets(int(item.min_range),int(item.max_range),int(unit.reach))

func threatened_tiles(game,unit: Dictionary,occupants_override=null,sight_override=null) -> Dictionary:
 var result={}
 if game.Press.part(unit) or unit.hp<=0 or game.reserve_waiting(unit) or game.Conditions.has(game,unit,"asleep") or (unit.weapon=="staff" and not game.trials.flags.siege_bells):return result
 var occupants=game.occupied_tiles() if occupants_override==null else occupants_override
 if unit.team=="enemy" and (sight_override!=null or game.Fog.active(game)):
  var seen=game.Fog.sight(game) if sight_override==null else sight_override
  if not seen.has(game.pos(unit)):return {}
  if occupants_override!=null:occupants=occupants.duplicate()
  for tile in occupants.keys():
   if not seen.has(tile):occupants.erase(tile)
 var moves={game.pos(unit):0} if anchored(game,unit) else game.reachable(unit,occupants)
 var water=game.Flight.water_targets(game)
 var steps=[] if unit.weapon=="staff" else _attack_offsets(game,unit)
 var stations={}
 for site in game.Bells.crew_stations(game,unit):
  var distance=game.Bells.range_for(site)
  stations[game.Bells.point(site)]=ActionRange.offsets(distance.x,distance.y,distance.y)
 for p in moves:
  var occupied=occupants.get(p)
  if occupied!=null and occupied.id!=unit.id:continue
  var reach=steps
  if p in stations:reach=steps+Array(stations[p])
  for step in reach:
   var target=p+step
   var terrain=game.terrain(target)
   if not result.has(target) and terrain!="#" and (terrain!="~" or water):result[target]=true
 return result

func hostile_staff_art(game,unit: Dictionary) -> String:
 var art=game.StaffArts.name_for(game,unit)
 return art if art in game.Conditions.RANGES and art not in ["Restore","Discord"] else ""

func staff_threatened_tiles(game,unit: Dictionary,seen=null) -> Dictionary:
 var result={}
 if unit.team!="enemy" or unit.hp<=0 or not unit.get("carried_by","").is_empty() or game.reserve_waiting(unit) or game.Conditions.has(game,unit,"asleep"):return result
 var art=hostile_staff_art(game,unit)
 if art.is_empty() or not game.Wear.usable(game,unit):return result
 var start=game.pos(unit)
 if seen==null and game.Fog.active(game):seen=game.Fog.sight(game)
 if seen!=null and not seen.has(start):return result
 var occupants=game.occupied_tiles()
 if seen!=null:
  for tile in occupants.keys():
   if not seen.has(tile):occupants.erase(tile)
 var origins={start:0} if anchored(game,unit) else game.reachable(unit,occupants,-1,false,false,seen)
 var reach=int(game.Conditions.RANGES[art])
 var steps=ActionRange.offsets(1,reach,reach)
 var water_targets=game.Flight.water_targets(game)
 for origin in origins:
  if origin!=start and occupants.has(origin):continue
  for step in steps:
   var target=origin+step
   if result.has(target) or (seen!=null and not seen.has(target)):continue
   var terrain=game.terrain(target)
   if terrain!="#" and (terrain!="~" or water_targets):result[target]=art
 return result

func phase_aid_choices(game,patients: Array,only_ally="") -> Dictionary:
 # Check real rescue and revive rules after each hypothetical move. A separate
 # board keeps shared tiles, carried units, and the live selection untouched.
 var probe=game.get_script().new(game.content)
 probe.story_seen=game.story_seen.duplicate();probe.trials.flags=game.trials.flags.duplicate();probe.chapter=game.chapter;probe.phase=game.phase;probe.units=game.units.duplicate(true)
 var wanted=patients.map(func(patient):return patient.id)
 var subjects=probe.units.filter(func(unit):return unit.id in wanted)
 var occupied=probe.occupied_tiles()
 var choices={}
 for patient in subjects:choices[patient.id]=[]
 for ally in probe.living("player"):
  if not probe.can_act(ally) or (not only_ally.is_empty() and only_ally!=ally.id):continue
  var start=probe.pos(ally)
  var steps={start:0} if ally.get("moved",false) else probe.reachable(ally,occupied)
  var free=steps.keys().filter(func(tile):return tile==start or not occupied.has(tile))
  free.sort_custom(func(a,b):
   if steps[a]!=steps[b]:return steps[a]<steps[b]
   return a.x<b.x if a.y==b.y else a.y<b.y)
  for patient in subjects:
   var nearest={}
   for tile in free:
    ally.x=tile.x;ally.y=tile.y
    probe.DeathDoor.synchronize(probe,ally)
    if not nearest.has("revive") and probe.can_heal(ally,patient):nearest.revive=tile
    if not nearest.has("rescue") and probe.DeathDoor.can_rescue(probe,ally,patient):
     nearest.rescue=tile
     if probe.DeathDoor.can_stabilize(probe,ally,patient):nearest.stabilize=tile
    if nearest.has("rescue") and (nearest.has("revive") or ally.weapon!="staff"):break
   ally.x=start.x;ally.y=start.y
   probe.DeathDoor.synchronize(probe,ally)
   for action in ["revive","rescue","stabilize"]:
    if not nearest.has(action):continue
    var tile=nearest[action]
    choices[patient.id].append({"ally":ally.id,"name":ally.name,"action":action,"tile":tile,"cost":steps[tile]})
 return choices

func distance_field(game,unit: Dictionary,goals: Array,visible=null) -> Dictionary:
 return _reverse_field(game,unit,goals,game.occupied_tiles(),{},1,Vector2i(-10,-10),visible)

func _reverse_field(game,unit: Dictionary,goals: Array,occupants: Dictionary,goal_costs: Dictionary={},cost_scale: int=1,opening=Vector2i(-10,-10),visible=null) -> Dictionary:
 # Reverse weighted flood: cost at q is the cost of moving from q to a goal.
 var costs={};var queue=[]
 for p in goals:
  if (visible==null or visible.has(p)) and game.travel_cost(unit,game.terrain(p))>0:
   costs[p]=goal_costs.get(p,0);queue.append(p)
 var next=0
 var slipping=game.Skills.can_slip_through(game,unit)
 while next<queue.size():
  var p=queue[next];next+=1
  var value=costs[p]+game.travel_cost(unit,"p" if p==opening else game.terrain(p),p)*cost_scale
  for direction in DIRECTIONS:
   var q=p+direction
   if visible!=null and not visible.has(q):continue
   if q!=opening and game.travel_cost(unit,game.terrain(q))==0:continue
   var occupant=occupants.get(q)
   if occupant!=null and occupant.team!=unit.team and not (slipping and game.Skills.passable_guard(unit,occupant)):continue
   if not costs.has(q) or value<costs[q]:costs[q]=value;queue.append(q)
 return costs

func attack_positions(game,unit: Dictionary,target: Dictionary) -> Array:
 return _attack_positions(game,unit,game.pos(target),_attack_offsets(game,unit),game.occupied_tiles())

func _attack_positions(game,unit: Dictionary,center: Vector2i,steps: Array[Vector2i],occupants: Dictionary) -> Array:
 var result=[]
 for step in steps:
  var p=center+step
  var other=occupants.get(p)
  if game.travel_cost(unit,game.terrain(p))>0 and (other==null or other.id==unit.id):result.append(p)
 return result

func _approach_objective(game,unit: Dictionary,objective: Vector2i,free: Array,occupants: Dictionary,flood_risk: Dictionary) -> Vector2i:
 var goals=_attack_positions(game,unit,objective,_attack_offsets(game,unit),occupants) if occupants.has(objective) else [objective]
 var field=_reverse_field(game,unit,goals,occupants)
 var destination=game.pos(unit)
 var remaining=field.get(destination,INF)+flood_risk.get(destination,0)
 for tile in free:
  var cost=field.get(tile,INF)+flood_risk.get(tile,0)
  if cost<remaining:
   remaining=cost;destination=tile
 return destination

func _pursuit(game,unit: Dictionary,foes: Array,free: Array,options: Dictionary,occupants: Dictionary) -> Dictionary:
 var priority={}
 var flood_risk=game.Flood.risk(game,unit)
 var steps=_attack_offsets(game,unit)
 for index in foes.size():
  for tile in _attack_positions(game,unit,game.pos(foes[index]),steps,occupants):
   if not priority.has(tile):priority[tile]=index
 # One reverse search covers all foes. Whole movement costs sort first and
 # the remainder preserves the original foe order when costs tie.
 var scale_value=foes.size()
 var field=_reverse_field(game,unit,priority.keys(),occupants,priority,scale_value)
 var nearest=INF
 var nearest_priority=scale_value
 var destination=game.pos(unit)
 for tile in free:
  if not field.has(tile):continue
  var cost=int(field[tile])
  @warning_ignore("integer_division")
  var distance=cost/scale_value
  var value=distance+float(options[tile])*.03+flood_risk.get(tile,0)
  var rank=cost%scale_value
  if value<nearest or (value==nearest and rank<nearest_priority):
   nearest=value;nearest_priority=rank;destination=tile
 return {"position":destination,"cost":nearest}

static func expected_damage(form: Dictionary) -> float:
 var p=form.hit*.01*(1.0-form.get("backfire",0)*.01)
 var count=int(form.hit_count)
 var hits=p*count
 if form.first_guard:hits-=1-pow(1-p,count)
 var result=form.damage*maxf(0,hits)
 if form.has("support"):
  var assisting=form.support;var support_hit=assisting.hit*.01
  var guard_survives=pow(1-p,form.opening_hits) if form.first_guard else 0.0
  result+=assisting.damage*support_hit*(1.0-guard_survives)
  # A guard spent on the helper is unavailable for the lead's later strikes.
  if form.followup_hits>0:result+=form.damage*guard_survives*support_hit*(1.0-pow(1-p,form.followup_hits))
 return result

func exchange_value(game,attacker: Dictionary,defender: Dictionary,forecast: Dictionary) -> float:
 var expected=expected_damage(forecast)
 var risk=0.0
 if forecast.counter:
  var counter=game.counter_forecast(attacker,defender,forecast)
  risk=expected_damage(counter)
  var opening_risk=0.0
  if forecast.get("first_draw",false) and not counter.first_guard:
   var chance=game.weapon_hit_probability(int(counter.hit))*(1.0-counter.get("backfire",0)*.01)
   opening_risk=counter.damage*chance
   var available_hp=attacker.hp-forecast.art_cost-forecast.get("cast_cost",0)
   if counter.damage>=available_hp:expected*=1.0-chance
   elif counter.damage*3>=available_hp:expected*=1.0-chance*counter.crit*.01
  if forecast.break_on_hit:
   var chance=forecast.hit*.01*(1.0-forecast.get("backfire",0)*.01)
   var no_break=pow(1-chance,forecast.opening_hits)
   if forecast.first_guard:no_break+=forecast.opening_hits*chance*pow(1-chance,forecast.opening_hits-1)
   risk=opening_risk+maxf(0.0,risk-opening_risk)*no_break
 var useful_damage=minf(expected,defender.hp) if attacker.get("boss",false) and game.trials.flags.commander_arts else expected
 var cost=forecast.art_cost+forecast.get("cast_cost",0)*forecast.hit_count
 if forecast.has("backfire"):
  var backfire=game.weapon_hit_probability(int(forecast.hit))*forecast.backfire*.01
  cost+=forecast.backfire_hp*backfire*forecast.hit_count
  if forecast.backfire_hp>=attacker.hp-forecast.art_cost:
   cost+=50.0*(1.0-pow(1.0-backfire,forecast.hit_count))
 var value=useful_damage*3-risk*.8-cost
 var ward_holds=forecast.get("last_ward",false) and forecast.hit_count+int(forecast.has("support"))==1
 if expected>=defender.hp and not ward_holds:value+=30
 if risk>=attacker.hp-cost:value-=50
 return value

func preview_enemy_order(game,unit: Dictionary) -> Dictionary:
 if not game.trials.flags.enemy_order_preview:return {}
 return preview_opening_order(game,unit)

func preview_discord_order(game,unit: Dictionary) -> Dictionary:
 if not game.trials.flags.status_staves or unit.weapon=="staff" or unit.get("boss",false):return {}
 return preview_opening_order(game,unit,true)

func preview_opening_order(game,unit: Dictionary,discord=false) -> Dictionary:
 if game.Fog.active(game):return {}
 if game.phase!="player" or unit.team!="enemy" or unit.hp<=0 or game.Press.part(unit):return {}
 var preview=game.get_script().new(game.content)
 if preview.restore_save(game.save_data("battle",false).duplicate(true))!="battle":return {}
 var at=preview.units.find_custom(func(candidate):return candidate.id==unit.id)
 if at<0:return {}
 var foe: Dictionary=preview.units[at]
 if discord:preview.Conditions.apply(foe,"Discord")
 preview.begin_enemy_phase()
 if preview.result()!="":return {}
 if preview.phase!="enemy":preview.begin_hostile_phase()
 if not foe in preview.units or not preview.can_act(foe):return {}
 var order=plan(preview,foe)
 var path=preview.movement_path(foe,order.position) if order.position!=preview.pos(foe) else []
 var recipient={}
 var target=game.units.find_custom(func(candidate):return candidate.id==order.target)
 if target>=0:
  var named: Dictionary=game.units[target]
  recipient={"name":named.name,"position":game.pos(named)}
 return {"action":order.action,"path":path,"position":order.position,"recipient":recipient}

func plan(game,unit: Dictionary,preparing_raid=false) -> Dictionary:
 var here=game.pos(unit)
 var idle={"position":here,"action":"wait","target":"","alert":false}
 if not game.can_act(unit):return idle
 var disoriented=game.Conditions.has(game,unit,"disoriented")
 var sight=game.Fog.enemy_sight(game) if unit.team=="enemy" and game.Fog.enemy_scouting(game) else null
 var occupants=game.occupied_tiles()
 var options={here:0}
 var stationary=anchored(game,unit)
 if not unit.get("moved",false) and not stationary:options=game.reachable(unit,occupants)
 var free=[]
 for p in options:
  if p==here or not occupants.has(p):free.append(p)
 if unit.team==game.Watch.TEAM:return game.Watch.plan(game,unit,self,free,options)
 if disoriented:return plan_discord(game,unit,free,options,occupants,sight)
 if not preparing_raid and game.Withdrawal.ready(game,unit):
  return plan_withdrawal(game,unit,free,options,occupants,idle)
 var raid=plan_raid(game,unit,free,options,occupants,preparing_raid)
 if not raid.is_empty():return raid
 var retaking=unit.team=="enemy" and unit.get("ai","")=="retake" and not stationary
 var can_pursue_objective=retaking or (unit.team=="enemy" and unit.weapon!="staff" and unit.get("ai","pursue")=="pursue" and game.info().objective=="defend")
 var objective=game.objective_position() if can_pursue_objective else Vector2i(-1,-1)
 if can_pursue_objective and objective in free:
  return {"position":objective,"action":"wait","target":"","alert":true}
 if unit.team=="enemy" and unit.weapon!="staff" and unit.get("ai","pursue")=="pursue":
  for post in game.local_companies():
   if post==here:
    free=[here];break
   if post in free and not occupants.has(post):
    return {"position":post,"action":"wait","target":"","alert":true}
 var lamps=game.Fog.contested(game,unit).map(func(site):return Vector2i(site.position[0],site.position[1]))
 var lamp=Vector2i(-1,-1);var lamp_cost=INF
 for point in lamps:
  if point in free and options[point]<lamp_cost:lamp=point;lamp_cost=options[point]
 if lamp.x>=0:return {"position":lamp,"action":"snuff_signal","target":"","alert":true}
 var ink_road=game.Winch.enemy_ink_road(game,unit,options,free)
 if not ink_road.is_empty():
  return {"position":game.Winch.far_bank(ink_road),"action":"erase_ink","target":"","alert":true,"ink_site":ink_road}
 var gate=game.Winch.enemy_gate(game,unit,options,free)
 if not gate.is_empty():
  return {"position":game.Winch.far_bank(gate),"action":"lower_drawbridge","target":"","alert":true,"gate":gate}
 var foes=game.opponents(unit)
 if sight!=null:foes=foes.filter(func(foe):return sight.has(game.pos(foe)))
 var patrolling=unit.get("ai")=="sentry" and unit.has("patrol_route")
 if unit.team=="player":
  var goals=game.capture_tiles()
  if game.commander_standard_active():
   goals=goals.filter(func(tile):return (tile==game.objective_position())==(unit.id=="lyra"))
  if here in goals:return {"position":here,"action":"wait","target":"","alert":true}
  var reachable_goal=goals.find_custom(func(point):return point in free)
  if reachable_goal>=0:return {"position":goals[reachable_goal],"action":"wait","target":"","alert":true}
  if not goals.is_empty() and foes.is_empty():
   var unoccupied=goals.filter(func(point):return not occupants.has(point))
   var field=_reverse_field(game,unit,unoccupied,occupants)
   var best=game.pos(unit);var remaining=field.get(best,INF)
   for p in free:
    if field.get(p,INF)<remaining:best=p;remaining=field[p]
   return {"position":best,"action":"wait","target":"","alert":true}
  if foes.is_empty():return idle
  if unit.weapon=="staff":return plan_healer(game,unit,free,foes)
  if unit.hp<unit.max_hp*.40 and unit.get("potions",0)>0:
   return {"position":here,"action":"tonic","target":"","alert":true}
 if unit.team=="enemy" and unit.hp<unit.max_hp*.4 and unit.get("held_tonics",0)>0:
  return {"position":here,"action":"tonic","target":"","alert":true}
 if foes.is_empty() and not patrolling and sight==null:return idle
 if unit.team=="enemy" and unit.weapon=="staff":
  var aid=plan_healer(game,unit,free,foes)
  if aid.action=="wait" and game.trials.flags.siege_bells:
   var cannon=game.Bells.best_order(game,unit,free,options,-INF,sight)
   if not cannon.is_empty():return cannon
  return aid
 if sight==null or sight.has(game.field_decoy):
  var decoy=game.Decoy.response(game,unit,free,options)
  if not decoy.is_empty():return decoy
 var flood_risk=game.Flood.risk(game,unit)
 if game.Treasure.enemy_thief(game,unit) and unit.get("held_tonics",0)==0:
  var theft=plan_enemy_theft(game,unit,foes,free,options,flood_risk)
  if not theft.is_empty():return theft
 if retaking:
  if (sight==null or sight.has(objective)) and free.any(func(tile):return game.in_weapon_range(unit,absi(tile.x-objective.x)+absi(tile.y-objective.y))):
   foes=[game.at(objective)]
  else:
   var destination=_approach_objective(game,unit,objective,free,occupants,flood_risk)
   if destination!=here:return {"position":destination,"action":"wait","target":"","alert":true}
 var best=idle;var best_score=-INF
 var try_arts=unit.team=="enemy" and game.CombatArts.ready(game,unit)
 var try_charge=game.Skills.mount_can_charge(game,unit) and not unit.get("moved",false)
 var probe=unit.duplicate(true)
 for p in free:
  probe.x=p.x;probe.y=p.y
  if try_charge:
   probe.move_origin=[here.x,here.y]
   probe.charge_run=game.Skills.straight_run(game.path_from_costs(unit,p,options))
  for foe in foes:
   if not game.can_attack(probe,foe):continue
   var forecast=game.forecast(probe,foe)
   var value=exchange_value(game,probe,foe,forecast)
   var use_art=false
   if try_arts:
    var committed=game.forecast(probe,foe,true)
    var art_value=exchange_value(game,probe,foe,committed)
    if art_value>value:
     value=art_value;use_art=true
   var cover=int(game.defensive_terrain(probe,p).cover)
   value+=cover-float(options[p])*.05-flood_risk.get(p,0)
   if can_pursue_objective and game.pos(foe)==objective:value+=40
   if value>best_score:
    best_score=value;best={"position":p,"action":"attack","target":foe.id,"alert":true}
    if use_art:best.use_art=true
 if unit.team=="enemy" and game.trials.flags.siege_bells:
  var siege=game.Bells.best_order(game,unit,free,options,best_score,sight)
  if not siege.is_empty():return siege
 if best.action=="attack":return best
 if patrolling:return plan_patrol(game,unit,free,occupants,flood_risk,idle)
 if unit.team=="enemy" and unit.get("ai","")=="pursue":
  if game.trials.flags.barriers:
   var goals=[objective] if can_pursue_objective else foes.map(game.pos)
   var breach=plan_breach(game,unit,goals,free,options,occupants)
   if not breach.is_empty():return breach
  var civilians=game.Civilians.active(game)
  if sight!=null:civilians=civilians.filter(func(site):return sight.has(game.Civilians.position(game,site)))
  if not civilians.is_empty():
   var goals=civilians.map(func(site):return game.Civilians.position(game,site))
   var field=_reverse_field(game,unit,goals,occupants)
   var closest=field.get(here,INF);var intercept=here
   for tile in free:
    if field.get(tile,INF)<closest:intercept=tile;closest=field[tile]
   if intercept!=here or here in goals:return {"position":intercept,"action":"wait","target":"","alert":true}
 if stationary or retaking:return idle
 if can_pursue_objective:
  best.position=_approach_objective(game,unit,objective,free,occupants,flood_risk)
  if best.position!=here:
   best.alert=true
   return best
 if foes.is_empty():
  if sight!=null and game.Fog.enemy_search(game) and unit.get("ai","")=="pursue":
   var last_seen=game.enemy_contacts.filter(func(tile):return not sight.has(tile))
   if not last_seen.is_empty():
    var field=_reverse_field(game,unit,last_seen,occupants)
    var nearest=field.get(here,INF)+flood_risk.get(here,0)
    for position in free:
     var distance=field.get(position,INF)+flood_risk.get(position,0)
     if distance<nearest:best.position=position;nearest=distance
    if best.position!=here:
     return {"position":best.position,"action":"wait","target":"","alert":true,"search":true}
  return idle
 var pursuit=_pursuit(game,unit,foes,free,options,occupants)
 if unit.get("ai","")=="sentry" and not unit.get("alerted",false) and pursuit.cost>3:return idle
 if pursuit.cost==INF:return idle
 return {"position":pursuit.position,"action":"wait","target":"","alert":true}

func patrol_target_index(game,unit: Dictionary) -> int:
 var route=unit.patrol_route
 var next=int(unit.patrol_next)
 return (next+1)%route.size() if game.Winch.point(route[next])==game.pos(unit) else next

func scouted_patrol_stops(game,unit: Dictionary,opening_sight=null) -> Dictionary:
 if unit.team!="enemy" or unit.hp<=0 or unit.get("ai")!="sentry" or not unit.has("patrol_route"):return {}
 if not unit.get("carried_by","").is_empty():return {}
 var limited=game.Fog.active(game)
 var seen=opening_sight if opening_sight!=null else game.Fog.sight(game) if limited else {}
 if limited and not seen.has(game.pos(unit)):return {}
 var next=patrol_target_index(game,unit)
 var stops={}
 for index in unit.patrol_route.size():
  var tile=game.Winch.point(unit.patrol_route[index])
  if not limited or seen.has(tile):stops[tile]=index==next
 return stops

func plan_patrol(game,unit: Dictionary,free: Array,occupants: Dictionary,flood_risk: Dictionary,order: Dictionary) -> Dictionary:
 var next=patrol_target_index(game,unit)
 var target=game.Winch.point(unit.patrol_route[next])
 var field=_reverse_field(game,unit,[target],occupants)
 var remaining=field.get(order.position,INF)+flood_risk.get(order.position,0)
 for tile in free:
  var cost=field.get(tile,INF)+flood_risk.get(tile,0)
  if cost<remaining:
   order.position=tile
   remaining=cost
 order.patrol_next=(next+1)%unit.patrol_route.size() if order.position==target else next
 return order

func plan_withdrawal(game,unit: Dictionary,free: Array,moves: Dictionary,occupants: Dictionary,idle: Dictionary) -> Dictionary:
 var exit=game.Withdrawal.exit_tile(game)
 var blocker=occupants.get(exit)
 if blocker!=null and not game.friendly(unit,blocker):
  var probe=unit.duplicate()
  var attack={}
  var cost=INF
  for tile in free:
   if moves[tile]>=cost:continue
   probe.x=tile.x;probe.y=tile.y
   if game.can_attack(probe,blocker):
    cost=moves[tile]
    attack={"position":tile,"action":"attack","target":blocker.id,"alert":true}
  if not attack.is_empty():return attack
 var path=advance_raid(game,unit,exit,"commander_withdrawal",free,moves,occupants)
 return idle if path.is_empty() else path

func plan_raid(game,unit: Dictionary,free: Array,moves: Dictionary,occupants: Dictionary,preparing=false) -> Dictionary:
 var chest=game.Raids.holder_order(game,unit)
 if not chest.is_empty() and (preparing or game.turn>=game.Raids.raid_turn(game,chest)):
  return advance_raid(game,unit,game.Raids.destination(game,chest),"chest_raid",free,moves,occupants)
 var post=game.SupplyPosts.holder_order(game,unit)
 if post.is_empty() or (not preparing and game.turn<game.SupplyPosts.raid_turn(game,post)):return {}
 return advance_raid(game,unit,game.SupplyPosts.point(post),"supply_raid",free,moves,occupants)

func plan_discord(game,unit: Dictionary,free: Array,moves: Dictionary,occupants: Dictionary,sight=null) -> Dictionary:
 var foes=game.units.filter(func(other):
  return other.id!=unit.id and other.hp>0 and other.get("carried_by","").is_empty() and not game.Press.part(other) and (sight==null or game.friendly(unit,other) or sight.has(game.pos(other))))
 var steps=_attack_offsets(game,unit)
 if foes.is_empty() or steps.is_empty():return {"position":game.pos(unit),"action":"wait","target":"","alert":false}
 foes.sort_custom(func(a,b):
  var a_distance=game.distance(unit,a);var b_distance=game.distance(unit,b)
  if a_distance!=b_distance:return a_distance<b_distance
  if a.team!=b.team:return a.team==unit.team
  return a.id<b.id)
 for other in foes:
  var reach=_attack_positions(game,unit,game.pos(other),steps,occupants)
  var best=Vector2i(-1,-1);var cost=INF
  for tile in reach:
   if not moves.has(tile) or moves[tile]>=cost:continue
   var probe=unit.duplicate()
   probe.x=tile.x;probe.y=tile.y
   if not game.can_attack(probe,other,true):continue
   cost=moves[tile];best=tile
  if best.x>=0:return {"position":best,"action":"attack","target":other.id,"alert":false}
 var path=_pursuit(game,unit,foes,free,moves,occupants)
 return {"position":path.position,"action":"wait","target":"","alert":false}

func advance_raid(game,unit: Dictionary,goal: Vector2i,action: String,free: Array,moves: Dictionary,occupants: Dictionary) -> Dictionary:
 if goal in free:return {"position":goal,"action":action,"target":"","alert":true}
 var field=_reverse_field(game,unit,[goal],occupants)
 var here=game.pos(unit)
 var best=here
 var distance=field.get(here,INF)
 for tile in free:
  var remaining=field.get(tile,INF)+float(moves[tile])*.015
  if remaining<distance:
   distance=remaining;best=tile
 if best==here:return {}
 return {"position":best,"action":"wait","target":"","alert":true}

func plan_breach(game,unit: Dictionary,goals: Array,free: Array,moves: Dictionary,occupants: Dictionary) -> Dictionary:
 var walls=game.Barriers.closed(game)
 if walls.is_empty():return {}
 var detour=_reverse_field(game,unit,goals,occupants).get(game.pos(unit),INF)
 var best={};var best_cost=detour
 for site in walls:
  var approaches=free.filter(func(tile):return game.Barriers.within_reach(game,unit,tile,site))
  if approaches.is_empty():continue
  var opened=_reverse_field(game,unit,goals,occupants,{},1,game.Barriers.point(site))
  var strikes=ceili(float(game.Barriers.remaining(game,site))/game.Barriers.power(unit))
  for tile in approaches:
   if not opened.has(tile):continue
   var cost=moves[tile]+opened[tile]+strikes*game.movement_allowance(unit)
   if cost<best_cost:
    best_cost=cost
    best={"position":tile,"action":"breach","target":"","barrier":site.id,"alert":true}
 return best

func plan_enemy_theft(game,thief: Dictionary,foes: Array,free: Array,moves: Dictionary,flood_risk: Dictionary) -> Dictionary:
 var best={}
 var least_cost=INF
 for ally in foes:
  if not game.Treasure.carries_tonic_for(game,ally,thief):continue
  for direction in DIRECTIONS:
   var tile=game.pos(ally)+direction
   if tile not in free:continue
   var cost=moves[tile]+flood_risk.get(tile,0)
   if cost>=least_cost:continue
   least_cost=cost
   best={"position":tile,"action":"steal_tonic","target":ally.id,"alert":true}
 return best

func plan_healer(game,unit: Dictionary,free: Array,foes: Array) -> Dictionary:
 var best={"position":game.pos(unit),"action":"wait","target":"","alert":true}
 var best_score=-INF
 var injured=game.units.filter(func(ally):return ally.team==unit.team and ally.id!=unit.id and (ally.hp>0 or game.DeathDoor.downed(ally)) and ally.hp<ally.max_hp)
 var probe=unit.duplicate(true)
 var threat_by_tile={}
 var flood_risk=game.Flood.risk(game,unit)
 var healing=game.healing_power(unit)
 for ally in injured:
  for p in free:
   probe.x=p.x;probe.y=p.y
   if not game.can_heal(probe,ally):continue
   var threat: int=threat_by_tile.get(p,-1)
   if threat<0:
    threat=0
    for foe in foes:
     if absi(p.x-int(foe.x))+absi(p.y-int(foe.y))<=foe.reach:threat+=10
    threat_by_tile[p]=threat
   var value=mini(healing,ally.max_hp-ally.hp)*4-threat-flood_risk.get(p,0)
   if game.DeathDoor.downed(ally):
    value+=100
    if ally.get("carried_by","").is_empty():value+=maxi(0,3-int(ally.bleed_turns))*30
   if value>best_score:
    best_score=value;best={"position":p,"action":"heal","target":ally.id,"alert":true}
 if best.action=="heal":return best
 var art=game.StaffArts.name_for(game,unit)
 if art in game.Conditions.HELP:
  var candidates=game.living(unit.team) if art=="Restore" else foes
  var best_priority=-INF
  for ally in candidates:
   for tile in free:
    probe.x=tile.x;probe.y=tile.y
    if not game.Conditions.can_cast(game,probe,ally,art):continue
    var priority=game.attack_power(ally)+int(ally.move) if art in ["Freeze","Sleep"] else int(ally.pow)
    if art=="Silence" and ally.weapon=="staff":priority+=12
    if art==game.Conditions.WITHER:priority=int(ally.max_hp)-game.Conditions.wither_limit(int(ally.max_hp))
    var chance=game.Conditions.accuracy(game,probe,ally,art)/100.0
    var score=priority*chance-game.pos(unit).distance_to(tile)*.10
    if score>best_priority:best_priority=score;best={"position":tile,"action":"invoke","target":ally.id,"art":art,"alert":true}
  if best.action=="invoke":return best
 if unit.hp<unit.max_hp*.6 and unit.get("potions",0)>0:
  best.action="tonic";return best
 # Reach a downed patient even if the standing company has moved away.
 var nearest=INF
 for ally in injured:
  if not game.DeathDoor.downed(ally):continue
  var field=distance_field(game,unit,attack_positions(game,unit,ally))
  for p in free:
   var remaining=field.get(p,INF)
   var value=remaining+game.pos(unit).distance_to(p)*.03
   if value<nearest:nearest=value;best.position=p
 if nearest<INF:return best
 # Follow the company while keeping distance from enemy weapons.
 var company=game.living(unit.team)
 for p in free:
  var nearest_ally=999;var nearest_foe=999
  for ally in company:
   if ally.id!=unit.id:nearest_ally=mini(nearest_ally,absi(p.x-int(ally.x))+absi(p.y-int(ally.y)))
  for foe in foes:nearest_foe=mini(nearest_foe,absi(p.x-int(foe.x))+absi(p.y-int(foe.y)))
  var value=-absf(nearest_ally-1)*2+minf(nearest_foe,5)-game.pos(unit).distance_to(p)*.03-flood_risk.get(p,0)
  if value>best_score:best_score=value;best.position=p
 return best

func retreat_after_attack(game,rider: Dictionary,budget: int,events: Array):
 if budget<=0 or rider.hp<=0 or events.is_empty() or events[0].has("lunge_origins") or game.result()!="":return
 if not events.any(func(strike):return strike.actor==rider.id):return
 var origin: Vector2i=game.pos(rider)
 var destinations=game.Canto.free_destinations(game,rider,budget)
 if destinations.size()<=1:return
 var threats={}
 var occupants=game.occupied_tiles()
 occupants.erase(origin)
 var sight=game.Fog.enemy_sight(game) if game.Fog.enemy_scouting(game) else null
 for ally in game.living("player"):
  if sight!=null and not sight.has(game.pos(ally)):continue
  for tile in threatened_tiles(game,ally,occupants):threats[tile]=int(threats.get(tile,0))+1
 var flood=game.Flood.risk(game,rider)
 var best=origin
 var best_risk=Vector2(threats.get(origin,0),flood.get(origin,0.0))
 for tile in destinations:
  var risk=Vector2(threats.get(tile,0),flood.get(tile,0.0))
  if risk.x<best_risk.x or (risk.x==best_risk.x and risk.y<best_risk.y) or (risk==best_risk and destinations[tile]<destinations[best]):
   best=tile;best_risk=risk
 if best==origin:return
 var path=game.movement_path(rider,best)
 if path.size()<2:return
 game.Canto.ride_to(game,rider,best)
 events[0].mounted_retreat={"id":rider.id,"path":path}

func apply_plan(game,unit: Dictionary,choice: Dictionary) -> Array:
 var retreat=game.Canto.enemy_budget(game,unit,choice.position) if choice.action=="attack" else 0
 var before_retreat_move=game.movement_allowance(unit) if retreat>0 and game.trials.flags.wounded_movement else 0
 if choice.position!=game.pos(unit) and not game.move_unit(unit,choice.position):return []
 if choice.has("patrol_next"):unit.patrol_next=choice.patrol_next
 unit.alerted=choice.get("alert",false) or unit.get("alerted",false)
 var candidates=game.units.filter(func(other):return other.id==choice.target)
 var target=candidates[0] if not candidates.is_empty() else null
 match choice.action:
  "commander_withdrawal":
   if game.Withdrawal.depart(game,unit):choice.escaped_commander=true;return []
  "chest_raid":
   choice.raid_notice=game.Raids.execute(game,unit)
   if not choice.raid_notice.is_empty():return []
  "supply_raid":
   choice.raid_notice=game.SupplyPosts.execute(game,unit)
   if not choice.raid_notice.is_empty():return []
  "steal_tonic":
   if target!=null and game.Treasure.steal_enemy_tonic(game,unit,target):choice.stolen_tonic=true;return []
  "snuff_signal":
   if game.Fog.snuff(game,unit):choice.signal_snuffed=true;return []
  "erase_ink":
   if game.Winch.enemy_blot(game,unit,choice.ink_site):choice.ink_erased=true;return []
  "lower_drawbridge":
   if game.Winch.enemy_lower(game,unit,choice.gate):choice.lowered_drawbridge=true;return []
  "strike_decoy":
   var tile: Vector2i=game.Decoy.strike(game,unit)
   if tile!=game.Decoy.EMPTY:choice.hit_decoy=tile;return []
  "siege":
   if target!=null:return game.Bells.fire(game,unit,target)
  "breach":
   if not game.Barriers.strike(game,unit,choice.barrier).is_empty():return []
  "attack":
   if target!=null:
    var art=choice.get("use_art",false)
    var events=game.combat(unit,target,art,false,not art and game.Lunge.enemy_wants(game,unit,target))
    if before_retreat_move>0:retreat+=game.movement_allowance(unit)-before_retreat_move
    retreat_after_attack(game,unit,retreat,events)
    return events
  "invoke":
   if target!=null:
    var invocation=game.StaffArts.resolve(game,unit,target,game.pos(target))
    if not invocation.is_empty():
     choice.invocation=invocation
     return []
  "heal":
   if target!=null and game.heal(unit,target):return []
  "tonic":
   if game.use_tonic(unit):return []
 game.wait_unit(unit)
 return []
