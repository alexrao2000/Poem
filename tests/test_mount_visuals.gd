extends SceneTree
# Inspect the sculpted mount topology, coat and actual bridle clearance, then
# keep mounted head posture and attachment positions through live rig updates.

const Body=preload("res://scripts/mount_body.gd")
const Head=preload("res://scripts/mount_head.gd")
const Hair=preload("res://scripts/mount_hair.gd")
const Tack=preload("res://scripts/saddlecloth.gd")
const Clearance=preload("helpers/mount_clearance.gd")
const Mount=preload("res://scripts/mount_visuals.gd")
const Fighters=preload("res://scripts/fighters.gd")
const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
var triangles=[]
func _initialize():call_deferred("run")

func verify_closed(mesh: ArrayMesh):
 var arrays=mesh.surface_get_arrays(0);var points=arrays[Mesh.ARRAY_VERTEX];var normals=arrays[Mesh.ARRAY_NORMAL];var indices=arrays[Mesh.ARRAY_INDEX];var edges={};var volume=0.0
 for index in range(0,indices.size(),3):
  var a=points[indices[index]];var b=points[indices[index+1]];var c=points[indices[index+2]]
  volume+=a.dot(b.cross(c))/6.0
  var normal=normals[indices[index]]+normals[indices[index+1]]+normals[indices[index+2]]
  assert((b-a).cross(c-a).length()>.0000001 and (b-a).cross(c-a).dot(normal)<0,"Closed mounted detail has nondegenerate outward-lit triangles")
  for offset in range(3):
   var one=str(points[indices[index+offset]].snapped(Vector3.ONE*.000001));var two=str(points[indices[index+(offset+1)%3]].snapped(Vector3.ONE*.000001))
   var edge=one+":"+two if one<two else two+":"+one;edges[edge]=edges.get(edge,0)+1
 for count in edges.values():assert(count==2,"Every edge of a closed mounted detail belongs to two faces")
 assert(volume<-.00000001,"Closed components use outward Godot winding rather than inside-out shells")

func intersect(origin: Vector3,direction: Vector3):
 var closest=null;var distance=INF
 for triangle in triangles:
  var hit=Geometry3D.ray_intersects_triangle(origin,direction,triangle[0],triangle[1],triangle[2])
  if hit!=null and origin.distance_to(hit)<distance:distance=origin.distance_to(hit);closest=hit
 return closest

