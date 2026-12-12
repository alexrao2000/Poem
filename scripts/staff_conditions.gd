extends RefCounted
const InkSeals=preload("res://scripts/ink_seals.gd")
const WITHER="Wither"
const FORMS={"beacon_staff":"Silence","vigil_staff":"Freeze","vesper_staff":"Sleep","discord_staff":"Discord","wane_staff":WITHER,"mend_staff":"Restore"}
const RANGES={"Silence":3,"Freeze":2,"Sleep":2,"Discord":2,WITHER:3,"Restore":2}
const BASE_ACCURACY={"Silence":73,"Freeze":82,"Sleep":64,"Discord":61,WITHER:68,"Draw in":76}
const VENOM_DAMAGE=4
const VENOM_PHASES=2
const EXPOSURE_DEFENSE=3
const OVEREXTENDED="overextended"
const RECOVERY_DEFENSE=2
const PHYSICAL_WEAPONS=["sword","lance","axe","bow"]
const HELP={
 "Silence":"Silence an enemy caster within three tiles. Their spells and staff commands return after their next friendly phase.",
 "Freeze":"Root an enemy within two tiles until their next friendly phase ends. They can still fight from their square.",
 "Sleep":"Put an enemy within two tiles to sleep. They cannot move, act or counter until their next friendly phase ends. An ally can wake them with Restore.",
 "Discord":"Cast from up to two tiles away. On their next phase, the target attacks the nearest fighter they can reach. Ties favor their own side. Commanders and staff users are immune.",
 WITHER:"Reduce a foe’s maximum HP to 75% until Restore or the end of battle. Range three. Commanders are immune.",
 "Restore":"Clear Silence, Freeze, Sleep, Discord, Wither, Venom, Exposed, Disarmed and ink binding from an ally within two tiles.",
}
static func has(game,unit: Dictionary,condition: String) -> bool:
 return game.trials.flags.status_staves and unit.get(condition,false)

static func muted(game,unit: Dictionary) -> bool:
 return has(game,unit,"silenced") and unit.weapon in ["magic","staff"]

static func immobile(game,unit: Dictionary) -> bool:
 return has(game,unit,"frozen") or has(game,unit,"asleep") or unit.get(InkSeals.BOUND,false)

static func disarmed(game,unit: Dictionary) -> bool:
 return game.trials.flags.disarming_blows and unit.get("disarmed",false) and unit.weapon in PHYSICAL_WEAPONS

static func can_disarm(game,unit: Dictionary) -> bool:
 return unit.weapon in PHYSICAL_WEAPONS and not unit.get("boss",false) and not unit.has("press_role") and not disarmed(game,unit)

static func accuracy(game,actor: Dictionary,recipient: Dictionary,art: String) -> int:
 if not game.trials.flags.staff_accuracy or not BASE_ACCURACY.has(art):return 100
 return clampi(BASE_ACCURACY[art]+int(actor.pow)*2-game.combat_defense(recipient,true)*3,20,95)

static func clear(unit: Dictionary):
 unit.erase("frozen");unit.erase("silenced");unit.erase("asleep");unit.erase("disoriented")
 unit.erase("exposed");unit.erase("disarmed")
 unit.erase(InkSeals.BOUND)

static func natural_max_hp(unit: Dictionary) -> int:
 return int(unit.get("unwithered_hp",unit.get("max_hp",0)))

static func wither_limit(maximum: int) -> int:
 return maxi(1,floori(maximum*.75))

static func apply_wither(unit: Dictionary,maximum: int):
 unit.unwithered_hp=maximum
 unit.max_hp=wither_limit(maximum)
 unit.hp=mini(unit.hp,unit.max_hp)

static func clear_wither(unit: Dictionary):
 if not unit.has("unwithered_hp"):return
 unit.max_hp=natural_max_hp(unit)
 unit.erase("unwithered_hp")

static func exposure(game,unit: Dictionary) -> int:
 return EXPOSURE_DEFENSE if game.trials.flags.exposing_strikes and unit.get("exposed",false) else 0

static func heavy_weapon(game,item: Dictionary) -> bool:
 return game.trials.flags.heavy_weapon_recovery and item.get("heavy_recovery",false)

