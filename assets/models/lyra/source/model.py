"""Build Lyra's original skin and clothing on the shared combat armature.

Run from the project root with Blender's background Python API. The final
blend scene preserves the editable model, material slots and named weights.
"""
import math
import sys
from pathlib import Path

import bpy
from mathutils import Vector

TAU = math.tau
ROOT = Path(sys.argv[sys.argv.index("--") + 1]).resolve()
PAINT = Path(sys.argv[sys.argv.index("--") + 2]).resolve()
OUT = ROOT / "assets/models/lyra"
SOURCE = OUT / "source"

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=str(ROOT / "assets/models/quaternius/duelist_female.gltf"))
ARMATURE = next(obj for obj in bpy.data.objects if obj.type == "ARMATURE")
for obj in list(bpy.data.objects):
    if obj.type == "MESH":
        bpy.data.objects.remove(obj, do_unlink=True)
ARMATURE.animation_data_clear()
for track in list(bpy.data.actions):
    bpy.data.actions.remove(track)

def bone(name):
    return ARMATURE.matrix_world @ ARMATURE.data.bones[name].head_local

def color(hex_value):
    def convert(c):
        return c / 12.92 if c < .04045 else ((c + .055) / 1.055) ** 2.4
    return tuple(convert(int(hex_value[i:i+2], 16) / 255) for i in (0, 2, 4))

def material(name, tint, roughness, metal=0):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    mat.diffuse_color = (*color(tint), 1)
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value = mat.diffuse_color
    bsdf.inputs["Roughness"].default_value = roughness
    bsdf.inputs["Metallic"].default_value = metal
    return mat

PALETTE = {
    "Face": material("LyraFace", "e7a781", .88),
    "Skin": material("Warm skin", "dfa380", .84),
    "Navy": material("Indigo wool", "365982", .89),
    "Ivory": material("Ivory mantle", "d7ccad", .94),
    "Gold": material("Antique gold", "b78b49", .48, .35),
    "Leather": material("Oxblood leather", "613b2c", .83),
    "Boot": material("Dark leather", "49342a", .78),
    "Metal": material("Blued steel", "596573", .51, .47),
    "Hair": material("Auburn", "925b3b", .76),
}
face_texture = bpy.data.images.load(str(PAINT))
face_texture.pack()
face_nodes = PALETTE["Face"].node_tree
node = face_nodes.nodes.new("ShaderNodeTexImage")
node.image = face_texture
face_nodes.links.new(node.outputs["Color"], face_nodes.nodes.get("Principled BSDF").inputs["Base Color"])

def paint_vertex(mat):
    nodes = mat.node_tree
    vertex = nodes.nodes.new("ShaderNodeVertexColor")
    vertex.layer_name = "Paint"
    nodes.links.new(vertex.outputs["Color"], nodes.nodes.get("Principled BSDF").inputs["Base Color"])

for key, mat in PALETTE.items():
    if key != "Face":
        paint_vertex(mat)

def fixed(name):
    return {name: 1.0}

def smooth(a, b, t):
    x = max(0, min(1, (t-a)/(b-a)))
    return x*x*(3-2*x)

def mix(a, b, t):
    return a + (b-a) * t

def weights(a, b, t):
    return {a: 1-t, b: t} if a != b else fixed(a)

def spine(z):
    if z < 1.12:
        return weights("pelvis", "spine_01", smooth(.95,1.11,z))
    if z < 1.24:
        return weights("spine_01", "spine_02", smooth(1.12,1.24,z))
    return weights("spine_02", "spine_03", smooth(1.24,1.39,z))

