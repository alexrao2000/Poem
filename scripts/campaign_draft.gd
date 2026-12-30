extends RefCounted
## A draft uses stable chapter keys. Only its compiled copy uses runtime indices.
const Rules=preload("res://scripts/rules.gd")
const Outcomes=preload("res://scripts/story_outcomes.gd")
const CharterArt=preload("res://scripts/charter_art.gd")
const Settings=preload("res://scripts/campaign_settings.gd")
const Supports=preload("res://scripts/supports.gd")
const Trials=preload("res://scripts/campaign_trials.gd")
const Valley=preload("res://scripts/world_map_battle.gd")
const Tactics=preload("res://scripts/tactics.gd")
const Atlas=preload("res://scripts/campaign_atlas.gd")
const DialogueArtwork=preload("res://scripts/dialogue_backdrop.gd")
const FORMAT="poem-campaign"
const PortraitImage=preload("res://scripts/campaign_portrait.gd")
const MapSprite=preload("res://scripts/campaign_sprite.gd")
const PLAYTEST_FORMAT="poem-campaign-playtest"
const PLAYTEST_VERSION=1
const VERSION=1
const MAX_CHAPTERS=32
const MAX_CUSTOM_RECRUITS=16
const MAX_GUEST_SPEAKERS=12
const MAX_PHASE_SCENES=8
const PHASE_SCENE_WEATHER={"":"Any weather","rain":"Scheduled rain","snow":"Scheduled snow"}
const MAX_SITE_SCENES=20
const SITE_NAME_LIMIT=40
const MAX_EXTRA_STANDARDS=5
const MAX_ENEMY_PLACEMENTS=24
const MAX_DEPLOYMENTS=Rules.MAX_DEPLOYMENTS
const MAX_ROUTE_NOTE=240
const ROADS_BETWEEN_PRIOR_RELEASE={
 "signature":"090514d1d0d02955c7d461de4f37010638669873bd4dfa2b62fb1fc35670aecd",
 "chapter_count":13}
const BINDERS_FOLIO_PRIOR_RELEASE={
 "signature":"ed6ffb3374ec2d2d992431aa244186d6cd55244c21373ffbbb5fbc3ce432d89f",
 "chapter_count":2}
const TERRAIN_UNDO_LIMIT=32
const SECTION_SCENES={"relief":"Relief arrivals","retreat":"Withdrawal","memorial":"Memorial"}
const MAX_DRAFT_LENGTH=1000000
const FIELD_SETTINGS=["standard","bent_mile","canal","charter_steps","grain_yard","lantern_quay","lowwater_camp","measures_court","mill_gate","night_beacon","print_room","scribe_close","storybook"]
const ENVIRONMENTS=["village","river","forest","abbey","road","harbor","mountain","aqueduct","observatory","furnace","castle","engine"]
const OBJECTIVES=["rout","boss","seize","survive","defend"]
const STRATEGIES=Rules.ENEMY_STRATEGIES
const ROUTE_TERRAIN=["p","=","f","h","o","+"]
const RECRUIT_STATS={"hp":[1,900],"pow":[0,200],"defense":[0,200],"resistance":[0,200],"speed":[0,200],"move":[1,20]}
const EQUIPMENT_TUNING={
 "might":{"label":"Might","minimum":0,"maximum":40},
 "hit":{"label":"Hit bonus","minimum":-100,"maximum":100},
 "crit":{"label":"Critical bonus","minimum":0,"maximum":100},
 "heal":{"label":"Healing","minimum":0,"maximum":60},
 "weight":{"label":"Weight","minimum":0,"maximum":30},
 "uses":{"label":"Durability","minimum":1,"maximum":60},
 "required_rank":{"label":"Required rank","minimum":0,"maximum":5},
}
const LEVEL_FIELDS=["title","place","intro","outro","tactical_brief","hard_brief","map","route_position","environment","score_theme",
 "objective","objective_position","turn_limit","deployment_positions","enemies","hard_enemies","presentation","enemy_level","hard_bonuses","site_scenes","extra_standards","route_arena","hold_enemy_phase","hold_enemy_phases","reveal_position","dispatch","field_setting","exits","flood","rain","snow","crosswinds","nightfall_turn","ridges","march_fork","press_facing","training_seals","camp_experience_award","lighting","fog_enabled","fog_range","force_dismount","ally_talks","anchor_network","ally_reserves","commander_withdrawal"]
const MIN_BOARD=Vector2i(6,5)
const MAX_BOARD=Vector2i(48,36)

var templates: Dictionary
var base_story: Dictionary
var base_trial_scenes: Dictionary
var base_profiles: Dictionary
var equipment: Array
var music_ids: Array
var terrain_history={}
var data: Dictionary:
 set(value):
  data=value
  terrain_history.clear()
var dirty=false
var atlas_source=""
var atlas_texture: ImageTexture
var transferred_editor_state={}

func _init():
 templates=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
 base_story=JSON.parse_string(FileAccess.get_file_as_string("res://data/story.json"))
 base_trial_scenes=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign_trial_scenes.json"))
 base_profiles=JSON.parse_string(FileAccess.get_file_as_string("res://data/characters.json"))
 equipment=JSON.parse_string(FileAccess.get_file_as_string("res://data/equipment.json"))
 var themes=JSON.parse_string(FileAccess.get_file_as_string("res://assets/audio/themes.json"))
 music_ids=themes.profiles.map(func(profile):return profile.id)
 data=new_document(true)

func new_document(stock: bool) -> Dictionary:
 var result={"format":FORMAT,"version":VERSION,"title":"Poem" if stock else "Untitled campaign",
  "chapters":[],"recruits":[],"bonds":[],"opening_company":["lyra","oren","sera","ivo"],"settings":{"permadeath":false}}
 for setting in Settings.SWITCHES:result.settings[setting.key]=false
 if stock:
  for index in templates.chapters.size():
   var source=templates.chapters[index]
   var level={}
   for field in LEVEL_FIELDS:
    if source.has(field):level[field]=source[field]
   level=level.duplicate(true)
   level.enemies[0].name=source.boss
   level.hard_enemies=level.get("hard_enemies",[])
   level.score_theme=level.get("score_theme","standard")
   level.presentation="battlefield"
   var story=base_story.chapters[index]
   var opens_section=templates.section_starts.any(func(value):return int(value)==index)
   result.chapters.append({"key":"chapter_%02d"%(index+1),"source":index,"section":opens_section,
    "level":level,"opening":story.opening,"closing":story.closing})
   if source.has("exchanges"):result.chapters[-1].exchanges=source.exchanges
   if source.has("phase_scenes"):result.chapters[-1].phase_scenes=source.phase_scenes
   if story.has("outcomes"):
    var key=result.chapters[-1].key
    result.chapters[-1].outcomes=story.outcomes.map(func(beat):return beat.merged({"chapter":key}))
   if opens_section:result.chapters[-1].section_scenes=section_scene_defaults(index)
 else:
  result.chapters.append({"key":"chapter_01","source":-1,"section":true,"level":blank_level(),"opening":[],"closing":[],"section_scenes":{}})
 if stock:result.bonds=stock_bonds(result.chapters)
 for recruit in templates.roster:
  var join=int(recruit.join)
  var chapter_key=result.chapters[join].key if join<result.chapters.size() else ""
  var stats={}
  for field in RECRUIT_STATS:stats[field]=recruit[field]
  result.recruits.append({"id":recruit.id,"name":recruit.name,"bio":recruit.bio,"chapter":chapter_key,
   "job":recruit.job,"stats":stats,"ending":base_profiles[recruit.id].get("ending",recruit.bio)})
  for field in ["family_elder","family_note"]:
   if recruit.has(field):result.recruits[-1][field]=recruit[field]
 return result.duplicate(true)

func section_scene_defaults(source: int) -> Dictionary:
 var definitions={}
 for kind in SECTION_SCENES:
  var key=kind+"_"+str(source)
  if base_trial_scenes.has(key):
   definitions[kind]={"title":Trials.SCENE_TITLES.get(key,SECTION_SCENES[kind]),"lines":base_trial_scenes[key].duplicate(true)}
 return definitions

func stock_bonds(chapters: Array) -> Array:
 var bonds=Supports.new().entries
 for bond in bonds:
  bond.chapters=bond.chapters.map(func(index):return chapters[mini(int(index),chapters.size()-1)].key)
 return bonds

func bond_members() -> Array:
 var members=data.recruits.map(func(person):return person.id)
 members.append_array(templates.legacy_recruits.map(func(legacy):return legacy.unit.id))
 return members

func add_recruit(source: Dictionary,arrival: String) -> int:
 if data.recruits.size()>=templates.roster.size()+MAX_CUSTOM_RECRUITS:return -1
 var ids=data.recruits.map(func(person):return person.id)
 var number=1
 while "recruit_%02d"%number in ids:number+=1
 var recruit=source.duplicate(true)
 recruit.id="recruit_%02d"%number
 CharterArt.assign(recruit,CharterArt.identity(source))
 recruit.erase("family_elder");recruit.erase("family_note")
 recruit.erase("epilogue_event")
 recruit.name="New recruit";recruit.bio="";recruit.ending="";recruit.chapter=arrival
 data.recruits.append(recruit)
 return data.recruits.size()-1

func add_guest_speaker() -> Dictionary:
 var guests=data.get("guest_speakers",[])
 if guests.size()>=MAX_GUEST_SPEAKERS:return {}
 var ids=guests.map(func(person):return person.id)
 var number=1
 while "guest_%02d"%number in ids:number+=1
 var guest={"id":"guest_%02d"%number,"name":"Guest speaker"}
 guests.append(guest);data.guest_speakers=guests
 return guest

func remove_guest_speaker(guest: Dictionary) -> bool:
 var guests=data.get("guest_speakers",[])
 var index=guests.find_custom(func(person):return is_same(person,guest))
 if index<0 or recruit_in_use(guest.id):return false
 guests.remove_at(index)
 if guests.is_empty():data.erase("guest_speakers")
 return true

func recruit_in_use(id: String) -> bool:
 if id in data.opening_company or data.recruits.any(func(person):return person.get("family_elder")==id):return true
 for bond in data.get("bonds",[]):
  if id in bond.members:return true
  for scene in bond.scenes:
   if dialogue_uses(scene.lines,id):return true
 for arrival in data.get("legacy_arrivals",[]):
  if arrival.id==id or dialogue_uses(arrival.lines,id):return true
 for chapter in data.chapters:
  if id in chapter.get("relief_company",[]):return true
  if chapter.level.get("ally_reserves",[]).any(func(order):return order.recruit==id):return true
  if dialogue_uses(chapter.opening,id) or dialogue_uses(chapter.closing,id):return true
  for enemy in chapter.level.enemies+chapter.level.get("hard_enemies",[]):
   if enemy.get("portrait_guest")==id:return true
   if enemy.has("parley") and (id in [enemy.parley.recruit,enemy.parley.speaker] or dialogue_uses(enemy.parley.lines,id)):return true
  if chapter.get("exchanges",[]).any(func(exchange):return exchange.recruit==id):return true
  for talk in chapter.level.get("ally_talks",[]):
   if id in talk.members or dialogue_uses(talk.lines,id):return true
  if chapter.get("outcomes",[]).any(func(beat):return dialogue_uses(beat.lines,id)):return true
  for scene in chapter.get("phase_scenes",[])+chapter.level.get("site_scenes",[]):
   if scene.get("recruit","")==id or dialogue_uses(scene.lines,id) or dialogue_uses(scene.get(Rules.ReserveOrders.LATE_DIALOGUE,[]),id):return true
   var visits=Rules.personal_visits(scene)
   if visits.has(id) or visits.values().any(func(lines):return dialogue_uses(lines,id)):return true
   if dialogue_uses(scene.get("escort",{}).get("refuge",{}).get("lines",[]),id):return true
  for scene in chapter.get("section_scenes",{}).values():
   if dialogue_uses(scene.lines,id):return true
 return false

static func dialogue_uses(lines: Array,id: String) -> bool:
 for line in lines:
  if line.speaker==id or id in line.get("requires",[]) or dialogue_uses(line.get("when_absent",[]),id):return true
 return false

func blank_level() -> Dictionary:
 var rows=[]
 for _i in 10:rows.append("..............")
 return {"title":"New chapter","place":"The valley","intro":"","outro":"","tactical_brief":"",
  "map":rows,"route_position":[.5,.5],"environment":"road","score_theme":"standard","presentation":"battlefield",
  "objective":"seize","objective_position":[11,4],"turn_limit":6,
  "deployment_positions":[[1,3],[1,4],[1,5],[2,3],[2,4],[2,5]],
  "enemies":[{"position":[11,4],"job":"Vanguard","ai":"guard","name":"Garrison commander"},
   {"position":[9,4],"job":"Ranger","ai":"sentry","name":"Garrison scout"}],"hard_enemies":[]}

func encode(editor_state: Dictionary={}) -> String:
 if not editor_state.is_empty():
  return JSON.stringify({"format":PLAYTEST_FORMAT,"version":PLAYTEST_VERSION,"document":data,"editor":editor_state},"",true,true)
 return JSON.stringify(data,"  ",true,true)

func import_recruit_portrait(recruit: Dictionary,source: PackedByteArray) -> String:
 return import_recruit_art(recruit,source,"portrait_image",PortraitImage,"portrait")

func import_recruit_sprite(recruit: Dictionary,source: PackedByteArray) -> String:
 return import_recruit_art(recruit,source,"sprite_image",MapSprite,"sprite sheet")

func import_recruit_art(recruit: Dictionary,source: PackedByteArray,field: String,codec: Script,label: String) -> String:
 if not data.recruits.any(func(person):return is_same(person,recruit)):return "The selected recruit is no longer in this draft."
 return import_character_art(recruit,source,field,codec,label)

func import_guest_portrait(guest: Dictionary,source: PackedByteArray) -> String:
 return import_guest_art(guest,source,"portrait_image",PortraitImage,"portrait")

func import_guest_sprite(guest: Dictionary,source: PackedByteArray) -> String:
 return import_guest_art(guest,source,"sprite_image",MapSprite,"sprite sheet")

func import_guest_art(guest: Dictionary,source: PackedByteArray,field: String,codec: Script,label: String) -> String:
 if not data.get("guest_speakers",[]).any(func(person):return is_same(person,guest)):return "The selected speaker is no longer in this draft."
 return import_character_art(guest,source,field,codec,label)

func import_character_art(person: Dictionary,source: PackedByteArray,field: String,codec: Script,label: String) -> String:
 var packed=codec.pack(source)
 if packed.has("error"):return packed.error
 var previous=person.get(field,"")
 person[field]=packed.encoded
 if encode().length()<=MAX_DRAFT_LENGTH:return ""
 if previous.is_empty():person.erase(field)
 else:person[field]=previous
 return "The "+label+" would make the campaign file too large."

func decode(raw: String) -> String:
 if raw.length()>MAX_DRAFT_LENGTH:return "This campaign document is too large."
 var parser=JSON.new()
 if parser.parse(raw)!=OK:return "JSON line %d. %s"%[parser.get_error_line(),parser.get_error_message()]
 var document=parser.data
 var editor_state={}
 if document is Dictionary and document.get("format")==PLAYTEST_FORMAT:
  if not integer(document.get("version"),PLAYTEST_VERSION,PLAYTEST_VERSION):return "This playtest setup uses a different file version."
  editor_state=document.get("editor") if document.get("editor") is Dictionary else {}
  document=document.get("document")
  if not valid_playtest_setup(editor_state):return "The playtest file needs a chapter, seed, and retry pressure."
 var issue=structural_problem(document)
 if not issue.is_empty():return issue
 if not editor_state.is_empty() and not document.chapters.any(func(chapter):return chapter.key==editor_state.chapter):
  return "The playtest chapter is missing from this campaign."
 data=document
 transferred_editor_state=editor_state
 return ""

func valid_playtest_setup(editor_state: Dictionary) -> bool:
 var setup=editor_state.get("setup")
 return editor_state.get("chapter") is String and setup is Dictionary and setup.get("fixed_seed") is bool \
  and integer(setup.get("seed"),0,2147483647) and integer(setup.get("pressure"),0,10)

func index_for(key: String) -> int:
 return data.chapters.find_custom(func(chapter):return chapter.key==key)

func recruits_before_chapter(index: int) -> Array:
 return data.recruits.filter(func(person):
  var arrival=index_for(person.chapter)
  return person.id!="lyra" and arrival>=0 and arrival<index)

func route_note(index: int) -> String:
 var chapter=data.chapters[index]
 var level=chapter.level
 if level.has("route_note"):return level.route_note.strip_edges()
 if chapter.source<0 or data.has("route_atlas"):return ""
 var original=templates.chapters[int(chapter.source)]
 if original.place!=level.place or Valley.route_tile(original.route_position)!=Valley.route_tile(level.route_position):return ""
 return original.get("route_note","")

func route_texture() -> Texture2D:
 if not data.has("route_atlas"):
  atlas_source="";atlas_texture=null
  return null
 if not cache_route_atlas(data.route_atlas):return null
 return atlas_texture

func cache_route_atlas(encoded) -> bool:
 if not encoded is String:return false
 if atlas_texture!=null and atlas_source==encoded:return true
 var picture=Atlas.unpack(encoded)
 if picture==null:return false
 picture.generate_mipmaps()
 atlas_texture=ImageTexture.create_from_image(picture)
 atlas_source=encoded
 return true

func next_chapter_key() -> String:
 var number=1
 while index_for("chapter_%02d"%number)>=0:number+=1
 return "chapter_%02d"%number

func insert_chapter(after: int,copy_current: bool,valley_table=false) -> int:
 if data.chapters.size()>=MAX_CHAPTERS:return -1
 var record={"source":-1,"section":false,"level":blank_level(),"opening":[],"closing":[]}
 if valley_table:
  record.level=Valley.chapter(templates.chapters)
  record.opening=[{"speaker":"lyra","text":"Pull the seals off the chart. I want to see every road into the capital."},
   {"speaker":"oren","text":"We drew those crossings at the same scale. Put a company on each road and see where they can meet."}]
  record.closing=[{"speaker":"lyra","text":"The capital’s road is open. Send word to every company still on the map."}]
  record.phase_scenes=[{"id":"capital_standard","turn":3,"phase":"player","lines":[
   {"speaker":"oren","text":"From the abbey road you can see both banks. Keep the crossings open behind us."},
   {"speaker":"lyra","text":"When we raise the standard, every company in the valley will know which road to take."}]}]
 if copy_current:
  record=data.chapters[after].duplicate(true)
  record.level.title+=" (copy)"
  record.section=false
 record.key=next_chapter_key()
 if copy_current:
  for beat in record.get("outcomes",[]):
   if beat.chapter==data.chapters[after].key:beat.chapter=record.key
 data.chapters.insert(after+1,record)
 return after+1

func copy_saved_chapter(after: int,chapters: Array,source: int) -> Dictionary:
 if data.chapters.size()>=MAX_CHAPTERS:return {"error":"This campaign already has %d chapters."%MAX_CHAPTERS}
 if source<0 or source>=chapters.size() or after<0 or after>=data.chapters.size():
  return {"error":"Choose a saved chapter and a destination in the current draft."}
 var record=chapters[source].duplicate(true)
 var original: String=record.key
 record.key=next_chapter_key()
 for beat in record.get("outcomes",[]):
  if beat.chapter==original:beat.chapter=record.key
  if beat.get("guard",{}).get("standard","")==original:beat.guard.standard=record.key
 for scene in record.level.get("site_scenes",[]):
  if scene.get("route_key","")==original:scene.route_key=record.key
 var pins=record.level.get("extra_standard_pins",[])
 if original in pins:pins[pins.find(original)]=record.key
 var index=after+1
 var candidate=data.duplicate()
 candidate.chapters=data.chapters.duplicate()
 candidate.chapters.insert(index,record)
 var issue=structural_problem(candidate)
 if not issue.is_empty():return {"error":issue}
 data=candidate
 return {"index":index}

func insert_blank_war_table(after: int) -> int:
 var index=insert_chapter(after,false)
 if index<0:return index
 var level=data.chapters[index].level
 level.title="New war-table chapter"
 level.place="War table"
 level.presentation="valley_table"
 level.score_theme="valley"
 resize_map(level,Vector2i(Valley.WIDTH,Valley.HEIGHT))
 paint(level,Vector2i(level.objective_position[0],level.objective_position[1]),"o")
 return index

func load_poem_template(valley: bool):
 data=new_document(true)
 if valley:
  data.title="Poem · The Roads Between"
  var stage=insert_chapter(data.chapters.size()-2,false,true)
  data.chapters[stage].level.site_scenes=Valley.route_dialogue(data.chapters.slice(0,stage))

