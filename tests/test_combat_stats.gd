extends SceneTree
const Shutdown=preload("helpers/game_shutdown.gd")
const HUD=preload("res://scripts/combat_hud.gd")
var expected_snapshot={}
var saw_snapshot=false
const Rules=preload("res://scripts/rules.gd")
func _initialize():call_deferred("run")
func run():
 verify_weapon_accuracy()
 verify_battle_rhythm()
 verify_elemental_matchups()
 var g=Rules.new();g.chapter=5;g.start_battle()
 var knight=g.units[1];var mage=g.living("enemy").filter(func(u):return u.weapon=="magic")[0]
 mage.x=knight.x+1;mage.y=knight.y;knight.defense=50;knight.resistance=2
 var damage=g.forecast(mage,knight).damage
 knight.defense=1;assert(g.forecast(mage,knight).damage==damage,"Magic ignores physical defense")
 knight.resistance+=4;assert(g.forecast(mage,knight).damage==damage-4,"Magic respects resistance")
 var blade=g.units[0];blade.x=knight.x+1;blade.y=knight.y
 var physical=g.forecast(blade,knight).damage;knight.resistance+=30
 assert(g.forecast(blade,knight).damage==physical,"Physical strikes ignore resistance")
 blade.item="estoc";g.normalize_equipment(blade)
 assert(g.effectiveness(blade,knight)==3 and g.forecast(blade,knight).effective)
 var heavy=g.forecast(blade,knight).damage
 knight.job="Rider";assert(g.effectiveness(blade,knight)==1 and g.forecast(blade,knight).damage==heavy-6,"Only weapon might is tripled, not total power")
 blade.item="iron_sword";assert(not g.forecast(blade,knight).effective)
 var lance=g.roster[1];assert(g.equip(lance,"riders_bane"));assert(g.effectiveness(lance,knight)==3)
 knight.job="Knight";assert(g.effectiveness(lance,knight)==1)
 var axe=g.roster.filter(func(u):return u.weapon=="axe")[0];assert(g.equip(axe,"war_hammer") and g.effectiveness(axe,knight)==3)
 var before=g.resistance_for(blade);blade.level=1;blade.xp=90;g.award_xp(blade,30)
 assert(blade.resistance==before+1,"Even-level growth grants resistance")
 g.new_campaign();var data=g.save_data("camp").duplicate(true)
 for unit in data.roster:unit.erase("resistance")
 assert(g.restore_save(data)=="camp" and g.roster[1].resistance==1,"Older saves receive class-appropriate resistance")
 g.roster[0].level=10;assert(g.promote(g.roster[0],"standard_bearer"))
 var promoted=g.roster[0].resistance;data=g.save_data("camp").duplicate(true);data.roster[0].erase("resistance")
 assert(g.restore_save(data)=="camp" and g.roster[0].resistance==8,"Migration includes level growth and promotion resistance")
 data=g.save_data("camp").duplicate(true);data.roster[0].resistance="bad";assert(not g.valid_save(data))
 data.roster[0].resistance=-1;assert(not g.valid_save(data))
 var app=load("res://main.tscn").instantiate();app.settings_path="";app.save_path="/private/tmp/poem-stats-ui.json";root.add_child(app);await process_frame
 app.game.start_battle();app.make_map();app.show_battle();app.selected=app.game.units[0];app.target=app.game.living("enemy")[0]
 app.update_side();await process_frame;await process_frame
 for control in app.side.get_children():assert(control.get_global_rect().end.y<=app.ui.size.y,"Resistance and effectiveness forecast fit viewport")
 await verify_exchange_snapshot(app)
 app.show_equipment(app.game.roster[0]);await process_frame
 await Shutdown.dispose(app);await process_frame
 print("PASS: physical/magic defenses, weapon-might effectiveness, growth, old-save migration, pre-growth exchange snapshots, live arena stats and forecast bounds")
 quit()

