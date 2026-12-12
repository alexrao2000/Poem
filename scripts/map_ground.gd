extends RefCounted
## One control map blends edge-matched ground paintings in world space.
## Water in masonry channels has zero weight, so it cannot stain the land edge.
const PADDING=2
const NATURAL=["river","forest","mountain","road"]
const STONE=["abbey","aqueduct","observatory","furnace","castle","engine"]
const CONTINUOUS_ARENAS=["village","forest","mountain","road","harbor"]
const ARENA_CONTROL_RADIUS=Vector2i(16,6)
const NEIGHBORHOOD_RADIUS=Vector2i(20,12)
const PassEscarpment=preload("res://scripts/pass_escarpment.gd")
const Starfall=preload("res://scripts/starfall_terrain.gd")
const WEIGHTS=[Color(1,0,0,0),Color(0,1,0,0),Color(0,0,1,0),Color(0,0,0,1)]
static var arena_controls: Dictionary={}

static func surface_for(symbol: String,theme: String) -> int:
	if symbol in ["~","="]:return 2 if theme in NATURAL else -1
	if symbol in ["o","+","p"]:return 3 if theme in ["observatory","engine","furnace"] else 1
	if symbol=="h":return 2
	return 3 if theme in STONE else 0

static func control_image(game,padding=PADDING) -> Image:
	var board=game.board_size();var theme=game.info().get("environment","village")
	var setting=game.info().get("field_setting","")
	var garden=Starfall.log_point(game.info())
	var dispatch=Starfall.site_point(game.info(),"dispatch_register")
	var control=Image.create(board.x+padding*2,board.y+padding*2,false,Image.FORMAT_RGBA8)
	control.fill(WEIGHTS[0])
	if padding>PADDING:
		var field=Rect2i(Vector2i.ZERO,board)
		var exit_row=game.objective_position().y
		for y in range(-padding,board.y+padding):
			for x in range(-padding,board.x+padding):
				var tile=Vector2i(x,y)
				if not field.has_point(tile):
					control.set_pixel(x+padding,y+padding,pass_ground(tile,board,exit_row))
	for y in range(board.y):
		for x in range(board.x):
			var symbol=game.terrain(Vector2i(x,y))
			var surface=surface_for(symbol,theme)
			if setting=="canal" and symbol==".":surface=0
			if setting=="lowwater_camp" and theme=="village" and symbol in ["~","="]:surface=2
			if Starfall.garden_grass(Vector2i(x,y),garden,symbol,dispatch):surface=0
			control.set_pixel(x+padding,y+padding,Color(0,0,0,0) if surface<0 else WEIGHTS[surface])
	return control

static func material(game,atlas: Texture2D) -> ShaderMaterial:
	var padding=PassEscarpment.APPROACH_DEPTH if PassEscarpment.has_approaches(game.info()) else PADDING
	var paint=blended_material(atlas,ImageTexture.create_from_image(control_image(game,padding)),float(padding))
	var theme=game.info().get("environment","village")
	if game.info().get("field_setting","")=="night_beacon":paint.set_shader_parameter("night_field",true)
	var setting=game.info().get("field_setting","")
	if game.Rain.active(game) or theme=="forest" or setting in ["charter_steps","measures_court","mill_gate"] or (theme=="village" and setting=="lowwater_camp") or (theme=="road" and setting=="bent_mile"):paint.set_shader_parameter("rain_soaked",true)
	if theme=="furnace":paint.set_shader_parameter("ash_paving",true)
	if padding==PassEscarpment.APPROACH_DEPTH and game.Snow.active(game):paint.set_shader_parameter("frost_dusting",true)
	return paint

static func pass_ground(point: Vector2i,board: Vector2i,exit_row: int) -> Color:
	var distance=PassEscarpment.approach_distance(Vector2(point),board)
	var fade=float(PassEscarpment.APPROACH_DEPTH)-1.0
	var edge=smoothstep(.3,3.8,distance)*(1.0-smoothstep(8.0,fade,distance))
	var scree=smoothstep(.28,.88,.48+.25*sin(point.x*.47+point.y*.31)+.19*sin(point.x*.19-point.y*.73))
	var pasture=WEIGHTS[0].lerp(WEIGHTS[1],edge*scree*.51)
	var track=PassEscarpment.exit_track(Vector2(point),exit_row)
	return pasture.lerp(WEIGHTS[2],track*.84*(1.0-smoothstep(9.0,fade,-point.x)))

