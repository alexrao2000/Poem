extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
const Encounters=preload("res://scripts/debug_encounters.gd")
const Imported=preload("res://scripts/imported_fighter.gd")
const Projectile=preload("res://scripts/combat_projectile.gd")
const Camera=preload("res://scripts/combat_camera.gd")
const TemMotion=preload("res://scripts/tem_bow_motion.gd")
const JoryMotion=preload("res://scripts/jory_rider_motion.gd")
const ArdenMotion=preload("res://scripts/arden_sword_motion.gd")
const SableMotion=preload("res://scripts/sable_knight_motion.gd")
const StaffMotion=preload("res://scripts/charter_staff_motion.gd")
const Rider=preload("res://scripts/imported_rider.gd")
const Mount=preload("res://scripts/mount_visuals.gd")

func _initialize():call_deferred("run")

func choose(picker,value):
	for index in picker.item_count:
		if picker.get_item_metadata(index)==value:
			picker.select(index);picker.item_selected.emit(index);return
	assert(false,"Missing option "+str(value))

func run():
	var app=load("res://main.tscn").instantiate();app.settings_path=""
	root.add_child(app);await process_frame
	app.preferences.values.combat="all";app.preferences.values.auto_end=false
	var compiled=app.roads_between_campaign()
	app.save_path="/private/tmp/poem-charter-encounter-%d.json"%Time.get_ticks_usec()
	app.enter_campaign_preview(Rules.new(compiled.content),compiled.story,app.roads_between_save_path(),"title")
	app.show_camp();assert(app.persist_campaign("camp"))
	var saved=FileAccess.get_file_as_string(app.campaign_save_path())
	var before=app.game.save_data("camp").duplicate(true)
	app.show_options("camp");app.ui.find_child("DebugMode",true,false).button_pressed=true
	app.show_debug_tools("camp");app.ui.find_child("OpenCombatEncounters",true,false).pressed.emit()
	var ids=app.CharterArt.cast.keys()
	for id in ids:
		var unit=app.game.recruit_templates[id]
		for training in [""]+app.game.promotion_options(unit).map(func(path):return path.id):
			choose(app.ui.find_child("EncounterRecruit",true,false),id)
			choose(app.ui.find_child("EncounterTraining",true,false),training)
			if id=="recruit_tem" and training in ["","sharpshooter"]:
				choose(app.ui.find_child("EncounterEquipment",true,false),"longbow" if training.is_empty() else "scout_bow")
			if id=="recruit_jory":
				choose(app.ui.find_child("EncounterEquipment",true,false),"javelin" if training=="outrider" else "light_lance")
			if id=="recruit_sable" and training=="bastion":
				choose(app.ui.find_child("EncounterEquipment",true,false),"iron_lance")
				choose(app.ui.find_child("EncounterBattlefield",true,false),22)
			var start=app.ui.find_child("StageRecruitEncounter",true,false)
			assert(not start.disabled);start.pressed.emit()
			assert(app.screen=="battle" and app.selected.id==id and app.selected.get("promotion","")==training)
			var patient=app.game.at(app.cursor_tile)
			var subject: Dictionary=app.selected
			assert(app.game.distance(app.selected,patient)==app.game.item_for(app.selected).max_range)
			assert(app.game.can_heal(app.selected,patient) if app.selected.weapon=="staff" else app.game.can_attack(app.selected,patient))
			assert(app.game.content.title==compiled.content.title and app.game.valid_save(app.game.save_data("battle")))
			if id=="recruit_tem":
				await check_planted_dodge(app,subject,patient,training)
				await check_tem_recoil(app,subject,patient,training)
				await check_tem_recoil(app,subject,patient,training,true)
			if unit.weapon=="staff":
				await check_escort_evasion(app,subject,patient,training)
				if training.is_empty():
					await check_staff_recoil(app,subject,patient)
					await check_staff_recoil(app,subject,patient,id=="recruit_linnet",true)
					await check_staff_exchange(app,patient)
				elif id=="recruit_linnet" and training=="wayfarer":await check_staff_recoil(app,subject,patient,true)
				elif id=="recruit_meret" and training=="luminary":await check_staff_exchange(app,patient,true)
			if id=="recruit_tem":await check_bow_exchange(app,patient,training=="pathfinder")
			if id=="recruit_jory":
				await check_rider_dodge(app,subject,patient,training)
				await check_rider_recoil(app,subject,patient,training)
				await check_rider_recoil(app,subject,patient,training,true)
				await check_rider_exchange(app,patient,training in ["iron_lancer","outrider"])
			if id=="recruit_arden":
				await check_escort_evasion(app,subject,patient,training)
				await check_arden_recoil(app,subject,patient,training)
				await check_arden_recoil(app,subject,patient,training,true)
				await check_arden_exchange(app,patient,training=="dawnblade",training=="standard_bearer")
			if id=="recruit_sable":
				await check_shield_recoil(app,subject,patient,training)
				await check_shield_recoil(app,subject,patient,training,true)
				await check_shield_slip(app,subject,patient,training)
				if training=="bastion":await check_sable_critical(app,patient)
				else:await check_sable_exchange(app,patient,training=="sentinel",training=="sentinel")
			app.show_battle_menu()
			var link=app.ui.find_children("*","Button",true,false).filter(func(button):return button.text=="Combat encounters")[0]
			link.pressed.emit();assert(app.screen=="debug_encounters")
	for training in ["","standard_bearer","dawnblade"]:
		var critical=training=="dawnblade"
		choose(app.ui.find_child("EncounterRecruit",true,false),"recruit_arden")
		choose(app.ui.find_child("EncounterTraining",true,false),training)
		choose(app.ui.find_child("EncounterEquipment",true,false),"estoc")
		choose(app.ui.find_child("EncounterBattlefield",true,false),22)
		app.ui.find_child("StageRecruitEncounter",true,false).pressed.emit()
		await check_escort_evasion(app,app.selected,app.game.at(app.cursor_tile),training)
		if not critical:await check_arden_recoil(app,app.selected,app.game.at(app.cursor_tile),"",true)
		if training!="standard_bearer":await check_arden_estoc_exchange(app,app.game.at(app.cursor_tile),critical,critical)
		if not critical:
			app.show_battle_menu()
			app.ui.find_children("*","Button",true,false).filter(func(button):return button.text=="Combat encounters")[0].pressed.emit()
	app.show_options("battle");app.ui.find_child("DebugMode",true,false).button_pressed=false
	assert(app.game.save_data("camp")==before and FileAccess.get_file_as_string(app.campaign_save_path())==saved)
	var short_campaign=compiled.content.duplicate(true)
	short_campaign.chapters=short_campaign.chapters.slice(0,1);short_campaign.section_starts=[0]
	var combat=short_campaign.chapters[0]
	combat.enemies=combat.enemies.slice(0,1)
	var short_game=Rules.new(short_campaign)
	assert(Encounters.start_recruit(short_game,"oren","",309).size()>0 and short_game.chapter==0)
	short_game.content.chapters[0].deployment=1
	var before_failure=short_game.save_data("battle").duplicate(true)
	assert(Encounters.start_recruit(short_game,"ivo","",309).is_empty() and short_game.save_data("battle")==before_failure)
	await Shutdown.dispose(app)
	print("PASS: all 18 Charter recruit and promotion encounters, both menu entries, real equipped range, one-chapter campaigns and original save restoration")
	quit()

