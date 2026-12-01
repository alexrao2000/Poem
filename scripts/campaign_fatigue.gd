extends RefCounted
## Only a completed chapter changes the roster's fatigue. Battle copies keep
## their own wear while a fight is in progress, including units that escape.

static func limit(unit: Dictionary) -> int:
 return maxi(5,ceili(float(unit.max_hp)/4.0))

static func resting(game,unit: Dictionary) -> bool:
 return game.trials.flags.fatigue and unit.id!="lyra" and int(unit.get("fatigue",0))>=limit(unit)

static func exert(game,unit: Dictionary,amount: int):
 if game.trials.flags.fatigue and unit.team=="player" and unit.id!="lyra":
  unit.fatigue=mini(999,int(unit.get("fatigue",0))+amount)

static func settle(game):
 var fought={}
 for unit in game.units+game.evacuated:
  if unit.team=="player":fought[unit.id]=int(unit.get("fatigue",0))
 for member in game.roster:
  if fought.has(member.id):
   if fought[member.id]>0:member.fatigue=fought[member.id]
  elif game.trials.flags.fatigue:member.erase("fatigue")

static func replace_resting(game):
 if not game.trials.flags.fatigue:return
 var chosen=game.deployed.duplicate()
 for member in game.roster:
  if resting(game,member):chosen.erase(member.id)
 if chosen.size()==game.deployed.size():return
 for member in game.available():
  if chosen.size()>=game.deployed.size():break
  if member.id not in chosen and not resting(game,member):chosen.append(member.id)
 game.deployed=chosen
