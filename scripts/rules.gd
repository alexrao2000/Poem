extends RefCounted
# The simulation has no scene, rendering, or audio dependencies.
# The movement search caches step costs per cell, with zero for blocked cells.
var content: Dictionary
var authored_chapters: Array
var equipment: Array
var promotions: Array
const Courier=preload("res://scripts/courier_objective.gd")
var dispatch: Dictionary={}
const Wear=preload("res://scripts/weapon_wear.gd")
const Supports=preload("res://scripts/supports.gd")
var supports: Supports
var browser_journal=preload("res://scripts/browser_journal.gd").new()
const MAX_LEVEL=99
const MAX_DEPLOYMENTS=12
const LEGACY_DEPLOYMENTS=6
const Growth=preload("res://scripts/level_growth.gd")
const MAX_TRAINING_SEALS_PER_CHAPTER=4
const CAMP_EXPERIENCE_AWARD=75
const CAMP_DRILL_COST=75
const MAX_CAMP_EXPERIENCE=300
const DEFAULT_COMBAT_SEED=472019
const BATTLE_RHYTHM=[0,5,10,5,0,-5,-10,-5]
const ELEMENTAL_EDGE={"ember":"gale","gale":"thunder","thunder":"ember"}
const STAT_CAPS={"max_hp":999,"pow":255,"defense":255,"resistance":255,"speed":255,"move":20}
const DEFAULT_ITEMS={"sword":"iron_sword","lance":"iron_lance","axe":"iron_axe","bow":"scout_bow","magic":"ember","staff":"field_staff"}
const PROMOTION_WEAPONS={"standard_bearer":"lance","pathfinder":"sword"}
const ENEMY_STRATEGIES=["pursue","sentry","guard","retake"]
const MAX_PATROL_STOPS=6
const Winch=preload("res://scripts/field_winch.gd")
const Anchors=preload("res://scripts/engine_anchors.gd")
const Ferries=preload("res://scripts/field_ferries.gd")
const GearDrops=preload("res://scripts/recovered_gear.gd")
const Encircle=preload("res://scripts/encircle.gd")
const Lunge=preload("res://scripts/lunge_attack.gd")
const Summons=preload("res://scripts/summoned_reserves.gd")
const AllyReserves=preload("res://scripts/ally_reserves.gd")
const Withdrawal=preload("res://scripts/commander_withdrawal.gd")
const Watch=preload("res://scripts/local_watch.gd")
const RIDGE_HIT=15
const BOW_RANGE_HIT_PER_TILE=9
const CRITICAL_MULTIPLIER=3
const RIDGE_DAMAGE=2
const RIDGE_TERRAIN=[".","p","h"]
const TERRAIN_RECOVERY_PERCENT=20
const SHELTERED_INK={"name":"Sheltered ink road","move":1,"cover":2,"avoid":10,"heal":0}
const TERRAIN_PROFILES={
 ".":{"name":"Plain","move":1,"cover":0,"avoid":0,"heal":0},
 "p":{"name":"Path","move":1,"cover":0,"avoid":0,"heal":0},
 "=":{"name":"Bridge","move":1,"cover":0,"avoid":0,"heal":0},
 "f":{"name":"Forest","move":2,"cover":2,"avoid":10,"heal":0},
 "h":{"name":"Hill","move":2,"cover":2,"avoid":10,"heal":0},
 "o":{"name":"Stronghold","move":1,"cover":2,"avoid":10,"heal":6},
 "+":{"name":"Sanctuary","move":1,"cover":0,"avoid":0,"heal":6},
 "#":{"name":"Blocked","move":0,"cover":0,"avoid":0,"heal":0},
 "~":{"name":"Water","move":0,"cover":0,"avoid":0,"heal":0}
}
var chapter: int = 0
var turn: int = 1
var phase: String = "player"
var standard_hold_turn: int = 0
var standard_defense_count: int = 0
var raid_head_start: int=0
var roster: Array = []
var recruit_templates: Dictionary = {}
var units: Array = []
var evacuated: Array=[]
var enemy_waves: Array = []
var last_ally_arrivals: Array=[]
var staff_lights: Array[Vector2i]=[]
const Paper=preload("res://scripts/paper_runner.gd")
const Decoy=preload("res://scripts/field_decoy.gd")
var field_decoy=Decoy.EMPTY
const Briar=preload("res://scripts/field_briar.gd")
var field_briar=Briar.EMPTY
var scouting_reports: Dictionary={}
var enemy_contacts: Array[Vector2i]=[]
var scouted_ground: Dictionary={}
var ink_deadlines: Dictionary={}
var bank_light_deadlines: Dictionary={}
var faded_ink_roads: Array=[]
var deployed: Array = []
var formation_order: Array = []
var forward_deployment=false
var forward_approach_token=""
var rng := RandomNumberGenerator.new()
var completed: bool = false
var camp_experience=0
var sparring_receipts={}
var rest_draughts_used: Array=[]
const Sparring=preload("res://scripts/camp_sparring.gd")
var run_id=""
var civilian_tiles={}
const Civilians=preload("res://scripts/civilian_escort.gd")
const SupportStrikes=preload("res://scripts/support_strikes.gd")
const CombatArts=preload("res://scripts/combat_arts.gd")
const Forks=preload("res://scripts/campaign_forks.gd")
const Flight=preload("res://scripts/reedwing_flight.gd")
const ReserveOrders=preload("res://scripts/reserve_orders.gd")
const Readings=preload("res://scripts/public_readings.gd")
const Lessons=preload("res://scripts/field_lessons.gd")
const Rallies=preload("res://scripts/field_rallies.gd")
const Command=preload("res://scripts/field_command.gd")
const Rain=preload("res://scripts/field_rain.gd")
const Snow=preload("res://scripts/field_snow.gd")
const Crosswinds=preload("res://scripts/field_crosswinds.gd")
const Press=preload("res://scripts/armored_press.gd")
const Battalions=preload("res://scripts/battalions.gd")
const Retraining=preload("res://scripts/class_transfer.gd")
const Families=preload("res://scripts/family_traditions.gd")
const Skills=preload("res://scripts/camp_skills.gd")
const FieldAssists=preload("res://scripts/field_assists.gd")
const FieldGuard=preload("res://scripts/field_guard.gd")
const Flood=preload("res://scripts/flood_surge.gd")
const InkSeals=preload("res://scripts/ink_seals.gd")
var last_ink_seals: Array=[]
var rewind=preload("res://scripts/tactical_rewind.gd").new()
var last_surge: Dictionary={}
var last_venom: Dictionary={}
var last_renewals: Dictionary={}
var bell_uses: Dictionary={}
const Bells=preload("res://scripts/tide_bells.gd")
var wall_damage: Dictionary={}
const Barriers=preload("res://scripts/field_barriers.gd")
var surrenders: Dictionary={}
const Surrender=preload("res://scripts/field_surrender.gd")
const Commanders=preload("res://scripts/commanders.gd")
const Outcomes=preload("res://scripts/story_outcomes.gd")
var convoy: Dictionary={}
const Supply=preload("res://scripts/supply_convoy.gd")
const Armory=preload("res://scripts/field_armory.gd")
const Fatigue=preload("res://scripts/campaign_fatigue.gd")
const Conditions=preload("res://scripts/staff_conditions.gd")
const StaffArts=preload("res://scripts/staff_arts.gd")
const GroupStaff=preload("res://scripts/group_staff.gd")
const Treasure=preload("res://scripts/field_treasure.gd")
const Raids=preload("res://scripts/chest_raids.gd")
const SupplyPosts=preload("res://scripts/supply_posts.gd")
const Evac=preload("res://scripts/field_evacuation.gd")
const Workshop=preload("res://scripts/weapon_workshop.gd")
const Fog=preload("res://scripts/field_visibility.gd")
const Canto=preload("res://scripts/mounted_retreat.gd")
const Riding=preload("res://scripts/field_dismount.gd")
const Parley=preload("res://scripts/field_parley.gd")
const Pair=preload("res://scripts/paired_formation.gd")
const DeathDoor=preload("res://scripts/death_door.gd")
var rescue_window: int
var death_door=false
var action_saves=false
var permadeath=false
var battle_supports: Dictionary={}
var trials=preload("res://scripts/campaign_trials.gd").new()
var story_seen: Array = []
var story_limit=128
var ridges_by_chapter={}

func _init(campaign: Dictionary={}):
	content = JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json")) if campaign.is_empty() else campaign.duplicate(true)
	var stock_story: Array=[]
	if campaign.is_empty():
		stock_story=JSON.parse_string(FileAccess.get_file_as_string("res://data/story.json")).chapters
		var reed_legacy={"chapter":1,"fields":JSON.parse_string(FileAccess.get_file_as_string("res://data/reed_crossing_25x18.json")),"remove":["hard_brief"]}
		content.battle_revisions={}
		for signature in ["659aa3c80481e86e0e8659b9704230746f51834db4324297054d6b5213f8150b","c5673b5ed261a6c9888ff40c4fd759cf79c296479ece0727f42cd06cbd80ebb3","07c512efc6da5f3f2f5d12b8b59ad57aabd7b44b3dcf591a0320f2fbd65a76f4"]:
			content.battle_revisions[signature]=reed_legacy
		content.battle_revisions["92dee1d663c5cd9c54d7f10dc7e06db7e379f1a812eb10e2361402c858283776"]={
			"chapter":1,"fields":reed_before_toll_lamp(content.chapters[1]),"remove":["hard_brief"]}
		content.battle_revisions["fbd5c31bde14dfde3f450f7fe153bbcb1b2c01374b7f0c39678d417e856a2a02"]={
			"chapter":1,"fields":reed_before_toll_relief(content.chapters[1]),"remove":["hard_brief"]}
		content.battle_revisions["8558eb677c16218679f292408da367233b710464dd31ad8729c2f7c246e9d37f"]={
			"chapter":2,"fields":greywood_before_plank_lamp(content.chapters[2]),"remove":["hard_brief"]}
		content.battle_revisions["51e9185b7a33c687a774ed16a2d033bba49c1c9d7d126bec3143752850c029ab"]={
			"chapter":2,"fields":greywood_before_charcoal_guard(content.chapters[2]),"remove":["hard_brief"]}
		register_hallow_infirmary_revisions(content.battle_revisions,content.chapters[3],3)
		register_kingsroad_wagon_barn_revision(content.battle_revisions,content.chapters[4],4)
		register_glass_breakwater_revisions(content.battle_revisions,content.chapters[5],5)
		register_windscar_ravine_revisions(content.battle_revisions,content.chapters[6],6)
		register_aqueduct_overflow_revisions(content.battle_revisions,content.chapters[7],7)
		register_starfall_dispatch_revisions(content.battle_revisions,content.chapters[8],8)
		register_reddeep_yard_revisions(content.battle_revisions,content.chapters[9],9)
	rescue_window=int(content.get("rescue_window",DeathDoor.DEFAULT_RESCUE_WINDOW))
	supports=Supports.new(content.get("bonds"),content.chapters.size())
	for index in content.chapters.size():
		var level=content.chapters[index]
		if index<stock_story.size():
			for beat in stock_story[index].get("outcomes",[]):
				var token=Outcomes.token(Outcomes.stock_source(beat,index),beat.event)
				if beat.has("bridge"):Outcomes.add_promised_bridge(level,beat,token)
				if beat.has("approach"):Outcomes.add_forward_approach(level,beat,token)
				if beat.has("signal"):
					if not level.has("opening_signals"):level.opening_signals={}
					level.opening_signals[beat.signal]={"token":token,"seen":beat.seen}
				if beat.has("reserve_route"):ReserveOrders.add_alternate_arrival(level,beat,token)
				if beat.has("hazard_turn"):Flood.add_alternate_opening(level,beat,token)
		if level.has("ridges"):
			var ridges={}
			for tile in level.ridges:ridges[Vector2i(tile[0],tile[1])]=true
			ridges_by_chapter[index]=ridges
		if level.has("march_fork"):story_limit+=1
		if GearDrops.has_carriers(level):story_limit+=2
		if level.get("track_commander_fate",false):story_limit+=1
		if level.has("commander_withdrawal"):story_limit+=1
		if level.has("exits"):story_limit+=1
		var relays=Fog.relay_sites(level).size()
		if relays>0:story_limit+=1+relays
		story_limit+=Fog.reflectors(level).size()
		if level.get("field_setting","")=="storybook":
			story_limit+=level.get("site_scenes",[]).filter(func(site):return site.has("floodgate")).size()
			story_limit+=level.get("site_scenes",[]).filter(func(site):return site.get("floodgate",{}).get(Winch.PRESS,false)).size()
		story_limit+=level.get("site_scenes",[]).filter(func(site):return site.get("floodgate",{}).has("raises")).size()
		story_limit+=level.get("site_scenes",[]).filter(func(site):return site.has(ReserveOrders.BLOCK_DECK)).size()
		story_limit+=level.get("ally_talks",[]).size()
		story_limit+=Surrender.named_passes(level).size()
		story_limit+=Commanders.field_challenge_tokens(index,level).size()
		story_limit+=level.get("site_scenes",[]).filter(func(site):return site.get("escort",{}).has("refuge")).size()
		story_limit+=2*Civilians.holding_sites(level).size()
		if not Ferries.escort_sites(level).is_empty():
			story_limit+=level.get("site_scenes",[]).filter(func(site):return site.has("escort")).size()
		story_limit+=2+level.get("exchanges",[]).size()+level.get("phase_scenes",[]).size()+level.get("site_scenes",[]).size()+(1 if level.has("dispatch") else 0)
		if level.has("hard_bonuses"):trials.chapter_hard_bonuses[index]=level.hard_bonuses
	for template in content.roster:recruit_templates[template.id]=template
	for legacy in content.legacy_recruits:recruit_templates[legacy.unit.id]=legacy.unit
	trials.configure_section_starts(content.section_starts,content.chapters.size())
	if content.has("trial_scenes"):
		trials.scenes=content.trial_scenes
		trials.scene_titles=content.trial_titles
	if content.has("legacy_stock"):trials.legacy_stock=content.legacy_stock
	if content.has("sacrifice_tuning"):trials.sacrifice_tuning=trials.resolved_sacrifice_tuning(content.sacrifice_tuning)
	if content.has("retry_tuning"):trials.retry_tuning=trials.resolved_retry_tuning(content.retry_tuning)
	equipment = JSON.parse_string(FileAccess.get_file_as_string("res://data/equipment.json"))
	var balance=content.get("equipment_tuning",{})
	for index in equipment.size():
		var item=equipment[index]
		if balance.has(item.id):equipment[index]=item.merged(balance[item.id],true)
	promotions = JSON.parse_string(FileAccess.get_file_as_string("res://data/promotions.json"))
	authored_chapters=content.chapters
	new_campaign()

func new_campaign(permadeath_enabled=false):
	if content.has("battle_revisions"):content.chapters=authored_chapters
	rewind.reset()
	run_id=""
	camp_experience=0
	sparring_receipts.clear()
	rest_draughts_used.clear()
	permadeath=permadeath_enabled
	death_door=false;action_saves=false;trials.reset()
	bell_uses.clear();wall_damage.clear();surrenders.clear();convoy.clear()
	chapter = 0
	turn = 1
	phase = "player"
	clear_standard_defense()
	raid_head_start=0
	dispatch={}
	civilian_tiles.clear();evacuated.clear();units.clear()
	enemy_waves.clear()
	staff_lights.clear()
	field_decoy=Decoy.EMPTY
	field_briar=Briar.EMPTY
	scouting_reports.clear()
	enemy_contacts.clear()
	scouted_ground.clear()
	ink_deadlines.clear();bank_light_deadlines.clear();faded_ink_roads.clear()
	completed = false
	story_seen.clear()
	supports.state.clear();battle_supports.clear()
	rng.seed = DEFAULT_COMBAT_SEED
	roster = content.roster.duplicate(true)
	for u in roster:initialize_recruit(u)
	deployed = content.get("opening_company",["lyra", "oren", "sera", "ivo"]).duplicate()
	formation_order.clear()
	forward_deployment=false
	forward_approach_token=""

func initialize_recruit(unit: Dictionary):
	unit.erase("growth_rates")
	unit.fallen=false;unit.fallen_chapter=-1
	var training=int(unit.join)
	unit.level=1+training;unit.xp=0
	unit.hp+=training*2;unit.pow+=training
	unit.defense+=training/2;unit.resistance+=training/2
	unit.max_hp=unit.hp
	normalize_equipment(unit)

func enlist_legacy_recruit(template: Dictionary):
	if roster.any(func(unit):return unit.id==template.id):return
	var unit=template.duplicate(true)
	initialize_recruit(unit)
	roster.append(unit)

func available() -> Array:
	return roster.filter(func(u): return trials.joined(self,u) and not u.get("fallen",false))

func lost_ids(include_current=false) -> Array:
	var ids=roster.filter(func(u):return u.get("fallen",false)).map(func(u):return u.id)
	if include_current and permadeath:
		for u in units:
			if u.team=="player" and u.hp<=0 and not DeathDoor.downed(u) and not Paper.is_runner(u) and u.id not in ids:ids.append(u.id)
			if u.has("parley_id") and u.hp<=0 and u.parley_id not in ids:ids.append(u.parley_id)
	return ids

func bond_available(entry: Dictionary) -> bool:
	var recruits=available().map(func(u):return u.id)
	return entry.members.all(func(id):return id in recruits)

func info() -> Dictionary:
	return content.chapters[chapter]

func phase_scene_token(scene: Dictionary) -> String:
	return "phase_scene_%d_%s"%[chapter,scene.id]

func pending_phase_scenes() -> Array:
	return info().get("phase_scenes",[]).filter(func(scene):
		var due=phase=="enemy" and standard_hold_turn==turn if scene.get("on_defense",false) else scene.turn==turn and scene.phase==phase
		if scene.get("on_countermarch",false):
			due=phase=="enemy" and primary_standard_claimed() and living("enemy").any(func(unit):return unit.ai=="retake" and can_act(unit))
		if not due or scene.lines.is_empty() or phase_scene_token(scene) in story_seen:return false
		match scene.get("weather",""):
			"rain":return Rain.active(self)
			"snow":return Snow.active(self)
		return true)

func site_scene_token(scene: Dictionary,chapter_index=-1) -> String:
	return "site_scene_%d_%s"%[chapter if chapter_index<0 else chapter_index,scene.id]

func site_scene_seen(scene: Dictionary) -> bool:
	return site_scene_token(scene) in story_seen or ReserveOrders.late_token(chapter,scene.id) in story_seen

static func personal_visits(scene: Dictionary) -> Dictionary:
	if scene.has("personal_visits"):return scene.personal_visits
	var personal=scene.get("personal_visit",{})
	return {} if personal.is_empty() else {personal.recruit:personal.lines}

static func personal_visit_lines(scene: Dictionary,visitor_id: String) -> Array:
	return personal_visits(scene).get(visitor_id,[])

func site_scene_lines(scene: Dictionary) -> Array:
	if ReserveOrders.late_visit_available(self,scene):return scene[ReserveOrders.LATE_DIALOGUE]
	var visits=personal_visits(scene)
	if not visits.is_empty():
		var visitor=site_visitor(scene)
		if visitor!=null:
			var lines=visits.get(visitor.id,[])
			if not lines.is_empty():return lines
	return scene.lines

func site_recruit(scene: Dictionary) -> Dictionary:
	var id=scene.get("recruit","")
	if id.is_empty():return {}
	for member in roster:
		if member.id==id and not member.get("fallen",false) and not trials.joined(self,member):return member
	return {}

func unread_site_scene(scene: Dictionary) -> bool:
	if not Winch.site_discovered(self,scene) or scene.get(InkSeals.FIELD,false):return false
	if scene.has(Treasure.BURIED_CACHE):return false
	if scene.has(Ferries.FIELD):return false
	if scene.id==Flood.stop_scene(info()) and Flood.is_steam(info()) and not Flood.enabled(self,info()):return false
	if scene.id==Crosswinds.stop_scene(info()) and not Crosswinds.windbreak_available(self,scene):return false
	if ReserveOrders.spent(self,scene):return false
	if scene.has("supply_post"):return SupplyPosts.pending(self,scene)
	if scene.has("armory"):return Armory.pending(self,scene)
	if scene.has("siege"):return trials.flags.siege_bells
	if scene.has(Fog.REFLECTOR) and not Fog.active(self):return false
	if Fog.active(self) and scene.get("signal_light",false) and Fog.signal_snuffed(self,scene):return true
	if scene.has("floodgate") and Winch.blot_token(chapter,scene) in story_seen:return trials.flags.engineering
	if scene.has("escort") or site_scene_seen(scene):return false
	if scene.has(Anchors.FIELD):return trials.flags.engine_anchors
	if scene.has("barrier"):return trials.flags.barriers
	if scene.has("chest"):return trials.flags.treasure and Treasure.stocked(scene,story_seen) and Raids.state(self,scene).is_empty()
	if scene.has("floodgate"):return trials.flags.engineering
	if scene.has("opens_tile") and not trials.flags.engineering:return false
	if scene.has("opens_tile") or (scene.get("signal_light",false) and Fog.active(self)):return true
	if not scene.get("stop_reserve","").is_empty():
		return enemy_waves.any(func(wave):return wave.unit.name==scene.stop_reserve) or ReserveOrders.late_visit_available(self,scene)
	if not scene.lines.is_empty() or scene.get("refill_tonics",false) or not site_recruit(scene).is_empty() or scene.id==Flood.stop_scene(info()):return true
	var visits=personal_visits(scene)
	return not visits.is_empty() and living("player").any(func(unit):return not visits.get(unit.id,[]).is_empty())

func available_site_scenes() -> Array:
	return info().get("site_scenes",[]).filter(unread_site_scene)

func site_events_at(tile: Vector2i) -> Array:
	return available_site_scenes().filter(func(scene):return Vector2i(scene.position[0],scene.position[1])==tile)

func site_visitor(scene: Dictionary,preview=false):
	if scene.has(Anchors.FIELD):return null
	if Winch.paper_door(info(),scene):return null
	if scene.has("chest") or scene.has(Treasure.BURIED_CACHE) or scene.has("barrier") or scene.has("siege") or scene.has("floodgate") or scene.has("armory"):return null
	if not ReserveOrders.deck_clear(self,scene):return null
	var unit=at(Vector2i(scene.position[0],scene.position[1]))
	if phase!="player" or unit==null or unit.team!="player" or unit.hp<=0 or Paper.is_runner(unit) or Canto.eligible(self,unit):return null
	if scene.has(Fog.REFLECTOR) and unit.get("airborne",false):return null
	if scene.id==Crosswinds.stop_scene(info()) and unit.get("airborne",false):return null
	if preview:
		if not can_act(unit):return null
	elif not unit.acted and Winch.point(unit.get("second_wind_from",[-1,-1]))!=pos(unit):return null
	var can_refill=scene.get("refill_tonics",false) and unit.potions<2
	var has_dialogue=not scene.lines.is_empty() or not personal_visit_lines(scene,unit.id).is_empty()
	if not has_dialogue and not can_refill and not scene.has("supply_post") and site_recruit(scene).is_empty() and scene.get("stop_reserve","").is_empty() and not scene.has("opens_tile") and not (scene.get("signal_light",false) and Fog.active(self)) and scene.id!=Flood.stop_scene(info()):return null
	return unit

