extends RefCounted
## Brass feed collars sit beside the standing tile. The released collar
## hinges outward and its exposed glass goes dark.

static func refresh(scenery,parent: Node3D,game):
 var engine=parent.get_node_or_null("SunEngineChamber/ClockworkOrbit")
 if engine!=null:engine.set_engine_feed(game.Anchors.feed_ratio(game))
 var fixtures=parent.get_node_or_null("EngineAnchors")
 var sites=game.Anchors.sites(game.info())
 if sites.is_empty() or not game.trials.flags.engine_anchors:
  if fixtures!=null:fixtures.hide()
  return
 if fixtures==null:
  fixtures=Node3D.new();fixtures.name="EngineAnchors";parent.add_child(fixtures)
  for site in sites:build(scenery,fixtures,game,site)
 fixtures.show()
 var limited=game.Fog.active(game)
 var seen=game.Fog.sight(game) if limited else {}
 for site in sites:
  var feed=fixtures.get_node(NodePath(site.id))
  feed.visible=not limited or seen.has(game.Winch.point(site.position))
  var released=game.Anchors.released(game,site)
  feed.get_node("LiveFeed").visible=not released
  feed.get_node("ReleasedFeed").visible=released

static func build(scenery,parent: Node3D,game,site: Dictionary):
 var tile=game.Winch.point(site.position)
 var root=Node3D.new();root.name=site.id;parent.add_child(root)
 root.position=Vector3(tile.x+.28,preload("res://scripts/map_surface.gd").height_at(game,tile),tile.y-.26)
 var iron=Color("394758")
 var bronze=Color("b99560")
 scenery.block(root,Vector3(0,.045,0),Vector3(.32,.09,.34),iron).name="AnchorFoot"
 scenery.cylinder(root,Vector3(0,.20,0),.30,.088,bronze)
 scenery.cylinder(root,Vector3(0,.35,0),.06,.138,iron)
 for angle in [0.0,TAU/3.0,2.0*TAU/3.0]:
  var flange=scenery.block(root,Vector3(sin(angle)*.097,.235,cos(angle)*.097),Vector3(.032,.24,.048),bronze)
  flange.rotation.y=angle
 for live in [false,true]:
  var cap=Node3D.new();cap.name="LiveFeed" if live else "ReleasedFeed";root.add_child(cap)
  var ring=TorusMesh.new()
  ring.inner_radius=.084;ring.outer_radius=.119;ring.rings=20;ring.ring_segments=8
  var rim=scenery.mesh(cap,ring,Vector3(0,.46,0),Vector3.ONE,scenery.material(bronze))
  rim.rotation.x=PI*.5 if live else .45
  var glass=scenery.cylinder(cap,Vector3(0,.421,0),.10,.051,Color("ffda88") if live else Color("646c70"))
  if live:
   var glow=glass.material_override.duplicate() as StandardMaterial3D
   glow.emission_enabled=true;glow.emission=Color("ffc470");glow.emission_energy_multiplier=1.4
   glass.material_override=glow
