extends SceneTree
const Looks=preload("res://scripts/equipment_visuals.gd")
const Icons=preload("res://scripts/weapon_icons.gd")
const Fighters=preload("res://scripts/fighters.gd")
const Rules=preload("res://scripts/rules.gd")
const Rig=preload("res://tests/test_rig_batching.gd")
const Stave=preload("res://scripts/watchtower_stave.gd")
const Projectile=preload("res://scripts/combat_projectile.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
var flights=[]
func _initialize():call_deferred("run")

func watch_flight(node):
 if not node is Projectile:return
 await process_frame
 flights.append(node.body.get_node("Tip").mesh.get_aabb().size.x)
 assert(node.body.get_node("Shaft").material_override.albedo_color==Color(Looks.profiles.javelin.grip),"Real cinematic carries equipped shaft color into flight")

func closed_mesh(mesh: Mesh,normal_alignment=.999):
 var arrays=mesh.surface_get_arrays(0);var vertices=arrays[Mesh.ARRAY_VERTEX];var source_normals=arrays[Mesh.ARRAY_NORMAL];var edges={}
 var indices=arrays[Mesh.ARRAY_INDEX];var points=[];var normals=[]
 if indices==null or indices.is_empty():indices=range(vertices.size())
 for index in indices:points.append(vertices[index]);normals.append(source_normals[index])
 for i in range(0,points.size(),3):
  var normal=(points[i+1]-points[i]).cross(points[i+2]-points[i])
  assert(normal.length()>.000001 and normal.normalized().dot(normals[i])<-normal_alignment,"Item geometry has outward normals and no collapsed triangles")
  for j in range(3):
   var a=str(points[i+j].snapped(Vector3.ONE*.000001));var b=str(points[i+(j+1)%3].snapped(Vector3.ONE*.000001))
   var edge=a+":"+b if a<b else b+":"+a;edges[edge]=edges.get(edge,0)+1
 for count in edges.values():assert(count==2,"Every item blade/head is closed")

func visual_signature(hand: Node3D) -> String:
 var signature="";var inverse=hand.global_transform.affine_inverse()
 for mesh in hand.find_children("*","MeshInstance3D",true,false):
  var transform=inverse*mesh.global_transform
  for vertex in mesh.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:signature+=str((transform*vertex).snapped(Vector3.ONE*.00001))
  var material=mesh.material_override
  signature+=str(material.get_shader_parameter("tint") if material is ShaderMaterial else material.albedo_color)
 return signature.sha256_text()

func run():
 var rules=Rules.new();var painter=Fighters.new();painter.batching_enabled=false
 for item in rules.equipment:
  var icon=Icons.get_item_icon(item.id,item.kind)
  assert(icon!=null and icon.get_size()==Vector2(48,48) and icon.resource_path.get_basename()=="res://assets/ui/items/"+item.id,"Missing individual inventory icon for "+item.name)
 var stage=Node3D.new();root.add_child(stage);var signatures={};var samples=0
 verify_pauldrons()
 verify_elbow_guard()
 await verify_cuirasses(painter,rules,stage)
 await verify_shields(painter,rules,stage)
 await verify_quivers(painter,rules,stage)
 assert(Looks.profiles.size()==rules.equipment.size())
 for item in rules.equipment:
  assert(Looks.resolve(item.kind,item.id)==item.id and Looks.profiles[item.id].kind==item.kind)
  assert(Looks.resolve(item.kind,"missing")==Looks.DEFAULT[item.kind],"Unknown equipment falls back within its kind")
  if item.kind!="sword":assert(Looks.resolve(item.kind,"iron_sword")==Looks.DEFAULT[item.kind],"Mismatched item/kind cannot attach the wrong weapon")
  if item.kind in ["sword","lance","axe"]:
   var mesh=Looks.blade(item.id);assert(mesh==Looks.blade(item.id),"Each item shares cached source geometry")
   closed_mesh(mesh)
   var reach={"sword":-1.075,"lance":-1.62,"axe":-.97}[item.kind]
   assert(is_equal_approx(mesh.get_aabb().position.z,reach),"New item silhouettes keep their tested class contact reach")
   if item.id=="iron_axe":
    var bounds=mesh.get_aabb()
    assert(bounds.position.x<-.38 and bounds.end.x<.15,"The company axe has a short rounded poll")
    assert(Looks.trail_edge("axe",item.id)[1].is_equal_approx(Vector3(-.30,0,-.97)),"The strike keeps its original blade tip")
   if item.id=="great_axe":
    var bounds=mesh.get_aabb()
    assert(bounds.position.x<-.4 and bounds.end.x<-bounds.position.x*.5,"The Breaker has one broad edge and a short poll")
  var unit=rules.roster.filter(func(recruit):return recruit.weapon==item.kind)[0].duplicate(true);unit.team="player";unit.item=item.id
  for direction in [-1,1]:
   var actor=painter.build(stage,unit,Vector3.ZERO);actor.set_process(false);actor.rotation.y=-direction*PI/2;actor.pose_tween.kill()
   var hand=actor.bones.Weapon;assert(hand.get_meta("equipment")==item.id)
   if item.id=="war_hammer":assert(hand.has_node("HammerHead") and not hand.has_node("AxeBlade"),"War hammer has its own solid blunt head")
   if item.id=="iron_axe":
    var axe=hand.get_node("AxeBlade")
    assert(axe.material_override.vertex_color_use_as_albedo)
    var tones=Array(axe.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR])
    assert(tones.any(func(tone):return tone.r>.8) and tones.any(func(tone):return tone.r<.5))
    for fitting in ["CompanyAxeEye","CompanyAxePinBack","CompanyAxePinFront"]:assert(hand.has_node(fitting))
   if item.id=="great_axe":
    var fitted=hand.get_node("AxeBlade").mesh.surface_get_arrays(0)
    assert(fitted[Mesh.ARRAY_VERTEX]==Looks.blade(item.id).surface_get_arrays(0)[Mesh.ARRAY_VERTEX])
    var tones=Array(fitted[Mesh.ARRAY_COLOR])
    assert(tones.size()==fitted[Mesh.ARRAY_VERTEX].size())
    var steel=Color(Looks.profiles[item.id].steel).darkened(.18).srgb_to_linear()
    assert(tones.any(func(tone):return absf(tone.r-steel.r)<.005))
    assert(tones.any(func(tone):return tone.r>.8),"The brighter grinding stays attached to the cutting edge")
    for fitting in ["BreakerCollar","BreakerRivetBack","BreakerRivetFront"]:assert(hand.has_node(fitting))
   if item.kind=="staff":verify_staff(actor,hand,Looks.profiles[item.id])
   if direction==1:
    if item.kind=="bow":verify_bow_stave(hand)
    var signature=visual_signature(hand)
    assert(not signatures.has(signature),"All equipped items differ in actual geometry or visible materials")
    signatures[signature]=item.id
   var before=Rig.signature(actor);painter.batch_rig(actor);Rig.equivalent(before,Rig.signature(actor))
   assert(actor.bones.Weapon==hand and hand.get_meta("equipment")==item.id,"Item identity and moving grip survive batching")
   actor.aim_at(Vector3(direction*4,1.1,0))
   for pose in ["idle","windup","strike","recover","victory"]:
    var motion=actor.pose(pose,1)
    for step in range(4):
     motion.custom_step(.25);actor.apply_constraints()
     for mesh in hand.find_children("*","MeshInstance3D",true,false):
      if not mesh.is_visible_in_tree():continue
      for vertex in mesh.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:assert(mesh.to_global(vertex).y>-.01,"Every item stays above ground through ready, attack and finishing poses: "+item.id+" "+pose)
     if item.kind=="bow":
      var tension=hand.get_node("BowStave").get_blend_shape_value(0)
      assert(is_equal_approx(tension,actor.bow_draw),"The packed bow retains individual tension after batching")
      var flex: Vector2=hand.get_meta("bow_flex")
      var height=hand.get_meta("bow_height")-flex.x*tension
      var string_depth=.22+flex.y*tension
      for i in range(2):
       var string=actor.bones["BowStringTop" if i==0 else "BowStringBottom"]
       var endpoint=string.to_global(Vector3(0,.5,0))
       assert(endpoint.distance_to(hand.to_global(Vector3(0,height if i==0 else -height,string_depth)))<.0001,"Bowstrings meet the actual limb tips at every bow size and draw")
     samples+=1
   actor.queue_free();await process_frame
  unit.team="enemy";var enemy=painter.build(stage,unit,Vector3.ZERO)
  assert(enemy.bones.Weapon.get_meta("equipment")==item.id,"Enemies use the same equipped item appearance")
  enemy.queue_free();await process_frame
 var thrown=Node3D.new();stage.add_child(thrown)
 var look=Looks.profiles.javelin;Projectile.physical_geometry(thrown,"lance",look)
 assert(is_equal_approx(thrown.get_node("Tip").mesh.get_aabb().size.x,Looks.blade("javelin").get_aabb().size.x),"Held and thrown javelins share head width")
 assert(thrown.get_node("Shaft").material_override.albedo_color==Color(look.grip) and thrown.get_node("Tip").material_override.albedo_color==Color(look.steel),"Thrown spear retains the equipped material colors")
 assert(signatures.size()==rules.equipment.size())
 stage.queue_free();await process_frame
 var app=load("res://main.tscn").instantiate();app.settings_path="";app.save_path="/private/tmp/poem-equipment-visuals-test.json";root.add_child(app);await process_frame
 app.game.start_battle();app.make_map();app.show_battle();app.stage.child_entered_tree.connect(watch_flight)
 var attacker=app.game.units[0];var target=app.game.living("enemy")[0]
 attacker.weapon="lance";attacker.item="javelin";attacker.job="Knight";attacker.x=8;attacker.y=4;target.x=10;target.y=4
 var saved=app.game.save_data("battle").duplicate(true);var rng=app.game.rng.state
 await app.cinematic(attacker,target,[{"actor":attacker.id,"target":target.id,"hit":true,"crit":false,"damage":1,"remaining":19}],{attacker.id:20,target.id:20})
 assert(flights.size()==1 and is_equal_approx(flights[0],Looks.blade("javelin").get_aabb().size.x),"Actual thrown attack uses its equipped javelin head")
 assert(app.game.save_data("battle")==saved and app.game.rng.state==rng,"Item art never changes combat outcome or random state")
 await Shutdown.dispose(app);await process_frame
 print("PASS: all catalogued weapon appearances are distinct, closed cached blade/head geometry, retained reach, %d grounded pose samples, closed ridged breastplates / mirrored capped pauldrons / fitted trim, bowed shields, open quivers/feather clearance, bowstring endpoints, enemy equipment and thrown spear continuity"%samples)
 quit()

