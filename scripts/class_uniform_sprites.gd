extends RefCounted
## Borrow the new class's animation sheet and dye its uniform in the recruit's
## field colors. Hair, skin and helmet plumes use separate masks. A catalog
## builds each recruit and class combination on first use.
const Art=preload("res://scripts/charter_art.gd")
# Cloth hue center and radius on the painted class atlas in degrees.
const CLOTH={"Vanguard":Vector2(226,22),"Knight":Vector2(222,19),"Ranger":Vector2(94,31),
	"Arcanist":Vector2(229,22),"Warden":Vector2(177,24),"Rider":Vector2(226,20),
	"Corsair":Vector2(355,16),"Duelist":Vector2(187,21)}
# Head centers are measured in the portable atlas's 122 × 124 source cells.
# The twelve columns cover both idle frames, four facings and action frames.
const HEAD_X=[61,60,45,35,43,45,40,43,46,42,43,63]
const HEAD_Y={"Vanguard":34,"Knight":24,"Ranger":33,"Arcanist":28,"Warden":32,"Rider":20,"Corsair":38,"Duelist":32}
const HAIR_LIGHT={"Vanguard":.55,"Ranger":.57,"Arcanist":.82,"Warden":.25,"Rider":.45,"Corsair":.56,"Duelist":.38}
static var profiles: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/characters.json"))

static func register(catalog,unit: Dictionary) -> String:
	var base="unit."+str(unit.job).to_lower()
	var identity=Art.identity(unit)
	var id="uniform."+identity+"."+str(unit.job).to_lower()
	if catalog.assets.has(id):return id
	if not catalog.assets.has(base) or not CLOTH.has(unit.job):return base
	var look=profiles.get(Art.rig_for(identity),{}).get("appearance",{}).merged(Art.cast.get(identity,{}),true)
	if not look.has("cloth"):return base
	var asset: Dictionary=catalog.assets[base].duplicate(true)
	var bounds=Rect2i()
	for frame in asset.frames:
		var r=frame.rect;var area=Rect2i(r[0],r[1],r[2],r[3])
		bounds=area if not bounds.has_area() else bounds.merge(area)
	var source: Image=catalog.textures[base].get_image()
	if source==null or (source.is_compressed() and source.decompress()!=OK):return base
	var strip=source.get_region(bounds)
	var cloth=Color(look.cloth);var hair=Color(look.hair);var skin=Color(look.skin)
	for index in asset.frames.size():
		var frame=asset.frames[index]
		frame.rect[0]-=bounds.position.x;frame.rect[1]-=bounds.position.y
		var rect=Rect2i(frame.rect[0],frame.rect[1],frame.rect[2],frame.rect[3])
		dye_frame(strip,rect,index,unit.job,cloth,hair,skin)
	asset.id=id
	catalog.assets[id]=asset
	catalog.textures[id]=ImageTexture.create_from_image(strip)
	return id

static func dye_frame(strip: Image,rect: Rect2i,index: int,job: String,cloth: Color,hair: Color,skin: Color):
	var inks=CLOTH[job]
	var fitted=index<HEAD_X.size() and rect.size==Vector2i(122,124)
	var head=Vector2(HEAD_X[index] if fitted else 0,HEAD_Y[job])
	if job=="Rider":head.x+=5
	if index==11:head.y+=5
	var radius=Vector2(20,18) if job=="Rider" else Vector2(25,22)
	for y in rect.size.y:
		for x in rect.size.x:
			var point=rect.position+Vector2i(x,y)
			var pixel=strip.get_pixelv(point)
			if pixel.a<.03 or pixel.v<.10:continue
			var offset=(Vector2(x,y)-head)/radius
			var rim=1.0-smoothstep(.80,1.10,offset.length_squared())
			if fitted and rim>0:
				var dyed=head_ink(pixel,job,hair,skin,offset,index in [6,7])
				if dyed!=pixel:
					strip.set_pixelv(point,pixel.lerp(dyed,rim))
					continue
			if pixel.s<.24:continue
			var distance=absf(wrapf(pixel.h*360.0-inks.x,-180.0,180.0))
			if distance>=inks.y:continue
			var coverage=(1.0-smoothstep(inks.y*.52,inks.y,distance))*smoothstep(.24,.55,pixel.s)
			var shade=Color.from_hsv(cloth.h,clampf(cloth.s*(.78+.22*pixel.s),0,1),clampf(pixel.v*(.65+.85*cloth.v),0,1),pixel.a)
			strip.set_pixelv(point,pixel.lerp(shade,coverage))

static func head_ink(pixel: Color,job: String,hair: Color,skin: Color,offset: Vector2,back: bool) -> Color:
	var hue=pixel.h*360.0
	if job=="Knight":
		if offset.y<.10 and hue>205 and hue<250 and pixel.s>.45:return tint(pixel,hair,.55)
		return pixel
	var complexion=hue>=17 and hue<=42 and pixel.s>.12 and pixel.s<.85
	var skin_floor=.51 if job=="Warden" else .79
	if not back and complexion and offset.y>-.28 and pixel.v>skin_floor:
		return tint(pixel,skin,.78 if job=="Warden" else .97)
	if not back and offset.y>-.17 and absf(offset.x)<.49:return pixel
	var is_hair=false
	match job:
		"Arcanist":is_hair=pixel.s<.29 and pixel.v>.35
		"Warden":is_hair=pixel.s<.47 and pixel.v<.43 and pixel.b>pixel.g*.86 and pixel.r<pixel.g*1.36
		"Corsair":is_hair=(hue>340 or hue<20) and pixel.s>.50
		_:is_hair=(hue<31 or hue>340) and pixel.s>.22 and pixel.v<.85
	return tint(pixel,hair,HAIR_LIGHT[job]) if is_hair else pixel

static func tint(pixel: Color,ink: Color,midtone: float) -> Color:
	var value=clampf(ink.v*pixel.v/midtone,0,1)
	return Color.from_hsv(ink.h,ink.s*(1.0-smoothstep(.82,1.0,value)*.35),value,pixel.a)
