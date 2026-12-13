extends SceneTree
const Shutdown=preload("helpers/game_shutdown.gd")
# Check real forecast values, paired card bounds, and lifecycle through keyboard
# retargeting, cinematic concealment and screen replacement.
const Forecast=preload("res://scripts/battle_forecast.gd")
const Rules=preload("res://scripts/rules.gd")
const Portraits=preload("res://scripts/portraits.gd")
var concealed=false
func watch_cinematic(app):
 while app.world.visible:await process_frame
 concealed=is_instance_valid(app.forecast_panel) and not app.forecast_panel.visible

func _initialize():call_deferred("run")
func run():
 await verify_counter_limits()
 await verify_strike_order()
 await verify_fall_warning()
 await verify_experiment_fall_results()
 await verify_sacrifice_opening()
 await verify_compact_cards()
 await verify_high_ground()
 await verify_exchange_trace()
 var game=Rules.new();game.chapter=5;game.start_battle();var portraits=Portraits.new()
 var favorable=[["sword","axe"],["axe","lance"],["lance","sword"]]
 for left in ["sword","axe","lance","bow","magic","staff"]:
  for right in ["sword","axe","lance","bow","magic","staff"]:
   var a=game.units[0].duplicate(true);var b=game.living("enemy")[0].duplicate(true)
   a.weapon=left;b.weapon=right;a.x=4;a.y=4;b.x=5;b.y=4
   var expected=1 if [left,right] in favorable else -1 if [right,left] in favorable else 0
   assert(game.forecast(a,b).triangle==expected and game.forecast(b,a).triangle==-expected,"All 36 weapon-family pairings expose the existing triangle relationship")
 var host=Control.new();root.add_child(host)
 var foe=game.living("enemy")[0]
 for size in [Vector2(1024,640),Vector2(1280,720),Vector2(1440,900)]:
  host.size=size
  for source in game.roster:
   var unit=source.duplicate(true);unit.team="player";unit.x=4;unit.y=4;unit.hp=999;unit.max_hp=999;foe.x=5;foe.y=4
   var before=game.rng.state;var forecast=Forecast.new();forecast.configure(host,game,unit,foe,[portraits.get_forecast_portrait(unit),portraits.get_forecast_portrait(foe)])
   await process_frame
   var expected=game.forecast(unit,foe);var reverse=game.forecast(foe,unit)
   assert(forecast.records[0].portrait.texture==portraits.get_dialogue_portrait(unit.id),"Forecast uses the recruit's transparent dialogue cutout")
   assert(forecast.records[1].portrait.texture!=null and forecast.records[1].portrait.flip_h,"Enemy class portrait faces the recruit")
   assert(forecast.records[0].stats[0].value.text==str(expected.damage))
   assert(forecast.records[0].stats[1].value.text==str(expected.hit)+"%")
   assert(forecast.records[0].stats[1].value.tooltip_text.contains("%.2f%% (two rolls)"%(game.weapon_hit_probability(expected.hit)*100.0)))
   assert(forecast.records[1].stats[0].value.text==(str(reverse.damage) if expected.counter else "—"))
   for i in range(2):
    var marker=forecast.records[i].matchup;var result=expected if i==0 else reverse
    assert(forecast.records[i].card.find_child("WeaponIcon",true,false).texture.resource_path=="res://assets/ui/items/"+game.item_for(unit if i==0 else foe).id+".svg","Both forecast icons resolve the same equipment as their names and rules")
    var damage=forecast.records[i].stats[0]
    assert(damage.repeat.visible==((i==0 or expected.counter) and result.double),"Follow-up badge follows the same rules result and is absent without a counter")
    if damage.repeat.visible:
     assert(damage.value.get_rect().end.x<damage.repeat.position.x and damage.repeat.get_rect().end.x<=14+(forecast.records[i].card.size.x-28)/3,"Damage and follow-up badge form one non-overlapping group inside their column")
    assert(marker.advantage==result.triangle and marker.visible==((i==0 or expected.counter) and result.triangle!=0),"Matchup arrows use the resolved rules modifier and hide when no attack is available")
   for record in forecast.records:
    var bounds=record.card.get_rect()
    assert(bounds.position.x>=0 and bounds.position.y>=0 and bounds.end.x<size.x-325 and bounds.end.y<=size.y-110,"Forecast leaves the command sidebar and help strip clear")
    var face=record.portrait.get_rect()
    assert(face.position.y>=112 and face.end.y<=bounds.position.y+.01 and face.size.y>=200,"Large portraits fit below the top HUD and above the cards without hiding names or values")
    assert(face.position.x>=bounds.position.x-.01 and face.end.x<=bounds.end.x+.01,"Each portrait stays within its side of the comparison")
    assert(record.portrait.mouse_filter==Control.MOUSE_FILTER_IGNORE,"Portrait artwork does not intercept tactical input")
    for node in record.card.get_children():
     assert(node.position.x>=0 and node.position.y>=0 and node.get_rect().end.x<=record.card.size.x+.01 and node.get_rect().end.y<=record.card.size.y+.01,"All comparison content fits its card")
    if record.matchup.visible:assert(record.weapon.get_rect().end.x<record.matchup.position.x,"Weapon names leave a separate space for their matchup marker")
    var hp=record.hp
    assert(hp.get_theme_font("font").get_string_size(hp.text,HORIZONTAL_ALIGNMENT_LEFT,-1,hp.get_theme_font_size("font_size")).x<=hp.size.x,"Maximum health values fit without truncation")
   assert(forecast.records[0].card.get_rect().end.x<forecast.records[1].card.position.x)
   assert(forecast.records[1].portrait.position.x-forecast.records[0].portrait.get_rect().end.x>200,"Facing portraits leave an open central strip of battlefield")
   var anchor={"point":Vector2((size.x-343)*.5,210)}
   forecast.track_target(func():return anchor.point)
   assert(forecast.target_cue.visible and forecast.target_cue.mouse_filter==Control.MOUSE_FILTER_IGNORE,"Attack marker appears in the open battlefield and cannot intercept clicks")
   anchor.point=forecast.records[0].portrait.get_rect().get_center();forecast._process(.1)
   assert(not forecast.target_cue.visible,"Attack marker does not draw over a portrait")
   anchor.point=Vector2(20,100);forecast._process(.1);assert(not forecast.target_cue.visible,"Marker stays clear of the HUD and viewport edges")
   anchor.point=Vector2((size.x-343)*.5,210);forecast._process(.1);assert(forecast.target_cue.visible,"A concealed target marker reappears when the camera brings it into view")
   var clock=forecast.cue_clock;forecast.hide();forecast._process(1)
   assert(forecast.cue_clock==clock,"Hidden cinematic forecast suspends marker animation")
   forecast.show()
   assert(game.rng.state==before,"Forecast display never consumes RNG")
   forecast.queue_free();await process_frame
 host.queue_free();await process_frame
 var app=load("res://main.tscn").instantiate();app.settings_path="";app.save_path=Shutdown.fixture_save("forecast-ui","POEM_FORECAST_TEST_WORKSPACE");root.add_child(app);await process_frame
 app.game.start_battle();app.make_map();app.show_battle();app.selected=app.game.units[0];app.target=app.game.living("enemy")[0]
 app.update_side();await process_frame
 assert(is_instance_valid(app.forecast_panel) and app.forecast_panel.visible)
 for shift in [Vector3.ZERO,Vector3(.5,0,.3)]:
  app.camera.position+=shift;app.forecast_panel._process(0)
  var bounds=app.unit_nodes[app.target.id].screen_bounds(app.camera)
  var anchor=app.forecast_panel.target_cue.position+Vector2(18,46+sin(app.forecast_panel.cue_clock*4)*1.5)
  assert(anchor.distance_to(Vector2(bounds.get_center().x,bounds.position.y))<.01,"Real attack cue tracks the projected target sprite as the map camera pans")
  var exchange=app.forecast_panel.exchange_anchors.call()
  for index in 2:
   var unit=app.selected if index==0 else app.target
   var foot=app.unit_nodes[unit.id].global_position+Vector3.UP*.11
   assert(exchange[index].is_equal_approx(app.camera.unproject_position(foot)))
 var target_visual=app.unit_nodes[app.target.id]
 target_visual.hide();app.forecast_panel._process(0)
 assert(not app.forecast_panel.exchange_trace.visible and app.forecast_panel.exchange_anchors.call().is_empty())
 target_visual.show()
 var attacker=app.selected;var defender=app.target;attacker.x=8;attacker.y=4;defender.x=9;defender.y=4
 app.ui.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT);app.ui.size=Vector2(720,640)
 await process_frame;await process_frame
 assert(app.forecast_panel.records[0].card.size.y==234 and app.forecast_panel.records[1].card.get_rect().end.x<app.side.get_parent().position.x,
  "The active forecast can resize beside the real command panel")
 for width in [959,960]:
  app.ui.size=Vector2(width,640);await process_frame;await process_frame
  assert(app.forecast_panel.strike_order.caption.visible==(width==960))
 app.ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 await process_frame;await process_frame
 assert(app.forecast_panel.records[0].card.size.y==214 and app.forecast_panel.strike_order.caption.visible)
 watch_cinematic(app)
 await app.cinematic(attacker,defender,[{"actor":attacker.id,"target":defender.id,"damage":1,"remaining":19,"hit":true,"crit":false}],{attacker.id:20,defender.id:20})
 assert(concealed and app.forecast_panel.visible,"Forecast is concealed during combat and restored with the tactical controls")
 app.move_map_cursor(Vector2i.RIGHT);await process_frame
 assert(app.target==null and app.forecast_panel==null,"Keyboard retargeting dismisses the comparison without canceling the selected ally")
 app.target=app.game.living("enemy")[0];app.update_side();await process_frame
 var first=weakref(app.forecast_panel);app.update_side();await process_frame
 assert(first.get_ref()==null and is_instance_valid(app.forecast_panel),"Updating stats replaces the old comparison cleanly")
 var shown_hit=app.game.forecast(app.selected,app.target).hit
 app.game.trials.flags.single_roll_hits=true;app.update_side();await process_frame
 assert(app.forecast_panel.records[0].stats[1].value.tooltip_text.contains("%d%% (one roll)"%shown_hit))
 assert(app.forecast_panel.records[0].stats[1].value.text=="%d%%"%shown_hit)
 app.show_camp();await process_frame
 assert(app.forecast_panel==null,"Changing screens clears the forecast reference")
 app.game.start_battle();app.make_map();app.show_battle();await process_frame
 for player in app.sfx_players:player.stop()
 app.music.stop();await create_timer(.15).timeout
 await Shutdown.dispose(app);await process_frame
 print("PASS: all 36 triangle pairings, 24 paired forecasts at three viewport sizes, real damage/hit/counter values, large cutout bounds/open center, live target cue/occlusion, follow-up badges, isolated matchup arrows, health bounds, retargeting and screen cleanup")
 quit()