class Costume:
    def __init__(self):
        self.vertices = []
        self.faces = []
        self.points = []
        self.uv = []
        self.styles = []

    def surface(self, grid, shade, uv=None, wrapped=True, flip=False):
        start = len(self.vertices)
        width = len(grid[0])
        for row, ring in enumerate(grid):
            for col, (p, skin, pigment) in enumerate(ring):
                self.vertices.append(p)
                self.points.append((skin,pigment))
                self.uv.append(uv(p, row, col) if uv else (col/width, row/max(len(grid)-1,1)))
        for row in range(len(grid)-1):
            for col in range(width if wrapped else width-1):
                nxt = (col+1)%width
                face = (start+row*width+col,start+row*width+nxt,
                        start+(row+1)*width+nxt,start+(row+1)*width+col)
                self.faces.append(face[::-1] if flip else face)
                self.styles.append(shade(row,col) if callable(shade) else shade)

    def object(self):
        mesh = bpy.data.meshes.new("Lyra fitted geometry")
        mesh.from_pydata(self.vertices, [], self.faces, shade_flat=False)
        mesh.update()
        obj = bpy.data.objects.new("Lyra", mesh)
        bpy.context.collection.objects.link(obj)
        mesh.uv_layers.new(name="Surface UV")
        mesh.color_attributes.new(name="Paint", type="FLOAT_COLOR", domain="CORNER")
        slots = {name:i for i, name in enumerate(PALETTE)}
        for mat in PALETTE.values():
            mesh.materials.append(mat)
        pigment = []
        uv = []
        for poly, shade in zip(mesh.polygons, self.styles):
            mat = PALETTE[shade]
            poly.material_index = slots[shade]
            for i in poly.loop_indices:
                index = mesh.loops[i].vertex_index
                fac, warmth = self.points[index][1]
                rgb = tuple(min(1,max(0,fac*c + warmth*k))
                    for c,k in zip(mat.diffuse_color[:3], (.50,.19,.08)))
                pigment.extend((fac,fac,fac,1) if shade == "Face" else (*rgb,1))
                uv.extend(self.uv[index])
        mesh.color_attributes["Paint"].data.foreach_set("color", pigment)
        mesh.uv_layers["Surface UV"].uv.foreach_set("vector", uv)
        for name in sorted({n for skin,_ in self.points for n in skin}):
            group = obj.vertex_groups.new(name=name)
            for i, (sample,_) in enumerate(self.points):
                if sample.get(name,0) > 1e-5:
                    group.add([i], sample[name], "REPLACE")
        mod = obj.modifiers.new("Combat skin", "ARMATURE")
        mod.object = ARMATURE
        obj.parent = ARMATURE
        obj.matrix_parent_inverse = ARMATURE.matrix_world.inverted()
        # Each closed surface is wound away from its center. The drape keeps
        # front and back visible in glTF through its own two-sided material.
        return obj

art = Costume()

def profile(rows, shade, skin, sides=32, folded=0.0, orientation="z"):
    """Rows contain center, lateral radius and depth radius."""
    grid = []
    for j, (center, rx, ry) in enumerate(rows):
        ring = []
        for i in range(sides):
            a = TAU*i/sides
            c,s = math.cos(a),math.sin(a)
            wrinkle = folded * (math.cos(5*a+j*.84)+.53*math.cos(9*a-j*.63))
            delta = (c*(rx+wrinkle), s*(ry+wrinkle), 0) if orientation=="z" else (0,c*(rx+wrinkle),s*(ry+wrinkle))
            p = Vector(center)+Vector(delta)
            dye = .98 + .13*math.sin(a*3 + j*.91) + .07*math.sin(a*8 - j*1.89)
            ring.append((p, skin(p), (dye,0)))
        grid.append(ring)
    axis = 2 if orientation == "z" else 0
    art.surface(grid,shade,flip=rows[-1][0][axis] < rows[0][0][axis])

def torso(rows):
    return [((0,y,z),rx,ry) for z,y,rx,ry in rows]

COAT = [
    (.91,.045,.095,.075),(.965,.042,.156,.113),(1.012,.029,.143,.103),
    (1.076,.019,.110,.091),(1.127,.013,.105,.090),(1.188,.006,.123,.105),
    (1.240,-.004,.140,.116),(1.307,.006,.148,.121),(1.361,.012,.151,.114),
    (1.414,.028,.159,.095),(1.451,.029,.127,.073),(1.477,.034,.059,.051),
    (1.486,.035,.038,.042)]

# Wool coat and a layered riding skirt.
profile(torso(COAT),"Navy",lambda p: spine(p.z),folded=.0028)
profile(torso([(1.078,.02,.108,.092),(1.072,.02,.116,.098),(1.037,.025,.120,.100),(1.028,.026,.121,.101)]),
        lambda i,j: "Gold" if i in (0,2) else "Leather",lambda p:spine(p.z),sides=48)
