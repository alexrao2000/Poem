extends RefCounted

static var cast: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/charter_cast.json"))

static func identity(unit: Dictionary) -> String:
 var id=unit.get("id","")
 var reference=unit.get("art_id",id)
 if cast.has(id) and cast[id].rig==reference:return id
 return reference
