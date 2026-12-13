extends "res://visuals/unit_3d.gd"
# Campaign adapter keeps the portable sprite renderer free of campaign rules.
# Facing, animation and brief reaction offsets are presentation state; action
# resolution stays in Rules. Owned motion always returns to the original tile.

const TACTICAL_PIXEL_SIZE=1.0/48.0
const Paper=preload("res://scripts/paper_runner.gd")
const Lantern=preload("res://scripts/night_signal.gd")
const Drift=preload("res://scripts/ambient_drift.gd")
const Pinions=preload("res://scripts/reedwing_pinions.gd")
const CONTACT_SIZE=Vector2(.58,.40)
const HEALTH_COLORS=[Color("e87c63"),Color("f2c45e"),Color("acd86b")]
const RESCUE_BADGES=[
 preload("res://assets/ui/rescue-one.svg"),
 preload("res://assets/ui/rescue-two.svg"),
 preload("res://assets/ui/rescue-three.png"),
 preload("res://assets/ui/rescue-four.png"),
]
const CUTAWAY_TINT=Color(.66,.73,.79)
static var contact_material: StandardMaterial3D
static var contact_mesh: PlaneMesh
static var counter_meshes: Dictionary={}
static var counter_material: StandardMaterial3D
static var selected_mesh: ArrayMesh
static var selected_material: StandardMaterial3D
static var health_textures={}
static var raid_chest_texture: ImageTexture
static var sleep_texture: ImageTexture
var pinions: Sprite3D
var unit_id=""
var downed=false
var commander_insignia: Sprite3D
var packed_gear_icon: Sprite3D
var raid_chest_icon: Sprite3D
var condition_marker: Label3D
var sleep_marker: Sprite3D
var rescue_marker: Sprite3D
var carry_marker: Sprite3D
var shared_marker: Sprite3D
var hand_lamp: Node3D
var hand_lantern: Node3D
var hand_light: OmniLight3D
var hand_shutters: Array[Node]
var hand_glass: StandardMaterial3D
var hand_halo: StandardMaterial3D
var hand_lift=0.0
var hand_flame=1.0
var reaction_motion: Tween
var reaction_origin=Vector3.ZERO
var departing=false
var defeat_opacity=1.0
var defeat_motion: Tween
var transferring=false
var rescue_opacity=1.0
var tactical_details_visible=true
var cutaway_dim=0.0
var on_war_table=false
var on_night_ridge=false
var paper_runner=false