func load_roads_between_template():
 load_poem_template(true)
 data.chapters[index_for("chapter_03")].level.rain={"first":2,"length":3,"shrouds_sight":true}
 var crown=data.chapters[index_for("chapter_11")]
 var reflector=JSON.parse_string(FileAccess.get_file_as_string("res://data/crown_reflector.json"))
 var scullery_lamp=JSON.parse_string(FileAccess.get_file_as_string("res://data/crown_scullery_lamp.json"))
 crown.level.fog_enabled=true
 crown.level.site_scenes.append_array([reflector,scullery_lamp])
 crown.level.tactical_brief+=" In fog, the scullery lamp lights the larder approach. The garden reflector can scout the moat or the palace gate."
 crown.level.hard_brief="The Outer palace relief uses the east stair on enemy phase six. If the vent crew escaped Reddeep, the cooks send it to the west road instead."
 for beat in crown.outcomes:
  if beat.event=="quench_workers":
   beat.signal=reflector.id
   beat.lines.append({"speaker":"narrator","text":"The porter leaves the garden lantern trained on the new crossing. One pull on the handle turns the light back on the palace gate."})
  if beat.event=="vent_crew":
   beat.signal=scullery_lamp.id
   beat.reserve_route={"name":"Outer palace relief","position":[4,8],"turn":6}
   beat.lines.append({"speaker":"narrator","text":"The cooks hang a lamp above the scullery door. Under its light they chalk a second message. The relief captain is to look for the missing shift on the west road."})
 var survey=JSON.parse_string(FileAccess.get_file_as_string("res://data/valley_table.json"))
 var valley_index=index_for("chapter_13")
 var valley=data.chapters[valley_index]
 valley.level.merge(survey.level,true)
 valley.level.site_scenes.append_array(survey.sites)
 for scene in valley.level.site_scenes:
  if scene.has("route_key"):scene.position=site_position(valley_index,scene)
 valley.opening=survey.opening
 valley.closing=survey.closing
 valley.outcomes=survey.outcomes
 valley.phase_scenes=survey.phase_scenes
 data.chapters[index_for("chapter_12")].outcomes.append(survey.engine_opening)
 var expansion=JSON.parse_string(FileAccess.get_file_as_string("res://data/common_charter.json"))
 data.chapters.append_array(expansion.chapters)
 data.recruits.append_array(expansion.recruits)
 data.bonds.append_array(expansion.bonds)

func load_storybook_template(include_opening_crossing=true):
 data=new_document(false)
 data.title="The Unwritten Road"
 data.settings.fog=true;data.settings.engineering=true
 var tome=JSON.parse_string(FileAccess.get_file_as_string("res://data/the_unwritten_road.json"))
 var endings=tome.epilogues
 var crossing=tome.opening_crossing
 tome.erase("epilogues")
 tome.erase("opening_crossing")
 data.chapters[0].merge(tome,true)
 if include_opening_crossing:
  var first=data.chapters[0]
  add_folio_opening_crossing(first.level,crossing)
  first.level.tactical_brief=crossing.fork_brief
  first.opening[1].text=crossing.hint
  first.opening[1].when_absent[0].text=crossing.hint
 for recruit in data.recruits:
  if endings.has(recruit.id):recruit.ending=endings[recruit.id]
 return crossing

func add_folio_opening_crossing(level: Dictionary,crossing: Dictionary,fork=true):
 for coords in crossing.blot:paint(level,Rules.Winch.point(coords),"~")
 var well: Dictionary=crossing.well.duplicate(true)
 level.site_scenes.append(well)
 if not fork:return
 var grove: Dictionary=crossing.grove.duplicate(true)
 well.floodgate.merge({"ink_supply":"Kindling ink","ink_pigment":"Crimson"},true)
 well.floodgate[Rules.Winch.REWRITE]=true
 grove.floodgate.ink_supply=well.floodgate.ink_supply
 for coords in crossing.grove_wash:paint(level,Rules.Winch.point(coords),"~")
 for tile in Rules.Winch.water_span(grove):paint(level,tile,"~")
 paint(level,Rules.Winch.far_bank(grove),"f")
 level.site_scenes.append(grove)

func folio_opening_revisions(level: Dictionary,linked: bool) -> Dictionary:
 var tome=JSON.parse_string(FileAccess.get_file_as_string("res://data/the_unwritten_road.json"))
 var crossing: Dictionary=tome.opening_crossing
 var earlier={"map":tome.level.map,"site_scenes":level.site_scenes.filter(func(site):return site.id not in [crossing.well.id,crossing.grove.id])}
 var single=earlier.duplicate(true)
 add_folio_opening_crossing(single,crossing,false)
 earlier.tactical_brief=tome.level.tactical_brief
 single.tactical_brief=crossing.brief
 var without_crossing={"chapter":0,"fields":earlier}
 var revisions={
  "a522b5dd5fcec348069f99f27458922b3f2876f9116cd8462a5e7bb1f1416b1b":without_crossing,
  "0ae767543e87280550b544ba7bdb19bd702be5229c93b6ba98d73b75b92d5b03":{"chapter":0,"fields":single},
 }
 if not linked:revisions["dd39e9eec3c38c8882634e3cd5624e98ef2ddea1053ee9114067a413292acffe"]=without_crossing
 return revisions

func load_last_margin_template():
 data=new_document(false)
 data.title="The Last Margin"
 for rule in ["fog","engineering","evacuation","death_door","action_saves"]:data.settings[rule]=true
 var leaf=JSON.parse_string(FileAccess.get_file_as_string("res://data/the_last_margin.json"))
 data.chapters[0].merge(leaf,true)

func load_binders_folio_template():
 var opening_crossing=load_storybook_template(false)
 var folio=JSON.parse_string(FileAccess.get_file_as_string("res://data/the_binders_folio.json"))
 data.title=folio.title
 for rule in folio.rules:data.settings[rule]=true
 var first=data.chapters[0]
 first.merge(folio.first,true)
 first.level.merge(folio.first_level,true)
 for site in first.level.site_scenes:
  if folio.erasers.has(site.id):site.floodgate.eraser=folio.erasers[site.id]
 first.level.site_scenes.append(folio.crooked_well)
 first.level.site_scenes.append(folio.paper_door)
 first.level.site_scenes.append(folio.engravers_well)
 first.level.site_scenes.append(folio.binding_well)
 first.level.site_scenes.append_array(folio.shared_wells)
 add_folio_opening_crossing(first.level,opening_crossing)
 first.level.tactical_brief=opening_crossing.fork_brief+" "+first.level.tactical_brief
 for reserve in first.level.enemies+first.level.hard_enemies:
  if folio.summoners.has(reserve.name):reserve.summon_caster=folio.summoners[reserve.name]
 var second=data.chapters[insert_chapter(0,false)]
 var leaf=JSON.parse_string(FileAccess.get_file_as_string("res://data/the_last_margin.json"))
 second.merge(leaf,true)
 for outcome in second.outcomes:outcome.chapter=second.key
 second.outcomes.append_array(folio.second_outcomes)
 var row: String=second.level.map[folio.narrow_river.row]
 var column: int=folio.narrow_river.column
 second.level.map[folio.narrow_river.row]=row.substr(0,column)+folio.narrow_river.terrain+row.substr(column+folio.narrow_river.terrain.length())
 second.level.route_position=folio.second_route_position
 second.level.tactical_brief=folio.second_brief
 second.level.flood=folio.ink_tide
 for site in second.level.site_scenes:
  if site.id==folio.fading_road.id:site.merge(folio.fading_road,true)
 second.level.site_scenes.append(folio.second_escort)
 second.level.site_scenes.append(folio.fold_lamp)
 second.level.site_scenes.append(folio.blotting_fold)
 second.level.site_scenes.append(folio.margin_door)
 for coords in folio.fold_passage.landings:
  var tile=Rules.Winch.point(coords)
  row=second.level.map[tile.y]
  second.level.map[tile.y]=row.substr(0,tile.x)+"p"+row.substr(tile.x+1)
 second.level.site_scenes.append_array(folio.fold_passage.wells)
 second.level.site_scenes.append_array(folio.endpaper_sites)
 var cover=data.chapters[insert_chapter(1,false)]
 cover.merge(JSON.parse_string(FileAccess.get_file_as_string("res://data/the_unbound_cover.json")),true)
 cover.outcomes.append_array(second.outcomes.filter(func(beat):return beat.at=="closing" and not beat.event.begins_with("@escape_")))
 second.outcomes=second.outcomes.filter(func(beat):return beat.at!="closing" or beat.event.begins_with("@escape_"))
 second.closing=folio.margin_closing
 second.level.outro=folio.margin_outro
 for beat in second.outcomes:
  if folio.margin_exits.has(beat.event):beat.lines=folio.margin_exits[beat.event]
 for recruit in data.recruits:
  if folio.epilogues.has(recruit.id):recruit.ending=folio.epilogues[recruit.id]

func load_riverwatch_template():
 data=new_document(false)
 data.title="Riverwatch"
 data.settings.action_saves=true
 var chapter=data.chapters[0]
 chapter.source=0
 var source=templates.chapters[0]
 var level=chapter.level
 level.merge({"title":"The Landing Lamp","place":"Cinderford","environment":"village","score_theme":source.score_theme,
  "route_position":source.route_position.duplicate(),"map":source.map.duplicate(),
  "intro":"Relief boats are following the lamp at the west landing. Keep the Crown off the landing until the last boat reaches shore.",
  "outro":"The last boat rounds the bend. Cinderford has enough hands to hold the bank.",
  "tactical_brief":"Send a defender to the lamp on the first turn. Watch the southern crossing for reinforcements.",
  "objective":"defend","objective_position":[6,4],"turn_limit":4,
  "deployment_positions":[[4,4],[5,4],[4,5],[5,3]],
  "enemies":[{"position":[12,4],"job":"Vanguard","ai":"guard","name":"Captain Fen"},
   {"position":[9,4],"job":"Corsair","ai":"pursue","name":"Landing raider"},
   {"position":[10,5],"job":"Ranger","ai":"pursue","name":"Bank scout"},
   {"position":[8,7],"job":"Rider","ai":"pursue","name":"Ford rider","arrival_turn":2,"arrival_phase":"enemy"}]},true)
 chapter.opening=[{"speaker":"ivo","text":"The ferrymen can only see the lamp from the bend. If it goes dark, they turn back."},
  {"speaker":"lyra","text":"Oren, hold the landing. Sera, watch the lower ford."}]
 chapter.closing=[{"speaker":"oren","text":"The last boat is in. We can take the lamp down now."}]
 var endings={"lyra":"Lyra helped unload the last boat and sent word to the farms that the ferry was open again.",
  "oren":"Oren stayed at the landing until the ferrymen were ready to take the next watch.",
  "sera":"Sera walked the lower ford with the ferrymen and marked where the bank had washed out.",
  "ivo":"Ivo turned the empty lamp shed into an aid post for the crews working the crossing."}
 for recruit in data.recruits:
  if endings.has(recruit.id):recruit.ending=endings[recruit.id]

func load_second_watch_template():
 load_riverwatch_template()
 data.title="The Second Watch"
 var chapter=data.chapters[0]
 var level=chapter.level
 level.merge({"title":"The Second Watch",
  "intro":"Raise the ferrymen’s flags at the landing and the ford. Keep both up until the relief boats have passed.",
  "outro":"The boats pass with the last light. At the ford, the ferrymen take the flags from the company’s tired hands.",
  "tactical_brief":"Crossing patrols can reach either flag. Put a standing ally on each and hold for two enemy phases.",
  "objective":"seize","objective_position":[6,4],"extra_standards":[[6,7]],
  "hold_enemy_phase":true,"hold_enemy_phases":2,
  "deployment_positions":[[5,4],[6,8],[5,5],[4,6]],
  "enemies":[{"position":[12,4],"job":"Vanguard","ai":"guard","name":"Captain Fen"},
   {"position":[10,4],"job":"Corsair","ai":"pursue","name":"Landing raider"},
   {"position":[10,6],"job":"Ranger","ai":"guard","name":"Bank scout"},
   {"position":[8,7],"job":"Knight","ai":"pursue","name":"Ford watch","arrive_on_defense":true},
   {"position":[9,7],"job":"Vanguard","ai":"pursue","name":"Relief patrol","arrival_turn":2,"arrival_phase":"enemy"}]},true)
 chapter.opening=[{"speaker":"ivo","text":"The boats will look for the landing flag at the first bend and the ford flag at the second."},
  {"speaker":"lyra","text":"Oren, take the ford. If our flag goes down, the boats will wait for us to raise both again."}]
 chapter.phase_scenes=[{"id":"the_ford_watch","turn":1,"phase":"enemy","on_defense":true,"lines":[
  {"speaker":"sera","text":"That’s the mill bell. Someone’s on the lower crossing."},
  {"speaker":"oren","text":"I see them. Keep the flag up at the landing."}]}]
 chapter.closing=[{"speaker":"oren","text":"The last boat’s past the bend. The ferrymen are coming up to take our watch."}]
 for recruit in data.recruits:
  if recruit.id=="oren":recruit.ending="Oren handed the ford flag to a ferryman who had kept his lantern lit on the far bank."

func load_valley_roads_trial():
 load_poem_template(true)
 data.title="Poem · Hold the Valley Roads · Permanent losses"
 var valley=data.chapters[-2].level
 valley.extra_standards=[[6,9],[9,5]]
 valley.tactical_brief="Leave companies at Reed Crossing and Hallow Abbey while a third claims the capital. Hold all three standards at once."
 for key in ["hard_campaign","reset_pressure","death_door","sacrifice_cost","permadeath","section_restarts","action_saves","death_legacies"]:
  data.settings[key]=true
 var medic=data.recruits[add_recruit(data.recruits[3],"")]
 medic.name="Merrin"
 medic.bio="A lamp keeper who brings the western hospice company to the ridge."
 medic.ending="Merrin kept the road lamps lit for travellers who arrived after dark."
 data.chapters[4].relief_company=[medic.id,"faye","cassian"]
 data.chapters[4].section_scenes.relief={"title":"Lamps from the west","lines":[
  {"speaker":medic.id,"text":"I brought oil and bandages. Tell the first company to take the sheltered road."},
  {"speaker":"lyra","text":"Keep a lamp at the rally point. We may have to come this way again."}]}
 var scout=data.recruits[add_recruit(data.recruits[2],"")]
 scout.name="Aster"
 scout.bio="A surveyor who knows the valley’s crossings by the stones below the water."
 scout.ending="Aster walked the valley roads again and marked the crossings on a chart anyone could read."
 data.legacy_arrivals=[{"id":scout.id,"losses":2,"job":"","title":"Aster’s chart","lines":[
  {"speaker":scout.id,"text":"I heard who was lost. Put your map here and I’ll show you another crossing."}]}]
 data.legacy_stock=Trials.LEGACY_STOCK.duplicate(true)
 data.legacy_stock.append({"id":"pike","cost":1,"losses":2,"legacy_only":true})

func load_valley_signals_trial(permanent=true):
 load_valley_roads_trial()
 data.title="Poem · Signals in the Valley · Permadeath "+("on" if permanent else "off")
 for key in ["permadeath","action_saves","section_restarts","death_legacies"]:data.settings[key]=permanent
 var chapter=data.chapters[-2]
 chapter.level.hold_enemy_phase=true
 chapter.phase_scenes.append({"id":"ridge_signal","turn":1,"phase":"enemy","on_defense":true,"lines":[
  {"speaker":"narrator","text":"The old abbey lamps answer one another along the ridge. A fresh column is moving down the road."},
  {"speaker":"lyra","text":"Keep the crossings open. If a standard falls, take it back together."}]})
 chapter.level.enemies.append_array([
  {"name":"Abbey reserve","job":"Ranger","position":[8,5],"level":24,"item":"longbow","ai":"pursue","arrive_on_defense":true},
  {"name":"Capital relief","job":"Rider","position":[22,2],"level":21,"item":"javelin","ai":"pursue","arrive_on_defense":true},
  {"name":"Abbey battlemage","job":"Arcanist","position":[10,5],"level":22,"item":"thunder","ai":"pursue","arrive_on_defense":true}])

func move_chapter(index: int,direction: int) -> int:
 var destination=index+direction
 if destination<0 or destination>=data.chapters.size():return index
 var record=data.chapters.pop_at(index)
 data.chapters.insert(destination,record)
 data.chapters[0].section=true
 data.recruits.filter(func(recruit):return recruit.id=="lyra")[0].chapter=data.chapters[0].key
 sync_opening_company()
 return destination

func remove_chapter(index: int) -> int:
 if data.chapters.size()==1:return index
 var removed=data.chapters.pop_at(index)
 terrain_history.erase(removed.key)
 var next=mini(index,data.chapters.size()-1)
 for chapter in data.chapters:
  var tile=Valley.route_tile(removed.level.route_position,Valley.board_size(chapter.level))
  if chapter.has("outcomes"):
   chapter.outcomes=chapter.outcomes.filter(func(beat):return beat.chapter!=removed.key)
   for beat in chapter.outcomes:
    if beat.get("guard",{}).get("standard","")==removed.key:beat.guard.standard="%d,%d"%[tile.x,tile.y]
   if chapter.outcomes.is_empty():chapter.erase("outcomes")
  for scene in chapter.level.get("site_scenes",[]):
   if scene.get("route_key","")!=removed.key:continue
   scene.position=[tile.x,tile.y]
   scene.erase("route_key")
  var pins=chapter.level.get("extra_standard_pins",[])
  if removed.key in pins:
   pins.erase(removed.key)
   if pins.is_empty():chapter.level.erase("extra_standard_pins")
   var standards=chapter.level.get("extra_standards",[])
   var position=[tile.x,tile.y]
   if position not in standards:standards.append(position)
   chapter.level.extra_standards=standards
 for recruit in data.recruits:
  if recruit.get("epilogue_event",{}).get("chapter")==removed.key:recruit.erase("epilogue_event")
  if recruit.chapter==removed.key:recruit.chapter=data.chapters[next].key
 for bond in data.get("bonds",[]):
  for rank in bond.chapters.size():
   if bond.chapters[rank]==removed.key:bond.chapters[rank]=data.chapters[next].key
 for edit in data.get("equipment_tuning",{}).values():
  if edit.get("stock_chapter","")==removed.key:edit.stock_chapter=data.chapters[next].key
 data.chapters[0].section=true
 sync_opening_company()
 return next

func sync_opening_company():
 var eligible=data.recruits.filter(func(recruit):return recruit.chapter==data.chapters[0].key).map(func(recruit):return recruit.id)
 data.opening_company=data.opening_company.filter(func(id):return id in eligible)

func resize_map(level: Dictionary,dimensions: Vector2i):
 var rows=[]
 for y in dimensions.y:
  var row=level.map[y].left(dimensions.x) if y<level.map.size() else ""
  rows.append(row.rpad(dimensions.x,"."))
 level.map=rows
 if level.has("flood"):level.flood.tiles=level.flood.tiles.filter(func(tile):return int(tile[0])<dimensions.x and int(tile[1])<dimensions.y)
 if level.has("snow"):level.snow.tiles=level.snow.tiles.filter(func(tile):return int(tile[0])<dimensions.x and int(tile[1])<dimensions.y)
 if level.has("crosswinds"):
  var area=Rules.Crosswinds.area(level.crosswinds).intersection(Rect2i(Vector2i.ZERO,dimensions))
  if area.has_area():level.crosswinds.area=[area.position.x,area.position.y,area.size.x,area.size.y]
  else:level.erase("crosswinds")
 var ridges=level.get("ridges",[])
 if not ridges.is_empty():
  level.ridges=ridges.filter(func(tile):return int(tile[0])<dimensions.x and int(tile[1])<dimensions.y)
  if level.ridges.is_empty():level.erase("ridges")


func paint(level: Dictionary,point: Vector2i,symbol: String):
 var row: String=level.map[point.y]
 level.map[point.y]=row.left(point.x)+symbol+row.substr(point.x+1)

func remember_terrain(index: int):
 var chapter=data.chapters[index]
 var history=terrain_history.get(chapter.key,{"undo":[],"redo":[]})
 history.undo.append(chapter.level.map.duplicate())
 if history.undo.size()>TERRAIN_UNDO_LIMIT:history.undo.pop_front()
 history.redo.clear()
 terrain_history[chapter.key]=history

func can_step_terrain(index: int,redo: bool) -> bool:
 return not terrain_history.get(data.chapters[index].key,{}).get("redo" if redo else "undo",[]).is_empty()

func step_terrain(index: int,redo: bool) -> bool:
 if not can_step_terrain(index,redo):return false
 var chapter=data.chapters[index]
 var history=terrain_history[chapter.key]
 var previous=history.redo if redo else history.undo
 var current=history.undo if redo else history.redo
 current.append(chapter.level.map.duplicate())
 chapter.level.map=previous.pop_back()
 return true

static func copy_terrain_area(level: Dictionary,region: Rect2i) -> Array[String]:
 var result: Array[String]=[]
 for y in range(region.position.y,region.end.y):
  result.append(str(level.map[y]).substr(region.position.x,region.size.x))
 return result

