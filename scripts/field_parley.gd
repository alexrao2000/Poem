extends RefCounted
const Art=preload("res://scripts/charter_art.gd")

static func prepare(game,entry: Dictionary,enemy: Dictionary):
 if not game.trials.flags.field_talks or not entry.has("parley") or enemy.boss:return
 var spec=entry.parley
 for member in game.roster:
  if member.id!=spec.recruit or member.get("fallen",false) or game.trials.joined(game,member):continue
  enemy.parley_id=member.id;enemy.name=member.name
  Art.assign(enemy,Art.identity(member))
  return

static func entry_for(game,enemy: Dictionary) -> Dictionary:
 if not enemy.has("parley_id"):return {}
 var formation=game.info().enemies+game.info().get("hard_enemies",[])
 var index=int(str(enemy.id).trim_prefix("enemy_"))
 if index<0 or index>=formation.size():return {}
 var spec=formation[index].get("parley",{})
 return spec if spec.get("recruit","")==enemy.parley_id else {}

static func can_talk(game,speaker: Dictionary,enemy: Dictionary) -> bool:
 if not game.can_act(speaker) or speaker.team!="player" or enemy.team!="enemy" or enemy.hp<=0 or game.distance(speaker,enemy)!=1:return false
 var spec=entry_for(game,enemy)
 return not spec.is_empty() and (spec.speaker.is_empty() or spec.speaker==speaker.id)

static func recruit(game,speaker: Dictionary,enemy: Dictionary) -> Dictionary:
 if speaker not in game.units or enemy not in game.units or not can_talk(game,speaker,enemy):return {}
 var spec=entry_for(game,enemy)
 var index=game.roster.find_custom(func(member):return member.id==spec.recruit and not member.get("fallen",false))
 if index<0 or game.units.any(func(member):return member.id==spec.recruit):return {}
 var member=game.roster[index].duplicate(true)
 if enemy.get("airborne",false):
  member.airborne=true;member.wing_mount=true;game.roster[index].wing_mount=true
 member.x=enemy.x;member.y=enemy.y;member.team="player";member.acted=true;member.moved=true;member.potions=2
 member.hp=clampi(ceili(float(enemy.hp)*member.max_hp/enemy.max_hp),1,member.max_hp)
 game.Wear.draw_spare(game,member)
 game.units[game.units.find(enemy)]=member
 if member.id not in game.trials.volunteers:game.trials.volunteers.append(member.id)
 var token="parley_%d_%s"%[game.chapter,member.id]
 if token not in game.story_seen:game.story_seen.append(token)
 game.trials.log_event("%s joined %s on the field."%[member.name,speaker.name])
 speaker.acted=true;game.supports.earn(game,speaker)
 return member

static func mark_lost(game):
 if not game.permadeath:return
 for foe in game.units:
  if not foe.has("parley_id") or foe.hp>0:continue
  for member in game.roster:
   if member.id==foe.parley_id and not member.get("fallen",false):
    member.hp=0;member.fallen=true;member.fallen_chapter=game.chapter;game.deployed.erase(member.id)
    game.trials.log_event("%s fell before joining the company."%member.name)

static func valid(game,unit: Dictionary,level: Dictionary) -> bool:
 if not unit.has("parley_id"):return true
 if not unit.parley_id is String or unit.team!="enemy" or not unit.id.begins_with("enemy_") or unit.get("boss",false):return false
 var index_string=unit.id.trim_prefix("enemy_")
 if not index_string.is_valid_int():return false
 var index=int(index_string)
 var group=level.enemies+level.get("hard_enemies",[])
 if unit.id!="enemy_"+str(index) or index<=0 or index>=group.size() or group[index].get("parley",{}).get("recruit","")!=unit.parley_id:return false
 var profile=game.recruit_templates.get(unit.parley_id,{})
 return not profile.is_empty() and profile.job==unit.job and Art.identity(unit)==Art.identity(profile)
