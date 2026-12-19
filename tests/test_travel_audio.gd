extends SceneTree
const Audio=preload("res://scripts/travel_audio.gd")
const Imported=preload("res://scripts/imported_fighter.gd")
const Dust=preload("res://scripts/combat_dust.gd")
const SnowPrint=preload("res://scripts/snow_contact_print.gd")
const Ground=preload("res://scripts/map_ground.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Drills=preload("res://scripts/debug_experiments.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
var contacts=[]
var followed: Node3D
var dust_contacts=[]
var map_contacts=[]

class ContactProbe extends Node3D:
 signal travel_contact(index: int)
 var travel_direction=Vector3.RIGHT

 func ground_contact_position() -> Vector3:
  return global_position

func watch_map_dust(node):
 if not node is Dust:return
 await process_frame
 assert(node.scale.is_equal_approx(Vector3.ONE*.55))
 assert(node.puffs.all(func(puff):return puff.node.global_basis.get_scale().x<.16),"Map contacts stay smaller than combat accents")
 map_contacts.append({"point":node.global_position,"count":node.puffs.size(),"reference":weakref(node)})

func watch_dust(node):
 if not node is Dust:return
 await process_frame
 assert(node.puffs.size()==2 and node.material.albedo_color.a>0,"Muted infantry approach still creates visible ground accents")
 assert(absf(node.global_position.y)<.001,"Live contact effect starts on the arena floor")
 dust_contacts.append(weakref(node))

func verify_dust():
 var stage=Node3D.new();root.add_child(stage);stage.position=Vector3(35,.4,2);stage.rotation.y=.4
 var point=Vector3(36,.4,3);var retained=[]
 for surface in ["soft","hard","wood","snow"]:
  for mounted in [false,true]:
   for direction in [-1,1]:
    var forward=Vector3(direction,0,0)
    var dust=Dust.spawn(stage,point,forward,mounted,surface,1)
    if surface=="wood":
     assert(dust==null,"Wooden decks do not emit earth dust");continue
    dust.set_process(false);retained.append(weakref(dust))
    assert(dust.global_position.is_equal_approx(point) and dust.puffs.size()==(3 if mounted else 2))
    assert(dust.material.billboard_keep_scale and not dust.material.no_depth_test and dust.material.disable_fog,"Small dust billboards retain scale, scene occlusion and transparent fog edges")
    assert(dust.material.blend_mode==BaseMaterial3D.BLEND_MODE_MIX,"Dust is softly opaque rather than luminous")
    var initial=dust.material.albedo_color.a
    if surface=="snow":assert(dust.tint.b>dust.tint.r and dust.tint.b>.9)
    for step in range(6):
     dust.update_puffs(step/5.0)
     for puff in dust.puffs:
      var center=puff.node.position
      assert(center.y-puff.node.scale.y*.5>=0,"Entire upright puff stays above the contact plane")
      assert(center.y<.3 and center.length()<.4,"Brief contact accents stay below the knees")
      assert((dust.global_basis*puff.drift).dot(forward)<0,"Dust drifts opposite actual movement, including retreat")
      assert(puff.node.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
    assert(dust.material.albedo_color.a==0 and initial<.5,"Contact fade ends fully transparent")
    dust._process(Dust.LIFETIME+.01)
 await process_frame
 assert(retained.all(func(reference):return reference.get_ref()==null),"Every expired contact releases its meshes and material")
 var hidden=Dust.spawn(stage,point,Vector3.RIGHT,false,"soft",0);var reference=weakref(hidden)
 stage.hide();hidden._process(0);await process_frame
 assert(reference.get_ref()==null,"Hidden cinematic effects release immediately")
 stage.queue_free();await process_frame

func verify_snow_prints():
 var stage=Node3D.new();root.add_child(stage)
 stage.position=Vector3(35,.4,2);stage.rotation.y=.4
 var point=Vector3(37,.4,4)
 var boot=SnowPrint.new();boot.stamp(stage,point,Vector3.RIGHT,false,0)
 var hoof=SnowPrint.new();hoof.stamp(stage,point+Vector3.BACK,Vector3.LEFT,true,1)
 assert(boot.mesh==hoof.mesh and boot.material_override!=hoof.material_override)
 assert(not boot.material_override.get_shader_parameter("hoof") and hoof.material_override.get_shader_parameter("hoof"))
 assert(boot.global_position.is_equal_approx(point+Vector3.UP*.025))
 assert(boot.global_basis.z.normalized().dot(Vector3.RIGHT)>.98 and hoof.global_basis.z.normalized().is_equal_approx(Vector3.LEFT))
 boot._process(lerpf(SnowPrint.HOLD,SnowPrint.LIFETIME,.5))
 assert(is_equal_approx(boot.material_override.get_shader_parameter("coverage"),.5))
 assert(hoof.material_override.get_shader_parameter("coverage")==1.0)
 boot._process(SnowPrint.LIFETIME);assert(boot.is_queued_for_deletion())
 stage.hide();hoof._process(0.0);assert(hoof.is_queued_for_deletion())
 stage.queue_free();await process_frame

func _initialize():call_deferred("run")

func record_contact(family: String):
 contacts.append({"family":family,"position":followed.position})

func run():
 await verify_dust()
 var app=load("res://main.tscn").instantiate();app.settings_path="";app.save_path="/private/tmp/poem-travel-audio-test.json";root.add_child(app);await process_frame
 var sound=app.travel_audio;var clips=[]
 assert(sound.voices.size()==2 and sound.voices.all(func(voice):return voice not in app.sfx_players and voice!=app.interface_audio.player),"Travel owns independent voices")
 for family in sound.streams:
  var stream=sound.streams[family]
  assert(stream is AudioStreamWAV and stream.mix_rate==22050 and not stream.stereo and stream.loop_mode==AudioStreamWAV.LOOP_DISABLED)
  assert(stream.get_length()>=.099 and stream.get_length()<=.151 and stream.data not in clips,"Eight distinct brief contact cues")
  clips.append(stream.data)
 for theme in ["village","river","forest","abbey","road","harbor","mountain","aqueduct","observatory","furnace","castle","engine"]:
  for tile in [".","p","=","f","h","o","+"]:
   var expected="wood" if tile=="=" else "hard" if Ground.surface_for(tile,theme) in [1,3] else "soft"
   assert(Audio.surface_for(tile,theme)==expected,"Contact material follows the same chapter surface as the renderer")
 app.game.start_battle();app.make_map();app.show_battle();app.busy=true
 var unit=app.game.living("player")[0];followed=app.unit_nodes[unit.id]
 sound.step_played.connect(record_contact)
 app.pieces.child_entered_tree.connect(watch_map_dust)
 var path: Array=[]
 for destination in app.game.reachable(unit):
  var candidate=app.game.movement_path(unit,destination)
  if candidate.size()==5:path=candidate;break
 assert(path.size()==5,"Fixture has a legal four-tile route")
 var saved=app.game.save_data("battle").duplicate(true);var rng=app.game.rng.state;var score=app.score
 app.preview_route(path[-1]);assert(contacts.is_empty(),"Hovering a route never emits footsteps")
 await app.animate_map_move(unit,path);await process_frame
 assert(contacts.size()==3,"Four tile movements produce two walking contacts and a final planted step")
 for i in range(3):
  var point=path[[1,3,4][i]]
  assert(contacts[i].position==app.map_position(point),"Travel cue coincides with reaching the actual tile")
  assert(contacts[i].family=="foot_"+Audio.surface_for(app.game.terrain(point),app.game.info().environment))
 var expected_points=[]
 for index in [1,3,4]:
  if app.game.terrain(path[index])!="=":expected_points.append(app.map_position(path[index]))
 assert(map_contacts.map(func(contact):return contact.point)==expected_points and map_contacts.all(func(contact):return contact.count==2),"Actual infantry dust follows the same planted contacts as audio and stays on the tile surface")
 assert(followed.player.state=="idle" and app.moving_id=="")
 assert(sound.voices[0].pitch_scale!=sound.voices[1].pitch_scale,"Alternating feet use restrained pitch variation")
 var count=contacts.size()
 await app.animate_map_move(unit,[path[0]])
 assert(contacts.size()==count,"Stationary selection emits no movement cue")
 for surface in [".","p","="]:
  assert(sound.step(surface,"Rider",1))
  assert(contacts[-1].family=="hoof_"+Audio.surface_for(surface),"Mounted units use paired hoof contacts")
 app.preferences.values.effects=0;app.apply_audio_preferences()
 assert(sound.voices.all(func(voice):return voice.volume_db==-80) and not sound.step("=","Rider",2),"Effects mute also silences travel")
 var silent_count=contacts.size();map_contacts.clear()
 var rider=unit.duplicate(true);rider.job="Rider"
 await app.animate_map_move(rider,path);await process_frame
 assert(contacts.size()==silent_count and map_contacts.map(func(contact):return contact.point)==expected_points and map_contacts.all(func(contact):return contact.count==3),"Muted mounted movement retains its visible hoof contacts without audio or extra game actions")
 var dust_count=map_contacts.size()
 for y in app.game.board_size().y:
  for x in app.game.board_size().x:
   if app.game.terrain(Vector2i(x,y))=="=":app.map_step_feedback(rider,Vector2i(x,y),Vector2i.RIGHT,1)
 await process_frame;assert(map_contacts.size()==dust_count,"Wooden bridge contacts emit no earth dust")
 await create_timer(Dust.LIFETIME+.05).timeout
 assert(map_contacts.all(func(contact):return contact.reference.get_ref()==null),"Map contact accents release after their short fade")
 app.pieces.child_entered_tree.disconnect(watch_map_dust)
 app.preferences.values.effects=.5;app.apply_audio_preferences()
 assert(is_equal_approx(sound.volume,app.preferences.volume_db("effects")-7),"Travel stays seven dB below the effects setting")
 assert(app.game.save_data("battle")==saved and app.game.rng.state==rng and app.score==score,"Travel never changes campaign, RNG or synchronized score ownership")
 sound.step_played.disconnect(record_contact)
 app.preferences.values.effects=0;app.apply_audio_preferences();app.stage.child_entered_tree.connect(watch_dust)
 var dust_a=app.game.units[0];var dust_b=app.game.living("enemy")[0];dust_a.x=8;dust_a.y=4;dust_b.x=9;dust_b.y=4
 saved=app.game.save_data("battle").duplicate(true);rng=app.game.rng.state
 var previous_models=app.preferences.values.character_models
 var expected_contacts={"current":2,"revised":2}
 var revised_contacts=[]
 var watch_fighter=func(node):
  if node is Imported:
   node.travel_contact.connect(func(_index):revised_contacts.append(node.pose_name))
 app.stage.child_entered_tree.connect(watch_fighter)
 for models in expected_contacts:
  app.preferences.values.character_models=models
  dust_contacts.clear();revised_contacts.clear()
  await app.cinematic(dust_a,dust_b,[{"actor":dust_a.id,"target":dust_b.id,"damage":1,"remaining":19,"hit":true,"crit":false}],{dust_a.id:20,dust_b.id:20})
  assert(dust_contacts.size()==expected_contacts[models],"%s sword approach emits %d contacts (observed %d) while muted"%[models,expected_contacts[models],dust_contacts.size()])
  if models=="revised":assert(revised_contacts==["advance","approach_plant"],"Revised sword contacts include the final planted step")
  assert(dust_contacts.all(func(reference):return reference.get_ref()==null),"Every ground accent releases when the map returns")
  assert(app.game.save_data("battle")==saved and app.game.rng.state==rng,"Ground accents leave resolved simulation untouched")
 app.preferences.values.character_models=previous_models
 app.stage.child_entered_tree.disconnect(watch_fighter)
 app.stage.child_entered_tree.disconnect(watch_dust)
 app.preferences.values.effects=.5;app.apply_audio_preferences()
 app.game.chapter=5;app.game.start_battle();app.make_map();app.show_battle()
 var a=app.game.units[0];var b=app.game.living("enemy")[0]
 a.job="Rider";a.weapon="lance";a.item="iron_lance"
 var arena_cues=[];sound.step_played.connect(func(family):arena_cues.append(family))
 for course in [[Vector2i(8,4),Vector2i(9,4),"hoof_hard",1],[Vector2i(8,7),Vector2i(8,8),"hoof_wood",2]]:
  a.x=course[0].x;a.y=course[0].y;b.x=course[1].x;b.y=course[1].y
  app.refresh_pieces();arena_cues.clear()
  var map_sails=app.scenery.boat_sails(app.world)
  assert(map_sails.size()==3 and map_sails.has(Vector2(26.1,14.4)))
  for site in map_sails:map_sails[site].seek_phase(3.0+site.x)
  var entry={}
  var returned={"checked":false}
  var stage_entry=func():
   if app.world.visible:return
   var arena_sails=app.scenery.boat_sails(app.stage)
   assert(arena_sails.size()==course[3])
   for site in map_sails:entry[site]=map_sails[site].phase
   for site in arena_sails:
    assert(map_sails.has(site) and is_equal_approx(arena_sails[site].phase,entry[site]))
    assert(is_equal_approx(arena_sails[site].material.get_shader_parameter("phase"),entry[site]))
  var stage_return=func():
   if app.stage.visible or app.world.visible:return
   var arena_sails=app.scenery.boat_sails(app.stage)
   assert(arena_sails.size()==course[3] and entry.size()==map_sails.size())
   for site in map_sails:
    var expected=arena_sails[site].phase if arena_sails.has(site) else entry[site]
    assert(is_equal_approx(map_sails[site].phase,expected))
    assert(is_equal_approx(map_sails[site].material.get_shader_parameter("phase"),expected))
    if arena_sails.has(site):assert(expected>entry[site],"Each pictured sail advances before returning")
   returned.checked=true
  app.world.visibility_changed.connect(stage_entry)
  app.stage.visibility_changed.connect(stage_return)
  saved=app.game.save_data("battle").duplicate(true);rng=app.game.rng.state
  await app.cinematic(a,b,[{"actor":a.id,"target":b.id,"damage":1,"remaining":19,"hit":true,"crit":false}],{a.id:20,b.id:20})
  app.world.visibility_changed.disconnect(stage_entry);app.stage.visibility_changed.disconnect(stage_return)
  assert(returned.checked)
  assert(not arena_cues.is_empty() and arena_cues.all(func(family):return family==course[2]),"Actual mounted harbor approaches match paved and wooden floors")
  assert(app.game.save_data("battle")==saved and app.game.rng.state==rng,"Arena contacts do not change campaign outcomes")
 await verify_table_contacts(app)
 await verify_snow_contacts(app)
 await verify_cinderford_contacts(app)
 await verify_ink_contacts(app)
 await Shutdown.dispose(app);await process_frame
 print("PASS: eight original contacts, 84 matching terrain/chapter surfaces, real movement timing, planted final step, mounted map/harbor arena cues, grounded dust/wood suppression, muted visual contacts, isolated voices, volume/mute and unchanged simulation/score")
 print("PASS: Harbor matches the sail phases of each shown boat during quay and pier cutaways and retains omitted sails")
 quit()

func verify_ink_contacts(app):
 var edition=app.storybook_campaign()
 var game=Draft.Rules.new(edition.content);app.game=game;app.story=edition.story
 game.new_campaign();game.start_battle()
 var road=game.info().site_scenes.filter(func(site):return site.id=="upper_ink")[0]
 game.story_seen.append(game.site_scene_token(road))
 var tile=game.Winch.water_span(road)[0]
 assert(game.terrain(tile)=="=")
 app.make_map();app.show_battle()
 var saved=game.save_data("battle").duplicate(true)
 var pigment=app.scenery.Storybook.road_pigment(road)
 var foot=game.living("player")[0]
 var families: Array[String]=[]
 var record=func(family):families.append(family)
 app.travel_audio.step_played.connect(record)
 app.map_step_feedback(foot,tile,Vector2i.RIGHT,0)
 var first=app.pieces.get_node("InkFootfall")
 assert(first.material_override.get_shader_parameter("pigment")==pigment)
 assert(first.global_position.is_equal_approx(app.map_position(tile)+Vector3.UP*.064))
 assert(families==["foot_soft"] and is_equal_approx(first.scale.x,.74) and first.material_override.render_priority==2)
 var flying=foot.duplicate();flying.airborne=true
 app.map_step_feedback(flying,tile,Vector2i.RIGHT,0)
 assert(families.size()==1 and app.pieces.find_children("InkFootfall*","MeshInstance3D",false,false).size()==1)

 var center=Vector3(35,0,0)
 var context=app.scenery.combat_context(game,{"x":tile.x,"y":tile.y},{"x":14,"y":8})
 app.scenery.battle_landscape(app.stage,center,context)
 app.stage.show();app.skip_combat=false
 var fighter=ContactProbe.new();app.stage.add_child(fighter)
 app.bind_combat_steps(fighter,foot,context.terrain,context.environment)
 fighter.global_position=center
 fighter.travel_contact.emit(0)
 var second=app.stage.get_node("InkFootfall")
 assert(second.mesh==first.mesh and second.material_override.get_shader_parameter("pigment")==pigment)
 assert(second.global_position.is_equal_approx(center+Vector3.UP*.027) and families==["foot_soft","foot_soft"])
 fighter.global_position=center+Vector3.BACK*3.0
 fighter.travel_contact.emit(1)
 assert(app.stage.find_children("InkFootfall*","MeshInstance3D",false,false).size()==1)
 var timed=[weakref(first),weakref(second)]
 await create_timer(.48).timeout;await process_frame
 assert(timed.all(func(ripple):return ripple.get_ref()==null) and game.save_data("battle")==saved)
 app.travel_audio.step_played.disconnect(record)
 for node in app.stage.get_children():node.free()
 app.scenery.battle_landscape(app.stage,center,{"field_setting":"storybook","terrain":"."})
 assert(not app.stage.has_meta("arena_ink_road"))
 app.stage.hide()
 print("PASS: ink footsteps follow the painted pigment and lane, use soft contacts, and clear in both battle views")

func verify_cinderford_contacts(app):
 app.game=Draft.Rules.new()
 app.game.start_battle()
 for node in app.stage.get_children():node.free()
 var context=app.scenery.combat_context(app.game,{"x":8,"y":5},{"x":11,"y":5})
 var saved=app.game.save_data("battle").duplicate(true)
 var center=Vector3(35,0,0)
 app.scenery.battle_landscape(app.stage,center,context)
 app.stage.show()
 app.preferences.values.effects=.5;app.apply_audio_preferences()
 var families: Array[String]=[]
 var record=func(family):families.append(family)
 app.travel_audio.step_played.connect(record)
 var fighter=ContactProbe.new();app.stage.add_child(fighter)
 app.bind_combat_steps(fighter,app.game.living("player")[0],context.terrain,context.environment)
 var meadow=center
 var road=center+Vector3(0,0,-3)
 for point in [meadow,road]:
  fighter.global_position=point
  fighter.travel_contact.emit(families.size())
 assert(families==["foot_soft","foot_hard"])
 var accents=app.stage.get_children().filter(func(node):return node is Dust)
 assert(accents.map(func(node):return node.global_position)==[meadow,road])
 assert(accents[0].tint.a>accents[1].tint.a)
 assert(app.game.save_data("battle")==saved)
 app.travel_audio.step_played.disconnect(record)
 app.stage.hide()
 await process_frame
 print("PASS: Cinderford's rendered grass and cobbles choose different sounds and dust at the actual contact points")

func verify_table_contacts(app):
 var draft=Draft.new();draft.load_poem_template(true)
 var compiled=draft.compile()
 app.game=Draft.Rules.new(compiled.content);app.game.chapter=11;app.story=compiled.story
 app.game.deployed=["lyra","bram"]
 app.game.start_battle();app.make_map();app.show_battle()
 var rider=app.game.living("player").filter(func(unit):return unit.job=="Rider")[0]
 followed=app.unit_nodes[rider.id]
 assert(followed.on_war_table)
 var path: Array=[]
 for target in app.game.reachable(rider):
  var course=app.game.movement_path(rider,target)
  if course.size()==5 and [1,3,4].any(func(index):return app.game.terrain(course[index])!="="):
   path=course;break
 assert(path.size()==5)
 var saved=app.game.save_data("battle").duplicate(true)
 contacts.clear();map_contacts.clear()
 app.travel_audio.step_played.connect(record_contact)
 app.pieces.child_entered_tree.connect(watch_map_dust)
 await app.animate_map_move(rider,path);await process_frame
 assert(contacts.map(func(entry):return entry.family)==["foot_wood","foot_wood","foot_wood"])
 for index in 3:assert(contacts[index].position==app.map_position(path[[1,3,4][index]]))
 assert(map_contacts.is_empty() and app.game.save_data("battle")==saved)
 app.travel_audio.step_played.disconnect(record_contact)
 app.pieces.child_entered_tree.disconnect(watch_map_dust)
 print("PASS: tabletop regiments make wooden contacts at real arrival tiles, without hoof cues or ground dust")

func verify_snow_contacts(app):
 await verify_snow_prints()
 var edition=app.roads_between_campaign()
 var game=Draft.Rules.new(edition.content);app.game=game;app.story=edition.story
 assert(Drills.start(game,"windscar_snow",40041))
 app.make_map();app.show_battle();app.busy=true
 var rider=game.at(Vector2i(6,5))
 var drifts=[Vector2i(6,5),Vector2i(6,4),Vector2i(6,3)]
 assert(game.movement_path(rider,drifts.back())==drifts)
 var affected=[]
 var listener=func(family):affected.append(family)
 app.travel_audio.step_played.connect(listener)
 var saved=game.save_data("battle").duplicate(true)
 await app.animate_map_move(rider,drifts)
 assert(affected==["hoof_snow","hoof_snow"])
 assert(game.save_data("battle")==saved)
 var flying=rider.duplicate(true);flying.airborne=true
 assert(not app.snow_contact(flying,drifts[1]))
 var lyra=game.at(Vector2i(8,2));var enemy=game.at(Vector2i(9,2))
 var impressions=[]
 var watch_impressions=func(node):
  if node is SnowPrint:impressions.append(weakref(node))
 app.stage.child_entered_tree.connect(watch_impressions)
 affected.clear()
 await app.cinematic(lyra,enemy,[{"actor":lyra.id,"target":enemy.id,"damage":5,"remaining":29,"hit":true,"crit":false}],{lyra.id:27,enemy.id:34})
 assert(not affected.is_empty() and affected.all(func(family):return family=="foot_snow"))
 assert(impressions.size()==affected.size(),"Each arena step in snow stamps the grounded contact")
 await process_frame
 assert(impressions.all(func(mark):return mark.get_ref()==null),"Arena teardown releases the snow prints")
 app.stage.child_entered_tree.disconnect(watch_impressions)
 assert(game.save_data("battle")==saved and not app.stage.visible)
 affected.clear();game.turn=5
 app.map_step_feedback(rider,drifts[1],Vector2i.UP,0)
 assert(affected==["hoof_"+Audio.surface_for(game.terrain(drifts[1]),"mountain")])
 assert(Audio.surface_for("=","mountain",true)=="wood")
 app.travel_audio.step_played.disconnect(listener)
 print("PASS: snow contacts use the occupied tile, leave correctly oriented boot and hoof impressions during arena combat, clean up on return, and thaw back to ordinary contacts")
