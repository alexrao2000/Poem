extends RefCounted

static var cast: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/charter_cast.json"))

static func identity(unit: Dictionary) -> String:
 if unit.has("appearance_id"):return unit.appearance_id
 var id=unit.get("id","")
 var reference=unit.get("art_id",id)
 if cast.has(id) and cast[id].rig==reference:return id
 return reference

static func rig_for(appearance: String) -> String:
 return cast[appearance].rig if cast.has(appearance) else appearance

static func assign(unit: Dictionary,appearance: String):
 unit.art_id=rig_for(appearance)
 unit.erase("appearance_id")
 if identity(unit)!=appearance:unit.appearance_id=appearance
