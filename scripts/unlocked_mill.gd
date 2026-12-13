extends RefCounted
## The races and wheel occupy water tiles. The storage sheds sit on blocked ground.
const SETTING="mill_gate"
const Wheel=preload("res://scripts/aqueduct_waterwheel.gd")
const Surface=preload("res://scripts/map_surface.gd")
const Stone=preload("res://scripts/fortification.gd")
const Roof=preload("res://scripts/architecture.gd")
const RiverBank=preload("res://scripts/river_bank.gd")
const WindCloth=preload("res://scripts/wind_cloth.gd")
const RACE_NEAR=-4.1
const RACE_FAR=-6.6
const FAR_BANK=preload("res://assets/art/mill-far-bank.webp")
const NO_TILE=Vector2i(-1,-1)
const STRETCHER_SUFFIX="_stretcher_plank"

static func places(game) -> Dictionary:
	var result={"wheel":NO_TILE,"store":NO_TILE,"south_shed":NO_TILE,"bell":{},"lease":{},"stretcher":stretcher_tile(game),"ferry_plank":linked_bridge(game,"covered_after_record_","_late_ferry_clerk")}
	for site in game.info().get("site_scenes",[]):
		if result.bell.is_empty() and not site.get("stop_reserve","").is_empty():result.bell=site
		if site.id=="east_lease_roll":result.lease=site
		if site.id=="wheel_shed_armory" and site.has("armory"):
			var backing=game.Armory.point(site)+Vector2i.UP
			if backing.y>=0 and game.terrain(backing)=="#":result.south_shed=backing
	var standard=game.objective_position()
	var wheel_goal=standard+Vector2i(-4,0) if result.bell.is_empty() else Vector2i(result.bell.position[0]-2,result.bell.position[1]+2)
	var wheel_gap=INF;var store_gap=INF
	var dimensions=game.board_size()
	for y in range(1,dimensions.y-1):
		for x in range(1,dimensions.x-1):
			var tile=Vector2i(x,y);var ground=game.terrain(tile)
			if ground=="~" and game.terrain(tile+Vector2i.UP)=="~" and game.terrain(tile+Vector2i.DOWN)=="~":
				var gap=Vector2(tile-wheel_goal).length_squared()
				if gap<wheel_gap:wheel_gap=gap;result.wheel=tile
			elif ground=="#":
				var gap=Vector2(tile-standard).length_squared()
				if gap<store_gap:store_gap=gap;result.store=tile
	return result

static func stretcher_tile(game) -> Vector2i:
	return linked_bridge(game,"ally_talk_",STRETCHER_SUFFIX)

static func linked_bridge(game,prefix: String,suffix: String) -> Vector2i:
	for promise in game.info().get("promised_bridges",[]):
		if not promise.token.begins_with(prefix) or not promise.token.ends_with(suffix):continue
		if (promise.token in game.story_seen)!=promise.seen:continue
		var tile=Vector2i(promise.position[0],promise.position[1])
		if game.terrain(tile)=="=":return tile
	return NO_TILE

static func position(tile: Vector2i,y: float) -> Vector3:
	return Vector3(tile.x,y,tile.y)

