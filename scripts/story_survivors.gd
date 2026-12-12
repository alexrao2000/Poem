extends RefCounted
# A personal reply needs its addressed companions as well as its speaker.
# If a beat loses someone it requires, use its first available authored alternate.
# Support replays are handled separately as memories by the dialogue caller.
static func available(line: Dictionary,losses: Array) -> bool:
 return line.speaker not in losses and line.get("requires",[]).all(func(id):return id not in losses)

static func resolve(lines: Array,losses: Array) -> Array:
 var result=[]
 for line in lines:
  if available(line,losses):
   result.append(line.duplicate(true));continue
  for alternative in line.get("when_absent",[]):
   if available(alternative,losses):
    var replacement=alternative.duplicate(true)
    if line.has("painting") and not replacement.has("painting"):replacement.painting=line.painting
    result.append(replacement);break
 return result

static func with_visitor(lines: Array,visitor: String) -> Array:
 var result=[]
 for source in lines:
  var line=source.duplicate()
  line.text=line.text.replace("{visitor}",visitor)
  if line.has("when_absent"):line.when_absent=with_visitor(line.when_absent,visitor)
  result.append(line)
 return result
