extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Tactics=preload("res://scripts/tactics.gd")
func _initialize():call_deferred("run")
func run():
 var draft=Draft.new();draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty(),draft.playtest_problem())
 var edition=draft.compile()
 var content=edition.content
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
 verify_buried_cache(draft,content)
 verify_wage_ledger(edition)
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

func verify_buried_cache(draft,content: Dictionary):
 var game=Rules.new(content)
 assert(Debug.start(game,"reddeep_buried_cache",472019))
 var treasure=game.Treasure
 var cache=treasure.buried_caches(game.info())[0]
 var clue=game.info().site_scenes.filter(func(site):return site.id=="ash_yard_chalk")[0]
 var hale=game.at(Vector2i(12,16));var lyra=game.at(Vector2i(11,18));var nell=game.at(Vector2i(10,17))
 var original_ingots=game.Workshop.ingots(game)
 var random_state=game.rng.state
 assert(not game.unread_site_scene(cache) and not treasure.can_open(game,nell,cache))
 assert(treasure.search_buried(game,nell).is_empty() and not nell.acted)
 assert(game.move_unit(hale,Vector2i(12,17)) and game.wait_unit(hale))
 game.complete_site_scene(clue)
 assert(game.site_scene_seen(clue))
 verify_search_preview(game,cache)
 assert(treasure.searchable_caches(game,lyra)==[cache])
 game.trials.flags.treasure=false
 assert(treasure.search_buried(game,lyra).is_empty() and not lyra.acted)
 game.trials.flags.treasure=true
 assert(treasure.search_buried(game,lyra)=={"cache":{}} and lyra.acted)
 assert(game.Workshop.ingots(game)==original_ingots)
 assert(treasure.search_buried(game,nell).cache==cache and nell.acted)
 assert(game.rng.state==random_state and game.Workshop.ingots(game)==original_ingots+2)
 assert(treasure.searchable_caches(game,nell).is_empty())
 var restored=Rules.new(content)
 assert(restored.import_code(game.export_code("battle"))=="battle")
 assert(restored.Workshop.ingots(restored)==original_ingots+2)
 var invalid=game.save_data("battle",false).duplicate(true)
 invalid.story_seen.erase(game.site_scene_token(clue))
 assert(not restored.valid_save(invalid),"An imported cache must have a recorded clue")
 assert(restored.rewind.use(restored) and restored.Workshop.ingots(restored)==original_ingots)
 assert(restored.site_scene_token(clue) not in restored.story_seen)
 hale=restored.at(Vector2i(12,16));lyra=restored.at(Vector2i(11,18))
 assert(restored.move_unit(hale,Vector2i(12,17)) and restored.wait_unit(hale))
 restored.complete_site_scene(clue)
 assert(restored.move_unit(lyra,Vector2i(10,18)))
 assert(treasure.search_buried(restored,lyra).cache==cache and restored.Workshop.ingots(restored)==original_ingots+2)
 game.start_battle()
 assert(game.Workshop.ingots(game)==original_ingots+2,"A retry must not create more ingots")

 var transferred=Draft.new();assert(transferred.decode(draft.encode()).is_empty())
 var reddeep=transferred.data.chapters[9].level
 var authored=treasure.buried_caches(reddeep)[0]
 assert(authored==cache and transferred.playtest_problem().is_empty())
 authored[treasure.BURIED_CACHE].radius=2
 assert("inside the clue’s search radius" in transferred.playtest_problem())
 authored[treasure.BURIED_CACHE].radius=3
 authored[treasure.BURIED_CACHE].clue=""
 assert("separate dialogue tile" in transferred.playtest_problem())
 print("PASS: hidden, clue-gated Reddeep cache, empty searches, Duelist reach, a one-time saved reward, phase recall and draft validation")