static func map(scenery,parent: Node3D,game,plan: Dictionary,water_level: float):
	if plan.wheel.x>=0:
		var origin=position(plan.wheel,water_level+.035)
		waterwheel(scenery,parent,origin,.51,-.48,water_level,Vector3.BACK)
		millhouse(scenery,parent,origin+Vector3(.075,-.03,-.87),.52,PI*.5)
	if plan.store.x>=0:
		millhouse(scenery,parent,position(plan.store,Surface.height_at(game,plan.store)),.56,0.0)
	if plan.south_shed.x>=0:
		var shed=position(plan.south_shed,Surface.height_at(game,plan.south_shed))
		millhouse(scenery,parent,shed,.57,.13,true)
	if not plan.bell.is_empty():
		var site=plan.bell;var tile=Vector2i(site.position[0],site.position[1])
		var base=position(tile,Surface.height_at(game,tile))+Vector3(.28,0,-.25)
		shift_bell(scenery,parent,base,.71,game.site_scene_token(site) in game.story_seen)
	if not plan.lease.is_empty():
		var site=plan.lease;var tile=Vector2i(site.position[0],site.position[1])
		var base=position(tile,Surface.height_at(game,tile))+Vector3(.29,0,-.33)
		lease_board(scenery,parent,base,.62,game.site_scene_seen(site))
	if plan.ferry_plank.x>=0:
		var base=position(plan.ferry_plank,Surface.BRIDGE_HEIGHT)+Vector3(.42,0,.36)
		scenery.block(parent,base+Vector3.UP*.22,Vector3(.075,.44,.075),Color("513e33")).name="NessaTallyPost"
		scenery.block(parent,base+Vector3.UP*.37,Vector3(.081,.066,.081),Color("be7456"))
		for score in [.26,.30]:
			scenery.block(parent,base+Vector3(0,score,.043),Vector3(.047,.013,.011),Color("e6cb92"))
	for edge in [0,game.board_size().y-1]:
		for channel in RiverBank.edge_channels(game,edge):
			var origin=Vector3(channel.x+(channel.y-1)*.5,water_level,edge)
			RiverBank.canal_outlet(scenery,parent,origin,-1.0 if edge==0 else 1.0,channel.y*.5,SETTING,23).name="MillRaceExtension"

static func water_edge(scenery,parent: Node3D,game,tile: Vector2i,origin: Vector3):
	for side in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
		if game.terrain(tile+side) in ["~","=","#"]:continue
		var edge=origin+Vector3(side.x,0,side.y)*.458
		var yaw=PI*.5 if side.x!=0 else 0.0
		revetment(scenery,parent,edge,yaw,.99,1.0,-side.x if side.x!=0 else -side.y)

static func revetment(scenery,parent: Node3D,edge: Vector3,yaw: float,length: float,scale_value: float,wet_side: int):
	var along=Vector3(cos(yaw),0,-sin(yaw))
	var across=Vector3(sin(yaw),0,cos(yaw))*wet_side
	var wet_stone=Stone.wall_paint(Color("6a6c5e"));var stone=Stone.wall_paint(Color("908373"))
	var foundation=scenery.block(parent,edge+Vector3.DOWN*.068*scale_value+across*.019*scale_value,
		Vector3(length,.18*scale_value,.15*scale_value),wet_stone)
	foundation.name="MillRaceRevetment";foundation.rotation.y=yaw
	var block_width=length/3.0
	for piece in 3:
		var offset=(piece-1)*block_width
		var height=.055+piece*.006
		var cap=scenery.block(parent,edge+along*offset+Vector3.UP*.011*scale_value,
			Vector3(block_width-.012,height*scale_value,.185*scale_value),stone)
		cap.name="MillRaceCoping";cap.rotation.y=yaw

static func map_stretcher(scenery,parent: Node3D,game,tile: Vector2i,origin: Vector3):
	var east_west=[Vector2i.LEFT,Vector2i.RIGHT].all(func(side):return game.terrain(tile+side) not in ["~","#"])
	stretcher_span(scenery,parent,origin+Vector3.UP*Surface.BRIDGE_HEIGHT,1.12,.94,0.0 if east_west else PI*.5,1.0)

