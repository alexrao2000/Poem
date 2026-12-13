extends RefCounted
## The lanes are wash and ink on physical pages. The same authored crossings
## give the rules their deck tiles and the renderer its brush strokes.
const SETTING="storybook"
const Page=preload("res://assets/shaders/storybook-page.gdshader")
const Gutter=preload("res://assets/shaders/storybook-gutter.gdshader")
const Desk=preload("res://assets/shaders/storybook-desk.gdshader")
const Lane=preload("res://assets/shaders/storybook-lane.gdshader")
const Footfall=preload("res://assets/shaders/storybook-footfall.gdshader")
const River=preload("res://assets/shaders/storybook-river.gdshader")
const Woodland=preload("res://assets/shaders/storybook-woodland.gdshader")
const PrintedFold=preload("res://assets/shaders/storybook-printed-fold.gdshader")
const Surface=preload("res://scripts/map_surface.gd")
const Winch=preload("res://scripts/field_winch.gd")
const Overlay=preload("res://scripts/map_overlay.gd")
const Lettering=preload("res://scripts/interface_skin.gd")
const INK=Color("292e49")
const GOLD=Color("c89c5b")
const ROAD=Winch.INK_PIGMENTS.Crimson
const SHARED_ROAD=Winch.INK_PIGMENTS.Blue
const GOLD_INK=Color("ffdc8e")
const LAMP_PAPER=Color("9b7b73")
const LAMP_GOLD=Color("ffdc8e")
const SHUTTER_ANGLE=1.05
const COURT_OFFSET=.9
const DOOR_LEAN=-.38
const CLASP_CLOSED=.38
const CLASP_OPEN=-1.05
const LOOSE_NAMES="loose_names"
const REFILL_SHELTERS=["binding_shelter","fold_shelter"]
const INK_FADE_TIME=.64
const INK_FOOTFALL_TIME=.41
const WASH={"p":Color("cfb383"),"#":Color("59506a"),"f":Color("aeb28a"),"h":Color("b4a18b"),"+":Color("d8b678"),"o":Color("b78061"),"=":Color("be7160")}
const BANKS=[Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]
static var footfall_plane: PlaneMesh

static func page_material(dimensions: Vector2,ruled: bool) -> ShaderMaterial:
 var material=ShaderMaterial.new();material.shader=Page
 material.set_shader_parameter("tiles",dimensions)
 material.set_shader_parameter("ruled",ruled)
 return material

static func build(scenery,parent: Node3D,game):
 var size=Vector2(game.board_size())
 var center=Vector3((size.x-1)*.5,0,(size.y-1)*.5)
 open_binding(scenery,parent,size,center)
 scenery.mesh(parent,scenery.plane_shape(size),center,Vector3.ONE,page_material(size,true)).name="OpenFolio"
 binding_and_trim(scenery,parent,size,center)
 var terrain=SurfaceTool.new();terrain.begin(Mesh.PRIMITIVE_TRIANGLES)
 var relief=SurfaceTool.new();relief.begin(Mesh.PRIMITIVE_TRIANGLES)
 var river=SurfaceTool.new();river.begin(Mesh.PRIMITIVE_TRIANGLES)
 var map=game.info().map
 var bounds=Rect2i(Vector2i.ZERO,game.board_size())
 var doors={}
 for site in game.info().get("site_scenes",[]):
  if Winch.paper_door(game.info(),site):doors[Winch.point(site.opens_tile)]=site
 for y in int(size.y):
  for x in int(size.x):
   var symbol=map[y][x]
   var tile=Vector2i(x,y)
   if doors.has(tile):symbol=game.terrain(tile)
   var ground=Vector3(x,0,y)
   if WASH.has(symbol):
    var hue: Color=WASH[symbol]
    var extent=.498 if symbol=="#" else .47
    quad(terrain,ground+Vector3.UP*.006,Vector2(extent,extent),hue.lightened(float((x*9+y*7)%11)*.009))
   if symbol=="~":
    var banks=Color(0,0,0,0)
    for side in BANKS.size():
     var neighbor=tile+BANKS[side]
     if not bounds.has_point(neighbor) or map[neighbor.y][neighbor.x]!="~":banks[side]=1.0
    quad(river,ground+Vector3.UP*.007,Vector2(.5,.5),banks)
   if symbol=="f" and (x+y)%2==0:
    var variation=x*17+y*13
    folded_tree(relief,ground+Vector3(.145,.012,.29),.62+(variation%4)*.046,Color("536959"),variation,false)
   if symbol=="h" and (x-y)%3==0:
    triangle(relief,ground+Vector3(-.37,0,.33),ground+Vector3(0,.51,.33),ground+Vector3(.38,0,.33),Color("997c71"))
   if symbol=="#" and not doors.has(tile):
    paper_wall(relief,ground,Color("6b5264"))
   if symbol=="+":
    quad(terrain,ground+Vector3.UP*(Surface.SANCTUARY_HEIGHT-.005),Vector2(.38,.38),Color("c4a065"))
   if game.high_ground(tile):
    quad(terrain,ground+Vector3.UP*(Surface.RIDGE_HEIGHT-.005),Vector2(.48,.48),Color("b29075"))
 ink_mesh(scenery,parent,terrain,"ManuscriptTerrain")
 ink_mesh(scenery,parent,relief,"FoldedLandmarks")
 var river_paint=ShaderMaterial.new();river_paint.shader=River
 ink_mesh(scenery,parent,river,"RiverWash",river_paint)
 var goal: Vector2i=game.objective_position()
 if has_clasp(game.info()):
  var fastener=clasp(scenery,parent,Vector3(goal.x+.10,.012,goal.y-1.40),1.18)
  fastener.set_meta("scouting_tile",goal)
 else:
  keep(scenery,parent,Vector3(goal.x-.24,0,goal.y-.32),.54)
 if game.Evac.active(game):
  for gate in game.info().exits:margin_exit(scenery,parent,gate,game.board_size())
 for tile in doors:
  paper_door(scenery,parent,doors[tile],game.terrain(tile)!="#",game.trials.flags.engineering)
 var placed_wells={}
 for site in game.info().get("site_scenes",[]):
  var tile=Winch.point(site.position)
  var fixture: Node3D
  if site.has("floodgate"):
   var pigment=road_pigment(site)
   if not placed_wells.has(tile):
    var dry=Winch.ink_spent_elsewhere(game,site) and not Winch.branches_at(game.info(),site).any(func(branch):return not Winch.ink_spent_elsewhere(game,branch))
    var well_color=Color("614c49") if dry else pigment
    fixture=inkwell(scenery,parent,Vector3(tile.x-.27,.024,tile.y-.21),.55,well_color)
    if site.has(Winch.DISCOVER_FROM):
     fixture.name="ConcealedWell_"+site.id
     fixture.set_meta("ink_clue",site[Winch.DISCOVER_FROM])
    placed_wells[tile]=true
   if Winch.has_return_well(site):
    var bank=Winch.far_bank(site)
    var return_well=inkwell(scenery,parent,Vector3(bank.x+.27,.024,bank.y-.21),.55,pigment)
    return_well.name="ReturnInkWell_"+site.id
    return_well.set_meta("scouting_tile",bank)
    if site.has(Winch.DISCOVER_FROM):return_well.set_meta("ink_clue",site[Winch.DISCOVER_FROM])
   var pressed=Winch.ink_pressed(game.chapter,site,game.story_seen)
   if site.floodgate.get(Winch.PRESS,false) and game.trials.flags.engineering:
    ink_press(scenery,parent,game,site,pressed)
   if Winch.deck_open(game.chapter,site,game.story_seen):
    var gilded=int(site.floodgate.get("light_radius",0))>0 and not pressed
    var sheltered=site.floodgate.get("sheltered",false)
    var span=Winch.water_span(site)
    for index in span.size():ink_path(scenery,parent,span[index],road_marks(site,span,index),gilded,pigment,sheltered)
    if game.trials.flags.ink_blotting:
     var bank=Winch.far_bank(site)
     var blotter=Node3D.new();blotter.name="InkBlotter_"+site.id;parent.add_child(blotter)
     blotter.position=Vector3(bank.x+.26,.01,bank.y+.24);blotter.rotation.y=.26
     scenery.block(blotter,Vector3(0,.023,0),Vector3(.32,.046,.24),GOLD)
     scenery.block(blotter,Vector3(0,.060,0),Vector3(.29,.046,.21),Color("ebd4a3"))
     scenery.block(blotter,Vector3(0,.085,0),Vector3(.17,.010,.11),ROAD.darkened(.20))
     blotter.set_meta("scouting_tile",bank)
   elif Winch.ink_was_blotted(game,site):
    var span=Winch.water_span(site)
    blot_stain(scenery,parent,game,site,span[0],tile,"Near")
    blot_stain(scenery,parent,game,site,span[-1],Winch.far_bank(site),"Far")
  elif site.get("signal_light",false):
   fixture=marginal_lantern(scenery,parent,Vector3(tile.x-.43,.04,tile.y+.30),game.Fog.signal_lit(game,site))
  elif game.Flood.is_ink(game.info()) and site.id==game.Flood.stop_scene(game.info()):
   fixture=blotting_fold(scenery,parent,tile,Surface.height_at(game,tile))
  elif refill_shelter(site) or (site.has("escort") and game.trials.flags.civilians):
   if site.has("escort") and game.trials.flags.civilians:tile=Winch.point(site.escort.shelter)
   var at=Vector3(tile.x+.11,Surface.height_at(game,tile)+.025,tile.y-.21)
   fixture=folded_shelter(scenery,parent,at,site.id)
  elif site.id==LOOSE_NAMES and has_clasp(game.info()):
   var at=Vector3(tile.x-.13,Surface.height_at(game,tile)+.018,tile.y-.24)
   fixture=pinned_names(scenery,parent,at,1.0,game.site_scene_seen(site))
   fixture.set_meta("leaf_site",site.id)
  elif not site.lines.is_empty() and not site.has("escort") and not site.has("opens_tile") and not site.get("refill_tonics",false):
   fixture=marginal_note(scenery,parent,tile,site.id,Surface.height_at(game,tile))
  if fixture!=null:fixture.set_meta("scouting_tile",tile)
 for crossing in game.info().get("promised_bridges",[]):
  if (crossing.token in game.story_seen)!=crossing.seen:continue
  var tile=Winch.point(crossing.position)
  if parent.has_node(ink_name(tile)) or game.terrain(tile)!="=":continue
  var horizontal=game.terrain(tile+Vector2i.LEFT) not in ["#","~"] and game.terrain(tile+Vector2i.RIGHT) not in ["#","~"]
  var along=Vector2.RIGHT if horizontal else Vector2.DOWN
  ink_path(scenery,parent,tile,[-along*.5,along*.5],true)
  var road=parent.get_node(ink_name(tile))
  var edge=Vector3(0,Surface.BRIDGE_HEIGHT+.023,.18) if horizontal else Vector3(-.18,Surface.BRIDGE_HEIGHT+.023,0)
  ink_inscription(road,crossing.get("name",""),edge,.86,0.0 if horizontal else -PI*.5)
 refresh_tide_control(parent,game)
 refresh_sites(parent,game)

