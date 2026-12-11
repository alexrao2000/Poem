extends RefCounted
## The route illustration and tactical grid share the same normalized frame.
const MAP=preload("res://assets/art/campaign-valley-v1.png")
const GRID_INK=preload("res://assets/shaders/valley-grid.gdshader")
const ROOM_FLOOR=preload("res://assets/shaders/war-table-floor.gdshader")
const RouteSeals=preload("res://scripts/route_seals.gd")
const Orders=preload("res://scripts/war_table_orders.gd")
const CharterSteps=preload("res://scripts/charter_steps.gd")
const SURVEY_FONT=preload("res://assets/fonts/CormorantGaramond.ttf")
const SURVEY_COLUMNS="ABCDEFGHIJKLMNOPQRSTUVWXYZ"
const CHART_HOLD_SECONDS=.65
const REVEAL_SECONDS=1.75
const WIDTH=24
const HEIGHT=16
const DEFAULT_SIZE=Vector2i(WIDTH,HEIGHT)
const STANDARD_COLORS={"local":Color("41987e"),"player":Color("456d87"),"enemy":Color("a95143"),"unheld":Color("c4a16a")}
const WATER=[
 [[.2,8.2],[2,8.8],[4,9.5],[6,9.1],[8,9.4],[10,9.8],[12,10.3],[15,10.7],[17,11.4],
  [17.5,12.6],[16,13.3],[14,13],[12,11.8],[9.5,10.7],[7,10.4],[5,11],[3,12.1],[2.3,11.1],[3,10],[1,9.3]],
 [[10.1,8.5],[13.7,6.5],[17,5.7],[19.1,4.4],[20,4.2],[19.6,5.4],[17.6,6.7],[14.7,7.5],[12.5,9.2],[11,9.8]],
 [[15.7,12.2],[17.2,11.5],[20.6,11.7],[22.7,12.1],[23.3,13.2],[22.1,14.4],[18.4,15.1],[15.3,14.1]]]
const HILLS=[
 [[0,1],[3,1],[7,3],[7,5],[5,5],[4,3],[1,3],[0,4]],
 [[17,6],[22,4],[24,4],[24,12],[22,11],[20,10],[18,8]],
 [[10,4],[12,2],[14,2],[15,4],[13,6],[11,6]]]
const FORESTS=[
 [[0,4],[3,3],[8,3],[8,7],[6,9],[3,9],[0,7]],
 [[5,10],[9,10],[12,12],[12,14],[4,13]],
 [[13,4],[16,1],[19,1],[18,3],[15,5]]]
const ROADS=[
 [[4,10],[6,9],[8,8],[10,7],[13,7],[15,6],[17,5],[20,4],[21,2]],
 [[4,10],[4,8],[5,6],[7,5],[10,5],[13,5],[15,6]],
 [[11,12],[12,10],[15,9],[17,8],[18,6],[20,4]]]
const CAPITAL=[21,2]
const ROUTE_TERRAIN={"Reed Crossing":"=","Hallow Abbey":"+","Kingsroad":"=","Windscar Pass":"h"}
const LANDMARK_TERRAINS=["=","+","h","o","f"]
const LOCATION_MODELS={"village":"cottages","forest":"grove","harbor":"harbor","aqueduct":"aqueduct",
 "observatory":"dome","furnace":"foundry","castle":"o"}
const ROUTE_ARENAS={"Cinderford":"village","Greywood":"forest","Glass Harbor":"harbor","Old Aqueduct":"aqueduct",
 "Starfall":"observatory","Reddeep":"furnace","Crown Approach":"castle"}
const TERRAIN_ARENAS={"f":"forest","h":"mountain","=":"river","+":"abbey","o":"castle"}

static func route_dialogue(route: Array) -> Array:
 var scenes={
  "Reed Crossing":{"id":"reed_crossing","lines":[
   {"speaker":"narrator","text":"The ferrymen wind the last length of chain onto the bank. From here, the next company can see your standard."}]},
  "Hallow Abbey":{"id":"hallow_abbey","refill_tonics":true,"lines":[
   {"speaker":"oren","text":"Raise the abbey lamp. The next garrison will know the river road is open.","when_absent":[
    {"speaker":"narrator","text":"The keeper raises the signal lamp. Every road out of the abbey answers."}]}]},
  "Windscar Pass":{"id":"windscar_pass","lines":[
   {"speaker":"lyra","text":"Those roofs below us belong to everyone we’ve met on the road. Leave a company on the ridge until the last banner is through."}]}}
 var events=[]
 for chapter in route:
  var place=chapter.level
  if not scenes.has(place.place):continue
  var tile=route_tile(place.route_position)
  var event=scenes[place.place]
  event.position=[tile.x,tile.y]
  event.route_key=chapter.key
  events.append(event)
 return events

