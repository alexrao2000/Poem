extends SceneTree

const Draft=preload("res://scripts/campaign_draft.gd")
const Rules=preload("res://scripts/rules.gd")
const MapHeal=preload("res://scripts/map_heal.gd")
const Shot=preload("res://scripts/map_projectile.gd")
const Impact=preload("res://scripts/map_impact.gd")
const Shutdown=preload("helpers/game_shutdown.gd")

var app
var actor_id=""
var releases=0

func _initialize():call_deferred("run")

func observe_effect(effect):
	if not (effect is Shot or effect is MapHeal or effect is Impact):return
	var actor=app.unit_nodes[actor_id]
	if effect is Impact and actor_id in ["recruit_sable","recruit_tem"]:return
	assert(actor.player.state=="act" and actor.player.index==1)
	var source=app.map_release_point(actor)
	if effect is MapHeal or effect is Shot:
		assert(source.distance_to(app.map_contact_point(actor))>.02)
		await process_frame
		if effect is MapHeal:assert(effect.origin.is_equal_approx(source))
		else:
			var travel=effect.destination-source
			assert((effect.origin-source).cross(travel.normalized()).length()<.0001)
	releases+=1

func run():
	app=load("res://main.tscn").instantiate();app.settings_path="";app.save_path=""
	root.add_child(app);await process_frame
	var draft=Draft.new();draft.load_roads_between_template()
	app.game=Rules.new(draft.compile(false).content)
	var game=app.game;game.chapter=22
	game.deployed=Array(app.CharterArt.cast.keys());game.start_battle()
	app.make_map();app.show_battle()
	var timings={}
	for unit in game.living("player"):
		if not app.CharterArt.cast.has(unit.id):continue
		var figure=app.unit_nodes[unit.id]
		var asset=figure.player.asset
		assert(asset.get("id")=="recruit."+unit.id)
		var atlas=app.map_catalog.textures[asset.id].get_image()
		if atlas.is_compressed():assert(atlas.decompress()==OK)
		var cell_size=atlas.get_width()/8
		assert(atlas.get_size()==Vector2i(8,4)*cell_size)
		for i in asset.frames.size():
			var frame=asset.frames[i];var r=frame.rect
			var cell=Vector2i(i%8,i/8)*cell_size
			var bounds=atlas.get_region(Rect2i(cell,Vector2i.ONE*cell_size)).get_used_rect()
			if unit.id=="recruit_sable":assert(Rect2i(1,1,cell_size-2,cell_size-2).encloses(bounds),"Every lance tip fits in its own cell")
			var crop=Rect2i(r[0],r[1],r[2],r[3])
			assert(crop.encloses(Rect2i(bounds.position+cell,bounds.size)) and crop.get_area()<128*128)
			assert(frame.has("hoof_span_px")==(unit.id=="recruit_jory"))
			if frame.has("hoof_span_px"):assert(frame.hoof_span_px[1]>frame.hoof_span_px[0])
		timings[asset.clips.act.east.duration_ms[0]]=true
		for facing in ["south","east","north","west"]:
			figure.player.play("act",facing,true)
			figure.player.advance(float(figure.player.clip().duration_ms[0])*.001+.001);figure.update_frame()
			var current=asset.frames[figure.player.frame_index()]
			assert(current.has("release_px")==(unit.weapon in ["staff","bow"] or unit.item=="javelin"))
			if current.has("release_px"):
				var offset=app.map_release_point(figure)-figure.sprite.global_position
				var scale_value=asset.source_pixel_scale*figure.sprite.pixel_size
				assert(is_equal_approx(offset.dot(app.camera.global_basis.x)/scale_value,float(current.release_px[0])))
				assert(is_equal_approx(-offset.dot(app.camera.global_basis.y)/scale_value,float(current.release_px[1])))
		actor_id=unit.id;var before=releases
		app.pieces.child_entered_tree.connect(observe_effect)
		if unit.weapon=="staff":
			var patient=game.living("player").filter(func(u):return u.id!=unit.id)[0]
			await app.map_heal_feedback(unit,patient,3)
		else:
			var foe=game.living("enemy")[0];foe.x=unit.x+(3 if unit.weapon=="bow" else 2 if unit.item=="javelin" else 1);foe.y=unit.y
			app.refresh_pieces()
			await app.map_combat_feedback([{"actor":unit.id,"target":foe.id,"hit":true,"crit":false,"damage":2,"remaining":foe.hp}])
		app.pieces.child_entered_tree.disconnect(observe_effect)
		assert(releases==before+1)
	assert(timings.size()==6)
	await Shutdown.dispose(app)
	print("PASS: 192 cropped Charter map frames, four directional weapon sockets for each ranged pose, hoof contacts and all six live action releases")
	quit()
