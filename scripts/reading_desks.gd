extends RefCounted

const PLACES=["lectern","scales","ferry","kitchen"]
const SETTING="scribe_close"
const BRASS=Color("b89a57")
const IRON=Color("435052")
const WOOD=Color("6b4833")
const STONE=Color("999483")
const PAGE=Color("e7d8a9")
const INK=Color("635645")
const Workrooms=preload("res://scripts/charter_workrooms.gd")
const RiverBank=preload("res://scripts/river_bank.gd")
const Fortification=preload("res://scripts/fortification.gd")
const CLERK={"id":"clerk","reading_prop":"scribe"}
const REAR_WALL=-3.15
const LOCKKEEPERS_LANDING="Lockkeepers’ landing"
const GARDEN_RADIUS=.79
const GARDEN_SPRING=2.70
const CLOISTER_EAVES=5.36
static var garden_spandrel: ArrayMesh
static var drape_mesh: ArrayMesh
static var drape_material: StandardMaterial3D
static var coping_mesh: ArrayMesh
static var mooring_ring: TorusMesh

static func fixtures(scenery,parent,game):
	var authored=game.info().get("field_setting","")==SETTING
	for site in game.Readings.stations(game.info()):
		var tile=Vector2i(site.position[0],site.position[1])
		var height=preload("res://scripts/map_surface.gd").height_at(game,tile)
		var anchor=Vector3(tile.x+.29,height,tile.y-.29)
		var yaw=.18 if tile.x<game.objective_position().x else -.32
		if authored:
			furniture(scenery,parent,anchor,.8,yaw,site,game.site_scene_token(site) in game.story_seen)
		else:lectern(scenery,parent,anchor,yaw,site)
	if authored and game.info().objective=="defend":
		var room=game.objective_position()
		var height=preload("res://scripts/map_surface.gd").height_at(game,room)
		furniture(scenery,parent,Vector3(room.x-.22,height,room.y-.35),.8,.19,CLERK,false)
	if authored:
		var shelter=ferry_shelter(game.info())
		if shelter.x>=0:
			var height=preload("res://scripts/map_surface.gd").height_at(game,shelter)
			ferry_porch(scenery,parent,Vector3(shelter.x+.20,height,shelter.y-.31),.50,.19)
		var yard=compositor_site(game.info())
		if yard.x>=0:
			var height=preload("res://scripts/map_surface.gd").height_at(game,yard)
			press_shelter(scenery,parent,Vector3(yard.x+.14,height,yard.y-.42),.50,-.26)
		var landing=lockkeepers_landing(game)
		if landing.x>=0:
			var height=preload("res://scripts/map_surface.gd").height_at(game,landing)
			punt_landing(scenery,parent,Vector3(landing.x-.53,height,landing.y-.30))

static func lockkeepers_landing(game) -> Vector2i:
	for approach in game.forward_approaches(game.info(),game.story_seen):
		if approach.name!=LOCKKEEPERS_LANDING:continue
		var point=game.Winch.point(approach.positions[0])
		if point.x>0 and game.terrain(point+Vector2i.LEFT)=="~":return point
	return Vector2i(-1,-1)

static func punt_landing(scenery,parent: Node3D,point: Vector3):
	var dock=Node3D.new();dock.name="LockkeepersLanding";parent.add_child(dock)
	dock.position=point
	var oak=scenery.building_material(scenery.BuildingFinish.OAK)
	var footing=scenery.detail_material(3)
	scenery.block(dock,Vector3(.19,-.10,0),Vector3(.34,.24,.58),footing)
	for index in range(4):
		var x=.21-index*.14
		scenery.block(dock,Vector3(x,-.009-index*.013,0),Vector3(.132,.065,.57),oak)
	var rope=scenery.material(Color("a59670"))
	for z in [-.24,.24]:
		scenery.block(dock,Vector3(-.27,-.041,z),Vector3(.085,.42,.085),oak)
		scenery.block(dock,Vector3(-.27,.094,z),Vector3(.095,.021,.095),rope)
	# Two dry coats keep the landing recognizable from above without blocking a square.
	for coat in [[-.13,Color("617083")],[.14,Color("896751")]]:
		var bundle=scenery.block(dock,Vector3(.20,.063,coat[0]),Vector3(.145,.085,.19),coat[1])
		bundle.rotation.y=.14

