extends RefCounted
## Accepted terms remove a living enemy from the battle. Impounded equipment
## reaches the wagon on victory. Each safe conduct can identify one reserve.
const PASS="pass"
const ARMS="arms"
const TRUCE="truce"
const NAMED_PASS="@safe_conduct_"
const PASS_KEY="safe_conduct_event"
const TERMS_LINE="surrender_line"
const MAX_TERMS_LINE=180

static func supports_truce(level: Dictionary) -> bool:
 var formation=level.get("enemies",[])
 return level.get("objective")=="seize" and level.get("hold_enemy_phase",false) and not formation.is_empty() and not formation.any(func(foe):return foe.get("co_commander",false))

static func truce_ready(level: Dictionary,seen: Array) -> bool:
 var order=level.get("commander_truce",{})
 return not order.is_empty() and (order.token in seen)==order.seen

static func can_truce(game,actor: Dictionary,foe: Dictionary) -> bool:
 if not game.trials.flags.surrender or not truce_ready(game.info(),game.story_seen):return false
 if actor not in game.units or actor.team!="player" or game.Paper.is_runner(actor) or not game.can_act(actor):return false
 if foe not in game.units or foe.id!="enemy_0" or foe.team!="enemy" or not foe.get("boss",false) or foe.hp<=0:return false
 if not game.Fog.known(game,game.pos(foe)) or game.distance(actor,foe)!=1:return false
 var standards=game.capture_tiles()
 return not standards.is_empty() and standards.all(game.ally_holds_standard)

static func eligible(foe: Dictionary) -> bool:
 return not foe.has("press_role") and foe.team=="enemy" and not foe.get("boss",false) and not foe.has("parley_id") and foe.hp>0

static func limit(foe: Dictionary) -> int:
 return maxi(1,floori(foe.max_hp/3.0))

static func can_accept(game,actor: Dictionary,foe: Dictionary) -> bool:
 if not game.trials.flags.surrender or actor not in game.units or foe not in game.units:return false
 if actor.team!="player" or game.Paper.is_runner(actor) or not game.can_act(actor) or not eligible(foe) or foe.hp>limit(foe) or game.distance(actor,foe)!=1:return false
 return game.standing_company().any(func(ally):return ally.id!=actor.id and game.distance(ally,foe)==1)

static func can_impound(game,foe: Dictionary) -> bool:
 return game.trials.flags.convoy and not game.Supply.stock_item(game,foe.item).is_empty()

static func next_report(game) -> Dictionary:
 var known=[]
 for entry in game.surrenders.values():known.append(entry.get("reserve",""))
 var next={}
 var earliest=INF
 for wave in game.enemy_waves:
  if wave.unit.id in known or not game.reserve_alerted(wave) or not game.Summons.name_for(game,wave).is_empty():continue
  var when=int(game.turn)*2+1 if game.reserve_site_triggered(wave) else INF if wave.get("arrive_on_defense",false) else int(wave.turn)*2+int(wave.phase=="enemy")
  if next.is_empty() or when<earliest:
   next=wave;earliest=when
 return next

static func report_arrival(wave: Dictionary,game=null) -> String:
 var when="crossing or enemy phase %d"%wave.turn if wave.get("arrival_on_schedule",false) else "next enemy phase" if wave.has("arrival_site") else "when the standards are held" if wave.get("arrive_on_defense",false) else "%s phase, turn %d"%[str(wave.phase).capitalize(),int(wave.turn)]
 if game!=null and wave.get("arrival_on_schedule",false) and game.reserve_signal(game.info(),wave.arrival_site):
  if game.reserve_site_triggered(wave):when="next enemy phase"
  elif game.Fog.active(game):when="shutter signal or enemy phase %d"%wave.turn
  else:when="enemy phase %d"%wave.turn
 return when

static func report_line(wave: Dictionary,game=null) -> String:
 return "%s · %s · approach (%d, %d)"%[wave.unit.name,report_arrival(wave,game),wave.unit.x,wave.unit.y]

static func reports(game) -> Array:
 var lines=[]
 for entry in game.surrenders.values():
  for wave in game.enemy_waves:
   if wave.unit.id==entry.get("reserve",""):lines.append(wave)
 return lines

