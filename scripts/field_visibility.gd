extends RefCounted
## Scouts read a wider stretch of the ridge. The shutter-lamp site's normal
## completion token lights the same station on resuming a saved chapter.
## Ground sight traces tile centers. A diagonal seam is opaque when both
## neighboring squares are walls. The face of the first wall stays visible.
const Overlay=preload("res://scripts/map_overlay.gd")
const Winch=preload("res://scripts/field_winch.gd")
const FOLIO_WASH=preload("res://assets/shaders/storybook-fog.gdshader")
const RIDGE_FOG=preload("res://assets/shaders/ridge-fog.gdshader")
const QUAY_FOG=preload("res://assets/shaders/quay-fog.gdshader")
const FIELD_FOG_RIM=preload("res://assets/shaders/field-fog-rim.gdshader")
const NightSignal=preload("res://scripts/night_signal.gd")
const ArchiveCabinetSight=preload("res://scripts/archive_cabinet_sight.gd")
const FieldScenerySight=preload("res://scripts/field_scenery_sight.gd")
const STAFF_RADIUS=3
const HAND_BONUS=3
const DEFAULT_SIGHT=3
const MIN_SIGHT=2
const MAX_SIGHT=6
const RANGER_BONUS=2
const SIGNAL_DEFAULT=5
const SIGNAL_MIN=2
const SIGNAL_MAX=9
const STAFF_LIGHT=Color("ffe3a3")
const RETURNING_FOG=Color(.39,.25,.50,.46)
const GROUND_INK=Color("101c34")
const RIM_REACH=5.0
const MAP_LAYERS=[&"UnscoutedGround",&"UnscoutedRim",&"StaffLights"]
const MAP_STATE=&"field_visibility_state"
const UNKNOWN_GROUND="?"
const WASH_REVEAL=&"RecedingFog"
const REFLECTOR="signal_reflector"
const CONTESTABLE="signal_contestable"
const TURNED_PREFIX="signal_turned_"
static var folio_wash: ShaderMaterial
static var ridge_fog: ShaderMaterial

static func active(game) -> bool:
 return game.trials.flags.fog and supports_fog(game.info())

static func nightfall_turn(game) -> int:
 return int(game.info().get("nightfall_turn",0)) if active(game) and game.trials.flags.nightfall else 0

static func nightfall(game,at_turn: int=0) -> bool:
 var first=nightfall_turn(game)
 return first>0 and (game.turn if at_turn==0 else at_turn)>=first

static func relay_sites(level: Dictionary) -> Array:
 if level.get("objective")!="survive":return []
 return level.get("site_scenes",[]).filter(func(site):return site.get("signal_relay",false))

static func contestable_sites(level: Dictionary) -> Array:
 var relays=relay_sites(level)
 return level.get("site_scenes",[]).filter(func(site):return site in relays or site.get(CONTESTABLE,false))

static func opening_signal_sites(level: Dictionary) -> Array:
 if not supports_fog(level):return []
 var effects=["armory","barrier","chest","engine_anchor","escort","ferry","floodgate","opens_tile","reading","recruit","route_key","shared_order","siege","stop_reserve","supply_post"]
 return level.get("site_scenes",[]).filter(func(site):
  return site.get("signal_light",false) and not site.get("refill_tonics",false) and not effects.any(func(effect):return site.has(effect)))

static func signals_ready_at_deployment(game,level: Dictionary) -> Array:
 var orders=level.get("opening_signals",{})
 if orders.is_empty():return []
 return opening_signal_sites(level).filter(func(site):
  if site.get("signal_relay",false) and not game.trials.flags.fog:return false
  var order=orders.get(site.id,{})
  return not order.is_empty() and (order.token in game.story_seen)==order.seen)

static func relay_points(game) -> Array[Vector2i]:
 var points: Array[Vector2i]=[]
 if active(game):points.assign(relay_sites(game.info()).map(func(site):return Vector2i(site.position[0],site.position[1])))
 return points

static func relay_progress(game,sites: Array) -> int:
 return sites.filter(func(site):return signal_lit(game,site)).size()

static func snuff_token(chapter: int,site: Dictionary) -> String:
 return "signal_snuffed_%d_%s"%[chapter,site.id]

static func signal_snuffed(game,site: Dictionary) -> bool:
 return snuff_token(game.chapter,site) in game.story_seen

static func signal_lit(game,site: Dictionary) -> bool:
 return game.site_scene_token(site) in game.story_seen and not signal_snuffed(game,site)

static func reflectors(level: Dictionary) -> Array:
 return level.get("site_scenes",[]).filter(func(site):return site.has(REFLECTOR))

static func turned_token(chapter: int,site: Dictionary) -> String:
 return "%s%d_%s"%[TURNED_PREFIX,chapter,site.id]

static func turned(game,site: Dictionary) -> bool:
 return turned_token(game.chapter,site) in game.story_seen

static func signal_center(site: Dictionary,redirected=false) -> Vector2i:
 var reflector=site.get(REFLECTOR,{})
 var coords=reflector.get("turned" if redirected else "rest",site.position)
 return Vector2i(coords[0],coords[1])