static func chapter(route: Array) -> Dictionary:
 var cells=[]
 for y in HEIGHT:
  var row=[]
  for x in WIDTH:
   var center=Vector2(x+.5,y+.5)
   var symbol="."
   if covers(center,FORESTS):symbol="f"
   if covers(center,HILLS):symbol="h"
   if covers(center,WATER):symbol="~"
   row.append(symbol)
  cells.append(row)
 for road in ROADS:
  for index in range(road.size()-1):
   draw_road(cells,Vector2i(road[index][0],road[index][1]),Vector2i(road[index+1][0],road[index+1][1]))
 for location in route:
  if ROUTE_TERRAIN.has(location.place):
   var point=route_tile(location.route_position)
   cells[point.y][point.x]=ROUTE_TERRAIN[location.place]
 var allies=[[3,9],[4,9],[3,10],[4,10],[3,11],[4,11]]
 var enemies=[
  {"job":"Knight","position":CAPITAL,"ai":"guard","name":"The Ivory Marshal"},
  {"job":"Vanguard","position":[19,4],"ai":"sentry","name":"Capital garrison"},
  {"job":"Ranger","position":[16,6],"ai":"sentry","name":"Pass scouts"},
  {"job":"Rider","position":[11,7],"ai":"pursue","name":"Highland riders"},
  {"job":"Corsair","position":[8,9],"ai":"pursue","name":"River company"},
  {"job":"Arcanist","position":[15,5],"ai":"guard","name":"Northern signal corps"}]
 var reserves=[{"job":"Warden","position":[20,2],"ai":"sentry","name":"Capital surgeons"}]
 for site in allies+enemies.map(func(enemy):return enemy.position)+reserves.map(func(enemy):return enemy.position):
  if cells[site[1]][site[0]]=="~":cells[site[1]][site[0]]="="
 cells[CAPITAL[1]][CAPITAL[0]]="o"
 cells[5][7]="+";cells[7][14]="+"
 var rows=[]
 for row in cells:rows.append("".join(row))
 return {"title":"The Roads Between","place":"Valley war table","intro":"The council map shows the armies closing on the capital. Take the crossings and seize its standard.",
  "outro":"The capital opens its gates. The valley’s companies can move toward the Sun Engine together.",
  "tactical_brief":"Follow the painted roads, use the crossings, and keep the company together through the hills.",
  "presentation":"valley_table","map":rows,"environment":"castle","score_theme":"valley",
  "route_position":[.895,.15625],"objective":"seize","objective_position":CAPITAL.duplicate(),
  "turn_limit":12,"deployment_positions":allies,"enemies":enemies,"hard_enemies":reserves}

static func covers(point: Vector2,areas: Array) -> bool:
 for area in areas:
  var polygon=PackedVector2Array()
  for vertex in area:polygon.append(Vector2(vertex[0],vertex[1]))
  if Geometry2D.is_point_in_polygon(point,polygon):return true
 return false

static func draw_road(cells: Array,from: Vector2i,to: Vector2i):
 var point=from
 while point!=to:
  cells[point.y][point.x]="=" if cells[point.y][point.x] in ["~","="] else "p"
  var remaining=to-point
  if absi(remaining.x)>=absi(remaining.y):point.x+=signi(remaining.x)
  else:point.y+=signi(remaining.y)
 cells[to.y][to.x]="=" if cells[to.y][to.x] in ["~","="] else "p"

static func build(parent: Node3D,game,scenery):
 var size=Vector2(game.board_size())
 var center=Vector3(size.x*.5-.5,0,size.y*.5-.5)
 build_table(parent,size,center,scenery)
 var parchment=StandardMaterial3D.new()
 parchment.albedo_texture=game.content.get("route_atlas",MAP)
 parchment.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 scenery.mesh(parent,scenery.plane_shape(size),center,Vector3.ONE,parchment).name="ValleyChart"
 var grid=ImmediateMesh.new()
 var ink=ShaderMaterial.new();ink.shader=GRID_INK
 ink.set_shader_parameter("origin",Vector2(reveal_origin(game.info())))
 ink.set_shader_parameter("combat_strength",0.0)
 grid.surface_begin(Mesh.PRIMITIVE_LINES)
 for x in range(int(size.x)+1):
  grid.surface_add_vertex(Vector3(x-.5,.013,-.5))
  grid.surface_add_vertex(Vector3(x-.5,.013,size.y-.5))
 for y in range(int(size.y)+1):
  grid.surface_add_vertex(Vector3(-.5,.013,y-.5))
  grid.surface_add_vertex(Vector3(size.x-.5,.013,y-.5))
 grid.surface_end()
 var overlay=MeshInstance3D.new();overlay.name="ValleyGrid";overlay.mesh=grid;overlay.material_override=ink;parent.add_child(overlay)
 build_landmarks(parent,game,scenery)
 var relief=parent.get_node("ValleyLandmarks")
 for bridge in game.info().get("promised_bridges",[]):
  var tile=Vector2i(bridge.position[0],bridge.position[1])
  if game.terrain(tile)=="=":build_crossing(relief,game,scenery,tile)
 var bell=CharterSteps.bell_site(game.info())
 if not bell.is_empty():
  var raised=game.site_scene_token(bell) in game.story_seen
  var model=CharterSteps.terrace_bell(scenery,relief,Vector3(bell.position[0]+.24,.014,bell.position[1]+.26),.22,raised)
  model.set_meta("site",bell)
 for site in game.info().get("site_scenes",[]):
  if site.id=="abbey_horn":build_abbey_signal(relief,site,scenery)
 refresh_chapter_signals(parent,game)
 Orders.build(parent,game,scenery)
 var standards=game.marked_objective_tiles(game.info())
 for index in standards.size():
  var point=standards[index]
  var marker=Node3D.new();marker.name=standard_node_name(index);parent.add_child(marker)
  marker.position=Vector3(point.x+.30,0,point.y-.27)
  scenery.cylinder(marker,Vector3(0,.017,0),.034,.143,Color("b38b51"))
  scenery.cylinder(marker,Vector3(0,.040,0),.012,.112,STANDARD_COLORS.unheld).name="ClaimInlay"
  scenery.cylinder(marker,Vector3(0,.21,0),.41,.015,Color("e2bc78"))
  var flag=preload("res://scripts/wind_cloth.gd").new()
  marker.add_child(flag);flag.position=Vector3(0,.39,0)
  flag.configure(Vector2(.26,.19),STANDARD_COLORS.unheld,true,1.4)
 update_standard_claims(parent,standards,game.occupied_tiles(),scenery,game.local_companies())

