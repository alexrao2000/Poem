extends RefCounted
## Linked story beats reference stable draft chapter keys. Runtime tokens use
## the same chapter indices and site identities already present in battle saves.
const DISPATCH="@dispatch"
const COMMANDER_SURVIVES="@commander_survives"
const COMMANDER_FALLS="@commander_falls"
const COMMANDER_TRUCE="@commander_truce"
const SIGNAL_RELAY="@signal_relay"
const RAISED_DECK="@deck_raised_"
const Readings=preload("res://scripts/public_readings.gd")
const ReserveOrders=preload("res://scripts/reserve_orders.gd")
const GearDrops=preload("res://scripts/recovered_gear.gd")
const Civilians=preload("res://scripts/civilian_escort.gd")
const Surrender=preload("res://scripts/field_surrender.gd")
const Withdrawal=preload("res://scripts/commander_withdrawal.gd")
const COMMANDER_EVENTS=[COMMANDER_SURVIVES,COMMANDER_FALLS]
const SITE_EVENT_PREFIXES=[RAISED_DECK,ReserveOrders.LATE_EVENT,"@detained_",
 Civilians.FREED_EVENT,Civilians.REFUGE_EVENT,Civilians.FERRY_EVENT,Readings.LATE_ESCORT,
 "@raid_","@post_raided_"]
const BRANCH_LIMIT=40
const ENCOUNTER_LIMIT=8
const BRIDGE_NAME_LIMIT=48

static func bridge_tiles(value) -> Array:
 if value is Array and not value.is_empty() and value[0] is Array:return value
 return [value]

static func add_promised_bridge(level: Dictionary,beat: Dictionary,source: String):
 if not level.has("promised_bridges"):level.promised_bridges=[]
 var name=beat.get("bridge_name","").strip_edges()
 for tile in bridge_tiles(beat.bridge):
  var crossing={"token":source,"seen":beat.seen,"position":tile.duplicate()}
  if not name.is_empty():crossing.name=name
  level.promised_bridges.append(crossing)

static func promised_bridge_at(level: Dictionary,events_seen: Array,tile: Vector2i) -> Dictionary:
 for crossing in level.get("promised_bridges",[]):
  if Vector2i(crossing.position[0],crossing.position[1])==tile and (crossing.token in events_seen)==crossing.seen:return crossing
 return {}

static func add_forward_approach(level: Dictionary,beat: Dictionary,source: String):
 var approach=beat.approach.merged({"token":source,"seen":beat.seen}).duplicate(true)
 if not level.has("forward_approach"):
  level.forward_approach=approach
  return
 if not level.has("additional_approaches"):level.additional_approaches=[]
 level.additional_approaches.append(approach)