func verify_weapon_accuracy():
 var game=Rules.new()
 game.start_battle()
 var lyra=game.units[0]
 var raider=game.living("enemy")[0]
 var count=PackedInt32Array()
 count.resize(100)
 for first in 100:
  for second in 100:count[(first+second)/2]+=1
 var at_or_below=0
 for hit in 101:
  assert(is_equal_approx(game.weapon_hit_probability(hit),at_or_below/10000.0))
  if hit<100:at_or_below+=count[hit]
 for single in [false,true]:
  game.trials.flags.single_roll_hits=single
  for hit in [0,35,50,80,99,100]:
   if single:assert(is_equal_approx(game.weapon_hit_probability(hit),hit/100.0))
   for seed in range(120,144):
    var reference=RandomNumberGenerator.new()
    reference.seed=seed
    game.rng.seed=seed
    var first=reference.randi_range(0,99)
    var rolled=first if single else (first+reference.randi_range(0,99))/2
    var landed=rolled<hit
    var critical=landed and reference.randi_range(0,99)<13
    var pair=[lyra,raider] if seed%2==0 else [raider,lyra]
    var event=game.strike(pair[0],pair[1],{"hit":hit,"crit":13,"damage":1})
    assert(event.hit==landed and event.crit==critical and game.rng.state==reference.state)
    var expected_damage=3 if critical else 1
    assert(event.damage==(expected_damage if landed else 0))
    pair[1].hp=pair[1].max_hp
 var saved=game.save_data("battle").duplicate(true)
 var restored=Rules.new()
 assert(restored.restore_save(saved)=="battle" and restored.trials.flags.single_roll_hits)
 assert(restored.rng.state==game.rng.state)
 saved.trials.flags.erase("single_roll_hits")
 assert(restored.restore_save(saved)=="battle" and not restored.trials.flags.single_roll_hits)
 saved.trials.flags.single_roll_hits="true"
 assert(not restored.valid_save(saved))
 print("PASS: exact hit probabilities at 101 thresholds, seeded weapon rolls for both armies, separate critical checks and older save defaults")

func verify_battle_rhythm():
 var game=Rules.new()
 game.start_battle()
 var ally=game.living("player")[0]
 var foe=game.living("enemy")[0]
 var seed_state=game.rng.state
 var deltas={}
 for turn in Rules.BATTLE_RHYTHM.size():
  game.turn=turn+1
  game.trials.flags.battle_rhythm=false
  var baseline=game.forecast(ally,foe)
  var baseline_counter=game.counter_forecast(ally,foe,baseline)
  game.trials.flags.battle_rhythm=true
  var hit=game.battle_rhythm(ally)-game.battle_rhythm(foe)
  var attack=game.forecast(ally,foe)
  var counter=game.counter_forecast(ally,foe,attack)
  assert(attack.hit==clampi(baseline.hit+hit,25,100) or baseline.hit in [25,100])
  assert(counter.hit==clampi(baseline_counter.hit-hit,25,100) or baseline_counter.hit in [25,100])
  assert(attack.get("rhythm_hit",0)==hit and counter.get("rhythm_hit",0)==-hit)
  assert(attack.damage==baseline.damage and attack.hit_count==baseline.hit_count)
  assert(game.battle_rhythm(ally)==game.battle_rhythm(ally,Rules.BATTLE_RHYTHM.size()))
  deltas[hit]=true
 assert(deltas.keys().any(func(value):return value>0) and deltas.keys().any(func(value):return value<0))
 assert(game.rng.state==seed_state)
 var saved=game.save_data("battle").duplicate(true)
 var restored=Rules.new()
 assert(restored.restore_save(saved)=="battle" and restored.trials.flags.battle_rhythm)
 assert(restored.battle_rhythm(ally)==game.battle_rhythm(ally))
 saved.trials.flags.erase("battle_rhythm")
 assert(restored.restore_save(saved)=="battle" and not restored.trials.flags.battle_rhythm)
 saved.trials.flags.battle_rhythm="true"
 assert(not restored.valid_save(saved))
 print("PASS: eight battle-rhythm turns affect both armies, save without rerolling, and default off for older saves")

