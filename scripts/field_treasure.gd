extends RefCounted

const THIEF_JOBS=["Duelist","Corsair"]
const RECOVER_CHEST="chest"
const BURIED_CACHE="buried_cache"
const MAX_SEARCH_RADIUS=6

const OPEN_LID=-1.80

static func chests(level: Dictionary) -> Array:
 return level.get("site_scenes",[]).filter(func(site):return site.has("chest"))

static func buried_caches(level: Dictionary) -> Array:
 return level.get("site_scenes",[]).filter(func(site):return site.has(BURIED_CACHE))

static func can_bury_at(site: Dictionary) -> bool:
 return site.keys().all(func(field):return field in ["id","name","action_label","position","lines",BURIED_CACHE])

static func known_searches(game) -> Array[Dictionary]:
 var searches: Array[Dictionary]=[]
 if not game.trials.flags.treasure:return searches
 var layout=game.info()
 var caches=buried_caches(layout)
 if caches.is_empty():return searches
 var clues={}
 for site in layout.get("site_scenes",[]):
  if game.site_scene_seen(site):clues[site.id]=game.Winch.point(site.position)
 for cache in caches:
  if game.site_scene_seen(cache):continue
  var policy=cache[BURIED_CACHE]
  if clues.has(policy.clue):
   searches.append({"center":clues[policy.clue],"radius":int(policy.radius),"cache":cache})
 return searches

static func searchable_caches(game,actor: Dictionary) -> Array:
 if game.phase!="player" or actor.team!="player" or not game.can_act(actor):return []
 if actor.get("airborne",false) or game.Paper.is_runner(actor):return []
 var point=game.pos(actor)
 var result=[]
 for search in known_searches(game):
  var delta=(point-search.center).abs()
  if delta.x+delta.y<=search.radius:result.append(search.cache)
 return result

static func visible_search_clues(game,presentation_sight=null) -> Array[Vector2i]:
 var clues: Array[Vector2i]=[]
 var searches=known_searches(game)
 if searches.is_empty():return clues
 var limited=game.Fog.active(game)
 var sight=game.Fog.sight(game) if limited and presentation_sight==null else presentation_sight
 for search in searches:
  if (not limited or sight.has(search.center)) and search.center not in clues:clues.append(search.center)
 return clues

static func search_preview(game,presentation_sight=null) -> Array:
 var searches=known_searches(game)
 var tiles={}
 if not searches.is_empty():
  var limited=game.Fog.active(game)
  var sight=game.Fog.sight(game) if limited and presentation_sight==null else presentation_sight
  var board=Rect2i(Vector2i.ZERO,game.board_size())
  for search in searches:
   var center: Vector2i=search.center
   var radius: int=search.radius
   for y in range(-radius,radius+1):
    var half_width=radius-absi(y)
    for x in range(-half_width,half_width+1):
     var tile=center+Vector2i(x,y)
     if board.has_point(tile) and (not limited or sight.has(tile)) and int(game.terrain_profile(tile).move)>0:
      tiles[tile]=true
 return tiles.keys()

static func search_buried(game,actor: Dictionary) -> Dictionary:
 if not game.units.any(func(unit):return is_same(unit,actor)):return {}
 var caches=searchable_caches(game,actor)
 if caches.is_empty():return {}
 var point=game.pos(actor)
 var reward_site={}
 var best_distance=2 if actor.job in THIEF_JOBS else 1
 for cache in caches:
  var tile=game.Winch.point(cache.position)
  var delta=(point-tile).abs()
  var distance=delta.x+delta.y
  if distance<best_distance and not guarded(game,cache):
   reward_site=cache
   best_distance=distance
 actor.acted=true
 game.supports.earn(game,actor)
 if reward_site.is_empty():return {"cache":{}}
 var reward=reward_site[BURIED_CACHE]
 game.story_seen.append(game.site_scene_token(reward_site))
 game.trials.log_event("%s dug up the %s and recovered %d smithing ingot%s."%[actor.name,reward.name,reward.ingots,"" if reward.ingots==1 else "s"])
 return {"cache":reward_site}

static func stocked(site: Dictionary,seen: Array) -> bool:
 var delivery=site.chest.get("delivery",{})
 return delivery.is_empty() or (delivery.token in seen)==delivery.seen

