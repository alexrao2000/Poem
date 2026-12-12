extends SceneTree
const Commanders=preload("res://scripts/commanders.gd")
const ArenaCamera=preload("res://scripts/combat_camera.gd")
const Rules=preload("res://scripts/rules.gd")
const Shutdown=preload("helpers/game_shutdown.gd")

func _initialize():call_deferred("run")

func wait_for_caption(app) -> Control:
 for frame in range(240):
  var caption=app.ui.get_node_or_null("CommanderChallenge")
  if caption!=null:return caption
  await process_frame
 assert(false,"The real commander's first committed action opens its caption")
 return null

func prepare(app,enemy_turn: bool) -> Array:
 app.game.new_campaign(true)
 app.game.action_saves=true
 app.game.start_battle()
 var ally=app.game.living("player")[0]
 var boss=app.game.living("enemy")[0]
 ally.x=10;ally.y=4;ally.pow=2;ally.defense=20
 boss.x=11;boss.y=4;boss.pow=2;boss.defense=20
 app.game.units=[ally,boss]
 if enemy_turn:app.game.begin_enemy_phase()
 app.make_map();app.show_battle()
 return [ally,boss]

func verify_commit(app,normal_disk: String,enemy_turn: bool):
 var destination=app.save_path+(".debug" if app.debug_session.active else "")
 var paused=Rules.new()
 assert(paused.load_game(destination)=="battle")
 assert(paused.story_seen.count("challenge_voss")==1 and app.game.story_seen==paused.story_seen)
 assert(paused.phase==("enemy" if enemy_turn else "player") and paused.units[1 if enemy_turn else 0].acted,"The line and resolved action are both durable before the pause")
 assert(paused.rng.state==app.game.rng.state)
 if app.debug_session.active:assert(FileAccess.get_file_as_string(app.save_path)==normal_disk)

