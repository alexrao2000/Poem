extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Finish=preload("res://scripts/combat_finish.gd")
const ORCHARD="where_the_pears_will_grow"
const HARBOR="the_harbor_copy"
const POTTERY="the_other_handle"
const RESCUE_LINE="leave_the_line_up"
const SIGNAL_BOOK="three_short_lights"
const LANDING_ROLL="six_on_the_page"
const LOW_PERCH="the_low_perch"
const PRIOR_LOW_PERCH_SIGNATURE="7d00a5c28199db8606c23bb79a44e3cec2ac085a226cd69fe2f8e07f9299f608"
const PRIOR_LANDING_ROLL_SIGNATURE="196152a3e60494512829aae2de1bf0043352d20e593e8721596ac6ce93dce84a"
const PRIOR_SIGNAL_BOOK_SIGNATURE="a6fe917e3585f02969b1a3fd649ebf83c6893004bf48611312dfbbc244bec10a"
const PRIOR_RESCUE_LINE_SIGNATURE="af8221b095b155a6f1def0683880d7320e2db623b0487fd730bba58312588362"
const PRIOR_POTTERY_SIGNATURE="05dcdd7900300e0e9b2e2d7cab7178a6030827c960d90c27163a4e2825f936d6"
const PRIOR_HARBOR_SIGNATURE="ff2ed526e3dfa292751b895d03db6e7cc01b7ff9dde0ec8de06126f87eb2ce20"
const PRIOR_ORCHARD_SIGNATURE="cc64f7c3bd4d583d9320166d36434d2a839a8729e7270a49fd8c1a20398ad6cc"

func _initialize():call_deferred("run")

