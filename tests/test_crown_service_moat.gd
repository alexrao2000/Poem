extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Scenery=preload("res://scripts/scenery.gd")
const Surface=preload("res://scripts/map_surface.gd")
const STABLE_ARCH=Vector2i(8,5)

func _initialize():call_deferred("run")

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty(),draft.playtest_problem())
 var edition=draft.compile()
 var game=Rules.new(edition.content);game.chapter=10;game.start_battle()
 var crossing=Vector2i(8,12)
 var far=Vector2i(9,12)
 var rescue_token=game.Outcomes.token(9,"quench_workers")
 assert(game.board_size()==Vector2i(32,22) and game.objective_position()==Vector2i(12,4))
 assert(game.terrain(crossing)=="~")
 assert(game.info().promised_bridges.size()==1)
 var bridge=game.info().promised_bridges[0]
 assert(bridge.token==rescue_token and bridge.seen and game.Winch.point(bridge.position)==crossing)
 var stock=Rules.new()
 assert(Debug.start(stock,"crown_service_moat",Rules.DEFAULT_COMBAT_SEED) and stock.terrain(crossing)=="=")
 var uncompiled_story=JSON.parse_string(FileAccess.get_file_as_string("res://data/story.json"))
 assert(stock.Outcomes.lines(uncompiled_story,10,"opening",stock.story_seen).any(func(line):return "lay the service planks" in line.text))

 assert(Debug.start(game,"crown_service_moat",Rules.DEFAULT_COMBAT_SEED))
 var sera=game.living("player").filter(func(unit):return unit.id=="sera")[0]
 var guard=game.living("enemy").filter(func(unit):return unit.name=="Moat watch")[0]
 var rng=game.rng.state
 assert(game.terrain(crossing)=="=" and Surface.height_at(game,crossing)==Surface.BRIDGE_HEIGHT)
 assert(game.movement_path(sera,far)==[Vector2i(7,12),crossing,far])
 assert(game.move_unit(sera,far) and game.can_attack(sera,guard))
 assert(game.forecast(sera,guard).counter)

 var scenery=Scenery.new();scenery.batching_enabled=false
 var field=Node3D.new();root.add_child(field);scenery.landscape(field,game)
 var bridges=field.find_children("*","Node3D",false,false).filter(func(node):
  return node.position==Vector3(8,0,12) and node.has_node("BridgePlank"))
 assert(bridges.size()==1)
 var code=game.export_code("battle")
 var copy=Rules.new(edition.content);assert(copy.import_code(code)=="battle")
 assert(copy.terrain(crossing)=="=" and copy.rng.state==rng)
 assert(game.Outcomes.lines(edition.story,10,"opening",copy.story_seen).any(func(line):return "lay the service planks" in line.text))
 copy.story_seen.erase(rescue_token)
 assert(copy.terrain(crossing)=="~" and copy.terrain_profile(crossing).move==0)
 assert(game.Outcomes.lines(edition.story,10,"opening",copy.story_seen).all(func(line):return "lay the service planks" not in line.text))
 assert(game.pos(guard)==Vector2i(11,12))
 field.queue_free();await process_frame
 verify_larder(edition)
 verify_larder_signal(edition)
 verify_larder_pass({},uncompiled_story)
 verify_larder_pass(edition.content,edition.story)
 verify_reflector(draft)
 verify_meeting_authoring(draft)
 verify_ash_stair({},uncompiled_story)
 verify_ash_stair(edition.content,edition.story)
 verify_garden_wicket(edition.content)
 print("PASS: expanded Crown Approach with the conditional moat bridge, scullery shortcut, larder restock, Sun Engine opening, lit larder and west-road relief")
 quit()

