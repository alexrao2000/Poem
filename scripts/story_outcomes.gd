extends RefCounted
## Linked story beats reference stable draft chapter keys. Runtime tokens use
## the same chapter indices and site identities already present in battle saves.
const DISPATCH="@dispatch"
const LIMIT=8

static func events(level: Dictionary,exchanges: Array=[]) -> Array:
 var ids=level.get("site_scenes",[]).map(func(site):return site.id)
 for exchange in exchanges:
  if not exchange.line.strip_edges().is_empty():ids.append("@exchange_%s_%s"%[exchange.kind,exchange.recruit])
 for site in level.get("site_scenes",[]):
  if site.has("escort"):ids.append("@detained_"+site.id)
 for enemy in level.get("enemies",[])+level.get("hard_enemies",[]):
  if enemy.has("parley"):ids.append("@talk_"+enemy.parley.recruit)
 for gate in level.get("exits",[]):ids.append("@escape_"+gate.id)
 if not preload("res://scripts/public_readings.gd").stations(level).is_empty():ids.append("@public_record")
 if level.has("press_facing"):ids.append("@press_broken")
 if level.has("march_fork"):ids.append_array(preload("res://scripts/campaign_forks.gd").EVENTS)
 if level.has("dispatch"):ids.append(DISPATCH)
 if level.get("enemies",[]).size()+level.get("hard_enemies",[]).size()>1:ids.append_array(["@safe_conduct","@impound_arms"])
 return ids

static func token(index: int,event: String) -> String:
 if event.begins_with("@exchange_"):return "exchange_%d_%s"%[index,event.trim_prefix("@exchange_")]
 if event=="@public_record":return preload("res://scripts/public_readings.gd").token(index)
 if event=="@press_broken":return preload("res://scripts/armored_press.gd").token(index)
 var road=preload("res://scripts/campaign_forks.gd").EVENTS.find(event)
 if road>=0:return preload("res://scripts/campaign_forks.gd").token(index,road)
 if event in ["@safe_conduct","@impound_arms"]:return preload("res://scripts/field_surrender.gd").story_token(index,"pass" if event=="@safe_conduct" else "arms")
 if event.begins_with("@detained_"):return "civilian_taken_%d_%s"%[index,event.trim_prefix("@detained_")]
 if event.begins_with("@escape_"):return preload("res://scripts/field_evacuation.gd").token(index,event.trim_prefix("@escape_"))
 if event.begins_with("@talk_"):return "parley_%d_%s"%[index,event.trim_prefix("@talk_")]
 return "dispatch_delivered_%d"%index if event==DISPATCH else "site_scene_%d_%s"%[index,event]

static func branches(document: Dictionary,index: int,kind: String) -> Array:
 var result=[]
 for source in range(index+(1 if kind=="closing" else 0)):
  var chapter=document.chapters[source]
  for event in events(chapter.level,chapter.get("exchanges",[])):
   if source==index and event in preload("res://scripts/campaign_forks.gd").EVENTS:continue
   var title="Delivered "+chapter.level.dispatch.name if event==DISPATCH else str(event).replace("_"," ").capitalize()
   if str(event).begins_with("@escape_"):title="Last unit escaped via "+str(event).trim_prefix("@escape_").replace("_"," ").capitalize()
   if str(event).begins_with("@detained_"):title="Detained · "+str(event).trim_prefix("@detained_").replace("_"," ").capitalize()
   elif chapter.level.get("site_scenes",[]).any(func(site):return site.has("escort") and site.id==event):title="Sheltered · "+title
   if str(event).begins_with("@talk_"):title="Recruited "+str(event).trim_prefix("@talk_").trim_prefix("recruit_").capitalize()
   if str(event).begins_with("@exchange_"):
    var exchange=event.trim_prefix("@exchange_").split("_",true,1)
    var people=document.recruits.filter(func(person):return person.id==exchange[1])
    var who=people[0].name if not people.is_empty() else exchange[1]
    title=who+(" faced the commander" if exchange[0]=="commander" else " treated an ally")
   var road=preload("res://scripts/campaign_forks.gd").EVENTS.find(event)
   if road>=0:title="Led the march · "+chapter.level.march_fork.roads[road].mission
   if event=="@public_record":title="Secured every public reading"
   if event=="@press_broken":title="Broke all three press sections"
   if event=="@safe_conduct":title="Granted safe conduct"
   if event=="@impound_arms":title="Impounded surrendered arms"
   result.append({"chapter":chapter.key,"event":event,"label":"%02d · %s · %s"%[source+1,chapter.level.place,title]})
 return result

static func lines(story: Dictionary,index: int,kind: String,seen: Array) -> Array:
 var chapter=story.chapters[index]
 var result=chapter[kind].duplicate()
 for beat in chapter.get("outcomes",[]):
  if beat.at==kind and (beat.token in seen)==beat.seen:result.append_array(beat.lines)
 return result
