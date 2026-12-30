extends RefCounted
const MapSurface=preload("res://scripts/map_surface.gd")
const InkTide=preload("res://assets/shaders/ink-tide.gdshader")
# Unlit tactical marks follow raised walkable surfaces without hiding ground
# detail. Each layer keeps its own geometry and shares the vertex-color material.
# Routes ramp into raised tiles and fill the outside of each bend.
static var ink: StandardMaterial3D

static func quad(surface: SurfaceTool,points: Array,color: Color):
 for i in [0,1,2,0,2,3]:
  surface.set_normal(Vector3.UP);surface.set_color(color);surface.add_vertex(points[i])

static func rectangle(surface: SurfaceTool,center: Vector2,half: Vector2,height: float,color: Color):
 quad(surface,[Vector3(center.x-half.x,height,center.y-half.y),Vector3(center.x+half.x,height,center.y-half.y),Vector3(center.x+half.x,height,center.y+half.y),Vector3(center.x-half.x,height,center.y+half.y)],color)

static func finish(parent: Node3D,surface: SurfaceTool,label: String) -> MeshInstance3D:
 if ink==null:
  ink=StandardMaterial3D.new()
  ink.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  ink.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
  ink.vertex_color_use_as_albedo=true
  ink.vertex_color_is_srgb=true
  ink.cull_mode=BaseMaterial3D.CULL_DISABLED
 var node=MeshInstance3D.new();node.name=label;node.mesh=surface.commit()
 node.material_override=ink
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 parent.add_child(node);return node

static func tiles(parent: Node3D,points: Array,color: Color,height: float,label: String,elevation: Callable=Callable(),coverage: Dictionary={}) -> MeshInstance3D:
 if points.is_empty():return null
 var occupied={}
 for point in points:occupied[point]=true
 var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 for point in occupied:
  var level=height+(float(elevation.call(point)) if elevation.is_valid() else 0.0)
  var fill=color
  fill.a+=clampi(int(coverage.get(point,1))-1,0,2)*.14
  rectangle(surface,Vector2(point),Vector2.ONE*.425,level,fill)
  for step in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
   var edge=color.lightened(.35);edge.a=.26 if occupied.has(point+step) else .85
   var half=Vector2(.018,.455) if step.x!=0 else Vector2(.455,.018)
   rectangle(surface,Vector2(point)+Vector2(step)*.445,half,level+.001,edge)
 return finish(parent,surface,label)

static func flood_marks(parent: Node3D,points: Array,imminent: bool,elevation: Callable,folio=false,flow=Vector2i.ZERO):
 if points.is_empty():return
 var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 var color=Color("e9ffef") if imminent else Color("a2d9d2")
 var outline=Color("346c79")
 if folio:
  color=Color("ffd29e") if imminent else Color("e9adc3")
  outline=Color("5d3459")
 for point in points:
  var height=float(elevation.call(point))+.080
  if flow!=Vector2i.ZERO:
   var direction=Vector2(flow)
   var head=Vector2(point)+direction*.23
   var tail=Vector2(point)-direction*.35
   ribbon(surface,Vector3(tail.x,height,tail.y),Vector3(head.x,height,head.y),.066,0,outline)
   ribbon(surface,Vector3(tail.x,height,tail.y),Vector3(head.x,height,head.y),.035,.002,color)
   arrow(surface,head,direction,.20,height,outline)
   arrow(surface,head,direction,.15,height+.002,color)
   continue
  for offset in [-.13,.02]:
   var start=Vector3(point.x-.36,height,point.y+.23+offset)
   for index in 4:
    var end=start+Vector3(.18,0,.065 if index%2==0 else -.065)
    ribbon(surface,start,end,.038,0,outline)
    ribbon(surface,start,end,.017,.002,color)
    start=end
 return finish(parent,surface,"FloodMarks")