static func arena_control_image(surface: int) -> Image:
	var size=ARENA_CONTROL_RADIUS*2+Vector2i.ONE
	var control=Image.create(size.x,size.y,false,Image.FORMAT_RGBA8)
	for row in size.y:
		for column in size.x:
			var x=float(column-ARENA_CONTROL_RADIUS.x)
			var z=float(row-ARENA_CONTROL_RADIUS.y)
			var bend=.52*sin(x*.31+.4)
			var width=2.40+.32*cos(x*.63)
			var shoulder=absf(z-bend)-width+.23*sin(x*1.37+z*.81)
			var coverage=(1-smoothstep(-.7,1.4,shoulder))*(1-smoothstep(9,15,absf(x)))
			control.set_pixel(column,row,WEIGHTS[0].lerp(WEIGHTS[surface],coverage))
	return control

static func arena_material(surface: int,center: Vector3,atlas: Texture2D) -> ShaderMaterial:
	if not arena_controls.has(surface):
		arena_controls[surface]=ImageTexture.create_from_image(arena_control_image(surface))
	var result=blended_material(atlas,arena_controls[surface],0.0)
	result.set_shader_parameter("control_origin",Vector2(center.x,center.z)-Vector2(ARENA_CONTROL_RADIUS))
	return result

static func arena_neighborhood(game,midpoint: Vector2,axis: Vector2,theme="mountain") -> Image:
	var size=NEIGHBORHOOD_RADIUS*2+Vector2i.ONE
	var control=Image.create(size.x,size.y,false,Image.FORMAT_RGBA8)
	var depth=Vector2(-axis.y,axis.x)
	var bounds=Rect2i(Vector2i.ZERO,game.board_size())
	var surfaces={}
	for row in size.y:
		for column in size.x:
			var offset=Vector2(Vector2i(column,row)-NEIGHBORHOOD_RADIUS)
			var tile=Vector2i((midpoint+(axis*offset.x+depth*offset.y)/2.6).round())
			if not surfaces.has(tile):
				surfaces[tile]=maxi(0,surface_for(game.terrain(tile),theme)) if bounds.has_point(tile) else 0
			var edge=(1.0-smoothstep(16.0,20.0,absf(offset.x)))*(1.0-smoothstep(9.0,12.0,absf(offset.y)))
			control.set_pixel(column,row,WEIGHTS[0].lerp(WEIGHTS[surfaces[tile]],edge))
	return control

static func soft_neighborhood_floor(point: Vector3,control: Image,origin: Vector2) -> bool:
	var pixel=Vector2i((Vector2(point.x,point.z)-origin).round())
	if not Rect2i(Vector2i.ZERO,control.get_size()).has_point(pixel):return true
	var weights=control.get_pixelv(pixel)
	return weights.r+weights.b>weights.g+weights.a

static func neighborhood_material(control: Image,center: Vector3,atlas: Texture2D) -> ShaderMaterial:
	var result=blended_material(atlas,ImageTexture.create_from_image(control),0.0)
	result.set_shader_parameter("control_origin",Vector2(center.x,center.z)-Vector2(NEIGHBORHOOD_RADIUS))
	return result

static func blended_material(atlas: Texture2D,control: Texture2D,padding: float) -> ShaderMaterial:
	var result=ShaderMaterial.new();result.shader=preload("res://assets/shaders/ground.gdshader")
	result.set_shader_parameter("atlas_texture",atlas)
	result.set_shader_parameter("blend_edges",true)
	result.set_shader_parameter("wang_enabled",true)
	result.set_shader_parameter("wang_scale",float(atlas.get_width())/512.0)
	result.set_shader_parameter("wang_texture",load("res://assets/art/terrain-wang.png"))
	result.set_shader_parameter("surface_weights",control)
	result.set_shader_parameter("control_size",Vector2(control.get_size()))
	result.set_shader_parameter("control_padding",padding)
	return result