func check_staff_recoil(app,healer: Dictionary,patient: Dictionary,skip=false,critical=false):
	var arrow=healer.id=="recruit_linnet"
	var assailant=patient.merged({
		"team":"enemy","job":"Ranger" if arrow else "Knight","weapon":"bow" if arrow else "lance",
		"item":"longbow" if arrow else "iron_lance","x":healer.x-2 if arrow else healer.x+1,"y":healer.y,
	},true)
	var damage=12 if critical else 4
	var hit={"actor":assailant.id,"target":healer.id,"damage":damage,"remaining":healer.hp-damage,"hit":true,"crit":critical}
	var reaction="critical_stagger" if critical else "braced_hit"
	var recovery="critical_hit_recover" if critical else "hit_recover"
	var clip=StaffMotion.CRITICAL_RECOIL if critical else StaffMotion.RECOIL
	var before=app.game.save_data("battle").duplicate(true)
	var seen={"hit":false,"recovery":false,"flight":false}
	var observe=func():
		if not app.stage.visible:return
		var members=app.stage.get_children().filter(func(node):return node is Imported and node.model.get_meta("company_art","")==healer.id)
		if members.is_empty():return
		var actor=members[0]
		if app.stage.get_node_or_null("CombatProjectile")!=null:seen.flight=true
		if actor.pose_name==reaction:
			assert(actor.player.assigned_animation==clip)
			var impact=app.stage.get_node_or_null("CombatImpact")
			assert(impact!=null and impact.amount.text==str(damage))
			seen.hit=true
			if skip and not critical:app.skip_combat=true
		if actor.pose_name==recovery:
			assert(seen.hit and actor.player.assigned_animation==clip)
			seen.recovery=true
			if critical:
				var camera=app.stage.get_viewport().get_camera_3d()
				var visible=camera.get_viewport().get_visible_rect().grow(-6.0)
				assert(visible.has_point(camera.unproject_position(actor.socket_position("projectile"))))
				assert(visible.has_point(camera.unproject_position(actor.global_position+Vector3.UP*.05)))
				if skip:app.skip_combat=true
		assert(actor.pose_name not in ["strike","cast"],"A staff user does not counter a weapon attack.")
	process_frame.connect(observe)
	await app.cinematic(assailant,healer,[hit],{healer.id:healer.hp,assailant.id:assailant.hp})
	process_frame.disconnect(observe)
	assert(seen.hit and seen.recovery==(critical or not skip) and seen.flight==arrow)
	assert(app.game.save_data("battle")==before and app.world.visible and not app.stage.visible)
	print("PASS: ",healer.name," takes a ","critical " if critical else "landed ","arrow" if arrow else "spear"," and returns to the battle without countering")

func check_staff_exchange(app,patient: Dictionary,skip_recovery=false):
	var healer=app.selected
	var wounded=patient.hp
	var expected=app.game.rng.state
	var saw_seal=false
	var saw_patient_close=false
	var saw_paired_recovery=false
	app.click_tile(app.game.pos(patient))
	assert(healer.acted and patient.hp>wounded and app.busy)
	while app.busy:
		await process_frame
		var effect=app.stage.get_node_or_null("CombatHeal")
		if effect==null or effect.is_queued_for_deletion():continue
		var casters=app.stage.get_children().filter(func(node):return node is Imported and node.kind=="staff")
		assert(casters.size()==1)
		var caster=casters[0]
		if not effect.has_arrived:
			assert(caster.pose_name=="cast" and effect.origin.distance_to(caster.socket_position("projectile"))<.002)
			saw_seal=true
		elif caster.pose_name=="cast_recover":
			assert(not effect.source_spark.visible and effect.amount.visible)
			assert(caster.player.assigned_animation==StaffMotion.CLIP and effect.amount.text=="+"+str(int(patient.hp-wounded)))
			if absf(app.camera.fov-42.0)<.08:
				saw_patient_close=true
				if skip_recovery:app.skip_combat=true
			if absf(app.camera.fov-44.0)<.08:
				var recipients=app.stage.get_children().filter(func(node):return node is Imported and node!=caster)
				assert(recipients.size()==1)
				var recipient=recipients[0]
				var rig=caster.model.get_node("Rig/Armature/Skeleton3D")
				var hand=rig.to_global(rig.get_bone_global_pose(rig.find_bone("hand_l")).origin)
				var frame=app.camera.get_viewport().get_visible_rect().grow(-8)
				var points=[hand,caster.socket_position("projectile"),caster.socket_position("gaze"),recipient.socket_position("gaze")]
				assert(points.all(func(point):return frame.has_point(app.camera.unproject_position(point))))
				saw_paired_recovery=true
	assert(saw_seal and saw_patient_close and saw_paired_recovery!=skip_recovery and app.game.rng.state==expected and app.world.visible)
	print("PASS: ",healer.name," opens the seal and returns with the real heal", " on Skip" if skip_recovery else " after framing both allies during recovery")

func check_bow_exchange(app,foe: Dictionary,skip_finish: bool):
	var archer=app.selected
	var range_tiles=app.game.distance(archer,foe)
	var lane=2.0*Camera.archery_spacing(range_tiles)
	var critical=range_tiles==3
	var expected_clip=TemMotion.CRITICAL if critical else TemMotion.CLIP
	var forecast=app.game.forecast(archer,foe)
	assert(forecast.damage>0)
	foe.hp=1
	var matching_seed=false
	for seed_value in range(1,256):
		app.game.rng.seed=seed_value
		var state=app.game.rng.state
		if app.game.roll_weapon_hit(forecast.hit) and (app.game.rng.randi_range(0,99)<forecast.crit)==critical:
			app.game.rng.state=state
			matching_seed=true
			break
	assert(matching_seed,"Exercise a resolved landed shot of the expected kind.")
	app.click_tile(app.game.pos(foe))
	assert(app.target.id==foe.id)
	var saw_draw=false
	var saw_flight=false
	var saw_recovery=false
	var saw_finish=false
	var saw_settle=false
	var planted=[]
	app.player_attack()
	while app.busy:
		await process_frame
		var actors=app.stage.get_children().filter(func(node):return node is Imported)
		var archers=actors.filter(func(node):return node.model.get_meta("company_art","")=="recruit_tem")
		if archers.is_empty():continue
		var actor=archers[0]
		var defender=actors.filter(func(other):return other!=actor)[0]
		if actor.pose_name in ["windup","critical_windup"]:
			assert(actor.player.assigned_animation==expected_clip)
			assert(app.camera.position.distance_to(actor.position)<app.camera.position.distance_to(defender.position))
			if absf(app.camera.fov-(42.0 if critical else 45.0))<.1:
				var coverage=app.camera.unproject_position(actor.socket_position("gaze")).distance_to(app.camera.unproject_position(actor.position))
				var height=app.camera.get_viewport().get_visible_rect().size.y
				assert(coverage>height*(.32 if critical else .14))
				saw_draw=true
		if actor.pose_name=="recover" and saw_flight:
			assert(actor.player.assigned_animation==expected_clip)
			saw_recovery=true
		if actor.pose_name in ["victory_flourish","victory"]:
			var bow=actor.equipment
			assert(bow.projectile_spent and bow.holding and not bow.get_node("Weapon/NockedArrow").visible)
			if actor.pose_name=="victory_flourish":
				assert(saw_recovery and actor.player.assigned_animation==TemMotion.FINISH)
				var rig=bow.arms.rig
				var feet=["foot_l","foot_r"].map(func(foot):return rig.to_global(rig.get_bone_global_pose(rig.find_bone(foot)).origin))
				if planted.is_empty():planted=feet
				for index in feet.size():assert(feet[index].distance_to(planted[index])<.006)
				if bow.cant>.58 and absf(app.camera.fov-43.5)<.09:
					var frame=app.camera.get_viewport().get_visible_rect().grow(-8)
					var points=feet+[actor.socket_position("gaze"),bow.get_node("Weapon/BowStringTop").global_position,bow.get_node("Weapon/BowStringBottom").global_position]
					assert(points.all(func(point):return frame.has_point(app.camera.unproject_position(point))))
					saw_finish=true
					if skip_finish:app.skip_combat=true
			else:
				assert(absf(bow.cant)<.001)
				saw_settle=true
		var flight=app.stage.get_node_or_null("CombatProjectile")
		if flight==null or flight.kind!="bow" or actor.pose_name!="strike":continue
		var bow=actor.model.get_node("Rig/Armature/Skeleton3D/WeaponHand/Bow")
		var arrow=bow.get_node("Weapon/NockedArrow")
		var tip=arrow.to_global(Vector3(0,0,-Projectile.ARROW_LENGTH*.5-.075))
		assert(is_equal_approx(actor.position.distance_to(defender.position),lane))
		assert(flight.origin.distance_to(tip)<.002 and bow.projectile_spent)
		assert(bow.follow_through==1.0 and flight.origin.distance_to(flight.destination)>lane-2.0)
		var polygon=app.camera.get_viewport().get_visible_rect()
		for subject in [actor,defender]:
			assert(polygon.has_point(app.camera.unproject_position(subject.socket_position("gaze"))))
		saw_flight=true
	assert(archer.acted and foe.hp==0 and saw_draw and saw_flight and saw_recovery and saw_finish and saw_settle!=skip_finish and app.world.visible)
	print("PASS: Tem’s ",range_tiles,"-tile ", "critical" if critical else "ordinary", " shot covers the ",lane," m lane and reaches the planted finish", " before Skip" if skip_finish else "")

