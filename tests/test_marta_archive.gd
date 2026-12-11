extends SceneTree

const Draft=preload("res://scripts/campaign_draft.gd")
const Rules=preload("res://scripts/rules.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
const PREVIOUS="5828669c47d324883cbe8945b7a9634ca6bd6e6a965205fa7b84612eab283767"
const ID="marta_intake"
const PEN=Vector2i(28,19)
const SHELTER=Vector2i(28,16)

func _initialize():call_deferred("run")

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 var archive=draft.index_for("archive");var finale=draft.index_for("council_roads")
 var weir=draft.index_for("pale_weir")
 var taken=Rules.Outcomes.token(weir,"@detained_feeder_gauge_house")
 var saved=Rules.Outcomes.token(archive,ID)
 var portable=Draft.new()
 assert(portable.decode(draft.encode()).is_empty() and portable.playtest_problem(archive).is_empty())
 var app=load("res://main.tscn").instantiate()
 app.settings_path="";app.save_path="/private/tmp/poem-marta-archive-%d.json"%Time.get_ticks_usec()
 root.add_child(app);await process_frame
 var edition=app.roads_between_campaign()
 var content=edition.content
 var marta=site_in(content.chapters[archive])
 assert(marta.opening_detention=={"token":taken,"seen":true})
 assert(site_in(portable.compile().content.chapters[archive]).opening_detention==marta.opening_detention)
 var game=Rules.new(content)
 assert(Debug.start(game,"pale_gauge_keeper",Rules.DEFAULT_COMBAT_SEED))
 for turn in 6:
  game.begin_enemy_phase();game.next_player_turn()
 assert(taken in game.story_seen,"Leaving the feeder approach unguarded records Marta’s actual detention")
 game.chapter=archive;game.start_battle()
 assert(game.Civilians.detained(game).map(func(site):return site.id)==[ID])
 assert(game.Civilians.position(game,marta)==PEN and game.Civilians.destination(game,marta)==SHELTER)
 assert(Rules.Outcomes.lines(edition.story,archive,"opening",game.story_seen).any(func(line):return "washerwoman" in line.text))

 var absent=Rules.new(content)
 absent.chapter=archive;absent.trials.flags.civilians=true
 absent.story_seen.append(Rules.Outcomes.token(weir,"feeder_gauge_house"))
 absent.start_battle()
 assert(absent.Civilians.outside_shelter(absent).all(func(site):return site.id!=ID))
 var old=absent.save_data("battle").duplicate(true);old.campaign_id=PREVIOUS
 assert(absent.restore_save(old)=="battle" and absent.Civilians.detained(absent).is_empty())
 var both=Rules.new(content);both.chapter=archive;both.trials.flags.civilians=true
 both.story_seen.assign([taken,Rules.Outcomes.token(archive-1,"@detained_procession_reader")])
 both.start_battle()
 assert(both.Civilians.detained(both).map(func(site):return site.id)==["anwen_vault",ID])

 assert(Debug.start(game,"archive_marta",Rules.DEFAULT_COMBAT_SEED))
 var opening=game.export_code("battle")
 var sable=game.at(PEN+Vector2i.DOWN)
 assert(sable.id=="recruit_sable" and game.move_unit(sable,PEN) and game.Civilians.release(game,sable,marta))
 assert(game.Civilians.position(game,marta)==PEN and not game.Civilians.is_held(game,marta))
 var restored=Rules.new(content)
 assert(restored.import_code(game.export_code("battle"))=="battle" and restored.Civilians.position(restored,marta)==PEN)
 assert(restored.rewind.use(restored) and restored.Civilians.is_held(restored,marta))
 for step in range(1,4):
  game.begin_enemy_phase()
  var updates=game.next_player_turn().filter(func(move):return move.id==ID)
  assert(updates.size()==1 and updates[0].to==PEN+Vector2i.UP*step)
  assert(updates[0].status==("safe" if step==3 else "moving"))
 assert(saved in game.story_seen)
 var untreated=Rules.new(content)
 assert(untreated.import_code(opening)=="battle")
 for branch in [game,untreated]:
  for foe in branch.living("enemy"):
   if foe.get("boss",false):foe.hp=0
  assert(branch.result()=="victory" and branch.finish_chapter() and branch.chapter==finale)
  var lines=Rules.Outcomes.lines(edition.story,finale,"opening",branch.story_seen)
  assert(lines.any(func(line):return "sixth bell" in line.text)==(branch==game))
  branch.start_battle()
  var wave=branch.enemy_waves.filter(func(entry):return entry.unit.name=="Granite surgeons")[0]
  assert(wave.turn==(6 if branch==game else 4) and branch.pos(wave.unit)==Vector2i(38,6))
 await Shutdown.dispose(app)
 print("PASS: detention at Pale Weir creates Marta’s Archive rescue, which can coexist with Anwen and delays the Granite surgeons only after safe arrival. Editor transfer, prior saves and Phase Recall preserve the chain.")
 quit()

func site_in(level: Dictionary) -> Dictionary:
 return Rules.Civilians.holding_sites(level).filter(func(site):return site.id==ID)[0]
