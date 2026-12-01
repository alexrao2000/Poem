extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Drills=preload("res://scripts/debug_experiments.gd")
const Forecast=preload("res://scripts/battle_forecast.gd")
func _initialize():call_deferred("run")
func member(game,id):
 return game.units.filter(func(unit):return unit.id==id)[0]
func run():
 var game=Rules.new();assert(Drills.start(game,"shield_pair",0))
 var hero=member(game,"lyra");var knight=member(game,"oren")
 var raider=game.units.filter(func(enemy):return enemy.team=="enemy" and enemy.weapon=="axe")[0]
 raider.x=hero.x+1;raider.y=hero.y+1
 assert(game.Pair.join(game,knight,hero))
 game.trials.flags.partner_guard=true;game.trials.flags.weapon_break=true
 assert(game.Pair.brace(game,hero) and game.Pair.ready_guard(game,hero)==knight)
 game.begin_enemy_phase()
 var held=game.save_data("battle").duplicate(true)
 var resumed=Rules.new();assert(resumed.restore_save(held)=="battle" and resumed.Pair.ready_guard(resumed,member(resumed,"lyra")).id=="oren")
 var miss=false;var shield=false
 for seed_value in 180:
  assert(resumed.restore_save(held)=="battle")
  var protected=member(resumed,"lyra");var foe=member(resumed,raider.id)
  foe.x=protected.x+1;foe.y=protected.y
  var old_hp=protected.hp
  resumed.rng.seed=seed_value
  var result=resumed.strike(foe,protected)
  assert(result.damage==0 and protected.hp==old_hp and not result.crit)
  if result.hit:
   assert(result.guard_name=="Oren" and resumed.Pair.ready_guard(resumed,protected)==null);shield=true
  else:
   assert(not result.has("guard_id") and resumed.Pair.ready_guard(resumed,protected)!=null);miss=true
  if shield and miss:break
 assert(shield and miss)
 game.next_player_turn()
 assert(game.Pair.ready_guard(game,hero)==null)
 raider.x=hero.x+1;raider.y=hero.y;raider.hp=raider.max_hp;hero.speed=4;raider.speed=12
 var branch=game.save_data("battle").duplicate(true)
 var landed=false;var countered=false
 for seed_value in 180:
  assert(resumed.restore_save(branch)=="battle")
  var leader=member(resumed,"lyra");var defender=member(resumed,raider.id)
  assert(resumed.can_attack(leader,defender))
  var f=resumed.forecast(leader,defender)
  assert(f.break_on_hit and f.counter and not f.first_guard)
  var order=Forecast.OrderStrip.new();order.configure(leader,defender,f,resumed.forecast(defender,leader))
  assert(order.order==[leader.id]);order.free()
  resumed.rng.seed=seed_value
  var events=resumed.combat(leader,defender)
  if events[0].hit:
   assert(events[0].get("weapon_break",false) and events.size()==1);landed=true
  else:
   assert(events.size()>1 and events[1].actor==defender.id);countered=true
  if landed and countered:break
 assert(landed and countered)
 await verify_reversal_weapons()
 print("PASS: partner guard saves and expires, misses preserve it, a hit consumes it, triangle break prevents retaliation and a missed opener still allows it")
 quit()

func verify_reversal_weapons():
 var app=load("res://main.tscn").instantiate()
 app.settings_path="";app.save_path="";root.add_child(app);await process_frame
 var game=app.game
 var reversed={"sword":"hookguard_sword","lance":"forkhead_lance","axe":"bearded_axe"}
 var standard=game.DEFAULT_ITEMS
 var ranks=[["sword","axe",1],["axe","lance",1],["lance","sword",1],["lance","axe",-1],
  ["sword","sword",0],["axe","bow",0],["lance","magic",0],["sword","staff",0]]
 game.trials.flags.weapon_break=true
 for row in ranks:
  var a=game.roster.filter(func(unit):return unit.weapon==row[0])[0].duplicate(true)
  var b=game.roster.filter(func(unit):return unit.weapon==row[1])[0].duplicate(true)
  a.team="player";b.team="enemy";a.x=4;a.y=4;b.x=5;b.y=4
  for left in [false,true]:
   for right in [false,true]:
    a.item=reversed[row[0]] if left else standard[row[0]]
    b.item=reversed.get(row[1],standard[row[1]]) if right else standard[row[1]]
    game.normalize_equipment(a);game.normalize_equipment(b)
    var active=row[2]!=0 and left!=right
    var advantage=-int(row[2]) if active else int(row[2])
    var forecast=game.forecast(a,b)
    assert(forecast.triangle==advantage and forecast.break_on_hit==(advantage>0))
    assert(forecast.get("triangle_reversed",false)==active and game.forecast(b,a).triangle==-advantage)
 game.chapter=4
 var lyra=game.roster[0]
 assert(not game.equip(lyra,reversed.sword))
 game.chapter=5
 assert(game.equip(lyra,reversed.sword))
 game.start_battle()
 var equipped=member(game,"lyra")
 var saved=game.save_data("battle").duplicate(true)
 var loaded=Rules.new();assert(loaded.restore_save(saved)=="battle" and member(loaded,"lyra").item==reversed.sword)
 var lance=game.roster.filter(func(unit):return unit.weapon=="lance")[0].duplicate(true)
 lance.team="enemy";lance.x=equipped.x+1;lance.y=equipped.y;lance.item=standard.lance
 var shell=Control.new();shell.size=Vector2(1280,720);root.add_child(shell)
 var preview=Forecast.new();preview.configure(shell,game,equipped,lance,[null,null])
 assert(preview.records[0].matchup.advantage==1 and preview.records[0].matchup.tooltip_text.contains("Reversed weapon triangle"))
 assert(preview.records[0].icon.texture.resource_path.ends_with("hookguard_sword.svg"))
 lance.id="lance_reversal_probe";lance.hp=160;lance.max_hp=160
 equipped.speed=80;game.units.append(lance)
 var exchange=game.combat(equipped,lance)
 assert(not exchange.is_empty() and exchange[0].get("weapon_break",false))
 assert(exchange.all(func(event):return event.actor==equipped.id))
 assert(exchange[0].exchange_forecast[equipped.id].triangle_reversed)
 shell.queue_free()
 app.prepare_stage_preview({"environment":"village"})
 for kind in reversed:
  var unit=game.roster.filter(func(entry):return entry.weapon==kind)[0].duplicate(true)
  for team in ["player","enemy"]:
   unit.team=team;unit.item=reversed[kind]
   var actor=app.make_fighter(unit,Vector3.ZERO)
   assert(actor.has_meta("source_model"),"Reversal weapons retain their fitted combat model")
   var equipment_node=actor.model.get_node("Rig/Armature/Skeleton3D/WeaponHand/Grip")
   assert(equipment_node.get_node("Weapon").get_meta("equipment")==unit.item)
   actor.queue_free()
 await preload("helpers/game_shutdown.gd").dispose(app)
 print("PASS: three reversal weapons, both attack directions, cancelling reversals, neutral matchups, weapon break, chapter unlock, resumed equipment, forecast and six revised rigs")