static func open_binding(scenery,parent: Node3D,size: Vector2,center: Vector3):
 var desk=ShaderMaterial.new();desk.shader=Desk
 desk.set_shader_parameter("book_size",size+Vector2(2.5,2.4))
 var desk_size=Vector2(128,128)
 scenery.mesh(parent,scenery.plane_shape(desk_size),center+Vector3.DOWN*.88,Vector3.ONE,desk).name="ReadingDesk"
 var half=size*.5
 var cover=SurfaceTool.new();cover.begin(Mesh.PRIMITIVE_TRIANGLES)
 var edges=SurfaceTool.new();edges.begin(Mesh.PRIMITIVE_TRIANGLES)
 for side in [-1.0,1.0]:
  var leather=page_outline(half+Vector2(1.52,1.19),side)
  bind_leaf(cover,leather,center,-.78,-.65,Color("391f28"),true,0.0)
  bind_leaf(cover,leather,center,-.65,-.58,Color("683943"),true,0.0)
  var gilt=page_outline(half+Vector2(1.35,1.02),side)
  bind_leaf(cover,gilt,center,-.58,-.563,Color("b28652"),true,0.0)
  var calf=page_outline(half+Vector2(1.30,.98),side)
  bind_leaf(cover,calf,center,-.563,-.545,Color("58303a"),true,0.0)
  var edge=page_outline(half+Vector2(.90,.76),side)
  for layer in 6:
   var bottom=lerpf(-.58,-.092,layer/6.0)
   var top=lerpf(-.58,-.092,(layer+1)/6.0)
   var paper=Color("b68f66").lerp(Color("efd0a4"),layer/5.0)
   bind_leaf(edges,edge,center,bottom,top,paper.lightened(.045*(layer%2)),layer==5,.11)
 ink_mesh(scenery,parent,cover,"LeatherCover")
 ink_mesh(scenery,parent,edges,"GatheredPages")
 var margins=scenery.plane_shape(size+Vector2(1.32,1.20))
 scenery.mesh(parent,margins,center-Vector3.UP*.014,Vector3.ONE,page_material(size,false)).name="PageMargins"
 var seam=ShaderMaterial.new();seam.shader=Gutter;seam.render_priority=-4
 scenery.mesh(parent,scenery.plane_shape(Vector2(3.6,size.y+1.12)),center+Vector3.UP*.013,Vector3.ONE,seam).name="FolioGutter"

static func page_outline(extent: Vector2,side: float) -> PackedVector2Array:
 var w=extent.x;var h=extent.y
 var outline=PackedVector2Array([
  Vector2(.012,-h+.22),Vector2(.72,-h+.03),Vector2(w-.68,-h),
  Vector2(w-.24,-h+.08),Vector2(w,-h+.39),Vector2(w+.08,0.0),
  Vector2(w,h-.39),Vector2(w-.24,h-.08),Vector2(w-.68,h),
  Vector2(.72,h-.03),Vector2(.012,h-.22)
 ])
 for i in outline.size():outline[i]*=Vector2(side,1)
 return outline

static func bind_leaf(mesh: SurfaceTool,outline: PackedVector2Array,center: Vector3,bottom: float,top: float,color: Color,cap: bool,curve: float):
 var ring=PackedVector3Array()
 var width=absf(outline[5].x)
 for point in outline:
  var outward=absf(point.x)/width
  var curl=curve*(.32*pow(outward,8.0)-.85*exp(-absf(point.x)*1.9))
  ring.append(center+Vector3(point.x,top+curl,point.y))
 var depth=Vector3.DOWN*(top-bottom)
 var middle=(ring[0]+ring[5]+ring[-1])/3.0
 middle.y=top
 for i in ring.size():
  var a=ring[i];var b=ring[(i+1)%ring.size()]
  var edge=color.darkened(.20 if i in [4,5] else .09)
  triangle(mesh,a+depth,b+depth,b,edge)
  triangle(mesh,a+depth,b,a,edge)
  if cap:triangle(mesh,middle,a,b,color)

static func margin_exit(scenery,parent: Node3D,gate: Dictionary,bounds: Vector2i):
 var tile=Winch.point(gate.position)
 var edge=Vector2i.DOWN
 if tile.x==0:edge=Vector2i.LEFT
 elif tile.x==bounds.x-1:edge=Vector2i.RIGHT
 elif tile.y==0:edge=Vector2i.UP
 var cut=Node3D.new();cut.name="MarginExit_"+gate.id;parent.add_child(cut)
 cut.position=Vector3(tile.x+edge.x*.50,.025,tile.y+edge.y*.50)
 cut.rotation.y=atan2(edge.x,edge.y)
 for side in [-1.0,1.0]:
  var fold=Node3D.new();fold.name="LeftFold" if side<0.0 else "RightFold"
  cut.add_child(fold);fold.position.x=side*.38
  var paper=SurfaceTool.new();paper.begin(Mesh.PRIMITIVE_TRIANGLES)
  triangle(paper,Vector3(side*.05,0,-.26),Vector3(-side*.48,.025,-.03),Vector3(0,.30,.42),Color("c9aa76" if side<0.0 else "edcf96"))
  ink_mesh(scenery,fold,paper,"CutPaper")
 var light=SurfaceTool.new();light.begin(Mesh.PRIMITIVE_TRIANGLES)
 quad(light,Vector3(0,.025,.09),Vector2(.16,.27),Color("f3d590"))
 ink_mesh(scenery,cut,light,"MarginLight")

static func refresh_sites(parent: Node3D,game,presentation_sight=null):
 var limited=game.Fog.active(game)
 var seen=presentation_sight if presentation_sight!=null else game.Fog.sight(game) if limited else {}
 for fixture in parent.get_children():
  if fixture.has_meta("scouting_tile"):
   var clue=fixture.get_meta("ink_clue","")
   var discovered=clue.is_empty() or game.site_scene_token({"id":clue}) in game.story_seen
   fixture.visible=discovered and (not limited or seen.has(fixture.get_meta("scouting_tile")))
  if fixture.has_meta("leaf_site"):
   fixture.get_node("PaperLeaf").visible=not game.site_scene_seen({"id":fixture.get_meta("leaf_site")})

static func pinned_names(scenery,parent: Node3D,at: Vector3,extent: float,collected: bool) -> Node3D:
 var stand=Node3D.new();stand.name="LooseNamesStand";parent.add_child(stand)
 stand.position=at;stand.scale=Vector3.ONE*extent
 stand.rotation.y=-.24
 stand.set_meta("dynamic",true)
 var wood=Color("725059")
 for side in [-1.0,1.0]:
  scenery.block(stand,Vector3(side*.24,.033,-.025),Vector3(.14,.058,.36),wood.darkened(.19))
  var leg=scenery.block(stand,Vector3(side*.24,.128,-.076),Vector3(.078,.23,.071),wood.darkened(.12))
  leg.rotation.x=-.33
 var back=Node3D.new();back.name="NoticeBoard";stand.add_child(back)
 back.position=Vector3(0,.23,0)
 back.rotation.x=-.16
 for slat in 3:
  scenery.block(back,Vector3(0,-.037+.160*slat,0),Vector3(.62,.156,.058),wood.lightened(.019*slat))
 scenery.block(back,Vector3(0,.365,.026),Vector3(.65,.026,.055),wood.lightened(.24))
 scenery.block(back,Vector3(0,-.118,.047),Vector3(.62,.029,.083),wood.lightened(.14))

 var leaf=Node3D.new();leaf.name="PaperLeaf";stand.add_child(leaf)
 leaf.transform=back.transform
 leaf.visible=not collected
 var paper=SurfaceTool.new();paper.begin(Mesh.PRIMITIVE_TRIANGLES)
 var edge=PackedVector2Array([
  Vector2(-.23,-.085),Vector2(.20,-.072),Vector2(.224,.085),Vector2(.149,.106),
  Vector2(.213,.153),Vector2(.218,.308),Vector2(-.20,.301),Vector2(-.226,.071)])
 var indices=Geometry2D.triangulate_polygon(edge)
 for index in range(0,indices.size(),3):
  var a=edge[indices[index]];var b=edge[indices[index+1]];var c=edge[indices[index+2]]
  triangle(paper,Vector3(a.x,a.y,.042),Vector3(b.x,b.y,.042),Vector3(c.x,c.y,.042),Color("f5dbae"))
 for row in 5:
  var y=.229-.057*row
  var right=.15 if row!=2 else .109
  triangle(paper,Vector3(-.166,y,.044),Vector3(right,y-.005,.044),Vector3(-.164,y-.017,.044),INK)
  triangle(paper,Vector3(-.164,y-.017,.044),Vector3(right,y-.005,.044),Vector3(right,y-.014,.044),INK)
  if row in [1,2,4]:
   triangle(paper,Vector3(-.183,y-.023,.045),Vector3(right+.02,y+.009,.045),Vector3(right+.02,y+.026,.045),Color("a54250"))
 ink_mesh(scenery,leaf,paper,"CrossedOutNames")
 var pin=scenery.cylinder(back,Vector3(.003,.276,.050),.034,.022,GOLD_INK,.017)
 pin.rotation.x=PI*.5
 return stand

static func nearby_names(game,midpoint: Vector2,axis: Vector2) -> Dictionary:
 var level=game.info()
 if not has_clasp(level):return {}
 for site in level.site_scenes:
  if site.id!=LOOSE_NAMES:continue
  var tile=Winch.point(site.position)
  var offset=Vector2(tile)-midpoint
  if offset.length_squared()>12.25 or not game.Fog.known(game,tile):return {}
  var lateral=offset.dot(axis)
  var side=-1.0 if lateral<0.0 else 1.0
  return {"x":clampf(absf(lateral)*2.2,2.9,6.4)*side,"collected":game.site_scene_seen(site)}
 return {}

static func marginal_note(scenery,parent: Node3D,tile: Vector2i,id: String,height: float) -> Node3D:
 var mount=Node3D.new();mount.name="MarginalNote_"+id;parent.add_child(mount)
 mount.position=Vector3(tile.x+.23,height+.025,tile.y+.18)
 mount.rotation.y=-.19
 var paper=SurfaceTool.new();paper.begin(Mesh.PRIMITIVE_TRIANGLES)
 quad(paper,Vector3.ZERO,Vector2(.25,.19),Color("f2d2a0"))
 triangle(paper,Vector3(.06,.004,-.19),Vector3(.25,.09,-.19),Vector3(.25,.004,-.015),Color("ae7259"))
 for row in 3:
  var left=-.15+row*.01
  var right=.08-row*.032
  quad(paper,Vector3((left+right)*.5,.004,-.076+row*.063),Vector2((right-left)*.5,.013),INK)
 ink_mesh(scenery,mount,paper,"WrittenPaper")
 return mount

static func blotting_fold(scenery,parent: Node3D,tile: Vector2i,height: float) -> Node3D:
 var mount=Node3D.new();mount.name="BlottingFold";parent.add_child(mount)
 mount.position=Vector3(tile.x+.27,height+.038,tile.y-.22)
 mount.rotation.y=.32
 scenery.block(mount,Vector3.ZERO,Vector3(.60,.065,.42),Color("8b5964"))
 var leaf=Node3D.new();leaf.name="PaperHinge";mount.add_child(leaf)
 scenery.block(leaf,Vector3(.23,.04,0),Vector3(.52,.062,.37),Color("f1d7a4"))
 scenery.block(leaf,Vector3(.26,.076,0),Vector3(.39,.016,.28),Color("be8e78"))
 scenery.block(leaf,Vector3(.35,.09,0),Vector3(.27,.013,.27),INK).name="InkStain"
 return mount