static func ink_seals(parent: Node3D,points: Array,elevation: Callable):
 if points.is_empty():return
 var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 var edges=[Vector3(-.38,0,0),Vector3(0,0,-.38),Vector3(.38,0,0),Vector3(0,0,.38)]
 for point in points:
  var center=Vector3(point.x,float(elevation.call(point))+.084,point.y)
  for index in edges.size():
   var start=center+edges[index]
   var end=center+edges[(index+1)%edges.size()]
   ribbon(surface,start,end,.072,0,Color("542842"))
   ribbon(surface,start,end,.029,.002,Color("f0adce"))
  rectangle(surface,Vector2(point),Vector2(.030,.14),center.y+.003,Color("f0adce"))
 return finish(parent,surface,"InkSealMarks")

static func guard_stops(parent: Node3D,points: Array,elevation: Callable):
 if points.is_empty():return
 var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 var shadow=Color("68403b")
 var gold=Color("ffdd9b")
 for point in points:
  var height=float(elevation.call(point))+.069
  for offset in [Vector2(-.32,-.29),Vector2(.32,-.29),Vector2(-.32,.29),Vector2(.32,.29)]:
   var center=Vector2(point)+offset
   rectangle(surface,center,Vector2(.091,.042),height,shadow)
   rectangle(surface,center,Vector2(.071,.022),height+.001,gold)
 return finish(parent,surface,"GuardLineStops")

static func patrol_stops(parent: Node3D,stops: Dictionary,elevation: Callable):
 if stops.is_empty():return
 var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 var border=Color("4e2b21")
 var gold=Color("ffda89")
 for point in stops:
  var mark=Vector3(point.x+.24,float(elevation.call(point))+.085,point.y+.23)
  var corners=[mark+Vector3.FORWARD*.19,mark+Vector3.RIGHT*.19,mark+Vector3.BACK*.19,mark+Vector3.LEFT*.19]
  for index in corners.size():
   var from: Vector3=corners[index]
   var to: Vector3=corners[(index+1)%corners.size()]
   ribbon(surface,from,to,.060,0,border)
   ribbon(surface,from,to,.032,.002,gold)
  if stops[point]:quad(surface,corners.map(func(corner):return mark.lerp(corner,.60)+Vector3.UP*.003),gold)
 return finish(parent,surface,"SentryPatrolStops")

static func staff_threats(parent: Node3D,points: Array,elevation: Callable):
 if points.is_empty():return
 var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 var edge=Color("26425a")
 var pale=Color("a1edf6")
 for point in points:
  var mark=Vector3(point.x+.23,float(elevation.call(point))+.061,point.y+.23)
  var corners=[Vector3.FORWARD,Vector3.RIGHT,Vector3.BACK,Vector3.LEFT]
  for index in corners.size():
   var a=mark+corners[index]*.16
   var b=mark+corners[(index+1)%corners.size()]*.16
   ribbon(surface,a,b,.035,0,edge)
   ribbon(surface,a,b,.018,.002,pale)
  rectangle(surface,Vector2(mark.x,mark.z),Vector2(.026,.026),mark.y+.003,pale)
 return finish(parent,surface,"StaffThreatRange")

static func drive_landing(parent: Node3D,origin: Vector2i,landing: Vector2i,elevation: Callable):
 var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 landing_mark(surface,origin,landing,float(elevation.call(landing))+.093,Color("783d24"),Color("ffe19b"),Color("673b20"))
 return finish(parent,surface,"DriveBackLanding")

static func current_landings(parent: Node3D,shifts: Array,elevation: Callable):
 var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 for move in shifts:
  landing_mark(surface,move.from,move.to,float(elevation.call(move.to))+.103,Color("173e4b"),Color("a6f7e5"),Color("173e4b"))
 return finish(parent,surface,"CurrentLandings")

