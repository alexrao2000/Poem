extends SceneTree
# The field preserves pre-exchange figures until presentation finishes, then
# exposes the already-resolved roster before XP cards or the next actor can run.

const Shutdown=preload("helpers/game_shutdown.gd")
const MapUnit=preload("res://scripts/campaign_map_unit.gd")
const Director=preload("res://scripts/combat_camera.gd")
const Actor=preload("res://scripts/fighter_actor.gd")
const Reward=preload("res://scripts/progress_reward.gd")
var app
var mode=""
var lost_id=""
var old_visual
var saw_contact=false
var saw_return=false
var saw_reward=false
var skip_arena=false
var expected_facings={}
var saw_facing=false
var saw_entry_motion=false
var saw_entry_cue=false
var slow_arena_setup=false
var map_reveals=0
var arena_reveals=0
var expected_focus=Vector3.ZERO
var staged_pair=[]
var projected_order=[]
var mirrored_reveals=0
var matching_nameplates=0
var mill_entries=0
var mill_returns=0
var entry_rotation=0.0
var opening_mix: Tween
var returning_mix: Tween

func _initialize():call_deferred("run")

func setup():
 mode=""
 app.game.new_campaign();app.game.start_battle();app.preferences.values.auto_end=false
 var a=app.game.living("player")[0];var b=app.game.living("enemy")[0];var spare=app.game.living("player")[1]
 a.x=8;a.y=4;b.x=9;b.y=4;spare.x=0;spare.y=0;b.ai="guard"
 app.game.units=[a,spare,b];app.make_map();app.show_battle()
 app.pieces.visibility_changed.connect(watch_return)
 app.ui.child_entered_tree.connect(watch_ui)
 app.stage.child_entered_tree.connect(watch_arena)
 if not app.stage.visibility_changed.is_connected(watch_mill_return):
  app.stage.visibility_changed.connect(watch_mill_return)
 saw_contact=false;saw_return=false;saw_reward=false;saw_facing=false;saw_entry_motion=false;saw_entry_cue=false
 return [a,b,spare]

