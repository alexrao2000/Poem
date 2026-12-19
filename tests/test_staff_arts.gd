extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Drills=preload("res://scripts/debug_experiments.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
const Imported=preload("res://scripts/imported_fighter.gd")
const StaffSeals=preload("res://scripts/staff_seals.gd")
const StaffMotion=preload("res://scripts/charter_staff_motion.gd")
const Transfer=preload("res://scripts/map_staff_transfer.gd")
const Tactics=preload("res://scripts/tactics.gd")
const Impact=preload("res://scripts/combat_impact.gd")
const MapImpact=preload("res://scripts/map_impact.gd")
const CombatHeal=preload("res://scripts/combat_heal.gd")
func _initialize():call_deferred("run")
func member(game,id):
 return game.units.filter(func(unit):return unit.id==id)[0]
func observed_seal(app,art: String,tile: Vector2i) -> bool:
 var mark=StaffSeals.for_invocation(art)
 var point: Vector3=app.map_position(tile)+Vector3.UP*.08
 return app.pieces.find_children("RecoverySeal","MeshInstance3D",true,false).any(func(seal):
  return seal.mesh==mark and seal.global_position.is_equal_approx(point) and seal.material_override.albedo_color.a>0.1
 )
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
 verify_fog_warp()
 verify_patient_recall()
 await verify_charter_wards()
 await verify_group_staff()
 await verify_group_staff_cutaway()
 await verify_latch_staff()
 await verify_charter_latch()
 await verify_rivet_staff()
 await verify_lantern_staff()
 await verify_charter_lanterns()
 await verify_mirror_staff()
 await verify_charter_mirror()
 verify_briar_staff()
 await verify_briar_cast()
 await verify_tether_staff()
 await verify_charter_tether()
 await verify_ally_transfers()
 await verify_charter_transfers()
 print("PASS: Recall and Warp preserve the recipient’s action, Ward protects against magic for one enemy phase, staff wear saves exactly and the original healing remains usable")
 quit()

func verify_patient_recall():
 var draft=preload("res://scripts/campaign_draft.gd").new()
 draft.load_roads_between_template()
 var game=Rules.new(draft.compile().content);assert(Drills.start(game,"recall_patient",73))
 var ivo=member(game,"ivo");var sera=member(game,"sera");var lyra=member(game,"lyra")
 var landing=Vector2i(2,4)
 assert(game.DeathDoor.downed(sera) and sera.bleed_turns==1 and sera.hp==0)
 var original=game.save_data("battle").duplicate(true)
 assert(game.StaffArts.candidates(game,ivo).front()==sera)
 assert(landing in game.StaffArts.destinations(game,ivo,sera))
 assert(not game.StaffArts.invoke(game,ivo,sera,game.pos(lyra)) and not ivo.acted)
 sera.carried_by=member(game,"oren").id
 assert(sera not in game.StaffArts.candidates(game,ivo) and game.StaffArts.destinations(game,ivo,sera).is_empty())
 sera.erase("carried_by")
 sera.erase("downed");sera.erase("bleed_turns")
 assert(sera not in game.StaffArts.candidates(game,ivo) and game.StaffArts.destinations(game,ivo,sera).is_empty())
 assert(game.restore_save(original)=="battle")
 ivo=member(game,"ivo");sera=member(game,"sera")
 var wear=game.Wear.remaining(game,ivo,game.item_for(ivo))
 assert(game.StaffArts.invoke(game,ivo,sera,landing) and ivo.acted)
 assert(game.Wear.remaining(game,ivo,game.item_for(ivo))==wear-1)
 assert(game.pos(sera)==landing and sera.acted and sera.hp==0 and sera.bleed_turns==1)
 assert(game.at(landing)==sera and game.valid_save(game.save_data("battle")))
 var committed=game.save_data("battle").duplicate(true)
 for response in ["carry","heal","abandon"]:
  var resumed=Rules.new(game.content);assert(resumed.restore_save(committed)=="battle")
  var patient=member(resumed,"sera")
  var galen=member(resumed,"galen");var esme=member(resumed,"esme")
  galen.x=1;galen.y=4
  assert(resumed.StaffArts.destinations(resumed,galen,patient).is_empty())
  galen.x=3;galen.y=6
  if response=="carry":
   assert(resumed.DeathDoor.rescue(resumed,member(resumed,"lyra"),patient))
   resumed.begin_enemy_phase()
   assert(patient.bleed_turns==1 and "sera" not in resumed.lost_ids())
  elif response=="heal":
   assert(resumed.move_unit(esme,Vector2i(2,5)))
   assert(resumed.StaffArts.destinations(resumed,esme,patient).is_empty() and resumed.heal(esme,patient))
   resumed.begin_enemy_phase()
   assert(patient.hp>0 and patient.acted and not resumed.DeathDoor.downed(patient) and "sera" not in resumed.lost_ids())
  else:
   resumed.begin_enemy_phase()
   assert("sera" in resumed.lost_ids() and not resumed.DeathDoor.downed(patient))
 print("PASS: Recall moves a downed ally without curing or pausing bleeding, preserves the charge and countdown on reload, and leaves the choice to carry, heal or risk a permanent loss")

func verify_briar_staff():
 var draft=preload("res://scripts/campaign_draft.gd").new()
 draft.load_roads_between_template()
 var content=draft.compile().content
 var game=Rules.new(content)
 assert(Drills.start(game,"briar_staff",64))
 var meret=member(game,"recruit_meret")
 var lyra=member(game,"lyra")
 var raider=game.at(Vector2i(11,6))
 var plot=Vector2i(10,6)
 var staff=game.item_for(meret)
 assert(staff.id==game.StaffArts.BRIAR_ITEM and game.StaffArts.name_for(game,meret)==game.StaffArts.BRIAR_ART)
 var original=game.export_code("battle")
 var untouched=game.save_data("battle").duplicate(true)
 var preview=game.Briar.targets(game,meret)
 assert(preview.has(plot) and not preview.has(game.pos(meret)) and not preview.has(game.pos(lyra)))
 assert(not preview.has(Vector2i(8,6)) and not game.Briar.grow(game,meret,Vector2i(8,6)))
 var farther=Vector2i(9,9)
 assert(preview.has(farther))
 var sera=member(game,"sera")
 var original_scout_x=sera.x
 sera.x=7
 game.info().fog_enabled=true;game.info().fog_range=2;game.trials.flags.fog=true
 var scouted=game.Briar.targets(game,meret)
 assert(scouted.has(plot) and not scouted.has(farther))
 game.info().erase("fog_enabled");game.info().erase("fog_range");game.trials.flags.fog=false
 sera.x=original_scout_x
 assert(game.save_data("battle")==untouched)
 game.trials.flags.staff_arts=false
 assert(game.Briar.targets(game,meret).is_empty() and not game.Briar.grow(game,meret,plot))
 game.trials.flags.staff_arts=true

 var ordinary=Rules.new(content)
 assert(ordinary.import_code(original)=="battle")
 assert(ordinary.move_unit(member(ordinary,"lyra"),plot))
 var baseline=ordinary.forecast(ordinary.at(Vector2i(11,6)),member(ordinary,"lyra"))
 var rng=game.rng.state
 assert(game.Briar.grow(game,meret,plot) and meret.acted and game.Wear.remaining(game,meret,staff)==int(staff.uses)-1)
 assert(game.rng.state==rng and game.Briar.targets(game,meret).is_empty())
 assert(game.terrain_profile(plot)==game.Briar.PROFILE and game.travel_cost(lyra,game.terrain(plot),plot)==2)
 assert(game.move_unit(lyra,plot))
 var sheltered=game.forecast(raider,lyra)
 assert(sheltered.damage==baseline.damage-2 and sheltered.hit==maxi(25,baseline.hit-15))
 var restored=Rules.new(content)
 assert(restored.import_code(game.export_code("battle"))=="battle")
 assert(restored.field_briar==plot and restored.at(plot).id=="lyra")
 assert(restored.forecast(restored.at(Vector2i(11,6)),restored.at(plot))==sheltered)
 var invalid=game.save_data("battle",false).duplicate(true)
 invalid.field_briar=[8,6]
 assert(not restored.valid_save(invalid))
 assert(restored.rewind.use(restored) and restored.field_briar==game.Briar.EMPTY and restored.at(plot)==null)
 assert(restored.Wear.remaining(restored,member(restored,"recruit_meret"),staff)==staff.uses)
 game.begin_enemy_phase()
 assert(game.defensive_terrain(raider,plot)==game.Briar.PROFILE)
 assert(game.defensive_terrain({"airborne":true},plot)==game.TERRAIN_PROFILES["."])
 game.next_player_turn()
 assert(game.field_briar==game.Briar.EMPTY and game.at(plot).id=="lyra")
 assert(game.terrain_profile(plot).cover==0 and not game.save_data("battle").has("field_briar"))
 print("PASS: brambles give both companies cover, cost a charged action and two movement, preserve the counter forecast across saves, and wither or recall on schedule")

func verify_briar_cast():
 var app=load("res://main.tscn").instantiate()
 app.settings_path="";app.save_path=Shutdown.staff_fixture_save("briar-cast")
 root.add_child(app);await process_frame
 var canon=app.roads_between_campaign()
 var game=Rules.new(canon.content);app.game=game;app.story=canon.story
 app.preferences.values.character_models="revised";app.preferences.values.auto_end=false
 assert(Drills.start(game,"briar_staff",64))
 var distinct_preparations=[]
 for id in ["recruit_meret","recruit_linnet"]:
  for promotion in ["","luminary","wayfarer"]:
   var actor=app.make_fighter(member(game,id).merged({"promotion":promotion},true),Vector3.ZERO)
   assert(actor is Imported and actor.select_staff_clip(StaffMotion.BRIAR))
   var rig=actor.model.get_node("Rig/Armature/Skeleton3D")
   var wrist=rig.find_bone("hand_l")
   var boots=["foot_l","foot_r"].map(func(bone):return rig.find_bone(bone))
   actor.player.play(StaffMotion.BRIAR);actor.player.seek(0.0,true);actor.refresh_skeleton()
   var feet=boots.map(func(boot):return rig.get_bone_global_pose(boot).origin)
   actor.player.seek(StaffMotion.PREPARED,true);actor.refresh_skeleton()
   var prepared=rig.get_bone_global_pose(wrist).origin
   actor.player.seek(StaffMotion.RELEASED,true);actor.refresh_skeleton()
   assert(rig.get_bone_global_pose(wrist).origin.y<prepared.y-.02)
   for index in boots.size():assert(feet[index].distance_to(rig.get_bone_global_pose(boots[index]).origin)<.005)
   if promotion.is_empty():distinct_preparations.append(prepared)
   actor.queue_free();await process_frame
 assert(distinct_preparations[0].distance_to(distinct_preparations[1])>.10)
 var tile=Vector2i(10,6)
 var committed={}
 for mode in ["meret","linnet","map","skip"]:
  assert(Drills.start(game,"briar_staff",64))
  var caster=member(game,"recruit_linnet" if mode=="linnet" else "recruit_meret")
  app.preferences.values.combat="map" if mode=="map" else "all"
  app.make_map();app.show_battle();app.click_tile(game.pos(caster))
  app.side.get_node("OpenBriarStaff").pressed.emit()
  app.click_tile(tile);app.side.get_node("ConfirmBriarStaff").pressed.emit()
  var stored=Rules.new(canon.content)
  assert(stored.load_game(app.save_path)=="battle" and stored.field_briar==tile)
  assert(member(stored,caster.id).acted and member(stored,caster.id).weapon_uses[caster.item]==2)
  var cast_seen=false;var growth_seen=false
  var deadline=Time.get_ticks_msec()+9000
  while app.busy and Time.get_ticks_msec()<deadline:
   await process_frame
   var flash=app.stage.get_node_or_null("BriarGroundFlash/StaffInvocation")
   if is_instance_valid(flash):
    var actors=app.stage.get_children().filter(func(node):return node is Imported)
    assert(actors.size()==1 and actors[0].poses.cast.clip==StaffMotion.BRIAR)
    assert(flash.global_position.y<.20 and not app.pieces.has_node("BriarCover"))
    var seal=flash.get_parent().get_node("RecoverySeal")
    assert(seal.mesh==StaffSeals.for_invocation(game.StaffArts.BRIAR_ART) and seal.global_position.y<.07)
    cast_seen=true
    if mode=="skip":app.skip_combat=true
   var patch=app.pieces.get_node_or_null("BriarCover")
   if is_instance_valid(patch) and patch.scale.y<.98:
    assert(not app.stage.visible and patch.position.is_equal_approx(app.map_position(tile)))
    growth_seen=true
   if is_instance_valid(app.reward_panel):app.reward_panel.request_continue()
  assert(not app.busy and not app.stage.visible and app.pieces.has_node("BriarCover"))
  assert(cast_seen==(mode!="map") and growth_seen==(mode!="skip"))
  var final=JSON.parse_string(JSON.stringify(game.save_data("battle")))
  if mode=="meret":committed=final
  elif mode in ["map","skip"]:assert(final==committed)
 for suffix in ["",".bak"]:
  if FileAccess.file_exists(app.save_path+suffix):DirAccess.remove_absolute(app.save_path+suffix)
 await Shutdown.dispose(app)
 print("PASS: both Briar staff gestures lower a hand with planted feet in all outfits, save before the ground flash, and grow the same patch in Quick Map or with Skip")

func verify_charter_wards():
 var app=load("res://main.tscn").instantiate();app.settings_path=""
 app.save_path=Shutdown.staff_fixture_save("charter-wards")
 root.add_child(app);await process_frame
 var canon=app.roads_between_campaign()
 var game=Rules.new(canon.content);app.game=game;app.story=canon.story
 assert(Drills.start(game,"charter_wards",73))
 app.preferences.values.character_models="revised";app.preferences.values.combat="all";app.preferences.values.auto_end=false
 var hands=[]
 for id in ["recruit_meret","recruit_linnet"]:
  var member_data=member(game,id)
  for promotion in ["","luminary","wayfarer"]:
   var form=member_data.merged({"promotion":promotion},true)
   var actor=app.make_fighter(form,Vector3.ZERO)
   assert(actor is Imported and actor.has_ward_motion() and actor.select_staff_motion(false,false,true))
   assert(actor.poses.cast.clip==StaffMotion.WARD)
   var rig=actor.model.get_node("Rig/Armature/Skeleton3D")
   var wrist=rig.find_bone("hand_l")
   actor.player.play(StaffMotion.WARD);actor.player.seek(0,true)
   var rest=rig.get_bone_global_pose(wrist).origin
   var boots=["foot_l","foot_r"].map(func(bone):return rig.get_bone_global_pose(rig.find_bone(bone)).origin)
   actor.player.seek(StaffMotion.RELEASED,true)
   var hand=rig.get_bone_global_pose(wrist).origin
   assert(hand.distance_to(rest)>.22)
   if promotion.is_empty():hands.append(hand)
   var planted=["foot_l","foot_r"].map(func(bone):return rig.get_bone_global_pose(rig.find_bone(bone)).origin)
   for index in boots.size():assert(boots[index].distance_to(planted[index])<.005)
   actor.player.seek(StaffMotion.FINISH,true)
   assert(rest.distance_to(rig.get_bone_global_pose(wrist).origin)<.005)
   assert(actor.select_staff_motion(false) and actor.poses.cast.clip==StaffMotion.CLIP)
   actor.queue_free();await process_frame
 assert(hands[0].distance_to(hands[1])>.10)
 app.make_map();app.show_battle()
 var rng=game.rng.state
 for id in ["recruit_meret","recruit_linnet"]:
  var caster=member(game,id)
  var recipient=member(game,"lyra" if id=="recruit_meret" else "oren")
  var hp=recipient.hp;var resistance=game.combat_defense(recipient,true)
  var uses=game.Wear.remaining(game,caster,game.item_for(caster))
  app.click_tile(game.pos(caster));app.side.find_child("OpenStaffInvocation",true,false).pressed.emit()
  var row=app.ui.find_children("*","Button",true,false).filter(func(button):return button.text=="Ward "+recipient.name)[0]
  row.pressed.emit()
  assert(app.busy and caster.acted and not recipient.acted and recipient.hp==hp)
  assert(game.combat_defense(recipient,true)==resistance+5 and game.Wear.remaining(game,caster,game.item_for(caster))==uses-1)
  var observed=false
  while app.busy:
   await process_frame
   if is_instance_valid(app.reward_panel):app.reward_panel.request_continue()
   var effect=app.stage.get_node_or_null("CombatHeal")
   if effect==null:continue
   var crest=effect.get_node("WardCrest")
   if not crest.visible or crest.rotation.x<1.35:continue
   var model=app.stage.get_children().filter(func(actor):return actor is Imported and actor.kind=="staff")[0]
   assert(model.player.assigned_animation==StaffMotion.WARD and crest.mesh==StaffSeals.for_invocation("Ward"))
   assert(crest.global_position.y>effect.ground_point.y+.7 and effect.amount.text=="+5 RES")
   observed=true
  assert(observed and game.rng.state==rng and not app.stage.visible)
 assert(game.rewind.use(game) and not member(game,"lyra").get("warded",false) and not member(game,"oren").get("warded",false))
 await verify_ward_impact(app,canon.content)
 await Shutdown.dispose(app)
 print("PASS: Meret and Linnet cast distinct planted Wards in all outfits. Both real casts show the rising seal, spend one use, preserve HP and return to the map.")

func verify_ward_impact(app,content: Dictionary):
 var game=Rules.new(content)
 assert(Drills.start(game,"herald_ward",Rules.DEFAULT_COMBAT_SEED))
 var herald=game.at(Vector2i(19,10))
 var lyra=member(game,"lyra")
 var meret=member(game,"recruit_meret")
 var unwarded=game.forecast(herald,lyra)
 assert(game.StaffArts.invoke(game,meret,lyra,game.pos(lyra)))
 var warded=game.forecast(herald,lyra)
 assert(warded.hit==unwarded.hit and warded.crit==unwarded.crit and warded.damage+warded.ward_protection==unwarded.damage)
 assert(not game.forecast(member(game,"oren"),lyra).has("ward_protection"))
 game.begin_enemy_phase()
 var missed=game.strike(herald,lyra,warded.merged({"hit":0,"crit":0},true))
 assert(not missed.hit and not missed.has("ward_protection"))
 var old_hp=int(lyra.hp)
 var landed=game.strike(herald,lyra,warded.merged({"hit":100,"crit":0},true))
 assert(landed.hit and not landed.crit and landed.damage==warded.damage)
 assert(landed.ward_protection==mini(old_hp,unwarded.damage)-landed.damage and lyra.hp>0)

 var arena=Impact.new();app.add_child(arena)
 var map=MapImpact.new();app.add_child(map)
 arena.configure(Vector3.ZERO,landed,app.camera,"gale")
 map.contact(Vector3.ZERO,app.camera,landed,"gale")
 for effect in [arena,map]:
  var mark=effect.find_child("WardAtContact",true,false)
  assert(mark.mesh==StaffSeals.for_invocation("Ward") and mark.material_override.albedo_color==StaffSeals.WARD_TINT)
 var ordinary=Impact.new();app.add_child(ordinary)
 var no_ward=landed.duplicate();no_ward.erase("ward_protection")
 ordinary.configure(Vector3.ZERO,no_ward,app.camera,"gale")
 assert(ordinary.find_child("WardAtContact",true,false)==null)
 arena.queue_free();map.queue_free();ordinary.queue_free()
 game.next_player_turn()
 assert(not game.forecast(herald,lyra).has("ward_protection"))
 await process_frame
 print("PASS: Ward's impact crest appears in both battle views on a reduced hit, respects remaining HP and leaves ordinary hits and misses alone.")

func verify_fog_warp():
 var game=Rules.new();assert(Drills.start(game,"three_staves",21))
 var caster=member(game,"galen");var patient=member(game,"oren")
 game.units=[caster,patient]
 var clear=game.StaffArts.destinations(game,caster,patient)
 game.info().fog_enabled=true;game.info().fog_range=2;game.trials.flags.fog=true
 var seen=game.Fog.sight(game)
 var visible=clear.filter(func(tile):return seen.has(tile))
 var hidden=clear.filter(func(tile):return not seen.has(tile))
 assert(not visible.is_empty() and not hidden.is_empty())
 assert(game.StaffArts.destinations(game,caster,patient)==visible)
 var before=game.save_data("battle")
 assert(not game.StaffArts.invoke(game,caster,patient,hidden[0]))
 assert(game.save_data("battle")==before)
 caster.lantern_raised=true
 assert(game.StaffArts.destinations(game,caster,patient)==clear)
 print("PASS: Warp keeps only visible open squares and sees newly lit destinations as soon as the caster raises a lantern")

func verify_tether_staff():
 var app=load("res://main.tscn").instantiate();app.settings_path=""
 app.save_path=Shutdown.staff_fixture_save("tether-staff")
 root.add_child(app);await process_frame
 var canon=app.roads_between_campaign()
 var game=Rules.new(canon.content);app.game=game;app.story=canon.story
 assert(Drills.start(game,"tether_staff",73))
 var caster=member(game,"ivo")
 var tem=member(game,"recruit_tem")
 var guard=game.living("enemy").filter(func(unit):return unit.name=="East cloister guard")[0]
 var commander=game.living("enemy").filter(func(unit):return unit.get("boss",false))[0]
 var art=game.StaffArts
 var north=Vector2i(9,3);var west=Vector2i(8,4);var east=Vector2i(10,4);var steps=Vector2i(11,5)
 var first=game.pos(guard)
 var ferry_reader=tem.duplicate();ferry_reader.x=steps.x;ferry_reader.y=steps.y
 assert(first==Vector2i(11,3) and game.can_attack(guard,ferry_reader) and game.reachable(tem).has(steps))
 assert(art.destinations(game,caster,guard)==[north,east,Vector2i(9,5)])
 assert(guard in art.candidates(game,caster) and tem not in art.candidates(game,caster))
 var all_units=game.units
 game.units=[caster,guard]
 game.info().fog_enabled=true;game.info().fog_range=2;game.trials.flags.fog=true
 assert(not game.Fog.known(game,first) and art.destinations(game,caster,guard).is_empty())
 caster.lantern_raised=true
 assert(art.destinations(game,caster,guard)==[north,east,Vector2i(9,5)])
 caster.erase("lantern_raised");game.units=all_units
 game.info().erase("fog_enabled");game.info().erase("fog_range");game.trials.flags.fog=false
 var before=game.save_data("battle").duplicate(true)
 commander.x=10;commander.y=3
 assert(art.destinations(game,caster,commander).is_empty())
 commander.x=14;commander.y=5
 tem.x=10;tem.y=4
 assert(not east in art.destinations(game,caster,guard) and not art.invoke(game,caster,guard,east))
 tem.x=12;tem.y=5
 assert(not art.invoke(game,caster,guard,west) and game.save_data("battle")==before)
 game.trials.flags.staff_arts=false
 assert(art.name_for(game,caster).is_empty() and art.destinations(game,caster,guard).is_empty())
 var wounded=ferry_reader.duplicate();wounded.x=9;wounded.y=5;wounded.hp-=2
 assert(game.can_heal(caster,wounded))
 game.trials.flags.staff_arts=true
 app.preferences.values.auto_end=false;app.preferences.values.combat="map"
 app.make_map();app.show_battle()
 var model=app.make_fighter(caster,Vector3(36,0,0))
 assert(model is Imported and model.find_children("TetherHook*","MeshInstance3D",true,false).size()==8)
 model.queue_free()
 app.click_tile(game.pos(caster));app.side.find_child("OpenStaffInvocation",true,false).pressed.emit()
 var choice=app.ui.find_child("StaffTarget_"+guard.id,true,false) as Button
 assert(choice!=null and choice.icon==app.portraits.get_unit_portrait(guard))
 assert(choice.text=="Draw in "+guard.name+" · 3 landings" and choice.tooltip_text==choice.text)
 assert(app.ui.find_child("StaffTarget_"+commander.id,true,false)==null)
 await verify_compact_forecast(app,choice)
 var zoom=app.camera.size
 app.camera.position+=Vector3(25,0,17)
 var safe=app.map_navigation.safe_rect().grow(1.0)
 assert(not safe.has_point(app.camera.unproject_position(app.map_position(north))))
 choice.pressed.emit()
 assert(app.drop_mode and app.staff_recipient==guard and app.markers.has_node("DropTargets") and app.markers.has_node("TetherTarget"))
 assert(safe.has_point(app.camera.unproject_position(app.map_position(north))) and app.camera.size==zoom)
 assert(app.route_preview.has_node("TetherReach"))
 var north_reach=app.route_preview.get_node("TetherReach").mesh
 var next_landing=app.side.find_child("NextStaffLanding",true,false) as Button
 assert(next_landing!=null)
 next_landing.pressed.emit()
 assert(app.cursor_tile==east and safe.has_point(app.camera.unproject_position(app.map_position(east))))
 assert(app.route_preview.get_node("TetherReach").mesh.get_aabb()!=north_reach.get_aabb() and game.save_data("battle")==before)
 var cycle=InputEventKey.new();cycle.pressed=true;cycle.keycode=KEY_J
 app._input(cycle)
 assert(app.cursor_tile==Vector2i(9,5))
 app._input(cycle)
 assert(app.cursor_tile==north and game.save_data("battle")==before)
 app.click_tile(west)
 assert(app.drop_mode and game.save_data("battle")==before)
 var hp=guard.hp;var rng=game.rng.state
 var click=InputEventMouseButton.new()
 click.button_index=MOUSE_BUTTON_LEFT;click.pressed=true
 click.position=app.camera.unproject_position(app.map_position(north))
 assert(app.map_tile_at(click.position)==north)
 app._unhandled_input(click)
 var recovered=Rules.new(canon.content)
 assert(recovered.load_game(app.save_path)=="battle")
 assert(recovered.pos(member(recovered,guard.id))==north and member(recovered,guard.id).hp==hp)
 assert(member(recovered,"ivo").acted and member(recovered,"ivo").weapon_uses[art.TETHER_ITEM]==1)
 assert(game.rng.state==rng and game.pos(guard)==north and not game.can_attack(guard,ferry_reader))
 var saw_hook=false;var saw_pull=false;var saw_arrival=false;var timeout=Time.get_ticks_msec()+5500
 while app.busy and Time.get_ticks_msec()<timeout:
  await process_frame
  var transfer=app.pieces.get_node_or_null("MapStaffTransfer")
  if transfer is Transfer:
   var visual=app.unit_nodes[guard.id]
   var contact=visual.global_position
   saw_hook=saw_hook or (transfer.departure.mesh==StaffSeals.for_invocation(art.TETHER_ART) and transfer.departure.visible and transfer.thread[0].visible)
   saw_pull=saw_pull or (contact.x<first.x-.10 and contact.x>north.x+.10 and visual.sprite.modulate.a>.99)
   saw_arrival=saw_arrival or (contact.is_equal_approx(app.map_position(north)) and transfer.landing.visible)
  if is_instance_valid(app.reward_panel):app.reward_panel.request_continue()
 assert(saw_hook and saw_pull and saw_arrival and not app.busy and not app.drop_mode)
 assert(app.unit_nodes[guard.id].global_position.is_equal_approx(app.map_position(north)))
 var site=game.Readings.stations(game.info()).filter(func(entry):return entry.id=="east_steps")[0]
 assert(game.move_unit(tem,steps) and game.wait_unit(tem) and game.site_visitor(site)==tem)
 game.complete_site_scene(site)
 assert(game.Readings.heard(game,game.Readings.stations(game.info()))==1)

 assert(Drills.start(game,"tether_staff",73))
 caster=member(game,"ivo");guard=member(game,guard.id)
 game.trials.flags.staff_accuracy=true
 var chance=game.Conditions.accuracy(game,caster,guard,art.TETHER_ART)
 assert(chance>20 and chance<100)
 var oracle=RandomNumberGenerator.new()
 for seed in range(1,100):
  oracle.seed=seed
  if oracle.randi_range(0,99)<chance:continue
  game.rng.seed=seed
  break
 var missed=art.resolve(game,caster,guard,north)
 assert(missed=={"art":art.TETHER_ART,"landed":false,"chance":chance} and game.pos(guard)==first)
 assert(caster.acted and caster.weapon_uses[art.TETHER_ITEM]==1 and game.rng.state==oracle.state)
 await Shutdown.dispose(app)
 print("PASS: Draw in sets three legal arrival squares, saves a charged displacement before presentation, clears javelin reach at the ferry steps, and consumes one roll on resistance")

func verify_charter_tether():
 var app=load("res://main.tscn").instantiate();app.settings_path=""
 app.save_path=Shutdown.staff_fixture_save("charter-tether")
 root.add_child(app);await process_frame
 var canon=app.roads_between_campaign()
 var game=Rules.new(canon.content);app.game=game;app.story=canon.story
 app.preferences.values.character_models="revised";app.preferences.values.combat="all";app.preferences.values.auto_end=false
 var art=game.StaffArts
 assert(art.preview_name(art.TETHER_ITEM)==art.TETHER_ART and art.preview_name(art.LATCH_ITEM)==art.LATCH_ART)
 assert(Drills.start(game,"charter_transfers",73))
 for id in ["recruit_meret","recruit_linnet"]:
  for promotion in ["","luminary","wayfarer"]:
   var form=member(game,id).merged({"item":art.TETHER_ITEM,"promotion":promotion},true)
   var actor=app.make_fighter(form,Vector3.ZERO)
   assert(actor is Imported and actor.select_staff_clip(StaffMotion.TETHER))
   var rig=actor.model.get_node("Rig/Armature/Skeleton3D")
   var wrist=rig.find_bone("hand_l")
   var boots=[rig.find_bone("foot_l"),rig.find_bone("foot_r")]
   actor.player.play(StaffMotion.TETHER);actor.player.seek(0,true);actor.refresh_skeleton()
   var feet=boots.map(func(boot):return rig.get_bone_global_pose(boot).origin)
   actor.player.seek(StaffMotion.PREPARED,true);actor.refresh_skeleton()
   var reached=rig.get_bone_global_pose(wrist).origin
   actor.player.seek(StaffMotion.RELEASED,true);actor.refresh_skeleton()
   var pulled=rig.get_bone_global_pose(wrist).origin
   assert(pulled.z<reached.z-.11 and ((pulled.y>reached.y)==(id=="recruit_linnet")))
   for index in boots.size():assert(feet[index].distance_to(rig.get_bone_global_pose(boots[index]).origin)<.005)
   actor.queue_free();await process_frame
 var arrival=Vector2i(9,3);var origin=Vector2i(11,3)
 for mode in ["landed","resisted","skip"]:
  assert(Drills.start(game,"tether_staff",73))
  var previous=member(game,"ivo")
  var id="recruit_meret" if mode=="landed" else "recruit_linnet"
  var recruit=game.roster.filter(func(unit):return unit.id==id)[0]
  assert(game.equip(recruit,art.TETHER_ITEM))
  var caster=recruit.merged({"x":previous.x,"y":previous.y,"team":"player","acted":false,"moved":false,"potions":previous.potions},true)
  game.units[game.units.find(previous)]=caster
  game.deployed[game.deployed.find(previous.id)]=id
  var guard=game.at(origin)
  var expected=origin if mode=="resisted" else arrival
  if mode=="resisted":
   game.trials.flags.staff_accuracy=true
   var oracle=RandomNumberGenerator.new()
   for seed in range(1,100):
    oracle.seed=seed
    if oracle.randi_range(0,99)<game.Conditions.accuracy(game,caster,guard,art.TETHER_ART):continue
    game.rng.seed=seed;break
  app.make_map();app.show_battle()
  var normal_size=app.camera.size
  app.click_tile(game.pos(caster));app.side.get_node("OpenStaffInvocation").pressed.emit()
  var choice=app.ui.find_children("*","Button",true,false).filter(func(button):return button.text.begins_with("Draw in "+guard.name))[0]
  choice.pressed.emit();app.click_tile(arrival)
  var saved=Rules.new(canon.content)
  assert(saved.load_game(app.save_path)=="battle" and saved.pos(member(saved,guard.id))==expected)
  assert(member(saved,id).acted and member(saved,id).weapon_uses[art.TETHER_ITEM]==1)
  var cast_seen=false;var pull_seen=false;var resistance_seen=false
  var deadline=Time.get_ticks_msec()+7000
  while app.busy and Time.get_ticks_msec()<deadline:
   await process_frame
   if app.stage.has_node("TransferStaffFlash/StaffInvocation"):
    var actors=app.stage.get_children().filter(func(node):return node is Imported)
    assert(actors.size()==1 and actors[0].poses.cast.clip==StaffMotion.TETHER)
    cast_seen=true
    if mode=="skip":app.skip_combat=true
   var transfer=app.pieces.get_node_or_null("MapStaffTransfer")
   if transfer is Transfer:
    assert(cast_seen and app.world.visible and transfer.staff_light==null and app.camera.size<normal_size*.60)
    if transfer.thread[0].visible and app.unit_nodes[guard.id].position.x<origin.x-.10:pull_seen=true
   var cue=app.ui.get_node_or_null("MapRecoveryCue")
   if cue!=null and cue.text=="Resisted":resistance_seen=true
   if is_instance_valid(app.reward_panel):app.reward_panel.request_continue()
  assert(not app.busy and cast_seen and pull_seen==(mode=="landed") and resistance_seen==(mode=="resisted"))
  assert(game.pos(guard)==expected and app.unit_nodes[guard.id].position.is_equal_approx(app.map_position(expected)))
  assert(is_equal_approx(app.camera.size,normal_size))
 await Shutdown.dispose(app)
 print("PASS: the two Charter Tether casts keep their feet planted, spend and save before playback, and show the pull, resistance, and Skip from the same committed tiles")

func verify_ally_transfers():
 var app=load("res://main.tscn").instantiate();app.settings_path=""
 app.save_path=Shutdown.staff_fixture_save("staff-transfer")
 root.add_child(app);await process_frame
 app.preferences.values.combat="all";app.preferences.values.auto_end=false
 for index in 5:
  var patient=index>=3
  var form="Recall" if index==0 or patient else "Warp"
  var skip=index in [2,4]
  var game=Rules.new();app.game=game
  assert(Drills.start(game,"recall_patient" if patient else "three_staves",73))
  var caster=member(game,"ivo" if form=="Recall" else "galen")
  var ally=member(game,"sera" if form=="Recall" else "oren")
  if form=="Warp":
   game.info().fog_enabled=true;game.info().fog_range=3;game.trials.flags.fog=true
  var before=game.pos(ally)
  var sight=game.Fog.sight(game)
  var legal=game.StaffArts.destinations(game,caster,ally)
  assert(not legal.is_empty())
  var tile=Vector2i(2,4) if patient else legal.back()
  if form=="Warp":
   for candidate in legal:
    ally.x=candidate.x;ally.y=candidate.y
    var landed_sight=game.Fog.sight(game)
    ally.x=before.x;ally.y=before.y
    if landed_sight.keys().any(func(point):return not sight.has(point)):
     tile=candidate;break
  app.make_map();app.show_battle()
  app.click_tile(game.pos(caster));app.side.find_child("OpenStaffInvocation",true,false).pressed.emit()
  var command=app.ui.find_child("StaffTarget_"+ally.id,true,false) as Button
  assert(command!=null and command.text.begins_with(form+" "+ally.name))
  if patient:assert("1 phase left" in command.text and command.get_index()==0)
  command.pressed.emit();assert(app.drop_mode)
  var fog_before=app.markers.get_meta(game.Fog.MAP_STATE,[])
  if form=="Warp":assert(fog_before[4]==sight)
  app.click_tile(tile)
  var restored=Rules.new(game.content);assert(restored.load_game(app.save_path)=="battle")
  assert(restored.pos(member(restored,ally.id))==tile and member(restored,caster.id).acted)
  if patient:assert(restored.DeathDoor.downed(member(restored,ally.id)) and member(restored,ally.id).bleed_turns==1)
  var paired=false;var vanished=false;var arrived=false;var skipped=false
  var limit=Time.get_ticks_msec()+6500
  while app.busy and Time.get_ticks_msec()<limit:
   await process_frame
   var transfer=app.pieces.get_node_or_null("MapStaffTransfer")
   if transfer is Transfer:
    assert(app.world.visible and transfer.thread.is_empty())
    assert(transfer.departure.global_position.is_equal_approx(app.map_position(before)+Vector3.UP*.08))
    assert(transfer.landing.global_position.is_equal_approx(app.map_position(tile)+Vector3.UP*.08))
    if form=="Warp":assert(app.markers.get_meta(game.Fog.MAP_STATE)[4]==sight)
    var traveler=app.unit_nodes[ally.id]
    if patient:
     assert(traveler.downed and traveler.rescue_marker.get_meta("turns")==1)
     assert(is_equal_approx(traveler.rescue_marker.modulate.a,traveler.sprite.modulate.a))
    paired=paired or (transfer.departure.visible and transfer.landing.visible)
    vanished=vanished or (traveler.global_position.is_equal_approx(app.map_position(before)) and traveler.sprite.modulate.a<.1)
    arrived=arrived or (traveler.global_position.is_equal_approx(app.map_position(tile)) and traveler.sprite.modulate.a>.90)
    if skip:
     app.skip_combat=true;skipped=true
   if is_instance_valid(app.reward_panel):app.reward_panel.request_continue()
  assert(not app.busy and not app.pieces.has_node("MapStaffTransfer"))
  assert(app.unit_nodes[ally.id].global_position.is_equal_approx(app.map_position(tile)))
  assert(app.unit_nodes[ally.id].sprite.modulate.a>.99 and game.at(tile).acted==patient)
  if patient:
   var patient_visual=app.unit_nodes[ally.id]
   assert(patient_visual.downed and patient_visual.rescue_marker.get_meta("turns")==1 and patient_visual.rescue_marker.modulate.a>.99)
  assert(skipped if skip else paired and vanished and arrived)
 await Shutdown.dispose(app)
 print("PASS: Recall and Warp show both tiles, vanish and reappear without a duplicate, keep fog on the old sight until arrival, and settle the saved destination when skipped")

func verify_charter_transfers():
 var app=load("res://main.tscn").instantiate();app.settings_path=""
 app.save_path=Shutdown.staff_fixture_save("charter-transfers")
 root.add_child(app);await process_frame
 var canon=app.roads_between_campaign()
 var game=Rules.new(canon.content);app.game=game;app.story=canon.story
 app.preferences.values.character_models="revised";app.preferences.values.combat="all";app.preferences.values.auto_end=false
 assert(Drills.start(game,"charter_transfers",73))
 for item in ["horizon_staff","waymark_staff"]:
  var clip: String=StaffMotion.EQUIPPED_CASTS[item]
  var signatures=[]
  for id in ["recruit_meret","recruit_linnet"]:
   for promotion in ["","luminary","wayfarer"]:
    var form=member(game,id).merged({"item":item,"promotion":promotion},true)
    var actor=app.make_fighter(form,Vector3.ZERO)
    assert(actor is Imported and actor.select_staff_clip(clip))
    var rig=actor.model.get_node("Rig/Armature/Skeleton3D")
    var hand=rig.find_bone("hand_l")
    var boots=["foot_l","foot_r"].map(func(bone):return rig.find_bone(bone))
    actor.player.play(clip);actor.player.seek(0,true);actor.refresh_skeleton()
    var home=rig.get_bone_global_pose(hand).origin
    var feet=boots.map(func(boot):return rig.get_bone_global_pose(boot).origin)
    for sample in range(12):
     actor.player.seek(StaffMotion.FINISH*sample/11.0,true);actor.refresh_skeleton()
     for index in boots.size():assert(rig.get_bone_global_pose(boots[index]).origin.distance_to(feet[index])<.005)
    assert(rig.get_bone_global_pose(hand).origin.distance_to(home)<.005)
    actor.player.seek(StaffMotion.PREPARED,true);actor.refresh_skeleton()
    var ready=rig.get_bone_global_pose(hand).origin
    actor.player.seek(StaffMotion.RELEASED,true);actor.refresh_skeleton()
    var release=rig.get_bone_global_pose(hand).origin
    assert(release.distance_to(home)>.17 and absf(release.z-ready.z)>.11)
    assert((release.z>ready.z)==(clip==StaffMotion.WARP))
    if promotion.is_empty():signatures.append(release)
    actor.queue_free();await process_frame
  assert(signatures[0].distance_to(signatures[1])>.13)

 var from=Vector2i(7,15);var landing=Vector2i(9,16);var home=Vector2i(7,18)
 for mode in ["all","map","skip"]:
  assert(Drills.start(game,"charter_transfers",73))
  app.preferences.values.combat="map" if mode=="map" else "all"
  app.make_map();app.show_battle()
  var sable=member(game,"recruit_sable")
  var warp=member(game,"recruit_meret");var recall=member(game,"recruit_linnet")
  assert(game.terrain(Vector2i(8,16))=="~")
  for step in [[warp,from,landing,StaffMotion.WARP,"Warp"],[recall,landing,home,StaffMotion.RECALL,"Recall"]]:
   var caster: Dictionary=step[0];var destination: Vector2i=step[2]
   var sight=game.Fog.sight(game)
   var wear=game.Wear.remaining(game,caster,game.item_for(caster))
   assert(game.pos(sable)==step[1] and destination in game.StaffArts.destinations(game,caster,sable))
   app.click_tile(game.pos(caster));app.side.find_child("OpenStaffInvocation",true,false).pressed.emit()
   var command=app.ui.find_child("StaffTarget_"+sable.id,true,false) as Button
   assert(command!=null and command.text.begins_with(step[4]+" Sable"))
   command.pressed.emit();assert(app.drop_mode)
   app.click_tile(destination)
   var saved=Rules.new(canon.content)
   assert(saved.load_game(app.save_path)=="battle" and saved.pos(member(saved,sable.id))==destination)
   assert(saved.Wear.remaining(saved,member(saved,caster.id),saved.item_for(caster))==wear-1)
   var cast_seen=false;var departure_seen=false;var arrival_seen=false
   var deadline=Time.get_ticks_msec()+8500
   while app.busy and Time.get_ticks_msec()<deadline:
    await process_frame
    var flash=app.stage.get_node_or_null("TransferStaffFlash/StaffInvocation")
    if flash!=null:
     var actors=app.stage.get_children().filter(func(node):return node is Imported)
     assert(actors.size()==1 and actors[0].poses.cast.clip==step[3])
     assert(flash.global_position.is_equal_approx(actors[0].socket_position("projectile")))
     cast_seen=true
     if mode=="skip":app.skip_combat=true
    var transfer=app.pieces.get_node_or_null("MapStaffTransfer")
    if transfer is Transfer:
     assert(app.world.visible and not app.stage.visible)
     assert((transfer.staff_light!=null)==(mode=="map"))
     assert(app.markers.get_meta(game.Fog.MAP_STATE)[4]==sight)
     var point=app.unit_nodes[sable.id].position
     departure_seen=departure_seen or (transfer.departure.visible and point.is_equal_approx(app.map_position(step[1])))
     arrival_seen=arrival_seen or (transfer.landing.visible and point.is_equal_approx(app.map_position(destination)))
    elif app.busy and app.world.visible and mode!="skip" and not departure_seen:
     assert(app.unit_nodes[sable.id].position.is_equal_approx(app.map_position(step[1])))
    if is_instance_valid(app.reward_panel):app.reward_panel.request_continue()
   assert(not app.busy and not app.stage.visible and cast_seen==(mode!="map"))
   assert(departure_seen==(mode!="skip") and arrival_seen==departure_seen)
   assert(app.unit_nodes[sable.id].position.is_equal_approx(app.map_position(destination)))
   assert(game.pos(sable)==destination and not sable.acted)
  assert(game.rewind.use(game) and game.pos(member(game,sable.id))==from)
  assert(not member(game,warp.id).acted and not member(game,recall.id).acted)
 await Shutdown.dispose(app)
 print("PASS: distinct Charter Warp and Recall on all six outfits, no duplicate cast or premature visibility, same saved destinations in close-up, Quick Map, Skip and phase recall")

func verify_group_staff():
 var app=load("res://main.tscn").instantiate();app.settings_path=""
 app.save_path=Shutdown.staff_fixture_save("group-staff")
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
 app.preferences.values.auto_end=false;app.preferences.values.combat="map";app.make_map();app.show_battle()
 var visual=app.make_fighter(caster,Vector3(35,0,0))
 assert(visual is Imported and visual.model.get_meta("company_art","")=="ivo")
 visual.queue_free()
 var rng=game.rng.state;var xp=caster.xp
 app.click_tile(game.pos(caster));app.side.find_child("OpenGroupStaff",true,false).pressed.emit();await process_frame
 var cast=app.ui.find_child("ConfirmGroupStaff",true,false)
 assert(app.screen=="staff_arts" and cast!=null and not cast.disabled)
 await verify_compact_forecast(app,cast)
 cast.pressed.emit()
 var restored=Rules.new(canon.content)
 assert(restored.load_game(app.save_path)=="battle" and member(restored,"ivo").acted)
 assert(member(restored,"ivo").weapon_uses[caster.item]==0 and member(restored,"lyra").hp==rows[0].after and member(restored,"oren").hp==rows[1].after)
 assert(game.rng.state==rng and caster.xp==xp+30 and sera.hp==remote_hp)
 var maximum=0;var two_seals=false;var timeout=Time.get_ticks_msec()+5000
 while app.busy and Time.get_ticks_msec()<timeout:
  await process_frame
  maximum=maxi(maximum,app.ui.find_children("TerrainRecoveryCue*","Label",true,false).size())
  two_seals=two_seals or (observed_seal(app,game.GroupStaff.ART,game.pos(lyra)) and observed_seal(app,game.GroupStaff.ART,game.pos(oren)))
  if is_instance_valid(app.reward_panel):app.reward_panel.request_continue()
 assert(not app.busy and maximum==2 and two_seals and not app.stage.visible)
 await Shutdown.dispose(app)
 print("PASS: Gather light previews eligible standing allies, clips health gains, spends two uses and one action, saves before the shared map cue, and keeps the revised Warden rig")

func verify_group_staff_cutaway():
 var app=load("res://main.tscn").instantiate();app.settings_path=""
 app.save_path=Shutdown.staff_fixture_save("gather-cutaway")
 root.add_child(app);await process_frame
 var canon=app.roads_between_campaign()
 var game=Rules.new(canon.content);app.game=game;app.story=canon.story
 app.preferences.values.auto_end=false;app.preferences.values.combat="player";app.preferences.values.character_models="revised"
 assert(Drills.start(game,"mill_gather",73))
 var release_points=[]
 for id in ["recruit_meret","recruit_linnet"]:
  for promotion in ["","luminary","wayfarer"]:
   var form=member(game,id).merged({"promotion":promotion},true)
   var actor=app.make_fighter(form,Vector3.ZERO)
   assert(actor is Imported and actor.has_gather_motion() and actor.select_staff_motion(false,false,false,true))
   var rig=actor.model.get_node("Rig/Armature/Skeleton3D")
   var wrist=rig.find_bone("hand_l")
   var boots=["foot_l","foot_r"].map(func(bone):return rig.find_bone(bone))
   actor.player.play(StaffMotion.GATHER);actor.player.seek(0,true)
   var rest=rig.get_bone_global_pose(wrist).origin
   var planted=boots.map(func(boot):return rig.get_bone_global_pose(boot).origin)
   actor.player.seek(StaffMotion.RELEASED,true)
   var hand=rig.get_bone_global_pose(wrist).origin
   assert(hand.distance_to(rest)>.22)
   if promotion.is_empty():release_points.append(hand)
   for index in boots.size():assert(rig.get_bone_global_pose(boots[index]).origin.distance_to(planted[index])<.005)
   actor.player.seek(StaffMotion.FINISH,true)
   assert(rest.distance_to(rig.get_bone_global_pose(wrist).origin)<.005)
   actor.queue_free();await process_frame
 assert(release_points[0].distance_to(release_points[1])>.12)
 for attempt in [["recruit_meret",false],["recruit_linnet",false],["recruit_meret",true]]:
  assert(Drills.start(game,"mill_gather",73))
  var caster=member(game,attempt[0]);var lyra=member(game,"lyra");var oren=member(game,"oren")
  var rng=game.rng.state;var xp=caster.xp
  var rows=game.GroupStaff.forecast(game,caster)
  assert(rows.size()==2)
  app.make_map();app.show_battle()
  app.click_tile(game.pos(caster));app.cast_group_staff()
  var restored=Rules.new(canon.content)
  assert(restored.load_game(app.save_path)=="battle" and member(restored,caster.id).acted)
  assert(member(restored,caster.id).weapon_uses[caster.item]==0 and member(restored,"lyra").hp==rows[0].after and member(restored,"oren").hp==rows[1].after)
  var cast_shown=false;var flash_shown=false;var seals_shown=false;var old_health_shown=false
  var deadline=Time.get_ticks_msec()+7000
  while app.busy and Time.get_ticks_msec()<deadline:
   await process_frame
   if app.stage.visible and not app.world.visible:
    var actors=app.stage.get_children().filter(func(child):return child is Imported)
    assert(actors.size()==1 and actors[0].model.get_meta("company_art","")==caster.id)
    var actor=actors[0]
    cast_shown=cast_shown or (actor.pose_name=="cast" and actor.poses.cast.clip==StaffMotion.GATHER)
    var flash=app.stage.get_node_or_null("GatherLightFlash/StaffInvocation")
    if flash!=null:
     flash_shown=true
     assert(flash.global_position.is_equal_approx(actor.socket_position("projectile")))
     assert(not app.stage.has_node("GatherLightFlash/RecoverySeal"))
     if attempt[1]:app.skip_combat=true
   elif flash_shown and app.world.visible:
    old_health_shown=old_health_shown or is_equal_approx(app.unit_nodes[lyra.id].hp_ratio,float(rows[0].before)/lyra.max_hp)
    seals_shown=seals_shown or (observed_seal(app,game.GroupStaff.ART,game.pos(lyra)) and observed_seal(app,game.GroupStaff.ART,game.pos(oren)))
   if is_instance_valid(app.reward_panel):app.reward_panel.request_continue()
  assert(not app.busy and app.world.visible and not app.stage.visible and not app.stage.has_node("GatherLightFlash"))
  assert(cast_shown and flash_shown and (not seals_shown if attempt[1] else old_health_shown and seals_shown))
  assert(game.rng.state==rng and caster.xp==xp+30 and caster.acted)
  assert(is_equal_approx(app.unit_nodes[lyra.id].hp_ratio,float(lyra.hp)/lyra.max_hp))
  assert(game.rewind.use(game))
  assert(game.pos(member(game,caster.id))==Drills.MILL_GATHER[caster.id] and member(game,"lyra").hp==rows[0].before)
  assert(member(game,caster.id).weapon_uses[caster.item]==2 and not member(game,caster.id).acted)
 await Shutdown.dispose(app)
 print("PASS: Meret and Linnet cast Gather light alone, then both seals open on the tactical map. Skip settles the same saved healing and costs")

func verify_compact_forecast(app,command: Button):
 var panel=app.ui.find_child("StaffForecast",true,false)
 assert(panel!=null and panel.size.x<=576 and panel.size.y<=424)
 var focus=app.get_viewport().gui_get_focus_owner()
 assert(focus is Button and focus.text=="Return to battle")
 for extent in [Vector2(900,690),Vector2(720,640)]:
  app.ui.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
  app.ui.size=extent
  await process_frame;await process_frame
  assert(Rect2(Vector2.ZERO,extent).encloses(panel.get_global_rect()))
  assert(panel.get_global_rect().encloses(command.get_global_rect()) and panel.get_global_rect().encloses(focus.get_global_rect()))
 app.ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 await process_frame

func verify_latch_staff():
 var app=load("res://main.tscn").instantiate();app.settings_path=""
 app.save_path=Shutdown.staff_fixture_save("latch-staff")
 root.add_child(app);await process_frame
 var canon=app.roads_between_campaign()
 var game=Rules.new(canon.content);app.game=game;app.story=canon.story
 assert(Drills.start(game,"latch_staff",137))
 var previous=game.save_data("battle").duplicate(true)
 previous.campaign_id="15c590082d190352ebfb1dc8d1466b29053112dba8811ee827e8ae3146c1874b"
 assert(game.restore_save(previous)=="battle")
 var caster=member(game,"ivo");var ally=member(game,"lyra")
 var sites=game.StaffArts.latch_targets(game,caster)
 assert(sites.size()==1 and sites[0].id=="petitioners_gate" and game.can_heal(caster,ally))
 var site=sites[0];var gate=game.Winch.point(site.opens_tile)
 assert(game.terrain(gate)=="#" and gate not in game.reachable(ally))
 caster.x=5;caster.y=5
 assert(game.release_latch(caster,site).is_empty() and not caster.acted and caster.weapon_uses[caster.item]==1)
 caster.x=6;caster.y=6
 game.trials.flags.engineering=false
 assert(game.release_latch(caster,site).is_empty() and game.can_heal(caster,ally))
 game.trials.flags.engineering=true
 var rng=game.rng.state
 app.preferences.values.auto_end=false;app.make_map();app.show_battle()
 var gate_node="CouncilSideGate_"+site.id
 assert(app.world.has_node(gate_node) and not app.world.get_node(gate_node).get_meta("gate_open"))
 app.click_tile(game.pos(caster));app.side.find_child("OpenLatchStaff",true,false).pressed.emit();await process_frame
 var button=app.ui.find_child("OpenGate_petitioners_gate",true,false)
 assert(app.screen=="staff_arts" and button!=null)
 await verify_compact_forecast(app,button)
 button.pressed.emit()
 var resumed=Rules.new(canon.content)
 assert(resumed.load_game(app.save_path)=="battle" and resumed.terrain(gate)=="p" and member(resumed,"ivo").acted)
 assert(member(resumed,"ivo").weapon_uses[caster.item]==0 and game.rng.state==rng)
 assert(game.terrain(gate)=="p" and gate in game.reachable(ally) and game.release_latch(caster,site).is_empty())
 var marked_gate=false;var deadline=Time.get_ticks_msec()+5000
 while app.screen!="dialogue" and Time.get_ticks_msec()<deadline:
  await process_frame
  marked_gate=marked_gate or observed_seal(app,game.StaffArts.LATCH_ART,gate)
 assert(marked_gate and app.screen=="dialogue" and app.world.get_node(gate_node).get_meta("gate_open"))
 app.finish_dialogue()
 while app.busy and Time.get_ticks_msec()<deadline:
  await process_frame
  if is_instance_valid(app.reward_panel):app.reward_panel.request_continue()
 assert(app.screen=="battle" and not app.busy)
 game.start_battle()
 assert(game.terrain(gate)=="#" and game.site_scene_token(site) not in game.story_seen)
 var save_path=app.save_path
 assert(Drills.start(game,"latch_staff",137));app.make_map();app.show_battle()
 caster=member(game,"ivo");app.click_tile(game.pos(caster));app.show_latch_staff()
 app.save_path=save_path+"-missing/record.json"
 await app.cast_latch_staff(site)
 assert(app.save_failed and app.screen=="battle" and app.world.get_node(gate_node).get_meta("gate_open"))
 app.save_path=save_path
 await app.retry_action_save()
 assert(not app.save_failed and resumed.load_game(save_path)=="battle" and resumed.terrain(gate)=="p")
 await Shutdown.dispose(app)
 print("PASS: Release latch opens the selected gate at range, saves wear and the shared passage before playback, preserves the story, and restores the lock on retry")

func verify_charter_latch():
 var app=load("res://main.tscn").instantiate();app.settings_path=""
 app.save_path=Shutdown.staff_fixture_save("charter-latch")
 root.add_child(app);await process_frame
 var canon=app.roads_between_campaign()
 var game=Rules.new(canon.content);app.game=game;app.story=canon.story
 app.preferences.values.character_models="revised";app.preferences.values.auto_end=false
 assert(Drills.start(game,"charter_transfers",73))
 for id in ["recruit_meret","recruit_linnet"]:
  for promotion in ["","luminary","wayfarer"]:
   var form=member(game,id).merged({"item":game.StaffArts.LATCH_ITEM,"promotion":promotion},true)
   var actor=app.make_fighter(form,Vector3.ZERO)
   assert(actor is Imported and actor.select_staff_clip(StaffMotion.LATCH))
   var rig=actor.model.get_node("Rig/Armature/Skeleton3D")
   var wrist=rig.find_bone("hand_l")
   var boots=[rig.find_bone("foot_l"),rig.find_bone("foot_r")]
   actor.player.play(StaffMotion.LATCH);actor.player.seek(0,true);actor.refresh_skeleton()
   var rest=rig.get_bone_global_pose(wrist).origin
   var feet=boots.map(func(boot):return rig.get_bone_global_pose(boot).origin)
   for time in [StaffMotion.PREPARED,StaffMotion.RELEASED,StaffMotion.FINISH]:
    actor.player.seek(time,true);actor.refresh_skeleton()
    var hand=rig.get_bone_global_pose(wrist).origin
    for index in boots.size():assert(feet[index].distance_to(rig.get_bone_global_pose(boots[index]).origin)<.005)
    if time==StaffMotion.PREPARED:assert(hand.distance_to(rest)>.14)
    elif time==StaffMotion.RELEASED:assert((hand.y>1.15)==(id=="recruit_linnet"))
    else:assert(hand.distance_to(rest)<.005)
   actor.queue_free();await process_frame
 for mode in ["all","map","skip"]:
  app.preferences.values.combat="map" if mode=="map" else "all"
  assert(Drills.start(game,"steps_procession_gate",137))
  app.make_map();app.show_battle()
  var caster=member(game,"recruit_linnet")
  var sites=game.StaffArts.latch_targets(game,caster)
  assert(sites.size()==1)
  var site=sites[0];var gate=game.Winch.point(site.opens_tile)
  assert(game.terrain(gate)=="#" and game.distance(caster,{"x":gate.x,"y":gate.y})==3)
  var field_size=app.camera.size
  app.click_tile(game.pos(caster));app.side.get_node("OpenLatchStaff").pressed.emit()
  var command=app.ui.find_child("OpenGate_"+site.id,true,false)
  command.pressed.emit()
  var saved=Rules.new(canon.content)
  assert(saved.load_game(app.save_path)=="battle" and saved.terrain(gate)=="p")
  assert(member(saved,caster.id).acted and member(saved,caster.id).weapon_uses[caster.item]==0)
  var cast_seen=false;var seal_seen=false
  var deadline=Time.get_ticks_msec()+8000
  while app.busy and Time.get_ticks_msec()<deadline:
   await process_frame
   var flash=app.stage.get_node_or_null("LatchStaffFlash/StaffInvocation")
   if flash!=null:
    var actors=app.stage.get_children().filter(func(node):return node is Imported)
    assert(actors.size()==1 and actors[0].poses.cast.clip==StaffMotion.LATCH)
    assert(flash.global_position.is_equal_approx(actors[0].socket_position("projectile")))
    var frame=app.camera.get_viewport().get_visible_rect().grow(-10)
    for name in ["gaze","projectile"]:
     assert(frame.has_point(app.camera.unproject_position(actors[0].socket_position(name))))
    cast_seen=true
    if mode=="skip":app.skip_combat=true
   if app.world.visible:
    var marked=observed_seal(app,game.StaffArts.LATCH_ART,gate)
    if marked:
     var panel=app.world.get_node("CouncilSideGate_"+site.id)
     assert(not panel.get_meta("gate_open"))
     assert(app.pieces.has_node("MapHeal/StaffInvocation")== (mode=="map"))
     assert(app.camera.size<field_size*.55 if cast_seen else is_equal_approx(app.camera.size,field_size))
     if cast_seen:assert(absf(app.camera.basis.z.dot(panel.global_basis.z.normalized()))>.8)
    seal_seen=seal_seen or marked
   if app.screen=="dialogue":app.finish_dialogue()
   if is_instance_valid(app.reward_panel):app.reward_panel.request_continue()
  assert(not app.busy and not app.stage.visible and cast_seen==(mode!="map") and seal_seen==(mode!="skip"))
  assert(is_equal_approx(app.camera.size,field_size))
  assert(app.world.get_node("CouncilSideGate_"+site.id).get_meta("gate_open"))
 await Shutdown.dispose(app)
 print("PASS: Meret and Linnet open the latch with distinct gestures on all six outfits. The procession gate saves before playback and opens after the cast, in Quick Map, and on Skip.")

func verify_rivet_staff():
 var app=load("res://main.tscn").instantiate();app.settings_path=""
 app.save_path=Shutdown.staff_fixture_save("rivet-staff")
 root.add_child(app);await process_frame
 var canon=app.roads_between_campaign()
 var game=Rules.new(canon.content);app.game=game;app.story=canon.story
 assert(Drills.start(game,"rivet_staff",73))
 var caster=member(game,"ivo");var lyra=member(game,"lyra");var sera=member(game,"sera")
 var art=game.StaffArts;var gear=game.item_for(caster)
 assert(gear.id==art.RIVET_ITEM and game.Wear.capacity(game,gear)==3 and game.Wear.remaining(game,caster,gear)==1)
 assert(game.can_heal(caster,lyra) and art.name_for(game,caster)==art.RIVET_ART)
 var choices=art.repair_choices(game,caster,sera)
 assert(sera.item=="scout_bow" and choices.size()==1 and choices[0].item.id=="longbow" and choices[0].before==0 and choices[0].after==4)
 game.trials.flags.convoy=false
 assert(art.repair_choices(game,caster,sera).is_empty() and art.repair_choices(game,caster,lyra).size()==1)
 game.trials.flags.convoy=true;game.trials.flags.durability=false
 assert(art.repair_choices(game,caster,lyra).is_empty() and game.can_heal(caster,lyra))
 game.trials.flags.durability=true
 assert(art.resolve(game,caster,sera,game.pos(sera),"scout_bow").is_empty() and not caster.acted)
 var old_pos=game.pos(sera);sera.y+=2
 assert(art.resolve(game,caster,sera,game.pos(sera),"longbow").is_empty() and not caster.acted)
 sera.y=old_pos.y
 game.Supply.add(game,sera,{"id":art.RIVET_ITEM,"uses":1})
 assert(art.repair_choices(game,caster,sera).size()==1)
 game.Supply.remove(game,sera,art.RIVET_ITEM)
 app.preferences.values.auto_end=false;app.preferences.values.combat="map"
 app.make_map();app.show_battle()
 var model=app.make_fighter(caster,Vector3(36,0,0))
 assert(model is Imported and model.model.get_meta("company_art", "")=="ivo")
 assert(not model.find_children("RivetJaw*","Node3D",true,false).is_empty())
 assert(model.select_staff_clip(StaffMotion.RIVET) and model.poses.cast.clip==StaffMotion.RIVET)
 model.queue_free()
 var rng=game.rng.state
 app.click_tile(game.pos(caster));app.side.find_child("OpenStaffInvocation",true,false).pressed.emit();await process_frame
 var open=app.ui.find_child("Repair_sera_longbow",true,false)
 var other=app.ui.find_child("Repair_lyra_tempered_sword",true,false)
 assert(app.screen=="staff_arts" and open.text.contains("0 to 4") and other.text.contains("1 to 5"))
 open.pressed.emit()
 var saved=Rules.new(canon.content)
 assert(saved.load_game(app.save_path)=="battle")
 assert(member(saved,"sera").weapon_uses.longbow==4 and member(saved,"ivo").weapon_uses[gear.id]==0 and member(saved,"ivo").acted)
 assert(game.rng.state==rng and member(saved,"lyra").hp==lyra.max_hp-8 and member(saved,"lyra").weapon_uses.tempered_sword==1)
 var deadline=Time.get_ticks_msec()+5500
 while app.busy and Time.get_ticks_msec()<deadline:
  await process_frame
  if is_instance_valid(app.reward_panel):app.reward_panel.request_continue()
 assert(not app.busy and not app.stage.visible and game.ready_equipment(sera,"longbow"))
 var bow_model=app.make_fighter(sera,Vector3(36,0,0))
 var bow_grip=bow_model.find_child("BowGrip",true,false)
 var contact=CombatHeal.repair_contact(bow_model,"bow",true)
 assert(bow_grip!=null and bow_grip.global_position.is_equal_approx(contact))
 assert(CombatHeal.repair_contact(bow_model,"bow",false).distance_to(contact)>.1)
 bow_model.queue_free()
 assert(Drills.start(game,"rivet_staff",73))
 caster=member(game,"ivo");sera=member(game,"sera")
 sera.pack.erase("longbow");sera.weapon_uses.longbow=11
 var capped=art.resolve(game,caster,sera,game.pos(sera),"longbow")
 assert(capped.repair.after==capped.repair.capacity and capped.repair.after-capped.repair.before==1)
 assert("longbow" in sera.pack and not sera.weapon_uses.has("longbow"))
 var sword_model=app.make_fighter(member(game,"lyra"),Vector3(36,0,0))
 var blade: PackedVector3Array=sword_model.weapon_trail_points()
 assert(blade.size()==2 and CombatHeal.repair_contact(sword_model,"sword",true).is_equal_approx(blade[0].lerp(blade[1],.34)))
 sword_model.queue_free()
 var effect=CombatHeal.new();app.stage.add_child(effect)
 var motion=effect.play(Vector3.UP,contact,contact-Vector3.UP,0,CombatHeal.PALE_TINT,CombatHeal.REPAIR)
 await effect.arrived
 assert(effect.glow.global_position.is_equal_approx(contact) and effect.motes.size()==6 and not effect.seal.visible)
 await motion.finished
 await process_frame
 assert(not is_instance_valid(effect))
 assert(Drills.start(game,"rivet_staff",73))
 caster=member(game,"ivo");lyra=member(game,"lyra")
 app.preferences.values.combat="all"
 app.make_map();app.show_battle()
 app.click_tile(game.pos(caster));app.side.find_child("OpenStaffInvocation",true,false).pressed.emit();await process_frame
 app.ui.find_child("Repair_lyra_tempered_sword",true,false).pressed.emit()
 assert(saved.load_game(app.save_path)=="battle" and member(saved,"ivo").weapon_uses[gear.id]==0)
 assert(member(saved,"lyra").weapon_uses.tempered_sword==5)
 var original: StandardMaterial3D
 var saw_spent=false;var saw_dim=false
 deadline=Time.get_ticks_msec()+9000
 while app.busy and Time.get_ticks_msec()<deadline:
  await process_frame
  if is_instance_valid(app.reward_panel):app.reward_panel.request_continue()
  var hud=app.ui.get_node_or_null("CombatHUD")
  var crystal=app.stage.find_child("StaffCrystal",true,false) as MeshInstance3D
  if hud==null or crystal==null:continue
  var material=crystal.get_active_material(0) as StandardMaterial3D
  if original==null:original=material
  if not hud.records.ivo.weapon.text.begins_with("Spent · "):
   assert(material==original and material.emission_energy_multiplier>0)
   continue
  saw_spent=true
  if material!=original:
   assert(original.emission_energy_multiplier>0)
   if material.emission_energy_multiplier<.02:saw_dim=true
 assert(not app.busy and saw_spent and saw_dim and not app.stage.visible)
 assert(game.Wear.remaining(game,caster,gear)==0 and lyra.weapon_uses.tempered_sword==5)
 await Shutdown.dispose(app)
 print("PASS: Rivet’s final treatment saves first, then marks the HUD and dims only the spent staff crystal")
 print("PASS: Mend gear repairs equipped or packed equipment, costs its charge and action, caps at full uses, keeps the pack copy and saves before playback")

func verify_lantern_staff():
 var app=load("res://main.tscn").instantiate();app.settings_path=""
 app.save_path=Shutdown.staff_fixture_save("lantern-staff")
 root.add_child(app);await process_frame
 var canon=app.roads_between_campaign()
 var game=Rules.new(canon.content);app.game=game;app.story=canon.story
 assert(Drills.start(game,"lantern_staff",73))
 var caster=member(game,"ivo");var lyra=member(game,"lyra")
 var art=game.StaffArts;var item=game.item_for(caster);var aim=Vector2i(8,4);var hidden=Vector2i(11,4)
 assert(item.id==art.LANTERN_ITEM and game.can_heal(caster,lyra) and game.Wear.remaining(game,caster,item)==3)
 var targets=art.lantern_targets(game,caster)
 assert(not game.Fog.known(game,aim) and not game.Fog.known(game,hidden) and hidden in targets[aim])
 assert(not targets.has(Vector2i(10,4)) and not art.kindle(game,caster,Vector2i(10,4)) and not caster.acted)
 game.trials.flags.fog=false;assert(art.lantern_targets(game,caster).is_empty() and game.can_heal(caster,lyra))
 game.trials.flags.fog=true
 app.preferences.values.auto_end=false;app.make_map();app.show_battle()
 var model=app.make_fighter(caster,Vector3(36,0,0))
 assert(model is Imported and not model.find_children("LanternHood","MeshInstance3D",true,false).is_empty())
 model.queue_free()
 game.trials.flags.tactical_rewind=true;game.rewind.begin_phase(game)
 var before=game.save_data("battle").duplicate(true);var visible_before=game.Fog.sight(game)
 app.click_tile(game.pos(caster));var action=app.side.find_child("OpenLanternStaff",true,false)
 assert(action!=null and not action.disabled)
 action.pressed.emit();app.click_tile(aim)
 assert(app.markers.has_node("LanternPreviewArea") and not app.markers.has_node("StaffLights"))
 assert(app.side.find_child("LanternPreview",true,false).text.begins_with("Reveal %d "%targets[aim].size()))
 assert(game.save_data("battle")==before and not game.Fog.known(game,hidden))
 app.cancel_scout_staff();assert(app.selected==caster and game.save_data("battle")==before)
 app.side.find_child("OpenLanternStaff",true,false).pressed.emit()
 app.click_tile(aim);app.activate_map_cursor()
 var resumed=Rules.new(canon.content)
 assert(resumed.load_game(app.save_path)=="battle" and resumed.staff_lights==[aim] and member(resumed,"ivo").acted)
 assert(game.Wear.remaining(game,caster,item)==2 and game.rng.state==int(before.rng) and lyra.hp==member(resumed,"lyra").hp)
 assert(resumed.Fog.known(resumed,hidden) and resumed.Fog.sight(resumed).size()-visible_before.size()==targets[aim].size())
 assert(not art.kindle(game,caster,aim))
 var marked_tile=false;var deadline=Time.get_ticks_msec()+4500
 while app.busy and Time.get_ticks_msec()<deadline:
  await process_frame
  marked_tile=marked_tile or observed_seal(app,art.LANTERN_ART,aim)
  if is_instance_valid(app.reward_panel):app.reward_panel.request_continue()
 assert(marked_tile and not app.busy and not app.stage.visible and app.markers.has_node("StaffLights") and not app.markers.has_node("LanternPreviewArea"))
 var recalled=Rules.new(canon.content)
 assert(recalled.load_game(app.save_path)=="battle" and recalled.rewind.use(recalled))
 assert(recalled.staff_lights.is_empty() and recalled.Wear.remaining(recalled,member(recalled,"ivo"),item)==3)
 resumed.begin_enemy_phase();assert(resumed.Fog.known(resumed,hidden) and resumed.staff_lights==[aim])
 var saved=resumed.save_data("battle").duplicate(true)
 for invalid in [[[8,4],[8,4]],[[8.5,4]],[[8,"4"]],[[999,4]]]:
  saved.staff_lights=invalid;assert(not resumed.valid_save(saved))
 resumed.next_player_turn()
 assert(not resumed.Fog.known(resumed,hidden) and resumed.staff_lights.is_empty() and not resumed.save_data("battle").has("staff_lights"))
 game.start_battle();assert(game.staff_lights.is_empty())
 await Shutdown.dispose(app)
 print("PASS: Kindle light previews unknown ground without revealing units, spends and saves one staff use before its stationary cast, and clears the light at the next player phase")

func verify_charter_lanterns():
 var app=load("res://main.tscn").instantiate();app.settings_path=""
 app.save_path=Shutdown.staff_fixture_save("charter-lanterns")
 root.add_child(app);await process_frame
 var canon=app.roads_between_campaign()
 var game=Rules.new(canon.content);app.game=game;app.story=canon.story
 app.preferences.values.combat="player";app.preferences.values.character_models="revised"
 app.preferences.values.auto_end=false
 assert(Drills.start(game,"charter_lanterns",73))
 var gestures=[]
 for id in ["recruit_meret","recruit_linnet"]:
  for promotion in ["","luminary","wayfarer"]:
   var form=member(game,id).merged({"promotion":promotion},true)
   var actor=app.make_fighter(form,Vector3.ZERO)
   assert(actor is Imported and actor.select_staff_clip(StaffMotion.LANTERN))
   var rig=actor.model.get_node("Rig/Armature/Skeleton3D")
   var hand=rig.find_bone("hand_l")
   var boots=["foot_l","foot_r"].map(func(bone):return rig.find_bone(bone))
   actor.player.play(StaffMotion.LANTERN);actor.player.seek(0,true)
   var home=rig.get_bone_global_pose(hand).origin
   var feet=boots.map(func(boot):return rig.get_bone_global_pose(boot).origin)
   for sample in range(12):
    actor.player.seek(StaffMotion.FINISH*sample/11.0,true);actor.refresh_skeleton()
    for index in boots.size():assert(rig.get_bone_global_pose(boots[index]).origin.distance_to(feet[index])<.005)
   assert(rig.get_bone_global_pose(hand).origin.distance_to(home)<.005)
   actor.player.seek(StaffMotion.RELEASED,true);actor.refresh_skeleton()
   var release=rig.get_bone_global_pose(hand).origin
   assert(release.distance_to(home)>.22)
   if promotion.is_empty():gestures.append(release)
   actor.queue_free();await process_frame
 assert(gestures[0].distance_to(gestures[1])>.18)

 for attempt in [["recruit_meret",Vector2i(8,4),false],["recruit_linnet",Vector2i(9,4),true]]:
  assert(Drills.start(game,"charter_lanterns",73))
  var caster=member(game,attempt[0]);var aim: Vector2i=attempt[1];var skip: bool=attempt[2]
  var hidden=game.living("enemy").filter(func(unit):return unit.name=="Gallery bow")[0]
  assert(not game.Fog.known(game,game.pos(hidden)))
  app.make_map();app.show_battle();app.click_tile(game.pos(caster))
  app.side.find_child("OpenLanternStaff",true,false).pressed.emit()
  app.click_tile(aim);app.activate_map_cursor()
  var saved=Rules.new(canon.content)
  assert(saved.load_game(app.save_path)=="battle" and saved.staff_lights==[aim])
  assert(saved.Wear.remaining(saved,member(saved,caster.id),saved.item_for(caster))==2)
  var flash_seen=false;var seal_seen=false;var spread_seen=false;var deadline=Time.get_ticks_msec()+7000
  while app.busy and Time.get_ticks_msec()<deadline:
   await process_frame
   if app.busy and app.world.visible:
    assert(app.markers.get_node("UnscoutedGround").is_visible_in_tree())
   var flash=app.stage.get_node_or_null("KindleLightFlash/StaffInvocation")
   if flash!=null:
    var actors=app.stage.get_children().filter(func(node):return node is Imported)
    assert(actors.size()==1 and actors[0].poses.cast.clip==StaffMotion.LANTERN)
    assert(flash.global_position.is_equal_approx(actors[0].socket_position("projectile")))
    assert(not app.unit_nodes[hidden.id].visible)
    flash_seen=true
    if skip:app.skip_combat=true
   if observed_seal(app,game.StaffArts.LANTERN_ART,aim):
    seal_seen=true
    assert(not app.unit_nodes[hidden.id].visible and not app.pieces.has_node("MapHeal/StaffInvocation"))
   var spread=app.markers.get_node_or_null(NodePath(game.Fog.WASH_REVEAL))
   if spread!=null:
    spread_seen=true
    assert(seal_seen and not app.unit_nodes[hidden.id].visible)
    assert(spread.material_override.get_shader_parameter("wash_origin")==Vector2(aim))
   if is_instance_valid(app.reward_panel):app.reward_panel.request_continue()
  assert(not app.busy and app.world.visible and not app.stage.visible)
  assert(flash_seen and seal_seen!=skip and spread_seen!=skip and app.unit_nodes[hidden.id].visible)
  assert(not app.markers.has_node(NodePath(game.Fog.WASH_REVEAL)))
  assert(app.markers.has_node("StaffLights") and not app.stage.has_node("KindleLightFlash"))
  assert(game.rewind.use(game) and game.staff_lights.is_empty() and not game.Fog.known(game,game.pos(hidden)))
 await Shutdown.dispose(app)
 print("PASS: both Charter Lantern gestures, all six outfits, planted feet, staff-crown light, fog held through the map cue, one saved use, Skip and phase recall")

func verify_mirror_staff():
 var app=load("res://main.tscn").instantiate()
 app.settings_path="";app.save_path=Shutdown.staff_fixture_save("mirror-staff")
 root.add_child(app);await process_frame
 var charter=app.roads_between_campaign()
 var game=Rules.new(charter.content);app.game=game;app.story=charter.story
 assert(Drills.start(game,"mirror_staff",73))
 var ivo=member(game,"ivo");var lyra=member(game,"lyra")
 var decoy=game.Decoy;var item=game.item_for(ivo)
 var aim=Vector2i(9,4)
 assert(item.id==game.StaffArts.MIRROR_ITEM and game.can_heal(ivo,lyra))
 assert(decoy.targets(game,ivo).has(aim) and not decoy.targets(game,ivo).has(game.pos(lyra)))
 assert(decoy.targets(game,ivo).keys().all(func(point):return game.Fog.known(game,point)))
 assert(not decoy.raise(game,ivo,Vector2i(99,99)) and not ivo.acted)
 game.trials.flags.staff_arts=false
 assert(decoy.targets(game,ivo).is_empty() and game.can_heal(ivo,lyra))
 game.trials.flags.staff_arts=true
 var sight=game.Fog.sight(game);var opening=game.save_data("battle").duplicate(true)
 app.preferences.values.auto_end=false
 app.make_map();app.show_battle();app.click_tile(game.pos(ivo))
 app.side.get_node("OpenMirrorStaff").pressed.emit()
 assert(app.side.get_node("ConfirmMirrorStaff").disabled)
 app.click_tile(aim);app.side.get_node("ConfirmMirrorStaff").pressed.emit()
 assert(app.busy and game.field_decoy==aim and ivo.acted)
 var resume=Rules.new(charter.content)
 assert(resume.load_game(app.save_path)=="battle" and resume.field_decoy==aim)
 assert(resume.Wear.remaining(resume,member(resume,"ivo"),item)==2 and resume.Fog.sight(resume)==sight)
 assert(not resume.occupied_tiles().has(aim) and resume.units.size()==opening.units.size())
 assert(decoy.targets(game,ivo).is_empty())
 while app.busy:
  await process_frame
  if is_instance_valid(app.reward_panel):app.reward_panel.request_continue()
 assert(app.pieces.has_node("MirrorDecoy") and not app.stage.visible)
 assert(app.pieces.get_node("MirrorDecoy/Reflection").texture!=null)
 app.terrain_card.inspect(game,aim,ivo)
 assert(app.terrain_card.detail.text.contains("Decoy"))
 var data=resume.save_data("battle").duplicate(true)
 for point in [[99,4],[9.5,4],[9,"4"],null]:
  var malformed=data.duplicate(true);malformed.field_decoy=point
  assert(not resume.valid_save(malformed))
 var recalled=Rules.new(charter.content)
 assert(recalled.restore_save(data.duplicate(true))=="battle" and recalled.rewind.use(recalled))
 assert(recalled.field_decoy==decoy.EMPTY and not member(recalled,"ivo").acted and recalled.Wear.remaining(recalled,member(recalled,"ivo"),item)==3)
 var idle=Rules.new(charter.content)
 assert(idle.restore_save(data.duplicate(true))=="battle")
 idle.begin_enemy_phase();idle.next_player_turn()
 assert(idle.field_decoy==decoy.EMPTY and not idle.save_data("battle").has("field_decoy"))
 var control=Rules.new(charter.content)
 assert(control.restore_save(opening)=="battle")
 control.begin_enemy_phase()
 var tactics=Tactics.new()
 var plain_foe=control.living("enemy").filter(func(enemy):return enemy.name=="Torchrush crew")[0]
 assert(tactics.plan(control,plain_foe).action=="attack")
 resume.begin_enemy_phase()
 var enemy=resume.living("enemy").filter(func(foe):return foe.name=="Torchrush crew")[0]
 var commander=resume.living("enemy").filter(func(foe):return foe.get("boss",false))[0]
 assert(tactics.plan(resume,commander).action!="strike_decoy")
 var choice=tactics.plan(resume,enemy)
 var captain=member(resume,"lyra");var before_hp=captain.hp
 var enemy_wear=resume.Wear.remaining(resume,enemy,resume.item_for(enemy))
 assert(choice.action=="strike_decoy" and choice.position!=resume.pos(enemy))
 assert(tactics.apply_plan(resume,enemy,choice).is_empty() and choice.hit_decoy==aim)
 assert(resume.field_decoy==decoy.EMPTY and enemy.acted and captain.hp==before_hp)
 assert(resume.Wear.remaining(resume,enemy,resume.item_for(enemy))==enemy_wear-1)
 await Shutdown.dispose(app)
 print("PASS: Raise decoy aims at scouted ground, preserves ordinary healing, saves its use and illusion before playback, diverts one legal strike, and expires or recalls cleanly")

func verify_charter_mirror():
 var app=load("res://main.tscn").instantiate();app.settings_path=""
 app.save_path=Shutdown.staff_fixture_save("charter-mirror")
 root.add_child(app);await process_frame
 var canon=app.roads_between_campaign()
 var game=Rules.new(canon.content);app.game=game;app.story=canon.story
 app.preferences.values.character_models="revised";app.preferences.values.auto_end=false
 var art=game.StaffArts
 var tile=Vector2i(8,4)
 assert(Drills.start(game,"charter_mirror",73) and art.preview_name(art.MIRROR_ITEM)==art.MIRROR_ART)
 for id in ["recruit_meret","recruit_linnet"]:
  for promotion in ["","luminary","wayfarer"]:
   var actor=app.make_fighter(member(game,id).merged({"promotion":promotion},true),Vector3.ZERO)
   assert(actor is Imported and actor.select_staff_clip(StaffMotion.MIRROR))
   var rig=actor.model.get_node("Rig/Armature/Skeleton3D")
   var wrist=rig.find_bone("hand_l")
   var boots=[rig.find_bone("foot_l"),rig.find_bone("foot_r")]
   actor.player.play(StaffMotion.MIRROR);actor.player.seek(0,true);actor.refresh_skeleton()
   var feet=boots.map(func(boot):return rig.get_bone_global_pose(boot).origin)
   actor.player.seek(StaffMotion.PREPARED,true);actor.refresh_skeleton()
   var prepared=rig.get_bone_global_pose(wrist).origin
   actor.player.seek(StaffMotion.RELEASED,true);actor.refresh_skeleton()
   var released=rig.get_bone_global_pose(wrist).origin
   assert((released.y>prepared.y)==(id=="recruit_meret") and released.distance_to(prepared)>.14)
   for index in boots.size():assert(feet[index].distance_to(rig.get_bone_global_pose(boots[index]).origin)<.005)
   actor.queue_free();await process_frame
 var filmed={}
 for mode in ["meret","linnet","map","skip"]:
  assert(Drills.start(game,"charter_mirror",73))
  var caster=member(game,"recruit_linnet" if mode=="linnet" else "recruit_meret")
  var wear=game.Wear.remaining(game,caster,game.item_for(caster))
  app.preferences.values.combat="map" if mode=="map" else "all"
  app.make_map();app.show_battle()
  var wide_size=app.camera.size
  app.click_tile(game.pos(caster))
  app.side.get_node("OpenMirrorStaff").pressed.emit()
  var prepared: Node3D
  if mode!="skip":
   for frame in 15:await process_frame
   prepared=app.forecast_fighters.get(caster.id)
   assert((prepared is Imported)==(mode!="map"))
  if mode=="meret":
   var canceled=prepared
   app.cancel_scout_staff()
   assert(app.forecast_fighters.is_empty() and canceled.is_queued_for_deletion())
   assert(game.field_decoy==game.Decoy.EMPTY and not caster.acted)
   app.side.get_node("OpenMirrorStaff").pressed.emit()
   for frame in 15:await process_frame
   prepared=app.forecast_fighters.get(caster.id)
   assert(not is_instance_valid(canceled) and prepared is Imported)
  app.click_tile(tile);app.side.get_node("ConfirmMirrorStaff").pressed.emit()
  var saved=Rules.new(canon.content)
  assert(saved.load_game(app.save_path)=="battle" and saved.field_decoy==tile)
  assert(member(saved,caster.id).acted and member(saved,caster.id).weapon_uses[caster.item]==wear-1)
  assert(not app.pieces.has_node("MirrorDecoy"))
  var cast_seen=false;var rising=false
  var deadline=Time.get_ticks_msec()+9000
  while app.busy and Time.get_ticks_msec()<deadline:
   await process_frame
   if app.stage.has_node("MirrorStaffFlash/StaffInvocation"):
    var actors=app.stage.get_children().filter(func(node):return node is Imported)
    assert(actors.size()==1 and actors[0].poses.cast.clip==StaffMotion.MIRROR)
    if is_instance_valid(prepared):assert(actors[0]==prepared)
    assert(not app.pieces.has_node("MirrorDecoy"))
    cast_seen=true
    if mode=="skip":app.skip_combat=true
   var reflection=app.pieces.get_node_or_null("MirrorDecoy")
   if is_instance_valid(reflection) and reflection.scale.y>.12 and reflection.scale.y<.95:
    assert(observed_seal(app,art.MIRROR_ART,tile))
    if mode!="map":assert(app.camera.size<wide_size*.5)
    rising=true
   if is_instance_valid(app.reward_panel):app.reward_panel.request_continue()
  assert(not app.busy and not app.stage.visible and is_equal_approx(app.camera.size,wide_size))
  assert(cast_seen==(mode!="map") and rising==(mode!="skip"))
  var standing=app.pieces.get_node("MirrorDecoy")
  assert(standing.position.is_equal_approx(app.map_position(tile)) and standing.scale.is_equal_approx(Vector3.ONE))
  var result=JSON.parse_string(JSON.stringify(game.save_data("battle")))
  if mode=="meret":filmed=result
  elif mode in ["map","skip"]:assert(result==filmed)
 await Shutdown.dispose(app)
 print("PASS: both Charter Mirror gestures plant their feet across all outfits. The map reflection follows the seal and Skip preserves the same saved decoy.")
