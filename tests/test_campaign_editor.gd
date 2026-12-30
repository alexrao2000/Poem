extends SceneTree
const Draft=preload("res://scripts/campaign_draft.gd")
const Rules=preload("res://scripts/rules.gd")
const Tactics=preload("res://scripts/tactics.gd")
const Valley=preload("res://scripts/world_map_battle.gd")
const Route=preload("res://scripts/campaign_route.gd")
const Backdrop=preload("res://scripts/dialogue_backdrop.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
const Grid=preload("res://scripts/campaign_editor_grid.gd")

func _initialize():call_deferred("run")

func canonical(data):return JSON.parse_string(JSON.stringify(data))

func check_large_battle_grid():
 var draft=Draft.new();draft.data=draft.new_document(false)
 var level=draft.data.chapters[0].level
 var far=Draft.MAX_BOARD-Vector2i.ONE
 draft.resize_map(level,Draft.MAX_BOARD)
 draft.paint(level,far,"h")
 assert(draft.playtest_problem().is_empty(),draft.playtest_problem())
 var imported=Draft.new();assert(imported.decode(draft.encode()).is_empty())
 var game=Rules.new(imported.compile().content);game.start_battle()
 assert(game.board_size()==Draft.MAX_BOARD and game.terrain(far)=="h")
 assert(game.import_code(game.export_code("battle"))=="battle")
 var too_wide=level.duplicate(true);draft.resize_map(too_wide,Draft.MAX_BOARD+Vector2i.RIGHT)
 assert(draft.map_structure_problem(too_wide).contains("48 tiles wide"))
 var too_tall=level.duplicate(true);draft.resize_map(too_tall,Draft.MAX_BOARD+Vector2i.DOWN)
 assert(draft.map_structure_problem(too_tall).contains("36 tiles tall"))

 var canvas=Grid.new();root.add_child(canvas)
 canvas.configure(level,{})
 canvas.size=Vector2(430,306)
 var overview=canvas.board_rect()
 var fitted_cell=canvas.cell_size()
 assert(Rect2(Vector2.ZERO,canvas.size).encloses(overview))
 assert(canvas.visible_region()==Rect2(Vector2.ZERO,Vector2(Draft.MAX_BOARD)))
 canvas.cursor=far;canvas.change_zoom(2)
 assert(canvas.clip_contents and canvas.cell_size()==fitted_cell*3 and canvas.board_rect().size.y>canvas.size.y)
 assert(canvas.visible_region().get_area()<float(Draft.MAX_BOARD.x*Draft.MAX_BOARD.y))
 var local=canvas.board_rect().position+(Vector2(far)+Vector2(.5,.5))*canvas.cell_size()
 assert(Rect2(Vector2.ZERO,canvas.size).has_point(local) and canvas.tile_at(local)==far)
 var target=[Vector2i(-1,-1)]
 canvas.tile_edited.connect(func(point,_erase):target[0]=point)
 canvas.use_pointer(local,false)
 assert(target[0]==far)
 var middle_drag=InputEventMouseMotion.new();middle_drag.button_mask=MOUSE_BUTTON_MASK_MIDDLE
 middle_drag.relative=Vector2(3000,3000)
 canvas._gui_input(middle_drag)
 assert(canvas.tile_at(canvas.board_rect().position+Vector2.ONE)==Vector2i.ZERO and target[0]==far)
 var arrow=InputEventKey.new();arrow.keycode=KEY_LEFT;arrow.pressed=true
 canvas._gui_input(arrow)
 local=canvas.board_rect().position+(Vector2(canvas.cursor)+Vector2(.5,.5))*canvas.cell_size()
 assert(Rect2(Vector2.ZERO,canvas.size).has_point(local) and canvas.tile_at(local)==far+Vector2i.LEFT)
 canvas.fit_map()
 assert(canvas.board_rect()==overview and canvas.zoom_level==1)

 var release=InputEventMouseButton.new();release.button_index=MOUSE_BUTTON_LEFT
 canvas._gui_input(release)
 var anchor=Vector2(30.75,23.25)
 var wheel=InputEventMouseButton.new();wheel.button_index=MOUSE_BUTTON_WHEEL_UP
 wheel.position=overview.position+anchor*fitted_cell;wheel.pressed=true
 canvas._gui_input(wheel)
 assert(canvas.zoom_level==1,"Ordinary wheel input still scrolls the editor page.")
 wheel.shift_pressed=true
 canvas._gui_input(wheel)
 assert(canvas.zoom_level==2)
 var hovered=(wheel.position-canvas.board_rect().position)/canvas.cell_size()
 assert(hovered.is_equal_approx(anchor),"The same fraction of the same tile stays under the pointer.")
 assert(target[0]==far and canvas.cursor==far+Vector2i.LEFT,"Zooming neither paints nor moves the keyboard cursor.")
 var shortcut=InputEventKey.new();shortcut.keycode=KEY_PLUS;shortcut.pressed=true
 canvas._gui_input(shortcut)
 assert(canvas.zoom_level==3)
 shortcut.keycode=KEY_KP_SUBTRACT
 canvas._gui_input(shortcut)
 assert(canvas.zoom_level==2)
 shortcut.keycode=KEY_0
 canvas._gui_input(shortcut)
 assert(canvas.zoom_level==1 and canvas.board_rect()==overview)
 canvas.free()

func controls(app,text_value: String) -> Button:
 var buttons=app.ui.find_children("*","Button",true,false).filter(func(button):return button.text==text_value and button.is_visible_in_tree() and not button.disabled)
 assert(buttons.size()==1,text_value)
 return buttons[0]

func finish_presentation(app):
 var deadline=Time.get_ticks_msec()+20000
 while (app.busy or app.screen=="dialogue") and Time.get_ticks_msec()<deadline:
  await process_frame
  if app.screen=="dialogue":app.finish_dialogue()
  if app.chapter_card_active:app.chapter_card_skip=true
  if app.phase_banner_active:app.phase_skip=true
  if is_instance_valid(app.reward_panel):app.reward_panel.request_continue()
 assert(not app.busy and app.screen!="dialogue")

func await_phase_dialogue(app,text_value: String):
 var deadline=Time.get_ticks_msec()+3000
 while app.screen!="dialogue" and Time.get_ticks_msec()<deadline:
  if app.chapter_card_active:app.chapter_card_skip=true
  if app.phase_banner_active:app.phase_skip=true
  await process_frame
 assert(app.screen=="dialogue" and app.dialogue_label.text==text_value)

func check_small_section_deployment():
 var draft=Draft.new()
 draft.data=draft.new_document(false)
 draft.data.chapters[0].level.deployment_positions.resize(2)
 draft.data.opening_company.resize(2)
 draft.insert_chapter(0,false)
 var content=draft.compile().content
 var game=Rules.new(content)
 game.new_campaign(true);game.action_saves=true
 var overfull=game.save_data("camp").duplicate(true)
 overfull.deployed=game.available().slice(0,4).map(func(unit):return unit.id)
 assert(overfull.deployed.size()==4)
 var restored=Rules.new(content)
 assert(restored.restore_save(canonical(overfull))=="camp","Recover older authored saves that were allowed to select too many allies.")
 assert(restored.deployed==game.deployed and restored.deployment_slots().size()==2)
 game.trials.flags.section_restarts=true;game.trials.flags.reset_pressure=true
 game.chapter=1;game.deployed=overfull.deployed.duplicate()
 game.start_battle()
 assert(game.trials.checkpoint.chapter==0 and game.trials.checkpoint.deployed.size()==2)
 var leader=game.living("player").filter(func(unit):return unit.id=="lyra")[0]
 leader.hp=0
 assert(game.result()=="defeat" and game.retry_battle())
 assert(game.chapter==0 and game.deployed.size()==2 and game.trials.pressure==1)
 assert(restored.import_code(game.export_code("camp"))=="camp" and restored.deployed==game.deployed)

func check_twelve_opening_recruits():
 var draft=Draft.new();draft.data=draft.new_document(false)
 var first=draft.data.chapters[0];var source=Vector2i(1,3)
 for y in range(3,6):
  for x in range(3,5):
   assert(draft.copy_placement(0,source,Vector2i(x,y)).is_empty())
 for person in draft.data.recruits.slice(0,13):person.chapter=first.key
 draft.data.opening_company=draft.data.recruits.slice(0,12).map(func(person):return person.id)
 draft.insert_chapter(0,false)
 assert(draft.playtest_problem().is_empty(),draft.playtest_problem())
 var game=Rules.new(draft.compile().content)
 game.start_battle()
 assert(game.living("player").size()==12)
 var order=game.deployment_slots();order.reverse()
 assert(game.set_formation_order(order))
 game.advance_chapter()
 assert(game.deployed.size()==6 and game.restore_save(canonical(game.save_data("camp")))=="camp" and game.formation_order==order)
 var imported=Draft.new();assert(imported.decode(draft.encode()).is_empty())
 first.level.deployment_positions.append([5,3])
 assert("up to 12 deployment tiles" in imported.decode(draft.encode()))
 first.level.deployment_positions.pop_back()
 draft.data.opening_company.append(draft.data.recruits[12].id)
 assert("1 to 12 opening company members" in imported.decode(draft.encode()))
 print("PASS: twelve authored opening recruits deploy and a thirteenth recruit or tile is rejected")

func check_tonic_cache_without_dialogue():
 var game=Rules.new()
 game.start_battle()
 var visitor=game.living("player")[0]
 var scene={"id":"tonic_cache","position":[visitor.x,visitor.y],"lines":[],"refill_tonics":true}
 game.info().site_scenes=[scene]
 assert(game.wait_unit(visitor))
 assert(game.pending_site_scenes().is_empty() and game.site_events_at(game.pos(visitor)).size()==1)
 visitor.potions=0
 assert(game.pending_site_scenes().size()==1 and game.complete_site_scene(scene)=={"resupplied":visitor.name})
 assert(visitor.potions==2 and game.complete_site_scene(scene).is_empty())
 assert(game.story_seen.count(game.site_scene_token(scene))==1)
 var reserve=game.roster.filter(func(unit):return not game.trials.joined(game,unit))[0]
 var meeting={"id":"reserve_meeting","position":scene.position,"lines":[],"recruit":reserve.id}
 game.info().site_scenes.append(meeting)
 assert(game.pending_site_scenes()==[meeting] and game.complete_site_scene(meeting)=={"recruited":reserve.name})
 assert(game.complete_site_scene(meeting).is_empty() and game.trials.volunteers.count(reserve.id)==1)

func check_document():
 var draft=Draft.new()
 assert(draft.playtest_problem().is_empty())
 assert(draft.playtest_readiness(0)==["",""])
 var compiled=draft.compile()
 assert(compiled.content.chapters.size()==12 and compiled.content.section_starts==[0,4,8])
 var expected_story=draft.base_story.chapters.duplicate(true)
 for index in expected_story.size():
  for beat in expected_story[index].get("outcomes",[]):
   var source=draft.index_for(beat.chapter) if beat.has("chapter") else index
   beat.token=Rules.Outcomes.token(source,beat.event)
   beat.origin=source
   beat.erase("chapter")
   beat.erase("bridge")
   beat.erase("approach")
   beat.erase("signal")
   beat.erase("reserve_route")
   beat.erase("hazard_turn")
 assert(compiled.story.chapters==expected_story)
 assert(compiled.content.chapters[7].forward_approach==Rules.new().content.chapters[7].forward_approach)
 assert(compiled.content.chapters[4].opening_signals==Rules.new().content.chapters[4].opening_signals)
 assert(compiled.content.chapters[9].opening_hazard==Rules.new().content.chapters[9].opening_hazard)
 assert(canonical(compiled.content.bonds)==canonical(Rules.new().supports.entries))
 assert(compiled.content.trial_scenes==draft.base_trial_scenes)
 var original=draft.encode()
 assert(draft.decode(original).is_empty())
 var broken=canonical(draft.data);broken.chapters[0].level.map[0]="~"
 assert(not draft.decode(JSON.stringify(broken)).is_empty())
 broken=canonical(draft.data);broken.bonds[1].members[0]="lyra"
 assert("unpaired" in draft.decode(JSON.stringify(broken)))
 broken=canonical(draft.data);broken.chapters[0].level.enemies[0].item="field_staff"
 assert("class cannot use" in draft.decode(JSON.stringify(broken)))
 broken=canonical(draft.data);broken.chapters[0].level.route_note=15
 assert("atlas note" in draft.decode(JSON.stringify(broken)))
 broken.chapters[0].level.route_note="Two\nlines"
 assert("atlas note" in draft.decode(JSON.stringify(broken)))
 broken.chapters[0].level.route_note="a".repeat(Draft.MAX_ROUTE_NOTE+1)
 assert("atlas note" in draft.decode(JSON.stringify(broken)))
 broken=canonical(draft.data);broken.chapters[0].phase_scenes=[{"id":"scene_01","phase":"invalid","turn":2,"lines":[]}]
 assert("phase scene" in draft.decode(JSON.stringify(broken)))
 broken=canonical(draft.data);broken.chapters[0].level.enemies[0].arrival_turn=2
 var late_commander=Draft.new();assert(late_commander.decode(JSON.stringify(broken)).is_empty())
 assert("commander must start" in late_commander.playtest_problem())
 assert(late_commander.playtest_readiness(1)==[late_commander.playtest_problem(),""])
 late_commander.data.chapters[0].level.map[0]="~"
 var structure=late_commander.structural_problem(late_commander.data)
 assert(not structure.is_empty() and late_commander.playtest_readiness(1)==[structure,structure])
 assert(canonical(draft.data)==JSON.parse_string(original))
 var selected=draft.insert_chapter(2,true)
 assert(selected==3 and draft.data.chapters[selected].key!="chapter_03")
 var original_first=draft.data.chapters[0].key
 var person=draft.data.recruits.filter(func(recruit):return recruit.id=="oren")[0]
 assert(person.chapter==original_first)
 assert(draft.move_chapter(0,1)==1 and draft.index_for(person.chapter)==1 and draft.data.chapters[0].section)
 var authored=draft.compile()
 assert(authored.content.roster.filter(func(recruit):return recruit.id=="oren")[0].join==1)
 assert(authored.content.bonds[0].chapters==[1,0,2])
 assert(draft.remove_chapter(1)==1 and draft.index_for(person.chapter)==1)
 assert(draft.data.bonds[0].chapters[0]==draft.data.chapters[1].key)
 assert(draft.playtest_problem().is_empty())

func check_long_campaign(path: String):
 var draft=Draft.new()
 while draft.data.chapters.size()<Draft.MAX_CHAPTERS:draft.insert_chapter(draft.data.chapters.size()-1,false)
 var finale=draft.data.chapters[-1]
 finale.level.enemies[0].position=[1,2]
 finale.level.enemy_level=4
 var bond=draft.data.bonds[0]
 bond.chapters[0]=finale.key
 assert(draft.playtest_problem().is_empty(),draft.playtest_problem())
 var content=draft.compile().content
 var game=Rules.new(content)
 game.chapter=31;game.start_battle()
 var hero=game.at(Vector2i(1,3));var enemy=game.at(Vector2i(1,2))
 assert(hero.id=="lyra" and enemy.level==4 and game.can_attack(hero,enemy))
 game.combat(hero,enemy)
 var progress=game.supports.progress(bond.id)
 assert(progress.chapter==31 and progress.points==1 and game.supports.can_read(bond.id,31),str(progress))
 assert(game.save_game(path,"battle"))
 var restored=Rules.new(content)
 var saved=restored.read_saved_data(path)
 assert(not saved.is_empty(),"The chapter 32 save failed validation")
 assert(restored.restore_save(saved)=="battle")
 assert(canonical(restored.supports.progress(bond.id))==canonical(progress))
 var malformed=saved.duplicate(true);malformed.supports[bond.id].chapter=32
 assert(not restored.valid_save(malformed) and not Rules.new().supports.valid_state(saved.supports))

func check_reinforcement_collision(path: String):
 var draft=Draft.new();draft.data=draft.new_document(false)
 var level=draft.data.chapters[0].level;level.objective="rout"
 var delayed=level.enemies[1]
 delayed.position=[0,3];delayed.arrival_turn=2
 var content=draft.compile().content
 var game=Rules.new(content)
 game.trials.flags.reset_pressure=true;game.trials.pressure=1
 game.start_battle()
 assert(game.living("enemy").size()==1 and game.enemy_waves.size()==1)
 game.living("enemy")[0].hp=0
 assert(game.result().is_empty())
 assert(game.move_unit(game.at(Vector2i(1,3)),Vector2i(0,3)))
 assert(game.save_game(path,"battle"))
 var restored=Rules.new(content)
 assert(restored.load_game(path)=="battle" and restored.enemy_waves.size()==1)
 restored.begin_enemy_phase();restored.next_player_turn()
 var arrived=restored.at(Vector2i(0,2))
 assert(arrived.id=="enemy_1" and arrived.held_tonics==1 and restored.at(Vector2i(0,3)).id=="lyra")
 assert(restored.enemy_waves.is_empty() and restored.living("enemy").size()==1)
 assert(restored.save_game(path,"battle") and restored.load_game(path)=="battle")
 restored.begin_enemy_phase();restored.next_player_turn()
 assert(restored.units.filter(func(unit):return unit.id=="enemy_1").size()==1)
 restored.at(Vector2i(0,2)).hp=0
 assert(restored.result()=="victory")

func check_shrinking_board(path: String):
 var draft=Draft.new()
 var stage=draft.insert_chapter(10,false,true)
 var next=draft.data.chapters[stage+1]
 draft.resize_map(next.level,Vector2i(14,10))
 next.level.enemies=next.level.enemies.filter(func(enemy):return draft.walkable(next.level,enemy.position))
 next.level.erase("site_scenes");next.erase("outcomes")
 var content=draft.compile().content
 var game=Rules.new(content)
 game.chapter=stage;game.start_battle()
 var hero=game.living("player")[0]
 var capital=game.objective_position()
 game.at(capital).hp=0;hero.x=capital.x;hero.y=capital.y
 assert(game.result()=="victory")
 var old_battle=game.units.duplicate(true)
 game.finish_chapter()
 assert(game.chapter==stage+1 and game.info().place=="The Sun Engine" and game.units.is_empty())
 assert(game.save_game(path,"camp"))
 var restored=Rules.new(content)
 assert(restored.load_game(path)=="camp" and restored.chapter==game.chapter and restored.units.is_empty())
 var earlier_save=restored.save_data("camp").duplicate(true)
 earlier_save.units=old_battle
 assert(restored.restore_save(canonical(earlier_save))=="camp" and restored.units.is_empty())

func check_section_story():
 var draft=Draft.new()
 var edited=draft.data.chapters[4]
 edited.section_scenes.relief={"title":"Relief at the ridge","lines":[{"speaker":"lyra","text":"The ridge companies are here."}]}
 edited.section_scenes.memorial={"title":"The ridge roll","lines":[{"speaker":"lyra","text":"Open the ridge record."}]}
 assert(draft.move_chapter(4,1)==5)
 var game=Rules.new(draft.compile().content)
 assert(game.trials.scenes.has("relief_5") and not game.trials.scenes.has("relief_4"))
 game.chapter=5;game.permadeath=true;game.trials.flags.section_restarts=true
 game.trials.arrive(game)
 assert(game.trials.next_scene(game)[0].text=="The ridge companies are here.")
 assert(game.trials.scene_title("relief_5")=="Relief at the ridge")
 game.trials.losses.ivo=5;game.trials.queue_scene("memorial_5")
 var memorial=game.trials.next_scene(game)
 assert(memorial[0].text=="Open the ridge record." and "Ivo" in memorial[1].text)

func check_legacy_catalogue():
 var draft=Draft.new()
 draft.data.legacy_stock=[{"id":"pike","cost":1,"losses":1,"legacy_only":true}]
 assert(draft.playtest_problem().is_empty())
 var content=draft.compile().content
 var game=Rules.new(content)
 game.new_campaign(true);game.chapter=4;game.trials.flags.death_legacies=true
 var oren=game.roster.filter(func(unit):return unit.id=="oren")[0]
 assert(not game.equip(oren,"pike") and not game.trials.can_buy(game,"pike"))
 game.start_battle()
 game.units.filter(func(unit):return unit.id=="ivo")[0].hp=0
 game.commit_casualties()
 assert(game.trials.credits==1 and game.trials.can_buy(game,"pike") and game.trials.buy(game,"pike"))
 assert(game.equip(oren,"pike") and game.trials.credits==0 and not game.trials.buy(game,"pike"))
 var restored=Rules.new(content)
 assert(restored.import_code(game.export_code("camp"))=="camp" and restored.trials.purchases==["pike"])

func check_legacy_arrivals():
 var draft=Draft.new()
 var reserve=draft.data.recruits[draft.add_recruit(draft.data.recruits[2],"")]
 reserve.name="Aster"
 draft.data.chapters[-1].section=true
 draft.data.legacy_arrivals=[{"id":reserve.id,"losses":2,"job":"Warden","title":"The keeper’s apprentice",
  "lines":[{"speaker":reserve.id,"text":"The lamps will stay lit."}]}]
 assert(draft.recruit_in_use(reserve.id) and draft.playtest_problem().is_empty())
 var content=draft.compile().content
 var late=Rules.new(content)
 late.new_campaign(true);late.chapter=content.chapters.size()-1;late.trials.flags.section_restarts=true
 late.trials.arrive(late)
 assert(not late.available().any(func(member):return member.id==reserve.id))
 var game=Rules.new(content)
 game.new_campaign(true);game.trials.flags.death_legacies=true;game.start_battle()
 for fallen in ["sera","ivo"]:
  game.units.filter(func(member):return member.id==fallen)[0].hp=0
  game.commit_casualties()
  assert((reserve.id in game.trials.volunteers)==(fallen=="ivo"))
 assert(game.trials.credits==2 and "maelin" in game.trials.volunteers and "tovin" in game.trials.volunteers)
 var scene="volunteer_"+reserve.id
 assert(game.trials.scene_title(scene)=="The keeper’s apprentice" and scene in game.trials.earned_scenes)
 assert(game.trials.scene_lines(game,scene)[0].text=="The lamps will stay lit.")
 var restored=Rules.new(content)
 assert(restored.import_code(game.export_code("camp"))=="camp")
 assert(restored.available().any(func(member):return member.id==reserve.id))
 assert(restored.trials.earned_scenes==game.trials.earned_scenes)

func check_war_table_sites():
 var draft=Draft.new()
 var stage=draft.insert_chapter(1,false,true)
 var table=draft.data.chapters[stage].level
 var first=draft.data.chapters[0].level
 var second=draft.data.chapters[1].level
 var base=table.map.duplicate()
 first.route_position=[.2,.2];first.route_terrain="="
 second.route_position=[.2,.2];second.route_terrain="+"
 var shared=Valley.route_tile(first.route_position)
 assert(draft.valley_marks(stage)[shared].place==second.place)
 assert(draft.battle_level(stage).map[shared.y][shared.x]=="+")
 second.route_position=[.5,.7]
 var new_tile=Valley.route_tile(second.route_position)
 assert(draft.battle_level(stage).map[shared.y][shared.x]=="=")
 assert(draft.compile().content.chapters[stage].map[new_tile.y][new_tile.x]=="+")
 assert(table.map==base)
 first.route_position=table.route_position.duplicate()
 var objective=Vector2i(table.objective_position[0],table.objective_position[1])
 assert(not draft.valley_marks(stage).has(objective))
 assert(draft.battle_level(stage).map[shared.y][shared.x]==base[shared.y][shared.x])
 assert(draft.move_chapter(1,1)==stage and draft.valley_marks(1).is_empty())

func check_valley_arena_locations():
 var draft=Draft.new()
 draft.load_poem_template(true)
 var game=Rules.new(draft.compile().content)
 game.chapter=11
 var painter=preload("res://scripts/scenery.gd").new()
 painter.batching_enabled=false
 var crossing={"x":6,"y":9}
 var near_bank={"x":5,"y":9}
 var crossing_context=painter.combat_context(game,near_bank,crossing)
 assert(crossing_context.environment=="river" and crossing_context.terrain=="=" and crossing_context.has("tollhouse_x"))
 var stage=Node3D.new();root.add_child(stage)
 painter.battle_landscape(stage,Vector3.ZERO,crossing_context)
 assert(stage.has_node("ReedTollhouse") and stage.has_node("ArenaDeck"))
 stage.free()
 var road_site={"x":12,"y":8}
 var road_context=painter.combat_context(game,{"x":11,"y":8},road_site)
 assert(road_context.environment=="road" and road_context.terrain=="=" and road_context.road_bridge and road_context.road_hoist)
 stage=Node3D.new();root.add_child(stage)
 painter.battle_landscape(stage,Vector3.ZERO,road_context)
 assert(stage.has_node("KingsroadCargoHoist") and stage.has_node("KingsroadCargoLanding"))
 assert(stage.has_node("KingsroadCanalWater") and not stage.has_node("ArenaWater"))
 assert(stage.get_node("ArenaDeck").position.y>stage.get_node("ArenaGround").position.y)
 assert(stage.get_node("KingsroadCanalWater").position.y<stage.get_node("ArenaGround").position.y)
 stage.free()
 var pass_context=painter.combat_context(game,{"x":18,"y":7},{"x":19,"y":7})
 assert(pass_context.environment=="mountain" and pass_context.terrain=="h")
 stage=Node3D.new();root.add_child(stage)
 painter.battle_landscape(stage,Vector3.ZERO,pass_context)
 assert(stage.has_node("PassBeaconWest/BeaconFlame") and stage.has_node("PassBeaconEast/BeaconFlame"))
 stage.free()
 game.permadeath=true
 game.trials.flags.death_legacies=true
 game.trials.losses["ivo"]=2
 game.roster.filter(func(unit):return unit.id=="ivo")[0].fallen=true
 var abbey={"x":9,"y":5}
 var abbey_context=painter.combat_context(game,{"x":8,"y":5},abbey)
 assert(abbey_context.environment=="abbey" and abbey_context.terrain=="+" and abbey_context.vigil_lamps==1)
 assert(abbey_context.has("mosaic_yaw"))
 stage=Node3D.new();root.add_child(stage)
 painter.battle_landscape(stage,Vector3.ZERO,abbey_context)
 assert(stage.has_node("AbbeyFloorMosaic") and stage.has_node("AbbeyVigil/Lamp0"))
 stage.free()
 var capital=painter.combat_context(game,{"x":20,"y":2},{"x":21,"y":2})
 assert(capital.environment=="castle" and capital.raised_gate)
 stage=Node3D.new();root.add_child(stage)
 painter.battle_landscape(stage,Vector3.ZERO,capital)
 assert(stage.get_node("CastleGate/PortcullisBar").position.y>3.2)
 stage.free()
 var river=draft.data.chapters[1].level
 river.route_position=[.265,.64]
 river.route_terrain="="
 var moved=Rules.new(draft.compile().content)
 moved.chapter=11
 var old_bank=painter.combat_context(moved,near_bank,crossing)
 assert(old_bank.terrain=="=" and not old_bank.has("tollhouse_x"))
 var new_bank=painter.combat_context(moved,{"x":5,"y":10},{"x":6,"y":10})
 assert(new_bank.terrain=="=" and new_bank.has("tollhouse_x"))
 var kingsroad=draft.data.chapters[4].level
 kingsroad.route_position=[.56,.54];kingsroad.route_terrain="="
 moved=Rules.new(draft.compile().content);moved.chapter=11
 var old_road=painter.combat_context(moved,{"x":11,"y":8},road_site)
 var new_road=painter.combat_context(moved,road_site,{"x":13,"y":8})
 assert(old_road.environment=="river" and not old_road.has("road_bridge"))
 assert(new_road.environment=="road" and new_road.terrain=="=" and new_road.road_bridge)

func check_authored_relief():
 var draft=Draft.new()
 var reserve=draft.data.recruits[draft.add_recruit(draft.data.recruits[3],"")]
 reserve.name="Merrin"
 var rally=draft.data.chapters[4]
 rally.relief_company=[reserve.id,reserve.id]
 assert(not draft.playtest_problem().is_empty())
 rally.relief_company=[reserve.id]
 assert(draft.recruit_in_use(reserve.id) and draft.playtest_problem().is_empty())
 var content=draft.compile().content
 var game=Rules.new(content)
 game.new_campaign(true);game.chapter=3;game.trials.flags.section_restarts=true;game.start_battle()
 for enemy in game.living("enemy"):enemy.hp=0
 if game.info().objective=="seize":
  var leader=game.living("player")[0]
  leader.x=game.objective_position().x;leader.y=game.objective_position().y
 assert(game.result()=="victory")
 game.finish_chapter()
 assert(game.chapter==4 and reserve.id in game.trials.volunteers and "vela" not in game.trials.volunteers)
 assert(game.available().any(func(member):return member.id==reserve.id))
 assert(game.trials.events[-1].contains("Merrin"))
 game.deployed[-1]=reserve.id;game.start_battle()
 assert(game.trials.checkpoint.chapter==4 and game.units.any(func(member):return member.id==reserve.id))
 game.chapter=5;game.start_battle()
 game.units.filter(func(member):return member.id=="lyra")[0].hp=0
 assert(game.retry_battle() and game.chapter==4 and reserve.id in game.trials.volunteers)
 var restored=Rules.new(content)
 assert(restored.import_code(game.export_code("camp"))=="camp")
 assert(restored.available().any(func(member):return member.id==reserve.id))
 assert(draft.move_chapter(4,1)==5 and draft.compile().content.section_relief=={5:[reserve.id]})

func check_battle_readiness():
 var draft=Draft.new()
 draft.data=draft.new_document(false)
 var level=draft.data.chapters[0].level
 assert(draft.battle_readiness(0).title=="Ready")
 for y in level.map.size():draft.paint(level,Vector2i(7,y),"~")
 assert(draft.battle_readiness(0).title=="Check the route" and draft.playtest_problem().is_empty())
 draft.paint(level,Vector2i(7,4),"=")
 assert(draft.battle_readiness(0).title=="Ready")
 level.enemies.clear()
 assert(draft.battle_readiness(0).title=="Needs edits")

func check_terrain_undo():
 var draft=Draft.new()
 draft.data=draft.new_document(false)
 var index=draft.insert_chapter(0,false)
 var point=Vector2i(6,4)
 draft.remember_terrain(index)
 draft.paint(draft.data.chapters[index].level,point,"f")
 draft.data.title="Terrain edit"
 assert(draft.move_chapter(index,-1)==0 and draft.can_step_terrain(0,false))
 assert(draft.step_terrain(0,false) and draft.data.chapters[0].level.map[4][6]==".")
 assert(draft.data.title=="Terrain edit" and draft.step_terrain(0,true))
 assert(draft.data.chapters[0].level.map[4][6]=="f")
 assert(draft.step_terrain(0,false))
 draft.remember_terrain(0);draft.paint(draft.data.chapters[0].level,point,"h")
 assert(not draft.can_step_terrain(0,true))
 assert(draft.decode(draft.encode()).is_empty() and not draft.can_step_terrain(0,false))
 var level=draft.data.chapters[0].level
 for y in level.map.size():draft.paint(level,Vector2i(6,y),"~")
 var coast=level.map.duplicate()
 var marked={Vector2i(3,2):true}
 var tiles=Draft.terrain_fill_tiles(level,Vector2i(1,1),"f",marked)
 assert(tiles.has(Vector2i(1,1)) and not tiles.has(Vector2i(3,2)))
 assert(not tiles.has(Vector2i(6,1)) and not tiles.has(Vector2i(7,1)))
 assert(level.map==coast and not draft.can_step_terrain(0,false))
 assert(draft.fill_terrain(0,Vector2i(1,1),"f",marked))
 for y in coast.size():
  for x in coast[y].length():
   assert(level.map[y][x]==("f" if tiles.has(Vector2i(x,y)) else coast[y][x]))
 assert(level.map[1][1]=="f" and level.map[2][3]=="." and level.map[1][6]=="~" and level.map[1][7]==".")
 assert(not draft.fill_terrain(0,Vector2i(3,2),"h",marked))
 assert(draft.step_terrain(0,false) and level.map==coast)
 var rows: Array[String]=[]
 for y in 36:rows.append(".".repeat(48))
 var full={"map":rows}
 assert(Draft.terrain_fill_tiles(full,Vector2i(47,35),"f",{}).size()==48*36)
 assert(Draft.terrain_fill_tiles({"map":[".~","~."]},Vector2i.ZERO,"f",{}).size()==1)

func check_chapter_hard_bonuses():
 var draft=Draft.new()
 var bonuses={"max_hp":3,"pow":4,"speed":-1,"defense":2}
 draft.data.chapters[0].level.hard_bonuses=bonuses
 assert(not draft.playtest_problem().is_empty())
 bonuses.speed=0;assert(draft.playtest_problem().is_empty())
 var content=draft.compile().content
 var normal=Rules.new(content);normal.start_battle()
 var hard=Rules.new(content);hard.new_campaign(true)
 hard.trials.flags.hard_campaign=true;hard.trials.flags.reset_pressure=true;hard.trials.flags.section_restarts=true
 hard.trials.pressure=1;hard.start_battle()
 var regular_enemy=normal.living("enemy")[0]
 var prepared_enemy=hard.living("enemy")[0]
 assert(prepared_enemy.max_hp==regular_enemy.max_hp+5 and prepared_enemy.pow==regular_enemy.pow+5)
 assert(prepared_enemy.speed==regular_enemy.speed and prepared_enemy.defense==regular_enemy.defense+2)
 hard.chapter=1
 var retry=hard.trials.restart_preview(hard)
 assert(retry.chapter==0 and retry.enemies.max_hp==7 and retry.enemies.pow==6 and retry.enemies.held_tonics==0)
 assert(normal.trials.enemy_modifiers(0).max_hp==0)

func check_authored_raiders():
 var draft=Draft.new()
 draft.data=draft.new_document(false)
 var level=draft.data.chapters[0].level
 level.enemies[0].raider=true
 level.enemies[1].raider=false
 level.enemies.append({"job":"Vanguard","position":[7,6],"ai":"pursue","name":"Road raider","raider":true})
 level.enemies.append({"job":"Corsair","position":[8,6],"ai":"pursue","name":"Late raider","raider":true,
  "arrival_turn":2,"arrival_phase":"player"})
 assert(draft.playtest_problem().is_empty())
 var game=Rules.new(draft.compile().content)
 game.trials.flags.reset_pressure=true;game.trials.pressure=1;game.start_battle()
 var commander=game.units.filter(func(member):return member.id=="enemy_0")[0]
 var guard=game.units.filter(func(member):return member.id=="enemy_1")[0]
 var raider=game.units.filter(func(member):return member.id=="enemy_2")[0]
 assert(commander.boss and not commander.get("raider",false) and game.pos(commander)==Vector2i(11,4))
 assert(not guard.raider and game.pos(guard)==Vector2i(9,4))
 assert(raider.job=="Vanguard" and raider.raider and game.pos(raider)!=Vector2i(7,6))
 assert(game.enemy_waves.size()==1 and game.pos(game.enemy_waves[0].unit)==Vector2i(8,6))
 var restored=Rules.new(game.content)
 assert(restored.import_code(game.export_code("battle"))=="battle")
 assert(restored.at(game.pos(raider)).id=="enemy_2" and restored.at(game.pos(guard)).id=="enemy_1")

func use_brush(editor,index: int,point: Vector2i,erase=false):
 var mode=editor.find_child("EditorBrush",true,false)
 mode.select(index);mode.item_selected.emit(index)
 var grid=editor.get_node(editor.get_path_to(editor.find_child("EditorGrid",true,false)))
 grid.tile_edited.emit(point,erase)

func capture_tile(app,point: Vector2i):
 var hero=app.game.units.filter(func(unit):return unit.id=="lyra")[0]
 assert(app.game.can_act(hero) and app.game.reachable(hero).has(point))
 app.click_tile(app.game.pos(hero),hero.id);app.click_tile(point)
 await finish_presentation(app)
 if app.screen=="battle":
  assert(app.game.pos(hero)==point)
  app.wait_action();await finish_presentation(app)
 assert(app.screen=="result" and app.game.result()=="victory")

func verify_landmark_footing(landmarks: Node3D):
 for marker in landmarks.get_children():
  var tile=marker.get_meta("tile")
  for mesh in marker.find_children("*","MeshInstance3D",true,false):
   var bounds=(marker.get_parent().global_transform.affine_inverse()*mesh.global_transform)*mesh.get_aabb()
   assert(bounds.position.y>0 and bounds.end.y<.25)
   assert(bounds.position.x>tile.x-.5 and bounds.end.z<tile.y+.5)
   assert(Vector2(tile.x-bounds.end.x,bounds.position.z-tile.y).length()>.39)

func verify_custom_atlas(app,scratch: String):
 var sample=Image.create_empty(180,90,false,Image.FORMAT_RGBA8)
 sample.fill(Color("a24231"))
 sample.fill_rect(Rect2i(60,0,60,90),Color("397f59"))
 var path=scratch.path_join("custom-atlas.png")
 assert(sample.save_png(path)==OK and Draft.Atlas.pack(sample.save_jpg_to_buffer()).has("encoded"))
 var editor=app.campaign_editor
 var book=editor.find_child("CampaignEditorTabs",true,false)
 book.current_tab=book.get_tab_idx_from_control(editor.find_child("Route",true,false))
 await process_frame
 var original=editor.find_child("EditorRouteChart",true,false).positions.duplicate()
 editor.find_child("EditorOpenAtlas",true,false).pressed.emit();await process_frame
 editor.find_child("EditorCampaignFilePicker",true,false).file_selected.emit(path);await process_frame
 var chart=editor.find_child("EditorRouteChart",true,false)
 var picture=chart.map_picture
 assert(picture!=Route.MAP and picture.get_size()==Vector2(1200,800) and chart.positions==original)
 var center=picture.get_image().get_pixel(600,400)
 assert(center.g>center.r+.1)
 var grid=editor.find_child("EditorGrid",true,false)
 assert(grid.atlas==picture)
 var start=editor.selected+1
 var add_table=editor.find_child("EditorAddBlankWarTable",true,false)
 assert(add_table.is_visible_in_tree() and not add_table.disabled)
 add_table.pressed.emit();await process_frame
 assert(editor.selected==start and editor.active_tab==0)
 assert(editor.level().presentation=="valley_table" and editor.level().score_theme=="valley")
 assert(editor.chapter().opening.is_empty() and editor.chapter().closing.is_empty())
 assert("".join(editor.level().map).replace(".","")=="o")
 var empty_grid=editor.find_child("EditorGrid",true,false)
 assert(empty_grid.atlas==picture and empty_grid.board_size()==Vector2i(24,16))
 editor.find_child("EditorMapWidth",true,false).value=32
 editor.find_child("EditorMapHeight",true,false).value=24
 controls(app,"Resize map").pressed.emit();await process_frame
 assert(empty_grid.board_size()==Vector2i(32,24) and Valley.survey_mark(Vector2i(31,23))=="AF-24")
 var reveal_tool=editor.find_child("EditorBrush",true,false).item_count-1
 var origin=Vector2i(1,3)
 var default_origin=Vector2i(11,4)
 assert(Valley.reveal_origin(editor.level())==default_origin)
 use_brush(editor,reveal_tool,origin)
 assert(editor.level().reveal_position==[1,3] and empty_grid.show_reveal_origin)
 assert("B-4" in editor.grid_help.text and not empty_grid.paint_on_drag)
 use_brush(editor,reveal_tool,origin,true)
 assert(not editor.level().has("reveal_position") and Valley.reveal_origin(editor.level())==default_origin)
 use_brush(editor,reveal_tool,origin)
 use_brush(editor,6,Vector2i(9,4))
 assert(not empty_grid.show_reveal_origin)
 assert(editor.level().extra_standards==[[9,4]])
 var restored=Draft.new()
 assert(restored.decode(editor.draft.encode()).is_empty())
 assert(restored.route_texture().get_image().get_pixel(600,400).is_equal_approx(center))
 assert(restored.data.chapters[start].level.map==editor.level().map)
 assert(Valley.reveal_origin(restored.compile().content.chapters[start])==origin)
 var malformed=restored.data.duplicate();malformed.route_atlas="AAAAAAAA"
 assert(restored.structural_problem(malformed).contains("invalid route atlas"))
 malformed=restored.data.duplicate(true);malformed.chapters[start].level.reveal_position=[32,24]
 assert(restored.structural_problem(malformed).contains("reveal origin"))
 malformed=restored.data.duplicate(true)
 var ordinary=malformed.chapters.find_custom(func(record):return record.level.presentation=="battlefield")
 assert(ordinary>=0)
 malformed.chapters[ordinary].level.reveal_position=[1,3]
 assert(restored.structural_problem(malformed).contains("reveal origin"))
 await verify_editor_reveal_preview(app,scratch,picture,origin)
 controls(app,"Play chapter").pressed.emit();await finish_presentation(app)
 assert(app.screen=="camp" and app.game.chapter==start and app.game.info().title=="New war-table chapter")
 controls(app,"Route").pressed.emit();await process_frame
 assert(app.ui.find_child("CampaignRoute",true,false).map_picture==picture)
 controls(app,"Return to war council").pressed.emit();await process_frame
 controls(app,"Deploy company  >").pressed.emit()
 var ink=Valley.grid_material(app.world)
 assert(app.valley_reveal_active and ink.get_shader_parameter("origin")==Vector2(origin))
 assert(app.canvas.get_node("ValleyRouteSeals").origin==Vector2(origin))
 app.valley_reveal_skip=true;await finish_presentation(app)
 assert(app.world.get_node("ValleyChart").material_override.albedo_texture==picture and app.game.board_size()==Vector2i(32,24))
 assert(app.world.get_node("ValleySurveyRule/Column_31").text=="AF")
 assert(app.world.get_node("ValleyStandard2").visible and app.game.capture_tiles()==[default_origin,Vector2i(9,4)])
 var before_size=root.size;var before_scale=root.content_scale_size
 root.size=Vector2i(1440,900);root.content_scale_size=root.size
 await process_frame;await process_frame
 app.map_camera()
 var reserve: Node3D=app.unit_nodes.values().back()
 var rest=reserve.position
 var checkpoint=FileAccess.get_file_as_string(app.campaign_save_path())
 var geometry=Valley.reveal_corners(app.game.board_size())
 var frame_count=[0]
 var observe=func():
  if app.ui.visible:return
  if root.size.x!=720:
   root.size=Vector2i(720,640);root.content_scale_size=root.size
  var viewport=root.get_visible_rect()
  if viewport.size.x!=720:return
  assert(viewport.grow(1).encloses(app.TacticalCamera.board_bounds(app.camera,geometry)))
  frame_count[0]+=1
 var resize_connections=root.size_changed.get_connections().size()
 reserve.hide();app.busy=true;app.phase_skip=false
 process_frame.connect(observe)
 var wave: Array[Node3D]=[reserve]
 await app.present_table_reserves(wave)
 process_frame.disconnect(observe)
 assert(frame_count[0]>2 and reserve.visible and reserve.position==rest and app.map_navigation.at_home())
 assert(root.size_changed.get_connections().size()==resize_connections)
 assert(FileAccess.get_file_as_string(app.campaign_save_path())==checkpoint)
 app.busy=false
 root.size=before_size;root.content_scale_size=before_scale
 await process_frame
 print("PASS: the defense reserve overview and returning Home view both fit through a resize")
 var checked=[false]
 var inspect_conclusion=func():
  checked[0]=app.canvas.get_node("ValleyRouteSeals").origin==Vector2(origin)
  return true
 var hint=Label.new();app.canvas.add_child(hint)
 var battle=app.game.export_code("battle")
 await Valley.play_conclusion(app.map_navigation,app.game,app.world,app.unit_nodes.values(),hint,.12,inspect_conclusion,func():pass)
 hint.queue_free()
 assert(checked[0] and app.game.export_code("battle")==battle)
 app.show_battle_menu();await process_frame
 controls(app,"Return to editor").pressed.emit();await process_frame
 editor=app.campaign_editor
 book=editor.find_child("CampaignEditorTabs",true,false)
 book.current_tab=book.get_tab_idx_from_control(editor.find_child("Route",true,false))
 await process_frame
 editor.find_child("EditorRestoreAtlas",true,false).pressed.emit();await process_frame
 assert(editor.find_child("EditorRouteChart",true,false).map_picture==Route.MAP)
 editor.select_chapter(ordinary);await process_frame
 var ordinary_brushes=editor.find_child("EditorBrush",true,false)
 var brushes=range(ordinary_brushes.item_count).map(func(index):return ordinary_brushes.get_item_text(index))
 assert("Reveal origin" not in brushes and "High ground" in brushes)
 var chapters=editor.find_child("EditorChapter",true,false)
 chapters.select(start-1);chapters.item_selected.emit(start-1)
 await process_frame
 print("PASS: a custom atlas reveals and closes at the authored origin while the standards stay in place")

func verify_editor_reveal_preview(app,scratch: String,picture: Texture2D,origin: Vector2i):
 var editor=app.campaign_editor
 var document=editor.draft.encode();var chapter=editor.selected
 var cursor=editor.grid.cursor
 var original=app.game;var state=original.save_data("battle").duplicate(true)
 var files=DirAccess.get_files_at(scratch);var disk=FileAccess.get_file_as_string(app.save_path)
 var camera=app.map_navigation.capture_view()
 var size_before=root.size;var scale_before=root.content_scale_size
 var playback=app.score_director.player.get_stream_playback()
 app.atlas_reach_enabled=true
 controls(app,"Preview atlas reveal").pressed.emit()
 assert(app.screen=="editor_reveal_preview" and app.valley_reveal_active and app.game!=original)
 var layer=Valley.grid_material(app.world)
 assert(layer.get_shader_parameter("origin")==Vector2(origin))
 assert(app.world.get_node("ValleyChart").material_override.albedo_texture==picture)
 assert(app.canvas.get_node("ValleyRouteSeals").origin==Vector2(origin))
 assert(app.ui.find_child("EndPlayerPhase",true,false)==null)
 await finish_presentation(app)
 assert(layer.get_shader_parameter("front")>20 and app.world.get_node("ValleyStandard2").visible)
 root.size=Vector2i(720,640);root.content_scale_size=root.size
 await process_frame;await process_frame
 var preview_rect=root.get_visible_rect()
 var chart_bounds=app.TacticalCamera.board_bounds(app.camera,Valley.reveal_corners(app.game.board_size()))
 assert(preview_rect.grow(-17).encloses(chart_bounds))
 assert(absf(chart_bounds.get_center().x-preview_rect.get_center().x)<1.0)
 for text in ["Replay reveal","Return to editor [Esc]"]:
  assert(preview_rect.encloses(controls(app,text).get_global_rect()))
 controls(app,"Replay reveal").pressed.emit()
 assert(app.valley_reveal_active and layer.get_shader_parameter("front")<0)
 var tab=InputEventKey.new();tab.keycode=KEY_TAB;tab.pressed=true
 root.push_input(tab,true);await finish_presentation(app)
 root.size=size_before;root.content_scale_size=scale_before
 await process_frame
 controls(app,"Replay reveal").pressed.emit()
 assert(app.valley_reveal_active)
 var escape=InputEventKey.new();escape.keycode=KEY_ESCAPE;escape.pressed=true
 root.push_input(escape,true)
 await finish_presentation(app)
 await process_frame;await process_frame;await process_frame
 assert(app.screen=="campaign_editor" and app.game==original and app.game.save_data("battle")==state)
 assert(app.campaign_editor.selected==chapter and app.campaign_editor.grid.cursor==cursor)
 assert(app.campaign_editor.draft.encode()==document and app.map_navigation.capture_view()==camera)
 assert(app.campaign_editor.find_child("EditorPreviewReveal",true,false).has_focus())
 assert(app.score_director.player.get_stream_playback()==playback)
 assert(app.atlas_reach_enabled)
 assert(DirAccess.get_files_at(scratch)==files and FileAccess.get_file_as_string(app.save_path)==disk)
 print("PASS: the editor plays and skips the authored atlas reveal and Escape returns mid-reveal to the exact draft without writing a playtest")
 app.map_camera()
 var wide_home=app.map_navigation.capture_view()
 controls(app,"Preview atlas reveal").pressed.emit()
 assert(app.valley_reveal_active)
 root.size=Vector2i(720,640);root.content_scale_size=root.size
 await process_frame;await process_frame
 root.push_input(escape,true);await finish_presentation(app)
 await process_frame;await process_frame;await process_frame
 assert(app.screen=="campaign_editor" and app.map_navigation.at_home() and app.map_navigation.capture_view()!=wide_home)
 assert(app.game==original and app.game.save_data("battle")==state and DirAccess.get_files_at(scratch)==files)
 root.size=size_before;root.content_scale_size=scale_before
 app.map_camera()
 await process_frame
 print("PASS: resizing the editor reveal preview returns the original battle to its newly fitted Home camera")

func verify_multiple_standards(app):
 controls(app,"New draft").pressed.emit();await process_frame
 var editor=app.campaign_editor
 var tabs=editor.find_child("CampaignEditorTabs",true,false)
 tabs.current_tab=0;await process_frame
 var primary=Vector2i(0,3)
 var secondary=Vector2i(0,4)
 use_brush(editor,4,primary)
 use_brush(editor,6,secondary)
 use_brush(editor,6,secondary,true)
 assert(not editor.level().has("extra_standards"))
 use_brush(editor,6,secondary)
 use_brush(editor,4,secondary)
 assert(editor.level().objective_position==[0,4] and editor.level().extra_standards==[[0,3]])
 use_brush(editor,4,primary)
 assert(editor.draft.playtest_problem().is_empty())
 var isolated=Draft.new()
 assert(isolated.decode(editor.draft.encode()).is_empty())
 var level=isolated.data.chapters[0].level
 level.extra_standards=[[13,9]]
 isolated.paint(level,Vector2i(12,9),"#")
 isolated.paint(level,Vector2i(13,8),"#")
 assert(isolated.battle_readiness(0).description=="A required standard is cut off from every deployment tile.")
 level.deployment_positions.resize(1)
 assert(isolated.playtest_problem().contains("Place at least 2 deployment tiles"))
 editor.level().site_scenes=[{"id":"standard_cache","position":[2,3],"lines":[],"refill_tonics":true}]
 editor.draft.data.settings.action_saves=true
 controls(app,"Play from start").pressed.emit();await finish_presentation(app)
 assert(app.objective_text()=="Hold all 2 standards with standing allies")
 controls(app,"Deploy company  >").pressed.emit();await finish_presentation(app)
 assert(app.screen=="battle" and app.markers.has_node("RequiredStandards"))
 assert(app.game.capture_tiles()==[primary,secondary])
 assert(app.objective_label.text=="0/2 standards held")
 for dimensions in [Vector2i(720,640),Vector2i(1440,900)]:
  root.size=dimensions
  root.content_scale_size=dimensions
  await process_frame;await process_frame
  var site_button=controls(app,"Next site [J]")
  var standard_button=controls(app,"Next standard [G]")
  assert(root.get_visible_rect().encloses(site_button.get_global_rect()))
  assert(root.get_visible_rect().encloses(standard_button.get_global_rect()))
  assert(not site_button.get_global_rect().intersects(standard_button.get_global_rect()))
 var initial=canonical(app.game.save_data("battle"))
 controls(app,"Next standard [G]").pressed.emit();await process_frame
 assert(app.cursor_tile==primary and app.terrain_card.tile==primary)
 var next_standard=InputEventKey.new();next_standard.keycode=KEY_G;next_standard.pressed=true
 app._input(next_standard);await process_frame
 assert(app.cursor_tile==secondary and app.terrain_card.tile==secondary)
 app._input(next_standard);await process_frame
 assert(app.cursor_tile==primary and canonical(app.game.save_data("battle"))==initial)
 await app.click_tile(Vector2i(1,3));await app.click_tile(primary)
 app.wait_action();await finish_presentation(app)
 assert(app.screen=="battle" and app.game.result().is_empty() and app.game.at(primary).id=="lyra")
 assert(app.objective_label.text=="1/2 standards held" and app.markers.has_node("HeldStandards"))
 var resumed=Rules.new(app.game.content)
 assert(resumed.import_code(app.game.export_code("battle"))=="battle")
 assert(resumed.result().is_empty() and resumed.at(primary).id=="lyra")
 assert(Tactics.new().plan(app.game,app.game.at(Vector2i(1,4))).position==secondary)
 await app.click_tile(Vector2i(1,4));await app.click_tile(secondary)
 app.wait_action();await finish_presentation(app)
 assert(app.screen=="result" and app.game.result()=="victory")
 assert(app.game.at(primary).team=="player" and app.game.at(secondary).team=="player")
 controls(app,"Return to editor").pressed.emit();await process_frame

func verify_moving_placements(app):
 var editor=app.campaign_editor
 var tabs=editor.find_child("CampaignEditorTabs",true,false)
 tabs.current_tab=0;await process_frame
 var mode=editor.find_child("EditorBrush",true,false)
 mode.select(5);mode.item_selected.emit(5)
 var grid=editor.find_child("EditorGrid",true,false)
 assert(not grid.paint_on_drag)
 var level=editor.level()
 var commander=level.enemies[0]
 var reinforcement=level.hard_enemies[0]
 commander.item="javelin";commander.level=9
 reinforcement.arrival_turn=3;reinforcement.arrival_phase="enemy"
 var original_commander=commander.duplicate(true)
 var original_wave=reinforcement.duplicate(true)
 var capital=Vector2i(21,2);var reserve=Vector2i(20,2)
 grid.tile_edited.emit(capital,false)
 assert(grid.marked_placement==capital)
 grid.tile_edited.emit(reserve,false)
 original_commander.position=[reserve.x,reserve.y];original_wave.position=[capital.x,capital.y]
 assert(commander==original_commander and reinforcement==original_wave and grid.marked_placement.x<0)
 assert(editor.draft.playtest_problem().is_empty())
 var water=Vector2i(-1,-1)
 for y in level.map.size():
  var x=level.map[y].find("~")
  if x>=0:water=Vector2i(x,y);break
 grid.tile_edited.emit(reserve,false);grid.tile_edited.emit(water,false)
 assert(commander==original_commander and grid.marked_placement==reserve)
 var escape=InputEventKey.new();escape.keycode=KEY_ESCAPE;escape.pressed=true
 grid._gui_input(escape)
 assert(grid.marked_placement.x<0 and app.screen=="campaign_editor")
 reinforcement.item="field_staff";reinforcement.level=12;reinforcement.raider=false
 mode.select(7);mode.item_selected.emit(7)
 assert(not grid.paint_on_drag)
 grid.tile_edited.emit(capital,false)
 grid.tile_edited.emit(reserve,false)
 assert(level.hard_enemies.size()==1 and grid.marked_placement==capital)
 var first_copy=Vector2i(1,1)
 var second_copy=Vector2i(2,1)
 grid.tile_edited.emit(first_copy,false);grid.tile_edited.emit(second_copy,false)
 assert(level.hard_enemies.size()==3 and grid.marked_placement==capital and reinforcement.position==[21,2])
 for index in [1,2]:
  var expected=reinforcement.duplicate(true)
  expected.position=[index,1]
  assert(level.hard_enemies[index]==expected)
 level.hard_enemies[1].level=13
 assert(reinforcement.level==12 and level.hard_enemies[2].level==12)
 assert(editor.draft.playtest_problem().is_empty())
 var compiled=Rules.new(editor.draft.compile().content)
 compiled.chapter=editor.selected;compiled.trials.flags.hard_campaign=true;compiled.start_battle()
 var hard_ids=range(level.enemies.size(),level.enemies.size()+3).map(func(index):return "enemy_%d"%index)
 var cloned_waves=compiled.enemy_waves.filter(func(wave):return wave.unit.id in hard_ids)
 assert(cloned_waves.size()==3 and cloned_waves.all(func(wave):
  return wave.turn==3 and wave.phase=="enemy" and wave.unit.item=="field_staff"))
 grid._gui_input(escape)
 var first_deployment=Vector2i(level.deployment_positions[0][0],level.deployment_positions[0][1])
 grid.tile_edited.emit(first_deployment,false)
 var empty=[]
 for y in range(1,3):
  for x in range(3,14):
   var tile=Vector2i(x,y)
   if Draft.walkable(level,[x,y]) and Draft.placement_at(level,tile).is_empty():empty.append(tile)
 assert(empty.size()>=7)
 for tile in empty.slice(0,7):grid.tile_edited.emit(tile,false)
 assert(level.deployment_positions.size()==12 and editor.find_child("EditorMovePlacementStatus",true,false).text=="This placement group is full.")
 grid._gui_input(escape)
 assert(grid.marked_placement.x<0)

func verify_enemy_group_switch(app):
 var editor=app.campaign_editor
 var tabs=editor.find_child("CampaignEditorTabs",true,false)
 tabs.current_tab=tabs.get_tab_idx_from_control(editor.find_child("Encounters",true,false))
 await process_frame
 var selector=editor.find_child("EditorEncounter",true,false)
 selector.select(0);selector.item_selected.emit(0)
 assert(editor.find_child("EditorEnemyHardOnly",true,false).disabled)
 selector=editor.find_child("EditorEncounter",true,false)
 var normal_count=editor.level().enemies.size()
 var hard_copy=editor.level().hard_enemies[1].duplicate(true)
 selector.select(normal_count+1);selector.item_selected.emit(normal_count+1)
 var membership=editor.find_child("EditorEnemyHardOnly",true,false)
 assert(membership.button_pressed and not membership.disabled)
 membership.button_pressed=false
 assert(editor.level().enemies.size()==normal_count+1 and editor.level().enemies[-1]==hard_copy)
 assert(editor.level().hard_enemies.size()==2 and editor.selected_enemy==normal_count)
 var content=editor.draft.compile().content
 var standard=Rules.new(content);standard.chapter=editor.selected;standard.start_battle()
 assert(standard.enemy_waves.size()==1 and standard.enemy_waves[0].turn==3 and standard.enemy_waves[0].phase=="enemy")
 var hard=Rules.new(content);hard.chapter=editor.selected;hard.trials.flags.hard_campaign=true;hard.start_battle()
 assert(hard.enemy_waves.size()==3)
 membership=editor.find_child("EditorEnemyHardOnly",true,false)
 assert(not membership.button_pressed and not membership.disabled)
 membership.button_pressed=true
 assert(editor.level().enemies.size()==normal_count and editor.level().hard_enemies[-1]==hard_copy)
 assert(editor.draft.playtest_problem().is_empty())
 var index=editor.selected_enemy
 var draft=editor.draft;var before=draft.encode()
 var saved=app.game.save_data("camp");var disk=FileAccess.get_file_as_string(app.save_path)
 var panel=editor.find_child("Encounters",true,false)
 var opener=editor.find_child("EditorEnemyModel",true,false)
 await process_frame
 panel.ensure_control_visible(opener)
 await process_frame
 var scroll=panel.scroll_vertical
 opener.pressed.emit();await process_frame
 var foe=app.preview_unit
 assert(app.screen=="model" and foe.team=="enemy" and foe.id=="enemy_%d"%index)
 assert(foe.job==hard_copy.job and foe.item==hard_copy.get("item",Rules.DEFAULT_ITEMS[foe.weapon]))
 assert(app.stage.get_meta("terrain")==hard.terrain(hard.pos(foe)))
 assert(app.field_audio.requested_theme==app.stage.get_meta("environment"))
 assert(app.ui.find_child("PreviewMapSprite",true,false).visual_id=="enemy."+foe.job.to_lower())
 controls(app,"Return to editor [Esc]").pressed.emit()
 for frame in 4:await process_frame
 editor=app.campaign_editor
 assert(app.screen=="campaign_editor" and editor.selected_enemy==index and editor.find_child("EditorEnemyHardOnly",true,false).button_pressed)
 assert(editor.find_child("EditorEnemyModel",true,false).has_focus() and editor.find_child("Encounters",true,false).scroll_vertical==scroll)
 assert(draft.encode()==before and app.game.save_data("camp")==saved and FileAccess.get_file_as_string(app.save_path)==disk)
 assert(app.field_audio.requested_theme.is_empty())
 print("PASS: preview a Hard-only enemy’s equipped model and return to the same encounter without touching saves or the draft")

func verify_late_action(app):
 var editor=app.campaign_editor
 var prior=editor.draft.data
 var chapter=editor.selected;var tab=editor.active_tab;var dirty=editor.dirty
 editor.draft.load_roads_between_template()
 editor.select_chapter(5)
 await editor.open_tile_event(Vector2i(33,19))
 var field=editor.find_child("EditorLateActionLabel",true,false)
 assert(field.is_visible_in_tree() and field.text=="Help the pilot")
 field.text="Relight the wick";field.text_changed.emit(field.text)
 var restored=Draft.new()
 assert(restored.decode(editor.draft.encode()).is_empty() and restored.playtest_problem().is_empty())
 var sites=restored.compile().content.chapters[5].site_scenes
 var marker=sites.filter(func(site):return site.id=="mole_watch_signal")[0]
 assert(marker.action_label=="Raise storm flag" and marker.late_action_label=="Relight the wick")
 editor.draft.data=prior;editor.selected=chapter;editor.active_tab=tab;editor.dirty=dirty;editor.rebuild()
 print("PASS: the signal’s two commands remain separate through the campaign editor and draft transfer")

func verify_withdrawal_picker(app):
 var editor=app.campaign_editor
 var prior=editor.draft.data
 var chapter=editor.selected;var enemy=editor.selected_enemy;var tab=editor.active_tab;var dirty=editor.dirty
 editor.draft.load_roads_between_template()
 editor.selected=editor.draft.index_for("measures");editor.selected_enemy=0;editor.dirty=false;editor.rebuild()
 var tabs=editor.find_child("CampaignEditorTabs",true,false)
 tabs.current_tab=tabs.get_tab_idx_from_control(editor.find_child("Encounters",true,false))
 await process_frame
 var layout=editor.level()
 var original=editor.draft.encode()
 var opener=editor.find_child("EditorChooseWithdrawalExit",true,false)
 for confirm in [false,true]:
  opener.pressed.emit();await process_frame
  var dialog=editor.find_child("EditorWithdrawalMapDialog",true,false)
  var board=dialog.find_child("EditorWithdrawalMapGrid",true,false)
  var feedback=dialog.find_child("EditorWithdrawalMapStatus",true,false)
  assert(board.board_rect().has_area() and board.cursor==Vector2i(18,0) and board.has_focus())
  board.tile_edited.emit(Vector2i(18,1),false)
  assert(dialog.get_ok_button().disabled and "edge" in feedback.text)
  board.tile_edited.emit(Vector2i(16,0),false)
  assert(dialog.get_ok_button().disabled and "passable" in feedback.text)
  for key in [KEY_RIGHT,KEY_ENTER]:
   var input=InputEventKey.new();input.keycode=key;input.pressed=true;board._gui_input(input)
  assert(not dialog.get_ok_button().disabled and board.level.commander_withdrawal.exit==[19,0])
  assert(editor.draft.encode()==original and not editor.dirty)
  if confirm:
   dialog.confirmed.emit()
   assert(layout.commander_withdrawal.exit==[19,0] and editor.dirty)
   assert(editor.find_child("EditorWithdrawalExitX",true,false).value==19)
   assert(editor.draft.playtest_readiness(editor.selected)[1].is_empty())
  else:
   dialog.canceled.emit()
   assert(editor.draft.encode()==original and not editor.dirty)
  await process_frame
  assert(opener.has_focus())
 editor.draft.data=prior;editor.selected=chapter;editor.selected_enemy=enemy;editor.active_tab=tab;editor.dirty=dirty;editor.rebuild()
 print("PASS: place the commander exit with the grid and keyboard, reject invalid tiles, and preserve the draft until confirmation")

func verify_reserve_landing_picker(app):
 var editor=app.campaign_editor
 var prior=editor.draft.data
 var chapter=editor.selected;var enemy=editor.selected_enemy;var tab=editor.active_tab;var dirty=editor.dirty
 editor.draft.load_roads_between_template()
 editor.selected=editor.draft.index_for("lowwater");editor.selected_enemy=0;editor.dirty=false;editor.rebuild()
 var tabs=editor.find_child("CampaignEditorTabs",true,false)
 tabs.current_tab=tabs.get_tab_idx_from_control(editor.find_child("Encounters",true,false))
 await process_frame
 var order=editor.level().ally_reserves[0]
 var original=editor.draft.encode()
 var opener=editor.find_child("EditorChooseReserveLanding_recruit_sable",true,false)
 for confirm in [false,true]:
  opener.pressed.emit();await process_frame
  var dialog=editor.find_child("EditorReserveMapDialog",true,false)
  var board=dialog.find_child("EditorReserveMapGrid",true,false)
  var feedback=dialog.find_child("EditorReserveMapStatus",true,false)
  assert(board.board_rect().has_area() and board.cursor==Vector2i(12,7) and board.has_focus())
  board.tile_edited.emit(Vector2i(10,6),false)
  assert(dialog.get_ok_button().disabled and "passable" in feedback.text)
  for key in [KEY_RIGHT,KEY_ENTER]:
   var input=InputEventKey.new();input.keycode=key;input.pressed=true;board._gui_input(input)
  assert(not dialog.get_ok_button().disabled and board.level.ally_reserves[0].position==[13,7])
  assert(editor.draft.encode()==original and not editor.dirty)
  if confirm:
   dialog.confirmed.emit()
   assert(order.position==[13,7] and order.signal=="ferry_painter" and order.turn==2 and editor.dirty)
   assert(editor.find_child("EditorReserveLandingX_recruit_sable",true,false).value==13)
   assert(editor.draft.playtest_readiness(editor.selected)[1].is_empty())
  else:
   dialog.canceled.emit()
   assert(editor.draft.encode()==original and not editor.dirty)
  await process_frame
  assert(opener.has_focus())
 editor.draft.data=prior;editor.selected=chapter;editor.selected_enemy=enemy;editor.active_tab=tab;editor.dirty=dirty;editor.rebuild()
 print("PASS: place the allied reserve from the map and keep its signal, arrival phase, and draft isolated until confirmation")

func verify_patrol_controls(app):
 var editor=app.campaign_editor
 var selector=editor.find_child("EditorEncounter",true,false)
 selector.select(1);selector.item_selected.emit(1)
 var enemy=editor.level().enemies[1]
 var prior=enemy.get("ai","pursue")
 enemy.ai="sentry"
 editor.build_encounters()
 editor.find_child("EditorAddPatrolWaypoint",true,false).pressed.emit()
 assert(enemy.patrol_route.size()==2 and Rules.valid_patrol(enemy.patrol_route))
 var waypoint=editor.find_child("EditorPatrolWaypoint1X",true,false)
 assert(waypoint.custom_minimum_size.x>=122 and waypoint.get_parent().get_child(0).autowrap_mode==TextServer.AUTOWRAP_OFF)
 var previous_x=waypoint.value
 waypoint.value=(int(waypoint.value)+1)%editor.level().map[0].length()
 assert(enemy.patrol_route[1][0]==int(waypoint.value))
 waypoint.value=previous_x
 var initial=enemy.patrol_route.duplicate(true)
 for confirm in [false,true]:
  editor.find_child("EditorPatrolMap",true,false).pressed.emit()
  await process_frame
  var dialog=editor.find_child("EditorPatrolMapDialog",true,false)
  var board=dialog.find_child("EditorPatrolGrid",true,false)
  assert(board.visible and board.patrol_points==initial and board.board_rect().has_area())
  var first=Rules.Winch.point(initial[0])
  var second=Rules.Winch.point(initial[1])
  var candidates=Tactics.DIRECTIONS.map(func(direction):return first+direction).filter(func(tile):
   return tile!=second and Draft.walkable(editor.level(),[tile.x,tile.y]))
  assert(not candidates.is_empty())
  var point=candidates[0]
  board.tile_edited.emit(point,false)
  assert(board.patrol_points.size()==3 and enemy.patrol_route==initial)
  board.cursor=point
  var erase=InputEventKey.new();erase.keycode=KEY_BACKSPACE;erase.pressed=true
  board._gui_input(erase)
  assert(board.patrol_points==initial)
  board.tile_edited.emit(second,false)
  assert(board.marked_placement==second)
  board.tile_edited.emit(point,false)
  assert(Rules.Winch.point(board.patrol_points[1])==point and enemy.patrol_route==initial)
  assert(not dialog.get_ok_button().disabled)
  if confirm:
   dialog.confirmed.emit()
   assert(Rules.Winch.point(enemy.patrol_route[1])==point)
  else:
   dialog.canceled.emit()
   assert(enemy.patrol_route==initial)
  await process_frame
 editor.find_child("EditorRemovePatrolWaypoint",true,false).pressed.emit()
 assert(not enemy.has("patrol_route"))
 enemy.ai=prior
 editor.build_encounters()
 print("PASS: the campaign editor adds, moves and removes numbered stops, and applies or cancels changes independently of the coordinate fields")

func verify_editor_score_preview(app):
 var editor=app.campaign_editor
 var tabs=editor.find_child("CampaignEditorTabs",true,false)
 tabs.current_tab=0;await process_frame
 var selector=editor.find_child("EditorScoreTheme",true,false)
 for index in selector.item_count:
  if selector.get_item_metadata(index)=="valley":
   selector.select(index);selector.item_selected.emit(index);break
 assert(editor.level().score_theme=="valley")
 var draft_before=editor.draft.encode()
 var camp_before=canonical(app.game.save_data("camp"))
 var disk_before=FileAccess.get_file_as_string(app.save_path)
 var campaign_voice=app.music
 var campaign_score=app.score_director.score
 if not campaign_voice.playing:campaign_voice.play()
 await process_frame;await process_frame
 controls(app,"Preview score").pressed.emit();await process_frame
 var dialog=editor.get_node("EditorScorePreview")
 var audition=dialog.get_node("MusicRoomAudio")
 var pair=audition.director.score
 var voice=audition.director.player
 var suspended_position=campaign_voice.get_playback_position()
 assert(dialog.title==app.score_director.profile_for(editor.selected,"valley").title)
 assert(audition.director.current_id=="valley" and campaign_voice.stream_paused and voice.playing)
 var first_position=voice.get_playback_position()
 dialog.find_child("MusicRoomAblaze",true,false).pressed.emit()
 await audition.mix.finished
 assert(audition.ablaze and audition.director.score==pair and audition.director.player==voice)
 assert(voice.get_playback_position()>=first_position-.03 and pair.get_sync_stream_volume(0)<=-59)
 assert(absf(campaign_voice.get_playback_position()-suspended_position)<.04)
 dialog.confirmed.emit();await process_frame;await process_frame
 assert(app.screen=="campaign_editor" and app.campaign_editor==editor and not editor.has_node("EditorScorePreview"))
 assert(app.music==campaign_voice and app.score_director.score==campaign_score and not campaign_voice.stream_paused)
 controls(app,"Preview score").pressed.emit();await process_frame
 var escape=InputEventKey.new();escape.keycode=KEY_ESCAPE;escape.pressed=true
 app._unhandled_input(escape);await process_frame;await process_frame
 assert(app.screen=="campaign_editor" and not editor.has_node("EditorScorePreview") and not campaign_voice.stream_paused)
 assert(editor.draft.encode()==draft_before and canonical(app.game.save_data("camp"))==camp_before)
 assert(FileAccess.get_file_as_string(app.save_path)==disk_before)

func verify_terrain_rows(app):
 var editor=app.campaign_editor
 root.size=Vector2i(720,640)
 root.content_scale_size=Vector2i(720,640)
 await process_frame
 var original=editor.level().duplicate(true)
 var rows=original.map.duplicate()
 var old_history=editor.draft.terrain_history.duplicate(true)
 var was_dirty=editor.dirty
 controls(app,"Edit terrain rows").pressed.emit();await process_frame
 var dialog=editor.get_node("EditorTerrainRows")
 var field=dialog.find_child("EditorTerrainRowsText",true,false)
 var feedback=dialog.find_child("EditorTerrainRowsError",true,false)
 assert(root.get_visible_rect().encloses(Rect2(dialog.position,dialog.size)))
 assert(Rect2(Vector2.ZERO,Vector2(dialog.size)).encloses(dialog.get_ok_button().get_global_rect()))
 assert(field.text=="\n".join(rows))
 field.text="."
 dialog.confirmed.emit()
 assert(feedback.text.begins_with("Expected %d rows."%rows.size()))
 rows[0]=original.map[0].substr(1)
 field.text="\n".join(rows)
 dialog.confirmed.emit()
 assert(feedback.text.begins_with("Row 1 has"))
 rows[0]="?"+original.map[0].substr(1)
 field.text="\n".join(rows)
 dialog.confirmed.emit()
 assert(feedback.text=="Unknown terrain ‘?’ at row 1, column 1.")
 assert(dialog.visible and editor.level()==original and editor.dirty==was_dirty)
 assert(editor.draft.terrain_history==old_history)
 rows[0]="f"+original.map[0].substr(1)
 rows[1]="h"+original.map[1].substr(1)
 field.text="\r\n".join(rows)+"\r\n"
 dialog.confirmed.emit();await process_frame
 var expected=original.duplicate(true)
 expected.map=rows
 assert(not editor.has_node("EditorTerrainRows") and editor.level()==expected and editor.dirty)
 controls(app,"Undo terrain").pressed.emit()
 assert(editor.level()==original)
 var redo_history=editor.draft.terrain_history.duplicate(true)
 controls(app,"Edit terrain rows").pressed.emit();await process_frame
 dialog=editor.get_node("EditorTerrainRows")
 dialog.confirmed.emit();await process_frame
 assert(editor.level()==original and editor.draft.terrain_history==redo_history)
 controls(app,"Edit terrain rows").pressed.emit();await process_frame
 dialog=editor.get_node("EditorTerrainRows")
 dialog.find_child("EditorTerrainRowsText",true,false).text="."
 dialog.find_child("EditorCancelTerrainRows",true,false).pressed.emit()
 await process_frame
 assert(not editor.has_node("EditorTerrainRows") and editor.level()==original)
 controls(app,"Redo terrain").pressed.emit()
 assert(editor.level()==expected)
 root.size=Vector2i(1440,900)
 root.content_scale_size=Vector2i(1440,900)
 var tabs=editor.find_child("CampaignEditorTabs",true,false)
 tabs.current_tab=tabs.get_tab_idx_from_control(editor.find_child("Route",true,false))
 editor.level().route_terrain="o";editor.level().route_position=[.2,.4]
 await process_frame
 editor.find_child("EditorAddBlankWarTable",true,false).pressed.emit();await process_frame
 tabs=editor.find_child("CampaignEditorTabs",true,false)
 tabs.current_tab=0;await process_frame
 var grid=editor.find_child("EditorGrid",true,false)
 var landmark=grid.marks.keys()[0]
 rows=editor.level().map.duplicate()
 rows[landmark.y]=rows[landmark.y].left(landmark.x)+"f"+rows[landmark.y].substr(landmark.x+1)
 controls(app,"Edit terrain rows").pressed.emit();await process_frame
 dialog=editor.get_node("EditorTerrainRows")
 dialog.find_child("EditorTerrainRowsText",true,false).text="\n".join(rows)
 dialog.confirmed.emit();await process_frame
 assert(editor.level().map[landmark.y][landmark.x]=="f" and grid.terrain_at(landmark)=="o")
 assert(editor.draft.battle_level(editor.selected).map[landmark.y][landmark.x]=="o")
 await verify_terrain_area(editor,landmark)
 await verify_terrain_fill(editor,landmark)
 await verify_map_overview(editor)

func verify_terrain_fill(editor,landmark: Vector2i):
 var grid=editor.grid
 var picker=editor.find_child("EditorTerrain",true,false)
 var toggle=editor.find_child("EditorTerrainFill",true,false)
 var forest=Draft.Rules.TERRAIN_PROFILES.keys().find("f")
 picker.select(forest);picker.item_selected.emit(forest)
 toggle.button_pressed=true
 var before=editor.level().map.duplicate()
 var start=Vector2i.ZERO
 while grid.marks.has(start) or grid.terrain_at(start)=="f":start.x+=1
 var history=editor.draft.terrain_history.duplicate(true)
 grid.tile_inspected.emit(landmark)
 assert(grid.terrain_fill.is_empty() and editor.grid_help.text.contains("Inherited route tiles"))
 grid.cursor=start
 grid.tile_inspected.emit(start)
 var tiles=grid.terrain_fill.duplicate()
 assert(tiles.has(start) and not tiles.has(landmark))
 assert(editor.grid_help.text.begins_with("Replace %d "%tiles.size()))
 assert(editor.level().map==before and editor.draft.terrain_history==history)
 grid.pointer_left_tiles.emit()
 assert(grid.terrain_fill.is_empty())
 var enter=InputEventKey.new();enter.keycode=KEY_ENTER;enter.pressed=true
 grid._gui_input(enter)
 assert(grid.terrain_fill.is_empty() and editor.grid_help.text=="This area is already Forest.")
 for y in before.size():
  for x in before[y].length():
   assert(editor.level().map[y][x]==("f" if tiles.has(Vector2i(x,y)) else before[y][x]))
 editor.step_terrain(false)
 assert(editor.level().map==before and grid.terrain_fill==tiles)
 toggle.button_pressed=false
 assert(grid.terrain_fill.is_empty())
 var another=0 if editor.selected!=0 else 1
 editor.select_chapter(another)
 await process_frame
 assert(editor.grid.terrain_fill.is_empty())
 print("PASS: connected terrain preview protects inherited tiles, stays read-only, and matches one keyboard undoable fill")

func verify_map_overview(editor):
 editor.select_chapter(0)
 await process_frame
 editor.apply_map_resize(Draft.MAX_BOARD)
 await process_frame
 var grid=editor.grid
 grid.cursor=Vector2i.ONE
 grid.change_zoom(2)
 var original_view=grid.visible_region()
 var document=editor.draft.encode()
 var history=editor.draft.terrain_history.duplicate(true)
 var open=editor.find_child("EditorMapOverview",true,false)
 open.pressed.emit()
 await process_frame;await process_frame
 var dialog=editor.get_node("EditorMapOverviewDialog")
 var preview=dialog.find_child("EditorMapOverviewGrid",true,false)
 assert(preview.zoom_level==1 and preview.view_window==original_view)
 assert(Rect2(Vector2.ZERO,preview.size).encloses(preview.board_rect()))
 var location=dialog.find_child("EditorOverviewTile",true,false)
 assert(preview.cell_size()>0 and preview.get_global_rect().end.y<=location.get_global_rect().position.y)
 assert(location.get_global_rect().end.y<=dialog.get_ok_button().get_global_rect().position.y)
 preview.change_zoom(2)
 assert(preview.zoom_level==1)
 var far=Draft.MAX_BOARD-Vector2i.ONE
 assert(not original_view.has_point(Vector2(far)+Vector2.ONE*.5))
 preview.cursor=far
 var enter=InputEventKey.new();enter.keycode=KEY_ENTER;enter.pressed=true
 preview._gui_input(enter)
 await process_frame
 await process_frame
 assert(not editor.has_node("EditorMapOverviewDialog") and grid.has_focus())
 assert(grid.zoom_level==3 and grid.cursor==far and grid.visible_region().has_point(Vector2(far)+Vector2.ONE*.5))
 var visited=grid.visible_region()
 open.pressed.emit()
 await process_frame
 dialog=editor.get_node("EditorMapOverviewDialog")
 dialog.canceled.emit()
 await process_frame
 assert(grid.cursor==far and grid.visible_region()==visited and open.has_focus())
 assert(editor.draft.encode()==document and editor.draft.terrain_history==history)
 print("PASS: overview navigates a 48 × 36 board at the current zoom, restores focus, and keeps the draft and undo history")

func verify_terrain_area(editor,landmark: Vector2i):
 var destination=editor.selected
 var select_tool=func(name: String):
  var picker=editor.find_child("EditorBrush",true,false)
  for item in picker.item_count:
   if picker.get_item_metadata(item)==name:
    picker.select(item);picker.item_selected.emit(item);return
  assert(false,"Missing terrain area tool")
 editor.select_chapter(0);await process_frame
 select_tool.call("Copy terrain area")
 var source=editor.level().duplicate(true)
 editor.grid.tile_edited.emit(Vector2i.ONE,false)
 editor.grid.tile_inspected.emit(Vector2i.ZERO)
 assert(editor.grid.terrain_region==Rect2i(0,0,2,2))
 editor.grid.tile_edited.emit(Vector2i.ZERO,false)
 assert(editor.terrain_clip==[source.map[0].left(2),source.map[1].left(2)] and editor.level()==source)
 editor.select_chapter(destination);await process_frame
 select_tool.call("Paste terrain area")
 var before=editor.level().duplicate(true)
 var corner=editor.grid.board_size()-Vector2i.ONE
 editor.grid.tile_edited.emit(corner,false)
 assert(editor.level()==before)
 editor.grid.tile_inspected.emit(landmark)
 assert(editor.grid.terrain_region==Rect2i(landmark,Vector2i(2,2)) and editor.grid.terrain_stamp==editor.terrain_clip)
 editor.grid.tile_edited.emit(landmark,false)
 var after=editor.level().duplicate(true)
 assert(after.map[landmark.y][landmark.x]==before.map[landmark.y][landmark.x] and editor.grid.terrain_at(landmark)=="o")
 assert(after.map[landmark.y+1].substr(landmark.x,2)==editor.terrain_clip[1])
 assert(after.enemies==before.enemies and after.deployment_positions==before.deployment_positions)
 editor.step_terrain(false)
 assert(editor.level()==before)
 editor.step_terrain(true)
 assert(editor.level()==after)
 editor.step_terrain(false)

 editor.terrain_clip.assign(["pf~","h=o"])
 editor.show_brush_options()
 var rotate=editor.find_child("EditorRotateTerrainStamp",true,false)
 var mirror=editor.find_child("EditorMirrorTerrainStamp",true,false)
 assert(rotate.visible and mirror.visible and editor.grid.terrain_region.size==Vector2i(3,2))
 rotate.pressed.emit()
 assert(editor.terrain_clip==["hp","=f","o~"] and editor.grid.terrain_region.size==Vector2i(2,3))
 mirror.pressed.emit()
 assert(editor.grid.terrain_stamp==["ph","f=","~o"] and editor.level()==before)
 editor.grid.tile_edited.emit(corner-Vector2i.ONE,false)
 assert(editor.level()==before)
 editor.grid.tile_edited.emit(landmark,false)
 assert(editor.grid.terrain_at(landmark)=="o" and editor.level().map[landmark.y][landmark.x]==before.map[landmark.y][landmark.x])
 assert(editor.level().map[landmark.y+1].substr(landmark.x,2)=="f=")
 assert(editor.level().map[landmark.y+2].substr(landmark.x,2)=="~o")
 editor.step_terrain(false)
 assert(editor.level()==before)

 var escape=InputEventKey.new();escape.keycode=KEY_ESCAPE;escape.pressed=true
 editor.grid._gui_input(escape)
 assert(editor.brush==0 and not rotate.is_visible_in_tree() and not mirror.is_visible_in_tree())
 assert(editor.grid.terrain_stamp.is_empty() and not editor.grid.terrain_region.has_area())
 print("PASS: terrain area copies across chapters, rotates and flips its preview, preserves route locations, rejects overflow and undoes in one step")

func verify_editor_dialog_layout(app):
 var editor=app.campaign_editor
 var before=editor.draft.encode()
 var tabs=editor.find_child("CampaignEditorTabs",true,false)
 var previous_tab=tabs.current_tab
 for dimensions in [Vector2i(720,640),Vector2i(1440,900)]:
  root.size=dimensions
  root.content_scale_size=dimensions
  tabs.current_tab=0;await process_frame
  controls(app,"Transfer JSON").pressed.emit()
  await verify_dialog_bounds(editor,"EditorTransferDialog",["EditorTransferText","EditorTransferSetup","EditorOpenCampaignFile","EditorSaveCampaignFile","EditorCampaignTransferStatus"])
  controls(app,"Preview score").pressed.emit()
  await verify_dialog_bounds(editor,"EditorScorePreview",["MusicRoomCalm","MusicRoomAblaze"])
  editor.find_child("EditorFindMapLocation",true,false).pressed.emit()
  await verify_dialog_bounds(editor,"EditorMapSearchDialog",["EditorMapSearch","EditorMapLocations"])
  editor.find_child("EditorFindChapter",true,false).pressed.emit()
  await verify_dialog_bounds(editor,"EditorChapterSearchDialog",["EditorChapterSearch","EditorChapterMatches"])
  tabs.current_tab=tabs.get_tab_idx_from_control(editor.find_child("Encounters",true,false))
  await process_frame
  controls(app,"Preview deployment").pressed.emit()
  await verify_dialog_bounds(editor,"EditorDeploymentPreview",["EditorDeploymentSummary","EditorDeploymentPressure","EditorDeploymentList"])
  controls(app,"Enemy arrivals").pressed.emit()
  await verify_dialog_bounds(editor,"EditorArrivalSchedule",["EditorArrivalDifficulty","EditorArrivalList"])
  var deployments=editor.level().deployment_positions
  editor.level().deployment_positions=[]
  controls(app,"Preview deployment").pressed.emit()
  await verify_dialog_bounds(editor,"EditorDeploymentPreview",["EditorDeploymentIssue"])
  editor.level().deployment_positions=deployments
  tabs.current_tab=tabs.get_tab_idx_from_control(editor.find_child("Company",true,false))
  await process_frame
  editor.find_child("EditorFindRecruitArrivals",true,false).pressed.emit()
  await verify_dialog_bounds(editor,"EditorRecruitArrivalSearch",["EditorRecruitArrivalQuery","EditorRecruitArrivalMatches"])
  tabs.current_tab=tabs.get_tab_idx_from_control(editor.find_child("Story",true,false))
  await process_frame
  editor.find_child("EditorChapterDialogue_openingLossOptions",true,false).pressed.emit()
  await verify_dialog_bounds(editor,"EditorLossDialogue",["EditorLossLine","EditorLineExpression","EditorLinePainting","EditorLossWords","EditorLossRequires","EditorLossAlternatives","EditorLossError"])
 tabs.current_tab=previous_tab
 assert(editor.draft.encode()==before)

func verify_enemy_arrival_schedule(app):
 var editor=app.campaign_editor
 var tabs=editor.find_child("CampaignEditorTabs",true,false)
 var previous_tab=tabs.current_tab
 var previous_enemy=editor.selected_enemy
 var previous_hard=editor.arrival_schedule_hard
 var record=editor.chapter()
 var original=record.level
 var original_outcomes=record.get("outcomes")
 record.level=original.duplicate(true)
 var layout=record.level
 layout.objective="seize";layout.hold_enemy_phase=true
 layout.site_scenes=[{"id":"lamp","name":"High lamp","position":[2,2],"signal_light":true}]
 layout.enemies=[layout.enemies[0],
  {"name":"Road riders","position":[3,3],"job":"Rider","arrival_turn":4,"arrival_phase":"enemy","arrival_site":"lamp","arrival_on_schedule":true},
  {"name":"Bridge watch","position":[4,3],"job":"Knight","arrival_turn":2,"arrival_phase":"enemy","summon_caster":"Marsh keeper"},
  {"name":"River levy","position":[5,3],"job":"Corsair","arrive_on_defense":true}]
 layout.hard_enemies=[{"name":"Hill watch","position":[6,3],"job":"Knight","arrival_turn":2}]
 record.outcomes=[{"at":"opening","reserve_route":{"name":"Bridge watch","position":[6,4],"turn":3}}]
 var before=editor.draft.encode()
 var dirty=editor.dirty
 editor.arrival_schedule_hard=false
 tabs.current_tab=tabs.get_tab_idx_from_control(editor.find_child("Encounters",true,false))
 await process_frame
 controls(app,"Enemy arrivals").pressed.emit()
 var dialog=editor.get_node("EditorArrivalSchedule")
 var difficulty=dialog.find_child("EditorArrivalDifficulty",true,false)
 var list=dialog.find_child("EditorArrivalList",true,false).get_child(0)
 var text_for_list=func():return list.get_children().map(func(control):return control.text)
 var standard=text_for_list.call()
 assert(standard[0]=="Enemy phase 2" and standard[4]=="Enemy phase 4" and standard[7]=="Field triggers",str(standard))
 assert("Requires Marsh keeper to cast when Enemy summons is on." in standard)
 assert("Earlier event can change arrival to enemy phase 3 at tile 6, 4." in standard)
 assert("Light High lamp · Can arrive earlier after this event" in standard)
 assert("Arrives on the first enemy phase of the standard defense." in standard)
 var swap=dialog.find_child("EditorArrivalMapToggle",true,false)
 var board=dialog.find_child("EditorArrivalMap",true,false)
 var wave=dialog.find_child("EditorArrivalWave",true,false)
 var status=dialog.find_child("EditorArrivalMapStatus",true,false)
 swap.pressed.emit();await process_frame
 assert(board.is_visible_in_tree() and board.has_focus() and board.board_rect().has_area() and not list.is_visible_in_tree())
 assert(board.arrival_markers.size()==4 and board.arrival_markers.all(func(marker):return not marker.hard))
 for expected in [["Enemy phase 3",Vector2i(6,4),"↗","earlier event"],["Field triggers",Vector2i(5,3),"?","River levy"]]:
  for index in wave.item_count:
   if wave.get_item_text(index)==expected[0]:wave.select(index);wave.item_selected.emit(index);break
  assert(board.arrival_markers.size()==1 and board.arrival_markers[0].symbol==expected[2])
  board.tile_inspected.emit(expected[1])
  assert(expected[3] in status.text)
 difficulty.select(1);difficulty.item_selected.emit(1)
 assert(wave.get_item_text(wave.selected)=="Field triggers" and board.arrival_markers.size()==1)
 wave.select(0);wave.item_selected.emit(0)
 assert(board.arrival_markers.size()==5 and board.arrival_markers.any(func(marker):return marker.hard and marker.position==[6,3]))
 swap.pressed.emit();await process_frame
 assert(list.is_visible_in_tree() and not board.is_visible_in_tree())
 var hard=text_for_list.call()
 assert(hard.slice(0,3)==["Player phase 2","Hill watch · Tile 6, 3 · Hard only","Enemy phase 2"],str(hard))
 list.get_node("EditorScheduledEnemy_4").pressed.emit()
 await process_frame;await process_frame
 assert(not editor.has_node("EditorArrivalSchedule") and editor.selected_enemy==4)
 var selector=editor.find_child("EditorEncounter",true,false)
 assert(selector.selected==4 and selector.has_focus())
 assert(editor.draft.encode()==before and editor.dirty==dirty)
 controls(app,"Enemy arrivals").pressed.emit()
 dialog=editor.get_node("EditorArrivalSchedule")
 assert(dialog.find_child("EditorArrivalDifficulty",true,false).selected==1)
 dialog.canceled.emit()
 await process_frame
 record.level=original
 if original_outcomes==null:record.erase("outcomes")
 else:record.outcomes=original_outcomes
 editor.selected_enemy=previous_enemy;editor.arrival_schedule_hard=previous_hard
 tabs.current_tab=previous_tab
 print("PASS: the arrival list and map sort waves, reveal field and alternate positions, filter Hard, and open the exact reserve without editing the draft")

func verify_map_search(app):
 var editor=app.campaign_editor
 var before=editor.draft.encode()
 editor.find_child("EditorFindMapLocation",true,false).pressed.emit()
 await process_frame
 var dialog=editor.get_node("EditorMapSearchDialog")
 var search=dialog.find_child("EditorMapSearch",true,false)
 var results=dialog.find_child("EditorMapLocations",true,false)
 search.text_changed.emit("DePloYment 1")
 assert(results.item_count>=1 and results.get_item_text(0).begins_with("Deployment 1 ·"))
 assert(results.get_item_metadata(0)==Rules.Winch.point(editor.level().deployment_positions[0]))
 search.text_changed.emit("-1, 500")
 assert(results.item_count==0 and dialog.get_ok_button().disabled)
 var far=editor.grid.board_size()-Vector2i.ONE
 var query="%d, %d"%[far.x,far.y]
 search.text_changed.emit(query)
 assert(results.item_count==1 and results.get_item_metadata(0)==far)
 search.text_submitted.emit(query)
 await process_frame;await process_frame
 assert(not editor.has_node("EditorMapSearchDialog") and editor.grid.cursor==far and editor.grid.has_focus())
 assert(editor.draft.encode()==before)

func verify_find_chapter(editor):
 var before=editor.draft.encode()
 var dirty=editor.dirty
 var old_tab=editor.active_tab
 editor.find_child("EditorFindChapter",true,false).pressed.emit()
 await process_frame
 var dialog=editor.get_node("EditorChapterSearchDialog")
 var search=dialog.find_child("EditorChapterSearch",true,false)
 var results=dialog.find_child("EditorChapterMatches",true,false)
 assert(search.has_focus() and results.item_count==32)
 search.text_changed.emit("2")
 assert(results.item_count==1 and results.get_item_metadata(0)==1)
 search.text_changed.emit("32")
 assert(results.item_count==1 and results.get_item_metadata(0)==31)
 search.text_changed.emit("99")
 assert(results.item_count==0 and dialog.get_ok_button().disabled)
 search.text_changed.emit("  Cinderford ASH  ")
 assert(results.item_count==1 and results.get_item_metadata(0)==0)
 search.text_submitted.emit("Cinderford ASH")
 await process_frame;await process_frame
 assert(not editor.has_node("EditorChapterSearchDialog") and editor.selected==0)
 assert(editor.source_chapter.has_focus() and editor.active_tab==old_tab)
 assert(editor.draft.encode()==before and editor.dirty==dirty)
 print("PASS: chapter finder handles 32 chapters, exact numbers, combined title and location, Enter navigation and empty results without editing the draft")

func verify_crop_preview(app):
 var editor=app.campaign_editor
 var draft=editor.draft
 var original=draft.encode()
 var rows=editor.level().map.duplicate()
 var original_size=editor.grid.board_size()
 var dirty=editor.dirty
 var width=editor.find_child("EditorMapWidth",true,false)
 var height=editor.find_child("EditorMapHeight",true,false)
 var resize=editor.find_child("EditorResizeMap",true,false)
 draft.remember_terrain(editor.selected)
 width.value=6;height.value=5
 resize.pressed.emit()
 await process_frame
 var dialog=editor.get_node("EditorCropMapDialog")
 var preview=dialog.find_child("EditorCropPreview",true,false)
 assert(preview.board_size()==original_size and preview.crop_retained==Rect2i(0,0,6,5))
 var summary=dialog.find_child("EditorCropSummary",true,false).text
 assert("%d tiles removed"%(original_size.x*original_size.y-30) in summary)
 assert(draft.encode()==original and draft.can_step_terrain(editor.selected,false))
 await verify_dialog_bounds(editor,"EditorCropMapDialog",["EditorCropSummary","EditorCropPreview","EditorCropPlacements"])
 assert(draft.encode()==original and draft.can_step_terrain(editor.selected,false) and editor.dirty==dirty)
 width.value=original_size.x-1;height.value=original_size.y
 resize.pressed.emit()
 await process_frame
 editor.get_node("EditorCropMapDialog").confirmed.emit()
 await process_frame
 assert(editor.grid.board_size()==original_size-Vector2i.RIGHT)
 assert(editor.level().map==rows.map(func(line):return line.left(original_size.x-1)))
 assert(not draft.can_step_terrain(editor.selected,false) and editor.dirty)
 assert(draft.decode(original).is_empty())
 editor.dirty=dirty
 editor.select_chapter(editor.selected)
 print("PASS: crop preview shows removed squares and displaced markers, cancel keeps terrain and undo, and confirmation removes only the intended column")

func verify_dialog_bounds(editor,dialog_name: String,names: Array):
 await process_frame;await process_frame
 var dialog=editor.get_node(dialog_name)
 var frame=Rect2(dialog.position,dialog.size)
 assert(root.get_visible_rect().encloses(frame),"%s exceeds %s: %s"%[dialog_name,root.get_visible_rect(),frame])
 var panel=Rect2(Vector2.ZERO,Vector2(dialog.size))
 var confirm=dialog.get_ok_button().get_global_rect()
 assert(panel.encloses(confirm))
 for item in names:
  var field=dialog.find_child(item,true,false)
  var bounds=field.get_global_rect()
  assert(panel.encloses(bounds) and bounds.end.y<=confirm.position.y,"%s exceeds dialog content: %s"%[item,bounds])
 dialog.canceled.emit()
 await process_frame
 assert(not editor.has_node(dialog_name))

func verify_playtest_transfer(app,scratch: String,expected: Dictionary):
 app.show_battle_menu();await process_frame
 controls(app,"Return to editor").pressed.emit();await process_frame
 var editor=app.campaign_editor
 var draft=editor.draft
 var plain=draft.encode()
 var setup=editor.playtest_setup.duplicate()
 var chapter=editor.chapter().key
 controls(app,"Transfer JSON").pressed.emit();await process_frame
 var transfer=editor.find_child("EditorTransferSetup",true,false)
 assert(not transfer.button_pressed)
 transfer.button_pressed=true
 var path=scratch.path_join("shared-playtest.campaign.json")
 controls(app,"Save JSON file").pressed.emit();await process_frame
 var picker=editor.find_child("EditorCampaignFilePicker",true,false)
 picker.file_selected.emit(path);await process_frame
 var payload=FileAccess.get_file_as_string(path)
 var incoming=Draft.new()
 assert(incoming.decode(payload).is_empty() and incoming.encode()==plain)
 var damaged=JSON.parse_string(payload)
 damaged.editor.setup.pressure=11
 assert("retry pressure" in incoming.decode(JSON.stringify(damaged)))
 damaged.editor.setup.pressure=2
 damaged.editor.chapter="missing"
 assert("chapter is missing" in incoming.decode(JSON.stringify(damaged)))
 assert(incoming.decode(plain).is_empty() and incoming.transferred_editor_state.is_empty())
 editor.get_node("EditorTransferDialog").canceled.emit();await process_frame
 editor.select_chapter(0)
 editor.playtest_setup.seed=17;editor.playtest_setup.pressure=0
 controls(app,"Transfer JSON").pressed.emit();await process_frame
 controls(app,"Open JSON file").pressed.emit();await process_frame
 picker=editor.find_child("EditorCampaignFilePicker",true,false)
 picker.file_selected.emit(path);await process_frame
 assert(editor.draft.encode()==plain and editor.chapter().key==chapter and editor.playtest_setup==setup)
 assert(editor.selected==11 and editor.playtest_setup=={"fixed_seed":true,"seed":267,"pressure":2})
 controls(app,"Resume playtest").pressed.emit();await finish_presentation(app)
 assert(app.screen=="battle" and canonical(app.game.save_data("battle"))==expected)
 print("PASS: the shared playtest file restores the chosen Valley chapter, seed 267 and pressure 2, and resumes the exact battle")

func verify_move_to_chapter(app):
 var editor=app.campaign_editor
 var draft=editor.draft
 draft.load_poem_template(true)
 var origin=11
 while draft.data.chapters.size()<Draft.MAX_CHAPTERS:
  draft.insert_chapter(draft.data.chapters.size()-1,false)
 var valley=draft.data.chapters[origin]
 var links=valley.level.site_scenes
 var anchor=links[0].route_key
 var destination=Draft.MAX_CHAPTERS-1
 var recruit=draft.add_recruit(draft.data.recruits[1],valley.key)
 var recruit_id=draft.data.recruits[recruit].id
 valley.level.extra_standard_pins=[anchor]
 valley.section=true
 var old_terrain=valley.level.map.duplicate()
 draft.remember_terrain(origin)
 draft.paint(valley.level,Vector2i(0,15),"h")
 var locations=links.map(func(site):return draft.site_position(origin,site))
 var order=draft.data.chapters.map(func(record):return record.key)
 editor.select_chapter(origin)
 await verify_find_chapter(editor)
 editor.select_chapter(origin)
 await process_frame
 controls(app,"Move to…").pressed.emit();await process_frame
 var dialog=editor.get_node("EditorMoveChapterDialog")
 var position=dialog.find_child("EditorChapterDestination",true,false)
 assert(position.value==12 and position.max_value==32)
 dialog.confirmed.emit();await process_frame
 assert(editor.selected==origin and not editor.has_node("EditorMoveChapterDialog"))
 assert(draft.data.chapters.map(func(record):return record.key)==order)
 controls(app,"Move to…").pressed.emit();await process_frame
 dialog=editor.get_node("EditorMoveChapterDialog")
 position=dialog.find_child("EditorChapterDestination",true,false)
 position.value=3
 assert(dialog.find_child("EditorChapterDestinationPreview",true,false).text.begins_with("Before 03"))
 position.get_line_edit().text=str(destination+1)
 dialog.confirmed.emit();await process_frame
 assert(editor.selected==destination and editor.chapter()==valley and editor.dirty)
 order.append(order.pop_at(origin))
 assert(draft.data.chapters.map(func(record):return record.key)==order)
 assert(links.map(func(site):return draft.site_position(destination,site))==locations)
 assert(draft.standard_pin_tiles(destination)==[locations[0]])
 controls(app,"Undo terrain").pressed.emit()
 assert(valley.level.map==old_terrain)
 var content=draft.compile().content
 assert(destination in content.section_starts)
 assert(content.roster.filter(func(person):return person.id==recruit_id)[0].join==destination)
 assert(content.chapters[destination].site_scenes[0].position==locations[0])

func verify_site_recruitment(app):
 controls(app,"New draft").pressed.emit();await process_frame
 var editor=app.campaign_editor
 var draft=editor.draft
 var recruit_index=draft.add_recruit(draft.data.recruits[1],"")
 var recruit=draft.data.recruits[recruit_index]
 recruit.name="Merrin"
 draft.insert_chapter(0,false)
 draft.data.chapters[0].level.objective_position=[0,4]
 editor.selected_person=recruit_index
 editor.select_chapter(0);await process_frame
 var site=Vector2i(0,3)
 editor.grid.cursor=site
 var tabs=editor.find_child("CampaignEditorTabs",true,false)
 tabs.current_tab=tabs.get_tab_idx_from_control(editor.find_child("Company",true,false))
 await process_frame
 var job=editor.find_child("EditorRecruitClass",true,false)
 var gear=editor.find_child("EditorRecruitEquipment",true,false)
 var appearance=editor.find_child("EditorRecruitAppearance",true,false)
 var portrait=editor.find_child("EditorRecruitPortrait",true,false)
 var sprite=editor.find_child("EditorRecruitSprite",true,false)
 var choose=func(field,value):
  for index in field.item_count:
   if field.get_item_metadata(index)!=value:continue
   field.select(index);field.item_selected.emit(index)
   return
  assert(false,"No editor option for "+value)
 var original_sprite=app.map_catalog.preview_sprite(draft.build_recruit(recruit))
 assert(portrait.texture==app.portraits.get_portrait("oren") and sprite.texture==original_sprite)
 choose.call(appearance,"sera")
 assert(portrait.texture==app.portraits.get_portrait("sera"))
 assert(sprite.texture!=original_sprite and sprite.texture==app.map_catalog.preview_sprite(draft.build_recruit(recruit)))
 choose.call(appearance,"oren")
 for dimensions in [Vector2i(720,640),Vector2i(1440,900)]:
  root.size=dimensions;root.content_scale_size=dimensions
  await process_frame;await process_frame
  var visible=editor.find_child("Company",true,false).get_global_rect()
  for control in [portrait,sprite,appearance,job,gear]:
   var bounds=control.get_global_rect()
   assert(bounds.position.x>=visible.position.x and bounds.end.x<=visible.end.x)
  assert(not portrait.get_global_rect().intersects(sprite.get_global_rect()))
 choose.call(gear,"javelin")
 choose.call(job,"Rider")
 assert(recruit.item=="javelin" and gear.get_selected_metadata()=="javelin")
 assert(sprite.texture!=original_sprite and sprite.texture==app.map_catalog.preview_sprite(draft.build_recruit(recruit)))
 choose.call(job,"Duelist")
 assert(not recruit.has("item") and gear.get_selected_metadata()=="")
 choose.call(job,"Knight")
 choose.call(gear,"javelin")
 var equipped_draft=Draft.new()
 assert(equipped_draft.decode(draft.encode()).is_empty() and equipped_draft.data.recruits[recruit_index].item=="javelin")
 equipped_draft.data.recruits[recruit_index].item="iron_sword"
 assert(equipped_draft.structural_problem(equipped_draft.data)=="A recruit has starting equipment their class cannot use.")
 var image=Image.create_empty(60,90,false,Image.FORMAT_RGBA8)
 image.fill(Color.TRANSPARENT)
 image.fill_rect(Rect2i(12,12,36,66),Color("#622946"))
 editor.apply_recruit_portrait(recruit,image.save_png_to_buffer())
 await process_frame
 tabs=editor.find_child("CampaignEditorTabs",true,false)
 portrait=editor.find_child("EditorRecruitPortrait",true,false)
 var imported=portrait.texture
 assert(imported is ImageTexture and imported.get_image().get_pixel(0,0).a==0.0)
 assert(imported.get_image().get_pixel(112,168).is_equal_approx(Color("#622946")))
 assert(editor.find_child("EditorRecruitSprite",true,false).texture==app.map_catalog.preview_sprite(draft.build_recruit(recruit)))
 var image_code: String=recruit.portrait_image
 assert(not draft.import_recruit_portrait(recruit,PackedByteArray([1,2,3])).is_empty() and recruit.portrait_image==image_code)
 var portrait_copy=Draft.new()
 assert(portrait_copy.decode(draft.encode()).is_empty())
 assert(portrait_copy.compile().content.recruit_portraits[recruit.id]==image_code)
 portrait_copy.data.recruits[recruit_index].portrait_image=Marshalls.raw_to_base64(image.save_png_to_buffer())
 assert(portrait_copy.structural_problem(portrait_copy.data)=="A recruit has an invalid imported portrait.")
 editor.find_child("EditorResetPortrait",true,false).pressed.emit()
 await process_frame
 assert(not recruit.has("portrait_image") and editor.find_child("EditorRecruitPortrait",true,false).texture==app.portraits.get_portrait("oren"))
 editor.apply_recruit_portrait(recruit,image.save_png_to_buffer())
 await process_frame
 tabs=editor.find_child("CampaignEditorTabs",true,false)
 editor.find_child("EditorRecruitSpriteSheet",true,false).pressed.emit()
 await process_frame
 var sheet_dialog=editor.find_child("EditorSpriteSheet",true,false)
 var sheet_status=sheet_dialog.find_child("EditorSpriteSheetStatus",true,false)
 var sheet_preview=sheet_dialog.find_child("EditorSpriteSheetPreview",true,false)
 for viewport in [Vector2i(720,640),Vector2i(1440,900)]:
  root.size=viewport;root.content_scale_size=viewport
  await process_frame;await process_frame
  var visible=Rect2(Vector2.ZERO,sheet_dialog.size)
  for control in [sheet_preview,sheet_status,sheet_dialog.find_child("EditorSaveSpriteTemplate",true,false)]:
   assert(visible.encloses(control.get_global_rect()),str(control.get_global_rect()))
 var sheet=sheet_preview.texture.get_image()
 assert(sheet.get_size()==Draft.MapSprite.SIZE and Draft.MapSprite.read_sheet(sheet.save_png_to_buffer())!=null)
 var author_color=Color("#e3327a")
 for row in 4:
  for column in 8:
   sheet.fill_rect(Rect2i(column*64+6,row*64+12,3,3),author_color)
 var edited=sheet.save_png_to_buffer()
 editor.apply_sprite_sheet(sheet_dialog,recruit,sheet_status,edited)
 assert(sheet_status.text=="Custom sprite is stored in the draft.",sheet_status.text)
 assert(editor.find_child("EditorRecruitSprite",true,false).texture.get_image().get_pixel(6,12).is_equal_approx(author_color))
 var sprite_code: String=recruit.sprite_image
 sheet.fill_rect(Rect2i(0,0,64,64),Color.TRANSPARENT)
 editor.apply_sprite_sheet(sheet_dialog,recruit,sheet_status,sheet.save_png_to_buffer())
 assert(sheet_status.text.contains("all 32 frames") and recruit.sprite_image==sprite_code)
 var sprite_copy=Draft.new()
 assert(sprite_copy.decode(draft.encode()).is_empty() and sprite_copy.compile().content.recruit_map_sprites[recruit.id]==sprite_code)
 sheet_dialog.find_child("EditorResetSpriteSheet",true,false).pressed.emit()
 assert(not recruit.has("sprite_image") and editor.find_child("EditorRecruitSprite",true,false).texture==app.map_catalog.preview_sprite(draft.build_recruit(recruit)))
 editor.apply_sprite_sheet(sheet_dialog,recruit,sheet_status,edited)
 sheet_dialog.confirmed.emit()
 await process_frame
 var company=editor.find_child("Company",true,false)
 company.scroll_vertical=48
 await process_frame
 var previous_scroll=company.scroll_vertical
 var company_tab=tabs.current_tab
 var draft_before=draft.encode()
 var disk_before=FileAccess.get_file_as_string(app.save_path)
 var backdrop=editor.level().environment
 controls(app,"Preview 3D model").pressed.emit();await process_frame
 assert(app.screen=="model" and app.preview_unit.id==recruit.id and app.preview_unit.item=="javelin")
 assert(app.portraits.get_unit_portrait(app.preview_unit) is ImageTexture)
 assert(app.ui.find_child("PreviewMapSprite",true,false).visual_id=="draft_sprite."+recruit.id)
 assert(app.stage.get_meta("environment")==backdrop and app.stage.has_node("PreviewCamera"))
 choose.call(app.ui.find_child("PreviewAction",true,false),"throw")
 choose.call(app.ui.find_child("PreviewModels",true,false),"current")
 assert(app.screen=="model" and app.preview_unit.id==recruit.id)
 controls(app,"Return to editor [Esc]").pressed.emit()
 for frame in 4:await process_frame
 assert(app.screen=="campaign_editor" and app.campaign_editor.draft==draft)
 editor=app.campaign_editor
 tabs=editor.find_child("CampaignEditorTabs",true,false)
 assert(tabs.current_tab==company_tab and editor.selected_person==recruit_index and editor.grid.cursor==site)
 assert(editor.find_child("Company",true,false).scroll_vertical==previous_scroll)
 assert(editor.find_child("EditorRecruitModel",true,false).has_focus())
 assert(draft.encode()==draft_before and FileAccess.get_file_as_string(app.save_path)==disk_before)
 tabs.current_tab=tabs.get_tab_idx_from_control(editor.find_child("Story",true,false))
 await process_frame
 controls(app,"Add tile scene").pressed.emit()
 var picker=editor.find_child("EditorTileSceneRecruit",true,false)
 assert(picker.get_item_metadata(0)=="")
 for index in picker.item_count:
  if picker.get_item_metadata(index)!=recruit.id:continue
  picker.select(index);picker.item_selected.emit(index);break
 var scene=editor.level().site_scenes[0]
 assert(scene.recruit==recruit.id and draft.recruit_in_use(recruit.id))
 var text="If the crossing holds, I’ll march with you."
 editor.find_child("EditorTileSceneLines",true,false).text="narrator | "+text
 editor.find_child("EditorTileSceneLines",true,false).text_changed.emit()
 var cache=Vector2i(0,4)
 for id in ["cache","second_cache"]:
  editor.level().site_scenes.append({"id":id,"position":[cache.x,cache.y],"lines":[],"refill_tonics":true})
 draft.data.settings.permadeath=true
 draft.data.settings.action_saves=true
 draft.data.settings.section_restarts=true
 var copy=Draft.new()
 assert(copy.decode(draft.encode()).is_empty() and copy.compile().content.chapters[0].site_scenes[0].recruit==recruit.id)
 copy.paint(copy.data.chapters[0].level,site,"#")
 assert(copy.battle_readiness(0).description=="Move the recruitment site at 0, 3 to passable terrain.")
 copy.data.chapters[0].level.site_scenes[0].recruit="missing_member"
 assert(copy.structural_problem(copy.data)=="A recruitment site needs a recruit from the company roster.")
 controls(app,"Play from start").pressed.emit();await finish_presentation(app)
 var card=app.ui.find_child("Company_"+recruit.id,true,false)
 assert(app.screen=="camp" and card.deploy_button.disabled and card.state_label.text=="AWAITING RECRUITMENT")
 controls(app,"Deploy company  >").pressed.emit();await finish_presentation(app)
 assert(app.screen=="battle" and app.markers.has_node("SiteBadges"))
 var initial=canonical(app.game.save_data("battle"))
 var initial_file=FileAccess.get_file_as_string(app.campaign_save_path())
 app.cursor_visible=false
 controls(app,"Next site [J]").pressed.emit();await process_frame
 assert(app.cursor_tile==site and app.terrain_card.tile==site)
 assert(app.terrain_card.dialogue.text=="Recruit · Dialogue")
 var next_site=InputEventKey.new();next_site.keycode=KEY_J;next_site.pressed=true
 app._input(next_site);await process_frame
 assert(app.cursor_tile==cache and app.terrain_card.dialogue.text=="Field tonic refill")
 app._input(next_site);await process_frame
 assert(app.cursor_tile==site and canonical(app.game.save_data("battle"))==initial)
 assert(FileAccess.get_file_as_string(app.campaign_save_path())==initial_file)
 await app.click_tile(Vector2i(1,3));await app.click_tile(site)
 assert(app.game.at(site).id=="lyra" and app.game.at(site).potions==2)
 app.wait_action();await await_phase_dialogue(app,text)
 var interrupted=app.game.read_saved_data(app.campaign_save_path())
 var runtime=app.game.info().site_scenes[0]
 var token=app.game.site_scene_token(runtime)
 assert(token not in interrupted.story_seen and recruit.id not in interrupted.trials.volunteers)
 await finish_presentation(app)
 assert(app.game.restore_save(interrupted)=="battle")
 app.resume_saved_battle();await await_phase_dialogue(app,text);await finish_presentation(app)
 var saved=app.game.read_saved_data(app.campaign_save_path())
 assert(saved.story_seen.count(token)==1 and saved.trials.volunteers.count(recruit.id)==1)
 assert(app.game.available().any(func(member):return member.id==recruit.id))
 assert(not app.game.units.any(func(unit):return unit.id==recruit.id) and app.game.site_events_at(site).is_empty())
 assert(app.markers.get_node("SiteBadges").mesh.surface_get_array_len(0)==24)
 app._input(next_site);await process_frame
 assert(app.cursor_tile==cache and app.terrain_card.dialogue.text=="Field tonic refill")
 var reloaded=Rules.new(app.game.content)
 assert(reloaded.restore_save(saved)=="battle" and reloaded.trials.volunteers.count(recruit.id)==1)
 assert(reloaded.complete_site_scene(runtime).is_empty())
 reloaded.at(site).hp=0
 assert(reloaded.retry_battle() and reloaded.trials.volunteers.count(recruit.id)==1)
 assert(reloaded.available().any(func(member):return member.id==recruit.id))
 assert(reloaded.restore_save(reloaded.save_data("camp"))=="camp")
 await app.click_tile(Vector2i(1,4));await app.click_tile(Vector2i(0,4))
 app.wait_action();await finish_presentation(app)
 assert(app.screen=="result" and app.game.result()=="victory")
 controls(app,"Continue the chronicle").pressed.emit();await finish_presentation(app)
 assert(app.screen=="camp" and app.game.chapter==1 and recruit.id in app.game.deployed)
 card=app.ui.find_child("Company_"+recruit.id,true,false)
 assert(card.state_label.text=="IN COMPANY")
 var new_ally=app.game.available().filter(func(unit):return unit.id==recruit.id)[0]
 assert(new_ally.item=="javelin" and new_ally.reach==2 and not app.game.item_accessible(app.game.item_for(new_ally)))
 var face=app.portraits.get_unit_portrait(new_ally)
 assert(face is ImageTexture and app.portraits.get_forecast_portrait(new_ally)==face)
 assert(app.portraits.get_unit_dialogue_portrait(new_ally,"resolute")==face)
 assert(app.portraits.get_critical_portrait(new_ally).atlas==face and not new_ally.has("portrait_image"))
 print("PASS: imported transparent portraits survive draft transfer and playtest, appear in the editor and at runtime, and can be reset")
 app.show_equipment(new_ally);await process_frame
 var equipped=app.ui.find_children("*","Button",true,false).filter(func(button):return button.text=="Equipped")
 assert(equipped.size()==1 and equipped[0].disabled)
 controls(app,"Return to war council").pressed.emit();await process_frame
 controls(app,"Deploy company  >").pressed.emit();await finish_presentation(app)
 assert(app.game.units.any(func(unit):return unit.id==recruit.id) and app.unit_nodes.has(recruit.id))
 var deployed=app.game.living("player").filter(func(unit):return unit.id==recruit.id)[0]
 assert(deployed.item=="javelin" and deployed.reach==2)
 var map_sprite=app.unit_nodes[recruit.id]
 var visual_id="imported."+recruit.id
 assert(map_sprite.visual_id==visual_id and not deployed.has("sprite_image"))
 map_sprite.face_step(Vector2i.LEFT)
 assert(map_sprite.player.frame_index()==10 and not map_sprite.sprite.flip_h)
 map_sprite.player.play("act","east");map_sprite.player.advance(.17);map_sprite.update_frame()
 assert(map_sprite.player.frame_index()==21 and map_sprite.sprite.texture.get_image().get_pixel(6,12).is_equal_approx(author_color))
 assert(app.ui.find_child("NextSite",true,false)==null)
 app.close_campaign_preview();await process_frame
 assert(not app.map_catalog.assets.has(visual_id))
 print("PASS: all 32 sprite frames travel in the draft, keep their facing and action timing, and restore the catalogue in another campaign")

func verify_route_arena_reuse(app):
 var editor=app.campaign_editor
 var draft=editor.draft
 draft.load_poem_template(true)
 var stage=11
 var crossing=Vector2i(6,9)
 var moved_crossing=Vector2i(6,10)
 var table=draft.data.chapters[stage].level
 draft.paint(table,crossing,"p")
 draft.paint(table,moved_crossing,"p")
 var painter=preload("res://scripts/scenery.gd").new()
 var arena_at=func(model,point: Vector2i):
  var game=Rules.new(model.compile().content)
  game.chapter=stage
  return painter.combat_context(game,{"x":point.x-1,"y":point.y},{"x":point.x,"y":point.y})
 editor.select_chapter(1);await process_frame
 var tabs=editor.find_child("CampaignEditorTabs",true,false)
 tabs.current_tab=tabs.get_tab_idx_from_control(editor.find_child("Route",true,false))
 await process_frame
 var survey=editor.find_child("EditorRouteSurvey",true,false)
 survey.select(1);survey.item_selected.emit(1)
 var caption=editor.find_child("EditorRouteSurveyTile",true,false)
 var entry=editor.find_child("EditorRouteNote",true,false)
 assert("same chain" in entry.text and not editor.level().has("route_note"))
 assert(caption.text=="Selected pin · G-10 · Path" and arena_at.call(draft,crossing).environment=="road")
 var toggle=editor.find_child("EditorRouteArena",true,false)
 toggle.button_pressed=true
 assert(editor.level().route_arena and caption.text=="Selected pin · G-10 · Path · River arena")
 var copy=Draft.new()
 assert(copy.decode(draft.encode()).is_empty())
 var river=arena_at.call(copy,crossing)
 assert(river.environment=="river" and river.terrain=="p" and river.has("tollhouse_x"))
 copy.data.chapters[1].level.route_arena="river"
 assert(copy.structural_problem(copy.data)=="Choose whether later war tables reuse the route location’s environment.")
 var chart=editor.find_child("EditorRouteChart",true,false)
 chart.place_pin(Vector2(.265,.64))
 assert(entry.text.is_empty() and not editor.level().has("route_note"))
 entry.text="Count the stones below the ford.";entry.text_changed.emit(entry.text)
 var note_copy=Draft.new()
 assert(note_copy.decode(draft.encode()).is_empty())
 assert(note_copy.move_chapter(1,1)==2 and note_copy.compile().content.chapters[2].route_note==entry.text)
 entry.clear();entry.text_changed.emit(entry.text)
 assert(editor.level().route_note=="" and not draft.compile().content.chapters[1].has("route_note"))
 assert(caption.text=="Selected pin · G-11 · Path · River arena")
 assert(arena_at.call(draft,crossing).environment=="road" and arena_at.call(draft,moved_crossing).environment=="river")
 var abbey=draft.data.chapters[3].level
 abbey.route_position=editor.level().route_position.duplicate()
 abbey.route_arena=true
 assert(arena_at.call(draft,moved_crossing).environment=="abbey")
 abbey.erase("route_arena")
 toggle.button_pressed=false
 assert(not editor.level().has("route_arena"))
 assert(caption.text=="Selected pin · G-11 · Path" and arena_at.call(draft,moved_crossing).environment=="road")
 print("PASS: authored atlas notes transfer with their chapter and replace or remove inherited survey text")
 editor.select_chapter(5);await process_frame
 survey=editor.find_child("EditorRouteSurvey",true,false)
 survey.select(1);survey.item_selected.emit(1)
 toggle=editor.find_child("EditorRouteArena",true,false)
 caption=editor.find_child("EditorRouteSurveyTile",true,false)
 var harbor=Vector2i(17,11)
 var unsigned=draft.compile().content.authoring_signature
 assert(toggle.button_pressed and not editor.level().has("route_arena"))
 assert(caption.text=="Selected pin · R-12 · Plain · Harbor arena" and arena_at.call(draft,harbor).environment=="harbor")
 toggle.button_pressed=false
 assert(editor.level().has("route_arena") and not editor.level().route_arena)
 assert(caption.text=="Selected pin · R-12 · Plain" and arena_at.call(draft,harbor).environment=="road")
 assert(copy.decode(draft.encode()).is_empty() and arena_at.call(copy,harbor).environment=="road")
 toggle.button_pressed=true
 assert(not editor.level().has("route_arena") and draft.compile().content.authoring_signature==unsigned)

func verify_valley_roads_template(app):
 var saved=app.game
 var disk=FileAccess.get_file_as_string(app.save_path)
 controls(app,"Open drafts").pressed.emit();await process_frame
 controls(app,"Copy Hold the Valley Roads").pressed.emit();await process_frame
 var editor=app.campaign_editor
 assert(editor.selected==11 and editor.draft.data.chapters.size()==13 and editor.draft.playtest_problem().is_empty())
 assert(editor.playtest_setup=={"fixed_seed":true,"seed":472019,"pressure":0})
 var draft=editor.draft
 assert(draft.data.recruits[-2].name=="Merrin" and draft.data.recruits[-1].name=="Aster")
 assert(draft.data.settings.permadeath and draft.data.settings.action_saves and draft.data.settings.death_door)
 assert(draft.data.settings.hard_campaign and draft.data.settings.reset_pressure and draft.data.settings.section_restarts)
 assert(draft.data.settings.death_legacies and draft.data.settings.sacrifice_cost)
 var tabs=editor.find_child("CampaignEditorTabs",true,false)
 tabs.current_tab=tabs.get_tab_idx_from_control(editor.find_child("Rules",true,false))
 await process_frame
 var permanent=editor.find_child("EditorRule_permadeath",true,false)
 permanent.button_pressed=false
 assert(not draft.data.settings.permadeath and draft.data.settings.action_saves and draft.data.settings.hard_campaign)
 permanent.button_pressed=true
 var baseline_code=draft.encode()
 var rescue_switch=editor.find_child("EditorRule_death_door",true,false)
 var rescue_window=editor.find_child("EditorRescueWindow",true,false)
 var rule_search=editor.find_child("EditorRuleSearch",true,false)
 var no_matches=editor.find_child("EditorNoMatchingRules",true,false)
 var raid_timing=editor.find_child("EditorRetry_raid_phases",true,false)
 rule_search.text="  RAID phases Advanced  ";rule_search.text_changed.emit(rule_search.text)
 assert(raid_timing.is_visible_in_tree() and not rescue_switch.is_visible_in_tree() and not no_matches.visible)
 rule_search.text="rescue countdown";rule_search.text_changed.emit(rule_search.text)
 assert(rescue_window.is_visible_in_tree() and not raid_timing.is_visible_in_tree())
 rule_search.text="xyzzynotamechanic";rule_search.text_changed.emit(rule_search.text)
 assert(no_matches.visible and not rescue_switch.is_visible_in_tree() and not permanent.is_visible_in_tree())
 rule_search.clear();rule_search.text_changed.emit("")
 assert(not no_matches.visible and permanent.is_visible_in_tree() and raid_timing.is_visible_in_tree() and draft.encode()==baseline_code)
 assert(rescue_window.value==2 and rescue_window.is_visible_in_tree())
 rescue_window.value=4
 assert(draft.compile().content.rescue_window==4)
 rescue_switch.button_pressed=false
 assert(not rescue_window.is_visible_in_tree())
 rescue_switch.button_pressed=true
 assert(rescue_window.value==4)
 rescue_window.value=2
 assert(draft.encode()==baseline_code)
 print("PASS: the campaign editor sets the rescue window and restores the exact stock draft at two phases")
 var knobs={}
 for key in ["attack","hp_penalty","tonics"]:knobs[key]=editor.find_child("EditorSacrifice_"+key,true,false)
 assert(knobs.attack.value==2 and knobs.hp_penalty.value==4 and knobs.tonics.value==1)
 knobs.attack.value=5;knobs.hp_penalty.value=8;knobs.tonics.value=0
 assert(draft.compile().content.sacrifice_tuning=={"attack":5,"hp_penalty":8,"tonics":0})
 var sacrifice=editor.find_child("EditorRule_sacrifice_cost",true,false)
 sacrifice.button_pressed=false
 assert(not knobs.attack.is_visible_in_tree())
 sacrifice.button_pressed=true
 assert(knobs.attack.value==5 and knobs.hp_penalty.value==8 and knobs.tonics.value==0)
 knobs.attack.value=2;knobs.hp_penalty.value=4;knobs.tonics.value=1
 assert(draft.encode()==baseline_code)
 print("PASS: the editor tunes sacrifice effects and restores the original draft when the controls return to default")
 var retry={}
 for key in ["max_hp","pow","tonics","raider_moves","raid_phases"]:retry[key]=editor.find_child("EditorRetry_"+key,true,false)
 assert(retry.max_hp.value==2 and retry.pow.value==1 and retry.tonics.value==1 and retry.raider_moves.value==1 and retry.raid_phases.value==1)
 retry.max_hp.value=4;retry.pow.value=2;retry.tonics.value=0;retry.raider_moves.value=2
 retry.raid_phases.value=0
 assert(draft.compile().content.retry_tuning=={"max_hp":4,"pow":2,"tonics":0,"raider_moves":2,"raid_phases":0})
 var legacy_tuning=draft.data.duplicate(true)
 legacy_tuning.retry_tuning.erase("raid_phases")
 assert(draft.structural_problem(legacy_tuning).is_empty())
 var pressure=editor.find_child("EditorRule_reset_pressure",true,false)
 pressure.button_pressed=false
 assert(not retry.max_hp.is_visible_in_tree())
 pressure.button_pressed=true
 assert(retry.max_hp.value==4 and retry.raider_moves.value==2 and retry.raid_phases.value==0)
 retry.max_hp.value=2;retry.pow.value=1;retry.tonics.value=1;retry.raider_moves.value=1;retry.raid_phases.value=1
 assert(draft.encode()==baseline_code)
 print("PASS: the editor tunes retry stats, supplies, pre-deployment moves and raid timing, and preserves earlier drafts")
 controls(app,"Play chapter").pressed.emit();await finish_presentation(app)
 assert(app.screen=="camp" and app.game.chapter==11 and app.game.rng.seed==472019)
 assert(app.game.capture_tiles()==[Vector2i(21,2),Vector2i(6,9),Vector2i(9,5)])
 var ordinary_path: String=app.campaign_preview.path
 var ordinary_save=FileAccess.get_file_as_string(ordinary_path)
 controls(app,"Return to editor").pressed.emit();await process_frame
 assert(app.screen=="campaign_editor" and app.game==saved and FileAccess.get_file_as_string(app.save_path)==disk)
 await verify_loss_playtest(app,ordinary_path)
 assert(app.game==saved and draft.encode()==baseline_code and FileAccess.get_file_as_string(app.save_path)==disk)
 assert(FileAccess.get_file_as_string(ordinary_path)==ordinary_save)
 controls(app,"Open drafts").pressed.emit();await process_frame
 controls(app,"Copy Signals in the Valley").pressed.emit();await process_frame
 editor=app.campaign_editor
 assert(editor.selected==11 and editor.draft.data.chapters.size()==13 and editor.draft.playtest_problem().is_empty())
 assert(editor.playtest_setup=={"fixed_seed":true,"seed":472019,"pressure":0})
 var settings=editor.draft.compile()
 var signals=Rules.new(settings.content)
 Draft.prepare_playtest(signals,settings.settings,11,472019,0)
 signals.start_battle()
 assert(signals.capture_tiles()==[Vector2i(21,2),Vector2i(6,9),Vector2i(9,5)])
 assert(signals.info().hold_enemy_phase and signals.info().phase_scenes[-1].on_defense)
 assert(signals.enemy_waves.map(func(wave):return wave.unit.name)==["Abbey reserve","Capital relief","Abbey battlemage"])
 assert(app.game==saved and FileAccess.get_file_as_string(app.save_path)==disk)
 var permanent_document=editor.draft.encode()
 controls(app,"Open drafts").pressed.emit();await process_frame
 var signals_permadeath=editor.find_child("EditorSignalsPermadeath",true,false)
 assert(signals_permadeath.button_pressed)
 signals_permadeath.button_pressed=false
 assert(editor.draft.encode()==permanent_document)
 controls(app,"Copy Signals in the Valley").pressed.emit();await process_frame
 assert(editor.selected==11 and editor.draft.data.title.ends_with("Permadeath off"))
 assert(editor.playtest_setup=={"fixed_seed":true,"seed":472019,"pressure":0})
 var returning=editor.draft.data.settings
 for key in ["permadeath","action_saves","section_restarts","death_legacies"]:assert(not returning[key])
 for key in ["hard_campaign","reset_pressure","death_door","sacrifice_cost"]:assert(returning[key])
 controls(app,"Play chapter").pressed.emit();await finish_presentation(app)
 assert(app.screen=="camp" and app.game.chapter==11 and not app.game.permadeath)
 controls(app,"Return to editor").pressed.emit();await process_frame
 assert(app.screen=="campaign_editor" and app.game==saved and FileAccess.get_file_as_string(app.save_path)==disk)

func verify_loss_playtest(app,ordinary_path: String):
 var editor=app.campaign_editor
 var tabs=editor.find_child("CampaignEditorTabs",true,false)
 var rules=editor.find_child("Rules",true,false)
 var rules_tab=tabs.get_tab_idx_from_control(rules)
 tabs.current_tab=rules_tab
 var play=editor.find_child("EditorPlayAfterLosses",true,false)
 var permanent=editor.find_child("EditorRule_permadeath",true,false)
 permanent.button_pressed=false;assert(play.disabled)
 permanent.button_pressed=true;assert(not play.disabled)
 await process_frame
 rules.ensure_control_visible(play)
 await process_frame
 play.pressed.emit();await process_frame
 var dialog=editor.get_node("EditorLossPlaytest")
 dialog.confirmed.emit()
 assert(dialog.visible and not dialog.find_child("EditorLossPlaytestStatus",true,false).text.is_empty())
 assert(dialog.find_child("EditorTestFallen_lyra",true,false)==null)
 var relief=editor.draft.data.recruits[-2].id
 var replacement=editor.draft.data.recruits[-1].id
 assert(dialog.find_child("EditorTestFallen_"+relief,true,false)==null)
 assert(dialog.find_child("EditorTestFallen_"+replacement,true,false)==null)
 for id in ["oren","sera"]:dialog.find_child("EditorTestFallen_"+id,true,false).button_pressed=true
 var selected_scroll=rules.scroll_vertical
 dialog.confirmed.emit();await finish_presentation(app)
 assert(app.screen=="camp" and app.game.chapter==11 and app.game.rng.seed==472019)
 assert(app.game.lost_ids()==["oren","sera"] and app.game.trials.losses=={"oren":10,"sera":10})
 assert(app.game.trials.credits==2 and replacement in app.game.trials.volunteers)
 assert(app.game.available().any(func(unit):return unit.id==replacement) and "oren" not in app.game.deployed and "sera" not in app.game.deployed)
 var loss_path: String=app.campaign_preview.path
 assert(loss_path!=ordinary_path and FileAccess.file_exists(loss_path))
 app.game.rng.randi();app.persist_campaign("camp")
 var recorded_rng=app.game.rng.state
 controls(app,"Return to editor").pressed.emit()
 for frame in 4:await process_frame
 editor=app.campaign_editor
 assert(editor.active_tab==rules_tab)
 assert(editor.find_child("Rules",true,false).scroll_vertical==selected_scroll)
 play=editor.find_child("EditorPlayAfterLosses",true,false)
 assert(play.has_focus())
 play.pressed.emit();await process_frame
 dialog=editor.get_node("EditorLossPlaytest")
 for id in ["sera","oren"]:dialog.find_child("EditorTestFallen_"+id,true,false).button_pressed=true
 dialog.custom_action.emit("resume");await finish_presentation(app)
 assert(app.screen=="camp" and app.game.rng.state==recorded_rng and app.campaign_preview.path==loss_path)
 controls(app,"Return to editor").pressed.emit()
 for frame in 4:await process_frame
 print("PASS: editor casualty setup records prior permanent losses and Aster’s arrival, resumes its own save, and restores focus and scroll")

func verify_recruit_arrival_search(editor):
 var before=editor.draft.encode()
 var dirty=editor.dirty
 var chapter=editor.selected
 editor.book.current_tab=editor.book.get_tab_idx_from_control(editor.find_child("Company",true,false))
 await process_frame
 editor.find_child("EditorFindRecruitArrivals",true,false).pressed.emit()
 var dialog=editor.get_node("EditorRecruitArrivalSearch")
 var search=dialog.find_child("EditorRecruitArrivalQuery",true,false)
 var results=dialog.find_child("EditorRecruitArrivalMatches",true,false)
 assert(search.has_focus())
 search.text_changed.emit("  linnet  ")
 assert(results.item_count==2)
 assert(results.get_item_text(0)=="20 · Linnet · Talk with Meret")
 assert(results.get_item_text(1)=="22 · Linnet · Chapter arrival")
 search.text_changed.emit("pale weir meret warden")
 assert(results.item_count==1 and results.get_item_text(0).begins_with("20 · Linnet"))
 search.text_changed.emit("legacy faye")
 assert(results.item_count==1 and results.get_item_text(0)=="Faye · After 1 permanent loss")
 search.text_changed.emit("99")
 assert(results.item_count==0 and dialog.get_ok_button().disabled)
 search.text_changed.emit("20")
 assert(results.item_count==1 and results.get_item_text(0).begins_with("20 · Linnet"))
 search.text_submitted.emit("20")
 await process_frame;await process_frame
 assert(not editor.has_node("EditorRecruitArrivalSearch"))
 var pick=editor.find_child("EditorRecruit",true,false) as OptionButton
 assert(pick.has_focus() and pick.get_item_metadata(pick.selected)=="recruit_linnet")
 assert(editor.selected==chapter and editor.draft.encode()==before and editor.dirty==dirty)
 print("PASS: recruit arrival search distinguishes earlier field talks, scheduled joins and legacy arrivals, and opens the person’s dossier without editing the campaign")

func verify_earlier_events_playtest(app):
 var editor=app.campaign_editor
 editor.draft.load_roads_between_template()
 verify_drawbridge_preview(editor)
 await verify_buried_cache_controls(editor)
 var index=editor.draft.index_for("chapter_12")
 editor.select_chapter(index)
 await verify_recruit_arrival_search(editor)
 var tabs=editor.find_child("CampaignEditorTabs",true,false)
 tabs.current_tab=tabs.get_tab_idx_from_control(editor.find_child("Story",true,false))
 await process_frame
 var layout=editor.draft.encode()
 var original=app.game
 var disk=FileAccess.get_file_as_string(app.save_path)
 var slots=[]
 for event in ["@ally_talk_ash_stair","@exchange_commander_rhea","night_larder"]:
  var slot=editor.draft.data.chapters[index].outcomes.find_custom(func(beat):return beat.event==event)
  assert(slot>=0);slots.append(slot)
 var chooser=await earlier_event_dialog(app)
 for slot in slots:
  var check=chooser.find_child("EditorEarlierEvent%d"%slot,true,false) as CheckButton
  assert(check!=null and not check.button_pressed)
  check.button_pressed=true
 chooser.confirmed.emit();await process_frame;await finish_presentation(app)
 assert(app.screen=="camp" and app.game.chapter==index)
 var approaches=app.game.forward_approaches(app.game.info(),app.game.story_seen)
 assert(approaches.map(func(approach):return approach.name)==["Bakehouse stair","Ash stair"])
 assert(app.game.terrain(Vector2i(25,17))=="=")
 var combined_path: String=app.campaign_preview.path
 assert(FileAccess.file_exists(combined_path))
 app.game.rng.randi();app.persist_campaign("camp")
 var recorded_rng=app.game.rng.state
 controls(app,"Return to editor").pressed.emit()
 for frame in 4:await process_frame
 assert(app.campaign_editor.find_child("EditorStoryLinks",true,false).has_focus())
 chooser=await earlier_event_dialog(app)
 for slot in slots:
  var check=chooser.find_child("EditorEarlierEvent%d"%slot,true,false)
  assert(check.button_pressed,"The editor restores all three completed events on return")
  check.button_pressed=slot==slots[0]
 chooser.confirmed.emit();await process_frame;await finish_presentation(app)
 assert(app.screen=="camp" and app.campaign_preview.path!=combined_path)
 approaches=app.game.forward_approaches(app.game.info(),app.game.story_seen)
 assert(approaches.size()==1 and approaches[0].name=="Ash stair" and app.game.terrain(Vector2i(25,17))=="~")
 controls(app,"Return to editor").pressed.emit()
 for frame in 4:await process_frame
 chooser=await earlier_event_dialog(app)
 slots.reverse()
 for slot in slots:chooser.find_child("EditorEarlierEvent%d"%slot,true,false).button_pressed=true
 chooser.custom_action.emit("resume");await process_frame;await finish_presentation(app)
 assert(app.screen=="camp" and app.campaign_preview.path==combined_path and app.game.rng.state==recorded_rng)
 assert(app.game.forward_approaches(app.game.info(),app.game.story_seen).size()==2)
 assert(app.game.terrain(Vector2i(25,17))=="=")
 controls(app,"Return to editor").pressed.emit()
 for frame in 4:await process_frame
 assert(app.screen=="campaign_editor" and app.game==original and app.campaign_editor.draft.encode()==layout)
 assert(FileAccess.get_file_as_string(app.save_path)==disk)
 print("PASS: the editor rehearses two forward approaches and a bridge together, isolates other combinations, and resumes the exact test without changing the draft or campaign")

func earlier_event_dialog(app) -> ConfirmationDialog:
 var editor=app.campaign_editor
 editor.find_child("EditorStoryLinks",true,false).pressed.emit();await process_frame
 editor.find_child("EditorTestEarlierEvents",true,false).pressed.emit();await process_frame
 return editor.get_node("EditorEarlierEventsPlaytest")

func verify_earlier_events_with_losses(app):
 var editor=app.campaign_editor
 var index=editor.draft.index_for("chapter_12")
 editor.draft.data.settings.permadeath=true
 editor.draft.data.settings.death_legacies=true
 var authored=editor.draft.encode()
 var slot=editor.draft.data.chapters[index].outcomes.find_custom(func(beat):return beat.event=="@ally_talk_ash_stair")
 var original=app.game
 var disk=FileAccess.get_file_as_string(app.save_path)
 var size_before=root.size;var scale_before=root.content_scale_size
 root.size=Vector2i(1152,720);root.content_scale_size=root.size
 await process_frame
 var chooser=await earlier_event_dialog(app)
 var tabs=chooser.find_child("EditorRehearsalHistoryTabs",true,false)
 assert(tabs.get_tab_count()==2 and chooser.find_child("EditorHistoryFallen_lyra",true,false)==null)
 for check in chooser.find_children("EditorEarlierEvent*","CheckButton",true,false):
  check.button_pressed=check.name=="EditorEarlierEvent%d"%slot
 assert(tabs.get_tab_title(0)=="Earlier events (1)")
 assert(tabs.get_global_rect().end.y<=chooser.get_ok_button().get_global_rect().position.y)
 tabs.current_tab=1
 for id in ["rhea","elian"]:chooser.find_child("EditorHistoryFallen_"+id,true,false).button_pressed=true
 assert(tabs.get_tab_title(1)=="Fallen allies (2)")
 chooser.confirmed.emit();await process_frame;await finish_presentation(app)
 assert(app.screen=="camp" and app.game.chapter==index)
 assert(app.game.lost_ids().size()==2 and app.game.trials.losses=={"rhea":index-1,"elian":index-1})
 assert(app.game.trials.credits==2 and app.game.deployed.all(func(id):return id not in ["rhea","elian"]))
 var opening=app.StorySurvivors.resolve(app.chapter_dialogue(index,"opening"),app.game.lost_ids())
 assert(opening.any(func(line):return line.speaker=="lyra" and "ash stair opens below" in line.text))
 var routes=app.game.forward_approaches(app.game.info(),app.game.story_seen)
 assert(routes.size()==1 and routes[0].name=="Ash stair" and app.game.valid_save(app.game.save_data("camp")))
 var history_path: String=app.campaign_preview.path
 assert(FileAccess.file_exists(history_path))
 app.game.rng.randi();app.persist_campaign("camp")
 var recorded_rng=app.game.rng.state
 controls(app,"Return to editor").pressed.emit()
 for frame in 4:await process_frame
 root.size=Vector2i(720,640);root.content_scale_size=root.size
 await process_frame
 chooser=await earlier_event_dialog(app)
 tabs=chooser.find_child("EditorRehearsalHistoryTabs",true,false)
 assert(tabs.get_global_rect().end.y<=chooser.get_ok_button().get_global_rect().position.y)
 assert(chooser.find_child("EditorEarlierEvent%d"%slot,true,false).button_pressed)
 assert(tabs.get_tab_title(1)=="Fallen allies (2)")
 chooser.find_child("EditorHistoryFallen_rhea",true,false).button_pressed=false
 chooser.canceled.emit();await process_frame
 app.campaign_editor.get_node("EditorLinkedChapters").canceled.emit();await process_frame
 chooser=await earlier_event_dialog(app)
 for id in ["rhea","elian"]:
  var check=chooser.find_child("EditorHistoryFallen_"+id,true,false)
  assert(check.button_pressed,"Going back keeps the last launched test choices")
  check.button_pressed=false
 chooser.confirmed.emit();await process_frame;await finish_presentation(app)
 assert(app.screen=="camp" and app.campaign_preview.path!=history_path and app.game.lost_ids().is_empty())
 controls(app,"Return to editor").pressed.emit()
 for frame in 4:await process_frame
 chooser=await earlier_event_dialog(app)
 for id in ["elian","rhea"]:chooser.find_child("EditorHistoryFallen_"+id,true,false).button_pressed=true
 chooser.find_child("EditorEarlierEvent%d"%slot,true,false).button_pressed=true
 chooser.custom_action.emit("resume");await process_frame;await finish_presentation(app)
 assert(app.screen=="camp" and app.campaign_preview.path==history_path and app.game.rng.state==recorded_rng)
 assert(app.game.lost_ids().size()==2 and app.game.trials.credits==2 and app.game.story_seen.has(routes[0].token))
 controls(app,"Return to editor").pressed.emit()
 for frame in 4:await process_frame
 root.size=size_before;root.content_scale_size=scale_before
 assert(app.screen=="campaign_editor" and app.game==original and app.campaign_editor.draft.encode()==authored)
 assert(FileAccess.get_file_as_string(app.save_path)==disk)
 editor=app.campaign_editor
 var edition=editor.library.playtest_state(editor.playtest_setup,editor.chapter().key,editor.rehearsal_state)
 var shared=editor.draft.encode(edition)
 var incoming=Draft.new()
 var decode_issue=incoming.decode(shared)
 assert(decode_issue.is_empty(),decode_issue)
 assert(canonical(incoming.data)==canonical(editor.draft.data))
 var from_file=editor.library.editor_state({"editor":incoming.transferred_editor_state})
 assert(from_file.rehearsal.losses.has("rhea") and from_file.rehearsal.losses.has("elian"))
 assert(from_file.rehearsal.events.size()==1 and from_file.rehearsal.events[0][1]=="@ally_talk_ash_stair")
 var local=editor.library.get_script().new()
 local.path=app.campaign_playtest_directory.path_join("earlier-event-drafts.json")
 var key=local.save("",editor.draft.data,editor.playtest_setup,editor.chapter().key,editor.rehearsal_state)
 assert(not key.is_empty() and local.editor_state(local.list_drafts()[0]).rehearsal==from_file.rehearsal)
 assert(local.remove(key))
 print("PASS: the same Sun Engine rehearsal carries an earlier event and both casualties, uses survivor dialogue, and restores the exact independent save")

func verify_arena_previews(app):
 var draft=app.campaign_editor.draft
 var recorded=draft.encode()
 var saved=canonical(app.game.save_data("camp"))
 var disk=FileAccess.get_file_as_string(app.save_path)
 var original_size=root.size
 var original_scale=root.content_scale_size
 for dimensions in [Vector2i(720,640),Vector2i(1440,900)]:
  root.size=dimensions
  root.content_scale_size=dimensions
  var editor=app.campaign_editor
  var tabs=editor.find_child("CampaignEditorTabs",true,false)
  var battle=editor.find_child("Battle",true,false)
  tabs.current_tab=tabs.get_tab_idx_from_control(battle)
  editor.grid.cursor=Vector2i(12,8)
  await process_frame;await process_frame
  battle.scroll_vertical=48
  await process_frame
  var previous_scroll=battle.scroll_vertical
  controls(app,"Preview arena").pressed.emit()
  await process_frame;await process_frame
  assert(app.screen=="arena_preview" and app.stage.visible and not app.world.visible)
  assert(app.stage.has_node("ArenaPreviewCamera") and app.stage.has_node("KingsroadCargoHoist"))
  assert(app.stage.get_meta("terrain")=="=")
  assert(app.stage.get_meta("environment")=="road" and app.field_audio.requested_theme=="road")
  assert(app.ui.get_node("CombatCaption").text=="Road · Bridge · M-9")
  var return_button=controls(app,"Return to editor [Esc]")
  assert(root.get_visible_rect().encloses(return_button.get_global_rect()) and return_button.has_focus())
  if dimensions.x==720:
   var escape=InputEventKey.new();escape.keycode=KEY_ESCAPE;escape.pressed=true
   app._unhandled_input(escape)
  else:return_button.pressed.emit()
  for frame in 4:await process_frame
  assert(app.screen=="campaign_editor" and app.campaign_editor.draft==draft and not app.stage.visible)
  assert(app.campaign_editor.selected==11 and app.campaign_editor.grid.cursor==Vector2i(12,8))
  assert(app.campaign_editor.find_child("Battle",true,false).scroll_vertical==previous_scroll)
  assert(app.campaign_editor.find_child("EditorPreviewArena",true,false).has_focus())
  assert(canonical(app.game.save_data("camp"))==saved and draft.encode()==recorded and FileAccess.get_file_as_string(app.save_path)==disk)
 root.size=Vector2i(720,640)
 root.content_scale_size=Vector2i(720,640)
 var editor=app.campaign_editor
 var chapters=editor.find_child("EditorChapter",true,false)
 chapters.select(4);chapters.item_selected.emit(4)
 var tabs=editor.find_child("CampaignEditorTabs",true,false)
 var route=editor.find_child("Route",true,false)
 tabs.current_tab=tabs.get_tab_idx_from_control(route)
 await process_frame
 var table=editor.find_child("EditorRouteSurvey",true,false)
 var preview=editor.find_child("EditorPreviewRouteArena",true,false)
 assert(not preview.visible)
 table.select(1);table.item_selected.emit(1)
 await process_frame;await process_frame
 route.ensure_control_visible(preview)
 await process_frame
 var route_scroll=route.scroll_vertical
 assert(preview.visible and route_scroll>0 and route.get_global_rect().encloses(preview.get_global_rect()))
 preview.pressed.emit();await process_frame
 assert(app.screen=="arena_preview" and app.stage.has_node("KingsroadCargoHoist"))
 assert(app.ui.get_node("CombatCaption").text=="Road · Bridge · M-9")
 controls(app,"Return to editor [Esc]").pressed.emit()
 for frame in 4:await process_frame
 editor=app.campaign_editor
 assert(app.screen=="campaign_editor" and editor.selected==4 and editor.draft==draft)
 assert(editor.find_child("EditorRouteSurvey",true,false).selected==1)
 assert(editor.survey_chapter==draft.data.chapters[11].key)
 assert(editor.find_child("Route",true,false).scroll_vertical==route_scroll)
 assert(editor.find_child("EditorPreviewRouteArena",true,false).has_focus())
 assert(canonical(app.game.save_data("camp"))==saved and draft.encode()==recorded and FileAccess.get_file_as_string(app.save_path)==disk)
 root.size=original_size
 root.content_scale_size=original_scale
 await process_frame

func verify_standards_through_enemy_phase(app):
 var ordinary=app.game
 var disk=FileAccess.get_file_as_string(app.save_path)
 controls(app,"New draft").pressed.emit();await process_frame
 var editor=app.campaign_editor
 var tabs=editor.find_child("CampaignEditorTabs",true,false)
 tabs.current_tab=tabs.get_tab_idx_from_control(editor.find_child("Battle",true,false))
 var draft=editor.draft
 var level=editor.level()
 level.map=["......","......","......","......","......"]
 level.deployment_positions=[[1,3],[1,4],[0,3]]
 level.objective_position=[2,3]
 level.extra_standards=[[2,4]]
 level.enemies=[{"job":"Knight","position":[5,0],"ai":"guard","name":"Watchman"},
  {"job":"Warden","position":[5,4],"ai":"guard","name":"Reserve medic","arrival_turn":3}]
 draft.data.opening_company=["lyra","oren","sera"]
 draft.data.settings.action_saves=true
 draft.data.settings.reset_pressure=true
 editor.rebuild()
 await process_frame
 var hold=editor.find_child("EditorHoldStandard",true,false)
 assert(hold.visible and not hold.button_pressed)
 hold.button_pressed=true
 assert(level.hold_enemy_phase and draft.playtest_problem().is_empty(),draft.playtest_problem())
 tabs=editor.find_child("CampaignEditorTabs",true,false)
 tabs.current_tab=tabs.get_tab_idx_from_control(editor.find_child("Encounters",true,false))
 await process_frame
 assert(editor.find_child("EditorEncounterDefenseArrival",true,false).disabled)
 var encounters=editor.find_child("EditorEncounter",true,false)
 encounters.select(1);encounters.item_selected.emit(1)
 await process_frame
 encounters=editor.find_child("EditorEncounter",true,false)
 editor.find_child("EditorEncounterDefenseArrival",true,false).button_pressed=true
 assert(encounters.get_item_text(1).ends_with(" · Counterattack"))
 assert(not editor.find_child("EditorEncounterArrivalTurn",true,false).editable)
 assert(editor.find_child("EditorEncounterArrivalPhase",true,false).disabled)
 assert(level.enemies[1].arrive_on_defense and level.enemies[1].arrival_turn==3)
 var preview_before=draft.encode()
 for on_defense in [true,false]:
  editor.find_child("EditorEncounterDefenseArrival",true,false).button_pressed=on_defense
  controls(app,"Preview deployment").pressed.emit();await process_frame
  var preview=editor.find_child("EditorDeploymentPreview",true,false)
  var list=preview.find_child("EditorDeploymentList",true,false)
  var timing="Reserve medic · Arrives on defense" if on_defense else "Reserve medic · Turn 3 player"
  assert(list.find_children("*","Label",true,false).any(func(label):return label.text==timing))
  preview.find_child("EditorDeploymentPressure",true,false).value=2;await process_frame
  var changes=preview.find_child("EditorDeploymentPlacement_enemy_1",true,false).text
  assert(changes.get_slice(" · ",0)=="Tile 5, 4")
  assert(" → " in changes.get_slice(" · ",1) and " → " in changes.get_slice(" · ",2))
  assert(preview.find_child("EditorDeploymentStats_enemy_1",true,false).text.ends_with("Tonics 2 → 0"))
  assert(editor.playtest_setup.pressure==0 and FileAccess.get_file_as_string(app.save_path)==disk)
  preview.confirmed.emit();await process_frame
 editor.find_child("EditorEncounterDefenseArrival",true,false).button_pressed=true
 assert(draft.encode()==preview_before)
 tabs.current_tab=tabs.get_tab_idx_from_control(editor.find_child("Story",true,false))
 await process_frame
 controls(app,"Add phase scene").pressed.emit();await process_frame
 var announce_defense="The garrison is coming for the standards."
 var phase_lines=editor.find_child("EditorPhaseSceneLines",true,false)
 phase_lines.text="narrator | "+announce_defense;phase_lines.text_changed.emit()
 editor.find_child("EditorPhaseSceneDefense",true,false).button_pressed=true
 assert(editor.find_child("EditorPhaseScene",true,false).get_item_text(0)=="Defense begins")
 assert(not editor.find_child("EditorPhaseSceneTurn",true,false).editable)
 assert(editor.find_child("EditorPhaseScenePhase",true,false).disabled)
 var countermarch=editor.find_child("EditorPhaseSceneCountermarch",true,false)
 countermarch.button_pressed=true
 assert(not editor.find_child("EditorPhaseSceneDefense",true,false).button_pressed)
 assert(editor.find_child("EditorPhaseScene",true,false).get_item_text(0)=="Enemy retakes the standard")
 var counter_draft=Draft.new()
 assert(not counter_draft.decode(draft.encode()).is_empty())
 var initial_strategy=level.enemies[0].ai
 level.enemies[0].ai="retake"
 assert(counter_draft.decode(draft.encode()).is_empty())
 assert(counter_draft.compile().content.chapters[0].enemies[0].ai=="retake")
 assert(counter_draft.compile().content.chapters[0].phase_scenes[0].on_countermarch)
 level.enemies[0].ai=initial_strategy
 editor.find_child("EditorPhaseSceneDefense",true,false).button_pressed=true
 assert(not countermarch.button_pressed)
 var decoded=Draft.new()
 assert(decoded.decode(draft.encode()).is_empty() and decoded.compile().content.chapters[0].hold_enemy_phase)
 assert(decoded.data.chapters[0].level.enemies[1].arrive_on_defense)
 assert(decoded.data.chapters[0].phase_scenes[0].on_defense)
 var fallback_content=decoded.compile().content
 fallback_content.chapters[0].hold_enemy_phase=false
 var timed=Rules.new(fallback_content)
 timed.start_battle()
 assert(timed.enemy_waves.size()==1 and timed.enemy_waves[0].turn==3 and not timed.enemy_waves[0].has("arrive_on_defense"))
 timed.begin_enemy_phase();timed.next_player_turn()
 assert(timed.enemy_waves.size()==1)
 timed.begin_enemy_phase();timed.next_player_turn()
 assert(timed.enemy_waves.is_empty() and timed.at(Vector2i(5,4)).id=="enemy_1")
 decoded.data.chapters[0].level.hold_enemy_phase="yes"
 assert(decoded.structural_problem(decoded.data)=="Choose whether standards must be held through an enemy phase.")
 controls(app,"Play chapter").pressed.emit();await finish_presentation(app)
 controls(app,"Deploy company  >").pressed.emit();await finish_presentation(app)
 assert(app.objective_text()=="Hold all 2 standards through an enemy phase")
 assert(app.game.enemy_waves.size()==1 and app.game.enemy_waves[0].arrive_on_defense)
 var waiting=Rules.new(app.game.content)
 assert(waiting.import_code(app.game.export_code("battle"))=="battle")
 waiting.begin_enemy_phase();waiting.next_player_turn()
 assert(waiting.standard_hold_turn==0 and waiting.enemy_waves.size()==1 and waiting.at(Vector2i(5,4))==null)
 assert(waiting.pending_phase_scenes().is_empty())
 var tampered=waiting.save_data("battle").duplicate(true)
 tampered.enemy_waves[0].arrive_on_defense=false
 assert(not waiting.valid_save(tampered))
 for y in [3,4]:
  await app.click_tile(Vector2i(1,y));await app.click_tile(Vector2i(2,y))
  app.wait_action();await finish_presentation(app)
 assert(app.screen=="battle" and app.game.result().is_empty())
 assert(app.objective_label.text=="2/2 held · Hold through enemy phase")
 var armed=Rules.new(app.game.content)
 assert(armed.import_code(app.game.export_code("battle"))=="battle")
 armed.begin_enemy_phase()
 assert(armed.standard_hold_turn==1 and armed.result().is_empty())
 assert(armed.enemy_waves.is_empty() and armed.at(Vector2i(5,4)).id=="enemy_1")
 var first_scene=armed.pending_phase_scenes()
 assert(first_scene.size()==1 and first_scene[0].lines[0].text==announce_defense)
 var defense_token=armed.phase_scene_token(first_scene[0])
 var during_enemy=armed.export_code("battle")
 var broken=Rules.new(armed.content)
 assert(broken.import_code(during_enemy)=="battle" and canonical(broken.save_data("battle"))==canonical(armed.save_data("battle")))
 var invalid=armed.save_data("battle")
 invalid.standard_hold_turn=2
 assert(not broken.valid_save(invalid))
 broken.at(Vector2i(2,4)).hp=0
 broken.story_seen.append(defense_token)
 broken.next_player_turn()
 assert(broken.standard_hold_turn==0 and broken.result().is_empty())
 var replacement=broken.at(Vector2i(0,3))
 assert(broken.move_unit(replacement,Vector2i(2,4)) and broken.result().is_empty())
 broken.begin_enemy_phase()
 assert(broken.pending_phase_scenes().is_empty())
 broken.next_player_turn()
 assert(broken.standard_hold_turn==2 and broken.result()=="victory")
 var displayed=[0]
 var watch=func():
  if app.screen=="dialogue" and app.dialogue_label.text==announce_defense:displayed[0]+=1
 process_frame.connect(watch)
 controls(app,"End player phase").pressed.emit();await finish_presentation(app)
 process_frame.disconnect(watch)
 assert(displayed[0]>0 and app.game.story_seen.count(defense_token)==1)
 assert(app.screen=="result" and app.game.result()=="victory" and app.game.turn==2)
 assert(app.game.units.filter(func(unit):return unit.id=="enemy_1").size()==1)
 assert(app.ui.find_children("*","Label",true,false).any(func(label):return label.text.begins_with("1 turn  ·  ")))
 var complete=canonical(app.game.save_data("battle"))
 var resumed=Rules.new(app.game.content)
 assert(resumed.import_code(app.game.export_code("battle"))=="battle" and resumed.result()=="victory")
 assert(armed.save_game(app.campaign_save_path(),"battle"))
 app.load_campaign();await finish_presentation(app)
 assert(app.screen=="result" and canonical(app.game.save_data("battle"))==complete)
 armed.story_seen.append(defense_token)
 assert(armed.save_game(app.campaign_save_path(),"battle"))
 displayed[0]=0
 process_frame.connect(watch)
 app.load_campaign();await finish_presentation(app)
 process_frame.disconnect(watch)
 assert(displayed[0]==0 and canonical(app.game.save_data("battle"))==complete)
 controls(app,"Return to editor").pressed.emit();await process_frame
 assert(app.screen=="campaign_editor" and app.game==ordinary and FileAccess.get_file_as_string(app.save_path)==disk)

func verify_dialogue_preview(app,field: String,panel: String,speaker: String,words: String,kind: String,finish_line=false,location_art: Texture2D=null):
 var editor=app.campaign_editor
 var original_ui=app.ui
 var document=editor.draft.encode()
 var was_dirty=editor.draft.dirty
 var battle=app.game.save_data("battle")
 var disk=FileAccess.get_file_as_string(app.save_path)
 var scroll=editor.find_child(panel,true,false)
 var button=editor.find_child(field+"Preview",true,false)
 assert(not button.disabled)
 button.grab_focus();await process_frame
 var position=scroll.scroll_vertical
 button.pressed.emit();await process_frame
 assert(app.screen=="dialogue" and app.ui.name=="EditorDialoguePreview" and not original_ui.visible)
 assert(app.ui.get_node("DialogueBackdrop").context_id==kind+"_"+str(editor.selected))
 if location_art!=null:assert(app.ui.get_node("DialogueBackdrop").artwork==location_art)
 elif editor.level().presentation=="valley_table":
  assert(app.ui.get_node("DialogueBackdrop").artwork==Backdrop.VALLEY_ATLAS)
 assert(app.dialogue_name.text==speaker and app.dialogue_label.text==words)
 assert(app.dialogue_stage.skip_button.text=="Return to editor")
 if finish_line:
  var old_size=root.size;var old_scale=root.content_scale_size
  root.size=Vector2i(720,640);root.content_scale_size=Vector2i(720,640)
  await process_frame;await process_frame
  var viewport=app.get_viewport().get_visible_rect()
  for command in [app.dialogue_stage.next_button,app.dialogue_stage.skip_button,app.dialogue_stage.history_button]:
   assert(viewport.encloses(command.get_global_rect()))
  app.advance_dialogue();await process_frame
  if app.screen=="dialogue":
   app.show_dialogue_history()
   assert(app.dialogue_stage.history!=null)
   app.dialogue_stage.close_history()
   app.advance_dialogue()
  root.size=old_size;root.content_scale_size=old_scale
 else:
  var esc=InputEventKey.new();esc.keycode=KEY_ESCAPE;esc.pressed=true
  app._input(esc)
 await process_frame
 assert(app.screen=="campaign_editor" and app.ui==original_ui and original_ui.visible)
 assert(app.campaign_editor==editor and button.has_focus() and scroll.scroll_vertical==position)
 assert(editor.draft.encode()==document and editor.draft.dirty==was_dirty)
 assert(app.game.save_data("battle")==battle and FileAccess.get_file_as_string(app.save_path)==disk)

func verify_dialogue_loss_preview(app,field: String,falling: Array,expected: String):
 var editor=app.campaign_editor
 var draft=editor.draft.encode();var was_dirty=editor.draft.dirty
 var state=app.game.save_data("battle")
 var disk=FileAccess.get_file_as_string(app.save_path)
 var opener=editor.find_child(field+"LossPreview",true,false)
 assert(not opener.disabled)
 opener.pressed.emit();await process_frame
 var dialog=editor.get_node("EditorDialogueLossPreview")
 dialog.confirmed.emit()
 var status=dialog.find_child("EditorDialogueLossStatus",true,false)
 assert(status.text=="Choose at least one recruit.")
 for recruit in falling:
  var casualty=dialog.find_child("EditorDialogueFallen_"+recruit,true,false)
  casualty.button_pressed=true
 dialog.confirmed.emit();await process_frame
 if expected.is_empty():
  assert(dialog.visible and status.text=="This scene has no surviving dialogue.")
  dialog.canceled.emit();await process_frame
 else:
  assert(app.screen=="dialogue" and app.dialogue_label.text==expected)
  app.dialogue_stage.skip_button.pressed.emit();await process_frame
  assert(opener.has_focus())
 assert(app.screen=="campaign_editor" and app.campaign_editor==editor)
 assert(editor.draft.encode()==draft and editor.draft.dirty==was_dirty)
 assert(app.game.save_data("battle")==state and FileAccess.get_file_as_string(app.save_path)==disk)

func verify_starting_sight(app):
 var original_draft=app.campaign_draft
 var tome=Draft.new();tome.load_storybook_template()
 app.campaign_draft=tome
 app.show_campaign_editor("title")
 await process_frame
 var editor=app.campaign_editor
 var preview=editor.find_child("EditorStartingSight",true,false)
 var base_sight=editor.find_child("EditorBaseSight",true,false)
 var play_state=app.game.save_data("battle").duplicate(true)
 var authored=tome.encode();var dirty=tome.dirty
 assert(preview.visible and not preview.disabled and editor.grid.starting_sight.is_empty())
 preview.button_pressed=true
 var edition=tome.compile(false)
 var playtest=Draft.Rules.new(edition.content)
 Draft.prepare_playtest(playtest,edition.settings,0,0,0)
 playtest.start_battle()
 assert(editor.grid.starting_sight==playtest.Fog.sight(playtest))
 assert(not editor.grid.starting_sight.has(Vector2i(19,6)))
 assert(tome.encode()==authored and tome.dirty==dirty)
 var ordinary=editor.grid.starting_sight.duplicate()
 var enemy_preview=editor.find_child("EditorEnemySight",true,false)
 enemy_preview.button_pressed=true
 assert(not preview.button_pressed and editor.grid.starting_sight.is_empty())
 assert(editor.grid.enemy_sight==playtest.Fog.enemy_sight(playtest))
 assert(tome.encode()==authored and app.game.save_data("battle")==play_state)
 preview.button_pressed=true
 assert(not enemy_preview.button_pressed and editor.grid.enemy_sight.is_empty())
 assert(editor.grid.starting_sight==ordinary)
 assert(base_sight.visible and base_sight.value==3)
 base_sight.value=6
 assert(editor.grid.starting_sight.size()>ordinary.size())
 var copy=Draft.new()
 assert(copy.decode(tome.encode()).is_empty())
 var long_sight=copy.compile(false)
 var resumed=Draft.Rules.new(long_sight.content)
 Draft.prepare_playtest(resumed,long_sight.settings,0,0,0)
 resumed.start_battle()
 assert(editor.grid.starting_sight==resumed.Fog.sight(resumed))
 base_sight.value=2
 assert(editor.grid.starting_sight.size()<ordinary.size())
 base_sight.value=3
 assert(not editor.level().has("fog_range") and tome.encode()==authored)
 assert(editor.grid.starting_sight==ordinary)
 var previous_sight=editor.grid.starting_sight.duplicate()
 editor.level().deployment_positions[0]=[8,7]
 editor.changed()
 assert(not editor.grid.starting_sight.is_empty() and editor.grid.starting_sight!=previous_sight)
 preview.button_pressed=false
 assert(editor.grid.starting_sight.is_empty() and app.game.save_data("battle")==play_state)
 verify_authored_signal_radius(editor,tome)
 var ink_access=editor.find_child("EditorInkAccess",true,false)
 var unaltered=tome.encode()
 assert(ink_access.visible and not ink_access.button_pressed and editor.grid.ink_access.is_empty())
 ink_access.button_pressed=true
 assert(editor.grid.ink_access.size()==4 and editor.grid.ink_access.values().count("opening")==4)
 ink_access.button_pressed=false
 assert(editor.grid.ink_access.is_empty() and tome.encode()==unaltered)
 verify_ink_road_preview(editor,tome)
 verify_crossing_reserve_editor(editor,tome)
 await verify_tile_event_brush(editor,tome)
 await verify_ink_clue_editor(editor,tome)
 await verify_readiness_tile(editor,tome)
 app.campaign_draft=original_draft
 app.close_campaign_editor()
 await process_frame
 print("PASS: authored scouting radius round-trips into real opening sight, and preview changes leave play state untouched")

func verify_drawbridge_preview(editor):
 editor.select_chapter(editor.draft.index_for("pale_weir"))
 var picker=editor.find_child("EditorInkRoadPreview",true,false)
 var summary=editor.find_child("EditorInkRoadSummary",true,false)
 var before=editor.draft.encode()
 var dirty=editor.dirty
 assert(picker.visible and editor.crossing_preview_label.text=="Drawbridge Preview")
 var option=Array(range(picker.item_count)).filter(func(index):return picker.get_item_metadata(index)=="settling_gate")[0]
 picker.select(option);picker.item_selected.emit(option)
 assert(editor.grid.cursor==Vector2i(11,12) and editor.grid.ink_road_valid)
 assert(editor.grid.ink_road==[Vector2i(8,12),Vector2i(9,12),Vector2i(10,12),Vector2i(11,12)])
 assert(editor.grid.drawbridge.lifted==[Vector2i(9,15),Vector2i(10,15)])
 assert(editor.grid.drawbridge.crew==Vector2i(11,13) and editor.grid.ink_road_light.is_empty())
 assert(summary.visible and "Lower lock surveyor" in summary.text and "Crossed deck lifts" in summary.text)
 assert(editor.draft.encode()==before and editor.dirty==dirty)
 var surveyor=editor.level().enemies.filter(func(foe):return foe.get("name","")=="Lower lock surveyor")[0]
 var original_position=surveyor.position
 surveyor.position=[12,13]
 editor.changed()
 assert(editor.grid.drawbridge.crew==Vector2i(12,13) and "(12, 13)" in summary.text)
 surveyor.position=original_position
 editor.dirty=dirty
 editor.validation()
 picker.select(0);picker.item_selected.emit(0)
 assert(editor.grid.drawbridge.is_empty() and editor.grid.ink_road.is_empty() and not summary.visible)
 assert(editor.draft.encode()==before and editor.dirty==dirty)
 print("PASS: the drawbridge preview follows the crew placement, shows both decks and the far winch, and leaves the draft unchanged")

func verify_buried_cache_controls(editor):
 editor.select_chapter(9)
 var before=editor.draft.encode()
 var dirty=editor.dirty
 await editor.open_tile_event(Vector2i(10,18),false)
 var clue=editor.find_child("EditorBuriedCacheClue",true,false)
 var distance=editor.find_child("EditorBuriedCacheRadius",true,false)
 var cache=editor.level().site_scenes[editor.selected_site_scene]
 assert(cache.id=="ash_yard_pay" and clue.get_selected_metadata()=="ash_yard_chalk" and distance.value==3)
 assert(editor.find_child("EditorTileSceneLines",true,false)!=null)
 assert(editor.find_child("EditorTileSceneRecruit",true,false)==null)
 var original_radius=cache.buried_cache.radius
 distance.value=2
 assert(cache.buried_cache.radius==2 and "inside the clue’s search radius" in editor.draft.playtest_problem())
 distance.set_value_no_signal(original_radius)
 cache.buried_cache.radius=original_radius
 editor.dirty=dirty
 await editor.open_tile_event(Vector2i(15,11),false)
 assert(editor.find_child("EditorBuriedCache",true,false)==null and editor.draft.encode()==before)
 print("PASS: the cache editor keeps clues, radius, reward dialogue and incompatible tile actions in the correct forms")

func verify_ink_road_preview(editor,tome):
 var picker=editor.find_child("EditorInkRoadPreview",true,false)
 var summary=editor.find_child("EditorInkRoadSummary",true,false)
 var clean=tome.encode()
 assert(picker.visible and picker.selected==0 and editor.grid.ink_road.is_empty())
 var option=Array(range(picker.item_count)).filter(func(index):return picker.get_item_metadata(index)=="upper_ink")[0]
 picker.select(option);picker.item_selected.emit(option)
 var layout=editor.level()
 var site=layout.site_scenes.filter(func(road):return road.id=="upper_ink")[0]
 var winch=Draft.Rules.Winch
 var expected=[winch.point(site.position)]+winch.water_span(site)+[winch.far_bank(site)]
 assert(editor.grid.ink_road==expected and editor.grid.ink_road_valid)
 assert(editor.grid.cursor==winch.far_bank(site))
 var edition=tome.compile(false)
 var game=Draft.Rules.new(edition.content)
 Draft.prepare_playtest(game,edition.settings,0,20,0);game.start_battle()
 assert(game.Fog.active(game))
 var lit=game.Fog.ink_road_preview(game,site,game.board_size(),{})
 assert(editor.grid.ink_road_light.size()==lit.size() and lit.all(func(tile):return editor.grid.ink_road_light.has(tile)))
 assert(summary.visible and summary.text.contains("%d lit tiles"%lit.size()) and tome.encode()==clean)
 var blocked: Vector2i=expected[1]
 var row: String=layout.map[blocked.y]
 layout.map[blocked.y]=row.left(blocked.x)+"#"+row.substr(blocked.x+1)
 editor.changed()
 assert(not editor.grid.ink_road_valid and editor.grid.ink_road_light.is_empty() and summary.text.contains("continuous stretch of water"))
 layout.map[blocked.y]=row
 editor.changed()
 assert(picker.get_selected_metadata()=="upper_ink" and editor.grid.ink_road_light.size()==lit.size())
 picker.select(0);picker.item_selected.emit(0)
 assert(editor.grid.ink_road.is_empty() and editor.grid.ink_road_light.is_empty() and not summary.visible and tome.encode()==clean)
 print("PASS: the ink road preview uses the tactical span and light, reports invalid ground, and keeps authoring data unchanged.")

func verify_crossing_reserve_editor(editor,tome):
 var before=tome.encode()
 var enemies=editor.level().enemies
 editor.selected_enemy=enemies.find_custom(func(enemy):return enemy.name=="Rubric guard")
 editor.build_encounters()
 var enemy=enemies[editor.selected_enemy]
 var crossing=editor.find_child("EditorEncounterArrivalSite",true,false)
 var turn=editor.find_child("EditorEncounterArrivalTurn",true,false)
 var phase=editor.find_child("EditorEncounterArrivalPhase",true,false)
 var deadline=editor.find_child("EditorEncounterCrossingDeadline",true,false)
 assert(crossing.get_selected_metadata()=="upper_ink" and not turn.editable and phase.disabled)
 assert(not deadline.disabled and not deadline.button_pressed)
 crossing.select(0);crossing.item_selected.emit(0)
 assert(not enemy.has("arrival_site") and turn.editable and not phase.disabled)
 assert(deadline.disabled)
 for index in crossing.item_count:
  if crossing.get_item_metadata(index)!="lower_ink":continue
  crossing.select(index);crossing.item_selected.emit(index);break
 var transferred=Draft.new()
 assert(transferred.decode(tome.encode()).is_empty())
 var edition=transferred.compile()
 var game=Draft.Rules.new(edition.content)
 Draft.prepare_playtest(game,edition.settings,0,410,0);game.start_battle()
 var reserve=game.enemy_waves.filter(func(wave):return wave.unit.name=="Rubric guard")[0]
 assert(reserve.arrival_site=="lower_ink" and not game.reserve_alerted(reserve))
 deadline.button_pressed=true
 turn.value=4
 assert(turn.editable and phase.disabled and enemy.arrival_phase=="enemy")
 assert(transferred.decode(tome.encode()).is_empty())
 edition=transferred.compile()
 var scheduled=Draft.Rules.reinforcement_schedule(edition.content.chapters[0].enemies[editor.selected_enemy],edition.content.chapters[0])
 assert(scheduled.arrival_on_schedule and scheduled.turn==4 and scheduled.arrival_site=="lower_ink")
 turn.value=1
 deadline.button_pressed=false
 crossing.select(0);crossing.item_selected.emit(0)
 phase.select(0);phase.item_selected.emit(0)
 for index in crossing.item_count:
  if crossing.get_item_metadata(index)!="upper_ink":continue
  crossing.select(index);crossing.item_selected.emit(index);break
 assert(tome.encode()==before)
 print("PASS: the editor transfers both crossing-only reserves and reserves with a scheduled deadline")

func verify_readiness_tile(editor,tome):
 var level=editor.level()
 for y in level.map.size():
  var row=level.map[y]
  level.map[y]=row.substr(0,14)+"~~~"+row.substr(17,6)+"~~~"+row.substr(26)
 level.enemies.filter(func(unit):return unit.name=="Copyist")[0].position=[26,6]
 level.site_scenes=level.site_scenes.filter(func(site):return site.id not in ["upper_ink","lower_ink"])
 editor.book.current_tab=2
 var before=tome.encode()
 editor.show_readiness()
 await process_frame
 var jump=editor.find_child("EditorReadinessTile_0_22_12",true,false)
 assert(jump!=null and jump.text=="Show ink well at 22, 12")
 jump.pressed.emit()
 await process_frame;await process_frame;await process_frame
 assert(editor.book.get_current_tab_control().name=="Battle")
 assert(editor.grid.has_focus() and editor.grid.cursor==Vector2i(22,12))
 assert(editor.grid.ink_access=={Vector2i(7,10):"opening",Vector2i(22,12):"blocked"} and tome.encode()==before)
 assert(editor.book.get_current_tab_control().scroll_vertical>0)
 print("PASS: campaign readiness jumps to the isolated well with the ink access overlay and leaves the authored chapter intact")

func verify_tile_event_brush(editor,tome):
 var before=tome.encode()
 var existing=Vector2i(18,8)
 await editor.focus_battle_tile(existing)
 editor.find_child("EditorBattleTileEvents",true,false).pressed.emit()
 await process_frame;await process_frame
 var story=editor.book.get_current_tab_control()
 var picker=editor.find_child("EditorTileScene",true,false)
 assert(story.name=="Story" and picker.text=="Signal lamp 18, 8" and picker.has_focus())
 story.scroll_vertical=0
 editor.find_child("EditorStoryTileEvents",true,false).pressed.emit()
 await process_frame;await process_frame
 picker=editor.find_child("EditorTileScene",true,false)
 assert(picker.has_focus() and story.scroll_vertical>0 and tome.encode()==before)
 await editor.focus_battle_tile(Vector2i(10,10))
 editor.find_child("EditorBattleTileEvents",true,false).pressed.emit()
 await process_frame;await process_frame
 assert(editor.find_child("EditorTileScene",true,false).text=="Signal lamp 18, 8" and tome.encode()==before)
 await editor.focus_battle_tile(existing)
 var tools=editor.find_child("EditorBrush",true,false)
 for index in tools.item_count:
  if tools.get_item_text(index)=="Tile events":tools.select(index);tools.item_selected.emit(index)
 assert(not editor.grid.paint_on_drag)
 editor.grid.tile_edited.emit(existing,true)
 assert(tome.encode()==before)
 editor.grid.cursor=existing
 var activate=InputEventKey.new();activate.keycode=KEY_ENTER;activate.pressed=true
 editor.grid._gui_input(activate)
 await process_frame;await process_frame
 story=editor.book.get_current_tab_control()
 assert(story.name=="Story" and story.scroll_vertical>0)
 picker=editor.find_child("EditorTileScene",true,false)
 assert(picker.has_focus() and picker.text=="Signal lamp 18, 8" and tome.encode()==before)
 var locate=editor.find_child("EditorLocateTileScene",true,false)
 assert(not locate.disabled)
 locate.pressed.emit()
 await process_frame;await process_frame
 assert(editor.book.current_tab==0 and editor.grid.has_focus())
 assert(editor.grid.cursor==existing,"Locate focused %s instead of %s"%[editor.grid.cursor,existing])
 assert(tome.encode()==before,"Locating the lamp changed the draft")
 var count=editor.level().site_scenes.size()
 editor.grid.tile_edited.emit(Vector2i(10,10),false)
 await process_frame;await process_frame
 picker=editor.find_child("EditorTileScene",true,false)
 assert(editor.level().site_scenes.size()==count+1 and picker.text=="Tile 10, 10")
 locate=editor.find_child("EditorLocateTileScene",true,false)
 var x_field=editor.find_child("EditorTileScene0",true,false)
 x_field.value=47
 assert(locate.disabled)
 x_field.value=10
 assert(not locate.disabled)
 assert(editor.level().site_scenes.pop_back().position==[10,10] and tome.encode()==before)
 print("PASS: Battle and Story open the selected tile event without editing the draft, and the map tool still adds and locates events")

func verify_ink_clue_editor(editor,tome):
 var before=tome.encode()
 var level=editor.level()
 var clue={"id":"brush_note","position":[11,10],"lines":[{"speaker":"narrator","text":"The old well is hidden in the margin."}]}
 level.site_scenes.append(clue)
 await editor.open_tile_event(Vector2i(11,10))
 var name_field=editor.find_child("EditorTileSceneName",true,false)
 name_field.text="Marginal note"
 name_field.text_changed.emit(name_field.text)
 assert(clue.name=="Marginal note" and editor.find_child("EditorTileScene",true,false).text=="Marginal note · 11, 10")
 var action=editor.find_child("EditorTileActionLabel",true,false)
 action.text="Read the margin"
 action.text_changed.emit(action.text)
 assert(clue.action_label=="Read the margin")
 assert(not tome.site_scenes_valid([clue.merged({"action_label":"Read\nnow"},true)]))
 await editor.open_tile_event(Vector2i(13,8))
 var picker=editor.find_child("EditorInkClue",true,false)
 assert(picker.is_visible_in_tree() and picker.selected==0)
 var assigned=int(range(picker.item_count).filter(func(index):return picker.get_item_metadata(index)==clue.id)[0])
 picker.select(assigned);picker.item_selected.emit(assigned)
 var site=level.site_scenes.filter(func(entry):return Draft.Rules.Winch.point(entry.position)==Vector2i(13,8))[0]
 assert(site[Rules.Winch.DISCOVER_FROM]==clue.id and editor.find_child("EditorTileScene",true,false).text.begins_with("Concealed"))
 var share=Draft.new();assert(share.decode(tome.encode()).is_empty())
 assert(share.playtest_problem().is_empty())
 assert(share.data.chapters[0].level.site_scenes.any(func(event):return event.id==clue.id and event.name==clue.name and event.action_label==clue.action_label))
 picker.select(0);picker.item_selected.emit(0)
 level.site_scenes.pop_back()
 assert(tome.encode()==before)
 print("PASS: the campaign editor assigns and removes a clue from an ink well, and linked drafts transfer.")

func verify_authored_signal_radius(editor,tome):
 var signal_index=editor.level().site_scenes.find_custom(func(site):return site.id=="margin_lantern")
 var signal_site=editor.level().site_scenes[signal_index]
 var site_picker=editor.find_child("EditorTileScene",true,false)
 assert(site_picker.get_item_text(signal_index)=="Signal lamp 18, 8")
 assert(site_picker.get_item_text(0)=="Ink road 13, 8")
 site_picker.select(signal_index);site_picker.item_selected.emit(signal_index)
 var radius=editor.find_child("EditorSignalRange",true,false)
 assert(radius.get_parent().visible and radius.value==5)
 var preview=editor.find_child("EditorSignalCoverage",true,false)
 assert(preview.get_parent().visible and preview.item_count==2 and preview.selected==0)
 assert(preview.get_item_text(1)=="Signal lamp 18, 8" and editor.grid.signal_coverage.is_empty())
 var unaltered=tome.encode()
 preview.select(1);preview.item_selected.emit(1)
 assert(editor.grid.signal_coverage.size()==61 and Vector2i(23,8) in editor.grid.signal_coverage)
 assert(Vector2i(24,8) not in editor.grid.signal_coverage and tome.encode()==unaltered)
 radius.value=8
 assert(signal_site.signal_range==8)
 assert(editor.grid.signal_coverage.size()==145 and Vector2i(26,8) in editor.grid.signal_coverage)
 assert(Vector2i(27,8) not in editor.grid.signal_coverage)
 var restored=Draft.new()
 assert(restored.decode(tome.encode()).is_empty())
 var edition=restored.compile()
 var game=Draft.Rules.new(edition.content)
 Draft.prepare_playtest(game,edition.settings,0,0,0)
 game.start_battle()
 var person=game.living("player")[0]
 person.x=18;person.y=8
 var far=Vector2i(26,8)
 assert(not game.Fog.known(game,far))
 assert(game.wait_unit(person) and game.complete_site_scene(game.info().site_scenes[signal_index]).lit)
 assert(game.Fog.known(game,far) and not game.Fog.known(game,Vector2i(27,8)))
 var resumed_signal=Draft.Rules.new(edition.content)
 assert(resumed_signal.import_code(game.export_code("battle"))=="battle" and resumed_signal.Fog.known(resumed_signal,far))
 radius.value=5
 assert(not signal_site.has("signal_range"))
 preview.select(0);preview.item_selected.emit(0)
 assert(editor.grid.signal_coverage.is_empty() and tome.encode()==unaltered)
 print("PASS: the signal coverage preview follows its authored radius, matches the actual reveal after JSON transfer, and leaves the draft unchanged")

func verify_signal_arena_preview(app):
 var original=app.campaign_draft
 var draft=Draft.new();draft.load_riverwatch_template()
 draft.data.chapters[0].level.site_scenes=[{
  "id":"landing_signal","position":[7,4],"signal_light":true,"signal_range":7,"lines":[]
 }]
 draft.data.settings.fog=true
 app.campaign_draft=draft;app.show_campaign_editor("title")
 await process_frame
 var before=draft.encode()
 var battle=app.game.save_data("battle").duplicate(true)
 app.campaign_editor.grid.cursor=Vector2i(9,4)
 app.open_editor_arena_preview(0,Vector2i(9,4),false)
 await process_frame
 var lamp=app.stage.get_node_or_null("ShutterLamp/SignalLantern")
 assert(app.screen=="arena_preview" and lamp!=null)
 assert(not lamp.get_meta("signal_open") and not lamp.has_node("SignalGlow"))
 app.close_model_view()
 for _frame in 4:await process_frame
 assert(app.screen=="campaign_editor" and app.campaign_editor.grid.cursor==Vector2i(9,4))
 assert(app.campaign_draft==draft and draft.encode()==before and app.game.save_data("battle")==battle)
 app.campaign_draft=original;app.close_campaign_editor()
 await process_frame
 print("PASS: the arena preview shows the draft’s unlit signal and returns to its selected tile")

func verify_guest_speakers():
 var draft=Draft.new()
 var baseline=draft.encode()
 var guest=draft.add_guest_speaker()
 assert(draft.remove_guest_speaker(guest) and draft.encode()==baseline)
 var app=load("res://main.tscn").instantiate()
 app.settings_path="";app.save_path=""
 root.add_child(app);await process_frame
 app.campaign_draft=draft;app.show_campaign_editor("title")
 var editor=app.campaign_editor
 var tabs=editor.find_child("CampaignEditorTabs",true,false)
 tabs.current_tab=tabs.get_tab_idx_from_control(editor.find_child("Story",true,false))
 await process_frame
 var hard_brief=editor.find_child("EditorHardBrief",true,false)
 var authored_brief=draft.data.chapters[0].level.hard_brief
 assert(hard_brief.text==authored_brief)
 hard_brief.text="A rider arrives before the third mill bell.";hard_brief.text_changed.emit()
 var hard_copy=Draft.new();assert(hard_copy.decode(draft.encode()).is_empty())
 assert(hard_copy.compile().content.chapters[0].hard_brief==hard_brief.text)
 hard_brief.text="";hard_brief.text_changed.emit()
 assert(not draft.data.chapters[0].level.has("hard_brief"))
 hard_brief.text=authored_brief;hard_brief.text_changed.emit()
 assert(draft.encode()==baseline)
 editor.find_child("EditorGuestSpeakers",true,false).pressed.emit()
 var dialog=editor.find_child("EditorGuestCast",true,false)
 dialog.find_child("EditorGuestAdd",true,false).pressed.emit()
 await process_frame
 assert(not dialog.get_ok_button().get_global_rect().intersects(dialog.get_node("EditorGuestScroll").get_global_rect()))
 guest=draft.data.guest_speakers[0]
 var name_field=dialog.find_child("EditorGuestName",true,false)
 name_field.text="Miro";name_field.text_changed.emit(name_field.text)
 var id_field=dialog.find_child("EditorGuestID",true,false)
 assert(id_field.text=="guest_01" and not id_field.editable)
 var ink=Image.create_empty(54,64,false,Image.FORMAT_RGBA8)
 ink.fill(Color.TRANSPARENT);ink.fill_rect(Rect2i(12,12,20,40),Color("8c4f63"))
 assert(draft.import_guest_portrait(guest,ink.save_png_to_buffer()).is_empty())
 var portrait_code=guest.portrait_image
 assert(not draft.import_guest_portrait(guest,PackedByteArray([1,2,3])).is_empty() and guest.portrait_image==portrait_code)
 dialog.confirmed.emit();await process_frame
 var encounter_portrait=editor.find_child("EditorEnemyPortrait",true,false)
 if encounter_portrait==null:
  editor.build_encounters()
  encounter_portrait=editor.find_child("EditorEnemyPortrait",true,false)
 assert(encounter_portrait.get_item_text(1)=="Miro")
 encounter_portrait.item_selected.emit(1)
 assert(draft.data.chapters[0].level.enemies[0].portrait_guest==guest.id and not draft.remove_guest_speaker(guest))
 var first_line=editor.find_child("EditorEnemyFirstLine",true,false)
 first_line.text="Mind the river stones.";first_line.text_changed.emit(first_line.text)
 var appearance=editor.find_child("EditorEnemyAppearance",true,false)
 var vale=range(appearance.item_count).filter(func(index):return appearance.get_item_metadata(index)=="vale")[0]
 appearance.item_selected.emit(vale)
 editor.find_child("EditorGuestSpeakers",true,false).pressed.emit()
 dialog=editor.find_child("EditorGuestCast",true,false)
 dialog.find_child("EditorGuestSpriteSheet",true,false).pressed.emit()
 await process_frame
 var sprite_dialog=editor.find_child("EditorSpriteSheet",true,false)
 var sprite_preview=sprite_dialog.find_child("EditorSpriteSheetPreview",true,false)
 var template=Draft.MapSprite.template(app.map_catalog,"commander.vale")
 assert(sprite_preview.texture.get_image().get_data()==template.get_data())
 var sprite_feedback=sprite_dialog.find_child("EditorSpriteSheetStatus",true,false)
 var png=template.save_png_to_buffer()
 editor.apply_sprite_sheet(sprite_dialog,guest,sprite_feedback,png,true)
 var sprite_code=guest.sprite_image
 assert(sprite_feedback.text.contains("stored") and sprite_preview.texture.get_image().get_data()==template.get_data())
 editor.apply_sprite_sheet(sprite_dialog,guest,sprite_feedback,PackedByteArray([1,2,3]),true)
 assert(sprite_feedback.text.contains("32 frames") and guest.sprite_image==sprite_code)
 sprite_dialog.find_child("EditorResetSpriteSheet",true,false).pressed.emit()
 assert(not guest.has("sprite_image") and sprite_feedback.text.contains("catalogue"))
 editor.apply_sprite_sheet(sprite_dialog,guest,sprite_feedback,png,true)
 sprite_dialog.confirmed.emit()
 dialog.confirmed.emit()
 await process_frame
 var opening=editor.find_child("EditorChapterDialogue_opening",true,false)
 opening.text="lyra | I can show you where I left the lamp.";opening.text_changed.emit()
 editor.find_child("EditorChapterDialogue_openingLossOptions",true,false).pressed.emit()
 var details=editor.find_child("EditorLossDialogue",true,false)
 details.find_child("EditorLossAlternatives",true,false).text="guest_01 | The lamp is in the window."
 details.confirmed.emit();await process_frame
 assert(draft.data.chapters[0].opening[0].when_absent[0].speaker==guest.id)
 opening.text="guest_01 | I’ve left an empty chair by the door.";opening.text_changed.emit()
 assert(not draft.remove_guest_speaker(guest))
 var transfer=Draft.new();assert(transfer.decode(draft.encode()).is_empty())
 var edition=transfer.compile()
 assert(edition.content.guest_speakers.guest_01.portrait_image==portrait_code)
 assert(edition.content.guest_speakers.guest_01.sprite_image==sprite_code)
 assert(edition.content.chapters[0].enemies[0].first_exchange=="Mind the river stones.")
 assert(edition.content.chapters[0].enemies[0].appearance_preset=="vale")
 tabs.current_tab=tabs.get_tab_idx_from_control(editor.find_child("Encounters",true,false))
 await process_frame
 editor.find_child("EditorEnemyModel",true,false).pressed.emit();await process_frame
 assert(app.screen=="model" and app.preview_unit.appearance_preset=="vale" and app.preview_unit.team=="enemy")
 assert(app.portraits.get_unit_portrait(app.preview_unit) is ImageTexture)
 assert(app.ui.find_child("PreviewMapSprite",true,false).visual_id=="draft_sprite.guest_01")
 var models=app.ui.find_child("PreviewModels",true,false)
 models.select(2);models.item_selected.emit(2)
 assert(app.preview_actor.model.get_meta("company_art","")=="vale")
 controls(app,"Return to editor [Esc]").pressed.emit()
 for frame in 4:await process_frame
 editor=app.campaign_editor;tabs=editor.find_child("CampaignEditorTabs",true,false)
 tabs.current_tab=tabs.get_tab_idx_from_control(editor.find_child("Story",true,false))
 await process_frame
 var malformed=transfer.data.duplicate(true)
 malformed.guest_speakers.append(malformed.guest_speakers[0].duplicate(true))
 assert(transfer.structural_problem(malformed).contains("unique ID"))
 malformed=transfer.data.duplicate(true);malformed.guest_speakers[0].portrait_image="plain text"
 assert(transfer.structural_problem(malformed).contains("invalid imported portrait"))
 malformed=transfer.data.duplicate(true);malformed.guest_speakers[0].sprite_image="plain text"
 assert(transfer.structural_problem(malformed).contains("invalid imported sprite sheet"))
 malformed=transfer.data.duplicate(true);malformed.chapters[0].level.enemies[0].portrait_guest="guest_missing"
 assert(transfer.structural_problem(malformed).contains("outside this draft"))
 malformed=transfer.data.duplicate(true);malformed.chapters[0].level.enemies[0].first_exchange="First line\nSecond line"
 assert(transfer.structural_problem(malformed).contains("enemy’s first exchange"))
 malformed=transfer.data.duplicate(true);malformed.chapters[0].level.enemies[0].appearance_preset="the_binder"
 assert(transfer.structural_problem(malformed).contains("enemy’s class"))
 await verify_dialogue_preview(app,"EditorChapterDialogue_opening","Story","Miro","I’ve left an empty chair by the door.","opening")
 app.game=Rules.new(edition.content);app.story=edition.story
 app.show_dialogue(app.chapter_dialogue(0,"opening"),func():pass)
 await process_frame
 assert(app.dialogue_name.text=="Miro" and app.dialogue_portrait.texture is ImageTexture)
 var portrait=app.dialogue_portrait.texture
 app.finish_dialogue()
 Draft.prepare_playtest(app.game,edition.settings,0,71904,0);app.game.start_battle()
 var commander=app.game.living("enemy")[0]
 assert(commander.id=="enemy_0" and commander.portrait_guest==guest.id)
 assert(app.portraits.get_unit_portrait(commander)==portrait and app.portraits.get_forecast_portrait(commander)==portrait)
 assert(app.portraits.get_critical_portrait(commander).atlas==portrait)
 var sprite=app.map_catalog.asset_id_for(commander)
 assert(sprite=="imported.guest_01" and app.map_catalog.assets[sprite].frames.size()==32)
 assert(app.map_catalog.assets[sprite].clips.act.north.cues[0].name=="contact")
 assert(Draft.Rules.Commanders.profile(commander).id=="voss")
 var model=app.make_fighter(commander,Vector3.ZERO)
 assert(model.model.get_meta("company_art","")=="vale")
 model.queue_free()
 var resumed=Rules.new(edition.content)
 assert(resumed.import_code(app.game.export_code("battle"))=="battle")
 assert(app.portraits.get_unit_portrait(resumed.living("enemy")[0])==portrait)
 assert(app.map_catalog.asset_id_for(resumed.living("enemy")[0])==sprite)
 assert(not app.game.recruit_templates.has("guest_01"))
 app.game=Rules.new()
 assert(app.map_catalog.asset_id_for(commander)=="commander.vale" and not app.map_catalog.assets.has(sprite))
 await Shutdown.dispose(app)
 print("PASS: portable guest portraits and sprites, exact encounter restore, safe removal and invalid imports")

func run():
 check_document()
 check_large_battle_grid()
 check_small_section_deployment()
 check_twelve_opening_recruits()
 check_tonic_cache_without_dialogue()
 var scratch=OS.get_environment("POEM_EDITOR_TEST_WORKSPACE")
 if scratch.is_empty():scratch="/private/tmp/poem-campaign-editor-%d"%OS.get_process_id()
 assert(DirAccess.make_dir_recursive_absolute(scratch)==OK)
 check_long_campaign(scratch.path_join("long-campaign.json"))
 check_reinforcement_collision(scratch.path_join("timed-reinforcement.json"))
 check_shrinking_board(scratch.path_join("smaller-finale.json"))
 check_section_story()
 check_legacy_catalogue()
 check_legacy_arrivals()
 check_war_table_sites()
 check_valley_arena_locations()
 check_authored_relief()
 check_battle_readiness()
 check_terrain_undo()
 check_chapter_hard_bonuses()
 check_authored_raiders()
 root.size=Vector2i(1440,900)
 var app=load("res://main.tscn").instantiate();app.settings_path="";app.save_path=scratch.path_join("normal.json")
 app.campaign_draft_library.path=scratch.path_join("drafts.json")
 app.campaign_playtest_directory=scratch
 root.add_child(app);await process_frame
 await verify_starting_sight(app)
 await verify_signal_arena_preview(app)
 app.game.story_seen=["opening_0"]
 assert(app.persist_campaign("battle"))
 var installed=app.game
 var disk=FileAccess.get_file_as_string(app.save_path)
 app.game.roster[0].xp=17
 var original=app.game.save_data("battle").duplicate(true)
 app.ui.find_child("OpenCampaignEditor",true,false).pressed.emit()
 await process_frame
 assert(app.screen=="campaign_editor" and app.campaign_editor.draft.data.chapters.size()==12)
 await verify_editor_dialog_layout(app)
 await verify_enemy_arrival_schedule(app)
 await verify_map_search(app)
 await verify_crop_preview(app)
 var editor=app.campaign_editor
 for dimensions in [Vector2(720,640),Vector2(1024,640),Vector2(1440,900)]:
  app.ui.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT);app.ui.size=dimensions
  await process_frame;await process_frame
  for name in ["SaveCampaignDraft","EditorCheckCampaign","EditorChapter","EditorFindChapter","AddValleyBattle","CampaignEditorTabs","PlayEditedChapter"]:
   var control=editor.find_child(name,true,false)
   assert(Rect2(Vector2.ZERO,dimensions).grow(1).encloses(control.get_global_rect()),"Editor layout %s, %s, %s"%[dimensions,name,control.get_global_rect()])
 controls(app,"New draft").pressed.emit()
 var route_tabs=editor.find_child("CampaignEditorTabs",true,false)
 route_tabs.current_tab=route_tabs.get_tab_idx_from_control(editor.find_child("Route",true,false))
 await process_frame;await process_frame
 var route_chart=editor.find_child("EditorRouteChart",true,false)
 var pin=InputEventMouseButton.new();pin.button_index=MOUSE_BUTTON_LEFT;pin.pressed=true
 pin.position=route_chart.map_rect.position+route_chart.map_rect.size*Vector2(.21,.67)
 route_chart._gui_input(pin)
 assert(route_chart.positions[0].is_equal_approx(Vector2(.21,.67)))
 assert(editor.find_child("EditorRouteX",true,false).value==21 and editor.find_child("EditorRouteY",true,false).value==67)
 editor.find_child("EditorRouteX",true,false).value=27
 assert(route_chart.positions[0].is_equal_approx(Vector2(.27,.67)))
 var table_terrain=editor.find_child("EditorRouteTerrain",true,false)
 for index in table_terrain.item_count:
  if table_terrain.get_item_metadata(index)=="o":
   table_terrain.select(index);table_terrain.item_selected.emit(index);break
 route_tabs.current_tab=0
 await process_frame
 var selection=editor.find_child("EditorTerrain",true,false)
 for index in selection.item_count:
  if selection.get_item_metadata(index)=="f":selection.select(index)
 var terrain_canvas=editor.find_child("EditorGrid",true,false)
 await process_frame;await process_frame
 var cell=terrain_canvas.cell_size()
 var click=InputEventMouseButton.new();click.button_index=MOUSE_BUTTON_LEFT;click.pressed=true
 click.position=terrain_canvas.board_rect().position+Vector2(6.5,4.5)*cell
 terrain_canvas._gui_input(click)
 var stroke=InputEventMouseMotion.new();stroke.button_mask=MOUSE_BUTTON_MASK_LEFT
 stroke.position=terrain_canvas.board_rect().position+Vector2(7.5,5.5)*cell
 terrain_canvas._gui_input(stroke)
 click.pressed=false;terrain_canvas._gui_input(click)
 assert(editor.level().map[4][6]=="f" and editor.level().map[5][7]=="f")
 controls(app,"Undo terrain").pressed.emit()
 assert(editor.level().map[4][6]=="." and editor.level().map[5][7]==".")
 var redo=InputEventKey.new();redo.keycode=KEY_Z;redo.pressed=true;redo.meta_pressed=true;redo.shift_pressed=true
 terrain_canvas._gui_input(redo)
 assert(editor.level().map[4][6]=="f" and editor.level().map[5][7]=="f")
 var fill_control=editor.find_child("EditorTerrainFill",true,false)
 fill_control.button_pressed=true
 assert(not terrain_canvas.paint_on_drag)
 for index in selection.item_count:
  if selection.get_item_metadata(index)=="h":selection.select(index)
 terrain_canvas.tile_edited.emit(Vector2i(6,4),false)
 assert(editor.level().map[4][6]=="h" and editor.level().map[5][7]=="f")
 controls(app,"Undo terrain").pressed.emit()
 assert(editor.level().map[4][6]=="f")
 fill_control.button_pressed=false
 var board=terrain_canvas.board_rect()
 click.pressed=true;click.position=board.position+Vector2(2.5,7.5)*cell
 terrain_canvas._gui_input(click)
 stroke.position=board.position+Vector2(8.5,7.5)*cell
 terrain_canvas._gui_input(stroke)
 stroke.position=board.position-Vector2.ONE
 terrain_canvas._gui_input(stroke)
 stroke.position=board.position+Vector2(12.5,7.5)*cell
 terrain_canvas._gui_input(stroke)
 click.pressed=false;terrain_canvas._gui_input(click)
 assert(editor.level().map[7]=="..hhhhhhh...h.","A fast stroke should cover skipped tiles and stop joining them after leaving the grid.")
 controls(app,"Undo terrain").pressed.emit()
 assert(editor.level().map[7]=="..............")
 terrain_canvas._gui_input(redo)
 assert(editor.level().map[7]=="..hhhhhhh...h.")
 click.button_index=MOUSE_BUTTON_RIGHT
 click.pressed=true;click.position=board.position+Vector2(8.5,7.5)*cell
 terrain_canvas._gui_input(click)
 stroke.button_mask=MOUSE_BUTTON_MASK_RIGHT;stroke.position=board.position+Vector2(2.5,7.5)*cell
 terrain_canvas._gui_input(stroke)
 click.pressed=false;terrain_canvas._gui_input(click)
 assert(editor.level().map[7]=="............h.")
 use_brush(editor,4,Vector2i(0,3))
 editor.chapter().opening=[{"speaker":"lyra","text":"This is a new campaign."}]
 editor.level().title="River Gate"
 editor.level().place="River Gate"
 editor.draft.data.title="The Editor Chronicle"
 var renamed=editor.draft.data.recruits.filter(func(recruit):return recruit.id=="oren")[0]
 renamed.name="Captain Oren";renamed.job="Duelist";renamed.stats.hp=31
 renamed.ending="Oren led the next company across the gate."
 editor.changed()
 var book=editor.find_child("CampaignEditorTabs",true,false)
 book.current_tab=book.get_tab_idx_from_control(editor.find_child("Company",true,false))
 await process_frame
 var recruits=editor.find_child("EditorRecruit",true,false)
 recruits.select(2);recruits.item_selected.emit(2)
 await process_frame
 controls(app,"Add recruit").pressed.emit()
 await process_frame
 var custom=editor.draft.data.recruits[-1]
 assert(custom.id=="recruit_01" and custom.art_id=="sera" and custom.chapter==editor.chapter().key)
 var recruit_name=editor.find_child("EditorRecruitName",true,false)
 recruit_name.text="Linden";recruit_name.text_changed.emit(recruit_name.text)
 custom.bio="A signal scout who came down from the ridge."
 custom.ending="Linden marked the old roads for the next company."
 controls(app,"Deploy in the opening chapter").button_pressed=true
 editor.chapter().opening=[{"speaker":custom.id,"text":"We can take the upper road."}]
 assert(editor.draft.recruit_in_use(custom.id))
 book=editor.find_child("CampaignEditorTabs",true,false)
 book.current_tab=book.get_tab_idx_from_control(editor.find_child("Story",true,false))
 await process_frame
 controls(app,"Add phase scene").pressed.emit();await process_frame
 var phase_text=editor.find_child("EditorPhaseSceneLines",true,false)
 assert(editor.find_child("EditorPhaseSceneLinesPreview",true,false).disabled)
 phase_text.text=custom.id+" | The signal is ours.";phase_text.text_changed.emit()
 await verify_dialogue_preview(app,"EditorPhaseSceneLines","Story","Linden","The signal is ours.","opening",true)
 await verify_dialogue_loss_preview(app,"EditorPhaseSceneLines",[custom.id],"")
 controls(app,"Add phase scene").pressed.emit();await process_frame
 var side_picker=editor.find_child("EditorPhaseScenePhase",true,false)
 side_picker.select(1);side_picker.item_selected.emit(1)
 phase_text=editor.find_child("EditorPhaseSceneLines",true,false)
 phase_text.text="narrator | Their line is already moving.";phase_text.text_changed.emit()
 controls(app,"Add tile scene").pressed.emit();await process_frame
 var tile_x=editor.find_child("EditorTileScene0",true,false)
 editor.find_child("EditorTileScene1",true,false).value=3
 var tile_lines=editor.find_child("EditorTileSceneLines",true,false)
 tile_lines.text="narrator | The old watch bell is still here.";tile_lines.text_changed.emit()
 await verify_dialogue_preview(app,"EditorTileSceneLines","Story","Narrator","The old watch bell is still here.","opening")
 editor.find_child("EditorTileSceneTonics",true,false).button_pressed=true
 tile_x.value=31
 assert(editor.draft.playtest_problem().contains("Move the tile dialogue"))
 tile_x.value=1
 assert(editor.level().site_scenes[0].position==[1,3])
 editor.draft.data.settings.action_saves=true
 assert(editor.chapter().phase_scenes.size()==2 and editor.chapter().phase_scenes[1].phase=="enemy")
 book.current_tab=book.get_tab_idx_from_control(editor.find_child("Encounters",true,false))
 await process_frame
 var first_encounter=editor.find_child("EditorEncounter",true,false)
 first_encounter.select(1);first_encounter.item_selected.emit(1)
 var retry_role=editor.find_child("EditorEnemyRetryRole",true,false)
 assert(not retry_role.disabled);retry_role.select(1);retry_role.item_selected.emit(1)
 assert(editor.level().enemies[1].raider==true)
 var arrival=editor.find_child("EditorEncounterArrivalPhase",true,false)
 arrival.select(1);arrival.item_selected.emit(1)
 assert(editor.level().enemies[1].arrival_phase=="enemy" and editor.find_child("EditorMakeCommander",true,false).disabled)
 assert(retry_role.disabled)
 editor.find_child("AddValleyBattle",true,false).pressed.emit()
 assert(editor.selected==1 and editor.level().map.size()==16 and editor.level().map[0].length()==24)
 var chart=editor.level()
 assert(chart.objective_position==Valley.CAPITAL and editor.draft.playtest_problem().is_empty())
 assert("~" in "".join(chart.map) and "=" in "".join(chart.map) and "h" in "".join(chart.map))
 var site_tile=Valley.route_tile([.27,.67])
 var table_grid=editor.find_child("EditorGrid",true,false)
 assert(table_grid.terrain_at(site_tile)=="o" and chart.map[site_tile.y][site_tile.x]!="o")
 var table_tabs=editor.find_child("CampaignEditorTabs",true,false)
 table_tabs.current_tab=0
 await process_frame;await process_frame
 var hover=InputEventMouseMotion.new()
 hover.position=table_grid.board_rect().position+(Vector2(site_tile)+Vector2(.5,.5))*table_grid.cell_size()
 table_grid._gui_input(hover)
 assert(editor.find_child("EditorAtlasTile",true,false).text=="6, 10 · Stronghold · River Gate")
 table_tabs.current_tab=table_tabs.get_tab_idx_from_control(editor.find_child("Route",true,false))
 await process_frame;await process_frame
 var overlay=editor.find_child("EditorRouteSurvey",true,false)
 assert(overlay.item_count==2 and overlay.selected==0)
 overlay.select(1);overlay.item_selected.emit(1)
 var survey=editor.find_child("EditorRouteChart",true,false)
 assert(survey.survey_terrain==editor.draft.battle_level(1).map and survey.survey_standards==[Vector2i(21,2)])
 assert(survey.survey_cells[0]==site_tile)
 survey.markers[0].pressed.emit()
 await process_frame;await process_frame
 assert(editor.selected==0)
 survey=editor.find_child("EditorRouteChart",true,false)
 overlay=editor.find_child("EditorRouteSurvey",true,false)
 assert(overlay.selected==1 and editor.find_child("EditorRouteSurveyTile",true,false).text=="Selected pin · G-11 · Stronghold")
 var required_pin=editor.find_child("EditorRequireRouteStandard",true,false)
 assert(required_pin.visible and not required_pin.disabled and not required_pin.button_pressed)
 required_pin.button_pressed=true
 assert(survey.survey_standards==[Vector2i(21,2),site_tile] and chart.extra_standard_pins==[editor.chapter().key])
 editor.find_child("EditorRouteX",true,false).value=33
 var shifted=Valley.route_tile([.33,.67])
 assert(survey.survey_cells[0]==shifted)
 assert(survey.survey_terrain[shifted.y][shifted.x]=="o" and survey.survey_terrain[site_tile.y][site_tile.x]==chart.map[site_tile.y][site_tile.x])
 assert(survey.survey_standards==[Vector2i(21,2),shifted])
 var compiled_flags=editor.draft.compile().content.chapters[1]
 assert(Rules.standard_tiles(compiled_flags)==[Vector2i(21,2),shifted] and not compiled_flags.has("extra_standard_pins"))
 var without_source=Draft.new()
 assert(without_source.decode(editor.draft.encode()).is_empty())
 without_source.remove_chapter(0)
 assert(without_source.data.chapters[0].level.extra_standards==[[shifted.x,shifted.y]])
 assert(not without_source.data.chapters[0].level.has("extra_standard_pins"))
 required_pin.button_pressed=false
 assert(survey.survey_standards==[Vector2i(21,2)] and not chart.has("extra_standard_pins"))
 editor.find_child("EditorRouteX",true,false).value=27
 assert(survey.survey_terrain==editor.draft.battle_level(1).map)
 overlay.select(0);overlay.item_selected.emit(0)
 assert(survey.survey_terrain.is_empty() and not editor.find_child("EditorRouteSurveyTile",true,false).visible)
 survey.markers[1].pressed.emit()
 await process_frame;await process_frame
 var bonds_tabs=editor.find_child("CampaignEditorTabs",true,false)
 bonds_tabs.current_tab=bonds_tabs.get_tab_idx_from_control(editor.find_child("Bonds",true,false))
 await process_frame
 controls(app,"Add bond").pressed.emit()
 var first_bond=editor.draft.data.bonds[0]
 assert(first_bond.members==["lyra","oren"] and first_bond.chapters[0]==editor.chapter().key)
 var title=editor.find_child("EditorBondTitle0",true,false)
 title.text="Watch on the river";title.text_changed.emit(title.text)
 var lines=editor.find_child("EditorBondLines0",true,false)
 lines.text="lyra | The bridge is quiet now.";lines.text_changed.emit()
 await verify_dialogue_preview(app,"EditorBondLines0","Bonds","Lyra","The bridge is quiet now.","support")
 var paired_ending=editor.find_child("EditorBondEnding",true,false)
 paired_ending.text="They returned to watch the river.";paired_ending.text_changed.emit()
 assert(first_bond.scenes[0].title==title.text and first_bond.scenes[0].lines[0].text=="The bridge is quiet now.")
 assert(first_bond.ending==paired_ending.text)
 controls(app,"Save draft").pressed.emit()
 assert(not editor.draft_key.is_empty() and app.campaign_draft_library.list_drafts().size()==1)
 var copy=Draft.new();assert(copy.decode(JSON.stringify(app.campaign_draft_library.list_drafts()[0].document,"",true,true)).is_empty())
 assert(copy.compile().content.authoring_signature==editor.draft.compile().content.authoring_signature)
 assert(Vector2(copy.data.chapters[0].level.route_position[0],copy.data.chapters[0].level.route_position[1]).is_equal_approx(Vector2(.27,.67)))
 controls(app,"Transfer JSON").pressed.emit();await process_frame
 var transfer=editor.find_child("EditorTransferText",true,false)
 assert(transfer!=null and JSON.parse_string(transfer.text).title=="The Editor Chronicle")
 var exported_path=scratch.path_join("exported.campaign.json")
 controls(app,"Save JSON file").pressed.emit();await process_frame
 var picker=editor.find_child("EditorCampaignFilePicker",true,false)
 assert(picker.file_mode==FileDialog.FILE_MODE_SAVE_FILE and picker.current_file.ends_with(".campaign.json"))
 picker.file_selected.emit(exported_path);await process_frame
 assert(FileAccess.get_file_as_string(exported_path)==editor.draft.encode())
 assert(editor.find_child("EditorCampaignTransferStatus",true,false).text.contains("exported.campaign.json"))
 var malformed=scratch.path_join("malformed.campaign.json")
 var invalid_file=FileAccess.open(malformed,FileAccess.WRITE)
 invalid_file.store_string("{invalid");invalid_file.close()
 controls(app,"Open JSON file").pressed.emit();await process_frame
 picker=editor.find_child("EditorCampaignFilePicker",true,false)
 assert(picker.file_mode==FileDialog.FILE_MODE_OPEN_FILE)
 picker.file_selected.emit(malformed);await process_frame
 assert(editor.draft.encode()==transfer.text and editor.find_child("EditorCampaignTransferStatus",true,false).text.begins_with("JSON line"))
 controls(app,"Import pasted JSON").pressed.emit();await process_frame
 assert(editor.draft_key.is_empty() and editor.draft.dirty and editor.draft.data.chapters.size()==2)
 controls(app,"Transfer JSON").pressed.emit();await process_frame
 controls(app,"Open JSON file").pressed.emit();await process_frame
 picker=editor.find_child("EditorCampaignFilePicker",true,false)
 picker.file_selected.emit(exported_path);await process_frame
 assert(editor.draft_key.is_empty() and editor.draft.dirty)
 assert(editor.draft.compile().content.authoring_signature==copy.compile().content.authoring_signature)
 editor.select_chapter(1)
 use_brush(editor,0,Vector2i(2,9),true)
 use_brush(editor,4,Vector2i(2,9))
 var paint=editor.find_child("EditorTerrain",true,false)
 for index in paint.item_count:
  if paint.get_item_metadata(index)=="f":paint.select(index)
 use_brush(editor,0,Vector2i(3,8))
 use_brush(editor,2,Vector2i(3,8))
 editor.level().deployment_positions.resize(2)
 var tabs=editor.find_child("CampaignEditorTabs",true,false)
 tabs.current_tab=tabs.get_tab_idx_from_control(editor.find_child("Encounters",true,false))
 await process_frame
 editor.find_child("EditorEncounterBaseLevel",true,false).value=6
 editor.find_child("EditorEncounterLevel",true,false).value=5
 editor.find_child("EditorCommanderReserve",true,false).value=18
 assert(editor.draft.compile().content.chapters[1].enemies[0].reserve_health==18)
 var equipment=editor.find_child("EditorEncounterEquipment",true,false)
 for index in equipment.item_count:
  if equipment.get_item_metadata(index)=="javelin":equipment.select(index);equipment.item_selected.emit(index)
 var encounter=editor.find_child("EditorEncounter",true,false)
 encounter.select(1);encounter.item_selected.emit(1)
 controls(app,"Make commander").pressed.emit()
 assert(editor.level().enemies[0].name=="Capital garrison")
 assert(not editor.level().enemies[1].has("reserve_health"))
 encounter=editor.find_child("EditorEncounter",true,false)
 encounter.select(1);encounter.item_selected.emit(1)
 controls(app,"Make commander").pressed.emit()
 assert(editor.level().enemies[0].item=="javelin" and editor.level().enemies[0].level==5)
 encounter=editor.find_child("EditorEncounter",true,false)
 var reinforcement=encounter.item_count-1
 encounter.select(reinforcement);encounter.item_selected.emit(reinforcement)
 editor.find_child("EditorEncounterLevel",true,false).value=9
 editor.find_child("EditorEncounterArrivalTurn",true,false).value=2
 var defaults=Rules.new(editor.draft.compile().content)
 defaults.chapter=1;defaults.trials.flags.hard_campaign=true;defaults.start_battle()
 var default_wave=defaults.enemy_waves[0].unit
 editor.find_child("EditorHardBonuses",true,false).button_pressed=true
 editor.find_child("EditorHardBonus_max_hp",true,false).value=0
 editor.find_child("EditorHardBonus_pow",true,false).value=4
 assert(editor.level().hard_bonuses=={"max_hp":0,"pow":4,"speed":1,"defense":0})
 var hard=Rules.new(editor.draft.compile().content)
 hard.chapter=1;hard.trials.flags.hard_campaign=true;hard.start_battle()
 assert(hard.at(Vector2i(20,2))==null and hard.enemy_waves.size()==1)
 assert(hard.enemy_waves[0].unit.max_hp==default_wave.max_hp-7 and hard.enemy_waves[0].unit.pow==default_wave.pow+2)
 hard.begin_enemy_phase();hard.next_player_turn()
 assert(hard.at(Vector2i(20,2)).level==9 and hard.at(Vector2i(20,2)).job=="Warden")
 assert(editor.draft.playtest_problem().is_empty(),editor.draft.playtest_problem())
 controls(app,"Play from start").pressed.emit()
 assert(app.screen=="dialogue" and app.dialogue_name.text=="Linden" and app.dialogue_label.text=="We can take the upper road.")
 assert(app.dialogue_portrait.texture==app.portraits.get_dialogue_portrait("sera"))
 await finish_presentation(app)
 assert(app.screen=="camp" and app.game!=installed and app.game.info().title=="River Gate")
 var veteran=app.game.roster.filter(func(recruit):return recruit.id=="oren")[0]
 assert(veteran.name=="Captain Oren" and veteran.job=="Duelist" and veteran.max_hp==31 and veteran.weapon=="sword")
 var linden=app.game.roster.filter(func(recruit):return recruit.id==custom.id)[0]
 assert(linden.name=="Linden" and linden.job=="Ranger" and linden.id in app.game.deployed)
 app.show_dossier(linden);await process_frame
 assert(app.ui.find_children("*","Label",true,false).any(func(label):return label.text==custom.bio))
 controls(app,"Return to war council").pressed.emit();await process_frame
 assert(not installed.valid_save(app.game.save_data("camp")))
 var before_formation=canonical(app.game.save_data("camp"))
 var formation_save=FileAccess.get_file_as_string(app.campaign_save_path())
 var expected_formation=Rules.new(app.game.content)
 assert(expected_formation.restore_save(before_formation)=="camp")
 expected_formation.start_battle()
 app.ui.find_child("OpenFormation",true,false).pressed.emit();await process_frame
 var formation=app.ui.find_child("FormationBoard",true,false)
 assert(app.screen=="formation" and formation.slots.size()==app.game.info().deployment)
 assert(formation.preview_rules.content.authoring_signature==app.game.content.authoring_signature)
 assert(canonical(formation.preview_rules.living("enemy"))==canonical(expected_formation.living("enemy")))
 assert(formation.preview_rules.enemy_waves.size()==1 and formation.foes.size()==expected_formation.living("enemy").size())
 formation.foes[0].pressed.emit();await process_frame
 assert(formation.inspected_unit().id=="enemy_0")
 var starting_order=formation.draft.duplicate()
 formation.slots[0].pressed.emit();formation.slots[1].pressed.emit()
 assert(formation.draft[0]==starting_order[1] and formation.draft[1]==starting_order[0])
 assert(canonical(app.game.save_data("camp"))==before_formation and FileAccess.get_file_as_string(app.campaign_save_path())==formation_save)
 var edited_order=formation.draft.duplicate()
 app.ui.find_child("ApplyFormation",true,false).pressed.emit();await process_frame
 assert(app.screen=="camp" and app.game.deployment_slots()==edited_order)
 assert(app.game.read_saved_data(app.campaign_save_path()).formation_order==edited_order)
 app.ui.find_child("OpenFormation",true,false).pressed.emit();await process_frame
 formation=app.ui.find_child("FormationBoard",true,false)
 formation.slots[0].pressed.emit();formation.slots[1].pressed.emit()
 app.ui.find_child("ApplyFormation",true,false).pressed.emit();await process_frame
 assert(app.game.deployment_slots()==starting_order)
 var playable_bond=app.game.supports.entry_for(first_bond.id)
 assert(playable_bond.scenes[0].title=="Watch on the river" and playable_bond.chapters==[1,1,1])
 app.preferences.values.auto_end=false
 controls(app,"Deploy company  >").pressed.emit()
 await await_phase_dialogue(app,"The signal is ours.")
 assert(app.game.turn==1 and app.game.phase=="player" and app.busy)
 var pending=app.game.pending_phase_scenes()
 var player_key=app.game.phase_scene_token(pending[0])
 var unfinished=app.game.read_saved_data(app.campaign_save_path())
 assert(player_key not in unfinished.story_seen and unfinished.stage=="battle")
 assert(unfinished.enemy_waves[0].unit.id=="enemy_1" and not app.unit_nodes.has("enemy_1"))
 await finish_presentation(app)
 assert(player_key in app.game.read_saved_data(app.campaign_save_path()).story_seen)
 assert(app.game.restore_save(unfinished)=="battle")
 app.resume_saved_battle()
 await await_phase_dialogue(app,"The signal is ours.")
 await finish_presentation(app)
 assert(app.game.pending_phase_scenes().is_empty())
 app.resume_saved_battle();await finish_presentation(app)
 assert(app.game.story_seen.count(player_key)==1 and app.screen=="battle")
 var deployed_linden=app.game.units.filter(func(unit):return unit.id==custom.id)[0]
 assert(app.unit_nodes[custom.id].visual_id=="recruit.sera")
 assert(app.unit_nodes[custom.id].marker.mesh is PlaneMesh and not app.unit_nodes[custom.id].on_war_table)
 var actor=app.make_preview_fighter(deployed_linden,Vector3(35,0,0),"revised")
 assert(actor.available and actor.actor.has_meta("source_model"))
 app.stage.remove_child(actor.actor);actor.actor.queue_free()
 var custom_save=app.game.read_saved_data(app.campaign_save_path())
 assert(custom_save.units.any(func(unit):return unit.id==custom.id and unit.art_id=="sera"))
 var edited_save=custom_save.duplicate(true)
 edited_save.roster.filter(func(unit):return unit.id==custom.id)[0].art_id="lyra"
 assert(not app.game.valid_save(edited_save))
 var scene_tile=Vector2i(1,3)
 assert(app.game.pending_site_scenes().is_empty())
 var badges=app.markers.get_node("SiteBadges")
 var badge_bounds=badges.mesh.get_aabb()
 assert(badges.mesh.surface_get_array_len(0)==24)
 assert(badge_bounds.position.x>scene_tile.x-.5 and badge_bounds.end.x<scene_tile.x and badge_bounds.position.z>scene_tile.y-.5 and badge_bounds.end.z<scene_tile.y)
 assert(is_equal_approx(badge_bounds.position.y,app.map_height(scene_tile)+.074))
 var caller=app.game.at(scene_tile)
 caller.hp-=6
 assert(caller.potions==2)
 await app.click_tile(scene_tile)
 assert(app.terrain_card.dialogue.visible and app.terrain_card.dialogue.text=="Dialogue · Tonic refill")
 assert(app.game.pending_site_scenes().is_empty())
 app.tonic()
 await await_phase_dialogue(app,"The old watch bell is still here.")
 var site_scene=app.game.pending_site_scenes()[0]
 var site_key=app.game.site_scene_token(site_scene)
 var stopped=app.game.read_saved_data(app.campaign_save_path())
 assert(site_key not in stopped.story_seen and stopped.units.any(func(unit):return unit.x==1 and unit.y==3 and unit.acted and unit.potions==1))
 await finish_presentation(app)
 assert(site_key in app.game.read_saved_data(app.campaign_save_path()).story_seen)
 assert(app.game.restore_save(stopped)=="battle")
 app.resume_saved_battle()
 await await_phase_dialogue(app,"The old watch bell is still here.")
 await finish_presentation(app)
 assert(app.game.pending_site_scenes().is_empty() and app.game.story_seen.count(site_key)==1)
 assert(app.game.at(scene_tile).potions==2)
 await app.click_tile(scene_tile)
 assert(not app.terrain_card.dialogue.visible and not app.markers.has_node("SiteBadges"))
 app.end_turn()
 await await_phase_dialogue(app,"Their line is already moving.")
 var enemy_scene=app.game.pending_phase_scenes()[0]
 var enemy_key=app.game.phase_scene_token(enemy_scene)
 assert(app.game.turn==1 and app.game.phase=="enemy" and app.game.living("enemy").all(func(enemy):return not enemy.acted))
 assert(app.game.enemy_waves.is_empty() and app.unit_nodes.has("enemy_1"))
 assert(app.game.read_saved_data(app.campaign_save_path()).units.any(func(unit):return unit.id=="enemy_1"))
 await finish_presentation(app)
 assert(app.game.turn==2 and app.game.phase=="player" and enemy_key in app.game.read_saved_data(app.campaign_save_path()).story_seen)
 await capture_tile(app,Vector2i(0,3))
 controls(app,"Continue the chronicle").pressed.emit();await finish_presentation(app)
 assert(app.screen=="camp" and app.game.chapter==1 and app.game.info().presentation=="valley_table")
 assert(app.game.deployed.size()==2 and app.game.read_saved_data(app.campaign_save_path()).stage=="camp")
 assert(app.ui.find_child("DeploymentCount",true,false).text.ends_with("Deployed 2 / 2"))
 var reserve_id=app.game.available().filter(func(unit):return unit.id not in app.game.deployed)[0].id
 var reserve_card=app.ui.find_child("Company_"+reserve_id,true,false)
 assert(reserve_card.deploy_button.disabled and reserve_card.deploy_button.tooltip_text=="All deployment slots are in use")
 reserve_card.deploy_button.pressed.emit();await process_frame
 assert(app.game.deployed.size()==2)
 app.game.supports.state[first_bond.id]={"points":1,"rank":0,"chapter":0,"earned":1,"turn":1}
 app.read_support(veteran,playable_bond,0)
 assert(app.screen=="dialogue" and app.dialogue_label.text=="The bridge is quiet now.")
 app.finish_dialogue()
 assert(app.game.supports.progress(first_bond.id).rank==1 and app.game.read_saved_data(app.campaign_save_path()).supports[first_bond.id].rank==1)
 app.show_camp();await process_frame
 var paper_sound=app.sfx_streams["valley-unroll"]
 assert(paper_sound is AudioStreamWAV and absf(paper_sound.get_length()-.72)<.01)
 var contacts=[]
 var remember_contact=func(family):contacts.append(family)
 app.travel_audio.step_played.connect(remember_contact)
 var war_table_score=app.score_director.score
 controls(app,"Deploy company  >").pressed.emit()
 assert(app.valley_reveal_active and app.busy and not app.ui.visible and not app.markers.visible)
 var seals=app.canvas.get_node("ValleyRouteSeals")
 var visible_seals=seals.projected_pins()
 assert(visible_seals.size()==1 and visible_seals[0].chapter==1 and is_equal_approx(visible_seals[0].opacity,1.0))
 var river_pin=app.game.content.chapters[0].route_position
 var seal_point=Vector3(river_pin[0]*Valley.WIDTH-.5,.016,river_pin[1]*Valley.HEIGHT-.5)
 assert(visible_seals[0].center.is_equal_approx(app.camera.unproject_position(seal_point)))
 var ink=app.world.get_node("ValleyGrid").material_override
 var landmarks=app.world.get_node("ValleyLandmarks")
 var rule=app.world.get_node("ValleySurveyRule")
 assert(rule.is_visible_in_tree() and rule.get_node("Column_0").is_visible_in_tree())
 assert(landmarks.get_child_count()==2 and landmarks.get_children().all(func(marker):return not marker.visible))
 assert(ink.get_shader_parameter("front")<0.0 and app.camera.basis.z.is_equal_approx(Vector3.UP))
 assert(app.unit_nodes.values().all(func(piece):return not piece.visible))
 var persisted=app.game.save_data("battle").duplicate(true)
 var mid_reveal=[false]
 var landmarks_rising=[false]
 var paper_started=[false]
 var seals_faded=[false]
 var inspect_reveal=func():
  if not app.valley_reveal_active:return
  if app.sfx_players.any(func(player):return player.stream==paper_sound and player.playing):paper_started[0]=true
  var visible=app.unit_nodes.values().filter(func(piece):return piece.visible)
  if not visible.is_empty() and visible.size()<app.unit_nodes.size():mid_reveal[0]=true
  if landmarks.get_children().any(func(piece):return piece.visible and piece.position.y<.003):landmarks_rising[0]=true
  var route_seals=app.canvas.get_node_or_null("ValleyRouteSeals")
  if route_seals!=null and route_seals.projected_pins().is_empty():seals_faded[0]=true
  var frame=app.camera.get_viewport().get_visible_rect()
  for corner in Valley.reveal_corners(app.game.board_size()):
   assert(frame.grow(1).has_point(app.camera.unproject_position(corner)))
 process_frame.connect(inspect_reveal)
 await finish_presentation(app)
 process_frame.disconnect(inspect_reveal)
 app.travel_audio.step_played.disconnect(remember_contact)
 assert(paper_started[0] and contacts==["foot_wood"])
 assert(app.score_director.score==war_table_score and is_zero_approx(app.score_director.arrangement_blend))
 var skipped_cues=[]
 var temporary_hint=Label.new();app.canvas.add_child(temporary_hint)
 await Valley.play_reveal(app.map_navigation,app.game,app.world,app.unit_nodes.values(),temporary_hint,func():return true,func(cue):skipped_cues.append(cue))
 temporary_hint.queue_free()
 assert(skipped_cues.is_empty())
 assert(seals_faded[0] and app.canvas.get_node_or_null("ValleyRouteSeals")==null)
 assert(mid_reveal[0] and landmarks_rising[0] and not app.valley_reveal_active and app.ui.visible and app.markers.visible)
 assert(app.map_navigation.at_home() and app.game.save_data("battle")==persisted)
 assert(app.canvas.get_node_or_null("ValleyRevealHint")==null and ink.get_shader_parameter("front")>20.0)
 for piece in app.unit_nodes.values():assert(piece.visible and is_zero_approx(piece.position.y))
 assert(landmarks.get_children().all(func(marker):return marker.visible and is_equal_approx(marker.position.y,.003)))
 verify_landmark_footing(landmarks)
 assert(app.game.board_size()==Vector2i(24,16))
 app.click_tile(site_tile);await process_frame
 assert(app.game.terrain(site_tile)=="o" and app.terrain_card.place.text=="River Gate")
 assert(app.terrain_card.heading.text=="STRONGHOLD")
 var paper=app.world.get_node("ValleyChart")
 assert(paper.material_override.albedo_texture==Route.MAP and Valley.MAP==Route.MAP)
 assert(app.world.has_node("ValleyTable") and app.world.has_node("ValleyGrid") and app.world.has_node("ValleyStandard"))
 var floor=app.world.get_node("ValleyRoomFloor")
 var supports=app.world.get_node("ValleyTableSupports")
 var survey_desk=app.world.get_node("ValleySurveyDesk")
 assert(floor.material_override.shader==Valley.ROOM_FLOOR and floor.position.y<-2.0)
 assert(supports.get_child_count()==14 and survey_desk.has_node("SurveyInkPot"))
 var rising=Valley.tabletop_pieces(app.game,app.world,[])
 assert(not floor in rising and not supports in rising and not survey_desk in rising)
 var table=app.world.get_node("ValleyTable")
 var rim=app.world.get_node("ValleyTableRim")
 var oak=app.scenery.building_material(app.scenery.BuildingFinish.OAK)
 assert(table.material_override.shader==oak.shader and rim.material_override.shader==oak.shader)
 assert(table.material_override!=oak and rim.material_override!=oak and oak.get_shader_parameter("paint_weight")==.68)
 var fittings=app.world.get_node("ValleyFittings")
 assert(fittings.get_child_count()==16)
 assert(rule==app.world.get_node("ValleySurveyRule") and rule.is_visible_in_tree())
 assert(rule.get_node("Column_0").text=="A" and rule.get_node("Row_0").text=="1")
 assert(rule.get_node("Column_23").text=="X" and rule.get_node("Row_15").text=="16")
 assert(rule.get_node("SurveyTicks").mesh.get_faces().size()==(Valley.WIDTH+Valley.HEIGHT)*6)
 var sheet=paper.global_transform*paper.mesh.get_aabb()
 for furnishing in survey_desk.get_children():
  var bounds=furnishing.global_transform*furnishing.mesh.get_aabb()
  assert(bounds.end.x<sheet.position.x and bounds.end.y<sheet.position.y,"Survey tools stay clear of the playable chart")
 for fitting in fittings.get_children():
  var bounds=fitting.global_transform*fitting.mesh.get_aabb()
  assert(bounds.end.y<sheet.position.y)
  assert(bounds.end.x<sheet.position.x or bounds.position.x>sheet.end.x or bounds.end.z<sheet.position.z or bounds.position.z>sheet.end.z)
 var allied_counter=app.unit_nodes.lyra.marker
 var enemy_counter=app.unit_nodes.enemy_0.marker
 assert(allied_counter.name=="ValleyCounter" and enemy_counter.name=="ValleyCounter")
 assert(allied_counter.mesh==app.unit_nodes.oren.marker.mesh and allied_counter.mesh!=enemy_counter.mesh)
 assert(allied_counter.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size()==216)
 assert(enemy_counter.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size()==162)
 assert(allied_counter.mesh.get_aabb().end.y+allied_counter.position.y<app.unit_nodes.lyra.ring.position.y)
 var sample_material=allied_counter.material_override
 app.unit_nodes.oren.begin_rescue_transfer(.35)
 assert(app.unit_nodes.oren.marker.material_override!=sample_material and is_equal_approx(sample_material.albedo_color.a,1.0))
 assert(is_equal_approx(app.unit_nodes.oren.marker.material_override.albedo_color.a,.35))
 app.refresh_pieces();await process_frame
 assert(app.world.get_node("ValleyGrid").mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size()==84)
 assert(app.map_height(Vector2i(7,5))==0 and app.game.terrain(Vector2i(7,5))=="+")
 var hero=app.game.units.filter(func(unit):return unit.id=="lyra")[0]
 assert(Tactics.new().distance_field(app.game,hero,[Vector2i(Valley.CAPITAL[0],Valley.CAPITAL[1])]).has(app.game.pos(hero)))
 var guard=app.game.at(Vector2i(3,8))
 assert(guard.team=="enemy" and guard.level==6 and app.game.can_attack(hero,guard))
 var commander=app.game.at(Vector2i(Valley.CAPITAL[0],Valley.CAPITAL[1]))
 assert(commander.boss and commander.level==5 and commander.item=="javelin" and commander.reach==2)
 var before=app.game.save_data("battle").duplicate(true)
 var independently=Rules.new(app.game.content)
 assert(independently.restore_save(canonical(before))=="battle")
 var exchange=independently.combat(independently.at(app.game.pos(hero)),independently.at(Vector2i(3,8)))
 var ink_focus=Valley.grid_material(app.world)
 var center=(Vector2(app.game.pos(hero))+Vector2(app.game.pos(guard)))*.5
 var witnessed=[false,false,false]
 var watch=func():
  var strength=float(ink_focus.get_shader_parameter("combat_strength"))
  if app.stage.visible:
   assert(app.stage.get_meta("environment")=="forest")
   assert(is_equal_approx(strength,1.0))
   witnessed[0]=true
  elif app.world.visible and strength>.05 and strength<.95:
   assert(ink_focus.get_shader_parameter("combat_focus")==center)
   witnessed[2 if witnessed[0] else 1]=true
 process_frame.connect(watch)
 await app.cinematic(hero,guard,exchange,{hero.id:hero.hp,guard.id:guard.hp})
 process_frame.disconnect(watch)
 assert(witnessed==[true,true,true] and is_zero_approx(float(ink_focus.get_shader_parameter("combat_strength"))))
 assert(app.game.save_data("battle")==before and app.world.has_node("ValleyChart"))
 var skipped=[false]
 var skip_on_approach=func():
  assert(not app.stage.visible)
  if not skipped[0] and float(ink_focus.get_shader_parameter("combat_strength"))>.15:
   app.ui.get_node("CombatPlayback").request_skip()
   skipped[0]=true
 process_frame.connect(skip_on_approach)
 await app.cinematic(hero,guard,exchange,{hero.id:hero.hp,guard.id:guard.hp})
 process_frame.disconnect(skip_on_approach)
 assert(skipped[0] and is_zero_approx(float(ink_focus.get_shader_parameter("combat_strength"))))
 assert(app.game.save_data("battle")==before)
 var result_size=root.size;var result_scale=root.content_scale_size
 root.size=Vector2i(1440,900);root.content_scale_size=root.size
 await process_frame;await process_frame
 app.map_camera()
 var victory_frames=[0]
 var victory_checkpoint=[""]
 var victory_path=app.campaign_save_path()
 var victory_score_playing=app.score_director.player.playing
 var watch_victory=func():
  if not app.valley_reveal_active:return
  if victory_checkpoint[0].is_empty():
   victory_checkpoint[0]=FileAccess.get_file_as_string(victory_path)
   assert(not victory_checkpoint[0].is_empty())
   root.size=Vector2i(720,640);root.content_scale_size=root.size
  var viewport=root.get_visible_rect()
  if viewport.size.x!=720:return
  var outline=Valley.reveal_corners(app.game.board_size())
  assert(viewport.grow(1).encloses(app.TacticalCamera.board_bounds(app.camera,outline)))
  victory_frames[0]+=1
 var victory_resize_connections=root.size_changed.get_connections().size()
 process_frame.connect(watch_victory)
 await capture_tile(app,Vector2i(2,9))
 process_frame.disconnect(watch_victory)
 assert(victory_frames[0]>2 and app.map_navigation.at_home())
 assert(victory_checkpoint[0]==FileAccess.get_file_as_string(victory_path))
 assert(app.score_director.player.playing==victory_score_playing)
 assert(root.size_changed.get_connections().size()==victory_resize_connections)
 root.size=result_size;root.content_scale_size=result_scale
 await process_frame
 print("PASS: resizing as the Valley folds away keeps the board and the committed victory in view")
 controls(app,"Continue the chronicle").pressed.emit();await finish_presentation(app)
 assert(app.screen=="ending" and app.game.completed)
 assert(app.ui.find_child("Ending_oren",true,false).text==renamed.ending)
 assert(app.ui.find_child("Ending_"+custom.id,true,false).text==custom.ending)
 assert(app.ui.find_child("Ending_rhea",true,false)==null)
 var record=app.game.read_saved_data(app.campaign_save_path())
 assert(record.stage=="ending" and record.campaign_id==app.game.content.authoring_signature)
 controls(app,"Return to editor").pressed.emit();await process_frame
 assert(app.screen=="campaign_editor" and app.game==installed and app.game.save_data("battle")==original)
 assert(FileAccess.get_file_as_string(app.save_path)==disk and app.campaign_editor.selected==1)
 controls(app,"Resume playtest").pressed.emit();await finish_presentation(app)
 assert(app.screen=="ending" and app.game.completed)
 app.game.supports.state[first_bond.id]={"points":6,"rank":3,"chapter":1,"earned":3,"turn":3}
 app.show_ending();await process_frame
 assert(app.ui.find_child("PairedEnding_"+first_bond.id,true,false).text==first_bond.ending)
 controls(app,"Return to editor").pressed.emit();await process_frame
 app.game.chapter=10
 app.game.permadeath=true
 app.game.action_saves=true
 app.game.run_id="02468ace02468ace02468ace"
 app.game.trials.flags.section_restarts=true
 app.game.trials.flags.death_legacies=true;app.game.trials.flags.reset_pressure=true;app.game.trials.flags.sacrifice_cost=true
 app.game.trials.pressure=2
 app.game.start_battle()
 var warden=app.game.units.filter(func(unit):return unit.id=="ivo")[0]
 warden.hp=0;app.game.commit_casualties()
 assert(app.game.lost_ids()==["ivo"] and "maelin" in app.game.trials.volunteers)
 app.game.trials.injuries.oren=11
 app.game.supports.state.lyra_oren={"points":3,"rank":1,"chapter":9,"earned":1,"turn":3}
 app.game.deployed=["lyra","maelin","oren","sera"]
 app.game.formation_order=["oren","maelin","lyra","sera"]
 app.show_campaign_route();await process_frame
 var route_state=app.game.save_data("camp").duplicate(true)
 var ordinary=Rules.new()
 assert(ordinary.import_code(app.game.export_code("camp"))=="camp" and ordinary.run_id==app.game.run_id)
 var enter_valley=app.ui.find_child("OpenValleyFront",true,false)
 assert(enter_valley.text=="Unroll the war table")
 enter_valley.pressed.emit()
 await finish_presentation(app)
 assert(app.screen=="camp" and app.game.info().presentation=="valley_table" and app.game.chapter==11)
 var valley_path=app.campaign_save_path()
 assert(valley_path.get_file().begins_with("valley-front-") and app.game.trials.section_start(app.game.chapter)==11)
 assert(app.game.deployed==route_state.deployed and app.game.formation_order==route_state.formation_order)
 assert(app.game.lost_ids()==["ivo"] and app.game.trials.pressure==2 and app.game.trials.credits==1)
 assert(app.game.supports.progress("lyra_oren").rank==1 and app.game.rng.state==installed.rng.state)
 assert(app.game.read_saved_data(app.campaign_save_path()).stage=="camp")
 controls(app,"Deploy company  >").pressed.emit()
 assert(app.valley_reveal_active)
 var skip=InputEventKey.new();skip.keycode=KEY_TAB;skip.pressed=true
 app._input(skip)
 assert(app.valley_reveal_skip)
 await finish_presentation(app)
 assert(not app.valley_reveal_active and app.map_navigation.at_home() and app.ui.visible)
 assert(app.game.at(Vector2i(3,9)).id=="oren" and app.game.at(Vector2i(3,9)).potions==1)
 assert(app.game.at(Vector2i(4,9)).id=="maelin" and app.game.living("enemy").all(func(enemy):return enemy.held_tonics==0))
 var places={"Reed Crossing":[Vector2i(6,9),"BRIDGE"],"Hallow Abbey":[Vector2i(9,5),"SANCTUARY"],
  "Kingsroad":[Vector2i(12,8),"BRIDGE"],"Windscar Pass":[Vector2i(19,7),"HILL"]}
 var relief_pieces=app.world.get_node("ValleyLandmarks")
 verify_landmark_footing(relief_pieces)
 assert(relief_pieces.get_child_count()==12)
 var familiar_places={Vector2i(4,10):"cottages",Vector2i(5,6):"grove",Vector2i(17,11):"harbor",
  Vector2i(17,4):"aqueduct",Vector2i(13,2):"dome",Vector2i(17,3):"foundry",Vector2i(19,3):"o"}
 for point in familiar_places:
  var miniature=relief_pieces.get_node("Landmark_%d_%d"%[point.x,point.y])
  assert(miniature.get_meta("model")==familiar_places[point] and miniature.get_meta("terrain")==app.game.terrain(point))
 for name in places:
  var site=places[name]
  var relief_piece=relief_pieces.get_node("Landmark_%d_%d"%[site[0].x,site[0].y])
  assert(relief_piece.visible and relief_piece.get_meta("terrain")==app.game.terrain(site[0]))
  app.click_tile(site[0]);await process_frame
  assert(app.terrain_card.place.visible and app.terrain_card.place.text==name and app.terrain_card.heading.text==site[1])
 var abbey_opponent=app.game.living("enemy")[0].duplicate()
 abbey_opponent.x=9;abbey_opponent.y=5
 assert(app.scenery.combat_context(app.game,app.game.living("player")[0],abbey_opponent).environment=="abbey")
 assert(relief_pieces.has_node("Landmark_21_2") and not relief_pieces.has_node("Landmark_21_1"))
 app.click_tile(Vector2i(21,1));await process_frame
 assert(not app.terrain_card.place.visible and app.terrain_card.place.text.is_empty())
 assert(Valley.route_tile([1.0,1.0])==Vector2i(23,15))
 assert(Valley.reached_places(app.game.content.chapters,app.game.chapter).size()==11)
 var atlas_state=canonical(app.game.save_data("battle"))
 var atlas_disk=FileAccess.get_file_as_string(valley_path)
 var original_size=root.size
 var original_scale=root.content_scale_size
 var atlas_places=app.terrain_card.places
 var atlas_points=atlas_places.keys()
 assert(atlas_points.size()==11 and Vector2i(6,9) in atlas_points)
 var landmark_key=InputEventKey.new();landmark_key.keycode=KEY_L;landmark_key.pressed=true
 for dimensions in [Vector2i(720,640),Vector2i(1440,900)]:
  root.size=dimensions
  root.content_scale_size=dimensions
  app.cursor_visible=false
  await process_frame;await process_frame
  var next_landmark=controls(app,"Next landmark [L]")
  assert(root.get_visible_rect().encloses(next_landmark.get_global_rect()))
  for i in atlas_points.size()+1:
   var expected=atlas_points[i%atlas_points.size()]
   if i==0:next_landmark.pressed.emit()
   else:app._input(landmark_key)
   await process_frame
   assert(app.cursor_tile==expected and app.terrain_card.tile==expected)
   assert(app.terrain_card.place.text==" · ".join(atlas_places[expected]))
   assert(app.terrain_card.survey.visible and app.terrain_card.survey.text==Valley.survey_mark(expected))
   var projected=app.camera.unproject_position(app.map_position(expected))
   assert(app.map_navigation.safe_rect().grow(1).has_point(projected))
   assert(not app.terrain_card.get_global_rect().has_point(projected))
  var open_index=app.ui.find_child("OpenLandmarkIndex",true,false)
  assert(root.get_visible_rect().encloses(open_index.get_global_rect()))
  assert(not open_index.get_global_rect().intersects(next_landmark.get_global_rect()))
  var atlas_button=app.ui.find_child("OpenBattleAtlas",true,false)
  assert(root.get_visible_rect().encloses(atlas_button.get_global_rect()))
  open_index.pressed.emit();await process_frame;await process_frame
  assert(app.screen=="battle_menu")
  var index=app.ui.find_child("LandmarkIndex",true,false)
  var entries=index.get_child(0).get_children()
  assert(entries.size()==11 and entries[0].has_focus() and root.get_visible_rect().encloses(index.get_global_rect()))
  var reed=controls(app,"G-10 · Reed Crossing")
  assert(reed.get_parent()==index.get_child(0))
  reed.pressed.emit();await process_frame
  assert(app.screen=="battle" and app.ui.find_child("LandmarkIndex",true,false)==null)
  assert(app.cursor_tile==Vector2i(6,9) and app.terrain_card.place.text=="Reed Crossing")
  open_index.pressed.emit();await process_frame
  var exit_index=InputEventKey.new();exit_index.keycode=KEY_ESCAPE;exit_index.pressed=true
  app._input(exit_index);await process_frame
  assert(app.screen=="battle" and app.cursor_tile==Vector2i(6,9))
  var view=app.map_navigation.capture_view()
  open_index.pressed.emit();await process_frame
  controls(app,"Review atlas").pressed.emit();await process_frame;await process_frame
  assert(app.screen=="battle_route" and app.field_audio.requested_theme=="valley-table")
  var atlas=app.ui.find_child("CampaignRoute",true,false)
  var grid=app.ui.find_child("BattleRouteGrid",true,false)
  var units=app.ui.find_child("BattleRouteUnits",true,false)
  var reach=app.ui.find_child("BattleRouteReach",true,false)
  var inspect=app.ui.find_child("BattleRouteInspect",true,false)
  var retained_grid=grid.button_pressed
  assert(atlas.survey_terrain.is_empty()!=retained_grid and not units.button_pressed)
  grid.button_pressed=false
  assert(atlas.selected==1 and atlas.map_picture==Valley.MAP and atlas.survey_terrain.is_empty())
  assert(atlas.markers[12].disabled and app.ui.find_child("RouteSurveyMark",true,false).text=="G-10")
  for control in [grid,units,reach,inspect,app.ui.find_child("BattleRouteReplay",true,false),app.ui.find_child("BattleRouteReturn",true,false)]:
   assert(root.get_visible_rect().grow(1).encloses(control.get_global_rect()))
  grid.button_pressed=true
  assert(atlas.survey_terrain==app.game.info().map and atlas.survey_standards==app.game.capture_tiles())
  grid.button_pressed=false
  assert(atlas.survey_terrain.is_empty())
  units.button_pressed=true;await process_frame
  var occupied=app.game.occupied_tiles()
  assert(atlas.survey_terrain.is_empty() and atlas.battle_counters.size()==occupied.size() and atlas.battle_tile_picker)
  for point in occupied:
   var counter=atlas.battle_counters[point]
   assert(counter.team==occupied[point].team and counter.downed==app.game.DeathDoor.downed(occupied[point]))
   assert(Rect2(Vector2.ZERO,atlas.size).has_point(atlas.battle_counter_point(point)))
  for standard in app.game.capture_tiles():assert(atlas.battle_claims[standard]==Valley.standard_claim(occupied.get(standard)))
  units.button_pressed=false
  assert(atlas.battle_counters.is_empty() and atlas.battle_claims.is_empty() and not atlas.battle_tile_picker)
  assert(not reach.button_pressed and atlas.battle_enemy_reach.is_empty())
  reach.button_pressed=true
  var expected_reach={}
  for enemy in app.game.living("enemy"):
   for point in app.tactics.threatened_tiles(app.game,enemy):expected_reach[point]=expected_reach.get(point,0)+1
  assert(atlas.battle_enemy_reach==expected_reach and atlas.battle_tile_picker)
  assert(atlas.survey_terrain.is_empty() and atlas.battle_counters.is_empty())
  var summary=app.ui.find_child("BattleRouteTileSummary",true,false)
  var unsafe_tile=expected_reach.find_key(1)
  assert(unsafe_tile!=null)
  atlas.select_battle_tile(unsafe_tile)
  assert("1 enemy can attack here" in summary.text)
  atlas.select_battle_tile(Vector2i.ZERO)
  assert(not expected_reach.has(Vector2i.ZERO) and "Outside enemy reach" in summary.text)
  grid.button_pressed=true;units.button_pressed=true
  await process_frame;await process_frame
  assert(root.get_visible_rect().grow(1).encloses(summary.get_global_rect()))
  assert(root.get_visible_rect().grow(1).encloses(app.ui.find_child("BattleRouteKey",true,false).get_global_rect()))
  assert(root.get_visible_rect().grow(1).encloses(inspect.get_global_rect()))
  assert(atlas.battle_enemy_reach==expected_reach and atlas.survey_terrain==app.game.info().map)
  reach.button_pressed=false;grid.button_pressed=false;units.button_pressed=false
  assert(atlas.battle_enemy_reach.is_empty() and not atlas.battle_tile_picker)
  root.push_input(exit_index,true);await process_frame
  assert(app.screen=="battle" and app.cursor_tile==Vector2i(6,9) and app.map_navigation.capture_view()==view)
  var returned=app.ui.find_child("OpenLandmarkIndex",true,false)
  assert(returned.has_focus())
  returned.pressed.emit();await process_frame
  controls(app,"Review atlas").pressed.emit();await process_frame
  atlas=app.ui.find_child("CampaignRoute",true,false)
  atlas.markers[5].pressed.emit()
  assert(app.ui.find_child("RouteSurveyMark",true,false).text=="R-12")
  app.ui.find_child("BattleRouteInspect",true,false).pressed.emit();await process_frame
  assert(app.screen=="battle" and app.cursor_tile==Vector2i(17,11) and app.terrain_card.place.text=="Glass Harbor")
  app.ui.find_child("OpenLandmarkIndex",true,false).pressed.emit();await process_frame
  controls(app,"Review atlas").pressed.emit();await process_frame
  atlas=app.ui.find_child("CampaignRoute",true,false)
  app.ui.find_child("BattleRouteGrid",true,false).button_pressed=true
  await process_frame;await process_frame
  var atlas_click=InputEventMouseButton.new();atlas_click.button_index=MOUSE_BUTTON_LEFT;atlas_click.pressed=true
  atlas_click.position=atlas.get_global_transform()*atlas.battle_tile_box(Vector2i(12,11)).get_center()
  atlas_click.global_position=atlas_click.position;root.push_input(atlas_click,true);await process_frame
  assert(atlas.has_focus() and atlas.battle_tile==Vector2i(12,11) and atlas.selected==5)
  atlas_click.pressed=false;root.push_input(atlas_click,true)
  var atlas_arrow=InputEventKey.new();atlas_arrow.keycode=KEY_RIGHT;atlas_arrow.pressed=true;root.push_input(atlas_arrow,true)
  await process_frame
  assert(atlas.battle_tile==Vector2i(13,11) and app.ui.find_child("BattleRouteTileSummary",true,false).text.begins_with("N-12"))
  atlas_arrow.pressed=false;root.push_input(atlas_arrow,true)
  app.ui.find_child("BattleRouteInspect",true,false).pressed.emit();await process_frame
  assert(app.screen=="battle" and app.cursor_tile==Vector2i(13,11) and app.terrain_card.tile==app.cursor_tile)
  assert(canonical(app.game.save_data("battle"))==atlas_state and FileAccess.get_file_as_string(valley_path)==atlas_disk)
 print("PASS: the Valley atlas opens from battle, overlays its exact grid, and returns to the original view or the selected landmark without saving")
 print("PASS: pointer and arrow keys choose any atlas tile, with exact terrain and a read-only return to the tactical cursor")
 root.size=original_size
 root.content_scale_size=original_scale
 await process_frame
 var vanguard=app.game.at(Vector2i(3,9))
 var destination=app.game.reachable(vanguard).keys().filter(func(point):return app.game.at(point)==null)[0]
 await app.click_tile(Vector2i(3,9));await app.click_tile(destination)
 assert(app.game.at(destination).id=="oren")
 var valley_state=canonical(app.game.save_data("battle"))
 var valley_disk=FileAccess.get_file_as_string(valley_path)
 var selected_move=app.origin
 var move_view=app.map_navigation.capture_view()
 var atlas_toggle=InputEventKey.new();atlas_toggle.keycode=KEY_V;atlas_toggle.pressed=true
 root.push_input(atlas_toggle,true);await process_frame
 assert(app.screen=="battle_route" and app.selected==vanguard and app.origin==selected_move)
 assert(app.ui.find_child("BattleRouteGrid",true,false).button_pressed)
 app.ui.find_child("BattleRouteUnits",true,false).button_pressed=true
 app.ui.find_child("BattleRouteReach",true,false).button_pressed=true
 var held=atlas_toggle.duplicate();held.echo=true;root.push_input(held,true)
 assert(app.screen=="battle_route")
 atlas_toggle.pressed=false;root.push_input(atlas_toggle,true)
 atlas_toggle.pressed=true;root.push_input(atlas_toggle,true);await process_frame
 assert(app.screen=="battle" and app.selected==vanguard and app.origin==selected_move)
 assert(app.map_navigation.capture_view()==move_view and canonical(app.game.save_data("battle"))==valley_state)
 assert(FileAccess.get_file_as_string(valley_path)==valley_disk)
 atlas_toggle.pressed=false;root.push_input(atlas_toggle,true)
 var replay_ink=Valley.grid_material(app.world)
 var front=replay_ink.get_shader_parameter("front")
 var decoder=app.score_director.player.get_stream_playback()
 assert(decoder!=null)
 var pieces=app.unit_nodes.values().map(func(piece):return [piece,piece.position,piece.visible])
 for skipping in [false,true]:
  atlas_toggle.pressed=true;root.push_input(atlas_toggle,true);await process_frame
  atlas_toggle.pressed=false;root.push_input(atlas_toggle,true)
  assert(app.screen=="battle_route")
  assert(app.ui.find_child("BattleRouteGrid",true,false).button_pressed)
  assert(app.ui.find_child("BattleRouteUnits",true,false).button_pressed)
  assert(app.ui.find_child("BattleRouteReach",true,false).button_pressed)
  app.ui.find_child("BattleRouteReplay",true,false).pressed.emit()
  assert(app.valley_reveal_active and app.busy and not app.ui.visible and not app.markers.visible)
  assert(app.canvas.get_node("ValleyRouteSeals").projected_pins().size()==11 and replay_ink.get_shader_parameter("front")<0)
  if skipping:
   var tab=InputEventKey.new();tab.keycode=KEY_TAB;tab.pressed=true
   app._input(tab)
  await finish_presentation(app)
  assert(app.screen=="battle" and not app.valley_reveal_active and app.selected==vanguard and app.origin==selected_move)
  assert(app.map_navigation.capture_view()==move_view and replay_ink.get_shader_parameter("front")==front)
  assert(app.score_director.player.get_stream_playback()==decoder)
  assert(pieces==app.unit_nodes.values().map(func(piece):return [piece,piece.position,piece.visible]))
  assert(canonical(app.game.save_data("battle"))==valley_state and FileAccess.get_file_as_string(valley_path)==valley_disk)
 print("PASS: played and skipped atlas reveals restore the camera, pending move, pieces, grid and live score")
 app.cancel_selection()
 var atlas_button=app.ui.find_child("OpenBattleAtlas",true,false)
 atlas_button.pressed.emit();await process_frame
 assert(app.screen=="battle_route")
 app.ui.find_child("BattleRouteReturn",true,false).pressed.emit();await process_frame
 assert(app.screen=="battle" and app.ui.find_child("OpenBattleAtlas",true,false).has_focus())
 # Restore the moved unit when this campaign permits undo.
 if app.game.at(destination)==null:
  await app.click_tile(Vector2i(3,9));await app.click_tile(destination)
  assert(canonical(app.game.save_data("battle"))==valley_state)
 print("PASS: Atlas and V open the battle chart directly, preserving a pending movement, camera view and save")
 root.size=Vector2i(1440,900);root.content_scale_size=root.size
 await process_frame;await process_frame
 app.map_camera()
 app.ui.find_child("OpenBattleAtlas",true,false).pressed.emit();await process_frame
 var resize_connections=root.size_changed.get_connections().size()
 app.ui.find_child("BattleRouteReplay",true,false).pressed.emit()
 assert(app.valley_reveal_active)
 root.size=Vector2i(720,640);root.content_scale_size=root.size
 var last_reveal_size=0.0
 var reveal_deadline=Time.get_ticks_msec()+5000
 var corners=Valley.reveal_corners(app.game.board_size())
 while app.valley_reveal_active and Time.get_ticks_msec()<reveal_deadline:
  await process_frame
  var viewport=root.get_visible_rect()
  if not app.valley_reveal_active or viewport.size.x!=720:continue
  assert(viewport.grow(1).encloses(app.TacticalCamera.board_bounds(app.camera,corners)))
  last_reveal_size=app.camera.size
 assert(app.screen=="battle" and app.map_navigation.at_home())
 assert(last_reveal_size>0.0 and absf(last_reveal_size-app.camera.size)<1.0)
 assert(root.size_changed.get_connections().size()==resize_connections)
 assert(canonical(app.game.save_data("battle"))==valley_state and FileAccess.get_file_as_string(valley_path)==valley_disk)
 assert(app.score_director.player.get_stream_playback()==decoder)
 print("PASS: the atlas reveal keeps the entire board visible through a resize and lands on the fitted Home view")
 for manual in [false,true]:
  root.size=Vector2i(1440,900);root.content_scale_size=root.size
  await process_frame;await process_frame
  app.map_camera()
  if manual:app.camera.size-=2
  var current_view=app.map_navigation.capture_view()
  app.ui.find_child("OpenBattleAtlas",true,false).pressed.emit();await process_frame
  root.size=Vector2i(720,750);root.content_scale_size=root.size
  await process_frame;await process_frame
  if manual:
   var escape=InputEventKey.new();escape.keycode=KEY_ESCAPE;escape.pressed=true
   root.push_input(escape,true)
   escape.pressed=false;root.push_input(escape,true)
  else:app.ui.find_child("BattleRouteReturn",true,false).pressed.emit()
  await process_frame;await process_frame
  assert(app.screen=="battle" and app.ui.find_child("OpenBattleAtlas",true,false).has_focus())
  var returned_view=app.map_navigation.capture_view()
  assert(app.map_navigation.at_home()==not manual)
  if manual:assert(returned_view==current_view)
  else:
   app.map_camera()
   assert(returned_view==app.map_navigation.capture_view() and returned_view!=current_view)
  assert(canonical(app.game.save_data("battle"))==valley_state and FileAccess.get_file_as_string(valley_path)==valley_disk)
  assert(app.score_director.player.get_stream_playback()==decoder)
 root.size=original_size;root.content_scale_size=original_scale
 await process_frame;await process_frame
 app.map_camera()
 print("PASS: closing the battle atlas after resizing refits Home and preserves a manual camera")
 app.show_battle_menu();await process_frame
 controls(app,"Save and return to route").pressed.emit();await process_frame
 assert(app.screen=="campaign_route" and app.game==installed and app.game.save_data("camp")==route_state)
 assert(FileAccess.get_file_as_string(app.save_path)==disk)
 installed.run_id="13579bdf13579bdf13579bdf"
 app.show_campaign_route();await process_frame
 assert(app.ui.find_child("OpenValleyFront",true,false).text=="Unroll the war table")
 installed.run_id=route_state.run_id
 app.show_campaign_route();await process_frame
 controls(app,"Resume the war table").pressed.emit();await finish_presentation(app)
 assert(app.screen=="battle" and app.campaign_save_path()==valley_path)
 assert(canonical(app.game.save_data("battle"))==valley_state and app.game.at(destination).id=="oren")
 var resumed_disk=FileAccess.get_file_as_string(valley_path)
 atlas_toggle.pressed=true;root.push_input(atlas_toggle,true);await process_frame
 atlas_toggle.pressed=false;root.push_input(atlas_toggle,true)
 assert(app.screen=="battle_route")
 assert(not app.ui.find_child("BattleRouteGrid",true,false).button_pressed)
 assert(not app.ui.find_child("BattleRouteUnits",true,false).button_pressed)
 assert(not app.ui.find_child("BattleRouteReach",true,false).button_pressed)
 app.ui.find_child("BattleRouteReturn",true,false).pressed.emit();await process_frame
 assert(app.screen=="battle" and FileAccess.get_file_as_string(valley_path)==resumed_disk)
 print("PASS: the atlas remembers its layers through visits and replays and reloads a fresh view")
 print("PASS: the atlas shows exact enemy reach on its own or with units and terrain, without changing the save or camera")
 for unit in app.game.units:
  if unit.id in ["sera","lyra"]:unit.hp=0
 app.game.commit_casualties()
 assert(await app.check_result())
 controls(app,"Regroup and retry").pressed.emit();await finish_presentation(app)
 assert(app.screen=="camp" and app.game.chapter==11 and app.game.trials.pressure==3)
 assert(app.game.lost_ids().has("sera") and app.game.lost_ids().has("ivo"))
 controls(app,"Save and return to route").pressed.emit();await process_frame
 assert(app.screen=="campaign_route" and app.game==installed and app.game.save_data("camp")==route_state)
 assert(FileAccess.get_file_as_string(app.save_path)==disk)
 app.campaign_draft.data=app.campaign_draft.new_document(false)
 app.campaign_draft.data.chapters[0].level.enemies.clear()
 var ready=app.campaign_draft.insert_chapter(0,false)
 app.campaign_draft.data.chapters[ready].level.objective_position=[0,3]
 app.campaign_draft.data.settings.permadeath=true
 app.campaign_draft.data.settings.section_restarts=true
 app.campaign_draft.data.settings.death_legacies=true
 app.show_campaign_editor("title");await process_frame
 controls(app,"Check campaign").pressed.emit();await process_frame
 var readiness=app.campaign_editor.find_child("EditorCampaignReadiness",true,false)
 var chapter_ready=readiness.find_child("EditorReadinessChapter_1",true,false)
 assert(chapter_ready.text.ends_with("Ready"))
 assert(readiness.find_child("EditorReadinessNote_0",true,false).text.begins_with("Place at least one enemy"))
 chapter_ready.pressed.emit();await process_frame
 assert(app.campaign_editor.selected==ready and app.campaign_editor.active_tab==0)
 var section_book=app.campaign_editor.find_child("CampaignEditorTabs",true,false)
 section_book.current_tab=section_book.get_tab_idx_from_control(app.campaign_editor.find_child("Story",true,false))
 await process_frame
 controls(app,"Start a new campaign section").button_pressed=true
 app.campaign_editor.find_child("EditorSectionReliefDefault",true,false).button_pressed=false
 var relief_recruit=app.campaign_editor.find_child("EditorReliefRecruit",true,false)
 for index in relief_recruit.item_count:
  if relief_recruit.get_item_metadata(index)=="nell":relief_recruit.select(index);break
 controls(app,"Add to relief").pressed.emit()
 assert(app.campaign_editor.chapter().relief_company==["nell"])
 var withdrawal_title=app.campaign_editor.find_child("EditorSectionTitle_retreat",true,false)
 withdrawal_title.text="Withdrawal to the ridge";withdrawal_title.text_changed.emit(withdrawal_title.text)
 var withdrawal_lines=app.campaign_editor.find_child("EditorSectionLines_retreat",true,false)
 withdrawal_lines.text="lyra | The ridge is still ours.";withdrawal_lines.text_changed.emit()
 await verify_dialogue_preview(app,"EditorSectionLines_retreat","Story","Lyra","The ridge is still ours.","opening")
 section_book.current_tab=section_book.get_tab_idx_from_control(app.campaign_editor.find_child("Rules",true,false))
 await process_frame
 controls(app,"Add item").pressed.emit()
 var added_stock=app.campaign_editor.draft.data.legacy_stock[-1]
 assert(added_stock.id=="pike" and added_stock.cost==1 and added_stock.losses==1)
 app.campaign_editor.find_child("EditorLegacyExclusive",true,false).button_pressed=true
 assert(added_stock.legacy_only)
 controls(app,"Add arrival").pressed.emit()
 var recruit_choice=app.campaign_editor.find_child("EditorLegacyArrivalRecruit",true,false)
 for index in recruit_choice.item_count:
  if recruit_choice.get_item_metadata(index)=="rook":
   recruit_choice.select(index);recruit_choice.item_selected.emit(index);break
 var arrival_class=app.campaign_editor.find_child("EditorLegacyArrivalClass",true,false)
 for index in arrival_class.item_count:
  if arrival_class.get_item_metadata(index)=="Ranger":
   arrival_class.select(index);arrival_class.item_selected.emit(index);break
 var arrival_title=app.campaign_editor.find_child("EditorLegacyArrivalTitle",true,false)
 arrival_title.text="Rook at the ridge";arrival_title.text_changed.emit(arrival_title.text)
 var arrival_lines=app.campaign_editor.find_child("EditorLegacyArrivalLines",true,false)
 arrival_lines.text="rook | I found the signal fire.";arrival_lines.text_changed.emit()
 await verify_dialogue_preview(app,"EditorLegacyArrivalLines","Rules","Rook","I found the signal fire.","opening")
 controls(app,"Higher priority").pressed.emit()
 controls(app,"Higher priority").pressed.emit()
 assert(app.campaign_editor.draft.data.legacy_arrivals[0].id=="rook")
 assert(app.campaign_editor.play_buttons[0].disabled and app.campaign_editor.selected==1)
 controls(app,"Test this battle").pressed.emit();await finish_presentation(app)
 assert(app.screen=="camp" and app.game.chapter==1 and app.campaign_preview.return=="chapter")
 assert("nell" in app.game.trials.volunteers and "nell" in app.game.deployed)
 assert(app.campaign_save_path().get_file().begins_with("battle-test-1-"))
 controls(app,"Return to editor").pressed.emit();await process_frame
 controls(app,"Resume battle test").pressed.emit();await finish_presentation(app)
 assert(app.screen=="camp" and app.game.chapter==1)
 controls(app,"Deploy company  >").pressed.emit();await finish_presentation(app)
 assert(app.game.trials.section_starts==PackedInt32Array([0,1]) and app.game.trials.checkpoint.chapter==1)
 app.show_battle_menu();await process_frame
 controls(app,"War council (restart section)").pressed.emit()
 await await_phase_dialogue(app,"The ridge is still ours.")
 await finish_presentation(app)
 assert(app.screen=="camp" and "retreat_1" in app.game.trials.read_scenes)
 assert("nell" in app.game.trials.volunteers)
 app.show_campaign_trials();await process_frame
 controls(app,"Replay · Withdrawal to the ridge").pressed.emit()
 await await_phase_dialogue(app,"The ridge is still ours.")
 await finish_presentation(app)
 controls(app,"Return to war council").pressed.emit();await finish_presentation(app)
 controls(app,"Deploy company  >").pressed.emit();await finish_presentation(app)
 app.game.units.filter(func(unit):return unit.id=="sera")[0].hp=0
 app.game.commit_casualties();app.show_camp();await finish_presentation(app)
 assert("rook" in app.game.trials.volunteers and "volunteer_rook" in app.game.trials.read_scenes)
 assert(app.game.trials.scene_title("volunteer_rook")=="Rook at the ridge")
 app.show_campaign_trials();await process_frame
 controls(app,"Secure · Gatekeeper pike · 1 credit").pressed.emit();await process_frame
 assert(app.game.trials.purchases==["pike"] and app.game.trials.credits==0)
 assert(app.game.read_saved_data(app.campaign_save_path()).trials.purchases==["pike"])
 controls(app,"Return to war council").pressed.emit();await finish_presentation(app)
 controls(app,"Deploy company  >").pressed.emit();await finish_presentation(app)
 await capture_tile(app,Vector2i(0,3))
 controls(app,"Return to editor").pressed.emit();await finish_presentation(app)
 assert(app.screen=="campaign_editor" and app.game==installed and app.campaign_editor.selected==1)
 assert(FileAccess.get_file_as_string(app.save_path)==disk)
 controls(app,"Open drafts").pressed.emit();await process_frame
 app.campaign_editor.find_child("EditorValleyTemplate",true,false).pressed.emit();await process_frame
 var template=app.campaign_editor.draft
 assert(template.data.chapters.size()==13 and template.playtest_problem().is_empty())
 assert(template.data.chapters[10].level.place=="Crown Approach" and template.data.chapters[12].level.place=="The Sun Engine")
 assert(template.data.chapters[11].level.presentation=="valley_table" and template.data.chapters[11].phase_scenes.size()==1)
 var landmark_dialogue=template.data.chapters[11].level.site_scenes
 assert(landmark_dialogue.map(func(scene):return scene.id)==["reed_crossing","hallow_abbey","windscar_pass"])
 assert(landmark_dialogue.map(func(scene):return scene.position)==[[6,9],[9,5],[19,7]])
 assert(landmark_dialogue[1].refill_tonics)
 var source_key=landmark_dialogue[0].route_key
 var crossing_chapter=template.index_for(source_key)
 var chapters=app.campaign_editor.find_child("EditorChapter",true,false)
 chapters.select(crossing_chapter);chapters.item_selected.emit(crossing_chapter)
 await app.campaign_editor.open_tile_event(Vector2i(23,8))
 var refuge_lines=app.campaign_editor.find_child("EditorRefugeLines",true,false)
 assert(refuge_lines.is_visible_in_tree() and refuge_lines.text.contains("sacking"))
 var opening_lines=refuge_lines.text
 refuge_lines.text+="\nnarrator | The last wagon pulls under the cloth."
 refuge_lines.text_changed.emit()
 var wagon_site=template.data.chapters[crossing_chapter].level.site_scenes.filter(func(site):return site.id=="flour_wagons")[0]
 assert(wagon_site.escort.refuge.lines[-1].text=="The last wagon pulls under the cloth." and template.playtest_problem().is_empty())
 var shelter_approach=app.campaign_editor.find_child("EditorApproachOccupiedShelter",true,false)
 assert(shelter_approach.is_visible_in_tree() and not shelter_approach.button_pressed)
 shelter_approach.button_pressed=true
 assert(wagon_site.escort.approach_occupied_shelter and template.playtest_problem().is_empty())
 var approach_copy=Draft.new()
 assert(approach_copy.decode(template.encode()).is_empty())
 var copied_wagon=approach_copy.compile().content.chapters[crossing_chapter].site_scenes.filter(func(site):return site.id=="flour_wagons")[0]
 assert(copied_wagon.escort.approach_occupied_shelter)
 shelter_approach.button_pressed=false
 assert(not wagon_site.escort.has("approach_occupied_shelter"))
 refuge_lines.text=opening_lines;refuge_lines.text_changed.emit()
 var routes=app.campaign_editor.find_child("CampaignEditorTabs",true,false)
 routes.current_tab=routes.get_tab_idx_from_control(app.campaign_editor.find_child("Route",true,false))
 await process_frame
 app.campaign_editor.find_child("EditorRouteY",true,false).value=66
 assert(landmark_dialogue[0].position==[6,9] and template.battle_level(11).site_scenes[0].position==[6,10])
 var linked_copy=Draft.new()
 assert(linked_copy.decode(template.encode()).is_empty())
 assert(linked_copy.compile().content.chapters[11].site_scenes[0].position==[6,10])
 assert(linked_copy.compile().content.chapters[11].site_scenes[0].revisit_chapter==crossing_chapter)
 assert(not linked_copy.encode().contains("revisit_chapter"))
 var valley_key=template.data.chapters[11].key
 var greywood=linked_copy.data.chapters[linked_copy.index_for("chapter_03")]
 greywood.outcomes=greywood.outcomes.filter(func(beat):return beat.chapter!=source_key)
 while linked_copy.index_for(source_key)<linked_copy.index_for(valley_key):
  linked_copy.move_chapter(linked_copy.index_for(source_key),1)
 assert(linked_copy.playtest_problem().contains("earlier chapter"))
 linked_copy.remove_chapter(linked_copy.index_for(source_key))
 var fixed_scene=linked_copy.data.chapters[linked_copy.index_for(valley_key)].level.site_scenes[0]
 assert(not fixed_scene.has("route_key") and fixed_scene.position==[6,10])
 chapters=app.campaign_editor.find_child("EditorChapter",true,false)
 chapters.select(11);chapters.item_selected.emit(11)
 var editor_tabs=app.campaign_editor.find_child("CampaignEditorTabs",true,false)
 editor_tabs.current_tab=editor_tabs.get_tab_idx_from_control(app.campaign_editor.find_child("Story",true,false))
 await process_frame
 var pin_picker=app.campaign_editor.find_child("EditorTileSceneRoute",true,false)
 var crossing_option=pin_picker.selected
 assert(pin_picker.get_selected_metadata()==source_key)
 assert(not app.campaign_editor.find_child("EditorTileScene1",true,false).editable)
 assert(app.campaign_editor.find_child("EditorGrid",true,false).site_tiles.has([6,10]))
 app.campaign_editor.find_child("EditorLocateTileScene",true,false).pressed.emit()
 await process_frame;await process_frame
 assert(editor_tabs.current_tab==0 and app.campaign_editor.grid.cursor==Vector2i(6,10))
 assert(app.campaign_editor.find_child("EditorAtlasTile",true,false).text.begins_with("6, 10 · "))
 editor_tabs.current_tab=editor_tabs.get_tab_idx_from_control(app.campaign_editor.find_child("Story",true,false))
 await process_frame
 var crossing_line=landmark_dialogue[0].lines[0].text
 var open_river=Backdrop.texture_for(1,"closing")
 await verify_dialogue_preview(app,"EditorTileSceneLines","Story","Narrator",crossing_line,"opening",false,open_river)
 pin_picker.select(0);pin_picker.item_selected.emit(0)
 assert(not landmark_dialogue[0].has("route_key") and landmark_dialogue[0].position==[6,10])
 assert(app.campaign_editor.find_child("EditorTileScene1",true,false).editable)
 await verify_dialogue_preview(app,"EditorTileSceneLines","Story","Narrator",crossing_line,"opening")
 pin_picker=app.campaign_editor.find_child("EditorTileSceneRoute",true,false)
 pin_picker.select(crossing_option);pin_picker.item_selected.emit(crossing_option)
 assert(landmark_dialogue[0].route_key==source_key)
 app.campaign_editor.find_child("EditorChapterDialogue_openingLossOptions",true,false).pressed.emit();await process_frame
 var loss_dialog=app.campaign_editor.find_child("EditorLossDialogue",true,false)
 var required=loss_dialog.find_child("EditorLossRequires",true,false)
 required.text="unknown_recruit";loss_dialog.confirmed.emit()
 assert(loss_dialog.visible and loss_dialog.find_child("EditorLossError",true,false).text.contains("unknown_recruit"))
 required.text="ivo"
 var line_painting=loss_dialog.find_child("EditorLinePainting",true,false)
 assert(line_painting.get_item_text(0)=="Chapter art" and line_painting.get_item_text(1)=="Riverside inn")
 line_painting.select(1)
 loss_dialog.find_child("EditorLossAlternatives",true,false).text="ivo | I can still see the ford.\nlyra | Leave Ivo’s lamp at the crossing."
 loss_dialog.confirmed.emit();await process_frame
 var opening_text=app.campaign_editor.find_child("EditorChapterDialogue_opening",true,false)
 opening_text.text+="\nnarrator | The companies look down at the roads.";opening_text.text_changed.emit()
 var opening=template.data.chapters[11].opening
 assert(opening[0].requires==["ivo"] and opening[0].when_absent.size()==2 and opening.size()==3)
 assert(opening[0].painting=="folio_inn" and opening_text.text.contains("{folio_inn}"))
 var inn=load("res://assets/art/folio-riverside-inn.webp")
 await verify_dialogue_preview(app,"EditorChapterDialogue_opening","Story","Lyra",opening[0].text,"opening",false,inn)
 await verify_dialogue_loss_preview(app,"EditorChapterDialogue_opening",["ivo"],"Leave Ivo’s lamp at the crossing.")
 await verify_dialogue_loss_preview(app,"EditorChapterDialogue_opening",["ivo","lyra"],opening[1].text)
 var exported=Draft.new()
 assert(exported.decode(template.encode()).is_empty() and exported.data.chapters[11].opening==opening)
 template.data.settings.permadeath=true;template.data.settings.action_saves=true
 template.data.settings.reset_pressure=true
 controls(app,"Play chapter").pressed.emit()
 await await_phase_dialogue(app,"Pull the seals off the chart. I want to see every road into the capital.")
 await finish_presentation(app)
 assert(app.screen=="camp" and app.game.chapter==11 and app.game.info().title=="The Roads Between")
 var ordinary_playtest=app.campaign_save_path()
 controls(app,"Deploy company  >").pressed.emit()
 app.valley_reveal_skip=true;await finish_presentation(app)
 var reed=Vector2i(6,10)
 assert(app.markers.get_node("SiteBadges").mesh.surface_get_array_len(0)==72)
 var visitors=app.game.living("player").filter(func(unit):return app.game.reachable(unit).has(reed))
 assert(not visitors.is_empty() and not app.game.site_events_at(reed).is_empty() and app.game.site_events_at(Vector2i(6,9)).is_empty())
 await app.click_tile(app.game.pos(visitors[0]));await app.click_tile(reed)
 app.wait_action()
 await await_phase_dialogue(app,landmark_dialogue[0].lines[0].text)
 assert(app.ui.get_node("DialogueBackdrop").artwork==open_river)
 await finish_presentation(app)
 assert(app.game.site_scene_token(landmark_dialogue[0]) in app.game.read_saved_data(app.campaign_save_path()).story_seen)
 assert(app.markers.get_node("SiteBadges").mesh.surface_get_array_len(0)==48)
 var fallen_ivo=app.game.units.filter(func(member):return member.id=="ivo")[0]
 fallen_ivo.hp=0;app.game.commit_casualties()
 assert("ivo" in app.game.lost_ids())
 app.game.story_seen.erase("opening_11");app.show_camp()
 await await_phase_dialogue(app,"Leave Ivo’s lamp at the crossing.")
 await finish_presentation(app)
 controls(app,"Return to editor").pressed.emit();await process_frame
 assert(app.screen=="campaign_editor" and app.game==installed and app.campaign_editor.selected==11)
 assert(FileAccess.get_file_as_string(app.save_path)==disk)
 var ordinary_position=FileAccess.get_file_as_string(ordinary_playtest)
 var setup_tabs=app.campaign_editor.find_child("CampaignEditorTabs",true,false)
 setup_tabs.current_tab=setup_tabs.get_tab_idx_from_control(app.campaign_editor.find_child("Rules",true,false))
 await process_frame
 controls(app,"Save draft").pressed.emit();await process_frame
 var authored=template.encode()
 app.campaign_editor.find_child("EditorFixedSeed",true,false).button_pressed=true
 var seed=app.campaign_editor.find_child("EditorPlaytestSeed",true,false)
 var pressure=app.campaign_editor.find_child("EditorPlaytestPressure",true,false)
 assert(seed.is_visible_in_tree() and seed.value==Rules.DEFAULT_COMBAT_SEED and pressure.is_visible_in_tree())
 seed.value=267;pressure.value=2
 assert(template.encode()==authored)
 controls(app,"Play chapter").pressed.emit();await finish_presentation(app)
 var expected_rng=RandomNumberGenerator.new();expected_rng.seed=267
 assert(app.game.trials.pressure==2 and app.game.rng.state==expected_rng.state)
 var experiment_path=app.campaign_save_path()
 assert(experiment_path.ends_with("-seed-267-pressure-2.json") and ordinary_playtest!=experiment_path)
 controls(app,"Deploy company  >").pressed.emit()
 app.valley_reveal_skip=true;await finish_presentation(app)
 assert(app.game.living("enemy").all(func(member):return member.held_tonics==0))
 var experiment_snapshot=app.game.save_data("battle").duplicate(true)
 var legacy_layout=experiment_snapshot.duplicate(true)
 legacy_layout.layout_signature=JSON.stringify(app.game.layout_data()).sha256_text()
 assert(legacy_layout.layout_signature!=experiment_snapshot.layout_signature)
 var same_draft=Rules.new(app.game.content)
 assert(same_draft.restore_save(canonical(legacy_layout))=="battle")
 app.show_battle_menu();await process_frame
 controls(app,"Return to editor").pressed.emit();await process_frame
 controls(app,"Resume playtest").pressed.emit();await finish_presentation(app)
 assert(app.campaign_save_path()==experiment_path and app.screen=="battle")
 var resumed=canonical(app.game.save_data("battle"))
 var expected=canonical(experiment_snapshot)
 for key in expected:assert(resumed[key]==expected[key],"Resumed playtest differs in "+key)
 assert(FileAccess.get_file_as_string(ordinary_playtest)==ordinary_position)
 app.show_battle_menu();await process_frame
 controls(app,"Return to editor").pressed.emit();await process_frame
 assert(app.game==installed and FileAccess.get_file_as_string(app.save_path)==disk)
 var authoring_entry=app.campaign_draft_library.list_drafts()[0]
 var authoring_state=app.campaign_draft_library.editor_state(authoring_entry)
 assert(authoring_state.setup=={"fixed_seed":true,"seed":267,"pressure":2})
 assert(authoring_state.chapter==template.data.chapters[11].key and not JSON.parse_string(authored).has("editor"))
 controls(app,"Save draft").pressed.emit();await process_frame
 var saved_key=app.campaign_editor.draft_key
 var saved_title=app.campaign_editor.draft.data.title
 assert(not saved_key.is_empty())
 controls(app,"Open drafts").pressed.emit();await process_frame
 app.campaign_editor.find_child("EditorCopyDraft_"+saved_key,true,false).pressed.emit();await process_frame
 assert(app.campaign_editor.draft_key.is_empty() and app.campaign_editor.dirty)
 assert(app.campaign_editor.draft.data.title==saved_title+" (copy)")
 controls(app,"Save draft").pressed.emit();await process_frame
 var copy_key=app.campaign_editor.draft_key
 assert(not copy_key.is_empty() and copy_key!=saved_key)
 controls(app,"Open drafts").pressed.emit();await process_frame
 app.campaign_editor.find_child("EditorRemoveDraft_"+copy_key,true,false).pressed.emit();await process_frame
 var remove_draft=app.campaign_editor.find_child("EditorConfirmRemoveDraft",true,false)
 remove_draft.canceled.emit();await process_frame
 assert(app.campaign_draft_library.list_drafts().any(func(entry):return entry.key==copy_key))
 app.campaign_editor.find_child("EditorRemoveDraft_"+copy_key,true,false).pressed.emit();await process_frame
 remove_draft=app.campaign_editor.find_child("EditorConfirmRemoveDraft",true,false)
 remove_draft.confirmed.emit();await process_frame
 var remaining=app.campaign_draft_library.list_drafts()
 assert(remaining.any(func(entry):return entry.key==saved_key and entry.document.title==saved_title))
 assert(not remaining.any(func(entry):return entry.key==copy_key))
 assert(app.campaign_editor.draft_key.is_empty() and FileAccess.file_exists(experiment_path))
 app.campaign_editor.find_child("EditorOpenDraft_"+saved_key,true,false).pressed.emit();await process_frame
 assert(app.campaign_editor.draft_key==saved_key and app.campaign_editor.draft.data.title==saved_title and app.campaign_editor.selected==11)
 var preview_tabs=app.campaign_editor.find_child("CampaignEditorTabs",true,false)
 preview_tabs.current_tab=preview_tabs.get_tab_idx_from_control(app.campaign_editor.find_child("Encounters",true,false))
 await process_frame
 var draft_before_preview=app.campaign_editor.draft.encode()
 controls(app,"Preview deployment").pressed.emit();await process_frame
 var deployment=app.campaign_editor.find_child("EditorDeploymentPreview",true,false)
 assert(deployment.find_child("EditorDeploymentSummary",true,false).text=="Chapter 12 · Pressure 0 → 2")
 assert(deployment.find_child("EditorDeploymentStats_enemy_0",true,false).text.ends_with("Tonics 2 → 0"))
 for enemy in experiment_snapshot.units.filter(func(unit):return unit.team=="enemy"):
  var placement=deployment.find_child("EditorDeploymentPlacement_"+enemy.id,true,false).text
  assert(placement.get_slice(" · ",0).ends_with("%d, %d"%[enemy.x,enemy.y]))
  assert(placement.get_slice(" · ",1).ends_with(" "+str(int(enemy.hp))))
 var swap=deployment.find_child("EditorDeploymentMapToggle",true,false)
 var map=deployment.find_child("EditorDeploymentMap",true,false)
 swap.pressed.emit();await process_frame
 assert(map.is_visible_in_tree() and map.has_focus() and swap.text=="View as list")
 assert(not deployment.find_child("EditorDeploymentList",true,false).is_visible_in_tree())
 var expected_positions=experiment_snapshot.units.filter(func(unit):return unit.team=="enemy").map(func(unit):return [unit.x,unit.y])
 assert(map.level.enemies.map(func(unit):return unit.position)==expected_positions)
 var prepared_commander=Draft.Rules.Winch.point(expected_positions[0])
 map.tile_inspected.emit(prepared_commander)
 assert("Tonics 2 → 0" in deployment.find_child("EditorDeploymentMapStatus",true,false).text)
 assert(not map.preparation_moves.is_empty())
 var prepared_move=map.preparation_moves[0]
 assert(prepared_move.from!=prepared_move.to and [prepared_move.to.x,prepared_move.to.y] in expected_positions)
 map.tile_inspected.emit(prepared_move.to)
 var map_status=deployment.find_child("EditorDeploymentMapStatus",true,false)
 assert("%d, %d → %d, %d"%[prepared_move.from.x,prepared_move.from.y,prepared_move.to.x,prepared_move.to.y] in map_status.text)
 await process_frame
 assert(map_status.get_global_rect().end.y<=deployment.get_ok_button().get_global_rect().position.y)
 deployment.find_child("EditorDeploymentPressure",true,false).value=0;await process_frame
 assert(map.preparation_moves.is_empty())
 swap.pressed.emit();await process_frame
 assert(not map.is_visible_in_tree() and deployment.find_child("EditorDeploymentList",true,false).is_visible_in_tree())
 deployment.find_child("EditorDeploymentPressure",true,false).value=1;await process_frame
 assert(deployment.find_child("EditorDeploymentStats_enemy_0",true,false).text.ends_with("Tonics 2 → 1"))
 assert(app.campaign_playtest_setup.pressure==2 and app.campaign_editor.draft.encode()==draft_before_preview)
 assert(FileAccess.get_file_as_string(app.save_path)==disk and app.game==installed)
 deployment.confirmed.emit();await process_frame
 var reopened=load("res://main.tscn").instantiate();reopened.settings_path="";reopened.save_path=app.save_path
 reopened.campaign_draft_library.path=app.campaign_draft_library.path;reopened.campaign_playtest_directory=scratch
 root.add_child(reopened);await process_frame
 reopened.ui.find_child("OpenCampaignEditor",true,false).pressed.emit();await process_frame
 assert(reopened.campaign_editor.draft_key==saved_key and reopened.campaign_editor.selected==11)
 assert(reopened.campaign_playtest_setup=={"fixed_seed":true,"seed":267,"pressure":2})
 assert(reopened.campaign_draft.compile().content.authoring_signature==template.compile().content.authoring_signature)
 var probe=Rules.new(reopened.campaign_draft.compile().content)
 var replay_position=probe.read_saved_data(experiment_path)
 assert(not replay_position.is_empty(),"Reopened draft could not validate its earlier battle save")
 assert(probe.restore_save(replay_position)=="battle","Reopened draft produced a different battle layout signature")
 controls(reopened,"Resume playtest").pressed.emit();await finish_presentation(reopened)
 assert(reopened.screen=="battle" and reopened.campaign_save_path()==experiment_path,
  "Reopened test reached %s via %s instead of %s"%[reopened.screen,reopened.campaign_save_path(),experiment_path])
 assert(canonical(reopened.game.save_data("battle"))==expected)
 assert(FileAccess.get_file_as_string(app.save_path)==disk)
 await verify_playtest_transfer(reopened,scratch,expected)
 assert(FileAccess.get_file_as_string(app.save_path)==disk)
 await Shutdown.dispose(reopened);await process_frame
 await verify_custom_atlas(app,scratch)
 await verify_moving_placements(app)
 await verify_enemy_group_switch(app)
 await verify_patrol_controls(app)
 await verify_late_action(app)
 await verify_withdrawal_picker(app)
 await verify_reserve_landing_picker(app)
 await verify_multiple_standards(app)
 await verify_editor_score_preview(app)
 await verify_terrain_rows(app)
 await verify_move_to_chapter(app)
 await verify_site_recruitment(app)
 await verify_route_arena_reuse(app)
 await verify_valley_roads_template(app)
 await verify_arena_previews(app)
 await verify_standards_through_enemy_phase(app)
 await verify_earlier_events_playtest(app)
 await verify_earlier_events_with_losses(app)
 await verify_guest_speakers()
 assert(FileAccess.get_file_as_string(app.save_path)==disk and app.game==installed)
 await Shutdown.dispose(app);await process_frame
 print("PASS: campaign JSON file transfer, draft library management, remembered playtest setup, campaign readiness, authored Hard bonuses, authored retry raiders, deployment comparison, authored formation previews, small deployment limits and save recovery, custom campaign atlas, terrain stroke undo, bulk terrain rows, editor dialogs at two viewport sizes, direct chapter reordering, continuous terrain strokes, connected terrain fill, placement moves and swaps, repeated placement copies, switching enemy difficulty groups, editor music, draft dialogue previews and simulated losses, multiple standards and exact resume, standard navigation and live progress, standards that follow route pins, route pins, war-table site terrain, war-table overlay, blank war-table chapter, framed Valley parchment, combat ink focus with full and skipped return, rising Valley landmarks, local war-table arena landmarks including Kingsroad and Windscar, authored route arenas, fading route seals, war-table landmark index and shared survey marks, Valley reveal sound cues, battlefield site markers, custom recruits, phase scenes, tile dialogue and reload, recruitment on battlefield sites, authored recruit starting equipment, live recruit art previews, 3D recruit preview and editor return, navigation between available sites, one-use field tonic caches, Valley landmark dialogue with revisited art, dialogue that follows route pins, timed reinforcements, chapter 32 saves, section dialogue, authored section relief, authored legacy stock and purchase persistence, authored loss recruits, authored loss dialogue, reproducible playtest setup, Valley carryover and resume, thirteen-chapter Valley template, built-in Hold the Valley Roads and both Signals in the Valley rule setups, 3D arena previews from Battle and Route, holding standards through an enemy phase, defense-triggered reserves, reserve stats in deployment previews, defense-triggered dialogue and exact resume, and single-battle tests")
 quit()