static func build_crossing(parent: Node3D,game,scenery,tile: Vector2i):
 var bridge=Node3D.new();bridge.name="SurveyCrossing_%d_%d"%[tile.x,tile.y]
 parent.add_child(bridge);bridge.position=Vector3(tile.x,.017,tile.y)
 var vertical=int(game.terrain(tile+Vector2i.UP) not in ["~","#"])+int(game.terrain(tile+Vector2i.DOWN) not in ["~","#"])
 var horizontal=int(game.terrain(tile+Vector2i.LEFT) not in ["~","#"])+int(game.terrain(tile+Vector2i.RIGHT) not in ["~","#"])
 if horizontal>vertical:bridge.rotation.y=PI*.5
 for side in [-1,1]:
  scenery.block(bridge,Vector3(side*.22,.023,0),Vector3(.09,.046,.84),Color("776d5a"))
 for index in 6:
  var plank=scenery.block(bridge,Vector3(0,.063,(index-2.5)*.137),Vector3(.57,.063,.123),Color("bf9b62").darkened((index%3)*.053))
  plank.rotation.y=(index%3-1)*.045

static func build_abbey_signal(parent: Node3D,site: Dictionary,scenery):
 var signal_post=Node3D.new()
 signal_post.name="AbbeySignal"
 parent.add_child(signal_post)
 signal_post.position=Vector3(site.position[0]+.28,.013,site.position[1]+.26)
 signal_post.set_meta("site",site)
 scenery.block(signal_post,Vector3(0,.033,0),Vector3(.26,.066,.20),Color("695747"))
 for x in [-.084,.084]:
  scenery.block(signal_post,Vector3(x,.17,0),Vector3(.036,.27,.042),Color("a8784a"))
 var horn=scenery.cylinder(signal_post,Vector3(0,.19,0),.19,.032,Color("c3a66b"),.060)
 horn.rotation.z=-PI*.5
 for open in [false,true]:
  var pennant=Node3D.new()
  pennant.name="OpenSignal" if open else "WardSignal"
  signal_post.add_child(pennant)
  var paint=Color("6d9383") if open else Color("b0524c")
  scenery.block(pennant,Vector3(0,.275,.01),Vector3(.223,.079,.033),paint)

static func refresh_chapter_signals(parent: Node3D,game):
 for name in ["TerraceBell","AbbeySignal"]:
  var signal_post=parent.get_node_or_null("ValleyLandmarks/"+name) as Node3D
  if signal_post==null:continue
  var cleared=game.site_scene_token(signal_post.get_meta("site")) in game.story_seen
  signal_post.get_node("WardSignal").visible=not cleared
  signal_post.get_node("OpenSignal").visible=cleared

static func build_table(parent: Node3D,size: Vector2,center: Vector3,scenery):
 var oak: ShaderMaterial=scenery.building_material(scenery.BuildingFinish.OAK)
 var wood: ShaderMaterial=oak.duplicate()
 wood.set_shader_parameter("base_color",Color("483238"))
 wood.set_shader_parameter("paint_weight",.36)
 build_room(parent,size,center,scenery,wood)
 scenery.block(parent,center+Vector3.DOWN*.43,Vector3(size.x+.96,.76,size.y+.96),wood).name="ValleyTable"
 var rim: ShaderMaterial=oak.duplicate()
 rim.set_shader_parameter("base_color",Color("ad8555"))
 rim.set_shader_parameter("paint_weight",.22)
 scenery.block(parent,center+Vector3.DOWN*.10,Vector3(size.x+.38,.16,size.y+.38),rim).name="ValleyTableRim"
 var fittings=Node3D.new();fittings.name="ValleyFittings";parent.add_child(fittings)
 fittings.position=center
 var edge=size*.5+Vector2.ONE*.31
 var trim=Color("ab8458")
 for side in [-1,1]:
  scenery.block(fittings,Vector3(0,-.044,edge.y*side),Vector3(edge.x*2,.012,.031),trim).name="BrassRail"
  scenery.block(fittings,Vector3(edge.x*side,-.044,0),Vector3(.031,.012,edge.y*2),trim).name="BrassRail"
  for end in [-1,1]:
   var anchor=Vector3(edge.x*side,-.04,edge.y*end)
   var cap=scenery.cylinder(fittings,anchor,.035,.088,Color("9b7447"))
   cap.name="BrassFastener"
   scenery.cylinder(fittings,anchor+Vector3.UP*.022,.014,.056,Color("c59e63")).name="FastenerHead"
   scenery.block(fittings,anchor+Vector3.UP*.030,Vector3(.064,.004,.010),Color("644a3a")).name="FastenerSlot"
 build_survey_rule(parent,size,center,scenery)