func run():
 var viewport=SubViewport.new();viewport.size=Vector2i(1280,720);viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED
 root.add_child(viewport)
 var app=load("res://main.tscn").instantiate()
 app.settings_path="";app.save_path="/private/tmp/poem-commander-challenge-%d.json"%Time.get_ticks_usec()
 viewport.add_child(app);await process_frame
 var rules=Rules.new()
 var utterances=[]
 for chapter in rules.content.chapters.size():
  rules.chapter=chapter;rules.start_battle()
  var boss=rules.living("enemy")[0]
  var record=Commanders.profile(boss)
  var opponents=record.challenge.opponents
  var named={"team":"player","id":opponents.keys()[0]}
  var other={"team":"player","id":"oren"}
  var seen=[]
  var personalized=Commanders.take_challenge(named,boss,rules.info().boss,seen)
  assert(personalized.line==opponents[named.id] and personalized.unit==boss)
  assert(Commanders.take_challenge(boss,named,rules.info().boss,seen).is_empty() and seen==["challenge_"+record.id])
  var ordinary=Commanders.take_challenge(boss,other,rules.info().boss,[])
  assert(ordinary.line==record.challenge.default and ordinary.line!=personalized.line)
  utterances.append_array([personalized,ordinary])
  var decoy=boss.duplicate();decoy.boss=false
  assert(Commanders.take_challenge(named,decoy,rules.info().boss,[]).is_empty())
  assert(Commanders.take_challenge(named,boss,"Different commander",[]).is_empty())
  assert(Commanders.take_challenge(boss,decoy,rules.info().boss,[]).is_empty())
 var layouts=0
 for dimensions in [Vector2i(720,640),Vector2i(768,900),Vector2i(900,640),Vector2i(1024,640),Vector2i(1280,720),Vector2i(1440,900)]:
  viewport.size=dimensions;await process_frame
  for utterance in utterances:
   for on_map in [false,true]:
    var caption=app.commander_caption(utterance,on_map)
    await process_frame;await process_frame
    var speech=caption.find_child("ChallengeLine",true,false)
    assert(speech.text==utterance.line and speech.get_visible_line_count()==speech.get_line_count())
    assert(caption.find_child("Speaker",true,false).text==utterance.unit.name)
    assert(caption.find_child("CommanderPortrait",true,false).texture==app.portraits.get_unit_portrait(utterance.unit))
    var safe_region=Rect2(22,110 if on_map else 22,dimensions.x-(365 if on_map else 44),140)
    assert(safe_region.encloses(caption.get_child(0).get_global_rect()),"Both modes fit the whole card without covering the tactical unit panel")
    caption.free();layouts+=1

 var live=app.commander_caption(utterances[0],true)
 await process_frame;await process_frame
 var wide=live.get_child(0).size.x
 viewport.size=Vector2i(720,640);await process_frame;await process_frame
 assert(live.get_child(0).size.x<wide and Rect2(22,110,355,140).encloses(live.get_child(0).get_global_rect()))
 assert(live.find_child("ChallengeLine",true,false).text==utterances[0].line)
 viewport.size=Vector2i(1440,900);await process_frame;await process_frame
 assert(live.get_child(0).size.x==wide,"Live reflow restores the original caption proportions")
 live.free()
 viewport.size=Vector2i(1280,720);await process_frame

 app.preferences.values.combat="all";app.preferences.values.auto_end=false
 var fighters=prepare(app,false)
 var normal_save=app.game.save_data("battle").duplicate(true)
 assert(app.persist_campaign("battle"))
 var normal_disk=FileAccess.get_file_as_string(app.save_path)
 assert(app.commander_challenge(fighters[0],fighters[1],[]).is_empty())
 assert(app.commander_challenge(fighters[0],fighters[1],[{"healing":1}]).is_empty())
 app.selected=fighters[0];app.target=fighters[1]
 app.player_attack()
 var caption=await wait_for_caption(app)
 assert(app.stage.visible and caption.find_child("ChallengeLine",true,false).text==Commanders.profile(fighters[1]).challenge.opponents.lyra)
 verify_commit(app,normal_disk,false)
 var tab=InputEventKey.new();tab.pressed=true;tab.keycode=KEY_TAB
 app._input(tab)
 while app.busy:await process_frame
 await process_frame
 assert(not app.ui.has_node("CommanderChallenge") and app.world.visible and not app.stage.visible)
 var resumed=Rules.new()
 assert(resumed.load_game(app.save_path)=="battle")
 assert(Commanders.take_challenge(resumed.units[0],resumed.units[1],resumed.info().boss,resumed.story_seen).is_empty(),"Loading the committed exchange keeps the line seen")

 assert(app.game.restore_save(normal_save)=="battle")
 assert(app.persist_campaign("battle"))
 normal_disk=FileAccess.get_file_as_string(app.save_path)
 app.debug_session.begin(app.game,"battle")
 viewport.size=Vector2i(720,640);await process_frame
 fighters=prepare(app,true)
 app.preferences.values.combat="map"
 app.end_turn(true)
 caption=await wait_for_caption(app)
 assert(not app.stage.visible and app.world.visible and caption.find_child("ChallengeLine",true,false).text==Commanders.profile(fighters[1]).challenge.opponents.lyra)
 assert(Rect2(22,110,355,140).encloses(caption.get_child(0).get_global_rect()),"The actual narrow Quick Map caption clears the unit panel")
 verify_commit(app,normal_disk,true)
 app._input(tab)
 while app.busy:await process_frame
 await process_frame
 assert(not app.ui.has_node("CommanderChallenge") and app.game.phase=="player")
 app.debug_session.end(app.game)
 assert(app.game.story_seen==normal_save.story_seen and FileAccess.get_file_as_string(app.save_path)==normal_disk)
 await verify_field_challenge(app,viewport,tab)
 await verify_charter_exchanges(app,viewport)
 await Shutdown.dispose(app)
 viewport.queue_free();await process_frame
 print("PASS: 24 commander lines, 288 mode/viewport captions, live resize through 720, genuine player 3D and enemy Quick battles, durable before presentation, skip/restore and Debug isolation")
 quit()

