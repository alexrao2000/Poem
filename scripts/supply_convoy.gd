extends RefCounted
## Unclaimed issues appear when the chapter unlocks the item. Returned copies
## carry their own remaining uses and smithwork. Basic gear is always at hand.
const CAPACITY=3

static func stock_item(game,id: String) -> Dictionary:
 for item in game.equipment:
  if item.id==id and game.DEFAULT_ITEMS[item.kind]!=id:return item
 return {}

static func pack(game,unit: Dictionary) -> Array:
 var ids=unit.get("pack",[]).duplicate()
 var current=unit.get("item","")
 if not current.is_empty() and current!=game.DEFAULT_ITEMS.get(unit.weapon,"") and current not in ids:ids.append(current)
 for key in ["weapon_uses","forge_levels"]:
  for id in unit.get(key,{}):
   if id not in game.DEFAULT_ITEMS.values() and id not in ids:ids.append(id)
 return ids

static func owns(game,unit: Dictionary,id: String) -> bool:
 return game.weapon_families(unit).any(func(kind):return game.DEFAULT_ITEMS[kind]==id) or id in pack(game,unit)

static func record(unit: Dictionary,id: String) -> Dictionary:
 var copy={"id":id}
 if unit.get("weapon_uses",{}).has(id):copy.uses=int(unit.weapon_uses[id])
 if unit.get("forge_levels",{}).has(id):copy.forge=int(unit.forge_levels[id])
 return copy

static func remove(game,unit: Dictionary,id: String):
 var ids=pack(game,unit);ids.erase(id);unit.pack=ids
 for key in ["weapon_uses","forge_levels"]:
  if unit.has(key):unit[key].erase(id)
 if unit.item==id:
  unit.item=game.DEFAULT_ITEMS[unit.weapon];game.normalize_equipment(unit)

static func add(game,unit: Dictionary,copy: Dictionary):
 var ids=pack(game,unit);ids.append(copy.id);unit.pack=ids
 if copy.has("uses"):
  if not unit.has("weapon_uses"):unit.weapon_uses={}
  unit.weapon_uses[copy.id]=mini(int(copy.uses),game.Wear.capacity(game,stock_item(game,copy.id)))
 if copy.has("forge"):
  if not unit.has("forge_levels"):unit.forge_levels={}
  unit.forge_levels[copy.id]=copy.forge

static func available(game) -> Array:
 var choices=[]
 for i in game.convoy.get("stored",[]).size():
  choices.append({"slot":i,"copy":game.convoy.stored[i]})
 for item in game.equipment:
  if game.DEFAULT_ITEMS[item.kind]==item.id or not game.item_accessible(item) or item.id in game.convoy.get("issued",[]):continue
  choices.append({"slot":-1,"copy":{"id":item.id}})
 return choices

static func camp_access(game,unit: Dictionary) -> bool:
 return game.trials.flags.convoy and unit in game.roster and game.trials.joined(game,unit) and not unit.get("fallen",false)

static func withdraw(game,unit: Dictionary,slot: int,copy: Dictionary) -> bool:
 if not camp_access(game,unit) or not copy.has("id"):return false
 var ids=pack(game,unit)
 if ids.size()>=CAPACITY or copy.id in ids:return false
 if not available(game).any(func(choice):return choice.slot==slot and choice.copy==copy):return false
 if slot==-1:
  if not game.convoy.has("issued"):game.convoy.issued=[]
  game.convoy.issued.append(copy.id)
 else:game.convoy.stored.remove_at(slot)
 add(game,unit,copy)
 return true

static func deposit(game,unit: Dictionary,id: String) -> bool:
 if not camp_access(game,unit) or id not in pack(game,unit):return false
 if not game.convoy.has("stored"):game.convoy.stored=[]
 game.convoy.stored.append(record(unit,id));remove(game,unit,id)
 return true

static func fallen_kits(game) -> Array[Dictionary]:
 var recovered: Array[Dictionary]=[]
 if not game.trials.flags.fallen_kit or not game.trials.flags.convoy or not game.permadeath:return recovered
 if game.Evac.completed(game) or game.result()!="victory":return recovered
 for unit in game.units:
  if unit.team!="player" or unit.hp>0 or game.Paper.is_runner(unit) or game.DeathDoor.downed(unit):continue
  var items: Array[Dictionary]=[]
  for id in pack(game,unit):
   if not stock_item(game,id).is_empty():items.append(record(unit,id))
  if not items.is_empty():recovered.append({"unit":unit,"items":items})
 return recovered

static func settle_fallen_kits(game):
 for recovery in fallen_kits(game):
  var unit: Dictionary=recovery.unit
  game.convoy.get_or_add("stored",[]).append_array(recovery.items)
  for copy in recovery.items:remove(game,unit,copy.id)

static func combine_preview(game,unit: Dictionary,slot: int,donor: Dictionary) -> Dictionary:
 if not game.trials.flags.durability or not camp_access(game,unit):return {}
 var stored=game.convoy.get("stored",[])
 if slot<0 or slot>=stored.size() or stored[slot]!=donor or donor.has("forge"):return {}
 var item=stock_item(game,donor.id)
 if item.is_empty() or donor.id not in pack(game,unit):return {}
 var capacity=game.Wear.capacity(game,item)
 var carried=game.Wear.remaining(game,unit,item)
 var spare=mini(capacity,int(donor.get("uses",capacity)))
 var result=mini(capacity,carried+spare)
 if result<=carried:return {}
 return {"carried":carried,"spare":spare,"result":result,"capacity":capacity,"surplus":carried+spare-result}

