extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Drills=preload("res://scripts/debug_experiments.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
const Imported=preload("res://scripts/imported_fighter.gd")
func _initialize():call_deferred("run")
func member(game,id):
 return game.units.filter(func(unit):return unit.id==id)[0]
func run():
 var game=Rules.new();assert(Drills.start(game,"three_staves",21))
 var ivo=member(game,"ivo");var esme=member(game,"esme");var galen=member(game,"galen")
 var scout=member(game,"sera");var knight=member(game,"oren");var leader=member(game,"lyra")
 var range_tiles=game.StaffArts.destinations(game,ivo,scout)
 assert(not range_tiles.is_empty() and game.StaffArts.name_for(game,ivo)=="Recall")
 assert(not game.StaffArts.invoke(game,ivo,scout,game.pos(ivo)) and not ivo.acted)
 var wear=game.Wear.remaining(game,ivo,game.item_for(ivo))
 assert(game.StaffArts.invoke(game,ivo,scout,range_tiles[0]) and game.distance(ivo,scout)==1 and not scout.acted)
 assert(game.Wear.remaining(game,ivo,game.item_for(ivo))==wear-1)
 var base_res=game.combat_defense(leader,true);var base_def=game.combat_defense(leader,false)
 assert(game.StaffArts.invoke(game,esme,leader,game.pos(leader)) and game.combat_defense(leader,true)==base_res+5 and game.combat_defense(leader,false)==base_def)
 var cells=game.StaffArts.destinations(game,galen,knight)
 var farthest=cells.filter(func(tile):return absi(tile.x-galen.x)+absi(tile.y-galen.y)==4)
 assert(not farthest.is_empty() and game.StaffArts.invoke(game,galen,knight,farthest[0]) and not knight.acted)
 var saved=game.save_data("battle").duplicate(true)
 var restored=Rules.new();assert(restored.restore_save(saved)=="battle" and restored.pos(member(restored,"oren"))==farthest[0])
 assert(restored.combat_defense(member(restored,"lyra"),true)==base_res+5)
 restored.begin_enemy_phase();restored.next_player_turn()
 assert(restored.combat_defense(member(restored,"lyra"),true)==base_res and not member(restored,"lyra").has("warded"))
 game.trials.flags.staff_arts=false;ivo.acted=false
 assert(game.StaffArts.destinations(game,ivo,scout).is_empty())
 scout.hp-=3;assert(game.can_heal(ivo,scout))
 await verify_group_staff()
 print("PASS: Recall and Warp preserve the recipient’s action, Ward protects against magic for one enemy phase, staff wear saves exactly and the original healing remains usable")
 quit()

func verify_group_staff():
 var app=load("res://main.tscn").instantiate();app.settings_path=""
 app.save_path="/private/tmp/poem-group-staff-%d.json"%Time.get_ticks_usec()
 root.add_child(app);await process_frame
 var canon=app.roads_between_campaign()
 var game=Rules.new(canon.content);app.game=game;app.story=canon.story
 assert(Drills.start(game,"commons_staff",73))
 var caster=member(game,"ivo");var lyra=member(game,"lyra");var oren=member(game,"oren");var sera=member(game,"sera")
 assert(caster.item==game.GroupStaff.ITEM and caster.weapon_uses[caster.item]==2)
 assert(game.StaffArts.name_for(game,caster)==game.GroupStaff.ART and game.can_heal(caster,lyra))
 var rows=game.GroupStaff.forecast(game,caster)
 assert(rows.size()==2 and rows[0].unit==lyra and rows[0].after-rows[0].before==5 and rows[1].unit==oren and rows[1].after==oren.max_hp)
 var remote_hp=sera.hp;sera.y=8
 assert(game.GroupStaff.forecast(game,caster).size()==3)
 sera.carried_by="lyra";assert(game.GroupStaff.forecast(game,caster).size()==2);sera.erase("carried_by")
 sera.hp=0;assert(game.GroupStaff.forecast(game,caster).size()==2);sera.hp=remote_hp;sera.y=9
 caster.weapon_uses[caster.item]=1
 assert(game.GroupStaff.cast(game,caster).is_empty() and game.can_heal(caster,lyra) and not caster.acted)
 caster.weapon_uses[caster.item]=2
 game.trials.flags.staff_arts=false
 assert(game.GroupStaff.forecast(game,caster).is_empty() and game.can_heal(caster,lyra))
 game.trials.flags.staff_arts=true
 app.preferences.values.auto_end=false;app.make_map();app.show_battle()
 var visual=app.make_fighter(caster,Vector3(35,0,0))
 assert(visual is Imported and visual.model.get_meta("company_art","")=="ivo")
 visual.queue_free()
 var rng=game.rng.state;var xp=caster.xp
 app.click_tile(game.pos(caster));app.side.find_child("OpenGroupStaff",true,false).pressed.emit();await process_frame
 var cast=app.ui.find_child("ConfirmGroupStaff",true,false)
 assert(app.screen=="staff_arts" and cast!=null and not cast.disabled)
 cast.pressed.emit()
 var restored=Rules.new(canon.content)
 assert(restored.load_game(app.save_path)=="battle" and member(restored,"ivo").acted)
 assert(member(restored,"ivo").weapon_uses[caster.item]==0 and member(restored,"lyra").hp==rows[0].after and member(restored,"oren").hp==rows[1].after)
 assert(game.rng.state==rng and caster.xp==xp+30 and sera.hp==remote_hp)
 var maximum=0;var timeout=Time.get_ticks_msec()+5000
 while app.busy and Time.get_ticks_msec()<timeout:
  await process_frame
  maximum=maxi(maximum,app.ui.find_children("TerrainRecoveryCue*","Label",true,false).size())
  if is_instance_valid(app.reward_panel):app.reward_panel.request_continue()
 assert(not app.busy and maximum==2 and not app.stage.visible)
 await Shutdown.dispose(app)
 print("PASS: Gather light previews eligible standing allies, clips health gains, spends two uses and one action, saves before the shared map cue, and keeps the revised Warden rig")
