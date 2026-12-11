extends RefCounted
## Eight 64-pixel poses per facing, using the same animation cues as the
## stock Charter sheets. The fixed foot anchor makes the PNG portable.
const Images=preload("res://scripts/campaign_atlas.gd")
const FACING=["south","west","east","north"]
const CELL=64
const CELL_SIZE=Vector2i(CELL,CELL)
const SIZE=Vector2i(8*CELL,4*CELL)
const PIVOT=Vector2i(32,58)
const PIXEL_SCALE=.76
const MAX_BYTES=96*1024
const CLIPS={
 "idle":{"columns":[0,1],"duration_ms":[360,360],"loop":true,"cues":[]},
 "move":{"columns":[2,3],"duration_ms":[174,174],"loop":true,"cues":[]},
 "act":{"columns":[4,5,0],"duration_ms":[165,120,135],"loop":false,"cues":[{"frame_index":1,"name":"contact"}]},
 "hurt":{"columns":[6],"duration_ms":[220],"loop":false,"cues":[]},
 "defeated":{"columns":[7],"duration_ms":[330],"loop":false,"cues":[]},
}

static func pack(source: PackedByteArray) -> Dictionary:
 var image=read_sheet(source)
 if image==null:return {"error":"Choose a transparent 512 × 256 PNG with artwork in all 32 frames."}
 image.convert(Image.FORMAT_RGBA8)
 var data=image.save_png_to_buffer()
 if data.size()>MAX_BYTES:
  reduce_palette(image)
  data=image.save_png_to_buffer()
  if read_sheet(data)==null:return {"error":"Give every frame some visible artwork before reducing the sprite palette."}
 if data.is_empty() or data.size()>MAX_BYTES:return {"error":"Use a sprite sheet that compresses to 96 KB or less."}
 return {"encoded":Marshalls.raw_to_base64(data)}

static func read_sheet(source: PackedByteArray) -> Image:
 if source.size()<24 or source.slice(0,8)!=PackedByteArray(Images.PNG_SIGNATURE) or Images.png_dimensions(source)!=SIZE:return null
 var image=Images.read_image(source)
 if image==null or image.detect_alpha()==Image.ALPHA_NONE:return null
 for row in FACING.size():
  for column in 8:
   var bounds=image.get_region(Rect2i(Vector2i(column,row)*CELL,CELL_SIZE)).get_used_rect()
   if not bounds.has_area():return null
 return image

static func unpack(encoded: String) -> Image:
 if encoded.is_empty() or encoded.length()>MAX_BYTES*4/3 or encoded.length()%4!=0:return null
 var bytes=Marshalls.base64_to_raw(encoded)
 if bytes.size()>MAX_BYTES or Marshalls.raw_to_base64(bytes)!=encoded:return null
 return read_sheet(bytes)

static func reduce_palette(image: Image):
 image.convert(Image.FORMAT_RGBA4444)
 image.convert(Image.FORMAT_RGBA8)

static func entry(id: String) -> Dictionary:
 var frames=[]
 var clips={}
 for row in FACING.size():
  for column in 8:
   frames.append({"rect":[column*CELL,row*CELL,CELL,CELL],"pivot_px":[PIVOT.x,PIVOT.y]})
  for state in CLIPS:
   if not clips.has(state):clips[state]={}
   var spec=CLIPS[state]
   clips[state][FACING[row]]={
    "frames":spec.columns.map(func(column):return row*8+column),
    "duration_ms":spec.duration_ms,"loop":spec.loop,"cues":spec.cues,
   }
 return {"id":id,"kind":"unit","frames":frames,"clips":clips,"logical_frame_px":[CELL,CELL],"source_pixel_scale":PIXEL_SCALE}

static func template(catalog: RefCounted,id: String) -> Image:
 var asset=catalog.assets[id]
 var sheet=Image.create_empty(SIZE.x,SIZE.y,false,Image.FORMAT_RGBA8)
 var poses=[["idle",0],["idle",1],["move",0],["move",1],["act",0],["act",1],["hurt",0],["defeated",0]]
 for row in FACING.size():
  var facing=FACING[row]
  for column in poses.size():
   var choice=poses[column]
   var frames=asset.clips[choice[0]][facing].frames
   var index=int(frames[mini(choice[1],frames.size()-1)])
   var source=catalog.frame_texture(id,index).get_image()
   if source.is_compressed():source.decompress()
   source.convert(Image.FORMAT_RGBA8)
   var frame=asset.frames[index]
   var pivot=Vector2(frame.pivot_px[0],frame.pivot_px[1])
   if facing=="west" and index in asset.get("right_facing_frames",[]):
    source.flip_x()
    pivot.x=source.get_width()-pivot.x
   var scale: Vector2=catalog.frame_scale(asset,frame)/PIXEL_SCALE
   var span=Vector2(source.get_size())-pivot
   var fit=minf(1.0,minf((PIVOT.x-1)/maxf(1.0,pivot.x*scale.x),(CELL-PIVOT.x-1)/maxf(1.0,span.x*scale.x)))
   fit=minf(fit,minf((PIVOT.y-1)/maxf(1.0,pivot.y*scale.y),(CELL-PIVOT.y-1)/maxf(1.0,span.y*scale.y)))
   scale*=fit
   var size=Vector2i((Vector2(source.get_size())*scale).round()).max(Vector2i.ONE)
   source.resize(size.x,size.y,Image.INTERPOLATE_NEAREST)
   var offset=PIVOT-Vector2i((pivot*scale).round())
   sheet.blit_rect(source,Rect2i(Vector2i.ZERO,size),Vector2i(column,row)*CELL+offset)
 if sheet.save_png_to_buffer().size()>MAX_BYTES:reduce_palette(sheet)
 return sheet
