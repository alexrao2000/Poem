extends SceneTree
const Shutdown=preload("helpers/game_shutdown.gd")
const Rules=preload("res://scripts/rules.gd")
const MapOverlay=preload("res://scripts/map_overlay.gd")
const MapSurface=preload("res://scripts/map_surface.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
func _initialize():call_deferred("run")

func covers(vertices: PackedVector3Array,point: Vector2) -> bool:
 for i in range(0,vertices.size(),3):
  var triangle=PackedVector2Array()
  for j in range(3):triangle.append(Vector2(vertices[i+j].x,vertices[i+j].z))
  if Geometry2D.is_point_in_polygon(point,triangle):return true
 return false

func check_bends():
 var parent=Node3D.new();root.add_child(parent)
 var directions=[Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]
 for incoming in directions:
  for outgoing in directions:
   if Vector2(incoming).dot(Vector2(outgoing))!=0.0:continue
   for level in [0.0,MapSurface.BRIDGE_HEIGHT,MapSurface.SANCTUARY_HEIGHT]:
    var elevation=func(tile):return level if tile==Vector2i.ZERO else 0.0
    var route=MapOverlay.route(parent,[-incoming,Vector2i.ZERO,outgoing],elevation)
    var vertices=route.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
    var outside=Vector2(incoming-outgoing).normalized()
    for sample in [Vector2(.040,.060),Vector2(.075,.057)]:
     var point=outside*sample.x
     var height=-INF
     for i in range(0,vertices.size(),3):
      var hit=Geometry3D.ray_intersects_triangle(Vector3(point.x,.5,point.y),Vector3.DOWN,vertices[i],vertices[i+1],vertices[i+2])
      if hit!=null:height=maxf(height,hit.y)
     assert(is_equal_approx(height,level+sample.y),"The outer turn carries both colors at the height of its tile")
    assert(not covers(vertices,outside*.085),"Rounded turn stops at the edge of the route's dark outline")
 parent.free()

func check_wounded_movement():
 var game=Rules.new()
 assert(Debug.start(game,"wounded_bridge",Rules.DEFAULT_COMBAT_SEED))
 var bridge=Vector2i(7,4)
 var oren=game.at(Vector2i(3,4))
 var ivo=game.at(Vector2i(3,5))
 assert(oren.id=="oren" and ivo.id=="ivo" and oren.hp*4==oren.max_hp)
 assert(game.movement_allowance(oren)==3 and not game.reachable(oren).has(bridge))
 assert(not game.move_unit(oren,bridge) and not oren.moved)
 game.trials.flags.wounded_movement=false
 assert(game.movement_allowance(oren)==4 and game.reachable(oren).get(bridge,-1)==4)
 game.trials.flags.wounded_movement=true
 var saved=game.export_code("battle")
 var copy=Rules.new()
 assert(copy.import_code(saved)=="battle" and copy.trials.flags.wounded_movement)
 assert(not copy.reachable(copy.at(Vector2i(3,4))).has(bridge))
 var enemy=game.living("enemy")[1]
 var base=game.movement_allowance(enemy)
 enemy.hp=1
 assert(game.movement_allowance(enemy)==base-1)
 enemy.pinned=true
 assert(game.movement_allowance(enemy)==0)
 assert(game.heal(ivo,oren) and oren.hp*4>oren.max_hp and game.movement_allowance(oren)==4)
 assert(game.move_unit(oren,bridge) and game.pos(oren)==bridge)
 print("PASS: wounded allies and enemies use their true range, injury and flags survive a transfer, and healing opens the upper bridge")

func run():
 check_bends()
 check_wounded_movement()
 var g=Rules.new();var paths=0
 for chapter in range(12):
  g.chapter=chapter;g.start_battle()
  for unit in g.units:
   var before=g.rng.state;var position=g.pos(unit);var reachable=g.reachable(unit)
   for destination in reachable:
    var occupied=g.at(destination);var path=g.movement_path(unit,destination)
    if occupied!=null and occupied.id!=unit.id:
     assert(path.is_empty(),"A route cannot end on another unit");continue
    assert(not path.is_empty() and path[0]==position and path[-1]==destination)
    var cost=0
    for i in range(1,path.size()):
     assert(absi(path[i].x-path[i-1].x)+absi(path[i].y-path[i-1].y)==1,"Every step is orthogonal")
     assert(g.terrain(path[i]) not in ["#","~"],"Never travels through impassable terrain")
     var occupant=g.at(path[i]);assert(occupant==null or occupant.team==unit.team,"Never travels through enemy occupancy")
     cost+=2 if g.terrain(path[i]) in ["f","h"] else 1
    assert(cost==reachable[destination] and cost<=unit.move,"Route uses minimum weighted movement cost")
    paths+=1
   assert(g.rng.state==before and g.pos(unit)==position,"Route queries are pure")
   assert(g.movement_path(unit,Vector2i(-1,-1)).is_empty())
 var app=load("res://main.tscn").instantiate();app.settings_path="";app.save_path="/private/tmp/poem-movement-ui.json";root.add_child(app);await process_frame
 app.game.new_campaign();app.game.start_battle();app.make_map();app.show_battle();await process_frame
 var unit=app.game.units[0];var start=app.game.pos(unit);var destination=start
 for tile in app.game.reachable(unit):
  if app.game.at(tile)==null and app.game.movement_path(unit,tile).size()>=3:destination=tile;break
 assert(destination!=start)
 app.selected=unit;app.highlight();await process_frame;app.preview_route(destination)
 var overlay=app.markers.get_node("MovementRange")
 var vertices=overlay.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
 var reachable=app.game.reachable(unit)
 for y in range(app.game.board_size().y):
  for x in range(app.game.board_size().x):assert(covers(vertices,Vector2(x,y))==reachable.has(Vector2i(x,y)),"Range mesh covers exactly the reachable tile centers")
 assert(overlay.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"Tactical ink never casts physical shadows")
 assert(app.route_preview.get_child_count()==1,"Route shares a single draw mesh")
 assert(overlay.material_override==app.route_preview.get_child(0).material_override,"Range and route use one vertex-color material")
 vertices=app.route_preview.get_child(0).mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
 var path=app.game.movement_path(unit,destination)
 for i in range(1,path.size()):assert(covers(vertices,(Vector2(path[i-1])+Vector2(path[i]))*.5),"Arrow traces each legal movement segment")
 var direction=Vector2(path[-1]-path[-2]).normalized()
 assert(covers(vertices,Vector2(destination)+direction*.2),"Arrowhead points into the destination")
 assert(not covers(vertices,Vector2(destination)+direction*.4),"Arrowhead stays within its destination tile")
 app.click_tile(destination);await process_frame
 app.click_tile(start);assert(app.game.pos(unit)==destination,"Clicks during movement cannot issue another action")
 assert(app.busy and app.moving_id==unit.id,"Map actions lock while movement animates")
 assert(app.game.pos(unit)==destination,"Player move commits once before presentation")
 assert(app.unit_nodes[unit.id].position.distance_to(app.map_position(destination))>.01,"Visual travels from old position")
 while app.busy:await process_frame
 assert(app.unit_nodes[unit.id].position==app.map_position(destination))
 var actor=app.unit_nodes[unit.id]
 assert(actor.sprite.get_parent()==actor and actor.marker.get_parent()==actor and actor.health.get_parent()==actor,"Sprite, ground marker and HP travel in one group")
 assert(actor.player.state=="idle" and app.map_facings[unit.id]==actor.player.facing,"Walk returns to idle while retaining its last facing")
 app.cancel_selection();assert(app.game.pos(unit)==start and app.unit_nodes[unit.id].position==app.map_position(start),"Cancel restores both simulation and visuals")
 assert(app.sprites.size()==app.game.units.size())
 for other in app.game.units:
  if other.id!=unit.id:other.hp=0
 app.refresh_pieces();await process_frame
 actor=app.unit_nodes[unit.id]
 for zoom in [12.0,16.0,22.0]:
  app.camera.size=zoom
  var bounds=actor.screen_bounds(app.camera)
  assert(bounds.size.x>10 and bounds.size.y>10,"Picking uses projected sprite dimensions")
  assert(app.pick_map_unit(bounds.position+bounds.size*Vector2(.5,.2))==unit,"Upper body remains selectable at different map zooms")
  assert(app.pick_map_unit(bounds.end+Vector2(15,15))==null,"Outside sprite bounds falls through to terrain picking")
 for recruit in app.game.roster:
  var data=recruit.duplicate(true);data.team="player";data.acted=false
  var visual=app.MapUnit.new();app.pieces.add_child(visual);visual.configure(app.map_catalog,data)
  var expected="recruit."+data.id if app.map_catalog.assets.has("recruit."+data.id) else "unit."+data.job.to_lower()
  assert(visual.visual_id==expected,"Every recruit uses individual animation when available, otherwise its class sheet")
  visual.queue_free()
 await Shutdown.dispose(app);await process_frame
 print("PASS: ",paths," legal weighted routes across 12 maps, 24 rounded turns, shared overlay material, movement animation, action lock and undo restoration")
 quit()