static func water_outlets(scenery,parent: Node3D,game,water_level: float):
	var edge=game.board_size().y-1
	for channel in RiverBank.edge_channels(game,edge):
		var origin=Vector3(channel.x+(channel.y-1)*.5,water_level,edge)
		RiverBank.canal_outlet(scenery,parent,origin,1.0,channel.y*.5,"abbey",23).name="FerryCanalOutlet"

static func canal_coping(scenery,parent: Node3D,point: Vector3,span: float,yaw: float,mooring=false):
	var edge=Node3D.new();edge.name="FerryCoping";parent.add_child(edge)
	edge.position=point;edge.rotation.y=yaw
	var wet_stone=Fortification.wall_paint(Color("6d766c"))
	scenery.block(edge,Vector3(0,-.127,0),Vector3(span,.224,.234),wet_stone).name="Waterline"
	var dry_stone=Fortification.wall_paint(Color("a29d89"))
	scenery.mesh(edge,canal_cap(),Vector3.ZERO,Vector3(span*.975,1,1),dry_stone).name="CopingStone"
	if mooring:
		if mooring_ring==null:
			mooring_ring=TorusMesh.new();mooring_ring.inner_radius=.058;mooring_ring.outer_radius=.093
			mooring_ring.rings=12;mooring_ring.ring_segments=8
		var iron=scenery.material(Color("463f37"))
		scenery.block(edge,Vector3(0,.063,.124),Vector3(.064,.087,.017),iron).name="MooringPlate"
		var ring=scenery.mesh(edge,mooring_ring,Vector3(0,.018,.173),Vector3.ONE,iron)
		ring.name="MooringRing";ring.rotation.x=1.22

static func canal_cap() -> ArrayMesh:
	if coping_mesh!=null:return coping_mesh
	# Each cross-section starts at the lower land edge and winds around the stone.
	var section=[Vector2(-.15,-.015),Vector2(-.15,.068),Vector2(-.105,.113),
		Vector2(.105,.113),Vector2(.15,.068),Vector2(.15,-.015)]
	var left=section.map(func(point):return Vector3(-.5,point.y,point.x))
	var right=section.map(func(point):return Vector3(.5,point.y,point.x))
	var tool=SurfaceTool.new();tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for index in section.size():
		var next=(index+1)%section.size()
		var step: Vector2=section[next]-section[index]
		var normal=Vector3(0,step.x,-step.y).normalized()
		Fortification.quad(tool,[left[index],right[index],right[next],left[next]],normal,Color.WHITE)
	for index in range(1,section.size()-1):
		Fortification.triangle(tool,left[0],left[index],left[index+1],Vector3.LEFT,Color.WHITE)
		Fortification.triangle(tool,right[0],right[index],right[index+1],Vector3.RIGHT,Color.WHITE)
	coping_mesh=tool.commit()
	return coping_mesh

static func ferry_shelter(level: Dictionary) -> Vector2i:
	for site in level.get("site_scenes",[]):
		if site.id=="late_ferry_clerk" and site.has("escort"):
			return Vector2i(site.escort.shelter[0],site.escort.shelter[1])
	return Vector2i(-1,-1)

static func compositor_site(level: Dictionary) -> Vector2i:
	for site in level.get("site_scenes",[]):
		if site.id=="spare_type" and site.has("supply_post"):
			return Vector2i(site.position[0],site.position[1])
	return Vector2i(-1,-1)

