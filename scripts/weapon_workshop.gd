extends RefCounted
## A recruit's weapon experience and smith's work belong to their own copy.
## Ingot income follows chapter progress. Replaying a chapter cannot farm it.
const GRADES=["E","D","C","B","A","S"]
const THRESHOLDS=[0,4,10,20,35,55]
const MAX_FORGE=3

static func points(unit: Dictionary,kind="") -> int:
 if kind.is_empty():kind=unit.get("weapon","")
 if unit.get("secondary_weapon")==kind:return int(unit.get("secondary_exp",0))
 var base=mini(20,maxi(0,int(unit.get("join",0)))*2)
 if unit.get("class_transfer",{}).get("changed_weapon",false):base=0
 return mini(55,base+int(unit.get("weapon_exp",0)))

static func rank(unit: Dictionary,kind="") -> int:
 var result=0
 var experience=points(unit,kind)
 for grade in range(1,GRADES.size()):
  if experience>=THRESHOLDS[grade]:result=grade
 return result

static func requirement(item: Dictionary) -> int:
 if item.has("required_rank"):return int(item.required_rank)
 if item.unlock>=7:return 3
 if item.unlock>=4:return 2
 if item.unlock>=2:return 1
 return 0

static func trained(game,unit: Dictionary,item: Dictionary) -> bool:
 return not game.trials.flags.proficiency or unit.get("item","")==item.id or rank(unit,item.kind)>=requirement(item)

static func tracks_practice(game,kind: String) -> bool:
 return game.trials.flags.proficiency or (game.trials.flags.art_training and kind!="staff")

static func practice(game,unit: Dictionary):
 if not tracks_practice(game,unit.weapon) or unit.get("team","player")!="player" or points(unit)>=55:return
 var field="secondary_exp" if unit.get("secondary_weapon")==unit.weapon else "weapon_exp"
 unit[field]=int(unit.get(field,0))+1

static func accuracy(game,unit: Dictionary) -> int:
 return 2*rank(unit) if game.trials.flags.proficiency and unit.get("team","player")=="player" else 0

static func progress_label(unit: Dictionary,kind="",show_bonus=true) -> String:
 if kind.is_empty():kind=unit.weapon
 var grade=rank(unit,kind);var family=kind.capitalize()
 if grade+1>=GRADES.size():
  var detail="+2 healing" if kind=="staff" else "+10 hit"
  return "%s rank S · %s"%[family,detail] if show_bonus else "%s rank S"%family
 return "%s rank %s · %d/%d toward %s"%[family,GRADES[grade],points(unit,kind),THRESHOLDS[grade+1],GRADES[grade+1]]

static func ingots(game) -> int:
 var spent=0
 for member in game.roster:
  for value in member.get("forge_levels",{}).values():
   var tier=int(value)
   spent+=int(tier*(tier+1)/2)
 for copy in game.convoy.get("stored",[]):
  var level=int(copy.get("forge",0))
  spent+=int(level*(level+1)/2)
 var local_stages=game.Forks.local_fronts(game).filter(func(index):return index<game.chapter).size()
 return maxi(0,2+game.chapter-local_stages+game.Treasure.bonus_ingots(game)+game.Sparring.ingot_balance(game)-spent-game.Armory.spent_ingots(game))

static func tier(unit: Dictionary,item: Dictionary) -> int:
 return int(unit.get("forge_levels",{}).get(item.id,0))

static func adjusted(game,unit: Dictionary,item: Dictionary) -> Dictionary:
 if not game.trials.flags.forging:return item
 var level=tier(unit,item)
 if level==0:return item
 var result=item.duplicate()
 result.name="%s +%d"%[item.name,level]
 if item.kind=="staff":result.heal+=level
 else:result.might+=level;result.hit+=2*level
 return result

static func can_forge(game,unit: Dictionary,item: Dictionary) -> bool:
 if not game.trials.flags.forging or unit not in game.roster or unit.get("fallen",false) or not game.trials.joined(game,unit):return false
 if not game.can_wield(unit,item.kind) or not game.equipment_available(unit,item) or not trained(game,unit,item):return false
 var level=tier(unit,item)
 return level<MAX_FORGE and ingots(game)>=level+1

static func forge(game,unit: Dictionary,id: String) -> bool:
 var index=game.equipment.find_custom(func(item):return item.id==id)
 if index<0:return false
 var item=game.equipment[index]
 if not can_forge(game,unit,item):return false
 if not unit.has("forge_levels"):unit.forge_levels={}
 unit.forge_levels[id]=tier(unit,item)+1
 return true

static func valid(game,unit: Dictionary) -> bool:
 if unit.has("weapon_exp") and not game.trials.integer(unit.weapon_exp,0,55):return false
 if unit.has("secondary_exp") and (not unit.has("secondary_weapon") or not game.trials.integer(unit.secondary_exp,0,55)):return false
 if not unit.has("forge_levels"):return true
 if not unit.forge_levels is Dictionary or unit.forge_levels.size()>game.equipment.size():return false
 var former_basic=""
 if unit.has("class_transfer"):
  var original=game.recruit_templates.get(unit.id,{})
  former_basic=game.DEFAULT_ITEMS.get(original.get("weapon",""),"")
 for id in unit.forge_levels:
  if not game.trials.integer(unit.forge_levels[id],1,MAX_FORGE):return false
  if not game.equipment.any(func(item):return item.id==id and (game.can_wield(unit,item.kind) or id in unit.get("pack",[]) or id==former_basic)):return false
 return true
