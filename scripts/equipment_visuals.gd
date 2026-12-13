extends RefCounted
## Equipment appearance is separate from rules and preserves weapon contact
## reach. Missing/mismatched item IDs use the same kind's company equipment.
const Blades=preload("res://scripts/weapon_blades.gd")
const Projectile=preload("res://scripts/combat_projectile.gd")
const Book=preload("res://scripts/spellbook.gd")
const WatchtowerStave=preload("res://scripts/watchtower_stave.gd")
const DEFAULT={"sword":"iron_sword","lance":"iron_lance","axe":"iron_axe","bow":"scout_bow","magic":"ember","staff":"field_staff"}
const STAFF_CROWN_CENTER=Vector3(0,.78,0)
const STAFF_BAND_RADII={1:[.104],2:[.078,.104],3:[.060,.081,.104]}
static var profiles=JSON.parse_string(FileAccess.get_file_as_string("res://data/equipment_looks.json"))
static var shapes={}
static var staff_bands={}
static var staff_crystal: ArrayMesh
static var forged_blade_metal: StandardMaterial3D

static func resolve(kind: String,item: String) -> String:
 return item if profiles.has(item) and profiles[item].kind==kind else DEFAULT.get(kind,"iron_sword")

static func staff_core(item: String) -> Color:
 return Color(profiles[resolve("staff",item)].core)

static func dim_spent_staff(fighter: Node3D):
 var crystal=fighter.find_child("StaffCrystal",true,false) as MeshInstance3D
 if crystal==null:return
 var glowing=crystal.get_active_material(0) as StandardMaterial3D
 if glowing==null:return
 # Treat only this staff as spent. Gear previews and other fighters share art.
 var dimmed=glowing.duplicate() as StandardMaterial3D
 crystal.material_override=dimmed
 var drain=crystal.create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
 drain.tween_property(dimmed,"emission_energy_multiplier",0.0,.32)
 drain.tween_property(dimmed,"albedo_color",glowing.albedo_color.darkened(.46),.32)

static func blade(item: String) -> Mesh:
 if shapes.has(item):return shapes[item]
 var look=profiles[item];var shape: Mesh
 if look.kind=="sword":
  var width=float(look.width)
  var sections=[Vector3(-.235,.048*width,.018),Vector3(-.29,.065*width,.022),Vector3(-.91,.035*width,.014)]
  if look.get("blunt",false):sections.append(Vector3(-1.065,.027*width,.010))
  shape=Blades.pointed(sections,-1.075)
 elif look.kind=="lance":shape=Blades.spear(-1.34,-1.43,-1.62,look.width)
 elif look.shape=="hammer":shape=Blades.hammer()
 elif look.shape=="hatchet":shape=Blades.hatchet()
 elif look.shape=="bearded":shape=Blades.bearded_axe()
 elif look.shape=="breaker":shape=Blades.breaker_axe(Color(look.steel))
 else:shape=Blades.axe(Color(look.steel))
 shapes[item]=shape;return shape

static func trail_edge(kind: String,item: String) -> PackedVector3Array:
 if kind not in ["sword","axe","lance"]:return PackedVector3Array()
 item=resolve(kind,item)
 var points=blade(item).surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
 var tip=points[0]
 for point in points:
  if point.z<tip.z or (is_equal_approx(point.z,tip.z) and point.x<tip.x):tip=point
 if kind=="axe":tip.x*=float(profiles[item].width)
 return PackedVector3Array([tip*.72,tip])