static func ink_press(scenery,parent: Node3D,game,site: Dictionary,pressed: bool):
 var bank=Winch.far_bank(site)
 var press=Node3D.new();press.name="InkPress_"+site.id;parent.add_child(press)
 press.position=Vector3(bank.x+.25,Surface.height_at(game,bank),bank.y-.27)
 press.rotation.y=.23
 press.set_meta("scouting_tile",bank)
 if site.has(Winch.DISCOVER_FROM):press.set_meta("ink_clue",site[Winch.DISCOVER_FROM])
 scenery.block(press,Vector3(0,.040,0),Vector3(.48,.08,.37),Color("825962"))
 scenery.block(press,Vector3(0,.088,0),Vector3(.40,.028,.31),Color("dbc296"))
 var leaf=Node3D.new();leaf.name="PressLeaf";press.add_child(leaf)
 leaf.position=Vector3(-.22,.104,0)
 leaf.rotation.z=.06 if pressed else 1.16
 scenery.block(leaf,Vector3(.216,.039,0),Vector3(.45,.076,.36),Color("734657"))
 scenery.block(leaf,Vector3(.216,.083,0),Vector3(.36,.014,.27),Color("ab7569"))
 var seal=scenery.block(leaf,Vector3(.216,.095,0),Vector3(.12,.015,.12),GOLD)
 seal.rotation.y=PI*.25

static func refresh_tide_control(parent: Node3D,game):
 var fixture=parent.get_node_or_null("BlottingFold/PaperHinge")
 if fixture==null:return
 var closed=game.site_scene_token({"id":game.Flood.stop_scene(game.info())}) in game.story_seen
 fixture.rotation.z=.07 if closed else 1.14
 fixture.get_node("InkStain").visible=closed

static func close_tide_control(parent: Node3D) -> Tween:
 var fixture=parent.get_node_or_null("BlottingFold/PaperHinge") as Node3D
 if fixture==null:return null
 var motion=fixture.create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
 motion.tween_property(fixture,"rotation:z",.07,.34)
 motion.tween_callback(fixture.get_node("InkStain").show)
 return motion

static func refill_shelter(site: Dictionary) -> bool:
 return site.id in REFILL_SHELTERS and site.get("refill_tonics",false)

static func nearby_refill_shelter(game,midpoint: Vector2,axis: Vector2) -> Dictionary:
 var result={}
 var radius_squared=12.25
 for site in game.info().get("site_scenes",[]):
  if not refill_shelter(site):continue
  var tile=Winch.point(site.position)
  var offset=Vector2(tile)-midpoint
  var distance=offset.length_squared()
  if distance>radius_squared or not game.Fog.known(game,tile):continue
  radius_squared=distance
  var lateral=offset.dot(axis)
  var side=-1.0 if lateral<0.0 else 1.0
  result={"id":site.id,"x":clampf(absf(lateral)*2.25,3.75,7.7)*side}
 return result

static func folded_shelter(scenery,parent: Node3D,at: Vector3,site_id: String,extent=1.0) -> Node3D:
 var shelter=Node3D.new();shelter.name="FoldedShelter_"+site_id;parent.add_child(shelter)
 shelter.position=at;shelter.scale=Vector3.ONE*extent
 shelter.rotation.y=-.19
 var paper=SurfaceTool.new();paper.begin(Mesh.PRIMITIVE_TRIANGLES)
 var crest=Vector3(0,.49,.31);var back=Vector3(0,.44,-.33)
 for side in [-1.0,1.0]:
  var lip=Vector3(side*.33,.01,.34);var foot=Vector3(side*.30,0,-.35)
  var tint=Color("dfc389") if side<0 else Color("c2a376")
  triangle(paper,lip,crest,back,tint)
  triangle(paper,lip,back,foot,tint.darkened(.10))
  triangle(paper,lip,Vector3(side*.22,.02,.35),crest,Color("657761"))
 if site_id in REFILL_SHELTERS:
  triangle(paper,Vector3(-.30,.012,-.35),back,Vector3(.30,.012,-.35),Color("80734f"))
  quad(paper,Vector3(0,.012,0),Vector2(.31,.36),Color("b39266"))
 ink_mesh(scenery,shelter,paper,"FoldedPaper")
 scenery.timber_span(shelter,crest+Vector3.UP*.014,back+Vector3.UP*.014,Vector2(.035,.028),scenery.material(Color("988346")))
 if site_id=="binding_shelter":
  scenery.block(shelter,Vector3(-.15,.36,-.16),Vector3(.103,.25,.112),Color("98715d")).name="PaperChimney"
  scenery.block(shelter,Vector3(-.15,.492,-.16),Vector3(.132,.026,.139),Color("6d5148"))
  scenery.block(shelter,Vector3(-.15,.04,.20),Vector3(.155,.058,.141),Color("9a7655"))
  scenery.cylinder(shelter,Vector3(-.15,.124,.20),.110,.038,Color("a7683f"),.029).name="TonicBottle"
  scenery.cylinder(shelter,Vector3(-.15,.184,.20),.025,.020,Color("e8c68d"))
 elif site_id=="fold_shelter":
  scenery.cylinder(shelter,Vector3(.12,.041,.24),.046,.074,Color("736653"),.080).name="WaterCup"
  scenery.cylinder(shelter,Vector3(.12,.066,.24),.006,.065,Color("a4bac4"))
  scenery.block(shelter,Vector3(-.13,.035,.25),Vector3(.139,.036,.083),Color("e8d6ac")).name="FoldedCloth"
 return shelter

static func binding_and_trim(scenery,parent: Node3D,size: Vector2,center: Vector3):
 var upper=-.80;var lower=size.y-.20
 for z in [upper,lower]:
  scenery.block(parent,Vector3(center.x,.016,z),Vector3(size.x,.016,.033),GOLD)
  var headband=Node3D.new();headband.name="ExposedBinding";parent.add_child(headband,true)
  headband.position=Vector3(center.x,-.042,z+signf(z-center.z)*.31)
  scenery.block(headband,Vector3.DOWN*.079,Vector3(1.13,.26,.32),Color("663246"))
  for index in 8:
   var thread=scenery.block(headband,Vector3((index-3.5)*.126,.054,0),Vector3(.057,.045,.337),Color("ddb780" if index%2==0 else "a66050"))
   thread.rotation.y=.24
 for x in [-.81,size.x-.19]:
  scenery.block(parent,Vector3(x,.01,center.z),Vector3(.032,.018,size.y),GOLD)
  for z in [upper,lower]:
   var corner=Node3D.new();corner.name="GildedCorner";parent.add_child(corner,true);corner.position=Vector3(x,.022,z)
   var leaf=scenery.block(corner,Vector3.ZERO,Vector3(.27,.016,.27),ROAD)
   leaf.rotation.y=PI*.25
   scenery.cylinder(corner,Vector3.ZERO,.029,.090,GOLD)
 var ribbon=SurfaceTool.new();ribbon.begin(Mesh.PRIMITIVE_TRIANGLES)
 var start=Vector3(center.x-.34,-.08,lower-.11)
 var bend=Vector3(center.x-.52,-.48,lower+.84)
 var end=Vector3(center.x-.28,-.76,lower+1.99)
 var lip=Vector3.RIGHT*.18
 var ribbon_red=Color("9b3a4a")
 triangle(ribbon,start-lip,start+lip,bend-lip,ribbon_red)
 triangle(ribbon,start+lip,bend+lip,bend-lip,ribbon_red)
 triangle(ribbon,bend-lip,bend+lip,end+lip,ribbon_red.darkened(.12))
 triangle(ribbon,bend-lip,end+lip,end-lip,ribbon_red.darkened(.12))
 triangle(ribbon,end-lip,end+lip,end+Vector3(0,-.007,.31),ribbon_red.darkened(.17))
 ink_mesh(scenery,parent,ribbon,"RibbonMarker")
 inkwell(scenery,parent,Vector3(.78,-.35,lower+1.36),1.33)

static func quad(mesh: SurfaceTool,center: Vector3,extent: Vector2,tint: Color):
 var a=center+Vector3(-extent.x,0,-extent.y)
 var b=center+Vector3(extent.x,0,-extent.y)
 var c=center+Vector3(extent.x,0,extent.y)
 var d=center+Vector3(-extent.x,0,extent.y)
 triangle(mesh,a,b,c,tint);triangle(mesh,a,c,d,tint)

static func triangle(mesh: SurfaceTool,a: Vector3,b: Vector3,c: Vector3,tint: Color):
 for point in [a,b,c]:mesh.set_color(tint);mesh.add_vertex(point)

static func ink_mesh(scenery,parent: Node3D,mesh: SurfaceTool,id: String,material: Material=null):
 var shape=mesh.commit()
 if shape==null or shape.get_surface_count()==0:return
 if material==null:
  var ink=StandardMaterial3D.new()
  ink.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  ink.cull_mode=BaseMaterial3D.CULL_DISABLED
  ink.vertex_color_use_as_albedo=true;ink.vertex_color_is_srgb=true
  material=ink
 scenery.mesh(parent,shape,Vector3.ZERO,Vector3.ONE,material).name=id

static func unfold_paper_runner(scenery,parent: Node3D,point: Vector3,runner: Node3D) -> Dictionary:
 var fold=Node3D.new()
 fold.name="PaperRunnerFold";parent.add_child(fold);fold.position=point+Vector3.UP*.034
 var stock=StandardMaterial3D.new()
 stock.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 stock.cull_mode=BaseMaterial3D.CULL_DISABLED
 stock.vertex_color_use_as_albedo=true;stock.vertex_color_is_srgb=true
 stock.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 var hinges: Array[Node3D]=[]
 for index in 4:
  var edge=Node3D.new()
  fold.add_child(edge);edge.rotation.y=index*PI*.5
  var hinge=Node3D.new()
  edge.add_child(hinge);hinge.position.z=.44;hinges.append(hinge)
  var leaf=SurfaceTool.new();leaf.begin(Mesh.PRIMITIVE_TRIANGLES)
  var tint=Color("fff0bd" if index%2==0 else "e4bc7c")
  triangle(leaf,Vector3(-.44,0,0),Vector3(0,0,-.44),Vector3(.44,0,0),tint)
  # A printed border and two lines move with the paper as it curls off the page.
  quad(leaf,Vector3(0,.009,-.037),Vector2(.37,.009),Color("a95742"))
  quad(leaf,Vector3(0,.009,-.119),Vector2(.21,.009),Color("ab8c65"))
  quad(leaf,Vector3(.027,.009,-.166),Vector2(.155,.007),Color("ab8c65"))
  ink_mesh(scenery,hinge,leaf,"PrintedLeaf",stock)
 runner.scale=Vector3(.47,.17,.47)
 runner.hide()
 var motion=fold.create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
 motion.tween_interval(.07)
 for index in hinges.size():
  motion.parallel().tween_property(hinges[index],"rotation:x",1.49,.22).set_delay(.07+index*.025)
 motion.tween_callback(runner.show)
 motion.tween_property(runner,"scale",Vector3.ONE,.34).set_ease(Tween.EASE_OUT)
 for hinge in hinges:
  motion.parallel().tween_property(hinge,"rotation:x",-.065,.32).set_ease(Tween.EASE_OUT)
 motion.parallel().tween_property(stock,"albedo_color:a",0.0,.21).set_delay(.13)
 return {"node":fold,"motion":motion}

