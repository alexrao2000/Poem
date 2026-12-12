extends RefCounted

const EMPTY=Vector2i(-1,-1)
const COLOR=Color("bae08c")
const REACH=3
const PROFILE={"name":"Briar cover","move":2,"cover":2,"avoid":15,"heal":0}
const PLOTS=[".","p"]
const Overlay=preload("res://scripts/map_overlay.gd")

static func supports(level: Dictionary) -> bool:
 return level.get("presentation","")!="valley_table" and level.get("environment","")!="engine" and level.get("field_setting","") not in ["storybook","print_room"]

static func bare_plot(level: Dictionary,tile: Vector2i) -> bool:
 var map: Array=level.map
 return tile.y>=0 and tile.y<map.size() and tile.x>=0 and tile.x<map[tile.y].length() and map[tile.y][tile.x] in PLOTS

static func targets(game,caster: Dictionary) -> Dictionary:
 if game.field_briar!=EMPTY or caster.team!="player" or caster not in game.units or not game.can_act(caster):return {}
 if game.StaffArts.name_for(game,caster)!=game.StaffArts.BRIAR_ART or not game.Wear.usable(game,caster):return {}
 var center=game.pos(caster)
 var visible=game.Fog.sight(game) if game.Fog.active(game) else null
 var occupied=game.occupied_tiles()
 var result={}
 for offset in game.StaffArts.ActionRange.offsets(1,REACH,REACH):
  var tile=center+offset
  if bare_plot(game.info(),tile) and not occupied.has(tile) and (visible==null or visible.has(tile)):
   result[tile]=[tile]
 return result

static func grow(game,caster: Dictionary,tile: Vector2i) -> bool:
 if not targets(game,caster).has(tile):return false
 game.field_briar=tile
 game.StaffArts.finish_cast(game,caster)
 return true

static func valid(game,data: Dictionary,level: Dictionary) -> bool:
 if not data.has("field_briar"):return true
 var point=data.field_briar
 if data.stage!="battle" or not supports(level) or not point is Array or point.size()!=2:return false
 if not game.trials.integer(point[0],0,level.map[0].length()-1) or not game.trials.integer(point[1],0,level.map.size()-1):return false
 return bare_plot(level,Vector2i(point[0],point[1]))

static func plant(scenery,parent: Node3D,position: Vector3) -> Node3D:
 var patch=Node3D.new()
 patch.name="BriarCover";patch.position=position;parent.add_child(patch)
 Overlay.tiles(patch,[Vector2i.ZERO],Color(COLOR,.18),.024,"BriarFootprint")
 var bark=scenery.building_material(scenery.BuildingFinish.OAK)
 var leaves=scenery.foliage_material(0)
 for index in range(7):
  var direction=Vector3(sin(index*2.399),0,cos(index*2.399))
  var tip=direction*(.32+float(index%2)*.048)+Vector3.UP*(.23+float(index%3)*.045)
  var elbow=direction*.20+Vector3.UP*.155
  scenery.timber_span(patch,direction*.075+Vector3.UP*.018,elbow,Vector2(.019,.021),bark)
  scenery.timber_span(patch,elbow,tip,Vector2(.012,.016),bark)
  for yaw in [0.31,1.87]:
   var leaf=scenery.mesh(patch,scenery.leaf_card,tip-Vector3.UP*.046,Vector3(.26,.25,1),leaves)
   leaf.rotation=Vector3(.37,yaw+index*.27,.23)
 return patch
