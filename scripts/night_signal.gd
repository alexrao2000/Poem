extends RefCounted
## The station's saved story token controls its shutters and light in both views.

const MapSurface=preload("res://scripts/map_surface.gd")
const HearthFire=preload("res://scripts/hearth_fire.gd")
const IRON=Color("454b53")
const BRASS=Color("897551")
const RED=Color("874637")
const SLATE=Color("4a5663")
const ROCK_PAINT=&"ridge_rock_paint"
const ROCKS=[Vector3(-13,.83,-6.3),Vector3(-10.8,.57,-7.1),Vector3(-8.2,.97,-4.2),Vector3(-1.9,.52,-7.6),Vector3(1.6,.82,-6.25),Vector3(2.8,.44,-5.9),Vector3(9.4,.69,-4.6),Vector3(11.8,1.03,-6.8)]
static var lit_glass: StandardMaterial3D
static var unlit_glass: StandardMaterial3D
static var station_glass={}
static var basalt: ShaderMaterial

static func night_paving(source: ShaderMaterial) -> ShaderMaterial:
 var paint=source.duplicate() as ShaderMaterial
 paint.set_shader_parameter("night_field",true)
 return paint

static func basalt_paint() -> ShaderMaterial:
 if basalt==null:
  basalt=ShaderMaterial.new();basalt.shader=preload("res://assets/shaders/beacon-basalt.gdshader")
 return basalt

static func make_rock_paint(source: ShaderMaterial,field: Node3D,game) -> ShaderMaterial:
 var paint=source.duplicate() as ShaderMaterial
 var bounds: Vector2i=game.board_size()
 var limited=game.Fog.active(game)
 field.set_meta(ROCK_PAINT,paint)
 paint.set_shader_parameter("ridge_stone",true)
 paint.set_shader_parameter("ridge_board_size",Vector2(bounds))
 sync_rock_sight(field,bounds,limited,game.Fog.sight(game) if limited else {})
 return paint

static func sync_rock_sight(field: Node3D,bounds: Vector2i,limited: bool,seen: Dictionary):
 if not field.has_meta(ROCK_PAINT):return
 var patch=Image.create_empty(bounds.x,bounds.y,false,Image.FORMAT_L8)
 if limited:
  for tile in seen:patch.set_pixelv(tile,Color.WHITE)
 else:patch.fill(Color.WHITE)
 var paint: ShaderMaterial=field.get_meta(ROCK_PAINT)
 paint.set_shader_parameter("ridge_sight",ImageTexture.create_from_image(patch))

static func crags(scenery,parent: Node3D,center: Vector3,shelter_site: Vector3):
 var paint=night_paving(scenery.ground_material(1))
 for site in ROCKS:
  var point=center+Vector3(site.x,.19*site.y,site.z)
  if point.distance_to(shelter_site)<2.45:continue
  var rock=scenery.boulder(parent,point,site.y)
  rock.material_override=paint

static func arena_horizon(scenery,parent: Node3D,center: Vector3):
 var paint=ShaderMaterial.new()
 paint.shader=preload("res://assets/shaders/arena-panorama.gdshader")
 paint.set_shader_parameter("skyline",preload("res://assets/art/west-beacon-valley.webp"))
 paint.set_shader_parameter("horizon",.61)
 paint.set_shader_parameter("vertical_span",.77)
 paint.set_shader_parameter("panorama_offset",.07)
 scenery.painted_horizon(parent,center,paint,48.0,56.0,-8.0).name="WestBeaconValley"

static func stations(level: Dictionary) -> Array:
 return level.get("site_scenes",[]).filter(func(site):return site.get("signal_light",false))

static func lit(game,site: Dictionary) -> bool:
 return not game.Fog.active(game) or game.Fog.signal_lit(game,site)

static func combat_station(game,level: Dictionary,midpoint: Vector2,axis: Vector2,tabletop: bool) -> Dictionary:
 var candidates=stations(level)
 if tabletop:return {"side":1,"lit":true}
 var nearest={};var distance=4.5
 for site in candidates:
  var offset=Vector2(site.position[0],site.position[1])-midpoint
  if offset.length()>=distance:continue
  distance=offset.length()
  nearest={"side":-1 if offset.dot(axis)<0 else 1,"lit":lit(game,site),"charcoal":site.id=="charcoal_lamp","ladder":site.id=="ladder_lamp"}
 return nearest

static func wickkeeper_shelters(level: Dictionary) -> Dictionary:
 for site in level.get("site_scenes",[]):
  if site.id!="runa_wickkeeper" or not site.get("escort",{}).has("refuge"):continue
  var kiln=site.escort.shelter
  var byre=site.escort.refuge.position
  return {"kiln":Vector2i(kiln[0],kiln[1]),"byre":Vector2i(byre[0],byre[1])}
 return {}