static func build(painter,arm: Node3D,kind: String,item: String) -> Node3D:
 item=resolve(kind,item)
 var look=profiles[item];var gold=Color(look.accent);var steel=Color(look.steel);var wood=Color(look.grip)
 var hand=painter.joint(arm,"Weapon",Vector3(0,-.29,-.04));hand.set_meta("equipment",item)
 var metal=painter.painted(steel,1,true)
 if kind=="magic":
  Book.build(painter,hand,gold,Color(look.cover),Color(look.ribbon))
 elif kind=="staff":
  build_staff(painter,hand,look)
 elif kind=="bow":
  hand.rotation.x=-1.5;hand.set_meta("bow_height",float(look.height))
  WatchtowerStave.build(painter,hand,look)
  for key in ["BowStringTop","BowStringBottom"]:
   var segment=painter.joint(hand,key,Vector3.ZERO)
   painter.geo.block(segment,Vector3.ZERO,Vector3(.007,1,.007),Color("d6c9a4"))
  var arrow=painter.joint(hand,"NockedArrow",Vector3(0,0,-.14));Projectile.physical_geometry(arrow,"bow")
  var grip_color=Color(look.binding) if item=="longbow" else gold
  var grip=painter.geo.cylinder(hand,Vector3.ZERO,.13,look.thickness*1.4,grip_color);grip.name="BowGrip"
  if item=="longbow":
   for position in [-.059,-.042,.042,.059]:
    painter.geo.cylinder(grip,Vector3(0,position,0),.005,look.thickness*1.45,gold)
 else:
  var grip=painter.geo.cylinder(hand,Vector3(0,0,-.08),.23,.027,wood);grip.name="WeaponGrip";grip.rotation.x=PI/2
  if kind=="lance":
   var shaft=painter.geo.cylinder(hand,Vector3(0,0,-.5),1.8,.024,wood);shaft.name="LanceShaft";shaft.rotation.x=PI/2
   var tip=painter.geo.mesh(hand,blade(item),Vector3.ZERO,Vector3.ONE,metal);tip.name="SpearBlade"
   if look.get("lugs",false):
    painter.geo.block(hand,Vector3(0,0,-1.38),Vector3(.30,.045,.045),gold)
   if look.get("prongs",false):
    painter.geo.block(hand,Vector3(0,0,-1.33),Vector3(.22,.038,.046),gold)
    for side in [-1,1]:
     var tine=painter.geo.block(hand,Vector3(.094*side,0,-1.40),Vector3(.043,.039,.166),steel)
     tine.rotation.y=-.19*side
  elif kind=="axe":
   var shaft=painter.geo.cylinder(hand,Vector3(0,0,-.35),.9,.029,wood);shaft.name="AxeShaft";shaft.rotation.x=PI/2
   var head=painter.geo.mesh(hand,blade(item),Vector3.ZERO,Vector3(float(look.width),1,1),metal)
   head.name="HammerHead" if look.shape=="hammer" else "AxeBlade"
   if look.shape in ["axe","breaker"]:
    if forged_blade_metal==null:
     forged_blade_metal=StandardMaterial3D.new()
     forged_blade_metal.vertex_color_use_as_albedo=true
     forged_blade_metal.metallic=.55;forged_blade_metal.roughness=.37
    head.material_override=forged_blade_metal
   if look.shape=="axe":
    var iron=Color("566367")
    var eye=painter.geo.cylinder(hand,Vector3(0,0,-.747),.092,.035,iron)
    eye.name="CompanyAxeEye";eye.rotation.x=PI/2
    for side in [-1.0,1.0]:
     var pin=painter.geo.cylinder(hand,Vector3(0,side*.034,-.788),.012,.019,Color("85908d"))
     pin.name="CompanyAxePinBack" if side<0 else "CompanyAxePinFront"
   if look.shape=="breaker":
    var collar=painter.geo.cylinder(hand,Vector3(0,0,-.729),.053,.036,gold)
    collar.name="BreakerCollar";collar.rotation.x=PI/2
    for side in [-1.0,1.0]:
     var pin=painter.geo.cylinder(hand,Vector3(0,side*.032,-.827),.010,.023,gold)
     pin.name="BreakerRivetBack" if side<0 else "BreakerRivetFront"
  else:
   if look.guard=="hook":
    painter.geo.block(hand,Vector3(0,0,-.216),Vector3(.23,.04,.044),gold)
    for side in [-1,1]:
     var hook=painter.geo.block(hand,Vector3(side*.096,0,-.249),Vector3(.046,.036,.098),gold)
     hook.rotation.y=side*.40
   elif look.guard=="swept":
    for side in [-1,1]:
     var guard=painter.geo.block(hand,Vector3(side*.07,0,-.21+side*.025),Vector3(.15,.035,.045),gold);guard.rotation.y=side*.35
   elif look.guard=="ring":
    var ring=TorusMesh.new();ring.inner_radius=.045;ring.outer_radius=.063;ring.rings=16;ring.ring_segments=8
    var guard=painter.geo.mesh(hand,ring,Vector3(0,0,-.21),Vector3.ONE,painter.geo.material(gold));guard.rotation.x=PI/2
    painter.geo.block(hand,Vector3(0,0,-.21),Vector3(.20,.032,.035),gold)
   else:painter.geo.block(hand,Vector3(0,0,-.21),Vector3(.24,.04,.055),gold)
   var edge=painter.geo.mesh(hand,blade(item),Vector3.ZERO,Vector3.ONE,metal);edge.name="SwordBlade"
 return hand

