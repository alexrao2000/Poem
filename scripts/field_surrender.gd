extends RefCounted
## Accepted terms remove a living enemy from the battle. Impounded equipment
## reaches the wagon on victory. Each safe conduct can identify one reserve.
const PASS="pass"
const ARMS="arms"

static func eligible(foe: Dictionary) -> bool:
 return not foe.has("press_role") and foe.team=="enemy" and not foe.get("boss",false) and not foe.has("parley_id") and foe.hp>0

static func limit(foe: Dictionary) -> int:
 return maxi(1,floori(foe.max_hp/3.0))

static func can_accept(game,actor: Dictionary,foe: Dictionary) -> bool:
 if not game.trials.flags.surrender or actor not in game.units or foe not in game.units:return false
 if actor.team!="player" or not game.can_act(actor) or not eligible(foe) or foe.hp>limit(foe) or game.distance(actor,foe)!=1:return false
 return game.living("player").any(func(ally):return ally.id!=actor.id and game.distance(ally,foe)==1)

static func can_impound(game,foe: Dictionary) -> bool:
 return game.trials.flags.convoy and not game.Supply.stock_item(game,foe.item).is_empty()

static func next_report(game) -> Dictionary:
 var known=[]
 for entry in game.surrenders.values():known.append(entry.get("reserve",""))
 var next={}
 var earliest=INF
 for wave in game.enemy_waves:
  if wave.unit.id in known or not game.reserve_alerted(wave) or not game.Summons.name_for(game,wave).is_empty():continue
  var when=int(game.turn)*2+1 if wave.has("arrival_site") else INF if wave.get("arrive_on_defense",false) else int(wave.turn)*2+int(wave.phase=="enemy")
  if next.is_empty() or when<earliest:
   next=wave;earliest=when
 return next

static func report_line(wave: Dictionary) -> String:
 var when="next enemy phase" if wave.has("arrival_site") else "when the standards are held" if wave.get("arrive_on_defense",false) else "%s phase, turn %d"%[str(wave.phase).capitalize(),int(wave.turn)]
 return "%s · %s · approach (%d, %d)"%[wave.unit.name,when,wave.unit.x,wave.unit.y]

static func reports(game) -> Array:
 var lines=[]
 for entry in game.surrenders.values():
  for wave in game.enemy_waves:
   if wave.unit.id==entry.get("reserve",""):lines.append(wave)
 return lines

static func accept(game,actor: Dictionary,foe: Dictionary,terms: String) -> bool:
 if terms not in [PASS,ARMS] or not can_accept(game,actor,foe):return false
 var entry={"terms":terms}
 if terms==ARMS:
  if not can_impound(game,foe):return false
  entry.kit=game.Supply.record(foe,foe.item)
 else:
  var wave=next_report(game)
  if not wave.is_empty():entry.reserve=wave.unit.id
 game.Treasure.award_keys(game,game.Treasure.held_keys(game,foe))
 game.Raids.recover(game,foe)
 game.surrenders[foe.id]=entry
 game.units.erase(foe)
 actor.acted=true
 game.supports.earn(game,actor)
 var token=story_token(game.chapter,terms)
 if token not in game.story_seen:game.story_seen.append(token)
 return true

static func story_token(chapter: int,terms: String) -> String:
 return "surrender_%d_%s"%[chapter,terms]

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
 if receipts.is_empty():return true
 var level=game.content.chapters[int(data.chapter)]
 var formation=level.enemies+level.get("hard_enemies",[])
 if data.stage!="battle" or receipts.size()>=formation.size():return false
 var reports_seen=[]
 for id in receipts:
  var index=index_of(id,formation);var entry=receipts[id]
  if index<0 or active.has(id) or not entry is Dictionary:return false
  var terms=entry.get("terms","")
  if terms not in [PASS,ARMS] or story_token(int(data.chapter),terms) not in data.get("story_seen",[]):return false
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
