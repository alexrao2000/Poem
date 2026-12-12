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
 check_combination()
 await check_menu()
 print("PASS: convoy issues, full packs, trades, durability, smithwork, supply combination and save persistence")
 quit()

func check_combination():
 var game=Rules.new()
 game.chapter=5
 var lyra=recruit(game.roster,"lyra")
 game.trials.flags.convoy=true
 game.trials.flags.durability=true
 game.trials.flags.forging=true
 for id in ["dueling_sword","mend_staff","javelin"]:assert(issue(game,lyra,id))
 assert(game.equip(lyra,"dueling_sword") and game.Workshop.forge(game,lyra,"dueling_sword"))
 var ingots=game.Workshop.ingots(game)
 game.Wear.spend(game,lyra,9)
 var spare={"id":"dueling_sword","uses":12}
 var forged_spare={"id":"dueling_sword","uses":3,"forge":1}
 game.convoy.stored=[forged_spare,spare]
 assert(game.Supply.combine_preview(game,lyra,0,forged_spare).is_empty())
 assert(game.Supply.combine_preview(game,lyra,-1,spare).is_empty())
 assert(game.Supply.combine_preview(game,lyra,1,{"id":"dueling_sword","uses":0}).is_empty())
 var preview=game.Supply.combine_preview(game,lyra,1,spare)
 assert(preview=={"carried":9,"spare":12,"result":18,"capacity":18,"surplus":3})
 game.Wear.spend(game,lyra)
 assert(not game.Supply.combine(game,lyra,1,spare,preview))
 assert(lyra.weapon_uses.dueling_sword==8 and game.convoy.stored.size()==2)
 preview=game.Supply.combine_preview(game,lyra,1,spare)
 assert(game.Supply.combine(game,lyra,1,spare,preview))
 assert(not game.Supply.combine(game,lyra,1,spare,preview))
 assert(game.convoy.stored==[forged_spare] and game.Supply.pack(game,lyra).size()==3)
 assert(lyra.weapon_uses.dueling_sword==18 and lyra.forge_levels.dueling_sword==1 and lyra.item=="dueling_sword")
 assert(not lyra.has("last_repair") and game.Workshop.ingots(game)==ingots-1)
 var restored=Rules.new()
 assert(restored.import_code(game.export_code("camp"))=="camp")
 assert(restored.convoy.stored.size()==1 and restored.convoy.stored[0].id==forged_spare.id)
 assert(int(restored.convoy.stored[0].uses)==3 and int(restored.convoy.stored[0].forge)==1 and int(restored.roster[0].weapon_uses.dueling_sword)==18)
 var ivo=recruit(game.roster,"ivo")
 assert(not issue(game,ivo,"mend_staff"))
 assert(game.Supply.deposit(game,lyra,"mend_staff"))
 assert(game.Supply.withdraw(game,ivo,1,game.convoy.stored[1]))
 var staff=game.Supply.stock_item(game,"mend_staff")
 assert(game.equip(ivo,staff.id))
 game.Wear.spend(game,ivo,game.Wear.capacity(game,staff))
 var broken={"id":staff.id,"uses":0}
 var other={"id":staff.id,"uses":4}
 game.convoy.stored.append(broken)
 game.convoy.stored.append(other)
 assert(game.Supply.combine_preview(game,ivo,1,broken).is_empty())
 preview=game.Supply.combine_preview(game,ivo,2,other)
 assert(preview.result==4 and game.Supply.combine(game,ivo,2,other,preview))
 assert(game.Wear.remaining(game,ivo,staff)==4)
 game.convoy.stored.append(other)
 game.trials.flags.durability=false
 assert(game.Supply.combine_preview(game,ivo,2,other).is_empty())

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
 app.game.trials.flags.durability=true
 assert(app.game.equip(lyra,"dueling_sword"))
 app.game.Wear.spend(app.game,lyra,7)
 app.game.convoy.stored=[{"id":"dueling_sword","uses":5}]
 app.show_convoy(lyra)
 app.ui.find_child("CombineStock_0",true,false).pressed.emit()
 assert(app.screen=="convoy_combination" and lyra.weapon_uses.dueling_sword==11)
 var return_button=app.ui.find_children("*","Button",true,false).filter(func(button):return button.text=="Return to convoy")[0]
 return_button.pressed.emit()
 assert(app.screen=="convoy" and app.game.convoy.stored.size()==1 and lyra.weapon_uses.dueling_sword==11)
 app.ui.find_child("CombineStock_0",true,false).pressed.emit()
 app.ui.find_child("ConfirmSupplyCombination",true,false).pressed.emit()
 assert(app.screen=="convoy" and app.game.convoy.stored.is_empty() and lyra.weapon_uses.dueling_sword==16)
 var reopened=Rules.new()
 assert(reopened.load_game(app.save_path)=="camp" and reopened.roster[0].weapon_uses.dueling_sword==16)
 assert(app.game.equip(lyra,"iron_sword"))
 app.game.start_battle()
 app.selected=recruit(app.game.units,"lyra")
 app.make_map()
 app.show_field_pack()
 await process_frame
 var panel=app.ui.find_child("FieldPackPanel",true,false)
 assert(panel.size.y<app.ui.size.y*.7 and panel.position.x>0)
 assert(app.ui.find_child("FieldPackReturn",true,false).has_focus())
 var blade=app.ui.find_children("*","Button",true,false).filter(func(b):return b.text.begins_with("Equip Dueling blade"))
 assert(blade.size()==1 and not blade[0].disabled)
 blade[0].pressed.emit()
 assert(app.screen=="battle" and app.selected.item=="dueling_sword" and not app.selected.acted)
 var ally=recruit(app.game.units,"oren")
 var tile=app.game.pos(app.selected)+Vector2i.RIGHT
 ally.x=tile.x;ally.y=tile.y
 app.selected.pack=["dueling_sword","tempered_sword","mend_staff"]
 ally.pack=["war_hammer","longbow","beacon_staff"]
 app.ui.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT);app.ui.size=Vector2(720,640)
 app.show_field_pack();await process_frame;await process_frame
 panel=app.ui.find_child("FieldPackPanel",true,false)
 var back=panel.find_child("FieldPackReturn",true,false)
 var scroll=panel.find_children("*","ScrollContainer",true,false)[0]
 var offers=scroll.find_children("*","Button",true,false).filter(func(button):return button.text.begins_with("Swap "))
 assert(offers.size()==9 and Rect2(Vector2.ZERO,app.ui.size).encloses(panel.get_global_rect()))
 offers.back().grab_focus()
 await process_frame;await process_frame
 assert(scroll.get_global_rect().grow(1).encloses(offers.back().get_global_rect()))
 assert(panel.get_global_rect().encloses(back.get_global_rect()))
 print("PASS: a small field pack leaves the battlefield open, and all nine swaps and the return button remain reachable at a narrow size.")
 await preload("helpers/game_shutdown.gd").dispose(app)
 await process_frame