static func tear_paper_runner(scenery,parent: Node3D,sprite: Sprite3D,view: Basis) -> Dictionary:
 # A billboard's culling bounds cover every viewing angle. Use its drawn rectangle.
 var rect=sprite.get_item_rect()
 var pixels=Vector2(sprite.scale.x,sprite.scale.y)*sprite.pixel_size
 var size=rect.size*pixels
 var center=rect.get_center()*pixels
 var tear=Node3D.new()
 tear.name="PaperRunnerTear";parent.add_child(tear)
 tear.global_transform=Transform3D(view,sprite.global_position+view*Vector3(center.x,center.y,0))
 var stock=StandardMaterial3D.new()
 stock.albedo_texture=sprite.texture
 stock.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 stock.cull_mode=BaseMaterial3D.CULL_DISABLED
 stock.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
 stock.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 stock.no_depth_test=true;stock.render_priority=3
 var seam=[Vector2(.46,0),Vector2(.53,.20),Vector2(.40,.36),Vector2(.56,.59),Vector2(.47,.76),Vector2(.54,1)]
 var motion=tear.create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD)
 for side in [-1.0,1.0]:
  var pivot=Vector2(side*.22,0)
  var edge=0.0 if side<0 else 1.0
  var mesh=SurfaceTool.new();mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
  for index in seam.size()-1:
   var upper: Vector2=seam[index];var lower: Vector2=seam[index+1]
   var outer_top=Vector2(edge,upper.y);var outer_bottom=Vector2(edge,lower.y)
   for uv in [outer_top,upper,lower,outer_top,lower,outer_bottom]:
    mesh.set_uv(Vector2(1.0-uv.x if sprite.flip_h else uv.x,uv.y))
    var point=(Vector2(uv.x,1.0-uv.y)-Vector2(.5,.5)-pivot)*size
    mesh.add_vertex(Vector3(point.x,point.y,0))
  var scrap=scenery.mesh(tear,mesh.commit(),Vector3(pivot.x*size.x,0,0),Vector3.ONE,stock)
  scrap.name="LeftScrap" if side<0 else "RightScrap"
  scrap.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  var drift=scrap.position+Vector3(side*.29,-.34,-.12)
  motion.tween_property(scrap,"position:x",drift.x,.41).set_ease(Tween.EASE_OUT)
  motion.tween_property(scrap,"position:y",drift.y,.41).set_ease(Tween.EASE_IN)
  motion.tween_property(scrap,"position:z",drift.z,.41)
  motion.tween_property(scrap,"rotation",Vector3(side*.71,side*.66,-side*.59),.41).set_ease(Tween.EASE_OUT)
 motion.tween_property(stock,"albedo_color:a",0.0,.26).set_delay(.15)
 return {"node":tear,"motion":motion}

static func paper_wall(mesh: SurfaceTool,at: Vector3,tint: Color,printed=false):
 var a=at+Vector3(-.45,0,.28);var b=at+Vector3(.45,0,.28)
 var up=Vector3(0,.41,-.16)
 var fold=(a+b)*.5
 var crest=fold+Vector3(0,.445,.045)
 wall_face(mesh,a,a+up,fold,crest,tint.lightened(.09),printed)
 wall_face(mesh,fold,crest,b,b+up,tint.darkened(.09),printed)

static func wall_face(mesh: SurfaceTool,left: Vector3,upper_left: Vector3,right: Vector3,upper_right: Vector3,tint: Color,printed: bool):
 var backing=Vector3(0,0,-.019)
 if printed:
  wall_print_face(mesh,left,upper_left,right,upper_right,tint)
  wall_print_face(mesh,left+backing,upper_left+backing,right+backing,upper_right+backing,tint.darkened(.08))
  mesh.set_uv(Vector2(-1,-1))
 else:
  triangle(mesh,left,upper_left,upper_right,tint)
  triangle(mesh,left,upper_right,right,tint)
 var stock=tint.lerp(Color("dbbf9f"),.60)
 triangle(mesh,upper_left,upper_left+backing,upper_right+backing,stock)
 triangle(mesh,upper_left,upper_right+backing,upper_right,stock)

static func wall_print_face(mesh: SurfaceTool,left: Vector3,upper_left: Vector3,right: Vector3,upper_right: Vector3,tint: Color):
 var points=[left,upper_left,upper_right,right]
 var coordinates=[Vector2.ZERO,Vector2.DOWN,Vector2.ONE,Vector2.RIGHT]
 for index in [0,1,2,0,2,3]:
  mesh.set_uv(coordinates[index])
  mesh.set_color(tint)
  mesh.add_vertex(points[index])

static func moth_impressions(scenery,paper: Node3D):
 var ink=SurfaceTool.new();ink.begin(Mesh.PRIMITIVE_TRIANGLES)
 var wing=[Vector2.ZERO,Vector2(.8,.54),Vector2(1,.4),Vector2(.7,.06),
  Vector2(.68,-.21),Vector2(.45,-.4)]
 for index in 5:
  var tint=Color("d7ac91").lerp(Color("643c55"),float(index)/4.0)
  var at=Vector2(-.32+.157*index,.24+.25*sin(float(index)*PI/4.0))
  var size=.043+index*.009
  var turn=-.3+index*.14
  for face in [-1.0,1.0]:
   for side in [-1.0,1.0]:
    var points=PackedVector3Array()
    for point in wing:
     var mark=at+(point*Vector2(side,1)).rotated(turn)*size
     points.append(Vector3(mark.x,mark.y,face*.020))
    for point in range(1,points.size()-1):
     triangle(ink,points[0],points[point],points[point+1],tint)
 ink_mesh(scenery,paper,ink,"MothImpressions")

static func paper_door(scenery,parent: Node3D,site: Dictionary,opened: bool,can_draw: bool):
 var tile=Winch.point(site.opens_tile)
 var step=tile-Winch.point(site.position)
 var door=Node3D.new();door.name="PaperDoor_"+site.id;parent.add_child(door)
 door.position=Vector3(tile.x,.019,tile.y)
 door.rotation.y=atan2(step.x,step.y)-.30
 door.set_meta("draw_from",Winch.point(site.position))
 door.set_meta("scouting_tile",tile)
 build_door_leaf(scenery,door,opened,can_draw,site.id=="compositor_door")
 if can_draw and not opened:
  var approaches=[Winch.point(site.position)]
  if site.get(Winch.TWO_SIDED_DOOR,false):approaches.append(Winch.door_end(site))
  for approach in approaches:
   var well=inkwell(scenery,parent,Vector3(approach.x-.27,.024,approach.y-.21),.55)
   well.set_meta("scouting_tile",approach)

static func build_door_leaf(scenery,door: Node3D,opened: bool,can_draw: bool,moths: bool):
 var paper=Node3D.new();paper.name="PaperFold";door.add_child(paper);paper.rotation.x=DOOR_LEAN
 var panel=scenery.block(paper,Vector3(0,.34,0),Vector3(.87,.68,.035),Color("a9868e"))
 panel.name="PaperLeaf"
 for side in [-1.0,1.0]:
  scenery.block(paper,Vector3(side*.427,.34,0),Vector3(.024,.68,.051),Color("b49797"))
 if can_draw or opened:
  var stencil=Node3D.new();stencil.name="DoorOutline";paper.add_child(stencil)
  var ink=scenery.material(GOLD_INK.darkened(.12))
  for x in [-.27,.27]:
   scenery.block(stencil,Vector3(x,.175,0),Vector3(.026,.35,.059),ink.albedo_color)
  var cap=scenery.arch_span(stencil,Vector3(0,.35,0),.27,.024,.058)
  cap.material_override=ink
  if opened:
   paper.rotation.x=-PI*.5
   scenery.block(door,Vector3(0,.014,-.31),Vector3(.88,.023,.35),Color("b78367"))
 if moths:moth_impressions(scenery,paper)

static func nearby_door(game,midpoint: Vector2,axis: Vector2) -> Dictionary:
 var result={}
 var radius_squared=14.5
 var level=game.info()
 for site in level.get("site_scenes",[]):
  if not Winch.paper_door(level,site):continue
  var tile=Winch.point(site.opens_tile)
  var offset=Vector2(tile)-midpoint
  var distance=offset.length_squared()
  if distance>radius_squared or not game.Fog.known(game,tile):continue
  radius_squared=distance
  var lateral=offset.dot(axis)
  var side=-1.0 if lateral<0.0 else 1.0
  result={"id":site.id,"x":clampf(absf(lateral)*2.4,3.0,8.1)*side,
   "opened":game.terrain(tile)!="#","can_draw":game.trials.flags.engineering}
 return result

static func arena_door(scenery,parent: Node3D,at: Vector3,look: Dictionary):
 var door=Node3D.new();door.name="ArenaPaperDoor_"+look.id;parent.add_child(door)
 door.position=at;door.scale=Vector3.ONE*4.55
 door.rotation.y=.27 if look.x<0.0 else -.22
 build_door_leaf(scenery,door,look.opened,look.can_draw,look.id=="compositor_door")
 var wall=SurfaceTool.new();wall.begin(Mesh.PRIMITIVE_TRIANGLES)
 paper_wall(wall,Vector3(-.91,0,-.11),Color("866378"),true)
 paper_wall(wall,Vector3(.91,0,-.11),Color("a27b89"),true)
 var print_material=ShaderMaterial.new();print_material.shader=PrintedFold
 ink_mesh(scenery,door,wall,"FoldedSides",print_material)

static func draw_door(scenery,parent: Node3D,site: Dictionary,sound: Callable,skip_requested: Callable):
 var door=parent.get_node_or_null("PaperDoor_"+site.id)
 if door==null:return
 var paper=door.get_node("PaperFold")
 var stencil=paper.get_node("DoorOutline")
 var brush=drawing_brush(scenery,door)
 var well=Winch.point(site.position)
 var face=-.032 if well==door.get_meta("draw_from") else .032
 brush.position=door.to_local(parent.to_global(Vector3(well.x,.17,well.y)))
 var trace=Node3D.new();paper.add_child(trace)
 var points=[Vector3(-.27,.012,face)]
 for segment in 13:
  var angle=PI*(1.0-float(segment)/12)
  points.append(Vector3(cos(angle)*.27,.35+sin(angle)*.27,face))
 points.append(Vector3(.27,.012,face))
 stencil.visible=false;paper.rotation.x=DOOR_LEAN
 var animation=door.create_tween()
 animation.tween_property(brush,"position",paper.transform*points[0],.20)
 for index in range(1,points.size()):
  var from: Vector3=points[index-1];var tip: Vector3=points[index]
  var line=Node3D.new();trace.add_child(line);line.position=from
  line.quaternion=Quaternion(Vector3.UP,(tip-from).normalized())
  var length=from.distance_to(tip)
  scenery.block(line,Vector3.UP*length*.5,Vector3(.026,length+.008,.012),GOLD_INK)
  line.scale.y=.001
  var duration=length*.63
  animation.tween_property(line,"scale:y",1.0,duration)
  animation.parallel().tween_property(brush,"position",paper.transform*tip,duration)
 animation.tween_callback(stencil.show)
 animation.tween_callback(trace.hide)
 animation.tween_callback(sound)
 animation.tween_property(brush,"position:y",.85,.22)
 animation.parallel().tween_property(paper,"rotation:x",-PI*.5,.40).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
 while animation.is_running():
  if skip_requested.call():
   animation.kill()
   break
  await parent.get_tree().process_frame
 paper.rotation.x=-PI*.5;stencil.visible=true
 paper.remove_child(trace);trace.queue_free()
 door.remove_child(brush);brush.queue_free()

static func has_clasp(level: Dictionary) -> bool:
 return level.get("objective","")=="boss" and level.get("site_scenes",[]).any(func(site):
  return site.get("id","")=="clasp_well")