static func press_shelter(scenery,parent: Node3D,at: Vector3,size: float,yaw: float):
	var shop=Node3D.new();shop.name="CompositorYard";parent.add_child(shop)
	shop.position=at;shop.scale=Vector3.ONE*size;shop.rotation.y=yaw
	var oak=scenery.building_material(scenery.BuildingFinish.OAK)
	var stone=scenery.detail_material(3)
	scenery.block(shop,Vector3(0,.06,0),Vector3(2.95,.12,1.70),stone).name="PressLanding"
	for side in [-1,1]:
		var x=side*1.29
		scenery.block(shop,Vector3(x,1.13,-.65),Vector3(.17,2.14,.18),oak)
		scenery.block(shop,Vector3(x,1.03,.65),Vector3(.16,1.94,.17),oak)
		scenery.timber_span(shop,Vector3(x,1.28,.65),Vector3(x-side*.55,1.93,.65),Vector2(.12,.12),oak)
	scenery.block(shop,Vector3(0,.71,-.74),Vector3(2.65,1.18,.18),stone)
	for row in range(6):
		var z=(row-2.5)*.29
		var course=scenery.block(shop,Vector3(0,2.14-z*.21,z),Vector3(3.12,.108,.30),Color("616873").lightened((row%3)*.027))
		course.rotation.x=.21
	Workrooms.press(scenery,shop,Vector3(-.39,.12,-.13),.95)
	var table=scenery.block(shop,Vector3(.76,.61,.19),Vector3(.77,.10,.53),oak)
	table.name="TypeTray"
	for x in [.46,1.05]:
		scenery.block(shop,Vector3(x,.365,.19),Vector3(.074,.42,.39),oak)
	for row in range(3):
		for column in range(5):
			var type_position=Vector3(.49+column*.12,.692,.02+row*.14)
			scenery.block(shop,type_position,Vector3(.077,.058,.095),IRON.lightened(((row+column)%3)*.10))

static func ferry_porch(scenery,parent: Node3D,point: Vector3,size: float,yaw: float):
	var porch=Node3D.new();porch.name="FerryAnnex";parent.add_child(porch,true)
	porch.position=point;porch.scale=Vector3.ONE*size;porch.rotation.y=yaw
	var stone=preload("res://scripts/fortification.gd").wall_paint(Color("a8a292"))
	var oak=scenery.building_material(scenery.BuildingFinish.OAK)
	var slate=Color("52606a")
	scenery.block(porch,Vector3(0,.08,0),Vector3(2.2,.16,1.52),stone)
	scenery.block(porch,Vector3(0,.97,-.58),Vector3(2.06,1.92,.17),stone)
	for side in [-1,1]:
		var x=side*.95
		scenery.block(porch,Vector3(x,.97,0),Vector3(.19,1.90,1.29),stone)
		scenery.block(porch,Vector3(x,1.02,.65),Vector3(.105,1.89,.103),oak)
		scenery.timber_span(porch,Vector3(x,1.50,.67),Vector3(x-side*.45,1.95,.67),Vector2(.079,.106),oak)
	var pitch=.21
	for row in 6:
		var z=(row-2.5)*.24
		for col in 8:
			var x=(col-3.5)*.28+(row%2-.5)*.06
			var tile=scenery.block(porch,Vector3(x,2.06-z*pitch,z),Vector3(.277,.065,.29),slate.lightened(((row*3+col*2)%5)*.024))
			tile.rotation.x=pitch
	scenery.block(porch,Vector3(0,.63,-.30),Vector3(1.62,.095,.42),oak).name="TallyBench"
	var slate_board=scenery.block(porch,Vector3(.23,.698,-.27),Vector3(.52,.043,.27),WOOD)
	slate_board.rotation.y=.075
	for mark in 8:
		var x=.02+mark*.056
		scenery.block(porch,Vector3(x,.726,-.27),Vector3(.013,.008,.17),PAGE.darkened(.18))
	scenery.barrel(porch,Vector3(-.64,.16,.27),.57)

