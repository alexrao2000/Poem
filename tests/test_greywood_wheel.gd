extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Scenery=preload("res://scripts/scenery.gd")
const Commanders=preload("res://scripts/commanders.gd")

func _initialize():call_deferred("run")

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty())
 var edition=draft.compile()
 var stock_story=JSON.parse_string(FileAccess.get_file_as_string("res://data/story.json"))
 verify_lantern_story(Rules.new(),stock_story)
 verify_lantern_story(Rules.new(edition.content),edition.story)
 var game=Rules.new(edition.content)
 game.chapter=2;game.start_battle()
 assert(game.board_size()==Vector2i(30,22) and game.objective_position()==Vector2i(3,4))
 assert(game.info().objective=="survive" and game.info().turn_limit==6)
 assert(game.Civilians.active(game).is_empty() and game.enemy_waves.size()==2)
 var wave=game.enemy_waves[0]
 assert(wave.turn==2 and wave.phase=="enemy" and wave.unit.name=="Lantern patrol")
 game.begin_enemy_phase()
 assert(game.enemy_waves.size()==2)
 game.next_player_turn();game.begin_enemy_phase()
 var patrol=game.living("enemy").filter(func(unit):return unit.name=="Lantern patrol")
 assert(patrol.size()==1 and game.pos(patrol[0])==Vector2i(6,12))

 assert(Debug.start(game,"greywood_wheel",Rules.DEFAULT_COMBAT_SEED))
 assert(game.Civilians.active(game).size()==1 and game.valid_save(game.save_data("battle")))
 var site=game.Civilians.active(game)[0]
 var goal=game.Civilians.point(site.escort.shelter)
 var original=game.save_data("battle").duplicate(true)
 var rng=game.rng.state
 assert(game.Civilians.position(game,site)==Vector2i(3,10) and goal==Vector2i(2,10))
 var oren=game.living("player").filter(func(unit):return unit.id=="oren")[0]
 assert(not game.Civilians.near(game,"player",game.Civilians.position(game,site)))
 assert(game.move_unit(oren,goal))
 game.begin_enemy_phase()
 var safe=game.Civilians.advance(game)
 assert(safe.size()==1 and safe[0].status=="safe" and safe[0].to==goal)
 var delivered=game.site_scene_token(site)
 assert(delivered in game.story_seen and game.Civilians.active(game).is_empty())
 assert(game.Outcomes.lines(edition.story,2,"closing",game.story_seen)[-1].speaker=="bram")
 assert(game.rng.state==rng)
 var portable=Rules.new(edition.content)
 assert(portable.import_code(game.export_code("battle"))=="battle")
 assert(delivered in portable.story_seen and portable.Civilians.active(portable).is_empty())
 var scenery=Scenery.new();scenery.batching_enabled=false
 var field=Node3D.new();root.add_child(field);scenery.landscape(field,game)
 var shelters=field.find_children("GreywoodShelter*","Node3D",true,false)
 assert(shelters.size()==2)
 assert(shelters.any(func(shelter):return Vector2(shelter.position.x,shelter.position.z).distance_to(Vector2(goal))<1))
 verify_woodland_creek(game,field)

 assert(game.restore_save(original)=="battle")
 game.begin_enemy_phase()
 var detained=game.Civilians.advance(game)
 assert(detained.size()==1 and detained[0].status=="taken" and detained[0].from==detained[0].to)
 assert(game.Civilians.taken(2,site.id) in game.story_seen and delivered not in game.story_seen)
 assert(game.Outcomes.lines(edition.story,2,"closing",game.story_seen)[-1].speaker=="lyra")
 assert(not game.Outcomes.lines(edition.story,2,"closing",game.story_seen).any(func(line):return "Eda’s wheel" in line.text))
 assert(game.restore_save(original)=="battle")
 game.trials.flags.civilians=false
 assert(game.Civilians.advance(game).is_empty())
 field.queue_free();await process_frame
 print("PASS: expanded Greywood, southern patrol enters on turn two, two shelters, escort protected or detained, saved outcome and distinct closing scenes")
 verify_charcoal_guard(edition)
 verify_lamp(draft,edition)
 verify_fog_rim(edition.content)
 await verify_old_escort()
 quit()

