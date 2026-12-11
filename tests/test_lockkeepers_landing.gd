extends SceneTree

const Draft=preload("res://scripts/campaign_draft.gd")
const Rules=preload("res://scripts/rules.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
const PRIOR_SIGNATURE="06b8c24f80706f3ad0a44cf2a0ae4bdddae9b77791e4a6e8c20b16546294fa53"
const BANK=[Vector2i(19,13),Vector2i(20,13)]

func _initialize():call_deferred("run")

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 var weir=draft.index_for("pale_weir")
 var abbey=draft.index_for("witness")
 var token=Rules.Outcomes.token(weir,"tail_brake")
 var portable=Draft.new()
 assert(portable.decode(draft.encode()).is_empty() and portable.playtest_problem(abbey).is_empty())
 var edited=portable.compile().content.chapters[abbey]
 assert(Rules.forward_approach(edited,[token]).positions.map(Rules.Winch.point)==BANK)

 var app=load("res://main.tscn").instantiate()
 app.settings_path="";app.save_path="/private/tmp/poem-lockkeepers-%d.json"%Time.get_ticks_usec()
 root.add_child(app);await process_frame
 var edition=app.roads_between_campaign()
 for scenario in [[false,false],[true,false],[true,true]]:
  var operated: bool=scenario[0]
  var split: bool=scenario[1]
  var game=Rules.new(edition.content)
  game.new_campaign(true);game.chapter=weir
  game.trials.flags.tactical_rewind=true
  game.trials.flags.route_choices=split
  if split:game.story_seen.append(Rules.Forks.token(draft.index_for("measures"),0))
  game.start_battle()
  var leader=game.living("player").filter(func(unit):return unit.id=="lyra")[0]
  if operated:
   leader.x=27;leader.y=17
   assert(game.wait_unit(leader))
   var brake=game.pending_site_scenes().filter(func(site):return site.id=="tail_brake")[0]
   game.complete_site_scene(brake)
   assert(token in game.story_seen)
  defeat_map(game,leader)
  if game.chapter<abbey:
   game.start_battle()
   defeat_map(game,game.living("player").filter(func(unit):return unit.id=="lyra")[0])
  assert(game.chapter==abbey)
  assert(not game.forward_approach(game.info(),game.story_seen,token).is_empty()==operated)
  var lines=Rules.Outcomes.lines(edition.story,abbey,"opening",game.story_seen)
  assert(lines.any(func(line):return line.text.contains("two dry coats"))==operated)
  var earlier=game.save_data("camp").duplicate(true);earlier.campaign_id=PRIOR_SIGNATURE
  assert(game.restore_save(earlier)=="camp" and (token in game.story_seen)==operated)
  game.start_battle()
  var field=Node3D.new();root.add_child(field)
  app.scenery.ReadingDesks.fixtures(app.scenery,field,game)
  assert(field.has_node("LockkeepersLanding")==operated)
  assert(game.terrain(Vector2i(18,13))=="~","The mooring does not become a playable bridge")
  field.free()

 var game=Rules.new(edition.content)
 assert(Debug.start(game,"scribe_lockkeepers_landing",Rules.DEFAULT_COMBAT_SEED))
 app.game=game;app.story=edition.story;app.show_formation();await process_frame
 var board=app.ui.find_child("FormationBoard",true,false)
 var initial_tiles=board.start_tiles.duplicate()
 var before=game.save_data("camp").duplicate(true)
 var landing=app.ui.find_child("FormationForwardApproach",true,false)
 assert(landing.text=="Lockkeepers’ landing")
 landing.button_pressed=true
 assert(game.save_data("camp")==before and board.start_tiles.slice(0,4)==initial_tiles.slice(0,4))
 assert(board.start_tiles.slice(4).map(Rules.Winch.point)==BANK)
 app.ui.find_child("ApplyFormation",true,false).pressed.emit()
 assert(game.forward_deployment and game.forward_approach_token==token)
 game.start_battle()
 var sable=game.at(BANK[0]);var bram=game.at(BANK[1])
 assert(sable.id=="recruit_sable" and bram.id=="bram" and game.at(Vector2i(6,2)).id=="lyra")
 assert(game.reachable(sable).has(Vector2i(19,9)),"The landing lets Sable cover the annex on her first turn")
 assert(game.move_unit(sable,Vector2i(19,9)) and game.wait_unit(sable))
 var copy=Rules.new(edition.content)
 assert(copy.import_code(game.export_code("battle"))=="battle" and copy.forward_approach_token==token)
 assert(copy.at(Vector2i(19,9)).id=="recruit_sable" and copy.at(BANK[1]).id=="bram")
 assert(copy.rewind.use(copy) and copy.at(BANK[0]).id=="recruit_sable")
 assert(copy.enemy_waves.any(func(wave):return wave.unit.name=="Ferry warrant runner" and wave.turn==3))

 # The chart and the deployed army see the same promised crossings, even
 # when the campaign's authored terrain has water at both approaches.
 var beacon=draft.index_for("beacon")
 var promised=[Vector2i(17,9),Vector2i(17,13),Vector2i(18,13)]
 for opened in [false,true]:
  var camp=Rules.new(edition.content)
  assert(Debug.start(camp,"scribe_lockkeepers_landing",Rules.DEFAULT_COMBAT_SEED))
  if opened:
   for lamp in Rules.Fog.relay_sites(edition.content.chapters[beacon]):
    camp.story_seen.append(camp.site_scene_token(lamp,beacon))
   camp.story_seen.append(Rules.Fog.relay_token(beacon))
   camp.story_seen.append(Rules.Outcomes.token(beacon,"runa_wickkeeper"))
  app.game=camp;app.show_formation();await process_frame
  board=app.ui.find_child("FormationBoard",true,false)
  var live=Rules.new(edition.content)
  assert(live.restore_save(camp.save_data("camp"))=="camp")
  live.start_battle()
  for tile in promised:
   assert(board.chapter.map[tile.y][tile.x]=="~")
   assert(board.terrain_at(tile)==live.terrain(tile) and board.terrain_at(tile)==("=" if opened else "~"))
   if opened:assert(board.bridge_axis(tile)==Vector2i.RIGHT)
  board.set_focus_starts(true)
  board.set_all_reach(true)
  assert(board.terrain_at(promised[0])==live.terrain(promised[0]) and camp.units.is_empty())
 await Shutdown.dispose(app)
 print("PASS: the Pale Weir brake earns the two-slot abbey landing through either campaign sequence, with launch art, ordinary reserve pressure, editor transfer, old saves and Phase Recall")
 print("PASS: the formation chart matches three earned bridge tiles in the live field and preserves the unopened camp")
 quit()

func defeat_map(game,leader):
 for unit in game.living("enemy"):unit.hp=0
 game.enemy_waves.clear()
 var objective=game.objective_position()
 leader.x=objective.x;leader.y=objective.y
 assert(game.result()=="victory" and game.finish_chapter())
