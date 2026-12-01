extends SceneTree
const Rules=preload("res://scripts/rules.gd")
const Assists=preload("res://scripts/field_assists.gd")
func _initialize():call_deferred("run")

func run():
 var game=Rules.new();game.start_battle()
 var singer=game.units.filter(func(u):return u.id=="ivo")[0]
 var left=game.units.filter(func(u):return u.id=="lyra")[0]
 var right=game.units.filter(func(u):return u.id=="oren")[0]
 var far=game.units.filter(func(u):return u.id=="sera")[0]
 singer.x=3;singer.y=4
 left.x=2;left.y=4;right.x=4;right.y=4;far.x=3;far.y=6
 for ally in [left,right,far]:ally.acted=true;ally.moved=true
 assert(Assists.sing(game,singer).is_empty() and not singer.acted)
 game.trials.flags.rally_song=true;game.trials.flags.status_staves=true;singer.silenced=true
 assert(Assists.chorus(game,singer).is_empty())
 singer.erase("silenced")
 right.carried_by=left.id
 assert(Assists.chorus(game,singer)==[left])
 right.erase("carried_by")
 var job=right.job;right.job="Duelist"
 assert(right not in Assists.chorus(game,singer))
 right.job=job
 var listeners=Assists.sing(game,singer)
 assert(listeners.size()==2 and left in listeners and right in listeners and far.acted)
 assert(not left.moved and not right.acted and singer.acted and singer.sang_round)
 var saved=Rules.new()
 assert(saved.restore_save(game.save_data("battle").duplicate(true))=="battle")
 singer=saved.units.filter(func(u):return u.id=="ivo")[0]
 saved.begin_enemy_phase();saved.next_player_turn()
 for ally in saved.living("player"):ally.acted=ally.id!="ivo"
 assert(Assists.chorus(saved,singer).is_empty())
 saved.start_battle()
 singer=saved.units.filter(func(u):return u.id=="ivo")[0]
 left=saved.units.filter(func(u):return u.id=="lyra")[0]
 left.x=singer.x+1;left.y=singer.y;left.acted=true
 assert(left in Assists.chorus(saved,singer) and not singer.has("sang_round"))
 var audio=load("res://assets/audio/mill-round.wav")
 assert(audio is AudioStreamWAV and audio.stereo and audio.loop_mode==AudioStreamWAV.LOOP_DISABLED and audio.get_length()>2 and audio.get_length()<3)
 print("PASS: original two-part cue, group refresh, carried and performer exclusions, Silence, once per deployment and suspended battle")
 quit()