func verify_counter_limits():
 var game=Rules.new();game.start_battle()
 game.trials.flags.merge({"status_staves":true,"disarming_blows":true,"spell_exertion":true,"durability":true},true)
 var lead=game.living("player")[0]
 lead.merge({"x":4,"y":4,"weapon":"magic","item":"ember"},true)
 var foe=game.living("enemy")[0]
 var fixtures=[
  ["Too close",{"weapon":"bow","item":"iron_bow"},"at least 2 tiles"],
  ["Out of reach",{"weapon":"sword","item":"iron_sword","x":6},"cannot reach 2 tiles"],
  ["Staff only",{"weapon":"staff","item":"field_staff"},"staff cannot counter"],
  ["Asleep",{"weapon":"sword","item":"iron_sword","asleep":true},"sleeping foe"],
  ["Silenced",{"weapon":"magic","item":"gale","silenced":true},"Silence prevents"],
  ["Disarmed",{"weapon":"lance","item":"javelin","disarmed":true},"disarmed foe"],
  ["Too weak to cast",{"weapon":"magic","item":"thunder","hp":3},"needs 4 HP"],
  ["No uses left",{"weapon":"lance","item":"javelin","weapon_uses":{"javelin":0}},"no uses left"],
 ]
 var host=Control.new();host.size=Vector2(720,640);root.add_child(host)
 for fixture in fixtures:
  var defender=foe.duplicate(true)
  defender.merge({"x":5,"y":4},true);defender.merge(fixture[1],true)
  assert(game.can_attack(lead,defender) and not game.can_attack(defender,lead))
  var forecast=Forecast.new();forecast.configure(host,game,lead,defender,[null,null]);await process_frame
  var response=forecast.records[1]
  assert(response.note.text==fixture[0] and fixture[2] in response.card.tooltip_text)
  assert(response.stats.all(func(entry):return entry.value.text=="—"))
  forecast.queue_free();await process_frame
 host.queue_free()

