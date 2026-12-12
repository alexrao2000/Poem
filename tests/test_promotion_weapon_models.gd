extends SceneTree

const Draft=preload("res://scripts/campaign_draft.gd")
const Rules=preload("res://scripts/rules.gd")
const Imported=preload("res://scripts/imported_fighter.gd")
const Vertices=preload("helpers/authored_vertices.gd")
const Shutdown=preload("helpers/game_shutdown.gd")

func _initialize():call_deferred("run")

func sample_pose(actor,key: String,fraction: float):
	for listener in actor.pose_listeners:listener.combat_pose(key)
	var mapping=actor.poses[key]
	actor.player.get_animation(mapping.clip).loop_mode=Animation.LOOP_NONE
	actor.player.stop();actor.player.play(mapping.clip,0)
	actor.player.seek(lerpf(mapping.from,mapping.to,fraction),true,true)
	actor.player.pause();actor.refresh_skeleton()

func run():
	var app=load("res://main.tscn").instantiate()
	app.settings_path="";app.save_path="/private/tmp/poem-promotion-weapon-models-%d.json"%Time.get_ticks_usec()
	root.add_child(app);await process_frame
	var draft=Draft.new();draft.load_roads_between_template()
	app.game=Rules.new(draft.compile().content)
	var game=app.game;game.chapter=25;game.trials.flags.promotion_weapons=true
	app.preferences.values.character_models="revised"
	var stage=Node3D.new();root.add_child(stage)
	var sample_count=0
	var lowest=INF
	for id in ["lyra","cassian","rhea","recruit_arden","sera","ari","faye","recruit_tem"]:
		var unit: Dictionary=game.roster.filter(func(row):return row.id==id)[0]
		if unit.level<10:game.award_xp(unit,(10-int(unit.level))*100-int(unit.xp))
		var lance=unit.job=="Vanguard"
		var promotion="standard_bearer" if lance else "pathfinder"
		assert(game.promote(unit,promotion),"Eligible company member "+id)
		var primary=unit.item
		var main=app.make_fighter(unit.merged({"team":"player"},true),Vector3.ZERO,stage)
		assert(main is Imported and main.get_meta("promotion_look")==promotion)
		var primary_identity=main.model.get_meta("character_identity")
		var primary_cloth=main.model.get_meta("costume_colors")
		main.queue_free();await process_frame
		var builder=app.debug_vanguard if lance else app.debug_ranger
		for item in ["iron_lance","javelin"] if lance else ["iron_sword","estoc"]:
			assert(game.equip(unit,item))
			var snapshot=game.save_data("camp").duplicate(true)
			var actor=app.make_fighter(unit.merged({"team":"player"},true),Vector3(35,.65,0),stage)
			assert(actor is Imported and builder.sidearm_models.issues.is_empty(),"Missing fitted %s %s model: %s"%[id,item,builder.sidearm_models.issues])
			await process_frame
			assert(actor.model.get_meta("character_identity")==primary_identity and actor.model.get_meta("costume_colors")==primary_cloth)
			assert(actor.kind==unit.weapon and actor.equipment.equipped==item and actor.get_meta("promotion_look")==promotion)
			var rig=actor.model.get_node("Rig/Armature/Skeleton3D")
			var identity=actor.model.get_node("Identity")
			identity.set_process(false)
			assert(not rig.has_node("KnightCuirass") and not actor.sockets.has("guard"))
			if not lance:
				assert(rig.get_node("ArrowBelt").bone_name=="pelvis" and rig.has_node("ArrowBelt/Quiver/QuiverFeathers"))
			if id.begins_with("recruit_"):assert(actor.model.get_meta("company_art")==id)
			if lance:verify_lance_stance(actor,rig,id)
			var action="throw" if item=="javelin" else "strike"
			for frame in [0.0,.25,.5,.75,1.0]:
				sample_pose(actor,action,frame)
				var points=actor.weapon_trail_points()
				var minimum_span=.025 if item=="estoc" else .25
				assert(points.size()==2 and points[0].is_finite() and points[1].is_finite() and points[0].distance_to(points[1])>minimum_span,"Invalid weapon trail for %s %s"%[id,item])
			var cache=Vertices.prepare(actor).filter(func(entry):
				var material=entry[0].get_active_material(0)
				return not (material is ShaderMaterial and material.shader.resource_path.ends_with("character.gdshader") and material.get_shader_parameter("cloth_floor_enabled")))
			identity.hair_motion.update(0,"down",2)
			for step in range(65):
				sample_pose(actor,"down",step/64.0)
				var floor=Vertices.minimum(actor,cache)-actor.global_position.y
				lowest=minf(lowest,floor);sample_count+=1
				if floor<=-.015:
					for entry in cache:
						var depth=Vertices.minimum(actor,[entry])-actor.global_position.y
						if depth<-.015:print(entry[0].get_path()," ",depth)
				assert(floor>-.015,"%s %s penetrates the floor at frame %d by %.3f m"%[id,item,step,-floor])
			assert(game.save_data("camp")==snapshot)
			actor.queue_free();await process_frame
		assert(game.equip(unit,primary))
	stage.queue_free();await process_frame
	await Shutdown.dispose(app)
	print("PASS: revised primary and secondary rigs for six company members and two Charter recruits, independent presentation, %d fallen poses, lowest %.3f m"%[sample_count,lowest])
	quit()

func verify_lance_stance(actor,rig: Skeleton3D,id: String):
	assert(actor.poses.windup.camera=="lance_guard" and actor.poses.throw.clip=="LanceThrow",id)
	assert(actor.poses.critical_strike.clip=="LanceStrike",id)
	var pelvis=rig.find_bone("pelvis")
	var feet=["foot_l","ball_l","foot_r","ball_r"].map(rig.find_bone)
	for side in [-1,1]:
		actor.rotation.y=-side*PI/2
		var target=actor.global_position+Vector3(2.1*side,1.16,0)
		actor.aim_at(target)
		sample_pose(actor,"windup",0.0)
		var planted=feet.map(func(bone):return rig.get_bone_global_pose(bone).origin)
		var idle_hip=rig.get_bone_global_pose(pelvis).origin
		var carry=actor.socket_position("trail_tip")
		for phase in ["windup","strike","recover"]:
			assert(actor.poses[phase].clip=="StandardBearerThrust",id)
			for step in range(17):
				sample_pose(actor,phase,step/16.0)
				for index in feet.size():
					var gap=rig.get_bone_global_pose(feet[index]).origin.distance_to(planted[index])
					assert(gap<.009,"%s lost planted foot contact by %.3f m"%[id,gap])
			if phase=="strike":
				var hip=rig.get_bone_global_pose(pelvis).origin-idle_hip
				assert(hip.z>.10 and hip.y<-.09,"%s needs a forward weight shift"%id)
				assert(actor.weapon_trail_points()[1].distance_to(target)<.008,"%s lost spear contact"%id)
		assert(actor.socket_position("trail_tip").distance_to(carry)<.003,"%s needs to return to carry"%id)
	actor.rotation.y=0.0
	actor.clear_aim()