func verify_bow_stave(hand: Node3D):
 var mesh=hand.get_node("BowStave").mesh
 closed_mesh(mesh,.70)
 var arrays=mesh.surface_get_arrays(0)
 var vertices=arrays[Mesh.ARRAY_VERTEX]
 var height=hand.get_meta("bow_height")
 var flex: Vector2=hand.get_meta("bow_flex")
 var bent=Stave.bent_surface(arrays,height,flex)[Mesh.ARRAY_VERTEX]
 assert(mesh.get_blend_shape_count()==1)
 for side in [-1,1]:
  var nock=Vector3(0,side*height,.22)
  var index=vertices.find(nock)
  assert(index>=0,"The relaxed stave reaches the original string anchor")
  assert(bent[index].distance_to(Vector3(0,side*(height-flex.x),.22+flex.y))<.00001)
 for index in vertices.size():
  if absf(vertices[index].y)<=Stave.GRIP_HALF_HEIGHT:
   assert(vertices[index]==bent[index],"The held grip cannot pull away from the fingers")
 assert(arrays[Mesh.ARRAY_COLOR].size()==vertices.size(),"The lamination and horn are painted on the stave")

func verify_staff(actor: Node3D,hand: Node3D,look: Dictionary):
 var crystal=hand.get_node("StaffCrystal") as MeshInstance3D
 closed_mesh(crystal.mesh)
 assert(crystal.mesh==Looks.staff_crystal_mesh() and crystal.material_override.emission==Color(look.core))
 assert(actor.socket_position("projectile").distance_to(crystal.global_position)<.00001,"Healing leaves the visible crystal")
 var radii=Looks.STAFF_BAND_RADII[int(look.rings)]
 assert(hand.get_children().filter(func(node):return node.name.begins_with("StaffBand")).size()==look.rings)
 for index in range(radii.size()):
  var band=hand.get_node("StaffBand%d"%index) as MeshInstance3D
  assert(band.position==crystal.position,"Band center %s matches crystal %s"%[band.position,crystal.position])
  assert(band.mesh==Looks.staff_band(radii[index]),"Bands share geometry and keep the gaps clear of silhouette outlines")
  assert((band.basis*Vector3.UP).is_equal_approx(Vector3.BACK),"The main bands stand upright around the crystal")
  assert(band.mesh.inner_radius>crystal.mesh.get_aabb().size.y*.5+.002)
 var cross_band=hand.get_node("StaffCrossBand") as MeshInstance3D
 assert((cross_band.basis*Vector3.UP).is_equal_approx(Vector3.RIGHT) and cross_band.mesh==Looks.staff_band(radii.back()))
 var socket=hand.get_node("StaffSocket") as MeshInstance3D
 var half_height=socket.mesh.get_aabb().size.y*.5
 var outer_base=crystal.position.y-float(radii.back())
 assert(socket.position.y-half_height<outer_base and socket.position.y+half_height>outer_base)

