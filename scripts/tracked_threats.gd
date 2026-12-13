extends RefCounted
## Session-only map annotations. References distinguish fresh attempts even
## when a new battle reuses exactly the same enemy IDs and statistics.
var units: Array=[]

func contains(unit) -> bool:
 return unit!=null and units.any(func(entry):return is_same(entry,unit))

func prune(game,visible_enemies=null):
 if units.is_empty():return
 var living=game.Fog.enemies(game) if visible_enemies==null else visible_enemies
 units=units.filter(func(entry):return living.any(func(unit):return is_same(entry,unit)))

func toggle(game,unit) -> bool:
 prune(game)
 if unit==null or not game.Fog.enemies(game).any(func(entry):return is_same(entry,unit)):return false
 if contains(unit):units=units.filter(func(entry):return not is_same(entry,unit))
 else:units.append(unit)
 return true

func restore_after_recall(game):
 if units.is_empty():return
 var ids=units.map(func(unit):return unit.id)
 units=game.Fog.enemies(game).filter(func(unit):return unit.id in ids)

func coverage(game,tactics,show_all: bool,selected) -> Dictionary:
 var counts={}
 var tracked={}
 if not show_all and units.is_empty() and (selected==null or selected.team!="enemy"):
  return {"counts":counts,"tracked":tracked}
 var sight=game.Fog.sight(game) if game.Fog.active(game) else null
 var enemies=game.Fog.enemies(game,sight)
 prune(game,enemies)
 var occupied=game.occupied_tiles()
 for unit in enemies:
  var pinned=contains(unit)
  if not show_all and not pinned and not is_same(unit,selected):continue
  for tile in tactics.threatened_tiles(game,unit,occupied,sight):
   counts[tile]=int(counts.get(tile,0))+1
   if pinned:tracked[tile]=true
 return {"counts":counts,"tracked":tracked}
