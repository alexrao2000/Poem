extends Node3D
# Chapter atmosphere uses a private seed and shared instanced meshes.
# Greywood rain leaves rings at the end of the same fall cycle.
const THEMES=["village","river","forest","abbey","road","harbor","mountain","aqueduct","observatory","furnace","castle","engine","snow","crosswinds"]
const RIPPLE_DURATION=.22
const PASS_SNOW_WIND=Vector2(.96,.28)
const GUST_FREQUENCY=1.60
static var unit_quad: QuadMesh
static var appearances: Dictionary={}
static var ripple_mesh: ArrayMesh
static var ripple_material: StandardMaterial3D
var kind="dust"
var extent=Vector3(20,3,16)
var states: Array=[]
var cloud: MultiMeshInstance3D
var elapsed=0.0
var instance_buffer=PackedFloat32Array()
var ripples: MultiMeshInstance3D
var ripple_buffer=PackedFloat32Array()
var snow_direction=Vector2.ZERO
var wind_direction=Vector2.RIGHT
var crosswind=false

func configure(theme: String,dimensions: Vector3,arena=false,seed_value=0,downpour=false,wind=Vector2.ZERO):
 name="AmbientDrift";extent=dimensions
 snow_direction=wind
 crosswind=theme=="crosswinds"
 wind_direction=wind.normalized() if crosswind and not wind.is_zero_approx() else Vector2.RIGHT
 match theme:
  "forest":kind="rain"
  "snow":kind="snow"
  "mountain","crosswinds":kind="wind"
  "road":kind="leaves"
  "furnace","engine":kind="embers"
  "observatory":kind="aether"
  _:kind="dust"
 var count=(26 if arena else 18) if kind=="leaves" else (32 if arena else 22) if kind=="embers" else (24 if arena else 14)
 if kind=="rain":
  count=84 if arena else 36
  if downpour:count+=48 if arena else 36
 elif kind=="snow":count=104 if arena else 84
 var random=RandomNumberGenerator.new();random.seed=7139+maxi(0,THEMES.find(theme))*4096+int(seed_value)
 var style=appearance_for(kind)
 cloud=MultiMeshInstance3D.new();cloud.name="DriftInstances";add_child(cloud)
 cloud.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;cloud.material_override=style.material
 var instances=MultiMesh.new();instances.transform_format=MultiMesh.TRANSFORM_3D;instances.use_colors=true
 instances.mesh=style.mesh;instances.instance_count=count
 instances.custom_aabb=AABB(Vector3(-extent.x*.5,-.2,-extent.z*.5),extent+Vector3(0,.4,0));cloud.multimesh=instances
 instance_buffer.resize(count*16)
 for i in range(count):
  var color=Color("c4ac75") if kind=="leaves" else Color("f4af66") if kind=="embers" else Color("b3d4dc") if kind=="aether" else Color("e7dcc1")
  if kind=="rain":
   color=Color("d2e4ef").lerp(Color("c5d3df"),random.randf())
   states.append({"x":random.randf_range(-.42,.42),"z":random.randf_range(-.42,.42),"phase":random.randf(),"life":random.randf_range(.66,1.10),"scale":random.randf_range(.76,1.1),"color":color})
  elif kind=="snow":
   color=Color("ffffff").lerp(Color("c6e1ef"),random.randf_range(.1,.68))
   states.append({"x":random.randf_range(-.37,.37),"z":random.randf_range(-.43,.43),"phase":random.randf(),
    "life":random.randf_range(2.4,4.5),"scale":random.randf_range(.030,.087),"spin":random.randf_range(-PI,PI),"color":color})
  elif kind=="wind":
   color=Color("d3e0e1").lerp(Color("a4babf"),random.randf())
   states.append({"x":random.randf_range(-.14,.14),"z":random.randf_range(-.35,.35),"phase":random.randf(),
    "life":random.randf_range(3.6,5.6)*(.56 if crosswind else 1.0),"scale":random.randf_range(.11,.19),"height":random.randf_range(.26,.83),
    "spin":random.randf_range(-2,2),"color":color})
  else:
   color=color.lerp(Color("efdab3"),random.randf_range(0,.25))
   states.append({"x":random.randf_range(-.23,.23),"z":random.randf_range(-.35,.35),"phase":random.randf(),"life":random.randf_range(7,12) if kind=="leaves" else random.randf_range(5,9),"spin":random.randf_range(-2,2),"scale":random.randf_range(.09,.14) if kind=="leaves" else random.randf_range(.04,.075),"color":color})
  # Color and most transform components stay fixed for the life of the cloud.
  var offset=i*16
  var fixed_scale=Vector3.ONE*states[i].scale
  if kind=="wind":fixed_scale*=Vector3(1,.70,1)
  elif kind=="snow" and not snow_direction.is_zero_approx():fixed_scale*=1.18
  write_basis(offset,Basis.from_euler(Vector3.ZERO).scaled(fixed_scale))
  instance_buffer[offset+12]=color.r
  instance_buffer[offset+13]=color.g
  instance_buffer[offset+14]=color.b
 if kind=="rain":configure_ripples()
 update_particles()

