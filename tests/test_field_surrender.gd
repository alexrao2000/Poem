extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
func _initialize():call_deferred("run")

func fixture_save(label: String) -> String:
 var directory=OS.get_environment("POEM_SURRENDER_TEST_WORKSPACE")
 if directory.is_empty():directory="/private/tmp"
 return directory.path_join("poem-%s-%d.json"%[label,Time.get_ticks_usec()])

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
 await check_ceasefire(edition)
 check_named_pass(draft,edition)
 print("PASS: supported capture, immunity, one-third threshold, no death, reserve disclosure, story, chest keys, victory-only weapon recovery, retry and battle/camp save migration")
 quit()

func check_named_pass(draft,edition: Dictionary):
 const CHAPTER=16
 const KEY="granary_surgeon"
 const OLD_CAMPAIGN="62416e63685e79b578a78df201a711d7b431aa2142bb066bf68557d639300b84"
 var content=edition.content.duplicate(true)
 content.prior_charter_signatures=[OLD_CAMPAIGN]
 var level=draft.data.chapters[CHAPTER].level
 var surgeon_entry=level.enemies[3]
 var other_entry=level.enemies[2]
 var quote: String=surgeon_entry[Rules.Surrender.TERMS_LINE]
 var event=Rules.Surrender.NAMED_PASS+KEY
 var token=Rules.Outcomes.token(CHAPTER,event)
 assert(surgeon_entry[Rules.Surrender.PASS_KEY]==KEY)
 assert(Rules.Outcomes.branches(draft.data,CHAPTER+1,"opening").any(func(branch):
  return branch.event==event and "Granary surgeon" in branch.label))
 other_entry[Rules.Surrender.PASS_KEY]=KEY
 assert("unique safe conduct key" in draft.playtest_problem())
 other_entry.erase(Rules.Surrender.PASS_KEY)
 level.enemies[0][Rules.Surrender.PASS_KEY]="olt"
 assert("regular enemy" in draft.playtest_problem())
 level.enemies[0].erase(Rules.Surrender.PASS_KEY)
 surgeon_entry[Rules.Surrender.TERMS_LINE]=quote+"\n"
 assert("one line" in draft.playtest_problem())
 surgeon_entry[Rules.Surrender.TERMS_LINE]=quote
 assert(edition.content.chapters[CHAPTER].enemies[3][Rules.Surrender.TERMS_LINE]==quote)

 for terms in [Rules.Surrender.PASS,Rules.Surrender.ARMS,"other_pass"]:
  var game=Rules.new(content)
  assert(Debug.start(game,"kiln_surgeon_pass",583143))
  var surgeon=game.at(Vector2i(12,4))
  var sparing=terms==Rules.Surrender.PASS
  var foe=game.at(Vector2i(6,5)) if terms=="other_pass" else surgeon
  var actor=surround(game,foe) if terms=="other_pass" else game.at(Vector2i(13,4))
  assert(game.Surrender.accept(game,actor,foe,Rules.Surrender.PASS if terms=="other_pass" else terms))
  assert((token in game.story_seen)==sparing)
  assert(Rules.Outcomes.lines(edition.story,CHAPTER,"closing",game.story_seen).any(func(line):return "cooling rack" in line.text)==sparing)
  var saved=game.save_data("battle").duplicate(true)
  var restored=Rules.new(content)
  if sparing:
   saved.story_seen.erase(token)
   saved.campaign_id=OLD_CAMPAIGN
   saved.rewind.opening.campaign_id=OLD_CAMPAIGN
   assert(restored.restore_save(saved)=="battle" and token in restored.story_seen)
   assert(restored.rewind.use(restored) and token not in restored.story_seen and restored.at(Vector2i(12,4)).id=="enemy_3")
   restored.start_battle()
   assert(token not in restored.story_seen)
  else:
   saved.story_seen.append(token)
   assert(not restored.valid_save(saved))

  var olt=game.at(Vector2i(12,5))
  if terms=="other_pass":olt.hp=0
  else:game.combat(game.at(Vector2i(13,5)),olt)
  assert(game.result()=="victory" and game.finish_chapter())
  assert(game.chapter==CHAPTER+1)
  assert(restored.import_code(game.export_code("camp"))=="camp")
  var opening=Rules.Outcomes.lines(edition.story,restored.chapter,"opening",restored.story_seen)
  assert(opening.any(func(line):return "salt shed" in line.text)==sparing)
  restored.start_battle()
  var wave=restored.enemy_waves.filter(func(entry):return entry.unit.name=="Road patrol")[0]
  assert(wave.turn==(5 if sparing else 4) and restored.pos(wave.unit)==Vector2i(0,4))
  restored.turn=4;restored.phase="enemy";restored.bring_in_enemy_waves()
  assert((restored.at(Vector2i(0,4))==null)==sparing)
  restored.turn=5;restored.bring_in_enemy_waves()
  assert(restored.at(Vector2i(0,4)).name=="Road patrol")
 print("PASS: named safe conduct authoring, active save migration, Phase Recall, and the surgeon’s two different arrival turns at Lantern Quay")