static func build_room(parent: Node3D,size: Vector2,center: Vector3,scenery,wood: ShaderMaterial):
 var paint=ShaderMaterial.new();paint.shader=ROOM_FLOOR
 paint.set_shader_parameter("table_center",Vector2(center.x,center.z))
 paint.set_shader_parameter("timber_atlas",wood.get_shader_parameter("atlas_texture"))
 scenery.block(parent,center+Vector3.DOWN*2.39,Vector3(84,.28,84),paint).name="ValleyRoomFloor"
 var legs=Node3D.new();legs.name="ValleyTableSupports";parent.add_child(legs);legs.position=center
 for x in [-size.x*.5+.6,0.0,size.x*.5-.6]:
  for z in [-size.y*.5+.7,size.y*.5-.7]:
   var base=Vector3(x,-1.52,z)
   scenery.block(legs,base,Vector3(.54,1.47,.57),wood)
   scenery.block(legs,base+Vector3.DOWN*.62,Vector3(.72,.23,.73),wood)
 for z in [-size.y*.5+.7,size.y*.5-.7]:
  scenery.block(legs,Vector3(0,-1.62,z),Vector3(size.x-1.1,.23,.22),wood)
 var desk=Node3D.new();desk.name="ValleySurveyDesk";parent.add_child(desk)
 desk.position=center+Vector3(-size.x*.5-2.1,0,size.y*.5-2.0)
 scenery.block(desk,Vector3(0,-.63,0),Vector3(2.45,.21,1.47),wood)
 for x in [-1.0,1.0]:
  for z in [-.52,.52]:
   scenery.block(desk,Vector3(x,-1.47,z),Vector3(.17,1.59,.17),wood)
 var page=Color("bca274");var paper=Color("dcc299");var brass=Color("b08c54")
 for index in 3:
  var folio=scenery.block(desk,Vector3(-.44+index*.045,-.507+index*.018,.10-index*.034),Vector3(.86,.02,.54),page.lerp(paper,index*.37))
  folio.rotation.y=.15+index*.055
 var roll=scenery.cylinder(desk,Vector3(-.46,-.453,-.34),.87,.072,paper)
 roll.rotation.z=PI*.5
 scenery.cylinder(desk,Vector3(.58,-.46,.28),.14,.129,brass).name="SurveyInkPot"
 scenery.cylinder(desk,Vector3(.58,-.386,.28),.008,.087,Color("292228"))
 var ruler=scenery.block(desk,Vector3(.28,-.505,-.36),Vector3(1.15,.026,.106),brass)
 ruler.rotation.y=.29

static func build_survey_rule(parent: Node3D,size: Vector2,center: Vector3,scenery):
 var rule=Node3D.new();rule.name="ValleySurveyRule";parent.add_child(rule)
 var wood=Color("624536")
 var brass=Color("ccab73")
 var bottom=size.y-.5
 scenery.block(rule,Vector3(center.x,-.026,bottom+.166),Vector3(size.x,.016,.246),wood).name="ColumnRule"
 scenery.block(rule,Vector3(-.666,-.026,center.z),Vector3(.246,.016,size.y),wood).name="RowRule"
 var ticks=ImmediateMesh.new()
 ticks.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
 for along_columns in [true,false]:
  var count=int(size.x) if along_columns else int(size.y)
  for index in count:
   var numbered=index%4==0 or index==count-1
   var width=.044 if numbered else .024
   var length=.072 if numbered else .051
   var rect=Rect2(index-width*.5,bottom+.05,width,length) if along_columns else Rect2(-.05-.5-length,index-width*.5,length,width)
   var corners=[rect.position,Vector2(rect.end.x,rect.position.y),rect.end,Vector2(rect.position.x,rect.end.y)]
   for corner in [0,1,2,0,2,3]:
    var point=corners[corner]
    ticks.surface_add_vertex(Vector3(point.x,-.014,point.y))
   if not numbered:continue
   var label=Label3D.new()
   label.name="Column_%d"%index if along_columns else "Row_%d"%index
   label.text=survey_column(index) if along_columns else str(index+1)
   label.font=SURVEY_FONT;label.font_size=96;label.pixel_size=.002
   label.outline_size=0;label.modulate=brass;label.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   label.position=Vector3(index,-.012,bottom+.211) if along_columns else Vector3(-.696,-.012,index)
   label.rotation.x=-PI*.5
   rule.add_child(label)
 ticks.surface_end()
 var tick_paint: StandardMaterial3D=scenery.material(brass)
 scenery.mesh(rule,ticks,Vector3.ZERO,Vector3.ONE,tick_paint).name="SurveyTicks"

