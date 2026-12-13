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
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"measures_south_court",Rules.DEFAULT_COMBAT_SEED))
 assert(game.board_size()==Vector2i(36,23) and game.valid_save(game.save_data("battle")))
 assert(game.capture_tiles()==[Vector2i(13,2),Vector2i(6,3)] and game.standard_hold_required(game.info()))
 var level=game.info().duplicate(true)
 for y in range(11):level.map[y]=level.map[y].substr(0,9)+"#"+level.map[y].substr(10)
 assert(draft.route_from_deployment(level,game.objective_position()),"The south court can reach the east standard with the inner galleries closed")
 assert(draft.route_between(level,game.Courier.destination(game),[game.objective_position()]))
 var records=Vector2i(18,7)
 var site=game.site_events_at(records)[0]
 var meret=game.living("player").filter(func(unit):return unit.id=="recruit_meret")[0]
 assert(game.move_unit(meret,records) and game.pending_site_scenes().is_empty())
 assert(game.wait_unit(meret) and site in game.pending_site_scenes())
 game.complete_site_scene(site)
 var witness=draft.index_for("witness")
 var resumed=Rules.new(edition.content)
 assert(resumed.import_code(game.export_code("battle"))=="battle")
 assert(resumed.site_events_at(records).is_empty() and game.site_scene_token(site) in resumed.story_seen)
 assert(Draft.Outcomes.lines(edition.story,witness,"opening",resumed.story_seen).any(func(line):return "Three drivers wait" in line.text))

 var jory=game.living("player").filter(func(unit):return unit.id=="recruit_jory")[0]
 var bailiff=game.living("enemy").filter(func(unit):return unit.name=="Seal-yard bailiff")[0]
 assert(game.move_unit(jory,Vector2i(15,13)) and game.can_attack(jory,bailiff))
 var scenery=Scenery.new();scenery.batching_enabled=false
 var map=Node3D.new();root.add_child(map);scenery.landscape(map,game)
 assert(map.get_node("WatchListDesk").position.distance_to(Vector3(17.75,0,6.82))<.01)
 assert(map.get_node("WatchListDesk").has_node("WatchList"))
 assert(map.find_children("SealYardBoundary*","Node3D",false,false).size()>20)
 assert(map.find_children("DeliveryStoreroom*","Node3D",false,false).size()==2)
 var context=scenery.combat_context(game,jory,bailiff)
 assert(context.measures_south_court)
 var arena=Node3D.new();root.add_child(arena);scenery.battle_landscape(arena,Vector3.ZERO,context)
 assert(arena.get_node("WatchListDesk").has_node("Inkpot") and arena.has_node("CountersealOffice"))
 map.free();arena.free()

 var sera=game.living("player").filter(func(unit):return unit.id=="sera")[0]
 sera.x=13;sera.y=2
 game.begin_enemy_phase()
 assert(game.standard_hold_turn==1 and game.result().is_empty())
 game.next_player_turn()
 assert(game.result()=="victory")
 resumed.trials.flags.courier=true
 var runner=resumed.living("player").filter(func(unit):return unit.id=="recruit_jory")[0]
 runner.x=13;runner.y=2
 assert(resumed.Courier.take_action(resumed,runner) and resumed.Courier.carrying(resumed,runner))
 assert(resumed.result().is_empty())
 print("PASS: House of Measures has a southern approach to both standards and the receiving desk, still requires a full enemy phase, and keeps the clerk’s watch list through a save")
 verify_delivery_yard(edition,draft)
 verify_combat_wicket(edition)
 verify_records_stair(edition)
 quit()

