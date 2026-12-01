extends RefCounted
const MapSurface=preload("res://scripts/map_surface.gd")
const WOOD=Color("77523d")
const BRASS=Color("c8a65e")
const IRON=Color("45545a")

static func fixtures(scenery,parent,game) -> Dictionary:
 var gates={}
 for scene in game.info().get("site_scenes",[]):
  if not scene.has("opens_tile"):continue
  var tile=Vector2i(scene.opens_tile[0],scene.opens_tile[1])
  if game.terrain(tile) in ["#","~"]:gates[tile]=true
  var winch=Node3D.new();winch.name="FieldWinch";parent.add_child(winch)
  var latch=Vector2i(scene.position[0],scene.position[1])
  winch.position=Vector3(latch.x-.32,MapSurface.height_for(game.terrain(latch)),latch.y-.27)
  winch.scale=Vector3.ONE*.65
  for x in [-.22,.22]:
   scenery.block(winch,Vector3(x,.27,0),Vector3(.08,.54,.25),WOOD)
  scenery.cylinder(winch,Vector3(0,.36,0),.48,.125,BRASS).rotation.z=PI/2
  scenery.block(winch,Vector3(.29,.47,0),Vector3(.047,.26,.055),IRON)
  scenery.block(winch,Vector3(.35,.59,0),Vector3(.16,.05,.06),BRASS)
 return gates

static func gate(scenery,parent,point: Vector3,bridge: bool):
 var root=Node3D.new();root.name="RaisedDrawbridge" if bridge else "KilnGate";parent.add_child(root)
 root.position=point
 if bridge:
  root.position.x-=.42
  var leaf=Node3D.new();root.add_child(leaf);leaf.rotation.z=deg_to_rad(71)
  for n in 6:
   scenery.block(leaf,Vector3(.08+n*.14,.12,0),Vector3(.136,.085,.72),WOOD)
  for z in [-.26,.26]:
   scenery.block(leaf,Vector3(.44,.07,z),Vector3(.88,.07,.06),IRON)
 else:
  for z in [-.43,.43]:scenery.block(root,Vector3(0,.39,z),Vector3(.22,.78,.14),WOOD)
  for z in [-.28,-.14,0,.14,.28]:scenery.block(root,Vector3(0,.32,z),Vector3(.055,.64,.045),IRON)
  for y in [.22,.49,.73]:scenery.block(root,Vector3(0,y,0),Vector3(.1,.07,.84),BRASS if y>.7 else IRON)