func run():
	var draft=Draft.new();draft.load_roads_between_template()
	assert(draft.playtest_problem().is_empty())
	var edition=draft.compile()
	var game=Rules.new(edition.content)
	var profiles=JSON.parse_string(FileAccess.get_file_as_string("res://data/characters.json"))
	var friends=game.supports.entries.filter(func(bond):return bond.get("friendship",false))
	assert(friends.size()==17)
	game.chapter=25;game.start_battle()
	for bond in friends.filter(func(relation):return relation.id not in ["a_gate_both_ways","a_lamp_under_the_eaves","the_width_of_the_road",ORCHARD,HARBOR,POTTERY,RESCUE_LINE,SIGNAL_BOOK,LANDING_ROLL,LOW_PERCH]):
		var person=bond.members[0];var profile=profiles[person]
		assert(profile.note.length()>100 and not profile.growth_quote.is_empty() and profile.critical_quote!="Stand aside!")
		assert(not Finish.quote_for({"id":person,"team":"player"},profiles).is_empty())
		var relationships=game.supports.for_unit(person)
		var expected=3 if person in ["recruit_meret","recruit_sable","recruit_jory","recruit_arden","recruit_linnet"] else 2
		if person in ["recruit_sable","recruit_arden","recruit_tem"]:expected+=1
		if person in ["recruit_linnet","recruit_tem"]:expected+=1
		assert(relationships.size()==expected)
		var primary=relationships.filter(func(record):return not record.get("friendship",false))[0]
		for relation in [bond,primary]:
			game.supports.state[relation.id]={"points":6,"rank":0,"chapter":25,"earned":0,"turn":0}
			for rank in 3:
				assert(game.supports.complete_scene(relation.id,25))
				assert(relation.scenes[rank].lines.size()>=4)
		assert(game.bond_available(bond) and bond.ending.is_empty())
	game.completed=true
	var epilogues=game.supports.ending_pairs(game)
	for friendship in friends:assert(not epilogues.get(friendship.members[0],{}).get("friendship",false))
	game.completed=false
	var saved=JSON.parse_string(JSON.stringify(game.save_data("camp")))
	assert(game.restore_save(saved)=="camp" and game.supports.progress(friends[2].id).rank==3)
	var bad=draft.data.duplicate(true);bad.bonds[-1].ending="Overrides the previous ending."
	assert("friendship" in draft.decode(JSON.stringify(bad)))
	bad=draft.data.duplicate(true);bad.bonds[-1].members=bad.bonds[-2].members.duplicate();bad.bonds[-1].members.reverse()
	assert("already" in draft.decode(JSON.stringify(bad)))
	var app=load("res://main.tscn").instantiate();app.settings_path="";root.add_child(app);await process_frame
	var ferry=game.supports.entry_for("the_ferry_round")
	assert(ferry.members==["recruit_meret","mara"] and ferry.chapters==[17,21,24] and ferry.points.map(func(points):return int(points))==[1,3,5],str(ferry))
	for rank in 3:
		game.supports.state[ferry.id]={"points":int(ferry.points[rank]),"rank":rank,"chapter":ferry.chapters[rank],"earned":0,"turn":0}
		assert(not game.supports.can_read(ferry.id,ferry.chapters[rank]-1))
		assert(game.supports.complete_scene(ferry.id,ferry.chapters[rank]))
		for line in ferry.scenes[rank].lines:
			if line.has("expression"):assert(app.portraits.dialogue_expressions[line.speaker].has(line.expression))
	var previous_draft=Draft.new();previous_draft.load_roads_between_template()
	previous_draft.data.chapters[previous_draft.index_for("pale_weir")].level.erase("ally_talks")
	var previous_witness=previous_draft.data.chapters[previous_draft.index_for("witness")]
	previous_witness.outcomes=previous_witness.outcomes.filter(func(beat):return beat.event!="@ally_talk_lead_patch")
	assert(previous_draft.data.bonds.pop_back().id==LOW_PERCH and previous_draft.save_signature()==PRIOR_LOW_PERCH_SIGNATURE)
	verify_low_perch(app,previous_draft.compile().content)
	assert(previous_draft.data.bonds.pop_back().id==LANDING_ROLL and previous_draft.save_signature()==PRIOR_LANDING_ROLL_SIGNATURE)
	await verify_landing_roll(app,previous_draft.compile().content)
	previous_draft.data.chapters[previous_draft.index_for("needle")].level.erase("nightfall_turn")
	assert(previous_draft.data.bonds.pop_back().id==SIGNAL_BOOK and previous_draft.save_signature()==PRIOR_SIGNAL_BOOK_SIGNATURE)
	verify_signal_book(app,previous_draft.compile().content)
	assert(previous_draft.data.bonds.pop_back().id==RESCUE_LINE)
	verify_rescue_line(app,previous_draft.compile().content.merged({"authoring_signature":PRIOR_RESCUE_LINE_SIGNATURE},true))
	assert(previous_draft.data.bonds.pop_back().id==POTTERY)
	verify_pottery_bond(app,previous_draft.compile().content.merged({"authoring_signature":PRIOR_POTTERY_SIGNATURE},true))
	previous_draft.data.bonds=previous_draft.data.bonds.filter(func(bond):return bond.id!=HARBOR)
	# Replay historical save headers without hashing unrelated chapter edits
	# that have landed since these friendship fixtures were introduced.
	await verify_harbor_bond(app,previous_draft.compile().content.merged({"authoring_signature":PRIOR_HARBOR_SIGNATURE},true))
	assert(previous_draft.data.bonds.pop_back().id==ORCHARD)
	var previous_orchard=Rules.new(previous_draft.compile().content.merged({"authoring_signature":PRIOR_ORCHARD_SIGNATURE},true))
	previous_orchard.chapter=23;previous_orchard.start_battle()
	previous_orchard.supports.state.the_width_of_the_road={"points":3,"rank":2,"chapter":23,"earned":2,"turn":2}
	var orchard_copy=Rules.new(app.roads_between_campaign().content)
	assert(orchard_copy.import_code(previous_orchard.export_code("battle"))=="battle")
	assert(orchard_copy.supports.progress("the_width_of_the_road").rank==2 and orchard_copy.supports.progress(ORCHARD).points==0)
	var archive=previous_draft.data.chapters[previous_draft.index_for("archive")]
	archive.level.site_scenes=archive.level.site_scenes.filter(func(site):return site.id!="marta_intake")
	archive.outcomes=archive.outcomes.filter(func(beat):return beat.get("prisoner","")!="marta_intake")
	var council=previous_draft.data.chapters[previous_draft.index_for("council_roads")]
	council.outcomes=council.outcomes.filter(func(beat):return beat.event!="marta_intake")
	assert(previous_draft.data.bonds.pop_back().id=="the_width_of_the_road")
	var previous_landing=Rules.new(previous_draft.compile().content.merged({"authoring_signature":"c4e72b7cdb3283da030afaa9156fbc61ac7eab98c490e58781c8960f5fa65c41"},true))
	previous_landing.chapter=21;previous_landing.start_battle()
	previous_landing.supports.state.a_lamp_under_the_eaves={"points":3,"rank":2,"chapter":21,"earned":2,"turn":2}
	var landing_copy=Rules.new(app.roads_between_campaign().content)
	assert(landing_copy.import_code(previous_landing.export_code("battle"))=="battle")
	assert(landing_copy.supports.progress("a_lamp_under_the_eaves").rank==2 and landing_copy.supports.progress("the_width_of_the_road").points==0)
	var witness=previous_draft.data.chapters[previous_draft.index_for("witness")]
	witness.outcomes=witness.outcomes.filter(func(beat):return beat.get("event","")!="tail_brake")
	assert(previous_draft.data.bonds.pop_back().id=="a_lamp_under_the_eaves")
	var previous=Rules.new(previous_draft.compile().content.merged({"authoring_signature":"2e5070559b3aed45c2383fe6c62eb17a1b5c83a3dd8b04f2a44109fe509c86ca"},true))
	previous.chapter=23;previous.start_battle()
	previous.supports.state.a_gate_both_ways={"points":5,"rank":2,"chapter":23,"earned":2,"turn":2}
	var newest=Rules.new(app.roads_between_campaign().content)
	assert(newest.import_code(previous.export_code("battle"))=="battle")
	assert(newest.supports.progress("a_gate_both_ways").rank==2 and newest.supports.progress("a_lamp_under_the_eaves").points==0)
	previous_draft.data.chapters[previous_draft.index_for("pale_weir")].level.enemies[2].erase(Rules.Pair.ENEMY_ESCORT)
	assert(previous_draft.data.bonds.pop_back().id=="a_gate_both_ways")
	var prior=Rules.new(previous_draft.compile().content.merged({"authoring_signature":"e2bb90a6c46089cfb4b854a757b0ed8796e8fa134cf6dbe6adf504a99acfc103"},true))
	prior.chapter=23;prior.start_battle()
	var current=Rules.new(app.roads_between_campaign().content)
	assert(current.import_code(prior.export_code("battle"))=="battle" and current.supports.progress("a_gate_both_ways").points==0)
	previous_draft.data.bonds.pop_back()
	var old_campaign=Rules.new(previous_draft.compile().content.merged({"authoring_signature":"4dd5fdf8a422c5bb6363c6463c888ecdd8444e31188fcf446a6c351b29cfc621"},true))
	old_campaign.chapter=17;old_campaign.start_battle()
	old_campaign.supports.state.supper_rounds={"points":2,"rank":1,"chapter":17,"earned":0,"turn":0}
	var restored=Rules.new(app.roads_between_campaign().content)
	assert(restored.import_code(old_campaign.export_code("battle"))=="battle")
	assert(restored.supports.progress("the_ferry_round").points==0 and restored.supports.progress("supper_rounds").rank==1)
	var person=game.roster.filter(func(u):return u.id=="recruit_sable")[0]
	app.game=game;app.show_dossier(person)
	assert(app.ui.find_children("*","Label",true,false).any(func(label):return label.text==profiles.recruit_sable.note))
	var strip=app.portraits.get_critical_portrait(person)
	var center=strip.region.get_center()/strip.atlas.get_size()
	assert(center.distance_to(Vector2(.397,.166))<.002)
	app.show_supports(person)
	assert(app.ui.find_children("*","Label",true,false).any(func(label):return "Oren" in label.text))
	verify_gate_bond(app)
	verify_maelin_bond(app)
	verify_petra_bond(app)
	verify_orchard_bond(app)
	app.show_campaign_editor("title")
	var editor=app.campaign_editor;editor.draft=draft;editor.rebuild()
	var count=draft.data.bonds.size()
	var add_button=editor.find_child("EditorAddFriendship",true,false);assert(not add_button.disabled)
	add_button.pressed.emit();assert(draft.data.bonds.size()==count+1 and draft.data.bonds[-1].friendship)
	assert(editor.find_child("EditorBondEnding",true,false)==null)
	await preload("helpers/game_shutdown.gd").dispose(app);await process_frame
	print("PASS: seventeen friendship arcs and fifty-one conversations, field-earned points, previous saves, independent epilogues, dossiers and campaign authoring")
	quit()