func shield_intersection(mesh: Mesh,xy: Vector2) -> Variant:
 var points=mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX];var nearest=null
 for i in range(0,points.size(),3):
  var hit=Geometry3D.ray_intersects_triangle(Vector3(xy.x,xy.y,-1),Vector3.BACK,points[i],points[i+1],points[i+2])
  if hit!=null and (nearest==null or hit.z<nearest.z):nearest=hit
 return nearest

func verify_shields(painter,rules,stage):
 var shape=preload("res://scripts/knight_shield.gd")
 var body=shape.body_mesh();var trim=shape.trim_mesh()
 assert(body==shape.body_mesh() and trim==shape.trim_mesh(),"Knights share cached shield geometry")
 closed_mesh(body)
 var vertex_total=0
 for mesh in [body,trim]:
  var arrays=mesh.surface_get_arrays(0);var points=arrays[Mesh.ARRAY_VERTEX];var normals=arrays[Mesh.ARRAY_NORMAL]
  vertex_total+=points.size()
  for i in range(0,points.size(),3):
   var cross=(points[i+1]-points[i]).cross(points[i+2]-points[i])
   assert(cross.length()>.000001 and cross.normalized().dot(normals[i])<-.999)
  if mesh==trim:
   for vertex in points:
    var behind=shield_intersection(body,Vector2(vertex.x,vertex.y))
    assert(behind!=null and behind.z-vertex.z>.0009 and behind.z-vertex.z<.04,"Metal rim and crest remain just in front of the bowed panel without buried trim")
    assert(normals[0].z<-.9,"Shield ornament faces outward")
 assert(vertex_total==192,"Shield body and ornament share a 64-triangle budget")
 assert(shield_intersection(body,Vector2(0,-.35))!=null and shield_intersection(body,Vector2(.15,-.30))==null,"Heater shield tapers to a physical lower point")
 var center=shield_intersection(body,Vector2.ZERO);var side=shield_intersection(body,Vector2(.2,0))
 assert(center.z<side.z-.02,"Shield face bows outward from its rim")
 var knights=rules.roster.filter(func(unit):return unit.job=="Knight")
 for source in knights:
  for team in ["player","enemy"]:
   var unit=source.duplicate(true);unit.team=team
   var actor=painter.build(stage,unit,Vector3.ZERO);actor.set_process(false);actor.pose_tween.kill()
   var elbow=actor.bones.Shield
   assert(elbow.get_node("ShieldBody").mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]==body.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] and elbow.get_node("ShieldTrim").mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]==trim.surface_get_arrays(0)[Mesh.ARRAY_VERTEX],"Every heavy shield follows the actual off-hand forearm")
   for pose in ["idle","advance","windup","strike","guard","hit","victory"]:
    actor.pose(pose,1).custom_step(1);actor.apply_constraints()
    for vertex in body.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:assert(elbow.get_node("ShieldBody").to_global(vertex).y>0,"Shield stays above the floor in living combat poses")
    assert(actor.socket_position("guard").distance_to(elbow.get_node("ShieldBody").to_global(center))<.00001,"Guard contact follows the actual bowed panel center through every pose")
    if pose=="guard":assert((-elbow.global_basis.z).dot(-actor.global_basis.z)>.999,"Raised shield faces the incoming opponent instead of rotating backward with the forearm")
   actor.queue_free();await process_frame

