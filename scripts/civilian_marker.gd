extends Node3D
const RUNNER=preload("res://assets/art/kiln-runner.png")
const APPRENTICE=preload("res://assets/art/archive-apprentice.png")
var figure: Sprite3D
var pen_gate: Node3D

func build(scene: Dictionary,setting: String,shared: bool,detained=false):
 name="Civilian_"+scene.id
 figure=Sprite3D.new()
 figure.texture=APPRENTICE if setting=="print_room" else RUNNER;figure.hframes=2
 figure.billboard=BaseMaterial3D.BILLBOARD_ENABLED
 figure.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
 figure.pixel_size=.025;figure.no_depth_test=true;figure.render_priority=3
 figure.position=Vector3(.32 if shared else .04,.375,.10);add_child(figure)
 var flag=Label3D.new();flag.text="!" if detained else "◆";flag.billboard=BaseMaterial3D.BILLBOARD_ENABLED
 flag.modulate=Color("ffc467") if detained else Color("91f1bd")
 flag.outline_modulate=Color("554126") if detained else Color("234a42");flag.outline_size=10
 flag.font_size=34;flag.pixel_size=.009;flag.position=figure.position+Vector3.UP*.48
 flag.no_depth_test=true;flag.render_priority=4;add_child(flag)
 if detained:build_pen()

func build_pen(open=false):
 var pen=Node3D.new();pen.name="HoldingPen";add_child(pen)
 var timber=StandardMaterial3D.new();timber.albedo_color=Color("70533f")
 var strap=StandardMaterial3D.new();strap.albedo_color=Color("b99a68")
 for side in [-1,1]:
  for end in [-1,1]:
   rail(pen,Vector3(side*.40,.25,end*.37),Vector3(.065,.50,.065),strap)
  for height in [.17,.33]:
   rail(pen,Vector3(side*.40,height,0),Vector3(.035,.06,.75),timber)
 for height in [.17,.33]:
  rail(pen,Vector3(0,height,-.37),Vector3(.79,.06,.035),timber)
 pen_gate=Node3D.new();pen_gate.name="PenGate";pen.add_child(pen_gate)
 pen_gate.position=Vector3(-.40,0,.37)
 for height in [.17,.33]:
  rail(pen_gate,Vector3(.40,height,0),Vector3(.79,.06,.036),timber)
 for offset in [.10,.29,.49,.69]:
  rail(pen_gate,Vector3(offset,.25,0),Vector3(.035,.25,.04),strap)
 if open:pen_gate.rotation.y=-1.42

func rail(parent: Node3D,at: Vector3,extent: Vector3,material: Material):
 var shape=BoxMesh.new();shape.size=extent
 var piece=MeshInstance3D.new();piece.mesh=shape;piece.material_override=material
 parent.add_child(piece);piece.position=at

func open_pen() -> Tween:
 if pen_gate==null:return null
 var motion=create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
 motion.tween_property(pen_gate,"rotation:y",-1.42,.34)
 return motion

func walk(to: Vector3):
 figure.flip_h=to.x<position.x
 var motion=create_tween()
 motion.tween_callback(func():figure.frame=1)
 motion.tween_property(self,"position",position.lerp(to,.5),.15)
 motion.tween_callback(func():figure.frame=0)
 motion.tween_property(self,"position",to,.15)
 return motion
