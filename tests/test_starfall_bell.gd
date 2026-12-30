extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Scenery=preload("res://scripts/scenery.gd")
const Commanders=preload("res://scripts/commanders.gd")
const Survivors=preload("res://scripts/story_survivors.gd")

func _initialize():call_deferred("run")

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty(),draft.playtest_problem())
 var edition=draft.compile()
 var game=Rules.new(edition.content);game.chapter=8;game.start_battle()
 var level=game.info()
 var goal=game.objective_position()
 assert(game.board_size()==Vector2i(36,22) and goal==Vector2i(11,1) and level.objective=="boss")
 var barred=level.duplicate(true)
 barred.map[4]="#".repeat(14)+level.map[4].substr(14)
 assert(draft.route_from_deployment(barred,goal),"Closing the old chamber doors leaves the new east stairs open")
 barred.map[4]="#".repeat(game.board_size().x)
 assert(not draft.route_from_deployment(barred,goal),"The stair doors form the outer approach")
 assert(game.Bells.active(game).is_empty())

 assert(Debug.start(game,"starfall_bell",Rules.DEFAULT_COMBAT_SEED))
 assert(game.valid_save(game.save_data("battle")))
 var noor=game.units.filter(func(unit):return unit.id=="noor")[0]
 var sen=game.living("enemy")[0]
 var station=game.Bells.active(game)[0]
 var point=game.Bells.point(station)
 assert(game.pos(sen)==goal and game.Bells.remaining(game,station)==2)
 assert(game.terrain(Vector2i(14,3))=="#" and game.Bells.station(game,noor).is_empty())
 assert(game.move_unit(noor,point) and game.Bells.station(game,noor)==station)
 assert(sen in game.Bells.targets(game,noor,station))
 assert(game.Bells.targets(game,noor,station).any(func(foe):return foe.name=="Meridian watch"))
 assert(game.living("enemy")[1] not in game.Bells.targets(game,noor,station))

 var scenery=Scenery.new();scenery.batching_enabled=false
 var field=Node3D.new();root.add_child(field);scenery.landscape(field,game)
 assert(field.get_node_or_null("StarfallValley")==null)
 var slopes=field.find_children("StarfallBrokenSlate*","MeshInstance3D",false,false)
 assert(slopes.size()==3)
 for slope in slopes:
  assert(slope.mesh==slopes[0].mesh and slope.material_override==slopes[0].material_override)
  assert(slope.material_override.get_shader_parameter("slate_atlas")==scenery.atlas)
 var slope_arrays=slopes[0].mesh.surface_get_arrays(0)
 assert(slope_arrays[Mesh.ARRAY_VERTEX].size()==232 and slope_arrays[Mesh.ARRAY_INDEX].size()==1176)
 for normal in slope_arrays[Mesh.ARRAY_NORMAL]:assert(normal.y>0 and is_equal_approx(normal.length(),1.0))
 verify_painted_valley(scenery,game,noor,sen,false)
 game.Bells.fixtures(scenery,field,game)
 var fixture=field.get_node("TideBell_calibration_bell")
 assert(Vector2(fixture.position.x,fixture.position.z).distance_to(Vector2(point))<.5)
 var hp=sen.hp
 var forecast=game.Bells.damage(game,sen)
 var rng=game.rng.state
 var ring=game.Bells.fire(game,noor,sen)
 assert(ring.size()==1 and ring[0].first_ring and ring[0].emplacement=="Calibration bell")
 assert(noor.acted and sen.hp==hp-forecast and game.rng.state==rng)
 var copy=Rules.new(edition.content)
 assert(copy.import_code(game.export_code("battle"))=="battle" and copy.Bells.remaining(copy,station)==1)
 assert(copy.living("enemy")[0].hp==sen.hp and copy.site_scene_token(station) in copy.story_seen)
 var closing=copy.Outcomes.lines(edition.story,8,"closing",copy.story_seen)
 assert("first copy went to the valleys" in closing[-1].text)
 var lost_reader=Survivors.resolve(closing,["noor"])
 assert(lost_reader.any(func(line):return "bell again to bring the messengers" in line.text))
 assert(not lost_reader.any(func(line):return "Noor copied" in line.text))
 field.queue_free();await process_frame
 verify_accounts(edition.content,edition.story)
 verify_accounts({},JSON.parse_string(FileAccess.get_file_as_string("res://data/story.json")))
 verify_outer_galleries(edition)
 verify_dispatch({},JSON.parse_string(FileAccess.get_file_as_string("res://data/story.json")))
 verify_dispatch(edition.content,edition.story)
 verify_apprentices({},JSON.parse_string(FileAccess.get_file_as_string("res://data/story.json")))
 verify_apprentices(edition.content,edition.story)
 print("PASS: expanded Starfall court, calibration bell, east grille shortcut, mirror log and Reddeep opening, outer stair relief and portable save")
 quit()