static func accept(game,actor: Dictionary,foe: Dictionary,terms: String) -> bool:
 if terms==TRUCE:
  if not can_truce(game,actor,foe):return false
 elif terms not in [PASS,ARMS] or not can_accept(game,actor,foe):return false
 var entry={"terms":terms}
 if terms==ARMS:
  if not can_impound(game,foe):return false
  entry.kit=game.Supply.record(foe,foe.item)
 elif terms==PASS:
  var wave=next_report(game)
  if not wave.is_empty():entry.reserve=wave.unit.id
 game.Treasure.award_keys(game,game.Treasure.held_keys(game,foe))
 game.Raids.recover(game,foe)
 game.surrenders[foe.id]=entry
 game.units.erase(foe)
 game.DeathDoor.release_passenger(game,foe)
 actor.acted=true
 game.supports.earn(game,actor)
 var token=story_token(game.chapter,terms)
 if token not in game.story_seen:game.story_seen.append(token)
 if terms==PASS:record_named_pass(game,foe.id)
 return true

static func story_token(chapter: int,terms: String) -> String:
 return "surrender_%d_%s"%[chapter,terms]

static func named_pass_token(chapter: int,key: String) -> String:
 return story_token(chapter,PASS)+"_"+key

static func named_passes(level: Dictionary) -> Dictionary:
 var tags={}
 for foe in level.get("enemies",[])+level.get("hard_enemies",[]):
  if foe.has(PASS_KEY):tags[foe[PASS_KEY]]=foe.get("name",foe[PASS_KEY].capitalize())
 return tags

static func authored_enemy(level: Dictionary,foe_id: String) -> Dictionary:
 var formation=level.enemies+level.get("hard_enemies",[])
 var position=index_of(foe_id,formation)
 return formation[position] if position>=0 else {}

static func record_named_pass(game,foe_id: String):
 var foe=authored_enemy(game.info(),foe_id)
 if not foe.has(PASS_KEY):return
 var token=named_pass_token(game.chapter,foe[PASS_KEY])
 if token not in game.story_seen:game.story_seen.append(token)

static func settle(game):
 if game.surrenders.is_empty():return
 var won=game.result()=="victory"
 for entry in game.surrenders.values():
  if won and entry.has("kit"):
   if not game.convoy.has("stored"):game.convoy.stored=[]
   game.convoy.stored.append(entry.kit.duplicate())
 game.surrenders.clear()

static func index_of(id,formation: Array) -> int:
 if not id is String or not id.begins_with("enemy_"):return -1
 var index=int(id.trim_prefix("enemy_"))
 return index if index>0 and index<formation.size() and id=="enemy_"+str(index) else -1

static func valid(game,data: Dictionary,active: Dictionary) -> bool:
 var receipts=data.get("surrenders",{})
 if not receipts is Dictionary:return false
 var level=game.content.chapters[int(data.chapter)]
 var seen=data.get("story_seen",[])
 var has_truce=story_token(int(data.chapter),TRUCE) in seen
 if data.stage=="battle" and has_truce!=(receipts.get("enemy_0",{})=={"terms":TRUCE}):return false
 var formation=level.enemies+level.get("hard_enemies",[])
 if data.stage=="battle":
  for index in formation.size():
   var key=formation[index].get(PASS_KEY,"")
   if key.is_empty() or named_pass_token(int(data.chapter),key) not in seen:continue
   var receipt=receipts.get("enemy_%d"%index)
   if not receipt is Dictionary or receipt.get("terms")!=PASS:return false
 if receipts.is_empty():return true
 if data.stage!="battle" or receipts.size()>formation.size()-int(not has_truce):return false
 var reports_seen=[]
 for id in receipts:
  var index=index_of(id,formation);var entry=receipts[id]
  if id=="enemy_0" and entry=={"terms":TRUCE}:
   if active.has(id) or not truce_ready(level,seen):return false
   continue
  if index<0 or active.has(id) or not entry is Dictionary:return false
  var terms=entry.get("terms","")
  if terms not in [PASS,ARMS] or story_token(int(data.chapter),terms) not in seen:return false
  if terms==ARMS:
   var kit=entry.get("kit")
   var previous=game.content.get("previous_enemy_items",{}).get(int(data.chapter),{}).get(id,[])
   var allowed=previous+[formation[index].get("item","")]
   if entry.size()!=2 or not kit is Dictionary or kit.has("forge") or kit.get("id","") not in allowed:return false
   if not game.Supply.valid_stock(game,{"stored":[kit]}):return false
  else:
   if entry.size()!=1+int(entry.has("reserve")):return false
   if entry.has("reserve"):
    var other=index_of(entry.reserve,formation)
    if other<0 or other==index or entry.reserve in reports_seen or not game.delayed_enemy(formation[other]):return false
    reports_seen.append(entry.reserve)
  for wave in data.get("enemy_waves",[]):
   if wave.unit.id==id:return false
 return true