func verify_low_perch(app,previous: Dictionary):
	var content=app.roads_between_campaign().content
	var older=Rules.new(previous)
	older.chapter=21;older.deployed=["lyra","ari","ivo"];older.start_battle()
	older.supports.state[LANDING_ROLL]={"points":2,"rank":1,"chapter":21,"earned":1,"turn":1}
	var game=Rules.new(content)
	assert(game.import_code(older.export_code("battle"))=="battle" and game.layout_signature()==older.layout_signature())
	assert(game.supports.progress(LANDING_ROLL).rank==1 and game.supports.progress(LOW_PERCH).points==0)
	var bond=game.supports.entry_for(LOW_PERCH)
	assert(bond.members==["ari","ivo"] and bond.chapters==[19,21,25] and bond.ending.is_empty())
	for rank in 3:
		game.chapter=bond.chapters[rank];game.start_battle()
		var ivo=game.living("player").filter(func(unit):return unit.id=="ivo")[0]
		var ari=game.living("player").filter(func(unit):return unit.id=="ari")[0]
		var neighbors=[Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN].map(func(offset):return game.pos(ivo)+offset)
		var open=neighbors.filter(func(tile):return game.at(tile)==null and game.travel_cost(ari,game.terrain(tile))>0)
		game.FieldAssists.place(game,ari,open[0])
		for turn in (1 if rank==0 else 2):
			if turn>0:game.next_player_turn()
			ari.hp-=5
			assert(game.heal(ivo,ari))
		assert(game.supports.progress(LOW_PERCH).points==bond.points[rank])
		assert(not game.supports.can_read(LOW_PERCH,game.chapter-1) and game.supports.complete_scene(LOW_PERCH,game.chapter))
		for line in bond.scenes[rank].lines:
			if line.has("expression"):assert(app.portraits.dialogue_expressions[line.speaker].has(line.expression))
	var reopened=Rules.new(content)
	assert(reopened.import_code(game.export_code("camp"))=="camp" and reopened.supports.progress(LOW_PERCH).rank==3)
	print("PASS: Ari and Ivo earn all three conversations through healing, and the preceding edition preserves its existing support rank.")