static func clasp(scenery,parent: Node3D,at: Vector3,extent: float) -> Node3D:
 var fixture=Node3D.new();fixture.name="BinderClasp";parent.add_child(fixture)
 fixture.position=at;fixture.scale=Vector3.ONE*extent
 var leather=Color("6c374b")
 var lining=Color("452b42")
 var patina=Color("806450")
 var brass=Color("c39a60")
 var edge=Color("f1cb81")
 var mounting=scenery.block(fixture,Vector3(0,.368,-.43),Vector3(1.52,.16,2.18),lining)
 mounting.name="RaisedCoverBoard";mounting.rotation.x=.42
 scenery.block(fixture,Vector3(0,.431,-.45),Vector3(1.43,.11,2.12),leather.darkened(.19)).rotation.x=.42
 var strap_base=Node3D.new();strap_base.name="ClaspAssembly";fixture.add_child(strap_base)
 strap_base.position=Vector3(0,.347,-.013);strap_base.rotation.x=.42
 scenery.block(strap_base,Vector3(0,.039,-.63),Vector3(.96,.10,2.08),lining).name="CoverStrapLining"
 scenery.block(strap_base,Vector3(0,.081,-.61),Vector3(.87,.096,2.02),leather).name="OxbloodLeather"
 for side in [-1,1]:
  scenery.block(strap_base,Vector3(side*.39,.132,-.63),Vector3(.029,.012,1.88),leather.lightened(.20))
  for stitch in 13:
   var tack=scenery.block(strap_base,Vector3(side*.365,.134,-1.48+stitch*.138),Vector3(.063,.009,.021),Color("b39476"))
   tack.rotation.y=side*.39
 var hinge=scenery.cylinder(strap_base,Vector3(0,.234,-.28),1.17,.116,patina)
 hinge.name="ClaspHinge";hinge.rotation.z=PI*.5
 for side in [-1,1]:
  var pin=scenery.cylinder(strap_base,Vector3(side*.553,.234,-.28),.082,.142,brass)
  pin.rotation.z=PI*.5
 var catch=scenery.block(strap_base,Vector3(0,.129,.575),Vector3(1.03,.19,.53),patina)
 catch.name="BrassCatch"
 scenery.block(strap_base,Vector3(0,.229,.622),Vector3(.98,.054,.36),brass)
 scenery.block(strap_base,Vector3(0,.269,.518),Vector3(.99,.039,.046),edge)
 for side in [-1,1]:
  scenery.cylinder(strap_base,Vector3(side*.376,.269,.617),.056,.065,edge)
 var tongue=Node3D.new();tongue.name="EngravedTongue";strap_base.add_child(tongue)
 tongue.position=Vector3(0,.275,-.24);tongue.rotation.x=CLASP_CLOSED
 tongue.set_meta("dynamic",true)
 var body=scenery.block(tongue,Vector3(0,.11,.341),Vector3(.95,.26,.75),patina)
 body.name="CastBrass"
 scenery.block(tongue,Vector3(0,.261,.347),Vector3(.83,.059,.666),brass)
 for side in [-1,1]:
  scenery.block(tongue,Vector3(side*.401,.293,.342),Vector3(.033,.016,.585),edge)
  var rivet=scenery.cylinder(tongue,Vector3(side*.317,.31,.114),.041,.052,edge)
  rivet.name="DomedRivet"
 var engraving=SurfaceTool.new();engraving.begin(Mesh.PRIMITIVE_TRIANGLES)
 var motif=Vector3(0,.294,.382)
 var north=motif+Vector3(0,0,-.174)
 var south=motif+Vector3(0,0,.174)
 var west=motif+Vector3(-.231,0,0)
 var east=motif+Vector3(.231,0,0)
 triangle(engraving,north,east,south,edge)
 triangle(engraving,north,south,west,brass.darkened(.31))
 quad(engraving,motif+Vector3.UP*.002,Vector2(.048,.053),lining)
 for side in [-1,1]:
  var bud=motif+Vector3(side*.30,0,0)
  triangle(engraving,bud+Vector3(0,0,-.070),bud+Vector3(side*.027,0,.047),bud+Vector3(-side*.051,0,.039),edge)
 ink_mesh(scenery,tongue,engraving,"StampedBookbinderMark")
 clasp_pages(scenery,fixture)
 return fixture

static func clasp_pages(scenery,fixture: Node3D):
 var pages=Node3D.new();pages.name="ClaspPages";pages.set_meta("dynamic",true);fixture.add_child(pages)
 for index in 3:
  var slip=Node3D.new();slip.name="PaperSlip%d"%index;pages.add_child(slip)
  var paper=SurfaceTool.new();paper.begin(Mesh.PRIMITIVE_TRIANGLES)
  var width=.095+index*.02
  var tip=.32+index*.043
  var ivory=Color("f3d8ac").darkened(index*.047)
  var left=Vector3(-width,0,-.27);var right=Vector3(width,0,-.25)
  var edge_left=Vector3(-width,.027,.17);var edge_right=Vector3(width,.024,.145)
  triangle(paper,left,right,edge_right,ivory);triangle(paper,left,edge_right,edge_left,ivory)
  var curl=Vector3(-width+.025,.105,tip)
  triangle(paper,edge_left,edge_right,curl,ivory.lightened(.18))
  triangle(paper,edge_right,Vector3(width-.026,.077,tip-.018),curl,ivory.lightened(.11))
  for row in 4:
   var z=-.18+row*.075
   var y=lerpf(.003,.029,(z+.27)/.44)
   quad(paper,Vector3(-.009,y,z),Vector2(width*(.68-.10*((index+row)%3)),.010),INK.lightened(.23))
  ink_mesh(scenery,slip,paper,"WrittenNames")
 place_clasp_pages(0.0,pages)

static func place_clasp_pages(progress: float,pages: Node3D):
 pages.set_meta("opening",progress)
 for index in pages.get_child_count():
  var slip=pages.get_child(index) as Node3D
  var side=float(index-1)
  var start=Vector3(side*.24,.392-index*.019,.19+index*.079)
  var finish=Vector3(side*(.74+index*.09),.041,1.05+(.30 if index==1 else 0.0))
  var slide=smoothstep(index*.085,1.0,progress)
  var lift=sin(PI*slide)
  slip.position=start.lerp(finish,slide)+Vector3.UP*(.39+index*.06)*lift
  slip.rotation=Vector3(lerpf(.21,.015,slide)-lift*.60,lerpf(side*.26,side*.83+.27,slide),side*lift*.39)

static func set_clasp_open(parent: Node3D,opened: bool,duration=0.0) -> Tween:
 var fastener=parent.find_child("BinderClasp",true,false)
 if fastener==null:return null
 var tongue=fastener.get_node("ClaspAssembly/EngravedTongue")
 var pages=fastener.get_node("ClaspPages")
 var angle=CLASP_OPEN if opened else CLASP_CLOSED
 var release=1.0 if opened else 0.0
 if duration<=0.0:
  tongue.rotation.x=angle
  place_clasp_pages(release,pages)
  return null
 var motion=tongue.create_tween()
 motion.tween_property(tongue,"rotation:x",angle,duration).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
 motion.parallel().tween_method(place_clasp_pages.bind(pages),float(pages.get_meta("opening")),release,duration)
 return motion

static func keep(scenery,parent: Node3D,at: Vector3,extent: float):
 var root=Node3D.new();root.name="FoldedKeep";parent.add_child(root)
 root.position=at;root.scale=Vector3.ONE*extent
 var paper=Color("bf8d73")
 scenery.block(root,Vector3(0,.66,0),Vector3(1.53,1.32,.42),paper)
 scenery.block(root,Vector3(0,.23,.241),Vector3(.40,.46,.065),INK)
 var crown=SurfaceTool.new();crown.begin(Mesh.PRIMITIVE_TRIANGLES)
 var spring=Vector3(0,.46,.281)
 for index in 16:
  var start=float(index)*PI/16
  var finish=float(index+1)*PI/16
  triangle(crown,spring,spring+Vector3(cos(start),sin(start),0)*.20,spring+Vector3(cos(finish),sin(finish),0)*.20,INK)
 var arch=scenery.arch_span(root,spring,.20,.047,.035)
 arch.material_override=scenery.material(Color("e7c695"));arch.name="GildedDoorArch"
 for x in [-.24,.24]:
  scenery.block(root,Vector3(x,.23,.279),Vector3(.045,.46,.040),Color("e7c695"))
 var roof=Color("6c5365")
 for x in [-.60,0.0,.60]:
  var height=1.52 if x==0.0 else 1.22
  scenery.block(root,Vector3(x,height-.42,-.02),Vector3(.40,.84,.53),paper.lightened(.14))
  scenery.block(root,Vector3(x,height-.28,.28),Vector3(.068,.18,.02),INK)
  var ridge=Vector3(x,height+.24,-.03)
  var east=Vector3(x+.25,height,.32)
  var west=Vector3(x-.25,height,.32)
  var back=Vector3(x,height,-.34)
  triangle(crown,west,ridge,east,roof)
  triangle(crown,east,ridge,back,roof.darkened(.17))
  triangle(crown,back,ridge,west,roof.lightened(.10))
  scenery.block(root,Vector3(x,height+.006,.295),Vector3(.49,.026,.045),GOLD)
 ink_mesh(scenery,root,crown,"FoldedRoofAndDoor")
 scenery.block(root,Vector3(.23,1.63,.02),Vector3(.045,.42,.045),Color("a98360"))
 scenery.block(root,Vector3(.37,1.78,.028),Vector3(.26,.14,.034),ROAD)

static func inkwell(scenery,parent: Node3D,at: Vector3,extent: float,pigment=ROAD) -> Node3D:
 var root=Node3D.new();root.name="InkWell";parent.add_child(root,true)
 root.position=at;root.scale=Vector3.ONE*extent
 scenery.cylinder(root,Vector3(0,.09,0),.18,.21,Color("655160"),.24)
 scenery.cylinder(root,Vector3(0,.183,0),.028,.23,GOLD)
 scenery.cylinder(root,Vector3(0,.200,0),.014,.182,pigment)
 scenery.timber_span(root,Vector3(.08,.20,.04),Vector3(-.35,.67,-.05),Vector2(.037,.037),scenery.material(Color("daba86")))
 return root

static func marginal_lantern(scenery,parent: Node3D,at: Vector3,opened: bool) -> Node3D:
 var root=Node3D.new();root.name="MarginalLantern";parent.add_child(root,true);root.position=at
 var timber=Color("694a43")
 scenery.block(root,Vector3(0,.34,0),Vector3(.065,.68,.066),timber)
 scenery.block(root,Vector3(-.065,.72,0),Vector3(.207,.053,.079),timber)
 var box=Node3D.new();box.name="PaperHouse";root.add_child(box);box.position=Vector3(-.12,.56,.045)
 var paper=StandardMaterial3D.new()
 paper.albedo_color=LAMP_GOLD if opened else LAMP_PAPER
 paper.roughness=1.0
 paper.emission_enabled=true;paper.emission=Color("ffad61")
 paper.emission_energy_multiplier=.85 if opened else 0.0
 scenery.block(box,Vector3.ZERO,Vector3(.238,.238,.172),paper).name="LanternPaper"
 for y in [-.132,.132]:scenery.block(box,Vector3(0,y,0),Vector3(.288,.034,.204),GOLD)
 scenery.cylinder(box,Vector3(0,.175,0),.067,.157,Color("69525f"),.068)
 for side in [-1,1]:
  var hinge=Node3D.new();hinge.name="LeftShutter" if side<0 else "RightShutter"
  box.add_child(hinge);hinge.position=Vector3(side*.129,0,.106)
  hinge.rotation.y=side*SHUTTER_ANGLE if opened else 0.0
  scenery.block(hinge,Vector3(-side*.061,0,0),Vector3(.122,.24,.022),Color("844d4a"))
  scenery.block(hinge,Vector3(-side*.061,-.062,.013),Vector3(.116,.014,.012),GOLD)
 var glow=OmniLight3D.new();glow.name="LanternGlow";box.add_child(glow)
 glow.position=Vector3(0,.03,.16);glow.light_color=Color("ffd08b")
 glow.omni_range=1.5;glow.light_energy=.56 if opened else 0.0
 return root

static func signal_lamp(parent: Node3D,point: Vector2i) -> Node3D:
 for fixture in parent.get_children():
  if fixture.get_meta("scouting_tile",Vector2i(-1,-1))==point and fixture.has_node("PaperHouse"):
   return fixture
 return null