static func landing_mark(surface: SurfaceTool,origin: Vector2i,landing: Vector2i,height: float,border: Color,fill: Color,ink_color: Color):
 var direction=Vector2(landing-origin)
 var center=Vector2(landing)
 var head=center+direction*.09
 var tail=center-direction*.32
 rectangle(surface,center,Vector2.ONE*.46,height,border)
 rectangle(surface,center,Vector2.ONE*.39,height+.001,fill)
 ribbon(surface,Vector3(tail.x,height,tail.y),Vector3(head.x,height,head.y),.094,.003,ink_color)
 arrow(surface,head,direction,.225,height+.004,ink_color)

static func ferry_route(parent: Node3D,origin: Vector2i,destination: Vector2i):
 var course=Vector2(destination-origin).normalized()
 var distance=origin.distance_to(destination)
 var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 var color=Color("9ce8ca");var edge=Color("315a60")
 var start=Vector3(origin.x,.066,origin.y)
 var along=Vector3(course.x,0,course.y)
 for dash in range(1,ceili(distance*3.0)-1):
  var a=start+along*(dash/3.0)
  var b=a+along*.18
  ribbon(surface,a,b,.055,0,edge)
  ribbon(surface,a,b,.028,.002,color)
 var landing=Vector2(destination)-course*.28
 arrow(surface,landing,course,.20,.067,edge)
 arrow(surface,landing,course,.15,.069,color)
 return finish(parent,surface,"FerryRoutePreview")

static func ink_tide(parent: Node3D,points: Array,elevation: Callable) -> MeshInstance3D:
 if points.is_empty():return null
 var sheet=SurfaceTool.new();sheet.begin(Mesh.PRIMITIVE_TRIANGLES)
 var outline=[Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN]
 for tile in points:
  var height=float(elevation.call(tile))+.095
  var offset=posmod(tile.x*73+tile.y*91,13)/13.0
  for index in [0,1,2,0,2,3]:
   var uv: Vector2=outline[index]
   var point=Vector2(tile)+(uv-Vector2.ONE*.5)*.995
   sheet.set_uv(uv);sheet.set_uv2(Vector2(offset,0));sheet.set_normal(Vector3.UP)
   sheet.add_vertex(Vector3(point.x,height,point.y))
 var wash=finish(parent,sheet,"InkTideWash")
 var material=ShaderMaterial.new();material.shader=InkTide
 wash.material_override=material
 return wash

static func surge_crests(parent: Node3D,points: Array,elevation: Callable,flow=Vector2i.DOWN,directional=false) -> Array:
 var crests=[]
 var wash=Color(.18,.62,.68,.65)
 var edge=Color("d4f2e8")
 for point in points:
  var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
  for i in 8:
   var a=Vector3(-.48+.12*i,0,.032*cos(i*PI/2))
   var b=Vector3(-.48+.12*(i+1),0,.032*cos((i+1)*PI/2))
   if directional:
    var shoulder=Vector3.UP*.061-Vector3.BACK*.04
    quad(surface,[a,b,b+shoulder,a+shoulder],Color(.40,.78,.79,.78))
    a+=shoulder;b+=shoulder
    for layer in 3:
     var offset=Vector3.BACK*(.12+layer*.13)-Vector3.UP*(.032+layer*.014)
     var foam=a-offset
     var wake=b-offset
     quad(surface,[foam,wake,wake-Vector3.BACK*.14,foam-Vector3.BACK*.14],Color(.33,.64,.68,.50-.13*layer))
     if (i+layer)%3!=0:ribbon(surface,foam,wake,.014,.003,Color(.74,.93,.90,.55-.13*layer))
    ribbon(surface,a,b,.036,.011,edge)
   else:
    quad(surface,[a,b,b+Vector3.BACK*.19,a+Vector3.BACK*.19],wash)
    ribbon(surface,a,b,.022,.002,edge)
  var crest=finish(parent,surface,"SurgeCrest")
  crest.position=Vector3(point.x,float(elevation.call(point))+.095,point.y)-Vector3(flow.x,0,flow.y)*.42
  crest.rotation.y=atan2(flow.x,flow.y)
  crests.append(crest)
 if directional and not crests.is_empty():
  var fading_ink=ink.duplicate()
  for crest in crests:crest.material_override=fading_ink
 return crests