func run():
 app=load("res://main.tscn").instantiate();app.settings_path="";app.preferences.values.character_models="current";app.save_path="/private/tmp/poem-map-exchange.json";root.add_child(app);await process_frame
 await verify_departures()
 app.music.play()
 var directions={"defeat":[Vector2i.RIGHT,"east","west"],"counter":[Vector2i.UP,"north","south"],"survive":[Vector2i.LEFT,"west","east"],"heal":[Vector2i.DOWN,"south","north"],"skip":[Vector2i.RIGHT,"east","west"]}
 var origins={"defeat":Vector2i(6,4),"counter":Vector2i(3,4),"survive":Vector2i(8,4),"heal":Vector2i(10,6),"skip":Vector2i(8,4)}
 var dimensions=[Vector2i(1024,640),Vector2i(1280,720),Vector2i(1440,900)]
 var case_index=0
 for case in ["defeat","counter","survive","heal","skip"]:
  root.size=dimensions[case_index%dimensions.size()];case_index+=1;await process_frame
  var pair=setup();var a=pair[0];var b=pair[1];mode="arena";app.busy=true;app.preferences.values.combat="all"
  slow_arena_setup=case=="counter"
  app.preferences.values.combat_speed="fast" if slow_arena_setup else "normal"
  app.world.get_node("CinderfordMill/MillRotor").rotation.z=.85+case_index*.3
  app.preferences.values.effects=0 if case=="skip" else 1
  app.apply_audio_preferences()
  a.x=origins[case].x;a.y=origins[case].y
  b.x=a.x+directions[case][0].x;b.y=a.y+directions[case][0].y;app.refresh_pieces()
  lost_id="";skip_arena=case=="skip";var initial={a.id:a.hp,b.id:b.hp};var events=[]
  if case=="heal":
   b.team="player";b.hp-=6;app.refresh_pieces();initial[b.id]=b.hp;b.hp+=4
   a.weapon="staff";a.item="heal_staff";events=[{"actor":a.id,"target":b.id,"healing":4}]
  else:
   var target=a if case=="counter" else b;var attacker=b if case=="counter" else a
   var damage=3 if case=="survive" else target.hp;target.hp-=damage
   lost_id=target.id if target.hp==0 else ""
   events=[{"actor":attacker.id,"target":target.id,"damage":damage,"remaining":target.hp,"hit":true,"crit":false}]
  staged_pair=[a.id,b.id]
  expected_focus=(app.unit_nodes[a.id].position+app.unit_nodes[b.id].position)*.5
  assert(is_equal_approx(expected_focus.y,0.0 if case=="skip" else .05 if case in ["counter","heal"] else .04),"Actual map pair spans the expected flat/bridge/sanctuary heights")
  app.camera.position+=Vector3(2,0,-1);app.camera.size=12;app.camera.h_offset=.3;app.camera.v_offset=-.2
  var tactical_view=app.map_navigation.capture_view()
  var tactical_light=app.lighting_state()
  expected_facings={a.id:directions[case][1],b.id:directions[case][2]}
  var saved=app.game.save_data("battle").duplicate(true);var rng=app.game.rng.state
  var score_playback=app.music.get_stream_playback()
  await app.cinematic(a,b,events,initial)
  assert(app.music_transition==returning_mix and app.score.get_sync_stream_volume(0)>-20,"Calm is already returning by the end of the camera pullback")
  assert(app.music.get_stream_playback()==score_playback,"Return mixing keeps the same decoded playhead")
  assert(saw_return and saw_facing and saw_entry_motion and saw_entry_cue,"Field departure, cue, moving arena reveal and return were observed for "+case)
  assert(app.map_navigation.capture_view()==tactical_view,"Actual combat restores the complete panned/offset tactical view")
  assert(app.lighting_state()==tactical_light,"Actual combat restores the tactical sky, sunlight and haze")
  assert(app.game.save_data("battle")==saved and app.game.rng.state==rng,"Field synchronization only presents resolved outcomes")
  app.busy=false
 assert(matching_nameplates==5 and mirrored_reveals>0,"Actual left/right nameplates match every arena entry, including a reversed pair")
 assert(mill_entries==5 and mill_returns==5,"All five actual map-to-arena exchanges share the moving windmill in both directions")
 assert(map_reveals==5 and arena_reveals==5,"All five live exchanges reveal the combat site before the surrounding scenery in both directions, map %d and arena %d"%[map_reveals,arena_reveals])
 app.preferences.values.effects=1;app.apply_audio_preferences()
 for case in ["enemy_kill","enemy_counter"]:
  var pair=setup();var a=pair[0];var b=pair[1];mode="map";app.preferences.values.combat="map"
  if case=="enemy_kill":
   a.hp=1;a.speed=0;b.speed=50;b.pow=100;lost_id=a.id
  else:
   b.hp=1;b.speed=0;b.defense=0;a.speed=50;a.pow=100;a.defense=30;lost_id=b.id
  app.refresh_pieces()
  app.end_turn();old_visual=app.unit_nodes[lost_id]
  while app.busy:
   assert(app.sfx_players.all(func(voice):return not voice.playing or voice.stream!=app.sfx_streams.approach),
    "Quick Map attacks have no arena approach cue")
   await process_frame
  assert(saw_contact,"Resolved enemy turn still presents the defeated unit's actual map reaction: "+case)
  assert(not app.unit_nodes.has(lost_id),"Defeated map figure disappears after feedback")
  if case=="enemy_counter":assert(saw_reward,"Counterattack XP begins after field synchronization")
 await verify_beacon_handoffs()
 mode="";await Shutdown.dispose(app);await process_frame
 print("PASS: five raised/flat map handoffs at three sizes with sprite-to-fighter and nameplate side continuity, exact view restoration, score fade during moving arena returns (defeat/counter/survival/heal/skip), actual enemy kill/counter map reactions, 25 coordinated sprite exits and teardown, updated health before XP, and unchanged resolved state")
 print("PASS: five arena approach cues start during the tactical zoom, follow Effects mute and stay out of Quick Map combat")
 print("PASS: five tactical and arena windmill handoffs carry the same rotation in both directions")
 print("PASS: five arena and five tactical reveals track the projected combat site as the cameras move")
 quit()

