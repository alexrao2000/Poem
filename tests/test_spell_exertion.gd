extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Forecast=preload("res://scripts/battle_forecast.gd")
const ActionRange=preload("res://scripts/action_range.gd")
const Tactics=preload("res://scripts/tactics.gd")
const Settings=preload("res://scripts/campaign_settings.gd")
const Draft=preload("res://scripts/campaign_draft.gd")

func _initialize():call_deferred("run")

func setup():
 var game=Rules.new()
 assert(Debug.start(game,"spell_exertion",Rules.DEFAULT_COMBAT_SEED))
 assert(game.valid_save(game.save_data("battle")))
 return game

func fighter(game,id: String) -> Dictionary:
 return game.units.filter(func(unit):return unit.id==id)[0]

func run():
 var game=setup()
 var tarin=fighter(game,"tarin")
 var mage=fighter(game,"enemy_4")
 var healer=fighter(game,"ivo")
 assert(tarin.hp==6 and mage.item=="gale" and game.distance(tarin,mage)==1)
 var initial=game.save_data("battle").duplicate(true)
 var rng=game.rng.state
 var form=game.forecast(tarin,mage)
 var response=game.forecast(mage,tarin)
 assert(form.cast_cost==3 and form.hit_count==1 and form.counter)
 assert(response.cast_cost==1 and response.hit_count==1)
 assert(game.attack_speed(tarin)-game.attack_speed(mage)>=4)

 var host=Control.new();root.add_child(host)
 var card=Forecast.new();card.configure(host,game,tarin,mage,[null,null])
 for viewport_size in [Vector2(720,640),Vector2(960,720),Vector2(1440,900)]:
  host.size=viewport_size
  await process_frame
  for record in card.records:
   var note=record.cast_note
   assert(note.visible and note.text in ["−3 HP / cast","−1 HP / cast"])
   assert(Rect2(Vector2.ZERO,record.card.size).encloses(note.get_rect()))
   assert(not note.get_rect().intersects(record.meter.get_rect()))
   assert(note.get_theme_font("font").get_string_size(note.text,HORIZONTAL_ALIGNMENT_LEFT,-1,note.get_theme_font_size("font_size")).x<=note.size.x)
 assert(card.strike_order.order==[tarin.id,mage.id])
 host.free()
 assert(game.rng.state==rng and game.save_data("battle")==initial)
 assert(game.casting_cost(game.item_for(healer))==0 and game.can_heal(healer,tarin))
 var events=game.combat(tarin,mage)
 assert(events.size()==2 and events[0].cast_hp==3 and events[0].attacker_hp==3)
 assert(events[1].cast_cost==1 and events[1].cast_hp==mage.hp)
 assert(tarin.hp==3-events[1].damage and tarin.acted)
 var persist=Rules.new()
 assert(persist.import_code(game.export_code("battle"))=="battle")
 assert(persist.trials.flags.spell_exertion and fighter(persist,"tarin").hp==tarin.hp)
 assert(not persist.can_attack(fighter(persist,"tarin"),fighter(persist,"enemy_4")))
 assert(persist.rng.state==game.rng.state)

 assert(game.restore_save(initial)=="battle")
 tarin=fighter(game,"tarin");mage=fighter(game,"enemy_4");healer=fighter(game,"ivo")
 assert(game.heal(healer,tarin))
 assert(game.forecast(tarin,mage).hit_count==2)
 assert(game.combat(tarin,mage).filter(func(event):return event.actor==tarin.id).size()==2)

 initial.trials.flags.erase("spell_exertion")
 assert(game.restore_save(initial)=="battle" and not game.trials.flags.spell_exertion)
 tarin=fighter(game,"tarin");mage=fighter(game,"enemy_4")
 assert(game.forecast(tarin,mage).hit_count==2 and not game.forecast(tarin,mage).has("cast_cost"))
 initial.trials.flags.spell_exertion="true"
 assert(not game.valid_save(initial))

 affordability()
 constraints()
 authoring()
 mothlight_recovery()
 print("PASS: per-release spell prices, forecast layouts, both armies, healing, actual and prevented counters, support, durability, combat arts, wall strikes, threat overlays, campaign switches, portable saves and unchanged RNG on rejected casts")
 quit()