func verify_landing_roll(app,previous: Dictionary):
	var content=app.roads_between_campaign().content
	var older=Rules.new(previous)
	older.chapter=21;older.deployed=["lyra","recruit_linnet","recruit_tem"];older.start_battle()
	older.supports.state.three_short_lights={"points":3,"rank":1,"chapter":21,"earned":0,"turn":0}
	var game=Rules.new(content)
	assert(game.import_code(older.export_code("battle"))=="battle" and game.layout_signature()==older.layout_signature())
	assert(game.supports.progress(SIGNAL_BOOK).rank==1 and game.supports.progress(LANDING_ROLL).points==0)
	var bond=game.supports.entry_for(LANDING_ROLL)
	assert(bond.members==["recruit_linnet","recruit_tem"] and bond.chapters==[21,24,25] and bond.ending.is_empty())
	for rank in 3:
		game.chapter=bond.chapters[rank];game.start_battle()
		var linnet=game.living("player").filter(func(unit):return unit.id=="recruit_linnet")[0]
		var tem=game.living("player").filter(func(unit):return unit.id=="recruit_tem")[0]
		var near=[Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN].map(func(offset):return game.pos(linnet)+offset)
		var free=near.filter(func(tile):return game.at(tile)==null and game.travel_cost(tem,game.terrain(tile))>0)
		game.FieldAssists.place(game,tem,free[0])
		for turn in (1 if rank==0 else 2):
			if turn>0:game.next_player_turn()
			tem.hp-=5
			assert(game.heal(linnet,tem))
		assert(game.supports.progress(LANDING_ROLL).points==bond.points[rank])
		assert(not game.supports.can_read(LANDING_ROLL,game.chapter-1) and game.supports.complete_scene(LANDING_ROLL,game.chapter))
		for line in bond.scenes[rank].lines:
			if line.has("expression"):assert(app.portraits.dialogue_expressions[line.speaker].has(line.expression))
	var resumed=Rules.new(content)
	assert(resumed.import_code(game.export_code("camp"))=="camp" and resumed.supports.progress(LANDING_ROLL).rank==3)
	var previous_game=app.game
	var size=root.size
	root.size=Vector2i(720,640)
	app.game=resumed
	resumed.supports.state[LANDING_ROLL]={"points":5,"rank":0,"chapter":25,"earned":0,"turn":0}
	var linnet=resumed.roster.filter(func(unit):return unit.id=="recruit_linnet")[0]
	var before=resumed.save_data("camp").duplicate(true)
	app.show_supports(linnet)
	await process_frame;await process_frame
	var link=app.ui.find_child("SupportPartner_"+LANDING_ROLL,true,false)
	var action=app.ui.find_child("ReadSupport_"+LANDING_ROLL+"_0",true,false)
	assert(link.text=="Tem · Ready" and link.icon!=null)
	link.pressed.emit()
	await process_frame;await process_frame
	var scroll=action.get_parent().get_parent().get_parent().get_parent() as ScrollContainer
	assert(action.has_focus() and scroll.get_global_rect().grow(1).encloses(action.get_global_rect()))
	assert(resumed.save_data("camp")==before)
	app.game=previous_game;root.size=size
	print("PASS: Linnet's field healing unlocks all three Tem conversations, while the earlier chronicle preserves its roster and signal-book rank")
	print("PASS: Linnet's compact portrait index jumps to Tem and focuses the available scene without changing the campaign")

