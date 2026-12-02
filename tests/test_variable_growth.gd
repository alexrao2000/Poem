extends SceneTree

const Rules=preload("res://scripts/rules.gd")
const Draft=preload("res://scripts/campaign_draft.gd")
const Debug=preload("res://scripts/debug_experiments.gd")
const Shutdown=preload("helpers/game_shutdown.gd")

func _initialize():
 call_deferred("run")

func unit(game,id: String) -> Dictionary:
 return game.living("player").filter(func(member):return member.id==id)[0]

func stats(member: Dictionary) -> Dictionary:
 var result={}
 for stat in Rules.Growth.STATS:result[stat]=int(member[stat])
 return result

func run():
 var game=Rules.new()
 assert(Debug.start(game,"growth_study",Rules.DEFAULT_COMBAT_SEED))
 assert(game.trials.flags.variable_growth and game.action_saves)
 var ivo=unit(game,"ivo")
 var lyra=unit(game,"lyra")
 assert(game.can_heal(ivo,lyra) and ivo.xp==90)
 var save=game.decode_save_code(game.export_code("battle"))
 var original=stats(ivo)
 var combat_rng=game.rng.state
 assert(game.heal(ivo,lyra) and ivo.level==2 and ivo.xp==20)
 var rolled=stats(ivo)
 assert(game.rng.state==combat_rng,"Growth uses a separate deterministic source")
 var reopened=Rules.new()
 assert(reopened.restore_save(save)=="battle")
 assert(reopened.heal(unit(reopened,"ivo"),unit(reopened,"lyra")))
 assert(stats(unit(reopened,"ivo"))==rolled)
 assert(reopened.rng.state==combat_rng and reopened.run_id==game.run_id)
 assert(reopened.restore_save(game.decode_save_code(game.export_code("battle")))=="battle")
 assert(stats(unit(reopened,"ivo"))==rolled and unit(reopened,"ivo").level==2)
 assert(reopened.restore_save(save)=="battle")
 reopened.trials.flags.tactical_rewind=true
 reopened.rewind.begin_phase(reopened)
 assert(reopened.heal(unit(reopened,"ivo"),unit(reopened,"lyra")))
 assert(reopened.rewind.use(reopened))
 assert(unit(reopened,"ivo").xp==90 and reopened.heal(unit(reopened,"ivo"),unit(reopened,"lyra")))
 assert(stats(unit(reopened,"ivo"))==rolled)
 save.trials.flags.erase("variable_growth")
 assert(reopened.restore_save(save)=="battle" and not reopened.trials.flags.variable_growth)
 assert(reopened.heal(unit(reopened,"ivo"),unit(reopened,"lyra")))
 var fixed=stats(unit(reopened,"ivo"))
 assert(fixed.max_hp==original.max_hp+2 and fixed.speed==original.speed+1 and fixed.pow==original.pow+1)
 var outcomes={}
 for seed in 16:
  assert(Debug.start(reopened,"growth_study",seed))
  assert(reopened.heal(unit(reopened,"ivo"),unit(reopened,"lyra")))
  outcomes[JSON.stringify(stats(unit(reopened,"ivo")))]=true
 assert(outcomes.size()>1)
 assert(game.growth_rates(lyra).speed>game.growth_rates(unit(game,"oren")).speed)

 var draft=Draft.new()
 var stable_signature=draft.save_signature()
 draft.data.settings.erase("variable_growth")
 assert(draft.save_signature()==stable_signature and draft.structural_problem(draft.data).is_empty())
 draft.data.settings.variable_growth=true
 draft.data.recruits[0].growth_rates={"max_hp":200,"pow":0,"defense":100,"resistance":0,"speed":0}
 var imported=Draft.new()
 assert(imported.decode(draft.encode()).is_empty())
 var compiled=imported.compile()
 var authored=Rules.new(compiled.content)
 Draft.prepare_playtest(authored,compiled.settings,0,73,0)
 assert(authored.run_id==Rules.Growth.identity_for_seed(73))
 var member=authored.roster[0]
 var starting=stats(member)
 member.hp-=5
 var starting_hp=member.hp
 authored.award_xp(member,200)
 var gained=stats(member)
 assert(gained.max_hp==starting.max_hp+4 and member.hp==starting_hp+4 and gained.defense==starting.defense+2)
 assert(gained.pow==starting.pow and gained.speed==starting.speed and gained.resistance==starting.resistance)
 imported.data.recruits[0].growth_rates.speed=101
 assert(imported.structural_problem(imported.data).contains("growth rates"))

 var app=load("res://main.tscn").instantiate()
 app.settings_path="";app.save_path="/private/tmp/poem-test-growth-save.json"
 root.add_child(app);await process_frame
 app.game=game
 app.show_dossier(game.roster[0]);await process_frame
 var odds=app.ui.find_child("LevelGrowthOdds",true,false)
 assert(odds!=null and odds.text.contains("HP 180%"))
 app.game.trials.flags.variable_growth=false
 app.show_dossier(game.roster[0]);await process_frame
 assert(app.ui.find_child("LevelGrowthOdds",true,false)==null)
 app.campaign_draft=draft
 app.show_campaign_editor("title");await process_frame
 var editor=app.campaign_editor
 var tabs=editor.find_child("CampaignEditorTabs",true,false)
 tabs.current_tab=tabs.get_tab_idx_from_control(editor.find_child("Company",true,false))
 await process_frame
 var override=editor.find_child("EditorGrowthOverride",true,false)
 var speed=editor.find_child("EditorGrowth_speed",true,false)
 assert(override.button_pressed and speed.is_visible_in_tree())
 speed.value=83
 assert(draft.data.recruits[0].growth_rates.speed==83)
 override.button_pressed=false
 assert(not speed.is_visible_in_tree() and not draft.data.recruits[0].has("growth_rates"))
 override.button_pressed=true
 assert(speed.value==60 and draft.data.recruits[0].growth_rates.speed==60)
 await Shutdown.dispose(app)
 print("PASS: staged healing earns a level, seed and save preserve gains independently of combat, fixed mode retains its gains, authored odds round-trip and company records display the active rates")
 quit()
