extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")

func _initialize():call_deferred("run")

func candidate(game):
 return game.living("enemy").filter(func(unit):return unit.has("parley_id"))[0]

func setup(content,chapter):
 var game=Rules.new(content)
 game.chapter=chapter;game.trials.flags.field_talks=true
 game.deployed=["lyra","recruit_tem"] if chapter==20 else ["lyra","recruit_sable"]
 game.start_battle()
 return game

func stand_beside(game,actor,other):
 for offset in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
  var tile=game.pos(other)+offset
  if game.terrain(tile) not in ["#","~"] and game.at(tile)==null:
   actor.x=tile.x;actor.y=tile.y;return
 assert(false,"No adjacent tile")

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 assert(draft.playtest_problem().is_empty(),draft.playtest_problem())
 var compiled=draft.compile();var content=compiled.content
 var game=setup(content,20);var foe=candidate(game)
 var tem=game.living("player").filter(func(unit):return unit.id=="recruit_tem")[0]
 assert(foe.name=="Arden" and foe.team=="enemy" and game.Parley.Art.identity(foe)=="recruit_arden")
 var ally=game.living("player")[0];stand_beside(game,ally,foe)
 assert(not game.Parley.can_talk(game,ally,foe))
 stand_beside(game,tem,foe)
 foe.hp=ceili(foe.max_hp*.37)
 var ratio=float(foe.hp)/foe.max_hp
 var before=game.save_data("battle").duplicate(true)
 var fresh=Rules.new(content);assert(fresh.restore_save(before)=="battle")
 assert(candidate(fresh).parley_id=="recruit_arden")
 var broken=before.duplicate(true)
 broken.units.filter(func(unit):return unit.has("parley_id"))[0].parley_id="recruit_jory"
 assert(Rules.new(content).restore_save(broken).is_empty())
 game.trials.flags.field_talks=false
 var recruit=game.Parley.recruit(game,tem,foe)
 assert(recruit.id=="recruit_arden" and recruit.hp==ceili(recruit.max_hp*ratio) and recruit.acted and tem.acted)
 assert(game.pos(recruit)==game.pos(foe) and recruit.id in game.trials.volunteers and game.Parley.recruit(game,tem,foe).is_empty())
 assert(Draft.Outcomes.lines(compiled.story,22,"opening",game.story_seen)[-1].text.contains("His mother"))
 fresh=Rules.new(content);assert(fresh.restore_save(game.save_data("battle").duplicate(true))=="battle")
 fresh.next_player_turn();assert(fresh.living("player").filter(func(unit):return unit.id==recruit.id and not unit.acted).size()==1)
 fresh.trials.flags.field_talks=true;fresh.start_battle();assert(fresh.living("enemy").all(func(unit):return not unit.has("parley_id")))
 game=setup(content,14)
 var wave=game.enemy_waves.filter(func(w):return w.unit.has("parley_id"))[0]
 assert(wave.unit.parley_id=="recruit_jory" and wave.turn==3)
 fresh=Rules.new(content);assert(fresh.restore_save(game.save_data("battle").duplicate(true))=="battle")
 fresh.turn=3;fresh.begin_enemy_phase();assert(candidate(fresh).name=="Jory")
 for permanent in [false,true]:
  game=setup(content,20);game.permadeath=permanent;game.action_saves=true;foe=candidate(game)
  assert((game.forecast_fall(foe)==&"permanent")==permanent)
  foe.hp=0;game.commit_casualties()
  var record=game.roster.filter(func(unit):return unit.id=="recruit_arden")[0]
  assert(record.get("fallen",false)==permanent and game.trials.credits==0)
  game.start_battle()
  assert(game.living("enemy").any(func(unit):return unit.has("parley_id"))!=permanent)
 print("PASS: named battlefield recruitment, class art, delayed arrivals, saved health and allegiance, story consequences and permanent pre-enlistment casualties")
 quit()
