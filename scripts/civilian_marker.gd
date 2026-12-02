extends Node3D
const RUNNER=preload("res://assets/art/kiln-runner.png")
const APPRENTICE=preload("res://assets/art/archive-apprentice.png")
var figure=Sprite3D.new()

func build(scene: Dictionary,setting: String,shared: bool):
 name="Civilian_"+scene.id
 figure.texture=APPRENTICE if setting=="print_room" else RUNNER;figure.hframes=2
 figure.billboard=BaseMaterial3D.BILLBOARD_ENABLED
 figure.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
 figure.pixel_size=.025;figure.no_depth_test=true;figure.render_priority=3
 figure.position=Vector3(.32 if shared else .04,.375,.10);add_child(figure)
 var flag=Label3D.new();flag.text="◆";flag.billboard=BaseMaterial3D.BILLBOARD_ENABLED
 flag.modulate=Color("91f1bd");flag.outline_modulate=Color("234a42");flag.outline_size=10
 flag.font_size=34;flag.pixel_size=.009;flag.position=figure.position+Vector3.UP*.48
 flag.no_depth_test=true;flag.render_priority=4;add_child(flag)

func walk(to: Vector3):
 figure.flip_h=to.x<position.x
 var motion=create_tween()
 motion.tween_callback(func():figure.frame=1)
 motion.tween_property(self,"position",position.lerp(to,.5),.15)
 motion.tween_callback(func():figure.frame=0)
 motion.tween_property(self,"position",to,.15)
 return motion
