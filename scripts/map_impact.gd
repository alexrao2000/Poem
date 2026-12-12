extends Node3D
## Small contact accents share the combat palette and spark shapes. The map
## keeps its own single damage label; misses emit no impact or gameplay rolls.
const Impact=preload("res://scripts/combat_impact.gd")
const Spell=preload("res://scripts/combat_spell.gd")
var glow: MeshInstance3D
var burst: MeshInstance3D
var guard: MeshInstance3D
var motion: Tween

func contact(point: Vector3,view: Camera3D,event: Dictionary,spell="") -> Tween:
 name="MapImpact";global_transform=Transform3D(view.global_basis.scaled(Vector3.ONE*(.55 if event.crit else .45)),point)
 var blocked=event.damage<=0
 var far_guard=event.get("far_guard",false)
 glow=MeshInstance3D.new();glow.name="ContactGlow";add_child(glow)
 var quad=QuadMesh.new();quad.size=Vector2.ONE*(.5 if blocked else 1.3 if event.crit else .9);glow.mesh=quad
 var surface=overlay();surface.albedo_texture=Impact.radial_texture()
 surface.albedo_color=Color("9caab5") if blocked else Color("ffca76") if spell.is_empty() else Spell.palette(spell).accent
 glow.material_override=surface;glow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 motion=create_tween().set_parallel(true)
 motion.tween_property(glow,"scale",Vector3.ONE*1.3,.16).from(Vector3.ONE*.4)
 motion.tween_property(surface,"albedo_color:a",0.0,.20)
 if blocked or far_guard:
  guard=MeshInstance3D.new();guard.name="FarGuardRings" if far_guard else "GuardRings";add_child(guard)
  guard.mesh=Impact.guard_mesh();guard.material_override=overlay();guard.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  if far_guard:guard.material_override.albedo_color=Impact.FAR_GUARD_TINT
  motion.tween_property(guard,"scale",Vector3.ONE*1.25,.20).from(Vector3.ONE*.65).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
  motion.tween_property(guard.material_override,"albedo_color:a",0.0,.16).set_delay(.04)
 if not blocked:
  burst=MeshInstance3D.new();burst.name="CriticalForks" if event.crit else "Sparks";add_child(burst)
  burst.mesh=Impact.burst_mesh(event.crit,spell);burst.material_override=overlay();burst.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  motion.tween_property(burst,"scale",Vector3.ONE*1.1,.20).from(Vector3.ONE*.45)
  motion.tween_property(burst.material_override,"albedo_color:a",0.0,.20)
  if event.get("weapon_break",false):Impact.add_break_arcs(self,motion,overlay())
 if event.has("ward_protection"):Impact.ward_crest(self,motion,overlay())
 motion.finished.connect(queue_free)
 return motion

static func overlay() -> StandardMaterial3D:
 var surface=Impact.accent_material();surface.no_depth_test=true;surface.depth_draw_mode=BaseMaterial3D.DEPTH_DRAW_DISABLED;surface.render_priority=3
 return surface