static func beam_name(site: Dictionary,redirected: bool) -> String:
 return site[REFLECTOR]["turned_name" if redirected else "rest_name"]

static func reflector_at(game,tile: Vector2i) -> Dictionary:
 if not active(game):return {}
 for site in reflectors(game.info()):
  if tile==Vector2i(site.position[0],site.position[1]):return site
 return {}

static func reflector_control(game,unit: Dictionary) -> Dictionary:
 if game.phase!="player" or unit.team!="player" or not game.can_act(unit) or unit.get("airborne",false) or game.Paper.is_runner(unit):return {}
 return reflector_at(game,game.pos(unit))

static func swing_reflector(game,unit: Dictionary) -> Dictionary:
 var site=reflector_control(game,unit)
 if site.is_empty() or not signal_lit(game,site) or not game.wait_unit(unit):return {}
 var token=turned_token(game.chapter,site)
 if token in game.story_seen:game.story_seen.erase(token)
 else:game.story_seen.append(token)
 return site

static func reflector_preview(game,site: Dictionary) -> Dictionary:
 var before=sight(game)
 var after=sight(game,null,true,[],site)
 return {"lit":after.keys().filter(func(tile):return not before.has(tile)),
  "shadow":before.keys().filter(func(tile):return not after.has(tile))}

static func contested(game,unit: Dictionary) -> Array:
 if not game.trials.flags.contested_signals or not active(game) or game.phase!="enemy":return []
 if unit.team!="enemy" or unit.weapon=="staff" or unit.get("boss",false):return []
 var strategy=unit.get("ai","")
 if strategy!="pursue" and not (strategy=="sentry" and unit.has("patrol_route")):return []
 if not game.can_act(unit):return []
 return contestable_sites(game.info()).filter(func(site):return signal_lit(game,site))

static func snuff(game,unit: Dictionary) -> bool:
 var tile: Vector2i=game.pos(unit)
 for site in contested(game,unit):
  if tile!=Vector2i(site.position[0],site.position[1]):continue
  if not game.wait_unit(unit):return false
  game.story_seen.append(snuff_token(game.chapter,site))
  return true
 return false

static func relay_ready(game) -> bool:
 if not active(game):return false
 var sites=relay_sites(game.info())
 return not sites.is_empty() and relay_progress(game,sites)==sites.size()

static func relay_token(chapter: int) -> String:
 return "signal_relay_%d"%chapter

static func valid_signal_history(game,seen: Array) -> bool:
 var snuffed={}
 var redirects={}
 for index in game.content.chapters.size():
  var sites=relay_sites(game.content.chapters[index])
  var complete=relay_token(index) in seen
  if complete and (sites.is_empty() or sites.any(func(site):return game.site_scene_token(site,index) not in seen)):return false
  for site in contestable_sites(game.content.chapters[index]):
   if complete and site in sites:continue
   if game.site_scene_token(site,index) in seen:snuffed[snuff_token(index,site)]=true
  for site in reflectors(game.content.chapters[index]):
   if game.site_scene_token(site,index) in seen:redirects[turned_token(index,site)]=true
 for entry in seen:
  if entry.begins_with(TURNED_PREFIX) and (not redirects.has(entry) or seen.count(entry)!=1):return false
 return not seen.any(func(token):return token is String and token.begins_with("signal_snuffed_") and not snuffed.has(token))

static func can_probe(game,unit: Dictionary) -> bool:
 return game.trials.flags.fog_probe and unit.team=="player" and active(game)

static func reports_active(game) -> bool:
 return game.trials.flags.scouting_reports and active(game)

static func record_scouting(game):
 if not active(game):return
 # A reversible move previews sight without changing the company’s chart.
 if not game.action_saves and game.phase=="player" and game.units.any(func(unit):return unit.team=="player" and unit.has("move_origin") and game.can_act(unit)):return
 var seen=sight(game)
 for tile in seen:game.scouted_ground[tile]=game.terrain(tile)
 if not reports_active(game):return
 for id in game.scouting_reports.keys():
  var report=game.scouting_reports[id]
  if seen.has(Vector2i(report[0],report[1])):game.scouting_reports.erase(id)
 for enemy in game.living("enemy"):
  var tile=game.pos(enemy)
  if seen.has(tile):
   game.scouting_reports[enemy.id]=[tile.x,tile.y,game.turn,enemy.name,game.item_for(enemy).name]

static func ground_rows(game) -> Array:
 var bounds=game.board_size()
 var rows=[]
 for y in bounds.y:
  var cells=PackedByteArray();cells.resize(bounds.x);cells.fill(UNKNOWN_GROUND.unicode_at(0))
  for x in bounds.x:
   var tile=Vector2i(x,y)
   if game.scouted_ground.has(tile):cells[x]=game.scouted_ground[tile].unicode_at(0)
  rows.append(cells.get_string_from_ascii())
 return rows