static func ferry_arena(scenery,parent: Node3D,center: Vector3,wooden_floor: bool):
	var water=scenery.water_material("river")
	if not wooden_floor:
		scenery.ground(parent,center+Vector3(0,0,13),Vector2(70,33),3,scenery.ground_material(3,true)).name="FerryPaving"
	scenery.mesh(parent,scenery.plane_shape(Vector2(74,6.5)),center+Vector3(0,-.034,-7.10),Vector3.ONE,water).name="FerryWater"
	for depth in [-3.78,-10.38]:
		var yaw=PI if depth>-7.10 else 0.0
		for index in 48:
			var position=center+Vector3(-35.25+1.5*index,0,depth)
			canal_coping(scenery,parent,position,1.5,yaw,index in [18,21,26,29])
	for section in 6:
		scenery.bridge(parent,center+Vector3(-7.1,-.02,-4.22-section*1.16),true).scale=Vector3(1.17,1.2,1.92)
	ferry_porch(scenery,parent,center+Vector3(5.4,0,-3.02),1.67,-.12)
	scenery.house(parent,center+Vector3(-6.8,0,-13.8),2.1,0,true)
	scenery.house(parent,center+Vector3(7.8,0,-15.1),1.86,2,true)
	scenery.abbey_grove(parent,center+Vector3(0,-.02,-18.3),1.75,2.0)

static func ferry_horizon(scenery,parent: Node3D,center: Vector3):
	var paint=ShaderMaterial.new()
	paint.shader=preload("res://assets/shaders/arena-panorama.gdshader")
	paint.set_shader_parameter("skyline",load("res://assets/art/scribes-far-bank.webp"))
	paint.set_shader_parameter("horizon",.64)
	paint.set_shader_parameter("vertical_span",.79)
	scenery.painted_horizon(parent,center,paint,47.0,53.0,-4.0).name="ScribesFarBank"

static func refresh(parent: Node3D,game,site: Dictionary):
	var station=parent.get_node_or_null("ReadingDesk_"+site.id)
	if station==null:return
	var signed_copy=station.get_node_or_null("FiledCopy")
	if signed_copy!=null:signed_copy.visible=game.site_scene_token(site) in game.story_seen

static func nearby(game,center: Vector2,axis: Vector2) -> Dictionary:
	var distance=4.0
	var context={}
	for site in game.Readings.stations(game.info()):
		var offset=Vector2(site.position[0],site.position[1])-center
		if offset.length()>=distance:continue
		distance=offset.length()
		var along=offset.dot(axis)
		context={"site":site,"filed":game.site_scene_token(site) in game.story_seen,"side":1.0 if along>=0.0 else -1.0}
	if context.is_empty() and game.info().objective=="defend" and Vector2(game.objective_position()).distance_to(center)<2.5:
		context={"site":CLERK,"filed":false,"side":-1.0}
	return context

static func arena(scenery,parent: Node3D,center: Vector3,station: Dictionary):
	if station.is_empty():return
	var side: float=station.side
	furniture(scenery,parent,center+Vector3(side*5.45,0,-4.2),2.55,-side*.13,station.site,station.filed)

static func cloister(scenery,parent: Node3D,anchor: Vector3):
	var room=Node3D.new();room.name="ScribeCloister";parent.add_child(room);room.position=anchor
	var walls=preload("res://scripts/fortification.gd")
	var stone=walls.wall_paint(Color("b5ad98"))
	var carved=walls.wall_paint(Color("c1b6a1"))
	var oak=scenery.building_material(scenery.BuildingFinish.OAK)
	var slate=Color("54606b")
	var inset=Color("514c46")
	scenery.block(room,Vector3(0,5.42,-1.28),Vector3(25.9,.24,4.4),oak).name="CloisterTieBeam"
	for side in [-1,1]:
		var slope=Node3D.new();room.add_child(slope)
		slope.position=Vector3(0,5.96,-1.3);slope.rotation.x=side*.32
		for row in 7:
			var tint=slate.lightened((row%3)*.04)
			scenery.block(slope,Vector3(0,-.025-row*.028,side*(.15+row*.308)),Vector3(26.05,.115,.41),tint).name="SlateCourse"
	scenery.block(room,Vector3(0,6.01,-1.28),Vector3(26.2,.15,.29),slate.lightened(.05)).name="CloisterRidge"
	for bay in 4:
		var x=float(bay)*3.96-9.9
		for end in [-1,1]:
			scenery.block(room,Vector3(x+end*1.38,CLOISTER_EAVES*.5,REAR_WALL),Vector3(1.2,CLOISTER_EAVES,.45),stone)
		if bay in [1,2]:
			garden_opening(scenery,room,x,stone,carved,bay==2)
			continue
		scenery.block(room,Vector3(x,.92,REAR_WALL),Vector3(1.6,1.84,.45),stone)
		scenery.block(room,Vector3(x,4.54,REAR_WALL),Vector3(1.6,1.64,.45),stone)
		scenery.block(room,Vector3(x,2.76,-3.39),Vector3(1.62,1.96,.12),inset)
		scenery.block(room,Vector3(x,1.85,-2.87),Vector3(1.83,.22,.62),carved)
		scenery.block(room,Vector3(x,3.76,-2.91),Vector3(1.77,.19,.53),carved)
		for bar in [-.54,0.0,.54]:
			scenery.block(room,Vector3(x+bar,2.80,-3.22),Vector3(.052,1.78,.054),oak)
	for offset in [Vector3(-11.5,0,-.82),Vector3(11,0,-1.15)]:
		for pot in 2:scenery.barrel(room,offset+Vector3(pot*.71,0,-pot*.48),.9-pot*.16)
	var garden_trees=[Vector3(-7.35,-.02,-6.8),Vector3(-2.9,-.02,-8.7),Vector3(4.8,-.02,-6.35),Vector3(9,-.02,-8.51)]
	for tree in garden_trees.size():
		scenery.tree(room,garden_trees[tree],127+tree*7,"abbey")

