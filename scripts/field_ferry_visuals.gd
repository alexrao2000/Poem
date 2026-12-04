extends RefCounted
## Mooring posts mark both ends of the route. The same skiff moves between
## those posts and rests slightly out over the channel when docked.

const Boats=preload("res://scripts/lowwater_camp.gd")
const WATER_HEIGHT=-.03

static func position(berth: Vector2i,far: Vector2i) -> Vector3:
 var shore=Vector2(berth)+Vector2(far-berth).normalized()*.73
 return Vector3(shore.x,WATER_HEIGHT,shore.y)

static func boat(parent: Node3D,site: Dictionary) -> Node3D:
 return parent.get_node_or_null(NodePath("FieldFerries/"+site.id+"/FerryHull"))

static func refresh(scenery,parent: Node3D,game):
 var fixtures=parent.get_node_or_null("FieldFerries")
 var sites=game.Ferries.available_sites(game,game.info())
 if sites.is_empty():
  if fixtures!=null:fixtures.hide()
  return
 if fixtures==null:
  fixtures=Node3D.new();fixtures.name="FieldFerries";parent.add_child(fixtures)
 fixtures.show()
 var visible=game.Ferries.marks(game)
 for route in fixtures.get_children():route.hide()
 for site in sites:
  if not fixtures.has_node(NodePath(site.id)):build(scenery,fixtures,game,site)
  var route=fixtures.get_node(NodePath(site.id))
  route.show()
  var ends=game.Ferries.berths(site)
  var berth=game.Ferries.dock(game,site)
  var far=ends[1-ends.find(berth)]
  var skiff=route.get_node("FerryHull")
  skiff.position=position(berth,far);skiff.rotation.y=atan2(far.x-berth.x,far.y-berth.y)
  skiff.visible=visible.has(berth)
  for index in ends.size():route.get_node("Berth%d"%index).visible=visible.has(ends[index])

static func build(scenery,parent: Node3D,game,site: Dictionary):
 var route=Node3D.new();route.name=site.id;parent.add_child(route)
 var hull=Node3D.new();hull.name="FerryHull";route.add_child(hull)
 Boats.rescue_skiff(scenery,hull,Vector3.ZERO,.81 if site.ferry.get("escort",false) else .67,0)
 if game.info().get("presentation","")=="valley_table":
  var mast=scenery.cylinder(hull,Vector3(.08,.23,.14),.47,.014,Color("aa8552"))
  mast.name="PilotsMast"
  var flag=preload("res://scripts/wind_cloth.gd").new();mast.add_child(flag)
  flag.position=Vector3(0,.19,0)
  flag.configure(Vector2(.25,.14),Color("43897c"),true,1.9)
 var ends=game.Ferries.berths(site)
 var Surface=preload("res://scripts/map_surface.gd")
 for index in ends.size():
  var berth=ends[index]
  var side=Vector2(ends[1-index]-berth).normalized().orthogonal()*.29
  var stand=Node3D.new();stand.name="Berth%d"%index;route.add_child(stand)
  stand.position=Vector3(berth.x+side.x,Surface.height_at(game,berth),berth.y+side.y)
  scenery.cylinder(stand,Vector3(0,.15,0),.36,.032,Color("594335"))
  var paint=Color("6bb3b4")
  scenery.block(stand,Vector3(0,.30,0),Vector3(.22,.10,.18),paint).rotation.y=PI*.25
  scenery.block(stand,Vector3(0,.34,0),Vector3(.12,.035,.12),Color("e9dfbd")).rotation.y=PI*.25

static func sail(skiff: Node3D,passenger: Node3D,docks: Array,ends: Array,skip: Callable,civilian: Node3D=null,civilian_from=Vector3.ZERO):
 var step: Vector2i=docks[1]-docks[0]
 var lower=position(docks[0],docks[1])
 var upper=position(docks[1],docks[0])
 var yaw=atan2(step.x,step.y)
 var deck=Vector3.UP*.19
 var stern=-Vector3(step.x,0,step.y).normalized()*.29
 var length=.78+float(step.abs().x+step.abs().y)*.08
 var motion=skiff.create_tween()
 motion.tween_method(func(t: float):
  var crossing=smoothstep(.15,.85,t)
  skiff.position=lower.lerp(upper,crossing)+Vector3.UP*sin(crossing*PI)*.035
  skiff.rotation.y=yaw
  if is_instance_valid(passenger):
   var boarding: Vector3=ends[0].lerp(lower+deck,smoothstep(0.0,.15,t))
   var landing: Vector3=upper.lerp(ends[1]-deck,smoothstep(.85,1.0,t))+deck
   passenger.position=boarding if t<.15 else landing if t>.85 else skiff.position+deck
  if is_instance_valid(civilian):
   var boarding: Vector3=civilian_from.lerp(lower+deck+stern,smoothstep(0.0,.15,t))
   var landing: Vector3=(upper+deck+stern).lerp(ends[1],smoothstep(.85,1.0,t))
   civilian.position=boarding if t<.15 else landing if t>.85 else skiff.position+deck+stern
 ,0.0,1.0,length)
 while motion.is_running() and not skip.call():await skiff.get_tree().process_frame
 if motion.is_running():motion.kill()
 skiff.position=upper
 if is_instance_valid(passenger):passenger.position=ends[1]
 if is_instance_valid(civilian):civilian.position=ends[1]
