extends RefCounted
## A field purchase uses one authored site and the convoy's existing pack.

const MAX_OFFERS=4
const MAX_PRICE=5
const MapSurface=preload("res://scripts/map_surface.gd")

static func sites(level: Dictionary) -> Array:
 return level.get("site_scenes",[]).filter(func(site):return site.has("armory"))

static func point(site: Dictionary) -> Vector2i:
 return Vector2i(site.position[0],site.position[1])

static func active(game) -> bool:
 return game.trials.flags.field_armories and game.trials.flags.convoy

static func pending(game,site: Dictionary) -> bool:
 return active(game) and game.Winch.site_discovered(game,site) and not game.site_scene_seen(site)

static func nearby(game,tile: Vector2i) -> Dictionary:
 if not active(game):return {}
 for site in sites(game.info()):
  if point(site)==tile and game.Winch.site_discovered(game,site):return site
 return {}

static func revealed_by(game,clue: Dictionary) -> Array:
 if not active(game):return []
 return sites(game.info()).filter(func(site):return site.get(game.Winch.DISCOVER_FROM,"")==clue.id)

static func valid_history(game,seen: Array) -> bool:
 for index in range(game.content.chapters.size()):
  for site in sites(game.content.chapters[index]):
   var clue=site.get(game.Winch.DISCOVER_FROM,"")
   if not clue.is_empty() and game.site_scene_token(site,index) in seen and game.site_scene_token({"id":clue},index) not in seen:
    return false
 return true

static func station(game,actor: Dictionary) -> Dictionary:
 if actor.team!="player" or not game.can_act(actor) or actor not in game.units:return {}
 var site=nearby(game,game.pos(actor))
 return site if not site.is_empty() and pending(game,site) else {}

static func can_buy(game,actor: Dictionary,site: Dictionary,id: String) -> bool:
 return not site.is_empty() and site==station(game,actor) and id in site.armory.items and not game.Supply.stock_item(game,id).is_empty() \
  and game.Supply.pack(game,actor).size()<game.Supply.CAPACITY and not game.Supply.owns(game,actor,id) and game.Workshop.ingots(game)>=site.armory.price

static func buy(game,actor: Dictionary,site: Dictionary,id: String) -> bool:
 if not can_buy(game,actor,site,id) or not game.wait_unit(actor):return false
 game.Supply.add(game,actor,{"id":id})
 game.story_seen.append(game.site_scene_token(site))
 return true

static func spent_ingots(game) -> int:
 var spent=0
 for index in range(game.chapter+1):
  for site in sites(game.content.chapters[index]):
   if game.site_scene_token(site,index) in game.story_seen:spent+=int(site.armory.price)
 return spent

static func fixtures(scenery,parent: Node3D,game):
 if not active(game):return
 for site in sites(game.info()):
  if game.Winch.site_discovered(game,site):fixture(scenery,parent,game,site)

static func fixture(scenery,parent: Node3D,game,site: Dictionary):
 var tile=point(site)
 var rack=Node3D.new();rack.name="FieldArmory";parent.add_child(rack,true)
 rack.position=Vector3(tile.x+.34,MapSurface.height_at(game,tile),tile.y+.32)
 rack.set_meta("armory_site",site.id)
 var oak=scenery.building_material(scenery.BuildingFinish.OAK)
 var brass=Color("a29868")
 scenery.block(rack,Vector3(0,.12,0),Vector3(.29,.24,.27),oak).name="GearChest"
 for x in [-.10,.10]:scenery.block(rack,Vector3(x,.15,.14),Vector3(.035,.18,.016),brass)
 scenery.block(rack,Vector3(.065,.39,-.071),Vector3(.042,.76,.042),oak)
 var pennant=scenery.block(rack,Vector3(-.048,.65,-.071),Vector3(.247,.125,.03),Color("639b95"))
 pennant.name="ArmoryPennant"