func verify_signal_book(app,previous: Dictionary):
	var content=app.roads_between_campaign().content
	var older=Rules.new(previous)
	older.chapter=20;older.deployed=["lyra","recruit_tem","rhea"];older.start_battle()
	older.supports.state.the_sound_between={"points":3,"rank":1,"chapter":20,"earned":0,"turn":0}
	var game=Rules.new(content)
	assert(game.import_code(older.export_code("battle"))=="battle" and game.layout_signature()==older.layout_signature())
	assert(game.supports.progress("the_sound_between").rank==1 and game.supports.progress(SIGNAL_BOOK).points==0)
	var bond=game.supports.entry_for(SIGNAL_BOOK)
	assert(bond.members==["recruit_tem","rhea"] and bond.chapters==[20,24,25] and bond.ending.is_empty())
	for rank in 3:
		game.chapter=bond.chapters[rank];game.start_battle()
		var tem=game.living("player").filter(func(unit):return unit.id=="recruit_tem")[0]
		var rhea=game.living("player").filter(func(unit):return unit.id=="rhea")[0]
		assert(game.distance(tem,rhea)<=2)
		for opportunity in (1 if rank==0 else 2):
			if opportunity>0:game.next_player_turn()
			game.supports.earn(game,tem)
			game.supports.earn(game,rhea)
		assert(game.supports.progress(SIGNAL_BOOK).points==bond.points[rank])
		assert(not game.supports.can_read(SIGNAL_BOOK,game.chapter-1) and game.supports.complete_scene(SIGNAL_BOOK,game.chapter))
		for line in bond.scenes[rank].lines:
			if line.has("expression"):assert(app.portraits.dialogue_expressions[line.speaker].has(line.expression))
	var resumed=Rules.new(content)
	assert(resumed.import_code(game.export_code("camp"))=="camp" and resumed.supports.progress(SIGNAL_BOOK).rank==3)
	print("PASS: Tem and Rhea earn the three signal-book conversations, and an earlier West Beacon save keeps its layout and other bonds")

func verify_gate_bond(app):
	var game=Rules.new(app.roads_between_campaign().content)
	var gate=game.supports.entry_for("a_gate_both_ways")
	assert(gate.members==["recruit_sable","tovin"] and gate.chapters==[14,18,23] and gate.ending.is_empty())
	assert(gate.points.map(func(points):return int(points))==[1,3,5] and not game.bond_available(gate))
	game.new_campaign(true)
	game.trials.flags.death_legacies=true;game.death_door=false;game.action_saves=true
	game.start_battle()
	var sera=game.living("player").filter(func(unit):return unit.id=="sera")[0]
	sera.hp=0;game.commit_casualties()
	assert(game.lost_ids()==["sera"] and "tovin" in game.trials.volunteers)
	for rank in 3:
		game.chapter=gate.chapters[rank]
		game.deployed=["lyra","tovin","recruit_sable"]
		game.start_battle()
		assert(game.bond_available(gate))
		var tovin=game.living("player").filter(func(unit):return unit.id=="tovin")[0]
		var sable=game.living("player").filter(func(unit):return unit.id=="recruit_sable")[0]
		assert(game.distance(tovin,sable)<=2 and not game.supports.can_read(gate.id,game.chapter))
		for opportunity in (1 if rank==0 else 2):
			if opportunity>0:game.next_player_turn()
			game.supports.earn(game,tovin)
			game.supports.earn(game,sable)
		assert(game.supports.progress(gate.id).points==gate.points[rank])
		assert(not game.supports.can_read(gate.id,game.chapter-1) and game.supports.complete_scene(gate.id,game.chapter))
		for line in gate.scenes[rank].lines:
			if line.has("expression"):assert(app.portraits.dialogue_expressions[line.speaker].has(line.expression))
	var resumed=Rules.new(app.roads_between_campaign().content)
	assert(resumed.import_code(game.export_code("camp"))=="camp" and resumed.supports.progress(gate.id).rank==3)

