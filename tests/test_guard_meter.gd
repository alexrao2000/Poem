extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const FieldAssists=preload("res://scripts/field_assists.gd")
const Shutdown=preload("helpers/game_shutdown.gd")

func _initialize():call_deferred("run")

func by_id(game,id: String) -> Dictionary:
 return game.units.filter(func(unit):return unit.id==id)[0]

func run():
 var game=Rules.new();assert(Debug.start(game,"guard_meter",927))
 var lead=by_id(game,"lyra");var partner=by_id(game,"oren");var foe=by_id(game,"enemy_1")
 assert(game.Pair.guard_progress(game,lead)==2 and not game.Pair.brace(game,lead))
 assert(not game.forecast(foe,lead).first_guard)
 var partial=game.save_data("battle").duplicate(true)
 var exchange=game.combat(lead,foe)
 assert(not exchange.is_empty() and not exchange.any(func(event):return event.has("guard_id")))
 assert(game.Pair.guard_progress(game,lead)==3 and game.Pair.ready_guard(game,lead)==partner)
 assert(not game.strike(foe,lead,{"damage":99,"hit":0,"crit":50}).hit)
 assert(game.Pair.guard_progress(game,lead)==3)
 var full=game.save_data("battle").duplicate(true)
 var copy=Rules.new();assert(copy.restore_save(JSON.parse_string(JSON.stringify(full)))=="battle")
 assert(copy.Pair.ready_guard(copy,by_id(copy,"lyra")).id=="oren")
 game.trials.flags.guard_meter=false
 assert(game.Pair.ready_guard(game,lead)==null and partner.guard_marks==3)
 game.trials.flags.guard_meter=true
 game.begin_enemy_phase();assert(game.Pair.guard_progress(game,lead)==3)
 foe.speed=48;foe.pow=0
 assert(game.forecast(foe,lead).first_guard)
 exchange=game.combat(foe,lead)
 assert(exchange[0].guard_id=="oren" and exchange[0].damage==0 and not exchange[0].crit)
 assert(game.Pair.ready_guard(game,lead)==null and not partner.has("guard_marks"))
 game.next_player_turn();assert(game.Pair.guard_progress(game,lead)==0)
 var invalid=partial.duplicate(true);invalid.units.filter(func(unit):return unit.id=="oren")[0].guard_marks=4
 assert(copy.restore_save(invalid).is_empty())
 invalid=partial.duplicate(true);invalid.units.filter(func(unit):return unit.id=="ivo")[0].guard_marks=2
 assert(copy.restore_save(invalid).is_empty())
 var old=partial.duplicate(true);old.trials.flags.erase("guard_meter");old.units.filter(func(unit):return unit.id=="oren")[0].erase("guard_marks")
 assert(copy.restore_save(old)=="battle" and copy.Pair.brace(copy,by_id(copy,"lyra")))
 for command in ["switch","separate","handoff","fall"]:
  assert(copy.restore_save(partial)=="battle")
  lead=by_id(copy,"lyra");partner=by_id(copy,"oren")
  match command:
   "switch":assert(copy.Pair.switch_lead(copy,lead))
   "separate":assert(copy.DeathDoor.drop(copy,lead,copy.DeathDoor.drop_positions(copy,lead)[0]))
   "handoff":
    var recipient=by_id(copy,"ivo");recipient.x=9;recipient.y=4
    by_id(copy,"enemy_1").y=5
    assert(FieldAssists.apply(copy,lead,recipient,"give_passenger") and partner.carried_by=="ivo")
   "fall":
    lead.hp=0;copy.DeathDoor.fall(copy,lead)
  assert(not partner.has("guard_marks"),"A %s clears the old formation’s marks"%command)
 await verify_controls()
 print("PASS: guard marks charge once per exchange, survive saves and phases, block the next landed hit with no immediate refill, and clear on formation changes; manual brace and old saves still work")
 quit()

func verify_controls():
 var app=load("res://main.tscn").instantiate()
 app.settings_path="";app.save_path="/private/tmp/poem-guard-meter-%d.json"%Time.get_ticks_usec()
 root.add_child(app);await process_frame
 assert(Debug.start(app.game,"guard_meter",927))
 app.make_map();app.show_battle()
 app.click_tile(app.game.pos(by_id(app.game,"lyra")),"lyra")
 await process_frame;await process_frame
 var marks=app.side.find_child("PartnerGuardMarks",true,false)
 assert(marks.text.ends_with("2/3") and marks.get_line_count()==1)
 assert(app.side.find_child("PartnerGuardPips",true,false).value==2 and app.side.find_child("BraceTogether",true,false)==null)
 app.game.trials.flags.guard_meter=false;app.update_side()
 assert(app.side.find_child("PartnerGuardMarks",true,false)==null and app.side.find_child("BraceTogether",true,false)!=null)
 await Shutdown.dispose(app)
