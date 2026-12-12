extends RefCounted
## Adjacent ally actions. Displacing a carrier also displaces their passenger.
const FieldGuard=preload("res://scripts/field_guard.gd")
const LABELS={"teach_lesson":"Teach","give_passenger":"Hand over","take_passenger":"Take over","pair":"Pair up","dispatch":"Pass dispatch","shove":"Shove","swap":"Swap","smite":"Smite","reposition":"Reposition","withdraw":"Covering withdrawal","interpose":"Interpose","refresh":"Dance","supply":"Give tonic"}
const SMITE_CLASSES=["Knight","Corsair"]

static func choices(game,actor: Dictionary,ally: Dictionary) -> Array[String]:
 var commands: Array[String]=[]
 if actor.team!="player" or game.Paper.is_runner(actor) or game.Paper.is_runner(ally) or not game.can_act(actor) or ally.team!=actor.team or ally.hp<=0:return commands
 if not ally.get("carried_by","").is_empty() or game.distance(actor,ally)!=1:return commands
 if game.Lessons.can_teach(game,actor,ally):commands.append("teach_lesson")
 if game.trials.flags.handoffs:
  var carried=game.DeathDoor.passenger(game,actor);var other=game.DeathDoor.passenger(game,ally)
  if carried!=null and other==null:commands.append("give_passenger")
  elif other!=null and carried==null:commands.append("take_passenger")
 if game.Pair.can_join(game,actor,ally):commands.append("pair")
 if game.Courier.active(game) and game.Courier.carrying(game,actor):commands.append("dispatch")
 if game.trials.flags.field_maneuvers:
  var beyond=game.pos(ally)*2-game.pos(actor)
  if game.travel_cost(ally,game.terrain(beyond))>0 and game.at(beyond)==null:commands.append("shove")
  if game.travel_cost(ally,game.terrain(game.pos(actor)))>0 and game.travel_cost(actor,game.terrain(game.pos(ally)))>0:commands.append("swap")
 if not smite_path(game,actor,ally).is_empty():commands.append("smite")
 if not reposition_path(game,actor,ally).is_empty():commands.append("reposition")
 if not withdrawal(game,actor,ally).is_empty():commands.append("withdraw")
 if FieldGuard.can_post(game,actor,ally):commands.append("interpose")
 if game.trials.flags.dance and actor.job=="Duelist" and ally.job!="Duelist" and ally.acted:commands.append("refresh")
 if game.trials.flags.trade_tonics and actor.potions>0 and ally.potions<2:commands.append("supply")
 return commands

static func smite_path(game,actor: Dictionary,ally: Dictionary) -> Array[Vector2i]:
 if not game.trials.flags.smite or actor.team!="player" or actor.job not in SMITE_CLASSES or ally.team!=actor.team:return []
 if not game.can_act(actor) or ally.hp<=0 or game.distance(actor,ally)!=1:return []
 var from=game.pos(ally)
 var step=from-game.pos(actor)
 var middle=from+step;var landing=middle+step
 var bounds=Rect2i(Vector2i.ZERO,game.board_size())
 if not bounds.has_point(landing) or game.at(game.pos(actor))!=actor or game.at(from)!=ally:return []
 for member in [actor,ally]:
  if member.get("airborne",false) or game.movement_allowance(member)<=0:return []
 for tile in [middle,landing]:
  if not game.Fog.known(game,tile) or game.at(tile)!=null:return []
 var ground=game.terrain(middle)
 if ground!="~" and game.travel_cost(ally,ground)<=0:return []
 if game.travel_cost(ally,game.terrain(landing))<=0:return []
 return [from,middle,landing]

static func reposition_path(game,actor: Dictionary,ally: Dictionary) -> Array[Vector2i]:
 if not game.trials.flags.reposition or actor.team!="player" or ally.team!=actor.team:return []
 if not game.can_act(actor) or ally.hp<=0 or game.distance(actor,ally)!=1:return []
 if game.Paper.is_runner(actor) or game.Paper.is_runner(ally):return []
 var center=game.pos(actor)
 var from=game.pos(ally)
 var landing=center*2-from
 if not Rect2i(Vector2i.ZERO,game.board_size()).has_point(landing):return []
 if game.at(center)!=actor or game.at(from)!=ally:return []
 for member in [actor,ally]:
  if member.get("airborne",false) or game.movement_allowance(member)<=0:return []
 if not game.Fog.known(game,landing) or game.at(landing)!=null:return []
 if game.travel_cost(ally,game.terrain(landing),landing)<=0:return []
 return [from,center,landing]