func site_action_label(scene: Dictionary) -> String:
	var label=scene.get("action_label","").strip_edges()
	if scene.has("stop_reserve") and not enemy_waves.any(func(wave):return wave.unit.name==scene.stop_reserve):
		label=scene.get("late_action_label","").strip_edges()
		if not label.is_empty() and not ReserveOrders.late_visit_available(self,scene):return ""
	if label.is_empty() or site_visitor(scene,true)==null:return ""
	if scene.get("signal_light",false) and (not Fog.active(self) or Fog.signal_lit(self,scene)):return ""
	return label

func pending_site_scenes() -> Array:
	if phase!="player":return []
	return available_site_scenes().filter(func(scene):return site_visitor(scene)!=null)

func complete_site_scene(scene: Dictionary) -> Dictionary:
	if not unread_site_scene(scene):return {}
	var visitor=site_visitor(scene)
	if visitor==null:return {}
	return record_site_scene(scene,visitor)

func release_latch(caster: Dictionary,scene: Dictionary) -> Dictionary:
	if scene not in StaffArts.latch_targets(self,caster):return {}
	StaffArts.finish_cast(self,caster)
	return record_site_scene(scene,caster)

func record_site_scene(scene: Dictionary,visitor: Dictionary) -> Dictionary:
	if scene.has(ReserveOrders.BLOCK_DECK) and (not unread_site_scene(scene) or not ReserveOrders.deck_clear(self,scene)):return {}
	if ReserveOrders.late_visit_available(self,scene):
		story_seen.append(ReserveOrders.late_token(chapter,scene.id))
		return {"visited_late":true}
	if scene.get("signal_light",false) and Fog.signal_snuffed(self,scene):
		story_seen.erase(Fog.snuff_token(chapter,scene))
		return {"lit":true,"relit":true}
	var diverted=scene.id==Flood.stop_scene(info()) and Flood.active(self)
	var sheltered=Crosswinds.windbreak_available(self,scene)
	story_seen.append(site_scene_token(scene))
	var result={}
	if diverted:result.diverted=true
	if sheltered:result.sheltered_crosswind=true
	if scene.get("signal_light",false) and Fog.active(self):result.lit=true
	if scene.has("opens_tile"):result.opened=scene.opens_tile.duplicate()
	if not scene.get("stop_reserve","").is_empty() and enemy_waves.any(func(wave):return wave.unit.name==scene.stop_reserve):
		enemy_waves=enemy_waves.filter(func(wave):return wave.unit.name!=scene.stop_reserve)
		result.intercepted=scene.stop_reserve
		if scene.has(ReserveOrders.BLOCK_DECK):
			story_seen.append(ReserveOrders.blockade_token(chapter,scene))
			result.blockaded=scene[ReserveOrders.BLOCK_DECK].duplicate()
	var warning=site_reserve_warning(scene)
	if not warning.is_empty():result.reserve_warning=warning
	if scene.get("refill_tonics",false) and visitor.potions<2 and not Paper.is_runner(visitor):
		visitor.potions=2
		result.resupplied=visitor.name
	var recruit=site_recruit(scene)
	if not recruit.is_empty():
		trials.volunteers.append(recruit.id)
		trials.log_event(recruit.name+" joined the company at a battlefield site.")
		result.recruited=recruit.name
	return result

func board_size() -> Vector2i:
	return Vector2i(info().map[0].length(),info().map.size())

func objective_position() -> Vector2i:
	var point=info().get("objective_position",[12,4])
	return Vector2i(point[0],point[1])

static func standard_tiles(level: Dictionary) -> Array[Vector2i]:
	var result: Array[Vector2i]=[]
	if level.get("objective")!="seize":return result
	for point in [level.get("objective_position",[12,4])]+level.get("extra_standards",[]):
		result.append(Vector2i(point[0],point[1]))
	return result

static func marked_objective_tiles(level: Dictionary) -> Array[Vector2i]:
	if level.get("objective")=="defend":
		var point=level.objective_position
		return [Vector2i(point[0],point[1])]
	return standard_tiles(level)

func mission_tiles() -> Array[Vector2i]:
	if Evac.active(self):return Evac.points(self)
	if dispatch_is_objective():return [Courier.position(self),Courier.destination(self)]
	return marked_objective_tiles(info())

func capture_tiles() -> Array[Vector2i]:
	if Evac.active(self) or dispatch_is_objective():return []
	return standard_tiles(info())

func primary_standard_claimed() -> bool:
	return not capture_tiles().is_empty() and standard_claim(objective_position())=="player"

func is_defense_tile(tile: Vector2i) -> bool:
	return not dispatch_is_objective() and info().objective=="defend" and tile==objective_position()

func dispatch_is_objective() -> bool:
	return Courier.active(self) and Courier.required(info())

func defense_lost() -> bool:
	if info().objective!="defend":return false
	var occupant=at(objective_position())
	return occupant!=null and occupant.team=="enemy" and occupant.hp>0

static func standard_hold_required(level: Dictionary) -> bool:
	return level.objective=="seize" and level.get("hold_enemy_phase",false)

static func standard_defense_length(level: Dictionary) -> int:
	return int(level.get("hold_enemy_phases",1)) if standard_hold_required(level) else 0

func all_standards_held() -> bool:
	var tiles=capture_tiles()
	return not tiles.is_empty() and tiles.all(ally_holds_standard)

func clear_standard_defense():
	standard_hold_turn=0
	standard_defense_count=0

func local_companies() -> Dictionary:
	var result={}
	if not trials.flags.local_companies:return result
	var posts=info().get("local_companies",[])
	for index in posts.size():
		var aid=posts[index]
		if (aid.token in story_seen)==aid.seen and not Watch.represented(self,index):result[Winch.point(aid.position)]=aid.company
	return result

func standard_claim(tile: Vector2i) -> String:
	var occupant=at(tile)
	if occupant!=null and occupant.hp>0 and not Paper.is_runner(occupant):return occupant.team
	return "local" if local_companies().has(tile) else "unheld"

func commander_standard(level: Dictionary) -> bool:
	return trials.flags.commander_standard and level.objective=="seize" and not (trials.flags.courier and Courier.required(level)) and not (trials.flags.evacuation and level.has("exits"))

func leader_name() -> String:
	return recruit_templates.lyra.name

func commander_standard_active() -> bool:
	return commander_standard(info()) and not Evac.active(self) and units.any(func(unit):return unit.team=="player" and unit.id=="lyra")

func primary_requires_leader(tile: Vector2i) -> bool:
	return tile==objective_position() and commander_standard_active()

func ally_holds_standard(tile: Vector2i) -> bool:
	if primary_requires_leader(tile):
		var occupant=at(tile)
		return occupant!=null and occupant.id=="lyra" and occupant.team=="player" and occupant.hp>0
	return standard_claim(tile) in ["player","local"]

func must_deploy_leader() -> bool:
	return trials.release_rules or trials.flags.reset_pressure or (trials.flags.section_restarts and permadeath) or commander_standard(info())

func ensure_leader():
	Fatigue.replace_resting(self)
	if not must_deploy_leader():return
	deployed.erase("lyra");deployed.push_front("lyra");deployed=deployed.slice(0,int(info().deployment))

func deployment_slots(use_formation=true) -> Array:
	var capacity=int(info().deployment)
	var chosen=deployed.duplicate()
	if must_deploy_leader():
		chosen.erase("lyra");chosen.push_front("lyra");chosen=chosen.slice(0,capacity)
	var ready=available().filter(func(unit):return unit.id in chosen and not Fatigue.resting(self,unit)).slice(0,capacity).map(func(unit):return unit.id)
	var slots=[];slots.resize(capacity);slots.fill("")
	if use_formation:
		for index in range(mini(slots.size(),formation_order.size())):
			if formation_order[index] in ready:slots[index]=formation_order[index]
	for id in ready:
		if id not in slots:slots[slots.find("")]=id
	return slots

static func authored_approaches(level: Dictionary) -> Array:
	var authored=[level.get("forward_approach",{})]+level.get("additional_approaches",[])
	return authored.filter(func(approach):return not approach.is_empty())

static func forward_approaches(level: Dictionary,seen: Array) -> Array:
	return authored_approaches(level).filter(func(approach):return (approach.token in seen)==approach.seen)

static func forward_approach(level: Dictionary,seen: Array,token="") -> Dictionary:
	for approach in forward_approaches(level,seen):
		if token.is_empty() or approach.token==token:return approach
	return {}

func deployment_approach() -> Dictionary:
	return forward_approach(info(),story_seen,forward_approach_token) if forward_deployment else {}

func deployment_tiles() -> Array:
	var tiles=info().get("deployment_positions",[[1,3],[1,4],[1,5],[2,3],[2,4],[2,5]])
	var approach=deployment_approach()
	if approach.is_empty():return tiles
	var forward=approach.positions
	return tiles.slice(0,tiles.size()-forward.size())+forward

func deployment_units() -> Array:
	var ready=available();var result=[]
	for id in deployment_slots():
		for unit in ready:
			if unit.id==id:result.append(unit)
	return result

func set_formation_order(order: Array) -> bool:
	var expected=deployment_slots(false).filter(func(id):return not id.is_empty())
	if order.size()!=int(info().deployment):return false
	var seen=[]
	for id in order:
		if not id is String:return false
		if id.is_empty():continue
		if id not in expected or id in seen:return false
		seen.append(id)
	if seen.size()!=expected.size():return false
	formation_order=order.duplicate()
	return true

func enemy_formation() -> Array:
	# Optional support joins fresh deployments; saved battles retain their exact units.
	var formation=info().enemies.duplicate(true)
	if trials.flags.hard_campaign:formation.append_array(info().get("hard_enemies",[]).duplicate(true))
	if info().has("reserve_routes"):
		for entry in formation:
			var alternate=ReserveOrders.alternate_arrival(info(),entry.get("name",""),story_seen)
			if alternate.is_empty():continue
			entry.position=alternate.position.duplicate()
			if alternate.has("turn"):entry.arrival_turn=alternate.turn
	return formation

func battle_copy(recruit: Dictionary,tile: Vector2i) -> Dictionary:
	var unit=recruit.duplicate(true)
	unit.x=tile.x;unit.y=tile.y
	unit.hp=unit.max_hp;unit.team="player"
	Flight.deploy(self,unit,unit.get("wing_mount",false))
	Riding.apply_field(unit,Riding.restricted(self))
	unit.acted=false;unit.moved=false;unit.potions=2
	Wear.draw_spare(self,unit)
	return unit

func start_battle():
	last_ally_arrivals.clear()
	last_ink_seals.clear()
	story_seen.erase(Withdrawal.token(chapter))
	Ferries.reset(self)
	story_seen.erase(GearDrops.token(chapter))
	story_seen.erase(GearDrops.theft_token(chapter))
	rewind.reset()
	staff_lights.clear()
	field_decoy=Decoy.EMPTY
	field_briar=Briar.EMPTY
	scouting_reports.clear()
	enemy_contacts.clear()
	scouted_ground.clear()
	ink_deadlines.clear();bank_light_deadlines.clear();faded_ink_roads.clear()
	last_surge.clear()
	last_venom.clear()
	last_renewals.clear()
	Raids.reset_transit(self)
	bell_uses.clear();wall_damage.clear();surrenders.clear()
	for terms in [Surrender.PASS,Surrender.ARMS,Surrender.TRUCE]:story_seen.erase(Surrender.story_token(chapter,terms))
	for key in Surrender.named_passes(info()):story_seen.erase(Surrender.named_pass_token(chapter,key))
	for token in Commanders.field_challenge_tokens(chapter,info()):story_seen.erase(token)
	if info().get("track_commander_fate",false):
		for event in Outcomes.COMMANDER_EVENTS:story_seen.erase(Outcomes.token(chapter,event))
	civilian_tiles.clear();evacuated.clear()
	for gate in info().get("exits",[]):story_seen.erase(Evac.token(chapter,gate.id))
	story_seen.erase(Evac.left_wounded_token(chapter))
	dispatch={}
	story_seen.erase(Readings.token(chapter))
	for hold in [true,false]:story_seen.erase(Readings.order_token(chapter,hold))
	story_seen.erase(Fog.relay_token(chapter))
	for site in Fog.contestable_sites(info()):story_seen.erase(Fog.snuff_token(chapter,site))
	story_seen.erase("dispatch_delivered_%d"%chapter)
	var flood_stop=Flood.stop_scene(info())
	if not flood_stop.is_empty():story_seen.erase(site_scene_token({"id":flood_stop}))
	var windbreak=Crosswinds.stop_scene(info())
	if not windbreak.is_empty():story_seen.erase(site_scene_token({"id":windbreak}))
	for site in info().get("site_scenes",[]):
		if site.has("escort"):story_seen.erase(Readings.covered_token(chapter,site.id))
		if site.has("floodgate"):
			story_seen.erase(Winch.blot_token(chapter,site))
			story_seen.erase(Winch.raised_token(chapter,site.id))
		if site.has("escort"):
			story_seen.erase(Civilians.taken(chapter,site.id));story_seen.erase(site_scene_token(site))
			story_seen.erase(Civilians.guided(chapter,site.id));story_seen.erase(Civilians.sheltered_elsewhere(chapter,site.id))
			story_seen.erase(Civilians.held(chapter,site.id));story_seen.erase(Civilians.freed(chapter,site.id))
			story_seen.erase(Civilians.ferry_passage(chapter,site.id));story_seen.erase(Civilians.ferry_shelter(chapter,site.id))
		if site.has("chest"):story_seen.erase(Treasure.key_token(self,site))
		if site.has("supply_post"):
			story_seen.erase(SupplyPosts.token(chapter,site.id));story_seen.erase(site_scene_token(site))
		if site.has(Fog.REFLECTOR):story_seen.erase(Fog.turned_token(chapter,site))
		if site.has(Anchors.FIELD) or site.has(InkSeals.FIELD) or site.has("reading") or site.has("siege") or site.has("barrier") or site.has("stop_reserve") or site.has("opens_tile") or site.has("floodgate") or site.has("armory") or site.get("signal_light",false):story_seen.erase(site_scene_token(site))
	if trials.flags.ally_reserves:
		for order in info().get("ally_reserves",[]):
			if order.has("signal"):story_seen.erase(site_scene_token({"id":order.signal}))
	for site in Fog.signals_ready_at_deployment(self,info()):story_seen.append(site_scene_token(site))
	ensure_leader()
	trials.capture_section(self)
	Civilians.begin_detentions(self)
	battle_supports=supports.state.duplicate(true)
	units.clear()
	enemy_waves.clear()
	turn = 1
	phase = "player"
	clear_standard_defense()
	raid_head_start=int(trials.enemy_modifiers(chapter).raid_phases)
	var spots=deployment_tiles()
	var placement=deployment_slots()
	for u in deployment_units():
		var index=placement.find(u.id)
		units.append(battle_copy(u,Winch.point(spots[index])))
	var formation=enemy_formation()
	var stopped=Forks.intercepted(content.chapters,chapter,story_seen)
	for i in range(formation.size()):
		var entry=formation[i]
		if not stopped.is_empty() and entry.get("name","")==stopped and delayed_enemy(entry):continue
		var enemy=build_enemy(entry,i)
		var wave=reinforcement_schedule(entry,info())
		if wave.is_empty():units.append(enemy)
		else:
			wave.unit=enemy
			enemy_waves.append(wave)
	Press.deploy(self)
	Watch.deploy(self)
	trials.prepare_battle(self)
	Pair.deploy_enemy_guards(self)
	Fog.record_scouting(self)
	rewind.begin_phase(self)

func raid_order_turn(authored: int,from_camp=false) -> int:
	var advance=int(trials.enemy_modifiers(chapter).raid_phases) if from_camp else raid_head_start
	return maxi(1,authored-advance)

func build_enemy(entry: Dictionary,index: int) -> Dictionary:
	var enemy=content.classes[entry.job].duplicate(true)
	enemy.id="enemy_"+str(index)
	enemy.name=info().boss if index==0 else entry.get("name",["Ash guard","Crown scout","Sun sworn","Black pennant"][index%4])
	var level=int(entry.get("level",0))
	if level==0:level=int(info().get("enemy_level",0))
	if level==0:level=chapter+1
	var growth=level-1
	enemy.job=entry.job;enemy.color="#ce7771";enemy.level=level;enemy.xp=0
	enemy.hp+=growth*2;enemy.pow+=growth;enemy.defense+=growth/2;enemy.resistance+=growth/2;enemy.max_hp=enemy.hp
	enemy.team="enemy";enemy.acted=false;enemy.moved=false
	if entry.has("portrait_guest"):enemy.portrait_guest=entry.portrait_guest
	if entry.has(Commanders.APPEARANCE):enemy[Commanders.APPEARANCE]=entry[Commanders.APPEARANCE]
	if index>0 and entry.get("co_commander",false):enemy.co_commander=true
	enemy.boss=index==0 or enemy.get("co_commander",false)
	if enemy.boss and entry.has("reserve_health"):enemy.reserve_health=int(entry.reserve_health)
	enemy.ai=entry.get("ai","pursue");enemy.alerted=false
	if entry.has("patrol_route"):
		enemy.patrol_route=entry.patrol_route.duplicate(true)
		enemy.patrol_next=0
	if trials.flags.reset_pressure and not enemy.boss and entry.has("raider"):enemy.raider=entry.raider
	enemy.x=int(entry.position[0]);enemy.y=int(entry.position[1])
	enemy.item=entry.get("item",DEFAULT_ITEMS[enemy.weapon])
	normalize_equipment(enemy)
	Flight.deploy(self,enemy,entry.get("wing_mount",false))
	Riding.apply_field(enemy,Riding.restricted(self))
	Parley.prepare(self,entry,enemy)
	return enemy

static func delayed_enemy(entry: Dictionary) -> bool:
	return Summons.delayed(entry)

static func eligible_co_commander(entry: Dictionary) -> bool:
	return not entry.get("name","").strip_edges().is_empty() and not delayed_enemy(entry) and not entry.has("parley") and not entry.has("summon_caster")

static func commander_count(level: Dictionary) -> int:
	return 1+level.get("enemies",[]).slice(1).filter(func(entry):return entry.get("co_commander",false)).size()

func commander_is_objective() -> bool:
	return info().objective=="boss" and not Evac.active(self) and not dispatch_is_objective()

func multi_commander_objective() -> bool:
	return commander_is_objective() and commander_count(info())>1

func standing_commanders() -> Array:
	return living("enemy").filter(func(unit):return unit.get("boss",false))

func commander_tiles() -> Array[Vector2i]:
	var tiles: Array[Vector2i]=[]
	if commander_is_objective():
		tiles.assign(Fog.enemies(self).filter(func(unit):return unit.get("boss",false)).map(pos))
	return tiles

static func reinforcement_schedule(entry: Dictionary,level: Dictionary) -> Dictionary:
	if entry.has("arrival_site"):
		var schedule={"turn":1,"phase":"enemy","arrival_site":entry.arrival_site}
		if entry.get("arrival_on_schedule",false):
			schedule.turn=entry.get("arrival_turn",1)
			schedule.arrival_on_schedule=true
		return schedule
	if standard_hold_required(level) and entry.get("arrive_on_defense",false):
		return {"turn":1,"phase":"enemy","arrive_on_defense":true}
	var arrival_turn=entry.get("arrival_turn",1)
	var arrival_phase=entry.get("arrival_phase","player")
	if arrival_turn==1 and arrival_phase=="player":return {}
	return {"turn":arrival_turn,"phase":arrival_phase}

static func reserve_controls(level: Dictionary) -> Array:
	return level.get("site_scenes",[]).filter(func(site):return site.has("opens_tile") or site.has("floodgate") or site.get("signal_light",false))

static func reserve_signal(level: Dictionary,site_id: String) -> bool:
	return level.get("site_scenes",[]).any(func(site):return site.id==site_id and site.get("signal_light",false))

func reserve_alerted(wave: Dictionary) -> bool:
	var summoner=Summons.name_for(self,wave)
	if not summoner.is_empty():return not Summons.caster_for(self,summoner).is_empty()
	return not wave.has("arrival_site") or wave.get("arrival_on_schedule",false) or reserve_site_triggered(wave)

func reserve_site_triggered(wave: Dictionary) -> bool:
	if not wave.has("arrival_site"):return false
	if reserve_signal(info(),wave.arrival_site) and not Fog.active(self):return false
	return site_scene_token({"id":wave.arrival_site}) in story_seen

func site_reserve_waves(scene: Dictionary) -> Array:
	if scene.get("signal_light",false):
		if not Fog.active(self):return []
	elif not trials.flags.engineering:return []
	return enemy_waves.filter(func(wave):return wave.get("arrival_site","")==scene.id and (not wave.get("arrival_on_schedule",false) or wave.turn>turn))

# Mark the authored approach. A blocked arrival can still divert at phase change.
func site_reserve_approaches(scene: Dictionary,seen=null) -> Array:
	var waiting=site_reserve_waves(scene)
	if waiting.is_empty() or not unread_site_scene(scene):return []
	var limited=Fog.active(self)
	if limited and seen==null:seen=Fog.sight(self)
	if limited and not seen.has(Winch.point(scene.position)):return []
	var points=[]
	for wave in waiting:
		var tile=pos(wave.unit)
		if not reserve_site_triggered(wave) and (not limited or seen.has(tile)):points.append(tile)
	return points

func site_reserve_warning(scene: Dictionary,approaches: Array=[]) -> String:
	var waiting=site_reserve_waves(scene)
	if waiting.is_empty():return ""
	var who=waiting[0].unit.name if waiting.size()==1 else "%d reserves"%waiting.size()
	if waiting.size()==1 and approaches.size()==1:
		var tile=approaches[0]
		return "%s · Enemy phase %d · Approach (%d, %d)"%[who,turn,tile.x,tile.y]
	return who+" · Assembles next enemy phase"

func reserve_landings() -> Dictionary:
	var landings={}
	for wave in enemy_waves:
		if reserve_site_triggered(wave):landings[pos(wave.unit)]=wave.unit.name
	return landings

func bring_in_enemy_waves():
	if enemy_waves.is_empty():return
	var occupied=occupied_tiles()
	var waiting=[]
	for wave in enemy_waves:
		var summoner=Summons.name_for(self,wave)
		var caster=Summons.caster_for(self,summoner) if not summoner.is_empty() else {}
		if not summoner.is_empty() and caster.is_empty():continue
		var due=turn>wave.turn or (turn==wave.turn and (phase=="enemy" or wave.phase=="player"))
		var site_triggered=reserve_site_triggered(wave)
		if wave.get("arrive_on_defense",false):due=phase=="enemy" and standard_hold_turn==turn
		if wave.has("arrival_site"):due=phase=="enemy" and (site_triggered or (wave.get("arrival_on_schedule",false) and turn>=wave.turn))
		if not caster.is_empty():due=phase=="enemy" and turn>=wave.turn and not Summons.blocked(self,caster)
		if not due:
			waiting.append(wave);continue
		var enemy=wave.unit
		var anchor=pos(enemy)
		var site=wave_tile(anchor,occupied) if caster.is_empty() else anchor if Summons.can_land(self,enemy) else Vector2i(-1,-1)
		if site.x<0:
			waiting.append(wave);continue
		enemy.x=site.x;enemy.y=site.y
		if trials.flags.reserve_pause or site_triggered or not caster.is_empty():
			enemy.arrival_pause=true;enemy.acted=true
		occupied[site]=enemy;units.append(enemy)
	enemy_waves=waiting

