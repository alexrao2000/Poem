extends RefCounted
## Original open folio: two splayed covers, page blocks and a shared printed
## page texture. The glyphs are geometric decoration, not borrowed game text.
const Blades=preload("res://scripts/weapon_blades.gd")
const PAGE_SECTIONS=8
const PAGE_HALF_HEIGHT=.134
const PAGE_BACK=-.013
static var leather: ArrayMesh
static var paper: StandardMaterial3D
static var paper_edges: StandardMaterial3D
static var leaves: Dictionary={}

static func page_material() -> StandardMaterial3D:
 if paper!=null:return paper
 var image=Image.create(128,192,false,Image.FORMAT_RGBA8);image.fill(Color("e1d3ae"))
 var ink=Color("50565a");var faint=Color("998366")
 for y in range(192):
  var edge=minf(float(y),191-y)/18.0
  if edge<1:image.fill_rect(Rect2i(0,y,128,1),Color("baaa83").lerp(Color("e1d3ae"),edge))
 image.fill_rect(Rect2i(15,14,1,163),faint);image.fill_rect(Rect2i(111,14,1,163),faint)
 # A small lozenge above two groups of uneven strokes reads as manuscript.
 for y in range(22,49):
  var half=13-absi(y-35)
  if half>0:
   image.set_pixel(64-half,y,ink);image.set_pixel(64+half,y,ink)
 image.fill_rect(Rect2i(62,29,4,13),ink)
 for i in range(10):
  var y=60+i*10+(7 if i>4 else 0)
  var width=62-(i*17)%23
  image.fill_rect(Rect2i(29,y,width,2),ink)
  for mark in range(3):image.fill_rect(Rect2i(32+mark*18+(i%3)*2,y-2,2,5),ink)
 image.generate_mipmaps()
 paper=StandardMaterial3D.new();paper.albedo_texture=ImageTexture.create_from_image(image)
 paper.albedo_color=Color("e6d4b5")
 paper.roughness=1;paper.diffuse_mode=BaseMaterial3D.DIFFUSE_TOON
 paper.set_meta("no_character_outline",true)
 return paper

static func edge_material() -> StandardMaterial3D:
 if paper_edges!=null:return paper_edges
 var image=Image.create(16,48,false,Image.FORMAT_RGBA8);image.fill(Color("cfbd92"))
 for row in [4,10,16,25,32,40,46]:
  var ink=Color("a68f6b") if row%2==0 else Color("bda77d")
  image.fill_rect(Rect2i(0,row,16,1),ink)
 image.generate_mipmaps()
 paper_edges=StandardMaterial3D.new();paper_edges.albedo_texture=ImageTexture.create_from_image(image)
 paper_edges.roughness=1.0;paper_edges.diffuse_mode=BaseMaterial3D.DIFFUSE_TOON
 paper_edges.set_meta("no_character_outline",true)
 return paper_edges

static func cover_mesh() -> ArrayMesh:
 if leather==null:
  var outline=PackedVector2Array([Vector2(-.108,-.137),Vector2(-.095,-.150),Vector2(.095,-.150),Vector2(.108,-.137),
   Vector2(.108,.137),Vector2(.095,.150),Vector2(-.095,.150),Vector2(-.108,.137)])
  leather=Blades.beveled(outline,.0125,.004)
 return leather

static func page_point(side: int,along: float,height: float,front=true) -> Vector3:
 var depth=-.039-.006*sin(along*PI)-.002*along if front else PAGE_BACK
 return Vector3(side*lerpf(.013,.203,along),height,depth)

static func page_quad(surface: SurfaceTool,points: Array,uv: Array,outward: Vector3):
 var normal: Vector3=(points[2]-points[0]).cross(points[1]-points[0]).normalized()
 var reverse=normal.dot(outward)<0.0
 if reverse:normal=-normal
 for index in ([0,2,1,0,3,2] if reverse else [0,1,2,0,2,3]):
  surface.set_normal(normal)
  surface.set_uv(uv[index])
  surface.add_vertex(points[index])

