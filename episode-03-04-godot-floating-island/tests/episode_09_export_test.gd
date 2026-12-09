extends SceneTree

var failures := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_assert(FileAccess.file_exists("res://export_presets.cfg"), "export preset file exists")
	var file := FileAccess.open("res://export_presets.cfg", FileAccess.READ)
	_assert(file != null, "export preset file can be opened")
	var content := file.get_as_text() if file != null else ""
	_assert('name="Web"' in content, "web export preset is configured")
	_assert('platform="Web"' in content, "web platform is selected")
	_assert('export_path="build/web/index.html"' in content, "web entry file has a stable path")
	_assert('name="Linux Desktop"' in content, "desktop export preset is configured")
	_assert('binary_format/embed_pck=true' in content, "desktop build embeds its resource pack")
	_assert(ProjectSettings.get_setting("application/run/main_scene") == "res://main.tscn", "export uses the cumulative playable scene")
	_assert(FileAccess.file_exists("res://episode_08.tscn"), "latest completed level is included")
	_assert(FileAccess.file_exists("res://assets/fonts/NotoSansSC-Regular.otf"), "web build bundles a Chinese UI font")

	if failures == 0:
		print("EPISODE 09 PASSED: web + desktop export presets are release-ready")
	else:
		push_error("EPISODE 09 FAILED with %s assertion(s)" % failures)
	quit(0 if failures == 0 else 1)


func _assert(condition: bool, message: String) -> void:
	if condition:
		print("PASS: ", message)
		return
	push_error("FAIL: " + message)
	failures += 1
