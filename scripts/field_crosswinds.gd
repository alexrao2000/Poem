extends RefCounted

static func schedule(game) -> Dictionary:
 if not game.trials.flags.crosswinds:return {}
 var weather=game.info().get("crosswinds",{})
 var site=weather.get("windbreak","")
 if not site.is_empty() and game.site_scene_token({"id":site}) in game.story_seen:return {}
 return weather

static func stop_scene(level: Dictionary) -> String:
 var weather=level.get("crosswinds",{})
 var site=weather.get("windbreak","") if weather is Dictionary else ""
 return site if site is String else ""

static func windbreak_sites(level: Dictionary) -> Array:
 var sites=level.get("site_scenes",[])
 if not sites is Array:return []
 return sites.filter(func(site):
  if not site is Dictionary or not site.get("lines",[]) is Array:return false
  var ordinary=not ["chest","buried_cache","reading","ferry","barrier","siege","floodgate","opens_tile","armory","engine_anchor","supply_post","escort","stop_reserve","recruit","ink_seal"].any(func(field):return site.has(field))
  return ordinary and not site.get("signal_light",false) and not site.get("refill_tonics",false) and not site.get("lines",[]).is_empty())

static func windbreak_available(game,site: Dictionary) -> bool:
 return site.id==stop_scene(game.info()) and forecast_area(game).has_area()

static func area(weather: Dictionary) -> Rect2i:
 if weather.is_empty():return Rect2i()
 var bounds=weather.area
 return Rect2i(int(bounds[0]),int(bounds[1]),int(bounds[2]),int(bounds[3]))

static func last_turn(weather: Dictionary) -> int:
 return int(weather.first)+int(weather.length)-1

static func active(game) -> bool:
 var weather=schedule(game)
 return not weather.is_empty() and game.turn>=int(weather.first) and game.turn<=last_turn(weather)

static func exposed(game,point: Vector2i) -> bool:
 return active(game) and area(game.info().crosswinds).has_point(point)

static func forecast_area(game) -> Rect2i:
 var weather=schedule(game)
 return area(weather) if not weather.is_empty() and game.turn<=last_turn(weather) else Rect2i()

static func visible_tiles(game,presentation_sight=null) -> Array[Vector2i]:
 var tiles: Array[Vector2i]=[]
 var box=forecast_area(game)
 if not box.has_area():return tiles
 var limited=game.Fog.active(game)
 var sight=game.Fog.sight(game) if limited and presentation_sight==null else presentation_sight
 for y in range(box.position.y,box.end.y):
  for x in range(box.position.x,box.end.x):
   var tile=Vector2i(x,y)
   if (not limited or sight.has(tile)) and game.terrain(tile)!="#":tiles.append(tile)
 return tiles

static func headline(game) -> String:
 var weather=schedule(game)
 if weather.is_empty() or game.turn>last_turn(weather):return ""
 return "Crosswinds on turn %d"%weather.first if game.turn<int(weather.first) else "Crosswinds through %d"%last_turn(weather)

static func briefing(game) -> String:
 var weather=schedule(game)
 if weather.is_empty():return ""
 var first=int(weather.first)
 var last=last_turn(weather)
 var turns="turn %d"%first if first==last else "turns %d–%d"%[first,last]
 return "Crosswinds on %s. Reedwings spend one extra movement on marked tiles. Ground troops keep their usual movement costs."%turns