static func valid_ground(data: Dictionary,level: Dictionary) -> bool:
 var rows=data.get("scouted_ground",[])
 if not rows is Array:return false
 if rows.is_empty():return true
 if data.stage!="battle" or not supports_fog(level) or rows.size()!=level.map.size():return false
 for y in rows.size():
  var row=rows[y]
  if not row is String or row.length()!=level.map[y].length():return false
  for x in row.length():
   var base: String=level.map[y][x]
   var cell: String=row[x]
   if cell==UNKNOWN_GROUND or cell==base:continue
   if base=="#" and cell=="p":continue
   if (base=="~" and cell=="=") or (base=="=" and cell=="~"):continue
   return false
 return true

static func restore_ground(game,rows: Array):
 game.scouted_ground.clear()
 for y in rows.size():
  var row: String=rows[y]
  for x in row.length():
   if row[x]!=UNKNOWN_GROUND:game.scouted_ground[Vector2i(x,y)]=row[x]

static func unconfirmed_reports(game,seen: Dictionary) -> Dictionary:
 var result={}
 if not reports_active(game) or game.scouting_reports.is_empty():return result
 var visible={}
 for enemy in game.living("enemy"):
  if seen.has(game.pos(enemy)):visible[enemy.id]=true
 for id in game.scouting_reports:
  var report=game.scouting_reports[id]
  var tile=Vector2i(report[0],report[1])
  if seen.has(tile) or visible.has(id):continue
  var previous=result.get(tile,[])
  if previous.is_empty() or int(report[2])>int(previous[2]):result[tile]=report
 return result

static func valid_reports(game,data: Dictionary,level: Dictionary) -> bool:
 var reports=data.get("scouting_reports",{})
 if not reports is Dictionary:return false
 if reports.is_empty():return true
 if data.stage!="battle" or not supports_fog(level):return false
 var height=level.map.size();var width=level.map[0].length()
 if reports.size()>width*height*2:return false
 for id in reports:
  var report=reports[id]
  if not id is String or id.is_empty() or id.length()>80 or not report is Array or report.size() not in [3,5]:return false
  if not game.trials.integer(report[0],0,width-1) or not game.trials.integer(report[1],0,height-1) or not game.trials.integer(report[2],1,int(data.turn)):return false
  if report.size()==5:
   if not report[3] is String or report[3].length()>80:return false
   if not report[4] is String or report[4].length()>120:return false
 return true

static func supports_fog(level: Dictionary) -> bool:
 if level.get("presentation","")=="valley_table":return false
 return level.get("fog_enabled",false) or level.get("field_setting","")=="night_beacon" or level.get("site_scenes",[]).any(func(site):return site.get("signal_light",false))

static func signal_radius(site: Dictionary) -> int:
 return int(site.get("signal_range",SIGNAL_DEFAULT))

static func walls_block_sight(game) -> bool:
 return game.trials.flags.fog_walls and active(game)

static func ground_sight_filter(game,opening=null) -> Callable:
 if not walls_block_sight(game):return Callable()
 var walls={}
 return func(tile: Vector2i):
  if not walls.has(tile):walls[tile]=tile!=opening and game.terrain(tile)=="#"
  return walls[tile]

static func clear_sight(origin: Vector2i,target: Vector2i,wall_at: Callable) -> bool:
 var offset=target-origin
 var delta=offset.abs()
 var step=offset.sign()
 var tile=origin
 # Compare the parametric distances to the next vertical and horizontal
 # edges as integers so a corner behaves the same from either end.
 var edge_x=delta.y
 var edge_y=delta.x
 while tile!=target:
  if edge_x<edge_y:
   tile.x+=step.x
   edge_x+=2*delta.y
  elif edge_y<edge_x:
   tile.y+=step.y
   edge_y+=2*delta.x
  else:
   if wall_at.call(tile+Vector2i(step.x,0)) and wall_at.call(tile+Vector2i(0,step.y)):return false
   tile+=step
   edge_x+=2*delta.y
   edge_y+=2*delta.x
  if tile!=target and wall_at.call(tile):return false
 return true

static func light_radius(result: Dictionary,center: Vector2i,radius: int,bounds: Vector2i,wall_at=Callable()):
 for y in range(maxi(0,center.y-radius),mini(bounds.y,center.y+radius+1)):
  var width=radius-absi(center.y-y)
  for x in range(maxi(0,center.x-width),mini(bounds.x,center.x+width+1)):
   var tile=Vector2i(x,y)
   if wall_at.is_valid() and (result.has(tile) or not clear_sight(center,tile,wall_at)):continue
   result[tile]=true

static func light_ink_road(result: Dictionary,site: Dictionary,bounds: Vector2i,bank_light=true):
 var bank=Winch.far_bank(site)
 for tile in Winch.water_span(site):result[tile]=true
 var radius=int(site.floodgate.get("light_radius",0)) if bank_light else 0
 light_radius(result,bank,radius,bounds)
 if Winch.has_return_well(site):light_radius(result,Winch.point(site.position),radius,bounds)

