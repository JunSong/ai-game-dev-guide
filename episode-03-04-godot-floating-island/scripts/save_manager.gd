extends RefCounted
class_name IslandSaveManager

const SAVE_VERSION := 1
const DEFAULT_SAVE_PATH := "user://ai_game_dev_tutorial_save.json"

var save_path := DEFAULT_SAVE_PATH


func _init(custom_save_path := "") -> void:
	if not custom_save_path.is_empty():
		save_path = custom_save_path


func save_progress(progress: Dictionary) -> bool:
	var normalized := _normalize(progress)
	var file := FileAccess.open(save_path, FileAccess.WRITE)
	if file == null:
		push_error("Unable to open save file: %s" % save_path)
		return false
	file.store_string(JSON.stringify(normalized, "\t"))
	file.close()
	return true


func load_progress() -> Dictionary:
	if not FileAccess.file_exists(save_path):
		return {}
	var file := FileAccess.open(save_path, FileAccess.READ)
	if file == null:
		return {}
	var parsed = JSON.parse_string(file.get_as_text())
	file.close()
	if not parsed is Dictionary:
		return {}
	return _normalize(parsed)


func clear_save() -> void:
	if FileAccess.file_exists(save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))


func _normalize(progress: Dictionary) -> Dictionary:
	var raw_position = progress.get("checkpoint_position", [0.0, 0.0, 0.0])
	var position := [0.0, 0.0, 0.0]
	if raw_position is Array and raw_position.size() == 3:
		position = [float(raw_position[0]), float(raw_position[1]), float(raw_position[2])]
	var completed: Array = progress.get("completed_levels", [])
	var completed_levels: Array[int] = []
	for value in completed:
		var level := int(value)
		if level > 0 and not completed_levels.has(level):
			completed_levels.append(level)
	completed_levels.sort()
	return {
		"version": SAVE_VERSION,
		"current_level": maxi(1, int(progress.get("current_level", 1))),
		"scene_path": str(progress.get("scene_path", "")),
		"checkpoint_id": str(progress.get("checkpoint_id", "start")),
		"checkpoint_position": position,
		"completed_levels": completed_levels,
	}