func verify_garden_wicket(content: Dictionary):
 var game=Rules.new(content)
 assert(Debug.start(game,"reddeep_wage_ledger",83))
 game.forward_deployment=true
 game.forward_approach_token=game.Outcomes.token(9,"ash_yard_pay")
 game.start_battle()
 var field=Node3D.new();root.add_child(field)
 var scenery=Scenery.new();scenery.batching_enabled=false
 var before=game.save_data("battle").duplicate(true)
 scenery.landscape(field,game)
 var wicket=field.get_node("GardenersWicket")
 var sight=field.get_meta(preload("res://scripts/field_scenery_sight.gd").FIELD_META)
 assert(wicket.position==Vector3(6,0,8.5))
 assert(wicket.get_node("MasonryArch").material_override.get_shader_parameter("field_scenery_sight")==sight.texture)
 assert(wicket.get_node("Hawthorn").material_override.get_shader_parameter("field_scenery_sight")==sight.texture)
 var leaf=wicket.get_node("GardenGateLeaf")
 for picket in leaf.find_children("GatePicket*","MeshInstance3D",false,false):
  var bounds=picket.global_transform*picket.mesh.get_aabb()
  assert(bounds.position.x>6.40)
 var hale=game.at(Vector2i(7,8))
 assert(hale.id=="hale" and game.movement_path(hale,Vector2i(6,8))==[Vector2i(7,8),Vector2i(6,8)])
 assert(game.movement_path(hale,Vector2i(6,9)).size()==3)
 assert(game.movement_path(hale,Vector2i(7,9)).is_empty())
 var attacker={"x":7,"y":8};var target={"x":9,"y":8}
 for facing in [1.0,-1.0]:
  var context=scenery.combat_context(game,attacker,target,facing)
  assert(context.crown_garden.x*facing<0.0)
  var stage=Node3D.new();root.add_child(stage)
  scenery.battle_landscape(stage,Vector3.ZERO,context)
  var background=stage.get_node("GardenersWicket")
  assert(background.position.z< -4.0 and background.scale.x>2.0)
  assert(background.get_node("MasonryArch").mesh==wicket.get_node("MasonryArch").mesh)
  assert(not background.get_node("MasonryArch").material_override.get_shader_parameter("field_scenery_fog"))
  var reflector_lamp=stage.get_node("ShutterLamp")
  assert(absf(reflector_lamp.position.x-background.position.x)>=2.31)
  stage.free()
 var distant=scenery.combat_context(game,{"x":11,"y":4},{"x":12,"y":4})
 assert(distant.crown_garden.is_empty() and game.save_data("battle")==before)
 field.free()
 print("PASS: Crown Approach uses the same open garden wicket beside passable ground and in both arena facings, with shared map fog and unchanged saves")

func verify_meeting_authoring(draft):
 var copy=Draft.new()
 assert(copy.decode(draft.encode()).is_empty())
 var talk=copy.data.chapters[10].level.ally_talks[0]
 assert(talk.rendezvous.name=="Stable arch" and Rules.Winch.point(talk.rendezvous.position)==STABLE_ARCH)
 talk.rendezvous.position=[8,6]
 assert("passable ground" in copy.playtest_problem())
 talk.rendezvous.position=[32,5]
 assert("inside the map" in copy.playtest_problem())
 talk.rendezvous.position=[8,5]
 talk.rendezvous.name=" "
 assert("Name the battlefield" in copy.playtest_problem())
 talk.erase("rendezvous")
 assert(copy.playtest_problem().is_empty())