func quiver_floor(mesh: Mesh,point: Vector2) -> Variant:
 var points=mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX];var nearest=null
 for i in range(0,points.size(),3):
  var hit=Geometry3D.ray_intersects_triangle(Vector3(point.x,1,point.y),Vector3.DOWN,points[i],points[i+1],points[i+2])
  if hit!=null and (nearest==null or hit.y>nearest.y):nearest=hit
 return nearest

func verify_quivers(painter,rules,stage):
 var shape=preload("res://scripts/quiver_visuals.gd")
 var body=shape.mesh("body");closed_mesh(body)
 var center=quiver_floor(body,Vector2.ZERO);var rim=quiver_floor(body,Vector2(.067,0))
 assert(center!=null and is_equal_approx(center.y,-.20) and rim!=null and is_equal_approx(rim.y,.24),"Quiver has an actual open cavity, solid floor and annular lip")
 assert(quiver_floor(body,Vector2(.09,0))==null)
 for tail in shape.TAILS:
  assert(tail.y>.45 and tail.y<.50)
  var floor_hit=quiver_floor(body,Vector2(tail.x,tail.z))
  assert(floor_hit!=null and is_equal_approx(floor_hit.y,-.20),"Each arrow is aligned with the opening rather than emerging through the cap or side")
 var shafts=shape.mesh("shafts").get_aabb();var feathers=shape.mesh("feathers").get_aabb()
 assert(shafts.position.y<.24 and shafts.end.y>.45 and feathers.position.y>.24,"Arrow shafts enter the container and all feathers clear the rim")
 assert(feathers.size.x<.12 and feathers.size.z<.12,"Feathered tails retain the archer's compact back silhouette")
 for part in ["body","rim","shafts","feathers"]:assert(shape.mesh(part)==shape.mesh(part),"Quiver source parts are cached")
 for source in rules.roster.filter(func(unit):return unit.weapon=="bow"):
  var unit=source.duplicate(true);unit.team="player"
  var actor=painter.build(stage,unit,Vector3.ZERO);actor.set_process(false);actor.pose_tween.kill()
  var quiver=actor.find_child("Quiver",true,false)
  assert(quiver!=null and quiver.get_child_count()==4,"All four quiver parts share one tilted attachment")
  assert(is_equal_approx(quiver.rotation.z,-.22))
  var feather=quiver.get_node("QuiverFeathers")
  assert(feather.material_override.next_pass.get_shader_parameter("width")==.001,"Fine feather edges retain their own narrow ink outline")
  for pose in ["idle","advance","windup","critical_windup","strike","recover","victory"]:
   actor.pose(pose,1).custom_step(1);actor.apply_constraints()
   for part in quiver.get_children():
    for vertex in part.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:assert(part.to_global(vertex).y>0,"Attached quiver clears the ground through bow animation")
  actor.queue_free();await process_frame

