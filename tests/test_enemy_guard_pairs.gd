extends SceneTree

const Draft=preload("res://scripts/campaign_draft.gd")
const Rules=preload("res://scripts/rules.gd")
const Debug=preload("res://scripts/debug_experiments.gd")

func _initialize():call_deferred("run")

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty(),draft.playtest_problem())
 var edition=draft.compile()
 var setup="pale_shield_escort"
 var game=Rules.new(edition.content)
 game.chapter=draft.index_for("pale_weir")
 game.start_battle()
 assert(game.at(Vector2i(12,5)).name=="Sluice spark" and game.at(Vector2i(12,6)).name=="Winch guard")
 assert(game.Pair.partner(game,game.at(Vector2i(12,5)))==null)
 assert(Debug.start(game,setup,37))
 var lead=game.at(Vector2i(12,5))
 var escort=game.Pair.partner(game,lead)
 assert(lead.name=="Sluice spark" and escort!=null and escort.name=="Winch guard")
 assert(game.at(Vector2i(12,6))==null and not escort in game.living("enemy"))
 assert(game.Pair.bonus(game,lead,"DEF")==2 and game.Pair.bonus(game,lead,"ATK")==0)
 assert(game.Pair.guard_progress(game,lead)==3 and game.Pair.ready_guard(game,lead)==escort)
 var sera=game.at(Vector2i(10,5))
 assert(game.can_attack(sera,lead) and game.forecast(sera,lead).first_guard)
 var parked=game.save_data("battle")
 var broken=parked.duplicate(true)
 broken.units.filter(func(unit):return unit.id==escort.id)[0].carried_by="enemy_0"
 assert(not game.valid_save(broken))
 game.trials.flags.enemy_guard_pairs=false
 assert(game.Pair.bonus(game,lead,"DEF")==0 and game.Pair.ready_guard(game,lead)==null)
 game.trials.flags.enemy_guard_pairs=true
 var miss=game.strike(sera,lead,{"hit":0,"crit":0,"damage":4})
 assert(not miss.hit and game.Pair.guard_progress(game,lead)==3)
 var health=lead.hp
 var block=game.strike(sera,lead,{"hit":100,"crit":100,"damage":5})
 assert(block.guard_id==escort.id and lead.hp==health and not block.crit)
 game.Pair.record_exchange(game,lead,[block])
 assert(game.Pair.guard_progress(game,lead)==0)
 for exchange in 3:
  game.Pair.record_exchange(game,lead,[miss])
 assert(game.Pair.ready_guard(game,lead)==escort)
 var resumed=Rules.new(edition.content)
 assert(resumed.import_code(game.export_code("battle"))=="battle")
 assert(resumed.Pair.ready_guard(resumed,resumed.at(Vector2i(12,5))).name=="Winch guard")
 var next=game.strike(sera,lead,{"hit":100,"crit":0,"damage":100})
 assert(next.guard_id==escort.id)
 game.strike(sera,lead,{"hit":100,"crit":0,"damage":100})
 assert(lead.hp==0 and escort.hp>0 and not escort.has("paired") and escort in game.living("enemy"))
 assert(game.rewind.use(game) and game.Pair.ready_guard(game,game.at(Vector2i(12,5))).name=="Winch guard")
 var invalid=draft.data.duplicate(true)
 invalid.chapters[game.chapter].level.enemies[2].guard_escort="Missing escort"
 assert("shield escort" in draft.decode(JSON.stringify(invalid)))
 print("PASS: Pale Weir shield escort stays on its leader’s tile, blocks landed hits, recharges, survives saves, resumes after a defeat and restores with Phase Recall")
 quit()
