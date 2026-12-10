extends RefCounted
# Original silhouettes share one lookup across combat and equipment UI.
const TEXTURES={
 "sword":preload("res://assets/ui/weapons/sword.svg"),
 "lance":preload("res://assets/ui/weapons/lance.svg"),
 "axe":preload("res://assets/ui/weapons/axe.svg"),
 "bow":preload("res://assets/ui/weapons/bow.svg"),
 "magic":preload("res://assets/ui/weapons/magic.svg"),
 "staff":preload("res://assets/ui/weapons/staff.svg")
}

const ITEM_TEXTURES={
 "iron_sword":preload("res://assets/ui/items/iron_sword.svg"),
 "dueling_sword":preload("res://assets/ui/items/dueling_sword.svg"),
 "tempered_sword":preload("res://assets/ui/items/tempered_sword.svg"),
 "iron_lance":preload("res://assets/ui/items/iron_lance.svg"),
 "light_lance":preload("res://assets/ui/items/light_lance.svg"),
 "pike":preload("res://assets/ui/items/pike.svg"),
 "kiln_pike":preload("res://assets/ui/items/kiln_pike.svg"),
 "javelin":preload("res://assets/ui/items/javelin.svg"),
 "iron_axe":preload("res://assets/ui/items/iron_axe.svg"),
 "hatchet":preload("res://assets/ui/items/hatchet.svg"),
 "casting_axe":preload("res://assets/ui/items/casting_axe.svg"),
 "great_axe":preload("res://assets/ui/items/great_axe.svg"),
 "faultline_axe":preload("res://assets/ui/items/faultline_axe.svg"),
 "scout_bow":preload("res://assets/ui/items/scout_bow.svg"),
 "recurve":preload("res://assets/ui/items/recurve.svg"),
 "longbow":preload("res://assets/ui/items/longbow.svg"),
 "ember":preload("res://assets/ui/items/ember.svg"),
 "gale":preload("res://assets/ui/items/gale.svg"),
 "thunder":preload("res://assets/ui/items/thunder.svg"),
 "field_staff":preload("res://assets/ui/items/field_staff.svg"),
 "mend_staff":preload("res://assets/ui/items/mend_staff.svg"),
 "beacon_staff":preload("res://assets/ui/items/beacon_staff.svg"),
 "estoc":preload("res://assets/ui/items/estoc.svg"),
 "lamplight_blade":preload("res://assets/ui/items/lamplight_blade.svg"),
 "riders_bane":preload("res://assets/ui/items/riders_bane.svg"),
 "war_hammer":preload("res://assets/ui/items/war_hammer.svg"),
 "rally_lance":preload("res://assets/ui/items/rally_lance.svg"),
 "vigil_staff":preload("res://assets/ui/items/vigil_staff.svg"),
 "waymark_staff":preload("res://assets/ui/items/waymark_staff.svg"),
 "solace_staff":preload("res://assets/ui/items/solace_staff.svg"),
 "horizon_staff":preload("res://assets/ui/items/horizon_staff.svg"),
 "vesper_staff":preload("res://assets/ui/items/vesper_staff.svg"),
 "commons_staff":preload("res://assets/ui/items/commons_staff.svg"),
 "latch_staff":preload("res://assets/ui/items/latch_staff.svg"),
 "rivet_staff":preload("res://assets/ui/items/rivet_staff.svg"),
 "lantern_staff":preload("res://assets/ui/items/lantern_staff.svg"),
 "mirror_staff":preload("res://assets/ui/items/mirror_staff.png"),
 "discord_staff":preload("res://assets/ui/items/discord_staff.svg"),
 "wane_staff":preload("res://assets/ui/items/wane_staff.svg"),
 "tether_staff":preload("res://assets/ui/items/tether_staff.svg"),
 "hookguard_sword":preload("res://assets/ui/items/hookguard_sword.svg"),
 "forkhead_lance":preload("res://assets/ui/items/forkhead_lance.svg"),
 "bearded_axe":preload("res://assets/ui/items/bearded_axe.svg"),
 "bitterreed_bow":preload("res://assets/ui/items/bitterreed_bow.svg")
}
static func get_icon(kind: String) -> Texture2D:return TEXTURES.get(kind)
static func get_item_icon(item_id: String,kind: String="") -> Texture2D:return ITEM_TEXTURES.get(item_id,get_icon(kind))