static func standard_node_name(index: int) -> String:
 return "ValleyStandard" if index==0 else "ValleyStandard%d"%(index+1)

static func standard_claim(occupant) -> String:
 return occupant.team if occupant!=null and occupant.hp>0 else "unheld"

static func update_standard_claims(world: Node3D,standards: Array[Vector2i],occupants: Dictionary,scenery,local_posts: Dictionary={}):
 for index in standards.size():
  var marker=world.get_node(standard_node_name(index))
  var claim=standard_claim(occupants.get(standards[index]))
  if claim=="unheld" and local_posts.has(standards[index]):claim="local"
  var watch=marker.get_node_or_null("LocalWatch")
  if local_posts.has(standards[index]) and watch==null:
   watch=build_local_watch(marker,scenery)
  if watch!=null:watch.visible=local_posts.has(standards[index]) and claim!="enemy"
  var tint=STANDARD_COLORS[claim]
  var flag=marker.get_node("WindStandard")
  flag.material.set_shader_parameter("tint",tint)
  flag.rotation.y=PI if claim=="enemy" else 0.0
  flag.scale.x=.46 if claim=="unheld" else 1.0
  marker.get_node("ClaimInlay").material_override=scenery.material(tint)

static func build_local_watch(marker: Node3D,scenery) -> Node3D:
 var camp=Node3D.new();camp.name="LocalWatch";marker.add_child(camp)
 camp.position=Vector3(-.53,0,.28)
 var wood=Color("875e40");var canvas=Color("537e68")
 for x in [-.115,.115]:
  for z in [-.075,.075]:
   scenery.block(camp,Vector3(x,.095,z),Vector3(.018,.19,.018),wood)
 for side in [-1,1]:
  var roof=scenery.block(camp,Vector3(0,.208,side*.052),Vector3(.30,.013,.118),canvas.lightened(.06 if side==1 else 0.0))
  roof.rotation.x=side*.35
 scenery.block(camp,Vector3(0,.068,0),Vector3(.21,.018,.08),wood)
 scenery.block(camp,Vector3(0,.079,0),Vector3(.081,.009,.055),Color("e4cc94"))
 for x in [-.106,0,.106]:
  scenery.cylinder(camp,Vector3(x,.034,.145),.066,.023,Color("885a41"),.027)
  scenery.cylinder(camp,Vector3(x,.078,.145),.022,.021,Color("deb083"))
 return camp