func check_planted_dodge(app,tem: Dictionary,foe: Dictionary,training: String):
	var archer=foe.duplicate()
	archer.job="Ranger";archer.weapon="bow";archer.item="longbow"
	var missed={"actor":archer.id,"target":tem.id,"damage":0,"remaining":tem.hp,"hit":false,"crit":false}
	var reply={"actor":tem.id,"target":archer.id,"damage":0,"remaining":archer.hp,"hit":false,"crit":false}
	var before=app.game.save_data("battle").duplicate(true)
	var sample={"head":0.0,"feet":[],"duck":false,"stand":false,"reply":false,"flight":false}
	var skip=training=="pathfinder"
	var observe=func():
		if not app.stage.visible:return
		var actors=app.stage.get_children().filter(func(node):return node is Imported and node.model.get_meta("company_art","")=="recruit_tem")
		if actors.is_empty():return
		var actor=actors[0]
		var rig=actor.model.get_node("Rig/Armature/Skeleton3D")
		var feet=["foot_l","foot_r"].map(func(bone):return rig.get_bone_global_pose(rig.find_bone(bone)).origin)
		var head=actor.socket_position("gaze").y
		var flight=app.stage.get_node_or_null("CombatProjectile")
		assert(is_zero_approx(actor.position.z),"Tem’s feet stay on the original arena line.")
		if actor.pose_name=="idle" and flight!=null and not sample.flight:
			sample.head=head;sample.feet=feet;sample.flight=true
		if actor.pose_name in ["evade","evade_recover"]:
			assert(actor.player.assigned_animation==TemMotion.EVADE and sample.flight)
			for index in feet.size():assert(feet[index].distance_to(sample.feet[index])<.035)
			if sample.head-head>.29:
				sample.duck=true
				if skip:app.skip_combat=true
			if actor.pose_name=="evade_recover":sample.stand=true
		if actor.pose_name=="windup":
			assert(sample.stand and absf(sample.head-head)<.12)
			sample.reply=true
	process_frame.connect(observe)
	await app.cinematic(archer,tem,[missed,reply],{tem.id:tem.hp,archer.id:archer.hp})
	process_frame.disconnect(observe)
	assert(sample.flight and sample.duck and sample.stand!=skip and sample.reply!=skip)
	assert(app.game.save_data("battle")==before and app.world.visible and not app.stage.visible)
	print("PASS: ",training if not training.is_empty() else "Ranger"," Tem ducks under the flight with planted feet", " and skips cleanly" if skip else ", then stands to return fire")

func check_tem_recoil(app,tem: Dictionary,foe: Dictionary,training: String,critical=false):
	var archer=foe.merged({"job":"Ranger","weapon":"bow","item":"longbow"},true)
	var landed={"actor":archer.id,"target":tem.id,"damage":8,"remaining":tem.hp-8,"hit":true,"crit":critical}
	var reply={"actor":tem.id,"target":archer.id,"damage":5,"remaining":archer.hp-5,"hit":true,"crit":false}
	var state=app.game.save_data("battle").duplicate(true)
	var samples={"hit":false,"recovery":false,"reply":false,"flight":false}
	var skip=training=="pathfinder"
	var feet: Array[Vector3]=[]
	var step=[0.0]
	var hit_pose="critical_stagger" if critical else "braced_hit"
	var recovery_pose="critical_hit_recover" if critical else "hit_recover"
	var clip=TemMotion.STAGGER if critical else TemMotion.RECOIL
	var observe=func():
		if not app.stage.visible:return
		var actors=app.stage.get_children().filter(func(node):return node is Imported and node.model.get_meta("company_art","")=="recruit_tem")
		if actors.is_empty():return
		var actor=actors[0]
		var rig: Skeleton3D=actor.skeletons[0]
		var boots=[rig.find_bone("foot_l"),rig.find_bone("foot_r")]
		var stance=boots.map(func(bone):return rig.get_bone_global_pose(bone).origin)
		if feet.is_empty() and actor.pose_name=="idle":feet.assign(stance)
		if app.stage.get_node_or_null("CombatProjectile")!=null:samples.flight=true
		if actor.pose_name in [hit_pose,recovery_pose]:
			assert(actor.player.assigned_animation==clip and samples.flight)
			var bow=actor.model.get_node("Rig/Armature/Skeleton3D/WeaponHand/Bow")
			assert(bow.holding and not bow.get_node("Weapon/NockedArrow").visible)
			if critical and not feet.is_empty():
				var distance=[feet[0].distance_to(stance[0]),feet[1].distance_to(stance[1])]
				assert(distance.min()<.025,"Tem keeps his forward foot planted during the critical recoil")
				step[0]=maxf(step[0],distance.max())
				if step[0]>.24:
					assert(not app.camera.is_position_behind(actor.socket_position("gaze")))
					var screen=app.camera.get_viewport().get_visible_rect()
					for boot in stance:assert(screen.has_point(app.camera.unproject_position(rig.to_global(boot))))
			if actor.pose_name==hit_pose:
				samples.hit=true
				if skip and (not critical or step[0]>.24):app.skip_combat=true
			else:samples.recovery=true
		if actor.pose_name=="windup":
			assert(samples.recovery and actor.player.assigned_animation==TemMotion.CLIP)
			if critical and not samples.reply:
				assert(feet[0].distance_to(stance[0])<.025 and feet[1].distance_to(stance[1])<.025)
			samples.reply=true
	process_frame.connect(observe)
	await app.cinematic(archer,tem,[landed,reply],{tem.id:tem.hp,archer.id:archer.hp})
	process_frame.disconnect(observe)
	assert(samples.flight and samples.hit and samples.recovery!=skip and samples.reply!=skip)
	if critical:assert(step[0]>.27 or (skip and step[0]>.24))
	assert(app.game.save_data("battle")==state and app.world.visible and not app.stage.visible)
	print("PASS: ",training if not training.is_empty() else "Ranger"," Tem keeps his bow after a ","critical" if critical else "normal"," arrow and ", "skips back to the map" if skip else "recovers before his next draw")

