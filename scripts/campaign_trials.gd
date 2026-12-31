extends RefCounted
# Experimental campaign consequences are separate from rendering and core combat.
# Section snapshots exclude this ledger: casualties, purchases, injuries and reset
# pressure survive a rewind. Default settings leave the original campaign intact.

const FLAGS={"enemy_scouting":false,"enemy_search":false,"enemy_order_preview":false,"high_ground":false,"scaled_terrain_recovery":false,"wounded_movement":false,"forecast_rain":false,"forecast_snow":false,"crosswinds":false,"nightfall":false,"class_transfer":false,"limited_promotions":false,"promotion_weapons":false,"variable_growth":false,"camp_experience":false,"camp_drills":false,"camp_sparring":false,"family_traditions":false,"reedwings":false,"field_lessons":false,"field_rallies":false,"command_range":false,"armored_press":false,"battalions":false,"tactical_rewind":false,"route_choices":false,"skill_assignment":false,"flood_surges":false,"steam_vents":false,"ink_seals":false,"siege_bells":false,"barriers":false,"surrender":false,"rally_song":false,"commander_arts":false,"commander_reserves":false,"commander_withdrawal":false,"convoy":false,"fallen_kit":false,"field_armories":false,"enemy_gear":false,"fatigue":false,"rest_draughts":false,"status_staves":false,"staff_accuracy":false,"field_venom":false,"exposing_strikes":false,"disarming_blows":false,"support_strikes":false,"encircle":false,"lunge":false,"handoffs":false,"civilians":false,"combat_arts":false,"art_training":false,"spell_exertion":false,"heavy_weapon_recovery":false,"treasure":false,"enemy_tonic_theft":false,"baggage_theft":false,"chest_raids":false,"supply_raids":false,"evacuation":false,"emergency_evacuation":false,"consecutive":false,"proficiency":false,"forging":false,"local_companies":false,"local_watch":false,"commander_standard":false,"reserve_pause":false,"ally_reserves":false,"summoned_reserves":false,"engine_anchors":false,"field_ferries":false,"contested_signals":false,"single_roll_hits":false,"battle_rhythm":false,"rescue_load":false,"field_stabilize":false,"fog":false,"fog_walls":false,"fog_probe":false,"scouting_reports":false,"canto":false,"enemy_canto":false,"dismount":false,"indoor_dismount":false,"field_talks":false,"staff_arts":false,"partner_guard":false,"guard_meter":false,"weapon_break":false,"elemental_triangle":false,"engineering":false,"paper_runners":false,"ink_blotting":false,"enemy_ink_erasers":false,"enemy_winches":false,"pair_up":false,"enemy_guard_pairs":false,"courier":false,"durability":false,"field_maneuvers":false,"smite":false,"reposition":false,"covered_retreat":false,"interpose":false,"hold_the_line":false,"slip_through":false,"last_ward":false,"renewal":false,"dance":false,"trade_tonics":false,"class_terrain":false,"wrath":false,"vengeance":false,"cavalry_charge":false,"first_draw":false,"find_the_seam":false,"second_wind":false,"long_sight":false,"bow_range_accuracy":false,"sol":false,"pavise":false,"far_guard":false,"measured_guard":false,"quick_volley":false,"section_restarts":false,"reset_pressure":false,"hard_campaign":false,"death_legacies":false,"sacrifice_cost":false}
const SACRIFICE_ATTACK=2
const RECOVERY_HP_PENALTY=4
const RECOVERY_TONICS=1
const SACRIFICE_PARAMETERS={
 "attack":{"label":"Attack bonus","default":SACRIFICE_ATTACK,"maximum":10},
 "hp_penalty":{"label":"Recovery HP penalty","default":RECOVERY_HP_PENALTY,"maximum":20},
 "tonics":{"label":"Recovery tonics","default":RECOVERY_TONICS,"maximum":2},
}
const RETRY_PARAMETERS={
 "max_hp":{"label":"Enemy HP added","default":2,"maximum":5},
 "pow":{"label":"Enemy attack added","default":1,"maximum":3},
 "tonics":{"label":"Enemy tonics spent","default":1,"maximum":2},
 "raider_moves":{"label":"Raider moves added","default":1,"maximum":2},
 "raid_phases":{"label":"Raid phases advanced","default":1,"maximum":2},
}
const ENEMY_TONICS=2
const HARD_BONUS_STATS={"max_hp":"Maximum HP","pow":"Attack","speed":"Speed","defense":"Defense"}
const LEGACY_STOCK=[{"id":"tempered_sword","cost":1,"losses":1},{"id":"war_hammer","cost":2,"losses":2},{"id":"longbow","cost":3,"losses":3},{"id":"rally_lance","cost":2,"losses":2},{"id":"vigil_staff","cost":2,"losses":2}]
const LEGACY_ARRIVALS=[{"id":"faye","losses":1,"job":""},{"id":"noor","losses":3,"job":""}]
var legacy_stock: Array=LEGACY_STOCK
var chapter_hard_bonuses: Dictionary={}
var sacrifice_tuning: Dictionary=resolved_sacrifice_tuning()
var retry_tuning: Dictionary=resolved_retry_tuning()
const SCENE_TITLES={"relief_4":"Relief at the abbey","relief_8":"Relief at the monastery","retreat_0":"Regrouping at Cinderford","retreat_4":"Return to the abbey","retreat_8":"Return to Starfall","volunteer_faye":"Faye answers the call","volunteer_noor":"Noor leaves the observatory","volunteer_maelin":"The hospice road","volunteer_tovin":"The lanes beneath the hedge","memorial_0":"Names in the company book","memorial_4":"The abbey record","memorial_8":"The monastery bell"}
var scenes: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign_trial_scenes.json"))
var scene_titles: Dictionary=SCENE_TITLES
var earned_scenes: Array=[]
var read_scenes: Array=[]
var flags=FLAGS.duplicate()
var release_rules=false
var commit_revision=0
var memorial_losses: Dictionary={}
var pressure=0
var losses: Dictionary={}
var injuries: Dictionary={}
var volunteers: Array=[]
var purchases: Array=[]
var credits=0
var events: Array=[]
var checkpoint: Dictionary={}
var section_starts=PackedInt32Array([0])

