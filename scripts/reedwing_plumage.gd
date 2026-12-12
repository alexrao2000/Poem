extends Node3D
## One continuous wingbeat carries the tucked mount through the exchange.
const Stride=preload("res://scripts/mount_stride.gd")
const SWEEP_POSES=["advance","charge_advance","evade","dodge","lunge"]
const DIVE_POSES=["windup","critical_windup","strike","critical_strike","charge_strike","thrust"]
const LAND_POSES=["fall","fall_impact","fall_rest","down","defeat"]
static var meshes: Dictionary={}
static var plumage: StandardMaterial3D
var rig: Node3D
var wings: Array[MeshInstance3D]=[]
var spread=.64
var phase=.4
var tuck=1.0

static func attach(horse: Node3D,driver: Node3D):
	var feathers=preload("res://scripts/reedwing_plumage.gd").new()
	feathers.name="ReedwingPlumage";feathers.rig=driver
	feathers.process_priority=-1
	horse.add_child(feathers);feathers.position=Vector3(0,.19,-.22)
	feathers.set_meta("dynamic",true)
	if meshes.is_empty():
		for side in [-1,1]:meshes[side]=wing_mesh(side)
		plumage=StandardMaterial3D.new();plumage.cull_mode=BaseMaterial3D.CULL_DISABLED
		plumage.set_meta("no_character_outline",true)
		plumage.vertex_color_use_as_albedo=true;plumage.vertex_color_is_srgb=true;plumage.roughness=.86
	for side in [-1,1]:
		var wing=MeshInstance3D.new();wing.name="LeftWing" if side==-1 else "RightWing"
		wing.mesh=meshes[side];wing.material_override=plumage;wing.set_meta("dynamic",true)
		wing.position.x=side*.19
		feathers.add_child(wing);feathers.wings.append(wing)
	driver.air_lift=.55
	feathers._process(0.0)
	return feathers

static func face(surface: SurfaceTool,a: Vector3,b: Vector3,c: Vector3,up: bool,color: Color):
	var normal=(b-a).cross(c-a).normalized()
	var points=[a,c,b]
	if (normal.y>0)!=up:
		normal=-normal;points=[a,b,c]
	for point in points:
		surface.set_normal(normal);surface.set_color(color);surface.add_vertex(point)

static func feather(surface: SurfaceTool,side: int,root: Vector3,tip: Vector3,width: float,upper: Color,lower: Color):
	var axis=tip-root
	var across=Vector3(-axis.z,0,axis.x).normalized()*width
	var mirror=Vector3(side,1,1)
	var previous=[]
	var fractions=[0.0,.16,.35,.56,.76,.91,1.0]
	var widths=[.09,.54,.92,1.0,.77,.40,.025]
	for i in fractions.size():
		var f=float(fractions[i]);var w=float(widths[i]);var arch=sin(PI*f)
		var center=root.lerp(tip,f)+Vector3.UP*.041*arch+across*.19*arch
		var vane=[(center-across*.76*w)*mirror,(center+Vector3.UP*(.004+.032*w))*mirror,
			(center+across*w)*mirror,(center-Vector3.UP*(.003+.019*w))*mirror]
		if i>0:
			var light=upper.lerp(lower,.23*f*f)
			var colors=[light,light.lerp(lower,.32),lower,lower.lerp(upper,.15)]
			for band in 4:
				var next=(band+1)%4
				face(surface,previous[band],vane[band],vane[next],band<2,colors[band])
				face(surface,previous[band],vane[next],previous[next],band<2,colors[band])
		previous=vane

static func wing_mesh(side: int) -> ArrayMesh:
	var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var slate=Color("63777e");var cream=Color("efdfbc");var russet=Color("ad7352")
	for i in range(9):
		var f=i/8.0
		var base=Vector3(.16+.43*f,.08+.13*f,-.10+.05*f)
		var tip=Vector3(.46+1.02*f,-.32+.30*f,.96-.54*f)
		feather(surface,side,base,tip,.179-f*.046,russet.lerp(cream,f*.72),slate.lerp(russet,f*.63))
	for i in range(8):
		var f=i/7.0
		feather(surface,side,Vector3(.08+.43*f,.116+.13*f,-.12),Vector3(.30+.98*f,-.13+.25*f,.59-.40*f),.154,cream.lerp(Color("c3c7b9"),f*.5),Color("a8aca0"))
	feather(surface,side,Vector3.ZERO,Vector3(.73,.285,-.16),.23,cream,Color("d5c4a8"))
	return surface.commit()

func leg_pose(index: int) -> Vector2:
	var fore=index%2==0
	var swing=sin(phase-float(index)*.32)
	return Stride.angles(Vector2((.24 if fore else .36)+.043*swing,(.47 if fore else .60)+.031*swing),index)

func _process(delta: float):
	if delta>0.0 and not is_visible_in_tree():return
	var pose=rig.pose_name
	var sweeping=pose in SWEEP_POSES
	var diving=pose in DIVE_POSES
	var landing=pose in LAND_POSES
	phase=fposmod(phase+delta*(8.4 if sweeping else 4.9),TAU)
	var beat=sin(phase)-.19*sin(phase*2)
	var opening=.97 if sweeping else .79 if diving else .64
	spread=lerpf(spread,.08 if landing else opening,1.0-exp(-delta*9))
	tuck=lerpf(tuck,0.0 if landing else 1.0,1.0-exp(-delta*10))
	var altitude=.81 if sweeping else .25 if diving else .53
	var lift=(altitude+.063*beat)*tuck
	rig.air_lift=lerpf(rig.air_lift,lift,1.0-exp(-delta*10))
	for i in wings.size():
		var side=-1 if i==0 else 1
		wings[i].rotation=Vector3(.09+beat*.06,side*(-.95+spread*.91),side*(.15+spread*(.18+beat*.52)))
