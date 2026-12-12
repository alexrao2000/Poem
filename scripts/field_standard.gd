extends Node3D
## A pole behind the holder keeps the capture tile readable during movement.
const WindCloth=preload("res://scripts/wind_cloth.gd")
const Colors=preload("res://scripts/world_map_battle.gd").STANDARD_COLORS
const OFFSET=Vector3(.29,0,-.28)
const STAFF=Color("624530")
const BRASS=Color("deb06b")
const LOWERED=.68
const RAISED=1.44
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
