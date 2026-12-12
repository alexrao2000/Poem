extends RefCounted
## The deck follows the fighter standing on the map's crossing. Its banks
## meet the same floor height, so the animation can step from earth to wood.
const RiverBank=preload("res://scripts/river_bank.gd")
const Lantern=preload("res://scripts/trail_lanterns.gd")
const WATER_LEVEL=-.27
const DECK_HALF_DEPTH=1.94
const FIRST_ROW=-37
const ROWS=60
const BANK_PROFILE=[Vector2(-.15,-.44),Vector2(.07,-.24),Vector2(.28,-.094),Vector2(.58,0),Vector2(41,0)]
const MIN_HALF_WIDTH=1.40
const DECK_OVERHANG=.67

static func layout(crossing: Dictionary,feet: Vector2) -> Vector2:
 if crossing.attacker and crossing.defender:
  return Vector2((feet.x+feet.y)*.5,maxf(MIN_HALF_WIDTH,absf(feet.x-feet.y)*.5+.55))
 return Vector2(feet.x if crossing.attacker else feet.y,MIN_HALF_WIDTH)

static func section(span: Vector2,depth: float) -> Vector2:
 var bend=smoothstep(2.0,8.5,absf(depth))
 var drift=(sin(depth*.29)*1.46+sin(depth*.13)*.68)*bend
 return Vector2(span.x+drift,span.y+(.19+.17*sin(depth*.64))*bend)

static func is_dry(span: Vector2,point: Vector2,padding=.62) -> bool:
 var cross=section(span,point.y)
 return absf(point.x-cross.x)>=cross.y+padding

static func bank_x(span: Vector2,point: Vector2,padding: float) -> float:
 var cross=section(span,point.y)
 var side=-1.0 if point.x<cross.x else 1.0
 return cross.x+side*maxf(absf(point.x-cross.x),cross.y+padding)

static func stream_mesh(span: Vector2,bank: int) -> ArrayMesh:
 var vertices=PackedVector3Array()
 var uv=PackedVector2Array()
 for row in ROWS+1:
  var depth=float(FIRST_ROW+row)
  var cross=section(span,depth)
  if bank==0:
   for side in [-1,1]:
    var lateral=cross.x+side*(cross.y+.14)
    vertices.append(Vector3(lateral,WATER_LEVEL,depth));uv.append(Vector2(lateral,depth))
  else:
   for edge in BANK_PROFILE:
    var lateral=cross.x+bank*(cross.y+edge.x)
    vertices.append(Vector3(lateral,edge.y,depth));uv.append(Vector2(lateral,depth))
 return RiverBank.grid_mesh(vertices,uv,1 if bank==0 else BANK_PROFILE.size()-1,ROWS,bank<0)

static func build(scenery,parent: Node3D,center: Vector3,span: Vector2,flow: float,lamp_x: float):
 var ground=scenery.ground_material(0,true).duplicate() as ShaderMaterial
 var world=center if not parent.is_inside_tree() else parent.to_global(center)
 ground.set_shader_parameter("creek_bank",true)
 ground.set_shader_parameter("creek_bank_origin",Vector2(world.y,world.z))
 var water=scenery.water_material("forest").duplicate() as ShaderMaterial
 water.set_shader_parameter("flow_direction",Vector2.DOWN*flow)
 water.set_shader_parameter("deep_color",Color("233b42"))
 water.set_shader_parameter("crest_color",Color("93b1a7"))
 water.set_shader_parameter("crest_strength",.23)
 var channel=scenery.mesh(parent,stream_mesh(span,0),center,Vector3.ONE,water)
 channel.name="GreywoodCreek"
 channel.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 for side in [-1,1]:
  var bank=scenery.mesh(parent,stream_mesh(span,side),center,Vector3.ONE,ground)
  bank.name="GreywoodCreekBank"
  var verge=root_at(center,span,Vector2(span.x+side,-2.56),.93)
  if absf(verge.x-center.x-lamp_x)>2.0:
   Lantern.build(parent,verge,1.18,.10 if side<0 else PI-.10)
  for depth in [-10.1,-7.6,-4.9,-3.25,3.5,5.1,7.0,9.2]:
   var point=Vector2(section(span,depth).x+side,depth)
   var rock=root_at(center,span,point,.48)
   scenery.boulder(parent,rock+Vector3.DOWN*.07,.38+.11*sin(depth*2.0+side))
   for tuft in 2:
    var stem=root_at(center,span,point+Vector2(0,.25+tuft*.27),.62+tuft*.19)
    scenery.ground_cover.plant(parent,{"kind":2,"position":stem,
     "height":.31+float(tuft)*.12,"yaw":depth+side}).name="GreywoodBankReed"
 var deck_center=center+Vector3.RIGHT*span.x
 var half_width=span.y+DECK_OVERHANG
 bridge(scenery,parent,deck_center,half_width)
 var extents=Vector2(half_width,DECK_HALF_DEPTH)
 parent.set_meta("greywood_deck",Rect2(Vector2(deck_center.x,deck_center.z)-extents,extents*2.0))

static func root_at(center: Vector3,span: Vector2,point: Vector2,padding: float) -> Vector3:
 return center+Vector3(bank_x(span,point,padding),0,point.y)

static func bridge(scenery,parent: Node3D,center: Vector3,half_width: float):
 var plank=scenery.building_material(scenery.BuildingFinish.DECK_WOOD).duplicate() as ShaderMaterial
 plank.set_shader_parameter("base_color",Color("665846"))
 plank.set_shader_parameter("paint_weight",.48)
 var oak=scenery.building_material(scenery.BuildingFinish.OAK)
 var stone=scenery.detail_material(3)
 var width=half_width*2.0
 var boards=ceili(width/.37)
 var pitch=width/boards
 for index in boards:
  var x=-half_width+(float(index)+.5)*pitch
  var length=DECK_HALF_DEPTH*2.0+.032*cos(index*3.9)
  scenery.block(parent,center+Vector3(x,-.033,0),Vector3(pitch-.009,.074,length),plank).name="ArenaDeck"
 for z in [-1.22,1.22]:
  scenery.block(parent,center+Vector3(0,-.16,z),Vector3(width,.22,.23),oak).name="CreekStringer"
  for side in [-1,1]:
   scenery.block(parent,center+Vector3(side*(half_width-.58),-.35,z),Vector3(.27,.61,.28),oak).name="CreekPile"
 for side in [-1,1]:
  var end=center+Vector3(side*(half_width-.12),0,0)
  scenery.block(parent,end+Vector3.DOWN*.13,Vector3(.47,.24,3.75),stone).name="CreekAbutment"
  for z in [-1.82,1.81]:
   scenery.block(parent,end+Vector3(0,.19,z),Vector3(.21,.59,.21),oak).name="CreekEndPost"
   scenery.block(parent,end+Vector3(0,.46,z),Vector3(.23,.068,.24),Color("43433c")).name="CreekPostCap"
 for y in [.24,.47]:
  scenery.block(parent,center+Vector3(0,y,-1.82),Vector3(width-.19,.093,.10),oak).name="CreekBackRail"
 for factor in [-.34,.34]:
  scenery.block(parent,center+Vector3(half_width*factor,.202,-1.82),Vector3(.14,.53,.14),oak).name="CreekRailPost"
