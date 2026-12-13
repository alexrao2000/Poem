extends Node3D

const ECHO_TINT=Color(.87,1.24,1.38,.82)
const ECHO_INK=Color("8becef")
const ARRIVAL_INK=Color("ffdc78")
const RESTORED_FIELDS=["x","y","hp","acted","moved","item","carried_by","downed"]

var echoes: Dictionary[Sprite3D,Vector3]={}
var restored_ids: Array[String]=[]

func capture(before: Array,after: Array,figures: Dictionary):
	name="PhaseRecallVisual"
	var prior={}
	var restored={}
	for unit in before:
		if unit.team=="player":prior[unit.id]=unit
	for unit in after:
		if unit.team!="player":continue
		restored[unit.id]=unit
		var old: Dictionary=prior.get(unit.id,{})
		if RESTORED_FIELDS.any(func(field):return old.get(field)!=unit.get(field)):
			restored_ids.append(unit.id)
	for id in prior:
		var actor=figures.get(id)
		if not is_instance_valid(actor) or not actor.sprite.is_visible_in_tree():continue
		var old: Dictionary=prior[id]
		var next: Dictionary=restored.get(id,{})
		if next.get("x")==old.x and next.get("y")==old.y and next.get("carried_by","").is_empty():continue
		var echo=actor.sprite.duplicate(0) as Sprite3D
		echo.name=id+"_Echo"
		echo.top_level=true
		echo.transform=actor.sprite.global_transform
		echo.alpha_cut=SpriteBase3D.ALPHA_CUT_DISABLED
		echo.modulate=ECHO_TINT
		echo.render_priority=1
		add_child(echo)
		echoes[echo]=actor.position

func play(figures: Dictionary,pace: float) -> Tween:
	var motion=create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	var duration=.76*pace
	var mesh=TorusMesh.new()
	mesh.inner_radius=.345
	mesh.outer_radius=.407
	mesh.rings=32
	mesh.ring_segments=6
	var tiles={}
	for id in restored_ids:
		var actor=figures.get(id)
		if not is_instance_valid(actor) or not actor.visible or tiles.has(actor.position):continue
		tiles[actor.position]=true
		animate_ring(motion,mesh,id+"_Return",actor.position,ARRIVAL_INK,.65,1.34,duration)
	for echo in echoes:
		animate_ring(motion,mesh,str(echo.name)+"_Ring",echoes[echo],ECHO_INK,1.10,.56,duration*.86)
		motion.tween_property(echo,"position:y",echo.position.y-.28,duration*.86).set_ease(Tween.EASE_IN)
		motion.tween_property(echo,"modulate:a",0.0,duration*.86).set_ease(Tween.EASE_IN)
	if tiles.is_empty() and echoes.is_empty():motion.tween_interval(0)
	return motion

func animate_ring(motion: Tween,mesh: TorusMesh,label: String,point: Vector3,color: Color,start: float,finish: float,duration: float):
	var ring=MeshInstance3D.new()
	ring.name=label
	ring.mesh=mesh
	ring.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ink=StandardMaterial3D.new()
	ink.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	ink.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	ink.albedo_color=color
	ring.material_override=ink
	ring.position=point+Vector3.UP*.17
	ring.scale=Vector3(start,.35,start)
	add_child(ring)
	motion.tween_property(ring,"scale",Vector3(finish,.35,finish),duration)
	motion.tween_property(ink,"albedo_color:a",0.0,duration).set_ease(Tween.EASE_IN)
