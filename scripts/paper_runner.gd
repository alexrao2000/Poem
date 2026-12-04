extends RefCounted
## A temporary ally which can scout and use the Folio's inkwells.
const ID="paper_runner"
const SIGHT=2
const ADJACENT=[Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT]
const FORM={
 "id":ID,"name":"Paper runner","team":"player","job":"Warden","weapon":"staff",
 "item":"field_staff","color":"eacb8e","max_hp":1,"pow":0,"defense":0,
 "resistance":0,"speed":5,"move":4,"reach":1,"level":1,"xp":0,"potions":0,
}
const STATE=["x","y","hp","acted","moved","move_origin","guided","field_rally","warded","silenced","asleep","frozen","exposed","venom_turns","fatigue"]

static func is_runner(unit: Dictionary) -> bool:
 return unit.get("id","")==ID

static func targets(game,caster: Dictionary) -> Dictionary:
 if not game.trials.flags.paper_runners or game.info().get("field_setting","")!="storybook":return {}
 if game.phase!="player" or caster.team!="player" or caster.job!="Warden" or caster not in game.units or not game.can_act(caster) or game.Conditions.muted(game,caster):return {}
 if game.units.any(is_runner) or game.units.size()+game.evacuated.size()>=64:return {}
 var bounds=Rect2i(Vector2i.ZERO,game.board_size())
 var fog=game.Fog.active(game)
 var sight=game.Fog.sight(game) if fog else {}
 var occupied=game.occupied_tiles()
 for site in game.Civilians.active(game):occupied[game.Civilians.position(game,site)]=true
 var result={}
 for offset in ADJACENT:
  var tile=game.pos(caster)+offset
  if bounds.has_point(tile) and not occupied.has(tile) and game.terrain_profile(tile).move>0 and (not fog or sight.has(tile)):
   result[tile]=[]
 return result

static func fold(game,caster: Dictionary,tile: Vector2i) -> bool:
 if not targets(game,caster).has(tile) or not game.wait_unit(caster):return false
 var unit=FORM.duplicate()
 unit.merge({"hp":1,"x":tile.x,"y":tile.y,"acted":false,"moved":false})
 game.units.append(unit)
 return true

static func valid(data: Dictionary,level: Dictionary,unit: Dictionary) -> bool:
 if data.stage!="battle" or level.get("field_setting","")!="storybook":return false
 if not FORM.keys().all(func(key):return unit.get(key)==FORM[key]):return false
 return unit.keys().all(func(key):return FORM.has(key) or key in STATE)