func check_rider_dodge(app,jory: Dictionary,foe: Dictionary,training: String):
	var arrow=training=="outrider"
	var skip=training=="iron_lancer"
	var attacker=foe.duplicate()
	attacker.job="Ranger" if arrow else "Knight"
	attacker.weapon="bow" if arrow else "lance"
	attacker.item="longbow" if arrow else "iron_lance"
	attacker.x=jory.x+2 if arrow else jory.x-1
	attacker.y=jory.y
	var miss={"actor":attacker.id,"target":jory.id,"damage":0,"remaining":jory.hp,"hit":false,"crit":false}
	var counter={"actor":jory.id,"target":attacker.id,"damage":0,"remaining":attacker.hp,"hit":false,"crit":false}
	var before=app.game.save_data("battle").duplicate(true)
	var hoof=Mount.LEVEL_HOOF_CENTER-Vector3.UP*Mount.HOOF_RADII.y
	var seen={"head":0.0,"hooves":[],"duck":false,"recovery":false,"counter":false,"arrow":false}
	var observe=func():
		if not app.stage.visible:return
		var riders=app.stage.get_children().filter(func(node):return node is Rider and node.model.get_meta("company_art","")=="recruit_jory")
		if riders.is_empty():return
		var actor=riders[0]
		var hooves=range(4).map(func(index):return actor.mount.bones["HorseFoot"+str(index)].to_global(hoof))
		var head=actor.socket_position("gaze")
		if actor.pose_name=="idle" and seen.hooves.is_empty():
			seen.head=head.y;seen.hooves=hooves
		if actor.pose_name in ["evade","evade_recover"]:
			assert(actor.player.assigned_animation==JoryMotion.EVADE and is_zero_approx(actor.position.z))
			for index in hooves.size():assert(hooves[index].distance_to(seen.hooves[index])<.004)
			if app.stage.get_node_or_null("CombatProjectile")!=null:seen.arrow=true
			if seen.head-head.y>.23:
				seen.duck=true
				assert(app.camera.get_viewport().get_visible_rect().has_point(app.camera.unproject_position(head)))
				if skip:app.skip_combat=true
			if actor.pose_name=="evade_recover":seen.recovery=true
		if actor.pose_name in ["windup","throw_windup"]:
			assert(seen.recovery)
			seen.counter=true
	process_frame.connect(observe)
	await app.cinematic(attacker,jory,[miss,counter],{jory.id:jory.hp,attacker.id:attacker.hp})
	process_frame.disconnect(observe)
	assert(seen.duck and seen.arrow==arrow and seen.recovery!=skip and seen.counter!=skip)
	assert(app.game.save_data("battle")==before and app.world.visible and not app.stage.visible)
	print("PASS: Jory ducks with all four hooves planted and ", "returns to the map on skip" if skip else "recovers before the counter")

func check_rider_recoil(app,jory: Dictionary,foe: Dictionary,training: String,critical=false):
	var ranged=training=="outrider"
	var skip=training=="iron_lancer"
	var attacker=foe.duplicate()
	attacker.job="Ranger" if ranged else "Knight"
	attacker.weapon="bow" if ranged else "lance"
	attacker.item="longbow" if ranged else "iron_lance"
	attacker.x=jory.x+2 if ranged else jory.x-1
	attacker.y=jory.y
	var damage=21 if critical else 7
	var landed={"actor":attacker.id,"target":jory.id,"damage":damage,"remaining":jory.hp-damage,"hit":true,"crit":critical}
	var reply={"actor":jory.id,"target":attacker.id,"damage":5,"remaining":attacker.hp-(10 if ranged else 5),"hit":true,"crit":false}
	var exchange=[landed,reply]
	if ranged:exchange.push_front({"actor":jory.id,"target":attacker.id,"damage":5,"remaining":attacker.hp-5,"hit":true,"crit":false})
	var state=app.game.save_data("battle").duplicate(true)
	var seen={"hit":false,"recovery":false,"counter":false,"flight":false}
	var hit_pose="critical_stagger" if critical else "braced_hit"
	var recover_pose="critical_hit_recover" if critical else "hit_recover"
	var clip=JoryMotion.STAGGER if critical else JoryMotion.RECOIL
	var watch=func():
		if not app.stage.visible:return
		var actors=app.stage.get_children().filter(func(node):return node is Rider and node.model.get_meta("company_art","")=="recruit_jory")
		if actors.is_empty():return
		var rider=actors[0]
		var flight=app.stage.get_node_or_null("CombatProjectile")
		if not seen.hit and flight!=null and flight.kind=="bow":seen.flight=true
		if rider.pose_name in [hit_pose,recover_pose]:
			assert(rider.player.assigned_animation==clip and seen.flight==ranged)
			assert(rider.equipment.holding and not rider.equipment.throwing)
			if ranged:assert(rider.equipment.javelin_spent and not rider.projectile_source().visible)
			var reached_contact=rider.mount.forehoof_step.x>.17 if critical else rider.mount.brace.y<-.055
			if rider.pose_name==hit_pose and reached_contact:
				seen.hit=true
				assert(app.camera.get_viewport().get_visible_rect().has_point(app.camera.unproject_position(rider.socket_position("gaze"))))
				if skip:app.skip_combat=true
			if rider.pose_name==recover_pose:
				seen.recovery=true
				if critical:
					var frame=app.camera.get_viewport().get_visible_rect().grow(-7)
					var points=[rider.socket_position("gaze"),rider.mount.bones.HorseHead.global_position]
					for index in 4:points.append(rider.mount.bones["HorseFoot"+str(index)].global_position)
					for point in points:assert(frame.has_point(app.camera.unproject_position(point)))
		if rider.pose_name in ["windup","throw_windup"] and (seen.hit or not ranged):
			assert(seen.recovery and rider.equipment.recoil==0.0 and rider.mount.forehoof_step==Vector2.ZERO)
			if ranged:assert(rider.projectile_source().visible and not rider.equipment.javelin_spent)
			seen.counter=true
	process_frame.connect(watch)
	await app.cinematic(jory if ranged else attacker,attacker if ranged else jory,exchange,{jory.id:jory.hp,attacker.id:attacker.hp})
	process_frame.disconnect(watch)
	assert(seen.hit and seen.recovery!=skip and seen.counter!=skip)
	assert(app.game.save_data("battle")==state and app.world.visible and not app.stage.visible)
	print("PASS: ",training if not training.is_empty() else "Rider"," Jory takes a ","critical " if critical else "", "arrow" if ranged else "lance hit"," in the saddle and ", "skips back to the map" if skip else "regains his seat before countering")