static func resolved_sacrifice_tuning(overrides: Dictionary={}) -> Dictionary:
 return resolved_tuning(SACRIFICE_PARAMETERS,overrides)

static func resolved_retry_tuning(overrides: Dictionary={}) -> Dictionary:
 return resolved_tuning(RETRY_PARAMETERS,overrides)

static func resolved_tuning(parameters: Dictionary,overrides: Dictionary) -> Dictionary:
 var tuning={}
 for field in parameters:tuning[field]=int(overrides.get(field,parameters[field].default))
 return tuning

func configure_section_starts(starts: Array,chapter_count: int):
 var configured=PackedInt32Array()
 for start in starts:
  assert(integer(start,0,chapter_count-1),"Each section starts at a chapter index in the campaign")
  assert(configured.is_empty() or start>configured[-1],"Section starts must be in chapter order")
  configured.append(int(start))
 assert(not configured.is_empty() and configured[0]==0,"The opening chapter starts the first section")
 section_starts=configured

func reset():
 flags=FLAGS.duplicate();release_rules=false;commit_revision=0;memorial_losses.clear();pressure=0;losses.clear();injuries.clear();volunteers.clear();purchases.clear();credits=0;events.clear();checkpoint.clear();earned_scenes.clear();read_scenes.clear()

func queue_scene(id: String):
 if scenes.has(id) and id not in earned_scenes:earned_scenes.append(id)

func scene_title(id: String) -> String:
 return scene_titles.get(id,id.replace("_"," ").capitalize())

func next_scene(game) -> Array:
 for id in earned_scenes:
  if id in read_scenes:continue
  read_scenes.append(id)
  if id.begins_with("volunteer_") and id.trim_prefix("volunteer_") in game.lost_ids():continue
  return scene_lines(game,id)
 return []

