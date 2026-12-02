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
 verify_exposing_strikes()
 quit()

func verify_exposing_strikes():
 var game=Rules.new()
 assert(Debug.start(game,"exposing_strikes",Rules.DEFAULT_COMBAT_SEED))
 var lyra=unit(game,"lyra")
 var sera=unit(game,"sera")
 var oren=unit(game,"oren")
 var ivo=unit(game,"ivo")
 var guard=unit(game,"enemy_1")
 var previous=Rules.new()
 var legacy=game.save_data("battle").duplicate(true)
 legacy.trials.flags.erase("exposing_strikes")
 for fighter in legacy.units:fighter.erase("exposed")
 assert(previous.restore_save(legacy)=="battle" and not previous.trials.flags.exposing_strikes)
 assert(game.forecast(lyra,guard).exposes_guard and not previous.forecast(unit(previous,"lyra"),unit(previous,guard.id)).has("exposes_guard"))
 var shot=game.forecast(sera,guard).damage
 var ward=game.combat_defense(guard,true)
 var defense=game.combat_defense(guard,false)
 var baseline=previous.combat(unit(previous,"lyra"),unit(previous,guard.id))
 var events=game.combat(lyra,guard)
 assert(events[-1].exposed_name==guard.name and guard.exposed)
 assert(events.map(func(event):return event.damage)==baseline.map(func(event):return event.damage) and game.rng.state==previous.rng.state)
 assert(game.forecast(sera,guard).damage==shot+3 and game.combat_defense(guard,false)==defense-3 and game.combat_defense(guard,true)==ward)
 var restored=Rules.new()
 assert(restored.import_code(game.export_code("battle"))=="battle" and unit(restored,guard.id).exposed)
 var invalid=game.save_data("battle").duplicate(true)
 invalid.units.filter(func(unit):return unit.id==guard.id)[0].exposed=1
 assert(not game.valid_save(invalid))
 var uses=game.Wear.remaining(game,ivo,game.item_for(ivo))
 assert(oren.hp==oren.max_hp and game.StaffArts.invoke(game,ivo,oren,game.pos(oren)))
 assert(not oren.has("exposed") and game.Wear.remaining(game,ivo,game.item_for(ivo))==uses-1)
 game.begin_enemy_phase()
 assert(guard.exposed)
 var duelist=game.living("enemy").filter(func(unit):return unit.item=="dueling_sword")[0]
 duelist.x=5;duelist.y=6;duelist.speed=20;duelist.pow=6
 assert(game.forecast(duelist,oren).exposes_guard)
 assert(not game.forecast(lyra,duelist).has("exposes_guard"),"Retaliation does not expose")
 events=game.combat(duelist,oren)
 assert(events[-1].exposed_name==oren.name and oren.exposed)
 game.next_player_turn()
 assert(not guard.has("exposed") and oren.exposed)
 game.begin_enemy_phase()
 assert(not oren.has("exposed"))
 Settings.set_enabled(restored,"exposing_strikes",false)
 assert(restored.units.all(func(unit):return not unit.has("exposed")))
 assert(Debug.start(game,"exposing_strikes",Rules.DEFAULT_COMBAT_SEED))
 lyra=unit(game,"lyra");guard=unit(game,"enemy_1");guard.hp=1
 events=game.combat(lyra,guard)
 assert(guard.hp==0 and not guard.has("exposed") and not events[-1].has("exposed_name"))
 assert(Debug.start(game,"exposing_strikes",Rules.DEFAULT_COMBAT_SEED))
 lyra=unit(game,"lyra");guard=unit(game,"enemy_1")
 guard.exposed=true
 assert(not game.forecast(lyra,guard).has("exposes_guard") and game.combat_defense(guard,false)==5)
 events=game.combat(lyra,guard)
 assert(guard.exposed and game.combat_defense(guard,false)==5 and not events[-1].has("exposed_name"))
 print("PASS: impending exposure forecast, unchanged exchange and RNG, stronger next physical strike, both phase expirations, Restore and portable saves")