static func unopened(game) -> Array:
 if not game.trials.flags.treasure:return []
 return chests(game.info()).filter(func(site):
  return stocked(site,game.story_seen) and game.site_scene_token(site) not in game.story_seen and game.Raids.state(game,site).is_empty())

static func valid_rewards(game,data: Dictionary) -> bool:
 var seen=data.get("story_seen",[])
 for chapter in game.content.chapters.size():
  for site in chests(game.content.chapters[chapter]):
   if not site.chest.has("delivery"):continue
   var visited=game.site_scene_token(site,chapter) in seen or "chest_key_%d_%s"%[chapter,site.id] in seen
   if visited and (chapter>int(data.chapter) or not stocked(site,seen)):return false
  for cache in buried_caches(game.content.chapters[chapter]):
   if game.site_scene_token(cache,chapter) not in seen:continue
   var clue={"id":cache[BURIED_CACHE].clue}
   if chapter>int(data.chapter) or game.site_scene_token(clue,chapter) not in seen:return false
 return true

static func key_token(game,site: Dictionary) -> String:
 return "chest_key_%d_%s"%[game.chapter,site.id]

static func held_keys(game,foe: Dictionary) -> Array:
 if foe.team!="enemy":return []
 return unopened(game).filter(func(site):return site.chest.keeper==foe.name and key_token(game,site) not in game.story_seen)

static func award_keys(game,sites: Array):
 for site in sites:
  game.story_seen.append(key_token(game,site))
  game.trials.log_event("Recovered the key to the "+site.chest.name+".")

static func recover_keys(game):
 for unit in game.units:
  if unit.team=="enemy" and unit.hp<=0:
   game.Raids.recover(game,unit)
   award_keys(game,held_keys(game,unit))

static func commands(game,actor: Dictionary,foe: Dictionary) -> Array[String]:
 var result: Array[String]=[]
 if not game.trials.flags.treasure or not game.can_act(actor) or actor.team!="player" or actor.job not in THIEF_JOBS:return result
 if foe.team!="enemy" or foe.hp<=0 or game.distance(actor,foe)!=1 or game.attack_speed(actor)<=game.attack_speed(foe):return result
 if game.trials.flags.chest_raids and not game.Raids.carried_chest(game,foe).is_empty():result.append(RECOVER_CHEST)
 if not held_keys(game,foe).is_empty():result.append("key")
 if foe.get("held_tonics",0)>0 and actor.get("potions",0)<2:result.append("tonic")
 if not game.GearDrops.stealable(game,actor,foe).is_empty():result.append("baggage")
 return result

static func steal(game,actor: Dictionary,foe: Dictionary,what: String) -> bool:
 if actor not in game.units or foe not in game.units or what not in commands(game,actor,foe):return false
 if what==RECOVER_CHEST:
  if not game.Raids.recover(game,foe):return false
 elif what=="key":award_keys(game,held_keys(game,foe))
 elif what=="baggage":
  if not game.GearDrops.take(game,actor,foe):return false
 else:foe.held_tonics-=1;actor.potions=actor.get("potions",0)+1
 actor.acted=true;game.supports.earn(game,actor)
 return true

static func enemy_thief(game,unit: Dictionary) -> bool:
 if not (game.trials.flags.treasure and game.trials.flags.enemy_tonic_theft):return false
 if unit.team!="enemy" or unit.get("boss",false) or unit.job not in THIEF_JOBS:return false
 var id: String=unit.id
 if not id.begins_with("enemy_"):return false
 var suffix=id.trim_prefix("enemy_")
 if not suffix.is_valid_int() or int(suffix)<0:return false
 # Authored enemy IDs correspond to the normal then Hard formations. The
 # chapter order also applies to an already deployed force when switched on.
 var level=game.info()
 var index=int(suffix)
 var formation=level.enemies
 if index>=formation.size():
  index-=formation.size()
  formation=level.get("hard_enemies",[])
 return index<formation.size() and formation[index].get("tonic_thief",false)

