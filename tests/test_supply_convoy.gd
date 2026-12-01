extends SceneTree
const Rules=preload("res://scripts/rules.gd")
func _initialize():call_deferred("run")

func recruit(units: Array,id: String) -> Dictionary:
 return units.filter(func(unit):return unit.id==id)[0]

func issue(game,unit,id: String) -> bool:
 return game.Supply.withdraw(game,unit,-1,{"id":id})

func run():
 var game=Rules.new()
 var lyra=recruit(game.roster,"lyra")
 var oren=recruit(game.roster,"oren")
 game.chapter=5
 assert(game.equip(lyra,"tempered_sword"))
 game.trials.flags.convoy=true
 game.trials.flags.forging=true
 game.trials.flags.durability=true
 assert(game.equip(lyra,"iron_sword") and "tempered_sword" in lyra.pack)
 assert(not game.equip(lyra,"dueling_sword") and not game.Workshop.forge(game,lyra,"dueling_sword"))
 assert(issue(game,lyra,"dueling_sword") and not issue(game,oren,"dueling_sword"))
 assert(game.equip(lyra,"dueling_sword") and game.Workshop.forge(game,lyra,"dueling_sword"))
 game.Wear.spend(game,lyra)
 var balance=game.Workshop.ingots(game)
 assert(game.Supply.deposit(game,lyra,"dueling_sword") and lyra.item=="iron_sword")
 assert(game.Workshop.ingots(game)==balance and game.convoy.stored==[{"id":"dueling_sword","uses":17,"forge":1}])
 assert(not game.Supply.withdraw(game,oren,0,{"id":"dueling_sword"}))
 assert(game.Supply.withdraw(game,oren,0,game.convoy.stored[0]) and not game.equip(oren,"dueling_sword"))
 assert(game.Workshop.ingots(game)==balance)
 for id in ["recurve","gale"]:assert(issue(game,oren,id))
 assert(not issue(game,oren,"light_lance"))
 for id in ["mend_staff","javelin"]:assert(issue(game,lyra,id))
 var camp=JSON.parse_string(JSON.stringify(game.save_data("camp")))
 assert(Rules.new().restore_save(camp)=="camp")
 var corrupt=camp.duplicate(true);corrupt.convoy.stored=[{"id":"javelin","uses":99}]
 assert(not game.valid_save(corrupt))
 corrupt=camp.duplicate(true);recruit(corrupt.roster,"oren").pack="dueling_sword";assert(not game.valid_save(corrupt))
 game.start_battle()
 var a=recruit(game.units,"lyra");var b=recruit(game.units,"oren")
 var original=Vector2i(b.x,b.y)
 b.x=a.x+2;b.y=a.y
 assert(not game.Supply.trade(game,b,a,"dueling_sword","javelin"))
 b.x=a.x+1
 assert(not game.Supply.trade(game,b,a,"dueling_sword",""))
 assert(game.Supply.trade(game,b,a,"dueling_sword","javelin") and b.acted and not a.acted)
 assert(game.Supply.equip_field(game,a,"dueling_sword") and not a.acted)
 assert(not game.Supply.equip_field(game,b,"javelin"))
 assert(game.item_for(a).name.ends_with("+1") and game.Wear.remaining(game,a,game.item_for(a))==17)
 game.Wear.spend(game,a)
 b.x=original.x;b.y=original.y
 var resumed=Rules.new()
 assert(resumed.restore_save(JSON.parse_string(JSON.stringify(game.save_data("battle"))))=="battle")
 resumed.finish_chapter()
 var owner=recruit(resumed.roster,"lyra")
 assert(owner.item=="dueling_sword" and owner.weapon_uses.dueling_sword==16 and owner.forge_levels.dueling_sword==1)
 assert(not recruit(resumed.roster,"oren").forge_levels.has("dueling_sword"))
 assert(resumed.Workshop.ingots(resumed)==balance+1 and "javelin" in recruit(resumed.roster,"oren").pack)
 resumed.trials.flags.convoy=false
 assert(resumed.equip(owner,"iron_sword") and resumed.equip(owner,"tempered_sword"))
 var classic=Rules.new().save_data("camp");classic.trials.flags.erase("convoy")
 assert(resumed.restore_save(classic)=="camp" and resumed.convoy.is_empty() and not resumed.trials.flags.convoy)
 await check_menu()
 print("PASS: finite issues, inherited equipment, full-pack exchanges, class restrictions, stored smithwork, field equip, wear, migration and save persistence")
 quit()

func check_menu():
 var app=load("res://main.tscn").instantiate()
 app.settings_path=""
 app.save_path="/private/tmp/poem-convoy-menu.json"
 root.add_child(app)
 await process_frame
 app.game.trials.flags.convoy=true
 var lyra=recruit(app.game.roster,"lyra")
 app.show_equipment(lyra)
 var open=app.ui.find_children("*","Button",true,false).filter(func(b):return b.text.begins_with("Supply convoy"))
 assert(open.size()==1)
 open[0].pressed.emit()
 assert(app.screen=="convoy")
 var issue_blade=app.ui.find_children("*","Button",true,false).filter(func(b):return b.text=="Withdraw Dueling blade")
 assert(issue_blade.size()==1 and not issue_blade[0].disabled)
 issue_blade[0].pressed.emit()
 assert("dueling_sword" in lyra.pack)
 app.game.start_battle()
 app.selected=recruit(app.game.units,"lyra")
 app.show_field_pack()
 var blade=app.ui.find_children("*","Button",true,false).filter(func(b):return b.text=="Equip Dueling blade")
 assert(blade.size()==1 and not blade[0].disabled)
 app.make_map()
 blade[0].pressed.emit()
 assert(app.screen=="battle" and app.selected.item=="dueling_sword" and not app.selected.acted)
 await preload("helpers/game_shutdown.gd").dispose(app)
 await process_frame
