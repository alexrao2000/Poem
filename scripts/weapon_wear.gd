extends RefCounted
## Each recruit owns one working copy of each issued item. Basic equipment
## remains available when an advanced weapon or staff needs the camp smith.
static func capacity(game,item: Dictionary) -> int:
 var maximum=catalog_capacity(game,item)
 if maximum<0 or game is Script or not game.trials.release_rules:return maximum
 return mini(maximum,int(game.StaffArts.RELEASE_STAVES.get(item.id,{}).get("uses",maximum)))

static func catalog_capacity(game,item: Dictionary) -> int:
 if game.DEFAULT_ITEMS.get(item.kind)==item.id:return -1
 if item.has("uses"):return int(item.uses)
 if item.kind=="staff":return 8
 if item.kind=="magic" or int(item.max_range)>=2:return 12
 return 18

static func remaining(game,unit: Dictionary,item: Dictionary) -> int:
 var maximum=capacity(game,item)
 return mini(maximum,int(unit.get("weapon_uses",{}).get(item.id,maximum))) if maximum>0 else -1

static func usable(game,unit: Dictionary,uses=1) -> bool:
 if not game.trials.flags.durability:return true
 var available=remaining(game,unit,game.item_for(unit))
 return available<0 or available>=uses

static func spend(game,unit: Dictionary,uses: int=1):
 if not game.trials.flags.durability:return
 var item=game.item_for(unit)
 var available=remaining(game,unit,item)
 if available<=0:return
 if not unit.has("weapon_uses"):unit.weapon_uses={}
 unit.weapon_uses[item.id]=maxi(0,available-uses)

static func draw_spare(game,unit: Dictionary):
 if usable(game,unit):return
 unit.item=game.DEFAULT_ITEMS[unit.weapon]
 game.normalize_equipment(unit)

static func can_repair(game,unit: Dictionary,item: Dictionary) -> bool:
 if not game.trials.flags.durability or unit.get("last_repair",-1)==game.chapter:return false
 return game.roster.has(unit) and game.trials.joined(game,unit) and not unit.get("fallen",false) and game.can_wield(unit,item.kind) and remaining(game,unit,item)<capacity(game,item)

static func repair(game,unit: Dictionary,item: Dictionary) -> bool:
 if not can_repair(game,unit,item):return false
 if game.trials.flags.convoy:unit.pack=game.Supply.pack(game,unit)
 unit.weapon_uses.erase(item.id)
 unit.last_repair=game.chapter
 return true

static func description(game,unit: Dictionary,item: Dictionary) -> String:
 var available=remaining(game,unit,item)
 return "%d/%d uses"%[available,capacity(game,item)] if available>=0 else "Unlimited uses"

static func valid(game,unit: Dictionary) -> bool:
 if unit.has("last_repair") and not game.trials.integer(unit.last_repair,0,game.content.chapters.size()-1):return false
 if not unit.has("weapon_uses"):return true
 if not unit.weapon_uses is Dictionary or unit.weapon_uses.size()>game.equipment.size():return false
 for id in unit.weapon_uses:
  var index=game.equipment.find_custom(func(item):return item.id==id and (game.can_wield(unit,item.kind) or id in unit.get("pack",[])))
  if index<0 or not game.trials.integer(unit.weapon_uses[id],0,catalog_capacity(game,game.equipment[index])):return false
 return true
