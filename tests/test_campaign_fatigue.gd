extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Card=preload("res://scripts/company_card.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
func _initialize():call_deferred("run")

func run():
 var game=Rules.new();game.chapter=5;game.deployed=["lyra","oren","ivo","sera"]
 game.trials.flags.fatigue=true;game.start_battle()
 var knight=game.living("player")[1];var cleric=game.living("player")[2]
 if cleric.id!="ivo":cleric=game.living("player").filter(func(u):return u.id=="ivo")[0]
 var leader=game.living("player")[0];var foe=game.living("enemy")[0]
 knight.fatigue=game.Fatigue.limit(knight)-1
 var strike=game.strike(knight,foe,{"damage":1,"hit":0,"crit":0});assert(not strike.hit and game.Fatigue.resting(game,knight) and game.can_act(knight))
 game.Fatigue.exert(game,leader,20);assert(not leader.has("fatigue"))
 cleric.x=leader.x;cleric.y=leader.y+1;leader.hp-=4
 assert(game.heal(cleric,leader) and cleric.fatigue==2)
 var saved=game.save_data("battle").duplicate(true);var restored=Rules.new();assert(restored.restore_save(saved)=="battle")
 var survivor=restored.units.filter(func(u):return u.id=="oren")[0]
 assert(survivor.fatigue==restored.Fatigue.limit(survivor))
 restored.finish_chapter();assert("oren" not in restored.deployed and restored.deployed.size()==int(restored.info().deployment))
 var tired=restored.roster.filter(func(u):return u.id=="oren")[0]
 assert(restored.Fatigue.resting(restored,tired) and tired in restored.available())
 var camp=restored.save_data("camp").duplicate(true);var copy=Rules.new();assert(copy.restore_save(camp)=="camp")
 var card=Card.new();root.add_child(card)
 card.configure(tired,tired.job,null,restored.item_for(tired),false,true,false,false,26,{"fatigue":tired.fatigue,"limit":restored.Fatigue.limit(tired),"resting":true})
 assert(card.deploy_button.disabled and not card.portrait_button.disabled and card.state_label.text.contains("RESTING"));card.free()
 copy.trials.flags.fatigue=false;copy.deployed=["oren"];copy.start_battle();assert(copy.living("player")[0].id=="oren")
 copy.finish_chapter();assert(copy.roster.filter(func(u):return u.id=="oren")[0].fatigue==tired.fatigue)
 restored.deployed=["oren"];restored.start_battle();assert(restored.living("player").size()>0 and not restored.living("player").any(func(u):return u.id=="oren"))
 restored.finish_chapter();assert(not tired.has("fatigue") and not restored.Fatigue.resting(restored,tired))
 var old=game.save_data("battle").duplicate(true);old.trials.flags.erase("fatigue")
 for u in old.units:u.erase("fatigue")
 assert(Rules.new().restore_save(old)=="battle")
 print("PASS: missed strikes, staff exertion, free leader deployment, uninterrupted turns, replacements, dossier access, full rest, suspended rules and old saves")
 check_rest_draughts()
 quit()

func check_rest_draughts():
 var game=Rules.new()
 assert(Debug.start(game,"rest_draughts",47013))
 var oren=game.roster.filter(func(unit):return unit.id=="oren")[0]
 var ivo=game.roster.filter(func(unit):return unit.id=="ivo")[0]
 var section=game.trials.section_start(game.chapter)
 assert(game.Fatigue.draught_available(game) and "oren" not in game.deployed and "ivo" not in game.deployed)
 assert(not game.Fatigue.use_draught(game,oren.duplicate(true)))
 game.trials.flags.fatigue=false
 assert(not game.Fatigue.use_draught(game,oren))
 game.trials.flags.fatigue=true
 var older=game.save_data("camp").duplicate(true)
 older.trials.flags.erase("rest_draughts")
 var copy=Rules.new()
 assert(copy.restore_save(older)=="camp" and not copy.Fatigue.draught_available(copy))
 assert(game.Fatigue.use_draught(game,oren) and not game.Fatigue.resting(game,oren))
 assert(game.Fatigue.resting(game,ivo) and not game.Fatigue.use_draught(game,ivo))
 assert(copy.import_code(game.export_code("camp"))=="camp" and copy.rest_draughts_used==[section])
 assert(not copy.Fatigue.draught_available(copy))
 for invalid in [[section,section],[section+1],[true],"used"]:
  var altered=game.save_data("camp").duplicate(true);altered.rest_draughts_used=invalid
  assert(not copy.valid_save(altered),str(invalid))
 copy.trials.flags.rest_draughts=false;copy.trials.flags.rest_draughts=true
 assert(not copy.Fatigue.draught_available(copy))
 copy.deployed=["lyra","oren","ivo"];copy.start_battle()
 assert(copy.living("player").any(func(unit):return unit.id=="oren"))
 assert(not copy.living("player").any(func(unit):return unit.id=="ivo"))
 for ally in copy.living("player"):ally.hp=0
 assert(copy.retry_battle() and not copy.Fatigue.draught_available(copy))
 copy.chapter=copy.trials.section_end(copy.chapter,copy.content.chapters.size())+1
 assert(copy.Fatigue.draught_available(copy))

 assert(Debug.start(game,"rest_draughts",47013))
 game.trials.flags.section_restarts=true;game.permadeath=true
 game.trials.capture_section(game)
 oren=game.roster.filter(func(unit):return unit.id=="oren")[0]
 var fatigue_before=int(oren.fatigue)
 assert(game.Fatigue.use_draught(game,oren))
 game.start_battle()
 game.living("player").filter(func(unit):return unit.id=="lyra")[0].hp=0
 assert(game.retry_battle() and game.Fatigue.draught_available(game))
 oren=game.roster.filter(func(unit):return unit.id=="oren")[0]
 assert(oren.fatigue==fatigue_before and game.rest_draughts_used.is_empty())
 print("PASS: one optional rest draught per section, legal deployment after treatment, exact transfer, normal retries, and paired restoration of fatigue and supply on a section restart")