func reserve_waiting(unit: Dictionary) -> bool:
	return unit.get("arrival_pause",false)

func wave_tile(anchor: Vector2i,occupied: Dictionary) -> Vector2i:
	if not occupied.has(anchor) and not is_defense_tile(anchor) and not ReserveOrders.bridge_blockaded(info(),anchor,chapter,story_seen):return anchor
	var best=Vector2i(-1,-1)
	var distance=INF
	var dimensions=board_size()
	for y in dimensions.y:
		for x in dimensions.x:
			var point=Vector2i(x,y)
			var gap=absi(x-anchor.x)+absi(y-anchor.y)
			if gap>=distance or occupied.has(point) or terrain_profile(point).move==0 or is_defense_tile(point):continue
			best=point;distance=gap
	return best

func terrain(p: Vector2i) -> String:
	if p.x<0 or p.y<0 or p.x>=board_size().x or p.y>=board_size().y: return "#"
	return field_terrain(info(),p,chapter,story_seen)

static func field_terrain(level: Dictionary,tile: Vector2i,index: int,seen: Array) -> String:
	var base=level.map[tile.y][tile.x]
	if base=="=" and (ReserveOrders.bridge_blockaded(level,tile,index,seen) or Winch.deck_lifted(level,tile,index,seen) or Barriers.collapsed(level,tile,index,seen)):return "~"
	if base=="~":
		for site in level.get("site_scenes",[]):
			if site.has("floodgate") and Winch.deck_open(index,site,seen) and Winch.spans_tile(site,tile):return "="
		for bridge in level.get("promised_bridges",[]):
			if tile==Vector2i(bridge.position[0],bridge.position[1]) and (bridge.token in seen)==bridge.seen:return "="
	if base in ["#","~"]:
		for scene in level.get("site_scenes",[]):
			if scene.has("barrier") or scene.has("opens_tile"):
				var target=scene.position if scene.has("barrier") else scene.opens_tile
				if Vector2i(target[0],target[1])==tile and "site_scene_%d_%s"%[index,scene.id] in seen:
					return "=" if base=="~" else "p"
	return base

func pos(u: Dictionary) -> Vector2i:
	return Vector2i(int(u.x),int(u.y))

func terrain_profile(p: Vector2i) -> Dictionary:
	if p!=Briar.EMPTY and p==field_briar:return Briar.PROFILE
	var symbol=terrain(p)
	if symbol=="=" and Winch.sheltered_road_at(self,p):return SHELTERED_INK
	if symbol=="~" and info().get("presentation","")=="valley_table" and ReserveOrders.bridge_blockaded(info(),p,chapter,story_seen):
		return {"name":"Wagon blockade","move":0,"cover":0,"avoid":0,"heal":0}
	return TERRAIN_PROFILES.get(symbol,TERRAIN_PROFILES["."])

func high_ground(tile: Vector2i) -> bool:
	return trials.flags.high_ground and ridges_by_chapter.get(chapter,{}).has(tile)

func elevation_advantage(attacker: Dictionary,defender: Dictionary) -> int:
	if attacker.get("airborne",false) or defender.get("airborne",false):return 0
	return int(high_ground(pos(attacker)))-int(high_ground(pos(defender)))

func defensive_terrain(unit: Dictionary,tile: Vector2i) -> Dictionary:
	return TERRAIN_PROFILES["."] if unit.get("airborne",false) else terrain_profile(tile)

func terrain_recovery(unit: Dictionary,tile: Vector2i) -> int:
	if unit.hp<=0 or Press.part(unit):return 0
	var amount: int=defensive_terrain(unit,tile).heal
	if amount>0 and trials.flags.scaled_terrain_recovery:
		amount=maxi(1,int(unit.max_hp)*TERRAIN_RECOVERY_PERCENT/100)
	return mini(amount,maxi(0,int(unit.max_hp-unit.hp)))

func at(p: Vector2i):
	var patient=null
	for u in units:
		if not u.get("carried_by","").is_empty() or pos(u)!=p:continue
		if u.hp>0:return u
		if patient==null and DeathDoor.downed(u):patient=u
	return patient

func occupants(p: Vector2i) -> Array:
	var standing=[];var patients=[]
	for unit in units:
		if not unit.get("carried_by","").is_empty() or pos(unit)!=p:continue
		if unit.hp>0:standing.append(unit)
		elif DeathDoor.downed(unit):patients.append(unit)
	return standing+patients

func living(team: String) -> Array:
	return units.filter(func(u): return u.team==team and u.hp>0 and u.get("carried_by","").is_empty())

func friendly(first: Dictionary,second: Dictionary) -> bool:
	return first.team==second.team or (first.team!="enemy" and second.team!="enemy")

func opponents(unit: Dictionary) -> Array:
	return living("player")+living(Watch.TEAM) if unit.team=="enemy" else living("enemy")

func standing_company() -> Array:
	return living("player").filter(func(unit):return not Paper.is_runner(unit))

func distance(a: Dictionary,b: Dictionary) -> int:
	return absi(int(a.x-b.x))+absi(int(a.y-b.y))

func occupied_tiles() -> Dictionary:
	var result = {}
	for unit in units:
		if not unit.get("carried_by","").is_empty() or (unit.hp<=0 and not DeathDoor.downed(unit)):continue
		var tile = pos(unit)
		var previous = result.get(tile)
		if previous==null or (previous.hp<=0 and unit.hp>0):result[tile]=unit
	return result

func travel_cost(unit: Dictionary,tile: String,point=Vector2i(-1,-1)) -> int:
	if tile!="#" and unit.get("airborne",false):return 2 if Crosswinds.exposed(self,point) else 1
	if tile=="." and trials.flags.forecast_rain and Rain.active(self):return 2
	var cost: int=TERRAIN_PROFILES.get(tile,TERRAIN_PROFILES["."]).move
	if trials.flags.class_terrain and unit.has("job"):
		if (unit.job=="Ranger" and tile=="f") or (unit.job=="Corsair" and tile=="h"):cost=1
		elif Riding.mounted(unit) and tile in ["f","h"]:cost=3
	if point!=Briar.EMPTY and point==field_briar:cost=Briar.PROFILE.move
	if trials.flags.forecast_snow and tile in Snow.DRIFT_GROUND and Snow.drifts(self,point):cost+=Snow.EXTRA_MOVE
	return cost

func checks_guard_lines(unit: Dictionary) -> bool:
	return (trials.flags.hold_the_line or trials.flags.skill_assignment or trials.flags.family_traditions) \
		and not unit.get("airborne",false) and not Skills.can_slip_through(self,unit)

func guard_lines(unit: Dictionary,occupied: Dictionary,visible=null) -> Dictionary:
	var lines={}
	if not checks_guard_lines(unit):return lines
	for tile in occupied:
		if visible!=null and not visible.has(tile):continue
		var guard=occupied[tile]
		if friendly(unit,guard) or not Skills.holds_line(self,guard):continue
		for step in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
			var stop=tile+step
			if (visible==null or visible.has(stop)) and not lines.has(stop):lines[stop]=guard.name
	return lines

func visible_guard_lines(unit: Dictionary) -> Dictionary:
	if not checks_guard_lines(unit):return {}
	var limited=unit.team=="player" and Fog.active(self)
	return guard_lines(unit,occupied_tiles(),Fog.sight(self) if limited else null)

func reachable(u: Dictionary, occupied=null, budget: int=-1,probe=false,include_transit=false,known_ground=null,origins: Array=[]) -> Dictionary:
	if occupied==null:occupied=occupied_tiles()
	var limited=known_ground!=null or (u.team=="player" and Fog.active(self))
	var open_fog=limited and probe
	var visible=known_ground if known_ground!=null else Fog.sight(self) if limited else {}
	var queue=origins.duplicate() if not origins.is_empty() else [pos(u)]
	var costs={}
	for origin in queue:costs[origin]=0
	if u.has("press_role") or u.get("pinned",false) or Conditions.immobile(self,u):return costs
	var step_costs = {}
	var slipping=Skills.can_slip_through(self,u)
	var transit={}
	var guard_stops=guard_lines(u,occupied,visible if limited else null)
	var allowance = movement_allowance(u) if budget<0 else budget
	var next = 0
	while next < queue.size():
		var p = queue[next]
		next += 1
		if costs[p]>0 and guard_stops.has(p):continue
		for d in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
			var q: Vector2i = p+d
			var step_cost: int = step_costs.get(q,-1)
			if step_cost < 0:
				var tile = terrain(q)
				var movement=travel_cost(u,tile,q)
				step_cost = 0
				var known=not limited or visible.has(q)
				if movement>0 and (known or open_fog):
					var other = occupied.get(q)
					if other==null or friendly(other,u) or not known:
						step_cost = movement
					elif slipping and Skills.passable_guard(u,other):
						step_cost = movement
						transit[q]=true
				step_costs[q] = step_cost
			if step_cost == 0: continue
			var cost = costs[p]+step_cost
			if cost<=allowance and (not costs.has(q) or cost<costs[q]):
				costs[q]=cost
				queue.append(q)
	if not include_transit:
		for tile in transit:costs.erase(tile)
	return costs

func movement_path(unit: Dictionary,destination: Vector2i,probe=false) -> Array:
	var costs=reachable(unit,null,-1,probe,true);var start=pos(unit)
	if not costs.has(destination):return []
	var occupant=at(destination)
	if destination!=start and occupant!=null:
		if not probe or friendly(occupant,unit) or Fog.known(self,destination):return []
	return path_from_costs(unit,destination,costs)

func path_from_costs(unit: Dictionary,destination: Vector2i,costs: Dictionary) -> Array:
	var start=pos(unit)
	var guard_stops=visible_guard_lines(unit)
	var path=[destination];var point=destination
	while point!=start:
		var cost=travel_cost(unit,terrain(point),point)
		var previous=point
		for direction in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
			var neighbor=point+direction
			if neighbor!=start and guard_stops.has(neighbor):continue
			if costs.has(neighbor) and costs[neighbor]+cost==costs[point]:previous=neighbor;break
		if previous==point:return []
		path.push_front(previous);point=previous
	return path

func path_cost(unit: Dictionary,path: Array) -> int:
	var cost=0
	for point in path.slice(1):cost+=travel_cost(unit,terrain(point),point)
	return cost

func slip_crossings(unit: Dictionary,path: Array) -> Array:
	if path.size()<3 or not Skills.can_slip_through(self,unit):return []
	var limited=Fog.active(self)
	var visible=Fog.sight(self) if limited else {}
	return path.slice(1,-1).filter(func(tile):
		return (not limited or visible.has(tile)) and Skills.passable_guard(unit,at(tile)))

func field_move(unit: Dictionary,destination: Vector2i) -> Dictionary:
	if not can_act(unit) or unit.get("moved",false):return {}
	var probe=Fog.can_probe(self,unit)
	var path=movement_path(unit,destination,probe)
	if path.is_empty():return {}
	var stopped=false
	var held_by=""
	var passed=slip_crossings(unit,path)
	if probe or (Fog.active(self) and checks_guard_lines(unit)):
		var occupied=occupied_tiles()
		var guard_stops=guard_lines(unit,occupied)
		for index in range(1,path.size()):
			var tile=path[index]
			var contact=occupied.get(tile)
			stopped=probe and contact!=null and not friendly(contact,unit) and tile not in passed
			if not stopped:
				held_by=guard_stops.get(tile,"") if index<path.size()-1 else ""
				if held_by.is_empty():continue
			path=path.slice(0,index+int(not stopped))
			while path.size()>1 and occupied.has(path.back()):path.pop_back()
			passed=passed.filter(func(tile):return tile in path)
			break
	commit_movement(unit,path.back(),path_cost(unit,path),Skills.mount_can_charge(self,unit) and Skills.straight_run(path))
	if stopped:unit.acted=true
	var march={"path":path,"stopped":stopped}
	if not held_by.is_empty():march.held_by=held_by
	if not passed.is_empty():march.passed=passed
	return march

func wounded_movement_loss(unit: Dictionary) -> int:
	return int(trials.flags.wounded_movement and unit.hp>0 and unit.hp*4<=unit.max_hp
		and not unit.has("press_role") and not Paper.is_runner(unit))

func movement_allowance(u: Dictionary) -> int:
	if u.has("press_role") or u.get("pinned",false) or Conditions.immobile(self,u):return 0
	var passenger=DeathDoor.passenger(self,u)
	var allowance=int(u.move)-(Riding.MOVEMENT_LOSS if u.get("dismounted",false) else 0)
	return maxi(1,allowance+(Battalions.MOVE_BONUS if u.get("guided",false) else 0)
		-DeathDoor.carry_cost(self,u,passenger)-wounded_movement_loss(u))

func can_act(u: Dictionary) -> bool:
	return not Press.part(u) and u.get("carried_by","").is_empty() and u.hp>0 and u.team==phase and not u.acted and not Conditions.has(self,u,"asleep")

func move_unit(u: Dictionary,destination: Vector2i) -> bool:
	if not can_act(u) or u.get("moved",false):return false
	if destination!=pos(u) and at(destination)!=null:return false
	var costs=reachable(u)
	if not costs.has(destination):return false
	var charging=Skills.mount_can_charge(self,u)
	var check_hidden=u.team=="player" and Fog.active(self) and checks_guard_lines(u)
	var path=path_from_costs(u,destination,costs) if charging or check_hidden else []
	if check_hidden:
		var guard_stops=guard_lines(u,occupied_tiles())
		if path.slice(1,-1).any(func(point):return guard_stops.has(point)):return false
	var charge_run=charging and Skills.straight_run(path)
	commit_movement(u,destination,costs[destination],charge_run)
	return true

func commit_movement(u: Dictionary,destination: Vector2i,cost: int,charge_run: bool) -> void:
	if trials.flags.canto and u.team=="player" and Riding.mounted(u):
		var halted=destination!=pos(u) and guard_lines(u,occupied_tiles()).has(destination)
		u.ride_cost=movement_allowance(u) if halted else cost
	if charge_run:u.charge_run=true
	else:u.erase("charge_run")
	u.move_origin=[u.x,u.y];u.x=destination.x;u.y=destination.y;u.moved=true
	DeathDoor.synchronize(self,u)

func undo_move(u: Dictionary) -> bool:
	if action_saves or not can_act(u) or not u.has("move_origin"):return false
	u.erase("ride_cost");u.erase("charge_run");u.x=u.move_origin[0];u.y=u.move_origin[1];u.moved=false;u.erase("move_origin")
	DeathDoor.synchronize(self,u)
	return true

func wait_unit(u: Dictionary) -> bool:
	if not can_act(u):return false
	u.acted=true;return true

func primary_weapon(u: Dictionary) -> String:
	return content.classes[u.job].weapon

func weapon_families(u: Dictionary) -> Array[String]:
	var families: Array[String]=[primary_weapon(u)]
	if u.has("secondary_weapon"):families.append(u.secondary_weapon)
	return families

func can_wield(u: Dictionary,kind: String) -> bool:
	return kind==primary_weapon(u) or u.get("secondary_weapon")==kind

func item_for(u: Dictionary) -> Dictionary:
	var id=u.get("item",DEFAULT_ITEMS.get(u.weapon,"iron_sword"))
	for item in equipment:
		if item.id==id and item.kind==u.weapon:return Workshop.adjusted(self,u,item)
	for item in equipment:
		if item.id==DEFAULT_ITEMS.get(u.weapon,"iron_sword"):return Workshop.adjusted(self,u,item)
	return equipment[0]

func normalize_equipment(u: Dictionary):
	var item=item_for(u);u.item=item.id;u.reach=int(item.max_range)

func equipment_unlock(item: Dictionary) -> int:
	return StaffArts.release_unlock(item) if trials.release_rules else int(item.unlock)

func item_accessible(item: Dictionary) -> bool:
	if trials.release_rules and not StaffArts.in_release_catalog(item):return false
	return item.id in trials.purchases or (not trials.legacy_only(item.id) and equipment_unlock(item)<=chapter)

func equip(u: Dictionary,id: String) -> bool:
	if not roster.has(u) or not trials.joined(self,u) or u.get("fallen",false):return false
	return ready_equipment(u,id)

func equipment_available(u: Dictionary,item: Dictionary) -> bool:
	return Supply.owns(self,u,item.id) if trials.flags.convoy else item_accessible(item)

func ready_equipment(u: Dictionary,id: String) -> bool:
	for item in equipment:
		if item.id!=id or not can_wield(u,item.kind) or not equipment_available(u,item):continue
		if not Workshop.trained(self,u,item) or (trials.flags.durability and Wear.remaining(self,u,item)==0):return false
		if trials.flags.convoy:u.pack=Supply.pack(self,u)
		u.item=id;u.weapon=item.kind;u.reach=int(item.max_range)
		return true
	return false

func attack_power(u: Dictionary) -> int:
	return int(u.pow)+Pair.bonus(self,u,"ATK")+int(item_for(u).might)+Anchors.bonus(self,u)+(int(trials.sacrifice_tuning.attack) if u.get("resolve_until",-1)>=turn else 0)

func attack_speed(u: Dictionary) -> int:
	return maxi(0,int(u.speed)+Pair.bonus(self,u,"SPD")-int(item_for(u).weight))

func casting_cost(item: Dictionary) -> int:
	return int(item.get("cast_cost",0)) if trials.flags.spell_exertion else 0

func weapon_ready(u: Dictionary,item: Dictionary) -> bool:
	return not Paper.is_runner(u) and u.hp>casting_cost(item) and not Conditions.muted(self,u) and not Conditions.has(self,u,"asleep") and not Conditions.disarmed(self,u) and Wear.usable(self,u)

func long_sight_range(u: Dictionary) -> int:
	if not Skills.long_sight_ready(self,u):return 0
	var item=item_for(u)
	return int(item.max_range)+1 if weapon_ready(u,item) else 0

func in_weapon_range(u: Dictionary,tiles: int,allow_long_sight=false) -> bool:
	var item=item_for(u)
	return weapon_ready(u,item) and tiles>=int(item.min_range) and (tiles<=int(item.max_range) or (allow_long_sight and tiles==long_sight_range(u)))

func range_text(u: Dictionary) -> String:
	var item=item_for(u)
	return str(int(item.min_range)) if item.min_range==item.max_range else "%d–%d"%[item.min_range,item.max_range]

func can_heal(a: Dictionary,b: Dictionary) -> bool:
	var reach=1 if b.get("carried_by","")==a.id or (DeathDoor.downed(b) and pos(a)==pos(b)) else distance(a,b)
	return not Press.part(b) and can_act(a) and a.weapon=="staff" and friendly(a,b) and a.id!=b.id and (b.hp>0 or DeathDoor.downed(b)) and b.hp<b.max_hp and in_weapon_range(a,reach) and DeathDoor.can_recover(self,b)

func healing_amount(healer: Dictionary,patient: Dictionary) -> int:
	return mini(int(patient.max_hp-patient.hp),healing_power(healer))

func heal(a: Dictionary,b: Dictionary) -> bool:
	if not can_heal(a,b):return false
	b.hp+=healing_amount(a,b);DeathDoor.recover(self,b);a.acted=true
	Wear.spend(self,a);Workshop.practice(self,a);Fatigue.exert(self,a,2)
	if a.team=="player":award_xp(a,30)
	supports.earn(self,a)
	return true

func use_tonic(u: Dictionary) -> bool:
	var key="held_tonics" if u.team=="enemy" else "potions"
	if not can_act(u) or u.get(key,0)<=0 or u.hp>=u.max_hp:return false
	u.hp=mini(u.max_hp,u.hp+12);u[key]-=1;u.acted=true
	return true

func begin_enemy_phase() -> Dictionary:
	rewind.close_phase()
	last_venom=Conditions.tick_venom(self,"player")
	for unit in units:
		if unit.team=="player":
			Conditions.clear(unit)
			if unit.has("guided"):unit.erase("guided");unit.erase("ride_cost")
	DeathDoor.end_player_phase(self)
	var consequences=commit_casualties()
	if standard_hold_required(info()):
		if all_standards_held():standard_hold_turn=turn
		else:clear_standard_defense()
	for rider in units:rider.erase("canto_steps")
	var guards=living(Watch.TEAM)
	if guards.is_empty():begin_hostile_phase()
	else:
		phase=Watch.TEAM
		for unit in units:
			if unit.team==Watch.TEAM:unit.erase(Conditions.OVEREXTENDED)
		for guard in guards:guard.acted=false;guard.moved=false;guard.erase("move_origin")
	return consequences

func begin_hostile_phase():
	if phase==Watch.TEAM:
		last_venom.merge(Conditions.tick_venom(self,Watch.TEAM),true)
		for guard in living(Watch.TEAM):Conditions.clear(guard)
	phase="enemy"
	bring_in_enemy_waves()
	for unit in units:
		if unit.team=="enemy":unit.erase(Conditions.OVEREXTENDED)
	for u in living("enemy"):
		Wear.draw_spare(self,u)
		u.erase("assisted_strike");u.erase("charge_run");u.acted=Press.part(u) or reserve_waiting(u);u.moved=false;u.erase("move_origin")
	apply_phase_renewal()

func can_attack(a: Dictionary,b: Dictionary,discord=false) -> bool:
	if Press.part(a):return false
	if a.get("press_role","")==Press.CORE and a.team!=phase and Press.remaining(units)==0:return false
	if (phase=="player" and a.team=="player" or phase==Watch.TEAM and a.team==Watch.TEAM) and not Fog.known(self,pos(b)):return false
	var d = distance(a,b)
	var infighting=discord and phase=="enemy" and a.team=="enemy" and b.team=="enemy" and a.id!=b.id and (Conditions.has(self,a,"disoriented") or Conditions.has(self,b,"disoriented"))
	return a.hp>0 and b.hp>0 and a.get("carried_by","").is_empty() and b.get("carried_by","").is_empty() and (not friendly(a,b) or infighting) and in_weapon_range(a,d,true) and a.weapon!="staff"

func combat_defense(unit: Dictionary,magical: bool) -> int:
	var recovery=Conditions.recovery_penalty(self,unit)
	if not magical:
		var brace=4 if unit.get("field_lesson","")=="brace" and Lessons.holding_ground(unit) else 0
		var defense=int(unit.defense)+Pair.bonus(self,unit,"DEF")+Press.armor(self,unit)+brace+Rallies.bonus(self,unit,"DEF")
		return maxi(0,defense-recovery-Conditions.exposure(self,unit))
	var ward=staff_ward(unit)
	if unit.get("field_lesson","")=="ward":ward+=4
	var resistance=resistance_for(unit)+Pair.bonus(self,unit,"RES")+ward+Press.armor(self,unit)+Rallies.bonus(self,unit,"RES")
	return maxi(0,resistance-recovery)

func staff_ward(unit: Dictionary) -> int:
	return StaffArts.WARD_RESISTANCE if trials.flags.staff_arts and unit.get("warded",false) else 0

func battle_rhythm(unit: Dictionary,turn_offset=0) -> int:
	if not trials.flags.battle_rhythm or Paper.is_runner(unit) or Press.part(unit):return 0
	var offset=str(unit.id).hash()%BATTLE_RHYTHM.size()
	return BATTLE_RHYTHM[posmod(turn-1+offset+turn_offset,BATTLE_RHYTHM.size())]

