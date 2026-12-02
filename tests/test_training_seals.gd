extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Settings=preload("res://scripts/campaign_settings.gd")

func _initialize():
 call_deferred("run")

func run():
 var game=Rules.new()
 assert(Debug.start(game,"training_seals",Rules.DEFAULT_COMBAT_SEED))
 assert(game.chapter==4 and game.units.is_empty() and game.training_seals_remaining()==2)
 var lyra=game.roster[0]
 var oren=game.roster[1]
 var sera=game.roster[2]
 assert(lyra.level==10 and oren.level==10 and sera.level==10)
 assert(not game.promote(lyra,"bastion") and game.training_seals_remaining()==2)
 assert(game.promote(lyra,"standard_bearer") and lyra.used_training_seal)
 assert(not game.promote(lyra,"dawnblade") and game.training_seals_remaining()==1)
 assert(game.promote(oren,"bastion") and game.training_seals_remaining()==0)
 assert(not game.can_promote(sera,"sharpshooter") and not game.promote(sera,"sharpshooter"))
 oren.fallen=true;oren.fallen_chapter=game.chapter;oren.hp=0;game.deployed.erase(oren.id)
 assert(game.training_seals_remaining()==0)
 var ledger=JSON.parse_string(JSON.stringify(game.save_data("camp")))
 var restored=Rules.new()
 assert(restored.restore_save(ledger)=="camp" and restored.training_seals_remaining()==0)
 assert(restored.roster[0].promotion=="standard_bearer" and restored.roster[1].used_training_seal)
 restored.start_battle()
 assert(restored.units.any(func(u):return u.id=="lyra" and u.used_training_seal) and restored.valid_save(restored.save_data("battle")))
 restored.chapter=8
 assert(restored.training_seals_remaining()==1 and restored.promote(restored.roster[2],"sharpshooter"))

 var invalid=ledger.duplicate(true)
 invalid.roster[2].used_training_seal=true
 assert(not restored.valid_save(invalid))
 invalid.roster[2].promotion="sharpshooter"
 assert(not restored.valid_save(invalid),"A forged extra expenditure exceeds this chapter’s allowance")
 Settings.set_enabled(game,"limited_promotions",false)
 assert(game.promote(sera,"sharpshooter") and not sera.has("used_training_seal"))
 Settings.set_enabled(game,"limited_promotions",true)
 assert(game.roster[2].promotion=="sharpshooter" and game.training_seals_remaining()==0)

 var draft=Draft.new()
 draft.load_poem_template(false)
 draft.data.chapters[0].level.training_seals=0
 draft.data.chapters[1].level.training_seals=3
 draft.data.settings.limited_promotions=true
 var imported=Draft.new()
 assert(imported.decode(draft.encode()).is_empty())
 var authored=Rules.new(imported.compile().content)
 assert(authored.training_seals_issued(0)==0 and authored.training_seals_issued(1)==3 and authored.training_seals_issued(4)==4)
 imported.data.chapters[1].level.training_seals=5
 assert(imported.playtest_problem().contains("training seal allowance"))
 print("PASS: the Kingsroad setup has two seals, promoted and fallen recruits keep their expenditures through save and deployment, later sections restock, and the editor supports chapter allowances")
 quit()