func verify_beacon_handoffs():
 mode="";app.preferences.values.combat="all"
 var paths=["PassBeaconWest/BeaconFlame","PassBeaconEast/BeaconFlame"]
 for skip in [false,true]:
  app.game.new_campaign();app.game.chapter=6;app.game.start_battle()
  var a=app.game.living("player")[0];var b=app.game.living("enemy")[0]
  a.x=4;a.y=5;b.x=5;b.y=5
  app.game.units=[a,b];app.make_map();app.show_battle();app.busy=true
  app.world.get_node(paths[0]).seek_phase(.34);app.world.get_node(paths[1]).seek_phase(3.10)
  var observed={"entry":[],"return":[]}
  var at_entry=func():
   for path in paths:
    var field=app.world.get_node(path);var arena=app.stage.get_node(path)
    assert(field.phase==arena.phase and field.scale==arena.scale)
    observed.entry.append(arena.phase)
  var at_return=func():
   if app.stage.visible:return
   for path in paths:
    var field=app.world.get_node(path);var arena=app.stage.get_node(path)
    assert(field.phase==arena.phase and field.scale==arena.scale)
    observed.return.append(field.phase)
  var skip_after_reveal=func(node):
   if node.name=="CombatHUD":app.skip_combat=true
  app.world.visibility_changed.connect(at_entry,CONNECT_ONE_SHOT)
  app.stage.visibility_changed.connect(at_return)
  if skip:app.ui.child_entered_tree.connect(skip_after_reveal)
  var initial={a.id:a.hp,b.id:b.hp};b.hp-=2
  var snapshot=app.game.save_data("battle");var rng=app.game.rng.state
  await app.cinematic(a,b,[{"actor":a.id,"target":b.id,"damage":2,"remaining":b.hp,"hit":true,"crit":false}],initial)
  if skip:app.ui.child_entered_tree.disconnect(skip_after_reveal)
  app.stage.visibility_changed.disconnect(at_return)
  assert(observed.entry.size()==2 and observed.return.size()==2)
  for i in paths.size():assert(observed.entry[i]!=observed.return[i],"The arena flame advances before handing its phase back")
  assert(observed.entry[0]!=observed.entry[1] and observed.return[0]!=observed.return[1])
  assert(app.world.visible and not app.stage.visible and app.skip_combat==skip)
  assert(app.game.save_data("battle")==snapshot and app.game.rng.state==rng)
  app.busy=false
 print("PASS: both Windscar beacon flames carry their own phase through complete and skipped real exchanges")

func watch_return():
 if mode!="arena":return
 if not app.pieces.visible:
  var map_mill=app.world.get_node("CinderfordMill/MillRotor")
  var arena_mill=app.stage.get_node("CinderfordMill/MillRotor")
  assert(is_equal_approx(map_mill.rotation.z,arena_mill.rotation.z) and map_mill.rotation.z>1.0)
  entry_rotation=arena_mill.rotation.z
  mill_entries+=1
  var center=app.camera.get_viewport().get_visible_rect().size*.5
  var projected=app.camera.unproject_position(expected_focus)
  assert(projected.distance_to(center)<.01,"Zoom centers the actual raised map pair, including bridge/sanctuary heights")
  var veil=app.ui.get_node("CombatTransition")
  assert(veil.focal_source.is_valid() and veil.focal_source.call().distance_to(projected)<.01,"Transition streaks share the projected map-pair focus")
  for id in expected_facings:
   assert(app.unit_nodes[id].player.facing==expected_facings[id] and app.map_facings[id]==expected_facings[id],"Both map figures face the exchange before the arena handoff")
  var first=app.camera.unproject_position(app.unit_nodes[staged_pair[0]].position)
  var second=app.camera.unproject_position(app.unit_nodes[staged_pair[1]].position)
  projected_order=staged_pair.duplicate()
  if first.x>second.x+.5:projected_order.reverse()
  opening_mix=app.music_transition
  saw_facing=true;return
 returning_mix=app.music_transition
 var veil=app.ui.get_node("CombatTransition")
 assert(veil.cover_alpha()==1 and app.music_target==0,"Calm is already the score target before the tactical reveal")
 if not skip_arena:
  assert(returning_mix!=opening_mix and returning_mix.is_running(),"A shown exchange starts its Calm fade under the cover")
 saw_return=true;verify_field()
 for id in expected_facings:
  if app.unit_nodes.has(id):assert(app.unit_nodes[id].player.facing==expected_facings[id],"Surviving map figures retain their facing through the combat return")
 await process_frame
 var fallen=app.pieces.get_node_or_null("CombatReturnDefeat")
 assert((fallen!=null)==(not lost_id.is_empty() and not skip_arena),"Only a shown defeat changes the reveal to the fallen figure")
 var return_focus=fallen.position+Vector3.UP*.22 if fallen!=null else expected_focus
 var shaded=false
 while is_instance_valid(veil) and veil.progress>0:
  verify_reveal_focus(veil,app.camera.unproject_position(return_focus))
  if not shaded and veil.shade_alpha()>.15:
   map_reveals+=1;shaded=true
  await process_frame

