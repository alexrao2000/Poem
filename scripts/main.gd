extends Node3D
signal reading_order_chosen(hold: bool)

const FieldAssists=preload("res://scripts/field_assists.gd")
const CharterArt=preload("res://scripts/charter_art.gd")
const Rules = preload("res://scripts/rules.gd")
const CampaignDraftModel=preload("res://scripts/campaign_draft.gd")
const CampaignSettings=preload("res://scripts/campaign_settings.gd")
const DebugSession=preload("res://scripts/debug_session.gd")
const LocalTextExport=preload("res://scripts/local_text_export.gd")
const MAX_DEBUG_REPORT_FILE_BYTES=8*Rules.MAX_SAVE_CODE_LENGTH
const EquipmentComparison=preload("res://scripts/equipment_comparison.gd")
const Portraits = preload("res://scripts/portraits.gd")
const WeaponIcons=preload("res://scripts/weapon_icons.gd")
const MapUnit=preload("res://scripts/campaign_map_unit.gd")
const MapStaffTransfer=preload("res://scripts/map_staff_transfer.gd")
const PreviewMapSprite=preload("res://scripts/preview_map_sprite.gd")
const PreviewCamera=preload("res://scripts/preview_camera.gd")
const PROMOTION_STATS={"max_hp":"HP","pow":"Power","defense":"Defense","resistance":"Resistance","speed":"Speed","move":"Move","heal":"Staff healing","hit":"Hit","crit":"Crit"}
const ActionRange=preload("res://scripts/action_range.gd")
const MapOverlay=preload("res://scripts/map_overlay.gd")
const MapSurface=preload("res://scripts/map_surface.gd")
const GROUND_SEARCH_TINT=Color(.96,.72,.46,.40)
const TerrainCard=preload("res://scripts/terrain_card.gd")
const BattleHeader=preload("res://scripts/battle_header.gd")
const TacticalNotice=preload("res://scripts/tactical_notice.gd")
const BattleMapInset=preload("res://scripts/battle_map_inset.gd")
const MenuLayout=preload("res://scripts/menu_layout.gd")
const BattleForecast=preload("res://scripts/battle_forecast.gd")
const WindbreakFixture=preload("res://scripts/windbreak_fixture.gd")
const CloudSky=preload("res://scripts/cloud_sky.gd")
const FOG_FIELDS=["fog_enabled","fog_mode","fog_density","fog_depth_begin","fog_depth_end","fog_depth_curve","fog_light_color","fog_light_energy","fog_sky_affect"]
const BattlefieldLighting=preload("res://scripts/battlefield_lighting.gd")
const AnchorFixtures=preload("res://scripts/engine_anchor_fixture.gd")
const FerryVisuals=preload("res://scripts/field_ferry_visuals.gd")
var map_catalog=preload("res://scripts/campaign_catalog.gd").new()
var map_facings: Dictionary={}
const InterfaceSkin=preload("res://scripts/interface_skin.gd")
const StorySurvivors=preload("res://scripts/story_survivors.gd")
var portraits=Portraits.new()
var story: Dictionary
var roads_between_template: Dictionary
var storybook_template: Dictionary
var last_margin_template: Dictionary
var binders_folio_template: Dictionary
var profiles: Dictionary
var dialogue_lines: Array=[]
var dialogue_index=0
var dialogue_callback: Callable
var dialogue_label: Label
var dialogue_name: Label
var dialogue_portrait: TextureRect
var dialogue_stage: Control
var dialogue_reveal=0.0
var dialogue_preview_cast: Dictionary={}
const DialogueBackdrop=preload("res://scripts/dialogue_backdrop.gd")
const CombatTrail=preload("res://scripts/combat_trail.gd")
const CombatImpact=preload("res://scripts/combat_impact.gd")
const CombatHitStop=preload("res://scripts/combat_hit_stop.gd")
const CombatHeal=preload("res://scripts/combat_heal.gd")
const CombatProjectile=preload("res://scripts/combat_projectile.gd")
const CombatSpell=preload("res://scripts/combat_spell.gd")
const PROJECTILE_FLIGHT_TIME=.23
const AXE_FLIGHT_TIME=.32
const BOW_FLIGHT_TIME=.39
const DODGE_STEP_TIME=.12
const CombatCamera=preload("res://scripts/combat_camera.gd")
const CombatHUD=preload("res://scripts/combat_hud.gd")
const CombatCaption=preload("res://scripts/combat_caption.gd")
const CombatDefeat=preload("res://scripts/combat_defeat.gd")
const ArenaContactShadow=preload("res://scripts/arena_contact_shadow.gd")
const SnowContactPrint=preload("res://scripts/snow_contact_print.gd")
const CombatSupportMotion=preload("res://scripts/combat_support_motion.gd")
const Commanders=preload("res://scripts/commanders.gd")
const CombatTransition=preload("res://scripts/combat_transition.gd")
const PhaseRecallVisual=preload("res://scripts/phase_recall_visual.gd")
const ProgressReward=preload("res://scripts/progress_reward.gd")
const ScoreDirector=preload("res://scripts/score_director.gd")
const PhaseBanner=preload("res://scripts/phase_banner.gd")
var phase_skip=false
var phase_banner_active=false
var pending_ally_entries: Dictionary={}
var chapter_card_active=false
var chapter_card_skip=false
const ValleyBattle=preload("res://scripts/world_map_battle.gd")
const FieldStandard=preload("res://scripts/field_standard.gd")
var valley_reveal_active=false
var editor_reveal_close_pending=false
var valley_reveal_skip=false
var atlas_return_control=""
var atlas_grid_enabled=false
var atlas_units_enabled=false
var atlas_reach_enabled=false
var rally_company_return=""
var rally_company_state: Rules
const CriticalCutin=preload("res://scripts/critical_cutin.gd")
const Fighters = preload("res://scripts/fighters.gd")
const ImportedFighter=preload("res://scripts/imported_fighter.gd")
var fighters: RefCounted
const Scenery = preload("res://scripts/scenery.gd")
var scenery: RefCounted
const CLASSES = ["Vanguard","Knight","Ranger","Arcanist","Warden","Rider","Corsair","Duelist"]
var game = Rules.new():
	set(value):
		game=value
		var artwork: Dictionary=game.content.get("recruit_portraits",{}).duplicate()
		var sprites: Dictionary=game.content.get("recruit_map_sprites",{}).duplicate()
		for guest in game.content.get("guest_speakers",{}).values():
			if guest.has("portrait_image"):artwork[guest.id]=guest.portrait_image
			if guest.has("sprite_image"):sprites[guest.id]=guest.sprite_image
		portraits.set_campaign_portraits(artwork)
		map_catalog.set_campaign_sprites(sprites)
var preferences=preload("res://scripts/preferences.gd").new()
var settings_path="user://preferences.json"
var options_return="title"
var tactics=preload("res://scripts/tactics.gd").new()
var camera: Camera3D
const TacticalCamera=preload("res://scripts/tactical_camera.gd")
var map_navigation=TacticalCamera.new()
var map_home_extent=Vector2.ZERO
var environment: Environment
var sunlight: DirectionalLight3D
var default_lighting: Dictionary
var world: Node3D
var markers: Node3D
var pieces: Node3D
var stage: Node3D
var forecast_stage: Node3D
var forecast_match: Array=[]
var forecast_fighters: Dictionary={}
var forecast_preparation=0
var canvas: CanvasLayer
var ui: Control
var side: VBoxContainer
var terrain_card: Control
var battle_header: Control
var forecast_panel: Control
var battle_menu: Control
var battle_hint: Label
var battle_input_controller=false
var battle_orders_focused=false
var field_map: Control
var field_map_enabled=false
var status: Label
var objective_label: Label
var selected = null
var attack_with_art=false
var attack_with_encircle=false
var attack_with_lunge=false
var target = null:
	set(value):
		if target!=value:
			attack_with_art=false;attack_with_encircle=false;attack_with_lunge=false
			var keep=[]
			if not busy and selected!=null and (value==null or can_show_exchange(selected,value)):
				keep.append(selected)
			clear_forecast_fighters(keep)
		target=value
var origin = null
var busy = false
var screen = "title"
var music: AudioStreamPlayer
var score: AudioStreamSynchronized:
	get:return score_director.score if is_instance_valid(score_director) else null
var score_director: ScoreDirector
var sfx_streams: Dictionary={}
var sfx_players: Array=[]
var interface_audio=preload("res://scripts/ui_audio.gd").new()
var travel_audio=preload("res://scripts/travel_audio.gd").new()
const FieldAudio=preload("res://scripts/field_audio.gd")
var field_audio=FieldAudio.new()
var music_transition: Tween
var music_target=0.0
var sprites: Array = []
var unit_nodes: Dictionary={}
var moving_id=""
var route_preview: Node3D
var last_hover=Vector2i(-1,-1)
var cursor_tile=Vector2i.ZERO
var cursor_visible=false
var clock = 0.0
var skip_combat = false
var show_danger = false
var tracked_threats=preload("res://scripts/tracked_threats.gd").new()
var staff_recipient: Dictionary={}
var drop_mode=false
var scout_targets={}
var folding_runner=false
var preview_actor: Node3D
var preview_unit: Dictionary
var preview_return=Callable()
var encounter_return="debug_tools"
var encounter_recruit="lyra"
var encounter_training=""
var encounter_item=""
var encounter_chapter=-1
var encounter_commander=false
var reward_panel: PanelContainer
var reward_skip=false
var transfer_text: TextEdit
var transfer_return="title"
var browser_transfer_callback
var browser_save_file_callback
const GOLD = Color("8d6a32")
const INK = Color("e8e0cb")
const SAVE = "user://campaign.json"
var save_path=SAVE
var debug_session=DebugSession.new()
var debug_setup_chronicle="The Roads Between"
var campaign_draft
const CampaignDraftLibrary=preload("res://scripts/campaign_draft_library.gd")
var campaign_draft_library=CampaignDraftLibrary.new()
var campaign_editor_key=""
var campaign_editor_chapter=0
var campaign_editor_return="title"
var campaign_editor
var campaign_preview={}
enum CompanyRosterView { ALL, READY, DEPLOYED }
var company_roster_view=CompanyRosterView.ALL
var company_roster_search=""
var campaign_playtest_setup=CampaignDraftLibrary.DEFAULT_SETUP.duplicate()
var campaign_rehearsal={}
var campaign_playtest_directory="user://"
var debug_duelists=preload("res://scripts/debug_duelist_models.gd").new()
var revised_enemies=preload("res://scripts/revised_enemy_models.gd").new()
var debug_vanguard=preload("res://scripts/debug_source_models.gd").new(["vanguard","vanguard_male"])
var debug_caster=preload("res://scripts/debug_source_models.gd").new(["caster","caster_female"])
var debug_corsair=preload("res://scripts/debug_source_models.gd").new(["corsair_female","corsair_male"])
var debug_ranger=preload("res://scripts/debug_source_models.gd").new(["ranger_female","ranger_male"])
var debug_knight=preload("res://scripts/debug_source_models.gd").new(["knight_female","knight_male"])
var debug_rider=preload("res://scripts/debug_source_models.gd").new(["rider_female","rider_male"])
var debug_warden=preload("res://scripts/debug_source_models.gd").new(["warden","warden_female"])
var save_failed=false
var save_warning_queued=false

func fit_browser_view():
	var window=get_window()
	var aspect=float(window.size.x)/maxf(1.0,window.size.y)
	# Use a smaller design width at taller ratios so type and controls
	# do not shrink to the letterboxed landscape scale.
	var compact=1.0-smoothstep(1.18,1.59,aspect)
	var width=roundi(lerpf(1440.0,1088.0,compact))
	var size=Vector2i(width,roundi(width*.625))
	if window.content_scale_size!=size:window.content_scale_size=size

func _ready():
	var controller_buttons={&"ui_accept":JOY_BUTTON_A,&"ui_cancel":JOY_BUTTON_B,
		&"ui_up":JOY_BUTTON_DPAD_UP,&"ui_down":JOY_BUTTON_DPAD_DOWN,
		&"ui_left":JOY_BUTTON_DPAD_LEFT,&"ui_right":JOY_BUTTON_DPAD_RIGHT}
	for action in controller_buttons:
		var index=controller_buttons[action]
		var mapped=InputMap.action_get_events(action).any(func(event):
			return event is InputEventJoypadButton and event.device==-1 and event.button_index==index)
		if mapped:continue
		var button=InputEventJoypadButton.new()
		button.device=-1
		button.button_index=index
		InputMap.action_add_event(action,button)
	if OS.has_feature("web"):
		get_window().content_scale_aspect=Window.CONTENT_SCALE_ASPECT_EXPAND
		get_window().size_changed.connect(fit_browser_view)
		fit_browser_view()
	var map_catalog_loaded=map_catalog.open("res://visuals/units.json")
	assert(map_catalog_loaded,"Campaign map sprite catalog must be valid")
	story=JSON.parse_string(FileAccess.get_file_as_string("res://data/story.json"))
	profiles=JSON.parse_string(FileAccess.get_file_as_string("res://data/characters.json"))
	scenery=Scenery.new()
	fighters=Fighters.new()
	RenderingServer.set_default_clear_color(Color("b9c7ca"))
	var env = WorldEnvironment.new()
	var settings = Environment.new()
	environment=settings
	settings.background_mode=Environment.BG_SKY
	var sky=Sky.new();var sky_material=ProceduralSkyMaterial.new()
	sky_material.sky_top_color=Color("6c9dc5");sky_material.sky_horizon_color=Color("d8dbce")
	sky_material.ground_bottom_color=Color("7a8163");sky_material.ground_horizon_color=Color("d8dbce")
	sky_material.sky_cover=CloudSky.texture();sky_material.sky_cover_modulate=CloudSky.tint("road")
	sky.sky_material=sky_material;settings.sky=sky
	settings.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	settings.ambient_light_color=Color("aabbd1")
	settings.ambient_light_energy=0.55
	env.environment=settings
	add_child(env)
	var sun = DirectionalLight3D.new()
	sunlight=sun
	sun.rotation_degrees=Vector3(-55,-25,0)
	sun.light_color=Color("ffe2ad")
	sun.light_energy=1.1
	sun.shadow_enabled=true
	add_child(sun)
	default_lighting=lighting_state()
	camera=Camera3D.new()
	add_child(camera)
	camera.current=true
	canvas=CanvasLayer.new()
	add_child(canvas)
	preferences.load_file(settings_path)
	setup_audio();apply_audio_preferences()
	show_title()
	get_viewport().size_changed.connect(resize_map_home)

func setup_audio():
	add_child(interface_audio);interface_audio.configure(preferences.volume_db("effects"))
	add_child(travel_audio);travel_audio.configure(preferences.volume_db("effects"))
	add_child(field_audio)
	score_director=ScoreDirector.new();add_child(score_director);score_director.configure(preferences.volume_db("music"),campaign_score_profile(game.chapter))
	music=score_director.player
	for effect in ["select","swing","hit","critical","heal","magic","phase","guard","cutin","levelup","approach","legacy-vigil","valley-unroll","valley-approach","mill-round","tide-bell","folio-stroke","folio-fold","folio-clasp","victory","flood-rush","draw_watchtower","return_mothlight"]:
		sfx_streams[effect]=load("res://assets/audio/"+effect+".wav")
	for family in ["sword","axe","lance","bow","ember","gale","thunder","mothlight"]:
		sfx_streams["release_"+family]=load("res://assets/audio/release_"+family+".wav")
		sfx_streams["impact_"+family]=load("res://assets/audio/impact_"+family+".wav")
	for i in range(6):
		var player=AudioStreamPlayer.new();player.volume_db=-12;sfx_players.append(player);add_child(player)
	for i in range(4):
		var voice=AudioStreamPlayer2D.new()
		voice.name="ArenaEffect%d"%i
		voice.playback_type=AudioServer.PLAYBACK_TYPE_STREAM
		voice.attenuation=0.0;voice.max_distance=16384.0;voice.panning_strength=.75
		sfx_players.append(voice);add_child(voice)

func play_sfx(effect: String,source=Vector3.INF):
	if source.is_finite() and not camera.is_position_behind(source):
		var view=get_viewport().get_visible_rect()
		var x=camera.unproject_position(source).x
		var margin=view.size.x*.10
		for voice in sfx_players:
			if voice is AudioStreamPlayer2D and not voice.playing:
				voice.position=Vector2(clampf(x,view.position.x+margin,view.end.x-margin),view.get_center().y)
				voice.stream=sfx_streams.get(effect);voice.play();return
	for player in sfx_players:
		if player is AudioStreamPlayer and not player.playing:
			player.stream=sfx_streams.get(effect);player.play();return

func combat_release_sound(unit: Dictionary) -> String:
	var family=game.item_for(unit).id if unit.weapon=="magic" else unit.weapon
	var effect="release_"+family
	return effect if sfx_streams.has(effect) else "magic" if unit.weapon=="magic" else "swing"

func combat_spell_visual(unit: Dictionary,event: Dictionary={}) -> String:
	if event.has("edge_spell"):return event.edge_spell
	if unit.weapon!="magic":return ""
	var folio=game.item_for(unit).id
	if folio=="thunder" and game.info().get("field_setting","")==scenery.Storybook.SETTING and Commanders.profile(unit).get("id","")=="the_binder":
		return CombatSpell.INK_THUNDER
	return folio

func attack_uses_projectile(weapon: String, distance: int) -> bool:
	return weapon in ["bow","magic"] or (weapon in ["lance","axe"] and distance>1)

func combat_contact_sounds(unit: Dictionary,event: Dictionary) -> Array:
	if not event.hit:return []
	if event.damage<=0:return ["guard"]
	var family="gale" if event.has("edge_spell") else game.item_for(unit).id if unit.get("weapon","")=="magic" else unit.get("weapon","")
	var effect="impact_"+family
	var sounds=[effect] if sfx_streams.has(effect) else []
	if event.crit:sounds.append("critical")
	elif sounds.is_empty():sounds.append("hit")
	if event.get("weapon_break",false):sounds.append("guard")
	return sounds

func play_combat_contact(unit: Dictionary,event: Dictionary,source=Vector3.INF):
	for effect in combat_contact_sounds(unit,event):play_sfx(effect,source)

func campaign_score_profile(chapter: int) -> Dictionary:
	var theme_id=str(game.content.chapters[chapter].get("score_theme",""))
	return score_director.profile_for(chapter,theme_id)

func select_score_theme():
	var profile=campaign_score_profile(game.chapter)
	if score_director.current_id==profile.id:return
	if music_transition and music_transition.is_valid():music_transition.kill()
	score_director.select_profile(profile);music=score_director.player

func music_mix(battle: bool):
	var target_mix=1.0 if battle else 0.0
	if score_director.use_browser_mix(target_mix,ScoreDirector.ARRANGEMENT_FADE_SECONDS):
		music_target=target_mix;return
	if music_transition and music_transition.is_valid() and music_transition.is_running() and music_target==target_mix:return
	if music_transition and music_transition.is_valid():music_transition.kill()
	music_target=target_mix
	if is_equal_approx(score_director.arrangement_blend,target_mix):return
	music_transition=create_tween().set_ignore_time_scale(true)
	music_transition.tween_method(score_director.apply_arrangement,score_director.arrangement_blend,target_mix,ScoreDirector.ARRANGEMENT_FADE_SECONDS)

func request_combat_skip():
	interface_audio.cue("back")
	skip_combat=true
	music_mix(false)

func _process(dt):
	clock+=dt
	if is_instance_valid(field_map):field_map.get_parent().visible=screen=="battle" and not busy and target==null
	if screen=="dialogue" and is_instance_valid(dialogue_label) and dialogue_stage.history==null:
		dialogue_reveal+=dt*float(preferences.values.text_speed)
		dialogue_label.visible_characters=-1 if preferences.values.text_speed==0 else int(dialogue_reveal)

func box(color: Color) -> StyleBoxFlat:
	var b=StyleBoxFlat.new()
	b.bg_color=color
	b.content_margin_left=18;b.content_margin_right=18;b.content_margin_top=12;b.content_margin_bottom=12
	b.corner_radius_top_left=2;b.corner_radius_top_right=2;b.corner_radius_bottom_left=2;b.corner_radius_bottom_right=2
	b.border_width_left=2;b.border_width_right=2;b.border_width_top=2;b.border_width_bottom=2;b.border_color=Color("ad9971")
	b.shadow_color=Color(0.15,0.12,0.08,0.22);b.shadow_size=4
	return b

func tactical_field_ambience() -> String:
	var level=game.info()
	if level.get("presentation","")=="valley_table":return "valley-table"
	return FieldAudio.location_track(level,game.Snow.active(game),game.Rain.active(game))

func reset_ui():
	clear_forecast_fighters()
	field_audio.select(tactical_field_ambience() if screen in ["battle","reading_orders","triage","field_assists","withdrawal","smite","reposition","emergency_evacuation","battalion_order","rally_order","rally_song","siege_bell","surrender","barrier","reserve_reports","field_pack","field_armory","staff_arts","tile_units","phase_losses","battle_route"] else "")
	objective_label=null
	battle_header=null
	portraits.expression_textures.clear()
	dialogue_preview_cast.clear()
	dialogue_label=null
	dialogue_stage=null
	dialogue_portrait=null
	terrain_card=null
	forecast_panel=null
	battle_menu=null
	battle_hint=null
	battle_orders_focused=false
	field_map=null
	if is_instance_valid(ui):
		canvas.remove_child(ui)
		ui.queue_free()
	ui=Control.new()
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter=Control.MOUSE_FILTER_IGNORE
	canvas.add_child(ui)
	ui.theme=InterfaceSkin.build()

func label_in(parent,text_value,size=18,color=Color("443e36")) -> Label:
	var l=Label.new();l.text=text_value;l.add_theme_font_size_override("font_size",size);l.add_theme_color_override("font_color",color)
	if size>=30:l.add_theme_font_override("font",InterfaceSkin.display())
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(l)
	return l

func campaign_heading(parent: Control,text_value: String,size: int) -> Label:
	var heading=label_in(parent,text_value,size,GOLD)
	heading.autowrap_mode=TextServer.AUTOWRAP_OFF
	heading.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	heading.mouse_filter=Control.MOUSE_FILTER_PASS;heading.tooltip_text=text_value
	return heading

func button_in(parent,text_value,action,disabled=false) -> Button:
	var b=Button.new();b.text=text_value;b.custom_minimum_size.y=42;b.disabled=disabled
	interface_audio.watch(b,interface_audio.button_tone(text_value))
	b.pressed.connect(action);parent.add_child(b);return b

func weapon_label(parent,kind: String,text_value: String,font_size=18,item_id: String="") -> Label:
	var row=HBoxContainer.new();row.add_theme_constant_override("separation",7);parent.add_child(row)
	var icon=TextureRect.new();icon.name="WeaponIcon";icon.texture=WeaponIcons.get_item_icon(item_id,kind);icon.custom_minimum_size=Vector2(28,28)
	icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;row.add_child(icon)
	var label=label_in(row,text_value,font_size,GOLD);label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS;label.autowrap_mode=TextServer.AUTOWRAP_OFF;label.tooltip_text=text_value
	return label

func show_notice(message: String,hold=2.2) -> PanelContainer:
	var tactical=screen=="battle" and is_instance_valid(side) and is_instance_valid(terrain_card)
	var panel=TacticalNotice.new() if tactical else PanelContainer.new()
	panel.name="Notice";panel.mouse_filter=Control.MOUSE_FILTER_IGNORE;ui.add_child(panel)
	var text_label=label_in(panel,message,18)
	text_label.mouse_filter=Control.MOUSE_FILTER_IGNORE;text_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	if tactical:panel.configure(text_label,terrain_card,side.get_parent())
	else:
		panel.anchor_left=.5;panel.anchor_right=.5;panel.offset_left=-300;panel.offset_right=300;panel.offset_top=110
	var fade=panel.create_tween();fade.tween_interval(hold);fade.tween_property(panel,"modulate:a",0.0,.3);fade.tween_callback(panel.queue_free)

	return panel

func show_scouting_feedback(previous: Dictionary,message=""):
	if screen!="battle" or not game.Fog.active(game):return
	var found=game.Fog.discoveries(game,previous)
	game.Fog.mark_discoveries(markers,found,map_height)
	var labels=PackedStringArray()
	var foes=found.enemies.size()
	var sites=found.sites.size()
	var hold=1.6 if message.is_empty() else 2.2
	if foes>0:labels.append("1 enemy" if foes==1 else "%d enemies"%foes)
	if sites>0:labels.append("1 site" if sites==1 else "%d sites"%sites)
	if not labels.is_empty():
		message=(message+" "+" and ".join(labels)+" came into view.").strip_edges()
	if not message.is_empty():show_notice(message,hold).name="ScoutingReport"

func save_with_feedback(stage_name: String):
	if stage_name=="battle":cancel_selection()
	show_notice("Campaign saved on this device." if persist_campaign(stage_name,false) else "The save could not be written. Your current game is still open.")

func panel_at(parent,left,top,right,bottom) -> VBoxContainer:
	var panel=PanelContainer.new();parent.add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.offset_left=left;panel.offset_top=top;panel.offset_right=right;panel.offset_bottom=bottom
	var v=VBoxContainer.new();v.add_theme_constant_override("separation",10);panel.add_child(v);return v

func menu_panel(max_width=1200.0,left_aligned=false,max_height=INF,right_aligned=false) -> VBoxContainer:
	var frame=PanelContainer.new();ui.add_child(frame)
	var column=VBoxContainer.new();column.add_theme_constant_override("separation",10);frame.add_child(column)
	var host=ui
	var arrange=func():
		if not is_instance_valid(frame) or frame.is_queued_for_deletion():return
		var width=minf(max_width,host.size.x-56)
		var height=minf(max_height,host.size.y-56)
		var left=host.size.x-width-28 if right_aligned else 28 if left_aligned else (host.size.x-width)*.5
		frame.position=Vector2(left,(host.size.y-height)*.5)
		frame.size=Vector2(width,height)
	host.resized.connect(arrange);frame.minimum_size_changed.connect(arrange)
	arrange.call();MenuLayout.configure(host)
	return column

func scrolling_column(parent,min_width=0.0) -> VBoxContainer:
	var scroll=ScrollContainer.new();scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_horizontal=Control.SIZE_EXPAND_FILL;scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size.x=min_width;parent.add_child(scroll)
	var column=VBoxContainer.new();column.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation",10);scroll.add_child(column)
	return column

func clear_world():
	clear_forecast_fighters()
	for n in [world,markers,pieces,stage,forecast_stage]:
		if is_instance_valid(n):remove_child(n);n.queue_free()
	world=Node3D.new();add_child(world)
	markers=Node3D.new();add_child(markers)
	pieces=Node3D.new();add_child(pieces)
	stage=Node3D.new();add_child(stage);stage.hide()
	forecast_stage=Node3D.new();forecast_stage.name="ForecastFighters"
	forecast_stage.hide();forecast_stage.process_mode=Node.PROCESS_MODE_DISABLED
	add_child(forecast_stage)
	sprites.clear();unit_nodes.clear();map_facings.clear()

func mat(color: Color) -> StandardMaterial3D:
	var m=StandardMaterial3D.new();m.albedo_color=color;m.roughness=0.95
	if color.a<1:m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	return m

func cube(parent,position,scale_value,color) -> MeshInstance3D:
	var n=MeshInstance3D.new();n.mesh=BoxMesh.new();n.position=position;n.scale=scale_value;n.material_override=mat(color);parent.add_child(n);return n

func sphere(parent,position,radius,color) -> MeshInstance3D:
	var n=MeshInstance3D.new();var mesh=SphereMesh.new();mesh.radius=radius;mesh.height=radius*2;mesh.radial_segments=8;mesh.rings=4;n.mesh=mesh;n.position=position;n.material_override=mat(color);parent.add_child(n);return n

func map_camera(fit_forecast=true) -> Dictionary:
	var dimensions=game.board_size()
	var reveal_preview=screen=="editor_reveal_preview"
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=maxf(16,dimensions.x+2)
	var center=Vector3((dimensions.x-1)*.5,0,(dimensions.y-1)*.5)
	# Retain the angle while moving the near plane clear of deeper boards.
	var distance=maxf(1.0,Vector2(dimensions).length()/38.0)
	camera.position=center+Vector3(2.5,22,11.5)*distance
	camera.look_at(center)
	camera.h_offset=0.0 if reveal_preview else 2.0;camera.v_offset=0.0
	TacticalCamera.fit_home(camera,dimensions,not reveal_preview)
	if fit_forecast:fit_home_forecast()
	map_navigation.configure(camera,dimensions)
	map_home_extent=get_viewport().get_visible_rect().size
	return map_navigation.home_view

func refit_home_after_resize():
	var viewport_size=get_viewport().get_visible_rect().size
	if map_home_extent==Vector2.ZERO or viewport_size==map_home_extent:return
	if map_navigation.at_home():map_camera()
	elif map_navigation.at_company():
		map_camera(false)
		focus_map_company(0.0)

func fit_home_forecast():
	if not TacticalCamera.needs_map_clearance(camera.get_viewport().get_visible_rect().size):return
	var layout=forecast_map_layout()
	if layout.is_empty():return
	TacticalCamera.fit_projection(camera,layout.frame,func():return map_navigation.combat_bounds(layout.subjects))

func forecast_map_layout(padding=0.0) -> Dictionary:
	if not is_instance_valid(forecast_panel) or selected==null or target==null:return {}
	var first=unit_nodes.get(selected.id);var second=unit_nodes.get(target.id)
	if not is_instance_valid(first) or not is_instance_valid(second) or not first.visible or not second.visible:return {}
	var terrain_bottom=terrain_card.get_rect().end.y if is_instance_valid(terrain_card) else 218.0
	var opening=forecast_panel.map_opening(terrain_bottom).grow(-padding)
	if opening.size.x<40 or opening.size.y<32:return {}
	return {"frame":opening,"subjects":[first,second]}

func focus_map_unit():
	if busy or screen!="battle" or game.phase!="player":return
	var unit=selected
	var company=game.living("player")
	if unit==null and not company.is_empty():unit=company[0]
	if unit==null:return
	var actor=unit_nodes.get(unit.id)
	if not is_instance_valid(actor) or not actor.visible:return
	var subjects=[actor]
	var frame=map_navigation.safe_rect().grow(-22)
	var layout=forecast_map_layout(8.0)
	if not layout.is_empty():subjects=layout.subjects;frame=layout.frame
	map_navigation.focus_subjects(subjects,frame)

func focus_map_company(duration=.22):
	var subjects=[]
	for unit in game.standing_company():
		var actor=unit_nodes.get(unit.id)
		if is_instance_valid(actor) and actor.visible:subjects.append(actor)
	if subjects.is_empty():return
	var frame=map_navigation.safe_rect().grow(-22)
	if is_instance_valid(terrain_card) and frame.intersects(terrain_card.get_rect()):
		var clearance=minf(frame.size.y*.45,terrain_card.get_rect().end.y+20-frame.position.y)
		frame.position.y+=clearance;frame.size.y-=clearance
	if TacticalCamera.needs_map_clearance(camera.get_viewport().get_visible_rect().size):
		var layout=forecast_map_layout(8.0)
		if not layout.is_empty():subjects=layout.subjects;frame=layout.frame
	map_navigation.focus_subjects(subjects,frame,0.0,duration,true)
	if duration>0:
		map_navigation.motion.finished.connect(refit_home_after_resize,CONNECT_ONE_SHOT)

func frame_opening_map():
	var choice: String=preferences.values.opening_map
	var dimensions=game.board_size()
	var large_battle=dimensions.x*dimensions.y>=600 and game.info().get("presentation","")!="valley_table"
	if choice=="company" or (choice=="auto" and large_battle):focus_map_company(0.0)

func add_field_map():
	var panel=PanelContainer.new();panel.name="FieldMap";ui.add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	panel.offset_left=22;panel.offset_right=236;panel.offset_top=-234;panel.offset_bottom=-76
	panel.add_theme_stylebox_override("panel",InterfaceSkin.sheet(true,10,10))
	panel.visible=not busy and target==null
	field_map=BattleMapInset.new();field_map.arrange(map_navigation);panel.add_child(field_map)
	field_map.focus_entered.connect(update_battle_hint)
	field_map.focus_exited.connect(update_battle_hint)
	field_map.tile_pressed.connect(func(tile: Vector2i):
		if screen!="battle" or busy or target!=null:return
		map_navigation.center_ground_point(map_position(tile))
		if field_map.ink_paths.has(tile) or field_map.sites.get(tile) in ["dry_well","ink_press"]:preview_route(tile)
		elif (game.scouted_ground.has(tile) or field_map.reports.has(tile) or tile in game.Fog.relay_points(game)
			or tile in field_map.reserve_approaches or field_map.raid_exits.has(tile) or tile==field_map.withdrawal.get("exit")):
			terrain_card.inspect(game,tile,selected))
	field_map.refresh(game)

func toggle_field_map():
	if busy or screen!="battle":return
	field_map_enabled=not field_map_enabled
	if field_map_enabled:add_field_map()
	elif is_instance_valid(field_map):
		var panel=field_map.get_parent()
		ui.remove_child(panel);panel.queue_free();field_map=null

func resize_map_home():
	if screen=="battle" and not busy:refit_home_after_resize()
	elif screen=="editor_reveal_preview" and not busy:map_camera()

func resize_forecast_map():
	var extent=get_viewport().get_visible_rect().size
	if extent!=map_home_extent:resize_map_home()
	elif screen=="battle" and not busy and TacticalCamera.needs_map_clearance(extent) and map_navigation.at_company():
		focus_map_company(0.0)

func frame_compact_forecast():
	if not TacticalCamera.needs_map_clearance(get_viewport().get_visible_rect().size):return
	if map_navigation.at_home():map_camera()
	elif map_navigation.at_company():focus_map_company(0.0)

func make_map(change_score=true,presentation_sight=null):
	drop_mode=false
	scout_targets.clear();folding_runner=false
	atlas_grid_enabled=false;atlas_units_enabled=false;atlas_reach_enabled=false
	if change_score:select_score_theme()
	cursor_visible=false
	clear_world()
	map_camera()
	var level=game.info()
	var theme="valley_table" if level.get("presentation","")=="valley_table" else level.get("environment","village")
	var rain=game.Rain.active(game)
	battle_lighting(theme,false,level.get("field_setting",""),null,scenery.has_harbor_mist(game),rain)
	world.set_meta("high_ground",game.trials.flags.high_ground);world.set_meta("engineering",game.trials.flags.engineering);world.set_meta("siege_bells",game.trials.flags.siege_bells);world.set_meta("barriers",game.trials.flags.barriers);world.set_meta("treasure",game.trials.flags.treasure);world.set_meta("night_fog",game.Fog.active(game));world.set_meta("evacuation",game.Evac.active(game))
	world.set_meta("scheduled_rain",rain)
	world.set_meta("scheduled_snow",game.Snow.active(game))
	world.set_meta("nightfall",game.Fog.nightfall(game))
	world.set_meta("ink_blotting",game.trials.flags.ink_blotting)
	scenery.landscape(world,game,true)
	game.Treasure.fixtures(scenery,world,game,map_height)
	game.SupplyPosts.fixtures(scenery,world,game,map_height)
	world.set_meta("supply_raids",game.trials.flags.supply_raids)
	game.Bells.fixtures(scenery,world,game)
	game.Armory.fixtures(scenery,world,game)
	WindbreakFixture.build(scenery,world,game,map_height)
	refresh_pieces(presentation_sight)

func refresh_pieces(presentation_sight=null,suppressed_art=""):
	if world.has_node("BinderClasp"):scenery.Storybook.set_clasp_open(world,game.result()=="victory")
	var limited=game.Fog.active(game)
	var seen=presentation_sight if presentation_sight!=null else game.Fog.sight(game) if limited else {}
	var windbreak=world.get_node_or_null("WindbreakFixture")
	if windbreak!=null:windbreak.refresh_sight(game,seen)
	scenery.WindscarCanvas.refresh_sight(world,limited,seen)
	var previous=unit_nodes.duplicate()
	for n in pieces.get_children():pieces.remove_child(n);n.queue_free()
	sprites.clear();unit_nodes.clear()
	var visible_units=[]
	var passenger_names={}
	var paired_leads={}
	var tile_counts={}
	for unit in game.units:
		var carrier=unit.get("carried_by","")
		if not carrier.is_empty():
			if unit.get("paired",false):paired_leads[carrier]=true
			if not passenger_names.has(carrier):passenger_names[carrier]=unit.name
			continue
		if unit.hp<=0 and not game.DeathDoor.downed(unit):continue
		visible_units.append(unit)
		var tile=game.pos(unit)
		tile_counts[tile]=tile_counts.get(tile,0)+1
	var first_occupants=game.occupied_tiles()
	var tabletop=game.info().get("presentation","")=="valley_table"
	var ridge_night=game.info().get("field_setting","")=="night_beacon"
	if tabletop:
		ValleyBattle.update_standard_claims(world,game.mission_tiles(),first_occupants,scenery,game.local_companies())
		if is_instance_valid(terrain_card) and screen=="battle":terrain_card.inspect(game,terrain_card.tile,selected)
	else:
		FieldStandard.refresh(world,game,scenery,map_position,seen if limited else null)
	for u in visible_units:
		var tile=game.pos(u)
		var visual=MapUnit.new();visual.name=str(u.id).validate_node_name();visual.position=map_position(tile)
		var count=tile_counts[tile] if first_occupants[tile].id==u.id else 0
		pieces.add_child(visual);visual.configure(map_catalog,u,map_facings.get(u.id,"south"),passenger_names.get(u.id,""),count,tabletop,paired_leads.has(u.id),ridge_night)
		var packed=game.GearDrops.item_for(game,u)
		if not packed.is_empty():visual.show_packed_gear(preload("res://scripts/weapon_icons.gd").get_item_icon(packed.id,packed.kind))
		if limited and u.team=="player" and u.hp>0 and u.get("lantern_raised",false):visual.show_hand_lamp(scenery)
		if u.has("press_role"):
			preload("res://scripts/press_model.gd").build(scenery,visual,u.press_role,game.Press.FACINGS[game.info().press_facing])
			if game.Press.part(u):visual.sprite.hide()
		if game.trials.flags.battalions and u.has("battalion"):
			var pennant=preload("res://scripts/company_pennant.gd").new()
			pennant.name="CompanyPennant";visual.add_child(pennant)
			pennant.configure(u.battalion,u.get("gambit_spent",false))
		var silenced=game.Conditions.has(game,u,"silenced")
		var frozen=game.Conditions.has(game,u,"frozen")
		var ink_bound=u.get(game.InkSeals.BOUND,false)
		var asleep=game.Conditions.has(game,u,"asleep")
		var disoriented=game.Conditions.has(game,u,"disoriented")
		var withered=u.has("unwithered_hp")
		var venom=game.Conditions.venom_turns(game,u)
		var exposed=game.Conditions.exposure(game,u)>0
		var disarmed=game.Conditions.disarmed(game,u)
		var overextended=game.Conditions.recovery_penalty(game,u)>0
		var pinned=u.get("pinned",false)
		var weapon_condition=exposed or disarmed or overextended or pinned
		if u.team=="enemy" and game.trials.flags.treasure and game.trials.flags.chest_raids:
			var chest=game.Raids.carried_chest(game,u)
			if not chest.is_empty():visual.show_raid_chest(chest.chest.name)
		if silenced or frozen or ink_bound or asleep or disoriented or withered or venom>0 or weapon_condition:
			var marks=PackedStringArray()
			if silenced:marks.append("SEAL")
			if frozen:marks.append("ICE")
			if ink_bound:marks.append("INK")
			if asleep:marks.append("SLEEP")
			if disoriented:marks.append("DISCORD")
			if withered:marks.append("WITHER")
			if venom>0:marks.append("VENOM %d"%venom)
			if exposed:marks.append("EXPOSED")
			if overextended:marks.append("OVEREXTENDED")
			if disarmed:marks.append("DISARMED")
			if pinned:marks.append("PINNED")
			var tint_art=game.Conditions.WITHER if withered else "Discord" if disoriented else "Sleep" if asleep else "Silence" if silenced else "Freeze"
			var tint=Color("eba4ec") if venom>0 or ink_bound else Color("f6b877") if weapon_condition else CombatHeal.invocation_tint(tint_art).lightened(.24)
			visual.show_conditions(" / ".join(marks),tint,InterfaceSkin.display())
			if asleep:visual.show_sleep_marker()
		var old_visual=previous.get(u.id)
		if is_instance_valid(old_visual):visual.retain_idle_phase(old_visual)
		visual.visible=not pending_ally_entries.has(u.id) and (not limited or u.team!="enemy" or seen.has(tile))
		visual.selected=selected!=null and selected.id==u.id
		unit_nodes[u.id]=visual;sprites.append(visual.sprite)

	for site in game.Civilians.outside_shelter(game):
		var point=game.Civilians.position(game,site)
		if limited and not seen.has(point):continue
		var civilian=preload("res://scripts/civilian_marker.gd").new()
		civilian.build(site,game.info().get("field_setting",""),first_occupants.has(point),game.Civilians.is_held(game,site))
		pieces.add_child(civilian);civilian.position=map_position(point)
	if game.trials.flags.civilians:
		for site in game.Civilians.holding_sites(game.info()):
			if game.Civilians.is_held(game,site) or game.Civilians.freed(game.chapter,site.id) not in game.story_seen:continue
			var point=game.Civilians.point(site.escort.holding.position)
			if limited and not seen.has(point):continue
			var pen=preload("res://scripts/civilian_marker.gd").new()
			pen.name="OpenedPen_"+site.id;pieces.add_child(pen);pen.position=map_position(point)
			pen.build_pen(true)
	if suppressed_art!=game.StaffArts.MIRROR_ART and game.field_decoy!=game.Decoy.EMPTY and (not limited or seen.has(game.field_decoy)):
		game.Decoy.figure(pieces,map_position(game.field_decoy),map_catalog)
	if suppressed_art!=game.StaffArts.BRIAR_ART and game.field_briar!=game.Briar.EMPTY and (not limited or seen.has(game.field_briar)):
		game.Briar.plant(scenery,pieces,map_position(game.field_briar))

func show_title():
	if not campaign_preview.is_empty():close_campaign_preview();return
	company_roster_view=CompanyRosterView.ALL
	company_roster_search=""
	screen="title";game.start_battle();make_map();reset_ui()
	title_backdrop()
	var plate=PanelContainer.new();plate.name="TitleMenuPlate";ui.add_child(plate)
	plate.add_theme_stylebox_override("panel",InterfaceSkin.sheet(true,26,22))
	var v=scrolling_column(plate);v.add_theme_constant_override("separation",9)
	var mark=label_in(v,"A TACTICAL CHRONICLE"+(" / DEBUG" if debug_session.active else ""),15,InterfaceSkin.GOLD)
	mark.add_theme_font_override("font",InterfaceSkin.display())
	var title=label_in(v,"POEM",88,InterfaceSkin.LIGHT);title.name="TitleWordmark"
	var motto=label_in(v,"A broken banner. A borrowed sun.\nA company caught between them.",25,Color("eee1bd"))
	motto.add_theme_font_override("font",InterfaceSkin.reading_font())
	v.add_child(InterfaceSkin.Divider.new())
	var begin=InterfaceSkin.primary(button_in(v,"Begin the chronicle",show_campaign_rules if debug_session.active else show_release_campaign_rules))
	begin.custom_minimum_size.y=48
	InterfaceSkin.title_action(button_in(v,"Continue saved campaign",load_campaign,game.read_saved_data(campaign_save_path()).is_empty()))
	if not debug_session.active and not save_path.is_empty():
		var chronicles=title_chronicles()
		for name in chronicles:
			var compiled=chronicles[name]
			if not Rules.new(compiled.content).read_saved_data(title_campaign_path(compiled)).is_empty():
				InterfaceSkin.title_action(button_in(v,"Continue "+name,start_campaign_preview.bind(compiled,0,true,"title")))
	InterfaceSkin.title_action(button_in(v,"Transfer a local save",func():show_save_transfer("title")))
	if not debug_session.active:
		InterfaceSkin.title_action(button_in(v,"Enter the Binder’s Folio",show_release_campaign_rules.bind("The Binder’s Folio"))).name="OpenBindersFolio"
	var extras=HBoxContainer.new();extras.add_theme_constant_override("separation",8);v.add_child(extras)
	InterfaceSkin.title_action(button_in(extras,"Options",func():show_options("title"))).size_flags_horizontal=Control.SIZE_EXPAND_FILL
	InterfaceSkin.title_action(button_in(extras,"Credits",show_credits)).size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var workshop_row=HBoxContainer.new();workshop_row.add_theme_constant_override("separation",8);v.add_child(workshop_row)
	InterfaceSkin.title_action(button_in(workshop_row,"Character & map workshop",show_visual_workshop)).size_flags_horizontal=Control.SIZE_EXPAND_FILL
	InterfaceSkin.title_action(button_in(workshop_row,"Campaign editor",func():show_campaign_editor("title"))).name="OpenCampaignEditor"
	var host=ui
	var arrange=func():
		if plate.is_queued_for_deletion():return
		var natural_height=v.get_combined_minimum_size().y+plate.get_theme_stylebox("panel").get_minimum_size().y
		plate.size=Vector2(minf(502,host.size.x-56),minf(natural_height,host.size.y-28))
		plate.position=Vector2(clampf(host.size.x*.045,26,62),maxf(14.0,(host.size.y-plate.size.y)*.5))
	host.resized.connect(arrange);v.minimum_size_changed.connect(arrange)
	arrange.call();MenuLayout.configure(host)

func show_release_campaign_rules(chronicle_name="The Roads Between"):
	screen="campaign_rules";reset_ui();title_backdrop()
	var edition=title_chronicles()[chronicle_name]
	var frame=menu_panel(640,false,650.0);var panel=scrolling_column(frame)
	label_in(panel,"NEW CHRONICLE",17,GOLD)
	label_in(panel,chronicle_name,38).name="ReleaseChronicleTitle"
	label_in(panel,"%d chapters"%edition.content.chapters.size(),18,GOLD)
	label_in(panel,"Difficulty",22,GOLD)
	var difficulty=OptionButton.new();difficulty.name="ReleaseDifficulty";difficulty.custom_minimum_size.y=42
	difficulty.add_item("Standard");difficulty.add_item("Hard");panel.add_child(difficulty)
	var challenge=label_in(panel,"Campaign enemy formations.",18)
	difficulty.item_selected.connect(func(index):
		challenge.text="Additional enemies and timed reserves." if index==1 else "Campaign enemy formations.")
	var permanent=CheckButton.new();permanent.name="Permadeath";permanent.text="Permadeath";panel.add_child(permanent)
	var consequence=label_in(panel,"Fallen allies can be rescued or healed. If their countdown expires, they withdraw until the next chapter. Two Phase Recalls are available per battle.",19)
	permanent.toggled.connect(func(enabled):
		consequence.text="Fallen allies who cannot be rescued or healed in time stay lost. Every action is saved. Lyra’s defeat returns you to the section rally point." if enabled else "Fallen allies can be rescued or healed. If their countdown expires, they withdraw until the next chapter. Two Phase Recalls are available per battle.")
	label_in(panel,"Lyra must deploy. If her countdown expires, the company loses the attempt.",17,GOLD)
	InterfaceSkin.primary(button_in(frame,"Begin the chronicle",func():
		var featured=edition.settings if chronicle_name=="The Binder’s Folio" else {}
		edition.settings=CampaignSettings.release_preset(permanent.button_pressed,difficulty.selected==1,featured)
		edition.release_rules=true
		start_campaign_preview(edition,0,false,"title")))
	button_in(frame,"Return to title",show_title)

func show_campaign_rules(initial_chronicle=""):
	screen="campaign_rules";reset_ui();title_backdrop()
	var draft=CampaignSettings.snapshot(game)
	var frame=menu_panel(720);var panel=scrolling_column(frame)
	panel.get_parent().name="CampaignRulesScroll"
	label_in(panel,"A NEW CHRONICLE",17,GOLD)
	label_in(panel,"Campaign options",38)
	var chronicle=OptionButton.new();chronicle.name="ChronicleChoice"
	chronicle.add_item("Poem · 12 chapters")
	var chronicles=title_chronicles()
	var editions=[{}]+chronicles.values()
	for name in chronicles:
		var length=chronicles[name].content.chapters.size()
		chronicle.add_item("%s · %d %s"%[name,length,"chapter" if length==1 else "chapters"])
	var requested_index=chronicles.keys().find(initial_chronicle)
	chronicle.select(0 if debug_session.active else maxi(1,requested_index+1))
	chronicle.custom_minimum_size.y=42;chronicle.visible=not debug_session.active
	label_in(panel,"Chronicle",17,GOLD).visible=chronicle.visible
	panel.add_child(chronicle)
	var chronicle_note=label_in(panel,"",18)
	chronicle_note.name="ChronicleBriefing"
	var field_rules=VBoxContainer.new();field_rules.name="ChronicleFieldRules";panel.add_child(field_rules)
	field_rules.add_theme_constant_override("separation",8)
	label_in(field_rules,"Battlefield rules",22,GOLD)
	var permanent=CheckButton.new();permanent.name="Permadeath";permanent.text="Permadeath";permanent.button_pressed=draft.permadeath;panel.add_child(permanent)
	permanent.toggled.connect(func(value):draft.permadeath=value)
	label_in(panel,"On: fallen allies stay lost after victory, and Lyra’s loss ends the attempt. Off: fallen allies recover for the next chapter. Additional experiments below can change these consequences.",20)
	label_in(panel,"These choices apply when you begin. You can change them later in Options. Turning permadeath off keeps earlier losses; Debug mode has a revival control.",18)
	label_in(panel,"Campaign experiments",24,GOLD)
	var experiments=VBoxContainer.new();panel.add_child(experiments)
	experiments.add_theme_constant_override("separation",8)
	var switches={}
	var baseline=draft.duplicate()
	var overrides={}
	for setting in CampaignSettings.SWITCHES:
		var row=VBoxContainer.new();experiments.add_child(row)
		var toggle=CheckButton.new();toggle.name=setting.key;toggle.text=setting.name;toggle.button_pressed=draft[setting.key];row.add_child(toggle)
		toggle.toggled.connect(func(value):
			draft[setting.key]=value
			overrides.get_or_add(chronicle.selected,{})[setting.key]=value)
		var description=label_in(row,setting.text,16)
		switches[setting.key]={"row":row,"toggle":toggle,"description":description}
	var apply_edition=func(index):
		var edition: Dictionary=editions[index]
		var defaults: Dictionary=edition.get("settings",{})
		var choices: Dictionary=overrides.get(index,{})
		var featured: Dictionary=edition.get("featured_rules",{})
		chronicle_note.text=edition.get("title_briefing","")
		chronicle_note.visible=not chronicle_note.text.is_empty()
		field_rules.visible=not featured.is_empty()
		for setting in CampaignSettings.SWITCHES:
			var key: String=setting.key
			var item: Dictionary=switches[key]
			var host=field_rules if featured.has(key) else experiments
			if item.row.get_parent()!=host:item.row.reparent(host,false)
			host.move_child(item.row,-1)
			var rule: Dictionary=featured.get(key,{})
			item.toggle.text=rule.get("name",setting.name)
			item.description.text=rule.get("text",setting.text)
			var enabled: bool=choices.get(key,defaults.get(key,false) or baseline[key])
			draft[key]=enabled
			item.toggle.set_pressed_no_signal(enabled)
	chronicle.item_selected.connect(apply_edition)
	apply_edition.call(chronicle.selected)
	InterfaceSkin.primary(button_in(frame,"Begin the chronicle",func():
		if chronicle.selected>0:
			var compiled=editions[chronicle.selected]
			compiled.settings=draft
			start_campaign_preview(compiled,0,false,"title");return
		game.new_campaign(draft.permadeath)
		assign_run_id()
		for setting in CampaignSettings.SWITCHES:CampaignSettings.set_enabled(game,setting.key,draft[setting.key])
		score_director.play();show_camp()))
	button_in(frame,"Return to title",show_title)

func assign_run_id():
	var identity=RandomNumberGenerator.new();identity.randomize()
	game.run_id="%08x%08x%08x"%[identity.randi(),identity.randi(),identity.randi()]

func show_credits():
	screen="credits";reset_ui()
	title_backdrop()
	var frame=menu_panel(900)
	var panel=scrolling_column(frame)
	label_in(panel,"POEM",42,GOLD)
	label_in(panel,"An original tactical chronicle",22)
	label_in(panel,"ORIGINAL SCORE",20,GOLD)
	var themes=score_director.profiles.map(func(profile):return profile.title)
	label_in(panel," · ".join(themes)+"\nPaired Calm and Ablaze arrangements.",18)
	label_in(panel,"Instrument recordings: VSCO 2 Community Edition\nVersilian Studios · Sam Gossner and Simon Dalzell\nSample cutting: Elan Hickler / Soundemote\nReleased under CC0 1.0 Universal.",19)
	label_in(panel,"ART & TYPE",20,GOLD)
	label_in(panel,"Original illustrations, sprites, and 3D artwork.\nPoem Standard · Original typeface for Poem\nCormorant Garamond · Cormorant Project Authors\nSIL Open Font License.",19)
	label_in(panel,"Additional character models and animations: Quaternius\nUniversal Base Characters · Modular Fantasy Outfits\nUniversal Animation Library · CC0 1.0 Universal.",19)
	label_in(panel,"Created with Godot Engine.",19)
	button_in(frame,"Return to title",show_title)

func title_backdrop():
	var backdrop=preload("res://scripts/title_backdrop.gd").new()
	backdrop.configure(ui,[world,pieces,markers])

func show_visual_workshop():
	screen="visual_workshop"
	ui.hide();world.hide();pieces.hide();markers.hide();stage.hide()
	var workshop=load("res://visual_lab.tscn").instantiate()
	canvas.add_child(workshop)
	workshop.closed.connect(func():
		canvas.remove_child(workshop);workshop.queue_free();camera.current=true;show_title())

func show_campaign_editor(return_to: String,view_state: Dictionary={}):
	campaign_editor_return=return_to
	if campaign_draft==null:
		campaign_draft=CampaignDraftModel.new()
		var drafts=campaign_draft_library.list_drafts()
		if not drafts.is_empty() and campaign_draft.decode(JSON.stringify(drafts[0].document,"",true,true)).is_empty():
			campaign_editor_key=drafts[0].key
			var editor_state=CampaignDraftLibrary.editor_state(drafts[0])
			campaign_playtest_setup=editor_state.setup
			campaign_rehearsal=editor_state.rehearsal
			campaign_editor_chapter=maxi(0,campaign_draft.index_for(editor_state.chapter))
	screen="campaign_editor";reset_ui();title_backdrop()
	var editor_theme=ui.theme.duplicate() as Theme
	var editor_sheet=box(Color("f5eedc"))
	for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]:editor_sheet.set_content_margin(side,8)
	editor_theme.set_stylebox("panel","TabContainer",editor_sheet)
	var tabs={"tab_selected":"e9dfc5","tab_unselected":"f1ead6","tab_hovered":"f8edce"}
	for tab in tabs:
		var tab_style=box(Color(tabs[tab]))
		tab_style.shadow_size=0
		tab_style.content_margin_top=5;tab_style.content_margin_bottom=5
		tab_style.content_margin_left=10;tab_style.content_margin_right=10
		editor_theme.set_stylebox(tab,"TabContainer",tab_style)
	editor_theme.set_color("font_selected_color","TabContainer",Color("312a21"))
	editor_theme.set_color("font_unselected_color","TabContainer",Color("443e36"))
	editor_theme.set_color("font_hovered_color","TabContainer",Color("312a21"))
	for control in ["LineEdit","TextEdit"]:
		editor_theme.set_stylebox("normal",control,box(Color("fbf6e8")))
		editor_theme.set_stylebox("read_only",control,box(Color("eae1ce")))
		editor_theme.set_color("font_color",control,Color("312a21"))
		editor_theme.set_color("font_placeholder_color",control,Color("756a57"))
		editor_theme.set_color("font_uneditable_color",control,Color("756a57"))
		editor_theme.set_color("caret_color",control,Color("312a21"))
	editor_theme.set_stylebox("panel","ItemList",editor_sheet)
	var map_result_states={"selected":"e9d9af","selected_focus":"e0c17e","hovered":"f2e6ca"}
	for state in map_result_states:
		var result_style=StyleBoxFlat.new()
		result_style.bg_color=Color(map_result_states[state])
		editor_theme.set_stylebox(state,"ItemList",result_style)
	for color_key in ["font_color","font_selected_color","font_hovered_color"]:
		editor_theme.set_color(color_key,"ItemList",Color("312a21"))
	editor_theme.set_constant("v_separation","ItemList",8)
	# The numeric fields are LineEdits inside SpinBoxes and inherit the field style.
	var panel=menu_panel(1180)
	campaign_editor=preload("res://scripts/campaign_editor.gd").new();panel.add_child(campaign_editor)
	campaign_editor.theme=editor_theme
	campaign_editor.active_tab=view_state.get("tab",0)
	campaign_editor.selected_person=view_state.get("person",0)
	campaign_editor.selected_enemy=view_state.get("enemy",0)
	campaign_editor.survey_chapter=view_state.get("survey","")
	campaign_editor.sight_preview_enabled=view_state.get("sight",false)
	campaign_editor.configure(campaign_draft,campaign_draft_library,campaign_editor_key,campaign_editor_chapter,campaign_playtest_setup,portraits,map_catalog,campaign_rehearsal)
	if view_state.has("cursor"):campaign_editor.grid.cursor=view_state.cursor
	campaign_editor.closed.connect(close_campaign_editor)
	campaign_editor.score_preview_requested.connect(open_editor_score_preview)
	campaign_editor.recruit_preview_requested.connect(open_editor_recruit_preview)
	campaign_editor.enemy_preview_requested.connect(open_editor_enemy_preview)
	campaign_editor.arena_preview_requested.connect(open_editor_arena_preview)
	campaign_editor.crossing_preview_requested.connect(open_editor_crossing_preview)
	campaign_editor.linked_playtest_requested.connect(open_editor_linked_playtest)
	campaign_editor.earlier_events_playtest_requested.connect(open_editor_earlier_events_playtest)
	campaign_editor.reveal_preview_requested.connect(open_editor_reveal_preview)
	campaign_editor.dialogue_preview_requested.connect(open_editor_dialogue_preview)
	campaign_editor.loss_playtest_requested.connect(open_editor_loss_playtest)
	campaign_editor.draft_selection_changed.connect(func(key,index):
		campaign_editor_key=key;campaign_editor_chapter=index)
	campaign_editor.playtest_requested.connect(func(index,resume,single_battle):
		start_campaign_preview(campaign_draft.compile(),index,resume,"chapter" if single_battle else "editor",campaign_playtest_setup))

func editor_preview_state(panel_name: String,control_name: String) -> Dictionary:
	var panel=campaign_editor.find_child(panel_name,true,false)
	return {
		"tab":campaign_editor.active_tab,
		"person":campaign_editor.selected_person,
		"enemy":campaign_editor.selected_enemy,
		"survey":campaign_editor.survey_chapter,
		"sight":campaign_editor.sight_preview_enabled,
		"cursor":campaign_editor.grid.cursor,
		"scroll":panel.scroll_vertical,
		"panel":panel_name,
		"control":control_name,
	}

func open_editor_recruit_preview(unit: Dictionary):
	if screen!="campaign_editor":return
	game.normalize_equipment(unit)
	var layout=campaign_editor.level()
	var context={"environment":layout.environment,"field_setting":layout.get("field_setting","standard"),"lighting":layout.get("lighting",{}),"nightfall":false}
	show_editor_model_preview(unit,context,"Company","EditorRecruitModel",game.item_for(unit))

func open_editor_enemy_preview(chapter_index: int,enemy_index: int):
	if screen!="campaign_editor":return
	var compiled=campaign_draft.compile(false)
	var preview_game=Rules.new(compiled.content)
	preview_game.chapter=chapter_index
	for flag in ["reedwings","indoor_dismount","field_talks","fog","fog_walls","nightfall"]:
		preview_game.trials.flags[flag]=compiled.settings.get(flag,false)
	var layout=preview_game.info()
	var placements=layout.enemies+layout.hard_enemies
	var index=maxi(enemy_index,1) if layout.enemies.is_empty() else enemy_index
	var unit=preview_game.build_enemy(placements[enemy_index],index)
	var guest=compiled.content.get("guest_speakers",{}).get(unit.get("portrait_guest",""),{})
	var identity=unit.get("parley_id","")
	unit.portrait_image=guest.get("portrait_image",compiled.content.get("recruit_portraits",{}).get(identity,""))
	unit.sprite_image=compiled.content.get("recruit_map_sprites",{}).get(identity,"") if not identity.is_empty() else guest.get("sprite_image","")
	var tile=preview_game.pos(unit)
	var origin=tile
	var board=Rect2i(Vector2i.ZERO,preview_game.board_size())
	for direction in [Vector2i.LEFT,Vector2i.DOWN,Vector2i.UP,Vector2i.RIGHT]:
		var approach=tile+direction
		if board.has_point(approach) and preview_game.terrain_profile(approach).move>0:
			origin=approach;break
	var context=scenery.combat_context(preview_game,{"x":origin.x,"y":origin.y},unit)
	context.nightfall=preview_game.Fog.nightfall(preview_game)
	show_editor_model_preview(unit,context,"Encounters","EditorEnemyModel",preview_game.item_for(unit))

func show_editor_model_preview(unit: Dictionary,context: Dictionary,panel: String,control: String,item: Dictionary):
	var view_state=editor_preview_state(panel,control)
	var return_to=campaign_editor_return
	context.item=item
	show_model_view(unit,func():restore_editor_after_preview(return_to,view_state),{},"",context)

func open_editor_arena_preview(chapter_index: int,tile: Vector2i,from_route: bool):
	if screen!="campaign_editor":return
	var view_state=editor_preview_state("Route","EditorPreviewRouteArena") if from_route else editor_preview_state("Battle","EditorPreviewArena")
	var compiled=campaign_draft.compile(false)
	var preview_game=Rules.new(compiled.content)
	preview_game.chapter=chapter_index
	preview_game.trials.flags.fog=compiled.settings.get("fog",false)
	var neighbor=tile+(Vector2i.LEFT if tile.x>0 else Vector2i.RIGHT)
	show_editor_arena_preview(preview_game,tile,neighbor,view_state)

func open_editor_crossing_preview(chapter_index: int,outcome_index: int):
	if screen!="campaign_editor":return
	var issue=campaign_draft.structural_problem(campaign_draft.data)
	if not issue.is_empty():show_notice(issue);return
	var outcomes=campaign_draft.data.chapters[chapter_index].get("outcomes",[])
	if outcome_index>=outcomes.size() or not outcomes[outcome_index].has("bridge"):return
	var beat=outcomes[outcome_index]
	var tiles=CampaignDraftModel.Outcomes.bridge_tiles(beat.bridge).map(Rules.Winch.point)
	if tiles not in campaign_draft.bridge_spans(chapter_index):
		show_notice("Choose a continuous bridge between two passable banks to preview this crossing.");return
	var middle=tiles.size()/2
	var tile: Vector2i=tiles[middle]
	var neighbor: Vector2i=tiles[middle-1] if middle>0 else tile+(Vector2i.LEFT if tile.x>0 else Vector2i.RIGHT)
	var compiled=campaign_draft.compile(false)
	var preview_game=Rules.new(compiled.content)
	preview_game.chapter=chapter_index
	preview_game.trials.flags.fog=compiled.settings.get("fog",false)
	var token=CampaignDraftModel.Outcomes.token(campaign_draft.index_for(beat.chapter),beat.event)
	var view_state=editor_preview_state("Story","EditorStoryLinks")
	show_editor_arena_preview(preview_game,tile,neighbor,view_state,{"token":token,"seen":beat.seen})

func show_editor_arena_preview(preview_game,tile: Vector2i,neighbor: Vector2i,view_state: Dictionary,condition: Dictionary={}):
	var return_to=campaign_editor_return
	screen="arena_preview";preview_return=func():restore_editor_after_preview(return_to,view_state)
	reset_ui()
	var caption=CombatCaption.new();caption.configure(ui)
	var coordinate=ValleyBattle.survey_mark(tile) if preview_game.info().presentation=="valley_table" else "%d, %d"%[tile.x,tile.y]
	var weather_kind="snow" if preview_game.info().has("snow") else "rain"
	var weather_schedule: Dictionary=preview_game.info().get(weather_kind,{})
	var weather_name=weather_kind.capitalize()
	var approach=[neighbor]
	var draw_arena=func(seen: bool):
		if not condition.is_empty():preview_game.story_seen=[condition.token] if seen else []
		var origin: Vector2i=approach[0]
		var arena=scenery.combat_context(preview_game,{"x":origin.x,"y":origin.y},{"x":tile.x,"y":tile.y},1.0,not condition.is_empty())
		var terrain=preview_game.terrain_profile(tile)
		prepare_stage_preview(arena)
		field_audio.select(FieldAudio.location_track(arena))
		var director=CombatCamera.new();director.name="ArenaPreviewCamera";stage.add_child(director)
		director.configure(camera)
		director.establish(Vector3(33.4,0,0),Vector3(36.6,0,0),false)
		var terrain_name: String=terrain.name
		if arena.field_setting==scenery.Storybook.SETTING:
			var symbol: String=preview_game.terrain(tile)
			if symbol=="~":terrain_name="Ink pool"
			elif symbol=="=":
				var crossing: Dictionary=arena.get("ink_crossing",{})
				terrain_name=crossing.get("name","")
				if terrain_name.is_empty():terrain_name="Ink road"
		var heading="%s · %s · %s"%[arena.environment.capitalize(),terrain_name,coordinate]
		if not condition.is_empty():heading+=" · Event completed" if seen else " · Event missed"
		if arena.get("scheduled_"+weather_kind,false):heading+=" · "+weather_name
		caption.show_line(heading,"finish")
	var controls=HBoxContainer.new();controls.add_theme_constant_override("separation",12)
	ui.add_child(controls)
	controls.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	controls.grow_horizontal=Control.GROW_DIRECTION_BEGIN
	controls.grow_vertical=Control.GROW_DIRECTION_BEGIN
	controls.position=ui.size-Vector2(22,22)
	if condition.is_empty() and preview_game.info().presentation!="valley_table":
		var direction=OptionButton.new();direction.name="EditorArenaApproach"
		direction.tooltip_text="Choose the side of the selected tile the attacker approaches from."
		var sides={"West":Vector2i.LEFT,"North":Vector2i.UP,"East":Vector2i.RIGHT,"South":Vector2i.DOWN}
		var board=Rect2i(Vector2i.ZERO,preview_game.board_size())
		for side in sides:
			var origin: Vector2i=tile+sides[side]
			if not board.has_point(origin):continue
			var index=direction.item_count
			direction.add_item("From "+side)
			direction.set_item_metadata(index,origin)
			if origin==neighbor:direction.select(index)
		controls.add_child(direction)
		interface_audio.watch(direction)
		direction.item_selected.connect(func(index: int):
			approach[0]=direction.get_item_metadata(index)
			draw_arena.call(false))
	if not condition.is_empty():
		var toggle=CheckButton.new();toggle.name="EditorCrossingEventCompleted"
		toggle.text="Event completed";toggle.button_pressed=condition.seen
		toggle.tooltip_text="Compare the two outcomes of this earlier event."
		controls.add_child(toggle);toggle.toggled.connect(draw_arena)
		button_in(controls,"Play this state",func():
			test_editor_outcome(preview_game.chapter,condition.token,toggle.button_pressed,view_state,"crossing")).name="EditorPlayCrossingState"
	elif not weather_schedule.is_empty() and preview_game.info().presentation!="valley_table":
		var weather=CheckButton.new();weather.name="EditorPreviewScheduled"+weather_name
		weather.text="Scheduled "+weather_kind
		weather.tooltip_text="Preview %s on turn %d."%[weather_kind,weather_schedule.first]
		controls.add_child(weather)
		weather.add_theme_stylebox_override("hover_pressed",ui.theme.get_stylebox("pressed","Button"))
		weather.add_theme_color_override("font_hover_pressed_color",InterfaceSkin.INK)
		interface_audio.watch(weather)
		weather.toggled.connect(func(enabled):
			preview_game.trials.flags["forecast_"+weather_kind]=enabled
			preview_game.turn=int(weather_schedule.first) if enabled else 1
			draw_arena.call(false))
	draw_arena.call(condition.get("seen",false))
	var back=button_in(controls,"Return to editor [Esc]",close_model_view)
	back.name="EditorArenaReturn"
	back.grab_focus()

func open_editor_linked_playtest(chapter_index: int,outcome_index: int,completed: bool):
	if screen!="campaign_editor":return
	var outcomes=campaign_draft.data.chapters[chapter_index].get("outcomes",[])
	if outcome_index<0 or outcome_index>=outcomes.size():return
	var beat=outcomes[outcome_index]
	var source=campaign_draft.index_for(beat.chapter)
	if source<0 or source>=chapter_index:return
	var token=CampaignDraftModel.Outcomes.token(source,beat.event)
	test_editor_outcome(chapter_index,token,completed,editor_preview_state("Story","EditorStoryLinks"),"outcome")

func test_editor_outcome(chapter_index: int,token: String,completed: bool,view_state: Dictionary,kind: String):
	var issue=campaign_draft.playtest_readiness(chapter_index)[1]
	if not issue.is_empty():show_notice(issue);return
	preview_return=Callable()
	start_campaign_preview(campaign_draft.compile(),chapter_index,false,"chapter",campaign_playtest_setup,
		{"token":token,"completed":completed,"editor_view":view_state,"kind":kind})

func open_editor_earlier_events_playtest(chapter_index: int,outcome_slots: Array,losses: Array,resume: bool):
	if screen!="campaign_editor":return
	var issue=campaign_draft.playtest_readiness(chapter_index)[1]
	if not issue.is_empty():show_notice(issue);return
	var outcomes=campaign_draft.data.chapters[chapter_index].get("outcomes",[])
	var completed={}
	for slot in outcome_slots:
		if slot<0 or slot>=outcomes.size():return
		var beat=outcomes[slot]
		var source=campaign_draft.index_for(beat.chapter)
		if source<0 or source>=chapter_index:return
		completed[CampaignDraftModel.Outcomes.token(source,beat.event)]=true
	var events=completed.keys();events.sort()
	var scenario={"kind":"earlier-events","events":events,"editor_view":editor_preview_state("Story","EditorStoryLinks")}
	if not losses.is_empty():
		var fallen=editor_playtest_losses(chapter_index,losses)
		if fallen.is_empty():return
		scenario.losses=fallen
	start_campaign_preview(campaign_draft.compile(),chapter_index,resume,"chapter",campaign_playtest_setup,scenario)

func open_editor_loss_playtest(chapter_index: int,losses: Array,resume: bool):
	if screen!="campaign_editor" or not campaign_draft.data.settings.permadeath:return
	var issue=campaign_draft.playtest_readiness(chapter_index)[1]
	if not issue.is_empty():show_notice(issue);return
	var fallen=editor_playtest_losses(chapter_index,losses)
	if fallen.is_empty():return
	start_campaign_preview(campaign_draft.compile(),chapter_index,resume,"chapter",campaign_playtest_setup,
		{"kind":"losses","losses":fallen,"editor_view":editor_preview_state("Rules","EditorPlayAfterLosses")})

func editor_playtest_losses(chapter_index: int,losses: Array) -> Array:
	if not campaign_draft.data.settings.permadeath:return []
	var roster=campaign_draft.recruits_before_chapter(chapter_index).map(func(recruit):return recruit.id)
	var fallen=roster.filter(func(id):return id in losses)
	return fallen if fallen.size()==losses.size() else []

func open_editor_reveal_preview():
	if screen!="campaign_editor" or campaign_editor.level().presentation!="valley_table":return
	var issue=campaign_draft.structural_problem(campaign_draft.data)
	if not issue.is_empty():show_notice(issue);return
	var view_state=editor_preview_state("Battle","EditorPreviewReveal")
	var return_to=campaign_editor_return
	var original_game=game
	var original_camera=map_navigation.capture_view()
	var original_home_extent=get_viewport().get_visible_rect().size if map_navigation.at_home() else Vector2.ZERO
	var original_map={
		"selected":selected,"dropping":drop_mode,"cursor_visible":cursor_visible,"cursor_tile":cursor_tile,
		"atlas_grid":atlas_grid_enabled,"atlas_units":atlas_units_enabled,"atlas_reach":atlas_reach_enabled
	}
	var compiled=campaign_draft.compile(false)
	game=Rules.new(compiled.content)
	var seed_value=int(campaign_playtest_setup.seed) if campaign_playtest_setup.fixed_seed else -1
	var pressure=int(campaign_playtest_setup.pressure) if compiled.settings.reset_pressure else 0
	CampaignDraftModel.prepare_playtest(game,compiled.settings,campaign_editor.selected,seed_value,pressure)
	game.start_battle()
	selected=null
	screen="editor_reveal_preview";reset_ui();make_map(false)
	preview_return=func():
		game=original_game
		screen="campaign_editor"
		selected=original_map.selected
		make_map(false)
		drop_mode=original_map.dropping;cursor_visible=original_map.cursor_visible;cursor_tile=original_map.cursor_tile
		atlas_grid_enabled=original_map.atlas_grid;atlas_units_enabled=original_map.atlas_units
		atlas_reach_enabled=original_map.atlas_reach
		camera.projection=original_camera.projection;camera.fov=original_camera.fov
		if original_home_extent==Vector2.ZERO or original_home_extent==get_viewport().get_visible_rect().size:
			map_navigation.apply_return(1.0,original_camera,original_camera)
		map_navigation.stop()
		restore_editor_after_preview(return_to,view_state)
	var actions=HBoxContainer.new();actions.add_theme_constant_override("separation",8);ui.add_child(actions)
	actions.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	actions.offset_left=-220;actions.offset_right=220;actions.offset_top=-70;actions.offset_bottom=-22
	var replay=button_in(actions,"Replay reveal",preview_editor_reveal);replay.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var back=button_in(actions,"Return to editor [Esc]",close_editor_reveal_preview)
	back.size_flags_horizontal=Control.SIZE_EXPAND_FILL;back.grab_focus()
	await preview_editor_reveal()

func preview_editor_reveal():
	if busy:return
	editor_reveal_close_pending=false
	busy=true
	await reveal_valley_battle()
	busy=false
	if editor_reveal_close_pending:close_editor_reveal_preview()

func close_editor_reveal_preview():
	if busy:return
	var back=preview_return;preview_return=Callable()
	back.call()

func open_editor_dialogue_preview(lines: Array,kind: String,opener: Button,losses: Array,revisit: int):
	if screen!="campaign_editor" or lines.is_empty():return
	var editor_ui=ui
	editor_ui.hide()
	ui=Control.new();ui.name="EditorDialoguePreview";ui.theme=editor_ui.theme
	canvas.add_child(ui)
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen="dialogue"
	for recruit in campaign_draft.data.recruits:
		dialogue_preview_cast[recruit.id]=recruit.merged({"portrait_image":recruit.get("portrait_image","")},true)
	for guest in campaign_draft.data.get("guest_speakers",[]):dialogue_preview_cast[guest.id]=guest
	var return_to_editor=func():
		canvas.remove_child(ui);ui.queue_free()
		ui=editor_ui;screen="campaign_editor"
		dialogue_preview_cast.clear()
		portraits.expression_textures.clear()
		dialogue_lines=[];dialogue_label=null;dialogue_name=null;dialogue_stage=null;dialogue_portrait=null
		ui.show();opener.grab_focus()
	var chapter: int=campaign_editor.selected
	var art_chapter=revisit if revisit>=0 else chapter
	var location=campaign_draft.data.chapters[art_chapter].level
	var painting=DialogueBackdrop.location_texture(location,art_chapter,"closing" if revisit>=0 else kind,campaign_draft.route_texture())
	begin_dialogue(StorySurvivors.with_visitor(lines,"the visiting ally"),return_to_editor,kind,chapter,losses,painting,true)
	dialogue_stage.next_button.grab_focus()

func restore_editor_after_preview(return_to: String,view_state: Dictionary):
	show_campaign_editor(return_to,view_state)
	var editor=weakref(campaign_editor)
	var tree=get_tree()
	await tree.process_frame
	await tree.process_frame
	var restored=editor.get_ref()
	if restored==null or restored!=campaign_editor or restored.is_queued_for_deletion():return
	var button=restored.find_child(view_state.control,true,false)
	button.grab_focus()
	restored.find_child(view_state.panel,true,false).scroll_vertical=view_state.scroll

func close_campaign_editor():
	if campaign_editor_return=="debug_tools":show_debug_tools(options_return)
	else:show_title()

func roads_between_campaign() -> Dictionary:
	if roads_between_template.is_empty():
		var draft=CampaignDraftModel.new()
		draft.load_roads_between_template()
		roads_between_template=draft.compile()
		var before_engine_anchors="a93041f5694e35c84cfa16a0082e393c6a9ced7eb7611d18c9da10fc6ece823e"
		var finale_index=draft.index_for("council_roads")
		var old_finale_fields=["opening_supply_raids"]
		roads_between_template.content.previous_chronicle=CampaignDraftModel.ROADS_BETWEEN_PRIOR_RELEASE
		roads_between_template.content.battle_revisions={
			"794ae2b1622076fd1f9ba45281c91f87b3ff30ae8713904e5637b42369154fc6":{
				"chapter":finale_index,"remove":old_finale_fields,
				"fields":JSON.parse_string(FileAccess.get_file_as_string("res://data/council_table_legacy.json"))}}
		var council_table_30x20={
			"chapter":finale_index,"remove":old_finale_fields,
			"fields":JSON.parse_string(FileAccess.get_file_as_string("res://data/council_table_30x20.json"))}
		for signature in ["c648b1d5fe6a947427bbb1a6c0b99db2296fe580bfc7b80d8c1f599bd7dad730","cbaf547bce852b25ac64c6c65c960acacc868c34f0afba7240720dbfd5a94634"]:
			roads_between_template.content.battle_revisions[signature]=council_table_30x20
		var before_infirmary_order={
			"chapter":finale_index,"fields":{},"remove":old_finale_fields}
		for signature in ["22ee987e535cadc3b04a3d3478464796eaa6fbb813ebf0a7ef6d8df358061e32","9729a744af67275db7570e6fe4d7d54b458a307832159f90d1e147c06c532532"]:
			roads_between_template.content.battle_revisions[signature]=before_infirmary_order
		var finale=roads_between_template.content.chapters[finale_index]
		var before_abbey_post="7bb48f48120f19bcfe356c9c35cf3cb93a3163939203ea8eb3ac748200652cf1"
		var finale_without_medicine=finale.site_scenes.filter(func(site):return site.id!="abbey_medicine")
		var finale_revision={"chapter":finale_index,"fields":{"site_scenes":finale_without_medicine},"remove":old_finale_fields}
		for signature in [before_abbey_post]+Rules.PRIOR_BATTLE_LAYOUTS[before_abbey_post]:
			roads_between_template.content.battle_revisions[signature]=finale_revision
		var bent_mile_legacy={
			"chapter":draft.index_for("bent_mile"),
			"fields":JSON.parse_string(FileAccess.get_file_as_string("res://data/bent_mile_legacy.json"))}
		for signature in ["9b850ad74e4b98af061ca2658ce1c39b65ec839e22f0c679938f8961c404deb8","1126e3ea098b04f2d1ca69466b00359a4ca2637d1de38c32dcf5a46ad3b50014","e7f175a53f3cf78e079aea094c6694e9fcdfeaabaa5b47f9f919be45981267b2"]:
			roads_between_template.content.battle_revisions[signature]=bent_mile_legacy
		var reed_legacy={"chapter":draft.index_for("chapter_02"),
			"fields":JSON.parse_string(FileAccess.get_file_as_string("res://data/reed_crossing_25x18.json")),"remove":["hard_brief"]}
		reed_legacy.fields.enemies[0].name=draft.data.chapters[reed_legacy.chapter].level.enemies[0].name
		for signature in ["1fdf50d7bd74c350d82dd3e1824c44f8c6387f03757cbbd60969d5ccb94b655c","4d9e862b31a31daf953eaf7f359518b32c8950893e57b5ef2d47df3430d0aa8e","44f601ccf01ca7f232473ad33aca52b8b0e53a7b0c419d5a42909b3889d04c91"]:
			roads_between_template.content.battle_revisions[signature]=reed_legacy
		var pale_index=draft.index_for("pale_weir")
		var pale_level=roads_between_template.content.chapters[pale_index]
		var old_pale_enemies=pale_level.enemies.filter(func(enemy):return enemy.get("parley",{}).get("recruit","")!="recruit_linnet")
		var before_infirmarian="7ad6ea0445b8f277e603222d8edaebf4e793d09003a89f877940b3d81ece418d"
		var pale_earlier_brief=pale_level.tactical_brief.trim_suffix(" With Battlefield conversations on, send Meret to speak with the infirmarian on the lower towpath.")
		var pale_earlier_formation={"enemies":old_pale_enemies,"enemy_count":old_pale_enemies.size()}
		roads_between_template.content.battle_revisions[before_infirmarian]={
			"chapter":pale_index,"fields":pale_earlier_formation.merged({"tactical_brief":pale_earlier_brief})}
		var before_lamp_alarm="10ea6383f94edf14d7b68e02cba601a663388c9da2e191211544eb7580f1817b"
		var old_pale_reserves=pale_level.hard_enemies.duplicate(true)
		for enemy in old_pale_reserves:
			if enemy.get("arrival_site","")!="middle_lock_lamp":continue
			enemy.erase("arrival_site")
			enemy.erase("arrival_on_schedule")
		var old_pale_brief=pale_earlier_brief.replace(
			"In fog, light the Middle lock lamp to scout the sluice mage. On Hard, the Ward sees that signal and calls the Stone road escort onto the field at the next enemy phase. Leave the shutter closed and the escort arrives on enemy phase three. The scales ledger opens the northern causeway and lights its lamp without calling the escort early.",
			"In fog, light the Middle lock lamp to scout the sluice mage before crossing. The scales ledger opens the northern causeway and lights its lamp.").replace(
			"Marta on her way to the gauge house. The pilots’ manifest earns her a shorter crossing.",
			"Marta on her way to the gauge house. The pilots’ manifest earns her a shorter crossing. On Hard, the Stone road escort arrives on enemy phase three.")
		var old_pale_sites=pale_level.site_scenes.duplicate(true)
		for site in old_pale_sites:
			if site.id!="middle_lock_lamp":continue
			site.lines=[
				{"speaker":"narrator","text":"The lock hand shades the lamp as {visitor} opens the riverward shutter. Across the channel, a man in a slate coat raises his book into the beam."},
				{"speaker":"lyra","text":"There’s the mage. Show the next company where the light ends before they step onto that bridge."}]
		roads_between_template.content.battle_revisions[before_lamp_alarm]={
			"chapter":pale_index,"fields":pale_earlier_formation.merged({"hard_enemies":old_pale_reserves,"site_scenes":old_pale_sites,"tactical_brief":old_pale_brief})}
		var still_flood=pale_level.flood.duplicate(true)
		still_flood.erase("current")
		var still_brief=old_pale_brief.replace(
			"With Flood surges on, the tailrace carries fighters one tile east after enemy phase four and every two phases after. Set the spillway brake to hold the crossing in place.",
			"With Flood surges on, set the spillway brake before the east tailrace floods on enemy phases four and six.")
		var before_current="fb0b6663285cfc14f3b23cdee2831a0f68cf10720e78cfabf60617ccc7170de7"
		for signature in [before_current]+Rules.PRIOR_BATTLE_LAYOUTS.get(before_current,[]):
			roads_between_template.content.battle_revisions[signature]={"chapter":pale_index,"fields":pale_earlier_formation.merged({
				"flood":still_flood,"hard_enemies":old_pale_reserves,"site_scenes":old_pale_sites,"tactical_brief":still_brief})}
		var mill_index=draft.index_for("mill")
		var mill_level=roads_between_template.content.chapters[mill_index]
		var old_mill_enemies=mill_level.enemies.duplicate(true)
		for enemy in old_mill_enemies:
			if enemy.get("arrival_site","")!="east_mill_winch":continue
			enemy.erase("arrival_site")
			enemy.erase("arrival_on_schedule")
		var old_mill_brief="The cartway reaches the mill watch. The north footbridges reach the shift bell before the dock crew arrives on enemy phase five. The south road reaches the wheel shed armory. Nessa opens a southern plank if the company stays to get her to shelter at Scribe’s Close. With Gates and drawbridges on, lower the east winch for a shorter route to the lease office. Read the leases before enemy phase five to turn back the East tally detail."
		var before_mill_alarm="fc1d939afe67ade068bb4954164497587899d4090ff7229baadd03d221b12db9"
		for signature in [before_mill_alarm]+Rules.PRIOR_BATTLE_LAYOUTS.get(before_mill_alarm,[]):
			roads_between_template.content.battle_revisions[signature]={"chapter":mill_index,"fields":{"enemies":old_mill_enemies,"tactical_brief":old_mill_brief}}
		var witness_index=draft.index_for("witness")
		var witness_level=roads_between_template.content.chapters[witness_index]
		var before_skiff="1d44a41773a680cc18a9da49f19c192e8c730d8787a009cd9f0d39e790c8df4f"
		var without_skiff={"site_scenes":witness_level.site_scenes.filter(func(site):return site.id!="annex_skiff"),
			"tactical_brief":witness_level.tactical_brief.replace(
				"With Field ferries and Escort civilians on, an ally at the annex skiff can take Nessa around the guarded footbridge. Cover her last steps to the annex.",
				"With Escort civilians on, you can stay to cover Nessa at the ferry annex after the record is secure.")}
		for signature in [before_skiff]+Rules.PRIOR_BATTLE_LAYOUTS.get(before_skiff,[]):
			roads_between_template.content.battle_revisions[signature]={"chapter":witness_index,"fields":without_skiff}
		var quay_index=draft.index_for("quay")
		var quay=roads_between_template.content.chapters[quay_index]
		var without_quay_lamp=quay.enemies.duplicate(true)
		for enemy in without_quay_lamp:
			if enemy.name=="Upper slip bow":enemy.position=[30,5]
		roads_between_template.content.battle_revisions["1bf9ec707bed4e8aa40042b2a0d576e3b43f239a9b44f1b2cf79c6034bd4c9e1"]={
			"chapter":quay_index,"fields":{"enemies":without_quay_lamp,"fog_enabled":false,"opening_signals":{},
				"site_scenes":quay.site_scenes.filter(func(site):return site.id!="quay_hooded_lamp"),
				"tactical_brief":quay.tactical_brief.get_slice(" In fog,",0)}}
		var reed_index: int=reed_legacy.chapter
		var crown_index=draft.index_for("chapter_11")
		var old_crown=Rules.new().content.chapters[crown_index]
		var before_reflector="73be55b3be5ecb9c93b1189545a599ecb6aeb6fc3cdbcdc275eaf5fa6f03df63"
		var crown_legacy={
			"chapter":crown_index,"fields":{"fog_enabled":false,"opening_signals":{},
			"site_scenes":old_crown.site_scenes,"tactical_brief":old_crown.tactical_brief}}
		for signature in [before_reflector]+Rules.PRIOR_BATTLE_LAYOUTS[before_reflector]:
			roads_between_template.content.battle_revisions[signature]=crown_legacy
		roads_between_template.content.battle_revisions["854d7472f7e5904acee94d708305d98ae3fcfa2b823f5c5abcce3f03a8cdd3ea"]={
			"chapter":reed_index,"fields":Rules.reed_before_toll_lamp(roads_between_template.content.chapters[reed_index]),"remove":["hard_brief"]}
		roads_between_template.content.battle_revisions["ee1b1fe2f7ee2b834c7a4c9e140e2a9db4dedb8784c6ee0d3c2bd30f337aca71"]={
			"chapter":reed_index,"fields":Rules.reed_before_toll_relief(roads_between_template.content.chapters[reed_index]),"remove":["hard_brief"]}
		var drowned_archive_legacy={
			"chapter":draft.index_for("archive"),
			"fields":JSON.parse_string(FileAccess.get_file_as_string("res://data/drowned_archive_legacy.json"))}
		drowned_archive_legacy.fields.fog_enabled=false
		for signature in ["53222886ce5916309474faa98e0754ad1dc0329140ca9856f46d4032f63a2911","dd797ac318294a6182e420011c8844fa4ebdf0f127e61fc5ab42529029aa5589"]:
			roads_between_template.content.battle_revisions[signature]=drowned_archive_legacy
		var archive_index=draft.index_for("archive")
		var archive=roads_between_template.content.chapters[archive_index]
		var archive_solo_enemies=archive.enemies.duplicate(true)
		for entry in archive_solo_enemies:entry.erase("co_commander")
		var archive_solo_intro="The original valley survey is in the archive. Break the guard around its door before the Ward takes the plates."
		roads_between_template.content.battle_revisions["f22d317f7b5eebee8b62e2c7925d12f63b8784e0a2534fa311e7013f861567d8"]={
			"chapter":archive_index,"fields":{"enemies":archive_solo_enemies,"intro":archive_solo_intro,
			"tactical_brief":"With fog enabled, finish an action at a shutter lamp to uncover the gallery or the plate vault. The upper bridge is quick and exposed to the gallery bow. The lower service bridge reaches the vault, and a signed east watch roll opens an earlier gangway. Read the muster roll before enemy phase three to recall the low-stair sweep. Reach the return latch if the command press is deployed. Breach the east partition before the copper courier moves on phase five with Chest raids on."}}
		drowned_archive_legacy.fields.intro=archive_solo_intro
		var archive_before_lamps=archive.map.duplicate()
		archive_before_lamps[17]="~pppp..p~pppp..=ppppppp==p#p.ppppppp.."
		roads_between_template.content.battle_revisions["52797c1c14f3e5738f92e64b32ed31729776fb1e9c75b9cf5a5dc5f1568d5c8b"]={
			"chapter":archive_index,"fields":{"map":archive_before_lamps,"fog_enabled":false,
			"enemies":archive_solo_enemies,"intro":archive_solo_intro,
			"site_scenes":archive.site_scenes.filter(func(site):return not site.get("signal_light",false) and not Rules.Barriers.is_bridge(site)),
			"tactical_brief":"The upper gallery can fire over the first bridge. Use the lower aisle to reach the return latch when the command press is deployed. The plate vault gives a lower route, and the east watch can lower a shorter gangway. Read the muster roll before enemy phase three to recall the low-stair sweep. In the east stack hall, breach the plaster partition to reach the copper proof before its courier moves on phase five with Chest raids on."}}
		roads_between_template.content.battle_revisions["87ae5bd266910b2b102896dbdb1ae48300e990b970dd915c260fd92dd1f300ff"]={
			"chapter":archive_index,"fields":{"tactical_brief":archive.tactical_brief.get_slice(" With Flood surges on,",0)}}
		for revision in roads_between_template.content.battle_revisions.values():
			if revision.chapter==archive_index:revision.remove=["flood","opening_hazard"]
		var greywood_legacy={
			"chapter":draft.index_for("chapter_03"),
			"fields":JSON.parse_string(FileAccess.get_file_as_string("res://data/greywood_legacy.json")),"remove":["hard_brief"]}
		greywood_legacy.fields.rain={}
		greywood_legacy.fields.promised_bridges=[]
		greywood_legacy.fields.opening_signals={}
		for signature in ["b08d7f1ae8fedb5862b438bcc105f35c8a722996d92eecef10f169042f909158","7c5f5d96a821a0bdd18b5a0fe30767e0907bfcbad9141f515c37281e7f36cd99"]:
			roads_between_template.content.battle_revisions[signature]=greywood_legacy
		var greywood_index: int=greywood_legacy.chapter
		var before_plank=Rules.greywood_before_plank_lamp(roads_between_template.content.chapters[greywood_index])
		for signature in ["3c1459390d452e7541e585d91e170c73abb17be89a5556c25bbdf3893f301185","136e635e97802280b9e116b725ad27ea51646ee7fd3c08e75253d4361dacf317"]:
			roads_between_template.content.battle_revisions[signature]={"chapter":greywood_index,"fields":before_plank,"remove":["hard_brief"]}
		roads_between_template.content.battle_revisions["125c0b0cba84798f76f639548687cac7216c012b3ba6ee9818740da8317561f9"]={
			"chapter":greywood_index,"fields":before_plank.merged({"rain":{}}),"remove":["hard_brief"]}
		roads_between_template.content.battle_revisions["e89be5ea98d99beca44e32f3ec61249c6460cbcdf852bfca20a47cf826bb95a7"]={
			"chapter":greywood_index,"fields":Rules.greywood_before_charcoal_guard(roads_between_template.content.chapters[greywood_index]),"remove":["hard_brief"]}
		var abbey_index=draft.index_for("chapter_04")
		Rules.register_hallow_infirmary_revisions(roads_between_template.content.battle_revisions,roads_between_template.content.chapters[abbey_index],abbey_index)
		var valley_legacy={
			"chapter":draft.index_for("chapter_13"),
			"fields":JSON.parse_string(FileAccess.get_file_as_string("res://data/valley_table_legacy.json"))}
		for signature in ["ef56d2026f405b95be24f61a14a52199610a028efe4f2b9beadc748cea585a9d","b792b708dd652f9c4a202135c982aa262d7759ab5e848b98dd59fe90244fb712"]:
			roads_between_template.content.battle_revisions[signature]=valley_legacy
		roads_between_template.content.prior_charter_signatures=["3cac5bfc9e6574429d0f9c03e4de100fc9091b9ae36e2c295b9242e9287fb0f9","e659167a0d55fafc0255122d2033881c0adbf1174e069bb6fec89ec8ecadbf1b","f9e25ede1e2f5176d3b952b756ae6a01addf2f45ab702a71cf405172c2c5ac60","c90da3a6dc41384d68c40bf7c723567d421cb1c3ab98e684f56f7e49f534a806","5e8a947d239d18f2b827880d20a7a520746d03d220e72c2ec7a2c0c5e475d471","b4de730ae19d8705e3f62726c750902d1c2b6e95dd8cbf4dd1f81db5d5833f79","67a79f6ded4899cdf1a4daa46e5e32b1e233cfb8312a73c0e27c05830b4c7762","1f312781cd391fc38651dc7ad06ad5f22011493870d2a14b7d7f8a39256a09e4","779eb31657b1ba6eefdff19350bff5e0c545ee51ebbe9cfc2f977110cb03fbb6","e7bb2c275353b4fdb7c0d505bc7d28cef4506a9a9914350f7f651fa2cab751cf","e7096a7006b36e5fa84d13e8aa131ff27f862c97a0cb0468d98c58810f56f139","f4bc19244405ff0c2a20832c9212210739d9a85e478dcdf54feffecf2633b235","06fdfdfc5151fb7854aab6ad69b9b6e948e34b23b697e8bb146a0aecba604b48","6624f90ce6f340f08b4e8b758b409b492b2eadd18db92706e08c96f1492fbaa3","2b9d955c46adeebbd14c8becf1fc9c5c5421183b864eb49d35727449f2c40010","70ae4184ed2790242407706ad6024745815aa938f80c64a283405f7ffdc2e38b","22821499f27eb3f1fc6962dc379f34d639ab99cc5638e584bcdd10164208de62","3df693150f6c03747e26779560064ad2639da132968085826f44092b528751b4","45611f25de2c09f715f8c49e056693d571555448abf3301408f173aac1480579","645171e8868346151bc03a93380a350554d3e24c98e5d04cd8817a6bed80f276","3389e52b97bc010f41d9d1e2d0a9b9e7dc075a8281e24804a88e0c7e0d637125","cd2f4dab61135fa1fde28ff3ffa7effd8d290d6e9bfc583183494cf2ff1f6069","ce9afbbac1eb1aa4bef5774503cb826b95f6d3cada787e5288fd234f520b8388","7c2507dddef96a5fc9d5ef32830af1e613f4e66b43f8027982d0588519dd9e5c","54c37ff0b80f1fe449b1359ada9dfa423fb04fdc413ddee40b49346aa8d085bb","20d769f5824abb258b3b7353717775eb6f25c2bc9f5a959d3ece8f02238541fa","bb0e88105f2613f9823508157db16fcab9128629a1a482c6058f8a12a41a0a24","4bacfc3a55ad2c3116c8ef82e1790375c8a38ad4791b03b2b0df454c4bd0b7b5","c9e2a4728a2cfb6d87f957080bddb5d3b91b8afdfc816080369eef62e8e81a26","fbd5dd7455584e6614e5d437cd4c3f4df174981b95fdebaef2c3eafc5ecc325a","63fb5eff687c3e3c284a62f85b5f2e3f7092211798cd4b8ab532f7088c842cc6","64dec18bef5d9504e98d447b443bea1bf3a962da743effbeaefd9b2f64864c18","973912f09a126ebb52e6b9afa95c06d68ac245052323513e653f123374ad8562","2721d8dba425a43038f067a98cc0d208a6524aa47a5b0fdb9b72dd8284adef8e"]
		roads_between_template.content.prior_charter_signatures.push_front("ff91a0aa51852c41d4ee03df6e44fbdbdda5b3515c71cd4e20c8fab822c0c519")
		roads_between_template.content.prior_charter_signatures.push_front("46fe262e377c9902120864f47c10711b9f129bcdeb3a8992a237f0a9a92c9f2c")
		roads_between_template.content.prior_charter_signatures.push_front("0eb556118aef03b209c5a54393187330d63b9b82e22d2e851c3138fb82f79c18")
		roads_between_template.content.prior_charter_signatures.push_front("196152a3e60494512829aae2de1bf0043352d20e593e8721596ac6ce93dce84a")
		roads_between_template.content.prior_charter_signatures.push_front("7d00a5c28199db8606c23bb79a44e3cec2ac085a226cd69fe2f8e07f9299f608")
		roads_between_template.content.prior_charter_signatures.push_front("881c0c108bc610750c89538c6b0ca466334697ecfaa753e467da7c19eacd9c2d")
		roads_between_template.content.prior_charter_signatures.push_front("c81d76963594b16c6c4622305ebd0816789fdcc94679448dccaef134934f05f6")
		roads_between_template.content.prior_charter_signatures.push_front("45f78d93425cda4691563e8a68dce544f21d7d79a47e0dcce443923b6d451e15")
		roads_between_template.content.prior_charter_signatures.push_front("ba534a81d6a716d540bad73aeebc30234038cae8cf592fbccf9c713a05e69e22")
		roads_between_template.content.prior_charter_signatures.push_front("6429668e5924ddc6c101ef60df4d3f5bb093aa1c71c3a3868824df31486a2090")
		roads_between_template.content.prior_charter_signatures.push_front("91f418d72328745453b7df9d3fb9fe7bf30d21536406bb1465fa02fba55efbe3")
		roads_between_template.content.prior_charter_signatures.push_front("755f20f73e832d55769e0313432e1509cce3af7d1ca8e3eef30541e071496230")
		roads_between_template.content.prior_charter_signatures.push_front("692640bba34b5cc955f061eca2bb79c615c98c97ee309b6043ecafea7357de63")
		roads_between_template.content.prior_charter_signatures.push_front("15608be538c303f4128174f20f41d6102b2793cf15c38e468d17316aebc28b8f")
		roads_between_template.content.prior_charter_signatures.push_front("d630b328fd992792e5e47179d0628f48971e35148e9ec72ad4ce607c17a924f3")
		roads_between_template.content.prior_charter_signatures.push_front("0109722e507cad9cd5e39e43a9e5ed893e6bb82cabd5761f0a44144b3a923b76")
		roads_between_template.content.prior_charter_signatures.push_front("3ce032097e7caf8d9fe4771579d063b0622a35e1fcf3261baeeb9e7de70f7e91")
		roads_between_template.content.prior_charter_signatures.push_front("b6536013343fa2bf72024783ee3b9b46abe33b927c770cc40c99607b2d514ba7")
		roads_between_template.content.prior_charter_signatures.push_front("fad3b8f704b449fdbf18dd7239c6d119b06f0c45c59c227515b0a5aa1afd0c7b")
		roads_between_template.content.prior_charter_signatures.push_front("b27c387a8cc76c9147862a016baeadf28dcfd05e9e9030cd9c02908d43422ae0")
		roads_between_template.content.prior_charter_signatures.push_front("c14926619e3555df5a6ff8d76e26ae2e8007e0d2bcadab24b0a5a52568ad2aad")
		roads_between_template.content.prior_charter_signatures.push_front("48299741725218b0b0e332239ba50f1d0f66fd20709ae0585069ca2820fefe76")
		roads_between_template.content.prior_charter_signatures.push_front("d7f69bcce199bd6b38e3f29cbd2acdafd40cd4767cd566e1f5126745694b1530")
		roads_between_template.content.prior_charter_signatures.push_front("1b856384b029a8d8b4cc8fa6d45e4506192e44b9d1706a2d6e6e3553fc2553d9")
		roads_between_template.content.prior_charter_signatures.push_front("7d83298efc988fa297f1195a87a8e11dceec2b5af30141be55bb9fb49a3e2588")
		roads_between_template.content.prior_charter_signatures.push_front("3cb0ffd295b5d3cecc1b9058a18ab219218fffdf9a37e41df3c07ce51ebfe162")
		roads_between_template.content.prior_charter_signatures.push_front("0849374725fba01ddd50dcaef73b9f4111efa3c2ecfdc629edbd58d182d57414")
		roads_between_template.content.prior_charter_signatures.push_front("c82371ae691c929dfcff9f3fcd9ad93f0b0667867959744fc847ca0ec7822fd8")
		roads_between_template.content.prior_charter_signatures.push_front("c11dd407435ee77d1bc35b723c43d6315ecd40f26aaf26d99bb9da5b43f1cb7a")
		roads_between_template.content.prior_charter_signatures.push_front("3c75710cc381c9b7399f25f382d2566212e567ce0d986f81b014bc7eded88bf8")
		roads_between_template.content.prior_charter_signatures.push_front("6eb42a938055f60f41da306362138d91ede22d3ec8726297adafd65e2040a431")
		roads_between_template.content.prior_charter_signatures.push_front("2fff24639ad9650d09428b5d31fb2788c0203d9d0b03d2c0085af280fe88a3dd")
		roads_between_template.content.prior_charter_signatures.push_front("6e575a3f44e4b03cad59c1cfa8c3ea62db3aeb7fc639b81fd445f65b32377d1f")
		roads_between_template.content.prior_charter_signatures.push_front("8813d9765aa6edc73bce1ab5e0043c6be1f32c33d11ce2e9a67606ee7447c49c")
		roads_between_template.content.prior_charter_signatures.push_front("c5bcb500cd3953c8a14593998f7e4313881211f90ae6bb61382d4e567a79d84e")
		roads_between_template.content.prior_charter_signatures.push_front("fbf9739268298c99c2284d522a5cdc1b37e18f28ad9ca936b7d9d4a3cdffff86")
		roads_between_template.content.prior_charter_signatures.push_front(before_engine_anchors)
		roads_between_template.content.prior_charter_signatures.push_front("798c79b16ae257506f84047ee46d0f1c77e95e1dd7a1e329c3dd56682454a011")
		roads_between_template.content.prior_charter_signatures.push_front("eca2b64da0bab35e97f23880e1c6dde0b823417bc329b0f31699f840ae13d504")
		roads_between_template.content.prior_charter_signatures.push_front("00629423cdd6ddaefbe9ed6b72222705257a16952546d664199a20c5136ba007")
		roads_between_template.content.prior_charter_signatures.push_front("118a4cb200428acc472831b059ffb1230caa4242e2d913a53208b1e4c3d184c8")
		roads_between_template.content.prior_charter_signatures.push_front("81968c0ac2fcfe29f8ef3aa3e79d73d5a58f52b0b044cfceb19921cfecc2ddb1")
		roads_between_template.content.prior_charter_signatures.push_front("98b13040c798ffa32cecbb0c48dd504e11d857bdbad098204b7e63a5cbdb2c1b")
		roads_between_template.content.prior_charter_signatures.push_front("5932d6bdd65bbf1b2a176acb6be40c05ff68323e792299c9a10d613b29eb1da6")
		roads_between_template.content.prior_charter_signatures.push_front("5dbecfb93a23c881b9d3e6a38ad13ad549f168958724b6070333441fe9c6cddf")
		roads_between_template.content.prior_charter_signatures.push_front("03b5d2592d5e20aeb5b85c1306e5e6be841cb038c46e4802b495330ca49b65ca")
		roads_between_template.content.prior_charter_signatures.push_front("60a3a1872ca09b01d61c63747a7411a8756f22d413a8ebd6a563e4d1cf87fdf6")
		roads_between_template.content.prior_charter_signatures.push_front("4d3883ca60056060c8c791d17ee54abbed17876f17fa2ef0e41310763ca27389")
		roads_between_template.content.prior_charter_signatures.push_front("db1c8734daa4cc6704504b356540c5a1aa0521d68b00cb40f861d7b1b20ca1cd")
		roads_between_template.content.prior_charter_signatures.push_front("5a6e3f7fee450bc3852435f8421bce14ba48882e48bd49e1f93d3c58e15d5fad")
		roads_between_template.content.prior_charter_signatures.push_front("87608e826fbf25decee28afbba62c03e4aada149c16710dca2fb5551bb91b873")
		roads_between_template.content.prior_charter_signatures.push_front("c997835906065125298de246fc1c75dfffd3935b3d68c7a1df7d26855c469f48")
		roads_between_template.content.prior_charter_signatures.push_front("85c7c49feb7b3a66048e457cf9ce344bdd729816d9b89f5c28e734087f0b1143")
		roads_between_template.content.prior_charter_signatures.push_front("13a35f35615a2d036f8ea4591d3ac85e4057bf35717adc265f41ec5104f9772f")
		roads_between_template.content.prior_charter_signatures.push_front("31348fdf74e986cce0188cf85c6d54528b22660e2dbabe3ef9ea3850a2bc1548")
		roads_between_template.content.prior_charter_signatures.push_front("7d947ef181d5af37d3c1d5748c2da82b6e8cbaca517cba17b9726f5de9f7d7a3")
		roads_between_template.content.prior_charter_signatures.push_front("955e4a7e1847060b38b4fd32e84fd9ada0864e1a1a9d1ed17078cde2e3f64831")
		roads_between_template.content.prior_charter_signatures.push_front("e9754174204b18462d9e2ffdcca289fd80d719ff908aaabd38b1915b3ded5f4a")
		roads_between_template.content.prior_charter_signatures.push_front("f6fe7ca6bc6ee55da153d7b1d75c981a2d281e900ac3aa1ee9cc3275122ba25c")
		roads_between_template.content.prior_charter_signatures.push_front("63dd32f5661c3f75d8bcd2cef207ac265a1acc449de50038146e2fed0533768f")
		roads_between_template.content.prior_charter_signatures.push_front("15c590082d190352ebfb1dc8d1466b29053112dba8811ee827e8ae3146c1874b")
		roads_between_template.content.prior_charter_signatures.push_front("a91e651a29ea0f04f4710e2fa6183dadf9b4f0166db465099c740747862999f2")
		roads_between_template.content.prior_charter_signatures.push_front("2dc534051013c62b22f6ab235fb9945976076ed3729918811af98d84bd4beebd")
		roads_between_template.content.prior_charter_signatures.push_front("b9cc30e41afa5056aa07f3421eb2ba405b0c97ec470e9b2c60377d8a99a3b25b")
		roads_between_template.content.prior_charter_signatures.push_front("1c231a946217b3645c8abcf0341538c531f4eac821e327c034412ecf75b5312d")
		roads_between_template.content.prior_charter_signatures.push_front("2764805df53115d283ea527228931161d41cb4dfa52ce40238f6c112f165d58e")
		roads_between_template.content.prior_charter_signatures.push_front("6ec5d3a50a574eaa93def9d512f12f022786916fdd61d32e432b3c49fb6564a8")
		roads_between_template.content.prior_charter_signatures.push_front("63a5c68e42f97703eefffd0b25312eeb2aecc30727805f348549b376937704f6")
		roads_between_template.content.prior_charter_signatures.push_front("b32695184559cc208fc01e65981fd71a62cda108a8252e2f63d04980344782ea")
		roads_between_template.content.prior_charter_signatures.push_front("71445f6a6c6b7108d38d2e79041ed1f90d7f96a7671ab5d53435d7aef76113ca")
		roads_between_template.content.prior_charter_signatures.push_front("06b8c24f80706f3ad0a44cf2a0ae4bdddae9b77791e4a6e8c20b16546294fa53")
		roads_between_template.content.prior_charter_signatures.push_front("c4e72b7cdb3283da030afaa9156fbc61ac7eab98c490e58781c8960f5fa65c41")
		roads_between_template.content.prior_charter_signatures.push_front("5828669c47d324883cbe8945b7a9634ca6bd6e6a965205fa7b84612eab283767")
		roads_between_template.content.prior_charter_signatures.push_front("cc64f7c3bd4d583d9320166d36434d2a839a8729e7270a49fd8c1a20398ad6cc")
		roads_between_template.content.prior_charter_signatures.push_front("d19d2949b2b53a7fa8ad8cd1c91f6fe427ca810d9ad05a244818662f9d3983c5")
		roads_between_template.content.prior_charter_signatures.push_front("24fad4092c476f6487e776a000ffcb62b205213eb142e18d89dadc80cccff3a6")
		roads_between_template.content.prior_charter_signatures.push_front("e101c15d75b01221ce502cdfa793e81fb4addca6bea52ec6cf9e2a325cde6b3d")
		roads_between_template.content.prior_charter_signatures.push_front("e79ab2bb24dd5ce834211113ab0f616206dcb9aa2cd4916b1b0611902b07d95e")
		roads_between_template.content.prior_charter_signatures.push_front("efd42b651a78bfb1a5e2d67a63d4bf10fbace7fc314d0294c1c8242d905cc755")
		roads_between_template.content.prior_charter_signatures.push_front("a6fe917e3585f02969b1a3fd649ebf83c6893004bf48611312dfbbc244bec10a")
		roads_between_template.content.prior_charter_signatures.push_front("6a79aedbe863c49eebb68519eaa087b7deda157d50c16bf0e408f911cfa0bad3")
		roads_between_template.content.prior_charter_signatures.push_front("43149ce1fa9d7a663a1d00ce7f72f54ecbca39d1cb4839dfbce708b8a2783762")
		roads_between_template.content.prior_charter_signatures.push_front("82bdb49ea5f03e67e5fa58fc9f567602ec6348fdb0d6e3d90753f0dd03750647")
		roads_between_template.content.prior_charter_signatures.push_front("2017690ac1abd58b2d80e4b1c12f518089ba20a2630869a86f19978625522e03")
		roads_between_template.content.prior_charter_signatures.push_front("d9b68c12c2941f0958c03338e2259f5bdc574b607a3e6f822dee446027ef3698")
		roads_between_template.content.prior_charter_signatures.push_front("d834ca62f6089646793976d50db3773f2be3832c1a67227b472cbe84bbe87819")
		roads_between_template.content.prior_charter_signatures.push_front("1ac95306d3982c6e4ac73162489fb23a0b78e868d604156c27245d9bb337e8c1")
		roads_between_template.content.prior_charter_signatures.push_front("ec129f4f16bc98b7610a2d2abb04a4b09deeb49b088215e3580d032ea8d81ddf")
		roads_between_template.content.prior_charter_signatures.push_front("77abc0e8dd8fb17937f3e9c902b6d486512d8b75804a93e7b699e0cf3da1a378")
		roads_between_template.content.prior_charter_signatures.push_front("f50b0820b0c4eed81d1dcda12614cdcbcae349dc23e357c4a20b1b8b528c9f6c")
		roads_between_template.content.prior_charter_signatures.push_front("12848083b5b106889440d6b9c6280a4f020aa47a0bb8c44852760f80312fb380")
		roads_between_template.content.prior_charter_signatures.push_front("c942883437e09b7a14a2d9c33db094aa53fa184a07bb0e567f9967cfa2645073")
		roads_between_template.content.prior_charter_signatures.push_front("7dbd5ea05fe44452c77681c51a99d33d63b081ba8066e70477b21cc878d5aeda")
		roads_between_template.content.prior_charter_signatures.push_front("99e6919355a3da086315ccc3c487f7ff85a29f4b25fa8376d80a781a1593c633")
		roads_between_template.content.prior_charter_signatures.push_front("dff56a84971616752d2b9ecfd198cb59c5ff6138c400604f5a5ff536bd5a11d3")
		roads_between_template.content.prior_charter_signatures.push_front("705e7478a89e5efa80d150575369d348486cd5104a267b26f36e3fc16aae9baf")
		roads_between_template.content.prior_charter_signatures.push_front("7130a54dc6be400961732078479f15c97a982f560bdeca0c3536fa485836c0a9")
		roads_between_template.content.prior_charter_signatures.push_front("f7722787eec5ad40605e2c5e63247b029376fbee343560d54dad6396f617d4d8")
		roads_between_template.content.prior_charter_signatures.push_front("a61725a686ad40a0ad76d47c62683c95487852cd0789b86768c627e3f8d362e9")
		roads_between_template.content.prior_charter_signatures.push_front("be13a6ac1d0f0253f1ba9ef497633e967aa0d7d87f43d3b6b8f74bae57bc3d3a")
		roads_between_template.content.prior_charter_signatures.push_front("c6450e145aeebe699f36e0bafdc6cf1902c8bec498296c8ee1501d27bffd5d7e")
		roads_between_template.content.prior_charter_signatures.push_front("331e405f9921c60d22585e403ff9b29beaa1cfe9b315917cbbc91d441288bb4b")
		roads_between_template.content.prior_charter_signatures.push_front("3960cf0e7bcd9649bf34f8db62adda802e85d3e4e9df8abd837d0d7aef006fbf")
		var harbor_index=draft.index_for("chapter_06")
		Rules.register_glass_breakwater_revisions(roads_between_template.content.battle_revisions,roads_between_template.content.chapters[harbor_index],harbor_index)
		var windscar_index=draft.index_for("chapter_07")
		Rules.register_windscar_ravine_revisions(roads_between_template.content.battle_revisions,roads_between_template.content.chapters[windscar_index],windscar_index)
		roads_between_template.content.prior_charter_signatures.push_front("593293034a68500a25ae6d702a82edf1b92344d0185ed5e698cd5f29fc0f5be4")
		var aqueduct_index=draft.index_for("chapter_08")
		Rules.register_aqueduct_overflow_revisions(roads_between_template.content.battle_revisions,roads_between_template.content.chapters[aqueduct_index],aqueduct_index)
		var starfall_index=draft.index_for("chapter_09")
		Rules.register_starfall_dispatch_revisions(roads_between_template.content.battle_revisions,roads_between_template.content.chapters[starfall_index],starfall_index)
		roads_between_template.content.prior_charter_signatures.push_front("e17c891cc59ab594c7248aaa4ef00c77c5ba6f36bbf7d41a7653c0554ef11a07")
		roads_between_template.content.previous_enemy_items={16:{"enemy_3":["beacon_staff"]}}
		var reddeep_index=draft.index_for("chapter_10")
		Rules.register_reddeep_yard_revisions(roads_between_template.content.battle_revisions,roads_between_template.content.chapters[reddeep_index],reddeep_index)
		roads_between_template.content.prior_charter_signatures.push_front("bedadf70b02c47965765e0e5ae0cdba388d56b5cb8d7a9df68cc8c0513214bbb")
		roads_between_template.content.prior_charter_signatures.push_front("560eabf29a791d9d1d725131337b7a4d2aa28a0e68d0c3ddbc7cc3a7ed1ad097")
		roads_between_template.content.prior_charter_signatures.push_front("4dd5fdf8a422c5bb6363c6463c888ecdd8444e31188fcf446a6c351b29cfc621")
		roads_between_template.content.prior_charter_signatures.push_front("e2bb90a6c46089cfb4b854a757b0ed8796e8fa134cf6dbe6adf504a99acfc103")
		roads_between_template.content.prior_charter_signatures.push_front("b36e736633102d2e7b265bf872a9afb4abcba43b8a458226e99a093d00d537c5")
		roads_between_template.content.prior_charter_signatures.push_front("2e5070559b3aed45c2383fe6c62eb17a1b5c83a3dd8b04f2a44109fe509c86ca")
		roads_between_template.content.prior_charter_signatures.push_front("3ca6c092933743159acc3cef3642bdd44afd31d0fffe2a0c6d964270b74a76d9")
		roads_between_template.content.prior_charter_signatures.push_front("3d1636e18fc0754214ca97ab9ee7960ea6b3b16d2075da1ffaadd806756bb904")
		roads_between_template.content.prior_charter_signatures.push_front("b105ddda5400a865f88d54e8f4c913e742ae7e9e3891e83894758c30b5f63d29")
		roads_between_template.content.prior_charter_signatures.push_front("62a86ee9df4cef4871a6b0ceb36cbe0ebddb7b3a45427173b551e82eaadb013e")
		roads_between_template.content.prior_charter_signatures.push_front("04095befb19df5351266517757e21f14eb3b07dfaa6dd1630604814ddbe3a273")
		roads_between_template.content.prior_charter_signatures.push_front("02eadd92b32c482180ad82013a75fa208af738c3edd33a399bca86e7bc6826e4")
		roads_between_template.content.prior_charter_signatures.push_front("1b7149a5372281fa30e09e0f321851545f2c937403327d4aa214b876f37d0d1e")
		roads_between_template.content.prior_charter_signatures.push_front("47eaf34becb8dce87393893ce6811c7d4d495a8fd01a1f8a4d88cc44800c38f8")
		roads_between_template.content.prior_charter_signatures.push_front("d335120fabd5190a7ecd5d9fc4e63e767f1900923ed6e8ede3621d5aadf91069")
		roads_between_template.content.prior_charter_signatures.push_front("f3998c3fda5a4e135e9d16bdc9647af58bd4b570c1080232079a5f464ca8f4cd")
		roads_between_template.content.prior_charter_signatures.push_front("f4d2ded864b0c8da5748b04a48d783ae066262d39ebb47633e7f944de9063e0b")
		roads_between_template.content.prior_charter_signatures.push_front("2a64d11468f6d0ccf73a22e3a0041ea97fe353a2f37b31c7e1a16267bce7259c")
		roads_between_template.content.prior_charter_signatures.push_front("97491f1d4c3e45340ce3ad2b6818691973d5f59bebd1a322bb5a9c51f842c088")
		roads_between_template.content.prior_charter_signatures.push_front("cf5c3703b154586fab0e3124f9f47b570f96495702d413acecc6e0b0ffc47d8f")
		roads_between_template.content.prior_charter_signatures.push_front("4b7f51ee48a68d65d8bc6122a4669d8b7e10dca51ed383cd85eaa066a8a0407b")
		roads_between_template.content.prior_charter_signatures.push_front("1298fc23e1b0a12bc274dddb0091cdde14db85fbb8f46b4d2a415076bf9763b5")
		roads_between_template.content.prior_charter_signatures.push_front("055a09c994815f76abb42967cc934a53bf0732c7c39b8be389f9aababaa2fcd1")
		roads_between_template.content.prior_charter_signatures.push_front("c245590337412424cd4da69e5d05755c9c9bd6e0b67e82986a4ad0cbc869dde8")
		roads_between_template.content.prior_charter_signatures.push_front("4ba8c69e75eafe3762957160895af5be0c5d8a69eee561d8f648f2f39fc2ca0a")
		roads_between_template.content.prior_charter_signatures.push_front("7f3fcb05ff172736a6800a6ee2aea77ee78dca90b66427a1a15f2e41e7e2c3ba")
		roads_between_template.content.prior_charter_signatures.push_front("3bead9a36d1b30d244904448b5c6257d84bacfab2cd6286dbcb0adc3efc1b984")
		roads_between_template.content.prior_charter_signatures.push_front("3efe05b2437552e71a8cc6962ce4babe2dcf8e48827a09598fcd0effd647cab5")
		roads_between_template.content.prior_charter_signatures.push_front("a910c2ebd742bfef2b5909e58034481da54f07f9da82bbec9ea94c2ef9c20905")
		roads_between_template.content.prior_charter_signatures.push_front("802a23e7e2eeef12d0bc9bc40cb49036f4d1b04edfa8177dd933d99142feefcf")
		roads_between_template.content.prior_charter_signatures.push_front("8c8943427fef5278d0a655df7fd9577a0fde5e6d40028e1ed43b562bf27a67f2")
		roads_between_template.content.prior_charter_signatures.push_front("35dd54fc9fd79ad4b1cf884b2101d706666839857aa64ae716e215c757d7f133")
		roads_between_template.content.prior_charter_signatures.push_front("84c889c0565d89f3c733106cd64b7b3340a8f3032ff5e190ff4a6b27ffbff067")
		roads_between_template.content.prior_charter_signatures.push_front("47f712a65a7499f2fb01fedf4c220a3aa63820fa5d74fce77f253958d316d712")
		roads_between_template.content.prior_charter_signatures.push_front("ce17e060cd0c1db84714bd6cfed0518ccd8d2aad890ca7267be437b51e41be5a")
		roads_between_template.content.prior_charter_signatures.push_front("964281170413d282ae1a35c1ca296ba35f0beeb2bb12a74224e42abc63bcf418")
		roads_between_template.content.prior_charter_signatures.push_front("0da16bc7c7f05c8ba00bc5dd6386252328556344932f03557705e24e914389af")
		roads_between_template.content.prior_charter_signatures.push_front("0b6397c2994956c00f5a46052ec2b8815fbf17981140fa900ccd4c8c7a5620ae")
		roads_between_template.content.prior_charter_signatures.push_front("d23f4ea984cf31543f06731992e71b6a9815406e91602216c1f0da3e32c45aa3")
		roads_between_template.content.prior_charter_signatures.push_front("d29a71d77be2a48082d8bf7ef32573497505e0e161280286ce47c3a7f34e9000")
		roads_between_template.content.prior_charter_signatures.push_front("f936e6401b905feb5a6b0fd29c2c751aa8629cc50e2f78dec32b5bd10974c317")
		roads_between_template.content.prior_charter_signatures.push_front("51ef2d11961545a57bbabed4bd67088ffc13980708d1c9385095ea71d50fb82c")
		roads_between_template.content.prior_charter_signatures.push_front("017733ae24f60e3c67c981c9a1b8ea99fca6ee7bdd7b10f7461e83c05f019627")
		roads_between_template.content.prior_charter_signatures.push_front("ef46fa843f87ca683804fd49b7936cdc2f870ddb13293140ed2d49ddbc7f6873")
		roads_between_template.content.prior_charter_signatures.push_front("67178f25a67406dfb4df8d93cd3ecf9770eb13941039d7d91470d78d0fd8606f")
		roads_between_template.content.prior_charter_signatures.push_front("a888c32440fd0b11d95744bfe2e13bb6e160e095ff9ebf3dde9e5458cbff180e")
		roads_between_template.content.prior_charter_signatures.push_front("d45ea3d5d4b0b5203e0a6ae208da8496c823a2ebafa27c26e020bb3ae6bb3301")
		roads_between_template.content.prior_charter_signatures.push_front("585d73eef31f251b9bd7753933fc26ce3c7c8bc0c2d6c81fa4eca36b0209cc41")
		roads_between_template.content.prior_charter_signatures.push_front("63a5ca0d2ed32f5cc57e1997270adad26259d02feb3d4844659d7a1677dae897")
		roads_between_template.content.prior_charter_signatures.push_front("4c69a59071297c4bdf9e5faa0b2f77eddc3b37f1c46b879b3e664b4994211c1b")
		roads_between_template.content.prior_charter_signatures.push_front("74456925e7e04b70987586ab539a55f2f122625753d3dc58786adcdd7d891bf9")
		roads_between_template.content.prior_charter_signatures.push_front("16435ca1aa2cdbbfa2830a436b8c23e5b79d036274b81d2dfcdd3c6b011f722a")
		roads_between_template.content.prior_charter_signatures.push_front("e561d165e34c120e7df180e6259c693eaa081133684ea7289e2976e34b28f863")
		roads_between_template.content.prior_charter_signatures.push_front("6db926cc4eb1d6304db7b3434148b12b3c2215a1293695f135ffe2b923e79889")
		roads_between_template.content.prior_charter_signatures.push_front("94afbda976d58c301e585855a7f6e89b2d33218bd44c853b795126b3ea35b204")
		roads_between_template.content.prior_charter_signatures.push_front("f4f8814506e7cf4f0e71cb76db116ab8e44264df7f19f01fb6fc69ff77704237")
		roads_between_template.content.prior_charter_signatures.push_front("e5567c0ec650ee5520aeda345948b10bf2aa98be304e547a18faf353696db640")
		roads_between_template.content.prior_charter_signatures.push_front("c1dd2c5dc237ede228fd30ac7a7e3b34a67f1ae9aac1672fe8f3ce9fbcfdd41b")
		roads_between_template.content.prior_charter_signatures.push_front("75935023d2834c7f44d4ff0208e814eda7e0d4bbc810314b3c2abf413573d9ee")
		roads_between_template.content.prior_charter_signatures.push_front("ce441d232a7b29e2a947af990000676ef17520ecfb877b90be3845ab55f68064")
		roads_between_template.content.prior_charter_signatures.push_front("97fbaeb0501a9d67dfd32286cae493cb27d38a375b910938558a6202068fa523")
		roads_between_template.content.prior_charter_signatures.push_front("3c77acf73039b9e220c1c5234f3d6edb5f991ba513fb075ee167eeffa8659fd4")
		roads_between_template.content.prior_charter_signatures.push_front("91b59d979fc84c791b7f6d713c8380d02438b86b1b913f88ca1ae8d622798c59")
		roads_between_template.content.prior_charter_signatures.push_front("62416e63685e79b578a78df201a711d7b431aa2142bb066bf68557d639300b84")
		roads_between_template.content.prior_charter_signatures.push_front("d0b5a8c3a42bbb37e426a6b69e04ff8067e88f34a3bac9bed50301f1bf261880")
		roads_between_template.content.prior_charter_signatures.push_front("afb4623b4c1e9b7f5e29ec081197122ccac0d75abaf096663931c03963af67c8")
		roads_between_template.content.prior_charter_signatures.push_front("ff021ad20410780ada9edfdd3f1be74dc5f39996926c4ae361f1c238ec5440f5")
		roads_between_template.content.prior_charter_signatures.push_front("9b8c468b23a19e98ccc10d1ce3398b56c9b9044b10ac1b6d2d6dc6236cfa4ed4")
		roads_between_template.content.prior_charter_signatures.push_front("d6373e53990b6e428917e69b06dfab4e4f85f4e19c508250696de59ad05276c2")
		roads_between_template.content.prior_charter_signatures.push_front("9e8cf6384a89f19326e12e142de855c28d12eecf7c6bfe6e9af565dba474a118")
		roads_between_template.content.prior_charter_signatures.push_front("a60bd9c4176de35ad4284c82e88a512e3da15136f8ba24fb2688f63eca62458b")
		roads_between_template.content.prior_charter_signatures.push_front("c5e4e3f2ca6a53c679b540e86e3cbba3217e5d4d88881dcf8939e220264b8f09")
		roads_between_template.content.prior_charter_signatures.push_front("0238e97dc990a36e8d172d6470f6ec720c1d1eefcc039ea95b26581a09e24348")
		roads_between_template.content.prior_charter_signatures.push_front("87c81302e98f8e942d2a1f21f5260f45733a42bf0b55066c75103b6b982e335a")
		roads_between_template.content.prior_charter_signatures.push_front("bf5414ff978859392ffd68085c2c6c9aca357d6a340f335dad2912234deca830")
		roads_between_template.content.prior_charter_signatures.push_front("34e3f6ac35b9459ee5d2404dfe55d91213136bed85655ad1d53604a4043658e2")
		var kingsroad_index=draft.index_for("chapter_05")
		Rules.register_kingsroad_wagon_barn_revision(roads_between_template.content.battle_revisions,roads_between_template.content.chapters[kingsroad_index],kingsroad_index)
		var beacon_index=draft.index_for("beacon")
		var beacon=roads_between_template.content.chapters[beacon_index]
		var earlier_road=beacon.map.duplicate()
		earlier_road[13]="..fpp....h.hf..p...#hh.#p...f..p..f.."
		earlier_road[14]="..hpp..ffh....pppppphhf#p.h###.p...h."
		var earlier_brief: String=beacon.tactical_brief.split(" With Escort civilians on,",true,1)[0]
		var earlier_sites=beacon.site_scenes.filter(func(site):return site.id!="runa_wickkeeper")
		var before_wickkeeper="34db1bb3396a2cce32fdd2d6ce1736ea26887d6246319d1cf62b943aa18cf8d7"
		var older_beacons=[before_wickkeeper]+Rules.PRIOR_BATTLE_LAYOUTS.get(before_wickkeeper,[])
		for signature in older_beacons:
			roads_between_template.content.battle_revisions[signature]={
				"chapter":beacon_index,"fields":{"map":earlier_road,"site_scenes":earlier_sites,"tactical_brief":earlier_brief},
			}
		var original_battle_revisions=JSON.parse_string(FileAccess.get_file_as_string("res://data/roads_between_13_battle_revisions.json"))
		roads_between_template.content.battle_revisions.merge(original_battle_revisions,true)
		roads_between_template.content.prior_charter_signatures.push_front("a1d204d34f5d2e3dd830c701f27e46e8fad6b4f73780711f13d340660561b957")
		roads_between_template.content.prior_charter_signatures.push_front("90eea999170b90cda77fadba13fa4b40dbe157aed15ebd708b55a686dcc65ec3")
		roads_between_template.content.prior_charter_signatures.push_front("8a738a24886d5d868359533f9122dfd904f31b3406f431704755d217d4e8cb80")
		roads_between_template.content.prior_charter_signatures.push_front("06d40b4a464493bb5123a34e3fd455205986e6a7a0648f28fbb46a400895747b")
		roads_between_template.content.prior_charter_signatures.push_front("08328b166b703966f38f208d1dd2f19e1f7212167d73f89322ec0b682719b73a")
		roads_between_template.content.prior_charter_signatures.push_front("ff2ed526e3dfa292751b895d03db6e7cc01b7ff9dde0ec8de06126f87eb2ce20")
		roads_between_template.content.prior_charter_signatures.push_front("ce14d57d274f393fb971a37367cf45759937c5f1a7c6f4ee4ec26fbd0c5e9afc")
		roads_between_template.content.prior_charter_signatures.push_front("dafc31a371a8012dc205cf537a920fa3093124251b279a2652682d2c04be90bc")
		roads_between_template.content.prior_charter_signatures.push_front("9f17cfe61331f98cd635707a9004531ab3fe65413cd5f9d891fcd042a28cc75b")
		roads_between_template.content.prior_charter_signatures.push_front("05dcdd7900300e0e9b2e2d7cab7178a6030827c960d90c27163a4e2825f936d6")
		roads_between_template.content.prior_charter_signatures.push_front("03b5bbabaaef433081ec966378f4b799255ab9db619b6bd34fb44be8f4cea6d6")
		roads_between_template.content.prior_charter_signatures.push_front("ba916c8b490ba629480de16d0e84b60d8ee7b2c4b067a6678dca211bea202574")
		roads_between_template.content.prior_charter_signatures.push_front("af8221b095b155a6f1def0683880d7320e2db623b0487fd730bba58312588362")
		roads_between_template.content.prior_charter_signatures.push_front("93e5f117446e121a7f0dc5289ca3d958ff6b7ae55911e75e198180b307f1283b")
		roads_between_template.content.prior_charter_signatures.push_front("6374ed3b350da1b65613b4d000635ee450db7fe8b157f02109aeade05d1abe27")
		roads_between_template.content.prior_charter_signatures.push_front("b09e3a75ac898c8394c50deb20fe84814560ec6787f13aab23a2dba02536c257")
		roads_between_template.content.prior_charter_signatures.push_front("b89e6ef04076ab052a55f7c542db83be33203834c3b930be55ecb05bac616238")
		roads_between_template.content.prior_charter_signatures.push_front("f2622b83fe0007f6612193c60b944f7cd9ebf4ce08bf0a973bddcc79f97ed952")
		roads_between_template.content.prior_charter_signatures.push_front("a61f46ca8fa8eda72c12f67ad73509396f6dfd3ae0550a08b5f8046b43844078")
		roads_between_template.content.prior_charter_signatures.push_front("b4effef979d8b8154c995d26d6d93e649118cbd99c917cd7126feb72232bead9")
		roads_between_template.content.prior_charter_signatures.push_front("b5399bee2f6199feaa6a695eec641dd2825696ad6f8fc41ba6da23d45975f921")
		roads_between_template.content.prior_charter_signatures.push_front("aac64a43332069e1032ad9f9d6fb87ca42be470b876cea0bdfc93db962d73582")
		roads_between_template.content.prior_charter_signatures.push_front("fc9e0e81497319892b6cde58c65ce647839e51479f3366d772493586bbae3d95")
		roads_between_template.content.prior_charter_signatures.push_front("d5370fb089272277ee194f5092887b22f1ef31bfc4a4d9ece0473c4175152de9")
		roads_between_template.content.prior_charter_signatures.push_front("db2478f0d8d5e146d2de43c9ef80a7cc4de3ea6ed3829a83582d4697fda0d1e2")
		roads_between_template.content.prior_charter_signatures.push_front("d01f76bdc49351a89d63d990b1dcb4842dbdb5f673f14aab52c7175017c733e5")
		roads_between_template.content.prior_charter_signatures.push_front("1322d1dcfd4cfac340fca37eb02d85d5a3ba845bd8c93fb63321abf830da17c4")
		roads_between_template.content.prior_charter_signatures.push_front("4efb03232edf44835693f6915b9063570510764f84305a73a2a6b836f227d84e")
		roads_between_template.content.prior_charter_signatures.push_front("dbb3985aa50dcd350e6bf3755881cfbd205430596c2f8964c803386655972f9a")
		# The Greywood shelter through the Reddeep post road, before Linnet’s revised line.
		roads_between_template.content.prior_charter_signatures.append_array([
			"9e4c11c2044c17f6f07a8205fd9a45f45dc84afa7515af13ffae5272f2e5c309",
			"f34997124e1a7e5c9ceadd4e7ad14a7c724a9e89b5f376aad5055fd42b0901dd",
			"8cf88ada8638c31cd08867b124aac106b30b2d6aeeb0c2e66c2e077fc58d7636",
			"5b20f142820a78b96eb5254f475aafc0b034c9b7b8b5dd771f1a3a6ac3f8daea",
			"bb2bae82cf0d571d499099dd5d0596b0b4312b85cd40cbd32d9f62e35bd8970f",
			"70f494692ca4910fec5bbedd95236c9fe4cfe8ff4c75703bd67ec59829a1113b",
			"aaccf128c14c98e0bce20faed10c48a6c9299f4575739f2d19bb70b49e273196",
			"7c4d810bdd662c5ce16f146662b30b917483c4779cfcc66544bf584734561b55",
		])
		roads_between_template.content.prior_charter_signatures.push_front("aef74e84108ec63d5bfacce2ec44a0bdde6a1914ae3dade5c3925c4c93baee13")
		roads_between_template.content.prior_charter_signatures.push_front("8122e8b2efc5736557f69252c83575f7db7bc07c54fef76e2c1df330b29ab040")
		roads_between_template.content.prior_charter_signatures.push_front("6f191651edfe8d3bf895d36c92d7b427914cd3c0d53c41bbc1126f499c29801f")
		roads_between_template.content.prior_charter_signatures.push_front("d6ec5b5f1e23aa44f566021523600d65e1aad615ba309decf05916b0b5111fb8")
		roads_between_template.content.prior_charter_signatures.push_front("08ad53d6b0c1f44cc1ac7fd8882e2f40432c6a88bb08752b63c9698d441ecffe")
	return roads_between_template.duplicate(true)

func roads_between_save_path() -> String:
	return save_path+".roads-between"

func storybook_campaign() -> Dictionary:
	if storybook_template.is_empty():
		var draft=CampaignDraftModel.new()
		draft.load_storybook_template()
		storybook_template=draft.compile()
		storybook_template.content.prior_charter_signatures=[
			"34a5c81b5ec32a391bd84fda6fb1d19bbe165b860744ab1fce45e2b340dfb94f",
			"3bb2a4b1bc595486dfcd1669d38afd05f210765b9a9159e96d2f3248b8675b4b",
			"651d98cb5110621440897ff0179144efd8aac3ded07dfa899e988825bbe78d05",
			"d2e7e9d49cb8c2022d8774d5af1bdc34f43d8969c06c9ee80156846997bef933",
			"1c30ff0a40bf1f82b4b16e5c7c7324230e67eb249c35cab0e846cb468afa09c2",
			"8daf1b35f434454570a209f4ec88d4142bad91945c95198df4a5b2ccc9698595",
			"d0c6a47d435dd2f670d8d45f36d6245e90368fab5f6366089f6628e739eaca61",
		]
		storybook_template.content.battle_revisions=draft.folio_opening_revisions(storybook_template.content.chapters[0],false)
		storybook_template.content.prior_charter_signatures.push_front("72dc702db6562417f7532ce7d010d4568a74d451cb3f788c1e00fe928f8a6675")
		storybook_template.title_slot=".unwritten-road"
		storybook_template.title_briefing="The Binder has folded the company into his manuscript. Paint the road back into the page and find him at the book’s clasp."
		storybook_template.featured_rules=tome_field_rules()
	return storybook_template.duplicate(true)

func tome_field_rules() -> Dictionary:
	return {
		"fog":{"text":"Unseen patrols stay hidden. Lead with a Ranger or spend an action to raise a lantern and extend sight."},
		"engineering":{"name":"Draw ink roads","text":"Move a unit onto an inkwell and choose Draw an ink road. Both armies can cross the painted span."},
		"paper_runners":{"name":"Paper runners","text":"One Warden can fold a runner each battle. It scouts and uses inkwells until an enemy tears it."},
	}

func title_campaign_path(compiled: Dictionary) -> String:
	return save_path+compiled.title_slot if compiled.has("title_slot") else roads_between_save_path()

func title_chronicles() -> Dictionary:
	if last_margin_template.is_empty():
		var draft=CampaignDraftModel.new()
		draft.load_last_margin_template()
		last_margin_template=draft.compile()
		last_margin_template.content.prior_charter_signatures=["e4b7d2258122fc4b85117296cf81345ccafd95dcd1a73df382bd866b56967e60"]
		last_margin_template.title_slot=".last-margin"
		last_margin_template.title_briefing="The Binder has torn out the last page. Draw a way across both rivers and lead the company through the cut in the paper."
		last_margin_template.featured_rules=tome_field_rules()
	if binders_folio_template.is_empty():
		var folio=CampaignDraftModel.new()
		folio.load_binders_folio_template()
		binders_folio_template=folio.compile()
		binders_folio_template.content.prior_charter_signatures=["805170c7c0590b9bab152a7858479329407b7723940517a348b3db70283c8b86","8f860e1d837a054b26df7f041908dc0d769047676f37bf473fe10d728a75bdbf","f35fc9e0dd8ccf3b3b89d8b7d0e332d7ff5b7a8ef6f82d938e510e7a52b3fdf1","3e96b2f3105794cbbb044f5a4f9640545671ec3d25629593ecf7691afcac8141","46c6a4db4662e6b19ea673c589588872ffa28cfdd7783a03e0f43dac6752a80f","2a50f378b6d3734e51f4792959cbccd8c06277c281c2759130914b777b478faa","83ef47b993c0573f478226489358571c7372d2755b53a61305274979faa7ae63"]
		binders_folio_template.content.prior_charter_signatures.push_front("9f864e65e7410874b4d0f22fda3bdc6e576ba17b0c27469f5cc025aec082aeb0")
		binders_folio_template.content.prior_charter_signatures.push_front("a633b191a847cfaf7a79edb1015b428da6008e7e2536aa012233fec337c7aa76")
		binders_folio_template.content.prior_charter_signatures.push_front("ad0129c184c33c4d3c820b34b244af82b6e5976b462fcc75628625e757d648eb")
		binders_folio_template.content.prior_charter_signatures.push_front("9dce13e92ac404f66e599c4f364baef16caca7b7c0930138145915dbca8d741a")
		binders_folio_template.content.prior_charter_signatures.push_front("279f0b8bcc9d0eb713207b0637ed3b71b4538ecbc1f5326f698eede1eff67504")
		binders_folio_template.content.prior_charter_signatures.push_front("f5a5603b2b83de9a1644aa85966ec15080bb5a53f5c5d2a1eb3faae2cf0291e5")
		binders_folio_template.content.prior_charter_signatures.push_front("b85e6affcaab742355dd77d6c6d97fc6d616a35563e5c057cd2d5c81052a4fd1")
		binders_folio_template.content.prior_charter_signatures.push_front("e1d23c3ff314cf9eb30bab39264b8ff5aa75cf41d768352b9c442bccf02e6ecc")
		binders_folio_template.content.prior_charter_signatures.push_front("2140c16651293cbb648713ab7274167bea3dec41400124fc0088e9fa02380950")
		binders_folio_template.content.prior_charter_signatures.push_front("c4629c2480453032ecf928b84ab30c823fccc23625f91c0a81dc826e33050f2d")
		binders_folio_template.content.previous_chronicle=CampaignDraftModel.BINDERS_FOLIO_PRIOR_RELEASE.merged({
			"revisions":binders_folio_template.content.prior_charter_signatures.duplicate()})
		binders_folio_template.content.prior_charter_signatures.push_front("2aa016a5351965c247541df3f4bc46c835f3134b385c8d113b3f44eec0a3be69")
		binders_folio_template.content.prior_charter_signatures.push_front("904f50ee2b90e06c5f295bf7ad96ef77463c35c52366ecbbacffafe23fdfdcde")
		binders_folio_template.content.prior_charter_signatures.push_front("788465ebbdade6ed8818eee5c701e69cc6142fe5e3590047aba2510b1079430b")
		binders_folio_template.content.battle_revisions=folio.folio_opening_revisions(binders_folio_template.content.chapters[0],true)
		binders_folio_template.content.prior_charter_signatures.push_front("bf01cbf1564c769a49a5ada940536b4c135702a7f152c25663770bac18c007b0")
		binders_folio_template.content.prior_charter_signatures.push_front("8bb52604a8560179193be6f44f956c5e7b7fd80429af7133d68904aa5ecc7d7b")
		binders_folio_template.content.prior_charter_signatures.push_front("a6b61f1b3d1ec6b725a8a5d41c79ebf012b899e9f612d779ba0102a92aac70e5")
		binders_folio_template.content.prior_charter_signatures.push_front("2bdb6438a020ceabc471d4588fa3136ecbc59ddf7b0a439ec12f849af1b4c6f9")
		binders_folio_template.content.prior_charter_signatures.push_front("2bd79b330b5ee35cfc7db0103cbc79d3b14aa609526604efd8250815c9f8c5a8")
		binders_folio_template.content.prior_charter_signatures.push_front("8426c481ae77484cf159c0d5436468fb994f234345ab97b1b073a4adaf1305ff")
		binders_folio_template.content.prior_charter_signatures.push_front("0ef8ab1a54477d3528780df5eda3d6d11079803a6093b5b257ab73289860e07e")
		binders_folio_template.content.prior_charter_signatures.push_front("62df6f94fd8adc86eafadf17852bab5587d7d1483d4b10d56f5039afad854cbc")
		binders_folio_template.content.prior_charter_signatures.push_front("8f15de7fa097bc1897164ecd1986b1f1f36ee2c5e5f51d0acd13c3e242869679")
		binders_folio_template.content.prior_charter_signatures.push_front("6e00637f2bfecf54e9557f608b575cbbc45fae97b7d4912d2bc9f993fd5f6407")
		binders_folio_template.content.prior_charter_signatures.push_front("98f1814e03d1ad658f29d3c2c54faaf5e311761c8cf41c45221fe3f4bb6fa331")
		binders_folio_template.content.prior_charter_signatures.push_front("656374fd72e09a18f6c3d0314094213ae322492b5e0354c3176d1661be7ed6eb")
		binders_folio_template.content.prior_charter_signatures.push_front("a59b9d76c6bd46c4665579959f7eea00e9225cbe80edd44440613823a2fe9b35")
		binders_folio_template.content.prior_charter_signatures.push_front("5cd58d554490d53c1c423645e1d06d5cd86860a84c3297377698c6c4a80a39e1")
		binders_folio_template.content.prior_charter_signatures.push_front("1917feb1ef908810007263fa1e6717c191d6911e7faf4c9b0c48f44f07ebbcd1")
		binders_folio_template.content.prior_charter_signatures.push_front("e05fedc57b1773fdc199828f792f457adb88ba6cdbcf2306dc3564ca72618ead")
		var cover=folio.index_for("chapter_03")
		var compositor=binders_folio_template.content.chapters[cover].enemies.find_custom(func(foe):return foe.get("safe_conduct_event")=="compositor_proof")
		binders_folio_template.content.previous_enemy_items={cover:{"enemy_%d"%compositor:["gale"]}}
		binders_folio_template.title_slot=".binders-folio"
		binders_folio_template.title_briefing="The Binder traps the company inside an illustrated tome. Paint roads through three fogbound battles and break the clasp from inside."
		binders_folio_template.featured_rules=tome_field_rules()
		binders_folio_template.featured_rules.engineering.text="At an ink well, spend an action to draw a road or a door. Both armies can use the new passage."
		binders_folio_template.featured_rules.surrender={"text":"Two adjacent allies can offer a wounded enemy safe conduct. The keeper and the Compositor have something to tell you."}
		binders_folio_template.featured_rules.commander_reserves={"name":"The Binder’s spare leaf","text":"The Binder restores 22 HP when first reduced to zero on the final page."}
	var roads=roads_between_campaign()
	roads.settings.fog=true
	roads.title_briefing="Scout through fog from Reed Crossing to the Drowned Archive. Raise a lantern or open a signal shutter to see farther."
	roads.featured_rules={"fog":{}}
	return {"The Roads Between":roads,"The Unwritten Road":storybook_campaign(),
		"The Last Margin":last_margin_template.duplicate(true),"The Binder’s Folio":binders_folio_template.duplicate(true)}

func start_campaign_preview(compiled: Dictionary,start: int,resume: bool,return_to: String,setup: Dictionary={},scenario: Dictionary={}):
	var prefix="valley-front-" if return_to=="route" else "campaign-playtest-"
	if return_to=="chapter":
		prefix="battle-test-%d-"%start
		var signature: String=compiled.content.authoring_signature
		if not scenario.is_empty():
			prefix="%s-test-%d-"%[scenario.kind,start]
			if scenario.has("losses"):signature+="|"+JSON.stringify(scenario.losses)
			if scenario.has("events"):signature+="|"+JSON.stringify(scenario.events)
			elif scenario.has("token"):signature="%s|%s|%s"%[signature,scenario.token,scenario.completed]
		compiled.content.authoring_signature=(prefix+signature).sha256_text()
		if scenario.has("losses"):
			compiled.content.section_starts=compiled.content.section_starts.filter(func(section):return section<start)+[start]
		else:compiled.content.section_starts=[0,start] if start>0 else [0]
	var preview=Rules.new(compiled.content)
	var seed_value=int(setup.seed) if setup.get("fixed_seed",false) else -1
	var pressure=int(setup.get("pressure",0)) if compiled.settings.reset_pressure else 0
	var suffix=""
	if seed_value>=0:suffix+="-seed-%d"%seed_value
	if pressure>0:suffix+="-pressure-%d"%pressure
	var path=title_campaign_path(compiled) if return_to=="title" else campaign_preview_path(prefix,compiled.content.authoring_signature,suffix)
	var existing=preview.read_saved_data(path) if resume else {}
	if resume and existing.is_empty():
		show_notice("No playtest has been saved for this version.");return
	if not resume:
		CampaignDraftModel.prepare_playtest(preview,compiled.settings,start,seed_value,pressure,return_to!="route",scenario.get("losses",[]))
		preview.trials.release_rules=compiled.get("release_rules",false)
		if scenario.get("completed",false):preview.story_seen.append(scenario.token)
		if scenario.has("events"):
			preview.story_seen.append_array(scenario.events)
			if not preview.valid_save(preview.save_data("camp")):
				show_notice("These earlier events cannot share a test save.");return
	enter_campaign_preview(preview,compiled.story,path,return_to)
	if not scenario.is_empty():campaign_preview.editor_view=scenario.editor_view
	if resume:await load_campaign();return
	if return_to=="route":carry_valley_company(campaign_preview.game)
	if return_to=="title":
		assign_run_id();select_score_theme();score_director.play()
	else:persist_campaign("camp")
	show_camp()

func enter_campaign_preview(preview,preview_story: Dictionary,path: String,return_to: String):
	campaign_preview={"game":game,"story":story,"debug":debug_session,"path":path,"return":return_to,"save_failed":save_failed}
	game=preview;story=preview_story
	save_failed=false
	debug_session=DebugSession.new()

func campaign_preview_path(prefix: String,signature: String,suffix="") -> String:
	return campaign_playtest_directory.path_join(prefix+signature+suffix+".json")

func carry_valley_company(previous):
	var trials=previous.trials.to_data()
	trials.checkpoint={};trials.earned_scenes=[];trials.read_scenes=[]
	game.trials.from_data(trials)
	game.supports.state=previous.supports.state.duplicate(true)
	game.rng.state=previous.rng.state
	for legacy in game.content.legacy_recruits:
		if previous.roster.any(func(veteran):return veteran.id==legacy.unit.id):game.enlist_legacy_recruit(legacy.unit)
	var recruits={}
	for recruit in game.roster:recruits[recruit.id]=recruit
	for veteran in previous.roster:
		var recruit=recruits[veteran.id]
		for field in ["hp","max_hp","pow","defense","resistance","speed","move","level","xp","item","reach","fallen","fallen_chapter","promotion"]:
			if veteran.has(field):recruit[field]=veteran[field]
		if previous.trials.joined(previous,veteran) and not game.trials.joined(game,recruit):
			game.trials.volunteers.append(recruit.id)
	var available=game.available().map(func(recruit):return recruit.id)
	var count=int(game.info().deployment)
	game.deployed=previous.deployed.filter(func(id):return id in available).slice(0,count)
	game.formation_order=previous.formation_order.duplicate()
	if game.deployed.is_empty():game.deployed=available.slice(0,count)

func restore_campaign_before_preview() -> Dictionary:
	var context=campaign_preview
	campaign_preview={}
	game=context.game;story=context.story;debug_session=context.debug
	save_failed=context.save_failed
	select_score_theme()
	return context

func close_campaign_preview():
	if campaign_preview.is_empty():return
	var context=restore_campaign_before_preview()
	if context.return=="route":
		make_map();show_campaign_route()
	elif context.return=="title":show_title()
	elif context.has("editor_view"):restore_editor_after_preview(campaign_editor_return,context.editor_view)
	else:show_campaign_editor(campaign_editor_return)

func add_valley_route_action(frame: Control):
	var valley=CampaignDraftModel.new()
	var index=valley.insert_chapter(10,false,true)
	var compiled=valley.compile()
	compiled.settings=CampaignSettings.snapshot(game)
	var signature=compiled.content.authoring_signature
	if not game.run_id.is_empty() or debug_session.active:
		signature=("%s|%s|%s"%[signature,game.run_id,debug_session.active]).sha256_text()
		compiled.content.authoring_signature=signature
	compiled.content.section_starts.append(index)
	compiled.content.section_starts.sort()
	var preview=Rules.new(compiled.content)
	var found=not preview.read_saved_data(campaign_preview_path("valley-front-",signature)).is_empty()
	button_in(frame,"Resume the war table" if found else "Unroll the war table",func():
		start_campaign_preview(compiled,index,found,"route")).name="OpenValleyFront"

func save_and_return_from_preview(stage_name: String):
	if screen=="battle_menu":cancel_selection()
	var reason="return_to_route" if campaign_preview.return=="route" else "return_to_title"
	if persist_campaign(stage_name,true,reason):close_campaign_preview()

func preparation_backdrop(node_name: String):
	# Runtime lookup avoids 4.5.1 shutdown retention observed with this direct preload.
	var backdrop=load("res://scripts/painted_backdrop.gd").new();backdrop.name=node_name
	backdrop.configure(ui,[world,markers,pieces,stage])
	var bg=ColorRect.new();bg.color=Color("182b3a");bg.mouse_filter=Control.MOUSE_FILTER_IGNORE
	backdrop.add_child(bg);bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var painting=TextureRect.new();painting.mouse_filter=Control.MOUSE_FILTER_IGNORE
	painting.texture=DialogueBackdrop.location_texture(game.info(),game.chapter,"opening",game.content.get("route_atlas"))
	painting.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;painting.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	painting.modulate=Color(.53,.58,.64,.82);backdrop.add_child(painting);painting.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func show_camp():
	drop_mode=false
	game.ensure_leader()
	var deployment_limit=int(game.info().deployment)
	select_score_theme()
	screen="camp";busy=false;selected=null;target=null;origin=null
	game.phase="player"
	var story_key="opening_"+str(game.chapter)
	if story_key not in game.story_seen:
		game.story_seen.append(story_key)
		show_dialogue(chapter_dialogue(game.chapter,"opening"),show_camp)
		return
	var trial_scene=game.trials.next_scene(game)
	if not trial_scene.is_empty():
		persist_campaign("camp");show_dialogue(trial_scene,show_camp);return
	reset_ui()
	preparation_backdrop("CouncilBackdrop")
	var shell=MarginContainer.new();shell.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for k in ["margin_left","margin_right","margin_top","margin_bottom"]:shell.add_theme_constant_override(k,28)
	ui.add_child(shell)
	var row=HBoxContainer.new();row.add_theme_constant_override("separation",24);shell.add_child(row)
	var folio=PanelContainer.new();folio.size_flags_horizontal=Control.SIZE_EXPAND_FILL;folio.size_flags_stretch_ratio=.85;row.add_child(folio)
	folio.add_theme_stylebox_override("panel",InterfaceSkin.sheet(false,14,12))
	var left=VBoxContainer.new();left.custom_minimum_size.x=314;folio.add_child(left)
	var campaign_name: String=game.content.get("title","").strip_edges()
	var council_name="WAR COUNCIL"+(" / DEBUG" if debug_session.active else "")
	council_name="POEM / "+council_name if campaign_name.is_empty() else council_name+" / "+campaign_name.to_upper()
	campaign_heading(left,council_name,16).name="CouncilCampaignName"
	label_in(left,"%02d  %s"%[game.chapter+1,game.info().title],34)
	label_in(left,game.info().place.to_upper(),17,Color("79755f"))
	left.add_child(InterfaceSkin.Divider.new())
	var briefing=scrolling_column(left)
	# A wrapped report can otherwise toggle the scrollbar and reflow the column repeatedly.
	briefing.get_parent().vertical_scroll_mode=ScrollContainer.SCROLL_MODE_RESERVE
	label_in(briefing,game.info().intro,21)
	button_in(briefing,"Field Reports",show_field_reports).name="OpenFieldReports"
	var approaches=game.forward_approaches(game.info(),game.story_seen)
	if approaches.size()==1:
		label_in(briefing,"%s approach available in Positions."%approaches[0].name,17,GOLD).name="AlternateApproachBrief"
	elif approaches.size()>1:
		label_in(briefing,"Choose an approach in Positions: "+", ".join(approaches.map(func(approach):return approach.name))+".",17,GOLD).name="AlternateApproachBrief"
	var trials=game.trials
	var trial_history=trials.credits>0 or not trials.purchases.is_empty() or not trials.events.is_empty() or not trials.read_scenes.is_empty()
	var preparation=CampaignSettings.preparation_lines(game)
	if not preparation.is_empty():
		var conditions=VBoxContainer.new();conditions.name="CampaignPreparation"
		conditions.add_theme_constant_override("separation",4);briefing.add_child(conditions)
		for line in preparation:label_in(conditions,line,16,GOLD)
	if trials.release_rules and not debug_session.active:
		if trial_history:button_in(briefing,"Company memories",show_campaign_trials)
	elif trials.flags.values().has(true) or trial_history:
		button_in(briefing,"Campaign experiments & legacy supplies",show_campaign_trials)
	if game.trials.flags.hard_campaign and not game.info().get("hard_brief","").is_empty():
		label_in(briefing,game.info().hard_brief,17,GOLD).name="HardFormationBrief"
	label_in(briefing,mission_brief(game.info()),18,Color("6f6c5e"))
	var rain=game.Rain.briefing(game)
	if not rain.is_empty():label_in(briefing,rain,17,GOLD).name="RainBrief"
	var snow=game.Snow.briefing(game)
	if not snow.is_empty():label_in(briefing,snow,17,GOLD).name="SnowBrief"
	var winds=game.Crosswinds.briefing(game)
	if not winds.is_empty():label_in(briefing,winds,17,GOLD).name="CrosswindsBrief"
	var nightfall=game.Fog.nightfall_turn(game)
	if nightfall>0:
		label_in(briefing,"Night falls on turn %d. Scouts see one tile less. Signal lamps keep their range."%nightfall,17,GOLD).name="NightfallBrief"
	var limit_hint="Select up to %d %s."%[deployment_limit,"ally" if deployment_limit==1 else "allies"]
	label_in(briefing,limit_hint+" Open a portrait to inspect equipment and support conversations. Wardens heal within staff range; field tonics restore 12 HP. Cards show starting health and supplies.",16,Color("766e5e"))
	label_in(left,"OBJECTIVE  /  "+objective_text(),18,GOLD)
	label_in(left,"%s  ·  Available %d  ·  Deployed %d / %d"%[
		"Permadeath ON" if game.permadeath else "Permadeath OFF",game.available().filter(func(member):return not game.Fatigue.resting(game,member)).size(),game.deployed.size(),deployment_limit],18).name="DeploymentCount"
	var deployment_row=HBoxContainer.new();deployment_row.add_theme_constant_override("separation",8);left.add_child(deployment_row)
	InterfaceSkin.primary(button_in(deployment_row,"Deploy company  >",deploy_company,game.deployed.is_empty())).size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var positions=button_in(deployment_row,"Positions",show_formation,game.deployed.is_empty())
	positions.name="OpenFormation"
	if not approaches.is_empty():
		positions.tooltip_text="Choose who takes a forward approach."
	var tools_row=HBoxContainer.new();tools_row.add_theme_constant_override("separation",8);left.add_child(tools_row)
	button_in(tools_row,"Save campaign",func():save_with_feedback("camp")).size_flags_horizontal=Control.SIZE_EXPAND_FILL
	button_in(tools_row,"Options",func():show_options("camp")).size_flags_horizontal=Control.SIZE_EXPAND_FILL
	button_in(tools_row,"Route",show_campaign_route).size_flags_horizontal=Control.SIZE_EXPAND_FILL
	button_in(left,"Transfer a local save",func():show_save_transfer("camp"))
	var return_to=campaign_preview.get("return","")
	if return_to in ["route","title"]:
		button_in(left,"Save and return to "+return_to,save_and_return_from_preview.bind("camp"))
	else:button_in(left,"Return to title" if campaign_preview.is_empty() else "Return to editor",show_title)
	var roster_folio=PanelContainer.new();roster_folio.size_flags_horizontal=Control.SIZE_EXPAND_FILL;roster_folio.size_flags_stretch_ratio=1.35;row.add_child(roster_folio)
	roster_folio.add_theme_stylebox_override("panel",InterfaceSkin.sheet(true,14,12))
	var roster_column=VBoxContainer.new();roster_folio.add_child(roster_column)
	label_in(roster_column,"Your Company",28,InterfaceSkin.LIGHT).add_theme_font_override("font",InterfaceSkin.display())
	var roster_search=LineEdit.new();roster_search.name="CompanyRosterSearch"
	roster_search.placeholder_text="Find by name or class";roster_search.text=company_roster_search
	roster_search.clear_button_enabled=true;roster_search.custom_minimum_size.y=42
	roster_search.add_theme_stylebox_override("normal",InterfaceSkin.sheet(true,12,6))
	roster_search.add_theme_color_override("font_color",InterfaceSkin.LIGHT)
	roster_search.add_theme_color_override("font_placeholder_color",Color("c0b7a2"))
	roster_search.add_theme_color_override("caret_color",InterfaceSkin.LIGHT)
	roster_column.add_child(roster_search)
	var roster_filter=TabBar.new()
	roster_filter.name="CompanyRosterFilter"
	for name in ["All","Ready","Deployed"]:roster_filter.add_tab(name)
	roster_filter.set_tab_tooltip(CompanyRosterView.READY,"Recruits ready for deployment, including the current company.")
	roster_filter.set_tab_tooltip(CompanyRosterView.DEPLOYED,"Recruits taking a starting position in this chapter.")
	roster_column.add_child(roster_filter)
	roster_filter.add_theme_stylebox_override("tab_unselected",roster_filter.get_theme_stylebox("normal","TitleAction"))
	roster_filter.add_theme_stylebox_override("tab_hovered",roster_filter.get_theme_stylebox("hover","TitleAction"))
	roster_filter.add_theme_stylebox_override("tab_selected",roster_filter.get_theme_stylebox("normal","CommandButton"))
	roster_filter.add_theme_color_override("font_unselected_color",InterfaceSkin.LIGHT)
	roster_filter.add_theme_color_override("font_hovered_color",InterfaceSkin.LIGHT)
	roster_filter.add_theme_color_override("font_selected_color",InterfaceSkin.INK)
	roster_filter.current_tab=company_roster_view
	var empty_roster=label_in(roster_column,"",17,InterfaceSkin.LIGHT)
	empty_roster.name="EmptyCompanyView"
	var scroll=ScrollContainer.new();scroll.name="CompanyScroll";scroll.custom_minimum_size.x=460;scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL;roster_column.add_child(scroll)
	var cards=GridContainer.new();cards.name="CompanyCards";cards.columns=2
	cards.add_theme_constant_override("h_separation",10);cards.add_theme_constant_override("v_separation",10)
	cards.size_flags_horizontal=Control.SIZE_EXPAND_FILL;scroll.add_child(cards)
	var fit_company=func():
		var narrow=ui.size.x<960.0
		var columns=1 if narrow else 2
		if cards.columns==columns:return
		cards.columns=columns
		scroll.custom_minimum_size.x=252 if narrow else 460
		row.add_theme_constant_override("separation",16 if narrow else 24)
		for margin in ["margin_left","margin_right"]:shell.add_theme_constant_override(margin,16 if narrow else 28)
		var focused=ui.get_viewport().gui_get_focus_owner()
		if focused!=null and cards.is_ancestor_of(focused):
			var selection=weakref(focused);var roster_view=weakref(scroll)
			var tree=get_tree()
			(func():
				await tree.process_frame
				await tree.process_frame
				var current=roster_view.get_ref();var control=selection.get_ref()
				if current!=null and control!=null and control.has_focus():current.ensure_control_visible(control)).call_deferred()
	ui.resized.connect(fit_company);fit_company.call()
	var standalone_folio=game.content.chapters.size()==1 and game.info().get("field_setting","")=="storybook"
	var relief={}
	var roster_entries=[]
	for entry in game.AllyReserves.pending(game):relief[entry.recruit.id]=entry.order
	for u in game.roster:
		var joined=game.trials.joined(game,u)
		var fallen=u.get("fallen",false)
		if standalone_folio and not joined and not fallen:continue
		var unlocked=joined and not fallen
		var deployed=u.id in game.deployed
		var ready=unlocked and not game.Fatigue.resting(game,u)
		var class_title=game.class_name_for(u)
		var card=preload("res://scripts/company_card.gd").new();cards.add_child(card)
		var keywords=(u.name+" "+class_title+" "+u.job).to_lower()
		roster_entries.append({"card":card,"ready":ready,"deployed":deployed,"keywords":keywords})
		var portrait=portraits.get_unit_portrait(u) if unlocked or fallen else map_catalog.preview_sprite(u)
		var condition=game.trials.deployment_condition(game,u)
		if relief.has(u.id):condition.allied_arrival=int(relief[u.id].turn)
		if game.trials.flags.fatigue and unlocked and u.id!="lyra":
			condition.fatigue=int(u.get("fatigue",0));condition.limit=game.Fatigue.limit(u);condition.resting=game.Fatigue.resting(game,u)
		card.configure(u,class_title,portrait,game.item_for(u),deployed,unlocked,
			unlocked and supports_ready(u),game.deployed.size()>=deployment_limit,game.content.chapters.size(),
			condition)
		if u.id=="lyra" and game.must_deploy_leader():
			card.deploy_button.disabled=true
			card.deploy_button.tooltip_text="The company leader must claim the primary standard." if game.commander_standard(game.info()) else "The lord leads the company in this experiment."
		interface_audio.watch(card.portrait_button);interface_audio.watch(card.deploy_button)
		card.inspect_requested.connect(func():show_dossier(u))
		card.deployment_requested.connect(func():
			if u.id in game.deployed:game.deployed.erase(u.id)
			elif ready and game.deployed.size()<deployment_limit:game.deployed.append(u.id)
			var previous_scroll=scroll.scroll_vertical
			var previous_view=company_roster_view
			show_camp()
			# The new grid must finish layout before restoring its reading position.
			var host=weakref(ui)
			(func():
				await get_tree().process_frame
				await get_tree().process_frame
				var current=host.get_ref()
				if current==null or current.is_queued_for_deletion() or company_roster_view!=previous_view:return
				var replacement=current.find_child("CompanyScroll",true,false)
				if replacement!=null:replacement.scroll_vertical=previous_scroll
				var next_card=current.find_child("Company_"+u.id,true,false)
				if next_card!=null and next_card.is_visible_in_tree():next_card.deploy_button.grab_focus()
				else:current.find_child("CompanyRosterFilter",true,false).grab_focus()).call_deferred())
	var filter_roster=func(view: int):
		company_roster_view=view
		var words=Array(company_roster_search.to_lower().split(" ",false))
		var visible_count=0
		for entry in roster_entries:
			var show_card=view==CompanyRosterView.ALL or (view==CompanyRosterView.READY and entry.ready) or (view==CompanyRosterView.DEPLOYED and entry.deployed)
			show_card=show_card and words.all(func(word):return entry.keywords.contains(word))
			entry.card.visible=show_card
			if show_card:visible_count+=1
		empty_roster.text="No recruits deployed. Choose Ready to add one." if view==CompanyRosterView.DEPLOYED else "No recruits ready."
		if not words.is_empty():empty_roster.text="No recruits match in this view."
		empty_roster.visible=visible_count==0
		scroll.set_deferred("scroll_vertical",0)
	roster_filter.tab_changed.connect(filter_roster)
	roster_search.text_changed.connect(func(query):
		company_roster_search=query
		filter_roster.call(company_roster_view))
	roster_search.text_submitted.connect(func(_query):
		var match_index=roster_entries.find_custom(func(entry):return entry.card.visible and not entry.card.portrait_button.disabled)
		if match_index<0:return
		var first=roster_entries[match_index].card.portrait_button
		first.grab_focus();scroll.ensure_control_visible(first))
	filter_roster.call(company_roster_view)
	MenuLayout.configure(ui)

func show_formation():
	screen="formation";reset_ui()
	preparation_backdrop("FormationBackdrop")
	var frame=menu_panel(1240)
	label_in(frame,"STARTING POSITIONS",30,GOLD)
	label_in(frame,"Select two numbered starting tiles to swap their allies. Empty tiles can be used too.",17)
	var row=HBoxContainer.new();row.add_theme_constant_override("separation",20);row.size_flags_vertical=Control.SIZE_EXPAND_FILL;frame.add_child(row)
	var board=preload("res://scripts/formation_board.gd").new();row.add_child(board)
	board.contact_button_added.connect(interface_audio.watch)
	board.configure(game,map_catalog)
	for slot in board.slots:interface_audio.watch(slot)
	var details=VBoxContainer.new();details.custom_minimum_size.x=240;row.add_child(details)
	label_in(details,"%02d / %s"%[game.chapter+1,game.info().title],23,GOLD)
	var approaches=game.forward_approaches(game.info(),game.story_seen)
	var forward: CheckButton
	var approach_choice: OptionButton
	if approaches.size()==1:
		var approach=approaches[0]
		forward=CheckButton.new();forward.name="FormationForwardApproach";forward.text=approach.name
		forward.button_pressed=board.forward_deployment
		var capacity=board.draft.size()
		forward.tooltip_text="Move slot %d to the forward approach."%capacity if approach.positions.size()==1 else "Move slots %d and %d to the forward approach."%[capacity-1,capacity]
		details.add_child(forward);interface_audio.watch(forward)
		forward.toggled.connect(func(enabled):board.set_forward_deployment(enabled,approach.token))
	elif approaches.size()>1:
		label_in(details,"Starting approach",16,GOLD)
		approach_choice=OptionButton.new();approach_choice.name="FormationApproachChoice"
		approach_choice.clip_text=true;approach_choice.fit_to_longest_item=false
		approach_choice.add_item("Main road");approach_choice.set_item_metadata(0,"")
		approach_choice.set_item_tooltip(0,"Keep all slots on the main road.")
		for approach in approaches:
			approach_choice.add_item(approach.name)
			var index=approach_choice.item_count-1
			approach_choice.set_item_metadata(index,approach.token)
			var capacity=board.draft.size()
			approach_choice.set_item_tooltip(index,"Move slot %d here."%capacity if approach.positions.size()==1 else "Move slots %d and %d here."%[capacity-1,capacity])
		details.add_child(approach_choice);interface_audio.watch(approach_choice)
		approach_choice.item_selected.connect(func(index):board.set_forward_deployment(index>0,approach_choice.get_item_metadata(index)))
	var enemy_choice=OptionButton.new();enemy_choice.name="FormationEnemyChoice"
	enemy_choice.clip_text=true;enemy_choice.fit_to_longest_item=false;details.add_child(enemy_choice)
	interface_audio.watch(enemy_choice);enemy_choice.item_selected.connect(func(index):board.inspect_enemy(enemy_choice.get_item_metadata(index)))
	var focus_starts: CheckButton
	if game.board_size().x>=34 or game.board_size().y>=24:
		focus_starts=CheckButton.new();focus_starts.name="FormationFocusStarts";focus_starts.text="Focus starting tiles"
		details.add_child(focus_starts);interface_audio.watch(focus_starts)
		focus_starts.toggled.connect(board.set_focus_starts)
	var hazard: CheckButton
	if not board.hazard_text.is_empty():
		hazard=CheckButton.new();hazard.name="FormationHazard"
		hazard.button_pressed=board.show_hazard
		hazard.text=game.Flood.warning_name(game.info())+" · T"+str(game.Flood.due_phase(board.preview_rules))
		hazard.tooltip_text=board.hazard_text
		hazard.clip_text=true
		hazard.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		details.add_child(hazard);interface_audio.watch(hazard)
		hazard.toggled.connect(board.set_hazard_visible)
	var evacuation=game.Evac.active(game)
	var objective_choice: OptionButton
	if not board.objective_labels.is_empty():
		objective_choice=OptionButton.new()
		objective_choice.name="FormationExitChoice" if evacuation else "FormationDispatchChoice"
		objective_choice.clip_text=true;objective_choice.fit_to_longest_item=false
		objective_choice.add_item("Locate an exit…" if evacuation else "Locate dispatch…")
		objective_choice.set_item_metadata(0,Vector2i(-1,-1))
		for tile in board.objective_labels:
			objective_choice.add_item(board.objective_labels[tile])
			objective_choice.set_item_metadata(objective_choice.item_count-1,tile)
		details.add_child(objective_choice);interface_audio.watch(objective_choice)
		objective_choice.item_selected.connect(func(index):
			var tile: Vector2i=objective_choice.get_item_metadata(index)
			if index>0 and focus_starts!=null and not board.map_area.has_point(tile):focus_starts.button_pressed=false
			board.inspect_objective(tile))
	var list=scrolling_column(details);var choices=[]
	var scroll=list.get_parent();scroll.follow_focus=true
	var inspector=preload("res://scripts/formation_inspector.gd").new();list.add_child(inspector);inspector.configure(portraits)
	var slot_list=VBoxContainer.new();list.add_child(slot_list)
	for index in range(board.draft.size()):
		var choice=button_in(slot_list,"",func():board.choose(index));choice.name="FormationChoice"+str(index+1);choices.append(choice)
	var hint=label_in(details,"",16);hint.name="FormationHint";hint.clip_text=true
	hint.autowrap_mode=TextServer.AUTOWRAP_OFF;hint.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	button_in(details,"Restore default positions",board.restore_defaults).name="DefaultFormation"
	var legend_row=HBoxContainer.new();legend_row.add_theme_constant_override("separation",12);frame.add_child(legend_row)
	var objective_key="Teal: exits" if evacuation else "Gold: objective"
	var legend_text="Dark tiles: unscouted · !: threatened start · "+objective_key if board.fog_active else "!: threatened start · "+objective_key+" · Red: inspected / pale red: all foes"
	var legend=label_in(legend_row,legend_text,15,Color("766e5e"));legend.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	legend.name="FormationMapLegend";legend.clip_text=true;legend.autowrap_mode=TextServer.AUTOWRAP_OFF
	var all_reach=CheckButton.new();all_reach.name="FormationAllReach"
	all_reach.text="Scouted reach [R]" if board.fog_active else "All enemy reach [R]"
	legend_row.add_child(all_reach);all_reach.toggled.connect(board.set_all_reach);interface_audio.watch(all_reach)
	var refresh=func():
		if objective_choice!=null and not evacuation:
			var pickup=board.preview_rules.Courier.position(board.preview_rules)
			var occupant=board.preview_rules.at(pickup)
			var pickup_label="Pickup · "+occupant.name if occupant!=null and occupant.team=="player" else "Pickup · Empty"
			objective_choice.set_item_text(1,pickup_label)
			objective_choice.set_item_tooltip(1,"%s at (%d, %d)"%[pickup_label,pickup.x,pickup.y])
		if forward!=null:forward.set_pressed_no_signal(board.forward_deployment)
		if focus_starts!=null:focus_starts.set_pressed_no_signal(board.focus_starts)
		if approach_choice!=null:
			var route=board.preview_rules.deployment_approach().get("token","")
			for index in range(approach_choice.item_count):
				if approach_choice.get_item_metadata(index)==route:approach_choice.select(index);break
		var enemy=board.inspected_unit();var inspecting=not enemy.is_empty()
		var previous_view=inspector.visible
		inspector.visible=inspecting;slot_list.visible=not inspecting
		if inspecting:inspector.inspect(board.preview_rules,enemy)
		legend.text=legend_text
		if not board.opening_moves.is_empty():
			legend.text="Blue: move · Square: site · !: danger"
			if board.show_all_reach:legend.text+=" · Red: enemy reach"
		if hazard!=null and board.show_hazard and not board.hazard_tiles.is_empty():
			legend.text=board.hazard_text
			legend.tooltip_text=board.hazard_text
		else:legend.tooltip_text=""
		if not board.diverted_reserves.is_empty() and (hazard==null or not board.show_hazard):
			legend.text="Amber triangle: changed arrival"
			if not board.opening_moves.is_empty():legend.text+=" · Blue: move · Square: site"
			if board.show_all_reach:legend.text+=" · Red: enemy reach"
		if not board.patrol_stops.is_empty():
			legend.text="Small diamonds mark patrol stops."
			if true in board.patrol_stops.values():legend.text+=" Filled marks the next stop."
		var ids=board.contacts.map(func(contact):return contact.id)
		if ids!=enemy_choice.get_meta("contacts",[]) or enemy_choice.item_count==0:
			enemy_choice.set_meta("contacts",ids)
			enemy_choice.clear()
			var prompt="No foes in starting sight" if ids.is_empty() else "Inspect a scouted enemy…" if board.fog_active else "Inspect an enemy…"
			enemy_choice.add_item(prompt);enemy_choice.set_item_metadata(0,"")
			for contact in board.contacts:
				var caption=contact.name if board.fog_active else contact.name+" / "+game.class_name_for(contact)
				enemy_choice.add_item(caption)
				enemy_choice.set_item_metadata(enemy_choice.item_count-1,contact.id)
		enemy_choice.disabled=ids.is_empty()
		all_reach.disabled=ids.is_empty()
		for index in range(enemy_choice.item_count):
			if enemy_choice.get_item_metadata(index)==board.inspected_id:enemy_choice.select(index)
		for index in range(choices.size()):
			var unit=board.units.get(board.draft[index],{})
			choices[index].text="%d / %s"%[index+1,unit.get("name","Empty")]
			choices[index].tooltip_text=game.class_name_for(unit) if not unit.is_empty() else "An ally can start here."
		hint.text="Choose a blue tile to swap." if inspecting else "Choose another slot to swap." if board.selected>=0 else "Inspect a foe from the list."
		if not inspecting and board.selected<0 and ids.is_empty():hint.text="Swap allies to scout."
		if not board.opening_sites.is_empty():
			var sites=board.opening_sites.values()
			hint.text="In reach · "+", ".join(sites)
			hint.tooltip_text=hint.text
			if sites.size()==2 and " " in sites[0] and sites[0].get_slice(" ",0)==sites[1].get_slice(" ",0):
				var prefix=sites[0].get_slice(" ",0)+" "
				hint.text=sites[0]+" and "+sites[1].trim_prefix(prefix)
			if board.preview_rules.Courier.pending(board.preview_rules) and board.opening_sites.has(board.preview_rules.Courier.position(board.preview_rules)):
				hint.text=board.opening_sites[board.preview_rules.Courier.position(board.preview_rules)]
				hint.tooltip_text=hint.text
		else:hint.tooltip_text=""
		if previous_view!=inspecting:scroll.scroll_vertical=0
	board.changed.connect(refresh);refresh.call()
	var actions=HBoxContainer.new();actions.add_theme_constant_override("separation",12);frame.add_child(actions)
	button_in(actions,"Apply formation",func():
		if game.set_formation_order(board.draft):
			game.forward_deployment=board.forward_deployment
			game.forward_approach_token=board.forward_approach_token
			show_camp();persist_campaign("camp",true,"formation")).name="ApplyFormation"
	button_in(actions,"Cancel",show_camp).name="CancelFormation"

func show_campaign_route(view: String="campaign_route",review_chapter=-1):
	var retreat_view=view=="retreat_route"
	var battle_view=view=="battle_route"
	screen=view
	reset_ui()
	var frame=menu_panel(1320)
	var retreat=game.trials.section_start(game.chapter)
	var campaign_name: String=game.content.get("title","").strip_edges()
	var atlas_name="THE MARCH OF THE STANDARD" if campaign_name.is_empty() else "ATLAS / "+campaign_name.to_upper()
	campaign_heading(frame,"WITHDRAWAL ROUTE" if retreat_view else atlas_name,30).name="RouteCampaignName"
	var route_intro="Select a reached destination to review its chapter."
	if retreat_view:
		var rally=game.content.chapters[retreat]
		var destination=rally.place if not rally.place.is_empty() else rally.title
		route_intro="Regroup at %s in Chapter %02d."%[destination,retreat+1]
	elif battle_view:route_intro="Review reached chapter briefings or compare the atlas with the current battle grid."
	label_in(frame,route_intro,16)
	var row=HBoxContainer.new();row.add_theme_constant_override("separation",20);row.size_flags_vertical=Control.SIZE_EXPAND_FILL;frame.add_child(row)
	var route=preload("res://scripts/campaign_route.gd").new();route.name="CampaignRoute";row.add_child(route)
	var sectioned=game.permadeath and game.trials.flags.section_restarts
	var rallies=game.trials.section_starts if sectioned else PackedInt32Array()
	route.show_retreat_path=retreat_view
	route.configure(game.content.chapters,game.chapter,game.completed,rallies,retreat,game.content.get("route_atlas"),game.Forks.local_fronts(game))
	if battle_view:route.set_survey_size(game.board_size())
	for marker in route.markers:interface_audio.watch(marker)
	var details=VBoxContainer.new();details.custom_minimum_size.x=260;row.add_child(details)
	var progress=label_in(details,"",16,GOLD)
	var title=label_in(details,"",28)
	var location=HBoxContainer.new();location.add_theme_constant_override("separation",8);details.add_child(location)
	var place=label_in(location,"",17,GOLD);place.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var survey=label_in(location,"",15,Color("766e5e"));survey.name="RouteSurveyMark"
	survey.autowrap_mode=TextServer.AUTOWRAP_OFF
	survey.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	var section_label=label_in(details,"",15,GOLD);section_label.name="RouteSection";section_label.visible=sectioned
	var chapter_choice=OptionButton.new()
	chapter_choice.name="ReachedChapters"
	chapter_choice.tooltip_text="Review a reached chapter"
	chapter_choice.fit_to_longest_item=false;chapter_choice.clip_text=true
	chapter_choice.custom_minimum_size.y=42
	chapter_choice.visible=route.crowded
	for index in (game.content.chapters.size() if game.completed else game.chapter+1):
		var entry=game.content.chapters[index]
		chapter_choice.add_item("%02d · %s"%[index+1,entry.title])
	details.add_child(chapter_choice);interface_audio.watch(chapter_choice)
	chapter_choice.item_selected.connect(route.select_chapter)
	route.seal_spacing_changed.connect(func(crowded):
		if not crowded and chapter_choice.has_focus():route.markers[route.selected].grab_focus()
		chapter_choice.visible=crowded)
	var reading=scrolling_column(details)
	var objective=label_in(reading,"",17,GOLD);objective.name="RouteObjective"
	var aftermath_heading=label_in(reading,"After the battle",17,GOLD)
	var aftermath=label_in(reading,"",19);aftermath.name="RouteAftermath"
	aftermath.add_theme_font_override("font",InterfaceSkin.reading_font())
	var revisit=button_in(reading,"Revisit closing scene",func():
		var index=route.selected
		var lines=game.Outcomes.lines(story,index,"closing",game.story_seen)
		var losses=game.roster.filter(func(recruit):return recruit.get("fallen",false) and recruit.fallen_chapter<=index).map(func(recruit):return recruit.id)
		show_dialogue(lines,func():show_campaign_route(view,index),"closing",index,false,-1,losses))
	revisit.name="RouteRevisitClosing"
	var briefing=label_in(reading,"",20)
	var note_heading=label_in(reading,"Survey note",16,GOLD)
	var note=label_in(reading,"",17);note.name="RouteNote"
	var memorial=label_in(reading,"",16,Color("766e5e"));memorial.name="RouteMemorial"
	var chapter_losses={}
	for recruit in game.roster:
		if not recruit.get("fallen",false):continue
		var lost_at=int(recruit.fallen_chapter)
		if not chapter_losses.has(lost_at):chapter_losses[lost_at]=[]
		chapter_losses[lost_at].append(recruit.name)
	var tactics_text=label_in(reading,"",17,Color("766e5e"))
	var refresh=func(index):
		var chapter=game.content.chapters[index]
		var state="COMPLETED" if index<game.chapter or game.completed else "CURRENT"
		if index in route.local_fronts:state="LOCAL CREWS"
		if retreat_view and index==retreat:state="RALLY DESTINATION"
		progress.text="CHAPTER %02d / %02d · %s"%[index+1,game.content.chapters.size(),state]
		var cleared=view=="campaign_route" and state=="COMPLETED"
		aftermath.text=chapter.outro if cleared else ""
		aftermath.visible=not aftermath.text.strip_edges().is_empty();aftermath_heading.visible=aftermath.visible
		revisit.visible=cleared and index<story.chapters.size() and not game.Outcomes.lines(story,index,"closing",game.story_seen).is_empty()
		title.text=chapter.title;place.text=chapter.place.to_upper()
		survey.text=ValleyBattle.survey_mark(route.survey_cells[index])
		var start=game.trials.section_start(index)
		var last=game.trials.section_end(index,game.content.chapters.size())
		section_label.text="SECTION %d · CHAPTERS %02d–%02d"%[game.trials.section_index(index)+1,start+1,last+1]
		briefing.text=chapter.intro;tactics_text.text=mission_brief(chapter)
		note.text=chapter.get("route_note","")
		note.visible=not note.text.is_empty();note_heading.visible=note.visible
		memorial.visible=chapter_losses.has(index)
		memorial.text="Fallen here · "+", ".join(chapter_losses[index]) if memorial.visible else ""
		objective.text="OBJECTIVE / "+objective_text(chapter)
		chapter_choice.select(index)
		reading.get_parent().scroll_vertical=0
	var initial=retreat if retreat_view else game.chapter
	if battle_view and cursor_visible:
		var inspected=route.survey_cells.find(cursor_tile)
		if inspected>=0 and inspected<=game.chapter:initial=inspected
	if review_chapter>=0:initial=review_chapter
	route.chapter_selected.connect(refresh);route.select_chapter(initial)
	if review_chapter>=0 and revisit.visible:revisit.grab_focus()
	var route_hint="Numbered seals mark the road traveled. The standard marks your company’s current chapter."
	if sectioned:route_hint="Diamonds mark section starts."+(" The chronicle is complete." if game.completed else " Your current retreat point is Chapter %02d."%(retreat+1))
	if retreat_view:route_hint="Arrows point back to the rally. The gold diamond marks the destination."
	if not battle_view:
		var legend=label_in(frame,route_hint,15,Color("766e5e"));legend.name="RouteLegend"
	if retreat_view:button_in(frame,"Return to result",close_retreat_route).grab_focus()
	elif battle_view:
		var inspection=label_in(frame,"",16,GOLD);inspection.name="BattleRouteTileSummary";inspection.hide()
		route.battle_tile_selected.connect(func(tile):
			var path=game.movement_path(selected,tile) if selection_can_move() else []
			route.set_battle_path(path)
			var threats=int(route.battle_enemy_reach.get(tile,0)) if atlas_reach_enabled else -1
			inspection.text=battle_atlas_tile_summary(tile,path,threats))
		route.chapter_selected.connect(func(chapter):route.select_battle_tile(route.survey_cells[chapter]))
		route.select_battle_tile(route.survey_cells[route.selected])
		var counter_key="Blue squares mark the company. Red diamonds mark enemies. Crosses mark downed allies."
		var reach_key="Red shading marks tiles enemies can attack."
		var key=label_in(frame,"",15,Color("766e5e"))
		key.name="BattleRouteKey";key.hide()
		var display_options=HBoxContainer.new();display_options.add_theme_constant_override("separation",8);frame.add_child(display_options)
		var grid=CheckButton.new();grid.text="Show battle grid";grid.name="BattleRouteGrid";display_options.add_child(grid)
		grid.tooltip_text="Show the tactical tiles and inspect them with the pointer or arrow keys."
		var company=CheckButton.new();company.text="Show units";company.name="BattleRouteUnits";display_options.add_child(company)
		company.tooltip_text="Mark standing and downed units and show who holds each standard."
		var reach=CheckButton.new();reach.text="Show enemy reach";reach.name="BattleRouteReach";display_options.add_child(reach)
		reach.tooltip_text="Show where enemies can move and then attack from their current positions."
		grid.set_pressed_no_signal(atlas_grid_enabled)
		company.set_pressed_no_signal(atlas_units_enabled)
		reach.set_pressed_no_signal(atlas_reach_enabled)
		var enemy_reach={}
		var update_layers=func(_pressed: bool):
			atlas_grid_enabled=grid.button_pressed
			atlas_units_enabled=company.button_pressed
			atlas_reach_enabled=reach.button_pressed
			route.set_war_table_overlay(game.info() if atlas_grid_enabled else {},game.board_size())
			if atlas_units_enabled:
				var positions=game.occupied_tiles()
				if game.Fog.active(game):
					var seen=game.Fog.sight(game)
					for tile in positions.keys():
						if not seen.has(tile):positions.erase(tile)
				route.set_battle_positions(positions,game.mission_tiles(),game.local_companies())
			else:route.set_battle_positions({},[])
			if atlas_reach_enabled and not enemy_reach.has("tiles"):
				enemy_reach.tiles=tracked_threats.coverage(game,tactics,true,null).counts
			route.set_battle_enemy_reach(enemy_reach.get("tiles",{}) if atlas_reach_enabled else {})
			var legend=PackedStringArray()
			if atlas_units_enabled:legend.append(counter_key)
			if atlas_reach_enabled:legend.append(reach_key)
			key.text=" ".join(legend)
			key.visible=not legend.is_empty()
			inspection.visible=atlas_grid_enabled or atlas_units_enabled or atlas_reach_enabled
			route.enable_battle_tile_picker(inspection.visible)
			route.select_battle_tile(route.battle_tile)
		grid.toggled.connect(update_layers)
		company.toggled.connect(update_layers)
		reach.toggled.connect(update_layers)
		interface_audio.watch(grid)
		interface_audio.watch(company)
		interface_audio.watch(reach)
		update_layers.call(false)
		var actions=HBoxContainer.new();actions.add_theme_constant_override("separation",8);frame.add_child(actions)
		var inspect=button_in(actions,"Inspect selected tile",func():
			var tile=route.battle_tile
			close_battle_route();focus_map_point(tile))
		inspect.name="BattleRouteInspect";inspect.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		var replay=button_in(actions,"Replay reveal",replay_valley_reveal)
		replay.name="BattleRouteReplay";replay.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		var back=button_in(actions,"Return to battle",close_battle_route)
		back.name="BattleRouteReturn";back.size_flags_horizontal=Control.SIZE_EXPAND_FILL;back.grab_focus()
	else:
		if game.chapter>=10 and campaign_preview.is_empty():add_valley_route_action(frame)
		button_in(frame,"Return to war council",show_camp)
	var fit_route=func():
		var compact=ui.size.x<960
		details.custom_minimum_size.x=212 if compact else 260
		row.add_theme_constant_override("separation",16 if compact else 20)
	ui.resized.connect(fit_route)
	fit_route.call()

func battle_atlas_tile_summary(tile: Vector2i,path: Array,threats: int=-1) -> String:
	if not game.Fog.known(game,tile):return game.terrain_profile(tile).name+" · Unscouted"
	var parts=PackedStringArray([ValleyBattle.survey_mark(tile),game.terrain_profile(tile).name])
	for unit in game.occupants(tile):
		if game.DeathDoor.downed(unit):
			parts.append("%s (downed, %d %s left)"%[unit.name,unit.bleed_turns,"phase" if unit.bleed_turns==1 else "phases"])
			continue
		var health="%s %d/%d HP"%[unit.name,unit.hp,unit.max_hp]
		var passenger=game.DeathDoor.passenger(game,unit)
		if passenger!=null:health+=(", paired with " if passenger.get("paired",false) else ", carrying ")+passenger.name
		parts.append(health)
	if game.is_defense_tile(tile):parts.append(TerrainCard.DEFENSE_STATUS[ValleyBattle.standard_claim(game.at(tile))])
	elif tile in game.capture_tiles():parts.append(TerrainCard.standard_text(game,tile))
	var order=ValleyBattle.Orders.tile_caption(game,tile)
	if not order.is_empty():parts.append(order)
	if threats==0:parts.append("Outside enemy reach")
	elif threats==1:parts.append("1 enemy can attack here")
	elif threats>1:parts.append("%d enemies can attack here"%threats)
	if path.size()>1:
		parts.append("%s uses %d of %d movement"%[selected.name,game.path_cost(selected,path),game.movement_allowance(selected)])
	return " · ".join(parts)

func mission_brief(chapter: Dictionary) -> String:
	var brief=chapter.get("tactical_brief","")
	var opening_signals=game.Fog.signals_ready_at_deployment(game,chapter)
	if not opening_signals.is_empty():
		var names=opening_signals.map(func(site):return str(site.id).replace("_"," ").capitalize())
		brief="Lit at deployment · "+", ".join(names)+"\n"+brief
	if game.trials.flags.courier and chapter.has("dispatch"):
		var pickup=game.Courier.pickup(chapter)
		var station=chapter.dispatch.destination
		var orders="Collect %s at (%d, %d). Carry it to (%d, %d), or spend an action to pass it to an adjacent ally. A fallen courier drops it."%[chapter.dispatch.name,pickup.x,pickup.y,station[0],station[1]]
		if game.Courier.required(chapter):return orders
		brief+=" Optional dispatch. "+orders
	if game.GearDrops.enabled(game) and game.GearDrops.has_carriers(chapter):
		brief+=" Marked foes carry spare equipment. Defeat them before victory to bring it back to the convoy."
	if game.trials.flags.fog and game.trials.flags.contested_signals and not game.Fog.contestable_sites(chapter).is_empty():
		brief+=" Guard contestable lamps. Enemy pursuers can darken them."
	if not game.Ferries.available_sites(game,chapter).is_empty():
		brief+=" Use a marked berth to cross or call the ferry. The trip costs one action."
	if game.trials.flags.engine_anchors and not game.Anchors.sites(chapter).is_empty():
		brief+=" A unit can spend its action at an amber collar to release an engine anchor."
		if chapter.has("anchor_network") and chapter==game.info():
			var feeds=game.Anchors.state(game)
			brief+=" Active anchors add %d attack to the keeper’s magic."%(feeds.live*game.Anchors.MIGHT)
	var reserve=game.Forks.intercepted(game.content.chapters,int(chapter.get("id",0)),game.story_seen)
	if not reserve.is_empty():brief+=" Your march cut off the "+reserve+" before this battle."
	if game.trials.flags.reedwings:
		var patrols=chapter.enemies.duplicate()
		if game.trials.flags.hard_campaign:patrols.append_array(chapter.get("hard_enemies",[]))
		var wings=patrols.filter(func(entry):return entry.get("wing_mount",false))
		if not wings.is_empty():
			brief+=" Reedwing patrol: "+", ".join(wings.map(func(entry):return entry.get("name","Rider")))+". Their mounts can cross open water. Bows are effective."
	if game.Flood.enabled(game,chapter):
		var flood=chapter.flood
		var warning=game.Flood.warning_name(chapter)
		brief+=" %s hits marked tiles after enemy phase %d and every %d phases thereafter for up to %d HP."%[warning,game.Flood.first_phase(game,chapter),flood.interval,flood.damage]
		var stop=game.Flood.stop_position(chapter)
		if stop.x>=0:brief+=" Complete the tile event at (%d, %d) to stop it."%[stop.x,stop.y]
	if game.trials.flags.high_ground and not chapter.get("ridges",[]).is_empty():
		brief+=" Raised terraces favor downhill attacks. Check the forecast before attacking from the road below."
	if game.trials.flags.surrender and game.Surrender.truce_ready(chapter,game.story_seen):
		brief+=" Hold every standard, then send an ally beside the commander to offer a ceasefire. The remaining troops will still contest the standards."
	return brief

func objective_text(chapter: Dictionary={}) -> String:
	if chapter.is_empty():chapter=game.info()
	if chapter.has("exits") and (game.trials.flags.evacuation or (chapter==game.info() and game.Evac.active(game))):return "Withdraw the company through a marked exit"
	if game.trials.flags.courier and game.Courier.required(chapter):
		return "Recover "+chapter.dispatch.name+" and deliver it to the receiving station"
	match chapter.objective:
		"rout":return "Defeat every enemy"
		"seize":
			var required=Rules.standard_tiles(chapter).size()
			var defense=Rules.standard_defense_length(chapter)
			var leader_seizes=game.commander_standard_active() if screen=="battle" and chapter==game.info() else game.commander_standard(chapter)
			if leader_seizes:
				var order="%s must hold the primary standard"%game.leader_name()
				if required>1:order+=" · company holds all %d"%required
				if defense>1:order+=" for %d enemy phases"%defense
				elif defense==1:order+=" through enemy phase"
				return order
			if defense>0:
				var objective="Hold the standard" if required==1 else "Hold all %d standards"%required
				return objective+(" through an enemy phase" if defense==1 else " for %d enemy phases"%defense)
			if required>1:return "Hold all %d standards with standing allies"%required
			return "Occupy the golden standard with any standing ally"
		"survive":
			if game.trials.flags.fog and not Rules.Fog.relay_sites(chapter).is_empty():
				return "Light all relay signals, survive %d enemy phases, or defeat every enemy"%chapter.turn_limit
			return "Survive %d enemy phases or defeat every enemy"%chapter.turn_limit
		"defend":
			if not Rules.Readings.stations(chapter).is_empty():
				return "Defend for %d phases, defeat every enemy, or visit each lectern and end an enemy phase with an ally holding the defense tile."%chapter.turn_limit
			return "Keep enemies off the marked position for %d enemy phase%s or defeat every enemy"%[chapter.turn_limit,"" if chapter.turn_limit==1 else "s"]
		"boss":
			var commanders=Rules.commander_count(chapter)
			if commanders==2:return "Defeat both commanders"
			if commanders>2:return "Defeat all %d commanders"%commanders
			return "Defeat "+chapter.boss
		_:return "Defeat "+chapter.boss

func battle_objective_text(presentation_sight=null) -> String:
	if game.Withdrawal.pending(game) and game.Withdrawal.order(game).get("failure",false):
		return "Intercept %s · %s"%[game.Withdrawal.commander(game).name,game.Withdrawal.order(game).name]
	if game.Evac.active(game):return "Withdraw the company · %d off the road"%game.evacuated.size()
	if game.dispatch_is_objective():
		if game.dispatch.has("carrier"):
			var tile=game.Courier.destination(game)
			var holder=game.units.filter(func(unit):return game.Courier.carrying(game,unit))
			if not holder.is_empty():return "%s · Deliver to (%d, %d)"%[holder[0].name,tile.x,tile.y]
		if game.dispatch.has("ground"):return "Recover the dropped "+game.info().dispatch.name
		return "Collect "+game.info().dispatch.name
	match game.info().objective:
		"rout":
			if game.Fog.active(game):return "Defeat every enemy · %d in sight"%game.Fog.enemies(game,presentation_sight).size()
			var standing=game.living("enemy").size()
			if standing==0 and game.enemy_waves.any(game.reserve_alerted):return "Defeat every enemy · Reinforcements expected"
			return "Defeat every enemy · %d remaining"%standing
		"survive":
			var status="Survive · %d/%d enemy phases"%[clampi(game.turn-1,0,game.info().turn_limit),game.info().turn_limit]
			var relay=game.Fog.relay_sites(game.info()) if game.Fog.active(game) else []
			if not relay.is_empty():return status+" · Relay %d/%d lit"%[game.Fog.relay_progress(game,relay),relay.size()]
			return status+" · or defeat every enemy"
		"defend":
			var status="Defend the position · %d/%d phases"%[clampi(game.turn-1,0,game.info().turn_limit),game.info().turn_limit]
			if game.Readings.holding(game) and not game.Civilians.outside_shelter(game).is_empty():
				return "Cover the escort · %d/%d phases"%[clampi(game.turn-1,0,game.info().turn_limit),game.info().turn_limit]
			var sites=Rules.Readings.stations(game.info())
			if sites.is_empty():return status
			var heard=Rules.Readings.heard(game,sites)
			if heard==sites.size():return "All readings heard · Hold the defense tile at the end of enemy phase"
			return status+" · Readings %d/%d"%[heard,sites.size()]
		"seize":
			var points=game.capture_tiles()
			var held=points.filter(game.ally_holds_standard).size()
			var local_count=points.filter(func(point):return game.standard_claim(point)=="local").size()
			var aid=" · %d local"%local_count if local_count>0 else ""
			if game.commander_standard_active() and not game.ally_holds_standard(game.objective_position()):aid+=" · %s to primary"%game.leader_name()
			var defense=Rules.standard_defense_length(game.info())
			if defense>0:
				var defending=game.phase=="enemy" and game.standard_hold_turn==game.turn and held==points.size()
				if defense>1:
					var status="%d/%d standards%s · %d/%d phases"%[held,points.size(),aid,game.standard_defense_count,defense]
					if defending:status+=" · Defending"
					return status
				var status="Defending" if defending else "Hold through enemy phase"
				return "%d/%d held%s · %s"%[held,points.size(),aid,status]
			if points.size()>1:return "%d/%d standards held%s"%[held,points.size(),aid]
			return objective_text()
		"boss":
			if game.multi_commander_objective():return objective_text()+" · %d remaining"%game.standing_commanders().size()
			return objective_text()
		_:return objective_text()

func deploy_company():
	game.start_battle();make_map();show_battle();busy=true;update_side();persist_campaign("battle")
	if game.info().get("presentation","")=="valley_table":await reveal_valley_battle()
	frame_opening_map()
	await announce_chapter()
	await announce_phase("player")
	await present_phase_scenes()
	refit_home_after_resize()
	busy=false;update_side()

func reveal_valley_battle(follow_home=true):
	if follow_home:refit_home_after_resize()
	valley_reveal_skip=false;valley_reveal_active=true
	ui.hide();markers.hide()
	var hint=valley_transition_hint()
	var cue=func(event):
		if event=="paper":play_sfx("valley-unroll")
		else:travel_audio.step("=","",0)
	var refresh_home: Callable=map_camera if follow_home else Callable()
	await ValleyBattle.play_reveal(map_navigation,game,world,unit_nodes.values(),hint,func():return valley_reveal_skip,cue,refresh_home)
	canvas.remove_child(hint);hint.queue_free()
	ui.show();markers.show()
	valley_reveal_active=false

func replay_valley_reveal():
	if screen!="battle_route" or busy:return
	var ink=ValleyBattle.grid_material(world)
	var before=ink.get_shader_parameter("front")
	busy=true
	await reveal_valley_battle(map_navigation.at_home())
	ink.set_shader_parameter("front",before)
	busy=false
	close_battle_route()

func valley_transition_hint() -> Label:
	var help="Click or press Tab to continue"
	if screen=="editor_reveal_preview":help+=" · Esc to return to editor"
	var hint=label_in(canvas,help,16,Color("fff1d5"))
	hint.name="ValleyRevealHint"
	hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	hint.offset_top=-48;hint.offset_bottom=-16
	hint.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_color_override("font_outline_color",Color("25313a"))
	hint.add_theme_constant_override("outline_size",5)
	return hint

func announce_chapter():
	chapter_card_skip=false;chapter_card_active=true
	var card=preload("res://scripts/chapter_card.gd").new()
	var horizon=environment.sky.sky_material.sky_horizon_color
	var info=game.info()
	var cover=DialogueBackdrop.location_texture(info,game.chapter,"opening") if info.get("field_setting","")==scenery.Storybook.SETTING else null
	card.configure(ui,game.chapter,info.title,info.place,horizon,cover)
	await card.play(func():return chapter_card_skip,play_sfx.bind("folio-fold"))
	ui.remove_child(card);card.queue_free();chapter_card_active=false

func announce_phase(side: String):
	phase_skip=false;phase_banner_active=true;play_sfx("phase")
	var folio=game.info().get("field_setting","")==scenery.Storybook.SETTING
	var banner=PhaseBanner.new();banner.configure(ui,side,game.turn,folio)
	await banner.play(func():return phase_skip)
	ui.remove_child(banner);banner.queue_free();phase_banner_active=false

func present_phase_scenes() -> bool:
	for scene in game.pending_phase_scenes():
		if not await present_battle_scene(scene,game.phase_scene_token(scene),"phase_scene"):return false
	return true

func present_site_scenes() -> bool:
	var scenes=game.pending_site_scenes()
	if scenes.is_empty() or game.result()=="defeat":return true
	busy=true
	for scene in scenes:
		if not game.unread_site_scene(scene) or game.site_visitor(scene)==null:continue
		if not await present_battle_scene(scene,game.site_scene_token(scene),"site_scene",true):return false
	busy=false;update_side()
	return true

func present_battle_scene(scene: Dictionary,token: String,reason: String,site=false) -> bool:
	var relighting=site and scene.get("signal_light",false) and game.Fog.signal_snuffed(game,scene)
	var lines=game.site_scene_lines(scene) if site else scene.lines
	if not relighting and not lines.is_empty():
		var finished=[false]
		var revisit=int(scene.get("revisit_chapter",-1)) if site else -1
		var waiting=game.AllyReserves.pending(game).map(func(entry):return entry.recruit.id)
		if site:
			var visitor=game.site_visitor(scene)
			if visitor!=null:lines=StorySurvivors.with_visitor(lines,visitor.name)
		show_dialogue(lines,func():finished[0]=true,"opening",game.chapter,true,revisit,waiting)
		if not site and not scene.get("weather","").is_empty():field_audio.select(tactical_field_ambience())
		while not finished[0]:await get_tree().process_frame
	var effects={}
	var before_sight={}
	var side_gate: Node3D
	var blot_ink=false
	var opened_armories=[]
	if site:
		if scene.get("signal_light",false):
			before_sight=game.Fog.sight(game)
			if game.Fog.active(game):await present_signal_fixture(game.Winch.point(scene.position))
		opened_armories=game.Armory.revealed_by(game,scene)
		effects=game.complete_site_scene(scene)
		if game.site_scene_seen(scene):
			for armory in opened_armories:game.Armory.fixture(scenery,world,game,armory)
		else:opened_armories.clear()
		if effects.has("opened"):side_gate=scenery.CharterSteps.passage_node(world,scene)
		if effects.has("lit"):rebuild_terrain_map(true)
		elif effects.has("opened") and side_gate==null:make_map(false)
		if scene.has("supply_post"):game.SupplyPosts.refresh(world,game)
		if scene.has("reading"):scenery.ReadingDesks.refresh(world,game,scene)
		if scene.id==game.Flood.stop_scene(game.info()):
			if game.Flood.is_steam(game.info()):scenery.refresh_bleeder(world,game)
			elif game.Flood.is_ink(game.info()):
				blot_ink=effects.get("diverted",false)
				if not blot_ink:scenery.Storybook.refresh_tide_control(world,game)
			elif scene.id=="tail_brake":scenery.CharterLandscape.refresh_brake(world,game)
			else:scenery.AqueductReservoir.refresh_sluice(world,game)
		if game.info().get("field_setting","")=="print_room":scenery.Workrooms.refresh_proof(world,game,scene)
		if scene.has("stop_reserve"):
			scenery.UnlockedMill.refresh(world,game,scene)
			if scene.id=="kiln_lamp":scenery.GreywoodShelter.refresh_lamp(world)
			if scene.id=="mole_watch_signal":scenery.HarborCoast.refresh_mole(world,game,scene)
			if game.info().get("field_setting","")=="charter_steps":scenery.CharterSteps.refresh_registry(world,game,scene)
			if game.info().get("field_setting","")=="print_room":scenery.Workrooms.refresh_roll(world,game,scene)
			scenery.KingsroadHoist.turn_register(world,scene.id)
	else:game.story_seen.append(token)
	show_battle()
	var saved=persist_campaign("battle",true,reason)
	if site and scene.has("shared_order") and effects.has("intercepted") and (saved or not game.action_saves):
		await ValleyBattle.Orders.land_cart(world,scene)
	if side_gate!=null:
		if saved or not game.action_saves:
			play_sfx("guard");await scenery.CharterSteps.swing_open(side_gate)
		rebuild_terrain_map(effects.has("lit"));show_battle()
	if blot_ink:
		if saved or not game.action_saves:
			var fold=scenery.Storybook.close_tide_control(world)
			if fold!=null:
				skip_combat=false;play_sfx("folio-fold")
				await combat_wait(fold)
				skip_combat=false
		scenery.Storybook.refresh_tide_control(world,game)
	if effects.get("sheltered_crosswind",false):
		var windbreak=world.get_node_or_null("WindbreakFixture")
		if windbreak!=null:
			if windbreak.visible and (saved or not game.action_saves):
				skip_combat=false;play_sfx("guard")
				battle_hint.text="Tab · Skip windbreak";arrange_battle_hint()
				await combat_wait(windbreak.raise_canvas())
				skip_combat=false
			windbreak.set_height(1.0)
	if not saved and game.action_saves:
		busy=false;update_side();return false
	var notices=PackedStringArray()
	if effects.has("opened"):
		var point=effects.opened
		notices.append(("Footbridge lowered" if game.info().map[int(point[1])][int(point[0])]=="~" else "Gate open")+" at (%d, %d)."%point)
	if effects.has("lit"):
		var archive=game.info().get("field_setting","")=="print_room"
		if archive:notices.append("Shutter lamp reopened." if effects.has("relit") else "Shutter lamp opened.")
		else:notices.append("Signal relit." if effects.has("relit") else "Signal lit.")
	if effects.has("diverted"):
		if game.Flood.is_ink(game.info()):notices.append("The blotting fold catches the ink. The landings stay dry.")
		else:notices.append("Pressure released. The vent tiles are safe." if game.Flood.is_steam(game.info()) else "Water diverted. The marked tiles will stay dry.")
	if effects.get("sheltered_crosswind",false):notices.append("Windbreak raised. Reedwings can use the sheltered water.")
	if effects.has("intercepted"):notices.append(effects.intercepted+" cannot reach this battle.")
	if effects.has("blockaded"):notices.append("The crossing is closed to ground units on both sides.")
	if effects.has("resupplied"):notices.append(effects.resupplied+" replenished their field tonics.")
	if effects.has("recruited"):notices.append(effects.recruited+" joined the company.")
	if effects.has("reserve_warning"):notices.append(effects.reserve_warning+".")
	if site and game.trials.flags.engineering and game.Winch.reveals_ink(game.info(),scene):
		notices.append("The clue uncovers an ink well.")
	for armory in opened_armories:notices.append("%s revealed."%armory.armory.name)
	if site and scene.has("supply_post") and game.SupplyPosts.state(game,scene)=="secured":notices.append("Secured %s."%scene.supply_post.name)
	if effects.has("lit"):show_scouting_feedback(before_sight," ".join(notices))
	elif not notices.is_empty():show_notice(" ".join(notices))
	return true

func present_signal_fixture(point: Vector2i):
	var setting=game.info().get("field_setting","")
	var lamp: Node3D
	if setting==scenery.Storybook.SETTING:lamp=scenery.Storybook.signal_lamp(world,point)
	elif setting=="print_room":lamp=world.get_meta("archive_lamps",{}).get(point)
	if lamp==null:return
	show_battle()
	play_sfx("guard");skip_combat=false
	var motion=scenery.Workrooms.open_archive_lamp(lamp) if setting=="print_room" else scenery.Storybook.open_signal_lamp(lamp)
	while motion.is_running():
		if skip_combat:motion.kill();break
		await get_tree().process_frame
	skip_combat=false

func show_battle(presentation_sight=null):
	sync_field_weather()
	prefetch_battle_models()
	screen="battle";reset_ui()
	refit_home_after_resize()
	battle_header=BattleHeader.new()
	battle_header.configure(ui,"%02d  ·  %s"%[game.chapter+1,game.info().title],battle_objective_text(presentation_sight),objective_text())
	objective_label=battle_header.objective;status=battle_header.status
	var panel=PanelContainer.new();panel.name="TacticalCommandPlate";panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT);panel.offset_left=-325;panel.offset_right=-22;panel.offset_top=118;panel.offset_bottom=118;panel.custom_minimum_size.x=303;ui.add_child(panel)
	side=VBoxContainer.new();side.add_theme_constant_override("separation",5);panel.add_child(side)
	panel.resized.connect(arrange_battle_hint)
	var bottom=PanelContainer.new();bottom.name="BattleHelp";ui.add_child(bottom)
	bottom.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	bottom.offset_left=22;bottom.offset_right=480;bottom.offset_top=-64;bottom.offset_bottom=-22
	bottom.add_theme_stylebox_override("panel",InterfaceSkin.plate(InterfaceSkin.BUTTONS.TitleAction[0],14,15,8))
	battle_hint=label_in(bottom,"",14,Color("eddfbd"))
	battle_hint.autowrap_mode=TextServer.AUTOWRAP_OFF;battle_hint.text_overrun_behavior=TextServer.OVERRUN_TRIM_WORD_ELLIPSIS
	terrain_card=TerrainCard.new();terrain_card.configure(ui)
	var crossings=ValleyBattle.crossing_landmarks(game)
	terrain_card.crossing_names=crossings.names
	if game.info().get("presentation","")=="valley_table":
		terrain_card.show_survey=true
		terrain_card.places=ValleyBattle.reached_places(game.content.chapters,game.chapter,game.board_size())
		for tile in crossings.landmarks:
			var found: Array=terrain_card.places.get(tile,[])
			for title in crossings.landmarks[tile]:
				if title not in found:found.append(title)
			terrain_card.places[tile]=found
	var inspected=game.pos(selected) if selected!=null else game.pos(game.living("player")[0]) if not game.living("player").is_empty() else Vector2i.ZERO
	terrain_card.inspect(game,cursor_tile if cursor_visible else inspected,selected)
	if field_map_enabled:add_field_map()
	ui.resized.connect(arrange_battle_side)
	update_side(presentation_sight);highlight(presentation_sight)
	if presentation_sight!=null:
		panel.hide();terrain_card.hide()

func update_battle_phase_plate():
	var phase_text="TURN %d  /  %s"%[game.turn,"LOCAL ALLIES" if game.phase==game.Watch.TEAM else game.phase.to_upper()]
	var weather=game.Snow.headline(game)
	if weather.is_empty():weather=game.Rain.headline(game)
	if weather.is_empty():weather=game.Crosswinds.headline(game)
	var nightfall=game.Fog.nightfall_turn(game)
	if nightfall>0 and (weather.is_empty() or game.turn==nightfall):
		weather="Nightfall" if game.turn>=nightfall else "Nightfall on turn %d"%nightfall
	if not weather.is_empty():phase_text+="\n"+weather.to_upper()
	var notices=[]
	if debug_session.active:notices.append("DEBUG")
	if save_failed:notices.append("SAVE FAILED")
	if not notices.is_empty():phase_text+="\n"+" · ".join(notices)
	battle_header.set_phase(phase_text,game.phase=="enemy",save_failed)

func update_side(presentation_sight=null):
	clear_enemy_order_preview()
	if presentation_sight==null and screen=="battle" and is_instance_valid(terrain_card):terrain_card.inspect(game,terrain_card.tile,selected)
	if is_instance_valid(objective_label):objective_label.text=battle_objective_text(presentation_sight)
	tracked_threats.prune(game)
	battle_orders_focused=false
	var had_forecast=is_instance_valid(forecast_panel)
	if had_forecast:ui.remove_child(forecast_panel);forecast_panel.queue_free()
	forecast_panel=null
	for n in side.get_children():side.remove_child(n);n.queue_free()
	update_battle_phase_plate()
	var patients=downed_allies()
	if selected!=null:
		var paper=game.Paper.is_runner(selected)
		var local_company=selected.team==game.Watch.TEAM
		var identity=HBoxContainer.new();identity.add_theme_constant_override("separation",8);side.add_child(identity)
		var portrait=TextureRect.new();portrait.name="UnitPortrait";portrait.texture=portraits.get_unit_portrait(selected);portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;portrait.flip_h=selected.team=="enemy"
		if paper and unit_nodes.has(selected.id):portrait.texture=unit_nodes[selected.id].sprite.texture
		elif portrait.texture==null:portrait.texture=map_catalog.preview_sprite(selected)
		portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;portrait.custom_minimum_size=Vector2(90,100);identity.add_child(portrait)
		var details=VBoxContainer.new();details.size_flags_horizontal=Control.SIZE_EXPAND_FILL;identity.add_child(details)
		var unit_name=label_in(details,selected.name,24 if local_company else 27,GOLD)
		var name_font=InterfaceSkin.display()
		unit_name.name="SelectedUnitName";unit_name.add_theme_font_override("font",name_font)
		if not local_company:
			unit_name.autowrap_mode=TextServer.AUTOWRAP_OFF;unit_name.text_overrun_behavior=TextServer.OVERRUN_TRIM_WORD_ELLIPSIS
			unit_name.resized.connect(func():
				var font_size=27
				while font_size>20 and name_font.get_string_size(unit_name.text,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x>unit_name.size.x:font_size-=1
				if font_size!=unit_name.get_theme_font_size("font_size"):unit_name.add_theme_font_size_override("font_size",font_size))
		unit_name.tooltip_text=selected.name;unit_name.mouse_filter=Control.MOUSE_FILTER_PASS
		label_in(details,("Folded scout" if paper else game.class_name_for(selected))+(" · Commander" if selected.get("boss",false) and selected.team=="enemy" else ""),16)
		if local_company:label_in(side,"Local company · Defends its post",16,Color("35655b")).name="LocalWatchIdentity"
		if game.trials.flags.skill_assignment:
			var prepared=skill_names(selected)
			if not prepared.is_empty():label_in(side,"Skills · "+", ".join(prepared),16,GOLD)
		if game.trials.flags.family_traditions and selected.has("inheritance") and game.Skills.eligible(selected,selected.inheritance.skill):
			label_in(side,"Inherited · "+game.Skills.BOOK[selected.inheritance.skill].name,16,GOLD)
		var bond_rank=game.supports.nearby_rank(game,selected)
		if not paper:label_in(details,("Lv %d / MAX"%selected.level if selected.level>=game.MAX_LEVEL else "Lv %d / XP %d"%[selected.level,selected.xp])+(" · Bond "+game.supports.RANKS[bond_rank] if bond_rank>0 else ""),15)
		var health_row=HBoxContainer.new();health_row.add_theme_constant_override("separation",8);side.add_child(health_row)
		var hp_text=label_in(health_row,"HP %d/%d"%[selected.hp,selected.max_hp],16);hp_text.autowrap_mode=TextServer.AUTOWRAP_OFF
		var meter=CombatHUD.HealthMeter.new();meter.name="SelectedHealth";meter.maximum=maxf(1,selected.max_hp)
		meter.custom_minimum_size=Vector2(40,9);meter.size_flags_horizontal=Control.SIZE_EXPAND_FILL;meter.size_flags_vertical=Control.SIZE_SHRINK_CENTER
		var ratio=float(selected.hp)/meter.maximum
		meter.accent=Color("96bd82") if ratio>.5 else Color("e0b366") if ratio>.25 else Color("d47d6e")
		health_row.add_child(meter);meter.change_to(selected.hp,true)
		var attack_text=label_in(health_row,"PAPER" if paper else "ARMOR" if game.Press.part(selected) else "HEAL %d"%game.healing_power(selected) if selected.weapon=="staff" else "ATK %d"%game.attack_power(selected),16);attack_text.autowrap_mode=TextServer.AUTOWRAP_OFF
		label_in(side,"DEF %d · RES %d · SPD %d"%[game.combat_defense(selected,false),game.combat_defense(selected,true),game.attack_speed(selected)],17)
		if target==null and game.trials.flags.battle_rhythm and not paper and not game.Press.part(selected):
			var rhythm=label_in(side,"Hit & Avoid %+d · Next turn %+d"%[game.battle_rhythm(selected),game.battle_rhythm(selected,1)],15)
			rhythm.name="BattleRhythm"
			rhythm.tooltip_text="Battle rhythm affects Hit with weapons and Avoid against them. It changes when the next player turn begins."
			rhythm.mouse_filter=Control.MOUSE_FILTER_PASS
		var orders=game.Command.describe(game,selected)
		if not orders.is_empty():label_in(side,orders,15,Color("35655b")).name="FieldCommand"
		if paper:label_in(side,"Scouts two tiles. One hit tears it.",16,GOLD)
		elif not game.Press.part(selected):
			var reach=game.range_text(selected)
			var item=game.item_for(selected)
			var equipped=weapon_label(side,selected.weapon,item.name+" · "+reach+(" tile" if reach=="1" else " tiles")+(" · "+game.Wear.description(game,selected,item) if game.trials.flags.durability else ""),15,item.id)
			equipped.name="SelectedWeapon"
			equipped.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
			equipped.text_overrun_behavior=TextServer.OVERRUN_NO_TRIMMING
			var long_sight=game.long_sight_range(selected)
			if long_sight>0 and target==null:
				label_in(side,"Long sight · %d tiles while stationary"%long_sight,15,GOLD).name="LongSightReady"
			var cast_cost=game.casting_cost(item)
			if cast_cost>0:
				label_in(side,"Spell cost · %d HP per cast"%cast_cost if selected.hp>cast_cost else "Too weak to cast · needs %d HP"%[cast_cost+1],15,GOLD).name="SpellExertion"
			if item.has("backfire") and target==null:
				label_in(side,"%d%% backfire on hit · −%d HP"%[item.backfire,item.backfire_hp],15,GOLD).name="WeaponBackfireRisk"
		if selected.team=="enemy":
			var asleep=game.Conditions.has(game,selected,"asleep")
			var anchor_attack=game.Anchors.bonus(game,selected)
			if anchor_attack>0:
				label_in(side,"Engine anchors · ATK +%d"%anchor_attack,15,GOLD).name="EngineAnchorPower"
			if game.trials.flags.surrender and game.Surrender.eligible(selected):
				label_in(side,"Accepts terms at %d HP with two allies beside them."%game.Surrender.limit(selected),16,GOLD)
			for chest in game.Treasure.held_keys(game,selected):label_in(side,"Carries the key to the "+chest.chest.name+".",16,GOLD)
			var packed=game.GearDrops.item_for(game,selected)
			if not packed.is_empty():
				var recovered=game.Supply.item_label(game,game.Supply.record(selected,packed.id)) if packed.get("equipped_reward",false) else packed.name
				label_in(side,"Recover on victory · "+recovered,16,GOLD).name="EnemyPackedGear"
			var order=game.Raids.holder_order(game,selected)
			if not order.is_empty():
				var carrying=game.Raids.state(game,order)=="carried"
				label_in(side,"Carrying the %s to the escape tile."%order.chest.name if carrying else "Seeks the %s from enemy phase %d."%[order.chest.name,game.Raids.raid_turn(game,order)],16,GOLD).name="EnemyRaidIntent"
			if selected.has("parley_id"):
				var speaker_id=game.Parley.entry_for(game,selected).get("speaker","")
				var members=game.roster.filter(func(member):return member.id==speaker_id)
				var caller=members[0].name if not members.is_empty() else "any ally"
				label_in(side,"Will speak to "+caller+" from an adjacent tile.",16,GOLD)
			var behavior={"guard":"Holds position","sentry":"Waits until approached","pursue":"Advances toward the company"}
			var intent=("Heals nearby allies" if selected.get("ai","")=="guard" else "Moves to heal wounded allies") if selected.weapon=="staff" else behavior.get(selected.get("ai","pursue"),"Advances")
			if selected.get("ai")=="sentry" and selected.has("patrol_route"):
				intent="Patrols when free to move"
			if selected.get("ai","")=="retake":
				intent="Marches on the primary standard" if game.primary_standard_claimed() else "Holds until the primary standard is claimed"
			if game.Withdrawal.pending(game) and selected==game.Withdrawal.commander(game):
				var retreat=game.Withdrawal.order(game)
				intent="Withdrawing to "+retreat.name if game.Withdrawal.ready(game,selected) else "Withdraws on enemy phase %d"%int(retreat.turn)
			if selected.has("press_role"):
				var left=game.Press.remaining(game.units)
				label_in(side,"Command press · %d/3 sections · +%d DEF/RES to captain"%[left,left*game.Press.ARMOR],17,GOLD)
				if game.Press.part(selected):intent="Inert armor · "+game.Press.PARTS[selected.press_role].weak.capitalize()+" gains +6 damage"
				elif left==0:intent="Exposed · can attack on enemy phase, cannot counter"
			if asleep:label_in(side,"Sleep prevents actions and counters.",16,GOLD).name="EnemySleepIntent"
			elif order.is_empty():label_in(side,intent,17,GOLD).name="EnemyIntent"
			var reserve=game.commander_reserve(selected)
			if reserve>0:label_in(side,"%s · +%d HP on first fall"%[commander_reserve_label(),reserve],15,GOLD).name="CommanderReserve"
			if presentation_sight==null and not busy:
				var stops=tactics.scouted_patrol_stops(game,selected)
				if not stops.is_empty():
					var legend="Gold diamonds mark patrol stops."
					if true in stops.values():legend+=" The filled diamond marks the next stop."
					label_in(side,legend,15).name="PatrolStopLegend"
			if not asleep and game.Treasure.enemy_thief(game,selected) and selected.get("held_tonics",0)==0:
				label_in(side,"Can steal a field tonic from a slower adjacent ally.",16,GOLD).name="TonicTheftIntent"
			if not asleep and game.Lunge.enemy_may_lunge(game,selected):
				label_in(side,"Can lunge for cover or a defended tile.",15,GOLD).name="EnemyLungeIntent"
			if selected.has("held_tonics"):label_in(side,"Held tonics: %d%s"%[selected.held_tonics," · Raider" if selected.get("raider",false) else ""],16,GOLD)
			if not asleep and not game.Press.part(selected):
				var art=tactics.hostile_staff_art(game,selected)
				var stationary=tactics.anchored(game,selected) or game.movement_allowance(selected)==0
				var range_note="Red tiles show attack reach from this square." if stationary else "Red: possible attacks after moving. Other units can block the route."
				if selected.weapon=="staff":
					range_note="Can crew a siege bell. Red tiles include its reach." if not game.Bells.crew_stations(game,selected).is_empty() else "Heals nearby enemies."
					if not art.is_empty():
						var reach_note="Blue seals show reach from this square." if stationary else "Blue seals show where it can reach after moving."
						range_note="%s · range %d. %s"%[art,game.Conditions.RANGES[art],reach_note]
				label_in(side,range_note,16).name="EnemyReachLegend"
			var ranges=HBoxContainer.new();ranges.add_theme_constant_override("separation",6);side.add_child(ranges)
			var all_ranges=button_in(ranges,"All [R]: "+("on" if show_danger else "off"),toggle_danger,busy)
			all_ranges.size_flags_horizontal=Control.SIZE_EXPAND_FILL;all_ranges.tooltip_text="Show visible enemies’ weapon reach in red and hostile staff reach with blue seals."
			var track=button_in(ranges,"Track [T]: "+("on" if tracked_threats.contains(selected) else "off"),toggle_tracked_threat,busy)
			track.size_flags_horizontal=Control.SIZE_EXPAND_FILL
			track.name="TrackEnemyRange";track.tooltip_text="Keep this enemy’s range on the map while choosing allies. Purple marks weapons. Blue seals mark hostile staves."
			if presentation_sight==null and not busy and game.phase=="player" and game.trials.flags.enemy_order_preview and not game.Fog.active(game) and not game.Press.part(selected):
				add_enemy_order_preview(selected)
		if target!=null:
			var form=game.CombatArts.for_unit(game,selected)
			var art_ready=game.CombatArts.ready(game,selected,target)
			if not art_ready:attack_with_art=false
			var flankers=game.Encircle.flankers(game,selected,target)
			if flankers.is_empty():attack_with_encircle=false
			var can_lunge=game.Lunge.available(game,selected,target)
			if not can_lunge:attack_with_lunge=false
			var f=game.forecast(selected,target,attack_with_art,true,false,attack_with_encircle)
			if game.Press.part(target):
				label_in(side,"Break this section to remove 4 DEF and RES from the captain.",16,GOLD)
			elif target.get("press_role","")==game.Press.CORE:
				var left=game.Press.remaining(game.units)
				label_in(side,"Armor · +%d DEF/RES from %d sections"%[left*game.Press.ARMOR,left] if left>0 else "Armor broken · no retaliation",16,GOLD)
			var versus=label_in(side,("Effective vs " if f.effective else "VS  ")+target.name,19,GOLD)
			versus.autowrap_mode=TextServer.AUTOWRAP_OFF;versus.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS;versus.tooltip_text=versus.text
			var attack_targets=forecast_attack_targets()
			if attack_targets.size()>1 and target in attack_targets:add_forecast_target_picker(attack_targets)
			if f.has("target_reserve"):
				label_in(side,"%s · +%d HP on first fall"%[commander_reserve_label(),f.target_reserve],15,GOLD).name="CommanderReserveForecast"
			var prize=game.GearDrops.item_for(game,target)
			if not prize.is_empty():
				var label="Recover weapon · " if prize.get("equipped_reward",false) else "Packed gear · "
				label_in(side,label+prize.name,15,GOLD).name="ForecastPackedGear"
			var counter=game.counter_forecast(selected,target,f)
			if f.elevation!=0:
				var incline="Downhill · +%d hit · +%d damage"%[Rules.RIDGE_HIT,Rules.RIDGE_DAMAGE] if f.elevation>0 else "Uphill · −%d hit"%Rules.RIDGE_HIT
				label_in(side,incline,15,GOLD).name="ElevationForecast"
			var faces=[]
			for unit in [selected,target]:
				var face=portraits.get_forecast_portrait(unit);faces.append(face if face!=null else map_catalog.preview_sprite(unit))
			forecast_panel=BattleForecast.new();forecast_panel.configure(ui,game,selected,target,faces,attack_with_art,attack_with_encircle)
			if can_show_exchange(selected,target):prepare_forecast_fighters([selected,target])
			forecast_panel.resized.connect(resize_forecast_map)
			var ids=[selected.id,target.id]
			forecast_panel.track_exchange(func():
				var points=PackedVector2Array()
				for id in ids:
					var figure=unit_nodes.get(id)
					if not is_instance_valid(figure) or not figure.is_visible_in_tree() or camera.is_position_behind(figure.global_position):return PackedVector2Array()
					points.append(camera.unproject_position(figure.global_position+Vector3.UP*.11))
				return points
			,f.counter and not (f.break_on_hit and f.has("encircle")))
			var target_id=target.id
			forecast_panel.track_target(func():
				if not unit_nodes.has(target_id):return Vector2(-1000,-1000)
				var figure=unit_nodes[target_id]
				if camera.is_position_behind(figure.global_position):return Vector2(-1000,-1000)
				var bounds=figure.screen_bounds(camera)
				return Vector2(bounds.get_center().x,bounds.position.y))
			var counter_note="" if f.counter else BattleForecast.counter_limit(game,target,selected).detail
			var response_cost=int(counter.get("cast_cost",0))
			if f.get("first_draw",false):
				counter_note="First draw · Foe counters before your attack."
			elif f.get("quick_volley",false):
				counter_note="Quick volley · Counter after your follow-ups."
			elif f.counter:
				counter_note="Counter if both survive."
				if f.break_on_hit:
					if f.has("encircle"):counter_note="Encircle prevents the counter with Break."
					else:counter_note="Counter if neither opening hit breaks the foe." if f.opening_hits>1 else "Counter only if the opening strike misses."
				elif response_cost>0:counter_note="Foe needs %d HP to counter."%[response_cost+1]
				elif counter.effective:counter_note="Foe has an effective counter!"
			if f.counter and counter.has("drain") and counter.damage>0:
				counter_note+=" Mothlight can heal the foe."
			label_in(side,counter_note,14,GOLD)
			if not forecast_panel.last_use_steps.is_empty():
				var steps=forecast_panel.last_use_steps.map(func(number):return "#%d"%number)
				var wear=label_in(side,"Last use if reached · "+", ".join(steps),15,GOLD)
				wear.name="LastWeaponUseForecast"
				wear.tooltip_text="Each listed strike spends its weapon’s last use, even on a miss. The exchange can end before it reaches that strike."
				wear.mouse_filter=Control.MOUSE_FILTER_PASS
			if f.has("measured_guard"):
				label_in(side,"Measured guard · No follow-ups",15,GOLD).name="MeasuredGuardForecast"
			if f.has("long_sight"):
				label_in(side,"Long sight · %d tiles · −%d Hit"%[f.long_sight,game.Skills.LONG_SIGHT_HIT_PENALTY],15,GOLD).name="LongSightForecast"
			var range_notes: PackedStringArray=[]
			if f.has("bow_range_penalty"):range_notes.append("Attack −%d Hit"%f.bow_range_penalty)
			if f.counter and counter.has("bow_range_penalty"):range_notes.append("Counter −%d Hit"%counter.bow_range_penalty)
			if not range_notes.is_empty():
				label_in(side,"Range · "+" · ".join(range_notes),15,GOLD).name="BowRangeForecast"
			if f.get("second_wind",false):
				label_in(side,"Second wind · Act again on defeat",15,GOLD).name="SecondWindForecast"
			elif selected.has("second_wind_from"):
				label_in(side,"Second wind spent this phase",15).name="SecondWindForecast"
			var anchor_attack=game.Anchors.bonus(game,target)
			if anchor_attack>0:
				label_in(side,"Engine anchors · Enemy ATK +%d"%anchor_attack,15,GOLD).name="EngineAnchorForecast"
			if f.get("venom",false) or (f.counter and counter.get("venom",false)):
				var threat="Both weapons inflict venom" if f.get("venom",false) and f.counter and counter.get("venom",false) else "Inflicts venom on a damaging hit" if f.get("venom",false) else "Enemy counter can inflict venom"
				label_in(side,threat,15,Color("78407d")).name="VenomForecast"
			var exposed_defense=game.Conditions.exposure(game,target)
			if exposed_defense>0:
				label_in(side,"%s · Exposed · DEF −%d"%[target.name,exposed_defense],15,Color("865020")).name="ExposureForecast"
			elif f.get("exposes_guard",false):
				label_in(side,"Damaging hit · −%d DEF after combat"%game.Conditions.EXPOSURE_DEFENSE,15,Color("865020")).name="ExposureForecast"
			if f.has("heavy_recovery"):
				label_in(side,"After combat · Your DEF and RES −%d"%f.heavy_recovery,15,Color("865020")).name="HeavyRecoveryForecast"
			var target_recovery=game.Conditions.recovery_penalty(game,target)
			if target_recovery>0:
				label_in(side,"%s · DEF and RES −%d"%[target.name,target_recovery],15,Color("865020")).name="OverextendedTarget"
			if f.has("disarm_on_hit"):
				var disarm_text="Damaging hit · Disarm after the exchange" if f.disarm_on_hit else "Target already disarmed" if game.Conditions.disarmed(game,target) else "Target resists disarm"
				label_in(side,disarm_text,15,GOLD).name="DisarmForecast"
			if f.has("pin_on_hit"):
				var pin_text="Damaging hit · Pin through enemy phase" if f.pin_on_hit else "Target already pinned" if target.get("pinned",false) else "Target resists pinning"
				label_in(side,pin_text,15,GOLD).name="PinForecast"
			if f.has("support"):
				var text="%s assists · %d damage · %d%% hit"%[f.support.name,f.support.damage,f.support.hit]
				if f.support.get("venom",false):text+=" · Venom"
				if f.support.get("cast_cost",0)>0:text+=" · −%d HP"%f.support.cast_cost
				label_in(side,text,16,GOLD)
			if f.get("drain",0)>0:
				var recovery=label_in(side,"Recover up to %d HP on hit."%int(f.drain),15,GOLD)
				recovery.name="MothlightForecast"
				recovery.tooltip_text="Recover half the HP the foe loses. Critical hits can restore more."
			if not form.is_empty():
				var price=int(form.cost)+game.casting_cost(game.item_for(selected))
				var select_art=button_in(side,"Use ordinary attack" if attack_with_art else "%s · %d HP"%[form.name,price],toggle_attack_art,busy or not art_ready)
				select_art.name="ChooseCombatArt";select_art.tooltip_text="One strike · %s might · %+d hit · %+d critical. Leave at least 1 HP."%[str(form.might),form.hit,form.crit]
				if form.get("drive_back",false):
					select_art.tooltip_text+=" A damaging blow pushes the foe one tile after counters if both fighters stand. Forfeits mounted retreat."
				if form.get("disarm",false):
					select_art.tooltip_text+=" A damaging hit disarms a surviving fighter after the exchange, through their next phase. Commanders and spell users keep their weapons."
				if form.get("pin",false):
					select_art.tooltip_text+=" A damaging hit pins a surviving grounded foe through their next phase. They can still fight from that square. Commanders resist it."
				if form.get("spare",false):
					select_art.tooltip_text="One strike with +12 hit. Stops at 1 HP against an enemy who can surrender. A surviving foe can counter."
					if f.get("spares",false):label_in(side,"The strike leaves the foe alive.",15,GOLD).name="SpareForecast"
				if f.has("drive_landing"):
					var drive_text="No clear landing · Strike only" if f.drive_landing==game.CombatArts.NO_LANDING else "Damaging blow · Drive foe to the amber tile"
					label_in(side,drive_text,15,GOLD).name="DriveBackForecast"
				var required_grade=game.CombatArts.required_rank(game,selected,form)
				if game.Workshop.rank(selected)<required_grade:
					var practice="%s rank %s needed · %d/%d practice"%[selected.weapon.capitalize(),game.Workshop.GRADES[required_grade],game.Workshop.points(selected),game.Workshop.THRESHOLDS[required_grade]]
					label_in(side,practice,15,GOLD).name="CombatArtPractice"
			if not flankers.is_empty():
				var helpers="%s and %s"%[flankers[0].name,flankers[1].name]
				if attack_with_encircle:label_in(side,helpers+" also spend their actions.",15,GOLD).name="EncircleCost"
				var formation=button_in(side,"Use ordinary attack" if attack_with_encircle else "Encircle · +%d damage"%game.Encircle.DAMAGE,toggle_attack_encircle,busy)
				formation.name="ChooseEncircle"
				formation.tooltip_text="One guaranteed strike. %s spend their actions. A surviving foe can counter."%helpers
			if can_lunge:
				var lunge=button_in(side,"Use ordinary attack" if attack_with_lunge else "Lunge · switch squares",toggle_attack_lunge,busy)
				lunge.name="ChooseLunge"
				lunge.tooltip_text="Trade squares after a damaging hit if both fighters survive. Teal marks your landing. Lunge spends mounted retreat."
				if attack_with_lunge:label_in(side,"Trade squares if both survive a damaging exchange.",14,GOLD).name="LungeForecast"
			var attack_controls: Control=side
			if game.Supply.forecast_weapons(game,selected,target).size()>1:
				var row=HBoxContainer.new();row.add_theme_constant_override("separation",8);side.add_child(row)
				attack_controls=row
			var command="Confirm Lunge" if attack_with_lunge else "Confirm Encircle" if attack_with_encircle else "Confirm "+form.name if attack_with_art else "Confirm attack"
			var confirm=InterfaceSkin.primary(button_in(attack_controls,command,player_attack,busy))
			if attack_controls!=side:
				confirm.size_flags_horizontal=Control.SIZE_EXPAND_FILL
				confirm.tooltip_text=command;confirm.text="Confirm"
				var change=button_in(attack_controls,"Weapon [X]",cycle_attack_weapon.bind(1),busy)
				change.name="CycleAttackWeapon";change.tooltip_text="Next carried weapon [X] · Previous [Y]"
		if not scout_targets.is_empty():
			var art=game.StaffArts.name_for(game,selected)
			var valid=scout_targets.has(cursor_tile)
			if folding_runner:
				label_in(side,"Choose an adjacent gold tile for the paper runner.",17,GOLD)
				InterfaceSkin.primary(button_in(side,"Fold here",cast_aimed_staff,busy or not valid)).name="ConfirmPaperRunner"
			elif art==game.StaffArts.MIRROR_ART:
				label_in(side,"Choose a gold tile. The decoy draws one attack or fades next turn.",17,GOLD)
				InterfaceSkin.primary(button_in(side,"Confirm decoy",cast_aimed_staff,busy or not valid)).name="ConfirmMirrorStaff"
			elif art==game.StaffArts.BRIAR_ART:
				var detail="Move 2 · Cover 2 · Avoid +15 until the next player phase." if valid else "Choose open ground marked in gold."
				label_in(side,detail,17,GOLD).name="BriarPreview"
				InterfaceSkin.primary(button_in(side,"Raise brambles here",cast_aimed_staff,busy or not valid)).name="ConfirmBriarStaff"
			else:
				var count=scout_targets.get(cursor_tile,[]).size()
				var detail="Reveal %d %s until the next player phase."%[count,"tile" if count==1 else "tiles"] if valid else "Choose a gold tile to scout."
				label_in(side,detail,17,GOLD).name="LanternPreview"
				InterfaceSkin.primary(button_in(side,"Confirm light",cast_aimed_staff,busy or not valid)).name="ConfirmLanternStaff"
			button_in(side,"Cancel folding" if folding_runner else "Cancel invocation",cancel_scout_staff,busy)
			if not folding_runner and can_show_aimed_staff(selected):prepare_forecast_fighters([selected])
		elif drop_mode:
			label_in(side,"Choose a gold tile for "+staff_recipient.name+"." if not staff_recipient.is_empty() else "Choose an adjacent gold tile to put your ally down.",17,GOLD)
			if not staff_recipient.is_empty():
				if game.DeathDoor.downed(staff_recipient):
					var phases=int(staff_recipient.bleed_turns)
					label_in(side,"Downed · %d phase%s left. Needs treatment or carrying."%[phases,"" if phases==1 else "s"],16)
				if game.StaffArts.name_for(game,selected)==game.StaffArts.TETHER_ART:
					label_in(side,"Copper shows the target’s weapon reach from that square.",16)
				if game.StaffArts.destinations(game,selected,staff_recipient).size()>1:
					button_in(side,"Next landing [J]",focus_next_staff_landing,busy).name="NextStaffLanding"
			button_in(side,"Cancel invocation" if not staff_recipient.is_empty() else "Cancel drop",cancel_drop,busy)
		elif game.Canto.eligible(game,selected):
			label_in(side,"Canto · %d movement left"%selected.canto_steps,19,GOLD)
			label_in(side,"Choose a blue tile to ride on.",17)
			button_in(side,"Hold position",func():mounted_retreat(game.pos(selected)),busy).name="HoldCanto"
		elif paper and game.can_act(selected):
			add_paper_door_command()
			for crossing in game.Winch.controls(game,selected):add_crossing_command(crossing)
			button_in(side,"Wait",wait_action,busy).name="WaitPaperRunner"
		elif selected.team=="player" and game.can_act(selected):
			var folds=game.Paper.targets(game,selected)
			if not folds.is_empty():
				var fold=button_in(side,"Fold a runner",aim_field_staff.bind(folds,true),busy)
				fold.name="OpenPaperRunner";fold.tooltip_text="Spend this Warden’s action to fold one temporary scout."
			var armory=game.Armory.station(game,selected)
			if not armory.is_empty():button_in(side,"Visit "+armory.armory.name,show_field_armory,busy).name="VisitFieldArmory"
			if game.Fog.active(game):add_raise_lantern_command()
			add_reflector_command(game.Fog.reflector_control(game,selected))
			if game.Riding.can_change(game,selected):
				var mounted=game.Riding.mounted(selected)
				var stance=button_in(side,"Dismount" if mounted else "Remount",change_rider_stance,busy)
				stance.name="ChangeRiderStance"
				stance.tooltip_text="Spend an action to fight on foot. Lose two movement and Canto. Anti-cavalry weapons deal ordinary damage." if mounted else "Spend an action to regain mounted movement and become vulnerable to anti-cavalry weapons."
			for site in game.Treasure.unopened(game):
				if game.Treasure.near(game,selected,site):
					var allowed=game.Treasure.can_open(game,selected,site)
					var caption="Pick "+site.chest.name if selected.job=="Duelist" else "Unlock "+site.chest.name if allowed else "Key held by "+site.chest.keeper
					if game.Treasure.guarded(game,site):caption="Clear the chest tile"
					button_in(side,caption,func():open_field_chest(site),busy or not allowed).name="OpenChest_"+site.id
			if not game.Treasure.searchable_caches(game,selected).is_empty():
				var search=button_in(side,"Search ground",search_buried_cache,busy)
				search.name="SearchBuriedCache"
				search.tooltip_text="Spend an action searching this tile. Duelists and Corsairs also search adjacent tiles."
				bind_ground_search_preview(search)
			var gate=game.Evac.gate_at(game,selected)
			if not gate.is_empty():
				var stranded_patients=game.Evac.stranded_patients(game,selected)
				if game.Evac.can_leave_wounded(game,selected,stranded_patients):
					button_in(side,"Review emergency withdrawal",show_emergency_evacuation,busy).name="EmergencyEvacuation"
				else:
					var stranded=not stranded_patients.is_empty()
					button_in(side,"Rescue the remaining wounded" if stranded else "Escape via "+gate.name,withdraw_unit,busy or stranded).name="EscapeRoad"
			var courier_action=game.Courier.action(game,selected)
			if not courier_action.is_empty():
				var verb="Deliver " if courier_action=="deliver" else "Collect "
				InterfaceSkin.primary(button_in(side,verb+game.info().dispatch.name,perform_courier_action,busy))
			for enemy in game.Fog.enemies(game):
				for what in game.Treasure.commands(game,selected,enemy):
					var spare=game.GearDrops.item_for(game,enemy) if what=="baggage" else {}
					var order="Take "+spare.name if not spare.is_empty() else "Steal "+what+" from "+enemy.name
					var recovering=what==game.Treasure.RECOVER_CHEST
					if recovering:order="Recover chest"
					var theft=button_in(side,order,func():steal_field_item(enemy,what),busy)
					theft.clip_text=true;theft.tooltip_text=order
					if recovering:
						var chest=game.Raids.carried_chest(game,enemy).chest
						theft.name="RecoverChest_"+enemy.id
						theft.tooltip_text="%s spends one action recovering the %s from %s."%[selected.name,chest.name,enemy.name]
					elif not spare.is_empty():
						theft.name="TakeBaggage_"+enemy.id
						theft.icon=WeaponIcons.get_item_icon(spare.id,spare.kind)
						theft.add_theme_constant_override("icon_max_width",22)
						theft.tooltip_text="Take the %s from %s. It goes into %s’s pack and spends their action."%[spare.name,enemy.name,selected.name]
				if game.Surrender.can_accept(game,selected,enemy):
					button_in(side,"Offer terms to "+enemy.name,show_surrender.bind(enemy),busy)
				if game.Surrender.can_truce(game,selected,enemy):
					button_in(side,"Offer ceasefire",show_surrender.bind(enemy,true),busy).name="OfferCeasefire"
				if game.Parley.can_talk(game,selected,enemy):
					InterfaceSkin.primary(button_in(side,"Talk to "+enemy.name,field_talk.bind(enemy),busy))
			for talk in game.Parley.ally_talks(game):
				if game.Parley.can_speak(game,talk,selected):
					var listener=game.Parley.partner(talk,selected)
					var conversation=button_in(side,"Talk to "+listener.name,ally_talk.bind(talk.scene.id),busy)
					conversation.name="AllyTalk_"+talk.scene.id
					conversation.tooltip_text="Spends the selected ally’s action."
			var guide_orders=game.Civilians.guide_orders(game,selected)
			for site in guide_orders:
				var full_order="Guide "+site.escort.name+" to "+site.escort.refuge.name
				var label="Guide to "+site.escort.refuge.name if guide_orders.size()==1 else full_order
				var guide=button_in(side,label,guide_civilian.bind(site),busy)
				guide.name="GuideCivilian_"+site.id
				guide.clip_text=true
				guide.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
				guide.tooltip_text=full_order+"\nSpend one action to redirect the civilian to the amber refuge."
			for site in game.Civilians.release_orders(game,selected):
				var release=button_in(side,"Free "+site.escort.name,free_civilian.bind(site),busy)
				release.name="FreeCivilian_"+site.id
				release.tooltip_text="Spend one action to open the pen. Guard the way to shelter."
			add_paper_door_command()
			var ferry=game.Ferries.order(game,selected)
			if not ferry.is_empty():
				var label="Cross on "+ferry.site.ferry.name if ferry.crossing else "Call "+ferry.site.ferry.name
				var sail=InterfaceSkin.primary(button_in(side,label,ferry_action,busy or not ferry.reason.is_empty()))
				sail.name="FieldFerry";sail.tooltip_text=ferry.reason if not ferry.reason.is_empty() else "Spends one action. The boat stays at the arrival berth."
				if not ferry.reason.is_empty():label_in(side,ferry.reason,15,GOLD).name="FerryObstacle"
				if not sail.disabled and ferry.crossing and game.Fog.active(game):
					var change=game.Fog.movement_sight_preview(game,selected,ferry.to,game.Fog.sight(game))
					sail.tooltip_text+="\nGold: %d newly scouted tiles. Violet: %d returning to fog."%[change.lit.size(),change.shadow.size()]
					bind_map_command_preview(sail,func(visible: bool):
						show_action_light_preview(change.lit if visible else [],"FerryLightPreview")
						show_action_light_preview(change.shadow if visible else [],"FerryFogPreview",game.Fog.RETURNING_FOG))
				if not game.Paper.is_runner(selected):
					for boarder in game.Ferries.boarders(game,ferry):
						var escort=button_in(side,"Ferry with "+boarder.escort.name.get_slice(",",0),ferry_action.bind(boarder.id),busy or not ferry.reason.is_empty())
						escort.name="FerryCivilian_"+boarder.id
						escort.clip_text=true;escort.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
						escort.tooltip_text=ferry.reason if not ferry.reason.is_empty() else "Spend one action to bring "+boarder.escort.name+" to the far berth."
			var anchor=game.Anchors.control(game,selected)
			if not anchor.is_empty():
				var release=InterfaceSkin.primary(button_in(side,"Release "+anchor.engine_anchor.name,release_engine_anchor,busy))
				release.name="ReleaseEngineAnchor"
				release.tooltip_text="Spends one action. The linked commander loses %d attack."%game.Anchors.MIGHT
			for floodgate in game.Winch.controls(game,selected):add_crossing_command(floodgate)
			for road in game.Winch.press_controls(game,selected):add_ink_press_command(road)
			for road in game.Winch.blot_controls(game,selected):
				var problem=game.Winch.blot_problem(game,road)
				var blot=button_in(side,"Blot out ink road",blot_ink_road.bind(road),busy or not problem.is_empty())
				blot.name="BlotInkRoad_"+road.id
				blot.tooltip_text=problem if not problem.is_empty() else "Spend one action to close the road to both armies."
			var siege=game.Bells.station(game,selected)
			if not siege.is_empty():
				button_in(side,"%s · %s"%[siege.siege.name,siege_supply_text(siege)],show_siege_bell.bind(siege),busy or game.Bells.targets(game,selected,siege).is_empty())
			for site in game.Barriers.targets(game,selected):
				var left=game.Barriers.remaining(game,site)
				var after=maxi(0,left-game.Barriers.power(selected))
				var problem=game.Barriers.collapse_problem(game,selected,site)
				var bridge=game.Barriers.is_bridge(site)
				var action=show_wall_forecast.bind(site) if bridge else strike_wall.bind(site)
				var strike=button_in(side,"Strike %s · %d → %d"%[site.barrier.name,left,after],action,busy or not problem.is_empty())
				if bridge:
					strike.name="StrikeBridge_"+site.id
					strike.tooltip_text="The broken bridge will block both armies." if problem.is_empty() else problem
			var invocation=game.StaffArts.name_for(game,selected)
			if invocation==game.GroupStaff.ART:
				var patients_in_range=game.GroupStaff.forecast(game,selected)
				var light=button_in(side,"Gather light · %d %s"%[patients_in_range.size(),"ally" if patients_in_range.size()==1 else "allies"],show_group_staff,busy or patients_in_range.is_empty())
				light.name="OpenGroupStaff";light.tooltip_text="Heal injured allies within three tiles. Spends two staff uses when durability is on."
			elif invocation==game.StaffArts.LATCH_ART:
				button_in(side,invocation,show_latch_staff,busy or game.StaffArts.latch_targets(game,selected).is_empty()).name="OpenLatchStaff"
			elif invocation==game.StaffArts.LANTERN_ART:
				var tiles=game.StaffArts.lantern_targets(game,selected)
				button_in(side,invocation,aim_field_staff.bind(tiles),busy or tiles.is_empty()).name="OpenLanternStaff"
			elif invocation==game.StaffArts.MIRROR_ART:
				var tiles=game.Decoy.targets(game,selected)
				var spell=button_in(side,invocation,aim_field_staff.bind(tiles),busy or tiles.is_empty())
				spell.name="OpenMirrorStaff"
				spell.tooltip_text="Place a decoy within three tiles. It draws one pursuer’s attack." if game.field_decoy==game.Decoy.EMPTY else "A decoy is already on the field."
			elif invocation==game.StaffArts.BRIAR_ART:
				var tiles=game.Briar.targets(game,selected)
				var spell=button_in(side,invocation,aim_field_staff.bind(tiles),busy or tiles.is_empty())
				spell.name="OpenBriarStaff"
				spell.tooltip_text="Grow cover within three tiles. Either army can use it until the next player phase." if game.field_briar==game.Briar.EMPTY else "Brambles are already on the field."
			elif not invocation.is_empty():
				button_in(side,invocation+" · staff invocation",show_staff_arts,busy or not game.StaffArts.candidates(game,selected).any(func(ally):return not game.StaffArts.destinations(game,selected,ally).is_empty())).name="OpenStaffInvocation"
			if game.Supply.field_equipment_enabled(game,selected):
				var pack_label="Field pack · equip or trade" if game.trials.flags.convoy else "Change field weapon"
				button_in(side,pack_label,show_field_pack,busy).name="OpenFieldPack"
			var order=game.Rallies.for_unit(game,selected)
			if not order.is_empty():
				var recipients=game.Rallies.targets(game,selected)
				button_in(side,order.name+" · rally",show_rally_order,busy or recipients.is_empty()).name="OpenRallyOrder"
			if game.Battalions.ready(game,selected):
				button_in(side,game.Battalions.COMPANIES[selected.battalion].order,show_battalion_order,busy).name="BattalionOrder"
			var listeners=FieldAssists.chorus(game,selected)
			if not listeners.is_empty():
				button_in(side,"Sing Millwheel Round · %d"%listeners.size(),show_rally_song,busy)
			var at_primary=selected.id=="lyra" and game.primary_requires_leader(game.pos(selected))
			var sites=game.site_events_at(game.pos(selected))
			var archive_lamps=[]
			if game.info().get("field_setting","")=="print_room" and game.Fog.active(game):
				archive_lamps=sites.filter(func(site):return site.get("signal_light",false))
			var wait_label="Wait / secure position"
			var field_command=""
			for site in sites:
				field_command=game.site_action_label(site)
				if not field_command.is_empty():
					wait_label=field_command
					break
			if not archive_lamps.is_empty():
				wait_label="Reopen shutter lamp" if game.Fog.signal_snuffed(game,archive_lamps[0]) else "Open shutter lamp"
			var alarm=""
			var alarm_site={}
			for site in sites:
				if not site.get("signal_light",false) and (not site.has("opens_tile") or game.Winch.paper_door(game.info(),site)):continue
				alarm=game.site_reserve_warning(site,game.site_reserve_approaches(site))
				if not alarm.is_empty():
					alarm_site=site
					break
			if not alarm.is_empty() and archive_lamps.is_empty():
				if alarm_site.get("signal_light",false):wait_label="Light signal lamp"
				elif field_command.is_empty():wait_label="Open gate"
			if at_primary:wait_label="Claim primary standard"
			var wait_button=button_in(side,wait_label,wait_action,busy)
			if not field_command.is_empty() and not at_primary:
				wait_button.name="FieldSiteAction"
				wait_button.clip_text=true
				wait_button.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
				wait_button.tooltip_text=field_command
			if not archive_lamps.is_empty() and not at_primary:
				wait_button.name="OpenArchiveLamp";wait_button.tooltip_text="Spend this action to keep the surrounding tiles in sight."
			if not alarm.is_empty():
				wait_button.tooltip_text=alarm
				if archive_lamps.is_empty() and not at_primary:
					wait_button.name="LightSignalAlarm" if alarm_site.get("signal_light",false) else "OpenGateAlarm"
			if game.living("player").any(func(ally):return not FieldAssists.choices(game,selected,ally).is_empty()):
				button_in(side,"Assist an ally",show_field_assists,busy).name="FieldAssists"
			button_in(side,"Field tonic (+12 HP)  ·  "+str(int(selected.potions)),tonic,busy or selected.potions<=0 or selected.hp>=selected.max_hp)
			if selected.weapon=="staff" and not game.Conditions.muted(game,selected):label_in(side,"Heal %d HP · range %s. Click an injured ally."%[game.healing_power(selected),game.range_text(selected)],16,GOLD)
		var conditions=[];var condition_help=[]
		if game.wounded_movement_loss(selected)>0:
			conditions.append("Wounded · MOV %d"%game.movement_allowance(selected))
			condition_help.append("Wounds cost 1 movement until healed above a quarter health. Fighters who can move keep at least 1 movement.")
		if game.Skills.can_slip_through(game,selected):
			conditions.append("Slip through")
			condition_help.append("Can pass ordinary foes in sight. Ends movement on open ground.")
		if game.Skills.holds_line(game,selected):
			conditions.append("Hold the line")
			condition_help.append("Grounded foes stop when they enter an adjacent square. Flyers and lone Duelists using Slip through can cross.")
		if game.Skills.eligible(selected,"last_ward") and game.Skills.known(game,selected,"last_ward"):
			conditions.append("Last ward spent" if selected.get("last_ward_spent",false) else "Last ward ready" if selected.hp>1 else "Last ward needs 2 HP")
			condition_help.append("Once per battle, a lethal weapon hit leaves this Warden at 1 HP. Requires at least 2 HP before the hit.")
		if game.Skills.renewal_available(game,selected):
			conditions.append("Renewal")
			condition_help.append("Recovers one fifth of maximum HP at the start of their own phase while standing and uncarried.")
		if game.Skills.eligible(selected,"far_guard") and game.Skills.known(game,selected,"far_guard"):
			conditions.append("Far guard ready" if game.Skills.far_guard_ready(game,selected) else "Far guard inactive")
			condition_help.append("Halves bow and magic damage from two or more tiles away while this Bastion holds position.")
		var vengeance=game.Skills.vengeance_bonus(game,selected)
		if vengeance>0:
			conditions.append("Vengeance +%d"%vengeance)
			condition_help.append("The next ordinary axe attack gains this much attack if you start it at your current HP.")
		if target==null and game.Skills.mount_can_charge(game,selected) and game.can_act(selected):
			var charge_note="Cavalry charge ready" if game.Skills.charge_target(game,selected).x>=0 else "Charge from a straight run" if not selected.moved else ""
			if not charge_note.is_empty():
				conditions.append(charge_note)
				condition_help.append("Ride three straight tiles and strike the adjacent foe directly ahead. Gain four speed for follow-ups.")
		var rally=game.Rallies.active_order(game,selected)
		if not rally.is_empty():
			conditions.append("%s · %s +%d"%[rally.name,rally.stat,rally.amount])
			condition_help.append("This order lasts until the next player phase.")
		if selected.get("airborne",false):conditions.append("Airborne");condition_help.append("Crosses water and rough ground. No ground cover or sanctuary healing. Bows have triple weapon might.")
		if selected.get("pinned",false):conditions.append("Pinned");condition_help.append("Can fight from this square. Movement returns after enemy phase.")
		if selected.get("guided",false):conditions.append("Road marked");condition_help.append("+2 movement for this player phase.")
		if game.trials.flags.battalions and selected.has("battalion"):
			var company=game.Battalions.COMPANIES[selected.battalion]
			label_in(side,company.name+(" · Order spent" if selected.get("gambit_spent",false) else " · Order ready"),16,GOLD)
		if selected.team=="enemy":
			if game.Canto.enemy_can_retreat(game,selected):
				conditions.append("Mounted retreat")
				condition_help.append("May spend unused movement to leave threatened ground after initiating an attack.")
			var form=game.CombatArts.for_unit(game,selected)
			if not form.is_empty() and not game.Press.part(selected):
				var price=int(form.cost)+game.casting_cost(game.item_for(selected))
				conditions.append("%s · %d HP"%[form.name,price])
				condition_help.append("May spend %d HP for one strike when initiating. The commander needs at least %d HP."%[price,price+1])
		if game.trials.flags.fatigue and selected.team=="player" and selected.id!="lyra":
			conditions.append("Fatigue %d/%d"%[int(selected.get("fatigue",0)),game.Fatigue.limit(selected)]);condition_help.append("At the limit, this recruit sits out the next chapter.")
		if game.Conditions.has(game,selected,"silenced"):conditions.append("Silenced");condition_help.append("Magic and staff commands return at the end of this unit’s next friendly phase.")
		if game.Conditions.has(game,selected,"frozen"):conditions.append("Frozen");condition_help.append("Movement returns at the end of this unit’s next friendly phase.")
		if selected.get(game.InkSeals.BOUND,false):
			conditions.append("Ink bound")
			condition_help.append("Fight from this square until the end of this unit’s next friendly phase. Restore clears the ink sooner.")
		if game.Conditions.has(game,selected,"asleep"):
			conditions.append("Asleep")
			condition_help.append("Sleep prevents orders and counters until the end of this unit’s next friendly phase. Restore wakes the unit sooner.")
		if game.Conditions.has(game,selected,"disoriented"):
			conditions.append("Discord")
			condition_help.append("This fighter seeks the nearest reachable target on their next phase. Restore clears Discord.")
		if selected.has("unwithered_hp"):
			conditions.append("Withered · %d max HP"%selected.max_hp)
			condition_help.append("The usual %d maximum HP returns with Restore or at the end of this battle."%selected.unwithered_hp)
		if game.reserve_waiting(selected):
			conditions.append("Arriving · waits this turn")
			condition_help.append("Acts from the following enemy phase. Can counter if attacked.")
		var venom_left=game.Conditions.venom_turns(game,selected)
		if venom_left>0:
			conditions.append("Venom · %d left"%venom_left)
			condition_help.append("Lose up to 4 HP after each friendly phase, to a minimum of 1 HP. A Mending staff can use Restore.")
		var exposure=game.Conditions.exposure(game,selected)
		if exposure>0:
			conditions.append("Exposed · DEF −%d"%exposure)
			condition_help.append("Physical defense returns after this unit’s next friendly phase. Restore can clear the effect sooner.")
		var recovery=game.Conditions.recovery_penalty(game,selected)
		if recovery>0:
			conditions.append("Overextended · DEF and RES −%d"%recovery)
			condition_help.append("Defense and Resistance return at the start of this unit’s next phase.")
		if game.Conditions.disarmed(game,selected):
			conditions.append("Disarmed")
			condition_help.append("Physical attacks and counters return after this unit’s next friendly phase. They can move. Restore can clear it sooner.")
		if game.DeathDoor.downed(selected):
			conditions.append("Downed · %d %s left"%[selected.bleed_turns,"phase" if selected.bleed_turns==1 else "phases"])
			if selected.get(game.DeathDoor.STABILIZED,false):conditions.append("Dressed")
			condition_help.append("Rescue or heal this ally. Bleeding continues at the end of each player phase; %d remain. Carrying pauses the countdown."%selected.bleed_turns)
		var passenger=game.DeathDoor.passenger(game,selected)
		if passenger!=null and passenger.get("paired",false):
			conditions.append("Paired with "+passenger.name)
			if game.Pair.ready_guard(game,selected)!=null:condition_help.append(passenger.name+" will block the next hit.");conditions.append("Guard ready")
			var marks=game.Pair.guard_progress(game,selected)
			if marks>=0:
				var meter_row=HBoxContainer.new();meter_row.add_theme_constant_override("separation",8);side.add_child(meter_row)
				var shield=label_in(meter_row,"Guard meter · %d/%d"%[marks,game.Pair.GUARD_MARKS],16,GOLD)
				shield.name="PartnerGuardMarks";shield.autowrap_mode=TextServer.AUTOWRAP_OFF
				shield.tooltip_text="Earn a mark after each exchange. A full meter blocks the next hit."
				var guard_pips=CombatHUD.HealthMeter.new();guard_pips.name="PartnerGuardPips";guard_pips.maximum=game.Pair.GUARD_MARKS
				guard_pips.accent=Color("cbab68");guard_pips.custom_minimum_size=Vector2(58,9)
				guard_pips.size_flags_vertical=Control.SIZE_SHRINK_CENTER;meter_row.add_child(guard_pips);guard_pips.change_to(marks,true)
			if game.Pair.enabled(game,selected):conditions.append("+2 "+game.Pair.CLASS_STATS.get(passenger.job,"ATK"))
			condition_help.append("The partners move together at the lead’s normal pace.")
			if selected.team=="player" and not drop_mode and scout_targets.is_empty() and game.can_act(selected):
				if game.trials.flags.pair_up and game.trials.flags.partner_guard and not game.Pair.meter_enabled(game) and game.Pair.ready_guard(game,selected)==null:
					button_in(side,"Brace together",brace_pair,busy).name="BraceTogether"
				if game.trials.flags.pair_up:button_in(side,"Switch lead to "+passenger.name,switch_pair_lead,busy)
				button_in(side,"Separate",begin_drop,busy or game.DeathDoor.drop_positions(game,selected).is_empty())
		elif passenger!=null:
			conditions.append("Carrying "+passenger.name)
			var burden=" Load costs %d movement."%game.DeathDoor.carry_cost(game,selected,passenger) if game.trials.flags.rescue_load else ""
			condition_help.append("Carrying %s: movement %d.%s Rescue & triage offers healing or a drop position."%[passenger.name,game.movement_allowance(selected),burden])
		if selected.has("field_lesson"):
			var lesson=game.Lessons.LESSONS[selected.field_lesson]
			conditions.append(lesson.name);condition_help.append(lesson.text+" Ends at the next player phase.")
		if selected.get("lesson_spent",false) and game.trials.flags.field_lessons:
			conditions.append("Lesson given");condition_help.append("Can teach again next battle.")
		if selected.get("warded",false) and game.trials.flags.staff_arts:
			conditions.append("Ward · RES +5");condition_help.append("Ward ends at the start of the next player phase.")
		var field_guard=game.FieldGuard.ready(game,selected)
		if not field_guard.is_empty():
			conditions.append("Guarded by "+field_guard.name)
			condition_help.append("%s will pay %d HP to block the first enemy hit while adjacent."%[field_guard.name,game.FieldGuard.cost(field_guard)])
		if game.trials.flags.interpose and selected.has(game.FieldGuard.ORDER):
			var wards=game.living("player").filter(func(ally):return ally.id==selected[game.FieldGuard.ORDER])
			if not wards.is_empty():
				var watching=game.FieldGuard.ready(game,wards[0])==selected
				conditions.append("Protecting "+wards[0].name if watching else "Guard out of reach")
				condition_help.append("Interpose costs %d HP when it blocks a hit and ends at the next player phase."%game.FieldGuard.cost(selected))
		if selected.get("resolve_until",0)>=game.turn:
			var bonus=int(game.trials.sacrifice_tuning.attack)
			conditions.append("ATK +%d"%bonus)
			condition_help.append("Sacrifice opening grants +%d attack through player turn %d."%[bonus,selected.resolve_until])
		if selected.get("recovering",false):
			var missing_hp=int(selected.max_hp)-game.trials.recovery_health(selected)
			var health="%d HP missing and "%missing_hp if missing_hp>0 else ""
			conditions.append("Recovering")
			condition_help.append("Started this attempt with "+health+game.trials.recovery_supplies()+". Healing can restore normal maximum health.")
		if not conditions.is_empty():
			var condition_label=label_in(side," · ".join(conditions),16,GOLD);condition_label.name="UnitConditions"
			condition_label.mouse_filter=Control.MOUSE_FILTER_PASS
			condition_label.autowrap_mode=TextServer.AUTOWRAP_OFF;condition_label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS;condition_label.tooltip_text="\n".join(condition_help)
		if not drop_mode and scout_targets.is_empty() and game.can_act(selected) and ((passenger!=null and not passenger.get("paired",false)) or game.units.any(func(patient):return game.DeathDoor.can_rescue(game,selected,patient) or (game.can_heal(selected,patient) and (game.DeathDoor.downed(patient) or not patient.get("carried_by","").is_empty())))):
			button_in(side,"Rescue & triage",show_triage,busy)
	else:
		label_in(side,"The Company",22,GOLD).add_theme_font_override("font",InterfaceSkin.display())
		var allies=game.living("player").size()+game.living(game.Watch.TEAM).size();var enemies=game.Fog.enemies(game).size()
		label_in(side,"%d %s  ·  %d %s%s"%[allies,"ally" if allies==1 else "allies",enemies,"enemy" if enemies==1 else "enemies"," in sight" if game.Fog.active(game) else ""],18)
		if not tracked_threats.units.is_empty():
			label_in(side,"%d tracked %s"%[tracked_threats.units.size(),"foe" if tracked_threats.units.size()==1 else "foes"],17,Color("6f6c5e"))
		var ranges=button_in(side,"Enemy ranges [R]: "+("on" if show_danger else "off"),toggle_danger,busy)
		ranges.tooltip_text="Red and purple mark weapons. Blue seals mark hostile staves."
		add_allied_reserve_orders()
		if not game.Surrender.reports(game).is_empty():button_in(side,"Reserve reports",show_reserve_reports,busy)
		var objective=objective_navigation()
		if not objective.is_empty():
			button_in(side,objective.label+" [G]",focus_next_standard,busy or game.phase!="player").name=objective.control
		if game.Withdrawal.pending(game):
			var exit=game.Withdrawal.exit_tile(game)
			var retreat=game.Withdrawal.order(game)
			var locate=button_in(side,"Locate "+retreat.name,focus_map_point.bind(exit),busy or not game.Fog.known(game,exit))
			locate.name="LocateCommanderExit"
			locate.tooltip_text="The commander tries to leave on enemy phase %d. Hold the exit to block the withdrawal."%int(retreat.turn)
		if game.Courier.active(game) and not game.dispatch_is_objective():
			if game.Courier.pending(game):
				var dispatch_button=button_in(side,"Locate "+game.info().dispatch.name,focus_dispatch,busy or game.phase!="player")
				dispatch_button.name="InspectSideDispatch";dispatch_button.tooltip_text="Optional dispatch. Find its pickup or receiving station."
			else:label_in(side,"Delivered · "+game.info().dispatch.name,17,GOLD)
		if game.living("player").any(func(rider):return game.Canto.eligible(game,rider)):
			button_in(side,"Continue mounted retreat",select_pending_rider,busy)
		for site in game.Civilians.active(game):
			var point=game.Civilians.position(game,site)
			if game.Fog.known(game,point):
				var find_civilian=button_in(side,"Escort "+site.escort.name,func():focus_next_map_point([point,game.Civilians.destination(game,site)]),busy)
				find_civilian.name="Escort_"+site.id
				find_civilian.tooltip_text="Find the civilian or shelter.\nThe arrow shows their next step along a visible route."
				var goal=game.Civilians.destination(game,site)
				var guard=game.Civilians.shelter_guard(game,site) if game.Fog.known(game,goal) else null
				if guard!=null:find_civilian.tooltip_text+="\nShelter occupied by "+guard.name+"."
				bind_map_command_preview(find_civilian,show_civilian_step_preview.bind(site))
		for site in game.Civilians.detained(game):
			var pen=game.Civilians.position(game,site)
			if game.Fog.known(game,pen):
				button_in(side,"Find "+site.escort.name,focus_map_point.bind(pen),busy).name="FindDetained_"+site.id
		for foe in game.Fog.enemies(game):
			if foe.has("parley_id"):button_in(side,"Locate "+foe.name,func():focus_map_point(game.pos(foe)),busy or game.phase!="player")
		if not game.Parley.ally_talks(game).is_empty():
			var conversation=button_in(side,"Find conversation [H]",focus_next_conversation,busy)
			conversation.name="FindAllyTalk"
			conversation.tooltip_text="Cycle through available conversations. A marked meeting place requires one participant on the tile and the other beside them."
		var search_clues=game.Treasure.visible_search_clues(game)
		if not search_clues.is_empty():
			var area=button_in(side,"Find search area",focus_next_map_point.bind(search_clues),busy or game.phase!="player")
			area.name="FindBuriedSearchArea"
			area.tooltip_text="Find the clue on the battlefield. The outlined ground is the area described by the clue."
			bind_ground_search_preview(area)
		if not search_clues.is_empty() or not game.Fog.visible_sites(game).is_empty() or not game.Fog.visible_return_wells(game).is_empty() or not game.Fog.visible_wet_press_banks(game).is_empty() or not game.Ferries.marks(game).is_empty() or not game.ReserveOrders.diverted_approaches(game).is_empty():
			var next_site=button_in(side,"Next site [J]",focus_next_site,busy or game.phase!="player")
			next_site.name="NextSite"
			next_site.tooltip_text="Cycle through visible sites, starting with the earliest reinforcement or raid deadline."
		if not patients.is_empty():
			var rescue=button_in(side,"Next downed ally [K]",focus_next_downed,busy or game.phase!="player")
			rescue.name="NextDownedAlly";rescue.tooltip_text="Cycle through downed allies, starting with those closest to bleeding out."
		if not terrain_card.places.is_empty():
			var landmarks=HBoxContainer.new();landmarks.add_theme_constant_override("separation",6);side.add_child(landmarks)
			var next=button_in(landmarks,"Next landmark [L]",focus_next_landmark,busy or game.phase!="player")
			next.name="NextLandmark";next.size_flags_horizontal=Control.SIZE_EXPAND_FILL
			var index=button_in(landmarks,"Index",show_battle_menu.bind(true),busy or game.phase!="player")
			index.name="OpenLandmarkIndex";index.tooltip_text="Find reached places and named crossings."
		if terrain_card.show_survey:
			button_in(side,"Atlas [V]",open_battle_atlas.bind("OpenBattleAtlas"),busy or game.phase!="player").name="OpenBattleAtlas"
	if save_failed and game.action_saves:button_in(side,"Retry autosave",retry_action_save,busy)
	var expiring=allies_bleeding_out(patients)
	if not expiring.is_empty():button_in(side,"Review losses",show_phase_losses,busy).name="ReviewPhaseLosses"
	if game.Flood.active(game):
		var due=game.Flood.due_phase(game)
		var label=game.Flood.warning_name(game.info())
		var known=game.Flood.known_points(game)
		var warning=button_in(side,"%s · phase %d"%[label,due],func():focus_next_map_point(known),busy or known.is_empty())
		warning.name="FloodForecast"
		var hazard=game.info().flood
		warning.tooltip_text=game.Flood.forecast(game)+". Locate the marked tiles. Exposed fighters lose up to %d HP."%hazard.damage
		var current=hazard.get("current","")
		if not current.is_empty():
			warning.tooltip_text+="\nThe current can carry grounded fighters one tile %s."%current
			var landings=game.Flood.forecast_landings(game) if not busy and game.phase=="player" else []
			if not landings.is_empty():
				var reports=landings.map(func(move):return "%s to (%d, %d)"%[move.unit.name,move.to.x,move.to.y])
				warning.tooltip_text+="\nIf positions hold\n"+"\n".join(reports)
				bind_map_command_preview(warning,func(visible: bool):
					if not is_instance_valid(markers):return
					var preview=markers.get_node_or_null("CurrentLandings")
					if visible and preview==null:MapOverlay.current_landings(markers,landings,map_height)
					elif not visible and preview!=null:
						markers.remove_child(preview)
						preview.queue_free())
		var stop=game.Flood.stop_position(game.info())
		if selected==null and stop.x>=0 and game.Fog.known(game,stop):
			button_in(side,"Locate "+game.Flood.stop_scene(game.info()).capitalize(),focus_map_point.bind(stop),busy).name="LocateFloodControl"
		if game.Flood.imminent(game):
			var tiles=game.Flood.points(hazard)
			var exposed=game.living("player").filter(func(unit):
				return game.pos(unit) in tiles and (game.Flood.damage(unit,hazard)>0 or (not current.is_empty() and game.Flood.can_drift(game,unit))))
			if not exposed.is_empty():
				label_in(side,"Exposed · "+", ".join(exposed.map(func(unit):return unit.name)),16).name="FloodExposure"
	if not busy and game.phase=="player" and target==null and scout_targets.is_empty() and not drop_mode:
		add_phase_light_command()
	var phase_button=button_in(side,"End player phase" if expiring.is_empty() else "End phase · %d will fall"%expiring.size(),end_turn,busy or game.phase!="player");phase_button.name="EndPlayerPhase"
	if not expiring.is_empty():
		phase_button.add_theme_color_override("font_color",Color("ffd0ad"))
		phase_button.tooltip_text=", ".join(expiring.map(func(unit):return unit.name))+" will bleed out when this player phase ends. Rescue or heal them first."
	button_in(side,"Menu [M]",show_battle_menu,busy)
	update_battle_hint()
	arrange_battle_side()
	if not busy and (had_forecast or target!=null):frame_compact_forecast()

func update_battle_hint():
	if is_instance_valid(battle_hint):
		battle_hint.text="Arrows: cursor · Enter: select · Q/E: allies · M: menu"
		if selected!=null:
			battle_hint.text="Blue: move · Orange: reach · Enter: act · Esc: undo"
			if selected.team=="enemy":
				battle_hint.text="Blue staff seals · T track · R all" if not tactics.hostile_staff_art(game,selected).is_empty() else "Red reach · Purple tracked · T track · R all"
			elif selected.team==game.Watch.TEAM:battle_hint.text="Acts during the local ally phase · Esc: deselect"
			elif game.Paper.is_runner(selected):battle_hint.text="Blue: move · Use an inkwell to draw · Esc: deselect"
			elif selected.weapon=="staff":
				battle_hint.text="Blue: move · Green: heal · Enter: act · Esc: undo"
				if game.units.any(func(patient):return not patient.get("carried_by","").is_empty() and game.can_heal(selected,patient)):
					battle_hint.text="Green: heal · Carry badge: triage · Enter: act"
			elif game.units.any(func(unit):return game.DeathDoor.can_rescue(game,selected,unit)):battle_hint.text="Blue: move · Gold: rescue · Enter: act · Esc: undo"
			if game.DeathDoor.downed(selected):battle_hint.text="Needs help: select a nearby ally for Rescue & triage, or heal with a staff."
			if selected.get("moved",false):battle_hint.text=battle_hint.text.trim_prefix("Blue: move · ")
			if target!=null:battle_hint.text="Enter: confirm attack · Esc: undo"
			if game.Canto.eligible(game,selected):battle_hint.text="Canto · Enter a blue tile to ride on, or hold position."
			if target==null and selection_can_move() and game.Fog.can_probe(game,selected):battle_hint.text="Teal: unscouted move · Enter: act · Esc: undo"
			if game.action_saves:battle_hint.text=battle_hint.text.replace("Esc: undo","Esc: deselect")
		if not scout_targets.is_empty():
			battle_hint.text="Gold: fold target · Enter: confirm · Esc: cancel" if folding_runner else "Gold: cast target · Enter: confirm · Esc: cancel"
		elif drop_mode and not staff_recipient.is_empty():battle_hint.text="Gold: arrival tiles · Enter: cast · Esc: cancel"
		elif drop_mode:battle_hint.text="Gold: drop ally · Arrows / Enter: choose · Esc / right-click: cancel drop"
		if battle_input_controller:
			if battle_orders_focused:
				battle_hint.text="D-pad Browse · A Choose · B Back to map"
			elif drop_mode and staff_recipient.is_empty():
				battle_hint.text="Gold: drop ally · A Choose · B Cancel"
			elif selected==null and scout_targets.is_empty() and not drop_mode:
				battle_hint.text="D-pad Move · A Select · Y Orders · Start Menu"
			else:
				battle_hint.text=battle_hint.text.replace("Enter: ","A ").replace("Enter a","Choose a").replace("Esc: ","B ").replace("T track · R all","Y Orders · X Ranges")
				if target==null and scout_targets.is_empty() and not drop_mode and not battle_hint.text.contains("Y Orders"):
					battle_hint.text=battle_hint.text.replace(" · B undo"," · Y Orders").replace(" · B deselect"," · Y Orders")
		if side.has_node("ForecastTargets") and not battle_orders_focused:
			battle_hint.text+=" · LB/RB targets" if battle_input_controller else " · [ / ] targets"
		if is_instance_valid(field_map) and field_map.has_focus():
			battle_hint.text="D-pad: chart · A: center · B: return" if battle_input_controller else "Arrows: chart · Enter: center · Esc: return"
	arrange_battle_hint()

func arrange_battle_side():
	if not is_instance_valid(side) or not is_instance_valid(ui) or screen not in ["battle","battle_menu"]:return
	arrange_battle_hint()
	var compact=ui.size.y<760
	if side.theme==null or side.get_meta("compact_commands",null)!=compact:
		side.theme=ui.theme.duplicate()
		InterfaceSkin.dark_commands(side.theme)
		InterfaceSkin.size_actions(side.theme,compact)
		side.set_meta("compact_commands",compact)
	for button in side.find_children("*","Button",true,false):button.custom_minimum_size.y=34 if compact else 42
	for portrait in side.find_children("UnitPortrait","TextureRect",true,false):portrait.custom_minimum_size=Vector2(76,84) if compact else Vector2(90,100)
	# Minimum size is recalculated after the contents and compact theme settle.
	side.get_parent().call_deferred("reset_size")

func arrange_battle_hint():
	if not is_instance_valid(side) or not is_instance_valid(battle_hint):return
	var help=battle_hint.get_parent()
	var panel=side.get_parent()
	var padding=help.get_theme_stylebox("panel").get_minimum_size().x
	var font=battle_hint.get_theme_font("font")
	var width=font.get_string_size(battle_hint.text,HORIZONTAL_ALIGNMENT_LEFT,-1,battle_hint.get_theme_font_size("font_size")).x
	var below_commands=panel.position.y+panel.size.y+12<=help.position.y
	var reserved=44 if TacticalCamera.needs_map_clearance(ui.size) and below_commands else 365
	help.offset_right=help.offset_left+minf(ceilf(width+padding),maxf(1,ui.size.x-reserved))

func show_battle_menu(landmark_index=false,recall_order=false):
	if screen!="battle" or busy or game.phase!="player":return
	map_navigation.stop();interface_audio.cue("confirm");screen="battle_menu"
	battle_menu=Control.new();battle_menu.name="BattleMenu";ui.add_child(battle_menu)
	battle_menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);battle_menu.mouse_filter=Control.MOUSE_FILTER_STOP;battle_menu.z_index=20
	var shade=ColorRect.new();shade.color=Color(0.04,.06,.08,.55);battle_menu.add_child(shade);shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var frame=PanelContainer.new();frame.name="MenuFrame";battle_menu.add_child(frame)
	frame.set_anchors_and_offsets_preset(Control.PRESET_CENTER);frame.offset_left=-280;frame.offset_right=280;frame.offset_top=-250;frame.offset_bottom=250
	var commands=VBoxContainer.new();commands.add_theme_constant_override("separation",8)
	if not recall_order and not landmark_index:
		var scroll=ScrollContainer.new();scroll.name="BattleMenuScroll";frame.add_child(scroll)
		scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;scroll.follow_focus=true
		commands.size_flags_horizontal=Control.SIZE_EXPAND_FILL;scroll.add_child(commands)
		var shell=battle_menu
		var frame_ref=weakref(frame);var commands_ref=weakref(commands)
		var fit=func():
			var panel=frame_ref.get_ref() as PanelContainer
			var actions=commands_ref.get_ref() as VBoxContainer
			if panel==null or actions==null:return
			var menu=panel.get_parent() as Control
			if menu==null or menu.is_queued_for_deletion():return
			var needed=actions.get_combined_minimum_size().y+panel.get_theme_stylebox("panel").get_minimum_size().y+2
			var height=minf(maxf(500,needed),maxf(120,menu.size.y-32))
			panel.offset_top=-height*.5;panel.offset_bottom=height*.5
		shell.resized.connect(fit);commands.minimum_size_changed.connect(fit)
		fit.call_deferred()
	else:frame.add_child(commands)
	if recall_order:
		label_in(commands,"Recall turn %d"%game.turn,38,GOLD)
		label_in(commands,"Return every fighter, item and order to the start of this player phase. You have %d of %d recalls left for this battle."%[game.rewind.LIMIT-game.rewind.spent,game.rewind.LIMIT],20)
		button_in(commands,"Keep current orders",func():close_battle_menu();show_battle_menu()).grab_focus()
		button_in(commands,"Spend one recall",recall_player_phase)
		var fit_recall=func():
			if not is_instance_valid(frame) or not frame.is_inside_tree():return
			var height=frame.get_combined_minimum_size().y
			frame.offset_top=-height*.5;frame.offset_bottom=height*.5
		frame.minimum_size_changed.connect(fit_recall)
		fit_recall.call_deferred()
		return
	if landmark_index:
		build_landmark_index(commands)
		return
	label_in(commands,"Battle menu"+(" / DEBUG" if debug_session.active else ""),40,GOLD)
	label_in(commands,"Turn %d · %s"%[game.turn,game.info().title],17)
	button_in(commands,"Return to battle",close_battle_menu).grab_focus()
	var views=GridContainer.new();views.columns=2;commands.add_child(views)
	views.add_theme_constant_override("h_separation",8);views.add_theme_constant_override("v_separation",8)
	var focus=button_in(views,"Focus unit [F]",func():close_battle_menu();focus_map_unit());focus.name="FocusMapUnit"
	var company=button_in(views,"Company [Shift+F]",func():close_battle_menu();focus_map_company());company.name="FocusMapCompany"
	var overview=button_in(views,"Overview [Home]",func():close_battle_menu();map_camera());overview.name="MapOverview"
	var inset=button_in(views,("Hide map" if field_map_enabled else "Field map")+" [I]",func():
		close_battle_menu();toggle_field_map()
		if battle_input_controller and is_instance_valid(field_map):field_map.grab_focus())
	inset.name="ToggleFieldMap";inset.tooltip_text="Press Shift+I to move the chart cursor with the keyboard."
	for command in [focus,company,overview,inset]:command.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var save_row=HBoxContainer.new();commands.add_child(save_row)
	button_in(save_row,"Save",func():close_battle_menu();save_with_feedback("battle")).size_flags_horizontal=Control.SIZE_EXPAND_FILL
	if game.trials.flags.tactical_rewind:
		var recall=button_in(save_row,"Recall phase · %d/%d"%[game.rewind.LIMIT-game.rewind.spent,game.rewind.LIMIT],func():close_battle_menu();show_battle_menu(false,true))
		recall.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		recall.tooltip_text=game.rewind.reason(game)
		recall.disabled=not recall.tooltip_text.is_empty()
	button_in(commands,"Transfer code",func():close_battle_menu();show_save_transfer("battle"))
	var return_to=campaign_preview.get("return","")
	if return_to in ["route","title"]:
		button_in(commands,"Save and return to "+return_to,save_and_return_from_preview.bind("battle"))
	elif not campaign_preview.is_empty():button_in(commands,"Return to editor",close_campaign_preview)
	var option_row=HBoxContainer.new();option_row.add_theme_constant_override("separation",8);commands.add_child(option_row)
	var option_button=button_in(option_row,"Options / audio",func():close_battle_menu();show_options("battle"));option_button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var encounter_button: Button
	if debug_session.active:
		encounter_button=button_in(option_row,"Combat encounters",func():close_battle_menu();show_debug_encounters("battle_menu"));encounter_button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var retreat=label_in(commands,restart_summary(),15,GOLD);retreat.name="RestartPreview"
	var section_restart=game.trials.flags.section_restarts and game.permadeath
	var retreat_actions=HBoxContainer.new();retreat_actions.add_theme_constant_override("separation",8);commands.add_child(retreat_actions)
	var rally_preview: Button
	if section_restart or game.trials.flags.reset_pressure:
		rally_preview=button_in(retreat_actions,"Preview rally company" if section_restart else "Preview next attempt",show_rally_company)
		rally_preview.name="PreviewRallyCompany";rally_preview.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var restart=button_in(retreat_actions,"War council (restart section)" if section_restart else "War council (restart map)",func():close_battle_menu();restart_campaign_attempt())
	restart.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var control_guide="Arrows / Enter: select · Q/E: allies · W: wait\nR: ranges · T: track · Space: end · Esc: undo\nWheel / + −: zoom · Middle drag: pan\nTab: skip animation · M / Esc: close menu"
	if game.action_saves:control_guide=control_guide.replace("Esc: undo","Esc: deselect")
	if battle_input_controller:
		control_guide="D-pad / A: select · B: back · Y: orders\nLB / RB: ready allies · X: enemy ranges\nUse Orders to wait or end the player phase.\nStart: menu or skip an animation"
	label_in(commands,control_guide,14,Color("777163"))
	var buttons=commands.find_children("*","Button",true,false).filter(func(b):return not b.disabled)
	for i in range(buttons.size()):
		var button=buttons[i]
		button.focus_next=button.get_path_to(buttons[(i+1)%buttons.size()]);button.focus_neighbor_bottom=button.focus_next
		button.focus_previous=button.get_path_to(buttons[(i-1+buttons.size())%buttons.size()]);button.focus_neighbor_top=button.focus_previous
		button.focus_neighbor_left=NodePath(".");button.focus_neighbor_right=NodePath(".")
	focus.focus_neighbor_right=focus.get_path_to(company)
	company.focus_neighbor_left=company.get_path_to(focus)
	overview.focus_neighbor_right=overview.get_path_to(inset)
	inset.focus_neighbor_left=inset.get_path_to(overview)
	focus.focus_neighbor_bottom=focus.get_path_to(overview)
	overview.focus_neighbor_top=overview.get_path_to(focus)
	company.focus_neighbor_bottom=company.get_path_to(inset)
	inset.focus_neighbor_top=inset.get_path_to(company)
	if encounter_button!=null:
		option_button.focus_neighbor_right=option_button.get_path_to(encounter_button)
		encounter_button.focus_neighbor_left=encounter_button.get_path_to(option_button)
	if rally_preview!=null:
		rally_preview.focus_neighbor_right=rally_preview.get_path_to(restart)
		restart.focus_neighbor_left=restart.get_path_to(rally_preview)

func recall_player_phase():
	if busy or not action_save_ready():return
	var prior_units=game.units.duplicate()
	if not game.rewind.use(game):return
	tracked_threats.restore_after_recall(game)
	close_battle_menu()
	selected=null;target=null;origin=null;drop_mode=false
	var committed=persist_campaign("battle",true,"phase recall")
	var recall=PhaseRecallVisual.new()
	if committed:recall.capture(prior_units,game.units,unit_nodes)
	var company_view=map_navigation.at_company()
	rebuild_terrain_map()
	if company_view:map_navigation.company_view=map_navigation.capture_view()
	show_battle()
	if committed:
		var left: int=game.rewind.LIMIT-game.rewind.spent
		show_notice("Turn %d restored · %s"%[game.turn,"1 recall left" if left==1 else "No recalls left"]).name="PhaseRecallNotice"
		if not recall.echoes.is_empty() or not recall.restored_ids.is_empty():
			world.add_child(recall)
			busy=true;skip_combat=false
			play_sfx("phase")
			await combat_wait(recall.play(unit_nodes,.65 if preferences.values.combat_speed=="fast" else 1.0))
			world.remove_child(recall)
			busy=false;skip_combat=false
			refit_home_after_resize()
	recall.queue_free()
	await resume_battle_orders(false)

func build_landmark_index(commands: VBoxContainer):
	label_in(commands,"Landmarks",40,GOLD)
	var list=scrolling_column(commands)
	var scroll=list.get_parent()
	scroll.name="LandmarkIndex"
	scroll.follow_focus=true
	for point in terrain_card.places:
		for place in terrain_card.places[point]:
			var name_line="%s · %s"%[ValleyBattle.survey_mark(point),place]
			var choice=button_in(list,name_line,func():close_battle_menu();focus_map_point(point))
			choice.clip_text=true;choice.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
			choice.alignment=HORIZONTAL_ALIGNMENT_LEFT;choice.tooltip_text=name_line
	var actions=HBoxContainer.new();actions.add_theme_constant_override("separation",8);commands.add_child(actions)
	button_in(actions,"Review atlas",open_battle_atlas.bind("OpenLandmarkIndex")).size_flags_horizontal=Control.SIZE_EXPAND_FILL
	button_in(actions,"Return to battle",close_battle_menu).size_flags_horizontal=Control.SIZE_EXPAND_FILL
	list.get_child(0).grab_focus()

func open_battle_atlas(opener: String):
	if busy or game.phase!="player" or game.info().get("presentation","")!="valley_table":return
	if screen=="battle_menu":close_battle_menu()
	if screen!="battle":return
	atlas_return_control=opener;map_navigation.stop()
	show_campaign_route("battle_route")

func close_battle_route():
	show_battle()
	var opener=side.find_child(atlas_return_control,true,false)
	atlas_return_control=""
	if opener!=null:opener.grab_focus()

func close_battle_menu():
	if not is_instance_valid(battle_menu):return
	get_viewport().gui_release_focus();ui.remove_child(battle_menu);battle_menu.queue_free();battle_menu=null;screen="battle"
	update_battle_hint()
	refit_home_after_resize()

func highlight(presentation_sight=null):
	var scouting_report=ui.get_node_or_null("ScoutingReport")
	if scouting_report!=null:
		ui.remove_child(scouting_report);scouting_report.queue_free()
	if is_instance_valid(field_map):field_map.refresh(game)
	for id in unit_nodes:unit_nodes[id].selected=selected!=null and selected.id==id
	ValleyBattle.Orders.refresh(world,game)
	ValleyBattle.refresh_chapter_signals(world,game)
	AnchorFixtures.refresh(scenery,world,game)
	FerryVisuals.refresh(scenery,world,game)
	if game.info().get("field_setting","")==scenery.Storybook.SETTING:
		scenery.Storybook.refresh_sites(world,game,presentation_sight)
	route_preview=null;last_hover=Vector2i(-1,-1)
	if is_instance_valid(terrain_card):
		terrain_card.set_scouting_preview(0);terrain_card.set_command_preview("")
		terrain_card.set_route_preview(0,0)
	for n in markers.get_children():
		if n.name in game.Fog.MAP_LAYERS:continue
		markers.remove_child(n);n.queue_free()
	game.Fog.draw(markers,game,map_height,world,presentation_sight)
	MapOverlay.crosswind_marks(markers,game.Crosswinds.visible_tiles(game,presentation_sight),game.Crosswinds.active(game),map_height)
	if presentation_sight!=null:
		if is_instance_valid(terrain_card):
			terrain_card.set_attack_reach({})
			terrain_card.set_staff_reach({})
		return
	var relief_tiles=[];var blocked_landings=[]
	var reserves=game.AllyReserves.pending(game)
	if not reserves.is_empty():
		var occupied=game.AllyReserves.landing_occupants(game)
		for entry in reserves:
			if not game.Fog.known(game,entry.tile):continue
			var issue=game.AllyReserves.landing_issue(game,entry.tile,occupied)
			if issue.is_empty():relief_tiles.append(entry.tile)
			else:blocked_landings.append(entry.tile)
	MapOverlay.tiles(markers,relief_tiles,Color(.30,.66,.51,.56),.029,"AlliedLanding",map_height)
	MapOverlay.tiles(markers,blocked_landings,Color(.89,.55,.24,.62),.029,"AlliedLandingBlocked",map_height)
	if selected!=null and not busy and game.trials.flags.command_range:
		var source=selected if game.Command.leads(game,selected) else game.Command.source_for(game,selected)
		if not source.is_empty():game.Command.draw(markers,game,source,game.pos(source),map_height)
	if attack_with_lunge and selected!=null and target!=null and game.Lunge.available(game,selected,target):
		MapOverlay.tiles(markers,[game.pos(target)],Color(.35,.86,.76,.75),.049,"LungeLanding",map_height)
		MapOverlay.tiles(markers,[game.pos(selected)],Color(.91,.61,.32,.73),.049,"LungeWithdrawal",map_height)
	if attack_with_art and selected!=null and target!=null and game.CombatArts.for_unit(game,selected).get("drive_back",false):
		var landing=game.CombatArts.drive_landing(game,selected,target)
		if landing!=game.CombatArts.NO_LANDING:
			MapOverlay.drive_landing(markers,game.pos(target),landing,map_height)
	if game.Flood.active(game):
		var exposed=game.Flood.known_points(game)
		if game.Flood.is_steam(game.info()):MapOverlay.steam_marks(markers,exposed,game.Flood.imminent(game),map_height)
		else:MapOverlay.flood_marks(markers,exposed,game.Flood.imminent(game),map_height,game.Flood.is_ink(game.info()),game.Flood.current(game.info()))
	MapOverlay.ink_seals(markers,game.InkSeals.known_points(game),map_height)
	if selected!=null and selected.team=="player":
		var siege=game.Bells.station(game,selected)
		if not siege.is_empty():
			var targets=game.Bells.targets(game,selected,siege).map(game.pos)
			if not targets.is_empty():MapOverlay.tiles(markers,targets,Color(.39,.82,.88,.65),.052,"SiegeTargets",map_height)
		var walls=game.Barriers.targets(game,selected).map(game.Barriers.point)
		if not walls.is_empty():MapOverlay.tiles(markers,walls,Color(.92,.62,.28,.66),.051,"ReachableWalls",map_height)
	if game.Evac.active(game):MapOverlay.tiles(markers,game.Evac.points(game),Color(.24,.88,.70,.62),.046,"EscapeRoutes",map_height)
	for site in game.Civilians.active(game):
		var goal=game.Civilians.destination(game,site);var person=game.Civilians.position(game,site)
		if game.Fog.known(game,person):MapOverlay.tiles(markers,[person],Color(.28,.83,.52,.55),.047,"CivilianSquare",map_height)
		if game.Fog.known(game,goal):
			var blocked=game.Civilians.shelter_guard(game,site)!=null
			MapOverlay.tiles(markers,[goal],Color(.93,.58,.27,.78) if blocked else Color(.61,.91,.69,.68),.048,"CivilianShelter",map_height)
	for site in game.Civilians.detained(game):
		var pen=game.Civilians.position(game,site)
		if game.Fog.known(game,pen):MapOverlay.tiles(markers,[pen],Color(.92,.61,.25,.69),.047,"CivilianHoldingPen",map_height)
	if selected!=null and not busy:
		var covering=game.FieldGuard.ready(game,selected)
		if not covering.is_empty():
			MapOverlay.tiles(markers,[game.pos(covering)],Color(.94,.71,.33,.56),.051,"InterposeGuard",map_height)
		var refuges=game.Civilians.guide_orders(game,selected).map(func(site):return game.Civilians.point(site.escort.refuge.position))
		var scouted=refuges.filter(func(tile):return game.Fog.known(game,tile))
		if not scouted.is_empty():MapOverlay.tiles(markers,scouted,Color(.98,.71,.35,.62),.049,"CivilianRefuge",map_height)
	var standards=game.capture_tiles()
	if game.Courier.pending(game):
		MapOverlay.tiles(markers,[game.Courier.position(game)],Color(.98,.68,.16,.66),.048,"DispatchPosition",map_height)
		MapOverlay.tiles(markers,[game.Courier.destination(game)],Color(.18,.83,.75,.61),.049,"DispatchDestination",map_height)
	if game.is_defense_tile(game.objective_position()) and game.info().get("presentation","")!="valley_table":
		MapOverlay.tiles(markers,[game.objective_position()],Color(.91,.69,.23,.49),.044,"DefensePosition",map_height)
	if standards.size()>1:
		var held=standards.filter(game.ally_holds_standard)
		var unclaimed=standards.filter(func(point):return point not in held)
		MapOverlay.tiles(markers,unclaimed,Color(.90,.68,.21,.39),.023,"RequiredStandards",map_height)
		MapOverlay.tiles(markers,held,Color(.34,.73,.60,.40),.023,"HeldStandards",map_height)
	var events={}
	for scene in game.Fog.visible_sites(game):
		var tile=Vector2i(scene.position[0],scene.position[1])
		if scene.has(game.Anchors.FIELD):events[tile]="anchor"
		elif scene.has("floodgate"):events[tile]="floodgate"
		elif scene.has("shared_order"):
			if game.info().get("presentation","")!="valley_table":events[tile]="warrant"
			if scene.has(game.ReserveOrders.BLOCK_DECK) and selected!=null and game.pos(selected)==tile:
				var deck=game.Winch.point(scene[game.ReserveOrders.BLOCK_DECK])
				MapOverlay.tiles(markers,[deck],Color(.92,.50,.28,.72),.040,"WagonDeckPreview",map_height)
		elif scene.has("supply_post"):
			events[tile]="supply_post"
		elif scene.has("chest"):events[tile]="chest"
		elif not game.site_recruit(scene).is_empty():events[tile]="recruit"
		elif events.get(tile)!="recruit" and scene.get("refill_tonics",false):events[tile]="tonic"
		elif not events.has(tile):events[tile]="dialogue"
	for tile in game.Treasure.visible_search_clues(game,presentation_sight):
		if not events.has(tile):events[tile]="cache_clue"
	for bank in game.Fog.visible_return_wells(game):events[bank]="floodgate"
	for bank in game.Fog.visible_wet_press_banks(game,presentation_sight):events[bank]="ink_press"
	if game.Withdrawal.pending(game):
		var exit=game.Withdrawal.exit_tile(game)
		if game.Fog.known(game,exit):MapOverlay.tiles(markers,[exit],Color(.77,.32,.22,.58),.046,"CommanderWithdrawalExit",map_height)
	var berths=game.Ferries.marks(game)
	for tile in berths:events[tile]="ferry_docked" if berths[tile].moored else "ferry"
	for place in game.Parley.visible_rendezvous(game,game.Parley.ally_talks(game)):
		if not events.has(place.tile):events[place.tile]="rendezvous"
	MapOverlay.site_badges(markers,events,map_height)
	var approaches=game.reserve_landings().keys()
	for tile in game.ReserveOrders.diverted_approaches(game):
		if tile not in approaches:approaches.append(tile)
	if not approaches.is_empty() and game.Fog.active(game):
		var seen=game.Fog.sight(game)
		approaches=approaches.filter(func(point):return seen.has(point))
	for wave in game.Surrender.reports(game):
		var tile=game.pos(wave.unit)
		if tile not in approaches:approaches.append(tile)
	MapOverlay.crossing_reserve_marks(markers,approaches,map_height)
	if selected!=null and selected.team=="player" and game.can_act(selected):
		for site in game.site_events_at(game.pos(selected)):
			var preview=game.site_reserve_approaches(site)
			if preview.is_empty():continue
			MapOverlay.crossing_reserve_marks(markers,preview,map_height,true)
			break
	MapOverlay.summon_marks(markers,game.Summons.marks(game).keys(),map_height)
	var raid_exits=game.Raids.visible_exits(game,presentation_sight)
	if not raid_exits.is_empty():MapOverlay.tiles(markers,raid_exits.keys(),Color(.80,.34,.18,.45),.035,"RaidExit",map_height)
	if selected!=null and not busy:
		var trip=game.Ferries.order(game,selected)
		if not trip.is_empty() and trip.reason.is_empty():
			MapOverlay.ferry_route(markers,trip.from if trip.crossing else trip.to,trip.to if trip.crossing else trip.from)
		var door=game.Winch.paper_control(game,selected)
		if not door.is_empty():scenery.Storybook.preview_door(markers,door,map_height)
		var crossings=game.Winch.controls(game,selected)
		if game.info().get("field_setting","")==scenery.Storybook.SETTING:
			var readable=crossings.filter(func(site):return not game.Winch.ink_spent_elsewhere(game,site))
			scenery.Storybook.preview_crossings(markers,readable,map_height)
		elif not crossings.is_empty():
			var floodgate=crossings[0]
			MapOverlay.tiles(markers,game.Winch.water_span(floodgate),Color(.32,.74,.76,.4),.035,"FloodgateSpan",map_height)
			var lifts=game.Winch.lifted_span(floodgate).filter(func(tile):return game.Fog.known(game,tile))
			MapOverlay.tiles(markers,lifts,Color(.87,.42,.25,.60),.05,"LiftDeckSpan",map_height)
	var coverage=tracked_threats.coverage(game,tactics,show_danger,selected)
	var danger=coverage.counts.keys().filter(func(point):return not coverage.tracked.has(point))
	MapOverlay.tiles(markers,danger,Color(.69,.21,.31,.24),.025,"DangerRange",map_height,coverage.counts)
	MapOverlay.tiles(markers,coverage.tracked.keys(),Color(.58,.32,.76,.28),.028,"TrackedRange",map_height,coverage.counts)
	if selected!=null and not busy:
		MapOverlay.patrol_stops(markers,tactics.scouted_patrol_stops(game,selected),map_height)
	var staff_reach={}
	if game.phase=="player" and game.trials.flags.status_staves and (show_danger or not tracked_threats.units.is_empty() or (selected!=null and selected.team=="enemy")):
		var seen=game.Fog.sight(game) if game.Fog.active(game) else null
		for enemy in game.Fog.enemies(game,seen):
			if not show_danger and not is_same(enemy,selected) and not tracked_threats.contains(enemy):continue
			var threats=tactics.staff_threatened_tiles(game,enemy,seen)
			for point in threats:
				var art=threats[point]
				if not staff_reach.has(point):staff_reach[point]=[]
				if art not in staff_reach[point]:staff_reach[point].append(art)
	MapOverlay.staff_threats(markers,staff_reach.keys(),map_height)
	if is_instance_valid(terrain_card):
		terrain_card.set_attack_reach(coverage.counts)
		terrain_card.set_staff_reach(staff_reach)
	if cursor_visible:draw_map_cursor()
	if selected!=null and game.Canto.eligible(game,selected):
		MapOverlay.tiles(markers,game.Canto.destinations(game,selected).keys(),Color(.20,.63,.87,.47),.041,"CantoRange",map_height)
		return
	if selected==null or selected.team!="player" or selected.acted:return
	if not scout_targets.is_empty():
		game.Fog.draw_staff_aim(markers,scout_targets,cursor_tile,map_height)
		return
	if drop_mode:
		MapOverlay.tiles(markers,game.DeathDoor.drop_positions(game,selected) if staff_recipient.is_empty() else game.StaffArts.destinations(game,selected,staff_recipient),Color(.86,.66,.23,.42),.039,"DropTargets",map_height)
		if not staff_recipient.is_empty() and game.StaffArts.name_for(game,selected)==game.StaffArts.TETHER_ART:
			MapOverlay.tiles(markers,[game.pos(staff_recipient)],Color(.43,.55,.81,.52),.042,"TetherTarget",map_height)
			preview_route(cursor_tile)
		return
	var probe=selection_can_move() and game.Fog.can_probe(game,selected)
	var range_map=game.reachable(selected,null,-1,probe) if selection_can_move() else {game.pos(selected):0}
	var move_tiles=range_map.keys()
	if probe:
		var known=game.Fog.sight(game)
		move_tiles=move_tiles.filter(func(tile):return known.has(tile))
		var unknown=range_map.keys().filter(func(tile):return not known.has(tile))
		var trail=MapOverlay.tiles(markers,unknown,Color(.26,.69,.67,.48),.039,"UnscoutedMovementRange",map_height)
		if trail!=null:
			var paint=trail.material_override.duplicate() as StandardMaterial3D
			paint.render_priority=1
			trail.material_override=paint
	MapOverlay.tiles(markers,move_tiles,Color(.18,.49,.85,.30),.032,"MovementRange",map_height)
	if selection_can_move():
		var guard_lines=game.visible_guard_lines(selected)
		MapOverlay.guard_stops(markers,move_tiles.filter(func(point):return point!=game.pos(selected) and guard_lines.has(point)),map_height)
	var healing=selected.weapon=="staff"
	var reach=ActionRange.tiles(game,selected,range_map)
	for point in range_map:reach.erase(point)
	if game.Fog.active(game):
		var seen=game.Fog.sight(game)
		for point in reach.keys():
			if not seen.has(point):reach.erase(point)
	MapOverlay.tiles(markers,reach.keys(),Color(.22,.68,.45,.23) if healing else Color(.88,.40,.14,.23),.035,"HealingReach" if healing else "ActionReach",map_height)
	var targets=[]
	var candidates=game.units.filter(func(unit):return unit.team==selected.team) if healing else game.Fog.enemies(game)
	for unit in candidates:
		if game.can_heal(selected,unit) if healing else game.can_attack(selected,unit):targets.append(game.pos(unit))
	MapOverlay.tiles(markers,targets,Color(.25,.78,.49,.40) if healing else Color(.87,.29,.16,.38),.039,"HealingTargets" if healing else "AttackRange",map_height)
	if not healing:
		var patients=game.units.filter(func(unit):return game.DeathDoor.can_rescue(game,selected,unit))
		MapOverlay.tiles(markers,patients.map(func(unit):return game.pos(unit)),Color(.86,.66,.23,.42),.039,"RescueTargets",map_height)

func clear_enemy_order_preview():
	var previous=markers.get_node_or_null("EnemyOrderPreview")
	if previous==null:return
	markers.remove_child(previous)
	previous.queue_free()

func add_enemy_order_preview(enemy: Dictionary):
	var toggle=CheckButton.new()
	toggle.name="PreviewEnemyOrder"
	toggle.text="Preview order"
	toggle.custom_minimum_size.y=40
	toggle.tooltip_text="Preview this enemy at the start of the hostile phase. Earlier orders may change their plan."
	interface_audio.watch(toggle)
	side.add_child(toggle)
	toggle.add_theme_stylebox_override("hover_pressed",toggle.get_theme_stylebox("pressed","TitleAction"))
	toggle.add_theme_color_override("font_hover_pressed_color",InterfaceSkin.LIGHT)
	var summary=label_in(side,"",15,GOLD)
	summary.name="EnemyOrderSummary";summary.hide()
	toggle.toggled.connect(func(enabled):
		clear_enemy_order_preview()
		summary.visible=enabled
		if not enabled:return
		var order=tactics.preview_enemy_order(game,enemy)
		if order.is_empty():
			summary.text="No order expected this phase."
			return
		var marker=Node3D.new()
		marker.name="EnemyOrderPreview"
		markers.add_child(marker)
		MapOverlay.route(marker,order.path,map_height,Color("ffe4ce"))
		if not order.path.is_empty():
			MapOverlay.tiles(marker,[order.position],Color(.92,.55,.42,.40),.058,"OrderDestination",map_height)
		if not order.recipient.is_empty():
			MapOverlay.tiles(marker,[order.recipient.position],Color(.91,.37,.36,.55),.061,"OrderTarget",map_height)
		if marker.get_child_count()>0:
			var ink: StandardMaterial3D=marker.get_child(0).material_override.duplicate()
			ink.render_priority=2
			for overlay in marker.get_children():overlay.material_override=ink
		var verbs={"attack":"Attack","breach":"Strike a barrier","chest_raid":"Raid the chest","commander_withdrawal":"Withdraw",
			"erase_ink":"Erase the ink road","lower_drawbridge":"Work the drawbridge winch","heal":"Heal","invoke":"Invoke a staff","siege":"Fire a siege bell","snuff_signal":"Darken a signal",
			"steal_tonic":"Steal a tonic","strike_decoy":"Strike the decoy","supply_raid":"Raid the supply post","tonic":"Use a tonic"}
		if order.action=="wait":
			summary.text="Hold position." if order.path.is_empty() else "Move to (%d, %d)."%[order.position.x,order.position.y]
		else:
			summary.text=verbs.get(order.action,"Move")
			if not order.recipient.is_empty():summary.text+=" · "+order.recipient.name)

func toggle_danger():
	if busy or screen!="battle":return
	show_danger=not show_danger;highlight();update_side()

func toggle_tracked_threat():
	if busy or screen!="battle" or game.phase!="player":return
	if tracked_threats.toggle(game,selected):highlight();update_side()

func cancel_battle_input():
	if not scout_targets.is_empty():cancel_scout_staff()
	elif drop_mode:cancel_drop()
	else:cancel_selection()

func skip_battle_playback():
	if chapter_card_active:chapter_card_skip=true
	elif phase_banner_active:phase_skip=true
	else:
		var playback=ui.get_node_or_null("CombatPlayback")
		if playback!=null:playback.request_skip()
		else:skip_combat=true

func available_controller_buttons(parent: Control) -> Array[Node]:
	return parent.find_children("*","Button",true,false).filter(func(button):
		return button.is_visible_in_tree() and not button.disabled and button.focus_mode!=Control.FOCUS_NONE)

func battle_controller_button(event: InputEventJoypadButton) -> bool:
	var button=event.button_index
	if screen=="battle_menu":
		if button not in [JOY_BUTTON_B,JOY_BUTTON_START]:return false
		if event.pressed:interface_audio.cue("back");close_battle_menu()
		return true
	if screen!="battle":return false
	if busy:
		if event.pressed and button==JOY_BUTTON_START:
			if is_instance_valid(reward_panel):reward_panel.request_continue();reward_skip=true
			else:skip_battle_playback()
		return true
	if game.phase!="player":return true
	var directions={JOY_BUTTON_DPAD_UP:Vector2i.UP,JOY_BUTTON_DPAD_DOWN:Vector2i.DOWN,
		JOY_BUTTON_DPAD_LEFT:Vector2i.LEFT,JOY_BUTTON_DPAD_RIGHT:Vector2i.RIGHT}
	if button not in [JOY_BUTTON_A,JOY_BUTTON_B,JOY_BUTTON_X,JOY_BUTTON_Y,JOY_BUTTON_LEFT_SHOULDER,JOY_BUTTON_RIGHT_SHOULDER,JOY_BUTTON_START] and not directions.has(button):return false
	if event.pressed and not battle_input_controller:
		battle_input_controller=true
		update_battle_hint()
	if is_instance_valid(field_map) and field_map.has_focus():
		var chart_key={JOY_BUTTON_DPAD_UP:KEY_UP,JOY_BUTTON_DPAD_DOWN:KEY_DOWN,
			JOY_BUTTON_DPAD_LEFT:KEY_LEFT,JOY_BUTTON_DPAD_RIGHT:KEY_RIGHT,JOY_BUTTON_A:KEY_ENTER,JOY_BUTTON_B:KEY_ESCAPE}.get(button)
		if chart_key!=null:
			if event.pressed:field_map.navigate(chart_key)
			return true
	if battle_orders_focused and (button==JOY_BUTTON_A or directions.has(button)):
		if button==JOY_BUTTON_A:return false
		if event.pressed:
			var commands=available_controller_buttons(side)
			var current=commands.find(get_viewport().gui_get_focus_owner())
			if not commands.is_empty():
				var step=-1 if button in [JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_LEFT] else 1
				commands[posmod(current+step,commands.size())].grab_focus()
		return true
	if not event.pressed:return true
	match button:
		JOY_BUTTON_START:
			battle_orders_focused=false
			show_battle_menu()
		JOY_BUTTON_Y,JOY_BUTTON_B:
			if battle_orders_focused:
				battle_orders_focused=false
				get_viewport().gui_release_focus()
				interface_audio.cue("back")
				update_battle_hint()
			elif button==JOY_BUTTON_B:
				if selected!=null:interface_audio.cue("back")
				cancel_battle_input()
			else:
				var commands=available_controller_buttons(side)
				if not commands.is_empty():
					battle_orders_focused=true
					commands[0].grab_focus()
					interface_audio.cue("select")
					update_battle_hint()
		JOY_BUTTON_A:activate_map_cursor()
		JOY_BUTTON_X:toggle_danger()
		JOY_BUTTON_LEFT_SHOULDER,JOY_BUTTON_RIGHT_SHOULDER:
			var step=-1 if button==JOY_BUTTON_LEFT_SHOULDER else 1
			if target==null:cycle_ready_ally(step)
			else:cycle_attack_target(step)
		_:move_map_cursor(directions[button])
	return true

func _input(event):
	if valley_reveal_active:
		if event is InputEventKey and event.pressed and not event.echo:
			if event.keycode==KEY_TAB:valley_reveal_skip=true
			elif event.keycode==KEY_ESCAPE and screen=="editor_reveal_preview":
				editor_reveal_close_pending=true;valley_reveal_skip=true
		if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed:valley_reveal_skip=true
		if event is InputEventJoypadButton and event.button_index==JOY_BUTTON_START and event.pressed:valley_reveal_skip=true
		get_viewport().set_input_as_handled();return
	if event is InputEventJoypadButton:
		if battle_controller_button(event):get_viewport().set_input_as_handled();return
		if screen=="dialogue" and dialogue_stage.history!=null and event.button_index in [JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_DOWN]:
			if event.pressed:dialogue_stage.history.navigate(KEY_UP if event.button_index==JOY_BUTTON_DPAD_UP else KEY_DOWN)
			get_viewport().set_input_as_handled();return
		if screen not in ["battle","dialogue"] and event.pressed and event.button_index in [JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_DOWN,JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_A] and get_viewport().gui_get_focus_owner()==null:
			var choices=available_controller_buttons(ui)
			if not choices.is_empty():
				choices[0].grab_focus()
				get_viewport().set_input_as_handled();return
	if screen=="battle" and not busy and battle_input_controller and (event is InputEventKey or event is InputEventMouseButton) and event.pressed:
		battle_input_controller=false
		if battle_orders_focused:get_viewport().gui_release_focus()
		battle_orders_focused=false
		update_battle_hint()
	if screen=="dialogue" and event is InputEventKey and dialogue_stage.history!=null and event.keycode in [KEY_UP,KEY_DOWN,KEY_PAGEUP,KEY_PAGEDOWN,KEY_HOME,KEY_END]:
		if event.pressed:dialogue_stage.history.navigate(event.keycode)
		get_viewport().set_input_as_handled();return
	var dialogue_button=event is InputEventJoypadButton and event.button_index in [JOY_BUTTON_A,JOY_BUTTON_B,JOY_BUTTON_START]
	if screen=="dialogue" and (dialogue_button or (event is InputEventKey and event.keycode in [KEY_SPACE,KEY_ENTER,KEY_ESCAPE,KEY_H])):
		# Handle both edges before GUI buttons: their release must not advance twice.
		get_viewport().set_input_as_handled()
		if event.is_pressed() and not event.is_echo():
			var skip=event.button_index==JOY_BUTTON_START if dialogue_button else event.keycode==KEY_ESCAPE
			if dialogue_stage.history!=null:dialogue_stage.close_history()
			elif dialogue_button and event.button_index==JOY_BUTTON_B:return
			elif (not dialogue_button and event.keycode==KEY_H) or (dialogue_stage.history_button.has_focus() and not skip):show_dialogue_history()
			elif skip or dialogue_stage.skip_button.has_focus():finish_dialogue()
			else:advance_dialogue()
		return
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_MIDDLE and not event.pressed:map_navigation.dragging=false
	if screen=="battle_menu" and event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_ESCAPE,KEY_M]:
		interface_audio.cue("back");close_battle_menu();get_viewport().set_input_as_handled();return
	if screen=="battle" and not busy and game.phase=="player" and event is InputEventKey and event.pressed:
		if is_instance_valid(field_map) and field_map.navigate(event.keycode,event.echo):
			get_viewport().set_input_as_handled();return
		if event.keycode==KEY_M and not event.echo:show_battle_menu();get_viewport().set_input_as_handled();return
		if event.keycode==KEY_V and not event.echo and terrain_card.show_survey:
			open_battle_atlas("OpenBattleAtlas");get_viewport().set_input_as_handled();return
		if event.keycode==KEY_HOME:map_camera();get_viewport().set_input_as_handled();return
		if event.keycode==KEY_F and not event.echo:
			if event.shift_pressed:focus_map_company()
			else:focus_map_unit()
			get_viewport().set_input_as_handled();return
		if event.keycode==KEY_I and not event.echo:
			if event.shift_pressed:
				if not field_map_enabled:toggle_field_map()
				if is_instance_valid(field_map):field_map.grab_focus()
			else:toggle_field_map()
			get_viewport().set_input_as_handled();return
		if event.keycode in [KEY_EQUAL,KEY_PLUS,KEY_MINUS]:
			var anchor=camera.unproject_position(map_position(cursor_tile)) if cursor_visible else Vector2((ui.size.x-325)*.5,ui.size.y*.5)
			map_navigation.zoom(-1 if event.keycode==KEY_MINUS else 1,anchor);get_viewport().set_input_as_handled();return
		var steps={KEY_LEFT:Vector2i.LEFT,KEY_RIGHT:Vector2i.RIGHT,KEY_UP:Vector2i.UP,KEY_DOWN:Vector2i.DOWN}
		if steps.has(event.keycode):
			move_map_cursor(steps[event.keycode]);get_viewport().set_input_as_handled();return
		if event.keycode in [KEY_Q,KEY_E] and not event.echo:
			cycle_ready_ally(-1 if event.keycode==KEY_Q else 1);get_viewport().set_input_as_handled();return
		if event.keycode==KEY_T and not event.echo:
			toggle_tracked_threat();get_viewport().set_input_as_handled();return
		if event.keycode in [KEY_BRACKETLEFT,KEY_BRACKETRIGHT] and not event.echo and cycle_attack_target(1 if event.keycode==KEY_BRACKETRIGHT else -1):
			get_viewport().set_input_as_handled();return
		if event.keycode in [KEY_X,KEY_Y] and not event.echo and cycle_attack_weapon(1 if event.keycode==KEY_X else -1):
			get_viewport().set_input_as_handled();return
		if event.keycode==KEY_G and not event.echo and focus_next_standard():
			get_viewport().set_input_as_handled();return
		if event.keycode==KEY_J and not event.echo:
			if drop_mode and not staff_recipient.is_empty():focus_next_staff_landing()
			else:focus_next_site()
			get_viewport().set_input_as_handled();return
		if event.keycode==KEY_H and not event.echo and not game.Parley.ally_talks(game).is_empty():
			focus_next_conversation();get_viewport().set_input_as_handled();return
		if event.keycode==KEY_K and not event.echo:
			focus_next_downed();get_viewport().set_input_as_handled();return
		if event.keycode==KEY_L and not event.echo and not terrain_card.places.is_empty():
			focus_next_landmark();get_viewport().set_input_as_handled();return
	if is_instance_valid(reward_panel) and event is InputEventKey and event.pressed and event.keycode in [KEY_SPACE,KEY_ENTER,KEY_TAB]:
		if not event.echo:reward_panel.request_continue();reward_skip=true
		get_viewport().set_input_as_handled();return
	if screen=="battle" and busy and event is InputEventKey and event.pressed and event.keycode==KEY_TAB:
		skip_battle_playback()
		get_viewport().set_input_as_handled()

func _unhandled_input(event):
	var back=event.is_action_pressed(&"ui_cancel")
	if screen=="campaign_editor" and back:
		var audition=campaign_editor.get_node_or_null("EditorScorePreview")
		if audition!=null and audition.visible:audition.queue_free()
		else:close_campaign_editor()
		get_viewport().set_input_as_handled();return
	if screen=="formation" and event is InputEventKey and event.pressed and event.keycode==KEY_R:
		if not event.echo:
			var toggle=ui.find_child("FormationAllReach",true,false)
			if not toggle.disabled:
				toggle.button_pressed=not toggle.button_pressed;interface_audio.cue("select")
		get_viewport().set_input_as_handled();return
	if screen in ["options","save_transfer"] and back:
		interface_audio.cue("back")
		if screen=="options":close_options()
		else:close_save_transfer()
		get_viewport().set_input_as_handled();return
	if screen=="music_room" and back:
		interface_audio.cue("back");close_music_room();get_viewport().set_input_as_handled();return
	if screen=="debug_encounters" and back:
		close_debug_encounters();get_viewport().set_input_as_handled();return
	if screen=="debug_retry_deployment" and back:
		show_debug_report();get_viewport().set_input_as_handled();return
	if screen=="debug_checkpoint_comparison" and back:
		close_debug_checkpoint_comparison();get_viewport().set_input_as_handled();return
	if screen in ["debug_report","debug_experiments","debug_dialogue"] and back:
		show_debug_tools(options_return);get_viewport().set_input_as_handled();return
	if screen in ["triage","field_assists","emergency_evacuation","battalion_order","rally_order","rally_song","siege_bell","surrender","barrier","reserve_reports","field_pack","field_armory","staff_arts","tile_units"] and back:
		show_battle();get_viewport().set_input_as_handled();return
	if screen=="phase_losses" and back:
		close_phase_losses();get_viewport().set_input_as_handled();return
	if screen=="debug_tools" and back:
		show_options(options_return);get_viewport().set_input_as_handled();return
	if screen in ["withdrawal","smite","reposition"] and back:
		close_field_assist_forecast();get_viewport().set_input_as_handled();return
	if screen in ["credits","campaign_rules"] and back:
		interface_audio.cue("back");show_title();get_viewport().set_input_as_handled();return
	if screen in ["model","arena_preview"] and back:
		interface_audio.cue("back");close_model_view();get_viewport().set_input_as_handled();return
	if screen=="promotion_reveal" and back:
		ui.find_child("TrainingRevealAction",true,false).pressed.emit()
		get_viewport().set_input_as_handled();return
	if screen=="editor_reveal_preview" and back:
		interface_audio.cue("back");close_editor_reveal_preview();get_viewport().set_input_as_handled();return
	if screen=="retreat_route" and back:
		interface_audio.cue("back");close_retreat_route();get_viewport().set_input_as_handled();return
	if screen=="rally_company" and back:
		interface_audio.cue("back");close_rally_company();get_viewport().set_input_as_handled();return
	if screen=="rally_enemies" and back:
		interface_audio.cue("back");close_rally_enemies();get_viewport().set_input_as_handled();return
	if screen=="battle_route" and (back or (event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_V)):
		interface_audio.cue("back");close_battle_route();get_viewport().set_input_as_handled();return
	if screen in ["dossier","campaign_route","campaign_trials","field_reports","formation","sparring","sparring_result"] and back:
		interface_audio.cue("back")
		if screen=="campaign_trials" and game.completed:show_ending()
		else:show_camp()
		get_viewport().set_input_as_handled();return
	if screen=="dialogue" and event is InputEventKey:return
	if event is InputEventKey and event.pressed:
		if event.keycode==KEY_TAB:skip_combat=true
		if screen=="battle" and not busy and not event.echo:
			if event.keycode==KEY_ESCAPE:
				if selected!=null:interface_audio.cue("back")
				cancel_battle_input()
			if event.keycode==KEY_SPACE:end_turn()
			if event.keycode==KEY_R:toggle_danger()
			if event.keycode==KEY_W and not event.echo:wait_action()
			if event.keycode==KEY_ENTER and not event.echo:activate_map_cursor();get_viewport().set_input_as_handled()
	if screen!="battle" or busy or game.phase!="player":return
	if event is InputEventMouseMotion:
		if map_navigation.dragging:map_navigation.drag(event.position);return
		var tile=map_tile_at(event.position)
		preview_route(tile if tile!=null else Vector2i(-1,-1))
	if event is InputEventMouseButton and event.pressed:
		if event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			map_navigation.zoom(1 if event.button_index==MOUSE_BUTTON_WHEEL_UP else -1,event.position);return
		if event.button_index==MOUSE_BUTTON_MIDDLE:map_navigation.begin_drag(event.position);return
		if event.button_index==MOUSE_BUTTON_RIGHT:
			cancel_battle_input()
			return
		if event.button_index!=MOUSE_BUTTON_LEFT:return
		if not scout_targets.is_empty() or drop_mode:
			var aim=map_tile_at(event.position)
			if aim!=null:click_tile(aim)
			return
		cursor_visible=false;highlight()
		var patient=carried_healing_target_at(event.position)
		if patient!=null:
			show_triage(patient);get_viewport().set_input_as_handled();return
		var picked=pick_map_unit(event.position)
		if picked!=null:click_tile(game.pos(picked));return
		var tile=map_tile_at(event.position)
		if tile!=null:click_tile(tile)

func map_tile_at(point: Vector2):
	return MapSurface.tile_at_ray(camera.project_ray_origin(point),camera.project_ray_normal(point),game.board_size(),map_height)

func carried_healing_target_at(point: Vector2):
	if drop_mode or selected==null or selected.weapon!="staff" or not game.can_act(selected):return null
	for carrier in game.living("player"):
		var visual=unit_nodes.get(carrier.id)
		if not is_instance_valid(visual) or not visual.carry_screen_bounds(camera).has_point(point):continue
		var patient=game.DeathDoor.passenger(game,carrier)
		if patient!=null and game.can_heal(selected,patient):return patient
	return null

func pick_map_unit(point: Vector2):
	var picked=null;var front=-INF
	for unit in game.units:
		if (unit.hp<=0 and not game.DeathDoor.downed(unit)) or not unit_nodes.has(unit.id):continue
		var actor=unit_nodes[unit.id]
		if not actor.visible:continue
		if actor.commander_screen_bounds(camera).has_point(point) or actor.rescue_screen_bounds(camera).has_point(point) or actor.carry_screen_bounds(camera).has_point(point) or actor.shared_screen_bounds(camera).has_point(point):return unit
		if not actor.screen_bounds(camera).has_point(point):continue
		var depth=camera.unproject_position(actor.global_position).y
		if depth>front:picked=unit;front=depth
	return picked

func cancel_selection():
	clear_forecast_fighters()
	staff_recipient={};drop_mode=false
	scout_targets.clear();folding_runner=false
	var moved_back=selected!=null and origin!=null and game.undo_move(selected)
	selected=null;target=null;origin=null
	if moved_back:refresh_pieces()
	highlight();update_side()

func selection_can_move() -> bool:
	return selected!=null and selected.team=="player" and origin==null and not selected.get("moved",false) and game.can_act(selected)

func click_tile(p: Vector2i,unit_id=""):
	if busy or not action_save_ready():return
	if is_instance_valid(terrain_card):terrain_card.inspect(game,p,selected)
	if not scout_targets.is_empty():
		cursor_visible=true;cursor_tile=p;highlight();update_side()
		return
	if drop_mode:
		if not staff_recipient.is_empty():
			if p in game.StaffArts.destinations(game,selected,staff_recipient):cast_staff_art(staff_recipient,p)
		elif selected!=null and p in game.DeathDoor.drop_positions(game,selected):drop_ally(p)
		return
	if selected!=null and game.Canto.eligible(game,selected) and (p==game.pos(selected) or game.at(p)==null):
		mounted_retreat(p);return
	var known=game.Fog.known(game,p)
	if not known and (not selection_can_move() or not game.Fog.can_probe(game,selected)):return
	if known and selected!=null and selected.team=="player":
		for site in game.Barriers.targets(game,selected):
			if not game.Barriers.is_bridge(site) and game.Barriers.point(site)==p:
				show_wall_forecast(site);return
	var occupants=game.occupants(p) if known else []
	if occupants.size()>1 and unit_id.is_empty():show_tile_units(p);return
	var u=game.at(p) if known else null
	if not unit_id.is_empty():
		var chosen=occupants.filter(func(unit):return unit.id==unit_id)
		if chosen.is_empty():return
		u=chosen[0]
	if selected!=null and selected.team=="player" and not selected.acted and u!=null:
		if game.can_attack(selected,u):target=u;update_side();return
		if game.can_heal(selected,u):
			var before=game.progress_snapshot()
			var bonds_before=game.supports.state.duplicate(true);var participant=selected.id
			var old_hp=u.hp;var old_position=game.pos(u)
			if game.heal(selected,u):
				var exchange=Commanders.take_exchange(game,"heal",selected,u)
				if not checkpoint_action("heal"):return
				if game.pos(u)!=old_position:refresh_pieces()
				busy=true;update_side();await staff_healing(selected,u,u.hp-old_hp,before,"",exchange);await show_progress(before,bonds_before,participant);busy=false;finish_action();return
		if game.DeathDoor.can_rescue(game,selected,u):show_triage(u);return
	if u!=null and u.team!="enemy":
		cancel_selection();selected=u;play_sfx("select");highlight();update_side();return
	if u!=null and u.team=="enemy" and (selected==null or selected.team!="player"):
		selected=u;target=null;play_sfx("select");highlight();update_side();return
	if u==null and selection_can_move():
		origin=game.pos(selected)
		var before_sight=game.Fog.sight(game)
		var march=game.field_move(selected,p)
		if march.is_empty():origin=null;return
		if not checkpoint_action("scouting contact" if march.stopped else "move"):return
		target=null
		await present_friendly_movement(selected,march.path,march.get("passed",[]))
		if march.stopped:
			show_notice("%s encountered a patrol. Action spent."%selected.name)
			await finish_action()
		else:
			refresh_pieces();highlight();update_side()
			show_scouting_feedback(before_sight)
			if march.has("held_by"):show_notice("%s held the line. %s can still act."%[march.held_by,selected.name])

func rebuild_terrain_map(keep_inspection=false,presentation_sight=null):
	var view=map_navigation.capture_view()
	var facings=map_facings.duplicate()
	var inspected=cursor_visible
	make_map(false,presentation_sight)
	camera.projection=view.projection;camera.fov=view.fov
	map_navigation.apply_return(1.0,view,view);map_navigation.zoom_goal=view.size
	map_facings=facings
	for id in unit_nodes:unit_nodes[id].rest_pose(facings.get(id,"south"))
	if keep_inspection:cursor_visible=inspected

func sync_field_weather():
	if world.get_meta("scheduled_rain",false)==game.Rain.active(game) and world.get_meta("scheduled_snow",false)==game.Snow.active(game) and world.get_meta("nightfall",false)==game.Fog.nightfall(game):return
	var before=world.get_node_or_null("AmbientDrift")
	var elapsed: float=before.elapsed if before!=null else 0.0
	var kind: String=before.kind if before!=null else ""
	rebuild_terrain_map(true)
	var after=world.get_node_or_null("AmbientDrift")
	if after!=null and after.kind==kind:after.seek_elapsed(elapsed)

func draw_paper_door():
	if busy or selected==null or not action_save_ready():return
	var sight=game.Fog.sight(game) if game.Fog.active(game) else null
	var painter=selected
	var site=game.Winch.draw_door(game,painter)
	if site.is_empty():return
	rebuild_terrain_map(true,sight)
	if not checkpoint_action("draw_paper_door"):return
	busy=true;skip_combat=false
	show_battle(sight)
	battle_hint.text="Tab · Skip brush animation";arrange_battle_hint()
	var wall=game.Winch.point(site.opens_tile)
	var landing=wall*2-game.pos(painter)
	var overhead=map_navigation.capture_view()
	var actor=unit_nodes.get(painter.id)
	if is_instance_valid(actor):
		map_navigation.focus_subjects([actor],map_navigation.safe_rect(),11.5)
		actor.act_toward(wall,game.pos(painter))
		map_facings[painter.id]=actor.player.facing
	else:pan_to_folio_path(game.pos(painter),landing)
	await scenery.Storybook.draw_door(scenery,world,site,play_sfx.bind("folio-fold"),func():return skip_combat)
	if is_instance_valid(actor):actor.rest_pose()
	await reveal_folio_path(sight,landing)
	var close_view=map_navigation.capture_view()
	var pullback=map_navigation.return_from_combat(close_view,overhead,.30)
	if not await combat_wait(pullback):map_navigation.apply_return(1.0,close_view,overhead)
	skip_combat=false
	if not site.lines.is_empty():
		var done=[false]
		show_dialogue(site.lines,func():done[0]=true,"opening",game.chapter,true)
		while not done[0]:await get_tree().process_frame
	show_battle();busy=false
	if sight==null:show_notice("Door drawn. Both armies can pass.")
	await finish_action(sight,"Door drawn. Both armies can pass.")

func pan_to_folio_path(start: Vector2i,landing: Vector2i):
	var first=map_position(start);var last=map_position(landing)
	map_navigation.frame_action([first,last,first+Vector3.UP*1.4,last+Vector3.UP*.9],action_occlusion(),.18,Vector2(42,34))

func reveal_folio_path(before,landing: Vector2i):
	if before==null:return
	var after=game.Fog.sight(game)
	game.Fog.draw(markers,game,map_height,world,after)
	var had_wash=false
	if not skip_combat:
		var wash=game.Fog.receding_fog(markers,before,after,landing,map_height)
		if wash!=null:
			had_wash=true
			await combat_wait(wash)
			var fading=markers.get_node(NodePath(game.Fog.WASH_REVEAL))
			markers.remove_child(fading);fading.queue_free()
	refresh_pieces(after)
	scenery.Storybook.refresh_sites(world,game,after)
	objective_label.text=battle_objective_text(after)
	if had_wash and not skip_combat:await combat_pause(.36)

func lower_floodgate(route_id=""):
	if busy or selected==null or not action_save_ready():return
	var control_tile=game.pos(selected)
	var painter_name: String=selected.name
	var control=game.Winch.control(game,selected,route_id)
	if control.is_empty():return
	var repaint=game.site_scene_token(control) in game.story_seen
	var ink=game.info().get("field_setting","")==scenery.Storybook.SETTING
	var rewrite=game.Winch.rewrite_source(game,control)
	var before_sight=game.Fog.sight(game) if ink and game.Fog.active(game) else null
	var site=game.Winch.lower(game,selected,control.id)
	if site.is_empty():return
	var linked=site.floodgate.has("raises")
	if rewrite.is_empty():rebuild_terrain_map(false,before_sight)
	cursor_tile=control_tile;cursor_visible=true
	var reason="draw_ink_road" if ink else "switch_decks" if linked else "lower_floodgate"
	if not rewrite.is_empty():reason="redirect_ink_road"
	if not checkpoint_action(reason):
		if not rewrite.is_empty():rebuild_terrain_map(true)
		return
	busy=true
	if linked:await present_linked_decks(site)
	if ink:
		skip_combat=false
		show_battle(before_sight)
		battle_hint.text="Tab · Skip brush animation";arrange_battle_hint()
		var from_far=game.Winch.has_return_well(site) and control_tile==game.Winch.far_bank(site)
		var span=game.Winch.water_span(site)
		var landing=game.Winch.point(site.position) if from_far else game.Winch.far_bank(site)
		if not rewrite.is_empty():
			pan_to_folio_path(control_tile,game.Winch.far_bank(rewrite))
			await scenery.Storybook.blot_crossing(scenery,world,rewrite,true,play_sfx.bind("folio-stroke"),func():return skip_combat)
			rebuild_terrain_map(true,before_sight)
			show_battle(before_sight)
			battle_hint.text="Tab · Skip brush animation";arrange_battle_hint()
		pan_to_folio_path(control_tile,landing)
		var brush_user=unit_nodes.get(selected.id)
		if brush_user!=null:
			var lead: Vector2i=span[-1] if from_far else span[0]
			brush_user.act_toward(lead,control_tile)
			map_facings[selected.id]=brush_user.player.facing
		await scenery.Storybook.draw_crossing(scenery,world,site,play_sfx.bind("folio-stroke"),func():return skip_combat,from_far)
		if is_instance_valid(brush_user):brush_user.rest_pose()
		await reveal_folio_path(before_sight,landing)
		skip_combat=false
	if not repaint and not site.lines.is_empty():
		var finished=[false]
		show_dialogue(StorySurvivors.with_visitor(site.lines,painter_name),func():finished[0]=true,"opening",game.chapter,true)
		while not finished[0]:await get_tree().process_frame
	show_battle()
	highlight()
	var warning="" if repaint else game.site_reserve_warning(site)
	var ink_risk=game.Winch.eraser_warning(game,site)
	var deadline=int(game.ink_deadlines.get(site.id,0))
	if before_sight==null and deadline==0:
		if not ink_risk.is_empty():show_notice(ink_risk,3.2)
		elif warning.is_empty():
			show_notice("The ink has dried. Both armies can cross." if ink else "Decks switched. The old span is raised." if linked else "Deck lowered. Both armies can cross.")
		else:show_notice(warning,3.2)
	busy=false
	var report=""
	if before_sight!=null:
		report="The ink lights both banks." if game.Winch.has_return_well(site) else "The ink lights the far bank." if int(site.floodgate.get("light_radius",0))>0 else "Road painted. Both armies can cross."
		var light_deadline=int(game.bank_light_deadlines.get(site.id,0))
		if light_deadline>0:report+=" Extra light fades on turn %d."%light_deadline
		if not ink_risk.is_empty():report+=" "+ink_risk
		elif not warning.is_empty():report+=" "+warning+"."
	if deadline>0:
		report=("Road painted. " if report.is_empty() else report+" ")+"Ink fades on turn %d if clear."%deadline
		if before_sight==null:show_notice(report)
	if not rewrite.is_empty():
		var message="Ink redirected. The old road closes."
		if before_sight==null:show_notice(message)
		else:report=message+" "+report
	await finish_action(before_sight,report)

func present_linked_decks(site: Dictionary):
	var rising=world.get_node_or_null("RaisedDeck_%s/DeckLeaf"%site.id)
	var lowering=world.get_node_or_null("LoweredDeck_%s/DeckLeaf"%site.id)
	if rising==null or lowering==null:return
	var angle=game.Winch.RAISED_ANGLE
	rising.rotation.z=0;lowering.rotation.z=angle
	skip_combat=false;show_battle()
	battle_hint.text="Tab · Skip winch";arrange_battle_hint()
	var spans=game.Winch.water_span(site)+game.Winch.lifted_span(site)
	await frame_map_action(spans.map(func(tile):return {"x":tile.x,"y":tile.y}))
	if not skip_combat:
		play_sfx("guard")
		var swing=create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		swing.tween_property(rising,"rotation:z",angle,.62)
		swing.tween_property(lowering,"rotation:z",0.0,.62)
		await combat_wait(swing)
	rising.rotation.z=angle;lowering.rotation.z=0
	skip_combat=false

func blot_ink_road(site: Dictionary):
	if busy or selected==null or not action_save_ready():return
	var bank=game.pos(selected)
	if not game.Winch.blot(game,selected,site) or not checkpoint_action("blot_ink_road"):return
	busy=true
	show_battle()
	await present_ink_erasure(site,bank==game.Winch.far_bank(site))
	show_battle()
	cursor_tile=bank;cursor_visible=true
	show_notice("Ink road blotted. Redraw it from the inkwell.")
	busy=false
	await finish_action()

func press_ink_road(site: Dictionary):
	if busy or selected==null or not action_save_ready():return
	var sight=game.Fog.sight(game) if game.Fog.active(game) else null
	var landing=game.pos(selected)
	if not game.Winch.press(game,selected,site) or not checkpoint_action("press_ink_road"):return
	busy=true;skip_combat=false
	var leaf=world.get_node_or_null("InkPress_%s/PressLeaf"%site.id)
	show_battle(sight)
	if leaf!=null:
		var actor=unit_nodes.get(selected.id)
		if is_instance_valid(actor):actor.act_toward(game.Winch.water_span(site)[-1],landing)
		play_sfx("folio-fold")
		var swing=create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		swing.tween_property(leaf,"rotation:z",.06,.32)
		await combat_wait(swing)
		if is_instance_valid(actor):actor.rest_pose()
	skip_combat=false
	rebuild_terrain_map(true)
	show_battle()
	busy=false
	var message="Ink pressed. The road stays open to both armies."
	if sight==null:show_notice(message)
	await finish_action(sight,message)

func present_ink_erasure(site: Dictionary,reverse: bool):
	skip_combat=false
	battle_hint.text="Tab · Skip blotting";arrange_battle_hint()
	await scenery.Storybook.blot_crossing(scenery,world,site,reverse,play_sfx.bind("folio-stroke"),func():return skip_combat)
	skip_combat=false
	rebuild_terrain_map(true)

func siege_supply_text(site: Dictionary) -> String:
	var remaining=game.Bells.remaining(game,site)
	var supply="bolt" if game.Bells.is_windlass(site) else "charge"
	return "%d %s%s"%[remaining,supply,"" if remaining==1 else "s"]

func show_siege_bell(site: Dictionary):
	if busy or selected==null or game.Bells.station(game,selected)!=site:return
	screen="siege_bell";reset_ui()
	var foes=game.Bells.targets(game,selected,site)
	var reach=game.Bells.range_for(site)
	var windlass=game.Bells.is_windlass(site)
	var frame=menu_panel(700,false,minf(460,162+foes.size()*52));var list=scrolling_column(frame)
	label_in(list,site.siege.name,32,GOLD)
	label_in(list,"%s · range %d–%d · no counter"%[siege_supply_text(site),reach.x,reach.y],19)
	for foe in foes:
		var damage=game.Bells.damage(game,foe,site)
		var result="Partner guard" if damage==0 else "HP %d → %d"%[foe.hp,foe.hp-damage]
		var reserve=game.commander_reserve(foe)
		if damage>=foe.hp and reserve>0:result="HP %d → %d with reserve"%[foe.hp,reserve]
		button_in(list,"%s %s · %s"%["Fire at" if windlass else "Ring for",foe.name,result],fire_siege_bell.bind(foe))
	button_in(frame,"Return to battle",show_battle)

func fire_siege_bell(foe: Dictionary):
	if selected==null or busy or not action_save_ready():return
	var growth=game.progress_snapshot();var bonds=game.supports.state.duplicate(true)
	var operator_id=selected.id
	var events=game.Bells.fire(game,selected,foe)
	if events.is_empty() or not checkpoint_action("siege"):return
	busy=true;show_battle()
	await present_siege_bell(events)
	await show_progress(growth,bonds,operator_id)
	busy=false;finish_action()

func present_siege_bell(events: Array):
	music_mix(true)
	if events[0].get("emplacement_kind","")!=game.Bells.WINDLASS:play_sfx("tide-bell")
	await map_combat_feedback(events)
	music_mix(false)
	if not events[0].first_ring:return
	var site=game.info().site_scenes.filter(func(entry):return entry.id==events[0].bell_id)[0]
	if site.lines.is_empty():return
	var done=[false]
	show_dialogue(site.lines,func():done[0]=true)
	while not done[0]:await get_tree().process_frame
	show_battle()

func show_wall_forecast(site: Dictionary):
	screen="barrier";reset_ui()
	var bridge=game.Barriers.is_bridge(site)
	var frame=menu_panel(420,false,302.0,true) if bridge else menu_panel(640)
	if bridge:frame.get_parent().name="BridgeStrikeForecast"
	label_in(frame,site.barrier.name,32,GOLD)
	var left=game.Barriers.remaining(game,site)
	var after=maxi(0,left-game.Barriers.power(selected))
	label_in(frame,"%s · %s"%[selected.name,game.item_for(selected).name],22)
	label_in(frame,"Strength %d → %d"%[left,after],24,GOLD)
	var cast_cost=game.casting_cost(game.item_for(selected))
	if cast_cost>0:label_in(frame,"Casting costs %d HP"%cast_cost,18,GOLD)
	var problem=game.Barriers.collapse_problem(game,selected,site)
	var result="The passage will open to both armies." if after==0 else "The wall will still block passage."
	if bridge:result="The bridge will collapse and block both armies." if after==0 else "Both armies can still cross after this strike."
	label_in(frame,result if problem.is_empty() else problem,18)
	var confirm=button_in(frame,"Strike deck" if bridge else "Strike wall",func():show_battle();strike_wall(site),not problem.is_empty())
	var cancel=button_in(frame,"Return to battle",show_battle)
	if bridge:
		InterfaceSkin.primary(confirm)
		InterfaceSkin.title_action(cancel)
	(confirm if problem.is_empty() else cancel).grab_focus()

func strike_wall(site: Dictionary):
	if busy or selected==null or not action_save_ready():return
	if game.Barriers.strike(game,selected,site.id).is_empty() or not checkpoint_action("breach"):return
	busy=true;await present_breach(site);busy=false
	finish_action()

func present_breach(site: Dictionary):
	var left=game.Barriers.remaining(game,site)
	var tile=game.Barriers.point(site)
	var old=world.get_node_or_null("FieldBarrier_"+site.id)
	var bridge=game.Barriers.is_bridge(site)
	if left==0 and bridge:
		if is_instance_valid(old) and game.Fog.known(game,tile):
			play_sfx("hit")
			var collapse=old.create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			for half in [old.get_node("WestDeck"),old.get_node("EastDeck")]:
				collapse.tween_property(half,"rotation:z",-.64 if half.position.x<0 else .64,.32)
				collapse.tween_property(half,"position:y",half.position.y-.26,.32)
			skip_combat=false
			await combat_wait(collapse)
			skip_combat=false
		rebuild_terrain_map(true)
	elif left==0:make_map(false)
	elif is_instance_valid(old):
		world.remove_child(old);old.queue_free()
		game.Barriers.build(scenery,world,game,site)
	var visible=game.Fog.known(game,tile)
	if not visible:return
	if not bridge or left>0:play_sfx("hit")
	var change=" collapsed." if bridge else " is open."
	show_notice("%s · %d strength left"%[site.barrier.name,left] if left>0 else site.barrier.name+change)
	if left==0 and not site.lines.is_empty():
		var done=[false]
		show_dialogue(site.lines,func():done[0]=true)
		while not done[0]:await get_tree().process_frame
		show_battle()

func show_surrender(foe: Dictionary,ceasefire=false):
	if busy or selected==null:return
	var eligible=game.Surrender.can_truce(game,selected,foe) if ceasefire else game.Surrender.can_accept(game,selected,foe)
	if not eligible:return
	screen="surrender";reset_ui()
	var quote: String="" if ceasefire else game.Surrender.authored_enemy(game.info(),foe.id).get(game.Surrender.TERMS_LINE,"")
	var can_impound=not ceasefire and game.Surrender.can_impound(game,foe)
	var carries_keys=not ceasefire and not game.Treasure.held_keys(game,foe).is_empty()
	var height=348.0 if ceasefire else 338.0+120.0*int(can_impound)+64.0*int(not quote.is_empty())+28.0*int(carries_keys)
	var frame=menu_panel(704,false,height)
	var list=scrolling_column(frame)
	var crest=PanelContainer.new();crest.add_theme_stylebox_override("panel",InterfaceSkin.sheet(true,14,8));list.add_child(crest)
	var identity=HBoxContainer.new();identity.add_theme_constant_override("separation",16);crest.add_child(identity)
	var face=TextureRect.new();face.texture=portraits.get_unit_portrait(foe)
	face.custom_minimum_size=Vector2(96,108);face.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;face.mouse_filter=Control.MOUSE_FILTER_IGNORE
	identity.add_child(face)
	var details=VBoxContainer.new();details.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	details.alignment=BoxContainer.ALIGNMENT_CENTER;details.add_theme_constant_override("separation",4);identity.add_child(details)
	var kind=label_in(details,"Enemy ceasefire" if ceasefire else "Surrender terms",18,InterfaceSkin.GOLD)
	kind.add_theme_font_override("font",InterfaceSkin.small_caps())
	label_in(details,foe.name,32,InterfaceSkin.LIGHT).name="SurrenderName"
	label_in(details,"%s · %d/%d HP"%[game.class_name_for(foe),foe.hp,foe.max_hp],16,InterfaceSkin.LIGHT)
	if not quote.is_empty():
		var voice=label_in(list,"“%s”"%quote,22)
		voice.name="SurrenderVoice";voice.add_theme_font_override("font",InterfaceSkin.reading_font())
	list.add_child(InterfaceSkin.Divider.new())
	if ceasefire:
		var defense=Rules.standard_defense_length(game.info())
		var remaining=maxi(1,defense-game.standard_defense_count)
		var order="Hold every standard through the next enemy phase to win." if remaining==1 else "Hold every standard through %d more enemy phases to win."%remaining
		label_in(list,"%s spends this action. %s leaves alive. %s"%[selected.name,foe.name,order],18)
		InterfaceSkin.primary(button_in(list,"Accept the ceasefire",accept_surrender.bind(foe,game.Surrender.TRUCE))).name="AcceptCeasefire"
	else:
		label_in(list,"%s spends this action. The prisoner leaves alive."%selected.name,18)
		if carries_keys:label_in(list,"The prisoner hands over the chest keys they carry.",16,GOLD)
		var hint="Marks one approaching reserve on the map." if not game.Surrender.next_report(game).is_empty() else "No further reserves to report."
		label_in(list,hint,16,GOLD)
		button_in(list,"Grant safe conduct",accept_surrender.bind(foe,game.Surrender.PASS)).name="GrantSafeConduct"
		if can_impound:
			var kit=game.Supply.item_label(game,game.Supply.record(foe,foe.item))
			label_in(list,"The convoy collects the item on victory.",16,GOLD)
			button_in(list,"Impound "+kit,accept_surrender.bind(foe,game.Surrender.ARMS)).name="ImpoundArms"
	button_in(frame,"Return to battle",show_battle)

func accept_surrender(foe: Dictionary,terms: String):
	if busy or selected==null or not action_save_ready():return
	var tile=game.pos(foe)
	var away=tile-game.pos(selected)
	var step=Vector2i.ZERO
	var visible=game.Fog.sight(game) if game.Fog.active(game) else null
	var open_tiles=game.reachable(foe,null,-1,false,false,visible)
	var civilians=game.Civilians.outside_shelter(game).map(func(site):return game.Civilians.position(game,site))
	for direction in [away,Vector2i(-away.y,away.x),Vector2i(away.y,-away.x)]:
		var landing: Vector2i=tile+direction
		if open_tiles.has(landing) and game.at(landing)==null and landing not in civilians:
			step=direction;break
	if not game.Surrender.accept(game,selected,foe,terms) or not checkpoint_action("surrender"):return
	var note=foe.name+" accepted the ceasefire." if terms==game.Surrender.TRUCE else foe.name+" accepted safe conduct." if terms==game.Surrender.PASS else foe.name+" surrendered "+game.item_for(foe).name+"."
	if game.surrenders[foe.id].has("reserve"):note+=" A reserve report is on the map."
	busy=true;skip_combat=false
	play_sfx("select");show_battle()
	var prisoner=unit_nodes.get(foe.id)
	if is_instance_valid(prisoner) and prisoner.is_visible_in_tree():
		battle_hint.text="Tab · Skip departure";arrange_battle_hint()
		await frame_map_action([selected,foe])
		if not skip_combat:
			var edge=map_position(tile).lerp(map_position(tile+step),.72)
			await animate_map_departure(prisoner,step,edge)
	busy=false;skip_combat=false
	show_notice(note);finish_action()

func show_reserve_reports():
	if busy:return
	screen="reserve_reports";reset_ui()
	var frame=menu_panel(720);var list=scrolling_column(frame)
	label_in(list,"Reserve reports",32,GOLD)
	for wave in game.Surrender.reports(game):
		var tile=game.pos(wave.unit)
		button_in(list,game.Surrender.report_line(wave,game),func():
			show_battle();focus_map_point(tile))
	button_in(frame,"Return to battle",show_battle)

func steal_field_item(foe: Dictionary,what: String):
	if busy or selected==null or not action_save_ready():return
	var spare=game.GearDrops.item_for(game,foe) if what=="baggage" else {}
	var chest=game.Raids.carried_chest(game,foe) if what==game.Treasure.RECOVER_CHEST else {}
	var notice="Recovered "+what+" from "+foe.name+"."
	if not spare.is_empty():notice=spare.name+" goes into "+selected.name+"’s pack."
	if not chest.is_empty():notice="Recovered the "+chest.chest.name+"."
	if game.Treasure.steal(game,selected,foe,what) and checkpoint_action("steal" if chest.is_empty() else "recover_chest"):
		play_sfx("select");finish_action();show_notice(notice)

func open_field_chest(site: Dictionary):
	if busy or selected==null or not action_save_ready():return
	if not game.Treasure.open_chest(game,selected,site) or not checkpoint_action("open_chest"):return
	busy=true;skip_combat=false
	show_battle(game.Fog.sight(game))
	battle_hint.text="Tab · Skip chest opening";arrange_battle_hint()
	var lid=world.get_node_or_null("FieldChest_"+site.id+"/Lid")
	if lid!=null:
		var tile=game.Winch.point(site.position)
		var actor=unit_nodes.get(selected.id)
		if is_instance_valid(actor):
			actor.act_toward(tile,game.pos(selected));map_facings[selected.id]=actor.player.facing
		var origin=map_position(game.pos(selected));var chest=map_position(tile)
		map_navigation.frame_action([origin+Vector3.UP,chest,chest+Vector3.UP*.6],action_occlusion())
		var motion=create_tween()
		motion.tween_interval(.17)
		motion.tween_callback(play_sfx.bind("select"))
		motion.tween_property(lid,"rotation:x",game.Treasure.OPEN_LID,.36).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		await combat_wait(motion)
		lid.rotation.x=game.Treasure.OPEN_LID
		if is_instance_valid(actor):actor.rest_pose()
	skip_combat=false
	if not site.lines.is_empty():
		var done=[false]
		show_dialogue(site.lines,func():done[0]=true)
		while not done[0]:await get_tree().process_frame
	show_battle();busy=false;finish_action()
	show_notice("%d smithing ingot%s recovered."%[site.chest.ingots,"" if site.chest.ingots==1 else "s"])

func search_buried_cache():
	if busy or selected==null or not action_save_ready():return
	var found=game.Treasure.search_buried(game,selected)
	if found.is_empty() or not checkpoint_action("search_ground"):return
	var cache=found.cache
	if cache.is_empty():
		finish_action();show_notice("Nothing buried within reach.")
		return
	var box=cache[game.Treasure.BURIED_CACHE]
	play_sfx("select")
	if not cache.lines.is_empty():
		busy=true
		var finished=[false]
		show_dialogue(cache.lines,func():finished[0]=true)
		while not finished[0]:await get_tree().process_frame
		show_battle();busy=false
	finish_action()
	show_notice("%s · %d smithing ingot%s"%[box.name.capitalize(),box.ingots,"" if box.ingots==1 else "s"])

func show_emergency_evacuation():
	if busy or selected==null:return
	var patients=game.Evac.stranded_patients(game,selected)
	if not game.Evac.can_leave_wounded(game,selected,patients):return
	var gate=game.Evac.gate_at(game,selected)
	var passenger=game.DeathDoor.passenger(game,selected)
	screen="emergency_evacuation";reset_ui()
	var height=minf(512,286+28*patients.size()+(28 if passenger!=null else 0))
	var frame=menu_panel(460,false,height,true);frame.name="EmergencyWithdrawalReview"
	var detail=scrolling_column(frame)
	label_in(detail,"Emergency withdrawal",30,GOLD)
	label_in(detail,selected.name+" can leave via "+gate.name+" and finish the chapter now.",20)
	if passenger!=null:label_in(detail,passenger.name+" goes with "+selected.name+".",18)
	label_in(detail,"Left on the field",20,GOLD)
	for patient in patients:
		var fate="Permanently lost" if game.permadeath else "Returns at the next council"
		if not game.permadeath and game.trials.flags.sacrifice_cost and game.trials.has_recovery_cost():
			fate="Next deployment · %d HP and %s"%[game.trials.recovery_health(patient),game.trials.recovery_supplies()]
		label_in(detail,"%s · %s"%[patient.name,fate],18).name="Stranded_"+patient.id
	var return_button=InterfaceSkin.primary(button_in(frame,"Return for the wounded",show_battle));return_button.name="ReturnForWounded"
	button_in(frame,"Withdraw and leave the wounded",withdraw_unit.bind(true)).name="ConfirmEmergencyWithdrawal"
	return_button.grab_focus()
	var visible=game.Fog.sight(game)
	highlight(visible)
	MapOverlay.tiles(markers,patients.map(game.pos),Color(.78,.25,.17,.42),.054,"StrandedWithdrawalPatients",map_height)
	MapOverlay.tiles(markers,[game.pos(selected)],Color(.24,.88,.70,.46),.049,"EmergencyWithdrawalExit",map_height)

func withdraw_unit(leave_wounded=false):
	if busy or selected==null or not action_save_ready():return
	var rider=selected
	var gate=game.Evac.gate_at(game,rider)
	if not game.Evac.depart(game,rider,leave_wounded):return
	if leave_wounded:
		busy=true;skip_combat=false;show_battle(game.Fog.sight(game))
	if not checkpoint_action("emergency_withdrawal" if leave_wounded else "withdraw"):return
	var cut=world.get_node_or_null("MarginExit_"+gate.id)
	var actor=unit_nodes.get(rider.id)
	if is_instance_valid(cut) and is_instance_valid(actor):await present_margin_departure(cut,actor)
	elif leave_wounded and is_instance_valid(actor):await present_edge_departure(actor,game.pos(rider))
	else:play_sfx("select")
	if leave_wounded:busy=false;skip_combat=false
	finish_action()
	if game.result().is_empty():show_notice(rider.name+" is clear of the field.")

func present_edge_departure(actor: MapUnit,tile: Vector2i):
	var step=MapSurface.edge_step(tile,game.board_size())
	var outward=Vector3(step.x,0,step.y)
	battle_hint.text="Tab · Skip withdrawal";arrange_battle_hint()
	await animate_map_departure(actor,step,actor.position+outward*.78)

func animate_map_departure(actor: MapUnit,step: Vector2i,destination: Vector3):
	actor.set_tactical_details_visible(false)
	if step!=Vector2i.ZERO:actor.face_step(step)
	actor.begin_rescue_transfer(1.0)
	var motion=create_tween().set_parallel(true)
	motion.tween_property(actor,"position",destination,.47)
	motion.tween_method(actor.set_rescue_opacity,1.0,0.0,.23).set_delay(.25)
	await combat_wait(motion)
	actor.hide()

func present_margin_departure(cut: Node3D,actor: MapUnit):
	busy=true;skip_combat=false
	var commands=side.get_parent();commands.hide()
	for mark in markers.get_children():
		if mark.name not in game.Fog.MAP_LAYERS:mark.hide()
	var outward=cut.global_transform.basis.z
	var left=cut.get_node("LeftFold") as Node3D
	var right=cut.get_node("RightFold") as Node3D
	var light=cut.get_node("MarginLight") as Node3D
	actor.set_tactical_details_visible(false)
	actor.face_step(Vector2i(roundi(outward.x),roundi(outward.z)))
	play_sfx("folio-fold")
	var motion=create_tween()
	motion.tween_property(left,"rotation:z",1.0,.18).set_trans(Tween.TRANS_SINE)
	motion.parallel().tween_property(right,"rotation:z",-1.0,.18).set_trans(Tween.TRANS_SINE)
	motion.parallel().tween_property(light,"scale:x",2.5,.18)
	motion.parallel().tween_property(actor,"global_position",actor.global_position+outward*.22,.18)
	motion.tween_property(actor,"global_position",cut.global_position+outward*.31,.28).set_trans(Tween.TRANS_SINE)
	motion.parallel().tween_property(actor,"scale",actor.scale*Vector3(.08,.22,.08),.28).set_trans(Tween.TRANS_SINE)
	motion.tween_callback(actor.hide)
	motion.tween_property(left,"rotation:z",0.0,.17).set_trans(Tween.TRANS_SINE)
	motion.parallel().tween_property(right,"rotation:z",0.0,.17).set_trans(Tween.TRANS_SINE)
	motion.parallel().tween_property(light,"scale:x",1.0,.17)
	await combat_wait(motion)
	actor.hide();left.rotation.z=0.0;right.rotation.z=0.0;light.scale.x=1.0
	commands.show();busy=false;skip_combat=false

func add_paper_door_command():
	var paper_door=game.Winch.paper_control(game,selected)
	if paper_door.is_empty():return
	var draw=InterfaceSkin.primary(button_in(side,"Draw a door",draw_paper_door,busy))
	draw.name="DrawPaperDoor"
	var uncovered=game.Fog.paper_door_preview(game,paper_door,game.Fog.sight(game))
	if uncovered.is_empty():draw.tooltip_text="Spends one action. The shortcut opens for both armies."
	else:bind_action_light_preview(draw,uncovered,"PaperDoorLightPreview")

func add_crossing_command(floodgate: Dictionary):
	var ink=game.info().get("field_setting","")==scenery.Storybook.SETTING
	var repaint=game.site_scene_token(floodgate) in game.story_seen
	var linked=floodgate.floodgate.has("raises")
	var problem=game.Winch.opening_problem(game,floodgate,game.pos(selected))
	var branching=ink and not game.Winch.branches_at(game.info(),floodgate).is_empty()
	var rewrite=game.Winch.rewrite_source(game,floodgate)
	var label=("Redraw ink road" if repaint else "Draw an ink road") if ink else "Switch the decks" if linked else "Lower the floodgate deck"
	if branching:label=("Redraw " if repaint else "Paint ") + floodgate.floodgate.direction
	if not rewrite.is_empty():label="Redirect ink "+floodgate.floodgate.direction
	var lever=button_in(side,label,lower_floodgate.bind(floodgate.id),busy or not problem.is_empty())
	lever.name="PaintInk_"+floodgate.id if branching else "LowerFloodgate"
	if problem==game.Winch.LANDING_IN_FOG:
		lever.text="Scout landing first" if not branching else "Scout "+floodgate.floodgate.direction+" landing"
		lever.tooltip_text=problem
		return
	lever.tooltip_text="Spend this action to lay a %d-tile crossing. Both armies can use it."%game.Winch.water_span(floodgate).size()
	if linked:lever.tooltip_text+="\nLifts the copper-marked crossing." if problem.is_empty() else "\n"+problem
	if floodgate.floodgate.has("ink_supply"):
		var supply: String=floodgate.floodgate.ink_supply
		lever.tooltip_text+=("\n"+supply+" · One road at a time.") if problem.is_empty() and not repaint else ""
		if not problem.is_empty():
			if not branching:lever.text="Well dry"
			lever.tooltip_text=problem
	var ink_radius=int(floodgate.floodgate.get("light_radius",0))
	var uncovered: Array=[]
	var shadow: Array=[]
	if floodgate.floodgate.has("ink_turns"):
		lever.tooltip_text+="\nInk fades on turn %d if the span is clear."%(game.turn+int(floodgate.floodgate.ink_turns))
	if floodgate.floodgate.get(game.Winch.PRESS,false):lever.tooltip_text+="\nA unit on the far bank can press the ink to keep the road."
	if ink and game.Fog.active(game):
		var both_banks=game.Winch.has_return_well(floodgate)
		lever.tooltip_text+="\nKeeps the crossing and both banks in sight." if both_banks else "\nKeeps the crossing and landing in sight."
		if ink_radius>0:lever.tooltip_text+=(" Bank light radius: %d." if both_banks else " Far-bank light radius: %d.")%ink_radius
		if floodgate.floodgate.has("light_turns"):
			lever.tooltip_text+="\nExtra light fades on turn %d. The road stays open."%(game.turn+int(floodgate.floodgate.light_turns))
		if not lever.disabled:
			if rewrite.is_empty():uncovered=game.Fog.ink_road_preview(game,floodgate,game.board_size(),game.Fog.sight(game))
			else:
				var change=game.Fog.ink_rewrite_preview(game,floodgate,rewrite)
				uncovered=change.lit;shadow=change.shadow
	if not rewrite.is_empty() and not lever.disabled:
		lever.tooltip_text+="\nCloses the %s road."%rewrite.floodgate.direction
		if not shadow.is_empty():lever.tooltip_text+=" %d tiles return to fog."%shadow.size()
	var warning="" if repaint else game.site_reserve_warning(floodgate)
	if not warning.is_empty():lever.tooltip_text+="\n"+warning+". The reserve acts on the following turn."
	var road_risk=game.Winch.eraser_warning(game,floodgate)
	if not road_risk.is_empty():lever.tooltip_text+="\n"+road_risk
	if branching and not lever.disabled:
		bind_map_command_preview(lever,show_ink_branch_preview.bind(floodgate,uncovered,shadow))
	elif not uncovered.is_empty():
		if not floodgate.floodgate.has("ink_supply") and not floodgate.floodgate.has("light_turns") and not floodgate.floodgate.get(game.Winch.PRESS,false):lever.tooltip_text=""
		bind_action_light_preview(lever,uncovered,"InkRoadLightPreview")
	if ink and not lever.disabled and floodgate.floodgate.get("sheltered",false):
		var shelter=game.SHELTERED_INK
		lever.tooltip_text+="\nGrounded units gain Cover %d and Avoid +%d."%[shelter.cover,shelter.avoid]

func add_ink_press_command(site: Dictionary):
	var button=InterfaceSkin.primary(button_in(side,"Press ink road",press_ink_road.bind(site),busy))
	button.name="PressInkRoad_"+site.id
	button.tooltip_text="Spend one action to keep the road open. Pressing the ink ends its extra bank light."
	var shadow=game.Fog.press_shadow(game,site)
	if not shadow.is_empty():
		button.tooltip_text+="\nViolet · %d tiles return to fog."%shadow.size()
		bind_map_command_preview(button,func(visible: bool):
			show_action_light_preview(shadow if visible else [],"InkPressFogPreview",game.Fog.RETURNING_FOG))

func show_ink_branch_preview(visible: bool,site: Dictionary,uncovered: Array,shadow: Array):
	if not is_instance_valid(markers):return
	var paths=markers.get_node_or_null("InkRoadPreview")
	var choice=markers.get_node_or_null("InkBranchPreview")
	if choice!=null:
		if not visible and choice.get_meta("site_id")!=site.id:return
		if choice.has_meta("prior_hint") and is_instance_valid(battle_hint):
			battle_hint.text=choice.get_meta("prior_hint")
			arrange_battle_hint()
		markers.remove_child(choice);choice.queue_free()
	if paths!=null:paths.visible=not visible
	if visible:
		choice=Node3D.new();choice.name="InkBranchPreview";choice.set_meta("site_id",site.id)
		markers.add_child(choice)
		scenery.Storybook.preview_crossing(choice,site,map_height)
		game.Fog.draw_light_preview(choice,uncovered,"InkBranchLight",map_height)
		game.Fog.draw_light_preview(choice,shadow,"InkBranchShadow",map_height,game.Fog.RETURNING_FOG)
		if not shadow.is_empty() and is_instance_valid(battle_hint):
			choice.set_meta("prior_hint",battle_hint.text)
			battle_hint.text="Gold · New sight     Violet · Fog returns"
			arrange_battle_hint()
	if is_instance_valid(route_preview):
		var inspected=route_preview.get_node_or_null("SignalLightPreview")
		if inspected!=null:inspected.visible=not visible

func add_raise_lantern_command():
	var button=button_in(side,"Raise lantern",raise_field_lantern,busy)
	button.name="RaiseLantern"
	if busy:return
	var tiles=game.Fog.hand_lantern_preview(game,selected)
	if tiles.is_empty():
		button.tooltip_text="The company already sees every tile this lantern would light."
		return
	button.tooltip_text="Reveal %d %s through the enemy phase."%[tiles.size(),"tile" if tiles.size()==1 else "tiles"]
	bind_action_light_preview(button,tiles,"HandLanternPreview")

func bind_action_light_preview(button: Button,tiles: Array,marker_name: String):
	bind_map_command_preview(button,func(visible: bool):
		show_action_light_preview(tiles if visible else [],marker_name))

func bind_ground_search_preview(button: Button):
	bind_map_command_preview(button,func(visible: bool):
		show_action_light_preview(game.Treasure.search_preview(game) if visible else [],"GroundSearchPreview",GROUND_SEARCH_TINT)
		if is_instance_valid(route_preview):
			var inspected=route_preview.get_node_or_null("GroundSearchInspection")
			if inspected!=null:inspected.visible=not visible)

func add_reflector_command(site: Dictionary):
	if site.is_empty():return
	var active=game.Fog.signal_lit(game,site)
	var toward=game.Fog.beam_name(site,active and not game.Fog.turned(game,site))
	var action=turn_signal_reflector if active else wait_action
	var command=button_in(side,"Light the "+toward,action,busy)
	command.name="TurnSignalReflector" if active else "OpenSignalReflector"
	var change=game.Fog.reflector_preview(game,site)
	command.tooltip_text="Spend one action. %d tiles come into view, and %d return to fog."%[change.lit.size(),change.shadow.size()]
	bind_map_command_preview(command,func(visible: bool):
		show_action_light_preview(change.lit if visible else [],"ReflectorLightPreview")
		show_action_light_preview(change.shadow if visible else [],"ReflectorFogPreview",Color(.55,.39,.74,.49)))

func turn_signal_reflector():
	if busy or selected==null or not action_save_ready():return
	var before=game.Fog.sight(game)
	var site=game.Fog.swing_reflector(game,selected)
	if site.is_empty() or not checkpoint_action("turn_reflector"):return
	busy=true;skip_combat=false
	play_sfx("guard")
	var head=world.get_meta("reflector_heads",{}).get(site.id)
	if is_instance_valid(head):
		var heading=scenery.NightSignal.reflector_heading(game,site)
		var turn=lerp_angle(head.rotation.y,heading,1.0)
		var motion=head.create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		motion.tween_property(head,"rotation:y",turn,.36)
		await combat_wait(motion)
		head.rotation.y=heading
	busy=false;skip_combat=false
	await finish_action(before,"The lamp now lights the %s."%game.Fog.beam_name(site,game.Fog.turned(game,site)))

func bind_map_command_preview(button: Button,draw: Callable):
	var active={"hover":false,"focus":false}
	var refresh=func(kind: String,enabled: bool):
		active[kind]=enabled
		draw.call(screen=="battle" and not busy and (active.hover or active.focus))
	button.mouse_entered.connect(refresh.bind("hover",true))
	button.mouse_exited.connect(refresh.bind("hover",false))
	button.focus_entered.connect(refresh.bind("focus",true))
	button.focus_exited.connect(refresh.bind("focus",false))
	button.tree_exiting.connect(func():draw.call(false))

func show_civilian_step_preview(visible: bool,site: Dictionary):
	if not is_instance_valid(markers):return
	var marker_name="CivilianStep_"+site.id
	var previous=markers.get_node_or_null(marker_name)
	if previous!=null:
		markers.remove_child(previous);previous.queue_free()
	if not visible:return
	var step=game.Civilians.step_preview(game,site)
	if step.is_empty():return
	MapOverlay.route(markers,step,map_height,Color("97f1bb")).name=marker_name

func show_action_light_preview(tiles: Array,marker_name: String,color=Color(.98,.71,.24,.44)):
	if not is_instance_valid(markers):return
	var previous=markers.get_node_or_null(marker_name)
	if previous!=null and not tiles.is_empty():return
	if previous!=null:
		markers.remove_child(previous);previous.queue_free()
	game.Fog.draw_light_preview(markers,tiles,marker_name,map_height,color)
	if marker_name in ["InkRoadLightPreview","PaperDoorLightPreview"]:
		if not tiles.is_empty() and is_instance_valid(terrain_card) and selected!=null:
			terrain_card.inspect(game,game.pos(selected),selected)
		if is_instance_valid(route_preview):
			var inspected=route_preview.get_node_or_null("SignalLightPreview")
			if inspected!=null:inspected.visible=tiles.is_empty()

func add_phase_light_command():
	var preview=game.Fog.phase_light_preview(game)
	if preview.due.is_empty() and preview.shadow.is_empty() and preview.dimming.is_empty():return
	var banks: Array[Vector2i]=[]
	var spans: Array[Vector2i]=[]
	var held_spans: Array[Vector2i]=[]
	var holders=PackedStringArray()
	for held in preview.holds:
		for tile in held.tiles:
			if tile not in held_spans:held_spans.append(tile)
		for tile in held.blockers:
			if tile not in banks:banks.append(tile)
			if held.blockers[tile] not in holders:holders.append(held.blockers[tile])
	for site in preview.due:
		banks.append(game.Winch.far_bank(site))
		if site in preview.fading:spans.append_array(game.Winch.water_span(site))
	for site in preview.dimming:banks.append(game.Winch.far_bank(site))
	var shadow: Array=preview.shadow.filter(func(tile):return tile not in spans)
	if banks.is_empty():banks.append(shadow[shadow.size()>>1])
	var title="Bank light fades next turn" if not preview.dimming.is_empty() else "Light fades next turn"
	if preview.nightfall:title="Nightfall next turn"
	if not preview.due.is_empty():
		if not spans.is_empty():title="Ink fades next turn"
		elif holders.is_empty():title="Review drying ink"
		elif holders.size()==1 and holders[0].length()<=8:title=holders[0]+" holds the crossing"
		else:title="Ink holds while occupied"
	var review=button_in(side,title,func():
		focus_next_map_point(banks)
		side.get_node("ReviewFieldLight").grab_focus())
	review.name="ReviewFieldLight"
	if not holders.is_empty():review.tooltip_text="Holding the ink open · "+", ".join(holders)
	var legend: PackedStringArray=[]
	if not spans.is_empty():legend.append("Road fades in amber")
	if not held_spans.is_empty():legend.append("Held open in teal")
	if not shadow.is_empty():legend.append("Fog returns in violet")
	if not preview.dimming.is_empty():legend.append("The dimming roads stay open")
	if legend.is_empty():legend.append("The crossing stays open while occupied")
	else:legend.append("If positions hold")
	var caption=" · ".join(legend)
	var previous_hint=[""]
	bind_map_command_preview(review,func(visible: bool):
		show_action_light_preview(shadow if visible else [],"FadingLightPreview",game.Fog.RETURNING_FOG)
		show_action_light_preview(spans if visible else [],"FadingInkPreview",Color(.93,.47,.22,.48))
		show_action_light_preview(held_spans if visible else [],"HeldInkPreview",Color(.32,.79,.70,.53))
		if not is_instance_valid(battle_hint):return
		if visible and battle_hint.text!=caption:
			previous_hint[0]=battle_hint.text
			battle_hint.text=caption
		elif not visible and battle_hint.text==caption:
			battle_hint.text=previous_hint[0]
		arrange_battle_hint())

func raise_field_lantern():
	if busy or selected==null or not action_save_ready():return
	var before_sight=game.Fog.sight(game)
	var charted=game.scouted_ground.duplicate()
	if not game.Fog.raise_lantern(game,selected) or not checkpoint_action("lantern"):return
	play_sfx("select")
	var bearer=unit_nodes.get(selected.id)
	if is_instance_valid(bearer):
		busy=true;skip_combat=false
		show_action_light_preview([],"HandLanternPreview")
		for overlay in markers.get_children():
			if overlay.name not in game.Fog.MAP_LAYERS:overlay.hide()
		battle_hint.text="Tab · Skip lantern";arrange_battle_hint()
		if await combat_wait(bearer.lift_hand_lamp(scenery)):
			await finish_light_spread(begin_light_spread(before_sight,game.pos(selected),charted))
		busy=false;skip_combat=false
	await finish_action(before_sight)

func begin_light_spread(before_sight: Dictionary,tile: Vector2i,charted: Dictionary) -> Tween:
	var sight=game.Fog.sight(game)
	var spread=game.Fog.receding_fog(markers,before_sight,sight,tile,map_height,game,charted)
	if spread!=null:game.Fog.draw(markers,game,map_height,null,sight)
	return spread

func finish_light_spread(spread: Tween):
	if spread==null:return
	await combat_wait(spread)
	var fading=markers.get_node_or_null(NodePath(game.Fog.WASH_REVEAL))
	if is_instance_valid(fading):
		markers.remove_child(fading);fading.queue_free()

func perform_courier_action():
	if busy or selected==null or not action_save_ready():return
	if game.Courier.take_action(game,selected) and checkpoint_action("dispatch"):
		play_sfx("select");finish_action()

func ferry_action(escort_id=""):
	if busy or selected==null or not action_save_ready():return
	var rider=selected
	var before_sight=game.Fog.sight(game) if game.Fog.active(game) else null
	var trip=game.Ferries.travel(game,rider,escort_id)
	if trip.is_empty() or not checkpoint_action("field_ferry"):return
	show_action_light_preview([],"FerryLightPreview")
	show_action_light_preview([],"FerryFogPreview")
	var skiff=FerryVisuals.boat(world,trip.site)
	busy=true;skip_combat=false
	if is_instance_valid(skiff):
		play_sfx("select")
		var actor=unit_nodes.get(rider.id) if trip.crossing else null
		if is_instance_valid(actor):
			actor.act_toward(trip.to,trip.from)
			map_facings[rider.id]=actor.player.facing
		var docks=[trip.from,trip.to] if trip.crossing else [trip.to,trip.from]
		var passenger=pieces.get_node_or_null("Civilian_"+escort_id) if trip.has("civilian") else null
		var boarding=map_position(trip.civilian_from) if trip.has("civilian") else Vector3.ZERO
		await FerryVisuals.sail(skiff,actor,docks,[map_position(trip.from),map_position(trip.to)],func():return skip_combat,passenger,boarding)
	skip_combat=false
	if trip.first and not trip.site.lines.is_empty():
		var done=[false]
		show_dialogue(StorySurvivors.with_visitor(trip.site.lines,rider.name),func():done[0]=true,"opening",game.chapter,true)
		while not done[0]:await get_tree().process_frame
	show_battle()
	busy=false
	if trip.has("civilian"):show_notice(trip.civilian.escort.name+" crossed with "+rider.name+".")
	await finish_action()
	if screen=="battle" and not busy:
		cursor_tile=trip.to if trip.crossing else trip.from;cursor_visible=true
		highlight();terrain_card.inspect(game,cursor_tile)
		map_navigation.keep_visible(map_position(cursor_tile),action_occlusion())
		if before_sight!=null and trip.crossing:show_scouting_feedback(before_sight)

func release_engine_anchor():
	if busy or selected==null or not action_save_ready():return
	var site=game.Anchors.release(game,selected)
	if site.is_empty() or not checkpoint_action("release_anchor"):return
	busy=true
	play_sfx("guard")
	AnchorFixtures.refresh(scenery,world,game)
	if not site.lines.is_empty():
		var done=[false]
		show_dialogue(site.lines,func():done[0]=true,"opening",game.chapter,true)
		while not done[0]:await get_tree().process_frame
	show_battle()
	var feeds=game.Anchors.state(game)
	var name=site.engine_anchor.name.capitalize()
	var note=name+" released."
	if feeds.total>0:note+=" Linked commander attack −%d."%game.Anchors.MIGHT
	show_notice(note)
	busy=false
	finish_action()

func wait_action():
	if busy or drop_mode or not scout_targets.is_empty() or selected==null or not action_save_ready():return
	if game.wait_unit(selected) and checkpoint_action("wait"):finish_action()

func tonic():
	if busy or selected==null or not action_save_ready():return
	var unit=selected;var old_hp=unit.hp
	if game.use_tonic(unit):
		if not checkpoint_action("tonic"):return
		busy=true;play_sfx("heal");update_side();await map_heal_feedback(unit,unit,unit.hp-old_hp);busy=false;finish_action()

func toggle_attack_art():
	if busy or selected==null or target==null or not game.CombatArts.ready(game,selected,target):return
	attack_with_encircle=false;attack_with_lunge=false;attack_with_art=not attack_with_art;highlight();update_side()

func toggle_attack_encircle():
	if busy or selected==null or target==null or game.Encircle.flankers(game,selected,target).is_empty():return
	attack_with_art=false;attack_with_lunge=false;attack_with_encircle=not attack_with_encircle;highlight();update_side()

func toggle_attack_lunge():
	if busy or selected==null or target==null or not game.Lunge.available(game,selected,target):return
	attack_with_art=false;attack_with_encircle=false;attack_with_lunge=not attack_with_lunge
	highlight();update_side()

func forecast_attack_targets() -> Array:
	if selected==null or selected.team!="player" or not game.can_act(selected) or busy:return []
	return game.Fog.enemies(game).filter(func(unit):return game.can_attack(selected,unit))

func add_forecast_target_picker(targets: Array):
	var row=HBoxContainer.new();row.name="ForecastTargets";row.add_theme_constant_override("separation",8);side.add_child(row)
	var previous=button_in(row,"Prev",cycle_attack_target.bind(-1,true));previous.name="PreviousAttackTarget"
	previous.tooltip_text="Previous target with [ or LB"
	var count=label_in(row,"Target %d / %d"%[targets.find(target)+1,targets.size()],15,GOLD)
	count.size_flags_horizontal=Control.SIZE_EXPAND_FILL;count.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var next=button_in(row,"Next",cycle_attack_target.bind(1,true));next.name="NextAttackTarget"
	next.tooltip_text="Next target with ] or RB"

func cycle_attack_target(direction: int,preserve_picker_focus=false) -> bool:
	if target==null or screen!="battle":return false
	var choices=forecast_attack_targets()
	var current=choices.find(target)
	if choices.size()<2 or current<0:return false
	var focus=get_viewport().gui_get_focus_owner()
	var focused_button=focus.name if preserve_picker_focus and focus!=null and focus.get_parent()==side.get_node_or_null("ForecastTargets") else &""
	var restore_orders_focus=battle_orders_focused
	target=choices[posmod(current+direction,choices.size())]
	cursor_tile=game.pos(target);cursor_visible=true
	attack_with_art=false;attack_with_encircle=false;attack_with_lunge=false
	interface_audio.cue("move")
	highlight()
	terrain_card.inspect(game,cursor_tile,selected)
	update_side()
	if not focused_button.is_empty():
		side.get_node("ForecastTargets").get_node(NodePath(focused_button)).grab_focus()
		battle_orders_focused=restore_orders_focus
		update_battle_hint()
	return true

func cycle_attack_weapon(direction: int) -> bool:
	if busy or screen!="battle" or selected==null or target==null:return false
	var choices=game.Supply.forecast_weapons(game,selected,target)
	if choices.size()<2:return false
	var current=choices.find(selected.item)
	var index=posmod(current+direction,choices.size())
	if action_save_ready() and game.Supply.equip_field(game,selected,choices[index]) and checkpoint_action("equip"):
		attack_with_art=false;attack_with_encircle=false;attack_with_lunge=false
		update_side();highlight()
	return true

func player_attack():
	if busy or selected==null or target==null or not action_save_ready():return
	var a=selected;var b=target;var use_art=attack_with_art;var use_encircle=attack_with_encircle
	var enemy_issued_orders=game.Command.leads(game,b)
	var use_lunge=attack_with_lunge
	var old_sight=game.Fog.sight(game) if use_lunge and game.Fog.active(game) else null
	var prepared=take_forecast_fighters([a,b])
	busy=true
	target=null;attack_with_art=false
	frame_compact_forecast()
	update_side()
	var initial_hp={a.id:a.hp,b.id:b.hp}
	var before=game.progress_snapshot()
	var bonds_before=game.supports.state.duplicate(true)
	var events=game.combat(a,b,use_art,use_encircle,use_lunge)
	if events.is_empty():
		release_prepared_fighters(prepared)
		target=b;attack_with_art=use_art;attack_with_encircle=use_encircle;attack_with_lunge=use_lunge;busy=false;update_side();return
	var challenge=commander_challenge(a,b,events)
	if not checkpoint_action("lunge" if use_lunge else "encircle" if use_encircle else "attack"):
		release_prepared_fighters(prepared);return
	if events[0].has("encircle"):await present_encircle(b,events[0].encircle)
	await cinematic(a,b,events,initial_hp,challenge,true,old_sight,prepared)
	update_side()
	await show_progress(before,bonds_before,a.id)
	busy=false
	var sight=old_sight if events[0].has("lunge_origins") else null
	if events[-1].get("second_wind",false):
		await finish_action(sight)
		if screen=="battle" and game.can_act(a):show_notice("Second wind · %s can move and act again."%a.name)
	else:finish_action(sight)
	if enemy_issued_orders and b.hp<=0 and screen=="battle":show_notice("%s’s orders have stopped."%b.name)
	if game.Press.part(b) and b.hp==0:
		var left=game.Press.remaining(game.units)
		show_notice(b.name+" broken · "+("%d sections left"%left if left>0 else "Commander exposed"))

func present_encircle(foe: Dictionary,helpers: Array):
	var tiles=[]
	var actors=[]
	for ally in game.living("player"):
		if not helpers.any(func(member):return member.id==ally.id):continue
		var actor=unit_nodes.get(ally.id)
		if actor==null:continue
		tiles.append(game.pos(ally));actors.append(actor)
		actor.act_toward(game.pos(foe),game.pos(ally));map_facings[ally.id]=actor.player.facing
	var pins=MapOverlay.tiles(markers,tiles,Color(.97,.70,.30,.60),.069,"EncircleFlanks",map_height)
	var callout=show_notice("Encircle · %s and %s hold the flanks."%[helpers[0].name,helpers[1].name])
	play_sfx("guard")
	await get_tree().create_timer(.56).timeout
	for actor in actors:
		if is_instance_valid(actor):actor.finish_move()
	if is_instance_valid(pins):pins.queue_free()
	if is_instance_valid(callout):callout.queue_free()

func mounted_retreat(tile: Vector2i):
	if busy or selected==null or not action_save_ready():return
	var rider=selected
	var before_sight=game.Fog.sight(game)
	var path=game.movement_path(rider,tile)
	if path.is_empty() or not game.Canto.finish(game,rider,tile):return
	if not checkpoint_action("canto"):return
	if game.pos(rider)!=tile:path.resize(path.find(game.pos(rider))+1)
	await present_friendly_movement(rider,path)
	finish_action(before_sight)

func change_rider_stance():
	if busy or selected==null or not action_save_ready():return
	if game.Riding.change(game,selected) and checkpoint_action("rider_stance"):
		play_sfx("select");finish_action()

func select_pending_rider() -> bool:
	for rider in game.living("player"):
		if game.Canto.eligible(game,rider):
			selected=rider;target=null;origin=null;cursor_tile=game.pos(rider);cursor_visible=true
			highlight();update_side();map_navigation.keep_visible(map_position(cursor_tile),action_occlusion());return true
	return false

func finish_action(before_sight=null,scouting_message=""):
	staff_recipient={};drop_mode=false
	scout_targets.clear();folding_runner=false
	selected=null;target=null;origin=null;refresh_pieces();highlight();update_side()
	if before_sight!=null:show_scouting_feedback(before_sight,scouting_message)
	if not await present_site_scenes():return
	if await check_result():return
	persist_campaign("battle")
	if select_pending_rider():return
	if preferences.values.auto_end and game.living("player").all(func(u):return u.acted):end_turn()

func guide_civilian(site: Dictionary):
	if busy or selected==null or not action_save_ready() or not game.Civilians.guide(game,selected,site):return
	if not checkpoint_action("guide_civilian"):return
	play_sfx("select")
	show_notice("%s · Heading for %s."%[site.escort.name,site.escort.refuge.name])
	await finish_action()

func free_civilian(site: Dictionary):
	if busy or selected==null or not action_save_ready() or not game.Civilians.release(game,selected,site):return
	if not checkpoint_action("free_civilian"):return
	busy=true;skip_combat=false
	play_sfx("guard")
	var figure=pieces.get_node_or_null("Civilian_"+site.id)
	if is_instance_valid(figure):
		var motion=figure.open_pen()
		if motion!=null:await combat_wait(motion)
	busy=false;skip_combat=false
	show_notice("%s is free. Cover the road to shelter."%site.escort.name).name="CivilianFreed"
	await finish_action()

func end_turn(resuming=false,losses_reviewed=false):
	if busy or screen!="battle" or (game.phase!="player" and not resuming) or not action_save_ready():return
	if not resuming and select_pending_rider():return
	if not resuming and not losses_reviewed and game.trials.release_rules:
		var patients=allies_bleeding_out(downed_allies())
		if not patients.is_empty() and (game.permadeath or patients.any(func(unit):return unit.id=="lyra")):
			show_phase_losses()
			return
	pending_ally_entries.clear()
	cancel_selection();busy=true
	var pending_opening=game.enemy_waves.duplicate()
	if not resuming:
		var bleeding=game.units.filter(func(unit):return game.DeathDoor.downed(unit)).map(func(unit):return unit.id)
		var had_downed=game.units.any(func(unit):return game.DeathDoor.downed(unit))
		var had_expiring_conditions=game.units.any(func(unit):
			return unit.team=="player" and (game.Conditions.has(game,unit,"asleep") or game.Conditions.exposure(game,unit)>0 or game.Conditions.disarmed(game,unit)))
		var consequences=game.begin_enemy_phase()
		if not checkpoint_action("local_phase" if game.phase==game.Watch.TEAM else "enemy_phase"):return
		var losses=[]
		for unit in game.units:
			if unit.id in bleeding and not game.DeathDoor.downed(unit):
				losses.append({"target":unit.id,"remaining":0,"hit":true,"casualty_effects":consequences.get(unit.id,{})})
		skip_combat=false;await map_bleedout_feedback(losses)
		if had_downed or had_expiring_conditions or not game.last_venom.is_empty():refresh_pieces();highlight()
		await present_casualties(losses)
		if await check_result():busy=false;return
	var after_watch=game.phase==game.Watch.TEAM
	if after_watch:
		if not await play_local_watch():return
		if await check_result():busy=false;return
		game.begin_hostile_phase()
		if not checkpoint_action("enemy_phase"):return
	if not resuming or after_watch:await present_enemy_opening(pending_opening,after_watch)
	if not await present_phase_scenes():return
	for e in game.Winch.enemy_order(game):
		if not game.can_act(e):continue
		if game.result()!="":break
		var choice=tactics.plan(game,e)
		var candidates=game.units.filter(func(u):return u.id==choice.target)
		var chosen=candidates[0] if not candidates.is_empty() else null
		var initial_hp={e.id:e.hp}
		if chosen!=null:initial_hp[chosen.id]=chosen.hp
		var before=game.progress_snapshot()
		var bonds_before=game.supports.state.duplicate(true)
		var path=game.movement_path(e,choice.position)
		var passed=game.slip_crossings(e,path)
		var night=game.Fog.active(game)
		var seen=game.Fog.sight(game) if night else {}
		var events=tactics.apply_plan(game,e,choice)
		var combat_origins=exchange_origins(events)
		var attack_tile=combat_origins.get(e.id,game.pos(e))
		if choice.action=="chest_raid":game.Treasure.refresh_lids(world,game)
		var friendly_exchange=chosen!=null and chosen.team==e.team and not events.is_empty()
		var challenge={} if friendly_exchange else commander_challenge(e,chosen,events)
		if not checkpoint_action("enemy_"+choice.action):return
		if night and choice.action=="supply_raid" and not seen.has(game.pos(e)):game.SupplyPosts.refresh(world,game)
		# Keep the whole action durable before its first presentation await.
		# Existing map figures retain pre-action health until feedback completes.
		if night:
			var figure=unit_nodes.get(e.id)
			if is_instance_valid(figure):
				for stretch in game.Fog.seen_segments(path,seen):
					figure.position=map_position(stretch[0]);figure.visible=true
					await animate_map_move(e,stretch,false,passed)
				figure.position=map_position(attack_tile);figure.visible=seen.has(attack_tile)
			if choice.get("signal_snuffed",false):
				rebuild_terrain_map(true);refresh_pieces();highlight();update_side()
				play_sfx("guard");show_notice("The lamp at %s went dark. Restore it to regain sight."%str(game.pos(e)))
				await get_tree().create_timer(.45).timeout
				continue
			if friendly_exchange and (not seen.has(game.pos(e)) or not seen.has(game.pos(chosen))):
				refresh_pieces();continue
			if choice.action!="breach" and not choice.has("hit_decoy") and not choice.get("ink_erased",false) and not choice.get("lowered_drawbridge",false) and not choice.get("escaped_commander",false) and not seen.has(attack_tile) and (chosen==null or chosen.team=="enemy" or events.is_empty()):
				if chosen!=null and chosen.team!="enemy" and seen.has(game.pos(chosen)) and choice.has("invocation"):
					var invocation=choice.invocation
					var art=invocation.art if invocation.landed else CombatHeal.RESISTED
					play_sfx("heal" if invocation.landed else "guard")
					await map_heal_feedback(chosen,chosen,0,false,art,false,invocation)
				if choice.get("stolen_tonic",false):show_notice(chosen.name+" lost a field tonic.").name="EnemyTonicTheft"
				refresh_pieces();continue
			if is_instance_valid(figure) and not events.is_empty():figure.visible=true
		else:await animate_map_move(e,path,false,passed)
		if choice.get("search",false) and seen.has(attack_tile):show_notice(e.name+" checks the last sighting.").name="EnemySearching"
		if choice.get("escaped_commander",false):
			var departing=unit_nodes.get(e.id)
			if is_instance_valid(departing) and (not night or seen.has(attack_tile)):
				skip_combat=false
				await frame_map_action([e])
				await present_edge_departure(departing,attack_tile)
				skip_combat=false
			refresh_pieces();highlight();update_side()
			show_notice(e.name+" escaped through "+game.Withdrawal.order(game).name+".",3.0).name="CommanderWithdrawn"
			continue
		if choice.has("hit_decoy"):
			await present_decoy_break(e,choice.hit_decoy)
			refresh_pieces();highlight()
			continue
		if choice.get("ink_erased",false):
			await present_ink_erasure(choice.ink_site,true)
			highlight();update_side()
			show_notice("The ink road has been erased. The well can redraw it.")
			await get_tree().create_timer(.45).timeout
			continue
		if choice.get("lowered_drawbridge",false):
			var site: Dictionary=choice.gate
			var span=game.Winch.water_span(site)+game.Winch.lifted_span(site)
			var witnessed=not night or span.any(func(tile):return seen.has(tile))
			rebuild_terrain_map(true)
			if witnessed:
				if site.floodgate.has("raises"):await present_linked_decks(site)
				show_notice("The far winch switched the decks." if site.floodgate.has("raises") else "The far winch lowered the drawbridge.")
			highlight();update_side()
			continue
		if not choice.get("raid_notice","").is_empty():show_notice(choice.raid_notice)
		if choice.get("stolen_tonic",false):show_notice("%s stole a field tonic from %s."%[e.name,chosen.name]).name="EnemyTonicTheft"
		if choice.action=="supply_raid":game.SupplyPosts.refresh(world,game)
		if choice.action=="breach":
			var site=game.info().site_scenes.filter(func(entry):return entry.id==choice.barrier)[0]
			await present_breach(site)
		if choice.action=="tonic" and e.hp>initial_hp[e.id]:
			play_sfx("heal");await map_heal_feedback(e,e,int(e.hp-initial_hp[e.id]))
		highlight(seen if night and not combat_origins.is_empty() else null);await get_tree().create_timer(.12).timeout
		if chosen!=null and choice.action=="heal" and chosen.hp>initial_hp[chosen.id] and (not night or seen.has(game.pos(chosen))):
			await staff_healing(e,chosen,int(chosen.hp-initial_hp[chosen.id]),before)
		elif chosen!=null and choice.has("invocation") and (not night or seen.has(game.pos(chosen))):
			var invocation=choice.invocation
			await staff_healing(e,chosen,0,before,invocation.art if invocation.landed else CombatHeal.RESISTED,{},invocation)
		elif choice.action=="siege" and chosen!=null and not events.is_empty():
			await present_siege_bell(events)
		elif chosen!=null and not events.is_empty():
			await cinematic(e,chosen,events,initial_hp,challenge,true,seen if night else null)
			await show_progress(before,bonds_before,chosen.id)
		refresh_pieces()
		if game.result()!="":break
	if await check_result():busy=false;return
	var recovery_before={}
	for unit in game.units:
		if unit.hp>0 and unit.hp<unit.max_hp:recovery_before[unit.id]=unit.hp
	var pending=game.enemy_waves.duplicate()
	var surge_sight=game.Fog.sight(game) if game.Flood.imminent(game) and game.Flood.current(game.info())!=Vector2i.ZERO and game.Fog.active(game) else null
	var travels=game.next_player_turn()
	if not checkpoint_action("player_phase"):
		sync_field_weather();highlight()
		return
	for unit in game.last_ally_arrivals:pending_ally_entries[unit.id]=true
	for travel in travels:
		var figure=pieces.get_node_or_null("Civilian_"+travel.id)
		if is_instance_valid(figure) and travel.from!=travel.to:
			await figure.walk(map_position(travel.to)).finished
	var shifted=not game.last_surge.get("shifts",[]).is_empty()
	if shifted:await present_surge(game.last_surge,surge_sight)
	if not game.faded_ink_roads.is_empty():await present_fading_ink()
	sync_field_weather()
	update_side();refresh_pieces();highlight()
	for travel in travels:
		if not travel.lines.is_empty():
			var closed=[false]
			show_dialogue(travel.lines,func():closed[0]=true,"closing")
			while not closed[0]:await get_tree().process_frame
			show_battle()
		if not travel.notice.is_empty():show_notice(travel.notice)
	if not game.last_surge.is_empty():
		if not shifted:await present_surge(game.last_surge,surge_sight)
		var report=PackedStringArray()
		var shifts=game.last_surge.get("shifts",[])
		for unit in game.units:
			if unit.team!="player" and not game.Fog.known(game,game.pos(unit)):continue
			var loss=game.last_surge.losses.get(unit.id,0)
			var swept=shifts.any(func(shift):return shift.id==unit.id)
			if loss>0 or swept:
				var detail=" −%d HP"%loss if loss>0 else ""
				if swept:detail+=(" and carried " if loss>0 else " carried ")+game.info().flood.current
				report.append(unit.name+detail)
		var warning=game.Flood.warning_name(game.info())
		var event="Steam rises through the grates." if game.Flood.is_steam(game.info()) else "Water sweeps over the crossing."
		if game.Flood.is_ink(game.info()):event="Ink spills over the northern landings."
		show_notice(warning+" · "+(", ".join(report) if not report.is_empty() else event),3.0)
	if await check_result():pending_ally_entries.clear();busy=false;return
	var allies=game.living("player")
	if not allies.is_empty():await frame_map_action([allies[0]])
	await announce_phase("player")
	if not game.last_ally_arrivals.is_empty():await present_allied_reserve_arrivals(game.last_ally_arrivals)
	if not await present_phase_scenes():return
	await present_reserve_arrivals(arrived_reserves(pending))
	if not game.last_ally_arrivals.is_empty():
		var arrivals=", ".join(game.last_ally_arrivals.map(func(unit):return unit.name))
		show_notice("Allied relief · "+arrivals+" reached the landing.",2.8).name="AlliedReservesArrived"
	await show_terrain_recovery(recovery_before,CombatHeal.RECOVERY_TINT,"",game.last_renewals)
	show_venom_losses()
	var ink_caught=game.last_ink_seals.filter(func(unit):return unit.team=="player" or game.Fog.known(game,game.pos(unit)))
	if not ink_caught.is_empty():
		show_notice("Ink seal · "+", ".join(ink_caught.map(func(unit):return unit.name))+" bound through their next phase.",3.2)
	if not game.faded_ink_roads.is_empty():
		show_notice("The ink road faded. Draw it again at the well." if game.faded_ink_roads.size()==1 else "The ink roads faded. Draw them again at the wells.",3.2)
	elif not game.Fog.bank_lights_due(game,game.turn).is_empty():
		show_notice("The bank light faded. The road is still open.",3.2)
	busy=false;update_side()
	persist_campaign("battle")

func present_enemy_opening(pending: Array,after_watch=false):
	var reserves=arrived_reserves(pending)
	var arriving: Array[Node3D]=[]
	if after_watch or not reserves.is_empty() or not game.last_renewals.is_empty():refresh_pieces();highlight()
	if not reserves.is_empty():
		if game.info().get("presentation","")=="valley_table":
			for wave in reserves:
				if not wave.get("arrive_on_defense",false) or not unit_nodes.has(wave.unit.id):continue
				var actor=unit_nodes[wave.unit.id]
				actor.hide();arriving.append(actor)
	update_side();await announce_phase("enemy")
	if not arriving.is_empty():await present_table_reserves(arriving)
	if not reserves.is_empty():await present_reserve_arrivals(reserves)
	if not phase_skip and not game.last_renewals.is_empty():
		await show_terrain_recovery({},CombatHeal.RECOVERY_TINT,"",game.last_renewals)
	show_venom_losses()

func play_local_watch() -> bool:
	update_side()
	await announce_phase(game.Watch.TEAM)
	for guard in game.living(game.Watch.TEAM):
		if game.result()!="":break
		if not game.can_act(guard):continue
		var order=tactics.plan(game,guard)
		var path=game.movement_path(guard,order.position)
		var events=tactics.apply_plan(game,guard,order)
		if not checkpoint_action("local_"+order.action):return false
		if not phase_skip:
			skip_combat=false
			await animate_map_move(guard,path,true)
			if not events.is_empty() and not skip_combat:
				music_mix(true)
				await map_combat_feedback(events)
				music_mix(false)
		refresh_pieces();highlight()
	return true

func add_allied_reserve_orders():
	for entry in game.AllyReserves.pending(game):
		var visible=game.Fog.known(game,entry.tile)
		var state=game.AllyReserves.status(game,entry)
		var badge=button_in(side,entry.recruit.name+" · "+state,focus_map_point.bind(entry.tile),busy or not visible)
		badge.name="AlliedReserve_"+entry.recruit.id
		var signal_id=entry.order.get("signal","")
		badge.tooltip_text="Inspect this recruit’s landing." if signal_id.is_empty() else "Signal: "+signal_id.capitalize()+". Keep the landing clear."
		if state==game.AllyReserves.OCCUPIED:
			var holder=game.AllyReserves.landing_occupants(game)[entry.tile]
			badge.tooltip_text="%s occupies the landing."%holder.name
		elif state==game.AllyReserves.IMPASSABLE:
			badge.tooltip_text="The recruit waits until the landing can be crossed."

func present_fading_ink():
	var sites=game.faded_ink_roads
	skip_combat=false
	battle_hint.text="Tab · Skip fading ink";arrange_battle_hint()
	var span: Array=sites.reduce(func(tiles,site):return tiles+game.Winch.water_span(site),[])
	await frame_map_action(span.map(func(tile):return {"x":tile.x,"y":tile.y}))
	await scenery.Storybook.fade_crossings(world,sites,func():return skip_combat)
	rebuild_terrain_map(true)
	skip_combat=false

func show_venom_losses():
	var report=PackedStringArray()
	for unit in game.units:
		var loss=int(game.last_venom.get(unit.id,0))
		if loss>0 and (unit.team=="player" or game.Fog.known(game,game.pos(unit))):
			report.append("%s −%d HP"%[unit.name,loss])
	if not report.is_empty():show_notice("Venom · "+", ".join(report),2.8)

func present_surge(surge: Dictionary,prior_sight=null):
	if phase_skip:return
	var steam=game.Flood.is_steam(game.info())
	var ink=game.Flood.is_ink(game.info())
	var tiles=game.Flood.known_points(game) if ink else surge.tiles
	if prior_sight!=null:tiles=tiles.filter(func(tile):return prior_sight.has(tile))
	var flow=game.Flood.current(game.info())
	var directional=flow!=Vector2i.ZERO
	if not directional:flow=Vector2i.DOWN
	var slides=surge.get("shifts",[]).filter(func(shift):
		var unit=game.at(shift.to)
		return unit_nodes.has(shift.id) and (prior_sight==null or (unit!=null and unit.team=="player") or (prior_sight.has(shift.from) and prior_sight.has(shift.to))))
	if tiles.is_empty() and slides.is_empty():return
	skip_combat=false
	var forecast_marks=markers.get_node_or_null("FloodMarks") if directional or ink else null
	var restore_marks=is_instance_valid(forecast_marks) and forecast_marks.visible
	if restore_marks:forecast_marks.hide()
	var wide={}
	var frame=map_navigation.safe_rect().grow(-52)
	var hint_before=battle_hint.text
	if directional and not slides.is_empty() and frame.has_area():
		wide=map_navigation.capture_view()
		battle_hint.text="Tab · Skip the current";arrange_battle_hint()
		var figures=slides.map(func(shift):return unit_nodes[shift.id])
		map_navigation.focus_subjects(figures,frame,11.5,.32)
		await combat_wait(map_navigation.motion)
	var crests=[]
	var ink_pools: MeshInstance3D
	if not skip_combat:
		if ink:ink_pools=MapOverlay.ink_tide(markers,tiles,map_height)
		else:crests=MapOverlay.steam_plumes(markers,tiles,map_height) if steam else MapOverlay.surge_crests(markers,tiles,map_height,flow,directional)
	var wash=create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE)
	if ink_pools!=null:
		var material=ink_pools.material_override as ShaderMaterial
		wash.tween_method(func(progress):material.set_shader_parameter("progress",progress),0.0,1.0,.70)
		play_sfx("folio-stroke")
	var travel=Vector3.UP if steam else Vector3(flow.x,0,flow.y)
	var distance=1.12 if directional else .72
	var sweep_time=.66 if directional else .55
	for crest in crests:
		wash.tween_property(crest,"position",crest.position+travel*distance,sweep_time)
	if directional and not crests.is_empty():
		wash.tween_property(crests[0].material_override,"albedo_color:a",0.0,.24).set_delay(.44)
		play_sfx("flood-rush")
	for shift in slides:
		var figure=unit_nodes[shift.id]
		var start=map_position(shift.from);var landing=map_position(shift.to)
		var step=MapSurface.crossing(start,landing)
		wash.tween_method(func(progress: float):
			var foot=start.lerp(step,progress*2.0) if progress<.5 else step.lerp(landing,(progress-.5)*2.0)
			figure.position=foot+Vector3.UP*(.11*sin(progress*PI)),
			0.0,1.0,.42).set_delay(.14).set_ease(Tween.EASE_IN_OUT)
	await combat_wait(wash)
	for shift in slides:unit_nodes[shift.id].position=map_position(shift.to)
	for crest in crests:
		if is_instance_valid(crest):crest.queue_free()
	if is_instance_valid(ink_pools):ink_pools.queue_free()
	if not wide.is_empty():
		var close=map_navigation.capture_view()
		if not skip_combat:await combat_wait(map_navigation.return_from_combat(close,wide,.27))
		map_navigation.apply_return(1.0,close,wide)
		map_navigation.stop()
		battle_hint.text=hint_before;arrange_battle_hint()
	if restore_marks and is_instance_valid(forecast_marks):forecast_marks.show()
	skip_combat=false

func arrived_reserves(pending: Array) -> Array:
	return pending.filter(func(wave):return wave.unit in game.units and wave.unit.hp>0)

func present_reserve_arrivals(arrivals: Array):
	var ordinary=arrivals.filter(func(wave):return game.Summons.name_for(game,wave).is_empty())
	if not ordinary.is_empty():
		var assembling=ordinary.any(func(wave):return game.reserve_waiting(wave.unit))
		show_notice("Enemy reserves arrived · they act next turn." if assembling else "Enemy reinforcements arrived.")
	var summoned=arrivals.filter(func(wave):
		return not game.Summons.name_for(game,wave).is_empty() and game.Fog.known(game,game.pos(wave.unit)))
	if summoned.is_empty():return
	show_notice("An enemy summon takes shape · It acts next turn." if summoned.size()==1 else "Enemy summons take shape · They act next turn.")
	if phase_skip or game.info().get("field_setting","")!="storybook":return
	var folds=[]
	for wave in summoned:
		var fold=preload("res://scripts/storybook_defeat.gd").new()
		pieces.add_child(fold);fold.build(map_position(game.pos(wave.unit))+Vector3.UP*.31)
		fold.scatter(.76)
		folds.append(fold)
	var motion=create_tween()
	motion.tween_method(func(progress: float):
		for fold in folds:
			if is_instance_valid(fold):fold.scatter(progress),.76,.19,.45).set_trans(Tween.TRANS_SINE)
	await motion.finished
	for fold in folds:
		if is_instance_valid(fold):fold.queue_free()

func allied_landing_source(unit: Dictionary) -> Vector2i:
	var tile=game.pos(unit)
	var size=game.board_size()
	if tile.x in [0,size.x-1] or tile.y in [0,size.y-1]:return tile+MapSurface.edge_step(tile,size)
	var away_from=Vector2(size-Vector2i.ONE)*.5
	for order in game.info().get("ally_reserves",[]):
		if order.recruit!=unit.id or not order.has("signal"):continue
		for scene in game.info().get("site_scenes",[]):
			if scene.id==order.signal:away_from=Vector2(tile)*2.0-Vector2(game.Winch.point(scene.position))
	var occupied=game.AllyReserves.landing_occupants(game)
	var best=tile
	var distance=-INF
	for offset in tactics.DIRECTIONS:
		var candidate=tile+offset
		if not game.Fog.known(game,candidate) or not game.AllyReserves.landing_issue(game,candidate,occupied).is_empty():continue
		var separation=away_from.distance_squared_to(Vector2(candidate))
		if separation>distance:best=candidate;distance=separation
	return best

func present_allied_reserve_arrivals(arrivals: Array):
	var visible=arrivals.filter(func(unit):return is_instance_valid(unit_nodes.get(unit.id)))
	if not phase_skip and not visible.is_empty():
		if game.info().get("presentation","")=="valley_table":
			var figures: Array[Node3D]=[]
			for unit in visible:figures.append(unit_nodes[unit.id])
			await present_table_reserves(figures)
		else:
			skip_combat=false
			battle_hint.text="Tab · Skip allied arrival";arrange_battle_hint()
			await frame_map_action(visible)
			if not skip_combat:
				var entry=create_tween().set_parallel(true)
				for unit in visible:
					var actor=unit_nodes[unit.id]
					var tile=game.pos(unit)
					var source=allied_landing_source(unit)
					var step=tile-source
					var landing=map_position(tile)
					var ground=map_position(source) if Rect2i(Vector2i.ZERO,game.board_size()).has_point(source) else landing-Vector3(step.x,0,step.y)
					actor.position=landing.lerp(ground,.66)
					actor.set_tactical_details_visible(false,false);actor.begin_rescue_transfer(0.0);actor.show()
					if step!=Vector2i.ZERO:
						actor.face_step(step);map_facings[unit.id]=actor.player.facing
						entry.tween_callback(map_step_feedback.bind(unit,tile,step,0)).set_delay(.26)
					entry.tween_property(actor,"position",landing,.43).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
					entry.tween_method(actor.set_rescue_opacity,0.0,1.0,.26)
				await combat_wait(entry)
			skip_combat=false
	pending_ally_entries.clear()
	refresh_pieces();highlight();update_battle_hint();arrange_battle_hint()

func present_table_reserves(arriving: Array[Node3D]):
	if phase_skip:
		for actor in arriving:actor.show()
		return
	var began_at_home=map_navigation.at_home()
	map_navigation.stop()
	var view=map_navigation.capture_view()
	var board=game.board_size()
	var overview=ValleyBattle.reserve_view(camera,board,view)
	var progress=[0.0]
	var apply_view=func(weight: float):
		progress[0]=weight
		map_navigation.apply_return(weight,view,overview)
	var pan=func(from: float,to: float):
		var motion=create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		motion.tween_method(apply_view,from,to,.22)
		return motion
	var resize=func():
		if began_at_home:view.merge(map_camera(),true)
		overview.merge(ValleyBattle.reserve_view(camera,board,view),true)
		apply_view.call(progress[0])
	var viewport=get_viewport()
	viewport.size_changed.connect(resize)
	var resting=arriving.map(func(actor):return actor.position)
	var ui_visible=ui.visible;var marks_visible=markers.visible
	ui.hide();markers.hide();skip_combat=false
	if await combat_wait(pan.call(0.0,1.0)):
		var placement=create_tween().set_parallel(true)
		var delay=.16/maxi(1,arriving.size()-1)
		for index in arriving.size():
			var actor=arriving[index]
			actor.position=resting[index]+Vector3.UP*.84
			actor.show()
			var moment=index*delay
			placement.tween_property(actor,"position",resting[index],.22).set_delay(moment).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
			if index<3:placement.tween_callback(func():travel_audio.step("=","",index)).set_delay(moment+.22)
		await combat_wait(placement)
	for index in arriving.size():
		arriving[index].position=resting[index];arriving[index].show()
	await combat_wait(pan.call(progress[0],0.0))
	viewport.size_changed.disconnect(resize)
	map_navigation.apply_return(1.0,view,view);map_navigation.stop()
	ui.visible=ui_visible;markers.visible=marks_visible;skip_combat=false

func selected_model_builders() -> Array:
	var revised=preferences.values.character_models=="revised"
	var result=[]
	for entry in [[revised_enemies,debug_session.revised_enemies],[debug_vanguard,debug_session.revised_vanguard],[debug_duelists,debug_session.revised_duelists],[debug_caster,debug_session.revised_caster],[debug_warden,debug_session.revised_warden],[debug_corsair,debug_session.revised_corsair],[debug_ranger,debug_session.revised_ranger],[debug_knight,debug_session.revised_knight],[debug_rider,debug_session.revised_rider]]:
		if (entry[1] if debug_session.active else revised):result.append(entry[0])
	return result

func prefetch_battle_models():
	if preferences.values.combat=="map":return
	# Pay first-use source loading during setup, before chapter/phase animations.
	# This also covers restored battles and enabling revised models in Options.
	var visuals=game.units.filter(func(unit):return not game.Press.part(unit)).map(model_identity)
	for builder in selected_model_builders():
		for unit in visuals:builder.prefetch(unit,true)

func model_identity(unit: Dictionary) -> Dictionary:
	if unit.has("class_transfer"):
		var uniform=unit.duplicate()
		uniform.id=game.Retraining.rig(unit);uniform.company_identity=CharterArt.identity(unit)
		return uniform
	if not unit.has("art_id"):return unit
	var visual=unit.duplicate()
	visual.id=unit.art_id
	visual.company_identity=CharterArt.identity(unit)
	if unit.has("parley_id"):visual.team="player"
	return visual

func prepare_forecast_fighters(units: Array):
	if busy or forecast_match==units:return
	clear_forecast_fighters(units)
	forecast_match=units.duplicate(true)
	var preparation=forecast_preparation
	# Let the forecast draw first. A short delay filters out quick target changes.
	await get_tree().create_timer(.16).timeout
	for unit in forecast_match:
		if preparation!=forecast_preparation:return
		if screen!="battle" or busy or is_instance_valid(battle_menu):
			clear_forecast_fighters();return
		if forecast_fighters.has(unit.id):continue
		forecast_fighters[unit.id]=make_fighter(unit,Vector3.ZERO,forecast_stage)
		await get_tree().process_frame

func clear_forecast_fighters(keep: Array=[]):
	forecast_preparation+=1
	if keep.is_empty():
		forecast_match=[]
		release_prepared_fighters(forecast_fighters)
		return
	# The selected actor can follow the cursor between forecasts. Compare
	# saved unit snapshots so equipment and stance changes rebuild their rig.
	forecast_match=forecast_match.filter(func(unit):return unit in keep and forecast_fighters.has(unit.id))
	var retained_ids=forecast_match.map(func(unit):return unit.id)
	for id in forecast_fighters.keys():
		if id in retained_ids:continue
		forecast_fighters[id].queue_free()
		forecast_fighters.erase(id)

func take_forecast_fighters(units: Array) -> Dictionary:
	var prepared={}
	if forecast_match==units:
		prepared=forecast_fighters
		forecast_fighters={}
	clear_forecast_fighters()
	return prepared

func release_prepared_fighters(prepared: Dictionary):
	for fighter in prepared.values():
		if is_instance_valid(fighter):fighter.queue_free()
	prepared.clear()

func place_combat_fighter(unit: Dictionary,position: Vector3,prepared: Dictionary) -> Node3D:
	var fighter=prepared.get(unit.id)
	prepared.erase(unit.id)
	if is_instance_valid(fighter):
		fighter.reparent(stage,false);fighter.position=position
	else:fighter=make_fighter(unit,position)
	add_arena_contact_shadow(fighter,unit)
	return fighter

func add_arena_contact_shadow(fighter: Node3D,unit: Dictionary):
	var floor_height=stage.global_position.y if unit.get("airborne",false) else fighter.global_position.y
	ArenaContactShadow.new().configure(fighter,floor_height,game.Riding.mounted(unit),
		stage.get_meta("environment","village"),unit.get("airborne",false))

func can_show_exchange(a: Dictionary,b: Dictionary) -> bool:
	return preferences.show_cinematic(a.team) and a.team!=game.Watch.TEAM and b.team!=game.Watch.TEAM and not game.Paper.is_runner(a) and not game.Paper.is_runner(b) and not game.Press.part(a) and not game.Press.part(b)

func make_fighter(u,position,parent: Node3D=null) -> Node3D:
	var destination=stage if parent==null else parent
	var visual=model_identity(u)
	for builder in selected_model_builders():
		var actor=builder.build(destination,visual,position,true)
		if actor!=null:return actor
	return fighters.build(destination,visual,position)

func staff_healing(healer,recipient,amount: int,before: Dictionary={},art="",exchange: Dictionary={},invocation: Dictionary={}):
	var revived=amount>0 and recipient.hp==amount
	var patient=unit_nodes.get(recipient.id)
	# A newly placed patient starts in the wounded pose until treatment arrives.
	if revived and patient!=null and not patient.downed:patient.show_wounded_pose()
	if not can_show_exchange(healer,recipient):
		if not exchange.is_empty():
			skip_combat=false;await present_commander_challenge(exchange,true)
		play_sfx("guard" if art==CombatHeal.RESISTED else "heal")
		await map_heal_feedback(healer,recipient,amount,revived,art,true,invocation)
		if not game.Wear.usable(game,healer):announce_broken_gear([{"broken":game.item_for(healer).name}])
		return
	var previous=before.get(healer.id,{})
	var old_max=previous.get("battle_max_hp",previous.get("max_hp",healer.max_hp))
	var old_hp=healer.hp-(healer.max_hp-old_max)
	var limits={healer.id:old_max,recipient.id:invocation.get("limit_before",recipient.max_hp)}
	var event={"actor":healer.id,"target":recipient.id,"healing":amount,"health_limits":limits,"revived":revived}
	if invocation.has("limit_before"):event.health_limit_after=recipient.max_hp
	if invocation.has("repair"):event.gear_repair=invocation.repair
	if not art.is_empty():event.staff_art=art
	if not game.Wear.usable(game,healer):event.broken=game.item_for(healer).name
	await cinematic(healer,recipient,[event],{healer.id:old_hp,recipient.id:invocation.get("health_before",recipient.hp-amount)},exchange)

func commander_challenge(attacker: Dictionary,defender,events: Array) -> Dictionary:
	if defender==null or events.is_empty() or (events[0].has("healing") or events[0].has("emplacement")):return {}
	var personal=Commanders.take_exchange(game,"commander",attacker,defender)
	var first=Commanders.field_challenge(game,attacker,defender)
	if not first.is_empty():
		if first.token in game.story_seen:return personal
		game.story_seen.append(first.token)
		return {"lines":[{"unit":first.unit,"line":first.line}]+personal.get("lines",[])}
	if not personal.is_empty():return personal
	return Commanders.take_challenge(attacker,defender,game.info().boss,game.story_seen)

func commander_caption(challenge: Dictionary,on_map: bool) -> Control:
	var host=ui
	var right_inset=343 if on_map else 22
	var frame=CenterContainer.new()
	frame.name="CommanderChallenge"
	frame.mouse_filter=Control.MOUSE_FILTER_IGNORE
	host.add_child(frame)
	frame.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	frame.offset_left=22
	frame.offset_right=-right_inset
	frame.offset_top=112 if on_map else 34
	frame.offset_bottom=frame.offset_top
	var card=PanelContainer.new()
	var card_style=InterfaceSkin.sheet(true,14,9)
	card.add_theme_stylebox_override("panel",card_style)
	card.mouse_filter=Control.MOUSE_FILTER_IGNORE
	frame.add_child(card)
	var row=HBoxContainer.new()
	row.add_theme_constant_override("separation",12)
	row.mouse_filter=Control.MOUSE_FILTER_IGNORE
	card.add_child(row)
	var portrait=TextureRect.new()
	portrait.name="CommanderPortrait"
	var expression=challenge.get("expression","")
	portrait.texture=portraits.get_unit_portrait(challenge.unit) if expression.is_empty() else portraits.get_dialogue_portrait(CharterArt.identity(challenge.unit),expression)
	portrait.custom_minimum_size=Vector2(56,68)
	portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.mouse_filter=Control.MOUSE_FILTER_IGNORE
	row.add_child(portrait)
	var text=VBoxContainer.new()
	text.alignment=BoxContainer.ALIGNMENT_CENTER
	text.mouse_filter=Control.MOUSE_FILTER_IGNORE
	row.add_child(text)
	text.add_theme_constant_override("separation",2)
	var speaker=label_in(text,challenge.unit.name,20,InterfaceSkin.GOLD)
	speaker.name="Speaker"
	speaker.add_theme_font_override("font",InterfaceSkin.display())
	var line=label_in(text,challenge.line,21,InterfaceSkin.LIGHT)
	line.name="ChallengeLine"
	var horizontal_insets=22+right_inset+card_style.get_minimum_size().x+portrait.custom_minimum_size.x+row.get_theme_constant("separation")
	var fit=func():
		var width=clampf(host.size.x-horizontal_insets,1,416)
		text.custom_minimum_size.x=width
		line.add_theme_font_size_override("font_size",20 if on_map and width<280 else 21)
	host.resized.connect(fit)
	frame.tree_exiting.connect(func():
		if is_instance_valid(host) and host.resized.is_connected(fit):host.resized.disconnect(fit))
	fit.call()
	return frame

func present_commander_challenge(challenge: Dictionary,on_map: bool,frame_speaker: Callable=Callable()):
	for entry in challenge.get("lines",[challenge]):
		if skip_combat:break
		if frame_speaker.is_valid():frame_speaker.call(entry.unit.id)
		var caption=commander_caption(entry,on_map)
		var reading_time=clampf(.65+entry.line.length()*.03,1.45,5.45)
		await combat_pause(reading_time)
		if is_instance_valid(caption):caption.free()

func cinematic(a,b,events,initial_hp={},challenge: Dictionary={},show_casualties=true,prior_sight=null,prepared: Dictionary={}):
	if events.is_empty():release_prepared_fighters(prepared);return
	var solo_art: String=events[0].get("solo_staff","")
	var staff_transfer=events[0].get("staff_transfer",false)
	var staff_exchange=events[0].has("healing")
	var mirror_cast=solo_art==game.StaffArts.MIRROR_ART
	var fog_only=solo_art in [game.StaffArts.LANTERN_ART,game.StaffArts.LATCH_ART,game.StaffArts.TETHER_ART,game.StaffArts.BRIAR_ART] or staff_transfer or mirror_cast
	var lunge_origins: Dictionary=events[0].get("lunge_origins",{})
	var driven_back: Dictionary=events[0].get("driven_back",{})
	var retreat: Dictionary=events[0].get("mounted_retreat",{})
	var origins=exchange_origins(events)
	a=at_exchange_start(a,origins);b=at_exchange_start(b,origins)
	skip_combat=false
	map_navigation.stop()
	if not can_show_exchange(a,b):
		release_prepared_fighters(prepared)
		music_mix(true)
		if not challenge.is_empty():await present_commander_challenge(challenge,true)
		await map_combat_feedback(events,prior_sight)
		music_mix(false)
		if show_casualties:await present_casualties(events)
		announce_broken_gear(events)
		return
	# A patient who stays carried is represented by the carrier on the map.
	var target_sprite_id=b.get("carried_by","")
	if target_sprite_id.is_empty():target_sprite_id=b.id
	var focal_units=[a.id] if not solo_art.is_empty() and not staff_transfer else [a.id,target_sprite_id]
	var combat_sprites: Array = []
	var pairings=[[a,b,a.id]] if not solo_art.is_empty() else [[a,b,a.id],[b,a,target_sprite_id]]
	for pair in pairings:
		var sprite_id=pair[2]
		var visual=unit_nodes.get(sprite_id)
		if visual!=null:
			combat_sprites.append(visual)
			if solo_art.is_empty():
				visual.face_toward(game.pos(pair[1]),game.pos(pair[0]));map_facings[sprite_id]=visual.player.facing
	var tactical_view=map_navigation.capture_view()
	var map_viewport=camera.get_viewport()
	var approach_extent=map_viewport.get_visible_rect().size
	var home_viewport=approach_extent if map_navigation.at_home() else Vector2.ZERO
	var focus=(map_position(game.pos(a))+map_position(game.pos(b)))*.5
	if fog_only or game.Fog.active(game):
		for mark in markers.get_children():
			if mark.name not in game.Fog.MAP_LAYERS:mark.hide()
	else:markers.hide()
	# Keep the exchange readable while the lower camera lets scenery cover bystanders.
	var bystanders=prepare_tactical_cut(focal_units,0.0)
	var tactical_controls={}
	for control in ui.get_children():tactical_controls[control]=control.visible;control.hide()
	var playback=preload("res://scripts/combat_playback.gd").new()
	playback.configure(ui,debug_session.active,preferences.values.combat_speed=="fast")
	interface_audio.watch(playback.fast_button)
	interface_audio.watch_navigation(playback.skip_button)
	# Skip disables its button first, so acknowledge the one-shot request itself.
	playback.skip_requested.connect(request_combat_skip)
	var horizon=environment.sky.sky_material.sky_horizon_color
	var folio_cut=game.info().get("field_setting","")==scenery.Storybook.SETTING
	var crossing_ink=scenery.Storybook.arena_crossing(game,game.pos(b),game.pos(a)) if folio_cut else {}
	var veil=CombatTransition.new();veil.configure(ui,func():return camera.unproject_position(focus),horizon,
		func():return map_navigation.combat_bounds(combat_sprites) if not combat_sprites.is_empty() else Rect2(),folio_cut,crossing_ink)
	var match_arena=not folio_cut and solo_art.is_empty()
	var preserve_map_frame=OS.has_feature("web") or (match_arena and DisplayServer.get_name()!="headless")
	veil.conceal_framed(preserve_map_frame)
	var chart_ink=ValleyBattle.grid_material(world)
	if solo_art.is_empty() and not staff_exchange and not skip_combat:music_mix(true)
	play_sfx("folio-fold" if folio_cut else "valley-approach" if chart_ink!=null else "approach")
	var push_time=CombatTransition.APPROACH_SECONDS
	var ready_sprites=[]
	if solo_art.is_empty() and not staff_exchange:
		for unit in [a,b]:
			var visual=unit_nodes.get(unit.id)
			if visual==null or not visual.is_visible_in_tree() or unit.weapon=="staff" or game.Conditions.has(game,unit,"asleep"):continue
			var ready=visual.cut_ready_pose()
			if ready.is_empty():continue
			visual.pose_cut_ready(1.0,ready)
			ready_sprites.append({"visual":visual,"pose":ready,"start":0.0 if unit.id==events[0].actor else -.33})
	var heading=Vector3.ZERO
	if combat_sprites.size()==2 and solo_art.is_empty() and not staff_exchange:
		heading=map_navigation.combat_heading(game.pos(b)-game.pos(a))
	var push=map_navigation.approach_combat(focus,push_time,combat_sprites,heading)
	for ready in ready_sprites:
		ready.visual.rest_pose()
		push.parallel().tween_method(ready.visual.pose_cut_ready.bind(ready.pose),ready.start,1.0,push_time)
	push.parallel().tween_method(dim_bystanders.bind(bystanders),0.0,1.0,push_time)
	if chart_ink!=null:
		chart_ink.set_shader_parameter("combat_focus",Vector2(focus.x,focus.z))
		push.parallel().tween_method(func(value):chart_ink.set_shader_parameter("combat_strength",value),0.0,1.0,push_time)
	await push.finished
	var refit_approach=map_navigation.refit_combat_approach.bind(focus,combat_sprites)
	map_viewport.size_changed.connect(refit_approach)
	if map_viewport.get_visible_rect().size!=approach_extent:refit_approach.call()
	if preserve_map_frame and not skip_combat:await veil.keep_scene_frame(camera,match_arena)
	if veil.motion.is_running():await veil.motion.finished
	map_viewport.size_changed.disconnect(refit_approach)
	var close_map_view=map_navigation.capture_view()
	for ready in ready_sprites:ready.visual.rest_pose()
	if skip_combat:
		if preserve_map_frame:await veil.close_map_frame()
		release_prepared_fighters(prepared)
		await return_to_tactical_map(veil,playback,close_map_view,tactical_view,tactical_controls,focus,home_viewport,focal_units,{},prior_sight if fog_only else null)
		return
	var map_x_a=camera.unproject_position(map_position(game.pos(a))).x
	var map_x_b=camera.unproject_position(map_position(game.pos(b))).x
	var actor_on_left=map_x_a<=map_x_b+.5
	var opening_direction=1.0 if actor_on_left else -1.0
	for n in stage.get_children():stage.remove_child(n);n.queue_free()
	stage.process_mode=Node.PROCESS_MODE_INHERIT;stage.visible=true
	var arena_context=scenery.combat_context(game,a,b,opening_direction)
	var ranged=staff_exchange or game.distance(a,b)>1 or a.weapon in ["bow","magic"] or b.weapon in ["bow","magic"]
	var mounted=game.Riding.mounted(a) or game.Riding.mounted(b)
	var near_treatment=staff_exchange and a.team==b.team and game.distance(a,b)==1 and not mounted and not events[0].get("revived",false) and events[0].get("healing",0)>0 and events[0].get("staff_art","").is_empty()
	var spacing=1.4 if near_treatment else 2.0 if ranged else 1.6
	if events.any(func(event):return event.has("edge_spell") and not event.get("support_strike",false)):spacing=2.5
	if solo_art.is_empty() and not staff_exchange and events.any(func(event):return not event.get("support_strike",false) and (a if event.actor==a.id else b).weapon=="bow"):
		spacing=CombatCamera.archery_spacing(game.distance(a,b))
	var opening_charge=events[0].get("cavalry_charge",false)
	var runway=2.20 if opening_charge else 0.0
	var feet=Vector2(-spacing-runway,spacing)*opening_direction
	if arena_context.has("greywood_crossing"):
		arena_context.greywood_crossing.feet=feet if solo_art.is_empty() else Vector2.ZERO
	var old_lighting=battle_lighting(arena_context.environment,true,arena_context.get("field_setting",""),
		arena_context.lighting,arena_context.get("harbor_mist",false),arena_context.get("scheduled_rain",false))
	veil.set_horizon(environment.sky.sky_material.sky_horizon_color)
	field_audio.select(FieldAudio.location_track(arena_context))
	var arena_center=Vector3(35,0,0)
	scenery.battle_landscape(stage,arena_center,arena_context)
	if arena_context.get("cinderford_valley",false) and arena_context.terrain!="~":
		FieldStandard.cinderford_cutaway(world,stage,scenery,arena_center,game.pos(a),game.pos(b),opening_direction,arena_context.terrain=="=")
	scenery.transfer_environment_motion(world,stage,arena_context.environment)
	world.hide();pieces.hide();markers.hide()
	if not solo_art.is_empty():
		await present_solo_invocation(a,arena_context,veil,solo_art,prepared)
		await suspend_combat_arena(veil,arena_context,old_lighting,[])
		var departure={b.id:game.pos(b)} if staff_transfer and not skip_combat else {}
		await return_to_tactical_map(veil,playback,close_map_view,tactical_view,tactical_controls,focus,home_viewport,focal_units,departure,prior_sight,{},initial_hp,solo_art)
		return
	var bank=arena_context.get("kiln_bank",0.0)
	var actor=place_combat_fighter(a,Vector3(35+feet.x,scenery.KilnYard.bank_height(bank,feet.x),0),prepared)
	var defender=place_combat_fighter(b,Vector3(35+feet.y,scenery.KilnYard.bank_height(bank,feet.y),0),prepared)
	release_prepared_fighters(prepared)
	actor.rotation.y=-opening_direction*PI/2;defender.rotation.y=opening_direction*PI/2
	var contact_terrain=arena_context.terrain
	for pair in [[actor,a],[defender,b]]:
		bind_combat_steps(pair[0],pair[1],contact_terrain,arena_context.environment)
	if actor.has_method("face_opponent"):actor.face_opponent(defender)
	if defender.has_method("face_opponent"):defender.face_opponent(actor)
	if events[0].get("staff_art","")!="Sleep" and game.Conditions.has(game,b,"asleep"):
		defender.set_sleeping(true)
	if events[0].get("revived",false):defender.pose("down",.01)
	var resting_patient=near_treatment and defender is ImportedFighter and defender.prepare_treatment()
	if resting_patient:defender.pose("treatment_ready",defender.poses.treatment_ready.duration)
	var director=CombatCamera.new();stage.add_child(director);director.configure(camera,[actor,defender],staff_exchange,game.distance(a,b)==1)
	if director.company_models:
		scenery.light_combatants(stage,arena_context.environment,[actor,defender],arena_context.field_setting,arena_context.get("greywood_horizon",false))
	# Hold the opening shot under the veil while the renderer prepares it.
	var entrance=director.enter(actor.position,defender.position,ranged,mounted)
	entrance.pause()
	await get_tree().process_frame
	await get_tree().process_frame
	var matched_cut=veil.can_match_map_frame() and not skip_combat
	if preserve_map_frame and not matched_cut:await veil.close_map_frame()
	entrance.play()
	var reveal_height=1.25 if mounted else .95
	if not skip_combat:
		if staff_exchange:music_mix(true)
		if folio_cut:scenery.Storybook.unfold_woodland(stage)
	var reveal_focus=func():return camera.unproject_position((actor.global_position+defender.global_position)*.5+Vector3.UP*reveal_height)
	if matched_cut:
		var half_span=func():return absf(camera.unproject_position(actor.global_position).x-camera.unproject_position(defender.global_position).x)*.5
		await veil.reveal_through_frame(reveal_focus,CombatTransition.ARENA_REVEAL_SECONDS,half_span)
	else:await veil.reveal(CombatTransition.ARENA_REVEAL_SECONDS,reveal_focus).finished
	veil.hide()
	var displayed_hp={};var entries=[]
	var opens_with_counter=events[0].get("first_draw",false)
	var arena_order=[a,b] if actor_on_left else [b,a]
	for unit in arena_order:
		var hp=int(initial_hp.get(unit.id,unit.hp))
		if opens_with_counter and unit==a and not initial_hp.is_empty():
			hp-=int(events[0].exchange_forecast[a.id].art_cost)
		if initial_hp.is_empty():
			for strike_event in events:
				if strike_event.target==unit.id:hp+=strike_event.get("damage",0)-strike_event.get("healing",0)-strike_event.get("reserve_health",0)
				if strike_event.actor==unit.id:hp+=strike_event.get("cast_cost",0)+strike_event.get("art_cost",0)-strike_event.get("drain",strike_event.get("sol",0))
		var opponent=b if unit.id==a.id else a
		var snapshot=events[0].get("exchange_forecast",{}).get(unit.id,{})
		var opening_limit=events[0].get("health_limits",{}).get(unit.id,snapshot.get("max_hp",unit.max_hp))
		displayed_hp[unit.id]=mini(hp,opening_limit)
		var triangle=0 if staff_exchange else snapshot.triangle if not snapshot.is_empty() else game.forecast(unit,opponent).triangle
		entries.append({"unit":unit,"hp":displayed_hp[unit.id],"portrait":portraits.get_unit_portrait(unit),"class_name":game.class_name_for(unit),"weapon":game.item_for(unit).name,"weapon_id":game.item_for(unit).id,"triangle":triangle,"forecast":snapshot,"health_max":opening_limit})
	var banner=CombatHUD.new();banner.configure(ui,entries);banner.reveal()
	var caption=CombatCaption.new();caption.configure(ui)

	var finished_exchange=false
	var map_defeat={}
	var dodge: Tween
	if challenge.is_empty():await combat_pause(.18 if director.follows_studied_duel(ranged,mounted) else .3)
	elif challenge.has("lines") and (not staff_exchange or near_treatment):
		await present_commander_challenge(challenge,false,func(speaker):
			if near_treatment:director.cut_to_staff_speaker(actor.position,defender.position,speaker==b.id)
			elif speaker==a.id:director.cut_to_speaker(actor,defender)
			else:director.cut_to_speaker(defender,actor))
		if not skip_combat:director.establish(actor.position,defender.position,ranged,mounted)
	else:await present_commander_challenge(challenge,false)
	var recurve_start=CombatCamera.recurve_pair_start(events,a,b) if director.company_models else -1
	for strike_index in events.size():
		if skip_combat:break
		var event=events[strike_index]
		var recurve_repeat=recurve_start>=0 and strike_index==recurve_start+1
		var assisting=event.get("support_strike",false)
		var attacking_side=event.actor==a.id or assisting
		var who=actor if attacking_side else defender
		var whom=defender if attacking_side else actor
		var unit=a if attacking_side else b
		var lead_spot=actor.position
		if assisting:
			unit=game.units.filter(func(member):return member.id==event.actor)[0]
			var lane=2.0*CombatCamera.archery_spacing(event.support_range) if unit.weapon=="bow" else maxf(3.8,absf(actor.position.x-defender.position.x))
			var ready=defender.position+Vector3(-opening_direction*lane,0,0)
			var entry=ready+Vector3(-opening_direction*1.16,0,.58)
			who=make_fighter(unit,entry)
			add_arena_contact_shadow(who,unit)
			who.name="SupportStriker";who.rotation.y=actor.rotation.y
			if who.has_method("face_opponent"):who.face_opponent(whom)
			bind_combat_steps(who,unit,contact_terrain,arena_context.environment)
			director.subjects.append(who)
			director.support_active=true
			var mounted_support=mounted or game.Riding.mounted(unit)
			var lead_clear=lead_spot+Vector3(-opening_direction*.62,0,-1.82 if mounted_support else -1.25)
			director.shot(ready,whom.position,"approach",true,mounted_support,.27,unit.weapon)
			caption.show_line(unit.name+(" · Covering shot" if unit.weapon=="bow" else " · Support strike"),"revival")
			banner.mark_actor(unit.id)
			if not await combat_wait(CombatSupportMotion.exchange(stage,actor,who,lead_clear,ready,true)):break
			actor.pose("idle",.13)
		if event.has("healing"):
			caption.hide()
			banner.mark_actor(unit.id)
			var invocation=event.get("staff_art","")
			var binding=invocation==CombatHeal.RESISTED or invocation in game.Conditions.BASE_ACCURACY
			var revived=event.get("revived",false)
			var recipient=b if who==actor else a
			var authored_rise=revived and whom is ImportedFighter and whom.poses.has("revive")
			var rise_time=whom.poses.revive.get("duration",.45) if authored_rise else .45
			var warding=invocation==CombatHeal.WARD
			var repair=event.get("gear_repair",{})
			var repairing=not repair.is_empty()
			var gesture=false
			if who is ImportedFighter:
				gesture=who.select_staff_clip(ImportedFighter.CharterStaff.RIVET) if repairing else who.select_staff_motion(binding,revived,warding)
			var treatment=int(event.healing)>0 and invocation.is_empty()
			var standing_treatment=treatment and not revived and who is ImportedFighter
			var detail=not mounted and (standing_treatment or (gesture and (treatment or binding or revived or warding or repairing)))
			var cast_phase="invoke"
			if detail:cast_phase="revival_gesture" if revived else "gesture"
			director.shot(who.position,whom.position,cast_phase,true,mounted,.28)
			await combat_wait(who.pose("cast_windup",.36))
			if skip_combat:break
			await combat_wait(who.pose("cast",.18))
			if skip_combat:break
			var recovery=CombatHeal.new();stage.add_child(recovery)
			var recovery_point=whom.socket_position("recovery" if revived else "impact")
			if repairing:
				recovery_point=CombatHeal.repair_contact(whom,recipient.weapon,recipient.get("item","")==repair.item.id)
			var crystal=fighters.EquipmentVisuals.staff_core(unit.get("item",""))
			var healing_motion=recovery.play(who.socket_position("projectile"),recovery_point,whom.global_position,event.healing,crystal,invocation)
			if warding:recovery.amount.text="+%d RES"%game.StaffArts.WARD_RESISTANCE
			if event.has("health_limit_after"):recovery.amount.text="%d MAX HP"%event.health_limit_after
			if repairing:
				recovery.amount.text="%d TO %d USES"%[repair.before,repair.after]
				recovery.amount.font_size=42
			if detail or authored_rise or repairing:
				recovery.arrived.connect(func():
					director.cut_to_staff_seal(who.position,whom.position,rise_time if revived else 0.0,authored_rise,game.Riding.mounted(recipient),recovery_point if repairing else Vector3.INF)
					if treatment or warding or repairing:
						var outward=signf(whom.position.x-who.position.x)
						recovery.place_number_beside(camera.global_basis.x*outward*.86)
					recovery.amount.layout_text(),CONNECT_ONE_SHOT)
			else:director.shot(who.position,whom.position,"blessing",true,mounted,CombatHeal.INVOCATION_TIME)
			if revived or resting_patient:recovery.follow_recipient(whom)
			while not recovery.has_arrived and not skip_combat:await get_tree().process_frame
			if skip_combat:recovery.queue_free();break
			play_sfx("guard" if invocation==CombatHeal.RESISTED else "heal")
			var staff_spent=event.has("broken")
			if staff_spent:banner.mark_spent(event.actor)
			if invocation=="Sleep":whom.set_sleeping(true)
			displayed_hp[event.target]=mini(recipient.max_hp,displayed_hp[event.target]+event.healing)
			banner.set_health(event.target,int(displayed_hp[event.target]),false,event.get("health_limit_after",0))
			if event.has("staff_art") and not warding:
				var subject=repair.item.name if repairing else recipient.name
				caption.show_line(event.staff_art+" · "+subject,"revival")
			var rise: Tween
			if revived:
				rise=whom.pose("revive",rise_time);caption.show_line("REVIVED · ACTION SPENT","revival")
			elif resting_patient:
				rise=whom.pose("receive_treatment",whom.poses.receive_treatment.duration)
			var follow_through: Tween
			if who is ImportedFighter and who.poses.has("cast_recover"):
				follow_through=who.pose("cast_recover",who.poses.cast_recover.get("duration",.54))
			var show_follow_through=detail and (treatment or staff_spent) and not revived
			if show_follow_through:
				if not await combat_pause(.34 if resting_patient else .23):
					if is_instance_valid(recovery):recovery.queue_free()
					break
				director.shot(who.position,whom.position,"treatment_recovery",true,false,.22)
			if staff_spent:fighters.EquipmentVisuals.dim_spent_staff(who)
			if not await combat_wait(healing_motion):
				if is_instance_valid(recovery):recovery.queue_free()
				break
			if show_follow_through and follow_through!=null and not await combat_wait(follow_through):break
			if rise!=null and not await combat_wait(rise):break
			if revived:whom.pose("idle",.18)
			if not await combat_wait(who.pose("idle",.18)):break
			continue
		var shot_mounted=mounted or (assisting and game.Riding.mounted(unit))
		var spell=combat_spell_visual(unit,event)
		var magic_edge=event.has("edge_spell")
		var camera_weapon=spell if magic_edge else unit.weapon
		var stand_fast=event.get("stand_fast",false)
		banner.mark_actor(unit.id)
		if event.has("cast_cost"):
			if not assisting:
				displayed_hp[event.actor]=event.cast_hp;banner.set_health(event.actor,event.cast_hp)
			var form=event.get("combat_art",unit.name if assisting else "Spell exertion")
			caption.show_line("%s  ·  −%d HP"%[form,event.cast_cost+event.get("art_cost",0)],"finish")
		elif event.has("combat_art"):
			if not opens_with_counter:
				displayed_hp[event.actor]-=event.art_cost;banner.set_health(event.actor,displayed_hp[event.actor])
			caption.show_line("%s  ·  −%d HP"%[event.combat_art,event.art_cost],"finish")
		elif event.has("encircle"):caption.show_line("ENCIRCLE","finish")
		elif event.get("first_draw",false):caption.show_line("FIRST DRAW · "+unit.name,"revival")
		elif event.get("quick_volley",false):caption.show_line("QUICK VOLLEY · "+unit.name,"finish")
		elif event.has("vengeance"):caption.show_line("VENGEANCE · "+unit.name,"finish")
		elif event.get("cavalry_charge",false):caption.show_line("CAVALRY CHARGE · "+unit.name,"finish")
		elif event.has("long_sight"):caption.show_line("LONG SIGHT","finish")
		elif magic_edge:caption.show_line("LAMPLIGHT EDGE","finish")
		var blocked=event.hit and event.damage<=0
		var guard_break=event.get("weapon_break",false)
		var far_guard=event.get("far_guard",false)
		var ward_protection=int(event.get("ward_protection",0))
		var physical_blow=not magic_edge and event.hit and event.damage>0 and event.remaining>0 and unit.weapon in ["sword","lance","axe","bow"]
		var ranged_brace=far_guard and event.remaining>0
		var survivable_blow=(physical_blow or ranged_brace) and not event.crit
		var shield_recoil=survivable_blow and whom is ImportedFighter and whom.poses.has("shield_hit") and whom.socket_node("guard")!=null
		var braced_recoil=survivable_blow and not event.has("guard_id") and whom is ImportedFighter and whom.poses.has("braced_hit")
		var critical_stagger=(physical_blow or ranged_brace) and event.crit and not event.has("guard_id") and whom is ImportedFighter and whom.poses.has("critical_hit_recover")
		var critical_guard=critical_stagger and whom.poses.critical_stagger.get("contact","")=="guard" and whom.socket_node("guard")!=null
		var shield_contact=shield_recoil or critical_guard or far_guard
		var contact_socket="guard" if blocked or shield_contact else "impact"
		var range_tiles=int(event.get("support_range",game.distance(a,b)))
		var is_ranged=magic_edge or attack_uses_projectile(unit.weapon,range_tiles)
		var throwing=is_ranged and unit.weapon in ["lance","axe"]
		var charge=event.get("cavalry_charge",false) and not is_ranged
		var charge_motion=charge and not event.crit and who is ImportedFighter and who.poses.has("charge_windup")
		var interception: Node3D
		var guard_entry=Vector3.ZERO
		if event.has("guard_id"):
			var guard_index=game.units.find_custom(func(member):return member.id==event.guard_id)
			if guard_index>=0:
				var guard: Dictionary=game.units[guard_index]
				shot_mounted=shot_mounted or game.Riding.mounted(guard)
				var front=signf(who.position.x-whom.position.x)
				guard_entry=whom.position+Vector3(-front*.76,0,1.68 if shot_mounted else 1.38)
				var landing=whom.position+Vector3(front*(1.30 if shot_mounted else 1.07),0,.52)
				interception=make_fighter(guard,guard_entry)
				add_arena_contact_shadow(interception,guard)
				interception.name="InterposeGuard" if event.has("interpose_cost") else "PartnerGuard"
				interception.rotation.y=whom.rotation.y
				interception.face_opponent(who)
				bind_combat_steps(interception,guard,contact_terrain,arena_context.environment)
				director.subjects.append(interception)
				director.guard_active=true
				var entry=create_tween().set_parallel(true)
				var clear=who.position
				var separation=who.approach_spacing(unit.get("item",""))+.06
				if not is_ranged and absf(clear.x-landing.x)<separation:
					clear.x=landing.x+front*separation
					CombatSupportMotion.step(entry,who,clear,.32,0.0,true)
				CombatSupportMotion.step(entry,interception,landing,.39,0.0,false)
				director.shot(clear,whom.position,"approach",is_ranged,shot_mounted,.31,unit.weapon)
				caption.show_line(event.guard_name+" covers "+(b.name if attacking_side else a.name),"revival")
				if not await combat_wait(entry):break
				if not await combat_wait(interception.pose("guard",.17)):break
		elif blocked or shield_contact or guard_break:whom.pose("guard",.18)
		var receiver=interception if is_instance_valid(interception) else whom
		var base=who.position
		var direction=signf(whom.position.x-base.x)
		var studied_duel=not director.guard_active and director.follows_studied_duel(is_ranged,shot_mounted)
		var mounted_lance=not director.guard_active and not director.support_active and not is_ranged and director.follows_lance_pair("approach",false,shot_mounted,camera_weapon)
		var passing_cut=studied_duel and who in director.studied_swords and not event.crit
		if not is_ranged:
			var distance_to_close=absf(receiver.position.x-who.position.x)-who.approach_spacing(unit.get("item",""))
			if absf(distance_to_close)>.08:
				var full_run=charge and distance_to_close>0.0
				var charged_advance=full_run and who is ImportedFighter and who.poses.has("charge_advance")
				who.pose("charge_advance" if charged_advance else "advance",.14 if full_run else .2)
				var travel_duration=Fighters.Actor.approach_duration(distance_to_close)
				var strike_spot=base+Vector3(direction*distance_to_close,0,0)
				var fitted_approach=false
				if not full_run and not shot_mounted and not director.guard_active and who is ImportedFighter and who.can_plant_approach(event.crit):
					fitted_approach=studied_duel or who.portrait_art.arden_motion or who.portrait_art.sable_motion
				var mounted_plant=who is CombatCamera.ImportedRider and who.can_plant_approach(event.crit) and not director.guard_active and not director.support_active and distance_to_close>.55
				var plant_distance=minf(.44,distance_to_close*.30) if (fitted_approach or mounted_plant) and distance_to_close>.55 else 0.0
				var plant_duration=who.approach_plant_duration() if plant_distance>0.0 else 0.0
				var approach_end=strike_spot-Vector3(direction*plant_distance,0,0)
				if full_run:
					travel_duration=clampf((distance_to_close-plant_distance)/5.4,.20,.88)
					director.shot(strike_spot,whom.position,"charge_approach",false,true,travel_duration+plant_duration,unit.weapon)
				elif studied_duel or (plant_distance>0.0 and not mounted_plant):
					if passing_cut:travel_duration*=.87
					if plant_distance>0.0:travel_duration*=1.0-plant_distance/distance_to_close
					var camera_duration=travel_duration+plant_duration
					director.shot(strike_spot,whom.position,"approach",false,false,camera_duration)
				elif mounted_lance:
					if mounted_plant:travel_duration=clampf((distance_to_close-plant_distance)/3.8,.16,.65)
					director.shot(strike_spot,whom.position,"approach",false,true,travel_duration+plant_duration,camera_weapon)
				elif director.guard_active:
					director.shot(strike_spot,whom.position,"approach",false,shot_mounted,travel_duration)
				var approach=create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE)
				approach.tween_property(who,"position:x",approach_end.x,travel_duration)
				if who.has_method("update_locomotion"):
					approach.tween_method(func(_progress):who.update_locomotion(),0.0,1.0,travel_duration)
				while approach.is_running():
					if skip_combat:approach.kill();break
					await get_tree().process_frame
				if skip_combat:break
				if who.has_method("update_locomotion"):who.update_locomotion()
				if plant_distance>0.0:
					var planting=who.plant_approach(strike_spot,event.crit)
					if planting==null:
						planting=create_tween().set_parallel(true)
						planting.tween_property(who,"position:x",strike_spot.x,plant_duration)
						planting.tween_method(func(_progress):who.update_locomotion(),0.0,1.0,plant_duration)
					if not await combat_wait(planting):break
		if stand_fast:
			caption.show_line("STAND FAST · "+unit.name,"revival")
			if not is_ranged and not shot_mounted:
				director.shot(whom.position,who.position,"shield_recoil",false,false,.23,"lance")
			if not await combat_wait(who.pose("guard",.24)):break
			if not await combat_pause(.13):break
		if not magic_edge and who.has_method("aim_at"):who.aim_at(receiver.socket_position(contact_socket))
		if recurve_repeat:director.shot(who.position,whom.position,"wide",true,shot_mounted,.23,camera_weapon)
		if who is ImportedFighter and who.poses.has("nock") and who.equipment.can_nock():
			var reload_time=float(who.poses.nock.duration)
			if not recurve_repeat:director.shot(who.position,whom.position,"bow_nock",true,shot_mounted,.23,camera_weapon)
			if not await combat_wait(who.pose("nock",reload_time)):break
		var tem_bow=unit.weapon=="bow" and director.company_fighter_at(who.position,"recruit_tem","bow")!=null
		var pinning_draw=tem_bow and who is ImportedFighter and who.poses.has("pin_windup") and event.get("combat_art","")==game.CombatArts.PINNING_SHOT.name
		var pinning_detail=pinning_draw and not director.guard_active and not director.support_active and not director.crossing_active
		var close_critical_draw=event.crit and tem_bow and not pinning_draw
		var sighted_draw=event.has("long_sight") and tem_bow and not event.crit and not director.guard_active and not director.support_active
		var descending_cut=event.crit and not is_ranged and not shot_mounted and unit.weapon=="sword" and director.arden_critical_at(who.position)
		var estoc_thrust=not is_ranged and not shot_mounted and unit.weapon=="sword" and director.arden_thrust_at(who.position)
		var shield_drive=event.crit and not is_ranged and unit.weapon=="lance" and director.sable_critical_at(who.position)
		var couched_lance=event.crit and not is_ranged and unit.weapon=="lance" and director.jory_critical_at(who.position)
		var overhand_drive=throwing and event.crit and who is ImportedFighter and who.poses.has("critical_throw_recover")
		var edge_pose=magic_edge and who is ImportedFighter and who.poses.has("edge_release")
		var critical_edge=edge_pose and event.crit and who.poses.has("critical_edge_release")
		var edge_close_up=critical_edge and not shot_mounted and not director.guard_active and not director.support_active
		var lance_guard=not event.crit and not is_ranged and not shot_mounted and who is ImportedFighter and who.poses.windup.get("camera","")=="lance_guard"
		var slip_guard=not event.crit and who is ImportedFighter and who.poses.has("slip_windup") and event.get("combat_art","")==game.CombatArts.FORMS.sword.name
		var windup_shot="lance_guard" if lance_guard else "bow_long_sight" if sighted_draw else "charge_windup" if charge and not event.crit else "windup"
		if slip_guard and not shot_mounted:windup_shot="slip_guard"
		if pinning_detail:windup_shot="bow_pinning"
		var preparation="charge_windup" if charge_motion else "edge_windup" if edge_pose else "throw_windup" if throwing else "windup"
		if event.crit:preparation="critical_"+preparation
		var windup_variant="pin_windup" if pinning_draw else "slip_windup" if slip_guard else ""
		var windup_duration=.4 if event.crit else .34 if passing_cut else .28
		if who is ImportedFighter:
			var timing=who.poses.get(preparation if windup_variant.is_empty() else windup_variant,{})
			windup_duration=float(timing.get("duration",windup_duration))
		var windup_pose=who.poses.get("windup",{}) if who is ImportedFighter else {}
		var enemy_preparation=not event.crit and windup_pose.get("camera","")=="ranged_preparation" and (attacking_side or windup_pose.get("camera_on_counter",false))
		var close_preparation=unit.weapon in ["bow","magic"] and (unit.team=="player" or enemy_preparation) and who is ImportedFighter and who.model.has_meta("company_art") and who in director.subjects and not (pinning_draw or sighted_draw or close_critical_draw) and not director.guard_active and not director.support_active and not director.crossing_active
		var open_longbow_lane=close_preparation and not event.crit and unit.weapon=="bow" and range_tiles>=3
		if not recurve_repeat:
			if close_preparation:director.cut_to_ranged_preparation(who,whom.position,shot_mounted,windup_duration)
			else:director.shot(who.position,whom.position,windup_shot,is_ranged,shot_mounted,.25 if charge else .28,camera_weapon,close_critical_draw or descending_cut or shield_drive or couched_lance or overhand_drive or edge_close_up)
		var gathering: Node3D
		if unit.weapon=="magic" or magic_edge:
			gathering=preload("res://scripts/combat_charge.gd").new();stage.add_child(gathering)
			gathering.begin(who,spell,windup_duration,"trail_tip" if magic_edge else "projectile")
		var bow_strain: Tween
		if pinning_draw or ((open_longbow_lane or tem_bow) and game.item_for(unit).id=="longbow"):
			bow_strain=create_tween()
			bow_strain.tween_interval(windup_duration*.46)
			bow_strain.tween_callback(play_sfx.bind("draw_watchtower"))
		var windup_motion=who.pose(preparation,windup_duration,windup_variant) if not windup_variant.is_empty() else who.pose(preparation,windup_duration)
		await combat_wait(windup_motion)
		if bow_strain and bow_strain.is_running():bow_strain.kill()
		if skip_combat:
			if is_instance_valid(gathering):gathering.queue_free()
			break
		if event.has("backfire_target"):
			var recoil_shot="mounted_recoil" if game.Riding.mounted(unit) else "sword_recoil"
			director.shot(whom.position,who.position,recoil_shot,false,game.Riding.mounted(unit),.16)
			play_sfx("guard")
			var edge=who.weapon_trail_points()
			var spark=edge[1] if edge.size()>1 else null
			who.pose("hit",.12)
			show_impact(who.socket_position("impact"),event,"",who.global_position,spark)
			displayed_hp[event.actor]=event.remaining
			banner.set_health(event.actor,int(event.remaining))
			if event.has("broken"):banner.mark_spent(event.actor)
			caption.show_line("BACKFIRE · LAST WARD" if event.get("last_ward",false) else "BACKFIRE","finish")
			if not await combat_pause(.30):break
			if event.remaining<=0:
				finished_exchange=true
				if not await combat_wait(who.pose("down",.30)):break
				var rescuable=game.DeathDoor.downed(unit)
				if rescuable:caption.show_line(unit.name+" · NEEDS RESCUE","rescue")
				elif show_casualties and can_show_map_defeat(unit,prior_sight):map_defeat=unit
				await combat_pause(.37)
				break
			caption.hide()
			if not await combat_wait(who.pose("idle",.19)):break
			continue
		if (sighted_draw or (tem_bow and open_longbow_lane)) and not await combat_pause(.16 if sighted_draw else .11):break
		if event.crit:
			await critical_cutin(unit,direction<0)
			if skip_combat:
				if is_instance_valid(gathering):gathering.queue_free()
				break
			if close_critical_draw or edge_close_up:director.cut_to_projectile_lane(who.position,whom.position,shot_mounted,camera_weapon)
		if not is_ranged:play_sfx(combat_release_sound(unit),who.socket_position("trail_tip"))
		var contact_point=receiver.socket_position(contact_socket)
		var strike_target=contact_point
		if not event.hit and not is_ranged and has_authored_dodge(whom):
			var miss_offset: Vector3=whom.poses.evade.get("miss_offset",Vector3.ZERO)
			strike_target+=whom.model.global_basis*miss_offset
		if not magic_edge and who.has_method("aim_at"):who.aim_at(strike_target)
		if not event.hit and not is_ranged:dodge=combat_dodge(whom,false)
		var blade_trail: Node3D
		if not is_ranged or critical_edge:
			blade_trail=CombatTrail.new();stage.add_child(blade_trail)
			if not blade_trail.follow(who,unit.weapon,event.crit):blade_trail.queue_free();blade_trail=null
			elif critical_edge:blade_trail.material.albedo_color=CombatSpell.palette(spell).accent
		var strike_duration=.16 if passing_cut or descending_cut or shield_drive or couched_lance else .12
		if open_longbow_lane:strike_duration=.19
		if estoc_thrust:strike_duration=who.poses["critical_strike" if event.crit else "strike"].duration
		var release_pose="charge_strike" if charge_motion else "critical_edge_release" if critical_edge else "edge_release" if edge_pose else "critical_throw" if overhand_drive else "throw" if throwing else "strike"
		var release_variant="pin_strike" if pinning_draw else "slip_strike" if slip_guard else ""
		if edge_pose or charge_motion:strike_duration=who.poses[release_pose].duration
		if overhand_drive:strike_duration=who.poses.critical_throw.duration
		if not release_variant.is_empty():strike_duration=who.poses[release_variant].duration
		var close_dodge=not event.hit and has_authored_dodge(whom) and whom.kind in ["sword","staff","lance"]
		var defender_detail=not is_ranged and not shot_mounted and (shield_recoil or close_dodge)
		if defender_detail:
			var defender_shot=whom.poses.evade.get("camera","defender_detail") if close_dodge else "defender_detail"
			director.shot(who.position,whom.position,defender_shot,false,false,strike_duration,unit.weapon)
		elif charge and not event.crit:director.shot(who.position,whom.position,"charge_impact",false,true,strike_duration,unit.weapon)
		elif passing_cut or descending_cut or estoc_thrust or slip_guard:director.shot(who.position,whom.position,"release",false,shot_mounted,strike_duration)
		elif shield_drive or couched_lance:director.shot(who.position,whom.position,"release",false,shot_mounted,strike_duration,unit.weapon)
		elif mounted_lance:director.shot(who.position,whom.position,"release",false,true,strike_duration,camera_weapon)
		elif open_longbow_lane:
			director.shot(who.position,whom.position,"release" if tem_bow else "wide",true,shot_mounted,strike_duration,camera_weapon)
		var release_motion=who.pose(release_pose,strike_duration,release_variant) if not release_variant.is_empty() else who.pose(release_pose,strike_duration)
		if not await combat_wait(release_motion):
			if is_instance_valid(blade_trail):blade_trail.queue_free()
			if is_instance_valid(gathering):gathering.queue_free()
			break
		if is_instance_valid(blade_trail):blade_trail.sample();blade_trail.finish()
		elif not is_ranged:
			var trail=CombatTrail.new();stage.add_child(trail)
			trail.start(contact_point+Vector3(-direction*.28,0,.18),unit.weapon,direction,event.crit)
		if is_ranged:
			var release=who.socket_position("trail_tip" if magic_edge else "projectile")
			var source=who.projectile_source() if who.has_method("projectile_source") else null
			if not recurve_repeat and (sighted_draw or pinning_detail or (close_preparation and not open_longbow_lane)):
				director.cut_to_projectile_lane(who.position,whom.position,shot_mounted,camera_weapon)
			if who.has_method("release_projectile"):who.release_projectile()
			if is_instance_valid(gathering):gathering.release()
			play_sfx("release_gale" if magic_edge else combat_release_sound(unit),release)
			var flight_time=.38 if magic_edge else CombatCamera.archery_flight_time(range_tiles,BOW_FLIGHT_TIME) if unit.weapon=="bow" else AXE_FLIGHT_TIME if unit.weapon=="axe" else PROJECTILE_FLIGHT_TIME
			var longbow_flight=unit.weapon=="bow" and range_tiles>=3 and not director.guard_active and not director.support_active and not director.crossing_active
			var flight_shot="wide" if recurve_repeat or strike_index==recurve_start else "bow_flight" if longbow_flight else "release"
			if director.company_models or unit.weapon=="bow" or magic_edge:director.shot(who.position,whom.position,flight_shot,true,shot_mounted,flight_time,camera_weapon)
			if not event.hit:dodge=combat_dodge(whom,true,flight_time)
			var shield_arrow=event.hit and unit.weapon=="bow" and contact_socket=="guard" and (
				receiver.socket_node("guard")!=null if receiver is ImportedFighter else receiver.bones.has("Shield"))
			if not await projectile(release,contact_point,"magic" if magic_edge else unit.weapon,spell,fighters.equipment_profile(unit),not event.hit,source,flight_time,shield_arrow):break
		if strike_index!=recurve_start:
			if critical_stagger:
				director.shot(who.position,whom.position,whom.poses.critical_stagger.get("camera","warden_recoil"),is_ranged,shot_mounted,.23,unit.weapon)
			elif unit.weapon=="bow" and event.hit and not blocked and not director.guard_active and not director.support_active:
				director.shot(who.position,whom.position,"bow_impact",true,shot_mounted,.19,"bow")
			elif not defender_detail and (not charge or event.crit):director.shot(who.position,whom.position,"lance_contact" if lance_guard else "impact",is_ranged,shot_mounted,.16,camera_weapon)
		if event.hit:
			if shield_contact:
				play_sfx("guard",contact_point)
				if critical_guard:play_sfx("critical",contact_point)
			else:play_combat_contact(unit,event,contact_point)
			if shield_recoil:whom.pose("shield_hit",whom.poses.shield_hit.duration)
			elif braced_recoil:whom.pose("braced_hit",whom.poses.braced_hit.duration)
			elif critical_stagger:whom.pose("critical_stagger",whom.poses.critical_stagger.duration)
			elif not blocked:whom.pose("critical_hit" if event.crit else "hit",.12)
		displayed_hp[event.target]=maxi(0,displayed_hp[event.target]-event.damage)
		banner.set_health(event.target,int(displayed_hp[event.target]))
		if event.has("sol") and not assisting:
			displayed_hp[event.actor]=event.attacker_hp;banner.set_health(event.actor,event.attacker_hp)
		show_impact(contact_point,event,spell,receiver.global_position)
		if event.has("broken"):
			banner.mark_spent(event.actor)
			if event.hit and not is_ranged and unit.weapon in ["sword","axe","lance"]:
				CombatImpact.shed_edge_chips(stage,who.weapon_trail_points())
		if event.has("drain"):
			var recovery_point=who.socket_position("impact")
			play_sfx("return_mothlight")
			if not await projectile(contact_point,recovery_point,"magic",CombatSpell.MOTHLIGHT,{},false,null,.34):break
			if not assisting:
				displayed_hp[event.actor]=event.attacker_hp;banner.set_health(event.actor,event.attacker_hp)
			caption.show_line("MOTHLIGHT · +%d HP"%int(event.drain),"revival")
		if event.has("reserve_health"):
			var refill=event.reserve_health
			caption.show_line("%s · +%d HP"%[commander_reserve_label(),refill],"revival")
			if folio_cut:
				play_sfx("folio-fold")
				if not await combat_wait(refold_commander(stage,receiver.global_position+Vector3.UP*.62,1.22,.48)):break
			else:
				play_sfx("heal")
				if not await combat_pause(.26):break
			displayed_hp[event.target]=refill;banner.set_health(event.target,refill)
		if event.has("interpose_cost"):caption.show_line("%s · Interpose −%d HP"%[event.guard_name,int(event.interpose_cost)],"revival")
		if event.get("last_ward",false):caption.show_line("LAST WARD · "+(b.name if attacking_side else a.name),"revival")
		elif guard_break:caption.show_line("GUARD BROKEN · "+(b.name if attacking_side else a.name),"finish")
		elif ward_protection>0:caption.show_line("WARD · %d DAMAGE PREVENTED"%ward_protection,"revival")
		elif far_guard:caption.show_line("FAR GUARD · "+(b.name if attacking_side else a.name),"revival")
		elif event.get("venom",false):caption.show_line("VENOM · "+(b.name if attacking_side else a.name),"finish")
		elif event.get("found_seam",false):caption.show_line("FIND THE SEAM · "+unit.name,"finish")
		if guard_break:banner.mark_break(event.target)
		if event.hit and (event.damage>0 or director.guard_active):director.impact(event.crit,receiver.position.x-who.position.x)
		var hold=CombatHitStop.duration_for(event)
		if hold>0:
			# Let the recoil register before holding the contact silhouette.
			if not await combat_pause(.035):break
			var hit_stop=CombatHitStop.new();stage.add_child(hit_stop)
			if not await combat_wait(hit_stop.play([who,receiver],hold)):
				hit_stop.restore();hit_stop.queue_free();break
		var settle=.095 if passing_cut else .22 if not event.crit else .34
		if ward_protection>0:settle=maxf(settle,.40)
		await combat_pause(settle-(.035 if hold>0 else 0.0))
		if skip_combat:break
		if event.get("last_ward",false) or guard_break or far_guard or ward_protection>0 or event.get("venom",false) or event.has("combat_art") or event.has("cast_cost") or event.has("encircle") or event.get("first_draw",false) or event.get("quick_volley",false) or stand_fast or event.has("vengeance") or event.get("found_seam",false) or event.get("cavalry_charge",false) or event.has("long_sight") or magic_edge:caption.hide()
		var recover_duration=.29 if passing_cut else .16
		if who is ImportedFighter:
			var recovery="throw_recover" if throwing else "recover"
			recover_duration=float(who.poses.get(recovery,{}).get("duration",recover_duration))
			if event.crit and not throwing:
				recover_duration=float(who.poses.get("critical_recover",{}).get("duration",recover_duration))
		var recovery_pose="charge_recover" if charge_motion else "critical_edge_recover" if critical_edge else "edge_recover" if edge_pose else "critical_throw_recover" if overhand_drive else "recover"
		if edge_pose or charge_motion:recover_duration=who.poses[recovery_pose].duration
		if overhand_drive:recover_duration=who.poses.critical_throw_recover.duration
		if pinning_draw:recover_duration=who.poses.pin_recover.duration
		var recover=who.pose(recovery_pose,recover_duration,"pin_recover") if pinning_draw else who.pose(recovery_pose,recover_duration)
		if is_instance_valid(interception):
			caption.hide()
			var withdraw=create_tween().set_parallel(true)
			CombatSupportMotion.step(withdraw,interception,guard_entry,.35,0.0,true)
			if not await combat_wait(withdraw):break
			director.subjects.erase(interception)
			director.guard_active=false
			interception.queue_free()
		if event.remaining<=0:
			await combat_wait(whom.pose("down",.3))
			if skip_combat:break
			var finish_camera=who.poses.get("victory_flourish",{}).get("camera","") if who is ImportedFighter else ""
			if (descending_cut or shield_drive or couched_lance or critical_edge or not finish_camera.is_empty()) and not await combat_wait(recover):break
			finished_exchange=true
			var fallen=b if attacking_side else a
			var rescuable=game.DeathDoor.downed(fallen)
			var escapes_as_ink=folio_cut and Commanders.profile(fallen).get("id","")=="the_binder"
			var departure
			if not rescuable:
				if not escapes_as_ink and show_casualties and can_show_map_defeat(fallen,prior_sight):map_defeat=fallen
				departure=CombatDefeat.new();stage.add_child(departure)
				departure.begin(whom,escapes_as_ink,not map_defeat.is_empty())
			var finish=preload("res://scripts/combat_finish.gd").new();stage.add_child(finish)
			var line=finish.quote_for(unit,fighters.profiles)
			var finish_line=fallen.name+" · NEEDS RESCUE" if rescuable else unit.name+(" — "+line if not line.is_empty() else "")
			caption.show_line(finish_line,"rescue" if rescuable else "finish")
			var settle_camera=Callable()
			if folio_cut and fallen.get("boss",false) and game.result()=="victory":
				if scenery.Storybook.set_clasp_open(stage,true,.48)!=null:play_sfx("folio-clasp")
			if escapes_as_ink:
				director.shot(whom.position,who.position,"finish",false,false,.24)
			else:
				var show_pair=rescuable or not map_defeat.is_empty()
				if not rescuable and not finish_camera.is_empty():
					director.shot(who.position,whom.position,finish_camera,false,shot_mounted,.20,unit.weapon)
					if show_pair:settle_camera=director.shot.bind(who.position,whom.position,"wide",is_ranged,shot_mounted,.32,unit.weapon)
				else:
					director.shot(who.position,whom.position,"wide" if show_pair else "finish",is_ranged,shot_mounted if show_pair else game.Riding.mounted(unit),.28,unit.weapon)
			await finish.play(who,func():return skip_combat,.95 if not line.is_empty() else .60,settle_camera)
			if departure!=null and map_defeat.is_empty():departure.finish();departure.queue_free()
			finish.queue_free()
			break
		else:
			if shield_recoil:
				if not await combat_wait(whom.pose("shield_recover",whom.poses.shield_recover.duration)):break
			elif critical_stagger:
				if not await combat_wait(whom.pose("critical_hit_recover",whom.poses.critical_hit_recover.duration)):break
				director.shot(who.position,whom.position,"wide",is_ranged,shot_mounted,.25,unit.weapon)
			elif braced_recoil:
				if not await combat_wait(whom.pose("hit_recover",whom.poses.hit_recover.duration)):break
			elif not event.hit and has_authored_dodge(whom):
				var stand_time=float(whom.poses.evade_recover.duration)
				if not await combat_wait(whom.pose("evade_recover",stand_time)):break
			await combat_wait(whom.pose("idle",.16))
		if skip_combat:break
		if recover_duration>.16 and not await combat_wait(recover):break
		await combat_wait(who.pose("idle",.12))
		if assisting:
			if skip_combat:break
			var clear=who.position+Vector3(-opening_direction*1.24,0,1.18)
			director.shot(lead_spot,whom.position,"wide",is_ranged,shot_mounted,.36,unit.weapon)
			if not await combat_wait(CombatSupportMotion.exchange(stage,actor,who,lead_spot,clear,false)):break
			actor.pose("idle",.12);who.pose("idle",.12)
			director.subjects.erase(who)
			director.support_active=false;caption.hide()
	if not lunge_origins.is_empty() and not skip_combat:
		banner.dismiss(.16)
		caption.show_line("LUNGE","finish")
		director.crossing_active=true
		var lane_view=director.shot(actor.position,defender.position,"lunge",false,mounted,.20)
		if await combat_wait(lane_view):
			var crossing=CombatSupportMotion.lunge(stage,actor,defender,mounted)
			if await combat_wait(crossing):
				for id in lunge_origins:
					var visual=unit_nodes.get(id)
					if is_instance_valid(visual):
						var former: Vector2i=lunge_origins[id]
						var landing: Vector2i=lunge_origins[b.id if id==a.id else a.id]
						visual.face_toward(former,landing)
						map_facings[id]=visual.player.facing
				await combat_pause(.18)
	elif not driven_back.is_empty() and not skip_combat:
		banner.dismiss(.16)
		caption.show_line("DRIVE BACK","finish")
		director.crossing_active=true
		var landing=defender.position+Vector3(opening_direction*.96,0,0)
		director.shot(actor.position,landing,"drive_back",false,mounted,.44)
		actor.pose("guard",.20)
		var displacement=stage.create_tween().set_parallel(true)
		CombatSupportMotion.step(displacement,defender,landing,.40,.07,true)
		if await combat_wait(displacement):
			play_sfx("guard")
			if await combat_wait(defender.pose("guard",.18)):await combat_pause(.15)
	elif not finished_exchange:
		director.shot(actor.position,defender.position,"wide",ranged,mounted,.2)
		if not skip_combat:
			var exposed_name=events[-1].get("exposed_name","")
			var disarmed_name=events[-1].get("disarmed_name","")
			var pinned_name=events[-1].get("pinned_name","")
			if not exposed_name.is_empty() or not disarmed_name.is_empty() or not pinned_name.is_empty():
				var outcome="%s · Pinned"%pinned_name if not pinned_name.is_empty() else "%s · Disarmed"%disarmed_name if not disarmed_name.is_empty() else "%s · DEF −%d"%[exposed_name,game.Conditions.EXPOSURE_DEFENSE]
				caption.show_line(outcome,"finish")
				await combat_pause(.65)
			elif events[-1].has("overextended_name"):
				caption.show_line(events[-1].overextended_name+" · Overextended","finish")
				await combat_pause(.65)
			else:await combat_pause(.18)

	if dodge and dodge.is_valid():dodge.kill()
	banner.dismiss(.12);caption.hide()
	var held_return=false
	if not skip_combat and not folio_cut and origins.is_empty() and DisplayServer.get_name()!="headless":
		veil.show()
		if map_defeat.is_empty():
			veil.focal_source=func():return camera.unproject_position((actor.global_position+defender.global_position)*.5+Vector3.UP)
		else:
			var fallen_actor=actor if map_defeat.id==a.id else defender
			veil.focal_source=func():return camera.unproject_position(fallen_actor.socket_position("impact"))
		veil.subject_bounds_source=Callable()
		await veil.keep_scene_frame(camera,true)
		held_return=not skip_combat and veil.can_match_map_frame()
		if not held_return:veil.discard_map_frame()
	await suspend_combat_arena(veil,arena_context,old_lighting,[actor,defender],held_return)
	banner.queue_free();caption.queue_free()
	var map_origins=origins if lunge_origins.is_empty() and driven_back.is_empty() else {}
	await return_to_tactical_map(veil,playback,close_map_view,tactical_view,tactical_controls,focus,home_viewport,focal_units,map_origins,prior_sight if not map_origins.is_empty() else null,map_defeat)
	if not lunge_origins.is_empty() and not skip_combat:show_notice("Lunge · Fighters exchanged squares.")
	if not driven_back.is_empty() and not skip_combat:show_notice("Drive Back · %s gives ground."%b.name)
	if not retreat.is_empty():await present_enemy_retreat(retreat,prior_sight)
	if show_casualties:await present_casualties(events)
	announce_broken_gear(events)

func suspend_combat_arena(veil,arena_context: Dictionary,old_lighting: Dictionary,keepers: Array,held_return=false):
	veil.show()
	if not held_return:await veil.conceal(.12,false).finished
	scenery.transfer_environment_motion(stage,world,arena_context.environment)
	FieldStandard.return_cutaway(stage,world)
	stage.visible=false
	# Release transient effects before suspending their clocks, including trails
	# interrupted by Skip. The next encounter rebuilds its scenery regardless.
	for child in stage.get_children():
		if child not in keepers:stage.remove_child(child);child.queue_free()
	stage.process_mode=Node.PROCESS_MODE_DISABLED
	restore_lighting(old_lighting)
	veil.set_horizon(old_lighting.horizon)

func present_solo_invocation(caster: Dictionary,arena_context: Dictionary,veil,art: String,prepared: Dictionary):
	var actor=place_combat_fighter(caster,Vector3(35,0,0),prepared)
	release_prepared_fighters(prepared)
	actor.rotation.y=PI-.14
	var director=CombatCamera.new();stage.add_child(director);director.configure(camera,[actor],true)
	if director.company_models:
		scenery.light_combatants(stage,arena_context.environment,[actor],arena_context.field_setting,arena_context.get("greywood_horizon",false))
	var briar=art==game.StaffArts.BRIAR_ART
	if briar:director.cut_to_briar_staff(actor.position)
	elif art==game.StaffArts.LATCH_ART:director.cut_to_latch_staff(actor.position)
	else:director.cut_to_group_staff(actor.position)
	await get_tree().process_frame
	await get_tree().process_frame
	if is_instance_valid(veil.map_snapshot):await veil.close_map_frame()
	if not skip_combat:
		music_mix(true)
		if arena_context.field_setting==scenery.Storybook.SETTING:scenery.Storybook.unfold_woodland(stage)
	await veil.reveal(CombatTransition.ARENA_REVEAL_SECONDS,func():return camera.unproject_position(actor.global_position+Vector3.UP)).finished
	veil.hide()
	if skip_combat:return
	var clip: String=ImportedFighter.CharterStaff.EQUIPPED_CASTS.get(caster.item,ImportedFighter.CharterStaff.GATHER)
	var authored=actor is ImportedFighter and actor.select_staff_clip(clip)
	if not await combat_wait(actor.pose("cast_windup",.36)):return
	if not await combat_wait(actor.pose("cast",.20)):return
	var flash=CombatHeal.new();stage.add_child(flash)
	var hue=fighters.EquipmentVisuals.staff_core(caster.item)
	var flare=flash.play_ground_mark(actor.to_global(Vector3(-.32,0,-.47)),hue,art) if briar else flash.play_staff_flash(actor.socket_position("projectile"),hue)
	if briar:flash.name="BriarGroundFlash";play_sfx("heal")
	elif art==game.StaffArts.LANTERN_ART:flash.name="KindleLightFlash";play_sfx("magic")
	elif game.StaffArts.relocates(art):flash.name="TransferStaffFlash";play_sfx("magic")
	elif art==game.StaffArts.LATCH_ART:flash.name="LatchStaffFlash";play_sfx("magic")
	elif art==game.StaffArts.MIRROR_ART:flash.name="MirrorStaffFlash";play_sfx("magic")
	if not await combat_wait(flare):return
	if authored:await combat_wait(actor.pose("cast_recover",.38))
	else:await combat_wait(actor.pose("idle",.20))

func bind_combat_steps(combatant,unit: Dictionary,terrain: String,setting: String):
	if unit.get("airborne",false) or not combatant.has_signal("travel_contact"):return
	var mounted=game.Riding.mounted(unit)
	var snow=snow_contact(unit,game.pos(unit))
	var deck: Rect2=stage.get_meta("greywood_deck",Rect2())
	var soft_ground: Callable=stage.get_meta("arena_soft_ground",Callable())
	var ink_road: Dictionary=stage.get_meta("arena_ink_road",{})
	combatant.travel_contact.connect(func(index):
		if not stage.visible or skip_combat:return
		var detailed_contact=combatant.has_method("ground_contact_position")
		var point: Vector3=combatant.ground_contact_position() if detailed_contact else combatant.global_position
		if not ink_road.is_empty():
			var contact=stage.to_local(point)
			if ink_road.area.has_point(Vector2(contact.x,contact.z)):
				travel_audio.step(".","Rider" if mounted else "",index,scenery.Storybook.SETTING)
				if detailed_contact:
					contact.y=ink_road.height
					scenery.Storybook.ink_footfall(stage,stage.to_global(contact),combatant.travel_direction,ink_road.pigment,1.16 if mounted else .92)
				return
		var ground=terrain if ink_road.is_empty() else "."
		if deck.has_area():
			var contact=stage.to_local(point)
			ground="=" if deck.has_point(Vector2(contact.x,contact.z)) else "p"
		elif soft_ground.is_valid():
			ground="." if soft_ground.call(point) else "p"
		travel_audio.step(ground,"Rider" if mounted else "",index,setting,snow)
		if detailed_contact:
			var surface=travel_audio.surface_for(ground,setting,snow)
			preload("res://scripts/combat_dust.gd").spawn(stage,point,combatant.travel_direction,mounted,surface,index)
			if surface=="snow":SnowContactPrint.new().stamp(stage,point,combatant.travel_direction,mounted,index))

func announce_broken_gear(events: Array):
	var names=PackedStringArray()
	for event in events:
		if event.has("broken"):names.append(event.broken)
	if not names.is_empty():show_notice("Equipment spent · "+", ".join(names)+". Basic spares are ready next friendly phase.")

func can_show_map_defeat(unit: Dictionary,prior_sight) -> bool:
	if unit.hp>0 or not unit.get("carried_by","").is_empty() or game.DeathDoor.downed(unit):return false
	var visual=unit_nodes.get(unit.id)
	if not is_instance_valid(visual) or not visual.visible:return false
	if unit.team=="player" or not game.Fog.active(game):return true
	var tile=game.pos(unit)
	return prior_sight.has(tile) if prior_sight!=null else game.Fog.known(game,tile)

func build_map_defeat(unit: Dictionary,view_basis: Basis,center: Vector3) -> Node3D:
	var figure=MapUnit.new();figure.name="CombatReturnDefeat"
	figure.position=map_position(game.pos(unit))
	pieces.add_child(figure)
	var setting=game.info().get("field_setting","")
	figure.configure(map_catalog,unit,map_facings.get(unit.id,"south"),"",0,game.info().get("presentation","")=="valley_table",false,setting=="night_beacon")
	var side=-1.0 if (figure.position-center).dot(view_basis.x)<0.0 else 1.0
	figure.settle_defeat(view_basis,side)
	return figure

func return_to_tactical_map(veil,playback,close_map_view: Dictionary,tactical_view: Dictionary,tactical_controls: Dictionary,focus: Vector3,home_viewport: Vector2,focal_units: Array,origins: Dictionary={},prior_sight=null,map_defeat: Dictionary={},previous_map_hp: Dictionary={},field_art=""):
	music_mix(false)
	field_audio.select(tactical_field_ambience())
	var show_relocation=not origins.is_empty() and not skip_combat
	var returned_sight=prior_sight if not skip_combat else null
	refresh_pieces(returned_sight,"" if skip_combat else field_art)
	if not skip_combat and not previous_map_hp.is_empty():
		for unit in game.units:
			if not previous_map_hp.has(unit.id):continue
			var figure=unit_nodes.get(unit.id)
			if is_instance_valid(figure):
				figure.recover_health(float(previous_map_hp[unit.id])/maxi(1,int(unit.max_hp)),false)
	if show_relocation:
		for id in origins:
			var figure=unit_nodes.get(id)
			if is_instance_valid(figure):
				figure.position=map_position(origins[id]);figure.show()
	var bystanders=prepare_tactical_cut(focal_units,1.0)
	if game.Fog.active(game):
		game.Fog.draw(markers,game,map_height,world,returned_sight)
		markers.show()
	world.show();pieces.show()
	var return_viewport=get_viewport().get_visible_rect().size
	if home_viewport!=Vector2.ZERO and return_viewport!=home_viewport:
		camera.fov=tactical_view.fov
		map_camera()
		tactical_view=map_navigation.capture_view()
	var fallen_figure=build_map_defeat(map_defeat,close_map_view.transform.basis,focus) if not skip_combat and not map_defeat.is_empty() else null
	var hold=.21 if fallen_figure!=null else 0.0
	if fallen_figure!=null:
		focus=fallen_figure.position+Vector3.UP*.22
		fallen_figure.fade_defeat(CombatDefeat.MAP_VISIBILITY,.15,.26)
	var pull_time=.25
	var pull=map_navigation.return_from_combat(close_map_view,tactical_view,pull_time,hold)
	pull.parallel().tween_method(dim_bystanders.bind(bystanders),1.0,0.0,pull_time).set_delay(hold)
	var chart_ink=ValleyBattle.grid_material(world)
	if chart_ink!=null:
		pull.parallel().tween_method(func(value):chart_ink.set_shader_parameter("combat_strength",value),1.0,0.0,pull_time).set_delay(hold)
	var return_focus=func():return camera.unproject_position(focus)
	var reveal_time=hold if fallen_figure!=null else pull_time
	if veil.can_match_map_frame():veil.reveal_through_frame(return_focus,reveal_time)
	else:veil.reveal(reveal_time,return_focus)
	if fallen_figure==null:
		await pull.finished
		if veil.motion.is_running():await veil.motion.finished
	else:
		if not await combat_wait(pull):
			veil.motion.kill()
			veil.discard_map_frame()
			map_navigation.apply_return(1.0,close_map_view,tactical_view)
			dim_bystanders(0.0,bystanders)
			if chart_ink!=null:chart_ink.set_shader_parameter("combat_strength",0.0)
		pieces.remove_child(fallen_figure);fallen_figure.queue_free()
	if home_viewport!=Vector2.ZERO and get_viewport().get_visible_rect().size!=return_viewport:
		map_camera()
	ui.remove_child(veil);veil.queue_free()
	playback.stop();ui.remove_child(playback);playback.queue_free()
	for visual in unit_nodes.values():visual.set_tactical_details_visible(true)
	markers.show()
	for control in tactical_controls:
		if is_instance_valid(control):control.visible=tactical_controls[control]

func exchange_origins(events: Array) -> Dictionary:
	if events.is_empty():return {}
	var retreat=events[0].get("mounted_retreat",{})
	if not retreat.is_empty():return {retreat.id:retreat.path[0]}
	var driven=events[0].get("driven_back",{})
	if not driven.is_empty():return {driven.id:driven.from}
	return events[0].get("lunge_origins",{})

func at_exchange_start(unit: Dictionary,origins: Dictionary) -> Dictionary:
	if not origins.has(unit.id):return unit
	var tile: Vector2i=origins[unit.id]
	return unit.merged({"x":tile.x,"y":tile.y},true)

func present_enemy_retreat(retreat: Dictionary,prior_sight):
	var rider=game.units.filter(func(unit):return unit.id==retreat.id)[0]
	var figure=unit_nodes.get(rider.id)
	if is_instance_valid(figure) and not skip_combat:
		var stretches=[retreat.path] if prior_sight==null else game.Fog.seen_segments(retreat.path,prior_sight)
		if not stretches.is_empty():
			show_notice(rider.name+" · Mounted retreat")
			battle_hint.text="Tab · Skip retreat";arrange_battle_hint()
		for strip in stretches:
			if skip_combat:break
			figure.position=map_position(strip[0]);figure.show()
			await animate_map_move(rider,strip,true)
			figure.hide()
	refresh_pieces();highlight();update_side()

func present_combat_displacement(origins: Dictionary,driven: bool):
	if not skip_combat:
		var motion=create_tween().set_parallel(true)
		battle_hint.text="Tab · Skip shove" if driven else "Tab · Skip lunge";arrange_battle_hint()
		for unit in game.units:
			if not origins.has(unit.id):continue
			var figure=unit_nodes.get(unit.id)
			if not is_instance_valid(figure):continue
			var from: Vector2i=origins[unit.id];var to=game.pos(unit)
			var start=map_position(from);var destination=map_position(to)
			var side=Vector3.ZERO if driven else Vector3.UP.cross(Vector3(to.x-from.x,0,to.y-from.y))*.26
			figure.position=start;figure.show();figure.face_step(from-to if driven else to-from)
			map_facings[unit.id]=figure.player.facing
			var slide=func(progress: float):
				figure.position=start.lerp(destination,progress)+side*sin(PI*progress)
			motion.tween_method(slide,0.0,1.0,.33).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		play_sfx("guard")
		await combat_wait(motion)
	refresh_pieces();highlight();update_side()
	if not skip_combat:show_notice("Drive Back · The defender gives ground." if driven else "Lunge · Fighters exchanged squares.")

func prepare_tactical_cut(focal_units: Array,dim: float) -> Array:
	var bystanders=[]
	for visual in unit_nodes.values():
		var focal=visual.unit_id in focal_units
		visual.set_tactical_details_visible(false,focal)
		if not focal:
			visual.set_cutaway_dim(dim)
			bystanders.append(visual)
	return bystanders

func dim_bystanders(value: float,bystanders: Array):
	for visual in bystanders:visual.set_cutaway_dim(value)

func present_casualties(events: Array):
	if skip_combat:return
	var Card=preload("res://scripts/casualty_card.gd")
	var shown=[]
	var committed=game.lost_ids()
	var vigil_played=false
	for event in events:
		if not event.get("hit",false) or event.get("remaining",1)>0 or event.target in shown:continue
		var casualties=game.units.filter(func(unit):return unit.id==event.target and unit.team=="player" and unit.hp<=0)
		if casualties.is_empty():continue
		var unit=casualties[0];var quote=Card.quote_for(game,unit)
		if quote.is_empty():continue
		shown.append(unit.id)
		var card=Card.new()
		card.configure(ui,unit,portraits.get_unit_portrait(unit),Card.mode_for(game,unit),quote,event.get("casualty_effects",{}),int(game.trials.sacrifice_tuning.attack))
		if not vigil_played and unit.id in committed:
			play_sfx("legacy-vigil");vigil_played=true
		await card.play(func():return skip_combat)
		card.queue_free()
		if skip_combat:return

func lighting_state() -> Dictionary:
	var sky=environment.sky.sky_material
	var fog={}
	for field in FOG_FIELDS:fog[field]=environment.get(field)
	return {"energy":sunlight.light_energy,"color":sunlight.light_color,"ambient":environment.ambient_light_energy,"top":sky.sky_top_color,"horizon":sky.sky_horizon_color,"ground":sky.ground_horizon_color,"clouds":sky.sky_cover_modulate,"sky_cover":sky.sky_cover,"fog":fog}

func battlefield_palette(theme: String,setting: String="") -> Dictionary:
	var chapter=game.info()
	var table=chapter.get("presentation","")=="valley_table"
	var current=theme=="valley_table" if table else theme==chapter.get("environment","village")
	if setting.is_empty() and current:setting=chapter.get("field_setting","standard")
	return BattlefieldLighting.resolve(theme,setting,chapter.get("lighting") if current else null)

func battle_lighting(theme: String,arena=true,setting="",authored=null,harbor_mist=false,raining=false,nightfall_override=null) -> Dictionary:
	var old=lighting_state()
	var next=default_lighting.duplicate()
	var active_setting=setting if not setting.is_empty() else game.info().get("field_setting","")
	var nightfall=theme!="valley_table" and (game.Fog.nightfall(game) if nightfall_override==null else nightfall_override)
	var night_cover=nightfall or theme=="observatory" or active_setting in ["night_beacon","lantern_quay"]
	var rain=raining and theme!="valley_table"
	next.sky_cover=null if theme=="valley_table" else CloudSky.texture(night_cover and not rain)
	next.clouds=Color(.78,.86,.92,.42) if harbor_mist else CloudSky.tint("observatory" if active_setting=="lantern_quay" else theme)
	var palette_setting="harbor_mist" if harbor_mist else setting
	if not harbor_mist and arena and theme=="harbor" and setting=="standard":palette_setting="glass_harbor_estuary"
	var palette=BattlefieldLighting.resolve(theme,palette_setting,authored) if authored is Dictionary else battlefield_palette(theme,palette_setting)
	if not palette.is_empty():
		next.color=Color(palette.sun);next.energy=palette.energy;next.ambient=palette.ambient
		next.top=Color(palette.top);next.horizon=Color(palette.horizon);next.ground=next.horizon
	if nightfall:
		next.color=next.color.lerp(Color("a9c4f1"),.78)
		next.energy*=.58;next.ambient*=.84
		next.top=next.top.lerp(Color("182943"),.74)
		next.horizon=next.horizon.lerp(Color("536a8a"),.72);next.ground=next.horizon
	if rain:
		next.color=next.color.lerp(Color("c3d1e5"),.74)
		next.energy*=.78
		next.top=next.top.lerp(Color("293649" if night_cover else "455567"),.68)
		next.horizon=next.horizon.lerp(Color("667687" if night_cover else "99a4ae"),.64)
		next.ground=next.horizon
		next.clouds=Color(.46,.51,.58,.54) if night_cover else Color(.67,.71,.78,.48)
	# Clear map air can use the same WebGL depth-fog shaders as the arena.
	var reuse_depth_fog=OS.has_feature("web")
	var haze: float=palette.get("haze",.38)
	if rain:haze=maxf(haze,.44)
	next.fog={
		"fog_enabled":arena or reuse_depth_fog,"fog_mode":Environment.FOG_MODE_DEPTH,
		"fog_depth_begin":8.5 if harbor_mist else 12.0,"fog_depth_end":31.0 if harbor_mist else 51.0 if rain else 65.0,
		"fog_depth_curve":.96 if harbor_mist else 1.3,
		"fog_density":0.0 if reuse_depth_fog and not arena else haze,
		"fog_light_color":next.horizon.lerp(next.top,.3),"fog_light_energy":1.0,"fog_sky_affect":0.0,
	}
	restore_lighting(next)
	return old

func restore_lighting(old: Dictionary):
	var sky=environment.sky.sky_material
	# Reuse the current sky reflection when its inputs already match.
	if not is_equal_approx(sunlight.light_energy,old.energy):sunlight.light_energy=old.energy
	if sunlight.light_color!=old.color:sunlight.light_color=old.color
	if not is_equal_approx(environment.ambient_light_energy,old.ambient):environment.ambient_light_energy=old.ambient
	if sky.sky_top_color!=old.top:sky.sky_top_color=old.top
	if sky.sky_horizon_color!=old.horizon:sky.sky_horizon_color=old.horizon
	if sky.ground_horizon_color!=old.ground:sky.ground_horizon_color=old.ground
	if sky.sky_cover_modulate!=old.clouds:sky.sky_cover_modulate=old.clouds
	if sky.sky_cover!=old.sky_cover:sky.sky_cover=old.sky_cover
	for field in FOG_FIELDS:
		if environment.get(field)!=old.fog[field]:environment.set(field,old.fog[field])

func combat_wait(motion: Tween) -> bool:
	while motion.is_valid() and motion.is_running():
		if skip_combat:motion.kill();return false
		await get_tree().process_frame
	return not skip_combat

func combat_pause(duration: float) -> bool:
	var motion=create_tween();motion.tween_interval(duration)
	return await combat_wait(motion)

func has_authored_dodge(defender: Node3D) -> bool:
	return defender is ImportedFighter and defender.poses.has("evade_recover")

func combat_dodge(defender: Node3D,ranged: bool,flight_time=PROJECTILE_FLIGHT_TIME) -> Tween:
	if has_authored_dodge(defender):
		if not ranged:return defender.pose("evade",DODGE_STEP_TIME)
		var reaction=create_tween()
		reaction.tween_interval(maxf(0.0,flight_time-DODGE_STEP_TIME-.03))
		reaction.tween_callback(defender.pose.bind("evade",DODGE_STEP_TIME))
		return reaction
	var motion=create_tween()
	if ranged:
		motion.tween_interval(flight_time-DODGE_STEP_TIME-.03)
		motion.tween_callback(defender.pose.bind("evade",DODGE_STEP_TIME))
	else:defender.pose("evade",DODGE_STEP_TIME)
	motion.tween_property(defender,"position:z",-.32,DODGE_STEP_TIME)
	motion.tween_interval(.14 if ranged else .12)
	motion.tween_property(defender,"position:z",0.0,.16)
	return motion

func projectile(from: Vector3,to: Vector3,kind: String,spell="",appearance={},miss=false,source: Node3D=null,flight_time=PROJECTILE_FLIGHT_TIME,shield_rebound=false) -> bool:
	var visual=CombatProjectile.new();stage.add_child(visual)
	visual.miss_floor=stage.get_meta("arrow_landing_y",INF)
	visual.accepts_landing=stage.get_meta("arena_arrow_deck",stage.get_meta("arena_soft_ground",Callable()))
	visual.shield_rebound=shield_rebound
	var completed=await combat_wait(visual.launch(from,to,kind,flight_time,spell,appearance,miss,source))
	if is_instance_valid(visual) and (not completed or not visual.settling):visual.queue_free()
	return completed

func show_impact(point,event,spell="",ground=null,source=null):
	var impact=CombatImpact.new();stage.add_child(impact);impact.configure(point,event,camera,spell,ground,source)

func commander_reserve_label() -> String:
	return "Spare leaf" if game.info().get("field_setting","")==scenery.Storybook.SETTING else "Reserve health"

func refold_commander(parent: Node3D,point: Vector3,size: float,duration: float) -> Tween:
	var fold=preload("res://scripts/storybook_defeat.gd").new()
	parent.add_child(fold)
	fold.build(point,[Color("c78949"),Color("e0a961"),Color("f4cb85"),Color("ffe2a9"),Color("fff4d5")])
	fold.name="RefoldingCommander";fold.scale=Vector3.ONE*size;fold.scatter(1.0)
	var motion=fold.create_tween()
	motion.tween_method(fold.scatter,1.0,0.0,duration)
	motion.tween_callback(fold.queue_free)
	return motion

func check_result(present_victory=true) -> bool:
	var outcome=game.result()
	if outcome=="":return false
	persist_campaign("battle")
	if outcome=="victory":
		var fresh_victory=present_victory and screen=="battle"
		if game.Readings.choice_available(game) and await choose_reading_order():return false
		if game.info().get("presentation","")=="valley_table":
			if fresh_victory:await close_valley_battle()
		else:await play_crossing_chain_release()
		if fresh_victory:play_sfx("victory")
	show_battle_result(outcome)
	return true

func choose_reading_order() -> bool:
	screen="reading_orders";reset_ui()
	var frame=menu_panel(500,true,365)
	frame.name="ReadingOrders"
	var panel=scrolling_column(frame)
	label_in(panel,"The public record is secure",34,GOLD)
	var escorts=game.Civilians.outside_shelter(game)
	var situation="%s is still outside shelter."%escorts[0].escort.name if escorts.size()==1 else "%d escorts are still outside shelter."%escorts.size()
	var position_name="the writing room" if game.info().get("field_setting","")=="scribe_close" else "the defense position"
	label_in(panel,situation+" Staying gives the enemy another chance to take "+position_name+".",20)
	var confirm=func(hold: bool):
		var order=game.Readings.order_token(game.chapter,hold)
		game.story_seen.append(order)
		if not persist_campaign("battle",true,"hold_for_escort" if hold else "march_with_record") and game.action_saves:
			game.story_seen.erase(order)
			return
		reading_order_chosen.emit(hold)
	var hold=InterfaceSkin.primary(button_in(panel,"Hold for the escort" if escorts.size()==1 else "Hold for the escorts",confirm.bind(true)))
	hold.name="HoldForEscort"
	label_in(panel,"Keep defending for the escort, up to enemy phase %d."%game.info().turn_limit,17)
	var march=button_in(panel,"Finish the defense",confirm.bind(false))
	march.name="FinishWithRecord"
	label_in(panel,"March with the public record while the escort is still outside.",17)
	hold.grab_focus()
	var points=[]
	for escort in escorts:
		var tile=game.Civilians.position(game,escort)
		if game.Fog.known(game,tile):points.append(map_position(tile)+Vector3.UP*.6)
	if not points.is_empty():map_navigation.frame_action(points,frame.get_parent().get_global_rect())
	var remaining: bool=await reading_order_chosen
	map_navigation.stop()
	show_battle()
	return remaining

func finish_march(road: int=-1):
	if not game.finish_chapter(road):return
	var saved=persist_campaign("ending" if game.completed else "camp",false,"march")
	if game.completed:show_ending()
	else:show_camp()
	if not saved:show_notice("The march could not be saved. Keep the campaign open and retry at the council.")

func show_march_fork():
	screen="march_fork";reset_ui()
	var frame=menu_panel(940)
	var list=scrolling_column(frame)
	label_in(list,"Orders at "+game.info().place,34,GOLD)
	label_in(list,game.info().march_fork.brief,21)
	var first: Button
	for road in 2:
		var mission=game.content.chapters[game.chapter+road+1]
		var order=game.info().march_fork.roads[road]
		var card=PanelContainer.new();list.add_child(card)
		var row=HBoxContainer.new();row.add_theme_constant_override("separation",16);card.add_child(row)
		var landscape=TextureRect.new();landscape.name="RoadPainting"+str(road+1)
		landscape.texture=DialogueBackdrop.location_texture(mission,game.chapter+road+1,"opening",game.content.get("route_atlas"))
		landscape.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;landscape.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
		landscape.custom_minimum_size=Vector2(146,116);row.add_child(landscape)
		var details=VBoxContainer.new();details.size_flags_horizontal=Control.SIZE_EXPAND_FILL;row.add_child(details)
		label_in(details,mission.title,25,GOLD)
		label_in(details,order.order,19)
		label_in(details,objective_text(mission),17)
		if not order.get("stop_reserve","").is_empty():label_in(details,"Reserve cut off at "+game.content.chapters[game.chapter+3].place+" · "+order.stop_reserve,16)
		var depart=button_in(details,"Lead the march to "+mission.place,finish_march.bind(road));depart.name="MarchRoad"+str(road+1)
		if road==0:first=depart
	first.grab_focus()

func draw_victory_record(panel: VBoxContainer):
	var level=game.info()
	var banner=PanelContainer.new();banner.add_theme_stylebox_override("panel",InterfaceSkin.sheet(true,20,12));panel.add_child(banner)
	var heading=VBoxContainer.new();heading.add_theme_constant_override("separation",4);banner.add_child(heading)
	var chapter_label=label_in(heading,"Chapter %02d Complete"%(game.chapter+1),20,InterfaceSkin.GOLD)
	chapter_label.add_theme_font_override("font",InterfaceSkin.small_caps())
	label_in(heading,level.title,38,InterfaceSkin.LIGHT)
	var turns=game.standard_hold_turn if game.standard_hold_turn>0 else game.turn
	if level.objective=="defend":turns=mini(turns,int(level.turn_limit))
	var turn_count="%d %s"%[turns,"turn" if turns==1 else "turns"]
	var allies=game.standing_company().size()
	var defeated=game.units.filter(func(unit):return unit.team=="enemy" and unit.hp<=0).size()
	var company_count="%d evacuated"%game.evacuated.size() if game.Evac.completed(game) else "%d %s standing"%[allies,"ally" if allies==1 else "allies"]
	label_in(heading,"%s  ·  %s  ·  %d %s defeated"%[turn_count,company_count,defeated,"foe" if defeated==1 else "foes"],18,InterfaceSkin.LIGHT)
	var outro=label_in(panel,level.outro,24)
	outro.add_theme_font_override("font",InterfaceSkin.reading_font())

	var detained=game.Civilians.detained(game)
	var relay=game.Fog.relay_ready(game)
	var gear=game.GearDrops.field_rewards(game)
	var settles_march=campaign_preview.get("return","") not in ["chapter","route"]
	var experience=game.victory_experience() if settles_march else 0
	var fallen_kits=game.Supply.fallen_kits(game) if settles_march else []
	if not detained.is_empty() or relay or not gear.is_empty() or not fallen_kits.is_empty() or experience>0 or not game.surrenders.is_empty():
		var outcomes=VBoxContainer.new();outcomes.add_theme_constant_override("separation",4);panel.add_child(outcomes)
		var record=label_in(outcomes,"Battlefield outcomes",20,GOLD)
		record.add_theme_font_override("font",InterfaceSkin.small_caps())
		for site in detained:
			label_in(outcomes,"%s remains in %s."%[site.escort.name,site.escort.holding.name],18,Color("783f39"))
		if relay:label_in(outcomes,"Signal relay complete",18,GOLD).name="SignalRelayComplete"
		if not gear.is_empty():
			var names=gear.map(func(copy):return game.Supply.item_label(game,copy))
			label_in(outcomes,"Recovered for the convoy · "+", ".join(names),18,GOLD).name="RecoveredEnemyGear"
		for recovery in fallen_kits:
			var names=recovery.items.map(func(copy):return game.Supply.item_label(game,copy))
			label_in(outcomes,"Recovered from %s · %s"%[recovery.unit.name,", ".join(names)],18,GOLD).name="RecoveredFallenKit"
		if experience>0:label_in(outcomes,"Camp experience earned · %d XP"%experience,18,GOLD).name="CampExperienceAward"
		for id in game.surrenders:
			var receipt=game.surrenders[id]
			var truce=receipt.terms==game.Surrender.TRUCE
			var foe=level.enemies[0] if truce else game.Surrender.authored_enemy(level,id)
			var foe_name: String=foe.get("name","").strip_edges()
			if foe_name.is_empty():foe_name=foe.get("job","Soldier")
			var terms="Ceasefire" if truce else "Safe conduct" if receipt.terms==game.Surrender.PASS else "Surrendered arms"
			label_in(outcomes,terms+" · "+foe_name,18,GOLD)
			if receipt.has("kit"):
				var kit=receipt.kit
				var item=game.Supply.stock_item(game,kit.id)
				weapon_label(outcomes,item.get("kind",""),"For the convoy · "+game.Supply.item_label(game,kit),17,kit.id)

	panel.add_child(InterfaceSkin.Divider.new())
	var company=label_in(panel,"Company at victory",20,GOLD)
	company.add_theme_font_override("font",InterfaceSkin.small_caps())
	var summary=GridContainer.new();summary.columns=2
	summary.add_theme_constant_override("h_separation",24);summary.add_theme_constant_override("v_separation",8)
	panel.add_child(summary)
	var next_chapter=game.chapter+1
	for unit in game.units+game.evacuated:
		if unit.team!="player" or game.Paper.is_runner(unit):continue
		var row=HBoxContainer.new();row.size_flags_horizontal=Control.SIZE_EXPAND_FILL;summary.add_child(row)
		var portrait=TextureRect.new();portrait.texture=portraits.get_unit_portrait(unit);portrait.custom_minimum_size=Vector2(55,55)
		portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;row.add_child(portrait)
		var downed=game.DeathDoor.downed(unit)
		var lost=unit.hp<=0 and not downed and game.permadeath
		var status="Rescued after battle" if downed else "With the company at victory"
		if not downed and next_chapter<game.content.chapters.size():status="Ready for the next march"
		if unit.hp<=0 and not downed:status="Fallen — permanently lost" if lost else "Recovering at camp"
		if unit.has("escaped_via"):status="Carried to safety" if downed else "Evacuated safely"
		if not lost and next_chapter<game.content.chapters.size():
			var condition=game.trials.deployment_condition(game,unit,next_chapter)
			if condition.recovering:
				var recovery="Next deployment · %d HP, %d tonic"%[condition.hp,condition.tonics]
				status=status+"\n"+recovery if downed or unit.has("escaped_via") else recovery
		if unit.has("left_behind"):status="Left behind\n"+status
		var ink=Color("783f39") if lost or unit.has("left_behind") else GOLD if unit.hp<=0 else Color("443e36")
		label_in(row,"%s · Lv %d\n%s"%[unit.name,unit.level,status],16,ink).size_flags_horizontal=Control.SIZE_EXPAND_FILL

	if next_chapter<game.content.chapters.size():
		var relief=game.trials.role_relief(game,next_chapter)
		if not relief.is_empty():
			var names=relief.map(func(recruit):return recruit.name+" ("+recruit.job+")")
			label_in(panel,"Joining at the rally · "+", ".join(names),18,GOLD).name="VictoryRoleRelief"

func show_battle_result(outcome: String):
	screen="result";reset_ui()
	var frame=menu_panel(1000,false,690.0 if outcome=="victory" else INF)
	var v=scrolling_column(frame)
	if outcome=="victory":
		draw_victory_record(v)
		var single_battle=campaign_preview.get("return","")=="chapter"
		InterfaceSkin.primary(button_in(frame,"Return to editor" if single_battle else "Continue the chronicle",func():
			if not action_save_ready():return
			var onward=func():
				if single_battle or campaign_preview.get("return","")=="route":close_campaign_preview();return
				if game.Forks.offered(game):show_march_fork()
				else:finish_march()
			show_dialogue(chapter_dialogue(game.chapter,"closing"),onward,"closing")))
	else:
		label_in(v,"THE STANDARD FALLS",38,GOLD)
		if game.Withdrawal.lost(game):label_in(v,"The commander escaped through "+game.Withdrawal.order(game).name+".",24).name="DefeatCommanderEscaped"
		elif game.defense_lost():label_in(v,"The enemy captured the defense position.",24).name="DefeatDefensePosition"
		else:label_in(v,"%s has fallen. This chapter is lost."%game.leader_name() if game.leader_fall_is_defeat() and game.units.any(func(u):return u.id=="lyra" and u.hp<=0) else "Your company is scattered.",24)
		var committed=game.lost_ids()
		var losses=game.units.filter(func(unit):return unit.team=="player" and unit.id in committed).map(func(unit):return unit.name)
		if not losses.is_empty():
			label_in(v,"Permanent losses on this attempt · "+", ".join(losses),18,GOLD).name="DefeatCommittedLosses"
		if not game.permadeath and game.trials.flags.sacrifice_cost:
			var recovering: PackedStringArray=[]
			for unit in game.units:
				if unit.team!="player" or unit.hp>0 or game.DeathDoor.downed(unit) or unit.id in committed:continue
				var condition=game.trials.deployment_condition(game,unit)
				if condition.recovering:recovering.append("%s (%d HP, %d tonic)"%[unit.name,condition.hp,condition.tonics])
			if not recovering.is_empty():
				label_in(v,"Next deployment recovery · "+", ".join(recovering),18,GOLD).name="DefeatRecovery"
		label_in(v,("Retry from the section rally point. Permanent losses remain." if game.trials.release_rules else "Retry from the beginning of this section. Deaths, legacy supplies and reset pressure remain.") if game.trials.flags.section_restarts and game.permadeath else "Retry from preparation. Committed deaths remain lost." if (game.action_saves or game.trials.flags.death_legacies) and game.permadeath else "Retry from chapter preparation. Losses and gains from this failed attempt are discarded; earlier permanent losses remain." if game.permadeath else "Regroup at the war council and choose a new approach.",20)
		var retreat=label_in(v,restart_summary(),18,GOLD);retreat.name="RestartPreview"
		var section_return=game.trials.restart_preview(game).chapter<game.chapter
		if section_return or game.trials.flags.reset_pressure:
			var previews=HBoxContainer.new();previews.add_theme_constant_override("separation",8);frame.add_child(previews)
			if section_return:
				var atlas=button_in(previews,"View rally on atlas",show_campaign_route.bind("retreat_route"))
				atlas.name="ViewRallyOnAtlas";atlas.size_flags_horizontal=Control.SIZE_EXPAND_FILL
			var company=button_in(previews,"Preview rally company" if section_return else "Preview next attempt",show_rally_company)
			company.name="PreviewRallyCompany";company.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		button_in(frame,"Regroup and retry",func():
			if not action_save_ready():return
			if game.retry_battle():persist_campaign("camp");show_camp())
	if save_failed:
		label_in(v,"Autosave failed. Retry saving, or copy a transfer code to keep this position.",18,GOLD)
		button_in(frame,"Retry autosave",func():
			if persist_campaign("battle"):check_result())
	button_in(frame,"Transfer code",func():show_save_transfer("result"))
	var return_to=campaign_preview.get("return","")
	if return_to in ["route","title"]:
		button_in(frame,"Save and return to "+return_to,save_and_return_from_preview.bind("battle"))
	elif not campaign_preview.is_empty() and (outcome!="victory" or return_to!="chapter"):
		button_in(frame,"Return to editor",close_campaign_preview)

func close_retreat_route():
	show_battle_result("defeat")
	ui.find_child("ViewRallyOnAtlas",true,false).grab_focus()

func show_rally_company():
	if screen not in ["result","phase_losses","battle_menu"] or busy:return
	var from_losses=screen=="phase_losses"
	var from_menu=screen=="battle_menu"
	var rally=Rules.new(game.content)
	if rally.restore_save(game.save_data("battle"))!="battle":
		show_notice("The rally company preview is unavailable for this position.");return
	if from_losses:
		if selected!=null and origin!=null:
			var moving=rally.units.filter(func(unit):return unit.id==selected.id)
			if not moving.is_empty():rally.undo_move(moving[0])
		rally.begin_enemy_phase()
	var preview_ready=rally.trials.restart(rally) if from_menu else rally.retry_battle()
	if not preview_ready:
		show_notice("The rally company preview is unavailable for this position.");return
	rally_company_return=screen
	rally_company_state=rally
	draw_rally_company()

func draw_rally_company():
	var rally=rally_company_state
	screen="rally_company";reset_ui()
	var frame=menu_panel(780)
	label_in(frame,"Company at the rally",34,GOLD)
	var location=rally.info().place if not rally.info().place.is_empty() else rally.info().title
	var briefing="Chapter %02d · %s"%[rally.chapter+1,location]
	if rally.trials.flags.reset_pressure:briefing+=" · Retry pressure %d"%rally.trials.pressure
	label_in(frame,briefing,20,GOLD).name="RallyCompanyLocation"
	var fallen=rally.roster.filter(func(unit):return unit.get("fallen",false)).map(func(unit):return unit.name)
	if not fallen.is_empty():label_in(frame,"Still lost · "+", ".join(fallen),17).name="RallyCompanyLosses"
	var list=scrolling_column(frame);list.get_parent().name="RallyCompanyRoster"
	var starters=rally.deployment_units()
	var reserves=rally.available().filter(func(unit):return not starters.has(unit))
	reserves.sort_custom(func(left,right):return left.level>right.level if left.level!=right.level else left.name<right.name)
	for starting in [true,false]:
		var formation=starters if starting else reserves
		if formation.is_empty():continue
		var group=VBoxContainer.new();group.name="RallyStarters" if starting else "RallyReserves";list.add_child(group)
		label_in(group,"Starting company" if starting else "Reserves",23,GOLD)
		var cards=GridContainer.new();cards.columns=2;group.add_child(cards)
		cards.add_theme_constant_override("h_separation",8);cards.add_theme_constant_override("v_separation",8)
		for unit in formation:
			var card=PanelContainer.new();card.name="RallyRoster_"+unit.id;cards.add_child(card)
			card.size_flags_horizontal=Control.SIZE_EXPAND_FILL
			card.add_theme_stylebox_override("panel",InterfaceSkin.sheet(false,10,6))
			var row=HBoxContainer.new();row.add_theme_constant_override("separation",8);card.add_child(row)
			var portrait=TextureRect.new();portrait.name="Portrait";portrait.texture=portraits.get_unit_portrait(unit)
			portrait.custom_minimum_size=Vector2(46,46);portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
			portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;row.add_child(portrait)
			var identity=VBoxContainer.new();identity.size_flags_horizontal=Control.SIZE_EXPAND_FILL
			identity.add_theme_constant_override("separation",2);row.add_child(identity)
			label_in(identity,unit.name,18,GOLD)
			label_in(identity,"%s · Lv %d"%[rally.class_name_for(unit),unit.level],16)
	if not reserves.is_empty():label_in(frame,"You can change the company at the war council after regrouping.",16)
	var actions=HBoxContainer.new();actions.add_theme_constant_override("separation",8);frame.add_child(actions)
	if rally.trials.flags.reset_pressure:
		var enemies=button_in(actions,"Compare enemy preparations",show_rally_enemies)
		enemies.name="PreviewRallyEnemies";enemies.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var back_label={"phase_losses":"Return to loss review [Esc]","battle_menu":"Return to battle menu [Esc]"}.get(rally_company_return,"Return to result [Esc]")
	var back=button_in(actions,back_label,close_rally_company)
	back.size_flags_horizontal=Control.SIZE_EXPAND_FILL;back.grab_focus()

func close_rally_company():
	rally_company_state=null
	if rally_company_return=="phase_losses":
		screen="battle";show_phase_losses()
	elif rally_company_return=="battle_menu":
		show_battle();show_battle_menu()
	else:show_battle_result("defeat")
	rally_company_return=""
	ui.find_child("PreviewRallyCompany",true,false).grab_focus()

func show_rally_enemies():
	if screen!="rally_company" or rally_company_state==null:return
	var camp=rally_company_state.save_data("camp")
	var reference=Rules.new(rally_company_state.content)
	var prepared=Rules.new(rally_company_state.content)
	if reference.restore_save(camp)!="camp" or prepared.restore_save(camp)!="camp":
		show_notice("The enemy preview is unavailable for this position.");return
	reference.trials.pressure=game.trials.pressure
	reference.start_battle();prepared.start_battle()
	show_retry_deployment("rally_enemies",DebugSession.compare_deployments(reference,prepared))

func close_rally_enemies():
	draw_rally_company()
	ui.find_child("PreviewRallyEnemies",true,false).grab_focus()

func close_valley_battle():
	var was_home=map_navigation.at_home()
	if was_home:refit_home_after_resize()
	var previous_busy=busy
	var previous_ui=ui.visible;var previous_markers=markers.visible
	map_navigation.stop()
	valley_reveal_skip=false;valley_reveal_active=true
	busy=true
	ui.hide();markers.hide()
	var hint=valley_transition_hint()
	var duration=.66 if preferences.values.combat_speed=="fast" else 1.06
	var refresh_home: Callable=map_camera if was_home else Callable()
	await ValleyBattle.play_conclusion(map_navigation,game,world,unit_nodes.values(),hint,duration,
		func():return valley_reveal_skip,func():play_sfx("valley-unroll"),refresh_home)
	map_navigation.stop()
	canvas.remove_child(hint);hint.queue_free()
	ui.visible=previous_ui;markers.visible=previous_markers
	valley_reveal_active=false;busy=previous_busy

func play_crossing_chain_release():
	var links=world.get_node_or_null("CrossingChain/IronLinks") as MultiMeshInstance3D
	if links==null or not links.visible:return
	if screen!="battle" or not world.is_visible_in_tree():
		links.hide()
		return
	var previous_busy=busy;var previous_skip=skip_combat
	var previous_ui=ui.visible;var previous_markers=markers.visible
	var original_view=map_navigation.capture_view()
	var pace=.5 if preferences.values.combat_speed=="fast" else 1.0
	busy=true;skip_combat=false;ui.hide();markers.hide()
	if await combat_wait(map_navigation.approach_combat(links.global_position,.28*pace)):
		await combat_wait(scenery.RiverChain.release(links,.47*pace))
	links.hide()
	var close_view=map_navigation.capture_view()
	if not skip_combat:await combat_wait(map_navigation.return_from_combat(close_view,original_view,.22*pace))
	map_navigation.apply_return(1.0,close_view,original_view);map_navigation.stop()
	ui.visible=previous_ui;markers.visible=previous_markers;busy=previous_busy;skip_combat=previous_skip

func show_ending():
	if game.completed:
		var trial_scene=game.trials.next_scene(game)
		if not trial_scene.is_empty():
			persist_campaign("ending");show_dialogue(trial_scene,show_ending,"closing");return
	screen="ending";reset_ui()
	var finale: Dictionary=game.content.chapters[-1]
	var folio=finale.get("field_setting","")==scenery.Storybook.SETTING
	if folio:select_score_theme();music_mix(false)
	if folio or finale.get("presentation","")=="valley_table":
		var backdrop=DialogueBackdrop.new()
		var painting=DialogueBackdrop.location_texture(finale,game.chapter,"closing",game.content.get("route_atlas"))
		backdrop.begin(ui,[world,pieces,markers],game.chapter,"closing",painting)
		backdrop.name="FolioEpilogue" if folio else "ValleyEpilogue"
	var v=menu_panel(754,true,560) if folio else menu_panel(920)
	var banner=PanelContainer.new();banner.add_theme_stylebox_override("panel",InterfaceSkin.sheet(true,18,10));v.add_child(banner)
	label_in(banner,game.content.get("title","DAWN WITHOUT KINGS"),34,InterfaceSkin.LIGHT)
	var outro=label_in(v,finale.outro,23,InterfaceSkin.INK)
	outro.add_theme_font_override("font",InterfaceSkin.reading_font())
	v.add_child(InterfaceSkin.Divider.new())
	var list=scrolling_column(v);list.name="CompanyEpilogues"
	list.add_theme_constant_override("separation",8)
	var pairs=game.supports.ending_pairs(game)
	for u in game.roster:
		if not game.trials.joined(game,u) and not u.get("fallen",false):continue
		if pairs.has(u.id):
			var pair=pairs[u.id]
			if u.id!=pair.members[0]:continue
			var partner=game.roster.filter(func(other):return other.id==pair.members[1])[0]
			var passage=epilogue_entry(list,[u,partner],u.name+" and "+partner.name,"Rank A")
			epilogue_text(passage,pair.ending).name="PairedEnding_"+pair.id
			add_epilogue_passage(passage,u)
			add_epilogue_passage(passage,partner)
			continue
		var passage=epilogue_entry(list,[u],u.name,"%s · Level %d"%[game.class_name_for(u),int(u.level)])
		var ending=u.get("ending",profiles.get(u.id,{}).get("ending",u.bio))
		if u.get("fallen",false):
			var chapter=int(u.fallen_chapter)
			ending="Fell in chapter %02d · %s. The company carries their memory."%[chapter+1,game.content.chapters[chapter].title]
		epilogue_text(passage,ending).name="Ending_"+u.id
		add_epilogue_passage(passage,u)
	if not game.trials.read_scenes.is_empty() or not game.trials.events.is_empty():button_in(v,"Company memories",show_campaign_trials)
	button_in(v,"Return to title" if campaign_preview.is_empty() or campaign_preview.return=="title" else "Return to editor",show_title)

func epilogue_entry(list: VBoxContainer,units: Array,heading: String,details: String) -> VBoxContainer:
	var card=PanelContainer.new();card.add_theme_stylebox_override("panel",InterfaceSkin.sheet(false,12,10));list.add_child(card)
	var row=HBoxContainer.new();row.add_theme_constant_override("separation",12);card.add_child(row)
	var faces=HBoxContainer.new();faces.add_theme_constant_override("separation",4);row.add_child(faces)
	for unit in units:
		var face=TextureRect.new();face.name="EpiloguePortrait_"+unit.id
		face.texture=portraits.get_unit_portrait(unit)
		if face.texture==null:face.texture=map_catalog.preview_sprite(unit)
		face.custom_minimum_size=Vector2(72,92) if units.size()==1 else Vector2(52,76)
		face.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;face.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		face.size_flags_vertical=Control.SIZE_SHRINK_BEGIN;face.mouse_filter=Control.MOUSE_FILTER_IGNORE;faces.add_child(face)
	var body=VBoxContainer.new();body.size_flags_horizontal=Control.SIZE_EXPAND_FILL;row.add_child(body)
	var title=label_in(body,heading,25,InterfaceSkin.INK)
	title.add_theme_font_override("font",InterfaceSkin.display())
	label_in(body,details,16,Color("5e4b36"))
	return body

func epilogue_text(parent: VBoxContainer,text: String) -> Label:
	var body=label_in(parent,text,21,InterfaceSkin.INK)
	body.add_theme_font_override("font",InterfaceSkin.reading_font())
	return body

func add_epilogue_passage(list: VBoxContainer,unit: Dictionary):
	var passage=game.content.get("epilogue_events",{}).get(unit.id,{})
	if passage.is_empty() or passage.token not in game.story_seen:return
	var text=passage.memorial if unit.get("fallen",false) else passage.living
	if not text.is_empty():epilogue_text(list,text).name="BattlefieldEpilogue_"+unit.id

func chapter_dialogue(index: int,kind: String) -> Array:
	var events=game.story_seen
	if index==game.chapter and kind=="closing":
		var victory_event=game.Outcomes.commander_victory_token(game)
		if not victory_event.is_empty() and victory_event not in events:events=events+[victory_event]
		if game.result()=="victory" and game.Fog.relay_ready(game):events=events+[game.Fog.relay_token(index)]
		var gear_event=game.GearDrops.victory_token(game)
		if not gear_event.is_empty():events=events+[gear_event]
	return CampaignDraftModel.Outcomes.lines(story,index,kind,events)

func show_dialogue(lines: Array,on_complete: Callable,kind="opening",backdrop_chapter=-1,use_losses=true,revisit=-1,absent: Array=[]):
	screen="dialogue";reset_ui()
	var losses=game.lost_ids(kind=="closing") if use_losses else []
	losses.append_array(absent)
	var chapter=game.chapter if backdrop_chapter<0 else backdrop_chapter
	var art_chapter=revisit if revisit>=0 else chapter
	var location=game.content.chapters[clampi(art_chapter,0,game.content.chapters.size()-1)]
	var painting=DialogueBackdrop.location_texture(location,art_chapter,"closing" if revisit>=0 else kind,game.content.get("route_atlas"))
	begin_dialogue(lines,on_complete,kind,chapter,losses,painting)

func begin_dialogue(lines: Array,on_complete: Callable,kind: String,backdrop_chapter: int,losses: Array,painting: Texture2D,editor_preview=false):
	var backdrop=DialogueBackdrop.new()
	backdrop.begin(ui,[world,pieces,markers],backdrop_chapter,kind,painting)
	dialogue_lines=lines if kind=="support" else StorySurvivors.resolve(lines,losses)
	dialogue_index=0;dialogue_callback=on_complete
	dialogue_stage=preload("res://scripts/dialogue_stage.gd").new();ui.add_child(dialogue_stage)
	dialogue_stage.configure(advance_dialogue,finish_dialogue,show_dialogue_history,editor_preview)
	dialogue_name=dialogue_stage.heading;dialogue_label=dialogue_stage.speech
	refresh_dialogue()

func refresh_dialogue():
	if dialogue_index>=dialogue_lines.size():finish_dialogue();return
	var line=dialogue_lines[dialogue_index]
	ui.get_node("DialogueBackdrop").select_line_painting(line.get("painting",""),dialogue_index>0)
	var display_name=dialogue_speaker_name(line.speaker)
	var guest=game.content.get("guest_speakers",{}).get(line.speaker,{})
	var speaker=dialogue_preview_cast.get(line.speaker,game.recruit_templates.get(line.speaker,guest))
	var expression=line.get("expression","")
	var picture=portraits.get_unit_dialogue_portrait(speaker,expression) if speaker.has("id") else portraits.get_dialogue_portrait(line.speaker,expression)
	dialogue_portrait=dialogue_stage.show_speaker(line.speaker,display_name,picture)
	dialogue_label.text=line.text;dialogue_label.visible_characters=-1 if preferences.values.text_speed==0 else 0;dialogue_reveal=0.0
	dialogue_stage.refresh_prompt()

func dialogue_speaker_name(id: String) -> String:
	if dialogue_preview_cast.has(id):return dialogue_preview_cast[id].name
	var speaker=game.roster.filter(func(u):return u.id==id)
	if not speaker.is_empty():return speaker[0].name
	var guest=game.content.get("guest_speakers",{}).get(id,{})
	if not guest.is_empty():return guest.name
	var commander=Commanders.speaker_name(id)
	return Commanders.speaker_profiles[commander].get("dialogue_name",commander) if not commander.is_empty() else id.capitalize()

func show_dialogue_history():
	if screen!="dialogue" or dialogue_stage.history!=null:return
	var revealed=[]
	for index in range(mini(dialogue_index+1,dialogue_lines.size())):
		var line=dialogue_lines[index];var text=line.text
		if index==dialogue_index and dialogue_label.visible_characters>=0:text=text.left(dialogue_label.visible_characters)
		if not text.is_empty():revealed.append({"speaker":dialogue_speaker_name(line.speaker),"text":text})
	dialogue_stage.open_history(revealed)

func advance_dialogue():
	if screen!="dialogue":return
	if dialogue_label.visible_characters>=0 and dialogue_label.visible_characters<dialogue_label.text.length():
		dialogue_reveal=dialogue_label.text.length();dialogue_label.visible_characters=dialogue_label.text.length();dialogue_stage.refresh_prompt();return
	dialogue_index+=1;refresh_dialogue()

func finish_dialogue():
	var callback=dialogue_callback;dialogue_callback=Callable()
	if callback.is_valid():callback.call()

func show_dossier(unit,drill_feedback: Dictionary={}):
	screen="dossier";reset_ui()
	var panel=menu_panel()
	label_in(panel,"COMPANY RECORD",17,GOLD)
	var row=HBoxContainer.new();row.add_theme_constant_override("separation",36);row.size_flags_vertical=Control.SIZE_EXPAND_FILL;panel.add_child(row)
	var portrait=TextureRect.new();portrait.texture=portraits.get_unit_portrait(unit)
	var size_portrait=func():portrait.custom_minimum_size=Vector2(minf(380,ui.size.x*.28),0)
	ui.resized.connect(size_portrait);size_portrait.call()
	portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;row.add_child(portrait)
	var info=scrolling_column(row)
	var profile=profiles.get(unit.id,{})
	label_in(info,unit.name,46,GOLD);label_in(info,profile.get("title",unit.job),26)
	label_in(info,"%s  /  Level %d  /  %s"%[game.class_name_for(unit),unit.level,"MAX" if unit.level>=game.MAX_LEVEL else "%d XP"%unit.xp],20)
	label_in(info,"HP %d    ATK %d    DEF %d    RES %d    SPD %d    MOV %d"%[unit.max_hp,game.attack_power(unit),unit.defense,game.resistance_for(unit),game.attack_speed(unit),unit.move],21)
	if game.trials.flags.variable_growth and unit.level<game.MAX_LEVEL and not unit.get("fallen",false):
		var rates=game.growth_rates(unit)
		var chances=PackedStringArray()
		for stat in game.Growth.STATS:chances.append("%s %d%%"%[game.Growth.STATS[stat],rates[stat]])
		var line=label_in(info,"LEVEL-UP ODDS   ·   "+"   /   ".join(chances),17,GOLD)
		line.name="LevelGrowthOdds"
		line.tooltip_text="HP over 100% guarantees one point, with a chance at a second."
	var training=game.camp_training_amount(unit)
	if training>0:
		var spend=button_in(info,"Train at camp · %d XP"%training,func():
			var previous_level=int(unit.level)
			var spent=game.spend_camp_experience(unit.id)
			if spent==0:return
			show_dossier(unit)
			if not persist_campaign("camp",false,"camp_training"):
				show_notice("Training is in memory. Save again at the war council.")
			else:
				show_notice(("%s reached level %d."%[unit.name,unit.level]) if unit.level>previous_level else "%s gained %d XP."%[unit.name,spent]))
		spend.name="SpendCampExperience"
		spend.tooltip_text="%d XP remains in the company pool."%game.camp_experience
	if game.trials.flags.camp_drills and game.camp_training_ready(unit):add_camp_drills(info,unit,drill_feedback)
	if game.Sparring.available(game,unit):
		button_in(info,"Practice bout",show_sparring.bind(unit)).name="OpenPracticeBout"
	var condition=game.trials.deployment_condition(game,unit)
	if game.trials.flags.fatigue and unit.id!="lyra":
		var resting=game.Fatigue.resting(game,unit)
		var rest=" · Resting this chapter" if resting else ""
		label_in(info,"Fatigue %d / %d%s"%[int(unit.get("fatigue",0)),game.Fatigue.limit(unit),rest],18,GOLD)
		if resting and game.Fatigue.draughts_enabled(game) and not unit.get("fallen",false):
			var available=game.Fatigue.draught_available(game)
			var draught=button_in(info,"Use the section’s rest draught" if available else "Rest draught spent this section",use_rest_draught.bind(unit),not available)
			draught.name="UseRestDraught"
			draught.tooltip_text="Clears this recruit’s fatigue so they can deploy. The company shares one per section."
	if condition.recovering:label_in(info,"RECOVERY · Next deployment starts at %d/%d HP with %d tonic. Healing can restore full health."%[condition.hp,unit.max_hp,condition.tonics],19,GOLD)
	label_in(info,unit.bio if game.content.has("authoring_signature") else profile.get("biography",unit.bio),22)
	label_in(info,"PERSONAL NOTE",16,GOLD);label_in(info,profile.get("note",""),20)
	if unit.get("fallen",false):label_in(info,"IN MEMORIAM · Fell in chapter %02d — %s"%[int(unit.fallen_chapter)+1,game.content.chapters[int(unit.fallen_chapter)].title],22,GOLD)
	if game.trials.flags.skill_assignment:
		var prepared=skill_names(unit)
		button_in(info,"Prepare skills · %d/%d"%[prepared.size(),game.Skills.slots(unit)],show_skill_book.bind(unit),unit.get("fallen",false)).name="PrepareSkills"
		if not prepared.is_empty():label_in(info,", ".join(prepared),18,GOLD)
	if game.trials.flags.class_transfer and game.Retraining.ready(game,unit):
		button_in(info,"Change class",show_class_transfer.bind(unit)).name="ClassTransfer"
	if unit.has("class_transfer"):
		label_in(info,"Transferred from "+unit.class_transfer.from+" to "+unit.job,18,GOLD)
	if game.can_train_secondary(unit):
		var kind: String=game.PROMOTION_WEAPONS[unit.promotion]
		button_in(info,"Learn to wield "+weapon_family_name(kind).to_lower(),train_promotion_weapon.bind(unit)).name="TrainPromotionWeapon"
	if game.trials.flags.family_traditions:
		var relative=game.Families.elder(game,unit)
		if not relative.is_empty():
			button_in(info,"Family notebook · "+relative.name,show_family_notebook.bind(unit)).name="FamilyNotebook"
	if game.trials.flags.reedwings and unit.job=="Rider":
		var saddle=button_in(info,"Mount · "+("Reedwing" if unit.get("wing_mount",false) else "Ground horse"),toggle_reedwing.bind(unit),unit not in game.available())
		saddle.name="ReedwingSaddle";saddle.tooltip_text="Change mounts for the next deployment."
	if game.trials.flags.battalions:
		var company=game.Battalions.COMPANIES.get(unit.get("battalion",""),{})
		button_in(info,"Battalion · "+company.get("name","Choose a company"),show_battalions.bind(unit),unit.get("fallen",false)).name="ChooseBattalion"
	var records=HBoxContainer.new();records.add_theme_constant_override("separation",12);panel.add_child(records)
	button_in(records,"Equipment · "+game.item_for(unit).name,func():show_equipment(unit),unit.get("fallen",false)).size_flags_horizontal=Control.SIZE_EXPAND_FILL
	button_in(records,"Support conversations"+(" · Ready" if supports_ready(unit) else ""),func():show_supports(unit)).size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var actions=HBoxContainer.new();actions.add_theme_constant_override("separation",12);panel.add_child(actions)
	button_in(actions,"View character",func():show_model_view(unit)).size_flags_horizontal=Control.SIZE_EXPAND_FILL
	button_in(actions,"Advanced training",func():show_promotions(unit),unit.get("fallen",false)).size_flags_horizontal=Control.SIZE_EXPAND_FILL
	button_in(panel,"Return to war council",show_camp)

func train_promotion_weapon(unit: Dictionary):
	if not game.train_secondary(unit):return
	show_equipment(unit,unit.secondary_weapon)
	if not persist_campaign("camp",false):show_notice("Training could not be saved. Keep this campaign open and retry from the council.")

func add_camp_drills(parent: Control,unit: Dictionary,feedback: Dictionary):
	var drills=VBoxContainer.new();drills.add_theme_constant_override("separation",6)
	var toggle=button_in(parent,"Camp drills · %d XP"%game.CAMP_DRILL_COST,func():drills.visible=not drills.visible)
	toggle.name="ShowCampDrills";toggle.toggle_mode=true
	drills.visible=not feedback.is_empty();toggle.set_pressed_no_signal(drills.visible)
	parent.add_child(drills)
	label_in(drills,"%d company XP available. Choose a permanent gain."%game.camp_experience,17,GOLD)
	if not feedback.is_empty():label_in(drills,feedback.message,17,GOLD).name="CampDrillFeedback"
	var focus=toggle
	for stat in game.Growth.STATS:
		var title=game.Growth.STATS[stat]
		var before=int(unit.get(stat,game.resistance_for(unit) if stat=="resistance" else 0))
		var gain=game.camp_drill_gain(unit,stat)
		var label="%s  %d → %d"%[title,before,before+gain] if gain>0 else "%s · Maximum %d"%[title,before]
		var button=button_in(drills,label,func():
			var trained=game.spend_camp_drill(unit.id,stat)
			if trained==0:return
			var saved=persist_campaign("camp",false,"camp_drill")
			var message="%s gained %d %s."%[unit.name,trained,title]
			if not saved:message+=" Save again at the war council to keep it."
			show_dossier(unit,{"stat":stat,"message":message}),gain==0 or game.camp_experience<game.CAMP_DRILL_COST)
		button.name="CampDrill_"+stat
		if stat==feedback.get("stat","") and not button.disabled:focus=button
	if not feedback.is_empty():focus.grab_focus.call_deferred()

func use_rest_draught(unit: Dictionary):
	if screen!="dossier" or not game.Fatigue.use_draught(game,unit):return
	show_dossier(unit)
	if not persist_campaign("camp",false,"rest draught"):
		show_notice("The draught was used. Save again at the war council to keep your new preparations.")

func show_sparring(member: Dictionary):
	if busy or not game.Sparring.available(game,member):return
	screen="sparring";reset_ui()
	var panel=menu_panel(820);var choices=scrolling_column(panel)
	campaign_heading(choices,"PRACTICE COURT",16)
	label_in(choices,member.name,36,GOLD)
	label_in(choices,"One recruit per chapter. The quartermaster lends both weapons. Score more damage in one exchange to win. Knockouts stay in the ring.",18)
	for wager in [false,true]:
		var bout=game.Sparring.prepare(game,member,wager)
		if bout.is_empty():continue
		var ring=bout.ring;var pupil=bout.pupil;var rival=bout.opponent
		var card=PanelContainer.new();card.add_theme_stylebox_override("panel",InterfaceSkin.sheet(true,16,10));choices.add_child(card)
		var offer=VBoxContainer.new();offer.add_theme_constant_override("separation",7);card.add_child(offer)
		var row=HBoxContainer.new();row.add_theme_constant_override("separation",13);offer.add_child(row)
		var portrait=TextureRect.new();portrait.texture=portraits.get_unit_portrait(rival)
		portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		portrait.custom_minimum_size=Vector2(68,89);row.add_child(portrait)
		var matchup=VBoxContainer.new();matchup.size_flags_horizontal=Control.SIZE_EXPAND_FILL;row.add_child(matchup)
		label_in(matchup,"Guild challenge" if wager else "Open practice",25,InterfaceSkin.LIGHT).add_theme_font_override("font",InterfaceSkin.display())
		label_in(matchup,"%s · %s"%[rival.name,ring.class_name_for(rival)],15,GOLD)
		for pair in [[pupil,rival],[rival,pupil]]:
			var strike=ring.forecast(pair[0],pair[1])
			var count=" ×%d"%strike.hit_count if strike.hit_count>1 else ""
			label_in(matchup,"%s · %d%s dmg · %d%% hit · %d%% crit"%[ring.item_for(pair[0]).name,strike.damage,count,strike.hit,strike.crit],15,InterfaceSkin.LIGHT)
		var terms="Stake one ingot. Win an extra ingot and 30 XP. A draw returns the stake and earns 10 XP." if wager else "Win 25 XP. Draw for 10 XP."
		label_in(offer,terms,16,InterfaceSkin.LIGHT)
		var enter=button_in(offer,"Stake one ingot" if wager else "Begin practice",commit_sparring.bind(member,wager))
		enter.name="WagerPractice" if wager else "BeginPractice"
	button_in(panel,"Return to company record",show_dossier.bind(member)).grab_focus()

func commit_sparring(member: Dictionary,wager: bool):
	if busy or screen!="sparring":return
	var company=game;var before=int(member.level)
	var bout=game.Sparring.finish(game,member,wager)
	if bout.is_empty():return
	busy=true
	var saved=persist_campaign("camp",false,"practice_bout")
	game=bout.ring;make_map(false);show_battle()
	await cinematic(bout.pupil,bout.opponent,bout.events,bout.starting_hp,{},false)
	game=company;make_map(false);busy=false
	screen="sparring_result";reset_ui()
	var panel=menu_panel(610)
	campaign_heading(panel,"PRACTICE COURT",16)
	label_in(panel,{"win":"Bout won","draw":"Bout drawn","loss":"Bout lost"}[bout.result],36,GOLD)
	var inflicted=int(bout.opponent.max_hp-bout.opponent.hp)
	var suffered=int(bout.pupil.max_hp-bout.pupil.hp)
	label_in(panel,"%s scored %d points to %s’s %d."%[member.name,inflicted,bout.opponent.name,suffered],21)
	if bout.xp>0:label_in(panel,"%s gained %d XP."%[member.name,bout.xp] if before==member.level else "%s reached level %d."%[member.name,member.level],20,GOLD)
	if wager:label_in(panel,{1:"One ingot won.",0:"Stake returned.",-1:"One ingot spent."}[bout.ingots],18)
	if not saved:label_in(panel,"Save again at the war council to keep this bout’s result.",18,GOLD)
	button_in(panel,"Return to company record",show_dossier.bind(member)).grab_focus()

func show_class_transfer(unit: Dictionary,selected_job: String=""):
	if not game.Retraining.ready(game,unit):show_dossier(unit);return
	var options=game.content.classes.keys().filter(func(job):return job!=unit.job)
	if selected_job not in options:selected_job=options[0]
	screen="class_transfer";reset_ui()
	var frame=menu_panel(740)
	label_in(frame,unit.name+" · Change class",34,GOLD)
	var page=scrolling_column(frame)
	label_in(page,"One transfer before promotion. Your level and XP carry over.",19)
	var select=OptionButton.new();select.name="TransferClassChoice";select.custom_minimum_size.y=44
	page.add_child(select)
	for job in options:select.add_item(job)
	select.select(options.find(selected_job))
	select.item_selected.connect(func(index):show_class_transfer(unit,options[index]))
	label_in(page,unit.job+"  →  "+selected_job,26,GOLD)
	var stats=game.Retraining.preview(game,unit,selected_job)
	var changes=[]
	for stat in stats:
		if int(unit[stat])!=stats[stat]:changes.append("%s  %d → %d"%[game.Retraining.STAT_NAMES[stat],unit[stat],stats[stat]])
	label_in(page,"     ".join(changes),19)
	var weapon=game.content.classes[selected_job].weapon
	if weapon==unit.weapon:label_in(page,"Keep "+game.item_for(unit).name+" and all "+weapon+" practice.",18)
	else:
		label_in(page,"Take up "+weapon+" at rank E. Your current equipment stays with the company member.",18)
	var abilities=unit.get("assigned_skills",[]).duplicate()
	if unit.has("inheritance"):abilities.append(unit.inheritance.skill)
	for key in abilities:
		if not game.Skills.eligible({"job":selected_job,"weapon":weapon},key):
			label_in(page,game.Skills.BOOK[key].name+" cannot be used in this class.",17,GOLD)
	button_in(frame,"Transfer to "+selected_job,func():
		if game.Retraining.transfer(game,unit,selected_job):
			show_dossier(unit)
			if not persist_campaign("camp",false):show_notice("Transfer could not be saved. Keep the campaign open and save again at the council.")
	).name="ConfirmClassTransfer"
	button_in(frame,"Return to company record",show_dossier.bind(unit))
	select.grab_focus()

func show_family_notebook(unit: Dictionary):
	var relative=game.Families.elder(game,unit)
	if relative.is_empty():return
	screen="family_notebook";reset_ui()
	var frame=menu_panel(760)
	label_in(frame,relative.name+"’s notebook",36,GOLD)
	var pages=scrolling_column(frame)
	var note=game.recruit_templates[unit.id].get("family_note","")
	var primary=game.primary_weapon(unit)
	if not note.is_empty():label_in(pages,note,23)
	if unit.has("inheritance"):
		var record=unit.inheritance
		label_in(pages,unit.name+" inherited "+game.Skills.BOOK[record.skill].name,24,GOLD)
		label_in(pages,game.Skills.BOOK[record.skill].text,19)
		if not game.Skills.learnable(game,unit,record.skill):label_in(pages,"Dormant in this class.",18,GOLD)
		if record.practice>0:label_in(pages,"%d %s practice recorded."%[int(record.practice),primary],18)
	elif game.Families.ready(game,unit,relative):
		if relative.get("fallen",false):label_in(pages,"The company kept the notebook after "+relative.name+" fell.",18,GOLD)
		label_in(pages,"Choose one technique for "+unit.name+" to keep. It has its own slot.",19)
		var credit=mini(game.Families.practice(game,unit,relative),55-game.Workshop.points(unit,primary))
		if credit>0:label_in(pages,"Either choice also grants %d %s practice."%[credit,primary],18,GOLD)
		for key in game.Families.options(game,unit,relative):
			var skill=game.Skills.BOOK[key]
			label_in(pages,skill.text,18)
			button_in(pages,"Inherit "+skill.name,claim_family_skill.bind(unit,key)).name="Inherit_"+key
	else:
		label_in(pages,"The notebook can pass to a living heir once both relatives have joined the company.",18)
	button_in(frame,"Return to company record",show_dossier.bind(unit))

func claim_family_skill(unit: Dictionary,key: String):
	if not game.Families.claim(game,unit,key):return
	show_family_notebook(unit)
	if not persist_campaign("camp",false):show_notice("The notebook could not be saved. Keep the campaign open and save again at the council.")

func show_battalions(unit: Dictionary,focus_key=""):
	screen="battalions";reset_ui()
	var panel=menu_panel(740)
	label_in(panel,unit.name+" · Battalion command",34,GOLD)
	var list=scrolling_column(panel)
	var current=unit.get("battalion","")
	var first: Button
	for key in game.Battalions.COMPANIES:
		var company=game.Battalions.COMPANIES[key]
		label_in(list,company.name,24,GOLD)
		label_in(list,company.order+" · "+company.brief,17)
		var captain=game.Battalions.captain(game.roster,key)
		var caption="Relieve "+unit.name if key==current else "Take command from "+captain.name if not captain.is_empty() else "Assign to "+unit.name
		var choice=button_in(list,caption,assign_battalion.bind(unit,"" if key==current else key,key))
		choice.name="Battalion_"+key
		if first==null or key==focus_key:first=choice
	button_in(panel,"Return to company record",show_dossier.bind(unit))
	first.grab_focus()

func toggle_reedwing(unit: Dictionary):
	if not game.Flight.toggle(game,unit):return
	show_dossier(unit)
	if not persist_campaign("camp",false):show_notice("Mount choice could not be saved. Retry at the council.")

func assign_battalion(unit: Dictionary,key: String,focus_key: String):
	if not game.Battalions.assign(game,unit,key):return
	show_battalions(unit,focus_key)
	if not persist_campaign("camp",false):show_notice("Command could not be saved. Keep the campaign open and retry at the council.")

func skill_names(unit: Dictionary) -> Array:
	return unit.get("assigned_skills",[]).map(func(key):return game.Skills.BOOK[key].name)

func show_skill_book(unit: Dictionary,focus_skill=""):
	screen="skill_book";reset_ui()
	var panel=menu_panel(760)
	label_in(panel,unit.name+" · Field training",36,GOLD)
	var prepared=unit.get("assigned_skills",[])
	var slots=game.Skills.slots(unit)
	label_in(panel,"%d of %d slots filled"%[prepared.size(),slots]+(" · Second slot at level 10" if slots==1 else ""),20)
	var book=scrolling_column(panel)
	for key in game.Skills.BOOK:
		if not game.Skills.learnable(game,unit,key):continue
		var entry=game.Skills.BOOK[key]
		var assigned=key in prepared
		var army=game.trials.flags.get(key,false)
		label_in(book,entry.name,23,GOLD)
		label_in(book,entry.text+(" Already active for the whole army." if army else ""),17)
		var action=button_in(book,("Remove " if assigned else "Prepare ")+entry.name,change_prepared_skill.bind(unit,key),not assigned and (army or prepared.size()>=slots))
		action.name="Skill_"+key
		if key==focus_skill:action.grab_focus()
	button_in(panel,"Return to company record",show_dossier.bind(unit))

func change_prepared_skill(unit: Dictionary,key: String):
	if not game.Skills.toggle(game,unit,key):return
	show_skill_book(unit,key)
	if not persist_campaign("camp",false):show_notice("Training could not be saved. Keep this campaign open and retry from the council.")

func load_campaign():
	var saved=game.load_game(campaign_save_path())
	if saved=="":show_notice("No readable campaign save was found on this device.");return
	if not score_director.is_playing():
		select_score_theme();score_director.play()
	if saved=="ending":show_ending()
	elif saved=="battle":await resume_saved_battle()
	else:show_camp()

func weapon_family_name(kind: String) -> String:
	return {"sword":"Swords","lance":"Lances","bow":"Bows"}.get(kind,kind.capitalize())

func show_equipment(unit,kind=""):
	if kind.is_empty() or not game.can_wield(unit,kind):kind=unit.weapon
	screen="equipment";reset_ui()
	var panel=menu_panel()
	label_in(panel,"COMPANY ARSENAL",17,GOLD)
	label_in(panel,unit.name+"  /  "+game.class_name_for(unit),40,GOLD)
	if game.trials.flags.convoy:
		button_in(panel,"Supply convoy · %d/%d carried"%[game.Supply.pack(game,unit).size(),game.Supply.CAPACITY],show_convoy.bind(unit))
	else:label_in(panel,"Each recruit may repair one item per chapter. Basic gear has unlimited uses." if game.trials.flags.durability else "Equipment is shared freely. New supplies become available as the campaign advances.",19)
	if unit.has("secondary_weapon"):
		var tabs=HBoxContainer.new();panel.add_child(tabs)
		for family in game.weapon_families(unit):
			var tab=button_in(tabs,weapon_family_name(family),show_equipment.bind(unit,family),family==kind)
			tab.name="WeaponFamily_"+family
	var row=HBoxContainer.new();row.add_theme_constant_override("separation",28);row.size_flags_vertical=Control.SIZE_EXPAND_FILL;panel.add_child(row)
	var summary=scrolling_column(row,250);summary.get_parent().size_flags_horizontal=Control.SIZE_FILL
	var portrait=TextureRect.new();portrait.texture=portraits.get_unit_portrait(unit);portrait.custom_minimum_size=Vector2(230,200)
	portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;summary.add_child(portrait)
	label_in(summary,"EQUIPPED",16,GOLD);weapon_label(summary,unit.weapon,game.item_for(unit).name,25,game.item_for(unit).id)
	label_in(summary,"%s %d   Speed %d\nRange %s"%["Healing" if unit.weapon=="staff" else "Attack",game.healing_power(unit) if unit.weapon=="staff" else game.attack_power(unit),game.attack_speed(unit),game.range_text(unit)],21)
	label_in(summary,"Weight reduces speed. A 4-point speed lead grants a follow-up attack.",17)
	if game.Workshop.tracks_practice(game,kind):
		label_in(summary,game.Workshop.progress_label(unit,kind,game.trials.flags.proficiency),18,GOLD)
		label_in(summary,"Earn one point with each strike, heal or staff invocation." if game.trials.flags.proficiency else "Earn one point with each strike. Arts open at rank D or C.",16)
	if game.trials.flags.forging:
		label_in(summary,"Company ingots · %d"%game.Workshop.ingots(game),18,GOLD).name="ForgeBalance"
		label_in(summary,"One ingot arrives with each new chapter. Smithwork stays with the item.",16)
	var scroll=ScrollContainer.new();scroll.size_flags_horizontal=Control.SIZE_EXPAND_FILL;scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL;row.add_child(scroll)
	var list=VBoxContainer.new();list.size_flags_horizontal=Control.SIZE_EXPAND_FILL;list.add_theme_constant_override("separation",12);scroll.add_child(list)
	var catalog=game.equipment.filter(func(item):return item.kind==kind)
	if game.trials.release_rules and kind=="staff":
		catalog=catalog.filter(func(item):return game.StaffArts.in_release_catalog(item) or game.Supply.owns(game,unit,item.id))
		catalog.sort_custom(func(a,b):return game.equipment_unlock(a)<game.equipment_unlock(b))
	for stock_item in catalog:
		var item=game.Workshop.adjusted(game,unit,stock_item)
		var card=PanelContainer.new();list.add_child(card)
		var details=VBoxContainer.new();details.add_theme_constant_override("separation",5);card.add_child(details)
		weapon_label(details,item.kind,item.name,26,item.id);label_in(details,item.description,17)
		if item.get("exposing",false) and game.trials.flags.exposing_strikes:
			label_in(details,"A damaging initiating hit leaves the target’s defense open for the next exchange.",16,GOLD)
		if game.Conditions.heavy_weapon(game,item):
			label_in(details,"After initiating · DEF and RES −%d until your next phase."%game.Conditions.RECOVERY_DEFENSE,16,GOLD)
		if game.trials.flags.consecutive and item.get("consecutive",false):label_in(details,"Strikes twice before a counter when initiating.",17,GOLD)
		var cast_cost=game.casting_cost(item)
		if cast_cost>0:label_in(details,"−%d HP per cast"%cast_cost,17,GOLD)
		if item.get("combat_art","")=="drive_back" and game.trials.flags.combat_arts:
			label_in(details,"Drive Back · Spend 4 HP to shove a surviving foe one tile on a damaging hit.",17,GOLD)
		if item.get("combat_art","")=="disarm" and game.trials.flags.disarming_blows:
			label_in(details,"Disarming Blow · Spend 4 HP to disable a surviving foe’s physical weapon until their phase ends.",17,GOLD)
		if item.get("combat_art","")=="pinning_shot" and game.trials.flags.combat_arts:
			label_in(details,"Pinning Shot · Spend 4 HP to hold a surviving grounded foe in place through enemy phase.",17,GOLD)
		var invocation=game.StaffArts.item_art(game,item.id)
		if not invocation.is_empty():label_in(details,"Field invocation · "+invocation,17,GOLD)
		if game.trials.flags.durability:
			label_in(details,game.Wear.description(game,unit,item),17,GOLD)
			if game.Wear.can_repair(game,unit,item):
				button_in(details,"Repair "+item.name,func():
					if game.Wear.repair(game,unit,item):
						persist_campaign("camp");show_equipment(unit,kind))
		if item.has("effective_against"):label_in(details,"Triple weapon might against "+", ".join(item.effective_against)+" foes.",17,GOLD)
		var reach=str(int(item.min_range)) if item.min_range==item.max_range else "%d–%d"%[item.min_range,item.max_range]
		if item.kind=="staff":label_in(details,"Heal %d   Weight %d   Range %s"%[int(item.heal)+game.promotion_bonus(unit,"heal"),item.weight,reach],18)
		else:label_in(details,"Might %d   Hit %+d   Crit +%d   Weight %d   Range %s"%[item.might,item.hit,item.crit,item.weight,reach],18)
		var locked=not game.equipment_available(unit,item);var equipped=unit.item==item.id
		var trained=game.Workshop.trained(game,unit,item)
		var grade=game.Workshop.GRADES[game.Workshop.requirement(item)]
		if game.trials.flags.proficiency:label_in(details,"Weapon rank "+grade,16,GOLD)
		if game.trials.flags.forging and not locked and trained:
			var level=game.Workshop.tier(unit,item)
			if level<game.Workshop.MAX_FORGE:
				var forge=button_in(details,"Forge +%d · %d ingot%s"%[level+1,level+1,"" if level==0 else "s"],func():
					if game.Workshop.forge(game,unit,item.id):persist_campaign("camp");show_equipment(unit,kind)
				,not game.Workshop.can_forge(game,unit,item))
				forge.name="Forge_"+item.id
				forge.tooltip_text="+1 healing per tier." if item.kind=="staff" else "+1 might and +2 hit per tier."
			else:label_in(details,"Fully forged",16,GOLD)
		if not equipped:
			var comparison=label_in(details,EquipmentComparison.preview(game,unit,item).text,18)
			comparison.name="EquipmentComparison_"+item.id
		var label="Legacy purchase required" if game.trials.legacy_only(item.id) else "Available in chapter %d"%(game.equipment_unlock(item)+1)
		if game.trials.flags.convoy and game.item_accessible(item):label="Collect from the convoy" if game.Supply.available(game).any(func(choice):return choice.copy.id==item.id) else "Issued to the company"
		var action_label="Equipped" if equipped else label if locked else "Requires rank "+grade if not trained else "Equip"
		var broken=game.trials.flags.durability and game.Wear.remaining(game,unit,item)==0
		button_in(details,"Needs repair" if broken else action_label,func():
			if game.equip(unit,item.id):show_equipment(unit);persist_campaign("camp")
		,locked or not trained or equipped or broken).name="Equip_"+item.id
	button_in(panel,"Return to company record",func():show_dossier(unit))
	button_in(panel,"Return to war council",show_camp)

func show_convoy(unit: Dictionary):
	screen="convoy";reset_ui()
	var frame=menu_panel(760)
	label_in(frame,"Supply convoy",34,GOLD)
	var list=scrolling_column(frame)
	var pack=game.Supply.pack(game,unit)
	label_in(list,"%s’s pack · %d/%d"%[unit.name,pack.size(),game.Supply.CAPACITY],24,GOLD)
	label_in(list,"Any recruit can carry supplies. Equipping a weapon requires a matching class.",17)
	for id in pack:
		var copy=game.Supply.record(unit,id)
		button_in(list,"Deposit "+game.Supply.item_label(game,copy),func():
			if game.Supply.deposit(game,unit,id):
				persist_campaign("camp")
				show_convoy(unit))
	label_in(list,"Company stock",24,GOLD)
	var stock=game.Supply.available(game)
	if stock.is_empty():label_in(list,"All available supplies have been issued.",18)
	for choice in stock:
		var preview=game.Supply.combine_preview(game,unit,choice.slot,choice.copy)
		if not preview.is_empty():
			var action=button_in(list,"Combine "+game.Supply.item_label(game,choice.copy),
				show_supply_combination.bind(unit,choice.slot,choice.copy.duplicate(true),preview))
			action.name="CombineStock_%d"%choice.slot
			continue
		var caption="Withdraw "+game.Supply.item_label(game,choice.copy)
		button_in(list,caption,func():
			if game.Supply.withdraw(game,unit,choice.slot,choice.copy):
				persist_campaign("camp")
				show_convoy(unit)
		,pack.size()>=game.Supply.CAPACITY or choice.copy.id in pack)
	button_in(frame,"Return to arsenal",show_equipment.bind(unit))

func show_supply_combination(unit: Dictionary,slot: int,donor: Dictionary,preview: Dictionary):
	if game.Supply.combine_preview(game,unit,slot,donor)!=preview:
		show_convoy(unit);return
	screen="convoy_combination";reset_ui()
	var panel=menu_panel(640,false,350)
	var item=game.Supply.stock_item(game,donor.id)
	label_in(panel,"Combine supplies",33,GOLD)
	weapon_label(panel,item.kind,game.Supply.item_label(game,game.Supply.record(unit,donor.id)),24,item.id)
	label_in(panel,"%s’s copy · %d uses\nConvoy spare · %d uses"%[unit.name,preview.carried,preview.spare],19)
	label_in(panel,"After combining · %d/%d uses"%[preview.result,preview.capacity],25,GOLD)
	var note="The spare is consumed. Any smithwork on the carried copy stays."
	if preview.surplus>0:note+=" %d extra use%s will be lost."%[preview.surplus,"" if preview.surplus==1 else "s"]
	label_in(panel,note,17)
	var confirm=button_in(panel,"Consume spare and combine",func():
		if game.Supply.combine(game,unit,slot,donor,preview):
			persist_campaign("camp")
		show_convoy(unit))
	confirm.name="ConfirmSupplyCombination"
	InterfaceSkin.primary(confirm)
	button_in(panel,"Return to convoy",show_convoy.bind(unit)).grab_focus()

func make_preview_fighter(unit,position,model_choice: String) -> Dictionary:
	if model_choice=="current":return {"actor":fighters.build(stage,model_identity(unit),position),"available":true}
	if model_choice=="revised":
		var visual=model_identity(unit)
		for builder in [revised_enemies,debug_vanguard,debug_duelists,debug_caster,debug_warden,debug_corsair,debug_ranger,debug_knight,debug_rider]:
			var actor=builder.build(stage,visual,position,true)
			if actor!=null:return {"actor":actor,"available":true}
		return {"actor":fighters.build(stage,visual,position),"available":false}
	return {"actor":make_fighter(unit,position),"available":true}

func prepare_stage_preview(context: Dictionary):
	for child in stage.get_children():stage.remove_child(child);child.queue_free()
	world.hide();pieces.hide();markers.hide();stage.process_mode=Node.PROCESS_MODE_INHERIT;stage.show()
	battle_lighting(context.environment,true,context.get("field_setting",""),context.get("lighting"),
		context.get("harbor_mist",false),context.get("scheduled_rain",false),context.get("nightfall"))
	scenery.battle_landscape(stage,Vector3(35,0,0),context)

func show_model_view(unit,on_close=Callable(),model_spec: Dictionary={},model_choice="",editor_context: Dictionary={},on_foot_override=null):
	screen="model";preview_unit=unit;preview_return=on_close;reset_ui()
	var context={"environment":game.info().get("environment","village")}.merged(editor_context,true)
	prepare_stage_preview(context)
	if context.has("terrain"):field_audio.select(FieldAudio.location_track(context))
	var equipped_item=editor_context.get("item",game.item_for(unit))
	var actor_data=unit.duplicate(true)
	if model_spec.has("study_enemy_class"):actor_data.team="enemy"
	elif not model_spec.is_empty():actor_data.team="player"
	else:actor_data.team=unit.get("team","player")
	if unit.get("wing_mount",false) and unit in game.roster:
		game.Flight.deploy(game,actor_data,true)
	var can_preview_stance=model_spec.is_empty() and unit.get("job","")=="Rider" and not unit.get("wing_mount",false) and not unit.get("airborne",false)
	if can_preview_stance and on_foot_override!=null:
		if on_foot_override:actor_data.dismounted=true
		else:actor_data.erase("dismounted")
		actor_data.erase("dismounted_indoors")
	var on_foot=actor_data.get("dismounted",false)
	var preview_available=true
	if model_spec.is_empty():
		var built=make_preview_fighter(actor_data,Vector3(35,0,0),model_choice);preview_actor=built.actor;preview_available=built.available
	else:
		var library=preload("res://scripts/combat_models.gd").new("")
		library.catalog={"characters":{unit.id:model_spec}}
		preview_actor=library.build(stage,actor_data,Vector3(35,0,0),model_spec.get("portrait_art",false))
		if preview_actor==null:
			close_model_view();show_notice("The model study could not load.");return
	preview_actor.rotation.y=PI-.35
	scenery.light_model_preview(stage,preview_actor)
	var panel=menu_panel(310,true)
	var from_editor=not editor_context.is_empty()
	var heading="CAMPAIGN EDITOR / MODEL" if from_editor else "DEBUG / MODEL STUDY" if not model_spec.is_empty() else "TRAINING / OUTFIT PREVIEW" if preview_return.is_valid() else "COMPANY / PREVIEW"
	label_in(panel,heading,15,GOLD);label_in(panel,unit.name,38)
	if model_spec.is_empty():
		var artwork=HBoxContainer.new();artwork.add_theme_constant_override("separation",12);panel.add_child(artwork)
		var portrait=TextureRect.new();portrait.texture=portraits.get_unit_portrait(unit)
		var compact_portrait=108 if can_preview_stance else 150
		var size_portrait=func():portrait.custom_minimum_size.y=compact_portrait if ui.size.y<760 else 220
		ui.resized.connect(size_portrait);size_portrait.call()
		portrait.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;artwork.add_child(portrait)
		var swatch=VBoxContainer.new();swatch.size_flags_vertical=Control.SIZE_SHRINK_CENTER
		swatch.add_theme_constant_override("separation",4);artwork.add_child(swatch)
		var sprite_preview=PreviewMapSprite.new();sprite_preview.name="PreviewMapSprite";sprite_preview.configure(map_catalog,actor_data);swatch.add_child(sprite_preview)
		label_in(swatch,"Map sprite",15,GOLD).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	else:
		var identity_hint="Original enemy face, class headgear, colors and imperial cloak." if model_spec.has("study_enemy_class") else "Imported body with the recruit’s original face, hair, expressions and colors."
		if model_spec.has("study_commander"):identity_hint="Commander study: original face, armor colors and insignia."
		if model_spec.has("study_id") and model_spec.get("portrait_art",false):identity_hint="The portrait-fitted outfit used in combat, with the selected weapon and class animations."
		label_in(panel,identity_hint if model_spec.get("styled",false) else "Quaternius source rig with Poem equipment. Campaign characters are unchanged.",17)
	var fitted_outfit=model_spec.get("portrait_art",false)
	if model_spec.has("supported_items") and model_spec.has("study_id"):
		var equipment_choice=OptionButton.new();equipment_choice.name="StudyEquipment";equipment_choice.custom_minimum_size.y=42
		for item_id in model_spec.supported_items:
			var item=game.equipment.filter(func(value):return value.id==item_id)[0]
			equipment_choice.add_item(item.name);equipment_choice.set_item_metadata(equipment_choice.item_count-1,item.id)
			if unit.item==item.id:equipment_choice.select(equipment_choice.item_count-1)
		panel.add_child(equipment_choice)
		equipment_choice.item_selected.connect(func(index):
			switch_study_appearance(model_spec.study_id,equipment_choice.get_item_metadata(index),model_spec.get("styled",false),fitted_outfit,equipment_choice))
	else:label_in(panel,game.class_name_for(unit)+" · "+equipped_item.name,21)
	if model_spec.has("study_id"):
		var styles=HBoxContainer.new();styles.add_theme_constant_override("separation",8);panel.add_child(styles)
		var styled=CheckButton.new();styled.name="StudyStyle";styled.text="Character styling";styled.button_pressed=model_spec.get("styled",false);styles.add_child(styled)
		styled.toggled.connect(func(value):
			switch_study_appearance(model_spec.study_id,unit.item,value,fitted_outfit and value,styled))
		if model_spec.has("study_enemy_class"):
			var fit=CheckButton.new();fit.name="StudyFittedOutfit";fit.text="Fitted outfit";fit.button_pressed=fitted_outfit
			fit.tooltip_text="Inspect this enemy class’s portrait-fitted combat model."
			styles.add_child(fit);interface_audio.watch(fit)
			fit.toggled.connect(func(value):switch_study_appearance(model_spec.study_id,unit.item,true,value,fit))
	var spacer=Control.new();spacer.size_flags_vertical=Control.SIZE_EXPAND_FILL;panel.add_child(spacer)
	var model_choice_control: OptionButton
	var stance_choice: OptionButton
	if model_spec.is_empty():
		model_choice_control=OptionButton.new();model_choice_control.name="PreviewModels";model_choice_control.custom_minimum_size.y=42
		model_choice_control.tooltip_text="Only changes this preview. Campaign appearance and Debug choices stay as they are."
		for entry in [["Use current settings",""],["Original models","current"],["Revised models","revised"]]:
			model_choice_control.add_item(entry[0]);model_choice_control.set_item_metadata(model_choice_control.item_count-1,entry[1])
			if entry[1]==model_choice:model_choice_control.select(model_choice_control.item_count-1)
		panel.add_child(model_choice_control);interface_audio.watch(model_choice_control)
		if not preview_available:label_in(panel,"Revised preview unavailable for this outfit.",15,GOLD)
	if can_preview_stance:
		stance_choice=OptionButton.new();stance_choice.name="PreviewStance";stance_choice.custom_minimum_size.y=42
		stance_choice.tooltip_text="Compare mounted and on-foot poses in this preview."
		stance_choice.add_item("Mounted");stance_choice.add_item("On foot")
		stance_choice.select(1 if on_foot else 0)
		panel.add_child(stance_choice);interface_audio.watch(stance_choice)
	var turns=HBoxContainer.new();panel.add_child(turns)
	button_in(turns,"Turn left",func():preview_actor.rotation.y-=PI/6).size_flags_horizontal=Control.SIZE_EXPAND_FILL
	button_in(turns,"Turn right",func():preview_actor.rotation.y+=PI/6).size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var action_row=HBoxContainer.new();action_row.add_theme_constant_override("separation",8);panel.add_child(action_row)
	var action_label=label_in(action_row,"Preview action",15,GOLD)
	action_label.size_flags_horizontal=Control.SIZE_EXPAND_FILL;action_label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	var close_up=CheckButton.new();close_up.name="PreviewCloseUp";close_up.text="Close-up"
	close_up.add_theme_font_size_override("font_size",16)
	close_up.tooltip_text="Inspect the face and upper costume. Playing an action restores the full view."
	action_row.add_child(close_up);interface_audio.watch(close_up)
	var actions=[["Ready","idle"],["Attack preparation","windup"],["Critical preparation","critical_windup"],["Attack","strike"],["Recovery","recover"]]
	if unit.weapon=="magic":actions=[["Ready","idle"],["Casting preparation","windup"],["Critical preparation","critical_windup"],["Cast","strike"],["Recovery","recover"]]
	if unit.weapon=="staff":actions=[["Ready","idle"],["Healing preparation","cast_windup"],["Heal","cast"]]
	if preview_actor is ImportedFighter and preview_actor.has_ward_motion():actions.append(["Ward","cast_ward"])
	if preview_actor is ImportedFighter and preview_actor.has_gather_motion():actions.append(["Gather light","cast_group"])
	var equipped_cast: String=ImportedFighter.CharterStaff.EQUIPPED_CASTS.get(unit.get("item",""),"")
	if preview_actor is ImportedFighter and not equipped_cast.is_empty() and preview_actor.player.has_animation(equipped_cast):
		var invocation=game.StaffArts.preview_name(unit.item)
		actions.append([invocation,"cast_equipped"])
	if unit.weapon in ["sword","axe","lance","bow","magic"] and (not preview_actor is ImportedFighter or preview_actor.poses.has("critical_strike")):actions.insert(4,["Critical cast" if unit.weapon=="magic" else "Critical shot" if unit.weapon=="bow" else "Critical attack","critical_strike"])
	if preview_actor is ImportedFighter and preview_actor.poses.has("nock"):actions.insert(5,["Nock and shoot","nock"])
	if preview_actor is ImportedFighter and preview_actor.poses.has("critical_edge_release"):
		actions.append_array([["Lamplight cast","edge_release"],["Critical Lamplight cast","critical_edge_release"]])
	if unit.weapon in ["lance","axe"] and int(equipped_item.max_range)>1:actions.append_array([["Throw preparation","throw_windup"],["Critical throw preparation","critical_throw_windup"],["Throw","throw"],["Critical throw","critical_throw"],["Throw recovery","throw_recover"]])
	actions.insert(1,["Run / trot","advance"])
	actions.append_array([["Guard","guard"],["Hit reaction","hit"],["Critical reaction","critical_hit"],["Defeated","down"],["Revival","revive"],["Finishing flourish","victory_flourish"],["Finish","victory"]])
	if preview_actor is ImportedFighter:actions=actions.filter(func(entry):return entry[1]!="victory_flourish" or preview_actor.poses.has(entry[1]))
	if not model_spec.is_empty():
		actions=actions.filter(func(entry):return preview_actor.poses.has(entry[1]) or entry[1] in ["revive","cast_ward","cast_group","cast_equipped"] or (model_spec.get("styled",false) and entry[1] in ["critical_windup","critical_hit"]))
	if not model_spec.is_empty() or (preview_actor is ImportedFighter and preview_actor.poses.has("evade_recover")):
		actions.append(["Evasion","evade"])
	var choice=OptionButton.new();choice.name="PreviewAction";choice.custom_minimum_size.y=42
	for entry in actions:
		choice.add_item(entry[0]);choice.set_item_metadata(choice.item_count-1,entry[1])
	panel.add_child(choice)
	var action_player=preload("res://scripts/preview_action.gd").new();action_player.name="PreviewActionPlayer";stage.add_child(action_player);action_player.configure(preview_actor,equipped_cast)
	var framing=PreviewCamera.new();framing.name="PreviewCamera";stage.add_child(framing)
	var play_action=func(action: String):
		if action!="idle" and close_up.button_pressed:
			close_up.set_pressed_no_signal(false)
			framing.set_close_up(false)
		action_player.play(action)
	choice.item_selected.connect(func(index):play_action.call(str(choice.get_item_metadata(index))))
	close_up.toggled.connect(func(enabled):
		if enabled and action_player.selected_action!="idle":
			choice.select(0)
			action_player.play("idle")
		framing.set_close_up(enabled))
	if not model_spec.is_empty() and (preview_actor.contact!=null or model_spec.get("aim_targets",false)):
		var contact_target=preload("res://scripts/model_contact_target.gd").new();preview_actor.add_child(contact_target);contact_target.configure(preview_actor,preview_unit.get("item",""))
		var target_choice=OptionButton.new();target_choice.name="StudyTarget";target_choice.custom_minimum_size.y=42
		for text in ["Target: none","Target: standing ally" if unit.weapon=="staff" else "Target: standing foe","Target: mounted ally" if unit.weapon=="staff" else "Target: mounted foe"]:target_choice.add_item(text)
		panel.add_child(target_choice)
		target_choice.item_selected.connect(func(index):
			contact_target.choose(index)
			var action=str(choice.get_item_metadata(choice.selected))
			if unit.weapon=="staff":
				if action not in ["cast","cast_windup"]:action="cast"
			elif not action.contains("throw") and action!="critical_strike":action="strike"
			for at in range(choice.item_count):
				if choice.get_item_metadata(at)==action:choice.select(at);break
			play_action.call(action))
	button_in(panel,"Play again",func():play_action.call(str(choice.get_item_metadata(choice.selected))))
	var return_label="Return to editor [Esc]" if from_editor else "Return to debug tools [Esc]" if not model_spec.is_empty() else "Return to training [Esc]" if preview_return.is_valid() else "Return to record [Esc]"
	button_in(panel,return_label,close_model_view)
	framing.configure(preview_actor,camera,panel.get_parent(),actions.map(func(entry):return entry[1]))
	framing.add_hint(ui)
	if model_choice_control!=null:
		var replace_preview=func(next_model: String,next_on_foot: bool,control: Control):
			var yaw=preview_actor.rotation.y;var zoom=framing.zoom
			var focus_name=str(control.name) if control.has_focus() else ""
			var inspecting=framing.close_up
			var action=str(choice.get_item_metadata(choice.selected))
			show_model_view(unit,on_close,{},next_model,editor_context,next_on_foot)
			preview_actor.rotation.y=yaw
			var next_camera=stage.get_node("PreviewCamera");next_camera.close_up=inspecting;next_camera.zoom=zoom;next_camera.reframe()
			ui.find_child("PreviewCloseUp",true,false).set_pressed_no_signal(inspecting)
			var next_choice=ui.find_child("PreviewAction",true,false)
			for at in range(next_choice.item_count):
				if next_choice.get_item_metadata(at)==action:
					next_choice.select(at);stage.get_node("PreviewActionPlayer").play(action);break
			if not focus_name.is_empty():ui.find_child(focus_name,true,false).grab_focus()
		model_choice_control.item_selected.connect(func(index):
			replace_preview.call(str(model_choice_control.get_item_metadata(index)),on_foot,model_choice_control))
		if stance_choice!=null:
			stance_choice.item_selected.connect(func(index):replace_preview.call(model_choice,index==1,stance_choice))

func switch_study_appearance(study: String,item: String,styled: bool,fitted: bool,control: Control):
	var facing=preview_actor.rotation.y
	var framing=stage.get_node("PreviewCamera")
	var zoom=framing.zoom
	var close_up=framing.close_up
	var action=stage.get_node("PreviewActionPlayer").selected_action
	var focus_name=str(control.name) if control.has_focus() else ""
	show_source_model_view(study,item,styled,fitted)
	if screen!="model":return
	preview_actor.rotation.y=facing
	var next_camera=stage.get_node("PreviewCamera")
	next_camera.close_up=close_up;next_camera.zoom=zoom;next_camera.reframe()
	ui.find_child("PreviewCloseUp",true,false).set_pressed_no_signal(close_up)
	var choices=ui.find_child("PreviewAction",true,false)
	for index in choices.item_count:
		if choices.get_item_metadata(index)!=action:continue
		choices.select(index);stage.get_node("PreviewActionPlayer").play(action);break
	if not focus_name.is_empty():ui.find_child(focus_name,true,false).grab_focus()

func show_source_model_view(gender: String,item="",styled=false,fitted=false):
	if not debug_session.active:return
	var studies=JSON.parse_string(FileAccess.get_file_as_string("res://data/model_studies.json"))
	if not studies.has(gender):return
	if item.is_empty():item=studies[gender].supported_items[0]
	if item not in studies[gender].supported_items:return
	var unit=game.roster.filter(func(value):return value.id==studies[gender].study_character)[0].duplicate(true)
	if studies[gender].has("study_enemy_class"):
		unit.id="study_"+gender;unit.name=studies[gender].study_title;unit.job=studies[gender].study_enemy_class;unit.team="enemy"
		if fitted:studies[gender].portrait_art=true;styled=true
	unit.name=(unit.name+" · study") if styled else studies[gender].study_title;unit.item=item;unit.promotion=""
	studies[gender].styled=styled
	if styled:studies[gender].appearance="Identity"
	var return_to=options_return
	show_model_view(unit,func():show_debug_tools(return_to),studies[gender])

func show_commander_model_view(chapter: int):
	if not debug_session.active or chapter<0 or chapter>=game.content.chapters.size():return
	var study_rules=Rules.new(game.content);study_rules.chapter=chapter;study_rules.start_battle()
	var bosses=study_rules.living("enemy").filter(func(value):return value.get("boss",false))
	if bosses.is_empty():show_notice("This chapter has no commander to preview.");return
	var unit=bosses[0]
	var builder=revised_enemies.builder(unit,true)
	var spec=builder.catalog.enemy_classes.get(unit.job,{}).duplicate(true)
	if spec.is_empty() or unit.item not in spec.supported_items:
		show_notice("No fitted rig is available for this commander’s equipment.");return
	spec.portrait_art=Commanders.charter_portraits.get(unit.name,{}).has("appearance") or Commanders.profile(unit).get("fitted_study",false)
	spec.erase("study_id");spec.styled=true;spec.study_commander=chapter
	var return_to=options_return
	show_model_view(unit,func():show_debug_tools(return_to),spec)

func close_model_view():
	var return_action=preview_return;preview_return=Callable()
	make_map()
	if return_action.is_valid():return_action.call()
	else:show_dossier(preview_unit)

func show_progress(before: Dictionary,bonds_before=null,participant=""):
	var changes=game.progress_since(before)
	var grades=PackedStringArray()
	if game.trials.flags.proficiency or game.trials.flags.art_training:
		for unit in game.living("player"):
			var rank=game.Workshop.rank(unit)
			var old_rank=before.get(unit.id,{}).get("weapon_rank",rank)
			if old_rank>=rank:continue
			var art=game.CombatArts.for_unit(game,unit)
			var required_rank=game.CombatArts.required_rank(game,unit,art)
			if old_rank<required_rank and rank>=required_rank:grades.append("%s learned %s."%[unit.name,art.name])
			else:grades.append("%s reached %s rank %s."%[unit.name,unit.weapon,game.Workshop.GRADES[rank]])
	if not grades.is_empty():show_notice(" ".join(grades))
	var bond={}
	if bonds_before is Dictionary:
		for gained in game.supports.gains_since(bonds_before):
			var entry=game.supports.entry_for(gained.id)
			if participant in gained.members and game.bond_available(entry):
				bond=gained;bond.names=[]
				for id in gained.members:bond.names.append(game.roster.filter(func(unit):return unit.id==id)[0].name)
				bond.ready=game.supports.can_read(gained.id,game.chapter)
	# At the level cap, cooperation can still advance even without experience.
	if not bond.is_empty() and changes.is_empty() and before.has(participant):
		var recruits=game.living("player").filter(func(unit):return unit.id==participant)
		if not recruits.is_empty():changes.append({"unit":recruits[0],"xp_gain":0,"before":before[participant],"gains":{}})
	for change in changes:
		if not bond.is_empty() and change.unit.id==participant:change.bond=bond
		reward_skip=false
		reward_panel=ProgressReward.new()
		reward_panel.configure(ui,change,portraits.get_unit_dialogue_portrait(change.unit),game.class_name_for(change.unit),game.MAX_LEVEL,profiles.get(change.unit.id,{}).get("growth_quote",""))
		interface_audio.watch_navigation(reward_panel.close_button)
		reward_panel.continue_requested.connect(func():interface_audio.cue("confirm"))
		reward_panel.begin(func():play_sfx("levelup"))
		var elapsed=0.0
		while elapsed<(3.0 if reward_panel.leveled else .8) and not reward_skip and not reward_panel.requested_close:
			await get_tree().process_frame;elapsed+=get_process_delta_time()
		reward_panel.queue_free();reward_panel=null

func show_save_transfer(return_screen: String):
	if return_screen=="result" and (busy or screen!="result"):return
	if return_screen=="battle":
		if busy or game.phase!="player":return
		cancel_selection()
	screen="save_transfer";transfer_return=return_screen;reset_ui()
	if return_screen=="title":title_backdrop()
	var panel=menu_panel()
	label_in(panel,"LOCAL SAVE TRANSFER",36,GOLD)
	var instructions="Paste a starter code or open an experiment report to load a position into the temporary Debug campaign." if debug_session.active else "Move your campaign between browsers or the desktop app. Copy the code below, then paste it into this screen on the other build."
	label_in(panel,instructions,21).name="TransferInstructions"
	var backup="Import replaces the save for the code’s chronicle. Copy a backup of that chronicle first."
	if return_screen!="title" or debug_session.active:backup="Import replaces the current save in this slot. Copy its code first to keep a separate backup."
	label_in(panel,backup+" Poem reads save codes locally.",17).name="TransferBackupHint"
	transfer_text=TextEdit.new();transfer_text.name="SaveCode";transfer_text.size_flags_vertical=Control.SIZE_EXPAND_FILL
	transfer_text.custom_minimum_size.y=160
	transfer_text.wrap_mode=TextEdit.LINE_WRAPPING_BOUNDARY;transfer_text.add_theme_font_size_override("font_size",14);panel.add_child(transfer_text)
	transfer_text.text=game.export_code("battle" if return_screen=="result" else return_screen) if return_screen in ["camp","battle","result"] else game.export_saved_code(campaign_save_path())
	transfer_text.placeholder_text="Paste a POEM1: save code here."
	var code_actions=HBoxContainer.new();code_actions.add_theme_constant_override("separation",10);panel.add_child(code_actions)
	button_in(code_actions,"Copy code",func():DisplayServer.clipboard_set(transfer_text.text);show_notice("Save code copied. Keep it in a local text file or paste it into another build.")).size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var open_file=button_in(code_actions,"Open code file",open_save_code_file)
	open_file.name="OpenSaveCodeFile";open_file.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	if debug_session.active:open_file.tooltip_text="Open a save code or an experiment report."
	if OS.has_feature("web"):button_in(code_actions,"Open browser copy / paste",open_browser_transfer).size_flags_horizontal=Control.SIZE_EXPAND_FILL
	else:button_in(code_actions,"Select all text",func():transfer_text.grab_focus();transfer_text.select_all()).size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var actions=HBoxContainer.new();actions.add_theme_constant_override("separation",10);panel.add_child(actions)
	button_in(actions,"Import pasted code",import_pasted_save).size_flags_horizontal=Control.SIZE_EXPAND_FILL
	button_in(actions,"Return [Esc]",close_save_transfer).size_flags_horizontal=Control.SIZE_EXPAND_FILL

func open_save_code_file():
	var field=transfer_text
	var reports_allowed=debug_session.active
	var limit=MAX_DEBUG_REPORT_FILE_BYTES if reports_allowed else Rules.MAX_SAVE_CODE_LENGTH
	if OS.has_feature("web"):
		JavaScriptBridge.eval(FileAccess.get_file_as_string("res://scripts/web_campaign_files.js"),true)
		var bridge=JavaScriptBridge.get_interface("poemCampaignFiles")
		if bridge==null:show_notice("The browser file picker is unavailable.");return
		if not field.has_meta("browser_file_picker"):
			field.set_meta("browser_file_picker",true)
			field.tree_exited.connect(func():bridge.cancel(),CONNECT_ONE_SHOT)
		browser_save_file_callback=JavaScriptBridge.create_callback(func(arguments):
			if not is_instance_valid(field) or field!=transfer_text or screen!="save_transfer" or arguments.size()!=2:return
			if str(arguments[0]).is_empty():insert_save_code_file(str(arguments[1]),field)
			else:show_notice(str(arguments[0])))
		var types=".txt,text/plain,.json,application/json" if reports_allowed else ".txt,text/plain"
		bridge.open(limit,browser_save_file_callback,types,false,true)
		return
	var picker=FileDialog.new();picker.name="SaveCodeFilePicker"
	picker.title="Open a save code file";picker.access=FileDialog.ACCESS_FILESYSTEM
	picker.file_mode=FileDialog.FILE_MODE_OPEN_FILE
	if reports_allowed:picker.add_filter("*.txt, *.json","Poem save codes and reports")
	else:picker.add_filter("*.txt","Poem save codes")
	ui.add_child(picker);picker.canceled.connect(picker.queue_free)
	picker.file_selected.connect(func(path):
		picker.queue_free()
		var file=FileAccess.open(path,FileAccess.READ)
		if file==null:show_notice("Could not read the save code file.");return
		if file.get_length()>limit:
			file.close();show_notice("This save code file is too large.");return
		var raw=file.get_as_text();file.close()
		insert_save_code_file(raw,field))
	picker.popup_centered_ratio(.72)

func insert_save_code_file(raw: String,field: TextEdit):
	if not is_instance_valid(field) or field!=transfer_text or screen!="save_transfer":return
	var code=raw.trim_prefix("\uFEFF").strip_edges()
	if code.is_empty():show_notice("This save code file is empty.");return
	if code.begins_with("{"):
		if not debug_session.active:show_notice("Enable Debug mode to open an experiment report.");return
		var parser=JSON.new()
		if parser.parse(code)!=OK or not parser.data is Dictionary:
			show_notice("This file does not contain a readable experiment report.");return
		var record=parser.data
		var candidate=record.get("save_code")
		if record.get("debug")!=true or record.get("report_version")!=2 or not candidate is String or not candidate.begins_with("POEM1:"):
			show_notice("This report does not contain a Poem save code.");return
		code=candidate
	elif raw.length()>Rules.MAX_SAVE_CODE_LENGTH:
		show_notice("This save code file is too large.");return
	if code.length()>Rules.MAX_SAVE_CODE_LENGTH:show_notice("This save code is too large.");return
	field.text=code;field.grab_focus()
	show_notice("Save code loaded. Choose Import pasted code to use it.")

func import_pasted_save():
	var data=game.decode_save_code(transfer_text.text)
	var campaign_id=data.get("campaign_id","")
	var receiving=game
	var compiled={}
	if campaign_id is String and campaign_id!=game.content.get("authoring_signature","") and campaign_id not in game.content.get("prior_charter_signatures",[]) and game.has_save_header(data):
		if campaign_id.is_empty():
			show_notice("This code belongs to Poem’s main campaign. Open Transfer a local save from the title screen.",7.0)
			return
		if campaign_id.length()==64 and campaign_id.is_valid_hex_number():
			if transfer_return=="title" and not debug_session.active:
				for edition in title_chronicles().values():
					if campaign_id in ([edition.content.authoring_signature,edition.content.get("previous_chronicle",{}).get("signature","")]+edition.content.get("prior_charter_signatures",[])):
						compiled=edition;break
			if compiled.is_empty():
				show_notice("This code belongs to a different campaign. Open the matching draft or war table, then import from its war council.",7.0)
				return
			receiving=Rules.new(compiled.content)
	if not receiving.valid_save(data):show_notice("This code is incomplete or invalid. Your campaign has not changed.");return
	if not debug_session.active:
		var destination=campaign_save_path() if receiving==game else title_campaign_path(compiled)
		if not receiving.permits_committed_transfer(data,receiving.read_saved_data(destination)):
			show_notice("This code predates your committed progress or omits permanent losses.");return
	var saved=receiving.restore_save(data)
	if saved=="":show_notice("This code is incomplete or invalid. Your campaign has not changed.");return
	if receiving!=game:enter_campaign_preview(receiving,compiled.story,title_campaign_path(compiled),"title")
	var persisted=persist_campaign(saved,false,"import")
	if not score_director.is_playing():
		select_score_theme();score_director.play()
	if saved=="ending":show_ending()
	elif saved=="battle":await resume_saved_battle()
	else:show_camp()
	show_notice("Campaign imported and saved on this device." if persisted else "Campaign imported, but this device could not write the save.")

func open_browser_transfer():
	if not OS.has_feature("web"):return
	JavaScriptBridge.eval(FileAccess.get_file_as_string("res://scripts/web_save_transfer.js"),true)
	if browser_transfer_callback==null:
		browser_transfer_callback=JavaScriptBridge.create_callback(func(arguments):
			if screen=="save_transfer" and is_instance_valid(transfer_text) and arguments.size()>0:transfer_text.text=str(arguments[0])
		)
	var bridge=JavaScriptBridge.get_interface("poemSaveTransfer")
	bridge.open(transfer_text.text,browser_transfer_callback)

func show_promotions(unit):
	screen="promotions";reset_ui()
	var panel=menu_panel()
	label_in(panel,"ADVANCED TRAINING",17,GOLD)
	label_in(panel,unit.name+"  /  "+game.class_name_for(unit),40,GOLD)
	label_in(panel,"Choose one path at level 10. The choice is permanent; level, experience and equipment are retained.",19)
	var limited=game.trials.flags.limited_promotions
	var seals=game.training_seals_remaining() if limited else 0
	if limited:label_in(panel,"Training seals held · %d   /   Each promotion spends one"%seals,17,GOLD).name="TrainingSealStock"
	var row=HBoxContainer.new();row.add_theme_constant_override("separation",28);row.size_flags_vertical=Control.SIZE_EXPAND_FILL;panel.add_child(row)
	var portrait=TextureRect.new();portrait.texture=portraits.get_unit_portrait(unit)
	var size_portrait=func():portrait.custom_minimum_size=Vector2(minf(300,ui.size.x*.25),0)
	ui.resized.connect(size_portrait);size_portrait.call()
	portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;row.add_child(portrait)
	var scroll=ScrollContainer.new();scroll.size_flags_horizontal=Control.SIZE_EXPAND_FILL;scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL;row.add_child(scroll)
	var list=VBoxContainer.new();list.size_flags_horizontal=Control.SIZE_EXPAND_FILL;list.add_theme_constant_override("separation",20);scroll.add_child(list)
	for path in game.promotion_options(unit):
		var card=PanelContainer.new();list.add_child(card)
		var card_row=HBoxContainer.new();card_row.add_theme_constant_override("separation",16);card.add_child(card_row)
		var look=unit.merged({"promotion":path.id,"team":"player"},true)
		if map_catalog.asset_id_for(look).ends_with("."+path.id):
			var sprite=PreviewMapSprite.new();sprite.name="TrainingSprite_"+path.id
			sprite.configure(map_catalog,look);sprite.size_flags_vertical=Control.SIZE_SHRINK_CENTER
			card_row.add_child(sprite)
		var details=VBoxContainer.new();details.add_theme_constant_override("separation",10)
		details.size_flags_horizontal=Control.SIZE_EXPAND_FILL;card_row.add_child(details)
		label_in(details,path.name,32,GOLD);label_in(details,path.description,19)
		if game.trials.flags.promotion_weapons and game.PROMOTION_WEAPONS.has(path.id):
			label_in(details,"Also trains with "+weapon_family_name(game.PROMOTION_WEAPONS[path.id]).to_lower()+".",18,GOLD)
		label_in(details,training_gain_text(game.promotion_gains(unit,path.id)),20)
		add_training_techniques(details,look)
		var chosen=unit.get("promotion","")==path.id
		var title="Chosen path" if chosen else ("Choose "+path.name if game.can_promote(unit,path.id) else "Requires level 10" if unit.level<10 else "Path unavailable")
		if limited and seals==0 and unit.get("promotion","").is_empty() and unit.level>=path.min_level:title="Needs a training seal"
		button_in(details,title,func():confirm_promotion(unit,path),not game.can_promote(unit,path.id))
	button_in(panel,"Return to company record",func():show_dossier(unit))

func confirm_promotion(unit,path):
	screen="promotion_confirm";reset_ui()
	var frame=menu_panel(800)
	var panel=scrolling_column(frame)
	label_in(panel,unit.name+" · "+path.name,42,GOLD)
	label_in(panel,path.description,24)
	add_training_techniques(panel,unit.merged({"promotion":path.id},true),true)
	label_in(panel,"This training choice cannot be changed. Your level, experience and equipped weapon remain the same.",21)
	if game.trials.flags.promotion_weapons and game.PROMOTION_WEAPONS.has(path.id):
		label_in(panel,"You can also equip "+weapon_family_name(game.PROMOTION_WEAPONS[path.id]).to_lower()+" after training.",19,GOLD)
	if game.trials.flags.limited_promotions:label_in(panel,"Spend one of %d training seals."%game.training_seals_remaining(),19,GOLD)
	button_in(frame,"Confirm training",finish_training.bind(unit,path.id),not game.can_promote(unit,path.id))
	button_in(frame,"Keep considering",func():show_promotions(unit))
	button_in(frame,"Preview outfit",func():
		var preview=unit.duplicate(true);preview.promotion=path.id
		show_model_view(preview,func():confirm_promotion(unit,path)))

func add_training_techniques(panel: Container,preview: Dictionary,describe=false):
	for key in game.Skills.BOOK:
		var technique=game.Skills.BOOK[key]
		if preview.promotion not in technique.get("promotions",[]):continue
		var state="Rules off"
		if game.Skills.known(game,preview,key):state="Active"
		elif game.trials.flags.skill_assignment:state="Can prepare"
		var label=label_in(panel,"%s · %s"%[technique.name,state],18,InterfaceSkin.INK)
		label.name="TrainingTechnique_"+key
		label.mouse_filter=Control.MOUSE_FILTER_PASS
		label.tooltip_text=technique.text if state!="Rules off" else "%s Enable %s or Assign combat skills in Campaign rules."%[technique.text,technique.name]
		if describe:label_in(panel,technique.text,17)

func training_gain_text(gains: Dictionary) -> String:
	var labels=PackedStringArray()
	for key in gains:labels.append("%s +%d"%[PROMOTION_STATS[key],gains[key]])
	return "   ·   ".join(labels)

func finish_training(unit: Dictionary,path_id: String):
	if screen!="promotion_confirm":return
	var previous=unit.duplicate(true)
	var gains=game.promotion_gains(unit,path_id)
	if not game.promote(unit,path_id):
		show_promotions(unit)
		return
	var saved=persist_campaign("camp",false)
	var status_text="Campaign saved." if saved else "Save failed. Keep the game open and try saving again."
	if not preferences.show_cinematic("player"):
		show_promotions(unit)
		show_notice("Training complete. "+status_text)
		return
	show_training_reveal(unit,previous,gains,status_text)

func show_training_reveal(unit: Dictionary,previous: Dictionary,gains: Dictionary,status_text: String):
	screen="promotion_reveal";reset_ui()
	var location=game.info()
	prepare_stage_preview({"environment":location.get("environment","village"),"field_setting":location.get("field_setting",""),"lighting":location.get("lighting")})
	var mark=Vector3(35,0,0)
	var old_actor=make_fighter(previous.merged({"team":"player"},true),mark)
	var new_actor=make_fighter(unit.merged({"team":"player"},true),mark)
	old_actor.name="TrainingOriginalOutfit";new_actor.name="TrainingPromotedOutfit"
	old_actor.rotation.y=PI-.40;new_actor.rotation.y=PI-.56;new_actor.hide()
	old_actor.pose("idle",.01);new_actor.pose("idle",.01)
	var veil=ColorRect.new();veil.name="TrainingVeil";veil.mouse_filter=Control.MOUSE_FILTER_IGNORE
	veil.color=Color("453544");veil.modulate.a=0;ui.add_child(veil)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel=menu_panel(304,true,410)
	label_in(panel,"ADVANCED TRAINING",17,GOLD)
	label_in(panel,unit.name,38,GOLD)
	var title=label_in(panel,game.class_name_for(previous),27);title.name="TrainingOutfitClass"
	var stats=label_in(panel,training_gain_text(gains),20,GOLD);stats.name="TrainingResultGains";stats.hide()
	var space=Control.new();space.size_flags_vertical=Control.SIZE_EXPAND_FILL;panel.add_child(space)
	var status=label_in(panel,status_text,16);status.name="TrainingResultSave";status.hide()
	var framing=PreviewCamera.new();stage.add_child(framing)
	framing.configure(old_actor,camera,panel.get_parent(),[],false)
	framing.set_process_input(false);framing.set_process_unhandled_input(false)
	var reveal=func():
		if new_actor.visible:return
		old_actor.hide();new_actor.show()
		framing.set_process(false)
		var next_frame=PreviewCamera.new();stage.add_child(next_frame)
		next_frame.configure(new_actor,camera,panel.get_parent(),["victory_flourish","victory"],false)
		next_frame.set_process_input(false);next_frame.set_process_unhandled_input(false)
		title.text=game.class_name_for(unit)
		play_sfx("levelup")
	var reveal_action=Button.new();reveal_action.name="TrainingRevealAction";reveal_action.text="Skip reveal";reveal_action.custom_minimum_size.y=42
	panel.add_child(reveal_action);interface_audio.watch(reveal_action)
	var settle=func():
		reveal.call()
		veil.modulate.a=0
		stats.show();status.show()
		reveal_action.text="Return to training"
	var salute=func():
		reveal.call()
		var flourish=new_actor.finish_flourish()
		if flourish==null:new_actor.pose("victory",.24)
		else:flourish.finished.connect(func():new_actor.pose("victory",.24))
	var pace=.6 if preferences.values.combat_speed=="fast" else 1.0
	var motion=veil.create_tween()
	motion.tween_property(old_actor,"rotation:y",PI-.18,.64*pace).set_trans(Tween.TRANS_SINE)
	motion.tween_property(veil,"modulate:a",1.0,.26*pace)
	motion.tween_callback(salute)
	motion.tween_property(veil,"modulate:a",0.0,.45*pace)
	motion.parallel().tween_property(new_actor,"rotation:y",PI-.25,.45*pace).set_trans(Tween.TRANS_SINE)
	motion.tween_callback(settle)
	reveal_action.pressed.connect(func():
		if not stats.visible:
			motion.kill();settle.call();new_actor.pose("victory",.01);return
		make_map(false)
		show_promotions(unit))
	reveal_action.grab_focus()

func show_supports(unit,reading_position: Dictionary={},feedback=""):
	screen="supports";reset_ui()
	var panel=menu_panel()
	label_in(panel,"COMPANY BONDS",17,GOLD)
	label_in(panel,unit.name+"  /  Support conversations",40,GOLD)
	label_in(panel,"Fight or heal within 2 tiles to earn 1 point per pair each turn, up to 3 per chapter. Read conversations to gain ranks.",19)
	label_in(panel,"Your highest nearby rank grants +5 Hit and Avoid per rank. At rank A it also grants +1 damage.",18)
	var entries=game.supports.for_unit(unit.id)
	var partner_links: HBoxContainer
	if entries.size()>1:
		var navigation=ScrollContainer.new();navigation.name="SupportPartnerIndex";navigation.custom_minimum_size.y=57
		navigation.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;navigation.follow_focus=true;panel.add_child(navigation)
		partner_links=HBoxContainer.new();partner_links.add_theme_constant_override("separation",8);navigation.add_child(partner_links)
	var scroll=ScrollContainer.new();scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL;panel.add_child(scroll)
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;scroll.follow_focus=true
	var list=VBoxContainer.new();list.size_flags_horizontal=Control.SIZE_EXPAND_FILL;list.add_theme_constant_override("separation",16);scroll.add_child(list)
	var highlighted=false
	for entry in entries:
		var partners=game.roster.filter(func(other):return other.id!=unit.id and other.id in entry.members)
		if partners.is_empty():
			label_in(list,"This bond opens once both recruits have joined the company.",20)
			continue
		var partner=partners[0]
		var record=game.supports.progress(entry.id);var available=game.bond_available(entry)
		var ready_to_read=available and game.supports.can_read(entry.id,game.chapter)
		var row=HBoxContainer.new();row.add_theme_constant_override("separation",24);list.add_child(row)
		var portrait=TextureRect.new();portrait.texture=portraits.get_unit_portrait(partner);portrait.custom_minimum_size=Vector2(250,300)
		portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;row.add_child(portrait)
		var details=VBoxContainer.new();details.size_flags_horizontal=Control.SIZE_EXPAND_FILL;details.add_theme_constant_override("separation",10);row.add_child(details)
		var heading=label_in(details,partner.name+" · Rank "+game.supports.RANKS[int(record.rank)],32,GOLD)
		if entry.get("friendship",false):label_in(details,"Friendship",17,GOLD)
		var bond_points=int(record.points)
		var bond_label="%d bond point%s"%[bond_points,"" if bond_points==1 else "s"]
		label_in(details,bond_label if available else "A fallen bond. Read conversations remain as memories." if unit.get("fallen",false) or partner.get("fallen",false) else "Partner joins in chapter %d"%(int(partner.join)+1),20)
		var preferred: Button
		for index in range(3):
			var scene=entry.scenes[index];var read=index<int(record.rank)
			var ready=index==int(record.rank) and ready_to_read
			var title="%s · %s"%[game.supports.RANKS[index+1],scene.title]
			label_in(details,title,22,GOLD)
			if not read and not ready:
				var amount=int(entry.points[index])
				var points="%d point%s"%[amount,"" if amount==1 else "s"]
				label_in(details,"Requires %s, chapter %d, and previous rank."%[points,int(entry.chapters[index])+1],17)
			var action_name="ReadSupport_%s_%d"%[entry.id,index]
			var action=func():
				var control=details.get_node(action_name)
				var visible_y=control.get_global_rect().position.y-scroll.get_global_rect().position.y
				read_support(unit,entry,index,{"y":visible_y,"focus":action_name})
			var control=button_in(details,"Replay conversation" if read else "Read conversation" if ready else "Not yet available",action,not (read or ready))
			control.name=action_name
			if ready or (read and preferred==null):preferred=control
		if partner_links!=null:
			var rank_label=game.supports.RANKS[int(record.rank)]
			var text_value=partner.name
			if int(record.rank)>0:text_value+=" · "+rank_label
			if ready_to_read:text_value+=" · Ready"
			var link=button_in(partner_links,text_value,jump_to_support.bind(scroll,heading,preferred))
			link.name="SupportPartner_"+entry.id
			link.icon=portrait.texture;link.add_theme_constant_override("icon_max_width",32)
			link.tooltip_text="Find "+partner.name+"'s conversations."
			if ready_to_read and not highlighted:
				InterfaceSkin.primary(link);highlighted=true
	if partner_links!=null:partner_links.get_parent().visible=partner_links.get_child_count()>1
	if not feedback.is_empty():label_in(panel,feedback,17,GOLD).name="SupportSaveFeedback"
	button_in(panel,"Return to company record",func():show_dossier(unit))
	if not reading_position.is_empty():restore_support_position.call_deferred(weakref(scroll),reading_position)

func jump_to_support(scroll: ScrollContainer,heading: Label,action: Button):
	scroll.scroll_vertical+=roundi(heading.get_global_rect().position.y-scroll.get_global_rect().position.y)
	if action!=null:
		action.grab_focus()
		scroll.ensure_control_visible(action)

func restore_support_position(scroll_ref: WeakRef,reading_position: Dictionary):
	# Rebuilt rows need their final offsets before scrolling to an action.
	await get_tree().process_frame
	var scroll=scroll_ref.get_ref() as ScrollContainer
	if scroll==null or not scroll.is_inside_tree():return
	var action=scroll.find_child(reading_position.focus,true,false) as Button
	if action==null or action.disabled:return
	var saved_y=clampf(reading_position.y,0.0,maxf(0.0,scroll.size.y-action.size.y))
	var current_y=action.get_global_rect().position.y-scroll.get_global_rect().position.y
	scroll.follow_focus=false
	action.grab_focus()
	scroll.scroll_vertical+=roundi(current_y-saved_y)
	scroll.follow_focus=true

func read_support(unit,entry,index: int,reading_position: Dictionary={}):
	var rank=int(game.supports.progress(entry.id).rank)
	if index>rank or (index==rank and (not game.bond_available(entry) or not game.supports.can_read(entry.id,game.chapter))):return
	var completed=func():
		if index==int(game.supports.progress(entry.id).rank):
			game.supports.complete_scene(entry.id,game.chapter)
			var saved=persist_campaign("camp",false)
			var feedback="Bond strengthened. Campaign saved." if saved else "Bond strengthened. Save failed. Keep the game open and try saving again."
			show_supports(unit,reading_position,feedback)
		else:show_supports(unit,reading_position)
	show_dialogue(entry.scenes[index].lines,completed,"support",int(entry.chapters[index]))

func supports_ready(unit) -> bool:
	return game.trials.joined(game,unit) and not unit.get("fallen",false) and game.supports.for_unit(unit.id).any(func(entry):return game.bond_available(entry) and game.supports.can_read(entry.id,game.chapter))

func map_height(point: Vector2i) -> float:
	if game.info().get("presentation","")=="valley_table":return 0.0
	return MapSurface.height_at(game,point)

func map_position(point: Vector2i) -> Vector3:
	return Vector3(point.x,map_height(point),point.y)

func action_occlusion() -> Rect2:
	return terrain_card.get_global_rect() if is_instance_valid(terrain_card) and terrain_card.visible else Rect2()

func map_cue_padding(text: String) -> Vector2:
	var width=ui.get_theme_font("font","Label").get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,28).x
	return Vector2(maxf(18,width*.5+8),50)

func frame_map_action(units: Array,padding=Vector2(18,18)):
	var points=[]
	for unit in units:
		var point=map_position(game.pos(unit));points.append(point);points.append(point+Vector3.UP*1.1)
	var pan=map_navigation.frame_action(points,action_occlusion(),.22,padding)
	if pan!=null:await pan.finished

func track_map_actor(actor: Node3D):
	map_navigation.follow_action([actor.position,actor.position+Vector3.UP*1.1],action_occlusion())

func snow_contact(unit: Dictionary,point: Vector2i) -> bool:
	return not unit.get("airborne",false) and game.Snow.drifts(game,point) and game.terrain(point) in game.Snow.DRIFT_GROUND

func map_step_feedback(unit,point: Vector2i,direction: Vector2i,index: int):
	if game.info().get("presentation","")=="valley_table":
		travel_audio.step("=","",index)
		return
	if unit.get("airborne",false):return
	var terrain=game.terrain(point);var theme=game.info().get("environment","village")
	var on_horse=game.Riding.mounted(unit)
	if terrain=="=" and game.info().get("field_setting","")==scenery.Storybook.SETTING:
		var crossing=scenery.Storybook.ink_road_at(game,point)
		travel_audio.step(".","Rider" if on_horse else "",index,scenery.Storybook.SETTING)
		scenery.Storybook.ink_footfall(pieces,map_position(point),Vector3(direction.x,0,direction.y),crossing.get("pigment",scenery.Storybook.ROAD),.88 if on_horse else .74,.064)
		return
	var snow=snow_contact(unit,point)
	travel_audio.step(terrain,"Rider" if on_horse else "",index,theme,snow)
	var dust=preload("res://scripts/combat_dust.gd").spawn(pieces,map_position(point),Vector3(direction.x,0,direction.y),on_horse,travel_audio.surface_for(terrain,theme,snow),index)
	if dust!=null:dust.name="MapFootstep";dust.scale=Vector3.ONE*.55

func present_friendly_movement(unit,path: Array,passed: Array=[]):
	busy=true
	var hold_sight=path.size()>1 and game.Fog.active(game)
	var commands=side.get_parent()
	if hold_sight:
		# The destination is already saved. Keep its sight hidden until the sprite arrives.
		commands.hide()
		for marker in markers.get_children():
			if marker.name not in game.Fog.MAP_LAYERS:marker.hide()
	else:
		highlight();update_side()
	await animate_map_move(unit,path,false,passed)
	if hold_sight:commands.show()
	busy=false

func animate_map_move(unit,path: Array,skippable=false,passed: Array=[]):
	if path.size()<2 or not unit_nodes.has(unit.id):return
	var visual=unit_nodes[unit.id]
	moving_id=unit.id
	visual.position=map_position(path[0])
	var pan=map_navigation.frame_action([visual.position,visual.position+Vector3.UP*1.1],action_occlusion())
	if pan!=null:
		if skippable:await combat_wait(pan)
		else:await pan.finished
	if skippable and skip_combat:
		moving_id=""
		return
	var motion=create_tween()
	for i in range(1,path.size()):
		var point=path[i];var step=point-path[i-1]
		motion.tween_callback(func():visual.face_step(step);map_facings[unit.id]=visual.player.facing)
		var destination=map_position(point)
		var crossing=MapSurface.crossing(map_position(path[i-1]),destination)
		if i<path.size()-1 and point in passed:destination+=Vector3(-step.y,0,step.x)*.32
		motion.tween_property(visual,"position",crossing,.0525).set_trans(Tween.TRANS_LINEAR)
		motion.parallel().tween_method(func(_progress):track_map_actor(visual),0.0,1.0,.0525)
		motion.tween_property(visual,"position",destination,.0525).set_trans(Tween.TRANS_LINEAR)
		motion.parallel().tween_method(func(_progress):track_map_actor(visual),0.0,1.0,.0525)
		if i%2==1 or i==path.size()-1:
			var stride=i/2+1
			motion.tween_callback(func():map_step_feedback(unit,point,step,stride))
	if skippable:await combat_wait(motion)
	else:await motion.finished
	visual.finish_move()
	moving_id=""

func preview_route(destination: Vector2i):
	var ink_command=markers.has_node("InkBranchPreview") or markers.has_node("InkRoadLightPreview") or markers.has_node("PaperDoorLightPreview")
	var card_ready=is_instance_valid(terrain_card)
	if destination==last_hover and (ink_command or not card_ready or terrain_card.tile==destination):return
	if screen=="battle" and not ink_command and card_ready:
		terrain_card.inspect(game,destination,selected)
	elif card_ready:
		terrain_card.set_command_preview("")
		terrain_card.set_route_preview(0,0)
	last_hover=destination
	if is_instance_valid(route_preview):
		for child in route_preview.get_children():route_preview.remove_child(child);child.queue_free()
	if not busy and drop_mode and selected!=null and not staff_recipient.is_empty() and game.StaffArts.name_for(game,selected)==game.StaffArts.TETHER_ART:
		if destination in game.StaffArts.destinations(game,selected,staff_recipient):
			var reach=ActionRange.tiles(game,staff_recipient,{destination:0})
			var known=reach.keys()
			if game.Fog.active(game):
				var seen=game.Fog.sight(game)
				known=known.filter(func(tile):return seen.has(tile))
			if not is_instance_valid(route_preview):route_preview=Node3D.new();markers.add_child(route_preview)
			MapOverlay.tiles(route_preview,known,Color(.91,.42,.23,.43),.036,"TetherReach",map_height)
		return
	if busy or drop_mode or not scout_targets.is_empty():return
	if card_ready and not terrain_card.reserve_preview.is_empty() and not markers.has_node("ReserveApproachPreview"):
		if not is_instance_valid(route_preview):route_preview=Node3D.new();markers.add_child(route_preview)
		MapOverlay.crossing_reserve_marks(route_preview,terrain_card.reserve_preview,map_height,true)
	if is_instance_valid(terrain_card) and not terrain_card.signal_preview.is_empty():
		if not is_instance_valid(route_preview):route_preview=Node3D.new();markers.add_child(route_preview)
		game.Fog.draw_light_preview(route_preview,terrain_card.signal_preview,"SignalLightPreview",map_height)
		if ink_command:
			route_preview.get_node("SignalLightPreview").hide()
	if selected==null and destination in game.Treasure.visible_search_clues(game):
		if not is_instance_valid(route_preview):route_preview=Node3D.new();markers.add_child(route_preview)
		game.Fog.draw_light_preview(route_preview,game.Treasure.search_preview(game),"GroundSearchInspection",map_height,GROUND_SEARCH_TINT)
		var inspected=route_preview.get_node_or_null("GroundSearchInspection")
		if inspected!=null and markers.has_node("GroundSearchPreview"):inspected.hide()
	if game.info().get("field_setting","")==scenery.Storybook.SETTING and game.Fog.known(game,destination):
		var crossings=game.Winch.crossings_at(game,destination).filter(func(site):return not game.Winch.ink_spent_elsewhere(game,site))
		var door=game.Winch.paper_door_at(game,destination)
		if not door.is_empty() and not markers.has_node("PaperPassagePreview"):
			if not is_instance_valid(route_preview):route_preview=Node3D.new();markers.add_child(route_preview)
			scenery.Storybook.preview_door(route_preview,door,map_height)
		if not crossings.is_empty() and not markers.has_node("InkRoadPreview") and not markers.has_node("InkBranchPreview"):
			if not is_instance_valid(route_preview):route_preview=Node3D.new();markers.add_child(route_preview)
			scenery.Storybook.preview_crossings(route_preview,crossings,map_height)
	if selected==null:return
	var preparing_move=selection_can_move()
	var retreating=not preparing_move and game.Canto.eligible(game,selected) and game.Canto.destinations(game,selected).has(destination)
	if not preparing_move and not retreating:return
	var probe=preparing_move and game.Fog.can_probe(game,selected)
	var path=game.movement_path(selected,destination,probe)
	if path.size()<2:return
	if not is_instance_valid(route_preview):route_preview=Node3D.new();markers.add_child(route_preview)
	MapOverlay.route(route_preview,path,map_height)
	var passed=game.slip_crossings(selected,path)
	if not passed.is_empty():
		MapOverlay.tiles(route_preview,passed,Color(.91,.68,.27,.66),.045,"SlipThroughPath",map_height)
	var uncertain=false
	if game.Fog.active(game) and not ink_command:
		var seen=game.Fog.sight(game)
		var scouting=game.Fog.movement_sight_preview(game,selected,destination,seen)
		game.Fog.draw_light_preview(route_preview,scouting.lit,"MovementSightPreview",map_height,Color(.52,.79,1.0,.22))
		game.Fog.draw_light_preview(route_preview,scouting.shadow,"MovementFogPreview",map_height,game.Fog.RETURNING_FOG)
		if card_ready:
			uncertain=probe and path.any(func(tile):return not seen.has(tile))
			var landings=game.Winch.landings_losing_sight(game,seen,scouting.shadow)
			terrain_card.set_scouting_preview(scouting.lit.size(),scouting.shadow.size(),uncertain,landings)
	if game.Command.leads(game,selected):game.Command.draw(route_preview,game,selected,destination,map_height,true)
	var note=game.Command.move_note(game,selected,destination,uncertain)
	if not uncertain and preparing_move and game.Skills.mount_can_charge(game,selected) and game.Skills.straight_run(path):
		var ahead=game.Skills.charge_ahead(path.front(),destination)
		var foe=game.at(ahead) if game.Fog.known(game,ahead) else null
		if foe!=null and not game.friendly(selected,foe) and game.in_weapon_range(selected,1):
			MapOverlay.tiles(route_preview,[ahead],Color(.87,.60,.29,.58),.047,"CavalryChargeTarget",map_height)
			note="Charge "+foe.name+" · +4 speed for follow-ups"
	if card_ready:
		terrain_card.set_command_preview(note)
		if not uncertain and not ink_command:
			var allowance=game.movement_allowance(selected)
			if retreating:allowance=mini(allowance,game.Canto.remaining_budget(game,selected))
			terrain_card.set_route_preview(game.path_cost(selected,path),allowance,retreating)

func apply_audio_preferences():
	interface_audio.player.volume_db=preferences.volume_db("effects")
	travel_audio.set_volume(preferences.volume_db("effects"))
	field_audio.set_volume(preferences.volume_db("effects"))
	if is_instance_valid(score_director):score_director.set_volume(preferences.volume_db("music"))
	for player in sfx_players:player.volume_db=preferences.volume_db("effects")

func show_options(return_to: String):
	if return_to=="battle" and screen=="battle":cancel_selection()
	options_return=return_to;screen="options";reset_ui()
	if return_to=="title":title_backdrop()
	var frame=menu_panel(800)
	var sections=HBoxContainer.new();sections.name="OptionsSections";sections.add_theme_constant_override("separation",8);frame.add_child(sections)
	var panel=scrolling_column(frame)
	label_in(panel,"PLAYBACK & CONTROLS",17,GOLD)
	label_in(panel,"Options",44,GOLD)
	label_in(panel,"Presentation settings stay on this device. Permadeath is saved with the campaign.",19)
	var campaign_heading=label_in(panel,"Campaign rules",21,GOLD)
	var locked_rules=game.trials.release_rules and not debug_session.active
	var rule_search=LineEdit.new()
	rule_search.name="CampaignRuleSearch"
	rule_search.placeholder_text="Find a campaign rule"
	rule_search.clear_button_enabled=true;rule_search.custom_minimum_size.y=42
	rule_search.add_theme_stylebox_override("normal",InterfaceSkin.sheet(false,12,6))
	rule_search.add_theme_color_override("font_color",InterfaceSkin.INK)
	rule_search.add_theme_color_override("font_placeholder_color",Color("756447"))
	rule_search.add_theme_color_override("caret_color",InterfaceSkin.INK)
	panel.add_child(rule_search);rule_search.visible=not locked_rules
	var rule_rows=[]
	var permanent=CheckButton.new();permanent.name="Permadeath";permanent.text="Permadeath";permanent.button_pressed=game.permadeath;panel.add_child(permanent)
	permanent.toggled.connect(func(value):game.permadeath=value)
	var permanent_help=label_in(panel,"Turning this off keeps earlier losses. Use Debug tools to experiment with revival.",16)
	if locked_rules:
		permanent.disabled=true
		permanent_help.text="%s difficulty. Campaign rules are set when the chronicle begins. Debug mode opens a separate sandbox."%("Hard" if game.trials.flags.hard_campaign else "Standard")
	rule_rows.append({"keywords":permanent.text+" "+permanent_help.text,"controls":[permanent,permanent_help]})
	var debugging=CheckButton.new();debugging.name="DebugMode";debugging.text="Debug mode · temporary sandbox";debugging.button_pressed=debug_session.active;panel.add_child(debugging)
	debugging.disabled=not campaign_preview.is_empty() and campaign_preview.return not in ["editor","title"]
	debugging.toggled.connect(func(value):
		if value:debug_session.begin(game,options_return,preferences.values.character_models=="revised")
		else:
			if campaign_preview.get("debug_catalog",false):restore_campaign_before_preview()
			options_return=debug_session.end(game)
			if options_return=="battle":make_map()
		show_options(options_return))
	var debug_help=label_in(panel,"Debug mode keeps a separate save. Turning it off restores your campaign to where you enabled it.",16)
	var debug_controls=[debugging,debug_help]
	if debug_session.active:debug_controls.append(button_in(panel,"Open debug tools",func():show_debug_tools(options_return)))
	rule_rows.append({"keywords":debugging.text+" "+debug_help.text,"controls":debug_controls})
	for setting in CampaignSettings.SWITCHES:
		if locked_rules:break
		var toggle=CheckButton.new();toggle.name=setting.key;toggle.text=setting.name;toggle.button_pressed=CampaignSettings.enabled(game,setting.key);panel.add_child(toggle)
		toggle.toggled.connect(func(value):CampaignSettings.set_enabled(game,setting.key,value))
		var description=game.trials.sacrifice_description() if setting.key=="sacrifice_cost" and game.content.has("sacrifice_tuning") else setting.text
		if setting.key=="death_door" and game.content.has("rescue_window"):
			var phases="%d player phase%s"%[game.rescue_window,"" if game.rescue_window==1 else "s"]
			description="Downed allies have "+phases+" for rescue or staff healing. Carrying pauses the countdown and normally costs 2 movement."
		if setting.key=="reset_pressure" and game.content.has("retry_tuning"):
			var tuning=game.trials.retry_tuning
			description="Each pressure point adds %d HP and %d attack per enemy, spends up to %d of their tonics, gives raiders up to %d moves and advances raid orders by up to %d enemy phases. Lyra must deploy."%[tuning.max_hp,tuning.pow,tuning.tonics,tuning.raider_moves,tuning.raid_phases]
		var controls=[toggle]
		if not description.is_empty():controls.append(label_in(panel,description,16))
		rule_rows.append({"keywords":setting.name+" "+setting.key.replace("_"," ")+" "+description,"controls":controls})
	var no_rules=label_in(panel,"No campaign rules match.",18)
	no_rules.name="NoCampaignRules";no_rules.hide()
	rule_search.text_changed.connect(func(query):
		var words=query.to_lower().split(" ",false)
		var found=false
		for entry in rule_rows:
			var matches=CampaignSettings.matches_search(entry.keywords,words)
			for control in entry.controls:control.visible=matches
			if matches:found=true
		no_rules.visible=not found)
	var presentation_heading=label_in(panel,"Battle presentation",21,GOLD)
	var mode=OptionButton.new();mode.name="CombatMode";mode.custom_minimum_size.y=42
	for title in ["All 3D battles","3D for player attacks","Quick map battles"]:mode.add_item(title)
	mode.selected=["all","player","map"].find(preferences.values.combat);panel.add_child(mode)
	mode.item_selected.connect(func(index):preferences.values.combat=["all","player","map"][index])
	label_in(panel,"Starting 3D battle speed",21,GOLD)
	var combat_speed=OptionButton.new();combat_speed.name="CombatSpeed";combat_speed.custom_minimum_size.y=42
	combat_speed.add_item("Normal");combat_speed.add_item("Fast ×2")
	combat_speed.selected=1 if preferences.values.combat_speed=="fast" else 0;panel.add_child(combat_speed)
	combat_speed.item_selected.connect(func(index):preferences.values.combat_speed="fast" if index==1 else "normal")
	label_in(panel,"Opening map view",21,GOLD)
	var opening_map=OptionButton.new();opening_map.name="OpeningMapView";opening_map.custom_minimum_size.y=42
	for title in ["Automatic","Company","Overview"]:opening_map.add_item(title)
	opening_map.selected=preferences.OPENING_MAP_VIEWS.find(preferences.values.opening_map);panel.add_child(opening_map)
	opening_map.tooltip_text="Automatic frames the company on large battlefields. The opening view applies when starting or continuing a battle."
	opening_map.item_selected.connect(func(index):preferences.values.opening_map=preferences.OPENING_MAP_VIEWS[index])
	label_in(panel,"Character models",21,GOLD)
	var model_mode=OptionButton.new();model_mode.name="CharacterModels";model_mode.custom_minimum_size.y=42
	for title in ["Original models","Revised models"]:model_mode.add_item(title)
	model_mode.selected=["current","revised"].find(preferences.values.character_models);model_mode.disabled=debug_session.active;panel.add_child(model_mode)
	model_mode.item_selected.connect(func(index):preferences.values.character_models=["current","revised"][index])
	label_in(panel,"Revised models cover the company’s classes and promotion paths, enemy classes, and chapter commanders. Other equipment uses the original models.",16)
	if debug_session.active:label_in(panel,"Debug tools has separate model switches for this sandbox. Leave Debug mode to change campaign presentation.",16)
	var audio_heading=label_in(panel,"Audio",21,GOLD)
	for key in ["music","effects"]:
		var row=HBoxContainer.new();row.add_theme_constant_override("separation",20);panel.add_child(row)
		var title=label_in(row,key.capitalize()+" volume",20);title.custom_minimum_size.x=180
		var value_label=Label.new();value_label.custom_minimum_size.x=60
		var slider=HSlider.new();slider.name=key.capitalize()+"Volume";slider.min_value=0;slider.max_value=100;slider.step=5;slider.value=preferences.values[key]*100
		slider.size_flags_horizontal=Control.SIZE_EXPAND_FILL;slider.custom_minimum_size.y=48;row.add_child(slider);row.add_child(value_label);value_label.text="%d%%"%slider.value
		slider.value_changed.connect(func(value):preferences.values[key]=value/100.0;value_label.text="%d%%"%value;apply_audio_preferences())
	button_in(panel,"Listen to campaign music",show_music_room).name="OpenMusicRoom"
	label_in(panel,"Dialogue text",21,GOLD)
	var speed=OptionButton.new();speed.name="TextSpeed";speed.custom_minimum_size.y=42
	for title in ["Standard","Fast","Instant"]:speed.add_item(title)
	speed.selected=[55,90,0].find(int(preferences.values.text_speed));panel.add_child(speed)
	speed.item_selected.connect(func(index):preferences.values.text_speed=[55,90,0][index])
	var automatic=CheckButton.new();automatic.name="AutoEnd";automatic.text="End the phase when every ally has acted";automatic.button_pressed=preferences.values.auto_end;panel.add_child(automatic)
	automatic.toggled.connect(func(value):preferences.values.auto_end=value)
	for section in [{"title":"Presentation","heading":presentation_heading,"control":mode},{"title":"Audio","heading":audio_heading,"control":panel.find_child("MusicVolume",true,false)},{"title":"Campaign","heading":campaign_heading,"control":permanent}]:
		var jump=button_in(sections,section.title,func():
			var control=debugging if section.control==permanent and locked_rules else rule_search if section.control==permanent and not permanent.visible else section.control
			control.grab_focus()
			panel.get_parent().scroll_vertical=roundi(section.heading.position.y))
		jump.name="OptionsSection_"+section.title;jump.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	button_in(frame,"Restore defaults",func():preferences.reset();apply_audio_preferences();show_options(options_return))
	button_in(frame,"Apply and return [Esc]",close_options)

func show_music_room():
	if screen!="options":return
	screen="music_room";reset_ui()
	if options_return=="title":title_backdrop()
	var preview=preload("res://scripts/music_room.gd").new();ui.add_child(preview)
	preview.configure(score_director,music_transition,campaign_score_profile(game.chapter),preferences.volume_db("music"))
	var frame=menu_panel(800);var panel=scrolling_column(frame)
	label_in(panel,"POEM / MUSIC ROOM",17,GOLD)
	label_in(panel,"Calm & Ablaze",44,GOLD)
	label_in(panel,"Listen to the campaign’s paired arrangements. Switching Calm and Ablaze keeps the same point in the music. Returning resumes your campaign track.",20)
	var themes=OptionButton.new();themes.name="MusicRoomTheme";themes.custom_minimum_size.y=42
	for profile in preview.director.profiles:themes.add_item(profile.title)
	themes.selected=preview.theme_index;panel.add_child(themes);themes.grab_focus()
	var details=label_in(panel,"",18,GOLD);details.name="MusicRoomDetails"
	var update_details=func():
		var profile=preview.director.profiles[preview.theme_index]
		var chapters=score_chapter_label(profile.id)
		details.text=("%s · "%chapters if not chapters.is_empty() else "")+"%d BPM"%int(profile.bpm)
	update_details.call()
	themes.item_selected.connect(func(index):preview.select_theme(index);update_details.call())
	add_arrangement_buttons(panel,preview)
	label_in(panel,"Music volume: %d%%. Change it in Options."%roundi(preferences.values.music*100),18)
	label_in(panel,"Original Poem compositions · orchestral samples from VSCO 2 Community Edition (CC0).",16,Color("766e5e"))
	button_in(frame,"Return to Options",close_music_room)

func add_arrangement_buttons(panel: Control,preview: Node):
	var choices=HBoxContainer.new();choices.add_theme_constant_override("separation",12);panel.add_child(choices)
	var group=ButtonGroup.new()
	for title in ["Calm","Ablaze"]:
		var choice=button_in(choices,title,func():preview.select_arrangement(title=="Ablaze"))
		choice.name="MusicRoom"+title;choice.toggle_mode=true;choice.button_group=group;choice.button_pressed=title=="Calm";choice.size_flags_horizontal=Control.SIZE_EXPAND_FILL

func open_editor_score_preview(theme_id: String):
	if screen!="campaign_editor" or campaign_editor.has_node("EditorScorePreview"):return
	var profile=score_director.profile_for(campaign_editor.selected,theme_id)
	var dialog=AcceptDialog.new();dialog.name="EditorScorePreview";dialog.title=profile.title
	dialog.get_ok_button().text="Done"
	campaign_editor.add_child(dialog)
	var preview=preload("res://scripts/music_room.gd").new();dialog.add_child(preview)
	preview.configure(score_director,music_transition,profile,preferences.volume_db("music"))
	var panel=VBoxContainer.new();panel.add_theme_constant_override("separation",8);dialog.add_child(panel)
	label_in(panel,"%d BPM"%int(profile.bpm),18,GOLD).autowrap_mode=TextServer.AUTOWRAP_OFF
	add_arrangement_buttons(panel,preview)
	dialog.confirmed.connect(dialog.queue_free);dialog.canceled.connect(dialog.queue_free)
	campaign_editor.popup_editor_dialog(dialog,Vector2i(400,196))

func score_chapter_label(theme_id: String) -> String:
	var spans=PackedStringArray()
	var start=-1;var matches=0
	var total=game.content.chapters.size()
	for chapter in range(total+1):
		if chapter<total and campaign_score_profile(chapter).id==theme_id:
			if start<0:start=chapter
			matches+=1
		elif start>=0:
			spans.append("%02d"%(start+1) if chapter==start+1 else "%02d–%02d"%[start+1,chapter])
			start=-1
	if matches==0:return ""
	return ("Chapter " if matches==1 else "Chapters ")+", ".join(spans)

func close_music_room():
	if screen!="music_room":return
	show_options(options_return)
	var host=weakref(ui)
	await get_tree().process_frame
	await get_tree().process_frame
	var current=host.get_ref()
	if current==null or current.is_queued_for_deletion():return
	var launch=current.find_child("OpenMusicRoom",true,false)
	if launch!=null:launch.grab_focus()

func close_options():
	var saved=preferences.save_file(settings_path)
	if options_return=="battle":
		var ink_changed=world.get_meta("ink_blotting",false)!=game.trials.flags.ink_blotting and game.info().get("field_setting","")==scenery.Storybook.SETTING
		if ink_changed or world.get_meta("high_ground",false)!=game.trials.flags.high_ground or world.get_meta("engineering",false)!=game.trials.flags.engineering or world.get_meta("siege_bells",false)!=game.trials.flags.siege_bells or world.get_meta("barriers",false)!=game.trials.flags.barriers or world.get_meta("night_fog",false)!=game.Fog.active(game) or world.get_meta("evacuation",false)!=game.Evac.active(game) or world.get_meta("treasure",false)!=game.trials.flags.treasure or world.get_meta("supply_raids",false)!=game.trials.flags.supply_raids:
			selected=null;target=null;origin=null;make_map(false)
		else:refresh_pieces()
		show_battle()
	elif options_return=="camp":show_camp()
	else:show_title()
	if options_return in ["camp","battle"]:persist_campaign(options_return)
	if not saved:show_notice("Settings are active, but could not be saved on this device.")

func show_debug_tools(return_to: String):
	if not debug_session.active:return
	options_return=return_to;screen="debug_tools";reset_ui()
	var frame=menu_panel(840)
	var sections=HBoxContainer.new();sections.name="DebugSections";sections.add_theme_constant_override("separation",12);frame.add_child(sections)
	var panel=scrolling_column(frame)
	label_in(panel,"DEBUG / TEMPORARY SANDBOX",17,GOLD)
	label_in(panel,"Experiment with the company",36,GOLD)
	label_in(panel,"Changes save only to the debug slot. Turn Debug mode off in Options to restore the original campaign.",19)
	label_in(panel,"Reproduce a run",23,GOLD)
	var seed_input=SpinBox.new();seed_input.name="DebugSeed";seed_input.min_value=0;seed_input.max_value=2147483647;seed_input.step=1;seed_input.value=debug_session.combat_seed;seed_input.custom_minimum_size.y=42;panel.add_child(seed_input)
	button_in(sections,"Campaign experiments",func():seed_input.get_line_edit().grab_focus();panel.get_parent().scroll_vertical=0).size_flags_horizontal=Control.SIZE_EXPAND_FILL
	button_in(panel,"Apply seed to next rolls",func():
		if debug_session.set_combat_seed(game,seed_input.value):persist_campaign("battle" if options_return=="battle" else "camp",true,"set_seed");show_notice("Combat seed applied. Chapter loads and clean resets reuse it."))
	label_in(panel,"The same seed, rules and actions reproduce the same rolls. Clean resets reuse this seed; penalty retreats follow the campaign’s restart rules.",16)
	button_in(panel,"View experiment report",show_debug_report)
	var checkpoint_slots=OptionButton.new();checkpoint_slots.name="ExperimentCheckpointSlot"
	checkpoint_slots.custom_minimum_size.y=40
	for slot in debug_session.EXPERIMENT_SLOTS:checkpoint_slots.add_item("Checkpoint "+slot)
	checkpoint_slots.selected=debug_session.experiment_slot;panel.add_child(checkpoint_slots)
	var checkpoint_status=label_in(panel,"",16);checkpoint_status.name="ExperimentCheckpointStatus"
	var checkpoint_actions=HBoxContainer.new();checkpoint_actions.add_theme_constant_override("separation",12);panel.add_child(checkpoint_actions)
	button_in(checkpoint_actions,"Save experiment checkpoint",func():
		if debug_session.capture_experiment(game,"battle" if options_return=="battle" else "camp"):
			show_debug_tools(options_return);show_notice("Checkpoint %s saved."%debug_session.EXPERIMENT_SLOTS[debug_session.experiment_slot])
		else:show_notice("Experiment checkpoint unavailable for this position.")
	).size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var restore=button_in(checkpoint_actions,"Restore experiment checkpoint",restore_debug_experiment)
	restore.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var refresh_checkpoint=func():
		var saved_test=debug_session.experiment_checkpoint
		restore.disabled=saved_test.is_empty()
		if saved_test.is_empty():
			checkpoint_status.text="Save this position to replay it during this Debug session."
			return
		var snapshot=saved_test.snapshot
		var stage="Turn %d · %s phase"%[snapshot.turn,snapshot.phase.capitalize()] if snapshot.stage=="battle" else "War council"
		checkpoint_status.text="Chapter %02d · %s · Seed %d"%[snapshot.chapter+1,stage,saved_test.seed]
	checkpoint_slots.item_selected.connect(func(index):
		debug_session.experiment_slot=index;refresh_checkpoint.call())
	refresh_checkpoint.call()
	if debug_session.can_compare_experiments():
		button_in(panel,"Compare checkpoints A and B",show_debug_checkpoint_comparison).name="CompareDebugCheckpoints"
	if campaign_preview.is_empty() or campaign_preview.get("return","")=="title":
		button_in(panel,"Choose an experiment setup",show_debug_experiments).name="OpenExperimentSetups"
	if campaign_preview.is_empty():
		button_in(panel,"Campaign editor",func():show_campaign_editor("debug_tools"))
	button_in(panel,"Stage a combat encounter",show_debug_encounters).name="OpenCombatEncounters"
	button_in(panel,"Replay dialogue",show_debug_dialogue).name="DebugDialogueScenes"
	var chapters=OptionButton.new();chapters.name="DebugChapter";chapters.custom_minimum_size.y=42
	for index in range(game.content.chapters.size()):chapters.add_item("%02d · %s"%[index+1,game.content.chapters[index].title])
	chapters.selected=game.chapter;panel.add_child(chapters)
	button_in(panel,"Load chapter with fresh roster",func():
		debug_session.load_chapter(game,chapters.selected);make_map();show_battle();persist_campaign("battle",true,"load_chapter"))
	button_in(panel,"Reset current battle",func():debug_session.reset_battle(game);make_map();show_battle();persist_campaign("battle",true,"reset_battle"))
	label_in(panel,"Enemy reset preparation",23,GOLD)
	var pressure_input=SpinBox.new();pressure_input.name="DebugPressure";pressure_input.min_value=0;pressure_input.max_value=10;pressure_input.step=1;pressure_input.value=game.trials.pressure;pressure_input.custom_minimum_size.y=42;panel.add_child(pressure_input)
	label_in(panel,"Enable enemy preparation at the chosen pressure and rebuild this battle with the current seed. Other trial switches and recorded losses remain.",16)
	button_in(panel,"Test pressure and reset battle",func():
		if debug_session.test_pressure(game,pressure_input.value):make_map();show_battle();persist_campaign("battle",true,"test_pressure"))
	label_in(panel,"Company training level",23,GOLD)
	var company_levels=game.available().map(func(unit):return int(unit.level))
	var suggested_level=maxi(game.chapter+1,company_levels.min() if not company_levels.is_empty() else 1)
	var level_input=SpinBox.new();level_input.name="DebugLevel";level_input.min_value=1;level_input.max_value=game.MAX_LEVEL;level_input.step=1;level_input.value=mini(game.MAX_LEVEL,suggested_level);level_input.custom_minimum_size.y=42;panel.add_child(level_input)
	label_in(panel,"Raise available recruits using normal level growth, then reset this battle. Higher levels, promotions and permanent losses remain. The original section checkpoint is unchanged.",16)
	button_in(panel,"Raise company and reset battle",func():
		if debug_session.train_company(game,level_input.value):make_map();show_battle();persist_campaign("battle",true,"train_company"))
	label_in(panel,"Use a fresh-roster chapter load to try lower levels. Return to preparation to choose promotions at level 10.",16)
	button_in(panel,"Heal deployed allies",func():
		debug_session.heal(game);persist_campaign("battle" if options_return=="battle" else "camp",true,"debug_heal");show_notice("Living allies restored to full health."))
	button_in(panel,"Revive company and reset battle",func():
		debug_session.revive(game);make_map();show_battle();persist_campaign("battle",true,"revive"))
	button_in(panel,"Test reset / section retreat",func():restart_campaign_attempt())
	var allies=OptionButton.new();allies.name="DebugCasualty";allies.custom_minimum_size.y=42
	for unit in game.living("player"):
		allies.add_item(unit.name);allies.set_item_metadata(allies.item_count-1,unit.id)
	panel.add_child(allies)
	label_in(panel,"Test a lethal hit on a standing ally. Downed, carried and already-fallen allies are excluded.",16)
	button_in(panel,"Test selected ally falling",func():
		if allies.selected<0 or not debug_session.fall_unit(game,allies.get_item_metadata(allies.selected)):return
		make_map();show_battle();persist_campaign("battle",true,"debug_fall");check_result()
	,allies.item_count==0)
	var patients=OptionButton.new();patients.name="DebugPatient";patients.custom_minimum_size.y=42
	for unit in game.units:
		if game.DeathDoor.downed(unit) and unit.get("carried_by","").is_empty():
			patients.add_item("%s · %d phases left"%[unit.name,unit.bleed_turns]);patients.set_item_metadata(patients.item_count-1,unit.id)
	panel.add_child(patients)
	var countdown=SpinBox.new();countdown.name="DebugBleedTurns";countdown.min_value=1;countdown.max_value=game.rescue_window;countdown.step=1;countdown.value=1;countdown.custom_minimum_size.y=42;panel.add_child(countdown)
	label_in(panel,"Set a downed ally’s remaining player-phase endings. One tests the last rescue opportunity without advancing the turn. Carried allies are paused and excluded.",16)
	button_in(panel,"Set rescue countdown",func():
		if patients.selected<0 or not debug_session.set_bleed_turns(game,patients.get_item_metadata(patients.selected),countdown.value):return
		make_map();show_battle();persist_campaign("battle",true,"debug_bleed")
	,patients.item_count==0)
	button_in(panel,"Return to preparation",func():game.units.clear();game.phase="player";show_camp();persist_campaign("camp",true,"return_to_camp"))
	var model_heading=label_in(panel,"CHARACTER MODEL STUDIES",17,GOLD);model_heading.name="DebugModelHeading"
	var vanguard=CheckButton.new();vanguard.name="DebugVanguardModel";vanguard.text="Revised Vanguard models";vanguard.button_pressed=debug_session.revised_vanguard;panel.add_child(vanguard)
	button_in(sections,"Character studies",func():vanguard.grab_focus();panel.get_parent().scroll_vertical=roundi(model_heading.position.y)).size_flags_horizontal=Control.SIZE_EXPAND_FILL
	vanguard.toggled.connect(func(value):debug_session.set_revised_vanguard(value))
	label_in(panel,"Try Lyra, Cassian and Rhea with all four swords, including Standard Bearer and Dawnblade outfits. The comparison resets when Debug mode ends.",16)
	var revised=CheckButton.new();revised.name="DebugDuelistModels";revised.text="Revised duelist models";revised.button_pressed=debug_session.revised_duelists;panel.add_child(revised)
	revised.toggled.connect(func(value):debug_session.set_revised_duelists(value))
	label_in(panel,"Try Nell, Silas and Yuna with all four swords, including Sword Dancer and Oathkeeper outfits. Resets when Debug mode ends.",16)
	var caster=CheckButton.new();caster.name="DebugCasterModel";caster.text="Revised casting models";caster.button_pressed=debug_session.revised_caster;panel.add_child(caster)
	caster.toggled.connect(func(value):debug_session.set_revised_caster(value))
	label_in(panel,"Try Tarin, Vela and Noor with Ember, Gale or Thunder, including Star Sage and Spellwarden outfits. Resets when Debug mode ends.",16)
	var warden=CheckButton.new();warden.name="DebugWardenModel";warden.text="Revised Warden models";warden.button_pressed=debug_session.revised_warden;panel.add_child(warden)
	warden.toggled.connect(func(value):debug_session.set_revised_warden(value))
	label_in(panel,"Try Ivo, Esme and Galen with Field, Mend or Beacon staves, including Luminary and Wayfarer outfits. Resets when Debug mode ends.",16)
	var corsair=CheckButton.new();corsair.name="DebugCorsairModel";corsair.text="Revised Corsair models";corsair.button_pressed=debug_session.revised_corsair;panel.add_child(corsair)
	corsair.toggled.connect(func(value):debug_session.set_revised_corsair(value))
	label_in(panel,"Try Mara, Dax and Hale with axes and hammers, including Stormbreaker and Trailguard outfits. Resets when Debug mode ends.",16)
	var studies=JSON.parse_string(FileAccess.get_file_as_string("res://data/model_studies.json"))
	var ranger=CheckButton.new();ranger.name="DebugRangerModel";ranger.text="Revised Ranger models";ranger.button_pressed=debug_session.revised_ranger;panel.add_child(ranger)
	ranger.toggled.connect(func(value):debug_session.set_revised_ranger(value))
	var knight=CheckButton.new();knight.name="DebugKnightModel";knight.text="Revised Knight models";knight.button_pressed=debug_session.revised_knight;panel.add_child(knight)
	knight.toggled.connect(func(value):debug_session.set_revised_knight(value))
	var rider=CheckButton.new();rider.name="DebugRiderModel";rider.text="Revised Rider models";rider.button_pressed=debug_session.revised_rider;panel.add_child(rider)
	rider.toggled.connect(func(value):debug_session.set_revised_rider(value))
	var enemy_models=CheckButton.new();enemy_models.name="DebugEnemyModels";enemy_models.text="Revised enemy models";enemy_models.button_pressed=debug_session.revised_enemies;panel.add_child(enemy_models)
	enemy_models.toggled.connect(func(value):debug_session.set_revised_enemies(value))
	label_in(panel,"Compare recruit classes and enemies independently. Revised commanders retain their own colors and insignia. These switches reset when Debug mode ends.",16)
	for gender in studies:
		var study=button_in(panel,"View "+studies[gender].study_label+" rig",func():show_source_model_view(gender));study.name="ModelStudy_"+gender
	var commander_choice=OptionButton.new();commander_choice.name="CommanderStudy";commander_choice.custom_minimum_size.y=42
	for chapter in game.content.chapters:commander_choice.add_item(chapter.boss)
	commander_choice.selected=game.chapter;panel.add_child(commander_choice)
	button_in(panel,"View commander rig",func():show_commander_model_view(commander_choice.selected)).name="ViewCommanderStudy"
	button_in(frame,"Return to Options",func():show_options(options_return))

func restore_debug_experiment():
	var stage=debug_session.restore_experiment(game)
	if stage.is_empty():show_notice("Checkpoint restore failed.");return
	persist_campaign(stage,true,"restore_experiment_checkpoint")
	if stage=="battle":await resume_saved_battle()
	else:show_camp()

func show_debug_report():
	if not debug_session.active:return
	screen="debug_report";reset_ui()
	var panel=menu_panel(1040)
	label_in(panel,"EXPERIMENT REPORT",18,GOLD);label_in(panel,"A reproducible battle record",36,GOLD)
	var stage_name="battle" if options_return=="battle" else "camp"
	var record=debug_session.report(game,stage_name)
	var position="Turn %d · %s phase"%[game.turn,game.phase.capitalize()] if stage_name=="battle" else "War council"
	label_in(panel,"Chapter %02d · %s · Permadeath %s"%[game.chapter+1,position,"ON" if game.permadeath else "OFF"],18,GOLD).name="DebugReportPosition"
	var summary=["Fallen: %d"%game.lost_ids(stage_name=="battle").size()]
	if stage_name=="battle":
		summary.append("Awaiting rescue: %d"%game.units.filter(func(unit):return unit.team=="player" and game.DeathDoor.downed(unit) and unit.get("carried_by","").is_empty()).size())
		summary.append("Carried: %d"%game.units.filter(func(unit):return unit.team=="player" and not unit.get("paired",false) and not unit.get("carried_by","").is_empty()).size())
		if game.trials.flags.pair_up:summary.append("Pairs: %d"%game.units.filter(func(unit):return unit.get("paired",false)).size())
	summary.append("Recovering next: %d"%game.available().filter(func(unit):return game.trials.deployment_condition(game,unit).recovering).size())
	summary.append("Pressure: %d"%game.trials.pressure);summary.append("Credits: %d"%game.trials.credits)
	label_in(panel," · ".join(summary),16).name="DebugReportSummary"
	if record.has("retry_deployment"):
		var retry=record.retry_deployment
		var advances=retry.enemies.filter(func(unit):return unit.before.position!=unit.after.position).size()
		var preview=HBoxContainer.new();preview.add_theme_constant_override("separation",12);panel.add_child(preview)
		var headline=label_in(preview,"Retry preview · Chapter %02d · Pressure %d · Raider advances %d"%[retry.chapter,retry.pressure,advances],16,GOLD)
		headline.name="DebugRetryPreview";headline.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		button_in(preview,"Compare enemies",func():
			var current={}
			if game.trials.pressure>0:current=debug_session.retry_deployment(game.save_data("battle"),true,game.content)
			show_debug_retry_deployment(retry,current)
		).name="DebugCompareEnemies"
	label_in(panel,"The report includes rules, casualties and the last 64 recorded actions. Its restore code carries the current position.",19)
	var report=TextEdit.new();report.name="DebugReport";report.editable=false;report.wrap_mode=TextEdit.LINE_WRAPPING_BOUNDARY
	report.custom_minimum_size.y=160;report.size_flags_vertical=Control.SIZE_EXPAND_FILL;report.add_theme_font_size_override("font_size",14)
	record.presentation={"campaign_models":preferences.values.character_models,"revised_vanguard":debug_session.revised_vanguard,"revised_duelists":debug_session.revised_duelists,"revised_caster":debug_session.revised_caster,"revised_warden":debug_session.revised_warden,"revised_corsair":debug_session.revised_corsair,"revised_ranger":debug_session.revised_ranger,"revised_knight":debug_session.revised_knight,"revised_rider":debug_session.revised_rider,"revised_enemies":debug_session.revised_enemies}
	report.text=JSON.stringify(record,"\t",false);panel.add_child(report)
	var actions=GridContainer.new()
	actions.add_theme_constant_override("h_separation",12);actions.add_theme_constant_override("v_separation",8)
	panel.add_child(actions)
	button_in(actions,"Copy report",func():DisplayServer.clipboard_set(report.text);show_notice("Experiment report copied."))
	var position_name="turn-%02d"%record.turn if stage_name=="battle" else "council"
	var report_name="poem-experiment-ch%02d-%s-seed-%d.json"%[record.chapter,position_name,record.seed_for_new_attempts]
	button_in(actions,"Save report JSON",func():save_debug_report_file(report_name,report.text)).name="SaveDebugReport"
	button_in(actions,"Copy restore code",func():DisplayServer.clipboard_set(record.save_code);show_notice("Restore code copied. Paste it into Transfer a local save in another debug session."))
	button_in(actions,"Select all text",func():report.grab_focus();report.select_all())
	button_in(panel,"Return to debug tools",func():show_debug_tools(options_return))
	var fit_report=func():
		var compact=ui.size.x<840
		actions.columns=2 if compact else 4
		report.custom_minimum_size.y=128 if compact else 160
	ui.resized.connect(fit_report)
	fit_report.call()

func show_debug_checkpoint_comparison():
	var comparison=debug_session.compare_experiments()
	if comparison.is_empty():return
	screen="debug_checkpoint_comparison";reset_ui()
	var frame=menu_panel(880,false,480+mini(6,comparison.rules.size())*34)
	label_in(frame,"Compare Checkpoints",36,GOLD)
	var roll_label=label_in(frame,"Saved random streams match." if comparison.same_rolls else "Saved random streams differ.",16)
	roll_label.name="DebugCheckpointRandomness"
	var list=scrolling_column(frame)
	var table=GridContainer.new();table.name="DebugCheckpointComparison";table.columns=3
	table.add_theme_constant_override("h_separation",12);table.add_theme_constant_override("v_separation",10)
	list.add_child(table)
	for heading in ["Saved position","Checkpoint A","Checkpoint B"]:
		label_in(table,heading,18,InterfaceSkin.INK).size_flags_horizontal=Control.SIZE_EXPAND_FILL
	for field in [["position","Chapter and phase"],["seed","Combat seed"],["pressure","Enemy pressure"],
		["credits","Legacy credits"],["losses","Permanent losses"],["downed","Rescue countdowns"]]:
		add_debug_comparison_row(table,field[0],field[1],comparison.a[field[0]],comparison.b[field[0]])
	if comparison.rules.is_empty():
		label_in(list,"Campaign switches match.",16)
	else:
		add_debug_comparison_row(table,"rules","Changed campaign switches","","")
		for rule in comparison.rules:add_debug_comparison_row(table,rule.id,rule.label,rule.a,rule.b)
	button_in(frame,"Return to debug tools",close_debug_checkpoint_comparison).grab_focus()

func add_debug_comparison_row(table: GridContainer,key: String,title: String,a: String,b: String):
	label_in(table,title,16,InterfaceSkin.INK)
	var color=Color("715027") if a!=b else InterfaceSkin.INK
	label_in(table,a,16,color).name="CheckpointA_"+key
	label_in(table,b,16,color).name="CheckpointB_"+key

func close_debug_checkpoint_comparison():
	show_debug_tools(options_return)
	var compare=ui.find_child("CompareDebugCheckpoints",true,false)
	if compare!=null:compare.grab_focus()

func save_debug_report_file(filename: String,payload: String):
	if OS.has_feature("web"):
		JavaScriptBridge.download_buffer(payload.to_utf8_buffer(),filename,"application/json")
		return
	var picker=FileDialog.new();picker.name="DebugReportFilePicker"
	picker.title="Save an experiment report";picker.access=FileDialog.ACCESS_FILESYSTEM
	picker.file_mode=FileDialog.FILE_MODE_SAVE_FILE;picker.add_filter("*.json","Experiment report")
	picker.current_file=filename
	ui.add_child(picker);picker.canceled.connect(picker.queue_free)
	picker.file_selected.connect(func(path):
		picker.queue_free()
		var written=LocalTextExport.write(path,payload)
		show_notice("Saved "+path.get_file()+"." if written else "Could not save the experiment report."))
	picker.popup_centered_ratio(.72)

func show_debug_retry_deployment(retry: Dictionary,current: Dictionary={}):
	if not debug_session.active:return
	show_retry_deployment("debug_retry_deployment",retry,current)

func show_retry_deployment(view: String,retry: Dictionary,current: Dictionary={}):
	screen=view;reset_ui()
	var panel=menu_panel(1040)
	label_in(panel,"Enemy deployment after a retry",36,GOLD)
	var summary=label_in(panel,"",18,GOLD);summary.name="DebugRetryPressure"
	var baseline: OptionButton
	if not current.is_empty():
		var row=HBoxContainer.new();row.add_theme_constant_override("separation",12);panel.add_child(row)
		var label=label_in(row,"Compare from",16,GOLD)
		label.autowrap_mode=TextServer.AUTOWRAP_OFF;label.size_flags_vertical=Control.SIZE_SHRINK_CENTER
		baseline=OptionButton.new();baseline.name="DebugRetryBaseline";baseline.custom_minimum_size.y=42
		baseline.size_flags_horizontal=Control.SIZE_EXPAND_FILL;row.add_child(baseline)
		baseline.add_item("Unprepared · Pressure 0")
		baseline.add_item("Current · Pressure %d"%current.reference_pressure)
	var caption="Both columns use the rally’s starting company. Tile coordinates start at 0." if view=="rally_enemies" else "Both columns use the retry chapter’s fresh deployment. Tile coordinates start at 0."
	label_in(panel,caption,16)
	var list=scrolling_column(panel)
	var raid_orders=VBoxContainer.new();list.add_child(raid_orders)
	label_in(raid_orders,"Raid orders",21,GOLD)
	var order_lines=label_in(raid_orders,"",17)
	order_lines.name="RetryRaidOrders"
	var columns=[["position","Tile"],["hp","HP"],["attack","Attack"],["speed","Speed"],["defense","Defense"],["held_tonics","Tonics"]]
	var table=GridContainer.new();table.name="DebugRetryEnemies";table.columns=columns.size()+1
	table.add_theme_constant_override("h_separation",16);table.add_theme_constant_override("v_separation",10)
	list.add_child(table)
	label_in(table,"Enemy",16,GOLD).size_flags_horizontal=Control.SIZE_EXPAND_FILL
	for column in columns:label_in(table,column[1],16,GOLD).autowrap_mode=TextServer.AUTOWRAP_OFF
	var rows=[]
	for enemy in retry.enemies:
		label_in(table,enemy.name,16).name="RetryEnemy_"+enemy.id
		var cells=[]
		for column in columns:
			var value=label_in(table,"",16)
			value.autowrap_mode=TextServer.AUTOWRAP_OFF
			cells.append(value)
		rows.append(cells)
	var display=func(comparison):
		summary.text="Chapter %02d · Pressure %d → %d"%[comparison.chapter,comparison.reference_pressure,comparison.pressure]
		var orders=comparison.get("raid_orders",[])
		raid_orders.visible=not orders.is_empty()
		order_lines.text="\n".join(orders.map(func(order):
			var phases="%d → %d"%[order.before,order.after] if order.before!=order.after else str(order.after)
			return "%s · %s · Enemy phase %s"%[order.raider,order.target,phases]))
		for index in comparison.enemies.size():
			var enemy=comparison.enemies[index]
			for column in columns.size():
				var field=columns[column][0]
				var before=enemy.before[field];var after=enemy.after[field]
				var previous="%d,%d"%before if field=="position" else str(before)
				var next="%d,%d"%after if field=="position" else str(after)
				var changed=before!=after
				rows[index][column].text=previous+" → "+next if changed else next
				rows[index][column].add_theme_color_override("font_color",GOLD if changed else Color("443e36"))
	display.call(retry)
	if baseline!=null:baseline.item_selected.connect(func(index):display.call(retry if index==0 else current))
	if view=="rally_enemies":button_in(panel,"Return to rally company [Esc]",close_rally_enemies).grab_focus()
	else:button_in(panel,"Return to experiment report",show_debug_report)

func action_save_ready() -> bool:
	return not game.action_saves or not save_failed or persist_campaign("battle")

func checkpoint_action(reason="action") -> bool:
	if not game.action_saves:
		game.Fog.record_scouting(game)
		debug_session.observe(game,"battle",reason,"not_requested");return true
	if persist_campaign("battle",true,reason):return true
	busy=false;drop_mode=false;selected=null;target=null;origin=null;refresh_pieces();highlight();update_side()
	return false

func retry_action_save():
	if persist_campaign("battle"):await resume_saved_battle()

func resume_saved_battle():
	make_map();show_battle()
	await resume_battle_orders(true)

func resume_battle_orders(frame_opening: bool):
	if not await present_site_scenes():return
	if await check_result(false):return
	if game.phase!="player":
		await end_turn(true)
		return
	if frame_opening:frame_opening_map()
	if not game.pending_phase_scenes().is_empty():
		busy=true;await present_phase_scenes();busy=false;update_side()

func restart_summary() -> String:
	var preview=game.trials.restart_preview(game);var modifiers=preview.enemies
	var text="Return to Chapter %02d"%(preview.chapter+1)
	if game.trials.flags.reset_pressure:text+=" · Pressure %d → %d"%[game.trials.pressure,preview.pressure]
	if game.trials.release_rules and game.trials.flags.hard_campaign:text+="\nHard enemy formation"
	elif game.trials.flags.reset_pressure or game.trials.flags.hard_campaign:
		text+="\nNext enemies: +%d HP · +%d attack · +%d speed · +%d defense"%[modifiers.max_hp,modifiers.pow,modifiers.speed,modifiers.defense]
	if game.trials.flags.reset_pressure:
		text+="\nHeld tonics: %d"%modifiers.held_tonics
		if modifiers.raiders_advance:text+=" · "+CampaignSettings.raider_preparations(modifiers.raider_moves)
		var level=game.content.chapters[preview.chapter]
		var has_raids=(game.trials.flags.supply_raids and not game.SupplyPosts.sites(level).is_empty()) or (game.trials.flags.treasure and game.trials.flags.chest_raids and not game.Raids.sites(level).is_empty())
		if has_raids and modifiers.raid_phases>0:text+="\nRaid orders start up to %d enemy %s earlier."%[modifiers.raid_phases,"phase" if modifiers.raid_phases==1 else "phases"]
	return text

func restart_campaign_attempt():
	if not action_save_ready():return
	if game.trials.restart(game):persist_campaign("camp",true,"retreat")
	show_camp()

func show_debug_experiments(query=""):
	if not debug_session.active:return
	screen="debug_experiments";reset_ui()
	var frame=menu_panel(840)
	label_in(frame,"Experiment setups",36,GOLD)
	var edition={}
	var names=["The Roads Between","Poem","The Binder’s Folio"]
	var selector: OptionButton
	if debug_session.return_screen=="title" and campaign_preview.is_empty():
		selector=OptionButton.new()
		selector.name="ExperimentChronicle"
		selector.custom_minimum_size.y=36
		selector.fit_to_longest_item=false
		for title in names:selector.add_item(title)
		selector.select(names.find(debug_setup_chronicle))
		selector.tooltip_text="Choose the chronicle to use in the temporary sandbox."
		frame.add_child(selector)
		edition=title_chronicles().get(debug_setup_chronicle,{})
	var source=game if edition.is_empty() else Rules.new(edition.content)
	var search_row=HBoxContainer.new()
	search_row.add_theme_constant_override("separation",8)
	frame.add_child(search_row)
	var search=LineEdit.new()
	search.name="ExperimentSearch"
	search.placeholder_text="Find a setup, chapter, or rule"
	search.clear_button_enabled=true
	search.custom_minimum_size.y=42
	search.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	search.add_theme_stylebox_override("normal",InterfaceSkin.sheet(false,12,6))
	search.add_theme_color_override("font_color",InterfaceSkin.INK)
	search.add_theme_color_override("font_placeholder_color",Color("756447"))
	search.add_theme_color_override("caret_color",InterfaceSkin.INK)
	search_row.add_child(search)
	var count=label_in(search_row,"",16,GOLD)
	count.name="ExperimentResultCount"
	count.autowrap_mode=TextServer.AUTOWRAP_OFF
	count.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	var panel=scrolling_column(frame)
	label_in(panel,"Starting a setup replaces the Debug company, losses, supplies and rule settings. Each uses combat seed %d. The default seed is %d."%[debug_session.combat_seed,Rules.DEFAULT_COMBAT_SEED],19)
	label_in(panel,"Change individual rules in Options. Turn off Debug mode to return to your campaign.",17)
	var no_results=label_in(panel,"No setups match this search.",18)
	no_results.name="NoExperimentSetups"
	var normalize=func(text: String):return text.to_lower().replace("’","'").replace("_"," ").replace("-"," ")
	var rule_names={}
	for setting in CampaignSettings.SWITCHES:rule_names[setting.key]=setting.name
	var entries=[]
	var catalogs=preload("res://scripts/debug_experiments.gd")
	for setup in catalogs.choices(source):
		var chapter_index=catalogs.chapter_for(source,setup)
		if chapter_index>=source.authored_chapters.size():continue
		var title=label_in(panel,setup.title,26,GOLD)
		var rules=label_in(panel,setup.rules,17)
		var steps=label_in(panel,setup.steps,18)
		var start=button_in(panel,"Start · "+setup.title,start_debug_setup.bind(setup,edition))
		start.name="StartExperiment_"+setup.id
		var chapter=source.authored_chapters[chapter_index]
		var fields=[setup.id,setup.title,setup.rules,setup.steps,"Chapter %d %02d"%[chapter_index+1,chapter_index+1],
			chapter.get("place",""),chapter.get("title","")]
		for key in setup.flags:
			fields.append(key)
			fields.append(rule_names.get(key,""))
		entries.append({"keywords":normalize.call(" ".join(fields)),"controls":[title,rules,steps,start]})
	var scroll=panel.get_parent() as ScrollContainer
	var filter=func(query: String):
		var terms=Array(str(normalize.call(query)).split(" ",false))
		var found=0
		for entry in entries:
			var matches=terms.all(func(term):return entry.keywords.contains(term))
			for control in entry.controls:control.visible=matches
			if matches:found+=1
		count.text="%d setup%s"%[found,"" if found==1 else "s"]
		no_results.visible=found==0
		scroll.set_deferred("scroll_vertical",0)
	search.text=query
	search.text_changed.connect(filter)
	filter.call(query)
	if selector!=null:
		selector.item_selected.connect(func(index):
			debug_setup_chronicle=names[index]
			show_debug_experiments(search.text)
			ui.find_child("ExperimentChronicle",true,false).grab_focus())
	button_in(frame,"Return to debug tools",func():show_debug_tools(options_return))

func start_debug_setup(setup: Dictionary,edition: Dictionary):
	if not debug_session.active:return
	var experiment=game if edition.is_empty() else Rules.new(edition.content)
	if not debug_session.start_experiment(experiment,setup.id):
		show_notice("This setup needs its original campaign chapter and recruits.")
		return
	var stage=setup.get("stage","battle")
	if experiment!=game:
		var previous=debug_session
		enter_campaign_preview(experiment,edition.story,title_campaign_path(edition),"title")
		campaign_preview.debug_catalog=true
		debug_session.begin(game,"title",false,setup.get("release_rules",false))
		debug_session.combat_seed=previous.combat_seed
		for flag in DebugSession.MODEL_FLAGS:debug_session.set(flag,previous.get(flag))
	select_score_theme()
	if not score_director.is_playing():score_director.play()
	if stage=="camp":show_camp()
	else:make_map();show_battle()
	persist_campaign(stage,true,"experiment:"+setup.id)

func show_debug_dialogue(selection: Dictionary={}):
	if not debug_session.active:return
	screen="debug_dialogue";reset_ui()
	var frame=menu_panel(840)
	var panel=scrolling_column(frame)
	label_in(panel,"Dialogue replay",36,GOLD)
	label_in(panel,"Preview scenes without changing progress or bond ranks.",18)
	label_in(panel,"Campaign scenes",23,GOLD)
	var chapters=OptionButton.new();chapters.name="ReplayChapter";chapters.custom_minimum_size.y=42;panel.add_child(chapters)
	for index in game.content.chapters.size():
		chapters.add_item("%02d · %s"%[index+1,game.content.chapters[index].title])
	chapters.select(int(selection.get("chapter",game.chapter)))
	var losses=CheckBox.new();losses.name="ReplayLosses";losses.text="Apply current campaign losses"
	losses.button_pressed=selection.get("losses",false);panel.add_child(losses)
	var chapter_actions=HBoxContainer.new();chapter_actions.add_theme_constant_override("separation",12);panel.add_child(chapter_actions)
	label_in(panel,"Support conversations",23,GOLD)
	var pairs=OptionButton.new();pairs.name="ReplayPair";pairs.custom_minimum_size.y=42;panel.add_child(pairs)
	for entry in game.supports.entries:
		pairs.add_item("%s and %s"%[dialogue_speaker_name(entry.members[0]),dialogue_speaker_name(entry.members[1])])
	var has_bonds=not game.supports.entries.is_empty()
	pairs.disabled=not has_bonds
	if has_bonds:pairs.select(clampi(int(selection.get("pair",0)),0,pairs.item_count-1))
	var ranks=OptionButton.new();ranks.name="ReplayRank";ranks.custom_minimum_size.y=42;panel.add_child(ranks)
	ranks.disabled=not has_bonds
	var populate_ranks=func(pair_index: int,selected_rank: int):
		ranks.clear()
		var scenes=game.supports.entries[pair_index].scenes
		for index in scenes.size():ranks.add_item("%s · %s"%[game.supports.RANKS[index+1],scenes[index].title])
		ranks.select(selected_rank)
	if has_bonds:populate_ranks.call(pairs.selected,int(selection.get("rank",0)))
	pairs.item_selected.connect(func(index):populate_ranks.call(index,0))
	var picker_state=func(focus_name: String) -> Dictionary:
		return {"chapter":chapters.selected,"losses":losses.button_pressed,"pair":pairs.selected,"rank":ranks.selected,"focus":focus_name}
	for kind in ["opening","closing"]:
		var button_name="Replay"+kind.capitalize()
		var button=button_in(chapter_actions,"Replay "+kind,func():
			var state: Dictionary=picker_state.call(button_name)
			show_dialogue(chapter_dialogue(state.chapter,kind),show_debug_dialogue.bind(state),kind,state.chapter,state.losses))
		button.name=button_name;button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var replay_support=button_in(panel,"Replay support",func():
		var state: Dictionary=picker_state.call("ReplaySupport")
		var entry=game.supports.entries[state.pair]
		show_dialogue(entry.scenes[state.rank].lines,show_debug_dialogue.bind(state),"support",int(entry.chapters[state.rank])),not has_bonds)
	replay_support.name="ReplaySupport"
	button_in(frame,"Return to Debug tools",func():show_debug_tools(options_return)).name="ReplayReturn"
	var focus=frame.find_child(str(selection.get("focus","ReplayChapter")),true,false)
	if focus!=null:
		var pending=weakref(focus)
		(func():
			var button=pending.get_ref()
			if button!=null and button.is_inside_tree():button.grab_focus()).call_deferred()

func show_debug_encounters(return_to="debug_tools"):
	if not debug_session.active:return
	encounter_return=return_to
	screen="debug_encounters";reset_ui()
	var frame=menu_panel(840);var panel=scrolling_column(frame)
	label_in(panel,"DEBUG / COMBAT ENCOUNTERS",17,GOLD)
	label_in(panel,"Try a complete combat scene",36,GOLD)
	label_in(panel,"Each starter replaces the temporary debug campaign with a fresh company and a ready attack or healing action. Your original campaign stays preserved. Allies use normal level growth and the selected seed: %d."%debug_session.combat_seed,19)
	label_in(panel,"For attacks, press Enter to preview the matchup, then Enter again to confirm. Healing takes one Enter press. Combat outcomes follow the ordinary rules; no hits or criticals are forced. Model and combat-display settings stay as you chose them.",17)
	if preferences.values.combat=="map":label_in(panel,"Quick map battles is active. Choose All 3D battles in Options → Presentation to see the full scene.",17,GOLD).name="EncounterMapMode"
	var model_status=label_in(panel,"",19,GOLD);model_status.name="EncounterModelStatus"
	label_in(panel,"Choose a whole model set for this Debug sandbox. Individual class switches remain in Debug tools; your campaign preference stays unchanged.",16)
	var model_row=HBoxContainer.new();model_row.add_theme_constant_override("separation",12);panel.add_child(model_row)
	var model_buttons={}
	var refresh_models=func():
		var choice=debug_session.model_choice()
		model_status.text={"current":"Models: original set","revised":"Models: revised set","mixed":"Models: mixed class choices"}[choice]
		for key in model_buttons:model_buttons[key].set_pressed_no_signal(key==choice)
	for choice in ["current","revised"]:
		var pick=button_in(model_row,"Original models" if choice=="current" else "Revised models",func():debug_session.set_revised_models(choice=="revised");refresh_models.call())
		pick.name="EncounterModels_"+choice;pick.toggle_mode=true;pick.size_flags_horizontal=Control.SIZE_EXPAND_FILL;model_buttons[choice]=pick
	refresh_models.call()
	label_in(panel,"Choose anyone in the company",24,GOLD)
	var recruit_choice=OptionButton.new();recruit_choice.name="EncounterRecruit";recruit_choice.custom_minimum_size.y=42;panel.add_child(recruit_choice)
	if not game.content.roster.any(func(unit):return unit.id==encounter_recruit):
		encounter_recruit="lyra";encounter_training="";encounter_item=""
	for recruit in game.content.roster:
		recruit_choice.add_item(recruit.name+" · "+recruit.job)
		recruit_choice.set_item_metadata(recruit_choice.item_count-1,recruit.id)
		if recruit.id==encounter_recruit:recruit_choice.select(recruit_choice.item_count-1)
	var training_choice=OptionButton.new();training_choice.name="EncounterTraining";training_choice.custom_minimum_size.y=42;panel.add_child(training_choice)
	var equipment_choice=OptionButton.new();equipment_choice.name="EncounterEquipment";equipment_choice.custom_minimum_size.y=42;panel.add_child(equipment_choice)
	equipment_choice.add_theme_constant_override("icon_max_width",24);equipment_choice.get_popup().add_theme_constant_override("icon_max_width",24)
	var battlefield_choice=OptionButton.new();battlefield_choice.name="EncounterBattlefield";battlefield_choice.custom_minimum_size.y=42;panel.add_child(battlefield_choice)
	battlefield_choice.add_item("Suggested battlefield");battlefield_choice.set_item_metadata(0,-1)
	for index in game.content.chapters.size():
		battlefield_choice.add_item("Chapter %02d · %s"%[index+1,game.content.chapters[index].place]);battlefield_choice.set_item_metadata(index+1,index)
	var commander_choice=CheckButton.new()
	commander_choice.name="EncounterCommander"
	commander_choice.text="Face the chapter commander"
	panel.add_child(commander_choice);interface_audio.watch(commander_choice)
	var encounter_detail=label_in(panel,"",17);encounter_detail.name="EncounterDetail"
	var stage_button=button_in(panel,"Stage chosen recruit",func():
		var setup=debug_session.start_recruit_encounter(game,encounter_recruit,encounter_training,encounter_item,encounter_chapter,encounter_commander)
		var opponent=":commander" if encounter_commander else ""
		open_debug_encounter(setup,"encounter:recruit:"+encounter_recruit+":"+(encounter_training if not encounter_training.is_empty() else "base")+(":"+encounter_item if not encounter_item.is_empty() else "")+opponent+(":chapter:"+str(encounter_chapter+1) if encounter_chapter>=0 else ""))
	)
	stage_button.name="StageRecruitEncounter"
	var update_detail=func():
		var recruit=game.content.roster.filter(func(unit):return unit.id==encounter_recruit)[0]
		var scene=preload("res://scripts/debug_encounters.gd").scene_for_recruit(game.content.roster,encounter_recruit)
		var available=preload("res://scripts/debug_encounters.gd").available_chapters(game,encounter_recruit,encounter_item)
		if encounter_chapter not in available:encounter_chapter=-1
		battlefield_choice.select(encounter_chapter+1)
		for index in game.content.chapters.size():battlefield_choice.set_item_disabled(index+1,index not in available)
		stage_button.disabled=available.is_empty() or scene.is_empty()
		if stage_button.disabled:
			commander_choice.disabled=true
			encounter_detail.text="The recruit or selected equipment has no scheduled arrival in this campaign."
			return
		var chapter=clampi(scene.chapter,available[0],available.back()) if encounter_chapter==-1 else encounter_chapter
		commander_choice.disabled=recruit.weapon=="staff"
		if commander_choice.disabled:encounter_commander=false
		commander_choice.set_pressed_no_signal(encounter_commander)
		var equipment_text="Uses the recruit’s normal equipment and growth."
		if not encounter_item.is_empty():
			var item=game.equipment.filter(func(entry):return entry.id==encounter_item)[0]
			equipment_text="%s · target %d tile%s away."%[item.name,int(item.max_range),"" if item.max_range==1 else "s"]
		encounter_detail.text="Chapter %02d · %s. %s Allies train to at least level %d; advanced paths train to at least level 10 before promotion. Earlier battlefields are unavailable when the recruit or equipment has not arrived."%[chapter+1,game.content.chapters[chapter].place,equipment_text,maxi(3,chapter+1)]
		if encounter_commander:encounter_detail.text+=" Opponent · "+game.content.chapters[chapter].boss+"."
	var update_recruit=func():
		var recruit=game.content.roster.filter(func(unit):return unit.id==encounter_recruit)[0]
		training_choice.clear();training_choice.add_item("Base class · "+recruit.job);training_choice.set_item_metadata(0,"")
		for path in game.promotion_options(recruit):
			training_choice.add_item(path.name);training_choice.set_item_metadata(training_choice.item_count-1,path.id)
			if path.id==encounter_training:training_choice.select(training_choice.item_count-1)
		equipment_choice.clear();equipment_choice.add_icon_item(WeaponIcons.get_item_icon(game.item_for(recruit).id,recruit.weapon),"Normal equipment · "+game.item_for(recruit).name);equipment_choice.set_item_metadata(0,"")
		for item in game.equipment:
			if item.kind!=recruit.weapon:continue
			equipment_choice.add_icon_item(WeaponIcons.get_item_icon(item.id,item.kind),item.name+" · range "+str(int(item.min_range))+("–"+str(int(item.max_range)) if item.min_range!=item.max_range else ""))
			equipment_choice.set_item_metadata(equipment_choice.item_count-1,item.id)
			if item.id==encounter_item:equipment_choice.select(equipment_choice.item_count-1)
		encounter_training=training_choice.get_item_metadata(training_choice.selected)
		encounter_item=equipment_choice.get_item_metadata(equipment_choice.selected)
		update_detail.call()
	recruit_choice.item_selected.connect(func(index):encounter_recruit=recruit_choice.get_item_metadata(index);encounter_training="";encounter_item="";update_recruit.call())
	training_choice.item_selected.connect(func(index):encounter_training=training_choice.get_item_metadata(index))
	equipment_choice.item_selected.connect(func(index):encounter_item=equipment_choice.get_item_metadata(index);update_detail.call())
	battlefield_choice.item_selected.connect(func(index):encounter_chapter=battlefield_choice.get_item_metadata(index);update_detail.call())
	commander_choice.toggled.connect(func(value):encounter_commander=value;update_detail.call())
	update_recruit.call()
	if campaign_preview.is_empty():
		label_in(panel,"Quick starters",24,GOLD)
		for scene in preload("res://scripts/debug_encounters.gd").SCENES:
			button_in(panel,"Stage · "+scene.title,func():
				open_debug_encounter(debug_session.start_encounter(game,scene.id),"encounter:"+scene.id)
			).name="StageEncounter_"+scene.id
	button_in(frame,"Return to battle menu [Esc]" if encounter_return=="battle_menu" else "Return to debug tools [Esc]",close_debug_encounters)

func open_debug_encounter(setup: Dictionary,reason: String):
	if not debug_session.active:return
	if setup.is_empty():show_notice("This encounter could not be prepared.");return
	busy=false;origin=null;selected=null;target=null;make_map()
	selected=game.units.filter(func(unit):return unit.id==setup.actor)[0]
	var recipient=game.units.filter(func(unit):return unit.id==setup.target)[0]
	cursor_tile=game.pos(recipient);cursor_visible=true
	show_battle();persist_campaign("battle",true,reason)

func close_debug_encounters():
	if encounter_return=="battle_menu":show_battle();show_battle_menu()
	else:show_debug_tools(options_return)

func show_field_reports(focus_report=-1):
	screen="field_reports";reset_ui()
	preparation_backdrop("FieldReportsBackdrop")
	var outcomes=CampaignDraftModel.Outcomes
	var reports=outcomes.matching_beats(story,game.chapter,"opening",game.story_seen)
	var height=minf(700.0,300.0+reports.size()*212.0)
	var frame=menu_panel(740,false,height)
	campaign_heading(frame,"Field Reports",32)
	label_in(frame,"%02d · %s"%[game.chapter+1,game.info().title],18,Color("79755f"))
	var pages=scrolling_column(frame)
	var scroll=pages.get_parent() as ScrollContainer
	scroll.name="FieldReportsScroll";scroll.follow_focus=true
	var opening=story.chapters[game.chapter].opening
	var briefing=button_in(pages,"Replay Chapter Briefing",func():show_dialogue(opening,show_field_reports),opening.is_empty())
	briefing.name="ReplayChapterBriefing"
	var focus=briefing
	var losses=game.lost_ids(false)
	for index in reports.size():
		var report=reports[index]
		var passage=StorySurvivors.resolve(report.lines,losses)
		if passage.is_empty():continue
		var card=PanelContainer.new();pages.add_child(card)
		card.add_theme_stylebox_override("panel",InterfaceSkin.sheet(false,12,10))
		var page=VBoxContainer.new();page.add_theme_constant_override("separation",6);card.add_child(page)
		var origin=int(report.get("origin",outcomes.stock_source(report,game.chapter)))
		var source=game.content.chapters[origin]
		var site=outcomes.source_site(source,report.event)
		var title: String=source.place
		if site>=0:
			var scene=source.site_scenes[site]
			var cache_title: String=scene.get("buried_cache",{}).get("name","")
			title=scene.get("name",cache_title.capitalize() if not cache_title.is_empty() else title)
		label_in(page,title,23,GOLD).name="FieldReportTitle%d"%index
		if title!=source.place:label_in(page,source.place,16,Color("79755f"))
		var line=passage[0]
		var speaker=dialogue_speaker_name(line.speaker)
		label_in(page,line.text if line.speaker=="narrator" else speaker+" · "+line.text,19)
		var trigger=report.get("token",outcomes.token(origin,report.event))
		var approach=game.forward_approach(game.info(),game.story_seen,trigger)
		if not approach.is_empty():label_in(page,"Starting approach · "+approach.name,17,GOLD).name="FieldReportApproach%d"%index
		var replay=button_in(page,"Replay Report",func():show_dialogue(report.lines,show_field_reports.bind(index)))
		replay.name="ReplayFieldReport%d"%index
		replay.tooltip_text="Replay the report from "+source.place
		if index==focus_report:focus=replay
	var back=button_in(frame,"Return to War Council",show_camp)
	back.name="FieldReportsReturn"
	if focus.disabled:focus=back
	focus.grab_focus()

func show_campaign_trials():
	screen="campaign_trials";reset_ui()
	var frame=menu_panel(880);var panel=scrolling_column(frame)
	label_in(panel,"Company memories" if game.completed or (game.trials.release_rules and not debug_session.active) else "Campaign experiments",34,GOLD).name="CampaignTrialsTitle"
	var legacy_enabled=not game.completed and game.permadeath and game.trials.flags.death_legacies
	if not game.completed:
		var lines=CampaignSettings.preparation_lines(game)
		var preparation=game.trials.enemy_modifiers(game.chapter)
		var gains: PackedStringArray=[]
		for stat in [["max_hp","HP"],["pow","attack"],["speed","speed"],["defense","defense"]]:
			var value=int(preparation[stat[0]])
			if value>0:gains.append("+%d %s"%[value,stat[1]])
		if not gains.is_empty():lines.append("Enemy bonuses for the next deployment · "+", ".join(gains))
		if not lines.is_empty():
			var summary=VBoxContainer.new();summary.name="TrialPreparation"
			summary.add_theme_constant_override("separation",4);panel.add_child(summary)
			for line in lines:label_in(summary,line,19)
		if legacy_enabled or game.trials.credits>0 or not game.trials.purchases.is_empty():
			label_in(panel,"Legacy supply credits · %d"%game.trials.credits,22).name="LegacyCredits"
	if legacy_enabled:
		for stock in game.trials.legacy_stock:
			var item=game.equipment.filter(func(entry):return entry.id==stock.id)[0]
			var bought=stock.id in game.trials.purchases
			var available=game.item_accessible(item)
			var title: String
			if bought:title="Secured · "+item.name
			elif available:title="Available in arsenal · "+item.name
			elif game.trials.losses.size()<stock.losses:
				title="%s · Recorded losses %d/%d"%[item.name,game.trials.losses.size(),stock.losses]
			elif game.trials.credits<stock.cost:
				title="%s · Legacy credits %d/%d"%[item.name,game.trials.credits,stock.cost]
			else:title="Secure · %s · %d %s"%[item.name,stock.cost,"credit" if stock.cost==1 else "credits"]
			var stock_button=button_in(panel,title,func():
				if game.trials.buy(game,stock.id):persist_campaign("camp");show_campaign_trials()
			,not game.trials.can_buy(game,stock.id))
			stock_button.name="LegacyStock_"+stock.id;stock_button.icon=WeaponIcons.get_item_icon(item.id,item.kind);stock_button.add_theme_constant_override("icon_max_width",24)
	label_in(panel,"Company dispatches",24,GOLD)
	if game.trials.events.is_empty():label_in(panel,"No dispatches recorded.",19)
	for event in game.trials.events:label_in(panel,event,19)
	if not game.trials.read_scenes.is_empty():label_in(panel,"Recorded scenes",24,GOLD)
	for id in game.trials.read_scenes:
		button_in(panel,"Replay · "+game.trials.scene_title(id),func():show_dialogue(game.trials.scene_lines(game,id),show_campaign_trials,"support"))
	button_in(frame,"Return to epilogue" if game.completed else "Return to war council",show_ending if game.completed else show_camp).name="TrialsReturn"

func show_tile_units(tile: Vector2i):
	screen="tile_units";reset_ui()
	var frame=menu_panel(720);var panel=scrolling_column(frame)
	label_in(panel,"SHARED POSITION",18,GOLD);label_in(panel,"Choose an ally",36,GOLD)
	label_in(panel,"Choose who to help or inspect. Returning keeps your current selection and movement.",20)
	for unit in game.occupants(tile):
		var condition="Downed · %d phases left"%unit.bleed_turns if game.DeathDoor.downed(unit) else "HP %d/%d"%[unit.hp,unit.max_hp]
		var choice=button_in(panel,unit.name+" · "+condition,func():show_battle();click_tile(tile,unit.id));choice.name="TileUnit_"+unit.id
	button_in(frame,"Return to battle",show_battle)

func field_talk(foe: Dictionary):
	if busy or selected==null or not action_save_ready():return
	var speaker=selected;var invitation=game.Parley.entry_for(game,foe)
	var joined=game.Parley.recruit(game,speaker,foe)
	if joined.is_empty() or not checkpoint_action("recruit_opponent"):return
	busy=true;refresh_pieces()
	if not invitation.lines.is_empty():
		var done=[false]
		show_dialogue(invitation.lines,func():done[0]=true)
		while not done[0]:await get_tree().process_frame
	show_battle();play_sfx("heal");busy=false;finish_action()
	show_notice(joined.name+" joined the company.")

func ally_talk(id: String):
	if screen!="battle" or busy or selected==null or not action_save_ready():return
	var lines=game.Parley.speak(game,selected,id)
	if lines.is_empty() or not checkpoint_action("ally_conversation"):return
	busy=true;refresh_pieces()
	show_dialogue(lines,func():
		show_battle();busy=false;finish_action())

func staff_forecast_panel(art: String,description: String,rows: int,charges: int,extra_height=0.0) -> VBoxContainer:
	screen="staff_arts";reset_ui()
	var frame=menu_panel(576,false,clampf(220.0+44.0*rows+extra_height,286.0,424.0))
	frame.get_parent().name="StaffForecast"
	frame.add_theme_constant_override("separation",8)
	var band=PanelContainer.new()
	band.add_theme_stylebox_override("panel",InterfaceSkin.sheet(true,14,8))
	frame.add_child(band)
	var heading=HBoxContainer.new();heading.add_theme_constant_override("separation",12);band.add_child(heading)
	var item=game.item_for(selected)
	var icon=TextureRect.new();icon.texture=WeaponIcons.get_item_icon(item.id,item.kind)
	icon.custom_minimum_size=Vector2(32,32);icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;heading.add_child(icon)
	var title=label_in(heading,art,30,InterfaceSkin.LIGHT)
	title.size_flags_horizontal=Control.SIZE_EXPAND_FILL;title.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	var caster=label_in(heading,selected.name,19,InterfaceSkin.GOLD)
	caster.name="StaffCaster";caster.autowrap_mode=TextServer.AUTOWRAP_OFF
	caster.custom_minimum_size.x=minf(154,ceilf(caster.get_theme_font("font").get_string_size(selected.name,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x))
	caster.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS;caster.tooltip_text=selected.name
	caster.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT;caster.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	var cost="One action"
	if game.trials.flags.durability:cost+=" · %d staff use%s"%[charges,"" if charges==1 else "s"]
	label_in(frame,"%s · %s"%[item.name,cost],16,Color("735839"))
	if not description.is_empty():label_in(frame,description,17)
	return frame

func show_staff_arts():
	if selected==null or not game.can_act(selected):return
	var art=game.StaffArts.name_for(game,selected)
	var help={"Recall":"Bring an ally two or three tiles away beside the caster. A downed ally keeps their countdown.","Ward":"Grant an adjacent ally five resistance until the next player phase.","Warp":"Send an adjacent ally to an open tile within four spaces of the caster.",
		game.StaffArts.TETHER_ART:"Pull an enemy two or three tiles away onto a free square beside the caster. Commanders hold their ground.",
		game.StaffArts.RIVET_ART:"Restore up to four uses to one item an adjacent ally holds."}
	var choices=[]
	var relocates=game.StaffArts.relocates(art)
	var forecast_discord=art=="Discord" and not game.Fog.active(game)
	for recipient in game.StaffArts.candidates(game,selected):
		if art==game.StaffArts.RIVET_ART:
			for repair in game.StaffArts.repair_choices(game,selected,recipient):
				choices.append({"unit":recipient,"id":"Repair_"+recipient.id+"_"+repair.item.id,
					"text":"%s · %s · %d to %d uses"%[recipient.name,repair.item.name,repair.before,repair.after],
					"action":cast_staff_art.bind(recipient,game.pos(recipient),repair.item.id)})
			continue
		var tiles=game.StaffArts.destinations(game,selected,recipient)
		if tiles.is_empty():continue
		var chance=game.Conditions.accuracy(game,selected,recipient,art)
		var description=art+" "+recipient.name
		if art==game.Conditions.WITHER or (art=="Restore" and recipient.has("unwithered_hp")):
			var limit=game.Conditions.wither_limit(recipient.max_hp) if art==game.Conditions.WITHER else int(recipient.unwithered_hp)
			description="%s · %d → %d max HP"%[recipient.name,recipient.max_hp,limit]
		if art=="Recall" and game.DeathDoor.downed(recipient):
			description+=" · %d phase%s left"%[recipient.bleed_turns,"" if recipient.bleed_turns==1 else "s"]
		if chance<100:description+=" · %d%%"%chance
		if relocates:description+=" · %d landing%s"%[tiles.size(),"" if tiles.size()==1 else "s"]
		var opening=""
		if forecast_discord:
			var order=tactics.preview_discord_order(game,recipient)
			if not order.is_empty():
				if not order.recipient.is_empty():opening="May attack %s if Discord lands."%order.recipient.name
				elif order.position==game.pos(recipient):opening="May hold position if Discord lands."
				else:opening="May move without attacking if Discord lands."
		choices.append({"unit":recipient,"id":"StaffTarget_"+recipient.id,"text":description,"opening":opening,
			"action":choose_staff_target.bind(recipient,tiles[0]) if relocates else cast_staff_art.bind(recipient,tiles[0])})
	var extra=choices.filter(func(choice):return not choice.get("opening","").is_empty()).size()
	var forecast_space=48.0+34.0*extra if extra>0 else 0.0
	var frame=staff_forecast_panel(art,help.get(art,game.Conditions.HELP.get(art,"")),choices.size(),1,forecast_space)
	var panel=scrolling_column(frame)
	if choices.is_empty():label_in(panel,"No eligible targets.",17)
	for choice in choices:
		var row=panel
		if not choice.get("opening","").is_empty():
			row=VBoxContainer.new();row.add_theme_constant_override("separation",3);panel.add_child(row)
		var command=button_in(row,choice.text,choice.action)
		command.name=choice.id;command.tooltip_text=choice.text
		command.alignment=HORIZONTAL_ALIGNMENT_LEFT
		command.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		command.icon=portraits.get_unit_portrait(choice.unit)
		command.expand_icon=true
		command.custom_minimum_size.y=48.0
		command.add_theme_constant_override("icon_max_width",40)
		command.add_theme_constant_override("h_separation",12)
		if not choice.get("opening","").is_empty():
			var hint=label_in(row,choice.opening,16,Color("624b31"))
			hint.name="DiscordOrder_"+choice.unit.id
			command.tooltip_text+="\n"+choice.opening+" Earlier actions can change the order."
	InterfaceSkin.title_action(button_in(frame,"Return to battle",show_battle)).grab_focus()

func choose_staff_target(recipient: Dictionary,tile: Vector2i):
	staff_recipient=recipient;drop_mode=true;target=null;cursor_visible=true;cursor_tile=tile
	show_battle()
	move_map_cursor(Vector2i.ZERO)

func focus_next_staff_landing():
	if selected==null or not drop_mode or staff_recipient.is_empty():return
	focus_next_map_point(game.StaffArts.destinations(game,selected,staff_recipient))

func show_group_staff():
	if selected==null or busy:return
	var rows=game.GroupStaff.forecast(game,selected)
	if rows.is_empty():return
	var frame=staff_forecast_panel(game.GroupStaff.ART,"Heal standing allies within three tiles.",rows.size(),2)
	var list=scrolling_column(frame)
	for row in rows:
		var line=HBoxContainer.new();line.add_theme_constant_override("separation",12);list.add_child(line)
		var recipient=label_in(line,row.unit.name,19)
		recipient.autowrap_mode=TextServer.AUTOWRAP_OFF;recipient.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		recipient.size_flags_horizontal=Control.SIZE_EXPAND_FILL;recipient.tooltip_text=row.unit.name
		var change=label_in(line,"%d to %d HP"%[row.before,row.after],20,Color("416957"))
		change.autowrap_mode=TextServer.AUTOWRAP_OFF
	var commands=HBoxContainer.new();commands.add_theme_constant_override("separation",8);frame.add_child(commands)
	InterfaceSkin.primary(button_in(commands,"Cast Gather light",cast_group_staff)).name="ConfirmGroupStaff"
	var back=InterfaceSkin.title_action(button_in(commands,"Return to battle",show_battle))
	for command in commands.get_children():command.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	back.grab_focus()

func cast_group_staff():
	if busy or selected==null or not action_save_ready():return
	var caster=selected;var before=game.progress_snapshot();var bonds=game.supports.state.duplicate(true)
	var rows=game.GroupStaff.cast(game,caster)
	if rows.is_empty():return
	busy=true;show_battle()
	if not checkpoint_action("staff_gather_light"):return
	skip_combat=false
	var previous_hp={}
	for row in rows:previous_hp[row.unit.id]=row.before
	var close_up=can_show_exchange(caster,caster)
	if close_up:await cinematic(caster,caster,[{"solo_staff":game.GroupStaff.ART}],previous_hp,{},false)
	if not skip_combat:
		await frame_map_action([caster]+rows.map(func(row):return row.unit),map_cue_padding("+12"))
	var actor=unit_nodes.get(caster.id)
	if not close_up and is_instance_valid(actor):
		actor.player.play("act","",true)
		await wait_for_map_contact(actor)
	for row in rows:
		var patient=unit_nodes.get(row.unit.id)
		if is_instance_valid(patient):patient.recover_health(float(row.after)/maxi(1,int(row.unit.max_hp)),false)
	if not skip_combat:
		await show_terrain_recovery(previous_hp,fighters.EquipmentVisuals.staff_core(game.GroupStaff.ITEM),game.GroupStaff.ART)
	if is_instance_valid(actor):actor.finish_move()
	if not game.Wear.usable(game,caster):announce_broken_gear([{"broken":game.item_for(caster).name}])
	await show_progress(before,bonds,caster.id)
	busy=false;finish_action()

func aim_field_staff(targets: Dictionary,fold=false):
	if busy or selected==null:return
	if targets.is_empty():return
	scout_targets=targets;folding_runner=fold;target=null;cursor_visible=true;cursor_tile=game.pos(selected)
	var focused=get_viewport().gui_get_focus_owner()
	if focused!=null:focused.release_focus()
	show_battle()

func cancel_scout_staff():
	scout_targets.clear();folding_runner=false;show_battle()

func can_show_aimed_staff(caster: Dictionary) -> bool:
	return can_show_exchange(caster,caster) and ImportedFighter.CharterStaff.GESTURES.has(CharterArt.identity(caster)) and debug_warden in selected_model_builders()

func cast_aimed_staff():
	if busy or selected==null or not scout_targets.has(cursor_tile) or not action_save_ready():return
	if folding_runner:
		await fold_paper_runner()
		return
	var caster=selected;var tile=cursor_tile
	var art=game.StaffArts.name_for(game,caster)
	if art==game.StaffArts.BRIAR_ART:
		await cast_briar_staff(caster,tile)
		return
	var mirror=art==game.StaffArts.MIRROR_ART
	var before_sight=game.Fog.sight(game)
	var charted={} if mirror else game.scouted_ground.duplicate()
	var before=game.progress_snapshot();var bonds=game.supports.state.duplicate(true)
	var prepared=take_forecast_fighters([caster])
	var changed=game.Decoy.raise(game,caster,tile) if mirror else game.StaffArts.kindle(game,caster,tile)
	if not changed:
		release_prepared_fighters(prepared);return
	busy=true;skip_combat=false;scout_targets.clear();cursor_visible=false
	if not checkpoint_action("staff_raise_decoy" if mirror else "staff_kindle_light"):
		release_prepared_fighters(prepared);return
	for overlay_name in ["LanternTargets","LanternPreviewArea","MapCursor"]:
		var overlay=markers.get_node_or_null(overlay_name)
		if overlay!=null:overlay.hide()
	update_side(before_sight)
	var close_up=can_show_aimed_staff(caster)
	if close_up:await cinematic(caster,caster,[{"solo_staff":art}],{},{},false,before_sight,prepared)
	else:release_prepared_fighters(prepared)
	var wide_view={}
	if not skip_combat:
		if mirror and close_up:
			wide_view=map_navigation.capture_view()
			await combat_wait(map_navigation.approach_combat(map_position(tile)+Vector3.UP*.44,.30,[],Vector3.ZERO,58.0))
		else:await frame_map_action([caster,{"x":tile.x,"y":tile.y}])
	var actor=unit_nodes.get(caster.id)
	if is_instance_valid(actor) and not skip_combat:
		if not close_up:
			actor.act_toward(tile,game.pos(caster));map_facings[caster.id]=actor.player.facing
			await wait_for_map_contact(actor)
		if not skip_combat:
			var light=preload("res://scripts/map_heal.gd").new();pieces.add_child(light)
			var point=map_position(tile)
			play_sfx("magic" if mirror else "heal")
			var tint=game.Decoy.TINT if mirror else game.Fog.STAFF_LIGHT
			var bloom=light.cast(map_release_point(actor),point+Vector3.UP*.44,point,not close_up,tint,art)
			var rise: Tween
			var spreading: Array[Tween]=[null]
			if mirror:
				var reflection=game.Decoy.figure(pieces,point,map_catalog)
				rise=game.Decoy.rise(reflection)
				rise.pause()
				light.arrived.connect(rise.play,CONNECT_ONE_SHOT)
			else:
				light.arrived.connect(func():spreading[0]=begin_light_spread(before_sight,tile,charted),CONNECT_ONE_SHOT)
			await combat_wait(bloom)
			if rise!=null and not skip_combat:await combat_wait(rise)
			await finish_light_spread(spreading[0])
			if is_instance_valid(light):light.queue_free()
	if not wide_view.is_empty():
		if not skip_combat:await combat_pause(.20)
		var reveal_view=map_navigation.capture_view()
		var pullback=map_navigation.return_from_combat(reveal_view,wide_view,.26)
		if not await combat_wait(pullback):map_navigation.apply_return(1.0,reveal_view,wide_view)
	cursor_visible=true;cursor_tile=tile
	refresh_pieces();show_battle()
	if not game.Wear.usable(game,caster):announce_broken_gear([{"broken":game.item_for(caster).name}])
	await show_progress(before,bonds,caster.id)
	busy=false;finish_action(before_sight)

func cast_briar_staff(caster: Dictionary,tile: Vector2i):
	var before=game.progress_snapshot()
	var bonds=game.supports.state.duplicate(true)
	var sight=game.Fog.sight(game) if game.Fog.active(game) else null
	if not game.Briar.grow(game,caster,tile):return
	var close_up=can_show_aimed_staff(caster)
	var prepared=take_forecast_fighters([caster]) if close_up else {}
	busy=true;skip_combat=false;scout_targets.clear();cursor_visible=false
	if not checkpoint_action("staff_raise_brambles"):
		release_prepared_fighters(prepared);return
	show_battle(sight)
	if close_up:
		await cinematic(caster,caster,[{"solo_staff":game.StaffArts.BRIAR_ART}],{},{},false,sight,prepared)
	if not skip_combat:await frame_map_action([caster,{"x":tile.x,"y":tile.y}])
	var actor=unit_nodes.get(caster.id)
	if not close_up and is_instance_valid(actor) and not skip_combat:
		actor.act_toward(tile,game.pos(caster));map_facings[caster.id]=actor.player.facing
		await wait_for_map_contact(actor)
	if not skip_combat:
		var patch=game.Briar.plant(scenery,pieces,map_position(tile))
		patch.scale=Vector3(.46,.09,.46)
		play_sfx("heal")
		var growth=patch.create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		growth.tween_property(patch,"scale",Vector3.ONE,.42)
		await combat_wait(growth)
	cursor_visible=true;cursor_tile=tile
	if is_instance_valid(terrain_card):terrain_card.inspect(game,tile)
	if not game.Wear.usable(game,caster):announce_broken_gear([{"broken":game.item_for(caster).name}])
	await show_progress(before,bonds,caster.id)
	busy=false
	await finish_action(sight)

func fold_paper_runner():
	var caster=selected;var tile=cursor_tile
	var before_sight=game.Fog.sight(game)
	if not game.Paper.fold(game,caster,tile):return
	busy=true;skip_combat=false;folding_runner=false;scout_targets.clear();cursor_visible=false
	if not checkpoint_action("fold_paper_runner"):return
	highlight(before_sight);update_side(before_sight)
	battle_hint.text="Tab · Skip folding";arrange_battle_hint()
	var wide_view=map_navigation.capture_view()
	var point=map_position(tile)
	var focus=map_position(game.pos(caster)).lerp(point,.64)+Vector3.UP*.30
	await combat_wait(map_navigation.approach_combat(focus,.30,[],Vector3.ZERO,57.0))
	var actor=unit_nodes.get(caster.id)
	if is_instance_valid(actor) and not skip_combat:
		actor.act_toward(tile,game.pos(caster));map_facings[caster.id]=actor.player.facing
		await wait_for_map_contact(actor)
	refresh_pieces(before_sight)
	var paper=unit_nodes.get(game.Paper.ID)
	if is_instance_valid(paper) and paper.visible and not skip_combat:
		play_sfx("folio-fold")
		var fold=scenery.Storybook.unfold_paper_runner(scenery,pieces,point,paper)
		await combat_wait(fold.motion)
		fold.node.queue_free()
		paper.scale=Vector3.ONE;paper.show()
	var close_view=map_navigation.capture_view()
	var pullback=map_navigation.return_from_combat(close_view,wide_view,.26,.14 if not skip_combat else 0.0)
	if not await combat_wait(pullback):map_navigation.apply_return(1.0,close_view,wide_view)
	cursor_visible=true;cursor_tile=tile
	skip_combat=false;busy=false
	await finish_action(before_sight,"%s folds a runner out of the page."%caster.name)

func present_decoy_break(enemy: Dictionary,tile: Vector2i):
	var reflection=pieces.get_node_or_null("MirrorDecoy") as Node3D
	if reflection==null:return
	var actor=unit_nodes.get(enemy.id)
	if is_instance_valid(actor) and actor.visible and not skip_combat:
		await frame_map_action([enemy,{"x":tile.x,"y":tile.y}])
		actor.act_toward(tile,game.pos(enemy));map_facings[enemy.id]=actor.player.facing
		await wait_for_map_contact(actor)
		play_sfx("guard")
	show_notice("The decoy shattered.")
	var shatter=create_tween()
	shatter.tween_property(reflection,"scale",Vector3(1.35,.04,1.35),.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	shatter.parallel().tween_property(reflection.get_node("Reflection"),"modulate:a",0.0,.19)
	await combat_wait(shatter)

func show_latch_staff():
	if busy or selected==null:return
	var sites=game.StaffArts.latch_targets(game,selected)
	if sites.is_empty():return
	var frame=staff_forecast_panel(game.StaffArts.LATCH_ART,"Open a gate for both armies.",sites.size(),1)
	var list=scrolling_column(frame)
	for site in sites:
		var gate=game.Winch.point(site.opens_tile)
		var command=button_in(list,"Open "+site.id.capitalize(),cast_latch_staff.bind(site))
		command.name="OpenGate_"+site.id;command.clip_text=true
		command.tooltip_text="%s · (%d, %d)"%[site.id.capitalize(),gate.x,gate.y]
		var warning=game.site_reserve_warning(site)
		if not warning.is_empty():command.tooltip_text+="\n"+warning
	InterfaceSkin.title_action(button_in(frame,"Return to battle",show_battle)).grab_focus()

func cast_latch_staff(site: Dictionary):
	if busy or selected==null or not action_save_ready():return
	var caster=selected;var before=game.progress_snapshot();var bonds=game.supports.state.duplicate(true)
	var art=game.StaffArts.LATCH_ART
	var sight=game.Fog.sight(game) if game.Fog.active(game) else null
	var result=game.release_latch(caster,site)
	if result.is_empty():return
	busy=true;skip_combat=false;show_battle(sight)
	if not checkpoint_action("staff_release_latch"):
		rebuild_terrain_map();show_battle();return
	var gate=game.Winch.point(result.opened)
	var close_up=ImportedFighter.CharterStaff.GESTURES.has(CharterArt.identity(caster)) and debug_warden in selected_model_builders() and can_show_exchange(caster,caster)
	if close_up:await cinematic(caster,caster,[{"solo_staff":art}],{},{},false,sight)
	var side_gate=scenery.CharterSteps.passage_node(world,site)
	var gate_wide={}
	if not skip_combat:
		if close_up and side_gate!=null:
			gate_wide=map_navigation.capture_view()
			var facing=side_gate.global_basis.z.normalized()
			if facing.dot(map_position(game.pos(caster))-side_gate.global_position)<0:facing=-facing
			var gate_focus=side_gate.global_position+Vector3.UP*.64
			await combat_wait(map_navigation.approach_combat(gate_focus,.30,[],facing.rotated(Vector3.UP,.25),27.0))
		else:await frame_map_action([caster,{"x":gate.x,"y":gate.y}])
	var actor=unit_nodes.get(caster.id)
	if is_instance_valid(actor) and not close_up and not skip_combat:
		actor.act_toward(gate,game.pos(caster));map_facings[caster.id]=actor.player.facing
		await wait_for_map_contact(actor)
	if not skip_combat:
		var light=preload("res://scripts/map_heal.gd").new();pieces.add_child(light)
		var color=fighters.EquipmentVisuals.staff_core(game.StaffArts.LATCH_ITEM)
		var mark=map_position(gate)
		var staff_flash=is_instance_valid(actor) and not close_up
		if staff_flash:play_sfx("magic")
		var origin=map_release_point(actor) if staff_flash else mark
		if await combat_wait(light.cast(origin,mark+Vector3.UP*.48,mark,staff_flash,color,art)):play_sfx("guard")
		if is_instance_valid(light):light.queue_free()
	if side_gate!=null and not skip_combat:await scenery.CharterSteps.swing_open(side_gate)
	if not gate_wide.is_empty():
		var gate_view=map_navigation.capture_view()
		if not skip_combat:await combat_pause(.20)
		var pullback=map_navigation.return_from_combat(gate_view,gate_wide,.25)
		if not await combat_wait(pullback):map_navigation.apply_return(1.0,gate_view,gate_wide)
	skip_combat=false
	rebuild_terrain_map()
	if not site.lines.is_empty():
		var read=[false]
		show_dialogue(site.lines,func():read[0]=true,"opening",game.chapter)
		while not read[0]:await get_tree().process_frame
	show_battle();show_notice(result.get("reserve_warning","Gate opened. Both armies can pass."))
	await show_progress(before,bonds,caster.id)
	busy=false;finish_action(sight)

func cast_staff_art(recipient: Dictionary,tile: Vector2i,gear_id=""):
	if busy or selected==null or not action_save_ready():return
	var caster=selected;var previous=recipient.duplicate(true);var art=game.StaffArts.name_for(game,caster)
	var before=game.progress_snapshot();var bonds=game.supports.state.duplicate(true)
	var relocates=game.StaffArts.relocates(art)
	var sight=game.Fog.sight(game) if relocates and game.Fog.active(game) else null
	var previous_objective=battle_objective_text() if sight!=null else ""
	var invocation=game.StaffArts.resolve(game,caster,recipient,tile,gear_id)
	if invocation.is_empty():return
	staff_recipient={};drop_mode=false
	busy=true;skip_combat=false
	show_battle(sight if invocation.landed else null)
	if sight!=null and invocation.landed:objective_label.text=previous_objective
	if not checkpoint_action("staff_"+art.to_lower().replace(" ","_")):return
	if relocates:
		var close_up=ImportedFighter.CharterStaff.GESTURES.has(CharterArt.identity(caster)) and debug_warden in selected_model_builders() and can_show_exchange(caster,previous)
		if invocation.landed:
			var figure=unit_nodes.get(recipient.id)
			if is_instance_valid(figure):figure.position=map_position(game.pos(previous))
		if close_up:await cinematic(caster,previous,[{"solo_staff":art,"staff_transfer":invocation.landed}],{},{},false,sight)
		if not skip_combat:
			if invocation.landed:await present_staff_transfer(caster,previous,recipient,art,not close_up)
			else:
				play_sfx("guard");await map_heal_feedback(caster,previous,0,false,CombatHeal.RESISTED,not close_up)
	else:await staff_healing(caster,recipient,0,before,art if invocation.landed else CombatHeal.RESISTED,{},invocation)
	refresh_pieces()
	if relocates:
		skip_combat=false;show_battle()
		if not game.Wear.usable(game,caster):announce_broken_gear([{"broken":game.item_for(caster).name}])
	await show_progress(before,bonds,caster.id)
	busy=false;finish_action(sight if invocation.landed else null)
	if invocation.has("repair"):
		var repair=invocation.repair
		show_notice("%s restored %d uses to %s."%[caster.name,repair.after-repair.before,repair.item.name])

func present_staff_transfer(caster: Dictionary,previous: Dictionary,recipient: Dictionary,art: String,cast_on_map: bool):
	var actor=unit_nodes.get(caster.id)
	var traveler=unit_nodes.get(recipient.id)
	var start=map_position(game.pos(previous))
	var finish=map_position(game.pos(recipient))
	var wide_view={}
	var frame=map_navigation.safe_rect().grow(-36)
	if art==game.StaffArts.TETHER_ART and not cast_on_map and is_instance_valid(actor) and is_instance_valid(traveler) and frame.has_area():
		wide_view=map_navigation.capture_view()
		actor.face_toward(game.pos(previous),game.pos(caster));map_facings[caster.id]=actor.player.facing
		map_navigation.focus_subjects([actor,traveler],frame,10.5)
		await combat_wait(map_navigation.motion)
	else:await frame_map_action([caster,previous,recipient],map_cue_padding(art))
	if not skip_combat and cast_on_map and is_instance_valid(actor):
		var toward=game.pos(recipient) if art=="Warp" else game.pos(previous)
		actor.act_toward(toward,game.pos(caster));map_facings[caster.id]=actor.player.facing
		await wait_for_map_contact(actor)
	if not skip_combat:
		var tip=map_release_point(actor) if is_instance_valid(actor) else map_position(game.pos(caster))+camera.global_basis.y*.55
		var hue=fighters.EquipmentVisuals.staff_core(game.item_for(caster).id)
		var transfer=MapStaffTransfer.new();pieces.add_child(transfer)
		var motion=transfer.play(art,tip,start,finish,traveler,hue,cast_on_map)
		var cue=map_recovery_label(recipient,art,26)
		cue.name="MapStaffTransferCue";cue.add_theme_color_override("font_color",hue.lightened(.38))
		motion.parallel().tween_property(cue,"modulate:a",0.0,.26).set_delay(.68)
		play_sfx("magic" if cast_on_map else "heal")
		await combat_wait(motion)
		cue.queue_free();transfer.queue_free()
	if is_instance_valid(actor):actor.finish_move()
	if not wide_view.is_empty():
		var close_view=map_navigation.capture_view()
		var pullback=map_navigation.return_from_combat(close_view,wide_view,.24)
		if not await combat_wait(pullback):map_navigation.apply_return(1.0,close_view,wide_view)

func show_rally_order():
	if busy or selected==null:return
	var recipients=game.Rallies.targets(game,selected)
	if recipients.is_empty():return
	var order=game.Rallies.for_unit(game,selected)
	screen="rally_order";reset_ui()
	var plate=PanelContainer.new();plate.name="RallyOrderPreview";ui.add_child(plate)
	plate.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	plate.offset_left=-352;plate.offset_right=-22;plate.offset_top=118;plate.offset_bottom=118
	var list=VBoxContainer.new();list.add_theme_constant_override("separation",8);plate.add_child(list)
	label_in(list,order.name,29,GOLD)
	label_in(list,"%s +%d until the next player phase."%[order.stat,order.amount],17)
	for ally in recipients:
		label_in(list,ally.name+" · "+game.class_name_for(ally),17,GOLD)
	label_in(list,"%s spends one action."%selected.name,16)
	button_in(list,"Give the order",issue_rally_order).name="ConfirmRallyOrder"
	button_in(list,"Return to battle",show_battle).grab_focus()

func issue_rally_order():
	if busy or selected==null or not action_save_ready():return
	var captain=selected
	var order=game.Rallies.for_unit(game,captain)
	var recipients=game.Rallies.issue(game,captain)
	if recipients.is_empty():return
	busy=true;skip_combat=false;show_battle()
	if not checkpoint_action("rally_order"):return
	var caption="%s +%d"%[order.stat,order.amount]
	await frame_map_action([captain]+recipients,map_cue_padding(caption))
	var mark=MapOverlay.tiles(markers,recipients.map(func(ally):return game.pos(ally)),Color(order.color,.46),.065,"RallyTiles",map_height)
	var cues=[]
	var fade=create_tween().set_parallel(true)
	for ally in recipients:
		var cue=map_recovery_label(ally,caption,23)
		cue.add_theme_color_override("font_color",order.color.lightened(.25));cues.append(cue)
		fade.tween_property(cue,"position:y",cue.position.y-17,.54)
		fade.tween_property(cue,"modulate:a",0.0,.24).set_delay(.30)
	play_sfx("select")
	await combat_wait(fade)
	for cue in cues:cue.queue_free()
	if is_instance_valid(mark):mark.queue_free()
	busy=false;finish_action()

func show_battalion_order():
	if selected==null or not game.Battalions.ready(game,selected):return
	screen="battalion_order";reset_ui()
	var panel=menu_panel(740)
	var company=game.Battalions.COMPANIES[selected.battalion]
	label_in(panel,company.order,36,GOLD)
	label_in(panel,company.name+" · "+selected.name+" · One order this battle",18,GOLD)
	label_in(panel,company.brief,18)
	var list=scrolling_column(panel)
	var options=game.Battalions.FACINGS.keys() if selected.battalion=="wardens" else [""]
	var first: Button
	for facing in options:
		var rows=game.Battalions.forecast(game,selected,facing)
		if rows.is_empty():continue
		if facing!="":label_in(list,"Face "+facing.to_lower(),23,GOLD)
		for row in rows:
			var effect="+2 movement" if row.get("guide",false) else "%d → %d HP"%[row.unit.hp,row.hp]
			if row.get("pin",false):effect+=" · pinned"
			label_in(list,"%s · %s · %s"%[row.unit.name,ValleyBattle.survey_mark(game.pos(row.unit)),effect],18)
		var issue=button_in(list,"Give order"+(" · "+facing if facing!="" else ""),issue_battalion_order.bind(facing))
		issue.name="GiveOrder"+facing
		if first==null:first=issue
	if first==null:label_in(list,"No fighters in this formation can benefit or be affected here.",19)
	var back=button_in(panel,"Return to battle",show_battle)
	if first!=null:first.grab_focus()
	else:back.grab_focus()

func issue_battalion_order(facing: String):
	if selected==null or busy or not action_save_ready():return
	var captain=selected
	var company=game.Battalions.COMPANIES[captain.battalion]
	var rows=game.Battalions.forecast(game,captain,facing)
	var captions=[]
	for row in rows:
		var caption="MOV +2" if row.get("guide",false) else "%+d HP"%int(row.hp-row.unit.hp)
		if row.get("pin",false):caption="Pinned" if row.hp==row.unit.hp else caption+" · Pinned"
		captions.append(caption)
	if not game.Battalions.order(game,captain,facing):return
	if not checkpoint_action("gambit"):return
	busy=true;skip_combat=false
	show_battle()
	var fighters_in_order=rows.map(func(row):return row.unit)
	await frame_map_action([captain]+fighters_in_order,map_cue_padding("−4 HP · Pinned"))
	var tint=preload("res://scripts/company_pennant.gd").DYES[captain.battalion].lightened(.3)
	var marked=MapOverlay.tiles(markers,fighters_in_order.map(func(unit):return game.pos(unit)),Color(tint,.56),.068,"GambitSquares",map_height)
	var labels=[]
	var fade=create_tween().set_parallel(true)
	for index in rows.size():
		var cue=map_recovery_label(rows[index].unit,captions[index],21)
		cue.add_theme_color_override("font_color",tint.lightened(.36));labels.append(cue)
		fade.tween_property(cue,"position:y",cue.position.y-18,.56)
		fade.tween_property(cue,"modulate:a",0.0,.26).set_delay(.30)
	play_sfx("select")
	await combat_wait(fade)
	for cue in labels:cue.queue_free()
	if is_instance_valid(marked):marked.queue_free()
	busy=false;finish_action();show_notice(company.name+" · "+company.order)

func show_rally_song():
	if selected==null:return
	var listeners=FieldAssists.chorus(game,selected)
	if listeners.is_empty():return
	screen="rally_song";reset_ui()
	var frame=menu_panel(680);var list=scrolling_column(frame)
	label_in(list,"Millwheel Round",32,GOLD)
	label_in(list,"The company can sing this round once per battle. These allies will be ready to act again.",19)
	for unit in listeners:label_in(list,unit.name+" · "+game.class_name_for(unit),22,GOLD)
	button_in(frame,"Sing with "+selected.name,func():
		if not action_save_ready():return
		var refreshed=FieldAssists.sing(game,selected)
		if refreshed.is_empty() or not checkpoint_action("rally_song"):return
		play_sfx("mill-round")
		show_battle();show_notice("Ready again · "+", ".join(refreshed.map(func(unit):return unit.name)))
		finish_action())
	button_in(frame,"Return to battle",show_battle)

func show_field_armory():
	if busy or selected==null:return
	var site=game.Armory.station(game,selected)
	if site.is_empty():return
	screen="field_armory";reset_ui()
	var frame=menu_panel(680,false,226+site.armory.items.size()*55);var list=scrolling_column(frame)
	label_in(list,site.armory.name,32,GOLD)
	label_in(list,"%d ingots held · %d/%d pack slots"%[game.Workshop.ingots(game),game.Supply.pack(game,selected).size(),game.Supply.CAPACITY],18)
	label_in(list,"Buy one item. It goes into %s’s pack and spends their action."%selected.name,17)
	var price="%d ingot%s"%[site.armory.price,"" if site.armory.price==1 else "s"]
	for id in site.armory.items:
		var item=game.Supply.stock_item(game,id)
		var title=weapon_label(list,item.kind,item.name,20,id)
		var buy=button_in(title.get_parent(),"Buy · "+price,buy_field_armory.bind(site,id),not game.Armory.can_buy(game,selected,site,id))
		buy.custom_minimum_size.x=160;buy.tooltip_text="Buy "+item.name
		buy.name="BuyArmory_"+id
	button_in(frame,"Return to battle",show_battle).grab_focus()

func buy_field_armory(site: Dictionary,item: String):
	if busy or screen!="field_armory" or selected==null or not action_save_ready():return
	if not game.Armory.buy(game,selected,site,item):return
	var notice=selected.name+" acquired "+game.Supply.stock_item(game,item).name+"."
	target=null;attack_with_art=false
	show_battle()
	if not checkpoint_action("field_armory"):return
	if site.lines.is_empty():
		show_notice(notice);finish_action();return
	busy=true
	show_dialogue(site.lines,func():
		busy=false;show_battle();show_notice(notice);finish_action(),"opening",game.chapter)

func show_field_pack():
	if selected==null or not game.can_act(selected) or not game.Supply.field_equipment_enabled(game,selected):return
	screen="field_pack";reset_ui()
	var convoy=game.trials.flags.convoy
	var items=game.Supply.field_items(game,selected)
	var partners=[]
	var height=148+50*items.size()
	for ally in game.living("player"):
		var trades=game.Supply.options(game,selected,ally)
		if trades.is_empty():continue
		partners.append({"ally":ally,"trades":trades})
		height+=36+50*trades.size()
	var frame=menu_panel(500,false,minf(620,height),true)
	frame.get_parent().name="FieldPackPanel"
	var banner=PanelContainer.new();banner.add_theme_stylebox_override("panel",InterfaceSkin.sheet(true,12,7));frame.add_child(banner)
	var title_row=HBoxContainer.new();title_row.add_theme_constant_override("separation",10);banner.add_child(title_row)
	var portrait=TextureRect.new()
	portrait.texture=portraits.get_unit_portrait(selected)
	portrait.custom_minimum_size=Vector2(42,48)
	portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.mouse_filter=Control.MOUSE_FILTER_IGNORE;title_row.add_child(portrait)
	var title=VBoxContainer.new();title.add_theme_constant_override("separation",0)
	title.size_flags_horizontal=Control.SIZE_EXPAND_FILL;title_row.add_child(title)
	label_in(title,"Field pack" if convoy else "Field weapons",23,InterfaceSkin.LIGHT).add_theme_font_override("font",InterfaceSkin.display())
	var details=selected.name
	if convoy:details+=" · %d/%d carried"%[game.Supply.pack(game,selected).size(),game.Supply.CAPACITY]
	var owner=label_in(title,details,16,InterfaceSkin.GOLD)
	owner.autowrap_mode=TextServer.AUTOWRAP_OFF;owner.clip_text=true;owner.tooltip_text=details
	var list=scrolling_column(frame)
	list.add_theme_constant_override("separation",7)
	for id in items:
		var item=game.equipment[game.equipment.find_custom(func(entry):return entry.id==id)]
		var compatible=game.can_wield(selected,item.kind)
		var trained=game.Workshop.trained(game,selected,item)
		var usable=not game.trials.flags.durability or game.Wear.remaining(game,selected,item)!=0
		var caption=game.Supply.item_label(game,game.Supply.record(selected,id))
		var rank=game.Workshop.GRADES[game.Workshop.requirement(item)]
		var verb="Equipped · " if selected.item==id else "Carrying · " if not compatible else "Rank %s required · "%rank if not trained else "Broken · " if not usable else "Equip "
		var action=button_in(list,verb+caption,func():
			if action_save_ready() and game.Supply.equip_field(game,selected,id) and checkpoint_action("equip"):
				show_battle()
		,not compatible or not trained or not usable or selected.item==id)
		action.name="FieldEquip_"+id
		action.icon=WeaponIcons.get_item_icon(item.id,item.kind);action.add_theme_constant_override("icon_max_width",24)
		action.alignment=HORIZONTAL_ALIGNMENT_LEFT;action.clip_text=true;action.tooltip_text=action.text
	for partner in partners:
		var ally=partner.ally
		label_in(list,"Trade with "+ally.name,20,GOLD)
		for trade in partner.trades:
			var give=game.Supply.item_label(game,game.Supply.record(selected,trade.give))
			var take=game.Supply.item_label(game,game.Supply.record(ally,trade.take))
			var caption="Give "+give if take.is_empty() else "Take "+take if give.is_empty() else "Swap "+give+" for "+take
			var offer=button_in(list,caption,func():
				if action_save_ready() and game.Supply.trade(game,selected,ally,trade.give,trade.take) and checkpoint_action("trade_equipment"):
					show_battle()
					finish_action())
			offer.alignment=HORIZONTAL_ALIGNMENT_LEFT;offer.clip_text=true
			offer.tooltip_text=caption+". Trade spends "+selected.name+"’s action."
	var back=button_in(frame,"Return to battle",show_battle)
	back.name="FieldPackReturn";back.grab_focus()

func show_field_assists():
	if selected==null or not game.can_act(selected):return
	var assists=[]
	var height=152.0
	for ally in game.living("player"):
		var choices=FieldAssists.choices(game,selected,ally)
		if choices.is_empty():continue
		assists.append({"ally":ally,"commands":choices})
		height+=38+50*choices.size()
	screen="field_assists";reset_ui()
	var frame=menu_panel(720,false,minf(600,height));var panel=scrolling_column(frame)
	label_in(panel,selected.name+" · Assist an ally",32,GOLD)
	for entry in assists:
		var ally=entry.ally
		label_in(panel,ally.name+" · "+game.class_name_for(ally),22,GOLD)
		for command in entry.commands:
			if command in ["smite","reposition"]:
				var title: String=FieldAssists.LABELS[command]
				button_in(panel,title,show_two_tile_assist.bind(ally,command)).name="Plan"+title+"_"+ally.id
				continue
			if command=="withdraw":
				button_in(panel,FieldAssists.LABELS[command],show_withdrawal_forecast.bind(ally)).name="PlanWithdrawal_"+ally.id
				continue
			var description=""
			match command:
				"give_passenger","take_passenger":
					var sender=selected if command=="give_passenger" else ally
					var receiver=ally if command=="give_passenger" else selected
					var passenger=game.DeathDoor.passenger(game,sender)
					description=" "+passenger.name+" · "+receiver.name+" "+("leads" if passenger.get("paired",false) else "carries")
				"teach_lesson":
					var lesson=game.Lessons.LESSONS[game.Lessons.BY_CLASS[selected.job]]
					description=" "+lesson.name+" · "+lesson.text
				"pair":description=" · "+ally.name+" leads (+2 "+game.Pair.CLASS_STATS.get(selected.job,"ATK")+")"
				"shove":
					var destination=game.pos(ally)*2-game.pos(selected)
					description=" to (%d, %d)"%[destination.x,destination.y]
				"swap":description=" positions"
				"interpose":description=" · %d HP if hit"%game.FieldGuard.cost(selected)
				"refresh":description=" · act again"
				"supply":description=" · %d → %d"%[ally.potions,ally.potions+1]
			var action=button_in(panel,FieldAssists.LABELS[command]+description,func():perform_field_assist(ally,command))
			if command=="interpose":
				action.name="Interpose_"+ally.id
				action.tooltip_text="Spend one action to cover %s. The first enemy hit costs the Knight HP. Stay adjacent through the enemy phase."%ally.name
	button_in(frame,"Return to battle",show_battle)

func perform_field_assist(ally: Dictionary,command: String):
	if busy or selected==null or not action_save_ready():return
	if not FieldAssists.apply(game,selected,ally,command):return
	if not checkpoint_action(command):return
	play_sfx("heal" if command=="refresh" else "select")
	show_battle()
	finish_action()

func show_withdrawal_forecast(ally: Dictionary):
	if busy or selected==null:return
	var plan=FieldAssists.withdrawal(game,selected,ally)
	if plan.is_empty():return
	screen="withdrawal";reset_ui()
	var frame=menu_panel(375,false,294,true)
	frame.get_parent().name="WithdrawalForecast"
	label_in(frame,"Covering withdrawal",28,GOLD)
	label_in(frame,"%s steps back and %s follows."%[selected.name,ally.name],20)
	var passenger=game.DeathDoor.passenger(game,ally)
	if passenger!=null:
		label_in(frame,passenger.name+(" moves with the pair." if passenger.get("paired",false) else " stays with "+ally.name+"."),18)
	label_in(frame,selected.name+" spends an action.",17)
	var confirm=InterfaceSkin.primary(button_in(frame,"Withdraw together",perform_withdrawal.bind(ally)))
	confirm.name="ConfirmWithdrawal"
	button_in(frame,"Return to assists",close_field_assist_forecast).grab_focus()
	highlight(game.Fog.sight(game))
	var preview=Node3D.new();preview.name="WithdrawalPreview";markers.add_child(preview)
	MapOverlay.tiles(preview,[plan.leader_to],Color(.27,.74,.68,.54),.039,"LeaderLanding",map_height)
	MapOverlay.tiles(preview,[plan.ally_to],Color(.97,.70,.29,.49),.041,"AllyLanding",map_height)
	MapOverlay.route(preview,[plan.leader_from,plan.leader_to],map_height)
	MapOverlay.route(preview,[plan.ally_from,plan.ally_to],map_height)
	var points=[map_position(plan.leader_to),map_position(plan.ally_from)+Vector3.UP*1.1]
	map_navigation.frame_action(points,frame.get_parent().get_global_rect())

func close_field_assist_forecast():
	show_field_assists()
	highlight()

func perform_withdrawal(ally: Dictionary):
	if busy or selected==null or not action_save_ready():return
	var leader=selected
	var plan=FieldAssists.withdrawal(game,leader,ally)
	if plan.is_empty():close_field_assist_forecast();return
	var before=game.Fog.sight(game) if game.Fog.active(game) else null
	if not FieldAssists.apply(game,leader,ally,"withdraw"):return
	busy=true;skip_combat=false
	show_battle(before)
	if not checkpoint_action("withdrawal"):show_battle();return
	battle_hint.text="Tab · Skip withdrawal";arrange_battle_hint()
	play_sfx("guard")
	var motion=create_tween().set_parallel(true)
	for order in [[leader,plan.leader_from,plan.leader_to],[ally,plan.ally_from,plan.ally_to]]:
		var unit=order[0];var figure=unit_nodes.get(unit.id)
		if not is_instance_valid(figure):continue
		var from: Vector2i=order[1];var to: Vector2i=order[2]
		var start=map_position(from);var finish=map_position(to);var crossing=MapSurface.crossing(start,finish)
		figure.position=start;figure.face_step(from-to)
		map_facings[unit.id]=figure.player.facing
		var delay=.0 if unit==leader else .065
		motion.tween_method(func(progress: float):
			figure.position=start.lerp(crossing,progress*2.0) if progress<.5 else crossing.lerp(finish,(progress-.5)*2.0)
			,0.0,1.0,.38).set_delay(delay)
	await combat_wait(motion)
	skip_combat=false;busy=false
	show_battle()
	if before==null:show_notice("Withdrew together.")
	await finish_action(before,"Withdrew together.")

func show_two_tile_assist(ally: Dictionary,command: String):
	if busy or selected==null:return
	var path=FieldAssists.two_tile_path(game,selected,ally,command)
	if path.is_empty():return
	var title: String=FieldAssists.LABELS[command]
	screen=command;reset_ui()
	var frame=menu_panel(375,false,294,true)
	frame.get_parent().name=title+"Forecast"
	var destination: Vector2i=path.back()
	var across_water=game.terrain(path[1])=="~"
	label_in(frame,title,28,GOLD)
	var move_text="%s crosses the water to (%d, %d)." if across_water else "%s moves two tiles to (%d, %d)."
	var move_description=move_text%[ally.name,destination.x,destination.y]
	if command=="reposition":
		move_description="%s moves past %s to (%d, %d)." % [ally.name,selected.name,destination.x,destination.y]
	label_in(frame,move_description,20)
	var action=ally.name+" has already acted." if ally.acted else ally.name+" can still act." if ally.get("moved",false) else ally.name+" can still move and act."
	label_in(frame,selected.name+" spends an action. "+action,17)
	var passenger=game.DeathDoor.passenger(game,ally)
	if passenger!=null:label_in(frame,passenger.name+" goes with "+ally.name+".",18)
	InterfaceSkin.primary(button_in(frame,"Confirm "+title,perform_two_tile_assist.bind(ally,command))).name="Confirm"+title
	button_in(frame,"Return to assists",close_field_assist_forecast).grab_focus()
	highlight(game.Fog.sight(game))
	var preview=Node3D.new();preview.name=title+"Preview";markers.add_child(preview)
	MapOverlay.tiles(preview,[destination],Color(.27,.74,.68,.54),.039,title+"Landing",map_height)
	MapOverlay.route(preview,[path.front(),destination],map_height)
	var points=[map_position(path.front())+Vector3.UP*1.1,map_position(destination)]
	map_navigation.frame_action(points,frame.get_parent().get_global_rect())

func perform_two_tile_assist(ally: Dictionary,command: String):
	if busy or selected==null or not action_save_ready():return
	var leader=selected
	var path=FieldAssists.two_tile_path(game,leader,ally,command)
	if path.is_empty():close_field_assist_forecast();return
	var before=game.Fog.sight(game) if game.Fog.active(game) else null
	var repositioning=command=="reposition"
	var across_water=game.terrain(path[1])=="~"
	var height=.13 if repositioning else .62 if across_water else .30
	if not FieldAssists.apply(game,leader,ally,command):return
	busy=true;skip_combat=false
	show_battle(before)
	if not checkpoint_action(command):show_battle();return
	battle_hint.text="Tab · Skip "+FieldAssists.LABELS[command];arrange_battle_hint()
	var from: Vector2i=path.front()
	var to: Vector2i=path.back()
	var helper=unit_nodes.get(leader.id)
	if is_instance_valid(helper):helper.act_toward(from,game.pos(leader))
	var figure=unit_nodes.get(ally.id)
	if is_instance_valid(figure):
		figure.position=map_position(from)
		figure.face_step(to-from)
		map_facings[ally.id]=figure.player.facing
		var start=figure.position;var finish=map_position(to)
		var arc=Vector3.UP*height
		if repositioning:arc+=(finish-start).cross(Vector3.UP).normalized()*.54
		var motion=create_tween()
		motion.tween_method(func(weight: float):
			if is_instance_valid(figure):figure.position=start.lerp(finish,weight)+arc*sin(PI*weight)
			,0.0,1.0,.36)
		play_sfx("guard")
		await combat_wait(motion)
	var message=ally.name+" reached the far bank." if across_water else ally.name+" moved two tiles."
	if repositioning:message=ally.name+" moved past "+leader.name+"."
	skip_combat=false;busy=false
	show_battle()
	if before==null:show_notice(message)
	await finish_action(before,message)

func show_triage(focus_patient: Dictionary={}):
	if selected==null or not game.can_act(selected):return
	screen="triage";reset_ui()
	var focused=not focus_patient.is_empty()
	var frame=menu_panel(590,false,410.0)
	frame.get_parent().name="TriagePanel"
	var banner=PanelContainer.new()
	banner.add_theme_stylebox_override("panel",InterfaceSkin.sheet(true,14,8))
	frame.add_child(banner)
	var heading=HBoxContainer.new()
	heading.add_theme_constant_override("separation",12);banner.add_child(heading)
	var title=label_in(heading,"Rescue & triage",30,InterfaceSkin.LIGHT)
	title.autowrap_mode=TextServer.AUTOWRAP_OFF
	title.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var rescuer=label_in(heading,selected.name,22,InterfaceSkin.GOLD)
	rescuer.name="TriageRescuer"
	rescuer.autowrap_mode=TextServer.AUTOWRAP_OFF
	var name_width=rescuer.get_theme_font("font").get_string_size(selected.name,HORIZONTAL_ALIGNMENT_LEFT,-1,22).x
	rescuer.custom_minimum_size.x=minf(180,ceilf(name_width)+2)
	rescuer.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	rescuer.tooltip_text=selected.name
	rescuer.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	rescuer.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	var panel=scrolling_column(frame)
	var carrying_text="Carrying pauses bleeding." if game.trials.flags.rescue_load else "Carrying pauses bleeding and reduces movement by two."
	label_in(panel,carrying_text+" Revived allies have spent their action.",17)
	var commands: Array[Button]=[]
	for patient in game.units:
		if focused and patient.id!=focus_patient.id:continue
		var downed=game.DeathDoor.downed(patient)
		var rescue=game.DeathDoor.can_rescue(game,selected,patient)
		var revive=game.can_heal(selected,patient) and (downed or not patient.get("carried_by","").is_empty())
		var revival_blocked=downed and not game.DeathDoor.can_recover(game,patient) and selected.weapon=="staff" and game.in_weapon_range(selected,maxi(1,game.distance(selected,patient)))
		if downed and (focused or rescue or revive or revival_blocked):add_triage_patient(panel,patient)
		if rescue:
			if game.trials.flags.rescue_load:
				label_in(panel,"Load −%d movement"%game.DeathDoor.carry_cost(game,selected,patient),18,GOLD).name="RescueLoad_"+patient.id
			var lift=button_in(panel,"Rescue "+patient.name,func():rescue_ally(patient))
			lift.tooltip_text="Spend this ally’s action to carry "+patient.name+"."
			commands.append(lift)
		if game.DeathDoor.can_stabilize(game,selected,patient):
			var dress=button_in(panel,"Stabilize %s · 1 tonic"%patient.name,stabilize_ally.bind(patient))
			dress.name="Stabilize_"+patient.id
			dress.tooltip_text="Spend this action and one field tonic to give %s one more phase. They stay downed on their tile."%patient.name
			commands.append(dress)
		if revive:
			var order="Heal partner " if patient.get("paired",false) else "Heal carried " if not patient.get("carried_by","").is_empty() else "Revive "
			commands.append(button_in(panel,order+patient.name,func():heal_carried_ally(patient)))
		elif revival_blocked:
			label_in(panel,"No adjacent tile is free for %s to stand. Rescue them or clear a tile first."%patient.name,17)
	var carried=game.DeathDoor.passenger(game,selected)
	if carried!=null and not carried.get("paired",false):
		var load=" · Load −%d movement"%game.DeathDoor.carry_cost(game,selected,carried) if game.trials.flags.rescue_load else ""
		label_in(panel,"Carrying "+carried.name+load,22,GOLD)
		var blocked=game.DeathDoor.drop_positions(game,selected).is_empty()
		var drop=button_in(panel,"Choose drop tile",begin_drop,blocked)
		if blocked:label_in(panel,"No adjacent tile is free. Move to an open space before dropping your ally.",17)
		else:commands.append(drop)
	var return_button=InterfaceSkin.title_action(button_in(frame,"Return to battle",show_battle))
	if commands.is_empty():return_button.grab_focus()
	else:InterfaceSkin.primary(commands[0]).grab_focus()

func add_triage_patient(panel: VBoxContainer,patient: Dictionary):
	var phases=int(patient.get("bleed_turns",0))
	var remaining="%d player phase%s left"%[phases,"" if phases==1 else "s"]
	var timing=remaining if patient.get("carried_by","").is_empty() else "Bleeding paused · "+remaining
	if patient.get(game.DeathDoor.STABILIZED,false):timing+=" · Dressed"
	var row=HBoxContainer.new()
	row.add_theme_constant_override("separation",12);panel.add_child(row)
	var portrait=TextureRect.new();portrait.name="TriagePortrait";portrait.texture=portraits.get_unit_portrait(patient)
	portrait.custom_minimum_size=Vector2(58,70);portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;portrait.mouse_filter=Control.MOUSE_FILTER_IGNORE;row.add_child(portrait)
	var patient_name=label_in(row,patient.name+" · "+timing,22,GOLD)
	patient_name.name="TriagePatient";patient_name.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	patient_name.vertical_alignment=VERTICAL_ALIGNMENT_CENTER

func show_phase_losses():
	if screen!="battle" or busy:return
	var patients=allies_bleeding_out(downed_allies())
	if patients.is_empty():return
	map_navigation.stop();screen="phase_losses";reset_ui()
	var frame=menu_panel(740)
	label_in(frame,"Before ending the phase",34,GOLD)
	label_in(frame,"These allies will bleed out when the player phase ends. Rescue pauses bleeding. Staff healing revives them.",19)
	var details=scrolling_column(frame)
	var pending_move=selected!=null and origin!=null and not game.action_saves
	if pending_move:label_in(details,"Undo %s’s move to check other allies."%selected.name,16)
	var aid=tactics.phase_aid_choices(game,patients,selected.id if pending_move else "")
	var leader_lost=game.leader_fall_is_defeat() and patients.any(func(unit):return unit.id=="lyra")
	if not leader_lost and patients.any(func(unit):return game.trials.records_sacrifice(game,unit)):
		if game.standing_company().any(func(unit):return game.trials.extends_sacrifice_opening(game,unit)):
			label_in(details,"Surviving allies gain +%d attack through player turn %d."%[game.trials.sacrifice_tuning.attack,game.turn+1],19,GOLD).name="PhaseLossOpening"
	for patient in patients:
		label_in(details,patient.name,24,GOLD)
		if patient.id=="lyra" and leader_lost:
			var retry=game.trials.restart_preview(game)
			var rally=game.content.chapters[retry.chapter]
			var destination=rally.place if not rally.place.is_empty() else rally.title
			var summary="Defeat. Regroup at %s in Chapter %02d."%[destination,retry.chapter+1]
			if game.trials.flags.reset_pressure:summary+=" Retry pressure %d → %d."%[game.trials.pressure,retry.pressure]
			label_in(details,summary,18).name="PhaseLoss_lyra"
		else:
			var fate="Withdraws for this battle."
			if game.permadeath:
				fate="Permanent loss, recorded this phase." if game.commits_losses_during_battle() else "Permanent loss if you win the battle."
				if game.trials.awards_legacy_credit(game,patient):fate+=" Legacy supply credit +1."
			elif game.trials.records_sacrifice(game,patient) and game.trials.has_recovery_cost():
				fate+=" Recovery deployment starts at %d/%d HP with %s."%[
					game.trials.recovery_health(patient),patient.max_hp,game.trials.recovery_supplies(true)]
			label_in(details,fate,18).name="PhaseLoss_"+patient.id
		if aid[patient.id].is_empty():
			label_in(details,"Out of reach for the selected ally." if pending_move else "Out of reach for ready allies this phase.",16)
		for option in aid[patient.id]:
			var distance="in range" if option.cost==0 else "%d movement"%option.cost
			var caption="%s · %s · %s"%[option.name,option.action.capitalize(),distance]
			var guide=button_in(details,caption,guide_phase_aid.bind(option,patient))
			guide.name="PhaseAid_%s_%s_%s"%[patient.id,option.ally,option.action]
			guide.tooltip_text="Select %s and point to a tile for this action."%option.name
	if leader_lost and game.trials.restart_preview(game).chapter<game.chapter:
		button_in(frame,"Preview rally company",show_rally_company).name="PreviewRallyCompany"
	if game.trials.release_rules and (game.permadeath or leader_lost):
		var caption="End phase · Defeat" if leader_lost else "End phase · %d permanent loss%s"%[patients.size(),"" if patients.size()==1 else "es"]
		var commit=button_in(frame,caption,func():
			if screen!="phase_losses":return
			show_battle()
			end_turn(false,true))
		commit.name="ConfirmPhaseLosses"
		commit.add_theme_color_override("font_color",Color("793635"))
	button_in(frame,"Return to battle [Esc]",close_phase_losses).grab_focus()

func close_phase_losses():
	show_battle()
	side.get_node("ReviewPhaseLosses").grab_focus()

func guide_phase_aid(option: Dictionary,patient: Dictionary):
	if screen!="phase_losses":return
	var helpers=game.living("player").filter(func(unit):return unit.id==option.ally)
	if helpers.is_empty():return
	if selected!=helpers[0]:origin=null
	selected=helpers[0];target=null;drop_mode=false
	show_battle();focus_map_point(option.tile)
	battle_hint.text=("Move to the cursor, then select " if option.cost>0 else "Select ")+patient.name+"."
	arrange_battle_hint()

func brace_pair():
	if busy or selected==null or not action_save_ready():return
	if game.Pair.brace(game,selected) and checkpoint_action("brace_pair"):finish_action()

func switch_pair_lead():
	if busy or selected==null or not action_save_ready():return
	if not game.Pair.switch_lead(game,selected) or not checkpoint_action("switch_lead"):return
	refresh_pieces();finish_action()

func begin_drop():
	staff_recipient={}
	if busy or selected==null or not game.can_act(selected) or game.DeathDoor.passenger(game,selected)==null:return
	var positions=game.DeathDoor.drop_positions(game,selected)
	if positions.is_empty():return
	drop_mode=true;target=null;cursor_visible=true;cursor_tile=positions[0];show_battle()

func cancel_drop():
	staff_recipient={};drop_mode=false;show_battle()

func rescue_ally(patient: Dictionary):
	if busy or selected==null or not action_save_ready():return
	var carrier=selected;var departure=patient.duplicate(true)
	if not game.DeathDoor.rescue(game,carrier,patient) or not checkpoint_action("rescue"):return
	busy=true;skip_combat=false;show_battle()
	await map_rescue_feedback(carrier,patient,departure,true)
	busy=false;finish_action()

func stabilize_ally(patient: Dictionary):
	if busy or selected==null or not action_save_ready():return
	if not game.DeathDoor.stabilize(game,selected,patient) or not checkpoint_action("stabilize"):return
	play_sfx("guard")
	show_battle()
	show_notice("%s has one more phase to reach a healer."%patient.name)
	await finish_action()

func drop_ally(tile: Vector2i):
	if busy or selected==null or not action_save_ready():return
	var carrier=selected;var patient=game.DeathDoor.passenger(game,carrier)
	var was_paired=patient!=null and patient.get("paired",false)
	if game.DeathDoor.drop(game,selected,tile):
		drop_mode=false
		if not checkpoint_action("separate" if was_paired else "drop"):return
		if was_paired:refresh_pieces();finish_action();return
		busy=true;skip_combat=false;show_battle();refresh_pieces()
		await map_rescue_feedback(carrier,patient,patient,false)
		busy=false;finish_action()

func map_rescue_feedback(carrier: Dictionary,patient: Dictionary,field_patient: Dictionary,picking_up: bool):
	var visual=unit_nodes.get(patient.id);var actor=unit_nodes.get(carrier.id)
	if visual==null:return
	var cue_text="RESCUED" if picking_up else "SET DOWN"
	var field_position=map_position(game.pos(field_patient));var carrier_position=map_position(game.pos(carrier))
	visual.position=field_position if picking_up else carrier_position
	visual.begin_rescue_transfer(1.0 if picking_up else 0.0)
	await frame_map_action([carrier,field_patient],map_cue_padding(cue_text))
	if actor!=null:
		actor.act_toward(game.pos(field_patient),game.pos(carrier));map_facings[carrier.id]=actor.player.facing
	var destination=carrier_position if picking_up else field_position
	var cue=Label.new();cue.name="RescueCue";cue.text=cue_text;cue.mouse_filter=Control.MOUSE_FILTER_IGNORE
	cue.add_theme_font_size_override("font_size",28);cue.add_theme_color_override("font_color",GOLD);cue.add_theme_color_override("font_outline_color",Color("30353a"));cue.add_theme_constant_override("outline_size",5)
	ui.add_child(cue);cue.position=camera.unproject_position(destination+Vector3.UP*1.1)-Vector2(cue.get_minimum_size().x*.5,20)
	play_sfx("select")
	var motion=create_tween().set_parallel(true)
	motion.tween_property(visual,"position",destination,.28).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	motion.tween_method(visual.set_rescue_opacity,1.0 if picking_up else 0.0,0.0 if picking_up else 1.0,.28)
	motion.tween_property(cue,"position:y",cue.position.y-18,.36);motion.tween_property(cue,"modulate:a",0.0,.36).set_delay(.12)
	await combat_wait(motion)
	if is_instance_valid(cue):cue.queue_free()
	if actor!=null:actor.finish_move()

func heal_carried_ally(patient: Dictionary):
	if busy or selected==null or not action_save_ready():return
	var healer=selected;var before=game.progress_snapshot();var old_hp=patient.hp
	var bonds_before=game.supports.state.duplicate(true)
	if not game.heal(healer,patient):return
	var exchange=Commanders.take_exchange(game,"heal",healer,patient)
	if not checkpoint_action("heal_carried"):return
	busy=true;show_battle();refresh_pieces();update_side()
	await staff_healing(healer,patient,int(patient.hp-old_hp),before,"",exchange);await show_progress(before,bonds_before,healer.id)
	busy=false;finish_action()

func campaign_save_path() -> String:
	var path: String=campaign_preview.get("path",save_path)
	return path+".debug" if debug_session.active else path

func map_contact_point(visual) -> Vector3:
	var height=(visual.sprite.texture.get_height()+visual.sprite.offset.y)*visual.sprite.pixel_size*visual.sprite.scale.y
	return visual.sprite.global_position+camera.global_basis.y*height*.55

func map_release_point(visual) -> Vector3:
	var frame=visual.player.asset.frames[visual.player.frame_index()]
	if not frame.has("release_px"):return map_contact_point(visual)
	var socket=Vector2(frame.release_px[0],-frame.release_px[1])*visual.sprite.pixel_size
	if visual.sprite.flip_h:socket.x=-socket.x
	return visual.sprite.global_position+camera.global_basis.x*socket.x*visual.sprite.scale.x+camera.global_basis.y*socket.y*visual.sprite.scale.y

func map_bleedout_feedback(losses: Array):
	for loss in losses:
		if skip_combat:return
		var visual=unit_nodes.get(loss.target)
		if visual==null:continue
		var patients=game.units.filter(func(unit):return unit.id==loss.target)
		await frame_map_action(patients)
		if skip_combat:return
		await combat_wait(visual.fade_defeat())

func wait_for_map_contact(actor):
	var clip=actor.player.clip()
	var contact=0
	for cue in clip.cues:
		if cue.name=="contact":
			contact=int(cue.frame_index)
			break
	while is_instance_valid(actor) and actor.player.state=="act" and actor.player.index<contact:
		if actor.player.complete or actor.player.speed<=0 or not actor.is_visible_in_tree() or not actor.is_processing() or not actor.can_process():return
		await get_tree().process_frame
	if is_instance_valid(actor) and actor.player.state=="act" and actor.player.index>contact:
		actor.player.index=contact;actor.player.elapsed_ms=0;actor.player.complete=false
		actor.update_frame()

func map_combat_feedback(events: Array,prior_sight=null):
	var origins=exchange_origins(events)
	for event in events:
		var targets=game.units.filter(func(unit):return unit.id==event.target)
		if targets.is_empty():continue
		var unit=at_exchange_start(targets[0],origins)
		var attackers=game.units.filter(func(other):return other.id==event.actor)
		if not attackers.is_empty():attackers[0]=at_exchange_start(attackers[0],origins)
		var actor=unit_nodes.get(event.actor);var victim=unit_nodes.get(event.target)
		var cue_text="GUARD" if event.has("guard_id") else "MISS" if not event.hit else "NO DAMAGE" if event.damage<=0 else ("CRIT " if event.crit else "")+str(int(event.damage))
		var backfire_target={}
		if event.has("backfire_target"):
			for member in game.units:
				if member.id==event.backfire_target:
					backfire_target=at_exchange_start(member,origins)
					break
			cue_text="Backfire · −%d HP"%event.damage
		var covering={}
		var contact_actor=victim
		if event.has("interpose_cost"):
			for member in game.units:
				if member.id==event.guard_id:covering=member;break
			contact_actor=unit_nodes.get(event.guard_id,victim)
			cue_text="%s · Interpose −%d HP"%[event.guard_name,int(event.interpose_cost)]
		if event.get("exchange_forecast",{}).get(unit.id,{}).get("measured_guard","")==unit.id:cue_text="Measured guard · "+cue_text
		if event.get("weapon_break",false):cue_text="GUARD BROKEN · "+cue_text
		if event.has("emplacement"):cue_text="%s · %s"%[event.emplacement,cue_text]
		if event.has("combat_art"):cue_text="%s · %s"%[event.combat_art,cue_text]
		if event.has("encircle"):cue_text="Encircle · "+cue_text
		if event.get("venom",false):cue_text="VENOM · "+cue_text
		if event.get("support_strike",false):cue_text=event.support_name+" · "+cue_text
		if event.get("first_draw",false):cue_text="First draw · "+cue_text
		if event.get("quick_volley",false):cue_text="Quick volley · "+cue_text
		if event.get("stand_fast",false):cue_text="Stand fast · "+cue_text
		if event.has("vengeance"):cue_text="Vengeance · "+cue_text
		if event.get("found_seam",false):cue_text="Find the seam · "+cue_text
		if event.get("cavalry_charge",false):cue_text="Cavalry charge · "+cue_text
		if event.has("long_sight"):cue_text="Long sight · "+cue_text
		if event.has("edge_spell"):cue_text="Magic edge · "+cue_text
		if event.get("far_guard",false):cue_text="Far guard · "+cue_text
		if event.has("ward_protection"):cue_text+=" · Ward prevented %d"%int(event.ward_protection)
		if event.get("last_ward",false):cue_text="Last ward · "+cue_text
		if event.has("cast_cost"):cue_text+=" · Cast −%d HP"%int(event.cast_cost)
		if event.has("drain"):cue_text+=" · Mothlight +%d HP"%int(event.drain)
		if event.has("reserve_health"):cue_text+=" · %s +%d HP"%[commander_reserve_label(),event.reserve_health]
		var contact_unit=unit if covering.is_empty() else covering
		var framing=[unit]+attackers
		if not covering.is_empty():framing.append(covering)
		if not backfire_target.is_empty():framing.append(backfire_target)
		await frame_map_action(framing,map_cue_padding(cue_text))
		var reaction: Tween
		if victim!=null and not attackers.is_empty() and not event.has("backfire_target"):
			victim.face_toward(game.pos(attackers[0]),game.pos(unit));map_facings[event.target]=victim.player.facing
		if actor!=null and not attackers.is_empty():
			if event.has("cast_hp"):
				actor.hp_ratio=float(event.cast_hp)/attackers[0].max_hp;actor.refresh_health()
			var aimed_at=contact_unit if backfire_target.is_empty() else backfire_target
			actor.act_toward(game.pos(aimed_at),game.pos(attackers[0]));map_facings[event.actor]=actor.player.facing
			await wait_for_map_contact(actor)
		if victim!=null and not attackers.is_empty() and not event.hit:
			reaction=victim.evade_from(game.pos(attackers[0]),game.pos(unit))
		var flight: Tween
		var windlass=event.get("emplacement_kind","")==game.Bells.WINDLASS
		if actor!=null and contact_actor!=null and not attackers.is_empty():
			var attacker=attackers[0]
			if event.has("emplacement"):
				var shot=preload("res://scripts/map_projectile.gd").new();pieces.add_child(shot)
				if windlass:
					play_sfx("release_bow")
					var fixture=world.get_node_or_null("WatchWindlass_"+event.bell_id)
					var release=fixture.global_position+Vector3(0,.58,0) if fixture!=null else map_contact_point(actor)
					flight=shot.fly(release,map_contact_point(contact_actor),"bow")
					flight.set_speed_scale(.64)
				else:flight=shot.fly(map_contact_point(actor),map_contact_point(contact_actor),"magic","gale")
			elif event.has("edge_spell") or attack_uses_projectile(attacker.weapon,game.distance(attacker,unit)):
				var shot=preload("res://scripts/map_projectile.gd").new();pieces.add_child(shot)
				var spell=combat_spell_visual(attacker,event)
				if spell==CombatSpell.MOTHLIGHT:play_sfx(combat_release_sound(attacker))
				flight=shot.fly(map_release_point(actor),map_contact_point(contact_actor),"magic" if event.has("edge_spell") else attacker.weapon,spell,fighters.EquipmentVisuals.profiles.get(attacker.get("item",""),{}),not event.hit)
		if flight!=null:await flight.finished
		var wounded=event.hit and event.damage>0 and event.remaining<=0 and game.DeathDoor.downed(unit)
		var paper_torn=event.hit and event.damage>0 and event.remaining<=0 and game.Paper.is_runner(unit)
		var paper_scraps: Node3D
		if contact_actor!=null and event.hit:
			var contact=preload("res://scripts/map_impact.gd").new();pieces.add_child(contact)
			var spell=combat_spell_visual(attackers[0],event) if not attackers.is_empty() else ""
			contact.contact(map_contact_point(contact_actor),camera,event,"gale" if event.has("emplacement") and not windlass else spell)
		if not covering.is_empty() and contact_actor!=null:
			contact_actor.hp_ratio=float(event.guard_hp)/covering.max_hp;contact_actor.refresh_health()
		if victim!=null and paper_torn:
			if victim.visible and not skip_combat:
				var tear=scenery.Storybook.tear_paper_runner(scenery,pieces,victim.sprite,camera.global_basis.orthonormalized())
				paper_scraps=tear.node;reaction=tear.motion
				play_sfx("folio-fold")
			victim.hide()
		elif victim!=null:
			if wounded:victim.fall_wounded(unit.bleed_turns)
			else:victim.react(event.hit and event.damage>0,int(event.remaining))
			victim.hp_ratio=clampf(float(event.remaining-event.get("reserve_health",0))/maxf(1,unit.max_hp),0,1);victim.refresh_health()
			if event.hit and event.damage>0 and not attackers.is_empty():
				var recoil_source=attackers[0] if backfire_target.is_empty() else backfire_target
				reaction=victim.recoil_from(game.pos(recoil_source),game.pos(unit),event.crit)
			if event.hit and event.damage>0 and event.remaining<=0 and not wounded:victim.fade_defeat()
		var recovery_flight=event.has("drain") and actor!=null and contact_actor!=null
		if recovery_flight:
			play_combat_contact(attackers[0] if not attackers.is_empty() else {},event)
			var returning=preload("res://scripts/map_projectile.gd").new();pieces.add_child(returning)
			play_sfx("return_mothlight")
			await returning.fly(map_contact_point(contact_actor),map_contact_point(actor),"magic",CombatSpell.MOTHLIGHT).finished
		if event.has("reserve_health") and victim!=null:
			if game.info().get("field_setting","")==scenery.Storybook.SETTING:
				play_sfx("folio-fold")
				await refold_commander(pieces,map_contact_point(victim),.52,.28).finished
			else:play_sfx("heal")
			victim.hp_ratio=float(event.remaining)/unit.max_hp;victim.refresh_health()
		if event.has("attacker_hp") and actor!=null and not attackers.is_empty():
			actor.hp_ratio=float(event.attacker_hp)/attackers[0].max_hp;actor.refresh_health()
		if event.has("sol"):cue_text+=" · Sol +%d"%int(event.sol)
		var text_label=Label.new();ui.add_child(text_label)
		text_label.text=cue_text
		text_label.add_theme_font_size_override("font_size",28);text_label.add_theme_color_override("font_color",Color("ffe5a1"));text_label.add_theme_color_override("font_outline_color",Color("30353a"));text_label.add_theme_constant_override("outline_size",5)
		text_label.position=camera.unproject_position(map_position(game.pos(contact_unit))+Vector3.UP*1.1)-Vector2(text_label.get_minimum_size().x*.5,20);text_label.mouse_filter=Control.MOUSE_FILTER_IGNORE
		if not event.hit:play_sfx("swing")
		elif event.get("far_guard",false) or event.has("backfire_target"):play_sfx("guard")
		elif not recovery_flight:play_combat_contact(attackers[0] if not attackers.is_empty() else {},event)
		if event.hit and event.remaining<=0 and unit.get("boss",false) and world.has_node("BinderClasp") and game.result()=="victory":
			scenery.Storybook.set_clasp_open(world,true)
			play_sfx("folio-clasp")
		var fade=create_tween().set_parallel(true);fade.tween_property(text_label,"position:y",text_label.position.y-24,.24);fade.tween_property(text_label,"modulate:a",0.0,.24)
		if paper_torn:
			await combat_wait(fade)
			if reaction!=null:await combat_wait(reaction)
			if is_instance_valid(paper_scraps):paper_scraps.queue_free()
		else:
			await fade.finished
			if reaction and reaction.is_valid() and reaction.is_running():await reaction.finished
		text_label.queue_free()
		if actor!=null:actor.finish_move()
		if victim!=null and (event.remaining>0 or wounded):victim.finish_move()
	if origins.is_empty():refresh_pieces()
	else:
		if prior_sight!=null:highlight(prior_sight)
		if events[0].has("mounted_retreat"):await present_enemy_retreat(events[0].mounted_retreat,prior_sight)
		else:await present_combat_displacement(origins,events[0].has("driven_back"))
	if not events.is_empty() and events[-1].has("exposed_name"):
		show_notice("%s · DEF −%d"%[events[-1].exposed_name,game.Conditions.EXPOSURE_DEFENSE])
	if not events.is_empty() and events[-1].has("disarmed_name"):
		show_notice("%s · Disarmed"%events[-1].disarmed_name)
	if not events.is_empty() and events[-1].has("pinned_name"):
		show_notice("%s · Pinned"%events[-1].pinned_name)
	if not events.is_empty() and events[-1].has("overextended_name"):
		show_notice("%s · Overextended"%events[-1].overextended_name)

func map_recovery_label(recipient,cue_text: String,font_size: int) -> Label:
	var label=Label.new();label.text=cue_text
	label.add_theme_font_size_override("font_size",font_size)
	label.add_theme_color_override("font_color",Color("b4efd1"))
	label.add_theme_color_override("font_outline_color",Color("263e36"))
	label.add_theme_constant_override("outline_size",5)
	label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	ui.add_child(label)
	label.position=camera.unproject_position(map_position(game.pos(recipient))+Vector3.UP*1.1)-Vector2(label.get_minimum_size().x*.5,20)
	return label

func show_terrain_recovery(previous_hp: Dictionary,crystal=CombatHeal.RECOVERY_TINT,art="",renewals: Dictionary={}):
	var safe=map_navigation.safe_rect()
	var rows={}
	var labels: Array[Label]=[]
	var effects: Array[Node3D]=[]
	for unit in game.units:
		var gain=int(unit.hp)-int(previous_hp.get(unit.id,unit.hp))
		var renewal=int(renewals.get(unit.id,0))
		if maxi(gain,renewal)<=0 or (unit.team=="enemy" and not game.Fog.known(game,game.pos(unit))):continue
		var tile=game.pos(unit)
		var ground=map_position(tile)
		var anchor=camera.unproject_position(ground+Vector3.UP*1.1)
		var row=int(rows.get(tile,0))
		if not safe.grow(-28).has_point(anchor-Vector2(0,row*23)):continue
		var cue="Renewal +%d"%renewal if renewal>0 else "+%d"%gain
		var label=map_recovery_label(unit,cue,20)
		label.name="RenewalCue" if renewal>0 else "TerrainRecoveryCue"
		label.set_meta("unit_id",unit.id)
		label.position.y-=row*23
		rows[tile]=row+1;labels.append(label)
		if row==0:
			var effect=preload("res://scripts/map_heal.gd").new();pieces.add_child(effect)
			var contact=ground+camera.global_basis.y*.55
			effect.cast(contact,contact,ground,false,crystal,art)
			effects.append(effect)
	if labels.is_empty():return
	play_sfx("heal");skip_combat=false
	var fade=create_tween().set_parallel(true)
	for label in labels:
		fade.tween_property(label,"position:y",maxf(safe.position.y+3,label.position.y-17),.46)
		fade.tween_property(label,"modulate:a",0.0,.30).set_delay(.16)
	await combat_wait(fade)
	for label in labels:label.queue_free()
	for effect in effects:
		if is_instance_valid(effect):effect.queue_free()

func map_heal_feedback(healer,recipient,amount: int,revived=false,art="",cast_on_map=true,invocation: Dictionary={}):
	var cue_text=art if not art.is_empty() else ("Revived · +" if revived else "+")+str(amount)
	if invocation.has("limit_before"):cue_text+=" · %d max HP"%recipient.max_hp
	if invocation.has("repair"):cue_text="%d to %d uses"%[invocation.repair.before,invocation.repair.after]
	var actor=unit_nodes.get(healer.id);var patient=unit_nodes.get(recipient.id)
	if patient!=null:
		var old_hp=invocation.get("health_before",recipient.hp-amount)
		var old_limit=invocation.get("limit_before",recipient.max_hp)
		patient.hp_ratio=clampf(float(old_hp)/maxf(1,old_limit),0,1);patient.refresh_health()
	await frame_map_action([healer,recipient],map_cue_padding(cue_text))
	if actor!=null and cast_on_map:
		if healer.id!=recipient.id:actor.act_toward(game.pos(recipient),game.pos(healer))
		else:actor.player.play("act","",true)
		map_facings[healer.id]=actor.player.facing
		if healer.id!=recipient.id:await wait_for_map_contact(actor)
	var contact=patient if patient!=null else unit_nodes.get(recipient.get("carried_by",""))
	var recipient_point=map_contact_point(contact) if contact!=null else map_position(game.pos(recipient))+camera.global_basis.y*.55
	var healer_point=map_release_point(actor) if actor!=null else map_position(game.pos(healer))+camera.global_basis.y*.55
	var recovery=preload("res://scripts/map_heal.gd").new();pieces.add_child(recovery)
	var connection=cast_on_map and healer.id!=recipient.id
	var crystal=fighters.EquipmentVisuals.staff_core(healer.get("item","")) if connection else CombatHeal.RECOVERY_TINT
	recovery.cast(healer_point,recipient_point,map_position(game.pos(recipient)),connection,crystal,art)
	await recovery.arrived
	var text_label=map_recovery_label(recipient,cue_text,28);text_label.name="MapRecoveryCue"
	if invocation.has("repair"):text_label.add_theme_color_override("font_color",CombatHeal.invocation_tint(art).lightened(.24))
	if patient!=null:patient.recover_health(float(recipient.hp)/maxf(1,recipient.max_hp),revived)
	var bloom=create_tween().set_parallel(true)
	bloom.tween_property(text_label,"position:y",text_label.position.y-22,.35);bloom.tween_property(text_label,"modulate:a",0.0,.35)
	await bloom.finished;text_label.queue_free()
	if actor!=null and cast_on_map:actor.finish_move()

func initialize_map_cursor():
	if cursor_visible:return
	var allies=game.living("player")
	if target!=null:cursor_tile=game.pos(target)
	elif selected!=null:cursor_tile=game.pos(selected)
	elif not allies.is_empty():cursor_tile=game.pos(allies[0])
	cursor_visible=true

func move_map_cursor(direction: Vector2i):
	if screen!="battle" or busy or game.phase!="player":return
	if direction!=Vector2i.ZERO and target!=null:target=null;update_side()
	initialize_map_cursor()
	var focus=get_viewport().gui_get_focus_owner()
	if focus!=null:focus.release_focus()
	var size=game.board_size();cursor_tile+=direction
	var previous=cursor_tile-direction
	cursor_tile=Vector2i(clampi(cursor_tile.x,0,size.x-1),clampi(cursor_tile.y,0,size.y-1))
	if cursor_tile!=previous:interface_audio.cue("move")
	map_navigation.keep_visible(map_position(cursor_tile),terrain_card.get_global_rect() if is_instance_valid(terrain_card) else Rect2())
	if not scout_targets.is_empty():
		terrain_card.inspect(game,cursor_tile,selected);highlight();update_side();return
	draw_map_cursor();preview_route(cursor_tile)

func cycle_ready_ally(direction: int):
	if screen!="battle" or busy or game.phase!="player":return
	var ready=game.living("player").filter(func(unit):return not unit.acted)
	if ready.is_empty():return
	var index=ready.find(selected)
	index=(0 if direction>0 else ready.size()-1) if index<0 else posmod(index+direction,ready.size())
	var unit=ready[index]
	cancel_selection();cursor_tile=game.pos(unit);cursor_visible=true
	var focus=get_viewport().gui_get_focus_owner()
	if focus!=null:focus.release_focus()
	click_tile(cursor_tile)
	map_navigation.keep_visible(map_position(cursor_tile),terrain_card.get_global_rect() if is_instance_valid(terrain_card) else Rect2())

func objective_navigation() -> Dictionary:
	if game.Evac.active(game):
		return {"control":"NextExit","label":"Next exit","tiles":game.Evac.points(game)}
	if game.dispatch_is_objective():
		if not game.Courier.pending(game):return {}
		var dispatch: Array[Vector2i]=[dispatch_focus_tile()]
		return {"control":"InspectDispatch","label":"Locate dispatch","tiles":dispatch}
	var standards=game.capture_tiles()
	if not standards.is_empty():
		return {"control":"NextStandard","label":"Next standard" if standards.size()>1 else "Locate standard","tiles":standards}
	if game.info().objective=="defend":
		return {"control":"InspectDefense","label":"Inspect defense","tiles":game.mission_tiles()}
	var commanders=game.commander_tiles()
	if not commanders.is_empty():
		return {"control":"NextCommander","label":"Find commander","tiles":commanders}
	var relay=game.Fog.relay_points(game)
	if not relay.is_empty():
		return {"control":"NextRelaySignal","label":"Next relay signal","tiles":relay}
	return {}

func focus_next_standard() -> bool:
	var objective=objective_navigation()
	if objective.is_empty():return false
	focus_next_map_point(objective.tiles)
	return true

func dispatch_focus_tile() -> Vector2i:
	return game.Courier.destination(game) if game.dispatch.has("carrier") else game.Courier.position(game)

func focus_dispatch():
	if not game.Courier.pending(game):return
	focus_next_map_point([dispatch_focus_tile()])

func focus_next_site():
	var deadlines={}
	for scene in game.Fog.visible_sites(game):
		var point=game.Winch.point(scene.position)
		deadlines[point]=minf(deadlines.get(point,INF),game.ReserveOrders.site_deadline(game,scene))
	var authored=deadlines.keys()
	var sites: Array[Vector2i]=[]
	sites.assign(authored)
	sites.sort_custom(func(first,second):
		return authored.find(first)<authored.find(second) if deadlines[first]==deadlines[second] else deadlines[first]<deadlines[second])
	for point in game.Fog.visible_return_wells(game):
		if point not in sites:sites.append(point)
	for point in game.Fog.visible_wet_press_banks(game):
		if point not in sites:sites.append(point)
	for point in game.Treasure.visible_search_clues(game):
		if point not in sites:sites.append(point)
	for point in game.Ferries.marks(game):
		if point not in sites:sites.append(point)
	for point in game.ReserveOrders.diverted_approaches(game):
		if point not in sites:sites.append(point)
	if game.Courier.pending(game) and not game.dispatch_is_objective():
		var point=dispatch_focus_tile()
		if point not in sites:sites.append(point)
	focus_next_map_point(sites)

func focus_next_conversation():
	var participants: Array[Vector2i]=[]
	var talks=game.Parley.ally_talks(game)
	for place in game.Parley.visible_rendezvous(game,talks):
		if place.tile not in participants:participants.append(place.tile)
	for talk in talks:
		for ally in [talk.first,talk.second]:
			var tile=game.pos(ally)
			if tile not in participants:participants.append(tile)
	focus_next_map_point(participants)

func focus_next_landmark():
	var landmarks: Array[Vector2i]=[]
	landmarks.assign(terrain_card.places.keys())
	focus_next_map_point(landmarks)

func downed_allies() -> Array:
	return game.units.filter(func(unit):return unit.team=="player" and game.DeathDoor.downed(unit))

func allies_bleeding_out(patients: Array) -> Array:
	return patients.filter(func(unit):return unit.bleed_turns==1 and unit.get("carried_by","").is_empty()) if game.phase=="player" else []

func focus_next_downed():
	var patients=downed_allies()
	patients.sort_custom(func(first,second):
		var first_wait=int(first.bleed_turns) if first.get("carried_by","").is_empty() else game.rescue_window+1
		var second_wait=int(second.bleed_turns) if second.get("carried_by","").is_empty() else game.rescue_window+1
		return first_wait<second_wait)
	var positions: Array[Vector2i]=[]
	for patient in patients:
		var point=game.pos(patient)
		if point not in positions:positions.append(point)
	focus_next_map_point(positions)

func focus_next_map_point(points: Array[Vector2i]):
	if screen!="battle" or busy or game.phase!="player" or points.is_empty():return
	var current=points.find(cursor_tile) if cursor_visible else -1
	focus_map_point(points[(current+1)%points.size()])

func focus_map_point(point: Vector2i):
	cursor_tile=point
	cursor_visible=true
	move_map_cursor(Vector2i.ZERO)
	interface_audio.cue("move")

func activate_map_cursor():
	if screen!="battle" or busy or game.phase!="player":return
	initialize_map_cursor()
	if not scout_targets.is_empty():cast_aimed_staff();return
	if target!=null and game.pos(target)==cursor_tile and selected!=null and game.can_attack(selected,target):player_attack()
	else:click_tile(cursor_tile)
	if not busy:highlight()

func draw_map_cursor():
	var cursor=markers.get_node_or_null("MapCursor")
	var point=map_position(cursor_tile)
	if cursor==null:
		preload("res://scripts/tactical_cursor.gd").new().build(markers,point)
	else:
		cursor.position=point

func critical_cutin(unit: Dictionary,from_right=null):
	if skip_combat:return
	var cutin=CriticalCutin.new()
	var quote=fighters.profiles.get(unit.id,{}).get("critical_quote","Stand aside!")
	var commander=Commanders.named_portrait_profile(unit)
	if not commander.is_empty():quote=commander.critical_quote
	cutin.configure(ui,unit,portraits.get_critical_portrait(unit),quote,from_right)
	play_sfx("cutin")
	await cutin.play(func():return skip_combat,cutin.right_side)
	cutin.queue_free()

func persist_campaign(stage_name: String,notify_failure=true,reason="save") -> bool:
	if stage_name=="battle":game.Fog.record_scouting(game)
	var saved=game.save_game(campaign_save_path(),stage_name)
	debug_session.observe(game,stage_name,reason,"written" if saved else "failed")
	save_failed=not saved
	if screen=="battle" and is_instance_valid(battle_header):update_battle_phase_plate()
	if not saved and notify_failure and not save_warning_queued:
		save_warning_queued=true;call_deferred("show_save_warning")
	return saved

func show_save_warning():
	save_warning_queued=false
	if save_failed:show_notice("Autosave failed. Keep this game open. Try Save again, or use Transfer code to keep a copy of your current progress.",8.0)

func close_save_transfer():
	if transfer_return=="battle":show_battle()
	elif transfer_return=="result":check_result()
	elif transfer_return=="camp":show_camp()
	else:show_title()