func verify_strike_order():
 var game=Rules.new();var host=Control.new();root.add_child(host)
 var cases=0;var layouts=0;var exchanges=0
 var pairs=[["iron_sword","iron_axe"],["iron_axe","iron_lance"],["javelin","iron_sword"],["scout_bow","ember"],["ember","scout_bow"],["iron_sword","field_staff"]]
 for pair in pairs:
  for distance in [1,2]:
   for lead in [-5,-3,0,3,5]:
    for team in ["player","enemy"]:
     game.new_campaign();game.chapter=11;game.start_battle();game.phase=team
     var a=game.units[0];var b=game.living("enemy")[0]
     var items=[]
     for id in pair:items.append(game.equipment.filter(func(item):return item.id==id)[0])
     a.item=items[0].id;a.weapon=items[0].kind;a.reach=int(items[0].max_range)
     b.item=items[1].id;b.weapon=items[1].kind;b.reach=int(items[1].max_range)
     a.team=team;b.team="enemy" if team=="player" else "player"
     a.x=8;a.y=4;b.x=8+distance;b.y=4
     a.speed=20+lead+int(items[0].weight);b.speed=20+int(items[1].weight)
     for unit in [a,b]:unit.hp=999;unit.max_hp=999;unit.pow=0;unit.defense=255;unit.resistance=255;unit.acted=false;unit.level=99
     game.units=[a,b];game.rng.seed=2387+cases
     var before=JSON.stringify(game.save_data("battle"));var state=game.rng.state
     var forecast=Forecast.new();forecast.configure(host,game,a,b,[null,null])
     var strip=forecast.strike_order;var planned=strip.order.duplicate()
     var legal=game.can_attack(a,b)
     assert(strip.visible==legal,"Unavailable attacks do not show a planned exchange")
     assert(strip.condition.text==("If both survive" if planned.size()>1 else "No counter"))
     assert(planned[0]==a.id and planned.size()<=3)
     for dimensions in [Vector2(1024,640),Vector2(1280,720),Vector2(1440,900)]:
      host.size=dimensions;await process_frame;layouts+=1
      assert(strip.position.y>forecast.records[0].card.get_rect().end.y and strip.get_rect().end.y<dimensions.y-64,"Order fits between cards and help without covering either")
      assert(strip.position.x==22 and strip.get_rect().end.x<dimensions.x-343,"Order leaves the command sidebar clear")
      var previous=strip.caption.get_rect().end.x
      for i in range(strip.chips.size()):
       var chip=strip.chips[i]
       assert(chip.position.x>=previous and chip.get_rect().end.x<strip.condition.position.x,"Each named strike is separate from the label and conditional note")
       assert(chip.text.begins_with(str(i+1)+" · ") and chip.mouse_filter==Control.MOUSE_FILTER_IGNORE)
       previous=chip.get_rect().end.x
       if i<strip.arrows.size():
        var arrow=strip.arrows[i];assert(arrow.position.x>=previous and arrow.get_rect().end.x<=strip.chips[i+1].position.x+.01);previous=arrow.get_rect().end.x
      for label in [strip.caption,strip.condition]:
       assert(label.get_theme_font("font").get_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x<=label.size.x,"Order explanation fits without clipping")
      for node in strip.get_children():assert(Rect2(Vector2.ZERO,strip.size).encloses(node.get_rect()),"Order content stays inside its row")
     assert(JSON.stringify(game.save_data("battle"))==before and game.rng.state==state,"Creating/resizing the order cannot mutate campaign or RNG")
     var result=game.combat(a,b)
     var actual=result.map(func(event):return event.actor)
     assert(actual==(planned if legal else []),"Healthy actual combat follows every displayed step, for either initiating team")
     if legal:
      exchanges+=1
      for fragile in [a,b]:
       for unit in [a,b]:unit.hp=1 if unit==fragile else 999;unit.acted=false
       var shortened=game.combat(a,b).map(func(event):return event.actor)
       assert(shortened==planned.slice(0,shortened.size()),"Lethal hits can end a planned order, never invent or reorder a strike")
       exchanges+=1
     forecast.queue_free();await process_frame;cases+=1
 host.queue_free();await process_frame
 print("PASS: %d conditional-order cases, %d three-size layouts and %d actual healthy/lethal exchanges, both initiating teams, ranged counter exclusions, speed thresholds and exact forecast isolation"%[cases,layouts,exchanges])

