extends RefCounted
## Alternate invocations share their staff's ordinary durability. Destinations
## are checked again when the cast is committed, including other formations.
const NAMES={"waymark_staff":"Recall","solace_staff":"Ward","horizon_staff":"Warp"}
const Group=preload("res://scripts/group_staff.gd")
const LATCH_ITEM="latch_staff"
const LATCH_ART="Release latch"
const LATCH_RANGE=3
const WARD_RESISTANCE=5
const WARP_RANGE=4
const DIRECTIONS=[Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT]

static func name_for(game,actor: Dictionary) -> String:
 if actor.get("weapon","")!="staff" or game.Conditions.muted(game,actor):return ""
 return item_art(game,game.item_for(actor).id)

static func item_art(game,id: String) -> String:
 if id=="mend_staff" and game.trials.flags.field_venom:return "Restore"
 if game.trials.flags.status_staves and id in game.Conditions.FORMS:return game.Conditions.FORMS[id]
 if game.trials.flags.staff_arts and id==Group.ITEM:return Group.ART
 if game.trials.flags.staff_arts and game.trials.flags.engineering and id==LATCH_ITEM:return LATCH_ART
 return NAMES.get(id,"") if game.trials.flags.staff_arts else ""

static func candidates(game,actor: Dictionary) -> Array:
 var art=name_for(game,actor)
 if art in game.Conditions.BASE_ACCURACY:return game.Fog.enemies(game) if actor.team=="player" else game.living("player")
 return game.living(actor.team)

static func destinations(game,actor: Dictionary,recipient: Dictionary) -> Array[Vector2i]:
 var result: Array[Vector2i]=[]
 var art=name_for(game,actor)
 if art in game.Conditions.HELP:
  if game.Conditions.can_cast(game,actor,recipient,art):result.append(game.pos(recipient))
  return result
 if actor.team!="player" or actor.team!=recipient.team or actor.id==recipient.id or recipient.hp<=0:return result
 if not game.can_act(actor) or not recipient.get("carried_by","").is_empty() or not game.Wear.usable(game,actor):return result
 var range_to_friend=game.distance(actor,recipient)
 var center=game.pos(actor)
 match name_for(game,actor):
  "Ward":
   if range_to_friend==1 and not recipient.get("warded",false):result.append(game.pos(recipient))
  "Recall":
   if range_to_friend<2 or range_to_friend>3:return result
   for direction in DIRECTIONS:
    var tile=center+direction
    if open_tile(game,tile,recipient):result.append(tile)
  "Warp":
   if range_to_friend!=1:return result
   for y in range(-WARP_RANGE,WARP_RANGE+1):
    for x in range(-WARP_RANGE+absi(y),WARP_RANGE-absi(y)+1):
     var tile=center+Vector2i(x,y)
     if open_tile(game,tile,recipient):result.append(tile)
 return result

static func open_tile(game,tile: Vector2i,recipient: Dictionary={}) -> bool:
 return game.Fog.known(game,tile) and game.travel_cost(recipient,game.terrain(tile))>0 and game.at(tile)==null

static func invoke(game,actor: Dictionary,recipient: Dictionary,tile: Vector2i) -> bool:
 return not resolve(game,actor,recipient,tile).is_empty()

static func resolve(game,actor: Dictionary,recipient: Dictionary,tile: Vector2i) -> Dictionary:
 if tile not in destinations(game,actor,recipient):return {}
 var art=name_for(game,actor)
 var chance=game.Conditions.accuracy(game,actor,recipient,art)
 var landed=chance>=100 or game.rng.randi_range(0,99)<chance
 if art in game.Conditions.HELP:
  if landed:game.Conditions.apply(recipient,art)
 elif art=="Ward":recipient.warded=true
 else:
  recipient.x=tile.x;recipient.y=tile.y;recipient.erase("move_origin")
  game.DeathDoor.synchronize(game,recipient)
 finish_cast(game,actor)
 return {"art":art,"landed":landed,"chance":chance}

static func finish_cast(game,actor: Dictionary,experience=15,uses=1):
 actor.acted=true
 game.Wear.spend(game,actor,uses);game.Workshop.practice(game,actor);game.Fatigue.exert(game,actor,2)
 if actor.team=="player":game.award_xp(actor,experience)
 game.supports.earn(game,actor)

static func latch_targets(game,caster: Dictionary) -> Array:
 if caster.team!="player" or caster not in game.units or not game.can_act(caster) or name_for(game,caster)!=LATCH_ART or not game.Wear.usable(game,caster):return []
 var origin=game.pos(caster)
 return game.available_site_scenes().filter(func(scene):
  if not scene.has("opens_tile"):return false
  var gate=game.Winch.point(scene.opens_tile)
  var distance=absi(origin.x-gate.x)+absi(origin.y-gate.y)
  return distance>=1 and distance<=LATCH_RANGE and game.terrain(gate)=="#" and game.at(gate)==null and game.Fog.known(game,gate))
