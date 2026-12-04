extends RefCounted
## Damage and completed breaches belong to the battle. A partition opens a
## passage and a broken deck leaves water until the company redeploys.

static func point(site: Dictionary) -> Vector2i:
 return Vector2i(site.position[0],site.position[1])

static func is_bridge(site: Dictionary) -> bool:
 return site.get("barrier",{}).get("collapse",false)

static func collapsed(level: Dictionary,tile: Vector2i,chapter: int,seen: Array) -> bool:
 for site in level.get("site_scenes",[]):
  if is_bridge(site) and point(site)==tile and "site_scene_%d_%s"%[chapter,site.id] in seen:return true
 return false

static func remaining(game,site: Dictionary) -> int:
 if game.site_scene_token(site) in game.story_seen:return 0
 return int(site.barrier.strength)-int(game.wall_damage.get(site.id,0))

static func closed(game) -> Array:
 if not game.trials.flags.barriers:return []
 return game.info().get("site_scenes",[]).filter(func(site):return site.has("barrier") and remaining(game,site)>0)

static func power(unit: Dictionary) -> int:
 return 2 if unit.weapon in ["axe","magic"] else 1

static func within_reach(game,unit: Dictionary,from: Vector2i,site: Dictionary) -> bool:
 var delta=from-point(site)
 if unit.weapon=="staff" or (unit.team=="player" and not game.Fog.known(game,point(site))):return false
 if is_bridge(site) and unit.team!="player":return false
 return game.in_weapon_range(unit,absi(delta.x)+absi(delta.y))

static func targets(game,unit: Dictionary) -> Array:
 if unit not in game.units or not game.can_act(unit):return []
 return closed(game).filter(func(site):return within_reach(game,unit,game.pos(unit),site))

static func collapse_problem(game,unit: Dictionary,site: Dictionary) -> String:
 if not is_bridge(site) or remaining(game,site)>power(unit):return ""
 var span: Array[Vector2i]=[point(site)]
 return game.Winch.crossing_clearance(game,span,true)

static func strike(game,unit: Dictionary,id: String) -> Dictionary:
 for site in targets(game,unit):
  if site.id!=id or not collapse_problem(game,unit,site).is_empty():continue
  var loss=mini(remaining(game,site),power(unit))
  var left=remaining(game,site)-loss
  if left>0:game.wall_damage[id]=int(site.barrier.strength)-left
  else:
   game.wall_damage.erase(id)
   game.story_seen.append(game.site_scene_token(site))
  var cast_cost=game.casting_cost(game.item_for(unit))
  unit.hp-=cast_cost
  game.Wear.spend(game,unit);game.Fatigue.exert(game,unit,1);unit.acted=true
  return {"site":site.id,"name":site.barrier.name,"left":left,"damage":loss}
 return {}

static func valid_damage(game,data: Dictionary) -> bool:
 var damage=data.get("wall_damage",{})
 if not damage is Dictionary:return false
 if damage.is_empty():return true
 if data.stage!="battle":return false
 var level=game.content.chapters[int(data.chapter)]
 var sites=level.get("site_scenes",[]).filter(func(site):return site.has("barrier"))
 if damage.size()>sites.size():return false
 for id in damage:
  var matching=sites.filter(func(site):return site.id==id)
  if matching.is_empty() or not game.trials.integer(damage[id],1,int(matching[0].barrier.strength)-1):return false
  if "site_scene_%d_%s"%[int(data.chapter),id] in data.get("story_seen",[]):return false
 return true

static func build(scenery,parent,game,site: Dictionary):
 var tile=point(site)
 var barrier=Node3D.new();barrier.name="FieldBarrier_"+site.id;barrier.set_meta("dynamic",true);parent.add_child(barrier)
 barrier.position=Vector3(tile.x,.015,tile.y)
 var left=remaining(game,site)
 if is_bridge(site):
  build_deck(scenery,barrier,game,tile,left)
  return
 var vertical=game.terrain(tile+Vector2i.UP)=="#" or game.terrain(tile+Vector2i.DOWN)=="#"
 if vertical:barrier.rotation.y=PI*.5
 var timber=Color("594133");var plaster=Color("d0b99a");var clay=Color("aa795c")
 if left==0:
  var upright=scenery.block(barrier,Vector3(.43,.30,0),Vector3(.065,.60,.18),timber)
  upright.name="SurvivingPost"
  for height in [.15,.21,.37,.48]:
   scenery.block(barrier,Vector3(.43,height,.093),Vector3(.052,.010,.008),Color("dfc99b"))
  for index in 5:
   var rubble=scenery.block(barrier,Vector3(-.38+.18*index,.04,(index%2-.5)*.43),Vector3(.16,.07,.11),clay if index%2 else plaster)
   rubble.rotation.y=.41*index
  return
 for sign_x in [-1,1]:
  scenery.block(barrier,Vector3(sign_x*.43,.32,0),Vector3(.065,.64,.18),timber)
 for row in 3:
  scenery.block(barrier,Vector3(0,.11+.19*row,0),Vector3(.83,.034,.15),timber)
 var fraction=float(left)/site.barrier.strength
 for i in 9:
  var x=(i%3-1)*.265
  var y=.116+floori(i/3.0)*.18
  if (i==7 or i==5) or (fraction<=.67 and i in [4,8]) or (fraction<=.34 and i in [2,6]):continue
  var piece=scenery.block(barrier,Vector3(x,y,.012),Vector3(.252,.165,.20),plaster if i%3 else clay)
  piece.rotation.z=.035 if i in [1,3,8] else -.025

static func build_deck(scenery,parent: Node3D,game,tile: Vector2i,left: int):
 var across=game.terrain(tile+Vector2i.UP)=="~" or game.terrain(tile+Vector2i.DOWN)=="~"
 if not across:parent.rotation.y=PI*.5
 var timber=Color("815d46");var brace=Color("b87644");var iron=Color("38373c")
 var height=preload("res://scripts/map_surface.gd").BRIDGE_HEIGHT-.015
 for end in [-1,1]:
  scenery.block(parent,Vector3(end*.46,height-.035,0),Vector3(.12,.13,.87),iron)
  if left==0:
   var stump=scenery.block(parent,Vector3(end*.35,height-.06,0),Vector3(.25,.075,.64),timber)
   stump.rotation.z=end*.52
   continue
  var half=Node3D.new();half.name="WestDeck" if end<0 else "EastDeck";parent.add_child(half)
  half.position=Vector3(end*.45,height,0)
  for board in 3:
   var plank=scenery.block(half,Vector3(-end*(.065+board*.153),-.02,.0),Vector3(.148,.064,.76),timber.lightened(board*.035))
   if left==1 and board==2:plank.rotation.y=end*.09
  var tie=scenery.block(half,Vector3(-end*.23,.019,0),Vector3(.42,.025,.09),brace)
  tie.rotation.y=end*.59