func verify_reveal_focus(veil,projected: Vector2):
 assert(veil.revealing and veil.focal_source.is_valid())
 assert(veil.projected_focus().distance_to(projected.clamp(veil.size*.10,veil.size*.90))<.01)

func watch_mill_return():
 if mode!="arena" or app.stage.visible or app.world.visible:return
 var map_mill=app.world.get_node("CinderfordMill/MillRotor")
 var arena_mill=app.stage.get_node("CinderfordMill/MillRotor")
 assert(is_equal_approx(map_mill.rotation.z,arena_mill.rotation.z))
 assert(not is_equal_approx(arena_mill.rotation.z,entry_rotation),"The arena wheel advanced before passing its angle back")
 mill_returns+=1

func verify_field():
 for unit in app.game.units:
  assert(app.unit_nodes.has(unit.id)==(unit.hp>0),"Map visibility agrees with resolved health before the reveal or reward")
  if unit.hp>0:
   var visual=app.unit_nodes[unit.id]
   assert(is_equal_approx(visual.hp_ratio,float(unit.hp)/unit.max_hp),"Returning health bars reflect damage and healing immediately")
   assert(visual.spent==unit.acted,"Returning action tint agrees with the resolved turn state")

func watch_arena(node):
 if mode=="arena" and node is Director:
  if slow_arena_setup:OS.delay_msec(160)
  await process_frame
  var veil=app.ui.get_node("CombatTransition")
  var opening_view=node.camera.transform
  assert(node.movement.is_valid() and not node.movement.is_running(),
   "The arena renders its paused entrance shot while the veil is closed")
  for fighter in node.subjects:
   assert(node.camera.is_position_in_frustum(fighter.global_position+Vector3.UP))
  while veil.visible and not veil.revealing:
   assert(node.camera.transform.is_equal_approx(opening_view),"The opening view holds through the preparation frames")
   await process_frame
  var opening=node.subjects
  assert(opening.size()==2)
  var first_left=node.camera.unproject_position(opening[0].global_position).x<node.camera.unproject_position(opening[1].global_position).x
  assert(first_left==(projected_order[0]==staged_pair[0]),"Both fighters appear on the same screen sides as their map sprites")
  if not first_left:mirrored_reveals+=1
  var previous=node.camera.position
  var advances=0
  var peak_shade=0.0
  var reveal_height=1.25 if opening[0].mounted or opening[1].mounted else .95
  while veil.visible and veil.progress>0:
   if node.camera.position.distance_to(previous)>.00001:advances+=1
   assert(node.camera.position.is_equal_approx(node.anchor),"Entrance applies camera motion during the current reveal frame")
   var target=(opening[0].global_position+opening[1].global_position)*.5+Vector3.UP*reveal_height
   verify_reveal_focus(veil,node.camera.unproject_position(target))
   peak_shade=maxf(peak_shade,veil.shade_alpha())
   previous=node.camera.position;await process_frame
  saw_entry_motion=advances>=2
  if slow_arena_setup:
   assert(saw_entry_motion and peak_shade>.15,"Fast ×2 still shows the staged entrance after a slow arena build")
   print("PASS: Fast ×2 reveal after a 160 ms arena build stall, %.3f peak shade and %d moving frames"%[peak_shade,advances])
  if peak_shade>.15:arena_reveals+=1
  return
 if mode!="arena" or not skip_arena or not node is Actor:return
 await process_frame;app.skip_combat=true