for sign in (-1,1):
    grid=[]
    for row in range(9):
        t=row/8
        across=[]
        for col in range(25):
            u=col/24
            a=sign*(.16+u*1.40)
            z=1.035-(.260+.033*math.sin(u*math.pi))*t
            x=math.sin(a)*mix(.132,.204,t)
            y=.030-math.cos(a)*mix(.112,.153,t)+.012*t*math.sin(TAU*u*2)
            p=Vector((x,y,z))
            skin=weights("pelvis","thigh_l" if sign>0 else "thigh_r",smooth(.30,1,t)*.65)
            across.append((p,skin,(.95 + .14*math.sin(14*u+3*t),0)))
        grid.append(across)
    art.surface(grid,lambda i,j:"Gold" if i==7 or j==0 else "Navy",wrapped=False,flip=sign>0)

def taper_centers(a, b, profile_rows):
    return [(a.lerp(b, t), rx, ry) for t,rx,ry in profile_rows]

for side, sign in (("l",1),("r",-1)):
    upper, lower, hand = (f"{name}_{side}" for name in ("upperarm","lowerarm","hand"))
    a,b,c = map(bone,(upper,lower,hand))
    upper_rows = taper_centers(a,b,[(-.20,.062,.066),(0,.081,.080),(.17,.083,.081),(.36,.076,.072),
                                     (.58,.063,.064),(.77,.056,.056),(.94,.050,.048),(1.0,.049,.049)])
    lower_rows = taper_centers(b,c,[(.09,.050,.046),(.27,.053,.046),(.46,.051,.043),(.66,.045,.037),
                                                      (.83,.036,.032),(.95,.033,.030),(1.02,.033,.029)])
    def sleeve(p):
        x=abs(p.x)
        if x<.215:
            return weights("spine_03",upper,smooth(.12,.215,x))
        return weights(upper,lower,smooth(.342,.445,x))
    shaft = upper_rows + lower_rows
    profile(shaft,"Navy",sleeve,sides=24,folded=.0025,orientation="x")
    rows=taper_centers(b,c,[(.18,.052,.051),(.24,.054,.052),(.37,.065,.056),(.55,.057,.049),
                              (.74,.045,.042),(.87,.038,.037),(.92,.037,.034)])
    profile(rows,lambda i,j: "Gold" if i in (0,5) else "Metal" if j<13 else "Leather",
            lambda p:fixed(lower),sides=24,orientation="x")
    mid=bone(f"middle_01_{side}")
    rows=taper_centers(c,mid,[(-.14,.035,.026),(0,.036,.027),(.23,.047,.027),(.56,.049,.030),(.83,.043,.027),(1.05,.041,.021)])
    profile(rows,"Leather",lambda p:fixed(hand),sides=16,orientation="x")
    for digit in ("index","middle","ring","pinky","thumb"):
        names=[f"{digit}_{i:02d}_{side}" for i in range(1,4)]
        chain=[bone(i) for i in names]+[bone(f"{digit}_04_leaf_{side}")]
        radii=(.015,.0135,.012,.0095) if digit!="pinky" else (.012,.011,.009,.008)
        rows=[(point,radii[i],radii[i]*.88) for i,point in enumerate(chain)]
        rows.append((chain[-1]+(chain[-1]-chain[-2])*.18,.0016,.0019))
        def finger(point):
            x=abs(point.x)
            for i in range(2):
                if x<abs(chain[i+1].x):
                    return weights(names[i],names[i+1],smooth(abs(chain[i].x),abs(chain[i+1].x),x)*.52)
            return fixed(names[-1])
        profile(rows,"Leather",finger,sides=9,orientation="x")
    thigh,calf,foot,ball=(f"{name}_{side}" for name in ("thigh","calf","foot","ball"))
    a,b,c=map(bone,(thigh,calf,foot))
    def leg(p):
        return weights(calf,thigh,smooth(.47,.60,p.z))
    p=a.copy();p.x*=.87
    rows=taper_centers(b,p,[(-.12,.071,.065),(0,.063,.068),(.16,.068,.077),(.39,.078,.086),
                              (.66,.092,.097),(.94,.086,.090),(1.06,.074,.074)])
    profile(rows,"Navy",leg,sides=26,folded=.002)
    def greave(p):
        return weights(foot,calf,smooth(.075,.24,p.z))
    rows=taper_centers(c,b,[(0,.047,.046),(.15,.052,.052),(.36,.056,.059),(.63,.066,.071),
                              (.89,.075,.082),(.99,.076,.076),(1.02,.074,.072)])
    profile(rows,lambda i,j:"Gold" if i==5 else "Metal" if i in (2,3,4) and 14<j<25 else "Boot",
            greave,sides=32,folded=.0016)
    x=c.x
    profile([((x,-.035,.006),.048,.137),((x,-.033,.018),.061,.149),((x,-.029,.039),.058,.142),
             ((x,-.012,.062),.053,.116),((x,.036,.092),.045,.075),((x,.055,.118),.042,.052),
             ((x,.058,.146),.043,.047)],
            lambda i,j:"Leather" if i==0 else "Boot",
            lambda p:weights(foot,ball,1-smooth(-.12,-.009,p.y)),sides=28)

