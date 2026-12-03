extends RefCounted
## The source desk stays at the pickup tile as the courier crosses the board.
const MapSurface=preload("res://scripts/map_surface.gd")

static func build(scenery,parent: Node3D,game):
 var office=Node3D.new();office.name="DispatchOffice";parent.add_child(office)
 var desk=game.Courier.pickup(game.info())
 office.position=Vector3(desk.x-.28,MapSurface.height_at(game,desk),desk.y-.28)
 office.scale=Vector3.ONE*.54
 var timber=Color("70513c");var gold=Color("c7a451")
 for x in [-.35,.35]:
  scenery.block(office,Vector3(x,.19,0),Vector3(.09,.38,.38),timber)
 scenery.block(office,Vector3(0,.41,0),Vector3(.86,.08,.45),Color("aa8354"))
 scenery.block(office,Vector3(.20,.48,.04),Vector3(.24,.055,.21),Color("e9d6aa"))
 scenery.block(office,Vector3(.20,.514,.04),Vector3(.035,.014,.22),Color("954b39"))
 if game.info().get("field_setting","")=="lantern_quay":
  scenery.cylinder(office,Vector3(-.26,.70,-.12),.57,.023,timber)
  scenery.block(office,Vector3(-.086,.89,-.12),Vector3(.36,.13,.025),Color("e0bd72"))
  scenery.block(office,Vector3(-.086,.88,-.135),Vector3(.215,.032,.015),Color("28565b"))
 else:
  scenery.cylinder(office,Vector3(-.15,.68,-.06),.47,.026,gold)
  scenery.block(office,Vector3(-.15,.89,-.06),Vector3(.52,.036,.033),gold)
  for x in [-.37,.07]:
   scenery.cylinder(office,Vector3(x,.775,-.06),.21,.009,gold)
   scenery.cylinder(office,Vector3(x,.66,-.06),.05,.061,gold,.115)
 var station=game.Courier.destination(game)
 var post=Node3D.new();post.name="ReceivingStation";parent.add_child(post)
 var offset=Vector2(-.72,0) if station.x==0 else Vector2(.72,0) if station.x==game.board_size().x-1 else Vector2(.3,-.33)
 post.position=Vector3(station.x+offset.x,MapSurface.height_at(game,station),station.y+offset.y)
 post.scale=Vector3.ONE*(.62 if absf(offset.x)>.5 else .32)
 scenery.cart(post,Vector3.ZERO)
 scenery.cylinder(post,Vector3(.40,.94,-.56),1.65,.037,timber)
 scenery.block(post,Vector3(.63,1.58,-.56),Vector3(.43,.32,.035),Color("267567"))
 scenery.block(post,Vector3(.65,1.59,-.585),Vector3(.13,.12,.017),Color("e8d69d"))
