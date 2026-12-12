extends RefCounted
## Optional teaching slots on the company record. Whole-army trials still grant
## their original skills, and a second source never doubles an effect.
const LONG_SIGHT_HIT_PENALTY=20
const VENGEANCE_MAX=8
const CHARGE_SPEED=4
const CHARGE_RUN=3
const SEAM_CHANCE=25
const BOOK={
 "wrath":{"name":"Wrath","text":"Gain 20 critical points at half HP or below."},
 "vengeance":{"name":"Vengeance","text":"Begin an ordinary axe attack at half HP or below to add one attack per three missing HP, up to eight.","job":"Corsair","weapon":"axe"},
 "cavalry_charge":{"name":"Cavalry charge","text":"Ride at least three straight tiles, then start an adjacent lance attack directly ahead. Gain four speed for determining follow-ups.","job":"Rider","weapon":"lance"},
 "sol":{"name":"Sol","text":"Critical weapon hits restore half the HP actually taken from the foe."},
 "pavise":{"name":"Pavise","text":"A Knight who holds position halves incoming sword, axe and lance damage.","job":"Knight"},
 "far_guard":{"name":"Far guard","text":"Hold position as a Bastion to halve bow and magic damage from two or more tiles away.","promotions":["bastion"]},
 "stand_fast":{"name":"Stand fast","text":"A Knight who stays put and begins a defense above half HP can counter twice.","job":"Knight"},
 "measured_guard":{"name":"Measured guard","text":"Hold position as a defending Knight to stop either fighter’s follow-ups. Opening consecutive strikes still apply.","job":"Knight"},
 "first_draw":{"name":"First draw","text":"At half HP or below, a sword Duelist takes their first legal counter before the attack.","job":"Duelist","weapon":"sword"},
 "find_the_seam":{"name":"Find the seam","text":"On your turn, each landed ordinary sword hit against an adjacent foe has a 25% chance to ignore half their base Defense.","job":"Duelist","weapon":"sword"},
 "quick_volley":{"name":"Quick volley","text":"When a Ranger initiates at half HP or below, their follow-up arrows come before the ordinary counter.","job":"Ranger","weapon":"bow"},
 "second_wind":{"name":"Second wind","text":"Once per player phase, defeat a foe on a solo attack to move and act again.","promotions":["sword_dancer","outrider","pathfinder"]},
 "long_sight":{"name":"Long sight","text":"Hold position on your turn to shoot one tile farther with a bow. The extended shot has 20 less accuracy.","promotions":["sharpshooter"]},
 "hold_the_line":{"name":"Hold the line","text":"Grounded foes end movement when they enter an adjacent square. Flyers and lone Duelists using Slip through can cross.","job":"Knight"},
 "slip_through":{"name":"Slip through","text":"Move through visible ordinary foes while traveling alone. Finish on an open tile.","job":"Duelist"},
 "last_ward":{"name":"Last ward","text":"Once per battle, survive a lethal weapon hit at 1 HP. Requires at least 2 HP before the hit.","job":"Warden","weapon":"staff"},
 "renewal":{"name":"Renewal","text":"At the start of their own phase, an uncarried Warden heals one fifth of their maximum HP, rounded down.","job":"Warden","weapon":"staff"},
 "steady_hand":{"name":"Steady hand","text":"Gain eight points of weapon accuracy."},
 "light_step":{"name":"Light step","text":"Gain ten avoid on ground with no terrain avoid bonus.","any":true},
 "field_dressing":{"name":"Field dressing","text":"Restore three extra HP on each staff heal.","weapon":"staff"}
}

static func slots(unit: Dictionary) -> int:
 return 2 if int(unit.level)>=10 else 1

static func eligible(unit: Dictionary,key: String) -> bool:
 if not BOOK.has(key):return false
 var entry=BOOK[key]
 if entry.get("any",false):return true
 if entry.has("promotions"):return unit.get("promotion","") in entry.promotions
 if entry.has("job") and unit.get("job")!=entry.job:return false
 if entry.has("weapon"):return unit.get("weapon")==entry.weapon
 return unit.get("weapon")!="staff"

static func learnable(game,unit: Dictionary,key: String) -> bool:
 if eligible(unit,key):return true
 if not unit.has("secondary_weapon"):return false
 return eligible(unit.merged({"weapon":game.primary_weapon(unit)},true),key)

static func known(game,unit: Dictionary,key: String) -> bool:
 if game.trials.flags.get(key,false):return true
 if game.trials.flags.family_traditions and unit.get("inheritance",{}).get("skill")==key and eligible(unit,key):return true
 return game.trials.flags.skill_assignment and key in unit.get("assigned_skills",[])

static func second_wind_ready(game,unit: Dictionary) -> bool:
 return game.phase=="player" and unit.get("team")=="player" and not unit.has("second_wind_from") \
  and eligible(unit,"second_wind") and known(game,unit,"second_wind") \
  and game.can_act(unit) and game.Pair.partner(game,unit)==null

static func long_sight_ready(game,unit: Dictionary) -> bool:
 var held_position=not unit.get("moved",false) or game.Winch.point(unit.get("move_origin",[-1,-1]))==game.pos(unit)
 return game.phase=="player" and unit.team=="player" and unit.weapon=="bow" and held_position \
  and eligible(unit,"long_sight") and known(game,unit,"long_sight") and game.can_act(unit)

static func renewal_available(game,unit: Dictionary) -> bool:
 return eligible(unit,"renewal") and known(game,unit,"renewal")

