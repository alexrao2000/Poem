extends RefCounted
## A low garden arch marks the alternate refuge on the map and in its arena.

const Fortification=preload("res://scripts/fortification.gd")

static func site(level: Dictionary) -> Dictionary:
 for entry in level.get("site_scenes",[]):
  if entry.id=="infirmary_patients" and entry.get("escort",{}).has("refuge"):return entry
 return {}

static func build(scenery,parent: Node3D,anchor: Vector3,scale_value=1.0):
 var court=Node3D.new()
 court.name="InfirmaryGardenDoor"
 court.position=anchor
 court.scale=Vector3.ONE*scale_value
 parent.add_child(court)
 var stone=Fortification.wall_paint(Color("827677"))
 var cap=Fortification.wall_paint(Color("9f9190"))
 var iron=scenery.material(Color("534848"))
 var wood=scenery.material(Color("685044"))
 for side in [-1.0,1.0]:
  scenery.block(court,Vector3(side*.675,.43,0),Vector3(.31,.86,.47),stone).name="GardenPier"
  scenery.block(court,Vector3(side*.675,.855,0),Vector3(.39,.10,.53),cap).name="GardenImpost"
  scenery.block(court,Vector3(side*1.43,.29,0),Vector3(1.29,.57,.39),stone).name="GardenWing"
  scenery.block(court,Vector3(side*1.43,.60,0),Vector3(1.34,.11,.49),cap).name="GardenWallCap"
  scenery.block(court,Vector3(side*.69,.60,-.23),Vector3(.065,.054,.24),iron).name="GardenHinge"
  scenery.block(court,Vector3(side*1.49,.12,-.47),Vector3(.83,.24,.48),stone).name="InfirmaryBenchFoot"
  scenery.block(court,Vector3(side*1.49,.285,-.47),Vector3(.91,.10,.53),wood).name="InfirmaryBench"
 var lintel=scenery.arch_span(court,Vector3(0,.88,0),.55,.21,.46)
 lintel.name="GardenArch";lintel.material_override=stone
 for step in range(3):
  var x=.032*sin(step*2.2)
  scenery.block(court,Vector3(x,.026,-.35-step*.22),Vector3(.84,.065,.19),cap).name="GardenThreshold"
 return court
