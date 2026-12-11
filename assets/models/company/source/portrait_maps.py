"""Bake the original portrait cells into front-projected face textures."""
from pathlib import Path
import json
import sys

import numpy as np
from PIL import Image, ImageFilter

ROOT = Path(__file__).resolve().parents[4]
SOURCE = Path(__file__).resolve().parent
OUT = Path(sys.argv[1]).resolve()
PORTRAITS = OUT / "portraits"
TEXTURES = OUT / "faces"
PORTRAITS.mkdir(parents=True, exist_ok=True)
TEXTURES.mkdir(parents=True, exist_ok=True)

def data(name):
    return json.loads((ROOT / "data" / name).read_text())

def crop_portraits():
    units = data("campaign.json")
    company = units["roster"] + [x["unit"] for x in units["legacy_recruits"]]
    appearance = data("characters.json")
    portraits = data("dialogue_portraits.json")
    for identity in ("maelin", "tovin"):
        portraits[identity] = {"path": f"res://assets/portraits/{identity}-v1.png"}
    entries = {unit["id"]: {**unit, **appearance[unit["id"]]["appearance"],
               "portrait": portraits[unit["id"]]} for unit in company}

    for recruit in data("common_charter.json")["recruits"]:
        identity = recruit["id"]
        look = data("charter_cast.json")[identity]
        entries[identity] = {**recruit, **look, "portrait": {
            "path": "res://assets/portraits/charter-" + identity.removeprefix("recruit_") + ".png"}}
    commanders = data("commanders.json")
    commanders.update({name: entry for name, entry in data("charter_commanders.json").items()
                       if "appearance" in entry})
    commanders.update(data("storybook_commanders.json"))
    army = data("enemy_looks.json")
    for p in commanders.values():
        entries[p["id"]] = {"id": p["id"], "team": "enemy", "job": p["job"],
                            **army[p["job"]], **p["appearance"], **p}
    enemy_classes = ["Vanguard","Knight","Ranger","Arcanist","Warden","Rider","Corsair","Duelist"]
    path = "res://assets/portraits/enemy-classes-v1.png"
    width,height = Image.open(ROOT / path[6:]).size
    w,h = width//4,height//2
    for index, job in enumerate(enemy_classes):
        id = "imperial_" + job.lower()
        region = [index%4*w+8,index//4*h+8,w-16,h-16]
        entries[id] = {"id":id, "team":"enemy", "job":job, **army[job],
                       "portrait":{"path":path, "region":region}, "critical_focus":[.59,.27]}
        if job == "Rider":
            entries[id]["mirror_near_face"] = True
    for id, p in entries.items():
        portrait = p["portrait"]
        image = Image.open(ROOT / portrait["path"][6:]).convert("RGBA")
        if "region" in portrait:
            x,y,w,h=portrait["region"]
            image=image.crop((x,y,x+w,y+h))
        image.save(PORTRAITS / f"{id}.png")
    return entries

def mean(landmarks, key):
    return np.asarray(landmarks[key],dtype=float).mean(axis=0)

def source_controls(landmarks, entry):
    if landmarks and all(landmarks[k] for k in ("leftPupil","rightPupil","nose","lips")):
        left,right = sorted((mean(landmarks,"leftPupil"),mean(landmarks,"rightPupil")), key=lambda p:p[0])
        axis = right-left
        vertical = np.array([-axis[1],axis[0]])
        eyes = (left+right)*.5
        nose = mean(landmarks,"nose")
        mouth = mean(landmarks,"lips")
        pupils = np.linalg.norm(axis)
        if .052<pupils<.30 and np.dot((mouth-eyes),vertical)>pupils*pupils*.29:
            return eyes,axis,vertical,nose,mouth
    masked_eyes={"cale":[.64,.38],"imperial_ranger":[.67,.35],"imperial_duelist":[.731,.293],
                 "imperial_vanguard":[.737,.300],"vale":[.686,.348],"voss":[.661,.340]}
    focus = np.array(masked_eyes.get(entry["id"],entry.get("critical_focus",[.59,.28])))
    axis = np.array([.126,.016])
    vertical = np.array([-.011,.126])
    return focus,axis,vertical,focus+vertical*.49,focus+vertical*.94

def bake(entry, landmarks):
    id = entry["id"]
    src = Image.open(PORTRAITS / f"{id}.png").convert("RGBA")
    eyes,axis,vertical,nose,mouth = source_controls(landmarks,entry)
    # Affine eye alignment with small local corrections at the nose and mouth
    # keeps skin connected without stretching the profile into the hair.
    width=height=384
    ys,xs=np.mgrid[0:height,0:width]/(width-1)
    shape_x=(xs-.5)/.24
    shape_y=(ys-.479)/.24
    lookup=eyes+shape_x[...,None]*axis+shape_y[...,None]*vertical
    for y,target,radius in [(.592,nose,.095),(.709,mouth,.107)]:
        pos=eyes+(y-.479)/.24*vertical
        offset=target-pos
        maximum=np.linalg.norm(axis)*.44
        offset*=min(1,maximum/max(1e-6,np.linalg.norm(offset)))
        strength=np.exp(-((xs-.5)/.145)**2-((ys-y)/radius)**2)
        lookup+=strength[...,None]*offset
    lookup=np.clip(lookup,0,.999)
    src_pixels=np.asarray(src)
    sy=lookup[...,1]*(src.height-1)
    sx=lookup[...,0]*(src.width-1)
    ix,iy=sx.astype(int),sy.astype(int)
    dx,dy=(sx-ix)[...,None],(sy-iy)[...,None]
    rgb=((src_pixels[iy,ix]*(1-dx)+src_pixels[iy,ix+1]*dx)*(1-dy)
        +(src_pixels[iy+1,ix]*(1-dx)+src_pixels[iy+1,ix+1]*dx)*dy)/255.0
    if entry.get("mirror_near_face",False):
        # These portraits turn toward the right. The nearer eye and cheek
        # project cleanly across a frontal head, including the hidden side.
        seam=np.clip((xs-.5)/.024+.5,0,1)[...,None]
        rgb=rgb*(1-seam)+rgb[:,::-1]*seam
    raw=entry["skin"].lstrip("#")
    tint=np.array([int(raw[i:i+2],16) for i in (0,2,4)])/255
    if entry.get("team")=="enemy" and entry["job"]=="Knight" and not landmarks:
        Image.new("RGB",(width,height),tuple(np.rint(tint*135).astype(int))).save(TEXTURES/f"{id}.png")
        return
    weight=np.clip((.865-np.sqrt(((xs-.5)/.36)**2+((ys-.585)/.40)**2))/.17,0,1)
    forehead=np.clip((ys-.263)/.105,0,1)
    weight=weight*weight*(3-2*weight)*rgb[...,3]*forehead
    mask=(abs(xs-.5)<.055)&(ys>.513)&(ys<.556)&(rgb[...,3]>.8)
    neutral=np.median(rgb[mask][:,:3],axis=0) if mask.any() else tint
    corrected=np.clip(rgb[...,:3]*np.clip(tint/max_rgb(neutral),.74,1.32),0,1)
    low=np.asarray(Image.fromarray(np.rint(corrected*255).astype(np.uint8))
                   .filter(ImageFilter.GaussianBlur(10)),dtype=float)/255
    features=np.maximum.reduce([
        np.exp(-((abs(xs-.5)-.120)/.083)**4-((ys-.458)/.080)**4),
        .80*np.exp(-((xs-.5)/.083)**4-((ys-.711)/.053)**4),
        .52*np.exp(-((xs-.5)/.095)**4-((ys-.590)/.079)**4),
    ])
    detail=corrected-low
    paint=tint+(low-tint)*(.16+.56*features[...,None])+detail*(.24+.75*features[...,None])
    cheek=np.exp(-((abs(xs-.5)-.154)/.079)**2-((ys-.619)/.077)**2)
    paint+=cheek[...,None]*np.array([.018,-.012,-.010])
    if "stubble" in entry:
        jaw=np.exp(-((ys-.754-.25*(xs-.5)**2)/.112)**4)*np.exp(-((xs-.5)/.205)**4)
        growth=.15+.06*np.sin(xs*479+ys*331)*np.cos(xs*602-ys*109)
        hair=np.array([int(entry["stubble"][i:i+2],16) for i in (0,2,4)])/255
        paint+=(hair-paint)*(jaw*growth)[...,None]
    val=np.clip(tint+(paint-tint)*weight[...,None],0,1)
    Image.fromarray(np.rint(val*255).astype(np.uint8)).save(TEXTURES / f"{id}.png")

def max_rgb(color):
    return np.maximum(color,.2)

entries=crop_portraits()
if "--crops-only" not in sys.argv:
    measured=json.loads((SOURCE/"landmarks.json").read_text())
    for id,entry in entries.items():bake(entry,measured.get(id))
    (OUT/"identities.json").write_text(json.dumps(entries,indent=2)+"\n")
    skin={name:{"skin":entry["skin"]} for name,entry in entries.items()}
    skin["lyra_promotion"]=skin["lyra"]
    (SOURCE.parent/"looks.json").write_text(json.dumps(skin,indent=2)+"\n")
    print(f"Baked {len(entries)} character faces")
