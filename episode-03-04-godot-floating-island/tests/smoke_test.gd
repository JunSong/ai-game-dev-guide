extends SceneTree

var failures := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed_scene := load("res://episode_04.tscn") as PackedScene
	_assert(packed_scene != null, "episode_04.tscn can be loaded")
	var game := packed_scene.instantiate()
	root.add_child(game)
	await process_frame
	await physics_frame
	await process_frame

	var player := game.get_node("Player") as CharacterBody3D
	var enemy := game.get_node("Enemy") as CharacterBody3D
	var region := game.get_node("NavigationRegion3D") as NavigationRegion3D

	_assert(player != null and player.is_in_group("player"), "player scene is active")
	_assert(enemy != null, "enemy scene is active")
	_assert(region.navigation_mesh != null, "navigation mesh exists")
	if region.navigation_mesh != null:
		_assert(region.navigation_mesh.get_polygon_count() > 20, "navigation mesh contains walkable polygons")
	_assert(enemy.patrol_points.size() == 2, "enemy has two patrol points")
	_assert(enemy.get_state_name() == "PATROL", "enemy starts in PATROL")

	enemy.force_detect(player)
	_assert(enemy.get_state_name() == "CHASE", "detection switches enemy to CHASE")
	enemy.force_lose()
	_assert(enemy.get_state_name() == "RETURN", "losing player switches enemy to RETURN")

	if failures == 0:
		print("SMOKE TEST PASSED: floating island + player + navigation + enemy state machine")
	else:
		push_error("SMOKE TEST FAILED with %s assertion(s)" % failures)
	game.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)


func _assert(condition: bool, message: String) -> void:
	if condition:
		print("PASS: ", message)
		return
	push_error("FAIL: " + message)
	failures += 1
