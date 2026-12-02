extends RefCounted
## Carved order pieces sit beside the companies on the campaign atlas.

const OAK=Color("624635")
const BRASS=Color("d2aa63")
const CANVAS=Color("e4d4a5")
const SEAL=Color("a64b40")

static func build(parent: Node3D,game,scenery):
 var sites: Array=game.info().get("site_scenes",[]).filter(func(site):return site.has("shared_order"))
 if sites.is_empty():return
 var group=Node3D.new();group.name="WarTableOrders";parent.add_child(group)
 for site in sites:
  var piece=Node3D.new();piece.name=site.id;group.add_child(piece)
  piece.position=Vector3(site.position[0]+.30,.017,site.position[1]+.28)
  piece.set_meta("site",site)
  var order=Node3D.new();order.name="Order";piece.add_child(order)
  scenery.block(order,Vector3(0,.021,0),Vector3(.264,.042,.234),OAK)
  scenery.block(order,Vector3(0,.048,0),Vector3(.212,.014,.186),BRASS)
  scenery.block(order,Vector3(0,.059,0),Vector3(.165,.014,.128),CANVAS).rotation.y=-.13
  scenery.cylinder(order,Vector3(.039,.073,.024),.011,.034,SEAL)
  var cart=Node3D.new();cart.name="Cart";piece.add_child(cart);cart.rotation.y=.31
  build_cart(cart,scenery)
 refresh(parent,game)

static func build_cart(cart: Node3D,scenery):
 scenery.block(cart,Vector3(0,.013,0),Vector3(.327,.026,.33),OAK)
 scenery.block(cart,Vector3(0,.034,0),Vector3(.291,.017,.29),BRASS)
 scenery.block(cart,Vector3(0,.126,.014),Vector3(.197,.040,.209),OAK)
 for side in [-1,1]:
  var wheel=scenery.cylinder(cart,Vector3(side*.113,.082,.047),.031,.056,OAK)
  wheel.rotation.z=PI*.5
  var hub=scenery.cylinder(cart,Vector3(side*.132,.082,.047),.013,.018,BRASS)
  hub.rotation.z=PI*.5
  scenery.block(cart,Vector3(side*.069,.078,-.105),Vector3(.018,.018,.12),OAK).rotation.x=.16
  var canopy=scenery.block(cart,Vector3(side*.045,.184,.014),Vector3(.112,.038,.189),Color("90b1a0"))
  canopy.rotation.z=-side*.42
  scenery.block(cart,Vector3(side*.088,.150,.014),Vector3(.024,.064,.189),CANVAS.darkened(.17))
  for end in [-1,1]:
   var binding=scenery.block(cart,Vector3(side*.044,.204,.014+end*.065),Vector3(.10,.008,.013),BRASS)
   binding.rotation.z=-side*.42
 scenery.block(cart,Vector3(0,.212,.014),Vector3(.12,.009,.055),Color("447a75"))

static func refresh(parent: Node3D,game):
 var group=parent.get_node_or_null("WarTableOrders")
 if group==null:return
 for piece in group.get_children():
  var state: String=game.ReserveOrders.state(game,piece.get_meta("site"))
  piece.get_node("Order").visible=state=="available"
  piece.get_node("Cart").visible=state=="delivered"
  piece.visible=state=="available" or state=="delivered"

static func land_cart(parent: Node3D,site: Dictionary):
 var cart=parent.get_node_or_null("WarTableOrders/%s/Cart"%site.id) as Node3D
 if cart==null:return
 var rest=cart.position
 cart.position=rest+Vector3.UP*.34
 var drop=cart.create_tween()
 drop.tween_property(cart,"position",rest,.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
 await drop.finished

static func tile_caption(game,point: Vector2i) -> String:
 for site in game.info().get("site_scenes",[]):
  if not site.has("shared_order") or point!=Vector2i(site.position[0],site.position[1]):continue
  var order: String=site.shared_order.strip_edges().trim_prefix("the ")
  order=order.left(1).to_upper()+order.substr(1)
  match game.ReserveOrders.state(game,site):
   "delivered":return order+" delivered"
   "assigned_elsewhere":
    var destination: int=game.ReserveOrders.committed_site(game,site).get("revisit_chapter",-1)
    return order+(" sent to "+game.content.chapters[destination].place if destination>=0 else " used elsewhere")
   "expired":return "Interception closed"
   "available":return order+" available"
 return ""
