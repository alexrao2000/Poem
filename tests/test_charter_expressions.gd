extends SceneTree
const Faces=preload("res://scripts/portraits.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Editor=preload("res://scripts/campaign_editor.gd")

func count_cues(value,faces,counts: Dictionary):
	if value is Array:
		for entry in value:count_cues(entry,faces,counts)
	elif value is Dictionary:
		if value.has("expression") and value.get("speaker","") in Faces.CharterArt.cast:
			assert(faces.dialogue_expressions[value.speaker].has(value.expression))
			counts[value.speaker]=int(counts.get(value.speaker,0))+1
		for entry in value.values():count_cues(entry,faces,counts)

func _initialize():call_deferred("run")
func run():
	var faces=Faces.new();var draft=Draft.new();draft.load_roads_between_template()
	var cues={}
	count_cues(draft.data.chapters,faces,cues);count_cues(draft.data.bonds,faces,cues)
	assert(cues.size()==6 and cues.values().all(func(n):return n==4))
	for id in Faces.CharterArt.cast:
		var plain=faces.get_dialogue_portrait(id)
		var table=faces.dialogue_expressions[id]
		assert(table.size()==2)
		for key in table:
			var frame=faces.get_dialogue_portrait(id,key)
			assert(frame!=plain and frame.region.size==Vector2(724,724))
			var sheet=frame.atlas.get_image()
			if sheet.is_compressed():sheet.decompress()
			var crop=Rect2i(frame.region)
			assert(Rect2i(Vector2i.ZERO,sheet.get_size()).encloses(crop))
			for x in range(crop.position.x,crop.end.x):
				assert(sheet.get_pixel(x,0).a<.13 and sheet.get_pixel(x,723).a<.13)
			for y in 724:
				assert(sheet.get_pixel(crop.position.x,y).a<.13 and sheet.get_pixel(crop.end.x-1,y).a<.13)
	var editor=Editor.new();editor.draft=draft;editor.portrait_library=faces;root.add_child(editor)
	var lines=[{"speaker":"recruit_sable","expression":"concerned","requires":["lyra"],"text":"Ada went back?"}]
	var field=TextEdit.new();editor.add_child(field)
	assert(editor.parse_dialogue(editor.dialogue_text(lines),lines)==lines)
	editor.show_loss_dialogue(field,lines,func(edited):lines.assign(edited))
	var panel=editor.find_child("EditorLossDialogue",true,false)
	var options=panel.find_child("EditorLineExpression",true,false)
	assert(options.item_count==3 and options.get_item_metadata(options.selected)=="concerned")
	for i in options.item_count:
		if options.get_item_metadata(i)=="relieved":options.select(i)
	panel.confirmed.emit()
	assert(lines[0].expression=="relieved" and lines[0].requires==["lyra"])
	assert(editor.parse_dialogue(field.text.replace("Ada went back?","She is here."),lines)[0].expression=="relieved")
	editor.queue_free();await process_frame
	print("PASS: twelve painted expressions, transparent sheet gutters, twenty-four campaign and friendship cues, expression selection and dialogue text round trip")
	quit()
