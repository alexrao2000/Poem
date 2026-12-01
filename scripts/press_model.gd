extends RefCounted
## A travelling platen press divided into its four occupied squares. Matching
## bed rails meet at the tile edges; each removable machine part has its own
## silhouette and the captain occupies the fourth corner.

const IRON=Color("364348")
const BRASS=Color("b29353")
const OAK=Color("765039")
const EDGE=Color("aa7950")
const PAPER=Color("ecdcb5")
const PATINA=Color("567671")
static var beam: ArrayMesh
static var rim: TorusMesh

static func cut_frame() -> ArrayMesh:
	var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rim_points=[Vector2(-.44,-.5),Vector2(.44,-.5),Vector2(.5,-.44),Vector2(.5,.44),Vector2(.44,.5),Vector2(-.44,.5),Vector2(-.5,.44),Vector2(-.5,-.44)]
	var rings=[]
	for cut in [Vector2(.94,-.5),Vector2(1,-.41),Vector2(1,.41),Vector2(.94,.5)]:
		var loop=[]
		for p in rim_points:loop.append(Vector3(p.x*cut.x,cut.y,p.y*cut.x))
		rings.append(loop)
	for index in rim_points.size():
		var next=(index+1)%rim_points.size()
		for band in 3:
			var a=rings[band][index];var b=rings[band][next];var c=rings[band+1][next];var d=rings[band+1][index]
			facet(surface,a,b,c);facet(surface,a,c,d)
		facet(surface,Vector3.UP*.5,rings[3][index],rings[3][next])
		facet(surface,Vector3.DOWN*.5,rings[0][next],rings[0][index])
	return surface.commit()

static func facet(surface: SurfaceTool,a: Vector3,b: Vector3,c: Vector3):
	var normal=(c-a).cross(b-a).normalized()
	for p in [a,b,c]:surface.set_normal(normal);surface.add_vertex(p)

static func timber(scenery,parent: Node3D,point: Vector3,extent: Vector3,paint: Color) -> MeshInstance3D:
	if beam==null:beam=cut_frame()
	return scenery.mesh(parent,beam,point,extent,scenery.material(paint))

static func build(scenery,visual: Node3D,role: String,direction: Vector2i):
	var frame=Node3D.new();frame.name="PressCarriage";visual.add_child(frame)
	frame.scale=Vector3(direction.x,1,direction.y)
	for side in [-1,1]:
		timber(scenery,frame,Vector3(side*.35,.10,0),Vector3(.12,.18,.98),OAK)
		timber(scenery,frame,Vector3(0,.19,side*.32),Vector3(.95,.11,.14),EDGE)
		scenery.cylinder(frame,Vector3(side*.35,.254,.32),.024,.033,BRASS)
	for end in [-1,1]:
		for side in [-1,1]:
			timber(scenery,frame,Vector3(side*.351,.12,end*.39),Vector3(.139,.18,.048),IRON)
	match role:
		"captain":
			for i in 5:timber(scenery,frame,Vector3(0,.22,-.36+.18*i),Vector3(.9,.07,.17),OAK)
			for sign_x in [-1,1]:timber(scenery,frame,Vector3(sign_x*.42,.38,.42),Vector3(.06,.36,.06),BRASS)
			timber(scenery,frame,Vector3(0,.53,.42),Vector3(.88,.045,.045),BRASS)
		"wheel":
			for post in [-1,1]:
				timber(scenery,frame,Vector3(0,.41,post*.25),Vector3(.12,.55,.12),OAK)
			if rim==null:
				rim=TorusMesh.new();rim.inner_radius=.281;rim.outer_radius=.339;rim.rings=32;rim.ring_segments=8
			var wheel=Node3D.new();frame.add_child(wheel);wheel.position=Vector3(0,.57,-.26)
			wheel.rotation.x=PI*.5
			scenery.mesh(wheel,rim,Vector3.ZERO,Vector3.ONE,scenery.material(IRON))
			for i in 4:
				var spoke=timber(scenery,wheel,Vector3.ZERO,Vector3(.041,.043,.57),BRASS)
				spoke.rotation.y=PI*.25*i
				scenery.cylinder(wheel,Vector3(.21*sin(spoke.rotation.y),.012,.21*cos(spoke.rotation.y)),.05,.032,PATINA)
			scenery.cylinder(wheel,Vector3.ZERO,.14,.085,PATINA)
			scenery.cylinder(wheel,Vector3(0,.083,0),.036,.050,BRASS)
			scenery.cylinder(wheel,Vector3(.23,.10,.18),.20,.039,EDGE)
		"bed":
			timber(scenery,frame,Vector3(0,.3,0),Vector3(.82,.11,.79),IRON)
			timber(scenery,frame,Vector3(0,.367,.13),Vector3(.68,.026,.41),BRASS)
			for i in 3:
				var page=Node3D.new();frame.add_child(page);page.position=Vector3(-.215+i*.215,.397,.13);page.rotation.y=(i-1)*.10
				timber(scenery,page,Vector3.ZERO,Vector3(.213,.012,.35),PAPER)
				for line in 4:
					var width=.11 if line==3 else .162
					timber(scenery,page,Vector3((width-.162)*.5,.007,-.083+.042*line),Vector3(width,.001,.008),OAK)
				if i==2:scenery.cylinder(page,Vector3(.055,.008,.105),.003,.023,Color("9d403b"))
			for i in 5:
				var letter=timber(scenery,frame,Vector3(-.29+.14*i,.385,-.19),Vector3(.095,.10,.13),BRASS)
				letter.rotation.y=(i%2-.5)*.13
				timber(scenery,frame,Vector3(-.29+.14*i,.44,-.19),Vector3(.058,.012,.018),IRON)
				timber(scenery,frame,Vector3(-.305+.14*i,.44,-.19),Vector3(.015,.012,.076),IRON)
		"latch":
			for sign_x in [-1,1]:
				timber(scenery,frame,Vector3(sign_x*.30,.50,0),Vector3(.12,.66,.16),OAK)
			timber(scenery,frame,Vector3(0,.81,0),Vector3(.74,.14,.22),EDGE)
			for end in [-1,1]:
				timber(scenery,frame,Vector3(end*.30,.72,0),Vector3(.14,.08,.19),PATINA)
				scenery.cylinder(frame,Vector3(end*.30,.895,0),.03,.046,BRASS)
			scenery.cylinder(frame,Vector3(0,.89,0),.12,.073,PATINA)
			scenery.cylinder(frame,Vector3(0,.59,0),.31,.067,IRON)
			for i in 4:scenery.cylinder(frame,Vector3(0,.49+i*.065,0),.025,.089,BRASS)
			timber(scenery,frame,Vector3(0,.42,.02),Vector3(.55,.09,.40),IRON)
			var arm=timber(scenery,frame,Vector3(.03,.94,0),Vector3(.62,.051,.058),BRASS);arm.rotation.y=.36
			for end in [-1,1]:scenery.cylinder(frame,Vector3(.03+end*.28,.951,-end*.10),.08,.034,OAK)