static func renewal_recovery(game,unit: Dictionary) -> int:
 if not renewal_available(game,unit) or game.reserve_waiting(unit) or game.Press.part(unit):return 0
 return mini(int(unit.max_hp)-int(unit.hp),floori(float(unit.max_hp)/5.0))

static func can_slip_through(game,unit: Dictionary) -> bool:
 return eligible(unit,"slip_through") and known(game,unit,"slip_through") and unit.get("carried_by","").is_empty() \
  and not unit.get("airborne",false) and game.DeathDoor.passenger(game,unit)==null

static func passable_guard(unit: Dictionary,guard) -> bool:
 return guard!=null and guard.team!=unit.team and guard.hp>0 and not guard.get("boss",false) and not guard.has("press_role")

static func holds_line(game,guard: Dictionary) -> bool:
 return eligible(guard,"hold_the_line") and known(game,guard,"hold_the_line") and guard.hp>0 \
  and not guard.get("airborne",false) and guard.get("carried_by","").is_empty() and not game.Press.part(guard) \
  and not game.reserve_waiting(guard) and not game.Conditions.has(game,guard,"asleep") and not game.Conditions.has(game,guard,"disoriented")

static func last_ward_ready(game,unit: Dictionary) -> bool:
 return unit.hp>1 and not unit.get("last_ward_spent",false) and eligible(unit,"last_ward") and known(game,unit,"last_ward")

static func vengeance_bonus(game,unit: Dictionary) -> int:
 if unit.team!=game.phase or unit.hp<=0 or unit.hp*2>unit.max_hp:return 0
 if not eligible(unit,"vengeance") or not known(game,unit,"vengeance"):return 0
 return mini(VENGEANCE_MAX,int(unit.max_hp-unit.hp)/3)

static func seam_reduction(game,unit: Dictionary,foe: Dictionary,defense: int) -> int:
 if unit.team!=game.phase or unit.team==foe.team or game.Press.part(foe):return 0
 if not eligible(unit,"find_the_seam") or not known(game,unit,"find_the_seam"):return 0
 return mini(defense,int(foe.defense)/2)

static func mount_can_charge(game,unit: Dictionary) -> bool:
 return eligible(unit,"cavalry_charge") and known(game,unit,"cavalry_charge") and game.Riding.mounted(unit) and not unit.get("airborne",false)

static func straight_run(path: Array) -> bool:
 if path.size()<=CHARGE_RUN:return false
 var delta: Vector2i=path.back()-path.front()
 return (delta.x==0 or delta.y==0) and absi(delta.x)+absi(delta.y)==path.size()-1

static func charge_target(game,unit: Dictionary) -> Vector2i:
 if not mount_can_charge(game,unit) or not game.can_act(unit):return Vector2i(-1,-1)
 if not unit.get("charge_run",false) or not unit.has("move_origin"):return Vector2i(-1,-1)
 var landing: Vector2i=game.pos(unit)
 return charge_ahead(game.Winch.point(unit.move_origin),landing)

static func charge_ahead(origin: Vector2i,landing: Vector2i) -> Vector2i:
 var run=landing-origin
 if (run.x!=0 and run.y!=0) or absi(run.x)+absi(run.y)<CHARGE_RUN:return Vector2i(-1,-1)
 return landing+Vector2i(signi(run.x),signi(run.y))

static func measured_guard_ready(game,unit: Dictionary) -> bool:
 return eligible(unit,"measured_guard") and known(game,unit,"measured_guard") and unit.hp>0 \
  and game.Lessons.holding_ground(unit) and not unit.get("airborne",false) and unit.get("carried_by","").is_empty() \
  and not game.Press.part(unit) and not game.Conditions.has(game,unit,"asleep")

static func far_guard_ready(game,unit: Dictionary) -> bool:
 return eligible(unit,"far_guard") and known(game,unit,"far_guard") and unit.hp>0 \
  and not unit.get("moved",false) and not unit.get("airborne",false) and unit.get("carried_by","").is_empty() \
  and not game.Press.part(unit) and not game.Conditions.has(game,unit,"asleep")

static func toggle(game,unit: Dictionary,key: String) -> bool:
 if not game.trials.flags.skill_assignment or game.completed or unit not in game.roster or unit.get("fallen",false) or not game.trials.joined(game,unit):return false
 if not learnable(game,unit,key):return false
 var list: Array=unit.get("assigned_skills",[]).duplicate()
 if key in list:list.erase(key)
 elif list.size()<slots(unit) and not game.trials.flags.get(key,false):list.append(key)
 else:return false
 if list.is_empty():unit.erase("assigned_skills")
 else:unit.assigned_skills=list
 return true

static func valid(game,unit: Dictionary) -> bool:
 if not unit.has("assigned_skills"):return true
 var list=unit.assigned_skills
 if not list is Array or list.size()>slots(unit) or unit.get("team","player")!="player":return false
 for key in list:
  if not key is String or not learnable(game,unit,key) or list.count(key)!=1:return false
 return true

static func restore_starting_skills(game,saved: Dictionary):
 for unit in saved.roster+saved.units:
  if unit.get("team","player")!="player" or unit.has("assigned_skills"):continue
  var starting=game.recruit_templates.get(unit.id,{}).get("assigned_skills",[])
  if not starting.is_empty() and starting.all(func(key):return learnable(game,unit,key)):
   unit.assigned_skills=starting.duplicate()