func verify_records_stair(edition: Dictionary):
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"measures_records_stair",Rules.DEFAULT_COMBAT_SEED))
 var exit=game.Withdrawal.exit_tile(game)
 var scenery=Scenery.new();scenery.batching_enabled=false
 var map=Node3D.new();root.add_child(map);scenery.landscape(map,game)
 var stair=map.get_node("RecordsStair")
 assert(Vector2i(int(stair.position.x),int(stair.position.z))==exit)
 assert(stair.get_node("StoneTread0").global_position.z<-.35)
 assert(stair.get_node("StoneTread4").global_position.y>stair.get_node("StoneTread0").global_position.y+.4)
 assert(stair.get_node("StairArch").global_position.z<-1.5 and game.terrain(exit)==".")
 var pell=game.Withdrawal.commander(game)
 var sable=game.at(Vector2i(19,0))
 var close=scenery.combat_context(game,pell,sable)
 var reverse=scenery.combat_context(game,pell,sable,-1.0)
 assert(close.has("measures_stair_x") and is_equal_approx(close.measures_stair_x,-reverse.measures_stair_x))
 assert(not scenery.combat_context(game,{"x":12,"y":8},{"x":12,"y":9}).has("measures_stair_x"))
 var arena=Node3D.new();root.add_child(arena);scenery.battle_landscape(arena,Vector3.ZERO,close)
 assert(arena.get_node("RecordsStair").position.is_equal_approx(Vector3(close.measures_stair_x,0,-5.7)))
 assert(arena.has_node("RecordsStair/StairArch"))
 map.free();arena.free()
 game.info().fog_enabled=true;game.trials.flags.fog=true
 var authored_exit=Vector2i(game.board_size().x-1,6)
 game.info().commander_withdrawal.exit=[authored_exit.x,authored_exit.y]
 var draft_map=Node3D.new();root.add_child(draft_map);scenery.landscape(draft_map,game)
 stair=draft_map.get_node("RecordsStair")
 var arch=stair.get_node("StairArch")
 assert(arch.global_position.x>authored_exit.x+1.5 and is_equal_approx(arch.global_position.z,float(authored_exit.y)))
 assert(arch.material_override.get_shader_parameter("field_scenery_fog"))
 draft_map.free()
 print("PASS: the Records stair follows the authored exit and fog, and nearby combat shows it from either side")

func verify_combat_wicket(edition: Dictionary):
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"measures_south_court",Rules.DEFAULT_COMBAT_SEED))
 game.trials.flags.engineering=true;game.trials.flags.tactical_rewind=true
 var scene=game.info().site_scenes.filter(func(site):return site.id=="clerks_wicket")[0]
 var engineer=game.living("player").filter(func(unit):return unit.id=="recruit_meret")[0]
 var a=game.living("player").filter(func(unit):return unit.id=="sera")[0]
 var b=game.living("enemy").filter(func(unit):return unit.name=="Delivery-yard bow")[0]
 game.FieldAssists.place(game,engineer,Vector2i(22,9))
 game.FieldAssists.place(game,a,Vector2i(23,9))
 game.FieldAssists.place(game,b,Vector2i(25,9))
 assert(game.can_attack(a,b))
 game.rewind.begin_phase(game)
 var scenery=Scenery.new();scenery.batching_enabled=false
 var closed=scenery.combat_context(game,a,b)
 assert(closed.measures_wicket.x<0 and not closed.measures_wicket.open)
 verify_wicket_leaf(scenery,closed,false)
 assert(game.wait_unit(engineer))
 var opening=game.complete_site_scene(scene)
 assert(opening.has("opened") and game.Winch.point(opening.opened)==Vector2i(21,9),str(opening))
 var open=scenery.combat_context(game,a,b)
 assert(open.measures_wicket.open and open.measures_wicket.x==closed.measures_wicket.x)
 verify_wicket_leaf(scenery,open,true)
 var reverse=scenery.combat_context(game,a,b,-1.0)
 assert(reverse.measures_wicket.open and is_equal_approx(reverse.measures_wicket.x,-open.measures_wicket.x))
 var resumed=Rules.new(edition.content)
 assert(resumed.import_code(game.export_code("battle"))=="battle")
 assert(scenery.combat_context(resumed,resumed.at(Vector2i(23,9)),resumed.at(Vector2i(25,9))).measures_wicket.open)
 assert(resumed.rewind.use(resumed))
 assert(not scenery.combat_context(resumed,resumed.at(Vector2i(23,9)),resumed.at(Vector2i(25,9))).measures_wicket.open)
 assert(not scenery.combat_context(game,a,{"x":32,"y":9}).has("measures_wicket"))
 print("PASS: the clerk’s wicket and its stamped cord follow the field state, save, Phase Recall and both camera directions")

