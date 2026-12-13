"""Generate the company’s skinned outfit and head meshes in Blender 4.5."""
import json
import math
import sys
from pathlib import Path

import bpy
from mathutils import Vector

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[3]
WORK = Path(sys.argv[sys.argv.index("--")+1]).resolve()
OUT = HERE.parent
TAU = math.tau
WIDE = {"Knight":1.15,"Corsair":1.13,"Rider":1.04,"Vanguard":1.0,
        "Warden":.94,"Arcanist":.96,"Ranger":.91,"Duelist":.93}
FEMALE = set("lyra lyra_promotion sera mara nell esme faye vela una petra noor yuna rhea maelin recruit_sable recruit_meret dame_vey".split())
ENEMY_FEMALE = {"Arcanist","Warden"}
FRINGES = {
    "cropped": (.174, .010, .027, 0.00, 9),
    "tousled": (.157, .016, .062, .07, 11),
    "parted": (.178, .013, .063, .21, 12),
    "swept": (.167, .015, .077, -.42, 12),
    "receding": (.201, .006, .047, .08, 9),
}

def smooth(a,b,t):
    t=max(0,min(1,(t-a)/(b-a)))
    return t*t*(3-2*t)

def lerp(a,b,t):
    return a+(b-a)*t

def weights(a,b,t=0):
    return {a:1-t,b:t} if a!=b and t else {a:1.0}

def rgb(hex_code):
    def linear(c):
        return c/12.92 if c<.04045 else ((c+.055)/1.055)**2.4
    return tuple(linear(int(hex_code[i:i+2],16)/255) for i in (0,2,4))

def material(name, base, paint, roughness=.86, metal=0):
    mat=bpy.data.materials.new(name)
    mat.diffuse_color=(*rgb(base),1)
    mat.use_nodes=True
    nodes=mat.node_tree.nodes
    bsdf=nodes.get("Principled BSDF")
    bsdf.inputs["Roughness"].default_value=roughness
    bsdf.inputs["Metallic"].default_value=metal
    if paint:
        tex=nodes.new("ShaderNodeTexImage")
        tex.image=paint
        mat.node_tree.links.new(tex.outputs["Color"],bsdf.inputs["Base Color"])
    else:
        attr=nodes.new("ShaderNodeVertexColor")
        attr.layer_name="Paint"
        mat.node_tree.links.new(attr.outputs["Color"],bsdf.inputs["Base Color"])
    return mat

class Mesh:
    def __init__(self):
        self.vertices=[]
        self.skin=[]
        self.uv=[]
        self.dye=[]
        self.faces=[]
        self.styles=[]
    def rings(self,rows,material,wrapped=True,reverse=False):
        offset=len(self.vertices)
        n=len(rows[0])
        for row in rows:
            for position,skin,uv,dye in row:
                self.vertices.append(position)
                self.skin.append(skin)
                self.uv.append(uv)
                self.dye.append(dye)
        for i in range(len(rows)-1):
            for j in range(n if wrapped else n-1):
                k=(j+1)%n
                face=(offset+i*n+j,offset+i*n+k,offset+(i+1)*n+k,offset+(i+1)*n+j)
                self.faces.append(face[::-1] if reverse else face)
                self.styles.append(material(i,j) if callable(material) else material)
    def object(self,name,armature,colors,image):
        mesh=bpy.data.meshes.new(name)
        mesh.from_pydata(self.vertices,[],self.faces,shade_flat=False)
        mesh.update()
        obj=bpy.data.objects.new(name,mesh)
        bpy.context.collection.objects.link(obj)
        mesh.uv_layers.new(name="Surface UV")
        mesh.color_attributes.new(name="Paint",type="FLOAT_COLOR",domain="CORNER")
        keys=list(dict.fromkeys(self.styles))
        for key in keys:
            roughness={"Steel":.46,"Faceplate":.54,"KestBrass":.49,"AstrolabeBrass":.43,"PalaceGold":.48,"BurnishedBrass":.58,"OfficerGold":.47,"RheaGold":.45,"FalconBrass":.49,"StarGlass":.35,"Thread":.59,"Hair":.78,"Jewel":.42}.get(key,.90)
            metal={"Steel":.38,"Faceplate":.26,"KestBrass":.39,"AstrolabeBrass":.30,"PalaceGold":.29,"BurnishedBrass":.27,"OfficerGold":.31,"RheaGold":.29,"FalconBrass":.28,"StarGlass":.10,"Thread":.27,"Jewel":.12}.get(key,0)
            mesh.materials.append(material(key,colors[key],image if key=="CompanyFace" else None,
                                           roughness,metal))
        slots={key:i for i,key in enumerate(keys)}
        pal={key:rgb(colors[key]) for key in keys}
        pigment=[]
        uv=[]
        for poly,key in zip(mesh.polygons,self.styles):
            poly.material_index=slots[key]
            for loop in poly.loop_indices:
                index=mesh.loops[loop].vertex_index
                dye=self.dye[index]
                base=(dye,dye,dye) if key=="CompanyFace" else tuple(max(0,min(1,value*dye)) for value in pal[key])
                pigment.extend((*base,1))
                uv.extend(self.uv[index])
        mesh.color_attributes["Paint"].data.foreach_set("color",pigment)
        mesh.uv_layers["Surface UV"].uv.foreach_set("vector",uv)
        groups={name:obj.vertex_groups.new(name=name) for name in
                sorted({name for pose in self.skin for name in pose})}
        for i,pose in enumerate(self.skin):
            for name,value in pose.items():
                if value>0:groups[name].add([i],value,"REPLACE")
        modifier=obj.modifiers.new("Combat skin","ARMATURE")
        modifier.object=armature
        obj.parent=armature
        obj.matrix_parent_inverse=armature.matrix_world.inverted()
        return obj

def tube(mesh,points,shade,weight,plane="z",sides=20,fold=0.0):
    rows=[]
    for row,(center,width,depth) in enumerate(points):
        items=[]
        for i in range(sides):
            t=i/sides
            a=TAU*t
            ripple=fold*(math.sin(a*5+row*.95)+.47*math.cos(a*8-row*.66))
            x,y=math.cos(a)*(width+ripple),math.sin(a)*(depth+ripple)
            p=Vector(center)+Vector((x,y,0) if plane=="z" else (0,x,y))
            pigment=.96+.08*math.cos(a*4+row*.64)+.028*math.sin(a*13)
            items.append((p,weight(p),(t,row/max(1,len(points)-1)),pigment))
        rows.append(items)
    axis=2 if plane=="z" else 0
    mesh.rings(rows,shade,reverse=points[-1][0][axis]<points[0][0][axis])

def tube_segment(a,b,profile):
    return [(a.lerp(b,t),x,y) for t,x,y in profile]

def curve(points,density=4):
    p=[Vector(x) for x in points]
    samples=[]
    for i in range(len(p)-1):
        a,b,c,d=p[max(0,i-1)],p[i],p[i+1],p[min(i+2,len(p)-1)]
        for step in range(density):
            t=step/density
            samples.append(.5*(2*b+(-a+c)*t+(2*a-5*b+4*c-d)*t*t+(-a+3*b-3*c+d)*t*t*t))
    return samples+[p[-1]]

def lock(mesh,points,width,depth,shade,skin,brightness=1.0,density=4):
    path=curve(points,density)
    rows=[]
    for i,p in enumerate(path):
        t=i/(len(path)-1)
        along=(path[min(i+1,len(path)-1)]-path[max(0,i-1)]).normalized()
        cross=along.cross(Vector((0,1,0)))
        if cross.length<.1:cross=along.cross(Vector((0,0,1)))
        cross.normalize()
        depth_axis=cross.cross(along).normalized()
        scale=lerp(.72,1,smooth(0,.28,t))*lerp(1,.10,smooth(.58,1,t))
        row=[]
        for i in range(8):
            a=TAU*i/8
            point=p+(cross*math.cos(a)*width+depth_axis*math.sin(a)*depth)*scale
            pigment=brightness*(.94+.10*math.sin(2*a+t*3)+.045*math.sin(5*a))
            row.append((point,skin(p),(i/8,t),pigment))
        rows.append(row)
    mesh.rings(rows,shade,reverse=True)

def sera_swept_hair(art, skull, point, fixed, hair_pose):
    """Part copper waves over Sera's brow, tuck the far temple and tie the back."""
    for side, count in [(-1, 10), (1, 14)]:
        for index in range(count):
            u = index / (count - 1)
            a = side * lerp(.52, 2.48, u)
            finish = lerp(.180, .104, u) - .009 * math.sin(index * 1.08)
            path = [
                skull(.230 - .019*u, -.28 + side*.14*u, .017) + Vector((0,0,.004)),
                skull(.221 - .023*u, a*.43 - .15, .032) + Vector((0,0,.007)),
                skull(.198 - .036*u, a + side*.09, .025),
                skull(finish + .028, a + side*.18, .031),
                skull(finish, a + side*.06, .021),
            ]
            shade = .87 + .15*math.sin(index*1.45 + side*.40)**2
            lock(art, path, .012 - .002*u, .007, "Hair", fixed, shade)
            if index % 3 != 1:
                lock(art, [p+Vector((side*.003,-.002,.003)) for p in path[1:]],
                     .0025, .0015, "CopperHair", fixed, shade)

    for side in (-1, 1):
        for index in range(7):
            u = index/6
            lower = lerp(.085,.112,u) + (.016 if side < 0 else 0.0)
            path = [
                skull(.214 - .022*u, side*(.60+.34*u), .024),
                point(side*(.083+.021*u), -.045+.023*u, .165-.016*u),
                point(side*(.091+.021*u), -.047+.025*u, .135-.018*u),
                point(side*(.094+.020*u), -.041+.029*u, lower+.022),
                point(side*(.102+.013*u), -.028+.027*u, lower),
                point(side*(.096+.011*u), -.016+.031*u, lower+.009),
            ]
            shade = .86+.13*math.sin(index*1.46+side)**2
            lock(art, path, .0098-.0022*u, .0058, "Hair", fixed, shade)
            if index in (1,3,5):
                lock(art, [p+Vector((side*.003,-.002,.002)) for p in path[1:]],
                     .0022, .0015, "CopperHair", fixed, shade)

    root = point(-.018,.106,.189)
    for index in range(19):
        phase = TAU*index/19
        shift = math.sin(phase)
        depth = math.cos(phase)
        tail = []
        for step in range(21):
            t = step/20
            fullness = .013 + .025*math.sin(math.pi*t)
            ripple = .007*math.sin(phase+10.5*t)*math.sin(math.pi*t)
            x = -.018 + .063*t + shift*fullness + ripple
            y = .110 + .072*math.sin(math.pi*t*.97) + depth*fullness + .026*t
            z = .184 - .390*t + .027*t*t*math.sin(index*1.44)
            tail.append(point(x,y,z))
        shade = .82 + .13*math.sin(index*1.17)**2
        lock(art,tail,.0118,.0072,"Hair",hair_pose,shade,density=1)
        if index%3!=1:
            lock(art,[p+Vector((shift*.005,depth*.005,.002)) for p in tail[4:17]],
                 .0027,.0016,"CopperHair",hair_pose,shade,density=1)
    for i, dz in enumerate((-.013,-.006,.001,.009)):
        wrap=[root+Vector((.024*math.cos(k*TAU/20),.023*math.sin(k*TAU/20),dz+.006*math.cos(k*TAU/20))) for k in range(21)]
        lock(art,wrap,.0038,.0031,"HairTie",fixed,.83+.052*i,density=1)


def rhea_auburn_waves(art, skull, point, fixed, hair_pose):
    """Sweep the crown off her brow and drape its longer curls over one shoulder."""
    for side in (-1, 1):
        for strand in range(15):
            u=strand/14
            angle=side*lerp(1.05,2.82,u)
            start=.235-.029*u
            fringe=[skull(start,-.25+side*.19*u,.014),
                    skull(start-.008,-.24+side*(.47+.45*u),.030),
                    skull(.206-.028*u,angle-side*.15,.029),
                    skull(.158-.042*u,angle+side*.12,.028),
                    skull(.120-.040*u,angle+side*.21,.022)]
            shade=.87+.17*math.sin(strand*1.24+.32*side)**2
            lock(art,fringe,.0116-.0021*u,.0080,"Hair",fixed,shade)
            lock(art,[p+Vector((0,-.004,.0035)) for p in fringe[:-1]],.0027,.0018,
                 "CopperHair",fixed,shade)

    for side, count in [(-1,21),(1,28)]:
        for strand in range(count):
            u=strand/(count-1)
            start_x=side*lerp(.064,.100,u)
            root_y=lerp(.097,-.030,u)
            phase=strand*.81+side*.44
            forward=smooth(.21,.95,u)*(1 if side>0 else .39)
            length=lerp(.208,.345,forward)+.020*math.cos(strand*1.64)
            path=[]
            for tick in range(20):
                t=tick/19
                belly=math.sin(math.pi*t)
                wave=math.sin(phase+TAU*t*(1.23+.18*math.sin(strand)))
                x=start_x+side*(.018*t+.038*belly+.009*wave*t)
                y=root_y+.036*belly-.131*forward*t+.012*math.cos(phase+t*10.7)*t
                z=.111-t*length+.010*belly*wave
                path.append(point(x,y,z))
            shade=.79+.19*math.sin(strand*.69)**2
            lock(art,path,lerp(.0168,.0105,u),.0089,"Hair",hair_pose,shade,density=1)
            highlight=[p+Vector((side*.004,-.005,.003)) for p in path[2:16]]
            lock(art,highlight,.0036,.0023,"CopperHair",hair_pose,shade,density=1)
    for side in (-1,1):
        tendril=[point(side*x,y,z) for x,y,z in [
            (.054,-.049,.215),(.083,-.058,.181),(.082,-.077,.135),(.071,-.086,.092),
            (.084,-.086,.052),(.103,-.074,.037),(.110,-.058,.059)]]
        lock(art,tendril,.0066,.0048,"Hair",fixed,.94)
    pin=[skull(.181-.006*i,-.98-.065*i,.043) for i in range(9)]
    lock(art,pin,.0024,.0020,"RheaGold",fixed,density=2)
    for index in range(1,8):
        point_on_pin=pin[index]
        for side in (-1,1):
            tip=point_on_pin+Vector((.004*side,-.004*side,.007))
            lock(art,[point_on_pin,point_on_pin.lerp(tip,.52)+Vector((-.002,-.002,0)),tip],
                 .0021,.0013,"RheaGold",fixed,density=2)


def cassian_tied_hair(art, skull, point, fixed, hair_pose):
    """Sweep long waves around the part, then tie them at the nape."""
    for direction, count in [(-1, 12), (1, 10)]:
        for strand in range(count):
            u = strand / (count - 1)
            end = lerp(.88, 2.85, u) * direction
            crest = .007 * math.sin(strand * 1.2)
            length = lerp(.146, .086, u)
            main = [
                skull(.235 - .021 * u, -.46 + direction * .14 * u, .017) + Vector((0, 0, .016)),
                skull(.226 + crest - .021 * u, -.49 + direction * (.70 + u * .33), .029),
                skull(.190 - .033 * u, end - direction * .35, .021),
                skull(length + .028, end + direction * .23, .025),
                skull(length, end + direction * .27, .022),
                skull(length - .006, end + direction * .38, .015),
            ]
            lock(art, main, lerp(.014, .010, u), .0086, "Hair", fixed, .85 + .14 * math.sin(strand * 1.53) ** 2)
            ridge = [p + Vector((0, -.004 * max(0, math.cos(end)), .005)) for p in main[:-1]]
            lock(art, ridge, .0027, .0021, "Hair", fixed, .96 + .11 * math.cos(strand * 1.83))

    forelock = [
        point(-.030, -.039, .235), point(.004, -.065, .227),
        point(.067, -.067, .199), point(.084, -.070, .165),
        point(.076, -.081, .135), point(.075, -.091, .103),
        point(.086, -.082, .089), point(.094, -.073, .107),
    ]
    for strand in range(3):
        offset = (strand - 1) * .0048
        curl = [p + Vector((offset * (1 + .2 * math.sin(i)), -.005 * strand, -.003 * strand))
                for i, p in enumerate(forelock)]
        lock(art, curl, .0065 - strand * .00085, .0048, "Hair", fixed, .88 + strand * .047)
    for sign in [-1, 1]:
        for strand in range(5):
            u = strand / 4
            tendril = [
                point(sign * .087, -.026 + .036 * u, .145),
                point(sign * (.102 + .012 * u), -.029 + .028 * u, .100),
                point(sign * (.092 + .027 * u), -.046 + .032 * u, .067 - .022*u),
                point(sign * (.086 + .023 * u), -.032 + .015*u, .040 - .034*u),
                point(sign * (.095 + .024 * u), -.001 - .032*u, .068 - .054*u),
            ]
            lock(art, tendril, lerp(.0051, .0038, u), .0048, "Hair", fixed, .86 + u * .14)
    for strand in range(16):
        phase = strand * TAU / 16
        around = math.cos(phase)
        wake = math.sin(phase)
        gathered = [
            skull(.202 + .017 * math.sin(phase), lerp(1.46, 4.81, strand / 15), .022),
            point(.023 + .087 * around, .095 + .019 * wake, .125),
            point(.031 + .057 * around, .111 + .019 * wake, .070),
            point(.044 + .031 * around, .134 + .025 * wake, .018),
            point(.057 + .039 * around, .147 + .022 * wake, -.050),
            point(.061 + .049 * around, .154 + .028 * wake, -.094),
            point(.038 + .039 * around, .161 + .022 * wake, -.139 - .032 * wake),
            point(.052 + .020 * around, .179 + .021 * wake, -.176 - .032 * wake),
        ]
        lock(art, gathered, .0127 - .0015 * wake, .0094, "Hair", hair_pose,
             .84 + .16 * math.sin(strand * 2.36) ** 2)
        fine = [p + Vector((.004 * around, .007 * wake, 0)) for p in gathered[1:]]
        lock(art, fine, .0039, .0026, "Hair", hair_pose, .97 + .080 * around)

    tie = point(.044, .134, .016)
    tube(art, [(tie + Vector((0, 0, z)), x, y) for z, x, y in
               [(-.016,.034,.028),(-.012,.037,.030),(.012,.036,.030),(.016,.034,.028)]],
         "Ribbon", fixed, sides=26, fold=.0017)
    for sign in [-1, 1]:
        loop = []
        for row in range(18):
            u = row / 17
            cross = .054 * math.sin(math.pi * u)
            sweep = sign * (.010 + .046 * math.sin(math.pi * u) ** .73)
            loop.append([
                (tie + Vector((sweep+sign * v * .010, .018 + .014 * u + cross*.52, .015 + v * .024 * math.sin(math.pi * u))),
                 fixed(tie), ((v+1)/2,u), .82 + .15 * math.sin(u * 2.6 + v) ** 2)
                for v in (-1, -.5, 0, .5, 1)
            ])
        art.rings(loop, "Ribbon", False, reverse=sign < 0)
        art.rings(loop, "Ribbon", False, reverse=sign >= 0)
        tail = []
        for row in range(21):
            t = row / 20
            mid = tie + Vector((sign * (.013 + .049 * t), .033 + math.sin(t * 4.4) * .013, -.120 * t))
            tail.append([
                (mid + Vector((v * .013 * (1-.32*t), v * .007 * math.sin(t*5), -.010 * t * abs(v))),
                 hair_pose(mid), ((v+1)/2,t), .83 + .17 * math.cos(v + t * 6) ** 2)
                for v in (-1, -.5, 0, .5, 1)
            ])
        art.rings(tail, "Ribbon", False, reverse=sign > 0)

def jory_hair(art, skull, fixed):
    """Sweep the courier's curls across the part with loose ends at the temples."""
    for strand in range(9):
        section = strand / 8
        root = .39 + .48 * section
        tip = lerp(-.64, -1.71, section)
        curl = math.sin(strand * 2.31) * .009
        height = lerp(.151, .098, section) + curl
        path = [skull(.225 + section * .009, root, .013),
                skull(.235 - section * .014, root - .66, .025),
                skull(.207 - section * .008, lerp(-.24, -.92, section), .033),
                skull(height + .027, tip - .13, .030),
                skull(height, tip - .15, .027),
                skull(height + .012, tip + .07, .022)]
        lock(art, path, .0125 + .0035 * section, .0097, "Hair", fixed,
             .91 + .115 * math.sin(strand * 1.71) ** 2)
    for strand in range(8):
        section = strand / 7
        tip = lerp(.93, 2.65, section)
        height = lerp(.150, .086, section) + .010 * math.cos(strand * 2.13)
        path = [skull(.232 - section * .021, .56 + .49 * section, .013),
                skull(.219 - section * .013, tip - .26, .030),
                skull(height + .037, tip + .15, .031),
                skull(height + .005, tip + .21, .025),
                skull(height, tip - .03, .023),
                skull(height + .017, tip - .08, .019)]
        lock(art, path, .0143, .0092, "Hair", fixed,
             .88 + .123 * math.sin(strand * 1.83 + .47) ** 2)
    for strand in range(11):
        section = strand / 10
        angle = lerp(1.94, 4.60, section)
        tip = .081 + .012 * math.cos(strand * 2.0)
        path = [skull(.221 - .006 * (strand % 3), angle - .33, .011),
                skull(.191, angle + .09, .026),
                skull(.143, angle - .05, .030),
                skull(tip + .023, angle - .14, .023),
                skull(tip, angle + .09, .021),
                skull(tip + .016, angle + .20, .020)]
        lock(art, path, .0147, .0096, "Hair", fixed, .85 + .15 * (strand % 4) / 3)
    wisps = [(-.40, -.98, .224, .193), (-.84, -1.57, .212, .147),
             (1.19, 1.89, .215, .135), (1.81, 2.54, .184, .109)]
    for origin, tip, start, end in wisps:
        lock(art, [skull(start, origin, .021), skull(start - .013, tip, .040),
                   skull(end + .008, tip + .14, .039), skull(end, tip + .10, .030),
                   skull(end + .009, tip - .06, .025)], .0042, .0039, "Hair", fixed, 1.025)


def ivo_waves(art, skull, fixed):
    """Lay the medic's loose fringe and nape over the sculpted scalp."""
    for side, count in [(-1, 8), (1, 6)]:
        for index in range(count):
            t = index / (count - 1)
            root = .47 + .37 * t
            tip = side * lerp(.25, 1.64, t)
            fall = lerp(.157, .113, t) + .012 * math.cos(index * 1.9)
            path = [
                skull(.240 - .022 * t, root, .007) + Vector((0, 0, .019)),
                skull(.228 - .033 * t, side * (.19 + .82 * t), .023) + Vector((0, 0, .014)),
                skull(.197 - .021 * t, tip + side * .16, .024),
                skull(fall + .021, tip + side * .12, .024),
                skull(fall, tip - side * (.10 + .11 * math.sin(index)), .015),
            ]
            tone = .92 + .12 * math.sin(index * 2.25) ** 2
            lock(art, path, .012 + .004 * t, .0051, "Hair", fixed, tone)
            ridgeline = [point + Vector((side * .002, -.004, .003)) for point in path[1:]]
            lock(art, ridgeline, .0036, .0019, "Hair", fixed, tone + .12)

    for index in range(11):
        t = index / 10
        angle = lerp(1.57, TAU - 1.66, t)
        end = .060 + .017 * math.cos(index * 2.21)
        wave = .20 * math.sin(index * 2.61)
        path = [
            skull(.227 - .013 * math.cos(index), angle - .28, .006) + Vector((0, 0, .011)),
            skull(.180, angle + .14 + wave, .019),
            skull(.121, angle + .24, .023),
            skull(end + .020, angle - .03 - wave, .024),
            skull(end, angle - .15 + wave, .018),
        ]
        lock(art, path, .0148, .0056, "Hair", fixed, .87 + .15 * math.sin(index * 2.0) ** 2)
    for side in (-1, 1):
        for index in range(2):
            angle = side * (1.07 + .22 * index)
            end = .093 - .011 * index
            lock(art, [skull(.161, angle, .019), skull(.130, angle + side * .16, .025),
                       skull(end, angle - side * .08, .024),
                       skull(end + .005, angle - side * .26, .018)],
                 .0046, .0030, "Hair", fixed, .96 + .08 * index)


def nell_waves(art, skull, point, fixed):
    """Sweep the courier's long fringe away from the shorter, tucked side."""
    for side, count in [(-1,7),(1,9)]:
        for index in range(count):
            t=index/(count-1)
            root=-.14+.43*t
            angle=side*lerp(.36,1.91,t)
            curl=.013*math.sin(index*2.2)
            end=(lerp(.136,.068,smooth(0,.82,t)) if side>0 else lerp(.166,.118,t))+curl
            curl_out=.017+.010*math.sin(math.pi*t)
            path=[skull(.241-.015*t,root,.008)+Vector((0,0,.022)),
                  skull(.226-.013*t,side*lerp(.19,.78,t),.030)+Vector((0,0,.018)),
                  skull(.184-.019*t,angle+side*.13,.030+.007*t),
                  skull(end+.037,angle+side*.21,curl_out+.010),
                  skull(end+.005,angle+side*.12,curl_out),
                  skull(end,angle+side*(.13*math.sin(index*1.27)-.085),curl_out-.004)]
            tone=.85+.18*math.sin(index*1.89+.34)**2
            lock(art,path,.0085+.006*t,.0053,"Hair",fixed,tone)
            ridge=[p+Vector((side*.003,-.004,.003)) for p in path[1:-1]]
            lock(art,ridge,.0033,.0021,"Hair",fixed,tone+.13)

    for index in range(12):
        t=index/11
        angle=lerp(1.52,TAU-1.60,t)
        wisp=.20*math.sin(index*1.94)
        end=.053+.016*math.cos(index*2.07)
        path=[skull(.230-.012*math.cos(index),angle-.39,.006)+Vector((0,0,.014)),
              skull(.199,angle-.10,.023),skull(.143,angle+.21+wisp,.027),
              skull(end+.022,angle+.095,.028),skull(end,angle-.16+wisp,.022)]
        lock(art,path,.0124,.0056,"Hair",fixed,.87+.15*math.cos(index*1.26)**2)

    for index in range(3):
        angle=.16+.16*index
        path=[skull(.231,angle-.22,.026)+Vector((0,0,.022)),
              skull(.234,angle-.15,.025)+Vector((0,0,.039)),
              skull(.228,angle+.61,.032)+Vector((0,0,.037)),
              skull(.211,angle+.83,.030)+Vector((0,0,.019))]
        lock(art,path,.0029+.0012*index,.0030,"Hair",fixed,.95+.06*index)
    earring=[point(-.096,-.009+.010*math.sin(a),.068+.013*math.cos(a))
             for a in (i*TAU/16 for i in range(17))]
    lock(art,earring,.0028,.0025,"Thread",fixed,.97,density=1)


def una_embassy_hair(art, skull, point, fixed):
    """Shape loose sides over a low chignon and pin it with a laurel comb."""
    for side, count in [(-1, 13), (1, 8)]:
        for index in range(count):
            t=index/(count-1)
            angle=side*lerp(.52,2.53,t)
            lift=.012*math.sin(index*1.78)
            path=[
                skull(.235-.015*t,.27+side*.22*t,.020)+Vector((0,0,.012)),
                skull(.219-.018*t,angle*.42,.029+lift*.20),
                skull(.164-.040*t,angle*.75,.033+lift*.34),
                skull(lerp(.169,.068,smooth(0,.68,t)),angle,.026+lift*.30),
            ]
            tone=.85+.19*math.sin(index*2.2+side)**2
            lock(art,path,.009+.004*t,.008,"Hair",fixed,tone)
            lock(art,[p+Vector((.004*side,-.002,.003)) for p in path[1:]],
                 .0032,.0021,"Hair",fixed,tone+.09)

    # Each curl overlaps its neighbor around the low gathered knot.
    center=point(-.031,.107,.069)
    tube(art,[(center+Vector((0,.022,z)),width,depth) for z,width,depth in
              [(-.059,.011,.012),(-.044,.038,.030),(-.019,.052,.039),
               (.016,.053,.040),(.043,.037,.031),(.056,.018,.017),(.061,.002,.004)]],
         "Hair",fixed,sides=30,fold=.0024)
    for index in range(12):
        u=index/11
        angle=lerp(1.79,4.49,u)
        lock(art,[skull(.116,angle,.020),skull(.069,angle,.025),
                  point(lerp(.073,-.067,u),.087,.023+.017*math.sin(u*math.pi)),
                  point(lerp(.033,-.065,u),.116,.036)],
             .010,.0075,"Hair",fixed,.82+.15*math.sin(index*1.78)**2)
    for strand in range(21):
        theta=strand*TAU/21
        curl=[]
        for index in range(22):
            t=index/21
            a=theta+t*3.98+.12*math.sin(t*TAU+theta)
            sweep=(.042+.027*math.sin(math.pi*t))*(.95+.13*math.sin(theta*3.0))
            curl.append(center+Vector((sweep*math.sin(a),.019+.053*math.sin(t*math.pi)-.006*math.sin(a*2),
                                       .88*sweep*math.cos(a)-.016*t)))
        tone=.76+.24*math.sin(strand*2.24)**2
        lock(art,curl,.011,.008,"Hair",fixed,tone,density=1)
        lock(art,[p+Vector((-.004,.004,.003)) for p in curl[4:-3]],.0032,.0021,"Hair",fixed,tone+.10,density=1)

    for side in (-1,1):
        for index in range(3):
            shift=index*.006
            loose=[
                skull(.173-shift,side*.87,.021),
                point(side*(.083+shift),-.053,.126),
                point(side*(.089+shift),-.069,.086),
                point(side*(.077+shift),-.075,.049-.004*index),
                point(side*(.095+shift),-.082,.011-.005*index),
            ]
            lock(art,loose,.0040-.0004*index,.0030,"Hair",fixed,.91+.03*index)

    pin=point(-.118,.001,.102)
    stem=curve([pin,pin+Vector((-.007,.009,.037)),pin+Vector((-.011,.018,.072))],6)
    lock(art,stem,.0035,.0025,"Thread",fixed,density=1)
    lock(art,[skull(.102,-1.47,.016),pin,skull(.148,-1.65,.025)],.0034,.0020,"Thread",fixed)
    for index in range(8):
        p=stem[2+index]
        side=-1 if index%2 else 1
        direction=Vector((-.014,.025*side,.024+.004*math.cos(index)))
        across=Vector((-.005,.007*side,-.006))
        rows=[]
        for step in range(7):
            t=step/6
            row=[]
            for column in range(7):
                u=column/6
                leaf=p+direction*t+across*(2*u-1)*math.sin(math.pi*t)
                leaf.x-=.005*math.sin(math.pi*t)*math.sin(math.pi*u)
                row.append((leaf,fixed(leaf),(u,t),.84+.15*math.sin(math.pi*u)+.028*index))
            rows.append(row)
        art.rings(rows,"Thread",wrapped=False,reverse=side>0)
    for index in range(4):
        pearl=pin+Vector((-.005,.004+index*.006,-.006-index*.007))
        radius=.008-index*.0013
        tube(art,[(pearl+Vector((0,0,radius*z)),radius*w,radius*w) for z,w in
                   [(-.9,.43),(-.47,.89),(0,1),(.47,.89),(.9,.43)]],"Pearl",fixed,sides=12)


def ari_curls_and_hood(art, skull, point, fixed, hair_pose):
    """Frame Ari’s loose curls with the embroidered edge of his teal hood."""
    for tier,count in enumerate((17,19,16)):
        for index in range(count):
            # The curls lie in overlapping rows around the opening, with the
            # longest locks over the brow and above the ears.
            a=lerp(-2.08,2.02,(index+.27*tier)/(count-1+.54))
            front=max(0,math.cos(a))
            top=.238-.031*tier+.005*math.sin(index*2.45)
            bottom=top-.042-.014*front-.013*math.sin(index*2.1+1.4*tier)
            curl=[]
            for step in range(17):
                t=step/16
                turn=t*TAU*(.80+.11*(index%3))
                angle=a+.15*math.sin(turn)+.074*t*math.sin(index*1.72)
                z=lerp(top,bottom,t)+.015*(1-math.cos(turn))
                relief=.013+.018*math.sin(math.pi*t)+.007*math.sin(turn+1.1)
                curl.append(skull(min(.240,z),angle,relief))
            dye=.82+.21*math.sin(.78*index+tier)**2
            lock(art,curl,.0078,.0065,"Hair",fixed,dye,density=1)
            lock(art,[p+Vector((.001,-.004,.003)) for p in curl[3:14]],.0028,.0019,
                 "CurlGlint",fixed,min(1.10,dye+.11),density=1)

    def hood(t,u,relief=0):
        edge=lerp(.83,.56,smooth(.60,.98,t))
        angle=lerp(edge,TAU-edge,u)
        pinch=1-.78*smooth(.74,1.0,t)
        radius=(lerp(.137,.111,t)+relief)*pinch
        depth=(lerp(.158,.100,t)+relief)*lerp(1,.47,smooth(.81,1,t))
        drape=.005*math.sin(6*angle+t*8)*math.sin(math.pi*t)
        z=lerp(-.129+.067*max(0,math.cos(angle)),.266,t)+drape
        return point((radius+drape)*math.sin(angle),lerp(.037,.077,smooth(.81,1,t))-depth*math.cos(angle),z)

    hood_rows=[]
    for row in range(23):
        t=row/22
        row_points=[hood(t,j/64) for j in range(65)]
        hood_rows.append([(p,hair_pose(p),(j/64,t),.94+.112*math.cos(j*.34+t*8)) for j,p in enumerate(row_points)])
    art.rings(hood_rows,lambda i,j:"LinenSeam" if j in (0,63) else "Hood",False)
    for side in (-1,1):
        def near_edge(t,u):
            return hood(t,u if side<0 else 1-u,.0046)
        line=[near_edge(t,.037+.009*math.sin(t*14)) for t in (lerp(.06,.95,i/32) for i in range(33))]
        lock(art,line,.0023,.0019,"Thread",hair_pose,density=1)
        for index in range(10):
            t=.07+index*.080
            sprig=[near_edge(t,.037),near_edge(t+.020,.067),near_edge(t+.043,.057)]
            lock(art,sprig,.0029,.0013,"Thread",hair_pose,density=2)


def faye_woodland_hair(art, skull, point, fixed, hair_pose):
    """Sweep the honey-blond hair around the feather pin into a loose braid."""
    for side, count in [(-1, 9), (1, 8)]:
        for index in range(count):
            t = index / (count - 1)
            angle = side * lerp(.38, 1.87, t)
            path = [
                skull(.234 - .015*t, .34 - .37*t, .012),
                skull(.216 - .020*t, angle*.56, .031),
                skull(.167 - .022*t, angle + .12*side, .031),
                skull(.135 - .040*t, angle + .20*side, .015),
            ]
            shade = .81 + .20 * math.sin(index*1.47 + side)**2
            lock(art, path, .011 + .003*t, .0069, "Hair", fixed, shade)
            lock(art, [p + Vector((0,-.003,.004)) for p in path[1:]],
                 .0034, .0021, "Hair", fixed, shade + .15)

    nape = []
    for row in range(12):
        t = row/11
        strip = []
        for index in range(41):
            u = index/40
            angle = lerp(1.05,5.19,u)
            edge = .024+.059*abs(math.cos(math.pi*u))**2 + .005*math.sin(u*47)
            z = lerp(edge,.179,t)
            added = .012+.003*math.cos(u*74+t*1.8)*math.sin(math.pi*t)
            point_on_hair = skull(z,angle,added) + Vector((0,.002,.006*t))
            tone = .81+.11*math.cos(u*74+t*1.8)+.08*math.sin(u*13)
            strip.append((point_on_hair,fixed(point_on_hair),(u,t),tone))
        nape.append(strip)
    art.rings(nape,"Hair",False)
    for index in range(9):
        t = index/8
        angle = lerp(.93,4.70,t)
        back = [skull(.171,angle,.025),skull(.114,angle+.04,.021),
                skull(.071,angle+.15,.017),skull(.054+.011*math.sin(index*2.1),angle+.22,.010)]
        lock(art,back,.010,.0052,"Hair",fixed,.80+.055*(index%4))
        lock(art,[p+Vector((0,.003,.002)) for p in back[1:]],
             .0029,.0018,"Hair",fixed,.86+.039*(index%4))

    center = curve([
        point(-.107,.041,.151), point(-.130,.022,.090),
        point(-.133,-.016,.026), point(-.130,-.075,-.042),
        point(-.113,-.113,-.121), point(-.101,-.136,-.186),
        point(-.096,-.141,-.256),
    ], 9)
    for strand in range(3):
        points = []
        for index, position in enumerate(center):
            t = index / (len(center) - 1)
            tangent = (center[min(index+1,len(center)-1)] - center[max(index-1,0)]).normalized()
            across = tangent.cross(Vector((0,1,0))).normalized()
            face = across.cross(tangent)
            turn = TAU * (3.65*t + strand/3)
            radius = lerp(.0195,.011,t)
            points.append(position + radius*(across*math.sin(turn) + face*math.cos(turn)))
        tone = .82 + .084*strand
        lock(art, points, .0167, .0122, "Hair", hair_pose, tone, density=1)
        lock(art, [p + Vector((-.003,-.008,.002)) for p in points[3:-4]],
             .0033, .0027, "Hair", hair_pose, tone + .15, density=1)
        lock(art, [p + Vector((.003,-.005,-.004)) for p in points[6:-3]],
             .0025, .0017, "Hair", hair_pose, tone - .07, density=1)
    tie = center[-1]
    for index in range(3):
        band = tie + Vector((0,0,.010-.007*index))
        tube(art, [(band + Vector((0,0,z)), w, w*.91)
                   for z, w in [(-.003,.018),(-.001,.022),(.002,.022),(.004,.019)]],
             "HairTie" if index==1 else "Thread", hair_pose, sides=20)
    for index in range(6):
        side = (index-2.5)/2.5
        tail = [tie + Vector((side*.015,-.002,0)),
                tie + Vector((side*.021,-.003,-.026)),
                tie + Vector((side*.024 + .005,-.009,-.054+.004*index))]
        lock(art, tail, .0061,.004, "Hair", hair_pose, .81 + .040*index)
    for index in range(4):
        offset = index*.006
        loose = [skull(.211-offset,.48,.023), skull(.177-offset,.76,.024),
                 point(.111+offset,-.031,.094), point(.124+offset,-.052,.033),
                 point(.124+offset,-.073,-.008), point(.104+offset,-.098,-.040+.005*index)]
        lock(art, loose, .0063 - index*.0011, .0037, "Hair", fixed, .89+index*.048)

    pin = skull(.133,-1.32,.038) + Vector((-.002,-.006,.016))
    for index, (direction, length, width, material) in enumerate((
        ((-.097,.024,.062),.104,.015,"Leaf"),
        ((-.096,-.012,.017),.093,.013,"Feather"),
        ((-.050,.044,-.047),.071,.011,"Leaf"),
    )):
        axis = Vector(direction).normalized()
        across = axis.cross(Vector((0,1,0))).normalized()
        rows = []
        for row in range(19):
            t = row/18
            mid = pin + axis*(length*t) + Vector((0,-.005*math.sin(math.pi*t),0))
            span = width * max(.003,math.sin(math.pi*t))**.73
            feather = []
            for column in range(7):
                u = column/3 - 1
                notch = 1 - .12 * abs(u) * math.sin(t*76+index)
                vertex = mid + across*(u*span*notch) + Vector((0,.006*u*u,0))
                feather.append((vertex,fixed(vertex),(column/6,t),.86+.17*math.cos(t*32+u*2)))
            rows.append(feather)
        art.rings(rows, material, False)
        lock(art, [pin + axis*(length*t) + Vector((0,-.008,0)) for t in (0,.35,.72,.94)],
             .0017, .0012, "Thread" if index==1 else "LeafSpine", fixed)
    button = pin + Vector((0,-.006,0))
    tube(art, [(button + Vector((0,0,z)), w,w*.84)
               for z,w in [(-.006,.003),(-.004,.008),(0,.008),(.004,.003)]],
         "Thread",fixed,sides=12)


def elian_silver_waves(art, skull, point, fixed, hair_pose):
    """Sculpt Elian's deep side part, swept temples and curled silver nape."""
    for side,count in [(-1,16),(1,12)]:
        for index in range(count):
            t=index/(count-1)
            angle=side*lerp(.38,2.24,t)
            swept=[skull(.233-.015*t,.44+.13*t,.026)+Vector((0,0,.019)),
                   skull(.218-.020*t,angle*.64+.23,.037)+Vector((0,0,.016)),
                   skull(.191-.024*t,angle+.35*side,.041),
                   skull(.157-.039*t,angle+.49*side,.029),
                   skull(.104-.018*t,angle+.39*side,.020)]
            dye=.82+.18*math.sin(index*1.47+.30)**2
            lock(art,swept,.015+.004*t,.010,"Hair",fixed,dye)
            lock(art,[p+Vector((-.002,.002,.005)) for p in swept[1:-1]],
                 .0044,.0031,"SilverHair",fixed,.86+.16*math.sin(index*2.2)**2)

    for side in (-1,1):
        for index in range(9):
            t=index/8
            x=side*lerp(.028,.091,t)
            nape=[point(x*.82,.069,.187),point(x*1.16,.105,.108),point(x*1.18,.117,.041),
                  point(x*1.09,.091,-.019-.023*t),point(x*1.27,.065,-.038+.032*t)]
            lock(art,nape,.016,.010,"Hair",hair_pose,.82+.14*math.sin(index*1.43)**2)
            lock(art,[p+Vector((.006*side,.005,.001)) for p in nape[1:-1]],
                 .0031,.0029,"SilverHair",hair_pose,.83+.07*(index%3))

    for side,count in [(-1,3),(1,4)]:
        for index in range(count):
            t=index/(count-1)
            root=skull(.226,.50+.06*index,.034)+Vector((0,0,.018))
            strand=[root,point(side*(.044+.015*t),-.090,.207-.010*t),
                    point(side*(.049+.018*t),-.101,.152-.008*t),
                    point(side*(.069+.026*t),-.091,.113-.022*t),
                    point(side*(.095+.016*t),-.077,.123-.038*t)]
            lock(art,strand,.0108-.0024*t,.0065,"Hair",fixed,.92+.075*t)
            lock(art,[p+Vector((-.002,-.004,.002)) for p in strand[1:]],
                 .0032,.0025,"SilverHair",fixed,.94)


def silas_swept_hair(art, skull, point, fixed):
    """Lay short locks back from Silas’s part, with one loose forelock."""
    for side, count in [(-1, 15), (1, 11)]:
        for index in range(count):
            t=index/(count-1)
            brow=lerp(.187,.156,t)+.008*math.sin(index*1.65)
            angle=side*lerp(.49,2.02,t)
            sweep=[skull(.237-.009*t,.32+.14*t,.017)+Vector((0,0,.025)),
                   skull(.222-.012*t,angle*.54+.19,.035)+Vector((0,0,.021)),
                   skull(.193-.013*t,angle+.26*side,.046),
                   skull(brow,angle+.37*side,.029),
                   skull(.114-.035*t,angle+.52*side,.017)]
            dye=.82+.15*math.sin(index*1.37+.6*side)**2
            lock(art,sweep,.014+.007*t,.009,"Hair",fixed,dye)
            lock(art,[p+Vector((-.002,.002,.007)) for p in sweep[1:-1]],
                 .0040,.0029,"Hair",fixed,dye+.12)
    for side in (-1,1):
        for index in range(7):
            t=index/6
            x=lerp(.018,.075,t)*side
            nape=[point(x,.067,.170),point(x*1.18,.115,.112),
                  point(x*1.34,.106,.044),point(x*1.48,.078+.017*math.sin(index),-.022+.025*t)]
            lock(art,nape,.015,.010,"Hair",fixed,.82+.052*(index%4))
    for index in range(4):
        t=index/3
        forelock=[skull(.231,.32+.053*index,.031)+Vector((0,0,.017)),point(.034+.009*t,-.077,.193),
                  point(.027+.011*t,-.093,.140),point(.053+.015*t,-.086,.115-.014*t),
                  point(.076+.018*t,-.075,.119-.004*t)]
        lock(art,forelock,.0088-.0016*index,.0058,"Hair",fixed,.93+.035*index)


def silas_stubble(art, skull, point, fixed):
    """Keep the chin, moustache and sideburns close to the mapped face."""
    for side in (-1,1):
        for index in range(13):
            t=index/12
            along=side*lerp(.14,1.52,t)
            top=lerp(.040,.076,t)+.003*math.sin(index*3.08)
            strand=[skull(top,along,.0010),skull(top-.009,along-.08*side,.0017),
                    skull(top-.021,along-.11*side,.0020),skull(max(.010,top-.033),along-.15*side,.0010)]
            lock(art,strand,.0027,.0016,"Stubble",fixed,.93+.07*math.sin(index*3))
        for index in range(4):
            step=.0027*index
            moustache=[point(.009*side,-.077,.077+step),point(.022*side,-.079,.076+step),
                       point(.034*side,-.078,.072+step),point(.045*side,-.069,.067+step)]
            lock(art,moustache,.0018,.0012,"Stubble",fixed,.95+.046*index)
        for index in range(5):
            edge=(1.30+.12*index)*side
            strip=[skull(.127,edge,.009),skull(.107,edge,.007),skull(.089,edge-.07*side,.006)]
            lock(art,strip,.0047,.0032,"Hair",fixed,.84+.047*index)


def yuna_palace_hair(art, skull, point, fixed, hair_pose):
    """Sweep the dark hair into Yuna’s high tail and tie it with gold cord."""
    for side in (-1, 1):
        for index in range(10):
            t=index/9
            angle=side*lerp(.24,2.08,t)
            start=skull(lerp(.174,.115,t),angle,.013)
            path=[start,skull(lerp(.213,.169,t),angle+.22*side,.027),
                  skull(.233,angle+.60*side,.027)+Vector((0,0,.015)),
                  point(-.027,.108,.255)]
            dye=.81+.19*math.sin(index*1.37+.69*side)**2
            lock(art,path,.011+.004*t,.0063,"Hair",fixed,dye)
            lock(art,[p+Vector((0,0,.005)) for p in path[:3]],.0029,.0023,"Hair",fixed,dye+.16)

    for index in range(20):
        angle=index*TAU/20
        side=math.sin(angle);span=math.cos(angle)
        path=[point(-.029+.024*side,.100+.009*span,.257+.013*span),
              point(-.044+.039*side,.128+.027*span,.308+.022*span),
              point(-.060+.070*side,.172+.031*span,.236+.018*span),
              point(-.072+.086*side,.217+.037*span,.096),
              point(-.042+.092*side,.195+.030*span,-.078),
              point(-.061+.100*side,.235+.035*span,-.283+.061*abs(side)+.025*math.sin(index*1.71))]
        dye=.79+.16*math.sin(index*1.69)**2+.057*span
        lock(art,path,.019+.005*abs(side),.014,"Hair",hair_pose,dye)
        lock(art,[p+Vector((side*.009,span*.010,.002)) for p in path[1:-1]],
             .0037,.0026,"Hair",hair_pose,dye+.12)

    for side,count in [(-1,4),(1,3)]:
        for index in range(count):
            slip=.005*index
            fall=[skull(.226,side*.21+.15,.025)+Vector((0,0,.018)),
                  skull(.186,side*(.73+slip*7),.043),
                  point(side*(.092+slip),-.084,.130-slip),
                  point(side*(.087+slip),-.087,.065),
                  point(side*(.106+slip),-.078,-.027-.33*slip),
                  point(side*(.097+slip),-.089,-.082-slip*(3 if side<0 else 1))]
            lock(art,fall,.0076-.0012*index,.0049,"Hair",fixed,.93+.064*index)

    knot=point(-.029,.109,.260)
    for turn in range(3):
        cord=[knot+Vector((.043*math.sin(a),.032*math.cos(a),.012*math.sin(a)+.006*turn))
              for a in (i*TAU/26 for i in range(27))]
        lock(art,cord,.0041,.0036,"PalaceGold",fixed,.86+.10*turn,density=1)
    for strand in range(2):
        tie=[knot+Vector((-.039,-.006,.002)),point(-.104,.113,.216),
             point(-.130-.019*strand,.132,.126),point(-.143-.025*strand,.168,.019-.042*strand)]
        lock(art,tie,.007,.0034,"PalaceGold",hair_pose)
        end=tie[-1]
        tube(art,[(end+Vector((.002*i,0,dz)),w,d) for i,(dz,w,d) in enumerate(
                  [(0,.005,.004),(-.012,.006,.005),(-.033,.014,.008),(-.038,.012,.006)])],
             lambda i,j:"Thread" if i==0 else "PalaceGold",hair_pose,sides=14)


def noor_observatory_hair(art, skull, point, fixed, hair_pose):
    """Part Noor’s raised waves around the face, with loose lengths over both shoulders."""
    for side, count in [(-1, 10), (1, 8)]:
        for index in range(count):
            t = index/(count-1)
            angle = side*lerp(.44 if side<0 else .72, 1.94, t)
            brow = lerp(.167, .111, t)+.011*math.sin(index*2.16)
            sweep = [
                skull(.230-.020*t, .22+.18*t, .022)+Vector((-.009 if side<0 else .006, 0, .024)),
                skull(.215-.020*t, angle*.66+.16*(side>0), .031)+Vector((0, 0, .012)),
                skull(.190-.025*t, angle+.13*side, .034),
                skull(brow, angle-.06*side, .024),
            ]
            dye = .86+.14*math.sin(1.43*index+.8*side)**2
            lock(art, sweep, .012+.005*t, .008, "Hair", fixed, dye)
            lock(art, [p+Vector((0, -.002, .006)) for p in sweep[1:]],
                 .0037, .0026, "Hair", fixed, min(1.16, dye+.12))

    for index in range(13):
        x = lerp(-.089, .089, index/12)
        phase = index*1.49
        fall = []
        for step in range(17):
            t = step/16
            wave = math.sin(t*TAU*1.75+phase)
            fall.append(point(x*lerp(.73, 1.65, t)+.022*wave*math.sin(math.pi*t),
                              lerp(.050, .150, math.sin(t*1.73))+
                              .015*math.cos(t*TAU*1.55+phase)*t,
                              lerp(.224, -.249+.049*abs(x)/.09+.024*math.sin(1.89*index), t)))
        dye = .82+.045*(index%5)
        lock(art, fall, .024, .0175, "Hair", hair_pose, dye, density=1)
        lock(art, [p+Vector((-.003, .011, .005)) for p in fall[4:-1]],
             .0054, .0047, "Hair", hair_pose, dye+.087, density=1)

    for side, count in [(-1, 4), (1, 5)]:
        for index in range(count):
            front = .010*index
            length = .171+.023*index+.032*(side>0)
            wave = []
            for step in range(15):
                t = step/14
                flutter = .022*math.sin(t*TAU*1.47+index*.90)*math.sin(math.pi*t)
                since_temple = math.sin(t*1.49)
                wave.append(point(side*(lerp(.105, .154+front*.51, since_temple)+flutter),
                                  .030-front-since_temple*(.054+.011*index)+.009*math.cos(t*TAU*1.48),
                                  lerp(.149-.014*index, -length, t)))
            dye = .89+.047*(index%4)
            lock(art, wave, .014+.0015*(index%3), .011, "Hair", hair_pose, dye, density=1)
            lock(art, [p+Vector((-.001*side, -.009, .002)) for p in wave[3:-1]],
                 .0041, .0028, "Hair", hair_pose, dye+.105, density=1)

    temple = point(-.103, -.071, .169)
    orbit = [temple+Vector((.019*math.sin(angle)*.70, -.010*math.sin(angle), .021*math.cos(angle)))
             for angle in (j*TAU/24 for j in range(25))]
    lock(art, orbit, .0028, .0026, "AstrolabeBrass", fixed, density=1)
    for angle in [0, TAU/4, TAU/2, TAU*3/4]:
        spoke = Vector((.017*math.sin(angle), -.006, .024*math.cos(angle)))
        lock(art, [temple, temple+spoke], .0023, .0023, "Thread", fixed)
    for offset in [0, .012]:
        chain = [skull(lerp(.218, .139, t), lerp(-.21, -1.81, t), .050+.009*math.sin(math.pi*t))+
                 Vector((-.008, 0, .024*(1-t) - offset)) for t in (j/22 for j in range(23))]
        lock(art, chain, .0021, .0021, "AstrolabeBrass", fixed, density=1)
        for point_on_chain in chain[2::4]:
            tube(art, [(point_on_chain+Vector((0, 0, z)), r, r)
                       for z, r in [(-.003, .001), (0, .0035), (.003, .001)]],
                 "Thread", fixed, sides=7)
    for side in (-1, 1):
        stud = point(side*.103, -.028, .081)
        drop = stud+Vector((side*.003, -.026, -.058 if side<0 else -.078))
        lock(art, [stud, stud.lerp(drop, .61)+Vector((0, -.002, .003)), drop],
             .0026, .0024, "AstrolabeBrass", fixed)
        tube(art, [(drop+Vector((0, 0, z)), rx, ry) for z, rx, ry in
                   [(-.016, .001, .001), (-.006, .007, .005),
                    (.004, .008, .006), (.012, .003, .003), (.016, .001, .001)]],
             lambda row, col: "AstrolabeBrass" if row==3 else "StarGlass", fixed, sides=12)


def vela_lightkeeper_hair(art, skull, point, fixed, hair_pose):
    """Keep Vela’s broad side braid, with a loose lock over the opposite cheek."""
    for side,count in [(-1,9),(1,7)]:
        for index in range(count):
            t=index/(count-1)
            angle=side*lerp(.47,1.73,t)
            drop=lerp(.155,.106,t)+.010*math.sin(index*2.45)
            path=[
                skull(.232-.013*t,-.29+.44*t,.013)+Vector((0,0,.014)),
                skull(.207-.018*t,angle*.51,.028),
                skull(.177-.029*t,angle+.15*side,.027),
                skull(drop,angle-.09*side,.013),
            ]
            tone=.82+.18*math.sin(1.28*index+side)**2
            lock(art,path,.010+.004*t,.008,"Hair",fixed,tone)
            lock(art,[p+Vector((0,-.003,.004)) for p in path[1:]],.0033,.0019,"Hair",fixed,tone+.10)

    center=curve([
        point(-.098,.038,.146),point(-.126,.012,.100),point(-.131,-.022,.041),
        point(-.124,-.069,-.037),point(-.112,-.108,-.115),
        point(-.103,-.134,-.183),point(-.095,-.134,-.246),
    ],9)
    for strand in range(3):
        crossing=[]
        for index,position in enumerate(center):
            t=index/(len(center)-1)
            tangent=(center[min(index+1,len(center)-1)]-center[max(0,index-1)]).normalized()
            across=tangent.cross(Vector((0,1,0))).normalized()
            face=across.cross(tangent).normalized()
            turn=t*TAU*3.65+strand*TAU/3
            reach=lerp(.021,.015,t)*(.93+.10*math.sin(t*4.2))
            crossing.append(position+reach*(across*math.sin(turn)+face*math.cos(turn)))
        lock(art,crossing,.020,.015,"Hair",hair_pose,.84+.065*strand,density=1)
        highlighted=[p+Vector((-.004,-.008,.003)) for p in crossing[4:-6]]
        lock(art,highlighted,.0041,.0027,"Hair",hair_pose,.97+.041*strand,density=1)
    for index in [10,22,35,47]:
        tie=center[index]
        radius=lerp(.030,.021,index/len(center))
        tube(art,[(tie+Vector((-.004,0,z)),radius+dr,radius*.91+dr)
                  for z,dr in [(-.006,-.002),(-.003,.002),(.003,.002),(.006,-.003)]],
             lambda row,column:"Leather" if row in (0,2) else "Thread",hair_pose,sides=24)
    for index in range(3):
        offset=.007*index
        strand=[skull(.193-offset,.68,.010),skull(.152-offset,.89,.016),
                point(.112+offset,-.050,.063),point(.111+offset,-.076,.000),
                point(.127+offset,-.089,-.048),point(.146+offset,-.079,-.024)]
        lock(art,strand,.0058-.0011*index,.004,"Hair",fixed,.91+.059*index)
    for side in (-1,1):
        jewel=point(side*.096,-.008,.041)
        ring=[jewel+Vector((side*.003*math.sin(a),.011*math.sin(a),.010*math.cos(a)))
              for a in (TAU*i/20 for i in range(21))]
        lock(art,ring,.0025,.0022,"Thread",fixed,density=1)
        drop=jewel+Vector((side*.002,-.001,-.016))
        tube(art,[(drop+Vector((0,0,z)),rx,ry) for z,rx,ry in
                   [(-.012,.001,.001),(-.008,.005,.004),(0,.008,.006),(.008,.004,.004),(.012,.001,.001)]],
             "SeaGlass",fixed,sides=14)
    circlet=[skull(lerp(.137,.230,i/24),lerp(-2.15,-.29,i/24),.033)+Vector((-.003,0,.007))
             for i in range(25)]
    lock(art,circlet,.0038,.0028,"Thread",fixed,density=1)


def esme_silver_braid(art, skull, point, fixed, hair_pose):
    """Sweep the silver hair into the braid worn over Esme's right shoulder."""
    for side,count in [(-1,8),(1,6)]:
        for index in range(count):
            t=index/(count-1)
            angle=side*lerp(.48,1.62,t)
            end=lerp(.156,.093,t)+.009*math.sin(2.21*index)
            path=[skull(.236-.011*t,-.16+.48*t,.009)+Vector((0,0,.019)),
                  skull(.216-.011*t,angle*.58,.025)+Vector((0,0,.009)),
                  skull(.177-.017*t,angle+.13*side,.023),skull(end,angle-.13*side,.015)]
            tone=.85+.17*math.sin(1.39*index)**2
            lock(art,path,.010+.003*t,.0057,"Hair",fixed,tone)
            lock(art,[p+Vector((0,-.004,.002)) for p in path[1:]],.0027,.0018,"Hair",fixed,tone+.13)

    centerline=curve([point(-.103,.031,.145),point(-.118,.010,.087),point(-.124,-.035,.029),
                      point(-.113,-.092,-.047),point(-.096,-.128,-.144),
                      point(-.106,-.141,-.225),point(-.093,-.139,-.283)],8)
    for strand in range(3):
        path=[]
        for index,p in enumerate(centerline):
            t=index/(len(centerline)-1)
            span=lerp(.016,.0085,t)
            tangent=(centerline[min(index+1,len(centerline)-1)]-centerline[max(0,index-1)]).normalized()
            cross=tangent.cross(Vector((0,1,0))).normalized()
            face=cross.cross(tangent).normalized()
            turn=t*TAU*4.10+TAU*strand/3
            path.append(p+span*(cross*math.sin(turn)+face*math.cos(turn)))
        lock(art,path,.0147,.0104,"Hair",hair_pose,.96-.055*strand,density=1)
        fine=[p+Vector((-.003,-.006,0)) for p in path[4:-7]]
        lock(art,fine,.0031,.0025,"Hair",hair_pose,1.07,density=1)

    for index in [8,35,43]:
        tie=centerline[index]
        radius=.019 if index<35 else .014
        tube(art,[(tie+Vector((0,0,z)),radius+d,radius*.85+d) for z,d in
                  [(-.004,-.002),(-.002,.002),(.003,.001),(.005,-.002)]],"Thread",hair_pose,sides=16)
    crown=[skull(lerp(.173,.221,i/21),lerp(-2.31,-.38,i/21),.020)+Vector((0,0,.014))
           for i in range(22)]
    lock(art,crown,.0038,.0030,"Thread",fixed,1.06,density=1)
    for side in (-1,1):
        drop=[point(side*(.093+.002*math.sin(a)),-.010+.007*math.sin(a),.059+.012*math.cos(a))
              for a in (i*TAU/16 for i in range(17))]
        lock(art,drop,.0025,.0022,"Thread",fixed,1.08,density=1)


def maelin_hospice_braid(art, skull, point, fixed, hair_pose):
    """Comb the brow into a low plait and bring it over the right shoulder."""
    for side, count in [(-1, 10), (1, 6)]:
        for i in range(count):
            t = i / (count - 1)
            a = side * (.54 + 1.30 * t)
            root = skull(.228 - .017 * t, .30 - .21 * t, .018)
            front = skull(.188 - .021 * t, a * .61, .028)
            wave = skull(.148 + .011 * math.cos(i), a, .019)
            tip = skull(.082 + .040 * t, a + side * .26, .010)
            tone = .85 + .24 * math.sin(i * 1.77) ** 2
            lock(art, [root, front, wave, tip], .011 + .006 * t, .007, "Hair", fixed, tone)

    center = curve([point(-.097,.030,.128), point(-.111,-.006,.062), point(-.123,-.054,-.017),
                    point(-.117,-.112,-.083), point(-.102,-.144,-.162),
                    point(-.106,-.154,-.234), point(-.095,-.146,-.298)], 8)
    for strand in range(3):
        path = []
        for i, p in enumerate(center):
            t = i / (len(center) - 1)
            tangent = (center[min(i+1,len(center)-1)] - center[max(0,i-1)]).normalized()
            side = tangent.cross(Vector((0,1,0))).normalized()
            front = side.cross(tangent)
            turn = TAU * (3.55 * t + strand / 3)
            radius = lerp(.018, .010, t)
            path.append(p + radius * (side * math.sin(turn) + front * .74 * math.cos(turn)))
        lock(art, path, .017, .010, "Hair", hair_pose, .89 + .09 * strand, density=1)
        ridge = [p + Vector((-.003,-.006,0)) for p in path[6:-7]]
        lock(art, ridge, .004, .0025, "Hair", hair_pose, 1.11, density=1)
    tie = center[38]
    for height in (-.006, .001, .008):
        tube(art, [(tie + Vector((0,0,height+z)), r, r * .89)
                   for z,r in [(-.004,.016),(-.002,.019),(.002,.019),(.004,.016)]],
             "HairTie", hair_pose, sides=16)


def scalp_coils(art, skull, fixed, hair_edge, fullness=1.0, gray_temples=False):
    """Lay small overlapping coils against the scalp."""
    counts = (27, 24, 21, 16, 13, 9, 6) if gray_temples else (24, 21, 17, 13, 8, 4)
    for tier, count in enumerate(counts):
        travel = .05 + tier * (.151 if gray_temples else .169)
        for index in range(count):
            angle = TAU * (index + .49 * (tier % 2)) / count
            z = lerp(hair_edge(angle) + .004, .235, travel)
            z += .0023 * math.sin(index * 3.17 + tier)
            center = skull(z, angle, .009 + .012*(fullness-1))
            tangent = (skull(z, angle + .035) - skull(z, angle - .035)).normalized()
            meridian = (skull(z + .002, angle) - skull(z - .002, angle)).normalized()
            normal = tangent.cross(meridian).normalized()
            start = index * 1.78 + tier * .88
            radius = lerp(.0126, .0069, travel) * (1 + .12 * math.sin(index * 2.83 + tier)) * fullness
            path = []
            for step in range(10):
                t = step / 9
                roll = start + (1.06 + .11 * math.sin(index * 2.0)) * TAU * t
                ring = radius * lerp(1.0, .44, t)
                arch = math.sin(t * math.pi)
                relief = .0036 + .0044 * travel + .0071 * arch
                relief += 4 * (fullness-1) * (.010*travel*arch - .012*(1-arch))
                path.append(center + ring * (tangent * math.cos(roll) + meridian * math.sin(roll))
                            + normal * relief)
            temple = abs(math.sin(angle))>.85 and travel<.39
            finish = "SilverHair" if gray_temples and temple and (tier==0 or index%3!=0) else "Hair"
            lock(art, path, .0049, .0041, finish, fixed,
                 .88 + .14 * math.sin(index * 1.91 + tier * 2.13) ** 2, density=1)


def tovin_survey_hair(art, skull, point, fixed, hair_edge, hair_pose):
    """Lift the curl cap with his knotted slate-colored survey band."""
    scalp_coils(art, skull, fixed, hair_edge, 1.15)
    band = []
    for i in range(9):
        t = i / 8
        row = []
        for j in range(64):
            a = TAU * j / 64
            z = .141 + .045 * max(0, math.cos(a)) + .036 * (t - .5)
            z += .009 * math.sin(a - .45)
            relief = .022 + .003 * math.sin(t * math.pi) + .0018 * math.cos(a * 12) * t
            p = skull(z, a, relief)
            row.append((p, fixed(p), (j / 64, t), .92 + .13 * math.sin(t * math.pi)))
        band.append(row)
    art.rings(band, lambda i,j: "BandSeam" if i in (0, 7) else "HairTie")

    knot = point(-.064, .105, .136)
    for side in (-1, 1):
        end = []
        for i in range(15):
            t = i / 14
            row = []
            for j in range(7):
                u = j / 6
                width = .023 * math.sin(t * math.pi * .91) + .011
                x = -.028 * t + side * (.052 * t + (u-.5) * width)
                y = .012 * t + .008 * math.sin(t * TAU + u * 4)
                z = -( .088 if side > 0 else .139) * t + .034 * u * t ** 3
                p = knot + Vector((x,y,z))
                row.append((p, hair_pose(p), (u,t), .86 + .19 * math.sin(u * math.pi)))
            end.append(row)
        art.rings(end, "HairTie", False, side > 0)
        art.rings(end, "HairTie", False, side < 0)
    tube(art, [(knot + Vector((0,0,z)), r, r*.69)
               for z,r in [(-.018,.008),(-.014,.017),(0,.025),(.015,.017),(.018,.010)]],
         "BandSeam", fixed, sides=16)


def petra_engineer_hair(art, skull, point, fixed, hair_edge):
    """Set the soot goggles into loose copper curls above Petra's brow."""
    scalp_coils(art,skull,fixed,hair_edge,1.35)
    for ring,count in enumerate((20,17,12)):
        for index in range(count):
            t=index/count
            angle=TAU*(t+.027*(ring%2))+.108*math.sin(index*2.16+ring)
            edge=hair_edge(angle)
            side=abs(math.sin(angle))
            rear=max(0,-math.cos(angle))
            z=lerp(edge,.179,ring*.25) - (.028*side+.020*rear)*(1-ring*.37)
            z+=.009*math.sin(index*2.17+ring)
            start=skull(max(.041,z),angle,.022+.009*side+.009*rear)
            tangent=Vector((math.cos(angle),math.sin(angle),0)).normalized()
            outward=Vector((math.sin(angle),-math.cos(angle),.12)).normalized()
            radius=(.019-.0029*ring)*(1+.27*math.cos(index*3.19+ring))
            curl=[]
            for step in range(19):
                p=step/18
                turn=TAU*((1.22+.33*math.sin(index*1.6+ring))*p+.371*index+.22*ring)
                contraction=lerp(1.0,.63,p)
                curl.append(start+tangent*(radius*math.sin(turn)*contraction)
                            +Vector((0,0,radius*(.78+.21*math.sin(index*7.18))*math.cos(turn)*contraction-.013*p))
                            +outward*(.009*math.sin(p*math.pi)+.013*p))
            tone=.78+.19*math.sin(index*1.97+ring*1.31)**2
            lock(art,curl,.0046,.0037,"Hair",fixed,tone,density=1)
            lock(art,[position+outward*.0024 for position in curl[3:-2]],
                 .0017,.0013,"Hair",fixed,tone+.14,density=1)

    crown=[
        (.172,23,.017),(.196,20,.016),(.217,17,.014),(.232,13,.012),(.240,8,.010),
    ]
    for layer,(z,count,radius) in enumerate(crown):
        for index in range(count):
            angle=TAU*(index+.41*(layer%2))/count+.115*math.sin(index*2.41+layer)
            if z<hair_edge(angle)+.012:continue
            origin=skull(z,angle,.020+.005*math.sin(index*4.18+layer))+Vector((0,0,.014+.013*(layer/4)+.005*math.sin(index*3.18)))
            tangent=Vector((math.cos(angle),math.sin(angle),0))
            outward=Vector((math.sin(angle),-math.cos(angle),.25+.23*layer)).normalized()
            ascent=outward.cross(tangent).normalized()
            curl=[]
            for step in range(23):
                t=step/22
                turn=TAU*((.99+.39*math.sin(index*3.81-layer))*t+.77*index+.26*layer)
                ripple=radius*(1-.41*t+.26*math.sin(index*3.43))
                curl.append(origin+ripple*(math.cos(turn)*tangent+math.sin(turn)*ascent*(.79+.27*math.cos(index*2.12)))
                            +outward*(.003+.010*math.sin(math.pi*t)**.8))
            tone=.78+.18*math.sin(index*2.6+layer*1.9)**2
            lock(art,curl,.0046,.0036,"Hair",fixed,tone,density=1)

    band=[]
    for row in range(51):
        t=row/50
        angle=lerp(.52,TAU-.52,t)
        z=lerp(.198,.143,math.sin(math.pi*t))
        strip=[]
        for column in range(7):
            u=column/6
            p=skull(z+.022*(u-.5),angle,.044+.002*math.sin(math.pi*u))
            strip.append((p,fixed(p),(u,t),.91+.105*math.cos(u*8)))
        band.append(strip)
    art.rings(band,lambda i,j:"Thread" if j in (0,5) else "Leather",False)

    centers=[]
    for side in (-1,1):
        center=point(side*.048,-.081,.202+side*.002)
        centers.append(center)
        normal=Vector((side*.24,-.87,.43)).normalized()
        across=Vector((1,side*.22,0)).normalized()
        rise=normal.cross(across).normalized()
        across=rise.cross(normal)
        frame=[]
        for row,(radius,depth) in enumerate(((.036,-.006),(.041,-.001),(.041,.009),
                                            (.037,.015),(.033,.016),(.031,.013))):
            rim=[]
            for index in range(36):
                angle=TAU*index/36
                p=center+normal*depth+radius*(math.cos(angle)*across+math.sin(angle)*rise*.88)
                tone=.87+.16*math.cos(3*angle)+.08*math.cos(index*1.48)
                rim.append((p,fixed(p),(index/36,row/5),tone))
            frame.append(rim)
        art.rings(frame,lambda i,j:"Leather" if i==0 else "KestBrass")
        lens=[]
        for row,(radius,depth) in enumerate(((.001,.021),(.011,.0208),(.021,.0199),(.0316,.0154))):
            surface=[]
            for index in range(36):
                angle=TAU*index/36
                p=center+normal*depth+radius*(math.cos(angle)*across+math.sin(angle)*rise*.88)
                glare=math.exp(-((math.sin(angle)-.53)*3.1)**2-((math.cos(angle)+.56)*2.9)**2)
                surface.append((p,fixed(p),(index/36,row/3),.75+.20*math.sin(angle)+.80*glare))
            lens.append(surface)
        art.rings(lens,"Jewel")
        for index in range(5):
            start=center+normal*.013+across*side*.036+rise*(index-2)*.006
            lock(art,[start,start+Vector((side*.007,-.001,.003))],.0020,.0018,"Thread",fixed)
    left,right=centers
    bridge=left.lerp(right,.50)+Vector((0,-.003,.015))
    lock(art,[left+Vector((.031,0,.010)),bridge,right+Vector((-.031,0,.010))],
         .0059,.0050,"KestBrass",fixed)


def sable_coils(art, skull, point, fixed, hair_edge):
    scalp_coils(art, skull, fixed, hair_edge)
    for side in (-1, 1):
        hoop = [point(side * (.096 + .002 * math.sin(a)), -.006 + .012 * math.sin(a),
                      .071 + .0165 * math.cos(a)) for a in (TAU * j / 13 for j in range(14))]
        lock(art, hoop, .0028, .0025, "Thread", fixed, 1.03, density=1)


def meret_hair_and_cap(art, skull, fixed):
    """Frame the face with loose auburn waves and tuck the linen behind them."""
    for side in (-1, 1):
        for strand in range(8):
            t = strand / 7
            angle = side * lerp(.62, 2.12, t)
            end = .047 + .018 * math.sin(strand * 2.23 + side) + .025 * t
            path = [skull(.219 - .013 * t, angle - side * .27, .011),
                    skull(.190 - .009 * t, angle - side * .20, .028),
                    skull(.143, angle + side * .16, .036),
                    skull(.105, angle + side * .31, .032),
                    skull(end + .008, angle + side * .12, .030),
                    skull(end, angle - side * .18, .022),
                    skull(end + .019, angle - side * .29, .019)]
            lock(art, path, .0114 + .0032 * t, .0086, "Hair", fixed,
                 .87 + .13 * math.cos(strand * 1.67) ** 2)
    rows = []
    for i in range(15):
        travel = i / 14
        row = []
        for j in range(56):
            angle = TAU * j / 56
            front = smooth(-.47, .89, math.cos(angle))
            edge = lerp(.078, .189, front) + .007 * math.sin(angle * 1.2)
            height = lerp(edge, .240, travel)
            pleat = .0049 * math.cos(angle * 5.8 - travel * 12) * (1 - travel)
            hem = .005 * math.exp(-((travel - .114) / .089) ** 2)
            p = skull(height, angle, lerp(.051, .031, travel) + pleat + hem)
            p += Vector((.005 * (1 - front) * travel, .011 * (1 - front), .014 * travel))
            pigment = .83 + .129 * math.cos(angle * 6.3 - travel * 13) ** 2 + .056 * front
            row.append((p, fixed(p), (j / 56, travel), pigment))
        rows.append(row)
    center = (skull(.243, 0) + skull(.243, TAU / 2)) * .5 + Vector((.004, .008, .019))
    rows.append([(center.lerp(p, .46), fixed(center), (uv[0], 1.08), dye)
                 for p, _, uv, dye in rows[-1]])
    rows.append([(center, fixed(center), (uv[0], 1.12), .91) for _, _, uv, _ in rows[-1]])
    art.rings(rows, "Linen")


def tem_hair_and_wrap(art, skull, point, fixed, hair_pose):
    """Wind-swept crown locks, temple waves and a low tied bundle."""
    band = []
    for row_index in range(10):
        t = row_index / 9
        row = []
        for column in range(56):
            angle = TAU * column / 56
            front = smooth(-.70, .90, math.cos(angle))
            low = lerp(.088, .141, front) - .010 * math.sin(angle - .55)
            z = low + .036 * t + .003 * math.sin(angle * 3 + t * 9)
            fold = .005 * math.sin(math.pi * t) + .002 * math.cos(t * 18 + angle)
            p = skull(z, angle, .020 + fold)
            row.append((p, fixed(p), (column / 56, t), .82 + .17 * math.sin(t * 9 + angle * .6) ** 2))
        band.append(row)
    art.rings(band, "HairTie")
    for index in range(17):
        t = index / 16
        a = lerp(-2.66, 2.57, t)
        lean = .026 * math.sin(index * 2.23)
        end = .162 + .040 * max(0, math.cos(a)) + lean
        path = [skull(.236, a * .37 - .57, .010) + Vector((0, 0, .013)),
                skull(.224, a * .62 - .48, .028) + Vector((0, 0, .015)),
                skull(.208 + lean * .19, a * .87 - .25, .037),
                skull(max(end + .002, .184), a + .13, .031),
                skull(end, a + .30, .023)]
        lock(art, path, .010 + .006 * math.sin(t * math.pi), .007, "Hair", fixed,
             .78 + .25 * math.cos(index * 1.92) ** 2)
    for side in (-1, 1):
        for index in range(6):
            t = index / 5
            a = side * lerp(.83, 2.02, t)
            tip = .082 + .029 * t + .018 * math.sin(index * 2.35 + side)
            path = [skull(.208, a - side * .40, .021),
                    skull(.184, a - side * .13, .044),
                    skull(.140, a + side * .19, .034),
                    skull(.102, a + side * .11, .027),
                    skull(tip, a - side * .08, .021),
                    skull(tip + .010, a - side * .17, .013)]
            lock(art, path, .007 + .005 * t, .006, "Hair", fixed, .83 + .17 * math.sin(index * 1.43) ** 2)
    tie = point(.055, .120, .077)
    for index in range(9):
        angle = TAU * index / 9
        x, y = .027 * math.cos(angle), .022 * math.sin(angle)
        path = [point(.039 + x, .105 + y, .104),
                point(.072 + x, .160 + y, .058),
                point(.094 + x * 1.30, .173 + y, -.021),
                point(.125 + x * 1.15, .158 + y, -.100),
                point(.134 + x, .118 + y, -.148 + .027 * math.sin(angle))]
        lock(art, path, .0158, .012, "Hair", hair_pose, .89 + .105 * math.cos(angle * 2))
    for rise in [-.005, .006, .017]:
        points = [tie + Vector((.041 * math.sin(a), .030 * math.cos(a), rise + .006 * math.sin(a)))
                  for a in (TAU * i / 18 for i in range(19))]
        lock(art, points, .0041, .0033, "HairTie", fixed, density=1)
    for sign in (-1, 1):
        paths = []
        for j in range(11):
            t = j / 10
            row = []
            for k in range(7):
                u = k / 6
                p = tie + Vector((.015 + .078 * t + (u - .5) * .037 * (1 - .6*t),
                                  .022 + .041 * t + .013 * math.sin(t * 7) * (u-.5),
                                  .016 + sign * t * .036 - .066 * t * t + .005 * math.sin(u*5+t*6)))
                row.append((p, hair_pose(p), (u,t), .84 + .18 * math.sin(u * 5 + t * 2) ** 2))
            paths.append(row)
        art.rings(paths, "HairTie", False)


def linnet_hair(art, skull, fixed):
    """Loose ash-blond layers sweep away from the center of the face."""
    for side in (-1, 1):
        for index in range(10):
            t = index / 9
            root = side * lerp(.22,.93,t) + .15
            end = side * lerp(.22,1.74,t) - .19
            fall = lerp(.168,.115,t) + .016*math.sin(2.4*index+side)
            path = [
                skull(.232-.014*t,root,.008)+Vector((0,0,.010)),
                skull(.220-.006*t,root*.71+end*.23,.023)+Vector((0,0,.016)),
                skull(.191-.010*t,lerp(root,end,.66),.034),
                skull(fall+.016,end+.13*side,.023),
                skull(fall,end+.27*side,.015),
                skull(fall+.012,end+.37*side,.010),
            ]
            lock(art,path,.0108+.0054*t,.0078,"Hair",fixed,.83+.21*math.cos(1.83*index)**2)
    for index in range(21):
        t = index / 20
        angle = lerp(.78,TAU-.82,t)
        tail = .089+.013*math.cos(index*2.26)
        path = [
            skull(.230,lerp(angle,math.pi,.20),.012)+Vector((0,0,.015)),
            skull(.205,angle+.10,.021),
            skull(.167,angle+.24,.026),
            skull(.119,angle+.27,.020),
            skull(tail,angle+.16,.011),
        ]
        lock(art,path,.0095,.0069,"Hair",fixed,.80+.23*math.cos(index*1.47)**2)


def arden_beard(art, skull, fixed):
    """Shape the beard against the jaw and leave the center of the lips clear."""
    jaw = []
    for row_index in range(14):
        t = row_index / 13
        row = []
        for column in range(57):
            u = column / 56
            angle = lerp(-1.92,1.92,u)
            side = smooth(.43,1.48,abs(angle))
            start = .006+.034*side
            end = .050+.066*side+.0026*math.sin(angle*13)
            z = lerp(start,end,t)
            full = .0057*math.sin(math.pi*t)**.7+.0034*side
            grain = .0012*math.sin(angle*53+t*6)
            p = skull(z,angle,max(.001,full+grain))
            row.append((p,fixed(p),(u,t),.81+.14*math.sin(21*angle+t*2.1)**2))
        jaw.append(row)
    art.rings(jaw,"Hair",False)
    for side in (-1,1):
        for index in range(6):
            t=index/5
            line = [
                skull(.079+.006*t,side*.061,.0076),
                skull(.077+.008*t,side*.23,.010),
                skull(.071+.006*t,side*.43,.0095),
                skull(.061+.010*t,side*.65,.0082),
                skull(.054+.014*t,side*.78,.0058),
            ]
            lock(art,line,.0029+.001*t,.0035,"Hair",fixed,.84+.12*t)
        for index in range(5):
            a = side*(1.39+.069*index)
            lock(art,[skull(.144,a,.010),skull(.118,a-.10*side,.009),
                      skull(.098,a-.18*side,.009),skull(.084,a-.28*side,.008)],
                 .0038,.0032,"Hair",fixed,.88+.025*index)


def rook_waves(art, skull, fixed):
    """Fit the low side part and short, silvered temple hair."""
    for index in range(19):
        t = index / 18
        angle = lerp(-1.36, 1.27, t)
        end = .198 - .019 * math.cos(angle*1.4) + .008 * math.sin(index*1.35)
        fork = .30 * math.sin(angle + .70)
        route = [
            skull(.231+.008*math.sin(t*math.pi),.58+angle*.36,.012),
            skull(.229-.026*abs(angle)/1.4,angle*.54+.28,.024),
            skull(.211+.008*math.sin(t*3.7),angle-.09,.028),
            skull(end+.014,angle-.12+fork,.020),
            skull(end,angle+.025+fork,.011),
        ]
        lock(art,route,.0108+.0022*math.cos(t*6),.0067,"Hair",fixed,
             .85+.16*math.sin(index*2.17)**2)
        fine = [p+Vector((0,-.0024,.0045)) for p in route[1:-1]]
        lock(art,fine,.0027,.0018,"Hair",fixed,.98+.13*math.sin(index*1.69)**2)

    for direction in [-1,1]:
        for index in range(13):
            t=index/12
            angle=direction*lerp(1.29,2.62,t)
            height=lerp(.152,.080,t)+.006*math.cos(index*2.1)
            path=[
                skull(height+.055,angle-direction*.18,.013),
                skull(height+.037,angle-direction*.12,.015),
                skull(height+.018,angle+direction*.11,.011),
                skull(height,angle+direction*.21,.008),
            ]
            shade="SilverHair" if index%4!=3 and t<.90 else "Hair"
            lock(art,path,.0069,.0038,shade,fixed,.78+.16*math.cos(index*1.82)**2)
    for index in range(12):
        angle=lerp(2.05,4.26,index/11)
        crest = .231-.019*abs(math.sin(angle))
        path=[
            skull(crest,angle-.31,.013),
            skull(.181,angle-.055,.020),
            skull(.126+.013*math.cos(index*1.5),angle+.11,.015),
            skull(.082+.009*math.sin(index*2.1),angle+.18,.009),
        ]
        lock(art,path,.0125,.0068,"Hair",fixed,.82+.12*math.cos(index*1.13)**2)


def galen_silver_hair(art, skull, point, fixed):
    """Leave the crown clear and tie the long silver sides at the nape."""
    side_hair=[]
    for row in range(21):
        t=row/20
        strip=[]
        for index in range(61):
            u=index/60
            a=lerp(.94,TAU-.92,u)
            rear=max(0,-math.cos(a))
            edge=.060-.014*rear+.009*math.cos(19*a)
            upper=.193+.025*rear+.009*math.sin(4*a)
            z=lerp(edge,upper,t)
            fold=.0044*math.cos(a*15+t*8+math.sin(a*3.2))
            p=skull(z,a,.014+.009*rear+fold)
            strip.append((p,fixed(p),(u,t),.86+.13*math.cos(13*a+t*7)+.052*math.cos(a*21)))
        side_hair.append(strip)
    art.rings(side_hair,"Hair",False)
    for side in (-1,1):
        for index in range(12):
            t=index/11
            angle=side*lerp(.97,2.80,t)
            path=[skull(.204+.016*t,angle,.024),skull(.171-.009*t,angle+.24*side,.039),
                  skull(.129-.056*t,angle+.49*side,.035),
                  point(side*(.076-.039*t),.102+.028*t,.065-.017*math.sin(index*2.20))]
            tone=.80+.17*math.sin(index*1.94+side)**2
            lock(art,path,.0084,.0063,"Hair",fixed,tone)
            lock(art,[p+Vector((0,.002,.003)) for p in path[1:]],.0028,.0020,"SilverHair",fixed,tone)
    for index in range(8):
        theta=TAU*index/8
        start=point(.037*math.sin(theta),.103,.056+.030*math.cos(theta))
        loop=[start,point(.038*math.sin(theta)+.008,.145,.062+.041*math.cos(theta)),
              point(.026*math.sin(theta)+.008,.155,.047+.028*math.cos(theta)),point(.011,.123,.027)]
        lock(art,loop,.0106,.0076,"Hair",fixed,.83+.033*(index%4))
    lock(art,[point(-.026,.128,.031),point(-.010,.150,.016),point(.018,.151,.018),
              point(.036,.132,.030)],.0046,.0037,"HairTie",fixed)
    for index in range(3):
        a=-.28+.24*index
        stray=[skull(.223,a,.002),skull(.238,a+.15,.010)+Vector((0,0,.006)),
               point((index-1.5)*.012,.027,.249+.003*index),point((index-1.5)*.014,.048,.245+.006*index)]
        lock(art,stray,.0028,.0018,"SilverHair",fixed,.86+.043*index)


def galen_long_beard(art, skull, point, fixed, hair_pose):
    """Taper the beard in uneven locks and leave the mouth between the curls."""
    def beard(t,a,lift=0.0):
        side=abs(a)/1.79
        angle=a*lerp(.57,1.0,t)
        outer=skull(lerp(.037,.096,side**1.75),a,.009)
        chin=point(.091*math.sin(angle),-.112-.027*math.cos(a),-.236+.276*side**1.85)
        point_on_beard=outer.lerp(chin,t)
        wave=math.sin(a*13+t*10)*.0034
        point_on_beard.y-=.042*math.sin(math.pi*t)*(1-.51*side)+wave+lift
        point_on_beard.x += .009*math.sin(a*4.8+t*9.1)*math.sin(math.pi*t)
        point_on_beard.z+=.010*math.sin(a*13+t*8.3)*t
        return point_on_beard

    form=[]
    for row in range(23):
        t=row/22
        strip=[]
        for index in range(58):
            u=index/57
            a=lerp(-1.79,1.79,u)
            p=beard(t,a)
            shade=.84+.11*math.sin(a*15+t*6)+.084*math.cos(a*24+t*9)
            strip.append((p,hair_pose(p),(u,t),shade))
        form.append(strip)
    art.rings(form,"Hair",False,True)
    for index in range(37):
        angle=lerp(-1.74,1.74,index/36)
        length=.69+.30*math.sin(index*2.71)**2
        lock_line=[]
        for step in range(13):
            t=(step/12)*length
            splay=.14*math.sin(t*TAU*1.21+index*.92)*math.sin(math.pi*t)
            lock_line.append(beard(t,max(-1.79,min(1.79,angle+splay)),.0042+.0044*math.cos(t*TAU-index)**2))
        tone=.85+.16*math.sin(index*2.17)**2
        lock(art,lock_line,.0062-.0015*abs(angle),.0042,"Hair",hair_pose,tone,density=1)
        lock(art,[p+Vector((.001,-.0028,0)) for p in lock_line[2:-1:2]],.0026,.0015,
             "SilverHair",hair_pose,tone+.02,density=1)
    for index in range(19):
        angle=lerp(-1.63,1.63,index/18)+.039*math.sin(index*4.08)
        start=.13+.13*math.sin(index*2.08)**2
        curl=[]
        for step in range(13):
            t=step/12
            progress=start+.32*t
            u=angle+.092*t*math.sin(TAU*t+index*.81)
            curl.append(beard(progress,u,.006+.006*math.sin(math.pi*t)))
        lock(art,curl,.0064,.0041,"SilverHair" if index%5==0 else "Hair",hair_pose,
             .82+.14*math.sin(index*1.76)**2,density=1)
    for side in (-1,1):
        for index in range(7):
            shift=index*.0022
            curl=[point(side*.007,-.100,.074+shift),
                  point(side*.029,-.108,.073+shift),
                  point(side*.056,-.085,.058+shift*.67),
                  point(side*.071,-.061,.045+shift*.45),
                  point(side*.079,-.053,.052+shift*.23)]
            lock(art,curl,.0047,.0033,"SilverHair" if index>2 else "Hair",fixed,.87+index*.025)


def rook_short_beard(art, skull, fixed):
    def beard_point(t, angle, relief=0.0):
        cheek = smooth(.54,1.67,abs(angle))
        roots = .049 + .097*cheek + .0022*math.cos(angle*28)
        bottom = .011 + .037*cheek
        z=lerp(bottom,roots,t)
        texture=.0013*math.sin(angle*38+t*12)
        taper=math.sin(math.pi*t)**.80 * (.008+.0045*(1-cheek))
        p=skull(z,angle,.0025+taper+texture+relief)
        p.z-=.011*(1-t)**1.7*(1-cheek)
        p.y-=.006*(1-t)*(1-cheek)
        return p

    face=[]
    for row in range(21):
        t=row/20
        band=[]
        for index in range(71):
            u=index/70
            angle=lerp(-1.84,1.84,u)
            p=beard_point(t,angle)
            fiber=math.sin(angle*42+t*10)
            tone=.74+.17*math.cos(angle*13-5*t)**2+.12*fiber
            band.append((p,fixed(p),(u,t),tone))
        face.append(band)
    art.rings(face,"SilverHair",False)
    for index in range(36):
        angle=lerp(-1.72,1.72,index/35)
        for start in [.12,.51]:
            sweep=[beard_point(start+.32*t,angle+.035*math.sin(t*3.7+index),.0021)
                   for t in (0,.25,.50,.75,1)]
            shade="Hair" if index%4==2 else "SilverHair"
            lock(art,sweep,.0019,.0012,shade,fixed,.78+.18*math.cos(index*2.70)**2,density=1)
    for side in [-1,1]:
        for strand in range(5):
            z=.0022*strand
            path=[skull(.075+z,side*.06,.0049),
                  skull(.077+z,side*.27,.0065),
                  skull(.067+z,side*.54,.0079),
                  skull(.054+z,side*.79,.0063)]
            lock(art,path,.0025,.0018,"Hair" if strand<2 else "SilverHair",fixed,.85+.025*strand)

def hale_miner_beard(art, skull, fixed):
    """Fit the ash-gray jaw and cropped beard around the portrait mouth."""
    def edge(t, angle, lift=0):
        cheek = smooth(.40, 1.65, abs(angle))
        high = .049+.085*cheek+.0027*math.sin(angle*22)
        low = .006+.031*cheek
        z = lerp(low, high, t)
        fullness = .026*math.sin(math.pi*t)**.64*(1-.65*cheek)
        position = skull(z, angle, .003+fullness+.0015*math.sin(angle*51+t*5)+lift)
        position.z -= .018*(1-t)*(1-cheek)
        position.y -= .012*(1-t)*(1-cheek)
        return position

    jaw=[]
    for row in range(23):
        t=row/22
        layer=[]
        for column in range(67):
            u=column/66
            angle=lerp(-1.90,1.90,u)
            p=edge(t,angle)
            shade=.76+.19*math.sin(angle*25+t*7)**2+.10*math.sin(angle*52+t*6)
            layer.append((p,fixed(p),(u,t),shade))
        jaw.append(layer)
    art.rings(jaw, lambda row,col:"SilverHair" if row<10+3*math.sin(col*1.13) else "Hair", False)

    for index in range(31):
        angle=lerp(-1.79,1.79,index/30)
        for base in [.13,.44,.63]:
            curl=[]
            for step in range(11):
                t=step/10
                sweep=t*TAU+index*.73
                curl.append(edge(base+.22*t+.032*math.cos(sweep),
                                 angle+.062*math.sin(sweep),.0025+.0022*math.sin(t*math.pi)))
            finish="SilverHair" if base<.20 or (abs(angle)>1.1 and index%3!=0) or index%4==0 else "Hair"
            lock(art,curl,.0029,.0025,finish,fixed,.83+.14*math.sin(index*1.67)**2,density=1)
    for side in [-1,1]:
        for strand in range(5):
            z=.0024*strand
            band=[skull(.077+z,side*.067,.005),
                  skull(.080+z,side*.25,.008),
                  skull(.071+z,side*.47,.010),
                  skull(.056+z,side*.68,.009),
                  skull(.045+z,side*.85,.005)]
            lock(art,band,.0031,.0028,"Hair",fixed,.88+.024*strand)


def harbor_beard(art, skull, fixed, chin_length=.021, chin_volume=.023, strand_scale=1.0, material_name="Hair"):
    """Fit a short, square beard and a full moustache to the painted face."""
    def beard_point(progress, angle, lift=0.0):
        cheek = smooth(.45, 1.68, abs(angle))
        high = .048 + .086*cheek + .0026*math.sin(angle*22)
        z = lerp(.008+.031*cheek, high, progress)
        bulk = chin_volume*(math.sin(math.pi*progress)**.62)*(1-.64*cheek)
        tuft = math.sin(angle*43+progress*8)*.0020
        point = skull(z, angle, .0029+bulk+tuft+lift)
        point.z -= chin_length*(1-progress)*(1-cheek)
        point.y -= .015*(1-progress)*(1-cheek)
        return point

    rows = []
    for index in range(21):
        t = index/20
        row = []
        for segment in range(67):
            u = segment/66
            angle=lerp(-1.91, 1.91, u)
            point=beard_point(t,angle)
            tone=.74+.20*math.sin(angle*17-t*4)**2+.05*math.cos(angle*53+t*7)
            row.append((point,fixed(point),(u,t),tone))
        rows.append(row)
    art.rings(rows,material_name,False)
    for index in range(27):
        angle=lerp(-1.79,1.79,index/26)
        for t in [.24,.57]:
            curl=[]
            for step in range(9):
                u=step/8
                arc=angle+.049*math.sin(u*TAU+index*.4)
                curl.append(beard_point(t+.29*u,arc,.0031*strand_scale))
            lock(art,curl,.0032*strand_scale,.0020*strand_scale,material_name,fixed,.80+.15*math.sin(index*2.41)**2,density=1)

    for side in (-1,1):
        for index in range(6):
            offset=.0022*index + .0012*math.sin(index*2.21+side*.73)
            path=[skull(.076+offset,side*.07,.0075),
                  skull(.079+offset,side*.23,.0110),
                  skull(.073+offset,side*.47,.0108),
                  skull(.058+offset,side*.67,.0092),
                  skull(.052+offset,side*.85,.0070)]
            lock(art,path,.0033*strand_scale,.0022*strand_scale,material_name,fixed,.80+.11*math.cos(index*1.31+side)**2)


def plate_dimensions(outline,z):
    for lower,upper in zip(outline,outline[1:]):
        if z<=upper[0]+.0001:
            t=(z-lower[0])/(upper[0]-lower[0])
            return tuple(lerp(a,b,t) for a,b in zip(lower[1:],upper[1:]))
    return outline[-1][1:]

def vey_armor(art, neck, chest, depth, waist, spine):
    """Blackened ridged steel with inlaid lines and a folded cavalry scarf."""
    outline = [
        (waist-.040, .84, 1.03), (waist-.028, .92, 1.06),
        (waist+.014, .83, 1.03), (waist+.029, .81, 1.02),
        (waist+.049, .76, .99), (lerp(waist, neck.z, .42), .81, 1.15),
        (lerp(waist, neck.z, .60), .97, 1.22), (neck.z-.095, .97, 1.15),
        (neck.z-.064, .81, .94), (neck.z-.043, .61, .80),
    ]

    def plate(z, width, radius, a):
        front = max(0, math.cos(a))
        ridge = .017 * front**12 + .004 * front * math.cos(a*7)
        return Vector((math.sin(a)*(chest*width+.010),
                       .025-(depth*radius+.013+ridge)*math.cos(a), z))

    armor = []
    for i, (z, width, radius) in enumerate(outline):
        row = []
        for j in range(64):
            a = TAU*j/64
            p = plate(z, width, radius, a)
            highlights = .87 + .12*math.cos(a*4) + .06*math.cos(a*13+i*.7)
            row.append((p, spine(p), (j/64, i/9), highlights))
        armor.append(row)
    art.rings(armor, lambda i, j: "Thread" if i in (0, 8) else "Steel")

    # Thin, curved inlays trace the ribs of the breastplate.
    for direction in (-1, 1):
        for line in range(3):
            inlay = []
            bottom, top = outline[3][0], outline[7][0]
            for i in range(25):
                t = i/24
                z = lerp(bottom, top, t)
                width, radius = plate_dimensions(outline,z)
                a = direction*(.12+line*.20+.20*t+.11*math.sin(math.pi*t)**2)
                row = []
                for offset in (-.012, .012):
                    p = plate(z, width, radius+.030, a+offset)
                    row.append((p, spine(p), ((offset+.012)/.024, t), .73+t*.19))
                inlay.append(row)
            art.rings(inlay, "Thread", wrapped=False)
    folds = []
    for i in range(19):
        t = i/18
        row = []
        for j in range(64):
            a = TAU*j/64
            drape = max(0, math.cos(a+.32))**1.5
            radius = lerp(.073, .102+.070*drape, t)
            ripple = .003 * math.sin(a*7+t*11) * math.sin(t*math.pi)
            p = Vector(((radius+ripple)*1.07*math.sin(a),
                        neck.y+.003-(radius+ripple)*math.cos(a)-.017*drape*t,
                        neck.z+.050-t*(.086+.104*drape)+.008*math.sin(a*2)*math.sin(math.pi*t)))
            over_plate = p.z<outline[-1][0] and math.cos(a)>0
            if over_plate:
                width, armor_depth = plate_dimensions(outline,p.z)
                x = p.x/(chest*width+.010)
                if abs(x)<.98:
                    p.y = min(p.y,plate(p.z,width,armor_depth,math.asin(x)).y-.012)
            influence = smooth(.09, .60, t)
            pose = spine(p) if influence>=1 else weights("neck_01", "spine_03", influence)
            dye = .95+.13*math.sin(a*3+t*9)+.13*math.cos(t*19+a*.57)
            row.append((p, pose, (j/64, t), dye))
        folds.append(row)
    art.rings(folds, lambda i, j: "ScarfStripe" if i in (10, 14) else "Linen", reverse=True)

def petra_aqueduct_armor(art, neck, chest, depth, waist, spine):
    """Fit the engraved plate and the engineer's carrying harness."""
    outline=[
        (waist-.034,.83,.95),(waist-.015,.89,1.03),(waist+.039,.86,1.04),
        (lerp(waist,neck.z,.36),.90,1.14),(lerp(waist,neck.z,.56),1.0,1.22),(neck.z-.144,1.04,1.22),
        (neck.z-.094,1.04,1.14),(neck.z-.067,.88,.97),(neck.z-.052,.64,.88),
    ]

    def plate(z,angle,lift=0.0):
        width,reach=plate_dimensions(outline,z)
        front=max(0,math.cos(angle))
        center_curve=.012*front**5
        return Vector(((chest*width+.008+lift)*math.sin(angle),
                       .023-(depth*reach+center_curve+lift)*math.cos(angle),z))

    steel=[]
    for row,(z,_,_) in enumerate(outline):
        ring=[]
        for column in range(64):
            u=column/64
            angle=TAU*u
            point=plate(z,angle)
            hammered=.76+.16*math.cos(3*angle)+.075*math.sin(17*angle+row*2.2)
            hammered+=.070*math.cos(29*angle)*math.sin(row*3.7)
            ring.append((point,spine(point),(u,row/8),hammered))
        steel.append(ring)
    art.rings(steel,lambda i,j:"Steel" if i not in (0,6,7) else "Faceplate" if i==7 else "PewterThread")

    for i in range(3):
        beading=[]
        for column in range(39):
            u=column/38
            angle=lerp(-1.31,1.31,u)
            z=neck.z-.118+.024*i+.030*math.sin(angle)**2
            beading.append(plate(z,angle,.0054))
        lock(art,beading,.0023,.0019,"Thread" if i==1 else "PewterThread",spine)

    bottom=waist+.067
    top=neck.z-.149
    for side in (-1,1):
        vine=[plate(lerp(bottom,top,t),side*(.037+.29*t+.055*math.sin(t*5.0)),.008)
              for t in (index/21 for index in range(22))]
        lock(art,vine,.0032,.0024,"Thread",spine,.93,density=1)
        for index in range(6):
            t=.14+.117*index
            height=lerp(bottom,top,t)
            root=side*(.037+.29*t+.055*math.sin(t*5.0))
            direction=side if index%2==0 else -side
            sprig=[plate(height,root,.010),
                   plate(height+.012,root+.107*direction,.011),
                   plate(height+.025,root+.182*direction,.009),
                   plate(height+.033,root+.187*direction,.009)]
            lock(art,sprig,.0026,.0017,"Thread",spine,.97)
            leaf=[sprig[1],plate(height+.002,root+.166*direction,.010),sprig[2]]
            lock(art,leaf,.0016,.0015,"PewterThread",spine)
        helix=[]
        for index in range(17):
            t=index/16
            theta=TAU*(t+.19)
            z=top+.017+lerp(.014,.0035,t)*math.sin(theta)
            a=side*(.14+lerp(.105,.022,t)*math.cos(theta))
            helix.append(plate(z,a,.008))
        lock(art,helix,.0026,.0018,"Thread",spine,density=1)

    collar=[]
    for row in range(17):
        t=row/16
        ring=[]
        for column in range(47):
            u=column/46
            angle=lerp(.63,TAU-.59,u)
            side=abs(math.sin(angle))
            front=max(0,math.cos(angle))
            p=Vector((lerp(.123,.082+.017*side,t)*math.sin(angle),
                      lerp(.025,neck.y,t)-lerp(.114,.074+.012*side,t)*math.cos(angle),
                      neck.z+lerp(-.077,.060-.034*front,t)+.009*math.cos(3*angle+t*6)*t))
            ring.append((p,weights("spine_03","neck_01",smooth(.41,1,t)*.30),(u,t),
                         .88+.12*math.sin(u*47+t*6)))
        collar.append(ring)
    art.rings(collar,lambda i,j:"LinenSeam" if i in (0,14) or j in (0,45) else "Linen",False,True)

    scarf=[]
    for row in range(19):
        t=row/18
        ring=[]
        for column in range(48):
            u=column/48
            a=TAU*u
            front=max(0,math.cos(a-.29))
            fold=.006*math.sin(TAU*2.27*t-1.75*a)
            width=lerp(.059,.101,t)+fold
            reach=lerp(.054,.094+.052*front,t)+fold
            z=neck.z+.035-t*(.058+.083*front**3)+.012*math.sin(a+.88*t)*t
            point=Vector((width*math.sin(a)+.019*t*front,lerp(neck.y,.014,t)-reach*math.cos(a),z))
            if front>.32 and z<outline[-1][0]+.010:
                span,_=plate_dimensions(outline,z)
                if abs(point.x)<chest*span+.008:
                    front_angle=math.asin(point.x/(chest*span+.008))
                    point.y=min(point.y,plate(z,front_angle,.018).y)
            ring.append((point,weights("neck_01","spine_03",smooth(.0,.46,t)),(u,t),
                         .94+.11*math.cos(TAU*2.27*t-1.75*a)+.052*math.cos(a*13)))
        scarf.append(ring)
    art.rings(scarf,lambda i,j:"ScarfStripe" if i in (6,14) else "Mantle",reverse=True)

    for side in (-1,1):
        shoulder_harness=[]
        for row in range(25):
            t=row/24
            z=lerp(neck.z-.100,waist-.030,t)
            a=side*lerp(.88,.53,t)
            strip=[]
            for column in range(10):
                u=column/9
                point=plate(z,a+(u-.5)*.30,.017+.008*math.sin(math.pi*u))
                strip.append((point,spine(point),(u,t),.91+.10*math.cos((u-.5)*5)))
            shoulder_harness.append(strip)
        art.rings(shoulder_harness,lambda i,j:"LinenSeam" if j in (0,8) else "Leather",False)
        for row in (6,17):
            buckle=[shoulder_harness[row+a][b][0]+Vector((0,-.007,0))
                    for a,b in [(-2,0),(-2,-1),(2,-1),(2,0)]]
            lock(art,buckle+[buckle[0]],.0036,.0028,"KestBrass",spine)
            mid=buckle[0].lerp(buckle[1],.52)
            lock(art,[mid,mid+Vector((0,-.002,-.023))],.0026,.0020,"Thread",spine)

    pouch=plate(waist-.015,-1.01,.044)
    tube(art,[(pouch+Vector((0,0,z)),width,thick) for z,width,thick in
              [(-.047,.031,.016),(-.042,.041,.022),(.020,.042,.026),(.028,.037,.019)]],
         lambda i,j:"LinenSeam" if i==2 else "Leather",spine,sides=20,fold=.0024)
    jaw=pouch+Vector((-.010,-.008,.074))
    lock(art,[jaw+Vector((.004,0,-.071)),jaw+Vector((0,0,-.011)),jaw],.0055,.0048,"Steel",spine)
    for side in (-1,1):
        tine=[jaw,jaw+Vector((side*.011,-.001,.009)),jaw+Vector((side*.012,-.001,.025))]
        lock(art,tine,.0050,.0041,"Steel",spine)
    pin=pouch+Vector((.020,-.008,0))
    tube(art,[(pin+Vector((0,0,z)),r,r) for z,r in
              [(.006,.004),(.040,.006),(.052,.006),(.056,.004)]],"KestBrass",spine,sides=12)


def rook_abbey_armor(art, neck, chest, depth, waist, spine, collar_weight):
    """Work a rounded old breastplate under the Abbey scarf and its reliquary clasp."""
    outline=[
        (waist-.033,.84,.98),(waist-.020,.92,1.06),(waist+.024,.90,1.11),
        (waist+.079,.94,1.18),(lerp(waist,neck.z,.52),1.02,1.23),
        (lerp(waist,neck.z,.72),1.06,1.25),(neck.z-.090,.99,1.13),(neck.z-.066,.76,.94),
    ]

    def plate(z, angle, extra=0.0):
        width, length=plate_dimensions(outline,z)
        front=max(0,math.cos(angle))
        crease=.015*front**5 + .008*math.cos(3*angle)*(z-waist)
        dent=.0035*math.sin(12*angle+z*79)+.002*math.cos(29*angle-z*83)
        return Vector(((chest*width+extra)*math.sin(angle),
                       .022-(length*depth+crease+extra+dent)*math.cos(angle),z))

    armor=[]
    for row,(z,_,_) in enumerate(outline):
        ring=[]
        for index in range(72):
            u=index/72
            angle=u*TAU
            p=plate(z,angle)
            scratches=(.5+.5*math.sin(53*angle-z*43))**8
            color=.84+.16*math.sin(4.7*angle+z*18)**2+.042*math.cos(29*angle+z*85)
            ring.append((p,spine(p),(u,row/7),color-.064*scratches))
        armor.append(ring)
    art.rings(armor,lambda i,j:"Thread" if i in (0,6) else "Steel")

    for seam in [waist+.055,waist+.102]:
        rib=[plate(seam+.036*(1-math.cos(angle)),angle,.0044)
             for angle in (lerp(-1.49,1.49,i/38) for i in range(39))]
        lock(art,rib,.0038,.0030,"Faceplate",spine,.91,density=1)
    for z,angle,rate in [(waist+.141,.22,-.26),(waist+.174,-.41,.24),(waist+.201,.68,.14),(waist+.088,-.66,-.12)]:
        scratch=[plate(z+.021*t,angle+rate*t,.0037) for t in (0,.21,.46,.74,1)]
        lock(art,scratch,.0017,.0012,"Faceplate",spine,.83)

    collar=[]
    for row in range(16):
        t=row/15
        ring=[]
        for index in range(62):
            angle=TAU*index/62
            width=lerp(.062,.090,t)+.0032*math.cos(angle*6+t*11)
            length=lerp(.058,.086,t)+.0026*math.cos(angle*8+t*7)
            front=max(0,math.cos(angle))
            p=Vector((width*math.sin(angle),neck.y-length*math.cos(angle),
                      neck.z+.044-t*(.071+.024*front)+.005*math.sin(3*angle+t*15)))
            ring.append((p,collar_weight(p),(index/62,t),.82+.17*math.sin(angle*4+t*12)**2))
        collar.append(ring)
    art.rings(collar,"Trim",reverse=True)

    scarf=[]
    for row in range(27):
        t=row/26
        band=[]
        for index in range(78):
            u=index/78
            angle = u*TAU
            front = max(0,math.cos(angle))
            end=1+.33*math.sin(angle-.47)
            ripple=.0063*math.sin(t*17.8+angle*3.2)+.0023*math.cos(angle*17-t*5)
            width=lerp(.093,.143+.051*abs(math.sin(angle)),t)+ripple
            length=lerp(.089,depth*(1.36+.18*front),t)+ripple
            z=neck.z-.012-t*(.102+.116*front)*end+.018*math.cos(angle*2)
            p=Vector((width*math.sin(angle),neck.y-length*math.cos(angle),z))
            if z>=outline[0][0]:
                plate_z=min(z,outline[-1][0])
                overlap=1-smooth(outline[-1][0]+.004,outline[-1][0]+.064,z)
                radius=chest*plate_dimensions(outline,plate_z)[0]
                if abs(p.x)<radius:
                    where=math.asin(p.x/radius)
                    if math.cos(angle)>=0:
                        p.y=lerp(p.y,min(p.y,plate(plate_z,where,.023).y),overlap)
                    else:
                        p.y=lerp(p.y,max(p.y,plate(plate_z,math.pi-where,.023).y),overlap)
            shading=.84+.15*math.cos(t*16+angle*3)+.06*math.cos(angle*27-t*13)
            band.append((p,spine(p),(u,t),shading))
        scarf.append(band)
    art.rings(scarf,lambda i,j:"ScarfStripe" if i in (1,23,25) else "Mantle",reverse=True)

    tail=[]
    for i in range(21):
        t=i/20
        row=[]
        for j in range(13):
            u=j/12
            angle=lerp(.79,1.30,u)-.24*t
            seam=scarf[24][round(lerp(.79,1.30,u)*78/TAU)][0]+Vector((0,-.005,0))
            z=lerp(seam.z,neck.z-.369+.040*u,t)
            tucked=plate(z,angle,.025+.005*math.sin(u*8+t*7))
            p=seam.lerp(tucked,smooth(0,.34,t))
            row.append((p,spine(p),(u,t),.85+.14*math.cos(u*7+t*6)))
        tail.append(row)
    art.rings(tail,lambda i,j:"ScarfStripe" if i==19 or j in (0,11) else "Mantle",False,reverse=True)

    strap=[]
    for i in range(20):
        t=i/19
        row=[]
        for j in range(9):
            u=j/8
            angle=lerp(-.58,-.92,t)+(u-.5)*.255
            p=plate(lerp(neck.z-.144,waist-.017,t),angle,.023+.007*math.sin(math.pi*u))
            row.append((p,spine(p),(u,t),.82+.19*math.cos(u*3)**2))
        strap.append(row)
    art.rings(strap,lambda i,j:"SurveySeam" if j in (0,7) else "Leather",False)
    for row in (8,15):
        corners=[strap[row-1][0][0],strap[row-1][-1][0],strap[row+1][-1][0],strap[row+1][0][0]]
        raised=[p+Vector((0,-.008,0)) for p in corners]
        lock(art,raised+[raised[0]],.0038,.0030,"Thread",spine)

    for angle,disk_radius,lobes in [(-.55,.035,6),(.91,.022,4)]:
        index=round((angle%TAU)*78/TAU)
        center=scarf[21][index][0]+Vector((0,-.012,-.009))
        disc=[]
        for offset,radius in [(0,.015),(.004,disk_radius),(.010,disk_radius*.98),(.014,disk_radius*.79),(.017,.003)]:
            row=[]
            for i in range(24):
                a=i*TAU/24
                scallop=1+.082*math.cos(a*lobes)
                p=center+Vector((radius*math.cos(a)*scallop,-offset,radius*math.sin(a)*scallop))
                row.append((p,spine(p),(i/24,offset/.017),.87+.12*math.cos(a)))
            disc.append(row)
        art.rings(disc,lambda i,j:"PewterThread" if i in (1,3) else "Thread",reverse=True)
        stamp=center+Vector((0,-.019,0))
        for j in range(lobes):
            a=j*TAU/lobes
            end=stamp+Vector((disk_radius*.71*math.sin(a),.004,disk_radius*.71*math.cos(a)))
            lock(art,[stamp, stamp.lerp(end,.62)+Vector((.001,-.003,0)),end],.0028,.0018,"PewterThread",spine)

def oren_bridge_armor(art, neck, chest, depth, waist, spine):
    """Worked steel and a deep blue collar shaped from Oren's portrait."""
    outline = [
        (waist-.038, .82, .96), (waist-.023, .87, 1.03),
        (waist+.024, .81, 1.02), (waist+.081, .85, 1.08),
        (lerp(waist, neck.z, .48), .95, 1.15), (lerp(waist, neck.z, .66), .99, 1.23),
        (neck.z-.105, 1.04, 1.18), (neck.z-.077, .99, 1.02),
        (neck.z-.063, .79, .86),
    ]

    def steel(z, angle, relief=0):
        width, reach = plate_dimensions(outline, z)
        face = max(0, math.cos(angle))
        keel = .012 * face**7
        return Vector(((chest * width + .009 + relief) * math.sin(angle),
                       .022 - (depth * reach + keel + relief) * math.cos(angle), z))

    breastplate = []
    for index, (z, _, _) in enumerate(outline):
        ring = []
        for column in range(56):
            angle = TAU * column / 56
            point = steel(z, angle)
            dye = .91 + .12 * math.cos(angle * 4) + .055 * math.cos(angle * 19 + index * 2.1)
            ring.append((point, spine(point), (column / 56, index / 8), dye))
        breastplate.append(ring)
    art.rings(breastplate, lambda i, j: "Thread" if i in (0, 7) else "Steel")

    # Rolled ribs on the lower front catch light separately from the steel.
    for row in range(2):
        line = []
        for index in range(37):
            angle = lerp(-1.37, 1.37, index / 36)
            z = waist + .027 + row * .064 + .057 * abs(math.sin(angle))
            line.append(steel(z, angle, .007))
        lock(art, line, .0030, .0025, "Thread", spine, .95, density=1)

    collar = []
    for row in range(16):
        t = row / 15
        ring = []
        for column in range(42):
            u = column / 41
            a = lerp(.67, TAU - .67, u)
            height = lerp(-.074, .062 - .052 * max(0, math.cos(a)), t)
            point = Vector((lerp(.113, .090, t) * math.sin(a),
                            lerp(.028, neck.y, t) - lerp(.114, .081, t) * math.cos(a),
                            neck.z + height + .026 * t * max(0, -math.cos(a))))
            ring.append((point, spine(point), (u, t), .88 + .12 * t + .07 * math.sin(a * 5)))
        collar.append(ring)
    art.rings(collar, lambda i, j: "Thread" if i in (0, 14) or j in (0, 40) else "Steel", False, True)

    scarf = []
    for row in range(23):
        t = row / 22
        ring = []
        for column in range(48):
            angle = TAU * column / 48
            front = max(0, math.cos(angle - .12))
            ripple = .009 * math.sin(TAU * (2.1 * t + .11 * math.cos(2 * angle)))
            point = Vector(((lerp(.068, .123, t) + ripple) * math.sin(angle),
                            lerp(neck.y, .018, t) - (lerp(.065, .113 + .059 * front, t) + ripple) * math.cos(angle),
                            neck.z + .019 - t * (.042 + .168 * front ** 2)))
            if front > .55 and point.z < outline[-1][0]:
                width, _ = plate_dimensions(outline, point.z)
                location = point.x / (chest * width + .009)
                if abs(location) < .98:
                    point.y = min(point.y, steel(point.z, math.asin(location), .011).y)
            pose = weights("neck_01", "spine_03", smooth(.03, .55, t))
            dye = .87 + .15 * math.sin(t * 18 + 2 * angle) + .06 * math.cos(angle * 17)
            ring.append((point, pose, (column / 48, t), dye))
        scarf.append(ring)
    art.rings(scarf, lambda i, j: "ScarfStripe" if i in (8, 17) else "Linen", reverse=True)

    harness = []
    for row in range(22):
        t = row / 21
        z = lerp(neck.z-.127, waist-.025, t)
        ring = []
        for column in range(9):
            u = column / 8
            angle = lerp(-.76, -.37, t) + (u-.5) * .29
            point = steel(z, angle, .016 + .006 * math.sin(math.pi * u))
            ring.append((point, spine(point), (u, t), .89 + .11 * math.sin(math.pi * u)))
        harness.append(ring)
    art.rings(harness, lambda i, j: "SurveySeam" if j in (0, 7) else "Leather", False)
    for row in (6, 16):
        corners = [harness[row - 1][0][0], harness[row - 1][-1][0], harness[row + 1][-1][0], harness[row + 1][0][0]]
        buckle = [point + Vector((0, -.007, 0)) for point in corners]
        lock(art, buckle + [buckle[0]], .0035, .0028, "Thread", spine)

    crest_z = lerp(waist, neck.z, .52)
    stem = [steel(crest_z+z,.51+angle,.012) for z,angle in [(-.050,-.08),(-.019,-.04),(.018,.02),(.035,.09)]]
    lock(art, stem, .0038, .0027, "Thread", spine)
    for index in range(4):
        start = stem[min(index, 2)]
        side = -1 if index % 2 == 0 else 1
        curl = [start, start + Vector((side*.017,-.007,.016)), start + Vector((side*.024,-.004,.031))]
        lock(art, curl, .0050, .0022, "Thread", spine)


def armored_mantle(art, neck, chest, depth, waist, spine, identity):
    levels = [(waist-.035,.87,1.03),(waist-.021,.90,1.08),
              (waist+.038,.84,1.08),(neck.z-.188,.92,1.15),
              (neck.z-.119,1.02,1.20),(neck.z-.077,.90,1.02),
              (neck.z-.041,.66,.79)]
    tube(art,[((0,.026,z),chest*width+.009,depth*radius+.008) for z,width,radius in levels],
         lambda i,j:"Thread" if i in (0,5) else "Faceplate",spine,sides=52,fold=.0016)
    if identity=="flint":
        for band in range(3):
            rows=[]
            for row_index,height in enumerate((0,.004,.025,.032)):
                z=waist+.031+band*.039+height
                width,radius=plate_dimensions(levels,z)
                row=[]
                for j in range(33):
                    a=lerp(-1.02,1.02,j/32)
                    p=Vector((math.sin(a)*(chest*width+.013),
                              .026-math.cos(a)*(depth*radius+.018),z-.013*math.cos(a)))
                    row.append((p,spine(p),(j/32,row_index/3),.86+.120*math.cos(a*8+band)))
                rows.append(row)
            art.rings(rows,lambda i,j:"Thread" if i==0 else "Steel",wrapped=False)
    def cross_belt(t,u):
        x=chest*lerp(-.69,.54,t)+.023*u
        z=lerp(neck.z-.159,waist-.021,t)+.007*u
        width,radius=plate_dimensions(levels,z)
        across=min(.97,abs(x)/(chest*width+.009))
        front=(depth*radius+.008)*math.sqrt(1-across*across)
        return Vector((x,.026-front-.009-.003*(1-u*u),z))
    belt=[]
    for i in range(25):
        t=i/24
        row=[]
        for j in range(13):
            u=2*j/12-1
            p=cross_belt(t,u)
            row.append((p,spine(p),(j/12,t),.94+.08*math.cos(t*14+u*4)))
        belt.append(row)
    art.rings(belt,lambda i,j:"Thread" if j in (0,11) else "Leather",wrapped=False,reverse=True)

    # A high red collar folds into the mantle and fastens beside the left shoulder.
    def mantle(t,a,relief=0):
        front=max(0,math.cos(a))
        fold=.007*math.cos(a*6+t*12)*math.sin(t*math.pi)
        part=.018*math.sin(a)*front*t
        p=Vector(((lerp(.092,chest*1.21,t)+fold)*math.sin(a),
                  neck.y-(lerp(.086,depth*1.40,t)+fold+relief)*math.cos(a),
                  neck.z+.052-t*(.081+.131*front)+part))
        if front>0 and levels[0][0]<=p.z<=levels[-1][0]:
            width,radius=plate_dimensions(levels,p.z)
            across=abs(p.x)/(chest*width+.009)
            if across<1:
                plate=.026-(depth*radius+.008)*math.sqrt(1-across*across)
                p.y=min(p.y,plate-.014-relief)
        return p
    rows=[]
    for i in range(21):
        t=i/20
        row=[]
        for j in range(64):
            a=TAU*j/64
            p=mantle(t,a)
            dye=.92+.12*math.sin(t*19+a*4)+.055*math.cos(a*15-t*6)
            row.append((p,spine(p),(j/64,t),dye))
        rows.append(row)
    art.rings(rows,lambda i,j:"Thread" if i in (0,18) else "Trim",reverse=True)
    pin=mantle(.86,.78 if identity=="orr" else -.81)+Vector((0,-.013,.003))
    disc=[]
    for radius,relief in [(.001,.010),(.020,.010),(.024,.007),(.026,.003)]:
        row=[]
        for j in range(28):
            a=TAU*j/28
            p=pin+Vector((radius*math.sin(a),-relief,radius*math.cos(a)))
            row.append((p,spine(p),(j/28,radius/.026),.91+.10*math.cos(a*3)))
        disc.append(row)
    art.rings(disc,lambda i,j:"Leather" if i==0 else "Thread")
    for a in (0,math.pi/3,2*math.pi/3):
        ray=Vector((.019*math.sin(a),0,.019*math.cos(a)))
        center=pin+Vector((0,-.012,0))
        lock(art,[center-ray,center,center+ray],.0017,.0015,"Thread",spine)
    if identity=="vale":
        for chain in range(2):
            cord=[]
            for i in range(29):
                t=i/28
                a=lerp(-.81,.78,t)
                depth_step=.005*math.sin(t*math.pi)
                p=mantle(.79+chain*.094+.080*math.sin(math.pi*t),a,.015+depth_step)
                p.z-=.008*chain+.0017*math.cos(t*58)
                cord.append(p)
            lock(art,cord,.0035,.0027,"Thread",spine,.94)

def edrin_uniform(art, neck, chest, depth, waist, spine):
    levels=[
        (waist-.036,.90,1.02),(waist-.027,.97,1.07),
        (waist+.012,.88,1.07),(waist+.035,.87,1.06),
        (waist+.073,.91,1.13),(neck.z-.162,1.03,1.18),
        (neck.z-.126,1.06,1.15),(neck.z-.094,.99,1.06),
        (neck.z-.064,.82,.89),(neck.z-.035,.67,.70),
    ]
    tube(art,[((0,.024,z),chest*width+.01,depth*radius+.011) for z,width,radius in levels],
         lambda i,j:"Thread" if i in (0,2,8) else "Steel",spine,sides=56,fold=.0013)

    # The red Ward sash drapes across the chest armor. Its stitched laurel
    # follows the same surface and skeleton weights as the fabric.
    def sash(t,u,offset=0):
        z=lerp(neck.z-.068,waist+.023,t)+u*.049
        x=lerp(-chest*.88,chest*.87,t)+u*.035
        width,radius=plate_dimensions(levels,z)
        across=min(.97,abs(x)/(chest*width+.010))
        front=(depth*radius+.011)*math.sqrt(1-across*across)
        fold=.0045*math.cos(u*6+t*4)*math.sin(math.pi*t)
        return Vector((x,.024-front-.016-fold-offset,z))

    rows=[]
    for i in range(37):
        t=i/36;row=[]
        for j in range(17):
            u=2*j/16-1
            p=sash(t,u)
            row.append((p,spine(p),(t,j/16),.88+.13*math.cos(t*8+u*6)+.06*math.cos(u*21)))
        rows.append(row)
    art.rings(rows,lambda i,j:"SashSeam" if j in (0,15) else "Trim",wrapped=False,reverse=True)
    for side in (-1,1):
        branch=[sash(.61+side*(.012+.061*k/7),-.47+k*.128,.004) for k in range(8)]
        lock(art,branch,.00175,.0015,"Thread",spine)
        for i in range(5):
            t=.61+side*(.021+i*.011)
            u=-.32+i*.15
            stem=sash(t,u,.004)
            belly=sash(t+side*.018,u+.08,.0045)
            tip=sash(t+side*.029,u+.17,.004)
            lock(art,[stem,belly,tip],.0038,.0017,"Thread",spine,1.06)

def surveyor_mantle(art,neck,chest,depth,spine,cloth="Hood",pin=True,room=0.0,braid=False):
    def fabric(t,a):
        drape=max(0,math.cos(a-.27))
        fold=(.014 if braid else .006)*math.cos(10*a+8*t)*math.sin(t*math.pi)
        shoulder=chest*(1.31 if braid else 1.24)
        drop=.157 if braid else .102
        return Vector((lerp(.068,shoulder,t)*math.sin(a),
                       neck.y-(lerp(.066,depth*1.20,t)+fold+room*t*drape)*math.cos(a),
                       neck.z+.032-t*(drop+.10*drape)+.013*math.sin(a*3)*t))
    wrap=[]
    for i in range(19):
        t=i/18
        row=[]
        for j in range(60):
            a=TAU*j/60
            p=fabric(t,a)
            pigment=.88+.14*math.cos(a*7+t*14)+.075*math.cos(a*17-t*9)
            row.append((p,spine(p),(j/60,t),pigment))
        wrap.append(row)
    art.rings(wrap,lambda i,j:"SurveySeam" if i in (15,17) else cloth,reverse=True)
    if braid:
        def raised(t,a):
            lift=Vector((.004*math.sin(a),-.004*math.cos(a),.002))
            return fabric(t,a)+lift
        for t in (.78,.945):
            trim=[]
            for i in range(73):
                a=TAU*i/72
                trim.append(raised(t+.016*math.cos(a*4),a))
            lock(art,trim,.0026,.0022,"Thread",spine)
        for side in (-1,1):
            center=side*1.45
            for reach,spread in [(.13,.12),(.10,.19)]:
                points=[raised(.54+rise*reach,center+offset*spread)
                        for rise,offset in [(-1,0),(0,-1),(1,0),(0,1),(-1,0)]]
                lock(art,points,.0024,.0019,"Thread",spine)
    if not pin:return

    center=fabric(.82,.26)+Vector((0,-.020,0))
    disc=[]
    for index,(radius,relief) in enumerate([(.002,.003),(.031,.003),(.036,.004),(.041,0)]):
        row=[]
        for j in range(40):
            a=TAU*j/40
            p=center+Vector((radius*math.sin(a),-relief,radius*math.cos(a)))
            row.append((p,spine(p),(j/40,index/3),.94+.08*math.cos(a*3)))
        disc.append(row)
    art.rings(disc,lambda i,j:"SurveySeam" if i==0 else "Thread")
    for i in range(8):
        a=TAU*i/8
        ray=Vector((math.sin(a),-.025,math.cos(a)))
        lock(art,[center+Vector((0,-.007,0)),center+ray*(.027 if i%2==0 else .018)+Vector((0,-.006,0))],
             .0025,.0011,"Thread",spine)

def ceremonial_robes(art,neck,chest,depth,waist,spine,identity):
    surveyor_mantle(art,neck,chest,depth,spine,"Hood",identity=="vael",.024)
    for side in (-1,1):
        stole=[]
        for i in range(32):
            t=i/31
            row=[]
            for j in range(11):
                u=j/10
                x=side*(chest*lerp(.72,.25,t)+.044*u)
                z=lerp(neck.z-.108,waist-.154,t)
                y=-depth*(.97+.39*math.sin(t*math.pi*.82))-.021-.008*math.sin(u*math.pi)
                p=Vector((x,y,z))
                row.append((p,spine(p),(u,t),.89+.09*math.cos(u*9+t*6)))
            stole.append(row)
        art.rings(stole,lambda i,j:"Thread" if j in (0,9) or i==30 else "Trim",wrapped=False,reverse=side>0)
        if identity=="sen":
            for row in stole[4:-3:7]:
                center=row[5][0]+Vector((0,-.006,.003))
                for angle in (0,math.pi*.25,math.pi*.50,math.pi*.75):
                    ray=Vector((.015*math.sin(angle),0,.021*math.cos(angle)))
                    lock(art,[center-ray,center,center+ray],.0019,.0016,"Thread",spine)
        elif identity=="vael":
            for row in stole[5:-3:8]:
                center=row[5][0]+Vector((0,-.007,0))
                for index in range(4):
                    spread=(index-1.5)*.009
                    lock(art,[center-Vector((0,0,.019)),center+Vector((spread,-.002,0)),
                              center+Vector((1.4*spread,0,.022))],.0021,.0015,"Thread",spine)
        else:
            for index,row in enumerate(stole[3:-4:3]):
                a=row[3 if index%2==0 else 7][0]+Vector((0,-.005,0))
                b=row[5][0]+Vector((0,-.007,.010))
                c=row[7 if index%2==0 else 3][0]+Vector((0,-.005,.016))
                lock(art,[a,b,c],.0021,.0014,"Thread",spine)
    for level in range(2):
        chain=[]
        for i in range(23):
            t=i/22
            x=chest*.73*(2*t-1)
            fall=math.sin(t*math.pi)
            p=Vector((x,-depth*(1.05+.50*fall)-.017,neck.z-.118-(.044+.048*level)*fall))
            chain.append(p)
        lock(art,chain,.0038,.0032,"Thread",spine)
        for p in chain[3:-1:4]:
            lock(art,[p+Vector((-.004,-.002,.003)),p+Vector((0,-.004,-.005)),p+Vector((.004,-.002,.003))],
                 .0020,.0016,"Thread",spine,.95)

def ward_clerk_layers(art,neck,chest,depth,spine,herald):
    surveyor_mantle(art,neck,chest,depth,spine,"Mantle",herald,.018 if not herald else 0.0,braid=not herald)
    collar=[((0,neck.y-.006,neck.z+z),w,d) for z,w,d in
            [(-.043,.080,.075),(-.031,.082,.075),(.008,.074,.066),
             (.043,.073,.065),(.057,.078,.069)]]
    tube(art,collar,lambda i,j:"Thread" if i==3 else "Linen" if herald else "Trim",spine,sides=32)
    if herald:
        for ribbon in range(3):
            x=(-.72+ribbon*.35)*chest
            lock(art,[(x,-depth*.97,neck.z-.145),(x*.91,-depth*1.21,neck.z-.239),
                      (x*.82,-depth*1.18,neck.z-.38),(x*.76,-depth,neck.z-.455)],
                 .012,.003,"Thread",spine,.93)
        return
    for side in (-1,1):
        x=chest*.49*side
        z=neck.z-.340+.027*side
        y=-depth*1.32
        tube(art,[((x,y,z+offset),w,d) for offset,w,d in
                  [(-.092,.052,.026),(-.071,.061,.034),(.032,.058,.036),(.044,.052,.031)]],
             lambda i,j:"Thread" if i==2 else "Leather",spine,sides=18)
        for j in range(3):
            letter=x+(.022*j-.022)
            tube(art,[((letter,y-.014,z+h),.013,.004) for h in (.030,.072+j*.009)],
                 "Linen",spine,sides=10)
        lock(art,[(x-.052,y-.033,z+.020),(x,y-.041,z+.002),(x+.052,y-.033,z+.020)],
             .012,.003,"Trim",spine)
        lock(art,[(x-.044,y-.035,z-.053),(x,y-.040,z-.068),(x+.044,y-.035,z-.053)],
             .0027,.0024,"Thread",spine)
        clasp=Vector((x,y-.043,z+.009))
        lock(art,[clasp,clasp+Vector((-.001,0,-.042))],.0048,.0031,"Thread",spine)
        tube(art,[(clasp+Vector((0,.006,zoff)),width,depth) for zoff,width,depth in
                  [(-.010,.006,.006),(0,.014,.009),(.010,.006,.006)]],
             "ScarfStripe",spine,sides=16)

def picket_fur(art,neck,chest,depth,spine):
    surveyor_mantle(art,neck,chest,depth,spine,"Trim",False)
    for side in (-1,1):
        for row in range(4):
            level=row/3
            for j in range(15):
                u=j/14
                theta=lerp(.56,2.66,u)
                x=side*(chest*lerp(.63,1.12,level)+.016*math.sin(theta*5))
                y=-depth*1.21*math.cos(theta)
                z=neck.z-.112-.09*level
                lock(art,[(x*.93,y,z),(x,y-.007,z-.016),(x+side*.028,y+.009,z-.045),
                          (x+side*.041,y+.016,z-.061+.012*math.cos(j*2.4))],
                     .0125,.0068,"Fur",spine,.82+.052*((j+row)%6))

def river_uniform(art,neck,chest,depth,waist,spine,keeper):
    # Hedd wears a canvas apron over plate. Strake’s red sash sits below
    # the breastplate collar and crosses his armor on a diagonal.
    rows=[]
    for i in range(29):
        t=i/28
        row=[]
        for j in range(25):
            u=2*j/24-1
            if keeper:
                width=chest*lerp(.39,.72,t)
                x=u*width
                z=lerp(neck.z-.151,waist-.145,t)+.012*u*u
            else:
                x=lerp(-chest*.86,chest*.83,t)+u*.048
                z=lerp(neck.z-.071,waist+.025,t)+u*.045
            fullness=.007*math.cos(u*11+t*6)*math.sin(math.pi*t)
            y=.005-depth*(1.41-.34*(x/chest)**2)-fullness
            p=Vector((x,y,z))
            fade=.87+.12*math.cos(u*9+t*11)+.07*math.cos(u*18)
            row.append((p,spine(p),(j/24,t),fade))
        rows.append(row)
    art.rings(rows,lambda i,j:"Leather" if keeper and j in (0,23) else "Linen" if keeper else "Trim",
              wrapped=False,reverse=True)
    if keeper:
        for side in (-1,1):
            strap=[]
            for i in range(10):
                t=i/9
                row=[]
                for j in range(6):
                    u=j/5
                    x=side*chest*lerp(.34,.69,t)+(u-.5)*.034
                    y=-depth*(1.36-.40*t*t)
                    p=Vector((x,y,neck.z-.181+.127*t))
                    row.append((p,spine(p),(u,t),.90+.13*math.sin(t*5)))
                strap.append(row)
            art.rings(strap,lambda i,j:"Leather" if j in (0,4) else "Linen",wrapped=False)

    width=.027 if keeper else .031
    center=Vector((chest*.35 if keeper else -chest*.47,-depth*1.43,neck.z-.171))
    rings=[]
    for index,(radius,relief) in enumerate([(width*.05,.006),(width*.77,.006),(width*.87,.008),(width,.002)]):
        row=[]
        for j in range(28):
            a=TAU*j/28
            p=center+Vector((radius*math.sin(a),-relief,radius*math.cos(a)))
            row.append((p,spine(p),(j/28,index/3),.78+.14*math.sin(a*4)))
        rings.append(row)
    art.rings(rings,lambda i,j:"Leather" if i==0 else "Thread")
    for line in range(3):
        points=[center+Vector((x,-.011,(line-1)*.010+.003*math.sin(x*260)))
                for x in (lerp(-width*.58,width*.58,t/8) for t in range(9))]
        lock(art,points,.0018,.0011,"Thread",spine)

def council_armor(art,neck,chest,depth,waist,spine,assayer):
    # The foreplates wrap over the shirt. Pell's flared brass gorget and
    # Brann's central binder's ribbon break up the steel differently.
    plate=[
        (waist-.025,.88,1.0),(waist-.013,.98,1.02),
        (waist+.029,.87,1.02),(waist+.068,.87,1.11),
        (neck.z-.187,1.02,1.18),(neck.z-.138,1.03,1.18),
        (neck.z-.095,.94,1.08),(neck.z-.062,.74,.93),(neck.z-.045,.60,.80),
    ]
    tube(art,[((0,.026,z),chest*w+.011,depth*d+.011) for z,w,d in plate],
         lambda i,j:"Thread" if i in (0,6,7) else "Steel",spine,sides=60,fold=.0011)
    tube(art,[((0,neck.y-.009,neck.z+z),w,d) for z,w,d in
              [(-.036,.081,.071),(-.024,.085,.075),(.011,.073,.063),(.019,.076,.068),(.026,.080,.070)]],
         lambda i,j:"Thread" if assayer or i in (0,3) else "Steel",spine,sides=36,fold=.001)

    def front(z,angle,lift=0):
        w,d=plate_dimensions(plate,z)
        return Vector((math.sin(angle)*(chest*w+.011),
                       .026-math.cos(angle)*(depth*d+.011)-lift,z))

    if assayer:
        sash=[]
        for index in range(30):
            t=index/29;row=[]
            for j in range(13):
                u=2*j/12-1
                z=lerp(neck.z-.098,waist-.010,t)+u*.033
                angle=lerp(-1.03,1.01,t)+u*.144
                p=front(z,angle,.015+.003*math.cos(u*6+t*3))
                row.append((p,spine(p),(t,j/12),.90+.15*math.cos(t*8+u*4)))
            sash.append(row)
        art.rings(sash,lambda i,j:"SashSeam" if j in (0,11) else "Trim",wrapped=False,reverse=True)
    else:
        ribbon=[]
        for index in range(23):
            t=index/22;row=[]
            for j in range(15):
                u=2*j/14-1
                z=lerp(neck.z-.063,waist+.039,t)+.039*abs(u)*t**9
                p=front(z,-.45+u*.19,.014+.003*math.cos(u*8))
                row.append((p,spine(p),(j/14,t),.86+.102*math.sin(u*4+t*7)))
            ribbon.append(row)
        art.rings(ribbon,lambda i,j:"Thread" if j in (0,13) else "Trim",wrapped=False,reverse=True)
        for side in (-1,1):
            for mark in range(6):
                z=lerp(neck.z-.259,neck.z-.128,mark/5)
                trace=[front(z,side*.37,.003),front(z+.016,side*.47,.004),
                       front(z+.030,side*.52,.003)]
                lock(art,trace,.0024,.0013,"Thread",spine,.94)

def engineer_tools(art,chest,depth,waist,spine):
    for index,side in enumerate((-1,1)):
        x=chest*side*(.38+.14*index)
        y=-depth*(1.20-.022*index)
        z=waist-.060-.024*index
        rows=[((x,y,z+h),w,d) for h,w,d in [(-.056,.035,.015),(-.049,.045,.026),
              (-.013,.045,.030),(.017,.042,.026),(.026,.034,.014)]]
        tube(art,rows,lambda i,j:"Thread" if i==2 else "Leather",spine,sides=19)
        tube(art,[((x-.006,y-.026,z+h),w,w) for h,w in [(0,.007),(.032,.008),(.070,.008),(.076,.006)]],
             "Thread" if index!=1 else "Steel",spine,sides=9)

def tollhouse_harness(art,neck,chest,depth,waist,spine,tabard_cloth="Trim"):
    plate=[(waist-.043,.88,1.03),(waist-.029,.97,1.08),(waist+.019,.88,1.10),
           (waist+.067,.88,1.15),(neck.z-.195,.99,1.25),(neck.z-.123,1.07,1.24),
           (neck.z-.085,1.00,1.21),(neck.z-.052,.83,.99),(neck.z-.037,.70,.89)]
    tube(art,[((0,.023,z),chest*w+.014,depth*d+.013) for z,w,d in plate],
         lambda i,j:"Thread" if i in (0,5) else "Steel",spine,sides=62,fold=.0014)

    def front(z,a,lift=0.0):
        width,radius=plate_dimensions(plate,z)
        return Vector((math.sin(a)*(chest*width+.014),.023-math.cos(a)*(depth*radius+.013)-lift,z))

    tabard=[]
    for i in range(25):
        t=i/24
        z=lerp(waist-.028,neck.z-.117,t)
        row=[]
        for j in range(37):
            u=2*j/36-1
            a=u*lerp(.63,.82,t)
            p=front(z+.022*u*u*t,a,.013+.003*math.cos(u*14+t*6))
            row.append((p,spine(p),(j/36,t),.87+.13*math.sin(u*9+t*6)))
        tabard.append(row)
    art.rings(tabard,lambda i,j:"Thread" if j in (0,35) or i in (0,23) else tabard_cloth,wrapped=False)

    # The chest carries the embroidered toll-house sprig and a riveted gorget.
    for side in (-1,1):
        stem=[front(lerp(waist+.065,neck.z-.20,t),side*(.03+.23*t),.020) for t in (i/9 for i in range(10))]
        lock(art,stem,.0024,.0017,"Thread",spine)
        for i in range(5):
            z=lerp(waist+.09,neck.z-.231,i/4)
            a=side*(.08+.043*i)
            lock(art,[front(z,a,.021),front(z+.009,a+side*.076,.022),front(z+.024,a+side*.126,.020)],
                 .0045,.0014,"Thread",spine)
    tube(art,[((0,neck.y-.012,neck.z+z),w,d) for z,w,d in
              [(-.052,.101,.095),(-.042,.104,.091),(-.005,.084,.078),(.016,.076,.070),(.027,.078,.069)]],
         lambda i,j:"Thread" if i in (0,3) else "Steel",spine,sides=42,fold=.001)

def river_helmet(art,skull,fixed,style):
    keeper=style!="river"
    def shell(t,a,lift=0):
        brow=max(0,math.cos(a))
        rim=lerp(.083 if keeper else .061,.173 if keeper else .161,smooth(.04,.95,brow))
        z=lerp(rim,.244,t)
        flare=.032*(1-smooth(0,.26,t))
        steel=.022+flare+(0 if keeper else .012)*brow**12*math.sin(math.pi*t)
        p=skull(min(z,.243),a,steel*(1-smooth(.92,1,t))+lift)
        p.z+=.014+(.034 if keeper else .023)*smooth(.65,1,t)
        return p
    crown=[]
    for i in range(20):
        t=i/19;row=[]
        for j in range(66):
            a=TAU*j/66
            p=shell(t,a)
            sheen=.90+.13*math.sin(a*5+t*3)+.08*math.cos(a*16+t*9)
            row.append((p,fixed(p),(j/66,t),sheen))
        crown.append(row)
    art.rings(crown,lambda i,j:"Thread" if i in (0,3) else "Steel")

    for stripe in range(2 if keeper else 3):
        engraved=[]
        for i in range(25):
            a=lerp(-1.19,1.19,i/24)
            t=.25+stripe*.084+.047*math.cos(a*6)
            engraved.append(shell(t,a,.0040))
        lock(art,engraved,.0032,.0017,"Thread",fixed,.88)
    if style=="ridge":
        for side in (-1,1):
            for index in range(5):
                a=side*lerp(.23,1.08,index/4)
                lock(art,[shell(.28,a,.004),shell(.40,a+side*.07,.004),shell(.48,a+side*.12,.004)],
                     .0020,.0015,"Thread",fixed,.93)
    if not keeper:
        for side in (-1,1):
            guard=[]
            for i in range(8):
                t=i/7;row=[]
                for j in range(14):
                    a=side*lerp(.61,1.37,j/13)
                    z=lerp(.049+.017*abs(a-.99),.153,t)
                    p=skull(z,a,.025+.010*math.sin(a*3)**2)
                    row.append((p,fixed(p),(j/13,t),.84+.16*t))
                guard.append(row)
            art.rings(guard,lambda i,j:"Thread" if i==0 or j in (0,12) else "Steel",
                      wrapped=False,reverse=side>0)

def crested_plume(art,point,fixed,plume_pose,sweep=0.0):
    tube(art,[(point(0,.040,z),w,d) for z,w,d in [(.250,.018,.029),(.259,.028,.039),(.273,.027,.036),(.282,.022,.027)]],
         lambda i,j:"Thread" if i!=1 else "Steel",fixed,sides=22)
    # The horsehair bends back over the helmet and narrows at the tail.
    for i in range(16):
        t=2*i/15-1
        lock(art,[point(t*.021,.030,.277),point(t*.041,.067,.326-.011*t*t),
                  point(t*.053,.118+sweep*.32,.306-.015*t*t),point(t*.052,.165+sweep*.62,.241),
                  point(t*.048,.195+sweep,.138),point(t*.041,.185+sweep,.030+.087*abs(t))],
             .0115,.009,"Plume",plume_pose,.76+.072*(i%4))

def kest_helmet(art, skull, point, fixed, plume_pose):
    """Forge the lobed brow, narrow slit, hinged cheeks and pale horsehair."""
    crown=[]
    for band in range(26):
        t=band/25
        row=[]
        for column in range(90):
            u=column/90
            angle=TAU*u
            face=max(0,math.cos(angle))
            z=lerp(.020+.127*face**2,.243,t)
            p=skull(z,angle,.038-.016*t+.003*math.sin(t*6.1)**2)+Vector((0,.008*t,.010+.012*t))
            hammered=.84+.11*math.cos(angle*4.4+t*8)+.062*math.cos(angle*47-t*42)
            row.append((p,fixed(p),(u,t),hammered))
        crown.append(row)
    art.rings(crown,lambda i,j:"KestBrass" if i in (0,2) else "Steel")

    def visor_limits(angle):
        face=max(0,math.cos(angle))
        lip=face**14
        chin=.035+.012*abs(math.sin(angle))-.023*lip
        brow=.174+.106*lip
        return chin,brow

    def visor(t, angle, lift=0.0):
        face=max(0,math.cos(angle))
        chin,brow=visor_limits(angle)
        z=lerp(chin,brow,t)
        # The narrow prow stands clear of the nose and casts across the lower edge.
        thickness=.044+.027*face**5+.019*face**14+.006*math.sin(t*math.pi)
        return skull(min(z,.243),angle,thickness+lift)+Vector((0,-.009,max(0,z-.243)))
    rows=[]
    width=84
    for i in range(34):
        row=[]
        for j in range(width+1):
            u=j/width
            angle=lerp(-1.56,1.56,u)
            chin,brow=visor_limits(angle)
            slit=(.129-.023*max(0,math.cos(angle))**3-chin)/(brow-chin)
            if i<=14:t=lerp(0,slit-.051,i/14)
            elif i<=19:t=slit+[-.037,-.027,.023,.034,.043][i-15]
            else:t=lerp(slit+.043,1,(i-19)/14)
            p=visor(t,angle)
            dye=.81+.095*math.cos(angle*7.8+t*8)+.065*math.sin(j*1.92+t*143)
            row.append((p,fixed(p),(u,t),dye))
        rows.append(row)
    def visor_plate(row,column):
        if row==16:return "VisorSlit"
        if row in (0,15,17,32) or column in (0,width-1):return "KestBrass"
        return "Faceplate"
    art.rings(rows,visor_plate,wrapped=False)
    for first,last in [(0.0,.319),(.390,1.0)]:
        ridge=[visor(lerp(first,last,i/17),0,.006) for i in range(18)]
        lock(art,ridge,.0065,.003,"KestBrass",fixed,density=2)

    for side in (-1,1):
        hinge=skull(.137,side*1.23,.055)+Vector((side*.006,-.007,0))
        def wheel(radius, depth):
            return [hinge+Vector((side*depth,radius*math.cos(a),radius*math.sin(a)))
                    for a in (TAU*i/28 for i in range(29))]
        for radius,depth in [(.021,.003),(.016,.007),(.007,.011)]:
            lock(art,wheel(radius,depth),.0035,.0020,"KestBrass", fixed,density=1)
        for index in range(5):
            t=index*.048
            crest=visor(.74+t,side*.35,.006)
            along=visor(.81+t*.48,side*.45,.003)
            lock(art,[crest,along,visor(.77+t*.83,side*.58,.006)],.0024,.0016,"KestBrass",fixed)
            lock(art,[crest,visor(.80+t*.45,side*.24,.007)],.0019,.0015,"KestBrass",fixed)

    tube(art,[(point(0,.014,z),w,d) for z,w,d in
              [(-.087,.127,.107),(-.078,.136,.115),(-.053,.118,.103),
               (-.044,.114,.097),(-.039,.118,.100),(-.006,.104,.093),
               (.002,.101,.092),(.010,.095,.088)]],
         lambda i,j:"KestBrass" if i in (0,3,6) else "VisorSlit" if i==2 else "Steel",plume_pose,sides=46)
    tube(art,[(point(0,.063,z),w,d) for z,w,d in
              [(.259,.022,.035),(.278,.034,.051),(.292,.035,.049),(.304,.028,.036)]],
         lambda i,j:"KestBrass" if i in (0,2) else "Steel",fixed,sides=24)
    for i in range(42):
        lateral=2*i/41-1
        k=abs(lateral)
        strand=[
            point(lateral*.028,.052,.287),
            point(lateral*.053,.059,.351-.016*k),
            point(lateral*.065,.107,.374-.026*k),
            point(lateral*.077,.172,.326-.024*k),
            point(lateral*.076,.221,.212+.020*k),
            point(lateral*.069,.236,.063+.031*k),
            point(lateral*.056,.234,-.059+.058*k+.012*math.cos(i*2.6)),
        ]
        lock(art,strand,.010+.0028*math.sin(i*2.1)**2,.008,
             "Plume",plume_pose,.72+.21*math.sin(i*2.19)**2,density=5)


def closed_helmet(art,skull,point,fixed,plume_pose,identity):
    river_helmet(art,skull,fixed,"tollhouse")
    visor=[]
    heights=(.028,.043,.070,.100,.113,.124,.142,.176,.209 if identity=="regent_guard" else .196)
    angle_drop={"mal":.006,"flint":.003,"regent_guard":.018}.get(identity,.012)
    for i,h in enumerate(heights):
        row=[]
        for j in range(51):
            a=lerp(-1.32,1.32,j/50)
            ridge=max(0,math.cos(a))
            z=h-angle_drop*ridge**6
            p=skull(z,a,.035+.017*ridge**7)+Vector((0,-.004 if i==4 else -.010,0))
            row.append((p,fixed(p),(j/50,i/8),.87+.14*math.cos(a*5+i*.35)))
        visor.append(row)
    art.rings(visor,lambda i,j:"VisorSlit" if i==4 else "Thread" if i in (0,5,7) or j in (0,49) else "Steel",wrapped=False)
    for side in (-1,1):
        pin=skull(.129,side*1.15,.046)
        tube(art,[(pin+Vector((0,0,z)),size,size) for z,size in [(-.016,.007),(0,.011),(.016,.007)]],
             "Thread",fixed,sides=14)
    sweep={"mal":.021,"flint":.093,"regent_guard":.063}.get(identity,0.0)
    crested_plume(art,point,fixed,plume_pose,sweep)
    if identity=="mal":
        for side in (-1,1):
            for i in range(7):
                a=side*lerp(.18,1.09,i/6)
                point_rivet=skull(.057+.007*math.sin(i*.7),a,.039)+Vector((0,-.011,0))
                tube(art,[(point_rivet+Vector((0,0,z)),r,r) for z,r in [(-.004,.003),(0,.005),(.004,.003)]],
                     "Thread",fixed,sides=8)

def ward_knight_helmet(art, skull, point, fixed, plume_pose):
    """Raise the visor's prow and follow the cheek down to the closed chin."""
    river_helmet(art, skull, fixed, "tollhouse")
    bands = [
        ("chin", 0, "Thread"), ("chin", .10, "Faceplate"),
        ("chin", .72, "Faceplate"), ("chin", .92, "Thread"),
        ("chin", 1, "VisorSlit"), ("brow", 0, "Thread"),
        ("brow", .10, "Faceplate"), ("brow", .55, "Faceplate"),
        ("brow", .92, "Thread"), ("brow", 1, "Thread"),
    ]
    visor = []
    for section, height, finish in bands:
        row = []
        for column in range(57):
            u = column/56
            angle = lerp(-1.36,1.36,u)
            prow = max(0,math.cos(angle))
            chin = .041 + .019*abs(math.sin(angle)) - .023*prow**8
            slit = .131 - .019*prow**5
            crown = .175 + .081*prow**12
            z = lerp(chin,slit-.009,height) if section=="chin" else lerp(slit+.009,crown,height)
            depth = .037 + .023*prow**8 + .007*math.sin(math.pi*height)
            if finish=="VisorSlit":depth-=.004
            p = skull(min(z,.241),angle,depth)+Vector((0,-.009,max(0,z-.241)))
            patina = .91 + .096*math.cos(angle*5) + .055*math.cos(angle*23+z*120)
            row.append((p,fixed(p),(u,z),patina))
        visor.append(row)
    art.rings(visor,lambda i,j:bands[i][2],wrapped=False)
    for side in (-1,1):
        guard = []
        for index in range(9):
            t = index/8
            row = []
            for column in range(23):
                u = column/22
                angle = side*lerp(1.12,2.24,u)
                z = lerp(.032+.025*u,.147-.037*u,t)
                p = skull(z,angle,.038+.012*math.sin(math.pi*t)+.004*math.sin(math.pi*u))
                row.append((p,fixed(p),(u,t),.90+.09*math.sin(8*u+4*t)))
            guard.append(row)
        art.rings(guard,lambda i,j:"Thread" if i==0 or j==21 else "Faceplate",False,side>0)
        hinge = skull(.141,side*1.28,.048)
        tube(art,[(hinge+Vector((0,0,z)),r,r) for z,r in [(-.011,.007),(0,.012),(.009,.007)]],
             "Thread",fixed,sides=14)
    crested_plume(art,point,fixed,plume_pose,.077)


def marshal_helmet(art,skull,point,fixed,plume_pose,imperial=False):
    river_helmet(art,skull,fixed,"marshal")
    crested_plume(art,point,fixed,plume_pose,.076 if imperial else .049)

    def peak(t,a,relief=0.0):
        swell=max(0,math.cos(a))
        bottom=.130+.018*abs(a)/1.33
        top=.184+.026*swell**4
        if imperial:
            bottom+=.004-.016*swell**12
            top+=.021*swell**19+.008*abs(math.sin(a))
        z=lerp(bottom,top,t)
        return skull(z,a,.050-.022*t+.014*swell**8+relief)+Vector((0,-.004,.007))

    brow=[]
    for i in range(13):
        t=i/12
        row=[]
        for j in range(41):
            a=lerp(-1.33,1.33,j/40)
            p=peak(t,a)
            row.append((p,fixed(p),(j/40,t),.84+.15*math.cos(a*7+t*5)))
        brow.append(row)
    art.rings(brow,lambda i,j:"Thread" if i in (0,3,11) else "Steel",wrapped=False)
    for side in (-1,1):
        if imperial:
            wing=[peak(t,side*a,.0038) for t,a in ((.28,.47),(.36,.66),(.55,.87),(.74,1.04),(.91,1.22))]
            lock(art,wing,.0028,.0017,"BurnishedBrass",fixed,density=2)
            for feather in range(5):
                u=feather/4
                t=.35+.42*u
                angle=.62+.51*u
                quill=[peak(t,side*angle,.0046),
                       peak(t+.055,side*(angle+.064),.0048),
                       peak(t+.130,side*(angle+.040),.0038),
                       peak(t+.169,side*(angle+.013),.0027)]
                lock(art,quill,.0022+.00045*u,.0014,"Thread",fixed)
        plate=[]
        for i in range(12):
            t=i/11
            row=[]
            for j in range(18):
                u=j/17
                start=.76+.116*(1-t) if imperial else .86+.135*(1-t)
                a=side*lerp(start,1.47,u)
                z=lerp((.026 if imperial else .045)+.017*u,.163,t)
                p=skull(z,a,.029+.011*math.sin(u*math.pi))
                row.append((p,fixed(p),(u,t),.85+.12*math.cos(u*6+t*7)))
            plate.append(row)
        art.rings(plate,lambda i,j:"Thread" if i in (0,10) or j in (0,16) else "Steel",
                  wrapped=False,reverse=side>0)
        for i in range(3):
            p=skull(.147-.014*i,side*1.15,.045)
            tube(art,[(p+Vector((0,0,z)),w,w) for z,w in [(-.004,.004),(0,.007),(.004,.004)]],
                 "Thread",fixed,sides=8)
        if imperial:
            for i in range(10):
                a=side*lerp(1.59,3.12,i/9)
                length=.047+.031*math.sin(i*.39)
                strand=[skull(.166,a,.019),skull(.112,a+side*.14,.030),
                        skull(.072,a+side*.10,.022),skull(length,a+side*.16,.016)]
                lock(art,strand,.008,.0054,"Hair",fixed,.83+.032*(i%4))

def officer_mask(art,skull,fixed,vented):
    def plate(t,a,relief=0):
        cheek=abs(math.sin(a))
        z=lerp(.023+.017*cheek,.113-.020*cheek,t)
        return skull(z,a,.014+.009*math.cos(a)**2+relief)+Vector((0,-.003,0))

    rows=[]
    for i in range(21):
        t=i/20
        row=[]
        for j in range(65):
            a=lerp(-1.26,1.26,j/64)
            p=plate(t,a)
            sheen=.90+.13*math.cos(a*5-t*2)+.04*math.cos(a*26+t*17)
            row.append((p,fixed(p),(j/64,t),sheen))
        rows.append(row)
    def shade(i,j):
        if i in (0,19) or j in (0,63):return "Thread"
        a=lerp(-1.26,1.26,(j+.5)/64)
        cut=abs(a-(i-10)*.007)
        if vented and 4<=i<=14 and min(abs(cut-slot) for slot in (0,.18,.36))<.038:return "VisorSlit"
        return "Faceplate"
    art.rings(rows,shade,wrapped=False)
    for side in (-1,1):
        line=[plate(.63+k*.059,side*(.69+.033*k),.004) for k in range(6)]
        lock(art,line,.0019,.0015,"Thread",fixed)
        for index in range(3):
            t=.64+.075*index
            a=side*(.72+.038*index)
            lock(art,[plate(t,a,.004),plate(t+.038,a+side*.065,.005),plate(t+.09,a+side*.103,.004)],
                 .0016,.0012,"Thread",fixed)
    if not vented:
        for side in (-1,1):
            swirl=[plate(.27+.13*math.sin(t*TAU*1.25)+.06*t,side*lerp(.14,.64,t),.003) for t in (i/18 for i in range(19))]
            lock(art,swirl,.0019,.0013,"SurveySeam",fixed)

def imperial_vanguard_mask(art, skull, fixed):
    """Shape the engraved lower-face armor from the infantry portrait."""
    edge = 1.38
    columns = 96
    layers = 30

    def plate(t, angle, relief=0.0):
        cheek = abs(math.sin(angle))
        low = .012+.033*cheek**1.45
        high = .126-.024*cheek**.78
        depth = .022+.016*math.cos(angle)**2+.006*math.sin(math.pi*t)
        return skull(lerp(low, high, t), angle, depth+relief)

    def vent(t, angle):
        if not .20<t<.74:
            return False
        center = min((-.62, -.37, -.13, .13, .37, .62), key=lambda slot: abs(angle-slot))
        rake = center*lerp(.82, 1.0, t)
        return abs(angle-rake)<.031*math.sin(math.pi*(t-.20)/.54)**.65

    rows = []
    for layer in range(layers+1):
        t = layer/layers
        row = []
        for column in range(columns+1):
            u = column/columns
            angle = lerp(-edge, edge, u)
            point = plate(t, angle, -.004 if vent(t, angle) else 0.0)
            dye = .94+.09*math.cos(angle*3-t*5)+.038*math.sin(29*angle+t*16)
            row.append((point, fixed(point), (u,t), dye))
        rows.append(row)

    def metal(layer, column):
        if layer in (0, layers-1) or column in (0, columns-1):
            return "BurnishedBrass"
        t = (layer+.5)/layers
        angle = lerp(-edge, edge, (column+.5)/columns)
        return "VisorSlit" if vent(t, angle) else "Faceplate"

    art.rings(rows, metal, wrapped=False)
    for height in (0,1):
        lip = [plate(height, lerp(-edge,edge,i/42), .0018) for i in range(43)]
        lock(art, lip, .0019, .0015, "BurnishedBrass", fixed, density=1)
    for side in (-1,1):
        for height in (.24,.79):
            rivet = plate(height, side*1.16, .004)
            tube(art, [(rivet+Vector((0,0,z)),w,w) for z,w in [(-.003,.0025),(0,.0045),(.003,.0025)]],
                 "Thread", fixed, sides=9)
        ornament = [plate(t,side*a,.0023) for t,a in ((.45,.86),(.58,.92),(.70,.90),(.83,.98),(.89,1.07))]
        lock(art, ornament, .0015, .0012, "BurnishedBrass", fixed, density=2)
        for height,angle in ((.57,.918),(.72,.912),(.81,.963)):
            leaf = [plate(height,side*angle,.0026),plate(height+.039,side*(angle-.05),.0028),
                    plate(height+.086,side*(angle-.091),.0020)]
            lock(art, leaf, .0023, .0014, "BurnishedBrass", fixed, density=3)

def imperial_duelist_mask(art, skull, fixed):
    """Fit a sewn lower-face mask with a high bridge and embossed leaves."""
    edge = 1.57
    rows = 24
    columns = 60

    def leather(height, angle, relief=0.0):
        cheek = abs(math.sin(angle))
        low = .008 + .042 * cheek**1.5
        high = .124 - .023 * cheek**.7
        nose = .024 * math.cos(angle)**4 * smooth(.42, .90, height)
        curve = .005 * math.sin(math.pi * height)
        return skull(lerp(low, high, height), angle, .012+nose+curve+relief)

    panel = []
    for layer in range(rows+1):
        t = layer / rows
        row = []
        for column in range(columns+1):
            u = column / columns
            angle = lerp(-edge, edge, u)
            p = leather(t, angle)
            dye = .91 + .08 * math.cos(9 * angle + t * 4) + .045 * math.sin(26 * angle + t * 22)
            row.append((p, fixed(p), (u,t), dye))
        panel.append(row)
    art.rings(panel, "EtchedLeatherMask", wrapped=False)
    for height in (.02, .97):
        hem = [leather(height, lerp(-edge, edge, i/40), .0018) for i in range(41)]
        lock(art, hem, .0025, .0017, "MaskSeam", fixed, density=1)

    for side in (-1, 1):
        # Each short branch follows the cheek instead of floating above it.
        for center in (.28, .69, 1.10):
            stem = [leather(.23+.54*t, side*(center+.13*math.sin(t*math.pi)), .0019)
                    for t in (i/12 for i in range(13))]
            lock(art, stem, .0016, .0008, "MaskSeam", fixed, density=1)
            for height, direction in ((.37,-1), (.51,1), (.65,-1)):
                branch = center+.13*math.sin((height-.23)*math.pi/.54)
                leaf = [leather(height, side*branch, .0020),
                        leather(height+.072, side*(branch+direction*.087), .0024),
                        leather(height+.138, side*(branch+direction*.121), .0018)]
                lock(art, leaf, .0017, .0009, "MaskSeam", fixed)
        for height in (.39, .81):
            strap = [leather(height, side*1.51, .0025),
                     skull(.105 if height>.5 else .078, side*1.76, .019),
                     skull(.117 if height>.5 else .092, side*2.13, .017)]
            lock(art, strap, .0040, .0021, "EtchedLeatherMask", fixed)


def imperial_corsair_hair(art, skull, point, fixed, hair_pose):
    """Gather the deckhand’s rough waves into a low knot."""
    for side in (-1,1):
        for index in range(14):
            spread=index/13
            origin=side*lerp(.20,1.98,spread)
            phase=index*1.87+side*.72
            curve=[]
            for n in range(17):
                t=n/16
                arc=lerp(origin,side*2.72,t)+.11*math.sin(t*math.pi*2+phase)*math.sin(t*math.pi)
                z=lerp(.221-.084*spread,.167+.034*math.cos(phase),t)+.047*math.sin(t*math.pi)
                d=.010+(.033+.006*math.sin(phase+t*6))*math.sin(t*math.pi)**.71
                p=skull(min(z,.24),arc,d)
                p.z+=max(0.0,z-.218)*.53
                curve.append(p)
            tone=.83+.23*math.cos(phase)**2
            lock(art,curve,.0071+.0028*math.cos(phase*.76)**2,.0059,"Hair",fixed,tone,density=1)
            fine=[p+Vector((.0016*side,-.0019,.0029)) for p in curve[2:-1]]
            lock(art,fine,.0018,.0014,"Hair",fixed,tone*1.08,density=1)

        for index in range(5):
            a=side*lerp(.75,1.49,index/4)
            length=.157-.033*(index/4)
            lock(art,[skull(.214,a-side*.40,.023),
                      skull(.184,a+side*.12,.040),
                      skull(length+.015,a-side*.06,.025),
                      skull(length,a-side*.15,.022)],
                 .0078,.0056,"Hair",fixed,.84+.04*index)

    for index in range(21):
        a=TAU*index/21
        s=math.sin(a);c=math.cos(a)
        roots=[point(-.022+.031*c,.088,.162+.036*s),
               point(-.030+.049*c,.115+.007*s,.158+.054*s),
               point(-.042+.059*c,.149+.010*s,.144+.046*s),
               point(-.042+.038*c,.171+.013*s,.112+.031*s),
               point(-.051+.020*c,.156,.085+.016*s)]
        lock(art,roots,.011+.004*math.cos(a*3)**2,.0071,"Hair",fixed,.78+.22*math.sin(a*2)**2)
    for index in range(9):
        s=(index-4)/4
        phase=index*1.59
        lock(art,[point(-.025+.063*s,.094,.164),
                  point(-.022+.086*s,.121,.086),
                  point(-.024+.092*s,.116,.022+.013*math.sin(phase)),
                  point(-.019+.074*s,.089,-.044+.019*math.sin(phase))],
             .0089,.0065,"Hair",hair_pose,.83+.15*math.cos(phase)**2)


def imperial_duelist_hair(art, skull, point, fixed):
    """Sweep the crown into a high tie and leave loose locks at the temples."""
    for side in (-1, 1):
        for strand in range(13):
            u = strand / 12
            phase = .64 + 1.77 * strand
            profile = []
            for step in range(15):
                t = step / 14
                angle = side*(lerp(.18+1.53*u, 2.85, t) + .09*math.sin(t*math.pi))
                height = lerp(.161+.045*(1-u), .214, t) + .044*math.sin(math.pi*t)
                lift = .014+.018*math.sin(math.pi*t)+.003*math.sin(phase+t*4)
                p = skull(min(.24,height), angle, lift)
                p.z += max(0.0,height-.213)*.70
                profile.append(p)
            dye = .84+.21*math.sin(phase)**2
            lock(art, profile, .0097+.0022*math.cos(phase)**2, .0066, "Hair", fixed, dye, density=1)
            arc = [p + Vector((.0011*side, -.0020, .0027)) for p in profile[2:-1]]
            lock(art, arc, .0019, .0013, "Hair", fixed, dye*1.15, density=1)
        for strand in range(6):
            u = strand/5
            turn = side*lerp(.51, 1.31, u)
            dip = lerp(.154, .085, u)
            fringe = [skull(.227,side*(.06+.12*u),.020),
                      skull(.206,turn*.73,.039),
                      skull(lerp(dip,.206,.35),turn+side*.18,.033),
                      skull(dip,turn+side*.16,.019)]
            lock(art, fringe, .008+.002*u, .0058, "Hair", fixed, .83+.14*u)

    tie = point(-.012,.085,.230)
    binding = []
    for i, radius in enumerate((.028, .032, .029)):
        ring = []
        for j in range(24):
            angle = TAU*j/24
            p = tie+Vector((radius*math.sin(angle), .010*i, .006*i+.88*radius*math.cos(angle)))
            ring.append((p, fixed(p), (j/24,i/2), .93+.07*math.cos(angle*3)))
        binding.append(ring)
    art.rings(binding, "HairTie")
    for strand in range(17):
        phase = math.tau*strand/17
        spread = .021+.005*math.sin(phase*3)
        start = tie+Vector((spread*math.cos(phase), .018, spread*math.sin(phase)*.63))
        lift = .038+.012*math.cos(phase)
        swing = .054*math.cos(phase)-.021
        end = .105+.014*math.sin(phase*2)
        tail = [start,
                start+Vector((swing*.39,.038,lift)),
                start+Vector((swing*.79,.066,lift*.55)),
                start+Vector((swing,end,-.015+.021*math.sin(phase))),
                start+Vector((swing*.95,end+.009,-.044+.020*math.sin(phase)))]
        lock(art, tail, .009+.003*math.sin(phase)**2, .006, "Hair", fixed, .88+.17*math.sin(phase+1)**2)


def imperial_vanguard_hair(art, skull, fixed):
    """Lay irregular, side-parted locks over the short crown and temples."""
    part = .45
    for strand in range(17):
        u = strand/16
        tip = lerp(-1.29,1.39,u)
        direction = -1 if tip<part else 1
        phase = strand*1.79
        endpoint = .148+.020*abs(tip)+.009*math.sin(phase)
        root = .229+.010*math.sin(u*math.pi)
        profile = []
        for step in range(15):
            t = step/14
            sweep = .22*math.sin(t*math.pi)**1.6 * direction
            turn = lerp(part+direction*.11,tip,t)+sweep+.036*math.sin(phase+t*8)*math.sin(math.pi*t)
            height = lerp(root,endpoint,t)+.019*math.sin(t*math.pi)
            lift = .014+.028*math.sin(t*math.pi)**.83+.006*math.sin(phase+t*4)*math.sin(t*math.pi)
            point = skull(min(.241,height),turn,lift)
            point.z+=max(0.0,height-.221)*.93+.009*math.sin(t*math.pi)
            profile.append(point)
        tone = .84+.16*math.sin(phase)**2+.057*math.cos(phase)
        lock(art,profile,.0098+.0032*math.cos(phase*.48)**2,.0072,"Hair",fixed,tone,density=1)
        ridge = [p+Vector((.0011*direction,-.0031,.0027)) for p in profile[2:-1]]
        lock(art,ridge,.0026,.0016,"Hair",fixed,tone*1.14,density=1)

    for side in (-1,1):
        for strand in range(15):
            u = strand/14
            angle = side*lerp(.91,3.03,u)
            phase = strand*1.57+side*.52
            root = .226-.039*u
            tip = .107-.038*u+.011*math.sin(phase)
            fringe = [skull(root,angle-side*.45,.014)+Vector((0,0,.017)),
                      skull(lerp(root,tip,.30),angle-side*.24,.028),
                      skull(lerp(root,tip,.66),angle+side*.10,.024),
                      skull(tip,angle+side*(.21+.064*math.sin(phase)),.017)]
            lock(art,fringe,.010+.0026*math.sin(phase)**2,.0067,"Hair",fixed,.84+.19*math.cos(phase)**2)
            flyaway = [fringe[1],fringe[2]+Vector((side*.003,0,.006)),
                        fringe[3]+Vector((side*.008,.006,.002))]
            if strand%3==0:
                lock(art,flyaway,.0029,.0018,"Hair",fixed,.93,density=2)

def lined_hood(art,point,pose,chapel=False,peak=.013):
    # The opening is a separate, padded lip ahead of the coat's back folds.
    def hood(t,a,lift=0.0):
        crown=max(0,math.cos(a))
        width=lerp(.127 if chapel else .112,.006,smooth(.40,1,t))
        height=lerp(.161 if chapel else .153,.008,smooth(.38,1,t))
        seam=.004*math.sin(a*7+t*11)*math.sin(t*math.pi)
        y=lerp(-.136 if chapel else -.122,.123,t)-.028*crown*(1-t)
        z=.120+(height+seam+lift)*math.cos(a)+peak*crown**8*(1-t)
        return point((width+seam+lift)*math.sin(a),y,z)
    layers=[]
    for i in range(31):
        t=i/30
        row=[]
        for j in range(66):
            a=TAU*j/66
            p=hood(t,a)
            shade=.89+.13*math.cos(a*5+t*8)+.063*math.cos(t*23+a*12)
            row.append((p,pose(p),(j/66,t),shade))
        layers.append(row)
    art.rings(layers,lambda i,j:"Thread" if i==1 else "SurveySeam" if i in (0,3) else "Hood")
    for side in (-1,1):
        for i in range(11):
            a=side*lerp(.13,2.30,i/10)
            lock(art,[hood(.093,a-.055*side,.004),hood(.104,a,.005),hood(.153,a+.058*side,.004)],
                 .0020,.0012,"Thread",pose,.96)

def gallery_ranger_hood(art, point, pose):
    """Shape the windward brim and flare the hood across the nape."""
    # Height, half-span, depth, center and start of the front opening.
    sections=[
        (-.126,.163,.105,.053,1.56),(-.099,.155,.126,.044,1.43),
        (-.053,.139,.144,.030,1.28),(-.001,.120,.149,.024,1.16),
        (.051,.126,.155,.018,1.00),(.102,.134,.159,.016,.90),
        (.152,.133,.157,.016,.76),(.202,.122,.153,.018,.57),
        (.244,.106,.148,.017,.32),(.271,.084,.131,.016,.14),
        (.289,.052,.103,.017,.034),(.302,.025,.062,.014,0.0),
        (.311,.003,.007,.017,0.0),
    ]
    cloth=[]
    samples=(len(sections)-1)*3
    for index in range(samples+1):
        row=min(index//3,len(sections)-2)
        fraction=index/3-row
        z,width,depth,center,opening=(lerp(a,b,fraction) for a,b in zip(sections[row],sections[row+1]))
        band=[]
        for column in range(61):
            u=column/60
            a=lerp(opening,TAU-opening,u)
            front=min(u,1-u)
            taper=1-smooth(.248,.311,z)
            ridge=math.sin(a*7.3+z*27)
            fold=.007*ridge*taper*(.66+.34*math.cos(z*11))
            brim=.016*(1-smooth(0,.084,front))*taper
            p=point((width+fold)*math.sin(a),center-(depth+fold)*math.cos(a)-brim,
                    z+.007*ridge*taper)
            band.append((p,pose(p),(u,index/samples),.97+.15*ridge+.045*math.cos(z*43+a*17)))
        cloth.append(band)
    art.rings(cloth,lambda i,j:"Thread" if j in (1,58) and i>3 else
              "SurveySeam" if j in (0,2,57,59) else "Hood",False)
    for column,sign in ((3,1),(57,-1)):
        for row in range(8,31,3):
            marks=[cloth[row][column][0],cloth[row+1][column+2*sign][0],
                   cloth[row+2][column+3*sign][0]]
            stitches=[p+Vector((.003*sign,-.002,0)) for p in marks]
            lock(art,stitches,.0019,.0015,"Thread",pose)

def field_warden_veil(art,point,pose):
    # Broad folds rise from the shoulder and flatten toward the crown.
    sections=[
        (-.147,.164,.117,.038,1.27),(-.104,.151,.126,.033,1.23),
        (-.063,.136,.132,.025,1.18),(-.015,.123,.131,.021,1.16),
        (.025,.116,.129,.019,1.12),(.068,.114,.125,.018,1.10),
        (.113,.116,.123,.018,1.02),(.157,.119,.121,.018,.84),
        (.195,.116,.117,.016,.55),(.228,.106,.110,.012,.24),
        (.253,.090,.094,.014,.044),(.273,.062,.074,.020,.026),
        (.287,.033,.045,.023,.017),(.294,.005,.008,.024,.012),
    ]
    rows=[]
    height=(len(sections)-1)*2
    for row in range(height+1):
        segment=min(row//2,len(sections)-2)
        fraction=row/2-segment
        z,width,radius,center,edge=(lerp(a,b,fraction) for a,b in zip(sections[segment],sections[segment+1]))
        cloth=[]
        drape=1-smooth(-.15,.07,z)
        for index in range(49):
            u=index/48
            a=lerp(edge,TAU-edge,u)
            ripple=.005*math.sin(a*7+z*29)*drape
            sides=abs(math.sin(a))
            drop=.026*drape*sides**3
            flare=.024*drape
            tone=.94+.11*math.cos(a*5+z*24)+.038*math.sin(a*18-z*47)
            p=point((width+ripple+flare)*math.sin(a),center-(radius+ripple)*math.cos(a),z-drop)
            cloth.append((p,pose(p),(u,row/height),tone))
        rows.append(cloth)
    art.rings(rows,lambda i,j:"Thread" if j in (1,46) else "SurveySeam" if j in (0,2,45,47) else "Hood",False)

def plum_caster_hood(art,point,pose):
    # Height, half-width, depth, center and angle of the face opening.
    sections=[
        (-.142,.149,.102,.044,1.39),(-.099,.147,.112,.037,1.41),
        (-.047,.130,.123,.027,1.37),(.003,.116,.128,.024,1.29),
        (.052,.116,.132,.021,1.24),(.102,.119,.130,.020,1.24),
        (.149,.121,.128,.016,1.15),(.190,.123,.122,.014,.87),
        (.218,.110,.111,.016,.61),(.240,.094,.099,.018,.27),
        (.256,.071,.079,.022,.10),(.269,.041,.050,.026,.018),
        (.274,.005,.009,.026,.013),
    ]
    rows=[]
    subdivisions=3
    height=(len(sections)-1)*subdivisions
    for row in range(height+1):
        segment=min(row//subdivisions,len(sections)-2)
        fraction=row/subdivisions-segment
        z,width,depth,center,edge=(lerp(a,b,fraction) for a,b in zip(sections[segment],sections[segment+1]))
        cloth=[]
        for column in range(57):
            u=column/56
            angle=lerp(edge,TAU-edge,u)
            facing=1-smooth(.014,.19,min(angle,TAU-angle)-edge)
            cloth_height=1-smooth(.234,.273,z)
            folds=math.sin(angle*4.2+z*30)*math.sin(math.pi*row/height)
            gather=.011*folds*cloth_height
            brim=(.012+.009*smooth(.122,.220,z))*facing*cloth_height
            p=point((width+gather)*math.sin(angle),center-(depth+gather)*math.cos(angle)-brim,
                    z+.005*math.sin(angle*1.8)*cloth_height)
            shade=.96+.19*folds+.047*math.cos(angle*16-z*44)
            cloth.append((p,pose(p),(u,row/height),shade))
        rows.append(cloth)
    art.rings(rows,lambda i,j:"SurveySeam" if j in (0,55) else
              "Thread" if j in (1,54) else "Hood",False)
    for edge,side in ((0,1),(56,-1)):
        lining=[]
        for index,row in enumerate(rows):
            rim=row[edge][0]
            inset=rim+Vector((side*.009,.020,-.003))
            t=index/height
            lining.append([(rim,pose(rim),(0,t),.91), (inset,pose(inset),(1,t),.65)])
        art.rings(lining,"ScarfStripe",False,side<0)
        # Small tilted stitches on the cloth beside the woven binding.
        for start in range(8,29,3):
            stitches=[rows[start][edge+side*3][0],rows[start+1][edge+side*4][0],
                      rows[start+1][edge+side*5][0]]
            stitches=[p+Vector((-side*.0015,-.0018,.0008)) for p in stitches]
            lock(art,stitches,.0017,.0014,"Thread",pose,.94,density=1)

def corsair_officer_coat(art,neck,chest,depth,waist,spine,identity):
    harbor=identity=="fennel"
    broad_collar=harbor or identity=="mara_river"
    def collar_point(t,a):
        flare=math.sin(t*math.pi*.50)
        back=1-max(0,math.cos(a))
        return Vector(((.075+(.050 if broad_collar else .027)*flare)*math.sin(a),
                       neck.y-(.069+.031*flare)*math.cos(a),
                       neck.z-.056+t*(.107+.039*back)))
    collar=[]
    for i in range(14):
        t=i/13
        row=[]
        for j in range(37):
            a=lerp(.59,TAU-.59,j/36)
            p=collar_point(t,a)
            row.append((p,spine(p),(j/36,t),.90+.15*math.cos(a*4+t*8)))
        collar.append(row)
    art.rings(collar,lambda i,j:"Thread" if i==12 or j in (0,35) else "Trim" if harbor else "Cloth",
              wrapped=False)
    for side in (-1,1):
        lapel=[]
        for i in range(16):
            t=i/15
            row=[]
            for j in range(11):
                u=j/10
                x=side*(chest*(lerp(.89,.43,t)+.19*u))
                z=lerp(neck.z-.073,waist+.031,t)-u*.029
                y=.017-depth*(1.20-.29*abs(x)/chest)-.018*math.sin(u*math.pi)
                p=Vector((x,y,z))
                row.append((p,spine(p),(u,t),.94+.13*math.cos(u*6+t*4)))
            lapel.append(row)
        art.rings(lapel,lambda i,j:"Thread" if j in (0,9) else "Trim" if harbor else "Cloth",
                  wrapped=False,reverse=side>0)
    if identity=="durn":
        river_uniform(art,neck,chest,depth,waist,spine,False)
    elif harbor:
        for side in (-1,1):
            for ripple in range(3):
                points=[collar_point(.37+ripple*.147+.054*math.sin(i*.55),side*lerp(.62,1.61,i/10))
                        +Vector((0,-.005,0)) for i in range(11)]
                lock(art,points,.0024,.0017,"Thread",spine,.98)
    elif identity!="mara_river":
        # Layer the tied cloth so its knot catches the light when he turns.
        for side in (-1,1):
            lock(art,[(.018*side,-depth*1.23,neck.z-.091),
                      (.060*side,-depth*1.20,neck.z-.127),
                      (.082*side,-depth*1.18,neck.z-.208),
                      (.093*side,-depth*1.13,neck.z-.267)],
                 .028,.009,"Trim",spine,.87)

def mara_captains_coat(art, neck, chest, depth, waist, spine, collar_weight):
    """Wind a gold scarf under Mara’s open river coat and fit the laced front."""
    corsair_officer_coat(art,neck,chest,depth,waist,spine,"mara_river")
    cloth = []
    for index in range(24):
        t = index / 23
        row = []
        for column in range(44):
            u = column / 44
            angle = TAU * u
            front = max(0, math.cos(angle - .17))
            fold = .007 * math.sin(t * 16 + 3.2 * angle) * (.42 + .58 * front)
            width = lerp(.054, .087, t) + fold
            radius = lerp(.063, depth * (1.17 + .21 * front), t) + fold
            point = Vector((width * math.sin(angle) + .016 * front * t,
                            lerp(neck.y, .015, t) - radius * math.cos(angle),
                            neck.z + .008 - t * (.057 + .158 * front ** 3) + t * .012 * math.sin(angle * 3)))
            neck_hold = 1 - smooth(.05,.26,t)
            pose = {joint: weight * (1 - neck_hold) for joint, weight in spine(point).items()}
            pose.update({joint: weight * neck_hold for joint, weight in collar_weight(point).items()})
            tone = .88 + .13 * math.sin(t * 16 + 3.2 * angle) + .039 * math.cos(angle * 11)
            row.append((point,pose,(u,t),tone))
        cloth.append(row)
    art.rings(cloth, lambda i,j:"ScarfStripe" if i in (20,22) else "Mantle", reverse=True)

    tail = []
    for index in range(25):
        t = index / 24
        row = []
        for column in range(13):
            u = column / 12
            width = lerp(.076,.115,t) * lerp(1.0,.76,smooth(.70,1,t))
            ripple = math.sin(math.pi * u + t * 6)
            point = Vector((lerp(.053,.168,t) + (u - .5) * width + .019 * math.sin(t*4.1),
                            .012 - depth * (1.26 - .22 * t) - .013 * ripple - .016 * t,
                            lerp(neck.z - .143,waist - .123,t) + smooth(.72,1,t) * .047 * abs(2*u-1)))
            row.append((point,spine(point),(u,t),.88+.16*ripple+.061*math.cos(u*13+t*4)))
        tail.append(row)
    art.rings(tail,lambda i,j:"ScarfStripe" if j in (0,11) or i in (21,23) else "Mantle",False,True)
    for point, _, _, _ in tail[-1][1:-1:2]:
        lock(art,[point,point+Vector((.004,-.003,-.013)),point+Vector((.008,-.001,-.021))],
             .0023,.0018,"Thread",spine)

    shirt = []
    for index in range(15):
        t = index / 14
        row = []
        for column in range(13):
            u = column / 12
            x = lerp(.083,.028,t) * (2*u-1)
            z = lerp(neck.z-.173,waist+.010,t)
            point = Vector((x,.015-depth*(1.13-.16*t)-.006*math.sin(u*math.pi),z))
            row.append((point,spine(point),(u,t),.88+.15*math.cos(u*9+t*3)))
        shirt.append(row)
    art.rings(shirt,lambda i,j:"Leather" if j in (0,11) else "Linen",False,True)
    for index in range(4,13,2):
        high,low=shirt[index],shirt[index+2]
        for left,right in [(1,11),(11,1)]:
            top=high[left][0]+Vector((0,-.011,0))
            bottom=low[right][0]+Vector((0,-.011,0))
            lock(art,[top,top.lerp(bottom,.50)+Vector((0,-.006,0)),bottom],.0048,.0028,"Leather",spine)

    for side in (-1,1):
        for z in [neck.z-.090,neck.z-.204]:
            button=Vector((side*chest*.83,.015-depth*1.06,z))
            ring = [button+Vector((.012*math.sin(a),-.006,.012*math.cos(a))) for a in (TAU*j/14 for j in range(15))]
            lock(art,ring,.004,.003,"Thread",spine,density=1)
            lock(art,[button+Vector((-.007,-.009,-.004)),button+Vector((.008,-.009,.006))],
                 .0036,.003,"Thread",spine)

def noor_observatory_robes(art, neck, chest, depth, waist, spine):
    """Fit the open star mantle over an ivory inset and an astrolabe pendant."""
    def mantle_point(t, a, lift=0):
        front = max(0, math.cos(a))
        fold = (.006+.004*front)*math.sin(t*10.8+a*5.8)*math.sin(math.pi*t)**.46
        width = lerp(.061, chest*1.30, t)+fold+lift
        thickness = lerp(depth*.60, depth*(1.04+.27*front), t)+fold+lift
        z = neck.z+.011 - t*(.139+.061*front) + .012*math.sin(a*2.1)*t
        return Vector((width*math.sin(a), .028-thickness*math.cos(a), z))

    mantle = []
    for row in range(25):
        t = row/24
        panel = []
        opening = lerp(.21, .34, t)
        for column in range(65):
            u = column/64
            a = lerp(opening, TAU-opening, u)
            p = mantle_point(t, a)
            shade = .90+.12*math.sin(t*10.8+a*5.8)+.063*math.cos(a*10.7-t*6.6)
            panel.append((p, spine(p), (u,t), shade))
        mantle.append(panel)
    art.rings(mantle,lambda row, col: "Thread" if row in (22,23) or col in (0,63) else
              "DressBinding" if row==21 or col in (1,62) else "Mantle", False, True)

    for side in (-1, 1):
        columns = [.51,.82,1.17,1.49,1.86]
        rows = [.60,.80,.53,.68,.85]
        constellation = [mantle_point(t, side*a, .007) for a,t in zip(columns,rows)]
        for start, finish in zip(constellation,constellation[1:]):
            for step in range(4):
                left, right = step/4, (step+.55)/4
                lock(art, [start.lerp(finish,left),start.lerp(finish,right)],
                     .00125,.00145,"StarStitch",spine)
        for index, (a,t) in enumerate(zip(columns,rows)):
            across = .043 if index in (1,3) else .029
            vertical = .049 if index in (1,3) else .034
            lock(art, [mantle_point(t,side*(a+offset),.008) for offset in (-across,0,across)],
                 .0019,.0017,"StarStitch",spine)
            lock(art, [mantle_point(t+offset,side*a,.008) for offset in (-vertical,0,vertical)],
                 .0021,.0019,"StarStitch",spine)
        for a,t in [(2.10,.56),(2.37,.72),(2.66,.85),(2.91,.60),(.59,.91),(.96,.68)]:
            lock(art, [mantle_point(t-.012,side*a,.007),mantle_point(t+.012,side*a,.007)],
                 .0022,.0021,"StarStitch",spine)

    def inset_point(t,u):
        width = lerp(.038,.063,math.sin(t*1.94))
        curve = lerp(.64,1.21,smooth(.01,.46,t))-.13*smooth(.64,1.0,t)
        pleat = .004*(1+math.sin(u*math.pi*4))*math.sin(t*math.pi)
        return Vector((width*u, .014-depth*curve+.006*u*u-pleat,
                       lerp(neck.z-.014,waist-.007,t)+.020*abs(u)*(1-t)))

    inset = []
    for row in range(22):
        t = row/21
        section = []
        for col in range(13):
            u = lerp(-1,1,col/12)
            p = inset_point(t,u)
            section.append((p,spine(p),(col/12,t),.89+.13*math.cos(u*math.pi*3)))
        inset.append(section)
    art.rings(inset,lambda row,col: "DressBinding" if col in (0,11) else "Linen",False)

    for side in (-1,1):
        cord = [inset_point(t,side*lerp(.90,.27,t/.41))+Vector((0,-.011,0))
                for t in (.04,.13,.22,.32,.41)]
        lock(art,cord,.0032,.0028,"AstrolabeBrass",spine)

    pendant = inset_point(.435,0)+Vector((0,-.017,0))
    for radius, lift, finish in [(.043,.0,"AstrolabeBrass"),(.032,.005,"Thread")]:
        rim = [pendant+Vector((radius*math.sin(a),-lift,radius*math.cos(a)))
               for a in (i*TAU/28 for i in range(29))]
        lock(art,rim,.0042,.0034,finish,spine,density=1)
    for index in range(8):
        a = TAU*index/8
        ray = Vector((math.sin(a),0,math.cos(a)))
        lock(art,[pendant+ray*.015+Vector((0,-.009,0)),pendant+ray*.043],
             .0038,.0030,"AstrolabeBrass",spine)
    gem = pendant+Vector((0,-.009,0))
    rows = []
    for radius, profile in [(0.0,-.009),(.013,-.008),(.021,-.004),(.021,.001),(.014,.004)]:
        ring = []
        for index in range(16):
            a = index*TAU/16
            p = gem+Vector((radius*math.sin(a),profile,radius*math.cos(a)))
            ring.append((p,spine(p),(index/16,radius/.021),.83+.21*math.sin(a+.7)**2))
        rows.append(ring)
    art.rings(rows,"StarGlass",reverse=True)
    tip = pendant+Vector((0,.001,-.057))
    lock(art,[pendant+Vector((0,0,-.038)),tip],.0032,.0028,"Thread",spine)
    tube(art,[(tip+Vector((0,0,z)),rx,ry) for z,rx,ry in
               [(-.015,.001,.001),(-.008,.005,.004),(.001,.009,.007),(.009,.001,.001)]],
         "AstrolabeBrass",spine,sides=10)


def vela_lightkeeper_clothes(art, neck, chest, depth, waist, spine):
    """Set the keeper’s lighthouse medallion on the embroidered cape collar."""
    mantle=[]
    for index in range(23):
        t=index/22
        row=[]
        for column in range(61):
            u=column/60
            angle=TAU*u
            front=max(0.0,math.cos(angle-.25))
            fold=(.006+.007*front)*math.sin(t*14.6+angle*5.57)*math.sin(math.pi*t)**.6
            width=lerp(.072,chest*1.34,t)
            radius=lerp(.076,depth*(1.23+.27*front),t)
            neckline=.056*max(0.0,math.cos(angle+.08))**5*(1-t)**2
            point=Vector(((width+fold)*math.sin(angle),
                          .016-(radius+fold)*math.cos(angle),
                          neck.z+.019-t*(.087+.119*front)+.015*math.sin(angle+1.2)*t-neckline))
            tone=.91+.12*math.sin(t*14.6+angle*5.57)+.052*math.cos(angle*18.7-t*8)
            row.append((point,spine(point),(u,t),tone))
        mantle.append(row)
    art.rings(mantle,lambda i,j:"Thread" if i in (19,21) else "SurveySeam" if i==20 else "Mantle",reverse=True)

    for first,limit in [(3,16),(47,59)]:
        curls=[]
        for index in range(first,limit+1):
            point=mantle[17+(index%3)][index][0]+Vector((0,-.004,.004))
            curls.append(point)
        lock(art,curls,.0031,.0021,"Thread",spine,density=2)
        for index in range(1,len(curls)-1,2):
            p=curls[index]
            lock(art,[p+Vector((-.011,0,-.006)),p,p+Vector((.007,-.003,.014))],
                 .0025,.0018,"Thread",spine)
    cells=[]
    for index in range(19):
        t=index/18
        center=Vector((lerp(.057,-.117,t),-depth*(1.37-.39*t),lerp(neck.z-.174,waist-.023,t)))
        row=[]
        for column in range(7):
            u=column/6
            p=center+Vector((.042*(u-.5),-.003*math.sin(math.pi*u),.014*(u-.5)))
            row.append((p,spine(p),(u,t),.84+.16*math.sin(math.pi*u)))
        cells.append(row)
    art.rings(cells,lambda i,j:"Thread" if j in (0,5) else "Leather",wrapped=False)

    medallion=Vector((.068,-depth*1.52,neck.z-.171))
    rows=[]
    for width,lift in [(.001,.010),(.042,.012),(.046,.008),(.053,.006),(.054,.0)]:
        row=[]
        for index in range(36):
            angle=TAU*index/36
            p=medallion+Vector((width*math.sin(angle),-lift,width*math.cos(angle)))
            row.append((p,spine(p),(index/36,width/.054),.91+.14*math.cos(angle*5)))
        rows.append(row)
    art.rings(rows,lambda i,j:"MedallionIvory" if i==0 else "Leather" if i==1 else "Thread")
    for index in range(10):
        angle=TAU*index/10
        start=Vector((math.sin(angle),0,math.cos(angle)))
        lock(art,[medallion+start*.046+Vector((0,-.010,0)),medallion+start*.052+Vector((0,-.007,0))],
             .0025,.0020,"MedallionIvory",spine,density=1)
    tower=medallion+Vector((0,-.017,0))
    tube(art,[(tower+Vector((0,0,z)),x,y) for z,x,y in
               [(-.031,.018,.006),(-.024,.015,.009),(.014,.010,.007),(.021,.019,.007),
                (.027,.017,.006),(.034,.005,.005),(.039,.002,.002)]],
         lambda i,j:"SeaGlass" if i==3 else "MedallionIvory" if i in (0,4) else "Thread",spine,sides=16)
    for ray in [-1,1]:
        lock(art,[tower+Vector((.018*ray,-.004,.022)),tower+Vector((.038*ray,-.003,.026))],
             .0027,.0021,"Linen",spine)
        rod=[tower+Vector((.017*ray,-.002,-.045)),
             Vector((.051+.026*ray,-depth*1.43,neck.z-.281)),
             Vector((.046+.031*ray,-depth*1.22,waist+.044))]
        lock(art,rod,.007,.006,"Thread",spine,density=7)
        tip=rod[-1]+Vector((0,-.003,-.025))
        tube(art,[(tip+Vector((0,0,z)),w,d) for z,w,d in
                   [(-.024,.014,.008),(-.022,.017,.010),(.017,.010,.008),(.025,.007,.006)]],
             lambda i,j:"Thread" if i==2 else "SurveySeam",spine,sides=16)


def hale_furnace_clothes(art, neck, chest, depth, waist, spine):
    """Lay the quilted waistcoat, open linen neck and wrapped blue work cloth."""
    section=[]
    for row in range(24):
        t=row/23
        fabric=[]
        for column in range(65):
            u=column/64
            a=lerp(.34,TAU-.34,u)
            seam=math.sin(a*14.0+t*2)
            taper=1.10-.15*math.sin(t*2.9)
            fold=.008*seam*math.sin(math.pi*t)**.65
            contour=1.18+.12*math.sin(t*2.73)+.018*math.cos(a*4)
            p=Vector(((chest*taper+fold)*math.sin(a),.019-(depth*contour+fold)*math.cos(a),
                      lerp(neck.z-.060,waist-.029,t)+.046*math.sin(a)**2*(1-t)))
            dye=.85+.15*math.cos(seam*2.4)+.05*math.sin(a*3.13+t*17.2)
            fabric.append((p,spine(p),(u,t),dye))
        section.append(fabric)
    art.rings(section,lambda row,col:"DustSeam" if row in (1,21) or col in (1,62) else
              "SurveySeam" if row==22 or col in (0,63) else "Quilt",False,True)
    for column in range(5,60,6):
        path=[section[index][column][0]+Vector(((column-32)*.00016,-.004,0)) for index in range(4,21)]
        lock(art,path,.0028,.0021,"DustSeam",spine,density=1)

    for side in [-1,1]:
        collar=[]
        for row in range(15):
            t=row/14
            panel=[]
            for column in range(10):
                u=column/9
                p=Vector((side*lerp(.044,.092,t)-side*u*lerp(.081,.030,t),
                          .012-depth*lerp(.57,1.18,t)-.008*math.sin(u*math.pi),
                          lerp(neck.z+.020,neck.z-.204,t)-.026*u*(1-t)))
                panel.append((p,spine(p),(u,t),.84+.16*math.sin(u*4.2+t*11)))
            collar.append(panel)
        art.rings(collar,lambda row,col:"LinenSeam" if col in (0,8) else "Linen",False,side<0)
    for index in range(4):
        z=neck.z-.139-.022*index
        direction=(-1)**index
        lace=[Vector((direction*.041,-.154,z)),Vector((0,-.163,z-.007)),
              Vector((-direction*.040,-.158,z-.014))]
        lock(art,lace,.0035,.0027,"Leather",spine)

    scarf=[]
    for row in range(25):
        t=row/24
        panel=[]
        for column in range(13):
            u=column/12-.5
            fold=.010*math.sin(u*TAU*2.3+t*7.9)*math.sin(math.pi*t)**.47
            z=lerp(neck.z-.070,waist+.046,t)+u*lerp(.102,.084,t)+fold
            x=chest*lerp(-.94,.87,t)+.014*math.sin(math.pi*t)+.035*u
            y=-depth*(.90+.43*math.sin(math.pi*t)**.78)+.22*depth*math.cos(2*TAU*t)
            p=Vector((x,y-fold-.030,z))
            panel.append((p,spine(p),(column/12,t),.92+.17*math.sin(u*10.5+t*8.4)))
        scarf.append(panel)
    art.rings(scarf,lambda row,col:"ScarfStripe" if col in (0,1,10,11) else "Mantle",False,True)
    knot=scarf[-2][6][0]+Vector((0,-.017,-.006))
    tube(art,[(knot+Vector((0,0,z)),w,d) for z,w,d in
              [(-.023,.014,.010),(-.017,.022,.017),(.005,.023,.019),(.017,.010,.011)]],
         lambda row,col:"ScarfStripe" if row==1 else "Mantle",spine,sides=17)
    for index in [-1,1]:
        ribbon=[]
        for row in range(12):
            t=row/11
            center=knot+Vector((index*t*.036,-.006+.015*math.sin(t*4+index),-.094*t))
            strip=[]
            for column in range(7):
                u=column/6-.5
                p=center+Vector((.056*u,.012*math.cos(8*u+t*9),.017*u*index*t))
                strip.append((p,spine(p),(u+.5,t),.87+.13*math.sin(t*6+u*4)))
            ribbon.append(strip)
        art.rings(ribbon,lambda row,col:"ScarfStripe" if col in (0,5) else "Mantle",False,True)

    strap=[]
    for row in range(27):
        t=row/26
        panel=[]
        for column in range(11):
            u=column/10-.5
            x=chest*lerp(.68,-.36,t)+u*.059
            y=-depth*(.92+.51*math.sin(math.pi*t)**.70)-.016-.009*math.cos(u*math.pi)
            z=lerp(neck.z-.021,waist-.029,t)-.021*u
            p=Vector((x,y,z))
            panel.append((p,spine(p),(u+.5,t),.81+.17*math.cos(u*10.5+t*14)))
        strap.append(panel)
    art.rings(strap,lambda row,col:"SurveySeam" if col in (0,9) else "Leather",False,True)
    for row in [8,17]:
        buckle=strap[row][5][0]+Vector((0,-.009,0))
        loop=[buckle+Vector((.030*math.sin(a),0,.025*math.cos(a))) for a in
              (TAU*index/20 for index in range(21))]
        lock(art,loop,.0047,.0032,"Thread",spine,density=1)
        lock(art,[buckle+Vector((-.016,0,-.009)),buckle+Vector((.013,-.005,.017))],
             .0036,.0028,"Thread",spine)


    handle = Vector((-.118,.192,neck.z-.013))
    foot = Vector((.107,.178,waist-.067))
    tube_segment_profile=[(0,.012,.012),(.12,.016,.014),(.75,.014,.014),(1,.013,.011)]
    tube(art,tube_segment(foot,handle,tube_segment_profile),"Leather",spine,plane="x",sides=12)
    head = handle+Vector((-.010,.002,.014))
    lock(art,[head+Vector((-.097,0,-.017)),head+Vector((-.048,0,.008)),head,
              head+Vector((.048,.001,-.019)),head+Vector((.088,.002,-.063))],
         .027,.015,"Steel",spine)
    tube(art,[(head+Vector((0,0,z)),w,d) for z,w,d in
              [(-.028,.013,.013),(-.022,.017,.017),(.006,.019,.016),(.012,.015,.013)]],
         "Thread",spine,sides=12)


def dax_quay_clothes(art, neck, chest, depth, waist, spine):
    """Fit Dax’s work coat, broad weather scarf, cargo strap and hemp line."""
    corsair_officer_coat(art, neck, chest, depth, waist, spine, "mara_river")
    scarf = []
    for index in range(22):
        t = index / 21
        row = []
        for column in range(48):
            u = column / 48
            angle = TAU*u
            front = max(0.0, math.cos(angle+.14))
            sweep = (.005 + .011*front)*math.sin(t*18.1+angle*2.81)
            width = lerp(chest*.62, chest*1.14, t)
            roundness = lerp(.131, depth*(1.31+.22*front), t)
            z = neck.z-.047-t*(.057+.123*front**2)+sweep+.022*math.sin(angle)*t
            point = Vector((width*math.sin(angle)+.014*t*front,
                            .016-(roundness+sweep)*math.cos(angle),z))
            tone=.91+.10*math.sin(t*18.1+angle*2.81)+.056*math.cos(angle*5.3+t*4)
            row.append((point,spine(point),(u,t),tone))
        scarf.append(row)
    art.rings(scarf,lambda i,j:"ScarfStripe" if i in (2,18,20) else "Mantle",reverse=True)

    linen=[]
    for index in range(14):
        t=index/13
        row=[]
        for column in range(11):
            u=column/10
            x=lerp(.051,.026,t)*(2*u-1)
            z=lerp(neck.z-.022,waist+.007,t)
            y=lerp(-.083,-depth*.94,t)-.012*math.sin(u*math.pi)
            point=Vector((x,y,z))
            row.append((point,spine(point),(u,t),.95+.12*math.sin(u*11+t*3.7)))
        linen.append(row)
    art.rings(linen,lambda i,j:"Trim" if j in (0,9) else "Linen",False,True)

    harness=[]
    for index in range(27):
        t=index/26
        row=[]
        for column in range(9):
            u=column/8
            z=lerp(neck.z-.061,waist-.037,t)-.019*(u-.5)
            x=lerp(-chest*.65,chest*.49,t)+.057*(u-.5)
            front=depth*(.96+.65*math.sin(math.pi*t)**.73)
            point=Vector((x,.013-front-.006*math.cos((u-.5)*math.pi),z))
            row.append((point,spine(point),(u,t),.93+.12*math.cos(u*6+t*2.4)))
        harness.append(row)
    art.rings(harness,lambda i,j:"SurveySeam" if j in (0,7) else "Leather",False,True)
    for ring in [7,17]:
        buckle=harness[ring][4][0]+Vector((0,-.012,0))
        corners=[buckle+Vector((x,0,z)) for x,z in [(-.027,.015),(.014,.035),(.030,-.013),(-.011,-.031)]]
        lock(art,[*corners,corners[0]],.005,.0042,"Thread",spine,density=4)
        lock(art,[buckle+Vector((-.022,-.004,-.012)),buckle+Vector((.024,-.004,.012))],
             .0037,.0032,"Thread",spine,density=7)

    rope = [
        Vector((-chest*.76,.096,neck.z-.088)),
        Vector((-chest*.91,.010,neck.z-.077)),
        Vector((-chest*.97,-.101,neck.z-.118)),
        Vector((-chest*.91,-depth*1.18,neck.z-.222)),
        Vector((-chest*.76,-depth*1.05,waist-.026)),
        Vector((-chest*.68,-depth*.95,waist-.061)),
    ]
    for offset in [0,.024]:
        run = curve([p+Vector((offset,offset*.13,0)) for p in rope],9)
        lock(art,run,.0107,.0100,"Linen",spine,brightness=.91,density=1)
        for strand in range(2):
            ridge=[]
            for index,p in enumerate(run):
                previous=max(0,index-1)
                next_index=min(len(run)-1,index+1)
                tangent=(run[next_index]-run[previous]).normalized()
                around=tangent.cross(Vector((1,0,0))).normalized()
                turn=index*.95+strand*math.pi
                ridge.append(p+(around*math.cos(turn)+tangent.cross(around)*math.sin(turn))*.0088)
            lock(art,ridge,.0021,.0019,"SurveySeam",spine,.99,density=1)
    knot=rope[3]+Vector((.013,-.012,.019))
    for index in range(3):
        loop=[knot+Vector((.018*math.cos(a)+index*.007,-.006*math.sin(a),.023*math.sin(a)))
              for a in (TAU*j/16 for j in range(17))]
        lock(art,loop,.0044,.004,"Linen",spine,density=1)


def silas_watch_coat(art, neck, chest, depth, waist, torso, spine, collar_weight):
    """Fold back the watch coat’s high collar and fasten Silas’s blue scarf."""
    collar=[]
    for index in range(11):
        t=index/10
        row=[]
        for column in range(49):
            u=column/48
            angle=lerp(.65,TAU-.65,u)
            flare=abs(math.sin(angle))*.036
            point=Vector((lerp(.070,.092+flare,t)*math.sin(angle),
                          neck.y-lerp(.069,.080+flare*.36,t)*math.cos(angle),
                          neck.z-.041+t*(.138-.066*max(0,math.cos(angle)))))
            dye=.88+.12*t+.068*math.cos(u*TAU*5-t*6)
            row.append((point,collar_weight(point),(u,t),dye))
        collar.append(row)
    art.rings(collar,lambda i,j:"WarmPiping" if i==9 or j in (0,47) else "CoatFacing",False)

    def front(x,z,relief=.010):
        return Vector((x,bodice_front_y(torso,x,z,neck.y-.072)-relief,z))
    for side in (-1,1):
        lapel=[]
        for i in range(17):
            t=i/16
            z=lerp(neck.z-.042,waist-.027,t)
            x=side*lerp(chest*.72,.013,t)
            width=.020+.031*math.sin(math.pi*t)**.63
            row=[]
            for j in range(13):
                u=j/12
                p=front(x+side*width*(u-.37),z+.025*(1-t)*(u-.5),.019+.007*math.sin(u*math.pi))
                dye=.86+.13*math.sin(u*math.pi)+.029*math.cos((t-u)*TAU*7)
                row.append((p,spine(p),(u,t),dye))
            lapel.append(row)
        art.rings(lapel,lambda i,j:"WarmPiping" if j in (0,11) else "CoatFacing",False,side<0)
        for i in (4,8,12):
            pin=lapel[i][8][0]+Vector((0,-.006,0))
            diamond=[pin+Vector((x,-.002,z)) for x,z in [(0,.009),(.009,0),(0,-.009),(-.009,0),(0,.009)]]
            lock(art,diamond,.0025,.0022,"BurnishedBrass",spine,density=1)

    kerchief=[]
    for index in range(21):
        t=index/20
        row=[]
        for column in range(52):
            u=column/52
            angle=u*TAU
            fold=.006*math.cos(t*TAU*3+angle*3)
            dip=max(0,math.cos(angle-.31))
            point=Vector(((lerp(.063,chest*.64,t)+fold)*math.sin(angle)+.021*t,
                          lerp(neck.y,.010,t)-(lerp(.068,depth*1.15,t)+fold)*math.cos(angle),
                          neck.z+.031-t*(.064+.101*dip**2.2)+.018*t*math.sin(angle)))
            row.append((point,spine(point),(u,t),.94+.13*math.cos(t*TAU*3+angle*3)))
        kerchief.append(row)
    art.rings(kerchief,lambda i,j:"ScarfStripe" if i in (1,18) else "Mantle",reverse=True)

    falling=[]
    for index in range(23):
        t=index/22
        row=[]
        for j in range(17):
            u=j/16
            x=lerp(chest*.48,chest*.57,t)+(u-.5)*lerp(.066,.102,t)+.012*math.sin(2*math.pi*t)
            z=lerp(neck.z-.124,waist+.005,t)+.023*u*t
            relief=.030+.009*math.cos(u*TAU*2+t*2.8)*math.sin(math.pi*t*.74)
            p=front(x,z,relief)
            row.append((p,spine(p),(u,t),.93+.14*math.cos(u*TAU*2+t*2.8)))
        falling.append(row)
    art.rings(falling,lambda i,j:"ScarfStripe" if i==21 or j==15 else "Mantle",False,True)

    center=falling[4][7][0]+Vector((0,-.009,.005))
    brooch=[center+Vector((x,-.004,z)) for x,z in [(0,.025),(.027,0),(0,-.025),(-.027,0),(0,.025)]]
    lock(art,brooch,.0042,.003,"BurnishedBrass",spine,density=1)
    for corner in brooch[:-1]:
        lock(art,[center+Vector((0,-.010,0)),corner],.0027,.0021,"Thread",spine,density=1)
    toggle=brooch[2]+Vector((.004,0,-.037))
    lock(art,[brooch[2],toggle],.0034,.0026,"BurnishedBrass",spine)
    tube(art,[(toggle+Vector((0,0,z)),w,w*.65) for z,w in [(-.013,.003),(-.009,.008),(.009,.005),(.015,.003)]],
         "Thread",spine,sides=10)

    strap=[]
    for i in range(22):
        t=i/21
        x=lerp(-.72,.72,t)*chest
        z=lerp(neck.z-.107,waist-.032,t)
        row=[]
        for j in range(11):
            u=j/10
            p=front(x+(u-.5)*.044,z,.016+.003*math.sin(u*math.pi))
            row.append((p,spine(p),(u,t),.84+.14*math.sin(u*math.pi)+.04*math.cos(t*TAU*4)))
        strap.append(row)
    art.rings(strap,lambda i,j:"WarmPiping" if j in (0,9) else "Leather",False,True)
    buckle=strap[13][5][0]+Vector((0,-.006,0))
    ring=[buckle+Vector((a,-.002,b)) for a,b in [(-.023,-.022),(.023,-.022),(.023,.022),(-.023,.022),(-.023,-.022)]]
    lock(art,ring,.0038,.0033,"BurnishedBrass",spine,density=1)


def yuna_palace_jacket(art, neck, chest, waist, torso, spine, collar_weight):
    """Fit the asymmetric brocade yoke over the ivory dress and shoulder harness."""
    def front(x,z,relief):
        return Vector((x,bodice_front_y(torso,x,z,neck.y-.056)-relief,z))

    collar=[]
    for index in range(9):
        t=index/8
        row=[]
        for column in range(35):
            u=column/34
            angle=lerp(.46,TAU-.46,u)
            point=Vector((lerp(.074,.054,t)*math.sin(angle),neck.y-.062*math.cos(angle),
                          neck.z-.038+t*(.100-.029*math.cos(angle))))
            row.append((point,collar_weight(point),(u,t),.90+.11*math.sin(angle*5)))
        collar.append(row)
    art.rings(collar,lambda i,j:"Linen" if i==7 else "PalaceGold" if i==6 or j in (0,33) else "Mantle",False)

    for side in (-1,1):
        yoke=[]
        inset=[]
        for index in range(18):
            t=index/17
            top=neck.z-.043-.040*(side>0)
            z=lerp(top,waist+.059 if side<0 else waist+.15,t)
            edge=chest*lerp(.90,.39,t)
            overlap=side*lerp(.038,.022,t)+.025*t
            panel=[]
            lining=[]
            for j in range(21):
                u=j/20
                x=lerp(overlap,side*edge,u)
                fold=.003*math.sin(u*TAU*2+t*3)*math.sin(math.pi*t)
                p=front(x,z+u*.031*(1-t),.014+fold)
                pigment=.88+.15*math.sin(u*math.pi)+.059*math.cos((u+t)*TAU*5)*math.cos((u-t)*TAU*4)
                panel.append((p,spine(p),(u,t),pigment))
                p=front(lerp(side*edge*.73,side*edge*1.05,u),z-.011,.010)
                lining.append((p,spine(p),(u,t),.94+.135*math.cos(u*TAU*2+t)))
            yoke.append(panel);inset.append(lining)
        art.rings(inset,lambda i,j:"PalaceGold" if j in (0,19) else "Linen",False,side<0)
        art.rings(yoke,lambda i,j:"PalaceGold" if j in (0,19) else "ScarfStripe" if j in (1,18) else "Mantle",False,side<0)
        strap=[]
        for i in range(21):
            t=i/20
            x=side*chest*lerp(.82,.56,t)
            z=lerp(neck.z-.069,waist-.032,t)
            points=[front(x+.008*(j-2),z,.021+.008*math.sin(math.pi*t)) for j in range(5)]
            strap.append([(p,spine(p),(j/4,t),.92+.12*math.sin(t*12)) for j,p in enumerate(points)])
        art.rings(strap,lambda i,j:"SurveySeam" if j in (0,3) else "Leather",False,True)
        for index in (5,9,13,17):
            center=strap[index][2][0]+Vector((0,-.005,0))
            buckle=[center+Vector((x,-.002,z)) for x,z in
                    [(-.017,-.010),(-.018,.010),(0,.016),(.018,.010),(.017,-.010),(0,-.015),(-.017,-.010)]]
            lock(art,buckle,.0026,.0025,"PalaceGold",spine,density=1)

    for index in range(2):
        z=neck.z-.091-.035*index
        center=front(.006,z,.034)
        for side in (-1,1):
            knot=[center+Vector((side*x,-extra,dz)) for x,extra,dz in
                  [(0,0,0),(.016,.005,.012),(.039,.002,.006),(.028,.003,-.006),(0,.002,0)]]
            lock(art,knot,.004,.003,"PalaceGold",spine)
        tube(art,[(center+Vector((0,-.007,dz)),.006,.004) for dz in (-.008,0,.008)],
             "Thread",spine,sides=11)


def yuna_palace_sleeve(art, shoulder, elbow, radius, sleeve, side):
    def stitch(t,angle,relief):
        center=shoulder.lerp(elbow,t)
        width=radius*(1.018-.31*t)+relief
        return center+Vector((0,width*math.cos(angle),width*math.sin(angle)))

    band=[]
    for index in range(8):
        t=lerp(.045,.34,index/7)
        points=[stitch(t,lerp(.24,4.19,j/26),.007) for j in range(27)]
        band.append([(p,sleeve(p),(j/26,index/7),.94+.085*math.cos(j*.37)) for j,p in enumerate(points)])
    art.rings(band,lambda i,j:"PalaceGold" if i in (0,6) or j in (0,25) else "Linen",False,side=="l")
    for index in range(7):
        angle=lerp(.50,3.96,index/6)
        design=[stitch(t,angle+shift,.010) for t,shift in
                [(.072,0),(.170,-.23),(.298,0),(.166,.23),(.072,0)]]
        lock(art,design,.0027,.0022,"PalaceGold",sleeve,density=1)


def nell_courier_coat(art, neck, chest, depth, waist, spine, collar_weight, torso):
    """Fit the raised collar, folded blue scarf and courier harness from Nell's portrait."""
    collar = []
    for index in range(10):
        lift = index / 9
        row = []
        for column in range(39):
            u = column / 38
            angle = lerp(.65, TAU - .65, u)
            point = Vector((lerp(.072,.093,lift)*math.sin(angle),
                            neck.y-lerp(.064,.073,lift)*math.cos(angle),
                            neck.z-.044 + lift*(.119-.027*math.cos(angle))))
            row.append((point,collar_weight(point),(u,lift),.86+.13*lift+.057*math.cos(angle*5)))
        collar.append(row)
    art.rings(collar,lambda i,j:"SurveySeam" if i==8 or j in (0,37) else "Cloth",False)

    scarf = []
    for index in range(21):
        t = index / 20
        row = []
        for column in range(44):
            u = column / 44
            angle = u*TAU
            front = max(0,math.cos(angle-.08))
            fold = .006*math.cos(16*t+angle*3.1)
            width = lerp(.071,chest*.77,t)+fold
            span = lerp(.072,depth*1.35,t)+fold
            point = Vector((width*math.sin(angle)+.011*t*front,
                            lerp(neck.y,.019,t)-span*math.cos(angle),
                            neck.z+.002-t*(.044+.137*front**2.6)+.012*t*math.sin(angle*2)))
            row.append((point,spine(point),(u,t),.88+.13*math.cos(16*t+angle*3.1)))
        scarf.append(row)
    art.rings(scarf,lambda i,j:"ScarfStripe" if i in (1,18) else "Mantle",reverse=True)

    def at_front(x,z,relief=0):
        for (lower,width_a,span_a),(upper,width_b,span_b) in zip(torso,torso[1:]):
            if z<=upper[2]:
                t=max(0,(z-lower[2])/(upper[2]-lower[2]))
                width=lerp(width_a,width_b,t)
                curve=math.sqrt(max(.15,1-(x/width)**2))
                y=lerp(lower[1],upper[1],t)-lerp(span_a,span_b,t)*curve
                return Vector((x,y-relief,z))
        return Vector((x,neck.y-.055-relief,z))

    throat = []
    for index in range(16):
        t = index / 15
        row = []
        for column in range(13):
            u = column / 12
            x=(2*u-1)*lerp(.062,.010,t)
            point=at_front(x,neck.z-.148-.142*t,.008+.003*math.sin(u*math.pi))
            row.append((point,spine(point),(u,t),.85+.18*math.sin(u*math.pi)))
        throat.append(row)
    art.rings(throat,lambda i,j:"Leather" if j in (0,11) else "Linen",False,True)
    for upper,lower in [(4,7),(7,10)]:
        for start,end in [(2,10),(10,2)]:
            a=throat[upper][start][0]+Vector((0,-.006,0))
            b=throat[lower][end][0]+Vector((0,-.006,0))
            lock(art,[a,a.lerp(b,.5)+Vector((0,-.004,0)),b],.0036,.0028,"Leather",spine)

    for side in (-1,1):
        strap=[]
        for index in range(21):
            t=index/20
            z=lerp(neck.z-.091,waist-.060,t)
            row=[]
            for column in range(7):
                u=column/6
                x=side*(chest*lerp(.72,.87,t)+(u-.5)*.033)
                point=at_front(x,z+.014*(u-.5),.012+.003*math.sin(u*math.pi))
                row.append((point,spine(point),(u,t),.82+.18*math.sin(u*math.pi)))
            strap.append(row)
        art.rings(strap,lambda i,j:"SurveySeam" if j in (0,5) else "Leather",False,side>0)
        center=strap[8 if side>0 else 10][3][0]+Vector((0,-.010,0))
        square=[center+Vector((x,0,z)) for x,z in [(-.025,-.020),(.023,-.016),(.020,.023),(-.028,.019),(-.025,-.020)]]
        lock(art,square,.0047,.0038,"Thread",spine,density=1)
        lock(art,[center+Vector((-.022,-.002,.003)),center+Vector((.021,-.002,.003))],.0037,.0033,"Thread",spine)

    waymark=at_front(-chest*.77,neck.z-.128,.032)
    ring=[waymark+Vector((.020*math.sin(a),0,.025*math.cos(a))) for a in (i*TAU/16 for i in range(17))]
    lock(art,ring,.004,.003,"Thread",spine,density=1)
    rays=[waymark+Vector((radius*math.sin(a),-.002,radius*math.cos(a)))
          for i in range(17) for a,radius in [(i*TAU/16,.032 if i%2==0 else .014)]]
    lock(art,rays,.0036,.0026,"Thread",spine,density=1)


def jory_courier_coat(art, neck, chest, depth, waist, spine, collar_weight):
    """Fold an open riding collar over the neck cloth and attach the dispatch strap."""
    collar = []
    for index in range(7):
        lift = index / 6
        row = []
        for column in range(37):
            share = column / 36
            angle = lerp(.61, TAU - .61, share)
            width = lerp(.071, .102, lift)
            radius = lerp(.071, .088, lift)
            point = Vector((width * math.sin(angle), neck.y - radius * math.cos(angle),
                            neck.z - .041 + lift * (.112 - .024 * math.cos(angle))))
            row.append((point, collar_weight(point), (share, lift), .90 + .13 * lift + .04 * math.cos(angle * 3)))
        collar.append(row)
    art.rings(collar, lambda i, j: "Thread" if i == 5 or j in (0, 35) else "Cloth", False)
    for side in (-1, 1):
        row_set = []
        for t in (i / 12 for i in range(13)):
            curve = math.sin(t * math.pi)
            center = lerp(.073, .042, t) + .060 * curve
            row = []
            for column in range(7):
                u = column / 6
                x = side * (center + (u - .5) * (.044 - .034 * t))
                y = -.073 - .080 * smooth(0, .75, t) - .012 * math.sin(u * math.pi)
                z = neck.z + .026 - .240 * t - .016 * u * curve
                point = Vector((x, y, z))
                row.append((point, spine(point), (u, t), .87 + .16 * math.sin(u * math.pi)))
            row_set.append(row)
        art.rings(row_set, lambda i, j: "Thread" if j == 0 else "Cloth", False, side < 0)
    tube(art, [((0,neck.y+offset,neck.z+height),width,radius)
               for offset,height,width,radius in [(0,-.038,.058,.078),(-.003,-.025,.067,.077),
                (.002,-.008,.063,.064),(0,.013,.057,.058),(.003,.024,.054,.053)]],
         "Trim", collar_weight, sides=28, fold=.004)
    knot = Vector((-.017, -.151, neck.z - .085))
    folds = []
    for index in range(11):
        t = index / 10
        row = []
        for column in range(13):
            u = column / 12
            width = lerp(.104, .049, t)
            x = lerp(0, knot.x, t) + (u - .5) * width
            y = lerp(neck.y - .074, knot.y - .012, t) - .012 * math.sin(u * math.pi) * math.sin(t * math.pi)
            z = neck.z - .015 - .069 * t + .013 * math.cos(u * math.pi) * (1 - t)
            point = Vector((x, y, z))
            row.append((point, spine(point), (u, t), .91 + .14 * math.sin(u * TAU * 1.1 + t * 2.4)))
        folds.append(row)
    art.rings(folds, "Trim", False)
    tube(art, [(knot + Vector((0, y, z)), width, depth_value)
               for z,y,width,depth_value in [(-.053,.012,.019,.011),(-.031,.001,.035,.022),
                (-.008,-.010,.045,.028),(.016,-.012,.034,.025),(.041,0,.022,.017)]],
         "Trim", spine, sides=18, fold=.003)
    for side, length in [(-1, .171), (1, .130)]:
        tail = []
        for t in (i / 12 for i in range(13)):
            row = []
            for column in range(9):
                u = column / 8
                x = knot.x + side * (.024 + .043 * t) + (u - .5) * lerp(.063, .037, t)
                y = knot.y - .014 - .025 * math.sin(t * math.pi) + .014 * math.cos(u * TAU + t * 2.3)
                z = knot.z - .018 - length * t - .029 * u * t ** 6
                point = Vector((x, y, z))
                row.append((point, spine(point), (u,t), .88 + .16 * math.cos(u * TAU * 1.55 + t)))
            tail.append(row)
        art.rings(tail, "Trim", False, side < 0)
    straps = []
    for t in (i / 19 for i in range(20)):
        row = []
        for column in range(7):
            u = column / 6
            x = chest * lerp(.85, -.52, t) + (u - .5) * .044
            y = -.082 - depth * .108 - .060 * math.sin(t * math.pi * .81) - .005 * math.sin(u * math.pi)
            z = lerp(neck.z-.026, waist-.014, t) + (u - .5) * .018
            point = Vector((x, y, z))
            row.append((point, spine(point), (u,t), .77 + .19 * math.sin(u * math.pi)))
        straps.append(row)
    art.rings(straps, lambda i, j: "Thread" if j in (0, 5) else "Leather", False)
    buckle_center = straps[7][3][0] + Vector((0,-.009,0))
    a, b, c, d = [buckle_center + Vector((x,0,z)) for x,z in [(-.036,.013),(.021,.028),(.036,-.013),(-.021,-.028)]]
    for start, end in [(a,b), (b,c), (c,d), (d,a)]:
        lock(art, [start, end], .0052, .0044, "Thread", spine)
    lock(art, [(a+d)*.5, (b+c)*.5], .0049, .0041, "Thread", spine)


def rhea_officer_jacket(art, neck, chest, depth, waist, torso, spine, collar_weight):
    """Fit pressed silver over embroidered court blue and an ivory shoulder mantle."""
    outline=[(waist-.034,.74,.94),(waist-.016,.82,1.04),(waist+.018,.86,1.09),
             (lerp(waist,neck.z,.38),.94,1.14),(neck.z-.145,1.04,1.24),
             (neck.z-.105,1.00,1.18),(neck.z-.076,.82,.95),(neck.z-.060,.67,.82)]

    def plate(z,angle,relief=0):
        width,reach=plate_dimensions(outline,z)
        front=max(0,math.cos(angle))
        ridge=.005*front**12*math.sin(math.pi*smooth(waist,neck.z-.080,z))
        return Vector(((chest*width+relief)*math.sin(angle),
                       .018-(reach*depth+ridge+relief)*math.cos(angle),z))

    breastplate=[]
    for row in range(31):
        t=row/30
        z=lerp(outline[0][0],outline[-1][0],t)
        points=[]
        for column in range(49):
            u=column/48
            angle=lerp(-1.41,1.41,u)
            fall=.039*abs(math.sin(angle))**1.6*smooth(.60,1,t)
            p=plate(z-fall,angle)
            dye=.87+.15*math.cos(3.3*angle-.7)+.045*math.sin(25*angle+t*17)
            points.append((p,spine(p),(u,t),dye))
        breastplate.append(points)
    art.rings(breastplate,lambda i,j:"RheaGold" if i in (0,29) or j in (0,47) else "Steel",False,True)
    for side in (-1,1):
        vine=[]
        for index in range(27):
            t=index/26
            a=side*(.07+.98*t)
            z=waist+.045+t*(neck.z-waist-.179)+.014*math.sin(t*math.pi)
            vine.append(plate(z,a,.0058))
        lock(art,vine,.0029,.0017,"RheaGold",spine,density=1)
        for index in range(2,26,3):
            t=index/26
            a=side*(.07+.98*t)
            z=vine[index].z
            direction=-1 if index%2 else 1
            leaf=[plate(z,a,.0066),plate(z+.011,a+side*direction*.059,.0101),
                  plate(z+.022,a+side*direction*.123,.0072)]
            lock(art,leaf,.0038,.0015,"RheaGold",spine,density=2)

    def collar(t,a,relief=0):
        opening=max(0,math.cos(a))
        return Vector(((lerp(.075,.062,t)+relief)*math.sin(a),
                       neck.y-(lerp(.072,.061,t)+relief)*math.cos(a),
                       neck.z-.042+t*(.100-.022*opening**2)))

    neckband=[]
    for row in range(13):
        t=row/12
        cells=[]
        for column in range(41):
            u=column/40
            a=lerp(.22,TAU-.22,u)
            p=collar(t,a)
            cells.append((p,collar_weight(p),(u,t),.88+.15*math.cos(a*5+t*3)))
        neckband.append(cells)
    art.rings(neckband,lambda i,j:"Linen" if i==11 else "RheaGold" if i in (0,10) or j in (0,39) else "Trim",False)

    def shoulder_weight(p):
        arm=.47*smooth(chest*.72,chest*1.17,abs(p.x))
        pose={joint:weight*(1-arm) for joint,weight in spine(p).items()}
        pose["upperarm_l" if p.x>0 else "upperarm_r"]=arm
        return pose

    def sash(u,v):
        a=lerp(-2.50,.69,u)
        wide=.072+.123*math.sin(math.pi*u)**.78
        fold=.009*math.sin(v*TAU*1.61+u*6.7)*math.sin(math.pi*u)
        radius=lerp(.063,chest*1.31,.75*math.sin(math.pi*u)+.23*v)
        reach=lerp(.072,depth*1.48,smooth(.14,.90,u)*.87+v*.10)
        x=(radius+.001+fold)*math.sin(a)+.030*v*math.sin(math.pi*u)
        y=neck.y-(reach+fold+.009)*math.cos(a)
        z=neck.z-.028-v*wide-.100*u+.023*math.sin(math.pi*u)
        if math.cos(a)>0:
            plate_z=max(outline[0][0],min(outline[-1][0],z))
            width,_=plate_dimensions(outline,plate_z)
            plate_angle=math.asin(max(-.98,min(.98,x/(chest*width))))
            fabric_front=min(bodice_front_y(torso,x,z,neck.y-.06),plate(plate_z,plate_angle).y)
            y=min(y,fabric_front-.026-fold)
        return Vector((x,y,z))

    mantle=[]
    for row in range(37):
        u=row/36
        points=[]
        for column in range(24):
            v=column/23
            p=sash(u,v)
            dye=.91+.142*math.sin(v*TAU*1.61+u*6.7)+.044*math.sin(u*29+v*10)
            points.append((p,shoulder_weight(p),(u,v),dye))
        mantle.append(points)
    art.rings(mantle,lambda i,j:"LinenSeam" if j in (0,20,22) else "Linen",False)
    pin=sash(.86,.57)+Vector((0,-.027,0))
    points=[pin+Vector((.029*math.sin(a*TAU/8),0,.030*math.cos(a*TAU/8)))*(1 if a%2==0 else .57)
            for a in range(9)]
    lock(art,points,.0051,.0032,"RheaGold",shoulder_weight,density=1)
    tube(art,[(pin+Vector((0,offset,0)),w,w) for offset,w in [(-.013,.004),(-.007,.010),(-.002,.012),(.004,.008)]],
         "Jewel",shoulder_weight,plane="y",sides=12)

    for side in (-1,1):
        base=neck.z-.101
        span=chest*.95
        for index in range(7):
            t=index/6
            branch_z=base-.016-.013*index
            branch_x=side*span*(.83+.22*t)
            def leaf_point(x,z,relief):
                return Vector((x,bodice_front_y(torso,x,z,neck.y-.080)-relief,z))
            stem=[leaf_point(branch_x+side*.014*q,branch_z-.024*q,.012) for q in (0,.33,.66,1)]
            lock(art,stem,.0022,.0016,"Thread",shoulder_weight,density=2)
            for direction in (-1,1):
                origin=stem[1]
                leaf=[origin,leaf_point(origin.x+direction*.010,origin.z+.008,.014),
                      leaf_point(origin.x+direction*.016,origin.z+.014,.013)]
                lock(art,leaf,.0037,.0016,"Thread",shoulder_weight,density=2)


def cassian_field_coat(art, neck, chest, torso, spine, collar_weight):
    """Cut a high naval collar, diagonal ivory shoulder sash and gilt clasps."""
    collar = []
    for row in range(13):
        t = row / 12
        collar_row = []
        for column in range(43):
            u = column / 42
            angle = lerp(.12 + .35 * t, TAU - (.12 + .35 * t), u)
            back = .5 * (1 - math.cos(angle))
            radius_x = lerp(.084, .069, t)
            radius_y = lerp(.079, .064, t)
            p = Vector((
                radius_x * math.sin(angle),
                neck.y - radius_y * math.cos(angle),
                neck.z - .036 + t * (.100 + .018 * back + .019 * math.sin(math.pi * u)),
            ))
            collar_row.append((p, collar_weight(p), (u, t), .90+.13*math.cos(angle*5+t*3)))
        collar.append(collar_row)
    art.rings(collar, lambda i,j:"Linen" if i == 11 else "Thread" if i in (1,10) or j in (0,41) else "Trim", False)

    def surface(z, x, relief):
        for low, high in zip(torso, torso[1:]):
            if z <= high[0][2]:
                break
        t = max(0.0, min(1.0, (z - low[0][2]) / (high[0][2] - low[0][2])))
        center = lerp(low[0][1], high[0][1], t)
        width = lerp(low[1], high[1], t)
        depth = lerp(low[2], high[2], t)
        front = math.sqrt(max(.016, 1 - (x / width) ** 2))
        return Vector((x, center - depth * front - relief, z))

    def coat_vine(z, x, scale, sign):
        branch = [
            surface(z+q*.089*scale, x+sign*.014*scale*math.sin(q*3.7), .010)
            for q in (0,.25,.50,.75,1)
        ]
        lock(art, branch, .0022*scale, .0017, "Thread", spine)
        for index in range(5):
            q = .18 + index*.15
            start = branch[0].lerp(branch[-1], q)
            direction = 1 if index % 2 == 0 else -1
            leaf = [
                surface(start.z, start.x, .011),
                surface(start.z+.010*scale, start.x+direction*.012*scale, .014),
                surface(start.z+.023*scale, start.x+direction*.026*scale, .012),
            ]
            lock(art, leaf, .0051*scale, .0016, "Thread", spine)
        top = branch[-1]
        for angle in (0, TAU/5, 2*TAU/5, 3*TAU/5, 4*TAU/5):
            tip = top + Vector((math.sin(angle)*.014*scale, -.002, math.cos(angle)*.014*scale))
            lock(art,[top,top.lerp(tip,.6)+Vector((0,-.004,0)),tip],.0041*scale,.0018,"Thread",spine)

    for x, z, size, side in [
        (.047, neck.z-.179, .90, 1), (.092, neck.z-.201, .72, -1),
        (-.044, neck.z-.361, .83, -1), (.036, neck.z-.344, .74, 1),
    ]:
        coat_vine(z, x, size, side)

    def drape(u, v):
        if u < 0:
            t = min(1.0, -u / .18)
            turn = math.sin(math.pi * t)
            return drape(0,v) + Vector((-.011*turn+.022*t, .134*t, (.052+.014*v)*turn+.018*t))
        if u > 1:
            t = min(1.0, (u - 1) / .24)
            return drape(1,v*.85+.035) + Vector((.022*math.sin(math.pi*t)-.012*t, .136*t, -.042*t))
        x = chest * lerp(-.93, .86, u) + .007 * math.sin(v*math.pi)
        top = neck.z - (.042 + .219 * u + .031*math.sin(math.pi*u))
        z = top - v * (.057 + .038 * math.sin(math.pi*u)) + .004 * math.sin(8*u + v*5)
        relief = .019 + .009 * math.sin(v * 9 + u * 4) ** 2
        relief += .023 * (math.cos(u * math.pi) ** 4 if u < .5 else 0)
        return surface(z,x,relief)

    sash = []
    for i in range(46):
        u=lerp(-.18,1.24,i/45)
        row=[]
        for j in range(19):
            v=j/18
            point=drape(u,v)
            pigment=.91+.10*math.cos(u*8 + v*15)+.038*math.sin(u*31+v*9)
            row.append((point,spine(point),(u,v),pigment))
        sash.append(row)
    art.rings(sash,lambda i,j:"Thread" if j==16 else "SashSeam" if j in (1,17) else "Linen",False)

    buckle = drape(.256,.42) + Vector((0,-.015,0))
    disk = []
    for depth,radius in [(0,.025),(.005,.032),(.011,.035),(.016,.028),(.019,.024),(.023,.010)]:
        row=[]
        for j in range(24):
            angle=j*TAU/24
            edge=1+.085*math.cos(angle*6)
            point=buckle+Vector((radius*edge*math.cos(angle),-depth,radius*edge*math.sin(angle)))
            row.append((point,spine(point),(j/24,depth/.025),.88+.10*math.sin(angle+1)))
        disk.append(row)
    art.rings(disk,lambda i,j:"BrassShadow" if i in (1,3) else "Thread",reverse=True)
    jewel=buckle+Vector((0,-.026,0))
    center=spine(jewel)
    for i in range(6):
        angle=i*TAU/6
        edge=jewel+Vector((.024*math.cos(angle),0,.024*math.sin(angle)))
        lock(art,[jewel,jewel.lerp(edge,.52)+Vector((0,-.0034,0)),edge],.0034,.0023,"Thread",lambda _:center)

    for span, end in [(.63,.109), (1.0,.082)]:
        cord=[]
        for step in (span * q for q in (0,.30,.65,1)):
            point=drape(lerp(.27,.76,step),.62 + .19 * (1-span)) + Vector((0,-.025,-.026*math.sin(step*math.pi)))
            cord.append(point)
        length=cord[-1]
        for sign in (-1,1):
            lock(art,[p+Vector((0,-.003*sign,.005*sign)) for p in cord],.0063,.0046,
                 "Thread" if sign<0 else "BrassShadow",spine)
        anchor=length+Vector((-.019 if end>.09 else .012,-.004,0))
        tie=anchor+Vector((.012,-.006,-end*.35))
        point=anchor+Vector((.021,-.002,-end))
        lock(art,[anchor,tie,point],.0138,.0097,"Thread",spine)
        for dx in [-.011,-.005,.002,.008]:
            lock(art,[tie+Vector((dx,-.006,0)),point+Vector((dx,-.010,0)),point+Vector((dx*1.3,-.008,-.012))],
                 .0027,.0022,"BrassShadow",spine)

def elian_officer_armor(art, neck, chest, depth, waist, torso, spine, collar_weight):
    """Fit gilded steel and the gathered indigo assembly mantle."""
    outline=[(waist-.025,.80,.93),(waist-.005,.86,1.04),(waist+.060,.88,1.08),
             (lerp(waist,neck.z,.42),.94,1.17),(neck.z-.144,1.04,1.21),
             (neck.z-.099,1.02,1.16),(neck.z-.071,.83,.97),(neck.z-.056,.59,.84)]

    def plate(z,angle,relief=0):
        width,reach=plate_dimensions(outline,z)
        front=max(0,math.cos(angle))
        return Vector(((chest*width+.006+relief)*math.sin(angle),
                       .020-(depth*reach+.011*front**4+relief)*math.cos(angle),z))

    breastplate=[]
    for index,(z,_,_) in enumerate(outline):
        row=[]
        for column in range(70):
            u=column/70
            angle=u*TAU
            p=plate(z,angle)
            dye=.86+.12*math.cos(4*angle)+.05*math.cos(angle*23+index*1.9)+.033*math.sin(angle*37-index*4)
            row.append((p,spine(p),(u,index/7),dye))
        breastplate.append(row)
    art.rings(breastplate,lambda i,j:"Thread" if i in (0,6) else "Steel")

    for side in (-1,1):
        for branch in range(3):
            foot=side*(.15+branch*.238)
            base=waist+.046+.021*branch
            height=.132-.010*branch
            ridge=[plate(base+height*t,foot+side*.095*math.sin(t*3.4),.0064)
                   for t in (i/15 for i in range(16))]
            lock(art,ridge,.0024,.0018,"Thread",spine,density=1)
            for index in range(6):
                t=.12+.135*index
                x=foot+side*.095*math.sin(t*3.4)
                z=base+height*t
                lean=side if index%2 else -side
                leaf=[plate(z,x,.0077),plate(z+.009,x+lean*.123,.0098),plate(z+.023,x+lean*.165,.0081)]
                lock(art,leaf,.0043,.0018,"Thread",spine,density=2)

    def stand(t,angle,relief=0):
        front=max(0,math.cos(angle))
        return Vector(((lerp(.086,.065,t)+relief)*math.sin(angle),
                       neck.y-(lerp(.080,.060,t)+relief)*math.cos(angle),
                       neck.z-.048+t*(.132-.042*front**4)))
    collar=[]
    for row in range(12):
        t=row/11
        points=[stand(t,lerp(.59,TAU-.59,j/48)) for j in range(49)]
        collar.append([(p,collar_weight(p),(j/48,t),.90+.065*math.cos(j*.77)) for j,p in enumerate(points)])
    art.rings(collar,lambda i,j:"Linen" if i==10 else "Thread" if i==9 or j in (0,47) else "Mantle",False)
    for side in (-1,1):
        for branch in range(5):
            angle=side*(.69+.147*branch)
            weave=[stand(t,angle+side*t*.054,.004) for t in (.36,.51,.67,.74)]
            lock(art,weave,.0022,.0019,"Thread",collar_weight,density=2)
            for t in (.43,.56):
                leaf=[stand(t,angle,.004),stand(t+.071,angle-side*.052,.007),stand(t+.119,angle-side*.077,.0047)]
                lock(art,leaf,.0037,.0017,"Thread",collar_weight,density=2)

    def drape(u,v):
        x=chest*lerp(-1.15,1.16,u)
        z=neck.z-(.046+.185*u+.044*math.sin(math.pi*u))-.085*v
        ripple=.012*math.sin(v*TAU*1.17+u*4.8)*math.sin(math.pi*u)**.52
        front=bodice_front_y(torso,x,z,neck.y-.072)
        panel_y=min(front-.026-ripple,plate(z,clamped_angle(x,z),.023+ripple).y)
        return Vector((x,panel_y+.016*abs(2*u-1)**3,z))
    def clamped_angle(x,z):
        width,_=plate_dimensions(outline,z)
        return math.asin(max(-.975,min(.975,x/(chest*width+.009))))
    def mantle_weight(point):
        shoulder=.40*smooth(chest*.71,chest*1.20,abs(point.x))
        pose={joint:weight*(1-shoulder) for joint,weight in spine(point).items()}
        pose["upperarm_l" if point.x>0 else "upperarm_r"]=shoulder
        return pose

    mantle=[]
    for index in range(42):
        u=index/41
        row=[]
        for j in range(23):
            v=j/22
            p=drape(u,v)
            wave=.86+.16*math.sin(v*TAU*1.17+u*4.8)+.045*math.sin(u*TAU*8+v*10)
            row.append((p,mantle_weight(p),(u,v),wave))
        mantle.append(row)
    art.rings(mantle,lambda i,j:"ScarfStripe" if j in (0,21) else "Mantle",False,True)

    clasp=drape(.16,.50)+Vector((0,-.017,0))
    for ring,thickness in [(.033,.0034),(.025,.0028)]:
        rim=[]
        for i in range(33):
            angle=TAU*i/32
            reach=ring*(.98+.10*math.cos(angle*8))
            rim.append(clasp+Vector((reach*math.cos(angle),0,reach*math.sin(angle))))
        lock(art,rim,thickness,.0028,"OfficerGold",mantle_weight,density=1)
    for i in range(8):
        angle=i*TAU/8
        tip=clasp+Vector((.027*math.cos(angle),0,.027*math.sin(angle)))
        swept=clasp+Vector((.012*math.cos(angle+.42),-.005,.012*math.sin(angle+.42)))
        lock(art,[clasp+Vector((0,-.003,0)),swept,tip],.0042,.0027,"Thread",mantle_weight,density=2)
    pendant=clasp+Vector((0,.005,-.046))
    tube(art,[(pendant+Vector((0,0,z)),r,r*.63) for z,r in [(-.015,.002),(-.009,.008),(.003,.008),(.013,.002)]],
         "OfficerGold",mantle_weight,sides=12)


def una_embassy_coat(art, neck, chest, depth, waist, torso, spine, collar_weight):
    """Wrap a salmon scarf over the cream coat and its high wine collar."""
    collar=[]
    for index in range(12):
        t=index/11
        row=[]
        for column in range(53):
            u=column/52
            angle=lerp(.28,TAU-.28,u)
            front=max(0,math.cos(angle))
            z=neck.z+lerp(-.039,.058-.042*front**6,t)
            p=Vector((lerp(.092,.064,t)*math.sin(angle),
                      neck.y-lerp(.078,.063,t)*math.cos(angle)-.010*front,z))
            row.append((p,collar_weight(p),(u,t),.88+.17*math.sin(math.pi*t)+.04*math.sin(angle*8)))
        collar.append(row)
    art.rings(collar,lambda i,j:"Thread" if i in (0,10) else "Cloth" if i<6 else "WineLining",wrapped=False)

    def torso_front(x, z):
        low,high=next(((a,b) for a,b in zip(torso,torso[1:]) if z<=b[0][2]),(torso[-2],torso[-1]))
        t=min(1,max(0,(z-low[0][2])/(high[0][2]-low[0][2])))
        center=lerp(low[0][1],high[0][1],t)
        width=lerp(low[1],high[1],t)
        radius=lerp(low[2],high[2],t)
        return center-radius*math.sqrt(max(0,1-(x/width)**2))

    scarf=[]
    for index in range(22):
        t=index/21
        row=[]
        for column in range(84):
            u=column/84
            angle=TAU*u
            front=max(0,math.cos(angle))
            bend=.026*math.sin(angle-.56)*front+.011*math.cos(angle*3)
            rib=.008*math.sin(t*19.6+angle*5.7)*math.sin(math.pi*t)**.6
            x=(lerp(.093,.111+chest*.25*front,t)+rib)*math.sin(angle)
            y=neck.y-(lerp(.091,depth*(1.30+.17*front),t)+rib)*math.cos(angle)
            z=neck.z-.046-.024*front+bend-t*(.065+.036*front)-.008*math.sin(t*12+angle)
            if front>.01:y=min(y,torso_front(x,z)-.013-.005*math.sin(t*19+angle*5))
            p=Vector((x,y,z))
            dye=.88+.15*math.sin(t*17.4+angle*5.8)+.062*math.cos(angle*11-t*7)
            row.append((p,spine(p),(u,t),dye))
        scarf.append(row)
    art.rings(scarf,lambda i,j:"SashSeam" if i==20 else "Mantle")

    clasp=scarf[19][12][0]+Vector((0,-.007,-.004))
    disc=[]
    for w,inset in [(.002,.012),(.024,.011),(.028,.009),(.031,.007),(.033,.004)]:
        row=[]
        for index in range(36):
            turn=TAU*index/36
            p=clasp+Vector((w*math.sin(turn),-inset,w*math.cos(turn)))
            row.append((p,spine(p),(index/36,w/.033),.88+.16*math.cos(turn*5)))
        disc.append(row)
    art.rings(disc,lambda i,j:"Steel" if i in (0,2) else "Faceplate")
    for petal in range(6):
        a=TAU*petal/6
        lock(art,[clasp+Vector((r*math.sin(a+t),-.014,r*math.cos(a+t)))
                   for r,t in [(.008,-.28),(.015,0),(.020,.32),(.026,.24)]],
             .0029,.002,"Steel",spine)

    tails=[]
    for index in range(24):
        t=index/23
        row=[]
        for column in range(18):
            u=column/17
            x=clasp.x+lerp(-.036,.043,u)+.025*t+.009*math.sin(t*7+u*4)
            z=lerp(clasp.z+.018,waist-.038,t)+.012*math.cos(u*TAU)*t
            y=lerp(clasp.y+.010,torso_front(x,z)-.015,t)-.008*math.sin(u*TAU*2.8+t*1.75)
            p=Vector((x,y,z))
            row.append((p,spine(p),(u,t),.88+.18*math.sin(u*TAU*2.8+t*1.75)))
        tails.append(row)
    art.rings(tails,lambda i,j:"SashSeam" if i==22 or j in (0,16) else "Mantle",wrapped=False,reverse=True)

    for index in range(2):
        z=neck.z-.214-index*.076
        line=[]
        for offset in range(15):
            t=offset/14
            x=lerp(-.110,-.022,t)
            height=z+.013*t
            line.append(Vector((x,torso_front(x,height)-.005,height)))
        lock(art,line,.012,.006,"Leather",spine,density=1)
        lock(art,[p+Vector((0,-.007,.004*math.sin(i*.95))) for i,p in enumerate(line[:10])],
             .005,.003,"Steel",spine,density=1)


def una_embassy_sleeve(art, upper, elbow, reach, sleeve):
    def lace(t, angle):
        center=upper.lerp(elbow,t)
        radius=reach*lerp(1.06,.82,t)
        return center+Vector((0,radius*math.cos(angle),radius*math.sin(angle)))
    stem=[lace(.16+.48*t,lerp(2.47,3.22,t)) for t in (i/16 for i in range(17))]
    lock(art,stem,.0027,.0018,"PewterThread",sleeve,density=2)
    for index in range(7):
        t=index/7
        turn=lerp(2.47,3.22,t)
        spread=(-1 if index%2 else 1)*.31
        lock(art,[lace(.17+.48*t,turn),lace(.24+.48*t,turn+spread*.74),lace(.30+.48*t,turn+spread)],
             .0031,.0015,"PewterThread",sleeve,density=3)


def bram_riding_clothes(art, neck, chest, depth, waist, spine, collar_weight):
    """Fit the portrait's folded wool mantle, open collar and leather straps."""
    collar = []
    for index in range(11):
        lift = index / 10
        row = []
        for column in range(33):
            u = column / 32
            angle = lerp(.57, TAU - .57, u)
            point = Vector((lerp(.062, .101, lift) * math.sin(angle),
                            neck.y - lerp(.064, .092, lift) * math.cos(angle),
                            neck.z - .052 + lift * (.114 - .057 * max(0, math.cos(angle)))))
            row.append((point, collar_weight(point), (u, lift), .84 + .15 * lift + .08 * math.cos(angle * 5)))
        collar.append(row)
    art.rings(collar, "Linen", False, True)

    def wool(t, angle):
        front = max(0, math.cos(angle))
        back = max(0, -math.cos(angle))
        side = abs(math.sin(angle))
        waves = .011 * math.sin(11 * angle + 7 * t) * math.sin(math.pi * t)
        sweep = (chest * (1.21 + .37 * side) + waves) * t
        return Vector(((.069 * (1 - t) + sweep) * math.sin(angle),
                       neck.y - (lerp(.079, depth * (1.20 + .19 * front + .24 * back), t) + waves) * math.cos(angle),
                       neck.z + .026 - t * (.154 + .128 * side + .055 * front + .106 * back)
                       + .012 * math.sin(3 * angle + t * 5) * t))

    def wool_skin(point):
        rise = smooth(neck.z - .025, neck.z + .027, point.z)
        blend = .56 * smooth(chest * .70, chest * 1.46, abs(point.x)) * (1 - rise)
        pose = {joint: value * (1 - blend) for joint, value in spine(point).items()}
        pose["upperarm_l" if point.x > 0 else "upperarm_r"] = blend
        return pose

    mantle = []
    for index in range(21):
        t = index / 20
        row = []
        for column in range(55):
            u = column / 54
            angle = lerp(.52, TAU - .52, u)
            point = wool(t, angle)
            pigment = .89 + .11 * math.cos(t * 17 + angle * 5) + .045 * math.sin(angle * 21 - t * 7)
            row.append((point, wool_skin(point), (u, t), pigment))
        mantle.append(row)
    art.rings(mantle, lambda i, j: "SurveySeam" if i in (16, 19) else "Mantle", False, True)

    pins = []
    for side in (-1, 1):
        angle = side * .70
        center = wool(.80, angle) + Vector((0, -.018, .012))
        pins.append(center)
        disc = []
        for index, (radius, relief) in enumerate([(.001, .008), (.020, .007), (.027, .009), (.032, .002)]):
            row = []
            for column in range(32):
                turn = TAU * column / 32
                point = center + Vector((radius * math.sin(turn), -relief, radius * math.cos(turn)))
                row.append((point, spine(point), (column / 32, index / 3), .86 + .12 * math.sin(turn * 3)))
            disc.append(row)
        art.rings(disc, lambda i, j: "Leather" if i == 1 else "Thread")
        for spoke in range(6):
            turn = TAU * spoke / 6
            stroke = Vector((math.sin(turn), 0, math.cos(turn)))
            lock(art, [center + stroke * .008 + Vector((0, -.011, 0)),
                       center + stroke * .021 + Vector((0, -.011, 0))], .0021, .0018, "Thread", spine)
    for layer in (0, 1):
        turns = []
        for index in range(28):
            t = index / 27
            point = pins[0].lerp(pins[1], t)
            point.y -= .017 + .013 * math.sin(math.pi * t)
            point.z -= .028 * math.sin(math.pi * t) + .004 * math.cos(t * TAU * 9 + layer * math.pi)
            turns.append(point)
        lock(art, turns, .0038, .0035, "Thread" if layer == 0 else "Leather", spine, density=1)

    strap = []
    for index in range(25):
        t = index / 24
        row = []
        for column in range(9):
            u = column / 8
            point = Vector((chest * lerp(-.76, .52, t) + (u - .5) * .047,
                            .018 - depth * (.77 + .33 * math.sin(math.pi * t)) - .011 * math.sin(math.pi * u),
                            lerp(neck.z - .100, waist - .020, t) + .019 * (.5 - u)))
            row.append((point, spine(point), (u, t), .79 + .17 * math.sin(math.pi * u)))
        strap.append(row)
    art.rings(strap, lambda i, j: "Thread" if j in (0, 7) else "Leather", False)
    center = strap[16][4][0] + Vector((0, -.009, 0))
    corners = [center + Vector((x, 0, z)) for x, z in [(-.025, .012), (.017, .025), (.028, -.012), (-.014, -.025)]]
    for index, point in enumerate(corners):
        lock(art, [point, corners[(index+1) % 4]], .0052, .0045, "Thread", spine)


def ari_falconer_clothes(art, neck, chest, depth, waist, torso, spine, collar_weight):
    """Wrap a linen gorget and teal cloak around Ari’s leather carrying strap."""
    scarf=[]
    for row in range(16):
        t=row/15
        points=[]
        for j in range(54):
            u=j/54
            a=TAU*u
            fold=.004*math.sin(a*5+t*TAU*2.8)
            dip=max(0,math.cos(a+.29))
            point=Vector(((lerp(.059,.097,t)+fold)*math.sin(a),
                          neck.y-(lerp(.059,.086+.034*dip,t)+fold)*math.cos(a),
                          neck.z+.023-t*(.041+.089*dip**1.8)))
            pose=collar_weight(point) if t<.24 else spine(point)
            points.append((point,pose,(u,t),.94+.124*math.sin(a*5+t*TAU*2.8)))
        scarf.append(points)
    art.rings(scarf,lambda i,j:"LinenSeam" if i in (0,14) else "Linen",reverse=True)

    def wrap(t,a,relief=0):
        front=max(0,math.cos(a-.32))
        back=max(0,-math.cos(a))
        side=abs(math.sin(a))
        weave=.005*math.sin(8*a+t*15)+.004*math.cos(a*3-t*8)
        span=lerp(.076,chest*1.31,t)+weave+relief
        reach=lerp(.087,depth*(1.29+.194*front+.122*back),t)+weave+relief
        z=neck.z+.016-t*(.127+.136*front+.094*side+.120*back)
        return Vector((span*math.sin(a)+.025*t*front,neck.y-reach*math.cos(a),z+.012*math.sin(3*a+t*5)))

    def shoulders(p):
        arm=.52*smooth(chest*.76,chest*1.34,abs(p.x))
        skin={joint:weight*(1-arm) for joint,weight in spine(p).items()}
        skin["upperarm_l" if p.x>0 else "upperarm_r"]=arm
        return skin

    mantle=[]
    for i in range(23):
        t=i/22
        row=[]
        for j in range(67):
            u=j/66
            a=lerp(.50,TAU-.30,u)
            p=wrap(t,a)
            row.append((p,shoulders(p),(u,t),.94+.096*math.sin(8*a+t*15)+.043*math.sin(a*17-t*11)))
        mantle.append(row)
    art.rings(mantle,lambda i,j:"LinenSeam" if i == 20 or j in (0,65) else "MantleFold" if i==19 else "Mantle",False,True)

    harness=[]
    for i in range(25):
        t=i/24
        x=chest*lerp(-.86,.62,t)
        z=lerp(neck.z-.092,waist-.030,t)
        row=[]
        for j in range(11):
            u=j/10
            wx=x+.037*(u-.5)
            y=bodice_front_y(torso,wx,z,neck.y-.066)-.019-.006*math.sin(math.pi*u)
            p=Vector((wx,y,z))
            row.append((p,spine(p),(u,t),.89+.092*math.sin(t*TAU*3)+.017*math.cos(u*17)))
        harness.append(row)
    art.rings(harness,lambda i,j:"SurveySeam" if j in (0,9) else "Leather",False,True)
    buckle=harness[14][5][0]+Vector((0,-.006,0))
    ring=[buckle+Vector((a,-.002,b)) for a,b in [(-.019,-.021),(.019,-.021),(.019,.021),(-.019,.021),(-.019,-.021)]]
    lock(art,ring,.0033,.0028,"FalconBrass",spine,density=1)

    badge=wrap(.64,5.55,.026)
    outline=[]
    for j in range(33):
        a=TAU*j/32
        outline.append(badge+Vector((.026*math.cos(a),-.007,.026*math.sin(a))))
    lock(art,outline,.0033,.0028,"FalconBrass",shoulders,density=1)
    for side in (-1,1):
        wing=[badge+Vector((side*x,-.010,z)) for x,z in [(0,-.013),(.008,.002),(.019,.011),(.021,.002),(.008,-.009)]]
        lock(art,wing,.0037,.0028,"Thread",shoulders,density=2)

    feather=[badge+Vector((-.019,0,.009)),badge+Vector((-.062,.003,.033)),
             badge+Vector((-.102,.019,.076)),badge+Vector((-.127,.044,.122))]
    lock(art,feather,.0028,.0019,"Linen",shoulders,density=2)
    vane=[]
    for index,p in enumerate(curve(feather,6)):
        t=index/18
        span=.018*math.sin(math.pi*t)**.68
        row=[]
        for j in range(7):
            u=(j/6-.5)*2
            q=p+Vector((span*u*.72,.003*abs(u),span*u*.82-.006*abs(u)))
            row.append((q,shoulders(q),(j/6,t),.90+.11*math.sin(index*.91+j*.74)))
        vane.append(row)
    art.rings(vane,lambda i,j:"Feather" if i<8 else "FlightFeather",False,True)


def faye_woodland_clothes(art, neck, chest, depth, waist, spine, collar_weight):
    """Fold a green ranger's mantle over her padded shirt and carrying strap."""
    for side in (-1, 1):
        linen = []
        for index in range(18):
            t = index/17
            width = lerp(.030,.067,math.sin(math.pi*t)**.75)
            row = []
            for column in range(17):
                u = column/16
                x = side*(.011 + width*u)
                y = .023 - depth*lerp(.94,1.120,math.sin(math.pi*t*.73))
                y += .006*u*u + .0022*math.cos(u*76+t*6)
                point = Vector((x,y,neck.z-.108-.276*t))
                row.append((point,spine(point),(u,t),.92+.064*math.sin(t*30-u*12)))
            linen.append(row)
        art.rings(linen,lambda i,j:"LinenSeam" if j in (0,15) else "Linen",False,side>0)

    strap = []
    for index in range(22):
        t = index/21
        z = lerp(neck.z-.092,waist-.020,t)
        x = lerp(chest*.72,-chest*.55,t)
        y = .023-depth*(1.12+.12*math.sin(math.pi*t)-.13*t)
        for_shoulder = .015*(1-smooth(.0,.18,t))
        row = []
        for column in range(8):
            u = column/7
            point = Vector((x+.035*(u-.5),y+for_shoulder-.003*math.sin(math.pi*u),z))
            row.append((point,spine(point),(u,t),.88+.095*math.cos(u*9+t*13)))
        strap.append(row)
    art.rings(strap,lambda i,j:"Thread" if j in (0,6) else "Leather",False)

    wrap = []
    for row in range(25):
        t = row/24
        ring = []
        for index in range(52):
            u = index/52
            a = TAU*u
            front = max(0,math.cos(a-.35))
            back = max(0,-math.cos(a))
            folded = .010 * math.sin(t*TAU*2.7 + a*1.3)
            width = lerp(.063,.124,t) + folded
            reach = lerp(.063,.093+depth*.38*front-.009*back,t) + folded
            drop = t*(.080+.116*front**2-.026*back)
            point = Vector((width*math.sin(a)+.022*t*front,
                            lerp(neck.y,.021,t)-math.cos(a)*reach,
                            neck.z+.030-drop+.012*t*math.sin(a*1.8+t*5)))
            hold = 1-smooth(.08,.44,t)
            pose = {joint:value*(1-hold) for joint,value in spine(point).items()}
            for joint,value in collar_weight(point).items():
                pose[joint] = pose.get(joint,0) + value*hold
            tone = .89 + .128*math.sin(t*TAU*2.7+a*1.3) + .062*math.cos(a*12-t*7)
            ring.append((point,pose,(u,t),tone))
        wrap.append(ring)
    art.rings(wrap,lambda i,j:"MantleFold" if i in (13,22) else "Mantle",reverse=True)

    def mantle(t,a,relief=0.0):
        front = max(0,math.cos(a))
        back = max(0,-math.cos(a))
        side = abs(math.sin(a))
        fold = .007*math.sin(a*9+t*9)*math.sin(math.pi*t)**.7
        span = lerp(.080,chest*(1.24+.11*side),t)+fold+relief
        reach = lerp(.084,depth*(1.28+.20*front+.23*back),t)+fold+relief
        drop = .108+.104*side+.162*back+.013*math.sin(a)
        return Vector((span*math.sin(a),neck.y-reach*math.cos(a),
                       neck.z+.030+.037*back-drop*t+.008*math.sin(3*a+t*5)))

    def mantle_skin(point):
        arm = .62 * smooth(chest*.70,chest*1.39,abs(point.x))
        pose = {joint:value*(1-arm) for joint,value in spine(point).items()}
        pose["upperarm_l" if point.x>0 else "upperarm_r"] = arm
        return pose

    wool = []
    for index in range(23):
        t = index/22
        ring=[]
        for column in range(85):
            u=column/84
            a=lerp(.53,TAU-.66,u)
            point=mantle(t,a)
            tone=.89+.104*math.sin(a*9+t*9)+.052*math.sin(a*17+t*3)
            ring.append((point,mantle_skin(point),(u,t),tone))
        wool.append(ring)
    art.rings(wool,lambda i,j:"Thread" if i==20 or j in (0,83) else
              "MantleFold" if i in (19,21) or j in (1,82) else "Mantle",False,True)

    for a in (.84,1.46,2.10,2.73,3.28,3.85,4.43,5.02,5.56):
        stem = [mantle(.64+.24*t,a+.030*math.sin(math.pi*t),.003)
                for t in (0,.25,.50,.75,1)]
        lock(art,stem,.0014,.0012,"Thread",mantle_skin)
        for index in range(4):
            t=.681+.045*index
            s=-1 if index%2 else 1
            lock(art,[mantle(t,a,.003),mantle(t+.022,a+.045*s,.004),
                      mantle(t+.047,a+.059*s,.003)],.0015,.0011,"Thread",mantle_skin)

    pin = mantle(.72, .89, .012)
    face = Vector((.34,-.94,0))
    across = Vector((-face.y,face.x,0))
    plate = []
    for index,(radius,relief) in enumerate([(.001,.006),(.014,.006),(.020,.010),(.023,.006)]):
        ring = []
        for column in range(30):
            a=TAU*column/30
            point = pin + face*relief + radius*(across*math.sin(a)+Vector((0,0,math.cos(a))))
            ring.append((point,mantle_skin(point),(column/30,index/3),.91+.12*math.cos(a*7)))
        plate.append(ring)
    art.rings(plate,lambda i,j:"Leather" if i==0 else "Thread")
    for sign in (-1,1):
        motif = [pin + face*.014 + across*(sign*x) + Vector((0,0,z))
                 for x,z in [(0,-.010),(.003,-.002),(.010,.003),(.013,.010)]]
        lock(art,motif,.0017,.0011,"Thread",mantle_skin)


def sera_road_clothes(art, neck, chest, depth, spine, collar_weight):
    """Fit Sera's indigo neckerchief, folded hood and road compass."""
    scarf = []
    for row in range(23):
        t = row / 22
        folds = .012 * math.sin(TAU * (2.55 * t + .06))
        ring = []
        for column in range(52):
            u = column / 52
            angle = TAU * u
            front = max(0, math.cos(angle - .18))
            fold = folds * (.70 + .28 * math.cos(3 * angle - t * 9))
            span = lerp(.063, .121 - .041 * front ** 5, t) + fold
            rise = .019 - t * (.044 + .210 * front ** 3)
            center_y = lerp(neck.y, .020, smooth(.05, .72, t))
            drape = lerp(.057, .106 + depth * .78 * front, t) + fold
            point = Vector((span * math.sin(angle) + .023 * t * front,
                            center_y - math.cos(angle) * drape,
                            neck.z + rise + .014 * math.sin(2 * angle + t * 8) * t))
            neck_hold = 1 - smooth(.06, .31, t)
            pose = {joint: weight * (1 - neck_hold) for joint, weight in spine(point).items()}
            pose.update({joint: weight * neck_hold for joint, weight in collar_weight(point).items()})
            pigment = .90 + .19 * math.sin(TAU * 2.55 * t + angle * 2) + .045 * math.cos(angle * 13)
            ring.append((point, pose, (u, t), pigment))
        scarf.append(ring)
    art.rings(scarf, lambda i, j: "ScarfStripe" if i == 21 else "Linen", reverse=True)

    def hood(t, angle):
        side = abs(math.sin(angle))
        front = max(0, math.cos(angle))
        back = max(0, -math.cos(angle))
        fold = .013 * math.sin(9 * angle + t * 9) * math.sin(math.pi * t)
        width = lerp(.081, chest * (1.15 + .21 * side), t) + fold
        reach = lerp(.084, depth * (1.07 + .35 * front + .35 * back), t) + fold
        fall = .101 + .112 * side + .094 * front + .229 * back
        return Vector((width * math.sin(angle), neck.y - reach * math.cos(angle),
                       neck.z + .042 + .055 * back - fall * t + .012 * math.sin(4 * angle) * t))

    def hood_skin(point):
        arm = .40 * smooth(chest * .86, chest * 1.41, abs(point.x))
        pose = {joint: weight * (1 - arm) for joint, weight in spine(point).items()}
        pose["upperarm_l" if point.x > 0 else "upperarm_r"] = arm
        return pose

    wool = []
    for row in range(22):
        t = row / 21
        ring = []
        for column in range(58):
            u = column / 57
            angle = lerp(.64, TAU - .80, u)
            point = hood(t, angle)
            pigment = .92 + .13 * math.sin(9 * angle + t * 9) + .06 * math.cos(angle * 17 - t * 8)
            ring.append((point, hood_skin(point), (u, t), pigment))
        wool.append(ring)

    def hood_finish(row, column):
        if row < 4:
            return "Linen"
        if row in (4, 19) or column in (0, 56):
            return "SurveySeam"
        return "Mantle"

    art.rings(wool, hood_finish, False, True)

    compass = hood(.81, -.79) + Vector((-.002, -.017, -.003))
    eyelet = hood(.81, .62) + Vector((.002, -.015, -.008))
    for strand in range(3):
        cord = []
        for index in range(28):
            t = index / 27
            turn = TAU * (4 * t + strand / 3)
            point = compass.lerp(eyelet, t)
            point.y -= .057 * math.sin(math.pi * t) + .004 * math.cos(turn)
            point.z -= .038 * math.sin(math.pi * t) - .004 * math.sin(turn)
            cord.append(point)
        lock(art, cord, .0038, .0034, "Leather" if strand == 1 else "Thread", spine, .82, density=1)

    dial = []
    for index, (radius, relief) in enumerate([(.001, .007), (.020, .006), (.026, .009), (.030, .005)]):
        ring = []
        for column in range(32):
            angle = TAU * column / 32
            point = compass + Vector((radius * math.sin(angle), -relief, radius * math.cos(angle)))
            ring.append((point, spine(point), (column / 32, index / 3), .92 + .09 * math.cos(angle * 5)))
        dial.append(ring)
    art.rings(dial, lambda i, j: "ScarfStripe" if i == 0 else "Thread")
    for index in range(8):
        angle = TAU * index / 8
        length = .029 if index % 2 == 0 else .016
        start = compass + Vector((0, -.011, 0))
        lock(art, [start, start + length * Vector((math.sin(angle), 0, math.cos(angle)))],
             .0029, .0011, "Thread", spine)

    feather_edge = []
    quill = []
    for index in range(22):
        t = index / 21
        point = compass + Vector((-.008 * t - .009 * t * t, -.014 - .027 * math.sin(math.pi * t), -.021 - .117 * t))
        quill.append(point + Vector((0, -.004, 0)))
        width = .020 * math.sin(math.pi * t) ** .83
        row = []
        for column in range(9):
            spread = column / 4 - 1
            cut = width * (1 - .11 * math.sin(t * 155 + max(0, spread)))
            vertex = point + Vector((spread * cut, .009 * spread * spread, .015 * abs(spread) * t))
            row.append((vertex, spine(point), (column / 8, t), .89 + .11 * math.sin(t * 132 - 3 * abs(spread))))
        feather_edge.append(row)
    art.rings(feather_edge, "Fur", False, True)
    lock(art, quill, .0016, .0012, "Thread", spine, .9, density=1)


def sera_armguards(art, elbow, wrist, bone, side):
    """A shaped string guard on the bow arm and a short wrap on the draw arm."""
    skin = lambda point: weights(bone, bone)
    if side == "l":
        wrap = tube_segment(elbow, wrist, [(.68,.048,.044),(.71,.048,.045),
                            (.79,.045,.043),(.86,.041,.038),(.93,.038,.035)])
        tube(art, wrap, lambda row, _: "Linen" if row in (0, 3) else "Leather", skin,
             plane="x", sides=20, fold=.002)
        return

    def guard_point(t, angle, relief=0):
        width = lerp(.065, .041, smooth(.33, .91, t))
        depth = lerp(.056, .036, smooth(.33, .91, t))
        return elbow.lerp(wrist,t) + Vector((0,math.cos(angle)*(width+relief),
                                             math.sin(angle)*(depth+relief)))

    plate = []
    for row in range(13):
        t = row / 12
        band = []
        for column in range(25):
            u = column / 24
            taper = 1 - math.sin(math.pi*u)
            length = lerp(.17+.072*taper, .92-.056*taper, t)
            angle = lerp(1.45,4.87,u)
            crown = .007*math.sin(math.pi*u)*math.sin(math.pi*t)
            point = guard_point(length,angle,crown)
            tone = .93 + .12*math.sin(math.pi*u) + .043*math.cos(t*15+u*9)
            band.append((point,skin(point),(u,t),tone))
        plate.append(band)
    art.rings(plate,lambda row,column: "BowguardEdge" if row in (0,11) or column in (0,23) else "BowguardLeather",
              wrapped=False,reverse=True)

    for center in (.39,.745):
        strap = []
        for row, delta in enumerate((-.050,-.032,.032,.050)):
            ring = []
            for column in range(24):
                angle = TAU*column/24
                point = guard_point(center+delta,angle,.008 if row in (0,3) else .012)
                ring.append((point,skin(point),(column/24,row/3),.90+.10*math.sin(angle*3)))
            strap.append(ring)
        art.rings(strap,lambda row,_: "BowguardEdge" if row in (0,2) else "Leather",reverse=True)
        clasp = [(center-.032,4.39),(center-.032,4.74),(center+.032,4.74),
                 (center+.032,4.39),(center-.032,4.39)]
        lock(art,[guard_point(t,angle,.016) for t,angle in clasp],.0038,.0023,"Thread",skin,density=1)

    for angle in (1.64,4.69):
        for t in (.28,.31,.49,.53,.57,.61,.65,.84):
            stitch = [guard_point(t-.012,angle-.025,.002),guard_point(t+.012,angle+.025,.002)]
            lock(art,stitch,.0027,.0012,"Thread",skin,density=1)


def sable_lamellar(art, neck, chest, depth, waist, spine):
    """Sable's teal flood-watch plates overlap and fasten with brass-colored ties."""
    rise = (neck.z - waist - .062) / 6
    plates = 10
    for course in range(6):
        base = waist + .011 + rise * course
        width = chest * lerp(.86, 1.105, math.sin((course + 1) / 8 * math.pi * .76))
        front = depth * lerp(1.07, 1.30, course / 5)
        for column in range(plates):
            angle = lerp(-1.29, 1.29, (column + .5) / plates)
            rows = []
            for level, overlap in [(0, .013), (.14, .017), (.78, .007), (1.0, .003)]:
                row = []
                for across in (-1.0, -.68, 0, .68, 1.0):
                    a = angle + across * .127 * lerp(.89, 1, level)
                    z = base + rise * 1.15 * level + .007 * across ** 2 - .005 * math.cos(a)
                    p = Vector(((width + overlap) * math.sin(a), .024 - (front + overlap) * math.cos(a), z))
                    pigment = .81 + .12 * (1 - across ** 2) + .19 * level + .07 * math.sin(course * 3 + column * 1.6)
                    row.append((p, spine(p), ((across + 1) / 2, level), pigment))
                rows.append(row)
            art.rings(rows, lambda i, j: "Thread" if i == 0 else "Steel", False)
            for offset in (-.061, .061):
                a = angle + offset
                top = Vector(((width + .014) * math.sin(a), .023 - (front + .013) * math.cos(a), base + rise * .78))
                lock(art, [top, top+Vector((.0006,-.0032,-.012))], .00215, .00175, "Thread", spine, .93, density=1)
    sable_watch_scarf(art, neck, chest, depth, spine)


def sable_watch_scarf(art, neck, chest, depth, spine):
    collar = []
    for level in range(5):
        t = level / 4
        row = []
        for column in range(33):
            u = column / 32
            angle = lerp(.47, TAU - .47, u)
            opening = max(0, math.cos(angle)) ** 5
            p = neck + Vector((math.sin(angle) * lerp(.090, .069, t),
                               -math.cos(angle) * lerp(.085, .065, t),
                               lerp(-.036, .052 - opening * .062, t)))
            row.append((p, spine(p), (u, t), .95 + .09 * math.sin(angle * 3 - t * 4)))
        collar.append(row)
    art.rings(collar, lambda i, j: "Linen" if i == 3 or j in (0, 31) else "Cloth", False)

    def pleat(t, angle):
        front = max(0, math.cos(angle))
        ridge = math.sin(t * TAU * 2.35 + angle * .58)
        x = (lerp(.068, chest * 1.01, t) + ridge * .007) * math.sin(angle)
        y = -(lerp(.061, depth * 1.48, t) + ridge * .010) * math.cos(angle) - .024 * t * front
        z = .016 - t * (.052 + front * .074) + .045 * math.sin(angle) * t
        p = neck + Vector((x, y, z))
        # Follow the curved plate rather than letting the lower fold cut through a course.
        across = min(1, abs(p.x) / (chest * 1.10 + .019))
        armor_front = .024 - (depth * 1.30 + .018) * math.sqrt(1 - across ** 2)
        drape = smooth(.19, .54, t) * smooth(.10, .52, front)
        p.y = min(p.y, lerp(p.y, armor_front - .024 - ridge * .004, drape))
        return p, ridge

    folds = []
    for level in range(19):
        t = level / 18
        row = []
        for column in range(64):
            u = column / 64
            p, ridge = pleat(t, TAU * u)
            row.append((p, spine(p), (u, t), .97 + .19 * ridge))
        folds.append(row)
    art.rings(folds, "Trim", reverse=True)

    anchor, _ = pleat(.84, -.67)
    anchor += Vector((.023, -.028, .014))

    def hanging_end(u, t, overlap):
        width = lerp(.026, .080 if overlap else .114, smooth(0, .84, t))
        crease = math.sin(u * TAU * 1.4 + t * 2.6)
        x = (u - .5) * width + (.038 if overlap else -.022) * t
        y = (.008 if overlap else -.013) - .027 * math.sin(t * math.pi * .9) + crease * .009 * t
        length = .275 if overlap else .214
        z = -length * t + (.020 - u * .048) * t ** 4
        return anchor + Vector((x, y, z)), crease

    for overlap in (True, False):
        end = []
        for level in range(19):
            t = level / 18
            row = []
            for column in range(13):
                u = column / 12
                p, crease = hanging_end(u, t, overlap)
                row.append((p, spine(p), (u, t), (.86 if overlap else 1.03) + .13 * crease))
            end.append(row)
        art.rings(end, "Trim", False, True)
        for index in range(15):
            u = (index + .5) / 15
            start, _ = hanging_end(u, .985, overlap)
            finish = start + Vector(((u - .5) * .012, -.006, -.012 - .004 * (index % 3)))
            lock(art, [start, finish], .0018, .0015, "Thread", spine, .94, density=2)

    def sew(u, t):
        p, _ = hanging_end(u, t, False)
        return p + Vector((0, -.0024, 0))

    for base, lean, height in ((.46, -.22, .51), (.57, .21, .60), (.69, .17, .39)):
        def stalk(part):
            return base + lean * part ** 1.6, .92 - height * part
        lock(art, [sew(*stalk(t)) for t in (0, .25, .50, .75, 1)], .0025, .0018, "SurveySeam", spine)
        for at, side in ((.33, -1), (.50, 1), (.71, -1)):
            u, t = stalk(at)
            lock(art, [sew(u, t), sew(u + side * .084, t - .051),
                       sew(u + side * .138, t - .146)], .0027, .0018, "SurveySeam", spine)

    def clasp(x, z, raise_by=0):
        return anchor + Vector((x * 1.21, -.017 - raise_by, z * 1.21))

    lock(art, [clasp(.015, .025), clasp(.004, .036, .002), clasp(-.005, .029, .004),
               clasp(.007, .014, .005), clasp(-.004, -.004, .003), clasp(-.029, -.042)], .012, .007,
         "Thread", spine)
    lock(art, [clasp(.003, .034), clasp(-.007, .035, .001), clasp(-.020, .032), clasp(-.040, .027)],
         .006, .0038, "Jewel", spine)
    for index in range(3):
        inset = .0045 * index
        lock(art, [clasp(.009 - inset, .005 - inset, .008), clasp(-.007 - inset, -.005 - inset, .010),
                   clasp(-.030 - inset, -.027 - inset, .006)], .004, .0033, "Jewel", spine)


def sable_shoulder(art, a, b, shoulder_radius, sleeve, side):
    for layer in range(4):
        for panel in range(6):
            center_angle = lerp(.09,3.41,(panel+.5)/6)
            rows=[]
            for index, height in [(0,.018),(1,.022),(2,.013),(3,.007)]:
                center=a.lerp(b, -.19+layer*.159+index*.055)
                row=[]
                for k in range(6):
                    turn=center_angle+lerp(-.26,.26,k/5)
                    rad=shoulder_radius*(1.12-.072*layer)+height
                    p=center+Vector((0,rad*math.cos(turn),rad*math.sin(turn)))
                    row.append((p,sleeve(p),(k/5,index/3),.82+.17*math.sin(k/5*math.pi)+.13*(3-index)/3))
                rows.append(row)
            art.rings(rows,lambda i,j:"Thread" if i==0 else "Steel",False,side=="r")


def oren_shoulder(art, upper, elbow, shoulder_radius, sleeve, side):
    for layer in range(3):
        guard = []
        for row in range(12):
            t = row / 11
            center = upper.lerp(elbow, -.20 + layer * .188 + t * .32)
            radius = shoulder_radius * (1.25 - .15 * layer) + .025 * math.sin(math.pi * t)
            ring = []
            for column in range(31):
                u = column / 30
                angle = lerp(.10, 3.66, u)
                lip = radius + .006 * math.cos(u * math.pi * 2)
                point = center + Vector((0, lip * math.cos(angle), lip * math.sin(angle)))
                dye = .86 + .16 * math.sin(math.pi * u) + .06 * math.cos(angle * 15 + t * 8 + layer * 2)
                ring.append((point, sleeve(point), (u, t), dye))
            guard.append(ring)
        art.rings(guard, lambda i, j: "Thread" if i in (0, 10) or j in (0, 29) else "Steel", False, side=="r")
        for column in (8, 22):
            rivet = guard[9][column][0]
            angle = lerp(.10, 3.66, column / 30)
            outward = Vector((0, math.cos(angle), math.sin(angle)))
            along = Vector((0, -outward.z, outward.y))
            button = []
            for height, radius in ((.002, .006), (.006, .004), (.009, .001)):
                ring = []
                for index in range(10):
                    turn = TAU * index / 10
                    spread = Vector((math.cos(turn) * radius, 0, 0)) + along * math.sin(turn) * radius
                    point = rivet + outward * height + spread
                    ring.append((point, sleeve(point), (index / 10, height / .01), .94))
                button.append(ring)
            art.rings(button, "Thread", reverse=True)


def tarin_observatory_coat(art, neck, chest, depth, spine):
    """Raise the observatory collar and fasten its chart-embroidered mantle."""
    collar = []
    for index in range(15):
        t = index / 14
        row = []
        for column in range(49):
            u = column / 48
            angle = lerp(.66, TAU - .66, u)
            back = (1 - math.cos(angle)) * .5
            flare = math.sin(t * math.pi * .55)
            point = Vector(((.073 + .052 * flare) * math.sin(angle),
                            neck.y - (.072 + .040 * flare) * math.cos(angle),
                            neck.z - .084 + t * (.163 + .018 * back)))
            tone = .91 + .11 * math.cos(angle * 7 + t * 5)
            row.append((point,spine(point),(u,t),tone))
        collar.append(row)
    art.rings(collar,lambda i,j:"Thread" if i in (1,13) or j in (0,47) else "Trim",False)

    def shoulder(point):
        reach = .36 * smooth(chest * .83, chest * 1.38, abs(point.x))
        pose = {joint: weight * (1 - reach) for joint, weight in spine(point).items()}
        pose["upperarm_l" if point.x > 0 else "upperarm_r"] = reach
        return pose

    def mantle(t, angle, raise_by=0.0):
        ripple = .008 * math.sin(7 * angle + 8 * t) * math.sin(math.pi * t)
        width = lerp(.087,chest*1.42,t) + ripple
        depth_span = lerp(.086,depth*1.39,t) + ripple
        dropping = .23 + .051 * abs(math.sin(angle)) + .05 * max(0,-math.cos(angle))
        return Vector(((width + raise_by) * math.sin(angle),
                       neck.y - (depth_span + raise_by) * math.cos(angle),
                       neck.z - .051 - t*dropping + .014*math.sin(angle*4)*t))

    fabric = []
    edge = .70
    for index in range(23):
        t = index / 22
        row = []
        for column in range(57):
            u = column / 56
            angle = lerp(edge,TAU-edge,u)
            point = mantle(t,angle)
            row.append((point,shoulder(point),(u,t),.91+.13*math.cos(t*8+angle*7)))
        fabric.append(row)
    art.rings(fabric,lambda i,j:"SurveySeam" if i==19 else "Thread" if i==21 or j in (0,55) else "Mantle",False,True)
    for direction in [-1,1]:
        for angle,radius in [(1.07,1.0),(1.48,.63)]:
            center=.69
            axis=angle*direction
            star=[]
            for index in range(17):
                phase=TAU*index/16
                length=radius*(1.0 if index%2==0 else .43)
                star.append(mantle(center+.13*math.cos(phase)*length,
                                   axis+.19*math.sin(phase)*length,.006))
            lock(art,star,.0024,.0017,"Thread",shoulder,density=1)
        stitches = [mantle(.70 + .065*math.sin(index*.71),direction*(.76+index*.068),.005)
                    for index in range(15)]
        lock(art,stitches,.0020,.0015,"Thread",shoulder)

    cravat = []
    for index in range(18):
        t = index / 17
        row = []
        for column in range(15):
            u = column / 14
            fold = .010 * math.cos(3.4 * u * TAU + t * 3)
            point = Vector(((u-.5)*lerp(.103,.177,t)+.012*t,
                            neck.y-lerp(.077,.165,t)-fold,
                            neck.z + .020 - t * .313 + .031*(2*u-1)**2))
            row.append((point,spine(point),(u,t),.91+.12*math.cos(3.4*u*TAU+t*3)))
        cravat.append(row)
    art.rings(cravat,lambda i,j:"SurveySeam" if i==16 else "Linen",False,True)
    knot=Vector((.013,neck.y-.089,neck.z-.034))
    lock(art,[knot+Vector((-.021,0,.013)),knot+Vector((0,-.014,0)),knot+Vector((.020,0,-.017))],
         .021,.012,"Linen",spine)

    pins=[]
    for side in (-1,1):
        center=mantle(.52,side*.89)+Vector((0,-.015,0))
        pins.append(center)
        rim=[]
        for radius,relief in [(.001,.007),(.021,.006),(.026,.010),(.031,.003)]:
            row=[]
            for index in range(24):
                angle=TAU*index/24
                point=center+Vector((radius*math.sin(angle),-relief,radius*math.cos(angle)))
                row.append((point,shoulder(point),(index/24,radius/.031),.94+.09*math.cos(angle*3)))
            rim.append(row)
        art.rings(rim,lambda i,j:"Trim" if i==0 else "Thread")
        for angle in (0,math.pi*.25,math.pi*.50,math.pi*.75):
            ray=Vector((.018*math.sin(angle),0,.018*math.cos(angle)))
            enamel=center+Vector((0,-.011,0))
            lock(art,[enamel-ray,enamel,enamel+ray],.0024,.0018,"Thread",shoulder)
    for length in (.062,.107):
        chain=[]
        for index in range(23):
            t=index/22
            sag=math.sin(math.pi*t)
            chain.append(pins[0].lerp(pins[1],t)+Vector((0,-.058*sag,-length*sag)))
        for point in chain[1:-1:2]:
            link=[point+Vector((.007*math.sin(a),.003*math.cos(a),.005*math.cos(a))) for a in (TAU*i/9 for i in range(10))]
            lock(art,link,.0018,.0016,"Thread",shoulder,density=1)
        lock(art,chain,.0023,.0021,"Thread",shoulder,.88,density=1)


def meret_surgeon_coat(art, neck, chest, depth, waist, spine, collar_weight):
    collar = []
    for index in range(8):
        t = index / 7
        row = []
        for column in range(35):
            u = column / 34
            angle = lerp(.66, TAU - .66, u)
            p = Vector((lerp(.071, .091, t) * math.sin(angle), neck.y - lerp(.062, .070, t) * math.cos(angle),
                        neck.z - .041 + t * (.102 - .031 * math.cos(angle))))
            row.append((p, collar_weight(p), (u,t), .89+.115*t))
        collar.append(row)
    art.rings(collar, lambda i,j: "Linen" if i == 6 or j in (0,33) else "Cloth", False)
    placket = []
    for index in range(13):
        t = index / 12
        row = []
        for column in range(9):
            u = column / 8
            p = Vector(((u-.5)*lerp(.100,.053,t), -.070-.074*smooth(0,.71,t)+.008*math.cos(u*TAU+t),
                        neck.z+.014-.214*t))
            row.append((p, spine(p), (u,t), .91+.08*math.sin(u*8+t*2)))
        placket.append(row)
    art.rings(placket, "Linen", False)
    def sling_point(t, u, relief=0):
        width = lerp(.080,.135,smooth(.31,.94,t))
        return Vector((
            chest*lerp(.95,-.60,t) + (u-.5)*width,
            -.089-depth*.10-.068*math.sin(t*math.pi*.83)
            + .036*(1-smooth(0,.23,t))-.011*math.sin(u*math.pi)-relief,
            lerp(neck.z-.041,waist-.029,t)+.026*(u-.5),
        ))

    def sling_skin(point):
        shoulder = .34*smooth(neck.z-.16,neck.z-.055,point.z)*smooth(chest*.74,chest*1.18,point.x)
        skin = {joint: weight*(1-shoulder) for joint,weight in spine(point).items()}
        skin["upperarm_l"] = shoulder
        return skin

    # Take the facing over her shoulder so it reads as a carrying strap in profile.
    sling = []
    for index in range(8):
        t = index/8
        row = []
        for column in range(13):
            u = column/12
            point = sling_point(0,u)
            point += Vector((-.018*(1-t),lerp(.164,0,t),.038*math.sin(t*math.pi)))
            row.append((point,sling_skin(point),(u,t-.90),.83+.14*math.sin(u*math.pi)))
        sling.append(row)
    for index in range(24):
        t = index/23
        row=[]
        for column in range(13):
            u = column/12
            point=sling_point(t,u)
            row.append((point,sling_skin(point),(u,t),.83+.15*math.sin(u*math.pi)))
        sling.append(row)
    art.rings(sling,lambda i,j:"Leather" if j in (0,11) else "Trim",False)

    # The clinic's leaf embroidery runs down the upper facing.
    def stitch(t,u):
        return sling_point(t,u,.004)
    def stem_u(t):
        return .49+.045*math.sin((t-.11)*14)
    stem = [stitch(t,stem_u(t)) for t in (.085,.134,.190,.244,.301,.362,.405)]
    lock(art,stem,.0016,.0015,"SurveySeam",sling_skin,1.0,density=1)
    for index in range(6):
        t = .143 + index*.043
        side = -1 if index % 2 else 1
        u = stem_u(t)
        leaf = [stitch(t,u),stitch(t-.021,u+.16*side),stitch(t-.044,u+.28*side)]
        lock(art,leaf,.0039,.0018,"SurveySeam",sling_skin,1.0,density=1)

    medicines = sling_point(14/23,.50) + Vector((.018,-.028,-.014))
    for offset, radius in [(-.030,.020),(.017,.0155)]:
        center=medicines+Vector((offset,0,.028*offset))
        dye="MedicineGlass" if offset>0 else "Jewel"
        tube(art,[(center+Vector((0,0,z)),w,w*.71) for z,w in [(-.041,radius*.62),(-.036,radius),
                    (.021,radius),(.031,radius*.61),(.043,radius*.61),(.048,radius*.56)]],
             lambda i,j:"Leather" if i==3 else "SurveySeam" if i==4 else dye,spine,sides=14)
    pocket=[]
    for row in range(12):
        v=row/11
        t=lerp(.54,.80,v)
        edge=lerp(.09,.18,smooth(.60,1,v))
        cells=[]
        for column in range(13):
            u=column/12
            bulge=.036*(math.sin(u*math.pi)**.68)*(1-smooth(.50,1,v))
            point=sling_point(t,lerp(edge,1-edge,u),.002+bulge)
            cells.append((point,spine(point),(u,v),.81+.18*math.sin(u*math.pi)))
        pocket.append(cells)
    art.rings(pocket,lambda i,j:"SurveySeam" if i==0 else "Leather" if j in (0,11) else "Trim",False)
    center=sling_point(19/23,.50)+Vector((-.008,-.038,-.015))
    for offset, height in [(-.009,.019),(.014,-.012)]:
        r=center+Vector((.015*offset,offset,height))
        tube(art,[(r+Vector((x,0,0)),w,w*.86) for x,w in [(-.036,.015),(-.030,.020),(.033,.020),(.041,.015)]],
             lambda i,j:"Trim" if i==2 else "Linen",spine,plane="x",sides=14)
    shear=sling_point(11/23,.50)+Vector((.019,-.019,.014))
    for side in (-1,1):
        loop=[shear+Vector((side*(.011+.008*math.sin(a)),0,.024+.009*math.cos(a)))
              for a in (TAU*i/11 for i in range(12))]
        lock(art,loop,.0026,.0022,"Thread",spine,density=1)
        lock(art,[shear+Vector((side*.011,0,.019)),shear,shear+Vector((-side*.006,-.003,-.027))],
             .0032,.0017,"Steel",spine)


def tem_mantle_shoulders(art, upper, elbow, sleeve_radius, sleeve_skin):
    mantle = []
    for index in range(13):
        t = index/12
        row = []
        for column in range(25):
            u = column/24
            angle = lerp(-.38, math.pi+.36, u)
            end = .43 + .17*math.sin(angle)
            center = upper.lerp(elbow, lerp(-.31, end, t))
            fall = .006*math.sin(angle*5-t*6)*math.sin(math.pi*t)
            radius = sleeve_radius*lerp(.76, 1.03, smooth(0,.36,t)) + .009 + fall
            p = center + Vector((0, radius*math.cos(angle), radius*math.sin(angle)))
            row.append((p,sleeve_skin(p),(u,t),.93+.10*math.sin(angle*9+t*4)))
        mantle.append(row)
    art.rings(mantle,lambda i,j:"Trim" if i in (9,10) else "Thread" if i==11 else "Mantle",False,elbow.x<upper.x)


def tem_wayfarer_cowl(art, neck, chest, depth, waist, torso, spine):
    def fold(t, u, relief=0):
        opening = lerp(.31, .54, t)
        angle = lerp(opening, TAU-opening, u)
        front = max(0, math.cos(angle))
        back = max(0, -math.cos(angle))
        shoulder = abs(math.sin(angle))
        drop = .106 + .114 * front ** 2 + .090 * shoulder ** 2 + .074 * back
        scallop = .009 * math.cos(8*angle + 6*t) * math.sin(t*math.pi)
        width = lerp(.075, chest*(1.17+.23*shoulder), t) + scallop
        radius = lerp(.073, depth*(1.23+.14*front+.22*back), t) + scallop
        return Vector(((width+relief)*math.sin(angle), neck.y-(radius+relief)*math.cos(angle),
                       neck.z+.046+.034*back-t*drop+.013*math.cos(5*angle+t*5)*math.sin(math.pi*t)))

    def shoulder_skin(point):
        arm = .62 * smooth(chest*.78, chest*1.36, abs(point.x))
        skin = {joint: weight*(1-arm) for joint, weight in spine(point).items()}
        skin["upperarm_l" if point.x>0 else "upperarm_r"] = arm
        return skin

    cowl = []
    for index in range(19):
        t = index/18
        row = []
        for column in range(51):
            u = column/50
            p = fold(t,u)
            row.append((p,shoulder_skin(p),(u,t),.91+.13*math.cos(u*42+t*9)))
        cowl.append(row)
    art.rings(cowl,lambda i,j:"Thread" if i==17 or j in (0,49) else "Trim" if i>=15 else "Mantle",False,True)
    for index in range(10):
        begin = .027 + index*.096
        line = []
        for column in range(11):
            t = column/10
            line.append(fold(.89-.113*math.sin(t*math.pi*1.46),begin+t*.081,.005))
        lock(art,line,.0041,.0030,"SurveySeam",shoulder_skin,1.03,density=1)
    # A compact toggle crosses the opening over the linen undershirt.
    left, right = fold(.56,.02,.012), fold(.59,.98,.012)
    tie = [left,(left+right)*.5 + Vector((.010,-.013,-.015)),right]
    lock(art,tie,.0057,.0047,"Thread",spine)
    undershirt = []
    for band in range(14):
        t = band/13
        row = []
        for column in range(9):
            u = column/8
            p = Vector(((u-.5)*lerp(.081,.030,t),neck.y-lerp(.106,depth*1.16,t)-.012*math.sin(t*math.pi),
                        lerp(neck.z-.016,waist+.049,t)))
            row.append((p,spine(p),(u,t),.87+.12*math.sin(u*12+t*3)))
        undershirt.append(row)
    art.rings(undershirt,"Linen",False)
    strap = []
    for index in range(16):
        t = index/15
        row = []
        z = lerp(neck.z-.091,waist-.018,t)
        for column in range(7):
            u = column/6
            x = lerp(.111,-.114,t)+(u-.5)*.041
            front = bodice_front_y(torso,x,z,neck.y-.080)
            p = Vector((x,front-.019-.003*math.sin(u*math.pi),z))
            row.append((p,spine(p),(u,t),.93+.09*math.sin(u*math.pi*2+t*3)))
        strap.append(row)
    art.rings(strap,lambda i,j:"Thread" if j in (0,5) else "Leather",False,True)


def linnet_tally(art, surface, skin, t, u, height, gap):
    for mark in range(4):
        column=u+(mark-1.5)*gap
        line=[surface(t-height,column-gap*.14,.0038),
              surface(t,column,.0041),
              surface(t+height,column+gap*.14,.0038)]
        lock(art,line,.0017,.0013,"ScarfStripe",skin,density=1)
    slash=[surface(t+height*.71,u-gap*1.95,.0048),
           surface(t,u,.0050),surface(t-height*.71,u+gap*1.95,.0048)]
    lock(art,slash,.0018,.0015,"ScarfStripe",skin,density=1)


def linnet_shoulder_stole(art, upper, elbow, radius, sleeve, side):
    def facing(t,u,relief=0.0):
        angle=lerp(.27,3.52,u)
        center=upper.lerp(elbow,lerp(-.29,.60-.13*math.cos(angle-.40),t))
        fall=.007*math.sin(5*angle+t*6)*math.sin(t*math.pi)
        drape=radius*lerp(.76,1.10,smooth(0,.62,t))+.010+fall+relief
        return center+Vector((0,drape*math.cos(angle),drape*math.sin(angle)))
    cloth=[]
    for index in range(17):
        t=index/16
        row=[]
        for column in range(31):
            u=column/30
            point=facing(t,u)
            row.append((point,sleeve(point),(u,t),.87+.15*math.sin(t*8+u*12)))
        cloth.append(row)
    art.rings(cloth,lambda i,j:"DressBinding" if i in (14,15) or j in (0,29) else "Mantle",False,side=="r")
    for u in (.61,.83):
        linnet_tally(art,facing,sleeve,.78,u,.086,.019)


def linnet_reader_layers(art, neck, chest, depth, waist, spine):
    for side in (-1,1):
        neckline = []
        for index in range(13):
            t = index / 12
            row = []
            for column in range(11):
                u = column / 10
                edge = u-.5
                x = side*(lerp(.055,-.051,t)+.036*edge)
                y = neck.y-lerp(.055,.151,t)-.008*math.sin(t*math.pi)-.004*math.cos(u*8)-.004*(side+1)
                z = neck.z+lerp(.046,-.075,t)-.047*edge
                p = Vector((x,y,z))
                row.append((p,spine(p),(u,t),.87+.145*math.cos(u*9+t*3.6)))
            neckline.append(row)
        art.rings(neckline,"Linen",False,side>0)

    def fold(t, u, relief=0):
        angle = lerp(-.83,TAU-.89,u)
        shoulder = math.sin(angle)**2
        front = max(0,math.cos(angle))
        drop = .115 + .119*front**2 + .041*math.cos(angle+.81)
        width = lerp(.075,chest*(1.16-.49*shoulder**2),t)
        radius = lerp(.075,depth*1.31,t)
        pleat = .0069*math.sin(6*angle+8*t)*math.sin(math.pi*t)
        return Vector(((width+relief)*math.sin(angle), neck.y-(radius+relief)*math.cos(angle),
                       neck.z+.023-t*drop + .052*shoulder*t + pleat))

    cowl = []
    for index in range(15):
        t = index / 14
        row = []
        for column in range(60):
            u = column / 59
            p = fold(t,u)
            row.append((p,spine(p),(u,t),.89+.16*math.sin(u*19+t*9)))
        cowl.append(row)
    art.rings(cowl,lambda i,j:"Thread" if i==13 else "Trim",False,True)

    for side in (-1,1):
        def front_stole(t,u,relief=0.0):
            quilt=.004*math.cos(u*math.pi*2+t*3)
            return Vector((
                side*lerp(.111,.076,t)+(u-.5)*lerp(.055,.067,t),
                neck.y-depth*(1.13+.14*math.sin(t*2.33))+quilt-relief,
                lerp(neck.z-.159,waist-.094,t)+(u-.5)*.018*side,
            ))
        stole=[]
        for index in range(21):
            t=index/20
            row=[]
            for column in range(11):
                u=column/10
                point=front_stole(t,u)
                row.append((point,spine(point),(u,t),.85+.16*math.cos(u*8+t*2)))
            stole.append(row)
        art.rings(stole,lambda i,j:"DressBinding" if j in (0,9) or i==19 else "Mantle",False)
        for position in (.19,.40,.61,.82):
            linnet_tally(art,front_stole,spine,position,.50,.045,.115)

    clasp = fold(.70,.045,.010)
    for radius,shade in [(.023,"Thread"),(.016,"Leather")]:
        line = [clasp+Vector((radius*math.sin(a),.003*math.cos(a),radius*math.cos(a)))
                for a in (TAU*i/17 for i in range(18))]
        lock(art,line,.0031,.0024,shade,spine,density=1)
    for offset in [Vector((0,0,1)),Vector((1,0,0)),Vector((0,0,-1)),Vector((-1,0,0))]:
        lock(art,[clasp+Vector((0,-.002,0)),clasp+offset*.013],
             .0034,.0024,"Thread",spine,density=3)

    # A soft leather case holds the pocket register against their belt.
    case=Vector((.036,-depth*1.31,waist-.051))
    def belt_skin(_point):
        return weights("pelvis","pelvis")
    tube(art,[(case+Vector((0,0,z)),w,d) for z,w,d in
              [(-.066,.014,.008),(-.060,.046,.019),(-.046,.054,.024),
               (.018,.054,.021),(.031,.047,.013),(.037,.016,.006)]],
         lambda i,j:"SashSeam" if i in (0,3) else "Leather",belt_skin,sides=21,fold=.0016)
    clasp=case+Vector((0,-.022,.005))
    tube(art,[(clasp+Vector((0,0,z)),.009,.004) for z in (-.006,0,.006)],"Thread",belt_skin,sides=12)


def arden_padded_jack(art, neck, waist, torso, spine):
    def panel(t, a, relief=0.0):
        roundness = .016*math.cos(a)*smooth(.38,1,t)
        height = lerp(waist-.046,neck.z-.074+roundness,t)
        for lower,upper in zip(torso,torso[1:]):
            if height<=upper[0][2]:
                break
        fraction = (height-lower[0][2])/(upper[0][2]-lower[0][2])
        width = lerp(lower[1],upper[1],fraction)
        radius = lerp(lower[2],upper[2],fraction)
        center = lerp(lower[0][1],upper[0][1],fraction)
        return Vector(((width+relief)*math.sin(a),center-(radius+relief)*math.cos(a),height))
    shell = []
    for index in range(22):
        t = index/21
        row = []
        for column in range(49):
            u = column/48
            a = lerp(-1.56,1.56,u)
            padding = .010*math.sin(6*math.pi*u)**2+.003*math.cos(3.7*t+a)
            p = panel(t,a,.016+padding)
            row.append((p,spine(p),(u,t),.84+.18*math.cos(5*math.pi*u)**2+.034*math.sin(17*t+a)))
        shell.append(row)
    art.rings(shell,lambda i,j:"Leather" if j in (0,47) or i in (0,20) else "Cloth",False)
    for angle in [-1.22,-.83,-.41,.41,.83,1.22]:
        seam=[panel(t,angle,.021) for t in (i/17 for i in range(18))]
        lock(art,seam,.0038,.0026,"Leather",spine,density=1)
        for height in [.13,.28,.43,.58,.73,.88]:
            edge = panel(height,angle+.054,.030)
            tube(art,[(edge+Vector((0,0,z)),r,r*.58) for z,r in [(-.003,.0029),(0,.0056),(.003,.0028)]],
                 "Thread",spine,sides=8)
    for height in [.29,.54,.79]:
        strap = []
        for index in range(21):
            u = index/20
            angle = lerp(-1.20,1.20,u)
            row = []
            for column in range(5):
                v=column/4
                t=height+(v-.5)*.101+.029*math.cos(angle)
                p=panel(t,angle,.026+.009*math.sin(math.pi*u)+.002*math.sin(math.pi*v))
                row.append((p,spine(p),(v,u),.80+.141*math.sin(math.pi*v)))
            strap.append(row)
        art.rings(strap,lambda i,j:"SashSeam" if j in (0,3) else "Leather",False,True)
        clasp = panel(height+.028,.056,.044)
        corners = [(-.024,-.012),(.024,-.012),(.024,.012),(-.024,.012),(-.024,-.012)]
        line = [clasp+Vector((x,-.004,z)) for x,z in corners]
        for first,last in zip(line,line[1:]):
            lock(art,[first,last],.0047,.0037,"Thread",spine,1.04)
        lock(art,[clasp+Vector((-.022,-.008,0)),clasp+Vector((.022,-.008,.001))],
             .0029,.0028,"Thread",spine,density=2)
    folded = []
    for index in range(13):
        t = index/12
        row = []
        for column in range(41):
            u = column/40
            a = lerp(lerp(.23,.66,t),TAU-lerp(.26,.68,t),u)
            front = smooth(.10, .83, math.cos(a))
            roll = math.sin(math.pi*smooth(.70,1,t))
            width = lerp(.131,.079,t)+.009*roll
            radius = lerp(.092,.065,t)+.024*front*(1-t)+.007*roll
            height = neck.z+lerp(-.072,.048,t)-front*lerp(.056,.027,t)
            p = Vector((width*math.sin(a),lerp(.026,neck.y,t)-radius*math.cos(a),height))
            row.append((p,spine(p),(u,t),.86+.15*t+.050*math.cos(15*u+5*t)))
        folded.append(row)
    art.rings(folded,lambda i,j:"Linen" if i>=10 or j in (0,39) else "SashSeam" if i==9 else "Leather",False)


def arden_shoulder_binding(art, a, b, radius, sleeve, side):
    def binding(t, angle, relief=0):
        center = a.lerp(b,lerp(-.11,.32,t))
        size = radius*(.90+.17*math.sin(math.pi*t*.90))+relief
        return center+Vector((0,size*.98*math.cos(angle),size*math.sin(angle)))
    leather = []
    for across in range(9):
        t = across/8
        row = []
        for index in range(29):
            u = index/28
            angle = lerp(.51,3.51,u)
            point = binding(t,angle)
            row.append((point,sleeve(point),(u,t),.91+.09*math.sin(math.pi*t)+.04*math.cos(u*11)))
        leather.append(row)
    art.rings(leather,lambda i,j:"SashSeam" if i==7 or j in (0,27) else "Leather",False,side=="r")
    for angle in [1.2,1.61,2.02,2.43,2.84,3.25]:
        rivet = [binding(.79,angle-.037,.003),binding(.79,angle,.007),binding(.79,angle+.037,.003)]
        lock(art,rivet,.0036,.0033,"Thread",sleeve,density=1)


def bodice_front_y(torso, x, z, fallback):
    for lower, upper in zip(torso, torso[1:]):
        center, width, depth = lower
        top, top_width, top_depth = upper
        if z <= top[2]:
            t = max(0, (z - center[2]) / (top[2] - center[2]))
            radius = lerp(width, top_width, t)
            angle = min(.98, abs(x) / radius)
            return lerp(center[1], top[1], t) - lerp(depth, top_depth, t) * math.sqrt(1 - angle * angle)
    return fallback


def imperial_reader_mantle(art, neck, chest, depth, waist, torso, spine, collar_weight):
    """Set the reader's standing collar, shoulder cloth and brass fastening."""
    collar = []
    for row in range(13):
        t = row/12
        band = []
        for column in range(37):
            u = column/36
            a = lerp(.29,TAU-.29,u)
            radius = lerp(.075,.064,t) + .006*smooth(.79,1,t)
            p = Vector((radius*math.sin(a),neck.y-(radius-.004)*math.cos(a),
                        neck.z+lerp(-.036,.055,t)-.014*t*max(0,math.cos(a))))
            band.append((p,collar_weight(p),(u,t),.91+.11*t))
        collar.append(band)
    art.rings(collar,lambda i,j:"Thread" if i==11 or j in (0,35) else "Trim",False)

    def mantle_point(t, a):
        front = max(0,math.cos(a))
        folds = .010*math.sin(a*8-t*7)*math.sin(t*math.pi)
        width = lerp(.071,chest*1.22,t) + folds
        length = lerp(.071,depth*(1.27+.17*front),t) + folds
        drop = .116+.138*front+.060*max(0,-math.cos(a))
        return Vector((width*math.sin(a),neck.y-length*math.cos(a),
                       neck.z+.006-t*drop+.013*t*math.cos(a*4)))

    cloak = []
    for row in range(22):
        t = row/21
        panel = []
        opening = lerp(.34,.64,t)
        for column in range(57):
            u = column/56
            a = lerp(opening,TAU-opening,u)
            p = mantle_point(t,a)
            upper = "upperarm_l" if p.x>=0 else "upperarm_r"
            arm = .52*smooth(chest*.78,chest*1.19,abs(p.x))
            dye = .93+.12*math.sin(a*7-t*9)+.06*math.cos(a*16+t*13)
            panel.append((p,weights("spine_03",upper,arm),(u,t),dye))
        cloak.append(panel)
    art.rings(cloak,lambda i,j:"Thread" if i==19 or j in (1,54) else
              "ScarfStripe" if i>=18 or j in (0,2,53,55) else "Mantle",False,True)

    def front(x, z, relief):
        return Vector((x,bodice_front_y(torso,x,z,neck.y-.055)-relief,z))

    facing = []
    for row in range(19):
        t = row/18
        section = []
        for column in range(11):
            u = column/10
            x = lerp(-1,1,u)*lerp(.043,.048,smooth(0,.47,t))
            z = lerp(neck.z-.045,waist-.005,t)
            p = front(x,z,.013+.004*math.sin(u*math.pi*3)**2)
            section.append((p,spine(p),(u,t),.96+.10*math.sin(u*math.pi*6)))
        facing.append(section)
    art.rings(facing,lambda i,j:"Thread" if j in (0,9) else "ScarfStripe" if j in (1,8) else "Trim",False)

    clasp = mantle_point(.87,.68)
    fastenings = []
    for side in (-1,1):
        center = Vector((side*clasp.x,clasp.y-.010,clasp.z))
        fastenings.append(center)
        medallion = []
        for row,(radius,lift) in enumerate(((.001,.010),(.018,.012),(.024,.007),(.029,.002))):
            ring = []
            for column in range(24):
                a = TAU*column/24
                relief = .003*math.cos(a*8) if row==1 else 0
                p = center+Vector((radius*math.sin(a),-lift-relief,radius*math.cos(a)))
                ring.append((p,weights("spine_03","spine_03"),(column/24,row/3),.89+.15*math.cos(a*8)))
            medallion.append(ring)
        art.rings(medallion,lambda i,j:"Thread" if i!=1 else "BurnishedBrass")

    chain = []
    for index in range(19):
        t = index/18
        p = fastenings[0].lerp(fastenings[1],t)
        fall = math.sin(t*math.pi)
        p -= Vector((0,.032*fall+.010,.043*fall))
        chain.append(p)
    clasp_weight = lambda p:weights("spine_03","spine_03")
    lock(art,chain,.0033,.0030,"BurnishedBrass",clasp_weight,density=1)
    for p in chain[1:-1:2]:
        lock(art,[p+Vector((-.005,0,.003)),p+Vector((0,-.003,-.004)),p+Vector((.005,0,.003))],
             .0024,.0017,"Thread",clasp_weight,density=2)


def imperial_warden_vestments(art, neck, chest, waist, torso, spine, collar_weight):
    """Lay a folded ivory throat wrap over the chapel's red and gold stole."""
    wrap = []
    for index in range(19):
        t = index/18
        row = []
        for column in range(48):
            a = TAU*column/48
            crease = math.cos((t*3.1+.16*math.sin(a-.2))*TAU)
            radius = lerp(.084,.060,smooth(0,1,t))+.0035*crease
            front = max(0,math.cos(a))
            p = Vector((radius*math.sin(a),neck.y-(radius+.004*front)*math.cos(a),
                        neck.z+lerp(-.062,.061,t)+.015*math.sin(a+.4)*(1-t)))
            row.append((p,collar_weight(p),(column/48,t),.95+.10*crease))
        wrap.append(row)
    art.rings(wrap,lambda i,j:"LinenSeam" if i in (4,10,16) else "Linen")

    def cloth_point(t, u, side, relief=0.0):
        shoulder = chest*lerp(.46,.43,t)
        width = lerp(.045,.060,t)
        x = side*(shoulder+width*(u-.5)+.022*math.sin(math.pi*t))
        z = lerp(neck.z-.068,waist-.007,t)-.025*u*(1-t)
        fullness = .012+.006*math.sin(math.pi*u)+.003*math.sin(t*13+u*4)
        y = bodice_front_y(torso,x,z,neck.y-.056)-fullness-relief
        return Vector((x,y,z))

    for side in (-1,1):
        stole = []
        for index in range(23):
            t = index/22
            row = []
            for column in range(13):
                u = column/12
                p = cloth_point(t,u,side)
                dye = .90+.12*math.sin(t*9+u*6)+.047*math.cos(u*17-t*6)
                row.append((p,spine(p),(u,t),dye))
            stole.append(row)
        art.rings(stole,lambda i,j:"Thread" if j in (1,10) else "ScarfStripe" if j in (0,11) else "Trim",False,side>0)
        for t in (.49,.66,.83):
            diamond = [cloth_point(t+shift,u,side,.0025)
                       for shift,u in [(-.036,.5),(0,.29),(.048,.5),(0,.71),(-.036,.5)]]
            lock(art,diamond,.0020,.0013,"Thread",spine,density=1)

        center = cloth_point(.25,.49,side,.018)
        rings = []
        for index,(radius,lift) in enumerate(((.001,.010),(.019,.011),(.026,.006),(.031,0.0))):
            band = []
            for column in range(32):
                a = TAU*column/32
                relief = .0035*math.cos(a*8) if index==1 else 0.0
                p = center+Vector((radius*math.sin(a),-lift-relief,radius*math.cos(a)))
                band.append((p,spine(p),(column/32,index/3),.91+.11*math.cos(a*8)))
            rings.append(band)
        art.rings(rings,lambda i,j:"BurnishedBrass" if i==1 else "Thread")


def imperial_vanguard_wrap(art, neck, chest, depth, waist, torso, spine, collar_weight):
    def breastplate(t, u, relief=0.0):
        shoulder = abs(u)
        x = u*chest*lerp(.79,1.04,math.sin(math.pi*t*.76))
        z = lerp(waist+.003+.052*shoulder,neck.z-.053-.051*shoulder,t)
        y = bodice_front_y(torso,x,z,neck.y-.076)
        rib = .012*math.cos(math.pi*u*.5)**1.3+.014*math.sin(math.pi*t)
        return Vector((x,y-.022-rib-relief,z))

    plate = []
    for layer in range(22):
        t = layer/21
        row = []
        for column in range(43):
            u = column/21-1
            point = breastplate(t,u)
            dye = .96+.14*math.cos(u*4)*math.sin(t*math.pi)+.058*math.sin(u*18+t*31)
            row.append((point,spine(point),(column/42,t),dye))
        plate.append(row)
    art.rings(plate,lambda i,j:"BurnishedBrass" if i in (0,19) or j in (0,41) else "Steel",wrapped=False)
    for side in (-1,1):
        fillet = [breastplate(t,side*(.63-.14*math.sin(t*math.pi)),.003) for t in (i/20 for i in range(21))]
        lock(art,fillet,.0023,.0016,"BurnishedBrass",spine,density=1)
        for i in range(4):
            t=.24+i*.105
            u=side*(.63-.14*math.sin(t*math.pi))
            blade = [breastplate(t,u,.002),breastplate(t+.031,u+side*.101,.004),
                     breastplate(t+.084,u+side*.164,.002)]
            lock(art,blade,.0030,.0018,"Thread",spine,density=2)

    def wrap(t, angle, relief=0.0):
        front = max(0, math.cos(angle))
        ripple = math.sin(t*18+angle*2+math.cos(angle)*.7)*math.sin(math.pi*t)
        shoulder = abs(math.sin(angle))
        width = lerp(chest*1.13,.077,t)+ripple*.007+relief
        reach = lerp(depth*(.95+.53*front),.071,t)+ripple*.009+relief
        bottom = -.127-.074*front-.021*math.sin(angle-.65)
        top = .032+.023*shoulder
        return Vector((width*math.sin(angle),neck.y-reach*math.cos(angle),neck.z+lerp(bottom,top,t)))

    sections = []
    for layer in range(22):
        t = layer/21
        row = []
        for column in range(61):
            u = column/60
            angle = lerp(.39,TAU-.21,u)
            point = wrap(t,angle)
            dye = .95+.12*math.sin(t*17+angle*1.7)+.045*math.cos(11*angle+2*t)
            row.append((point,collar_weight(point),(u,t),dye))
        sections.append(row)
    art.rings(sections,lambda i,j:"BurnishedBrass" if i in (1,19) or j in (0,59) else
              "ScarfStripe" if i in (4,5,11,12) else "Trim",wrapped=False)

    def belt(t, u, relief=0.0):
        x = chest*lerp(-.75,.44,t)+.057*u
        z = lerp(neck.z-.129,waist-.032,t)+.03*u
        y = bodice_front_y(torso,x,z,neck.y-.073)
        return Vector((x,y-.058-relief-.007*math.cos(math.pi*u),z))

    strap = []
    for layer in range(24):
        t = layer/23
        row = []
        for column in range(9):
            u = column/8-.5
            point = belt(t,u)
            row.append((point,spine(point),(u+.5,t),.91+.14*math.cos(13*u+17*t)))
        strap.append(row)
    art.rings(strap,lambda i,j:"BurnishedBrass" if j in (0,7) else "Leather",False)
    buckle = [belt(t,u,.006) for t,u in ((.29,-.41),(.29,.41),(.39,.41),(.39,-.41),(.29,-.41))]
    for start,end in zip(buckle,buckle[1:]):
        lock(art,[start,start.lerp(end,.5),end],.0028,.0024,"BurnishedBrass",spine,density=1)

    center = wrap(.21,TAU-.61,.024)
    boss = []
    for radius,lift in ((.002,.019),(.014,.019),(.022,.017),(.026,.013),(.029,.008),(.030,0.0)):
        row = []
        for column in range(32):
            angle = TAU*column/32
            point = center+Vector((radius*math.sin(angle),-lift,radius*math.cos(angle)))
            row.append((point,spine(point),(column/32,radius/.030),.94+.15*math.cos(angle*8)))
        boss.append(row)
    art.rings(boss,lambda i,j:"ScarfStripe" if i==2 else "BurnishedBrass",reverse=True)
    for arm in range(4):
        angle = arm*math.pi*.5
        mark = [center+Vector((r*math.sin(a),-.021,r*math.cos(a))) for r,a in
                ((.014,angle-.26),(.007,angle),(.014,angle+.26))]
        lock(art,mark,.0018,.0013,"Thread",spine,density=2)

def imperial_duelist_clothes(art, neck, chest, depth, waist, torso, spine, collar_weight, keeper=False):
    """Place the wrap and the shoulder strap over the standing collar."""
    collar = []
    for layer in range(14):
        t = layer/13
        row = []
        for column in range(51):
            u = column/50
            angle = lerp(.61, TAU-.53, u)
            lapel = abs(math.sin(angle))**2
            spread = lerp(.073,.100+.024*lapel,t)
            height = .131-.042*max(0,math.cos(angle))+.013*math.sin(angle)
            p = Vector((spread*math.sin(angle),neck.y-lerp(.074,.082,t)*math.cos(angle),neck.z-.037+height*t))
            row.append((p,collar_weight(p),(u,t),.90+.14*t+.053*math.sin(u*20-t*8)))
        collar.append(row)
    rim, facing = ("LinenSeam", "Linen") if keeper else ("BurnishedBrass", "CollarFacing")
    art.rings(collar,lambda i,j:rim if i==12 or j in (0,49) else facing,wrapped=False)

    def wrap(t, angle):
        front = max(0,math.cos(angle-.26))
        fold = (.007*math.cos(t*TAU*2.7-angle*1.5)+.0024*math.sin(angle*9+t*15))*math.sin(t*math.pi)**.46
        width = lerp(.077,chest*.95,t)+fold
        reach = lerp(.078,depth*(1.13+.17*front),t)+fold
        z = neck.z+lerp(.019,-.091,t)-.112*t*front**2+.026*t*math.sin(angle)
        x = width*math.sin(angle)+.010*t
        y = lerp(neck.y,.020,t)-reach*math.cos(angle)
        lining = bodice_front_y(torso,x,z,neck.y-.076)-.014-abs(fold)
        y = lerp(y,min(y,lining),smooth(.24,.64,math.cos(angle)))
        return Vector((x,y,z))

    layers = []
    for layer in range(25):
        t = layer/24
        row = []
        for column in range(60):
            u = column/60
            angle = u*TAU
            p = wrap(t,angle)
            dye = .89+.14*math.cos(t*TAU*2.7-angle*1.5)+.043*math.sin(angle*9+t*11)
            row.append((p,collar_weight(p),(u,t),dye))
        layers.append(row)
    art.rings(layers,lambda i,j:"WrapHem" if i in (0,22) else "WrapWool",reverse=True)

    if keeper:
        apron = []
        for layer in range(18):
            t = layer/17
            row = []
            for column in range(21):
                u = column/20-.5
                x = chest*u*lerp(1.06,1.40,t)
                z = lerp(neck.z-.249,waist-.092,t)+.042*u*u*(1-t)
                gather = .008*math.cos(21*u+.8)*(1-t)
                y = bodice_front_y(torso,x,z,neck.y-.068)-.031-gather
                p = Vector((x,y,z))
                row.append((p,spine(p),(u+.5,t),.88+.15*math.sin(17*u+2*t)**2))
            apron.append(row)
        art.rings(apron,lambda i,j:"Thread" if i==1 or j in (0,19) else "SwordLeather",wrapped=False)
        clasp = wrap(.60,.60)+Vector((0,-.013,0))
        plate = [(clasp+Vector((0,0,z)),width,depth) for z,width,depth in
                 [(-.018,.032,.006),(-.013,.038,.009),(.009,.039,.010),(.023,.025,.006)]]
        tube(art,plate,"BurnishedBrass",collar_weight,sides=18)
        for x in (-.024,.024):
            p = clasp+Vector((x,-.008,.002))
            tube(art,[(p+Vector((0,0,z)),r,r*.69) for z,r in [(-.006,.001),(-.003,.005),(.003,.005),(.006,.001)]],
                 "Thread",collar_weight,sides=12)

    def belt(t, u, relief=0.0):
        x = chest*lerp(-.83,.67,t)+.057*u
        z = lerp(neck.z-.111,waist-.026,t)+.024*u
        y = bodice_front_y(torso,x,z,neck.y-.075)
        return Vector((x,y-.032-.019*math.sin(t*math.pi)-relief,z))

    strap = []
    for layer in range(25):
        t = layer/24
        row = []
        for column in range(9):
            u = column/8-.5
            p = belt(t,u)
            row.append((p,spine(p),(u+.5,t),.90+.11*math.cos(u*3)+.06*math.sin(t*57)))
        strap.append(row)
    art.rings(strap,lambda i,j:"BurnishedBrass" if j in (0,7) else "SwordLeather",wrapped=False)
    buckle = [belt(t,u,.008) for t,u in ((.40,-.46),(.40,.46),(.52,.46),(.52,-.46),(.40,-.46))]
    for start,end in zip(buckle,buckle[1:]):
        lock(art,[start,start.lerp(end,.5),end],.0038,.0026,"BurnishedBrass",spine,density=1)
    lock(art,[belt(.41,-.30,.012),belt(.47,.05,.011),belt(.51,.33,.012)],.0028,.0019,"BurnishedBrass",spine)


def imperial_corsair_layers(art, neck, chest, depth, waist, torso, spine, collar_weight):
    """Fit the scarf and crossed axe straps over the shoulders."""
    def scarf(t, angle, lift=0.0):
        front=max(0,math.cos(angle+.38))
        folds=.0084*math.sin(t*TAU*2.63-angle*1.85)+.0024*math.cos(angle*10.1+t*19.0)
        edge=.014*math.sin(angle-.64)*(1-t)
        spread=lerp(.074,chest*.89,t)+folds
        x=spread*math.sin(angle)-.012*t
        z=neck.z+lerp(.050,-.081,t)-.135*t*front**2+edge
        y=lerp(neck.y,.023,t)-(lerp(.071,depth*1.24,t)+folds)*math.cos(angle)-lift
        lining=bodice_front_y(torso,x,z,neck.y-.078)-.013-abs(folds)
        y=lerp(y,min(y,lining),smooth(.24,.70,math.cos(angle)))
        return Vector((x,y,z))

    cloth=[]
    for i in range(31):
        t=i/30
        row=[]
        for j in range(64):
            a=TAU*j/64
            p=scarf(t,a)
            dye=.91+.15*math.sin(t*TAU*2.63-a*1.85)+.052*math.cos(a*12+t*19)
            row.append((p,collar_weight(p),(j/64,t),dye))
        cloth.append(row)
    art.rings(cloth,lambda i,j:"WrapHem" if i in (0,28) else "WrapWool",reverse=True)
    for side in (-1,1):
        border=[scarf(.92+.018*math.sin(a*5.6),a,.0022) for a in (side*i*.094 for i in range(36))]
        lock(art,border,.0026,.0017,"WrapHem",collar_weight,density=1)

    def strap_point(t,u,side,lift=0.0):
        x=chest*side*lerp(.78,-.42,t)+u*.063
        z=lerp(neck.z-.084,waist-.025,t)+side*.041*u
        front=bodice_front_y(torso,x,z,neck.y-.072)
        return Vector((x,front-.036-.017*math.sin(t*math.pi)-lift,z))

    for side in (-1,1):
        strap=[]
        height=.48 if side<0 else .52
        raised=0.0 if side<0 else .013
        for i in range(24):
            t=i/23
            row=[]
            for j in range(9):
                u=j/8-.5
                p=strap_point(t,u,side,raised)
                row.append((p,spine(p),(u+.5,t),.91+.14*math.cos(u*4+t*2)+.036*math.cos(t*51)))
            strap.append(row)
        art.rings(strap,lambda i,j:"HarnessEdge" if j in (0,7) else "SwordLeather",wrapped=False,reverse=side<0)
        buckle=[strap_point(t,u,side,raised+.009) for t,u in
                ((height-.054,-.47),(height-.054,.47),(height+.054,.47),(height+.054,-.47),(height-.054,-.47))]
        for start,end in zip(buckle,buckle[1:]):
            lock(art,[start,start.lerp(end,.5),end],.0038,.0026,"BurnishedBrass",spine,density=1)

    center=scarf(.48,-1.03,.023)
    boss=[]
    for radius,lift in ((.002,.012),(.012,.011),(.019,.010),(.025,.006),(.026,0.0)):
        row=[]
        for index in range(28):
            a=TAU*index/28
            p=center+Vector((radius*math.sin(a),-lift,radius*math.cos(a)))
            row.append((p,spine(p),(index/28,radius/.026),.87+.16*math.cos(a*7)))
        boss.append(row)
    art.rings(boss,lambda i,j:"HarnessEdge" if i==2 else "BurnishedBrass",reverse=True)


def gallery_ranger_scarf(art, neck, depth):
    """Fold the red face scarf down over the back of the collar."""
    wrap = []
    for index in range(18):
        t = index/17
        section = []
        for column in range(48):
            a = TAU*column/48
            front = max(0,math.cos(a))
            pleat = math.cos(t*TAU*2.7+a*1.3)
            width = lerp(.111,.064,t)+.004*pleat
            thickness = lerp(depth*(.61+.35*front),.065,t)+.004*pleat
            z = neck.z+lerp(-.106,.048,t)-.030*front*(1-t)+.014*math.sin(a-.38)*(1-t)
            p = Vector((width*math.sin(a),neck.y-thickness*math.cos(a),z))
            pose = weights("spine_03","neck_01",smooth(.41,.95,t))
            section.append((p,pose,(column/48,t),.92+.13*pleat))
        wrap.append(section)
    art.rings(wrap,lambda i,j:"Trim" if i in (2,7,13) else "ScarfStripe")


def gallery_ranger_harness(art, neck, chest, waist, torso, spine):
    """Fit a split leather shoulder guard and a brass-fastened quiver strap."""
    def strap(t, u, relief=0.0):
        x = chest * lerp(.78, -.68, t) + .058*u
        z = lerp(neck.z-.099, waist-.019, t) - .030*u
        y = bodice_front_y(torso, x, z, neck.y-.070)
        return Vector((x, y-.024-.007*math.cos(math.pi*u)-relief, z))

    belt = []
    for row in range(27):
        t = row/26
        section = []
        for column in range(11):
            u = column/10-.5
            point = strap(t, u)
            tone = .93+.10*math.cos(u*13+t*25)
            section.append((point,spine(point),(u+.5,t),tone))
        belt.append(section)
    art.rings(belt,lambda i,j:"HarnessEdge" if j in (0,9) else "HarnessLeather",False,True)
    for direction in (-1,1):
        for row in range(4,25,2):
            t=row/26
            stitch=[strap(s,direction*.38,.003) for s in (t,t+.024)]
            lock(art,stitch,.0016,.0017,"Thread",spine,density=1)

    clasp=strap(.25,0,.013)
    rings=[]
    for radius,lift in ((.002,.009),(.019,.010),(.023,.015),(.030,.010),(.032,.002)):
        ring=[]
        for column in range(32):
            a=TAU*column/32
            point=clasp+Vector((radius*math.sin(a),-lift,radius*math.cos(a)))
            ring.append((point,spine(point),(column/32,radius/.032),.91+.15*math.cos(a*8)))
        rings.append(ring)
    art.rings(rings,lambda i,j:"HarnessEdge" if i==0 else "BurnishedBrass",reverse=True)
    for angle in (0,TAU/3,2*TAU/3):
        inset=clasp+Vector((0,-.013,0))
        tips=[inset+Vector((math.sin(a)*r,0,math.cos(a)*r))
              for a,r in ((angle-.46,.014),(angle,.006),(angle+.46,.014))]
        lock(art,tips,.0018,.0013,"Thread",spine)

    def guard(t, a):
        ripple=.004*math.cos(t*14+a*9)
        x=(lerp(.096,chest*1.40,t)+ripple)*math.sin(a)
        y=.025-(.073+.085*t+ripple)*math.cos(a)
        z=neck.z-.030-(.149+.025*abs(math.sin(a)))*t
        return Vector((x,y,z))

    def guard_skin(point):
        hold=.56*smooth(chest*.73,chest*1.36,abs(point.x))
        pose={joint:value*(1-hold) for joint,value in spine(point).items()}
        pose["upperarm_l" if point.x>0 else "upperarm_r"]=hold
        return pose

    for start,end in ((.50,2.48),(3.76,5.80)):
        shoulder=[]
        for index in range(19):
            t=index/18
            side=[]
            for column in range(29):
                u=column/28
                a=lerp(start,end,u)
                point=guard(t,a)
                side.append((point,guard_skin(point),(u,t),.93+.16*math.cos(a*7+t*11)))
            shoulder.append(side)
        art.rings(shoulder,lambda i,j:"HarnessEdge" if i in (10,15) else
                  "BurnishedBrass" if i==17 else "HarnessLeather",False,True)

    def quiver_skin(_point):
        return weights("spine_03","spine_03")

    # Keep the arrow bundle above the shoulder, with its leather case tucked
    # close to the back and angled away from the hood.
    origin=Vector((-.150,.150,neck.z-.103))
    upright=Vector((-.38,.08,1)).normalized()
    across=Vector((upright.z,0,-upright.x)).normalized()
    back=upright.cross(across)
    case=[]
    profile=[(-.289,.016,.012),(-.276,.039,.031),(-.250,.040,.032),
             (.107,.049,.039),(.123,.056,.046),(.140,.056,.046),(.144,.044,.034),(.104,.041,.031)]
    for distance,width,depth in profile:
        ring=[]
        for column in range(28):
            a=TAU*column/28
            point=origin+upright*distance+across*(width*math.cos(a))+back*(depth*math.sin(a))
            ring.append((point,quiver_skin(point),(column/28,distance),.94+.12*math.cos(a*5)))
        case.append(ring)
    art.rings(case,lambda i,j:"BurnishedBrass" if i in (1,4) else
              "HarnessEdge" if i in (5,6) else "HarnessLeather")

    for x,y,length in ((-.020,-.011,.224),(.020,-.009,.245),(.006,.021,.266),(-.021,.017,.250)):
        base=origin+across*x+back*y
        shaft=lambda distance:base+upright*distance+across*(x*distance*.95)
        lock(art,[shaft(.10),shaft(length)],.0038,.0038,"HarnessEdge",quiver_skin,density=2)
        for a in (0,TAU/3,2*TAU/3):
            vein=across*math.cos(a)+back*math.sin(a)
            feather=[]
            for t,width in ((0,.002),(.27,.014),(.67,.016),(1,.003)):
                point=shaft(lerp(length-.070,length-.011,t))
                feather.append([(point+vein*offset,quiver_skin(point),(t,offset),.84+.15*t)
                                for offset in (.001,width)])
            art.rings(feather,"Feather",False)


def esme_abbey_clothes(art, neck, waist, chest, torso, spine, collar_weight):
    """Drape Esme's ivory veil and woven stole around her abbey bell."""
    def front(x, z, relief=.012):
        return Vector((x,bodice_front_y(torso,x,z,neck.y-.054)-relief,z))

    collar=[]
    for index in range(12):
        t=index/11
        row=[]
        for column in range(43):
            u=column/42
            a=lerp(.43,TAU-.43,u)
            opening=abs(2*u-1)**6
            point=Vector((lerp(.086,.061,t)*math.sin(a),
                          neck.y-lerp(.085,.058,t)*math.cos(a),
                          neck.z+lerp(-.064,.064,t)-.044*t*opening))
            row.append((point,collar_weight(point),(u,t),.90+.12*math.sin(a*12+t*4)))
        collar.append(row)
    art.rings(collar,lambda i,j:"Thread" if i in (1,10) or j in (0,41) else "Linen",False)

    veil=[]
    for index in range(24):
        t=index/23
        row=[]
        for column in range(25):
            u=column/24
            across=2*u-1
            curve=math.sin(u*math.pi)
            width=lerp(.105,chest*1.27,t)
            x=across*width+.008*math.sin(t*4)
            y=neck.y+lerp(.083,.141,t)-.045*abs(across)**1.8+.011*math.sin(u*TAU*3+t*4)
            z=lerp(neck.z+.116,waist+.033,t)+.044*curve-.022*t*abs(across)
            point=Vector((x,y,z))
            loft=1-smooth(.02,.43,t)
            pose={joint:weight*(1-loft) for joint,weight in spine(point).items()}
            pose["Head"]=loft
            row.append((point,pose,(u,t),.88+.16*math.cos(u*TAU*3+t*4)))
        veil.append(row)
    art.rings(veil,lambda i,j:"Thread" if j in (1,22) else "Mantle" if j in (0,23) else "Linen",False)

    for side in (-1,1):
        def stole_point(t,u,relief=.012):
            x=side*(chest*lerp(.49,.65,t)+lerp(.046,.068,t)*(u-.5))
            z=lerp(neck.z-.038,waist-.026,t)-.017*math.sin(t*math.pi)*u
            return front(x,z,relief)
        stole=[]
        for index in range(20):
            t=index/19
            row=[]
            for column in range(11):
                u=column/10
                point=stole_point(t,u,.013+.006*math.sin(u*math.pi))
                row.append((point,spine(point),(u,t),.89+.11*math.cos(u*8+t*7)))
            stole.append(row)
        art.rings(stole,lambda i,j:"Thread" if j in (0,9) or i==18 else "Mantle",False,side>0)
        for index in range(5):
            t=.26+index*.123
            center=.51+.081*math.sin(index*.86)
            start=stole_point(t,center,.023)
            end=stole_point(t+.087,.51+.081*math.sin((index+1)*.86),.023)
            lock(art,[start,end],.0023,.0018,"Thread",spine)
            for bias in [-.21,.21]:
                tip=stole_point(t-.045,center+bias,.025)
                stem=start.lerp(tip,.51)+Vector((0,-.002,.001))
                lock(art,[start,stem,tip],.0041,.0022,"Thread",spine)

    bell=front(.016,neck.z-.204,.025)
    chain=[front(x,z,.022) for x,z in [(-.020,neck.z-.084),(-.014,neck.z-.106),
                                      (.010,neck.z-.126),(.006,neck.z-.153),(.016,neck.z-.169)]]
    lock(art,chain,.0047,.0034,"Thread",spine)
    tube(art,[(bell+Vector((0,0,dz)),width,width*.87) for dz,width in
              [(-.026,.010),(-.024,.024),(-.017,.025),(-.006,.015),(.012,.013),
               (.022,.009),(.029,.004),(.035,.006)]],
         lambda i,j:"Leather" if i==0 else "Thread",spine,sides=20)
    clapper=bell+Vector((0,0,-.026))
    lock(art,[clapper,clapper+Vector((.002,-.001,-.037))],.0037,.0028,"Thread",spine)
    tube(art,[(clapper+Vector((.002,-.001,z)),width,width) for z,width in
              [(-.043,.0021),(-.040,.0049),(-.034,.0051),(-.029,.0018)]],"Thread",spine,sides=10)


def maelin_hospice_clothes(art, neck, chest, torso, spine):
    """Wrap layered indigo wool and a clasped linen shoulder shawl."""
    scarf = []
    for i in range(31):
        t = i / 30
        row = []
        for j in range(72):
            u = j / 72
            a = TAU * u
            face = max(0, math.cos(a))
            # Diagonal folds rise around her right side and settle at the clasp.
            fold_phase = TAU * (3.2 * t + .21 * math.sin(a - .64))
            fold = .006 * math.cos(fold_phase)
            x = (lerp(.129, .064, t) + fold) * math.sin(a)
            z = neck.z + lerp(-.159, .029, t) + .045 * (1 - face) * (1 - t)
            z += .013 * math.sin(a - .37) * math.sin(math.pi * t)
            radius = lerp(.142, .067, t) + fold
            y = neck.y - radius * math.cos(a)
            if face > 0:
                front = bodice_front_y(torso, x, z, neck.y - .054)
                blend = 1 - smooth(.32, .71, t)
                y = lerp(y, min(y, front - .012 + fold), blend * face)
            p = Vector((x, y, z))
            tone = .93 + .12 * math.cos(fold_phase) + .025 * math.cos(a * 19 + t * 31)
            row.append((p, spine(p), (u, t), tone))
        scarf.append(row)
    art.rings(scarf, lambda i, j: "ScarfStripe" if i in (1, 10, 19, 28) else "Mantle")

    def shawl_point(t, u):
        angle = lerp(.27, 2.95, u)
        fold = .010 * math.sin(u * TAU * 4 + t * 3) * smooth(.10, .84, t)
        span = lerp(chest * .55, chest * 1.47, t) + fold
        reach = lerp(.111, .157, t) + fold
        z = neck.z + lerp(.013, -.199 + .048 * math.sin(angle), t)
        z += .014 * math.sin(u * TAU * 3 + t * 2) * t
        return Vector((span * math.sin(angle), neck.y - reach * math.cos(angle), z))

    def shawl_skin(p):
        arm = .68 * smooth(chest * .66, chest * 1.38, p.x)
        skin = {joint: value * (1 - arm) for joint, value in spine(p).items()}
        skin["upperarm_l"] = arm
        return skin

    shawl = []
    for i in range(24):
        t = i / 23
        row = []
        for j in range(47):
            u = j / 46
            p = shawl_point(t, u)
            tone = .94 + .13 * math.sin(u * TAU * 4 + t * 3)
            row.append((p, shawl_skin(p), (u, t), tone))
        shawl.append(row)
    art.rings(shawl, lambda i, j: "LinenSeam" if i == 21 or j in (0, 45) else "Linen", False, True)

    clasp = shawl_point(.71, .22)
    clasp.y = min(clasp.y, -.113) - .011
    clasp_skin = shawl_skin(clasp)
    plate = []
    for radius, depth, rotation in [(.022, .004, 0), (.019, -.003, 0), (.014, -.005, 0),
                                     (.010, -.006, math.pi / 4), (.001, -.006, math.pi / 4)]:
        row = []
        for corner in range(4):
            a = TAU * corner / 4 + math.pi / 4 + rotation
            p = clasp + Vector((radius * math.cos(a), depth, radius * math.sin(a)))
            row.append((p, clasp_skin, (corner / 4, radius), 1.03 - .073 * corner))
        plate.append(row)
    art.rings(plate, lambda i, j: ("BrassShadow", "Thread", "BrassShadow", "Jewel")[i])


def tovin_survey_clothes(art, neck, waist, chest, torso, spine):
    """Drape the Ranger's field collar, tied scarf and crossed leather harness."""
    def front(x, z, relief):
        return Vector((x, bodice_front_y(torso, x, z, neck.y - .053) - relief, z))

    for side in (-1, 1):
        lapel = []
        for i in range(17):
            t = i / 16
            row = []
            for j in range(13):
                u = j / 12
                x = side * lerp(.063, .029, t) + side * (.079 + .023 * t) * u
                z = neck.z + lerp(.021, -.221, t) - .018 * u
                p = front(x, z, .027 + .014 * math.sin(math.pi * u))
                p.y += .037 * (1 - smooth(0, .46, t))
                row.append((p, spine(p), (u,t), .88 + .16 * math.sin(u * math.pi)))
            lapel.append(row)
        art.rings(lapel, lambda i,j: "LinenSeam" if j==1 else "Linen" if j==0 else "Mantle", False, side>0)

    neckerchief = []
    for i in range(19):
        t = i / 18
        row = []
        for j in range(48):
            a = TAU * j / 48
            face = max(0, math.cos(a))
            ripple = .005 * math.cos(TAU * (2.25 * t + .16 * math.sin(a)))
            x = math.sin(a) * (lerp(.064, .091, t) + ripple)
            y = neck.y - math.cos(a) * (lerp(.059, .114, t) + ripple)
            z = neck.z + lerp(.003, -.080 - .047 * face, t)
            p = Vector((x,y,z))
            row.append((p, spine(p), (j/48,t), .98 + ripple * 20))
        neckerchief.append(row)
    art.rings(neckerchief, lambda i,j: "ScarfStripe" if i in (4,12) else "MantleFold", reverse=True)

    wrap = []
    for i in range(15):
        t = i / 14
        row = []
        for j in range(13):
            u = j / 12
            x = .006 + .034 * math.sin(t * 4) + (u-.5) * lerp(.029,.077,t)
            z = neck.z - .101 - .190 * t - .026 * u * t ** 3
            p = front(x,z,.043 + .017 * math.sin(u * math.pi) + .008 * math.sin(u*10 + t*6))
            row.append((p,spine(p),(u,t),.89 + .16 * math.cos(u*12 + t*6)))
        wrap.append(row)
    art.rings(wrap, "MantleFold", False, True)
    knot = front(.011, neck.z - .130, .056)
    tube(art, [(knot + Vector((0,0,z)),r,r*.63) for z,r in
               [(-.025,.012),(-.015,.025),(.006,.031),(.020,.021),(.025,.009)]],
         "ScarfStripe", spine, sides=16, fold=.0018)

    def strap(side, t, u):
        x = chest * side * lerp(.76,-.66,t) + (u-.5) * .038
        z = lerp(neck.z-.051,waist-.038,t)
        return front(x,z,.024 + (.017 if side > 0 else 0)*math.sin(math.pi*t))

    for side in (-1, 1):
        harness = []
        for i in range(25):
            t = i / 24
            row = []
            for j in range(9):
                u = j / 8
                p = strap(side,t,u)
                p.y -= .004 * math.sin(u * math.pi)
                row.append((p,spine(p),(u,t),.97 + .09 * math.cos(u * 6 + t * 13)))
            harness.append(row)
        art.rings(harness, lambda i,j: "SurveySeam" if j in (1,6) else "Leather", False, True)
        for t in (.18,.30,.42,.71,.83,.90):
            stud=strap(side,t,.50)+Vector((0,-.006,0))
            tube(art, [(stud+Vector((0,0,z)),r,r) for z,r in
                       [(-.004,.003),(0,.006),(.004,.003)]], "Thread", spine, sides=8)
    badge = strap(1,.34,.50) + Vector((0,-.011,0))
    brooch = []
    for i,(r,offset) in enumerate([(.024,.008),(.027,0),(.022,-.005),(.018,-.007),(.001,-.008)]):
        row = []
        for j in range(24):
            a = TAU * j / 24
            p = badge + Vector((r * math.cos(a),offset,r*.67 * math.sin(a)))
            row.append((p,spine(p),(j/24,i/4),.92 + .14 * math.sin(a)))
        brooch.append(row)
    art.rings(brooch, lambda i,j:"Thread" if i<3 else "BrassShadow")
    for sign in (-1, 1):
        part = [badge+Vector((x,-.010,z*sign)) for x,z in
                [(-.014,0),(.004,.008),(.014,0)]]
        lock(art,part,.0032,.0024,"Thread",spine,density=2)


def galen_garden_clothes(art, neck, waist, chest, torso, spine, collar_weight):
    """Wrap linen and the embroidered garden mantle over the Warden's robe."""
    def front(x,z,relief):
        return Vector((x,bodice_front_y(torso,x,z,neck.y-.055)-relief,z))

    for side in (-1,1):
        def lapel(t,u,relief=0.0):
            x=side*lerp(.119,-.055,t)+(u-.5)*lerp(.085,.100,t)
            z=lerp(neck.z+.011,waist-.012,t)+.017*(u-.5)*side
            fold=.010*math.sin(math.pi*u)+.0034*math.sin(t*12+7*u)
            return front(x,z,.028+fold+relief)
        linen=[]
        for row in range(28):
            t=row/27
            strip=[]
            for column in range(17):
                u=column/16
                p=lapel(t,u,.012 if side>0 else 0.0)
                hold=1-smooth(.05,.26,t)
                pose={joint:weight*(1-hold) for joint,weight in spine(p).items()}
                for joint,weight in collar_weight(p).items():
                    pose[joint]=pose.get(joint,0)+weight*hold
                strip.append((p,pose,(u,t),.92+.10*math.sin(u*15+t*6)))
            linen.append(strip)
        art.rings(linen,lambda i,j:"LinenSeam" if j in (1,14) else "Linen",False,side>0)

    def mantle(t,a,relief=0.0):
        side=abs(math.sin(a))
        rear=max(0,-math.cos(a))
        front_face=max(0,math.cos(a))
        fold=.011*math.sin(a*10+t*8)*math.sin(t*math.pi)
        span=lerp(.086,chest*(1.29+.10*side),t)+fold+relief
        reach=lerp(.078,.169+.046*rear,t)+fold+relief
        drop=.129+.057*side+.188*rear+.049*front_face
        return Vector((span*math.sin(a),neck.y-reach*math.cos(a),
                       neck.z+.035+.030*rear-drop*t+.013*math.sin(a*4+t*6)*t))
    def mantle_skin(p):
        shoulder=.48*smooth(chest*.72,chest*1.39,abs(p.x))
        skin={joint:weight*(1.0-shoulder) for joint,weight in spine(p).items()}
        skin["upperarm_l" if p.x>0 else "upperarm_r"]=shoulder
        return skin
    wool=[]
    for row in range(25):
        t=row/24
        ring=[]
        for index in range(83):
            u=index/82
            a=lerp(.56,TAU-.68,u)
            p=mantle(t,a)
            tone=.84+.13*math.sin(a*10+t*8)+.061*math.sin(a*31-t*15)
            ring.append((p,mantle_skin(p),(u,t),tone))
        wool.append(ring)
    art.rings(wool,lambda i,j:"Thread" if i==21 or j in (0,81) else
              "MantleFold" if i in (19,22) or j in (1,80) else "Mantle",False,True)

    for center in (.78,1.37,2.07,2.75,3.45,4.14,4.82,5.49):
        stem=[mantle(.59+.24*t,center+.054*math.sin(math.pi*t),.004)
              for t in (0,.20,.40,.60,.80,1)]
        lock(art,stem,.0024,.0016,"Thread",mantle_skin)
        for index in range(5):
            t=.61+index*.044
            bend=-1 if index%2 else 1
            root=mantle(t,center+.045,.0045)
            tip=mantle(t+.064,center+.105*bend,.006)
            midpoint=root.lerp(tip,.53)+Vector((.002*bend,-.002,.005))
            lock(art,[root,midpoint,tip],.0036,.0011,"Thread",mantle_skin)

    belt_end=front(chest*.45,waist+.023,.039)
    strap=[]
    for row in range(24):
        t=row/23
        strip=[]
        for column in range(8):
            u=column/7
            x=lerp(-chest*.65,belt_end.x,t)+.044*(u-.5)
            z=lerp(neck.z-.093,belt_end.z,t)+.017*(u-.5)
            p=front(x,z,.054+.007*math.sin(math.pi*u))
            strip.append((p,spine(p),(u,t),.89+.10*math.cos(u*11+t*9)))
        strap.append(strip)
    art.rings(strap,lambda i,j:"SurveySeam" if j in (0,6) else "Leather",False)

    purse=belt_end+Vector((.007,-.014,-.059))
    def purse_skin(_point):
        return {"pelvis":1.0}
    tube(art,[(purse+Vector((0,0,z)),width,depth) for z,width,depth in
              [(-.049,.028,.019),(-.041,.051,.026),(.012,.049,.026),(.026,.044,.018)]],
         lambda i,j:"SurveySeam" if i==2 else "Leather",purse_skin,sides=24,fold=.002)
    lace=[purse+Vector((x,-.027,z)) for x,z in [(-.041,.019),(-.021,.008),(.001,.018),(.021,.008),(.043,.018)]]
    lock(art,lace,.0028,.0021,"Thread",purse_skin)
    grip=purse+Vector((0,-.018,.019))
    for index in range(6):
        spread=(index-2.5)*.015
        ends=[grip,grip+Vector((spread*.50,-.006,.048)),
              grip+Vector((spread,-.014,.105+.019*math.cos(index*2.5)))]
        lock(art,ends,.0028,.0020,"HerbStem",purse_skin)
        for leaf in range(4):
            t=.30+leaf*.151
            for side in (-1,1):
                center=ends[1].lerp(ends[2],t)
                tip=center+Vector((side*(.011+.003*math.sin(index+leaf)),-.004-.002*leaf,.018))
                blade=[center,center.lerp(tip,.68)+Vector((side*.003,-.001,.002)),tip]
                lock(art,blade,.0032,.0012,"Leaf" if index%2 else "LeafSpine",purse_skin)

    clasp=front(-chest*.62,neck.z-.170,.077)
    profile=[]
    for row,(radius,depth) in enumerate(((.002,.006),(.020,.006),(.026,.011),(.029,.006))):
        ring=[]
        for index in range(32):
            a=TAU*index/32
            p=clasp+Vector((math.cos(a)*radius,-depth,math.sin(a)*radius))
            ring.append((p,spine(p),(index/32,row/3),.89+.14*math.cos(a*5)))
        profile.append(ring)
    art.rings(profile,lambda i,j:"MantleFold" if i==0 else "Thread")
    for side in (-1,1):
        seal=[clasp+Vector((side*x,-.014,z)) for x,z in [(0,-.017),(.006,-.004),(.012,.009),(.011,.013)]]
        lock(art,seal,.0021,.0015,"Thread",spine)


def ivo_infirmary_clothes(art, neck, waist, chest, torso, spine, collar_weight):
    """Fit Ivo's linen collar, embroidered stole and traveling infirmary kit."""
    def front(x,z):
        return bodice_front_y(torso,x,z,neck.y-.054)

    # A standing collar opens into a V in front. Each band has a gold edge.
    collar = []
    for index in range(12):
        t = index / 11
        row = []
        for column in range(41):
            u = column / 40
            angle = lerp(.62, TAU - .62, u)
            opening = abs(2 * u - 1) ** 7
            point = Vector((lerp(.091, .065, t) * math.sin(angle),
                            neck.y - lerp(.096, .067, t) * math.cos(angle),
                            neck.z + lerp(-.071, .049, t) - .058 * opening))
            row.append((point, collar_weight(point), (u, t), .92 + .10 * math.cos(angle * 9 + t * 5)))
        collar.append(row)
    art.rings(collar, lambda i, j: "Thread" if i in (1, 9) or j in (0, 39) else "Linen", False)

    # The center of the stole sits across the nape. The two front lengths
    # follow the chest separately with extra clearance over the belt.
    nape = []
    for index in range(10):
        t = index / 9
        row = []
        for column in range(45):
            u = column / 44
            angle = lerp(1.02, TAU - 1.02, u)
            point = Vector((lerp(.073, .142, t) * math.sin(angle),
                            neck.y - lerp(.078, .114, t) * math.cos(angle),
                            neck.z + lerp(.023, -.078, t) + .009 * math.sin(angle * 4)))
            row.append((point, spine(point), (u, t), .91 + .13 * math.cos(angle * 8 + t * 4)))
        nape.append(row)
    art.rings(nape, lambda i, j: "Thread" if i in (1, 8) else "Mantle", False, True)

    for side in (-1, 1):
        stole = []
        for index in range(27):
            t = index / 26
            row = []
            for column in range(11):
                u = column / 10
                x = side * (lerp(.071, chest * .50, smooth(0, .72, t)) + (.056 + .021 * t) * u)
                z = lerp(neck.z - .047, waist - .091 - .023 * (side > 0), t)
                fold = .010 * math.sin(math.pi * u) + .005 * math.sin(t * 15 + 4 * u)
                y = front(x, z) - .024 - fold - .023 * smooth(.67, 1, t)
                point = Vector((x, y, z))
                row.append((point, spine(point), (u, t), .89 + .12 * math.sin(7 * u + 5 * t)))
            stole.append(row)
        art.rings(stole, lambda i, j: "Thread" if j in (0, 9) or i in (23, 25) else "Mantle",
                  False, side > 0)
        stem = [row[5][0] + Vector((0, -.004, 0)) for row in stole[4:23]]
        lock(art, stem, .0027, .0014, "Thread", spine, density=1)
        for index in range(0, len(stem) - 2, 3):
            root = stem[index + 2]
            for sign in (-1, 1):
                tip = stem[index] + Vector((.025 * sign, .001, .003))
                lock(art, [root, root.lerp(tip, .62) + Vector((.004 * sign, -.003, 0)), tip],
                     .0041, .0015, "Thread", spine)

    strap = []
    for index in range(24):
        t = index / 23
        row = []
        for column in range(9):
            u = column / 8
            x = lerp(-chest * .81, chest * .84, t) + .043 * (u - .5)
            z = lerp(neck.z - .071, waist - .051, t) + .018 * (u - .5)
            point = Vector((x, front(x, z) - .057 - .006 * math.sin(math.pi * u), z))
            row.append((point, spine(point), (u, t), .91 + .12 * math.sin(math.pi * u)))
        strap.append(row)
    art.rings(strap, lambda i, j: "Thread" if j in (0, 7) else "Leather", False, True)
    buckle = strap[5][4][0] + Vector((0, -.009, 0))
    corners = [buckle + Vector((x, 0, z)) for x, z in [(-.025, .008), (.012, .026), (.026, -.007), (-.012, -.025)]]
    for index, corner in enumerate(corners):
        lock(art, [corner, corners[(index + 1) % 4]], .0048, .0039, "Thread", spine)
    lock(art, [buckle + Vector((-.017, -.003, -.010)), buckle + Vector((.010, -.004, .017))],
         .0034, .003, "Thread", spine)

    bag = strap[-1][4][0] + Vector((-.010, -.012, -.063))
    def kit_skin(_point):
        return weights("pelvis", "pelvis")

    tube(art, [(bag + Vector((0, 0, z)), x, y) for z, x, y in
               [(-.056,.010,.010),(-.051,.051,.028),(-.039,.064,.032),
                (.021,.065,.033),(.040,.055,.028),(.048,.009,.006)]],
         lambda i, j: "SurveySeam" if i in (0, 3) else "Leather", kit_skin, sides=24, fold=.0018)
    lacing = [bag + Vector((x, -.036, z)) for x, z in
              [(-.046,.022),(-.023,.010),(0,.025),(.022,.010),(.044,.023)]]
    lock(art, lacing, .0034, .0028, "Thread", kit_skin)
    bottle = bag + Vector((-.046, -.035, .066))
    tube(art, [(bottle + Vector((0, 0, z)), x, y) for z, x, y in
               [(-.039,.009,.009),(-.036,.019,.015),(.011,.018,.014),
                (.022,.011,.010),(.032,.010,.009),(.036,.009,.009)]],
         lambda i, j: "SurveySeam" if i >= 3 else "MedicineGlass", kit_skin, sides=16)
    for z in (-.022, .002):
        tube(art, [(bottle + Vector((0, 0, z + dz)), .020, .016) for dz in (-.003, .003)],
             "Leather", kit_skin, sides=16)
    stem_base = bag + Vector((.022, -.029, .036))
    for index in range(5):
        tip = stem_base + Vector(((index - 2) * .016, -.010, .077 + .014 * (index % 3)))
        lock(art, [stem_base, stem_base.lerp(tip, .52), tip], .0025, .0020, "HerbStem", kit_skin)
        for fraction in (.36, .53):
            point = stem_base.lerp(tip, fraction)
            leaf = point + Vector((.015 * (-1 if (index + int(fraction * 10)) % 2 else 1), -.001, .014))
            lock(art, [point, point.lerp(leaf, .54), leaf], .0044, .0030, "HerbStem", kit_skin)
        buds = [stem_base.lerp(tip, fraction) for fraction in (.68, .82, .95, 1.08)]
        lock(art, buds, .0057, .0040, "Lavender", kit_skin, density=3)


def compositor_press_clothes(art, neck, chest, depth, waist, torso, spine, collar_weight):
    """An open collar, a short press shawl and a close-fitted leather apron."""
    collar = []
    for i in range(8):
        t = i / 7
        row = []
        for j in range(35):
            u = j / 34
            a = lerp(.45, TAU-.45, u)
            radius = lerp(.079, .065,t)
            p = Vector((radius*math.sin(a), neck.y-radius*math.cos(a),
                        neck.z+lerp(-.032,.040,t)-.018*max(0,math.cos(a))))
            row.append((p,collar_weight(p),(u,t),.91+.12*t))
        collar.append(row)
    art.rings(collar,lambda i,j:"Linen" if i==6 or j in (0,33) else "Trim",False)

    shawl = []
    for i in range(19):
        t = i / 18
        row = []
        for j in range(36):
            u = j / 35
            a = lerp(-.40,-2.32,u)
            bulge = math.sin(math.pi*t)*math.sin(14*a-8*t)
            reach = lerp(.074,chest*1.19,t)+.009*bulge
            fore = lerp(.069,depth*1.43,t)+.007*bulge
            drop = .134+.075*math.sin(math.pi*u)
            p = Vector((math.sin(a)*reach,neck.y-math.cos(a)*fore,
                        neck.z+.006-drop*t+.008*bulge))
            arm = .44*smooth(chest*.72,chest*1.17,abs(p.x))
            row.append((p,weights("spine_03","upperarm_r",arm),(u,t),.94+.12*bulge))
        shawl.append(row)
    art.rings(shawl,lambda i,j:"WrapHem" if i>=16 or j in (0,34) else "WrapWool",False,True)

    def body_point(x,z,lift):
        return Vector((x,bodice_front_y(torso,x,z,neck.y-.060)-lift,z))

    bib = []
    for i in range(19):
        t = i / 18
        z = lerp(neck.z-.19,waist-.024,t)
        width = chest*lerp(.70,.91,t)
        row = []
        for j in range(26):
            u = j / 25
            wave = math.sin(u*TAU*2-t*3)
            lift = .011+.008*math.sin(math.pi*t)*wave
            p = body_point((u*2-1)*width,z,lift)
            row.append((p,spine(p),(u,t),.90+.085*wave+.078*t))
        bib.append(row)
    art.rings(bib,lambda i,j:"Trim" if i in (0,17) or j in (0,24) else "Leather",False)

    for side in [-1,1]:
        strap = []
        for i in range(15):
            t = i / 14
            row = []
            for j in range(7):
                u = j / 6
                x = side*chest*lerp(.54,.66,t)+(u-.5)*.032
                p = body_point(x,lerp(neck.z-.073,neck.z-.216,t),.011+.003*t)
                row.append((p,spine(p),(u,t),.91+.13*t))
            strap.append(row)
        art.rings(strap,lambda i,j:"LinenSeam" if j in (0,5) else "Leather",False)

    skirt = []
    for i in range(21):
        t = i/20
        row = []
        for j in range(28):
            u = j/27
            a = lerp(-1.05,1.05,u)
            fold = .011*math.cos(16*a+t*4)*t
            x = chest*math.sin(a)*lerp(.98,1.23,t)
            p = Vector((x,.030-depth*math.cos(a)*lerp(1.17,1.57,t)-fold,
                        waist-.033-.273*t-.016*math.sin(u*math.pi)*t))
            thigh = "thigh_l" if x>=0 else "thigh_r"
            row.append((p,weights("pelvis",thigh,smooth(.12,.92,t)*.79),(u,t),.91+.085*math.cos(16*a+t*4)))
        skirt.append(row)
    art.rings(skirt,lambda i,j:"WrapHem" if i>=18 or j in (0,26) else "Leather",False)

    sash = [((0,.017,waist+z),chest*size,depth*(size+.27)) for z,size in
            [(-.048,.94),(-.041,.98),(-.015,.94),(.002,.90)]]
    tube(art,sash,lambda i,j:"DressBinding" if i==1 else "SashSeam",spine,sides=32,fold=.003)

    center = body_point(-.076,neck.z-.152,.028)
    pin_pose = lambda p: weights("spine_03","spine_03")
    for side in [-1,1]:
        for lift in [-1,1]:
            outer = center+Vector((side*.038,-.003,lift*.019))
            pinch = center+Vector((side*.017,-.002,lift*.018))
            edge = center+Vector((side*.024,0,lift*.004))
            margin=[center, pinch, outer, edge, center]
            lock(art,margin,.0023,.0017,"BurnishedBrass",pin_pose,density=2)
    tube(art,[(center+Vector((0,-.003,z)),w,.006) for z,w in
              [(-.021,.003),(-.012,.006),(.012,.006),(.018,.003)]],
         "BurnishedBrass",pin_pose,sides=10)


def compositor_rolled_hair(art, skull, point, fixed):
    for index in range(13):
        t = index / 12
        a = lerp(-1.8,1.7,t)
        tip = .153+.017*math.cos(a)+.008*math.sin(2*a)
        ridge = [
            skull(.222,a*.31+.29,.024),
            skull(.203,a*.61+.20,.019),
            skull(lerp(tip,.205,.38),a+.10,.015),
            skull(tip,a,.013),
        ]
        lock(art,ridge,.018,.007,"SilverHair" if index in (8,9) else "Hair",fixed,
             brightness=.92+.041*(index%4),density=5)
    for index in range(16):
        angle = index*TAU/16
        x = .047*math.cos(angle)
        lift = .032*math.sin(angle)
        strand = [
            point(x*.64,.088,.104+lift*.60),
            point(x,.123,.062+lift),
            point(x*.86,.139,.032+lift*.82),
            point(x*.63,.101,.001+lift*.73),
        ]
        lock(art,strand,.016,.010,"Hair",fixed,brightness=.92+.036*(index%4),density=5)


def make_outfit(bone,entry,gender):
    art=Mesh()
    job=entry["job"]
    identity=entry["id"]
    breadth=WIDE[job]
    female=gender=="female"
    shoulders=bone("upperarm_l").x
    hips=bone("pelvis")
    neck=bone("neck_01")
    waist=bone("spine_01").z+.034
    depth=(.119 if female else .144)*min(1.07,breadth)
    chest=shoulders*breadth
    height=neck.z-hips.z
    def make_row(t,width,far,center=.02):
        return ((0,center,hips.z+t*height),chest*width,depth*far)
    def spine(p):
        z=p.z
        mid=bone("spine_02").z
        high=bone("spine_03").z
        if z<mid:return weights("pelvis","spine_01",smooth(hips.z,mid,z))
        if z<high:return weights("spine_01","spine_02",smooth(mid,high,z))
        return weights("spine_02","spine_03",smooth(high,neck.z-.10,z))
    fitted=job in {"Duelist","Ranger","Arcanist"}
    torso=[
        make_row(-.06,.66,.73),make_row(.0,1.02,.93),make_row(.13,.93,.90),
        make_row(.26,.72 if fitted else .81,.80),make_row(.39,.76,.88),
        make_row(.55,.89,1.0),make_row(.68,1.00,1.04),make_row(.81,1.04,.92,.034),
        make_row(.94,.75,.64,.035),make_row(.99,.38,.46,.041),make_row(1.0,.28,.40,.040),
    ]
    if job in {"Knight","Rider"}:
        torso=[(center,width*.95,far*.94) for center,width,far in torso]
    if job=="Corsair":
        torso=[((x,y-.012,z),width,far*.93) for (x,y,z),width,far in torso]
    tube(art,torso,lambda i,j:"Trim" if i==9 else "Cloth",spine,fold=.0027)
    belt_front=.027 if job not in {"Warden","Arcanist"} else .016
    tube(art,[((0,belt_front,waist+y),chest*(.78+d),depth*(.99+d)) for y,d in
              [(-.043,.009),(-.038,.035),(-.006,.036),(0,.012)]],
              lambda i,j:"Leather" if i==1 else "Thread",spine,sides=30)
    buckle_depth=belt_front-depth*1.035
    for side in (-1,1):
        tube(art,[((side*.021,buckle_depth,waist+y),.0045,.006) for y in (-.033,-.010)],
             "Thread",spine,sides=8)
    for y in (-.031,-.012):
        tube(art,[((x,buckle_depth,waist+y),.0055,.0045) for x in (-.023,.023)],
             "Thread",spine,plane="x",sides=8)
    # Split coats and short tabards leave the thighs clear. The existing class
    # kit supplies equipment, promotion layers, capes, armor and long robes.
    if job not in {"Warden","Arcanist","Rider"}:
        short={"Ranger":.126,"Corsair":.10,"Knight":.14,"Vanguard":.195,"Duelist":.22}[job]
        if identity=="mara_river":short=.219
        if identity=="dax_quay":short=.163
        if identity=="hale_furnace":short=.14
        if identity=="nell_courier":short=.183
        if identity=="yuna_palace":short=.17
        if identity=="silas_watch":short=.20
        if identity=="rhea_officer":short=.22
        if identity=="ari_falconer":short=.17
        for side in (-1,1):
            rows=[]
            for i in range(9):
                t=i/8;row=[]
                for j in range(17):
                    u=j/16;a=side*(.11+u*1.37)
                    z=waist-.025-short*t*(.91+.14*math.sin(math.pi*u))
                    p=Vector((chest*math.sin(a)*lerp(.78,1.22,t),
                              .026-depth*math.cos(a)*lerp(.94,1.19,t)+.009*math.sin(u*TAU*2)*t,z))
                    pose=weights("pelvis","thigh_l" if side>0 else "thigh_r",smooth(.26,1,t)*.67)
                    row.append((p,pose,(u,t),.94+.13*math.cos(u*18+t*1.7)))
                rows.append(row)
            art.rings(rows,lambda i,j:"Thread" if i==7 or j==0 else "Linen" if identity=="yuna_palace" and side<0 and j in range(2,10) else "Cloth",False,side>0)
    # Carry straps curve with the actual cut of the breast and belt.
    if job in {"Ranger","Corsair","Warden","Arcanist"} and identity not in {"cale","noll","durn","fennel","barrow","olt","vey_herald","imperial_arcanist","imperial_warden","imperial_corsair","recruit_linnet","recruit_tem","sera_road","ivo_infirmary","mara_river","esme_abbey","maelin_hospice","dax_quay","vela_lamp","faye_woodland","galen_garden","noor_observatory","hale_furnace","ari_falconer","tovin_survey","compositor"}:
        cells=[]
        for j in range(17):
            t=j/16
            z=lerp(neck.z-.075,waist-.058,t)
            center=lerp(chest*.51,-chest*.55,t)
            row=[]
            for n in range(7):
                across=(n/6-.5)*.038
                p=Vector((center+across,.019-depth*(1.055-.43*(t<.1))-.009*math.sin(math.pi*t),z))
                row.append((p,spine(p),(n/6,t),.95+.07*math.cos(n)))
            cells.append(row)
        art.rings(cells,lambda i,j:"Thread" if j in (0,5) else "Leather",False)
    for side in ("l","r"):
        upper,lower,wrist=[f"{k}_{side}" for k in ("upperarm","lowerarm","hand")]
        a,b,c=map(bone,(upper,lower,wrist))
        shoulder_rx=(.078 if female else .093)*min(1.11,breadth)
        def sleeve(p):
            x=abs(p.x)
            if x<abs(a.x)+.073:return weights("spine_03",upper,smooth(abs(a.x)-.046,abs(a.x)+.073,x))
            return weights(upper,lower,smooth(abs(b.x)-.064,abs(b.x)+.045,x))
        arm=tube_segment(a,b,[(-.26,shoulder_rx*.64,shoulder_rx*.68),(0,shoulder_rx*.99,shoulder_rx),
            (.22,shoulder_rx*.97,shoulder_rx*.89),(.45,shoulder_rx*.87,shoulder_rx*.80),
            (.72,shoulder_rx*.72,shoulder_rx*.72),(.95,shoulder_rx*.60,shoulder_rx*.65)])
        flare=1.24 if job in {"Warden","Arcanist"} else 1.0
        arm+=tube_segment(b,c,[(.08,.052,.047),(.27,.056,.048),(.54,.050,.043),
            (.79,.040*flare,.037*flare),(1.016,.030*flare,.028*flare)])
        exposed=job=="Corsair"
        def sleeve_material(i,j):
            if identity=="bram_riding":return "Leather" if i>=8 else "Linen"
            if identity=="una_embassy":return "WineLining" if i>=8 else "Cloth"
            if identity=="elian_officer":return "Linen" if i==7 else "Cloth"
            if identity=="dax_quay":return "Leather" if i>=8 else "Trim" if i==7 else "Cloth"
            if identity=="hale_furnace":return "Leather" if i>=8 else "LinenSeam" if i==7 else "Linen"
            if identity=="yuna_palace":return "Linen" if i in (4,8) else "Cloth"
            if identity=="silas_watch":return "WarmPiping" if i in (3,8) else "CoatFacing" if i>=8 else "Cloth"
            if identity=="rhea_officer":return "Linen" if i in (4,8) else "Trim" if i in (0,3) else "Cloth"
            if identity=="maelin_hospice":return "LinenSeam" if i==9 else "Trim" if i in (7,8) else "Cloth"
            if identity=="vela_lamp":return "Leather" if i>=8 else "Trim" if i==7 else "Linen"
            if identity=="noor_observatory":return "DressBinding" if i in (6,8) else "Cloth"
            if identity=="compositor" and i>=7:return "LinenSeam" if i==8 else "Linen"
            if identity=="imperial_arcanist" and i>=7:return "Thread" if i==8 else "ScarfStripe"
            if identity=="imperial_warden" and i>=7:return "Thread" if i==8 else "Trim"
            if identity=="ari_falconer":return "Leather" if i>=8 else "LinenSeam" if i==7 else "Linen"
            if identity=="sera_road":return "Trim" if i>=7 else "Quilt"
            if identity=="tarin_observatory":return "Trim" if i>=8 else "Linen"
            if identity=="recruit_arden":return "Leather" if i>=8 else "Quilt"
            if identity in {"recruit_tem","recruit_linnet"}:return "Linen"
            if identity=="recruit_sable" and i in (5, 6, 7):return "Linen"
            if identity=="olt" and i in (8,9):return "Thread" if i==9 else "Trim"
            if i==4:return "Cloth" if identity=="recruit_jory" else "Trim"
            if i>5 and exposed:return "Skin"
            return "Quilt" if i<4 and "quilt" in entry else "Cloth"
        tube(art,arm,sleeve_material,sleeve,plane="x",sides=28 if "quilt" in entry else 20,fold=.0024)
        if identity=="recruit_tem":
            tem_mantle_shoulders(art,a,b,shoulder_rx,sleeve)
        if identity=="recruit_linnet":
            linnet_shoulder_stole(art,a,b,shoulder_rx,sleeve,side)
        if identity=="una_embassy":
            una_embassy_sleeve(art,a,b,shoulder_rx,sleeve)
        if identity=="yuna_palace":
            yuna_palace_sleeve(art,a,b,shoulder_rx,sleeve,side)
        if identity=="rhea_officer":
            def braid(t,angle,relief=0):
                center=a.lerp(b,t)
                radius=shoulder_rx*(.98-.24*t)+.008+relief
                return center+Vector((0,radius*math.cos(angle),radius*.95*math.sin(angle)))
            for lane in (.12,.23,.34):
                stitch=[braid(lane+.030*math.sin(i*.53),lerp(1.40,3.56,i/22)) for i in range(23)]
                lock(art,stitch,.0026,.0016,"RheaGold",sleeve,density=1)
                for index in range(2,20,3):
                    t=lane+.030*math.sin(index*.53)
                    angle=lerp(1.40,3.56,index/22)
                    leaf=[braid(t,angle),braid(t+.027,angle+.048,.002),braid(t+.065,angle+.144)]
                    lock(art,leaf,.0038,.0016,"Thread",sleeve,density=2)
        if identity=="esme_abbey":
            band=tube_segment(a,b,[(t,shoulder_rx*r,shoulder_rx*r*.93) for t,r in
                [(.23,1.021),(.27,1.033),(.31,1.016),(.36,.99),(.39,.974)]])
            tube(art,band,lambda i,j:"Thread" if i in (0,3) or j%4==0 else "Linen",sleeve,plane="x",sides=24)
        if identity=="tovin_survey":
            shoulder = []
            for i in range(13):
                t = i / 12
                center = a.lerp(b, lerp(-.14, .49, t))
                span = shoulder_rx * (.93 + .24 * math.sin(math.pi * t * .84))
                row = []
                for j in range(29):
                    u = j / 28
                    angle = lerp(.40, 3.70, u)
                    radius = span + .004 * math.cos(u * TAU * 2) * t
                    p = center + Vector((0, radius * math.cos(angle), radius * math.sin(angle)))
                    row.append((p, sleeve(p), (u,t), .94 + .11 * math.sin(t * 6 + u * 12)))
                shoulder.append(row)
            art.rings(shoulder, lambda i,j: "SurveySeam" if i==10 or j in (0,27) else "Mantle",
                      False, side=="r")
        if identity=="recruit_sable":
            sable_shoulder(art,a,b,shoulder_rx,sleeve,side)
        if identity=="recruit_arden":
            arden_shoulder_binding(art,a,b,shoulder_rx,sleeve,side)
        if identity in {"oren_bridge","rook_abbey","petra_aqueduct","elian_officer"}:
            oren_shoulder(art,a,b,shoulder_rx,sleeve,side)
        if identity=="recruit_meret" and side=="l":
            wrap=tube_segment(a,b,[(t,shoulder_rx*r,shoulder_rx*(r-.04)) for t,r in [(.25,1.03),(.28,1.034),(.37,.994),(.41,.97)]])
            tube(art,wrap,lambda i,j:"ScarfStripe" if i==1 and j in (5,9,13) else "Linen",sleeve,plane="x",sides=20,fold=.0018)
        if identity in {"voss","renn","cale","orr","vale","kest","mal","flint","regent_guard","sera_road","mara_river","nell_courier","cassian_field","faye_woodland","silas_watch","ari_falconer"}:
            hunter=identity in {"cale","sera_road","mara_river","nell_courier","faye_woodland","silas_watch","ari_falconer"}
            def cap_point(t,angle,relief=0):
                center=a.lerp(b,lerp(-.14,.42 if hunter else .49,t))
                size=shoulder_rx*(.89+(.32 if hunter else .42)*math.sin(t*math.pi*.79))+relief
                if identity=="cassian_field":
                    size+=.008*math.sin(t*math.pi)**.67-.014*smooth(.52,1,t)
                    angle=lerp(angle,1.8,smooth(.81,1,t)*.20)
                return center+Vector((0,size*math.cos(angle),size*math.sin(angle)))
            shoulder=[]
            for i in range(12):
                t=i/11
                row=[]
                for j in range(27):
                    angle=lerp(.09,3.54,j/26)
                    p=cap_point(t,angle)
                    row.append((p,sleeve(p),(j/26,t),.91+.12*math.cos(angle*3+t*4)))
                shoulder.append(row)
            art.rings(shoulder,lambda i,j:"Thread" if i in (0,10) or j in (0,25) else "CoatFacing" if identity=="silas_watch" else "Trim" if identity=="faye_woodland" else "Leather" if hunter else "Steel",
                      wrapped=False,reverse=side=="r")
            if identity=="cassian_field":
                for seam in (.73,.83,.92):
                    strip=[]
                    for i in range(5):
                        t=seam-.020+.010*i
                        strip.append([
                            (point,sleeve(point),(j/24,i/4),.92+.11*math.sin(j*.17))
                            for j in range(25) for point in [cap_point(t,lerp(.22,3.39,j/24),.0042)]
                        ])
                    art.rings(strip,lambda i,j:"BrassShadow" if i in (0,3) else "Thread",False,reverse=side=="r")
            stem=[cap_point(.57+.09*math.sin(t*5),lerp(1.79,3.22,t),.003) for t in (i/12 for i in range(13))]
            lock(art,stem,.0023,.0017,"Thread",sleeve)
            for i in range(6):
                angle=1.91+i*.223
                width=.57+.09*math.sin((angle-1.79)/1.43*5)
                sign=1 if i%2 else -1
                lock(art,[cap_point(width,angle,.004),cap_point(width+.068*sign,angle-.072,.009),
                          cap_point(width+.150*sign,angle-.118,.006)],.0049,.0019,"Thread",sleeve)
        if identity in {"sera","sera_road"}:
            sera_armguards(art,b,c,lower,side)
        elif job not in {"Warden","Arcanist"}:
            heavy=job in {"Knight","Rider","Vanguard"} and identity!="recruit_jory"
            guards=tube_segment(b,c,[(.16,.056,.051),(.23,.060,.052),(.33,.061,.052),
                                     (.57,.054,.049),(.79,.044,.040),(.89,.038,.033)])
            tube(art,guards,lambda i,j:"Thread" if i in (0,4) else "Steel" if heavy else "Leather",
                 lambda p:weights(lower,lower),sides=18,plane="x")
        elif job=="Warden":
            cuff=tube_segment(b,c,[(.82,.042,.040),(.88,.043,.041),(.96,.044,.040)])
            tube(art,cuff,lambda i,j:"Trim" if i else "Thread",lambda p:weights(lower,lower),sides=18,plane="x")
        palm=bone("middle_01_"+side)
        tube(art,tube_segment(c,palm,[(-.16,.033,.025),(0,.038,.026),(.44,.047,.027),
             (.71,.050,.028),(1.04,.039,.022)]),"Skin" if not exposed and job in {"Arcanist","Warden"} else "Leather",
             lambda p:weights(wrist,wrist),sides=14,plane="x")
        for digit in ("thumb","index","middle","ring","pinky"):
            names=[f"{digit}_{i:02d}_{side}" for i in range(1,4)]
            points=list(map(bone,names))+[bone(f"{digit}_04_leaf_{side}")]
            sizes=[.014,.013,.011,.006] if digit!="pinky" else [.012,.010,.009,.005]
            rows=[(pos,r,r*.88) for pos,r in zip(points,sizes)]
            rows.append((points[-1]+(points[-1]-points[-2])*.18,.002,.002))
            def grip(p):
                x=abs(p.x)
                for index in range(2):
                    if x<abs(points[index+1].x):
                        return weights(names[index],names[index+1],smooth(abs(points[index].x),abs(points[index+1].x),x)*.5)
                return weights(names[-1],names[-1])
            tube(art,rows,"Skin" if job in {"Arcanist","Warden"} else "Leather",grip,sides=7,plane="x")
        thigh,calf,foot,ball=[f"{k}_{side}" for k in ("thigh","calf","foot","ball")]
        a,b,c=map(bone,(thigh,calf,foot))
        waist_limit=a.copy();waist_limit.x*=.84
        thigh_radius=.078*breadth*(1 if female else 1.12)
        pants=tube_segment(b,waist_limit,[(-.10,.064,.064),(.02,.067,.071),(.24,thigh_radius*.97,thigh_radius),
            (.51,thigh_radius*1.12,thigh_radius*1.07),(.81,thigh_radius*1.10,thigh_radius*1.01),(1.05,.076,.082)])
        tube(art,pants,"Pants",lambda p:weights(calf,thigh,smooth(b.z-.068,b.z+.060,p.z)),fold=.0022)
        shin=tube_segment(c,b,[(0,.047,.048),(.15,.050,.052),(.36,.054,.057),(.63,.065,.069),
                                  (.84,.072,.076),(.99,.074,.074),(1.028,.073,.071)])
        tube(art,shin,lambda i,j:"Thread" if i==5 else "Leather" if i in (1,2,3) and job=="Knight" else "Boot",
             lambda p:weights(foot,calf,smooth(c.z*.95,c.z+.15,p.z)),fold=.0019)
        if job in {"Knight","Rider"}:
            greave=[]
            for row in range(7):
                t=row/6
                center=c.lerp(b,lerp(.31,.88,t))
                radius=lerp(.056,.077,t)
                greave.append([
                    (center+Vector((radius*math.sin(a),-radius*1.06*math.cos(a),0)),
                     weights(calf,calf),(j/10,t),.91+.16*math.cos(a))
                    for j in range(11) for a in [lerp(-.70,.70,j/10)]
                ])
            art.rings(greave,lambda i,j:"Thread" if i in (0,5) else "Steel",False)
        x=c.x
        toe=bone(ball)
        tube(art,[((x,lerp(c.y,toe.y,.71),.018),.050,.118),((x,lerp(c.y,toe.y,.72),.024),.059,.132),
                  ((x,lerp(c.y,toe.y,.68),.045),.060,.132),((x,lerp(c.y,toe.y,.42),.067),.053,.107),
                  ((x,c.y,.098),.049,.064),((x,c.y,.147),.044,.048)],
             lambda i,j:"Leather" if i==0 else "Boot",lambda p:weights(foot,ball,1-smooth(-.13,-.012,p.y)),sides=22)
    top=bone("Head")
    def collar_weight(p):
        return weights("neck_01","Head",smooth(neck.z-.01,top.z+.015,p.z))
    tube(art,[((0,neck.y,neck.z-.04),.058,.052),((0,neck.y,neck.z+.007),.050,.046),
              ((0,top.y,top.z+.031),.048,.048)],"Skin",collar_weight,sides=26)
    collar_height=.048 if job in {"Knight","Rider","Warden"} else .027
    if identity=="dame_vey":
        vey_armor(art, neck, chest, depth, waist, spine)
    elif identity=="recruit_jory":
        jory_courier_coat(art,neck,chest,depth,waist,spine,collar_weight)
    elif identity=="recruit_meret":
        meret_surgeon_coat(art,neck,chest,depth,waist,spine,collar_weight)
    elif identity=="recruit_linnet":
        linnet_reader_layers(art,neck,chest,depth,waist,spine)
    elif identity=="recruit_arden":
        arden_padded_jack(art,neck,waist,torso,spine)
    elif identity=="cassian_field":
        cassian_field_coat(art,neck,chest,torso,spine,collar_weight)
    elif identity=="rhea_officer":
        rhea_officer_jacket(art,neck,chest,depth,waist,torso,spine,collar_weight)
    elif identity=="una_embassy":
        una_embassy_coat(art,neck,chest,depth,waist,torso,spine,collar_weight)
    elif identity=="elian_officer":
        elian_officer_armor(art,neck,chest,depth,waist,torso,spine,collar_weight)
    elif identity=="bram_riding":
        bram_riding_clothes(art,neck,chest,depth,waist,spine,collar_weight)
    elif identity=="galen_garden":
        galen_garden_clothes(art,neck,waist,chest,torso,spine,collar_weight)
    elif identity=="faye_woodland":
        faye_woodland_clothes(art,neck,chest,depth,waist,spine,collar_weight)
    elif identity=="tovin_survey":
        tovin_survey_clothes(art,neck,waist,chest,torso,spine)
    elif identity=="ari_falconer":
        ari_falconer_clothes(art,neck,chest,depth,waist,torso,spine,collar_weight)
    elif identity=="sera_road":
        sera_road_clothes(art,neck,chest,depth,spine,collar_weight)
    elif identity=="petra_aqueduct":
        petra_aqueduct_armor(art,neck,chest,depth,waist,spine)
    elif identity=="rook_abbey":
        rook_abbey_armor(art,neck,chest,depth,waist,spine,collar_weight)
    elif identity=="oren_bridge":
        oren_bridge_armor(art,neck,chest,depth,waist,spine)
    elif identity=="ivo_infirmary":
        ivo_infirmary_clothes(art,neck,waist,chest,torso,spine,collar_weight)
    elif identity=="esme_abbey":
        esme_abbey_clothes(art,neck,waist,chest,torso,spine,collar_weight)
    elif identity=="maelin_hospice":
        maelin_hospice_clothes(art,neck,chest,torso,spine)
    elif identity=="noor_observatory":
        noor_observatory_robes(art,neck,chest,depth,waist,spine)
    elif identity=="compositor":
        compositor_press_clothes(art,neck,chest,depth,waist,torso,spine,collar_weight)
    elif identity=="imperial_arcanist":
        imperial_reader_mantle(art,neck,chest,depth,waist,torso,spine,collar_weight)
    elif identity=="imperial_warden":
        imperial_warden_vestments(art,neck,chest,waist,torso,spine,collar_weight)
    elif identity in {"imperial_vanguard","imperial_rider"}:
        imperial_vanguard_wrap(art,neck,chest,depth,waist,torso,spine,collar_weight)
    elif identity in {"imperial_duelist","loose_leaf_keeper"}:
        imperial_duelist_clothes(art,neck,chest,depth,waist,torso,spine,collar_weight,
                                 keeper=identity=="loose_leaf_keeper")
    elif identity=="imperial_corsair":
        imperial_corsair_layers(art,neck,chest,depth,waist,torso,spine,collar_weight)
    elif identity=="imperial_ranger":
        gallery_ranger_scarf(art,neck,depth)
        gallery_ranger_harness(art,neck,chest,waist,torso,spine)
    elif identity=="vela_lamp":
        vela_lightkeeper_clothes(art,neck,chest,depth,waist,spine)
    elif identity=="hale_furnace":
        hale_furnace_clothes(art,neck,chest,depth,waist,spine)
    elif identity=="dax_quay":
        dax_quay_clothes(art,neck,chest,depth,waist,spine)
    elif identity=="mara_river":
        mara_captains_coat(art,neck,chest,depth,waist,spine,collar_weight)
    elif identity=="nell_courier":
        nell_courier_coat(art,neck,chest,depth,waist,spine,collar_weight,torso)
    elif identity=="yuna_palace":
        yuna_palace_jacket(art,neck,chest,waist,torso,spine,collar_weight)
    elif identity=="silas_watch":
        silas_watch_coat(art,neck,chest,depth,waist,torso,spine,collar_weight)
    elif identity=="tarin_observatory":
        tarin_observatory_coat(art,neck,chest,depth,spine)
    elif identity!="olt":
        tube(art,[((0,neck.y,neck.z-.022),.075,.070),
                  ((0,neck.y,neck.z+.006),.067,.062),
                  ((0,neck.y+.006,neck.z+collar_height),.060,.054),
                  ((0,neck.y+.006,neck.z+collar_height+.007),.058,.053)],
             lambda i,j:"Thread" if i==2 else "Trim",collar_weight,sides=28,fold=.0012)
    if identity in {"voss","orr","vale","kest","mal","flint"}:
        armored_mantle(art,neck,chest,depth,waist,spine,identity)
    if identity=="mal":
        engineer_tools(art,chest,depth,waist,spine)
    if identity=="renn":
        tollhouse_harness(art,neck,chest,depth,waist,spine)
    if identity=="regent_guard":
        tollhouse_harness(art,neck,chest,depth,waist,spine,"Linen")
    if identity=="cale":
        surveyor_mantle(art,neck,chest,depth,spine,"Hood",room=.030)
    if identity in {"ash","sen","vael"}:
        ceremonial_robes(art,neck,chest,depth,waist,spine,identity)
    if identity=="the_binder":
        surveyor_mantle(art,neck,chest,depth,spine,pin=False,room=.029)
        for side in (-1,1):
            collar=[]
            for index in range(7):
                t=index/6
                row=[]
                for across in range(12):
                    u=across/11
                    p=Vector((side*(.033+.127*t)*u,neck.y-depth*(1.26-.15*t)-.008*u,
                              neck.z-.167+.213*t+.016*math.sin(u*math.pi)))
                    row.append((p,spine(p),(u,t),.92+.10*math.sin(t*3+u*7)))
                collar.append(row)
            art.rings(collar,lambda i,j:"Thread" if i==5 or j==10 else "ScarfStripe",False,side>0)
        binding=Vector((0,neck.y-depth*1.36,neck.z-.218))
        tube(art,[(binding+Vector((0,0,z)),w,d) for z,w,d in
                  [(-.044,.012,.005),(-.040,.018,.007),(-.021,.015,.008),(.022,.015,.008),(.040,.019,.007),(.048,.011,.005)]],
             lambda i,j:"Thread" if i in (0,2,4) else "Leather",spine,sides=12)
    if identity=="edrin":
        edrin_uniform(art, neck, chest, depth, waist, spine)
    if identity=="noll":
        surveyor_mantle(art, neck, chest, depth, spine)
    if identity in {"strake","hedd"}:
        river_uniform(art,neck,chest,depth,waist,spine,identity=="hedd")
    if identity in {"pell","brann"}:
        council_armor(art,neck,chest,depth,waist,spine,identity=="pell")
    if identity in {"durn","fennel","barrow"}:
        corsair_officer_coat(art,neck,chest,depth,waist,spine,identity)
    if identity in {"olt","vey_herald"}:
        ward_clerk_layers(art,neck,chest,depth,spine,identity=="vey_herald")
    if identity=="linn":
        picket_fur(art,neck,chest,depth,spine)
    if identity=="recruit_sable":
        sable_lamellar(art,neck,chest,depth,waist,spine)
    if identity=="recruit_tem":
        tem_wayfarer_cowl(art,neck,chest,depth,waist,torso,spine)
    return art

def make_head(bone,entry,gender):
    art=Mesh()
    origin=bone("Head")
    origin+=Vector((0,.003,-.018))
    feminine=gender=="female"
    shape=entry.get("face_shape","tapered")
    jaw={"broad":1.15,"soft":1.02,"angular":1.06,"tapered":.94}[shape]
    nose_length={"broad":.020,"soft":.018,"angular":.022,"tapered":.019}[shape]
    scale=(1.03 if feminine else 1.105)*(.975 if shape=="soft" else 1.0)
    hair_style="ringlets" if entry["id"] in {"ash","sen"} else entry.get("hair_detail",entry.get("hair_style","short"))
    enemy_headgear=entry.get("team")=="enemy" and not entry.get("open_head",False)
    field_hood=enemy_headgear and entry["id"] in {"imperial_arcanist","imperial_warden"}
    if field_hood:hair_style="short"
    vanguard=entry["id"]=="imperial_vanguard"
    duelist=entry["id"]=="imperial_duelist"
    corsair=entry["id"]=="imperial_corsair"
    keeper=entry["id"]=="loose_leaf_keeper"
    compositor=entry["id"]=="compositor"
    jory=entry["id"]=="recruit_jory"
    sable=entry["id"]=="recruit_sable"
    meret=entry["id"]=="recruit_meret"
    tem=entry["id"]=="recruit_tem"
    linnet=entry["id"]=="recruit_linnet"
    arden=entry["id"]=="recruit_arden"
    ivo=entry["id"]=="ivo"
    nell=entry["id"]=="nell"
    yuna=entry["id"]=="yuna"
    silas=entry["id"]=="silas"
    elian=entry["id"]=="elian"
    ari=entry["id"]=="ari"
    esme=entry["id"]=="esme"
    maelin=entry["id"]=="maelin"
    tovin=entry["id"]=="tovin"
    dax=entry["id"]=="dax"
    hale=entry["id"]=="hale"
    rook=entry["id"]=="rook"
    galen=entry["id"]=="galen"
    petra=entry["id"]=="petra"
    vela=entry["id"]=="vela"
    noor=entry["id"]=="noor"
    faye=entry["id"]=="faye"
    una=entry["id"]=="una"
    cassian=entry["id"]=="cassian"
    rhea=entry["id"]=="rhea"
    sera=entry["id"]=="sera"
    if esme or maelin or vela or noor or faye or una or cassian or petra or hale or yuna or ari:hair_style="short"
    if rhea or sera:hair_style="short"
    if galen:hair_style="bald"
    head=[(.0,.012,.026,0),(.020,.042,.051,-.005),(.046,.066,.067,0),(.075,.078,.074,.004),
          (.104,.086,.080,.011),(.129,.090,.078,.015),(.157,.088,.075,.018),
          (.187,.079,.064,.019),(.213,.056,.048,.020),(.235,.025,.027,.019),(.243,.003,.004,.018)]
    if dax:
        head=head[:7]+[(.187,.084,.071,.019),(.212,.067,.056,.021),
                         (.231,.044,.040,.022),(.240,.022,.024,.021),(.243,.003,.004,.019)]
    fixed=lambda p:weights("Head","Head")
    def skull(z,a,extra=0):
        for lo,hi in zip(head,head[1:]):
            if z<=hi[0]+1e-6:
                r=(z-lo[0])/(hi[0]-lo[0])
                rx,ry,cy=(lerp(u,v,r) for u,v in zip(lo[1:],hi[1:]))
                break
        width=lerp(jaw,1,smooth(.030,.143,z))
        x=math.sin(a)*(rx*width*scale+extra)
        front=math.cos(a)
        y=cy-math.copysign(abs(front)**(.70 if front>0 else 1),front)*(ry*scale+extra)
        power=max(0,front)**1.4
        nose=nose_length*math.exp(-(x/.018)**2-((z-.087)/.014)**2)
        bridge=.008*math.exp(-(x/.014)**2-((z-.108)/.027)**2)
        eye=.009*math.exp(-((abs(x)-.042)/.025)**2-((z-.121)/.018)**2)
        cheek=.008*math.exp(-((abs(x)-.052)/.028)**2-((z-.104)/.027)**2)
        mouth=.005*math.exp(-(x/.030)**2-((z-.066)/.012)**2)
        y+=power*(-nose-bridge+eye-cheek-mouth)
        return origin+Vector((x,y,z*scale))
    rows=[]
    portrait_u_scale=2.88 if sera else 3.1
    portrait_fade=(.32,.72) if sera else (.40,.78)
    for i in range(37):
        z=i/36*head[-1][0]
        row=[]
        for j in range(64):
            a=j/64*TAU
            p=skull(z,a)
            local=p-origin
            facing=math.cos(a)
            projection=(.5+local.x*portrait_u_scale/scale,.521+(z-.121)*3.36)
            row.append((p,fixed(p),projection if facing>0 else (.45,.46),smooth(*portrait_fade,facing)))
        rows.append(row)
    art.rings(rows,"CompanyFace")
    for side in (-1,1):
        x=side*.088*scale
        ears=[(origin+Vector((x,0 if i%2 else .003,z*scale)),w,d)
              for i,(z,w,d) in enumerate([(.065,.004,.008),(.075,.011,.012),
               (.104,.016,.019),(.13,.013,.016),(.146,.004,.005)])]
        tube(art,ears,"Skin",fixed,sides=13)
    def point(x,y,z):
        return origin+Vector((x*scale,y*scale,z*scale))
    def hair_pose(p):
        return weights("Head","spine_03",.78*(1-smooth(-.13,-.015,p.z-origin.z)))
    helmet_style=entry.get("helmet_style","")
    helmet=enemy_headgear and not helmet_style and entry["job"] in {"Knight","Rider"}
    if hair_style!="bald" and not helmet:
        cap=[]
        fringe={"voss":"tousled","vale":"swept"}.get(entry["id"],entry.get("hair_fringe","parted"))
        hairline,volume,sweep,part,strands=FRINGES[fringe]
        if hair_style=="braided_bun":
            hairline,volume,part,strands=.179,.023,.45,0
        if hair_style=="ringlets":
            hairline,volume,strands=.166,.023,0
        if jory:
            hairline,volume,part,strands=.186,.020,.14,0
        if sable:
            hairline,volume,part,strands=.156,.008,0,0
        if meret:
            hairline,volume,part,strands=.180,.011,.15,0
        if tem:
            hairline,volume,part,strands=.196,.014,.13,0
        if linnet:
            hairline,volume,part,strands=.185,.010,.19,0
        if arden:
            hairline,volume,part,strands=.158,.004,.05,0
        if vanguard:
            hairline,volume,part,strands=.177,.013,.21,0
        if duelist:
            hairline,volume,part,strands=.181,.016,-.13,0
        if corsair:
            hairline,volume,part,strands=.183,.012,.32,0
        if keeper:
            hairline,volume,part,strands=.172,.018,-.19,0
        if compositor:
            hairline,volume,part,strands=.174,.020,.16,0
        if ivo:
            hairline,volume,part,strands=.180,.025,.17,0
        if maelin:
            hairline,volume,part,strands=.179,.021,.27,0
        if tovin:
            hairline,volume,part,strands=.166,.021,.15,0
        if nell:
            hairline,volume,part,strands=.185,.027,.16,0
        if yuna:
            hairline,volume,part,strands=.177,.022,.05,0
        if silas:
            hairline,volume,part,strands=.181,.023,.22,0
        if elian:
            hairline,volume,part,strands=.175,.027,.20,0
        if ari:
            hairline,volume,part,strands=.169,.014,.09,0
        if esme:
            hairline,volume,part,strands=.187,.023,.23,0
        if vela:
            hairline,volume,part,strands=.179,.027,.24,0
        if noor:
            hairline,volume,part,strands=.174,.029,.14,0
        if faye:
            hairline,volume,part,strands=.179,.026,-.19,0
        if una:
            hairline,volume,part,strands=.183,.029,.20,0
        if cassian:
            hairline,volume,part,strands=.181,.027,-.12,0
        if rhea:
            hairline,volume,part,strands=.181,.022,-.21,0
        if sera:
            hairline,volume,part,strands=.181,.022,-.24,0
        if rook:
            hairline,volume,part,strands=.190,.010,.015,0
        if hale:
            hairline,volume,part,strands=.176,.010,0.0,0
        if petra:
            hairline,volume,part,strands=.171,.010,.18,0
        def hair_edge(a):
            return lerp(.067,hairline,smooth(-.40,.95,math.cos(a)))+.040*math.sin(a*1.7)*part
        for i in range(16):
            row=[]
            t=i/15
            for j in range(64):
                a=TAU*j/64
                groove=math.sin(a*18+t*2.8)
                edge=hair_edge(a)
                if entry["id"]=="voss":edge+=.013*math.sin(a*6)+.005*math.cos(a*13)
                if vanguard:edge+=.007*math.sin(a*7+.41)+.0035*math.cos(a*13)
                z=lerp(edge,.243,t)
                p=skull(z,a,.006+volume*.40*(1-t)+.0015*groove)+Vector((0,0,volume*(.24+.72*t)))
                dye=.94+.105*math.sin(a*8+t*2.8)+.038*groove
                if sable:dye=.93+.041*math.cos(a*7+t*3)+.017*groove
                if ivo:
                    wave=a*13 + 7*t + 1.4*math.sin(a*3 - t*6)
                    ridge=math.cos(wave)*.0045*math.sin(math.pi*t)**.55
                    p+=Vector((math.sin(a),-math.cos(a),.55))*ridge
                    dye=.88+.096*math.cos(wave)+.058*math.cos(wave*2-.79)+.085*math.cos(a*4+t*8)
                if nell:
                    wave=math.cos(13*a+7*t+1.15*math.sin(4*a-4*t))
                    p+=Vector((math.sin(a),-math.cos(a),.67))*(.0041*wave*math.sin(math.pi*t)**.62)
                    dye=.91+.12*wave+.067*math.cos(a*8+t*5)
                if esme or vela or noor or faye or una or cassian or yuna or silas or elian or rhea:
                    wave=math.cos(a*16+t*6+math.sin(a*4-t*3))
                    p+=Vector((math.sin(a),-math.cos(a),.56))*(.0033*wave*math.sin(math.pi*t)**.60)
                    dye=.90+.11*wave+.059*math.cos(a*7+t*5)
                if hair_style=="braided_bun":
                    wave=math.cos(a*18-t*8+.9*math.sin(a*4))
                    p+=Vector((math.sin(a),-math.cos(a),.24))*(.0022*wave*(1-t*.55))
                    dye=.88+.09*wave+.16*math.cos(a*6-t*5)
                row.append((p,fixed(p),(j/64,t),dye))
            cap.append(row)
        if vanguard or arden or ivo or nell or esme or vela or noor or una or cassian or rook or petra or hale or yuna or silas or elian or ari or rhea or sera or compositor:
            center = skull(.243,0).lerp(skull(.243,TAU/2),.5)+Vector((0,0,.026 if ivo or nell or esme or vela or noor or una or cassian else .021 if yuna or silas or elian or rhea or sera else .012 if petra or ari else .006))
            cap.append([(center.lerp(p,.47),fixed(center),uv,dye) for p,_,uv,dye in cap[-1]])
            cap.append([(center,fixed(center),uv,.91) for _,_,uv,_ in cap[-1]])
        art.rings(cap,"Hair")
        if compositor:compositor_rolled_hair(art,skull,point,fixed)
        if vanguard:imperial_vanguard_hair(art,skull,fixed)
        if duelist:imperial_duelist_hair(art,skull,point,fixed)
        if corsair:imperial_corsair_hair(art,skull,point,fixed,hair_pose)
        if rook:rook_waves(art,skull,fixed)
        if tovin:tovin_survey_hair(art,skull,point,fixed,hair_edge,hair_pose)
        if hale:scalp_coils(art,skull,fixed,hair_edge,1.12,gray_temples=True)
        for i in range(strands):
            t=i/(strands-1)
            a=lerp(-1.44,1.44,t)
            end=hair_edge(a)+(.008 if fringe in {"cropped","receding"} else -.012)
            end+=.007*math.sin(i*2.4)
            lock(art,[
                skull(.230,a*.48+part*1.4,.010)+Vector((0,0,volume*.78)),
                skull(.214,a*.71+part*.82,.011)+Vector((0,0,volume*.57)),
                skull(lerp(end,.212,.44),a+part*.26,.010),
                skull(end,a,.008)+Vector((math.sin(a)*sweep*.11,0,0)),
            ], .015 if fringe=="cropped" else .017,.0055,"Hair",hair_pose,.92+.038*(i%3))
        if entry["id"]=="voss":
            for i in range(17):
                a=lerp(-2.39,2.14,i/16)
                end=.155+.021*math.cos(a*.90)+.014*math.sin(i*2.47)
                lock(art,[skull(.226,a*.44+.58,.021),skull(.212,a*.71+.29,.029),
                          skull(lerp(end,.212,.49),a+.18,.027),skull(end,a,.025)],
                     .010+.002*math.sin(i*2.5),.0085,"Hair",fixed,.82+.062*(i%4))
    if hair_style=="long" and not helmet:
        for i in range(11):
            x=lerp(-.089,.089,i/10)
            if entry["id"]=="strake":
                lock(art,[point(x*.78,.055,.218),point(x,.104,.130),point(x*1.19,.116,.038),
                          point(x*1.45+.009*math.sin(i),.115,-.031),
                          point(x*1.53,.093,-.112+.03*math.cos(i*1.9))],
                     .019,.013,"Hair",hair_pose,.83+.054*(i%4))
                continue
            lock(art,[point(x*.79,.05,.219),point(x,.105,.120),point(x*1.35,.111,-.016),
                      point(x*1.55+.014*math.sin(i),.121,-.128),point(x*1.36,.12,-.241+.06*abs(x)/.09)],
                 .025,.014,"Hair",hair_pose,.88+.04*(i%4))
    if hair_style=="braided_bun":
        center=Vector((entry.get("bun_side",-.023),.091,entry.get("bun_height",.107)))
        tube(art,[(point(center.x,center.y+.021,center.z+z),w,d) for z,w,d in
                  [(-.044,.012,.017),(-.035,.037,.031),(-.012,.052,.047),
                   (.018,.051,.045),(.036,.035,.028),(.044,.006,.012)]],
             "Hair",fixed,sides=28)
        for strand in range(6):
            braid=[]
            for i in range(21):
                t=i/20
                a=t*TAU*.90+.64
                seam=math.sin(a*5+strand*TAU/6)
                braid.append(point(center.x+(.047+.007*seam)*math.sin(a),
                                   center.y+.042+.011*math.cos(a*5+strand*TAU/6),
                                   center.z+(.043+.007*seam)*math.cos(a)))
            lock(art,braid,.0115,.007,"Hair",fixed,.86+.04*strand)
        tie=[point(x+center.x+.023,y,z+center.z-.107) for x,y,z in
             [(-.063,.119,.122),(-.023,.146,.073),(.031,.115,.078)]]
        lock(art,tie,.004,.004,"HairTie",fixed)
        for side in (-1,1):
            lock(art,[skull(.175,side*.79,.013),skull(.135,side*1.08,.011),
                      skull(.086,side*1.34,.009),point(side*.083,-.029,.044)],
                 .004,.004,"Hair",fixed,.97)
        if entry["id"]=="fennel":
            for direction in (-1,1):
                for j in range(5):
                    a=direction*(.71+j*.16)
                    lock(art,[skull(.216,a*.85,.016),skull(.186,a+.16*direction,.026),
                              skull(.143,a-.14*direction,.017),skull(.099,a+.12*direction,.014)],
                         .0068,.0058,"SilverHair" if j in (2,3) else "Hair",fixed)
                ear=point(direction*.092,-.009,.059)
                hoop=[ear+Vector((0,.013*math.sin(t*TAU/16),.014*math.cos(t*TAU/16))) for t in range(16)]
                lock(art,hoop,.0025,.0022,"HairTie",fixed)
    if hair_style in {"ponytail","bun","braid","side_braid"} and not helmet and not tem:
        high=.118+float(entry.get("ponytail_rise",.03))
        tip=-.044 if hair_style=="bun" else -.226
        side=.106 if hair_style=="side_braid" else 0.0
        root=point(side*.20,.113,high)
        for i in range(9):
            phase=i/9*TAU
            x=math.cos(phase)*.027
            pipeline=[root+Vector((x,.012*math.sin(phase),0)),
                      point(x+side*.57,(.143 if side else .175)+.019*math.sin(phase),high*.72),
                      point(x+side*.98,.169 if not side else .008,high*.14),
                      point(x+side,.141 if not side else -.052,tip)]
            if hair_style in {"braid","side_braid"}:
                core=curve(pipeline,5)
                for j,p in enumerate(core):
                    t=j/(len(core)-1)
                    p.x+=.010*math.sin(t*TAU*3+phase);p.y+=.014*math.cos(t*TAU*3+phase)
                pipeline=core[::3]+[core[-1]]
            lock(art,pipeline,.012 if hair_style!="bun" else .023,.009,"Hair",hair_pose,.85+.055*(i%4))
        tube(art,[(root+Vector((0,0,dz)),.035,.028) for dz in (-.012,-.008,.001,.007)],
             "HairTie",fixed,sides=20)
    if jory:
        jory_hair(art,skull,fixed)
    elif ivo:
        ivo_waves(art,skull,fixed)
    elif nell:
        nell_waves(art,skull,point,fixed)
    elif yuna:
        yuna_palace_hair(art,skull,point,fixed,hair_pose)
    elif silas:
        silas_swept_hair(art,skull,point,fixed)
        silas_stubble(art,skull,point,fixed)
    elif elian:
        elian_silver_waves(art,skull,point,fixed,hair_pose)
    elif esme:
        esme_silver_braid(art,skull,point,fixed,hair_pose)
    elif maelin:
        maelin_hospice_braid(art,skull,point,fixed,hair_pose)
    elif faye:
        faye_woodland_hair(art,skull,point,fixed,hair_pose)
    elif noor:
        noor_observatory_hair(art,skull,point,fixed,hair_pose)
    elif vela:
        vela_lightkeeper_hair(art,skull,point,fixed,hair_pose)
    elif una:
        una_embassy_hair(art,skull,point,fixed)
    elif cassian:
        cassian_tied_hair(art,skull,point,fixed,hair_pose)
    elif rhea:
        rhea_auburn_waves(art,skull,point,fixed,hair_pose)
    elif sera:
        sera_swept_hair(art,skull,point,fixed,hair_pose)
    elif petra:
        petra_engineer_hair(art,skull,point,fixed,hair_edge)
    elif sable:
        sable_coils(art,skull,point,fixed,hair_edge)
    elif arden:
        scalp_coils(art,skull,fixed,hair_edge,1.25)
        arden_beard(art,skull,fixed)
    elif keeper:
        scalp_coils(art,skull,fixed,hair_edge,1.20,gray_temples=True)
        for index, angle in enumerate((-.92,-.56,-.23,.18,.49,.78)):
            curl = [skull(.225,angle+.26,.022),skull(.202,angle-.19,.034),
                    skull(.177,angle-.17,.037),skull(.154+.012*abs(angle),angle+.10,.019),
                    skull(.163+.015*abs(angle),angle+.29,.006)]
            lock(art,curl,.014,.010,"Hair",fixed,.92+.046*(index%3))
    elif ari:
        ari_curls_and_hood(art,skull,point,fixed,hair_pose)
    elif hair_style=="curls" and not helmet:
        for i in range(15):
            a=i/15*TAU
            x,y=math.cos(a)*.078,math.sin(a)*.060
            lock(art,[point(x*.7,y,.218),point(x*1.16,y*1.40,.196),
                      point(x*1.23-.015,y*1.27,.147),point(x*1.15+.010,y*.82,.096)],
                .023,.017,"Hair",fixed,.86+.067*(i%4))
    if hair_style=="ringlets":
        strand_scale=.64 if entry["id"]=="noll" else 1.0
        for tier in range(3):
            for index in range(18):
                a=TAU*(index+.33*tier)/18
                start=.238-tier*.027
                end=.172-tier*.037+.038*max(0,math.cos(a))
                strand=[]
                for step in range(13):
                    t=step/12
                    spiral=t*TAU*(.77+.23*(index%3)/2)
                    angle=a+.22*math.sin(spiral)+t*.13*math.sin(a*3+index)
                    height=lerp(start,end,t)+.012*(1-math.cos(spiral))
                    strand.append(skull(min(height,.242),angle,(.015+.007*math.sin(t*math.pi))*strand_scale))
                lock(art,strand,.0086*strand_scale,.009*strand_scale,"Hair",fixed,.77+.084*((index+tier*2)%5))
    beard=entry.get("beard_style","")
    if galen:
        galen_silver_hair(art,skull,point,fixed)
        galen_long_beard(art,skull,point,fixed,hair_pose)
    elif rook:rook_short_beard(art,skull,fixed)
    elif dax:harbor_beard(art,skull,fixed)
    elif corsair:harbor_beard(art,skull,fixed,.024,.020,.82,"CorsairBeard")
    elif keeper:harbor_beard(art,skull,fixed,.017,.018,.85,"CorsairBeard")
    elif hale:hale_miner_beard(art,skull,fixed)
    elif beard in {"moustache","goatee","muttonchops"}:
        for side in (-1,1):
            for index in range(4):
                shift=.003*index
                lock(art,[point(.004*side,-.089,.075+shift),
                          point(.030*side,-.082,.067+shift),point(.052*side,-.062,.056+shift),
                          point(.073*side,-.035,.063+shift)],
                     .0065,.0044,"Hair",fixed,.86+index*.065)
        if beard=="goatee":
            for i in range(9):
                u=lerp(-1,1,i/8)
                lock(art,[point(.029*u,-.060,.047),point(.024*u,-.057,.029),
                          point(.014*u,-.043,.012),point(.008*u,-.031,.001)],
                     .006,.0048,"Hair",fixed,.83+.05*(i%4))
        elif beard=="muttonchops":
            for side in (-1,1):
                for i in range(8):
                    x=side*lerp(.047,.079,i/7)
                    lock(art,[point(x,-.028,.094),point(x*1.03,-.034,.064),
                              point(x*.86,-.044,.042),point(x*.69,-.034,.033)],
                         .011,.0064,"Hair",fixed,.70+.072*(i%5))
    elif not entry.get("clean_shaven",False) and (hair_style in {"beard","bald"} or beard or "stubble" in entry):
        long=entry.get("beard_style","")=="long"
        if "stubble" not in entry:
            count=13 if entry["id"]=="strake" else 9
            for i in range(count):
                t=lerp(-1,1,i/(count-1))
                if entry["id"]=="strake":
                    lock(art,[point(t*.062,-.042,.078+abs(t)*.020),
                      point(t*.055,-.066,.049+abs(t)*.017),
                      point(t*.047,-.066,.020+abs(t)*.011),
                      point(t*.036,-.051,-.005+.022*abs(t)+.006*math.sin(i*1.8))],
                         .011,.008,"Hair",fixed,.79+.035*(i%4))
                    continue
                lock(art,[point(t*.064,-.048,.063+abs(t)*.026),
                  point(t*.055,-.067,.037-abs(t)*.011),point(t*.041,-.065,.006 if not long else -.059),
                  point(t*.027,-.050,-.031 if not long else -.13)],
                .015,.008,"Hair",fixed,.72+.035*(i%4))
            if entry["id"]=="strake":
                for side in (-1,1):
                    lock(art,[point(.003*side,-.090,.074),point(.018*side,-.084,.071),
                              point(.032*side,-.072,.063),point(.041*side,-.063,.052)],
                         .008,.005,"Hair",fixed,.94)
    if helmet and entry["id"]=="kest":
        kest_helmet(art,skull,point,fixed,hair_pose)
    elif helmet and entry["id"]=="imperial_knight":
        ward_knight_helmet(art,skull,point,fixed,hair_pose)
    elif helmet and entry["id"] in {"renn","mal","flint","regent_guard"}:
        closed_helmet(art,skull,point,fixed,hair_pose,entry["id"])
    elif helmet and entry["id"] in {"orr","imperial_rider"}:
        marshal_helmet(art,skull,point,fixed,hair_pose,entry["id"]=="imperial_rider")
    elif helmet:
        # A swept brow and padded steel cheek guards leave eyes visible.
        helm=[]
        for i in range(14):
            t=i/13;row=[]
            for j in range(48):
                a=TAU*j/48
                bottom=lerp(.046,.157,smooth(.20,.95,math.cos(a)))
                crest=.017*math.sin(math.pi*t)**2*max(0,math.cos(a))
                p=skull(lerp(bottom,.243,t),a,.025-.008*t)+Vector((0,0,.010+crest))
                row.append((p,fixed(p),(j/48,t),.94+.10*math.cos(a*4+t*2)))
            helm.append(row)
        art.rings(helm,lambda i,j:"Thread" if i in (0,11) else "Steel")
        if entry["job"]=="Knight":
            visor=[]
            for i,h in enumerate((.018,.048,.079,.110,.115,.126,.131,.154,.163)):
                row=[]
                for j in range(29):
                    a=lerp(-1.08,1.08,j/28)
                    y=.030 if i in (4,5) else .033
                    p=skull(h,a,y)+Vector((0,-.004,0))
                    row.append((p,fixed(p),(j/28,i/8),.93+.08*math.cos(a*4+i)))
                visor.append(row)
            art.rings(visor,lambda i,j:"VisorSlit" if i==4 else "Thread" if i in (0,3,5,7) else "Steel",False)
    if helmet_style:
        river_helmet(art,skull,fixed,helmet_style)
    if entry["id"] in {"voss","vale"}:
        officer_mask(art,skull,fixed,entry["id"]=="voss")
    elif enemy_headgear and entry["id"]=="imperial_vanguard":
        imperial_vanguard_mask(art,skull,fixed)
    elif enemy_headgear and duelist:
        imperial_duelist_mask(art,skull,fixed)
    elif enemy_headgear and entry["job"] in {"Vanguard","Duelist","Ranger"}:
        mask=[]
        hunter=entry["id"] in {"cale","imperial_ranger"}
        height=15 if hunter else 7
        for i in range(height+1):
            t=i/height;row=[]
            for j in range(37):
                a=lerp(-1.48,1.48,j/36)
                z=lerp(.015,.117-.018*abs(math.sin(a)),t)
                fold=.005*math.sin(t*21+a*2)*math.sin(t*math.pi) if hunter else 0.0
                p=skull(z,a,.008+.005*math.cos(a*2)+fold)
                row.append((p,fixed(p),(j/36,t),.92+.16*math.sin(t*18+a)))
            mask.append(row)
        art.rings(mask,lambda i,j:"Thread" if i==height-1 else "Mask",False)
    if entry["id"] in {"cale","ash","sen","vael"}:
        lined_hood(art,point,hair_pose,entry["id"]!="cale")
    elif entry["id"]=="imperial_ranger":
        gallery_ranger_hood(art,point,hair_pose)
    elif entry["id"]=="the_binder":
        lined_hood(art,point,hair_pose,True,.047)
        for index in range(-3,4):
            x=index*.0043
            lock(art,[point(x,-.075,.046),point(x*.91,-.065,.031),point(x*.72,-.050,.008),
                      point(x*.54,-.047,-.027+abs(index)*.004)],.005,.0026,"SilverHair",fixed)
    elif field_hood:
        if entry["id"]=="imperial_arcanist":plum_caster_hood(art,point,hair_pose)
        else:field_warden_veil(art,point,hair_pose)
    elif "hood" in entry or enemy_headgear and entry["job"]=="Ranger":
        surveyor=entry["id"]=="noll"
        edge=1.02 if entry["id"]=="vey_herald" else .72 if surveyor else .51
        def hood_point(t,u,relief=0):
            a=lerp(edge,TAU-edge,u)
            rim=lerp(-.045,.084,smooth(.1,.8,math.cos(a)))
            z=lerp(rim,.241,t)
            breadth=.033*(1-.42*t)+(math.sin(math.pi*t)*.021 if surveyor else 0)
            return skull(max(0,z),a,breadth+relief)+Vector((0,.012,min(0,z)+.014))
        hood=[]
        for i in range(14):
            t=i/13;row=[]
            for j in range(39):
                a=lerp(edge,TAU-edge,j/38)
                p=hood_point(t,j/38)
                row.append((p,fixed(p),(j/38,t),.89+.13*math.sin(a*6+t*4)))
            hood.append(row)
        art.rings(hood,lambda i,j:"Thread" if j in (0,37) else "Hood",False)
        if surveyor:
            dots=[(.25,.048),(.42,.086),(.58,.059),(.72,.096)]
            for side in (-1,1):
                for progress,distance in dots:
                    u=distance if side<0 else 1-distance
                    center=hood_point(progress,u,.0045)
                    for index in range(8):
                        a=TAU*index/8
                        length=1 if index%2==0 else .51
                        tip=hood_point(progress+.067*math.cos(a)*length,u+.024*math.sin(a)*length,.0045)
                        lock(art,[center,tip],.0014,.0009,"Thread",fixed,1.02)
    if entry["id"] in {"ash","sen","vael"}:
        for side in (-1,1):
            band=[skull(lerp(.149,.167,t),side*lerp(.08,.92,t),.008) for t in (i/16 for i in range(17))]
            lock(art,band,.0029,.0022,"Thread",fixed)
        stone=skull(.144,0,.014)
        tube(art,[(stone+Vector((0,0,z)),w,d) for z,w,d in [(-.017,.002,.003),(-.010,.010,.006),
                   (.001,.013,.007),(.012,.007,.005),(.016,.002,.002)]],
             lambda i,j:"Thread" if i in (0,3) else "Jewel",fixed,sides=16)
    if entry.get("spectacles",False):
        for side in (-1,1):
            ring=[]
            for j in range(23):
                a=TAU*j/22
                x=side*(.042+.025*math.sin(a))
                ring.append(point(x,-.079+(.018 if abs(x)>.054 else 0),.122+.022*math.cos(a)))
            lock(art,ring,.0023,.0022,"Thread",fixed,1.08)
            lock(art,[point(side*.067,-.066,.125),point(side*.087,-.008,.132),
                      point(side*.093,.039,.119)],.0023,.0019,"Thread",fixed)
        lock(art,[point(-.018,-.080,.127),point(0,-.093,.136),point(.018,-.080,.127)],
             .0025,.0019,"Thread",fixed)
    if meret:
        meret_hair_and_cap(art,skull,fixed)
    if tem:
        tem_hair_and_wrap(art,skull,point,fixed,hair_pose)
    if linnet:
        linnet_hair(art,skull,fixed)
    if "circlet" in entry:
        band=[]
        for j,z in enumerate((.150,.155,.167,.172)):
            row=[]
            for i in range(29):
                angle=lerp(-1.19,1.19,i/28)
                raised=z+.012*abs(math.sin(angle))
                p=skull(raised,angle,.021)
                row.append((p,fixed(p),(i/28,j/3),.81+.16*math.cos(angle*5)))
            band.append(row)
        art.rings(band,"Thread",False)
        center=skull(.167,0,.024)
        tube(art,[(center+Vector((0,-.010,dy)),w,d) for dy,w,d in
                   [(-.019,.003,.007),(-.009,.013,.012),(.017,.013,.012),(.021,.003,.006)]],
             "Jewel",fixed,sides=12)
    return art

def generate(entry):
    identity=entry["id"]
    texture_id="lyra" if identity=="lyra_promotion" else identity
    body_rig=entry.get("body_rig","")
    female=identity in FEMALE or entry.get("team")=="enemy" and entry["job"] in ENEMY_FEMALE
    gender=body_rig.rsplit("_",1)[1] if body_rig else "female" if female else "male"
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(ROOT/"assets/models/quaternius"/f"duelist_{gender}.gltf"))
    armature=next(obj for obj in bpy.data.objects if obj.type=="ARMATURE")
    for obj in list(bpy.data.objects):
        if obj.type=="MESH":bpy.data.objects.remove(obj,do_unlink=True)
    armature.animation_data_clear()
    def bone(name):return armature.matrix_world @ armature.data.bones[name].head_local
    def lit(hex_code,factor):
        return "".join(f"{min(255,round(int(hex_code[i:i+2],16)*factor)):02x}" for i in (0,2,4))
    palette={"CompanyFace":entry["skin"],"Skin":entry["skin"],"Hair":lit(entry["hair"],1.14),
             "Cloth":lit(entry["cloth"],1.10),"Pants":lit(entry["cloth"],.77),"Trim":lit(entry["cape"],1.08),
             "Linen":"e8dac0","ScarfStripe":"814657","SashSeam":"452633","SurveySeam":"484969","Leather":"513429",
             "Boot":"47342a","Thread":entry.get("metal","bca36b"),"SilverHair":"aaa0a1",
             "Quilt":entry.get("quilt",entry["cloth"]),
             "Mantle":entry.get("mantle",entry["cape"]),"Fur":"b99b81",
             "HairTie":entry.get("hair_tie",entry["cape"]),
             "Mask":entry["cape"] if entry["job"]=="Ranger" else "473b3a",
             "Hood":entry.get("hood",entry["cloth"]),
             "Steel":entry.get("steel","7c8d9c"),"Jewel":entry.get("circlet","9b79a9"),
             "VisorSlit":"24252f","Faceplate":"52515a","Plume":"7f2c36"}
    if identity=="voss":palette["Hair"]="40312c"
    if identity=="recruit_sable":palette.update({"Steel":"467184","Cloth":"365963","Trim":"d8bd79", "Linen":"d5cbad", "SurveySeam":"7e6846", "Jewel":"dab681"})
    if identity=="recruit_meret":palette.update({"Cloth":"734453","Trim":"777a51","Jewel":"886339",
        "Linen":"e1d3b9","Hair":"6f4035","SurveySeam":"b2a172","MedicineGlass":"634550"})
    if identity=="recruit_tem":palette.update({"Trim":"7a7d53","Mantle":"7d855d","Cloth":"59644b",
        "Leather":"80583c","Hair":"3f5651","HairTie":"935038","Linen":"d1c0a1","SurveySeam":"a7b5a1"})
    if identity=="recruit_linnet":palette.update({"Trim":"686181","Cloth":"53516b","Hair":"c1b7a4",
        "Linen":"d9cfbb","ScarfStripe":"ad5450","Mantle":"655b7b","DressBinding":"c0ac84",
        "Leather":"765849","SashSeam":"a47e58"})
    if identity=="recruit_arden":palette.update({"Hair":"594034","Cloth":"865044","Quilt":"586784","Leather":"5d3d35","SashSeam":"ad7f62"})
    if identity=="recruit_jory":palette.update({"Cloth":"354761","Trim":"bd8c37","Leather":"624432"})
    if identity=="imperial_knight":palette["Faceplate"]="a79e8a"
    if identity=="cale":palette["SurveySeam"]="414531"
    if identity=="olt":palette.update({"Cloth":"704153","Trim":"535c71","Mantle":"67748a","SurveySeam":"515d74","Thread":"baa074","Leather":"593d35","ScarfStripe":"95473e"})
    if identity=="ash":palette["SurveySeam"]="633857"
    if identity=="imperial_arcanist":palette.update({"Hood":"674964","SurveySeam":"936883","Thread":"d4ad77",
        "Mantle":"633e58","Trim":"553549","ScarfStripe":"805c6b","BurnishedBrass":"ac8258"})
    if identity=="imperial_warden":palette.update({"Hood":"e4ddc8","SurveySeam":"b99f78","Thread":"c49b5f",
        "Trim":"713c43","ScarfStripe":"9a6f65","Linen":"e7ddc8","LinenSeam":"c1b39d","BurnishedBrass":"ac8159"})
    if identity=="imperial_vanguard":palette.update({"Faceplate":"666975","VisorSlit":"26282f","Trim":"81424a",
        "ScarfStripe":"66373b","BurnishedBrass":"b49a69","Thread":"c3a875","Leather":"71513b","Steel":"535c70","Hair":"39312e"})
    if identity=="imperial_duelist":palette.update({"EtchedLeatherMask":"3e3533","MaskSeam":"4d403b","Hair":"392f2b","HairTie":"553932",
        "CollarFacing":"794340","BurnishedBrass":"a88455","WrapWool":"483f40","WrapHem":"5b5150","SwordLeather":"79553c"})
    if identity=="compositor":palette.update({"Hair":"332c28","SilverHair":"aeaaa0",
        "Cloth":"465e59","Trim":"465653","Pants":"4a4037","Linen":"c6b8a2","LinenSeam":"ac9b85",
        "Leather":"574031","WrapWool":"805d43","WrapHem":"967356","BurnishedBrass":"b79962",
        "Thread":"a48b61","SashSeam":"714635","DressBinding":"9c583c","Boot":"40352d"})
    if identity=="loose_leaf_keeper":palette.update({"Hair":"4c3933","SilverHair":"80716a","CorsairBeard":"67564d",
        "Linen":"b4a188","LinenSeam":"d1bda1","WrapWool":"744f63","WrapHem":"593e4c","BurnishedBrass":"ac693f",
        "Thread":"c29a71","SwordLeather":"644634","Pants":"54443d","Boot":"463731"})
    if identity=="sera":palette.update({"Hair":"925738","CopperHair":"ac6945","HairTie":"554133",
                                         "BowguardLeather":"9d6d49","BowguardEdge":"a1845c"})
    if identity=="imperial_corsair":palette.update({"Hair":"5c4437","CorsairBeard":"705240","WrapWool":"763a34","WrapHem":"59312c",
        "BurnishedBrass":"b7965f","SwordLeather":"735137","HarnessEdge":"49382b"})
    if identity=="imperial_rider":palette.update({"Steel":"9295a1","Thread":"c4aa75",
        "BurnishedBrass":"b39869","Plume":"873e39","Hair":"372d29","Trim":"773c43",
        "ScarfStripe":"56333a","Leather":"71523d"})
    if identity=="imperial_ranger":palette.update({"Hood":"777052","SurveySeam":"91825d","Mask":"7c3d3c",
        "ScarfStripe":"793e40","Trim":"633536","Thread":"c09e64","HarnessLeather":"866143",
        "HarnessEdge":"52392a","BurnishedBrass":"b58b5a","Feather":"d6c8aa"})
    if identity=="orr":palette.update({"Faceplate":"636974","Plume":"692837"})
    if identity=="vale":palette.update({"Hair":"332b2a","Faceplate":"3f3e48","SurveySeam":"6c6974"})
    if identity=="kest":palette.update({"Faceplate":"484750","Plume":"e2d4b9","KestBrass":"c49a62"})
    if identity=="mal":palette.update({"Faceplate":"70635a","Plume":"753239"})
    if identity=="sen":palette["SurveySeam"]="252e4c"
    if identity=="flint":palette.update({"Faceplate":"433b41","Plume":"672934"})
    if identity=="regent_guard":palette["Plume"]="e4d7bf"
    if identity=="vael":palette["SurveySeam"]="3a2d4a"
    if identity=="the_binder":palette.update({"SurveySeam":"56354B","ScarfStripe":"822f35","SilverHair":"afa39b"})
    if identity=="ivo":palette["Hair"]="3a2e28"
    if identity=="nell":palette["Hair"]="403534"
    if identity=="yuna":palette.update({"Hair":"3b3538","PalaceGold":"c6a267"})
    if identity=="silas":palette.update({"Hair":"4a4246","Stubble":"987e6d"})
    if identity=="elian":palette.update({"Hair":"bcb2a9","SilverHair":"e0d7cd"})
    if identity=="rhea":palette.update({"Hair":"804a3b","CopperHair":"af7060","RheaGold":"d5ae66"})
    if identity=="ari":palette.update({"Hair":"4f382d","CurlGlint":"7f5942","Hood":"537b7f","LinenSeam":"b89e79"})
    if identity=="esme":palette["Hair"]="cbc7bf"
    if identity=="vela":palette["SeaGlass"]="4e8790"
    if identity=="noor":palette.update({"Hair":"695477","AstrolabeBrass":"dcaf68","StarGlass":"6588c6"})
    if identity=="faye":palette.update({"Hair":"b18a55","HairTie":"496457","Leaf":"4d7256","LeafSpine":"91a07a","Feather":"eee3c9"})
    if identity=="tovin":palette.update({"Hair":"332824","HairTie":"53536d","BandSeam":"7b768b"})
    if identity=="maelin":palette.update({"Hair":"47312b","HairTie":"9b4f3f"})
    if identity=="una":palette.update({"Pearl":"ece4c9","Hair":"643a2b"})
    if identity=="cassian":palette.update({"Hair":"c8ad7c","Ribbon":"29364d"})
    if identity=="rook":palette.update({"Hair":"514942","SilverHair":"a0988e"})
    if identity=="hale":palette.update({"Hair":"483e37","SilverHair":"aea69e"})
    if identity=="galen":palette.update({"Hair":"c4c2b7","SilverHair":"e5decf","HairTie":"685343"})
    if identity=="petra":palette.update({"Hair":"883c26","Jewel":"263d55","KestBrass":"b38a50"})
    image=bpy.data.images.load(str(WORK/"faces"/f"{texture_id}.png"))
    image.name=identity+"_portrait_map"
    body=make_outfit(bone,entry,gender).object("CompanyCostume",armature,palette,image)
    head=make_head(bone,entry,gender).object("CompanyHead",armature,palette,image)
    fittings=[body,head]
    if identity=="petra":
        aqueduct_palette={**palette,"Steel":"b3b5b5","Faceplate":"737c81","PewterThread":"d1ccbb",
                          "Thread":"c49c62","Linen":"ddd6c5","LinenSeam":"ac9d81","Mantle":"3c4759",
                          "ScarfStripe":"323d49","Cloth":"b9a889","Trim":"9e9280","Leather":"7d5b3e","Pants":"555051",
                          "Boot":"5e5149"}
        armor=make_outfit(bone,{**entry,"id":"petra_aqueduct"},gender)
        fittings.append(armor.object("PetraAqueductArmor",armature,aqueduct_palette,image))
    if identity=="rook":
        abbey_palette={**palette,"Cloth":"414a54","Trim":"4d4843","Mantle":"3c5677","ScarfStripe":"30476a",
                       "Steel":"9a9da1","Faceplate":"666b72","Thread":"a99373","PewterThread":"b9b6a7",
                       "SurveySeam":"93806c","Leather":"684e39","Pants":"4a4648","Boot":"454044"}
        plate=make_outfit(bone,{**entry,"id":"rook_abbey"},gender)
        fittings.append(plate.object("RookAbbeyArmor",armature,abbey_palette,image))
    if identity=="cassian":
        field_palette={**palette,"Cloth":"253651","Trim":"293750","Linen":"e1d7c3","Thread":"c6a36b",
                       "SashSeam":"b5a689","BrassShadow":"9f7544","Steel":"5c6571","Pants":"384252",
                       "Leather":"534637","Boot":"46404a"}
        coat=make_outfit(bone,{**entry,"id":"cassian_field"},gender)
        fittings.append(coat.object("CassianFieldCoat",armature,field_palette,image))
    if identity=="una":
        embassy_palette={**palette,"Cloth":"e5d9c0","Trim":"bdab8f","Linen":"e9ddc9",
                         "Mantle":"b97776","SashSeam":"a36567","WineLining":"783c49",
                         "PewterThread":"88827a","Steel":"bbb5a6","Faceplate":"89857a",
                         "Thread":"ae9160","Leather":"655344","Pants":"685353","Boot":"675143"}
        coat=make_outfit(bone,{**entry,"id":"una_embassy"},gender)
        fittings.append(coat.object("UnaEmbassyCoat",armature,embassy_palette,image))
    if identity=="bram":
        riding_palette={**palette,"Cloth":"866549","Mantle":"758365","SurveySeam":"9b9672",
                        "Linen":"d6caba","Leather":"8d694c","Thread":"c7a575","Pants":"514d41"}
        riding=make_outfit(bone,{**entry,"id":"bram_riding"},gender)
        fittings.append(riding.object("BramRidingClothes",armature,riding_palette,image))
    if identity=="galen":
        garden_palette={**palette,"Cloth":"c3b69b","Trim":"8c8d67","Mantle":"4b6347",
                        "MantleFold":"586c4d","Thread":"b8a270","SurveySeam":"9b875d",
                        "Linen":"ded3b9","LinenSeam":"b4a67e","Leather":"725538",
                        "Leaf":"536b38","LeafSpine":"7f8754","HerbStem":"6c714a",
                        "Pants":"575048"}
        clothes=make_outfit(bone,{**entry,"id":"galen_garden"},gender)
        fittings.append(clothes.object("GalenGardenClothes",armature,garden_palette,image))
    if identity=="faye":
        woodland_palette={**palette,"Cloth":"526448","Trim":"647153","Mantle":"537456",
                          "MantleFold":"647f5f","Linen":"cebda1","LinenSeam":"9f805c",
                          "Leather":"78573c","Thread":"b69a69","Pants":"3e453f"}
        woodland=make_outfit(bone,{**entry,"id":"faye_woodland"},gender)
        fittings.append(woodland.object("FayeWoodlandClothes",armature,woodland_palette,image))
    if identity=="sera":
        road_palette={**palette,"Cloth":"785640","Quilt":"655b50","Trim":"655547","Mantle":"697252",
                      "SurveySeam":"858063","Linen":"426092","ScarfStripe":"617aa2","Leather":"7c5940",
                      "Thread":"c3a470","Pants":"484b47","Fur":"e7debf"}
        road=make_outfit(bone,{**entry,"id":"sera_road","quilt":road_palette["Quilt"]},gender)
        fittings.append(road.object("SeraRoadClothes",armature,road_palette,image))
    if identity=="oren":
        bridge_palette={**palette,"Steel":"acafad","Cloth":"40495b","Quilt":"3b4a65","Linen":"384b70",
                        "ScarfStripe":"293d64","Trim":"79848e","Leather":"775440","SurveySeam":"98714e",
                        "Thread":"c7ab78","Pants":"383e47"}
        bridge=make_outfit(bone,{**entry,"id":"oren_bridge","quilt":bridge_palette["Quilt"]},gender)
        fittings.append(bridge.object("OrenBridgeArmor",armature,bridge_palette,image))
    if identity=="ivo":
        kit_palette={**palette,"Cloth":"dfd4b7","Linen":"efe3c8","Trim":"bba987","Mantle":"80639e",
                     "Thread":"ddbf7d","Leather":"785740","SurveySeam":"a08262",
                     "MedicineGlass":"809d9c","HerbStem":"6a7844","Lavender":"8b68ad"}
        infirmary=make_outfit(bone,{**entry,"id":"ivo_infirmary"},gender)
        fittings.append(infirmary.object("IvoInfirmaryClothes",armature,kit_palette,image))
    if identity=="hale":
        furnace_palette={**palette,"Cloth":"965742","Quilt":"a5634c","DustSeam":"bb8460",
                         "Linen":"d9c6aa","LinenSeam":"bd9f7b","Mantle":"42618b",
                         "ScarfStripe":"6e89ac","Thread":"c9a36b","SurveySeam":"9d7956",
                         "Leather":"76523b","Steel":"888d91","Trim":"7b5041","Pants":"675043","Boot":"4c3b35"}
        clothes=make_outfit(bone,{**entry,"id":"hale_furnace"},gender)
        fittings.append(clothes.object("HaleFurnaceClothes",armature,furnace_palette,image))
    if identity=="mara":
        river_palette={**palette,"Cloth":"786b60","Trim":"61564b","Quilt":"695d54","Pants":"5e5145",
                       "Mantle":"d6a150","ScarfStripe":"a97835","Linen":"e4d4b2","Leather":"856045",
                       "Thread":"c9a267","Boot":"593e2a"}
        coat=make_outfit(bone,{**entry,"id":"mara_river","quilt":river_palette["Quilt"]},gender)
        fittings.append(coat.object("MaraRiverCoat",armature,river_palette,image))
    if identity=="noor":
        stargazer_palette={**palette,"Cloth":"48557c","Mantle":"465780","DressBinding":"364469",
                           "StarStitch":"d9ae69","Linen":"e8ddc5","Leather":"594456","Thread":"d9b476",
                           "Trim":"62658b","Pants":"474451"}
        robes=make_outfit(bone,{**entry,"id":"noor_observatory"},gender)
        fittings.append(robes.object("NoorObservatoryRobes",armature,stargazer_palette,image))
    if identity=="tarin":
        observatory_palette={**palette,"Cloth":"46577c","Trim":"304366","Mantle":"4b6084","Pants":"3d4867",
                             "SurveySeam":"a78e63","Thread":"cbb17e","Linen":"e5d7bc","Leather":"755840"}
        coat=make_outfit(bone,{**entry,"id":"tarin_observatory"},gender)
        fittings.append(coat.object("TarinObservatoryCoat",armature,observatory_palette,image))
    if identity=="esme":
        abbey_palette={**palette,"Cloth":"eadcc3","Linen":"ebdfc8","Trim":"ddcba8","Mantle":"574584",
                       "SurveySeam":"72609a","Thread":"c4a25e","Leather":"9c7856","Pants":"645675","Boot":"6a5250"}
        habit=make_outfit(bone,{**entry,"id":"esme_abbey"},gender)
        fittings.append(habit.object("EsmeAbbeyClothes",armature,abbey_palette,image))
    if identity=="maelin":
        hospice_palette={**palette,"Cloth":"a14d3e","Trim":"773f37","Mantle":"303a52",
                         "ScarfStripe":"3b4661","Linen":"e4d6b8","LinenSeam":"b9a483",
                         "BrassShadow":"77553f","Thread":"c09a61","Jewel":"342c31",
                         "Leather":"765044","Pants":"51434a","Boot":"583e32"}
        clothes=make_outfit(bone,{**entry,"id":"maelin_hospice"},gender)
        fittings.append(clothes.object("MaelinHospiceClothes",armature,hospice_palette,image))
    if identity=="vela":
        keeper_palette={**palette,"Cloth":"e6dac3","Mantle":"30686b","SurveySeam":"75948d",
                        "Thread":"c59c54","Leather":"79533c","Linen":"e8dfcd","SeaGlass":"529f9a",
                        "MedallionIvory":"dfba72","Pants":"505559"}
        keeper=make_outfit(bone,{**entry,"id":"vela_lamp"},gender)
        fittings.append(keeper.object("VelaLightkeeperClothes",armature,keeper_palette,image))
    if identity=="dax":
        quay_palette={**palette,"Cloth":"a57a39","Trim":"98713b","Mantle":"344867","ScarfStripe":"3f5474",
                      "Linen":"ded0ad","Leather":"76553d","SurveySeam":"9b805b","Thread":"c9a36b",
                      "Pants":"534c43","Boot":"574034"}
        coat=make_outfit(bone,{**entry,"id":"dax_quay"},gender)
        fittings.append(coat.object("DaxQuayClothes",armature,quay_palette,image))
    if identity=="nell":
        courier_palette={**palette,"Cloth":"4e4440","Quilt":"665246","Trim":"483e3c","Pants":"433d37",
                         "Mantle":"3e5c84","ScarfStripe":"2d4567","SurveySeam":"9b795c",
                         "Linen":"aa8c71","Leather":"785845","Thread":"c6a46e","Boot":"4c3b34"}
        coat=make_outfit(bone,{**entry,"id":"nell_courier","quilt":courier_palette["Quilt"]},gender)
        fittings.append(coat.object("NellCourierCoat",armature,courier_palette,image))
    if identity=="yuna":
        palace_palette={**palette,"Cloth":"4c4d68","Linen":"d6c9b3","Mantle":"9d737d",
                        "ScarfStripe":"a17b82","SurveySeam":"886e52","Thread":"d2b07b",
                        "Leather":"745340","Trim":"776079","Pants":"4d485b","Boot":"4b3e3c"}
        jacket=make_outfit(bone,{**entry,"id":"yuna_palace"},gender)
        fittings.append(jacket.object("YunaPalaceJacket",armature,palace_palette,image))
    if identity=="silas":
        watch_palette={**palette,"Cloth":"524c50","CoatFacing":"5f5556","WarmPiping":"a18769",
                       "BurnishedBrass":"c2a777","Mantle":"516b90","ScarfStripe":"3d5474",
                       "Thread":"c9aa7e","Trim":"62564d","SurveySeam":"98856d",
                       "Leather":"785a48","Pants":"504a4c","Boot":"473c3b"}
        coat=make_outfit(bone,{**entry,"id":"silas_watch"},gender)
        fittings.append(coat.object("SilasWatchCoat",armature,watch_palette,image))
    if identity=="elian":
        officer_palette={**palette,"Cloth":"405173","Mantle":"3c497c","ScarfStripe":"4b5f99",
                         "Steel":"b9bec4","Linen":"e3d6bb","Thread":"cfab72",
                         "OfficerGold":"d1a35d","Trim":"6c6681","Leather":"765640",
                         "Pants":"62616f","Boot":"4b423a"}
        coat=make_outfit(bone,{**entry,"id":"elian_officer"},gender)
        fittings.append(coat.object("ElianOfficerArmor",armature,officer_palette,image))
    if identity=="tovin":
        survey_palette={**palette,"Cloth":"697855","Trim":"586745","Mantle":"718060",
                        "MantleFold":"8d677b","ScarfStripe":"755468","Linen":"ceb27e",
                        "LinenSeam":"a98758","SurveySeam":"927254","Leather":"75513e",
                        "BrassShadow":"7a5e42","Thread":"c2a470","Pants":"4f4c45","Boot":"534034"}
        clothes=make_outfit(bone,{**entry,"id":"tovin_survey"},gender)
        fittings.append(clothes.object("TovinSurveyClothes",armature,survey_palette,image))
    if identity=="ari":
        falcon_palette={**palette,"Cloth":"5e7470","Leather":"815c44","Linen":"d8c9ab",
                        "Mantle":"547f82","MantleFold":"3f666d","SurveySeam":"8c725b",
                        "Thread":"c8a772","FalconBrass":"c4a06a","Feather":"ded2b6",
                        "FlightFeather":"826048","Pants":"545756","Boot":"514435"}
        clothes=make_outfit(bone,{**entry,"id":"ari_falconer"},gender)
        fittings.append(clothes.object("AriFalconerClothes",armature,falcon_palette,image))
    if identity=="rhea":
        officer_palette={**palette,"Cloth":"384f7d","Trim":"4c608a","Steel":"c4c7ce",
                         "Linen":"e5dfcf","LinenSeam":"c5b69c","Jewel":"8a5540",
                         "Pants":"505a70","Thread":"d3b46f","Leather":"6f513e","Boot":"4e423a"}
        jacket=make_outfit(bone,{**entry,"id":"rhea_officer"},gender)
        fittings.append(jacket.object("RheaOfficerJacket",armature,officer_palette,image))
    bpy.ops.object.select_all(action="DESELECT")
    for obj in [armature,*fittings]:obj.select_set(True)
    bpy.context.view_layer.objects.active=head
    bpy.ops.export_scene.gltf(filepath=str(OUT/f"{identity}.glb"),export_format="GLB",use_selection=True,
        export_materials="EXPORT",export_animations=False,export_skins=True,
        export_all_vertex_colors=False,export_vertex_color="ACTIVE")
    print(f"ART {identity}: {sum(len(fitting.data.vertices) for fitting in fittings)} vertices",flush=True)

entries=json.loads((WORK/"identities.json").read_text())
if "lyra" in entries:
    entries["lyra_promotion"]={**entries["lyra"],"id":"lyra_promotion"}
chosen=sys.argv[sys.argv.index("--")+2:]
for id,entry in entries.items():
    if id!="lyra" and (not chosen or id in chosen):generate(entry)