func scene_lines(game,id: String) -> Array:
 var lines=scenes[id].duplicate(true)
 if not id.begins_with("memorial_"):return lines
 var start=int(id.trim_prefix("memorial_"))
 var names: Array[String]=[]
 var remembered=memorial_losses.merged(losses,true)
 for recruit in game.roster:
  if remembered.has(recruit.id) and section_start(int(remembered[recruit.id]))==start:names.append(recruit.name)
 var insert_at=1
 for offset in range(0,names.size(),4):
  var group=names.slice(offset,offset+4)
  var last=group.pop_back()
  var listed=last if group.is_empty() else ", ".join(group)+" and "+last
  var text="Write down %s. I want the news to come from us."%listed
  if offset>0:text="There is room for %s on this page as well."%listed
  lines.insert(insert_at,{"speaker":"lyra","expression":"concerned","text":text})
  insert_at+=1
 return lines

func section_start(chapter: int) -> int:
 return section_starts[section_index(chapter)]

func section_index(chapter: int) -> int:
 return maxi(0,section_starts.bsearch(chapter,false)-1)

func section_end(chapter: int,chapter_count: int) -> int:
 var next=section_index(chapter)+1
 return section_starts[next]-1 if next<section_starts.size() else chapter_count-1

func log_event(message: String):
 events.append(message)
 if events.size()>64:events.pop_front()

func joined(game,unit: Dictionary) -> bool:
 return int(unit.join)<=game.chapter or unit.id in volunteers

func capture_section(game):
 var start=section_start(game.chapter)
 if not checkpoint.is_empty() and int(checkpoint.chapter)==start:return
 var snapshot=game
 if game.chapter!=start:
  snapshot=game.get_script().new(game.content);snapshot.chapter=start
  snapshot.deployed=snapshot.available().slice(0,int(snapshot.info().deployment)).map(func(unit):return unit.id)
 checkpoint=snapshot.save_data("camp").duplicate(true)
 checkpoint.erase("trials");checkpoint.version=5;checkpoint.units=[];checkpoint.phase="player";checkpoint.turn=1

func records_sacrifice(game,unit: Dictionary) -> bool:
 return flags.sacrifice_cost and int(injuries.get(unit.id,-1))<game.chapter+1

func extends_sacrifice_opening(game,ally: Dictionary) -> bool:
 return sacrifice_tuning.attack>0 and int(ally.get("resolve_until",-1))<game.turn+1

func has_recovery_cost() -> bool:
 return sacrifice_tuning.hp_penalty>0 or sacrifice_tuning.tonics<2

func recovery_health(unit: Dictionary) -> int:
 return maxi(1,int(unit.max_hp)-int(sacrifice_tuning.hp_penalty))

func recovery_supplies(field=false) -> String:
 var count=int(sacrifice_tuning.tonics)
 var noun="field tonic" if field else "tonic"
 return "%s %s%s"%[["no","one","two"][count],noun,"" if count==1 else "s"]

func sacrifice_description() -> String:
 var details=PackedStringArray()
 if has_recovery_cost():
  var recovery="%d HP down, with "%sacrifice_tuning.hp_penalty if sacrifice_tuning.hp_penalty>0 else "with "
  details.append("Returning allies start attempts through the next chapter "+recovery+recovery_supplies()+".")
 if sacrifice_tuning.attack>0:
  details.append("The first fall per recruit in a chapter gives survivors +%d attack through the next player turn."%sacrifice_tuning.attack)
 return " ".join(details) if not details.is_empty() else "All sacrifice effects are set to zero. Returning allies keep both field tonics."

func awards_legacy_credit(game,unit: Dictionary) -> bool:
 return flags.death_legacies and game.permadeath and unit.id!="lyra" and not losses.has(unit.id)

