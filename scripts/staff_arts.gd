extends RefCounted
## Alternate invocations share their staff's ordinary durability. Destinations
## are checked again when the cast is committed, including other formations.
const NAMES={"waymark_staff":"Recall","solace_staff":"Ward","horizon_staff":"Warp"}
const Group=preload("res://scripts/group_staff.gd")
const ActionRange=preload("res://scripts/action_range.gd")
const LATCH_ITEM="latch_staff"
const LATCH_ART="Release latch"
const LATCH_RANGE=3
const RIVET_ITEM="rivet_staff"
const RIVET_ART="Mend gear"
const LANTERN_ITEM="lantern_staff"
const LANTERN_ART="Kindle light"
const LANTERN_RANGE=5
const MIRROR_ITEM="mirror_staff"
const MIRROR_ART="Raise decoy"
const TETHER_ITEM="tether_staff"
const TETHER_ART="Draw in"
const BRIAR_ITEM="briar_staff"
const BRIAR_ART="Raise brambles"
const PREVIEW_NAMES={LATCH_ITEM:LATCH_ART,RIVET_ITEM:RIVET_ART,LANTERN_ITEM:LANTERN_ART,TETHER_ITEM:TETHER_ART,MIRROR_ITEM:MIRROR_ART,BRIAR_ITEM:BRIAR_ART}
const REPAIR_AMOUNT=4
const WARD_RESISTANCE=5
const WARP_RANGE=4
const DIRECTIONS=[Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT]
const RELEASE_STAVES={"field_staff":{},"mend_staff":{},"beacon_staff":{},"vigil_staff":{"uses":6},
 "waymark_staff":{"uses":4},"solace_staff":{"uses":6},"horizon_staff":{"uses":3},"vesper_staff":{"uses":4},
 "commons_staff":{"unlock":9,"uses":4},"lantern_staff":{"unlock":1,"uses":3}}

static func in_release_catalog(item: Dictionary) -> bool:
 return item.kind!="staff" or RELEASE_STAVES.has(item.id)

static func release_unlock(item: Dictionary) -> int:
 return int(RELEASE_STAVES.get(item.id,{}).get("unlock",item.unlock))

static func preview_name(item: String) -> String:
 return PREVIEW_NAMES.get(item,NAMES.get(item,"Cast"))

static func name_for(game,actor: Dictionary) -> String:
 if actor.get("weapon","")!="staff" or game.Conditions.muted(game,actor):return ""
 return item_art(game,game.item_for(actor).id)

static func item_art(game,id: String) -> String:
 if id=="mend_staff" and (game.trials.flags.field_venom or game.trials.flags.exposing_strikes or game.trials.flags.disarming_blows):return "Restore"
 if game.trials.flags.status_staves and id in game.Conditions.FORMS:return game.Conditions.FORMS[id]
 if game.trials.flags.staff_arts and id==Group.ITEM:return Group.ART
 if game.trials.flags.staff_arts and game.trials.flags.engineering and id==LATCH_ITEM:return LATCH_ART
 if game.trials.flags.staff_arts and game.trials.flags.durability and id==RIVET_ITEM:return RIVET_ART
 if game.trials.flags.staff_arts and id==LANTERN_ITEM and game.Fog.active(game):return LANTERN_ART
 if game.trials.flags.staff_arts and id==MIRROR_ITEM:return MIRROR_ART
 if game.trials.flags.staff_arts and id==TETHER_ITEM:return TETHER_ART
 if game.trials.flags.staff_arts and id==BRIAR_ITEM and game.Briar.supports(game.info()):return BRIAR_ART
 return NAMES.get(id,"") if game.trials.flags.staff_arts else ""

static func relocates(art: String) -> bool:
 return art in ["Recall","Warp",TETHER_ART]

static func candidates(game,actor: Dictionary) -> Array:
 var art=name_for(game,actor)
 if art in game.Conditions.BASE_ACCURACY:return game.Fog.enemies(game) if actor.team=="player" else game.living("player")
 var available=game.living(actor.team)
 if art=="Recall" and actor.team=="player":
  var patients=game.units.filter(func(unit):return unit.team==actor.team and game.DeathDoor.downed(unit) and unit.get("carried_by","").is_empty())
  patients.sort_custom(func(first,second):return first.bleed_turns<second.bleed_turns)
  available=patients+available
 return available

static func destinations(game,actor: Dictionary,recipient: Dictionary) -> Array[Vector2i]:
 var result: Array[Vector2i]=[]
 var art=name_for(game,actor)
 if art in game.Conditions.HELP:
  if game.Conditions.can_cast(game,actor,recipient,art):result.append(game.pos(recipient))
  return result
 if art==RIVET_ART:
  if not repair_choices(game,actor,recipient).is_empty():result.append(game.pos(recipient))
  return result
 if actor.team!="player" or actor.id==recipient.id:return result
 if recipient.hp<=0 and (art!="Recall" or not game.DeathDoor.downed(recipient) or recipient not in game.units):return result
 if art==TETHER_ART:
  if recipient.team!="enemy" or recipient.get("boss",false) or game.Press.part(recipient):return result
  if actor not in game.units or recipient not in game.units:return result
 elif actor.team!=recipient.team:return result
 if not game.can_act(actor) or not recipient.get("carried_by","").is_empty() or not game.Wear.usable(game,actor):return result
 var distance=game.distance(actor,recipient)
 var center=game.pos(actor)
 match art:
  "Ward":
   if distance==1 and not recipient.get("warded",false):result.append(game.pos(recipient))
  "Recall","Warp",TETHER_ART:
   var warp=art=="Warp"
   if warp:
    if distance!=1:return result
   elif distance not in [2,3]:return result
   var limited=game.Fog.active(game)
   var seen=game.Fog.sight(game) if limited else {}
   if art==TETHER_ART and limited and not seen.has(game.pos(recipient)):return result
   var occupied=game.occupied_tiles()
   var offsets=ActionRange.offsets(0,WARP_RANGE,WARP_RANGE) if warp else DIRECTIONS
   for offset in offsets:
    var tile=center+offset
    if (not limited or seen.has(tile)) and not occupied.has(tile) and game.travel_cost(recipient,game.terrain(tile))>0:
     result.append(tile)
 return result