func watch_ui(node):
 if mode=="arena" and node.name=="CombatTransition":
  await process_frame
  var cue=app.sfx_streams.approach
  assert(cue is AudioStreamWAV and cue.mix_rate==22050 and not cue.stereo and absf(cue.get_length()-.38)<.001)
  var playing=app.sfx_players.filter(func(voice):return voice.playing and voice.stream==cue)
  assert(playing.size()==1 and app.pieces.visible and not app.stage.visible,"The cue plays once during the live tactical zoom")
  assert(playing[0].volume_db==app.preferences.volume_db("effects"))
  saw_entry_cue=true
  return
 if mode=="arena" and node.name=="CombatHUD":
  await process_frame
  assert(node.order==projected_order,"HUD shows each combatant on their projected side")
  matching_nameplates+=1
 if mode!="map":return
 if node is Reward:
  await process_frame
  verify_field();saw_reward=true;node.requested_close=true
 if not node is Label:return
 await process_frame
 if not is_instance_valid(node) or not node.text.is_valid_int() and not node.text.begins_with("CRIT "):return
 if app.game.units.filter(func(unit):return unit.id==lost_id)[0].hp>0:return
 if not is_instance_valid(old_visual):
  assert(false,"Enemy turn removed its defeated sprite before presenting the hit");return
 if old_visual.player.state=="defeated":
  assert(old_visual.is_visible_in_tree() and old_visual.hp_ratio==0,"Defeated sprite receives its hit and empty health bar before removal")
  saw_contact=true
  assert(old_visual.departing and old_visual.sprite.alpha_cut==SpriteBase3D.ALPHA_CUT_DISABLED,"Actual quick-map kills start their owned fade")
  var minimum=old_visual.defeat_opacity;var maximum=minimum
  while is_instance_valid(old_visual) and old_visual.is_visible_in_tree():
   minimum=minf(minimum,old_visual.defeat_opacity);maximum=maxf(maximum,old_visual.defeat_opacity)
   await process_frame
  if is_instance_valid(old_visual):minimum=minf(minimum,old_visual.defeat_opacity)
  assert(minimum<.3 and maximum>.7,"Actual enemy kill and counter-kill traverse the opacity range during existing feedback")

func verify_departures():
 var stage=Node3D.new();root.add_child(stage)
 var units=app.game.roster.duplicate(true)
 var commander=units[0].duplicate(true);commander.team="enemy";commander.boss=true;units.append(commander)
 for source in units:
  var unit=source.duplicate(true);unit.acted=false
  if not unit.has("team"):unit.team="player"
  var actor=MapUnit.new();stage.add_child(actor);actor.configure(app.map_catalog,unit);actor.selected=true
  var shared=actor.marker.material_override;var original_alpha=shared.albedo_color.a
  actor.react(true,0);var motion=actor.fade_defeat();motion.pause()
  assert(actor.fade_defeat()==motion,"Repeated defeat notification cannot restart or lengthen the exit")
  motion.custom_step(.13);actor._process(.01)
  assert(actor.defeat_opacity>.3 and actor.defeat_opacity<.7 and actor.sprite.alpha_cut==SpriteBase3D.ALPHA_CUT_DISABLED,"Map defeat uses real translucent coverage after the hit pose registers")
  assert(is_equal_approx(actor.sprite.modulate.a,actor.defeat_opacity) and is_equal_approx(actor.health.modulate.a,actor.defeat_opacity),"Sprite animation cannot overwrite the exit opacity; health fades together")
  assert(actor.marker.material_override!=shared and is_equal_approx(shared.albedo_color.a,original_alpha),"Only the defeated unit owns a fading contact shadow")
  if actor.commander_insignia!=null:assert(is_equal_approx(actor.commander_insignia.modulate.a,actor.defeat_opacity),"Commander insignia exits with its figure")
  assert(not actor.ring.visible,"A defeated selected unit cannot leave a glowing selection marker")
  motion.custom_step(.1);assert(not actor.visible and actor.defeat_opacity==0,"Complete map exit hides the whole figure before damage text finishes")
  actor.queue_free();await process_frame
 var actor=MapUnit.new();stage.add_child(actor);var unit=units[0].duplicate(true);unit.team="player";unit.acted=false;actor.configure(app.map_catalog,unit)
 var interrupted=actor.fade_defeat();interrupted.pause();interrupted.custom_step(.1);actor.free();await process_frame
 assert(not interrupted.is_valid(),"Scene teardown kills the bound exit tween")
 stage.queue_free();await process_frame
