extends SceneTree
const Field=preload("res://scripts/field_audio.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Architecture=preload("res://scripts/architecture.gd")
const ReedTollhouse=preload("res://scripts/reed_tollhouse.gd")
const HarborNet=preload("res://scripts/harbor_net.gd")
const GreywoodShelter=preload("res://scripts/greywood_shelter.gd")
const CinderfordMarket=preload("res://scripts/cinderford_market.gd")
const KingsroadHoist=preload("res://scripts/kingsroad_hoist.gd")
const Shutdown=preload("helpers/game_shutdown.gd")

func _initialize():call_deferred("run")

func settle(field):
 var deadline=Time.get_ticks_msec()+2500
 while field.fade and field.fade.is_running() and Time.get_ticks_msec()<deadline:
  await process_frame
 assert(not field.fade or not field.fade.is_running(),"The ambience ramp settled within its bounded time")

func verify_voice(field,theme: String):
 var stream=field.player.stream
 assert(field.player.playing and field.playing_theme==theme and stream is AudioStreamWAV)
 assert(stream.format==AudioStreamWAV.FORMAT_16_BITS and stream.stereo and stream.mix_rate==22050)
 assert(stream.data.size()==Field.LOOP_FRAMES*4 and stream.loop_mode==AudioStreamWAV.LOOP_FORWARD)
 assert(stream.loop_begin==0 and stream.loop_end==Field.LOOP_FRAMES and is_equal_approx(stream.get_length(),8))
 assert(field.get_child_count()==1)

func run():
 var field=Field.new();root.add_child(field)
 field.select("river")
 await settle(field)
 verify_voice(field,"river")
 assert(is_equal_approx(field.player.volume_db,-26))
 var river_track=field.player.stream
 var river_decoder=field.player.get_stream_playback()
 assert(river_decoder!=null)
 field.select("river")
 assert(field.player.stream==river_track and field.player.get_stream_playback()==river_decoder)
 field.select("forest")
 await process_frame
 field.select("river")
 await settle(field)
 assert(field.player.stream==river_track and field.player.get_stream_playback()==river_decoder,"Returning during a fade retains the live decoder")
 field.select("harbor")
 await settle(field)
 verify_voice(field,"harbor")
 assert(field.player.stream!=river_track and is_equal_approx(field.player.volume_db,-26))
 field.set_volume(-80)
 assert(not field.player.playing and field.player.stream==null)
 field.select("forest")
 assert(not field.player.playing)
 field.set_volume(-18)
 await settle(field)
 verify_voice(field,"forest")
 assert(is_equal_approx(field.player.volume_db,-32))
 field.select("menu")
 await settle(field)
 assert(field.playing_theme.is_empty() and field.player.stream==null and not field.player.playing)
 field.queue_free();await process_frame

 var viewport=SubViewport.new()
 viewport.size=Vector2i(1280,720);viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED
 root.add_child(viewport)
 var app=load("res://main.tscn").instantiate()
 app.settings_path="";app.save_path="/private/tmp/poem-field-audio-%d.json"%Time.get_ticks_usec()
 viewport.add_child(app);await process_frame
 assert(not app.field_audio.player.playing,"Title has no battlefield audio")
 var active_decoder: AudioStreamPlayback
 var locations=[
  Vector2i(8,4),Vector2i(11,3),Vector2i(4,4),Vector2i(3,4),
  Vector2i(8,3),Vector2i(5,4),Vector2i(3,4),Vector2i(3,4),
  Vector2i(4,2),Vector2i(3,4),Vector2i(3,4),Vector2i(10,4),
 ]
 var themes=app.game.content.chapters.map(func(chapter):return chapter.environment)
 assert(locations.size()==themes.size() and themes.all(func(theme):return Field.TRACKS.has(theme)))
 for chapter in locations.size():
  active_decoder=await verify_combat_voice(app,chapter,themes[chapter],locations[chapter])
 app.preferences.values.music=0
 app.apply_audio_preferences()
 assert(app.field_audio.player.get_stream_playback()==active_decoder)
 app.preferences.values.effects=0
 app.apply_audio_preferences()
 assert(not app.field_audio.player.playing and app.field_audio.player.stream==null)
 app.preferences.values.effects=1
 app.apply_audio_preferences()
 await settle(app.field_audio)
 verify_voice(app.field_audio,"engine")
 await verify_war_table_ambience(app)
 var tome=app.storybook_campaign()
 app.game=Draft.Rules.new(tome.content);app.story=tome.story
 Draft.prepare_playtest(app.game,tome.settings,0,2817,0)
 app.selected=null;app.target=null;app.origin=null
 await verify_combat_voice(app,0,"folio",Vector2i(12,8))
 await verify_weather_ambience(app)
 app.show_camp()
 await settle(app.field_audio)
 assert(not app.field_audio.player.playing and app.field_audio.player.stream==null)
 await Shutdown.dispose(app)
 viewport.queue_free();await process_frame
 print("PASS: battlefield, war-table and folio loops, bounded one-voice fades, rapid retargeting and mute, combat and tactical menu continuity, score and save isolation")
 quit()

func verify_weather_ambience(app):
 var edition=app.roads_between_campaign()
 app.game=Draft.Rules.new(edition.content);app.story=edition.story
 app.game.trials.flags.forecast_snow=true
 var decoder=await verify_combat_voice(app,6,"snow",Vector2i(8,2),3)
 app.present_phase_scenes()
 await process_frame
 assert(app.screen=="dialogue" and app.field_audio.requested_theme=="snow")
 assert(app.field_audio.player.get_stream_playback()==decoder)
 app.finish_dialogue()
 await process_frame
 assert(app.screen=="battle" and app.field_audio.player.get_stream_playback()==decoder)
 app.game.turn=5;app.show_battle()
 await settle(app.field_audio)
 verify_voice(app.field_audio,"mountain")

 app.game.trials.flags.forecast_rain=true
 await verify_combat_voice(app,2,"rain",Vector2i(4,4),2)
 app.game.trials.flags.forecast_rain=false;app.show_battle()
 await settle(app.field_audio)
 verify_voice(app.field_audio,"forest")
 print("PASS: weather follows the schedule, stays through combat and snow dialogue, and returns to the terrain loop")

func verify_war_table_ambience(app):
 var draft=Draft.new();draft.load_poem_template(true)
 var compiled=draft.compile()
 app.game=Draft.Rules.new(compiled.content);app.game.chapter=11;app.story=compiled.story
 app.game.start_battle()
 app.selected=null;app.target=null;app.origin=null
 var ally=app.game.living("player")[0]
 var foe=app.game.living("enemy")[1]
 ally.x=5;ally.y=9;foe.x=6;foe.y=9
 app.preferences.values.music=.62
 app.apply_audio_preferences()
 app.make_map();app.show_battle()
 await settle(app.field_audio)
 verify_voice(app.field_audio,"valley-table")
 var room=app.field_audio.player.stream
 var score=app.score
 app.music.play();await process_frame
 var score_voice=app.music.get_stream_playback()
 var events=app.game.combat(ally,foe)
 assert(not events.is_empty())
 var frozen=app.game.save_data("battle").duplicate(true)
 app.busy=true
 var paper=app.sfx_streams["valley-approach"]
 assert(paper is AudioStreamWAV and is_equal_approx(paper.get_length(),.42))
 assert(paper.data!=app.sfx_streams.approach.data and paper.data!=app.sfx_streams["valley-unroll"].data)
 app.cinematic(ally,foe,events)
 assert(app.sfx_players.any(func(player):return player.playing and player.stream==paper))
 for _frame in 180:
  if app.stage.visible:break
  await process_frame
 assert(app.stage.visible and app.stage.get_meta("environment")=="river")
 assert(app.field_audio.requested_theme=="river")
 await settle(app.field_audio)
 verify_voice(app.field_audio,"river")
 assert(app.field_audio.player.stream.data!=room.data and app.stage.visible)
 app.ui.get_node("CombatPlayback").request_skip()
 for _frame in 180:
  if not app.ui.has_node("CombatPlayback"):break
  await process_frame
 assert(app.world.visible and not app.stage.visible)
 await settle(app.field_audio)
 verify_voice(app.field_audio,"valley-table")
 assert(app.field_audio.player.stream.data==room.data)
 assert(app.score==score and app.music.get_stream_playback()==score_voice)
 var map_decoder=app.field_audio.player.get_stream_playback()
 app.cinematic(ally,foe,events)
 assert(not app.stage.visible)
 assert(app.sfx_players.any(func(player):return player.playing and player.stream==paper))
 app.ui.get_node("CombatPlayback").request_skip()
 for _frame in 180:
  if not app.ui.has_node("CombatPlayback"):break
  await process_frame
 assert(not app.stage.visible and app.world.visible)
 assert(app.field_audio.player.get_stream_playback()==map_decoder and app.music.get_stream_playback()==score_voice)
 assert(app.game.save_data("battle")==frozen)
 app.busy=false
 print("PASS: the paper sweep starts with both full and skipped war-table combat approaches")
 print("PASS: war-table room tone fades to the actual river arena and back; skipping before the arena preserves both playheads")

func verify_combat_voice(app,chapter: int,theme: String,point: Vector2i,turn=1) -> AudioStreamPlayback:
 app.game.chapter=chapter
 app.game.start_battle()
 app.game.turn=turn
 var ally=app.game.living("player")[0]
 var foe=app.game.living("enemy")[1]
 assert(app.game.terrain(point) not in ["#","~"] and app.game.terrain(point+Vector2i.RIGHT) not in ["#","~"])
 ally.x=point.x;ally.y=point.y;foe.x=point.x+1;foe.y=point.y
 app.make_map();app.show_battle()
 await settle(app.field_audio)
 verify_voice(app.field_audio,theme)
 var score=app.score
 app.music.play();await process_frame
 var music_decoder=app.music.get_stream_playback()
 assert(music_decoder!=null)
 var ambience=app.field_audio.player.stream
 var decoder=app.field_audio.player.get_stream_playback()
 var events=app.game.combat(ally,foe)
 assert(not events.is_empty())
 var frozen=app.game.save_data("battle").duplicate(true)
 app.busy=true
 app.cinematic(ally,foe,events)
 var approach=app.sfx_streams["folio-fold"] if theme=="folio" else app.sfx_streams.approach
 assert(app.sfx_players.any(func(player):return player.playing and player.stream==approach))
 if theme=="folio":
  assert(approach.stereo and approach.get_length()<app.CombatTransition.APPROACH_SECONDS)
 for frame in range(180):
  if app.stage.visible:break
  await process_frame
 assert(app.stage.visible and app.field_audio.player.stream==ambience and app.field_audio.player.get_stream_playback()==decoder)
 if theme=="village":
  verify_prop_batches(app,"CinderfordMarketStall",CinderfordMarket.canvas_mesh(),CinderfordMarket.paint(true))
 if theme=="river":
  var roof_transform=Transform3D(Basis.from_scale(ReedTollhouse.ROOF_SCALE),ReedTollhouse.ROOF_OFFSET)
  verify_prop_batches(app,"ReedTollhouse",Architecture.roof(),Architecture.material(),roof_transform)
 if theme=="forest":
  verify_prop_batches(app,"GreywoodShelter",GreywoodShelter.canvas_shape(),GreywoodShelter.paint())
 if theme=="harbor":
  verify_prop_batches(app,"HarborNetRack",HarborNet.shape(),HarborNet.material())
 if theme=="road":
  var canal_material=app.scenery.water_material("road")
  assert(app.stage.get_children().any(func(node):return node is MeshInstance3D and node.material_override==canal_material),
   "The Kingsroad decoder persists in the actual canal backdrop")
  var brass=app.scenery.material(KingsroadHoist.BRASS)
  var ring=KingsroadHoist.ring_shape()
  var wheel=Transform3D(Basis(Vector3.BACK,PI*.5)*Basis.from_scale(Vector3(.295,.105,.295)),Vector3(-.224,1.255,.040))
  var eye=Transform3D(Basis(Vector3.RIGHT,PI*.5)*Basis.from_scale(Vector3(.079,.055,.107)),KingsroadHoist.BOOM_TIP-Vector3.UP*1.030)
  for fixture in [wheel,eye]:verify_prop_batches(app,"KingsroadCargoHoist",ring,brass,fixture)
 app.ui.get_node("CombatPlayback").request_skip()
 for frame in range(180):
  if not app.ui.has_node("CombatPlayback"):break
  await process_frame
 assert(app.world.visible and not app.stage.visible and not app.ui.has_node("CombatPlayback"))
 assert(app.field_audio.player.get_stream_playback()==decoder and app.score==score and app.music.get_stream_playback()==music_decoder)
 assert(app.game.save_data("battle")==frozen,"Field playback cannot change a resolved action")
 app.busy=false
 var ready=app.game.living("player").filter(func(unit):return app.game.can_act(unit))
 assert(not ready.is_empty())
 var previous_selection=app.selected
 app.selected=ready[0]
 for menu in ["triage","tile_units"]:
  if menu=="triage":app.show_triage()
  else:app.show_tile_units(app.game.pos(app.selected))
  assert(app.screen==menu)
  await create_timer(Field.FADE_SECONDS+.05).timeout
  assert(app.field_audio.requested_theme==theme and app.field_audio.player.stream==ambience)
  assert(app.field_audio.player.get_stream_playback()==decoder and app.music.get_stream_playback()==music_decoder)
  app.show_battle()
  assert(app.field_audio.player.get_stream_playback()==decoder and app.game.save_data("battle")==frozen)
 app.selected=previous_selection
 app.update_side();app.highlight()
 return decoder

func verify_prop_batches(app,name: String,shape: Mesh,material: Material,placement=Transform3D.IDENTITY):
 for landscape in [app.world,app.stage]:
  var prop=landscape.find_child(name,true,false)
  assert(prop!=null)
  var batches=landscape.get_children().filter(func(node):
   return node is MeshInstance3D and node.material_override==material)
  var vertices=[]
  for batch in batches:
   for surface in batch.mesh.get_surface_count():
    for vertex in batch.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]:
     vertices.append(batch.global_transform*vertex)
  var pose=prop.global_transform*placement
  for point in shape.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
   var expected=pose*point
   assert(vertices.any(func(vertex):return vertex.is_equal_approx(expected)),
    "A live cut retains the exact prop mesh when its material batch also contains scenery")
