extends "res://scripts/combat_heal.gd"
## Quick map healing opens the same seal at tile scale. Tonics and terrain
## recovery use the recipient bloom without a caster flash.
const MAP_INVOCATION_TIME=.12
const BLOOM_TIME=.35

func cast(from: Vector3,to: Vector3,ground: Vector3,has_staff=true,hue=RECOVERY_TINT,invocation="") -> Tween:
 name="MapHeal";global_basis=Basis.IDENTITY
 resisted=invocation==RESISTED
 var tint=invocation_tint(invocation)
 var hostile=HOSTILE_TINTS.has(invocation)
 seal_tint=tint.lightened(.34) if hostile else PALE_TINT
 prepare(from,to,ground,has_staff,tint if hostile or invocation==WARD else hue,invocation)
 if resisted:seal.hide()
 seal.position.y+=.025
 glow=light(.55,tint);glow.name="RecoveryGlow";glow.global_position=to;glow.hide()
 for mesh in find_children("*","MeshInstance3D",true,false):
  mesh.material_override.no_depth_test=true;mesh.material_override.depth_draw_mode=BaseMaterial3D.DEPTH_DRAW_DISABLED
  mesh.material_override.render_priority=1 if mesh==seal else 3
 invoke(0)
 motion=create_tween()
 motion.tween_method(invoke,0.0,1.0,MAP_INVOCATION_TIME)
 motion.tween_callback(func():map_bloom(0);confirm_recovery())
 motion.tween_method(map_bloom,0.0,1.0,BLOOM_TIME)
 motion.finished.connect(queue_free)
 return motion

func map_bloom(progress: float):
 if resisted:return
 var radius=lerpf(.86 if custom_seal else .68,1.13,progress)
 paint_seal(radius,(1-progress)*.84,seal_tint)
 glow.show();glow.scale=Vector3.ONE*(.65+progress*.65);glow.material_override.albedo_color.a=sin(PI*progress)*.4