static func build_landmarks(parent: Node3D,game,scenery):
 var group=Node3D.new();group.name="ValleyLandmarks";parent.add_child(group)
 var dimensions: Vector2i=game.board_size()
 var sites=reached_places(game.content.chapters,game.chapter,dimensions)
 var models={}
 var survey_tiles={}
 for chapter in game.content.chapters.slice(0,game.chapter):
  if chapter.place.is_empty() or chapter.get("presentation","")=="valley_table":continue
  var point=route_tile(chapter.route_position,dimensions)
  models[point]=LOCATION_MODELS.get(chapter.environment,"")
  if chapter.get("landmarks",[]).any(func(item):return item.kind=="survey_stake"):
   survey_tiles[point]=true
 var objective=game.objective_position() if game.info().objective=="seize" else Vector2i(-1,-1)
 if objective.x>=0 and not sites.has(objective):sites[objective]=[]
 var brass=Color("e1c58a")
 var clay=Color("996c56")
 for tile in sites:
  var terrain="o" if tile==objective else game.terrain(tile)
  if terrain in ["#","~"]:continue
  var model=models.get(tile,"") if tile!=objective and terrain not in ["o","+"] else ""
  if model.is_empty() and terrain not in LANDMARK_TERRAINS and not survey_tiles.has(tile):continue
  if model.is_empty():model=terrain
  var marker=Node3D.new()
  marker.name="Landmark_%d_%d"%[tile.x,tile.y]
  marker.set_meta("tile",tile);marker.set_meta("terrain",terrain);marker.set_meta("model",model)
  marker.position=Vector3(tile.x-.375,.003,tile.y+.375);group.add_child(marker)
  scenery.block(marker,Vector3(0,.013,0),Vector3(.181,.025,.169),Color("694938")).name="Footing"
  if survey_tiles.has(tile):
   var offset=Vector3(0,.023,0) if model in [".","p"] else Vector3(.148,0,.05)
   scenery.survey_stake(marker,offset,.30)
  match model:
   "=":
    for x in [-.057,.057]:
     scenery.block(marker,Vector3(x,.055,0),Vector3(.028,.067,.098),clay)
    scenery.block(marker,Vector3(0,.09,0),Vector3(.16,.025,.089),brass)
    for z in [-.036,.036]:
     scenery.block(marker,Vector3(0,.116,z),Vector3(.15,.033,.012),clay)
   "+":
    scenery.block(marker,Vector3(-.022,.074,0),Vector3(.091,.096,.087),clay)
    scenery.block(marker,Vector3(-.022,.137,0),Vector3(.078,.055,.10),brass).rotation.z=PI*.25
    scenery.block(marker,Vector3(.051,.098,0),Vector3(.047,.145,.046),clay)
    scenery.cylinder(marker,Vector3(.051,.194,0),.059,.033,brass,.003)
   "h","f":
    var ink=Color("a8886a") if terrain=="h" else Color("7d8966")
    scenery.cylinder(marker,Vector3(-.041,.069,.017),.087,.038,ink,.004)
    scenery.cylinder(marker,Vector3(.030,.098,-.015),.145,.051,ink,.004)
   "o":
    scenery.block(marker,Vector3(0,.072,0),Vector3(.144,.093,.127),clay)
    scenery.block(marker,Vector3(0,.135,0),Vector3(.084,.097,.078),brass)
    for x in [-.062,.062]:
     for z in [-.053,.053]:
      scenery.block(marker,Vector3(x,.102,z),Vector3(.037,.154,.037),clay)
      scenery.block(marker,Vector3(x,.19,z),Vector3(.045,.022,.045),brass)
   "cottages":
    scenery.block(marker,Vector3(-.023,.067,0),Vector3(.104,.086,.115),clay)
    scenery.block(marker,Vector3(-.023,.126,0),Vector3(.078,.078,.122),brass).rotation.z=PI*.25
    scenery.block(marker,Vector3(.054,.089,-.023),Vector3(.036,.132,.041),clay)
   "grove":
    for x in [-.039,.037]:
     var height=.108 if x<0 else .149
     scenery.cylinder(marker,Vector3(x,.046,-x*.48),.05,.011,clay)
     scenery.cylinder(marker,Vector3(x,.067+height*.5,-x*.48),height,.044,Color("84906d"),.002)
   "harbor":
    for x in [-.065,.042]:
     scenery.block(marker,Vector3(x,.065,0),Vector3(.024,.083,.073),clay)
    scenery.block(marker,Vector3(0,.100,0),Vector3(.160,.026,.092),brass)
    scenery.cylinder(marker,Vector3(.033,.146,-.018),.101,.014,clay)
    scenery.block(marker,Vector3(.003,.194,-.018),Vector3(.110,.022,.022),brass)
    scenery.block(marker,Vector3(-.042,.167,-.018),Vector3(.009,.054,.009),Color("654737"))
   "aqueduct":
    for x in [-.067,.067]:
     scenery.block(marker,Vector3(x,.058,0),Vector3(.032,.068,.082),clay)
    var span=scenery.arch_span(marker,Vector3(0,.092,0),.054,.029,.082)
    span.material_override=scenery.material(brass)
   "dome":
    scenery.cylinder(marker,Vector3(0,.075,0),.098,.065,clay)
    scenery.cylinder(marker,Vector3(0,.139,0),.037,.070,brass,.054)
    scenery.cylinder(marker,Vector3(0,.168,0),.025,.054,brass,.024)
    scenery.cylinder(marker,Vector3(0,.192,0),.028,.012,clay)
   "foundry":
    scenery.block(marker,Vector3(-.008,.069,0),Vector3(.156,.087,.101),clay)
    scenery.block(marker,Vector3(-.008,.120,0),Vector3(.163,.019,.113),brass)
    scenery.cylinder(marker,Vector3(-.043,.152,-.015),.087,.017,clay,.014)
    scenery.cylinder(marker,Vector3(.048,.169,-.015),.125,.022,clay,.016)

static func reveal_origin(level: Dictionary) -> Vector2i:
 var fallback=level.objective_position if level.objective in ["seize","defend"] else CAPITAL
 var position=level.get("reveal_position",fallback)
 return Vector2i(position[0],position[1]).clamp(Vector2i.ZERO,board_size(level)-Vector2i.ONE)

static func board_size(level: Dictionary) -> Vector2i:
 var rows=level.get("map",[])
 return DEFAULT_SIZE if rows.is_empty() else Vector2i(rows[0].length(),rows.size())

static func route_tile(pin: Array,dimensions: Vector2i=DEFAULT_SIZE) -> Vector2i:
 return Vector2i(floori(pin[0]*dimensions.x),floori(pin[1]*dimensions.y)).clamp(Vector2i.ZERO,dimensions-Vector2i.ONE)

static func survey_column(index: int) -> String:
 var letter=SURVEY_COLUMNS[index%26]
 return letter if index<26 else survey_column(index/26-1)+letter

static func survey_mark(point: Vector2i) -> String:
 return "%s-%d"%[survey_column(point.x),point.y+1]

static func reached_places(chapters: Array,chapter_index: int,dimensions: Vector2i=DEFAULT_SIZE) -> Dictionary:
 var places={}
 for index in range(0,chapter_index):
  var chapter=chapters[index]
  if chapter.place.is_empty() or chapter.get("presentation","")=="valley_table":continue
  var tile=route_tile(chapter.route_position,dimensions)
  if not places.has(tile):places[tile]=[]
  if chapter.place not in places[tile]:places[tile].append(chapter.place)
 return places