func verify_charcoal_guard(edition: Dictionary):
 for harder in [false,true]:
  var game=Rules.new(edition.content);game.chapter=2
  game.trials.flags.hard_campaign=harder;game.trials.flags.civilians=true;game.start_battle()
  var site=game.Civilians.active(game)[0]
  var guard=game.Civilians.shelter_guard(game,site)
  assert((guard!=null)==harder and game.enemy_waves.size()==(3 if harder else 2))
  if harder:
   assert(guard.name=="Charcoal guard" and guard.ai=="guard" and game.pos(guard)==Vector2i(2,10))
   assert(site.escort.approach_occupied_shelter)
   var goal=game.Civilians.destination(game,site)
   for step in range(5):
    var from=game.Civilians.position(game,site)
    var next=game.Civilians.next_tile(game,site)
    assert(next!=from and next!=goal,"The occupied shelter must not halt the escort before the final step")
    game.civilian_tiles[site.id]=[next.x,next.y]
   var at_door=game.Civilians.position(game,site)
   assert(absi(at_door.x-goal.x)+absi(at_door.y-goal.y)==1 and game.Civilians.next_tile(game,site)==at_door)
   guard.hp=0
   assert(game.Civilians.next_tile(game,site)==goal,"Clearing the shelter allows Eda to arrive on the sixth phase")
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"greywood_charcoal_guard",Rules.DEFAULT_COMBAT_SEED))
 var site=game.Civilians.active(game)[0]
 var guard=game.Civilians.shelter_guard(game,site);var tarin=game.at(Vector2i(3,9));var goal=game.Civilians.destination(game,site)
 var original=game.save_data("battle").duplicate(true)
 assert(game.Fog.known(game,goal) and guard!=null and game.Civilians.step_preview(game,site).is_empty())
 assert(game.Civilians.shelter_guard(game,site,{})==null,"A hidden shelter guard stays concealed")
 assert(game.Civilians.near(game,"player",game.Civilians.position(game,site)))
 game.begin_enemy_phase()
 var waited=game.Civilians.advance(game)[0]
 assert(waited.status=="waiting" and waited.from==waited.to and game.Civilians.shelter_guard(game,site)==guard)
 assert(waited.notice.contains("Charcoal guard holds the shelter"))
 assert(game.restore_save(original)=="battle")
 site=game.Civilians.active(game)[0];guard=game.Civilians.shelter_guard(game,site);tarin=game.at(Vector2i(3,9))
 assert(game.can_attack(tarin,guard) and game.forecast(tarin,guard).damage>=guard.hp and not game.forecast(tarin,guard).counter)
 var events=game.combat(tarin,guard)
 assert(not events.is_empty() and guard.hp==0,"The staged ordinary attack opens the shelter")
 assert(game.Civilians.shelter_guard(game,site)==null and game.Civilians.step_preview(game,site)==[Vector2i(3,10),goal])
 game.begin_enemy_phase()
 var safe=game.Civilians.advance(game)[0]
 assert(safe.status=="safe" and safe.to==goal and game.site_scene_token(site) in game.story_seen)
 assert(game.Outcomes.lines(edition.story,2,"closing",game.story_seen)[-1].speaker=="bram")
 assert(game.valid_save(game.save_data("battle")))
 print("PASS: the Hard charcoal shelter is blocked by an actual guard; a protected escort waits, defeats the guard, and reaches shelter with the existing story outcome")