static func page_meshes(side: int) -> Dictionary:
 if leaves.has(side):return leaves[side]
 var print_surface=SurfaceTool.new();print_surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 var edges=SurfaceTool.new();edges.begin(Mesh.PRIMITIVE_TRIANGLES)
 for section in PAGE_SECTIONS:
  var low=float(section)/PAGE_SECTIONS;var high=float(section+1)/PAGE_SECTIONS
  var u0=low if side>0 else 1.0-low;var u1=high if side>0 else 1.0-high
  page_quad(print_surface,[page_point(side,low,-PAGE_HALF_HEIGHT),page_point(side,high,-PAGE_HALF_HEIGHT),
   page_point(side,high,PAGE_HALF_HEIGHT),page_point(side,low,PAGE_HALF_HEIGHT)],
   [Vector2(u0,1.0),Vector2(u1,1.0),Vector2(u1,0.0),Vector2(u0,0.0)],Vector3.FORWARD)
  page_quad(edges,[page_point(side,low,-PAGE_HALF_HEIGHT,false),page_point(side,high,-PAGE_HALF_HEIGHT,false),
   page_point(side,high,PAGE_HALF_HEIGHT,false),page_point(side,low,PAGE_HALF_HEIGHT,false)],
   [Vector2(low,0.0),Vector2(high,0.0),Vector2(high,1.0),Vector2(low,1.0)],Vector3.BACK)
  for end in [-1,1]:
   var height=PAGE_HALF_HEIGHT*end
   page_quad(edges,[page_point(side,low,height,false),page_point(side,high,height,false),
    page_point(side,high,height),page_point(side,low,height)],
    [Vector2(low,0.0),Vector2(high,0.0),Vector2(high,1.0),Vector2(low,1.0)],Vector3.UP*end)
 var edge_uv=[Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN]
 for end in [0.0,1.0]:
  page_quad(edges,[page_point(side,end,-PAGE_HALF_HEIGHT,false),page_point(side,end,PAGE_HALF_HEIGHT,false),
   page_point(side,end,PAGE_HALF_HEIGHT),page_point(side,end,-PAGE_HALF_HEIGHT)],
   edge_uv,Vector3.RIGHT*side*(end*2.0-1.0))
 leaves[side]={"face":print_surface.commit(),"edges":edges.commit()}
 return leaves[side]

static func build(fighters,hand: Node3D,gold: Color,cover=Color("344d65"),ribbon=Color("8b4b4d")):
 var book=fighters.joint(hand,"Spellbook",Vector3(0,0,-.03))
 fighters.geo.block(book,Vector3(0,0,.015),Vector3(.035,.30,.045),gold)
 for side in [-1,1]:
  var leaf=fighters.joint(book,"LeftLeaf" if side<0 else "RightLeaf",Vector3(side*.012,0,0));leaf.rotation.y=side*.25
  var binding=fighters.geo.mesh(leaf,cover_mesh(),Vector3(side*.11,0,0),Vector3.ONE,fighters.geo.material(cover))
  binding.name="LeatherCover";binding.rotation.x=PI/2
  var pages=page_meshes(side)
  fighters.geo.mesh(leaf,pages.edges,Vector3.ZERO,Vector3.ONE,edge_material()).name="PaperEdges"
  fighters.geo.mesh(leaf,pages.face,Vector3.ZERO,Vector3.ONE,page_material()).name="PrintedPage"
  for end in [-1,1]:fighters.geo.block(leaf,Vector3(side*.20,end*.13,-.016),Vector3(.035,.038,.008),gold)
 # A narrow ribbon projects below the binding, away from the open page plane.
 fighters.geo.block(book,Vector3(.018,-.19,.015),Vector3(.018,.10,.006),ribbon)
