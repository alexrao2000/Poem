extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
func _initialize():call_deferred("run")
func run():
 var draft=Draft.new();draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty(),draft.playtest_problem())
 var built=draft.compile()
 var exit_lines={"wagon_road":"splashboard","chalk_road":"slate","drovers_cut":"mend the fold"}
 for exit_id in exit_lines:
  var game=Rules.new(built.content);game.chapter=15
  game.trials.flags.evacuation=true;game.death_door=true;game.permadeath=true
  game.deployed=["lyra","recruit_sable","ivo"];game.start_battle()
  var lyra=game.living("player")[0];var sable=game.living("player")[1];var ivo=game.living("player")[2]
  var first=game.Evac.points(game)[0];var gate=game.info().exits.filter(func(g):return g.id==exit_id)[0]
  var last=Vector2i(gate.position[0],gate.position[1]);assert(game.Evac.active(game) and game.mission_tiles().size()==exit_lines.size())
  assert(not game.Evac.depart(game,lyra))
  lyra.x=first.x;lyra.y=first.y;lyra.xp=49
  assert(game.Evac.depart(game,lyra) and lyra not in game.units and game.at(first)==null and game.result().is_empty())
  game.trials.flags.evacuation=false;assert(game.Evac.active(game))
  var save=game.save_data("battle").duplicate(true);var copy=Rules.new(built.content)
  assert(copy.restore_save(save)=="battle" and copy.evacuated.size()==1 and copy.living("player").size()==2)
  var corrupt=save.duplicate(true);corrupt.units[-1].escaped_via="missing";assert(Rules.new(built.content).restore_save(corrupt).is_empty())
  var caster=copy.units.filter(func(u):return u.id==ivo.id)[0];var knight=copy.units.filter(func(u):return u.id==sable.id)[0]
  knight.x=last.x;knight.y=last.y;caster.x=last.x-1;caster.y=last.y;caster.hp=0;copy.DeathDoor.fall(copy,caster)
  assert(copy.Evac.last_patient(copy,knight) and not copy.Evac.depart(copy,knight))
  assert(copy.DeathDoor.rescue(copy,knight,caster))
  copy.next_player_turn();assert(copy.Evac.depart(copy,knight) and copy.evacuated.size()==3 and copy.result()=="victory")
  var resumed=Rules.new(built.content);assert(resumed.restore_save(copy.save_data("battle").duplicate(true))=="battle" and resumed.result()=="victory")
  resumed.finish_chapter();assert(resumed.chapter==16 and resumed.evacuated.is_empty() and resumed.roster[0].xp==49)
  assert(resumed.roster.all(func(member):return not member.get("fallen",false)))
  var line=Draft.Outcomes.lines(built.story,16,"opening",resumed.story_seen)[-1].text
  assert(line.contains(exit_lines[exit_id]))
 var staged=Rules.new(built.content)
 assert(Debug.start(staged,"bent_drovers_cut",Rules.DEFAULT_COMBAT_SEED) and staged.valid_save(staged.save_data("battle")))
 assert(staged.board_size()==Vector2i(35,20) and staged.evacuated.size()==2 and staged.living("player").size()==1)
 assert(staged.Evac.points(staged).has(Vector2i(34,5)))
 var sable=staged.living("player")[0];var ivo=staged.at(Vector2i(5,18))
 assert(staged.DeathDoor.rescue(staged,sable,ivo))
 staged.begin_enemy_phase();staged.next_player_turn()
 assert(staged.move_unit(sable,Vector2i(6,19)) and staged.Evac.depart(staged,sable))
 assert(staged.result()=="victory" and staged.evacuated.size()==4 and staged.Evac.token(15,"drovers_cut") in staged.story_seen)
 var app=load("res://main.tscn").instantiate();app.settings_path="";root.add_child(app);await process_frame
 app.game=staged;app.show_battle_result("victory")
 var labels=app.ui.find_children("*","Label",true,false)
 assert(labels.any(func(label):return "4 evacuated" in label.text))
 assert(labels.any(func(label):return "Ivo" in label.text and "Carried to safety" in label.text))
 await preload("helpers/game_shutdown.gd").dispose(app)
 var bad=draft.data.chapters[15].level.exits[0];bad.position=[3,3];assert(not draft.battle_problem(draft.data.chapters[15].level).is_empty())
 print("PASS: three escape routes, last survivor rescue, allegiance and experience after leaving, locked objectives, no repeated departures, saved withdrawals and different next-chapter scenes")
 quit()