static func ink_road_preview(_game,site: Dictionary,bounds: Vector2i,seen: Dictionary) -> Array:
 var area={}
 light_ink_road(area,site,bounds)
 return area.keys().filter(func(tile):return not seen.has(tile))

static func ink_rewrite_preview(game,site: Dictionary,source: Dictionary) -> Dictionary:
 if not active(game):return {"lit":[],"shadow":[]}
 var before=sight(game)
 var after=sight(game,null,true,[source])
 light_ink_road(after,site,game.board_size())
 return {"lit":after.keys().filter(func(tile):return not before.has(tile)),
  "shadow":before.keys().filter(func(tile):return not after.has(tile))}

static func press_shadow(game,site: Dictionary) -> Array:
 if not active(game):return []
 var before=sight(game)
 var after=sight(game,null,true,[site])
 light_ink_road(after,site,game.board_size(),false)
 return before.keys().filter(func(tile):return not after.has(tile))

static func sight(game,opening=null,include_temporary=true,fading_roads: Array=[],swinging: Dictionary={},scout_positions: Dictionary={}) -> Dictionary:
 var result={}
 if not active(game):return result
 var bounds=game.board_size()
 var wall_at=ground_sight_filter(game,opening)
 for unit in game.units:
  if unit.team=="enemy" or not unit.get("carried_by","").is_empty():continue
  if unit.hp<=0:
   if game.DeathDoor.downed(unit):result[game.pos(unit)]=true
   continue
  var tile: Vector2i=scout_positions.get(unit.id,game.pos(unit))
  light_scout(result,game,unit,tile,bounds,wall_at,include_temporary)
 var folio=game.info().get("field_setting","")=="storybook"
 for site in game.info().get("site_scenes",[]):
  if site.get("signal_light",false) and (site==swinging or signal_lit(game,site)):
   var redirected=site.has(REFLECTOR) and turned(game,site)
   if site==swinging and signal_lit(game,site):redirected=not redirected
   light_radius(result,signal_center(site,redirected),signal_radius(site),bounds)
  elif folio and site.has("floodgate") and site not in fading_roads and game.Winch.deck_open(game.chapter,site,game.story_seen):
   var deadline=int(game.bank_light_deadlines.get(site.id,0))
   var sight_turn=game.turn+(0 if include_temporary else 1)
   var bank_lit=not game.Winch.ink_pressed(game.chapter,site,game.story_seen) and (deadline==0 or sight_turn<deadline)
   light_ink_road(result,site,bounds,bank_lit)
 if include_temporary:
  for tile in game.staff_lights:light_radius(result,tile,STAFF_RADIUS,bounds)
 return result

static func phase_light_preview(game) -> Dictionary:
 var due=game.Winch.ink_roads_due(game,game.turn+1)
 var fading=due.filter(func(site):return game.Winch.ink_can_fade(game,site))
 var dimming=bank_lights_due(game,game.turn+1).filter(func(site):return site not in fading)
 var limited=active(game)
 var sunset=nightfall_turn(game)==game.turn+1
 var sees_changes=limited and (sunset or not fading.is_empty() or not dimming.is_empty() or not game.staff_lights.is_empty() or game.units.any(func(unit):return unit.get("lantern_raised",false)))
 var current=sight(game) if limited and (not due.is_empty() or sees_changes) else {}
 var holds=[]
 for site in due:
  if site in fading:continue
  var span=game.Winch.water_span(site)
  var clear_tiles=span.filter(func(tile):return not limited or current.has(tile))
  var blockers=ink_road_blockers(game,clear_tiles)
  if not blockers.is_empty():holds.append({"site":site,"tiles":clear_tiles,"blockers":blockers})
 var shadow: Array=[]
 if sees_changes:
  var remaining=sight(game,null,false,fading)
  shadow=current.keys().filter(func(tile):return not remaining.has(tile))
 return {"due":due,"fading":fading,"dimming":dimming,"shadow":shadow,"holds":holds,"nightfall":sunset}

static func ink_road_blockers(game,visible_span: Array) -> Dictionary:
 var blockers={}
 for tile in visible_span:
  var unit=game.at(tile)
  if unit!=null:blockers[tile]=unit.name
 for site in game.info().get("site_scenes",[]):
  if not site.has("escort") or not game.civilian_tiles.has(site.id):continue
  var tile=game.Civilians.position(game,site)
  if tile in visible_span and not blockers.has(tile):blockers[tile]=site.escort.name
 if game.info().has("dispatch") and not game.dispatch.get("delivered",false):
  var tile=game.Courier.position(game)
  if tile in visible_span and not blockers.has(tile):blockers[tile]=game.info().dispatch.name.capitalize()
 return blockers

static func bank_lights_due(game,turn: int) -> Array:
 if game.bank_light_deadlines.is_empty() or not active(game):return []
 return game.info().get("site_scenes",[]).filter(func(site):
  return int(game.bank_light_deadlines.get(site.id,0))==turn)