func forecast(a: Dictionary,b: Dictionary,use_art=false,include_support=true,discord=false,use_encircle=false,strike_range=-1,vengeance=-1,followup_shift=0) -> Dictionary:
	var art=CombatArts.for_unit(self,a) if use_art and CombatArts.ready(self,a,b) else {}
	var cost=int(art.get("cost",0))
	if vengeance<0:
		vengeance=Skills.vengeance_bonus(self,a) if not use_art and not use_encircle and a.team!=b.team else 0
	var support_attack=supports.nearby_rank(self,a);var support_defense=supports.nearby_rank(self,b)
	var advantage = 0
	var beats = {"sword":"axe","axe":"lance","lance":"sword"}
	if beats.get(a.weapon,"")==b.weapon: advantage=1
	if beats.get(b.weapon,"")==a.weapon: advantage=-1
	var item=item_for(a)
	var distance_to_target=distance(a,b)
	var effective_range=distance_to_target if strike_range<0 else strike_range
	var edge_spell=str(item.get("edge_spell","")) if effective_range==2 else ""
	var magic_edge=not edge_spell.is_empty()
	var magical=a.weapon=="magic" or magic_edge
	if magic_edge:advantage=0
	var triangle_reversed=advantage!=0 and item.get("reverses_triangle",false)!=item_for(b).get("reverses_triangle",false)
	if triangle_reversed:advantage=-advantage
	var elemental_matchup=false
	if trials.flags.elemental_triangle and ELEMENTAL_EDGE.has(item.id) and b.weapon=="magic":
		var opposing_folio=item_for(b)
		if opposing_folio.id!=item.id and ELEMENTAL_EDGE.has(opposing_folio.id) and weapon_ready(a,item) and weapon_ready(b,opposing_folio):
			elemental_matchup=true
			advantage=1 if ELEMENTAL_EDGE[item.id]==opposing_folio.id else -1
	var terrain_stats=defensive_terrain(b,pos(b));var cover=terrain_stats.cover
	var defense = combat_defense(b,magical)
	var elevation=elevation_advantage(a,b)
	var downhill=RIDGE_DAMAGE if elevation>0 else 0
	var effective=effectiveness(a,b)
	var opening_bonus=3 if a.get("field_lesson","")=="opening" and a.team==phase else 0
	var edge_penalty=2 if magic_edge else 0
	var strength=attack_power(a)+opening_bonus+vengeance+downhill+int(item.might)*(effective-1)+advantage+int(art.get("might",0))+(1 if support_attack==3 else 0)-cover-edge_penalty
	var damage=maxi(1,strength-defense)
	var ignored_armor=0
	if effective_range==1 and not magical and not use_art and not use_encircle and strike_range<0:
		ignored_armor=Skills.seam_reduction(self,a,b,defense)
	var seam_damage=maxi(1,strength-defense+ignored_armor) if ignored_armor>0 else 0
	if Press.part(b) and a.weapon==Press.PARTS[b.press_role].weak:damage+=Press.WEAK_BONUS
	if not magic_edge and not Press.part(b) and Skills.known(self,b,"pavise") and b.job=="Knight" and not b.get("moved",false) and a.weapon in ["sword","axe","lance"]:
		damage=maxi(1,damage/2)
		if seam_damage>0:seam_damage=maxi(1,seam_damage/2)
	var ward=staff_ward(b) if magical else 0
	var ranged_guard=(damage>1 or ward>0) and effective_range>=2 and (magical or a.weapon=="bow") and Skills.far_guard_ready(self,b)
	var far_guard=damage>1 and ranged_guard
	if far_guard:damage/=2
	var covering=FieldGuard.against(self,a,b)
	var guard_ready=Pair.ready_guard(self,b)!=null or not covering.is_empty()
	var group=2 if art.is_empty() and trials.flags.consecutive and a.team==phase and item.get("consecutive",false) else 1
	var available=Wear.remaining(self,a,item) if trials.flags.durability else -1
	var cast_cost=casting_cost(item)
	if cast_cost>0:
		var affordable=maxi(0,(int(a.hp)-cost-1)/cast_cost)
		available=affordable if available<0 else mini(available,affordable)
	var opening=group if available<0 else mini(group,available)
	var charge=0
	if effective_range==1 and strike_range<0 and not use_art and not use_encircle and a.team!=b.team and Skills.charge_target(self,a)==pos(b):
		charge=Skills.CHARGE_SPEED
	var faster=attack_speed(a)-attack_speed(b)+charge+followup_shift>=4
	var stand_fast=not faster and a.team!=phase and a.job=="Knight" and not a.get("moved",false) and a.hp*2>a.max_hp and Skills.known(self,a,"stand_fast") and can_attack(a,b)
	var defender=b if a.team==phase else a
	var measured_guard=a.team!=b.team and (a.team==phase or b.team==phase) and Skills.measured_guard_ready(self,defender)
	var followup=mini(group,maxi(0,available-opening)) if available>=0 else group
	if (not faster and not stand_fast) or not art.is_empty() or measured_guard:followup=0
	var wrath=20 if Skills.known(self,a,"wrath") and (a.hp-cost-cast_cost)*2<=a.max_hp else 0
	var skill_hit=8 if Skills.known(self,a,"steady_hand") else 0
	var commanded=not Command.source_for(self,a).is_empty()
	if commanded:skill_hit+=Command.HIT
	if magic_edge:skill_hit-=12
	skill_hit+=Rallies.bonus(self,a,"HIT")
	if a.get("field_lesson","")=="sight" and terrain_stats.avoid>0:skill_hit+=15
	if b.get("field_lesson","")=="footwork" and phase=="enemy":skill_hit-=12
	if terrain_stats.avoid==0 and Skills.known(self,b,"light_step"):skill_hit-=10
	var rhythm_hit=battle_rhythm(a)-battle_rhythm(b)
	skill_hit+=rhythm_hit
	var breaks=trials.flags.weapon_break and not elemental_matchup and advantage>0 and (not guard_ready or opening>1)
	var form={"art_cost":cost,"opening_hits":opening,"followup_hits":followup,"hit_count":opening+followup,"first_guard":guard_ready,"break_on_hit":breaks,"triangle":advantage,"elevation":elevation,"effective":effective>1,"damage":damage,"hit":clampi(85+skill_hit+elevation*RIDGE_HIT+int(art.get("hit",0))+(attack_speed(a)-attack_speed(b))*2+int(item.hit)+Workshop.accuracy(self,a)+promotion_bonus(a,"hit")+(support_attack-support_defense)*5+advantage*15-terrain_stats.avoid,25,100),"crit":clampi(wrath+int(art.get("crit",0))+int(a.speed)/2+int(item.crit)+promotion_bonus(a,"crit"),0,50),"double":followup>0,"counter":can_attack(b,a,discord)}
	if elemental_matchup:form.elemental_matchup=true
	if cast_cost>0:form.cast_cost=cast_cost
	if item.has("backfire"):
		form.backfire=int(item.backfire)
		form.backfire_hp=int(item.backfire_hp)
	if not covering.is_empty():form.interpose={"name":covering.name,"cost":FieldGuard.cost(covering)}
	if magic_edge:form.edge_spell=edge_spell
	if far_guard:form.far_guard=true
	if vengeance>0:form.vengeance=vengeance
	if seam_damage>damage:
		form.seam_damage=seam_damage
		form.seam_chance=Skills.SEAM_CHANCE
	if charge>0:form.charge_speed=charge
	if commanded:form.command_hit=Command.HIT
	var long_sight_penalty=0
	if distance_to_target>int(item.max_range) and distance_to_target==long_sight_range(a):
		form.long_sight=distance_to_target
		long_sight_penalty=Skills.LONG_SIGHT_HIT_PENALTY
	form.hit-=long_sight_penalty
	if trials.flags.bow_range_accuracy and a.weapon=="bow" and effective_range>2:
		var range_penalty=clampi((effective_range-2)*BOW_RANGE_HIT_PER_TILE-long_sight_penalty,0,int(form.hit)-5)
		if range_penalty>0:
			form.bow_range_penalty=range_penalty
			form.hit-=range_penalty
	if a.team==phase and strike_range<0 and opening>0 and Conditions.heavy_weapon(self,item):
		form.heavy_recovery=Conditions.RECOVERY_DEFENSE
	if triangle_reversed:form.triangle_reversed=true
	if Skills.last_ward_ready(self,b):form.last_ward=true
	if stand_fast and followup>0:form.stand_fast=true
	if measured_guard:form.measured_guard=defender.id
	if a.team==phase and a.team!=b.team and form.counter and b.hp*2<=b.max_hp and Skills.eligible(b,"first_draw") and Skills.known(self,b,"first_draw"):
		form.first_draw=true
	if Conditions.applies_venom(self,item,b):form.venom=true
	if trials.flags.exposing_strikes and a.team==phase and item.get("exposing",false) and not Press.part(b) and Conditions.exposure(self,b)==0:
		form.exposes_guard=true
	var circle=Encircle.flankers(self,a,b) if use_encircle and not use_art else []
	if not circle.is_empty():Encircle.prepare(form,circle)
	elif include_support and not use_art and trials.flags.support_strikes:
		var shot=SupportStrikes.partner_shot(self,a,b)
		if not shot.is_empty():form.support=shot
	if rhythm_hit!=0 and not form.has("encircle"):form.rhythm_hit=rhythm_hit
	if a.team==phase and a.team!=b.team and form.counter and form.followup_hits>0 and not form.has("first_draw") \
			and a.hp*2<=a.max_hp and Skills.eligible(a,"quick_volley") and Skills.known(self,a,"quick_volley"):
		form.quick_volley=true
	if b.team=="enemy" and not Press.part(b) and not discord and not form.has("support") and not form.has("encircle") and Skills.second_wind_ready(self,a):
		form.second_wind=true
	if art.get("drive_back",false):form.drive_landing=CombatArts.drive_landing(self,a,b)
	if art.get("disarm",false):form.disarm_on_hit=Conditions.can_disarm(self,b)
	if art.get("pin",false):
		form.pin_on_hit=Battalions.can_pin(b) and not b.get("airborne",false) and not Conditions.immobile(self,b)
	if art.get("spare",false):
		form.damage=mini(form.damage,int(b.hp)-1)
		form.crit=0
		form.spares=true
	if ward>0:
		var unwarded=maxi(1,strength-defense+ward)
		if ranged_guard:unwarded=maxi(1,unwarded/2)
		if form.get("spares",false):unwarded=mini(unwarded,int(b.hp)-1)
		if unwarded>form.damage:form.ward_protection=unwarded-form.damage
	if item.get("life_drain",false) and a.team!=b.team:
		var available_hp=int(b.hp)-int(form.get("last_ward",false))
		form.drain=drain_recovery(mini(form.damage,available_hp),int(a.max_hp-a.hp)+cost+cast_cost)
	var reserve=commander_reserve(b)
	if reserve>0:form.target_reserve=reserve
	return form

func counter_forecast(lead: Dictionary,defender: Dictionary,attack: Dictionary,discord=false) -> Dictionary:
	var counter=forecast(defender,lead,false,not discord,discord,false,-1,-1,-int(attack.get("charge_speed",0)))
	counter.erase("heavy_recovery")
	return counter

func weapon_hit_probability(hit: int) -> float:
	hit=clampi(hit,0,100)
	if trials.flags.single_roll_hits:return hit/100.0
	var span=2*mini(hit,100-hit)
	# Count the triangular tail of the 10,000 ordered pairs of rolls.
	return span*(span+1)*.00005 if hit<=50 else 1.0-span*(span-1)*.00005

func roll_weapon_hit(hit: int) -> bool:
	var first=rng.randi_range(0,99)
	if trials.flags.single_roll_hits:return first<hit
	return (first+rng.randi_range(0,99))/2<hit

func drain_recovery(hp_lost: int,hp_missing: int) -> int:
	return maxi(0,mini(hp_missing,hp_lost/2))

func commander_reserve(unit: Dictionary) -> int:
	if not trials.flags.commander_reserves:return 0
	return mini(int(unit.get("reserve_health",0)),int(unit.max_hp))

func settle_weapon_fall(unit: Dictionary,event: Dictionary):
	if unit.hp>0:return
	var reserve=commander_reserve(unit)
	unit.erase("reserve_health")
	if reserve>0:
		unit.hp=reserve
		event.remaining=reserve
		event.reserve_health=reserve
	else:DeathDoor.fall(self,unit)

func strike(a: Dictionary,b: Dictionary,opening: Dictionary={},vengeance=-1) -> Dictionary:
	var item=item_for(a)
	var cast_cost=casting_cost(item)
	if cast_cost>0 and a.hp<=cast_cost:return {}
	var f=forecast(a,b,false,false,false,false,-1,vengeance) if opening.is_empty() else opening
	a.hp-=cast_cost
	var hit = roll_weapon_hit(int(f.hit))
	var backfired=hit and f.has("backfire") and rng.randi_range(0,99)<f.backfire
	var intended_target=b.id
	if backfired:b=a
	var crit = hit and not backfired and rng.randi_range(0,99)<f.crit
	var multiplier=CRITICAL_MULTIPLIER if crit else 1
	var power=int(f.backfire_hp) if backfired else int(f.damage)*multiplier
	var damage = mini(int(b.hp),power) if hit else 0
	var guard=Pair.ready_guard(self,b) if hit and not backfired else null
	var guard_cost=0
	if guard!=null:
		damage=0;crit=false;Pair.spend_guard(guard)
	elif damage>0 and not backfired:
		var knight=FieldGuard.against(self,a,b)
		if not knight.is_empty():
			guard=knight;guard_cost=FieldGuard.cost(knight)
			knight.hp-=guard_cost;knight.erase(FieldGuard.ORDER)
			damage=0;crit=false
	var found_seam=damage>0 and not backfired and f.has("seam_damage") and rng.randi_range(0,99)<f.seam_chance
	if found_seam:damage=mini(int(b.hp),int(f.seam_damage)*multiplier)
	var last_ward_ready=Skills.last_ward_ready(self,b) if damage>=b.hp or f.has("ward_protection") else false
	var ward_protection=0
	if damage>0 and not backfired and guard==null and f.has("ward_protection"):
		var limit=int(b.hp)-int(last_ward_ready)
		var unwarded=power+int(f.ward_protection)*multiplier
		ward_protection=mini(limit,unwarded)-mini(limit,damage)
	var ward=damage>=b.hp and last_ward_ready
	if ward:
		damage=int(b.hp)-1;b.last_ward_spent=true
	b.hp -= damage
	var poisoned=damage>0 and not backfired and b.hp>0 and Conditions.applies_venom(self,item_for(a),b)
	if poisoned:b.venom_turns=Conditions.VENOM_PHASES
	Wear.spend(self,a);Workshop.practice(self,a);Fatigue.exert(self,a,1)
	var missing=int(a.max_hp-a.hp)
	var drain=drain_recovery(damage,missing) if item.get("life_drain",false) and not backfired and a.team!=b.team else 0
	var sol=mini(missing,damage/2) if Skills.known(self,a,"sol") and crit else 0
	var restored=maxi(drain,sol)
	a.hp+=restored
	var event={"actor":a.id,"target":b.id,"damage":damage,"crit":crit,"hit":hit,"remaining":b.hp}
	settle_weapon_fall(b,event)
	if backfired:event.backfire_target=intended_target
	if f.has("edge_spell"):event.edge_spell=f.edge_spell
	if f.has("long_sight"):event.long_sight=f.long_sight
	if ward:event.last_ward=true
	if ward_protection>0:event.ward_protection=ward_protection
	if damage>0 and not backfired and f.get("far_guard",false):event.far_guard=true
	if damage>0 and not backfired and f.has("vengeance"):event.vengeance=f.vengeance
	if found_seam:event.found_seam=true
	if poisoned:event.venom=true
	if guard!=null:event.guard_id=guard.id;event.guard_name=guard.name
	if guard_cost>0:event.interpose_cost=guard_cost;event.guard_hp=guard.hp
	if drain>0:event.drain=drain
	elif sol>0:event.sol=sol
	if cast_cost>0:event.cast_cost=cast_cost;event.cast_hp=a.hp-restored
	if cast_cost>0 or restored>0:event.attacker_hp=a.hp
	if not Wear.usable(self,a):event.broken=item_for(a).name
	return event

func combat(a: Dictionary,b: Dictionary,use_art=false,use_encircle=false,use_lunge=false) -> Array:
	var discord=a.team=="enemy" and a.team==b.team and Conditions.has(self,a,"disoriented")
	if a.team!=phase or a.acted or not can_attack(a,b,discord): return []
	if use_art and not CombatArts.ready(self,a,b):return []
	if use_lunge and (use_art or use_encircle or not Lunge.available(self,a,b)):return []
	var f=forecast(a,b,use_art,not discord,discord,use_encircle)
	var vengeance=int(f.get("vengeance",0))
	if use_encircle and not f.has("encircle"):return []
	if use_encircle:
		for ally in Encircle.flankers(self,a,b):wait_unit(ally)
	var art=CombatArts.for_unit(self,a) if use_art else {}
	a.hp-=f.art_cost
	var exchange_forecast={a.id:f.duplicate(true),b.id:counter_forecast(a,b,f,discord)}
	exchange_forecast[a.id].available=true;exchange_forecast[b.id].available=f.counter
	exchange_forecast[a.id].max_hp=a.max_hp;exchange_forecast[b.id].max_hp=b.max_hp
	var result=[]
	var first_draw=f.get("first_draw",false)
	if first_draw:
		var early=strike(b,a)
		early.first_draw=true
		result.append(early)
	var broken=false
	var initiated=false
	for swing in f.opening_hits:
		if not can_attack(a,b,discord):break
		var hit=strike(a,b,f if use_art or use_encircle else {},vengeance)
		initiated=true
		if swing==0 and f.has("charge_speed"):hit.cavalry_charge=true
		if use_encircle:hit.encircle=f.encircle
		if use_art:
			hit.combat_art=art.name;hit.art_cost=f.art_cost
		result.append(hit)
		if f.break_on_hit and not broken and hit.target==b.id and hit.damage>0 and b.hp>0:
			hit.weapon_break=true;broken=true
	if f.has("support") and b.hp>0 and a.hp>0 and (not first_draw or result.size()>1):result.append(SupportStrikes.resolve(self,f.support,b))
	var quick=f.get("quick_volley",false)
	if quick:result.append_array(resolve_followups(a,b,f.followup_hits,discord,true,vengeance))
	if not first_draw and not broken and can_attack(b,a,discord):result.append(strike(b,a))
	if a.hp>0 and b.hp>0:
		if not quick:result.append_array(resolve_followups(a,b,f.followup_hits,discord,false,vengeance))
		var stand_fast=exchange_forecast[b.id].get("stand_fast",false)
		var defensive_followup=stand_fast or (not f.double and attack_speed(b)-attack_speed(a)-int(f.get("charge_speed",0))>=4)
		if not broken and not f.has("measured_guard") and defensive_followup and can_attack(b,a,discord):
			var counter=strike(b,a)
			if stand_fast:counter.stand_fast=true
			result.append(counter)
	if initiated and a.hp>0 and f.has("heavy_recovery"):
		a[Conditions.OVEREXTENDED]=true
		result[-1].overextended_name=a.name
	var exposes=f.get("exposes_guard",false)
	var disarms=f.get("disarm_on_hit",false)
	var pins=f.get("pin_on_hit",false)
	if (exposes or disarms or pins) and b.hp>0 and result.any(func(event):return event.actor==a.id and event.target==b.id and event.damage>0):
		if exposes:
			b.exposed=true
			result[-1].exposed_name=b.name
		if disarms:
			b.disarmed=true
			result[-1].disarmed_name=b.name
		if pins:
			b.pinned=true
			result[-1].pinned_name=b.name
	a.acted = true
	if use_lunge:
		var origins=Lunge.exchange(self,a,b,result)
		if not origins.is_empty():result[0].lunge_origins=origins
	if f.has("drive_landing"):
		a.erase("canto_steps")
		var displacement=CombatArts.displace(self,a,b,f.drive_landing,result)
		if not displacement.is_empty():result[0].driven_back=displacement
	if f.get("second_wind",false) and a.hp>0 and b.hp==0 and result[-1].actor==a.id:
		a.second_wind_from=[a.x,a.y]
		FieldAssists.refresh(a)
		result[-1].second_wind=true
	elif not use_lunge and not f.has("drive_landing"):Canto.budget_after_attack(self,a)
	var consequences=commit_casualties()
	for event in result:
		if event.remaining<=0 and consequences.has(event.target):
			event.casualty_effects=consequences[event.target]
	for u in [a,b]:
		if u.team=="player" and u.hp>0:
			award_xp(u,45 if (b.hp<=0 if u==a else a.hp<=0) else 25)
	for unit in [a,b]:
		Pair.record_exchange(self,unit,result)
		supports.earn(self,unit)
	result[0].exchange_forecast=exchange_forecast
	return result

func resolve_followups(a: Dictionary,b: Dictionary,count: int,discord: bool,quick=false,vengeance=-1) -> Array:
	var result=[]
	for swing in count:
		if not can_attack(a,b,discord):break
		var hit=strike(a,b,{},vengeance)
		if quick and swing==0:hit.quick_volley=true
		result.append(hit)
	return result

func award_xp(u: Dictionary, amount: int):
	if Paper.is_runner(u) or amount<=0 or u.level>=MAX_LEVEL or u.hp<=0:return
	u.xp+=amount
	while u.xp>=100 and u.level<MAX_LEVEL:
		u.xp-=100
		u.level+=1
		if trials.flags.variable_growth:
			var gains=Growth.gains(run_id,u,growth_rates(u))
			for stat in gains:
				if gains[stat]==0:continue
				var gained=raise_stat(u,stat,gains[stat])
				if stat=="max_hp":u.hp=mini(u.max_hp,u.hp+gained)
		else:
			var health_gain=raise_stat(u,"max_hp",2)
			u.hp=mini(u.max_hp,u.hp+health_gain)
			raise_stat(u,"pow",1);raise_stat(u,"defense",1)
			if int(u.level)%2==0:raise_stat(u,"speed",1);raise_stat(u,"resistance",1)
	if u.level>=MAX_LEVEL:u.xp=0

func growth_rates(unit: Dictionary) -> Dictionary:
	return Growth.rates(unit.job,recruit_templates.get(unit.id,{}).get("growth_rates",{}))

func raise_stat(unit: Dictionary,key: String,amount: int) -> int:
	var before=int(unit.get(key,resistance_for(unit) if key=="resistance" else 0))
	if key=="max_hp" and unit.has("unwithered_hp"):
		Conditions.apply_wither(unit,mini(STAT_CAPS.max_hp,Conditions.natural_max_hp(unit)+maxi(0,amount)))
		return int(unit.max_hp)-before
	unit[key]=mini(STAT_CAPS[key],before+maxi(0,amount))
	return int(unit[key])-before

func leader_fall_is_defeat() -> bool:
	return trials.release_rules or permadeath or trials.flags.reset_pressure or commander_standard_active()

func commits_losses_during_battle() -> bool:
	return permadeath and (action_saves or trials.flags.section_restarts or trials.flags.death_legacies)