func verify_ash_stair(content: Dictionary,story: Dictionary):
 for heard in [false,true]:
  var game=Rules.new(content)
  assert(Debug.start(game,"crown_ash_stair",1))
  var token=game.Outcomes.token(game.chapter,"@ally_talk_ash_stair")
  var elian=game.at(Vector2i(6,5));var rhea=game.at(Vector2i(7,5))
  var talks=game.Parley.ally_talks(game)
  assert(talks.size()==1 and not game.Parley.can_speak(game,talks[0],rhea))
  assert(game.Parley.speak(game,rhea,"ash_stair").is_empty() and not rhea.acted)
  assert(game.Parley.visible_rendezvous(game,talks)==[{"name":"Stable arch","tile":STABLE_ARCH,"people":["Elian","Rhea"]}])
  if heard:
   assert(game.move_unit(elian,STABLE_ARCH))
   game.trials.flags.field_talks=false
   assert(game.Parley.speak(game,rhea,"ash_stair").is_empty())
   game.trials.flags.field_talks=true
   assert(game.Parley.can_speak(game,talks[0],rhea) and game.Parley.can_speak(game,talks[0],elian))
   assert(game.Parley.speak(game,rhea,"ash_stair").size()==4 and rhea.acted and not elian.acted)
   assert(token in game.story_seen and game.Parley.ally_talks(game).is_empty())
   var restored=Rules.new(content)
   assert(restored.import_code(game.export_code("battle"))=="battle" and token in restored.story_seen)
   assert(restored.rewind.use(restored) and token not in restored.story_seen and restored.at(STABLE_ARCH)==null)
  var guard=game.at(game.objective_position())
  game.combat(game.at(Vector2i(12,5)),guard)
  assert(guard.hp==0 and game.move_unit(game.at(Vector2i(11,5)),game.objective_position()))
  assert(game.result()=="victory" and game.finish_chapter())
  if game.info().place=="Valley war table":game.advance_chapter()
  assert(game.info().place=="The Sun Engine")
  assert(game.import_code(game.export_code("camp"))=="camp")
  var approach=game.forward_approach(game.info(),game.story_seen,token)
  assert(approach.is_empty()!=heard and not game.forward_deployment)
  var opening=game.Outcomes.lines(story,game.chapter,"opening",game.story_seen)
  assert(opening.any(func(line):return "ash sentry" in line.text)==heard)
  verify_ash_stair_scenery(game,heard)
  if not heard:continue
  assert(approach.name=="Ash stair" and approach.positions.map(game.Winch.point)==[Vector2i(5,12),Vector2i(6,12)])
  game.forward_deployment=true;game.forward_approach_token=token
  game.start_battle()
  assert(game.at(Vector2i(5,12)).id=="elian" and game.at(Vector2i(6,12)).id=="rhea")
  assert(game.move_unit(game.at(Vector2i(5,12)),Vector2i(5,11)))
  var bell=game.site_events_at(Vector2i(5,11))[0]
  assert(game.wait_unit(game.at(Vector2i(5,11))) and not game.complete_site_scene(bell).is_empty())
  assert(game.enemy_waves.all(func(wave):return wave.unit.name!="Anchor detail"))
 print("PASS: the marked Stable arch uses one action, persists through transfer and Phase Recall, and unlocks the Ash stair and drainage bell")

func verify_ash_stair_scenery(game,opened: bool):
 var scenery=Scenery.new();scenery.batching_enabled=false
 var field=Node3D.new();root.add_child(field)
 var camp=game.save_data("camp").duplicate(true)
 scenery.landscape(field,game)
 var stair=field.get_node("AshStair")
 for piece in stair.find_children("*","MeshInstance3D",true,false):
  var bounds: AABB=piece.global_transform*piece.get_aabb()
  assert(bounds.position.x>=4.5 and bounds.end.x<=6.5)
  assert(bounds.position.z>=8.5 and bounds.end.z<=9.5)
 assert(game.terrain(Vector2i(5,9))=="#" and game.terrain(Vector2i(6,9))=="#")
 assert(game.terrain(Vector2i(5,12))=="p" and game.terrain(Vector2i(6,12))=="p")
 var apron=field.get_node("EngineApron").material_override
 assert(apron.get_shader_parameter("apron_center")==Vector2(game.board_size()-Vector2i.ONE)*.5)
 for wall in field.find_children("EngineRetainingBlock*","MeshInstance3D",false,false):
  var tile=Vector2i(Vector2(wall.position.x,wall.position.z).round())
  assert(game.terrain(tile)=="#" and tile not in [Vector2i(5,9),Vector2i(6,9)])
 assert_ash_stair_doors(stair,opened)
 for bearing in [1.0,-1.0]:
  var context=scenery.combat_context(game,{"x":6,"y":12},{"x":6,"y":11},bearing)
  assert(context.ash_passage.open==opened and signf(context.ash_passage.x)==bearing)
  var arena=Node3D.new();root.add_child(arena)
  scenery.battle_landscape(arena,Vector3.ZERO,context)
  var exit=arena.get_node("AshStair")
  assert(is_equal_approx(exit.position.x,context.ash_passage.x) and exit.position.z<0.0)
  assert_ash_stair_doors(exit,opened)
  arena.free()
 var distant=scenery.combat_context(game,{"x":26,"y":18},{"x":26,"y":17})
 assert(distant.engine_boilers and distant.ash_passage.is_empty())
 assert(camp==game.save_data("camp"))
 field.free()

