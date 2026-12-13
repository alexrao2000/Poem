extends Node3D

const Cloth=preload("res://scripts/wind_cloth.gd")
const WIDTH=.76
const HEIGHT=.78
const POST_HEIGHT=1.56
const RAISED_HEIGHT=1.13
const RAISE_DURATION=.57
const MAP_OFFSET=Vector2(.30,-.42)
const MAP_HEADING=.36
const ARENA_RADIUS=2.8

var point: Vector2i
var canvas: Node3D
var roller: Node3D

static func linked_site(game) -> Dictionary:
 var key=game.Crosswinds.stop_scene(game.info())
 if key.is_empty() or not game.trials.flags.crosswinds:return {}
 for site in game.info().get("site_scenes",[]):
  if site.id==key:return site
 return {}

static func build(scenery,world: Node3D,game,elevation: Callable):
 var site=linked_site(game)
 if site.is_empty():return
 var tile=game.Winch.point(site.position)
 var position=Vector3(tile.x+MAP_OFFSET.x,elevation.call(tile),tile.y+MAP_OFFSET.y)
 var fixture=place(scenery,world,position,MAP_HEADING,1.0,game.site_scene_seen(site))
 fixture.point=tile

static func arena_context(game,midpoint: Vector2,axis: Vector2) -> Dictionary:
 var site=linked_site(game)
 if site.is_empty():return {}
 var tile=game.Winch.point(site.position)
 var offset=Vector2(tile)+MAP_OFFSET-midpoint
 if offset.length_squared()>ARENA_RADIUS*ARENA_RADIUS:return {}
 if game.Fog.active(game) and not game.Fog.sight(game).has(tile):return {}
 var horizontal=offset.dot(axis)
 if is_zero_approx(horizontal):horizontal=offset.cross(axis)
 var side=-1.0 if horizontal<0.0 else 1.0
 return {"x":side*clampf(absf(horizontal)*1.65+2.45,2.45,4.40),"raised":game.site_scene_seen(site)}

static func arena(scenery,parent: Node3D,center: Vector3,context: Dictionary,deck: bool):
 var depth=-1.86 if deck else -3.85
 place(scenery,parent,center+Vector3(context.x,0,depth),-.16,1.35,context.raised)

static func transfer(source: Node3D,destination: Node3D):
 var original=source.get_node_or_null("WindbreakFixture")
 var counterpart=destination.get_node_or_null("WindbreakFixture")
 if original!=null and counterpart!=null:counterpart.canvas.seek_phase(original.canvas.phase)

static func place(scenery,parent: Node3D,at: Vector3,heading: float,size: float,raised: bool):
 var fixture=preload("res://scripts/windbreak_fixture.gd").new()
 fixture.name="WindbreakFixture"
 fixture.position=at
 fixture.rotation.y=heading
 fixture.scale=Vector3.ONE*size
 parent.add_child(fixture)
 fixture.construct(scenery)
 fixture.set_height(1.0 if raised else 0.0)
 return fixture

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