func run():
 var mesh=Body.mesh();verify_closed(mesh)
 assert(mesh==Body.mesh(),"Mounted identities share the sculpted torso and neck")
 var bounds=mesh.get_aabb()
 assert(bounds.position.x>=-.341 and bounds.end.x<=.341,"The sculpt retains saddle and stirrup width")
 assert(bounds.size.y>1.10 and bounds.size.z>1.44)
 var coat=mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
 assert(coat.size()==mesh.surface_get_array_len(0) and coat[0]!=coat[100],"The shared sculpt keeps its coat shading")
 verify_closed(Body.hoof())
 assert(is_equal_approx(Body.hoof().get_aabb().position.y,-1.0))
 var skull=Head.mesh(Color("a58164"),Color("4c3932"));verify_closed(skull)
 var arrays=skull.surface_get_arrays(0);var points=arrays[Mesh.ARRAY_VERTEX];var indices=arrays[Mesh.ARRAY_INDEX]
 var pigment=arrays[Mesh.ARRAY_COLOR]
 for index in range(0,indices.size(),3):triangles.append([points[indices[index]],points[indices[index+1]],points[indices[index+2]]])
 assert(skull.get_aabb().position.x>=-.16 and skull.get_aabb().end.x<=.16,"Tapered silhouette retains the bridle/eye attachment envelope")
 assert(pigment.size()==points.size() and pigment[0]!=pigment[120],"The closed head carries sculpted coat shading per vertex")
 var base=Color("a58164");var muzzle=Color("4c3932");var marking=Color("dac4a5")
 var forehead=Head.surface_point(.02,PI*.5)
 assert(Head.paint(forehead,base,muzzle,marking).get_luminance()>Head.paint(forehead,base,muzzle,Color.TRANSPARENT).get_luminance()+.12)
 var cheek=Head.surface_point(-.08,0)
 assert(Head.paint(cheek,base,muzzle,marking)==Head.paint(cheek,base,muzzle,Color.TRANSPARENT))
 var marked=Head.mesh(base,muzzle,marking)
 assert(marked!=skull and marked.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]==points,"The marked coat follows the same skull surface")
 var lower_forehead=Head.surface_point(-.155,PI*.5)
 var star=Head.mesh(base,muzzle,marking,true)
 assert(star!=marked and star.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]==points)
 assert(Head.paint(lower_forehead,base,muzzle,marking,true)==Head.paint(lower_forehead,base,muzzle,Color.TRANSPARENT))
 assert(Head.paint(lower_forehead,base,muzzle,marking).get_luminance()>Head.paint(lower_forehead,base,muzzle,marking,true).get_luminance()+.12)
 for part in ["crest","forelock","tail"]:
  var hair=Hair.mesh(part,muzzle)
  verify_closed(hair)
  var pigments=hair.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
  assert(hair==Hair.mesh(part,muzzle) and pigments[0]!=pigments[15],"Fitted mounts share shaded tapered locks by hair color")
 var crest_shapes={}
 for style in Mount.MANES.values():
  var styled=Hair.mesh("crest",muzzle,style)
  verify_closed(styled)
  assert(styled==Hair.mesh("crest",muzzle,style) and styled not in crest_shapes.values())
  assert(styled.get_aabb().size.x<.68 and styled.get_aabb().end.y<.88,"Each crest stays above the saddle and below the ear silhouette")
  var locks=styled.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
  var visible=0
  for point in locks:
   if absf(point.x)>Clearance.surface_width(point)+.006:visible+=1
  assert(visible>locks.size()*.25,"A distinct mane stays visible beyond the sculpted neck")
  crest_shapes[style]=styled
 assert(crest_shapes.swept.get_aabb().end.x>absf(crest_shapes.swept.get_aabb().position.x)+.07)
 assert(crest_shapes.roached.get_aabb().size.x<.18 and crest_shapes.roached.get_aabb().end.y>.77)
 verify_closed(Head.ear(base,muzzle))
 for lower in [false,true]:
  var fore=Body.limb(lower,Color.WHITE,Color.GRAY)
  var hind=Body.limb(lower,Color.WHITE,Color.GRAY,true)
  verify_closed(fore);verify_closed(hind)
  if lower:assert(hind.get_aabb().end.z>fore.get_aabb().end.z+.015,"The hock turns backward")
  else:assert(hind.get_aabb().position.z<fore.get_aabb().position.z-.04,"The thigh turns forward from the haunch")
 for side in [-1,1]:
  var blanket=Tack.mesh(side).surface_get_arrays(0)
  for point in blanket[Mesh.ARRAY_VERTEX]:
   if point.y<=.29:
    assert(absf(point.x)>.006+Clearance.surface_width(point),"The visible cloth hangs clear of the horse's ribs")
  for normal in blanket[Mesh.ARRAY_NORMAL]:assert(normal.x*side>0.0,"Each curved cloth panel faces outward")
  for point in Tack.mesh(side,true).surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
   assert(absf(point.x)>.004+Clearance.surface_width(point),"The embroidery follows the visible hem")
 verify_closed(Head.bridle())
 var samples=0
 for vertex in Head.bridle().surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
  var center=(Head.surface_point(vertex.z,0)+Head.surface_point(vertex.z,PI))*.5
  var direction=(vertex-center).normalized();var hit=intersect(vertex+direction*.1,-direction)
  assert(hit!=null,"Every leather strap vertex lies over actual skull/muzzle geometry")
  var gap=vertex.distance_to(hit)
  assert(gap>.001 and gap<.009,"Bridle follows the head with bounded 1–9 mm skin clearance: "+str(gap))
  assert((vertex-hit).dot(direction)>0,"Leather never sinks through the head")
  samples+=1
 for side in [-1,1]:
  var eye=intersect(Vector3(side*.25,.045,-.11),Vector3(-side,0,0))
  assert(eye!=null and absf(eye.x)<.15 and absf(eye.x)>.12,"The painted eye follows the cheek")
  assert(Head.paint(eye,base,muzzle,Color.TRANSPARENT).get_luminance()<base.get_luminance()*.67)
 var stage=Node3D.new();root.add_child(stage);stage.rotation.y=.7
 var painter=Fighters.new();painter.batching_enabled=false;var rules=Rules.new()
 var units=rules.roster.filter(func(unit):return unit.job=="Rider").duplicate(true)
 var enemy=units[0].duplicate(true);enemy.id="enemy_mount";enemy.team="enemy";units.append(enemy)
 var draft=Draft.new();draft.load_roads_between_template()
 var charter=draft.compile().content.roster
 var jory=charter.filter(func(unit):return unit.id=="recruit_jory")[0].duplicate()
 jory.company_identity=jory.id;jory.id=jory.art_id
 units.append(jory)
 var poses=0
 for unit in units:
  if not unit.has("team"):unit.team="player"
  var actor=painter.build(stage,unit,Vector3(35,0,0));actor.set_process(false)
  var torso=actor.bones.Horse.get_node("HorseBody")
  assert(torso.scale==Vector3.ONE and torso.mesh==mesh and torso.material_override.vertex_color_use_as_albedo,"The outline pass preserves the shared sculpt and painted coat")
  assert(not torso.material_override.next_pass.get_shader_parameter("directions_in_color"))
  var identity="enemy_rider" if unit==enemy else Mount.company_mount_id(unit)
  var appearance=Mount.palette(identity)
  assert(torso.material_override.albedo_color==Color(appearance.coat))
  if unit==enemy:
   var cloth=actor.bones.Horse.get_node("SaddleclothLeft").material_override
   assert(cloth.albedo_color==Color(appearance.saddlecloth) and Color(appearance.coat).get_luminance()<Color(Mount.palette("bram").coat).get_luminance())
  var hoof=actor.bones.HorseFoot0.get_node("Hoof")
  assert(hoof.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]==Body.hoof().surface_get_arrays(0)[Mesh.ARRAY_VERTEX],"The tapered hoof is retained through outline preparation")
  assert(actor.bones.Horse.has_node("SaddleclothLeft") and actor.bones.Horse.has_node("SaddleTrimRight"))
  assert(actor.bones.HorseKnee0.get_node("LowerLeg").mesh!=actor.bones.HorseKnee1.get_node("LowerLeg").mesh)
  if unit==jory:
   assert(actor.get_meta("mount_appearance")==Mount.palette("recruit_jory"),"Jory's coat follows his identity through the shared rider rig")
   assert(actor.get_meta("mount_appearance")!=Mount.palette(jory.id))
  var head=actor.bones.HorseHead
  assert(head.has_node("HorseSkull") and head.has_node("FittedBridle"),"All rider identities use the fitted head assembly")
  assert(head.has_node("HorseForelock") and actor.bones.Horse.has_node("HorseMane") and actor.bones.HorseTail.has_node("TailHair"))
  var style=Mount.MANES.get(identity,"loose")
  var mane=Color(appearance.mane)
  assert(actor.bones.Horse.get_node("HorseMane").mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]==Hair.mesh("crest",mane,style).surface_get_arrays(0)[Mesh.ARRAY_VERTEX])
  assert(head.get_node("HorseSkull").material_override.vertex_color_use_as_albedo)
  for side in [-1,1]:
   var suffix="Left" if side<0 else "Right"
   assert(head.get_node("HorseEar"+suffix).mesh is ArrayMesh)
   assert(head.get_node("HorseEye"+suffix).mesh==Head.eye(side))
   var ring=head.get_node("BitRing"+suffix)
   assert(is_equal_approx(ring.position.distance_to(preload("res://scripts/mounted_reins.gd").BIT*Vector3(side,1,1)),.024))
   assert(head.get_node("BitKeeper"+suffix).position.distance_to(ring.position)<.036)
  for key in ["idle","advance","windup","strike","critical_hit","down","victory"]:
   actor.pose(key,1).custom_step(1)
   for step in range(8):
    if key=="advance":actor.position.z-=.1
    actor._process(.1)
    assert(absf(head.rotation.x-Mount.HEAD_PITCH)<=.102,"Neither charge nor recoil overextends the neck")
    assert(head.to_global(Vector3(0,-.075,-.35)).y<head.to_global(Vector3(0,.045,-.11)).y-.18,"Muzzle remains below the eye line through all live poses")
    assert(actor.reins.paths.size()==2,"Reins remain attached as the fitted head moves")
    poses+=1
   if key=="windup":assert(head.rotation.x>Mount.HEAD_PITCH+.030,"The mount raises its muzzle with the windup")
   if key=="strike":assert(head.rotation.x<Mount.HEAD_PITCH-.044,"The mount drops its muzzle into the thrust")
   if key=="critical_hit":assert(head.rotation.x>Mount.HEAD_PITCH+.068,"A critical impact lifts the muzzle farther than an ordinary windup")
  actor.queue_free();await process_frame
 painter.batching_enabled=true
 var mounted=painter.build(stage,units[-1],Vector3.ZERO)
 var painted=mounted.bones.Horse.find_children("*","MeshInstance3D",false,false).filter(func(part):
  return part.material_override is StandardMaterial3D and part.material_override.vertex_color_use_as_albedo)
 assert(painted.size()==2,"Normal combat batching keeps one painted body and one painted mane")
 var batched_body=painted.filter(func(part):return part.mesh.get_aabb().is_equal_approx(bounds))
 assert(batched_body.size()==1 and batched_body[0].mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]==coat,"Normal combat batching and outlines retain the complete sculpt with its coat pigments")
 stage.queue_free();await process_frame
 print("PASS: sculpted body, closed tapered locks, distinct markings and %d strap rays with %d mounted posture samples across five identities"%[samples,poses])
 quit()
