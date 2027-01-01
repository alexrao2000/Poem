extends "res://scripts/prop_floor.gd"
# The staff keeps its chest-relative support pose while the floor constrains it.
var revival_lift=0.0

func target_pose() -> Transform3D:
 var desired=super()
 if revival_lift>0.0:
  # Roll the staff back from the cheek while the other hand opens to the patient.
  var rest=rig.get_bone_global_rest(chest).basis
  var pose=rig.get_bone_global_pose(chest).basis
  var axes=pose*rest.inverse()
  desired.origin+=axes*Vector3(-.065,.08,.01)*revival_lift
  desired.basis=axes*Basis(Vector3.RIGHT,-.15*revival_lift)*axes.inverse()*desired.basis
 return clear_floor(desired)