static func bank_light_at(game,tile: Vector2i) -> int:
 if not active(game) or game.bank_light_deadlines.is_empty():return 0
 for site in game.info().get("site_scenes",[]):
  if game.bank_light_deadlines.has(site.id) and (tile==game.Winch.point(site.position) or tile==game.Winch.far_bank(site) or game.Winch.spans_tile(site,tile)):
   return int(game.bank_light_deadlines[site.id])
 return 0

static func valid_bank_light_deadlines(game,data: Dictionary,level: Dictionary) -> bool:
 var deadlines=data.get("bank_light_deadlines",{})
 if not deadlines is Dictionary:return false
 if deadlines.is_empty():return true
 if data.stage!="battle" or level.get("field_setting","")!="storybook" or not supports_fog(level):return false
 var permitted={}
 for site in level.get("site_scenes",[]):
  var duration=int(site.get("floodgate",{}).get("light_turns",0))
  var seen: Array=data.get("story_seen",[])
  if duration>0 and game.Winch.deck_open(int(data.chapter),site,seen) and not game.Winch.ink_pressed(int(data.chapter),site,seen):permitted[site.id]=duration
 for id in deadlines:
  if not permitted.has(id) or not game.trials.integer(deadlines[id],1+permitted[id],int(data.turn)+permitted[id]):return false
 return true

static func paper_door_preview(game,site: Dictionary,seen: Dictionary) -> Array:
 if not walls_block_sight(game):return []
 var opened=sight(game,game.Winch.point(site.opens_tile))
 return opened.keys().filter(func(tile):return not seen.has(tile))

static func standing_sight(game,unit: Dictionary,tile: Vector2i=Vector2i(-1,-1),at_turn: int=0) -> int:
 if game.Paper.is_runner(unit):return game.Paper.SIGHT
 if tile.x<0:tile=game.pos(unit)
 var radius=int(game.info().get("fog_range",DEFAULT_SIGHT))
 if unit.job=="Ranger":radius+=RANGER_BONUS
 if not unit.get("airborne",false) and game.high_ground(tile):radius+=1
 if game.Rain.shrouds_sight(game) or game.Snow.shrouds_sight(game) or nightfall(game,at_turn):radius-=1
 return radius

static func light_scout(result: Dictionary,game,unit: Dictionary,tile: Vector2i,bounds: Vector2i,wall_at: Callable,include_temporary=true):
 var radius=standing_sight(game,unit,tile,game.turn+1 if not include_temporary else 0)
 if include_temporary and unit.get("lantern_raised",false):radius+=HAND_BONUS
 light_radius(result,tile,radius,bounds,Callable() if unit.get("airborne",false) else wall_at)

static func enemy_scouting(game) -> bool:
 return game.trials.flags.enemy_scouting and active(game)

static func enemy_search(game) -> bool:
 return game.trials.flags.enemy_search and enemy_scouting(game)

static func record_enemy_contacts(game):
 game.enemy_contacts.clear()
 if not enemy_search(game):return
 var seen=enemy_sight(game)
 for ally in game.living("player"):
  var point=game.pos(ally)
  if seen.has(point) and point not in game.enemy_contacts:game.enemy_contacts.append(point)

static func enemy_sight(game) -> Dictionary:
 var result={}
 var bounds=game.board_size()
 var wall_at=ground_sight_filter(game)
 for scout in game.living("enemy"):
  if game.reserve_waiting(scout) or game.Press.part(scout) or game.Conditions.has(game,scout,"asleep"):continue
  light_scout(result,game,scout,game.pos(scout),bounds,wall_at)
 return result

static func movement_sight_preview(game,unit: Dictionary,destination: Vector2i,seen: Dictionary) -> Dictionary:
 var projected=sight(game,null,true,[],{},{unit.id:destination})
 return {"lit":projected.keys().filter(func(tile):return not seen.has(tile)),
  "shadow":seen.keys().filter(func(tile):return not projected.has(tile))}

static func newly_lit(center: Vector2i,bounds: Vector2i,current: Dictionary,radius=STAFF_RADIUS,wall_at=Callable()) -> Array:
 var area={}
 light_radius(area,center,radius,bounds,wall_at)
 return area.keys().filter(func(tile):return not current.has(tile))

static func hand_lantern_preview(game,unit: Dictionary) -> Array:
 if not active(game) or unit.team!="player" or not game.can_act(unit):return []
 var wall_at=Callable() if unit.get("airborne",false) else ground_sight_filter(game)
 return newly_lit(game.pos(unit),game.board_size(),sight(game),standing_sight(game,unit)+HAND_BONUS,wall_at)

static func valid_fog_points(points,stage: String,level: Dictionary) -> bool:
 if not points is Array:return false
 if points.is_empty():return true
 if stage!="battle" or not supports_fog(level):return false
 var map: Array=level.map
 if points.size()>map.size()*map[0].length():return false
 var seen={}
 for row in points:
  if not row is Array or row.size()!=2:return false
  if not (row[0] is int or row[0] is float) or not (row[1] is int or row[1] is float):return false
  if row[0]<0 or row[0]>=map[0].length() or row[1]<0 or row[1]>=map.size():return false
  var point=Vector2i(int(row[0]),int(row[1]))
  if point.x!=row[0] or point.y!=row[1] or seen.has(point):return false
  seen[point]=true
 return true