func verify_elemental_matchups():
 var game=Rules.new()
 game.start_battle()
 var caster=game.living("player")[0].duplicate(true)
 var foe=game.living("enemy")[0].duplicate(true)
 for unit in [caster,foe]:
  unit.weapon="magic";unit.job="Arcanist";unit.pow=20;unit.resistance=2;unit.speed=7
  unit.x=8 if unit==caster else 9;unit.y=4
 var rng=game.rng.state
 game.trials.flags.weapon_break=true
 for pair in [["ember","gale"],["gale","thunder"],["thunder","ember"]]:
  caster.item=pair[0];foe.item=pair[1]
  game.trials.flags.elemental_triangle=false
  var baseline=game.forecast(caster,foe)
  var reply=game.counter_forecast(caster,foe,baseline)
  game.trials.flags.elemental_triangle=true
  var attack=game.forecast(caster,foe)
  var counter=game.counter_forecast(caster,foe,attack)
  assert(attack.elemental_matchup and attack.triangle==1 and attack.damage==baseline.damage+1)
  assert(counter.elemental_matchup and counter.triangle==-1 and counter.damage==reply.damage-1)
  assert(attack.hit==mini(100,baseline.hit+15) and counter.hit==reply.hit-15)
  assert(attack.counter and not attack.break_on_hit)
 caster.item="ember";foe.item="ember"
 assert(game.forecast(caster,foe).triangle==0)
 foe.item="mothlight"
 assert(game.forecast(caster,foe).triangle==0)
 foe.item="gale";foe.silenced=true;game.trials.flags.status_staves=true
 assert(game.forecast(caster,foe).triangle==0 and not game.forecast(caster,foe).counter)
 caster=game.living("player")[0].duplicate(true);caster.weapon="sword";caster.item="iron_sword"
 foe.weapon="axe";foe.item="iron_axe"
 assert(game.forecast(caster,foe).triangle==1 and game.forecast(caster,foe).break_on_hit)
 assert(game.rng.state==rng)
 var saved=game.save_data("battle").duplicate(true)
 var restored=Rules.new()
 assert(restored.restore_save(saved)=="battle" and restored.trials.flags.elemental_triangle)
 saved.trials.flags.erase("elemental_triangle")
 assert(restored.restore_save(saved)=="battle" and not restored.trials.flags.elemental_triangle)
 print("PASS: all three elemental edges apply to attacks and counters, neutral and silenced folios stay neutral, weapon break stays separate, and legacy saves default off")

func verify_exchange_snapshot(app):
 var a=app.game.units[0];var b=app.game.living("enemy")[0]
 a.x=8;a.y=4;b.x=9;b.y=4;a.xp=90;a.pow=35;a.speed=20;b.hp=1;b.defense=0;b.speed=0
 var before={a.id:app.game.forecast(a,b),b.id:app.game.forecast(b,a)}
 before[a.id].available=true;before[b.id].available=before[a.id].counter
 before[a.id].max_hp=a.max_hp;before[b.id].max_hp=b.max_hp
 var hp={a.id:a.hp,b.id:b.hp};var level=a.level
 var events=app.game.combat(a,b)
 assert(not events.is_empty() and a.level==level+1,"A real resolved exchange crosses a level-up before presentation")
 expected_snapshot=events[0].exchange_forecast.duplicate(true)
 assert(a.max_hp==before[a.id].max_hp+2,"Fixture also gains maximum health before the arena opens")
 assert(expected_snapshot==before and app.game.forecast(a,b).damage!=before[a.id].damage,"Arena statistics retain the actual pre-growth forecast instead of recomputing leveled stats")
 app.make_map();app.show_battle();app.busy=true;app.ui.child_entered_tree.connect(watch_snapshot)
 var saved=app.game.save_data("battle").duplicate(true);var rng=app.game.rng.state
 await app.cinematic(a,b,events,hp)
 assert(saw_snapshot and app.game.save_data("battle")==saved and app.game.rng.state==rng,"Showing captured odds does not resolve combat again or mutate campaign state")
 app.busy=false
 var g=Rules.new();g.start_battle();a=g.units[0];b=g.living("enemy")[0]
 a.weapon="bow";a.item="iron_bow";a.x=8;a.y=4;b.weapon="sword";b.item="iron_sword";b.x=10;b.y=4
 events=g.combat(a,b)
 assert(not events.is_empty() and not events[0].exchange_forecast[b.id].available,"Out-of-range defenders retain the unavailable-counter state even after result resolution")

func watch_snapshot(node):
 if not node is HUD:return
 await process_frame
 for id in expected_snapshot:
  var record=node.records[id]
  assert(record.meter.maximum==expected_snapshot[id].max_hp,"Arena HP maximum stays at the pre-growth value until the reward panel presents the gain")
  assert(record.stats.data==expected_snapshot[id] and record.stats.visible and not record.job.visible,"The real arena receives each side's immutable exchange snapshot")
  assert(record.stats.columns[0].value.text==str(expected_snapshot[id].damage)+("×2" if expected_snapshot[id].double else ""),"Live damage readout includes the pre-exchange follow-up")
 saw_snapshot=true
 node.get_parent().get_parent().get_parent().skip_combat=true