func configure(source: RefCounted,unit: Dictionary,facing="south",carried_name="",shared_count=0,war_table=false,paired=false,night_ridge=false):
 unit_id=unit.id;team=unit.team;spent=unit.acted;downed=unit.get("downed",false)
 flying=unit.get("airborne",false) and not downed
 on_war_table=war_table
 on_night_ridge=night_ridge
 paper_runner=Paper.is_runner(unit)
 hp_ratio=clampf(float(unit.hp)/maxf(1,unit.max_hp),0,1)
 setup(source,source.asset_id_for(unit))
 sprite.pixel_size=TACTICAL_PIXEL_SIZE;sprite.no_depth_test=true;sprite.render_priority=2
 if contact_mesh==null:
  contact_mesh=PlaneMesh.new();contact_mesh.size=CONTACT_SIZE
 marker.mesh=contact_mesh;marker.material_override=shadow_material()
 ring.mesh=selection_mesh();ring.material_override=selection_material();ring.position.y=.072
 if on_war_table:
  marker.name="ValleyCounter";marker.mesh=counter_mesh(team);marker.material_override=counter_surface()
  ring.position.y=.108
 ring.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 marker.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 if unit.get("airborne",false):
  pinions=Sprite3D.new();pinions.name="ReedwingPinions"
  pinions.texture=Pinions.TEXTURE;pinions.hframes=Pinions.COLUMNS;pinions.vframes=Pinions.ROWS
  pinions.billboard=BaseMaterial3D.BILLBOARD_ENABLED;pinions.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
  pinions.pixel_size=Pinions.PIXEL_SIZE;pinions.render_priority=1;pinions.no_depth_test=true
  pinions.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(pinions);update_pinions()
 rest_pose(facing)
 if downed:show_rescue_countdown(unit.get("bleed_turns",2))
 elif not carried_name.is_empty():
  carry_marker=Sprite3D.new();carry_marker.name="CarriedAlly";carry_marker.texture=preload("res://assets/ui/shared-allies.svg") if paired else preload("res://assets/ui/carrying.svg")
  carry_marker.set_meta("passenger",carried_name)
  carry_marker.billboard=BaseMaterial3D.BILLBOARD_ENABLED;carry_marker.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR
  carry_marker.pixel_size=1.0/80;carry_marker.position.y=(sprite.texture.get_height()+sprite.offset.y)*sprite.pixel_size*sprite.scale.y+.29
  carry_marker.no_depth_test=true;carry_marker.render_priority=4;carry_marker.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  add_child(carry_marker)
 if shared_count>1:
  shared_marker=Sprite3D.new();shared_marker.name="SharedAllies";shared_marker.texture=preload("res://assets/ui/shared-allies.svg")
  shared_marker.set_meta("count",shared_count)
  shared_marker.billboard=BaseMaterial3D.BILLBOARD_ENABLED;shared_marker.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR
  shared_marker.pixel_size=1.0/80;shared_marker.position.y=(sprite.texture.get_height()+sprite.offset.y)*sprite.pixel_size*sprite.scale.y+.77
  shared_marker.no_depth_test=true;shared_marker.render_priority=5;shared_marker.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  add_child(shared_marker)
 if team=="enemy" and (unit.get("boss",false) or unit.has("parley_id")):
  var insignia=Sprite3D.new();insignia.name="CommanderInsignia";insignia.texture=preload("res://assets/ui/commander.svg")
  if unit.has("parley_id"):
   insignia.name="TalkMarker";insignia.texture=preload("res://assets/ui/parley.png")
  insignia.billboard=BaseMaterial3D.BILLBOARD_ENABLED;insignia.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR
  var crown_height=.93
  if visual_id.begins_with("commander."):
   crown_height=maxf(crown_height,(sprite.texture.get_height()+sprite.offset.y)*sprite.pixel_size*sprite.scale.y+.10)
  insignia.pixel_size=1.0/100;insignia.position=Vector3(.30,crown_height,0);insignia.no_depth_test=true;insignia.render_priority=3
  insignia.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(insignia)
  commander_insignia=insignia

func show_packed_gear(texture: Texture2D):
 if texture==null:return
 packed_gear_icon=Sprite3D.new();packed_gear_icon.name="PackedGearIcon"
 packed_gear_icon.texture=texture
 packed_gear_icon.billboard=BaseMaterial3D.BILLBOARD_ENABLED
 packed_gear_icon.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR
 packed_gear_icon.pixel_size=1.0/260.0
 packed_gear_icon.position=Vector3(-.29,maxf(.94,(sprite.texture.get_height()+sprite.offset.y)*sprite.pixel_size*sprite.scale.y+.07),0)
 packed_gear_icon.no_depth_test=true;packed_gear_icon.render_priority=3
 packed_gear_icon.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(packed_gear_icon)

func show_raid_chest(chest_name: String):
 if raid_chest_texture==null:
  var image=Image.create(24,24,false,Image.FORMAT_RGBA8)
  image.fill_rect(Rect2i(3,3,18,18),Color("243333"))
  image.fill_rect(Rect2i(1,7,22,14),Color("243333"))
  image.fill_rect(Rect2i(3,7,18,12),Color("c88e4c"))
  image.fill_rect(Rect2i(5,5,14,5),Color("ffe5aa"))
  image.fill_rect(Rect2i(3,11,18,2),Color("765333"))
  image.fill_rect(Rect2i(10,10,4,5),Color("fff0bd"))
  raid_chest_texture=ImageTexture.create_from_image(image)
 raid_chest_icon=Sprite3D.new();raid_chest_icon.name="RaidChestIcon"
 raid_chest_icon.texture=raid_chest_texture
 raid_chest_icon.set_meta("chest_name",chest_name)
 raid_chest_icon.billboard=BaseMaterial3D.BILLBOARD_ENABLED
 raid_chest_icon.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
 raid_chest_icon.pixel_size=1.0/39.0
 var head=(sprite.texture.get_height()+sprite.offset.y)*sprite.pixel_size*sprite.scale.y
 raid_chest_icon.position.y=maxf(head+.23,1.14)
 raid_chest_icon.no_depth_test=true;raid_chest_icon.render_priority=4
 raid_chest_icon.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(raid_chest_icon)