func verify_lantern_story(game,story: Dictionary):
 game.chapter=1
 game.deployed=["lyra","mara","tarin"]
 game.start_battle()
 var before=game.Outcomes.lines(story,2,"opening",game.story_seen)
 var mara=game.living("player").filter(func(unit):return unit.id=="mara")[0]
 var renn=game.living("enemy").filter(func(unit):return unit.boss)[0]
 assert(Commanders.take_exchange(game,"commander",mara,renn).lines.size()==2)
 var brought_forward=game.Outcomes.lines(story,2,"opening",game.story_seen)
 assert(brought_forward.size()==before.size()+1 and brought_forward[-1].speaker=="nell")
 assert(brought_forward[-1].text.contains("family boats") and brought_forward[-1].when_absent[0].speaker=="lyra")
 game.chapter=2
 game.deployed=["lyra","nell","bram"]
 game.start_battle()
 var cale=game.living("enemy").filter(func(unit):return unit.boss)[0]
 var bram=game.living("player").filter(func(unit):return unit.id=="bram")[0]
 var nell=game.living("player").filter(func(unit):return unit.id=="nell")[0]
 var closing=game.Outcomes.lines(story,2,"closing",game.story_seen)
 var wagon=Commanders.take_exchange(game,"commander",cale,bram).lines
 assert(wagon[0].unit.id=="bram" and wagon[1].line.contains("the patrol"))
 assert(game.Outcomes.lines(story,2,"closing",game.story_seen)==closing)
 var lantern=Commanders.take_exchange(game,"commander",nell,cale).lines
 assert(lantern[0].unit.id=="nell" and lantern[1].line.contains("following is yours"))
 assert(game.restore_save(game.save_data("battle"))=="battle")
 var afterwards=game.Outcomes.lines(story,2,"closing",game.story_seen)
 assert(afterwards.size()==closing.size()+1 and afterwards[-1].speaker=="nell")
 assert(afterwards[-1].text.contains("where the ruts stop") and afterwards[-1].when_absent[0].speaker=="lyra")
 print("PASS: the toll list reaches Greywood, both personal encounters work, and Nell’s closing decision survives a save")

func verify_woodland_creek(game,field: Node3D):
 var river=Scenery.RiverBank
 var reaches=field.find_children("WoodlandCreekReach*","MeshInstance3D",false,false)
 var banks=field.find_children("WoodlandCreekBank*","MeshInstance3D",false,false)
 assert(reaches.size()==2 and banks.size()==4)
 var outlets=river.outlets(game)
 for index in reaches.size():
  var reach=reaches[index]
  var origin=reach.position
  var direction=-1 if origin.z<0 else 1
  var row=0 if direction<0 else game.board_size().y-1
  var channel=river.edge_channels(game,row)[0]
  assert(is_equal_approx(origin.z,row+direction*.5) and reach.material_override==field.get_node("MapWater").material_override)
  var points=reach.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
  var seam=Array(points).filter(func(point):return is_zero_approx(point.z))
  assert(seam.size()==2)
  assert(is_equal_approx(minf(seam[0].x,seam[1].x)+origin.x,channel.x-.5))
  assert(is_equal_approx(maxf(seam[0].x,seam[1].x)+origin.x,channel.x+channel.y-.5))
  var section=river.outlet_section(5.0,channel.y*.5,direction)
  assert(not river.clear_of_outlets(outlets,origin+Vector3(section.x,0,direction*5.0)))
 print("PASS: Greywood’s two stream outlets meet the full width and water material of the playable creek")

func verify_fog_rim(content: Dictionary):
 var game=Rules.new(content);game.chapter=2;game.trials.flags.fog=true;game.start_battle()
 var bounds=game.board_size()
 var markers=Node3D.new();root.add_child(markers)
 var height=func(tile):return Scenery.MapSurface.height_at(game,tile)
 var opening=game.save_data("battle").duplicate(true)
 var sight=game.Fog.sight(game)
 var unseen_corner=Vector2i(bounds.x-1,bounds.y-1)
 assert(not sight.has(unseen_corner))
 game.Fog.draw(markers,game,height)
 var rim=markers.get_node("UnscoutedRim")
 var paint: ShaderMaterial=rim.material_override
 var mask: Image=paint.get_shader_parameter("edge_sight").get_image()
 assert(mask.get_size()==bounds and is_equal_approx(mask.get_pixelv(unseen_corner).r,178.0/255.0))
 assert(mask.get_pixel(1,1).r==0.0 and game.save_data("battle")==opening)
 var shown=sight.duplicate();shown[unseen_corner]=true
 game.Fog.draw(markers,game,height,null,shown)
 paint=markers.get_node("UnscoutedRim").material_override
 mask=paint.get_shader_parameter("edge_sight").get_image()
 assert(mask.get_pixelv(unseen_corner).r==0.0 and game.Fog.sight(game)==sight)
 var border={}
 for x in bounds.x:
  border[Vector2i(x,0)]=true;border[Vector2i(x,bounds.y-1)]=true
 for y in bounds.y:
  border[Vector2i(0,y)]=true;border[Vector2i(bounds.x-1,y)]=true
 game.Fog.draw(markers,game,height,null,border)
 assert(markers.has_node("UnscoutedGround") and not markers.has_node("UnscoutedRim"))
 game.trials.flags.fog=false
 game.Fog.draw(markers,game,height)
 assert(markers.get_child_count()==0)
 for setting in ["storybook","night_beacon","lantern_quay","print_room"]:
  assert(not game.Fog.uses_fog_rim({"field_setting":setting,"environment":"forest"}))
 assert(not game.Fog.uses_fog_rim({"environment":"furnace"}))
 markers.free()
 print("PASS: the fog rim follows unseen edge tiles, leaves interior sight and saved state intact, and clears with sight or Fog off")

