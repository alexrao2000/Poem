extends RefCounted
## A marked foe carries a spare in the baggage. A defeated foe stays in the
## battle save, so the convoy can award the spare exactly once on victory.

const EVENT="@recovered_gear"

static func enabled(game) -> bool:
 return game.trials.flags.enemy_gear and game.trials.flags.convoy

static func token(chapter: int) -> String:
 return "recovered_gear_%d"%chapter

static func has_carriers(level: Dictionary) -> bool:
 return (level.get("enemies",[])+level.get("hard_enemies",[])).any(func(foe):return foe.has("packed_gear"))

static func item_for(game,unit: Dictionary) -> Dictionary:
 if not enabled(game) or unit.team!="enemy" or unit.has("press_role") and not unit.get("boss",false):return {}
 var index_text: String=unit.id.trim_prefix("enemy_")
 if index_text==unit.id or not index_text.is_valid_int():return {}
 var index=int(index_text)
 var formation: Array=game.info().enemies+game.info().get("hard_enemies",[])
 if index<0 or index>=formation.size():return {}
 var entry: Dictionary=formation[index]
 if index>0 and entry.get("name",unit.name)!=unit.name:return {}
 return game.Supply.stock_item(game,entry.get("packed_gear",""))

static func field_rewards(game) -> Array[Dictionary]:
 var rewards: Array[Dictionary]=[]
 if not enabled(game):return rewards
 for foe in game.units:
  if foe.team!="enemy" or foe.hp>0:continue
  var item=item_for(game,foe)
  if not item.is_empty():rewards.append({"id":item.id})
 return rewards

static func victory_token(game) -> String:
 return token(game.chapter) if not field_rewards(game).is_empty() and game.result()=="victory" else ""

static func settle(game):
 if game.result()!="victory":return
 var rewards=field_rewards(game)
 if rewards.is_empty() or token(game.chapter) in game.story_seen:return
 game.convoy.get_or_add("stored",[]).append_array(rewards)
 game.story_seen.append(token(game.chapter))
