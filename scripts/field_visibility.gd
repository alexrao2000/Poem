extends RefCounted
## Scouts read a wider stretch of the ridge. The shutter-lamp site's normal
## completion token lights the same station on resuming a saved chapter.
const Overlay=preload("res://scripts/map_overlay.gd")

static func active(game) -> bool:
 return game.trials.flags.fog and game.info().get("field_setting","")=="night_beacon" and game.info().get("presentation","")!="valley_table"

static func light_radius(result: Dictionary,center: Vector2i,radius: int,bounds: Vector2i):
 for y in range(maxi(0,center.y-radius),mini(bounds.y,center.y+radius+1)):
  var width=radius-absi(center.y-y)
  for x in range(maxi(0,center.x-width),mini(bounds.x,center.x+width+1)):
   result[Vector2i(x,y)]=true

static func sight(game) -> Dictionary:
 var result={}
 if not active(game):return result
 var bounds=game.board_size()
 for unit in game.units:
  if unit.team!="player" or not unit.get("carried_by","").is_empty():continue
  if unit.hp<=0:
   if game.DeathDoor.downed(unit):result[game.pos(unit)]=true
   continue
  var radius=5 if unit.job=="Ranger" else 3
  if unit.get("lantern_raised",false):radius+=3
  light_radius(result,game.pos(unit),radius,bounds)
 for site in game.info().get("site_scenes",[]):
  if site.get("signal_light",false) and game.site_scene_token(site) in game.story_seen:
   light_radius(result,Vector2i(site.position[0],site.position[1]),5,bounds)
 return result

static func known(game,tile: Vector2i) -> bool:
 return not active(game) or sight(game).has(tile)

static func enemies(game) -> Array:
 var foes=game.living("enemy")
 if not active(game):return foes
 var visible=sight(game)
 return foes.filter(func(unit):return visible.has(game.pos(unit)))

static func raise_lantern(game,unit: Dictionary) -> bool:
 if not active(game) or unit.team!="player" or not game.can_act(unit):return false
 unit.lantern_raised=true;unit.acted=true
 game.supports.earn(game,unit)
 return true

static func draw(parent,game,height_at: Callable):
 if not active(game):return
 var visible=sight(game);var bounds=game.board_size()
 var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 var shaded=false
 for y in bounds.y:
  for x in bounds.x:
   var tile=Vector2i(x,y)
   if visible.has(tile):continue
   shaded=true
   var h=height_at.call(tile)+.021
   var neighbors=0
   for direction in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
    if visible.has(tile+direction):neighbors+=1
   var ink=Color("101c34");ink.a=.51 if neighbors>0 else .70
   Overlay.rectangle(surface,Vector2(tile),Vector2(.501,.501),h,ink)
 if shaded:Overlay.finish(parent,surface,"UnscoutedGround")

static func seen_segments(path: Array,seen: Dictionary) -> Array:
 var segments=[];var segment=[]
 for tile in path:
  if seen.has(tile):segment.append(tile)
  elif not segment.is_empty():segments.append(segment);segment=[]
 if not segment.is_empty():segments.append(segment)
 return segments