static func steal_enemy_tonic(game,thief: Dictionary,ally: Dictionary) -> bool:
 if thief not in game.units or ally not in game.units or not enemy_thief(game,thief) or not game.can_act(thief):return false
 if thief.get("held_tonics",0)>0 or game.distance(thief,ally)!=1 or not carries_tonic_for(game,ally,thief):return false
 ally.potions-=1;thief.held_tonics=1;thief.acted=true
 game.trials.log_event("%s stole a field tonic from %s."%[thief.name,ally.name])
 return true

static func carries_tonic_for(game,ally: Dictionary,thief: Dictionary) -> bool:
 return ally.team=="player" and ally.hp>0 and ally.get("carried_by","").is_empty() and ally.get("potions",0)>0 and game.attack_speed(thief)>game.attack_speed(ally)

static func near(game,actor: Dictionary,site: Dictionary) -> bool:
 var point=site.position
 return absi(actor.x-int(point[0]))+absi(actor.y-int(point[1]))<=1

static func can_open(game,actor: Dictionary,site: Dictionary) -> bool:
 return site in unopened(game) and actor.team=="player" and game.can_act(actor) and near(game,actor,site) and not guarded(game,site) and (actor.job=="Duelist" or key_token(game,site) in game.story_seen)

static func open_chest(game,actor: Dictionary,site: Dictionary) -> bool:
 if actor not in game.units or not can_open(game,actor,site):return false
 game.story_seen.append(game.site_scene_token(site));game.story_seen.erase(key_token(game,site))
 actor.acted=true;game.supports.earn(game,actor)
 game.trials.log_event("%s opened the %s and recovered %d ingot%s."%[actor.name,site.chest.name,site.chest.ingots,"" if site.chest.ingots==1 else "s"])
 return true

static func bonus_ingots(game) -> int:
 var found=0
 for i in game.content.chapters.size():
  for site in chests(game.content.chapters[i]):
   if game.site_scene_token(site,i) in game.story_seen and stocked(site,game.story_seen):found+=int(site.chest.ingots)
  for cache in buried_caches(game.content.chapters[i]):
   if game.site_scene_token(cache,i) in game.story_seen:found+=int(cache[BURIED_CACHE].ingots)
 return found

static func guarded(game,site: Dictionary) -> bool:
 var unit=game.at(Vector2i(site.position[0],site.position[1]))
 return unit!=null and unit.team=="enemy" and unit.hp>0

static func fixtures(scenery,parent,game,height_at: Callable):
 if not game.trials.flags.treasure:return
 for site in chests(game.info()):
  if not stocked(site,game.story_seen):continue
  var tile=Vector2i(site.position[0],site.position[1])
  var chest=Node3D.new();chest.name="FieldChest_"+site.id;parent.add_child(chest)
  chest.position=Vector3(tile.x+.25,height_at.call(tile),tile.y+.26);chest.rotation.y=-.3
  var wood=Color("885d3e");var brass=Color("cfaf62");var iron=Color("444b4c")
  scenery.block(chest,Vector3(0,.10,0),Vector3(.39,.20,.25),wood)
  scenery.block(chest,Vector3(0,.2,0),Vector3(.34,.015,.20),Color("393128"))
  var lid=Node3D.new();lid.name="Lid";lid.position=Vector3(0,.21,-.12);chest.add_child(lid)
  if game.site_scene_token(site) in game.story_seen or not game.Raids.state(game,site).is_empty():lid.rotation.x=OPEN_LID
  scenery.block(lid,Vector3(0,.022,.12),Vector3(.41,.046,.265),wood.lightened(.11))
  for x in [-.118,.118]:
   scenery.block(lid,Vector3(x,.049,.12),Vector3(.034,.013,.26),iron)
   scenery.block(chest,Vector3(x,.095,.13),Vector3(.033,.15,.009),iron)
  scenery.block(lid,Vector3(0,.006,.259),Vector3(.062,.067,.016),brass)

static func refresh_lids(parent,game):
 for site in game.Raids.sites(game.info()):
  var lid=parent.get_node_or_null("FieldChest_"+site.id+"/Lid")
  if lid!=null:
   var emptied=game.site_scene_token(site) in game.story_seen or not game.Raids.state(game,site).is_empty()
   lid.rotation.x=OPEN_LID if emptied else 0.0