func verify_cuirasses(painter,rules,stage):
 var shape=preload("res://scripts/cuirass.gd");var plate=shape.mesh();var arrays=plate.surface_get_arrays(0)
 var points=arrays[Mesh.ARRAY_VERTEX];var normals=arrays[Mesh.ARRAY_NORMAL]
 assert(plate==shape.mesh() and points.size()==192,"Shared closed cuirass uses 64 triangles")
 closed_mesh(plate)
 for i in range(0,points.size(),3):
  var normal=(points[i+1]-points[i]).cross(points[i+2]-points[i])
  assert(normal.length()>.000001 and normal.normalized().dot(normals[i])<-.999,"Plate faces have nondegenerate clockwise winding and outward normals")
  var center=(points[i]+points[i+1]+points[i+2])/3.0
  if absf(normals[i].y)<.8:assert(Vector3(center.x,0,center.z+.015).dot(normals[i])>0,"Chest facets light outward")
 for uv in arrays[Mesh.ARRAY_TEX_UV]:assert(uv.x>=0 and uv.x<=1 and uv.y>=0 and uv.y<=1,"Painted steel coordinates remain inside the material patch")
 var chest=shield_intersection(plate,Vector2(0,.23));var waist=shield_intersection(plate,Vector2(0,.025));var side=shield_intersection(plate,Vector2(.15,.23))
 assert(chest!=null and waist!=null and side!=null and chest.z<waist.z-.04 and chest.z<side.z-.02,"Actual plate surface has a proud central ridge and narrows toward the waist")
 var ornament=shape.trim_mesh();var gold=ornament.surface_get_arrays(0)
 assert(ornament==shape.trim_mesh() and gold[Mesh.ARRAY_VERTEX].size()==60,"Fitted chest bands share one 20-triangle ornament")
 for vertex in gold[Mesh.ARRAY_VERTEX]:
  var panel=shield_intersection(plate,Vector2(vertex.x,vertex.y))
  assert(panel!=null and absf(panel.z-vertex.z-.0015)<.00001,"Every gold-band vertex follows the actual breastplate surface at 1.5 mm clearance")
 for i in range(0,gold[Mesh.ARRAY_VERTEX].size(),3):
  var a=gold[Mesh.ARRAY_VERTEX][i];var b=gold[Mesh.ARRAY_VERTEX][i+1];var c=gold[Mesh.ARRAY_VERTEX][i+2]
  var normal=(b-a).cross(c-a)
  assert(normal.length()>.000001 and normal.normalized().dot(gold[Mesh.ARRAY_NORMAL][i])<-.999 and gold[Mesh.ARRAY_NORMAL][i].z<-.8,"Chest ornament faces outward without degenerate folds")
 var seen=0;var units=[]
 for source in rules.roster:
  var unit=source.duplicate(true);unit.team="player";units.append(unit)
 for job in ["Knight","Vanguard","Rider"]:
  var unit=rules.roster.filter(func(entry):return entry.job==job)[0].duplicate(true);unit.team="enemy";unit.id="pauldron_"+job;units.append(unit)
 for unit in units:
  var actor=painter.build(stage,unit,Vector3.ZERO);actor.set_process(false);actor.pose_tween.kill()
  var armor=actor.bones.Body.get_node_or_null("Torso/Cuirass")
  var expected=unit.job in ["Knight","Vanguard","Rider"] and not (unit.team=="player" and unit.id=="lyra")
  assert((armor!=null)==expected,"Only existing armored outfits receive plate geometry")
  for arm_side in [-1,1]:
   var arm=actor.bones.LeftArm if arm_side<0 else actor.bones.Arm
   var elbow=actor.bones.LeftElbow if arm_side<0 else actor.bones.Elbow
   var cover=elbow.get_node("ElbowCover")
   assert(cover.get_meta("armored")==expected and cover.position==Vector3.ZERO,"Elbow covering follows the original joint and armor classification")
   if expected:
    assert(cover.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]==preload("res://scripts/elbow_guard.gd").mesh().surface_get_arrays(0)[Mesh.ARRAY_VERTEX],"Armored joints bind the shaped forged cup through outline setup")
   else:
    assert(cover.material_override is ShaderMaterial and cover.material_override.get_shader_parameter("tint")==actor.get_meta("costume_colors").cloth,"Soft sleeves continue across unarmored elbows instead of exposing a metal ball")
   var shoulder=arm.get_node_or_null("Pauldron");var rim=arm.get_node_or_null("PauldronRim")
   assert((shoulder!=null)==expected and (rim!=null)==expected,"Existing armor classes receive fitted metal shoulders; cloth sleeves keep their own shape")
   if expected:
    var pauldron=preload("res://scripts/pauldron.gd")
    assert(shoulder.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]==pauldron.mesh(arm_side,unit.job=="Knight").surface_get_arrays(0)[Mesh.ARRAY_VERTEX],"Visible shoulder binds its mirrored light/heavy plate after outline preparation")
    assert(rim.position==shoulder.position and shoulder.position==Vector3(arm_side*.025,0,0),"Fitted trim and plate share the existing animated shoulder attachment")
  if expected:
   seen+=1
   assert(armor.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]==points,"Outline preparation preserves the authored plate silhouette")
   for pose in ["idle","windup","strike","guard","critical_hit","down","victory_flourish","victory"]:
    actor.pose(pose,1).custom_step(1);actor.apply_constraints()
    for vertex in points:assert(armor.to_global(vertex).y>0,"Breastplate remains above the floor throughout combat and finishing")
  actor.queue_free();await process_frame
 assert(seen>0)

