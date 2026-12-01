extends RefCounted
## Short windows keep navigation visible; only reading areas need to scroll.
const InterfaceSkin=preload("res://scripts/interface_skin.gd")
static func configure(ui: Control):
	if ui.has_meta("menu_layout"):return
	ui.set_meta("menu_layout",true)
	ui.resized.connect(func():apply(ui))
	# A menu may be replaced before its deferred layout runs.
	var pending=weakref(ui)
	(func():
		var current=pending.get_ref()
		if current!=null:apply(current)).call_deferred()

static func apply(ui: Control):
	if not is_instance_valid(ui) or ui.is_queued_for_deletion():return
	var compact=ui.size.y<760
	InterfaceSkin.size_actions(ui.theme,compact)
	var scrolls=ui.find_children("*","ScrollContainer",true,false)
	for button in ui.find_children("*","Button",true,false):
		if not button.has_meta("menu_height"):button.set_meta("menu_height",button.custom_minimum_size.y)
		var height=float(button.get_meta("menu_height"))
		if compact:height=minf(height,36 if scrolls.any(func(scroll):return scroll.is_ancestor_of(button)) else 34)
		button.custom_minimum_size.y=height
	for column in ui.find_children("*","VBoxContainer",true,false):
		if not column.has_meta("menu_gap"):column.set_meta("menu_gap",column.get_theme_constant("separation"))
		column.add_theme_constant_override("separation",mini(6,column.get_meta("menu_gap")) if compact else column.get_meta("menu_gap"))
	for scroll in scrolls:
		# OptionButton popups own internal scrolling; leave those controls alone.
		if scroll.get_child_count()==0:continue
		scroll.follow_focus=true;scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