func verify_wicket_leaf(scenery,context: Dictionary,opened: bool):
 var arena=Node3D.new();root.add_child(arena)
 scenery.battle_landscape(arena,Vector3.ZERO,context)
 var gate=arena.get_node("ClerksWicket")
 assert(is_equal_approx(gate.position.x,context.measures_wicket.x))
 assert(gate.position.z<-5.0 and arena.has_node("WicketThreshold"))
 var leaf=gate.get_node("WicketLeaf")
 assert(is_equal_approx(leaf.rotation.y,PI*.5 if opened else 0.0))
 assert(leaf.has_node("StampedCord")!=opened)
 arena.free()

func verify_delivery_yard(edition: Dictionary,draft):
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"measures_delivery_yard",Rules.DEFAULT_COMBAT_SEED))
 var local=Vector2i(6,3)
 var primary=game.objective_position()
 var meret=game.at(Vector2i(25,17))
 var sable=game.at(Vector2i(14,2))
 var shelf=game.Armory.sites(game.info())[0]
 for lane in [4,13]:
  var level=game.info().duplicate(true)
  for y in level.map.size():
   if y!=lane:level.map[y]=level.map[y].substr(0,21)+"#"+level.map[y].substr(22)
  assert(draft.route_from_deployment(level,game.Armory.point(shelf)),"Each delivery gate can reach the shelf")
 assert(game.standard_claim(local)=="local" and game.local_companies()[local]=="Outer Pilots")
 assert(game.standard_claim(primary)=="unheld")
 var reserve=game.living("enemy")[1]
 var original=game.pos(reserve)
 reserve.x=local.x;reserve.y=local.y
 assert(not game.ally_holds_standard(local),"An enemy can still contest the pilots’ standard")
 reserve.x=original.x;reserve.y=original.y
 var pilot_order=game.Outcomes.token(draft.index_for("quay"),"outer_berth_order")
 game.story_seen.erase(pilot_order)
 assert(game.local_companies().is_empty())
 game.story_seen.append(pilot_order)
 assert(not game.Armory.can_buy(game,meret,shelf,"solace_staff"))
 var before=game.Workshop.ingots(game)
 assert(game.move_unit(meret,game.Armory.point(shelf)) and game.Armory.buy(game,meret,shelf,"solace_staff"))
 assert(meret.acted and game.Workshop.ingots(game)==before-1 and game.Supply.owns(game,meret,"solace_staff"))
 var scenery=Scenery.new();var arena=Node3D.new();root.add_child(arena)
 var context=scenery.combat_context(game,meret,game.at(Vector2i(28,14)))
 assert(context.measures_delivery_yard)
 scenery.battle_landscape(arena,Vector3.ZERO,context)
 assert(arena.get_node("DeliveryStoreroom").has_node("SealedDelivery"))
 arena.free()
 assert(game.move_unit(sable,primary) and game.wait_unit(sable))
 assert(game.result().is_empty())
 game.begin_enemy_phase()
 assert(game.at(Vector2i(29,19)).name=="Bonded yard relief" and game.standard_hold_turn==5)
 game.next_player_turn()
 assert(game.result()=="victory")
 var loaded=Rules.new(edition.content)
 assert(loaded.import_code(game.export_code("battle"))=="battle" and loaded.result()=="victory")
 assert(loaded.local_companies()==game.local_companies())
 var lines=game.Outcomes.lines(edition.story,draft.index_for("pale_weir"),"opening",loaded.story_seen)
 assert(lines.any(func(line):return line.text.contains("little square pan")))
 print("PASS: the Outer Pilots secure the west scales, the shelf spends one action and ingot, and the saved receipt changes Pale Weir’s opening")
