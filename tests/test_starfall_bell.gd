extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Scenery=preload("res://scripts/scenery.gd")

func _initialize():call_deferred("run")

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty(),draft.playtest_problem())
 var edition=draft.compile()
 var game=Rules.new(edition.content);game.chapter=8;game.start_battle()
 var level=game.info()
 var goal=game.objective_position()
 assert(game.board_size()==Vector2i(30,22) and goal==Vector2i(11,1) and level.objective=="boss")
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
 field.queue_free();await process_frame
 verify_outer_galleries(edition)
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
 arena.free()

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