func verify_field_challenge(app,viewport,tab):
 const LINE="Wait. If the patrol asks, say I never let go of the bridge."
 var content=Rules.new().content.duplicate(true)
 content.chapters[0].enemies[1][Commanders.FIELD_LINE]=LINE
 var token=Commanders.field_challenge_token(0,1)
 for enemy_turn in [false,true]:
  app.game=Rules.new(content)
  app.preferences.values.combat="map" if enemy_turn else "all"
  viewport.size=Vector2i(720,640) if enemy_turn else Vector2i(1280,720)
  app.game.action_saves=true;app.game.trials.flags.tactical_rewind=true
  app.game.start_battle()
  var ally=app.game.living("player")[0]
  var opponent=app.game.living("enemy")[1]
  app.game.units=[ally,app.game.living("enemy")[0],opponent]
  ally.x=8;ally.y=4;ally.pow=2;ally.defense=20
  opponent.x=9;opponent.y=4;opponent.pow=2;opponent.defense=20
  app.game.rewind.begin_phase(app.game)
  app.make_map();app.show_battle();await process_frame
  if enemy_turn:app.end_turn()
  else:
   app.selected=ally;app.target=opponent;app.player_attack()
  var caption=await wait_for_caption(app)
  assert(caption.find_child("ChallengeLine",true,false).text==LINE)
  assert(caption.find_child("Speaker",true,false).text==opponent.name and app.stage.visible!=enemy_turn)
  var saved=Rules.new(content)
  assert(saved.load_game(app.save_path)=="battle" and saved.story_seen.count(token)==1)
  assert(app.commander_challenge(ally,opponent,[{"actor":ally.id}]).is_empty())
  if not enemy_turn:assert(saved.rewind.use(saved) and token not in saved.story_seen)
  app._input(tab)
  while app.busy:await process_frame
  app.game.start_battle()
  assert(token not in app.game.story_seen)
 print("PASS: authored field challenge, both battle modes, durable first strike, and replay on recall or redeployment")

