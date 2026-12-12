extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Settings=preload("res://scripts/campaign_settings.gd")
const Comparison=preload("res://scripts/equipment_comparison.gd")

func _initialize():call_deferred("run")

func recruit(game,id: String) -> Dictionary:
	return game.roster.filter(func(unit):return unit.id==id)[0]

func field_unit(game,id: String) -> Dictionary:
	return game.units.filter(func(unit):return unit.id==id)[0]

func run():
	var game=Rules.new()
	assert(Debug.start(game,"promotion_weapons",Rules.DEFAULT_COMBAT_SEED))
	var lyra=recruit(game,"lyra")
	var sera=recruit(game,"sera")
	assert(sera.level==10 and lyra.level==10)
	Settings.set_enabled(game,"promotion_weapons",false)
	assert(game.promote(sera,"pathfinder") and not sera.has("secondary_weapon"))
	var old_camp=game.save_data("camp").duplicate(true)
	old_camp.trials.flags.erase("promotion_weapons")
	assert(game.restore_save(old_camp)=="camp")
	sera=recruit(game,"sera");lyra=recruit(game,"lyra")
	assert(not game.train_secondary(sera) and not game.equip(sera,"iron_sword"))
	Settings.set_enabled(game,"promotion_weapons",true)
	assert(game.train_secondary(sera) and not game.train_secondary(sera))
	assert(game.promote(lyra,"standard_bearer") and game.weapon_families(lyra)==["sword","lance"])
	assert(lyra.item=="iron_sword" and game.equip(lyra,"iron_lance"))
	var wrong_family=recruit(game,"oren")
	assert(not game.train_secondary(wrong_family) and not game.equip(wrong_family,"iron_sword"))
	Settings.set_enabled(game,"promotion_weapons",false)
	assert(game.weapon_families(sera)==["bow","sword"])
	for flag in ["convoy","durability","forging","skill_assignment","tactical_rewind"]:
		Settings.set_enabled(game,flag,true)
	sera.weapon_exp=10
	assert(game.Skills.toggle(game,sera,"quick_volley"))
	assert(game.Supply.withdraw(game,sera,-1,{"id":"dueling_sword"}))
	assert(game.Workshop.forge(game,sera,"dueling_sword"))
	var blade: Dictionary=game.equipment.filter(func(item):return item.id=="dueling_sword")[0]
	var forecast=Comparison.preview(game,sera,game.Workshop.adjusted(game,sera,blade))
	assert(forecast.power==sera.pow+3 and sera.weapon=="bow")
	game.start_battle()
	var scout=field_unit(game,"sera")
	var foe=game.living("enemy")[0]
	assert(game.can_wield(scout,"sword") and game.Supply.field_items(game,scout)==["scout_bow","iron_sword","dueling_sword"])
	assert(not game.Supply.equip_field(game,scout,"iron_lance"))
	assert(game.Supply.equip_field(game,scout,"dueling_sword"))
	assert(scout.weapon=="sword" and scout.reach==1 and not scout.acted)
	assert(not game.Skills.eligible(scout,"quick_volley") and game.Skills.learnable(game,scout,"quick_volley"))
	assert(game.Workshop.rank(scout)==0 and game.Workshop.rank(scout,"bow")==2)
	assert(game.rewind.use(game) and field_unit(game,"sera").weapon=="bow")
	scout=field_unit(game,"sera");foe=game.living("enemy")[0]
	foe.x=scout.x+1;foe.y=scout.y
	assert(game.Supply.forecast_weapons(game,scout,foe)==["iron_sword","dueling_sword"])
	assert(game.Supply.equip_field(game,scout,"dueling_sword"))
	var exchange=game.combat(scout,foe)
	assert(not exchange.is_empty() and scout.secondary_exp>=1 and scout.weapon_exp==10)
	assert(scout.weapon_uses.dueling_sword<game.Wear.capacity(game,blade))
	var saved=JSON.parse_string(JSON.stringify(game.save_data("battle")))
	var restored=Rules.new()
	assert(restored.restore_save(saved)=="battle")
	var resumed=field_unit(restored,"sera")
	assert(resumed.weapon=="sword" and resumed.item==scout.item and resumed.secondary_exp==scout.secondary_exp)
	assert(resumed.assigned_skills==["quick_volley"] and resumed.forge_levels.dueling_sword==1)
	var invalid=saved.duplicate(true)
	field_from_save(invalid,"sera").secondary_weapon="lance"
	assert(not restored.valid_save(invalid))
	invalid=saved.duplicate(true)
	field_from_save(invalid,"sera").secondary_exp=56
	assert(not restored.valid_save(invalid))
	assert(restored.finish_chapter())
	sera=recruit(restored,"sera")
	assert(sera.weapon=="sword" and sera.secondary_exp==scout.secondary_exp and restored.valid_save(restored.save_data("camp")))
	assert(restored.equip(sera,"scout_bow") and restored.Workshop.rank(sera)==2)
	assert(restored.equip(sera,"dueling_sword") and restored.Workshop.tier(sera,blade)==1)
	var draft=Draft.new()
	draft.load_roads_between_template()
	var current_signature=draft.save_signature()
	draft.data.settings.promotion_weapons=false
	assert(draft.save_signature()==current_signature)
	draft.data.settings.promotion_weapons=true
	assert(draft.compile().settings.promotion_weapons and draft.save_signature()!=current_signature)
	print("PASS: promotion weapon training, legacy saves, separate proficiency, live equipment, skill eligibility, recall, wear, smithwork and campaign authoring")
	quit()

func field_from_save(data: Dictionary,id: String) -> Dictionary:
	return data.units.filter(func(unit):return unit.id==id)[0]
