extends SceneTree
func _initialize():call_deferred("run")
func seek(actor,clip,time):
 actor.player.get_animation(clip).loop_mode=Animation.LOOP_NONE
 actor.player.play(clip,0);actor.player.seek(time,true,true);actor.player.pause();actor.refresh_skeleton()
func run():
 var world=Node3D.new();root.add_child(world);var rules=load("res://scripts/rules.gd").new();var models=load("res://scripts/debug_source_models.gd").new(["caster","caster_female"])
 var count=0;var lowest=INF;var minimum_lift=INF;var maximum_step=0.0
 for id in ["tarin","vela","noor"]:
  var source=rules.roster.filter(func(value):return value.id==id)[0]
  for promotion in ["","star_sage","spellwarden"]:
   for item in ["ember","gale","thunder"]:
    var unit=source.duplicate(true);unit.team="player";unit.promotion=promotion;unit.item=item
    var actor=models.build(world,unit,Vector3.ZERO,true);assert(actor!=null and models.models.issues.is_empty());await process_frame;actor.set_process(false)
    var rig=actor.model.get_node("Rig/Armature/Skeleton3D");var folio=rig.get_node("BookHand/Folio");var book=folio.get_node("Weapon");var arm=rig.find_bone("upperarm_l")
    if id=="noor":check_noor_preparation(actor,rig)
    else:check_folio_preparation(actor,rig,id)
    for side in [-1,1]:
     actor.rotation.y=-side*PI/2
     for key in ["critical_windup","critical_strike"]:
      var mapping=actor.poses[key];var normal="Spell_Simple_Enter" if key=="critical_windup" else "Spell_Simple_Shoot";var previous=null
      for step in range(65):
       var time=lerpf(mapping.from,mapping.to,step/64.0);seek(actor,normal,time)
       var original=[]
       for bone in range(rig.get_bone_count()):original.append([rig.get_bone_pose_position(bone),rig.get_bone_pose_scale(bone),rig.get_bone_pose_rotation(bone)])
       var hand=rig.get_node("BookHand").transform;var palm=actor.socket_position("projectile")
       seek(actor,mapping.clip,time)
       for bone in range(rig.get_bone_count()):
        assert(rig.get_bone_pose_position(bone)==original[bone][0] and rig.get_bone_pose_scale(bone)==original[bone][1])
        if bone!=arm:assert(rig.get_bone_pose_rotation(bone).is_equal_approx(original[bone][2]),"Only the casting upper-arm rotation differs from its source")
       assert(rig.get_node("BookHand").transform.is_equal_approx(hand),"Critical gathering keeps the actual folio support unchanged")
       var current=rig.get_bone_pose_rotation(arm)
       if previous!=null:
        var angle=previous.angle_to(current);maximum_step=maxf(maximum_step,angle);assert(angle<.13)
       previous=current
       for mesh in book.find_children("*","MeshInstance3D",true,false):
        for vertex in mesh.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
         var y=mesh.to_global(vertex).y;lowest=minf(lowest,y);assert(y>.01)
       if step==64:
        if key=="critical_windup":
         var lift=actor.socket_position("projectile").y-palm.y;minimum_lift=minf(minimum_lift,lift);assert(lift>.06,"Critical gathering raises the free casting palm: "+str(lift))
        else:assert(actor.socket_position("projectile").distance_to(palm)<.00001,"Critical release returns to the exact ordinary launch point")
       count+=1
     for key in ["idle","windup","recover","hit","critical_hit","evade","down","guard","victory"]:
      folio.combat_pose("critical_windup");folio.combat_pose(key);assert(not folio.critical_prepared)
    actor.queue_free();await process_frame
 await check_reader(world,rules)
 world.queue_free();await process_frame
 print("PASS: 2196 ordinary casting preparation poses for Vela and Tarin, with both facings, all three folios and both promotions")
 print("PASS: ",count," critical casting samples, nine outfits, three folios, both headings, unchanged source bones/book support, minimum palm lift ",minimum_lift," m, book floor ",lowest," m, maximum arm step ",maximum_step," rad and exact ordinary launch endpoint")
 quit()