func verify_charter_exchanges(app,viewport):
 var compiled=app.roads_between_campaign()
 var encounters=preload("res://scripts/debug_encounters.gd")
 var draft_model=preload("res://scripts/campaign_draft.gd")
 var draft=draft_model.new();draft.load_roads_between_template()
 var reopened=draft_model.new();assert(reopened.decode(draft.encode()).is_empty())
 assert(reopened.playtest_problem().is_empty())
 var game=Rules.new(compiled.content);app.game=game;app.story=compiled.story
 app.preferences.values.combat_speed="fast"
 var heard: Array[String]=[]
 for index in game.content.chapters.size():
  var authored=game.content.chapters[index].get("exchanges",[])
  if authored.is_empty():continue
  var scene=authored[0]
  var heal=scene.kind=="heal"
  var arena=scene.recruit in ["recruit_sable","recruit_linnet","rhea"]
  app.preferences.values.combat="all" if arena else "map"
  viewport.size=Vector2i(1280,720) if arena and index!=12 else Vector2i(720,640)
  var setup=encounters.start_recruit(game,scene.recruit,"",309,"",index,not heal)
  assert(not setup.is_empty() and game.chapter==index)
  var actor=game.units.filter(func(unit):return unit.id==setup.actor)[0]
  var other=game.units.filter(func(unit):return unit.id==setup.target)[0]
  app.selected=actor;app.target=null
  app.make_map();app.show_battle();await process_frame
  var token=Commanders.exchange_token(index,scene.kind,actor.id)
  assert(token not in game.story_seen)
  if not heal:
   var decoy=other.duplicate();decoy.boss=false
   assert(Commanders.take_exchange(game,"commander",actor,decoy).is_empty())
   app.target=other;app.player_attack()
  else:app.click_tile(game.pos(other))
  var caption=await wait_for_caption(app)
  assert(app.stage.visible==arena and caption.find_child("Speaker",true,false).text==actor.name)
  assert(caption.find_child("ChallengeLine",true,false).text==scene.line)
  assert(caption.find_child("CommanderPortrait",true,false).texture==app.portraits.get_dialogue_portrait(actor.id,scene.expression))
  if arena and not heal:assert_speaker_in_frame(app,0)
  if scene.recruit=="vela":
   await process_frame;await process_frame
   var speech=caption.find_child("ChallengeLine",true,false)
   assert(speech.get_visible_line_count()==speech.get_line_count())
   assert(caption.get_child(0).get_global_rect().end.x<=viewport.size.x-343.0)
  var old_save=Rules.new(compiled.content);assert(old_save.load_game(app.save_path)=="battle")
  assert(old_save.story_seen.count(token)==1 and old_save.units.any(func(unit):return unit.id==actor.id and unit.acted))
  assert(Commanders.take_exchange(game,scene.kind,actor,other).is_empty())
  var reply_seen=false
  var deadline=Time.get_ticks_msec()+14000
  while app.busy and Time.get_ticks_msec()<deadline:
   await process_frame
   var card=app.ui.get_node_or_null("CommanderChallenge")
   if card!=null and card.find_child("ChallengeLine",true,false).text==scene.reply:
    assert(card.find_child("Speaker",true,false).text==other.name)
    if not reply_seen and arena and not heal:assert_speaker_in_frame(app,1)
    reply_seen=true
   if is_instance_valid(app.reward_panel):app.reward_panel.request_continue()
   var loss=app.ui.get_node_or_null("CasualtyCard")
   if loss!=null:loss.dismissed=true
  assert(reply_seen and not app.busy and app.ui.get_node_or_null("CommanderChallenge")==null)
  if not heal:
   var seen=game.story_seen.duplicate()
   game.story_seen.erase(token)
   assert(not Commanders.take_exchange(game,"commander",other,actor).is_empty())
   assert(game.story_seen==seen)
  if scene.recruit=="recruit_arden":
   assert(app.chapter_dialogue(index+1,"opening").any(func(line):return line.text.contains("mutineers")))
  heard.append(scene.recruit)
 assert(app.CharterArt.cast.keys().all(func(recruit):return recruit in heard) and "vela" in heard)
 var editor=preload("res://scripts/campaign_editor.gd").new()
 editor.draft=reopened;editor.portrait_library=app.portraits
 var page=VBoxContainer.new();root.add_child(page)
 var chapter=reopened.data.chapters[13]
 editor.build_encounter_dialogue(page,chapter)
 assert(page.find_child("EditorEncounterTrigger0",true,false).get_item_metadata(0)=="commander")
 assert(page.find_child("EditorEncounterExpression0",true,false).get_item_metadata(1)=="concerned")
 page.find_child("EditorEncounterLine0",true,false).text_changed.emit("Let the boats pass.")
 assert(reopened.compile().content.chapters[13].exchanges[0].line=="Let the boats pass.")
 chapter.exchanges.append(chapter.exchanges[0].duplicate())
 assert(reopened.structural_problem(reopened.data).contains("one encounter per trigger"))
 editor.free();page.free()

func assert_speaker_in_frame(app,index: int):
 var directors=app.stage.get_children().filter(func(node):return node is ArenaCamera)
 assert(directors.size()==1 and is_equal_approx(app.camera.fov,41.0))
 var director=directors[0]
 var voiced=director.subjects[index]
 var partner=director.subjects[1-index]
 var side=signf(partner.global_position.x-voiced.global_position.x)
 assert(side*(director.anchor.x-director.focus.x)>0.0 and director.anchor.z>director.focus.z)
 var eyes=app.camera.unproject_position(voiced.socket_position("gaze"))
 var view=app.camera.get_viewport().get_visible_rect().size
 assert(eyes.x>view.x*.18 and eyes.x<view.x*.82 and eyes.y>121.0 and eyes.y<view.y*.58)
 print("PASS: original Charter and regional dialogue in real combat and healing actions, expressive portraits, checkpoints before both captions, opponent initiation, linked story and editor authoring")
