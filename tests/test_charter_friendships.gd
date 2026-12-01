extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Finish=preload("res://scripts/combat_finish.gd")

func _initialize():call_deferred("run")

func run():
	var draft=Draft.new();draft.load_roads_between_template()
	assert(draft.playtest_problem().is_empty())
	var edition=draft.compile()
	var game=Rules.new(edition.content)
	var profiles=JSON.parse_string(FileAccess.get_file_as_string("res://data/characters.json"))
	var friends=game.supports.entries.filter(func(bond):return bond.get("friendship",false))
	assert(friends.size()==6)
	game.chapter=25;game.start_battle()
	for bond in friends:
		var person=bond.members[0];var profile=profiles[person]
		assert(profile.note.length()>100 and not profile.growth_quote.is_empty() and profile.critical_quote!="Stand aside!")
		assert(not Finish.quote_for({"id":person,"team":"player"},profiles).is_empty())
		var relationships=game.supports.for_unit(person);assert(relationships.size()==2)
		var primary=relationships.filter(func(record):return not record.get("friendship",false))[0]
		for relation in [bond,primary]:
			game.supports.state[relation.id]={"points":6,"rank":0,"chapter":25,"earned":0,"turn":0}
			for rank in 3:
				assert(game.supports.complete_scene(relation.id,25))
				assert(relation.scenes[rank].lines.size()>=4)
		assert(game.bond_available(bond) and bond.ending.is_empty())
	game.completed=true
	var epilogues=game.supports.ending_pairs(game)
	for friendship in friends:assert(not epilogues[friendship.members[0]].get("friendship",false))
	game.completed=false
	var saved=JSON.parse_string(JSON.stringify(game.save_data("camp")))
	assert(game.restore_save(saved)=="camp" and game.supports.progress(friends[2].id).rank==3)
	var bad=draft.data.duplicate(true);bad.bonds[-1].ending="Overrides the previous ending."
	assert("friendship" in draft.decode(JSON.stringify(bad)))
	bad=draft.data.duplicate(true);bad.bonds[-1].members=bad.bonds[-2].members.duplicate();bad.bonds[-1].members.reverse()
	assert("already" in draft.decode(JSON.stringify(bad)))
	var app=load("res://main.tscn").instantiate();app.settings_path="";root.add_child(app);await process_frame
	var person=game.roster.filter(func(u):return u.id=="recruit_sable")[0]
	app.game=game;app.show_dossier(person)
	assert(app.ui.find_children("*","Label",true,false).any(func(label):return label.text==profiles.recruit_sable.note))
	var strip=app.portraits.get_critical_portrait(person)
	var center=strip.region.get_center()/strip.atlas.get_size()
	assert(center.distance_to(Vector2(.397,.166))<.002)
	app.show_supports(person)
	assert(app.ui.find_children("*","Label",true,false).any(func(label):return "Oren" in label.text))
	app.show_campaign_editor("title")
	var editor=app.campaign_editor;editor.draft=draft;editor.rebuild()
	var count=draft.data.bonds.size()
	var add_button=editor.find_child("EditorAddFriendship",true,false);assert(not add_button.disabled)
	add_button.pressed.emit();assert(draft.data.bonds.size()==count+1 and draft.data.bonds[-1].friendship)
	assert(editor.find_child("EditorBondEnding",true,false)==null)
	await preload("helpers/game_shutdown.gd").dispose(app);await process_frame
	print("PASS: six friendship arcs and eighteen conversations, independent epilogues, rank persistence, dossiers, critical framing and campaign authoring")
	quit()