static func known(game,tile: Vector2i) -> bool:
 return not active(game) or sight(game).has(tile)

static func enemies(game,presentation_sight=null) -> Array:
 var foes=game.living("enemy")
 if not active(game):return foes
 var visible=presentation_sight if presentation_sight!=null else sight(game)
 return foes.filter(func(unit):return visible.has(game.pos(unit)))

static func visible_sites(game) -> Array:
 var sites=game.available_site_scenes()
 var other_sides=sites.filter(func(site):return site.get(game.Winch.TWO_SIDED_DOOR,false) and game.Winch.paper_door(game.info(),site))
 for site in other_sides:sites.append(game.Winch.reverse_door(site))
 if not active(game):return sites
 sites.append_array(reflectors(game.info()).filter(func(site):return signal_lit(game,site)))
 var visible=sight(game)
 return sites.filter(func(site):return visible.has(Vector2i(site.position[0],site.position[1])))

static func visible_return_wells(game) -> Array:
 var wells=game.Winch.ready_return_wells(game)
 if wells.is_empty():return []
 var banks=wells.map(game.Winch.far_bank)
 if not active(game):return banks
 var seen=sight(game)
 return banks.filter(func(tile):return seen.has(tile))

static func visible_wet_press_banks(game,presentation_sight=null) -> Array:
 if game.ink_deadlines.is_empty():return []
 var active_presses=game.Winch.press_sites(game).filter(func(site):return game.ink_deadlines.has(site.id))
 var banks=active_presses.map(game.Winch.far_bank)
 if banks.is_empty() or not active(game):return banks
 var seen=sight(game) if presentation_sight==null else presentation_sight
 return banks.filter(func(tile):return seen.has(tile))

static func discoveries(game,previous: Dictionary) -> Dictionary:
 var found={"enemies":{},"sites":{}}
 if not active(game):return found
 var visible=sight(game)
 for enemy in game.living("enemy"):
  var tile: Vector2i=game.pos(enemy)
  if visible.has(tile) and not previous.has(tile):found.enemies[tile]=true
 for site in visible_sites(game):
  var tile=Vector2i(site.position[0],site.position[1])
  if visible.has(tile) and not previous.has(tile):found.sites[tile]=true
 for site in game.Winch.ready_return_wells(game):
  var bank=game.Winch.far_bank(site)
  if visible.has(bank) and not previous.has(bank):found.sites[bank]=true
 return found

static func mark_discoveries(parent: Node3D,found: Dictionary,height_at: Callable):
 if found.enemies.is_empty() and found.sites.is_empty():return
 var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 for category in ["enemies","sites"]:
  var foe=category=="enemies"
  var color=Color("ffc6a9") if foe else Color("ffebad")
  var border=Color("7d343d") if foe else Color("896743")
  for tile in found[category]:
   var height=height_at.call(tile)+.080
   var pad=.44 if foe else .33
   for direction in [Vector2.ONE,Vector2(-1,1),Vector2(-1,-1),Vector2(1,-1)]:
    var corner=Vector2(tile)+direction*pad
    var x=corner-Vector2(direction.x*.085,0)
    var z=corner-Vector2(0,direction.y*.085)
    Overlay.rectangle(surface,x,Vector2(.12,.037),height,border)
    Overlay.rectangle(surface,z,Vector2(.037,.12),height,border)
    Overlay.rectangle(surface,x,Vector2(.100,.017),height+.003,color)
    Overlay.rectangle(surface,z,Vector2(.017,.100),height+.003,color)
 var cue=Overlay.finish(parent,surface,"ScoutingDiscoveries")
 var paint=cue.material_override.duplicate() as StandardMaterial3D
 paint.render_priority=1
 cue.material_override=paint
 var fade=cue.create_tween();fade.tween_interval(.83)
 fade.tween_property(paint,"albedo_color:a",0.0,.40)
 fade.tween_callback(cue.queue_free)

static func raise_lantern(game,unit: Dictionary) -> bool:
 if not active(game) or unit.team!="player" or game.Paper.is_runner(unit) or not game.can_act(unit):return false
 unit.lantern_raised=true;unit.acted=true
 game.supports.earn(game,unit)
 return true

static func draw_staff_aim(parent,targets: Dictionary,aim: Vector2i,height_at: Callable):
 var pins=SurfaceTool.new();pins.begin(Mesh.PRIMITIVE_TRIANGLES)
 for tile in targets:
  var height=height_at.call(tile)+.058
  Overlay.rectangle(pins,Vector2(tile),Vector2.ONE*.078,height,Color("664b31"))
  Overlay.rectangle(pins,Vector2(tile),Vector2.ONE*.052,height+.004,STAFF_LIGHT)
 Overlay.finish(parent,pins,"LanternTargets")
 if targets.has(aim):
  Overlay.tiles(parent,targets[aim],Color(.98,.71,.24,.33),.044,"LanternPreviewArea",height_at)