func check_commands(content):
 var app=load("res://main.tscn").instantiate()
 app.settings_path=""
 app.save_path=fixture_save("surrender")
 root.add_child(app);await process_frame
 app.game=Rules.new(content);app.game.chapter=15
 app.game.trials.flags.surrender=true;app.game.trials.flags.convoy=true
 app.game.start_battle();app.game.action_saves=true;app.preferences.values.auto_end=false
 var foe=app.game.units.filter(func(u):return u.name=="Hedgerow bow")[0]
 app.selected=surround(app.game,foe);app.make_map();app.show_battle()
 assert(not app.markers.has_node("CrossingReserveApproaches"))
 var offer=app.side.find_children("*","Button",true,false).filter(func(b):return b.text=="Offer terms to "+foe.name)
 assert(offer.size()==1);offer[0].pressed.emit()
 assert(app.screen=="surrender")
 var choices=app.ui.find_children("*","Button",true,false)
 assert(choices.any(func(b):return b.text.begins_with("Impound ")))
 var prisoner=app.unit_nodes[foe.id]
 var start: Vector3=prisoner.position
 choices.filter(func(b):return b.text=="Grant safe conduct")[0].pressed.emit()
 assert(app.screen=="battle" and app.busy and foe not in app.game.units)
 var resumed=Rules.new(content)
 assert(resumed.load_game(app.save_path)=="battle" and resumed.surrenders[foe.id].terms=="pass")
 var walked=false;var faded=false
 while app.busy:
  await process_frame
  if not is_instance_valid(prisoner):continue
  walked=walked or prisoner.position.distance_to(start)>.05
  faded=faded or prisoner.sprite.modulate.a<.8
 assert(walked and faded and not app.unit_nodes.has(foe.id))
 var ledger=app.side.find_children("*","Button",true,false).filter(func(b):return b.text=="Reserve reports")
 assert(ledger.size()==1);ledger[0].pressed.emit()
 assert(app.screen=="reserve_reports")
 var wave=app.game.Surrender.reports(app.game)[0]
 var report=app.ui.find_children("*","Button",true,false).filter(func(b):return b.text==app.game.Surrender.report_line(wave))
 assert(report.size()==1);report[0].pressed.emit()
 var approach=app.game.pos(wave.unit)
 assert(app.screen=="battle" and app.cursor_tile==approach)
 assert(app.markers.has_node("CrossingReserveApproaches") and wave.unit.name in app.terrain_card.dialogue.text)
 var level=app.game.info();var fog_authored=level.get("fog_enabled")
 level.fog_enabled=true;app.game.trials.flags.fog=true
 var company=app.game.living("player")
 for index in company.size():app.game.FieldAssists.place(app.game,company[index],Vector2i(27+index,8))
 var sight=app.game.Fog.sight(app.game)
 assert(not sight.has(approach))
 app.highlight();app.terrain_card.inspect(app.game,approach)
 assert(app.markers.has_node("CrossingReserveApproaches") and app.game.Fog.sight(app.game)==sight)
 assert("Unscouted" in app.terrain_card.detail.text and wave.unit.name in app.terrain_card.dialogue.text)
 app.game.turn=wave.turn;app.game.phase=wave.phase;app.game.bring_in_enemy_waves();app.highlight()
 app.terrain_card.inspect(app.game,approach)
 assert(not app.markers.has_node("CrossingReserveApproaches") and not app.terrain_card.dialogue.visible)
 if fog_authored==null:level.erase("fog_enabled")
 else:level.fog_enabled=fog_authored
 app.game=Rules.new(content)
 assert(Debug.start(app.game,"kiln_surgeon_pass",583143))
 foe=app.game.at(Vector2i(12,4));app.selected=app.game.at(Vector2i(13,4))
 app.make_map();app.show_battle()
 app.show_surrender(foe)
 await process_frame
 var voice=app.ui.find_child("SurrenderVoice",true,false)
 assert("Lantern Quay" in voice.text)
 var pass_button=app.ui.find_child("GrantSafeConduct",true,false)
 var impound=app.ui.find_child("ImpoundArms",true,false)
 assert(pass_button.text=="Grant safe conduct" and impound.text=="Impound Vesper staff")
 var previous_size=root.size;var previous_scale=root.content_scale_size
 root.size=Vector2i(720,640);root.content_scale_size=root.size
 await process_frame
 await process_frame
 var terms_scroll=app.ui.find_children("*","ScrollContainer",true,false)[0]
 assert(terms_scroll.get_global_rect().encloses(pass_button.get_global_rect()))
 assert(terms_scroll.get_global_rect().encloses(impound.get_global_rect()))
 root.size=previous_size;root.content_scale_size=previous_scale
 impound.pressed.emit()
 assert(app.busy and app.game.surrenders[foe.id].terms=="arms")
 app.request_combat_skip()
 while app.busy:await process_frame
 assert(not app.unit_nodes.has(foe.id))
 var victory=app.game
 var olt=victory.at(Vector2i(12,5))
 victory.combat(victory.at(Vector2i(13,5)),olt)
 assert(victory.result()=="victory")
 var before=victory.save_data("battle").duplicate(true)
 app.show_battle_result("victory")
 var lines=app.ui.find_children("*","Label",true,false).map(func(label):return label.text)
 assert("Surrendered arms · Granary surgeon" in lines and "For the convoy · Vesper staff" in lines)
 assert(victory.save_data("battle")==before)
 await preload("helpers/game_shutdown.gd").dispose(app)
 await process_frame