func verify_painted_valley(scenery,game,actor,foe,garden: bool):
 var context=scenery.combat_context(game,actor,foe)
 assert(context.starfall_valley and context.has("starfall_garden")==garden)
 var arena=Node3D.new();root.add_child(arena)
 arena.position=Vector3(9.0,0.0,-4.0)
 var center=Vector3(26.0,.07,1.0)
 scenery.battle_landscape(arena,center,context)
 var view=arena.get_node("StarfallValley") as MeshInstance3D
 var skyline=view.material_override.get_shader_parameter("skyline") as Texture2D
 assert(skyline.get_width()==2*skyline.get_height())
 assert(view.material_override.get_shader_parameter("arena_center")==arena.to_global(center))
 var slate=arena.get_node("StarfallBrokenSlate") as MeshInstance3D
 assert(arena.get_node("ObservatoryTerrace")!=null and slate.scale.y<1.0)
 assert(slate.material_override.get_shader_parameter("slate_atlas")==scenery.atlas)
 assert(arena.get_node_or_null("ArenaRidge0")==null)
 assert(arena.has_node("GardenArcade")==garden and arena.has_node("ObservatoryColumnShaft")!=garden)
 var arches=arena.find_children("ObservatoryArch*","MeshInstance3D",false,false)
 var wings=arena.find_children("ObservatoryArcadeFooting*","MeshInstance3D",false,false)
 assert(arches.size()==(0 if garden else 4) and wings.size()==(0 if garden else 2))
 for arch in arches:
  var bounds=arch.mesh.get_aabb()
  var span=arch.position.x-center.x
  assert(absf(span)-bounds.size.x*.5>=5.0,"The meridian stays open between the two wings")
  assert(arch.position.z+bounds.end.z<center.z-5.0,"The arches stay behind both combatants")
 arena.free()

func verify_accounts(content,story):
 for index in [0,1]:
  var game=Rules.new(content)
  assert(Debug.start(game,"starfall_accounts",472019))
  var routes=game.forward_approaches(game.info(),game.story_seen)
  assert(routes.size()==2)
  var token=game.Outcomes.token(7,["inspection_mark","basin_ledger"][index])
  var earned=game.forward_approaches(game.info(),[token])
  assert(earned.size()==1 and earned[0].name==["Lens stair","Millers’ road"][index])
  var lines=Survivors.resolve(game.Outcomes.lines(story,8,"opening",[token]),["noor","galen"])
  assert(lines.any(func(line):return ["east stair","millers’ road"][index] in line.text))
  game.forward_deployment=true
  game.forward_approach_token=earned[0].token
  game.start_battle()
  var noor=game.at(game.Winch.point(earned[0].positions[0]))
  var galen=game.at(game.Winch.point(earned[0].positions[1]))
  assert(noor.id=="noor" and galen.id=="galen")
  var control=Vector2i(22,6) if index==0 else Vector2i(28,11)
  var target=Vector2i(23,3) if index==0 else Vector2i(33,12)
  assert(game.movement_path(noor,target).is_empty())
  var site=game.site_events_at(control)[0]
  assert(game.move_unit(galen,control))
  assert(game.wait_unit(galen))
  game.complete_site_scene(site)
  if index==0:
   assert(game.move_unit(noor,target))
   assert(game.site_action_label(game.site_events_at(target)[0])=="Read mirror log")
  else:
   assert(game.movement_path(noor,target).is_empty())
   assert(game.move_unit(noor,Vector2i(31,11)))
   assert(not game.move_unit(noor,target))
  var restored=Rules.new(content)
  assert(restored.import_code(game.export_code("battle"))=="battle")
  assert(restored.at(game.pos(noor)).id=="noor")