static func draw_light_preview(parent: Node3D,tiles: Array,marker_name: String,height_at: Callable,color=Color(.98,.71,.24,.44)):
 var light=Overlay.tiles(parent,tiles,color,.073,marker_name,height_at)
 if light==null:return
 var paint=light.material_override.duplicate() as StandardMaterial3D
 paint.render_priority=1
 light.material_override=paint

static func shade_tile(surface: SurfaceTool,tile: Vector2i,visible: Dictionary,height_at: Callable,charted=false,harbor_water=false) -> float:
 var edge=false
 for direction in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
  if visible.has(tile+direction):
   edge=true
   break
 var ink=GROUND_INK;ink.a=.38 if charted else .51 if edge else .70
 if harbor_water:ink.r=1.0
 Overlay.rectangle(surface,Vector2(tile),Vector2(.501,.501),height_at.call(tile)+.021,ink)
 return ink.a

static func uses_fog_rim(level: Dictionary) -> bool:
 var setting=level.get("field_setting","standard")
 if setting=="canal":return true
 return setting in ["","standard"] and level.get("environment","village") in ["forest","harbor","mountain","river","road","village"]

static func outdoor_fog_palette(game) -> Array:
 var level=game.info()
 if level.get("field_setting","standard") not in ["","standard"]:return []
 match level.get("environment",""):
  "forest":return [Color("263442"),Color("3a514d")] if not game.Rain.active(game) else [Color("222e41"),Color("475969")]
  "mountain":return [Color("283743"),Color("445663")] if not game.Snow.active(game) else [Color("28394a"),Color("576c81")]
 return []

static func outdoor_fog_material(board: Vector2i,visible: Dictionary,palette: Array) -> ShaderMaterial:
 var mask=Image.create_empty(board.x,board.y,false,Image.FORMAT_R8)
 mask.fill(Color.BLACK)
 var bounds=Rect2i(Vector2i.ZERO,board)
 for tile in visible:
  if bounds.has_point(tile):mask.set_pixelv(tile,Color.WHITE)
 var paint=ShaderMaterial.new()
 paint.shader=RIDGE_FOG
 paint.set_shader_parameter("shadow",palette[0])
 paint.set_shader_parameter("haze",palette[1])
 paint.set_shader_parameter("feather_sight",true)
 paint.set_shader_parameter("sight_mask",ImageTexture.create_from_image(mask))
 paint.set_shader_parameter("board_size",Vector2(board))
 return paint

static func draw_fog_rim(parent: Node3D,edge_sight: Image,outdoor: ShaderMaterial):
 # Four strips follow the outside edge. The mask extends each edge tile's
 # existing fog opacity onto the scenery without covering any playable cell.
 var board=Vector2(edge_sight.get_size())
 var center=(board-Vector2.ONE)*.5
 var half=board*.5
 var reach=RIM_REACH*.5
 var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 for side in [-1.0,1.0]:
  Overlay.rectangle(surface,center+Vector2(side*(half.x+reach),0),Vector2(reach,half.y),.021,Color.WHITE)
  Overlay.rectangle(surface,center+Vector2(0,side*(half.y+reach)),Vector2(half.x+RIM_REACH,reach),.021,Color.WHITE)
 var rim=Overlay.finish(parent,surface,"UnscoutedRim")
 var paint=ShaderMaterial.new();paint.shader=FIELD_FOG_RIM
 paint.set_shader_parameter("ink",GROUND_INK)
 if outdoor!=null:
  paint.set_shader_parameter("outdoor_paint",true)
  paint.set_shader_parameter("ink",outdoor.get_shader_parameter("shadow"))
  paint.set_shader_parameter("haze",outdoor.get_shader_parameter("haze"))
  paint.set_shader_parameter("sight_mask",outdoor.get_shader_parameter("sight_mask"))
 paint.set_shader_parameter("edge_sight",ImageTexture.create_from_image(edge_sight))
 paint.set_shader_parameter("board_size",board)
 paint.set_shader_parameter("reach",RIM_REACH)
 rim.material_override=paint

static func receding_fog(parent: Node3D,before: Dictionary,after: Dictionary,origin: Vector2i,height_at: Callable,game=null,charted={}) -> Tween:
 var newly_seen=after.keys().filter(func(tile):return not before.has(tile))
 if newly_seen.is_empty():return null
 var setting="storybook" if game==null else game.info().get("field_setting","")
 var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 var radius=0.0
 for tile in newly_seen:
  var harbor_water=setting=="lantern_quay" and game.terrain(tile)=="~"
  shade_tile(surface,tile,before,height_at,charted.has(tile),harbor_water)
  radius=maxf(radius,origin.distance_to(tile))
 var wash=Overlay.finish(parent,surface,WASH_REVEAL)
 var palette=outdoor_fog_palette(game) if game!=null else []
 var material=ShaderMaterial.new() if palette.is_empty() else outdoor_fog_material(game.board_size(),before,palette)
 match setting:
  "storybook":material.shader=FOLIO_WASH
  "lantern_quay":
   material.shader=QUAY_FOG
   material.set_shader_parameter("board_size",Vector2(game.board_size()))
  _:
   if palette.is_empty():
    material.shader=RIDGE_FOG
    material.set_shader_parameter("ground_tint",setting!="night_beacon")
 material.set_shader_parameter("wash_origin",Vector2(origin))
 wash.material_override=material
 var motion=wash.create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
 motion.tween_method(func(value: float):material.set_shader_parameter("wash_radius",value),-1.0,radius+1.1,.46 if game==null else .56)
 return motion

