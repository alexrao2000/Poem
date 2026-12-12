extends SceneTree
## Scaled flights retain physical tip contact and spell identity. Actual map
## attacks verify sprite-body alignment, pre-contact health and committed saves.
const Projectile=preload("res://scripts/combat_projectile.gd")
const MapProjectile=preload("res://scripts/map_projectile.gd")
const Contact=preload("res://scripts/map_impact.gd")
const Rules=preload("res://scripts/rules.gd")
const Imported=preload("res://scripts/imported_fighter.gd")
const Encounters=preload("res://scripts/debug_encounters.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
var app
var target_id=""
var initial_health=0.0
var flights=[]
var impacts=[]
var observed=0
func _initialize():call_deferred("run")
func canonical(data):return JSON.parse_string(JSON.stringify(data))

func verify_shared_geometry(host: Node3D):
 for sample in [["bow",""],["lance",""],["axe",""],["magic","ember"],["magic","gale"],["magic","thunder"],["magic",""]]:
  var arena=Projectile.new();host.add_child(arena)
  var tactical=MapProjectile.new();host.add_child(tactical)
  var from=host.global_position+Vector3.UP;var to=from+Vector3.RIGHT*3
  arena.launch(from,to,sample[0],1,sample[1],{"width":.05}).kill()
  tactical.fly(from,to,sample[0],sample[1],{"width":.09}).kill()
  var models=arena.body.get_children();var scaled=tactical.body.get_children()
  assert(models.size()==scaled.size())
  for index in models.size():
   var first=models[index];var second=scaled[index]
   if sample[0]=="lance" and first.name=="Tip":
    assert(first.mesh!=second.mesh and first.mesh.get_aabb().size.x<second.mesh.get_aabb().size.x,
     "Each thrown spear tip retains the equipped width")
   else:
    assert(first.mesh==second.mesh,"Fixed shapes are shared between the two presentation modes")
   assert(first.material_override!=second.material_override and not first.material_override.no_depth_test and second.material_override.no_depth_test,
    "A map projectile can change depth without affecting the 3D projectile")
  if sample[0]=="bow":
   assert(models[2].mesh==models[3].mesh and models[3].mesh==models[4].mesh)
   assert(arena.flight_trace!=null and tactical.flight_trace==null)
  if sample[0]=="lance":
   assert(arena.flight_trace!=null and arena.lance_glint!=null)
   assert(tactical.flight_trace==null and tactical.lance_glint==null)
  arena.free();tactical.free()
 print("PASS: arrows, casting axes, spell pieces and shafts share geometry across both modes with independent materials and fitted spear tips")

func verify_arrow_trace(host: Node3D):
 var strip: Mesh
 var trace_samples=0
 for target in [Vector3(7,1.4,0),Vector3(-9,2.7,0),Vector3(.5,-.4,9.2)]:
  for miss in [false,true]:
   var shot=Projectile.new();host.add_child(shot)
   var from=Vector3(3,.7,-4)
   shot.launch(from,from+target,"bow",1,"",{},miss).kill()
   var trace=shot.flight_trace
   var material=trace.material_override as ShaderMaterial
   assert(not trace.visible and trace.global_transform==Transform3D(Basis.IDENTITY,shot.origin))
   assert(trace.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
   if strip==null:strip=trace.mesh
   assert(trace.mesh==strip and trace.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size()==26)
   assert(material.get_shader_parameter("travel")==shot.destination-shot.origin and material.get_shader_parameter("arc")==shot.arc)
   var distance=shot.origin.distance_to(shot.destination)
   var checks=[.25,.50,.80]
   if miss:checks.append(lerpf(1.0,shot.travel_end,.65))
   for time in checks:
    shot.progress=time;shot._process(0)
    var span: Vector2=material.get_shader_parameter("span")
    assert(trace.visible and material.get_shader_parameter("opacity")>0 and span.x>=0 and span.x<span.y)
    assert((span.y-span.x)*distance<=Projectile.ARROW_TRACE_LENGTH+.0001)
    assert(is_equal_approx((time-span.y)*distance,Projectile.ARROW_LENGTH))
    for at in [span.x,span.y,(span.x+span.y)*.5]:
     assert(trace.custom_aabb.has_point(trace.to_local(shot.point_at(at))))
    assert(trace.mesh==strip and trace.global_position==shot.origin)
    trace_samples+=1
   shot.progress=shot.travel_end;shot._process(0)
   assert(not trace.visible)
   shot.free()
 print("PASS: %d arrow trace samples use one strip, stay behind the tip along the real path, and vanish at hit or miss completion"%trace_samples)

func verify_arrow_grounding(host: Node3D):
 for side in [-1,1]:
  var shot=Projectile.new()
  host.add_child(shot)
  shot.miss_floor=host.global_position.y
  var origin=host.global_position+Vector3.UP*1.22
  var target=origin+Vector3(side*6.8,-.30,.18)
  await shot.launch(origin,target,"bow",.15,"",{},true).finished
  assert(shot.settling and not shot.flight_trace.visible)
  var release=shot.global_position
  assert(release.is_equal_approx(shot.point_at(shot.travel_end)))
  await create_timer(.37).timeout
  assert(is_equal_approx(shot.global_position.y,shot.miss_floor-.025))
  assert((shot.global_position.x-release.x)*side>.5 and shot.body.global_basis.z.y>0)
  var planted=shot.global_position
  await process_frame
  assert(shot.global_position==planted)
  shot.free()
 print("PASS: missed arena arrows retain their flight timing, land beyond the target in either direction, and release their trace")
 var pier_center=host.global_position
 var pier=preload("res://scripts/scenery.gd").harbor_arrow_deck.bind(pier_center,true)
 for depth in [0.0,2.61]:
  var shot=Projectile.new();host.add_child(shot)
  shot.miss_floor=pier_center.y;shot.accepts_landing=pier
  var from=pier_center+Vector3(-4.4,1.30,depth)
  var to=pier_center+Vector3(4.4,1.04,depth)
  await shot.launch(from,to,"bow",.13,"",{},true).finished
  if depth==0:
   assert(shot.settling)
   await create_timer(.37).timeout
   assert(pier.call(shot.global_position) and is_equal_approx(shot.global_position.y,pier_center.y-.025))
   shot.free()
  elif is_instance_valid(shot):assert(shot.is_queued_for_deletion() and not shot.settling)
 print("PASS: a miss embeds beyond the target on the far pier and clears immediately past the planks over water")

func verify_lance_trace():
 for id in ["oren","bram"]:
  var unit=app.game.roster.filter(func(candidate):return candidate.id==id)[0].duplicate(true)
  unit.team="player";unit.item="javelin"
  for facing in [-1,1]:
   var actor=app.make_fighter(unit,Vector3(35,0,0))
   actor.rotation.y=-facing*PI/2.0
   var source=actor.projectile_source()
   assert(is_instance_valid(source))
   var shaft=source.get_node("LanceShaft")
   var rear=(shaft.transform*shaft.get_aabb()).end.z
   var leading=source.get_node("TrailTip").global_position
   var tail_distance=source.to_global(Vector3(0,0,rear)).distance_to(leading)
   for miss in [false,true]:
    var shot=Projectile.new();app.stage.add_child(shot)
    var target=leading+Vector3(facing*4.8,-.32,.2)
    shot.launch(actor.socket_position("projectile"),target,"lance",1.0,"",{},miss,source).kill()
    var trace=shot.flight_trace;var material=trace.material_override
    var glint=shot.lance_glint;var light=glint.material_override
    assert(shot.origin.distance_to(leading)<.0001 and is_equal_approx(tail_distance,shot.trace_tail))
    assert(not trace.visible and light.albedo_color.a==0)
    var distance=shot.origin.distance_to(target)
    var samples=[.55,.78,.91]
    if miss:samples.append(lerpf(1.0,shot.travel_end,.5))
    for time in samples:
     shot.progress=time;shot._process(0)
     var span: Vector2=material.get_shader_parameter("span")
     assert(trace.visible and material.get_shader_parameter("opacity")>0 and light.albedo_color.a>0)
     assert(is_equal_approx((time-span.y)*distance,tail_distance))
     assert((span.y-span.x)*distance<=Projectile.LANCE_TRACE_LENGTH+.0001)
     assert(trace.custom_aabb.has_point(trace.to_local(shot.point_at(span.y))))
     assert(is_equal_approx(glint.global_position.distance_to(shot.global_position),.022))
    shot.progress=shot.travel_end;shot._process(0)
    assert(not trace.visible and light.albedo_color.a==0)
    shot.free()
   actor.free()
 print("PASS: foot and mounted javelins carry a glint on the tip and a streak behind the fitted shaft, with both cues fading after hits and misses")

func verify_fitted_axe():
 app.preferences.values.character_models="revised"
 for id in ["mara","dax"]:
  var unit=app.game.roster.filter(func(candidate):return candidate.id==id)[0].duplicate(true)
  unit.team="player";unit.item="casting_axe"
  for facing in [-1,1]:
   var actor=app.make_fighter(unit,Vector3(35,0,0))
   assert(actor is Imported and actor.poses.has("throw"))
   actor.rotation.y=-facing*PI/2.0
   var held=actor.projectile_source()
   actor.pose("throw_windup",1.0).custom_step(1.01)
   assert(held.visible and actor.player.assigned_animation=="AxeThrowAttack")
   actor.pose("throw",1.0).custom_step(1.01)
   assert(not held.visible and actor.player.assigned_animation=="AxeThrowAttack")
   var held_tip=held.get_node("TrailTip").global_position
   var landing=actor.global_position+Vector3(facing*4,1.1,0)
   var shot=Projectile.new();app.stage.add_child(shot)
   shot.launch(actor.socket_position("projectile"),landing,"axe",1.0,"",{},false,held).kill()
   var copied_tip=shot.body.get_node("HeldAxe/TrailTip")
   assert(copied_tip.global_position.distance_to(held_tip)<.0001,"The original fitted axe leaves the final hand pose")
   shot.progress=1.0;shot._process(0.0)
   assert(copied_tip.global_position.distance_to(landing)<.0001,"The same fitted head arrives before impact")
   actor.pose("recover",1.0).custom_step(1.01)
   assert(not held.visible)
   actor.pose("idle",1.0).custom_step(.1)
   assert(held.visible)
   assert(app.attack_uses_projectile("axe",2) and not app.attack_uses_projectile("axe",1))
   actor.pose("strike",1.0).custom_step(1.01)
   assert(held.visible and actor.player.assigned_animation=="Sword_Attack","An adjacent strike keeps the same axe in hand")
   shot.free();actor.free()
 print("PASS: four fitted axe throws leave the original grip, reach blade contact and recover on both sides")

func watch(node):
 if node is Contact:
  impacts.append(weakref(node));await process_frame
  assert(node.find_children("*","MeshInstance3D",true,false).all(func(mesh):return mesh.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF and mesh.material_override.no_depth_test and mesh.material_override.render_priority==3))
  assert(node.find_children("*","Label3D",true,false).is_empty(),"Map contact keeps the existing single damage cue")
  return
 if not node is Projectile:return
 var victim=app.unit_nodes[target_id];var point=app.map_contact_point(victim)
 var first=flights.is_empty();flights.append(weakref(node))
 await process_frame
 assert(node.visual_scale==.55 and node.body.global_basis.get_scale().is_equal_approx(Vector3.ONE*.55))
 assert(node.find_children("*","MeshInstance3D",true,false).all(func(mesh):return mesh.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF))
 assert(node.find_children("*","MeshInstance3D",true,false).all(func(mesh):return mesh.material_override.no_depth_test and mesh.material_override.render_priority==3 and mesh.material_override.depth_draw_mode==BaseMaterial3D.DEPTH_DRAW_DISABLED),"Tactical shots share the map figures' overlay depth without writing depth or casting shadows")
 if first:
  assert(impacts.is_empty(),"Contact sparks wait for the first projectile to arrive")
  assert(node.destination.distance_to(point)<.0001,"The first projectile aims at the displayed target body before recoil/evasion")
  assert(victim.hp_ratio==initial_health,"Health feedback waits for the flight to reach contact")
  var saved=Rules.new();assert(saved.load_game(app.save_path)=="battle" and canonical(saved.save_data("battle"))==canonical(app.game.save_data("battle")),"Resolved combat was committed before the projectile appeared")
 assert(not app.stage.visible and app.pieces.visible)
 observed+=1

func run():
 var host=Node3D.new();root.add_child(host);host.position=Vector3(3,.2,-4);host.rotation.y=.3;host.scale=Vector3.ONE*1.3
 verify_shared_geometry(host)
 verify_arrow_trace(host)
 await verify_arrow_grounding(host)
 var view=Camera3D.new();host.add_child(view);view.rotation=Vector3(-.7,.3,0)
 for spell in ["","ember","gale","thunder"]:
  for damage in [0,3]:
   for critical in [false,true]:
    var effect=Contact.new();host.add_child(effect)
    var point=Vector3(3,.8,-4);var clock=effect.contact(point,view,{"damage":damage,"crit":critical},spell);clock.pause()
    assert(effect.global_position.distance_to(point)<.0001 and effect.global_basis.z.normalized().dot(view.global_basis.z.normalized())>.9999)
    assert((effect.burst!=null)==(damage>0),"Blocked hits omit damaging sparks")
    assert((effect.guard!=null)==(damage==0),"Only blocked hits show guard rings, including critical and spell flags")
    if damage==0:
     assert(effect.glow.material_override.albedo_color==Color("9caab5"))
     assert(effect.guard.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size()==240 and effect.guard.material_override.no_depth_test and effect.guard.material_override.render_priority==3)
    elif not spell.is_empty():assert(effect.glow.material_override.albedo_color==effect.Spell.palette(spell).accent)
    var ref=weakref(effect);clock.custom_step(.10);assert(effect.glow.material_override.albedo_color.a<.6)
    clock.custom_step(.11);await process_frame;assert(ref.get_ref()==null)
 view.queue_free();await process_frame
 var samples=0
 for scale_value in [.55,1.0]:
  for entry in [["bow",""],["lance",""],["axe",""],["magic","ember"],["magic","gale"],["magic","thunder"]]:
   for direction in [Vector3.RIGHT,Vector3.LEFT,Vector3.FORWARD,Vector3.BACK]:
    for missed in [false,true]:
     var shot=Projectile.new();host.add_child(shot)
     var from=Vector3(3,.7,-4);var to=from+direction*2.5+Vector3.UP*.3
     shot.launch(from,to,entry[0],1,entry[1],{},missed,null,scale_value).kill();shot.set_process(false)
     assert(shot.point_at(1).distance_to(to)<.0001 and shot.body.global_basis.get_scale().is_equal_approx(Vector3.ONE*scale_value))
     assert((shot.travel_end>1)==missed and shot.point_at(shot.travel_end).distance_to(to)<.901)
     if entry[0]=="axe":
      shot.progress=.25;shot._process(0)
      var tangent=shot.destination-shot.origin+Vector3.UP*cos(.25*PI)*PI*shot.arc
      assert(absf(shot.body.global_basis.z.normalized().dot(tangent.normalized()))<.0001,"The axe turns a quarter rotation along the flight tangent")
     for step in 13:
      shot.progress=shot.travel_end*step/12.0;shot._process(0)
      assert(shot.global_position.distance_to(shot.point_at(shot.progress))<.0001)
      assert(shot.body.global_basis.get_scale().is_equal_approx(Vector3.ONE*scale_value),"Repeated aiming retains the chosen scale beneath a transformed parent")
      if entry[0] in ["bow","lance"]:
       var tip=shot.body.get_node("Tip")
       assert(tip.to_global(Vector3(0,0,tip.mesh.get_aabb().position.z)).distance_to(shot.point_at(shot.progress))<.0001)
      elif entry[0]=="axe":
       assert(shot.body.has_node("AxeShaft") and shot.body.has_node("AxeBlade"))
       if not missed and step==12:assert(shot.body.to_global(shot.axe_tip).distance_to(to)<.0001,"The axe blade reaches the contact point after rotating")
      elif step>0:assert(shot.wake.visible and shot.wake.mesh.get_surface_count()==1 and shot.spell==entry[1])
      samples+=1
     if entry[0]=="magic":
      var halo=shot.body.get_node("SpellGlow")
      if missed:
       assert(shot.wake.material_override.albedo_color.a==0 and halo.material_override.albedo_color.a==0)
       shot.progress=lerpf(1.0,shot.travel_end,.5);shot._process(0)
       assert(shot.global_position.distance_to(to)>.15)
       assert(is_equal_approx(shot.wake.material_override.albedo_color.a,.5))
       for part in shot.body.get_children():
        var expected_opacity=.175 if part==halo else .375
        assert(is_equal_approx(part.material_override.albedo_color.a,expected_opacity),"The core, halo and wake fade beyond the target")
       shot.progress=1.0;shot._process(0)
      assert(is_equal_approx(halo.material_override.albedo_color.a,.35),"A landed spell retains its full glow through contact")
     shot.queue_free();await process_frame
 host.queue_free();await process_frame
 var viewport=SubViewport.new();viewport.size=Vector2i(1440,900);viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED;root.add_child(viewport)
 app=load("res://main.tscn").instantiate();app.settings_path="";app.save_path="/private/tmp/poem-map-projectiles-%d.json"%Time.get_ticks_usec();viewport.add_child(app);await process_frame
 app.preferences.values.combat="map";app.preferences.values.auto_end=false
 app.make_map()
 verify_fitted_axe()
 verify_lance_trace()
 var index=0
 for sample in [["sera","longbow"],["oren","javelin"],["bram","javelin"],["mara","casting_axe"],["tarin","ember"],["tarin","gale"],["tarin","thunder"]]:
  viewport.size=[Vector2i(1024,640),Vector2i(1280,720),Vector2i(1440,900)][index%3];index+=1
  var setup=Encounters.start_recruit(app.game,sample[0],"",309,sample[1]);assert(not setup.is_empty())
  app.make_map();app.show_battle();await process_frame;await process_frame
  var actor=app.game.units.filter(func(u):return u.id==setup.actor)[0];var victim=app.game.units.filter(func(u):return u.id==setup.target)[0]
  app.selected=actor;app.click_tile(app.game.pos(victim));assert(app.target==victim)
  var expected=Rules.new();assert(expected.restore_save(app.game.save_data("battle"))=="battle")
  var expected_events=expected.combat(expected.units.filter(func(u):return u.id==actor.id)[0],expected.units.filter(func(u):return u.id==victim.id)[0]);assert(not expected_events.is_empty())
  target_id=victim.id;initial_health=app.unit_nodes[target_id].hp_ratio;flights.clear();impacts.clear();var before=observed
  app.pieces.child_entered_tree.connect(watch);app.player_attack();assert(app.busy)
  var deadline=Time.get_ticks_msec()+12000
  while app.busy and Time.get_ticks_msec()<deadline:
   await process_frame
   var card=app.ui.get_node_or_null("CasualtyCard")
   if card!=null:card.dismissed=true
   if is_instance_valid(app.reward_panel):app.reward_panel.request_continue()
  assert(not app.busy and observed>before and flights.all(func(ref):return ref.get_ref()==null))
  assert(impacts.size()==expected_events.filter(func(event):return event.hit).size() and impacts.all(func(ref):return ref.get_ref()==null),"Only landed attacks emit an accent, and every contact releases before map control returns")
  assert(canonical(app.game.save_data("battle"))==canonical(expected.save_data("battle")),"The visual flight adds no damage, XP, support or random rolls")
  app.pieces.child_entered_tree.disconnect(watch)
 await Shutdown.dispose(app);viewport.queue_free();await process_frame
 print("PASS: %d scaled/full-size flight samples across six projectiles, four directions and hits/misses; seven actual three-size ranged map attacks, body alignment, pre-contact health, committed state/RNG and cleanup"%samples)
 print("PASS: scaled and full-size missed spells travel beyond their aim and fade out after crossing it")
 quit()