profile(torso([(1.455,.032,.054,.048),(1.486,.037,.049,.046),(1.523,.029,.044,.046),
                    (1.561,.019,.045,.045),(1.578,.012,.048,.049)]),"Skin",
        lambda p:weights("neck_01","Head",smooth(1.50,1.575,p.z)),sides=36)
profile(torso([(1.441,.032,.064,.063),(1.452,.027,.063,.061),(1.483,.031,.057,.059),
                    (1.511,.034,.056,.057),(1.519,.035,.055,.056)]),
        lambda i,j:"Gold" if i in (0,3) else "Navy",lambda p:weights("spine_03","neck_01",smooth(1.44,1.52,p.z)),sides=44)

# The face is sculpted independently from the armature and projected onto the
# front surface. Horizontal rings define the jaw, brow and forehead silhouette.
HEAD = [(1.532,.008,.018,.003),(1.548,.037,.047,.007),(1.566,.055,.059,.011),
        (1.590,.069,.067,.012),(1.620,.079,.076,.018),(1.646,.084,.074,.021),
        (1.670,.086,.073,.024),(1.695,.083,.067,.026),(1.724,.073,.059,.025),
        (1.746,.054,.047,.026),(1.760,.026,.026,.024),(1.767,.003,.004,.021)]

def head_at(z):
    for lo, hi in zip(HEAD,HEAD[1:]):
        if z<=hi[0]:
            return [mix(a,b,(z-lo[0])/(hi[0]-lo[0])) for a,b in zip(lo[1:],hi[1:])]
    return HEAD[-1][1:]

def relief(x,z,cx,cz,sx,sz):
    return math.exp(-((x-cx)/sx)**2-((z-cz)/sz)**2)

def skull(z,a,extra=0):
    rx,ry,cy=head_at(z)
    x=math.sin(a)*(rx+extra)
    front=max(0,math.cos(a))
    y=cy-(ry+extra)*math.copysign(abs(math.cos(a))**(.58 if front else 1),math.cos(a))
    depth=front**1.5
    eye=relief(abs(x),z,.039,1.645,.022,.016)
    cheek=relief(abs(x),z,.056,1.621,.025,.020)
    nose=.020*relief(x,z,0,1.610,.016,.013)+.009*relief(x,z,0,1.632,.013,.029)
    lips=.006*relief(x,z,0,1.578,.030,.010)
    return Vector((x,y+depth*(.009*eye-.008*cheek-nose-lips),z))

head=[]
for row in range(53):
    z=mix(HEAD[0][0],HEAD[-1][0],row/52)
    head.append([(skull(z,TAU*i/80),fixed("Head"),(smooth(.30,.69,math.cos(TAU*i/80)),0)) for i in range(80)])

def face_uv(p,row,col):
    a=TAU*col/80
    # The artist's face map eyes are at x=.38/.62 and y=.486 from the top.
    x=.5+p.x*3.10
    v=.514+(p.z-1.645)*3.34
    return (x,v) if math.cos(a)>0 else (.47,.59)

art.surface(head,"Face",uv=face_uv)
for side in (-1,1):
    profile([((side*.079,.023,1.583),.006,.007),((side*.085,.023,1.592),.011,.016),
             ((side*.087,.022,1.616),.013,.021),((side*.086,.023,1.640),.009,.016),
             ((side*.083,.024,1.645),.004,.006)],"Skin",lambda p:fixed("Head"),sides=16)

def curve(points, density=5):
    pts=[Vector(p) for p in points]
    result=[]
    for i in range(len(pts)-1):
        p0,p1,p2,p3=pts[max(0,i-1)],pts[i],pts[i+1],pts[min(i+2,len(pts)-1)]
        for j in range(density):
            t=j/density
            result.append(.5*((2*p1)+(-p0+p2)*t+(2*p0-5*p1+4*p2-p3)*t*t+(-p0+3*p1-3*p2+p3)*t*t*t))
    return result+[pts[-1]]

