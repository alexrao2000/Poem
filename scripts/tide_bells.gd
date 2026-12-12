extends RefCounted
## Fixed stations hold their own ammunition, shared by both armies.
const MIN_RANGE=3
const MAX_RANGE=6
const MIGHT=15
const WINDLASS="windlass"
const WINDLASS_RANGE=Vector2i(4,8)
const WINDLASS_MIGHT=19
const MapSurface=preload("res://scripts/map_surface.gd")

static func is_windlass(site: Dictionary) -> bool:
 return site.get("siege",{}).get("kind","")==WINDLASS

static func range_for(site: Dictionary) -> Vector2i:
 return WINDLASS_RANGE if is_windlass(site) else Vector2i(MIN_RANGE,MAX_RANGE)

static func can_crew(site: Dictionary,unit: Dictionary) -> bool:
 return not is_windlass(site) or unit.weapon=="bow"

static func point(site: Dictionary) -> Vector2i:
 return Vector2i(site.position[0],site.position[1])

static func remaining(game,site: Dictionary) -> int:
 return int(site.siege.charges)-int(game.bell_uses.get(site.id,0))

static func active(game) -> Array:
 if not game.trials.flags.siege_bells:return []
 return game.info().get("site_scenes",[]).filter(func(site):return site.has("siege") and remaining(game,site)>0)

static func crew_stations(game,unit: Dictionary) -> Array:
 return active(game).filter(func(site):return can_crew(site,unit))

static func station(game,unit: Dictionary) -> Dictionary:
 if unit not in game.units or not game.can_act(unit):return {}
 for site in crew_stations(game,unit):
  if point(site)==game.pos(unit):return site
 return {}

static func reaches(game,site: Dictionary,target: Dictionary) -> bool:
 var delta=game.pos(target)-point(site)
 var distance=absi(delta.x)+absi(delta.y)
 var reach=range_for(site)
 return distance>=reach.x and distance<=reach.y

static func targets(game,operator: Dictionary,site: Dictionary) -> Array:
 if not can_crew(site,operator):return []
 var foes=game.Fog.enemies(game) if operator.team=="player" else game.living("player")
 return foes.filter(func(foe):return reaches(game,site,foe))

static func damage(game,target: Dictionary,site: Dictionary={}) -> int:
 if game.Pair.ready_guard(game,target)!=null:return 0
 var physical=is_windlass(site)
 var defense=game.combat_defense(target,not physical)
 var protection=defense if physical else floori(defense*.5)
 var might=WINDLASS_MIGHT if physical else MIGHT
 return mini(target.hp,maxi(1,might-protection-game.defensive_terrain(target,game.pos(target)).cover))

static func fire(game,unit: Dictionary,target: Dictionary) -> Array:
 var site=station(game,unit)
 if site.is_empty() or target not in targets(game,unit,site):return []
 var dealt=damage(game,target,site)
 var guard=game.Pair.ready_guard(game,target)
 var first=game.site_scene_token(site) not in game.story_seen
 var event={"first_ring":first,"bell_id":site.id,"actor":unit.id,"target":target.id,"damage":dealt,"hit":true,"crit":false,"remaining":target.hp-dealt,"emplacement":site.siege.name}
 if is_windlass(site):event.emplacement_kind=WINDLASS
 if guard!=null:
  game.Pair.spend_guard(guard);event.guard_id=guard.id;event.guard_name=guard.name
 target.hp-=dealt
 game.settle_weapon_fall(target,event)
 game.bell_uses[site.id]=int(game.bell_uses.get(site.id,0))+1
 if first:game.story_seen.append(game.site_scene_token(site))
 unit.acted=true;game.Fatigue.exert(game,unit,1)
 var consequences=game.commit_casualties()
 if consequences.has(target.id):event.casualty_effects=consequences[target.id]
 if unit.team=="player":game.award_xp(unit,45 if target.hp<=0 else 25)
 game.supports.earn(game,unit)
 return [event]