static func draw(parent: Node3D,game,height_at: Callable,field: Node3D=null,presentation_sight=null):
 var limited=active(game)
 var current=sight(game) if limited else {}
 var visible=presentation_sight if presentation_sight!=null else current
 var palette=outdoor_fog_palette(game) if limited else []
 var scenery=field.get_meta(FieldScenerySight.FIELD_META,false) if field!=null else false
 var state=[]
 if limited:
  # Story tokens change the elevation of opened bridges as well as illuminating signals.
  state=[game.get_instance_id(),game.chapter,game.trials.flags.high_ground,height_at,
   visible,game.story_seen.duplicate(),game.staff_lights.duplicate(),hash(game.scouted_ground),presentation_sight!=null,current,palette,scenery]
 if parent.get_meta(MAP_STATE,[])==state:return
 parent.set_meta(MAP_STATE,state)
 if scenery:scenery.sync(limited,visible,game.scouted_ground)
 if field!=null and game.info().get("field_setting","")=="night_beacon":
  NightSignal.sync_rock_sight(field,game.board_size(),limited,visible)
 if field!=null and game.info().get("field_setting","")=="print_room":
  if field.has_meta(ArchiveCabinetSight.FIELD_META):
   field.get_meta(ArchiveCabinetSight.FIELD_META).sync(limited,visible)
  var lamps=field.get_meta("archive_lamps",{})
  for tile in lamps:lamps[tile].visible=not limited or visible.has(tile)
 for layer in MAP_LAYERS:
  var node=parent.get_node_or_null(NodePath(layer))
  if node==null:continue
  parent.remove_child(node);node.queue_free()
 if not limited:return
 var bounds=game.board_size()
 var setting=game.info().get("field_setting","")
 var edge_sight: Image
 var rim_allowed=uses_fog_rim(game.info())
 var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 var shaded=false
 for y in bounds.y:
  for x in bounds.x:
   var tile=Vector2i(x,y)
   if visible.has(tile):continue
   shaded=true
   var harbor_water=setting=="lantern_quay" and game.terrain(tile)=="~"
   var opacity=shade_tile(surface,tile,visible,height_at,not current.has(tile) and game.scouted_ground.has(tile),harbor_water)
   if rim_allowed and (x==0 or y==0 or x==bounds.x-1 or y==bounds.y-1):
    if edge_sight==null:edge_sight=Image.create_empty(bounds.x,bounds.y,false,Image.FORMAT_R8)
    edge_sight.set_pixel(x,y,Color(opacity,0,0))
 var outdoor: ShaderMaterial
 if shaded:
  var fog=Overlay.finish(parent,surface,"UnscoutedGround")
  if setting=="storybook":
   if folio_wash==null:
    folio_wash=ShaderMaterial.new()
    folio_wash.shader=FOLIO_WASH
   fog.material_override=folio_wash
  elif setting=="night_beacon":
   if ridge_fog==null:
    ridge_fog=ShaderMaterial.new()
    ridge_fog.shader=RIDGE_FOG
   fog.material_override=ridge_fog
  elif setting=="lantern_quay":
   var mist=ShaderMaterial.new();mist.shader=QUAY_FOG
   mist.set_shader_parameter("board_size",Vector2(bounds))
   fog.material_override=mist
  elif not palette.is_empty():
   outdoor=outdoor_fog_material(bounds,visible,palette)
   fog.material_override=outdoor
 if edge_sight!=null:draw_fog_rim(parent,edge_sight,outdoor)
 if game.staff_lights.is_empty():return
 var lights=SurfaceTool.new();lights.begin(Mesh.PRIMITIVE_TRIANGLES)
 for tile in game.staff_lights:
  var height=height_at.call(tile)+.052
  var center=Vector2(tile)
  Overlay.rectangle(lights,center,Vector2.ONE*.27,height,Color("534f41"))
  Overlay.rectangle(lights,center,Vector2.ONE*.217,height+.002,STAFF_LIGHT)
  Overlay.rectangle(lights,center,Vector2(.053,.128),height+.004,Color("79613b"))
  Overlay.rectangle(lights,center,Vector2(.128,.053),height+.004,Color("79613b"))
 Overlay.finish(parent,lights,"StaffLights")

static func seen_segments(path: Array,seen: Dictionary) -> Array:
 var segments=[];var segment=[]
 for tile in path:
  if seen.has(tile):segment.append(tile)
  elif not segment.is_empty():segments.append(segment);segment=[]
 if not segment.is_empty():segments.append(segment)
 return segments