func verify_petra_bond(app):
	var content=app.roads_between_campaign().content
	var game=Rules.new(content)
	var bond=game.supports.entry_for("the_width_of_the_road")
	assert(bond.members==["petra","recruit_arden"] and bond.chapters==[22,23,25] and bond.ending.is_empty())
	assert(not game.bond_available(bond),"Arden must join before the company can read the friendship")
	game.trials.flags.field_maneuvers=true
	for rank in 3:
		game.chapter=int(bond.chapters[rank]);game.deployed=["lyra","petra","recruit_arden"]
		game.start_battle()
		var petra=game.living("player").filter(func(unit):return unit.id=="petra")[0]
		var arden=game.living("player").filter(func(unit):return unit.id=="recruit_arden")[0]
		var origin=game.pos(petra)
		var neighboring=[origin+Vector2i.LEFT,origin+Vector2i.RIGHT,origin+Vector2i.UP,origin+Vector2i.DOWN]
		var tile=neighboring.filter(func(point):return game.travel_cost(arden,game.terrain(point))>0 and (game.at(point)==null or game.at(point)==arden))[0]
		game.FieldAssists.place(game,arden,tile)
		assert(game.bond_available(bond) and not game.supports.can_read(bond.id,game.chapter))
		for action in (1 if rank==0 else 2):
			if action>0:game.next_player_turn()
			assert(game.FieldAssists.apply(game,petra,arden,"swap"))
		assert(game.supports.progress(bond.id).points==bond.points[rank])
		assert(not game.supports.can_read(bond.id,game.chapter-1) and game.supports.complete_scene(bond.id,game.chapter))
		for line in bond.scenes[rank].lines:
			if line.has("expression"):assert(app.portraits.dialogue_expressions[line.speaker].has(line.expression))
	var copy=Rules.new(content)
	assert(copy.import_code(game.export_code("camp"))=="camp" and copy.supports.progress(bond.id).rank==3)

func verify_maelin_bond(app):
	var game=Rules.new(app.roads_between_campaign().content)
	var bond=game.supports.entry_for("a_lamp_under_the_eaves")
	assert(bond.members==["recruit_jory","maelin"] and bond.chapters==[17,21,24] and bond.ending.is_empty())
	game.new_campaign(true)
	game.trials.flags.death_legacies=true;game.death_door=false;game.action_saves=true
	game.chapter=17
	assert(not game.bond_available(bond),"Reaching the quay without Maelin cannot offer the friendship")
	game.chapter=0;game.start_battle()
	var ivo=game.living("player").filter(func(unit):return unit.id=="ivo")[0]
	ivo.hp=0;game.commit_casualties()
	assert(game.lost_ids()==["ivo"] and "maelin" in game.trials.volunteers)
	for rank in 3:
		game.chapter=bond.chapters[rank];game.deployed=["lyra","maelin","recruit_jory"];game.start_battle()
		assert(game.bond_available(bond) and not game.supports.can_read(bond.id,game.chapter))
		var maelin=game.living("player").filter(func(unit):return unit.id=="maelin")[0]
		var jory=game.living("player").filter(func(unit):return unit.id=="recruit_jory")[0]
		var origin=game.pos(maelin)
		var tiles=[origin+Vector2i.LEFT,origin+Vector2i.RIGHT,origin+Vector2i.UP,origin+Vector2i.DOWN]
		var tile=tiles.filter(func(point):return game.travel_cost(jory,game.terrain(point))>0 and (game.at(point)==null or game.at(point)==jory))[0]
		game.FieldAssists.place(game,jory,tile)
		for opportunity in (1 if rank==0 else 2):
			if opportunity>0:game.next_player_turn()
			jory.hp=jory.max_hp-4
			assert(game.heal(maelin,jory))
		assert(game.supports.progress(bond.id).points==bond.points[rank])
		assert(not game.supports.can_read(bond.id,game.chapter-1) and game.supports.complete_scene(bond.id,game.chapter))
		for line in bond.scenes[rank].lines:
			if line.has("expression"):assert(app.portraits.dialogue_expressions[line.speaker].has(line.expression))
	var resumed=Rules.new(app.roads_between_campaign().content)
	assert(resumed.import_code(game.export_code("camp"))=="camp" and resumed.supports.progress(bond.id).rank==3)

