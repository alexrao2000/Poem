extends RefCounted
## A marked foe leaves a spare or their issued gear on victory. Defeated foes
## stay in the battle save, keeping the history of any equipment they used.

const EVENT="@recovered_gear"
const TAKEN="packed_gear_taken"
const EQUIPPED="@equipped"

static func enabled(game) -> bool:
 return game.trials.flags.enemy_gear and game.trials.flags.convoy

static func token(chapter: int) -> String:
 return "recovered_gear_%d"%chapter

static func theft_token(chapter: int) -> String:
 return "stolen_baggage_%d"%chapter

static func has_carriers(level: Dictionary) -> bool:
 return (level.get("enemies",[])+level.get("hard_enemies",[])).any(func(foe):return foe.has("packed_gear"))

static func item_for(game,unit: Dictionary) -> Dictionary:
 if not enabled(game) or unit.get(TAKEN,false) or unit.team!="enemy" or unit.has("press_role") and not unit.get("boss",false):return {}
 var index_text: String=unit.id.trim_prefix("enemy_")
 if index_text==unit.id or not index_text.is_valid_int():return {}
 var index=int(index_text)
 var formation: Array=game.info().enemies+game.info().get("hard_enemies",[])
 if index<0 or index>=formation.size():return {}
 var entry: Dictionary=formation[index]
 var name: String=entry.get("name","")
 if index>0 and not name.is_empty() and name!=unit.name:return {}
 var reward: String=entry.get("packed_gear","")
 if reward!=EQUIPPED:return game.Supply.stock_item(game,reward)
 var id: String=entry.get("item","")
 if unit.item!=id and not unit.get("weapon_uses",{}).has(id):return {}
 var item: Dictionary=game.Supply.stock_item(game,id)
 return {} if item.is_empty() else item.merged({"equipped_reward":true})

static func stealable(game,actor: Dictionary,foe: Dictionary) -> Dictionary:
 if not game.trials.flags.baggage_theft or not game.Fog.known(game,game.pos(foe)):return {}
 if game.Paper.is_runner(actor) or game.at(game.pos(foe))!=foe:return {}
 var item=item_for(game,foe)
 if item.is_empty() or item.get("equipped_reward",false):return {}
 var pack=game.Supply.pack(game,actor)
 return item if pack.size()<game.Supply.CAPACITY and item.id not in pack else {}

static func take(game,actor: Dictionary,foe: Dictionary) -> bool:
 var item=stealable(game,actor,foe)
 if item.is_empty():return false
 game.Supply.add(game,actor,{"id":item.id})
 foe[TAKEN]=true
 var event=theft_token(game.chapter)
 if event not in game.story_seen:game.story_seen.append(event)
 game.trials.log_event("%s took the %s from %s."%[actor.name,item.name,foe.name])
 return true

static func field_rewards(game) -> Array[Dictionary]:
 var rewards: Array[Dictionary]=[]
 if not enabled(game):return rewards
 for foe in game.units:
  if foe.team!="enemy" or foe.hp>0:continue
  var item=item_for(game,foe)
  if not item.is_empty():
   rewards.append(game.Supply.record(foe,item.id) if item.get("equipped_reward",false) else {"id":item.id})
 return rewards

static func victory_token(game) -> String:
 if game.result()!="victory":return ""
 return token(game.chapter) if theft_token(game.chapter) in game.story_seen or not field_rewards(game).is_empty() else ""

static func settle(game):
 if game.result()!="victory":return
 var event=token(game.chapter)
 if event in game.story_seen:return
 var rewards=field_rewards(game)
 if not rewards.is_empty():game.convoy.get_or_add("stored",[]).append_array(rewards)
 if not rewards.is_empty() or theft_token(game.chapter) in game.story_seen:game.story_seen.append(event)