func paste_terrain_area(index: int,origin: Vector2i,tiles: Array[String],route_marks: Dictionary) -> bool:
 if tiles.is_empty():return false
 var level=data.chapters[index].level
 var bounds=Rect2i(Vector2i.ZERO,Vector2i(level.map[0].length(),level.map.size()))
 var region=Rect2i(origin,Vector2i(tiles[0].length(),tiles.size()))
 if not bounds.encloses(region):return false
 var rows=level.map.duplicate()
 for y in range(region.position.y,region.end.y):
  var row: String=rows[y]
  var patch=tiles[y-origin.y]
  for x in range(region.position.x,region.end.x):
   if route_marks.has(Vector2i(x,y)):
    var offset=x-origin.x
    patch=patch.left(offset)+row[x]+patch.substr(offset+1)
  rows[y]=row.left(origin.x)+patch+row.substr(region.end.x)
 if rows==level.map:return false
 remember_terrain(index)
 level.map=rows
 return true

static func terrain_fill_tiles(level: Dictionary,start: Vector2i,symbol: String,route_marks: Dictionary) -> Dictionary:
 var bounds=Rect2i(Vector2i.ZERO,Vector2i(level.map[0].length(),level.map.size()))
 if not bounds.has_point(start) or route_marks.has(start):return {}
 var original=level.map[start.y][start.x]
 if original==symbol:return {}
 var tiles={start:true}
 var frontier: Array[Vector2i]=[start]
 while not frontier.is_empty():
  var point: Vector2i=frontier.pop_back()
  for direction in Tactics.DIRECTIONS:
   var neighbor: Vector2i=point+direction
   if not bounds.has_point(neighbor) or tiles.has(neighbor) or route_marks.has(neighbor):continue
   if level.map[neighbor.y][neighbor.x]!=original:continue
   tiles[neighbor]=true
   frontier.append(neighbor)
 return tiles

func fill_terrain(index: int,start: Vector2i,symbol: String,route_marks: Dictionary) -> bool:
 var level=data.chapters[index].level
 var tiles=terrain_fill_tiles(level,start,symbol,route_marks)
 if tiles.is_empty():return false
 remember_terrain(index)
 for point in tiles:paint(level,point,symbol)
 return true

static func placement_at(level: Dictionary,point: Vector2i) -> Dictionary:
 for group in ["deployment_positions","enemies","hard_enemies"]:
  var members=level[group]
  for index in members.size():
   var location=members[index] if group=="deployment_positions" else members[index].position
   if Vector2i(location[0],location[1])==point:return {"group":group,"index":index}
 return {}

func move_placement(index: int,from: Vector2i,to: Vector2i) -> bool:
 var level=data.chapters[index].level
 var selected=placement_at(level,from)
 if selected.is_empty() or from==to:return false
 var effective=battle_level(index)
 if not walkable(effective,[to.x,to.y]):return false
 var displaced=placement_at(level,to)
 if not displaced.is_empty():
  if not walkable(effective,[from.x,from.y]):return false
  set_placement(level,displaced,from)
 set_placement(level,selected,to)
 return true

func copy_placement(index: int,from: Vector2i,to: Vector2i) -> String:
 var level=data.chapters[index].level
 var source=placement_at(level,from)
 if source.is_empty():return "Select a placement to copy."
 var position=[to.x,to.y]
 if not placement_at(level,to).is_empty() or not walkable(battle_level(index),position):
  return "Choose an empty passable tile."
 var group=level[source.group]
 var deployment=source.group=="deployment_positions"
 if group.size()>=(MAX_DEPLOYMENTS if deployment else MAX_ENEMY_PLACEMENTS):
  return "This placement group is full."
 if deployment:group.append(position)
 else:
  var copied=group[source.index].duplicate(true)
  copied.position=position
  copied.erase("co_commander")
  copied.erase("reserve_health")
  group.append(copied)
 return ""

static func set_placement(level: Dictionary,placement: Dictionary,point: Vector2i):
 var target=[point.x,point.y]
 var group=level[placement.group]
 if placement.group=="deployment_positions":group[placement.index]=target
 else:group[placement.index].position=target

func structural_problem(document) -> String:
 if not document is Dictionary or document.get("format")!=FORMAT or document.get("version")!=VERSION:
  return "Choose a Poem campaign document with format version 1."
 if not valid_text(document.get("title"),120) or not document.get("chapters") is Array or not document.get("recruits") is Array or not document.get("settings") is Dictionary:
  return "The campaign title, chapters, company, or settings are missing."
 var guests=document.get("guest_speakers",[])
 if not guests is Array or guests.size()>MAX_GUEST_SPEAKERS:return "A campaign can have up to %d guest speakers."%MAX_GUEST_SPEAKERS
 var guest_ids={}
 for guest in guests:
  if not guest is Dictionary or not valid_text(guest.get("id"),40) or not guest.id.begins_with("guest_") or not guest.id.is_valid_identifier() or guest_ids.has(guest.id):
   return "Every guest speaker needs a unique ID starting with guest_."
  if not valid_text(guest.get("name"),80) or guest.name.strip_edges().is_empty():return "Give every guest speaker a name."
  if guest.has("portrait_image") and (not guest.portrait_image is String or PortraitImage.unpack(guest.portrait_image)==null):
   return "A guest speaker has an invalid imported portrait."
  if guest.has("sprite_image") and (not guest.sprite_image is String or MapSprite.unpack(guest.sprite_image)==null):
   return "A guest speaker has an invalid imported sprite sheet."
  guest_ids[guest.id]=true
 if document.has("route_atlas") and not cache_route_atlas(document.route_atlas):return "The campaign contains an invalid route atlas."
 if document.chapters.is_empty() or document.chapters.size()>MAX_CHAPTERS:return "A campaign needs 1–32 chapters."
 var keys={}
 for chapter in document.chapters:
  if not chapter is Dictionary or not valid_text(chapter.get("key"),64) or not chapter.key.is_valid_identifier() or keys.has(chapter.key):
   return "Every chapter needs a unique key."
  if not chapter.get("section") is bool or not chapter.get("level") is Dictionary:return "A chapter is missing its section setting or battle."
  if not integer(chapter.get("source"),-1,templates.chapters.size()-1):return "A chapter has an invalid scenery reference."
  var level_issue=map_structure_problem(chapter.level)
  if not level_issue.is_empty():return level_issue
  for enemy in chapter.level.enemies+chapter.level.get("hard_enemies",[]):
   if enemy.has("portrait_guest") and (not enemy.portrait_guest is String or not guest_ids.has(enemy.portrait_guest)):
    return "An encounter portrait refers to a guest speaker outside this draft."
  if not dialogue_valid(chapter.get("opening")) or not dialogue_valid(chapter.get("closing")):return "A chapter has an invalid dialogue line."
  var outcomes=chapter.get("outcomes",[])
  if not outcomes is Array or outcomes.size()>Outcomes.BRANCH_LIMIT:return "A chapter can have at most %d story consequences."%Outcomes.BRANCH_LIMIT
  for beat in outcomes:
   if beat is Dictionary and beat.has("bridge"):
    var span=Outcomes.bridge_tiles(beat.bridge)
    if span.size()>Rules.Winch.MAX_SPAN or not span.all(point_valid):return "Choose one to six water tiles for the promised bridge."
   if beat is Dictionary and beat.has("bridge_name") and (not beat.has("bridge") or not valid_text(beat.bridge_name,Outcomes.BRIDGE_NAME_LIMIT)):
    return "Choose a bridge and keep its name to %d characters."%Outcomes.BRIDGE_NAME_LIMIT
   if beat is Dictionary and beat.has("ferry") and not valid_text(beat.ferry,32):return "Choose a ferry to launch at deployment."
   if beat is Dictionary and beat.has("signal") and not valid_text(beat.signal,32):return "Choose a signal to light at deployment."
   if beat is Dictionary and beat.has("cache") and not valid_text(beat.cache,32):return "Choose a chest to stock at deployment."
   if beat is Dictionary and beat.has("supply_raid"):
    var order=beat.supply_raid
    if not order is Dictionary or not valid_text(order.get("site"),32) or not integer(order.get("turn"),1,99):
     return "Choose a supply post and set its alternate raid phase from 1 to 99."
   if beat is Dictionary and beat.has("prisoner") and not valid_text(beat.prisoner,32):return "Choose a civilian to start in a holding pen."
   if beat is Dictionary and not beat.get("truce",false) is bool:return "Choose whether this outcome offers a commander’s ceasefire."
   if beat is Dictionary and beat.has("hazard_turn") and not integer(beat.hazard_turn,1,99):return "Set the alternate first hazard phase from 1 to 99."
   if beat is Dictionary and beat.has("reserve_route"):
    var route=beat.reserve_route
    if not route is Dictionary or not valid_text(route.get("name"),80) or not point_valid(route.get("position")):
     return "Choose a reserve and its alternate arrival tile."
    if route.has("turn") and not integer(route.turn,1,99):return "Set the alternate arrival turn from 1 to 99."
   if beat is Dictionary and beat.has("approach"):
    var approach=beat.approach
    if not approach is Dictionary or not valid_text(approach.get("name"),40) or approach.name.strip_edges().is_empty():return "Name the forward approach."
    var positions=approach.get("positions",null)
    if not positions is Array or positions.is_empty() or positions.size()>2 or not positions.all(point_valid):return "Set one or two forward starting tiles."
   if beat is Dictionary and beat.has("guard"):
    var guard=beat.guard
    if not guard is Dictionary or not valid_text(guard.get("standard"),64) or not valid_text(guard.get("company"),55):return "Choose a standard and name its local company."
    if guard.get("job",Rules.Watch.JOBS[0]) not in Rules.Watch.JOBS:return "Choose a class for the local guard."
   if not beat is Dictionary or beat.get("at") not in ["opening","closing"] or not valid_text(beat.get("chapter"),64) or not valid_text(beat.get("event"),100) or not beat.get("seen") is bool or not dialogue_valid(beat.get("lines")):
    return "A story consequence needs a scene, a battlefield event, a condition and dialogue."
  var exchanges=chapter.get("exchanges",[])
  if not exchanges is Array or exchanges.size()>Outcomes.ENCOUNTER_LIMIT:return "A chapter can have at most eight personal encounters."
  var used_exchanges={}
  for scene in exchanges:
   if not scene is Dictionary or not valid_text(scene.get("recruit"),40) or not scene.recruit.is_valid_identifier() or scene.get("kind") not in ["commander","heal"]:return "Choose a recruit and trigger for each personal encounter."
   if not valid_text(scene.get("line"),160) or not valid_text(scene.get("reply"),160) or not valid_text(scene.get("expression",""),40):return "Personal encounters have up to 160 characters per speaker."
   var match_key=scene.recruit+"|"+scene.kind
   if used_exchanges.has(match_key):return "A recruit can have one encounter per trigger in a chapter."
   used_exchanges[match_key]=true
  var phase_scenes=chapter.get("phase_scenes",[])
  if not phase_scenes_valid(phase_scenes):return "A chapter has an invalid phase scene."
  if phase_scenes.any(func(scene):return scene.get("on_countermarch",false)):
   var opponents=chapter.level.enemies+chapter.level.hard_enemies
   if not opponents.any(func(enemy):return enemy.get("ai","")=="retake"):return "Assign an enemy to retake the primary standard before adding countermarch dialogue."
  var section=chapter.get("section_scenes",{})
  if not section is Dictionary:return "A chapter has invalid section dialogue."
  for kind in section:
   if not SECTION_SCENES.has(kind) or not section[kind] is Dictionary or not valid_text(section[kind].get("title"),100) or not dialogue_valid(section[kind].get("lines")):
    return "A chapter has invalid section dialogue."
  keys[chapter.key]=true
 var equipment_issue=equipment_tuning_problem(document.get("equipment_tuning",{}),keys)
 if not equipment_issue.is_empty():return equipment_issue
 for chapter in document.chapters:
  for scene in chapter.level.get("site_scenes",[]):
   if scene.has("route_key") and (chapter.level.presentation!="valley_table" or not keys.has(scene.route_key)):
    return "A tile dialogue link needs a campaign route pin."
  for pin in chapter.level.get("extra_standard_pins",[]):
   if not keys.has(pin):return "A required standard needs a campaign route pin."
 if not document.chapters[0].section:return "The opening chapter must start a section."
 var known=templates.roster.map(func(recruit):return recruit.id)
 var people={}
 if document.recruits.size()<known.size() or document.recruits.size()>known.size()+MAX_CUSTOM_RECRUITS:
  return "Keep the catalogue roster and up to sixteen additional recruits."
 for recruit in document.recruits:
  if not recruit is Dictionary or not valid_text(recruit.get("id"),40) or people.has(recruit.id):
   return "Each company recruit needs a unique identity."
  if recruit.id in known:
   if recruit.has("art_id"):return "Catalogue recruits retain their original appearance."
  elif not recruit.id.begins_with("recruit_") or not recruit.id.is_valid_identifier() or recruit.get("art_id") not in known:
   return "Each new recruit needs a valid identity and catalogue appearance."
  if recruit.has("appearance_id"):
   var appearance=recruit.appearance_id
   if not recruit.has("art_id") or not appearance is String or (appearance not in known and not CharterArt.cast.has(appearance)) or CharterArt.rig_for(appearance)!=recruit.art_id:
    return "A recruit’s portrait needs a matching catalogue outfit."
  if recruit.has("portrait_image"):
   if not recruit.portrait_image is String or PortraitImage.unpack(recruit.portrait_image)==null:
    return "A recruit has an invalid imported portrait."
  if recruit.has("sprite_image"):
   if not recruit.sprite_image is String or MapSprite.unpack(recruit.sprite_image)==null:
    return "A recruit has an invalid imported sprite sheet."
  if not valid_text(recruit.get("name"),80) or not valid_text(recruit.get("bio"),800) or not recruit.get("chapter") is String:
   return "A recruit is missing a name, introduction, or arrival."
  if not valid_text(recruit.get("ending"),1200):return "A recruit has an invalid epilogue."
  if recruit.has("epilogue_event"):
   var passage=recruit.epilogue_event
   if not passage is Dictionary or not valid_text(passage.get("chapter"),64) or not valid_text(passage.get("event"),100):return "Choose a battle event for the recruit’s epilogue."
   for field in ["living","memorial"]:
    if not valid_text(passage.get(field),800):return "Epilogue passages can contain up to 800 characters each."
  if not templates.classes.has(recruit.get("job")) or not recruit.get("stats") is Dictionary:return "A recruit has an unknown class or missing stats."
  if recruit.has("growth_rates"):
   var rates=recruit.growth_rates
   if not rates is Dictionary or rates.size()!=Rules.Growth.STATS.size():return "Set all five growth rates for the recruit."
   for stat in Rules.Growth.STATS:
    if not integer(rates.get(stat),0,200 if stat=="max_hp" else 100):return "Set HP growth from 0 to 200 and other growth rates from 0 to 100."
  if recruit.has("starting_skill") and (not recruit.starting_skill is String or not Rules.Skills.eligible({"job":recruit.job,"weapon":templates.classes[recruit.job].weapon},recruit.starting_skill)):
   return "Choose a starting skill the recruit’s class can use."
  if recruit.has("item") and not gear_for(recruit.job).any(func(item):return item.id==recruit.item):
   return "A recruit has starting equipment their class cannot use."
  for field in RECRUIT_STATS:
   if not integer(recruit.stats.get(field),RECRUIT_STATS[field][0],RECRUIT_STATS[field][1]):
    return "A recruit has an invalid base stat."
  if not recruit.chapter.is_empty() and not keys.has(recruit.chapter):return "A recruit arrives in a missing chapter."
  people[recruit.id]=true
 var elders={}
 for person in document.recruits:
  if person.has("family_note") and (not person.has("family_elder") or not valid_text(person.family_note,500)):return "A family notebook needs an elder and a note of up to 500 characters."
  if person.has("family_elder"):
   if not person.family_elder is String or not people.has(person.family_elder):return "Choose an elder from the campaign roster."
   elders[person.id]=person.family_elder
 for heir in elders:
  var branch={}
  var id=heir
  while elders.has(id):
   if branch.has(id):return "A recruit cannot be their own ancestor."
   branch[id]=true;id=elders[id]
 if document.has("legacy_stock") and not valid_legacy_stock(document.legacy_stock,people.size()+templates.legacy_recruits.size()-1):
  return "Choose unique legacy items with valid loss thresholds and credit costs."
 if document.has("legacy_arrivals") and not valid_legacy_arrivals(document.legacy_arrivals,people):
  return "Choose a unique recruit, a loss threshold and a valid class for each legacy arrival."
 if document.has("rescue_window") and not integer(document.rescue_window,1,Rules.DeathDoor.MAX_RESCUE_WINDOW):
  return "Choose one to four player phases for the rescue window."
 if document.has("sacrifice_tuning"):
  var tuning=document.sacrifice_tuning
  if not tuning is Dictionary or tuning.size()!=Trials.SACRIFICE_PARAMETERS.size():return "Set all three sacrifice values."
  for key in Trials.SACRIFICE_PARAMETERS:
   if not integer(tuning.get(key),0,Trials.SACRIFICE_PARAMETERS[key].maximum):return "Set sacrifice values within their limits."
 if document.has("retry_tuning"):
  var tuning=document.retry_tuning
  if not tuning is Dictionary or not tuning.keys().all(func(key):return key in Trials.RETRY_PARAMETERS):return "Choose valid retry values."
  for key in Trials.RETRY_PARAMETERS:
   var fallback=Trials.RETRY_PARAMETERS[key].default if key=="raid_phases" else null
   if not integer(tuning.get(key,fallback),0,Trials.RETRY_PARAMETERS[key].maximum):return "Set retry values within their limits."
 if not known.all(func(id):return people.has(id)):return "The company roster is incomplete."
 for chapter in document.chapters:
  for encounter in chapter.get("exchanges",[]):
   if not people.has(encounter.recruit):return "Choose a company member for each personal encounter."
  for talk in chapter.level.get("ally_talks",[]):
   if not talk.members.all(func(id):return people.has(id)):return "Choose two company members for each battlefield conversation."
  for scene in chapter.level.get("site_scenes",[]):
   if scene.has("recruit") and not people.has(scene.recruit):
    return "A recruitment site needs a recruit from the company roster."
   if not Rules.personal_visits(scene).keys().all(func(id):return people.has(id)):
    return "Choose a company recruit for personal tile dialogue."
  if not chapter.has("relief_company"):continue
  var relief=chapter.relief_company
  if not relief is Array or relief.size()>=people.size():return "Choose a distinct roster member for each relief assignment."
  var seen={"lyra":true}
  for id in relief:
   if not id is String or not people.has(id) or seen.has(id):return "Choose a distinct roster member for each relief assignment."
   seen[id]=true
 if document.has("bonds"):
  var bond_people=people.duplicate()
  for legacy in templates.legacy_recruits:bond_people[legacy.unit.id]=true
  var bond_issue=bond_structure_problem(document.bonds,bond_people,keys)
  if not bond_issue.is_empty():return bond_issue
 if not document.get("opening_company") is Array or document.opening_company.is_empty() or document.opening_company.size()>MAX_DEPLOYMENTS:
  return "Choose 1 to %d opening company members."%MAX_DEPLOYMENTS
 var deployed={}
 for id in document.opening_company:
  if not people.has(id) or deployed.has(id):return "Choose each opening recruit once."
  deployed[id]=true
 if not deployed.has("lyra"):return "The company leader must deploy in the opening chapter."
 for key in (["permadeath"]+Settings.SWITCHES.map(func(setting):return setting.key)):
  if not document.settings.get(key,false if key in Settings.OPTIONAL else null) is bool:return "A campaign rules switch is missing."
 return ""

func legacy_items() -> Array:
 return equipment.filter(func(item):return item.unlock>0)

func valid_legacy_stock(entries,limit: int) -> bool:
 var ids=legacy_items().map(func(item):return item.id)
 if not entries is Array or entries.size()>ids.size():return false
 for stock in entries:
  if not stock is Dictionary or stock.get("id") not in ids:return false
  if not integer(stock.get("cost"),1,limit) or not integer(stock.get("losses"),1,limit):return false
  if not stock.get("legacy_only",false) is bool:return false
  ids.erase(stock.id)
 return true

func default_legacy_arrivals() -> Array:
 var arrivals=Trials.LEGACY_ARRIVALS.duplicate(true)
 for arrival in arrivals:
  var key="volunteer_"+arrival.id
  arrival.title=Trials.SCENE_TITLES[key];arrival.lines=base_trial_scenes[key].duplicate(true)
 return arrivals

func valid_legacy_arrivals(entries,people: Dictionary) -> bool:
 if not entries is Array or entries.size()>=people.size():return false
 var used={"lyra":true}
 for arrival in entries:
  if not arrival is Dictionary or not arrival.get("id") is String or not people.has(arrival.id) or used.has(arrival.id):return false
  if not integer(arrival.get("losses"),1,people.size()+templates.legacy_recruits.size()-1):return false
  if arrival.get("job") not in ([""]+templates.classes.keys()):return false
  if not valid_text(arrival.get("title"),100) or not dialogue_valid(arrival.get("lines")):return false
  used[arrival.id]=true
 return true

