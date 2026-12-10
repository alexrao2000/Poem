extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Shutdown=preload("helpers/game_shutdown.gd")
const MERET=Vector2i(10,7)
const SURGEON=Vector2i(12,4)
const SERA=Vector2i(14,4)

func _initialize():call_deferred("run")

func run():
 var app=load("res://main.tscn").instantiate()
 app.settings_path=""
 app.save_path="/private/tmp/poem-renewal-%s.json"%Time.get_ticks_usec()
 root.add_child(app)
 await process_frame
 var game=Rules.new(app.roads_between_campaign().content)
 assert(Debug.start(game,"kiln_renewal",718234))
 var opening=game.export_code("battle")
 assert(game.at(MERET).hp==14 and game.at(SURGEON).hp==6 and game.phase=="player")
 var forecast=game.forecast(game.at(SERA),game.at(SURGEON))
 assert(forecast.damage==15 and forecast.double,"The surgeon needs one more arrow after dressing the wound")
 game.begin_enemy_phase()
 assert(game.at(MERET).hp==14 and game.at(SURGEON).hp==16)
 assert(game.last_renewals=={game.at(SURGEON).id:10})
 var enemy_phase=game.export_code("battle")
 assert(game.import_code(enemy_phase)=="battle" and game.phase=="enemy")
 assert(game.last_renewals.is_empty() and game.at(SURGEON).hp==16,"Importing a committed phase must not heal again")
 game.next_player_turn()
 assert(game.at(MERET).hp==24 and game.at(SURGEON).hp==16)
 assert(game.last_renewals=={"recruit_meret":10})
 assert(game.wait_unit(game.at(MERET)) and game.rewind.use(game))
 assert(game.at(MERET).hp==24 and game.at(SURGEON).hp==16 and game.last_renewals.is_empty())
 verify_limits(game,opening)

 assert(game.import_code(opening)=="battle")
 app.game=game
 app.preferences.values.combat="map"
 app.make_map()
 app.show_battle()
 app.click_tile(MERET)
 assert(app.side.get_node("UnitConditions").text.contains("Renewal"))
 var seen={}
 var collect=func():
  for cue in app.ui.find_children("RenewalCue*","Label",true,false):
   var id: String=cue.get_meta("unit_id")
   if seen.has(id):continue
   seen[id]=cue.text
   var committed=JSON.parse_string(FileAccess.get_file_as_string(app.campaign_save_path()))
   assert(committed.units.any(func(unit):return unit.id==id and unit.hp==(24 if id=="recruit_meret" else 16)))
 process_frame.connect(collect)
 await app.end_turn()
 process_frame.disconnect(collect)
 assert(seen=={game.at(SURGEON).id:"Renewal +10","recruit_meret":"Renewal +10"})
 assert(game.at(MERET).hp==24 and game.at(SURGEON).hp==16 and game.turn==2)
 await process_frame
 assert(app.ui.find_children("RenewalCue*","Label",true,false).is_empty())
 await Shutdown.dispose(app)
 print("PASS: phase renewal on both sides, forecast breakpoint, live cues, restored phase HP, Recall, assigned skills, carried patients and Wither")
 quit()

func verify_limits(game,opening: String):
 assert(game.import_code(opening)=="battle")
 var previous=game.save_data("battle").duplicate(true)
 previous.trials.flags.erase("renewal")
 previous.rewind.opening.trials.flags.erase("renewal")
 assert(game.restore_save(previous)=="battle" and not game.trials.flags.renewal)
 game.begin_enemy_phase()
 game.next_player_turn()
 assert(game.at(MERET).hp==14 and game.at(SURGEON).hp==6 and game.last_renewals.is_empty())
 game.trials.flags.skill_assignment=true
 var member=game.roster.filter(func(unit):return unit.id=="recruit_meret")[0]
 for skill in member.get("assigned_skills",[]).duplicate():
  assert(game.Skills.toggle(game,member,skill))
 assert(game.Skills.toggle(game,member,"renewal"))
 var meret=game.at(MERET)
 meret.assigned_skills=member.assigned_skills.duplicate()
 game.trials.flags.status_staves=true
 game.Conditions.apply_wither(meret,int(meret.max_hp))
 game.next_player_turn()
 assert(meret.max_hp==39 and meret.hp==21 and game.last_renewals=={"recruit_meret":7})
 meret.hp=37
 game.next_player_turn()
 assert(meret.hp==39 and game.last_renewals=={"recruit_meret":2})
 meret.hp=0
 game.DeathDoor.fall(game,meret)
 game.next_player_turn()
 assert(game.DeathDoor.downed(meret) and meret.hp==0 and game.last_renewals.is_empty())

 assert(game.import_code(opening)=="battle")
 meret=game.at(MERET)
 game.trials.flags.pair_up=true
 var lyra=game.at(Vector2i(13,7))
 game.FieldAssists.place(game,meret,Vector2i(12,7))
 assert(game.Pair.join(game,meret,lyra))
 game.next_player_turn()
 assert(meret.hp==14 and game.last_renewals.is_empty())