static func two_tile_path(game,actor: Dictionary,ally: Dictionary,command: String) -> Array[Vector2i]:
 return reposition_path(game,actor,ally) if command=="reposition" else smite_path(game,actor,ally)

static func withdrawal(game,actor: Dictionary,ally: Dictionary) -> Dictionary:
 if not game.trials.flags.covered_retreat or actor.team!="player" or ally.team!="player":return {}
 if not game.can_act(actor) or ally.hp<=0 or not ally.get("carried_by","").is_empty() or game.distance(actor,ally)!=1:return {}
 var origin=game.pos(actor);var front=game.pos(ally);var rear=origin*2-front
 if game.at(origin)!=actor or game.at(front)!=ally or game.at(rear)!=null or not game.Fog.known(game,rear):return {}
 for member in [actor,ally]:
  if member.get("airborne",false) or game.movement_allowance(member)<=0:return {}
 if game.travel_cost(actor,game.terrain(rear))<=0 or game.travel_cost(ally,game.terrain(origin))<=0:return {}
 return {"leader_from":origin,"leader_to":rear,"ally_from":front,"ally_to":origin}

static func place(game,unit: Dictionary,tile: Vector2i):
 unit.x=tile.x;unit.y=tile.y
 unit.erase("move_origin")
 game.DeathDoor.synchronize(game,unit)

static func apply(game,actor: Dictionary,ally: Dictionary,command: String) -> bool:
 if command not in choices(game,actor,ally):return false
 var start=game.pos(actor)
 var end=game.pos(ally)
 match command:
  "teach_lesson":
   actor.lesson_spent=true
   ally.field_lesson=game.Lessons.BY_CLASS[actor.job]
  "give_passenger","take_passenger":
   var sender=actor if command=="give_passenger" else ally
   var recipient=ally if command=="give_passenger" else actor
   var passenger=game.DeathDoor.passenger(game,sender)
   passenger.carried_by=recipient.id;passenger.erase("braced");passenger.erase("guard_marks");passenger.erase("move_origin")
   for lead in [sender,recipient]:lead.erase("move_origin")
   game.DeathDoor.synchronize(game,recipient)
   if recipient.has("canto_steps"):
    var budget=game.movement_allowance(recipient)-int(recipient.get("ride_cost",0))
    recipient.canto_steps=mini(recipient.canto_steps,budget)
    if recipient.canto_steps<=0:recipient.erase("canto_steps")
  "pair":game.Pair.join(game,actor,ally)
  "dispatch":game.dispatch={"carrier":ally.id}
  "shove":place(game,ally,end*2-start)
  "swap":
   place(game,actor,end)
   place(game,ally,start)
  "smite":place(game,ally,smite_path(game,actor,ally).back())
  "reposition":
   place(game,ally,start*2-end)
   ally.erase("charge_run")
  "withdraw":
   place(game,actor,start*2-end)
   place(game,ally,start)
   actor.moved=true
  "interpose":actor[FieldGuard.ORDER]=ally.id
  "refresh":
   refresh(ally)
  "supply":
   actor.potions-=1;ally.potions+=1
 actor.acted=true
 game.supports.earn(game,actor)
 return true

static func refresh(ally: Dictionary):
 ally.acted=false;ally.moved=false
 for key in ["move_origin","ride_cost","canto_steps","charge_run",FieldGuard.ORDER]:ally.erase(key)

static func chorus(game,singer: Dictionary) -> Array:
 if not game.trials.flags.rally_song or singer not in game.units or singer.team!="player" or singer.job!="Warden" or not game.can_act(singer):return []
 if game.units.any(func(u):return u.get("sang_round",false)) or game.evacuated.any(func(u):return u.get("sang_round",false)):return []
 if game.Conditions.muted(game,singer):return []
 return game.living("player").filter(func(ally):return ally.acted and ally.job not in ["Warden","Duelist"] and ally.get("carried_by","").is_empty() and game.distance(singer,ally)==1)

static func sing(game,singer: Dictionary) -> Array:
 var listeners=chorus(game,singer)
 if listeners.is_empty():return []
 for ally in listeners:refresh(ally)
 singer.sang_round=true;singer.acted=true
 game.supports.earn(game,singer)
 return listeners