def ribbon(points,width,depth,shade,skin,dye=1,end=.08):
    path=curve(points)
    grid=[]
    for i,p in enumerate(path):
        t=i/(len(path)-1)
        direction=(path[min(i+1,len(path)-1)]-path[max(0,i-1)]).normalized()
        across=direction.cross(Vector((0,1,0))).normalized()
        normal=across.cross(direction).normalized()
        radius=mix(.69,1.0,smooth(0,.15,t))*mix(1,end,smooth(.56,1,t))
        ring=[]
        for j in range(12):
            a=TAU*j/12
            edge=across*math.cos(a)*width+normal*math.sin(a)*depth
            pigment=dye*(.89+.13*math.sin(a*3+.4)+.05*math.sin(a*5+t*6))
            ring.append((p+edge*radius,skin(p),(pigment,.018*max(0,math.sin(a)))))
        grid.append(ring)
    art.surface(grid,shade,flip=True)

# Asymmetric sweep and broad carved locks, with a continuous hair cap below.
cap=[]
for row in range(18):
    t=row/17
    ring=[]
    for i in range(64):
        a=TAU*i/64
        start=mix(1.554,1.714,smooth(-.34,.96,math.cos(a)))+.012*math.sin(a)
        z=mix(start,1.766,t)
        p=skull(z,a,.007+.008*(1-t)) + Vector((0,.002,.007+.009*t))
        ridge=.94+.12*math.sin(a*7-t*4)+.075*math.cos(a*19+t*8)
        ring.append((p,fixed("Head"),(ridge,.012)))
    cap.append(ring)
art.surface(cap,"Hair")

def hair_skin(p):
    if p.z>1.51:return fixed("Head")
    return weights("Head","spine_03",.80*(1-smooth(1.27,1.51,p.z)))

for i in range(12):
    t=i/11
    x=mix(-.121,.121,t)
    ribbon([(x*.30,.044,1.766),(x*.70,.082,1.688),
            (x,.114+abs(x)*.22,1.546),(x*1.27,.139,1.399),
            (x*1.34+.022*math.sin(i),.151,1.280+.085*(t-.53)**2)],
           .023,.013,"Hair",hair_skin,.90+.036*(i%5))
for side in (-1,1):
    for i in range(4):
        f=i/3
        ribbon([(side*(.015+.036*f),-.019,1.770-.010*f),
                (side*(.055+.035*f),-.050+.011*f,1.740-.012*f),
                (side*(.081+.015*f),-.035+.010*f,1.668-.007*f),
                (side*(.087+.017*f),-.028+.033*f,1.574-.014*f),
                (side*(.108+.017*f),-.063+.049*f,1.482-.046*f),
                (side*(.169+.021*f),-.037+.056*f,1.371-.026*f)],
               .020+.003*f,.008,"Hair",hair_skin,.95+.036*i)
ribbon([(.023,-.034,1.771),(-.012,-.072,1.744),(-.056,-.074,1.720),(-.083,-.054,1.682),(-.099,-.030,1.620)],
       .024,.0068,"Hair",hair_skin,1.13)
for strand in range(3):
    path=[]
    for i in range(21):
        t=i/20
        a=t*1.93
        wave=TAU*(t*3.8+strand/3)
        x=-.025-.082*math.sin(a)+.0045*math.sin(wave)
        z=1.770-.124*t+.0035*math.cos(wave)
        y=-.027+.101*t-.007*math.sin(a)+.005*math.cos(wave)
        path.append((x,y,z))
    ribbon(path,.0058,.0060,"Hair",lambda p:fixed("Head"),.96+.14*strand)

# An open mantle drapes over the shoulders and continues into the cloak.
def cloak_point(t,u):
    opening=mix(.15,.77,smooth(.25,.9,t))
    a=mix(opening,TAU-opening,u)
    side=abs(math.sin(a))
    front=max(0,math.cos(a))
    x=math.sin(a)*mix(.068,.219,smooth(0,.87,t))
    span=mix(.066,.184,t)*(1+.05*math.cos(a*7))
    y=.033-math.copysign(abs(math.cos(a))**.49,math.cos(a))*span
    y-=.048*smooth(0,.37,t)*math.sqrt(front)
    y+=.010*t*math.cos(a*10)
    z=1.484-t*(.106+.014*side+.027*front) + .012*math.sin(a)*t
    return Vector((x,y,z))