static func garden_opening(scenery,room: Node3D,x: float,stone: Material,trim: Material,passage: bool):
	var opening=Node3D.new()
	opening.name="GardenPassage" if passage else "GardenWindow"
	room.add_child(opening);opening.position=Vector3(x,0,REAR_WALL)
	var sill=.20 if passage else 1.21
	scenery.block(opening,Vector3(0,sill*.5,0),Vector3(1.59,sill,.45),stone).name="GardenSillBase"
	scenery.block(opening,Vector3(0,sill,.10),Vector3(1.75,.15,.65),trim).name="GardenSill"
	var arch=scenery.arch_span(opening,Vector3(0,GARDEN_SPRING,.046),GARDEN_RADIUS,.17,.52)
	arch.material_override=trim
	for side in [-1,1]:
		var height=GARDEN_SPRING-sill
		scenery.block(opening,Vector3(side*.856,sill+height*.5,.26),Vector3(.15,height,.14),trim).name="GardenJamb"
	scenery.mesh(opening,garden_arch_wall(),Vector3.ZERO,Vector3.ONE,stone).name="GardenSpandrel"
	if not passage:
		var oak=scenery.building_material(scenery.BuildingFinish.OAK)
		scenery.timber_span(opening,Vector3(-.97,3.86,.51),Vector3(.17,3.86,.51),Vector2(.063,.063),oak)
		if drape_material==null:
			drape_material=StandardMaterial3D.new()
			drape_material.vertex_color_use_as_albedo=true;drape_material.vertex_color_is_srgb=true
			drape_material.cull_mode=BaseMaterial3D.CULL_DISABLED
		scenery.mesh(opening,garden_drape(),Vector3(-.83,3.84,.51),Vector3.ONE,drape_material).name="BlueGardenDrape"

static func garden_arch_wall() -> ArrayMesh:
	if garden_spandrel!=null:return garden_spandrel
	var wall=SurfaceTool.new();wall.begin(Mesh.PRIMITIVE_TRIANGLES)
	for segment in 24:
		var a=PI*float(segment)/24;var b=PI*float(segment+1)/24
		var radius=GARDEN_RADIUS
		var left=Vector3(cos(a)*radius,GARDEN_SPRING+sin(a)*radius,.223)
		var right=Vector3(cos(b)*radius,GARDEN_SPRING+sin(b)*radius,.223)
		var top_left=Vector3(left.x,CLOISTER_EAVES,left.z)
		var top_right=Vector3(right.x,CLOISTER_EAVES,right.z)
		for vertex in [left,right,top_right,left,top_right,top_left]:
			wall.set_normal(Vector3.BACK);wall.set_uv(Vector2(vertex.x*.52,vertex.y*.52));wall.add_vertex(vertex)
	garden_spandrel=wall.commit()
	return garden_spandrel