static func combat_wickkeeper_shelter(level: Dictionary,midpoint: Vector2,axis: Vector2) -> Dictionary:
 var distance=2.4
 var nearest={}
 var shelters=wickkeeper_shelters(level)
 for kind in shelters:
  var offset=Vector2(shelters[kind])-midpoint
  if offset.length()>=distance:continue
  distance=offset.length()
  var side=1.0 if offset.dot(axis)>.05 else -1.0
  nearest={"kind":kind,"x":side*clampf(4.4+absf(offset.dot(axis)),4.4,6.4)}
 return nearest

static func map(scenery,parent: Node3D,game):
 var candidates=stations(game.info())
 if candidates.is_empty():
  var board=game.board_size()
  map_post(scenery,parent,game,Vector2i(board.x-1,board.y/2),true)
 for site in candidates:
  var cell=Vector2i(site.position[0],site.position[1])
  if site.id=="ladder_lamp":
   var at=Vector3(cell.x+.33,MapSurface.height_at(game,cell),cell.y-.30)
   ladder_station(scenery,parent,at,.58,-.36,lit(game,site))
  else:
   map_post(scenery,parent,game,cell,lit(game,site),site)
   if site.id=="charcoal_lamp":
    fuel_baskets(scenery,parent,Vector3(cell.x+.22,MapSurface.height_at(game,cell),cell.y+.37),.53)
 var shelters=wickkeeper_shelters(game.info())
 for kind in shelters:
  var cell=shelters[kind]
  var point=Vector3(cell.x+.30,MapSurface.height_at(game,cell),cell.y-.35)
  wickkeeper_shelter(scenery,parent,point,.47,kind)

static func wickkeeper_shelter(scenery,parent: Node3D,point: Vector3,size: float,kind: String):
 var stone=scenery.detail_material(3)
 var oak=scenery.building_material(scenery.BuildingFinish.OAK)
 var kiln=kind=="kiln"
 var building=mount(parent,"CharcoalKiln" if kiln else "StoneByre",point,size)
 building.rotation.y=-.18
 if kiln:
  scenery.cylinder(building,Vector3(0,.13,0),.26,.70,SLATE).material_override=stone
  scenery.cylinder(building,Vector3(0,.59,0),.78,.66,SLATE,.42).material_override=stone
  scenery.cylinder(building,Vector3(0,1.11,0),.27,.29,SLATE,.17)
  scenery.block(building,Vector3(0,.28,.57),Vector3(.43,.48,.14),Color("2d2b29")).name="KilnMouth"
  scenery.block(building,Vector3(0,.10,.64),Vector3(.58,.16,.33),stone).name="KilnSill"
  fuel_baskets(scenery,building,Vector3(.64,0,-.50),.85)
 else:
  scenery.block(building,Vector3(0,.37,-.37),Vector3(1.29,.74,.19),stone)
  for side in [-1,1]:
   scenery.block(building,Vector3(side*.54,.37,0),Vector3(.22,.74,.86),stone)
   var roof=scenery.block(building,Vector3(side*.323,.94,0),Vector3(.74,.10,1.03),SLATE)
   roof.rotation.z=-side*.28
  scenery.block(building,Vector3(0,.28,-.07),Vector3(.98,.08,.74),oak).name="ByreBench"
  scenery.block(building,Vector3(0,.075,.26),Vector3(1.38,.14,.58),stone).name="ByreStep"

static func mount(parent: Node3D,label: String,point: Vector3,scale_value: float) -> Node3D:
 var node=Node3D.new();node.name=label;node.position=point;node.scale=Vector3.ONE*scale_value
 parent.add_child(node,true)
 return node

static func map_post(scenery,parent: Node3D,game,cell: Vector2i,open: bool,site: Dictionary={}):
 var point=Vector3(cell.x+.32,MapSurface.height_at(game,cell),cell.y-.31)
 var post=signal_post(scenery,parent,point,.60,open)
 post.set_meta("signal_tile",cell)
 if site.has(game.Fog.REFLECTOR):
  var head=post.get_node("SignalLantern")
  head.set_meta("dynamic",true)
  head.rotation.y=reflector_heading(game,site)
  var reflectors=parent.get_meta("reflector_heads",{})
  reflectors[site.id]=head
  parent.set_meta("reflector_heads",reflectors)

static func reflector_heading(game,site: Dictionary) -> float:
 var origin=Vector2i(site.position[0],site.position[1])
 var direction=game.Fog.signal_center(site,game.Fog.turned(game,site))-origin
 return atan2(direction.x,direction.y)

