extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
func _initialize():call_deferred("run")
func run():
 var draft=Draft.new();draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty(),draft.playtest_problem())
 var built=draft.compile()
 for exit_id in ["wagon_road","chalk_road"]:
  var game=Rules.new(built.content);game.chapter=15
  game.trials.flags.evacuation=true;game.death_door=true;game.permadeath=true
  game.deployed=["lyra","recruit_sable","ivo"];game.start_battle()
  var lyra=game.living("player")[0];var sable=game.living("player")[1];var ivo=game.living("player")[2]
  var first=game.Evac.points(game)[0];var gate=game.info().exits.filter(func(g):return g.id==exit_id)[0]
  var last=Vector2i(gate.position[0],gate.position[1]);assert(game.Evac.active(game) and game.mission_tiles().size()==2)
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
  assert(line.contains("slate") if exit_id=="chalk_road" else line.contains("splashboard"))
 var bad=draft.data.chapters[15].level.exits[0];bad.position=[3,3];assert(not draft.battle_problem(draft.data.chapters[15].level).is_empty())
 print("PASS: both escape routes, last survivor rescue, allegiance and experience after leaving, locked objectives, no repeated departures, saved withdrawals and different next-chapter scenes")
 quit()
