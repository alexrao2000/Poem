extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Settings=preload("res://scripts/campaign_settings.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Tactics=preload("res://scripts/tactics.gd")

func _initialize():
 call_deferred("run")

func unit(game,id: String) -> Dictionary:
 return game.units.filter(func(member):return member.id==id)[0]

func run():
 var game=Rules.new()
 assert(Debug.start(game,"bitterreed",Rules.DEFAULT_COMBAT_SEED))
 var archer=unit(game,"sera")
 var warden=unit(game,"ivo")
 var patient=unit(game,"oren")
 var target=unit(game,"enemy_1")
 var conditions=game.Conditions
 assert(archer.item=="bitterreed_bow" and game.can_attack(archer,target))
 assert(game.forecast(archer,target).venom and not game.trials.flags.status_staves)
 assert(patient.hp==patient.max_hp and conditions.venom_turns(game,patient)==2)
 var charges=game.Wear.remaining(game,warden,game.item_for(warden))
 assert(game.StaffArts.name_for(game,warden)=="Restore" and game.StaffArts.invoke(game,warden,patient,game.pos(patient)))
 assert(game.Wear.remaining(game,warden,game.item_for(warden))==charges-1 and not patient.has("venom_turns"))

 assert(not game.strike(archer,target,{"damage":1,"hit":0,"crit":0}).has("venom"))
 assert(not target.has("venom_turns"))
 assert(game.strike(archer,target,{"damage":1,"hit":100,"crit":0}).venom)
 var first_hp=int(target.hp)
 game.begin_enemy_phase()
 assert(target.hp==first_hp and conditions.venom_turns(game,target)==2)
 game.next_player_turn()
 assert(target.hp==first_hp-4 and target.venom_turns==1 and game.last_venom[target.id]==4)
 var saved=JSON.parse_string(JSON.stringify(game.save_data("battle")))
 var restored=Rules.new()
 assert(restored.restore_save(saved)=="battle" and restored.last_venom.is_empty())
 var saved_target=unit(restored,target.id)
 assert(saved_target.hp==target.hp and saved_target.venom_turns==1)
 saved_target.hp=3
 restored.begin_enemy_phase()
 restored.next_player_turn()
 assert(saved_target.hp==1 and not saved_target.has("venom_turns") and restored.last_venom[saved_target.id]==2)
 saved.units.filter(func(member):return member.id==target.id)[0].venom_turns=3
 assert(not restored.valid_save(saved))

 target.venom_turns=1
 assert(game.strike(archer,target,{"damage":1,"hit":100,"crit":0}).venom and target.venom_turns==2)
 var enemy_bow=unit(game,"enemy_2")
 enemy_bow.item="bitterreed_bow"
 game.normalize_equipment(enemy_bow)
 game.begin_enemy_phase()
 assert(game.strike(enemy_bow,patient,{"damage":1,"hit":100,"crit":0}).venom)
 var patient_hp=int(patient.hp)
 game.next_player_turn()
 assert(patient.hp==patient_hp and patient.venom_turns==2)
 game.begin_enemy_phase()
 assert(patient.hp==patient_hp-4 and patient.venom_turns==1)
 var enemy_staff=unit(game,"enemy_4")
 enemy_staff.weapon="staff";enemy_staff.item="mend_staff"
 game.normalize_equipment(enemy_staff)
 target.hp=target.max_hp;target.venom_turns=2
 enemy_staff.x=target.x;enemy_staff.y=target.y+1
 var plan=Tactics.new().plan_healer(game,enemy_staff,[game.pos(enemy_staff)],[])
 assert(plan.action=="invoke" and plan.art=="Restore" and plan.target==target.id)
 Settings.set_enabled(game,"field_venom",false)
 assert(not patient.has("venom_turns") and not target.has("venom_turns") and not game.forecast(enemy_bow,patient).has("venom"))

 var draft=Draft.new()
 draft.load_roads_between_template()
 var authored_bow=draft.data.chapters[17].level.enemies.filter(func(member):return member.get("name","")=="Contract bow")[0]
 assert(authored_bow.item=="bitterreed_bow")
 var old_edition=draft.compile().content
 authored_bow.item="longbow"
 var previous=draft.compile().content
 previous.authoring_signature="4d3883ca60056060c8c791d17ee54abbed17876f17fa2ef0e41310763ca27389"
 var old_game=Rules.new(previous)
 old_game.chapter=17
 old_game.start_battle()
 var old_save=old_game.save_data("battle")
 old_edition.prior_charter_signatures=[old_save.campaign_id]
 var new_game=Rules.new(old_edition)
 assert(new_game.restore_save(old_save)=="battle")
 assert(new_game.units.any(func(member):return member.name=="Contract bow" and member.item=="longbow"))
 new_game.start_battle()
 assert(new_game.units.any(func(member):return member.name=="Contract bow" and member.item=="bitterreed_bow"))
 print("PASS: field venom forecast, both armies, full-health staff cure and enemy Restore plan, damage floor, phase checkpoints, invalid countdown, and existing Lantern Quay saves")
 quit()