static func steam_marks(parent: Node3D,points: Array,imminent: bool,elevation: Callable):
 if points.is_empty():return
 var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 var color=Color("ffefb5") if imminent else Color("f3b880")
 for point in points:
  var height=float(elevation.call(point))+.082
  for x in [-.18,0.0,.18]:
   var start=Vector3(point.x+x,height,point.y+.36)
   var bend=start+Vector3(-.04,0,-.15)
   var end=bend+Vector3(.06,0,-.14)
   for pair in [[start,bend],[bend,end]]:
    ribbon(surface,pair[0],pair[1],.028,0,Color("743b36"))
    ribbon(surface,pair[0],pair[1],.014,.002,color)
 return finish(parent,surface,"SteamVentMarks")

static func steam_plumes(parent: Node3D,points: Array,elevation: Callable) -> Array:
 var plumes=[]
 for point in points:
  var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
  for axis in [Vector3.RIGHT,Vector3.BACK]:
   for layer in 3:
    var bottom=Vector3.UP*layer*.24+axis*(layer%2*.07)
    var top=bottom+Vector3.UP*.30
    var width=.08+layer*.056
    quad(surface,[bottom-axis*width,bottom+axis*width,top+axis*(width+.05),top-axis*(width+.05)],
     Color(1,.87,.72,.52-layer*.11))
  var plume=finish(parent,surface,"SteamPlume")
  plume.position=Vector3(point.x,float(elevation.call(point))+.054,point.y)
  plumes.append(plume)
 return plumes

static func site_badges(parent: Node3D,events: Dictionary,elevation: Callable) -> MeshInstance3D:
 if events.is_empty():return null
 var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 for tile in events:
  var center=Vector2(tile)+Vector2(-.27,-.27)
  var height=float(elevation.call(tile))+.074
  var effect=events[tile]
  var badge_color=Color("3d8269") if effect=="tonic" else Color("3e6d88") if effect=="recruit" else Color("257b84") if effect in ["floodgate","ink_press"] else Color("94584e") if effect=="supply_post" else Color("945426") if effect=="anchor" else Color("a9814d")
  rectangle(surface,center,Vector2.ONE*.16,height,Color("233a3b"))
  rectangle(surface,center,Vector2.ONE*.132,height+.002,badge_color)
  var face=Color("fff2cf")
  if effect=="anchor":
   rectangle(surface,center,Vector2(.084,.061),height+.004,face)
   rectangle(surface,center,Vector2(.052,.030),height+.005,badge_color)
   rectangle(surface,center,Vector2(.013,.091),height+.006,face)
  elif effect=="warrant":
   rectangle(surface,center,Vector2(.084,.102),height+.004,face)
   rectangle(surface,center+Vector2.UP*.025,Vector2(.049,.011),height+.005,badge_color)
   rectangle(surface,center+Vector2(.020,.022),Vector2.ONE*.029,height+.006,Color("974b43"))
  elif effect=="floodgate":
   for offset in [-.026,.0,.026]:
    rectangle(surface,center+Vector2(offset,0),Vector2(.012,.089),height+.004,face)
   rectangle(surface,center,Vector2(.09,.014),height+.005,face)
  elif effect=="ink_press":
   rectangle(surface,center+Vector2.DOWN*.040,Vector2(.095,.016),height+.004,face)
   rectangle(surface,center+Vector2.UP*.014,Vector2(.076,.030),height+.004,face)
   rectangle(surface,center+Vector2.UP*.037,Vector2(.014,.035),height+.004,face)
  elif effect in ["ferry","ferry_docked"]:
   var color=Color("a1edde") if effect=="ferry_docked" else face
   rectangle(surface,center+Vector2.DOWN*.030,Vector2(.078,.024),height+.004,color)
   rectangle(surface,center+Vector2.UP*.019,Vector2(.009,.045),height+.005,color)
   rectangle(surface,center+Vector2(.031,-.021),Vector2(.027,.025),height+.005,color)
  elif effect=="chest":
   rectangle(surface,center,Vector2(.084,.060),height+.004,face)
   rectangle(surface,center+Vector2.UP*.010,Vector2(.084,.014),height+.005,badge_color)
   rectangle(surface,center,Vector2(.016,.022),height+.006,face)
  elif effect=="cache_clue":
   var mark=Vector3(center.x,height+.004,center.y)
   var diagonal=Vector3(.063,0,.063)
   ribbon(surface,mark-diagonal,mark+diagonal,.025,0,face)
   diagonal.z=-diagonal.z
   ribbon(surface,mark-diagonal,mark+diagonal,.025,0,face)
  elif effect=="supply_post":
   rectangle(surface,center+Vector2.DOWN*.015,Vector2(.085,.055),height+.004,face)
   rectangle(surface,center+Vector2.UP*.021,Vector2(.061,.017),height+.004,face)
   rectangle(surface,center,Vector2(.016,.062),height+.005,badge_color)
  elif effect=="tonic":
   rectangle(surface,center,Vector2(.083,.023),height+.004,face)
   rectangle(surface,center,Vector2(.023,.083),height+.004,face)
  elif effect=="recruit":
   rectangle(surface,center+Vector2.UP*.024,Vector2.ONE*.033,height+.004,face)
   rectangle(surface,center+Vector2.DOWN*.022,Vector2(.072,.028),height+.004,face)
  elif effect=="rendezvous":
   for offset in [-.067,0.0,.067]:
    rectangle(surface,center+Vector2(offset,0),Vector2.ONE*.018,height+.004,face)
  else:
   rectangle(surface,center+Vector2.UP*.035,Vector2(.075,.019),height+.004,face)
   rectangle(surface,center+Vector2.DOWN*.035,Vector2(.05,.019),height+.004,face)
 return finish(parent,surface,"SiteBadges")