func mothlight_recovery():
 var game=setup()
 var tarin=fighter(game,"tarin");var mage=fighter(game,"enemy_4")
 tarin.item="mothlight";game.normalize_equipment(tarin)
 tarin.speed=45;tarin.pow=35
 game.trials.flags.durability=true
 mage.hp=9
 var forecast=game.forecast(tarin,mage)
 assert(forecast.hit==100 and forecast.drain==4 and game.casting_cost(game.item_for(tarin))==2)
 var event=game.combat(tarin,mage)[0]
 assert(event.cast_hp==4 and event.drain==4 and event.damage==9 and event.attacker_hp==8 and tarin.hp==8)
 assert(game.Wear.remaining(game,tarin,game.item_for(tarin))==7)
 var restored=Rules.new()
 assert(restored.import_code(game.export_code("battle"))=="battle" and fighter(restored,"tarin").hp==8)

 game=setup();tarin=fighter(game,"tarin");mage=fighter(game,"enemy_4")
 tarin.item="mothlight";game.normalize_equipment(tarin)
 tarin.hp=2
 var rng=game.rng.state
 assert(game.combat(tarin,mage).is_empty() and game.rng.state==rng)
 tarin.hp=10
 var miss=game.strike(tarin,mage,{"hit":0,"crit":0,"damage":20})
 assert(not miss.hit and not miss.has("drain") and tarin.hp==8)
 game.trials.flags.spell_exertion=false
 tarin.hp=tarin.max_hp-1
 var hit=game.strike(tarin,mage,{"hit":100,"crit":0,"damage":8})
 assert(hit.drain==1 and tarin.hp==tarin.max_hp)

 game=setup();tarin=fighter(game,"tarin");mage=fighter(game,"enemy_4")
 tarin.hp=tarin.max_hp;tarin.speed=35;tarin.resistance=0;mage.resistance=99
 mage.item="mothlight";game.normalize_equipment(mage);mage.hp=8;mage.pow=22
 game.rng.seed=3
 var response=game.combat(tarin,mage).filter(func(hit_event):return hit_event.actor==mage.id)
 assert(response.size()==1 and response[0].hit and response[0].drain>0 and mage.hp>response[0].cast_hp)
 var forecast_script=load("res://scripts/battle_forecast.gd")
 var order=forecast_script.OrderStrip.new()
 order.order.assign(["caster","guard","caster"])
 var caster={"id":"caster","hp":12,"max_hp":38}
 var guard={"id":"guard","hp":52,"max_hp":52}
 assert(order.ordinary_hit_fall(caster,guard,{"damage":14,"cast_cost":2,"drain":7},{"damage":13}).is_empty())
 order.free()
 print("PASS: Mothlight recovers half of actual damage after paying for the spell, caps recovery at missing HP, allows a draining enemy counter and persists through transfer")