func verify_fall_warning():
 var game=Rules.new();game.start_battle()
 var host=Control.new();root.add_child(host)
 var a=game.living("player")[0];var b=game.living("enemy")[0]
 game.units=[a,b,game.living("player")[1]]
 var cases=[
  {"name":"healthy pair","expected":"","lead":0},
  {"name":"counter reaches zero","expected":a.id,"lead":0,"ally_hits":1,"strike":2},
  {"name":"counter opens death’s door","expected":a.id,"lead":0,"ally_hits":1,"death_door":true,"strike":2,"consequence":"Downed"},
  {"name":"first strike ends exchange","expected":b.id,"lead":0,"ally_hits":1,"foe_hits":1,"strike":1},
  {"name":"enemy falls with death’s door enabled","expected":b.id,"lead":0,"foe_hits":1,"death_door":true,"strike":1},
  {"name":"player follow-up reaches zero","expected":b.id,"lead":4,"foe_hits":2,"strike":3},
  {"name":"enemy follow-up reaches zero","expected":a.id,"lead":-4,"ally_hits":2,"strike":3},
  {"name":"only the opening critical reaches zero","expected":b.id,"lead":0,"foe_hits":2,"critical":1},
  {"name":"only the counter critical reaches zero","expected":a.id,"lead":0,"ally_hits":2,"critical":2},
  {"name":"a lethal opening denies the critical counter","expected":b.id,"lead":0,"ally_hits":2,"foe_hits":1,"strike":1},
  {"name":"staff cannot counter","expected":"","lead":0,"ally_hits":1,"staff":true},
  {"name":"out of range","expected":"","lead":0,"foe_hits":1,"distance":2},
 ]
 for sample in cases:
  game.death_door=sample.get("death_door",false)
  for unit in [a,b]:
   unit.hp=100;unit.max_hp=100;unit.defense=0;unit.resistance=0;unit.pow=6
   unit.item="iron_sword";unit.weapon="sword";unit.reach=1
  a.x=8;a.y=4;b.x=8+sample.get("distance",1);b.y=4
  a.speed=20+sample.lead;b.speed=20
  if sample.get("staff",false):b.item="field_staff";b.weapon="staff"
  var attack=game.forecast(a,b);var counter=game.forecast(b,a)
  if sample.has("ally_hits"):a.hp=counter.damage*sample.ally_hits
  if sample.has("foe_hits"):b.hp=attack.damage*sample.foe_hits
  var before=game.save_data("battle").duplicate(true);var rng=game.rng.state
  var panel=Forecast.new();panel.configure(host,game,a,b,[null,null])
  for index in panel.strike_order.chips.size():
   var frame=panel.strike_order.chips[index].get_theme_stylebox("normal") as StyleBoxFlat
   assert((frame.border_width_top>0)==(sample.get("strike",-1)==index+1),sample.name)
  for dimensions in [Vector2(720,640),Vector2(768,900),Vector2(840,640),Vector2(1024,640),Vector2(1280,720),Vector2(1440,900)]:
   host.size=dimensions;await process_frame
   for record in panel.records:
    assert((record.fall!=null)==(record.unit==sample.expected),sample.name)
    if record.fall==null:continue
    var notice=record.fall
    var expected_text="Falls if #%d crits"%sample.critical if sample.has("critical") else "%s on %d if all hit"%[sample.get("consequence","Falls"),sample.strike]
    assert(notice.text==expected_text and notice.mouse_filter==Control.MOUSE_FILTER_IGNORE,sample.name)
    assert(Rect2(Vector2.ZERO,record.card.size).encloses(notice.get_rect()))
    assert(not notice.get_rect().intersects(record.note.get_rect()) and not notice.get_rect().intersects(record.meter.get_rect()))
    assert(notice.get_theme_font("font").get_string_size(notice.text,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x<=notice.size.x,notice.text)
  assert(game.save_data("battle")==before and game.rng.state==rng)
  panel.free()
 host.free()
 print("PASS: conditional fall layouts, death’s door, ordinary and critical thresholds, both follow-ups, no counter, out-of-range, and exact campaign and RNG isolation")

func verify_experiment_fall_results():
 var cases=[
  {"consequence":"Defeat","lyra":true,"permadeath":true},
  {"consequence":"Defeat","lyra":true,"flag":"reset_pressure"},
  {"consequence":"Downed","lyra":true,"permadeath":true,"death_door":true},
  {"consequence":"Lost","permadeath":true,"action_saves":true},
  {"consequence":"Lost","permadeath":true,"flag":"section_restarts"},
  {"consequence":"Lost","permadeath":true,"flag":"death_legacies"},
  {"consequence":"Falls","permadeath":true},
  {"consequence":"Falls","action_saves":true},
  {"consequence":"Defeat","last":true,"death_door":true},
  {"consequence":"Defeat","last":true,"death_door":true,"passenger_hp":0},
  {"consequence":"Downed","last":true,"death_door":true,"passenger_hp":8},
 ]
 var host=Control.new();root.add_child(host)
 for sample in cases:
  var game=Rules.new();game.new_campaign(sample.get("permadeath",false));game.start_battle()
  game.death_door=sample.get("death_door",false);game.action_saves=sample.get("action_saves",false)
  if sample.has("flag"):game.trials.flags[sample.flag]=true
  var a: Dictionary=game.living("player").filter(func(unit):return unit.id==("lyra" if sample.get("lyra",false) else "oren"))[0]
  var b=game.living("enemy")[0]
  var passenger=game.living("player").filter(func(unit):return unit.id=="ivo")[0]
  a.x=8;a.y=4;a.hp=1;a.speed=4;a.pow=0
  b.x=9;b.y=4;b.hp=100;b.max_hp=100;b.speed=28;b.pow=18
  if sample.get("last",false):game.units=[a,b]
  if sample.has("passenger_hp"):
   passenger.carried_by=a.id;passenger.hp=sample.passenger_hp;passenger.x=a.x;passenger.y=a.y
   if passenger.hp==0:passenger.downed=true;passenger.bleed_turns=2
   game.units.append(passenger)
  for unit in [a,b]:
   unit.item="iron_sword";unit.weapon="sword";unit.reach=1
  game.rng.seed=28
  var before=game.save_data("battle").duplicate(true);var rng=game.rng.state
  var panel=Forecast.new();panel.configure(host,game,a,b,[null,null])
  for dimensions in [Vector2(720,640),Vector2(1440,900)]:
   host.size=dimensions;await process_frame;await process_frame
   var notice=panel.records[0].fall
   assert(notice!=null and notice.text==sample.consequence+" on 2 if all hit" and panel.records[1].fall==null,sample.consequence)
   assert(notice.get_theme_font("font").get_string_size(notice.text,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x<=notice.size.x,notice.text)
  assert(game.save_data("battle")==before and game.rng.state==rng)
  panel.free()
  var exchange=game.combat(a,b)
  assert(exchange.size()==2 and exchange[-1].remaining==0)
  assert((game.result()=="defeat")==(sample.consequence=="Defeat"))
  assert((a.id in game.lost_ids())==(sample.consequence=="Lost"))
  if sample.consequence=="Downed":assert(game.DeathDoor.downed(a))
  if sample.get("passenger_hp",0)>0:assert(not passenger.has("carried_by") and passenger in game.living("player"))
 host.free()
 print("PASS: 11 live forecast-to-fall outcomes and 22 layouts cover immediate loss, leader defeat, rescue, released passengers and unchanged forecast RNG")

func verify_sacrifice_opening():
 var host=Control.new();root.add_child(host)
 for kind in ["ordinary","opening","one_damage","no_damage","effective","fall_warning","expired","out_of_range"]:
  var game=Rules.new();game.chapter=4;game.start_battle()
  var actor=game.living("player").filter(func(unit):return unit.id=="oren")[0]
  var foe=game.living("enemy")[0]
  actor.x=8;actor.y=4;actor.item="riders_bane" if kind=="effective" else "pike"
  foe.x=10 if kind=="out_of_range" else 9;foe.y=4;foe.defense=0
  foe.hp=100;foe.max_hp=100;foe.pow=25
  if kind=="one_damage":foe.defense=game.forecast(actor,foe).damage
  if kind=="no_damage":foe.defense=255
  if kind=="fall_warning":actor.hp=1
  if kind!="ordinary":
   game.trials.flags.sacrifice_cost=true
   var casualty=game.living("player").filter(func(unit):return unit.id=="ivo")[0]
   casualty.hp=0;game.commit_casualties()
  if kind=="expired":game.turn=actor.resolve_until+1
  var before=game.save_data("battle").duplicate(true)
  var panel=Forecast.new();panel.configure(host,game,actor,foe,[null,null])
  var expected={"opening":"Opening +2","one_damage":"Opening +1","effective":"Effective · +2","fall_warning":"Opening +2"}
  var record=panel.records[0]
  assert(record.stats[0].value.text==str(game.forecast(actor,foe).damage))
  if kind=="fall_warning":assert(record.fall!=null)
  if kind in expected:
   assert(record.note.text==expected[kind] and "sacrifice opening" in record.card.tooltip_text)
  else:
   assert(not "Opening" in record.note.text and record.card.tooltip_text.is_empty())
  for dimensions in [Vector2(720,640),Vector2(960,640),Vector2(1440,900)]:
   host.size=dimensions;await process_frame
   var width=record.note.get_theme_font("font").get_string_size(record.note.text,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x
   assert(width<=record.note.size.x,"Opening detail fits beside the fall warning across viewport sizes")
  assert(game.save_data("battle")==before,"Forecasting sacrifice damage never changes the action state or RNG")
  panel.free()
 host.free()
 print("PASS: sacrifice forecast marks exactly the extra damage while keeping effectiveness, fall warnings, and ordinary, expired, guarded and unavailable previews")

func verify_compact_cards():
 var game=Rules.new();game.chapter=11;game.start_battle()
 var host=Control.new();root.add_child(host)
 var a=game.living("player")[0];var b=game.living("enemy")[0]
 a.x=8;a.y=4;b.y=4
 a.hp=43;a.max_hp=51;a.pow=45;a.speed=28
 b.hp=60;b.max_hp=60;b.speed=7;b.defense=6;b.resistance=6
 b.item="javelin";b.weapon="lance";b.reach=2
 game.units=[a,b]
 var layouts=0
 for item in game.equipment:
  a.item=item.id;a.weapon=item.kind;a.reach=int(item.max_range)
  b.x=a.x+int(item.max_range)
  var attack=game.forecast(a,b)
  var before=game.save_data("battle").duplicate(true);var rng=game.rng.state
  host.size=Vector2(720,640)
  var panel=Forecast.new();panel.configure(host,game,a,b,[null,null])
  for dimensions in [Vector2(720,640),Vector2(768,900),Vector2(840,640)]:
   host.size=dimensions;await process_frame;await process_frame
   for record in panel.records:
    assert(Rect2(Vector2.ZERO,record.card.size).encloses(record.weapon.get_rect()),item.name)
    assert(record.weapon.get_line_count()<=record.weapon.get_visible_line_count(),item.name)
    assert(record.weapon.get_rect().end.y<record.hp.position.y and record.hp.get_rect().end.y<record.meter.position.y,item.name)
    if record.matchup.visible:assert(record.weapon.get_rect().end.x<record.matchup.position.x)
    for stat in record.stats:
     assert(stat.title.get_theme_font("font").get_string_size(stat.title.text,HORIZONTAL_ALIGNMENT_LEFT,-1,stat.title.get_theme_font_size("font_size")).x<=stat.title.size.x)
   var damage=panel.records[0].stats[0]
   if attack.double:
    assert(damage.repeat.visible and damage.value.get_rect().end.x<damage.repeat.position.x)
    assert(damage.repeat.get_rect().end.x<=damage.title.get_rect().end.x+.1,item.name)
   var order=panel.strike_order
   assert(not order.caption.visible)
   for chip in order.chips:
    assert(chip.size.x>=68 and chip.get_rect().end.x<order.condition.position.x)
   layouts+=1
  assert(game.save_data("battle")==before and game.rng.state==rng)
  panel.free()
 host.free()
 print("PASS: %d compact equipment and follow-up layouts, separate fall rows, full HP labels, and campaign/RNG isolation"%layouts)

func verify_high_ground():
 var app=load("res://main.tscn").instantiate();app.settings_path=""
 app.save_path=Shutdown.fixture_save("high-ground","POEM_FORECAST_TEST_WORKSPACE")
 root.add_child(app);await process_frame
 var compiled=app.roads_between_campaign()
 app.game=Rules.new(compiled.content);app.story=compiled.story
 var game=app.game;game.chapter=20;game.start_battle()
 var lead=game.living("player")[0];var foe=game.living("enemy")[0]
 lead.x=5;lead.y=3;foe.x=5;foe.y=4
 for unit in [lead,foe]:
  unit.weapon="sword";unit.item="iron_sword";unit.speed=12;unit.pow=20;unit.defense=10
 var attacking=game.forecast(lead,foe);var counter=game.forecast(foe,lead)
 assert(attacking.elevation==0 and counter.elevation==0 and attacking.hit==85)
 var ridge=game.pos(lead);var lower=game.pos(foe)
 game.trials.flags.high_ground=true
 var downhill=game.forecast(lead,foe);var uphill=game.forecast(foe,lead)
 assert(downhill.elevation==1 and downhill.hit==100 and downhill.damage==attacking.damage+2)
 assert(uphill.elevation==-1 and uphill.hit==70 and uphill.damage==counter.damage)
 foe.airborne=true
 assert(game.forecast(lead,foe).elevation==0 and game.forecast(foe,lead).elevation==0)
 foe.erase("airborne");foe.y=2
 assert(game.forecast(lead,foe).elevation==0 and game.forecast(foe,lead).elevation==0)
 foe.y=4
 app.scenery.batching_enabled=false
 app.make_map();app.selected=lead;app.target=foe;app.show_battle()
 for width in [840,1440]:
  app.ui.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT);app.ui.size=Vector2(width,720)
  app.terrain_card.inspect(game,ridge,lead)
  await process_frame;await process_frame
  var report=app.ui.find_child("ElevationForecast",true,false)
  assert(report.text.contains("+15 hit") and app.terrain_card.detail.text.contains("High ground"))
  assert(app.forecast_panel.records[0].card.tooltip_text.contains("Downhill"))
  assert(app.forecast_panel.records[1].card.tooltip_text.contains("Uphill"))
  assert(app.forecast_panel.records[0].note.get_rect().end.x<=app.forecast_panel.records[0].card.size.x)
  assert(app.map_tile_at(app.camera.unproject_position(app.map_position(ridge)))==ridge)
 assert(is_equal_approx(app.unit_nodes[lead.id].position.y,app.MapSurface.RIDGE_HEIGHT))
 assert(app.world.find_children("RidgeFace*", "MeshInstance3D",true,false).size()>0)
 assert(app.world.find_children("RidgeStair*", "MeshInstance3D",true,false).size()>0)
 var original=Rules.new(compiled.content);original.chapter=20;original.start_battle();original.trials.flags.high_ground=true
 var saved=JSON.parse_string(JSON.stringify(original.save_data("battle")))
 var copy=Rules.new(compiled.content)
 assert(copy.restore_save(saved)=="battle" and copy.high_ground(ridge))
 saved.campaign_id="f9e25ede1e2f5176d3b952b756ae6a01addf2f45ab702a71cf405172c2c5ac60"
 saved.trials.flags.erase("high_ground")
 assert(copy.restore_save(saved)=="battle" and not copy.high_ground(ridge))
 app.game=original;app.selected=null;app.target=null
 app.show_options("battle")
 app.ui.find_child("high_ground",true,false).button_pressed=false
 app.close_options()
 assert(app.map_height(ridge)==0 and app.map_height(lower)==0 and app.world.find_children("RidgeFace*", "MeshInstance3D",true,false).is_empty())
 var practice=Rules.new(compiled.content);practice.chapter=20;practice.start_battle()
 var archer=practice.living("enemy")[0];var target=practice.living("player")[0]
 archer.job="Ranger";archer.ai="pursue";archer.weapon="bow";archer.item="longbow";archer.x=7;archer.y=0;archer.move=3
 target.weapon="sword";target.item="iron_sword";target.x=9;target.y=1
 practice.units=[archer,target];practice.phase="enemy"
 var tactics=preload("res://scripts/tactics.gd").new()
 assert(tactics.plan(practice,archer).position==Vector2i(7,0))
 practice.trials.flags.high_ground=true
 var plan=tactics.plan(practice,archer)
 assert(plan.action=="attack" and practice.high_ground(plan.position))
 var editor=preload("res://scripts/campaign_editor.gd")
 var draft=preload("res://scripts/campaign_draft.gd").new();draft.load_roads_between_template()
 var authored=draft.data.chapters[20].level
 var palette=editor.new();palette.draft=draft;palette.selected=20
 var grid=preload("res://scripts/campaign_editor_grid.gd").new();root.add_child(grid);grid.configure(authored,{})
 palette.grid=grid;palette.brush=palette.RIDGE
 palette.edit_tile(lower,false)
 assert(draft.playtest_problem().is_empty() and authored.ridges.has([lower.x,lower.y]))
 var roundtrip=draft.compile().content
 var converted=Rules.new(roundtrip);converted.chapter=20;converted.trials.flags.high_ground=true
 assert(converted.high_ground(lower))
 palette.edit_tile(lower,true)
 assert(not authored.ridges.has([lower.x,lower.y]))
 authored.ridges.append([5,3]);assert(draft.structural_problem(draft.data).contains("once"))
 authored.ridges.pop_back()
 palette.free();grid.free()
 await Shutdown.dispose(app)
 print("PASS: both directions’ height effects, airborne and same-level exemptions, visible raised paths and forecast labels, old saves, live toggle and the high-ground brush")

func verify_exchange_trace():
 var view=Forecast.new();view.size=Vector2(720,680);root.add_child(view)
 var anchors={"points":PackedVector2Array([Vector2(124,316),Vector2(218,332)])}
 view.track_exchange(func():return anchors.points,true)
 assert(view.exchange_trace.visible and view.exchange_trace.counter and view.exchange_trace.points==anchors.points)
 assert(view.exchange_trace.mouse_filter==Control.MOUSE_FILTER_IGNORE)
 anchors.points=PackedVector2Array([Vector2(123,316),Vector2(124,316)])
 view._process(0);assert(not view.exchange_trace.visible)
 anchors.points=PackedVector2Array([Vector2(124,316),Vector2(403,332)])
 view._process(0);assert(not view.exchange_trace.visible)
 anchors.points=PackedVector2Array([Vector2(211,315),Vector2(124,316)])
 view._process(0);assert(view.exchange_trace.visible and view.exchange_trace.points==anchors.points)
 view.queue_free();await process_frame
 print("PASS: map aim and counter marks stay inside the forecast field and follow visible sprites as the camera moves")