func phase_scenes_valid(scenes) -> bool:
 if not scenes is Array or scenes.size()>MAX_PHASE_SCENES:return false
 var found={}
 for scene in scenes:
  if not scene is Dictionary or not valid_text(scene.get("id"),32) or not scene.id.is_valid_identifier() or found.has(scene.id):
   return false
  if not integer(scene.get("turn"),1,99) or scene.get("phase") not in ["player","enemy"] or not dialogue_valid(scene.get("lines")):
   return false
  if not PHASE_SCENE_WEATHER.has(scene.get("weather","")):return false
  if not scene.get("on_defense",false) is bool:return false
  if not scene.get("on_countermarch",false) is bool or (scene.get("on_countermarch",false) and scene.get("on_defense",false)):return false
  found[scene.id]=true
 return true

func site_scenes_valid(scenes) -> bool:
 if not scenes is Array or scenes.size()>MAX_SITE_SCENES:return false
 var identities={}
 for scene in scenes:
  if not scene is Dictionary or not valid_text(scene.get("id"),32) or not scene.id.is_valid_identifier() or identities.has(scene.id):
   return false
  if not point_valid(scene.get("position")) or not dialogue_valid(scene.get("lines")):return false
  if scene.has(Rules.InkSeals.FIELD) and not scene[Rules.InkSeals.FIELD] is bool:return false
  for key in ["name","action_label","late_action_label"]:
   var label=scene.get(key,"")
   if not valid_text(label,SITE_NAME_LIMIT) or label.contains("\n") or label.contains("\r"):return false
  if scene.has("personal_visit"):
   var personal=scene.personal_visit
   if not personal is Dictionary or not valid_text(personal.get("recruit"),40) or not personal.recruit.is_valid_identifier() or not dialogue_valid(personal.get("lines")):return false
  if scene.has("personal_visits"):
   var visits=scene.personal_visits
   if scene.has("personal_visit") or not visits is Dictionary or visits.is_empty():return false
   for id in visits:
    if not valid_text(id,40) or not id.is_valid_identifier() or not dialogue_valid(visits[id]):return false
  if scene.has(Rules.Winch.DISCOVER_FROM):
   var clue=scene[Rules.Winch.DISCOVER_FROM]
   if not valid_text(clue,32) or not clue.is_valid_identifier():return false
  if not scene.get("refill_tonics",false) is bool or not valid_text(scene.get("stop_reserve",""),80):return false
  if not dialogue_valid(scene.get(Rules.ReserveOrders.LATE_DIALOGUE,[])):return false
  if scene.has(Rules.Anchors.FIELD):
   var anchor=scene.engine_anchor
   if not anchor is Dictionary or not valid_text(anchor.get("network"),32) or not anchor.network.is_valid_identifier():return false
   if not valid_text(anchor.get("name"),40) or anchor.name.strip_edges().is_empty():return false
  if scene.has(Rules.Ferries.FIELD):
   var ferry=scene.ferry
   if not ferry is Dictionary or ferry.has("launch") or not point_valid(ferry.get("other_berth")):return false
   if not valid_text(ferry.get("name"),40) or ferry.name.strip_edges().is_empty():return false
   if not ferry.get("escort",false) is bool:return false
  if scene.has("shared_order") and (not valid_text(scene.shared_order,40) or scene.shared_order.strip_edges().is_empty()):return false
  if scene.has(Rules.ReserveOrders.BLOCK_DECK) and not point_valid(scene[Rules.ReserveOrders.BLOCK_DECK]):return false
  if scene.has("reading_prop") and (not scene.has("reading") or scene.reading_prop not in preload("res://scripts/reading_desks.gd").PLACES):return false
  if scene.has("reading") and (not valid_text(scene.reading,40) or scene.reading.strip_edges().is_empty()):return false
  if scene.has("escort"):
   var escort=scene.escort
   if not escort is Dictionary or not valid_text(escort.get("name"),40) or escort.name.strip_edges().is_empty() or not point_valid(escort.get("shelter")):return false
   if not escort.get("approach_occupied_shelter",false) is bool:return false
   if escort.has("refuge"):
    var refuge=escort.refuge
    if not refuge is Dictionary or not valid_text(refuge.get("name"),40) or refuge.name.strip_edges().is_empty() or not point_valid(refuge.get("position")):return false
    if not dialogue_valid(refuge.get("lines",[])):return false
   if escort.has("holding"):
    var pen=escort.holding
    if not pen is Dictionary or not point_valid(pen.get("position")) or not valid_text(pen.get("name"),40) or pen.name.strip_edges().is_empty():return false
  if scene.has("siege"):
   var bell=scene.siege
   if not bell is Dictionary or not valid_text(bell.get("name"),40) or bell.name.strip_edges().is_empty() or not integer(bell.get("charges"),1,5):return false
   if bell.get("kind","") not in ["",Rules.Bells.WINDLASS]:return false
  if scene.has("barrier"):
   var wall=scene.barrier
   if not wall is Dictionary or not valid_text(wall.get("name"),40) or wall.name.strip_edges().is_empty() or not integer(wall.get("strength"),1,9):return false
   if not wall.get("collapse",false) is bool:return false
  if scene.has("chest"):
   var box=scene.chest
   if not box is Dictionary or not valid_text(box.get("name"),40) or not valid_text(box.get("keeper"),80) or not integer(box.get("ingots"),1,5):return false
   if box.name.strip_edges().is_empty() or box.keeper.strip_edges().is_empty() or box.has("delivery"):return false
   if box.has("raid"):
    var raid=box.raid
    if not raid is Dictionary or not integer(raid.get("turn"),1,99) or not point_valid(raid.get("exit")):return false
  if scene.has(Rules.Treasure.BURIED_CACHE):
   var cache=scene[Rules.Treasure.BURIED_CACHE]
   if not cache is Dictionary or not valid_text(cache.get("name"),40) or cache.name.strip_edges().is_empty():return false
   if not valid_text(cache.get("clue"),32) or (not cache.clue.is_empty() and not cache.clue.is_valid_identifier()):return false
   if not integer(cache.get("ingots"),1,5) or not integer(cache.get("radius"),1,Rules.Treasure.MAX_SEARCH_RADIUS):return false
  if scene.has("supply_post"):
   var post=scene.supply_post
   if not post is Dictionary or not valid_text(post.get("name"),40) or post.name.strip_edges().is_empty() or not valid_text(post.get("raider"),80) or post.raider.strip_edges().is_empty() or not integer(post.get("turn"),1,99):return false
  if scene.has("armory"):
   var shop=scene.armory
   if not shop is Dictionary or not valid_text(shop.get("name"),40) or shop.name.strip_edges().is_empty() or not integer(shop.get("price"),1,Rules.Armory.MAX_PRICE):return false
   var items=shop.get("items")
   if not items is Array or items.is_empty() or items.size()>Rules.Armory.MAX_OFFERS:return false
   var stock=equipment.filter(func(item):return Rules.DEFAULT_ITEMS[item.kind]!=item.id).map(func(item):return item.id)
   var seen=[]
   for id in items:
    if id not in stock or id in seen:return false
    seen.append(id)
  if not scene.get("signal_light",false) is bool:return false
  if not scene.get("signal_relay",false) is bool or (scene.get("signal_relay",false) and not scene.get("signal_light",false)):return false
  var contestable=scene.get(Rules.Fog.CONTESTABLE,false)
  if not contestable is bool or (contestable and not scene.get("signal_light",false)):return false
  if scene.has(Rules.Fog.REFLECTOR):
   var beams=scene[Rules.Fog.REFLECTOR]
   if not scene.get("signal_light",false) or scene.get("signal_relay",false) or not beams is Dictionary:return false
   for side in ["rest","turned"]:
    var name=beams.get(side+"_name","")
    if not point_valid(beams.get(side)) or not valid_text(name,40) or name.strip_edges().is_empty():return false
  if scene.has("signal_range") and (not scene.get("signal_light",false) or not integer(scene.signal_range,Rules.Fog.SIGNAL_MIN,Rules.Fog.SIGNAL_MAX)):return false
  if scene.has("opens_tile") and not point_valid(scene.opens_tile):return false
  if scene.has(Rules.Winch.TWO_SIDED_DOOR) and (not scene[Rules.Winch.TWO_SIDED_DOOR] is bool or not scene.has("opens_tile")):return false
  if scene.has("floodgate"):
   var gate=scene.floodgate
   if not gate is Dictionary or gate.get("direction") not in Rules.Winch.FLOOD_DIRECTIONS or not integer(gate.get("length"),Rules.Winch.MIN_SPAN,Rules.Winch.MAX_SPAN):return false
   if gate.has("light_radius") and not integer(gate.light_radius,1,Rules.Fog.SIGNAL_MAX):return false
   if gate.has("light_turns") and (not gate.has("light_radius") or not integer(gate.light_turns,1,Rules.Winch.MAX_INK_TURNS)):return false
   if gate.has("jog") and (not integer(gate.jog,-1,1) or gate.jog==0):return false
   if gate.has("ink_turns") and not integer(gate.ink_turns,1,Rules.Winch.MAX_INK_TURNS):return false
   if not gate.get("return_well",false) is bool:return false
   if not gate.get("sheltered",false) is bool:return false
   if not gate.get(Rules.Winch.SCOUT_LANDING,false) is bool:return false
   if not gate.get(Rules.Winch.REWRITE,false) is bool:return false
   if not gate.get(Rules.Winch.PRESS,false) is bool:return false
   if gate.has("ink_supply") and (not valid_text(gate.ink_supply,40) or gate.ink_supply.strip_edges().is_empty()):return false
   if gate.has("ink_pigment") and gate.ink_pigment not in Rules.Winch.INK_PIGMENTS:return false
   for operator_key in ["eraser",Rules.Winch.ENEMY_OPERATOR]:
    if gate.has(operator_key) and (not valid_text(gate[operator_key],80) or gate[operator_key].strip_edges().is_empty()):return false
   if gate.has("raises") and not point_valid(gate.raises):return false
  if scene.has("recruit") and (not valid_text(scene.recruit,40) or not scene.recruit.is_valid_identifier()):return false
  if scene.has("route_key") and (not valid_text(scene.route_key,64) or not scene.route_key.is_valid_identifier()):return false
  identities[scene.id]=true
 return true

func bond_structure_problem(bonds,people: Dictionary,chapter_keys: Dictionary) -> String:
 if not bonds is Array or bonds.size()>people.size()*(people.size()-1)/2:return "Each pair of company members can share one bond."
 var identities={}
 var paired={}
 var connections={}
 for bond in bonds:
  if not bond is Dictionary or not valid_text(bond.get("id"),64) or not bond.id.is_valid_identifier() or identities.has(bond.id):
   return "Every bond needs a unique key."
  identities[bond.id]=true
  if not bond.get("friendship",false) is bool:return "Choose a friendship or a paired bond."
  if not bond.get("members") is Array or bond.members.size()!=2 or bond.members[0]==bond.members[1]:return "A bond needs two different company members."
  for member in bond.members:
   if not member is String or not people.has(member):return "Choose an existing company member for each bond."
   if not bond.get("friendship",false):
    if paired.has(member):return "Choose two unpaired company members for a paired bond."
    paired[member]=true
  if bond.get("friendship",false) and bond.get("ending","")!="":return "A friendship uses the recruits’ individual or paired epilogues."
  var members=bond.members.duplicate();members.sort()
  var connection="|".join(members)
  if connections.has(connection):return "These two recruits already have conversations together."
  connections[connection]=true
  if not valid_text(bond.get("ending"),1200):return "A bond has an invalid paired epilogue."
  for field in ["chapters","points","scenes"]:
   if not bond.get(field) is Array or bond[field].size()!=3:return "Every bond needs C, B, and A rank settings."
  var minimum=1
  for rank in 3:
   if not bond.chapters[rank] is String or not chapter_keys.has(bond.chapters[rank]):return "A bond opens in a missing chapter."
   if not integer(bond.points[rank],minimum,6):return "Bond ranks need one to six points in ascending order."
   minimum=int(bond.points[rank])
   var scene=bond.scenes[rank]
   if not scene is Dictionary or not valid_text(scene.get("title"),100) or not dialogue_valid(scene.get("lines")):
    return "A bond has an invalid conversation."
 return ""

