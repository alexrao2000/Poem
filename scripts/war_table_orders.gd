extends RefCounted
## Carved order pieces sit beside the companies on the campaign atlas.

const OAK=Color("624635")
const BRASS=Color("d2aa63")
const CANVAS=Color("e4d4a5")
const SEAL=Color("a64b40")
const WAGON_CLOTH=Color("65948a")
const Architecture=preload("res://scripts/architecture.gd")
const Market=preload("res://scripts/cinderford_market.gd")
const Grain=preload("res://scripts/bent_mile_road.gd")
static var wagon_hood: ArrayMesh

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
  if site.has(game.ReserveOrders.BLOCK_DECK):
   var deck=game.Winch.point(site[game.ReserveOrders.BLOCK_DECK])
   var blocked=Node3D.new();blocked.name="Blockade";piece.add_child(blocked)
   blocked.position=Vector3(deck.x,.034,deck.y)-piece.position
   blocked.rotation.y=PI*.5 if deck.x==int(site.position[0]) else 0.0
   scenery.block(blocked,Vector3(0,.016,0),Vector3(.79,.035,.78),OAK)
   scenery.block(blocked,Vector3(0,.044,0),Vector3(.68,.019,.67),SEAL.darkened(.30))
   for position in [-.17,.18]:
    var wagon=Node3D.new();blocked.add_child(wagon);wagon.position.x=position
    wagon.rotation.y=.18 if position<0 else -.24
    wagon.scale=Vector3.ONE*1.5
    build_cart(wagon,scenery)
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
  var canopy=scenery.block(cart,Vector3(side*.045,.184,.014),Vector3(.112,.038,.189),WAGON_CLOTH.lightened(.21))
  canopy.rotation.z=-side*.42
  scenery.block(cart,Vector3(side*.088,.150,.014),Vector3(.024,.064,.189),CANVAS.darkened(.17))
  for end in [-1,1]:
   var binding=scenery.block(cart,Vector3(side*.044,.204,.014+end*.065),Vector3(.10,.008,.013),BRASS)
   binding.rotation.z=-side*.42
 scenery.block(cart,Vector3(0,.212,.014),Vector3(.12,.009,.055),Color("447a75"))

static func nearby_delivery(game,target: Vector2i,midpoint: Vector2) -> Dictionary:
 var nearest={}
 var distance=1.08
 for site in game.info().get("site_scenes",[]):
  var index: int=site.get("revisit_chapter",-1)
  if index<0 or not site.has("shared_order") or game.site_scene_token(site) not in game.story_seen:continue
  var chapter: Dictionary=game.content.chapters[index]
  if chapter.get("field_setting","") not in ["grain_yard","mill_gate"]:continue
  var tile=Vector2i(site.position[0],site.position[1])
  var gap=0.0 if tile==target else midpoint.distance_to(Vector2(tile))
  if gap>=distance:continue
  nearest=chapter;distance=gap
 return nearest

static func granary_wagon(scenery,parent: Node3D,position: Vector3):
 var cart: Node3D=scenery.cart(parent,position)
 cart.name="CharterGrainWagon";cart.rotation.y=-.47;cart.scale=Vector3.ONE*1.39
 weather_cart(scenery,cart)
 for row in [-1,0,1]:
  for side in [-1,1]:Grain.sack(scenery,cart,Vector3(side*.21,.49,row*.34),1.08,side*.14)
 scenery.mesh(cart,wagon_cover(),Vector3.ZERO,Vector3.ONE,Market.paint()).name="WagonWarrantCloth"
 var oak=scenery.building_material(scenery.BuildingFinish.OAK)
 scenery.block(cart,Vector3(0,.808,.475),Vector3(.83,.049,.178),oak).name="DriverBench"
 var receipt=scenery.block(cart,Vector3(.09,.845,.48),Vector3(.19,.018,.135),CANVAS)
 receipt.name="SignedGrainReceipt";receipt.rotation.y=.21
 scenery.cylinder(cart,Vector3(.13,.860,.51),.014,.035,SEAL)

