extends RefCounted
## A marked seal binds the first grounded fighter left on it after an enemy phase.
const FIELD="ink_seal"
const BOUND="ink_bound"

static func armed(game,site: Dictionary) -> bool:
 return game.trials.flags.ink_seals and site.get(FIELD,false) and not game.site_scene_seen(site)

static func site_at(game,tile: Vector2i) -> Dictionary:
 if not game.trials.flags.ink_seals:return {}
 for site in game.info().get("site_scenes",[]):
  if site.get(FIELD,false) and point(site)==tile:return site
 return {}

static func point(site: Dictionary) -> Vector2i:
 return Vector2i(site.position[0],site.position[1])

static func known_points(game) -> Array:
 if not game.trials.flags.ink_seals:return []
 var marks=[]
 for site in game.info().get("site_scenes",[]):
  if armed(game,site) and game.Fog.known(game,point(site)):marks.append(point(site))
 return marks

static func spring(game) -> Array:
 if not game.trials.flags.ink_seals:return []
 var caught=[]
 for site in game.info().get("site_scenes",[]):
  if not armed(game,site):continue
  var unit=game.at(point(site))
  if unit==null or unit.hp<=0 or game.Press.part(unit) or unit.get("airborne",false):continue
  unit[BOUND]=true
  game.story_seen.append(game.site_scene_token(site))
  caught.append(unit)
 return caught