static func signal_post(scenery,parent: Node3D,point: Vector3,extent: float,open: bool) -> Node3D:
 var post=mount(parent,"ShutterLamp",point,extent)
 var oak=scenery.building_material(scenery.BuildingFinish.OAK)
 scenery.block(post,Vector3(-.12,.08,0),Vector3(.27,.16,.28),scenery.detail_material(3))
 scenery.block(post,Vector3(-.12,.63,0),Vector3(.10,1.16,.11),oak)
 scenery.block(post,Vector3(.02,1.22,0),Vector3(.37,.066,.096),oak)
 scenery.timber_span(post,Vector3(-.12,1.00,0),Vector3(.12,1.21,0),Vector2(.068,.060),oak)
 lantern(scenery,post,Vector3(.16,.96,.02),open,true)
 return post

static func glass(open: bool) -> StandardMaterial3D:
 if lit_glass==null:
  lit_glass=StandardMaterial3D.new();lit_glass.albedo_color=Color("f1c581")
  lit_glass.emission_enabled=true;lit_glass.emission=Color("ffac52");lit_glass.emission_energy_multiplier=1.6
  unlit_glass=StandardMaterial3D.new();unlit_glass.albedo_color=Color("564a41")
 return lit_glass if open else unlit_glass

static func lantern(scenery,parent: Node3D,point: Vector3,open: bool,station=false):
 var lamp=mount(parent,"SignalLantern",point,1.0)
 lamp.set_meta("signal_open",open)
 scenery.cylinder(lamp,Vector3(0,.25,0),.19,.026,IRON).name="HangingHook"
 scenery.cylinder(lamp,Vector3(0,.16,0),.045,.085,BRASS,.059)
 if station:fit_station_lens(scenery,lamp,open)
 else:scenery.block(lamp,Vector3.ZERO,Vector3(.24,.245,.208),glass(open)).name="LampGlass"
 for x in [-.13,.13]:
  for z in [-.111,.111]:scenery.block(lamp,Vector3(x,0,z),Vector3(.029,.28,.029),IRON)
 for y in [-.137,.136]:scenery.block(lamp,Vector3(0,y,0),Vector3(.31,.041,.269),BRASS)
 for side in [-1,1]:
  var hinge=mount(lamp,"SignalShutter",Vector3(side*.145,0,.144),1.0)
  hinge.rotation.y=side*(1.95 if station else .99) if open else 0.0
  scenery.block(hinge,Vector3(-side*.07,0,0),Vector3(.14,.245,.025),RED)
  for y in [-.077,.077]:scenery.block(hinge,Vector3(-side*.074,y,.017),Vector3(.145,.022,.024),IRON)
 if open:
  var glow=OmniLight3D.new();glow.name="SignalGlow";glow.position=Vector3(0,.025,.23);lamp.add_child(glow)
  glow.light_color=Color("f7aa60");glow.light_energy=1.45;glow.omni_range=2.45

static func fit_station_lens(scenery,lamp: Node3D,open: bool):
 if not station_glass.has(open):
  var paint=glass(open).duplicate() as StandardMaterial3D
  paint.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
  paint.albedo_color=Color("e9b881") if open else Color("77888a")
  paint.albedo_color.a=.24 if open else .31
  paint.roughness=.24;paint.emission_energy_multiplier=.30
  station_glass[open]=paint
 var pane=scenery.block(lamp,Vector3.ZERO,Vector3(.24,.245,.208),station_glass[open])
 pane.name="LampGlass";pane.set_meta("dynamic",true)
 pane.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 scenery.cylinder(lamp,Vector3(0,.164,0),.066,.146,IRON,.069).name="VentHood"
 scenery.cylinder(lamp,Vector3(0,-.107,0),.030,.068,BRASS,.056).name="WickCup"
 scenery.block(lamp,Vector3(0,-.080,0),Vector3(.032,.046,.022),Color("362a23")).name="Wick"
 if open:
  var flame=HearthFire.new();flame.name="WickFlame";flame.position=Vector3(0,-.063,0)
  lamp.add_child(flame)
  flame.seek_phase(lamp.position.x*5.0+lamp.position.y*3.0)
  var tongues=scenery.mesh(flame,HearthFire.shape(),Vector3.ZERO,Vector3(.39,.38,.52),HearthFire.paint())
  tongues.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