static func events(level: Dictionary,exchanges: Array=[]) -> Array:
 var ids=level.get("site_scenes",[]).map(func(site):return site.id)
 var can_ferry=not preload("res://scripts/field_ferries.gd").escort_sites(level).is_empty()
 for exchange in exchanges:
  if not exchange.line.strip_edges().is_empty():ids.append("@exchange_%s_%s"%[exchange.kind,exchange.recruit])
 for talk in level.get("ally_talks",[]):
  if not talk.lines.is_empty():ids.append("@ally_talk_"+talk.id)
 for site in level.get("site_scenes",[]):
  if site.get("floodgate",{}).has("raises"):ids.append(RAISED_DECK+site.id)
  if not site.get(ReserveOrders.LATE_DIALOGUE,[]).is_empty():ids.append(ReserveOrders.LATE_EVENT+site.id)
  if site.has("escort"):
   ids.append("@detained_"+site.id)
   if site.escort.has("holding"):ids.append(Civilians.FREED_EVENT+site.id)
   if site.escort.has("refuge"):ids.append(Civilians.REFUGE_EVENT+site.id)
   if can_ferry:ids.append(Civilians.FERRY_EVENT+site.id)
   if not Readings.stations(level).is_empty():ids.append(Readings.LATE_ESCORT+site.id)
  if site.get("chest",{}).has("raid"):ids.append("@raid_"+site.id)
  if site.has("supply_post"):ids.append("@post_raided_"+site.id)
 for enemy in level.get("enemies",[])+level.get("hard_enemies",[]):
  if enemy.has("parley"):ids.append("@talk_"+enemy.parley.recruit)
 for gate in level.get("exits",[]):ids.append("@escape_"+gate.id)
 if not level.get("exits",[]).is_empty():ids.append(preload("res://scripts/field_evacuation.gd").LEFT_WOUNDED_EVENT)
 if not Readings.stations(level).is_empty():
  ids.append(Readings.EVENT)
  if level.get("site_scenes",[]).any(func(site):return site.has("escort")):ids.append(Readings.MARCH)
 if not preload("res://scripts/field_visibility.gd").relay_sites(level).is_empty():ids.append(SIGNAL_RELAY)
 if GearDrops.has_carriers(level):ids.append(GearDrops.EVENT)
 if level.has("press_facing"):ids.append("@press_broken")
 if level.has("march_fork"):ids.append_array(preload("res://scripts/campaign_forks.gd").EVENTS)
 if level.has("dispatch"):ids.append(DISPATCH)
 if level.get("enemies",[]).size()+level.get("hard_enemies",[]).size()>1:ids.append_array(["@safe_conduct","@impound_arms"])
 for key in Surrender.named_passes(level):ids.append(Surrender.NAMED_PASS+key)
 if not level.get("enemies",[]).is_empty() and level.get("objective") in ["seize","defend","survive"]:
  ids.append_array(COMMANDER_EVENTS)
 if Surrender.supports_truce(level):ids.append(COMMANDER_TRUCE)
 if level.has("commander_withdrawal"):ids.append(Withdrawal.EVENT)
 return ids

static func source_site(level: Dictionary,event: String) -> int:
 var id=event
 for prefix in SITE_EVENT_PREFIXES:
  if event.begins_with(prefix):
   id=event.trim_prefix(prefix)
   break
 return level.get("site_scenes",[]).find_custom(func(site):return site.id==id)

static func token(index: int,event: String) -> String:
 if event.begins_with(RAISED_DECK):return preload("res://scripts/field_winch.gd").raised_token(index,event.trim_prefix(RAISED_DECK))
 if event.begins_with(ReserveOrders.LATE_EVENT):return ReserveOrders.late_token(index,event.trim_prefix(ReserveOrders.LATE_EVENT))
 if event.begins_with("@exchange_"):return "exchange_%d_%s"%[index,event.trim_prefix("@exchange_")]
 if event==Readings.EVENT:return Readings.token(index)
 if event==Readings.MARCH:return Readings.order_token(index,false)
 if event.begins_with(Readings.LATE_ESCORT):return Readings.covered_token(index,event.trim_prefix(Readings.LATE_ESCORT))
 if event==SIGNAL_RELAY:return preload("res://scripts/field_visibility.gd").relay_token(index)
 if event==GearDrops.EVENT:return GearDrops.token(index)
 if event=="@press_broken":return preload("res://scripts/armored_press.gd").token(index)
 var road=preload("res://scripts/campaign_forks.gd").EVENTS.find(event)
 if road>=0:return preload("res://scripts/campaign_forks.gd").token(index,road)
 if event==COMMANDER_TRUCE:return Surrender.story_token(index,Surrender.TRUCE)
 if event==Withdrawal.EVENT:return Withdrawal.token(index)
 if event in ["@safe_conduct","@impound_arms"]:return Surrender.story_token(index,Surrender.PASS if event=="@safe_conduct" else Surrender.ARMS)
 if event.begins_with(Surrender.NAMED_PASS):return Surrender.named_pass_token(index,event.trim_prefix(Surrender.NAMED_PASS))
 if event in COMMANDER_EVENTS:return "victory_%d_%s"%[index,event.trim_prefix("@")]
 if event.begins_with("@detained_"):return "civilian_taken_%d_%s"%[index,event.trim_prefix("@detained_")]
 if event.begins_with(Civilians.FREED_EVENT):return Civilians.freed(index,event.trim_prefix(Civilians.FREED_EVENT))
 if event.begins_with(Civilians.REFUGE_EVENT):return Civilians.sheltered_elsewhere(index,event.trim_prefix(Civilians.REFUGE_EVENT))
 if event.begins_with(Civilians.FERRY_EVENT):return Civilians.ferry_shelter(index,event.trim_prefix(Civilians.FERRY_EVENT))
 if event.begins_with("@raid_"):return preload("res://scripts/chest_raids.gd").token(index,event.trim_prefix("@raid_"),"escaped")
 if event.begins_with("@post_raided_"):return preload("res://scripts/supply_posts.gd").token(index,event.trim_prefix("@post_raided_"))
 if event.begins_with("@escape_"):return preload("res://scripts/field_evacuation.gd").token(index,event.trim_prefix("@escape_"))
 if event==preload("res://scripts/field_evacuation.gd").LEFT_WOUNDED_EVENT:return preload("res://scripts/field_evacuation.gd").left_wounded_token(index)
 if event.begins_with("@talk_"):return "parley_%d_%s"%[index,event.trim_prefix("@talk_")]
 if event.begins_with("@ally_talk_"):return preload("res://scripts/field_parley.gd").ally_talk_token(index,event.trim_prefix("@ally_talk_"))
 return "dispatch_delivered_%d"%index if event==DISPATCH else "site_scene_%d_%s"%[index,event]