func map_structure_problem(level: Dictionary) -> String:
 for field in ["title","place","intro","outro","tactical_brief","hard_brief"]:
  if not valid_text(level.get(field,""),1800):return "A chapter contains invalid text."
 if level.get("field_setting","standard") not in FIELD_SETTINGS:return "Choose a field setting from the map scenery list."
 if level.get("environment") not in ENVIRONMENTS or level.get("score_theme") not in music_ids:
  return "A chapter references an unknown environment or score."
 if level.get("presentation") not in ["battlefield","valley_table"] or level.get("objective") not in OBJECTIVES:
  return "A chapter references an unknown presentation or objective."
 if level.has("anchor_network") and (not valid_text(level.anchor_network,32) or not level.anchor_network.is_valid_identifier()):
  return "Use letters, numbers and underscores for a linked anchor network."
 var talks=level.get("ally_talks",[])
 if not talks is Array or talks.size()>Rules.Parley.ALLY_TALK_LIMIT:return "A chapter can have up to eight battlefield conversations."
 var talk_ids={};var pairs={}
 for talk in talks:
  if not talk is Dictionary or not valid_text(talk.get("id"),32) or not talk.id.is_valid_identifier() or talk_ids.has(talk.id):return "Give each battlefield conversation a unique ID."
  var members=talk.get("members",[])
  if not members is Array or members.size()!=2 or members[0]==members[1] or not members.all(func(id):return valid_text(id,40) and id.is_valid_identifier()):return "A battlefield conversation needs two different company members."
  var pair=members.duplicate();pair.sort()
  var pair_id="|".join(pair)
  if pairs.has(pair_id):return "Each pair can have one battlefield conversation in a chapter."
  if not dialogue_valid(talk.get("lines")):return "A battlefield conversation contains invalid dialogue."
  talk_ids[talk.id]=true;pairs[pair_id]=true
 if not level.get("hold_enemy_phase",false) is bool:return "Choose whether standards must be held through an enemy phase."
 if level.has("hold_enemy_phases") and (not level.get("hold_enemy_phase",false) or not integer(level.hold_enemy_phases,2,3)):
  return "Choose two or three enemy phases for an extended standard defense."
 if not level.get("fog_enabled",false) is bool:return "Choose whether this battlefield supports fog of war."
 if not level.get("force_dismount",false) is bool:return "Choose whether Riders must fight on foot here."
 var fog=Rules.Fog
 if not integer(level.get("fog_range",fog.DEFAULT_SIGHT),fog.MIN_SIGHT,fog.MAX_SIGHT):return "Base sight must be between 2 and 6 tiles."
 if not integer(level.get("turn_limit"),1,99):return "The phase limit must be between 1 and 99."
 if not integer(level.get("enemy_level",0),0,Rules.MAX_LEVEL):return "Set a default enemy level from 0 to 99."
 if not integer(level.get("training_seals",0),0,Rules.MAX_TRAINING_SEALS_PER_CHAPTER):return "Set the chapter's training seal allowance from 0 to 4."
 if not integer(level.get("camp_experience_award",0),0,Rules.MAX_CAMP_EXPERIENCE):return "Set the chapter's camp experience award from 0 to 300."
 if level.has("hard_bonuses"):
  var bonuses=level.hard_bonuses
  if not bonuses is Dictionary or bonuses.size()!=Trials.HARD_BONUS_STATS.size():return "Set all four Hard enemy bonuses."
  for stat in Trials.HARD_BONUS_STATS:
   if not integer(bonuses.get(stat),0,Rules.STAT_CAPS[stat]):return "Set each Hard enemy bonus within its stat limit."
 if not level.get("route_position") is Array or level.route_position.size()!=2 or not level.route_position.all(
   func(value):return number(value) and value>=0 and value<=1):return "A route pin must stay on the map."
 var note=level.get("route_note","")
 if not valid_text(note,MAX_ROUTE_NOTE) or "\n" in note or "\r" in note:
  return "An atlas note must be one line of up to %d characters."%MAX_ROUTE_NOTE
 if level.get("route_terrain","") not in ([""]+ROUTE_TERRAIN):return "Choose a terrain type for the route pin."
 if not level.get("route_arena",false) is bool:return "Choose whether later war tables reuse the route location’s environment."
 if not level.get("map") is Array or level.map.is_empty() or not level.map[0] is String:
  return "A battle needs a rectangular terrain grid."
 if level.map.size()<MIN_BOARD.y or level.map.size()>MAX_BOARD.y:
  return "A battle grid must be %d–%d tiles tall."%[MIN_BOARD.y,MAX_BOARD.y]
 var width=level.map[0].length()
 if width<MIN_BOARD.x or width>MAX_BOARD.x:return "A battle grid must be %d–%d tiles wide."%[MIN_BOARD.x,MAX_BOARD.x]
 if level.has("commander_withdrawal"):
  var retreat=level.commander_withdrawal
  if not retreat is Dictionary or not valid_text(retreat.get("name"),40) or retreat.name.strip_edges().is_empty():
   return "Name the commander’s exit."
  var point=retreat.get("exit")
  if not point_valid(point) or point[0]>=width or point[1]>=level.map.size() or not integer(retreat.get("turn"),1,99):
   return "Place the commander’s exit inside the map and choose an enemy phase from 1 to 99."
  if not retreat.get("failure",false) is bool:return "Choose whether escape ends the attempt."
 var reserves=level.get("ally_reserves",[])
 if not reserves is Array or reserves.size()>Rules.AllyReserves.LIMIT:return "A chapter can have up to four allied reserves."
 var reserve_ids={}
 for order in reserves:
  if not order is Dictionary or not valid_text(order.get("recruit"),40) or order.recruit=="lyra" or not order.recruit.is_valid_identifier() or reserve_ids.has(order.recruit):
   return "Choose a different recruit for each reserve order."
  var point=order.get("position")
  if not point_valid(point) or point[0]>=width or point[1]>=level.map.size() or not integer(order.get("turn"),2,99):
   return "Set each reserve’s landing inside the map and a player phase from 2 to 99."
  if order.has("signal") and (not valid_text(order.signal,32) or not order.signal.is_valid_identifier()):return "Choose a tile scene for the reserve’s signal."
  reserve_ids[order.recruit]=true
 if level.has("reveal_position"):
  var origin=level.reveal_position
  if level.presentation!="valley_table" or not point_valid(origin) or origin[0]>=width or origin[1]>=level.map.size():
   return "Choose a reveal origin inside a war table."
 for row in level.map:
  if not row is String or row.length()!=width:return "Terrain rows must have the same width."
  for symbol in row:
   if not Rules.TERRAIN_PROFILES.has(symbol):return "A battle contains an unknown terrain tile."
 for talk in talks:
  if not talk.has("rendezvous"):continue
  var place=talk.rendezvous
  if not place is Dictionary or not valid_text(place.get("name"),40) or place.name.strip_edges().is_empty():
   return "Name the battlefield meeting place."
  var point=place.get("position")
  if not point_valid(point) or point[0]>=width or point[1]>=level.map.size():return "Put the battlefield meeting place inside the map."
  if Rules.TERRAIN_PROFILES[level.map[int(point[1])][int(point[0])]].move==0:return "Put the battlefield meeting place on passable ground."
 if level.has("ridges"):
  var ridges=level.ridges
  if level.presentation=="valley_table" or not ridges is Array or ridges.size()>width*level.map.size():return "Mark high ground on a battlefield map."
  var used={}
  for tile in ridges:
   if not point_valid(tile) or tile[0]>=width or tile[1]>=level.map.size():return "Keep high ground inside the battlefield."
   var position=Vector2i(tile[0],tile[1])
   if used.has(position):return "Mark each high ground tile once."
   used[position]=true
 if level.has("press_facing") and (not Rules.Press.FACINGS.has(level.press_facing) or level.presentation=="valley_table"):
  return "Choose a command press facing on a battlefield map."
 if level.has("march_fork"):
  var fork=level.march_fork
  if not fork is Dictionary or not valid_text(fork.get("brief"),800) or not fork.get("roads") is Array or fork.roads.size()!=2:return "A fork needs a council briefing and two roads."
  for road in fork.roads:
   if not road is Dictionary or not valid_text(road.get("mission"),64) or not valid_text(road.get("order"),360) or not valid_text(road.get("stop_reserve",""),80):return "Give each road a chapter and a company order."
 if level.has("flood"):
  var flood=level.flood
  if level.presentation=="valley_table" or not flood is Dictionary or not integer(flood.get("first"),1,99) or not integer(flood.get("interval"),1,9) or not integer(flood.get("damage"),1,20):return "Set the hazard’s first phase, interval and HP loss on a battlefield map."
  if flood.get("kind","water") not in ["water","steam"]:return "Choose a flood surge or a steam vent."
  if flood.has("current"):
   if not flood.current is String or not Rules.Flood.CURRENTS.has(flood.current):return "Choose a cardinal direction for the current."
   if Rules.Flood.is_steam(level) or Rules.Flood.is_ink(level):return "Currents need an open-water floodplain."
  if flood.has("stop_scene") and (not valid_text(flood.stop_scene,32) or not flood.stop_scene.is_valid_identifier()):return "Choose a tile scene to stop the surges."
  if not flood.get("tiles") is Array or flood.tiles.size()>width*level.map.size():return "Choose hazard tiles inside the battlefield."
  var marked={}
  for pair in flood.tiles:
   if not point_valid(pair) or int(pair[0])>=width or int(pair[1])>=level.map.size():return "Place hazard tiles inside the battlefield."
   var coord=Vector2i(pair[0],pair[1])
   if marked.has(coord):return "Mark each hazard tile once."
   marked[coord]=true
 if level.has("nightfall_turn") and (level.presentation=="valley_table" or not integer(level.nightfall_turn,2,99)):
  return "Schedule nightfall between turns 2 and 99 on a battlefield map."
 if level.has("rain"):
  var rain=level.rain
  if level.presentation=="valley_table" or not rain is Dictionary or not integer(rain.get("first"),1,99) or not integer(rain.get("length"),1,6):
   return "Set the rain’s first turn and duration on a battlefield map."
  if not rain.get("shrouds_sight",false) is bool:return "Choose whether the storm shortens scouting range."
 if level.has("snow"):
  var snow=level.snow
  if level.has("rain"):return "Schedule either rain or snow on this battlefield."
  if level.presentation=="valley_table" or not snow is Dictionary or not integer(snow.get("first"),1,99) or not integer(snow.get("length"),1,6):
   return "Set the snow’s first turn and duration on a battlefield map."
  if not snow.get("shrouds_sight",false) is bool:return "Choose whether snow shortens scouting range."
  if not valid_text(snow.get("brief",""),360):return "Keep the snow briefing to 360 characters."
  if not snow.get("tiles") is Array or snow.tiles.size()>Rules.Snow.MAX_TILES:return "Mark up to 128 snowdrift tiles."
  var marked={}
  for pair in snow.tiles:
   if not point_valid(pair) or int(pair[0])>=width or int(pair[1])>=level.map.size():return "Place snowdrifts inside the battlefield."
   var tile=Vector2i(pair[0],pair[1])
   if level.map[tile.y][tile.x] not in Rules.Snow.DRIFT_GROUND:return "Mark snowdrifts on plain, hill, or forest tiles."
   if marked.has(tile):return "Mark each snowdrift tile once."
   marked[tile]=true
 if level.has("crosswinds"):
  var wind=level.crosswinds
  if level.presentation=="valley_table" or not wind is Dictionary or not integer(wind.get("first"),1,99) or not integer(wind.get("length"),1,6):
   return "Set the crosswinds’ first turn and duration on a battlefield map."
  var area=wind.get("area")
  if not area is Array or area.size()!=4 or not area.all(func(value):return integer(value,0,99)):
   return "Set the crosswind area’s column, row, width, and height."
  var region=Rules.Crosswinds.area(wind)
  if not region.has_area() or not Rect2i(0,0,width,level.map.size()).encloses(region):
   return "Keep the crosswind area inside the battlefield."
  if wind.has("windbreak"):
   if not valid_text(wind.windbreak,32) or not Rules.Crosswinds.windbreak_sites(level).any(func(site):return site.get("id","")==wind.windbreak):
    return "Choose a regular tile dialogue for the windbreak."
 if level.has("exits"):
  if not level.exits is Array or level.exits.size()<1 or level.exits.size()>4 or level.has("dispatch") or level.objective!="rout" or level.presentation=="valley_table":return "Use one to four evacuation exits on a rout battlefield without a dispatch."
  var exit_ids=[]
  var exit_tiles=[]
  for gate in level.exits:
   if not gate is Dictionary or not valid_text(gate.get("id"),24) or not str(gate.id).is_valid_identifier() or not valid_text(gate.get("name"),45) or gate.name.strip_edges().is_empty() or not point_valid(gate.get("position")):return "Each evacuation exit needs a unique key, a name and a position."
   if gate.id in exit_ids or gate.position in exit_tiles:return "Give each exit a distinct tile and key."
   exit_ids.append(gate.id);exit_tiles.append(gate.position)
 if level.has("dispatch"):
  var dispatch=level.dispatch
  if not dispatch is Dictionary or not valid_text(dispatch.get("name"),45) or dispatch.name.strip_edges().is_empty() or not point_valid(dispatch.get("destination")):return "A dispatch needs a name and a receiving station."
  if not dispatch.get("optional",false) is bool or not point_valid(dispatch.get("pickup",level.get("objective_position"))):return "Choose a valid dispatch pickup and objective type."
 if not point_valid(level.get("objective_position")):return "An objective needs a tile."
 var additional=level.get("extra_standards",[])
 if not additional is Array or additional.size()>MAX_EXTRA_STANDARDS or not additional.all(point_valid):
  return "Use up to five additional standard tiles."
 var pins=level.get("extra_standard_pins",[])
 if not pins is Array or additional.size()+pins.size()>MAX_EXTRA_STANDARDS:
  return "Use up to five additional standards, including linked route pins."
 if not pins.is_empty() and level.presentation!="valley_table":return "Only war tables can require a route pin."
 var seen={}
 for pin in pins:
  if not valid_text(pin,64) or not pin.is_valid_identifier() or seen.has(pin):return "Each linked standard needs a different route pin."
  seen[pin]=true
 if not site_scenes_valid(level.get("site_scenes",[])):return "A chapter has invalid tile dialogue."
 if not level.get("deployment_positions") is Array or level.deployment_positions.size()>MAX_DEPLOYMENTS or not level.deployment_positions.all(point_valid):
  return "A battle supports up to %d deployment tiles."%MAX_DEPLOYMENTS
 var conduct_keys={}
 var guard_escorts={}
 for key in ["enemies","hard_enemies"]:
  if not level.get(key) is Array or level[key].size()>MAX_ENEMY_PLACEMENTS:return "A battle supports up to 24 placements in each enemy group."
  for index in level[key].size():
   var enemy=level[key][index]
   if not enemy is Dictionary or not templates.classes.has(enemy.get("job")) or not point_valid(enemy.get("position")):
    return "An enemy needs a class and a tile."
   if enemy.get("ai","pursue") not in STRATEGIES or not valid_text(enemy.get("name",""),80):return "An enemy has an invalid strategy or name."
   if enemy.has(Rules.Commanders.APPEARANCE):
    var preset=enemy[Rules.Commanders.APPEARANCE]
    if not preset is String or Rules.Commanders.appearance_for(preset,enemy.job).is_empty():
     return "Choose an appearance made for the enemy’s class."
   if enemy.has(Rules.Commanders.FIELD_LINE):
    var line=enemy[Rules.Commanders.FIELD_LINE]
    if not valid_text(line,Rules.Commanders.FIELD_LINE_LIMIT) or line.strip_edges().is_empty() or "\n" in line or "\r" in line:
     return "Use one line of up to %d characters for an enemy’s first exchange."%Rules.Commanders.FIELD_LINE_LIMIT
   var commander=key=="enemies" and (index==0 or enemy.get("co_commander",false))
   if enemy.has("reserve_health") and (not commander or not integer(enemy.reserve_health,1,Rules.STAT_CAPS.max_hp)):
    return "Give reserve HP to a commander in the starting formation."
   var regular=not enemy.has("parley") and not commander
   if enemy.has("tonic_thief") and (not enemy.tonic_thief is bool or commander or enemy.job not in Rules.Treasure.THIEF_JOBS):
    return "Give tonic theft to a regular Duelist or Corsair."
   if enemy.has(Rules.Surrender.TERMS_LINE):
    var line=enemy[Rules.Surrender.TERMS_LINE]
    if not regular or not valid_text(line,Rules.Surrender.MAX_TERMS_LINE) or line.strip_edges().is_empty() or "\n" in line or "\r" in line:
     return "Give a regular enemy one line of up to 180 characters for surrender terms."
   if enemy.has(Rules.Surrender.PASS_KEY):
    var conduct=enemy[Rules.Surrender.PASS_KEY]
    if not valid_text(conduct,32) or not conduct.is_valid_identifier() or conduct_keys.has(conduct):
     return "Use a unique safe conduct key of up to 32 letters, digits or underscores. Start with a letter or underscore."
    if not regular:
     return "A named safe conduct event needs a regular enemy without a recruitment conversation."
    conduct_keys[conduct]=true
   if enemy.has("patrol_route"):
    if enemy.get("ai")!="sentry" or enemy.job=="Warden" or (key=="enemies" and (index==0 or enemy.get("co_commander",false))):
     return "Give a patrol route to an armed sentry outside the command."
    if not Rules.valid_patrol(enemy.patrol_route):
     return "Give the patrol two to six different waypoints."
   if enemy.get("ai","")=="retake" and (level.objective!="seize" or enemy.job=="Warden"):
    return "Give the retake order to an armed enemy on a seize map."
   if enemy.has("parley"):
    var talk=enemy.parley
    if not talk is Dictionary or not valid_text(talk.get("recruit"),40) or not valid_text(talk.get("speaker"),40) or not dialogue_valid(talk.get("lines")):return "A field talk needs a recruit, a speaker and valid dialogue."
   if enemy.has("raider") and not enemy.raider is bool:return "Choose a valid enemy retry behavior."
   if not integer(enemy.get("level",0),0,Rules.MAX_LEVEL):return "Set an enemy level from 0 to 99."
   if not integer(enemy.get("arrival_turn",1),1,99) or enemy.get("arrival_phase","player") not in ["player","enemy"]:
    return "Set an enemy arrival to a player or enemy phase between turns 1 and 99."
   if not enemy.get("arrive_on_defense",false) is bool:return "Choose whether an enemy arrives to contest the standards."
   if enemy.has("arrival_site") and (not valid_text(enemy.arrival_site,32) or not enemy.arrival_site.is_valid_identifier()):
    return "Choose a valid crossing for the reinforcement."
   var deadline=enemy.get("arrival_on_schedule",false)
   if not deadline is bool or (deadline and (not enemy.has("arrival_site") or enemy.get("arrival_phase","player")!="enemy" or enemy.get("arrive_on_defense",false))):
    return "A reserve with a crossing deadline needs a crossing and a scheduled enemy phase."
   if enemy.has("summon_caster") and (not valid_text(enemy.summon_caster,80) or enemy.summon_caster.is_empty()):
    return "Choose a named caster for the summon."
   if not enemy.get("co_commander",false) is bool:return "Choose whether the enemy is a co-commander."
   if enemy.get("co_commander",false) and (key!="enemies" or index==0 or not Rules.eligible_co_commander(enemy)):
    return "Give the co-commander role to a named enemy other than the first. Deploy them in both difficulties and clear their reserve and recruitment orders."
   if enemy.has("wing_mount") and (enemy.job!="Rider" or not enemy.wing_mount is bool or not enemy.wing_mount):return "Give a reedwing mount to a Rider."
   if enemy.has("item") and not gear_for(enemy.job).any(func(item):return item.id==enemy.item):
    return "An enemy has equipment their class cannot use."
   var reward: String=str(enemy.get("packed_gear",""))
   if reward==Rules.GearDrops.EQUIPPED:
    if not reward_gear().any(func(item):return item.id==enemy.get("item","")):
     return "Assign a specialty weapon or staff to recover the enemy's equipped item."
   elif enemy.has("packed_gear") and not reward_gear().any(func(item):return item.id==enemy.packed_gear):
    return "Choose a specialty item for recoverable enemy gear."
   if enemy.has(Rules.Pair.ENEMY_ESCORT):
    var escort=enemy[Rules.Pair.ENEMY_ESCORT]
    if key!="enemies" or not valid_text(escort,80) or guard_escorts.has(escort):
     return "Assign a shield escort to only one enemy in the starting formation."
    guard_escorts[escort]=index
 for index in guard_escorts.values():
  if Rules.Pair.enemy_escort_index(level.enemies,index)<0:
   return "Choose a named Knight starting beside a regular enemy for the shield escort."
 return ""

func gear_for(job: String) -> Array:
 var weapon=templates.classes[job].weapon
 return equipment.filter(func(item):return item.kind==weapon)

func reward_gear() -> Array:
 return equipment.filter(func(item):return item.id!=Rules.DEFAULT_ITEMS[item.kind])

