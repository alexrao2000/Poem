extends RefCounted
## A named raider spends an action taking a field cache. The first resolution
## stays in the battlefield record and drives later story scenes.

static func token(chapter: int,id: String) -> String:
 return "post_raided_%d_%s"%[chapter,id]

static func sites(level: Dictionary) -> Array:
 return level.get("site_scenes",[]).filter(func(site):return site.has("supply_post"))

static func point(site: Dictionary) -> Vector2i:
 return Vector2i(site.position[0],site.position[1])

static func state(game,site: Dictionary) -> String:
 if token(game.chapter,site.id) in game.story_seen:return "raided"
 if game.site_scene_token(site) in game.story_seen:return "secured"
 return "pending"

static func pending(game,site: Dictionary) -> bool:
 return game.trials.flags.supply_raids and state(game,site)=="pending"

static func candidates(level: Dictionary) -> Array:
 return level.enemies.slice(1).filter(func(foe):
  return not foe.get("name","").is_empty() and not foe.has("parley") and foe.get("ai","pursue")!="guard" and foe.job!="Warden" and not foe.get("arrive_on_defense",false))

static func raid_turn(game,site: Dictionary,from_camp=false) -> int:
 var post=site.supply_post
 var level=game.info()
 var source=level.enemies.find_custom(func(foe):return foe.get("name","")==post.raider)
 var arrival=1
 if source>=0:
  var wave=game.reinforcement_schedule(level.enemies[source],level)
  arrival=int(wave.get("turn",1))
  var alternate=game.ReserveOrders.alternate_arrival(level,post.raider,game.story_seen)
  if alternate.has("turn"):
   arrival=int(alternate.turn)
   if not from_camp:
    var pending=game.enemy_waves.find_custom(func(order):return order.unit.name==post.raider)
    if pending>=0:arrival=int(game.enemy_waves[pending].turn)
  if game.trials.flags.reserve_pause and wave.get("phase","")=="enemy":arrival+=1
 var alternate_order=level.get("opening_supply_raids",{}).get(site.id,{})
 var order_turn=int(post.turn)
 if not alternate_order.is_empty() and (alternate_order.token in game.story_seen)==alternate_order.seen:
  order_turn=int(alternate_order.turn)
 return maxi(arrival,game.raid_order_turn(order_turn,from_camp))

static func holder_order(game,unit: Dictionary) -> Dictionary:
 if unit.team!="enemy" or not game.trials.flags.supply_raids:return {}
 for site in sites(game.info()):
  if site.supply_post.raider==unit.name and pending(game,site):return site
 return {}

static func execute(game,unit: Dictionary) -> String:
 var site=holder_order(game,unit)
 if site.is_empty() or game.turn<raid_turn(game,site) or not game.can_act(unit) or game.pos(unit)!=point(site):return ""
 game.story_seen.append(token(game.chapter,site.id));unit.acted=true
 var report="%s raided %s."%[unit.name,site.supply_post.name]
 game.trials.log_event(report)
 return report

static func threat_available(game,site: Dictionary) -> bool:
 var name=site.supply_post.raider
 return game.living("enemy").any(func(foe):return foe.name==name) or game.enemy_waves.any(func(wave):return wave.unit.name==name)

static func valid(game,data: Dictionary) -> bool:
 var seen=data.get("story_seen",[])
 for chapter in game.content.chapters.size():
  for site in sites(game.content.chapters[chapter]):
   if token(chapter,site.id) in seen and (chapter>int(data.chapter) or "site_scene_%d_%s"%[chapter,site.id] in seen):return false
 return true

static func fixtures(scenery,parent,game,height_at: Callable):
 if not game.trials.flags.supply_raids:return
 for site in sites(game.info()):
  var tile=point(site)
  var post=Node3D.new();post.name="SupplyPost_"+site.id;parent.add_child(post)
  post.position=Vector3(tile.x+.27,height_at.call(tile),tile.y+.21);post.rotation.y=.17
  var oak=Color("72533d");var rim=Color("a48b68");var canvas=Color("beab79")
  scenery.block(post,Vector3(0,.04,0),Vector3(.45,.08,.32),oak)
  for x in [-.20,.20]:scenery.block(post,Vector3(x,.13,0),Vector3(.045,.19,.32),rim)
  var sacks=Node3D.new();sacks.name="Sacks";post.add_child(sacks)
  for x in [-.10,.11]:
   var bag=scenery.cylinder(sacks,Vector3(x,.15,-.03),.22,.100,canvas.lightened(.10 if x<0 else .0),.075)
   bag.rotation.z=.16*signf(x)
   scenery.cylinder(sacks,Vector3(x-.018*signf(x),.27,-.03),.033,.033,Color("645748"))
 refresh(parent,game)

static func refresh(parent,game):
 for site in sites(game.info()):
  var sacks=parent.get_node_or_null("SupplyPost_"+site.id+"/Sacks")
  if sacks!=null:sacks.visible=state(game,site)=="pending"