static func crosswind_marks(parent: Node3D,points: Array[Vector2i],active: bool,elevation: Callable):
 if points.is_empty():return
 var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 var ink=Color("254b60") if active else Color("476472")
 var light=Color("d0f6f4") if active else Color("94b6bc")
 for tile in points:
  var height=float(elevation.call(tile))+.075
  var center=Vector3(tile.x,height,tile.y+.25)
  for offset in [-.16,.12]:
   var start=center+Vector3(offset-.09,0,.035)
   var bend=center+Vector3(offset+.045,0,.035)
   var end=center+Vector3(offset+.12,0,-.045)
   ribbon(surface,start,bend,.029,0,ink);ribbon(surface,bend,end,.029,0,ink)
   ribbon(surface,start,bend,.014,.004,light);ribbon(surface,bend,end,.014,.004,light)
 finish(parent,surface,"CrosswindMarks")

static func crossing_reserve_marks(parent: Node3D,points: Array,elevation: Callable,preview=false):
 if points.is_empty():return
 var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 for tile in points:
  var center=Vector2(tile)
  var height=float(elevation.call(tile))+.072
  var ink=Color("533419") if preview else Color("793c43")
  var paper=Color("fff19e") if preview else Color("ffdb9f")
  for side in [-1.0,1.0]:
   if preview:
    rectangle(surface,center+Vector2(0,.35*side),Vector2(.38,.055),height,paper)
    rectangle(surface,center+Vector2(.35*side,0),Vector2(.055,.35),height,paper)
   rectangle(surface,center+Vector2(0,.35*side),Vector2(.38,.027),height+.002,ink)
   rectangle(surface,center+Vector2(.35*side,0),Vector2(.027,.35),height+.002,ink)
   var foot=center+Vector2(.115*side,.09*side)
   rectangle(surface,foot,Vector2(.079,.13),height,ink)
   rectangle(surface,foot+Vector2(0,.035),Vector2(.048,.078),height+.004,paper)
 var mark=finish(parent,surface,"ReserveApproachPreview" if preview else "CrossingReserveApproaches")
 var paint=mark.material_override.duplicate() as StandardMaterial3D
 paint.render_priority=1
 paint.no_depth_test=true
 mark.material_override=paint

