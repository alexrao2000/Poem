extends SceneTree
# Offline fit only. Pass OUTPUT.json for original studies, or OUTPUT.json --company JOB [IDENTITY ...] for fitted portraits on foot.
# Samples every styled infantry outfit, including hair and enemy headgear, then conservatively smooths the
# required root lift. Verify all floor/pose suites before replacing shipped data.
const Vertices=preload("res://tests/helpers/authored_vertices.gd")
const Company=preload("res://scripts/company_art.gd")
const Commanders=preload("res://scripts/commanders.gd")
const Shutdown=preload("res://tests/helpers/game_shutdown.gd")
const COUNT=257
const RADIUS=6
const SIGMA=3.0
func _initialize():call_deferred("run")
func reduce_curve(rows: Array) -> Array:
 var first=rows[0];var last=rows[-1];var worst=0.0;var selected=0
 for index in range(rows.size()):
  var row=rows[index];var estimate=lerpf(first[1],last[1],(row[0]-first[0])/(last[0]-first[0]));var error=absf(row[1]-estimate)
  if error>worst:worst=error;selected=index
 if worst<=.0004:return [first,last]
 var left=reduce_curve(rows.slice(0,selected+1));left.pop_back();left.append_array(reduce_curve(rows.slice(selected)));return left
func smooth_lift(rows: Array) -> Array:
 var envelope=[];var result=[]
 for index in range(rows.size()):
  var peak=0.0
  for sample in range(maxi(0,index-RADIUS),mini(rows.size(),index+RADIUS+1)):peak=maxf(peak,rows[sample][1])
  envelope.append(peak)
 for index in range(rows.size()):
  var total=0.0;var weight=0.0
  for offset in range(-RADIUS,RADIUS+1):
   var amount=exp(-.5*pow(offset/SIGMA,2));total+=envelope[clampi(index+offset,0,rows.size()-1)]*amount;weight+=amount
  var value=total/weight
  assert(value>=rows[index][1]-.0000001,"The smoothing envelope must never sink beneath the measured floor")
  result.append([snappedf(rows[index][0],.0000001),snappedf(value+.002 if value>0 else 0,.0000001)])
 return reduce_curve(result)
func run():
 var arguments=OS.get_cmdline_user_args()
 var output={}
 if arguments.size()>=3 and arguments[1]=="--company":
  output=await fit_company(arguments[2],arguments.slice(3))
 elif arguments.size()==1:
  output=await fit_studies()
 if output.is_empty():
  push_error("Pass OUTPUT.json or OUTPUT.json --company JOB [IDENTITY ...] after --.")
  quit(1);return
 var file=FileAccess.open(arguments[0],FileAccess.WRITE)
 if file==null:
  quit(1);return
 file.store_string(JSON.stringify(output,"  ")+"\n");file.close()
 print("PASS: generated ",output.size()," measured outfit fall curves; verify dense poses before shipping")
 quit()

func fit_studies() -> Dictionary:
 var world=Node3D.new();root.add_child(world);var rules=load("res://scripts/rules.gd").new();var output={};var entries={}
 var studies=JSON.parse_string(FileAccess.get_file_as_string("res://data/model_studies.json"))
 for key in studies:
  var spec=studies[key]
  if spec.has("mount"):continue
  if spec.has("study_enemy_class"):
   entries["enemy:"+spec.study_enemy_class]=[spec,spec.study_character]
  else:
   for id in spec.get("campaign_characters",[spec.study_character]):entries["recruit:"+id]=[spec,id]
 for key in entries:
  var spec=entries[key][0].duplicate(true);spec.appearance="Identity"
  var unit=rules.recruit_templates[entries[key][1]].duplicate(true);rules.initialize_recruit(unit)
  unit.team="enemy" if key.begins_with("enemy:") else "player";unit.item=spec.supported_items[0]
  if key.begins_with("enemy:"):unit.id=key;unit.job=spec.study_enemy_class
  var models=load("res://scripts/combat_models.gd").new("");models.catalog={"characters":{unit.id:spec}}
  var actor=models.build(world,unit,Vector3.ZERO);assert(actor!=null and models.issues.is_empty(),str(models.issues));await process_frame;actor.set_process(false)
  output[key]=fit_actor(actor,.012)
  print(key,": ",COUNT," full-outfit poses -> ",output[key].size()," conservative root-height keys")
  actor.queue_free();await process_frame
 world.queue_free();await process_frame
 return output

