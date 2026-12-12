extends RefCounted
## A quay crane lifts cargo with an oak boom, a double purchase and a deck winch.

const Timber=Color("806653")
const Iron=Color("47484b")
const Brass=Color("a48152")
const Rope=Color("c8ac78")

static func build(scenery,parent: Node3D,site: Vector3,extent: float,yaw: float,arena=false) -> Node3D:
 var crane=Node3D.new();crane.name="HarborCargoCrane"
 crane.position=site;crane.scale=Vector3.ONE*extent;crane.rotation.y=yaw
 parent.add_child(crane)
 var oak=scenery.building_material(scenery.BuildingFinish.OAK)
 var iron=scenery.material(Iron)
 var rope=scenery.material(Rope)
 var mast=Vector3(0,1.91,.06)
 var boom=Vector3(0,2.10,-1.45)
 var tackle=Vector3(0,1.11,-1.42)
 var drum=Vector3(0,.83,.32)

 if arena:
  for x in [-.63,.63]:
   for depth in [-.84,.50]:
    var pile=Vector3(x,-.36,depth)
    scenery.block(crane,pile,Vector3(.19,.85,.19),oak).name="LandingPile"
    scenery.block(crane,pile+Vector3.UP*.27,Vector3(.217,.065,.22),Iron).name="LandingPileBand"
   scenery.block(crane,Vector3(x,-.148,-.17),Vector3(.20,.16,1.8),oak).name="LandingBeam"
  for plank in 8:
   var depth=-1.03+plank*.24
   scenery.block(crane,Vector3(0,-.046,depth),Vector3(1.57,.10,.23),oak).name="LandingPlank"

 scenery.block(crane,Vector3(0,.071,0),Vector3(.60,.164,.62),scenery.detail_material(3)).name="HoistFooting"
 scenery.block(crane,Vector3(0,-.262,0),Vector3(.36,.58,.37),oak).name="QuayPile"
 scenery.cylinder(crane,Vector3(0,.182,0),.14,.239,Iron).name="PivotRing"
 scenery.block(crane,Vector3(0,.247,0),Vector3(.44,.11,.46),Timber).name="TimberShoe"
 scenery.block(crane,Vector3(0,1.06,.027),Vector3(.30,1.68,.26),oak).name="OakMast"
 for y in [.33,1.68]:
  scenery.block(crane,Vector3(0,y,.028),Vector3(.324,.105,.291),Iron).name="IronMastStrap"
  for side in [-1,1]:
   var pin=scenery.cylinder(crane,Vector3(side*.172,y,.030),.026,.040,Brass)
   pin.rotation.z=PI*.5
 var rear=Vector3(0,1.98,.48)
 scenery.timber_span(crane,rear,boom,Vector2(.18,.186),oak).name="LiftingBoom"
 for side in [-1,1]:
  var x=side*.106
  scenery.timber_span(crane,Vector3(x,1.12,.08),Vector3(x,2.05,-1.21),Vector2(.071,.075),oak).name="KneeBrace"
  var stay=scenery.timber_span(crane,Vector3(x,1.89,-.04),Vector3(x,2.53,.008),Vector2(.044,.062),iron)
  stay.name="IronCrownStay"
 scenery.timber_span(crane,Vector3(0,2.53,.008),boom,Vector2(.028,.028),iron).name="JibTie"
 scenery.block(crane,rear+Vector3.DOWN*.116,Vector3(.39,.31,.28),scenery.detail_material(3)).name="StoneCounterweight"
 for x in [-.152,.152]:
  scenery.block(crane,Vector3(x,1.84,.441),Vector3(.047,.37,.312),Iron).name="CounterweightBand"

 for side in [-1,1]:
  scenery.block(crane,drum+Vector3(side*.186,-.245,0),Vector3(.08,.54,.12),oak).name="WinchCheek"
  var rim=scenery.cylinder(crane,drum+Vector3(side*.166,0,0),.055,.167,Iron)
  rim.name="WinchFlange";rim.rotation.z=PI*.5
 var barrel=scenery.cylinder(crane,drum,.318,.115,Timber)
 barrel.name="WinchDrum";barrel.rotation.z=PI*.5
 for index in 6:
  var turn=scenery.cylinder(crane,drum+Vector3((index-2.5)*.047,0,0),.034,.127,Rope)
  turn.name="DrumRope";turn.rotation.z=PI*.5
 var handle=Vector3(-.313,.994,.462)
 scenery.timber_span(crane,drum+Vector3(-.205,0,0),handle,Vector2(.048,.048),iron).name="WinchCrank"
 var grip=scenery.cylinder(crane,handle+Vector3.LEFT*.073,.149,.035,Brass)
 grip.name="WinchGrip";grip.rotation.z=PI*.5

 var pulley=boom+Vector3.DOWN*.15
 for point in [mast,pulley,tackle]:
  scenery.block(crane,point,Vector3(.214,.145,.131),Timber).name="PulleyShell"
  var sheave=scenery.cylinder(crane,point,.231,.072,Iron)
  sheave.name="PulleySheave";sheave.rotation.z=PI*.5
 scenery.timber_span(crane,drum+Vector3(.037,.12,-.01),mast,Vector2(.038,.038),rope).name="WinchLine"
 scenery.timber_span(crane,mast,pulley+Vector3.UP*.051,Vector2(.030,.030),rope).name="BoomLine"
 for edge in [-1,1]:
  var offset=Vector3(edge*.062,0,0)
  scenery.timber_span(crane,pulley+offset,tackle+offset,Vector2(.027,.027),rope).name="TackleLine"
 var hook_top=tackle+Vector3.DOWN*.081
 var bend=hook_top+Vector3(0,-.173,0)
 var tip=bend+Vector3(0,.067,-.106)
 scenery.timber_span(crane,hook_top,bend,Vector2(.045,.045),iron).name="CargoHookShank"
 scenery.timber_span(crane,bend,bend+Vector3(0,-.025,-.082),Vector2(.046,.046),iron).name="CargoHookBend"
 scenery.timber_span(crane,bend+Vector3(0,-.025,-.082),tip,Vector2(.039,.039),iron).name="CargoHookPoint"
 return crane