func record_losses(game) -> Dictionary:
 var consequences={}
 for unit in game.units:
  if unit.team!="player" or game.Paper.is_runner(unit) or unit.hp>0 or game.DeathDoor.downed(unit):continue
  if records_sacrifice(game,unit):
   injuries[unit.id]=game.chapter+1
   var opening=false
   if sacrifice_tuning.attack>0:
    for ally in game.standing_company():
     if extends_sacrifice_opening(game,ally):opening=true
     ally.resolve_until=game.turn+1
   var recovering=not game.permadeath and has_recovery_cost()
   if opening or recovering:consequences[unit.id]={"opening":opening,"recovering":recovering}
   var dispatch=unit.name+" bought an opening. Surviving allies gain +%d attack through the next player turn."%sacrifice_tuning.attack if opening else ""
   if recovering:
    var subject=" They" if opening else unit.name
    var health="reduced health and " if sacrifice_tuning.hp_penalty>0 else ""
    dispatch+=subject+" will start deployments during recovery with "+health+recovery_supplies()+"."
   if not dispatch.is_empty():log_event(dispatch)
  if release_rules and game.permadeath and unit.id!="lyra" and not memorial_losses.has(unit.id):
   memorial_losses[unit.id]=game.chapter
   queue_scene("memorial_"+str(section_start(game.chapter)))
   log_event(unit.name+" is remembered in the company book.")
  if not awards_legacy_credit(game,unit):continue
  losses[unit.id]=game.chapter;credits+=1
  var outcome=consequences.get(unit.id,{})
  outcome.legacy_credit=true;consequences[unit.id]=outcome
  queue_scene("memorial_"+str(section_start(game.chapter)))
  log_event(unit.name+" is lost. Their last request brings one legacy supply credit to the company.")
  var volunteer=early_volunteer(game,unit.job)
  if not volunteer.is_empty():outcome.volunteer=volunteer
  for legacy in game.content.legacy_recruits:
   var recruit=legacy.unit
   if legacy.after_loss_job!=unit.job or recruit.id in volunteers:continue
   volunteers.append(recruit.id);game.enlist_legacy_recruit(recruit);queue_scene("volunteer_"+recruit.id)
   outcome.replacement=recruit.name
   log_event(recruit.name+" takes up "+unit.name+"'s work and joins the company.")
 return consequences

func early_volunteer(game,fallen_job: String) -> String:
 var authored=game.content.has("legacy_arrivals")
 for arrival in game.content.get("legacy_arrivals",LEGACY_ARRIVALS):
  if losses.size()<arrival.losses or arrival.id in volunteers:continue
  if not authored and losses.size()!=arrival.losses:continue
  if not arrival.job.is_empty() and arrival.job!=fallen_job:continue
  var index=game.roster.find_custom(func(member):return member.id==arrival.id)
  if index<0:continue
  var recruit=game.roster[index]
  if recruit.get("fallen",false) or joined(game,recruit):continue
  volunteers.append(recruit.id);queue_scene("volunteer_"+recruit.id)
  var arrival_text=" and joins the company." if recruit.join>=game.content.chapters.size() else " and arrives ahead of the planned rendezvous."
  log_event(recruit.name+" answers the company's loss"+arrival_text)
  return recruit.name
 return ""

static func default_hard_bonuses(chapter: int) -> Dictionary:
 return {"max_hp":6+chapter,"pow":2+int(chapter/2),"speed":1+int(chapter/4),"defense":int(chapter/3)}

func enemy_modifiers(chapter: int,pressure_override: int=-1) -> Dictionary:
 var extra=(pressure if pressure_override<0 else clampi(pressure_override,0,10)) if flags.reset_pressure else 0
 var moves=extra*int(retry_tuning.raider_moves)
 var stock=maxi(0,ENEMY_TONICS-extra*int(retry_tuning.tonics)) if flags.reset_pressure else 0
 var modifiers={"max_hp":extra*int(retry_tuning.max_hp),"pow":extra*int(retry_tuning.pow),"speed":0,"defense":0,
  "held_tonics":stock,"raiders_advance":moves>0,"raider_moves":moves,"raid_phases":extra*int(retry_tuning.raid_phases)}
 if flags.hard_campaign and not release_rules:
  var bonuses=chapter_hard_bonuses.get(chapter,default_hard_bonuses(chapter))
  for stat in HARD_BONUS_STATS:modifiers[stat]+=int(bonuses[stat])
 return modifiers

func restart_preview(game) -> Dictionary:
 var chapter=section_start(game.chapter) if flags.section_restarts and game.permadeath else game.chapter
 var next_pressure=mini(10,pressure+1) if flags.reset_pressure else pressure
 return {"chapter":chapter,"pressure":next_pressure,"enemies":enemy_modifiers(chapter,next_pressure)}