static func stretcher_span(scenery,parent: Node3D,deck_top: Vector3,length: float,width: float,yaw: float,scale_value: float):
	var span=Node3D.new();span.name="StretcherCrossing";parent.add_child(span)
	span.position=deck_top;span.rotation.y=yaw
	var oak=scenery.building_material(scenery.BuildingFinish.OAK)
	var wood=scenery.building_material(scenery.BuildingFinish.DECK_WOOD)
	var pitch=width/3.0
	for board in 3:
		var z=(board-1)*pitch
		var extent=length if board==1 else length-.026*scale_value
		scenery.block(span,Vector3(0,-.044*scale_value,z),Vector3(extent,.088*scale_value,pitch-.011*scale_value),wood if board==1 else oak).name="StretcherBoard"
	for end in [-1,1]:
		var x=end*length*.35
		scenery.block(span,Vector3(x,-.119*scale_value,0),Vector3(.124*scale_value,.087*scale_value,width*.96),oak).name="StretcherJoist"
		for z in [-pitch,0,pitch]:
			scenery.cylinder(span,Vector3(x,.003*scale_value,z),.009*scale_value,.021*scale_value,Color("57463a")).name="StretcherPeg"
	var stake=Vector3(-length*.43,.187*scale_value,-width*.43)
	scenery.block(span,stake,Vector3(.058,.424,.060)*scale_value,oak).name="StretcherStake"
	var rag=WindCloth.new();span.add_child(rag)
	rag.position=stake+Vector3(0,.113*scale_value,.033*scale_value)
	rag.configure(Vector2(.28,.196)*scale_value,Color("c5875c"),false,.79)
	rag.name="StretcherMark"

static func arena_context(game,midpoint: Vector2,axis: Vector2) -> Dictionary:
	var plan=places(game)
	var context={}
	if plan.wheel.x>=0:
		var offset=Vector2(plan.wheel)-midpoint
		context.race=true
		if offset.length()<=12.0:context.wheel_x=clampf(offset.dot(axis)*1.45,-7.4,7.4)
	if plan.stretcher.x>=0:
		var crossing=Vector2(plan.stretcher)-midpoint
		if crossing.length_squared()<=10.24:
			var lateral=crossing.dot(axis)
			context.race=true
			context.stretcher_x=clampf(lateral,-1.0,1.0)+(-2.7 if lateral<0 else 2.7)
	if not plan.bell.is_empty():
		var site=plan.bell;var offset=Vector2(site.position[0],site.position[1])-midpoint
		if offset.length()<5.2:
			context.bell_x=5.5 if context.get("wheel_x",0.0)<=0 else -5.5
			context.rung=game.site_scene_token(site) in game.story_seen
	if plan.south_shed.x>=0 and midpoint.distance_to(Vector2(plan.south_shed))<5.2:
		context.south_shed_x=6.1 if context.get("wheel_x",0.0)<=0 else -6.1
	if not plan.lease.is_empty():
		var site=plan.lease
		var offset=Vector2(site.position[0],site.position[1])-midpoint
		if offset.length()<6.2:
			var side=offset.dot(axis)
			context.lease_x=clampf(side,-2.1,2.1)+(-4.0 if side<0 else 4.0)
			context.lease_read=game.site_scene_seen(site)
	return context

static func arena_race(scenery,parent: Node3D,center: Vector3,paint: Material,deck_clearance=0.0):
	scenery.ground(parent,center+Vector3(0,-deck_clearance,(35+RACE_NEAR)*.5),Vector2(70,35-RACE_NEAR),0,paint).name="ArenaGround"
	scenery.ground(parent,center+Vector3(0,0,(RACE_FAR-35)*.5),Vector2(70,35+RACE_FAR),0).name="MillFarBank"
	var water=scenery.water_material(SETTING,1)
	scenery.mesh(parent,scenery.plane_shape(Vector2(70,RACE_NEAR-RACE_FAR)),center+Vector3(0,-.14,(RACE_NEAR+RACE_FAR)*.5),Vector3.ONE,water).name="ArenaMillRace"
	for edge in [RACE_NEAR,RACE_FAR]:
		for pier in range(-14,15):
			revetment(scenery,parent,center+Vector3(pier*2.43,-deck_clearance if edge==RACE_NEAR else 0,edge),0.0,2.43,2.1,-1 if edge==RACE_NEAR else 1)