func forecast_fall(unit: Dictionary) -> StringName:
	if Paper.is_runner(unit):return &"fall"
	if unit.team!="player":return &"permanent" if unit.has("parley_id") and permadeath else &"fall"
	if unit.id=="lyra" and not death_door and leader_fall_is_defeat():return &"defeat"
	if standing_company().size()==1:
		# Falling releases a passenger. A healed passenger can keep the fight going.
		var passenger=DeathDoor.passenger(self,unit)
		if passenger==null or passenger.hp<=0:return &"defeat"
	if death_door:return &"downed"
	if unit.id!="lyra" and commits_losses_during_battle():return &"permanent"
	return &"fall"

func result() -> String:
	if leader_fall_is_defeat() and units.any(func(u):return u.id=="lyra" and u.team=="player" and u.hp<=0 and not DeathDoor.downed(u)):return "defeat"
	if Evac.completed(self):return "victory"
	if standing_company().is_empty(): return "defeat"
	if Withdrawal.lost(self):return "defeat"
	if Evac.active(self):return ""
	if dispatch_is_objective():return "victory" if dispatch.get("delivered",false) else ""
	if defense_lost():return "defeat"
	var boss_alive = units.any(func(u): return u.get("boss",false) and u.hp>0)
	match info().objective:
		"rout":
			if living("enemy").is_empty() and not enemy_waves.any(reserve_alerted):return "victory"
		"boss":
			if not boss_alive: return "victory"
		"survive","defend":
			if Readings.victory_secured(self):return "victory"
			if Fog.relay_ready(self):return "victory"
			if defense_clock_complete():return "victory"
		"seize":
			var required=standard_defense_length(info())
			var defended=phase=="player" and turn>1 and standard_hold_turn==turn-1
			if required>1:defended=defended and standard_defense_count>=required
			if (defended or required==0) and all_standards_held():
				return "victory"
	return ""

func defense_clock_complete() -> bool:
	return turn>info().turn_limit or (living("enemy").is_empty() and not enemy_waves.any(reserve_alerted))

func finish_chapter(road: int=-1) -> bool:
	if completed or ((trials.release_rules or permadeath or road>=0) and result()!="victory"):return false
	if Forks.offered(self):
		if road not in [0,1]:return false
		story_seen.append(Forks.token(chapter,road))
	elif road!=-1:return false
	if Fog.relay_ready(self) and result()=="victory" and Fog.relay_token(chapter) not in story_seen:story_seen.append(Fog.relay_token(chapter))
	var commander_event=Outcomes.commander_victory_token(self)
	if not commander_event.is_empty() and commander_event not in story_seen:story_seen.append(commander_event)
	camp_experience+=victory_experience()
	if dispatch.get("delivered",false):Courier.record_delivery(self)
	Raids.settle(self)
	Parley.mark_lost(self)
	Surrender.settle(self)
	GearDrops.settle(self)
	Supply.settle_fallen_kits(self)
	Fatigue.settle(self)
	for u in units+evacuated:
		if u.team!="player": continue
		for r in roster:
			if r.id==u.id:
				for key in ["level","xp","pow","defense","resistance","speed","weapon","item","reach"]:r[key]=u[key]
				r.max_hp=u.get("unwithered_hp",u.max_hp)
				for key in ["weapon_uses","forge_levels","pack"]:
					if u.has(key):r[key]=u[key].duplicate()
				for key in ["weapon_exp","secondary_exp"]:
					if u.has(key):r[key]=u[key]
				if permadeath and u.hp<=0 and not DeathDoor.downed(u):
					r.fallen=true;r.fallen_chapter=chapter;r.hp=0;deployed.erase(r.id)
	advance_chapter()
	return true

func advance_chapter():
	Civilians.settle(self)
	for unit in units+evacuated:
		unit.erase(FieldGuard.ORDER)
		unit.erase(Conditions.OVEREXTENDED)
		Conditions.clear_wither(unit)
		Riding.clear_indoor_stance(unit)
	units=units.filter(func(unit):return unit.team!=Watch.TEAM and not Paper.is_runner(unit))
	if phase==Watch.TEAM:phase="player"
	civilian_tiles.clear();dispatch={}
	staff_lights.clear()
	field_decoy=Decoy.EMPTY
	field_briar=Briar.EMPTY
	scouting_reports.clear()
	enemy_contacts.clear()
	scouted_ground.clear()
	ink_deadlines.clear();bank_light_deadlines.clear();faded_ink_roads.clear()
	var next=Forks.next_chapter(self)
	if next>chapter+1:
		for id in trials.injuries:
			if trials.injuries[id]==chapter+1:trials.injuries[id]=next
	chapter=next
	forward_deployment=false
	forward_approach_token=""
	raid_head_start=0
	clear_standard_defense()
	enemy_waves.clear()
	if chapter>=content.chapters.size():
		completed=true
		chapter=content.chapters.size()-1
	else:
		units.clear();evacuated.clear()
	trials.arrive(self)
	var capacity=int(info().deployment)
	deployed=deployed.slice(0,capacity)
	Fatigue.replace_resting(self)
	for u in available():
		if deployed.size()<capacity and u.id not in deployed and not Fatigue.resting(self,u):deployed.append(u.id)

func retry_battle() -> bool:
	if result()!="defeat":return false
	return trials.restart(self)

func next_player_turn() -> Array:
	var after_enemy=phase=="enemy"
	var civilian_updates=Civilians.advance(self) if after_enemy else []
	last_venom=Conditions.tick_venom(self,"enemy") if phase=="enemy" else {}
	last_surge=Flood.apply(self)
	if standard_hold_turn>0:
		if not all_standards_held():clear_standard_defense()
		elif after_enemy and standard_hold_turn==turn:
			var required=standard_defense_length(info())
			if required>1:standard_defense_count=mini(standard_defense_count+1,required)
	Readings.secure(self)
	if phase=="enemy":Fog.record_enemy_contacts(self)
	turn+=1
	phase="player"
	staff_lights.clear()
	field_decoy=Decoy.EMPTY
	field_briar=Briar.EMPTY
	for u in units:
		if u.team=="enemy":Conditions.clear(u);u.erase("pinned");u.erase("arrival_pause")
		if u.team=="player":
			u.erase(Conditions.OVEREXTENDED)
			Wear.draw_spare(self,u);u.erase("assisted_strike")
			u.erase(FieldGuard.ORDER)
			u.erase("field_rally")
			u.erase("second_wind_from")
		u.erase("lantern_raised");u.erase("ride_cost");u.erase("canto_steps");u.erase("charge_run");u.erase("braced");u.erase("warded");u.erase("field_lesson");u.acted=DeathDoor.downed(u) or Press.part(u);u.moved=false;u.erase("move_origin")
		u.hp+=terrain_recovery(u,pos(u))
	last_ink_seals=InkSeals.spring(self) if after_enemy else []
	apply_phase_renewal()
	faded_ink_roads=Winch.fade_ink_roads(self)
	bring_in_enemy_waves()
	last_ally_arrivals=AllyReserves.arrive(self)
	Fog.record_scouting(self)
	rewind.begin_phase(self)
	return civilian_updates

func apply_phase_renewal():
	last_renewals.clear()
	for unit in living(phase):
		var healed=Skills.renewal_recovery(self,unit)
		if healed<=0:continue
		unit.hp+=healed
		last_renewals[unit.id]=healed

func commit_casualties() -> Dictionary:
	Press.settle(self)
	Treasure.recover_keys(self)
	if dispatch.has("carrier"):
		for unit in units:
			if unit.hp<=0 and Courier.carrying(self,unit):Courier.drop_on_fall(self,unit)
	var consequences=trials.record_losses(self)
	rewind.protect(self)
	if not commits_losses_during_battle():return consequences
	Parley.mark_lost(self)
	for unit in units:
		if unit.team!="player" or unit.id=="lyra" or unit.hp>0 or DeathDoor.downed(unit):continue
		for recruit in roster:
			if recruit.id==unit.id:
				recruit.fallen=true;recruit.fallen_chapter=chapter;recruit.hp=0;deployed.erase(unit.id)
	return consequences

const SAVE_VERSION=6
const MAX_SAVE_CODE_LENGTH=1000000
const PRIOR_HARD_RESERVE_IDS={
	"Lowwater Camp":{"Flood ward Arcanist":["enemy_6","enemy_7"]},
	"Needle Weir":{"Southern winch crew":["enemy_5","enemy_6"]},
	"The Bent Mile":{"Toll captain":["enemy_6"]},
	"Kiln Court":{"West kiln swords":["enemy_5","enemy_6"]},
	"Lantern Quay":{"Shipboard signaler":["enemy_7","enemy_8"]},
	"House of Measures":{"Lower court relief":["enemy_6","enemy_7"]},
	"Pale Weir":{"Stone road escort":["enemy_5","enemy_6"]},
	"West Beacon":{"Ridge flankers":["enemy_6","enemy_7"]},
	"Scribe’s Close":{"Ward relief Arcanist":["enemy_7","enemy_8"]},
	"Mill Gate":{"Mobile field surgeon":["enemy_6","enemy_7"]},
	"Charter Steps":{"East watch relief":["enemy_6","enemy_7"]},
	"Drowned Archive":{"Ward map escort":["enemy_5","enemy_6"]},
	"The Binder’s Folio":{"Amber proofreader":["enemy_8"]},
}

const PRIOR_BATTLE_LAYOUTS={
	# Both revisions add dry landing tiles to the Last Margin's second river.
	"4082a9de7cc2a8cdbbc4ce463313554e1a494f2bdd006cfed81cd67b5ecc20a2":["095f9a169d62c82ec1550d04305f1f3d786ebd5eda0cf8d0482da77c412dd211","b861762b7c9e74458afc62053c7963f79b84045a9fc8f5448b1cd0dfd9e27891"],
	"095f9a169d62c82ec1550d04305f1f3d786ebd5eda0cf8d0482da77c412dd211":["b861762b7c9e74458afc62053c7963f79b84045a9fc8f5448b1cd0dfd9e27891"],
	"7bb48f48120f19bcfe356c9c35cf3cb93a3163939203ea8eb3ac748200652cf1":["17ba63c1876e76be509069b95c885b2bac324e4c06a2c2f0f92208ea89d53e51"],
	"a522b5dd5fcec348069f99f27458922b3f2876f9116cd8462a5e7bb1f1416b1b":["dd39e9eec3c38c8882634e3cd5624e98ef2ddea1053ee9114067a413292acffe"],
	"084ef5b2704ea7beebb8e2188c61fa4a8b618014af55c90ac63721e9a72f77b7":["030d29961f9fe211940b381ec63ecf30abafe70b5476e0ea220e42cdba2e00e4"],
	# The new tailrace stays clear of all earlier aqueduct placements.
	"d44ed4e3ba171145bd40ffd804dce6741f3da7ae32c1790cf198c0d8e729a023":["62159f1768963b19afd89ca2a7501e04ebb660c36ef635e20368aa1d6fb28092","180318bcf379828c09c8569ff90e96185fb7f187a4d027406bcd2c74356f901e"],
	"6e9f2e8004f42104ae08391d80b9faad6ec3fcb33a596c8de0d2c11f756dab50":["1d96ca738f7500b9c4c74c1ca77bc9905fee072c33534d4e12e2444ecfff3ed1","15ba1bdb32963c18055abc74aff69c8429eb37b0a4e64717cfdbf27e02bd3a75"],
	# Kingsroad's weigh-yard keeps the quay, checkpoint and original rider intact.
	"ba9eb7a9c7d5c38acb3de5eaa617fb3fe4b60a7ee0cc6ad1a52fc407ee0367d3":["5ff97d2f9e07c10ba6258cb13d42ed29980ec0524649bf9486cf46d9b4d5a4e2","cc7738888246bacfa9a88023224e4a0f1cfd01425669b1b784735becb89a1ddc"],
	"fde26d638d28c0a0cbdb44041d2e3e9363e8ac3a5de0501db8467b37c4a09c20":["3843efb9d8ae1906c04fabbd52cb2c46a780f801af358553c11d25da4c28f88e","cd5f3d67484099c9fd37e81702524004a39fbfe7f63e4fc78fe8a9edda60c4db"],
	# Glass Harbor keeps its old coffer and four piers west of the new crosswalk.
	"1d668454729af5bca26c6bd200035e5403d6eb57f7a2dc135c86d58bc3a3d342":["c47d6f4eb41fff6795a2352ea3c364a630f90260dbb3a44d426c2d836c30b584","23ef33b50d02d7974482b0ec66c3f38874c77a0c74b751473cf15447830b00d6"],
	"51cabe5ee37f1bf8ddd03e982b2b95ffb94b0dcb55c24bf5d6c8b489a6142024":["9a3712a5d8eb18c0d2b8c0b64df493d08bbe0e458d42f594ab1454a9f46a55b7","6c0f4a4dad1b473e2ab3c13509bf066192f371c555174daf429f95c4297510f8"],
	# Windscar's ravine and eastern paths keep the old exit and receiving station.
	"928fcdb6f4d92c38cfa7da83e324187d12e65d1688ffcdb9c38d02f65d2f30e4":["a03938b26935cce79ac20853acd03d0d79e7cb53df12bd47ffd597abe601de48","28c3bb2d54cac4c79833e62d3aec24af595c19c37ba91166bd2e08ea30035886"],
	"24d86e8fe79bcb37d45441678c1a72e5cf1e90623226f86bbbfe56372e87cc23":["3ecedd75c946dc7c105705e01721dafc8e9aebea48bb214cab960a88c15c4750","f4748d45ac5656ac47df0fdf3ff612ba46e96c9c33426d739429a791f670c71e"],
	# The Bent Mile marks the drovers’ lane across formerly plain squares.
	"1126e3ea098b04f2d1ca69466b00359a4ca2637d1de38c32dcf5a46ad3b50014":["e7f175a53f3cf78e079aea094c6694e9fcdfeaabaa5b47f9f919be45981267b2"],
	# The Mill Gate footbridges, Kingsroad quay and Reed Crossing towpath preserve existing positions.
	"87380ae44357f3ff3739c4debeec23e59e935a858a3b7936b4b84e2f911f0fa3":["7cd02f051c8cccb0a9dfd174183702b39a34668f78c762d5e30608dc7f19e201"],
	"3843efb9d8ae1906c04fabbd52cb2c46a780f801af358553c11d25da4c28f88e":["cd5f3d67484099c9fd37e81702524004a39fbfe7f63e4fc78fe8a9edda60c4db"],
	"5ff97d2f9e07c10ba6258cb13d42ed29980ec0524649bf9486cf46d9b4d5a4e2":["cc7738888246bacfa9a88023224e4a0f1cfd01425669b1b784735becb89a1ddc"],
	"4d9e862b31a31daf953eaf7f359518b32c8950893e57b5ef2d47df3430d0aa8e":["44f601ccf01ca7f232473ad33aca52b8b0e53a7b0c419d5a42909b3889d04c91"],
	"c5673b5ed261a6c9888ff40c4fd759cf79c296479ece0727f42cd06cbd80ebb3":["07c512efc6da5f3f2f5d12b8b59ad57aabd7b44b3dcf591a0320f2fbd65a76f4"],
	# Reed Crossing keeps the two original bridges and the lower deck.
	"1fdf50d7bd74c350d82dd3e1824c44f8c6387f03757cbbd60969d5ccb94b655c":["4d9e862b31a31daf953eaf7f359518b32c8950893e57b5ef2d47df3430d0aa8e","44f601ccf01ca7f232473ad33aca52b8b0e53a7b0c419d5a42909b3889d04c91"],
	"659aa3c80481e86e0e8659b9704230746f51834db4324297054d6b5213f8150b":["c5673b5ed261a6c9888ff40c4fd759cf79c296479ece0727f42cd06cbd80ebb3","07c512efc6da5f3f2f5d12b8b59ad57aabd7b44b3dcf591a0320f2fbd65a76f4"],
	"b08d7f1ae8fedb5862b438bcc105f35c8a722996d92eecef10f169042f909158":["7c5f5d96a821a0bdd18b5a0fe30767e0907bfcbad9141f515c37281e7f36cd99"],
	"cb7209f4dfda854f0f6e0dc85b4c429e42175d2cc1c7eb2bd066b8339cb05f36":["ed242b44fb4bf0ca4b363dc5bdd018bc75c388cf40cdec6789ade6ac1bfe739e"],
	"125c0b0cba84798f76f639548687cac7216c012b3ba6ee9818740da8317561f9":["b08d7f1ae8fedb5862b438bcc105f35c8a722996d92eecef10f169042f909158","7c5f5d96a821a0bdd18b5a0fe30767e0907bfcbad9141f515c37281e7f36cd99"],
	"8558eb677c16218679f292408da367233b710464dd31ad8729c2f7c246e9d37f":["cb7209f4dfda854f0f6e0dc85b4c429e42175d2cc1c7eb2bd066b8339cb05f36","ed242b44fb4bf0ca4b363dc5bdd018bc75c388cf40cdec6789ade6ac1bfe739e"],
	"9a3712a5d8eb18c0d2b8c0b64df493d08bbe0e458d42f594ab1454a9f46a55b7":["6c0f4a4dad1b473e2ab3c13509bf066192f371c555174daf429f95c4297510f8"],
	"c47d6f4eb41fff6795a2352ea3c364a630f90260dbb3a44d426c2d836c30b584":["23ef33b50d02d7974482b0ec66c3f38874c77a0c74b751473cf15447830b00d6"],
	"1c96b5bb61bb7f9dcdc93bb0e2d79ff72a05bc4b1cf09e52d60bbb78ea02b9d5":["bb42fa32d002373dc66082b046ed9ba6f23276a767592b8b8ef6196afb852fd7"],
	"216f66fead47b691e6fed2c8e6fc0524ae45104b863b9496540100aae9f1d989":["11fe2c866e96bcb726c38589fa90367e737ddb807a3cd8fd1f34eb86c1b08498"],
	# Hallow Abbey's relocated outer edge preserves both chapel aisles and the granary screen.
	"fca8c16f2a86ba7c4fb1c204eeeb2dbbeea10d0dd92761c94895294fb87fde12":["1c96b5bb61bb7f9dcdc93bb0e2d79ff72a05bc4b1cf09e52d60bbb78ea02b9d5","bb42fa32d002373dc66082b046ed9ba6f23276a767592b8b8ef6196afb852fd7"],
	"5bee2da715c89afc2276b26343c13a14cfe6d224dbc1f7abd412f31b06a7115e":["216f66fead47b691e6fed2c8e6fc0524ae45104b863b9496540100aae9f1d989","11fe2c866e96bcb726c38589fa90367e737ddb807a3cd8fd1f34eb86c1b08498"],
	"3ecedd75c946dc7c105705e01721dafc8e9aebea48bb214cab960a88c15c4750":["f4748d45ac5656ac47df0fdf3ff612ba46e96c9c33426d739429a791f670c71e"],
	"a03938b26935cce79ac20853acd03d0d79e7cb53df12bd47ffd597abe601de48":["28c3bb2d54cac4c79833e62d3aec24af595c19c37ba91166bd2e08ea30035886"],
	"4ac2ddf15876c9fcc04e3d565ae7b37b6fdeee3fe614b81fdd1940372c8d8772":["480b52467ba71f7ec309e2e73584d91fc67fe74cbb2cd725c239db9b4391eaf8"],
	"ddecc2472eca3d1af959a427ae0f212a553a7542948d2014f6e09a676884a74c":["915deb8b6b735df1d2c3a3cd7f0b9a2339d595755cbee6c4ae3ccff9014e8e5d"],
	# Cinderford's ferry bank leaves the existing deployment and enemy IDs in place.
	"01b166944570a7150150458de7bf8d3be19c9ef66ba9fb600f2954def14a6d6e":["71a1e6e01188a0b078d5af4f20eb75d62d147953e31a31112324ef941dc30628","4ac2ddf15876c9fcc04e3d565ae7b37b6fdeee3fe614b81fdd1940372c8d8772","480b52467ba71f7ec309e2e73584d91fc67fe74cbb2cd725c239db9b4391eaf8"],
	"54098a23b352006ef9e5e911eaf6abbea45a93b9b834a5e5173f781d7fe18378":["67afeff2c12b7994720985372edf37d5ebe9b5232401acb5e74c2b3dd6d3d441","ddecc2472eca3d1af959a427ae0f212a553a7542948d2014f6e09a676884a74c","915deb8b6b735df1d2c3a3cd7f0b9a2339d595755cbee6c4ae3ccff9014e8e5d"],
	"71a1e6e01188a0b078d5af4f20eb75d62d147953e31a31112324ef941dc30628":["4ac2ddf15876c9fcc04e3d565ae7b37b6fdeee3fe614b81fdd1940372c8d8772","480b52467ba71f7ec309e2e73584d91fc67fe74cbb2cd725c239db9b4391eaf8"],
	"67afeff2c12b7994720985372edf37d5ebe9b5232401acb5e74c2b3dd6d3d441":["ddecc2472eca3d1af959a427ae0f212a553a7542948d2014f6e09a676884a74c","915deb8b6b735df1d2c3a3cd7f0b9a2339d595755cbee6c4ae3ccff9014e8e5d"],
	"62159f1768963b19afd89ca2a7501e04ebb660c36ef635e20368aa1d6fb28092":["180318bcf379828c09c8569ff90e96185fb7f187a4d027406bcd2c74356f901e"],
	"1d96ca738f7500b9c4c74c1ca77bc9905fee072c33534d4e12e2444ecfff3ed1":["15ba1bdb32963c18055abc74aff69c8429eb37b0a4e64717cfdbf27e02bd3a75"],
	"b124e135b58af860dd316edf16e7d8285aa5a46053f6b68404a33401e9bb4cda":["9994f4a90ad11800e856c5b45ee1871c686c4d2665a37ced582d7f94a0942d2c"],
	"5774dca786ec96468c4c39330d56e9af705ad520da10ae13d3199f47fbfab0e4":["200fcc4211153b8c0bab2850ab25ab612fbf9ab1cbb9959452aa2c497009a8db"],
	"9e4275270376bad4065a98c1e9bf66dbf816831c3a128f19d00a14dde6ba197a":["b124e135b58af860dd316edf16e7d8285aa5a46053f6b68404a33401e9bb4cda","9994f4a90ad11800e856c5b45ee1871c686c4d2665a37ced582d7f94a0942d2c"],
	"7962a75ba57612c88409b2d55022e715a06a15edfeab1aae4fd56b69ecbfc7ab":["5774dca786ec96468c4c39330d56e9af705ad520da10ae13d3199f47fbfab0e4","200fcc4211153b8c0bab2850ab25ab612fbf9ab1cbb9959452aa2c497009a8db"],
	"f82fc051e00956c4958a2099d4b30273fc42fd292566d1f85b2caea669011677":["8eeb355e6a37d80fcb9ab8861262ca38ae715991ed7a56ddec7f70827e0461d1"],
	"30a8e77cf756c33d6411a594cc482409bd08dc2c75f2b18db9264daaf02e253e":["cddd6f2ba60b8c388a91f1b94ccb69cb8f1b9cfdc1c04dc26a302dd53ab032dd"],
	"eb3c2373e217ca7f9092564955b16086371c5007872bebb548f86e352163ce23":["f82fc051e00956c4958a2099d4b30273fc42fd292566d1f85b2caea669011677","8eeb355e6a37d80fcb9ab8861262ca38ae715991ed7a56ddec7f70827e0461d1"],
	"651615ff5c80553f7cff824baf448322eb64237c50c6b6be1fa4e064b8c84f77":["30a8e77cf756c33d6411a594cc482409bd08dc2c75f2b18db9264daaf02e253e","cddd6f2ba60b8c388a91f1b94ccb69cb8f1b9cfdc1c04dc26a302dd53ab032dd"],
	"bc3808ff7f153b3dbc73cd0d7a29d81917b26b754a25394cb23489417395e87d":["bd5d1304da6a7779c3b4fbf8c2de4eeb07b07f1f5372ec66cfc409deb0e6be71"],
	"1a149a9fe761974e42c6588534f47734fb33871eec88d75aefd92f112c576e0e":["e18288b5d7ac1233653f6168cd7e82d29dddd8ff48c4debbbe7b4371b7245eed"],
	"5da71be14e349a74498e75d0f95955099ac6bcf112fd826d426b495c1588a7e8":["bc3808ff7f153b3dbc73cd0d7a29d81917b26b754a25394cb23489417395e87d","bd5d1304da6a7779c3b4fbf8c2de4eeb07b07f1f5372ec66cfc409deb0e6be71"],
	"73be55b3be5ecb9c93b1189545a599ecb6aeb6fc3cdbcdc275eaf5fa6f03df63":["1a149a9fe761974e42c6588534f47734fb33871eec88d75aefd92f112c576e0e","e18288b5d7ac1233653f6168cd7e82d29dddd8ff48c4debbbe7b4371b7245eed"],
	"0246945e180c5869248243d9ae0db0eb12db2becc373f1b4958ceb657a60b376":["d921535f2a057615a914ac0b785a7da9da318da342ab0878d76886fa4c434560"],
	"5ec716c7612a43bd8b8e5daf13acf68418c8dd549c80046adde73010b566f8ac":["9fb84eaed8f2d0d9aa1215fbd6fc4435fb321ef6d00b2e6d9e6f89f80f89034d"],
	"8a74de6b718fe3f10f5a64d85d9dba8d2b63950f69405dfd253d3e5c87ea0d98":["0246945e180c5869248243d9ae0db0eb12db2becc373f1b4958ceb657a60b376","d921535f2a057615a914ac0b785a7da9da318da342ab0878d76886fa4c434560"],
	"03f32cd4408c0f4a76258fee11173d0ba95d6e21a08ad0a3880e01084c3e3b1d":["5ec716c7612a43bd8b8e5daf13acf68418c8dd549c80046adde73010b566f8ac","9fb84eaed8f2d0d9aa1215fbd6fc4435fb321ef6d00b2e6d9e6f89f80f89034d"],
	"74f48f26bbfac4a7d91e6fd25853fe7ba19f92c09ba2c0dc43636a817f9a3289":["6ca43ff2576fb8b5f0dde191fce723e1d2385a1325cdc21dea5bdaa24e478c40"],
	"63039d534c8aba5e66dacf4076d8e0f1dfa7d8a6452fdc1a0b136c5f70659edf":["74f48f26bbfac4a7d91e6fd25853fe7ba19f92c09ba2c0dc43636a817f9a3289","6ca43ff2576fb8b5f0dde191fce723e1d2385a1325cdc21dea5bdaa24e478c40"],
	"708e569bdca056a6b813ec5f8a0ef774f4ff0d5f738e6ecfe1005982ba07e4ef":["9b335cc60b218efc575cc7bc9eaf2f78298ace62dffd2ce6f0545d1789f1e701"],
	"42a23a7929bcdf9cc2cbd3c966ff6dffa31210d03b8ab50e54ea4b9435b68758":["708e569bdca056a6b813ec5f8a0ef774f4ff0d5f738e6ecfe1005982ba07e4ef","9b335cc60b218efc575cc7bc9eaf2f78298ace62dffd2ce6f0545d1789f1e701"],
	"9b850ad74e4b98af061ca2658ce1c39b65ec839e22f0c679938f8961c404deb8":["1126e3ea098b04f2d1ca69466b00359a4ca2637d1de38c32dcf5a46ad3b50014","e7f175a53f3cf78e079aea094c6694e9fcdfeaabaa5b47f9f919be45981267b2"],
	"d30d0802e327da637502284fc08237172201133163fbf384a02d3375ec9d687d":["5987f7492c0818bb7b5f636ddbf173bcbf5413a2dc8ccc8552be7341af2d41a9"],
	"2bdb429345e6f8441a38f701753f86f02d053c9380605ecf4f9e6c98ed97b77f":["d30d0802e327da637502284fc08237172201133163fbf384a02d3375ec9d687d","5987f7492c0818bb7b5f636ddbf173bcbf5413a2dc8ccc8552be7341af2d41a9"],
	"63777cfd374748add02e13ba7776bdb2ef309122483dad5c92f42f93cb452c34":["70c1b94dbe842221a70d9d51546ae2f8de0caa23289fa7859de2786b8cac7613"],
	"1bf9ec707bed4e8aa40042b2a0d576e3b43f239a9b44f1b2cf79c6034bd4c9e1":["63777cfd374748add02e13ba7776bdb2ef309122483dad5c92f42f93cb452c34","70c1b94dbe842221a70d9d51546ae2f8de0caa23289fa7859de2786b8cac7613"],
	"5d542482e92f1f185acb44d8164eec391fb0033a1c7615bb98528fc228f866e5":["176d2a44606cb46959a800435f29e78b9a9891de1b6c737c96c1611d256d4418"],
	"83d2503991bd0299a8deed53ec1b932fba32bb7ed31092c62c3e1163826dc50f":["5d542482e92f1f185acb44d8164eec391fb0033a1c7615bb98528fc228f866e5","176d2a44606cb46959a800435f29e78b9a9891de1b6c737c96c1611d256d4418"],
	"68ff3f34e4223ac5da1ebe195d3c5655c9c9574fef541db30b0525c52b365257":["59ca24e87fd360c126fc1fc84c23cd723e29de78d46bce1f60a87768fae7bf47"],
	"fb0b6663285cfc14f3b23cdee2831a0f68cf10720e78cfabf60617ccc7170de7":["68ff3f34e4223ac5da1ebe195d3c5655c9c9574fef541db30b0525c52b365257","59ca24e87fd360c126fc1fc84c23cd723e29de78d46bce1f60a87768fae7bf47"],
	"b6cdb4feaae69ba08ba3acbd869917a2b47f15497f2bb886cc87d27cb79bd5c6":["6b457e532962dc7cb334896fd328a1f0593701606f51afc329b8ea22ded05884"],
	"34db1bb3396a2cce32fdd2d6ce1736ea26887d6246319d1cf62b943aa18cf8d7":["b6cdb4feaae69ba08ba3acbd869917a2b47f15497f2bb886cc87d27cb79bd5c6","6b457e532962dc7cb334896fd328a1f0593701606f51afc329b8ea22ded05884"],
	"4d53acfc87a3ca5d933cbfd50e62770829dd7ac5b56592ee16cfe4b0cf20dfe0":["084ef5b2704ea7beebb8e2188c61fa4a8b618014af55c90ac63721e9a72f77b7","030d29961f9fe211940b381ec63ecf30abafe70b5476e0ea220e42cdba2e00e4"],
	"1d44a41773a680cc18a9da49f19c192e8c730d8787a009cd9f0d39e790c8df4f":["4d53acfc87a3ca5d933cbfd50e62770829dd7ac5b56592ee16cfe4b0cf20dfe0","084ef5b2704ea7beebb8e2188c61fa4a8b618014af55c90ac63721e9a72f77b7","030d29961f9fe211940b381ec63ecf30abafe70b5476e0ea220e42cdba2e00e4"],
	"5c181b675b86e207260f28d2f6340f8a23c7998fff62d3dacd928629b1706fde":["87380ae44357f3ff3739c4debeec23e59e935a858a3b7936b4b84e2f911f0fa3","7cd02f051c8cccb0a9dfd174183702b39a34668f78c762d5e30608dc7f19e201"],
	"fc1d939afe67ade068bb4954164497587899d4090ff7229baadd03d221b12db9":["5c181b675b86e207260f28d2f6340f8a23c7998fff62d3dacd928629b1706fde","87380ae44357f3ff3739c4debeec23e59e935a858a3b7936b4b84e2f911f0fa3","7cd02f051c8cccb0a9dfd174183702b39a34668f78c762d5e30608dc7f19e201"],
	"ef4db1972e4c894905fffea92d455cd26ed18131af220d7390d9d9fa059bcbfa":["416c7a8e65deb6b58322acc84c5ae3d2f9740b68a06dc83e61de276d3d0d4896"],
	"18942a9954e443159c26e921a1ce0d4ef7b497c9660f643433de8bf9cb2cbdcf":["ef4db1972e4c894905fffea92d455cd26ed18131af220d7390d9d9fa059bcbfa","416c7a8e65deb6b58322acc84c5ae3d2f9740b68a06dc83e61de276d3d0d4896"],
	"53222886ce5916309474faa98e0754ad1dc0329140ca9856f46d4032f63a2911":["dd797ac318294a6182e420011c8844fa4ebdf0f127e61fc5ab42529029aa5589"]
}

