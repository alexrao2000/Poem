extends Control

const SpritePlayer = preload("res://visuals/sprite_player.gd")
const MapUnit = preload("res://scripts/campaign_map_unit.gd")
const Pinions = preload("res://scripts/reedwing_pinions.gd")

var player = SpritePlayer.new()
var catalog: RefCounted
var visual_id: String
var frame_bounds: Rect2
var pinion_bounds: Rect2
var pinion_frame=-1
var clock=0.0

func configure(source: RefCounted, unit: Dictionary):
	pinion_frame=-1;clock=0.0
	catalog = source
	visual_id = catalog.asset_id_for(unit)
	player.configure(catalog.assets[visual_id])
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(80, 80)
	if unit.team == "enemy" and not visual_id.begins_with("enemy."):
		self_modulate = Color(1, .72, .68)
	var frames: Array = player.clip().frames
	frame_bounds = frame_rect(int(frames[0]))
	for index in frames:
		frame_bounds = frame_bounds.merge(frame_rect(int(index)))
	if unit.get("airborne",false):
		var extent=Pinions.region(0).size*Pinions.PIXEL_SIZE/MapUnit.TACTICAL_PIXEL_SIZE
		pinion_bounds=Rect2(Vector2.UP*(Pinions.BACK_HEIGHT/MapUnit.TACTICAL_PIXEL_SIZE)-extent*.5,extent)
		frame_bounds=frame_bounds.merge(pinion_bounds)
		pinion_frame=Pinions.frame(player.facing,clock)

func frame_rect(index: int) -> Rect2:
	var frame: Dictionary = player.asset.frames[index]
	var pixels = Vector2(frame.rect[2], frame.rect[3])
	var pixel_scale = catalog.frame_scale(player.asset, frame)
	return Rect2(-Vector2(frame.pivot_px[0], frame.pivot_px[1]) * pixel_scale, pixels * pixel_scale)

func _process(delta: float):
	var previous = player.frame_index()
	var previous_pinions=pinion_frame
	player.advance(delta)
	if pinion_frame>=0:
		clock+=delta
		pinion_frame=Pinions.frame(player.facing,clock)
	if player.frame_index() != previous or pinion_frame!=previous_pinions:
		queue_redraw()

func display_frame_rect(frame: int) -> Rect2:
	return fit_rect(frame_rect(frame))

func fit_rect(rect: Rect2) -> Rect2:
	var available = size - Vector2(8, 8)
	var ratio = minf(available.x / frame_bounds.size.x, available.y / frame_bounds.size.y)
	var origin = size * .5 - frame_bounds.get_center() * ratio
	return Rect2(origin + rect.position * ratio, rect.size * ratio)

func _draw():
	var frame = player.frame_index()
	if pinion_frame>=0:
		draw_texture_rect_region(Pinions.TEXTURE,fit_rect(pinion_bounds),Pinions.region(pinion_frame))
	draw_texture_rect(catalog.frame_texture(visual_id, frame), display_frame_rect(frame), false)
