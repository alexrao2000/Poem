extends RefCounted

const DRIFT_GROUND=[".","h","f"]
const MAX_TILES=128
const EXTRA_MOVE=1

static func schedule(game) -> Dictionary:
 if not game.trials.flags.forecast_snow:return {}
 return game.info().get("snow",{})

static func active(game) -> bool:
 var weather=schedule(game)
 return not weather.is_empty() and game.turn>=int(weather.first) and game.turn<int(weather.first)+int(weather.length)

static func shrouds_sight(game) -> bool:
 return active(game) and game.info().snow.get("shrouds_sight",false)

static func drifts(game,point: Vector2i) -> bool:
 if point.x<0 or point.y<0 or not active(game):return false
 for cell in game.info().snow.tiles:
  if int(cell[0])==point.x and int(cell[1])==point.y:return true
 return false

static func headline(game) -> String:
 var weather=schedule(game)
 if weather.is_empty():return ""
 var first=int(weather.first)
 var last=first+int(weather.length)-1
 if game.turn<first:return "Snow on turn %d"%first
 if game.turn<=last:
  var sight=" · Shorter sight" if weather.get("shrouds_sight",false) and game.Fog.active(game) else ""
  return "Snow through turn %d%s"%[last,sight]
 return ""

static func briefing(game) -> String:
 var weather=schedule(game)
 if weather.is_empty():return ""
 var first=int(weather.first)
 var last=first+int(weather.length)-1
 var turns="turn %d"%first if first==last else "turns %d–%d"%[first,last]
 var result="Snow on %s. Marked drifts cost one extra movement for either army. Flying units cross above them."%turns
 if weather.get("shrouds_sight",false) and game.Fog.active(game):
  result+=" Scouts see one tile less in heavy snow. Signal lamps keep their full range."
 var advice=str(weather.get("brief",""))
 return result if advice.is_empty() else result+" "+advice
