extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Tactics=preload("res://scripts/tactics.gd")
func _initialize():call_deferred("run")
func run():
 var draft=Draft.new();draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty(),draft.playtest_problem())
 var content=draft.compile().content
 for chapter in [16,24]:
  var game=Rules.new(content);game.chapter=chapter;game.deployed=["lyra","oren","nell"];game.trials.flags.treasure=true;game.start_battle()
  var site=game.Treasure.unopened(game)[0];var holder=game.living("enemy").filter(func(u):return u.name==site.chest.keeper)[0]
  var knight=game.living("player")[1];var thief=game.living("player").filter(func(u):return u.job=="Duelist")[0]
  knight.x=site.position[0];knight.y=site.position[1]
  assert(not game.Treasure.can_open(game,knight,site))
  knight.acted=true;assert(game.complete_site_scene(site).is_empty());knight.acted=false
  thief.x=holder.x-1;thief.y=holder.y;thief.speed=40;holder.speed=3;holder.held_tonics=1;thief.potions=1
  assert(game.Treasure.commands(game,thief,holder)==["key","tonic"])
  assert(game.Treasure.steal(game,thief,holder,"tonic") and thief.potions==2 and holder.held_tonics==0 and thief.acted)
  game.next_player_turn()
  assert(game.Treasure.steal(game,thief,holder,"key") and not game.Treasure.steal(game,thief,holder,"key"))
  var restored=Rules.new(content);assert(restored.restore_save(game.save_data("battle").duplicate(true))=="battle")
  knight=restored.units.filter(func(u):return u.id==knight.id)[0]
  var before=restored.Workshop.ingots(restored)
  assert(restored.Treasure.open_chest(restored,knight,site) and restored.Workshop.ingots(restored)==before+int(site.chest.ingots))
  restored.start_battle()
  assert(not restored.Treasure.unopened(restored).any(func(chest):return chest.id==site.id))
  assert(restored.Workshop.ingots(restored)==before+int(site.chest.ingots))
  game=Rules.new(content);game.chapter=chapter;game.trials.flags.treasure=true;game.deployed=["lyra","nell"];game.start_battle()
  holder=game.living("enemy").filter(func(u):return u.name==site.chest.keeper)[0]
  thief=game.living("player").filter(func(u):return u.job=="Duelist")[0];thief.x=site.position[0];thief.y=site.position[1]
  assert(game.Treasure.can_open(game,thief,site));holder.hp=0;game.commit_casualties()
  assert(game.Treasure.key_token(game,site) in game.story_seen)
 print("PASS: real keyholders, stealable finite tonics, speed-gated theft, picking, saved keys and one-time treasure that funds the personal forge")
 verify_enemy_theft(content)
 quit()

func verify_enemy_theft(content: Dictionary):
 var game=Rules.new(content);assert(Debug.start(game,"bent_tonic_theft",87))
 var tactics=Tactics.new()
 var guard=game.at(Vector2i(8,14));var oren=game.at(Vector2i(7,14));var nell=game.at(Vector2i(7,13))
 assert(guard.name=="Southfold guard" and oren.id=="oren" and nell.id=="nell")
 assert(game.Treasure.enemy_thief(game,guard) and game.attack_speed(guard)>game.attack_speed(oren))
 assert(game.attack_speed(nell)>game.attack_speed(guard))
 var opening=game.save_data("battle").duplicate(true)
 game.begin_enemy_phase()
 var rng=game.rng.state
 var action=tactics.plan(game,guard)
 assert(action.action=="steal_tonic" and action.position==game.pos(guard) and action.target==oren.id)
 game.trials.flags.enemy_tonic_theft=false
 assert(tactics.plan(game,guard).action!="steal_tonic" and not game.Treasure.steal_enemy_tonic(game,guard,oren))
 game.trials.flags.enemy_tonic_theft=true
 assert(not game.Treasure.steal_enemy_tonic(game,guard,nell))
 assert(tactics.apply_plan(game,guard,action).is_empty() and action.stolen_tonic)
 assert(guard.held_tonics==1 and guard.acted and oren.potions==1 and game.rng.state==rng)
 assert(not game.Treasure.steal_enemy_tonic(game,guard,oren))
 var loaded=Rules.new(content);assert(loaded.import_code(game.export_code("battle"))=="battle")
 guard=loaded.at(Vector2i(8,14));oren=loaded.at(Vector2i(7,14));nell=loaded.at(Vector2i(7,13))
 assert(guard.held_tonics==1 and guard.acted and oren.potions==1 and loaded.rng.state==rng)
 loaded.next_player_turn()
 assert(loaded.move_unit(nell,Vector2i(8,13)))
 assert(loaded.Treasure.commands(loaded,nell,guard)==["tonic"])
 assert(loaded.Treasure.steal(loaded,nell,guard,"tonic") and nell.potions==2 and guard.held_tonics==0)
 assert(loaded.rewind.use(loaded) and loaded.at(Vector2i(8,14)).held_tonics==1 and loaded.at(Vector2i(7,13)).potions==1)
 guard=game.at(Vector2i(8,14));guard.hp=2;game.next_player_turn();game.begin_enemy_phase()
 var healing=tactics.plan(game,guard)
 assert(healing.action=="tonic")
 tactics.apply_plan(game,guard,healing)
 assert(guard.held_tonics==0 and guard.hp>2)
 opening.trials.flags.erase("enemy_tonic_theft")
 assert(loaded.restore_save(opening)=="battle" and not loaded.trials.flags.enemy_tonic_theft)
 print("PASS: the Southfold guard spends one action to steal without a combat roll, saves the tonic, can drink it, or loses it to a faster recruit who can recall the phase")