static func painted_far_bank(scenery,parent: Node3D,center: Vector3):
	var paint=ShaderMaterial.new()
	paint.shader=preload("res://assets/shaders/arena-panorama.gdshader")
	paint.set_shader_parameter("skyline",FAR_BANK)
	paint.set_shader_parameter("horizon",.64)
	paint.set_shader_parameter("vertical_span",.72)
	scenery.painted_horizon(parent,center,paint,42.0,48.0,-4.8).name="MillFarBankView"

static func arena(scenery,parent: Node3D,center: Vector3,context: Dictionary,wooden: bool):
	if context.has("stretcher_x"):
		var middle=(RACE_FAR+RACE_NEAR)*.5
		stretcher_span(scenery,parent,center+Vector3(context.stretcher_x,.034,middle),RACE_NEAR-RACE_FAR+.66,1.64,PI*.5,1.96)
	if context.has("lease_x"):
		lease_board(scenery,parent,center+Vector3(context.lease_x,0,-3.20),1.73,context.lease_read)
	elif context.has("wheel_x"):
		var lateral: float=context.wheel_x
		if absf(lateral)<3.8:lateral=-3.8 if lateral<=0 else 3.8
		var wheel_pos=center+Vector3(lateral,-.12,-5.35 if not wooden else -4.95)
		waterwheel(scenery,parent,wheel_pos,1.37,1.36,center.y-.14,Vector3.RIGHT)
		millhouse(scenery,parent,wheel_pos+Vector3(-1.5,.12,-3.18),2.0,.06)
	if context.has("bell_x"):
		shift_bell(scenery,parent,center+Vector3(context.bell_x,0,-3.47),2.45,context.rung)
	if context.has("south_shed_x"):
		millhouse(scenery,parent,center+Vector3(context.south_shed_x,0,-7.8),2.2,.12,true)

static func waterwheel(scenery,parent: Node3D,anchor: Vector3,scale: float,yaw: float,water_y: float,flow: Vector3):
	var wheel=Wheel.new()
	wheel.build(scenery,parent,anchor,scale,yaw,scenery.building_material(scenery.BuildingFinish.OAK))
	wheel.name="MillWaterwheel"
	wheel.show_wake(scenery,water_y,flow)

static func millhouse(scenery,parent: Node3D,anchor: Vector3,scale: float,yaw: float,gear=false):
	var house=Node3D.new();house.name="WheelGearShed" if gear else "MillShed";parent.add_child(house,true)
	house.position=anchor;house.rotation.y=yaw;house.scale=Vector3.ONE*scale
	var oak=scenery.building_material(scenery.BuildingFinish.OAK)
	var wood=scenery.building_material(scenery.BuildingFinish.DECK_WOOD)
	var stone=Stone.wall_paint(Color("968875"))
	scenery.block(house,Vector3(0,.135,0),Vector3(1.62,.27,1.26),stone).name="MillFooting"
	for level in 7:
		var height=.308+level*.135
		scenery.block(house,Vector3(0,height,-.58),Vector3(1.57,.134,.065),wood)
		for side in [-1,1]:scenery.block(house,Vector3(side*.75,height,0),Vector3(.073,.134,1.13),wood)
	for side in [-1,1]:
		var x=side*.74
		scenery.block(house,Vector3(x,.72,.58),Vector3(.11,1.06,.12),oak)
		scenery.timber_span(house,Vector3(x,.91,.59),Vector3(x*.61,1.21,.59),Vector2(.072,.075),oak)
		for step in range(3):scenery.barrel(house,Vector3(side*.56,.27,-.34+step*.25),.63)
	if gear:
		var base=scenery.block(house,Vector3(0,.45,.07),Vector3(.81,.37,.47),oak);base.name="GearBench"
		scenery.block(house,Vector3(0,.66,.08),Vector3(.93,.091,.50),oak)
		for i in 3:
			var iron=scenery.block(house,Vector3(-.28+.25*i,.735,.13),Vector3(.16,.057,.29),Color("776d63"))
			iron.rotation.y=.23-.21*i
	else:
		var hopper=scenery.block(house,Vector3(.03,.73,-.11),Vector3(.48,.35,.41),oak);hopper.name="FlourHopper"
		scenery.cylinder(house,Vector3(.04,.392,-.10),.28,.31,Color("b9afa0")).name="Millstone"
	scenery.block(house,Vector3(0,1.235,.57),Vector3(1.58,.10,.107),oak).name="MillLintel"
	scenery.mesh(house,Roof.roof(0),Vector3.ZERO,Vector3.ONE,Roof.material()).name="MillSlateRoof"