func layout_data() -> Array:
	# The layout signature protects positions and ordinary schedules. Optional
	# summons use the same saved wave and equipment is saved on each unit.
	var placement=info().enemies.duplicate(true)
	for entry in placement:
		for key in ["item","parley","wing_mount","summon_caster","packed_gear","patrol_route","tonic_thief","reserve_health",Surrender.PASS_KEY,Surrender.TERMS_LINE]:entry.erase(key)
	var result=[info().map,info().deployment_positions,placement,info().objective_position]
	var standards=info().get("extra_standards",[])
	if not standards.is_empty():result.append(standards)
	if info().has("hold_enemy_phases"):result.append({"hold_enemy_phases":standard_defense_length(info())})
	var rain=info().get("rain",{})
	if rain.get("shrouds_sight",false):result.append({"rain":rain})
	var snow=info().get("snow",{})
	if snow.get("shrouds_sight",false):result.append({"snow":snow})
	var reflectors=Fog.reflectors(info())
	if not reflectors.is_empty():
		result.append({"reflectors":reflectors.map(func(site):return [site.id,site.position,Fog.signal_radius(site),site[Fog.REFLECTOR]])})
	var signal_waves=(info().enemies+info().get("hard_enemies",[])).filter(func(entry):
		return entry.has("arrival_site") and reserve_signal(info(),entry.arrival_site))
	if not signal_waves.is_empty():
		result.append({"signal_waves":signal_waves.map(func(entry):
			return [entry.get("name",""),entry.position,reinforcement_schedule(entry,info())])})
	if Flood.current(info())!=Vector2i.ZERO:
		result.append({"current_surge":info().flood})
	if info().has("opening_hazard"):
		result.append({"opening_hazard":info().opening_hazard,"schedule":info().flood})
	if info().has("opening_supply_raids"):
		result.append({"opening_supply_raids":info().opening_supply_raids})
	var escort_ferries=Ferries.escort_sites(info())
	if not escort_ferries.is_empty():result.append({"escort_ferries":escort_ferries})
	if info().get("presentation","")=="valley_table":
		var posts=SupplyPosts.sites(info())
		if not posts.is_empty():result.append({"supply_posts":posts.map(func(site):return [site.id,site.position,site.supply_post.raider,site.supply_post.turn])})
	return result

func layout_signature() -> String:
	# Draft coordinates have integer values before editing and JSON numbers after reload.
	return JSON.stringify(JSON.parse_string(JSON.stringify(layout_data(),"",true,true))).sha256_text()

func matches_layout_signature(signature: String) -> bool:
	var current=layout_signature()
	return signature==current or signature in PRIOR_BATTLE_LAYOUTS.get(current,[]) or signature==JSON.stringify(layout_data()).sha256_text()

func save_data(stage: String,include_rewind=true) -> Dictionary:
	var saved={"version":SAVE_VERSION,"trials":trials.to_data(),"death_door":death_door,"action_saves":action_saves,"permadeath":permadeath,"battle_supports":battle_supports,"layout_signature":layout_signature(),"story_seen":story_seen,"supports":supports.state,"chapter":chapter,"turn":turn,"phase":phase,"roster":roster,"units":units if evacuated.is_empty() else units+evacuated,"deployed":deployed,"formation_order":formation_order,"completed":completed,"rng":str(rng.state),"stage":stage}
	if forward_deployment:
		saved.forward_deployment=true
		if not forward_approach_token.is_empty():saved.forward_approach_token=forward_approach_token
	if stage=="battle" and not bell_uses.is_empty():saved.bell_uses=bell_uses.duplicate()
	if stage=="battle" and not wall_damage.is_empty():saved.wall_damage=wall_damage.duplicate()
	if stage=="battle" and not surrenders.is_empty():saved.surrenders=surrenders.duplicate(true)
	if not convoy.is_empty():saved.convoy=convoy.duplicate(true)
	if camp_experience>0:saved.camp_experience=camp_experience
	if not sparring_receipts.is_empty():saved.sparring_receipts=sparring_receipts.duplicate(true)
	if not rest_draughts_used.is_empty():saved.rest_draughts_used=rest_draughts_used.duplicate()
	if content.has("authoring_signature"):saved.campaign_id=content.authoring_signature
	if not run_id.is_empty():saved.run_id=run_id
	if stage=="battle" and not civilian_tiles.is_empty():saved.civilian_tiles=civilian_tiles.duplicate(true)
	if stage=="battle" and not dispatch.is_empty():saved.dispatch=dispatch.duplicate(true)
	if stage=="battle" and not enemy_waves.is_empty():saved.enemy_waves=enemy_waves
	if stage=="battle" and not staff_lights.is_empty():saved.staff_lights=staff_lights.map(func(tile):return [tile.x,tile.y])
	if stage=="battle" and field_decoy!=Decoy.EMPTY:saved.field_decoy=[field_decoy.x,field_decoy.y]
	if stage=="battle" and field_briar!=Briar.EMPTY:saved.field_briar=[field_briar.x,field_briar.y]
	if stage=="battle" and not scouting_reports.is_empty():saved.scouting_reports=scouting_reports.duplicate(true)
	if stage=="battle" and not enemy_contacts.is_empty():saved.enemy_contacts=enemy_contacts.map(func(tile):return [tile.x,tile.y])
	if stage=="battle" and not scouted_ground.is_empty():saved.scouted_ground=Fog.ground_rows(self)
	if stage=="battle" and not ink_deadlines.is_empty():saved.ink_deadlines=ink_deadlines.duplicate()
	if stage=="battle" and not bank_light_deadlines.is_empty():saved.bank_light_deadlines=bank_light_deadlines.duplicate()
	if stage=="battle" and standard_hold_turn>0:saved.standard_hold_turn=standard_hold_turn
	if stage=="battle" and standard_defense_count>0:saved.standard_defense_count=standard_defense_count
	if stage=="battle" and raid_head_start>0:saved.raid_head_start=raid_head_start
	if stage=="battle" and include_rewind:
		rewind.protect(self)
		var record=rewind.to_data()
		if not record.is_empty():saved.rewind=record
	return saved

func save_game(path: String,stage: String) -> bool:
	var previous=read_saved_data(path)
	var data=save_data(stage)
	if trials.release_rules and permadeath and action_saves:
		var same_run=not previous.is_empty() and previous.get("run_id","")==run_id
		var recorded=int(previous.get("trials",{}).get("commit_revision",0)) if same_run else 0
		var same_checkpoint=false
		if same_run:
			var last=previous.duplicate(true)
			last.erase("save_sequence");last.trials.erase("commit_revision")
			data.trials.erase("commit_revision")
			same_checkpoint=JSON.parse_string(JSON.stringify(data))==last
		trials.commit_revision=maxi(trials.commit_revision,recorded)+(0 if same_checkpoint else 1)
		data.trials.commit_revision=trials.commit_revision
	data.save_sequence=int(previous.get("save_sequence",0))+1
	var serialized=JSON.stringify(data)
	var file=FileAccess.open(path+".tmp",FileAccess.WRITE)
	if file==null:return false
	file.store_string(serialized);file.flush();file.close()
	if not browser_journal.write_record(path,serialized):return false
	if action_saves:
		if DirAccess.copy_absolute(path+".tmp",path+".bak.tmp")!=OK:return false
		if DirAccess.rename_absolute(path+".bak.tmp",path+".bak")!=OK:return false
	elif FileAccess.file_exists(path) and DirAccess.copy_absolute(path,path+".bak")!=OK:return false
	return DirAccess.rename_absolute(path+".tmp",path)==OK

func permits_committed_transfer(incoming: Dictionary,current: Dictionary) -> bool:
	var identity=current.get("run_id","")
	if identity.is_empty() or incoming.get("run_id","")!=identity:return true
	var ledger=current.get("trials",{})
	if not ledger.get("release_rules",false) or not current.permadeath or not current.action_saves:return true
	var imported=incoming.get("trials",{})
	if not imported.get("release_rules",false) or not incoming.get("permadeath",false) or not incoming.get("action_saves",false):return false
	if int(imported.get("commit_revision",0))<int(ledger.get("commit_revision",0)):return false
	var lost=current.roster.filter(func(unit):return unit.get("fallen",false)).map(func(unit):return unit.id)
	var incoming_lost=incoming.roster.filter(func(unit):return unit.get("fallen",false)).map(func(unit):return unit.id)
	return lost.all(func(id):return id in incoming_lost)

func read_saved_data(path: String) -> Dictionary:
	var newest={}
	var records=[browser_journal.read_record(path)]
	for candidate in [path,path+".bak",path+".tmp"]:
		if not FileAccess.file_exists(candidate):continue
		records.append(FileAccess.get_file_as_string(candidate))
	for record in records:
		if record.is_empty():continue
		var parser=JSON.new()
		if parser.parse(record)!=OK or not valid_save(parser.data):continue
		if newest.is_empty() or int(parser.data.get("save_sequence",0))>int(newest.get("save_sequence",0)):newest=parser.data
	return newest

func has_save_header(data) -> bool:
	if not data is Dictionary:return false
	for key in ["version","chapter","turn","phase","roster","units","deployed","completed","rng","stage"]:
		if not data.has(key):return false
	for key in ["version","chapter","turn"]:
		if not (data[key] is float or data[key] is int) or not is_finite(float(data[key])) or data[key]!=int(data[key]):return false
	if int(data.version) not in [1,2,3,4,5,SAVE_VERSION]:return false
	if int(data.chapter)<0 or int(data.turn)<1:return false
	if data.phase not in ["player","enemy",Watch.TEAM] or data.stage not in ["camp","battle","ending"]:return false
	if data.phase==Watch.TEAM and data.stage!="battle":return false
	if not data.completed is bool or not data.rng is String or not data.rng.is_valid_int():return false
	return data.roster is Array and data.units is Array and data.deployed is Array

func valid_save(data) -> bool:
	var updated=migrate_chronicle_save(data)
	var previous=content.chapters
	content.chapters=chapters_for_save(updated)
	var valid=valid_current_save(updated)
	content.chapters=previous
	return valid

func chapters_for_save(data) -> Array:
	if not content.has("battle_revisions") or not has_save_header(data):return content.chapters
	if data.stage!="battle":return authored_chapters
	var signature=data.get("layout_signature","")
	var revision=content.battle_revisions.get(signature,{}) if signature is String else {}
	if revision.is_empty() or int(data.chapter)!=revision.chapter:return authored_chapters
	var chapters=authored_chapters.duplicate()
	var earlier=chapters[revision.chapter].merged(revision.fields,true)
	for field in revision.get("remove",[]):earlier.erase(field)
	chapters[revision.chapter]=earlier
	return chapters

static func register_windscar_ravine_revisions(revisions: Dictionary,level: Dictionary,index: int):
	var enemies=level.enemies.filter(func(entry):return entry.position[1]<20)
	var earlier={"chapter":index,"fields":{
		"map":level.map.slice(0,20),"enemies":enemies,"enemy_count":enemies.size(),
		"hard_enemies":level.hard_enemies.filter(func(entry):return entry.position[1]<20),
		"ridges":level.ridges.filter(func(point):return point[1]<20),
		"landmarks":level.landmarks.filter(func(item):return item.position[1]<20),
		"site_scenes":level.site_scenes.filter(func(site):return site.position[1]<20),
		"tactical_brief":level.tactical_brief.get_slice(" In fog, light the waylamp",0),
	},"remove":["opening_signals"]}
	if level.has("hard_brief"):earlier.fields.hard_brief=level.hard_brief.get_slice(" The Ravine lamp runner",0)
	for signature in ["928fcdb6f4d92c38cfa7da83e324187d12e65d1688ffcdb9c38d02f65d2f30e4","24d86e8fe79bcb37d45441678c1a72e5cf1e90623226f86bbbfe56372e87cc23"]:
		revisions[signature]=earlier
		for previous in PRIOR_BATTLE_LAYOUTS[signature]:revisions[previous]=earlier

static func register_starfall_dispatch_revisions(revisions: Dictionary,level: Dictionary,index: int):
	var enemies=level.enemies.filter(func(entry):return entry.position[0]<30)
	var earlier={"chapter":index,"fields":{
		"map":level.map.map(func(row):return row.left(29)+"#"),
		"enemies":enemies,"enemy_count":enemies.size(),
		"site_scenes":level.site_scenes.filter(func(site):return site.id not in ["dispatch_gate","dispatch_register"]),
		"tactical_brief":level.tactical_brief.get_slice(" The dispatch register",0),
	}}
	for signature in ["9e4275270376bad4065a98c1e9bf66dbf816831c3a128f19d00a14dde6ba197a","7962a75ba57612c88409b2d55022e715a06a15edfeab1aae4fd56b69ecbfc7ab"]:
		revisions[signature]=earlier
		for previous in PRIOR_BATTLE_LAYOUTS[signature]:revisions[previous]=earlier

static func register_reddeep_yard_revisions(revisions: Dictionary,level: Dictionary,index: int):
	var map=level.map.map(func(row):return row.left(30))
	map[9]=map[9].left(29)+"#"
	var foes=level.enemies.filter(func(entry):return entry.get("name","")!="Washhouse watch")
	var sites=level.site_scenes.filter(func(site):return site.id!="washhouse_shutter").duplicate(true)
	for site in sites:
		if site.id=="vent_crew":site.escort.erase("refuge")
	var earlier={"map":map,"enemies":foes,"enemy_count":foes.size(),"site_scenes":sites,
		"landmarks":level.get("landmarks",[]).filter(func(item):return item.position[0]<30),
		"tactical_brief":"The furnace channels split the yards. The quench workers take the lower catwalk before the Shift bailiff arrives on turn four. If Noor and Galen spoke at Starfall, two allies can take the Apprentices’ stair to the west end of that catwalk. Farther east, the vent crew can take either slag crossing or the footboards if Starfall’s mirror log reached them."}
	var pre_yard={"chapter":index,"fields":earlier}
	for signature in ["32e6afdffaf487bd270f8e6e1273adb23c92b30c60d670692cd0fba171108e06","a5ec20bde7782c7cfec764a4bbb2779837c9842c23fbae72e9dac0ac6c8658eb"]:
		revisions[signature]=pre_yard
	var pre_steam=earlier.merged({"site_scenes":sites.filter(func(site):return site.id!="quench_relief_valve")},true)
	var initial={"chapter":index,"fields":pre_steam,"remove":["flood","opening_hazard"]}
	for signature in ["eb3c2373e217ca7f9092564955b16086371c5007872bebb548f86e352163ce23","651615ff5c80553f7cff824baf448322eb64237c50c6b6be1fa4e064b8c84f77"]:
		revisions[signature]=initial
		for previous in PRIOR_BATTLE_LAYOUTS.get(signature,[]):revisions[previous]=initial