folds=[]
for row in range(19):
    t=row/18
    band=[]
    for col in range(65):
        u=col/64
        p=cloak_point(t,u)
        shoulder="upperarm_l" if p.x>0 else "upperarm_r"
        drape_skin=weights("spine_03",shoulder,.52*smooth(.125,.198,abs(p.x)))
        band.append((p,drape_skin,(.98+.10*math.cos(u*TAU*10+t*2)+.06*math.cos(t*9+u*17),0)))
    folds.append(band)
art.surface(folds,lambda i,j:"Gold" if i==17 or j in (0,63) else "Ivory",wrapped=False,flip=True)
PALETTE["Ivory"].use_backface_culling=False
cape=[]
for row in range(27):
    t=row/26
    span=mix(.157,.269,t)
    line=[]
    for col in range(35):
        u=mix(-1,1,col/34)
        z=mix(1.412,.656,t)+.047*abs(u)**2*t
        y=.147+.095*t+.031*(1-u*u)+.018*math.cos(3*math.pi*u+t*3)*smooth(0,.83,t)
        p=Vector((u*span-.05*t,y,z))
        line.append((p,weights("spine_03","pelvis",smooth(.10,.86,t)*.73),(.97+.14*math.sin(TAU*2.7*u+t*3),0)))
    cape.append(line)
art.surface(cape,lambda i,j:"Gold" if i==25 or j in (0,33) else "Ivory",wrapped=False,flip=True)

def embroidery(points,width):
    fitted=[]
    for point in curve([(x,0,z) for x,z in points]):
        x,z=point.x,point.z
        low,high=next((a,b) for a,b in zip(COAT,COAT[1:]) if a[0]<=z<=b[0])
        cy,rx,ry=[mix(a,b,(z-low[0])/(high[0]-low[0])) for a,b in zip(low[1:],high[1:])]
        y=cy-ry*math.sqrt(max(.01,1-(x/rx)**2))-.006
        fitted.append((x,y,z))
    ribbon(fitted,width,.0015,"Gold",lambda p:spine(p.z),1.0,.70)

for side in (-1,1):
    embroidery([(side*.040,1.324),(side*.054,1.272),(side*.060,1.203),(side*.052,1.112)],.0025)
    for i in range(3):
        z=1.16+i*.033
        x=side*.065
        embroidery([(x,z),(side*.084,z+.013),(side*.086,z+.025)],.0022)
# Cast clasp rests on the cut of the mantle and moves with that fabric.
mount=cloak_point(.44,.985)
cx,cy,cz=mount.x,mount.y-.007,mount.z
disk=[]
for radius,dye in ((.001,1.0),(.015,1.0),(.022,.88)):
    disk.append([(Vector((cx+radius*math.cos(TAU*i/24),cy,cz+radius*math.sin(TAU*i/24))),
                 fixed("spine_03"),(dye,0)) for i in range(24)])
art.surface(disk,"Gold")
for radius, width, tint in ((.024,.0038,"Gold"),(.018,.0019,"Metal")):
    ring=[(cx+radius*math.cos(TAU*i/28),cy,cz+radius*math.sin(TAU*i/28)) for i in range(29)]
    ribbon(ring,width,width,tint,lambda p:fixed("spine_03"),1.0,1.0)
for a in (0,math.pi/2,math.pi,3*math.pi/2):
    p=Vector((cx,cy-.006,cz))
    q=Vector((math.cos(a)*.016,0,math.sin(a)*.016))
    ribbon([p,p+q*.70,p+q],.0045,.0029,"Gold",lambda v:fixed("spine_03"),1.15)

lyra=art.object()
bpy.ops.object.select_all(action="DESELECT")
for obj in (lyra,ARMATURE):
    obj.select_set(True)
bpy.context.view_layer.objects.active=lyra
bpy.context.scene.render.image_settings.file_format="PNG"
bpy.context.preferences.filepaths.save_version=0
bpy.data.orphans_purge(do_recursive=True)
bpy.ops.wm.save_as_mainfile(filepath=str(SOURCE/"Lyra.blend"),compress=True)
bpy.ops.export_scene.gltf(filepath=str(OUT/"lyra.glb"),export_format="GLB",use_selection=True,
                          export_materials="EXPORT",export_animations=False,export_skins=True,
                          export_all_vertex_colors=False,export_vertex_color="ACTIVE")
print(f"Lyra: {len(art.vertices)} vertices, {len(art.faces)} faces, {len(lyra.vertex_groups)} weighted bones")