func assert_ash_stair_doors(stair: Node3D,opened: bool):
 var west=stair.get_node("AshDoorWest")
 var east=stair.get_node("AshDoorEast")
 assert(is_equal_approx(west.rotation.y,PI*.5 if opened else 0.0))
 assert(is_equal_approx(east.rotation.y,-west.rotation.y))
 assert(stair.get_node("AshLampGlass").material_override.emission_enabled==opened)

func verify_larder(edition):
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"crown_night_larder",472019))
 var rhea=game.living("player").filter(func(unit):return unit.id=="rhea")[0]
 var lyra=game.living("player").filter(func(unit):return unit.id=="lyra")[0]
 var shutter=Vector2i(25,11)
 var switch=Vector2i(24,13)
 var larder=Vector2i(25,9)
 var opener=game.site_events_at(switch)[0]
 assert(game.Fog.known(game,larder) and Vector2i(4,8) in game.ReserveOrders.diverted_approaches(game))
 assert(game.terrain(shutter)=="#" and game.movement_path(lyra,larder).is_empty())
 var scenery=Scenery.new();scenery.batching_enabled=false
 var field=Node3D.new();root.add_child(field);scenery.landscape(field,game)
 var gate=field.get_node("KilnGate")
 assert(gate.position==Vector3(25,0,11) and is_equal_approx(gate.rotation.y,PI*.5))
 field.free()
 assert(game.move_unit(rhea,switch) and game.wait_unit(rhea))
 assert(game.complete_site_scene(opener).opened==opener.opens_tile and game.terrain(shutter)=="p")
 assert(game.movement_path(lyra,larder)==[Vector2i(25,12),shutter,Vector2i(25,10),larder])
 assert(lyra.potions==0 and game.move_unit(lyra,larder))
 var guard=game.living("enemy").filter(func(unit):return unit.name=="Larder guard")[0]
 assert(game.can_attack(lyra,guard) and game.forecast(lyra,guard).counter)
 assert(game.wait_unit(lyra))
 var restock=game.site_events_at(larder)[0]
 assert(game.complete_site_scene(restock).resupplied=="Lyra" and lyra.potions==2)
 var copy=Rules.new(edition.content)
 assert(copy.import_code(game.export_code("battle"))=="battle" and copy.terrain(shutter)=="p")
 var engine=edition.content.chapters.find_custom(func(level):return level.place=="The Sun Engine")
 assert(engine>=0 and copy.Outcomes.lines(edition.story,engine,"opening",copy.story_seen).any(func(line):return "the third" in line.text.to_lower()))
 copy.begin_enemy_phase()
 var relief=copy.living("enemy").filter(func(unit):return unit.name=="Outer palace relief")
 assert(relief.size()==1 and copy.pos(relief[0])==Vector2i(4,8) and relief[0].arrival_pause)