static func open_signal_lamp(lamp: Node3D) -> Tween:
 var box=lamp.get_node("PaperHouse")
 var paper=box.get_node("LanternPaper").material_override
 var motion=lamp.create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
 motion.tween_property(box.get_node("LeftShutter"),"rotation:y",-SHUTTER_ANGLE,.42)
 motion.tween_property(box.get_node("RightShutter"),"rotation:y",SHUTTER_ANGLE,.42)
 motion.tween_property(paper,"albedo_color",LAMP_GOLD,.34).set_delay(.08)
 motion.tween_property(paper,"emission_energy_multiplier",.85,.34).set_delay(.08)
 motion.tween_property(box.get_node("LanternGlow"),"light_energy",.56,.34).set_delay(.08)
 return motion

static func road_marks(site: Dictionary,span: Array[Vector2i],index: int) -> Array[Vector2]:
 var tile=span[index]
 var previous=Winch.point(site.position) if index==0 else span[index-1]
 var next=Winch.far_bank(site) if index==span.size()-1 else span[index+1]
 var start=Vector2(previous-tile)*.5
 var finish=Vector2(next-tile)*.5
 if start==-finish:return [start,finish]
 return [start,Vector2.ZERO,finish]

static func road_pigment(site: Dictionary) -> Color:
 var default_color=SHARED_ROAD if site.floodgate.has("ink_supply") else ROAD
 return Winch.INK_PIGMENTS.get(site.floodgate.get("ink_pigment",""),default_color)

static func blot_stain(scenery,parent: Node3D,game,site: Dictionary,tile: Vector2i,bank: Vector2i,end: String):
 if game.terrain(tile)!="~":return
 var toward_bank=Vector2(bank-tile).normalized()
 var side=toward_bank.orthogonal()
 var shore=Vector2(tile)+toward_bank*.45
 var pigment=Color("9b8183").lerp(road_pigment(site),.30)
 var stroke=SurfaceTool.new();stroke.begin(Mesh.PRIMITIVE_TRIANGLES)
 for index in 5:
  var base=shore+side*(index-2)*.079
  var tip=base-toward_bank*(.13+.040*((index*2)%4))+side*.018
  var left=base-side*.022
  var right=base+side*.024
  triangle(stroke,Vector3(left.x,.014,left.y),Vector3(right.x,.014,right.y),Vector3(tip.x,.014,tip.y),pigment.darkened(absf(index-2)*.05))
 var label="InkStain_%s_%s"%[site.id,end]
 ink_mesh(scenery,parent,stroke,label)
 var stain=parent.get_node(label)
 stain.set_meta("scouting_tile",tile)
 if site.has(Winch.DISCOVER_FROM):stain.set_meta("ink_clue",site[Winch.DISCOVER_FROM])

static func arena_crossing(game,defender: Vector2i,attacker: Vector2i) -> Dictionary:
 var crossing=ink_road_at(game,defender)
 return ink_road_at(game,attacker) if crossing.is_empty() else crossing

static func ink_road_at(game,tile: Vector2i) -> Dictionary:
 if game.terrain(tile)!="=":return {}
 var sites=game.info().get("site_scenes",[])
 for site in sites:
  if not site.has("floodgate") or not Winch.deck_open(game.chapter,site,game.story_seen) or not Winch.spans_tile(site,tile):continue
  var gilded=int(site.floodgate.get("light_radius",0))>0 and not Winch.ink_pressed(game.chapter,site,game.story_seen)
  var deadline=int(game.bank_light_deadlines.get(site.id,0))
  return {"id":site.id,"pigment":road_pigment(site),"sheltered":site.floodgate.get("sheltered",false),
   "gilded":gilded,"lit":gilded and (deadline==0 or game.turn<deadline)}
 var crossing=game.Outcomes.promised_bridge_at(game.info(),game.story_seen,tile)
 if not crossing.is_empty():
  return {"id":crossing.token,"pigment":ROAD,"gilded":true,"promised":true,"name":crossing.get("name","")}
 return {}

static func ink_footfall(parent: Node3D,point: Vector3,direction: Vector3,pigment: Color,size: float,lift=.021):
 if footfall_plane==null:
  footfall_plane=PlaneMesh.new();footfall_plane.size=Vector2(1.0,.87)
 var ink=ShaderMaterial.new();ink.shader=Footfall;ink.render_priority=2;ink.set_shader_parameter("pigment",pigment)
 var ripple=MeshInstance3D.new();ripple.name="InkFootfall";ripple.mesh=footfall_plane;ripple.material_override=ink
 ripple.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 parent.add_child(ripple,true)
 ripple.global_position=point+Vector3.UP*lift
 ripple.global_rotation.y=atan2(direction.x,direction.z)
 ripple.scale=Vector3.ONE*size
 var fade=ripple.create_tween()
 fade.tween_method(func(amount: float):ink.set_shader_parameter("spread",amount),0.0,1.0,INK_FOOTFALL_TIME)
 fade.tween_callback(ripple.queue_free)

static func ink_inscription(parent: Node3D,text: String,point: Vector3,width: float,heading=0.0):
 if text.is_empty():return
 var label=Label3D.new();label.name="InkInscription"
 label.text=text;label.font=Lettering.reading_font()
 label.font_size=42;label.outline_size=0
 var line=label.font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,label.font_size)
 label.pixel_size=minf(width/maxf(1.0,line.x),width*.008)
 label.modulate=GOLD_INK;label.double_sided=false
 label.position=point;label.rotation=Vector3(-PI*.5,heading,0)
 parent.add_child(label)

static func ink_path(scenery,parent: Node3D,tile: Vector2i,marks: Array[Vector2],gilded: bool,pigment=ROAD,sheltered=false):
 var holder=Node3D.new();holder.name=ink_name(tile);parent.add_child(holder)
 holder.position=Vector3(tile.x,0,tile.y)
 for index in marks.size()-1:
  var start=marks[index];var step=marks[index+1]-start
  var stroke=Node3D.new();stroke.name="Stroke" if index==0 else "TurnStroke";holder.add_child(stroke)
  stroke.position=Vector3(start.x,index*.001,start.y)
  stroke.rotation.y=-step.angle()
  stroke.set_meta("length",step.length())
  paint_strip(scenery,stroke,tile,step.length(),gilded,pigment)
  if sheltered:
   var folds=SurfaceTool.new();folds.begin(Mesh.PRIMITIVE_TRIANGLES)
   for side in [-1,1]:
    var edge=Vector3(.025,Surface.BRIDGE_HEIGHT,side*.33)
    shelter_fold(folds,edge,step.length()-.05,.26,side,pigment)
   ink_mesh(scenery,stroke,folds,"PaperCover")

static func shelter_fold(folds: SurfaceTool,edge: Vector3,length: float,height: float,side: int,pigment: Color):
 var far=edge+Vector3.RIGHT*length
 var raised=Vector3(0,height,side*height*.12)
 var a=edge+raised*.38
 var b=edge.lerp(far,.34)+raised
 var c=edge.lerp(far,.78)+raised*.87
 var d=far+raised*.41
 var brace=Vector3(0,0,side*height*.44)
 triangle(folds,edge,a,b,pigment.lightened(.57))
 triangle(folds,edge,b,c,pigment.lightened(.39))
 triangle(folds,edge,c,far,pigment.lightened(.50))
 triangle(folds,far,c,d,pigment.lightened(.63))
 triangle(folds,edge+brace,b,c,pigment.darkened(.23))
 triangle(folds,edge+brace,c,far+brace,pigment.darkened(.14))

static func paint_strip(scenery,stroke: Node3D,tile: Vector2i,length: float,gilded: bool,pigment: Color):
 for index in 4:
  var shade=pigment.lightened(float((tile.x+tile.y+index)%5)*.045)
  scenery.block(stroke,Vector3((.125+.25*index)*length,Surface.BRIDGE_HEIGHT-.018,.018*(index-1)),Vector3(.26*length,.038,.72+(index%2)*.09),shade)
 for side in [-1,1]:
  var edging=scenery.block(stroke,Vector3(length*.5,Surface.BRIDGE_HEIGHT+.006,side*.31),Vector3(length,.011,.048 if gilded else .031),GOLD_INK if gilded else GOLD)
  if gilded:edging.name="GoldThread"
 if gilded:
  for x in [.25,.75]:
   var knot=scenery.block(stroke,Vector3(x*length,Surface.BRIDGE_HEIGHT+.008,0),Vector3(.15,.014,.15),GOLD_INK)
   knot.rotation.y=PI/4.0

static func ink_name(tile: Vector2i) -> String:
 return "InkRoad_%d_%d"%[tile.x,tile.y]

static func preview_crossing(parent: Node3D,site: Dictionary,elevation: Callable):
 preview_crossings(parent,[site],elevation)

static func preview_crossings(parent: Node3D,sites: Array,elevation: Callable):
 if sites.is_empty():return
 var stroke=SurfaceTool.new();stroke.begin(Mesh.PRIMITIVE_TRIANGLES)
 for site in sites:trace_crossing(stroke,site,elevation)
 finish_passage_preview(parent,stroke,"InkRoadPreview")

static func trace_crossing(stroke: SurfaceTool,site: Dictionary,elevation: Callable):
 var span=Winch.water_span(site)
 var edging=Color("bad9f0") if site.floodgate.get("sheltered",false) else Color("f3b785")
 for index in span.size():
  var tile=span[index]
  var point=Vector3(tile.x,float(elevation.call(tile))+.048,tile.y)
  var marks=road_marks(site,span,index)
  for segment in marks.size()-1:
   var origin=marks[segment];var step=marks[segment+1]-origin
   var along=Vector3(step.x,0,step.y)
   var across=Vector3(-step.y,0,step.x).normalized()
   var first=point+Vector3(origin.x,0,origin.y)
   for edge in [-.31,.31]:
    var rail=first+across*edge
    for dash in [.12,.62]:
     var start=rail+along*dash
     var end=start+along*.27
     Overlay.ribbon(stroke,start,end,.039,0,Color("684152"))
     Overlay.ribbon(stroke,start,end,.026,.003,edging)
   var crease=first+along*.45
   Overlay.ribbon(stroke,crease-across*.22,crease+across*.22,.016,.003,Color(.93,.66,.48,.56))
 preview_landing(stroke,Winch.far_bank(site),elevation)

static func preview_door(parent: Node3D,site: Dictionary,elevation: Callable):
 var well=Winch.point(site.position)
 var wall=Winch.point(site.opens_tile)
 var step=wall-well
 var landing=wall+step
 var stroke=SurfaceTool.new();stroke.begin(Mesh.PRIMITIVE_TRIANGLES)
 for tile in [well,wall,landing]:
  var center=Vector3(tile.x,float(elevation.call(tile))+.084,tile.y)
  var along=Vector3(step.x,0,step.y)
  var across=Vector3(-step.y,0,step.x)
  for flank in [-.28,.28]:
   var rail=center+across*flank
   for dash in [-.40,.08]:
    proof_mark(stroke,rail+along*dash,rail+along*(dash+.31))
 preview_landing(stroke,landing,elevation)
 finish_passage_preview(parent,stroke,"PaperPassagePreview")

static func preview_landing(stroke: SurfaceTool,tile: Vector2i,elevation: Callable):
 var center=Vector3(tile.x,float(elevation.call(tile))+.089,tile.y)
 for x in [-1.0,1.0]:
  for z in [-1.0,1.0]:
   var corner=center+Vector3(x*.43,0,z*.43)
   proof_mark(stroke,corner,corner-Vector3(x*.17,0,0))
   proof_mark(stroke,corner,corner-Vector3(0,0,z*.17))