func verify_pauldrons():
 var Plate=preload("res://scripts/pauldron.gd")
 for heavy in [false,true]:
  var left={};var right={}
  for side in [-1,1]:
   var mesh=Plate.mesh(side,heavy);closed_mesh(mesh)
   var points=mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
   assert(mesh==Plate.mesh(side,heavy) and points.size()==288,"Mirrored closed shoulder plates share four cached 96-triangle variants")
   for point in points:
    assert(point.y>=-.156 and point.y<=.106 and absf(point.x)<=.161 and absf(point.z)<=.151,"Closed plate retains the shoulder's bounded envelope")
    if side<0:left[Vector3(-point.x,point.y,point.z).snapped(Vector3.ONE*.000001)]=true
    else:right[point.snapped(Vector3.ONE*.000001)]=true
   assert(Plate.point(0,0 if side>0 else 6,side,heavy).y<Plate.point(0,6 if side>0 else 0,side,heavy).y-.06,"Outer arm edge drops below the inner neck-facing edge")
   var rim=Plate.rim(side,heavy);assert(rim==Plate.rim(side,heavy))
   var gold=rim.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
   assert(gold.size()==72 and rim.surface_get_format(0)&Mesh.ARRAY_FORMAT_INDEX,"Fitted rim uses 24 indexed triangles and shares the other fittings' batch format")
   for i in range(0,gold.size(),3):
    assert((gold[i+1]-gold[i]).cross(gold[i+2]-gold[i]).length_squared()>1e-16)
    var sample=(gold[i]+gold[i+1]+gold[i+2])/3
    var direction=Vector3(sample.x,0,sample.z).normalized();var origin=sample+direction*.1;var nearest=INF
    for j in range(0,points.size(),3):
     var hit=Geometry3D.ray_intersects_triangle(origin,-direction,points[j],points[j+1],points[j+2])
     if hit!=null:nearest=minf(nearest,origin.distance_to(hit))
    assert(nearest>.1005 and nearest<.103,"Actual rim faces sit just outside the plate instead of passing through its lower facets")
  assert(left.size()==right.size() and left.keys().all(func(point):return right.has(point)),"Left/right plate silhouettes are exact mirrored geometry")

