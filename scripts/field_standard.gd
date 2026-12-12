extends Node3D
## A pole behind the holder keeps the capture tile readable during movement.
const WindCloth=preload("res://scripts/wind_cloth.gd")
const Cinderford=preload("res://scripts/cinderford_stream.gd")
const Colors=preload("res://scripts/world_map_battle.gd").STANDARD_COLORS
const OFFSET=Vector3(.29,0,-.28)
const STAFF=Color("624530")
const BRASS=Color("deb06b")
const LOWERED=.68
const RAISED=1.44
const CUTAWAY_RADIUS=2.65
var flag: Node3D
var band: MeshInstance3D
var claim=""
var hoist: Tween

static func refresh(world: Node3D,game,scenery,map_position: Callable,sight):
	var tiles=game.capture_tiles()
	var defense=game.is_defense_tile(game.objective_position())
	if defense:tiles.append(game.objective_position())
	var poles=world.get_node_or_null("FieldStandards")
	if poles==null:
		if tiles.is_empty():return
		poles=Node3D.new();poles.name="FieldStandards";world.add_child(poles)
	var active={}
	for tile in tiles:
		var key="Standard_%d_%d"%[tile.x,tile.y]
		active[key]=true
		var marker=poles.get_node_or_null(key)
		var visible_now=sight==null or sight.has(tile)
		var animate=marker!=null and marker.visible and visible_now
		if marker==null:
			if not visible_now:continue
			marker=preload("res://scripts/field_standard.gd").new()
			marker.name=key;poles.add_child(marker)
			marker.position=map_position.call(tile)+OFFSET
			var council=game.info().get("field_setting","")=="charter_steps"
			marker.build(scenery,float(tile.x+tile.y)*.18,council)
		marker.visible=visible_now
		if visible_now:
			var holder=game.standard_claim(tile)
			if not defense and holder=="player" and not game.ally_holds_standard(tile):holder="unheld"
			marker.set_claim(holder,scenery,animate)
	for child in poles.get_children():
		if not active.has(str(child.name)):
			poles.remove_child(child);child.queue_free()

static func cinderford_cutaway(world: Node3D,stage: Node3D,scenery,center: Vector3,first: Vector2i,second: Vector2i,screen_direction: float,bridge: bool):
	var poles=world.get_node_or_null("FieldStandards")
	if poles==null:return
	var midpoint=Vector2(first+second)*.5
	var nearest: Node3D
	var distance=CUTAWAY_RADIUS*CUTAWAY_RADIUS
	for marker in poles.get_children():
		if not marker.visible:continue
		var gap=Vector2(marker.position.x,marker.position.z).distance_squared_to(midpoint)
		if gap<distance:nearest=marker;distance=gap
	if nearest==null:return
	var axis=Vector2(second-first).normalized()*screen_direction
	if axis.is_zero_approx():axis=Vector2.RIGHT
	var offset=Vector2(nearest.position.x,nearest.position.z)-midpoint
	var across=offset.dot(axis)
	var x=clampf(across*2.2,-4.4,4.4)
	var depth=-2.7-clampf(absf(offset.dot(axis.orthogonal()))*.5,0.0,1.05)
	if bridge:x=(Cinderford.BRIDGE_HALF_CHANNEL+.58+.11*absf(x))*(-1.0 if across<0 else 1.0)
	var copy=preload("res://scripts/field_standard.gd").new()
	copy.name="CinderfordArenaStandard";stage.add_child(copy)
	copy.position=center+Vector3(x,-.06 if bridge else 0.0,depth)
	copy.set_meta("source_pole",nearest.name)
	copy.build(scenery,nearest.flag.phase,false)
	copy.set_claim(nearest.claim,scenery,false)
	copy.flag.position.y=nearest.flag.position.y
	copy.flag.scale.x=nearest.flag.scale.x

static func return_cutaway(stage: Node3D,world: Node3D):
	var copy=stage.get_node_or_null("CinderfordArenaStandard")
	var poles=world.get_node_or_null("FieldStandards")
	if copy==null or poles==null:return
	var field=poles.get_node_or_null(NodePath(copy.get_meta("source_pole")))
	if field!=null:field.flag.seek_phase(copy.flag.phase)

func build(scenery,phase: float,council: bool):
	if council:scenery.block(self,Vector3(0,.034,0),Vector3(.25,.068,.22),Color("948f81"))
	else:scenery.cylinder(self,Vector3(0,.027,0),.054,.113,Color("645749"),.088)
	band=scenery.cylinder(self,Vector3(0,.064,0),.025,.076,BRASS)
	scenery.cylinder(self,Vector3(0,.85,0),1.68,.024,BRASS if council else STAFF,.018)
	scenery.cylinder(self,Vector3(0,1.71,0),.085,.034,BRASS,.0)
	flag=WindCloth.new();add_child(flag)
	flag.configure(Vector2(.66,.43),Colors.unheld,true,phase)

func set_claim(value: String,scenery,animate: bool):
	if claim==value:return
	claim=value
	var tint: Color=Colors.get(value,Colors.unheld)
	flag.material.set_shader_parameter("tint",tint.lightened(.15))
	band.material_override=scenery.material(tint.lightened(.14))
	flag.rotation.y=PI+.15 if value=="enemy" else .15
	var height=LOWERED if value=="unheld" else RAISED
	var width=.57 if value=="unheld" else 1.0
	if hoist and hoist.is_valid():hoist.kill()
	if animate:
		hoist=create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE)
		hoist.tween_property(flag,"position:y",height,.31)
		hoist.tween_property(flag,"scale:x",width,.31)
	else:
		flag.position.y=height
		flag.scale.x=width