static func proof_mark(stroke: SurfaceTool,start: Vector3,finish: Vector3):
 Overlay.ribbon(stroke,start,finish,.058,0,Color("684152"))
 Overlay.ribbon(stroke,start,finish,.032,.003,Color("ffe1b5"))

static func finish_passage_preview(parent: Node3D,stroke: SurfaceTool,label: String):
 var note=Overlay.finish(parent,stroke,label)
 var paint=note.material_override.duplicate() as StandardMaterial3D
 paint.render_priority=2
 note.material_override=paint

static func drawing_brush(scenery,parent: Node3D,pigment=ROAD) -> Node3D:
 var brush=Node3D.new();brush.name="DrawingBrush";parent.add_child(brush)
 var grip=Vector3(-.10,.23,0);var crown=Vector3(-.55,1.22,0)
 scenery.timber_span(brush,grip,crown,Vector2(.088,.088),scenery.material(Color("a25839"))).name="LacqueredHandle"
 scenery.timber_span(brush,grip.lerp(crown,.02),grip.lerp(crown,.20),Vector2(.115,.106),scenery.material(GOLD)).name="BrassFerrule"
 scenery.timber_span(brush,grip.lerp(crown,.88),crown,Vector2(.096,.096),scenery.material(GOLD)).name="EndBand"
 var bristles=SurfaceTool.new();bristles.begin(Mesh.PRIMITIVE_TRIANGLES)
 var tip_left=Vector3.ZERO+Vector3.FORWARD*.036
 var tip_right=Vector3.ZERO+Vector3.BACK*.036
 var shoulder_left=grip+Vector3(.035,.04,-.051)
 var shoulder_right=grip+Vector3(.035,.04,.051)
 var back=grip+Vector3(-.07,.04,0)
 triangle(bristles,tip_left,shoulder_left,shoulder_right,pigment)
 triangle(bristles,tip_left,shoulder_right,tip_right,pigment)
 triangle(bristles,tip_left,back,shoulder_left,pigment.darkened(.27))
 triangle(bristles,tip_right,shoulder_right,back,pigment.darkened(.15))
 ink_mesh(scenery,brush,bristles,"InkBristles")
 return brush

static func ink_strokes(parent: Node3D,site: Dictionary) -> Array[Node3D]:
 var strokes:Array[Node3D]=[]
 for tile in Winch.water_span(site):
  var holder=parent.get_node_or_null(ink_name(tile))
  if holder!=null:strokes.append_array(holder.get_children())
 return strokes

static func stroke_edge(stroke: Node3D,far: bool) -> Vector3:
 var start=stroke.get_parent().position+stroke.position
 return start+stroke.basis.x.normalized()*float(stroke.get_meta("length")) if far else start

static func wet_stroke(stroke: Node3D,pigment: Color) -> MeshInstance3D:
 var surface=SurfaceTool.new()
 surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 var length=float(stroke.get_meta("length"))
 var height=Surface.BRIDGE_HEIGHT+.019
 var highlight=Color(pigment.lightened(.70),.72)
 for track in [[.06,.87,-.21,.026],[.29,.98,-.08,.038],[.08,.72,.073,.024],[.31,.94,.22,.035]]:
  var start=Vector3(track[0]*length,height,track[2])
  var end=Vector3(track[1]*length,height,track[2]+.028)
  var middle=start.lerp(end,.59)-Vector3.FORWARD*.014
  Overlay.ribbon(surface,start,middle,track[3]*.56,0,Color(highlight,.48))
  Overlay.ribbon(surface,middle,end,track[3],0,highlight)
 return Overlay.finish(stroke,surface,"WetInk")

static func draw_crossing(scenery,parent: Node3D,site: Dictionary,sound: Callable=Callable(),skip_requested: Callable=Callable(),from_far=false):
 var strokes=ink_strokes(parent,site)
 if strokes.is_empty():return
 if from_far:strokes.reverse()
 var pigment=road_pigment(site)
 var brush=drawing_brush(scenery,parent,pigment)
 var bank=Winch.far_bank(site) if from_far else Winch.point(site.position)
 var turn=PI if from_far else 0.0
 var height=Vector3.UP*(Surface.BRIDGE_HEIGHT+.026)
 brush.position=Vector3(bank.x-.22,.51,bank.y-.20)
 brush.rotation.y=strokes[0].rotation.y+turn
 brush.scale=Vector3.ONE*.41
 var motion=parent.create_tween()
 var origins=strokes.map(func(stroke):return stroke.position)
 var highlights=strokes.map(func(stroke):return wet_stroke(stroke,pigment))
 var gloss=highlights[0].material_override.duplicate()
 for highlight in highlights:highlight.material_override=gloss
 var start=stroke_edge(strokes[0],from_far)+height
 motion.tween_property(brush,"position",start,.19).set_trans(Tween.TRANS_SINE)
 motion.parallel().tween_property(brush,"scale",Vector3.ONE,.19)
 for stroke in strokes:
  var origin=stroke.position
  var painted_edge=stroke_edge(stroke,not from_far)+height
  var length=float(stroke.get_meta("length"))
  var travel=stroke.basis.x.normalized()*length if from_far else Vector3.ZERO
  var duration=length*.21
  stroke.position=origin+travel
  stroke.scale.x=.001
  motion.tween_callback(brush.set_rotation.bind(stroke.rotation+Vector3.UP*turn))
  if sound.is_valid() and stroke.name=="Stroke":motion.tween_callback(sound)
  motion.tween_method(func(amount: float):
   stroke.scale.x=maxf(.001,amount)
   stroke.position=origin+travel*(1.0-amount),0.0,1.0,duration)
  motion.parallel().tween_property(brush,"position",painted_edge,duration)
 motion.tween_property(brush,"position",Vector3.UP*.57,.18).as_relative()
 motion.parallel().tween_property(brush,"scale",Vector3.ONE*.001,.18)
 motion.parallel().tween_property(gloss,"albedo_color:a",0.0,.18)
 while motion.is_running():
  if skip_requested.is_valid() and skip_requested.call():
   motion.kill()
   break
  await parent.get_tree().process_frame
 for index in strokes.size():
  strokes[index].scale.x=1.0
  strokes[index].position=origins[index]
  strokes[index].remove_child(highlights[index]);highlights[index].queue_free()
 parent.remove_child(brush);brush.queue_free()

static func blot_crossing(scenery,parent: Node3D,site: Dictionary,from_far: bool,sound: Callable,skip_requested: Callable):
 var strokes=ink_strokes(parent,site)
 if strokes.is_empty():return
 if from_far:strokes.reverse()
 var height=Vector3.UP*(Surface.BRIDGE_HEIGHT+.055)
 var pad=Node3D.new();pad.name="BlottingPaper";parent.add_child(pad)
 pad.position=stroke_edge(strokes[0],from_far)+height
 scenery.block(pad,Vector3(0,.033,0),Vector3(.28,.066,.72),Color("f4d8a8"))
 scenery.block(pad,Vector3(-.11,.069,0),Vector3(.045,.012,.63),ROAD.darkened(.18))
 var motion=parent.create_tween()
 for stroke in strokes:
  var start=stroke.position
  var length=float(stroke.get_meta("length"))
  var travel=stroke.basis.x.normalized()*length
  var duration=length*.19
  var angle=stroke.rotation.y+(PI if from_far else 0.0)
  motion.tween_callback(pad.set_rotation.bind(Vector3(0,angle,0)))
  if stroke.name=="Stroke":motion.tween_callback(sound)
  motion.tween_method(func(remaining: float):
   stroke.scale.x=remaining
   if not from_far:stroke.position=start+travel*(1.0-remaining),1.0,.001,duration)
  motion.parallel().tween_property(pad,"position",stroke_edge(stroke,not from_far)+height,duration)
 motion.tween_property(pad,"scale",Vector3.ONE*.001,.13)
 while motion.is_running() and not skip_requested.call():await parent.get_tree().process_frame
 if motion.is_running():motion.kill()
 parent.remove_child(pad);pad.queue_free()

static func fade_crossings(parent: Node3D,sites: Array,skip_requested: Callable):
 if skip_requested.call():return
 var fade=parent.create_tween().set_parallel(true)
 for site in sites:
  var strokes=ink_strokes(parent,site)
  if strokes.is_empty():continue
  var length: float=strokes.reduce(func(total,stroke):return total+stroke.get_meta("length"),0.0)
  var elapsed=0.0
  strokes.reverse()
  for stroke in strokes:
   var duration=INK_FADE_TIME*float(stroke.get_meta("length"))/length
   fade.tween_property(stroke,"scale:x",.001,duration).set_delay(elapsed)
   fade.tween_property(stroke,"scale:z",.56,duration).set_delay(elapsed)
   fade.tween_property(stroke,"position:y",stroke.position.y-.026,duration).set_delay(elapsed)
   elapsed+=duration
 while fade.is_running() and not skip_requested.call():await parent.get_tree().process_frame
 if fade.is_running():fade.kill()

static func arena(scenery,parent: Node3D,center: Vector3,ink_bridge: bool,gate_side: float,crossing: Dictionary,clasp_x=INF,door={},names={},shelter={}):
 var paper=page_material(Vector2(34,18),false)
 scenery.mesh(parent,scenery.plane_shape(Vector2(63,56)),center-Vector3.UP*.025,Vector3.ONE,paper).name="ArenaFolio"
 if ink_bridge:
  var wash=ShaderMaterial.new();wash.shader=River
  wash.set_shader_parameter("arena_wash",true)
  wash.set_shader_parameter("deck_pigment",crossing.get("pigment",ROAD))
  var river=scenery.mesh(parent,scenery.plane_shape(Vector2(61,12.3)),center+Vector3(0,.001,-7.2),Vector3.ONE,wash)
  river.name="ArenaInkRiver";river.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 arena_lane(scenery,parent,center,ink_bridge,crossing)
 if crossing.get("sheltered",false):
  var folds=SurfaceTool.new();folds.begin(Mesh.PRIMITIVE_TRIANGLES)
  for index in 12:
   var foot=center+Vector3(-17.8+index*3.0,.009,-2.20)
   shelter_fold(folds,foot,2.89,.86+(index%3)*.13,-1,crossing.pigment)
  ink_mesh(scenery,parent,folds,"ArenaPaperCover")
 var relief=SurfaceTool.new();relief.begin(Mesh.PRIMITIVE_TRIANGLES)
 for index in 7:
  var point=center+Vector3(-42.0+index*13.3,.016,-29.0-index%3)
  folded_peak(relief,point,9.25+(index*7)%4,Color("a99ba8"),index)
 for index in 8:
  var point=center+Vector3(-32.0+index*9.2,.02,-20.0-(index*7)%5)
  folded_peak(relief,point,4.5+(index*3)%5,Color("82728d").lightened((index%3)*.057),index+3)
 ink_mesh(scenery,parent,relief,"ArenaPaperRidges")
 var woodland=SurfaceTool.new();woodland.begin(Mesh.PRIMITIVE_TRIANGLES)
 var forest_edge=-14.2 if ink_bridge else -8.6
 for row in 3:
  for index in 16:
   var x=-25.0+index*3.35+(index*17%7-3)*.23+row*.92
   if not is_zero_approx(gate_side) and absf(x-gate_side*COURT_OFFSET)<4.9:continue
   if is_finite(clasp_x) and absf(x-clasp_x)<3.1:continue
   if not door.is_empty() and row==0 and absf(x-door.x)<3.9:continue
   var point=center+Vector3(x,0,forest_edge-row*3.9-(index*7+row*3)%6*.41)
   var tint=Color("3e584c").lerp(Color("7c8275"),row*.4).lightened((index%5)*.027)
   var delay=(2-row)*.10+(index%3)*.04
   folded_tree(woodland,point,2.1+(index*7+row*2)%6*.38,tint,index+row*13,true,delay)
 var print_material=ShaderMaterial.new();print_material.shader=Woodland
 var forest=scenery.mesh(parent,woodland.commit(),Vector3.ZERO,Vector3.ONE,print_material)
 forest.name="ArenaPaperForest";forest.set_meta("dynamic",true);forest.extra_cull_margin=4.4
 if is_zero_approx(gate_side):
  if is_finite(clasp_x):
   clasp(scenery,parent,center+Vector3(clasp_x,0,-11.80),3.15)
  else:
   keep(scenery,parent,center+Vector3(5.6,0,-15.8),3.6)
 else:
  stronghold_court(scenery,parent,center,gate_side,is_finite(clasp_x))
 if not door.is_empty():arena_door(scenery,parent,center+Vector3(door.x,.018,-9.4 if ink_bridge else -5.75),door)
 if not names.is_empty():
  pinned_names(scenery,parent,center+Vector3(names.x,.018,-4.5),2.45,names.collected)
 if not shelter.is_empty():
  folded_shelter(scenery,parent,center+Vector3(shelter.x,.018,-10.75 if ink_bridge else -6.15),shelter.id,3.4)
 if crossing.get("promised",false):
  ink_inscription(parent,crossing.name,center+Vector3(0,.023,-1.40),5.6)
 else:
  var well_position=Vector3(-5.7,.008,2.03) if ink_bridge else Vector3(-5.7,0,-4.4)
  inkwell(scenery,parent,center+well_position,2.05,crossing.get("pigment",ROAD))