func deployment_condition(game,unit: Dictionary,chapter=-1) -> Dictionary:
 var deployment_chapter=game.chapter if chapter<0 else chapter
 var recovering=flags.sacrifice_cost and has_recovery_cost() and not unit.get("fallen",false) and int(injuries.get(unit.id,-1))>=deployment_chapter
 return {"recovering":recovering,"hp":recovery_health(unit) if recovering else int(unit.max_hp),"tonics":int(sacrifice_tuning.tonics) if recovering else 2}

func prepare_battle(game):
 if not flags.reset_pressure and not flags.hard_campaign and not flags.sacrifice_cost:return
 var modifiers=enemy_modifiers(game.chapter)
 for unit in game.units:
  if unit.team=="enemy":
   prepare_enemy(game,unit,modifiers)
  elif unit.team=="player":prepare_player(game,unit)
 for wave in game.enemy_waves:prepare_enemy(game,wave.unit,modifiers)
 if modifiers.raiders_advance:advance_raiders(game,modifiers.raider_moves)

func prepare_player(game,unit: Dictionary):
 var condition=deployment_condition(game,unit)
 if condition.recovering:unit.hp=condition.hp;unit.potions=condition.tonics;unit.recovering=true

func prepare_enemy(game,unit: Dictionary,modifiers: Dictionary):
 if game.Press.part(unit):return
 for key in ["max_hp","pow","speed","defense"]:game.raise_stat(unit,key,modifiers[key])
 unit.hp=unit.max_hp
 if not flags.reset_pressure:return
 unit.held_tonics=modifiers.held_tonics
 if modifiers.held_tonics<ENEMY_TONICS:unit.reset_supplies_spent=ENEMY_TONICS-int(modifiers.held_tonics)
 if unit.boss or unit.has("raider"):return
 if unit.job in ["Corsair","Ranger"] or not game.Raids.holder_order(game,unit).is_empty() or not game.SupplyPosts.holder_order(game,unit).is_empty():
  unit.raider=true

func advance_raiders(game,moves: int):
 var raiders=game.units.filter(func(unit):return unit.get("raider",false))
 var planner=preload("res://scripts/tactics.gd").new()
 var previous=game.phase;game.phase="enemy"
 for step in range(moves):
  var moved=false
  for raider in raiders:
   var choice=planner.plan(game,raider,true)
   if choice.position!=game.pos(raider) and not game.is_defense_tile(choice.position) and game.move_unit(raider,choice.position):
    moved=true
    raider.moved=false;raider.erase("move_origin")
   raider.alerted=true
  # The first round wakes sentries, which may create moves on the next.
  if step>0 and not moved:break
 game.phase=previous

func restart(game) -> bool:
 if game.units.is_empty() or game.completed:return false
 record_losses(game);game.commit_casualties()
 if flags.reset_pressure:
  pressure=mini(10,pressure+1)
  var prepared=enemy_modifiers(game.chapter)
  if pressure==1 and prepared.held_tonics<ENEMY_TONICS and prepared.raiders_advance:
   log_event("The enemy prepares for another attempt: pressure %d/10. Held tonics are spent; raiders advance before deployment."%pressure)
  else:
   log_event("Enemy pressure is %d/10. Each enemy has %d tonics left. Raiders may advance up to %d times before deployment."%[pressure,prepared.held_tonics,prepared.raider_moves])
 if flags.section_restarts and game.permadeath:
  capture_section(game)
  var preserved=to_data();var deaths=game.roster.filter(func(unit):return unit.get("fallen",false)).duplicate(true)
  var permanent=game.permadeath;var actions=game.action_saves;var door=game.death_door
  var run_id=game.run_id
  if game.restore_save(checkpoint)!="camp":return false
  game.trials.from_data(preserved)
  game.permadeath=permanent;game.action_saves=actions;game.death_door=door
  game.run_id=run_id
  for legacy in game.content.legacy_recruits:
   if legacy.unit.id in volunteers:game.enlist_legacy_recruit(legacy.unit)
  for casualty in deaths:
   for recruit in game.roster:
    if recruit.id==casualty.id:recruit.fallen=true;recruit.fallen_chapter=casualty.fallen_chapter;recruit.hp=0
  game.deployed=game.available().slice(0,int(game.info().deployment)).map(func(unit):return unit.id)
  queue_scene("retreat_"+str(game.chapter))
  var message="The company withdraws to the start of section %d. The fallen remain lost."%(section_index(game.chapter)+1)
  if not release_rules:message+=" Enemy preparations and legacy supplies remain."
  log_event(message)
 else:
  if game.permadeath:game.supports.state=game.battle_supports.duplicate(true)
 game.Raids.reset_transit(game)
 game.raid_head_start=0
 game.units.clear();game.enemy_waves.clear();game.turn=1;game.phase="player"
 return true

