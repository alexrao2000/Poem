extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Tactics=preload("res://scripts/tactics.gd")
const ActionRange=preload("res://scripts/action_range.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
func _initialize():call_deferred("run")
func run():
 var draft=Draft.new();draft.load_roads_between_template();var content=draft.compile().content
 var game=Rules.new(content);game.chapter=16;game.deployed=["lyra","ivo","esme","galen"];game.trials.flags.status_staves=true;game.trials.flags.durability=true;game.start_battle()
 var staff=game.living("player").filter(func(u):return u.id=="ivo")[0]
 var aide=game.living("player").filter(func(u):return u.id=="esme")[0]
 var foe=game.living("enemy").filter(func(u):return u.weapon in ["magic","staff"])[0]
 var lead=game.living("player")[0]
 staff.item="beacon_staff";game.normalize_equipment(staff);staff.x=4;staff.y=4;foe.x=6;foe.y=4;aide.x=3;aide.y=4;lead.x=5;lead.y=4
 var before=game.Wear.remaining(game,staff,game.item_for(staff))
 assert(game.StaffArts.name_for(game,staff)=="Silence" and game.StaffArts.invoke(game,staff,foe,game.pos(foe)))
 assert(game.Wear.remaining(game,staff,game.item_for(staff))==before-1 and game.Conditions.muted(game,foe))
 assert(not game.can_attack(foe,lead) and ActionRange.tiles(game,foe,{game.pos(foe):0}).is_empty())
 var checkpoint=game.save_data("battle").duplicate(true);assert(game.valid_save(checkpoint))
 var copy=Rules.new(content);assert(copy.restore_save(checkpoint)=="battle")
 game.begin_enemy_phase();assert(game.Conditions.muted(game,foe));game.next_player_turn();assert(not game.Conditions.muted(game,foe))
 staff.item="vigil_staff";game.normalize_equipment(staff)
 assert(game.StaffArts.invoke(game,staff,foe,game.pos(foe)) and game.movement_allowance(foe)==0)
 assert(game.reachable(foe,null,25).size()==1)
 game.begin_enemy_phase();game.next_player_turn();assert(game.movement_allowance(foe)>0)
 var enemy_cleric=game.living("enemy").filter(func(u):return u.job=="Warden")[0]
 enemy_cleric.item="beacon_staff";game.normalize_equipment(enemy_cleric);enemy_cleric.x=4;enemy_cleric.y=5
 game.begin_enemy_phase()
 for unit in game.units:unit.hp=unit.max_hp
 var plan=Tactics.new().plan_healer(game,enemy_cleric,[game.pos(enemy_cleric)],[staff])
 assert(plan.action=="invoke" and plan.art=="Silence" and plan.target==staff.id)
 Tactics.new().apply_plan(game,enemy_cleric,plan);game.next_player_turn()
 assert(game.Conditions.muted(game,staff) and not game.can_heal(staff,lead))
 aide.item="mend_staff";game.normalize_equipment(aide);staff.frozen=true
 assert(game.StaffArts.name_for(game,aide)=="Restore" and game.StaffArts.invoke(game,aide,staff,game.pos(staff)))
 assert(not staff.has("frozen") and not staff.has("silenced") and game.StaffArts.name_for(game,staff)=="Freeze")
 await verify_sleep()
 print("PASS: Silence, Freeze and Sleep on both sides, counter and action denial, status cues, finite charges, Restore and compatible Warm Granary battle saves")
 quit()

func verify_sleep():
 var app=load("res://main.tscn").instantiate()
 app.settings_path="";app.save_path="/private/tmp/poem-vesper-%d.json"%Time.get_ticks_usec();root.add_child(app)
 await process_frame
 var game=app.game
 assert(Debug.start(game,"vesper",42))
 var caster=game.units.filter(func(unit):return unit.id=="ivo")[0]
 var leader=game.units.filter(func(unit):return unit.id=="lyra")[0]
 var foe=game.units.filter(func(unit):return unit.id=="enemy_6")[0]
 assert(game.item_for(caster).id=="vesper_staff" and game.forecast(leader,foe).counter)
 assert(game.distance(caster,foe)==2 and foe in game.StaffArts.candidates(game,caster))
 var wear=game.Wear.remaining(game,caster,game.item_for(caster))
 var hp=int(foe.hp)
 var rng=game.rng.state
 app.make_map()
 app.selected=caster
 app.show_staff_arts()
 var button=app.ui.find_children("*","Button",true,false).filter(func(item):return item.text=="Sleep "+foe.name)[0]
 button.pressed.emit()
 var deadline=Time.get_ticks_msec()+10000
 while app.busy and Time.get_ticks_msec()<deadline:await process_frame
 assert(not app.busy and game.Conditions.has(game,foe,"asleep"))
 assert(app.unit_nodes[foe.id].get_node("StaffCondition").text.contains("SLEEP"))
 assert(foe.hp==hp and game.rng.state==rng and game.Wear.remaining(game,caster,game.item_for(caster))==wear-1)
 assert(not game.forecast(leader,foe).counter and game.reachable(foe,null,25)=={game.pos(foe):0})
 assert(ActionRange.tiles(game,foe,game.reachable(foe)).is_empty() and Tactics.new().threatened_tiles(game,foe).is_empty())
 var copy=Rules.new()
 assert(copy.load_game(app.save_path)=="battle")
 var sleeper=copy.units.filter(func(unit):return unit.id==foe.id)[0]
 assert(copy.Conditions.has(copy,sleeper,"asleep"))
 copy.begin_enemy_phase()
 assert(not copy.can_act(sleeper) and Tactics.new().plan(copy,sleeper).action=="wait")
 assert(not copy.move_unit(sleeper,copy.pos(sleeper)+Vector2i.RIGHT))
 copy.next_player_turn()
 assert(not sleeper.has("asleep") and not Tactics.new().threatened_tiles(copy,sleeper).is_empty())

 var chronicle=app.roads_between_campaign()
 var granary=Rules.new(chronicle.content)
 granary.chapter=16
 granary.deployed=["lyra","ivo"];granary.trials.flags.status_staves=true;granary.start_battle()
 var surgeon=granary.living("enemy").filter(func(unit):return unit.name=="Granary surgeon")[0]
 var scout=granary.living("player")[0]
 var warden=granary.living("player")[1]
 assert(surgeon.item=="vesper_staff" and granary.StaffArts.name_for(granary,surgeon)=="Sleep")
 scout.x=12;scout.y=3;warden.x=13;warden.y=3
 granary.begin_enemy_phase()
 var planner=Tactics.new()
 var plan=planner.plan_healer(granary,surgeon,[granary.pos(surgeon)],[scout])
 assert(plan.action=="invoke" and plan.art=="Sleep" and plan.target==scout.id)
 planner.apply_plan(granary,surgeon,plan)
 granary.next_player_turn()
 assert(granary.Conditions.has(granary,scout,"asleep") and not granary.can_act(scout))
 warden.item="mend_staff";granary.normalize_equipment(warden)
 assert(granary.StaffArts.invoke(granary,warden,scout,granary.pos(scout)) and granary.can_act(scout))
 var before=granary.save_data("battle").duplicate(true)
 before.campaign_id="5a6e3f7fee450bc3852435f8421bce14ba48882e48bd49e1f93d3c58e15d5fad"
 for entry in before.units:
  if entry.id==surgeon.id:entry.item="beacon_staff"
 var restored=Rules.new(chronicle.content)
 assert(restored.restore_save(before)=="battle")
 assert(restored.living("enemy").any(func(unit):return unit.name=="Granary surgeon" and unit.item=="beacon_staff"))
 # A surrender at the old layout could have put the Beacon staff in transit.
 granary.trials.flags.surrender=true;granary.trials.flags.convoy=true
 surgeon.item="beacon_staff";surgeon.hp=1
 warden.x=13;warden.y=4
 assert(granary.Surrender.accept(granary,scout,surgeon,granary.Surrender.ARMS))
 var captured=granary.save_data("battle").duplicate(true)
 captured.campaign_id=before.campaign_id
 assert(restored.restore_save(captured)=="battle" and restored.surrenders[surgeon.id].kit.id=="beacon_staff")
 assert(restored.valid_save(restored.save_data("battle")),"Older impounded equipment remains valid after the save upgrades")
 await Shutdown.dispose(app)