static func crossing_landmarks(game) -> Dictionary:
 var names={}
 var spans={}
 for bridge in game.info().get("promised_bridges",[]):
  var title=bridge.get("name","")
  if title.is_empty() or (bridge.token in game.story_seen)!=bridge.seen:continue
  var tile=Vector2i(bridge.position[0],bridge.position[1])
  if game.terrain(tile)!="=":continue
  if not names.has(tile):names[tile]=[]
  if title not in names[tile]:names[tile].append(title)
  var crossing=[bridge.token,title]
  if not spans.has(crossing):spans[crossing]=[]
  if tile not in spans[crossing]:spans[crossing].append(tile)
 var landmarks={}
 for crossing in spans:
  var tiles=spans[crossing]
  var middle: Vector2i=tiles[int(tiles.size()*.5)]
  if not landmarks.has(middle):landmarks[middle]=[]
  if crossing[1] not in landmarks[middle]:landmarks[middle].append(crossing[1])
 return {"names":names,"landmarks":landmarks}

static func default_route_arena(chapter: Dictionary) -> bool:
 # Resolve this in presentation so existing authored campaign signatures stay valid.
 return ROUTE_ARENAS.get(chapter.get("place",""),"")==chapter.get("environment","village")

static func reuses_route_arena(chapter: Dictionary) -> bool:
 return chapter.get("route_arena",default_route_arena(chapter))

static func arena_at(chapters: Array,chapter_index: int,point: Vector2i,terrain: String,dimensions: Vector2i=DEFAULT_SIZE) -> Dictionary:
 var theme=TERRAIN_ARENAS.get(terrain,"road")
 var remembered={}
 for index in range(chapter_index-1,-1,-1):
  var chapter=chapters[index]
  if chapter.get("presentation","")=="valley_table" or route_tile(chapter.route_position,dimensions)!=point:continue
  var environment=chapter.get("environment","village")
  if reuses_route_arena(chapter):
   return {"environment":environment,"chapter":chapter,"reused":true}
  if remembered.is_empty() and (environment==theme or (terrain=="=" and environment=="road")):
   remembered=chapter
 return {"environment":remembered.get("environment",theme),"chapter":remembered,"reused":false}

static func nearby_arena(chapters: Array,chapter_index: int,midpoint: Vector2,dimensions: Vector2i) -> Dictionary:
 var closest=2.75*2.75
 var best={}
 for index in range(chapter_index-1,-1,-1):
  var chapter=chapters[index]
  if chapter.get("presentation","")=="valley_table" or not chapter.get("route_arena",false):continue
  if chapter.get("field_setting","standard")=="standard":continue
  var tile=route_tile(chapter.route_position,dimensions)
  var distance=midpoint.distance_squared_to(Vector2(tile))
  if distance>=closest:continue
  closest=distance
  best={"chapter":chapter,"tile":tile}
 return best

static func reveal_corners(board: Vector2i) -> Array:
 return [Vector3(-.5,0,-.5),Vector3(board.x-.5,0,-.5),
  Vector3(-.5,0,board.y-.5),Vector3(board.x-.5,0,board.y-.5)]

static func chart_view(camera: Camera3D,board: Vector2i,home: Dictionary) -> Dictionary:
 var view=home.duplicate()
 var aspect=camera.get_viewport().get_visible_rect().size.aspect()
 view.transform=Transform3D(Basis(Vector3.RIGHT,-PI*.5),Vector3((board.x-1)*.5,24,(board.y-1)*.5))
 view.size=maxf(board.y+2,(board.x+2)/aspect)
 view.h_offset=0.0;view.v_offset=0.0
 return view

static func fit_atlas_views(camera: Camera3D,board: Vector2i,home: Dictionary,chart: Dictionary,refresh_home: Callable):
 var extent=camera.get_viewport().get_visible_rect().size
 if extent==chart.get("viewport"):return
 if chart.has("viewport") and refresh_home.is_valid():home.merge(refresh_home.call(),true)
 chart.merge(chart_view(camera,board,home),true)
 chart.viewport=extent

static func reserve_view(camera: Camera3D,board: Vector2i,home: Dictionary) -> Dictionary:
 var view=chart_view(camera,board,home)
 var center=Vector3((board.x-1)*.5,0,(board.y-1)*.5)
 var offset=Vector3(0,24,10)
 view.transform=Transform3D(Basis.looking_at(-offset,Vector3.UP),center+offset)
 return view

static func ink_radius(board: Vector2i,origin: Vector2) -> float:
 var radius=0.0
 for corner in reveal_corners(board):radius=maxf(radius,origin.distance_to(Vector2(corner.x,corner.z)))
 return radius+4.8

static func tabletop_pieces(game,world: Node3D,actors: Array) -> Array:
 var props=actors.duplicate()
 for index in game.marked_objective_tiles(game.info()).size():
  var standard=world.get_node_or_null(standard_node_name(index))
  if standard!=null:props.append(standard)
 var orders=world.get_node_or_null("WarTableOrders")
 if orders!=null:props.append_array(orders.get_children())
 return props

static func grid_material(world: Node3D) -> ShaderMaterial:
 var grid=world.get_node_or_null("ValleyGrid") as MeshInstance3D
 return grid.material_override as ShaderMaterial if grid!=null else null