func show_conditions(text: String,tint: Color,font: Font):
 condition_marker=Label3D.new();condition_marker.name="StaffCondition"
 condition_marker.text=text;condition_marker.font=font;condition_marker.font_size=28;condition_marker.pixel_size=.0075
 condition_marker.modulate=tint;condition_marker.outline_modulate=Color("202835");condition_marker.outline_size=9
 condition_marker.billboard=BaseMaterial3D.BILLBOARD_ENABLED;condition_marker.no_depth_test=true;condition_marker.render_priority=4
 add_child(condition_marker)
 update_condition_anchor()

func show_sleep_marker():
 if sleep_texture==null:
  var image=Image.create(20,20,false,Image.FORMAT_RGBA8)
  for y in 20:
   for x in 20:
    var point=Vector2(x,y)
    var edge=point.distance_to(Vector2(8,10))
    var notch=point.distance_to(Vector2(12,7))
    if edge<=7.6 and notch>=5.2:
     image.set_pixel(x,y,Color("e1d4ff") if edge<6.4 and notch>6.2 else Color("524273"))
  image.set_pixel(16,4,Color("e1d4ff"))
  image.set_pixel(17,8,Color("e1d4ff"))
  sleep_texture=ImageTexture.create_from_image(image)
 sleep_marker=Sprite3D.new();sleep_marker.name="SleepCrescent";sleep_marker.texture=sleep_texture
 sleep_marker.pixel_size=1.0/63.0
 sleep_marker.billboard=BaseMaterial3D.BILLBOARD_ENABLED
 sleep_marker.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
 sleep_marker.no_depth_test=true;sleep_marker.render_priority=4
 sleep_marker.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(sleep_marker)
 update_condition_anchor()

func update_condition_anchor():
 var head=(sprite.texture.get_height()+sprite.offset.y)*sprite.pixel_size*sprite.scale.y
 var camera=get_viewport().get_camera_3d()
 var up=(global_basis.inverse()*camera.global_basis.y).normalized() if camera!=null else Vector3.UP
 var elevation=head+.23
 for badge in [commander_insignia,raid_chest_icon,rescue_marker,carry_marker,shared_marker]:
  if not is_instance_valid(badge):continue
  var badge_height=(badge.position-sprite.position).dot(up)
  var half_height=badge.texture.get_height()*badge.pixel_size*.5
  elevation=maxf(elevation,badge_height+half_height+.17)
 condition_marker.position=sprite.position+up*elevation
 if sleep_marker!=null:
  var right=(global_basis.inverse()*camera.global_basis.x).normalized() if camera!=null else Vector3.RIGHT
  sleep_marker.position=sprite.position+right*.39+up*(head*.84+.07+sin(clock*2.2)*.06)

func show_hand_lamp(scenery: RefCounted) -> void:
 hand_lamp=Node3D.new()
 hand_lamp.name="HandLamp"
 hand_lamp.scale=Vector3.ONE*.82
 add_child(hand_lamp)
 Lantern.lantern(scenery,hand_lamp,Vector3.ZERO,true)
 hand_lantern=hand_lamp.get_node("SignalLantern")
 hand_light=hand_lantern.get_node("SignalGlow")
 hand_light.omni_range=1.65
 hand_shutters=hand_lantern.find_children("SignalShutter*","Node3D",false,false)
 var glass_mesh=hand_lantern.get_node("LampGlass") as MeshInstance3D
 hand_glass=glass_mesh.material_override.duplicate()
 glass_mesh.material_override=hand_glass
 var appearance=Drift.appearance_for("embers")
 var halo=MeshInstance3D.new()
 halo.name="FlameHalo"
 halo.mesh=appearance.mesh
 halo.position=Vector3(0,0,.23)
 halo.scale=Vector3.ONE*.71
 halo.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 hand_halo=appearance.material.duplicate()
 halo.material_override=hand_halo
 hand_lantern.add_child(halo)
 update_hand_lamp()

