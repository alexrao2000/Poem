extends RefCounted
## The authored weather window is reconstructed from the current turn.

static func window(game) -> Dictionary:
 if not game.trials.flags.forecast_rain:return {}
 return game.info().get("rain",{})

static func active(game) -> bool:
 var schedule=window(game)
 return not schedule.is_empty() and game.turn>=int(schedule.first) and game.turn<int(schedule.first)+int(schedule.length)

static func shrouds_sight(game) -> bool:
 return active(game) and game.info().rain.get("shrouds_sight",false)

static func headline(game) -> String:
 var schedule=window(game)
 if schedule.is_empty():return ""
 var first=int(schedule.first)
 var last=first+int(schedule.length)-1
 if game.turn<first:return "Rain on turn %d"%first
 if game.turn<=last:
  var sight=" · Shorter sight" if schedule.get("shrouds_sight",false) and game.Fog.active(game) else ""
  return "Rain through turn %d%s"%[last,sight]
 return ""

static func briefing(game) -> String:
 var schedule=window(game)
 if schedule.is_empty():return ""
 var first=int(schedule.first)
 var last=first+int(schedule.length)-1
 var turns="turn %d"%first if first==last else "turns %d–%d"%[first,last]
 var briefing="Rain on %s. Plain ground costs two movement. Paved paths and bridges still cost one."%turns
 if schedule.get("shrouds_sight",false) and game.Fog.active(game):
  briefing+=" Scouts see one tile less in heavy rain. Signal lamps keep their full range."
 return briefing