func configure_ripples():
 if ripple_mesh==null:
  var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
  var bands=[.78,.89,1.0]
  for side in range(12):
   var a=TAU*side/12;var b=TAU*(side+1)/12
   var left=Vector3(cos(a),0,sin(a));var right=Vector3(cos(b),0,sin(b))
   for band in range(2):
    var points=[left*bands[band],right*bands[band],right*bands[band+1],left*bands[band+1]]
    for corner in [0,1,2,0,2,3]:
     var middle_band=(corner<2)==(band==1)
     surface.set_color(Color(1,1,1,1.0 if middle_band else 0.0))
     surface.add_vertex(points[corner])
  ripple_mesh=surface.commit()
  ripple_material=StandardMaterial3D.new()
  ripple_material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  ripple_material.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
  ripple_material.vertex_color_use_as_albedo=true;ripple_material.vertex_color_is_srgb=true
  ripple_material.cull_mode=BaseMaterial3D.CULL_DISABLED;ripple_material.disable_fog=true
 ripples=MultiMeshInstance3D.new();ripples.name="RainRipples";add_child(ripples)
 ripples.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;ripples.material_override=ripple_material
 var instances=MultiMesh.new();instances.transform_format=MultiMesh.TRANSFORM_3D;instances.use_colors=true
 instances.mesh=ripple_mesh;instances.instance_count=states.size()
 instances.custom_aabb=AABB(Vector3(-extent.x*.5,-.01,-extent.z*.5),Vector3(extent.x,.08,extent.z))
 ripples.multimesh=instances
 ripple_buffer.resize(states.size()*16)
 for i in states.size():
  var offset=i*16
  var point=particle_position(states[i],1)
  ripple_buffer[offset+3]=point.x;ripple_buffer[offset+7]=.018;ripple_buffer[offset+11]=point.z
  ripple_buffer[offset+5]=1
  ripple_buffer[offset+12]=states[i].color.r
  ripple_buffer[offset+13]=states[i].color.g
  ripple_buffer[offset+14]=states[i].color.b

static func appearance_for(particle_kind: String) -> Dictionary:
 var additive=particle_kind in ["embers","aether"]
 var style="additive" if additive else particle_kind if particle_kind in ["rain","leaves"] else "radial"
 if appearances.has(style):return appearances[style]
 var paint=StandardMaterial3D.new();paint.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 paint.vertex_color_use_as_albedo=true;paint.vertex_color_is_srgb=true;paint.cull_mode=BaseMaterial3D.CULL_DISABLED
 paint.roughness=1;paint.disable_fog=true
 var shape: Mesh
 if style=="leaves":
  shape=leaf_mesh();paint.diffuse_mode=BaseMaterial3D.DIFFUSE_TOON
 else:
  paint.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  paint.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED;paint.billboard_keep_scale=true
  if style=="rain":shape=rain_mesh()
  else:
   if unit_quad==null:
    unit_quad=QuadMesh.new();unit_quad.size=Vector2.ONE
   shape=unit_quad
   paint.albedo_texture=preload("res://scripts/combat_impact.gd").radial_texture()
  if additive:paint.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
 var appearance={"mesh":shape,"material":paint}
 appearances[style]=appearance
 return appearance

static func leaf_mesh() -> ArrayMesh:
 var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 var points=[Vector3(-.26,0,0),Vector3(0,.7,0),Vector3(.26,0,0),Vector3(0,-.55,0)]
 for i in range(4):
  for point in [points[i],points[(i+1)%4],Vector3(0,0,-.07)]:surface.add_vertex(point)
 surface.generate_normals();return surface.commit()

