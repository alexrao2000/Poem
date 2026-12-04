extends PanelContainer
## Portrait and deployment state lead; the dossier keeps detailed statistics.
signal inspect_requested
signal deployment_requested
const InterfaceSkin=preload("res://scripts/interface_skin.gd")
var portrait_button: Button
var deploy_button: Button
var state_label: Label

func label_in(parent: Node,text_value: String,font_size: int,color: Color) -> Label:
 var label=Label.new();label.text=text_value;label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 label.add_theme_font_size_override("font_size",font_size);label.add_theme_color_override("font_color",color)
 parent.add_child(label);return label

func configure(unit: Dictionary,class_title: String,portrait: Texture2D,weapon: Dictionary,deployed: bool,available: bool,support_ready: bool,full: bool,chapter_count: int,condition: Dictionary={}):
 name="Company_"+unit.id;set_meta("unit_id",unit.id);size_flags_horizontal=Control.SIZE_EXPAND_FILL
 var fallen=unit.get("fallen",false)
 var ink=Color("34566d") if available else Color("5f5748")
 var style=InterfaceSkin.sheet(false,14,9)
 if not available:style.modulate_color=Color("d5d0ba")
 add_theme_stylebox_override("panel",style)
 var column=VBoxContainer.new();column.add_theme_constant_override("separation",6);add_child(column)
 var arrival="JOINS IN CHAPTER %02d"%[int(unit.join)+1] if int(unit.join)<chapter_count else "AWAITING RECRUITMENT"
 state_label=label_in(column,"FALLEN · CHAPTER %02d"%[int(unit.fallen_chapter)+1] if fallen else "IN COMPANY" if deployed else "RESERVE" if available else arrival,12,ink)
 if condition.has("allied_arrival"):state_label.text="FIELD RESERVE · PHASE %d"%condition.allied_arrival
 if condition.get("recovering",false) and available:
  state_label.text+=" · RECOVERING";state_label.mouse_filter=Control.MOUSE_FILTER_PASS
  state_label.tooltip_text="Next deployment: %d/%d HP and %d tonic. Healing can restore full health."%[condition.hp,unit.max_hp,condition.tonics]
 if condition.has("fatigue"):
  state_label.text+=" · "+"RESTING" if condition.resting else " · Fatigue %d/%d"%[condition.fatigue,condition.limit]
 var row=HBoxContainer.new();row.add_theme_constant_override("separation",8);column.add_child(row)
 portrait_button=Button.new();portrait_button.icon=portrait;portrait_button.expand_icon=true
 portrait_button.custom_minimum_size=Vector2(82,94);portrait_button.disabled=not available and not fallen
 portrait_button.tooltip_text="Open "+unit.name+"'s dossier" if available or fallen else "Not yet recruited"
 for index in InterfaceSkin.STATES.size():
  var art=InterfaceSkin.BUTTONS.TitleAction[index] if available else InterfaceSkin.ASH
  portrait_button.add_theme_stylebox_override(InterfaceSkin.STATES[index],InterfaceSkin.plate(art,14,6,6))
 portrait_button.pressed.connect(func():inspect_requested.emit());row.add_child(portrait_button)
 var info=VBoxContainer.new();info.size_flags_horizontal=Control.SIZE_EXPAND_FILL;info.add_theme_constant_override("separation",3);row.add_child(info)
 var heading=label_in(info,unit.name,27,ink);heading.add_theme_font_override("font",InterfaceSkin.display())
 label_in(info,class_title,14,Color("645e51"))
 var health="%d/%d"%[condition.hp,unit.max_hp] if condition.get("recovering",false) and available else str(int(unit.max_hp))
 label_in(info,"Lv %d   ·   HP %s"%[unit.level,health],13,Color("645e51")).name="DeploymentHealth"
 var gear=HBoxContainer.new();gear.add_theme_constant_override("separation",5);info.add_child(gear)
 var icon=TextureRect.new();icon.name="WeaponIcon";icon.texture=preload("res://scripts/weapon_icons.gd").get_item_icon(weapon.get("id",""),weapon.kind)
 icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 icon.custom_minimum_size=Vector2(20,20);gear.add_child(icon)
 var item=label_in(gear,weapon.name,12,Color("806537"));item.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 item.tooltip_text=weapon.name
 if available and not fallen:
  var tonics=int(condition.get("tonics",2))
  var supplies=label_in(info,"%d field tonic%s"%[tonics,"" if tonics==1 else "s"],12,Color("645e51"))
  supplies.name="DeploymentSupplies";supplies.tooltip_text="Starting supplies on the next deployment. Each field tonic restores 12 HP."
 var actions=HBoxContainer.new();actions.add_theme_constant_override("separation",8);column.add_child(actions)
 var message=label_in(actions,"Support conversation ready" if support_ready else "",12,Color("735627"))
 message.size_flags_horizontal=Control.SIZE_EXPAND_FILL;message.size_flags_vertical=Control.SIZE_SHRINK_CENTER
 deploy_button=Button.new();deploy_button.text="Permanently lost" if fallen else "Remove" if deployed else "Add to company" if available else "Not yet recruited"
 deploy_button.custom_minimum_size.y=36;deploy_button.disabled=not available or (full and not deployed)
 deploy_button.size_flags_horizontal=Control.SIZE_SHRINK_END
 deploy_button.tooltip_text="Fell in chapter %02d"%[int(unit.fallen_chapter)+1] if fallen else "Return "+unit.name+" to reserve" if deployed else "All deployment slots are in use" if full else "Deploy "+unit.name
 if condition.get("resting",false):
  deploy_button.text="Resting";deploy_button.disabled=true;deploy_button.tooltip_text="Sitting out this chapter clears fatigue."
 deploy_button.pressed.connect(func():deployment_requested.emit());actions.add_child(deploy_button)