func verify_orchard_bond(app):
	var content=app.roads_between_campaign().content
	var game=Rules.new(content)
	var bond=game.supports.entry_for(ORCHARD)
	assert(bond.members==["galen","hale"] and bond.chapters==[16,22,25] and bond.ending.is_empty())
	game.new_campaign(true);game.death_door=false;game.action_saves=true
	for rank in 3:
		game.chapter=bond.chapters[rank];game.deployed=["lyra","galen","hale"]
		game.start_battle()
		assert(game.bond_available(bond) and not game.supports.can_read(ORCHARD,game.chapter))
		var galen=game.living("player").filter(func(unit):return unit.id=="galen")[0]
		var hale=game.living("player").filter(func(unit):return unit.id=="hale")[0]
		var origin=game.pos(galen)
		var adjacencies=[Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN].map(func(offset):return origin+offset)
		var near=adjacencies.filter(func(tile):return game.at(tile)==null and game.travel_cost(hale,game.terrain(tile))>0)[0]
		game.FieldAssists.place(game,hale,near)
		for turn in (1 if rank==0 else 2):
			if turn>0:game.next_player_turn()
			hale.hp=hale.max_hp-5
			assert(game.heal(galen,hale))
		assert(game.supports.progress(ORCHARD).points==bond.points[rank])
		assert(not game.supports.can_read(ORCHARD,game.chapter-1) and game.supports.complete_scene(ORCHARD,game.chapter))
		for line in bond.scenes[rank].lines:
			if line.has("expression"):assert(app.portraits.dialogue_expressions[line.speaker].has(line.expression))
	var copy=Rules.new(content)
	assert(copy.import_code(game.export_code("camp"))=="camp" and copy.supports.progress(ORCHARD).rank==3)
	var hale=game.living("player").filter(func(unit):return unit.id=="hale")[0]
	hale.hp=0;game.commit_casualties()
	assert("hale" in game.lost_ids() and not game.bond_available(bond) and game.supports.progress(ORCHARD).rank==3)

func verify_rescue_line(app,previous: Dictionary):
	var content=app.roads_between_campaign().content
	var older=Rules.new(previous)
	older.chapter=22;older.deployed=["lyra","recruit_sable","recruit_arden"];older.start_battle()
	var game=Rules.new(content)
	assert(game.import_code(older.export_code("battle"))=="battle" and game.layout_signature()==older.layout_signature())
	var bond=game.supports.entry_for(RESCUE_LINE)
	assert(bond.members==["recruit_sable","recruit_arden"] and bond.chapters==[22,24,25] and bond.ending.is_empty())
	assert(game.supports.progress(RESCUE_LINE).points==0)
	game.trials.flags.field_maneuvers=true
	for rank in 3:
		game.chapter=bond.chapters[rank];game.start_battle()
		var sable=game.living("player").filter(func(unit):return unit.id=="recruit_sable")[0]
		var arden=game.living("player").filter(func(unit):return unit.id=="recruit_arden")[0]
		var origin=game.pos(sable)
		var adjacent=[Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN].map(func(offset):return origin+offset)
		var near=adjacent.filter(func(tile):return game.at(tile)==null and game.travel_cost(arden,game.terrain(tile))>0)[0]
		game.FieldAssists.place(game,arden,near)
		for turn in (1 if rank==0 else 2):
			if turn>0:game.next_player_turn()
			assert(game.FieldAssists.apply(game,sable,arden,"swap"))
		assert(game.supports.progress(RESCUE_LINE).points==bond.points[rank])
		assert(not game.supports.can_read(RESCUE_LINE,game.chapter-1) and game.supports.complete_scene(RESCUE_LINE,game.chapter))
		for line in bond.scenes[rank].lines:
			if line.has("expression"):assert(app.portraits.dialogue_expressions[line.speaker].has(line.expression))
	var resumed=Rules.new(content)
	assert(resumed.import_code(game.export_code("camp"))=="camp" and resumed.supports.progress(RESCUE_LINE).rank==3)