static func garden_drape() -> ArrayMesh:
	if drape_mesh!=null:return drape_mesh
	var fabric=SurfaceTool.new();fabric.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in 18:
		for column in 16:
			for corner in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.ZERO,Vector2.ONE,Vector2.DOWN]:
				var u=(column+corner.x)/16.0;var v=(row+corner.y)/18.0
				var fold=sin(u*TAU*3.2+v*.95)
				var gather=exp(-pow((v-.64)*3.7,2))
				var width=.96-.56*gather
				var point=Vector3(u*width-.07*v,-v*(2.62-.18*u),.075*fold*(.55+v*.45)+.135*gather)
				var color=Color("405976").lightened(.06+.085*fold)
				if column==15 or row==17:color=Color("a88b5d").lightened(.10*maxf(0,fold))
				fabric.set_color(color);fabric.set_uv(Vector2(u,v));fabric.add_vertex(point)
	fabric.index();fabric.generate_normals()
	drape_mesh=fabric.commit()
	return drape_mesh

static func lectern(scenery,parent,anchor: Vector3,yaw: float,site: Dictionary):
	var stand=Node3D.new();stand.name="ReadingDesk_"+site.id;parent.add_child(stand)
	stand.position=anchor;stand.rotation.y=yaw
	var oak=Color("845939");var edge=Color("4e4035")
	scenery.block(stand,Vector3(0,.035,0),Vector3(.30,.07,.21),edge)
	scenery.block(stand,Vector3(0,.22,0),Vector3(.10,.40,.095),oak)
	var board=Node3D.new();stand.add_child(board);board.position.y=.42;board.rotation.x=.27
	scenery.block(board,Vector3.ZERO,Vector3(.45,.045,.30),oak)
	scenery.block(board,Vector3(-.05,.029,0),Vector3(.26,.014,.24),Color("ece0b6"))
	for line in 3:
		scenery.block(board,Vector3(-.07,.038,-.07+line*.049),Vector3(.15 if line==2 else .19,.004,.013),edge)
	scenery.block(board,Vector3(.093,.040,.072),Vector3(.039,.018,.036),Color("993e36"))
	var prop=Node3D.new();stand.add_child(prop);prop.position=Vector3(-.19,.002,-.12)
	match site.get("reading_prop","lectern"):
		"scales":balance(scenery,prop)
		"ferry":ferry(scenery,prop)
		"kitchen":cookpot(scenery,prop)

