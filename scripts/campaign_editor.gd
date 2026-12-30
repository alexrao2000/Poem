extends VBoxContainer
signal closed
signal playtest_requested(start: int, resume: bool, single_battle: bool)
signal loss_playtest_requested(chapter_index: int, losses: Array, resume: bool)
signal draft_selection_changed(key: String, chapter: int)
signal score_preview_requested(theme_id: String)
signal recruit_preview_requested(recruit: Dictionary)
signal enemy_preview_requested(chapter_index: int, enemy_index: int)
signal arena_preview_requested(chapter_index: int, tile: Vector2i, from_route: bool)
signal crossing_preview_requested(chapter_index: int, outcome_index: int)
signal linked_playtest_requested(chapter_index: int, outcome_index: int, completed: bool)
signal earlier_events_playtest_requested(chapter_index: int, outcome_slots: Array, losses: Array, resume: bool)
signal reveal_preview_requested
signal dialogue_preview_requested(lines: Array, kind: String, button: Button, losses: Array, revisit: int)
const Draft=preload("res://scripts/campaign_draft.gd")
const Grid=preload("res://scripts/campaign_editor_grid.gd")
const Route=preload("res://scripts/campaign_route.gd")
const Settings=preload("res://scripts/campaign_settings.gd")
const Trials=preload("res://scripts/campaign_trials.gd")
const DebugSession=preload("res://scripts/debug_session.gd")
const LocalTextExport=preload("res://scripts/local_text_export.gd")
const StorySurvivors=preload("res://scripts/story_survivors.gd")
const BattlefieldLighting=preload("res://scripts/battlefield_lighting.gd")
const MAX_CAMPAIGN_FILE_BYTES=4*Draft.MAX_DRAFT_LENGTH
const BRUSH_HINT="Click or use the arrow keys and Enter. Right-click or Backspace erases. C marks the commander."
const TOOLS=["Terrain","Deployment","Enemy","Hard-mode enemy","Objective","Move placement","Extra standard","Copy placement","Reveal origin","Floodplain","High ground","Tile events","Snowdrifts","Copy terrain area","Paste terrain area"]
const OBJECTIVE_PLACEMENT=4
const MOVE_PLACEMENT=5
const EXTRA_STANDARD=6
const COPY_PLACEMENT=7
const REVEAL_ORIGIN=8
const FLOODPLAIN=9
const RIDGE=10
const TILE_EVENTS=11
const SNOWDRIFT=12
const COPY_TERRAIN=13
const PASTE_TERRAIN=14
const UNSCHEDULED_ARRIVAL=200
const GOLD=Color("896937")
const STORY_LINK_EFFECTS={
 "bridge":"Crossing","ferry":"Ferry","signal":"Signal lamp","cache":"Chest supplies",
 "prisoner":"Detention","reserve_route":"Reserve orders","hazard_turn":"Hazard timing",
 "approach":"Deployment approach","truce":"Ceasefire","guard":"Local company","supply_raid":"Supply raid",
}
var draft: RefCounted
var library: RefCounted
var portrait_library: RefCounted
var sprite_catalog: RefCounted
var playtest_setup: Dictionary
var rehearsal_state: Dictionary
var browser_campaign_file_callback
var draft_key=""
var selected=0
var active_tab=0
var brush=0
var selected_person=0
var selected_bond=0
var selected_enemy=0
var selected_scene=0
var selected_site_scene=0
var selected_stock=0
var selected_arrival=0
var arrival_schedule_hard=false
var survey_chapter=""
var encounter_panel: VBoxContainer
var tile_event_panel: VBoxContainer
var book: TabContainer
var grid: Control
var sight_preview_enabled=false
var sight_preview_button: CheckButton
var enemy_sight_enabled=false
var enemy_sight_button: CheckButton
var sight_weather_turn=1
var sight_weather_row: HBoxContainer
var base_sight: SpinBox
var base_sight_label: Label
var signal_coverage_picker: OptionButton
var signal_coverage_count: Label
var signal_coverage_id=""
var signal_coverage_options=[]
var ink_access_button: CheckButton
var ink_access_count: Label
var ink_access_enabled=false
var ink_road_picker: OptionButton
var crossing_preview_label: Label
var ink_road_summary: Label
var ink_road_id=""
var ink_road_options=[]
var deployment_route_profile="Off"
var deployment_route_picker: OptionButton
var deployment_approach_row: HBoxContainer
var deployment_approach_picker: OptionButton
var deployment_approach_condition: Array
var deployment_route_legend: Label
var deployment_route_summary=""
var terrain_changed=false
var terrain_clip: Array[String]=[]
var terrain_anchor=Vector2i(-1,-1)
var fill_connected=false
var fill_terrain: CheckButton
var brush_picker: OptionButton
var terrain_stamp_controls: HBoxContainer
var undo_terrain: Button
var redo_terrain: Button
var placement_hint: Label
var grid_help: Label
var status: Label
var source_chapter: OptionButton
var terrain_choice: OptionButton
var job_choice: OptionButton
var ai_choice: OptionButton
var enemy_name: LineEdit
var play_buttons=[]
var play_after_losses: Button
var dirty: bool:
 get:return draft.dirty
 set(value):draft.dirty=value

func configure(model,storage,key: String,index: int,setup: Dictionary,faces: RefCounted,sprites: RefCounted,rehearsal: Dictionary):
 draft=model;library=storage;draft_key=key;playtest_setup=setup
 arrival_schedule_hard=draft.data.settings.get("hard_campaign",false)
 rehearsal_state=rehearsal
 portrait_library=faces;sprite_catalog=sprites
 selected=clampi(index,0,draft.data.chapters.size()-1)
 size_flags_vertical=SIZE_EXPAND_FILL
 add_theme_constant_override("separation",8)
 rebuild()

func rebuild():
 for child in get_children():remove_child(child);child.queue_free()
 play_buttons.clear()
 heading(self,"Campaign editor",34)
 var toolbar=HFlowContainer.new()
 toolbar.add_theme_constant_override("h_separation",8)
 toolbar.add_theme_constant_override("v_separation",8)
 add_child(toolbar)
 action(toolbar,"New draft",new_draft)
 action(toolbar,"Open drafts",open_library)
 action(toolbar,"Save draft",save_draft).name="SaveCampaignDraft"
 action(toolbar,"Transfer JSON",show_transfer)
 action(toolbar,"Check campaign",show_readiness).name="EditorCheckCampaign"
 var chapter_bar=row(self)
 source_chapter=OptionButton.new();source_chapter.name="EditorChapter";source_chapter.fit_to_longest_item=false;source_chapter.clip_text=true
 source_chapter.custom_minimum_size.y=42;source_chapter.size_flags_horizontal=SIZE_EXPAND_FILL;chapter_bar.add_child(source_chapter)
 for index in draft.data.chapters.size():
  var chapter=draft.data.chapters[index]
  source_chapter.add_item("%02d · %s%s"%[index+1,chapter.level.title," · Section start" if chapter.section else ""])
 source_chapter.select(selected);source_chapter.item_selected.connect(select_chapter)
 var find_chapter=action(chapter_bar,"Find chapter…",show_chapter_search)
 find_chapter.name="EditorFindChapter";find_chapter.size_flags_horizontal=SIZE_FILL
 action(chapter_bar,"Move up",func():move_chapter(-1),selected==0).size_flags_horizontal=SIZE_FILL
 action(chapter_bar,"Move down",func():move_chapter(1),selected==draft.data.chapters.size()-1).size_flags_horizontal=SIZE_FILL
 var move_to=action(chapter_bar,"Move to…",show_chapter_destination,draft.data.chapters.size()==1)
 move_to.name="EditorMoveToChapter";move_to.size_flags_horizontal=SIZE_FILL
 var steps=row(self)
 var full=draft.data.chapters.size()>=Draft.MAX_CHAPTERS
 action(steps,"Add chapter",func():insert_chapter(false),full)
 action(steps,"Duplicate",func():insert_chapter(true),full)
 action(steps,"Add valley battle",func():insert_chapter(false,true),full).name="AddValleyBattle"
 action(steps,"Remove",confirm_remove,draft.data.chapters.size()<=1)
 book=TabContainer.new();book.name="CampaignEditorTabs";book.size_flags_vertical=SIZE_EXPAND_FILL
 add_child(book)
 build_battle(page(book,"Battle"))
 encounter_panel=page(book,"Encounters")
 build_story(page(book,"Story"))
 var route_panel=page(book,"Route")
 var refresh_route=build_route(route_panel)
 build_company(page(book,"Company"))
 build_bonds(page(book,"Bonds"))
 build_rules(page(book,"Rules"))
 var encounters_tab=book.get_tab_idx_from_control(encounter_panel.get_parent())
 var route_tab=book.get_tab_idx_from_control(route_panel.get_parent())
 book.current_tab=active_tab
 if active_tab==encounters_tab:build_encounters()
 book.tab_changed.connect(func(index):
  active_tab=index
  if index==encounters_tab:build_encounters()
  if index==route_tab:refresh_route.call())
 status=heading(self,"",15);status.name="EditorStatus"
 var footer=row(self)
 play_buttons.append(action(footer,"Play from start",func():launch(0,false)))
 play_buttons.append(action(footer,"Play chapter",func():launch(selected,false,true)))
 play_buttons[-1].name="PlayEditedChapter"
 play_buttons.append(action(footer,"Resume playtest",func():launch(selected,true,true)))
 action(footer,"Return",func():closed.emit())
 validation()

func chapter() -> Dictionary:return draft.data.chapters[selected]
func level() -> Dictionary:return chapter().level

func build_battle(panel: VBoxContainer):
 var layout=level()
 var war_table=layout.presentation=="valley_table"
 var navigation=row(panel)
 action(navigation,"Go to map grid",func():focus_battle_tile(grid.cursor)).name="EditorGoToGrid"
 action(navigation,"Find on map…",show_map_search).name="EditorFindMapLocation"
 var events=action(navigation,"Tile events",func():open_tile_event(grid.cursor,false))
 events.name="EditorBattleTileEvents"
 events.tooltip_text="Open the event on the highlighted tile or browse the chapter’s events."
 var parameters=GridContainer.new();parameters.columns=2
 parameters.add_theme_constant_override("h_separation",12);parameters.add_theme_constant_override("v_separation",8);panel.add_child(parameters)
 var hold=CheckButton.new();hold.name="EditorHoldStandard"
 hold.text="Defend the Standards"
 hold.tooltip_text="End the player phase with every standard occupied. A lost standard resets the defense."
 hold.button_pressed=layout.get("hold_enemy_phase",false)
 hold.visible=layout.objective=="seize"
 var hold_length=spin(int(layout.get("hold_enemy_phases",1)),1,3,func(value):
  if int(value)>1:layout.hold_enemy_phases=int(value)
  else:layout.erase("hold_enemy_phases")
  changed())
 hold_length.name="EditorHoldStandardLength"
 var defense_controls=HBoxContainer.new()
 defense_controls.add_theme_constant_override("separation",12)
 var defense_label=Label.new();defense_label.text="Enemy Phases to Hold"
 defense_controls.add_child(defense_label);defense_controls.add_child(hold_length)
 defense_controls.visible=hold.visible and hold.button_pressed
 hold.toggled.connect(func(enabled):
  if enabled:layout.hold_enemy_phase=true
  else:
   layout.erase("hold_enemy_phase");layout.erase("hold_enemy_phases")
   hold_length.set_value_no_signal(1)
  defense_controls.visible=hold.visible and enabled
  changed())
 var limit=spin(int(layout.turn_limit),1,99,func(value):layout.turn_limit=value;changed())
 limit.name="EditorPhaseLimit"
 var objective=choice(Draft.OBJECTIVES,layout.objective,Callable())
 objective.name="EditorObjective"
 objective.set_item_text(Draft.OBJECTIVES.find("defend"),"Defend a position")
 field_label(parameters,"Objective",objective)
 var limit_label=field_label(parameters,"Phase limit",limit)
 limit.visible=layout.objective in ["survive","defend"];limit_label.visible=limit.visible
 objective.item_selected.connect(func(index):
  var value=objective.get_item_metadata(index)
  layout.objective=value;hold.visible=value=="seize"
  defense_controls.visible=hold.visible and hold.button_pressed
  limit.visible=value in ["survive","defend"];limit_label.visible=limit.visible
  grid.marks=draft.valley_marks(selected);refresh_linked_standards();show_brush_options();changed())
 var environment_controls=HBoxContainer.new();environment_controls.add_theme_constant_override("separation",8)
 var environment=choice(Draft.ENVIRONMENTS,layout.environment,func(value):layout.environment=value;changed())
 environment.clip_text=true;environment.fit_to_longest_item=false
 environment.size_flags_horizontal=SIZE_EXPAND_FILL
 environment_controls.add_child(environment)
 var arena=action(environment_controls,"Preview arena",func():arena_preview_requested.emit(selected,grid.cursor,false))
 arena.name="EditorPreviewArena";arena.size_flags_horizontal=SIZE_FILL
 arena.tooltip_text="Show the close-up scenery for the highlighted tile."
 field_label(parameters,"Environment",environment_controls)
 var setting=choice(Draft.FIELD_SETTINGS,layout.get("field_setting","standard"),func(value):
  if value=="standard":layout.erase("field_setting")
  else:layout.field_setting=value
  if value=="storybook" and layout.has("flood"):layout.flood.erase("current")
  changed()
  if layout.has("flood"):rebuild())
 var scenery_names={"charter_steps":"Charter Steps","measures_court":"House of Measures","mill_gate":"The Unlocked Mill","scribe_close":"Scribe’s Close","storybook":"Storybook folio"}
 for index in setting.item_count:
  var field: String=setting.get_item_metadata(index)
  setting.set_item_text(index,scenery_names.get(field,field.capitalize()))
 field_label(parameters,"Map scenery",setting)
 var fog=CheckButton.new();fog.name="EditorFogOfWar";fog.text="Support fog of war";fog.button_pressed=layout.get("fog_enabled",false)
 fog.tooltip_text="Fog covers this battlefield when Fog and scouting is enabled."
 fog.visible=not war_table;panel.add_child(fog)
 fog.toggled.connect(func(enabled):
  if enabled:layout.fog_enabled=true
  else:layout.erase("fog_enabled")
  changed())
 var footing=CheckButton.new();footing.name="EditorIndoorDismount";footing.text="Riders fight on foot";footing.button_pressed=layout.get("force_dismount",false)
 footing.tooltip_text="With Indoor dismount enabled, both armies leave their horses outside."
 footing.visible=not war_table;panel.add_child(footing)
 footing.toggled.connect(func(enabled):
  if enabled:layout.force_dismount=true
  else:layout.erase("force_dismount")
  changed())
 var visibility=Draft.Rules.Fog
 base_sight=spin(int(layout.get("fog_range",visibility.DEFAULT_SIGHT)),visibility.MIN_SIGHT,visibility.MAX_SIGHT,func(value):
  if value==visibility.DEFAULT_SIGHT:layout.erase("fog_range")
  else:layout.fog_range=int(value)
  changed())
 base_sight.name="EditorBaseSight"
 base_sight.suffix="tiles"
 base_sight.tooltip_text="Standing allies scout this far. Rangers see two tiles farther."
 base_sight_label=field_label(parameters,"Base sight",base_sight)
 field_label(parameters,"Lighting",build_lighting_controls(layout))
 var score_controls=HBoxContainer.new();score_controls.add_theme_constant_override("separation",8)
 var theme=choice(draft.music_ids,layout.score_theme,func(value):layout.score_theme=value;changed())
 theme.name="EditorScoreTheme";theme.size_flags_horizontal=SIZE_EXPAND_FILL;score_controls.add_child(theme)
 var listen=action(score_controls,"Preview score",func():score_preview_requested.emit(layout.score_theme))
 listen.name="EditorPreviewScore";listen.size_flags_horizontal=SIZE_FILL
 field_label(parameters,"Score",score_controls)
 var width=spin(layout.map[0].length(),Draft.MIN_BOARD.x,Draft.MAX_BOARD.x,Callable())
 var height=spin(layout.map.size(),Draft.MIN_BOARD.y,Draft.MAX_BOARD.y,Callable())
 width.name="EditorMapWidth";height.name="EditorMapHeight"
 if war_table:
  var reveal=action(panel,"Preview atlas reveal",func():reveal_preview_requested.emit())
  reveal.name="EditorPreviewReveal"
  reveal.tooltip_text="Watch the current chart become the battlefield and return to this draft."
 field_label(parameters,"Width",width);field_label(parameters,"Height",height)
 panel.add_child(hold)
 panel.add_child(defense_controls)
 build_dispatch_controls(panel,layout)
 build_evacuation_controls(panel,layout)
 build_flood_controls(panel,layout)
 build_rain_controls(panel,layout)
 build_snow_controls(panel,layout)
 build_crosswind_controls(panel,layout)
 build_nightfall_controls(panel,layout)
 action(panel,"Resize map",func():
  var dimensions=Vector2i(width.value,height.value)
  var current=grid.board_size()
  if dimensions==current:return
  if dimensions.x<current.x or dimensions.y<current.y:show_crop_preview(dimensions)
  else:apply_map_resize(dimensions)).name="EditorResizeMap"
 var tools=row(panel)
 var available=TOOLS.slice(0,REVEAL_ORIGIN)
 available.append(TOOLS[TILE_EVENTS])
 available.append_array([TOOLS[COPY_TERRAIN],TOOLS[PASTE_TERRAIN]])
 if war_table:available.append(TOOLS[REVEAL_ORIGIN])
 else:
  if layout.has("flood"):available.append(TOOLS[FLOODPLAIN])
  available.append(TOOLS[RIDGE])
  if layout.has("snow"):available.append(TOOLS[SNOWDRIFT])
 if TOOLS[brush] not in available:brush=0
 var mode=choice(available,TOOLS[brush],func(value):
  brush=TOOLS.find(value)
  show_brush_options()
  if brush in [COPY_TERRAIN,PASTE_TERRAIN]:grid.grab_focus())
 brush_picker=mode
 mode.name="EditorBrush";tools.add_child(mode)
 terrain_stamp_controls=row(tools)
 var rotate=action(terrain_stamp_controls,"Rotate 90°",rotate_terrain_stamp)
 rotate.name="EditorRotateTerrainStamp"
 rotate.tooltip_text="Turn the copied tiles clockwise."
 var mirror=action(terrain_stamp_controls,"Flip horizontally",mirror_terrain_stamp)
 mirror.name="EditorMirrorTerrainStamp"
 mirror.tooltip_text="Reverse the copied tiles from left to right."
 for index in mode.item_count:
  if mode.get_item_metadata(index)==TOOLS[FLOODPLAIN]:mode.set_item_text(index,"Hazard tiles")
 var terrains=Draft.Rules.TERRAIN_PROFILES.keys()
 terrain_choice=OptionButton.new();terrain_choice.name="EditorTerrain";terrain_choice.custom_minimum_size.y=42;tools.add_child(terrain_choice)
 for tile in terrains:
  terrain_choice.add_item(Draft.Rules.TERRAIN_PROFILES[tile].name)
  terrain_choice.set_item_metadata(terrain_choice.item_count-1,tile)
 terrain_choice.item_selected.connect(func(_index):preview_terrain_fill(grid.pointer_tile))
 fill_terrain=CheckButton.new();fill_terrain.name="EditorTerrainFill";fill_terrain.text="Fill connected area"
 fill_terrain.button_pressed=fill_connected;tools.add_child(fill_terrain)
 fill_terrain.toggled.connect(func(value):
  fill_connected=value
  if brush==0:
   grid.paint_on_drag=not value
   grid.connect_terrain_strokes=not value
   grid_help.text=BRUSH_HINT
   preview_terrain_fill(grid.pointer_tile))
 job_choice=choice(draft.templates.classes.keys(),"Vanguard",Callable());tools.add_child(job_choice)
 ai_choice=choice(Draft.STRATEGIES,"pursue",Callable());tools.add_child(ai_choice)
 ai_choice.set_item_text(Draft.STRATEGIES.find("retake"),"Retake primary standard")
 enemy_name=line_edit("","Enemy name",80,Callable());tools.add_child(enemy_name)
 var history=row(panel)
 undo_terrain=action(history,"Undo terrain",func():step_terrain(false));undo_terrain.name="EditorUndoTerrain"
 redo_terrain=action(history,"Redo terrain",func():step_terrain(true));redo_terrain.name="EditorRedoTerrain"
 action(history,"Edit terrain rows",show_terrain_rows).name="EditorEditTerrainRows"
 update_terrain_history()
 grid_help=heading(panel,"",15)
 placement_hint=heading(panel,"",15);placement_hint.name="EditorMovePlacementStatus"
 grid=Grid.new();grid.name="EditorGrid"
 var view_controls=row(panel)
 add_grid_navigation(view_controls,grid)
 var overview=action(view_controls,"Map overview",Callable())
 overview.name="EditorMapOverview"
 overview.tooltip_text="Find another part of the map at the current zoom."
 overview.pressed.connect(show_map_overview.bind(overview))
 sight_preview_button=CheckButton.new()
 sight_preview_button.name="EditorStartingSight";sight_preview_button.text="Starting sight"
 sight_preview_button.tooltip_text="Preview the playtest company’s opening sight when fog is on."
 sight_preview_button.button_pressed=sight_preview_enabled
 view_controls.add_child(sight_preview_button)
 sight_preview_button.toggled.connect(func(enabled):
  sight_preview_enabled=enabled
  if enabled:
   enemy_sight_enabled=false;enemy_sight_button.set_pressed_no_signal(false)
  validation())
 enemy_sight_button=CheckButton.new()
 enemy_sight_button.name="EditorEnemySight";enemy_sight_button.text="Enemy sight"
 enemy_sight_button.tooltip_text="Mark squares the enemy starting formation can see."
 enemy_sight_button.button_pressed=enemy_sight_enabled
 view_controls.add_child(enemy_sight_button)
 enemy_sight_button.toggled.connect(func(enabled):
  enemy_sight_enabled=enabled
  if enabled:
   sight_preview_enabled=false;sight_preview_button.set_pressed_no_signal(false)
  validation())
 var coverage_controls=row(panel)
 var signal_row=row(coverage_controls)
 signal_row.size_flags_horizontal=SIZE_EXPAND_FILL
 signal_coverage_picker=OptionButton.new();signal_coverage_picker.name="EditorSignalCoverage"
 signal_coverage_picker.custom_minimum_size.y=42
 signal_coverage_picker.fit_to_longest_item=false;signal_coverage_picker.clip_text=true
 signal_coverage_picker.tooltip_text="Preview which tiles a permanent signal will reveal after an ally lights it."
 signal_coverage_options=[]
 field_label(signal_row,"Signal coverage",signal_coverage_picker)
 signal_coverage_count=heading(signal_row,"",15,false)
 signal_coverage_count.size_flags_vertical=SIZE_SHRINK_CENTER
 signal_coverage_picker.item_selected.connect(func(index):
  signal_coverage_id=signal_coverage_picker.get_item_metadata(index)
  refresh_signal_coverage())
 sight_weather_row=row(coverage_controls)
 var weather_turn=spin(sight_weather_turn,1,99,func(turn):
  sight_weather_turn=int(turn);refresh_starting_sight(not play_buttons[1].disabled))
 weather_turn.name="EditorEnemySightTurn"
 weather_turn.tooltip_text="Apply the scheduled weather for this turn to the starting placements."
 field_label(sight_weather_row,"Sight on turn",weather_turn)
 var ink_row=row(panel)
 ink_access_button=CheckButton.new();ink_access_button.name="EditorInkAccess"
 ink_access_button.text="Ink well access";ink_access_button.button_pressed=ink_access_enabled
 ink_access_button.tooltip_text="Teal wells are reachable at deployment. Gold wells require an ink road. Red wells lack an approach or a valid crossing."
 ink_row.add_child(ink_access_button)
 ink_access_count=heading(ink_row,"",15,false)
 ink_access_count.size_flags_horizontal=SIZE_EXPAND_FILL
 ink_access_count.size_flags_vertical=SIZE_SHRINK_CENTER
 ink_access_count.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
 ink_access_button.toggled.connect(func(value):ink_access_enabled=value;refresh_ink_access())
 var route_row=row(panel)
 var route_profiles=["Off"]+draft.templates.classes.keys()+["Reedwing"]
 deployment_route_picker=choice(route_profiles,deployment_route_profile,func(profile):
  deployment_route_profile=profile
  refresh_deployment_routes(not play_buttons[1].disabled))
 deployment_route_picker.name="EditorDeploymentRoutes"
 deployment_route_picker.clip_text=true;deployment_route_picker.fit_to_longest_item=false
 deployment_route_picker.tooltip_text="Show terrain routes from the nearest deployment slot at the start of the chapter."
 field_label(route_row,"Deployment Routes",deployment_route_picker)
 deployment_approach_row=row(panel)
 deployment_approach_picker=OptionButton.new()
 deployment_approach_picker.name="EditorDeploymentApproach"
 deployment_approach_picker.custom_minimum_size.y=42
 deployment_approach_picker.clip_text=true;deployment_approach_picker.fit_to_longest_item=false
 deployment_approach_picker.tooltip_text="Preview the selected approach as if its opening story condition were met."
 deployment_approach_picker.item_selected.connect(func(index):
  deployment_approach_condition=deployment_approach_picker.get_item_metadata(index)
  refresh_deployment_routes(not play_buttons[1].disabled))
 field_label(deployment_approach_row,"Starting Approach",deployment_approach_picker)
 deployment_approach_row.hide()
 deployment_route_legend=heading(panel,"",15)
 deployment_route_legend.name="EditorDeploymentRouteLegend"
 deployment_route_legend.visible=false
 var ink_road_row=row(panel)
 ink_road_picker=OptionButton.new();ink_road_picker.name="EditorInkRoadPreview"
 ink_road_picker.custom_minimum_size.y=42
 ink_road_picker.clip_text=true;ink_road_picker.fit_to_longest_item=false
 ink_road_options=[]
 crossing_preview_label=field_label(ink_road_row,"Ink Road Preview",ink_road_picker)
 ink_road_summary=heading(panel,"",15);ink_road_summary.name="EditorInkRoadSummary"
 ink_road_picker.item_selected.connect(func(index):
  ink_road_id=ink_road_picker.get_item_metadata(index)
  refresh_ink_road()
  if grid.ink_road.is_empty():return
  grid.cursor=grid.ink_road.back().clamp(Vector2i.ZERO,grid.board_size()-Vector2i.ONE)
  grid.keep_cursor_visible()
  grid.tile_inspected.emit(grid.cursor))
 panel.add_child(grid)
 grid.configure(layout,draft.valley_marks(selected),draft.route_texture() if war_table else null)
 refresh_linked_standards()
 refresh_tile_scene_markers()
 grid.stroke_started.connect(func():terrain_changed=false)
 grid.terrain_step_requested.connect(step_terrain)
 grid.placement_canceled.connect(func():
  if brush in [COPY_TERRAIN,PASTE_TERRAIN]:cancel_terrain_area()
  else:clear_placement_selection())
 grid.tile_edited.connect(edit_tile)
 grid.terrain_segment_edited.connect(paint_terrain_segment)
 var inspected=heading(panel,"",15)
 inspected.name="EditorAtlasTile" if war_table else "EditorBattleTile"
 var show_tile=func(point):
  var terrain_name=Draft.Rules.TERRAIN_PROFILES[grid.terrain_at(point)].name
  var site=grid.marks.get(point,{}).get("place","")
  inspected.text="%d, %d · %s"%[point.x,point.y,terrain_name]
  if not site.is_empty():inspected.text+=" · "+site
  inspected.visible=grid.deployment_costs.is_empty()
  if not inspected.visible:
   var cost=int(grid.deployment_costs.get(point,-1))
   if cost==0:
    var slot=grid.deployment_preview_slots.map(Draft.Rules.Winch.point).find(point)+1
    inspected.text+=" · Deployment slot %d"%slot
   elif cost>0:inspected.text+=" · %d movement from deployment"%cost
   else:inspected.text+=" · No route from deployment"
   deployment_route_legend.text=deployment_route_summary+" · "+inspected.text
 grid.tile_inspected.connect(show_tile)
 grid.tile_inspected.connect(preview_terrain_area)
 grid.tile_inspected.connect(preview_terrain_fill)
 grid.pointer_left_tiles.connect(func():
  hide_terrain_stamp()
  preview_terrain_fill(Vector2i(-1,-1)))
 grid.focus_entered.connect(func():preview_terrain_fill(grid.cursor))
 show_tile.call(grid.cursor)
 show_brush_options()

func add_grid_navigation(controls: HBoxContainer,board: Control):
 action(controls,"Zoom out",func():board.change_zoom(-1)).tooltip_text="Press − on the grid to zoom out."
 action(controls,"Fit map",board.fit_map).tooltip_text="Press 0 on the grid to show the whole map."
 action(controls,"Zoom in",func():board.change_zoom(1)).tooltip_text="Press + on the grid, or hold Shift and scroll to zoom at the pointer. Middle-drag to pan."

func build_flood_controls(panel: VBoxContainer,layout: Dictionary):
 if layout.presentation=="valley_table":return
 var toggle=CheckButton.new();toggle.name="EditorFlood";toggle.text="Schedule a field hazard"
 toggle.button_pressed=layout.has("flood");panel.add_child(toggle)
 toggle.toggled.connect(func(enabled):
  if enabled:
   layout.flood={"first":2,"interval":3,"damage":6,"tiles":[]};brush=FLOODPLAIN
  else:layout.erase("flood")
  changed();rebuild())
 if not layout.has("flood"):return
 var form=GridContainer.new();form.columns=2;panel.add_child(form)
 var flood=layout.flood
 var kind=OptionButton.new();kind.name="EditorHazardKind";kind.custom_minimum_size.y=42
 kind.add_item("Ink tide" if layout.get("field_setting","")=="storybook" else "Flood surge");kind.add_item("Steam vent")
 kind.select(1 if flood.get("kind","water")=="steam" else 0)
 kind.item_selected.connect(func(index):
  if index==1:
   flood.kind="steam";flood.erase("current")
  else:flood.erase("kind")
  changed();rebuild())
 field_label(form,"Hazard",kind)
 field_label(form,"First enemy phase",spin(flood.first,1,99,func(value):flood.first=int(value);changed()))
 field_label(form,"Phases between bursts",spin(flood.interval,1,9,func(value):flood.interval=int(value);changed()))
 field_label(form,"HP lost per burst",spin(flood.damage,1,20,func(value):flood.damage=int(value);changed()))
 if not Draft.Rules.Flood.is_steam(layout) and not Draft.Rules.Flood.is_ink(layout):
  var flow=choice([""]+Draft.Rules.Flood.CURRENTS.keys(),flood.get("current",""),func(value):
   if value.is_empty():flood.erase("current")
   else:flood.current=value
   grid.queue_redraw();changed())
  flow.name="EditorFloodCurrent"
  flow.set_item_text(0,"Still water")
  for index in range(1,flow.item_count):flow.set_item_text(index,flow.get_item_text(index).capitalize())
  flow.tooltip_text="An open landing lets the water carry a grounded fighter one tile at the end of the enemy phase."
  field_label(form,"Current direction",flow)
 var stop=OptionButton.new();stop.name="EditorFloodStop";stop.custom_minimum_size.y=42
 stop.add_item("No tile scene");stop.set_item_metadata(0,"")
 for scene in layout.get("site_scenes",[]):
  var index=stop.item_count
  stop.add_item(scene.id.capitalize()+" · "+tile_scene_label(scene));stop.set_item_metadata(index,scene.id)
  if scene.id==flood.get("stop_scene",""):stop.select(index)
 stop.item_selected.connect(func(index):
  var scene_id=stop.get_item_metadata(index)
  if scene_id.is_empty():flood.erase("stop_scene")
  else:flood.stop_scene=scene_id
  changed())
 field_label(form,"Stop hazard after",stop)

func build_rain_controls(panel: VBoxContainer,layout: Dictionary):
 if layout.presentation=="valley_table" or layout.has("snow"):return
 var toggle=CheckButton.new();toggle.name="EditorForecastRain";toggle.text="Schedule rain"
 toggle.button_pressed=layout.has("rain");panel.add_child(toggle)
 toggle.tooltip_text="With Forecast rain enabled, plain ground costs two movement during the schedule."
 toggle.toggled.connect(func(enabled):
  if enabled:layout.rain={"first":2,"length":2}
  else:layout.erase("rain")
  changed();rebuild())
 if not layout.has("rain"):return
 var form=GridContainer.new();form.columns=2;panel.add_child(form)
 var rain=layout.rain
 var first_turn=spin(rain.first,1,99,func(value):rain.first=int(value);changed())
 first_turn.name="EditorFirstRain";field_label(form,"First rainy turn",first_turn)
 var duration=spin(rain.length,1,6,func(value):rain.length=int(value);changed())
 duration.name="EditorRainLength";field_label(form,"Turns of rain",duration)
 add_weather_sight_control(panel,rain,"Rain shortens scouting range","EditorStormSight")

func build_snow_controls(panel: VBoxContainer,layout: Dictionary):
 if layout.presentation=="valley_table" or layout.has("rain"):return
 var toggle=CheckButton.new();toggle.name="EditorForecastSnow";toggle.text="Schedule snowdrifts"
 toggle.button_pressed=layout.has("snow");panel.add_child(toggle)
 toggle.toggled.connect(func(enabled):
  if enabled:
   layout.snow={"first":2,"length":3,"tiles":[]};brush=SNOWDRIFT
  else:layout.erase("snow")
  changed();rebuild())
 if not layout.has("snow"):return
 var snow=layout.snow
 var form=GridContainer.new();form.columns=2;panel.add_child(form)
 var first=spin(snow.first,1,99,func(value):snow.first=int(value);changed())
 first.name="EditorFirstSnow";field_label(form,"First snowy turn",first)
 var duration=spin(snow.length,1,6,func(value):snow.length=int(value);changed())
 duration.name="EditorSnowLength";field_label(form,"Turns of snow",duration)
 var guide=line_edit(snow.get("brief",""),"Optional route advice",360,func(value):
  if value.strip_edges().is_empty():snow.erase("brief")
  else:snow.brief=value
  changed())
 guide.name="EditorSnowBrief";field_label(form,"Briefing note",guide)
 add_weather_sight_control(panel,snow,"Snow shortens scouting range","EditorSnowSight")

func build_crosswind_controls(panel: VBoxContainer,layout: Dictionary):
 if layout.presentation=="valley_table":return
 var toggle=CheckButton.new();toggle.name="EditorScheduleCrosswinds";toggle.text="Schedule crosswinds"
 toggle.button_pressed=layout.has("crosswinds");panel.add_child(toggle)
 toggle.toggled.connect(func(enabled):
  if enabled:layout.crosswinds={"first":2,"length":2,"area":[1,1,2,2]}
  else:layout.erase("crosswinds")
  changed();rebuild())
 if not layout.has("crosswinds"):return
 var wind=layout.crosswinds
 var form=GridContainer.new();form.columns=2;panel.add_child(form)
 var first=spin(wind.first,1,99,func(value):wind.first=int(value);changed())
 first.name="EditorFirstCrosswind";field_label(form,"First windy turn",first)
 var length=spin(wind.length,1,6,func(value):wind.length=int(value);changed())
 length.name="EditorCrosswindLength";field_label(form,"Windy turns",length)
 var dimensions=Vector2i(layout.map[0].length(),layout.map.size())
 var labels=["Wind column","Wind row","Wind width","Wind height"]
 var limits=[dimensions.x-1,dimensions.y-1,dimensions.x,dimensions.y]
 for index in 4:
  var control=spin(wind.area[index],0 if index<2 else 1,limits[index],func(value):
   wind.area[index]=int(value)
   if is_instance_valid(grid):grid.queue_redraw()
   changed())
  control.name="EditorCrosswindArea%d"%index
  field_label(form,labels[index],control)
 var shelter=OptionButton.new();shelter.name="EditorCrosswindWindbreak";shelter.custom_minimum_size.y=42
 shelter.add_item("No windbreak");shelter.set_item_metadata(0,"")
 for site in Draft.Rules.Crosswinds.windbreak_sites(layout):
  var index=shelter.item_count
  shelter.add_item(tile_scene_label(site));shelter.set_item_metadata(index,site.id)
  if site.id==wind.get("windbreak",""):shelter.select(index)
 shelter.item_selected.connect(func(index):
  var site=shelter.get_item_metadata(index)
  if site.is_empty():wind.erase("windbreak")
  else:wind.windbreak=site
  changed())
 shelter.tooltip_text="A grounded ally can finish an action here to shelter the wind area for the rest of the battle."
 field_label(form,"Windbreak",shelter)

func build_nightfall_controls(panel: VBoxContainer,layout: Dictionary):
 if layout.presentation=="valley_table":return
 var toggle=CheckButton.new();toggle.name="EditorScheduleNightfall";toggle.text="Schedule nightfall"
 toggle.button_pressed=layout.has("nightfall_turn");panel.add_child(toggle)
 toggle.tooltip_text="Enable Nightfall and Fog and scouting in Rules to use this schedule."
 toggle.toggled.connect(func(enabled):
  if enabled:layout.nightfall_turn=4
  else:layout.erase("nightfall_turn")
  changed();rebuild())
 if not layout.has("nightfall_turn"):return
 var first=spin(layout.nightfall_turn,2,99,func(value):layout.nightfall_turn=int(value);changed())
 first.name="EditorNightfallTurn";field_label(row(panel),"First night turn",first)

func add_weather_sight_control(panel: VBoxContainer,schedule: Dictionary,label: String,control_name: String):
 var shroud=CheckButton.new();shroud.name=control_name;shroud.text=label
 shroud.button_pressed=schedule.get("shrouds_sight",false);panel.add_child(shroud)
 shroud.tooltip_text="With fog active, each scout sees one tile less during the storm. Signal lamps and staff light keep their range."
 shroud.toggled.connect(func(enabled):
  if enabled:schedule.shrouds_sight=true
  else:schedule.erase("shrouds_sight")
  changed())

func build_dispatch_controls(panel: VBoxContainer,layout: Dictionary):
 var toggle=CheckButton.new();toggle.name="EditorDispatch";toggle.text="Add a dispatch"
 toggle.button_pressed=layout.has("dispatch");panel.add_child(toggle)
 toggle.toggled.connect(func(enabled):
  if enabled:
   var landing=layout.deployment_positions[0].duplicate() if not layout.deployment_positions.is_empty() else [0,0]
   layout.dispatch={"name":"sealed orders","destination":landing}
  else:layout.erase("dispatch")
  changed();rebuild())
 if not layout.has("dispatch"):return
 heading(panel,"Enable Courier objectives in Rules to use this dispatch.",16)
 var optional=CheckButton.new();optional.name="EditorOptionalDispatch";optional.text="Optional delivery"
 optional.button_pressed=layout.dispatch.get("optional",false);panel.add_child(optional)
 optional.tooltip_text="The chapter keeps its primary objective and records the delivery for later story consequences."
 optional.toggled.connect(func(enabled):
  if enabled:layout.dispatch.optional=true
  else:layout.dispatch.erase("optional")
  changed())
 var separate=CheckButton.new();separate.name="EditorSeparateDispatchPickup";separate.text="Separate pickup tile"
 separate.button_pressed=layout.dispatch.has("pickup");panel.add_child(separate)
 separate.toggled.connect(func(enabled):
  if enabled:layout.dispatch.pickup=layout.objective_position.duplicate()
  else:layout.dispatch.erase("pickup")
  changed();rebuild())
 var form=GridContainer.new();form.columns=2;panel.add_child(form)
 var title=line_edit(layout.dispatch.name,"Dispatch name",45,func(value):layout.dispatch.name=value;changed())
 field_label(form,"Dispatch",title)
 if layout.dispatch.has("pickup"):field_label(form,"Pickup",dispatch_point_controls(layout,"pickup"))
 field_label(form,"Receiving station",dispatch_point_controls(layout,"destination"))

func dispatch_point_controls(layout: Dictionary,key: String) -> HBoxContainer:
 var coordinates=HBoxContainer.new()
 for axis in 2:
  var span=layout.map[0].length() if axis==0 else layout.map.size()
  var value=spin(layout.dispatch[key][axis],0,span-1,func(number):
   layout.dispatch[key][axis]=int(number);grid.queue_redraw();changed())
  value.prefix="X " if axis==0 else "Y "
  coordinates.add_child(value)
 return coordinates

func build_evacuation_controls(panel: VBoxContainer,layout: Dictionary):
 if layout.objective!="rout" and not layout.has("exits"):return
 heading(panel,"Evacuation routes",19)
 var exits=layout.get("exits",[])
 for index in exits.size():
  var gate=exits[index]
  var form=HBoxContainer.new();panel.add_child(form)
  var title=line_edit(gate.name,"Exit name",45,func(value):gate.name=value;changed())
  title.size_flags_horizontal=SIZE_EXPAND_FILL;form.add_child(title)
  for axis in 2:
   var bound=layout.map[0].length() if axis==0 else layout.map.size()
   var coordinate=spin(gate.position[axis],0,bound-1,func(value):gate.position[axis]=int(value);grid.queue_redraw();changed())
   coordinate.prefix="X " if axis==0 else "Y ";form.add_child(coordinate)
  action(form,"Remove",func():
   exits.remove_at(index)
   if exits.is_empty():layout.erase("exits")
   changed();rebuild())
 action(panel,"Add an edge exit",func():
  var number=1
  while exits.any(func(gate):return gate.id=="exit_"+str(number)):number+=1
  var position=[0,0]
  for x in layout.map[0].length():
   if draft.walkable(layout,[x,0]) and not exits.any(func(gate):return gate.position==[x,0]):
    position=[x,0];break
  exits.append({"id":"exit_"+str(number),"name":"Passage "+str(number),"position":position})
  layout.exits=exits;changed();rebuild(),exits.size()>=4 or layout.has("dispatch") or layout.presentation=="valley_table" or layout.objective!="rout")

func build_lighting_controls(layout: Dictionary) -> VBoxContainer:
 var group=VBoxContainer.new()
 var toggle=CheckButton.new();toggle.name="EditorLightingOverride"
 toggle.text="Customize chapter lighting"
 var authored=layout.get("lighting",{})
 toggle.button_pressed=authored is Dictionary and not authored.is_empty()
 group.add_child(toggle)
 var fields=GridContainer.new();fields.columns=2
 fields.name="EditorLightingFields";fields.visible=toggle.button_pressed
 fields.add_theme_constant_override("h_separation",8)
 fields.add_theme_constant_override("v_separation",4)
 group.add_child(fields)
 var current_palette=func(overrides):
  var theme="valley_table" if layout.presentation=="valley_table" else layout.environment
  return BattlefieldLighting.resolve(theme,layout.get("field_setting","standard"),overrides)
 var current=current_palette.call(authored)
 var colors={}
 var amounts={}
 for key in BattlefieldLighting.COLOR_FIELDS:
  var field=ColorPickerButton.new();field.name="EditorLighting_"+key
  field.edit_alpha=false;field.color=Color(current[key])
  field.custom_minimum_size.y=42
  field.color_changed.connect(func(value):
   layout.lighting[key]=value.to_html(false)
   dirty=true)
  field.popup_closed.connect(changed)
  colors[key]=field
  field_label(fields,BattlefieldLighting.COLOR_FIELDS[key],field)
 for key in BattlefieldLighting.NUMBER_FIELDS:
  var details=BattlefieldLighting.NUMBER_FIELDS[key]
  var field=SpinBox.new();field.name="EditorLighting_"+key
  field.max_value=details.limit;field.step=.01;field.value=current[key]
  field.custom_minimum_size.y=42
  field.value_changed.connect(func(value):
   layout.lighting[key]=value;changed())
  amounts[key]=field
  field_label(fields,details.title,field)
 toggle.toggled.connect(func(enabled):
  fields.visible=enabled
  if enabled:
   var values=current_palette.call(null).duplicate()
   layout.lighting=values
   for key in colors:colors[key].color=Color(values[key])
   for key in amounts:amounts[key].set_value_no_signal(values[key])
  else:layout.erase("lighting")
  changed())
 return group

func show_brush_options():
 var enemy=brush in [2,3]
 terrain_stamp_controls.visible=brush==PASTE_TERRAIN and not terrain_clip.is_empty()
 terrain_choice.visible=brush==0
 fill_terrain.visible=brush==0
 job_choice.visible=enemy;ai_choice.visible=enemy;enemy_name.visible=enemy
 placement_hint.visible=brush in [MOVE_PLACEMENT,COPY_PLACEMENT]
 grid_help.visible=not placement_hint.visible
 grid_help.text=BRUSH_HINT
 if brush==OBJECTIVE_PLACEMENT and level().objective=="defend":
  grid_help.text="Choose the tile to defend. An enemy occupying it ends the battle."
 if brush==FLOODPLAIN:
  grid_help.text="Paint the tiles reached by the hazard. Right-click or Backspace erases them."
 if brush==RIDGE:
  grid_help.text="Mark high ground on plain, path, or hill. Right-click or Backspace erases it."
 if brush==SNOWDRIFT:
  grid_help.text="Mark snowdrifts on plain, hill, or forest. Right-click or Backspace erases them."
 if brush==EXTRA_STANDARD:
  grid_help.text="Place an extra standard. Right-click or Backspace removes it." if level().objective=="seize" else "Choose the seize objective to place standards."
 if brush==REVEAL_ORIGIN:
  var mark=Draft.Valley.survey_mark(Draft.Valley.reveal_origin(level()))
  grid_help.text="The grid reveals from %s. Choose a tile to move the origin. Right-click or press Backspace to restore the default."%mark
 if brush==TILE_EVENTS:
  grid_help.text="Choose a tile to edit its event or add one at that position."
 if brush==COPY_TERRAIN:
  grid_help.text="Choose the first corner of the terrain area."
 if brush==PASTE_TERRAIN:
  grid_help.text="Copy a terrain area first." if terrain_clip.is_empty() else "Choose the upper-left tile for the copied terrain."
 grid.show_reveal_origin=brush==REVEAL_ORIGIN
 grid.terrain_area_active=brush in [COPY_TERRAIN,PASTE_TERRAIN]
 grid.paint_on_drag=not placement_hint.visible and brush not in [EXTRA_STANDARD,REVEAL_ORIGIN,TILE_EVENTS,COPY_TERRAIN,PASTE_TERRAIN] and (brush!=0 or not fill_connected)
 grid.connect_terrain_strokes=brush==0 and not fill_connected
 terrain_anchor=Vector2i(-1,-1)
 grid.terrain_region=Rect2i()
 grid.terrain_stamp.assign(terrain_clip if brush==PASTE_TERRAIN else [])
 preview_terrain_area(grid.cursor)
 preview_terrain_fill(grid.pointer_tile)
 clear_placement_selection()

func rotate_terrain_stamp():
 var turned: Array[String]=[]
 for x in terrain_clip[0].length():
  var row=""
  for y in range(terrain_clip.size()-1,-1,-1):
   row+=terrain_clip[y][x]
  turned.append(row)
 terrain_clip=turned
 show_brush_options()

func mirror_terrain_stamp():
 for y in terrain_clip.size():
  terrain_clip[y]=terrain_clip[y].reverse()
 show_brush_options()

func preview_terrain_area(point: Vector2i):
 if brush==COPY_TERRAIN and terrain_anchor.x>=0:
  grid.terrain_region=Rect2i(terrain_anchor.min(point),(point-terrain_anchor).abs()+Vector2i.ONE)
 elif brush==PASTE_TERRAIN and not terrain_clip.is_empty():
  var dimensions=Vector2i(terrain_clip[0].length(),terrain_clip.size())
  grid.terrain_region=Rect2i(point,dimensions)
  var fits=Rect2i(Vector2i.ZERO,grid.board_size()).encloses(grid.terrain_region)
  grid_help.text="Place %d × %d terrain tiles."%[dimensions.x,dimensions.y] if fits else "Move the area inside the map edges."
 else:return
 grid.queue_redraw()

func hide_terrain_stamp():
 if brush!=PASTE_TERRAIN:return
 grid.terrain_region=Rect2i()
 grid.queue_redraw()

func preview_terrain_fill(point: Vector2i):
 if brush!=0 or not fill_connected:
  grid.show_terrain_fill({},"")
  return
 var symbol: String=terrain_choice.get_selected_metadata()
 var target: String=Draft.Rules.TERRAIN_PROFILES[symbol].name
 if not Rect2i(Vector2i.ZERO,grid.board_size()).has_point(point):
  grid.show_terrain_fill({},"")
  grid_help.text="Point to a tile or use the arrow keys to preview a fill."
  return
 var tiles=Draft.terrain_fill_tiles(level(),point,symbol,grid.marks)
 grid.show_terrain_fill(tiles,symbol)
 if grid.marks.has(point):
  grid_help.text="Inherited route tiles keep their terrain."
 elif tiles.is_empty():
  grid_help.text="This area is already %s."%target
 else:
  var original: String=Draft.Rules.TERRAIN_PROFILES[grid.terrain_at(point)].name
  var noun="tile" if tiles.size()==1 else "tiles"
  grid_help.text="Replace %d %s %s with %s."%[tiles.size(),original,noun,target]

func cancel_terrain_area():
 brush=0
 brush_picker.select(0)
 show_brush_options()

func edit_terrain_area(point: Vector2i,erase: bool):
 if erase:
  cancel_terrain_area()
  return
 if brush==COPY_TERRAIN:
  if terrain_anchor.x<0:
   terrain_anchor=point
   grid_help.text="Choose the opposite corner."
   preview_terrain_area(point)
   return
  preview_terrain_area(point)
  var dimensions: Vector2i=grid.terrain_region.size
  terrain_clip=Draft.copy_terrain_area(level(),grid.terrain_region)
  terrain_anchor=Vector2i(-1,-1)
  grid_help.text="Copied %d × %d tiles. Choose Paste terrain area to place them."%[dimensions.x,dimensions.y]
  return
 if draft.paste_terrain_area(selected,point,terrain_clip,grid.marks):
  update_terrain_history()
  grid.queue_redraw()
  changed()

func clear_placement_selection():
 grid.marked_placement=Vector2i(-1,-1)
 placement_hint.text="Select a deployment tile or enemy to copy." if brush==COPY_PLACEMENT else "Select a deployment tile or enemy to move it."
 grid.queue_redraw()

func use_placement_tool(point: Vector2i,erase: bool):
 if erase or grid.marked_placement==point:
  clear_placement_selection();return
 if grid.marked_placement.x<0:
  if Draft.placement_at(level(),point).is_empty():return
  grid.marked_placement=point
  placement_hint.text="Choose an empty passable tile for the copy." if brush==COPY_PLACEMENT else "Choose an empty tile or a placement to swap."
  grid.queue_redraw();return
 if brush==COPY_PLACEMENT:
  var issue=draft.copy_placement(selected,grid.marked_placement,point)
  placement_hint.text=issue
  if issue.is_empty():
   placement_hint.text="Choose another empty tile to copy again."
   grid.queue_redraw();changed()
  return
 if not draft.move_placement(selected,grid.marked_placement,point):
  placement_hint.text="Choose a passable destination."
  return
 clear_placement_selection();changed()

func update_terrain_history():
 undo_terrain.disabled=not draft.can_step_terrain(selected,false)
 redo_terrain.disabled=not draft.can_step_terrain(selected,true)

func step_terrain(redo: bool):
 if grid.stroke_active or not draft.step_terrain(selected,redo):return
 grid.queue_redraw();grid.tile_inspected.emit(grid.cursor);grid.grab_focus()
 hide_terrain_stamp()
 update_terrain_history();changed()

func show_terrain_rows():
 var layout=level()
 var dimensions=grid.board_size()
 var dialog=AcceptDialog.new()
 dialog.name="EditorTerrainRows";dialog.title="Edit terrain rows"
 dialog.ok_button_text="Apply terrain";dialog.dialog_hide_on_ok=false
 add_child(dialog)
 dialog.add_cancel_button("Cancel").name="EditorCancelTerrainRows"
 dialog.canceled.connect(dialog.queue_free)
 var panel=VBoxContainer.new()
 panel.custom_minimum_size.x=400
 panel.add_theme_constant_override("separation",8)
 dialog.add_child(panel)
 heading(panel,"Enter %d rows of %d tiles each."%[dimensions.y,dimensions.x],16,false)
 var legend=GridContainer.new()
 legend.columns=3
 legend.add_theme_constant_override("h_separation",16)
 panel.add_child(legend)
 for tile in Draft.Rules.TERRAIN_PROFILES:
  heading(legend,tile+"  "+Draft.Rules.TERRAIN_PROFILES[tile].name,15,false)
 if not grid.marks.is_empty():
  heading(panel,"Route locations keep their assigned terrain.",15,false)
 var field=TextEdit.new()
 field.name="EditorTerrainRowsText";field.custom_minimum_size.y=240
 field.size_flags_vertical=SIZE_EXPAND_FILL
 field.text="\n".join(layout.map)
 panel.add_child(field)
 var error=heading(panel,"",15,false);error.name="EditorTerrainRowsError"
 dialog.confirmed.connect(func():
  var rows=Array(field.text.replace("\r\n","\n").trim_suffix("\n").split("\n"))
  if rows.size()!=dimensions.y:
   error.text="Expected %d rows. Found %d."%[dimensions.y,rows.size()]
   return
  for y in rows.size():
   var line: String=rows[y]
   if line.length()!=dimensions.x:
    error.text="Row %d has %d tiles. Use exactly %d."%[y+1,line.length(),dimensions.x]
    return
   for x in line.length():
    if not Draft.Rules.TERRAIN_PROFILES.has(line[x]):
     error.text="Unknown terrain ‘%s’ at row %d, column %d."%[line[x],y+1,x+1]
     return
  if rows!=layout.map:
   draft.remember_terrain(selected)
   layout.map=rows
   grid.queue_redraw()
   grid.tile_inspected.emit(grid.cursor)
   update_terrain_history()
   changed()
  dialog.hide()
  dialog.queue_free()
  grid.grab_focus())
 popup_editor_dialog(dialog,Vector2i(560,480))
 field.grab_focus()

func paint_terrain_segment(points: Array[Vector2i],erase: bool):
 var layout=level()
 var symbol="." if erase else terrain_choice.get_selected_metadata()
 var painted=false
 for point in points:
  if layout.map[point.y][point.x]==symbol:continue
  if not painted:
   if not grid.stroke_active or not terrain_changed:draft.remember_terrain(selected)
   terrain_changed=grid.stroke_active
   painted=true
  draft.paint(layout,point,symbol)
 if painted:
  grid.queue_redraw()
  update_terrain_history()
  changed()

func edit_tile(point: Vector2i,erase: bool):
 if brush in [COPY_TERRAIN,PASTE_TERRAIN]:
  edit_terrain_area(point,erase);return
 if brush in [MOVE_PLACEMENT,COPY_PLACEMENT]:
  use_placement_tool(point,erase);return
 if brush==TILE_EVENTS:
  if not erase:open_tile_event.call_deferred(point)
  return
 var layout=level()
 var position=[point.x,point.y]
 if brush==FLOODPLAIN:
  var tiles=layout.flood.tiles
  var at=tiles.find_custom(func(tile):return same_tile(tile,point))
  if erase and at>=0:tiles.remove_at(at)
  elif not erase and at<0 and draft.walkable(layout,position):tiles.append(position)
  else:return
  grid.queue_redraw();changed();return
 if brush==SNOWDRIFT:
  var drifts=layout.snow.tiles
  var index=drifts.find_custom(func(tile):return same_tile(tile,point))
  if erase and index>=0:drifts.remove_at(index)
  elif not erase and index<0 and drifts.size()<Draft.Rules.Snow.MAX_TILES and layout.map[point.y][point.x] in Draft.Rules.Snow.DRIFT_GROUND:drifts.append(position)
  else:return
  grid.queue_redraw();changed();return
 if brush==RIDGE:
  var ridges=layout.get("ridges",[])
  var marked=ridges.find_custom(func(tile):return same_tile(tile,point))
  if erase and marked>=0:ridges.remove_at(marked)
  elif not erase and marked<0 and layout.map[point.y][point.x] in Draft.Rules.RIDGE_TERRAIN:ridges.append(position)
  else:return
  if ridges.is_empty():layout.erase("ridges")
  else:layout.ridges=ridges
  grid.queue_redraw();changed();return
 if brush==REVEAL_ORIGIN:
  if erase:layout.erase("reveal_position")
  else:layout.reveal_position=position
  show_brush_options();changed();return
 if brush==EXTRA_STANDARD:
  edit_extra_standard(layout,point,erase);return
 if brush==0:
  if not fill_connected:
   paint_terrain_segment([point],erase);return
  var symbol="." if erase else terrain_choice.get_selected_metadata()
  if not draft.fill_terrain(selected,point,symbol,grid.marks):return
  update_terrain_history()
 elif erase:
  layout.deployment_positions=layout.deployment_positions.filter(func(site):return not same_tile(site,point))
  for enemy in layout.enemies:
   if same_tile(enemy.position,point):clear_guard_escort(layout,enemy)
  for group in ["enemies","hard_enemies"]:
   layout[group]=layout[group].filter(func(enemy):return not same_tile(enemy.position,point))
  if not layout.enemies.is_empty():layout.enemies[0].erase("co_commander")
 elif brush==1:
  if layout.deployment_positions.any(func(site):return same_tile(site,point)):return
  if layout.deployment_positions.size()>=Draft.MAX_DEPLOYMENTS:
   grid_help.text="This battle already has %d deployment tiles."%Draft.MAX_DEPLOYMENTS;return
  layout.deployment_positions.append(position)
 elif brush in [2,3]:
  var group=layout.enemies if brush==2 else layout.hard_enemies
  var old=group.find_custom(func(enemy):return same_tile(enemy.position,point))
  var enemy={"position":position,"job":job_choice.get_selected_metadata(),"ai":ai_choice.get_selected_metadata(),"name":enemy_name.text}
  if old>=0:
   if brush==2 and group[old].get("name","")!=enemy.name:clear_guard_escort(layout,group[old])
   if group[old].job!=enemy.job:group[old].erase("item");group[old].erase("wing_mount")
   group[old].merge(enemy,true)
  elif group.size()<Draft.MAX_ENEMY_PLACEMENTS:group.append(enemy)
 else:
  if point in grid.linked_standards:
   grid_help.text="This tile already has a standard from a route pin.";return
  var standards=layout.get("extra_standards",[])
  var overlap=standards.find_custom(func(tile):return same_tile(tile,point))
  if overlap>=0:standards[overlap]=layout.objective_position
  layout.objective_position=position
  grid.marks=draft.valley_marks(selected)
 grid.queue_redraw()
 changed()

func edit_extra_standard(layout: Dictionary,point: Vector2i,erase: bool):
 if layout.objective!="seize" or same_tile(layout.objective_position,point):return
 if point in grid.linked_standards:
  grid_help.text="Edit this standard from its pin in Route.";return
 var standards=layout.get("extra_standards",[])
 var existing=standards.find_custom(func(tile):return same_tile(tile,point))
 if erase and existing>=0:
  standards.remove_at(existing)
  if standards.is_empty():layout.erase("extra_standards")
 elif not erase and existing<0 and standards.size()+layout.get("extra_standard_pins",[]).size()<Draft.MAX_EXTRA_STANDARDS:
  standards.append([point.x,point.y]);layout.extra_standards=standards
 else:return
 grid.queue_redraw();changed()

func refresh_linked_standards():
 grid.linked_standards.assign(draft.standard_pin_tiles(selected).map(func(tile):return Vector2i(tile[0],tile[1])))

func same_tile(position: Array,point: Vector2i) -> bool:
 return int(position[0])==point.x and int(position[1])==point.y

func build_encounters():
 for child in encounter_panel.get_children():encounter_panel.remove_child(child);child.queue_free()
 var layout=level()
 var defaults=row(encounter_panel)
 var base_level=spin(int(layout.get("enemy_level",0)),0,Draft.Rules.MAX_LEVEL,func(value):
  if value==0:layout.erase("enemy_level")
  else:layout.enemy_level=int(value)
  changed())
 base_level.name="EditorEncounterBaseLevel"
 field_label(defaults,"Default enemy level",base_level)
 heading(encounter_panel,"Use 0 to scale by chapter number.",15)
 build_hard_bonuses(layout)
 action(encounter_panel,"Preview deployment",show_deployment_preview).name="EditorPreviewDeployment"
 action(encounter_panel,"Enemy arrivals",show_enemy_arrivals).name="EditorEnemyArrivals"
 build_allied_reserves(layout)
 var enemies=layout.enemies+layout.hard_enemies
 if enemies.is_empty():
  heading(encounter_panel,"Place enemies on the Battle map to edit them here.",17)
  return
 selected_enemy=clampi(selected_enemy,0,enemies.size()-1)
 var selector=OptionButton.new();selector.name="EditorEncounter"
 selector.fit_to_longest_item=false;selector.clip_text=true;selector.custom_minimum_size.y=42
 for index in enemies.size():selector.add_item(encounter_name(enemies[index],index,layout.enemies.size()))
 selector.select(selected_enemy)
 selector.item_selected.connect(func(index):selected_enemy=index;build_encounters())
 selector.size_flags_horizontal=SIZE_EXPAND_FILL
 var inspection=row(encounter_panel)
 inspection.add_child(selector)
 var model_preview=action(inspection,"Preview 3D model",func():enemy_preview_requested.emit(selected,selected_enemy))
 model_preview.name="EditorEnemyModel"
 model_preview.tooltip_text="Inspect this enemy’s outfit, equipped weapon and combat actions."
 var enemy=enemies[selected_enemy]
 var enemy_index=selected_enemy
 var primary=enemy_index==0 and not layout.enemies.is_empty()
 var last_name=[enemy.get("name","")]
 var display=line_edit(enemy.get("name",""),"Enemy name",80,func(value):
  if not value.is_empty():
   var old_name=last_name[0]
   if not old_name.is_empty() and not enemies.any(func(other):return other!=enemy and other.get("name","")==old_name):
    for reserve in enemies:
     if reserve.get("summon_caster","")==old_name:reserve.summon_caster=value
     if reserve.get(Draft.Rules.Pair.ENEMY_ESCORT,"")==old_name:reserve[Draft.Rules.Pair.ENEMY_ESCORT]=value
    for site in layout.get("site_scenes",[]):
     var gate=site.get("floodgate",{})
     for operator_key in ["eraser",Draft.Rules.Winch.ENEMY_OPERATOR]:
      if gate.get(operator_key,"")==old_name:gate[operator_key]=value
   last_name[0]=value
  enemy.name=value
  sync_encounter_arrival(enemy,enemy_index,layout.enemies.size(),selector)
  changed())
 field_label(row(encounter_panel),"Display name",display)
 build_guard_escort(layout,enemy_index)
 var fields=GridContainer.new();fields.columns=2
 fields.add_theme_constant_override("h_separation",12);fields.add_theme_constant_override("v_separation",8)
 encounter_panel.add_child(fields)
 var job=choice(draft.templates.classes.keys(),enemy.job,func(value):
  if enemy.job==value:return
  enemy.job=value;enemy.erase("item");enemy.erase("wing_mount")
  if enemy.get("packed_gear","")==Draft.Rules.GearDrops.EQUIPPED:enemy.erase("packed_gear")
  enemy.erase(Draft.Rules.Commanders.APPEARANCE)
  if value not in Draft.Rules.Treasure.THIEF_JOBS:enemy.erase("tonic_thief")
  if value=="Warden":enemy.erase("patrol_route")
  changed();build_encounters())
 field_label(fields,"Class",job)
 if enemy.job=="Rider":
  var wing=CheckButton.new();wing.name="EditorReedwing";wing.text="Reedwing patrol";wing.button_pressed=enemy.get("wing_mount",false)
  wing.toggled.connect(func(enabled):
   if enabled:enemy.wing_mount=true
   else:enemy.erase("wing_mount")
   changed())
  field_label(fields,"Mount",wing)
 var strategy=choice(Draft.STRATEGIES,enemy.get("ai","pursue"),func(value):
  enemy.ai=value
  if value!="sentry":enemy.erase("patrol_route")
  changed();build_encounters())
 strategy.set_item_text(Draft.STRATEGIES.find("retake"),"Retake primary standard")
 field_label(fields,"Strategy",strategy)
 if not primary and not enemy.get("co_commander",false) and enemy.job in Draft.Rules.Treasure.THIEF_JOBS:
  var theft=CheckButton.new();theft.name="EditorTonicThief";theft.text="Steal field tonics";theft.button_pressed=enemy.get("tonic_thief",false)
  theft.toggled.connect(func(enabled):
   if enabled:enemy.tonic_thief=true
   else:enemy.erase("tonic_thief")
   changed())
  field_label(fields,"Tonic theft",theft)
 if selected_enemy>0 and not enemy.get("co_commander",false) and enemy.get("ai")=="sentry" and enemy.job!="Warden":
  build_patrol_controls(layout,enemy)
 var gear=draft.gear_for(enemy.job)
 var equipment_ids=[""]+gear.map(func(item):return item.id)
 var gear_choice=choice(equipment_ids,enemy.get("item",""),Callable())
 gear_choice.name="EditorEncounterEquipment"
 gear_choice.set_item_text(0,"Class default")
 for index in gear.size():gear_choice.set_item_text(index+1,gear[index].name)
 field_label(fields,"Equipment",gear_choice)
 var guests=draft.data.get("guest_speakers",[])
 if not guests.is_empty():
  var cast=choice([""]+guests.map(func(guest):return guest.id),enemy.get("portrait_guest",""),func(value):
   if value.is_empty():enemy.erase("portrait_guest")
   else:enemy.portrait_guest=value
   changed())
  cast.name="EditorEnemyPortrait"
  cast.fit_to_longest_item=false;cast.clip_text=true
  cast.set_item_text(0,"No guest art")
  for index in guests.size():cast.set_item_text(index+1,guests[index].name)
  cast.tooltip_text="Use the portrait and map sprite imported in Story → Guest speakers."
  field_label(fields,"Guest art",cast)
 var first_key=Draft.Rules.Commanders.FIELD_LINE
 var first_line=line_edit(enemy.get(first_key,""),"Optional line before combat",Draft.Rules.Commanders.FIELD_LINE_LIMIT,func(value):
  if value.strip_edges().is_empty():enemy.erase(first_key)
  else:enemy[first_key]=value
  changed())
 first_line.name="EditorEnemyFirstLine"
 first_line.tooltip_text="The opponent speaks before their first exchange with an ally on each attempt."
 field_label(fields,"First exchange",first_line)
 var looks=Draft.Rules.Commanders
 var presets=looks.appearance_presets.values().filter(func(spec):return spec.job==enemy.job)
 if not presets.is_empty():
  var look=choice([""]+presets.map(func(spec):return spec.id),enemy.get(looks.APPEARANCE,""),func(value):
   if value.is_empty():enemy.erase(looks.APPEARANCE)
   else:enemy[looks.APPEARANCE]=value
   changed())
  look.name="EditorEnemyAppearance"
  look.fit_to_longest_item=false;look.clip_text=true
  look.set_item_text(0,"Default appearance")
  for index in presets.size():look.set_item_text(index+1,presets[index].label)
  look.tooltip_text="Choose an existing portrait, map sprite and combat outfit for this class."
  field_label(fields,"Appearance",look)
 var spares=draft.reward_gear()
 var equipped=Draft.Rules.GearDrops.EQUIPPED
 var packed=choice(["",equipped]+spares.map(func(item):return item.id),enemy.get("packed_gear",""),func(value):
  if value.is_empty():enemy.erase("packed_gear")
  else:enemy.packed_gear=value
  changed())
 packed.name="EditorEncounterPackedGear"
 packed.set_item_text(0,"No reward")
 packed.set_item_text(1,"Equipped specialty item")
 packed.set_item_disabled(1,not spares.any(func(item):return item.id==enemy.get("item","")))
 for index in spares.size():packed.set_item_text(index+2,spares[index].name)
 gear_choice.item_selected.connect(func(index):
  var value: String=equipment_ids[index]
  if value.is_empty():enemy.erase("item")
  else:enemy.item=value
  var specialty=spares.any(func(item):return item.id==value)
  packed.set_item_disabled(1,not specialty)
  if not specialty and enemy.get("packed_gear","")==equipped:
   enemy.erase("packed_gear");packed.select(0)
  changed())
 field_label(row(encounter_panel),"Recover on victory",packed)
 var strength=spin(int(enemy.get("level",0)),0,Draft.Rules.MAX_LEVEL,func(value):
  if value==0:enemy.erase("level")
  else:enemy.level=int(value)
  changed())
 strength.name="EditorEncounterLevel";field_label(fields,"Level override",strength)
 heading(encounter_panel,"Use 0 to inherit the chapter’s default level.",15)
 var hard_only=enemy_index>=layout.enemies.size()
 var is_commander=primary or enemy.get("co_commander",false)
 if not primary and not hard_only:
  var commander=CheckButton.new();commander.name="EditorCoCommander";commander.text="Co-commander"
  commander.button_pressed=enemy.get("co_commander",false)
  field_label(fields,"Battle role",commander)
  commander.toggled.connect(func(enabled):
   if enabled:
    enemy.co_commander=true
    enemy.erase("patrol_route")
    enemy.erase("tonic_thief")
    enemy.erase(Draft.Rules.Surrender.PASS_KEY)
    enemy.erase(Draft.Rules.Surrender.TERMS_LINE)
   else:
    enemy.erase("co_commander")
    enemy.erase("reserve_health")
   grid.queue_redraw();changed();build_encounters())
 if is_commander:
  var reserve=spin(int(enemy.get("reserve_health",0)),0,Draft.Rules.STAT_CAPS.max_hp,func(value):
   if value==0:enemy.erase("reserve_health")
   else:enemy.reserve_health=int(value)
   changed())
  reserve.name="EditorCommanderReserve"
  reserve.tooltip_text="With Commander health reserves enabled, restore this much HP on the first fall, up to maximum HP. Use 0 for one health bar."
  field_label(fields,"Reserve HP",reserve)
 if primary and layout.presentation!="valley_table":
  var press=choice(["None"]+Draft.Rules.Press.FACINGS.keys(),layout.get("press_facing","None"),func(value):
   if value=="None":layout.erase("press_facing")
   else:layout.press_facing=value
   changed())
  press.name="EditorCommandPress";field_label(fields,"Command press extends",press)
  if enemy.job=="Arcanist":
   var network=line_edit(layout.get("anchor_network",""),"Optional network ID",32,func(value):
    if value.is_empty():layout.erase("anchor_network")
    else:layout.anchor_network=value
    changed())
   network.name="EditorCommanderAnchorNetwork"
   field_label(fields,"Anchor network",network)
 if primary:build_commander_withdrawal(layout,enemy)
 if not is_commander:build_field_talk(encounter_panel,enemy)
 if not is_commander and not enemy.has("parley"):
  var pass_key=Draft.Rules.Surrender.PASS_KEY
  var conduct=line_edit(enemy.get(pass_key,""),"Optional story key",32,func(value):
   if value.is_empty():enemy.erase(pass_key)
   else:enemy[pass_key]=value
   changed())
  conduct.name="EditorSafeConductEvent"
  conduct.tooltip_text="Add an event that Story can use when the company grants this foe safe conduct."
  field_label(fields,"Safe conduct event",conduct)
  var line_key=Draft.Rules.Surrender.TERMS_LINE
  var opening=line_edit(enemy.get(line_key,""),"Optional line when offered terms",Draft.Rules.Surrender.MAX_TERMS_LINE,func(value):
   if value.strip_edges().is_empty():enemy.erase(line_key)
   else:enemy[line_key]=value
   changed())
  opening.name="EditorSurrenderLine"
  field_label(fields,"Surrender dialogue",opening)
 var group=layout.hard_enemies if hard_only else layout.enemies
 var other=layout.enemies if hard_only else layout.hard_enemies
 var membership=CheckButton.new();membership.name="EditorEnemyHardOnly";membership.text="Hard only"
 membership.button_pressed=hard_only
 membership.disabled=is_commander or other.size()>=Draft.MAX_ENEMY_PLACEMENTS
 if is_commander:membership.tooltip_text="The commander deploys in every difficulty."
 elif membership.disabled:membership.tooltip_text="The other placement group is full."
 field_label(fields,"Difficulty",membership)
 membership.toggled.connect(func(enabled):
  if membership.disabled or enabled==hard_only:return
  var source_index=enemy_index-layout.enemies.size() if hard_only else enemy_index
  if enabled:clear_guard_escort(layout,enemy)
  group.remove_at(source_index);other.append(enemy)
  selected_enemy=layout.enemies.size()+layout.hard_enemies.size()-1 if enabled else layout.enemies.size()-1
  grid.queue_redraw();changed();build_encounters())
 var reactive=Draft.Rules.standard_hold_required(layout) and enemy.get("arrive_on_defense",false)
 var tied_to_crossing=enemy.has("arrival_site")
 var turn=spin(int(enemy.get("arrival_turn",1)),1,99,func(value):
  if value==1:enemy.erase("arrival_turn")
  else:enemy.arrival_turn=int(value)
  sync_encounter_arrival(enemy,enemy_index,layout.enemies.size(),selector);changed())
 turn.name="EditorEncounterArrivalTurn";turn.editable=not is_commander and not reactive and (not tied_to_crossing or enemy.get("arrival_on_schedule",false));field_label(fields,"Arrival turn",turn)
 var phase=choice(["player","enemy"],enemy.get("arrival_phase","player"),func(value):
  if value=="player":enemy.erase("arrival_phase")
  else:enemy.arrival_phase=value
  if not Draft.Rules.Summons.scheduled(enemy):enemy.erase("summon_caster")
  sync_encounter_arrival(enemy,enemy_index,layout.enemies.size(),selector);changed())
 phase.name="EditorEncounterArrivalPhase";phase.disabled=is_commander or reactive or tied_to_crossing;field_label(fields,"Arrival phase",phase)
 var arrive: CheckButton
 if Draft.Rules.standard_hold_required(layout):
  arrive=CheckButton.new();arrive.name="EditorEncounterDefenseArrival"
  arrive.text="Arrive to contest the standards";arrive.button_pressed=reactive;arrive.disabled=is_commander or tied_to_crossing
  encounter_panel.add_child(arrive)
  arrive.toggled.connect(func(enabled):
   if enabled:enemy.arrive_on_defense=true;enemy.erase("summon_caster")
   else:enemy.erase("arrive_on_defense")
   turn.editable=not enabled;phase.disabled=enabled
   sync_encounter_arrival(enemy,enemy_index,layout.enemies.size(),selector);changed())
 var crossing_names={"":"Use arrival turn or defense"}
 for site in Draft.Rules.reserve_controls(layout):
  var label=tile_scene_label(site)
  if site.get("signal_light",false):label="Signal · "+label
  elif site.has("opens_tile"):label="Gate · "+label
  crossing_names[site.id]=label
 var arrival_site=enemy.get("arrival_site","")
 if not crossing_names.has(arrival_site):crossing_names[arrival_site]="Missing site"
 if crossing_names.size()>1 and not is_commander:
  var deadline=CheckButton.new()
  deadline.name="EditorEncounterCrossingDeadline"
  deadline.text="Also arrive on the scheduled enemy phase"
  deadline.tooltip_text="Use the site or the arrival turn, whichever comes first. Required for signal lamps so the reserve still arrives with fog off."
  deadline.button_pressed=enemy.get("arrival_on_schedule",false)
  deadline.disabled=not tied_to_crossing
  var crossing=choice(crossing_names.keys(),arrival_site,func(value):
   if value.is_empty():
    enemy.erase("arrival_site");enemy.erase("arrival_on_schedule")
    deadline.set_pressed_no_signal(false)
   else:
    enemy.arrival_site=value;enemy.erase("summon_caster");enemy.erase("arrive_on_defense")
    if Draft.Rules.reserve_signal(layout,value):
     enemy.arrival_on_schedule=true;enemy.arrival_phase="enemy"
     deadline.set_pressed_no_signal(true);phase.select(1)
    if arrive!=null:arrive.set_pressed_no_signal(false)
   var scheduled=not enemy.has("arrival_site")
   var defense=arrive!=null and arrive.button_pressed
   deadline.disabled=scheduled
   turn.editable=(scheduled or deadline.button_pressed) and not defense
   phase.disabled=not scheduled or defense
   if arrive!=null:arrive.disabled=not scheduled
   sync_encounter_arrival(enemy,enemy_index,layout.enemies.size(),selector);changed())
  crossing.name="EditorEncounterArrivalSite"
  crossing.tooltip_text="The reserve assembles at enemy phase after the crossing opens or the signal lights. It first acts the following turn."
  for index in crossing.item_count:crossing.set_item_text(index,crossing_names[crossing.get_item_metadata(index)])
  field_label(fields,"Arrive on field trigger",crossing)
  encounter_panel.add_child(deadline)
  deadline.toggled.connect(func(enabled):
   if enabled:
    enemy.arrival_on_schedule=true
    enemy.arrival_phase="enemy"
    phase.select(1)
   else:enemy.erase("arrival_on_schedule")
   turn.editable=enabled
   sync_encounter_arrival(enemy,enemy_index,layout.enemies.size(),selector);changed())
 var casters=[""]+Draft.Rules.Summons.authored_casters(layout).filter(func(caster):return caster!=enemy).map(func(caster):return caster.name)
 var summoner=enemy.get("summon_caster","")
 if not summoner in casters:casters.append(summoner)
 if casters.size()>1 and not is_commander:
  var summons=choice(casters,summoner,func(value):
   if value.is_empty():enemy.erase("summon_caster")
   else:
    enemy.summon_caster=value
    enemy.arrival_phase="enemy"
    enemy.erase("arrival_site")
    enemy.erase("arrival_on_schedule")
    enemy.erase("arrive_on_defense")
   changed();build_encounters())
  summons.name="EditorSummonCaster"
  summons.set_item_text(0,"No caster required")
  summons.tooltip_text="With Enemy summons enabled, the caster must be able to cast on the scheduled enemy phase."
  field_label(fields,"Summoning caster",summons)
 var default_role="class"
 if enemy.has("raider"):default_role="advance" if enemy.raider else "hold"
 var role=choice(["class","advance","hold"],default_role,func(value):
  if value=="class":enemy.erase("raider")
  else:enemy.raider=value=="advance"
  changed())
 role.name="EditorEnemyRetryRole"
 role.set_item_text(0,"Class default");role.set_item_text(1,"Advance as a raider");role.set_item_text(2,"Hold position")
 field_label(fields,"Retry deployment",role)
 action(encounter_panel,"Make commander",func():
  if enemy.get("co_commander",false):
   enemy.erase("co_commander")
   var previous=layout.enemies[0]
   previous.co_commander=true
   if previous.get("name","").strip_edges().is_empty():previous.name="Garrison commander"
  else:layout.enemies[0].erase("reserve_health")
  enemy.erase("patrol_route")
  clear_guard_escort(layout,enemy)
  enemy.erase(Draft.Rules.Surrender.PASS_KEY)
  enemy.erase(Draft.Rules.Surrender.TERMS_LINE)
  layout.enemies.remove_at(enemy_index);layout.enemies.push_front(enemy)
  selected_enemy=0;grid.queue_redraw();changed();build_encounters(),primary or hard_only).name="EditorMakeCommander"
 sync_encounter_arrival(enemy,enemy_index,layout.enemies.size(),selector)

func build_patrol_controls(layout: Dictionary,enemy: Dictionary):
 var form=VBoxContainer.new()
 encounter_panel.add_child(form)
 var route=enemy.get("patrol_route",[])
 var origin=Draft.Rules.Winch.point(enemy.position if route.is_empty() else route.back())
 var available=[]
 for direction in Draft.Tactics.DIRECTIONS:
  var next=origin+direction
  var candidate=[next.x,next.y]
  if Draft.walkable(layout,candidate) and not route.any(func(stop):return Draft.Rules.Winch.point(stop)==next):
   available.append(candidate)
 var commands=row(form)
 if route.size()<Draft.Rules.MAX_PATROL_STOPS:
  action(commands,"Add patrol route" if route.is_empty() else "Add waypoint",func():
   if route.is_empty():enemy.patrol_route=[enemy.position.duplicate(),available[0]]
   else:route.append(available[0] if not available.is_empty() else route.back().duplicate())
   changed();build_encounters(),route.is_empty() and available.is_empty()).name="EditorAddPatrolWaypoint"
 if route.is_empty():return
 action(commands,"Edit on map",show_patrol_map.bind(layout,enemy)).name="EditorPatrolMap"
 action(commands,"Remove last waypoint" if route.size()>2 else "Clear patrol route",func():
  if route.size()>2:route.pop_back()
  else:enemy.erase("patrol_route")
  changed();build_encounters()).name="EditorRemovePatrolWaypoint"
 heading(form,"The sentry circles these tiles in order when it has no attack.",15)
 for index in route.size():
  var stop=route[index]
  var coordinates=row(form)
  heading(coordinates,"Waypoint %d"%(index+1),16,false).size_flags_vertical=SIZE_SHRINK_CENTER
  for axis in 2:
   var maximum=layout.map[0].length()-1 if axis==0 else layout.map.size()-1
   var value=spin(int(stop[axis]),0,maximum,func(number):stop[axis]=int(number);changed())
   value.prefix="X " if axis==0 else "Y "
   value.custom_minimum_size.x=122
   value.name="EditorPatrolWaypoint%d%s"%[index,["X","Y"][axis]]
   coordinates.add_child(value)

func show_patrol_map(layout: Dictionary,enemy: Dictionary):
 var dialog=AcceptDialog.new()
 dialog.name="EditorPatrolMapDialog"
 var name=enemy.get("name","")
 dialog.title="Patrol waypoints" if name.is_empty() else name+" · Patrol waypoints"
 dialog.ok_button_text="Apply waypoints"
 add_child(dialog)
 dialog.add_cancel_button("Cancel").name="EditorCancelPatrolMap"
 dialog.canceled.connect(dialog.queue_free)
 var panel=VBoxContainer.new()
 panel.custom_minimum_size.x=570
 panel.add_theme_constant_override("separation",8)
 dialog.add_child(panel)
 heading(panel,"Select a numbered tile to move it, or choose another tile to add a waypoint. Right-click or Backspace removes one.",16)
 var controls=row(panel)
 var board=Grid.new()
 board.name="EditorPatrolGrid"
 add_grid_navigation(controls,board)
 panel.add_child(board)
 board.configure(layout,draft.valley_marks(selected),draft.route_texture())
 board.paint_on_drag=false
 board.cursor=Draft.Rules.Winch.point(enemy.position)
 var pending=enemy.patrol_route.duplicate(true)
 board.patrol_points=pending
 var feedback=heading(panel,"",15)
 feedback.name="EditorPatrolStatus"
 var check=func(message=""):
  var issue=draft.patrol_path_problem(layout,enemy,pending)
  dialog.get_ok_button().disabled=not issue.is_empty()
  feedback.text=issue if not issue.is_empty() else message
  board.queue_redraw()
 var moving=[-1]
 board.placement_canceled.connect(func():
  moving[0]=-1;board.marked_placement=Vector2i(-1,-1);check.call())
 board.tile_edited.connect(func(point,erase):
  var index=pending.find_custom(func(stop):return Draft.Rules.Winch.point(stop)==point)
  if erase:
   if index<0:return
   if pending.size()==2:check.call("Keep at least two waypoints. Select one to move it.");return
   pending.remove_at(index)
  elif index>=0:
   moving[0]=index if moving[0]!=index else -1
   board.marked_placement=point if moving[0]>=0 else Vector2i(-1,-1)
   check.call("Choose a different tile for waypoint %d."%(index+1) if moving[0]>=0 else "")
   return
  else:
   if not Draft.walkable(layout,[point.x,point.y]):check.call("Choose a land tile.");return
   if moving[0]>=0:pending[moving[0]]=[point.x,point.y]
   elif pending.size()<Draft.Rules.MAX_PATROL_STOPS:pending.append([point.x,point.y])
   else:check.call("The route has six waypoints. Select one to move it.");return
  moving[0]=-1;board.marked_placement=Vector2i(-1,-1)
  check.call())
 dialog.confirmed.connect(func():
  if pending!=enemy.patrol_route:
   enemy.patrol_route=pending
   changed();build_encounters()
  dialog.queue_free())
 popup_editor_dialog(dialog,Vector2i(650,500))
 check.call()
 board.grab_focus()

func build_commander_withdrawal(layout: Dictionary,commander: Dictionary):
 var order=layout.get("commander_withdrawal",{})
 var enabled=CheckButton.new();enabled.name="EditorCommanderWithdrawal";enabled.text="Commander can withdraw"
 enabled.button_pressed=not order.is_empty();encounter_panel.add_child(enabled)
 enabled.toggled.connect(func(value):
  if value:
   var origin=Draft.Rules.Winch.point(commander.position)
   var landing=[origin.x,0]
   var best=INF
   for y in layout.map.size():
    for x in layout.map[0].length():
     if x not in [0,layout.map[0].length()-1] and y not in [0,layout.map.size()-1]:continue
     var distance=origin.distance_squared_to(Vector2i(x,y))
     if distance<best and Draft.walkable(layout,[x,y]):best=distance;landing=[x,y]
   layout.commander_withdrawal={"name":"Retreat road","exit":landing,"turn":4,"failure":false}
   draft.data.settings.commander_withdrawal=true
  else:layout.erase("commander_withdrawal")
  changed();grid.queue_redraw();build_encounters())
 if order.is_empty():return
 field_label(row(encounter_panel),"Exit name",line_edit(order.name,"Retreat road",40,func(value):order.name=value;changed()))
 var arrival=spin(int(order.turn),1,99,func(value):order.turn=int(value);changed())
 arrival.name="EditorWithdrawalTurn";field_label(row(encounter_panel),"First enemy phase",arrival)
 var coordinates=row(encounter_panel)
 var exit_x=spin(int(order.exit[0]),0,layout.map[0].length()-1,func(value):order.exit[0]=int(value);grid.queue_redraw();changed())
 var exit_y=spin(int(order.exit[1]),0,layout.map.size()-1,func(value):order.exit[1]=int(value);grid.queue_redraw();changed())
 exit_x.name="EditorWithdrawalExitX";exit_y.name="EditorWithdrawalExitY"
 field_label(coordinates,"Exit X",exit_x);field_label(coordinates,"Y",exit_y)
 var choose_exit=action(encounter_panel,"Choose exit on map",Callable())
 choose_exit.name="EditorChooseWithdrawalExit"
 choose_exit.pressed.connect(func():
  show_withdrawal_map(layout,choose_exit,func(point: Vector2i):
   order.exit=[point.x,point.y]
   exit_x.set_value_no_signal(point.x);exit_y.set_value_no_signal(point.y)
   grid.queue_redraw();changed()))
 var loss=CheckButton.new();loss.name="EditorWithdrawalDefeat";loss.text="Defeat if the commander escapes"
 loss.button_pressed=order.get("failure",false);encounter_panel.add_child(loss)
 loss.toggled.connect(func(value):order.failure=value;changed())

func show_withdrawal_map(layout: Dictionary,opener: Button,apply_exit: Callable):
 var preview=layout.duplicate()
 preview.commander_withdrawal=layout.commander_withdrawal.duplicate()
 var original=Draft.Rules.Winch.point(layout.commander_withdrawal.exit)
 var labels={"prefix":"EditorWithdrawalMap","title":"Commander exit","apply":"Place exit",
  "help":"Choose a reachable tile on the battlefield edge.","point":"Exit"}
 show_encounter_tile_picker(preview,opener,original,labels,func(point: Vector2i):
  var issue=draft.withdrawal_exit_problem(layout,point)
  if issue.is_empty():preview.commander_withdrawal.exit=[point.x,point.y]
  return issue
 ,apply_exit)

func show_encounter_tile_picker(preview: Dictionary,opener: Button,original: Vector2i,labels: Dictionary,preview_tile: Callable,apply_tile: Callable):
 var dialog=AcceptDialog.new();dialog.name=labels.prefix+"Dialog"
 dialog.title=labels.title;dialog.ok_button_text=labels.apply
 add_child(dialog);dialog.add_cancel_button("Cancel")
 var close=func():dialog.queue_free();opener.grab_focus()
 dialog.canceled.connect(close)
 var panel=VBoxContainer.new();panel.add_theme_constant_override("separation",8);dialog.add_child(panel)
 heading(panel,labels.help,16)
 var board=Grid.new();board.name=labels.prefix+"Grid";board.size_flags_vertical=SIZE_EXPAND_FILL
 add_grid_navigation(row(panel),board);panel.add_child(board)
 board.configure(preview,grid.marks,grid.atlas)
 board.paint_on_drag=false;board.custom_minimum_size.y=248
 var feedback=heading(panel,"",15);feedback.name=labels.prefix+"Status"
 var pending=[original]
 var select=func(point: Vector2i):
  var issue=preview_tile.call(point)
  dialog.get_ok_button().disabled=not issue.is_empty()
  feedback.text="%s at (%d, %d)"%[labels.point,point.x,point.y] if issue.is_empty() else issue
  if issue.is_empty():
   pending[0]=point;board.cursor=point;board.queue_redraw()
 board.tile_edited.connect(func(point,erase):
  if not erase:select.call(point))
 dialog.confirmed.connect(func():
  if not dialog.get_ok_button().disabled and pending[0]!=original:apply_tile.call(pending[0])
  close.call())
 board.cursor=original.clamp(Vector2i.ZERO,board.board_size()-Vector2i.ONE)
 popup_editor_dialog(dialog,Vector2i(592,440));fit_editor_dialog(dialog,panel)
 select.call(original);board.grab_focus()

func build_allied_reserves(layout: Dictionary):
 var reserves=layout.get("ally_reserves",[])
 var candidates=draft.reserve_candidates(selected)
 var remaining=candidates.filter(func(person):return not reserves.any(func(order):return order.recruit==person.id))
 if reserves.is_empty() and remaining.is_empty():return
 heading(encounter_panel,"Allied reserves",23)
 for order in reserves:
  var others=remaining+candidates.filter(func(person):return person.id==order.recruit)
  var choices=others.map(func(person):return person.id)
  if order.recruit not in choices:choices.push_front(order.recruit)
  var person_pick=choice(choices,order.recruit,func(id):order.recruit=id;changed();build_encounters())
  person_pick.fit_to_longest_item=false;person_pick.clip_text=true
  for index in choices.size():
   var person=others.filter(func(entry):return entry.id==choices[index])
   if not person.is_empty():person_pick.set_item_text(index,person[0].name)
  field_label(row(encounter_panel),"Reserve recruit",person_pick)
  var turn=spin(int(order.turn),2,99,func(value):order.turn=int(value);changed())
  turn.name="EditorAlliedArrivalTurn"
  field_label(row(encounter_panel),"Player phase",turn)
  var coordinates=row(encounter_panel)
  var landing_x=spin(int(order.position[0]),0,layout.map[0].length()-1,func(value):order.position[0]=int(value);grid.queue_redraw();changed())
  var landing_y=spin(int(order.position[1]),0,layout.map.size()-1,func(value):order.position[1]=int(value);grid.queue_redraw();changed())
  landing_x.name="EditorReserveLandingX_"+order.recruit;landing_y.name="EditorReserveLandingY_"+order.recruit
  field_label(coordinates,"Landing X",landing_x);field_label(coordinates,"Y",landing_y)
  var choose_landing=action(encounter_panel,"Choose landing on map",Callable())
  choose_landing.name="EditorChooseReserveLanding_"+order.recruit
  choose_landing.pressed.connect(func():
   var preview=layout.duplicate()
   var landing=order.duplicate()
   preview.ally_reserves=reserves.duplicate()
   preview.ally_reserves[reserves.find(order)]=landing
   var labels={"prefix":"EditorReserveMap","title":"Allied reserve landing","apply":"Place landing",
    "help":"Choose a passable tile. An occupied landing delays arrival.","point":"Landing"}
   var original=Draft.Rules.Winch.point(order.position)
   var choose_tile=func(point: Vector2i):
    var position=[point.x,point.y]
    if not Draft.walkable(layout,position):return "Choose a passable landing tile."
    landing.position=position
    return ""
   show_encounter_tile_picker(preview,choose_landing,original,labels,choose_tile,func(point: Vector2i):
    order.position=[point.x,point.y]
    landing_x.set_value_no_signal(point.x);landing_y.set_value_no_signal(point.y)
    grid.queue_redraw();changed()))
  var sites=layout.get("site_scenes",[])
  var site_ids=[""]+sites.map(func(site):return site.id)
  var signal_pick=choice(site_ids,order.get("signal",""),func(id):
   if id.is_empty():order.erase("signal")
   else:order.signal=id
   changed())
  signal_pick.fit_to_longest_item=false;signal_pick.clip_text=true
  signal_pick.set_item_text(0,"No signal required")
  for index in sites.size():signal_pick.set_item_text(index+1,tile_scene_label(sites[index]))
  field_label(row(encounter_panel),"Wait for tile scene",signal_pick)
  action(encounter_panel,"Remove reserve order",func():
   reserves.erase(order)
   if reserves.is_empty():layout.erase("ally_reserves")
   changed();grid.queue_redraw();build_encounters())
 action(encounter_panel,"Add allied reserve",func():
  var landing=layout.deployment_positions[0].duplicate() if not layout.deployment_positions.is_empty() else [0,0]
  reserves.append({"recruit":remaining[0].id,"turn":2,"position":landing})
  layout.ally_reserves=reserves;draft.data.settings.ally_reserves=true
  changed();grid.queue_redraw();build_encounters()
 ,remaining.is_empty() or reserves.size()>=Draft.Rules.AllyReserves.LIMIT).name="EditorAddAlliedReserve"

func build_hard_bonuses(layout: Dictionary):
 var bonuses=layout.get("hard_bonuses",Trials.default_hard_bonuses(selected))
 var custom=CheckButton.new();custom.name="EditorHardBonuses";custom.text="Set Hard enemy bonuses for this chapter"
 custom.button_pressed=layout.has("hard_bonuses");encounter_panel.add_child(custom)
 var fields=GridContainer.new();fields.columns=2;fields.visible=custom.button_pressed
 fields.add_theme_constant_override("h_separation",12);fields.add_theme_constant_override("v_separation",8)
 encounter_panel.add_child(fields)
 for stat in Trials.HARD_BONUS_STATS:
  var value=spin(int(bonuses[stat]),0,Draft.Rules.STAT_CAPS[stat],func(amount):bonuses[stat]=int(amount);changed())
  value.name="EditorHardBonus_"+stat
  field_label(fields,Trials.HARD_BONUS_STATS[stat],value)
 var help=heading(encounter_panel,"Retry pressure adds to the chapter’s Hard bonuses.",15);help.visible=custom.button_pressed
 custom.toggled.connect(func(enabled):
  fields.visible=enabled;help.visible=enabled
  if enabled:layout.hard_bonuses=bonuses
  else:layout.erase("hard_bonuses")
  changed())

func show_enemy_arrivals():
 var dialog=AcceptDialog.new();dialog.name="EditorArrivalSchedule";dialog.title="Enemy arrivals";add_child(dialog)
 dialog.get_ok_button().text="Close"
 dialog.confirmed.connect(dialog.queue_free);dialog.canceled.connect(dialog.queue_free)
 var panel=VBoxContainer.new();panel.add_theme_constant_override("separation",8);dialog.add_child(panel)
 var layout=level()
 var standard_count=layout.enemies.size()
 var reserves=[]
 for index in standard_count+layout.hard_enemies.size():
  var enemy=layout.enemies[index] if index<standard_count else layout.hard_enemies[index-standard_count]
  var schedule=Draft.Rules.reinforcement_schedule(enemy,layout)
  if schedule.is_empty():continue
  var triggered=schedule.get("arrive_on_defense",false) or (schedule.has("arrival_site") and not schedule.get("arrival_on_schedule",false))
  var order=UNSCHEDULED_ARRIVAL if triggered else (int(schedule.turn)-1)*2+int(schedule.phase=="enemy")
  reserves.append({"enemy":enemy,"schedule":schedule,"order":order,"index":index})
 reserves.sort_custom(func(left,right):
  if left.order==right.order:return left.index<right.index
  return left.order<right.order)
 var sites={}
 for site in Draft.Rules.reserve_controls(layout):sites[site.id]=site
 var alternate={}
 for outcome in chapter().get("outcomes",[]):
  if outcome.get("at","")=="opening" and outcome.has("reserve_route"):
   alternate[outcome.reserve_route.name]=outcome.reserve_route
 var map_preview=build_enemy_arrival_map(layout,reserves,standard_count,alternate)
 var scroll=ScrollContainer.new();scroll.name="EditorArrivalList"
 scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
 scroll.follow_focus=true
 scroll.custom_minimum_size=Vector2(472,264);scroll.size_flags_vertical=SIZE_EXPAND_FILL
 var list=VBoxContainer.new();list.size_flags_horizontal=SIZE_EXPAND_FILL
 list.add_theme_constant_override("separation",8);scroll.add_child(list)
 var refresh=func(difficulty):
  arrival_schedule_hard=difficulty=="Hard"
  for child in list.get_children():list.remove_child(child);child.queue_free()
  scroll.scroll_vertical=0
  var previous=-1
  for reserve in reserves:
   var hard_only=reserve.index>=standard_count
   if hard_only and not arrival_schedule_hard:continue
   var schedule=reserve.schedule
   if reserve.order!=previous:
    var caption="Field triggers" if reserve.order==UNSCHEDULED_ARRIVAL else arrival_phase_label(schedule.phase,schedule.turn)
    heading(list,caption,19).name="EditorArrivalGroup_%d"%reserve.order
    previous=reserve.order
   var enemy=reserve.enemy
   var name=enemy.get("name","").strip_edges()
   if name.is_empty():name=enemy.job
   var marker="%s · Tile %d, %d"%[name,enemy.position[0],enemy.position[1]]
   if hard_only:marker+=" · Hard only"
   var button=action(list,marker,edit_scheduled_enemy.bind(dialog,reserve.index))
   button.name="EditorScheduledEnemy_%d"%reserve.index
   button.alignment=HORIZONTAL_ALIGNMENT_LEFT;button.clip_text=true;button.tooltip_text=marker
   if schedule.has("arrival_site"):
    var site=sites.get(schedule.arrival_site,{})
    var trigger="Missing tile event"
    if not site.is_empty():
     var site_name=site.get("name","").strip_edges()
     if site_name.is_empty():site_name=tile_scene_label(site)
     trigger="Light %s"%site_name if site.get("signal_light",false) else "Open %s"%site_name
    var timing="Can arrive earlier after this event" if schedule.get("arrival_on_schedule",false) else "Arrives on enemy phase after this event"
    heading(list,"%s · %s"%[trigger,timing],15)
   elif schedule.get("arrive_on_defense",false):
    heading(list,"Arrives on the first enemy phase of the standard defense.",15)
   if enemy.has("summon_caster"):
    heading(list,"Requires %s to cast when Enemy summons is on."%enemy.summon_caster,15)
   if alternate.has(name):
    var route=alternate[name]
    heading(list,"Earlier event can change arrival to %s at tile %d, %d."%[
     arrival_phase_label(schedule.phase,route.get("turn",schedule.turn)).to_lower(),route.position[0],route.position[1]],15)
  if previous==-1:heading(list,"No enemy reserves have an arrival order.",17)
  map_preview.refresh.call()
 var difficulty=choice(["Standard","Hard"],"Hard" if arrival_schedule_hard else "Standard",refresh)
 difficulty.name="EditorArrivalDifficulty"
 var controls=row(panel)
 field_label(controls,"Difficulty",difficulty)
 var swap=action(controls,"View on map",Callable());swap.name="EditorArrivalMapToggle"
 var list_hint=heading(panel,"Select a reserve to edit its orders.",15,false)
 panel.add_child(scroll)
 panel.add_child(map_preview.panel)
 map_preview.panel.hide()
 swap.pressed.connect(func():
  var show_map=not map_preview.panel.visible
  map_preview.panel.visible=show_map;scroll.visible=not show_map;list_hint.visible=not show_map
  swap.text="View as list" if show_map else "View on map"
  if show_map:map_preview.board.grab_focus())
 refresh.call(difficulty.get_item_metadata(difficulty.selected))
 popup_editor_dialog(dialog,Vector2i(620,480));fit_editor_dialog(dialog,panel)

func build_enemy_arrival_map(layout: Dictionary,reserves: Array,standard_count: int,alternate: Dictionary) -> Dictionary:
 var panel=VBoxContainer.new();panel.add_theme_constant_override("separation",8);panel.size_flags_vertical=SIZE_EXPAND_FILL
 var wave=OptionButton.new();wave.name="EditorArrivalWave";wave.custom_minimum_size.y=42
 field_label(row(panel),"Wave",wave)
 var board=Grid.new();board.name="EditorArrivalMap";board.size_flags_vertical=SIZE_EXPAND_FILL
 add_grid_navigation(row(panel),board);panel.add_child(board)
 var preview=layout.duplicate()
 preview.enemies=layout.enemies.filter(func(enemy):return Draft.Rules.reinforcement_schedule(enemy,layout).is_empty())
 var hard_opening=layout.hard_enemies.filter(func(enemy):return Draft.Rules.reinforcement_schedule(enemy,layout).is_empty())
 board.configure(preview,grid.marks,grid.atlas)
 board.paint_on_drag=false;board.custom_minimum_size.y=230
 var legend="Numbers show arrival turns. ? marks a field trigger. ↗ marks an alternate route."
 var status=heading(panel,legend,15);status.name="EditorArrivalMapStatus"
 var plans=[]
 for reserve in reserves:
  var schedule=reserve.schedule
  var enemy=reserve.enemy
  var name=enemy.get("name","").strip_edges()
  if name.is_empty():name=enemy.job
  var hard=reserve.index>=standard_count
  var triggered=reserve.order==UNSCHEDULED_ARRIVAL
  var caption="Field triggers" if triggered else arrival_phase_label(schedule.phase,schedule.turn)
  var condition=" · Hard only" if hard else ""
  var timing="After a field trigger" if triggered else caption
  if schedule.get("arrival_on_schedule",false):timing+=" or earlier after a field trigger"
  plans.append({"order":reserve.order,"caption":caption,"position":enemy.position,"hard":hard,
   "detail":name+" · "+timing+condition,"symbol":"?" if triggered else str(schedule.turn),"color":Color("745076" if hard else "923a49")})
  if alternate.has(name):
   var route=alternate[name]
   var turn=int(route.get("turn",schedule.turn))
   var phase=arrival_phase_label(schedule.phase,turn)
   var order=(turn-1)*2+int(schedule.phase=="enemy")
   plans.append({"order":order,"caption":phase,"position":route.position,"hard":hard,
    "detail":name+" · "+phase+" after an earlier event"+condition,"symbol":"↗","color":Color("8c5a30")})
 var update=func():
  var selected_wave=wave.get_item_metadata(wave.selected)
  board.arrival_markers=plans.filter(func(plan):
   return (arrival_schedule_hard or not plan.hard) and (selected_wave<0 or plan.order==selected_wave))
  preview.hard_enemies=hard_opening if arrival_schedule_hard else []
  status.text="No reserve landings in this wave." if board.arrival_markers.is_empty() else legend
  board.queue_redraw()
 var inspect=func(tile: Vector2i):
  var entries=board.arrival_markers.filter(func(plan):return Draft.Rules.Winch.point(plan.position)==tile)
  if entries.is_empty():
   status.text="No reserve landings in this wave." if board.arrival_markers.is_empty() else legend
  else:
   status.text=entries[0].detail
   if entries.size()>1:status.text+=" · %d more here"%(entries.size()-1)
 board.tile_inspected.connect(inspect)
 board.pointer_left_tiles.connect(func():inspect.call(Vector2i(-1,-1)))
 wave.item_selected.connect(func(_index):update.call())
 var refresh=func():
  var chosen=wave.get_item_metadata(wave.selected) if wave.selected>=0 else -1
  var captions={}
  for plan in plans:
   if arrival_schedule_hard or not plan.hard:captions[plan.order]=plan.caption
  var orders=captions.keys();orders.sort()
  wave.clear()
  wave.add_item("All reserves");wave.set_item_metadata(0,-1)
  for order in orders:
   wave.add_item(captions[order]);wave.set_item_metadata(wave.item_count-1,order)
  wave.select(orders.find(chosen)+1)
  update.call()
 return {"panel":panel,"board":board,"refresh":refresh}

func arrival_phase_label(phase: String,turn: int) -> String:
 return "%s phase %d"%["Enemy" if phase=="enemy" else "Player",turn]

func edit_scheduled_enemy(dialog: AcceptDialog,index: int):
 dialog.hide();dialog.queue_free()
 selected_enemy=index
 build_encounters()
 var selector=encounter_panel.find_child("EditorEncounter",true,false)
 var page=book.get_current_tab_control() as ScrollContainer
 await get_tree().process_frame
 if is_instance_valid(selector) and selector.is_visible_in_tree():
  page.ensure_control_visible(selector)
  selector.grab_focus()

func show_deployment_preview():
 var dialog=AcceptDialog.new();dialog.name="EditorDeploymentPreview";dialog.title="Enemy deployment";add_child(dialog)
 dialog.get_ok_button().text="Close"
 dialog.confirmed.connect(dialog.queue_free);dialog.canceled.connect(dialog.queue_free)
 var panel=VBoxContainer.new();panel.add_theme_constant_override("separation",8);dialog.add_child(panel)
 var issue=draft.playtest_problem(selected)
 if not issue.is_empty():
  var note=RichTextLabel.new()
  note.name="EditorDeploymentIssue";note.text=issue
  note.add_theme_color_override("default_color",GOLD)
  note.size_flags_vertical=SIZE_EXPAND_FILL;panel.add_child(note)
  popup_editor_dialog(dialog,Vector2i(560,180))
  return
 var compiled=draft.compile(false)
 var index=selected
 var seed_value=int(playtest_setup.seed) if playtest_setup.fixed_seed else -1
 var start_pressure=int(playtest_setup.pressure) if compiled.settings.reset_pressure else 0
 var reference=Draft.Rules.new(compiled.content)
 Draft.prepare_playtest(reference,compiled.settings,index,seed_value,0);reference.start_battle()
 var raid_sites={}
 for site in reference.info().get("site_scenes",[]):raid_sites[site.id]=Draft.Rules.Winch.point(site.position)
 var summary=heading(panel,"",19,false);summary.name="EditorDeploymentSummary"
 var form=row(panel)
 var scroll=ScrollContainer.new();scroll.name="EditorDeploymentList"
 scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
 scroll.custom_minimum_size=Vector2(470,270);scroll.size_flags_vertical=SIZE_EXPAND_FILL
 var list=VBoxContainer.new();list.size_flags_horizontal=SIZE_EXPAND_FILL
 list.add_theme_constant_override("separation",12);scroll.add_child(list)
 var map_panel=VBoxContainer.new();map_panel.size_flags_vertical=SIZE_EXPAND_FILL
 var board=Grid.new();board.name="EditorDeploymentMap";board.size_flags_vertical=SIZE_EXPAND_FILL
 add_grid_navigation(row(map_panel),board);map_panel.add_child(board)
 var preview=level().duplicate()
 preview.hard_enemies=[]
 board.configure(preview,grid.marks,grid.atlas)
 board.custom_minimum_size.y=230;board.paint_on_drag=false
 var status=heading(map_panel,"",15);status.name="EditorDeploymentMapStatus"
 status.custom_minimum_size.y=62
 var opening=[[]]
 var inspect=func(tile: Vector2i):
  var orders=board.raid_targets.get(tile,[])
  if not orders.is_empty():
   status.text=raid_preview_text(orders[0])
   if orders.size()>1:status.text+=" · %d more here"%(orders.size()-1)
   return
  var matches=opening[0].filter(func(entry):return Draft.Rules.Winch.point(entry.after.position)==tile)
  if matches.is_empty():
   matches=opening[0].filter(func(entry):return Draft.Rules.Winch.point(entry.before.position)==tile)
  if matches.is_empty():
   status.text="No opening enemies moved at this pressure." if board.preparation_moves.is_empty() else "Hollow circles show the original tiles. Arrows point to prepared positions."
   if not board.raid_targets.is_empty():status.text+=" Gold diamonds mark raid targets."
   return
  var enemy=matches[0]
  status.text="%s · Tile %s\nHP %s · Attack %s · Tonics %s"%[enemy.name,deployment_change(enemy,"position"),
   deployment_change(enemy,"hp"),deployment_change(enemy,"attack"),deployment_change(enemy,"held_tonics")]
  if matches.size()>1:status.text+=" · %d more here"%(matches.size()-1)
 board.tile_inspected.connect(inspect)
 board.pointer_left_tiles.connect(func():inspect.call(Vector2i(-1,-1)))
 var refresh=func(value):
  for item in list.get_children():list.remove_child(item);item.queue_free()
  var prepared=Draft.Rules.new(compiled.content)
  Draft.prepare_playtest(prepared,compiled.settings,index,seed_value,int(value));prepared.start_battle()
  var comparison=DebugSession.compare_deployments(reference,prepared)
  summary.text="Chapter %02d · Pressure %d → %d"%[comparison.chapter,comparison.reference_pressure,comparison.pressure]
  opening[0]=comparison.enemies
  preview.enemies=prepared.living("enemy").map(func(unit):return {
   "position":[unit.x,unit.y],"job":unit.job,"co_commander":unit.get("boss",false)})
  board.preparation_moves.clear()
  for entry in opening[0]:
   var original=Draft.Rules.Winch.point(entry.before.position)
   var destination=Draft.Rules.Winch.point(entry.after.position)
   if original!=destination:board.preparation_moves.append({"from":original,"to":destination})
  board.raid_targets.clear()
  var orders=comparison.get("raid_orders",[])
  if not orders.is_empty():
   heading(list,"Raid orders",19).name="EditorDeploymentRaidOrders"
   for order in orders:
    heading(list,raid_preview_text(order),15).name="EditorDeploymentRaid_"+order.id
    if raid_sites.has(order.id):
     var tile=raid_sites[order.id]
     var at_tile: Array=board.raid_targets.get(tile,[])
     at_tile.append(order);board.raid_targets[tile]=at_tile
  board.queue_redraw()
  inspect.call(board.cursor if board.has_focus() else board.pointer_tile)
  for enemy in comparison.enemies+comparison.get("reserves",[]):
   var card=VBoxContainer.new();card.add_theme_constant_override("separation",4);list.add_child(card)
   var note=" · Raider" if enemy.raider else ""
   if enemy.has("arrival"):
    var arrival=enemy.arrival
    var site_kind="Signal" if Draft.Rules.reserve_signal(level(),arrival.get("arrival_site","")) else "Crossing"
    note=" · %s or enemy phase %d"%[site_kind,arrival.turn] if arrival.get("arrival_on_schedule",false) else " · Arrives when crossing opens" if arrival.has("arrival_site") else " · Arrives on defense" if arrival.arrive_on_defense else " · Turn %d %s"%[arrival.turn,arrival.phase]
   heading(card,enemy.name+note,17)
   var placement="Tile %s · HP %s · Attack %s"%[deployment_change(enemy,"position"),deployment_change(enemy,"hp"),deployment_change(enemy,"attack")]
   heading(card,placement,15).name="EditorDeploymentPlacement_"+enemy.id
   var details="Speed %s · Defense %s · Tonics %s"%[deployment_change(enemy,"speed"),deployment_change(enemy,"defense"),deployment_change(enemy,"held_tonics")]
   heading(card,details,15).name="EditorDeploymentStats_"+enemy.id
 var pressure=spin(start_pressure,0,10,refresh);pressure.name="EditorDeploymentPressure"
 pressure.editable=compiled.settings.reset_pressure
 field_label(form,"Starting retry pressure",pressure)
 var swap=action(form,"View on map",Callable());swap.name="EditorDeploymentMapToggle"
 panel.add_child(scroll);panel.add_child(map_panel);map_panel.hide()
 swap.pressed.connect(func():
  var show_map=not map_panel.visible
  map_panel.visible=show_map;scroll.visible=not show_map
  swap.text="View as list" if show_map else "View on map"
  if show_map:
   board.grab_focus()
   inspect.call(board.cursor))
 refresh.call(start_pressure)
 popup_editor_dialog(dialog,Vector2i(620,545));fit_editor_dialog(dialog,panel)

func raid_preview_text(order: Dictionary) -> String:
 var phases="%d → %d"%[order.before,order.after] if order.before!=order.after else str(order.after)
 return "%s · %s\nEnemy phase %s"%[order.raider,order.target,phases]

func build_field_talk(panel: Control,enemy: Dictionary):
 var people={"":"No field talk"}
 for person in draft.data.recruits:
  if person.job==enemy.job and person.id!="lyra" and (person.chapter.is_empty() or draft.index_for(person.chapter)>selected):people[person.id]=person.name
 var recruit=choice(people.keys(),enemy.get("parley",{}).get("recruit",""),func(id):
  if id.is_empty():enemy.erase("parley")
  else:
   enemy.parley={"recruit":id,"speaker":"lyra","lines":enemy.get("parley",{}).get("lines",[])}
   enemy.erase(Draft.Rules.Surrender.PASS_KEY)
   enemy.erase(Draft.Rules.Surrender.TERMS_LINE)
  changed();build_encounters())
 recruit.name="FieldTalkRecruit"
 for index in recruit.item_count:recruit.set_item_text(index,people[recruit.get_item_metadata(index)])
 field_label(row(panel),"Recruit by talking",recruit)
 if not enemy.has("parley"):return
 var talk=enemy.parley
 var callers={"":"Any ally"}
 for person in draft.data.recruits:
  if not person.chapter.is_empty() and draft.index_for(person.chapter)<=selected:callers[person.id]=person.name
 var speaker=choice(callers.keys(),talk.speaker,func(id):talk.speaker=id;changed())
 for index in speaker.item_count:speaker.set_item_text(index,callers[speaker.get_item_metadata(index)])
 field_label(row(panel),"Who can talk",speaker)
 dialogue_editor(panel,"FieldTalkDialogue",100,func():return talk.lines,func(lines):talk.lines=lines;changed())

func deployment_change(enemy: Dictionary,key: String) -> String:
 var previous=enemy.before[key];var current=enemy.after[key]
 var before="%d, %d"%previous if key=="position" else str(previous)
 var after="%d, %d"%current if key=="position" else str(current)
 return after if before==after else before+" → "+after

func clear_guard_escort(layout: Dictionary,enemy: Dictionary):
 var field=Draft.Rules.Pair.ENEMY_ESCORT
 enemy.erase(field)
 var name_value=enemy.get("name","")
 if name_value.is_empty():return
 for lead in layout.enemies:
  if lead.get(field,"")==name_value:lead.erase(field)

func build_guard_escort(layout: Dictionary,index: int):
 if index<=0 or index>=layout.enemies.size():return
 var pair=Draft.Rules.Pair
 var enemy=layout.enemies[index]
 var field=pair.ENEMY_ESCORT
 var current=enemy.get(field,"")
 var assigned=layout.enemies.filter(func(other):return other!=enemy and other.has(field)).map(func(other):return other[field])
 var escorts=[""]
 if enemy.get("name","") not in assigned:
  for candidate in range(1,layout.enemies.size()):
   if pair.adjacent_escort(layout.enemies,index,candidate):
    var name_value=layout.enemies[candidate].name
    if name_value not in assigned:escorts.append(name_value)
 if escorts.size()==1 and current.is_empty():return
 if current not in escorts:escorts.append(current)
 var picker=choice(escorts,current,func(value):
  if value.is_empty():enemy.erase(field)
  else:enemy[field]=value
  changed())
 picker.name="EditorShieldEscort"
 picker.set_item_text(0,"None")
 picker.fit_to_longest_item=false;picker.clip_text=true
 picker.tooltip_text="With Enemy guard formations enabled, this Knight starts on the other enemy’s tile."
 field_label(row(encounter_panel),"Shield escort",picker)

func sync_encounter_arrival(enemy: Dictionary,index: int,standard_count: int,selector: OptionButton):
 selector.set_item_text(index,encounter_name(enemy,index,standard_count))
 var commander=encounter_panel.get_node_or_null("EditorMakeCommander")
 if commander!=null:commander.disabled=index==0 or index>=standard_count or Draft.Rules.delayed_enemy(enemy)
 var co_commander=encounter_panel.find_child("EditorCoCommander",true,false)
 if co_commander!=null:
  co_commander.disabled=not co_commander.button_pressed and not Draft.Rules.eligible_co_commander(enemy)
  co_commander.tooltip_text="Give the enemy a name and clear reserve and recruitment orders." if co_commander.disabled else "In a commander battle, the company must defeat this enemy too."
 var role=encounter_panel.find_child("EditorEnemyRetryRole",true,false)
 if role!=null:role.disabled=index==0 or enemy.get("co_commander",false) or not Draft.Rules.reinforcement_schedule(enemy,level()).is_empty()

func encounter_name(enemy: Dictionary,index: int,standard_count: int) -> String:
 var name=enemy.get("name","").strip_edges()
 if name.is_empty():name=enemy.job
 var role=" · Commander" if index==0 and standard_count>0 else " · Hard only" if index>=standard_count else ""
 if enemy.get("co_commander",false):role=" · Co-commander"
 var schedule=Draft.Rules.reinforcement_schedule(enemy,level())
 if schedule.get("arrival_on_schedule",false):
  var site_kind="Signal" if Draft.Rules.reserve_signal(level(),schedule.arrival_site) else "Crossing"
  role+=" · %s or enemy phase %d"%[site_kind,schedule.turn]
 elif schedule.has("arrival_site"):role+=" · Crossing response"
 elif schedule.get("arrive_on_defense",false):role+=" · Counterattack"
 elif not schedule.is_empty():role+=" · Turn %d %s"%[schedule.turn,schedule.phase]
 if enemy.has("summon_caster"):role+=" · Summoned"
 return "%s · %d, %d%s"%[name,enemy.position[0],enemy.position[1],role]

func build_story(panel: VBoxContainer):
 var record=chapter();var layout=level()
 var events=VBoxContainer.new();events.add_theme_constant_override("separation",8)
 var story_tools=HFlowContainer.new();panel.add_child(story_tools)
 story_tools.add_theme_constant_override("h_separation",8)
 story_tools.add_theme_constant_override("v_separation",8)
 action(story_tools,"Linked chapters",show_story_links).name="EditorStoryLinks"
 action(story_tools,"Find consequence…",show_outcome_search).name="EditorFindOutcome"
 action(story_tools,"Guest speakers",show_guest_speakers).name="EditorGuestSpeakers"
 action(story_tools,"Battle dialogue",func():
  var target=events.find_child("EditorPhaseSceneWeather",true,false)
  if target==null:target=events.find_child("EditorAddPhaseScene",true,false)
  var page=book.get_current_tab_control() as ScrollContainer
  page.ensure_control_visible(target)
  target.grab_focus()).name="EditorJumpPhaseScenes"
 action(story_tools,"Tile events",show_tile_events).name="EditorStoryTileEvents"
 for field in [["title","Chapter title"],["place","Location"]]:
  var key=field[0]
  heading(panel,field[1],17)
  panel.add_child(line_edit(layout[key],field[1],120,func(text):
   layout[key]=text
   if key=="title":source_chapter.set_item_text(selected,"%02d · %s"%[selected+1,text])
   changed()))
 var section=CheckButton.new();section.text="Start a new campaign section";section.button_pressed=record.section
 section.disabled=selected==0;panel.add_child(section)
 var seal_allowance=str(int(record.level.training_seals)) if record.level.has("training_seals") else "Section allowance"
 var seals=choice(["Section allowance","0","1","2","3","4"],seal_allowance,func(value):
  if value=="Section allowance":record.level.erase("training_seals")
  else:record.level.training_seals=int(value)
  changed())
 seals.name="EditorTrainingSeals"
 seals.tooltip_text="With Limited promotions, the section allowance gives one seal on a section’s first chapter. An explicit quantity sets this chapter’s award."
 field_label(panel,"Training seals on arrival",seals)
 var custom_experience=CheckButton.new();custom_experience.name="EditorCampExperienceOverride"
 custom_experience.text="Set a custom camp experience award"
 custom_experience.tooltip_text="Victories give 75 XP by default when Camp experience is enabled."
 custom_experience.button_pressed=layout.has("camp_experience_award")
 panel.add_child(custom_experience)
 var award=spin(int(layout.get("camp_experience_award",Draft.Rules.CAMP_EXPERIENCE_AWARD)),0,Draft.Rules.MAX_CAMP_EXPERIENCE,func(value):
  layout.camp_experience_award=int(value);changed())
 award.name="EditorCampExperienceAward"
 award.suffix=" XP";award.visible=custom_experience.button_pressed;panel.add_child(award)
 custom_experience.toggled.connect(func(enabled):
  award.visible=enabled
  if enabled:layout.camp_experience_award=int(award.value)
  else:layout.erase("camp_experience_award");award.set_value_no_signal(Draft.Rules.CAMP_EXPERIENCE_AWARD)
  changed())
 for field in [["intro","Briefing"],["tactical_brief","Tactical notes"],["hard_brief","Hard formation notes"],["outro","Outcome and finale text"]]:
  var key=field[0]
  heading(panel,field[1],17)
  var notes=multiline(layout.get(key,""),76,func(value):
   if key=="hard_brief" and value.is_empty():layout.erase(key)
   else:layout[key]=value
   changed())
  if key=="hard_brief":notes.name="EditorHardBrief"
  panel.add_child(notes)
 heading(panel,"Dialogue uses one line per speaker. Enter an ID, a vertical bar, then their words.",15)
 for kind in ["opening","closing"]:
  heading(panel,kind.capitalize()+" dialogue",17)
  dialogue_editor(panel,"EditorChapterDialogue_"+kind,132,func():return record[kind],func(lines):
   record[kind]=lines;changed(),kind)
 var aftermath=VBoxContainer.new();panel.add_child(aftermath);build_outcomes(aftermath,record)
 panel.add_child(events)
 build_phase_scenes(events,record)
 var encounters=VBoxContainer.new();encounters.add_theme_constant_override("separation",8);panel.add_child(encounters)
 build_encounter_dialogue(encounters,record)
 var conversations=VBoxContainer.new();conversations.add_theme_constant_override("separation",8);panel.add_child(conversations)
 build_ally_dialogue(conversations,layout,func():build_outcomes(aftermath,record);changed())
 tile_event_panel=VBoxContainer.new();tile_event_panel.add_theme_constant_override("separation",8);panel.add_child(tile_event_panel)
 build_tile_dialogue(tile_event_panel,layout)
 var section_story=VBoxContainer.new();section_story.add_theme_constant_override("separation",8);panel.add_child(section_story)
 section_story.visible=record.section
 section.toggled.connect(func(value):record.section=value;section_story.visible=value;changed())
 if selected>0:
  var relief=VBoxContainer.new();relief.add_theme_constant_override("separation",8);section_story.add_child(relief)
  build_section_relief(relief,record)
 build_section_story(section_story,record)

func show_guest_speakers():
 var dialog=AcceptDialog.new();dialog.name="EditorGuestCast";dialog.title="Guest speakers"
 dialog.ok_button_text="Done";add_child(dialog)
 dialog.confirmed.connect(dialog.queue_free);dialog.canceled.connect(dialog.queue_free)
 var scroll=ScrollContainer.new();scroll.name="EditorGuestScroll"
 scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;dialog.add_child(scroll)
 var panel=VBoxContainer.new();panel.size_flags_horizontal=SIZE_EXPAND_FILL
 panel.add_theme_constant_override("separation",8);scroll.add_child(panel)
 var choices=row(panel)
 var cast=OptionButton.new();cast.name="EditorGuestSpeaker"
 cast.fit_to_longest_item=false;cast.clip_text=true;cast.size_flags_horizontal=SIZE_EXPAND_FILL
 cast.custom_minimum_size.y=42;choices.add_child(cast)
 var add=action(choices,"Add speaker",Callable());add.name="EditorGuestAdd"
 var details=VBoxContainer.new();details.add_theme_constant_override("separation",8);panel.add_child(details)
 var refresh=func(id: String):
  cast.clear()
  for guest in draft.data.get("guest_speakers",[]):
   cast.add_item(guest.name+" · "+guest.id)
   var index=cast.item_count-1
   cast.set_item_metadata(index,guest.id)
   if guest.id==id:cast.select(index)
  cast.visible=cast.item_count>0
  if cast.visible and cast.selected<0:cast.select(0)
  add.disabled=cast.item_count>=Draft.MAX_GUEST_SPEAKERS
  show_guest_details(dialog,details,cast,add)
 cast.item_selected.connect(func(_index):show_guest_details(dialog,details,cast,add))
 add.pressed.connect(func():
  var guest=draft.add_guest_speaker()
  if guest.is_empty():return
  changed();refresh.call(guest.id)
  details.find_child("EditorGuestName",true,false).grab_focus())
 refresh.call("")
 popup_editor_dialog(dialog,Vector2i(544,480))

func show_guest_details(dialog: AcceptDialog,details: VBoxContainer,cast: OptionButton,add: Button):
 for node in details.get_children():details.remove_child(node);node.queue_free()
 if cast.selected<0:
  heading(details,"Add a speaker for dialogue outside the company.",16)
  return
 var guest=draft.data.guest_speakers[cast.selected]
 var identity=VBoxContainer.new();details.add_child(identity)
 var display=line_edit(guest.name,"Guest speaker",80,func(value):
  if value.strip_edges().is_empty():return
  guest.name=value;cast.set_item_text(cast.selected,value+" · "+guest.id);changed())
 display.name="EditorGuestName";field_label(identity,"Name",display)
 var key=line_edit(guest.id,"Dialogue ID",40,Callable());key.name="EditorGuestID";key.editable=false
 field_label(identity,"Dialogue ID",key)
 heading(details,"Use %s | followed by their words in a dialogue field."%guest.id,15)
 var art=row(details)
 var portrait=TextureRect.new();portrait.name="EditorGuestPortrait"
 portrait.custom_minimum_size=Vector2(96,104)
 portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 art.add_child(portrait)
 var tools=VBoxContainer.new();tools.size_flags_horizontal=SIZE_EXPAND_FILL;art.add_child(tools)
 var feedback=heading(tools,"",15);feedback.name="EditorGuestStatus"
 var import_button=action(tools,"Import portrait",Callable());import_button.name="EditorGuestImportPortrait"
 var clear_portrait=action(tools,"Remove portrait",Callable());clear_portrait.name="EditorGuestClearPortrait"
 var refresh_portrait=func():
  portrait.texture=portrait_library.imported_portrait(guest.id,guest.get("portrait_image",""))
  portrait.visible=portrait.texture!=null;clear_portrait.visible=portrait.visible
 refresh_portrait.call()
 import_button.pressed.connect(func():
  open_portrait_file(dialog,feedback,func(bytes):
   if not is_instance_valid(feedback):return
   var problem=draft.import_guest_portrait(guest,bytes)
   feedback.text=problem
   if not problem.is_empty():return
   changed();refresh_portrait.call();import_button.grab_focus()))
 clear_portrait.pressed.connect(func():
  guest.erase("portrait_image");changed();refresh_portrait.call();import_button.grab_focus())
 action(tools,"Map sprite…",open_sprite_sheet.bind(guest,true,dialog)).name="EditorGuestSpriteSheet"
 var in_use=draft.recruit_in_use(guest.id)
 var remove=action(tools,"Remove speaker",func():
  var index=cast.selected
  if not draft.remove_guest_speaker(guest):return
  cast.remove_item(index);cast.visible=cast.item_count>0
  if cast.item_count>0:cast.select(mini(index,cast.item_count-1))
  add.disabled=false;changed()
  show_guest_details(dialog,details,cast,add);add.grab_focus(),in_use)
 remove.name="EditorGuestRemove"
 if in_use:remove.tooltip_text="Remove this speaker from dialogue and encounter art before deleting them."

func show_story_links():
 var chapters=draft.data.chapters
 var positions={}
 for index in chapters.size():positions[chapters[index].key]=index
 var source_names={}
 for event in Draft.Outcomes.branches(draft.data,chapters.size()-1,"closing"):
  var index=positions[event.chapter]
  var prefix="%02d · %s · "%[index+1,chapters[index].level.place]
  source_names[[event.chapter,event.event]]=event.label.trim_prefix(prefix)
 var incoming=[]
 var outgoing=[]
 for target in chapters.size():
  var outcomes=chapters[target].get("outcomes",[])
  for slot in outcomes.size():
   var beat=outcomes[slot]
   var source=positions.get(beat.chapter,-1)
   if source==target or (source!=selected and target!=selected):continue
   var name=source_names.get([beat.chapter,beat.event],str(beat.event).trim_prefix("@").replace("_"," ").capitalize())
   var effects=PackedStringArray()
   for key in STORY_LINK_EFFECTS:
    if beat.has(key):effects.append(STORY_LINK_EFFECTS[key])
   if not beat.lines.is_empty():effects.append("Dialogue")
   var entry={"source":source,"target":target,"slot":slot,"event":beat.event,"name":name,
    "at":beat.at,"seen":beat.seen,"effects":effects,"crossing":beat.has("bridge")}
   if target==selected:incoming.append(entry)
   else:outgoing.append(entry)

 var dialog=AcceptDialog.new()
 dialog.name="EditorLinkedChapters";dialog.title="Linked chapters"
 add_child(dialog)
 dialog.confirmed.connect(dialog.queue_free);dialog.canceled.connect(dialog.queue_free)
 var scroll=ScrollContainer.new()
 scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
 scroll.custom_minimum_size=Vector2(448,272)
 dialog.add_child(scroll)
 var layout=VBoxContainer.new()
 layout.size_flags_horizontal=SIZE_EXPAND_FILL
 layout.add_theme_constant_override("separation",8)
 scroll.add_child(layout)
 heading(layout,"%02d · %s"%[selected+1,level().title],22)
 if incoming.is_empty() and outgoing.is_empty():
  heading(layout,"No battlefield consequences link this chapter to another battle.",17)
 else:
  var controls=row(layout)
  var cards=VBoxContainer.new()
  var events={}
  for link in incoming:
   if link.source>=0 and link.source<link.target:
    var token=Draft.Outcomes.token(link.source,link.event)
    if not events.has(token):events[token]=link
  var test_events=Button.new();test_events.name="EditorTestEarlierEvents"
  test_events.text="Play with earlier events…";test_events.custom_minimum_size.y=42
  test_events.pressed.connect(func():show_earlier_events_playtest(dialog,events.values()))
  var can_rehearse_losses=draft.data.settings.permadeath and not draft.recruits_before_chapter(selected).is_empty()
  var show_direction=func(inbound: bool):
   test_events.visible=inbound and (events.size()>1 or (can_rehearse_losses and not events.is_empty()))
   for child in cards.get_children():cards.remove_child(child);child.queue_free()
   story_link_group(cards,dialog,incoming if inbound else outgoing,inbound)
  var earlier=action(controls,"Events used here",show_direction.bind(true))
  earlier.name="EditorStoryLinkIncoming"
  var later=action(controls,"Consequences elsewhere",show_direction.bind(false))
  later.name="EditorStoryLinkOutgoing"
  var directions=ButtonGroup.new()
  for button in [earlier,later]:
   button.toggle_mode=true
   button.button_group=directions
  layout.add_child(test_events)
  layout.add_child(cards)
  var default=earlier if not incoming.is_empty() else later
  default.set_pressed_no_signal(true)
  show_direction.call(default==earlier)
 popup_editor_dialog(dialog,Vector2i(544,424))

func story_link_group(panel: VBoxContainer,dialog: AcceptDialog,links: Array,incoming: bool):
 if links.is_empty():
  heading(panel,"This chapter has no consequences from other battles." if incoming else "This chapter has no consequences in other battles.",17)
  return
 panel.add_theme_constant_override("separation",12)
 for link in links:
  var card=VBoxContainer.new()
  card.add_theme_constant_override("separation",4)
  panel.add_child(card)
  var counterpart=link.source if incoming else link.target
  var title="Missing source chapter"
  if counterpart>=0:title="%02d · %s"%[counterpart+1,draft.data.chapters[counterpart].level.title]
  heading(card,title,18)
  var condition="Completed" if link.seen else "Missed"
  var phase="Opening" if link.at=="opening" else "Closing"
  heading(card,"%s · %s · %s"%[link.name,condition,phase],16)
  if not link.effects.is_empty():heading(card," · ".join(link.effects),15)
  var controls=row(card)
  var target="OutcomeSource%d"%link.slot
  action(controls,"Edit consequence",func():
   jump_to_story_link.call_deferred(dialog,link.target,target)).name="EditorOpenLinkedOutcome_%d_%d"%[link.target,link.slot]
  if incoming and link.source>=0:
   action(controls,"Show source",func():
    jump_to_story_link.call_deferred(dialog,link.source,"EditorStoryLinks",link.event)).name="EditorOpenLinkSource_%d_%d"%[link.target,link.slot]
  if link.crossing and link.source>=0:
   action(controls,"Preview crossing",func():
    dialog.hide();dialog.queue_free()
    crossing_preview_requested.emit.call_deferred(link.target,link.slot)).name="EditorPreviewLinkedCrossing_%d_%d"%[link.target,link.slot]
  elif link.source>=0:
   action(controls,"Test outcome",func():show_linked_playtest(dialog,link)).name="EditorTestLinkedOutcome_%d_%d"%[link.target,link.slot]

func show_linked_playtest(links: AcceptDialog,link: Dictionary):
 links.hide()
 var dialog=AcceptDialog.new()
 dialog.name="EditorLinkedPlaytest";dialog.title="Test a linked outcome"
 dialog.ok_button_text="Back to linked chapters"
 add_child(dialog)
 var layout=VBoxContainer.new();layout.add_theme_constant_override("separation",8);dialog.add_child(layout)
 var level_record=draft.data.chapters[link.target].level
 heading(layout,"%02d · %s"%[link.target+1,level_record.title],22)
 heading(layout,"%s · %s"%[draft.data.chapters[link.source].level.title,link.name],17)
 var matching: Button
 for completed in [link.seen,not link.seen]:
  var title="Play with event completed" if completed else "Play with event missed"
  var button=action(layout,title,func():
   dialog.hide();dialog.queue_free();links.queue_free()
   linked_playtest_requested.emit.call_deferred(link.target,link.slot,completed))
  button.name="EditorPlayLinkedCompleted" if completed else "EditorPlayLinkedMissed"
  if completed==link.seen:matching=button
 var back=func():
  dialog.hide();dialog.queue_free()
  links.popup()
 dialog.confirmed.connect(back);dialog.canceled.connect(back)
 popup_editor_dialog(dialog,Vector2i(460,230))
 matching.grab_focus()

func show_earlier_events_playtest(links: AcceptDialog,events: Array):
 links.hide()
 var chapter_index=selected
 var chapter_key: String=chapter().key
 var previous=rehearsal_state if rehearsal_state.get("chapter")==chapter_key else {}
 var dialog=ConfirmationDialog.new();dialog.name="EditorEarlierEventsPlaytest";dialog.title="Play with earlier events"
 dialog.dialog_hide_on_ok=false;dialog.ok_button_text="Start test";dialog.get_cancel_button().text="Back"
 add_child(dialog)
 dialog.add_button("Resume test",false,"resume").name="EditorResumeEarlierEvents"
 var panel=VBoxContainer.new();panel.add_theme_constant_override("separation",8);dialog.add_child(panel)
 heading(panel,level().title,22)
 heading(panel,"This combination uses its own save.",16)
 var events_panel=panel
 var loss_choices: VBoxContainer
 var tabs: TabContainer
 var candidates=draft.recruits_before_chapter(chapter_index) if draft.data.settings.permadeath else []
 if not candidates.is_empty():
  tabs=TabContainer.new()
  tabs.name="EditorRehearsalHistoryTabs"
  panel.add_child(tabs)
  events_panel=VBoxContainer.new();events_panel.name="Earlier events";tabs.add_child(events_panel)
  var losses_panel=VBoxContainer.new();losses_panel.name="Fallen allies";tabs.add_child(losses_panel)
  heading(losses_panel,"Choose who fell in the previous chapter.",16)
  loss_choices=fallen_checkboxes(losses_panel,candidates,"EditorHistoryFallen_")
  loss_choices.get_parent().follow_focus=true
  var label_losses=func():
   var count=checked_fallen(loss_choices).size()
   tabs.set_tab_title(1,"Fallen allies (%d)"%count if count>0 else "Fallen allies")
  for toggle in loss_choices.get_children():
   toggle.button_pressed=toggle.get_meta("recruit") in previous.get("losses",[])
   toggle.toggled.connect(func(_pressed):label_losses.call())
  label_losses.call()
  var marked=loss_choices.get_children().filter(func(toggle):return toggle.button_pressed)
  if not marked.is_empty():
   tabs.tab_changed.connect(func(_tab):
    await get_tree().process_frame
    if is_instance_valid(loss_choices) and loss_choices.is_visible_in_tree():
     loss_choices.get_parent().ensure_control_visible(marked[0]),CONNECT_ONE_SHOT)
 var scroll=ScrollContainer.new();scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
 scroll.follow_focus=true;scroll.custom_minimum_size.y=216
 events_panel.add_child(scroll)
 var choices=VBoxContainer.new();choices.size_flags_horizontal=SIZE_EXPAND_FILL;scroll.add_child(choices)
 var boxes=[]
 var sources=events.map(func(link):return link.source)
 for source in range(chapter_index):
  if source not in sources:continue
  heading(choices,"%02d · %s"%[source+1,draft.data.chapters[source].level.title],17)
  for link in events:
   if link.source!=source:continue
   var identity=[draft.data.chapters[source].key,link.event]
   var event=CheckButton.new();event.name="EditorEarlierEvent%d"%link.slot
   event.text=link.name;event.clip_text=true;event.tooltip_text=link.name
   event.button_pressed=identity in previous.get("events",[])
   choices.add_child(event);boxes.append({"check":event,"slot":link.slot,"identity":identity})
 if is_instance_valid(tabs):
  var label_events=func():
   var count=boxes.filter(func(choice):return choice.check.button_pressed).size()
   tabs.set_tab_title(0,"Earlier events (%d)"%count if count>0 else "Earlier events")
  for entry in boxes:
   entry.check.toggled.connect(func(_pressed):label_events.call())
  label_events.call()
 var submit=func(resume: bool):
  var checked=boxes.filter(func(entry):return entry.check.button_pressed)
  var selected_slots=checked.map(func(entry):return entry.slot)
  var fallen=checked_fallen(loss_choices) if is_instance_valid(loss_choices) else []
  rehearsal_state.clear()
  rehearsal_state.merge({"chapter":chapter_key,"events":checked.map(func(entry):return entry.identity),"losses":fallen})
  remember_playtest()
  dialog.hide();dialog.queue_free();links.queue_free()
  earlier_events_playtest_requested.emit.call_deferred(chapter_index,selected_slots,fallen,resume)
 dialog.confirmed.connect(func():submit.call(false))
 dialog.custom_action.connect(func(key):
  if key=="resume":submit.call(true))
 dialog.canceled.connect(func():
  dialog.hide();dialog.queue_free()
  links.popup())
 popup_editor_dialog(dialog,Vector2i(544,432))
 var first_checked=boxes.find_custom(func(entry):return entry.check.button_pressed)
 var focus: Control=boxes[maxi(0,first_checked)].check
 await get_tree().process_frame
 if is_instance_valid(focus):
  scroll.ensure_control_visible(focus)
  focus.grab_focus()

func jump_to_story_link(dialog: AcceptDialog,index: int,target_name: String,event: String=""):
 dialog.hide();dialog.queue_free()
 active_tab=book.get_tab_idx_from_control(book.get_node("Story"))
 select_chapter(index)
 if not event.is_empty():target_name=open_story_source(event)
 await focus_story_control(target_name)

func focus_story_control(target_name: String):
 var target=book.find_child(target_name,true,false) as Control
 await get_tree().process_frame
 await get_tree().process_frame
 if not is_instance_valid(target) or not target.is_visible_in_tree():return
 var scroll=book.get_current_tab_control() as ScrollContainer
 var anchor=tile_event_panel if target_name=="EditorTileScene" else target
 target.grab_focus()
 var position=scroll.get_global_transform().affine_inverse()*anchor.get_global_transform().origin
 scroll.scroll_vertical=maxi(0,roundi(scroll.scroll_vertical+position.y)-8)
 await get_tree().process_frame
 if is_instance_valid(anchor) and is_instance_valid(scroll):scroll.ensure_control_visible(anchor)

func open_story_source(event: String) -> String:
 var layout=level()
 var site=Draft.Outcomes.source_site(layout,event)
 if site>=0:
  selected_site_scene=site
  build_tile_dialogue(tile_event_panel,layout)
  return "EditorTileScene"
 if event==Draft.Outcomes.DISPATCH:
  book.current_tab=0
  return "EditorDispatch"
 if event.begins_with("@ally_talk_"):
  var talk=layout.get("ally_talks",[]).find_custom(func(entry):return entry.id==event.trim_prefix("@ally_talk_"))
  if talk>=0:return "EditorAllyTalk_%d_0"%talk
 if event.begins_with("@exchange_"):
  var scene=chapter().get("exchanges",[]).find_custom(func(entry):return "@exchange_%s_%s"%[entry.kind,entry.recruit]==event)
  if scene>=0:return "EditorEncounterSpeaker%d"%scene
 if event.begins_with("@talk_"):
  var recruit=event.trim_prefix("@talk_")
  var enemies=layout.enemies+layout.hard_enemies
  var encounter=enemies.find_custom(func(enemy):return enemy.get("parley",{}).get("recruit","")==recruit)
  if encounter>=0:
   selected_enemy=encounter
   book.current_tab=book.get_tab_idx_from_control(encounter_panel.get_parent())
   return "EditorEncounter"
 return "EditorStoryLinks"

func build_encounter_dialogue(panel: VBoxContainer,record: Dictionary):
 for child in panel.get_children():panel.remove_child(child);child.queue_free()
 heading(panel,"Personal encounters",21)
 var scenes=record.get("exchanges",[])
 var people=draft.data.recruits
 var names=people.map(func(person):return person.id)
 for index in scenes.size():
  var scene=scenes[index]
  var row_controls=row(panel)
  var recruit=choice(names,scene.recruit,func(value):
   scene.recruit=value;scene.erase("expression");build_encounter_dialogue(panel,record);changed())
  recruit.name="EditorEncounterSpeaker"+str(index)
  recruit.fit_to_longest_item=false;recruit.clip_text=true;recruit.size_flags_horizontal=SIZE_EXPAND_FILL
  for option in people.size():recruit.set_item_text(option,people[option].name)
  row_controls.add_child(recruit)
  var trigger=choice(["commander","heal"],scene.kind,func(value):scene.kind=value;build_encounter_dialogue(panel,record);changed())
  trigger.name="EditorEncounterTrigger"+str(index)
  trigger.set_item_text(0,"Faces the commander");trigger.set_item_text(1,"Heals an ally")
  row_controls.add_child(trigger)
  action(row_controls,"Remove",func():
   scenes.remove_at(index)
   if scenes.is_empty():record.erase("exchanges")
   build_encounter_dialogue(panel,record);changed())
  var identity=Draft.CharterArt.identity(people[names.find(scene.recruit)])
  var moods=portrait_library.dialogue_expressions.get(identity,{}).keys()
  if not moods.is_empty():
   var expression=choice([""]+moods,scene.get("expression",""),func(value):
    if value.is_empty():scene.erase("expression")
    else:scene.expression=value
    changed())
   expression.set_item_text(0,"Neutral")
   expression.name="EditorEncounterExpression"+str(index)
   field_label(panel,"Recruit expression",expression)
  var opening=line_edit(scene.line,"What the recruit says",160,func(value):scene.line=value;changed())
  opening.name="EditorEncounterLine"+str(index)
  field_label(panel,"Recruit’s line",opening)
  var reply=line_edit(scene.reply,"Optional reply",160,func(value):scene.reply=value;changed())
  reply.name="EditorEncounterReply"+str(index)
  field_label(panel,"Commander’s reply" if scene.kind=="commander" else "Patient’s reply",reply)
 action(panel,"Add personal encounter",func():
  for person in people:
   for kind in ["commander","heal"]:
    if scenes.any(func(scene):return scene.recruit==person.id and scene.kind==kind):continue
    scenes.append({"recruit":person.id,"kind":kind,"line":"","reply":""})
    record.exchanges=scenes;build_encounter_dialogue(panel,record);changed();return,scenes.size()>=Draft.Outcomes.ENCOUNTER_LIMIT)

func build_ally_dialogue(panel: VBoxContainer,layout: Dictionary,refresh_outcomes: Callable):
 for child in panel.get_children():panel.remove_child(child);child.queue_free()
 heading(panel,"Battlefield conversations",21)
 var talks=layout.get("ally_talks",[])
 var people=draft.data.recruits
 for index in talks.size():
  var talk=talks[index]
  var members=row(panel)
  for side in 2:
   var choices=people.filter(func(person):return person.id!=talk.members[1-side])
   var picker=choice(choices.map(func(person):return person.id),talk.members[side],func(id):
    talk.members[side]=id;build_ally_dialogue(panel,layout,refresh_outcomes);refresh_outcomes.call())
   picker.name="EditorAllyTalk_%d_%d"%[index,side]
   picker.fit_to_longest_item=false;picker.clip_text=true;picker.size_flags_horizontal=SIZE_EXPAND_FILL
   for option in choices.size():picker.set_item_text(option,choices[option].name)
   members.add_child(picker)
  action(members,"Remove",func():
   talks.remove_at(index)
   if talks.is_empty():layout.erase("ally_talks")
   grid.queue_redraw();build_ally_dialogue(panel,layout,refresh_outcomes);refresh_outcomes.call())
  var place=talk.get("rendezvous",{})
  var meet=CheckButton.new();meet.name="EditorAllyTalkMeet%d"%index
  meet.text="Meet at a tile";meet.button_pressed=not place.is_empty();panel.add_child(meet)
  meet.tooltip_text="One participant must stand on the marked tile with the other beside them."
  meet.toggled.connect(func(enabled):
   if enabled:
    var tile=layout.deployment_positions[0].duplicate() if not layout.deployment_positions.is_empty() else [0,0]
    talk.rendezvous={"name":"Meeting place","position":tile}
   else:talk.erase("rendezvous")
   grid.queue_redraw();build_ally_dialogue(panel,layout,refresh_outcomes);changed())
  if not place.is_empty():
   var name_field=line_edit(place.name,"Name on the terrain card",40,func(value):place.name=value;changed())
   name_field.name="EditorAllyTalkMeetName%d"%index
   field_label(panel,"Meeting place",name_field)
   var coordinates=row(panel)
   var dimensions=Vector2i(layout.map[0].length(),layout.map.size())
   for axis in 2:
    var field=spin(int(place.position[axis]),0,dimensions[axis]-1,func(value):
     place.position[axis]=int(value);grid.queue_redraw();changed())
    field.name="EditorAllyTalkMeetTile_%d_%d"%[index,axis]
    field_label(coordinates,"Tile X" if axis==0 else "Tile Y",field)
  dialogue_editor(panel,"EditorAllyTalkLines_%d"%index,112,func():return talk.lines,func(lines):
   var had_lines=not talk.lines.is_empty()
   talk.lines=lines
   if had_lines!=not lines.is_empty():refresh_outcomes.call()
   else:changed())
 action(panel,"Add battlefield conversation",func():
  var ids=talks.map(func(entry):return entry.id)
  var number=1
  while "conversation_%02d"%number in ids:number+=1
  for first in people:
   for second in people:
    if first.id==second.id or talks.any(func(entry):return first.id in entry.members and second.id in entry.members):continue
    talks.append({"id":"conversation_%02d"%number,"members":[first.id,second.id],"lines":[]})
    layout.ally_talks=talks;build_ally_dialogue(panel,layout,refresh_outcomes);changed();return
 ,talks.size()>=Draft.Rules.Parley.ALLY_TALK_LIMIT).name="EditorAddAllyTalk"

func build_outcomes(panel: VBoxContainer,record: Dictionary):
 for child in panel.get_children():panel.remove_child(child);child.queue_free()
 heading(panel,"Battlefield consequences",21)
 var list=record.get("outcomes",[])
 var spans=draft.bridge_spans(selected) if list.any(func(beat):return beat.at=="opening") else []
 for kind in ["opening","closing"]:
  var sources=Draft.Outcomes.branches(draft.data,selected,kind)
  for index in list.size():
   var beat=list[index]
   if beat.at!=kind:continue
   var controls=row(panel)
   var picker=OptionButton.new();picker.name="OutcomeSource"+str(index);controls.add_child(picker)
   picker.clip_text=true;picker.fit_to_longest_item=false;picker.size_flags_horizontal=SIZE_EXPAND_FILL
   picker.add_item("Choose a battle event")
   for source in sources:
    picker.add_item(source.label)
    if source.chapter==beat.chapter and source.event==beat.event:picker.select(picker.item_count-1)
   picker.item_selected.connect(func(value):
    if value<1:return
    beat.chapter=sources[value-1].chapter;beat.event=sources[value-1].event;changed())
   var condition=choice(["Completed","Missed"],"Completed" if beat.seen else "Missed",func(value):beat.seen=value=="Completed";changed())
   controls.add_child(condition)
   action(controls,"Remove",func():
    list.remove_at(index)
    if list.is_empty():record.erase("outcomes")
    build_outcomes(panel,record);changed())
   if kind=="opening":
    if not spans.is_empty() or beat.has("bridge"):
     var bridge=OptionButton.new();bridge.name="OutcomeBridge"+str(index)
     bridge.add_item("None")
     var chosen=Draft.Outcomes.bridge_tiles(beat.bridge).map(Draft.Rules.Winch.point) if beat.has("bridge") else []
     for span in spans:
      var first: Vector2i=span.front();var last: Vector2i=span.back()
      var caption="Bridge at (%d, %d)"%[first.x,first.y] if span.size()==1 else "Bridge from (%d, %d) to (%d, %d)"%[first.x,first.y,last.x,last.y]
      bridge.add_item(caption)
      if span==chosen:bridge.select(bridge.item_count-1)
     if beat.has("bridge") and bridge.selected==0:
      bridge.add_item("Missing crossing");bridge.select(bridge.item_count-1);bridge.set_item_disabled(bridge.selected,true)
     field_label(panel,"Bridge ready at deployment",bridge)
     var crossing_name=line_edit(beat.get("bridge_name",""),"Optional name on the map",Draft.Outcomes.BRIDGE_NAME_LIMIT,func(value):
      if not beat.has("bridge"):return
      if value.strip_edges().is_empty():beat.erase("bridge_name")
      else:beat.bridge_name=value
      changed())
     crossing_name.name="OutcomeBridgeName"+str(index)
     var crossing_controls=row(panel)
     field_label(crossing_controls,"Crossing name",crossing_name)
     crossing_controls.visible=beat.has("bridge")
     bridge.item_selected.connect(func(value):
      if value==0:
       beat.erase("bridge");beat.erase("bridge_name");crossing_name.text=""
      else:
       var tiles=spans[value-1].map(func(tile):return [tile.x,tile.y])
       beat.bridge=tiles[0] if tiles.size()==1 else tiles
      crossing_controls.visible=beat.has("bridge")
      changed())
    var ferries=Draft.Rules.Ferries.sites(record.level)
    if not ferries.is_empty() or beat.has("ferry"):
     var names={"":"None"}
     for site in ferries:names[site.id]=site.ferry.name.capitalize()
     var current_ferry=beat.get("ferry","")
     if not names.has(current_ferry):names[current_ferry]="Missing ferry"
     var launch=choice(names.keys(),current_ferry,func(value):
      if value.is_empty():beat.erase("ferry")
      else:beat.ferry=value
      changed())
     launch.name="OutcomeFerry"+str(index)
     for number in launch.item_count:launch.set_item_text(number,names[launch.get_item_metadata(number)])
     field_label(panel,"Ferry ready at deployment",launch)
    var signals=Draft.Rules.Fog.opening_signal_sites(record.level)
    if not signals.is_empty() or beat.has("signal"):
     var names={"":"None"}
     for site in signals:names[site.id]=tile_scene_label(site)
     var current_signal=beat.get("signal","")
     if not names.has(current_signal):names[current_signal]="Missing signal"
     var light=choice(names.keys(),current_signal,func(value):
      if value.is_empty():beat.erase("signal")
      else:beat.signal=value
      changed())
     light.name="OutcomeSignal"+str(index)
     for number in light.item_count:light.set_item_text(number,names[light.get_item_metadata(number)])
     field_label(panel,"Signal lit at deployment",light)
    var chests=Draft.Rules.Treasure.chests(record.level)
    if not chests.is_empty() or beat.has("cache"):
     var names={"":"None"}
     for site in chests:names[site.id]=site.chest.name.capitalize()
     var current_cache=beat.get("cache","")
     if not names.has(current_cache):names[current_cache]="Missing chest"
     var cache=choice(names.keys(),current_cache,func(value):
      if value.is_empty():beat.erase("cache")
      else:beat.cache=value
      changed())
     cache.name="OutcomeCache"+str(index)
     for number in cache.item_count:cache.set_item_text(number,names[cache.get_item_metadata(number)])
     field_label(panel,"Stock chest at deployment",cache)
    build_outcome_supply_raid(panel,record,beat,index)
    var prisoners=Draft.Rules.Civilians.holding_sites(record.level)
    if not prisoners.is_empty() or beat.has("prisoner"):
     var names={"":"None"}
     for site in prisoners:names[site.id]=site.escort.name
     var current=beat.get("prisoner","")
     if not names.has(current):names[current]="Missing civilian"
     var detention=choice(names.keys(),current,func(value):
      if value.is_empty():beat.erase("prisoner")
      else:beat.prisoner=value
      changed())
     detention.name="OutcomePrisoner"+str(index)
     detention.tooltip_text="This civilian starts in their holding pen when the earlier event matches. Free them and escort them to shelter."
     for number in detention.item_count:detention.set_item_text(number,names[detention.get_item_metadata(number)])
     field_label(panel,"Prisoner held at deployment",detention)
    build_reserve_route(panel,record,beat,index)
    if record.level.has("flood") or beat.has("hazard_turn"):
     var hazard=spin(beat.get("hazard_turn",0),0,99,func(value):
      if value==0:beat.erase("hazard_turn")
      else:beat.hazard_turn=int(value)
      changed())
     hazard.name="OutcomeHazardTurn%d"%index
     hazard.tooltip_text="Replace the first enemy phase of the scheduled hazard when this outcome applies. 0 uses the original phase."
     field_label(panel,"Alternate first hazard phase",hazard)
    build_forward_approach(panel,record,beat,index)
    if Draft.Rules.Surrender.supports_truce(record.level) or beat.has("truce"):
     var truce=CheckButton.new();truce.name="OutcomeTruce"+str(index)
     truce.text="Allow a commander’s ceasefire"
     truce.tooltip_text="An adjacent ally can offer a ceasefire with Field surrender enabled and every standard held."
     truce.button_pressed=beat.get("truce",false);panel.add_child(truce)
     truce.toggled.connect(func(enabled):
      if enabled:beat.truce=true
      else:beat.erase("truce")
      changed())
    var posts=draft.local_guard_posts(selected)
    if not posts.is_empty() or beat.has("guard"):
     var guard=beat.get("guard",{})
     var assigned=choice([""]+posts.keys(),guard.get("standard",""),func(key):
      if key.is_empty():beat.erase("guard")
      else:beat.guard=guard.merged({"standard":key,"company":guard.get("company","Local watch")},true)
      build_outcomes(panel,record);changed())
     assigned.set_item_text(0,"No local company")
     for n in posts.size():assigned.set_item_text(n+1,posts[posts.keys()[n]].label)
     field_label(panel,"Local company holds",assigned)
     if not guard.is_empty():
      field_label(panel,"Company name",line_edit(guard.company,"Name on the standard",55,func(value):guard.company=value;changed()))
      var base:String=Draft.Rules.Watch.JOBS[0]
      var watch_job=choice(Draft.Rules.Watch.JOBS,guard.get("job",base),func(value):
       if value==base:guard.erase("job")
       else:guard.job=value
       changed())
      watch_job.name="EditorLocalWatchClass"
      watch_job.tooltip_text="Used when Local watch patrols is on."
      field_label(panel,"Watch class",watch_job)
   dialogue_editor(panel,"OutcomeDialogue"+str(index),76,func():return beat.lines,func(lines):beat.lines=lines;changed(),kind)
  action(panel,"Add "+kind+" consequence",func():
   var source=sources[-1]
   list.append({"at":kind,"chapter":source.chapter,"event":source.event,"seen":true,"lines":[]})
   record.outcomes=list;build_outcomes(panel,record);changed(),sources.is_empty() or list.size()>=Draft.Outcomes.BRANCH_LIMIT)

func build_reserve_route(panel: VBoxContainer,record: Dictionary,beat: Dictionary,index: int):
 var choices={}
 for entry in draft.timed_reserves(record.level):choices[entry.name]=entry.position
 var route=beat.get("reserve_route",{})
 if choices.is_empty() and route.is_empty():return
 var name=route.get("name","")
 var options=[""]+choices.keys()
 if name not in options:options.append(name)
 var reserve=choice(options,name,func(value):
  if value.is_empty():beat.erase("reserve_route")
  else:beat.reserve_route={"name":value,"position":choices[value].duplicate()}
  build_outcomes(panel,record);changed())
 reserve.name="OutcomeReserveRoute%d"%index
 reserve.set_item_text(0,"None")
 if not name.is_empty() and not choices.has(name):reserve.set_item_disabled(options.find(name),true)
 field_label(panel,"Change reserve arrival",reserve)
 if route.is_empty():return
 var turn=spin(route.get("turn",0),0,99,func(value):
  if value==0:route.erase("turn")
  else:route.turn=int(value)
  changed())
 turn.name="OutcomeReserveTurn%d"%index
 turn.tooltip_text="0 uses the reserve’s original turn. The arrival phase stays the same."
 field_label(panel,"Arrival turn (0 keeps original)",turn)
 var coordinates=row(panel)
 var dimensions=Vector2i(record.level.map[0].length(),record.level.map.size())
 for axis in 2:
  var position=spin(route.position[axis],0,dimensions[axis]-1,func(value):route.position[axis]=int(value);changed())
  position.name="OutcomeReserveTile_%d_%d"%[index,axis]
  field_label(coordinates,"Arrival X" if axis==0 else "Arrival Y",position)

func build_outcome_supply_raid(panel: VBoxContainer,record: Dictionary,beat: Dictionary,index: int):
 var posts={}
 for site in Draft.Rules.SupplyPosts.sites(record.level):posts[site.id]=site.supply_post
 var order=beat.get("supply_raid",{})
 if posts.is_empty() and order.is_empty():return
 var current=order.get("site","")
 var options=[""]+posts.keys()
 if current not in options:options.append(current)
 var picker=choice(options,current,func(value):
  if value.is_empty():beat.erase("supply_raid")
  else:
   var original=int(posts[value].turn)
   beat.supply_raid={"site":value,"turn":original+1 if original<99 else 98}
  build_outcomes(panel,record);changed())
 picker.name="OutcomeSupplyRaid%d"%index
 picker.clip_text=true;picker.fit_to_longest_item=false
 picker.set_item_text(0,"None")
 for i in range(1,options.size()):
  var post=posts.get(options[i],{})
  picker.set_item_text(i,post.get("name","Missing supply post"))
  picker.set_item_disabled(i,post.is_empty())
 field_label(panel,"Change Supply Raid",picker)
 if order.is_empty():return
 var turn=spin(order.turn,1,99,func(value):order.turn=int(value);changed())
 turn.name="OutcomeSupplyRaidTurn%d"%index
 turn.tooltip_text="Enemy phase when this raid order takes effect. Retry pressure and the raider’s arrival still apply."
 field_label(panel,"Alternate Raid Phase",turn)

func build_forward_approach(panel: VBoxContainer,record: Dictionary,beat: Dictionary,index: int):
 var authored=beat.get("approach",{})
 var enabled=CheckButton.new();enabled.name="OutcomeForwardApproach"+str(index)
 enabled.text="Offer a forward approach";enabled.button_pressed=not authored.is_empty();panel.add_child(enabled)
 enabled.tooltip_text="When this opening consequence applies, Positions can move the last one or two slots here."
 enabled.toggled.connect(func(value):
  if value:beat.approach={"name":"Forward approach","positions":[[0,0]]}
  else:beat.erase("approach")
  build_outcomes(panel,record);changed())
 if authored.is_empty():return
 field_label(panel,"Approach name",line_edit(authored.name,"Name on Positions",40,func(value):authored.name=value;changed()))
 var dimensions=Vector2i(record.level.map[0].length(),record.level.map.size())
 for i in authored.positions.size():
  var center=authored.positions[i]
  var coordinates=row(panel)
  for axis in 2:
   var field=spin(center[axis],0,dimensions[axis]-1,func(value):center[axis]=int(value);changed())
   field.name="OutcomeForwardTile_%d_%d_%d"%[index,i,axis]
   field_label(coordinates,"Tile %d %s"%[i+1,"X" if axis==0 else "Y"],field)
  if i==1:action(coordinates,"Remove",func():
   authored.positions.pop_back();build_outcomes(panel,record);changed())
 if authored.positions.size()==1:
  action(panel,"Add second forward tile",func():
   authored.positions.append([0,0]);build_outcomes(panel,record);changed())

func build_section_relief(panel: VBoxContainer,record: Dictionary):
 for child in panel.get_children():panel.remove_child(child);child.queue_free()
 heading(panel,"Relief company",21)
 var automatic=CheckButton.new();automatic.name="EditorSectionReliefDefault"
 automatic.text="Use scheduled relief";automatic.button_pressed=not record.has("relief_company");panel.add_child(automatic)
 automatic.toggled.connect(func(value):
  if value:record.erase("relief_company")
  else:record.relief_company=[]
  changed();build_section_relief(panel,record)
  panel.get_node("EditorSectionReliefDefault").grab_focus())
 if automatic.button_pressed:
  heading(panel,"Recruits scheduled for this chapter and the next can arrive when the section begins.",15)
  return
 heading(panel,"Choose which recruits reach this rally point under the section restart rules.",15)
 var assigned=record.relief_company
 var eligible=[]
 for person in draft.data.recruits:
  if person.id in assigned:
   var entry=row(panel)
   heading(entry,person.name,16).size_flags_horizontal=SIZE_EXPAND_FILL
   action(entry,"Remove",func():
    assigned.erase(person.id);changed();build_section_relief(panel,record)).name="EditorRemoveRelief_"+person.id
  elif person.id!="lyra" and (person.chapter.is_empty() or draft.index_for(person.chapter)>=selected):
   eligible.append(person)
 if eligible.is_empty():return
 var options=row(panel)
 var picker=choice(eligible.map(func(person):return person.id),eligible[0].id,Callable())
 picker.name="EditorReliefRecruit";picker.fit_to_longest_item=false;picker.clip_text=true;picker.size_flags_horizontal=SIZE_EXPAND_FILL
 for index in eligible.size():picker.set_item_text(index,eligible[index].name)
 options.add_child(picker)
 action(options,"Add to relief",func():
  assigned.append(picker.get_selected_metadata());changed();build_section_relief(panel,record)).name="EditorAddRelief"

func build_section_story(panel: VBoxContainer,record: Dictionary):
 heading(panel,"Section dialogue",21)
 var definitions=record.section_scenes if record.has("section_scenes") else draft.section_scene_defaults(int(record.source))
 for kind in Draft.SECTION_SCENES:
  if selected==0 and kind=="relief" and not definitions.has(kind):continue
  var scene=definitions.get(kind,{"title":"","lines":[]})
  heading(panel,Draft.SECTION_SCENES[kind],17)
  var title=line_edit(scene.title,"Scene title",100,func(value):
   scene.title=value;definitions[kind]=scene;record.section_scenes=definitions;changed())
  title.name="EditorSectionTitle_"+kind;panel.add_child(title)
  dialogue_editor(panel,"EditorSectionLines_"+kind,110,func():return scene.lines,func(lines):
   scene.lines=lines;definitions[kind]=scene;record.section_scenes=definitions;changed())

func build_route(panel: VBoxContainer) -> Callable:
 heading(panel,"Click the chart to place this chapter’s pin. Select a seal to edit its chapter.",16)
 var atlas_actions=row(panel)
 var feedback=heading(panel,"",15);feedback.name="EditorAtlasStatus"
 action(atlas_actions,"Open atlas image",func():open_route_atlas(panel,feedback)).name="EditorOpenAtlas"
 action(atlas_actions,"Restore original atlas",func():
  draft.data.erase("route_atlas");changed();rebuild(),not draft.data.has("route_atlas")).name="EditorRestoreAtlas"
 action(atlas_actions,"Add blank war table",add_blank_war_table,draft.data.chapters.size()>=Draft.MAX_CHAPTERS).name="EditorAddBlankWarTable"
 var chart=Route.new();chart.name="EditorRouteChart"
 panel.add_child(chart)
 var refresh_survey=build_route_survey(panel,chart)
 chart.configure(draft.data.chapters.map(func(record):return record.level),selected,true,PackedInt32Array(),0,draft.route_texture())
 chart.enable_pin_editor()
 chart.chapter_selected.connect(select_chapter)
 var position=level().route_position
 var coordinates=row(panel)
 var x=spin(roundi(position[0]*100),0,100,func(value):chart.place_pin(Vector2(value/100.0,chart.positions[chart.selected].y)))
 var y=spin(roundi(position[1]*100),0,100,func(value):chart.place_pin(Vector2(chart.positions[chart.selected].x,value/100.0)))
 x.name="EditorRouteX";y.name="EditorRouteY"
 field_label(coordinates,"Pin X %",x);field_label(coordinates,"Pin Y %",y)
 var note=line_edit(draft.route_note(selected),"Optional note for the chapter briefing",Draft.MAX_ROUTE_NOTE,func(value):
  level().route_note=value.strip_edges();changed())
 note.name="EditorRouteNote"
 field_label(row(panel),"Atlas note",note)
 build_fork_controls(panel)
 chart.pin_placed.connect(func(index,point):
  draft.data.chapters[index].level.route_position=[point.x,point.y]
  x.set_value_no_signal(roundi(point.x*100));y.set_value_no_signal(roundi(point.y*100))
  note.text=draft.route_note(index)
  refresh_survey.call();changed())
 if level().presentation!="valley_table":
  var site=choice([""]+Draft.ROUTE_TERRAIN,level().get("route_terrain",""),func(value):
   if value.is_empty():level().erase("route_terrain")
   else:level().route_terrain=value
   refresh_survey.call();changed())
  site.name="EditorRouteTerrain"
  site.set_item_text(0,"Use the table’s terrain")
  for index in Draft.ROUTE_TERRAIN.size():
   site.set_item_text(index+1,Draft.Rules.TERRAIN_PROFILES[Draft.ROUTE_TERRAIN[index]].name)
  field_label(row(panel),"Terrain on later war tables",site)
  var arena=CheckButton.new()
  arena.name="EditorRouteArena"
  arena.text="Reuse this environment on later war tables"
  arena.button_pressed=Draft.Valley.reuses_route_arena(level())
  panel.add_child(arena)
  arena.toggled.connect(func(value):
   if value==Draft.Valley.default_route_arena(level()):level().erase("route_arena")
   else:level().route_arena=value
   refresh_survey.call();changed())
 refresh_survey.call()
 return refresh_survey

func build_fork_controls(panel: VBoxContainer):
 var layout=level()
 var fits=selected+3<draft.data.chapters.size()
 if not fits and not layout.has("march_fork"):return
 var toggle=CheckButton.new();toggle.name="EditorMarchFork";toggle.text="Offer a choice of two operations after victory"
 toggle.button_pressed=layout.has("march_fork");panel.add_child(toggle)
 toggle.toggled.connect(func(enabled):
  if enabled:
   var roads=[]
   for offset in [1,2]:
    var record=draft.data.chapters[selected+offset]
    roads.append({"mission":record.key,"order":"Lead the company to "+record.level.place+"."})
   layout.march_fork={"brief":"Two operations need a company. Where will you lead the march?","roads":roads}
  else:layout.erase("march_fork")
  changed();rebuild())
 if not layout.has("march_fork") or not fits:return
 var fork=layout.march_fork
 heading(panel,"Council briefing",17)
 panel.add_child(multiline(fork.brief,80,func(value):fork.brief=value;changed()))
 var reunion=draft.data.chapters[selected+3].level
 heading(panel,"The roads meet at "+reunion.place+".",16)
 var reserves=[""]
 for enemy in reunion.enemies+reunion.hard_enemies:
  if Draft.Rules.delayed_enemy(enemy) and not enemy.get("name","").is_empty():reserves.append(enemy.name)
 for road in 2:
  var order=fork.roads[road]
  var record=draft.data.chapters[selected+road+1]
  heading(panel,"Road %d · %s"%[road+1,record.level.title],20)
  if order.mission!=record.key:
   action(panel,"Reconnect to "+record.level.title,func():order.mission=record.key;changed();rebuild())
  panel.add_child(multiline(order.order,64,func(value):order.order=value;changed()))
  var reserve=choice(reserves,order.get("stop_reserve",""),func(value):
   if value.is_empty():order.erase("stop_reserve")
   else:order.stop_reserve=value
   changed())
  reserve.name="EditorMarchReserve"+str(road+1);reserve.set_item_text(0,"None")
  field_label(row(panel),"Reserve cut off at reunion",reserve)

func build_route_survey(panel: VBoxContainer,chart: Control) -> Callable:
 var tables=draft.data.chapters.filter(func(record):return record.level.presentation=="valley_table")
 if tables.is_empty():return func():pass
 var picker=OptionButton.new();picker.name="EditorRouteSurvey"
 picker.custom_minimum_size.y=42;picker.fit_to_longest_item=false;picker.clip_text=true
 picker.add_item("Off")
 picker.select(0)
 for record in tables:
  picker.add_item("%02d · %s"%[draft.index_for(record.key)+1,record.level.title])
  picker.set_item_metadata(picker.item_count-1,record.key)
  if record.key==survey_chapter:picker.select(picker.item_count-1)
 field_label(row(panel),"War-table overlay",picker)
 var location=heading(panel,"",15);location.name="EditorRouteSurveyTile"
 var preview=action(panel,"Preview arena",func():
  var index=draft.index_for(picker.get_selected_metadata())
  arena_preview_requested.emit(index,chart.survey_cells[selected],true))
 preview.name="EditorPreviewRouteArena"
 var require=CheckButton.new();require.name="EditorRequireRouteStandard";require.text="Require this pin as a standard";panel.add_child(require)
 var refresh=func():
  var key=picker.get_selected_metadata()
  var index=draft.index_for(key) if key is String else -1
  var battle=draft.battle_level(index) if index>=0 else {}
  chart.set_war_table_overlay(battle)
  location.visible=index>=0
  preview.visible=index>=0
  require.hide()
  if index>=0:
   picker.set_item_text(picker.selected,"%02d · %s"%[index+1,draft.data.chapters[index].level.title])
   var tile=chart.survey_cells[selected]
   var terrain_symbol=chart.survey_terrain[tile.y][tile.x]
   var terrain=Draft.Rules.TERRAIN_PROFILES[terrain_symbol].name
   location.text="Selected pin · %s · %s"%[Draft.Valley.survey_mark(tile),terrain]
   var earlier=draft.data.chapters.map(func(record):return record.level)
   var arena=Draft.Valley.arena_at(earlier,index,tile,terrain_symbol,chart.survey_size)
   if arena.reused:location.text+=" · "+arena.environment.capitalize()+" arena"
   var authored=draft.data.chapters[index].level
   var pins=authored.get("extra_standard_pins",[])
   var pinned=chapter().key in pins
   var full=authored.get("extra_standards",[]).size()+pins.size()>=Draft.MAX_EXTRA_STANDARDS
   var eligible=index>selected and level().presentation!="valley_table" and battle.objective=="seize"
   require.visible=eligible or pinned
   require.set_pressed_no_signal(pinned)
   require.disabled=not pinned and (not eligible or tile in chart.survey_standards or full)
 picker.item_selected.connect(func(_selected):
  var key=picker.get_selected_metadata()
  survey_chapter=key if key is String else ""
  refresh.call())
 require.toggled.connect(func(enabled):
  if not require.visible or require.disabled:return
  var index=draft.index_for(picker.get_selected_metadata())
  var battle=draft.data.chapters[index].level
  var pins=battle.get("extra_standard_pins",[])
  if enabled:
   pins.append(chapter().key);battle.extra_standard_pins=pins
  else:
   pins.erase(chapter().key)
   if pins.is_empty():battle.erase("extra_standard_pins")
  refresh.call();changed())
 return refresh

func open_route_atlas(parent: Node,feedback: Label):
 var limit=Draft.Atlas.MAX_FILE_BYTES
 if OS.has_feature("web"):
  open_browser_file(parent,feedback,limit,".png,.jpg,.jpeg,image/png,image/jpeg",true,func(encoded):
   import_route_atlas(Marshalls.base64_to_raw(encoded),feedback))
  return
 var picker=campaign_file_picker(parent,false,"*.png,*.jpg,*.jpeg","Atlas images")
 picker.file_selected.connect(func(path):
  var file=FileAccess.open(path,FileAccess.READ)
  if file==null:feedback.text="Could not open the atlas image.";return
  var length=file.get_length()
  if length>limit:feedback.text="The atlas image exceeds 6 MB.";file.close();return
  var image=file.get_buffer(length);file.close()
  import_route_atlas(image,feedback))
 picker.popup_centered_ratio(.72)

func import_route_atlas(bytes: PackedByteArray,feedback: Label):
 var packed=Draft.Atlas.pack(bytes)
 if packed.has("error"):feedback.text=packed.error;return
 var candidate=draft.data.duplicate()
 candidate.route_atlas=packed.encoded
 if JSON.stringify(candidate,"  ",true,true).length()>Draft.MAX_DRAFT_LENGTH:
  feedback.text="The atlas would make the campaign file too large.";return
 draft.data.route_atlas=packed.encoded
 changed();rebuild()

func build_phase_scenes(panel: VBoxContainer,record: Dictionary):
 for child in panel.get_children():panel.remove_child(child);child.queue_free()
 heading(panel,"Battle dialogue",21)
 var scenes=record.get("phase_scenes",[])
 var actions=row(panel)
 action(actions,"Add phase scene",func():
  var ids=scenes.map(func(scene):return scene.id)
  var number=1
  while "scene_%02d"%number in ids:number+=1
  scenes.append({"id":"scene_%02d"%number,"turn":1,"phase":"player","lines":[]})
  record.phase_scenes=scenes
  selected_scene=scenes.size()-1;changed();build_phase_scenes(panel,record),scenes.size()>=Draft.MAX_PHASE_SCENES).name="EditorAddPhaseScene"
 if scenes.is_empty():return
 selected_scene=clampi(selected_scene,0,scenes.size()-1)
 var index=selected_scene
 var scene=scenes[index]
 action(actions,"Remove phase scene",func():confirm_remove_battle_scene(scenes,index,"phase",build_phase_scenes.bind(panel,record)))
 var picker=OptionButton.new();picker.name="EditorPhaseScene";picker.custom_minimum_size.y=42
 for stored in scenes:picker.add_item(phase_scene_label(stored))
 picker.select(index);picker.item_selected.connect(func(value):selected_scene=value;build_phase_scenes(panel,record));panel.add_child(picker)
 var trigger=row(panel)
 var turn=spin(int(scene.turn),1,99,func(value):
  scene.turn=int(value);picker.set_item_text(index,phase_scene_label(scene));changed())
 turn.name="EditorPhaseSceneTurn";field_label(trigger,"Turn",turn)
 var phase=choice(["player","enemy"],scene.phase,func(value):
  scene.phase=value;picker.set_item_text(index,phase_scene_label(scene));changed())
 phase.name="EditorPhaseScenePhase";field_label(trigger,"Phase",phase)
 var weather_options=Draft.PHASE_SCENE_WEATHER
 var weather=choice(weather_options.keys(),scene.get("weather",""),func(value):
  if value.is_empty():scene.erase("weather")
  else:scene.weather=value
  picker.set_item_text(index,phase_scene_label(scene));changed())
 for option in weather.item_count:weather.set_item_text(option,weather_options[weather.get_item_metadata(option)])
 weather.name="EditorPhaseSceneWeather"
 weather.tooltip_text="Requires the chosen weather to be active when the phase or battlefield event begins."
 field_label(row(panel),"Weather",weather)
 var defense=CheckButton.new();defense.name="EditorPhaseSceneDefense"
 defense.text="When a standards defense begins"
 defense.tooltip_text="Plays once when all required standards are held at the start of the enemy phase."
 defense.button_pressed=scene.get("on_defense",false)
 panel.add_child(defense)
 var countermarch=CheckButton.new();countermarch.name="EditorPhaseSceneCountermarch"
 countermarch.text="When the enemy moves to retake the primary standard"
 countermarch.tooltip_text="Plays once at the start of an enemy phase while an ally holds the primary standard and an enemy with the retake order can act."
 countermarch.button_pressed=scene.get("on_countermarch",false)
 panel.add_child(countermarch)
 var sync_trigger=func():
  var reactive=defense.button_pressed or countermarch.button_pressed
  turn.editable=not reactive;phase.disabled=reactive
  picker.set_item_text(index,phase_scene_label(scene))
 sync_trigger.call()
 defense.toggled.connect(func(enabled):
  if enabled:
   scene.on_defense=true;scene.erase("on_countermarch");countermarch.set_pressed_no_signal(false)
  else:scene.erase("on_defense")
  sync_trigger.call();changed())
 countermarch.toggled.connect(func(enabled):
  if enabled:
   scene.on_countermarch=true;scene.erase("on_defense");defense.set_pressed_no_signal(false)
  else:scene.erase("on_countermarch")
  sync_trigger.call();changed())
 dialogue_editor(panel,"EditorPhaseSceneLines",132,func():return scene.lines,func(lines):scene.lines=lines;changed())

func phase_scene_label(scene: Dictionary) -> String:
 var label="Turn %d · %s phase"%[scene.turn,scene.phase.capitalize()]
 if scene.get("on_defense",false):label="Defense begins"
 if scene.get("on_countermarch",false):label="Enemy retakes the standard"
 var weather: String=scene.get("weather","")
 return label if weather.is_empty() else label+" · "+weather.capitalize()

func confirm_remove_battle_scene(scenes: Array,index: int,trigger: String,refresh: Callable,on_remove=Callable()):
 var dialog=ConfirmationDialog.new();dialog.title="Remove this %s scene?"%trigger
 dialog.dialog_text="This removes its dialogue and trigger."
 add_child(dialog);dialog.popup_centered()
 dialog.confirmed.connect(func():
  if on_remove.is_valid():on_remove.call(scenes[index])
  scenes.remove_at(index);refresh_tile_scene_markers();changed();refresh.call();dialog.queue_free())
 dialog.canceled.connect(dialog.queue_free)

func add_tile_event(layout: Dictionary,point: Vector2i) -> bool:
 var scenes=layout.get("site_scenes",[])
 if scenes.size()>=Draft.MAX_SITE_SCENES:return false
 var ids=scenes.map(func(scene):return scene.id)
 var number=1
 while "site_%02d"%number in ids:number+=1
 scenes.append({"id":"site_%02d"%number,"position":[point.x,point.y],"lines":[]})
 layout.site_scenes=scenes
 selected_site_scene=scenes.size()-1;refresh_tile_scene_markers();changed()
 return true

func open_tile_event(point: Vector2i,create_missing=true):
 var layout=level()
 var scenes=layout.get("site_scenes",[])
 var index=scenes.find_custom(func(site):return same_tile(draft.site_position(selected,site),point))
 if index>=0:selected_site_scene=index
 elif create_missing and not add_tile_event(layout,point):
  grid_help.text="This battle already has %d tile events."%Draft.MAX_SITE_SCENES
  return
 await show_tile_events()

func show_tile_events():
 var panel=tile_event_panel
 var story_page=tile_event_panel.get_parent().get_parent() as ScrollContainer
 book.current_tab=book.get_tab_idx_from_control(story_page)
 build_tile_dialogue(panel,level())
 var target=panel.get_node_or_null("EditorTileScene") as Control
 if target==null:target=panel.find_child("EditorAddTileScene",true,false) as Control
 await get_tree().process_frame
 if is_instance_valid(target) and target.is_visible_in_tree():
  target.grab_focus()
  story_page.scroll_vertical=roundi(panel.position.y)

func build_tile_dialogue(panel: VBoxContainer,layout: Dictionary):
 for child in panel.get_children():panel.remove_child(child);child.queue_free()
 heading(panel,"Tile events",21)
 var scenes=layout.get("site_scenes",[])
 var actions=row(panel)
 action(actions,"Add tile scene",func():
  if add_tile_event(layout,grid.cursor):build_tile_dialogue(panel,layout),scenes.size()>=Draft.MAX_SITE_SCENES).name="EditorAddTileScene"
 if scenes.is_empty():return
 selected_site_scene=clampi(selected_site_scene,0,scenes.size()-1)
 var index=selected_site_scene
 var scene=scenes[index]
 var position=draft.site_position(selected,scene)
 var map_bounds=Rect2i(Vector2i.ZERO,grid.board_size())
 var locate=action(actions,"Show on map",func():
  focus_battle_tile(Draft.Rules.Winch.point(draft.site_position(selected,scene))))
 locate.name="EditorLocateTileScene"
 locate.disabled=not map_bounds.has_point(Draft.Rules.Winch.point(position))
 var ink=layout.get("field_setting","")=="storybook"
 var ink_seal=scene.get(Draft.Rules.InkSeals.FIELD,false)
 var treasure=Draft.Rules.Treasure
 var buried=scene.has(treasure.BURIED_CACHE)
 var command="Paint while standing on this tile." if ink else "Use the floodgate command while standing on this tile."
 if ink_seal:command="Binds the first grounded fighter left here at the end of an enemy phase."
 elif buried:command="Hidden in battle. The dialogue plays when a search finds the cache."
 elif scene.has("siege"):command="The dialogue plays the first time either army fires."
 elif not scene.has("floodgate"):command="Triggers when a standing ally finishes an action on the tile."
 heading(panel,command,15)
 action(actions,"Remove tile scene",func():
  confirm_remove_battle_scene(scenes,index,"tile",build_tile_dialogue.bind(panel,layout),func(removed):
   if removed.id==Draft.Rules.Flood.stop_scene(layout):layout.flood.erase("stop_scene")
   if removed.id==Draft.Rules.Crosswinds.stop_scene(layout):layout.crosswinds.erase("windbreak")
   for linked_site in scenes:
    if linked_site.get(Draft.Rules.Winch.DISCOVER_FROM,"")==removed.id:linked_site.erase(Draft.Rules.Winch.DISCOVER_FROM)))
 var picker=OptionButton.new();picker.name="EditorTileScene";picker.custom_minimum_size.y=42
 for stored in scenes:picker.add_item(tile_scene_label(stored))
 picker.select(index);picker.item_selected.connect(func(value):selected_site_scene=value;build_tile_dialogue(panel,layout));panel.add_child(picker)
 if layout.presentation=="valley_table":add_site_route_picker(panel,layout,scene)
 var site_name=line_edit(scene.get("name",""),"Optional name on the battlefield",Draft.SITE_NAME_LIMIT,func(value):
  var name=value.strip_edges()
  if name.is_empty():scene.erase("name")
  else:scene.name=name
  picker.set_item_text(index,tile_scene_label(scene));changed())
 site_name.name="EditorTileSceneName"
 field_label(panel,"Site name",site_name)
 if not buried and not ink_seal and not ["chest","barrier","siege","floodgate","armory","escort","engine_anchor","ferry"].any(func(key):return scene.has(key)):
  var action_label=line_edit(scene.get("action_label",""),"Optional · e.g. Read the orders",Draft.SITE_NAME_LIMIT,func(value):
   var text=value.strip_edges()
   if text.is_empty():scene.erase("action_label")
   else:scene.action_label=text
   changed())
  action_label.name="EditorTileActionLabel"
  field_label(panel,"Action button",action_label)
 var trigger=row(panel)
 for axis in 2:
  var title="X tile" if axis==0 else "Y tile"
  var bounds=Draft.MAX_BOARD.x if axis==0 else Draft.MAX_BOARD.y
  var coordinate=spin(int(position[axis]),0,bounds-1,func(value):
   scene.position[axis]=int(value);picker.set_item_text(index,tile_scene_label(scene))
   locate.disabled=not map_bounds.has_point(Draft.Rules.Winch.point(scene.position))
   refresh_tile_scene_markers();changed())
  coordinate.editable=not scene.has("route_key")
  coordinate.name="EditorTileScene"+str(axis)
  field_label(trigger,title,coordinate)
 if layout.presentation!="valley_table" and (buried or treasure.can_bury_at(scene)):
  add_buried_cache_controls(panel,layout,scene)
  if buried:
   dialogue_editor(panel,"EditorTileSceneLines",132,func():return scene.lines,func(lines):scene.lines=lines;changed(),"opening")
   return
 if ink:
  var seal=CheckButton.new();seal.name="EditorInkSeal";seal.text="Place an ink seal"
  seal.button_pressed=ink_seal;panel.add_child(seal)
  seal.toggled.connect(func(enabled):
   if enabled:scene[Draft.Rules.InkSeals.FIELD]=true
   else:scene.erase(Draft.Rules.InkSeals.FIELD)
   build_tile_dialogue(panel,layout);changed())
  if ink_seal:return
 var keepers=layout.enemies.slice(1).filter(func(foe):return not foe.get("name","").is_empty() and not foe.has("parley")).map(func(foe):return foe.name)
 if not keepers.is_empty() or scene.has("chest"):
  var locked=CheckButton.new();locked.text="Place a locked chest";locked.button_pressed=scene.has("chest");panel.add_child(locked)
  locked.toggled.connect(func(enabled):
   if enabled:scene.chest={"name":"supply chest","keeper":keepers[0],"ingots":1}
   else:scene.erase("chest")
   build_tile_dialogue(panel,layout);changed())
  if scene.has("chest"):
   var box=scene.chest
   field_label(panel,"Chest name",line_edit(box.name,"Name on the lid",40,func(value):box.name=value;changed()))
   field_label(panel,"Keyholder",choice(keepers,box.keeper,func(value):box.keeper=value;changed()))
   field_label(panel,"Smithing ingots",spin(box.ingots,1,5,func(value):box.ingots=int(value);changed()))
   if layout.presentation!="valley_table":
    var raids=CheckButton.new();raids.name="EditorChestRaid";raids.text="Order the keyholder to take this chest"
    raids.button_pressed=box.has("raid");panel.add_child(raids)
    raids.toggled.connect(func(enabled):
     if enabled:box.raid={"turn":2,"exit":[layout.map[0].length()-1,int(scene.position[1])]}
     else:box.erase("raid")
     build_tile_dialogue(panel,layout);changed())
    if box.has("raid"):
     field_label(panel,"First enemy phase",spin(box.raid.turn,1,99,func(value):box.raid.turn=int(value);changed()))
     var escape_coordinates=row(panel)
     for axis in 2:
      var bound=layout.map[0].length() if axis==0 else layout.map.size()
      field_label(escape_coordinates,"Escape X" if axis==0 else "Escape Y",spin(box.raid.exit[axis],0,bound-1,func(value):box.raid.exit[axis]=int(value);changed()))
 if layout.presentation!="valley_table":
  var traveling=CheckButton.new();traveling.text="Escort a civilian to shelter";traveling.button_pressed=scene.has("escort");panel.add_child(traveling)
  traveling.toggled.connect(func(enabled):
   if enabled:scene.escort={"name":"Town runner","shelter":scene.position.duplicate()}
   else:scene.erase("escort")
   build_tile_dialogue(panel,layout);changed())
  if scene.has("escort"):
   field_label(panel,"Civilian name",line_edit(scene.escort.name,"Name on the field",40,func(value):scene.escort.name=value;changed()))
   var shelter=row(panel)
   for axis in 2:
    var coord=spin(scene.escort.shelter[axis],0,(layout.map[0].length() if axis==0 else layout.map.size())-1,func(value):
     scene.escort.shelter[axis]=int(value);changed())
    field_label(shelter,"Shelter X" if axis==0 else "Shelter Y",coord)
   var approach=CheckButton.new();approach.name="EditorApproachOccupiedShelter"
   approach.text="Approach an occupied shelter";approach.button_pressed=scene.escort.get("approach_occupied_shelter",false);panel.add_child(approach)
   approach.tooltip_text="The civilian follows the road and waits beside the shelter until armed enemies leave the destination."
   approach.toggled.connect(func(enabled):
    if enabled:scene.escort.approach_occupied_shelter=true
    else:scene.escort.erase("approach_occupied_shelter")
    changed())
   var alternate=CheckButton.new();alternate.name="EditorEscortRefuge"
   alternate.text="Allow a second refuge";alternate.button_pressed=scene.escort.has("refuge");panel.add_child(alternate)
   alternate.toggled.connect(func(enabled):
    if enabled:scene.escort.refuge={"name":"the lamp room","position":scene.position.duplicate()}
    else:scene.escort.erase("refuge")
    build_tile_dialogue(panel,layout);changed())
   if scene.escort.has("refuge"):
    var refuge=scene.escort.refuge
    var refuge_name=line_edit(refuge.name,"Name on the battlefield",40,func(value):refuge.name=value;changed())
    refuge_name.name="EditorRefugeName"
    field_label(panel,"Refuge name",refuge_name)
    var coordinates=row(panel)
    for axis in 2:
     var limit=layout.map[0].length() if axis==0 else layout.map.size()
     var tile=spin(refuge.position[axis],0,limit-1,func(value):refuge.position[axis]=int(value);changed())
     tile.name="EditorRefuge"+str(axis)
     field_label(coordinates,"Refuge X" if axis==0 else "Refuge Y",tile)
    heading(panel,"Dialogue at the second refuge",16)
    dialogue_editor(panel,"EditorRefugeLines",100,func():return refuge.get("lines",[]),func(lines):
     if lines.is_empty():refuge.erase("lines")
     else:refuge.lines=lines
     changed())
   var holding=CheckButton.new();holding.name="EditorEscortHolding"
   holding.text="Allow rescue after detention";holding.button_pressed=scene.escort.has("holding");panel.add_child(holding)
   holding.toggled.connect(func(enabled):
    if enabled:scene.escort.holding={"name":"the holding pen","position":scene.position.duplicate()}
    else:scene.escort.erase("holding")
    build_tile_dialogue(panel,layout);changed())
   if scene.escort.has("holding"):
    var pen=scene.escort.holding
    field_label(panel,"Holding pen",line_edit(pen.name,"Name on the battlefield",40,func(value):pen.name=value;changed()))
    var coordinates=row(panel)
    for axis in 2:
     var limit=layout.map[0].length() if axis==0 else layout.map.size()
     var tile=spin(pen.position[axis],0,limit-1,func(value):pen.position[axis]=int(value);changed())
     tile.name="EditorHolding"+str(axis)
     field_label(coordinates,"Pen X" if axis==0 else "Pen Y",tile)
 if layout.objective=="defend" or scene.has("reading"):
  var reading=CheckButton.new();reading.name="EditorReading";reading.text="Count toward a public reading victory"
  reading.button_pressed=scene.has("reading");panel.add_child(reading)
  reading.toggled.connect(func(enabled):
   if enabled:scene.reading="Public lectern"
   else:scene.erase("reading");scene.erase("reading_prop")
   build_tile_dialogue(panel,layout);changed())
  if scene.has("reading"):
   var props=preload("res://scripts/reading_desks.gd").PLACES
   var landmark=choice(props,scene.get("reading_prop","lectern"),func(value):
    if value=="lectern":scene.erase("reading_prop")
    else:scene.reading_prop=value
    changed())
   field_label(panel,"Lectern landmark",landmark)
   field_label(panel,"Reading place",line_edit(scene.reading,"Name on the map",40,func(value):scene.reading=value;changed()))
 var signal_control=CheckButton.new();signal_control.name="EditorSignalLight";signal_control.text="Light a signal after an action on this tile"
 signal_control.button_pressed=scene.get("signal_light",false);panel.add_child(signal_control)
 var sight=Draft.Rules.Fog
 var signal_row=row(panel)
 var range_field=spin(sight.signal_radius(scene),sight.SIGNAL_MIN,sight.SIGNAL_MAX,func(value):
  if value==sight.SIGNAL_DEFAULT:scene.erase("signal_range")
  else:scene.signal_range=int(value)
  changed())
 range_field.name="EditorSignalRange";range_field.suffix="tiles"
 field_label(signal_row,"Signal radius",range_field)
 var contest=CheckButton.new();contest.name="EditorSignalContestable"
 contest.text="Enemy pursuers can darken this lamp"
 contest.tooltip_text="With Contested signal lamps on, an enemy that reaches this tile can spend an action to put the light out."
 contest.button_pressed=scene.get(sight.CONTESTABLE,false)
 contest.visible=signal_control.button_pressed and not scene.get("signal_relay",false)
 panel.add_child(contest)
 contest.toggled.connect(func(enabled):
  if enabled:scene[sight.CONTESTABLE]=true
  else:scene.erase(sight.CONTESTABLE)
  picker.set_item_text(index,tile_scene_label(scene))
  changed())
 var relay_control=CheckButton.new();relay_control.name="EditorSignalRelay";relay_control.text="Count toward a signal relay victory"
 relay_control.button_pressed=scene.get("signal_relay",false);panel.add_child(relay_control)
 relay_control.visible=(layout.objective=="survive" and signal_control.button_pressed) or relay_control.button_pressed
 relay_control.toggled.connect(func(enabled):
  if enabled:scene.signal_relay=true
  else:scene.erase("signal_relay")
  relay_control.visible=(layout.objective=="survive" and signal_control.button_pressed) or enabled
  contest.visible=signal_control.button_pressed and not enabled
  picker.set_item_text(index,tile_scene_label(scene))
  changed())
 var signal_dialogue_hint=heading(panel,"Write {visitor} in the dialogue to name the ally who lights this signal.",15)
 signal_dialogue_hint.visible=signal_control.button_pressed
 signal_row.visible=signal_control.button_pressed
 var reflector=CheckButton.new();reflector.name="EditorSignalReflector"
 reflector.text="Add a turnable reflector";reflector.button_pressed=scene.has(sight.REFLECTOR)
 reflector.visible=signal_control.button_pressed and not relay_control.button_pressed
 panel.add_child(reflector)
 reflector.toggled.connect(func(enabled):
  if enabled:
   var other=layout.objective_position.duplicate()
   if Draft.Rules.Winch.point(other)==Draft.Rules.Winch.point(scene.position):other=layout.deployment_positions[0].duplicate()
   scene[sight.REFLECTOR]={"rest":scene.position.duplicate(),"rest_name":"courtyard","turned":other,"turned_name":"gate"}
  else:scene.erase(sight.REFLECTOR)
  build_tile_dialogue(panel,layout);changed())
 if scene.has(sight.REFLECTOR):build_reflector_beams(panel,layout,scene[sight.REFLECTOR])
 relay_control.toggled.connect(func(enabled):
  if enabled and scene.has(sight.REFLECTOR):
   scene.erase(sight.REFLECTOR);build_tile_dialogue(panel,layout);changed()
  else:reflector.visible=signal_control.button_pressed and not enabled)
 signal_control.toggled.connect(func(enabled):
  if enabled:scene.signal_light=true
  else:
   scene.erase("signal_light");scene.erase("signal_range");scene.erase("signal_relay")
   scene.erase(sight.CONTESTABLE)
   contest.set_pressed_no_signal(false)
   var had_reflector=scene.erase(sight.REFLECTOR)
   relay_control.set_pressed_no_signal(false)
   range_field.set_value_no_signal(sight.SIGNAL_DEFAULT)
   if had_reflector:build_tile_dialogue(panel,layout);changed();return
  signal_row.visible=enabled;signal_dialogue_hint.visible=enabled
  reflector.visible=enabled and not relay_control.button_pressed
  relay_control.visible=enabled and layout.objective=="survive"
  contest.visible=enabled and not relay_control.button_pressed
  picker.set_item_text(index,tile_scene_label(scene))
  changed())
 var refill=CheckButton.new();refill.name="EditorTileSceneTonics";refill.text="Refill the visiting ally’s field tonics"
 refill.button_pressed=scene.get("refill_tonics",false);panel.add_child(refill)
 refill.toggled.connect(func(value):
  if value:scene.refill_tonics=true
  else:scene.erase("refill_tonics")
  changed())
 if layout.presentation=="battlefield":
  var anchor=CheckButton.new();anchor.name="EditorEngineAnchor";anchor.text="Place an engine anchor"
  anchor.button_pressed=scene.has("engine_anchor");panel.add_child(anchor)
  anchor.toggled.connect(func(enabled):
   if enabled:scene.engine_anchor={"network":"sun_engine","name":"engine anchor"}
   else:scene.erase("engine_anchor")
   build_tile_dialogue(panel,layout);changed())
  if scene.has("engine_anchor"):
   field_label(panel,"Anchor name",line_edit(scene.engine_anchor.name,"Name on the field",40,func(value):scene.engine_anchor.name=value;changed()))
   field_label(panel,"Anchor network",line_edit(scene.engine_anchor.network,"Network ID",32,func(value):scene.engine_anchor.network=value;changed()))
 var ferry=CheckButton.new();ferry.name="EditorFieldFerry";ferry.text="Place a ferry route"
 ferry.button_pressed=scene.has("ferry");panel.add_child(ferry)
 ferry.toggled.connect(func(enabled):
  if enabled:scene.ferry={"name":"ferry","other_berth":scene.position.duplicate()}
  else:scene.erase("ferry")
  build_tile_dialogue(panel,layout);changed())
 if scene.has("ferry"):
  field_label(panel,"Ferry name",line_edit(scene.ferry.name,"Name at the berth",40,func(value):scene.ferry.name=value;changed()))
  var passengers=CheckButton.new();passengers.name="EditorFerryEscort";passengers.text="Carry nearby civilians"
  passengers.button_pressed=scene.ferry.get("escort",false);panel.add_child(passengers)
  passengers.tooltip_text="An ally at the moored boat can take one nearby civilian along."
  passengers.toggled.connect(func(enabled):
   if enabled:scene.ferry.escort=true
   else:scene.ferry.erase("escort")
   changed())
  var coordinates=row(panel)
  for axis in 2:
   var bound=layout.map[0].length() if axis==0 else layout.map.size()
   var coord=spin(scene.ferry.other_berth[axis],0,bound-1,func(value):scene.ferry.other_berth[axis]=int(value);changed())
   coord.name="EditorFerryBerth"+str(axis)
   field_label(coordinates,"Far berth X" if axis==0 else "Far berth Y",coord)
 var raiders=Draft.Rules.SupplyPosts.candidates(layout)
 if not raiders.is_empty() or scene.has("supply_post"):
  var supply=CheckButton.new();supply.name="EditorSupplyPost";supply.text="Place a supply post under threat"
  supply.button_pressed=scene.has("supply_post");panel.add_child(supply)
  supply.toggled.connect(func(enabled):
   if enabled and not raiders.is_empty():
    var first=raiders[0]
    scene.supply_post={"name":"Field supplies","raider":first.name,"turn":maxi(2,int(first.get("arrival_turn",1)))}
   else:scene.erase("supply_post")
   build_tile_dialogue(panel,layout);changed())
  if scene.has("supply_post"):
   var post=scene.supply_post
   var names=raiders.map(func(foe):return foe.name)
   if post.raider not in names:names.push_front(post.raider)
   field_label(panel,"Supply post name",line_edit(post.name,"Name on the field",40,func(value):post.name=value;changed()))
   var raider=choice(names,post.raider,func(value):
    post.raider=value
    for foe in raiders:
     if foe.name==value:post.turn=maxi(post.turn,int(foe.get("arrival_turn",1)))
    build_tile_dialogue(panel,layout);changed())
   raider.name="EditorSupplyRaider";raider.clip_text=true;raider.fit_to_longest_item=false
   field_label(panel,"Assigned raider",raider)
   var turn=spin(post.turn,1,99,func(value):post.turn=int(value);changed())
   turn.name="EditorSupplyRaidTurn";field_label(panel,"Earliest enemy phase",turn)
 if layout.presentation!="valley_table":add_armory_controls(panel,layout,scene)
 if layout.presentation!="valley_table":
  var siege=CheckButton.new();siege.name="EditorSiegeBell";siege.text="Place a siege station"
  siege.button_pressed=scene.has("siege");panel.add_child(siege)
  siege.toggled.connect(func(enabled):
   if enabled:scene.siege={"name":"Tide bell","charges":2}
   else:scene.erase("siege")
   build_tile_dialogue(panel,layout);changed())
  if scene.has("siege"):
   var windlass=Draft.Rules.Bells.is_windlass(scene)
   var station_kind=choice(["Tide bell","Windlass"],"Windlass" if windlass else "Tide bell",func(value):
    if value=="Windlass":scene.siege.kind=Draft.Rules.Bells.WINDLASS
    else:scene.siege.erase("kind")
    if scene.siege.name in ["Tide bell","Windlass"]:scene.siege.name=value
    build_tile_dialogue(panel,layout);changed())
   station_kind.name="EditorSiegeKind";field_label(panel,"Station type",station_kind)
   field_label(panel,"Station name",line_edit(scene.siege.name,"Name on the map",40,func(value):scene.siege.name=value;changed()))
   field_label(panel,"Bolts" if windlass else "Charges",spin(scene.siege.charges,1,5,func(value):scene.siege.charges=int(value);changed()))
  var wall=CheckButton.new();wall.name="EditorBreakableWall";wall.text="Place a breakable structure"
  wall.button_pressed=scene.has("barrier");panel.add_child(wall)
  wall.toggled.connect(func(enabled):
   if enabled:scene.barrier={"name":"Timber partition","strength":3}
   else:scene.erase("barrier")
   build_tile_dialogue(panel,layout);changed())
  if scene.has("barrier"):
   var kind=choice(["Wall","Bridge deck"],"Bridge deck" if Draft.Rules.Barriers.is_bridge(scene) else "Wall",func(value):
    if value=="Bridge deck":scene.barrier.collapse=true
    else:scene.barrier.erase("collapse")
    changed())
   kind.name="EditorBreakableStructure"
   field_label(panel,"Structure",kind)
   field_label(panel,"Name",line_edit(scene.barrier.name,"Name on the map",40,func(value):scene.barrier.name=value;changed()))
   field_label(panel,"Strength",spin(scene.barrier.strength,1,9,func(value):scene.barrier.strength=int(value);changed()))
  var winch=CheckButton.new();winch.name="EditorSiteWinch";winch.text="Open a gate or lower a footbridge"
  if ink:
   winch.text="Open a paper passage or footbridge"
   winch.tooltip_text="Target an adjacent wall with open ground directly beyond it to create a Draw a door command."
  winch.button_pressed=scene.has("opens_tile");panel.add_child(winch)
  winch.toggled.connect(func(enabled):
   if enabled:scene.opens_tile=scene.position.duplicate()
   else:
    scene.erase("opens_tile")
    scene.erase(Draft.Rules.Winch.TWO_SIDED_DOOR)
   build_tile_dialogue(panel,layout);changed())
  if scene.has("opens_tile"):
   var target_row=row(panel)
   for axis in 2:
    var coordinate=spin(scene.opens_tile[axis],0,(layout.map[0].length() if axis==0 else layout.map.size())-1,func(value):
     scene.opens_tile[axis]=int(value);changed())
    field_label(target_row,"Target X" if axis==0 else "Target Y",coordinate)
   if ink:
    var paired=CheckButton.new();paired.name="EditorTwoSidedDoor";paired.text="Draw from either side"
    paired.button_pressed=scene.get(Draft.Rules.Winch.TWO_SIDED_DOOR,false)
    paired.tooltip_text="Places a second well directly across the paper wall. Either well opens the same door."
    paired.toggled.connect(func(enabled):
     if enabled:scene[Draft.Rules.Winch.TWO_SIDED_DOOR]=true
     else:scene.erase(Draft.Rules.Winch.TWO_SIDED_DOOR)
     changed())
    panel.add_child(paired)
  var floodgate=CheckButton.new();floodgate.name="EditorFloodgate";floodgate.text="Draw an ink road" if ink else "Lower a floodgate deck"
  floodgate.button_pressed=scene.has("floodgate");panel.add_child(floodgate)
  floodgate.toggled.connect(func(enabled):
   if enabled:scene.floodgate={"direction":"east","length":Draft.Rules.Winch.MIN_SPAN}
   else:
    scene.erase("floodgate");scene.erase(Draft.Rules.Winch.DISCOVER_FROM)
   build_tile_dialogue(panel,layout);refresh_floodgate_drawing();changed())
  if scene.has("floodgate"):
   var gate=scene.floodgate
   var direction=choice(Draft.Rules.Winch.FLOOD_DIRECTIONS.keys(),gate.direction,func(value):
    gate.direction=value;picker.set_item_text(index,tile_scene_label(scene));refresh_floodgate_drawing();changed())
   direction.name="EditorFloodgateDirection"
   field_label(panel,"Direction from the control",direction)
   var length=spin(gate.length,Draft.Rules.Winch.MIN_SPAN,Draft.Rules.Winch.MAX_SPAN,func(value):gate.length=int(value);refresh_floodgate_drawing();changed())
   length.name="EditorFloodgateLength"
   field_label(panel,"Forward tiles" if ink else "Water tiles to span",length)
   if ink:
    var conceal=site_clue_picker(layout,scene,func():picker.set_item_text(index,tile_scene_label(scene)))
    conceal.name="EditorInkClue"
    conceal.tooltip_text="Choose a dialogue tile the player must read before the well appears."
    field_label(panel,"Reveal well after reading",conceal)
    var shapes={"Straight":0,"Bend left":-1,"Bend right":1}
    var bend=choice(shapes.keys(),shapes.find_key(int(gate.get("jog",0))),func(value):
     if shapes[value]==0:gate.erase("jog")
     else:gate.jog=shapes[value]
     refresh_floodgate_drawing();changed())
    bend.name="EditorInkRoadBend"
    bend.tooltip_text="Adds one sideways tile halfway across the river, measured from the direction of the stroke."
    field_label(panel,"Road shape",bend)
    var scout=CheckButton.new();scout.name="EditorInkScoutLanding";scout.text="Scout landing before painting"
    scout.button_pressed=gate.get(Draft.Rules.Winch.SCOUT_LANDING,false)
    scout.tooltip_text="When fog is active, the company must see the destination bank to paint a road toward it."
    scout.toggled.connect(func(enabled):
     if enabled:gate[Draft.Rules.Winch.SCOUT_LANDING]=true
     else:gate.erase(Draft.Rules.Winch.SCOUT_LANDING)
     changed())
    panel.add_child(scout)
    var light=spin(gate.get("light_radius",0),0,Draft.Rules.Fog.SIGNAL_MAX,func(value):
     if value==0:
      gate.erase("light_radius")
      gate.erase("light_turns")
     else:gate.light_radius=int(value)
     changed())
    light.name="EditorInkRoadLight"
    light.tooltip_text="Sight beyond the landing. Zero lights only the crossing and landing."
    field_label(panel,"Far-bank light radius",light)
    var bank_turns=spin(gate.get("light_turns",0),0,Draft.Rules.Winch.MAX_INK_TURNS,func(value):
     if value==0:gate.erase("light_turns")
     else:gate.light_turns=int(value)
     changed())
    bank_turns.name="EditorInkBankLightTurns"
    bank_turns.editable=gate.has("light_radius")
    light.value_changed.connect(func(value):
     bank_turns.editable=value>0
     if value==0:bank_turns.set_value_no_signal(0))
    bank_turns.tooltip_text="Player turns before the extra sight fades. Zero keeps it lit while the crossing is open."
    field_label(panel,"Turns of far-bank light",bank_turns)
    var press=CheckButton.new();press.name="EditorInkPress"
    press.text="Place an ink press on the far bank"
    press.button_pressed=gate.get(Draft.Rules.Winch.PRESS,false)
    press.disabled=not gate.has("ink_turns")
    press.tooltip_text="A unit on the landing can spend one action to stop the road from fading and end its extra light."
    press.toggled.connect(func(enabled):
     if enabled:gate[Draft.Rules.Winch.PRESS]=true
     else:gate.erase(Draft.Rules.Winch.PRESS)
     changed())
    var ink_turns=spin(gate.get("ink_turns",0),0,Draft.Rules.Winch.MAX_INK_TURNS,func(value):
     if value==0:
      gate.erase("ink_turns")
      gate.erase(Draft.Rules.Winch.PRESS)
      press.set_pressed_no_signal(false)
     else:gate.ink_turns=int(value)
     press.disabled=value==0
     changed())
    ink_turns.name="EditorInkRoadTurns"
    ink_turns.tooltip_text="Player turns until the ink fades. Zero keeps the road open. An occupied road stays open until a later turn."
    field_label(panel,"Turns before ink fades",ink_turns)
    panel.add_child(press)
    var returns=CheckButton.new();returns.name="EditorReturnInkWell"
    returns.text="Paint from either bank";returns.button_pressed=Draft.Rules.Winch.has_return_well(scene)
    returns.tooltip_text="A second inkwell appears at the landing. The two wells share one road, its ink and its expiry. Light reaches both banks."
    panel.add_child(returns)
    returns.toggled.connect(func(value):
     if value:gate.return_well=true
     else:gate.erase("return_well")
     refresh_floodgate_drawing();changed())
    var supply=line_edit(gate.get("ink_supply",""),"Independent ink well",40,func(value):
     var name=value.strip_edges()
     if name.is_empty():gate.erase("ink_supply")
     else:gate.ink_supply=name
     changed())
    supply.name="EditorInkSupply"
    supply.tooltip_text="Roads with the same supply compete for one stroke. Put roads on the same tile with different directions to make a forked well."
    field_label(panel,"Shared ink supply",supply)
    var branches=Draft.Rules.Winch.branches_at(layout,scene)
    if not branches.is_empty() or gate.get(Draft.Rules.Winch.REWRITE,false):
     var rewrite=CheckButton.new();rewrite.name="EditorRewriteInk"
     rewrite.text="Let this well redirect its ink"
     rewrite.button_pressed=Draft.Rules.Winch.rewritable(layout,scene) or gate.get(Draft.Rules.Winch.REWRITE,false)
     rewrite.tooltip_text="A unit at the well can redraw toward another bank in one action if the existing crossing is clear."
     rewrite.toggled.connect(func(enabled):
      for branch in Draft.Rules.Winch.branches_at(layout,scene)+[scene]:
       branch.floodgate.erase(Draft.Rules.Winch.REWRITE)
      if enabled:gate[Draft.Rules.Winch.REWRITE]=true
      changed())
     panel.add_child(rewrite)
    var pigment=choice(["Default"]+Draft.Rules.Winch.INK_PIGMENTS.keys(),gate.get("ink_pigment","Default"),func(value):
     if value=="Default":gate.erase("ink_pigment")
     else:gate.ink_pigment=value
     changed())
    pigment.name="EditorInkPigment"
    pigment.tooltip_text="Colors the well, the brush stroke and the finished road."
    field_label(panel,"Ink pigment",pigment)
    var shelter=CheckButton.new();shelter.name="EditorShelteredInkRoad"
    shelter.text="Fold paper cover along the road"
    shelter.button_pressed=gate.get("sheltered",false)
    shelter.tooltip_text="Grounded units on the painted span get Cover 2 and Avoid +10. The road still costs one point of movement for either army."
    shelter.toggled.connect(func(enabled):
     if enabled:gate.sheltered=true
     else:gate.erase("sheltered")
     changed())
    panel.add_child(shelter)
    var erasers=[""]+Draft.Rules.Winch.mobile_operators(layout)
    var assigned=gate.get("eraser","")
    if assigned not in erasers:erasers.append(assigned)
    var eraser=choice(erasers,assigned,func(value):
     if value.is_empty():gate.erase("eraser")
     else:gate.eraser=value
     changed())
    eraser.name="EditorInkEraser"
    eraser.set_item_text(0,"None")
    eraser.tooltip_text="With Enemy ink erasers on, this enemy can close the empty road from the far bank."
    field_label(panel,"Enemy ink eraser",eraser)
   else:
    var also_lift=CheckButton.new();also_lift.name="EditorLiftDeck";also_lift.text="Lift a linked deck";panel.add_child(also_lift)
    also_lift.button_pressed=gate.has("raises")
    also_lift.toggled.connect(func(enabled):
     if enabled:gate.raises=scene.position.duplicate()
     else:gate.erase("raises")
     build_tile_dialogue(panel,layout);refresh_floodgate_drawing();changed())
    if gate.has("raises"):
     var origin=row(panel)
     for axis in 2:
      var limit=layout.map[0].length() if axis==0 else layout.map.size()
      var coordinate=spin(gate.raises[axis],0,limit-1,func(value):
       gate.raises[axis]=int(value);refresh_floodgate_drawing();changed())
      coordinate.name="EditorLiftDeck"+str(axis)
      coordinate.tooltip_text="First bridge tile to lift. It uses the same direction and length as the new deck."
      field_label(origin,"Lift from X" if axis==0 else "Lift from Y",coordinate)
    var crew_key=Draft.Rules.Winch.ENEMY_OPERATOR
    var crews=[""]+Draft.Rules.Winch.mobile_operators(layout)
    var assigned=gate.get(crew_key,"")
    if assigned not in crews:crews.append(assigned)
    var crew=choice(crews,assigned,func(value):
     if value.is_empty():gate.erase(crew_key)
     else:gate[crew_key]=value
     changed())
    crew.name="EditorEnemyWinch"
    crew.set_item_text(0,"None")
    crew.tooltip_text="With Enemy drawbridge crews enabled, this enemy can spend an action at the far bank to operate the winch."
    field_label(panel,"Far winch crew",crew)
 var reserves=[""]
 for foe in layout.enemies+layout.hard_enemies:
  if Draft.Rules.delayed_enemy(foe) and not foe.get("name","").is_empty():reserves.append(foe.name)
 var late_field=Draft.Rules.ReserveOrders.LATE_DIALOGUE
 var late_panel=VBoxContainer.new()
 late_panel.visible=scene.has("stop_reserve") or scene.has(late_field)
 var intercept=choice(reserves,scene.get("stop_reserve",""),func(value):
  if value.is_empty():scene.erase("stop_reserve")
  else:scene.stop_reserve=value
  late_panel.visible=scene.has("stop_reserve") or scene.has(late_field)
  changed())
 intercept.set_item_text(0,"None")
 field_label(panel,"Stop a reinforcement on visit",intercept)
 var order=line_edit(scene.get("shared_order",""),"Same name links alternative orders",40,func(value):
  if value.strip_edges().is_empty():scene.erase("shared_order")
  else:scene.shared_order=value.strip_edges()
  changed())
 order.name="EditorSharedOrder";field_label(panel,"Shared order",order)
 if layout.presentation=="valley_table":
  var deck_field=Draft.Rules.ReserveOrders.BLOCK_DECK
  var blockade=CheckButton.new();blockade.name="EditorBlockadeDeck"
  blockade.text="Close a bridge when this order is delivered"
  blockade.tooltip_text="Choose an adjacent bridge deck. An empty deck closes to both armies’ ground units."
  blockade.button_pressed=scene.has(deck_field);panel.add_child(blockade)
  blockade.toggled.connect(func(enabled):
   if enabled:scene[deck_field]=scene.position.duplicate()
   else:scene.erase(deck_field)
   build_tile_dialogue(panel,layout);refresh_floodgate_drawing();changed())
  if scene.has(deck_field):
   var deck_row=row(panel)
   for axis in 2:
    var limit=layout.map[0].length() if axis==0 else layout.map.size()
    var coordinate=spin(scene[deck_field][axis],0,limit-1,func(value):
     scene[deck_field][axis]=int(value);refresh_floodgate_drawing();changed())
    coordinate.name="EditorBlockadeDeck"+str(axis)
    field_label(deck_row,"Deck X" if axis==0 else "Deck Y",coordinate)
 var recruit_names={"":"No recruit"}
 for person in draft.data.recruits:
  if person.id==scene.get("recruit","") or person.chapter.is_empty() or draft.index_for(person.chapter)>selected:
   recruit_names[person.id]=person.name
 var recruit=choice(recruit_names.keys(),scene.get("recruit",""),func(value):
  if value.is_empty():scene.erase("recruit")
  else:scene.recruit=value
  changed())
 recruit.name="EditorTileSceneRecruit";recruit.fit_to_longest_item=false;recruit.clip_text=true
 for option in recruit.item_count:recruit.set_item_text(option,recruit_names[recruit.get_item_metadata(option)])
 field_label(row(panel),"Recruit on visit",recruit)
 var revisit=draft.earlier_route_index(selected,scene.get("route_key",""))
 dialogue_editor(panel,"EditorTileSceneLines",132,func():return scene.lines,func(lines):scene.lines=lines;changed(),"opening",revisit)
 if not Draft.Rules.personal_visits(scene).is_empty() or not ["escort","chest","armory","barrier","siege","floodgate",Draft.Rules.Ferries.FIELD,Draft.Rules.Anchors.FIELD].any(func(field):return scene.has(field)):
  build_personal_visit(panel,scene,revisit)
 heading(late_panel,"Dialogue after the reserve arrives",17)
 var late_action=line_edit(scene.get("late_action_label",""),"Optional · e.g. Help the pilot",Draft.SITE_NAME_LIMIT,func(value):
  if value.strip_edges().is_empty():scene.erase("late_action_label")
  else:scene.late_action_label=value.strip_edges()
  changed())
 late_action.name="EditorLateActionLabel"
 field_label(late_panel,"Action after arrival",late_action)
 dialogue_editor(late_panel,"EditorLateReserveLines",132,func():return scene.get(late_field,[]),func(lines):
  if lines.is_empty():scene.erase(late_field)
  else:scene[late_field]=lines
  changed(),"opening",revisit)
 panel.add_child(late_panel)

func build_personal_visit(panel: VBoxContainer,scene: Dictionary,revisit: int):
 var visits=Draft.Rules.personal_visits(scene).duplicate()
 var recruits={"":"Choose a recruit"}
 for person in draft.data.recruits:
  if visits.has(person.id) or (not person.chapter.is_empty() and draft.index_for(person.chapter)<=selected):
   recruits[person.id]=person.name
 var current="" if visits.is_empty() else str(visits.keys()[0])
 var visitor=choice(recruits.keys(),current,Callable())
 visitor.name="EditorPersonalVisitor";visitor.fit_to_longest_item=false;visitor.clip_text=true
 visitor.tooltip_text="Choose a recruit to write or edit their dialogue on this tile."
 var controls=row(panel)
 field_label(controls,"Personal visit",visitor)
 var remove=action(controls,"Remove visit",Callable(),current.is_empty())
 remove.name="EditorRemovePersonalVisit";remove.size_flags_horizontal=SIZE_SHRINK_END
 var lines_panel=VBoxContainer.new()
 panel.add_child(lines_panel)
 var show_names=func():
  for option in visitor.item_count:
   var id=visitor.get_item_metadata(option)
   visitor.set_item_text(option,recruits[id]+(" · scripted" if not visits.get(id,[]).is_empty() else ""))
 var refresh_lines=func():
  for child in lines_panel.get_children():lines_panel.remove_child(child);child.queue_free()
  var id=visitor.get_selected_metadata()
  lines_panel.visible=visits.has(id)
  remove.disabled=not lines_panel.visible
  if not lines_panel.visible:return
  dialogue_editor(lines_panel,"EditorPersonalVisitLines",100,func():return visits[id],func(lines):
   visits[id]=lines;write_personal_visits(scene,visits);show_names.call(),"opening",revisit)
 visitor.item_selected.connect(func(option):
  var id=visitor.get_item_metadata(option)
  if not id.is_empty() and not visits.has(id):
   visits[id]=[];write_personal_visits(scene,visits)
  refresh_lines.call())
 remove.pressed.connect(func():
  var id=visitor.get_selected_metadata()
  if not visits.erase(id):return
  write_personal_visits(scene,visits)
  visitor.select(0);show_names.call();refresh_lines.call()
  visitor.grab_focus())
 show_names.call()
 refresh_lines.call()

func write_personal_visits(scene: Dictionary,visits: Dictionary):
 scene.erase("personal_visit");scene.erase("personal_visits")
 if visits.size()==1:
  var id=visits.keys()[0]
  scene.personal_visit={"recruit":id,"lines":visits[id]}
 elif not visits.is_empty():scene.personal_visits=visits.duplicate()
 changed()

func refresh_floodgate_drawing():
 if is_instance_valid(grid):grid.queue_redraw()

func build_reflector_beams(panel: VBoxContainer,layout: Dictionary,beams: Dictionary):
 for side in ["rest","turned"]:
  var heading_text="First beam" if side=="rest" else "Second beam"
  var name=side+"_name"
  field_label(panel,heading_text,line_edit(beams[name],"Area in light",40,func(value):beams[name]=value;changed()))
  var coords=row(panel)
  for axis in 2:
   var limit=layout.map[0].length() if axis==0 else layout.map.size()
   var coordinate=spin(beams[side][axis],0,limit-1,func(value):
    beams[side][axis]=int(value);changed())
   coordinate.name="EditorReflector_"+side+str(axis)
   field_label(coords,"Aim X" if axis==0 else "Y",coordinate)

func site_clue_picker(layout: Dictionary,scene: Dictionary,refresh: Callable) -> OptionButton:
 var key=Draft.Rules.Winch.DISCOVER_FROM
 var clues=Draft.Rules.Winch.clue_sites(layout,scene)
 var ids=[""]+clues.map(func(clue):return clue.id)
 var assigned=scene.get(key,"")
 if assigned not in ids:ids.append(assigned)
 var control=choice(ids,assigned,func(value):
  if value.is_empty():scene.erase(key)
  else:scene[key]=value
  refresh.call();changed())
 control.clip_text=true;control.fit_to_longest_item=false
 control.set_item_text(0,"Always available")
 for index in clues.size():control.set_item_text(index+1,tile_scene_label(clues[index]))
 return control

func add_buried_cache_controls(panel: VBoxContainer,layout: Dictionary,scene: Dictionary):
 var treasure=Draft.Rules.Treasure
 var key=treasure.BURIED_CACHE
 var clues=Draft.Rules.Winch.clue_sites(layout,scene)
 var bury=CheckButton.new();bury.name="EditorBuriedCache";bury.text="Bury a supply cache"
 bury.button_pressed=scene.has(key)
 bury.tooltip_text="Requires Locks, keys and theft. The cache stays hidden on the battle map."
 panel.add_child(bury)
 bury.toggled.connect(func(enabled):
  if enabled:scene[key]={"name":"Buried supplies","clue":"" if clues.is_empty() else clues[0].id,"radius":3,"ingots":1}
  else:scene.erase(key)
  build_tile_dialogue(panel,layout);changed())
 if not scene.has(key):return
 var cache=scene[key]
 field_label(panel,"Cache name",line_edit(cache.name,"Buried supplies",40,func(value):cache.name=value;changed()))
 var choices=[""]+clues.map(func(clue):return clue.id)
 if cache.clue not in choices:choices.append(cache.clue)
 var clue_control=choice(choices,cache.clue,func(value):cache.clue=value;changed())
 clue_control.name="EditorBuriedCacheClue";clue_control.clip_text=true;clue_control.fit_to_longest_item=false
 clue_control.set_item_text(0,"Choose a dialogue tile")
 for index in clues.size():clue_control.set_item_text(index+1,tile_scene_label(clues[index]))
 field_label(panel,"Search after reading",clue_control)
 var radius=spin(cache.radius,1,treasure.MAX_SEARCH_RADIUS,func(value):cache.radius=int(value);changed())
 radius.name="EditorBuriedCacheRadius"
 radius.tooltip_text="Distance from the clue that allows Search ground. Keep the cache inside this radius."
 field_label(panel,"Search radius",radius)
 field_label(panel,"Smithing ingots",spin(cache.ingots,1,5,func(value):cache.ingots=int(value);changed()))

func add_armory_controls(panel: VBoxContainer,layout: Dictionary,scene: Dictionary):
 var equipment=draft.equipment.filter(func(item):return Draft.Rules.DEFAULT_ITEMS[item.kind]!=item.id)
 var names={}
 for item in equipment:names[item.id]=item.name
 var enabled=CheckButton.new();enabled.name="EditorFieldArmory";enabled.text="Place a field armory"
 enabled.button_pressed=scene.has("armory");panel.add_child(enabled)
 enabled.toggled.connect(func(value):
  if value:scene.armory={"name":"Field armory","price":1,"items":[names.keys()[0]]}
  else:
   scene.erase("armory")
   scene.erase(Draft.Rules.Winch.DISCOVER_FROM)
  build_tile_dialogue(panel,layout);changed())
 if not scene.has("armory"):return
 var shop=scene.armory
 field_label(panel,"Armory name",line_edit(shop.name,"Name on the map",40,func(value):shop.name=value;changed()))
 var clue=site_clue_picker(layout,scene,refresh_floodgate_drawing)
 clue.name="EditorArmoryClue"
 clue.tooltip_text="Choose a dialogue tile the player must read before the armory opens."
 field_label(panel,"Reveal Armory After Reading",clue)
 var price=spin(shop.price,1,Draft.Rules.Armory.MAX_PRICE,func(value):shop.price=int(value);changed())
 price.name="EditorArmoryPrice";field_label(panel,"Ingots per item",price)
 for index in shop.items.size():
  var current=shop.items[index]
  var choices=names.keys().filter(func(id):return id==current or id not in shop.items)
  var line=row(panel)
  var item=choice(choices,current,func(value):shop.items[index]=value;build_tile_dialogue(panel,layout);changed())
  item.name="EditorArmoryItem"+str(index);item.clip_text=true;item.fit_to_longest_item=false
  for option in item.item_count:item.set_item_text(option,names[item.get_item_metadata(option)])
  field_label(line,"Offer %d"%(index+1),item)
  if shop.items.size()>1:
   action(line,"Remove offer",func():shop.items.remove_at(index);build_tile_dialogue(panel,layout);changed())
 if shop.items.size()<Draft.Rules.Armory.MAX_OFFERS:
  action(panel,"Add an offer",func():
   shop.items.append(names.keys().filter(func(id):return id not in shop.items)[0])
   build_tile_dialogue(panel,layout);changed()).name="EditorAddArmoryOffer"

func tile_scene_label(scene: Dictionary) -> String:
 var point=draft.site_position(selected,scene)
 var name=scene.get("name","").strip_edges()
 if not name.is_empty():return "%s · %d, %d"%[name,point[0],point[1]]
 var kind="Tile"
 if scene.get(Draft.Rules.InkSeals.FIELD,false):kind="Ink seal"
 elif scene.has("ferry"):kind="Ferry berth"
 elif scene.has("engine_anchor"):kind="Engine anchor"
 elif scene.has(Draft.Rules.Treasure.BURIED_CACHE):kind="Buried cache"
 elif scene.get("signal_relay",false):kind="Relay signal"
 elif scene.get(Draft.Rules.Fog.CONTESTABLE,false):kind="Contestable lamp"
 elif scene.get("signal_light",false):kind="Signal lamp"
 elif scene.has("floodgate") and level().get("field_setting","")=="storybook":
  kind="Concealed ink road" if scene.has(Draft.Rules.Winch.DISCOVER_FROM) else "Ink road"
  if not Draft.Rules.Winch.branches_at(level(),scene).is_empty():kind+=" "+scene.floodgate.direction
 return "%s %d, %d"%[kind,point[0],point[1]]

func refresh_tile_scene_markers():
 grid.site_tiles=level().get("site_scenes",[]).map(func(scene):return draft.site_position(selected,scene))
 grid.queue_redraw()

func add_site_route_picker(panel: VBoxContainer,layout: Dictionary,scene: Dictionary):
 var routes={}
 for index in selected:
  var record=draft.data.chapters[index]
  var place=record.level.place if not record.level.place.is_empty() else record.level.title
  if record.level.presentation!="valley_table":routes[record.key]="%02d · %s"%[index+1,place]
 var link=scene.get("route_key","")
 if not link.is_empty() and not routes.has(link):routes[link]="Choose an earlier route pin"
 if routes.is_empty():return
 var field=choice([""]+routes.keys(),link,func(value):
  if value.is_empty():
   scene.position=draft.site_position(selected,scene)
   scene.erase("route_key")
  else:scene.route_key=value
  refresh_tile_scene_markers();changed();build_tile_dialogue(panel,layout))
 field.name="EditorTileSceneRoute";field.fit_to_longest_item=false;field.clip_text=true
 field.set_item_text(0,"Fixed tile")
 for index in routes.size():field.set_item_text(index+1,routes.values()[index])
 field_label(row(panel),"Route pin",field)

func show_recruit_arrivals():
 var company=draft.data.recruits
 var people={}
 for index in company.size():people[company[index].id]=index
 var arrivals=[]
 var listed={}
 var add=func(id: String,at: int,timing: String,location: String):
  if not people.has(id):return
  var index=people[id]
  var recruit=company[index]
  var when="%02d · "%[at+1] if at>=0 else ""
  var label="%s%s · %s"%[when,recruit.name,timing]
  arrivals.append({"label":label,"value":index,"chapter":at,"keywords":"%s %s %s %s"%[label,recruit.job,id,location]})
  listed[id]=true
 for index in draft.data.chapters.size():
  var record=draft.data.chapters[index]
  var layout=record.level
  var location="%s %s"%[layout.title,layout.get("place","")]
  for person in company:
   if person.chapter!=record.key:continue
   var timing="Opening deployment" if index==0 and person.id in draft.data.opening_company else "Chapter arrival"
   add.call(person.id,index,timing,location)
  for site in layout.get("site_scenes",[]):
   if site.has("recruit"):
    var point=draft.site_position(index,site)
    var name=site.get("name","").strip_edges()
    var timing="Visit tile %d, %d"%point if name.is_empty() else "Visit "+name
    add.call(site.recruit,index,timing,location)
  for enemy in layout.enemies+layout.hard_enemies:
   if not enemy.has("parley"):continue
   var talk=enemy.parley
   var caller=company[people[talk.speaker]].name if people.has(talk.speaker) else "Any ally"
   var timing="Talk with %s"%caller
   if enemy in layout.hard_enemies:timing+=" · Hard only"
   add.call(talk.recruit,index,timing,location+" field talk "+enemy.get("name",""))
 for legacy in draft.data.get("legacy_arrivals",draft.default_legacy_arrivals()):
  var timing="After %d permanent loss%s"%[legacy.losses,"" if legacy.losses==1 else "es"]
  if not legacy.job.is_empty():timing+=" · Fallen %s"%legacy.job
  add.call(legacy.id,-1,timing,"legacy reserve")
 for person in company:
  if not listed.has(person.id):add.call(person.id,-1,"Reserve · No arrival order","")
 var find=func(query: String) -> Array:
  if query.is_valid_int():return arrivals.filter(func(entry):return entry.chapter==int(query)-1 and entry.chapter>=0)
  var words=query.to_lower().split(" ",false)
  return arrivals.filter(func(entry):return Settings.matches_search(entry.keywords,words))
 var jump=func(index: int):
  selected_person=index
  rebuild()
  find_child("EditorRecruit",true,false).grab_focus.call_deferred()
 show_editor_search({
  "dialog":"EditorRecruitArrivalSearch","title":"Recruit arrivals","confirm":"Open recruit",
  "hint":"Name, class, chapter, or arrival","field":"EditorRecruitArrivalQuery","list":"EditorRecruitArrivalMatches",
  "empty":"No matching recruit arrivals.",
 },find,jump)

func build_company(panel: VBoxContainer):
 var company=draft.data.recruits
 selected_person=clampi(selected_person,0,company.size()-1)
 var person=company[selected_person]
 var actions=row(panel)
 action(actions,"Add recruit",func():
  selected_person=draft.add_recruit(person,chapter().key)
  changed();rebuild(),company.size()>=draft.templates.roster.size()+Draft.MAX_CUSTOM_RECRUITS).name="EditorAddRecruit"
 action(actions,"Preview 3D model",func():recruit_preview_requested.emit(recruit_preview_unit(person))).name="EditorRecruitModel"
 if person.has("art_id"):
  var used=draft.recruit_in_use(person.id)
  var remove=action(actions,"Remove recruit",func():remove_custom_recruit(),used)
  if used:remove.tooltip_text="Clear this recruit’s dialogue, bond and opening deployment first."
 var picker=choice(company.map(func(person):return person.id),company[selected_person].id,func(value):
  selected_person=company.find_custom(func(person):return person.id==value)
  rebuild())
 picker.name="EditorRecruit";picker.fit_to_longest_item=false;picker.clip_text=true
 for index in company.size():picker.set_item_text(index,company[index].name+" · "+company[index].id)
 var selection=row(panel)
 picker.size_flags_horizontal=SIZE_EXPAND_FILL;selection.add_child(picker)
 var recruit_search=action(selection,"Recruit arrivals…",show_recruit_arrivals)
 recruit_search.name="EditorFindRecruitArrivals";recruit_search.size_flags_horizontal=SIZE_SHRINK_END
 var profile=row(panel)
 var portrait=TextureRect.new()
 portrait.name="EditorRecruitPortrait";portrait.custom_minimum_size=Vector2(96,112)
 portrait.tooltip_text="Recruit portrait"
 var sprite=TextureRect.new()
 sprite.name="EditorRecruitSprite";sprite.custom_minimum_size=Vector2(75,80)
 sprite.tooltip_text="Tactical map sprite";sprite.texture_filter=TEXTURE_FILTER_NEAREST
 for picture in [portrait,sprite]:
  picture.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
  picture.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
  picture.size_flags_vertical=SIZE_SHRINK_CENTER
  profile.add_child(picture)
 var identity=GridContainer.new()
 identity.columns=2
 identity.size_flags_horizontal=SIZE_EXPAND_FILL
 identity.add_theme_constant_override("h_separation",12)
 identity.add_theme_constant_override("v_separation",8)
 profile.add_child(identity)
 var refresh_art=func():
  var recruit=recruit_preview_unit(person)
  portrait.texture=portrait_library.get_unit_portrait(recruit)
  sprite.texture=sprite_catalog.preview_sprite(recruit)
 if person.has("art_id"):
  var references=draft.templates.roster.duplicate()
  for id in Draft.CharterArt.cast:
   references.append({"id":id,"name":str(id).trim_prefix("recruit_").capitalize()})
  var appearance=choice(references.map(func(recruit):return recruit.id),Draft.CharterArt.identity(person),func(value):
   Draft.CharterArt.assign(person,value);refresh_art.call();changed())
  appearance.fit_to_longest_item=false;appearance.clip_text=true
  for index in references.size():appearance.set_item_text(index,references[index].name)
  appearance.name="EditorRecruitAppearance";field_label(identity,"Catalogue appearance",appearance)
 var display=line_edit(person.name,"Recruit name",80,func(value):
  person.name=value;picker.set_item_text(selected_person,value+" · "+person.id);changed())
 display.name="EditorRecruitName";field_label(identity,"Display name",display)
 build_recruit_kit(identity,person,refresh_art)
 build_family_record(identity,person)
 refresh_art.call()
 var portrait_actions=row(panel)
 var import_portrait=action(portrait_actions,"Import portrait",open_recruit_portrait.bind(panel,person))
 import_portrait.name="EditorImportPortrait"
 import_portrait.tooltip_text="Crop a PNG or JPEG to a portrait and store it inside the campaign file."
 var reset_portrait=action(portrait_actions,"Use catalogue portrait",func():
  person.erase("portrait_image")
  refresh_recruit_portrait(person))
 reset_portrait.name="EditorResetPortrait"
 reset_portrait.visible=person.has("portrait_image")
 action(portrait_actions,"Map sprite…",open_sprite_sheet.bind(person)).name="EditorRecruitSpriteSheet"
 heading(panel,"Introduction",17)
 panel.add_child(multiline(person.bio,96,func(value):person.bio=value;changed()))
 heading(panel,"Epilogue",17)
 panel.add_child(multiline(person.ending,96,func(value):person.ending=value;changed()))
 build_epilogue_event(panel,person)
 heading(panel,"Arrival",17)
 var arrivals=[""]+draft.data.chapters.map(func(record):return record.key)
 var arrival=choice(arrivals,person.chapter,func(value):
  person.chapter=value;draft.sync_opening_company();changed();rebuild())
 arrival.set_item_text(0,"Reserve · no scheduled arrival")
 for index in draft.data.chapters.size():
  arrival.set_item_text(index+1,"%02d · %s"%[index+1,draft.data.chapters[index].level.title])
 arrival.disabled=person.id=="lyra"
 panel.add_child(arrival)
 var deploy=CheckButton.new();deploy.name="EditorOpeningRecruit";deploy.text="Deploy in the opening chapter";deploy.button_pressed=person.id in draft.data.opening_company
 deploy.disabled=person.id=="lyra" or person.chapter!=draft.data.chapters[0].key
 panel.add_child(deploy)
 deploy.toggled.connect(func(value):
  if value and draft.data.opening_company.size()>=Draft.MAX_DEPLOYMENTS:
   deploy.set_pressed_no_signal(false);status.text="The opening company already has %d members."%Draft.MAX_DEPLOYMENTS;return
  if value:draft.data.opening_company.append(person.id)
  else:draft.data.opening_company.erase(person.id)
  changed())
 var attributes=GridContainer.new();attributes.columns=2
 attributes.add_theme_constant_override("h_separation",12);attributes.add_theme_constant_override("v_separation",8);panel.add_child(attributes)
 var stat_names={"hp":"Base HP","pow":"Power","defense":"Defense","resistance":"Resistance","speed":"Speed","move":"Movement"}
 for stat in Draft.RECRUIT_STATS:
  var limits=Draft.RECRUIT_STATS[stat]
  field_label(attributes,stat_names[stat],spin(int(person.stats[stat]),limits[0],limits[1],func(value):
   person.stats[stat]=value;changed()))
 build_growth_rates(panel,person)

func build_growth_rates(panel: Control,person: Dictionary):
 var custom=CheckButton.new()
 custom.name="EditorGrowthOverride"
 custom.text="Set individual growth rates"
 custom.button_pressed=person.has("growth_rates")
 panel.add_child(custom)
 var fields=VBoxContainer.new();panel.add_child(fields)
 fields.visible=custom.button_pressed
 heading(fields,"Used when Variable stat growths is enabled. HP above 100% guarantees one point and gives a chance at a second.",16)
 var grid=GridContainer.new();grid.columns=2
 grid.add_theme_constant_override("h_separation",12);grid.add_theme_constant_override("v_separation",8)
 fields.add_child(grid)
 var controls={}
 var current=Draft.Rules.Growth.rates(person.job,person.get("growth_rates",{}))
 for stat in Draft.Rules.Growth.STATS:
  var control=spin(int(current[stat]),0,200 if stat=="max_hp" else 100,func(value):
   person.growth_rates[stat]=int(value);changed())
  control.name="EditorGrowth_"+stat
  controls[stat]=control
  field_label(grid,Draft.Rules.Growth.STATS[stat]+" %",control)
 custom.toggled.connect(func(enabled):
  fields.visible=enabled
  if enabled:
   person.growth_rates=Draft.Rules.Growth.rates(person.job)
   for stat in controls:controls[stat].set_value_no_signal(person.growth_rates[stat])
  else:person.erase("growth_rates")
  changed())

func build_epilogue_event(panel: Control,person: Dictionary):
 var sources=Draft.Outcomes.branches(draft.data,draft.data.chapters.size(),"opening")
 var passage=person.get("epilogue_event",{})
 var picker=OptionButton.new()
 picker.name="EpilogueEvent";picker.fit_to_longest_item=false;picker.clip_text=true
 picker.add_item("None")
 for source in sources:
  picker.add_item(source.label)
  if source.chapter==passage.get("chapter") and source.event==passage.get("event"):picker.select(picker.item_count-1)
 if not passage.is_empty() and picker.selected==0:
  picker.add_item("Missing event · choose a replacement");picker.select(picker.item_count-1);picker.set_item_disabled(picker.selected,true)
 field_label(panel,"Battle remembered in epilogue",picker)
 var passages=VBoxContainer.new();panel.add_child(passages)
 passages.visible=not passage.is_empty()
 var living=multiline(passage.get("living",""),76,func(value):person.epilogue_event.living=value;changed())
 var memorial=multiline(passage.get("memorial",""),76,func(value):person.epilogue_event.memorial=value;changed())
 living.name="EpilogueSurvivor";memorial.name="EpilogueMemorial"
 field_label(passages,"If the recruit survives",living)
 field_label(passages,"If the recruit falls",memorial)
 picker.item_selected.connect(func(index):
  passages.visible=index>0
  if index==0:
   person.erase("epilogue_event");living.text="";memorial.text=""
  else:
   var source=sources[index-1]
   person.epilogue_event={"chapter":source.chapter,"event":source.event,"living":living.text,"memorial":memorial.text}
  changed())

func build_family_record(panel: Control,person: Dictionary):
 var elder=OptionButton.new();elder.name="EditorFamilyElder"
 elder.add_item("None");elder.set_item_metadata(0,"")
 for relative in draft.data.recruits:
  if relative.id==person.id:continue
  elder.add_item(relative.name);elder.set_item_metadata(elder.item_count-1,relative.id)
  if relative.id==person.get("family_elder",""):elder.select(elder.item_count-1)
 field_label(panel,"Family elder",elder)
 var note=multiline(person.get("family_note",""),82,func(value):
  if value.is_empty():person.erase("family_note")
  else:person.family_note=value
  changed())
 note.name="EditorFamilyNote";note.editable=person.has("family_elder")
 field_label(panel,"Notebook passage",note)
 elder.item_selected.connect(func(index):
  var id=elder.get_item_metadata(index)
  if id==person.get("family_elder",""):return
  if id.is_empty():person.erase("family_elder")
  else:person.family_elder=id
  person.erase("family_note");note.text="";note.editable=not id.is_empty()
  changed())

func build_recruit_kit(panel: Control,person: Dictionary,refresh_art: Callable):
 var job=choice(draft.templates.classes.keys(),person.job,Callable())
 job.name="EditorRecruitClass";field_label(panel,"Class",job)
 var gear=OptionButton.new()
 gear.name="EditorRecruitEquipment";gear.custom_minimum_size.y=42
 gear.fit_to_longest_item=false;gear.clip_text=true
 field_label(panel,"Starting equipment",gear)
 var skill=OptionButton.new();skill.name="EditorStartingSkill";skill.custom_minimum_size.y=42
 field_label(panel,"Starting skill",skill)
 skill.item_selected.connect(func(index):
  var key=skill.get_item_metadata(index)
  if key.is_empty():person.erase("starting_skill")
  else:person.starting_skill=key
  changed())
 var refresh_gear=func():
  var kit={"job":person.job,"weapon":draft.templates.classes[person.job].weapon}
  skill.clear();skill.add_item("None");skill.set_item_metadata(0,"")
  for key in Draft.Rules.Skills.BOOK:
   if Draft.Rules.Skills.eligible(kit,key):
    skill.add_item(Draft.Rules.Skills.BOOK[key].name);skill.set_item_metadata(skill.item_count-1,key)
    if person.get("starting_skill","")==key:skill.select(skill.item_count-1)
  gear.clear()
  gear.add_item("Use default");gear.set_item_metadata(0,"")
  gear.select(0)
  for item in draft.gear_for(person.job):
   gear.add_item(item.name)
   var index=gear.item_count-1
   gear.set_item_metadata(index,item.id)
   if person.get("item","")==item.id:gear.select(index)
 gear.item_selected.connect(func(index):
  var id=gear.get_item_metadata(index)
  if id.is_empty():person.erase("item")
  else:person.item=id
  changed())
 job.item_selected.connect(func(index):
  person.job=job.get_item_metadata(index)
  if person.has("item") and not draft.gear_for(person.job).any(func(item):return item.id==person.item):
   person.erase("item")
  if person.has("starting_skill") and not Draft.Rules.Skills.eligible({"job":person.job,"weapon":draft.templates.classes[person.job].weapon},person.starting_skill):
   person.erase("starting_skill")
  refresh_gear.call()
  refresh_art.call()
  changed())
 refresh_gear.call()

func recruit_preview_unit(person: Dictionary) -> Dictionary:
 var unit=draft.build_recruit(person)
 unit.portrait_image=person.get("portrait_image","")
 unit.sprite_image=person.get("sprite_image","")
 return unit

func open_sprite_sheet(person: Dictionary,guest=false,parent: Window=null):
 var dialog=AcceptDialog.new();dialog.name="EditorSpriteSheet";dialog.title=person.name+"’s map sprite"
 if parent==null:add_child(dialog)
 else:parent.add_child(dialog)
 dialog.ok_button_text="Close"
 dialog.confirmed.connect(dialog.queue_free);dialog.canceled.connect(dialog.queue_free)
 var body=VBoxContainer.new();dialog.add_child(body)
 body.add_theme_constant_override("separation",8)
 heading(body,"512 × 256 transparent PNG · 64 × 64 cells",16,false)
 for note in ["Rows run south, west, east and north from top to bottom.","Each row has idle × 2, walk × 2, windup, action, hurt and down.","Place the foot anchor at (32, 58) in each cell."]:
  heading(body,note,15,false)
 var preview=TextureRect.new();preview.name="EditorSpriteSheetPreview";body.add_child(preview)
 preview.custom_minimum_size=Vector2(0,190)
 preview.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;preview.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 preview.texture_filter=TEXTURE_FILTER_NEAREST;preview.mouse_filter=MOUSE_FILTER_IGNORE
 var feedback=heading(body,"",15,false);feedback.name="EditorSpriteSheetStatus"
 var actions=row(body)
 var load_image=action(actions,"Import PNG",func():open_sprite_sheet_file(dialog,person,feedback,guest))
 load_image.name="EditorImportSpriteSheet"
 action(actions,"Save PNG template",func():save_sprite_sheet_file(dialog,person,feedback,guest)).name="EditorSaveSpriteTemplate"
 action(actions,"Use catalogue",func():
  person.erase("sprite_image")
  refresh_sprite_owner(dialog,person,guest)
  load_image.grab_focus()
  feedback.text="Using the catalogue sprite.").name="EditorResetSpriteSheet"
 refresh_sprite_sheet(dialog,person,guest)
 popup_editor_dialog(dialog,Vector2i(560,480))
 load_image.grab_focus()

func refresh_sprite_sheet(dialog: AcceptDialog,person: Dictionary,guest=false):
 var imported=person.has("sprite_image")
 dialog.find_child("EditorSpriteSheetPreview",true,false).texture=ImageTexture.create_from_image(character_sprite_sheet(person,guest))
 dialog.find_child("EditorResetSpriteSheet",true,false).visible=imported
 dialog.find_child("EditorSpriteSheetStatus",true,false).text="Custom sprite is stored in the draft." if imported else "Save the template to start with existing poses."

func character_sprite_sheet(person: Dictionary,guest: bool) -> Image:
 if person.has("sprite_image"):return Draft.MapSprite.unpack(person.sprite_image)
 var visual=guest_sprite_template(person.id) if guest else sprite_catalog.asset_id_for(recruit_preview_unit(person))
 return Draft.MapSprite.template(sprite_catalog,visual)

func guest_sprite_template(guest_id: String) -> String:
 for chapter in draft.data.chapters:
  var placements=chapter.level.enemies+chapter.level.get("hard_enemies",[])
  for index in placements.size():
   var placement=placements[index]
   if placement.get("portrait_guest","")!=guest_id:continue
   var unit=placement.merged({"id":"enemy_%d"%index,"team":"enemy","boss":index==0 or placement.get("co_commander",false)})
   unit.erase("portrait_guest")
   return sprite_catalog.asset_id_for(unit)
 return "enemy.vanguard"

func open_sprite_sheet_file(dialog: AcceptDialog,person: Dictionary,feedback: Label,guest: bool):
 var limit=Draft.Atlas.MAX_FILE_BYTES
 if OS.has_feature("web"):
  open_browser_file(dialog,feedback,limit,".png,image/png",true,func(encoded):
   apply_sprite_sheet(dialog,person,feedback,Marshalls.base64_to_raw(encoded),guest),"sprite sheet")
  return
 var picker=campaign_file_picker(dialog,false,"*.png","Sprite sheet")
 picker.file_selected.connect(func(path):
  var file=FileAccess.open(path,FileAccess.READ)
  if file==null:feedback.text="Could not open the sprite sheet.";return
  if file.get_length()>limit:feedback.text="The sprite sheet exceeds 6 MB.";file.close();return
  var bytes=file.get_buffer(file.get_length());file.close()
  apply_sprite_sheet(dialog,person,feedback,bytes,guest))
 picker.popup_centered_ratio(.72)

func apply_sprite_sheet(dialog: AcceptDialog,person: Dictionary,feedback: Label,bytes: PackedByteArray,guest=false):
 var problem=draft.import_guest_sprite(person,bytes) if guest else draft.import_recruit_sprite(person,bytes)
 if not problem.is_empty():feedback.text=problem;return
 refresh_sprite_owner(dialog,person,guest)
 dialog.find_child("EditorImportSpriteSheet",true,false).grab_focus()

func save_sprite_sheet_file(dialog: AcceptDialog,person: Dictionary,feedback: Label,guest: bool):
 var sheet=character_sprite_sheet(person,guest)
 var name=person.id+"-map-sprites.png"
 if OS.has_feature("web"):
  JavaScriptBridge.download_buffer(sheet.save_png_to_buffer(),name,"image/png")
  return
 var picker=campaign_file_picker(dialog,true,"*.png","Sprite sheet")
 picker.current_file=name
 picker.file_selected.connect(func(path):
  feedback.text="Saved "+path.get_file()+"." if sheet.save_png(path)==OK else "Could not save the sprite sheet.")
 picker.popup_centered_ratio(.72)

func refresh_sprite_owner(dialog: AcceptDialog,person: Dictionary,guest: bool):
 changed()
 if not guest and is_same(draft.data.recruits[selected_person],person):
  find_child("EditorRecruitSprite",true,false).texture=sprite_catalog.preview_sprite(recruit_preview_unit(person))
 refresh_sprite_sheet(dialog,person,guest)

func open_recruit_portrait(parent: Node,person: Dictionary):
 open_portrait_file(parent,status,func(bytes):apply_recruit_portrait(person,bytes))

func open_portrait_file(parent: Node,feedback: Label,receive: Callable):
 var limit=Draft.Atlas.MAX_FILE_BYTES
 if OS.has_feature("web"):
  open_browser_file(parent,feedback,limit,".png,.jpg,.jpeg,image/png,image/jpeg",true,func(encoded):
   receive.call(Marshalls.base64_to_raw(encoded)),"portrait")
  return
 var picker=campaign_file_picker(parent,false,"*.png,*.jpg,*.jpeg","Portrait images")
 picker.file_selected.connect(func(path):
  if not is_instance_valid(feedback):return
  var file=FileAccess.open(path,FileAccess.READ)
  if file==null:feedback.text="Could not open the portrait image.";return
  var size=file.get_length()
  if size>limit:feedback.text="The portrait image exceeds 6 MB.";file.close();return
  var bytes=file.get_buffer(size)
  file.close()
  receive.call(bytes))
 picker.popup_centered_ratio(.72)

func apply_recruit_portrait(person: Dictionary,bytes: PackedByteArray):
 var problem=draft.import_recruit_portrait(person,bytes)
 if not problem.is_empty():status.text=problem;return
 refresh_recruit_portrait(person)

func refresh_recruit_portrait(person: Dictionary):
 changed()
 if not is_same(draft.data.recruits[selected_person],person):return
 var portrait=find_child("EditorRecruitPortrait",true,false)
 portrait.texture=portrait_library.get_unit_portrait(recruit_preview_unit(person))
 find_child("EditorResetPortrait",true,false).visible=person.has("portrait_image")
 var control=find_child("EditorImportPortrait",true,false)
 if control.is_visible_in_tree():control.grab_focus()

func remove_custom_recruit():
 var recruit=draft.data.recruits[selected_person]
 if not recruit.has("art_id") or draft.recruit_in_use(recruit.id):return
 var dialog=ConfirmationDialog.new();dialog.title="Remove this recruit?"
 dialog.dialog_text="This removes the recruit’s record from the draft."
 add_child(dialog);dialog.popup_centered()
 dialog.confirmed.connect(func():draft.data.recruits.remove_at(selected_person);changed();rebuild())
 dialog.canceled.connect(dialog.queue_free)

func build_rules(panel: VBoxContainer):
 heading(panel,"Campaign title",17)
 panel.add_child(line_edit(draft.data.title,"Campaign title",120,func(value):draft.data.title=value;changed()))
 action(panel,"Equipment balance…",show_equipment_balance).name="EditorEquipmentBalance"
 var search=line_edit("","Find a campaign rule",120,Callable())
 search.name="EditorRuleSearch";search.clear_button_enabled=true;panel.add_child(search)
 var setup_panel=VBoxContainer.new();setup_panel.add_theme_constant_override("separation",8);panel.add_child(setup_panel)
 var rules=[]
 var pressure_option: CheckButton
 for setting in [{"key":"permadeath","name":"Permadeath","text":"Committed fallen allies stay lost."}]+Settings.SWITCHES:
  var key=setting.key
  var rule=VBoxContainer.new();rule.add_theme_constant_override("separation",4);panel.add_child(rule)
  var keywords=setting.name+" "+key.replace("_"," ")+" "+setting.text
  var enabled=CheckButton.new();enabled.text=setting.name;enabled.button_pressed=draft.data.settings.get(key,false);rule.add_child(enabled)
  enabled.name="EditorRule_"+key
  enabled.toggled.connect(func(value):draft.data.settings[key]=value;changed())
  if key=="reset_pressure":pressure_option=enabled
  if key=="death_door":
   build_rescue_window(rule,enabled)
   keywords+=" Player phases to rescue bleeding countdown"
  elif key=="sacrifice_cost":
   keywords+=build_trial_tuning(rule,enabled,"sacrifice_tuning",Trials.SACRIFICE_PARAMETERS,"EditorSacrifice_",
    "The opening lasts through the next player turn. Recovery applies to deployments through the next chapter. A full allowance is two tonics.")
  elif key=="reset_pressure":
   keywords+=build_trial_tuning(rule,enabled,"retry_tuning",Trials.RETRY_PARAMETERS,"EditorRetry_",
    "Each point of pressure applies these effects before deployment. Each enemy starts with two tonics at zero pressure.")
  else:heading(rule,setting.text,15)
  rules.append({"keywords":keywords,"control":rule})
 var empty=heading(panel,"No campaign rules match.",17)
 empty.name="EditorNoMatchingRules";empty.hide()
 build_playtest_setup(setup_panel,pressure_option)
 var stock=VBoxContainer.new();stock.add_theme_constant_override("separation",8);panel.add_child(stock)
 build_legacy_stock(stock)
 var arrivals=VBoxContainer.new();arrivals.add_theme_constant_override("separation",8);panel.add_child(arrivals)
 build_legacy_arrivals(arrivals)
 search.text_changed.connect(func(query):
  var words=query.to_lower().split(" ",false)
  setup_panel.visible=words.is_empty();stock.visible=words.is_empty();arrivals.visible=words.is_empty()
  var matched=false
  for entry in rules:
   var matches=Settings.matches_search(entry.keywords,words)
   entry.control.visible=matches
   if matches:matched=true
  empty.visible=not matched)

func show_equipment_balance():
 var find=func(query: String):
  var words=query.to_lower().split(" ",false)
  var results=[]
  var edited=draft.data.get("equipment_tuning",{})
  for item in draft.equipment:
   if not Settings.matches_search(item.name+" "+item.kind+" "+item.id.replace("_"," "),words):continue
   var label=item.name+(" · Edited" if edited.has(item.id) else "")
   results.append({"label":label,"value":item.id})
  return results
 show_editor_search({"dialog":"EditorEquipmentSearchDialog","title":"Equipment balance","confirm":"Edit item",
  "hint":"Find an item or weapon family","field":"EditorEquipmentSearch","list":"EditorEquipmentResults",
  "empty":"No matching equipment."},find,show_equipment_details)

func show_equipment_details(id: String):
 var item=draft.catalogue_equipment(id)
 if item.is_empty():return
 var dialog=AcceptDialog.new();dialog.name="EditorEquipmentDetails";dialog.title=item.name
 dialog.ok_button_text="Done";add_child(dialog)
 dialog.confirmed.connect(dialog.queue_free);dialog.canceled.connect(dialog.queue_free)
 dialog.add_button("Edit another item",true,"choose")
 dialog.custom_action.connect(func(command):
  if command=="choose":dialog.hide();dialog.queue_free();show_equipment_balance())
 var panel=VBoxContainer.new();panel.add_theme_constant_override("separation",8);dialog.add_child(panel)
 heading(panel,"These values apply to every copy in this campaign.",17)
 var fields=draft.equipment_fields(item)
 var restore_values=func():
  if dialog.is_queued_for_deletion():return
  for field in fields:draft.tune_equipment(item,field,draft.stock_equipment_value(item,field))
  changed();dialog.hide();remove_child(dialog);dialog.queue_free();show_equipment_details(id)
 var reset=action(panel,"Restore catalogue values",func():restore_values.call_deferred(),not draft.data.get("equipment_tuning",{}).has(id))
 reset.name="EditorResetEquipmentBalance"
 var tune=func(field,value):
  draft.tune_equipment(item,field,value);changed()
  reset.disabled=not draft.data.get("equipment_tuning",{}).has(id)
 for field in fields:
  var value=draft.equipment_value(item,field)
  var control: Control
  var title: String
  if field=="stock_chapter":
   title="Stock opens"
   var chapters=[""]+draft.data.chapters.map(func(chapter):return chapter.key)
   var chapter=tuning_chapter_choice(chapters,value,item,func(key):tune.call(field,key))
   control=chapter
  else:
   var bounds=Draft.EQUIPMENT_TUNING[field];title=bounds.label
   if field=="required_rank":
    var grades=Draft.Rules.Workshop.GRADES
    control=choice(grades,grades[int(value)],func(grade):tune.call(field,grades.find(grade)))
    control.tooltip_text="Catalogue rank · "+grades[draft.stock_equipment_value(item,field)]
   else:
    control=spin(int(value),bounds.minimum,bounds.maximum,func(amount):tune.call(field,int(amount)))
    control.tooltip_text="Catalogue value · %d"%draft.stock_equipment_value(item,field)
  control.name="EditorEquipment_"+field
  field_label(row(panel),title,control).custom_minimum_size.x=155
 panel.move_child(reset,panel.get_child_count()-1)
 popup_editor_dialog(dialog,Vector2i(544,maxi(410,152+fields.size()*52)))

func tuning_chapter_choice(keys: Array,selected_key: String,item: Dictionary,assign: Callable) -> OptionButton:
 var control=choice(keys,selected_key,assign)
 control.fit_to_longest_item=false;control.clip_text=true
 control.set_item_text(0,"Catalogue chapter %d"%(int(item.unlock)+1))
 for index in draft.data.chapters.size():
  control.set_item_text(index+1,"%02d · %s"%[index+1,draft.data.chapters[index].level.title])
 return control

func build_rescue_window(panel: VBoxContainer,switch: CheckButton):
 var controls=VBoxContainer.new();controls.visible=switch.button_pressed;panel.add_child(controls)
 switch.toggled.connect(func(value):controls.visible=value)
 var default_window=Draft.Rules.DeathDoor.DEFAULT_RESCUE_WINDOW
 var value=spin(draft.data.get("rescue_window",default_window),1,Draft.Rules.DeathDoor.MAX_RESCUE_WINDOW,func(amount):
  if int(amount)==default_window:draft.data.erase("rescue_window")
  else:draft.data.rescue_window=int(amount)
  changed())
 value.name="EditorRescueWindow"
 field_label(row(controls),"Player phases to rescue",value)
 heading(controls,"Carrying pauses bleeding and costs 2 movement. Staff healing revives the ally.",15)

func build_trial_tuning(panel: VBoxContainer,switch: CheckButton,field_name: String,parameters: Dictionary,control_prefix: String,help: String) -> String:
 var controls=VBoxContainer.new();controls.visible=switch.button_pressed;panel.add_child(controls)
 switch.toggled.connect(func(value):controls.visible=value)
 heading(controls,help,15)
 var defaults=Trials.resolved_tuning(parameters,{})
 var tuning=Trials.resolved_tuning(parameters,draft.data.get(field_name,{}))
 var keywords=" "+help
 for key in parameters:
  var field=parameters[key]
  keywords+=" "+field.label
  var value=spin(tuning[key],0,field.maximum,func(amount):
   tuning[key]=int(amount)
   if tuning==defaults:draft.data.erase(field_name)
   else:draft.data[field_name]=tuning
   changed())
  value.name=control_prefix+key
  field_label(row(controls),field.label,value)
 return keywords

func build_playtest_setup(panel: VBoxContainer,pressure_option: CheckButton):
 heading(panel,"Playtest setup",21)
 heading(panel,"Resume with the same seed and pressure to open that playtest save.",15)
 var fixed=CheckButton.new();fixed.name="EditorFixedSeed";fixed.text="Override combat seed"
 fixed.button_pressed=playtest_setup.fixed_seed;panel.add_child(fixed)
 var seed_row=row(panel);seed_row.visible=fixed.button_pressed
 var seed=spin(playtest_setup.seed,0,2147483647,func(value):playtest_setup.seed=int(value))
 seed.name="EditorPlaytestSeed";field_label(seed_row,"Combat seed",seed)
 fixed.toggled.connect(func(value):playtest_setup.fixed_seed=value;seed_row.visible=value)
 var pressure_row=row(panel);pressure_row.visible=pressure_option.button_pressed
 var pressure=spin(playtest_setup.pressure,0,10,func(value):playtest_setup.pressure=int(value))
 pressure.name="EditorPlaytestPressure";field_label(pressure_row,"Starting retry pressure",pressure)
 pressure_option.toggled.connect(func(value):pressure_row.visible=value)
 play_after_losses=action(panel,"Play after losses…",open_loss_playtest)
 play_after_losses.name="EditorPlayAfterLosses"
 play_after_losses.tooltip_text="Choose which allies fell in the previous chapter. This test uses its own save."

func open_loss_playtest():
 var dialog=ConfirmationDialog.new();dialog.name="EditorLossPlaytest";dialog.title="Play after losses"
 dialog.dialog_hide_on_ok=false;dialog.ok_button_text="Start test"
 add_child(dialog);dialog.canceled.connect(dialog.queue_free)
 var resume=dialog.add_button("Resume test",false,"resume")
 resume.name="EditorResumeAfterLosses"
 var panel=VBoxContainer.new();panel.add_theme_constant_override("separation",8);dialog.add_child(panel)
 heading(panel,"Choose who fell in the previous chapter.",16)
 var choices=fallen_checkboxes(panel,draft.recruits_before_chapter(selected),"EditorTestFallen_")
 var feedback=heading(panel,"",15);feedback.name="EditorLossPlaytestStatus"
 var submit=func(restore: bool):
  var fallen=checked_fallen(choices)
  if fallen.is_empty():feedback.text="Choose at least one recruit.";return
  dialog.hide();dialog.queue_free()
  loss_playtest_requested.emit(selected,fallen,restore)
 dialog.confirmed.connect(func():submit.call(false))
 dialog.custom_action.connect(func(key):
  if key=="resume":submit.call(true))
 popup_editor_dialog(dialog,Vector2i(448,318))

func build_legacy_stock(panel: VBoxContainer):
 for child in panel.get_children():panel.remove_child(child);child.queue_free()
 heading(panel,"Legacy supplies",21)
 var catalogue=draft.legacy_items()
 var entries=draft.data.legacy_stock if draft.data.has("legacy_stock") else Trials.LEGACY_STOCK.duplicate(true)
 var listed=entries.map(func(entry):return entry.id)
 var unlisted=catalogue.filter(func(item):return item.id not in listed)
 var actions=row(panel)
 action(actions,"Add item",func():
  entries.append({"id":unlisted[0].id,"cost":1,"losses":1,"legacy_only":false})
  selected_stock=entries.size()-1;save_legacy_stock(entries);build_legacy_stock(panel),unlisted.is_empty()).name="EditorAddLegacyItem"
 if entries.is_empty():return
 selected_stock=clampi(selected_stock,0,entries.size()-1)
 var slot=selected_stock
 var stock=entries[slot]
 action(actions,"Remove item",func():
  entries.remove_at(slot);save_legacy_stock(entries);build_legacy_stock(panel))
 var picker=choice(listed,stock.id,func(value):selected_stock=listed.find(value);build_legacy_stock(panel))
 picker.name="EditorLegacyStock"
 for index in listed.size():
  var item=catalogue.filter(func(entry):return entry.id==listed[index])[0]
  picker.set_item_text(index,item.name)
 panel.add_child(picker)
 var choices=[catalogue.filter(func(item):return item.id==stock.id)[0]]+unlisted
 var gear=choice(choices.map(func(item):return item.id),stock.id,func(value):
  stock.id=value;save_legacy_stock(entries);build_legacy_stock(panel))
 gear.name="EditorLegacyItem";field_label(row(panel),"Item",gear)
 for index in choices.size():gear.set_item_text(index,choices[index].name)
 var measurements=row(panel)
 var limit=draft.data.recruits.size()+draft.templates.legacy_recruits.size()-1
 var cost=spin(int(stock.cost),1,limit,func(value):stock.cost=int(value);save_legacy_stock(entries))
 cost.name="EditorLegacyCost";field_label(measurements,"Credit cost",cost)
 var losses=spin(int(stock.losses),1,limit,func(value):stock.losses=int(value);save_legacy_stock(entries))
 losses.name="EditorLegacyLosses";field_label(measurements,"Required losses",losses)
 var exclusive=CheckButton.new();exclusive.name="EditorLegacyExclusive";exclusive.text="Legacy purchase required"
 exclusive.button_pressed=stock.get("legacy_only",false);panel.add_child(exclusive)
 exclusive.toggled.connect(func(value):stock.legacy_only=value;save_legacy_stock(entries))

func save_legacy_stock(entries: Array):
 draft.data.legacy_stock=entries
 changed()

func build_legacy_arrivals(panel: VBoxContainer):
 for child in panel.get_children():panel.remove_child(child);child.queue_free()
 heading(panel,"Legacy arrivals",21)
 heading(panel,"The first eligible recruit joins after a matching permanent loss.",15)
 var arrivals=draft.data.legacy_arrivals if draft.data.has("legacy_arrivals") else draft.default_legacy_arrivals()
 var names={}
 for person in draft.data.recruits:
  if person.id!="lyra":names[person.id]=person.name
 var listed=arrivals.map(func(arrival):return arrival.id)
 var unlisted=names.keys().filter(func(id):return id not in listed)
 var actions=row(panel)
 action(actions,"Add arrival",func():
  arrivals.append({"id":unlisted[0],"losses":1,"job":"","title":"","lines":[]})
  selected_arrival=arrivals.size()-1;save_legacy_arrivals(arrivals);build_legacy_arrivals(panel),unlisted.is_empty()).name="EditorAddLegacyArrival"
 if arrivals.is_empty():return
 selected_arrival=clampi(selected_arrival,0,arrivals.size()-1)
 var slot=selected_arrival
 var arrival=arrivals[slot]
 action(actions,"Remove arrival",func():
  arrivals.remove_at(slot);save_legacy_arrivals(arrivals);build_legacy_arrivals(panel))
 var priority=row(panel)
 action(priority,"Higher priority",func():move_legacy_arrival(panel,arrivals,slot,-1),slot==0)
 action(priority,"Lower priority",func():move_legacy_arrival(panel,arrivals,slot,1),slot==arrivals.size()-1)
 var picker=choice(listed,arrival.id,func(value):selected_arrival=listed.find(value);build_legacy_arrivals(panel))
 picker.fit_to_longest_item=false;picker.clip_text=true
 picker.name="EditorLegacyArrival"
 for index in listed.size():picker.set_item_text(index,names[listed[index]])
 panel.add_child(picker)
 var recruit_ids=[arrival.id]+unlisted
 var recruit=choice(recruit_ids,arrival.id,func(value):arrival.id=value;save_legacy_arrivals(arrivals);build_legacy_arrivals(panel))
 recruit.fit_to_longest_item=false;recruit.clip_text=true
 recruit.name="EditorLegacyArrivalRecruit"
 for index in recruit_ids.size():recruit.set_item_text(index,names[recruit_ids[index]])
 field_label(row(panel),"Recruit",recruit)
 var condition=row(panel)
 var limit=draft.data.recruits.size()+draft.templates.legacy_recruits.size()-1
 var count=spin(int(arrival.losses),1,limit,func(value):arrival.losses=int(value);save_legacy_arrivals(arrivals))
 count.name="EditorLegacyArrivalLosses";field_label(condition,"Required losses",count)
 var job=choice([""]+draft.templates.classes.keys(),arrival.job,func(value):arrival.job=value;save_legacy_arrivals(arrivals))
 job.set_item_text(0,"Any class");job.name="EditorLegacyArrivalClass";field_label(condition,"Fallen class",job)
 var title=line_edit(arrival.title,"Arrival scene title",100,func(value):arrival.title=value;save_legacy_arrivals(arrivals))
 title.name="EditorLegacyArrivalTitle";panel.add_child(title)
 heading(panel,"Enter each line as a speaker ID, a vertical bar, then their words.",15)
 dialogue_editor(panel,"EditorLegacyArrivalLines",110,func():return arrival.lines,func(lines):
  arrival.lines=lines;save_legacy_arrivals(arrivals))

func move_legacy_arrival(panel: VBoxContainer,arrivals: Array,slot: int,direction: int):
 var arrival=arrivals.pop_at(slot)
 selected_arrival=slot+direction
 arrivals.insert(selected_arrival,arrival)
 save_legacy_arrivals(arrivals);build_legacy_arrivals(panel)

func save_legacy_arrivals(arrivals: Array):
 draft.data.legacy_arrivals=arrivals
 changed()

func bond_choices(bonds: Array,partner: String,friendship: bool,editing="") -> Array:
 var result=draft.bond_members()
 result.erase(partner)
 for entry in bonds:
  if entry.id==editing:continue
  if not friendship and not entry.get("friendship",false):
   if partner in entry.members:return []
   for member in entry.members:result.erase(member)
  elif partner in entry.members:
   for member in entry.members:result.erase(member)
 return result

func fresh_bond_pair(bonds: Array,friendship: bool) -> Array:
 for member in draft.bond_members():
  var others=bond_choices(bonds,member,friendship)
  if not others.is_empty():return [member,others[0]]
 return []

func add_company_bond(bonds: Array,pair: Array,friendship: bool):
 if pair.size()!=2:return
 var number=1
 var keys=bonds.map(func(bond):return bond.id)
 while "bond_%02d"%number in keys:number+=1
 var scenes=[]
 for title in ["First conversation","Second conversation","Third conversation"]:scenes.append({"title":title,"lines":[]})
 var chapter_key=chapter().key
 var record={"id":"bond_%02d"%number,"members":pair,"chapters":[chapter_key,chapter_key,chapter_key],"points":[1,3,6],"scenes":scenes,"ending":""}
 if friendship:record.friendship=true
 bonds.append(record);selected_bond=bonds.size()-1
 save_bond_edits(bonds);rebuild()

func build_bonds(panel: VBoxContainer):
 var bonds=draft.data.bonds if draft.data.has("bonds") else draft.stock_bonds(draft.data.chapters)
 var names={}
 for person in draft.data.recruits:names[person.id]=person.name
 for legacy in draft.templates.legacy_recruits:names[legacy.unit.id]=legacy.unit.name
 var actions=row(panel)
 var fresh_pair=fresh_bond_pair(bonds,false)
 action(actions,"Add bond",add_company_bond.bind(bonds,fresh_pair,false),fresh_pair.is_empty()).name="EditorAddBond"
 var friends=fresh_bond_pair(bonds,true)
 action(actions,"Add friendship",add_company_bond.bind(bonds,friends,true),friends.is_empty()).name="EditorAddFriendship"
 if bonds.is_empty():
  heading(panel,"Add a bond to write conversations and a paired epilogue for two recruits.",17)
  return
 selected_bond=clampi(selected_bond,0,bonds.size()-1)
 action(actions,"Remove bond",func():
  var dialog=ConfirmationDialog.new();dialog.title="Remove this bond?"
  dialog.dialog_text="This removes the selected relationship and its conversations."
  add_child(dialog);dialog.popup_centered()
  dialog.confirmed.connect(func():bonds.remove_at(selected_bond);save_bond_edits(bonds);rebuild())
  dialog.canceled.connect(dialog.queue_free))
 var bond=bonds[selected_bond]
 var identities=bonds.map(func(entry):return entry.id)
 var picker=choice(identities,bond.id,func(value):selected_bond=identities.find(value);rebuild());picker.name="EditorBond"
 picker.fit_to_longest_item=false;picker.clip_text=true
 for index in bonds.size():picker.set_item_text(index,"%s & %s"%[names[bonds[index].members[0]],names[bonds[index].members[1]]])
 panel.add_child(picker)
 var members=GridContainer.new();members.columns=2;members.add_theme_constant_override("h_separation",12);panel.add_child(members)
 for index in 2:
  var options=bond_choices(bonds,bond.members[1-index],bond.get("friendship",false),bond.id)
  var member=choice(options,bond.members[index],func(value):bond.members[index]=value;save_bond_edits(bonds);rebuild())
  member.fit_to_longest_item=false;member.clip_text=true
  for entry in options.size():member.set_item_text(entry,names[options[entry]])
  field_label(members,"Member %d"%(index+1),member)
 if bond.get("friendship",false):
  heading(panel,"Friendship · C, B and A conversations",17)
 else:
  heading(panel,"Paired epilogue",17)
  var ending=multiline(bond.ending,90,func(value):bond.ending=value;save_bond_edits(bonds));ending.name="EditorBondEnding"
  panel.add_child(ending)
 heading(panel,"Enter each line as a speaker ID, a vertical bar, then their words.",15)
 var chapter_keys=draft.data.chapters.map(func(record):return record.key)
 for rank in 3:
  heading(panel,"Rank "+["C","B","A"][rank],21)
  var gate=GridContainer.new();gate.columns=2;gate.add_theme_constant_override("h_separation",12);panel.add_child(gate)
  var unlock=choice(chapter_keys,bond.chapters[rank],func(value):bond.chapters[rank]=value;save_bond_edits(bonds))
  unlock.name="EditorBondChapter"+str(rank);unlock.fit_to_longest_item=false;unlock.clip_text=true
  for index in chapter_keys.size():unlock.set_item_text(index,"%02d · %s"%[index+1,draft.data.chapters[index].level.title])
  field_label(gate,"Opens in chapter",unlock)
  var points=spin(int(bond.points[rank]),1,6,func(value):bond.points[rank]=value;save_bond_edits(bonds));points.name="EditorBondPoints"+str(rank)
  field_label(gate,"Bond points",points)
  var scene=bond.scenes[rank]
  var title=line_edit(scene.title,"Conversation title",100,func(value):scene.title=value;save_bond_edits(bonds));title.name="EditorBondTitle"+str(rank)
  panel.add_child(title)
  var original_lines=scene.lines.duplicate(true)
  var lines=multiline(dialogue_text(original_lines),110,func(value):scene.lines=parse_dialogue(value,original_lines);save_bond_edits(bonds))
  lines.name="EditorBondLines"+str(rank);panel.add_child(lines)
  dialogue_preview_button(panel,lines,func():return scene.lines,"support")

func save_bond_edits(bonds: Array):
 draft.data.bonds=bonds
 changed()

func dialogue_editor(panel: Control,field_name: String,height: int,read: Callable,write: Callable,kind="opening",revisit=-1):
 var field=multiline(dialogue_text(read.call()),height,Callable())
 field.name=field_name;panel.add_child(field)
 var actions=row(panel)
 var options=action(actions,"Edit line details",Callable(),read.call().is_empty())
 options.name=field_name+"LossOptions"
 var loss_preview=action(actions,"Preview after losses",Callable(),dialogue_loss_candidates(read.call()).is_empty())
 loss_preview.name=field_name+"LossPreview"
 loss_preview.pressed.connect(func():show_dialogue_loss_preview(read.call(),kind,loss_preview,revisit))
 var update_lines=func(lines):
  write.call(lines)
  options.disabled=lines.is_empty()
  loss_preview.disabled=dialogue_loss_candidates(lines).is_empty()
 options.pressed.connect(func():show_loss_dialogue(field,read.call(),update_lines))
 field.text_changed.connect(func():update_lines.call(parse_dialogue(field.text,read.call())))
 dialogue_preview_button(actions,field,read,kind,revisit)

func dialogue_preview_button(parent: Control,field: TextEdit,read: Callable,kind: String,revisit=-1):
 var preview=action(parent,"Preview dialogue",Callable(),read.call().is_empty())
 preview.name=str(field.name)+"Preview"
 preview.pressed.connect(func():dialogue_preview_requested.emit(read.call(),kind,preview,[],revisit))
 field.text_changed.connect(func():preview.disabled=read.call().is_empty())

func dialogue_loss_candidates(lines: Array) -> Array:
 var mentioned={}
 for primary in lines:
  for line in [primary]+primary.get("when_absent",[]):
   mentioned[line.speaker]=true
   for recruit in line.get("requires",[]):mentioned[recruit]=true
 var company=draft.data.recruits+draft.templates.legacy_recruits.map(func(entry):return entry.unit)
 return company.filter(func(person):return mentioned.has(person.id))

func show_dialogue_loss_preview(lines: Array,kind: String,opener: Button,revisit: int):
 var dialog=AcceptDialog.new();dialog.name="EditorDialogueLossPreview";dialog.title="Preview after losses"
 dialog.ok_button_text="Preview";dialog.dialog_hide_on_ok=false
 add_child(dialog)
 dialog.canceled.connect(dialog.queue_free)
 var panel=VBoxContainer.new();panel.add_theme_constant_override("separation",8);dialog.add_child(panel)
 heading(panel,"Choose who has fallen in this preview.",16,false)
 var choices=fallen_checkboxes(panel,dialogue_loss_candidates(lines),"EditorDialogueFallen_")
 var feedback=heading(panel,"",15);feedback.name="EditorDialogueLossStatus"
 dialog.confirmed.connect(func():
  var fallen=checked_fallen(choices)
  if fallen.is_empty():feedback.text="Choose at least one recruit.";return
  if StorySurvivors.resolve(lines,fallen).is_empty():feedback.text="This scene has no surviving dialogue.";return
  dialog.hide();dialog.queue_free()
  dialogue_preview_requested.emit(lines,kind,opener,fallen,revisit))
 popup_editor_dialog(dialog,Vector2i(448,296))

func fallen_checkboxes(panel: VBoxContainer,candidates: Array,prefix: String) -> VBoxContainer:
 var scroll=ScrollContainer.new();scroll.custom_minimum_size.y=152
 scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
 scroll.size_flags_vertical=SIZE_EXPAND_FILL;panel.add_child(scroll)
 var choices=VBoxContainer.new();choices.size_flags_horizontal=SIZE_EXPAND_FILL;scroll.add_child(choices)
 for person in candidates:
  var toggle=CheckBox.new();toggle.name=prefix+person.id
  toggle.text=person.name;toggle.set_meta("recruit",person.id)
  toggle.custom_minimum_size.y=36;choices.add_child(toggle)
 return choices

func checked_fallen(choices: VBoxContainer) -> Array:
 return choices.get_children().filter(func(toggle):return toggle.button_pressed).map(func(toggle):return toggle.get_meta("recruit"))

func show_loss_dialogue(field: TextEdit,source: Array,write: Callable):
 var lines=source.duplicate(true)
 var dialog=AcceptDialog.new();dialog.name="EditorLossDialogue";dialog.title="Dialogue line details"
 dialog.ok_button_text="Apply changes";dialog.dialog_hide_on_ok=false;add_child(dialog)
 dialog.canceled.connect(dialog.queue_free)
 var panel=VBoxContainer.new();panel.add_theme_constant_override("separation",8);dialog.add_child(panel)
 var picker=OptionButton.new();picker.name="EditorLossLine";picker.fit_to_longest_item=false;picker.clip_text=true
 picker.custom_minimum_size.y=42;panel.add_child(picker)
 for index in lines.size():
  var line=lines[index]
  picker.add_item("%d · %s · %s"%[index+1,line.speaker,line.text.replace("\n"," ").left(64)])
 var faces=OptionButton.new();faces.name="EditorLineExpression";faces.custom_minimum_size.y=40
 faces.fit_to_longest_item=false;faces.clip_text=true
 var line_style=row(panel)
 var expressions=row(line_style);expressions.size_flags_horizontal=SIZE_EXPAND_FILL
 field_label(expressions,"Expression",faces)
 var paintings=[""]+Draft.DialogueArtwork.LINE_PAINTINGS.keys()
 var art=choice(paintings,"",Callable());art.name="EditorLinePainting"
 art.fit_to_longest_item=false;art.clip_text=true
 art.set_item_text(0,"Chapter art")
 for index in range(1,paintings.size()):art.set_item_text(index,Draft.DialogueArtwork.LINE_PAINTINGS[paintings[index]].name)
 var backdrop=row(line_style);backdrop.size_flags_horizontal=SIZE_EXPAND_FILL
 field_label(backdrop,"Backdrop",art)
 var words=multiline("",84,Callable());words.name="EditorLossWords";panel.add_child(words)
 heading(panel,"Also requires these recruits to survive",16,false)
 var needs=line_edit("","Recruit IDs separated by commas",1800,Callable());needs.name="EditorLossRequires";panel.add_child(needs)
 heading(panel,"Alternate lines if the speaker or a required recruit fell",16,false)
 heading(panel,"Enter a speaker ID, a vertical bar, then their words.\nThe first surviving speaker is used.",15,false)
 var alternatives=multiline("",116,Callable());alternatives.name="EditorLossAlternatives";panel.add_child(alternatives)
 var error=heading(panel,"",15);error.name="EditorLossError"
 var select_line=func(index):
  var line=lines[index]
  var people=draft.data.recruits.filter(func(person):return person.id==line.speaker)
  var identity=line.speaker if people.is_empty() else Draft.CharterArt.identity(people[0])
  var keys=portrait_library.dialogue_expressions.get(identity,{}).keys()
  var current=line.get("expression","")
  if not current.is_empty() and current not in keys:keys.append(current)
  faces.clear();faces.add_item("Neutral");faces.set_item_metadata(0,"")
  for key in keys:
   faces.add_item(key.capitalize());faces.set_item_metadata(faces.item_count-1,key)
   if key==current:faces.select(faces.item_count-1)
  faces.disabled=keys.is_empty()
  art.select(maxi(0,paintings.find(line.get("painting",""))))
  words.text=line.text;needs.text=", ".join(line.get("requires",[]))
  alternatives.text=dialogue_text(line.get("when_absent",[]));error.text=""
 picker.item_selected.connect(select_line);picker.select(0);select_line.call(0)
 dialog.confirmed.connect(func():
  var line=lines[picker.selected]
  var required=[]
  var members=draft.bond_members()
  for entry in needs.text.split(",",false):
   var recruit=entry.strip_edges()
   if recruit.is_empty() or recruit in required:continue
   if recruit not in members:
    error.text="Unknown recruit ID · "+recruit;return
   required.append(recruit)
  var substitutions=parse_dialogue(alternatives.text,line.get("when_absent",[]))
  var speakers=members+draft.data.get("guest_speakers",[]).map(func(guest):return guest.id)
  if substitutions.any(func(alternate):return alternate.speaker not in speakers and alternate.speaker!="narrator" and preload("res://scripts/commanders.gd").speaker_name(alternate.speaker).is_empty()):
   error.text="Use a recruit ID, a named commander’s ID, or narrator for each alternate line.";return
  line.text=words.text.strip_edges()
  if line.text.is_empty() or not Draft.dialogue_valid(substitutions) or not Draft.valid_text(line.text,1800):
   error.text="Enter dialogue with up to 1,800 characters in each line.";return
  var expression=faces.get_item_metadata(faces.selected)
  if expression.is_empty():line.erase("expression")
  else:line.expression=expression
  var painting=paintings[art.selected]
  if painting.is_empty():line.erase("painting")
  else:line.painting=painting
  if required.is_empty():line.erase("requires")
  else:line.requires=required
  if substitutions.is_empty():line.erase("when_absent")
  else:line.when_absent=substitutions
  write.call(lines)
  field.set_block_signals(true);field.text=dialogue_text(lines);field.set_block_signals(false)
  dialog.hide();dialog.queue_free())
 popup_editor_dialog(dialog,Vector2i(560,590))

func dialogue_text(lines: Array) -> String:
 var rows=[]
 for line in lines:
  var emotion=" ["+line.expression+"]" if not line.get("expression","").is_empty() else ""
  var artwork=" {"+line.painting+"}" if line.has("painting") else ""
  rows.append(line.speaker+emotion+artwork+" | "+line.text.replace("\n"," "))
 return "\n".join(rows)

func parse_dialogue(text: String,original: Array) -> Array:
 var lines=[]
 var remaining=original.duplicate()
 for row_text in text.split("\n",false):
  var parts=row_text.split("|",true,1)
  var speaker=parts[0].strip_edges() if parts.size()==2 else "narrator"
  var painting=""
  var brace=speaker.rfind(" {")
  if brace>0 and speaker.ends_with("}"):
   painting=speaker.substr(brace+2,speaker.length()-brace-3).strip_edges()
   speaker=speaker.left(brace)
  var expression=""
  var bracket=speaker.find(" [")
  if bracket>0 and speaker.ends_with("]"):
   expression=speaker.substr(bracket+2,speaker.length()-bracket-3).strip_edges()
   speaker=speaker.left(bracket)
  if speaker.is_empty():speaker="narrator"
  var words=parts[-1].strip_edges()
  if words.is_empty():continue
  var previous=remaining.find_custom(func(line):return line.speaker==speaker and line.text.replace("\n"," ")==words)
  var line=remaining.pop_at(previous).duplicate(true) if previous>=0 else {"speaker":speaker,"text":words}
  if expression.is_empty():line.erase("expression")
  else:line.expression=expression
  if painting.is_empty():line.erase("painting")
  else:line.painting=painting
  lines.append(line)
 return lines

func select_chapter(index: int):
 selected=index
 selected_enemy=0
 selected_scene=0
 selected_site_scene=0
 ink_road_id=""
 deployment_approach_condition=[]
 draft_selection_changed.emit(draft_key,selected)
 rebuild()

func insert_chapter(copy: bool,valley=false):
 var index=draft.insert_chapter(selected,copy,valley)
 if index>=0:dirty=true;select_chapter(index)

func add_blank_war_table():
 var index=draft.insert_blank_war_table(selected)
 if index<0:return
 dirty=true;active_tab=0;select_chapter(index)

func move_chapter(direction: int):
 dirty=true;select_chapter(draft.move_chapter(selected,direction))

func show_chapter_search():
 var chapters=draft.data.chapters
 var find=func(query: String) -> Array:
  var matches=[]
  var words=query.to_lower().split(" ",false)
  for index in chapters.size():
   var layout=chapters[index].level
   var place: String=layout.get("place","")
   var label="%02d · %s"%[index+1,layout.title]
   if not place.is_empty() and place!=layout.title:label+=" · "+place
   var matched=int(query)==index+1 if query.is_valid_int() else Settings.matches_search(label,words)
   if matched:matches.append({"label":label,"value":index})
  return matches
 var jump=func(index: int):
  select_chapter(index)
  source_chapter.grab_focus()
 show_editor_search({
  "dialog":"EditorChapterSearchDialog","title":"Find chapter","confirm":"Open chapter",
  "hint":"Chapter number, title, or location","field":"EditorChapterSearch","list":"EditorChapterMatches",
  "empty":"No matching chapters.",
 },find,jump)

func show_outcome_search():
 var names={}
 var chapters=draft.data.chapters
 for source in Draft.Outcomes.branches(draft.data,chapters.size()-1,"closing"):
  names[[source.chapter,source.event]]=source.label
 var entries=[]
 for destination in chapters.size():
  var beats=chapters[destination].get("outcomes",[])
  for index in beats.size():entries.append(outcome_search_entry(beats[index],destination,index,names))
 var start=selected
 var find=func(query: String,whole_campaign: bool) -> Array:
  var words=query.to_lower().split(" ",false)
  var matches=[]
  for entry in entries:
   if not whole_campaign and entry.value.chapter!=start:continue
   if not Settings.matches_search(entry.keywords,words):continue
   matches.append(entry.merged({"label":entry.campaign_label,"detail":entry.campaign_detail},true) if whole_campaign else entry)
  return matches
 var jump=func(result: Dictionary):
  if result.chapter!=selected:
   active_tab=book.get_tab_idx_from_control(book.get_node("Story"))
   select_chapter(result.chapter)
  focus_story_control("OutcomeSource%d"%result.outcome)
 show_editor_search({
  "dialog":"EditorOutcomeSearchDialog","title":"Find consequence","confirm":"Edit consequence",
  "hint":"Event, effect, or dialogue","field":"EditorOutcomeSearch","list":"EditorOutcomeMatches",
  "empty":"No matching consequences.","details":"EditorOutcomeMatchDetails",
  "scope":{"name":"EditorOutcomeSearchScope","label":"Search all chapters"},
 },find,jump)

func outcome_search_entry(beat: Dictionary,destination: int,index: int,names: Dictionary) -> Dictionary:
 var source=names.get([beat.chapter,beat.event],str(beat.event).trim_prefix("@").replace("_"," ").capitalize())
 var origin=draft.index_for(beat.chapter)
 var prefix="%02d · %s · "%[origin+1,draft.data.chapters[origin].level.place] if origin>=0 else ""
 var condition="Completed" if beat.seen else "Missed"
 var destination_level=draft.data.chapters[destination].level
 var chapter_label="%02d · %s"%[destination+1,destination_level.title]
 var chapter_detail=chapter_label
 var place: String=destination_level.place
 if not place.is_empty() and place!=destination_level.title:chapter_detail+=" · "+place
 var timing="%s · %s"%[beat.at.capitalize(),condition]
 var label="%s · %s"%[source.trim_prefix(prefix),timing]
 var effects: Array=[]
 var keywords: Array=[source,label,beat.chapter,beat.event,chapter_detail]
 if beat.has("approach"):keywords.append(beat.approach.name)
 if beat.has("bridge_name"):keywords.append(beat.bridge_name)
 if beat.has("supply_raid"):keywords.append(beat.supply_raid.site.replace("_"," "))
 for key in STORY_LINK_EFFECTS:
  if beat.has(key):effects.append(STORY_LINK_EFFECTS[key])
 keywords.append_array(effects)
 for line in beat.lines:
  keywords.append(line.text)
  for alternate in line.get("when_absent",[]):keywords.append(alternate.text)
 var detail=source+" · "+timing
 if not effects.is_empty():detail+=" · "+", ".join(effects)
 return {"label":label,"value":{"chapter":destination,"outcome":index},"keywords":" ".join(keywords),"detail":detail,
  "campaign_label":chapter_label+" · "+label,"campaign_detail":"%s\nFrom %s"%[chapter_detail,detail]}

func show_chapter_destination():
 var origin=selected
 var dialog=AcceptDialog.new()
 dialog.name="EditorMoveChapterDialog";dialog.title="Move chapter %02d"%(origin+1)
 dialog.ok_button_text="Move chapter"
 add_child(dialog)
 dialog.add_cancel_button("Cancel")
 dialog.canceled.connect(dialog.queue_free)
 var panel=VBoxContainer.new()
 panel.add_theme_constant_override("separation",8)
 dialog.add_child(panel)
 var position=spin(origin+1,1,draft.data.chapters.size(),Callable())
 position.name="EditorChapterDestination"
 field_label(row(panel),"New chapter number",position)
 var neighbor=heading(panel,"",16,false)
 neighbor.name="EditorChapterDestinationPreview"
 neighbor.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
 var refresh=func(value):
  var index=int(value)-1
  if index==origin:
   neighbor.text="Current position"
  else:
   var relation="Before" if index<origin else "After"
   neighbor.text="%s %02d · %s"%[relation,index+1,draft.data.chapters[index].level.title]
  neighbor.tooltip_text=neighbor.text
 position.value_changed.connect(refresh)
 refresh.call(position.value)
 dialog.confirmed.connect(func():
  position.apply()
  var offset=int(position.value)-1-origin
  if offset!=0:move_chapter(offset)
  else:dialog.queue_free())
 popup_editor_dialog(dialog,Vector2i(460,180))
 position.get_line_edit().grab_focus()
 position.get_line_edit().select_all()

func confirm_remove():
 var dialog=ConfirmationDialog.new();dialog.title="Remove chapter?"
 dialog.dialog_text="Recruit arrivals and bond conversations scheduled here move to the next surviving chapter."
 add_child(dialog);dialog.popup_centered()
 dialog.confirmed.connect(func():dirty=true;select_chapter(draft.remove_chapter(selected)))
 dialog.canceled.connect(dialog.queue_free)

func new_draft():
 if dirty and not save_draft():return
 draft.data=draft.new_document(false);draft_key="";dirty=true
 select_chapter(restore_editor_state({}))

func save_draft() -> bool:
 var issue=draft.structural_problem(draft.data)
 if not issue.is_empty():status.text=issue;return false
 var saved=library.save(draft_key,draft.data,playtest_setup,chapter().key,rehearsal_state)
 if saved.is_empty():status.text="Could not save the draft. Copy the JSON to keep it.";return false
 draft_key=saved;dirty=false;draft_selection_changed.emit(draft_key,selected);status.text="Draft saved."
 return true

func open_library():
 var dialog=AcceptDialog.new();dialog.title="Local campaign drafts";add_child(dialog)
 dialog.ok_button_text="Close"
 dialog.close_requested.connect(dialog.queue_free)
 dialog.confirmed.connect(dialog.queue_free)
 var scroll=ScrollContainer.new();scroll.custom_minimum_size=Vector2(360,240);dialog.add_child(scroll)
 scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
 var list=VBoxContainer.new();list.size_flags_horizontal=SIZE_EXPAND_FILL;scroll.add_child(list)
 heading(list,"Saved drafts",21)
 var records=library.list_drafts()
 if records.is_empty():heading(list,"Save a draft to add it here.",17)
 var feedback=heading(list,"",15)
 for record in records:
  var entry=VBoxContainer.new();entry.add_theme_constant_override("separation",4);list.add_child(entry)
  var title=record.document.get("title","Campaign")
  var open=action(entry,title,func():open_saved_draft(record,false,dialog,feedback))
  open.name="EditorOpenDraft_"+record.key
  open.alignment=HORIZONTAL_ALIGNMENT_LEFT;open.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS;open.tooltip_text=title
  var actions=row(entry)
  action(actions,"Copy",func():open_saved_draft(record,true,dialog,feedback)).name="EditorCopyDraft_"+record.key
  action(actions,"Use chapter…",open_saved_chapter.bind(record,dialog,feedback),draft.data.chapters.size()>=Draft.MAX_CHAPTERS).name="EditorUseSavedChapter_"+record.key
  action(actions,"Remove",func():confirm_remove_draft(record,dialog,feedback)).name="EditorRemoveDraft_"+record.key
 heading(list,"Campaign templates",21)
 action(list,"Copy Poem’s campaign",open_template.bind(draft.load_poem_template.bind(false)))
 action(list,"Copy The Roads Between",open_template.bind(draft.load_roads_between_template)).name="EditorRoadsBetweenTemplate"
 action(list,"Copy Poem with the Valley battle",open_template.bind(draft.load_poem_template.bind(true))).name="EditorValleyTemplate"
 action(list,"Copy Riverwatch",open_template.bind(draft.load_riverwatch_template)).name="EditorRiverwatchTemplate"
 action(list,"Copy The Second Watch",open_template.bind(draft.load_second_watch_template)).name="EditorSecondWatchTemplate"
 action(list,"Copy The Unwritten Road",open_template.bind(draft.load_storybook_template)).name="EditorStorybookTemplate"
 action(list,"Copy The Last Margin",open_template.bind(draft.load_last_margin_template)).name="EditorLastMarginTemplate"
 action(list,"Copy The Binder’s Folio",open_template.bind(draft.load_binders_folio_template)).name="EditorBindersFolioTemplate"
 action(list,"Copy Hold the Valley Roads",open_template.bind(draft.load_valley_roads_trial,true))
 var signals=row(list)
 var permanent=CheckButton.new();permanent.name="EditorSignalsPermadeath"
 permanent.text="Permadeath";permanent.button_pressed=true
 permanent.tooltip_text="Both setups use Harder enemy forces, retry pressure, Death’s Door, and sacrifice effects. With permadeath on, the template also enables action saves, section restarts, and death legacies."
 action(signals,"Copy Signals in the Valley",func():
  open_template(draft.load_valley_signals_trial.bind(permanent.button_pressed),true))
 signals.add_child(permanent)
 dialog.popup_centered(Vector2i(440,360))

func open_saved_chapter(record: Dictionary,library_dialog: AcceptDialog,feedback: Label):
 var source=Draft.new()
 var error=source.decode(JSON.stringify(record.document,"",true,true))
 if not error.is_empty():feedback.text=error;return
 var destination=selected
 var dialog=ConfirmationDialog.new();dialog.name="EditorUseSavedChapterDialog"
 dialog.title="Use a saved chapter";dialog.ok_button_text="Copy chapter";dialog.dialog_hide_on_ok=false
 library_dialog.add_child(dialog)
 dialog.canceled.connect(dialog.queue_free)
 var panel=VBoxContainer.new();panel.add_theme_constant_override("separation",8);dialog.add_child(panel)
 heading(panel,source.data.title,19)
 heading(panel,"Insert after %02d · %s."%[destination+1,chapter().level.title],16)
 var picker=OptionButton.new();picker.name="EditorSavedChapterChoice"
 picker.fit_to_longest_item=false;picker.clip_text=true;picker.custom_minimum_size.y=42
 for index in source.data.chapters.size():
  picker.add_item("%02d · %s"%[index+1,source.data.chapters[index].level.title])
 picker.select(maxi(0,source.index_for(library.editor_state(record).chapter)))
 panel.add_child(picker)
 heading(panel,"The copy uses this draft’s company, rules and route atlas.",15)
 var message=heading(panel,"",15);message.name="EditorSavedChapterFeedback"
 dialog.confirmed.connect(func():
  var result=draft.copy_saved_chapter(destination,source.data.chapters,picker.selected)
  if result.has("error"):message.text=result.error;return
  dirty=true;active_tab=0
  library_dialog.queue_free()
  select_chapter.call_deferred(result.index))
 popup_editor_dialog(dialog,Vector2i(480,228))
 picker.grab_focus()

func open_saved_draft(record: Dictionary,make_copy: bool,dialog: AcceptDialog,feedback: Label):
 if dirty and not save_draft():feedback.text=status.text;return
 var chapter_index=selected
 if draft_key!=record.key:
  var error=draft.decode(JSON.stringify(record.document,"",true,true))
  if not error.is_empty():feedback.text=error;return
  chapter_index=restore_editor_state(record)
 elif not make_copy:
  dialog.queue_free();return
 if make_copy:
  draft.data=draft.data.duplicate(true)
  draft.data.title=draft.data.title.left(113)+" (copy)"
  draft_key="";dirty=true
 else:
  draft_key=record.key;dirty=false
 select_chapter.call_deferred(chapter_index)

func restore_editor_state(record: Dictionary) -> int:
 var saved=library.editor_state(record)
 playtest_setup.clear();playtest_setup.merge(saved.setup)
 rehearsal_state.clear();rehearsal_state.merge(saved.rehearsal)
 return maxi(0,draft.index_for(saved.chapter))

func confirm_remove_draft(record: Dictionary,dialog: AcceptDialog,feedback: Label):
 var confirm=ConfirmationDialog.new();confirm.name="EditorConfirmRemoveDraft"
 confirm.title="Remove saved draft?";confirm.ok_button_text="Remove"
 confirm.dialog_text="Remove the saved copy of “%s” from this device?"%record.document.get("title","Campaign")
 dialog.add_child(confirm)
 confirm.canceled.connect(confirm.queue_free)
 confirm.confirmed.connect(func():
  if not library.remove(record.key):
   feedback.text="Could not remove the saved draft.";confirm.queue_free();return
  if draft_key==record.key:
   draft_key="";draft_selection_changed.emit(draft_key,selected);validation()
  dialog.hide();dialog.queue_free();open_library())
 confirm.popup_centered()

func open_template(load_draft: Callable,trial=false):
 if dirty and not save_draft():return
 load_draft.call();draft_key="";dirty=true
 var start=restore_editor_state({})
 if trial:
  playtest_setup.fixed_seed=true
  playtest_setup.seed=472019
  start=draft.data.chapters.size()-2
 select_chapter.call_deferred(start)

func show_transfer():
 var dialog=AcceptDialog.new();dialog.name="EditorTransferDialog";dialog.title="Campaign JSON";add_child(dialog)
 dialog.ok_button_text="Close"
 dialog.canceled.connect(dialog.queue_free)
 dialog.confirmed.connect(dialog.queue_free)
 var panel=VBoxContainer.new();panel.add_theme_constant_override("separation",8);dialog.add_child(panel)
 heading(panel,"Copy this campaign or paste another Poem campaign document.",16,false)
 var source=multiline(draft.encode(),172,Callable());source.name="EditorTransferText"
 source.size_flags_vertical=SIZE_EXPAND_FILL;panel.add_child(source)
 var buttons=row(panel)
 action(buttons,"Copy JSON",func():DisplayServer.clipboard_set(source.text))
 var with_setup=CheckBox.new();with_setup.text="Include playtest setup in saved file";with_setup.name="EditorTransferSetup"
 with_setup.tooltip_text="Include the selected chapter, combat seed, starting retry pressure, and its last earlier-event choices."
 panel.add_child(with_setup)
 var files=row(panel)
 var feedback=heading(panel,"",15);feedback.name="EditorCampaignTransferStatus"
 action(buttons,"Import pasted JSON",func():import_campaign_text(source.text,feedback))
 action(files,"Open JSON file",func():open_campaign_file(dialog,feedback)).name="EditorOpenCampaignFile"
 action(files,"Save JSON file",func():save_campaign_file(dialog,feedback,with_setup.button_pressed)).name="EditorSaveCampaignFile"
 popup_editor_dialog(dialog,Vector2i(560,480))

func show_readiness():
 var dialog=AcceptDialog.new();dialog.name="EditorCampaignReadiness";dialog.title="Campaign readiness";add_child(dialog)
 dialog.confirmed.connect(dialog.queue_free);dialog.canceled.connect(dialog.queue_free)
 var scroll=ScrollContainer.new();scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
 scroll.custom_minimum_size=Vector2(452,260);dialog.add_child(scroll)
 var list=VBoxContainer.new();list.size_flags_horizontal=SIZE_EXPAND_FILL
 list.add_theme_constant_override("separation",12);scroll.add_child(list)
 var invalid=draft.structural_problem(draft.data)
 if not invalid.is_empty():
  heading(list,invalid,17)
 else:
  var company=draft.company_problem()
  if not company.is_empty():heading(list,company,17)
  for index in draft.data.chapters.size():
   var readiness=draft.battle_readiness(index)
   var section=VBoxContainer.new();section.add_theme_constant_override("separation",4);list.add_child(section)
   var outline="%02d · %s · %s"%[index+1,draft.data.chapters[index].level.title,readiness.title]
   var chapter_button=action(section,outline,func():active_tab=0;select_chapter(index))
   chapter_button.name="EditorReadinessChapter_%d"%index
   chapter_button.alignment=HORIZONTAL_ALIGNMENT_LEFT
   chapter_button.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
   if not readiness.description.is_empty():
    heading(section,readiness.description,16).name="EditorReadinessNote_%d"%index
   for target in readiness.get("targets",[]):
    var tile: Vector2i=target.tile
    var kind: String=target.kind
    var label: String={"ink_well":"ink well","seize":"standard","defend":"defense position","exit":"exit"}[kind]
    var jump=action(section,"Show %s at %d, %d"%[label,tile.x,tile.y],func():
     show_readiness_tile.call_deferred(index,tile,kind=="ink_well"))
    jump.name="EditorReadinessTile_%d_%d_%d"%[index,tile.x,tile.y]
    jump.alignment=HORIZONTAL_ALIGNMENT_LEFT
 popup_editor_dialog(dialog,Vector2i(560,420))

func show_readiness_tile(index: int,tile: Vector2i,show_ink_wells: bool):
 active_tab=0
 if show_ink_wells:ink_access_enabled=true
 select_chapter(index)
 focus_battle_tile(tile)

func map_search_locations() -> Array[Dictionary]:
 var layout=level()
 var bounds=Rect2i(Vector2i.ZERO,grid.board_size())
 var locations: Array[Dictionary]=[]
 var add=func(label: String,tile: Vector2i):
  if bounds.has_point(tile):locations.append({"label":label,"tile":tile})
 var marker=Draft.Rules.Winch.point
 for index in layout.deployment_positions.size():
  var tile=marker.call(layout.deployment_positions[index])
  add.call("Deployment %d · %d, %d"%[index+1,tile.x,tile.y],tile)
 var enemies=layout.enemies+layout.hard_enemies
 for index in enemies.size():
  var enemy=enemies[index]
  add.call(encounter_name(enemy,index,layout.enemies.size()),marker.call(enemy.position))
 for event in layout.get("site_scenes",[]):
  var tile=marker.call(draft.site_position(selected,event))
  var label="Escort %s · %d, %d"%[event.escort.name,tile.x,tile.y] if event.has("escort") else tile_scene_label(event)
  add.call(label,tile)
 if layout.objective in ["seize","defend"]:
  var points=[layout.objective_position]+layout.get("extra_standards",[])+draft.standard_pin_tiles(selected)
  for index in points.size():
   var tile=marker.call(points[index])
   var label="Defense position" if layout.objective=="defend" else "Standard %d"%(index+1)
   add.call("%s · %d, %d"%[label,tile.x,tile.y],tile)
 for exit in layout.get("exits",[]):
  var tile=marker.call(exit.position)
  add.call("Exit · %s · %d, %d"%[exit.name,tile.x,tile.y],tile)
 return locations

func apply_map_resize(dimensions: Vector2i):
 var has_crosswinds=level().has("crosswinds")
 draft.terrain_history.erase(chapter().key)
 draft.resize_map(level(),dimensions)
 grid.marks=draft.valley_marks(selected)
 grid.cursor=grid.cursor.clamp(Vector2i.ZERO,grid.board_size()-Vector2i.ONE)
 show_brush_options()
 grid.fit_map();grid.tile_inspected.emit(grid.cursor);update_terrain_history();changed()
 if has_crosswinds:rebuild()

func show_crop_preview(dimensions: Vector2i):
 var current=grid.board_size()
 var retained=Rect2i(Vector2i.ZERO,current.min(dimensions))
 var bounds=Rect2i(Vector2i.ZERO,dimensions)
 var removed=current.x*current.y-retained.get_area()
 var added=bounds.get_area()-retained.get_area()
 var dialog=AcceptDialog.new()
 dialog.name="EditorCropMapDialog";dialog.title="Crop battlefield";dialog.ok_button_text="Crop map"
 add_child(dialog)
 var cancel=dialog.add_cancel_button("Cancel")
 dialog.canceled.connect(dialog.queue_free)
 var panel=VBoxContainer.new();panel.add_theme_constant_override("separation",8);dialog.add_child(panel)
 var summary="%d × %d → %d × %d · %d tiles removed"%[current.x,current.y,dimensions.x,dimensions.y,removed]
 if added>0:summary+=" · %d plain tiles added"%added
 heading(panel,summary,18).name="EditorCropSummary"
 var preview=Grid.new()
 preview.name="EditorCropPreview";panel.add_child(preview)
 preview.configure(level(),grid.marks,grid.atlas)
 preview.crop_retained=retained
 preview.site_tiles=grid.site_tiles
 preview.linked_standards=grid.linked_standards
 preview.show_reveal_origin=grid.show_reveal_origin
 preview.cursor=Vector2i(-1,-1)
 preview.focus_mode=FOCUS_NONE;preview.mouse_filter=MOUSE_FILTER_IGNORE
 preview.custom_minimum_size.y=216
 heading(panel,"Red squares will be removed. Cropping clears this map’s terrain undo history.",15)
 var locations=map_search_locations().filter(func(location):return not bounds.has_point(location.tile))
 if not locations.is_empty():
  var label=heading(panel,"%d marked locations outside the new field. Reposition them to play the cropped map."%locations.size(),15)
  label.name="EditorCropPlacements"
  label.mouse_filter=MOUSE_FILTER_PASS
  label.tooltip_text="\n".join(locations.map(func(location):return location.label))
 else:
  var layout=level().duplicate(true)
  draft.resize_map(layout,dimensions)
  var issue=draft.map_structure_problem(layout)
  if not issue.is_empty() and issue!=draft.map_structure_problem(level()):
   heading(panel,issue,15).name="EditorCropPlacements"
 dialog.confirmed.connect(func():
  dialog.queue_free()
  apply_map_resize(dimensions)
  find_child("EditorResizeMap",true,false).grab_focus())
 popup_editor_dialog(dialog,Vector2i(540,450))
 cancel.grab_focus()

func show_map_overview(opener: Button):
 var dialog=AcceptDialog.new()
 dialog.name="EditorMapOverviewDialog"
 dialog.title="Map overview"
 dialog.ok_button_text="Go to tile"
 add_child(dialog)
 dialog.add_cancel_button("Cancel")
 dialog.canceled.connect(func():
  dialog.queue_free()
  opener.grab_focus())
 var panel=VBoxContainer.new()
 panel.add_theme_constant_override("separation",8)
 dialog.add_child(panel)
 heading(panel,"The gold outline shows your current view. Choose a tile to move there at this zoom.",16)
 var preview=Grid.new()
 preview.name="EditorMapOverviewGrid"
 preview.size_flags_vertical=SIZE_EXPAND_FILL
 panel.add_child(preview)
 preview.configure(level(),grid.marks,grid.atlas)
 preview.custom_minimum_size.y=260
 preview.paint_on_drag=false
 preview.view_window=grid.visible_region()
 preview.cursor=grid.cursor
 preview.site_tiles=grid.site_tiles
 preview.linked_standards=grid.linked_standards
 var location=heading(panel,"",15)
 location.name="EditorOverviewTile"
 var inspect=func(point: Vector2i):
  var terrain: String=Draft.Rules.TERRAIN_PROFILES[preview.terrain_at(point)].name
  location.text="Tile %d, %d · %s"%[point.x,point.y,terrain]
 var jump=func(point: Vector2i):
  dialog.hide()
  dialog.queue_free()
  focus_battle_tile(point,true)
 preview.tile_inspected.connect(inspect)
 preview.pointer_left_tiles.connect(func():inspect.call(preview.cursor))
 preview.tile_edited.connect(func(point,erase):
  if not erase:jump.call(point))
 dialog.confirmed.connect(func():jump.call(preview.cursor))
 inspect.call(preview.cursor)
 popup_editor_dialog(dialog,Vector2i(520,416))
 fit_editor_dialog(dialog,panel)
 preview.grab_focus()

func show_map_search():
 var locations=map_search_locations()
 var dimensions=grid.board_size()
 var find=func(query: String) -> Array:
  var coordinates=Array(query.split(",")).map(func(part):return part.strip_edges())
  if coordinates.size()==2 and coordinates.all(func(part):return part.is_valid_int()):
   var tile=Vector2i(int(coordinates[0]),int(coordinates[1]))
   if not Rect2i(Vector2i.ZERO,dimensions).has_point(tile):return []
   return [{"label":"Tile %d, %d"%[tile.x,tile.y],"value":tile}]
  var term=query.to_lower()
  var matches=[]
  for location in locations:
   if location.label.to_lower().contains(term):
    matches.append({"label":location.label,"value":location.tile})
  return matches
 show_editor_search({
  "dialog":"EditorMapSearchDialog","title":"Find on map","confirm":"Show on map",
  "hint":"Find a name or enter X, Y","field":"EditorMapSearch","list":"EditorMapLocations",
  "empty":"No matching locations.",
 },find,focus_battle_tile)

func show_editor_search(options: Dictionary,find: Callable,choose_result: Callable):
 var dialog=AcceptDialog.new()
 dialog.name=options.dialog;dialog.title=options.title;dialog.ok_button_text=options.confirm
 dialog.dialog_hide_on_ok=false
 add_child(dialog)
 dialog.add_cancel_button("Cancel")
 dialog.canceled.connect(dialog.queue_free)
 var panel=VBoxContainer.new();panel.add_theme_constant_override("separation",8);dialog.add_child(panel)
 var search=line_edit("",options.hint,100,Callable())
 search.name=options.field;search.clear_button_enabled=true
 var scope: CheckButton
 if options.has("scope"):
  var filter_row=row(panel)
  search.size_flags_horizontal=SIZE_EXPAND_FILL;filter_row.add_child(search)
  scope=CheckButton.new();scope.name=options.scope.name;scope.text=options.scope.label
  filter_row.add_child(scope)
 else:panel.add_child(search)
 var results=ItemList.new();results.name=options.list
 results.custom_minimum_size.y=152
 results.size_flags_vertical=SIZE_EXPAND_FILL
 results.auto_height=false;panel.add_child(results)
 var details: Label
 if options.has("details"):
  details=heading(panel,"",15);details.name=options.details
  details.max_lines_visible=3
  details.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
  details.custom_minimum_size.y=details.get_line_height()*3+details.get_theme_constant("line_spacing")*2
 var fit_content=fit_editor_dialog(dialog,panel)
 var show_details=func(index: int):
  if details==null:return
  details.text=results.get_item_tooltip(index) if index>=0 else ""
  details.visible=index>=0
 results.item_selected.connect(show_details)
 var no_results=heading(panel,options.empty,15)
 var update=func(value: String):
  results.clear()
  var query=value.strip_edges()
  var matches=find.call(query) if scope==null else find.call(query,scope.button_pressed)
  for entry in matches:
   results.add_item(entry.label)
   results.set_item_metadata(results.item_count-1,entry.value)
   results.set_item_tooltip(results.item_count-1,entry.get("detail",entry.label))
  var empty=results.item_count==0
  no_results.visible=empty;dialog.get_ok_button().disabled=empty
  if not empty:results.select(0)
  show_details.call(-1 if empty else 0)
  fit_content.call_deferred()
 var reveal=func():
  var picks=results.get_selected_items()
  if picks.is_empty() or not dialog.visible:return
  var target=results.get_item_metadata(picks[0])
  dialog.hide();dialog.queue_free()
  choose_result.call(target)
 dialog.confirmed.connect(reveal)
 results.item_activated.connect(func(_index):reveal.call())
 search.text_changed.connect(update)
 search.text_submitted.connect(func(_query):reveal.call())
 if scope!=null:scope.toggled.connect(func(_all):update.call(search.text))
 update.call("")
 popup_editor_dialog(dialog,Vector2i(522,400 if options.has("details") else 360))
 search.grab_focus()

func fit_editor_dialog(dialog: AcceptDialog,panel: VBoxContainer) -> Callable:
 var dialog_ref=weakref(dialog)
 var panel_ref=weakref(panel)
 var fit_content=func():
  var window=dialog_ref.get_ref()
  var content=panel_ref.get_ref()
  if window==null or content==null or not window.visible:return
  # The embedded dialog may finish sizing the footer after it first lays out its content.
  var footer_y=window.get_ok_button().get_global_rect().position.y
  var gap=content.get_theme_constant("separation")
  content.size.y=footer_y-content.get_global_rect().position.y-gap
 dialog.size_changed.connect(func():fit_content.call_deferred())
 var viewport=get_viewport()
 var recenter=func():
  if not dialog.visible:return
  dialog.position=Vector2i((viewport.get_visible_rect().size-Vector2(dialog.size))*.5)
  fit_content.call_deferred()
 viewport.size_changed.connect(recenter)
 dialog.tree_exited.connect(func():
  if is_instance_valid(viewport) and viewport.size_changed.is_connected(recenter):viewport.size_changed.disconnect(recenter))
 fit_content.call_deferred()
 return fit_content

func focus_battle_tile(tile: Vector2i,centered=false):
 if not Rect2i(Vector2i.ZERO,grid.board_size()).has_point(tile):return
 book.current_tab=0
 var target=grid
 target.cursor=tile
 await get_tree().process_frame
 if not is_instance_valid(target) or not target.is_visible_in_tree():return
 target.keep_cursor_visible(centered)
 target.tile_inspected.emit(tile)
 target.grab_focus()
 var page_scroll=book.get_current_tab_control() as ScrollContainer
 page_scroll.ensure_control_visible(target)

func import_campaign_text(raw: String,feedback: Label):
 var incoming=Draft.new()
 var issue=incoming.decode(raw)
 if not issue.is_empty():feedback.text=issue;return
 if dirty and not save_draft():feedback.text=status.text;return
 draft.data=incoming.data;draft_key="";dirty=true
 select_chapter.call_deferred(restore_editor_state({"editor":incoming.transferred_editor_state}))

func open_campaign_file(parent: Window,feedback: Label):
 if OS.has_feature("web"):
  open_browser_file(parent,feedback,MAX_CAMPAIGN_FILE_BYTES,".json,application/json",false,func(raw):
   import_campaign_text(raw,feedback))
  return
 var picker=campaign_file_picker(parent,false)
 picker.file_selected.connect(func(path):
  var file=FileAccess.open(path,FileAccess.READ)
  if file==null:feedback.text="Could not open the campaign file.";return
  if file.get_length()>MAX_CAMPAIGN_FILE_BYTES:
   feedback.text="This campaign document is too large.";file.close();return
  var raw=file.get_as_text();file.close()
  import_campaign_text(raw,feedback))
 picker.popup_centered_ratio(.72)

func open_browser_file(parent: Node,feedback: Label,limit: int,accept: String,binary: bool,receive: Callable,image_name="atlas"):
 JavaScriptBridge.eval(FileAccess.get_file_as_string("res://scripts/web_campaign_files.js"),true)
 var bridge=JavaScriptBridge.get_interface("poemCampaignFiles")
 if bridge==null:feedback.text="The browser file picker is unavailable.";return
 if not parent.has_meta("browser_file_picker"):
  parent.set_meta("browser_file_picker",true)
  parent.tree_exited.connect(func():bridge.cancel(),CONNECT_ONE_SHOT)
 browser_campaign_file_callback=JavaScriptBridge.create_callback(func(arguments):
  if not is_instance_valid(feedback) or arguments.size()!=2:return
  var problem=str(arguments[0])
  if not problem.is_empty():feedback.text=problem;return
  receive.call(str(arguments[1])))
 bridge.open(limit,browser_campaign_file_callback,accept,binary,false,image_name)

func save_campaign_file(parent: Window,feedback: Label,include_setup: bool):
 var title=draft.data.title.validate_filename().strip_edges()
 if title.is_empty():title="campaign"
 var filename=title.left(80)+".campaign.json"
 var history=rehearsal_state if rehearsal_state.get("chapter")==chapter().key else {}
 var editor_state=library.playtest_state(playtest_setup,chapter().key,history) if include_setup else {}
 var payload=draft.encode(editor_state)
 if OS.has_feature("web"):
  JavaScriptBridge.download_buffer(payload.to_utf8_buffer(),filename,"application/json")
  return
 var picker=campaign_file_picker(parent,true)
 picker.current_file=filename
 picker.file_selected.connect(func(path):
  var written=LocalTextExport.write(path,payload)
  feedback.text="Saved "+path.get_file()+"." if written else "Could not save the campaign file.")
 picker.popup_centered_ratio(.72)

func campaign_file_picker(parent: Node,saving: bool,extensions="*.json",description="Campaign JSON") -> FileDialog:
 var picker=FileDialog.new();picker.name="EditorCampaignFilePicker"
 picker.access=FileDialog.ACCESS_FILESYSTEM;picker.file_mode=FileDialog.FILE_MODE_SAVE_FILE if saving else FileDialog.FILE_MODE_OPEN_FILE
 picker.add_filter(extensions,description)
 parent.add_child(picker);picker.canceled.connect(picker.queue_free)
 picker.file_selected.connect(func(_path):picker.queue_free())
 return picker

func launch(index: int,resume: bool,allow_single=false):
 var issues=draft.playtest_readiness(index)
 var single_battle=not issues[0].is_empty()
 if single_battle and (not allow_single or not issues[1].is_empty()):return
 remember_playtest()
 draft_selection_changed.emit(draft_key,selected)
 playtest_requested.emit(index,resume,single_battle)

func remember_playtest():
 if not draft_key.is_empty() and not dirty:library.remember_playtest(draft_key,playtest_setup,chapter().key,rehearsal_state)

func changed():
 dirty=true
 validation()

func validation():
 if not is_instance_valid(status):return
 var issues=draft.playtest_readiness(selected)
 var issue=issues[0]
 status.text=("Unsaved draft" if dirty else "Ready to playtest") if issue.is_empty() else issue
 var selected_ready=issues[1].is_empty()
 play_buttons[0].disabled=not issue.is_empty()
 play_buttons[1].disabled=not selected_ready
 play_buttons[2].disabled=not selected_ready
 play_buttons[1].text="Test this battle" if not issue.is_empty() and selected_ready else "Play chapter"
 play_buttons[2].text="Resume battle test" if not issue.is_empty() and selected_ready else "Resume playtest"
 play_after_losses.disabled=not selected_ready or not draft.data.settings.permadeath or draft.recruits_before_chapter(selected).is_empty()
 refresh_starting_sight(selected_ready)
 refresh_signal_coverage()
 refresh_ink_access()
 refresh_ink_road()
 refresh_deployment_routes(selected_ready)

func refresh_starting_sight(selected_ready: bool):
 var supported=Draft.Rules.Fog.supports_fog(level())
 base_sight.visible=supported
 base_sight_label.visible=supported
 sight_preview_button.visible=supported
 sight_preview_button.disabled=not selected_ready
 enemy_sight_button.visible=supported
 enemy_sight_button.disabled=not selected_ready
 var settings=draft.data.settings
 var rain_shroud=settings.get("forecast_rain",false) and level().get("rain",{}).get("shrouds_sight",false)
 var snow_shroud=settings.get("forecast_snow",false) and level().get("snow",{}).get("shrouds_sight",false)
 var nightfall=settings.get("nightfall",false) and level().has("nightfall_turn")
 var preview=sight_preview_enabled or enemy_sight_enabled
 sight_weather_row.visible=supported and selected_ready and preview and (rain_shroud or snow_shroud or nightfall)
 var sight={};var enemy_sight={}
 if supported and selected_ready and preview:
  var compiled=draft.compile(false)
  var game=Draft.Rules.new(compiled.content)
  Draft.prepare_playtest(game,compiled.settings,selected,0,0)
  game.trials.flags.fog=true
  game.start_battle()
  if sight_weather_row.visible:game.turn=sight_weather_turn
  if enemy_sight_enabled:
   enemy_sight=game.Fog.enemy_sight(game)
  else:
   sight=game.Fog.sight(game)
 grid.show_starting_sight(sight)
 grid.show_enemy_sight(enemy_sight)

func refresh_signal_coverage():
 var fog=Draft.Rules.Fog
 var signals={}
 if fog.supports_fog(level()):
  for site in level().get("site_scenes",[]):
   if site.get("signal_light",false):signals[site.id]=site
 var signal_row=signal_coverage_picker.get_parent()
 signal_row.visible=not signals.is_empty()
 signal_row.get_parent().visible=signal_row.visible or sight_weather_row.visible
 var options=[["","Off"]]
 for key in signals:
  var site=signals[key]
  if site.has(fog.REFLECTOR):
   for side in ["rest","turned"]:options.append([key+":"+side,site[fog.REFLECTOR][side+"_name"].capitalize()])
  else:options.append([key,tile_scene_label(site)])
 if options!=signal_coverage_options:
  signal_coverage_options=options
  signal_coverage_picker.clear()
  var current=0
  for index in options.size():
   var choice_row=options[index]
   signal_coverage_picker.add_item(choice_row[1])
   signal_coverage_picker.set_item_metadata(index,choice_row[0])
   if choice_row[0]==signal_coverage_id:current=index
  signal_coverage_picker.select(current)
  signal_coverage_id=options[current][0]
 var coverage={}
 var signal_id=signal_coverage_id.get_slice(":",0)
 if signals.has(signal_id):
  var site=signals[signal_id]
  var position=fog.signal_center(site,signal_coverage_id.ends_with(":turned")) if site.has(fog.REFLECTOR) else Draft.Rules.Winch.point(draft.site_position(selected,site))
  fog.light_radius(coverage,position,fog.signal_radius(site),grid.board_size())
 signal_coverage_count.visible=not coverage.is_empty()
 signal_coverage_count.text="%d revealed tiles"%coverage.size()
 grid.show_signal_coverage(coverage)

func refresh_ink_access():
 var layout=level()
 var available=layout.get("field_setting","")=="storybook" and layout.get("site_scenes",[]).any(func(site):return site.has("floodgate"))
 ink_access_button.get_parent().visible=available
 ink_access_count.visible=available and ink_access_enabled
 var access=draft.ink_well_access(layout) if ink_access_count.visible else {}
 var states=access.values()
 ink_access_count.text="%d reachable now · %d after crossing · %d cut off or invalid"%[states.count("opening"),states.count("linked"),states.count("blocked")]
 grid.show_ink_access(access)

func refresh_ink_road():
 var sites={}
 var layout=level()
 var ink=layout.get("field_setting","")=="storybook"
 crossing_preview_label.text="Ink Road Preview" if ink else "Drawbridge Preview"
 for site in layout.get("site_scenes",[]):
  if site.has("floodgate"):sites[site.id]=site
 var options=[["","Off"]]
 for id in sites:options.append([id,tile_scene_label(sites[id])])
 if options!=ink_road_options:
  ink_road_options=options
  ink_road_picker.clear()
  var current=0
  for index in options.size():
   var option=options[index]
   ink_road_picker.add_item(option[1]);ink_road_picker.set_item_metadata(index,option[0])
   if option[0]==ink_road_id:current=index
  ink_road_picker.select(current)
  ink_road_id=options[current][0]
 ink_road_picker.get_parent().visible=not sites.is_empty()
 var site=sites.get(ink_road_id,{})
 ink_road_summary.visible=not site.is_empty()
 var route: Array[Vector2i]=[]
 var light={}
 var valid=false
 var drawbridge={}
 if not site.is_empty():
  var winch=Draft.Rules.Winch
  var origin=winch.point(site.position)
  var bank=winch.far_bank(site)
  var span=winch.water_span(site)
  route.append(origin);route.append_array(span);route.append(bank)
  var problem=draft.floodgate_crossing(layout,site).problem
  if not draft.walkable(layout,site.position):
   problem="Place the well on passable ground." if ink else "Place the winch on passable ground."
  valid=problem.is_empty()
  ink_road_summary.text=problem
  if not ink:
   drawbridge=describe_drawbridge(layout,site,bank)
   if valid:ink_road_summary.text=drawbridge.summary
  elif valid:
   var ink_turns=int(site.floodgate.get("ink_turns",0))
   var light_turns=int(site.floodgate.get("light_turns",0))
   var duration="Ink lasts %d turns"%ink_turns if ink_turns>0 else "Permanent ink"
   var details=["%d span tiles"%span.size(),duration,"Landing %d, %d"%[bank.x,bank.y]]
   var fog=Draft.Rules.Fog
   if fog.supports_fog(layout) and draft.data.settings.get("fog",false):
    fog.light_ink_road(light,site,grid.board_size())
    details.append("%d lit tiles"%light.size())
    if light_turns>0:details.append("Bank light lasts %d turns"%light_turns)
   ink_road_summary.text=" · ".join(details)
 grid.show_ink_road(route,light,valid)
 grid.show_drawbridge(drawbridge)

func describe_drawbridge(layout: Dictionary,site: Dictionary,bank: Vector2i) -> Dictionary:
 var winch=Draft.Rules.Winch
 var lifted=winch.lifted_span(site)
 var details=["Gold deck lowers"]
 if not lifted.is_empty():details.append("Crossed deck lifts")
 var name=site.floodgate.get(winch.ENEMY_OPERATOR,"")
 var crew=Vector2i(-1,-1)
 if name in winch.mobile_operators(layout):
  var roster=layout.enemies+layout.get("hard_enemies",[])
  var operator=roster.filter(func(foe):return foe.get("name","")==name)[0]
  crew=winch.point(operator.position)
  details.append("Far winch %d, %d"%[bank.x,bank.y])
  details.append("Ring marks %s (%d, %d)"%[name,crew.x,crew.y])
  if draft.walkable(layout,[bank.x,bank.y]) and not draft.route_between(layout,bank,[crew]):
   details.append("No ground route from the crew’s placement")
 else:
  details.append("Far bank %d, %d"%[bank.x,bank.y])
 return {"lifted":lifted,"crew":crew,"summary":" · ".join(details)}

func refresh_deployment_routes(selected_ready: bool):
 deployment_route_picker.disabled=not selected_ready
 var active=selected_ready and deployment_route_profile!="Off"
 var routes=draft.deployment_routes(selected,deployment_route_profile,deployment_approach_condition) if active else {}
 var approaches=routes.get("approaches",[])
 deployment_approach_row.visible=not approaches.is_empty()
 if deployment_approach_row.visible:
  deployment_approach_picker.clear()
  deployment_approach_picker.add_item("Main road")
  deployment_approach_picker.set_item_metadata(0,[])
  var picked=0
  for approach in approaches:
   var condition=[approach.token,approach.seen]
   deployment_approach_picker.add_item(approach.name)
   var index=deployment_approach_picker.item_count-1
   deployment_approach_picker.set_item_metadata(index,condition)
   if condition==deployment_approach_condition:picked=index
  deployment_approach_picker.select(picked)
  deployment_approach_condition=deployment_approach_picker.get_item_metadata(picked)
 deployment_route_legend.visible=not routes.is_empty()
 if deployment_route_legend.visible:
  var movement="Dismounted" if routes.dismounted else "One move"
  deployment_route_summary="Blue reach · %s (%d movement)"%[movement,routes.allowance]
  if not routes.approach.is_empty():deployment_route_summary+=" · Gold slots moved"
 var changed_preview=grid.show_deployment_routes(routes.get("costs",{}),int(routes.get("allowance",0)),routes.get("positions",[]))
 if changed_preview or deployment_route_legend.visible:grid.tile_inspected.emit(grid.cursor)

func page(book: TabContainer,title: String) -> VBoxContainer:
 var scroll=ScrollContainer.new();scroll.name=title;scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;book.add_child(scroll)
 var panel=VBoxContainer.new();panel.size_flags_horizontal=SIZE_EXPAND_FILL;panel.add_theme_constant_override("separation",8)
 scroll.add_child(panel);return panel

func field_label(parent: Control,text: String,control: Control) -> Label:
 var label=heading(parent,text,16)
 label.autowrap_mode=TextServer.AUTOWRAP_OFF;label.size_flags_vertical=SIZE_SHRINK_CENTER
 control.size_flags_horizontal=SIZE_EXPAND_FILL;parent.add_child(control)
 return label

func popup_editor_dialog(dialog: AcceptDialog,dimensions: Vector2i):
 var button=dialog.get_ok_button()
 button.add_theme_color_override("font_color",Color("443e36"))
 button.add_theme_color_override("font_hover_color",Color("312a21"))
 button.add_theme_color_override("font_pressed_color",Color("312a21"))
 button.add_theme_color_override("font_focus_color",Color("312a21"))
 dialog.wrap_controls=false
 dialog.min_size=dimensions
 dialog.popup_centered(dimensions)

func heading(parent: Control,text: String,font_size: int,wrap=true) -> Label:
 var label=Label.new();label.text=text
 label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART if wrap else TextServer.AUTOWRAP_OFF
 label.add_theme_font_size_override("font_size",font_size);label.add_theme_color_override("font_color",GOLD)
 parent.add_child(label);return label

func row(parent: Control) -> HBoxContainer:
 var result=HBoxContainer.new();result.add_theme_constant_override("separation",8);parent.add_child(result);return result

func action(parent: Control,text: String,used: Callable,disabled=false) -> Button:
 var button=Button.new();button.text=text;button.disabled=disabled
 button.custom_minimum_size.y=42;button.size_flags_horizontal=SIZE_EXPAND_FILL
 if used.is_valid():button.pressed.connect(used)
 parent.add_child(button);return button

func choice(choices: Array,current: String,used: Callable) -> OptionButton:
 var field=OptionButton.new();field.custom_minimum_size.y=42
 for item in choices:
  field.add_item(str(item));field.set_item_metadata(field.item_count-1,item)
 field.select(maxi(0,choices.find(current)))
 if used.is_valid():field.item_selected.connect(func(index):used.call(field.get_item_metadata(index)))
 return field

func spin(value: int,low: int,high: int,used: Callable) -> SpinBox:
 var control=SpinBox.new();control.min_value=low;control.max_value=high;control.value=value
 control.custom_minimum_size.y=42
 if used.is_valid():control.value_changed.connect(used)
 return control

func line_edit(value: String,hint: String,maximum: int,used: Callable) -> LineEdit:
 var control=LineEdit.new();control.text=value;control.placeholder_text=hint;control.max_length=maximum
 control.custom_minimum_size.y=42
 if used.is_valid():control.text_changed.connect(used)
 return control

func multiline(value: String,height: int,used: Callable) -> TextEdit:
 var control=TextEdit.new();control.text=value;control.custom_minimum_size.y=height
 control.wrap_mode=TextEdit.LINE_WRAPPING_BOUNDARY
 if used.is_valid():control.text_changed.connect(func():used.call(control.text))
 return control