func verify_larder_signal(edition):
 var game=Rules.new(edition.content);game.chapter=10
 game.trials.flags.fog=true;game.trials.flags.hard_campaign=true
 game.start_battle()
 var lamp_site=game.info().site_scenes.filter(func(site):return site.id=="scullery_lamp")[0]
 var lamp=game.Winch.point(lamp_site.position)
 var guard=game.living("enemy").filter(func(unit):return unit.name=="Larder guard")[0]
 var guard_tile=game.pos(guard)
 assert(not game.Fog.signal_lit(game,lamp_site) and not game.Fog.known(game,guard_tile))
 var normal=game.enemy_waves.filter(func(wave):return wave.unit.name=="Outer palace relief")[0]
 assert(game.pos(normal.unit)==Vector2i(30,7) and normal.turn==6)
 var scout=game.living("player")[0]
 scout.x=lamp.x;scout.y=lamp.y
 var seen=game.Fog.sight(game)
 assert(not seen.has(guard_tile) and game.wait_unit(scout))
 assert(game.complete_site_scene(lamp_site).lit and game.Fog.known(game,guard_tile))
 assert(game.enemy_waves.filter(func(wave):return wave.unit.name=="Outer palace relief")[0]==normal)
 game.story_seen.append(game.Outcomes.token(9,"vent_crew"))
 game.start_battle()
 assert(game.Fog.signal_lit(game,lamp_site) and game.Fog.known(game,guard_tile))
 var redirected=game.enemy_waves.filter(func(wave):return wave.unit.name=="Outer palace relief")[0]
 assert(game.pos(redirected.unit)==Vector2i(4,8) and redirected.turn==6)
 var restored=Rules.new(edition.content)
 assert(restored.import_code(game.export_code("battle"))=="battle")
 assert(restored.Fog.signal_lit(restored,lamp_site) and restored.Fog.known(restored,guard_tile))
 game.trials.flags.hard_campaign=false
 game.start_battle()
 assert(game.Fog.signal_lit(game,lamp_site) and game.enemy_waves.all(func(wave):return wave.unit.name!="Outer palace relief"))

func verify_larder_pass(content: Dictionary,story: Dictionary):
 for terms in [Rules.Surrender.PASS,Rules.Surrender.ARMS]:
  var game=Rules.new(content)
  game.chapter=game.content.chapters.find_custom(func(level):return level.place=="Crown Approach")
  game.trials.flags.surrender=true
  game.trials.flags.convoy=true
  game.trials.flags.hard_campaign=true
  game.trials.flags.tactical_rewind=true
  game.deployed=["lyra","rhea","galen"]
  game.start_battle()
  var guard=game.at(Vector2i(26,9))
  var rhea=game.living("player").filter(func(unit):return unit.id=="rhea")[0]
  var galen=game.living("player").filter(func(unit):return unit.id=="galen")[0]
  game.FieldAssists.place(game,rhea,Vector2i(27,9))
  game.FieldAssists.place(game,galen,Vector2i(26,8))
  guard.hp=game.Surrender.limit(guard)
  var guard_id: String=guard.id
  var pass_token=game.Outcomes.token(game.chapter,"@safe_conduct_larder_guard")
  var safe=terms==game.Surrender.PASS
  game.rewind.begin_phase(game)
  assert(game.Surrender.can_accept(game,rhea,guard) and game.Surrender.accept(game,rhea,guard,terms))
  assert((pass_token in game.story_seen)==safe and guard.hp>0 and guard not in game.units)
  var copy=Rules.new(content)
  assert(copy.import_code(game.export_code("battle"))=="battle" and copy.surrenders[guard_id].terms==terms)
  assert(copy.rewind.use(copy) and pass_token not in copy.story_seen and copy.at(Vector2i(26,9)).id==guard_id)
  assert(copy.Surrender.accept(copy,copy.at(Vector2i(27,9)),copy.at(Vector2i(26,9)),terms))
  var crown_closing=copy.Outcomes.lines(story,copy.chapter,"closing",copy.story_seen)
  assert(crown_closing.any(func(line):return "porters’ names" in line.text)==safe)
  var lyra=copy.living("player").filter(func(unit):return unit.id=="lyra")[0]
  copy.at(copy.objective_position()).hp=0
  copy.FieldAssists.place(copy,lyra,copy.objective_position())
  assert(copy.result()=="victory" and copy.finish_chapter())
  if copy.info().place=="Valley war table":copy.advance_chapter()
  assert(copy.info().place=="The Sun Engine")
  assert(copy.import_code(copy.export_code("camp"))=="camp")
  var opening=copy.Outcomes.lines(story,copy.chapter,"opening",copy.story_seen)
  var ending=copy.Outcomes.lines(story,copy.chapter,"closing",copy.story_seen)
  assert(opening.any(func(line):return "south rail" in line.text)==safe)
  assert(ending.any(func(line):return "pass back to the hearing" in line.text)==safe)
  copy.start_battle()
  var relief=copy.enemy_waves.filter(func(wave):return wave.unit.name=="Boiler relief")[0]
  var arrival=7 if safe else 6
  var position=Vector2i(27,21) if safe else Vector2i(32,18)
  assert(relief.turn==arrival and copy.pos(relief.unit)==position)
  copy.turn=arrival-1
  copy.begin_enemy_phase()
  assert(copy.at(position)==null)
  copy.next_player_turn()
  copy.begin_enemy_phase()
  assert(copy.at(position)!=null and copy.at(position).name=="Boiler relief")
 print("PASS: the larder guard’s pass survives Phase Recall and camp transfer, changes the boiler relief’s tile and turn, and brings his testimony to the ending")