func verify_search_preview(game,cache: Dictionary):
 var treasure=game.Treasure
 var center=Vector2i(12,17)
 var before=game.save_data("battle").duplicate(true)
 var area=treasure.search_preview(game)
 assert(treasure.visible_search_clues(game)==[center] and center in area and area.size()>1)
 assert(area.all(func(tile):return absi(tile.x-center.x)+absi(tile.y-center.y)<=3))
 var original_position=cache.position
 cache.position=[12,18]
 assert(treasure.search_preview(game)==area,"The outline must not depend on where the cache is buried")
 cache.position=original_position
 cache.name="Hidden author label"
 var host=Control.new();root.add_child(host)
 var card=preload("res://scripts/terrain_card.gd").new();card.configure(host)
 card.inspect(game,Vector2i(10,18))
 assert("Hidden author label" not in card.place.text)
 card.inspect(game,center)
 assert(card.dialogue.visible and "Clue read" in card.dialogue.text)
 host.free();cache.erase("name")
 game.info().fog_enabled=true;game.trials.flags.fog=true
 var sight={center:true,Vector2i(12,18):true}
 assert(treasure.search_preview(game,sight)==[center,Vector2i(12,18)])
 sight.erase(center)
 assert(treasure.visible_search_clues(game,sight).is_empty())
 game.info().erase("fog_enabled");game.trials.flags.fog=false
 assert(game.save_data("battle")==before)
 print("PASS: read clues show a fog-limited outline, hidden site names stay out of the terrain card, and previewing never changes the save")

func verify_wage_ledger(edition: Dictionary):
 var garden=Vector2i(7,9)
 var reflector=Vector2i(7,10)
 var outcome=Rules.Outcomes.token(9,"ash_yard_pay")
 for recovered in [false,true]:
  var game=Rules.new(edition.content)
  assert(Debug.start(game,"reddeep_buried_cache",83))
  var hale=game.at(Vector2i(12,16))
  assert(game.move_unit(hale,Vector2i(12,17)) and game.wait_unit(hale))
  game.complete_site_scene(game.site_events_at(Vector2i(12,17))[0])
  if recovered:
   assert(not game.Treasure.search_buried(game,game.at(Vector2i(10,17))).cache.is_empty())
  for enemy in game.living("enemy"):enemy.hp=0
  game.enemy_waves.clear()
  assert(game.result()=="victory" and game.finish_chapter() and game.info().place=="Crown Approach")
  var loaded=Rules.new(edition.content)
  assert(loaded.import_code(game.export_code("camp"))=="camp")
  var route=loaded.forward_approach(loaded.info(),loaded.story_seen,outcome)
  var opening=loaded.Outcomes.lines(edition.story,loaded.chapter,"opening",loaded.story_seen)
  var engine=edition.content.chapters.find_custom(func(level):return level.place=="The Sun Engine")
  var closing=loaded.Outcomes.lines(edition.story,engine,"closing",loaded.story_seen)
  assert(opening.any(func(line):return "ash-stained wage sheet" in line.text)==recovered)
  assert(closing.any(func(line):return "both copies of the wage sheet" in line.text)==recovered)
  assert(route.is_empty()!=recovered)
  assert(loaded.terrain(Vector2i(8,12))=="~")
  if not recovered:continue
  assert(route.name=="Gardeners’ walk" and route.positions.map(loaded.Winch.point)==[Vector2i(7,8),garden])
  var washhouse=loaded.Outcomes.token(9,"@refuge_vent_crew")
  var routes=loaded.forward_approaches(loaded.info(),loaded.story_seen+[washhouse])
  assert(routes.map(func(approach):return approach.name)==["Coal cart lane","Gardeners’ walk"])
  var resolved=preload("res://scripts/story_survivors.gd").resolve(opening,["hale"])
  assert(resolved.any(func(line):return line.speaker=="lyra" and "Take a copy home" in line.text))
  assert(Debug.start(loaded,"reddeep_wage_ledger",83))
  assert(loaded.import_code(loaded.export_code("camp"))=="camp")
  assert(not loaded.forward_deployment and loaded.deployment_slots().slice(4)==["hale","sera"])
  assert(loaded.deployment_units().all(func(unit):return unit.level>=11))
  loaded.forward_deployment=true;loaded.forward_approach_token=outcome
  loaded.start_battle()
  assert(loaded.at(Vector2i(1,3)).id=="lyra" and loaded.at(Vector2i(7,8)).id=="hale")
  var sera=loaded.at(garden)
  assert(sera.id=="sera" and loaded.move_unit(sera,reflector) and loaded.wait_unit(sera))
  loaded.complete_site_scene(loaded.site_events_at(reflector)[0])
  assert(loaded.Fog.known(loaded,Vector2i(11,12)))
  assert(loaded.import_code(loaded.export_code("battle"))=="battle" and loaded.deployment_approach().token==outcome)
  assert(loaded.rewind.use(loaded) and loaded.at(garden).id=="sera")
 print("PASS: recovering Reddeep’s pay unlocks the gardeners’ walk and hearing dialogue, preserves the moat, and puts the reflector one move from deployment")
