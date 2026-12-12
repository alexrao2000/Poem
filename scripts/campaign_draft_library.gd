extends RefCounted
## Draft documents and their playtest checkpoints have separate files.
const LIMIT=12
const Rules=preload("res://scripts/rules.gd")
const DEFAULT_SETUP={"fixed_seed":false,"seed":Rules.DEFAULT_COMBAT_SEED,"pressure":0}
var path="user://campaign-drafts.json"
var browser=preload("res://scripts/browser_journal.gd").new()

func list_drafts() -> Array:
 var options=[browser.read_record(path)]
 for candidate in [path,path+".bak"]:
  if FileAccess.file_exists(candidate):options.append(FileAccess.get_file_as_string(candidate))
 for option in options:
  if option.is_empty():continue
  var data=JSON.parse_string(option)
  if not data is Array or data.size()>LIMIT:continue
  if data.all(func(item):
   return item is Dictionary and item.get("key") is String and item.get("document") is Dictionary):
   return data
 return []

func save(key: String,document: Dictionary,setup: Dictionary,chapter: String,rehearsal: Dictionary={}) -> String:
 var records=list_drafts()
 if key.is_empty():key=str(Time.get_unix_time_from_system()).sha256_text()
 var index=records.find_custom(func(item):return item.key==key)
 if index>=0:records.remove_at(index)
 elif records.size()>=LIMIT:return ""
 records.push_front({"key":key,"document":document,"editor":playtest_state(setup,chapter,rehearsal)})
 return key if write_records(records) else ""

static func playtest_state(setup: Dictionary,chapter: String,rehearsal: Dictionary) -> Dictionary:
 var state={"setup":setup.duplicate(),"chapter":chapter}
 if not rehearsal.is_empty():state.rehearsal=rehearsal.duplicate(true)
 return state

static func editor_state(record: Dictionary) -> Dictionary:
 var state=record.get("editor",{})
 if not state is Dictionary:state={}
 var setup=DEFAULT_SETUP.duplicate()
 var stored=state.get("setup",{})
 if stored is Dictionary:
  if stored.get("fixed_seed") is bool:setup.fixed_seed=stored.fixed_seed
  for key in ["seed","pressure"]:
   var value=stored.get(key)
   var limit=2147483647 if key=="seed" else 10
   if (value is int or value is float) and is_finite(float(value)) and value>=0 and value<=limit and value==int(value):
    setup[key]=int(value)
 var chapter=state.get("chapter","")
 var rehearsal=state.get("rehearsal",{})
 if not rehearsal is Dictionary or not rehearsal.get("chapter") is String \
  or not rehearsal.get("events") is Array or not rehearsal.get("losses") is Array:
  rehearsal={}
 return {"setup":setup,"chapter":chapter if chapter is String else "","rehearsal":rehearsal}

func remember_playtest(key: String,setup: Dictionary,chapter: String,rehearsal: Dictionary={}):
 var records=list_drafts()
 var index=records.find_custom(func(item):return item.key==key)
 if index<0:return
 var state=playtest_state(setup,chapter,rehearsal)
 if index==0:
  var current=editor_state(records[0])
  if state==playtest_state(current.setup,current.chapter,current.rehearsal):return
 var entry=records.pop_at(index)
 entry.editor=state
 records.push_front(entry)
 write_records(records)

func remove(key: String) -> bool:
 var records=list_drafts()
 var index=records.find_custom(func(item):return item.key==key)
 if index<0:return false
 records.remove_at(index)
 return write_records(records)

func write_records(records: Array) -> bool:
 var encoded=JSON.stringify(records,"",true,true)
 var temporary=path+".tmp"
 var file=FileAccess.open(temporary,FileAccess.WRITE)
 if file==null:return false
 file.store_string(encoded);file.flush()
 var prepared=file.get_error()==OK
 file.close()
 if prepared and FileAccess.file_exists(path):prepared=DirAccess.copy_absolute(path,path+".bak")==OK
 if prepared and browser.write_record(path,encoded):
  if DirAccess.rename_absolute(temporary,path)==OK:return true
  DirAccess.remove_absolute(temporary)
  return OS.has_feature("web")
 DirAccess.remove_absolute(temporary)
 return false
