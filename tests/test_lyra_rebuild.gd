extends SceneTree
## Verify the exported art at the real fighter entry point, including the
## surface paint that can be corrupted while editing Blender's UV layers.
const Imported=preload("res://scripts/imported_fighter.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
const Defeat=preload("res://scripts/combat_defeat.gd")

func _initialize():call_deferred("run")

func run():
 var app=load("res://main.tscn").instantiate()
 app.settings_path="";app.save_path="/private/tmp/poem-lyra-model-test-%d.json"%Time.get_ticks_usec()
 root.add_child(app);await process_frame
 app.prepare_stage_preview({"environment":"village"})
 app.preferences.values.character_models="revised"
 var spec=app.debug_vanguard.models.catalog.characters.lyra.duplicate(true)
 spec.scene="res://assets/models/lyra/rebuild.tscn";spec.supported_promotions=[]
 app.debug_vanguard.models.catalog.characters.lyra=spec
 var unit=app.game.roster.filter(func(u):return u.id=="lyra")[0].duplicate(true)
 unit.team="player"
 var actor=app.make_fighter(unit,Vector3(35,0,0))
 assert(actor is Imported and actor.model.get_meta("blender_rebuild",false))
 var rig=actor.model.get_node("Rig/Armature/Skeleton3D")
 var body=rig.get_node("LyraBlenderMesh")
 assert(body.skin.get_bind_count()>=50 and body.mesh.get_surface_count()==9)
 for node in rig.get_children():
  if node is MeshInstance3D:assert(node.visible==(node==body),"Only the new skin replaces Lyra’s source body")
 for index in body.skin.get_bind_count():
  var bone=rig.find_bone(body.skin.get_bind_name(index))
  assert(bone>=0 and (rig.get_bone_global_rest(bone)*body.skin.get_bind_pose(index)).is_equal_approx(Transform3D.IDENTITY))
 var face_index=-1
 for index in body.mesh.get_surface_count():
  var arrays=body.mesh.surface_get_arrays(index)
  var active=body.get_active_material(index)
  var low=1.0;var high=0.0
  for value in arrays[Mesh.ARRAY_COLOR]:
   assert(is_equal_approx(value.a,1.0),"The Blender paint attribute must stay separate from the UV data")
   low=minf(low,value.r);high=maxf(high,value.r)
  if active is ShaderMaterial:
   face_index=index
   assert(low<.01 and high>.99 and active.get_shader_parameter("face_map") is Texture2D)
 assert(face_index>=0)
 var prior=actor.socket_position("gaze")
 for phase in ["windup","strike","recover"]:
  actor.pose(phase,.01)
  await actor.pose_tween.finished
 assert(actor.socket_position("gaze").distance_to(prior)>.003)
 assert(actor.weapon_trail_points().size()>=2)
 var fade=Defeat.new();var faded=fade.own(body.get_active_material(face_index))
 fade.apply_visibility(.50)
 assert(faded.get_shader_parameter("defeat_visibility")==.50 and faded.get_shader_parameter("face_map") is Texture2D)
 fade.free()
 assert(app.debug_vanguard.models.issues.is_empty())
 await Shutdown.dispose(app)
 print("PASS: Lyra’s Blender mesh, nine surfaces, normalized opaque paint, named binds, posed sword sockets and face fade")
 quit()