static func play_reveal(navigation,game,world: Node3D,actors: Array,hint: Control,skip: Callable,cue: Callable=Callable(),refresh_home: Callable=Callable()):
 var camera: Camera3D=navigation.camera
 var viewport=camera.get_viewport()
 var board=game.board_size()
 var home: Dictionary=navigation.capture_view()
 var chart={}
 fit_atlas_views(camera,board,home,chart,refresh_home)
 var origin=Vector2(reveal_origin(game.info()))
 var seals=RouteSeals.new()
 hint.get_parent().add_child(seals)
 seals.configure(camera,game,origin)
 var radius=ink_radius(board,origin)
 var ink=grid_material(world)
 var props=tabletop_pieces(game,world,actors)
 var pieces_from_above=props.size()
 props.append_array(world.get_node("ValleyLandmarks").get_children())
 var resting=props.map(func(piece):return piece.position)
 var visible=props.map(func(piece):return piece.visible)
 var seats=resting.map(func(point):return origin.distance_to(Vector2(point.x,point.z)))
 var first_seat=INF
 for index in actors.size():first_seat=minf(first_seat,seats[index])
 var played=[false,false]
 var progress=[0.0]
 var apply_frame=func(weight: float,sound: bool):
  progress[0]=weight
  fit_atlas_views(camera,board,home,chart,refresh_home)
  var front=lerpf(-.85,radius,smoothstep(.10,.86,weight))
  ink.set_shader_parameter("front",front)
  navigation.apply_return(smoothstep(.07,1.0,weight),chart,home)
  seals.front=front
  for index in props.size():
   var arrival=smoothstep(seats[index]+.34,seats[index]+3.0,front)
   props[index].visible=visible[index] and arrival>0.0
   var offset=1.60*pow(1.0-arrival,2.0) if index<pieces_from_above else -.24*(1.0-arrival)
   props[index].position=resting[index]+Vector3.UP*offset
  hint.modulate.a=1.0-smoothstep(.88,1.0,weight)
  if sound and cue.is_valid() and not skip.call():
   if weight>=.12 and not played[0]:
    played[0]=true;cue.call("paper")
   if front>=first_seat+2.85 and not played[1]:
    played[1]=true;cue.call("wood")
 var resize=func():apply_frame.call(progress[0],false)
 viewport.size_changed.connect(resize)
 apply_frame.call(0.0,false)
 var motion=world.create_tween()
 motion.tween_interval(CHART_HOLD_SECONDS)
 motion.tween_method(apply_frame.bind(true),0.0,1.0,REVEAL_SECONDS)
 while motion.is_running() and not skip.call():await world.get_tree().process_frame
 if motion.is_running():motion.kill()
 viewport.size_changed.disconnect(resize)
 apply_frame.call(1.0,false)
 seals.get_parent().remove_child(seals)
 seals.queue_free()

static func play_conclusion(navigation,game,world: Node3D,actors: Array,hint: Control,duration: float,skip: Callable,cue: Callable,refresh_home: Callable=Callable()):
 var camera: Camera3D=navigation.camera
 var viewport=camera.get_viewport()
 var home: Dictionary=navigation.capture_view()
 var chart={}
 var board: Vector2i=game.board_size()
 var origin=Vector2(reveal_origin(game.info()))
 var radius=ink_radius(board,origin)
 var ink=grid_material(world)
 var tactical_front=ink.get_shader_parameter("front")
 var seals=RouteSeals.new()
 hint.get_parent().add_child(seals)
 seals.configure(navigation.camera,game,origin)
 var props=tabletop_pieces(game,world,actors)
 props.append_array(world.get_node("ValleyLandmarks").get_children())
 var resting=props.map(func(piece):return piece.position)
 var visible=props.map(func(piece):return piece.visible)
 var seats=resting.map(func(point):return origin.distance_to(Vector2(point.x,point.z)))
 var progress=[0.0]
 var apply_frame=func(weight: float):
  progress[0]=weight
  fit_atlas_views(camera,board,home,chart,refresh_home)
  navigation.apply_return(smoothstep(0.0,.49,weight),home,chart)
  var front=lerpf(radius,-.85,smoothstep(.21,.87,weight))
  ink.set_shader_parameter("front",front)
  seals.front=front
  for index in props.size():
   var relief=smoothstep(seats[index]+.26,seats[index]+2.65,front)
   props[index].visible=visible[index] and relief>0.0
   props[index].position=resting[index]+Vector3.DOWN*.42*(1.0-relief)
  hint.modulate.a=1.0-smoothstep(.87,1.0,weight)
 var resize=func():apply_frame.call(progress[0])
 viewport.size_changed.connect(resize)
 apply_frame.call(0.0)
 var motion=world.create_tween().set_parallel(true)
 motion.tween_method(apply_frame,0.0,1.0,duration)
 motion.tween_callback(func():
  if not skip.call():cue.call()
 ).set_delay(duration*.21)
 while motion.is_running() and not skip.call():await world.get_tree().process_frame
 if motion.is_running():motion.kill()
 viewport.size_changed.disconnect(resize)
 navigation.apply_return(1.0,home,home)
 ink.set_shader_parameter("front",tactical_front)
 for index in props.size():
  props[index].position=resting[index]
  props[index].visible=visible[index]
 seals.get_parent().remove_child(seals)
 seals.queue_free()
