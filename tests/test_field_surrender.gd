extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
func _initialize():call_deferred("run")

func surround(game,foe):
 var allies=game.living("player");var actor=allies[0]
 foe.x=4;foe.y=4;actor.x=4;actor.y=3;actor.acted=false
 allies[1].x=5;allies[1].y=4;allies[1].acted=true
 foe.hp=game.Surrender.limit(foe)
 return actor

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty(),draft.playtest_problem())
 var edition=draft.compile()
 var game=Rules.new(edition.content)
 game.chapter=15;game.start_battle()
 var foe=game.units.filter(func(u):return u.name=="Hedgerow bow")[0]
 var actor=surround(game,foe)
 assert(not game.Surrender.can_accept(game,actor,foe))
 game.trials.flags.surrender=true;game.trials.flags.durability=true
 var ally=game.living("player")[1]
 ally.x+=3;assert(not game.Surrender.can_accept(game,actor,foe));ally.x-=3
 foe.hp+=1;assert(not game.Surrender.can_accept(game,actor,foe));foe.hp-=1
 foe.boss=true;assert(not game.Surrender.can_accept(game,actor,foe));foe.boss=false
 foe.parley_id="recruit_arden";assert(not game.Surrender.can_accept(game,actor,foe));foe.erase("parley_id")
 assert(not game.Surrender.accept(game,actor,foe,"arms") and not actor.acted)
 var wave=game.Surrender.next_report(game)
 assert(not wave.is_empty())
 var rng=game.rng.state
 assert(game.Surrender.accept(game,actor,foe,"pass") and game.rng.state==rng and actor.acted)
 assert(foe.hp>0 and foe not in game.units and game.Surrender.reports(game)==[wave])
 assert(not game.Surrender.accept(game,actor,foe,"pass"))
 var branch=draft.Outcomes.lines(edition.story,16,"opening",game.story_seen)
 assert(branch.any(func(line):return "little fan" in line.text))
 var state=JSON.parse_string(JSON.stringify(game.save_data("battle")))
 var copy=Rules.new(edition.content);assert(copy.restore_save(state)=="battle")
 assert(copy.Surrender.reports(copy)[0].unit.id==wave.unit.id)
 copy.turn=wave.turn;copy.phase=wave.phase;copy.bring_in_enemy_waves()
 assert(copy.Surrender.reports(copy).is_empty())
 var wrong=state.duplicate(true);wrong.surrenders[wave.unit.id]={"terms":"pass"}
 assert(not game.valid_save(wrong))
 game.start_battle()
 assert(game.surrenders.is_empty() and not game.story_seen.has(game.Surrender.story_token(15,"pass")))
 game.trials.flags.convoy=true;game.trials.flags.treasure=true
 game.chapter=16;game.start_battle()
 foe=game.units.filter(func(u):return u.name=="Kiln door guard")[0]
 actor=surround(game,foe)
 game.Wear.spend(game,foe)
 var kit=game.Supply.record(foe,foe.item)
 var key_site=game.Treasure.held_keys(game,foe)[0]
 assert(game.Surrender.accept(game,actor,foe,"arms"))
 assert(game.Treasure.key_token(game,key_site) in game.story_seen and game.convoy.is_empty())
 state=JSON.parse_string(JSON.stringify(game.save_data("battle")))
 var forged=state.duplicate(true);forged.surrenders[foe.id].kit.id="tempered_sword";assert(not game.valid_save(forged))
 assert(copy.restore_save(state)=="battle" and copy.convoy.is_empty())
 copy.trials.flags.convoy=false;copy.trials.flags.surrender=false
 for enemy in copy.living("enemy"):enemy.hp=0
 assert(copy.result()=="victory");copy.finish_chapter()
 assert(copy.convoy.stored.size()==1 and copy.convoy.stored[0].id==kit.id and copy.convoy.stored[0].uses==kit.uses and copy.surrenders.is_empty())
 var camp=copy.save_data("camp").duplicate(true)
 assert(copy.restore_save(camp)=="camp" and copy.convoy.stored.size()==1 and copy.convoy.stored[0].id==kit.id and copy.convoy.stored[0].uses==kit.uses)
 assert(game.trials.restart(game));game.start_battle()
 assert(game.surrenders.is_empty() and game.convoy.is_empty())
 await check_commands(edition.content)
 print("PASS: supported capture, immunity, one-third threshold, no death, reserve disclosure, story, chest keys, victory-only weapon recovery, retry and battle/camp save migration")
 quit()

func check_commands(content):
 var app=load("res://main.tscn").instantiate()
 app.settings_path=""
 app.save_path="/private/tmp/poem-surrender-%d.json"%Time.get_ticks_usec()
 root.add_child(app);await process_frame
 app.game=Rules.new(content);app.game.chapter=15
 app.game.trials.flags.surrender=true;app.game.trials.flags.convoy=true
 app.game.start_battle();app.preferences.values.auto_end=false
 var foe=app.game.units.filter(func(u):return u.name=="Hedgerow bow")[0]
 app.selected=surround(app.game,foe);app.make_map();app.show_battle()
 var offer=app.side.find_children("*","Button",true,false).filter(func(b):return b.text=="Offer terms to "+foe.name)
 assert(offer.size()==1);offer[0].pressed.emit()
 assert(app.screen=="surrender")
 var choices=app.ui.find_children("*","Button",true,false)
 assert(choices.any(func(b):return b.text.begins_with("Impound ")))
 choices.filter(func(b):return b.text=="Grant safe conduct")[0].pressed.emit()
 assert(app.screen=="battle" and foe not in app.game.units)
 var ledger=app.side.find_children("*","Button",true,false).filter(func(b):return b.text=="Reserve reports")
 assert(ledger.size()==1);ledger[0].pressed.emit()
 assert(app.screen=="reserve_reports")
 var wave=app.game.Surrender.reports(app.game)[0]
 var report=app.ui.find_children("*","Button",true,false).filter(func(b):return b.text==app.game.Surrender.report_line(wave))
 assert(report.size()==1);report[0].pressed.emit()
 assert(app.screen=="battle" and app.cursor_tile==app.game.pos(wave.unit))
 await preload("helpers/game_shutdown.gd").dispose(app)
 await process_frame
