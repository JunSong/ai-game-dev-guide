extends SceneTree

var failures := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed_scene := load("res://episode_03.tscn") as PackedScene
	_assert(packed_scene != null, "episode_03.tscn can be loaded")
	var game := packed_scene.instantiate()
	root.add_child(game)
	await process_frame
	await physics_frame
	await process_frame

	var player := game.get_node("Player") as CharacterBody3D
	var camera := game.get_node_or_null("IsometricCamera") as Camera3D
	var goal_area := game.get_node_or_null("Goal/GoalArea") as Area3D
	var left_island := game.get_node_or_null("LeftIsland") as StaticBody3D
	var bridge := game.get_node_or_null("Bridge") as StaticBody3D

	_assert(player != null and player.is_in_group("player"), "CharacterBody3D player is active")
	_assert(player.get_node_or_null("CollisionShape3D") != null, "player collision exists")
	_assert(player.get_node_or_null("VisualRoot") != null, "red-cap player visual exists")
	_assert(camera != null and camera.projection == Camera3D.PROJECTION_ORTHOGONAL, "orthographic follow camera exists")
	_assert(left_island != null and bridge != null, "floating island and bridge collisions exist")
	_assert(goal_area != null and goal_area.collision_mask == 2, "goal detects the player layer")
	_assert(game.get_node_or_null("Enemy") == null, "episode 03 has no enemy AI yet")

	var spawn_position: Vector3 = player.spawn_position
	player.global_position = Vector3(0, -10, 0)
	player.reset_to_spawn()
	_assert(player.global_position.is_equal_approx(spawn_position), "falling player can respawn")

	if failures == 0:
		print("EPISODE 03 PASSED: island + player + camera + goal + respawn")
	else:
		push_error("EPISODE 03 FAILED with %s assertion(s)" % failures)
	game.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)


func _assert(condition: bool, message: String) -> void:
	if condition:
		print("PASS: ", message)
		return
	push_error("FAIL: " + message)
	failures += 1