func fit_company(job: String,identities: PackedStringArray) -> Dictionary:
 var app=load("res://main.tscn").instantiate()
 app.settings_path="";app.save_path=""
 root.add_child(app);await process_frame
 if job=="Rider" or Array(identities).any(func(id):return id.begins_with("recruit_")):
  app.game=load("res://scripts/rules.gd").new(app.roads_between_campaign().content)
 app.preferences.values.character_models="revised"
 app.prepare_stage_preview({"environment":"village"})
 var roster=app.game.roster.duplicate(true)
 roster.append_array(app.game.content.legacy_recruits.map(func(legacy):return legacy.unit.duplicate(true)))
 roster=roster.filter(func(unit):return unit.job==job)
 if roster.is_empty():
  await Shutdown.dispose(app)
  return {}
 var units=[]
 for unit in roster:
  app.game.initialize_recruit(unit);unit.team="player"
  if job=="Rider":unit.dismounted=true
  units.append(unit)
  for promotion in app.game.promotions.filter(func(path):return path.base==unit.job):
   units.append(unit.merged({"promotion":promotion.id},true))
 units.append(roster[0].merged({"id":"crown_probe","team":"enemy"},true))
 if job!="Rider":
  for title in Commanders.profiles.keys()+Commanders.charter_portraits.keys()+Commanders.storybook_profiles.keys():
   var is_field_character=Commanders.storybook_profiles.get(title,{}).get("field_character",false)
   var unit=roster[0].merged({"id":"commander_probe","team":"enemy","name":title,"boss":not is_field_character},true)
   if not Commanders.model_profile(unit).is_empty():units.append(unit)
 var output={}
 for unit in units:
  if not identities.is_empty() and Company.key_for(unit) not in identities:continue
  var actor=app.make_fighter(unit,Vector3(35,0,0))
  if not actor.get("model") is Node3D or not actor.model.has_meta("company_art"):
   push_error("Missing portrait model for "+unit.id)
   await Shutdown.dispose(app)
   return {}
  await process_frame
  actor.set_process(false)
  var key=Company.fall_curve_key(actor.model.get_meta("company_art"),unit.get("promotion",""),unit.get("dismounted",false))
  output[key]=fit_actor(actor)
  print(key,": ",COUNT," live outfit poses -> ",output[key].size()," conservative root-height keys")
  actor.queue_free();await process_frame
 await Shutdown.dispose(app)
 return output

func fit_actor(actor,clearance=.015) -> Array:
 var identity=actor.model.get_node("Identity")
 identity.set_process(false);identity.hair_motion.update(0,"down",2)
 var animation=actor.player.get_animation("Death01");animation.loop_mode=Animation.LOOP_NONE
 var path=NodePath("Armature/Skeleton3D:root");var track=animation.find_track(path,Animation.TYPE_POSITION_3D)
 if track>=0:animation.remove_track(track)
 track=animation.add_track(Animation.TYPE_POSITION_3D);animation.track_set_path(track,path);animation.track_insert_key(track,0,Vector3.ZERO)
 var cache=Vertices.prepare(actor,func(material):
  if material is not ShaderMaterial:return true
  var shader=material.shader.resource_path
  if shader.ends_with("cape_floor.gdshader"):return false
  return not (shader.ends_with("character.gdshader") and material.get_shader_parameter("cloth_floor_enabled")))
 for listener in actor.pose_listeners:listener.combat_pose("down")
 var rows=[]
 for index in range(COUNT):
  var time=animation.length*index/(COUNT-1)
  actor.player.stop();actor.player.play("Death01",0);actor.player.seek(time,true,true);actor.player.pause();actor.refresh_skeleton()
  rows.append([time,maxf(0,clearance-Vertices.minimum(actor,cache))])
 return smooth_lift(rows)