static func stock_source(beat: Dictionary,index: int) -> int:
 var chapter: String=beat.get("chapter","")
 var number=chapter.trim_prefix("chapter_")
 return int(number)-1 if chapter.begins_with("chapter_") and number.is_valid_int() else index

static func branches(document: Dictionary,index: int,kind: String) -> Array:
 var result=[]
 for source in range(index+(1 if kind=="closing" else 0)):
  var chapter=document.chapters[source]
  var named_passes=Surrender.named_passes(chapter.level)
  for event in events(chapter.level,chapter.get("exchanges",[])):
   if source==index and event in preload("res://scripts/campaign_forks.gd").EVENTS:continue
   var title="Delivered "+chapter.level.dispatch.name if event==DISPATCH else str(event).replace("_"," ").capitalize()
   if str(event).begins_with(RAISED_DECK):title="Switched the decks · "+event.trim_prefix(RAISED_DECK).replace("_"," ").capitalize()
   if str(event).begins_with(ReserveOrders.LATE_EVENT):title="Visited after arrival · "+event.trim_prefix(ReserveOrders.LATE_EVENT).replace("_"," ").capitalize()
   if str(event).begins_with("@escape_"):title="Last unit escaped via "+str(event).trim_prefix("@escape_").replace("_"," ").capitalize()
   if event==preload("res://scripts/field_evacuation.gd").LEFT_WOUNDED_EVENT:title="Withdrew with wounded left behind"
   if str(event).begins_with("@detained_"):title="Detained · "+str(event).trim_prefix("@detained_").replace("_"," ").capitalize()
   elif str(event).begins_with(Civilians.FREED_EVENT):title="Freed from detention · "+event.trim_prefix(Civilians.FREED_EVENT).replace("_"," ").capitalize()
   elif str(event).begins_with(Civilians.REFUGE_EVENT):title="Sheltered at alternate refuge · "+event.trim_prefix(Civilians.REFUGE_EVENT).replace("_"," ").capitalize()
   elif str(event).begins_with(Civilians.FERRY_EVENT):title="Ferried to safety · "+event.trim_prefix(Civilians.FERRY_EVENT).replace("_"," ").capitalize()
   elif chapter.level.get("site_scenes",[]).any(func(site):return site.has("escort") and site.id==event):title="Sheltered · "+title
   if str(event).begins_with("@raid_"):title="Enemy escaped with · "+str(event).trim_prefix("@raid_").replace("_"," ").capitalize()
   if str(event).begins_with("@post_raided_"):
    var site_id=event.trim_prefix("@post_raided_")
    var post=chapter.level.site_scenes.filter(func(site):return site.id==site_id)[0]
    title="Enemy raided "+post.supply_post.name
   elif chapter.level.get("site_scenes",[]).any(func(site):return site.has("supply_post") and site.id==event):title="Secured "+title
   if str(event).begins_with("@talk_"):title="Recruited "+str(event).trim_prefix("@talk_").trim_prefix("recruit_").capitalize()
   if str(event).begins_with("@ally_talk_"):
    var talk_id=event.trim_prefix("@ally_talk_")
    var talk=chapter.level.ally_talks.filter(func(entry):return entry.id==talk_id)[0]
    var speakers=document.recruits.filter(func(person):return person.id in talk.members)
    title="Spoke in battle · "+" and ".join(speakers.map(func(person):return person.name))
   if str(event).begins_with("@exchange_"):
    var exchange=event.trim_prefix("@exchange_").split("_",true,1)
    var people=document.recruits.filter(func(person):return person.id==exchange[1])
    var who=people[0].name if not people.is_empty() else exchange[1]
    title=who+(" faced the commander" if exchange[0]=="commander" else " treated an ally")
   var road=preload("res://scripts/campaign_forks.gd").EVENTS.find(event)
   if road>=0:title="Led the march · "+chapter.level.march_fork.roads[road].mission
   if event==Readings.EVENT:title="Secured every public reading"
   if event==Readings.MARCH:title="Marched before the escort reached shelter"
   if event.begins_with(Readings.LATE_ESCORT):title="Sheltered after securing the record · "+event.trim_prefix(Readings.LATE_ESCORT).replace("_"," ").capitalize()
   if event==SIGNAL_RELAY:title="Completed the signal relay"
   if event==GearDrops.EVENT:title="Recovered enemy gear"
   if event=="@press_broken":title="Broke all three press sections"
   if event=="@safe_conduct":title="Granted safe conduct"
   if event.begins_with(Surrender.NAMED_PASS):title="Granted safe conduct to "+named_passes[event.trim_prefix(Surrender.NAMED_PASS)]
   if event=="@impound_arms":title="Impounded surrendered arms"
   if event==COMMANDER_SURVIVES:title="Commander survived the victory"
   if event==COMMANDER_FALLS:title="Commander fell before victory"
   if event==COMMANDER_TRUCE:title="Accepted a commander’s ceasefire"
   if event==Withdrawal.EVENT:title="Commander withdrew through the marked exit"
   result.append({"chapter":chapter.key,"event":event,"label":"%02d · %s · %s"%[source+1,chapter.level.place,title]})
 return result