static func wagon_cover() -> ArrayMesh:
 if wagon_hood!=null:return wagon_hood
 var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 var lengths=[-.67,-.625,-.27,.11,.31,.355]
 for row in range(lengths.size()-1):
  for strip in 16:
   var a=PI*strip/16.0;var b=PI*(strip+1)/16.0
   var points=[]
   for corner in [Vector2(a,lengths[row]),Vector2(b,lengths[row]),Vector2(b,lengths[row+1]),Vector2(a,lengths[row+1])]:
    var rise=.40+cos((corner.y+.12)*8.5)*.022
    points.append(Vector3(.51*cos(corner.x),.785+rise*sin(corner.x),corner.y))
   var tint=CANVAS if strip in [2,3,12,13] else WAGON_CLOTH
   if row in [0,4]:tint=tint.darkened(.18)
   var middle=(a+b)*.5
   Architecture.quad(surface,points,Vector3(cos(middle)*.78,sin(middle),0).normalized(),tint)
 wagon_hood=surface.commit()
 return wagon_hood

static func blockaded_bridge(scenery,parent: Node3D,center: Vector3,wooden: bool):
 var bridge=Node3D.new();bridge.name="MillWagonBlockade";parent.add_child(bridge)
 bridge.position=center+Vector3(2.95,0,-1.28 if wooden else -2.32)
 for index in 2:
  var cart: Node3D=scenery.cart(bridge,Vector3(index*1.86,0,-index*.35))
  cart.rotation.y=1.25+index*.37;cart.scale=Vector3.ONE*1.1
  weather_cart(scenery,cart)
  if index==0:load_cloth(scenery,cart)

static func weather_cart(scenery,cart: Node3D):
 var oak=scenery.building_material(scenery.BuildingFinish.OAK)
 for item in cart.get_children():
  if item is MeshInstance3D and item.mesh is BoxMesh:item.material_override=oak

static func load_cloth(scenery,cart: Node3D):
 var cloth=scenery.block(cart,Vector3(.30,.844,0),Vector3(.38,.025,.55),WAGON_CLOTH)
 cloth.name="WagonWarrantCloth";cloth.rotation.z=-.09
 var drape=scenery.block(cart,Vector3(.455,.638,0),Vector3(.017,.40,.55),WAGON_CLOTH)
 drape.rotation.z=.13
 var hem=scenery.block(cart,Vector3(.482,.476,0),Vector3(.019,.035,.555),BRASS)
 hem.name="WagonClothHem";hem.rotation.z=.13

static func refresh(parent: Node3D,game):
 var group=parent.get_node_or_null("WarTableOrders")
 if group==null:return
 for piece in group.get_children():
  var site: Dictionary=piece.get_meta("site")
  var state: String=game.ReserveOrders.state(game,site)
  var blockade=piece.get_node_or_null("Blockade")
  var is_blockaded=blockade!=null and game.ReserveOrders.blockade_token(game.chapter,site) in game.story_seen
  piece.get_node("Order").visible=state=="available"
  piece.get_node("Cart").visible=state=="delivered" and not is_blockaded
  if blockade!=null:blockade.visible=is_blockaded
  piece.visible=state=="available" or state=="delivered"

static func land_cart(parent: Node3D,site: Dictionary):
 var cart=parent.get_node_or_null("WarTableOrders/%s/Blockade"%site.id) as Node3D
 if cart==null or not cart.visible:cart=parent.get_node_or_null("WarTableOrders/%s/Cart"%site.id) as Node3D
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
   "delivered":
    if site.has(game.ReserveOrders.BLOCK_DECK) and game.ReserveOrders.blockade_token(game.chapter,site) in game.story_seen:
     var deck=site[game.ReserveOrders.BLOCK_DECK]
     return "Crossing (%d, %d) blockaded"%deck
    return order+" delivered"
   "assigned_elsewhere":
    var destination: int=game.ReserveOrders.committed_site(game,site).get("revisit_chapter",-1)
    return order+(" sent to "+game.content.chapters[destination].place if destination>=0 else " used elsewhere")
   "expired":return "Interception closed"
   "available":return order+" available"
 return ""