func verify_pottery_bond(app,previous: Dictionary):
	var current=app.roads_between_campaign().content
	var older=Rules.new(previous)
	older.chapter=21;older.deployed=["lyra","recruit_linnet","oren"];older.start_battle()
	var game=Rules.new(current)
	assert(game.import_code(older.export_code("battle"))=="battle")
	assert(game.layout_signature()==older.layout_signature() and game.rng.state==older.rng.state)
	var bond=game.supports.entry_for(POTTERY)
	assert(bond.members==["recruit_linnet","oren"] and bond.chapters==[21,23,25] and bond.ending.is_empty())
	assert(game.supports.progress(POTTERY).points==0)
	for rank in 3:
		game.chapter=bond.chapters[rank];game.start_battle()
		var linnet=game.living("player").filter(func(unit):return unit.id=="recruit_linnet")[0]
		var oren=game.living("player").filter(func(unit):return unit.id=="oren")[0]
		var origin=game.pos(linnet)
		var adjacent=[Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN].map(func(offset):return origin+offset)
		var near=adjacent.filter(func(tile):return game.at(tile)==null and game.travel_cost(oren,game.terrain(tile))>0)[0]
		game.FieldAssists.place(game,oren,near)
		for turn in (1 if rank==0 else 2):
			if turn>0:game.next_player_turn()
			oren.hp=oren.max_hp-4
			assert(game.heal(linnet,oren))
		assert(game.supports.progress(POTTERY).points==bond.points[rank])
		assert(not game.supports.can_read(POTTERY,game.chapter-1) and game.supports.complete_scene(POTTERY,game.chapter))
		for line in bond.scenes[rank].lines:
			if line.has("expression"):assert(app.portraits.dialogue_expressions[line.speaker].has(line.expression))
	var restored=Rules.new(current)
	assert(restored.import_code(game.export_code("camp"))=="camp" and restored.supports.progress(POTTERY).rank==3)
	assert(not restored.supports.can_read(POTTERY,restored.chapter))

func verify_harbor_bond(app,previous: Dictionary):
	var content=app.roads_between_campaign().content
	var game=Rules.new(content)
	var bond=game.supports.entry_for(HARBOR)
	assert(bond.members==["sera","dax"] and bond.chapters==[5,8,18] and bond.ending.is_empty())
	assert(not game.bond_available(bond))
	var older=Rules.new(previous)
	older.chapter=5;older.deployed=["lyra","sera","dax"];older.start_battle()
	var before=older.save_data("battle")
	assert(game.import_code(older.export_code("battle"))=="battle")
	assert(game.layout_signature()==before.layout_signature and game.rng.state==older.rng.state)
	assert(game.bond_available(bond) and game.supports.progress(bond.id).points==0)
	for rank in 3:
		game.chapter=int(bond.chapters[rank]);game.start_battle()
		var sera=game.living("player").filter(func(unit):return unit.id=="sera")[0]
		var dax=game.living("player").filter(func(unit):return unit.id=="dax")[0]
		assert(game.distance(sera,dax)<=2 and not game.supports.can_read(bond.id,game.chapter))
		for turn in (1 if rank==0 else 2):
			if turn>0:game.next_player_turn()
			game.supports.earn(game,sera);game.supports.earn(game,dax)
		assert(game.supports.progress(bond.id).points==bond.points[rank])
		assert(not game.supports.can_read(bond.id,game.chapter-1) and game.supports.complete_scene(bond.id,game.chapter))
		for line in bond.scenes[rank].lines:
			if line.has("expression"):assert(app.portraits.dialogue_expressions[line.speaker].has(line.expression))
	var resumed=Rules.new(content)
	assert(resumed.import_code(game.export_code("camp"))=="camp" and resumed.supports.progress(bond.id).rank==3)
	var previous_game=app.game
	app.game=resumed
	var person=resumed.roster.filter(func(unit):return unit.id=="sera")[0]
	var snapshot=resumed.save_data("camp")
	app.show_supports(person)
	await process_frame;await process_frame
	var opener=app.ui.find_child("ReadSupport_the_harbor_copy_0",true,false)
	var scroll=opener.get_parent().get_parent().get_parent().get_parent() as ScrollContainer
	scroll.ensure_control_visible(opener)
	await process_frame
	var y=opener.get_global_rect().position.y-scroll.get_global_rect().position.y
	opener.pressed.emit()
	assert(app.screen=="dialogue" and app.ui.get_node("DialogueBackdrop").context_id=="support_5")
	app.finish_dialogue()
	await process_frame;await process_frame;await process_frame
	opener=app.ui.find_child("ReadSupport_the_harbor_copy_0",true,false)
	scroll=opener.get_parent().get_parent().get_parent().get_parent() as ScrollContainer
	assert(opener.has_focus() and scroll.get_global_rect().grow(1).encloses(opener.get_global_rect()))
	assert(absf(opener.get_global_rect().position.y-scroll.get_global_rect().position.y-y)<2.0)
	assert(resumed.save_data("camp")==snapshot)
	app.game=previous_game