static func build_staff(painter,hand: Node3D,look: Dictionary):
 var shaft=painter.geo.cylinder(hand,Vector3(0,.05,0),1.35,.022,Color(look.grip))
 shaft.name="StaffShaft"
 var socket=painter.geo.cylinder(hand,Vector3(0,.697,0),.074,.027,Color(look.steel),.043)
 socket.name="StaffSocket"
 var brass=painter.geo.material(Color(look.accent)).duplicate()
 brass.set_meta("no_character_outline",true)
 var radii=STAFF_BAND_RADII[int(look.rings)]
 for index in range(radii.size()):
  var band=painter.geo.mesh(hand,staff_band(radii[index]),STAFF_CROWN_CENTER,Vector3.ONE,brass)
  band.name="StaffBand%d"%index
  band.rotation.x=PI/2
 # The cross band keeps the setting readable when a cast turns it edge-on.
 var cross_band=painter.geo.mesh(hand,staff_band(radii.back()),STAFF_CROWN_CENTER,Vector3.ONE,brass)
 cross_band.name="StaffCrossBand"
 cross_band.rotation=Vector3(PI/2,PI/2,0)
 match look.get("crown",""):
  "fork":
   for side in [-1,1]:
    var prong=painter.geo.block(hand,STAFF_CROWN_CENTER+Vector3(.116*side,.010,0),Vector3(.018,.206,.034),Color(look.accent))
    prong.rotation.z=-side*.24
  "petal":
   for side in [-1,1]:
    var leaf=painter.ellipsoid(hand,STAFF_CROWN_CENTER+Vector3(side*.106,.018,0),Vector3(.036,.092,.026),Color(look.accent))
    leaf.rotation.z=-side*.47
  "clasp":
   for side in [-1,1]:
    var jaw=painter.geo.block(hand,STAFF_CROWN_CENTER+Vector3(side*.113,.018,0),Vector3(.061,.185,.047),Color(look.steel))
    jaw.rotation.z=side*.48;jaw.name="RivetJaw"
    var peg=painter.geo.cylinder(hand,STAFF_CROWN_CENTER+Vector3(side*.122,.003,.026),.055,.027,Color(look.accent))
    peg.rotation.x=PI*.5;peg.name="CrownRivet"
   painter.geo.block(hand,STAFF_CROWN_CENTER+Vector3(0,-.085,.004),Vector3(.243,.034,.063),Color(look.steel)).name="CrownCrosspiece"
  "crescent":
   for step in range(7):
    var angle=PI+step*PI/6
    var radius=.124
    var point=Vector3(cos(angle),sin(angle),0)*radius+Vector3.UP*.038
    var link=painter.ellipsoid(hand,STAFF_CROWN_CENTER+point,Vector3(.041,.016,.025),Color(look.accent))
    link.rotation.z=angle+PI*.5
  "discord":
   for side in [-1,1]:
    var blade=painter.geo.block(hand,STAFF_CROWN_CENTER+Vector3(side*.103,.037+side*.028,0),Vector3(.035,.204,.028),Color(look.steel))
    blade.name="DiscordProng";blade.rotation.z=-side*.54
    var ring=painter.geo.cylinder(hand,STAFF_CROWN_CENTER+Vector3(side*.139,.105+side*.028,0),.028,.024,Color(look.accent))
    ring.name="DiscordSeal";ring.rotation.x=PI*.5
  "boat_hook":
   for index in 8:
    var angle=lerpf(-.64,PI*1.04,index/7.0)
    var arc=Vector3(cos(angle),sin(angle),0)*.108
    var link=painter.ellipsoid(hand,STAFF_CROWN_CENTER+Vector3(.036,.083,0)+arc,Vector3(.043,.021,.028),Color(look.steel))
    link.name="TetherHook%d"%index;link.rotation.z=angle+PI*.5
   painter.geo.block(hand,STAFF_CROWN_CENTER+Vector3(-.075,-.004,0),Vector3(.045,.160,.053),Color(look.accent)).name="TetherShank"
  "lantern", "field_lantern":
   for index in range(4):
    var angle=PI*.25+TAU*index/4
    var corner=Vector3(cos(angle),0,sin(angle))
    painter.geo.block(hand,STAFF_CROWN_CENTER+corner*.123,Vector3(.015,.213,.015),Color(look.accent))
    var top=painter.geo.block(hand,STAFF_CROWN_CENTER+corner*.067+Vector3.UP*.111,Vector3(.016,.015,.134),Color(look.steel))
    top.rotation.y=atan2(corner.x,corner.z)
   if look.crown=="field_lantern":
    var hood=painter.geo.cylinder(hand,STAFF_CROWN_CENTER+Vector3.UP*.135,.055,.106,Color(look.steel),.038)
    hood.name="LanternHood"
 var color=Color(look.core)
 var glow=painter.geo.material(color).duplicate() as StandardMaterial3D
 glow.emission_enabled=true
 glow.emission=color
 glow.emission_energy_multiplier=.32
 var crystal=painter.geo.mesh(hand,staff_crystal_mesh(),STAFF_CROWN_CENTER,Vector3.ONE,glow)
 crystal.name="StaffCrystal"

static func staff_band(radius: float) -> TorusMesh:
 if not staff_bands.has(radius):
  var band=TorusMesh.new()
  band.inner_radius=radius-.012
  band.outer_radius=radius
  band.rings=16
  band.ring_segments=6
  staff_bands[radius]=band
 return staff_bands[radius]

static func staff_crystal_mesh() -> ArrayMesh:
 if staff_crystal==null:
  var surface=SurfaceTool.new()
  surface.begin(Mesh.PRIMITIVE_TRIANGLES)
  for side in range(6):
   var angle=TAU*side/6.0
   var next=TAU*(side+1)/6.0
   var a=Vector3(cos(angle),0,sin(angle))*.039
   var b=Vector3(cos(next),0,sin(next))*.039
   Blades.triangle(surface,a,b,Vector3.UP*.045,(a+b)*.5+Vector3.UP*.02)
   Blades.triangle(surface,a,b,Vector3.DOWN*.043,(a+b)*.5+Vector3.DOWN*.02)
  staff_crystal=surface.commit()
 return staff_crystal
