extends RefCounted
## A recruit portrait travels in the campaign JSON. Size and format are
## checked before decoding a portrait from an imported draft.

const Images=preload("res://scripts/campaign_atlas.gd")
const PORTRAIT_SIZES=[Vector2i(224,336),Vector2i(160,240),Vector2i(112,168)]
const MAX_BYTES=80*1024
const MAX_ENCODED_BYTES=109228

static func pack(source: PackedByteArray) -> Dictionary:
 var image=Images.read_image(source)
 if image==null:return {"error":"Choose a readable PNG or JPEG up to 6 MB and 8 megapixels."}
 var dimensions=image.get_size()
 var crop_unit=mini(dimensions.x/2,dimensions.y/3)
 if crop_unit<1:return {"error":"Choose an image at least 2 × 3 pixels."}
 var crop=Vector2i(2,3)*crop_unit
 var picture=image.get_region(Rect2i((dimensions-crop)/2,crop))
 var transparent=picture.detect_alpha()!=Image.ALPHA_NONE
 for size in PORTRAIT_SIZES:
  var scaled=picture.duplicate() as Image
  scaled.resize(size.x,size.y,Image.INTERPOLATE_LANCZOS)
  var bytes=scaled.save_png_to_buffer() if transparent else scaled.save_jpg_to_buffer(.88)
  if not bytes.is_empty() and bytes.size()<=MAX_BYTES:
   return {"encoded":Marshalls.raw_to_base64(bytes)}
 return {"error":"This image is too large to store as a campaign portrait."}

static func unpack(encoded: String) -> Image:
 if encoded.is_empty() or encoded.length()>MAX_ENCODED_BYTES or encoded.length()%4!=0:return null
 var bytes=Marshalls.base64_to_raw(encoded)
 if bytes.is_empty() or bytes.size()>MAX_BYTES or Marshalls.raw_to_base64(bytes)!=encoded:return null
 var png=bytes.size()>=24 and bytes.slice(0,8)==PackedByteArray(Images.PNG_SIGNATURE)
 var size=Images.png_dimensions(bytes) if png else Images.jpeg_dimensions(bytes)
 if size not in PORTRAIT_SIZES:return null
 return Images.read_image(bytes)