func verify_reflector(draft):
 var imported=Draft.new()
 assert(imported.decode(draft.encode()).is_empty() and imported.playtest_problem().is_empty())
 var edition=imported.compile()
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"crown_reflector",58151))
 var control=Vector2i(7,10)
 var moat=Vector2i(11,12)
 var gate=Vector2i(12,4)
 var rhea=game.at(control)
 var lamp=game.Fog.reflector_control(game,rhea)
 assert(lamp.id=="garden_reflector" and game.Fog.signal_lit(game,lamp))
 assert(game.Fog.known(game,moat) and not game.Fog.known(game,gate))
 var snapshot=game.save_data("battle").duplicate(true)
 var change=game.Fog.reflector_preview(game,lamp)
 assert(gate in change.lit and moat in change.shadow and game.save_data("battle")==snapshot)
 var invalid=snapshot.duplicate(true)
 invalid.story_seen.erase(game.site_scene_token(lamp))
 invalid.story_seen.append(game.Fog.turned_token(game.chapter,lamp))
 assert(not game.valid_save(invalid))
 game.trials.flags.fog=false
 assert(game.Fog.swing_reflector(game,rhea).is_empty() and not rhea.acted)
 game.trials.flags.fog=true
 assert(game.Fog.swing_reflector(game,rhea)==lamp and rhea.acted)
 assert(game.Fog.known(game,gate) and not game.Fog.known(game,moat))
 assert(game.Fog.swing_reflector(game,rhea).is_empty())
 assert(game.import_code(game.export_code("battle"))=="battle" and game.Fog.turned(game,lamp))
 var scenery=Scenery.new();scenery.batching_enabled=false
 var field=Node3D.new();root.add_child(field);scenery.landscape(field,game)
 var head=field.get_node("ShutterLamp/SignalLantern")
 assert(is_equal_approx(head.rotation.y,atan2(4.0,-6.0)))
 field.free()
 assert(game.rewind.use(game) and not game.Fog.turned(game,lamp) and game.Fog.known(game,moat))
 assert(game.Fog.swing_reflector(game,game.at(control))==lamp)
 game.next_player_turn()
 assert(game.Fog.swing_reflector(game,game.at(control))==lamp)
 assert(game.Fog.known(game,moat) and not game.Fog.known(game,gate))
 game.story_seen.erase(game.Outcomes.token(9,"quench_workers"))
 game.start_battle()
 assert(not game.Fog.signal_lit(game,lamp) and not game.Fog.turned(game,lamp))
 rhea=game.living("player").filter(func(unit):return unit.id=="rhea")[0]
 rhea.x=control.x;rhea.y=control.y
 assert(game.Fog.swing_reflector(game,rhea).is_empty() and not rhea.acted)
 assert(game.wait_unit(rhea) and game.complete_site_scene(lamp).lit)
 assert(game.Fog.known(game,moat) and not game.Fog.known(game,gate))
 print("PASS: the Crown reflector previews light and fog accurately, opens manually or from the rescued workers, and survives transfer, recall and a return turn")
