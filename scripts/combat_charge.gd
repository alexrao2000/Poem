extends Node3D
## A small elemental gathering follows the casting socket through anticipation.
## Release fixes it in world space and dissipates it as the projectile leaves.
const Spell=preload("res://scripts/combat_spell.gd")
const Seal=preload("res://scripts/casting_seal.gd")
const Impact=preload("res://scripts/combat_impact.gd")
static var ring_mesh: TorusMesh
static var ember_mesh: SphereMesh
var caster: Node3D
var spell=""
var strength=0.0
var age=0.0
var released=false
var motes: Array=[]
var ring: MeshInstance3D
var seal: MeshInstance3D
var floor_position=Vector3.ZERO
var floor_basis=Basis.IDENTITY
var motion: Tween
var socket_driver: RemoteTransform3D
var socket_key="projectile"

func begin(actor: Node3D,folio: String,duration: float,socket="projectile"):
 name="CombatCharge";caster=actor;spell=folio
 socket_key=socket
 var colors=Spell.palette(spell)
 ring=MeshInstance3D.new();ring.name="GatheringRing"
 if ring_mesh==null:
  ring_mesh=TorusMesh.new();ring_mesh.inner_radius=.18;ring_mesh.outer_radius=.19;ring_mesh.rings=24;ring_mesh.ring_segments=4
 ring.mesh=ring_mesh;ring.rotation.x=PI/2;ring.material_override=material(colors.accent);add_child(ring)
 for i in range(3):
  var mote=MeshInstance3D.new();mote.name="Element"+str(i)
  if spell==Spell.INK_THUNDER:mote.mesh=Spell.folded_leaf()
  elif spell==Spell.LAMPLIGHT:mote.mesh=Spell.lamplight_edge()
  elif spell=="gale":mote.mesh=Spell.crescent()
  elif Spell.is_thunder(spell):mote.mesh=Spell.bolt()
  else:
   if ember_mesh==null:
    ember_mesh=SphereMesh.new();ember_mesh.radius=.045;ember_mesh.height=.09;ember_mesh.radial_segments=8;ember_mesh.rings=4
   mote.mesh=ember_mesh
  mote.material_override=material(colors.core if i==0 else colors.wake);add_child(mote);motes.append(mote)
 seal=MeshInstance3D.new();seal.name="CastingSeal";seal.mesh=Seal.shape(spell)
 seal.material_override=material(Color.WHITE);seal.top_level=true;add_child(seal)
 seal.visible=spell!=Spell.LAMPLIGHT
 for node in [ring,seal]+motes:node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 bind_socket()
 _process(0)
 motion=create_tween();motion.tween_property(self,"strength",1.0,maxf(duration,.01)).set_trans(Tween.TRANS_SINE)

static func material(color: Color) -> StandardMaterial3D:
 var result=Impact.accent_material();result.albedo_color=color;return result

func bind_socket():
 if not caster.has_method("socket_node"):return
 var socket=caster.socket_node(socket_key) as Node3D
 if socket==null:return
 # Follow the attachment after deferred skeleton modifier passes.
 socket_driver=RemoteTransform3D.new()
 socket_driver.update_rotation=false;socket_driver.update_scale=false
 socket.add_child(socket_driver)
 socket_driver.remote_path=socket_driver.get_path_to(self)
 global_position=socket.global_position

func unbind_socket():
 if not is_instance_valid(socket_driver):return
 socket_driver.remote_path=NodePath("")
 socket_driver.queue_free();socket_driver=null

func _exit_tree():
 unbind_socket()

func release():
 if released:return
 unbind_socket()
 _process(0);released=true
 if motion and motion.is_valid():motion.kill()
 motion=create_tween();motion.tween_property(self,"strength",0.0,.12);motion.tween_callback(queue_free)

func _process(dt):
 if ring==null:return
 if not released:
  if not is_instance_valid(caster):queue_free();return
  if socket_driver==null:global_position=caster.socket_position(socket_key)
  global_basis=caster.global_basis.orthonormalized()
  floor_position=caster.global_position+Vector3.UP*.025
  var forward=-caster.global_basis.z;forward.y=0
  floor_basis=Basis.looking_at(forward.normalized(),Vector3.UP) if forward.length_squared()>.00001 else Basis.IDENTITY
 age+=dt
 var extent=.72+strength*.28 if not released else 1.0+(1.0-strength)*.14
 var turn=age*.12
 seal.global_transform=Transform3D(floor_basis*Basis(Vector3.UP,turn)*Basis.from_scale(Vector3(extent,1,extent)),floor_position)
 seal.material_override.albedo_color.a=strength*.52
 ring.scale=Vector3.ONE*(.55+strength*.45)
 ring.material_override.albedo_color.a=strength*.35
 for i in range(motes.size()):
  var phase=age*4.0+i*TAU/3
  var radius=.19*(.4+strength*.6)
  var mote=motes[i]
  mote.position=Vector3(cos(phase)*radius,sin(phase)*radius,-.025)
  mote.rotation=Vector3(0,0,phase)
  var size_value=.5+strength*.5
  match spell:
   "gale":size_value*=.35
   Spell.LAMPLIGHT:size_value*=.19
   "thunder":size_value*=.16
   Spell.INK_THUNDER:size_value*=.65
  mote.scale=Vector3.ONE*size_value
  if spell=="ember":mote.scale.y*=1.8
  mote.material_override.albedo_color.a=strength*.7