static func furniture(scenery,parent,anchor: Vector3,scale: float,yaw: float,site: Dictionary,filed: bool):
	var station=Node3D.new();station.name="ScribeCourtTable" if site.get("reading_prop")=="scribe" else "ReadingDesk_"+site.id;parent.add_child(station)
	station.position=anchor;station.rotation.y=yaw;station.scale=Vector3.ONE*scale
	var oak=scenery.building_material(scenery.BuildingFinish.OAK)
	var linen=Color("5c7590")
	var kind=site.get("reading_prop","lectern")
	if kind=="ferry":linen=Color("638b87")
	elif kind=="kitchen":linen=Color("a56a4e")
	for x in [-.26,.26]:
		for z in [-.13,.13]:scenery.block(station,Vector3(x,.19,z),Vector3(.065,.38,.063),oak)
		scenery.block(station,Vector3(x,.10,0),Vector3(.045,.04,.29),oak)
	scenery.block(station,Vector3(0,.10,.08),Vector3(.56,.045,.06),oak)
	for row in 3:scenery.block(station,Vector3(0,.392,(row-1)*.127),Vector3(.66,.044,.124),oak)
	scenery.block(station,Vector3(.085,.42,0),Vector3(.223,.011,.395),linen)
	scenery.block(station,Vector3(.085,.348,.206),Vector3(.219,.155,.017),linen)
	scenery.block(station,Vector3(.085,.274,.216),Vector3(.219,.014,.013),linen.darkened(.17))
	var document=scenery.block(station,Vector3(.07,.430,.035),Vector3(.19,.014,.225),PAGE)
	document.rotation.y=.12
	for row in 5:
		scenery.block(station,Vector3(.074,.438,-.026+row*.027),Vector3(.103-row*.007,.003,.005),INK).rotation.y=.12
	var sealed=Node3D.new();sealed.name="FiledCopy";station.add_child(sealed)
	sealed.set_meta("dynamic",true)
	sealed.position=Vector3(.10,.449,.06);sealed.rotation.y=-.27;sealed.visible=filed
	scenery.cylinder(sealed,Vector3.ZERO,.19,.028,PAGE).rotation.z=PI*.5
	scenery.cylinder(sealed,Vector3.ZERO,.027,.030,Color("963730")).rotation.z=PI*.5
	var prop=Node3D.new();station.add_child(prop)
	match kind:
		"scales":
			prop.position=Vector3(-.19,.414,-.023);prop.scale=Vector3.ONE*.69
			balance(scenery,prop)
			for weight in 2:
				scenery.cylinder(station,Vector3(-.22+weight*.066,.435+weight*.016,.095),.042+weight*.032,.029,IRON,.023)
		"ferry":
			prop.position=Vector3(-.39,.06,-.16)
			for step in 3:
				scenery.block(prop,Vector3(-.11,.014+step*.018,-.12-step*.06),Vector3(.39,.068+step*.037,.11),STONE.lightened(step*.055))
			ferry(scenery,prop)
		"kitchen":
			prop.position=Vector3(-.45,0,-.14)
			for index in 7:
				var angle=index*TAU/7.0
				var stone=scenery.block(prop,Vector3(cos(angle)*.133,.033,sin(angle)*.133),Vector3(.10,.063,.074),STONE.darkened(index*.028))
				stone.rotation.y=-angle
			cookpot(scenery,prop)
		"scribe":
			for copy in 5:
				var page=scenery.block(station,Vector3(-.19,.421+copy*.007,-.05),Vector3(.174,.006,.237),PAGE.darkened(copy*.017))
				page.rotation.y=sin(copy*1.82)*.14
			scenery.cylinder(station,Vector3(-.21,.445,.084),.056,.022,IRON,.017).name="Inkwell"

static func balance(scenery,prop):
	prop.name="PortersScales"
	scenery.cylinder(prop,Vector3(0,.045,0),.09,.095,IRON)
	scenery.cylinder(prop,Vector3(0,.30,0),.50,.027,BRASS)
	scenery.block(prop,Vector3(0,.56,0),Vector3(.41,.023,.023),BRASS)
	for side in [-1,1]:
		var end=Vector3(side*.18,.55,0)
		for z in [-.062,.062]:
			scenery.timber_span(prop,end,Vector3(end.x,.38,z),Vector2(.009,.009),scenery.material(IRON))
		scenery.cylinder(prop,Vector3(end.x,.365,0),.034,.035,BRASS,.088)

static func ferry(scenery,prop):
	prop.name="FerryCallBell"
	scenery.block(prop,Vector3(0,.34,0),Vector3(.055,.68,.057),WOOD)
	scenery.block(prop,Vector3(-.065,.65,0),Vector3(.20,.044,.055),WOOD)
	scenery.cylinder(prop,Vector3(-.14,.55,0),.12,.088,BRASS,.04)
	scenery.cylinder(prop,Vector3(-.14,.49,0),.025,.092,BRASS)
	scenery.cylinder(prop,Vector3(-.14,.40,0),.17,.009,IRON)
	scenery.block(prop,Vector3(-.14,.315,0),Vector3(.035,.024,.021),WOOD)

static func cookpot(scenery,prop):
	prop.name="KitchenHearth"
	scenery.cylinder(prop,Vector3(0,.045,0),.09,.156,Color("6e574b"))
	scenery.cylinder(prop,Vector3(0,.159,0),.17,.091,IRON,.135)
	scenery.cylinder(prop,Vector3(0,.248,0),.026,.14,IRON)
	scenery.cylinder(prop,Vector3(0,.264,0),.009,.118,Color("bd8a44"))
	for side in [-1,1]:
		scenery.block(prop,Vector3(side*.134,.213,0),Vector3(.055,.028,.043),IRON)
	scenery.timber_span(prop,Vector3(.04,.26,.01),Vector3(.155,.45,-.04),Vector2(.019,.019),scenery.material(WOOD))