static func combine(game,unit: Dictionary,slot: int,donor: Dictionary,expected: Dictionary) -> bool:
 var current=combine_preview(game,unit,slot,donor)
 if current.is_empty() or current!=expected:return false
 unit.weapon_uses[donor.id]=current.result
 game.convoy.stored.remove_at(slot)
 return true

static func can_trade(game,actor: Dictionary,ally: Dictionary) -> bool:
 return game.trials.flags.convoy and actor in game.units and ally in game.units and not game.Paper.is_runner(actor) and not game.Paper.is_runner(ally) and game.can_act(actor) and actor.team=="player" and ally.team==actor.team and ally.hp>0 and ally.get("carried_by","").is_empty() and game.distance(actor,ally)==1

static func options(game,actor: Dictionary,ally: Dictionary) -> Array:
 var swaps=[]
 if not can_trade(game,actor,ally):return swaps
 var left=pack(game,actor);var right=pack(game,ally)
 for give in [""]+left:
  for take in [""]+right:
   if give==take:
    if give.is_empty() or record(actor,give)==record(ally,take):continue
   elif give in right or take in left:continue
   if (give.is_empty() and left.size()>=CAPACITY) or (take.is_empty() and right.size()>=CAPACITY):continue
   swaps.append({"give":give,"take":take})
 return swaps

static func trade(game,actor: Dictionary,ally: Dictionary,give: String,take: String) -> bool:
 if {"give":give,"take":take} not in options(game,actor,ally):return false
 var left=record(actor,give);var right=record(ally,take)
 var keep_left=give==take and actor.item==give
 var keep_right=give==take and ally.item==take
 if not give.is_empty():remove(game,actor,give)
 if not take.is_empty():remove(game,ally,take)
 if not give.is_empty():add(game,ally,left)
 if not take.is_empty():add(game,actor,right)
 if keep_left:actor.item=give;game.normalize_equipment(actor)
 if keep_right:ally.item=take;game.normalize_equipment(ally)
 actor.acted=true;game.supports.earn(game,actor)
 return true

static func field_equipment_enabled(game,unit: Dictionary) -> bool:
 return game.trials.flags.convoy or unit.has("secondary_weapon")

static func field_items(game,unit: Dictionary) -> Array:
 if game.trials.flags.convoy:
  return game.weapon_families(unit).map(func(kind):return game.DEFAULT_ITEMS[kind])+pack(game,unit)
 return game.equipment.filter(func(item):return game.can_wield(unit,item.kind) and game.item_accessible(item)).map(func(item):return item.id)

static func equip_field(game,unit: Dictionary,id: String) -> bool:
 if not field_equipment_enabled(game,unit) or unit not in game.units or unit.team!="player" or not game.can_act(unit) or unit.item==id:return false
 return game.ready_equipment(unit,id)

static func forecast_weapons(game,unit: Dictionary,foe: Dictionary) -> Array[String]:
 var choices: Array[String]=[]
 if not field_equipment_enabled(game,unit) or unit.team!="player" or not game.can_act(unit):return choices
 var carried=field_items(game,unit)
 var fighter=unit.duplicate()
 for item in game.equipment:
  if item.id not in carried or not game.can_wield(unit,item.kind) or not game.Workshop.trained(game,unit,item):continue
  fighter.item=item.id;fighter.weapon=item.kind
  if game.can_attack(fighter,foe):choices.append(item.id)
 return choices

static func item_label(game,copy: Dictionary) -> String:
 for item in game.equipment:
  if item.id!=copy.id:continue
  var label=str(item.name)
  if copy.has("forge"):label+=" +%d"%int(copy.forge)
  var maximum=game.Wear.capacity(game,item)
  if game.trials.flags.durability and maximum>0:label+=" · %d/%d uses"%[mini(maximum,int(copy.get("uses",maximum))),maximum]
  return label
 return ""

static func valid_pack(game,unit: Dictionary) -> bool:
 if not unit.has("pack"):return true
 if unit.get("team","player")!="player" or game.Paper.is_runner(unit) or not unit.pack is Array or unit.pack.size()>game.equipment.size():return false
 var seen={}
 for id in unit.pack:
  if not id is String or stock_item(game,id).is_empty() or seen.has(id):return false
  seen[id]=true
 return true

static func valid_stock(game,stock) -> bool:
 if not stock is Dictionary:return false
 var issued=stock.get("issued",[]);var stored=stock.get("stored",[])
 if not issued is Array or issued.size()>game.equipment.size() or not stored is Array:return false
 var max_stored=(game.recruit_templates.size()+1)*game.equipment.size()
 if stored.size()>max_stored:
  for level in game.content.chapters:max_stored+=level.enemies.size()+level.get("hard_enemies",[]).size()
  if stored.size()>max_stored:return false
 var seen={}
 for id in issued:
  if not id is String or seen.has(id) or stock_item(game,id).is_empty():return false
  seen[id]=true
 for copy in stored:
  if not copy is Dictionary or not copy.get("id") is String:return false
  var item=stock_item(game,copy.id)
  if item.is_empty():return false
  if copy.has("uses") and not game.trials.integer(copy.uses,0,game.Wear.catalog_capacity(game,item)):return false
  if copy.has("forge") and not game.trials.integer(copy.forge,1,game.Workshop.MAX_FORGE):return false
 return true