static func register_kingsroad_wagon_barn_revision(revisions: Dictionary,level: Dictionary,index: int):
	var old={
		"map":level.map.slice(0,19).map(func(row):return row.left(28)),
		"enemies":level.enemies.filter(func(enemy):return enemy.get("name","")!="Wagon barn guard"),
		"hard_enemies":level.hard_enemies.filter(func(enemy):return enemy.name!="East gate rider"),
		"landmarks":level.landmarks.filter(func(item):return item.position[0]<28 and item.position[1]<19),
		"site_scenes":level.site_scenes.filter(func(site):return site.id!="wagon_barn"),
		"tactical_brief":"Seize the checkpoint standard. With Fog and scouting on, light the North bridge lamp to reveal the patrol along the barricade. The Towpath lamp lights the southern approach to the register. Read the register before enemy phase four to recall the relief rider. Farther east, the weigh-yard bow covers the freight orders that can recall the toll escort before enemy phase six.",
		"hard_brief":"A field Warden supports the garrison behind the standard. Wounded guards can recover if the healer reaches them.",
	}
	old.enemy_count=old.enemies.size()
	var revision={"chapter":index,"fields":old,"remove":["forward_approach"]}
	var latest=["ba9eb7a9c7d5c38acb3de5eaa617fb3fe4b60a7ee0cc6ad1a52fc407ee0367d3",
		"fde26d638d28c0a0cbdb44041d2e3e9363e8ac3a5de0501db8467b37c4a09c20"]
	for signature in latest:
		revisions[signature]=revision
		for previous in PRIOR_BATTLE_LAYOUTS[signature]:
			revisions[previous]=revision

static func reed_before_toll_relief(level: Dictionary) -> Dictionary:
	var sites=level.site_scenes.duplicate(true)
	for site in sites:
		if site.id=="reed_toll_lamp":site.lines=site.lines.slice(0,2)
	return {"hard_enemies":level.hard_enemies.filter(func(entry):return entry.get("name","")!="Tollhouse relief"),"site_scenes":sites}

static func reed_before_toll_lamp(level: Dictionary) -> Dictionary:
	var previous=reed_before_toll_relief(level)
	var map=level.map.duplicate()
	map[4]=".....~~.f.ppoppppp.ppp..fp~~hf.f"
	var sites=previous.site_scenes.filter(func(site):return site.id!="reed_toll_lamp")
	var brief: String=level.tactical_brief.replace(" In fog, light the toll lamp just beyond the bridge to see Renn's position.","")
	return previous.merged({"map":map,"site_scenes":sites,"fog_enabled":false,"tactical_brief":brief},true)

static func greywood_before_charcoal_guard(level: Dictionary) -> Dictionary:
	var sites=level.site_scenes.duplicate(true)
	for site in sites:
		if site.id=="eda_wheel":site.escort.erase("approach_occupied_shelter")
	return {"hard_enemies":level.hard_enemies.filter(func(entry):return entry.get("name","")!="Charcoal guard"),"site_scenes":sites}

static func greywood_before_plank_lamp(level: Dictionary) -> Dictionary:
	var previous=greywood_before_charcoal_guard(level)
	var map=level.map.duplicate()
	map[12]="ffpppppppppppppppppppppfh~~pff"
	var sites=previous.site_scenes.filter(func(site):return site.id!="greywood_plank_lamp")
	var brief: String=level.tactical_brief.replace(" If the Cinderford medicine reached the ferryman, his family opens and lights a third crossing.","")
	return previous.merged({"map":map,"site_scenes":sites,"promised_bridges":[],"opening_signals":{},"tactical_brief":brief},true)

static func register_glass_breakwater_revisions(revisions: Dictionary,level: Dictionary,index: int):
	var map=level.map.slice(0,19).map(func(row):return row.left(29))
	map[10]=map[10].left(28)+"~"
	var enemies=level.enemies.filter(func(entry):return entry.position[0]<29)
	var brief: String=level.tactical_brief.trim_suffix(" The breakwater ferry crosses from the south landing to the outer mole.")
	var earlier={"chapter":index,"fields":{"map":map,"enemies":enemies,"enemy_count":enemies.size(),
		"hard_enemies":level.hard_enemies.filter(func(entry):return entry.position[0]<29),
		"site_scenes":level.site_scenes.filter(func(site):return site.id not in ["breakwater_ferry","mole_watch_signal"]),
		"tactical_brief":brief.replace("Clear the warehouses, piers and outer mole.","Clear the warehouses and the six piers.")}}
	if level.has("hard_brief"):
		earlier.fields.hard_brief=level.hard_brief.trim_suffix(" The Mole relief follows on phase eight unless the outer signal turns it back.")
	for signature in ["1d668454729af5bca26c6bd200035e5403d6eb57f7a2dc135c86d58bc3a3d342","51cabe5ee37f1bf8ddd03e982b2b95ffb94b0dcb55c24bf5d6c8b489a6142024"]:
		revisions[signature]=earlier
		for previous in PRIOR_BATTLE_LAYOUTS.get(signature,[]):
			if not revisions.has(previous):revisions[previous]=earlier

static func register_aqueduct_overflow_revisions(revisions: Dictionary,level: Dictionary,index: int):
	var map=level.map.map(func(row):return row.left(29))
	map[8]=map[8].left(28)+"~"
	map[16]=map[16].left(26)+"~~~"
	var enemies=level.enemies.filter(func(entry):return entry.position[0]<29)
	var flood=level.flood.duplicate(true)
	flood.tiles=flood.tiles.filter(func(tile):return tile[0]<29)
	var earlier={"chapter":index,"fields":{"map":map,"enemies":enemies,"enemy_count":enemies.size(),"flood":flood,
		"site_scenes":level.site_scenes.filter(func(site):return site.position[0]<29),
		"tactical_brief":level.tactical_brief.trim_suffix(" In the east basin, the winch trades the long deck for a shorter crossing onto flood-prone paving.")}}
	for signature in ["d44ed4e3ba171145bd40ffd804dce6741f3da7ae32c1790cf198c0d8e729a023","6e9f2e8004f42104ae08391d80b9faad6ec3fcb33a596c8de0d2c11f756dab50"]:
		revisions[signature]=earlier
		for previous in PRIOR_BATTLE_LAYOUTS.get(signature,[]):
			if not revisions.has(previous):revisions[previous]=earlier

static func register_hallow_infirmary_revisions(revisions: Dictionary,level: Dictionary,index: int):
	var before_court={"chapter":index,"fields":hallow_before_infirmary_court(level)}
	for signature in ["a942d365a9cdfd08c910049b2d4d5ddef9e80f27bc1c1d5fe1e08334e4ee09d6","6b68c15cd77bcb56d9271b2154a02c54e7869e6d80889bcb07448b7aabf7cf04"]:
		revisions[signature]=before_court
	var before_grate={"chapter":index,"fields":hallow_before_sickroom_grate(level)}
	for signature in ["5bee2da715c89afc2276b26343c13a14cfe6d224dbc1f7abd412f31b06a7115e","fca8c16f2a86ba7c4fb1c204eeeb2dbbeea10d0dd92761c94895294fb87fde12"]:
		revisions[signature]=before_grate
		for previous in PRIOR_BATTLE_LAYOUTS.get(signature,[]):revisions[previous]=before_grate

static func hallow_before_infirmary_court(level: Dictionary) -> Dictionary:
	var enemies=level.enemies.filter(func(entry):return entry.get("name","")!="Infirmary watch")
	return {"map":level.map.slice(0,19).map(func(row):return row.left(26)),"enemies":enemies,"enemy_count":enemies.size(),
		"site_scenes":level.site_scenes.filter(func(site):return site.id!="infirmary_patients"),
		"landmarks":level.landmarks.filter(func(item):return item.position[0]<26),
		"tactical_brief":level.tactical_brief.trim_suffix(" With Civilian escorts on, guide the infirmary patients to the garden door.")}

static func hallow_before_sickroom_grate(level: Dictionary) -> Dictionary:
	var earlier=hallow_before_infirmary_court(level)
	var map=earlier.map
	map[13]="ff..ppppp.f..p...fff.pp##p"
	var reserves=level.hard_enemies.duplicate(true)
	for reserve in reserves:
		if reserve.get("arrival_site","")!="gallery_wicket":continue
		reserve.erase("arrival_site")
		reserve.erase("arrival_on_schedule")
	var brief: String=earlier.tactical_brief.replace(" Esme’s message from Greywood lets two fighters start at the Sickroom grate.","")
	return earlier.merged({"map":map,"hard_enemies":reserves,"forward_approach":{},"hard_brief":"","tactical_brief":brief},true)

func from_previous_chronicle(data,previous: Dictionary) -> bool:
	if previous.is_empty() or not has_save_header(data):return false
	var signature=data.get("campaign_id")
	return signature==previous.signature or signature in previous.get("revisions",[])

func migrate_chronicle_save(data):
	var previous=content.get("previous_chronicle",{})
	var previous_ids=content.get("prior_charter_signatures",[])
	var from_expansion=from_previous_chronicle(data,previous)
	if not from_expansion and has_save_header(data) and data.get("campaign_id") in previous_ids:
		var updated=data.duplicate(true)
		updated.campaign_id=content.authoring_signature
		if updated.get("rewind") is Dictionary and updated.rewind.get("opening") is Dictionary:
			if updated.rewind.opening.get("campaign_id")==data.campaign_id:updated.rewind.opening.campaign_id=content.authoring_signature
		if updated.get("trials") is Dictionary and updated.trials.get("checkpoint") is Dictionary:
			var checkpoint=updated.trials.checkpoint
			if checkpoint.get("campaign_id") in previous_ids:checkpoint.campaign_id=content.authoring_signature
		return updated
	if not from_expansion:return data
	if int(data.chapter)>=int(previous.chapter_count):return {}
	var upgraded=data.duplicate(true)
	add_chronicle_recruits(upgraded,int(previous.chapter_count))
	var recall=upgraded.get("rewind")
	if recall is Dictionary:
		var opening=recall.get("opening")
		if from_previous_chronicle(opening,previous) and int(opening.chapter)<int(previous.chapter_count):
			add_chronicle_recruits(opening,int(previous.chapter_count))
	if upgraded.get("trials") is Dictionary:
		var rally=upgraded.trials.get("checkpoint")
		if from_previous_chronicle(rally,previous) and int(rally.chapter)<int(previous.chapter_count):
			add_chronicle_recruits(rally,int(previous.chapter_count))
	return upgraded

func add_chronicle_recruits(saved: Dictionary,first_new_chapter: int):
	saved.campaign_id=content.authoring_signature
	var present={}
	for recruit in saved.roster:
		if recruit is Dictionary:present[recruit.get("id")]=recruit
	for template in content.roster:
		if int(template.join)<first_new_chapter:continue
		if present.has(template.id):
			var existing=present[template.id]
			# Unavailable recruits use the chapter count as their arrival index.
			if existing.get("join")==first_new_chapter and int(template.join)==content.chapters.size():
				existing.join=template.join
			continue
		var recruit=template.duplicate(true)
		initialize_recruit(recruit)
		saved.roster.append(recruit)

func valid_current_save(data) -> bool:
	if not has_save_header(data):return false
	if not trials.integer(data.get("camp_experience",0),0,MAX_CAMP_EXPERIENCE):return false
	if not Sparring.valid(self,data.get("sparring_receipts",{}),int(data.chapter)):return false
	if not Fatigue.valid_draughts(self,data.get("rest_draughts_used",[]),int(data.chapter)):return false
	var saved_run=data.get("run_id","")
	if not saved_run is String:return false
	if not saved_run.is_empty() and (saved_run.length()!=24 or not saved_run.is_valid_hex_number()):return false
	if data.get("campaign_id","")!=content.get("authoring_signature",""):return false
	for flag in ["permadeath","death_door","action_saves"]:
		if not data.get(flag,false) is bool:return false
		if int(data.version)>=5 and not data.has(flag):return false
	if int(data.version)>=4 and not data.has("permadeath"):return false
	if int(data.version)>=6 and not data.has("trials"):return false
	if not trials.valid(self,data.get("trials",{})) or not Supply.valid_stock(self,data.get("convoy",{})):return false
	if not trials.integer(data.get("save_sequence",0),0,9007199254740990):return false
	if int(data.chapter)>=content.chapters.size():return false
	if data.has("raid_head_start") and (data.stage!="battle" or not trials.integer(data.raid_head_start,1,10*trials.RETRY_PARAMETERS.raid_phases.maximum)):return false
	if data.has("standard_hold_turn"):
		var hold_turn=int(data.turn)-(1 if data.phase=="player" else 0)
		if data.stage!="battle" or not standard_hold_required(content.chapters[int(data.chapter)]) or hold_turn<1:
			return false
		if not trials.integer(data.standard_hold_turn,hold_turn,hold_turn):return false
	if data.has("standard_defense_count"):
		var required=standard_defense_length(content.chapters[int(data.chapter)])
		if required<=1 or not data.has("standard_hold_turn"):return false
		var maximum=mini(required if data.phase=="player" else required-1,int(data.turn)-1)
		if not trials.integer(data.standard_defense_count,1,maximum):return false
	if not supports.valid_state(data.get("supports",{})) or not supports.valid_state(data.get("battle_supports",{})):return false
	if data.roster.size()<content.roster.size() or data.roster.size()>recruit_templates.size():return false
	if not data.get("story_seen",[]) is Array:return false
	if data.units.size()>64 or data.get("story_seen",[]).size()>story_limit:return false
	for flag in data.get("story_seen",[]):
		if not flag is String or flag.length()>64:return false
	if not ReserveOrders.valid_history(content.chapters,int(data.chapter),data.get("story_seen",[])):return false
	if not Forks.valid_history(content.chapters,int(data.chapter),data.get("story_seen",[])):return false
	if not Outcomes.valid_commander_history(content.chapters,data.get("story_seen",[])):return false
	if not Withdrawal.valid_history(self,data):return false
	if not Fog.valid_signal_history(self,data.get("story_seen",[])):return false
	if not Readings.valid_orders(content.chapters,data.get("story_seen",[])):return false
	if not Civilians.valid_refuges(content.chapters,int(data.chapter),data.get("story_seen",[])):return false
	if not Civilians.valid_detentions(content.chapters,int(data.chapter),data.stage,data.get("story_seen",[])):return false
	if not Winch.valid_history(content.chapters,data.get("story_seen",[])):return false
	if not Armory.valid_history(self,data.get("story_seen",[])):return false
	if not Winch.valid_ink_deadlines(data,content.chapters[int(data.chapter)]):return false
	if not Fog.valid_bank_light_deadlines(self,data,content.chapters[int(data.chapter)]):return false
	if not Treasure.valid_rewards(self,data):return false
	if not Civilians.valid(self,data) or not Barriers.valid_damage(self,data) or not Bells.valid(self,data):return false
	if not Civilians.valid_ferry_history(content.chapters,int(data.chapter),data.stage,data.get("story_seen",[]),data.get("civilian_tiles",{})):return false
	var ids={}
	var company_captains={}
	var spent_seals=0
	for unit in data.roster:
		if not valid_unit(unit,false) or ids.has(unit.id):return false
		if unit.has("battalion"):
			if company_captains.has(unit.battalion):return false
			company_captains[unit.battalion]=unit.id
		var original=recruit_templates.get(unit.id,{})
		if original.is_empty():return false
		if not matches_appearance(unit,original):return false
		if not unit.get("bio") is String or unit.bio.length()>2000:return false
		if not (unit.get("join") is int or unit.get("join") is float) or unit.join!=original.join:return false
		if unit.get("fallen",false):
			if unit.hp!=0 or unit.id=="lyra":return false
		if unit.get("used_training_seal",false):spent_seals+=1
		ids[unit.id]=unit
	if spent_seals>training_seals_issued(int(data.chapter)):return false
	if content.roster.any(func(unit):return not ids.has(unit.id)):return false
	if int(data.version)>=6:
		var volunteers=data.trials.get("volunteers",[])
		for legacy in content.legacy_recruits:
			if ids.has(legacy.unit.id)!=(legacy.unit.id in volunteers):return false
	var deployment_ids={}
	for id in data.deployed:
		if not id is String or not ids.has(id) or deployment_ids.has(id):return false
		if ids[id].get("fallen",false):return false
		deployment_ids[id]=true
	var deployment_level=content.chapters[int(data.chapter)]
	var forward=data.get("forward_deployment",false)
	var approach_token=data.get("forward_approach_token","")
	if not forward is bool or not approach_token is String:return false
	if not forward and not approach_token.is_empty():return false
	if forward and forward_approach(deployment_level,data.get("story_seen",[]),approach_token).is_empty():return false
	var capacity=int(deployment_level.deployment)
	# Earlier authored saves could select up to six allies on smaller maps.
	if content.has("authoring_signature"):capacity=maxi(capacity,LEGACY_DEPLOYMENTS)
	if data.deployed.size()>capacity:return false
	var placement=data.get("formation_order",[])
	if not placement is Array or placement.size()>MAX_DEPLOYMENTS:return false
	# A large formation can remain in the save after advancing to a smaller front.
	if placement.size()>LEGACY_DEPLOYMENTS and not content.chapters.any(func(level):return int(level.deployment)>=placement.size()):return false
	var placement_ids={}
	for id in placement:
		if not id is String:return false
		if id.is_empty():continue
		if not ids.has(id) or placement_ids.has(id):return false
		placement_ids[id]=true
	var combat_ids={}
	var bounds=content.chapters[int(data.chapter)].map
	var scouting_level: Dictionary=content.chapters[int(data.chapter)]
	if not Fog.valid_fog_points(data.get("staff_lights",[]),data.stage,scouting_level):return false
	if not Fog.valid_fog_points(data.get("enemy_contacts",[]),data.stage,scouting_level):return false
	if not Decoy.valid(self,data,bounds):return false
	if not Briar.valid(self,data,scouting_level):return false
	if not Fog.valid_reports(self,data,scouting_level) or not Fog.valid_ground(data,scouting_level):return false
	var old_authored_camp=data.stage=="camp" and content.has("authoring_signature")
	for unit in data.units:
		if not valid_unit(unit,true) or combat_ids.has(unit.id) or not Evac.valid(self,data,unit) or not Parley.valid(self,unit,content.chapters[int(data.chapter)]):return false
		combat_ids[unit.id]=true
		if Paper.is_runner(unit):
			if ids.has(unit.id) or not Paper.valid(data,deployment_level,unit):return false
		elif unit.team==Watch.TEAM:
			if not Watch.valid(self,data,deployment_level,unit):return false
		elif unit.team=="player":
			if not ids.has(unit.id):return false
			if data.stage=="battle" and unit.get("used_training_seal",false)!=ids[unit.id].get("used_training_seal",false):return false
			if data.stage=="battle" and ids[unit.id].get("battalion","")!=unit.get("battalion",""):return false
			if data.stage=="battle" and (unit.job!=ids[unit.id].job or unit.get("class_transfer",{})!=ids[unit.id].get("class_transfer",{})):return false
			if data.stage=="battle" and unit.get("secondary_weapon","")!=ids[unit.id].get("secondary_weapon",""):return false
			if data.stage=="battle" and unit.get("inheritance",{})!=ids[unit.id].get("inheritance",{}):return false
			if not matches_appearance(unit,ids[unit.id]):return false
			if ids[unit.id].get("fallen",false) and unit.hp>0:return false
		if unit.x<0 or unit.y<0:return false
		if not old_authored_camp and (unit.x>=bounds[0].length() or unit.y>=bounds.size()):return false
	if not FieldGuard.valid_links(self,data) or not valid_commander_formation(data,content.chapters[int(data.chapter)]):return false
	if data.phase==Watch.TEAM and not data.units.any(func(unit):return unit.team==Watch.TEAM):return false
	if not Courier.valid(self,data) or not valid_enemy_waves(data,combat_ids) or not Surrender.valid(self,data,combat_ids):return false
	if not Raids.valid(self,data) or not SupplyPosts.valid(self,data) or not Evac.valid_history(self,data):return false
	for unit in data.units:
		if not unit.get("carried_by","").is_empty():
			if not combat_ids.has(unit.carried_by):return false
			var carriers=data.units.filter(func(other):return other.id==unit.carried_by)
			var carrier=carriers[0]
			if Paper.is_runner(carrier) or carrier.hp<=0 or carrier.team!=unit.team or not carrier.get("carried_by","").is_empty() or carrier.id==unit.id:return false
			if carrier.team!="player" and not Pair.valid_enemy_link(deployment_level,carrier,unit):return false
			if carrier.x!=unit.x or carrier.y!=unit.y or carrier.get("escaped_via","")!=unit.get("escaped_via",""):return false
			if data.units.filter(func(other):return other.get("carried_by","")==carrier.id).size()!=1:return false
	return Press.valid(self,data) and rewind.valid(self,data)

func valid_commander_formation(data: Dictionary,level: Dictionary) -> bool:
	if data.stage!="battle":return true
	if commander_count(level)==1:return not data.units.any(func(unit):return unit.has("co_commander"))
	var expected={}
	for index in level.enemies.size():
		if index==0 or level.enemies[index].get("co_commander",false):expected["enemy_%d"%index]=level.enemies[index]
	if Withdrawal.token(int(data.chapter)) in data.get("story_seen",[]):expected.erase(Withdrawal.ID)
	for unit in data.units:
		var entry=expected.get(unit.id,{})
		var commander=not entry.is_empty()
		if unit.get("boss",false)!=commander:return false
		if not commander:continue
		var primary=unit.id=="enemy_0"
		if unit.team!="enemy" or unit.get("co_commander",false)!=not primary:return false
		if unit.job!=entry.job or unit.name!=(level.boss if primary else entry.name):return false
		expected.erase(unit.id)
	return expected.is_empty()