func arrive(game):
 if not flags.section_restarts or not game.permadeath or not section_starts.has(game.chapter) or game.completed:return
 queue_scene("relief_"+str(game.chapter))
 var authored=game.content.get("section_relief",{}).get(game.chapter,null)
 var names=[]
 for unit in game.roster:
  if unit.get("fallen",false) or unit.join<game.chapter:continue
  var assigned=unit.join<mini(game.chapter+2,game.content.chapters.size()) if authored==null else unit.id in authored and unit.id not in volunteers
  if assigned:
   if unit.id not in volunteers:volunteers.append(unit.id)
   names.append(unit.name)
 if names.size()>4:
  log_event("A new section begins. The company carries its losses forward.")
  for offset in range(0,names.size(),4):
   log_event("Relief columns reach the rally point: "+", ".join(names.slice(offset,offset+4))+".")
 else:
  var relief="" if names.is_empty() else "Relief columns reach the rally point: "+", ".join(names)+". "
  log_event("A new section begins. "+relief+"The company carries its losses forward.")
 if release_rules:relieve_missing_roles(game)

# Count the roles that will actually be available at this rally, including
# regular recruits and those already assigned to a relief column.
func role_relief(game,chapter: int) -> Array:
 if not release_rules or not game.permadeath or not flags.section_restarts or not section_starts.has(chapter):return []
 var available=game.roster.filter(func(member):
  return not member.get("fallen",false) and (int(member.join)<=chapter or member.id in volunteers or member.id in game.content.get("section_relief",{}).get(chapter,[])))
 var arrivals=[]
 for legacy in game.content.legacy_recruits:
  var recruit=legacy.unit
  if recruit.id in volunteers:continue
  var job=legacy.after_loss_job
  if not memorial_losses.keys().any(func(id):return game.recruit_templates[id].job==job):continue
  if available.filter(func(member):return member.job==job).size()>=2:continue
  arrivals.append(recruit)
  available.append(recruit)
 return arrivals

func relieve_missing_roles(game):
 for recruit in role_relief(game,game.chapter):
  volunteers.append(recruit.id)
  game.enlist_legacy_recruit(recruit)
  queue_scene("volunteer_"+recruit.id)
  log_event(recruit.name+" has reached the rally point to help the depleted company.")

func can_buy(game,id: String) -> bool:
 if not flags.death_legacies or not game.permadeath or id in purchases:return false
 for stock in legacy_stock:
  if stock.id==id and losses.size()>=stock.losses and credits>=stock.cost:
   return stock.get("legacy_only",false) or game.equipment.any(func(item):return item.id==id and int(item.unlock)>game.chapter)
 return false

func legacy_only(id: String) -> bool:
 return legacy_stock.any(func(stock):return stock.id==id and stock.get("legacy_only",false))

func buy(game,id: String) -> bool:
 if not can_buy(game,id):return false
 var stock=legacy_stock.filter(func(entry):return entry.id==id)[0]
 credits-=stock.cost;purchases.append(id);log_event("Legacy supplies secured: "+game.equipment.filter(func(item):return item.id==id)[0].name)
 return true

func to_data() -> Dictionary:
 var data={"earned_scenes":earned_scenes.duplicate(),"read_scenes":read_scenes.duplicate(),"flags":flags.duplicate(),"pressure":pressure,"losses":losses.duplicate(),"injuries":injuries.duplicate(),"volunteers":volunteers.duplicate(),"purchases":purchases.duplicate(),"credits":credits,"events":events.duplicate(),"checkpoint":checkpoint.duplicate(true)}
 if release_rules:data.release_rules=true
 if commit_revision>0:data.commit_revision=commit_revision
 if not memorial_losses.is_empty():data.memorial_losses=memorial_losses.duplicate()
 return data