func battle_problem(level: Dictionary,targets: Array[Dictionary]=[]) -> String:
 var occupied={}
 var folio=level.get("field_setting","")=="storybook"
 var ink_exits: Array[Vector2i]=[]
 var windbreak=Rules.Crosswinds.stop_scene(level)
 if not windbreak.is_empty():
  var sites=Rules.Crosswinds.windbreak_sites(level)
  var match_index=sites.find_custom(func(scene):return scene.get("id","")==windbreak)
  if match_index<0:return "Choose a regular tile dialogue for the windbreak."
  var position=sites[match_index].get("position",[])
  if not point_valid(position) or not walkable(level,position) or not route_from_deployment(level,Rules.Winch.point(position)):
   return "Connect the windbreak to the deployment area on foot."
 for order in level.get("ally_reserves",[]):
  if not walkable(level,order.position):return "Put allied reserves on passable landing tiles."
  if level.objective in ["defend","survive"] and int(order.turn)>int(level.turn_limit):
   return "Call allied reserves before the last player phase."
  if order.has("signal") and not level.get("site_scenes",[]).any(func(site):return site.id==order.signal):
   return "Choose an existing tile scene for the reserve’s signal."
 for tile in level.get("ridges",[]):
  if level.map[int(tile[1])][int(tile[0])] not in Rules.RIDGE_TERRAIN:return "Mark high ground on plain, path, or hill."
 if level.has("flood") and (level.flood.tiles.is_empty() or not level.flood.tiles.all(func(tile):return walkable(level,tile))):
  return "Paint the hazard on at least one passable tile."
 var flood_stop=Rules.Flood.stop_scene(level)
 if not flood_stop.is_empty():
  var stops=level.get("site_scenes",[]).filter(func(site):return site.id==flood_stop)
  if stops.is_empty() or not walkable(level,stops[0].position):return "Choose a flood stop on a passable tile scene."
  var point=Vector2i(stops[0].position[0],stops[0].position[1])
  if not route_from_deployment(level,point):return "Connect the flood stop to the deployment area."
 if level.deployment_positions.is_empty():return "Place at least one deployment tile."
 if level.enemies.is_empty():return "Place at least one enemy. The first enemy is the commander."
 if level.has("commander_withdrawal"):
  var retreat=level.commander_withdrawal
  var exit_issue=withdrawal_exit_problem(level,Rules.Winch.point(retreat.exit))
  if not exit_issue.is_empty():return exit_issue
  if level.has("press_facing"):return "A commander stationed inside a command press cannot withdraw."
  if level.objective in ["survive","defend"] and int(retreat.turn)>int(level.turn_limit):
   return "Start the commander’s withdrawal before the battle ends."
 var ferry_berths={}
 for site in Rules.Ferries.sites(level):
  if not walkable(level,site.position) or not walkable(level,site.ferry.other_berth):
   return "Put both ferry berths on passable battlefield tiles."
  var berths=Rules.Ferries.berths(site)
  var offset: Vector2i=berths[1]-berths[0]
  var span=absi(offset.x)+absi(offset.y)
  if offset.x*offset.y!=0 or span<2 or span>Rules.Ferries.MAX_SPAN:return "Put ferry berths two to twelve tiles apart in a straight line."
  for index in range(1,span):
   var tile: Vector2i=berths[0]+offset.sign()*index
   if level.map[tile.y][tile.x]!="~":return "Leave open water between the ferry berths."
  for tile in berths:
   if ferry_berths.has(tile):return "Give each ferry its own berths."
   ferry_berths[tile]=true
  for effect in ["armory","chest","barrier","escort","siege","reading","floodgate","opens_tile","signal_light","supply_post","recruit","stop_reserve","refill_tonics","engine_anchor"]:
   if site.has(effect):return "Give the ferry its own tile event."
 if level.has("anchor_network") and level.enemies[0].job!="Arcanist":return "An anchor network needs an Arcanist commander."
 for site in Rules.Anchors.sites(level):
  if level.presentation!="battlefield" or not walkable(level,site.position):
   return "Place an engine anchor on a walkable battlefield tile."
  for effect in ["armory","chest","barrier","escort","siege","reading","floodgate","opens_tile","signal_light","supply_post","recruit","stop_reserve","refill_tonics"]:
   if site.has(effect):return "Give the engine anchor its own tile event."
 if level.enemies[0].has("arrival_site"):return "The commander must deploy before a field trigger activates."
 for gate in level.get("exits",[]):
  var at=Rules.Winch.point(gate.position)
  if not walkable(level,gate.position):return "Connect each evacuation exit to a deployment tile."
  if not route_from_deployment(level,at):
   if not folio:return "Connect each evacuation exit to a deployment tile."
   ink_exits.append(at)
  if at.x not in [0,level.map[0].length()-1] and at.y not in [0,level.map.size()-1]:return "Place the exit on the edge of the field."
 if level.has("dispatch"):
  var station=level.dispatch.destination
  var desk=level.dispatch.get("pickup",level.objective_position)
  if Rules.Courier.pickup(level)==Vector2i(station[0],station[1]):return "Separate the dispatch and its receiving station."
  if not walkable(level,station) or not walkable(level,desk):return "Place the dispatch and its receiving station on passable tiles."
  var pickup=Vector2i(desk[0],desk[1])
  if not route_from_deployment(level,pickup) or not route_between(level,Vector2i(station[0],station[1]),[pickup]):
   return "Connect the dispatch to the deployment area and its receiving station."
 if not Rules.ReserveOrders.valid_orders(level):return "A shared order needs at least two sites on different tiles, each stopping a different reserve."
 var opened={};var emplacements={};var reading_tiles={};var relay_tiles={};var flood_controls={}
 var lifted={}
 var fixed_tiles=level.deployment_positions+[level.objective_position]+level.get("extra_standards",[])
 fixed_tiles.append_array(level.get("site_scenes",[]).map(func(site):return site.position))
 fixed_tiles.append_array(level.get("exits",[]).map(func(exit):return exit.position))
 fixed_tiles.append_array((level.enemies+level.hard_enemies).filter(Rules.delayed_enemy).map(func(enemy):return enemy.position))
 for scene in level.get("site_scenes",[]):
  if scene.has("ferry"):fixed_tiles.append(scene.ferry.other_berth)
  if scene.has("escort"):
   fixed_tiles.append(scene.escort.shelter)
   if scene.escort.has("refuge"):fixed_tiles.append(scene.escort.refuge.position)
   if scene.escort.has("holding"):fixed_tiles.append(scene.escort.holding.position)
 if level.has("dispatch"):fixed_tiles.append_array([level.dispatch.get("pickup",level.objective_position),level.dispatch.destination])
 var permanent_tiles=fixed_tiles.map(Rules.Winch.point)
 var ink_roads={}
 var return_wells={}
 var paper_doors: Array[Array]=[]
 var return_door_wells={}
 var ink_escorts=[]
 var ink_supplies={}
 var holding_tiles={}
 var blockaded_decks={}
 var ink_seal_tiles={}
 for site in level.get("site_scenes",[]):
  if site.get(Rules.InkSeals.FIELD,false):
   var tile=Rules.InkSeals.point(site)
   if level.get("field_setting","")!="storybook" or not walkable(level,site.position) or not route_from_deployment(level,tile) or ink_seal_tiles.has(tile):
    return "Give each ink seal a reachable tile on a storybook battlefield."
   if not site.lines.is_empty() or site.keys().any(func(key):return key not in ["id","position","name","action_label","lines",Rules.InkSeals.FIELD]):
    return "Give each ink seal its own tile scene."
   ink_seal_tiles[tile]=true
  if site.has(Rules.ReserveOrders.BLOCK_DECK):
   var blockade_problem=order_blockade_problem(level,site,permanent_tiles,blockaded_decks)
   if not blockade_problem.is_empty():return blockade_problem
  if site.get(Rules.Fog.CONTESTABLE,false) and not site in Rules.Fog.opening_signal_sites(level):
   return "Give a contestable lamp its own signal site."
  if site.has(Rules.Fog.REFLECTOR):
   var beams=site[Rules.Fog.REFLECTOR]
   if level.presentation=="valley_table" or not walkable(level,beams.rest) or not walkable(level,beams.turned):
    return "Aim the reflector at two passable tiles on the battlefield."
   if Rules.Fog.signal_center(site)==Rules.Fog.signal_center(site,true):
    return "Aim the reflector’s two beams at different tiles."
   if not site in Rules.Fog.opening_signal_sites(level):
    return "Give the reflector its own signal site."
  if site.get("signal_relay",false):
   if level.objective!="survive" or level.presentation=="valley_table" or Rules.Courier.required(level):return "A signal relay needs a survival battlefield."
   var point=Vector2i(site.position[0],site.position[1])
   if relay_tiles.has(point) or not route_from_deployment(level,point):return "Give each relay signal its own reachable tile."
   if ["shared_order","armory","supply_post","opens_tile"].any(func(kind):return site.has(kind)):return "Give each relay signal its own tile scene."
   relay_tiles[point]=true
  if site.has("reading"):
   if level.objective!="defend" or Rules.Courier.required(level) or level.has("exits"):return "Public readings need a defense chapter with a single position to protect."
   var tile=Vector2i(site.position[0],site.position[1])
   if not walkable(level,site.position) or not route_from_deployment(level,tile) or reading_tiles.has(tile):return "Give each public reading its own reachable tile."
   if site.lines.is_empty() or site.has("chest") or site.has("escort") or site.has("siege") or site.has("barrier") or site.has("opens_tile") or site.has("stop_reserve") or site.has("route_key"):return "Give each public reading its own spoken tile scene."
   reading_tiles[tile]=true
  if site.has("siege"):
   var tile=Rules.Bells.point(site)
   if level.presentation=="valley_table" or not walkable(level,site.position) or not route_from_deployment(level,tile):return "Put the siege station on a reachable battlefield tile."
   if site.has("barrier") or site.has("escort") or site.has("chest") or site.has("recruit") or site.has("opens_tile") or site.has("route_key") or site.get("signal_light",false) or site.get("refill_tonics",false) or not site.get("stop_reserve","").is_empty():return "Give the siege station its own tile scene."
   if emplacements.has(tile):return "Give each siege station its own crew position."
   emplacements[tile]=true
  if site.has("barrier"):
   var wall=Rules.Barriers.point(site)
   if Rules.Barriers.is_bridge(site):
    if level.presentation=="valley_table" or folio or not walkable(level,site.position) or level.map[wall.y][wall.x]!="=":return "Put the breakable deck on a bridge tile in a land battlefield."
    if permanent_tiles.count(wall)>1 or (level.has("press_facing") and wall in Rules.Press.tiles(level).values()):return "Move fixed battlefield markers off the breakable deck."
   elif level.presentation=="valley_table" or not wall_tile(level,wall):return "Put the breakable wall on a wall tile in a battlefield chapter."
   if site.has("escort") or site.has("chest") or site.has("recruit") or site.has("route_key") or site.has("opens_tile") or site.get("signal_light",false) or site.get("refill_tonics",false) or not site.get("stop_reserve","").is_empty():return "Use a separate tile scene for each breakable structure."
   if opened.has(wall):return "Give each barrier or winch its own tile."
   if not [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN].any(func(offset):return walkable(level,[wall.x+offset.x,wall.y+offset.y]) and route_from_deployment(level,wall+offset)):return "Connect an approach to the breakable structure to the deployment area."
   opened[wall]=true
  if site.has("escort"):
   if level.presentation=="valley_table" or site.has("route_key") or site.has("chest") or site.has("recruit") or site.has("opens_tile") or site.get("signal_light",false) or site.get("refill_tonics",false) or not site.get("stop_reserve","").is_empty():return "Give the civilians their own battlefield tile scene."
   var start=Rules.Civilians.point(site.position);var goal=Rules.Civilians.point(site.escort.shelter)
   if start==goal or not walkable(level,site.position) or not walkable(level,site.escort.shelter):return "Place the civilian and their shelter on separate passable tiles."
   if not route_between(level,goal,[start]) or not route_from_deployment(level,start):ink_escorts.append([start,goal])
   if site.escort.has("refuge"):
    var refuge=Rules.Civilians.point(site.escort.refuge.position)
    if refuge in [start,goal] or not walkable(level,site.escort.refuge.position):return "Give the alternate refuge its own passable tile."
    if not route_between(level,refuge,[start]) or not route_from_deployment(level,start):ink_escorts.append([start,refuge])
   if site.escort.has("holding"):
    var pen=site.escort.holding.position
    var tile=Rules.Civilians.point(pen)
    var shelter=[start,goal,Rules.Civilians.point(site.escort.get("refuge",{}).get("position",site.escort.shelter))]
    if tile in shelter or holding_tiles.has(tile) or not walkable(level,pen):return "Give the holding pen a separate passable tile."
    holding_tiles[tile]=true
    if not route_from_deployment(level,tile) or not route_between(level,goal,[tile]):ink_escorts.append([tile,goal])
  if site.has("chest"):
   var keeper=level.enemies.slice(1).filter(func(foe):return foe.get("name","")==site.chest.keeper and not foe.has("parley"))
   if keeper.size()!=1:return "Assign each chest a uniquely named ordinary keyholder available on all difficulties."
   if site.has("opens_tile") or site.has("recruit") or site.has("stop_reserve") or site.get("signal_light",false) or site.get("refill_tonics",false):return "Use a separate tile scene for chest rewards and other field actions."
   var spot=Vector2i(site.position[0],site.position[1])
   if not walkable(level,site.position) or not route_from_deployment(level,spot):return "Connect the chest to a deployment tile."
   if site.chest.has("raid"):
    var exit=site.chest.raid.exit
    var at_edge=int(exit[0]) in [0,level.map[0].length()-1] or int(exit[1]) in [0,level.map.size()-1]
    if level.presentation=="valley_table" or not at_edge or not walkable(level,exit) or exit==site.position:return "Give a raided chest a separate walkable exit at the edge of a battlefield."
    var raider=keeper[0]
    if raider.get("co_commander",false):return "Assign the chest raid to an enemy who can leave the battlefield."
    if raider.get("ai","pursue")=="guard" or raider.job=="Warden" or Rules.delayed_enemy(raider):return "A chest raider must be a mobile weapon user on the field at deployment."
    var assigned=Rules.Raids.sites(level).filter(func(other):return other.chest.keeper==site.chest.keeper)
    if assigned.size()>1:return "Give each raider only one chest order."
    var source=Vector2i(raider.position[0],raider.position[1])
    if not route_between(level,spot,[source]) or not route_between(level,Vector2i(exit[0],exit[1]),[spot]):return "Connect the keyholder, chest, and escape tile by land."
  if site.has(Rules.Treasure.BURIED_CACHE):
   var issue=buried_cache_problem(level,site)
   if not issue.is_empty():return issue
  if site.has("supply_post"):
   var problem=supply_post_problem(level,site)
   if not problem.is_empty():return problem
  if site.has("armory"):
   if level.presentation=="valley_table" or not walkable(level,site.position) or not route_from_deployment(level,Rules.Armory.point(site)):
    return "Place the field armory on a reachable battlefield tile."
   var exclusive=["barrier","siege","chest","escort","route_key","opens_tile","floodgate","reading","recruit","supply_post","shared_order"]
   if exclusive.any(func(key):return site.has(key)) or site.get("signal_light",false) or site.get("refill_tonics",false) or not site.get("stop_reserve","").is_empty():
    return "Give the field armory its own tile scene."
   if level.site_scenes.any(func(other):return other.id!=site.id and other.position==site.position):return "Give the field armory its own tile."
  if site.has(Rules.Winch.DISCOVER_FROM):
   if not site.has("armory") and (not folio or not site.has("floodgate") or site.floodgate.has("ink_supply")):
    return "Use a separate storybook well for a concealed road."
   var clues=Rules.Winch.clue_sites(level,site)
   var clue_index=clues.find_custom(func(clue):return clue.id==site[Rules.Winch.DISCOVER_FROM])
   if clue_index<0:return "Choose a dialogue-only tile event on a different tile to reveal the site."
   if site.has("armory") and not route_from_deployment(level,Rules.Winch.point(clues[clue_index].position)):
    return "Connect the armory’s clue to a deployment tile."
  if site.has("floodgate"):
   if level.presentation=="valley_table" or site.has("route_key") or site.has("opens_tile") or site.has("barrier") or site.has("siege") or site.has("escort") or site.has("chest") or site.has("reading") or site.has("recruit") or site.has("shared_order") or site.get("signal_light",false) or site.get("refill_tonics",false) or not site.get("stop_reserve","").is_empty():return "Give the floodgate its own site on a battlefield map."
   var control=Rules.Winch.point(site.position)
   if site.floodgate.has("light_radius") and (not folio or not Rules.Fog.supports_fog(level)):
    return "Far-bank light needs a storybook battlefield with fog support."
   if site.floodgate.get(Rules.Winch.SCOUT_LANDING,false) and (not folio or not Rules.Fog.supports_fog(level)):
    return "Scouted landings need a storybook battlefield with fog support."
   if site.floodgate.has("ink_turns") and not folio:return "Only storybook ink roads can fade."
   if site.floodgate.get(Rules.Winch.PRESS,false) and (not folio or not site.floodgate.has("ink_turns")):
    return "An ink press needs a storybook road that fades."
   if site.floodgate.has("jog") and not folio:return "Only storybook ink roads can bend."
   if site.floodgate.has("ink_pigment") and not folio:return "Only storybook ink roads use a pigment."
   if site.floodgate.get("sheltered",false) and not folio:return "Only storybook ink roads can provide cover."
   if site.floodgate.get(Rules.Winch.REWRITE,false) and not Rules.Winch.rewritable(level,site):
    return "Redirecting ink needs two routes at the same storybook well with a shared ink supply."
   if site.floodgate.has("ink_supply"):
    if not folio:return "Only storybook wells can share an ink supply."
    var supply=site.floodgate.ink_supply
    if not ink_supplies.has(supply):ink_supplies[supply]=[]
    ink_supplies[supply].append(site)
   if site.floodgate.has("eraser") and (not folio or site.floodgate.eraser not in Rules.Winch.mobile_operators(level)):
    return "Assign the ink eraser to a uniquely named mobile enemy in the opening or reserve roster."
   if site.floodgate.has(Rules.Winch.ENEMY_OPERATOR):
    if folio or site.floodgate[Rules.Winch.ENEMY_OPERATOR] not in Rules.Winch.mobile_operators(level):
     return "Assign the far winch to a uniquely named mobile enemy on a land battlefield."
   var existing=flood_controls.get(control,[])
   if not existing.is_empty():
    var siblings=Rules.Winch.branches_at(level,site) if folio else []
    if not existing.all(func(other):return other in siblings and other.floodgate.direction!=site.floodgate.direction):
     return "Give each floodgate its own control tile, or use one shared ink supply with different directions."
   flood_controls[control]=existing+[site]
   if not walkable(level,site.position):return "Place the ink well on its bank." if folio else "Connect the floodgate control to a deployment tile."
   if not folio and not route_from_deployment(level,control):return "Connect the floodgate control to a deployment tile."
   var crossing=floodgate_crossing(level,site)
   if not crossing.problem.is_empty():return crossing.problem
   if Rules.Winch.has_return_well(site):
    if not folio:return "Only storybook ink roads can have a return well."
    var bank=Rules.Winch.far_bank(site)
    if return_wells.has(bank) or level.site_scenes.any(func(other):return Rules.Winch.point(other.position)==bank):
     return "Give the return well its own tile on the opposite bank."
    return_wells[bank]=true
    ink_roads[bank]=crossing.span
   for tile in crossing.span:
    if opened.has(tile):return "Give each floodgate its own crossing."
    opened[tile]=true
   if site.floodgate.has("raises"):
    if folio:return "Use a linked deck on a land battlefield."
    var old_span=Rules.Winch.lifted_span(site)
    var step: Vector2i=Rules.Winch.FLOOD_DIRECTIONS[site.floodgate.direction]
    var old_banks=[old_span[0]-step,old_span[-1]+step]
    if not old_banks.all(func(tile):return walkable(level,[tile.x,tile.y])):
     return "Put both ends of the lifted deck next to passable banks."
    for tile in old_span:
     if not walkable(level,[tile.x,tile.y]) or level.map[tile.y][tile.x]!="=":
      return "Paint a continuous bridge for the linked winch to lift."
     if tile in permanent_tiles:return "Move the fixed battlefield marker off the lifted deck."
     if lifted.has(tile):return "Link each lifted bridge to only one winch."
     lifted[tile]=true
   if folio:ink_roads[control]=ink_roads.get(control,[])+crossing.span
  if site.has("opens_tile"):
   var latch=Vector2i(site.position[0],site.position[1])
   var gate=Vector2i(site.opens_tile[0],site.opens_tile[1])
   if level.presentation=="valley_table":return "Place winches on a battlefield chapter."
   if gate.y>=level.map.size() or gate.x>=level.map[gate.y].length() or level.map[gate.y][gate.x] not in ["~","#"]:return "Point the winch at a wall or water tile."
   if opened.has(gate):return "Give each winch its own crossing."
   if Rules.Winch.paper_door(level,site):
    if not walkable(level,site.position):return "Put the paper door’s well on a passable tile."
    var ends=[latch]
    if site.get(Rules.Winch.TWO_SIDED_DOOR,false):
     var other=Rules.Winch.door_end(site)
     if return_door_wells.has(other) or level.site_scenes.any(func(event):return Rules.Winch.point(event.position)==other):return "Leave the second paper-door well free of other tile events."
     return_door_wells[other]=true
     ends.append(other)
    paper_doors.append(ends)
   elif site.get(Rules.Winch.TWO_SIDED_DOOR,false):return "Drawing from either side requires a paper door."
   elif not walkable(level,site.position) or not route_from_deployment(level,latch):return "Connect the winch to a deployment tile."
   opened[gate]=true
  if not site.get(Rules.ReserveOrders.LATE_DIALOGUE,[]).is_empty():
   var incompatible=["armory","barrier","chest","escort","floodgate","opens_tile","reading","recruit","shared_order","siege","supply_post",Rules.Anchors.FIELD,Rules.Ferries.FIELD,Rules.Fog.REFLECTOR,Rules.ReserveOrders.BLOCK_DECK]
   if site.get("stop_reserve","").is_empty() or incompatible.any(func(key):return site.has(key)) or site.get("signal_light",false) or site.get("refill_tonics",false) or site.id==Rules.Flood.stop_scene(level):
    return "Give the late dialogue its own reserve interception site."
  if not site.get("stop_reserve","").is_empty():
   var reserves=(level.enemies+level.hard_enemies).filter(func(enemy):return Rules.delayed_enemy(enemy) and enemy.get("name","")==site.stop_reserve)
   if reserves.size()!=1:return "A reserve interception needs a unique named reinforcement."
 for wells in ink_supplies.values():
  if wells.size()<2:return "Give each shared ink supply at least two wells."
  var near=Rules.Winch.point(wells[0].position)
  var far=Rules.Winch.far_bank(wells[0])
  if wells.any(func(well):return well.floodgate.get(Rules.Winch.REWRITE,false)):
   if wells.any(func(well):return Rules.Winch.point(well.position)!=near or Rules.Winch.has_return_well(well)):
    return "Keep all routes for a rewritable supply at one well without return brushes."
  for well in wells.slice(1):
   if not route_between(level,Rules.Winch.point(well.position),[near]) or not route_between(level,Rules.Winch.far_bank(well),[far]):
    return "Connect both banks of the alternatives that share an ink supply."
 if not ink_roads.is_empty() or not paper_doors.is_empty() or not ink_exits.is_empty() or not ink_escorts.is_empty():
  var reachable=ink_route_tiles(level,ink_roads,true)
  for clue in ink_requirements(level).values():
   if reachable.has(clue):continue
   targets.append({"tile":clue,"kind":"ink_clue"})
   return "Connect the clue at %d, %d to deployment without its concealed road."%[clue.x,clue.y]
  var isolated=ink_roads.keys().filter(func(well):return not reachable.has(well))
  if not isolated.is_empty():
   for well in isolated:targets.append({"tile":well,"kind":"ink_well"})
   return "Ink well at %d, %d needs a path from deployment or a reachable ink road."%[isolated[0].x,isolated[0].y]
  for ends in paper_doors:
   if not ends.any(func(end):return reachable.has(end)):
    var well: Vector2i=ends[0]
    targets.append({"tile":well,"kind":"ink_well"})
    return "Connect the paper door’s well to deployment or another ink passage."
  var engineering=data.settings.get("engineering",false)
  var disconnected=ink_exits.filter(func(exit):return not engineering or not reachable.has(exit))
  if not disconnected.is_empty():
   for exit in disconnected:targets.append({"tile":exit,"kind":"exit"})
   return "Connect each evacuation exit to deployment. Ink roads count when field engineering is enabled."
  if not ink_escorts.is_empty():
   var decks={}
   if engineering:
    for span in ink_roads.values():
     for tile in span:decks[tile]=true
   for escort in ink_escorts:
    if not engineering or not reachable.has(escort[0]) or not route_between(level,escort[1],[escort[0]],decks):return "Connect the civilians, their shelter and the deployment area on passable terrain."
 if Rules.delayed_enemy(level.enemies[0]):return "The commander must start on the board."
 if level.objective=="defend":
  if not walkable(level,level.objective_position):return "Put the defense position on passable terrain."
  for enemy in level.enemies+level.hard_enemies:
   if Vector2i(enemy.position[0],enemy.position[1])==Vector2i(level.objective_position[0],level.objective_position[1]):
    return "Move the enemy deployment or reinforcement off the defense position."
 var goals=Rules.standard_tiles(level)
 if goals.size()>level.deployment_positions.size():return "Place at least %d deployment tiles to hold every standard."%goals.size()
 var standard_tiles={}
 for goal in goals:
  if standard_tiles.has(goal):return "Put each standard on its own tile."
  if not walkable(level,[goal.x,goal.y]):return "Put the seize objective on passable terrain." if goals.size()==1 else "Put all standards on passable terrain."
  standard_tiles[goal]=true
 for scene in level.get("site_scenes",[]):
  var has_dialogue=not scene.lines.is_empty() or Rules.personal_visits(scene).values().any(func(lines):return not lines.is_empty())
  if not scene.has("barrier") and (scene.get("signal_light",false) or has_dialogue or scene.get("refill_tonics",false) or scene.has("recruit") or not scene.get("stop_reserve","").is_empty()) and not walkable(level,scene.position):
   var event="recruitment site" if scene.has("recruit") else "tile dialogue" if has_dialogue else "tonic cache"
   return "Move the %s at %d, %d to passable terrain."%[event,scene.position[0],scene.position[1]]
 var arrival_sites=Rules.reserve_controls(level).map(func(site):return site.id)
 var casters=Rules.Summons.authored_casters(level).map(func(enemy):return enemy.name)
 for enemy in level.enemies+level.hard_enemies:
  if enemy.has("arrival_site") and enemy.arrival_site not in arrival_sites:return "Choose an existing crossing or signal for "+enemy.get("name",enemy.job)+"’s arrival."
  if enemy.has("arrival_site") and Rules.reserve_signal(level,enemy.arrival_site) and (not Rules.Fog.supports_fog(level) or not enemy.get("arrival_on_schedule",false)):
   return "Give a signal-triggered reserve a scheduled enemy phase."
  if not enemy.has("summon_caster"):continue
  if enemy==level.enemies[0] or not Rules.Summons.scheduled(enemy):return "Give the summon a scheduled enemy phase."
  if not enemy.summon_caster in casters:return "Choose a uniquely named Arcanist or Warden deployed in both difficulties."
 var positions=level.deployment_positions+level.enemies.map(func(enemy):return enemy.position)+level.hard_enemies.map(func(enemy):return enemy.position)
 for position in positions:
  if not walkable(level,position):return "Move the placement at %d, %d to passable terrain."%position
  var point=Vector2i(position[0],position[1])
  if occupied.has(point):return "Two deployments or enemies share tile %d, %d."%position
  occupied[point]=true
 for enemy in level.enemies+level.hard_enemies:
  if not enemy.has("patrol_route"):continue
  var issue=patrol_path_problem(level,enemy,enemy.patrol_route)
  if not issue.is_empty():return issue
 if level.has("press_facing"):
  var footprint=Rules.Press.tiles(level)
  for key in Rules.Press.PARTS:
   var tile=footprint[key]
   if not walkable(level,[tile.x,tile.y]) or occupied.has(tile) or not route_from_deployment(level,tile):
    return "Give the press three reachable, unoccupied tiles beside the commander."
 return ""

func patrol_path_problem(level: Dictionary,enemy: Dictionary,route: Array) -> String:
 var origin=Rules.Winch.point(enemy.position)
 for stop in route:
  if not walkable(level,stop) or not route_between(level,Rules.Winch.point(stop),[origin]):
   var name=enemy.get("name","")
   return "%s needs a land route to patrol waypoint %d, %d."%["The sentry" if name.is_empty() else name,stop[0],stop[1]]
 return ""

func valley_marks(index: int) -> Dictionary:
 var level=data.chapters[index].level
 if level.presentation!="valley_table":return {}
 var objective=Vector2i(level.objective_position[0],level.objective_position[1])
 var marks={}
 for prior in index:
  var route=data.chapters[prior].level
  var terrain=route.get("route_terrain","")
  if route.presentation=="valley_table" or terrain.is_empty():continue
  var tile=Valley.route_tile(route.route_position,Valley.board_size(level))
  if level.objective in ["seize","defend"] and tile==objective:continue
  marks[tile]={"terrain":terrain,"place":route.title if route.place.is_empty() else route.place}
 return marks