static func commander_victory_token(game) -> String:
 if not game.info().get("track_commander_fate",false) or game.completed or game.result()!="victory":return ""
 if token(game.chapter,COMMANDER_TRUCE) in game.story_seen:return token(game.chapter,COMMANDER_SURVIVES)
 for unit in game.units:
  if unit.team=="enemy" and unit.get("boss",false) and not unit.get("co_commander",false):
   return token(game.chapter,COMMANDER_SURVIVES if unit.hp>0 else COMMANDER_FALLS)
 return ""

static func valid_commander_history(chapters: Array,seen: Array) -> bool:
 for index in chapters.size():
  if not chapters[index].get("track_commander_fate",false):continue
  if token(index,COMMANDER_SURVIVES) in seen and token(index,COMMANDER_FALLS) in seen:return false
 return true

static func matching_beats(story: Dictionary,index: int,kind: String,seen: Array) -> Array:
 var matches=[]
 for beat in story.chapters[index].get("outcomes",[]):
  if beat.at!=kind:continue
  var trigger=beat.token if beat.has("token") else token(stock_source(beat,index),beat.event)
  if (trigger in seen)==beat.seen:matches.append(beat)
 return matches

static func lines(story: Dictionary,index: int,kind: String,seen: Array) -> Array:
 var result=story.chapters[index][kind].duplicate()
 for beat in matching_beats(story,index,kind,seen):result.append_array(beat.lines)
 return result