func verify_elbow_guard():
 var shape=preload("res://scripts/elbow_guard.gd");var mesh=shape.mesh();closed_mesh(mesh)
 var arrays=mesh.surface_get_arrays(0);var vertices=arrays[Mesh.ARRAY_VERTEX];var indices=arrays[Mesh.ARRAY_INDEX];var volume=0.0
 assert(mesh==shape.mesh() and indices.size()==360,"Armored elbows share one closed 120-triangle cup")
 assert(arrays[Mesh.ARRAY_TANGENT].size()==vertices.size()*4,"Forged cup shares the existing metal primitives' vertex format")
 for index in range(0,indices.size(),3):volume+=vertices[indices[index]].dot(vertices[indices[index+1]].cross(vertices[indices[index+2]]))/6.0
 assert(volume<0,"Forged cup uses outward Godot winding throughout its closed volume")
 for uv in arrays[Mesh.ARRAY_TEX_UV]:assert(Rect2(Vector2.ZERO,Vector2.ONE).grow(.00001).has_point(uv),"Painted steel stays within its existing texture coordinates")
 assert(mesh.get_aabb().end.z>.11 and mesh.get_aabb().size.x>.18 and mesh.get_aabb().size.y<.181,"Elbow silhouette has a rear point and side wings inside the joint envelope")
