extends SceneTree

const Draft=preload("res://scripts/campaign_draft.gd")
const Rules=preload("res://scripts/rules.gd")
const Shutdown=preload("helpers/game_shutdown.gd")

func _initialize():call_deferred("run")

func equipment(game,id: String) -> Dictionary:
	return game.equipment.filter(func(item):return item.id==id)[0]

func run():
	var draft=Draft.new();draft.load_roads_between_template()
	var stock_signature=draft.save_signature()
	var bow=draft.catalogue_equipment("longbow")
	var sword=draft.catalogue_equipment("iron_sword")
	var staff=draft.catalogue_equipment("field_staff")
	var gate=draft.data.chapters[2].key
	var first=Rules.new(draft.compile().content)
	var old_save=first.save_data("camp").duplicate(true)
	assert("uses" not in draft.equipment_fields(sword) and "might" not in draft.equipment_fields(staff))
	assert(draft.stock_equipment_value(bow,"uses")==first.Wear.capacity(first,bow))
	draft.tune_equipment(bow,"uses",5)
	draft.tune_equipment(bow,"stock_chapter",gate)
	var moved_stock=Rules.new(draft.compile().content)
	assert(moved_stock.Workshop.requirement(equipment(moved_stock,"longbow"))==first.Workshop.requirement(bow))
	draft.tune_equipment(bow,"required_rank",4)
	draft.tune_equipment(sword,"might",9)
	draft.tune_equipment(staff,"heal",21)
	var imported=Draft.new();assert(imported.decode(draft.encode()).is_empty())
	assert(imported.data.equipment_tuning==JSON.parse_string(draft.encode()).equipment_tuning and imported.save_signature()!=stock_signature)
	var opening=Rules.new(imported.compile().content)
	opening.start_battle()
	var swordsman=opening.living("enemy").filter(func(foe):return foe.item=="iron_sword")[0]
	assert(opening.attack_power(swordsman)==swordsman.pow+9)
	assert(imported.move_chapter(2,1)==3 and imported.index_for(gate)==3)
	var game=Rules.new(imported.compile().content)
	var revised_bow=equipment(game,"longbow")
	assert(revised_bow.unlock==3 and revised_bow.kind==bow.kind and revised_bow.max_range==bow.max_range)
	assert(game.Wear.capacity(game,revised_bow)==5 and game.Workshop.requirement(revised_bow)==4)
	assert(not game.item_accessible(revised_bow));game.chapter=3
	assert(game.item_accessible(revised_bow))
	var lyra=game.roster.filter(func(unit):return unit.id=="lyra")[0]
	var sera=game.roster.filter(func(unit):return unit.id=="sera")[0]
	assert(game.attack_power(lyra)==lyra.pow+9 and equipment(game,"field_staff").heal==21)
	assert(equipment(first,"iron_sword").might==sword.might and equipment(first,"field_staff").heal==staff.heal)
	game.trials.flags.proficiency=true
	assert(not game.equip(sera,"longbow"));sera.weapon_exp=35
	assert(game.equip(sera,"longbow") and game.valid_save(game.save_data("camp")))
	imported.remove_chapter(3)
	assert(imported.index_for(imported.data.equipment_tuning.longbow.stock_chapter)==3)
	assert(imported.structural_problem(imported.data).is_empty())
	for malformed in [{"ghost_weapon":{"might":1}},{"iron_sword":{"uses":1}},{"field_staff":{"might":1}},
		{"longbow":{"uses":0}},{"longbow":{"required_rank":6}},{"longbow":{"stock_chapter":"missing"}},
		{"longbow":{"weight":1.5}}]:
		var invalid=imported.data.duplicate(true);invalid.equipment_tuning=malformed
		assert(not imported.structural_problem(invalid).is_empty(),str(malformed))
	await check_editor(draft)
	var baseline=Draft.new();baseline.load_roads_between_template()
	var empty=baseline.data.duplicate(true);empty.equipment_tuning={}
	assert(baseline.decode(JSON.stringify(empty)).is_empty() and baseline.save_signature()==stock_signature)
	assert(Rules.new(baseline.compile().content).restore_save(old_save)=="camp")
	print("PASS: equipment balance authoring, per-campaign stats, stock linked to chapter, independent rank and wear, input validation, editor search and reset, and legacy save compatibility")
	quit()

func check_editor(draft):
	root.size=Vector2i(720,640)
	var app=load("res://main.tscn").instantiate()
	app.settings_path="";app.save_path="/private/tmp/poem-equipment-balance-%d.json"%Time.get_ticks_usec()
	root.add_child(app);await process_frame
	app.campaign_draft=draft;app.show_campaign_editor("title")
	var editor=app.campaign_editor
	var book=editor.find_child("CampaignEditorTabs",true,false)
	book.current_tab=book.get_tab_idx_from_control(editor.find_child("Rules",true,false))
	await process_frame
	editor.find_child("EditorEquipmentBalance",true,false).pressed.emit()
	await process_frame
	var locate=editor.find_child("EditorEquipmentSearch",true,false)
	locate.text="company sword";locate.text_changed.emit(locate.text)
	var results=editor.find_child("EditorEquipmentResults",true,false)
	assert(results.item_count==1 and results.get_item_text(0).contains("Edited"))
	locate.text_submitted.emit(locate.text);await process_frame
	var details=editor.find_child("EditorEquipmentDetails",true,false)
	assert(details.visible and details.title=="Company sword")
	var power=details.find_child("EditorEquipment_might",true,false)
	assert(power.value==9 and details.find_child("EditorEquipment_uses",true,false)==null)
	power.value=11
	assert(draft.data.equipment_tuning.iron_sword.might==11 and editor.dirty)
	details.find_child("EditorResetEquipmentBalance",true,false).pressed.emit();await process_frame
	assert(not draft.data.equipment_tuning.has("iron_sword") and draft.data.equipment_tuning.has("longbow"))
	details=editor.find_child("EditorEquipmentDetails",true,false)
	details.hide();details.queue_free();await process_frame
	editor.show_equipment_details("longbow");await process_frame;await process_frame
	details=editor.find_child("EditorEquipmentDetails",true,false)
	var stock=details.find_child("EditorEquipment_stock_chapter",true,false)
	var rank=details.find_child("EditorEquipment_required_rank",true,false)
	var durability=details.find_child("EditorEquipment_uses",true,false)
	assert(stock.get_item_metadata(stock.selected)==draft.data.equipment_tuning.longbow.stock_chapter)
	assert(rank.get_item_text(rank.selected)=="A" and durability.value==5)
	for control in [stock,rank,durability]:
		assert(Rect2(Vector2.ZERO,details.size).grow(.1).encloses(control.get_global_rect()),"%s at %s must fit in %s"%[control.name,control.get_global_rect(),details.size])
	await Shutdown.dispose(app)
