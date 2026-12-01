extends RefCounted

const PLACES=["lectern","scales","ferry","kitchen"]
const BRASS=Color("b89a57")
const IRON=Color("435052")
const WOOD=Color("6b4833")

static func fixtures(scenery,parent,game):
	for site in game.Readings.stations(game.info()):
		var tile=Vector2i(site.position[0],site.position[1])
		var lectern=Node3D.new();lectern.name="ReadingDesk_"+site.id;parent.add_child(lectern)
		lectern.position=Vector3(tile.x+.29,preload("res://scripts/map_surface.gd").height_for(game.terrain(tile)),tile.y-.29)
		lectern.rotation.y=.18 if tile.x<game.objective_position().x else -.32
		var oak=Color("845939");var edge=Color("4e4035")
		scenery.block(lectern,Vector3(0,.035,0),Vector3(.30,.07,.21),edge)
		scenery.block(lectern,Vector3(0,.22,0),Vector3(.10,.40,.095),oak)
		var board=Node3D.new();lectern.add_child(board);board.position.y=.42;board.rotation.x=.27
		scenery.block(board,Vector3.ZERO,Vector3(.45,.045,.30),oak)
		scenery.block(board,Vector3(-.05,.029,0),Vector3(.26,.014,.24),Color("ece0b6"))
		for line in 3:
			scenery.block(board,Vector3(-.07,.038,-.07+line*.049),Vector3(.15 if line==2 else .19,.004,.013),edge)
		scenery.block(board,Vector3(.093,.040,.072),Vector3(.039,.018,.036),Color("993e36"))

		var prop=Node3D.new();lectern.add_child(prop);prop.position=Vector3(-.19,.002,-.12)
		match site.get("reading_prop","lectern"):
			"scales":balance(scenery,prop)
			"ferry":ferry(scenery,prop)
			"kitchen":cookpot(scenery,prop)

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