func check_rider_exchange(app,foe: Dictionary,critical: bool):
	var rider=app.selected
	var range_tiles=app.game.distance(rider,foe)
	var forecast=app.game.forecast(rider,foe)
	foe.hp=mini(foe.hp,forecast.damage)
	var seeded=false
	for seed_value in range(1,512):
		app.game.rng.seed=seed_value
		var state=app.game.rng.state
		if app.game.roll_weapon_hit(forecast.hit) and (app.game.rng.randi_range(0,99)<forecast.crit)==critical:
			app.game.rng.state=state;seeded=true;break
	assert(seeded)
	app.click_tile(app.game.pos(foe))
	assert(app.target.id==foe.id)
	var approached=false
	var loaded=false
	var released=false
	var recovered=false
	var close_view=false
	var close_finish=false
	var finishing=false
	var finished=false
	var hoof=Mount.LEVEL_HOOF_CENTER-Vector3.UP*Mount.HOOF_RADII.y
	var rests=[]
	var carry_pitch=0.0
	app.player_attack()
	while app.busy:
		await process_frame
		if not app.stage.visible:continue
		var riders=app.stage.get_children().filter(func(node):return node is Rider and node.model.get_meta("company_art","")=="recruit_jory")
		if riders.is_empty():continue
		var actor=riders[0]
		var mount=actor.mount
		if range_tiles==1:
			if actor.pose_name=="advance" and mount.clock!=0.0:
				assert(actor.player.assigned_animation==JoryMotion.APPROACH)
				approached=true
			if actor.pose_name==("critical_windup" if critical else "windup") and mount.brace.y<(-.11 if critical else -.065):
				assert(actor.player.assigned_animation==(JoryMotion.CRITICAL if critical else JoryMotion.THRUST))
				loaded=true
				if critical and absf(app.camera.fov-43.0)<.08:
					var frame=app.camera.get_viewport().get_visible_rect().grow(-10)
					var points=[actor.socket_position("gaze"),actor.socket_position("trail_tip"),mount.bones.HorseHead.global_position,actor.ground_contact_position()]
					close_view=close_view or points.all(func(point):return frame.has_point(app.camera.unproject_position(point)))
			if actor.pose_name=="strike" and app.stage.has_node("CombatImpact") and not released:
				var rig=actor.model.get_node("Rig/Armature/Skeleton3D")
				var grip=rig.get_node("WeaponHand/Grip")
				assert(actor.player.assigned_animation==(JoryMotion.CRITICAL if critical else JoryMotion.THRUST))
				assert(actor.socket_position("trail_tip").distance_to(grip.arms.aim_point)<.008)
				released=true
			if actor.pose_name=="recover" and mount.brace.length()<.025:
				recovered=true
		else:
			if actor.pose_name in ["throw_windup","critical_throw_windup"]:
				assert(actor.player.assigned_animation==(JoryMotion.CRITICAL_THROW if critical else JoryMotion.THROW))
				loaded=loaded or mount.brace.x>(.13 if critical else .06)
				if absf(app.camera.fov-(43.0 if critical else 44.0))<.08:
					var frame=app.camera.get_viewport().get_visible_rect().grow(-10)
					var points=[actor.socket_position("gaze"),actor.socket_position("trail_tip"),mount.bones.HorseHead.global_position]
					for index in range(4):points.append(mount.bones["HorseFoot"+str(index)].to_global(hoof))
					close_view=close_view or points.all(func(point):return frame.has_point(app.camera.unproject_position(point)))
			var flight=app.stage.get_node_or_null("CombatProjectile")
			if actor.pose_name==("critical_throw" if critical else "throw") and flight!=null and flight.body.has_node("HeldSpear"):
				assert(mount.brace.x<(-.14 if critical else -.08) and not actor.projectile_source().visible)
				assert(flight.origin.distance_to(actor.projectile_source().get_node("TrailTip").global_position)<.002)
				released=true
			if actor.pose_name==("critical_throw_recover" if critical else "recover") and mount.brace.length()<.025:
				assert(not actor.projectile_source().visible)
				recovered=true
		if actor.pose_name in ["victory_flourish","victory"]:
			var held=actor.equipment.get_node("Weapon")
			var shaft=(held.get_node("TrailTip").global_position-held.global_position).normalized()
			assert(held.visible==(range_tiles==1))
			var planted=range(4).map(func(index):return mount.bones["HorseFoot"+str(index)].to_global(hoof))
			if rests.is_empty():
				rests=planted
				carry_pitch=shaft.y
			for index in planted.size():assert(planted[index].distance_to(rests[index])<.004)
			var frame=app.camera.get_viewport().get_visible_rect().grow(-10)
			assert(frame.has_point(app.camera.unproject_position(actor.socket_position("gaze"))))
			if actor.pose_name=="victory_flourish":
				assert(actor.player.assigned_animation==JoryMotion.FINISH)
				if actor.equipment.rider_finish>.85 and mount.brace.y<-.026:
					assert(mount.reins.paths.size()==2)
					var safe_height=app.ui.get_node("CombatPlayback/FastForward").get_global_rect().position.y-8.0
					assert(planted.all(func(point):
						var pixel=app.camera.unproject_position(point)
						return frame.has_point(pixel) and pixel.y<safe_height))
					if range_tiles>1:
						var hand=actor.equipment.get_parent().global_position
						assert(actor.equipment.javelin_spent and hand.distance_to(mount.rein_hand_target())<.34, str(hand.distance_to(mount.rein_hand_target())))
					else:
						assert(shaft.y>carry_pitch+.10, str([carry_pitch,shaft.y]))
					finishing=true
					close_finish=close_finish or absf(app.camera.fov-47.0)<.14
			else:finished=finishing and mount.brace.length()<.01
	assert(rider.acted and foe.hp==0 and loaded and released and recovered and finishing and close_finish and finished and app.world.visible)
	assert(approached if range_tiles==1 else close_view)
	if critical:assert(close_view)
	var motion="two-tile critical javelin throw" if range_tiles>1 else "couched lance critical" if critical else "approach, brace, thrust and recovery"
	print("PASS: Jory completes the mounted ",motion,", settles the reins, and returns to the battlefield")

func check_escort_evasion(app,unit: Dictionary,foe: Dictionary,training: String):
	var swordsman=unit.id=="recruit_arden"
	var estoc=swordsman and unit.item=="estoc"
	var arrow=training=="standard_bearer" or unit.id=="recruit_linnet"
	var skip=training=="dawnblade" or (unit.id=="recruit_linnet" and training=="wayfarer")
	var clip=ArdenMotion.EVADE if swordsman else StaffMotion.EVADE
	if estoc:clip=ArdenMotion.ESTOC_EVADE
	var assailant=foe.merged({"job":"Ranger" if arrow else "Knight","weapon":"bow" if arrow else "lance",
		"item":"longbow" if arrow else "iron_lance","x":unit.x-2 if arrow else unit.x+1,"y":unit.y},true)
	var missed={"actor":assailant.id,"target":unit.id,"damage":0,"remaining":unit.hp,"hit":false,"crit":false}
	var counter={"actor":unit.id,"target":assailant.id,"damage":3,"remaining":assailant.hp-3,"hit":true,"crit":false}
	var before=app.game.save_data("battle").duplicate(true)
	var sample={"feet":[],"torso":Quaternion.IDENTITY,"grip_gap":0.0,"step":false,"lift":false,"clear":false,
		"ready":false,"miss":false,"detail":false,"flight":false,"counter":false,"blade":Vector3.ZERO,"withdrawn":false}
	var observe=func():
		if not app.stage.visible:return
		var subjects=app.stage.get_children().filter(func(node):return node is Imported and node.model.get_meta("company_art","")==unit.id)
		if subjects.is_empty():return
		var actor=subjects[0]
		var rig=actor.model.get_node("Rig/Armature/Skeleton3D")
		var feet=["foot_l","foot_r"].map(func(bone):return rig.get_bone_global_pose(rig.find_bone(bone)).origin)
		var torso=rig.get_bone_global_pose(rig.find_bone("spine_02")).basis.get_rotation_quaternion()
		var grip_gap=actor.equipment.get_node("Weapon").global_position.distance_to(rig.get_node("WeaponHand").global_position) if swordsman else 0.0
		var blade=Vector3.ZERO
		if estoc:
			var tip=actor.equipment.get_node("Weapon/TrailTip").global_position
			var inner=actor.equipment.get_node("Weapon/TrailInner").global_position
			blade=(tip-inner).normalized()
		if actor.pose_name=="idle" and not sample.clear:
			sample.feet=feet;sample.torso=torso;sample.grip_gap=grip_gap
			sample.blade=blade
		if app.stage.get_node_or_null("CombatProjectile")!=null:sample.flight=true
		if actor.pose_name in ["evade","evade_recover"]:
			assert(actor.player.assigned_animation==clip and is_zero_approx(actor.position.z))
			assert(feet[0].distance_to(sample.feet[0])<.035)
			if swordsman:
				sample.step=sample.step or feet[1].distance_to(sample.feet[1])>.18
				sample.lift=sample.lift or feet[1].y-sample.feet[1].y>.042
				assert(actor.equipment.get_node("Weapon").visible and absf(grip_gap-sample.grip_gap)<.006)
				if estoc:sample.withdrawn=sample.withdrawn or blade.angle_to(sample.blade)>.5
			else:
				assert(feet[1].distance_to(sample.feet[1])<.035)
				assert(actor.socket_position("projectile").y-actor.global_position.y>.8)
			if torso.angle_to(sample.torso)>.28 and (sample.step if swordsman else true):
				var view=app.camera.get_viewport().get_visible_rect().grow(-8)
				assert(view.has_point(app.camera.unproject_position(actor.socket_position("gaze"))))
				sample.clear=true
				if skip:app.skip_combat=true
			if actor.pose_name=="evade_recover" and feet[1].distance_to(sample.feet[1])<.035:
				if not estoc or blade.angle_to(sample.blade)<.15:sample.ready=true
			var impact=app.stage.get_node_or_null("CombatImpact")
			if impact!=null and impact.amount.text=="MISS":
				sample.miss=true
				sample.detail=sample.detail or absf(app.camera.fov-44.0)<.12
		if actor.pose_name=="windup":
			assert(swordsman and sample.ready and sample.miss)
			sample.counter=true
	process_frame.connect(observe)
	await app.cinematic(assailant,unit,[missed,counter] if swordsman and not arrow else [missed],{unit.id:unit.hp,assailant.id:assailant.hp})
	process_frame.disconnect(observe)
	assert(sample.clear and sample.ready!=skip and sample.counter==(swordsman and not arrow and not skip),str(sample))
	assert(sample.flight==arrow and (sample.miss or skip) and (sample.detail or arrow or skip))
	if swordsman:assert(sample.step and sample.lift)
	if estoc:assert(sample.withdrawn,str(sample))
	assert(app.game.save_data("battle")==before and app.world.visible and not app.stage.visible)
	print("PASS: ",unit.name," ",training," uses a fitted evasion and returns to the same battle")

