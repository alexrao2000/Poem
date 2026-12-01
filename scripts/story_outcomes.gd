extends RefCounted
## Linked story beats reference stable draft chapter keys. Runtime tokens use
## the same chapter indices and site identities already present in battle saves.
const DISPATCH="@dispatch"
const LIMIT=8

static func events(level: Dictionary) -> Array:
 var ids=level.get("site_scenes",[]).map(func(site):return site.id)
 if level.has("dispatch"):ids.append(DISPATCH)
 return ids

static func token(index: int,event: String) -> String:
 return "dispatch_delivered_%d"%index if event==DISPATCH else "site_scene_%d_%s"%[index,event]

static func branches(document: Dictionary,index: int,kind: String) -> Array:
 var result=[]
 for source in range(index+(1 if kind=="closing" else 0)):
  var chapter=document.chapters[source]
  for event in events(chapter.level):
   var title="Delivered "+chapter.level.dispatch.name if event==DISPATCH else str(event).replace("_"," ").capitalize()
   result.append({"chapter":chapter.key,"event":event,"label":"%02d · %s · %s"%[source+1,chapter.level.place,title]})
 return result

static func lines(story: Dictionary,index: int,kind: String,seen: Array) -> Array:
 var chapter=story.chapters[index]
 var result=chapter[kind].duplicate()
 for beat in chapter.get("outcomes",[]):
  if beat.at==kind and (beat.token in seen)==beat.seen:result.append_array(beat.lines)
 return result
