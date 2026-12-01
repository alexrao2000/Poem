extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Setups=preload("res://scripts/debug_experiments.gd")
const Imported=preload("res://scripts/imported_fighter.gd")

func _initialize():call_deferred("run")

func run():
	var app=load("res://main.tscn").instantiate()
	app.settings_path="";app.save_path="/private/tmp/poem-transfer-class-%d.json"%Time.get_ticks_usec()
	root.add_child(app);await process_frame
	var content=app.roads_between_campaign().content
	var game=Rules.new(content);app.game=game
	assert(Setups.start(game,"second_colors",22))
	var lyra=game.roster[0]
	app.show_dossier(lyra);app.ui.find_child("ClassTransfer",true,false).pressed.emit()
	var select=app.ui.find_child("TransferClassChoice",true,false)
	for i in select.item_count:
		if select.get_item_text(i)=="Warden":select.item_selected.emit(i);break
	lyra.hp=lyra.max_hp-4;lyra.assigned_skills=["steady_hand"]
	app.ui.find_child("ConfirmClassTransfer",true,false).pressed.emit()
	assert(lyra.job=="Warden" and lyra.hp==lyra.max_hp-4 and lyra.item=="field_staff" and not lyra.has("assigned_skills"))
	var resumed=Rules.new(content);assert(resumed.load_game(app.campaign_save_path())=="camp")
	assert(resumed.roster[0].job=="Warden" and not game.Retraining.transfer(game,lyra,"Knight"))
	game.chapter=25;game.trials.flags.family_traditions=true
	game.trials.flags.convoy=true;game.trials.flags.proficiency=true
	app.preferences.values.character_models="revised";app.prepare_stage_preview({"environment":"village"})
	var choices={"recruit_sable":"Warden","recruit_meret":"Vanguard","recruit_jory":"Knight","recruit_tem":"Rider","recruit_linnet":"Arcanist","recruit_arden":"Duelist","lyra":"Warden"}
	for u in game.roster:
		if not choices.has(u.id):continue
		var next=choices[u.id]
		if u.id!="lyra":
			var old_weapon=u.weapon;var old_item=u.item;var same=game.content.classes[next].weapon==u.weapon
			var relative=game.Families.elder(game,u)
			relative.weapon_exp=16
			assert(game.Families.claim(game,u,game.Families.options(game,u,relative).back()))
			u.forge_levels={};u.forge_levels[game.DEFAULT_ITEMS[old_weapon]]=1
			u.weapon_uses={};u.weapon_uses[old_item]=2
			var old_points=game.Workshop.points(u);var level=u.level
			assert(game.Retraining.transfer(game,u,next) and u.level==level)
			assert(game.Workshop.points(u)==(old_points if same else 0))
			assert(u.item==(old_item if same else game.DEFAULT_ITEMS[u.weapon]))
			assert(old_item in game.Supply.pack(game,u) and u.weapon_uses[old_item]==2)
			assert(game.valid_unit(u,false))
			var skill=u.inheritance.skill
			assert(game.Skills.known(game,u,skill)==game.Skills.eligible(u,skill))
		var visual=u.duplicate(true);visual.team="player"
		var actor=app.make_fighter(visual,Vector3.ZERO)
		assert(actor is Imported and actor.model.get_meta("company_art","")==("lyra_promotion" if u.id=="lyra" else u.id),u.id+" needs their original head on the new class rig")
		assert(actor.kind==u.weapon)
		var sprite=app.map_catalog.asset_id_for(visual)
		var base="unit."+str(u.job).to_lower()
		assert(sprite=="uniform."+u.id+"."+str(u.job).to_lower())
		var entry=app.map_catalog.assets[sprite]
		assert(entry.clips==app.map_catalog.assets[base].clips)
		var dyed=app.map_catalog.preview_sprite(visual)
		assert(dyed==app.map_catalog.preview_sprite(visual))
		var frame=entry.clips.idle.south.frames[0]
		var field=dyed.get_image();var plain=app.map_catalog.frame_texture(base,frame).get_image()
		var altered=0;var preserved=0
		for y in field.get_height():
			for x in field.get_width():
				var ink=plain.get_pixel(x,y);var color=field.get_pixel(x,y)
				assert(ink.a==color.a)
				if ink.a>.9:
					if ink==color:preserved+=1
					else:altered+=1
		assert(altered>60 and preserved>altered,u.id+" needs distinct cloth and intact face, weapon and outline pixels")
		assert(app.map_catalog.spent_frame_texture(sprite,frame)!=null)
		actor.pose("idle",.01);await actor.pose_tween.finished
		actor.queue_free();await process_frame
	game.trials.flags.class_transfer=false
	game.deployed=["lyra","recruit_sable","recruit_meret","recruit_tem"]
	game.start_battle()
	var battle=JSON.parse_string(JSON.stringify(game.save_data("battle")))
	assert(resumed.restore_save(battle)=="battle")
	assert(resumed.living("player")[0].weapon=="staff")
	var tampered=battle.duplicate(true);tampered.roster[0].class_transfer.from="Ranger"
	assert(not game.valid_save(tampered))
	var meret=game.roster.filter(func(u):return u.id=="recruit_meret")[0]
	assert(game.promote(meret,game.promotion_options(meret)[0].id))
	var early=Rules.new(content)
	assert(not early.Retraining.transfer(early,early.roster[0],"Knight"))
	early.trials.flags.class_transfer=true
	assert(not early.Retraining.transfer(early,early.roster[-1],"Knight"))
	await preload("helpers/game_shutdown.gd").dispose(app);await process_frame
	print("PASS: class transfer UI, six recruit identities on new class rigs, family skills, preserved equipment, rank changes, deployment, promotions and saves")
	quit()