func check_arden_recoil(app,arden: Dictionary,foe: Dictionary,training: String,critical=false):
	var assailant=foe.duplicate()
	var arrow=training=="standard_bearer"
	var skip=training=="dawnblade"
	assailant.job="Ranger" if arrow else "Knight"
	assailant.weapon="bow" if arrow else "lance"
	assailant.item="longbow" if arrow else "iron_lance"
	assailant.x=arden.x+(-2 if arrow else 1);assailant.y=arden.y
	var damage=9 if critical else 3
	var strike_pose="critical_stagger" if critical else "braced_hit"
	var recover_pose="critical_hit_recover" if critical else "hit_recover"
	var clip=ArdenMotion.STAGGER if critical else ArdenMotion.RECOIL
	var landed={"actor":assailant.id,"target":arden.id,"damage":damage,"remaining":arden.hp-damage,"hit":true,"crit":critical}
	var reply={"actor":arden.id,"target":assailant.id,"damage":0,"remaining":assailant.hp,"hit":false,"crit":false}
	var state=app.game.save_data("battle").duplicate(true)
	var seen={"recoil":false,"recovery":false,"reply":false,"flight":false}
	var observe=func():
		if not app.stage.visible:return
		var actors=app.stage.get_children().filter(func(node):return node is Imported and node.model.get_meta("company_art","")=="recruit_arden")
		if actors.is_empty():return
		var actor=actors[0]
		if app.stage.get_node_or_null("CombatProjectile")!=null:seen.flight=true
		if actor.pose_name==strike_pose:
			assert(actor.player.assigned_animation==clip)
			var impact=app.stage.get_node_or_null("CombatImpact")
			assert(impact!=null and impact.amount.text==str(damage))
			seen.recoil=true
			if skip:app.skip_combat=true
		if actor.pose_name==recover_pose:
			assert(seen.recoil and actor.player.assigned_animation==clip)
			seen.recovery=true
		if actor.pose_name=="windup":
			assert(seen.recovery)
			seen.reply=true
	process_frame.connect(observe)
	await app.cinematic(assailant,arden,[landed] if arrow else [landed,reply],{arden.id:arden.hp,assailant.id:assailant.hp})
	process_frame.disconnect(observe)
	assert(seen.recoil and seen.recovery!=skip and seen.reply==(not arrow and not skip) and seen.flight==arrow)
	assert(app.game.save_data("battle")==state and app.world.visible and not app.stage.visible)
	print("PASS: Arden ", "steps back from a critical " if critical else "braces through a landed ", "arrow" if arrow else "spear", " and resolves the same battle", " on Skip" if skip else " after recovering")

func check_arden_exchange(app,foe: Dictionary,critical: bool,skip_finish: bool):
	var escort=app.selected
	var forecast=app.game.forecast(escort,foe)
	var seeded=false
	for seed_value in range(1,512):
		app.game.rng.seed=seed_value
		var state=app.game.rng.state
		if app.game.roll_weapon_hit(forecast.hit) and (app.game.rng.randi_range(0,99)<forecast.crit)==critical:
			app.game.rng.state=state;seeded=true;break
	assert(seeded and forecast.damage>0)
	foe.hp=1
	app.click_tile(app.game.pos(foe))
	assert(app.target.id==foe.id)
	var clip=ArdenMotion.CRITICAL if critical else ArdenMotion.CLIP
	var saw_set=false
	var saw_contact=false
	var saw_guard=false
	var overhead_in_frame=false
	var signaled=false
	var finished=false
	var planted=[]
	var resting_hand=Vector3.ZERO
	app.player_attack()
	while app.busy:
		await process_frame
		var actors=app.stage.get_children().filter(func(node):return node is Imported and node.model.get_meta("company_art","")=="recruit_arden")
		if actors.is_empty():continue
		var actor=actors[0]
		var edge=actor.weapon_trail_points()
		if actor.pose_name==("critical_windup" if critical else "windup") and not saw_contact:
			assert(actor.player.assigned_animation==clip)
			var blade=edge[0].direction_to(edge[1])
			var placed=blade.y>.43 and absf(blade.x)>.32 if critical else blade.y>.85
			saw_set=saw_set or placed
			if critical and placed and absf(app.camera.fov-44.0)<.06:
				var opening=app.camera.get_viewport().get_visible_rect().grow(-18)
				overhead_in_frame=opening.has_point(app.camera.unproject_position(edge[0])) and opening.has_point(app.camera.unproject_position(edge[1]))
		if actor.pose_name=="strike" and app.stage.has_node("CombatImpact") and not saw_contact:
			assert(actor.player.assigned_animation==clip and actor.contact.has_target)
			assert(Geometry3D.get_closest_point_to_segment(actor.contact.target,edge[0],edge[1]).distance_to(actor.contact.target)<.01)
			saw_contact=true
		if actor.pose_name=="recover":
			saw_guard=saw_guard or not critical or (actor.player.assigned_animation==clip and edge[0].direction_to(edge[1]).y>.83)
		if actor.pose_name=="victory_flourish":
			assert(saw_guard and actor.player.assigned_animation==ArdenMotion.FINISH)
			var rig=actor.model.get_node("Rig/Armature/Skeleton3D")
			var feet=["foot_l","foot_r"].map(func(foot):return rig.to_global(rig.get_bone_global_pose(rig.find_bone(foot)).origin))
			var hand=rig.to_global(rig.get_bone_global_pose(rig.find_bone("hand_l")).origin)
			if planted.is_empty():
				planted=feet;resting_hand=hand
			for index in feet.size():assert(feet[index].distance_to(planted[index])<.006)
			if absf(app.camera.fov-43.0)<.09 and actor.player.current_animation_position>.32 and actor.player.current_animation_position<.48:
				assert(hand.distance_to(resting_hand)>.10 and absf(edge[0].direction_to(edge[1]).y)<.36)
				var frame=app.camera.get_viewport().get_visible_rect().grow(-10)
				var points=feet.duplicate()
				for point in edge:points.append(point)
				points.append(actor.socket_position("gaze"))
				points.append(hand)
				var pixels=points.map(func(point):return app.camera.unproject_position(point))
				assert(pixels.all(func(pixel):return frame.has_point(pixel)),str([frame,pixels]))
				signaled=true
				if skip_finish:app.skip_combat=true
		if actor.pose_name=="victory":finished=true
	assert(escort.acted and foe.hp==0 and saw_set and saw_contact and saw_guard and signaled and finished!=skip_finish and app.world.visible,
		"Arden’s finish must preserve contact and the map return. Critical %s, prepare %s, contact %s, guard %s, signal %s, finished %s."
		%[critical,saw_set,saw_contact,saw_guard,signaled,finished])
	if critical:assert(overhead_in_frame)
	print("PASS: Arden makes real ", "critical" if critical else "ordinary", " sword contact, recovers his guard and signals with his feet planted", " before Skip" if skip_finish else " before the map return")