func check_ceasefire(edition: Dictionary):
 var app=load("res://main.tscn").instantiate()
 app.settings_path="";app.save_path=fixture_save("ceasefire")
 root.add_child(app);await process_frame
 var game=Rules.new(edition.content)
 assert(Debug.start(game,"council_ceasefire",58763) and game.result().is_empty())
 var jory=game.at(Vector2i(35,9));var vey=game.at(Vector2i(34,9))
 assert(jory.id=="recruit_jory" and vey.id=="enemy_0" and vey.hp==vey.max_hp)
 var roll=game.info().commander_truce.token
 game.story_seen.erase(roll)
 assert(not game.Surrender.can_truce(game,jory,vey))
 game.story_seen.append(roll)
 var standard=game.objective_position();var bearer=game.at(standard)
 bearer.y+=1
 assert(not game.Surrender.can_truce(game,jory,vey))
 bearer.y=standard.y
 assert(game.Surrender.can_truce(game,jory,vey) and not game.Surrender.can_accept(game,jory,vey))
 game.rewind.begin_phase(game)
 var before=game.save_data("battle").duplicate(true)
 app.game=game;app.selected=jory;app.preferences.values.auto_end=false
 app.make_map(false);app.show_battle();await process_frame
 app.side.get_node("OfferCeasefire").pressed.emit()
 assert(app.screen=="surrender" and game.save_data("battle")==before)
 assert(not app.ui.find_children("*","Button",true,false).any(func(button):return button.text.begins_with("Impound")))
 app.ui.find_children("*","Button",true,false).filter(func(button):return button.text=="Return to battle")[0].pressed.emit()
 assert(app.screen=="battle" and game.save_data("battle")==before)
 app.side.get_node("OfferCeasefire").pressed.emit()
 app.ui.find_child("AcceptCeasefire",true,false).pressed.emit()
 while app.busy:await process_frame
 assert(app.screen=="battle" and not app.unit_nodes.has(vey.id))
 assert(vey.hp==vey.max_hp and jory.acted and game.result().is_empty())
 var resumed=Rules.new(edition.content)
 assert(resumed.load_game(app.campaign_save_path())=="battle" and resumed.at(Vector2i(34,9))==null)
 var missing_roll=resumed.save_data("battle").duplicate(true)
 missing_roll.story_seen.erase(roll)
 assert(not resumed.valid_save(missing_roll))
 assert(game.rewind.use(game) and game.at(Vector2i(34,9)).id=="enemy_0")
 resumed.begin_enemy_phase()
 assert(resumed.standard_hold_turn==resumed.turn and resumed.result().is_empty())
 assert(resumed.living("enemy").any(func(unit):return unit.name=="Capital relief infantry"))
 var contested=Rules.new(edition.content)
 assert(contested.import_code(resumed.export_code("battle"))=="battle")
 contested.at(standard).y+=1
 contested.next_player_turn()
 assert(contested.result().is_empty())
 resumed.next_player_turn()
 assert(resumed.result()=="victory")
 var survived=resumed.Outcomes.commander_victory_token(resumed)
 assert(survived==resumed.Outcomes.token(resumed.chapter,resumed.Outcomes.COMMANDER_SURVIVES))
 assert(resumed.finish_chapter() and survived in resumed.story_seen)
 var lines=resumed.Outcomes.lines(edition.story,resumed.chapter,"closing",resumed.story_seen)
 assert(lines.any(func(line):return line.text.contains("sound the channel")))
 await preload("helpers/game_shutdown.gd").dispose(app)
 await process_frame
 print("PASS: the muster roll enables a full-health ceasefire with Vey, preserves the counterattack and both flags, and selects the living commander and ceasefire endings")
