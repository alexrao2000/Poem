extends RefCounted
## The apparition never enters the roster or provides sight. A pursuer
## must be able to make a normal strike from a legal destination.
const EMPTY=Vector2i(-1,-1)
const TINT=Color("8fe2dc")
const REACH=3

static func targets(game,caster: Dictionary) -> Dictionary:
 if game.field_decoy!=EMPTY or caster.team!="player" or caster not in game.units or not game.can_act(caster):return {}
 if game.StaffArts.name_for(game,caster)!=game.StaffArts.MIRROR_ART or not game.Wear.usable(game,caster):return {}
 var center=game.pos(caster)
 var bounds=Rect2i(Vector2i.ZERO,game.board_size())
 var occupied=game.occupied_tiles()
 var limited=game.Fog.active(game)
 var sight=game.Fog.sight(game) if limited else {}
 var result={}
 for offset in game.StaffArts.ActionRange.offsets(1,REACH,REACH):
  var tile=center+offset
  if not bounds.has_point(tile) or occupied.has(tile) or (limited and not sight.has(tile)):continue
  if game.terrain_profile(tile).move>0:result[tile]=[tile]
 return result

static func raise(game,caster: Dictionary,tile: Vector2i) -> bool:
 if not targets(game,caster).has(tile):return false
 game.field_decoy=tile
 game.StaffArts.finish_cast(game,caster)
 return true

static func pursuer(unit: Dictionary) -> bool:
 return unit.team=="enemy" and unit.weapon!="staff" and unit.get("ai","")=="pursue" and not unit.get("boss",false)

static func in_range(game,unit: Dictionary,position: Vector2i) -> bool:
 var offset=(game.field_decoy-position).abs()
 return game.in_weapon_range(unit,offset.x+offset.y)

static func response(game,unit: Dictionary,free: Array,moves: Dictionary) -> Dictionary:
 if game.field_decoy==EMPTY or not pursuer(unit):return {}
 var hazard=game.Flood.risk(game,unit)
 var best={}
 var cost=INF
 for point in free:
  var risk=float(moves[point])+hazard.get(point,0)
  if risk>=cost or not in_range(game,unit,point):continue
  cost=risk
  best={"position":point,"action":"strike_decoy","target":"","alert":true}
 return best

static func strike(game,unit: Dictionary) -> Vector2i:
 if game.field_decoy==EMPTY or not pursuer(unit) or not in_range(game,unit,game.pos(unit)):return EMPTY
 if not game.wait_unit(unit):return EMPTY
 var tile: Vector2i=game.field_decoy
 game.field_decoy=EMPTY
 unit.hp-=game.casting_cost(game.item_for(unit))
 game.Wear.spend(game,unit)
 return tile

static func valid(game,data: Dictionary,map: Array) -> bool:
 if not data.has("field_decoy"):return true
 var point=data.field_decoy
 return data.stage=="battle" and point is Array and point.size()==2 and game.trials.integer(point[0],0,map[0].length()-1) and game.trials.integer(point[1],0,map.size()-1)

static func figure(parent: Node3D,position: Vector3,catalog) -> Node3D:
 var root=Node3D.new()
 root.name="MirrorDecoy"
 parent.add_child(root);root.position=position
 var sentry=catalog.assets["unit.vanguard"]
 var index=int(sentry.clips.idle.south.frames[0])
 var frame=sentry.frames[index]
 var size: Vector2=catalog.frame_scale(sentry,frame)
 var image=Sprite3D.new()
 image.name="Reflection"
 image.texture=catalog.spent_frame_texture("unit.vanguard",index,true)
 image.pixel_size=1.0/48.0;image.centered=false
 image.offset=Vector2(-frame.pivot_px[0],frame.pivot_px[1]-frame.rect[3])
 image.scale=Vector3(size.x,size.y,1)
 image.position.y=.12;image.modulate=Color(TINT,.77)
 image.billboard=BaseMaterial3D.BILLBOARD_ENABLED;image.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
 image.no_depth_test=true;image.render_priority=2
 root.add_child(image)
 var glass=StandardMaterial3D.new()
 glass.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 glass.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 glass.albedo_color=Color(TINT,.66)
 var circle=TorusMesh.new()
 circle.inner_radius=.29;circle.outer_radius=.35
 circle.rings=8;circle.ring_segments=8
 var base=MeshInstance3D.new()
 base.mesh=circle;base.material_override=glass;base.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 root.add_child(base);base.position.y=.051
 var signpost=Label3D.new()
 signpost.name="Caption"
 signpost.text="DECOY";signpost.font_size=26;signpost.pixel_size=.008
 signpost.modulate=TINT;signpost.outline_modulate=Color("233d48");signpost.outline_size=9
 signpost.billboard=BaseMaterial3D.BILLBOARD_ENABLED;signpost.position.y=1.12
 signpost.no_depth_test=true;signpost.render_priority=3
 root.add_child(signpost)
 return root

static func rise(reflection: Node3D) -> Tween:
 var image: Sprite3D=reflection.get_node("Reflection")
 var label: Label3D=reflection.get_node("Caption")
 reflection.scale=Vector3(.68,.08,.68)
 image.modulate.a=0.0
 label.hide()
 var motion=reflection.create_tween().set_parallel(true)
 motion.tween_property(reflection,"scale",Vector3.ONE,.39).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
 motion.tween_property(image,"modulate:a",.77,.32)
 motion.tween_callback(label.show).set_delay(.28)
 return motion