func check_arden_estoc_exchange(app,foe: Dictionary,critical: bool,skip_recovery: bool):
	var arden=app.selected
	var forecast=app.game.forecast(arden,foe)
	var ready=false
	for seed in range(1,512):
		app.game.rng.seed=seed
		var roll=app.game.rng.state
		if app.game.roll_weapon_hit(forecast.hit) and (app.game.rng.randi_range(0,99)<forecast.crit)==critical:
			app.game.rng.state=roll;ready=true;break
	assert(ready and arden.item=="estoc")
	foe.hp=1
	app.click_tile(app.game.pos(foe))
	app.player_attack()
	var clip=ArdenMotion.ESTOC_CRITICAL if critical else ArdenMotion.ESTOC
	var seen={"chamber":false,"contact":false,"recovery":false,"finish":false}
	while app.busy:
		await process_frame
		if not app.stage.visible:continue
		var fighters=app.stage.get_children().filter(func(node):return node is Imported and node.model.get_meta("company_art","")=="recruit_arden")
		if fighters.is_empty():continue
		var actor=fighters[0]
		var arm=actor.equipment.thrust_arm
		if actor.pose_name in ["windup","critical_windup"] and arm.lift>.85 and absf(app.camera.fov-42.5)<.09:
			assert(actor.player.assigned_animation==clip)
			seen.chamber=true
		if actor.pose_name=="strike" and arm.thrust>.998 and app.stage.has_node("CombatImpact"):
			assert(actor.player.assigned_animation==clip)
			var point=actor.socket_position("trail_tip")
			assert(point.distance_to(arm.aim_point)<.012)
			var view=app.camera.get_viewport().get_visible_rect().grow(-10)
			var rig=actor.model.get_node("Rig/Armature/Skeleton3D")
			var feet=["foot_l","foot_r"].map(func(foot):return rig.to_global(rig.get_bone_global_pose(rig.find_bone(foot)).origin))
			feet.append_array([point,actor.socket_position("gaze"),arm.aim_point])
			assert(feet.all(func(value):return view.has_point(app.camera.unproject_position(value))))
			seen.contact=true
		if actor.pose_name=="recover":
			assert(actor.player.assigned_animation==clip and seen.contact)
			seen.recovery=true
			if skip_recovery:app.skip_combat=true
		if actor.pose_name=="victory_flourish":seen.finish=true
	assert(seen.chamber and seen.contact and seen.recovery and seen.finish!=skip_recovery and arden.acted and foe.hp==0 and app.world.visible,str(seen))
	print("PASS: Arden’s ", "critical" if critical else "ordinary", " estoc hits point first and returns to the map", " on Skip" if skip_recovery else " after his finish")

func check_sable_exchange(app,foe: Dictionary,skip_finish: bool,critical=false):
	var sable=app.selected
	assert(sable.item=="javelin" and app.game.distance(sable,foe)==2)
	var forecast=app.game.forecast(sable,foe)
	var seeded=false
	for seed_value in range(1,512):
		app.game.rng.seed=seed_value
		var state=app.game.rng.state
		if app.game.roll_weapon_hit(forecast.hit) and (app.game.rng.randi_range(0,99)<forecast.crit)==critical:
			app.game.rng.state=state;seeded=true;break
	assert(seeded and forecast.damage>0)
	foe.hp=1
	app.click_tile(app.game.pos(foe))
	assert(app.target.id==foe.id)
	var braced=false
	var close_view=false
	var launched=false
	var recovered=false
	var animation=SableMotion.CRITICAL_THROW if critical else SableMotion.THROW
	var launch_pose="critical_throw" if critical else "throw"
	var recovery_pose="critical_throw_recover" if critical else "recover"
	var finish={"feet":[],"shield":Quaternion.IDENTITY,"close":false,"settled":false}
	app.player_attack()
	while app.busy:
		await process_frame
		var actors=app.stage.get_children().filter(func(node):return node is Imported and node.model.get_meta("company_art","")=="recruit_sable")
		if actors.is_empty():continue
		var actor=actors[0]
		var source=actor.projectile_source()
		if actor.pose_name in ["throw_windup","critical_throw_windup"]:
			assert(actor.player.assigned_animation==animation and source.visible)
			braced=true
			var view=app.camera.get_viewport().get_visible_rect().grow(-8)
			close_view=close_view or (absf(app.camera.fov-43.0)<.08 and view.has_point(app.camera.unproject_position(actor.socket_position("gaze"))) and view.has_point(app.camera.unproject_position(actor.global_position)))
		var flight=app.stage.get_node_or_null("CombatProjectile")
		if flight!=null and actor.pose_name==launch_pose and flight.body.has_node("HeldSpear"):
			assert(actor.player.assigned_animation==animation and not source.visible)
			assert(flight.origin.distance_to(source.get_node("TrailTip").global_position)<.002)
			launched=true
		if actor.pose_name==recovery_pose:
			assert(actor.player.assigned_animation==animation and not source.visible)
			recovered=true
		if actor.pose_name in ["victory_flourish","victory"]:
			assert(recovered and actor.equipment.javelin_spent)
			sample_shield_finish(app,actor,finish,true)
			if skip_finish and finish.close:app.skip_combat=true
	assert(sable.acted and foe.hp==0 and braced and close_view and launched and recovered and finish.close and finish.settled!=skip_finish and app.world.visible)
	print("PASS: Sable’s ", "critical" if critical else "ordinary", " javelin throw keeps the hand empty through the shield finish", " and Skip" if skip_finish else " and map return")

func check_sable_critical(app,foe: Dictionary):
	var sable=app.selected
	var forecast=app.game.forecast(sable,foe)
	var seeded=false
	for seed_value in range(1,512):
		app.game.rng.seed=seed_value
		var state=app.game.rng.state
		if app.game.roll_weapon_hit(forecast.hit) and app.game.rng.randi_range(0,99)<forecast.crit:
			app.game.rng.state=state;seeded=true;break
	assert(seeded)
	assert(forecast.damage>0)
	foe.hp=1
	app.click_tile(app.game.pos(foe))
	assert(app.target==foe)
	var set_in_frame=false
	var tip_contact=false
	var back_in_cover=false
	var finish={"feet":[],"shield":Quaternion.IDENTITY,"close":false,"settled":false}
	app.player_attack()
	while app.busy:
		await process_frame
		var actors=app.stage.get_children().filter(func(node):return node is Imported)
		var fighters=actors.filter(func(node):return node.model.get_meta("company_art","")=="recruit_sable")
		if fighters.is_empty():continue
		var actor=fighters[0]
		if actor.pose_name=="critical_windup":
			assert(actor.player.assigned_animation==SableMotion.CRITICAL)
			var opening=app.camera.get_viewport().get_visible_rect().grow(-12)
			if absf(app.camera.fov-43.0)<.07:
				set_in_frame=opening.has_point(app.camera.unproject_position(actor.socket_position("guard"))) and opening.has_point(app.camera.unproject_position(actor.socket_position("gaze"))) and opening.has_point(app.camera.unproject_position(actor.socket_position("trail_tip")))
		var impact=app.stage.get_node_or_null("CombatImpact")
		if actor.pose_name=="strike" and impact!=null and not tip_contact:
			assert(actor.player.assigned_animation==SableMotion.CRITICAL)
			assert(actor.socket_position("trail_tip").distance_to(impact.global_position)<.014)
			tip_contact=true
		if actor.pose_name=="recover" and tip_contact:
			assert(actor.player.assigned_animation==SableMotion.CRITICAL)
			back_in_cover=back_in_cover or actor.player.current_animation_position>=SableMotion.CRITICAL_COVER
		if actor.pose_name in ["victory_flourish","victory"]:sample_shield_finish(app,actor,finish,false)
	assert(sable.acted and foe.hp==0 and set_in_frame and tip_contact and back_in_cover and finish.close and finish.settled and app.world.visible)
	print("PASS: Sable’s critical thrust finds real contact, recovers the shield, and frames the planted finish with spear held")