static func arena_lane(scenery,parent: Node3D,center: Vector3,ink_bridge: bool,crossing: Dictionary):
 var material=ShaderMaterial.new();material.shader=Lane
 var dimensions=Vector2(36.0,4.8) if ink_bridge else Vector2(29.0,5.3)
 var gilded=crossing.get("gilded",false)
 var pigment=crossing.get("pigment",Color("a05b55") if ink_bridge else Color("bfa178"))
 material.set_shader_parameter("dimensions",dimensions)
 material.set_shader_parameter("pigment",pigment)
 material.set_shader_parameter("edging",GOLD_INK if gilded else Color("e6b772") if ink_bridge else Color("9a7255"))
 material.set_shader_parameter("ink_road",ink_bridge)
 material.set_shader_parameter("gilded",gilded)
 material.set_shader_parameter("lit",crossing.get("lit",false))
 var at=center+Vector3(0,.006,0 if ink_bridge else -1.10)
 if ink_bridge:
  parent.set_meta("arena_ink_road",{"area":Rect2(Vector2(at.x,at.z)-dimensions*.5,dimensions),"height":at.y,"pigment":pigment})
 var lane=scenery.mesh(parent,scenery.plane_shape(dimensions),at,Vector3.ONE,material)
 lane.name="ArenaInkRoad" if ink_bridge else "ArenaPaperLane"
 lane.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

static func printed_face(mesh: SurfaceTool,first: Vector3,left: Vector3,right: Vector3,tint: Color,strokes: int):
 triangle(mesh,first,left,right,tint)
 var depth=Vector3(0,0,.02)
 for index in strokes:
  var progress=(index+1.2)/(strokes+2.0)
  var offset=.015*sin(first.x*1.83+first.z*.61+index*2.87)
  var lower=progress+.018+offset*.21
  var start=first.lerp(left,progress);var end=first.lerp(right,progress)
  var base_start=first.lerp(left,lower);var base_end=first.lerp(right,lower)
  var edge=.14+.10*sin(index*1.79+first.x)
  var cut=.74+.13*sin(index*.91+first.z)
  var a=start.lerp(end,edge)+depth
  var b=start.lerp(end,cut)+depth
  var c=base_start.lerp(base_end,cut+.018)+depth
  var d=base_start.lerp(base_end,edge+.016)+depth
  var ink=tint.darkened(.10+.075*sin(index*2.61+first.x)**2)
  triangle(mesh,a,b,c,ink);triangle(mesh,a,c,d,ink)

static func folded_peak(mesh: SurfaceTool,at: Vector3,height: float,tint: Color,index: int):
 var lean=float(index%5-2)*.46
 var left=at+Vector3(-8.65,0,.28)
 var right=at+Vector3(8.25,0,-.28)
 var peak=at+Vector3(lean,height,-.79)
 var shoulder=at+Vector3(lean-2.64,height*.69,-.47)
 var elbow=at+Vector3(lean-3.64,height*.49,-.17)
 var spur=at+Vector3(lean+3.07,height*.47,-.25)
 var bevel=at+Vector3(lean+.78,height*.60,.54)
 var foot=at+Vector3(lean+1.67,0,1.48)
 printed_face(mesh,elbow,left,foot,tint,4)
 printed_face(mesh,bevel,elbow,foot,tint.lightened(.06),3)
 printed_face(mesh,shoulder,elbow,bevel,tint.lightened(.11),4)
 printed_face(mesh,peak,shoulder,bevel,tint.lightened(.16),4)
 printed_face(mesh,peak,bevel,spur,tint.darkened(.13),5)
 printed_face(mesh,spur,foot,right,tint.darkened(.15),4)
 printed_face(mesh,bevel,spur,foot,tint.darkened(.18),3)

static func unfold_woodland(parent: Node3D):
 var forest=parent.get_node_or_null("ArenaPaperForest") as MeshInstance3D
 if forest==null:return
 var ink=forest.material_override as ShaderMaterial
 ink.set_shader_parameter("opening",0.0)
 forest.create_tween().tween_method(func(amount: float):ink.set_shader_parameter("opening",amount),0.0,1.0,.68)

static func folded_tree(mesh: SurfaceTool,at: Vector3,height: float,tint: Color,index: int,printed: bool,delay=0.0):
 var tab=Color("af8e63").lerp(tint,.23)
 var hinge=at+Vector3(0,height*.005,height*.046)
 if printed:
  mesh.set_uv(Vector2(delay,0.0));mesh.set_uv2(Vector2(at.z,0.0))
 quad(mesh,hinge,Vector2(.14,.15)*height,tab)
 if printed:mesh.set_uv(Vector2(delay,1.0))
 var broadleaf=index%7 in [2,5]
 var foot=at+Vector3(0,0,height*.10)
 var seam=foot+Vector3(0,height*(.48 if broadleaf else .27),-height*.065)
 var bark=Color("6d6248").lerp(tint,.31)
 triangle(mesh,foot+Vector3.LEFT*height*.051,seam,foot+Vector3.UP*height*.012,bark.lightened(.12))
 triangle(mesh,foot+Vector3.UP*height*.012,seam,foot+Vector3.RIGHT*height*.061,bark)
 if broadleaf:
  broadleaf_crown(mesh,at,height,tint.lerp(Color("a18c61"),.47),index,printed)
 else:
  pine_crown(mesh,at,height,tint,index,printed)

static func pine_crown(mesh: SurfaceTool,at: Vector3,height: float,tint: Color,index: int,printed: bool):
 var lean=height*.032*(index%5-2)
 for layer in 4:
  var base=at+Vector3(lean*layer*.21,height*(.13+layer*.18),-height*layer*.023)
  var width=height*(.30-layer*.046)*(1.0+(index%4-1)*.045)
  var left=base+Vector3(-width,height*.025,width*.09)
  var right=base+Vector3(width*.89,-height*.008,-width*.16)
  var ridge=base+Vector3(lean*.18,-height*.034,width*.54)
  var peak=base+Vector3(lean*.55,height*(.31+layer*.022),-width*.17)
  var left_notch=base+Vector3(-width*.66,height*.043,width*.23)
  var right_notch=base+Vector3(width*.53,height*.023,width*.20)
  var left_twig=base+Vector3(-width*.58,-height*.020,width*.27)
  var right_twig=base+Vector3(width*.44,-height*.042,width*.24)
  var light=tint.lightened(layer*.035+.04)
  var shadow=Color("304e44").lerp(tint,.68)
  triangle(mesh,peak,left,left_notch,light.darkened(.09))
  triangle(mesh,peak,left_notch,left_twig,light)
  printed_face(mesh,peak,left_twig,ridge,light,2 if printed else 0)
  printed_face(mesh,peak,ridge,right_twig,shadow,1 if printed else 0)
  triangle(mesh,peak,right_twig,right_notch,shadow)
  triangle(mesh,peak,right_notch,right,shadow.darkened(.10))
  var under=base+Vector3(0,-height*.055,width*.24)
  triangle(mesh,left_twig,ridge,under,shadow.darkened(.22))
  triangle(mesh,ridge,right_twig,under,shadow.darkened(.30))

static func broadleaf_crown(mesh: SurfaceTool,at: Vector3,height: float,tint: Color,index: int,printed: bool):
 var spread=1.0+(index%5-2)*.055
 var bias=(index%3-1)*.057
 var fold=at+Vector3(bias,.65,.14)*height
 var contour=[
  Vector2(-.08,.32),Vector2(-.21,.43),Vector2(-.16,.48),Vector2(-.32,.53),Vector2(-.28,.64),
  Vector2(-.35,.73),Vector2(-.26,.81),Vector2(-.18,.79),Vector2(-.20,.91),Vector2(-.095,.95),
  Vector2(-.046,.90),Vector2(.027,1.0),Vector2(.14,.96),Vector2(.18,.87),Vector2(.26,.90),
  Vector2(.32,.81),Vector2(.26,.72),Vector2(.35,.69),Vector2(.29,.55),Vector2(.19,.53),
  Vector2(.23,.44),Vector2(.115,.38),Vector2(.052,.34)
 ]
 for cut in contour.size():
  var first=contour[cut];var second=contour[(cut+1)%contour.size()]
  var outer=at+Vector3(first.x*spread+bias*first.y,first.y,.012)*height
  var next=at+Vector3(second.x*spread+bias*second.y,second.y,.012)*height
  var shade=tint.darkened(.18+.07*(cut%3)) if first.x>=0 else tint.lightened(.03+.066*(cut%3))
  triangle(mesh,fold,outer,next,shade)
  if printed and cut%3==1:
   var end=outer.lerp(next,.39)
   var lift=Vector3(0,0,height*.003)
   var vein=fold.lerp(end,.18)+lift
   triangle(mesh,vein,fold.lerp(end,.83)+lift,vein.lerp(next,.038),shade.darkened(.17))

static func stronghold_court(scenery,parent: Node3D,center: Vector3,side: float,raise_clasp=false):
 var court=Node3D.new();court.name="PaperStronghold";parent.add_child(court)
 court.position=center+Vector3(side*COURT_OFFSET,0,0)
 var vellum=Color("bf9874")
 var creases=SurfaceTool.new();creases.begin(Mesh.PRIMITIVE_TRIANGLES)
 for level in 4:
  var tier=.17*(level+1)
  var z=-7.05-.48*level
  var width=5.20+.20*level
  var depth=4.90-.48*level
  scenery.block(court,Vector3(0,tier*.5,z-depth*.5),Vector3(width,tier,depth),vellum.lightened(level*.039))
  var left=Vector3(-width*.5,tier,z+.01)
  var right=Vector3(width*.5,tier,z+.01)
  triangle(creases,left,right-Vector3.UP*.045,right,GOLD)
  triangle(creases,left,left-Vector3.UP*.045,right-Vector3.UP*.045,GOLD)
 ink_mesh(scenery,court,creases,"GiltFoldLines")
 if raise_clasp:
  clasp(scenery,court,Vector3(0,.68,-10.25),3.30)
 else:
  keep(scenery,court,Vector3(0,.68,-11.05),2.3)
 for edge in [-1,1]:
  marginal_lantern(scenery,court,Vector3(edge*1.65,.34,-8.20),true)
