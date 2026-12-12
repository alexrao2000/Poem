## Native renderer capture harness. Explicit frame drawing also works while the window is covered.

extends SceneTree
const REVIEW_SIZE=Vector2i(1152,720)
const SMALL_SIZE=Vector2i(960,600)

func _initialize():call_deferred("run")

func run():
	if DisplayServer.get_name()=="headless":
		push_error("Run the visual capture script with a display.")
		quit(2)
		return
	var arguments=OS.get_cmdline_user_args()
	print("Capture: loading workshop")
	var lab=load("res://visual_lab.tscn").instantiate();root.add_child(lab)
	print("Capture: workshop ready")
	await create_timer(.8).timeout
	var mode="3d" if "--visual-3d" in arguments else "2d"
	lab.set_mode(mode);lab.performance.hide();await create_timer(.5).timeout
	print("Capture: renderer ready ",mode)
	RenderingServer.force_draw(false)
	var small="--capture-small" in arguments
	var png="--capture-png" in arguments
	var output="res://build/visual-"+mode+("-small" if small else "")+(".png" if png else ".jpg")
	var error=DirAccess.make_dir_recursive_absolute(output.get_base_dir())
	if error==OK:error=save_frame(root.get_texture().get_image(),output,small)
	if error!=OK:
		push_error("Could not write visual capture to %s (%s)."%[output,error_string(error)])
		quit(1)
		return
	print("PASS: saved native ",mode," capture to ",output)
	quit()

static func save_frame(image: Image,output: String,small=false) -> Error:
	if image==null or image.is_empty():return ERR_INVALID_DATA
	var png=output.get_extension()=="png"
	if not png or small:
		var limit=SMALL_SIZE if small else REVIEW_SIZE
		var scale=minf(float(limit.x)/image.get_width(),float(limit.y)/image.get_height())
		if scale<1.0:
			image=image.duplicate()
			image.resize(maxi(1,roundi(image.get_width()*scale)),maxi(1,roundi(image.get_height()*scale)),Image.INTERPOLATE_LANCZOS)
	return image.save_png(output) if png else image.save_jpg(output,.87)
