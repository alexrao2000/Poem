extends RefCounted
## Adjacent ally actions. Displacing a carrier also displaces their passenger.
const LABELS={"give_passenger":"Hand over","take_passenger":"Take over","pair":"Pair up","dispatch":"Pass dispatch","shove":"Shove","swap":"Swap","refresh":"Dance","supply":"Give tonic"}

static func choices(game,actor: Dictionary,ally: Dictionary) -> Array[String]:
 var commands: Array[String]=[]
 if actor.team!="player" or not game.can_act(actor) or ally.team!=actor.team or ally.hp<=0:return commands
 if not ally.get("carried_by","").is_empty() or game.distance(actor,ally)!=1:return commands
 if game.trials.flags.handoffs:
  var carried=game.DeathDoor.passenger(game,actor);var other=game.DeathDoor.passenger(game,ally)
  if carried!=null and other==null:commands.append("give_passenger")
  elif other!=null and carried==null:commands.append("take_passenger")
 if game.Pair.can_join(game,actor,ally):commands.append("pair")
 if game.Courier.active(game) and game.Courier.carrying(game,actor):commands.append("dispatch")
 if game.trials.flags.field_maneuvers:
  var beyond=game.pos(ally)*2-game.pos(actor)
  if game.terrain(beyond) not in ["#","~"] and game.at(beyond)==null:commands.append("shove")
  commands.append("swap")
 if game.trials.flags.dance and actor.job=="Duelist" and ally.job!="Duelist" and ally.acted:commands.append("refresh")
 if game.trials.flags.trade_tonics and actor.potions>0 and ally.potions<2:commands.append("supply")
 return commands

static func place(game,unit: Dictionary,tile: Vector2i):
 unit.x=tile.x;unit.y=tile.y
 unit.erase("move_origin")
 game.DeathDoor.synchronize(game,unit)

static func apply(game,actor: Dictionary,ally: Dictionary,command: String) -> bool:
 if command not in choices(game,actor,ally):return false
 var start=game.pos(actor)
 var end=game.pos(ally)
 match command:
  "give_passenger","take_passenger":
   var sender=actor if command=="give_passenger" else ally
   var recipient=ally if command=="give_passenger" else actor
   var passenger=game.DeathDoor.passenger(game,sender)
   passenger.carried_by=recipient.id;passenger.erase("braced");passenger.erase("move_origin")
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
  "refresh":
   ally.acted=false;ally.moved=false;ally.erase("move_origin");ally.erase("ride_cost");ally.erase("canto_steps")
  "supply":
   actor.potions-=1;ally.potions+=1
 actor.acted=true
 game.supports.earn(game,actor)
 return true
