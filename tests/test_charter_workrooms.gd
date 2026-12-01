extends SceneTree
const Draft=preload("res://scripts/campaign_draft.gd")
const Rules=preload("res://scripts/rules.gd")
const Scenery=preload("res://scripts/scenery.gd")
const Backdrop=preload("res://scripts/dialogue_backdrop.gd")
const Survivors=preload("res://scripts/story_survivors.gd")

func _initialize():call_deferred("run")

func run():
 var draft=Draft.new();draft.load_roads_between_template()
 var copy=Draft.new();assert(copy.decode(draft.encode()).is_empty())
 var built=copy.compile();var scenery=Scenery.new();scenery.batching_enabled=false
 for index in [16,24]:
  var archive=index==24
  var game=Rules.new(built.content);game.chapter=index;game.trials.flags.treasure=true
  game.deployed=["lyra","nell"];game.start_battle()
  var thief=game.living("player").filter(func(u):return u.job=="Duelist")[0]
  var site=game.Treasure.unopened(game)[0]
  var context=scenery.combat_context(game,thief,game.living("enemy")[0])
  assert(context.field_setting==("print_room" if archive else "grain_yard"))
  var arena=Node3D.new();root.add_child(arena);scenery.battle_landscape(arena,Vector3.ZERO,context)
  var room=arena.get_node("DrownedArchive" if archive else "KilnCourt")
  assert(room.get_node("PaintedLongView").material_override.get_shader_parameter("painting")==Backdrop.location_texture(game.info(),index,"opening"))
  if archive:assert(room.has_node("PrintingPress") and room.has_node("FloodedAisle"))
  arena.free()
  var later=25 if archive else 18
  var section="opening" if archive else "closing"
  var witness="little nick" if archive else "missing a toe"
  var mentions_witness=func(line):return witness in line.text
  assert(not Draft.Outcomes.lines(built.story,later,section,game.story_seen).any(mentions_witness))
  thief.x=site.position[0];thief.y=site.position[1]
  assert(game.Treasure.open_chest(game,thief,site))
  var saved=Rules.new(built.content);assert(saved.restore_save(game.save_data("battle").duplicate(true))=="battle")
  var lines=Draft.Outcomes.lines(built.story,later,section,saved.story_seen)
  var speaker="recruit_linnet" if archive else "recruit_meret"
  assert(lines.any(mentions_witness) and lines.any(func(line):return line.speaker==speaker))
  var absent=Survivors.resolve(lines,[speaker])
  assert(absent.any(mentions_witness) and not absent.any(func(line):return line.speaker==speaker))
 print("PASS: both authored rooms survive editor export, their physical battle stages use the dialogue paintings, and recovered evidence changes later scenes under permadeath")
 quit()
