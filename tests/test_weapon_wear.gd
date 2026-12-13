extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const ActionRange=preload("res://scripts/action_range.gd")
const Tactics=preload("res://scripts/tactics.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Shutdown=preload("res://tests/helpers/game_shutdown.gd")
func _initialize():call_deferred("run")
func run():
 var game=Rules.new();game.chapter=4;game.trials.flags.durability=true
 var leader=game.roster[0]
 assert(game.equip(leader,"dueling_sword"))
 leader.weapon_uses={"dueling_sword":1}
 game.start_battle()
 var actor=game.living("player")[0];var target=game.living("enemy")[0]
 actor.speed=30;target.speed=3;actor.x=1;actor.y=3;target.x=2;target.y=3
 assert(not game.forecast(actor,target).double)
 var result=game.combat(actor,target)
 assert(result[0].broken=="Dueling blade" and result.filter(func(event):return event.actor==actor.id).size()==1)
 assert(game.Wear.remaining(game,actor,game.item_for(actor))==0)
 assert(not game.can_attack(actor,target))
 assert(ActionRange.tiles(game,actor,{game.pos(actor):0}).is_empty() and Tactics.new().threatened_tiles(game,actor).is_empty())
 var restored=Rules.new()
 assert(restored.restore_save(game.save_data("battle").duplicate(true))=="battle")
 assert(restored.units[0].weapon_uses.dueling_sword==0)
 game.begin_enemy_phase();assert(actor.item=="dueling_sword")
 game.next_player_turn();assert(actor.item=="iron_sword")
 game.finish_chapter()
 assert(leader.weapon_uses.dueling_sword==0 and not game.equip(leader,"dueling_sword"))
 var blade=game.equipment.filter(func(item):return item.id=="dueling_sword")[0]
 assert(game.Wear.repair(game,leader,blade) and game.equip(leader,blade.id))
 leader.weapon_uses.dueling_sword=2
 assert(not game.Wear.repair(game,leader,blade))
 var invalid=game.save_data("camp").duplicate(true);invalid.roster[0].weapon_uses.dueling_sword=999
 assert(not game.valid_save(invalid))
 game.start_battle();var staff=game.living("player").filter(func(ally):return ally.weapon=="staff")[0]
 staff.item="mend_staff";staff.weapon_uses={"mend_staff":1};actor=game.living("player")[0]
 staff.x=actor.x;staff.y=actor.y+1;actor.hp=1
 assert(game.heal(staff,actor) and staff.weapon_uses.mend_staff==0)
 game.trials.flags.durability=false;assert(game.Wear.usable(game,staff))
 print("PASS: last use consumes one strike, blocks extra blows and hostile reach, staff uses, battle resume, spare timing, repair allowance, malformed wear rejection and optional switch")
 await verify_arena_feedback()
 quit()

func verify_arena_feedback():
 var app=load("res://main.tscn").instantiate();app.settings_path="";app.save_path=""
 root.add_child(app);await process_frame
 var content=app.roads_between_campaign().content
 for mode in ["hit","miss","ordinary","skip"]:
  var game=Rules.new(content)
  assert(Debug.start(game,"last_edge",4448))
  var attacker=game.at(Vector2i(8,4))
  var defender=game.living("enemy").filter(func(unit):return game.distance(attacker,unit)==1)[0]
  if mode=="miss":defender.speed=attacker.speed+24
  else:defender.speed=attacker.speed
  if mode=="ordinary":attacker.weapon_uses.dueling_sword=2
  var hit_chance=game.forecast(attacker,defender).hit
  var seed_value=-1
  for value in range(80):
   game.rng.seed=value
   if game.roll_weapon_hit(hit_chance)==(mode!="miss"):
    seed_value=value
    break
  assert(seed_value>=0)
  game.rng.seed=seed_value
  app.game=game;app.make_map();app.show_battle()
  var hp={attacker.id:attacker.hp,defender.id:defender.hp}
  var events=game.combat(attacker,defender)
  assert(events[0].hit==(mode!="miss") and events[0].has("broken")== (mode!="ordinary"))
  var committed=game.save_data("battle").duplicate(true)
  var seen={"spent":false,"chips":false}
  var observe=func():
   var hud=app.ui.get_node_or_null("CombatHUD")
   if hud==null:return
   var weapon=hud.records[attacker.id].weapon
   if weapon.text.begins_with("Spent · "):
    assert(weapon.text=="Spent · Dueling blade" and weapon.tooltip_text=="Dueling blade")
    seen.spent=true
   var chips=app.stage.get_node_or_null("SpentEdgeChips")
   if chips!=null:
    assert(chips.get_child_count()==3 and chips.global_position.is_finite() and seen.spent)
    seen.chips=true
    if mode=="skip":app.skip_battle_playback()
  process_frame.connect(observe)
  await app.cinematic(attacker,defender,events,hp)
  process_frame.disconnect(observe)
  assert(seen.spent==(mode!="ordinary") and seen.chips==(mode in ["hit","skip"]),str([mode,seen]))
  assert(app.stage.get_node_or_null("SpentEdgeChips")==null and not app.ui.has_node("CombatHUD"))
  assert(game.save_data("battle")==committed)
 await Shutdown.dispose(app)
 print("PASS: the arena marks a spent blade on hit or miss, metal chips follow contact only, and Skip preserves the committed wear and battle")
