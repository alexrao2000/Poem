extends Node3D

const Cloth=preload("res://scripts/wind_cloth.gd")
const WIDTH=.76
const HEIGHT=.78
const POST_HEIGHT=1.56
const RAISED_HEIGHT=1.13
const RAISE_DURATION=.57

var point: Vector2i
var canvas: Node3D
var roller: Node3D

static func build(scenery,world: Node3D,game,elevation: Callable):
 var key=game.Crosswinds.stop_scene(game.info())
 if key.is_empty() or not game.trials.flags.crosswinds:return
 var matches=game.info().get("site_scenes",[]).filter(func(site):return site.id==key)
 if matches.is_empty():return
 var site=matches[0]
 var fixture=preload("res://scripts/windbreak_fixture.gd").new()
 fixture.name="WindbreakFixture"
 fixture.point=game.Winch.point(site.position)
 world.add_child(fixture)
 fixture.position=Vector3(fixture.point.x+.30,elevation.call(fixture.point),fixture.point.y-.42)
 fixture.rotation.y=.36
 fixture.construct(scenery)
 fixture.set_height(1.0 if game.site_scene_seen(site) else 0.0)

func construct(scenery):
 var timber=Color("6c513c")
 for edge in [-1.0,1.0]:
  var x=edge*WIDTH*.5
  scenery.block(self,Vector3(x,POST_HEIGHT*.5,0),Vector3(.056,POST_HEIGHT,.056),timber)
  scenery.block(self,Vector3(x,.071,0),Vector3(.135,.142,.16),Color("8c8270"))
 scenery.block(self,Vector3(0,POST_HEIGHT-.025,0),Vector3(WIDTH+.07,.038,.048),timber)
 canvas=Cloth.new();add_child(canvas)
 canvas.configure(Vector2(WIDTH,HEIGHT),Color("dec690"),false)
 roller=scenery.cylinder(self,Vector3.ZERO,WIDTH,.046,Color("a58257"))
 roller.rotation.z=PI*.5

func set_height(progress: float):
 canvas.position=Vector3(-WIDTH*.5,lerpf(.18,RAISED_HEIGHT,progress),0)
 canvas.scale.y=lerpf(.045,1.0,progress)
 roller.position=Vector3(0,lerpf(.18,RAISED_HEIGHT-HEIGHT*.5,progress),0)
 roller.scale.x=lerpf(1.0,.62,progress)
 roller.scale.z=roller.scale.x

func refresh_sight(game,seen: Dictionary):
 visible=not game.Fog.active(game) or seen.has(point)

func raise_canvas() -> Tween:
 var motion=create_tween()
 motion.tween_method(set_height,0.0,1.0,RAISE_DURATION).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
 return motion