func valid_enemy_waves(data: Dictionary,combat_ids: Dictionary) -> bool:
	var waves=data.get("enemy_waves",[])
	if not waves is Array:return false
	if waves.is_empty():return true
	if data.stage!="battle":return false
	var stopped=Forks.intercepted(content.chapters,int(data.chapter),data.get("story_seen",[]))
	var level=content.chapters[int(data.chapter)]
	var formation=level.enemies+level.get("hard_enemies",[])
	if waves.size()>formation.size():return false
	var seen=combat_ids.duplicate()
	for wave in waves:
		if not wave is Dictionary or not valid_unit(wave.get("unit"),true):return false
		var unit=wave.unit
		if not Parley.valid(self,unit,level):return false
		if unit.team!="enemy" or not unit.id.begins_with("enemy_") or seen.has(unit.id) or unit.hp<=0 or unit.has("arrival_pause"):return false
		var index=unit.id.trim_prefix("enemy_")
		if not index.is_valid_int() or int(index)<1 or int(index)>=formation.size():return false
		if unit.id!="enemy_"+str(int(index)):return false
		var authored=formation[int(index)]
		# Earlier deployments retain their reserve IDs when a new regular enemy precedes them.
		if unit.id in PRIOR_HARD_RESERVE_IDS.get(level.place,{}).get(unit.name,[]):
			var original=level.get("hard_enemies",[]).filter(func(entry):return entry.get("name","")==unit.name)
			if original.size()!=1:return false
			authored=original[0]
		if not stopped.is_empty() and authored.get("name","")==stopped:return false
		var schedule=reinforcement_schedule(authored,level)
		if schedule.is_empty() or unit.job!=authored.job or unit.get("boss",false):return false
		if wave.get("phase")!=schedule.phase:return false
		if wave.get("arrival_site","")!=schedule.get("arrival_site",""):return false
		var deadline=wave.get("arrival_on_schedule",false)
		if not deadline is bool or deadline!=schedule.get("arrival_on_schedule",false):return false
		var reactive=wave.get("arrive_on_defense",false)
		if not reactive is bool or reactive!=schedule.get("arrive_on_defense",false):return false
		var anchor=pos(unit)
		if anchor!=Winch.point(authored.position) or wave.get("turn")!=schedule.turn:
			var alternate=ReserveOrders.alternate_arrival(level,authored.get("name",""),data.get("story_seen",[]))
			if alternate.is_empty() or anchor!=Winch.point(alternate.position) or wave.get("turn")!=alternate.get("turn",schedule.turn):return false
		seen[unit.id]=true
	return true

func matches_appearance(unit: Dictionary,original: Dictionary) -> bool:
	return unit.get("art_id","")==original.get("art_id","") and unit.get("art_job","")==original.get("art_job","") and unit.get("appearance_id","")==original.get("appearance_id","")

static func valid_patrol(route) -> bool:
	if not route is Array or route.size()<2 or route.size()>MAX_PATROL_STOPS:return false
	var stops={}
	for point in route:
		if not point is Array or point.size()!=2:return false
		for coordinate in point:
			if not (coordinate is float or coordinate is int) or not is_finite(float(coordinate)) or coordinate<0 or coordinate>99 or coordinate!=int(coordinate):return false
		var tile=Winch.point(point)
		if stops.has(tile):return false
		stops[tile]=true
	return true

func valid_unit(unit,in_battle: bool) -> bool:
	if not unit is Dictionary:return false
	if unit.has("portrait_guest") and (not in_battle or unit.get("team")!="enemy" or not unit.portrait_guest is String or not content.get("guest_speakers",{}).has(unit.portrait_guest)):
		return false
	if unit.has(Commanders.APPEARANCE):
		var preset=unit[Commanders.APPEARANCE]
		if not in_battle or unit.get("team")!="enemy" or not preset is String or Commanders.appearance_for(preset,unit.get("job","")).is_empty():return false
	if unit.has("patrol_route") or unit.has("patrol_next"):
		if not in_battle or unit.get("team")!="enemy" or unit.get("boss",false):return false
		if not valid_patrol(unit.get("patrol_route")) or not trials.integer(unit.get("patrol_next"),0,unit.patrol_route.size()-1):return false
	if unit.has("co_commander"):
		if not in_battle or unit.get("team")!="enemy" or not unit.co_commander is bool or not unit.co_commander or not unit.get("boss",false):return false
	if not Rallies.valid(unit,in_battle) or not FieldGuard.valid_order(unit,in_battle):return false
	if not Riding.valid(unit,in_battle):return false
	if unit.has("arrival_pause") and (not in_battle or unit.get("team")!="enemy" or not unit.arrival_pause is bool or not unit.arrival_pause or not unit.get("acted",false) or unit.get("boss",false)):return false
	if not in_battle and (unit.has("press_role") or unit.has("parley_id") or unit.has("escaped_via")):return false
	if unit.has("sang_round") and (not in_battle or unit.get("team")!="player" or unit.get("job")!="Warden" or not unit.sang_round is bool or not unit.sang_round):return false
	if unit.has("second_wind_from"):
		var point=unit.second_wind_from
		if not in_battle or unit.get("team")!="player" or not Skills.eligible(unit,"second_wind"):return false
		if not point is Array or point.size()!=2 or not point.all(func(coordinate):return trials.integer(coordinate,0,100)):return false
	if unit.has("assisted_strike") and (not in_battle or not unit.assisted_strike is bool or not unit.assisted_strike):return false
	if unit.has("last_ward_spent") and (not in_battle or not Skills.eligible(unit,"last_ward") or not unit.last_ward_spent is bool or not unit.last_ward_spent):return false
	if unit.has("warded") and (not in_battle or not unit.warded is bool or not unit.warded or unit.get("team")!="player"):return false
	if unit.has(GearDrops.TAKEN) and (not in_battle or unit.get("team")!="enemy" or not unit[GearDrops.TAKEN] is bool or not unit[GearDrops.TAKEN]):return false
	if unit.has("guard_marks") and (not in_battle or unit.get("team") not in ["player","enemy"] or not unit.get("paired",false) or not trials.integer(unit.guard_marks,1,Pair.GUARD_MARKS)):return false
	if unit.has("fatigue") and (unit.get("team","player")!="player" or unit.get("id")=="lyra" or not trials.integer(unit.fatigue,0,999)):return false
	if not Conditions.valid(unit,in_battle,STAT_CAPS.max_hp) or not DeathDoor.valid(unit,rescue_window) or (not in_battle and unit.has("paired")):return false
	for key in ["id","name","job","weapon","color"]:
		if not unit.get(key) is String:return false
	if unit.name.length()>80 or not Color.html_is_valid(unit.color):return false
	if not content.classes.has(unit.job):return false
	if unit.has("promotion"):
		if not unit.promotion is String:return false
		if not unit.promotion.is_empty() and not promotions.any(func(path):return path.id==unit.promotion and path.base==unit.job):return false
	if unit.has("secondary_weapon"):
		var secondary=unit.secondary_weapon
		if unit.get("team","player")!="player" or not secondary is String or secondary.is_empty():return false
		if PROMOTION_WEAPONS.get(unit.get("promotion",""))!=secondary:return false
	if not can_wield(unit,unit.weapon) or not Supply.valid_pack(self,unit) or not Wear.valid(self,unit) or not Workshop.valid(self,unit):return false
	if unit.has("item") and (not unit.item is String or not equipment.any(func(item):return item.id==unit.item and item.kind==unit.weapon)):return false
	if unit.has("used_training_seal"):
		if unit.get("team","player")!="player" or not unit.used_training_seal is bool or not unit.used_training_seal or unit.get("promotion","").is_empty():return false
	for key in ["hp","max_hp","pow","defense","speed","move","reach","level","xp"]:
		if not (unit.get(key) is float or unit.get(key) is int):return false
		if not is_finite(float(unit[key])) or unit[key]<0 or unit[key]!=int(unit[key]):return false
	if unit.max_hp<=0 or unit.max_hp>STAT_CAPS.max_hp or unit.hp>unit.max_hp or unit.move<1 or unit.move>STAT_CAPS.move or unit.reach<1 or unit.reach>10:return false
	if not Retraining.valid(self,unit) or not Families.valid(self,unit) or not Flight.valid(unit,in_battle) or not Skills.valid(self,unit) or not Battalions.valid(unit,in_battle) or not Lessons.valid(unit,in_battle):return false
	if unit.level<1 or unit.level>MAX_LEVEL or unit.xp>=100 or unit.pow>STAT_CAPS.pow or unit.defense>STAT_CAPS.defense or unit.speed>STAT_CAPS.speed:return false
	if unit.has("resistance") and (not (unit.resistance is int or unit.resistance is float) or not is_finite(float(unit.resistance)) or unit.resistance<0 or unit.resistance>STAT_CAPS.resistance or unit.resistance!=int(unit.resistance)):return false
	if unit.has("fallen") and not unit.fallen is bool:return false
	var loss_chapter=unit.get("fallen_chapter",-1)
	if not (loss_chapter is int or loss_chapter is float) or not is_finite(float(loss_chapter)) or loss_chapter!=int(loss_chapter) or loss_chapter< -1 or loss_chapter>=content.chapters.size():return false
	if unit.get("fallen",false)!=(loss_chapter>=0):return false
	if unit.has("reserve_health") and (not in_battle or unit.get("team")!="enemy" or not unit.get("boss",false) or not trials.integer(unit.reserve_health,1,STAT_CAPS.max_hp)):
		return false
	if in_battle:
		if unit.get("team") not in ["player","enemy",Watch.TEAM] or not unit.get("acted") is bool:return false
		for key in ["x","y"]:
			if not (unit.get(key) is float or unit.get(key) is int) or not is_finite(float(unit[key])) or unit[key]!=int(unit[key]):return false
		for key in ["moved","alerted","boss","raider","recovering"]:
			if unit.has(key) and not unit[key] is bool:return false
		if unit.has("potions") and (not (unit.potions is int or unit.potions is float) or unit.potions<0 or unit.potions>2):return false
		for key in ["held_tonics","reset_supplies_spent"]:
			if unit.has(key) and not trials.integer(unit[key],0,2):return false
		if unit.has("lantern_raised") and (unit.team!="player" or not unit.lantern_raised is bool):return false
		for key in ["ride_cost","canto_steps"]:
			if unit.has(key) and (unit.team!="player" or unit.job!="Rider" or not trials.integer(unit[key],1 if key=="canto_steps" else 0,int(unit.move)+(Battalions.MOVE_BONUS if unit.get("guided",false) else 0))):return false
		if unit.has("canto_steps") and (not unit.acted or unit.hp<=0):return false
		if unit.has("resolve_until") and not trials.integer(unit.resolve_until,0,9007199254740990):return false
		if unit.has("carried_by") and unit.hp==0 and not DeathDoor.downed(unit):return false
		if unit.has("ai") and unit.ai not in ENEMY_STRATEGIES:return false
		if unit.has("move_origin"):
			if not unit.move_origin is Array or unit.move_origin.size()!=2:return false
			for coordinate in unit.move_origin:
				if not (coordinate is int or coordinate is float) or not is_finite(float(coordinate)) or coordinate<0 or coordinate>100:return false
		if unit.has("charge_run") and (not unit.charge_run is bool or not unit.charge_run or unit.job!="Rider" or not unit.get("moved",false)):return false
	return true

func load_game(path: String) -> String:
	return restore_save(read_saved_data(path))

func restore_save(data) -> String:
	var previous=content.get("previous_chronicle",{})
	var continue_chronicle=from_previous_chronicle(data,previous) \
		and data.completed and data.stage=="ending" and int(data.chapter)==int(previous.chapter_count)-1
	data=migrate_chronicle_save(data)
	var previous_chapters=content.chapters
	content.chapters=chapters_for_save(data)
	if not valid_current_save(data):
		content.chapters=previous_chapters
		return ""
	data=data.duplicate(true)
	if data.has("trials") and not data.trials.get("flags",{}).has("skill_assignment"):
		Skills.restore_starting_skills(self,data)
		if has_save_header(data.trials.get("checkpoint")):Skills.restore_starting_skills(self,data.trials.checkpoint)
	rewind.from_data(data.get("rewind",{}))
	last_ally_arrivals.clear()
	last_ink_seals.clear()
	last_venom.clear()
	last_renewals.clear()
	ink_deadlines=data.get("ink_deadlines",{})
	bank_light_deadlines=data.get("bank_light_deadlines",{})
	faded_ink_roads.clear()
	bell_uses=data.get("bell_uses",{})
	wall_damage=data.get("wall_damage",{})
	surrenders=data.get("surrenders",{})
	convoy=data.get("convoy",{})
	run_id=data.get("run_id","")
	camp_experience=int(data.get("camp_experience",0))
	sparring_receipts=data.get("sparring_receipts",{})
	rest_draughts_used=data.get("rest_draughts_used",[]).map(func(section):return int(section))
	permadeath=data.get("permadeath",false)
	death_door=data.get("death_door",false);action_saves=data.get("action_saves",false)
	trials.from_data(data.get("trials",{}))
	story_seen=data.get("story_seen",[])
	supports.state=data.get("supports",{})
	battle_supports=data.get("battle_supports",{}).duplicate(true)
	chapter=int(data.chapter);turn=int(data.turn);phase=data.phase;roster=data.roster;units=data.units;deployed=data.deployed;completed=data.completed;rng.state=int(data.rng)
	for id in surrenders:
		if surrenders[id].terms==Surrender.PASS:Surrender.record_named_pass(self,id)
	formation_order=data.get("formation_order",[])
	forward_deployment=data.get("forward_deployment",false)
	forward_approach_token=data.get("forward_approach_token","")
	civilian_tiles=data.get("civilian_tiles",{})
	dispatch=data.get("dispatch",{})
	enemy_waves=data.get("enemy_waves",[])
	staff_lights.assign(data.get("staff_lights",[]).map(func(tile):return Vector2i(int(tile[0]),int(tile[1]))))
	enemy_contacts.assign(data.get("enemy_contacts",[]).map(Winch.point))
	field_decoy=Winch.point(data.field_decoy) if data.has("field_decoy") else Decoy.EMPTY
	field_briar=Winch.point(data.field_briar) if data.has("field_briar") else Briar.EMPTY
	scouting_reports.clear()
	Fog.restore_ground(self,data.get("scouted_ground",[]))
	var reports: Dictionary=data.get("scouting_reports",{})
	for id in reports:
		var report=reports[id]
		scouting_reports[id]=[int(report[0]),int(report[1]),int(report[2])]+report.slice(3)
	standard_hold_turn=int(data.get("standard_hold_turn",0))
	standard_defense_count=int(data.get("standard_defense_count",0))
	raid_head_start=int(data.get("raid_head_start",0))
	# Older authored camps let the player select six allies on smaller maps.
	if deployed.size()>int(info().deployment):
		deployed=deployment_slots(false).filter(func(id):return not id.is_empty())
	if data.stage=="camp" and content.has("authoring_signature"):
		var size=board_size()
		# Older chapter transitions could save combat positions from the previous board.
		if units.any(func(unit):return unit.x>=size.x or unit.y>=size.y):units.clear()
	for unit in roster:
		normalize_equipment(unit);unit.resistance=resistance_for(unit)
		unit.fallen=unit.get("fallen",false);unit.fallen_chapter=int(unit.get("fallen_chapter",-1))
	for unit in units:
		normalize_equipment(unit);unit.resistance=resistance_for(unit)
		unit.moved=unit.get("moved",false)
		if unit.team=="player":unit.potions=int(unit.get("potions",2))
		if unit.team=="enemy":unit.ai=unit.get("ai","guard" if unit.get("boss",false) else "pursue")
	evacuated=units.filter(func(unit):return unit.has("escaped_via"))
	if not evacuated.is_empty():units=units.filter(func(unit):return not unit.has("escaped_via"))
	if continue_chronicle:
		evacuated.clear();completed=false
		units.clear();enemy_waves.clear();dispatch={};clear_standard_defense();phase="player";turn=1
		advance_chapter()
		return "camp"
	# Old layouts cannot safely resume units on redesigned walls or water.
	if data.stage=="battle" and not matches_layout_signature(data.get("layout_signature","")):
		units.clear();evacuated.clear();enemy_waves.clear();staff_lights.clear();enemy_contacts.clear();field_decoy=Decoy.EMPTY;scouting_reports.clear();scouted_ground.clear();dispatch={};clear_standard_defense();phase="player";return "camp"
	if data.stage=="battle":
		Riding.refresh_field(self)
		if not rewind.opening.is_empty():rewind.opening.layout_signature=layout_signature()
	return data.stage

func progress_snapshot() -> Dictionary:
	var snapshot={}
	for unit in living("player"):
		snapshot[unit.id]={}
		if Workshop.tracks_practice(self,unit.weapon):snapshot[unit.id].weapon_rank=Workshop.rank(unit)
		for key in ["level","xp","pow","defense","resistance","speed"]:snapshot[unit.id][key]=int(unit[key])
		snapshot[unit.id].max_hp=Conditions.natural_max_hp(unit)
		if unit.has("unwithered_hp"):snapshot[unit.id].battle_max_hp=int(unit.max_hp)
	return snapshot

func progress_since(snapshot: Dictionary) -> Array:
	var changes=[]
	for unit in living("player"):
		if not snapshot.has(unit.id):continue
		var before=snapshot[unit.id]
		var gain=(int(unit.level)-before.level)*100+int(unit.xp)-before.xp
		if gain<=0:continue
		var record={"unit":unit,"xp_gain":gain,"before":before,"gains":{}}
		for key in ["pow","defense","resistance","speed"]:record.gains[key]=int(unit[key])-before[key]
		record.gains.max_hp=Conditions.natural_max_hp(unit)-before.max_hp
		changes.append(record)
	return changes

func export_code(stage: String) -> String:
	return "POEM1:"+Marshalls.utf8_to_base64(JSON.stringify(save_data(stage)))

func export_saved_code(path: String) -> String:
	var data=read_saved_data(path)
	return "POEM1:"+Marshalls.utf8_to_base64(JSON.stringify(data)) if not data.is_empty() else ""

func decode_save_code(code: String) -> Dictionary:
	code=code.strip_edges().replace("\n","").replace("\r","").replace(" ","").replace("\t","")
	if code.length()>MAX_SAVE_CODE_LENGTH:return {}
	var prefix=code.get_slice(":",0)
	if prefix not in ["POEM1","ASHEN1"]:return {}
	var encoded=code.substr(prefix.length()+1)
	if encoded.is_empty() or encoded.length()%4!=0:return {}
	if "=" in encoded.trim_suffix("=").trim_suffix("="):return {}
	for character in encoded:
		if character not in "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/=":return {}
	var parser=JSON.new()
	if parser.parse(Marshalls.base64_to_utf8(encoded))!=OK or not parser.data is Dictionary:return {}
	return parser.data

func import_code(code: String) -> String:
	return restore_save(decode_save_code(code))

# A promoted title is separate from the base job, which drives equipment and art.
func promotion_for(unit: Dictionary) -> Dictionary:
	for path in promotions:
		if path.id==unit.get("promotion","") and path.base==unit.job:return path
	return {}

func class_name_for(unit: Dictionary) -> String:
	if Press.part(unit):return "Press armor"
	var base=promotion_for(unit).get("name",unit.job)
	return base+" · on foot" if unit.get("dismounted",false) else base

func promotion_bonus(unit: Dictionary,key: String) -> int:
	return int(promotion_for(unit).get("bonuses",{}).get(key,0))

func healing_power(unit: Dictionary) -> int:
	var training=int(Workshop.rank(unit)/2) if trials.flags.proficiency and unit.get("team","player")=="player" else 0
	return int(item_for(unit).heal)+promotion_bonus(unit,"heal")+training+(3 if Skills.known(self,unit,"field_dressing") else 0)

func promotion_options(unit: Dictionary) -> Array:
	return promotions.filter(func(path):return path.base==unit.job)

func victory_experience() -> int:
	if not trials.flags.camp_experience or chapter+1>=content.chapters.size() or result()!="victory":return 0
	return mini(int(info().get("camp_experience_award",CAMP_EXPERIENCE_AWARD)),MAX_CAMP_EXPERIENCE-camp_experience)

func camp_training_ready(unit: Dictionary) -> bool:
	return trials.flags.camp_experience and not completed and units.is_empty() and trials.joined(self,unit) and not unit.get("fallen",false) and unit.hp>0

func camp_training_amount(unit: Dictionary) -> int:
	if not camp_training_ready(unit) or unit.level>=MAX_LEVEL:return 0
	return mini(camp_experience,100-int(unit.xp))

func spend_camp_experience(recruit_id: String) -> int:
	for unit in roster:
		if unit.id!=recruit_id:continue
		var amount=camp_training_amount(unit)
		if amount>0:
			award_xp(unit,amount)
			camp_experience-=amount
		return amount
	return 0

func camp_drill_gain(unit: Dictionary,stat: String) -> int:
	if not Growth.STATS.has(stat):return 0
	var current=int(unit.get(stat,resistance_for(unit) if stat=="resistance" else 0))
	return clampi(STAT_CAPS[stat]-current,0,2 if stat=="max_hp" else 1)

func spend_camp_drill(recruit_id: String,stat: String) -> int:
	if not trials.flags.camp_drills or camp_experience<CAMP_DRILL_COST:return 0
	var index=roster.find_custom(func(unit):return unit.id==recruit_id)
	if index<0:return 0
	var unit=roster[index]
	if not camp_training_ready(unit):return 0
	var gain=camp_drill_gain(unit,stat)
	if gain==0:return 0
	var trained=raise_stat(unit,stat,gain)
	if trained==0:return 0
	if stat=="max_hp":unit.hp=mini(unit.max_hp,unit.hp+trained)
	camp_experience-=CAMP_DRILL_COST
	return trained

func training_seals_issued(through_chapter: int) -> int:
	var supply=0
	for index in range(through_chapter+1):
		supply+=int(content.chapters[index].get("training_seals",1 if trials.section_starts.has(index) else 0))
	return supply

func training_seals_remaining() -> int:
	var spent=roster.filter(func(unit):return unit.get("used_training_seal",false)).size()
	return maxi(0,training_seals_issued(chapter)-spent)

func can_promote(unit: Dictionary,id: String) -> bool:
	if not roster.has(unit) or not trials.joined(self,unit) or completed or unit.get("fallen",false) or not unit.get("promotion","").is_empty():return false
	if trials.flags.limited_promotions and training_seals_remaining()==0:return false
	return promotion_options(unit).any(func(path):return path.id==id and unit.level>=path.min_level)

func promote(unit: Dictionary,id: String) -> bool:
	if not can_promote(unit,id):return false
	var gains=promotion_gains(unit,id)
	unit.promotion=id
	if can_train_secondary(unit):train_secondary(unit)
	if trials.flags.limited_promotions:unit.used_training_seal=true
	for key in STAT_CAPS:raise_stat(unit,key,int(gains.get(key,0)))
	unit.hp=mini(unit.max_hp,unit.hp+int(gains.get("max_hp",0)))
	return true

func can_train_secondary(unit: Dictionary) -> bool:
	return trials.flags.promotion_weapons and not completed and unit in available() and not unit.has("secondary_weapon") and PROMOTION_WEAPONS.has(unit.get("promotion",""))

func train_secondary(unit: Dictionary) -> bool:
	if not can_train_secondary(unit):return false
	unit.secondary_weapon=PROMOTION_WEAPONS[unit.promotion]
	return true

func resistance_for(unit: Dictionary) -> int:
	return int(unit.get("resistance",int(content.classes[unit.job].resistance)+int((unit.level-1)/2)+promotion_bonus(unit,"resistance")))

func effectiveness(attacker: Dictionary,defender: Dictionary) -> int:
	if attacker.weapon=="bow" and defender.get("airborne",false):return 3
	var tags=content.classes[defender.job].get("tags",[])
	for tag in item_for(attacker).get("effective_against",[]):
		if tag=="mounted" and defender.get("dismounted",false):continue
		if tag in tags:return 3
	return 1

func promotion_gains(unit: Dictionary,id: String) -> Dictionary:
	var matching=promotions.filter(func(path):return path.id==id and path.base==unit.job)
	if matching.is_empty():return {}
	var gains=matching[0].bonuses.duplicate(true)
	for key in gains:
		if STAT_CAPS.has(key):gains[key]=mini(int(gains[key]),STAT_CAPS[key]-int(unit.get(key,resistance_for(unit) if key=="resistance" else 0)))
	return gains