static func fuel_baskets(scenery,parent: Node3D,point: Vector3,scale_value: float):
 var group=mount(parent,"FuelBaskets",point,scale_value)
 for index in 2:
  var basket=mount(group,"Basket",Vector3(.37*index,0,-.18*index),1.0-.16*index)
  scenery.cylinder(basket,Vector3(0,.143,0),.278,.166,Color("71513d"),.203).name="WickerBody"
  for y in [.08,.152,.224,.274]:
   scenery.cylinder(basket,Vector3(0,y,0),.026,lerpf(.166,.21,y/.28),Color("947155"))
  scenery.cylinder(basket,Vector3(0,.286,0),.035,.179,Color("302d30")).name="CoalBed"
  for i in 7:
   var edge=Vector2.from_angle(i*2.399)*(.045+.023*i)
   var fuel=scenery.block(basket,Vector3(edge.x,.298+(i%3)*.017,edge.y),Vector3(.068,.048,.064),Color("26282c").lightened((i%5)*.03))
   fuel.rotation=Vector3(.26*i,i*.39,-i*.12)

static func shelter(scenery,parent: Node3D,point: Vector3,station: Dictionary):
 if station.get("ladder",false):
  var landing=ladder_station(scenery,parent,point,1.54,-station.side*.18,station.lit)
  light_arena_lane(landing)
  return
 var hut=mount(parent,"NightSignalShelter",point,1.62)
 hut.rotation.y=-station.side*.18
 var oak=scenery.building_material(scenery.BuildingFinish.OAK)
 var stone=scenery.detail_material(3)
 scenery.block(hut,Vector3(0,.085,0),Vector3(1.48,.17,1.24),stone).name="ShelterSill"
 for x in [-.63,.63]:
  for z in [-.46,.44]:
   var height=1.76-z*.26
   scenery.block(hut,Vector3(x,height*.5,z),Vector3(.12,height,.14),oak)
   scenery.timber_span(hut,Vector3(x,height-.37,z),Vector3(x-signf(x)*.34,height-.09,z),Vector2(.073,.074),oak)
 scenery.block(hut,Vector3(0,.78,-.47),Vector3(1.32,1.38,.1),oak).name="BackScreen"
 scenery.block(hut,Vector3(0,1.55,.42),Vector3(1.45,.10,.11),oak)
 scenery.block(hut,Vector3(0,.51,-.08),Vector3(1.33,.10,.44),oak).name="WatchBench"
 var roof=scenery.block(hut,Vector3(0,1.79,0),Vector3(1.64,.090,1.27),SLATE)
 roof.rotation.x=.26
 for row in 5:
  var z=(row-2)*.24
  for index in 6:
   var x=(index-2.5)*.25+(row%2-.5)*.068
   var piece=scenery.block(hut,Vector3(x,1.852-z*.26,z),Vector3(.239,.022,.231),SLATE.lightened(.023*((index+row*3)%5)))
   piece.rotation.x=.26
 lantern(scenery,hut,Vector3(.16,1.22,.43),station.lit,true)
 light_arena_lane(hut)
 if station.get("charcoal",false):fuel_baskets(scenery,hut,Vector3(.76,0,.52),1.14)

static func light_arena_lane(station: Node3D):
 var glow=station.get_node_or_null("SignalLantern/SignalGlow") as OmniLight3D
 if glow==null:return
 glow.omni_range=15.0
 glow.omni_attenuation=1.1
 glow.light_energy=3.2

static func ladder_station(scenery,parent: Node3D,at: Vector3,scale_value: float,yaw: float,open: bool) -> Node3D:
 var station=mount(parent,"LadderSignalStation",at,scale_value)
 station.rotation.y=yaw
 var oak=scenery.building_material(scenery.BuildingFinish.OAK)
 var basalt=scenery.detail_material(3)
 for course in 5:
  var width=1.35-course*.045
  scenery.block(station,Vector3(0,.18+course*.175,0),Vector3(width,.17,.91),basalt)
 scenery.block(station,Vector3(0,1.07,.015),Vector3(1.54,.16,1.06),oak).name="LanternLanding"
 for x in [-.59,.59]:
  var foot=Vector3(x,1.15,-.31)
  var top=Vector3(x,1.98,-.31)
  scenery.timber_span(station,foot,top,Vector2(.096,.105),oak)
  scenery.timber_span(station,foot+Vector3(0,0,.56),top,Vector2(.067,.078),oak)
 scenery.block(station,Vector3(0,2.00,-.01),Vector3(1.64,.10,.97),SLATE).rotation.x=.20
 for side in [-1,1]:
  var x=side*.19-.13
  scenery.timber_span(station,Vector3(x,.05,.78),Vector3(x,1.23,.48),Vector2(.062,.071),oak).name="LadderRail"
 for rung in range(6):
  var t=float(rung+1)/7.0
  scenery.block(station,Vector3(-.13,1.23*t,lerpf(.78,.48,t)),Vector3(.42,.045,.067),oak).name="LadderRung"
 lantern(scenery,station,Vector3(.41,1.63,.27),open,true)
 return station
