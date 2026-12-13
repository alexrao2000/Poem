extends RefCounted

static func staff_fixture_save(label: String) -> String:
 return fixture_save(label,"POEM_STAFF_TEST_WORKSPACE")

static func fixture_save(label: String,workspace_name: String) -> String:
 var directory=OS.get_environment(workspace_name)
 if directory.is_empty():directory="/private/tmp"
 return directory.path_join("poem-%s-%d.json"%[label,Time.get_ticks_usec()])

## The audio mixer releases playback resources on its own clock. Tests that
## press a button immediately before quitting must drain it before engine exit.
static func dispose(app: Node):
 if not is_instance_valid(app):return
 var tree=app.get_tree()
 app.score_director.stop()
 app.field_audio.stop()
 app.interface_audio.player.volume_db=-80
 for player in app.find_children("*","AudioStreamPlayer",true,false):player.stop()
 var deadline=Time.get_ticks_usec()+200000
 while Time.get_ticks_usec()<deadline:await tree.process_frame
 app.queue_free();await tree.process_frame