func affordability():
 var game=setup()
 var tarin=fighter(game,"tarin");var mage=fighter(game,"enemy_4")
 var planner=Tactics.new()
 tarin.hp=3
 var rng=game.rng.state
 assert(not game.can_attack(tarin,mage) and game.combat(tarin,mage).is_empty())
 assert(game.strike(tarin,mage).is_empty() and game.rng.state==rng and not tarin.acted)
 assert(ActionRange.tiles(game,tarin,{game.pos(tarin):0}).is_empty())
 Settings.set_enabled(game,"spell_exertion",false)
 assert(game.can_attack(tarin,mage) and not ActionRange.tiles(game,tarin,{game.pos(tarin):0}).is_empty())
 Settings.set_enabled(game,"spell_exertion",true)
 tarin.hp=7
 var miss=game.strike(tarin,mage,{"hit":0,"crit":0,"damage":32})
 assert(not miss.hit and miss.damage==0 and miss.cast_hp==4 and tarin.hp==4)

 var game2=setup()
 var initiator=fighter(game2,"tarin");var defender=fighter(game2,"enemy_4")
 defender.hp=2;defender.resistance=99
 game2.trials.flags.single_roll_hits=true
 initiator.speed=35
 assert(game2.forecast(initiator,defender).hit==100 and game2.forecast(initiator,defender).counter)
 var exchange=game2.combat(initiator,defender)
 assert(exchange.size()==1 and defender.hp==1 and exchange[0].damage==1)
 game2.begin_enemy_phase()
 assert(not game2.can_attack(defender,initiator) and planner.threatened_tiles(game2,defender).is_empty())
 assert(planner.plan(game2,defender).action!="attack")

func constraints():
 var game=setup()
 var tarin=fighter(game,"tarin");var mage=fighter(game,"enemy_4")
 game.trials.flags.combat_arts=true
 tarin.hp=7
 assert(not game.CombatArts.ready(game,tarin) and game.combat(tarin,mage,true).is_empty())
 tarin.hp=8
 assert(game.CombatArts.ready(game,tarin))
 var cast=game.combat(tarin,mage,true)[0]
 assert(cast.art_cost==4 and cast.cast_cost==3 and cast.cast_hp==1)

 game=setup();tarin=fighter(game,"tarin");mage=fighter(game,"enemy_4")
 game.trials.flags.support_strikes=true
 var lyra=fighter(game,"lyra");var oren=fighter(game,"oren")
 oren.x=8;oren.y=7;lyra.x=7;lyra.y=5
 assert(game.distance(oren,tarin)==1)
 mage.x=9;mage.y=7;mage.hp=mage.max_hp;mage.defense=99;mage.resistance=0
 tarin.hp=3
 assert(not game.forecast(oren,mage).has("support"))
 tarin.hp=4
 assert(game.forecast(oren,mage).support.id==tarin.id)
 var assist=game.combat(oren,mage).filter(func(event):return event.get("support_strike",false))[0]
 assert(assist.cast_cost==3 and tarin.hp==1 and tarin.assisted_strike)

 game=setup();tarin=fighter(game,"tarin");mage=fighter(game,"enemy_4")
 game.trials.flags.durability=true
 tarin.hp=22;tarin.weapon_uses={"thunder":1}
 assert(game.forecast(tarin,mage).hit_count==1)
 game.combat(tarin,mage)
 assert(game.Wear.remaining(game,tarin,game.item_for(tarin))==0)

 var draft=Draft.new();draft.load_roads_between_template()
 game=Rules.new(draft.compile().content)
 game.chapter=18;game.deployed=["lyra","ivo","tarin"]
 game.start_battle();tarin=fighter(game,"tarin")
 game.trials.flags.spell_exertion=true;game.trials.flags.barriers=true
 var wall=game.Barriers.closed(game)[0];var tile=game.Barriers.point(wall)
 tarin.x=tile.x-1;tarin.y=tile.y
 tarin.hp=2
 assert(game.Barriers.strike(game,tarin,wall.id).is_empty() and not tarin.acted)
 tarin.hp=3
 assert(game.Barriers.strike(game,tarin,wall.id).left==1 and tarin.hp==1 and tarin.acted)

func authoring():
 var draft=Draft.new();draft.load_roads_between_template()
 var baseline=draft.compile()
 assert(not baseline.settings.get("spell_exertion",false))
 draft.data.settings.spell_exertion=true
 var reopened=Draft.new()
 assert(reopened.decode(draft.encode()).is_empty())
 assert(reopened.playtest_problem().is_empty())
 var authored=reopened.compile()
 assert(authored.settings.spell_exertion and authored.content.authoring_signature!=baseline.content.authoring_signature)
