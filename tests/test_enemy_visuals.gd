extends SceneTree
# Exercise real atlas pixels and animation selection, including missing-art
# fallback. Army colors belong to the texture; only the spent state tints them.
const Catalog=preload("res://scripts/campaign_catalog.gd")
const Commanders=preload("res://scripts/commanders.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Unit=preload("res://scripts/campaign_map_unit.gd")
const Rules=preload("res://scripts/rules.gd")
const Fighters=preload("res://scripts/fighters.gd")
const RigTest=preload("res://tests/test_rig_batching.gd")
func _initialize():call_deferred("run")
func run():
 var catalog=Catalog.new();assert(catalog.open("res://visuals/units.json") and catalog.enemy_errors.is_empty())
 var stage=Node3D.new();root.add_child(stage)
 var game=Rules.new();var seen={};var poses=0
 var painter=Fighters.new()
 for source in game.roster:
  if seen.has(source.job):continue
  seen[source.job]=true
  var unit=source.duplicate(true);unit.team="enemy";unit.acted=false
  var id="enemy."+unit.job.to_lower();var entry=catalog.assets[id]
  var actor=Unit.new();stage.add_child(actor);actor.configure(catalog,unit)
  assert(actor.visual_id==id and entry.frames.size()==12)
  var pixels=catalog.textures[id].get_image()
  assert(pixels.get_pixel(0,0).a==0,"Enemy artwork retains alpha transparency")
  for frame in entry.frames:
   var r=frame.rect;var coverage=0
   for y in range(r[3]):
    for x in range(r[2]):
     if pixels.get_pixel(r[0]+x,r[1]+y).a>=.4:
      coverage+=1
      assert(x>0 and y>0 and x<r[2]-1 and y<r[3]-1,"Every pose has clear edges without a neighboring weapon or figure")
   assert(coverage>100);poses+=1
  for state in ["idle","move","act","hurt","defeated"]:
   for facing in ["north","south","east","west"]:
    actor.player.play(state,facing,true);actor._process(0)
    assert(actor.sprite.modulate==Color.WHITE,"Enemy skin, horses and steel keep authored colors")
    assert(actor.sprite.scale==Vector3(entry.source_pixel_scale,entry.source_pixel_scale,1),"Animation frames retain consistent source density")
    actor.spent=true;actor._process(0)
    assert(actor.sprite.modulate==Color(.78,.78,.78) and actor.sprite.texture==catalog.spent_frame_texture(id,actor.player.frame_index()),"Spent enemy uses the same grayscale treatment without an additional red tint")
    actor.spent=false
  actor.player.play("act","west",true);actor.player.advance(.13);actor.update_frame()
  assert(actor.sprite.flip_h,"West attack mirrors its directional strike")
  var frame=entry.frames[actor.player.frame_index()]
  assert(actor.sprite.offset.x==frame.pivot_px[0]-frame.rect[2])
  actor.queue_free()
  catalog.assets.erase(id)
  actor=Unit.new();stage.add_child(actor);actor.configure(catalog,unit);actor._process(0)
  assert(actor.visual_id=="unit."+unit.job.to_lower() and actor.sprite.modulate==Color(1,.72,.68),"Missing enemy art retains the compatible tinted class fallback")
  actor.spent=true;actor._process(0)
  assert(actor.sprite.modulate==Color(.78,.78,.78),"Missing enemy artwork also uses neutral grayscale after acting")
  actor.queue_free();catalog.assets[id]=entry
  # Reusing a recruit-like ID cannot leak goggles, hair, signature armor or a
  # pale named horse into an anonymous enemy class.
  unit.id="enemy_qa_"+unit.job
  var anonymous=painter.build(stage,unit,Vector3.ZERO);anonymous.set_process(false);anonymous.pose_tween.kill()
  var profile=painter.enemy_looks[unit.job]
  assert(anonymous.get_meta("costume_colors")=={"cloth":Color(profile.cloth),"cape":Color(profile.cape)})
  if unit.job!="Knight":
   assert(anonymous.bone("Head").get_meta("hair_style")==profile.hair_style and anonymous.bone("Head").get_meta("face_variant")==int(profile.face_variant),"Close-up hair and facial features follow the class portrait archetype")
  if unit.job=="Rider":assert(anonymous.get_meta("mount_appearance").coat=="77513a","Enemy cavalry retain natural brown horses")
  var reference=RigTest.signature(anonymous)
  for recruit_id in ["lyra","petra","una"]:
   unit.id=recruit_id
   var named=painter.build(stage,unit,Vector3.ZERO);named.set_process(false);named.pose_tween.kill()
   RigTest.equivalent(reference,RigTest.signature(named))
   named.queue_free()
  anonymous.queue_free()
 assert(poses==96 and seen.size()==8)
 var before=catalog.assets.keys()
 assert(not catalog.add_enemies("res://campaign_visuals.json") and catalog.assets.keys()==before,"Enemy supplements cannot inject recruit identities")
 assert(not catalog.add_enemies("res://visuals/units.json") and catalog.assets.keys()==before,"Enemy supplements cannot replace class art")
 assert(catalog.open("res://visuals/units.json") and catalog.enemy_errors.is_empty(),"Reopening clears supplemental errors")
 verify_commanders(catalog,stage)
 stage.queue_free();await process_frame
 print("PASS: 8 matching enemy archetypes, 96 isolated poses, authored colors, directional pivots, 24 recruit-ID collision checks, natural mounts and class fallback")
 quit()

func verify_commanders(catalog,stage):
 assert(catalog.commander_errors.is_empty())
 var draft=Draft.new();draft.load_roads_between_template()
 var game=Rules.new(draft.compile(false).content)
 var textures={}
 var poses=0
 for chapter in game.content.chapters.size():
  game.chapter=chapter;game.start_battle()
  var officer=game.living("enemy")[0]
  var profile=Commanders.portrait_profile(officer)
  if profile.is_empty():continue
  var identity="commander."+profile.id
  var enemy_class="enemy."+officer.job.to_lower()
  assert(catalog.asset_id_for(officer)==identity)
  assert(catalog.asset_id_for(officer.merged({"boss":false},true))==enemy_class)
  assert(catalog.asset_id_for(officer.merged({"name":"Unknown captain"},true))==enemy_class)
  var artwork=catalog.textures[identity]
  assert(not textures.has(artwork.resource_path))
  textures[artwork.resource_path]=true
  var entry=catalog.assets[identity]
  assert(entry.frames.size()==32)
  var actor=Unit.new();stage.add_child(actor);actor.configure(catalog,officer)
  assert(actor.sprite.texture.atlas==artwork and actor.get_node("CommanderInsignia").position.y>=.93)
  for direction in ["south","west","east","north"]:
   for state in ["idle","move","act","hurt","defeated"]:
    actor.player.play(state,direction,true)
    actor.update_frame()
    assert(actor.sprite.texture.atlas==artwork and not actor.sprite.flip_h)
    assert(actor.sprite.scale==Vector3(entry.source_pixel_scale,entry.source_pixel_scale,1))
   var strike=entry.frames[int(entry.clips.act[direction].frames[1])]
   assert(strike.has("release_px")== (officer.weapon in ["bow","staff"] or officer.item=="javelin"))
  for frame in entry.frames:
   if officer.job=="Rider":assert(frame.has("hoof_span_px"))
   poses+=1
  actor.free()
  catalog.assets.erase(identity)
  assert(catalog.asset_id_for(officer)==enemy_class,"Missing personal art keeps class animations")
  catalog.assets[identity]=entry
 assert(textures.size()==25 and poses==800)
 print("PASS: all 25 charted commanders use 800 personal map frames, four facings, crown anchors, release points, mounted footprints and class fallbacks")