func from_data(data: Dictionary):
 reset()
 if data.is_empty():return
 release_rules=data.get("release_rules",false)
 commit_revision=int(data.get("commit_revision",0))
 memorial_losses=data.get("memorial_losses",{}).duplicate()
 for id in memorial_losses:memorial_losses[id]=int(memorial_losses[id])
 earned_scenes=data.get("earned_scenes",[]).duplicate();read_scenes=data.get("read_scenes",[]).duplicate()
 flags.merge(data.flags,true);pressure=int(data.pressure);losses=data.losses.duplicate();injuries=data.injuries.duplicate();volunteers=data.volunteers.duplicate();purchases=data.purchases.duplicate();credits=int(data.credits);events=data.events.duplicate();checkpoint=data.checkpoint.duplicate(true)

func valid(game,data) -> bool:
 if not data is Dictionary:return false
 if data.is_empty():return true
 for key in ["flags","pressure","losses","injuries","volunteers","purchases","credits","events","checkpoint"]:
  if not data.has(key):return false
 if not data.flags is Dictionary or not data.flags.keys().all(func(key):return FLAGS.has(key)):return false
 for key in FLAGS:
  if not data.flags.get(key,false if key in preload("res://scripts/campaign_settings.gd").OPTIONAL else null) is bool:return false
 for key in ["pressure","credits"]:
  if not integer(data[key],0,10 if key=="pressure" else game.recruit_templates.size()):return false
 var ids=game.recruit_templates.keys()
 for key in ["losses","injuries"]:
  if not data[key] is Dictionary or data[key].size()>ids.size():return false
  for id in data[key]:
   var last_chapter=game.content.chapters.size()-(1 if key=="losses" else 0)
   if id not in ids or not integer(data[key][id],0,last_chapter):return false
 if not data.get("release_rules",false) is bool:return false
 if not integer(data.get("commit_revision",0),0,9007199254740990):return false
 var memories=data.get("memorial_losses",{})
 if not memories is Dictionary or memories.size()>ids.size():return false
 for id in memories:
  if id not in ids or id=="lyra" or not integer(memories[id],0,game.content.chapters.size()-1):return false
 if data.losses.has("lyra"):return false
 for key in ["volunteers","purchases"]:
  if not data[key] is Array or data[key].size()>ids.size():return false
  var seen=[]
  for id in data[key]:
   if not id is String or id in seen:return false
   if id not in (ids if key=="volunteers" else legacy_stock.map(func(stock):return stock.id)):return false
   seen.append(id)
 for legacy in game.content.legacy_recruits:
  if legacy.unit.id in data.volunteers:
   var recorded=data.losses.merged(memories,true)
   var qualifying=recorded.keys().any(func(id):return id!=legacy.unit.id and game.recruit_templates[id].job==legacy.after_loss_job)
   if not qualifying:return false
 var spent=0
 for id in data.purchases:
  var stock=legacy_stock.filter(func(item):return item.id==id)[0]
  if data.losses.size()<stock.losses:return false
  spent+=stock.cost
 if data.credits+spent!=data.losses.size():return false
 if not data.events is Array or data.events.size()>64:return false
 for event in data.events:
  if not event is String or event.length()>500:return false
 for key in ["earned_scenes","read_scenes"]:
  var entries=data.get(key,[])
  if not entries is Array or entries.size()>scenes.size():return false
  var seen=[]
  for id in entries:
   if not id is String or not scenes.has(id) or id in seen:return false
   if key=="read_scenes" and id not in data.get("earned_scenes",[]):return false
   seen.append(id)
 if not data.checkpoint is Dictionary:return false
 if not data.checkpoint.is_empty():
  if data.checkpoint.has("trials") or not game.valid_save(data.checkpoint):return false
  if data.checkpoint.stage!="camp" or not data.checkpoint.units.is_empty() or not section_starts.has(int(data.checkpoint.chapter)):return false
 return true

func integer(value,minimum: int,maximum: int) -> bool:
 return (value is int or value is float) and is_finite(float(value)) and value==int(value) and value>=minimum and value<=maximum
