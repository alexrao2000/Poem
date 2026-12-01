extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")

func _initialize():
	var draft=Draft.new();draft.load_roads_between_template()
	assert(draft.playtest_problem().is_empty(),draft.playtest_problem())
	var compiled=draft.compile();var index=draft.data.chapters.size()-1
	for id in ["quarry_receipt","mill_blockade"]:
		var game=Rules.new(compiled.content);game.chapter=index;game.start_battle()
		var sites=game.available_site_scenes().filter(func(site):return site.has("shared_order"))
		assert(sites.size()==2)
		var chosen=sites.filter(func(site):return site.id==id)[0]
		var other=sites.filter(func(site):return site.id!=id)[0]
		var unit=game.living("player")[0];var target=game.pos(unit)
		var deadline=game.enemy_waves.filter(func(wave):return wave.unit.name==chosen.stop_reserve)[0].turn
		# Both pins follow their old chapter and can be reached on time from the landing.
		var chapter_key="kiln" if id=="quarry_receipt" else "mill"
		assert(chosen.revisit_chapter==draft.index_for(chapter_key))
		assert(draft.route_from_deployment(game.info(),Vector2i(chosen.position[0],chosen.position[1])))
		assert(abs(target.x-chosen.position[0])+abs(target.y-chosen.position[1])<=unit.move*deadline)
		unit.x=chosen.position[0];unit.y=chosen.position[1];unit.acted=true
		assert(game.complete_site_scene(chosen).intercepted==chosen.stop_reserve)
		assert(other not in game.available_site_scenes() and game.complete_site_scene(other).is_empty())
		assert(game.enemy_waves.any(func(wave):return wave.unit.name==other.stop_reserve))
		var saved=game.save_data("battle").duplicate(true);var resumed=Rules.new(compiled.content)
		assert(resumed.restore_save(saved)=="battle" and other not in resumed.available_site_scenes())
		assert(Draft.Outcomes.lines(compiled.story,index,"closing",game.story_seen).any(func(line):return "wet bowl" in line.text)==(id=="quarry_receipt"))
		assert(Draft.Outcomes.lines(compiled.story,index,"closing",game.story_seen).any(func(line):return "cost of the nails" in line.text)==(id=="mill_blockade"))
		saved.story_seen.append(game.site_scene_token(other));assert(not game.valid_save(saved))
		resumed.start_battle();assert(other in resumed.available_site_scenes() and chosen in resumed.available_site_scenes())
		resumed.turn=deadline;resumed.begin_enemy_phase()
		assert(chosen not in resumed.available_site_scenes())
	var level=draft.data.chapters[-1].level.duplicate(true)
	level.site_scenes=level.site_scenes.filter(func(site):return site.id!="mill_blockade")
	assert(not Rules.ReserveOrders.valid_orders(level))
	print("PASS: both linked routes on the final table, deadlines, exclusive interceptions, chapter retry, suspended saves, divergent closing and campaign authoring")
	quit()