static func invoke(game,actor: Dictionary,recipient: Dictionary,tile: Vector2i) -> bool:
 return not resolve(game,actor,recipient,tile).is_empty()

static func resolve(game,actor: Dictionary,recipient: Dictionary,tile: Vector2i,gear_id="") -> Dictionary:
 var art=name_for(game,actor)
 if art==RIVET_ART:
  if tile!=game.pos(recipient):return {}
  for choice in repair_choices(game,actor,recipient):
   if choice.item.id!=gear_id:continue
   if choice.after==choice.capacity:
    if game.trials.flags.convoy:recipient.pack=game.Supply.pack(game,recipient)
    recipient.weapon_uses.erase(gear_id)
   else:recipient.weapon_uses[gear_id]=choice.after
   finish_cast(game,actor)
   return {"art":art,"landed":true,"chance":100,"repair":choice}
  return {}
 if tile not in destinations(game,actor,recipient):return {}
 var chance=game.Conditions.accuracy(game,actor,recipient,art)
 var landed=chance>=100 or game.rng.randi_range(0,99)<chance
 var invocation={"art":art,"landed":landed,"chance":chance}
 if landed:
  var old_limit=recipient.max_hp
  var old_health=recipient.hp
  if art in game.Conditions.HELP:game.Conditions.apply(recipient,art)
  elif art=="Ward":recipient.warded=true
  else:
   recipient.x=tile.x;recipient.y=tile.y;recipient.erase("move_origin")
   game.DeathDoor.synchronize(game,recipient)
  if recipient.max_hp!=old_limit:
   invocation.health_before=int(old_health)
   invocation.limit_before=int(old_limit)
 finish_cast(game,actor)
 return invocation

static func finish_cast(game,actor: Dictionary,experience=15,uses=1):
 actor.acted=true
 game.Wear.spend(game,actor,uses);game.Workshop.practice(game,actor);game.Fatigue.exert(game,actor,2)
 if actor.team=="player":game.award_xp(actor,experience)
 game.supports.earn(game,actor)

static func latch_targets(game,caster: Dictionary) -> Array:
 if caster.team!="player" or caster not in game.units or not game.can_act(caster) or name_for(game,caster)!=LATCH_ART or not game.Wear.usable(game,caster):return []
 var origin=game.pos(caster)
 return game.available_site_scenes().filter(func(scene):
  if not scene.has("opens_tile") or game.Winch.paper_door(game.info(),scene):return false
  var gate=game.Winch.point(scene.opens_tile)
  var distance=absi(origin.x-gate.x)+absi(origin.y-gate.y)
  return distance>=1 and distance<=LATCH_RANGE and game.terrain(gate)=="#" and game.at(gate)==null and game.Fog.known(game,gate))

static func lantern_targets(game,caster: Dictionary) -> Dictionary:
 if caster.team!="player" or caster not in game.units or not game.can_act(caster) or name_for(game,caster)!=LANTERN_ART or not game.Wear.usable(game,caster):return {}
 var center=game.pos(caster)
 var bounds=game.board_size()
 var current=game.Fog.sight(game)
 var candidates={}
 game.Fog.light_radius(candidates,center,LANTERN_RANGE,bounds)
 var result={}
 for tile in candidates:
  if tile in game.staff_lights:continue
  var illuminated=game.Fog.newly_lit(tile,bounds,current)
  if not illuminated.is_empty():result[tile]=illuminated
 return result

static func kindle(game,caster: Dictionary,tile: Vector2i) -> bool:
 if not lantern_targets(game,caster).has(tile):return false
 game.staff_lights.append(tile)
 finish_cast(game,caster)
 return true

static func repair_choices(game,actor: Dictionary,recipient: Dictionary) -> Array:
 var result=[]
 if actor.team!="player" or recipient.team!=actor.team or actor not in game.units or recipient not in game.units:return result
 if name_for(game,actor)!=RIVET_ART or not game.can_act(actor) or not game.Wear.usable(game,actor):return result
 if recipient.hp<=0 or not recipient.get("carried_by","").is_empty() or game.distance(actor,recipient)!=1:return result
 var items=[game.item_for(recipient).id]
 if game.trials.flags.convoy:
  for id in game.Supply.pack(game,recipient):
   if id not in items:items.append(id)
 for id in items:
  if id==RIVET_ITEM:continue
  var item=game.Supply.stock_item(game,id)
  if item.is_empty():continue
  var capacity=game.Wear.capacity(game,item)
  var before=game.Wear.remaining(game,recipient,item)
  if before>=capacity:continue
  result.append({"item":item,"capacity":capacity,"before":before,"after":mini(capacity,before+REPAIR_AMOUNT)})
 return result