func battle_level(index: int) -> Dictionary:
 var level=data.chapters[index].level
 var marks=valley_marks(index)
 var scenes=level.get("site_scenes",[])
 var linked=scenes.any(func(scene):return scene.has("route_key"))
 var linked_standards=standard_pin_tiles(index)
 if marks.is_empty() and not linked and linked_standards.is_empty():return level
 var adjusted=level.duplicate()
 if not marks.is_empty():adjusted.map=level.map.duplicate()
 for tile in marks:paint(adjusted,tile,marks[tile].terrain)
 if not linked_standards.is_empty():
  adjusted.extra_standards=level.get("extra_standards",[])+linked_standards
 if linked:
  adjusted.site_scenes=scenes.map(func(scene):
   if not scene.has("route_key"):return scene
   var resolved=scene.duplicate()
   resolved.position=site_position(index,scene)
   var anchor=earlier_route_index(index,scene.route_key)
   if anchor>=0:resolved.revisit_chapter=anchor
   resolved.erase("route_key")
   return resolved)
 return adjusted

func earlier_route_index(index: int,key: String) -> int:
 if key.is_empty():return -1
 var anchor=index_for(key)
 if anchor<0 or anchor>=index or data.chapters[anchor].level.presentation=="valley_table":return -1
 return anchor

func site_position(index: int,site: Dictionary) -> Array:
 var anchor=earlier_route_index(index,site.get("route_key",""))
 if anchor<0:return site.position
 var tile=Valley.route_tile(data.chapters[anchor].level.route_position,Valley.board_size(data.chapters[index].level))
 return [tile.x,tile.y]

func bridge_spans(index: int) -> Array[Array]:
 var level=battle_level(index)
 var occupied={}
 for scene in level.get("site_scenes",[]):
  if scene.has("opens_tile"):occupied[Rules.Winch.point(scene.opens_tile)]=true
  if scene.has("floodgate"):
   for tile in Rules.Winch.water_span(scene):occupied[tile]=true
 var spans: Array[Array]=[]
 var bounds=Rect2i(0,0,level.map[0].length(),level.map.size())
 for y in level.map.size():
  for x in level.map[y].length():
   if level.map[y][x]!="~":continue
   var start=Vector2i(x,y)
   for direction in [Vector2i.RIGHT,Vector2i.DOWN]:
    var near: Vector2i=start-direction
    if not walkable(level,[near.x,near.y]):continue
    var tile=start
    var span: Array[Vector2i]=[]
    while bounds.has_point(tile) and level.map[tile.y][tile.x]=="~" and not occupied.has(tile) and span.size()<Rules.Winch.MAX_SPAN:
     span.append(tile)
     tile+=direction
    if not span.is_empty() and walkable(level,[tile.x,tile.y]) and span not in spans:spans.append(span)
 return spans

func local_guard_posts(index: int) -> Dictionary:
 var posts={}
 var level=data.chapters[index].level
 if level.objective!="seize":return posts
 for tile in level.get("extra_standards",[]):
  posts["%d,%d"%tile]={"tile":tile,"label":"Standard at (%d, %d)"%tile}
 for key in level.get("extra_standard_pins",[]):
  var anchor=earlier_route_index(index,key)
  if anchor<0:continue
  var place=data.chapters[anchor].level
  var tile=Valley.route_tile(place.route_position,Valley.board_size(level))
  posts[key]={"tile":[tile.x,tile.y],"label":place.place}
 return posts

func standard_pin_tiles(index: int) -> Array:
 var level=data.chapters[index].level
 var positions=[]
 if level.objective!="seize":return positions
 for key in level.get("extra_standard_pins",[]):
  var anchor=earlier_route_index(index,key)
  if anchor>=0:
   var tile=Valley.route_tile(data.chapters[anchor].level.route_position,Valley.board_size(level))
   positions.append([tile.x,tile.y])
 return positions

func timed_reserves(level: Dictionary) -> Array:
 var formation=level.enemies+level.hard_enemies
 var counts={}
 for entry in formation:
  var name=entry.get("name","");counts[name]=counts.get(name,0)+1
 return formation.slice(1).filter(func(entry):
  var name=entry.get("name","")
  return not name.is_empty() and counts[name]==1 and not entry.has("arrival_site") and not entry.get("arrive_on_defense",false) and not entry.has("summon_caster") and Rules.delayed_enemy(entry))

func route_link_problem(index: int) -> String:
 var chapter=data.chapters[index]
 for order in chapter.level.get("ally_reserves",[]):
  if not reserve_candidates(index).any(func(person):return person.id==order.recruit):
   return "Choose allied reserves who have joined by this chapter."
 if chapter.level.has("march_fork"):
  if index+3>=data.chapters.size():return "A fork needs two battles and a chapter where the roads meet."
  var fork=chapter.level.march_fork
  if fork.brief.strip_edges().is_empty():return "Write the question facing the company at the fork."
  for road in 2:
   var mission=data.chapters[index+road+1]
   var order=fork.roads[road]
   if mission.key!=order.mission:return "Reconnect the fork to the next two battles in Route."
   if mission.section or mission.level.has("march_fork"):return "Put both fork battles in the same section before another split."
   if order.order.strip_edges().is_empty():return "Write the order for each road."
   if not order.get("stop_reserve","").is_empty():
    var reunion=data.chapters[index+3].level
    var matches=(reunion.enemies+reunion.hard_enemies).filter(func(enemy):return enemy.get("name","")==order.stop_reserve)
    if matches.size()!=1 or not Rules.delayed_enemy(matches[0]):return "Choose one named reinforcement from the chapter where the roads meet."
 var candidates=[]
 for enemy in chapter.level.enemies+chapter.level.hard_enemies:
  if not enemy.has("parley"):continue
  var talk=enemy.parley
  var recruits=data.recruits.filter(func(person):return person.id==talk.recruit)
  if recruits.is_empty() or recruits[0].job!=enemy.job or talk.recruit=="lyra" or (not recruits[0].chapter.is_empty() and index_for(recruits[0].chapter)<=index):return "Choose a future recruit of the same class for the field talk."
  if (not chapter.level.enemies.is_empty() and chapter.level.enemies[0]==enemy) or talk.recruit in candidates:return "A field talk needs a unique recruit on a non-commander enemy."
  candidates.append(talk.recruit)
  if not talk.speaker.is_empty() and not data.recruits.any(func(person):return person.id==talk.speaker and not person.chapter.is_empty() and index_for(person.chapter)<=index):return "Choose a speaker available by this chapter."
 var launches={}
 var opening_signals={}
 var deliveries={}
 var supply_orders={}
 var detentions={}
 var diversions={}
 var approach_conditions=[]
 var has_truce=false
 var has_alternate_hazard=false
 var ferries=Rules.Ferries.sites(chapter.level).map(func(site):return site.id)
 var signals=Rules.Fog.opening_signal_sites(chapter.level).map(func(site):return site.id)
 var chests=Rules.Treasure.chests(chapter.level).map(func(site):return site.id)
 var supply_posts={}
 for site in Rules.SupplyPosts.sites(chapter.level):supply_posts[site.id]=int(site.supply_post.turn)
 var prisoners=Rules.Civilians.holding_sites(chapter.level).map(func(site):return site.id)
 var available_bridges=bridge_spans(index) if chapter.get("outcomes",[]).any(func(beat):return beat.has("bridge")) else []
 for beat in data.chapters[index].get("outcomes",[]):
  var source=index_for(beat.chapter)
  if source<0 or source>index or (source==index and beat.at=="opening"):return "Choose a battlefield event that happens before this conversation."
  if beat.get("truce",false):
   if has_truce or beat.at!="opening" or not Rules.Surrender.supports_truce(chapter.level):return "Give a battle with one commander and a held standard one ceasefire condition during the opening."
   has_truce=true
  if beat.has("bridge"):
   var span=Outcomes.bridge_tiles(beat.bridge).map(Rules.Winch.point)
   if beat.at!="opening" or span not in available_bridges:
    return "Choose a continuous bridge between two passable banks."
  if beat.has("guard") and (beat.at!="opening" or not local_guard_posts(index).has(beat.guard.standard) or beat.guard.company.strip_edges().is_empty()):
   return "Assign a named local company to an existing secondary standard during the opening."
  if beat.has("ferry"):
   if beat.at!="opening" or beat.ferry not in ferries:return "Choose an existing ferry for the opening consequence."
   if launches.has(beat.ferry):return "Give each ferry one launch condition."
   launches[beat.ferry]=true
  if beat.has("signal"):
   if beat.at!="opening" or beat.signal not in signals:return "Choose a signal with no other tile effects for the opening consequence."
   if opening_signals.has(beat.signal):return "Give each signal one lighting condition."
   opening_signals[beat.signal]=true
  if beat.has("cache"):
   if beat.at!="opening" or beat.cache not in chests:return "Choose an existing chest for the opening consequence."
   if deliveries.has(beat.cache):return "Give each chest one delivery condition."
   deliveries[beat.cache]=true
  if beat.has("supply_raid"):
   var order=beat.supply_raid
   if beat.at!="opening" or not supply_posts.has(order.site):return "Choose an existing supply post for the opening consequence."
   if supply_orders.has(order.site):return "Give each supply post one alternate raid condition."
   if int(order.turn)==supply_posts[order.site]:return "Choose a different raid phase for the supply post."
   supply_orders[order.site]=true
  if beat.has("prisoner"):
   if beat.at!="opening" or beat.prisoner not in prisoners:return "Choose a civilian with a holding pen for the opening consequence."
   if detentions.has(beat.prisoner):return "Give each prisoner one opening condition."
   detentions[beat.prisoner]=true
  if beat.has("reserve_route"):
   var route=beat.reserve_route
   var eligible=timed_reserves(chapter.level).filter(func(entry):return entry.name==route.name)
   if beat.at!="opening" or eligible.is_empty():
    return "Choose a named reserve with a timed arrival for the opening consequence."
   if diversions.has(route.name):return "Give each reserve one alternate arrival condition."
   var level=battle_level(index)
   var tile=Rules.Winch.point(route.position)
   var occupied=level.deployment_positions.map(Rules.Winch.point)+Rules.marked_objective_tiles(level)
   for entry in level.enemies+level.hard_enemies:
    if entry.get("name","")!=route.name:occupied.append(Rules.Winch.point(entry.position))
   if not walkable(level,route.position) or tile in occupied or tile in diversions.values():
    return "Choose a clear, passable alternate arrival tile for the reserve."
   var schedule=Rules.reinforcement_schedule(eligible[0],level)
   var turn=int(route.get("turn",schedule.turn))
   if turn==1 and schedule.phase=="player":return "Choose turn 2 or later for a player-phase reserve."
   if tile==Rules.Winch.point(eligible[0].position) and turn==int(schedule.turn):
    return "Change the reserve’s arrival turn or tile."
   diversions[route.name]=tile
  if beat.has("hazard_turn"):
   var hazard=chapter.level.get("flood",{})
   if beat.at!="opening" or hazard.is_empty() or has_alternate_hazard:
    return "Give a scheduled hazard one alternate opening phase."
   if int(beat.hazard_turn)==int(hazard.first):return "Choose a different first phase for the hazard."
   has_alternate_hazard=true
  if beat.has("approach"):
   if beat.at!="opening":return "Assign the forward approach to an opening consequence."
   var condition=[Outcomes.token(source,beat.event),beat.seen]
   if condition in approach_conditions:return "Choose a different consequence for each forward approach."
   approach_conditions.append(condition)
   var level=battle_level(index)
   if beat.approach.positions.size()>=level.deployment_positions.size():return "Leave at least one starting tile on the main approach."
   var fixed_tiles=level.deployment_positions.map(Rules.Winch.point)
   fixed_tiles.append_array(Rules.marked_objective_tiles(level))
   fixed_tiles.append_array((level.enemies+level.hard_enemies).map(func(foe):return Rules.Winch.point(foe.position)))
   fixed_tiles.append_array(level.get("exits",[]).map(func(gate):return Rules.Winch.point(gate.position)))
   for position in beat.approach.positions:
    var tile=Rules.Winch.point(position)
    if not walkable(level,position) or tile in fixed_tiles:return "Give the forward approach its own clear starting tiles."
    fixed_tiles.append(tile)
  if source==index and beat.event in Rules.Forks.EVENTS:return "A march choice can affect story scenes after leaving its council."
  if beat.event not in Outcomes.events(data.chapters[source].level,data.chapters[source].get("exchanges",[])):return "Choose an existing battlefield event for the story consequence."
 var level=data.chapters[index].level
 for scene in level.get("site_scenes",[]):
  if scene.has("route_key") and earlier_route_index(index,scene.route_key)<0:
   return "Tile dialogue must follow a route pin from an earlier chapter."
 if level.objective=="seize":
  for key in level.get("extra_standard_pins",[]):
   if earlier_route_index(index,key)<0:return "A required standard must follow a route pin from an earlier chapter."
 return ""

func battle_readiness(index: int) -> Dictionary:
 var link_issue=route_link_problem(index)
 if not link_issue.is_empty():return {"title":"Needs edits","description":link_issue}
 var level=battle_level(index)
 var targets: Array[Dictionary]=[]
 var issue=battle_problem(level,targets)
 if not issue.is_empty():return {"title":"Needs edits","description":issue,"targets":targets}
 var goals=Rules.marked_objective_tiles(level)
 var isolated=goals.filter(func(goal):return not route_from_deployment(level,goal))
 if not isolated.is_empty() and level.get("field_setting","")=="storybook" and data.settings.get("engineering",false):
  var ink_roads={}
  for site in level.get("site_scenes",[]):
   if site.has("floodgate"):
    var well=Rules.Winch.point(site.position)
    var span=Rules.Winch.water_span(site)
    ink_roads[well]=ink_roads.get(well,[])+span
    if Rules.Winch.has_return_well(site):ink_roads[Rules.Winch.far_bank(site)]=span
  var reachable=ink_route_tiles(level,ink_roads,true)
  isolated=isolated.filter(func(goal):return not reachable.has(goal))
 if isolated.is_empty():return {"title":"Ready","description":""}
 var message="The defense position is cut off from every deployment tile."
 if level.objective=="seize":
  message="The seize tile is cut off from every deployment tile." if goals.size()==1 else "A required standard is cut off from every deployment tile."
 for goal in isolated:targets.append({"tile":goal,"kind":level.objective})
 return {"title":"Check the route","description":message,"targets":targets}

func wall_tile(level: Dictionary,tile: Vector2i) -> bool:
 return tile.y>=0 and tile.y<level.map.size() and tile.x>=0 and tile.x<level.map[tile.y].length() and level.map[tile.y][tile.x]=="#"

func route_from_deployment(level: Dictionary,goal: Vector2i) -> bool:
 var deployments=level.deployment_positions.map(func(point):return Vector2i(point[0],point[1]))
 return route_between(level,goal,deployments)

func buried_cache_problem(level: Dictionary,site: Dictionary) -> String:
 var field=Rules.Treasure.BURIED_CACHE
 if level.presentation=="valley_table" or not Rules.Treasure.can_bury_at(site):
  return "Place the buried cache in its own tile event on a battlefield."
 var cache=site[field]
 var clues=Rules.Winch.clue_sites(level,site)
 var index=clues.find_custom(func(clue):return clue.id==cache.clue)
 if index<0:return "Choose a separate dialogue tile as the buried cache’s clue."
 var origin=Rules.Winch.point(clues[index].position)
 var point=Rules.Winch.point(site.position)
 var offset=(point-origin).abs()
 if point==origin or offset.x+offset.y>int(cache.radius):return "Put the buried cache on a different tile inside the clue’s search radius."
 if not walkable(level,site.position) or not route_from_deployment(level,point):return "Connect the buried cache to a deployment tile."
 return ""

func floodgate_crossing(level: Dictionary,site: Dictionary) -> Dictionary:
 var span=Rules.Winch.water_span(site)
 var bank=Rules.Winch.far_bank(site)
 if not walkable(level,[bank.x,bank.y]):return {"problem":"End the floodgate span at a passable bank."}
 var bounds=Rect2i(0,0,level.map[0].length(),level.map.size())
 for tile in span:
  if not bounds.has_point(tile) or level.map[tile.y][tile.x]!="~":
   return {"problem":"The floodgate must cross a continuous stretch of water."}
 return {"problem":"","span":span}

func ink_well_access(level: Dictionary) -> Dictionary:
 var access={};var roads={};var claimed={};var invalid={};var controls={};var returns={}
 for site in level.get("site_scenes",[]):
  if not site.has("floodgate"):continue
  var well=Rules.Winch.point(site.position)
  var earlier=controls.get(well,[])
  if not earlier.is_empty():
   var siblings=Rules.Winch.branches_at(level,site)
   if not earlier.all(func(other):return other in siblings and other.floodgate.direction!=site.floodgate.direction):invalid[well]=true
  controls[well]=earlier+[site]
  access[well]="blocked"
  var crossing=floodgate_crossing(level,site)
  if not walkable(level,site.position) or not crossing.problem.is_empty():
   invalid[well]=true;continue
  for tile in crossing.span:
   if claimed.has(tile):invalid[well]=true;invalid[claimed[tile]]=true
   claimed[tile]=well
  roads[well]=roads.get(well,[])+crossing.span
  if Rules.Winch.has_return_well(site):returns[Rules.Winch.far_bank(site)]=site
 for well in invalid:roads.erase(well)
 for bank in returns:
  var site=returns[bank]
  if roads.has(Rules.Winch.point(site.position)):
   roads[bank]=Rules.Winch.water_span(site)
   access[bank]="blocked"
 var initial=ink_route_tiles(level,{})
 var reachable=ink_route_tiles(level,roads,true)
 var requirements=ink_requirements(level)
 for well in roads:
  if requirements.has(well) and not reachable.has(requirements[well]):continue
  if initial.has(well):access[well]="opening"
  elif reachable.has(well):access[well]="linked"
 return access

func ink_requirements(level: Dictionary) -> Dictionary:
 var events={}
 var requirements={}
 for site in level.get("site_scenes",[]):events[site.id]=Rules.Winch.point(site.position)
 for site in level.get("site_scenes",[]):
  if not site.has("floodgate") or not site.has(Rules.Winch.DISCOVER_FROM):continue
  var clue=events.get(site[Rules.Winch.DISCOVER_FROM],Vector2i(-1,-1))
  requirements[events[site.id]]=clue
  if Rules.Winch.has_return_well(site):requirements[Rules.Winch.far_bank(site)]=clue
 return requirements

func ink_route_tiles(level: Dictionary,ink_roads: Dictionary,include_paper_doors=false) -> Dictionary:
 var frontier=level.deployment_positions.map(Rules.Winch.point)
 var visited={}
 for tile in frontier:visited[tile]=true
 var pending=ink_roads.duplicate()
 var requirements={}
 var revealed_by={}
 if not pending.is_empty():
  requirements=ink_requirements(level)
  for well in requirements:
   var clue=requirements[well]
   if not revealed_by.has(clue):revealed_by[clue]=[]
   revealed_by[clue].append(well)
 if include_paper_doors:
  for site in level.get("site_scenes",[]):
   if not Rules.Winch.paper_door(level,site) or not walkable(level,site.position):continue
   var well=Rules.Winch.point(site.position)
   pending[well]=pending.get(well,[])+[Rules.Winch.point(site.opens_tile)]
   if site.get(Rules.Winch.TWO_SIDED_DOOR,false):
    var other=Rules.Winch.door_end(site)
    pending[other]=pending.get(other,[])+[Rules.Winch.point(site.opens_tile)]
 while not frontier.is_empty():
  var point=frontier.pop_back()
  for well in [point]+revealed_by.get(point,[]):
   if not pending.has(well) or not visited.has(well):continue
   if requirements.has(well) and not visited.has(requirements[well]):continue
   for deck in pending[well]:
    if not visited.has(deck):visited[deck]=true;frontier.append(deck)
   pending.erase(well)
  for direction in Tactics.DIRECTIONS:
   var next=point+direction
   if not visited.has(next) and walkable(level,[next.x,next.y]):
    visited[next]=true;frontier.append(next)
 return visited

func withdrawal_exit_problem(level: Dictionary,point: Vector2i) -> String:
 if point.x not in [0,level.map[0].length()-1] and point.y not in [0,level.map.size()-1]:
  return "Put the commander’s exit on the edge of the battlefield."
 if not walkable(level,[point.x,point.y]) or not route_between(level,point,[Rules.Winch.point(level.enemies[0].position)]):
  return "Connect the commander to the exit over passable ground."
 return ""

func route_between(level: Dictionary,goal: Vector2i,origins: Array,decks: Dictionary={}) -> bool:
 var frontier=[goal]
 var visited={goal:true}
 while not frontier.is_empty():
  var point=frontier.pop_back()
  if point in origins:return true
  for direction in Tactics.DIRECTIONS:
   var next=point+direction
   if not visited.has(next) and (decks.has(next) or walkable(level,[next.x,next.y])):
    visited[next]=true;frontier.append(next)
 return false

