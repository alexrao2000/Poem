extends RefCounted
## A practice exchange uses loaned weapons and an isolated combat state.

const PARTNERS={"sword":"Corsair","lance":"Vanguard","axe":"Knight","bow":"Ranger","magic":"Arcanist"}
const KEEPERS={"sword":"Duelist","lance":"Knight","axe":"Corsair","bow":"Ranger","magic":"Arcanist"}
const OUTCOMES=["win","draw","loss"]
const COURT=["...........","....#...#..","...........","..ppppppp..","..ppppppp..","...........","..........."]

static func available(game,member: Dictionary) -> bool:
 return game.trials.flags.camp_sparring and not game.completed and game.units.is_empty() and not game.sparring_receipts.has(str(game.chapter)) \
  and game.available().any(func(recruit):return is_same(recruit,member)) and member.hp>0 and member.level<game.MAX_LEVEL and PARTNERS.has(member.weapon)

static func can_wager(game) -> bool:
 return game.trials.flags.forging and game.Workshop.ingots(game)>0

static func prepare(game,member: Dictionary,wager: bool) -> Dictionary:
 if not available(game,member) or (wager and not can_wager(game)):return {}
 var ring=game.get_script().new(game.content)
 ring.rng.seed=hash("camp-bout|%s|%d|%s|%s"%[game.run_id,game.chapter,member.id,str(wager)])
 ring.chapter=game.chapter
 ring.content.chapters[ring.chapter]={"title":"Practice court","map":COURT,"objective":"rout","objective_position":[8,2],"extra_standards":[[4,2]],"deployment":1,"boss":"Ring keeper","enemies":[],"environment":"castle","field_setting":"measures_court","score_theme":game.info().get("score_theme","standard")}
 ring.ridges_by_chapter.erase(ring.chapter)
 var pupil=member.duplicate(true)
 pupil.team="player";pupil.x=4;pupil.y=4;pupil.hp=pupil.max_hp;pupil.acted=false;pupil.moved=false
 pupil.item=game.DEFAULT_ITEMS[pupil.weapon]
 var distance=int(ring.item_for(pupil).min_range)
 var opponent_job=KEEPERS[pupil.weapon] if wager else PARTNERS[pupil.weapon]
 var opponent=ring.build_enemy({"job":opponent_job,"position":[4+distance,4],"level":pupil.level},1)
 opponent.name="Guild keeper" if wager else "Yard partner"
 opponent.max_hp=pupil.max_hp;opponent.hp=pupil.max_hp
 for stat in ["pow","defense","resistance","speed"]:
  var rating=int(pupil.get(stat,ring.resistance_for(pupil)))
  var adjustment=(1 if stat=="speed" else 0) if wager else -2
  opponent[stat]=clampi(rating+adjustment,0,game.STAT_CAPS[stat])
 ring.units=[pupil,opponent]
 return {"ring":ring,"pupil":pupil,"opponent":opponent}

static func finish(game,member: Dictionary,wager: bool) -> Dictionary:
 var bout=prepare(game,member,wager)
 if bout.is_empty():return {}
 var pupil=bout.pupil;var opponent=bout.opponent
 bout.starting_hp={pupil.id:pupil.hp,opponent.id:opponent.hp}
 bout.events=bout.ring.combat(pupil,opponent)
 if bout.events.is_empty():return {}
 var result="win" if pupil.hp>opponent.hp else "loss" if pupil.hp<opponent.hp else "draw"
 var earned=30 if wager else 25
 if result=="draw":earned=10
 if result=="loss":earned=0
 if int(member.level)==game.MAX_LEVEL-1:earned=mini(earned,100-int(member.xp))
 game.award_xp(member,earned)
 var receipt={"recruit":member.id,"result":result,"wager":wager}
 game.sparring_receipts[str(game.chapter)]=receipt
 bout.result=result;bout.xp=earned;bout.ingots=receipt_ingots(receipt)
 return bout

static func receipt_ingots(receipt: Dictionary) -> int:
 if not receipt.wager:return 0
 return 1 if receipt.result=="win" else -1 if receipt.result=="loss" else 0

static func ingot_balance(game) -> int:
 var net=0
 for receipt in game.sparring_receipts.values():net+=receipt_ingots(receipt)
 return net

static func valid(game,receipts,chapter: int) -> bool:
 if not receipts is Dictionary or receipts.size()>chapter+1:return false
 for key in receipts:
  if not key is String or not key.is_valid_int() or key!=str(int(key)) or int(key)<0 or int(key)>chapter:return false
  var receipt=receipts[key]
  if not receipt is Dictionary or receipt.size()!=3 or not receipt.get("wager") is bool:return false
  if not game.recruit_templates.has(receipt.get("recruit")) or receipt.get("result") not in OUTCOMES:return false
 return true