func verify_outer_galleries(edition):
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"starfall_east_grille",472019))
 var galen=game.living("player").filter(func(ally):return ally.id=="galen")[0]
 var noor=game.living("player").filter(func(ally):return ally.id=="noor")[0]
 var gate=Vector2i(22,4)
 var lever=Vector2i(22,6)
 var log_tile=Vector2i(23,3)
 var north_stair=Vector2i(22,3)
 var grille=game.site_events_at(lever)[0]
 var log_site=game.site_events_at(log_tile)[0]
 var scenery=Scenery.new();scenery.batching_enabled=false
 verify_painted_valley(scenery,game,{"x":24,"y":5},{"x":24,"y":2},true)
 game.trials.flags.engineering=false
 assert(game.site_events_at(lever).is_empty() and log_site in game.site_events_at(log_tile))
 assert(game.terrain(gate)=="#" and game.reachable(noor,{},8).get(north_stair)==6)
 game.trials.flags.engineering=true
 assert(game.move_unit(galen,lever) and game.wait_unit(galen))
 assert(game.complete_site_scene(grille).opened==grille.opens_tile and game.terrain(gate)=="p")
 assert(game.movement_path(noor,log_tile)==[Vector2i(22,5),gate,north_stair,log_tile])
 assert(game.move_unit(noor,log_tile) and game.wait_unit(noor))
 assert(log_site in game.pending_site_scenes())
 game.complete_site_scene(log_site)
 var copy=Rules.new(edition.content)
 assert(copy.import_code(game.export_code("battle"))=="battle" and copy.terrain(gate)=="p")
 var lines=copy.Outcomes.lines(edition.story,9,"opening",copy.story_seen)
 assert(lines.any(func(line):return "My brother worked those hours" in line.text))
 assert(copy.enemy_waves.map(func(wave):return wave.unit.name)==["Outer stair relief"])
 copy.begin_enemy_phase()
 var relief=copy.living("enemy").filter(func(enemy):return enemy.name=="Outer stair relief")
 assert(relief.size()==1 and copy.pos(relief[0])==Vector2i(26,9))
 copy.chapter=9;copy.trials.flags.steam_vents=true;copy.start_battle()
 assert(copy.Flood.due_phase(copy)==6 and copy.terrain(Vector2i(25,16))=="=")

func verify_dispatch(content: Dictionary,story: Dictionary):
 var game=Rules.new(content)
 assert(Debug.start(game,"starfall_dispatch",42019))
 var lever=Vector2i(28,11)
 var gate=Vector2i(29,11)
 var register=Vector2i(33,12)
 var galen=game.at(lever)
 var sera=game.at(Vector2i(27,11))
 var noor=game.at(Vector2i(31,15))
 var bow=game.at(Vector2i(33,10))
 var latch=game.site_events_at(lever)[0]
 var docket=game.site_events_at(register)[0]
 var ending=game.content.chapters.find_custom(func(chapter):return chapter.place=="The Sun Engine")
 assert(galen.id=="galen" and noor.id=="noor" and sera.id=="sera" and bow.name=="Post-house bow")
 assert(game.terrain(gate)=="#" and game.reachable(galen,{},12).get(register)==12)
 assert(game.reachable(noor).get(register)==5,"The southern terrace still works before opening the gate")
 game.trials.flags.engineering=false
 assert(game.site_events_at(lever).is_empty() and docket in game.site_events_at(register))
 game.trials.flags.engineering=true
 assert(game.complete_site_scene(latch).is_empty())
 assert(game.wait_unit(galen) and game.complete_site_scene(latch).opened==latch.opens_tile)
 assert(game.terrain(gate)=="p" and game.reachable(galen,{},6).get(register)==6)
 assert(game.move_unit(sera,Vector2i(31,11)) and game.can_attack(bow,sera),"The post-house longbow commands the shortcut")
 assert(not game.can_attack(bow,noor),"The lower approach stays out of bow range")
 var scenery=Scenery.new();scenery.batching_enabled=false
 var field=Node3D.new();root.add_child(field);scenery.landscape(field,game)
 assert(field.get_node("StarfallDispatchGate").get_meta("opened") and field.has_node("StarfallDispatchDesk"))
 var arena=Node3D.new();root.add_child(arena)
 var context=scenery.combat_context(game,sera,bow)
 assert(context.starfall_garden.dispatch.opened)
 scenery.battle_landscape(arena,Vector3.ZERO,context)
 assert(arena.has_node("StarfallValley") and arena.has_node("StarfallDispatchDesk") and arena.get_node("StarfallDispatchGate").get_meta("opened"))
 arena.free();field.free()
 assert(game.move_unit(noor,register) and game.wait_unit(noor))
 assert(docket in game.pending_site_scenes())
 game.complete_site_scene(docket)
 var restored=Rules.new(content)
 assert(restored.import_code(game.export_code("battle"))=="battle")
 assert(restored.terrain(gate)=="p" and restored.site_scene_seen(docket) and restored.at(register).id=="noor")
 var witnessed=restored.Outcomes.lines(story,ending,"closing",restored.story_seen)
 assert(witnessed.any(func(line):return "My mother taught me" in line.text))
 assert(Survivors.resolve(witnessed,["noor"]).any(func(line):return "Noor marked the address" in line.text))
 assert(restored.rewind.use(restored) and restored.terrain(gate)=="#" and not restored.site_scene_seen(docket))
 assert(not restored.Outcomes.lines(story,ending,"closing",restored.story_seen).any(func(line):return "Larch Hollow" in line.text))
 print("PASS: Starfall dispatch gate cuts the trip from twelve to six tiles, lower route, bow coverage, arena fixtures, receipt, portable save and exact Phase Recall")

