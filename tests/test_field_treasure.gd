extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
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
  restored.start_battle();assert(restored.Treasure.unopened(restored).is_empty() and restored.Workshop.ingots(restored)==before+int(site.chest.ingots))
  game=Rules.new(content);game.chapter=chapter;game.trials.flags.treasure=true;game.deployed=["lyra","nell"];game.start_battle()
  holder=game.living("enemy").filter(func(u):return u.name==site.chest.keeper)[0]
  thief=game.living("player").filter(func(u):return u.job=="Duelist")[0];thief.x=site.position[0];thief.y=site.position[1]
  assert(game.Treasure.can_open(game,thief,site));holder.hp=0;game.commit_casualties()
  assert(game.Treasure.key_token(game,site) in game.story_seen)
 print("PASS: real keyholders, stealable finite tonics, speed-gated theft, picking, saved keys and one-time treasure that funds the personal forge")
 quit()