static func best_order(game,unit: Dictionary,free: Array,moves: Dictionary,min_score: float,sight=null) -> Dictionary:
 var best={}
 for site in crew_stations(game,unit):
  var tile=point(site)
  if tile not in free:continue
  for foe in targets(game,unit,site):
   if sight!=null and not sight.has(game.pos(foe)):continue
   var dealt=damage(game,foe,site)
   var value=dealt*3.0-float(moves[tile])*.05
   if dealt==foe.hp:value+=30
   if value>min_score and dealt>0:
    min_score=value;best={"position":tile,"target":foe.id,"action":"siege","alert":true}
 return best

static func valid(game,data: Dictionary) -> bool:
 var uses=data.get("bell_uses",{})
 if not uses is Dictionary:return false
 if uses.is_empty():return true
 if data.stage!="battle":return false
 var sites=game.content.chapters[int(data.chapter)].get("site_scenes",[]).filter(func(site):return site.has("siege"))
 if uses.size()>sites.size():return false
 for id in uses:
  var match_site=sites.filter(func(site):return site.id==id)
  if match_site.is_empty() or not game.trials.integer(uses[id],1,int(match_site[0].siege.charges)):return false
  if "site_scene_%d_%s"%[int(data.chapter),id] not in data.get("story_seen",[]):return false
 return true

static func fixtures(scenery,parent,game):
 if not game.trials.flags.siege_bells:return
 for site in game.info().get("site_scenes",[]):
  if not site.has("siege"):continue
  if is_windlass(site):
   var crew=point(site)
   windlass_fixture(scenery,parent,crew,MapSurface.height_at(game,crew),site.id)
   continue
  var mount=Node3D.new();mount.name="TideBell_"+site.id;parent.add_child(mount)
  var tile=point(site);mount.position=Vector3(tile.x-.26,.01,tile.y-.23)
  var wood=Color("57443c");var brass=Color("a88653")
  for x in [-.25,.25]:
   scenery.block(mount,Vector3(x,.05,0),Vector3(.12,.10,.49),wood)
   scenery.block(mount,Vector3(x,.38,0),Vector3(.075,.72,.095),wood)
  scenery.block(mount,Vector3(0,.73,0),Vector3(.62,.09,.11),wood)
  scenery.cylinder(mount,Vector3(0,.59,0),.19,.11,brass)
  scenery.cylinder(mount,Vector3(0,.47,0),.15,.16,brass)
  scenery.cylinder(mount,Vector3(0,.395,0),.04,.19,Color("79988a"))
  scenery.cylinder(mount,Vector3(0,.348,0),.07,.035,brass)

static func windlass_fixture(scenery,parent: Node3D,tile: Vector2i,height: float,id: String):
 var fixture=Node3D.new();fixture.name="WatchWindlass_"+id;parent.add_child(fixture)
 fixture.position=Vector3(tile.x-.29,height+.015,tile.y-.3)
 var oak=Color("654a33");var iron=Color("4f574f");var brass=Color("b78c4f")
 scenery.block(fixture,Vector3(0,.08,0),Vector3(.52,.16,.59),iron).name="Footing"
 for x in [-.16,.16]:
  scenery.block(fixture,Vector3(x,.27,0),Vector3(.10,.39,.12),oak)
 scenery.block(fixture,Vector3(0,.49,0),Vector3(.19,.12,.66),oak).name="BoltBed"
 scenery.block(fixture,Vector3(0,.56,-.19),Vector3(.68,.065,.11),iron).name="Yoke"
 for side in [-1,1]:
  var end=scenery.block(fixture,Vector3(side*.34,.55,-.10),Vector3(.23,.063,.096),iron)
  end.rotation.y=side*-.58
  scenery.cylinder(fixture,Vector3(side*.25,.43,.20),.055,.088,brass).rotation.z=PI*.5
 scenery.block(fixture,Vector3(0,.565,.01),Vector3(.033,.035,.57),brass).name="BoltGuide"