func sample_shield_finish(app,actor,seen: Dictionary,thrown: bool):
	var weapon=actor.equipment.get_node("Weapon")
	assert(weapon.visible!=thrown)
	if actor.pose_name=="victory":
		assert(is_zero_approx(actor.equipment.finish))
		seen.settled=true
		return
	assert(actor.player.assigned_animation==SableMotion.FINISH)
	var rig=actor.equipment.arms.rig
	var shield=rig.get_node("KnightShield/Plate")
	var feet=["foot_l","foot_r"].map(func(foot):return rig.to_global(rig.get_bone_global_pose(rig.find_bone(foot)).origin))
	if seen.feet.is_empty():
		seen.feet=feet
		seen.shield=shield.global_basis.orthonormalized().get_rotation_quaternion()
	for index in feet.size():assert(feet[index].distance_to(seen.feet[index])<.006)
	if actor.equipment.finish<.83 or absf(app.camera.fov-44.0)>.09:return
	assert(seen.shield.angle_to(shield.global_basis.orthonormalized().get_rotation_quaternion())>.18)
	assert(-actor.global_basis.z.normalized().dot(actor.global_position.direction_to(app.camera.global_position))>.24)
	var frame=app.camera.get_viewport().get_visible_rect().grow(-8)
	var points=feet+[actor.socket_position("gaze"),actor.socket_position("guard")]
	if not thrown:points.append(actor.socket_position("trail_tip"))
	var pixels=points.map(func(point):return app.camera.unproject_position(point))
	assert(pixels.all(func(pixel):return frame.has_point(pixel)),str([frame,pixels]))
	seen.close=true

func check_shield_recoil(app,sable: Dictionary,foe: Dictionary,training: String,critical=false):
	var assailant=foe.duplicate()
	var arrow=training=="bastion"
	assailant.job="Ranger" if arrow else "Knight"
	assailant.weapon="bow" if arrow else "lance"
	assailant.item="longbow" if arrow else "iron_lance"
	assailant.x=sable.x+(-2 if arrow else 1);assailant.y=sable.y
	var damage=15 if critical else 2
	var landed={"actor":assailant.id,"target":sable.id,"damage":damage,"remaining":sable.hp-damage,"hit":true,"crit":critical}
	var reply={"actor":sable.id,"target":assailant.id,"damage":0,"remaining":assailant.hp,"hit":false,"crit":false}
	var before=app.game.save_data("battle").duplicate(true)
	var seen={"brace":false,"recoil":false,"stand":false,"reply":false,"contact":Vector3.ZERO,"flight":false}
	var skip=training=="sentinel"
	var hit_pose="critical_stagger" if critical else "shield_hit"
	var recovery_pose="critical_hit_recover" if critical else "shield_recover"
	var clip=SableMotion.CRITICAL_RECOIL if critical else SableMotion.RECOIL
	var observe=func():
		if not app.stage.visible:return
		var actors=app.stage.get_children().filter(func(node):return node is Imported and node.model.get_meta("company_art","")=="recruit_sable")
		if actors.is_empty():return
		var actor=actors[0]
		if actor.pose_name=="guard" and actor.player.current_animation_position>=SableMotion.BRACE-.002:
			seen.brace=true
			seen.contact=actor.socket_position("guard")
		if actor.pose_name=="guard" and app.stage.get_node_or_null("CombatProjectile")!=null:
			assert(app.stage.get_node("CombatProjectile").destination.distance_to(actor.socket_position("guard"))<.012)
			seen.flight=true
		if actor.pose_name==hit_pose:
			assert(seen.brace and actor.player.assigned_animation==clip)
			var impact=app.stage.get_node_or_null("CombatImpact")
			assert(impact!=null and impact.global_position.distance_to(seen.contact)<.012 and impact.amount.text==str(damage))
			var frame=app.camera.get_viewport().get_visible_rect().grow(-10)
			assert(frame.has_point(app.camera.unproject_position(impact.global_position)))
			seen.recoil=true
			if skip:app.skip_combat=true
		if actor.pose_name==recovery_pose:
			seen.stand=true
			if critical:
				var rig: Skeleton3D=actor.skeletons[0]
				var frame=app.camera.get_viewport().get_visible_rect().grow(-8)
				var points=[actor.socket_position("guard"),actor.socket_position("gaze")]
				for joint in ["foot_l","foot_r"]:points.append(rig.to_global(rig.get_bone_global_pose(rig.find_bone(joint)).origin))
				for point in points:assert(frame.has_point(app.camera.unproject_position(point)))
		if actor.pose_name in ["windup","throw_windup"]:
			assert(seen.stand)
			seen.reply=true
	process_frame.connect(observe)
	await app.cinematic(assailant,sable,[landed,reply],{sable.id:sable.hp,assailant.id:assailant.hp})
	process_frame.disconnect(observe)
	assert(seen.recoil and seen.flight==arrow and seen.stand!=skip and seen.reply!=skip)
	assert(app.game.save_data("battle")==before and app.world.visible and not app.stage.visible)
	print("PASS: Sable catches the ", "critical " if critical else "", "arrow" if arrow else "lance", " on her actual shield", " and skip clears the scene" if skip else ", recovers, then counters")

func check_shield_slip(app,sable: Dictionary,foe: Dictionary,training: String):
	var arrow=training.is_empty()
	var skip=training=="sentinel"
	var assailant=foe.merged({"job":"Ranger" if arrow else "Knight","weapon":"bow" if arrow else "lance",
		"item":"longbow" if arrow else "iron_lance","x":sable.x-2 if arrow else sable.x+1,"y":sable.y},true)
	var missed={"actor":assailant.id,"target":sable.id,"damage":0,"remaining":sable.hp,"hit":false,"crit":false}
	var counter={"actor":sable.id,"target":assailant.id,"damage":3,"remaining":assailant.hp-3,"hit":true,"crit":false}
	var before=app.game.save_data("battle").duplicate(true)
	var frame={"feet":[],"shield":Vector3.ZERO,"gaze":0.0,"flight":false,"turned":false,"miss":false,"recovery":false,"counter":false,"shield_view":false}
	var observe=func():
		if not app.stage.visible:return
		var actors=app.stage.get_children().filter(func(node):return node is Imported and node.model.get_meta("company_art","")=="recruit_sable")
		if actors.is_empty():return
		var actor=actors[0]
		var rig=actor.model.get_node("Rig/Armature/Skeleton3D")
		var feet=["foot_l","foot_r"].map(func(bone):return rig.get_bone_global_pose(rig.find_bone(bone)).origin)
		var shield=actor.socket_node("guard").global_basis.z.normalized()
		var gaze=actor.socket_position("gaze")
		if actor.pose_name=="idle" and not frame.turned:
			frame.feet=feet;frame.shield=shield;frame.gaze=gaze.y
		if app.stage.get_node_or_null("CombatProjectile")!=null and not frame.recovery:frame.flight=true
		if actor.pose_name in ["evade","evade_recover"]:
			assert(actor.player.assigned_animation==SableMotion.EVADE and actor.equipment.holding and is_zero_approx(actor.position.z))
			for index in feet.size():assert(feet[index].distance_to(frame.feet[index])<.035)
			if frame.gaze-gaze.y>.20 and shield.angle_to(frame.shield)>.44:
				var view=app.camera.get_viewport().get_visible_rect().grow(-8)
				assert(view.has_point(app.camera.unproject_position(gaze)))
				assert(view.has_point(app.camera.unproject_position(actor.socket_position("guard"))))
				frame.turned=true
				if skip:app.skip_combat=true
			if actor.pose_name=="evade_recover":frame.recovery=true
			var result=app.stage.get_node_or_null("CombatImpact")
			if result!=null and result.amount.text=="MISS":
				assert(result.get_node_or_null("ContactLight")==null)
				frame.miss=true
				if not arrow and absf(app.camera.fov-44.0)<.12:frame.shield_view=true
		if actor.pose_name in ["windup","throw_windup"]:
			assert(frame.recovery and frame.miss)
			frame.counter=true
	process_frame.connect(observe)
	await app.cinematic(assailant,sable,[missed,counter],{sable.id:sable.hp,assailant.id:assailant.hp})
	process_frame.disconnect(observe)
	assert(frame.turned and frame.flight==arrow and frame.recovery!=skip and frame.counter!=skip)
	if not arrow and not skip:assert(frame.shield_view)
	assert((frame.miss or skip) and app.game.save_data("battle")==before and app.world.visible and not app.stage.visible)
	print("PASS: Sable turns her shield and slips the ","arrow" if arrow else "thrust"," with planted feet and a held spear", " before Skip" if skip else " before recovering and countering")
