extends RefCounted

const COLOR_FIELDS={"sun":"Key light color","top":"Upper sky","horizon":"Horizon"}
const NUMBER_FIELDS={
 "energy":{"title":"Key light intensity","limit":8.0},
 "ambient":{"title":"Ambient light","limit":4.0},
 "haze":{"title":"Arena haze","limit":1.0},
}
const CHAPTERS={
	"village":{"sun":"ffe0b8","energy":.90,"ambient":.55,"top":"718fa8","horizon":"d8c5ae","haze":.38},
	"river":{"sun":"fff1ca","energy":.84,"ambient":.56,"top":"7b9eac","horizon":"c7d9c9","haze":.48},
	"forest":{"sun":"dce4ed","energy":.70,"ambient":.60,"top":"536c82","horizon":"b5b9ab","haze":.55},
	"abbey":{"sun":"f4dbb3","energy":.72,"ambient":.65,"top":"8496a0","horizon":"d5d2b8","haze":.28},
	"road":{"sun":"fff0cd","energy":.98,"ambient":.53,"top":"6b9ac1","horizon":"dfe5cd","haze":.34},
	"harbor":{"sun":"ffc591","energy":.81,"ambient":.60,"top":"6e7896","horizon":"d8a790","haze":.48},
	"mountain":{"sun":"dde9ff","energy":.77,"ambient":.65,"top":"657d9e","horizon":"c6d5d8","haze":.48},
	"aqueduct":{"sun":"deecd6","energy":.82,"ambient":.61,"top":"668b98","horizon":"bed1bd","haze":.42},
	"observatory":{"sun":"bbbdde","energy":.45,"ambient":.70,"top":"14243b","horizon":"596179","haze":.28},
	"furnace":{"sun":"f2a878","energy":.45,"ambient":.70,"top":"352d34","horizon":"89594c","haze":.28},
	"castle":{"sun":"f0e6d5","energy":.78,"ambient":.57,"top":"617589","horizon":"c7c9c3","haze":.28},
	"engine":{"sun":"ffc48e","energy":.55,"ambient":.69,"top":"514750","horizon":"a47965","haze":.28},
}
const WAR_TABLE={"sun":"ffe3b4","energy":.87,"ambient":.60,"top":"433448","horizon":"947167","haze":.08}
const SCENERY={
 "bent_mile":{"sun":"ead0a9","energy":.88,"ambient":.56,"top":"82929a","horizon":"bbafa3","haze":.26},
 "charter_steps":{"sun":"f4d8af","energy":.92,"ambient":.61,"top":"6d7a91","horizon":"c4b9a7","haze":.23},
 "print_room":{"sun":"e2e7e5","energy":.91,"ambient":.64,"top":"818e99","horizon":"a4a9a1","haze":.11},
 "grain_yard":{"sun":"ffdcaf","energy":1.01,"ambient":.63,"top":"aeb5b2","horizon":"cbc3ae","haze":.19},
 "glass_harbor_estuary":{"sun":"f8dcc1","energy":.83,"ambient":.62,"top":"8593ae","horizon":"acafbd","haze":.33},
 "harbor_mist":{"sun":"e6d8ca","energy":.72,"ambient":.69,"top":"657788","horizon":"bec5c7","haze":.72},
 "lantern_quay":{"sun":"e8aa7d","energy":.71,"ambient":.62,"top":"233654","horizon":"717b96","haze":.34},
 "lowwater_camp":{"sun":"d5dbd5","energy":.77,"ambient":.60,"top":"6b8193","horizon":"afc4bd","haze":.35},
 "measures_court":{"sun":"e3e4d9","energy":.86,"ambient":.64,"top":"8796a7","horizon":"b9c0be","haze":.24},
 "mill_gate":{"sun":"f1d5b1","energy":.9,"ambient":.61,"top":"8591a0","horizon":"cdc1b0","haze":.31},
 "night_beacon":{"sun":"a3bbdc","energy":.61,"ambient":.55,"top":"172843","horizon":"627791","haze":.49},
 "scribe_close":{"sun":"f4dcbd","energy":.87,"ambient":.65,"top":"8195ae","horizon":"c2c3b5","haze":.20},
}

static func resolve(theme: String,setting: String,authored=null) -> Dictionary:
 var preset=WAR_TABLE if theme=="valley_table" else SCENERY.get(setting,CHAPTERS.get(theme,{}))
 if preset.is_empty() or not authored is Dictionary or authored.is_empty():return preset
 var result=preset.duplicate()
 for key in COLOR_FIELDS:
  var color=authored.get(key)
  if color is String and Color.html_is_valid(color):result[key]=color
 for key in NUMBER_FIELDS:
  var amount=authored.get(key)
  if (amount is int or amount is float) and is_finite(amount) and amount>=0:result[key]=float(amount)
 return result