func order_blockade_problem(level: Dictionary,site: Dictionary,fixed_tiles: Array,blockades: Dictionary) -> String:
 var deck=Rules.Winch.point(site[Rules.ReserveOrders.BLOCK_DECK])
 var offset=(deck-Rules.Winch.point(site.position)).abs()
 var incompatible=["opens_tile","floodgate","barrier","escort","chest","armory","siege","reading","supply_post",Rules.Ferries.FIELD,Rules.Anchors.FIELD]
 if level.presentation!="valley_table" or not site.has("shared_order") or incompatible.any(func(key):return site.has(key)) or site.get("signal_light",false):
  return "Give the blockade its own shared order on a war-table chapter."
 if not walkable(level,[deck.x,deck.y]) or level.map[deck.y][deck.x]!="=" or offset.x+offset.y!=1:
  return "Choose a bridge deck beside the blockade order."
 if deck in fixed_tiles or blockades.has(deck):return "Keep the blockade deck free of other sites, placements and orders."
 blockades[deck]=true
 var diverted=level.duplicate()
 diverted.map=level.map.duplicate()
 var row: String=diverted.map[deck.y]
 diverted.map[deck.y]=row.left(deck.x)+"~"+row.substr(deck.x+1)
 var origins=level.deployment_positions.map(Rules.Winch.point)
 if Rules.marked_objective_tiles(level).any(func(tile):return not route_between(diverted,tile,origins)):
  return "Leave another route from deployment to each objective after the blockade."
 return ""

func playtest_problem(selected=-1) -> String:
 var issue=structural_problem(data)
 return _playtest_content_problem(selected) if issue.is_empty() else issue

func playtest_readiness(selected: int) -> Array[String]:
 var structure=structural_problem(data)
 if not structure.is_empty():return [structure,structure]
 var campaign_problem=_playtest_content_problem(-1)
 var selected_problem=_playtest_content_problem(selected) if not campaign_problem.is_empty() else ""
 return [campaign_problem,selected_problem]

func _playtest_content_problem(selected: int) -> String:
 var indices=range(data.chapters.size()) if selected<0 else [selected]
 for index in indices:
  var issue=route_link_problem(index)
  if not issue.is_empty():return "Chapter %d · %s"%[index+1,issue]
  issue=battle_problem(battle_level(index))
  if not issue.is_empty():return "Chapter %d · %s"%[index+1,issue]
 return company_problem()

func reserve_candidates(index: int) -> Array:
 return data.recruits.filter(func(person):
  return person.id!="lyra" and not person.chapter.is_empty() and index_for(person.chapter) in range(index+1))

func company_problem() -> String:
 for person in data.recruits:
  if not person.has("epilogue_event"):continue
  var passage=person.epilogue_event
  var source=index_for(passage.chapter)
  if source<0 or passage.event not in Outcomes.events(data.chapters[source].level,data.chapters[source].get("exchanges",[])):
   return "Choose an existing battlefield event for %s’s epilogue."%person.name
  if passage.living.strip_edges().is_empty() and passage.memorial.strip_edges().is_empty():
   return "Write a survivor or memorial passage for %s’s epilogue."%person.name
 var leader=data.recruits.filter(func(recruit):return recruit.id=="lyra")[0]
 if leader.chapter!=data.chapters[0].key:return "Set the company leader’s arrival to the first chapter."
 if data.opening_company.size()>data.chapters[0].level.deployment_positions.size():
  return "Add first-chapter deployment tiles for the opening company."
 var starting=data.recruits.filter(func(recruit):return recruit.chapter==data.chapters[0].key).map(func(recruit):return recruit.id)
 if not data.opening_company.all(func(id):return id in starting):return "The opening company can only use recruits who have arrived."
 return ""

func catalogue_equipment(id: String) -> Dictionary:
 for item in equipment:
  if item.id==id:return item
 return {}

static func equipment_fields(item: Dictionary) -> Array:
 var fields=["heal","weight"] if item.kind=="staff" else ["might","hit","crit","weight"]
 if item.id!=Rules.DEFAULT_ITEMS[item.kind]:fields.append_array(["uses","required_rank","stock_chapter"])
 return fields

static func stock_equipment_value(item: Dictionary,field: String):
 match field:
  "uses":return Rules.Wear.capacity(Rules,item)
  "required_rank":return Rules.Workshop.requirement(item)
  "stock_chapter":return ""
 return item[field]

func equipment_value(item: Dictionary,field: String):
 return data.get("equipment_tuning",{}).get(item.id,{}).get(field,stock_equipment_value(item,field))

func tune_equipment(item: Dictionary,field: String,value):
 var records=data.get("equipment_tuning",{})
 var record=records.get(item.id,{})
 if value==stock_equipment_value(item,field):record.erase(field)
 else:record[field]=value
 if record.is_empty():records.erase(item.id)
 else:records[item.id]=record
 if records.is_empty():data.erase("equipment_tuning")
 else:data.equipment_tuning=records

func equipment_tuning_problem(records,chapter_keys: Dictionary) -> String:
 if not records is Dictionary or records.size()>equipment.size():return "Use a catalogue item for each equipment edit."
 for id in records:
  if not id is String:return "Use a catalogue item for each equipment edit."
  var item=catalogue_equipment(id)
  var record=records[id]
  if item.is_empty() or not record is Dictionary or record.is_empty():return "Use a catalogue item for each equipment edit."
  var fields=equipment_fields(item)
  for field in record:
   if field not in fields:return "This item cannot change that equipment property."
   var value=record[field]
   if field=="stock_chapter":
    if not value is String or not chapter_keys.has(value):return "Choose a campaign chapter to open the equipment stock."
   else:
    var bounds=EQUIPMENT_TUNING[field]
    if not integer(value,bounds.minimum,bounds.maximum):return "%s must be from %d to %d."%[bounds.label,bounds.minimum,bounds.maximum]
 return ""

func compile_equipment_tuning() -> Dictionary:
 var records=data.get("equipment_tuning",{}).duplicate(true)
 for id in records:
  var record=records[id]
  if record.has("stock_chapter"):
   record.unlock=index_for(record.stock_chapter)
   record.erase("stock_chapter")
   if not record.has("required_rank"):record.required_rank=stock_equipment_value(catalogue_equipment(id),"required_rank")
 return records

func save_signature() -> String:
 var canonical=JSON.parse_string(encode())
 for key in Settings.OPTIONAL:
  if not canonical.settings.get(key,false):canonical.settings.erase(key)
 if canonical.get("equipment_tuning",{}).is_empty():canonical.erase("equipment_tuning")
 return JSON.stringify(canonical,"",true,true).sha256_text()

func compiled_outcome_token(content: Dictionary,chapter_key: String,event: String) -> String:
 var source=index_for(chapter_key)
 if event in Outcomes.COMMANDER_EVENTS and source>=0 and source<content.chapters.size():
  content.chapters[source].track_commander_fate=true
 return Outcomes.token(source,event)

func compile(include_save_signature=true) -> Dictionary:
 var content=templates.duplicate(true)
 content.title=data.title
 if data.has("equipment_tuning"):content.equipment_tuning=compile_equipment_tuning()
 if data.has("guest_speakers"):
  content.guest_speakers={}
  for guest in data.guest_speakers:content.guest_speakers[guest.id]=guest.duplicate(true)
 var picture=route_texture()
 if picture!=null:content.route_atlas=picture
 if include_save_signature:
  content.authoring_signature=save_signature()
 content.opening_company=data.opening_company.duplicate()
 content.chapters=[]
 content.section_starts=[]
 var relief={}
 var scenes=[]
 for index in data.chapters.size():
  var chapter=data.chapters[index]
  var authored=battle_level(index)
  var level={}
  for field in LEVEL_FIELDS:
   if authored.has(field):level[field]=authored[field]
  level=level.duplicate(true)
  var note=route_note(index)
  if not note.is_empty():level.route_note=note
  if chapter.has("phase_scenes"):level.phase_scenes=chapter.phase_scenes.duplicate(true)
  if chapter.has("exchanges"):level.exchanges=chapter.exchanges.duplicate(true)
  level.id=index
  level.boss=level.enemies[0].get("name","") if not level.enemies.is_empty() else ""
  if level.boss.is_empty():level.boss="Garrison commander"
  level.deployment=level.deployment_positions.size()
  level.enemy_count=level.enemies.size()
  if chapter.source>=0:
   var original=templates.chapters[int(chapter.source)]
   if level.map==original.map and level.environment==original.environment:
    level.landmarks=original.get("landmarks",[]).duplicate(true)
    if not level.has("lighting") and original.has("lighting"):level.lighting=original.lighting.duplicate(true)
  if chapter.section:
   content.section_starts.append(index)
   if chapter.has("relief_company"):relief[index]=chapter.relief_company.duplicate()
  content.chapters.append(level)
  var cinematic={"opening":chapter.opening.duplicate(true),"closing":chapter.closing.duplicate(true)}
  if chapter.has("outcomes"):
   cinematic.outcomes=[]
   for beat in chapter.outcomes:
    var outcome_token=compiled_outcome_token(content,beat.chapter,beat.event)
    if beat.has("bridge"):Outcomes.add_promised_bridge(level,beat,outcome_token)
    if beat.has("guard"):
     if not level.has("local_companies"):level.local_companies=[]
     level.local_companies.append({"token":outcome_token,"seen":beat.seen,"position":local_guard_posts(index)[beat.guard.standard].tile.duplicate(),"company":beat.guard.company,"job":beat.guard.get("job",Rules.Watch.JOBS[0])})
    if beat.has("ferry"):
     for site in Rules.Ferries.sites(level):
      if site.id==beat.ferry:site.ferry.launch={"token":outcome_token,"seen":beat.seen}
    if beat.has("signal"):
     if not level.has("opening_signals"):level.opening_signals={}
     level.opening_signals[beat.signal]={"token":outcome_token,"seen":beat.seen}
    if beat.has("cache"):
     for site in Rules.Treasure.chests(level):
      if site.id==beat.cache:site.chest.delivery={"token":outcome_token,"seen":beat.seen}
    if beat.has("supply_raid"):
     if not level.has("opening_supply_raids"):level.opening_supply_raids={}
     level.opening_supply_raids[beat.supply_raid.site]={"token":outcome_token,"seen":beat.seen,"turn":int(beat.supply_raid.turn)}
    if beat.has("prisoner"):
     for site in Rules.Civilians.holding_sites(level):
      if site.id==beat.prisoner:site.opening_detention={"token":outcome_token,"seen":beat.seen}
    if beat.has("reserve_route"):Rules.ReserveOrders.add_alternate_arrival(level,beat,outcome_token)
    if beat.has("hazard_turn"):Rules.Flood.add_alternate_opening(level,beat,outcome_token)
    if beat.has("approach"):Outcomes.add_forward_approach(level,beat,outcome_token)
    if beat.get("truce",false):
     level.commander_truce={"token":outcome_token,"seen":beat.seen}
     level.track_commander_fate=true
    cinematic.outcomes.append({"at":beat.at,"token":outcome_token,"seen":beat.seen,"lines":beat.lines.duplicate(true),
     "origin":index_for(beat.chapter),"event":beat.event})
  scenes.append(cinematic)
 var roster_by_id={}
 content.epilogue_events={}
 for recruit in content.roster:roster_by_id[recruit.id]=recruit
 for authored in data.recruits:
  if authored.has("portrait_image"):
   if not content.has("recruit_portraits"):content.recruit_portraits={}
   content.recruit_portraits[authored.id]=authored.portrait_image
  if authored.has("sprite_image"):
   if not content.has("recruit_map_sprites"):content.recruit_map_sprites={}
   content.recruit_map_sprites[authored.id]=authored.sprite_image
  if authored.has("epilogue_event"):
   var passage=authored.epilogue_event
   content.epilogue_events[authored.id]={"token":compiled_outcome_token(content,passage.chapter,passage.event),"living":passage.living.strip_edges(),"memorial":passage.memorial.strip_edges()}
  if roster_by_id.has(authored.id):
   apply_recruit(roster_by_id[authored.id],authored)
  else:
   content.roster.append(build_recruit(authored))
 if data.has("bonds"):
  content.bonds=data.bonds.duplicate(true)
  for bond in content.bonds:bond.chapters=bond.chapters.map(index_for)
 if data.chapters.any(func(chapter):return chapter.has("section_scenes")):compile_section_scenes(content)
 if data.has("legacy_stock"):content.legacy_stock=data.legacy_stock.duplicate(true)
 if data.has("legacy_arrivals"):compile_legacy_arrivals(content)
 if data.has("rescue_window"):content.rescue_window=int(data.rescue_window)
 if data.has("sacrifice_tuning"):content.sacrifice_tuning=data.sacrifice_tuning.duplicate()
 if data.has("retry_tuning"):content.retry_tuning=data.retry_tuning.duplicate()
 if not relief.is_empty():content.section_relief=relief
 return {"content":content,"story":{"chapters":scenes},"settings":data.settings.duplicate(true)}

static func prepare_playtest(game,settings: Dictionary,start: int,seed_value: int,pressure: int,deploy_company=true,prior_losses: Array=[]):
 game.new_campaign(settings.permadeath);game.chapter=start
 for setting in Settings.SWITCHES:Settings.set_enabled(game,setting.key,settings.get(setting.key,false))
 if seed_value>=0:
  game.rng.seed=seed_value
  if game.trials.flags.variable_growth:game.run_id=Rules.Growth.identity_for_seed(seed_value)
 game.trials.pressure=pressure
 if game.permadeath and start>0 and not prior_losses.is_empty():record_playtest_losses(game,prior_losses)
 if deploy_company and start>0:
  if game.content.get("section_relief",{}).has(start):game.trials.arrive(game)
  game.deployed=game.available().slice(0,int(game.info().deployment)).map(func(unit):return unit.id)

func deployment_routes(index: int,profile: String,condition: Array=[]) -> Dictionary:
 var flying=profile=="Reedwing"
 var job="Rider" if flying else profile
 if not templates.classes.has(job):return {}
 var compiled=compile(false)
 var game=Rules.new(compiled.content)
 prepare_playtest(game,compiled.settings,index,0,0,false)
 game.trials.flags.fog=false
 var approaches=Rules.authored_approaches(game.info())
 for approach in approaches:
  if [approach.token,approach.seen]!=condition:continue
  if approach.seen:game.story_seen.append(approach.token)
  game.forward_deployment=true
  game.forward_approach_token=approach.token
  break
 var positions=game.deployment_tiles()
 var origins=positions.map(Rules.Winch.point)
 if origins.is_empty():return {}
 var unit=templates.classes[job].merged({"id":"approach","job":job,"team":"player","airborne":flying})
 unit.max_hp=unit.hp
 game.Riding.apply_field(unit,game.Riding.restricted(game))
 var allowance=game.movement_allowance(unit)
 var board=game.board_size()
 var costs=game.reachable(unit,{},board.x*board.y*4,false,false,null,origins)
 return {"costs":costs,"allowance":allowance,"dismounted":unit.get("dismounted",false),
  "positions":positions,"approaches":approaches,"approach":game.deployment_approach()}

static func record_playtest_losses(game,prior_losses: Array):
 game.chapter-=1
 var fallen=game.available().filter(func(unit):return unit.id!="lyra" and unit.id in prior_losses)
 for recruit in fallen:
  recruit.fallen=true;recruit.fallen_chapter=game.chapter;recruit.hp=0
  game.units.append(recruit.merged({"team":"player"},true))
 game.trials.record_losses(game)
 game.units.clear()
 game.chapter+=1

func compile_section_scenes(content: Dictionary):
 content.trial_scenes={}
 content.trial_titles={}
 for id in base_trial_scenes:
  if id.begins_with("volunteer_"):
   content.trial_scenes[id]=base_trial_scenes[id].duplicate(true)
   content.trial_titles[id]=Trials.SCENE_TITLES[id]
 for index in content.section_starts:
  var chapter=data.chapters[index]
  var definitions=chapter.section_scenes if chapter.has("section_scenes") else section_scene_defaults(int(chapter.source))
  for kind in definitions:
   var scene=definitions[kind]
   if scene.lines.is_empty() or (kind=="relief" and index==0):continue
   var id=kind+"_"+str(index)
   content.trial_scenes[id]=scene.lines.duplicate(true)
   content.trial_titles[id]=SECTION_SCENES[kind] if scene.title.is_empty() else scene.title

func compile_legacy_arrivals(content: Dictionary):
 if not content.has("trial_scenes"):
  content.trial_scenes=base_trial_scenes.duplicate(true)
  content.trial_titles=Trials.SCENE_TITLES.duplicate()
 content.legacy_arrivals=data.legacy_arrivals.duplicate(true)
 for arrival in content.legacy_arrivals:
  var key="volunteer_"+arrival.id
  if arrival.lines.is_empty():
   content.trial_scenes.erase(key);content.trial_titles.erase(key)
  else:
   content.trial_scenes[key]=arrival.lines
   content.trial_titles[key]="A recruit arrives" if arrival.title.is_empty() else arrival.title

func build_recruit(authored: Dictionary) -> Dictionary:
 var art_id=authored.get("art_id",authored.id)
 var recruit=templates.roster.filter(func(entry):return entry.id==art_id)[0].duplicate(true)
 if authored.has("art_id"):
  recruit.id=authored.id
  recruit.art_id=art_id
  recruit.art_job=recruit.job
  if authored.has("appearance_id"):recruit.appearance_id=authored.appearance_id
 apply_recruit(recruit,authored)
 return recruit

func apply_recruit(recruit: Dictionary,authored: Dictionary):
 var arrival=index_for(authored.chapter)
 recruit.join=arrival if arrival>=0 else data.chapters.size()
 recruit.name=authored.name;recruit.bio=authored.bio
 recruit.ending=authored.ending
 if recruit.job!=authored.job:
  var job=templates.classes[authored.job]
  recruit.job=authored.job;recruit.weapon=job.weapon;recruit.reach=job.reach
  recruit.item=Rules.DEFAULT_ITEMS[recruit.weapon]
 for field in ["family_elder","family_note"]:
  if authored.has(field):recruit[field]=authored[field]
  else:recruit.erase(field)
 if authored.has("starting_skill"):recruit.assigned_skills=[authored.starting_skill]
 if authored.has("growth_rates"):recruit.growth_rates=authored.growth_rates.duplicate()
 else:recruit.erase("growth_rates")
 if authored.has("item"):recruit.item=authored.item
 for field in RECRUIT_STATS:recruit[field]=authored.stats[field]

static func point_valid(value) -> bool:
 return value is Array and value.size()==2 and value.all(func(coordinate):return integer(coordinate,0,99))

func supply_post_problem(level: Dictionary,site: Dictionary) -> String:
 var post=site.supply_post
 var spot=Rules.SupplyPosts.point(site)
 if not walkable(level,site.position) or not route_from_deployment(level,spot):return "Connect the supply post to the deployment area."
 if ["chest","escort","siege","barrier","reading","floodgate","opens_tile","signal_light","recruit","stop_reserve","shared_order","route_key"].any(func(kind):return site.has(kind)):
  return "Give the supply post its own tile scene."
 if level.site_scenes.any(func(other):return other.id!=site.id and Rules.SupplyPosts.point(other)==spot):return "Give the supply post its own tile."
 var eligible=Rules.SupplyPosts.candidates(level).filter(func(foe):return foe.name==post.raider)
 var names=level.enemies+level.hard_enemies
 if eligible.size()!=1 or names.filter(func(foe):return foe.get("name","")==post.raider).size()!=1:
  return "Choose a uniquely named mobile enemy as the raider."
 var raider=eligible[0]
 var earliest=int(raider.get("arrival_turn",1))
 if int(post.turn)<earliest:return "Schedule the raid after its raider arrives."
 var other_posts=Rules.SupplyPosts.sites(level).filter(func(other):return other.id!=site.id and other.supply_post.raider==post.raider)
 if not other_posts.is_empty() or Rules.Raids.sites(level).any(func(chest):return chest.chest.keeper==post.raider):return "Give the raider one order."
 var source=Vector2i(raider.position[0],raider.position[1])
 if not route_between(level,spot,[source]):return "Connect the raider to the supply post by land."
 return ""

static func walkable(level: Dictionary,position: Array) -> bool:
 var x=int(position[0]);var y=int(position[1])
 return y>=0 and y<level.map.size() and x>=0 and x<level.map[y].length() and level.map[y][x] not in ["#","~"]

static func number(value) -> bool:
 return (value is float or value is int) and is_finite(float(value))

static func integer(value,lower: int,upper: int) -> bool:
 return number(value) and value>=lower and value<=upper and value==int(value)

static func valid_text(value,maximum: int) -> bool:
 return value is String and value.length()<=maximum

static func dialogue_valid(lines,depth=0) -> bool:
 if not lines is Array or lines.size()>80 or depth>1:return false
 for line in lines:
  if not line is Dictionary or not valid_text(line.get("speaker"),40) or not valid_text(line.get("text"),1800):return false
  if not valid_text(line.get("expression",""),40):return false
  if line.has("painting") and (not line.painting is String or not DialogueArtwork.LINE_PAINTINGS.has(line.painting)):return false
  if not line.get("requires",[]) is Array or not line.get("requires",[]).all(func(id):return valid_text(id,40)):return false
  if line.has("when_absent") and not dialogue_valid(line.when_absent,depth+1):return false
 return true
