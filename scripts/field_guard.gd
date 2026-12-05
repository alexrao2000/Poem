extends RefCounted
## A grounded Knight can protect one adjacent ally through the enemy phase.

const ORDER="interpose_target"

static func cost(knight: Dictionary) -> int:
 return ceili(float(knight.max_hp)/5.0)

static func adjacent(game,knight: Dictionary,ally: Dictionary) -> bool:
 return knight.hp>cost(knight) and ally.hp>0 and game.distance(knight,ally)==1 \
  and knight.get("carried_by","").is_empty() and ally.get("carried_by","").is_empty() \
  and not knight.get("airborne",false) and not ally.get("airborne",false) \
  and not game.Conditions.has(game,knight,"asleep") and game.DeathDoor.passenger(game,knight)==null \
  and game.Pair.partner(game,ally)==null

static func can_post(game,knight: Dictionary,ally: Dictionary) -> bool:
 if not game.trials.flags.interpose or knight.team!="player" or knight.job!="Knight" or ally.team!="player":return false
 if not game.can_act(knight) or knight.has(ORDER) or game.Paper.is_runner(ally):return false
 if not adjacent(game,knight,ally):return false
 return not game.units.any(func(unit):return unit.get(ORDER,"")==ally.id)

static func ready(game,ally: Dictionary) -> Dictionary:
 if not game.trials.flags.interpose or ally.team!="player":return {}
 for knight in game.units:
  if knight.get(ORDER,"")==ally.id and adjacent(game,knight,ally):return knight
 return {}

static func against(game,attacker: Dictionary,ally: Dictionary) -> Dictionary:
 return ready(game,ally) if attacker.team=="enemy" and game.phase=="enemy" else {}

static func valid_order(unit: Dictionary,in_battle: bool) -> bool:
 if not unit.has(ORDER):return true
 var ally=unit[ORDER]
 return in_battle and unit.get("team")=="player" and unit.get("job")=="Knight" and unit.get("acted")==true \
  and ally is String and not ally.is_empty() and ally!=unit.get("id")

static func clear(game,unit: Dictionary):
 unit.erase(ORDER)
 for knight in game.units:
  if knight.get(ORDER,"")==unit.id:knight.erase(ORDER)

static func valid_links(game,data: Dictionary) -> bool:
 var allies={}
 var guarded={}
 for unit in data.units:
  if unit.team=="player" and not game.Paper.is_runner(unit) and not unit.has("escaped_via"):allies[unit.id]=true
  if not unit.has(ORDER):continue
  if data.stage!="battle" or not allies.has(unit.id) or guarded.has(unit[ORDER]):return false
  guarded[unit[ORDER]]=true
 return guarded.keys().all(func(id):return allies.has(id))
