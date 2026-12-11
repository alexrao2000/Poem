extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const NELL=Vector2i(16,10)
const STEWARD=Vector2i(17,10)

func _initialize():call_deferred("run")

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 var signature=draft.save_signature()
 draft.data.settings.erase("find_the_seam")
 assert(draft.save_signature()==signature,"A disabled experiment keeps the older campaign signature")
 var game=Rules.new(draft.compile().content)
 assert(Debug.start(game,"steps_find_the_seam",3))
 var nell=game.at(NELL);var steward=game.at(STEWARD)
 var seed_state=game.rng.state
 var forecast=game.forecast(nell,steward)
 assert(forecast.damage==1 and forecast.seam_damage==8 and forecast.seam_chance==25)
 assert(game.rng.state==seed_state,"Inspecting the attack keeps the roll")
 assert(not game.counter_forecast(nell,steward,forecast).has("seam_chance"))
 game.trials.flags.combat_arts=true
 assert(not game.forecast(nell,steward,true).has("seam_chance"))
 assert(not game.forecast(nell,steward,false,false,false,true).has("seam_chance"))
 game.trials.flags.pavise=true
 var braced=game.forecast(nell,steward)
 assert(braced.damage==1 and braced.seam_damage==4,"Pavise still halves the blow")
 game.trials.flags.pavise=false
 var transfer=game.export_code("battle")
 var exchange=game.combat(nell,steward)
 assert(exchange[0].found_seam and not exchange[0].crit and exchange[0].damage==forecast.seam_damage)
 assert(game.rewind.use(game))
 assert(game.combat(game.at(NELL),game.at(STEWARD))==exchange,"Phase Recall preserves the proc and exchange")

 var resumed=Rules.new(game.content)
 assert(resumed.import_code(transfer)=="battle")
 var replay=resumed.combat(resumed.at(NELL),resumed.at(STEWARD))
 assert(replay.size()==exchange.size() and resumed.rng.state==game.rng.state)
 for index in replay.size():
  for field in ["actor","target","hit","crit","damage","found_seam"]:
   assert(replay[index].get(field)==exchange[index].get(field))
  assert(int(replay[index].remaining)==int(exchange[index].remaining))
 assert(resumed.import_code(transfer)=="battle")
 var critical=forecast.merged({"crit":100},true)
 var hit=resumed.strike(resumed.at(NELL),resumed.at(STEWARD),critical)
 assert(hit.found_seam and hit.crit and hit.damage==3*forecast.seam_damage)
 assert(Debug.start(resumed,"steps_find_the_seam",1))
 hit=resumed.combat(resumed.at(NELL),resumed.at(STEWARD))[0]
 assert(hit.hit and not hit.crit and not hit.has("found_seam") and hit.damage==forecast.damage)
 verify_guard_and_miss(resumed,transfer,forecast)
 verify_personal_skill(resumed,transfer)
 print("PASS: exact ordinary, piercing and critical damage, Pavise, guarded hits and misses, old switches, same-seed recall/transfer, and personal and enemy use of Find the seam")
 quit()

func verify_guard_and_miss(game,transfer: String,forecast: Dictionary):
 assert(game.import_code(transfer)=="battle")
 var missed=forecast.merged({"hit":0},true)
 var miss=game.strike(game.at(NELL),game.at(STEWARD),missed)
 var after=game.rng.state
 assert(not miss.hit and not miss.has("found_seam"))
 assert(game.import_code(transfer)=="battle")
 var ordinary=missed.duplicate();ordinary.erase("seam_chance");ordinary.erase("seam_damage")
 assert(game.strike(game.at(NELL),game.at(STEWARD),ordinary)==miss and game.rng.state==after)
 assert(game.import_code(transfer)=="battle")
 game.trials.flags.enemy_guard_pairs=true
 var steward=game.at(STEWARD)
 var escort=game.living("enemy").filter(func(unit):return unit.name=="Upper stair guard")[0]
 escort.carried_by=steward.id;escort.paired=true;escort.braced=true;escort.acted=true
 game.DeathDoor.synchronize(game,steward)
 var blocked=game.strike(game.at(NELL),steward,forecast)
 assert(blocked.hit and blocked.damage==0 and blocked.guard_id==escort.id and not blocked.has("found_seam"))

func verify_personal_skill(game,transfer: String):
 assert(game.import_code(transfer)=="battle")
 var old=game.save_data("battle")
 old.trials.flags.erase("find_the_seam")
 old.rewind.opening.trials.flags.erase("find_the_seam")
 assert(game.restore_save(old)=="battle" and not game.trials.flags.find_the_seam)
 assert(not game.forecast(game.at(NELL),game.at(STEWARD)).has("seam_chance"))
 game.trials.flags.skill_assignment=true
 var veteran=game.roster.filter(func(unit):return unit.id=="nell")[0]
 assert(game.Skills.toggle(game,veteran,"find_the_seam"))
 game.start_battle()
 var nell=game.living("player").filter(func(unit):return unit.id=="nell")[0]
 game.FieldAssists.place(game,nell,NELL)
 var steward=game.at(STEWARD)
 assert(game.forecast(nell,steward).seam_damage==8)
 assert(not game.Skills.eligible(game.living("player")[0],"find_the_seam"))
 var enemy=steward.duplicate()
 enemy.job="Duelist";enemy.weapon="sword";enemy.item="dueling_sword"
 nell.defense=20
 game.trials.flags.find_the_seam=true;game.phase="enemy"
 assert(game.forecast(enemy,nell).get("seam_damage",0)>game.forecast(enemy,nell).damage)
 assert(not game.forecast(nell,steward).has("seam_chance"))