func check_reader(world: Node3D,rules):
 var models=preload("res://scripts/revised_enemy_models.gd").new()
 var reader=rules.roster.filter(func(unit):return unit.id=="vela")[0].duplicate(true)
 reader.id="upper_gallery_reader";reader.team="enemy"
 for folio in ["ember","gale","thunder"]:
  reader.item=folio
  var actor=models.build(world,reader,Vector3.ZERO,true)
  assert(actor!=null and models.models.issues.is_empty())
  await process_frame;actor.set_process(false)
  var rig=actor.model.get_node("Rig/Armature/Skeleton3D")
  assert(actor.poses.windup.camera=="ranged_preparation" and not actor.poses.critical_windup.has("camera"))
  check_folio_preparation(actor,rig,"imperial_arcanist")
  actor.queue_free();await process_frame
 print("PASS: 366 Imperial reader preparation poses across both facings and all three folios")

func check_folio_preparation(actor,rig,id: String):
 var vela=id=="vela"
 var reader=id=="imperial_arcanist"
 var section=actor.poses.windup
 assert(section.clip==("ReaderUnsealsTheFolio" if reader else "VelaTendsTheLight" if vela else "TarinReadsTheWind"))
 assert(section.duration==(.41 if reader else .45 if vela else .49))
 var arm=[rig.find_bone("upperarm_l"),rig.find_bone("lowerarm_l"),rig.find_bone("hand_l")]
 var folded_displacement=INF
 var opened_displacement=INF
 var maximum_step=0.0
 var largest_change=""
 var previous: Array[Quaternion]=[]
 for side in [-1,1]:
  actor.rotation.y=-side*PI/2
  previous.clear()
  for step in range(61):
   var time=lerpf(section.from,section.to,step/60.0)
   seek(actor,"Spell_Simple_Enter",time)
   var source=[]
   for bone in rig.get_bone_count():source.append(rig.get_bone_pose(bone))
   var book_hand=rig.get_node("BookHand").transform
   var casting_palm=actor.socket_position("projectile")
   seek(actor,section.clip,time)
   for bone in rig.get_bone_count():
    var current=rig.get_bone_pose(bone)
    assert(current.origin.is_equal_approx(source[bone].origin))
    if not arm.has(bone) or step==0 or step==60:assert(current.basis.is_equal_approx(source[bone].basis))
    else:assert(current.basis.get_scale().is_equal_approx(source[bone].basis.get_scale()))
   assert(rig.get_node("BookHand").transform.is_equal_approx(book_hand))
   var palm=actor.socket_position("projectile")
   var offset=rig.to_local(palm)-rig.to_local(casting_palm)
   if step==18:folded_displacement=minf(folded_displacement,-offset.y if vela or reader else -offset.x)
   if step==39:opened_displacement=minf(opened_displacement,offset.y if vela or reader else offset.x)
   if step==0 or step==60:assert(palm.distance_to(casting_palm)<.00001)
   for index in range(arm.size()):
    var rotation=rig.get_bone_pose_rotation(arm[index])
    if step==0:previous.append(rotation)
    else:
     var angle=previous[index].angle_to(rotation)
     if angle>maximum_step:
      maximum_step=angle
      largest_change="%s frame %s" % [rig.get_bone_name(arm[index]),step]
     previous[index]=rotation
 assert(folded_displacement>(.05 if vela or reader else .09),"The palm visibly moves toward the folio: "+str(folded_displacement))
 assert(opened_displacement>(.065 if reader else .08 if vela else .09),"The palm opens along the intended axis: "+str(opened_displacement))
 assert(maximum_step<.18,"The casting preparation stays continuous: %s rad at %s" % [maximum_step,largest_change])

func check_noor_preparation(actor,rig):
 var motion=rig.get_node("CompanyMotion")
 var gesture=motion.gesture
 assert(actor.poses.windup.duration==.44 and actor.poses.critical_windup.duration==.52)
 for phase in ["windup","critical_windup","strike"]:
  for progress in [0.0,.58,1.0]:
   var unchanged=preparation_palm(actor,motion,phase,progress,{})
   var posed=preparation_palm(actor,motion,phase,progress,gesture)
   if progress==.58:
    assert(unchanged.distance_to(posed)>.045,"Noor traces a visible arc with her casting hand")
   else:assert(unchanged.distance_to(posed)<.00001,"The accent joins the original pose at both endpoints")
 motion.gesture=gesture

func preparation_palm(actor,motion,phase: String,progress: float,gesture: Dictionary) -> Vector3:
 var section=actor.poses[phase]
 seek(actor,section.clip,lerpf(section.from,section.to,progress))
 motion.gesture=gesture
 motion.enter(phase,section,false)
 motion.settling=false
 motion.held_progress=progress
 motion._process_modification()
 actor.refresh_skeleton()
 return actor.socket_position("projectile")