static func recovery_penalty(game,unit: Dictionary) -> int:
 return RECOVERY_DEFENSE if game.trials.flags.heavy_weapon_recovery and unit.get(OVEREXTENDED,false) else 0

static func venom_turns(game,unit: Dictionary) -> int:
 return int(unit.get("venom_turns",0)) if game.trials.flags.field_venom else 0

static func applies_venom(game,item: Dictionary,target: Dictionary) -> bool:
 return game.trials.flags.field_venom and item.get("venom",false) and not game.Press.part(target)

static func tick_venom(game,team: String) -> Dictionary:
 var losses={}
 if not game.trials.flags.field_venom:return losses
 for unit in game.living(team):
  var left=venom_turns(game,unit)
  if left<=0:continue
  var loss=mini(VENOM_DAMAGE,int(unit.hp)-1)
  unit.hp-=loss
  if left==1:unit.erase("venom_turns")
  else:unit.venom_turns=left-1
  losses[unit.id]=loss
 return losses

static func can_cast(game,actor: Dictionary,recipient: Dictionary,art: String) -> bool:
 if art not in HELP or not game.can_act(actor) or muted(game,actor) or not game.Wear.usable(game,actor):return false
 if art!="Restore" and not game.trials.flags.status_staves:return false
 if game.Press.part(recipient) or recipient.hp<=0 or recipient.id==actor.id or not recipient.get("carried_by","").is_empty():return false
 var distance=game.distance(actor,recipient)
 if distance<1 or distance>int(RANGES[art]):return false
 if art=="Restore":
  return actor.team==recipient.team and (immobile(game,recipient) or has(game,recipient,"silenced") or has(game,recipient,"disoriented") or recipient.has("unwithered_hp") or venom_turns(game,recipient)>0 or exposure(game,recipient)>0 or disarmed(game,recipient))
 if actor.team==recipient.team or (actor.team=="player" and not game.Fog.known(game,game.pos(recipient))):return false
 if art=="Freeze":return not has(game,recipient,"frozen")
 if art=="Sleep":return not has(game,recipient,"asleep")
 if art==WITHER:return recipient.max_hp>1 and not recipient.has("unwithered_hp") and not recipient.get("boss",false)
 if art=="Discord":
  return actor.team=="player" and recipient.weapon!="staff" and not recipient.get("boss",false) and not has(game,recipient,"disoriented")
 return recipient.weapon in ["magic","staff"] and not has(game,recipient,"silenced")

static func apply(recipient: Dictionary,art: String):
 match art:
  "Silence":recipient.silenced=true
  "Freeze":recipient.frozen=true;recipient.erase("canto_steps");recipient.erase("move_origin")
  "Sleep":recipient.asleep=true;recipient.erase("canto_steps");recipient.erase("move_origin")
  "Discord":recipient.disoriented=true
  WITHER:apply_wither(recipient,natural_max_hp(recipient))
  "Restore":
   clear(recipient)
   clear_wither(recipient)
   recipient.erase("venom_turns")

static func valid(unit: Dictionary,in_battle: bool,maximum: int) -> bool:
 if unit.has("unwithered_hp"):
  var original=unit.unwithered_hp
  if not in_battle or unit.has("press_role") or unit.get("boss",false) or not (original is int or original is float) or not is_finite(float(original)):return false
  if original<2 or original>maximum or original!=int(original) or unit.get("max_hp")!=wither_limit(int(original)):return false
 if unit.has("venom_turns"):
  var left=unit.venom_turns
  if not in_battle or typeof(left) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(float(left)) or left!=int(left) or left<1 or left>VENOM_PHASES:return false
 for key in ["silenced","frozen","asleep","exposed",OVEREXTENDED,InkSeals.BOUND]:
  if unit.has(key) and (not in_battle or not unit[key] is bool or not unit[key]):return false
 if unit.has("disarmed") and (not in_battle or unit.get("boss",false) or unit.has("press_role") or not unit.disarmed is bool or not unit.disarmed):return false
 if unit.has("disoriented") and (not in_battle or unit.team!="enemy" or unit.weapon=="staff" or unit.get("boss",false) or not unit.disoriented is bool or not unit.disoriented):return false
 return true
