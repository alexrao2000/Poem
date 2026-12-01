extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
func _initialize():call_deferred("run")

func run():
 var app=load("res://main.tscn").instantiate()
 app.settings_path="";app.save_path="/private/tmp/poem-skills-%d.json"%Time.get_ticks_usec()
 root.add_child(app);await process_frame
 var content=app.roads_between_campaign().content
 var game=Rules.new(content);app.game=game
 var book=game.Skills
 var original={"recruit_sable":"pavise","recruit_meret":"field_dressing","recruit_jory":"wrath","recruit_tem":"steady_hand","recruit_linnet":"light_step","recruit_arden":"sol"}
 for recruit in game.roster:
  if original.has(recruit.id):
   assert(recruit.assigned_skills==[original[recruit.id]] and not book.known(game,recruit,original[recruit.id]))
 game.trials.flags.skill_assignment=true
 var lyra=game.roster[0]
 app.show_dossier(lyra);app.ui.find_child("PrepareSkills",true,false).pressed.emit()
 assert(app.screen=="skill_book")
 app.ui.find_child("Skill_steady_hand",true,false).pressed.emit()
 assert(lyra.assigned_skills==["steady_hand"] and app.ui.find_child("Skill_sol",true,false).disabled)
 var resumed=Rules.new(content);assert(resumed.load_game(app.campaign_save_path())=="camp" and resumed.roster[0].assigned_skills==["steady_hand"])
 assert(not book.toggle(game,lyra,"wrath") and not book.toggle(game,lyra,"pavise"))
 lyra.level=10;assert(book.toggle(game,lyra,"wrath"))
 game.start_battle();var fighter=game.living("player")[0];var foe=game.living("enemy")[0]
 fighter.hp=4;fighter.speed=4;foe.speed=7;fighter.x=3;fighter.y=3;foe.x=4;foe.y=3
 var ready=game.forecast(fighter,foe)
 game.trials.flags.skill_assignment=false
 var basic=game.forecast(fighter,foe)
 assert(ready.hit==basic.hit+8 and ready.crit==basic.crit+20)
 game.trials.flags.wrath=true;game.trials.flags.skill_assignment=true
 assert(game.forecast(fighter,foe).crit==ready.crit)
 var healer=game.living("player").filter(func(unit):return unit.weapon=="staff")[0]
 var staff=game.healing_power(healer);healer.assigned_skills=["field_dressing"]
 healer.x=2;healer.y=3;var before=fighter.hp
 assert(game.heal(healer,fighter) and fighter.hp==mini(fighter.max_hp,before+staff+3))
 healer.assigned_skills=["light_step"]
 var plain=Vector2i(-1,-1)
 for y in game.board_size().y:
  for x in game.board_size().x:
   if game.terrain(Vector2i(x,y))==".":plain=Vector2i(x,y);break
  if plain.x>=0:break
 healer.x=plain.x;healer.y=plain.y
 var sheltered=game.forecast(foe,healer).hit;healer.erase("assigned_skills")
 assert(game.forecast(foe,healer).hit==sheltered+10)
 var state=JSON.parse_string(JSON.stringify(game.save_data("battle")))
 assert(resumed.restore_save(state)=="battle" and resumed.living("player")[0].assigned_skills==["steady_hand","wrath"])
 var broken=state.duplicate(true);broken.roster[0].assigned_skills=["sol","sol"];assert(not game.valid_save(broken))
 broken=state.duplicate(true);broken.roster[0].assigned_skills=["field_dressing"];assert(not game.valid_save(broken))
 var old=state.duplicate(true);old.campaign_id="973912f09a126ebb52e6b9afa95c06d68ac245052323513e653f123374ad8562"
 old.trials.flags.erase("skill_assignment")
 for unit in old.units+old.roster:unit.erase("assigned_skills")
 assert(resumed.restore_save(old)=="battle" and not resumed.trials.flags.skill_assignment)
 var sable=resumed.roster.filter(func(unit):return unit.id=="recruit_sable")[0]
 assert(sable.assigned_skills==["pavise"])
 resumed.chapter=13;resumed.trials.flags.skill_assignment=true
 assert(book.toggle(resumed,sable,"pavise") and not sable.has("assigned_skills"))
 assert(game.restore_save(resumed.save_data("camp"))=="camp")
 assert(not game.roster.filter(func(unit):return unit.id=="recruit_sable")[0].has("assigned_skills"))
 app.show_campaign_editor("title");var editor=app.campaign_editor
 editor.draft.load_roads_between_template();editor.selected_person=editor.draft.data.recruits.find_custom(func(member):return member.id=="recruit_meret");editor.rebuild()
 var choice=editor.find_child("EditorStartingSkill",true,false);assert(choice.get_selected_metadata()=="field_dressing")
 var ix=range(choice.item_count).filter(func(i):return choice.get_item_metadata(i)=="light_step")[0]
 choice.select(ix);choice.item_selected.emit(ix)
 var copy=Draft.new();assert(copy.decode(editor.draft.encode()).is_empty() and copy.playtest_problem().is_empty())
 assert(copy.compile().content.roster.filter(func(member):return member.id=="recruit_meret")[0].assigned_skills==["light_step"])
 await preload("helpers/game_shutdown.gd").dispose(app);await process_frame
 print("PASS: six starting skills, camp slot limits, class eligibility, personal and global combat effects, staff healing, deployment and old saves, editable starting assignments")
 quit()
