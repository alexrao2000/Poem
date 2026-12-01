extends RefCounted

static func toggle(game,rider: Dictionary) -> bool:
	if not game.trials.flags.reedwings or game.completed or rider.job!="Rider" or rider not in game.available():return false
	if rider.get("wing_mount",false):rider.erase("wing_mount")
	else:rider.wing_mount=true
	return true

static func deploy(game,unit: Dictionary,saddled: bool):
	if game.trials.flags.reedwings and unit.job=="Rider" and saddled:unit.airborne=true

static func valid(unit: Dictionary,in_battle: bool) -> bool:
	for key in ["airborne","wing_mount"]:
		if not unit.has(key):continue
		if unit.job!="Rider" or not unit[key] is bool or not unit[key]:return false
		if key=="airborne" and not in_battle:return false
	return true

static func water_targets(game) -> bool:
	return game.units.any(func(unit):return unit.get("airborne",false) and unit.hp>0) or game.trials.flags.reedwings
