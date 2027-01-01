extends SceneTree

const Draft=preload("res://scripts/campaign_draft.gd")
const Rules=preload("res://scripts/rules.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const PEN=Vector2i(10,7)

func _initialize():call_deferred("run")

func prepared(content: Dictionary):
 var game=Rules.new(content)
 assert(Debug.start(game,"kiln_tally_pen",43210))
 return game

func late_escort(game,index: int) -> int:
 game.chapter=index
 game.start_battle()
 var waves=game.enemy_waves.filter(func(wave):return wave.unit.name=="Late escort")
 assert(waves.size()==1)
 return waves[0].turn

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 var copy=Draft.new()
 assert(copy.decode(draft.encode()).is_empty())
 assert(copy.playtest_problem().is_empty(),copy.playtest_problem())
 var edition=copy.compile()
 verify_book_choices(edition.content)
 var game=prepared(edition.content)
 var kiln=copy.index_for("kiln")
 var measures=copy.index_for("measures")
 var pella=game.Civilians.detained(game)[0]
 assert(game.chapter==kiln and pella.id=="pella" and game.Civilians.position(game,pella)==PEN)
 assert(pella not in game.Civilians.active(game) and pella in game.Civilians.outside_shelter(game))
 var detained=game.export_code("battle")
 assert(game.import_code(detained)=="battle" and game.Civilians.is_held(game,pella))
 var invalid=game.save_data("battle").duplicate(true)
 invalid.story_seen.erase(game.Civilians.taken(kiln,pella.id))
 assert(not game.valid_save(invalid))
 invalid=game.save_data("battle").duplicate(true)
 invalid.story_seen.append(game.Civilians.held(kiln,pella.id))
 assert(not game.valid_save(invalid))
 var meret=game.at(PEN)
 assert(meret.id=="recruit_meret")
 game.trials.flags.civilians=false
 assert(not game.Civilians.release(game,meret,pella) and not meret.acted)
 game.trials.flags.civilians=true
 assert(game.Civilians.release(game,meret,pella) and meret.acted)
 assert(game.story_seen.count(game.Civilians.freed(kiln,pella.id))==1 and not game.Civilians.is_held(game,pella))
 assert(game.Civilians.position(game,pella)==PEN and pella in game.Civilians.active(game))
 assert(game.import_code(game.export_code("battle"))=="battle" and pella in game.Civilians.active(game))
 assert(game.rewind.use(game) and pella in game.Civilians.detained(game))
 meret=game.at(PEN)
 assert(game.Civilians.release(game,meret,pella))
 for step in 16:
  if pella not in game.Civilians.active(game):break
  var tile=game.Civilians.position(game,pella)
  meret.x=tile.x;meret.y=tile.y
  game.Civilians.advance(game)
 assert(game.site_scene_token(pella) in game.story_seen and game.Civilians.outside_shelter(game).is_empty())
 assert(game.Outcomes.lines(edition.story,measures,"closing",game.story_seen).any(func(line):return "pen" in line.text))
 assert(late_escort(game,measures)==6)
 game=prepared(edition.content)
 game.units.filter(func(unit):return unit.get("boss",false))[0].hp=0
 assert(game.result()=="victory" and game.finish_chapter())
 assert(game.Civilians.taken(kiln,pella.id) in game.story_seen and game.Civilians.held(kiln,pella.id) not in game.story_seen)
 assert(game.Outcomes.lines(edition.story,measures,"closing",game.story_seen).any(func(line):return "confiscated" in line.text))
 assert(late_escort(game,measures)==4)
 print("PASS: Pella’s detention, release and escort survive transfer and recall. Shelter delays the Late escort, while victory with Pella held keeps the detention outcome.")
 quit()

func verify_book_choices(content: Dictionary):
 var game=Rules.new(content)
 assert(Debug.start(game,"kiln_night_watch",43210))
 assert(game.trials.release_rules and game.trials.flags.hard_campaign and game.turn==4)
 assert(game.valid_save(game.save_data("battle")))
 var desk=Vector2i(9,7)
 var site=game.site_events_at(desk)[0]
 var sable=game.at(Vector2i(9,8))
 assert(sable.id=="recruit_sable" and game.move_unit(sable,desk))
 assert(game.site_action_label(site)=="Send the book" and game.wait_unit(sable))
 assert(game.complete_site_scene(site).intercepted=="Night watch")
 assert(game.Civilians.release(game,game.at(PEN),game.Civilians.detained(game)[0]))
 assert(game.rewind.use(game) and game.Civilians.detained(game).size()==1)
 game.begin_enemy_phase()
 game.next_player_turn()
 assert(game.living("enemy").any(func(enemy):return enemy.name=="Night watch"))
 sable=game.at(Vector2i(9,8))
 assert(game.move_unit(sable,desk) and game.site_action_label(site)=="Copy the cargo list")
 assert(game.wait_unit(sable) and game.complete_site_scene(site).visited_late)
 assert(game.valid_save(game.save_data("battle")))
 var camp=Rules.new(content)
 assert(Debug.start(camp,"quay_grain_landing",43210))
 assert(camp.trials.release_rules and camp.trials.flags.hard_campaign)
 assert(camp.valid_save(camp.save_data("camp")))
 camp.forward_deployment=true
 assert(camp.deployment_approach().name=="Grain landing")
 camp.start_battle()
 assert(camp.at(Vector2i(15,8)).id=="sera" and camp.at(Vector2i(16,9)).id=="recruit_meret")
 assert(camp.enemy_waves.any(func(wave):return wave.unit.name=="Contract swords" and wave.turn==3))
 assert(camp.valid_save(camp.save_data("battle")))
 print("PASS: the release setups support the watch deadline, Pella’s release, the late cargo copy and both grain landing slots")