static func summon_marks(parent: Node3D,points: Array,elevation: Callable):
 if points.is_empty():return
 var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 for tile in points:
  var h=float(elevation.call(tile))+.071
  var center=Vector3(tile.x,h,tile.y)
  for index in 4:
   var angle=TAU*index/4.0
   var a=center+Vector3(cos(angle),0,sin(angle))*.39
   var b=center+Vector3(-sin(angle),0,cos(angle))*.39
   ribbon(surface,a,b,.033,0,Color("4b2c64"))
   ribbon(surface,a,b,.015,.003,Color("f3b5ff"))
  rectangle(surface,Vector2(tile),Vector2(.022,.15),h,Color("f3b5ff"))
  rectangle(surface,Vector2(tile),Vector2(.15,.022),h,Color("f3b5ff"))
 finish(parent,surface,"SummonSeals")

static func ribbon(surface: SurfaceTool,a: Vector3,b: Vector3,width: float,height: float,color: Color):
 var offset=Vector2(b.x-a.x,b.z-a.z).orthogonal().normalized()*width
 var side=Vector3(offset.x,0,offset.y);var lift=Vector3.UP*height
 quad(surface,[a-side+lift,b-side+lift,b+side+lift,a+side+lift],color)

static func arrow(surface: SurfaceTool,point: Vector2,direction: Vector2,width: float,height: float,color: Color):
 var side=direction.orthogonal()*width
 for p in [point+direction*.29,point-direction*.17+side,point-direction*.17-side]:
  surface.set_normal(Vector3.UP);surface.set_color(color);surface.add_vertex(Vector3(p.x,height,p.y))

static func bend(surface: SurfaceTool,point: Vector2,incoming: Vector2,outgoing: Vector2,width: float,height: float,color: Color):
 var start=-outgoing*width
 var end=incoming*width
 var middle=(start+end).normalized()*width
 for offset in [Vector2.ZERO,start,middle,Vector2.ZERO,middle,end]:
  var corner=point+offset
  surface.set_normal(Vector3.UP);surface.set_color(color);surface.add_vertex(Vector3(corner.x,height,corner.y))

static func route(parent: Node3D,path: Array,elevation: Callable=Callable(),accent=Color("ffe29a")) -> MeshInstance3D:
 if path.size()<2:return null
 var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 var dark=Color("69543a")
 for i in range(1,path.size()):
  var a=Vector3(path[i-1].x,float(elevation.call(path[i-1])) if elevation.is_valid() else 0.0,path[i-1].y)
  var b=Vector3(path[i].x,float(elevation.call(path[i])) if elevation.is_valid() else 0.0,path[i].y)
  var middle=MapSurface.crossing(a,b)
  for ends in [[a,middle],[middle,b]]:
   ribbon(surface,ends[0],ends[1],.08,.057,dark)
   ribbon(surface,ends[0],ends[1],.045,.060,accent)
  if i>1:
   var incoming=Vector2(path[i-1]-path[i-2])
   var outgoing=Vector2(path[i]-path[i-1])
   if incoming.dot(outgoing)==0.0:
    bend(surface,Vector2(path[i-1]),incoming,outgoing,.08,a.y+.057,dark)
    bend(surface,Vector2(path[i-1]),incoming,outgoing,.045,a.y+.060,accent)
 var last=Vector2(path[-1]);var direction=(last-Vector2(path[-2])).normalized()
 var level=float(elevation.call(path[-1])) if elevation.is_valid() else 0.0
 arrow(surface,last,direction,.22,level+.062,dark);arrow(surface,last,direction,.17,level+.065,accent)
 return finish(parent,surface,"MovementRoute")