func verify_lamp(draft,edition: Dictionary):
 var game=Rules.new(edition.content);game.chapter=2;game.deployed=["lyra","oren","bram","sera"]
 game.start_battle()
 var bram=game.living("player").filter(func(unit):return unit.id=="bram")[0]
 var lamp=Scenery.GreywoodShelter.lamp_site(game.info())
 var point=Vector2i(lamp.position[0],lamp.position[1]);var east=Vector2i(26,8)
 assert(game.reachable(bram,game.occupied_tiles(),bram.move*5).has(point),"The mounted unit can reach the lamp before phase five")
 for crossed_row in [8,15]:
  var blocks=game.occupied_tiles()
  for tile in [Vector2i(23,8),Vector2i(24,15)]:
   if tile.y!=crossed_row:blocks[tile]={"team":"enemy"}
  assert(game.reachable(bram,blocks,55).has(east),"Each bridge supports a separate path to the east bank")

 assert(Debug.start(game,"greywood_kiln_lamp",564833) and game.turn==5)
 var before=game.save_data("battle").duplicate(true)
 var watch=game.at(Vector2i(27,8));var ivo=game.at(Vector2i(20,8));var sera=game.at(Vector2i(22,9))
 assert(game.living("enemy").any(func(unit):return unit.name=="Kilnbank rider"))
 assert(not game.Fog.known(game,game.pos(watch)))
 assert(game.move_unit(ivo,point) and game.wait_unit(ivo))
 var effects=game.complete_site_scene(lamp)
 assert(effects.lit and effects.intercepted=="Kiln relief" and game.Fog.known(game,game.pos(watch)))
 assert(game.move_unit(sera,Vector2i(24,8)) and game.distance(sera,watch)==3)
 assert(game.can_attack(sera,watch) and game.in_weapon_range(watch,3))
 var scenery=Scenery.new();scenery.batching_enabled=false
 var field=Node3D.new();root.add_child(field);scenery.landscape(field,game)
 var visible_lamp=field.get_node("KilnLampShelter/SignalLamp")
 var shelter=Scenery.GreywoodShelter
 assert(is_equal_approx(visible_lamp.position.y,shelter.LAMP_LEDGE))
 var kiln=field.get_node("KilnLampShelter")
 assert(kiln.has_node("KilnOrder/OrderSlate") and kiln.has_node("KilnOrder/Paperweight"))
 assert(kiln.has_node("SlateCanopy") and kiln.find_children("LampLedge*","MeshInstance3D",false,false).size()==2)
 var context=scenery.combat_context(game,sera,watch)
 assert(context.greywood_creek and context.greywood_lamp.lowered and context.greywood_horizon)
 assert(context.lighting==scenery.GreywoodShelter.RAIN_LIGHT)
 game.info().lighting={"sun":"d4c8ac"}
 var authored=scenery.combat_context(game,sera,watch,-1.0)
 assert(authored.greywood_horizon and authored.lighting.sun=="d4c8ac" and authored.lighting.haze==context.lighting.haze)
 game.info().erase("lighting")
 var crossing=Scenery.GreywoodCrossing
 context.greywood_crossing.feet=Vector2(-4.47,4.47)
 var span=crossing.layout(context.greywood_crossing,context.greywood_crossing.feet)
 assert(is_equal_approx(span.x,-4.47) and not crossing.is_dry(span,Vector2(-4.47,0)))
 assert(crossing.is_dry(span,Vector2(4.47,0)))
 assert(is_equal_approx(crossing.layout(authored.greywood_crossing,Vector2(4.47,-4.47)).x,4.47))
 var shared=crossing.layout({"attacker":true,"defender":true},Vector2(-1.6,1.6))
 assert(shared.x==0 and shared.y>1.6)
 var arena=Node3D.new();root.add_child(arena);scenery.battle_landscape(arena,Vector3.ZERO,context)
 assert(arena.has_node("ArenaDeck") and arena.has_node("GreywoodCreek") and arena.has_node("KilnLampShelter"))
 assert(arena.find_children("GreywoodCreekBank*","MeshInstance3D",false,false).size()==2)
 var boards=arena.find_children("ArenaDeck*","MeshInstance3D",false,false)
 var deck: Rect2=arena.get_meta("greywood_deck")
 assert(boards.size()>8 and boards.all(func(board):return deck.has_point(Vector2(board.position.x,board.position.z)) and board.position.y<0))
 assert(deck.has_point(Vector2(-4.47,0)) and not deck.has_point(Vector2(4.47,0)))
 var water=arena.get_node("GreywoodCreek")
 var vertices=water.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
 assert(vertices.has(Vector3(span.x,0,0)+Vector3(span.y+.14,crossing.WATER_LEVEL,0)))
 var lamp_shelter=arena.get_node("KilnLampShelter")
 assert(crossing.is_dry(span,Vector2(lamp_shelter.position.x,lamp_shelter.position.z),1.45))
 assert(lamp_shelter.get_node("SlateCanopy").mesh==kiln.get_node("SlateCanopy").mesh)
 var raised=Node3D.new();root.add_child(raised)
 shelter.kiln_lamp(scenery,raised,Vector3.ZERO,.58,false)
 var raised_lamp=raised.get_node("KilnLampShelter/SignalLamp")
 assert(is_equal_approx(raised_lamp.position.y,shelter.WATCH_LEDGE))
 shelter.refresh_lamp(raised)
 assert(raised_lamp.position.is_equal_approx(visible_lamp.position))
 raised.free()
 var horizon=arena.get_node("GreywoodRainHorizon")
 assert(horizon.material_override.get_shader_parameter("skyline")==scenery.GreywoodShelter.RAIN_HORIZON)
 assert(horizon.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
 arena.free();field.free()
 var resumed=Rules.new(edition.content)
 assert(resumed.import_code(game.export_code("battle"))=="battle")
 resumed.begin_enemy_phase()
 assert(not resumed.living("enemy").any(func(unit):return unit.name=="Kiln relief"))
 var abbey=draft.index_for("chapter_04")
 assert(Draft.Outcomes.lines(edition.story,abbey,"opening",resumed.story_seen).any(func(line):return "feeding a child" in line.text))
 assert(game.restore_save(before)=="battle")
 game.begin_enemy_phase()
 assert(game.at(Vector2i(28,15)).name=="Kiln relief" and not game.Fog.known(game,game.pos(watch)))
 assert(not Draft.Outcomes.lines(edition.story,abbey,"opening",game.story_seen).any(func(line):return "feeding a child" in line.text))
 print("PASS: two independent creek crossings, timed relief, the low lamp reveals a three-tile exchange, matching arena props, and earlier sickroom testimony")

func verify_old_escort():
 var app=load("res://main.tscn").instantiate()
 app.settings_path="";app.save_path=""
 root.add_child(app);await process_frame
 var current=app.roads_between_campaign().content
 var older=current.duplicate(true)
 var signature="b08d7f1ae8fedb5862b438bcc105f35c8a722996d92eecef10f169042f909158"
 older.chapters[2].merge(older.battle_revisions[signature].fields,true)
 older.authoring_signature="47f712a65a7499f2fb01fedf4c220a3aa63820fa5d74fce77f253958d316d712"
 var before=Rules.new(older)
 assert(Debug.start(before,"greywood_wheel",164982) and before.layout_signature()==signature)
 before.trials.flags.tactical_rewind=true;before.rewind.begin_phase(before)
 var restored=Rules.new(current)
 assert(restored.import_code(before.export_code("battle"))=="battle" and restored.board_size()==Vector2i(20,16))
 assert(restored.Civilians.position(restored,restored.Civilians.active(restored)[0])==Vector2i(3,10))
 assert(restored.at(Vector2i(4,10)).name=="Lantern patrol" and restored.rewind.opening.layout_signature==signature)
 assert(restored.enemy_waves.is_empty() and Debug.start(restored,"greywood_kiln_lamp",564833) and restored.board_size()==Vector2i(30,22))
 await preload("helpers/game_shutdown.gd").dispose(app)
 print("PASS: the older Greywood escort resumes on its original 20 × 16 board with its patrol, rewind, and no new reserve")
