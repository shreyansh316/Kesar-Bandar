class_name BugNoteLogger
extends RefCounted

const BUG_NOTES_PATH: String = "user://bug_notes.txt"


static func append_note(pos: Vector3, vehicle_name: String, mission_id: String, fps: float) -> String:
	var stamp: String = Time.get_datetime_string_from_system(false, true)
	var line: String = "[%s] pos=(%.1f,%.1f,%.1f) veh=%s mission=%s fps=%.1f" % [
		stamp, pos.x, pos.y, pos.z,
		vehicle_name if not vehicle_name.is_empty() else "OnFoot",
		mission_id if not mission_id.is_empty() else "None",
		fps
	]

	var existing: String = ""
	if FileAccess.file_exists(BUG_NOTES_PATH):
		var rf: FileAccess = FileAccess.open(BUG_NOTES_PATH, FileAccess.READ)
		if rf != null:
			existing = rf.get_as_text()
			rf.close()

	var wf: FileAccess = FileAccess.open(BUG_NOTES_PATH, FileAccess.WRITE)
	if wf != null:
		wf.store_string(existing + line + "\n")
		wf.close()
	return line