static func rain_mesh() -> ArrayMesh:
 var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 var corners=[Vector3(-.068,.22,0),Vector3(-.045,.22,0),Vector3(.086,-.21,0),Vector3(.062,-.21,0)]
 for index in [0,1,2,0,2,3]:
  surface.set_color(Color(1,1,1,.10 if index<2 else 1))
  surface.add_vertex(corners[index])
 surface.generate_normals();return surface.commit()

func particle_position(state: Dictionary,phase: float) -> Vector3:
 if kind=="rain":
  return Vector3((state.x+(phase-.5)*.044)*extent.x,.15+(1-phase)*(extent.y-.3),state.z*extent.z)
 if kind=="snow":
  if not snow_direction.is_zero_approx():
   var age=phase*state.life
   # Integrate the common gust over each flake's own time in the air.
   var gust=(cos((elapsed-age)*GUST_FREQUENCY)-cos(elapsed*GUST_FREQUENCY))/GUST_FREQUENCY
   var advance=(phase-.5)*3.8+gust*.62
   var sway=.10*sin(phase*TAU+state.spin)
   var drift=snow_direction*advance+snow_direction.orthogonal()*sway
   return Vector3(state.x*extent.x+drift.x,.11+(1-phase)*(extent.y-.22),state.z*extent.z*.66+drift.y)
  var sway=sin(phase*TAU+state.spin)*.014
  return Vector3((state.x+(phase-.5)*.20+sway)*extent.x,.11+(1-phase)*(extent.y-.22),(state.z+sway*.6)*extent.z)
 if kind=="wind":
  var lift=.18+.18*sin(phase*TAU+state.spin)
  var base=Vector2(state.x*extent.x,state.z*extent.z)
  var travel=wind_direction*((phase-.5)*.64*extent.x)+wind_direction.orthogonal()*(.064*sin(phase*TAU)*extent.z)
  return Vector3(base.x+travel.x,state.height+lift,base.y+travel.y)
 var height=(1-phase) if kind=="leaves" else phase
 return Vector3((state.x+(phase-.5)*.42)*extent.x,.15+height*(extent.y-.3),(state.z+sin(phase*TAU+state.spin)*.08)*extent.z)

func update_particles():
 var opacity=.23 if kind=="rain" else .7 if kind=="leaves" else .65 if kind=="embers" else .35
 if kind=="wind":opacity=.48 if crosswind else .27
 elif kind=="snow":opacity=.76
 for i in range(states.size()):
  var state=states[i];var phase=fposmod(state.phase+elapsed/state.life,1)
  var offset=i*16
  if kind=="leaves":
   var rotation=Vector3(phase*TAU+state.spin,phase*TAU*state.spin,state.spin)
   write_basis(offset,Basis.from_euler(rotation).scaled(Vector3.ONE*state.scale))
  elif kind=="wind":
   var dimensions=Vector3.ONE*state.scale
   dimensions*=Vector3(5.2+sin(phase*PI)*2.0,.70,1)
   instance_buffer[offset]=dimensions.x
  var point=particle_position(state,phase)
  instance_buffer[offset+3]=point.x
  instance_buffer[offset+7]=point.y
  instance_buffer[offset+11]=point.z
  instance_buffer[offset+15]=smoothstep(0,.12,phase)*(1-smoothstep(.82,1,phase))*opacity
  if ripples!=null:
   var age=phase*state.life
   var radius=lerpf(.038,.215,smoothstep(0,RIPPLE_DURATION,age))*state.scale
   ripple_buffer[offset]=radius;ripple_buffer[offset+10]=radius
   ripple_buffer[offset+15]=smoothstep(0,.025,age)*(1-smoothstep(.045,RIPPLE_DURATION,age))*.37
 cloud.multimesh.buffer=instance_buffer
 if ripples!=null:ripples.multimesh.buffer=ripple_buffer

func write_basis(offset: int,basis: Basis):
 # MultiMesh's bulk layout stores each transform in three rows before RGBA.
 for row in range(3):
  var start=offset+row*4
  instance_buffer[start]=basis.x[row]
  instance_buffer[start+1]=basis.y[row]
  instance_buffer[start+2]=basis.z[row]

func seek_elapsed(value: float):
 elapsed=value
 update_particles()

func _process(dt):
 if not is_visible_in_tree() or cloud==null:return
 elapsed+=dt;update_particles()