func verify_apprentices(content: Dictionary,story: Dictionary):
 for heard in [false,true]:
  var game=Rules.new(content)
  assert(Debug.start(game,"starfall_apprentice_stair",47013))
  var token=game.Parley.ally_talk_token(8,"apprentice_stair")
  var noor=game.at(Vector2i(11,3))
  var galen=game.at(Vector2i(10,3))
  assert(noor.id=="noor" and galen.id=="galen")
  if heard:
   game.trials.flags.field_talks=false
   assert(game.Parley.speak(game,galen,"apprentice_stair").is_empty())
   game.trials.flags.field_talks=true
   assert(game.Parley.speak(game,galen,"apprentice_stair").size()==3 and galen.acted and not noor.acted)
   assert(game.Parley.speak(game,noor,"apprentice_stair").is_empty())
   var restored=Rules.new(content)
   assert(restored.import_code(game.export_code("battle"))=="battle" and token in restored.story_seen)
   assert(restored.rewind.use(restored) and token not in restored.story_seen)
   assert(restored.at(Vector2i(10,3)).id=="galen" and not restored.at(Vector2i(10,3)).acted)
  var sen=game.at(game.objective_position())
  var reply=Commanders.take_exchange(game,"commander",noor,sen)
  assert(reply.lines[0].unit==noor and "stopped paying" in reply.lines[1].line)
  assert(Commanders.take_exchange(game,"commander",sen,noor).is_empty())
  assert(game.combat(noor,sen)[0].damage==6 and game.result()=="victory")
  var closing=game.Outcomes.lines(story,8,"closing",game.story_seen)
  assert(closing.any(func(line):return "able to find their shears" in line.text)==heard)
  var survivors=Survivors.resolve(closing,["galen","noor"])
  assert(survivors.any(func(line):return "freshly sharpened shears" in line.text)==heard)
  assert(survivors.any(func(line):return "a clean page" in line.text))
  assert(game.finish_chapter() and game.chapter==9)
  var approaches=game.forward_approaches(game.info(),game.story_seen)
  var opening=Survivors.resolve(game.Outcomes.lines(story,9,"opening",game.story_seen),["hale"])
  assert(opening.any(func(line):return "stair Noor drew" in line.text)==heard)
  assert(approaches.size()==(1 if heard else 0) and not game.forward_deployment)
  var ordinary=game.deployment_tiles().duplicate()
  if heard:
   assert(approaches[0].token==token)
   game.forward_deployment=true;game.forward_approach_token=token
  game.start_battle()
  assert(game.deployment_tiles().slice(0,4)==ordinary.slice(0,4))
  var scouts=[[11,11],[11,12]] if heard else ordinary.slice(4)
  assert(game.at(Vector2i(scouts[0][0],scouts[0][1])).id=="noor")
  assert(game.at(Vector2i(scouts[1][0],scouts[1][1])).id=="galen")
  var resumed=Rules.new(content)
  assert(resumed.import_code(game.export_code("battle"))=="battle" and resumed.deployment_tiles()==game.deployment_tiles())
 print("PASS: Noor’s encounter with Sen, the once-only apprentice conversation, survivor lines, Phase Recall and both Reddeep deployments in both campaigns")