func lift_hand_lamp(scenery: RefCounted) -> Tween:
 if hand_lamp==null:show_hand_lamp(scenery)
 hand_lift=-.24;hand_flame=0.0;update_hand_lamp()
 var lift=create_tween()
 lift.tween_property(self,"hand_lift",.26,.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
 lift.parallel().tween_property(self,"hand_flame",1.25,.17).set_delay(.08).set_trans(Tween.TRANS_SINE)
 lift.tween_property(self,"hand_lift",0.0,.16).set_trans(Tween.TRANS_SINE)
 lift.parallel().tween_property(self,"hand_flame",1.0,.16)
 return lift

func update_hand_lamp() -> void:
 var camera=get_viewport().get_camera_3d()
 var right=Vector3.RIGHT
 if camera!=null:
  right=camera.global_basis.x
  right.y=0.0
  right=right.normalized()
 var front=right.cross(Vector3.UP)
 hand_lamp.position=right*(.43+hand_lift*.22)+front*.09+Vector3.UP*(sprite.position.y+.50+hand_lift)
 hand_lamp.rotation.y=atan2(front.x,front.z)
 hand_lantern.rotation.z=hand_lift*.95
 var opening=.99*minf(1.0,hand_flame)
 hand_shutters[0].rotation.y=-opening
 hand_shutters[1].rotation.y=opening
 var flicker=.96+.045*sin(clock*9.0)+.025*sin(clock*17.0)
 var strength=hand_flame*flicker
 hand_glass.emission_energy_multiplier=strength*1.6
 hand_light.light_energy=.92*strength
 hand_halo.albedo_color=Color(1.0,.64,.30,strength*.68)
 hand_lamp.visible=not downed and not departing and not transferring

func show_rescue_countdown(turns: int):
 if not is_instance_valid(rescue_marker):
  rescue_marker=Sprite3D.new();rescue_marker.name="RescueCountdown"
  rescue_marker.billboard=BaseMaterial3D.BILLBOARD_ENABLED;rescue_marker.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR
  rescue_marker.pixel_size=1.0/80;rescue_marker.no_depth_test=true;rescue_marker.render_priority=4
  rescue_marker.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(rescue_marker)
 rescue_marker.texture=RESCUE_BADGES[clampi(turns,1,RESCUE_BADGES.size())-1]
 rescue_marker.set_meta("turns",turns);rescue_marker.visible=tactical_details_visible
 rescue_marker.position.y=(sprite.texture.get_height()+sprite.offset.y)*sprite.pixel_size*sprite.scale.y+.29

func recover_health(ratio: float,revived: bool):
 hp_ratio=clampf(ratio,0,1)
 if revived:
  downed=false;spent=true
  if is_instance_valid(rescue_marker):
   remove_child(rescue_marker);rescue_marker.queue_free();rescue_marker=null
  rest_pose()
 refresh_health()

func fall_wounded(turns: int):
 if is_instance_valid(carry_marker):
  remove_child(carry_marker);carry_marker.queue_free();carry_marker=null
 show_wounded_pose()
 show_rescue_countdown(turns)

func show_wounded_pose():
 downed=true;spent=true;hp_ratio=0;flying=false
 if pinions!=null:pinions.hide()
 rest_pose();refresh_health()

static func selection_mesh() -> ArrayMesh:
 if selected_mesh!=null:return selected_mesh
 var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 var overlay=preload("res://scripts/map_overlay.gd")
 for x in [-1,1]:
  for z in [-1,1]:
   for stroke in [[Vector2(x*.23,z*.33),Vector2(.11,.035)],[Vector2(x*.33,z*.23),Vector2(.035,.11)]]:
    overlay.rectangle(surface,stroke[0],stroke[1],0,Color("254365"))
    overlay.rectangle(surface,stroke[0],stroke[1]-Vector2.ONE*.012,.001,Color("75c4e9"))
 selected_mesh=surface.commit();return selected_mesh

static func selection_material() -> StandardMaterial3D:
 if selected_material!=null:return selected_material
 selected_material=StandardMaterial3D.new();selected_material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 selected_material.vertex_color_use_as_albedo=true;selected_material.vertex_color_is_srgb=true
 selected_material.cull_mode=BaseMaterial3D.CULL_DISABLED
 return selected_material

static func shadow_material() -> StandardMaterial3D:
 if contact_material==null:
  var gradient=Gradient.new();gradient.offsets=PackedFloat32Array([0,.35,1])
  gradient.colors=PackedColorArray([Color(0,0,0,.34),Color(0,0,0,.24),Color(0,0,0,0)])
  var texture=GradientTexture2D.new();texture.width=64;texture.height=64;texture.gradient=gradient
  texture.fill=GradientTexture2D.FILL_RADIAL;texture.fill_from=Vector2(.5,.5);texture.fill_to=Vector2(1,.5)
  contact_material=StandardMaterial3D.new();contact_material.albedo_texture=texture
  contact_material.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
  contact_material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 return contact_material

static func counter_surface() -> StandardMaterial3D:
 if counter_material==null:
  counter_material=StandardMaterial3D.new()
  counter_material.vertex_color_use_as_albedo=true
  counter_material.roughness=.62;counter_material.metallic=.12
  counter_material.cull_mode=BaseMaterial3D.CULL_DISABLED
  counter_material.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 return counter_material

static func counter_mesh(side: String) -> ArrayMesh:
 if counter_meshes.has(side):return counter_meshes[side]
 var allied=side!="enemy"
 var corners=8 if allied else 6
 var rings=[Vector2(.33,-.027),Vector2(.36,-.009),Vector2(.36,.024),Vector2(.30,.048),Vector2(.29,.056)]
 var paints=[Color("302331"),Color("56363a"),Color("c09a61"),
  Color("769da1") if allied else Color("b27369"),Color("36586b") if allied else Color("793e48")]
 if side=="local":paints[3]=Color("82b890");paints[4]=Color("356446")
 var outline=[]
 for corner in corners:
  var angle=TAU*(corner+.5)/corners
  outline.append(Vector3(cos(angle),0,sin(angle)))
 var tool=SurfaceTool.new();tool.begin(Mesh.PRIMITIVE_TRIANGLES)
 for band in range(rings.size()-1):
  for index in corners:
   var left=outline[index];var right=outline[(index+1)%corners]
   var low=rings[band];var high=rings[band+1]
   var a=left*low.x+Vector3.UP*low.y;var b=right*low.x+Vector3.UP*low.y
   var c=right*high.x+Vector3.UP*high.y;var d=left*high.x+Vector3.UP*high.y
   tool.set_color(paints[band])
   tool.set_normal(((left+right)*.5+Vector3.UP*maxf(0,low.x-high.x)*15.0).normalized())
   for point in [a,b,d,b,c,d]:tool.add_vertex(point)
 var top=rings[-1]
 tool.set_color(paints[-1]);tool.set_normal(Vector3.UP)
 for index in corners:
  for point in [Vector3.ZERO,outline[index]*top.x,outline[(index+1)%corners]*top.x]:
   tool.add_vertex(point+Vector3.UP*top.y)
 counter_meshes[side]=tool.commit()
 return counter_meshes[side]

func refresh_health():
 var width=roundi(22*clampf(hp_ratio,0,1))
 var tier=2 if hp_ratio>.5 else 1 if hp_ratio>.25 else 0
 var key=Vector3i(2 if team=="local" else 0 if team=="player" else 1,width,tier)
 if not health_textures.has(key):
  var image=Image.create(24,4,false,Image.FORMAT_RGBA8)
  image.fill(Color("8ee1a4") if team=="local" else Color("6fb6d3") if team=="player" else Color("d77870"))
  image.fill_rect(Rect2i(1,1,22,2),Color("172b30"))
  image.fill_rect(Rect2i(1,1,width,2),HEALTH_COLORS[tier])
  health_textures[key]=ImageTexture.create_from_image(image)
 health.texture=health_textures[key];health.visible=tactical_details_visible

func set_tactical_details_visible(value: bool, draw_over_scenery=true):
 tactical_details_visible=value
 sprite.no_depth_test=draw_over_scenery
 if pinions!=null:pinions.no_depth_test=draw_over_scenery
 health.visible=value
 ring.visible=value and selected and not departing and not transferring
 for icon in [commander_insignia,packed_gear_icon,raid_chest_icon,rescue_marker,carry_marker,shared_marker,condition_marker,sleep_marker]:
  if is_instance_valid(icon):icon.visible=value

func set_cutaway_dim(value: float):
 cutaway_dim=value
 refresh_tint(sprite.modulate.a)

func refresh_tint(alpha: float):
 var tint=(Color(.92,.92,.94) if on_night_ridge else Color(.78,.78,.78)) if spent else Color.WHITE
 if team=="enemy" and not spent and not visual_id.begins_with("enemy."):tint=Color(1,.72,.68)
 if team=="local":tint*=Color("a2e8b3")
 if downed:tint=Color("d8a178")
 if cutaway_dim>0:tint*=Color.WHITE.lerp(CUTAWAY_TINT,cutaway_dim)
 tint.a=alpha;sprite.modulate=tint

func _process(dt):
 if not is_visible_in_tree():return
 super._process(dt)
 spent_tick.hide()
 var breath=1.0+sin(clock*4)*.045
 ring.scale=Vector3(breath,1,breath)
 ring.visible=ring.visible and tactical_details_visible
 refresh_tint(1.0 if downed else sprite.modulate.a)
 if pinions!=null:update_pinions()
 if hand_lamp!=null:update_hand_lamp()
 if condition_marker!=null:update_condition_anchor()
 if departing:set_defeat_opacity(defeat_opacity);ring.hide()
 if transferring:apply_opacity(rescue_opacity);ring.hide()

func update_pinions():
 pinions.visible=flying
 pinions.frame=Pinions.frame(player.facing,clock);pinions.flip_h=player.facing=="west"
 pinions.position=Vector3(0,sprite.position.y+Pinions.BACK_HEIGHT,0);pinions.modulate=sprite.modulate

func update_frame():
 super.update_frame()
 if paper_runner:
  sprite.texture=catalog.paper_frame_texture(visual_id,player.frame_index())
 elif spent and catalog.has_method("spent_frame_texture"):
  sprite.texture=catalog.spent_frame_texture(visual_id,player.frame_index(),on_night_ridge)
 else:sprite.texture=catalog.frame_texture(visual_id,player.frame_index())
 var frame=player.asset.frames[player.frame_index()]
 var scale_value=catalog.frame_scale(player.asset,frame)
 sprite.scale=Vector3(scale_value.x,scale_value.y,1)
 sprite.flip_h=player.facing=="west" and player.asset.get("right_facing_frames",[]).any(func(value):return int(value)==player.frame_index())
 if not sprite.centered:
  sprite.offset=Vector2(frame.pivot_px[0]-frame.rect[2] if sprite.flip_h else -frame.pivot_px[0],frame.pivot_px[1]-frame.rect[3])
 if not on_war_table and frame.has("hoof_span_px"):
  update_hoof_shadow(frame,scale_value.x)
 elif marker.scale!=Vector3.ONE:
  marker.position=Vector3.UP*.03
  marker.rotation=Vector3.ZERO
  marker.scale=Vector3.ONE

func update_hoof_shadow(frame: Dictionary,pixel_scale: float):
 # Ground the visible hoof span without moving the sprite or its tile anchor.
 var scale_in_world=pixel_scale*sprite.pixel_size
 var span=Vector2(frame.hoof_span_px[0],frame.hoof_span_px[1])-Vector2.ONE*float(frame.pivot_px[0])
 var middle=(span.x+span.y)*.5*scale_in_world
 if sprite.flip_h:middle=-middle
 var width=maxf(CONTACT_SIZE.x,(span.y-span.x)*scale_in_world*1.45+.08)
 var camera=get_viewport().get_camera_3d() if is_inside_tree() else null
 var right=Vector3.RIGHT
 if camera!=null:
  var horizontal=camera.global_basis.x
  horizontal.y=0
  if not horizontal.is_zero_approx():right=horizontal.normalized()
 marker.position=right*middle+Vector3.UP*.03
 marker.rotation.y=atan2(-right.z,right.x)
 marker.scale=Vector3(width/CONTACT_SIZE.x,1,1.20)

func face_step(step: Vector2i):
 player.play("move",Player.facing_for_step(step));update_frame()

func face_toward(point: Vector2i,origin: Vector2i):
 rest_pose(Player.facing_for_step(point-origin))

func rest_pose(facing=""):
 # Billboard rendering replaces node rotation. Hold the authored wounded
 # frame instead, retaining its foot pivot and ordinary pointer bounds.
 player.play("hurt" if downed else "idle",facing)
 if downed:player.skip()
 update_frame()

func retain_idle_phase(previous):
 if visual_id!=previous.visual_id or player.facing!=previous.player.facing:return
 if player.state!="idle" or previous.player.state!="idle":return
 player.index=previous.player.index
 player.elapsed_ms=previous.player.elapsed_ms
 clock=previous.clock
 update_frame()

func settle_reaction():
 if reaction_motion and reaction_motion.is_valid():
  reaction_motion.kill();position=reaction_origin

func reaction_offset(offset: Vector3,outward: float,hold: float,returning: float) -> Tween:
 settle_reaction();reaction_origin=position
 reaction_motion=create_tween()
 reaction_motion.tween_property(self,"position",reaction_origin+offset,outward).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
 reaction_motion.tween_interval(hold)
 reaction_motion.tween_property(self,"position",reaction_origin,returning).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
 return reaction_motion

func evade_from(point: Vector2i,origin: Vector2i) -> Tween:
 var side=Vector2(origin-point).orthogonal().normalized()
 if side.is_zero_approx():side=Vector2.RIGHT
 return reaction_offset(Vector3(side.x,0,side.y)*.14,.08,.16,.12)

func recoil_from(point: Vector2i,origin: Vector2i,critical=false) -> Tween:
 var away=Vector2(origin-point).normalized()
 if away.is_zero_approx():away=Vector2.DOWN
 return reaction_offset(Vector3(away.x,0,away.y)*(.14 if critical else .08),.045,.055,.14)

func finish_move():
 settle_reaction()
 rest_pose()

func act_toward(point: Vector2i,origin: Vector2i):
 player.play("act",Player.facing_for_step(point-origin),true);update_frame()

func cut_ready_pose() -> Dictionary:
 if downed or departing:return {}
 var action=player.asset.clips.act[player.facing]
 var idle=player.asset.clips.idle[player.facing].frames
 for cue in action.get("cues",[]):
  if cue.name!="contact":continue
  for index in range(int(cue.frame_index)-1,-1,-1):
   if action.frames[index] not in idle:return {"clip":"act","index":index}
  break
 # Some older atlases reuse idle until impact. Use their planted stride.
 var stride=player.asset.clips.move[player.facing].frames
 for index in stride.size():
  if stride[index] not in idle:return {"clip":"move","index":index}
 return {}

func pose_cut_ready(progress: float,ready: Dictionary):
 if progress<.34 or (player.state==ready.clip and player.index==ready.index and player.complete):return
 # The arena owns contact. Sample the sprite frames without emitting cues.
 player.state=ready.clip
 player.index=ready.index
 player.elapsed_ms=0.0
 player.complete=true
 update_frame()

func react(hit: bool,remaining: int):
 if hit:player.play("defeated" if remaining<=0 else "hurt","",true)
 update_frame()

func settle_defeat(view_basis: Basis,side: float):
 flying=false
 react(true,0);player.skip();update_frame()
 sprite.billboard=BaseMaterial3D.BILLBOARD_DISABLED
 sprite.centered=true;sprite.offset=Vector2.ZERO
 sprite.rotation=(view_basis*Basis(Vector3.BACK,-side*1.40)).get_euler()
 set_tactical_details_visible(false)

func fade_defeat(from=1.0,hold=.04,duration=.18) -> Tween:
 if departing:return defeat_motion
 departing=true;sprite.alpha_cut=SpriteBase3D.ALPHA_CUT_DISABLED
 marker.material_override=marker.material_override.duplicate()
 ring.hide();set_defeat_opacity(from)
 defeat_motion=create_tween();defeat_motion.tween_interval(hold)
 defeat_motion.tween_method(set_defeat_opacity,from,0.0,duration)
 defeat_motion.tween_callback(hide)
 return defeat_motion

func set_defeat_opacity(value: float):
 defeat_opacity=clampf(value,0,1);apply_opacity(defeat_opacity)

func begin_rescue_transfer(opacity: float):
 transferring=true;sprite.alpha_cut=SpriteBase3D.ALPHA_CUT_DISABLED
 marker.material_override=marker.material_override.duplicate()
 ring.hide();set_rescue_opacity(opacity)

func set_rescue_opacity(value: float):
 rescue_opacity=clampf(value,0,1);apply_opacity(rescue_opacity)

func apply_opacity(value: float):
 sprite.modulate.a=value;health.modulate.a=value
 if pinions!=null:pinions.modulate.a=value
 marker.material_override.albedo_color.a=value
 if is_instance_valid(commander_insignia):commander_insignia.modulate.a=value
 if is_instance_valid(raid_chest_icon):raid_chest_icon.modulate.a=value
 if is_instance_valid(rescue_marker):rescue_marker.modulate.a=value
 if is_instance_valid(carry_marker):carry_marker.modulate.a=value
 if is_instance_valid(shared_marker):shared_marker.modulate.a=value
 if is_instance_valid(condition_marker):
  condition_marker.modulate.a=value
  condition_marker.outline_modulate.a=value
 if is_instance_valid(sleep_marker):sleep_marker.modulate.a=value

func screen_bounds(camera: Camera3D) -> Rect2:
 var foot=global_position+sprite.position
 var projected=camera.unproject_position(foot)
 var density=projected.distance_to(camera.unproject_position(foot+camera.global_transform.basis.x))
 var pixel_scale=Vector2(sprite.scale.x,sprite.scale.y)*sprite.pixel_size*density
 var texture_size=sprite.texture.get_size()
 var corner=Vector2(sprite.offset.x,-texture_size.y-sprite.offset.y)*pixel_scale
 var bounds=Rect2(projected+corner,texture_size*pixel_scale)
 if is_instance_valid(commander_insignia) and commander_insignia.visible:
  bounds=bounds.merge(commander_screen_bounds(camera))
 if is_instance_valid(raid_chest_icon) and raid_chest_icon.is_visible_in_tree():
  bounds=bounds.merge(marker_screen_bounds(raid_chest_icon,camera))
 if is_instance_valid(rescue_marker) and rescue_marker.visible:bounds=bounds.merge(rescue_screen_bounds(camera))
 if is_instance_valid(carry_marker) and carry_marker.visible:bounds=bounds.merge(carry_screen_bounds(camera))
 if is_instance_valid(shared_marker) and shared_marker.visible:bounds=bounds.merge(shared_screen_bounds(camera))
 return bounds

func commander_screen_bounds(camera: Camera3D) -> Rect2:
 return marker_screen_bounds(commander_insignia,camera)

func rescue_screen_bounds(camera: Camera3D) -> Rect2:
 return marker_screen_bounds(rescue_marker,camera)

func carry_screen_bounds(camera: Camera3D) -> Rect2:
 return marker_screen_bounds(carry_marker,camera)

func shared_screen_bounds(camera: Camera3D) -> Rect2:
 return marker_screen_bounds(shared_marker,camera)

func marker_screen_bounds(icon: Sprite3D,camera: Camera3D) -> Rect2:
 if not is_instance_valid(icon) or not icon.is_visible_in_tree():return Rect2()
 var center=camera.unproject_position(icon.global_position)
 var density=center.distance_to(camera.unproject_position(icon.global_position+camera.global_basis.x))
 var extent=icon.texture.get_size()*icon.pixel_size*density
 return Rect2(center-extent*.5,extent)