static func shift_bell(scenery,parent: Node3D,anchor: Vector3,scale: float,rung: bool):
	var stand=Node3D.new();stand.name="MillShiftBell";parent.add_child(stand)
	stand.position=anchor;stand.scale=Vector3.ONE*scale
	var oak=scenery.building_material(scenery.BuildingFinish.OAK)
	var bronze=Color("b38b57")
	for x in [-.22,.22]:
		scenery.block(stand,Vector3(x,.37,0),Vector3(.061,.74,.074),oak)
		scenery.timber_span(stand,Vector3(x,.56,0),Vector3(x*.58,.73,0),Vector2(.041,.052),oak)
	scenery.block(stand,Vector3(0,.735,0),Vector3(.54,.083,.105),oak)
	scenery.cylinder(stand,Vector3(0,.568,0),.155,.089,bronze,.038).name="BronzeShiftBell"
	scenery.cylinder(stand,Vector3(0,.481,0),.035,.100,bronze)
	scenery.cylinder(stand,Vector3(.058,.30,.019),.335,.012,Color("a29873")).name="ShiftRope"
	var mark=scenery.block(stand,Vector3(.232,.541,.03),Vector3(.15,.127,.032),Color("718d8f"))
	mark.name="DockReleaseCloth";mark.visible=rung;mark.set_meta("dynamic",true)

static func lease_board(scenery,parent: Node3D,anchor: Vector3,scale_value: float,read: bool):
	var board=Node3D.new();board.name="EastLeaseBoard";parent.add_child(board)
	board.position=anchor;board.scale=Vector3.ONE*scale_value;board.rotation.y=.14
	var oak=scenery.building_material(scenery.BuildingFinish.OAK)
	var stone=Stone.wall_paint(Color("a4a08c"))
	for side in [-1,1]:
		var x=side*.56
		scenery.block(board,Vector3(x,.11,0),Vector3(.25,.22,.33),stone)
		scenery.block(board,Vector3(x,.78,0),Vector3(.111,1.36,.12),oak)
	scenery.block(board,Vector3(0,1.09,.045),Vector3(1.24,.54,.083),oak)
	var cover=scenery.block(board,Vector3(0,1.465,0),Vector3(1.45,.105,.47),Color("5d6770"))
	cover.rotation.x=.26
	for x in [-.34,0,.34]:
		scenery.block(board,Vector3(x,1.10,.096),Vector3(.24,.38,.015),Color("dfd0a6")).name="LeasePage"
		for line in 4:
			scenery.block(board,Vector3(x,1.21-line*.067,.107),Vector3(.146,.012,.008),Color("766344"))
	var mark=scenery.block(board,Vector3(.407,.95,.115),Vector3(.142,.065,.026),Color("7b4a41"))
	mark.name="SharedRentMark";mark.visible=read;mark.set_meta("dynamic",true)

static func refresh(world: Node3D,game,site: Dictionary):
	if game.info().get("field_setting","")!=SETTING:return
	var mark: Node3D
	if site.id=="east_lease_roll":mark=world.get_node_or_null("EastLeaseBoard/SharedRentMark")
	elif site==places(game).bell:mark=world.get_node_or_null("MillShiftBell/DockReleaseCloth")
	if mark!=null:mark.visible=game.site_scene_seen(site)

static func transfer(source: Node3D,destination: Node3D):
	for path in ["MillWaterwheel","StretcherCrossing/StretcherMark"]:
		var previous=source.get_node_or_null(path)
		var next=destination.get_node_or_null(path)
		if previous!=null and next!=null:next.seek_phase(previous.phase)
