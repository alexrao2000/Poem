extends SceneTree
const Shutdown=preload("helpers/game_shutdown.gd")
const Rules=preload("res://scripts/rules.gd")
func _initialize():call_deferred("run")
func run():
 var g=Rules.new();var original=g.roster[0]
 assert(g.promotions.size()==16)
 assert(not g.promote(original,"dawnblade"),"Training requires level ten")
 original.level=10;var before=original.duplicate(true);var rng=g.rng.state
 assert(not g.promote(original,"bastion"),"Cannot choose another base class's path")
 assert(g.promote(original,"dawnblade"),"Eligible recruit promotes")
 assert(original.level==10 and original.xp==before.xp and original.item==before.item,"Promotion retains experience and equipment")
 assert(original.speed==before.speed+3 and original.max_hp==before.max_hp+2 and original.hp==before.hp+2)
 assert(g.class_name_for(original)=="Dawnblade" and original.job=="Vanguard","Presentation title retains base job identity")
 assert(not g.promote(original,"standard_bearer"),"Cannot repeat or switch a chosen path")
 assert(g.rng.state==rng,"Training never consumes combat randomness")
 for path in g.promotions:
  var campaign=Rules.new();campaign.chapter=11
  var unit=campaign.roster.filter(func(u):return u.job==path.base)[0];unit.level=10
  var previous=unit.duplicate(true)
  assert(campaign.promotion_options(unit).size()==2)
  assert(campaign.promote(unit,path.id))
  for key in ["max_hp","pow","defense","speed","move"]:
   assert(unit[key]==previous[key]+path.bonuses.get(key,0),"Data-driven gain applies exactly once")
  campaign.deployed=[unit.id];campaign.start_battle()
  var battle=campaign.living("player")[0]
  assert(battle.promotion==path.id and battle.move==unit.move,"Deployment preserves promoted attributes")
  assert(campaign.valid_save(campaign.save_data("battle")),"Every promoted path creates a valid save")
  var restored=Rules.new();assert(restored.import_code(campaign.export_code("battle"))=="battle")
  assert(restored.living("player")[0].promotion==path.id,"Promotion survives portable save")
  campaign.finish_chapter();assert(unit.promotion==path.id,"Chapter progression retains selected path")
 var capped_game=Rules.new();var capped_unit=capped_game.roster[0];capped_unit.level=99
 for key in Rules.STAT_CAPS:capped_unit[key]=Rules.STAT_CAPS[key]
 capped_unit.hp=900
 var preview=capped_game.promotion_gains(capped_unit,"standard_bearer")
 assert(preview.max_hp==0 and preview.pow==0 and preview.defense==0)
 assert(capped_game.promote(capped_unit,"standard_bearer") and capped_unit.hp==900,"Training only grants actual capped stat gains")
 assert(capped_game.valid_save(capped_game.save_data("camp")),"Capped promotion remains loadable")
 var legacy=Rules.new();assert(legacy.restore_save(legacy.save_data("camp"))=="camp","Legacy saves without a promotion remain valid")
 var malformed=legacy.save_data("camp").duplicate(true);malformed.roster[0].promotion="bastion"
 assert(not legacy.valid_save(malformed),"Reject incompatible path in imported save")
 malformed.roster[0].promotion=42;assert(not legacy.valid_save(malformed),"Reject non-string path")
 g.start_battle();var hero=g.units[0];var foe=g.living("enemy")[0]
 var promoted=g.forecast(hero,foe);hero.erase("promotion");var base=g.forecast(hero,foe)
 assert(promoted.crit==base.crit+5,"Promotion critical bonus reaches actual combat forecast")
 var medic=g.roster[3];medic.level=10;assert(g.promote(medic,"luminary"));g.start_battle()
 medic=g.units.filter(func(u):return u.id=="ivo")[0];hero=g.units[0]
 medic.x=2;medic.y=3;hero.x=3;hero.y=3;hero.hp=hero.max_hp-20
 var hp=hero.hp;assert(g.heal(medic,hero) and hero.hp==hp+16,"Luminary staff bonus changes actual healing")
 var workspace=OS.get_environment("POEM_PROMOTION_TEST_WORKSPACE")
 if workspace.is_empty():workspace="/private/tmp"
 var app=load("res://main.tscn").instantiate();app.settings_path=""
 app.save_path=workspace.path_join("poem-test-promotions-ui-%d.json"%OS.get_process_id())
 root.add_child(app);await process_frame
 var ranger=app.game.roster[2];ranger.level=10
 var before_training=ranger.duplicate(true);var seed_state=app.game.rng.state
 app.show_promotions(ranger);await process_frame
 assert(app.ui.find_child("TrainingTechnique_long_sight",true,false).text=="Long sight · Rules off")
 assert(app.ui.find_child("TrainingTechnique_second_wind",true,false).text=="Second wind · Rules off")
 app.game.trials.flags.skill_assignment=true
 app.game.trials.flags.long_sight=true
 app.show_promotions(ranger);await process_frame
 assert(app.ui.find_child("TrainingTechnique_long_sight",true,false).text=="Long sight · Active")
 assert(app.ui.find_child("TrainingTechnique_second_wind",true,false).text=="Second wind · Can prepare")
 app.confirm_promotion(ranger,app.game.promotion_options(ranger)[0]);await process_frame
 assert(app.ui.find_child("TrainingTechnique_long_sight",true,false).text=="Long sight · Active")
 assert(app.ui.find_child("TrainingTechnique_second_wind",true,false)==null)
 assert(ranger==before_training and app.game.rng.state==seed_state)
 app.game.trials.flags.skill_assignment=false
 app.game.trials.flags.long_sight=false
 var unit=app.game.roster[0];unit.level=10
 app.show_promotions(unit);await process_frame;await process_frame
 assert(app.screen=="promotions")
 var buttons=app.ui.find_children("*","Button",true,false)
 assert(buttons.size()==3 and not buttons[0].disabled and not buttons[1].disabled)
 for control in buttons:assert(control.get_global_rect().end.y<=app.ui.size.y,"Training controls fit viewport")
 buttons[0].pressed.emit();await process_frame
 assert(app.screen=="promotion_confirm" and unit.get("promotion","")=="","Choice preview does not commit")
 app.ui.find_children("*","Button",true,false)[1].pressed.emit();await process_frame
 assert(app.screen=="promotions","Cancel preserves choice")
 app.confirm_promotion(unit,app.game.promotions[0]);await process_frame
 app.ui.find_children("*","Button",true,false)[0].pressed.emit();await process_frame
 assert(unit.promotion=="standard_bearer")
 var saved=Rules.new();assert(saved.load_game(app.save_path)=="camp" and saved.roster[0].promotion==unit.promotion,"UI commits and saves the selected path")
 assert(app.screen=="promotion_reveal" and app.stage.get_node("TrainingOriginalOutfit").visible)
 assert(not app.stage.get_node("TrainingPromotedOutfit").visible)
 var training_bytes=FileAccess.get_file_as_string(app.save_path)
 var reveal=app.ui.find_child("TrainingRevealAction",true,false)
 reveal.pressed.emit();await process_frame
 assert(not app.stage.get_node("TrainingOriginalOutfit").visible and app.stage.get_node("TrainingPromotedOutfit").visible)
 assert(app.ui.find_child("TrainingOutfitClass",true,false).text=="Standard Bearer")
 assert(app.ui.find_child("TrainingResultGains",true,false).visible)
 reveal.pressed.emit();await process_frame
 assert(app.screen=="promotions" and not app.stage.visible and FileAccess.get_file_as_string(app.save_path)==training_bytes)
 app.preferences.values.combat="map"
 var knight=app.game.roster[1];knight.level=10
 var quick_path=app.game.promotion_options(knight)[0]
 app.confirm_promotion(knight,quick_path);await process_frame
 app.ui.find_children("*","Button",true,false)[0].pressed.emit();await process_frame
 assert(app.screen=="promotions" and knight.promotion==quick_path.id and not app.stage.visible)
 app.preferences.values.combat="all";app.preferences.values.combat_speed="fast"
 app.game.chapter=2
 var rider=app.game.available().filter(func(member):return member.id=="bram")[0];rider.level=10
 var rider_path=app.game.promotion_options(rider)[0]
 app.confirm_promotion(rider,rider_path);await process_frame
 app.ui.find_children("*","Button",true,false)[0].pressed.emit();await process_frame
 var mounted_reveal=app.ui.find_child("TrainingRevealAction",true,false)
 await app.get_tree().create_timer(1.4).timeout
 assert(app.screen=="promotion_reveal" and mounted_reveal.text=="Return to training")
 assert(app.stage.get_node("TrainingPromotedOutfit").visible)
 mounted_reveal.pressed.emit();await process_frame
 assert(app.screen=="promotions" and not app.stage.visible)
 app.show_dossier(unit);await process_frame;await process_frame
 for control in app.ui.find_children("*","Button",true,false):assert(control.get_global_rect().end.y<=app.ui.size.y,"Dossier controls fit after adding training")
 await Shutdown.dispose(app);await process_frame
 print("PASS: 16 promotion paths, confirmation, immediate persistence, outfit swap, skipping, camera cleanup and Quick Map")
 quit()
