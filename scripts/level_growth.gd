extends RefCounted

const STATS={"max_hp":"HP","pow":"Power","defense":"Defense","resistance":"Resistance","speed":"Speed"}
# HP can gain a second point. The other stats cap each gain at one point.
const BY_CLASS={
	"Vanguard":[180,70,60,45,60],
	"Knight":[195,70,85,35,35],
	"Ranger":[160,65,45,45,80],
	"Arcanist":[145,85,35,75,60],
	"Warden":[155,60,50,80,55],
	"Rider":[180,65,60,45,65],
	"Corsair":[195,85,50,30,55],
	"Duelist":[150,65,45,50,90],
}

static func identity_for_seed(seed_value: int) -> String:
	return ("poem-growth-study:%d"%seed_value).sha256_text().left(24)

static func rates(job: String,overrides: Dictionary={}) -> Dictionary:
	if not overrides.is_empty():return overrides
	var profile=BY_CLASS.get(job,BY_CLASS.Vanguard)
	var result={}
	var index=0
	for stat in STATS:
		result[stat]=profile[index]
		index+=1
	return result

static func gains(run_id: String,unit: Dictionary,chances: Dictionary) -> Dictionary:
	# Each level has five independent draws. Replaying it uses the same draws,
	# leaving the turn order, combat RNG and other recruits' gains independent.
	var digest=("poem-growth-v1|%s|%s|%d"%[run_id,unit.id,int(unit.level)]).sha256_text()
	var result={}
	var index=0
	for stat in STATS:
		var chance=int(chances[stat])
		var roll=digest.substr(index*8,8).hex_to_int()%100
		@warning_ignore("integer_division")
		result[stat]=chance/100+(1 if roll<chance%100 else 0)
		index+=1
	return result
